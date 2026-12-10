---@displayName 星梦巡航与瀑布秘境

local Vertical = require("modules.vertical_sky_and_cave")
local Rewards = require("modules.expansion_e4_rewards")
local Registry = require("config.world_registry")
local Manifest = require("config.asset_manifest")
local World = require("runtime.expansion_world")
local Control = require("runtime.expansion_ride_control")
local Photo = require("runtime.expansion_photo")
local Hud = require("runtime.expansion_hud")
local Lifetime = require("runtime.lifetime")

local log = require("official.core.logger").create("vertical-sky-and-cave")
local U, Actors, Net = CS.UnityEngine, CS.DouyinActorService, CS.DouyinNetService
local V, Q = U.Vector3, U.Quaternion
local expansion = Registry.expansion
local assets = Manifest.expansion.model_bindings
local islands = { main = "主岛", carnival = "糖果游乐场", east = "东岛", south = "南岛",
    pet_farm = "星光小农场", west = "西岛", north = "北岛" }
local station_ids = { "main", "north" }
local boats, decks, mushrooms = { {}, {} }, {}, {}
local hud, control, photo, photo_actor, motion, canopy, diamond, cat_skin
local route, landing_sites, cave_entry, cat_site, spot, trip, recovery
local preview, paused, started, last_frame, focused, lost_focus
local next_bind, stamp, stamp_seen, route_clock, clock_at, next_clock = 0, nil, nil, nil, nil, 0
local notice, notice_until, clock_ready, boarding_after, bounces, flights = nil, 0, false, 0, 0, 0
local foot = V(0, Vertical.clearance, 0)
local seat_height = V(0, .08, 0)

local function vec(point) return V(point.x, point.y, point.z) end
local function note(message, now) notice, notice_until = message, now + 3 end

local function near(p, q, radius, height)
    return math.abs(p.y - q.y) <= height and (p.x - q.x)^2 + (p.z - q.z)^2 <= radius^2
end

local function ready(actor)
    return not paused and not lost_focus and not trip and not recovery and not photo:is_open()
        and World.can_act(actor) and actor:IsGrounded()
end

local function station_at(actor)
    for _, id in ipairs(station_ids) do
        local deck = decks[id]
        if Lifetime.alive(deck) and near(actor.position, deck.position, Vertical.boarding_radius, 1.45) then return id end
    end
end

local function make_sites()
    local sites = {}
    for _, id in ipairs(Vertical.islands) do
        local deck = decks[id]
        local travel = Registry.anchors[Registry.teleport_destinations[id]]
            or expansion.anchors[expansion.teleport_destinations[id]]
        -- These are the same supported surfaces the seven-island map uses, or the station decks.
        sites[#sites + 1] = { id = id, point = (deck and deck.position or vec(travel.position)) + foot }
    end
    return sites
end

local function bind_sky()
    for i, boat in ipairs(boats) do
        if not Lifetime.alive(boat.root) then
            boat.root = World.find(string.format("star_dream_balloon_%02d", i))
            boat.rotation = boat.root and boat.root.rotation
            boat.seat = nil
        end
        if not Lifetime.alive(boat.seat) then
            boat.seat = World.child(boat.root, assets.star_dream_hot_air_balloon.passenger)
        end
    end
    for i, id in ipairs(station_ids) do
        if not Lifetime.alive(decks[id]) then decks[id] = World.find(expansion.sky.boarding_anchors[i]) end
    end
    if route or not decks.main or not decks.north then return end
    local points = {}
    for i = 1, expansion.sky.waypoint_count do
        local anchor = World.find(expansion.sky.waypoint_prefix .. string.format("%02d", i))
        if not anchor then return end
        points[i] = anchor.position
    end
    route = Vertical.route(points, { main = decks.main.position, north = decks.north.position })
    landing_sites = make_sites()
end

local function restore_cat_skin()
    if not cat_skin then return end
    for _, part in ipairs(cat_skin.parts) do
        if Lifetime.alive(part.renderer) then part.renderer.sharedMaterial = part.before end
    end
    cat_skin = nil
end

local function dress_cat()
    if cat_skin and Lifetime.alive(cat_skin.root) then return end
    restore_cat_skin()
    local root = World.find("cave_diamond_sleeping_star_cat")
    if not root then return end
    if not diamond then
        diamond = World.material(U.Color(.54, .87, 1, 1))
        if diamond:HasProperty("_Metallic") then diamond:SetFloat("_Metallic", .48) end
        if diamond:HasProperty("_Glossiness") then diamond:SetFloat("_Glossiness", .82) end
    end
    cat_skin = { root = root, parts = {} }
    for _, name in ipairs({ "Curled body", "Curled tail", "Round sleeping head", "Left ear", "Right ear",
        "Left tucked paw", "Right tucked paw", "Tucked hind paw" }) do
        local node = World.child(root, name)
        local renderer = node and node.gameObject:GetComponent(typeof(U.Renderer))
        if Lifetime.alive(renderer) then
            cat_skin.parts[#cat_skin.parts + 1] = { renderer = renderer, before = renderer.sharedMaterial }
            renderer.sharedMaterial = diamond
        end
    end
end

local function bind_cave()
    if not Lifetime.alive(cave_entry) then cave_entry = World.find("cave_entry") end
    if not Lifetime.alive(cat_site) then cat_site = World.find("cave_diamond_cat_reward") end
    if not Lifetime.alive(spot) then spot = World.find("spot_07") end
    for i = 1, expansion.cave.platform_count do
        local pad = mushrooms[i]
        if not pad or not Lifetime.alive(pad.surface) then
            local root = World.find(string.format("cave_mushroom_%02d", i))
            local top = World.child(root, assets.cave_bounce_mushroom.top)
            if top then
                local surface = Lifetime.keep(U.GameObject("E4MushroomSurface" .. i))
                surface.transform:SetParent(top, false)
                local box = surface:AddComponent(typeof(U.BoxCollider))
                box.center, box.size = V(0, -.07, 0), V(1.12, .14, 1.12)
                local cap = World.child(root, "Fluffy peach mushroom cap")
                local renderer = cap and cap.gameObject:GetComponent(typeof(U.Renderer))
                local cap_height, cap_radius = top.position.y, Vertical.mushroom_radius
                if Lifetime.alive(renderer) then
                    local bounds = renderer.bounds
                    cap_height = bounds.max.y
                    cap_radius = math.max(bounds.extents.x, bounds.extents.z)
                end
                mushrooms[i] = { root = root, top = top, surface = surface, cap_height = cap_height,
                    clear_radius = cap_radius + Vertical.clearance, ground_radius = cap_radius + .74 }
            end
        end
    end
    dress_cat()
end

local function room_clock(now)
    if preview then return now - started - 6, true end
    if now >= next_clock then
        next_clock = now + .15
        local sample = World.server_time()
        if sample and sample ~= stamp then stamp, stamp_seen = sample, now end
    end
    local synchronized = stamp_seen and now - stamp_seen < 3 and Net.isNetworkSettled
    local expected = stamp and stamp + math.min(1, now - stamp_seen)
    if not route_clock then
        route_clock = expected
    else
        local dt = math.max(0, now - clock_at)
        route_clock = route_clock + dt
        if synchronized and expected then
            local shift = .12 * dt
            route_clock = route_clock + math.max(-shift, math.min(shift, expected - route_clock))
        end
    end
    clock_at = now
    return route_clock, synchronized == true
end

local function cruise(now)
    local elapsed
    elapsed, clock_ready = room_clock(now)
    if not route or not elapsed then return end
    for i, boat in ipairs(boats) do
        local offset = preview and route.docks[station_ids[i]].opens or route.seconds * (i - 1) / 2
        local x, y, z, dock, next_island = Vertical.balloon_pose(route, elapsed + offset)
        boat.phase, boat.dock, boat.next_island = elapsed + offset, dock, next_island
        if Lifetime.alive(boat.root) then
            local wave = elapsed * .82 + math.pi * i
            boat.root.position = V(x, y + .22*math.sin(wave), z)
            boat.root.rotation = boat.rotation * Q.Euler(1.1*math.cos(wave), 3.3*math.sin(wave*.56), 1.3*math.sin(wave))
        end
    end
end

local function try_restore()
    if not recovery then return end
    local ok, restored = pcall(control.RestorePlayerControl, control, recovery.actor, recovery.landing)
    if ok and restored then recovery = nil end
end

local function finish(landing)
    trip = nil
    if control and control.rider then
        local actor = control.rider.actor
        pcall(function() actor.velocity = V.zero end)
        recovery = { actor = actor, landing = landing }
        try_restore()
    end
    if Lifetime.alive(canopy) then canopy:SetActive(false) end
end

local function interrupt(departed)
    if photo and photo:close() then photo_actor = nil end
    if trip then
        local landing = not departed and trip.backup or nil
        finish(landing)
    elseif recovery then
        if departed then recovery.landing = nil end
        try_restore()
    end
end

local function guard(action, now)
    local ok, reason = pcall(action, now)
    if not ok then
        pcall(interrupt)
        log:warnOnce("sky-cave-runtime", tostring(reason))
    end
end

local function waiting_boat(id)
    if not clock_ready then return end
    for _, boat in ipairs(boats) do
        if boat.dock == id and Lifetime.alive(boat.seat) then return boat end
    end
end

local function board(now)
    local actor = Actors.GetLocalActor()
    if not ready(actor) or now < boarding_after then return end
    local id = station_at(actor)
    local boat = id and waiting_boat(id)
    if not boat then return end
    local landing = decks[id].position + foot
    trip = { kind = "balloon", actor = actor, boat = boat, station = id, backup = landing }
    if not control:lock(actor, boat.seat) then finish(landing) end
end

local function return_to_dock(now)
    if not trip then return end
    local dock = trip.kind == "balloon" and trip.boat.dock and decks[trip.boat.dock]
    finish(Lifetime.alive(dock) and dock.position + foot or trip.backup)
    boarding_after = now + 1
    note("已安全返回", now)
end

local function motion_anchor()
    if not Lifetime.alive(motion) then
        motion = Lifetime.keep(U.GameObject("E4PassengerMotionAnchor")).transform
    end
    return motion
end

local function heading(from, to, fallback)
    local direction = V(to.x - from.x, 0, to.z - from.z)
    return direction.sqrMagnitude > .01 and Q.LookRotation(direction, V.up) or fallback
end

local function canopy_model(parent)
    if Lifetime.alive(canopy) then return canopy end
    local root = Lifetime.keep(U.GameObject("E4StarParachute"))
    canopy = root
    root.transform:SetParent(parent, false)
    root.transform.localPosition = V(0, 1.23, 0)
    root:SetActive(false)
    local pink = World.material(U.Color(.99, .6, .78, 1))
    local gold = World.material(U.Color(1, .82, .47, 1))
    local ice = World.material(U.Color(.63, .89, .98, 1))
    local colors = { pink, gold, ice, gold, pink }
    for i, color in ipairs(colors) do
        local n = i - 3
        local dome = World.primitive("SkySilk", U.PrimitiveType.Sphere, root.transform, color, V(1.12, .68, 2.38))
        dome.transform.localPosition = V(n*.65, 1.73 - .12*n*n, -.04)
    end
    for _, x in ipairs({ -1, 1 }) do
        for _, z in ipairs({ -1, 1 }) do
            local top, grip = V(1.23*x, 1.28, .71*z), V(.26*x, .09, .08*z)
            local cord = World.primitive("SkyCord", U.PrimitiveType.Cylinder, root.transform, ice, V(.031, (top-grip).magnitude/2, .031))
            cord.transform.localPosition = (top + grip) / 2
            cord.transform.localRotation = Q.FromToRotation(V.up, top - grip)
        end
    end
    return root
end

local function chute_target()
    if not trip or trip.kind ~= "balloon" or trip.boat.dock or not Lifetime.alive(trip.boat.seat) or not landing_sites then return end
    local p = trip.boat.seat:TransformPoint(seat_height)
    return Vertical.landing_site(p, landing_sites)
end

local function parachute(now)
    local site = chute_target()
    if not site or not control.rider then return end
    local origin = trip.actor.position
    if origin.y - site.point.y < 2.5 then return end
    local anchor = motion_anchor()
    anchor.position, anchor.rotation = origin - seat_height, heading(origin, site.point, trip.actor.rotation)
    local model = canopy_model(anchor)
    model.transform.localScale = V.one * .28
    model:SetActive(true)
    control.rider.seat = anchor
    trip.kind, trip.started, trip.target = "parachute", now, site
    trip.glide, trip.steering, trip.turn = Vertical.parachute(origin, site.point), 0, 0
end

local function mushroom_at(actor)
    local p, winner, best, ground_launch = actor.position
    for i, pad in pairs(mushrooms) do
        if Lifetime.alive(pad.top) and p.y >= pad.root.position.y - .24 and p.y <= pad.top.position.y + .57 then
            local top = pad.top.position
            local score = (p.x - top.x)^2 + (p.z - top.z)^2
            local below_cap = p.y < pad.cap_height - .04
            if below_cap and score < pad.clear_radius^2 then return end
            local radius = below_cap and pad.ground_radius or Vertical.mushroom_radius
            if score <= radius^2 and (not best or score < best) then
                winner, best, ground_launch = i, score, below_cap
            end
        end
    end
    return winner, ground_launch
end

local function cave_bounce(index, now)
    local actor = Actors.GetLocalActor()
    if not ready(actor) then return end
    local selected, ground_launch = mushroom_at(actor)
    if selected ~= index then return end
    local origin, landing = actor.position
    if index < expansion.cave.platform_count then
        local next_pad = mushrooms[index + 1]
        if not next_pad or not Lifetime.alive(next_pad.top) then return end
        landing = next_pad.top.position + foot
    elseif Lifetime.alive(cat_site) then
        landing = cat_site.position + V(0, Vertical.clearance, -1.05)
    else
        return
    end
    local anchor = motion_anchor()
    anchor.position, anchor.rotation = origin - seat_height, heading(origin, landing, actor.rotation)
    trip = { kind = "mushroom", actor = actor, started = now, origin = origin, landing = landing,
        backup = origin, ground_launch = ground_launch }
    if not control:lock(actor, anchor) then finish(origin) end
end

local function has_cave_reward(host, actor)
    local profile = host and host.GetExpansionProfile and host.GetExpansionProfile(actor)
    return profile and profile.expansion_e4 and profile.expansion_e4.cave_rewarded == true
end

local function claim_cat(now)
    local actor = Actors.GetLocalActor()
    if not ready(actor) or not Lifetime.alive(cat_site) or not near(actor.position, cat_site.position, 2.5, 1.15) then return end
    local host = World.workshop()
    local result, reason
    if host and host.CommitExpansionProfile then result, reason = host.CommitExpansionProfile(actor, Rewards.claim_cave) end
    if result then
        if result.ultimate then note("获得秘境寻星者、80 星光币与彩虹流光飞鸢", now)
        else note("获得秘境寻星者和 80 星光币", now) end
    elseif reason == "claimed" then
        note("钻石星猫已发现", now)
    elseif reason == "full" then
        note("星光币已满  腾出 80 枚空间再来", now)
    else
        note("存档同步中  请稍后再试", now)
    end
end

local function photograph(now)
    local actor = Actors.GetLocalActor()
    if not ready(actor) or not Lifetime.alive(spot) or not near(actor.position, spot.position, 2.65, 1.15) then return end
    local aim = vec(expansion.photo_spots[1].target)
    if photo:open(actor, aim, V(1.8, 1.65, -5.7), hud.root, "E4Spot07Camera") then
        photo_actor = actor
    else
        note("留影暂不可用", now)
    end
end

local function row(screen, actions)
    local gap = 8
    local width = math.min((screen.lane_right - screen.lane_left - gap*(#actions-1)) / #actions, 234)
    local left = (screen.lane_right + screen.lane_left - width*#actions - gap*(#actions-1))/2
    for i, action in ipairs(actions) do
        hud:button(action[1], action[2], left + (width + gap)*(i-1), screen.bottom-56, width, 56, action[3], action[4])
    end
end

local function caption(screen, id, message, height)
    local width = math.min(414, screen.lane_right - screen.lane_left)
    hud:label(id, message, (screen.lane_right + screen.lane_left - width)/2, screen.bottom - height, width, 40, 20)
end

local function ride_exit(screen)
    local width = math.min(108, (screen.right - screen.left - 20) / 2)
    local x = screen.right - 12 - width
    hud:button("E4SkyReturn", "返回站台", x, screen.top, width, 56, Hud.peach, return_to_dock,"close")
    return x
end

local function render_balloon(screen, state)
    local x = ride_exit(screen)
    if chute_target() then
        local width = math.min(126, x - 8 - screen.left)
        hud:button("E4SkyParachute", "打开降落伞", x-8-width, screen.top, width, 56, Hud.gold, parachute)
    end
    local boat = state.boat
    local message = boat.dock and (islands[boat.dock] .. "暂泊") or ("星梦巡航 · 前往" .. islands[boat.next_island])
    caption(screen, "E4SkyRoute", message, 103)
end

local function render_parachute(screen, state)
    ride_exit(screen)
    row(screen, {
        { "E4ParachuteLeft", "向左", Hud.mint },
        { "E4ParachuteRight", "向右", Hud.mint },
    })
    local keys = U.KeyCode
    local left = hud:held("E4ParachuteLeft", keys.A, keys.LeftArrow) and 1 or 0
    local right = hud:held("E4ParachuteRight", keys.D, keys.RightArrow) and 1 or 0
    state.turn = right - left
    caption(screen, "E4ParachuteDestination", "正在滑向" .. islands[state.target.id], 103)
end

local function render_station(screen, id, now)
    if waiting_boat(id) and now >= boarding_after then
        row(screen, { { "E4SkyBoard", "登上星梦气球", Hud.gold, board } })
        return
    end
    local wait
    if route and clock_ready then
        for _, boat in ipairs(boats) do
            if boat.phase and Lifetime.alive(boat.seat) then
                local seconds = Vertical.dock_wait(route, id, boat.phase)
                wait = wait and math.min(wait, seconds) or seconds
            end
        end
    end
    caption(screen, "E4SkyStation", wait and ("星梦气球约 %d 秒抵达"):format(math.ceil(wait)) or "星梦气球调度中", 56)
end

local function render_cave(screen, actor)
    local p, actions = actor.position, {}
    local index = mushroom_at(actor)
    if index then
        local message = ("跳跳菇 %d/%d"):format(index, expansion.cave.platform_count)
        actions[#actions + 1] = { "E4CaveBounce" .. index, message, Hud.mint, function(now) cave_bounce(index, now) end }
    end
    if Lifetime.alive(spot) and near(p, spot.position, 2.65, 1.15) then
        actions[#actions + 1] = { "E4Spot07", "星洞水晶泉 07", Hud.gold, photograph }
    end
    if Lifetime.alive(cat_site) and near(p, cat_site.position, 2.5, 1.15) then
        if has_cave_reward(World.workshop(), actor) then
            caption(screen, "E4CaveClaimed", "钻石星猫已发现", 56)
        else
            actions[#actions + 1] = { "E4CaveClaim", "发现钻石星猫", Hud.gold, claim_cat }
        end
    end
    if #actions > 0 then
        row(screen, actions)
    elseif Lifetime.alive(cave_entry) and near(p, cave_entry.position, 4.1, 2) then
        caption(screen, "E4CaveEntrance", "瀑布秘境 · 在蘑菇边起跳寻找星猫", 56)
    end
end

local function draw(actor, now)
    local screen = hud:begin_frame()
    if not screen then
        interrupt()
    elseif photo:is_open() then
        photo:draw(hud, screen)
    elseif trip and trip.kind == "balloon" then
        render_balloon(screen, trip)
    elseif trip and trip.kind == "parachute" then
        render_parachute(screen, trip)
    elseif ready(actor) then
        local id = station_at(actor)
        if id then render_station(screen, id, now) else render_cave(screen, actor) end
    end
    if screen and notice and now < notice_until and not photo:is_open() then caption(screen, "E4SkyCaveNotice", notice, 103) end
    hud:end_frame()
end

local function update(now)
    if not hud or paused then return end
    try_restore()
    if now >= next_bind then
        next_bind = now + .85
        bind_sky()
        bind_cave()
    end
    cruise(now)
    local actor, focus = Actors.GetLocalActor(), U.Application.isFocused
    local suspended = last_frame and now - last_frame > 1.6
    if focus then lost_focus = nil elseif focused then lost_focus = now end
    last_frame, focused = now, focus
    if suspended or (lost_focus and now - lost_focus > .25) then
        interrupt()
        hud:hide()
        return
    end
    if photo:is_open() then
        if photo_actor ~= actor and photo:close() then photo_actor = nil end
    else
        photo_actor = nil
    end
    if trip then
        if trip.actor ~= actor or (trip.kind ~= "mushroom" and not clock_ready) then
            interrupt(trip.actor ~= actor)
        elseif U.Input.GetKeyDown(U.KeyCode.Escape) then
            return_to_dock(now)
        elseif trip.kind == "balloon" then
            if not Lifetime.alive(trip.boat.seat) then
                interrupt()
            elseif trip.boat.dock ~= trip.station then
                trip.departed = true
            elseif trip.departed then
                return_to_dock(now)
            end
        end
    end
    draw(actor, now)
end

local function follow(now)
    if not trip then return end
    local state = trip
    local x, y, z, arrived
    if state.kind == "parachute" then
        local dt = math.min(.08, now - (state.last or state.started))
        state.last = now
        state.steering = state.steering + (state.turn - state.steering) * math.min(1, dt*3.8)
        local elapsed = now - state.started
        x, y, z, arrived = Vertical.parachute_pose(state.glide, elapsed, state.steering)
        canopy.transform.localScale = V.one * math.min(1, .28 + elapsed*2.6)
        canopy.transform.localRotation = Q.Euler(0, 0, -10*state.steering)
    elseif state.kind == "mushroom" then
        x, y, z, arrived = Vertical.mushroom_pose(state.origin, state.landing, now - state.started, state.ground_launch)
    end
    if x then motion.position = V(x, y, z) - seat_height end
    state.actor.velocity = V.zero
    if not control:follow() then
        interrupt()
    elseif arrived and state.kind == "parachute" then
        flights = flights + 1
        finish(state.target.point)
        boarding_after = now + 1
        note("已安全着陆 · " .. islands[state.target.id], now)
    elseif arrived and state.kind == "mushroom" then
        bounces = bounces + 1
        finish(state.landing)
    end
end

function Start()
    started, preview = U.Time.realtimeSinceStartup, World.preview()
    control, photo = Control.new(), Photo.new()
    hud = Hud.new("VerticalSkyCaveHUD", 278, guard)
end

function Update() guard(update, U.Time.realtimeSinceStartup) end
function LateUpdate() guard(follow, U.Time.realtimeSinceStartup) end

function OnActorDespawned(actor)
    if actor and ((trip and trip.actor == actor) or (recovery and recovery.actor == actor)
        or actor == photo_actor or actor.isLocal) then
        interrupt(true)
        if hud then hud:hide() end
    end
end

function OnActorRespawn(actor)
    if actor and actor.isLocal then interrupt(true) end
end

function OnApplicationPause(value)
    paused = value
    if paused then interrupt(); if hud then hud:hide() end end
end

function OnNetDestroy() interrupt() end

function OnDisable()
    pcall(interrupt)
    for _ = 1, 3 do
        pcall(try_restore)
        if photo and photo:is_open() then pcall(photo.close, photo) end
    end
    pcall(restore_cat_skin)
    if hud then hud:hide() end
end

function OnDestroy()
    OnDisable()
    Lifetime.dispose()
end

function GetVerticalSkyAndCaveSnapshot()
    local out = { phase = trip and trip.kind or "", recovery = recovery ~= nil, clock_ready = clock_ready,
        bounces = bounces, landings = flights, photo = photo and photo:is_open() or false, balloons = {} }
    for i, boat in ipairs(boats) do
        if Lifetime.alive(boat.root) then
            local p = boat.root.position
            out.balloons[i] = { x = p.x, y = p.y, z = p.z, dock = boat.dock, next_island = boat.next_island }
        end
    end
    return out
end
