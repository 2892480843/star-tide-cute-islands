---@displayName 七岛连通
---@var TravelDefinitions:string="[]"
---@var VisualDefinitions:string="{}"

local Registry = require("config.world_registry")
local Link = {}
local rules = Registry.interconnect
local dew, wind, melody, coin = "link_star_dew", "link_wind_ticket", "link_melody_shard", "coin_star"
local progress_bits = { piano=2, harvest=4, nest=8, whale=16 }
local max_rain_claims = 8

local function int(value, limit)
    local n = type(value) == "number" and math.tointeger(value)
    return n and n >= 0 and n <= limit and n or nil
end

local function state(profile)
    profile.world_interconnect = profile.world_interconnect or { progress=0 }
    return profile.world_interconnect
end

function Link.restore(raw)
    if type(raw) ~= "table" then return end
    local progress = int(raw.progress, 31) or 0
    local out = { progress=progress }
    if type(raw.rain) == "table" then
        local claims = {}
        for i = 1, math.min(#raw.rain, max_rain_claims) do
            local row = raw.rain[i]
            if type(row) == "table" and type(row[1]) == "string" and #row[1] > 0 and #row[1] <= 100
                and int(row[2], 2147483647) and row[2] > 0 and int(row[3], 9999999999) and row[3] > 0
                and type(row[4]) == "table" then
                local masks = {}
                local used = false
                for slot = 1, #rules.islands-1 do
                    masks[slot] = int(row[4][slot], (1 << Registry.gameplay.wish.coin_count)-1) or 0
                    used = used or masks[slot] > 0
                end
                if used then claims[#claims+1] = { row[1], row[2], row[3], masks } end
            end
        end
        if #claims > 0 then out.rain = claims end
    end
    if progress > 0 or out.rain then return out end
end

function Link.mark(profile, event)
    local bit = progress_bits[event]
    if not bit then return false end
    local data = state(profile)
    if data.progress & bit ~= 0 then return false end
    data.progress = data.progress | bit
    return true
end

local function done(profile, event)
    local data = profile.world_interconnect
    return data and data.progress & progress_bits[event] ~= 0 or false
end

function Link.quantity(profile, id)
    return profile and profile.inventory_map[id] or 0
end

local function award(profile, id, amount)
    local balance = Link.quantity(profile, id)
    if balance + amount > Registry.items[id].max_stack then return false end
    profile.inventory_map[id], profile.codex[id] = balance + amount, true
    return true
end

local function spend(profile, id, amount)
    local count = Link.quantity(profile, id)
    if count < amount then return false end
    profile.inventory_map[id] = count - amount
    return true
end

local function room_for_coin(profile, amount)
    local reserved = profile.wish_pending and Registry.gameplay.wish.reward or 0
    return Link.quantity(profile, coin) + amount + reserved <= Registry.items[coin].max_stack
end

function Link.caught_fish(profile) return award(profile, dew, 1) end
function Link.finished_course(profile) return award(profile, wind, 1) end
function Link.solved_bells(profile) return award(profile, melody, 1) end

function Link.find_cat(profile, id)
    if profile.cat_found[id] ~= false then return nil, "found" end
    if not award(profile, melody, 1) then return nil, "full" end
    profile.cat_found[id] = true
    return true
end

function Link.water(profile, use_dew, seconds)
    if not use_dew then return seconds end
    if not spend(profile, dew, 1) then return nil, "dew" end
    return rules.dew_seconds
end

function Link.crop_quantity(row)
    return row.link_dew and rules.dew_yield or 1
end

local function fruit(profile)
    local farm = profile and profile.island7_farm
    return farm and farm.fruit
end

function Link.fruit_count(profile)
    local basket = fruit(profile) or {}
    return (basket[rules.fruits[1]] or 0) + (basket[rules.fruits[2]] or 0)
end

local function eat_fruit(profile)
    local basket = fruit(profile) or {}
    for _, id in ipairs(rules.fruits) do
        if (basket[id] or 0) > 0 then
            basket[id] = basket[id] > 1 and basket[id]-1 or nil
            return id
        end
    end
end

Link.fruit_auxiliary = "starfruit"

function Link.aux_count(profile, id)
    if id == Link.fruit_auxiliary then return Link.fruit_count(profile) end
    return Link.quantity(profile, id)
end

function Link.aux_width(id, other)
    if id == Link.fruit_auxiliary then return rules.fruit_width end
    return id and other or 1
end

function Link.use_aux(profile, id)
    if id == Link.fruit_auxiliary then return eat_fruit(profile) end
    return spend(profile, id, 1)
end

function Link.feed(profile, pet_id)
    local pet = pet_id and profile.pets[pet_id]
    if pet_id and (not pet or not pet.owned or profile.active_pet ~= pet_id) then return nil, "pet" end
    if not room_for_coin(profile, rules.pet_reward) then return nil, "full" end
    if not eat_fruit(profile) then return nil, "fruit" end
    if pet then pet.bond = math.min(100, pet.bond + Registry.pets[pet_id].bond_per_pet) end
    award(profile, coin, rules.pet_reward)
    return rules.pet_reward
end

function Link.claw_free(profile) return Link.quantity(profile, wind) > 0 end
function Link.use_claw_ticket(profile) return spend(profile, wind, 1) end
function Link.offer_tickets(slot) return rules.shop_tickets[slot] end

function Link.shop_ticket(profile, slot)
    local reserved = profile.claw_pending and profile.claw_pending.payment == "wind" and 1 or 0
    local cost = Link.offer_tickets(slot)
    if not cost or Link.quantity(profile, wind)-reserved < cost then return nil, "wind" end
    return spend(profile, wind, cost)
end

function Link.redeem_song(profile)
    if not room_for_coin(profile, rules.song_reward) then return nil, "full" end
    if not spend(profile, melody, 1) then return nil, "melody" end
    award(profile, coin, rules.song_reward)
    Link.mark(profile, "piano")
    return rules.song_reward
end

local score = {1,1,5,5,6,6,5,0,4,4,3,3,2,2,1,0,5,5,4,4,3,3,2,0,
               5,5,4,4,3,3,2,0,1,5,8,0}

function Link.song_note(age)
    if age < 0 or age >= rules.song_seconds then return end
    local beat = math.floor(age*#score/rules.song_seconds)+1
    return beat, score[beat]
end

function Link.controller()
    local object = CS.UnityEngine.GameObject.Find("InterconnectL2")
    local binding = object and object:GetDouyinScript("world_interconnect_l2.lua")
    return binding and binding.script
end

function Link.farm_ready(profile)
    local farm = profile.island7_farm
    local harvested = done(profile,"harvest") or Link.fruit_count(profile) > 0
    local assigned = done(profile,"nest") or farm and (next(farm.nests or {}) ~= nil or (farm.pet_coins_collected or 0) > 0)
    return harvested, assigned
end

function Link.journal(profile)
    if not profile then return end
    local badge, flags = profile.badges, profile.expansion_e4 or {}
    local gathered = Link.quantity(profile,"mat_starsand") >= Registry.gameplay.craft.cost
    local released = profile.lanterns_launched > 0
    local lanterns = Link.quantity(profile,"lnt_warm_bun") + Link.quantity(profile,"lnt_peach_cat")
        + Link.quantity(profile,"lnt_jelly_fish") + Link.quantity(profile,"lnt_star_palace")
    if not released then
        if lanterns > 0 then return 1,"wish_station","放飞一盏祈愿天灯" end
        return 1, gathered and "craft_station" or "collect_main_01", gathered and "在炼灯坊炼一盏天灯" or "采集三颗流光星砂"
    end
    if not badge.badge_parkour_wing then return 2,"parkour_start","完成云谷跑酷" end
    if not profile.island6_coaster_completed then return 3,"carnival_coaster_station","搭乘糖果过山车" end
    if not done(profile,"piano") then return 3,"carnival_floor_piano","踩响星光大钢琴" end
    if not badge.badge_race_trophy then return 4,"race_start","沿星轨完成一圈竞速" end
    if not badge.badge_puzzle_bell then
        return 5, profile.west_puzzle_solved and "west_chest" or "chime_order_marker", "解开猫铃并领取星章"
    end
    if not profile.cat_found[rules.west_cat] then return 5,rules.west_cat,"找到打盹星猫" end
    local harvest, nest = Link.farm_ready(profile)
    if not harvest then return 6,"farm_plot_01","种植并收获星果" end
    if not nest then return 6,"farm_nest_01","安排萌宠入驻小窝" end
    if profile.total_fish < 1 then return 7,"fishing_01","在星海成功垂钓" end
    if not flags.cave_rewarded then return 7,"cave_entry","探索水晶洞找到钻石星猫" end
    if done(profile,"whale") then return 9,nil,"环岛手账已完成" end
    return 8,"altar","归返北岛祭坛 点亮五枚星章"
end

function Link.whale_finished(profile)
    return Link.journal(profile) == 8 and Link.mark(profile,"whale")
end

local function rain_claim(profile, room, wave)
    for _, row in ipairs(profile.world_interconnect and profile.world_interconnect.rain or {}) do
        if row[1] == room and row[2] == wave[1] and row[3] == wave[2] then return row end
    end
end

function Link.rain_claimed(profile, room, wave, island, index)
    local row = rain_claim(profile, room, wave)
    return row and (row[4][island-1] & (1 << (index-1))) ~= 0 or false
end

function Link.collect_rain(profile, room, wave, island, index, now)
    local wish = Registry.gameplay.wish
    if type(room) ~= "string" or #room == 0 or #room > 100 or not int(island, #rules.islands) or island < 2
        or not int(index, wish.coin_count) or index < 1 or now < wave[2]+(index-1)*.64+1.10
        or now >= wave[2]+wish.fireworks_seconds or Link.rain_claimed(profile,room,wave,island,index)
        or not room_for_coin(profile,1) then return false end
    local out = state(profile)
    local claims = out.rain or {}
    local row = rain_claim(profile,room,wave)
    if not row then
        for i = #claims, 1, -1 do
            if now >= claims[i][3]+wish.fireworks_seconds then table.remove(claims,i) end
        end
        if #claims >= max_rain_claims then return false end
        local masks = {}
        for i = 1, #rules.islands-1 do masks[i] = 0 end
        row = { room, wave[1], wave[2], masks }
        claims[#claims+1], out.rain = row, claims
    end
    row[4][island-1] = row[4][island-1] | (1 << (index-1))
    return award(profile,coin,1)
end

function Link.firework_sites(routes)
    local sites = {}
    for _, island in ipairs(rules.islands) do sites[#sites+1] = rules.plazas[island] end
    for _, edge in ipairs(routes) do
        if edge.ends[1] == "main" then
            local p = edge.path[math.ceil(#edge.path/2)]
            sites[#sites+1] = {x=p[1],y=p[2],z=p[3]}
        end
    end
    return sites
end

function Link.path(routes, from, target)
    local distance, previous, visited = { [from]=0 }, {}, {}
    while true do
        local step, limit
        for _, id in ipairs(rules.islands) do
            if not visited[id] and distance[id] and (not limit or distance[id] < limit) then step, limit = id, distance[id] end
        end
        if not step then return end
        if step == target then break end
        visited[step] = true
        for _, edge in ipairs(routes) do
            local a,b = table.unpack(edge.ends)
            local next_id = (a == step and b) or (b == step and a)
            local cost = limit + edge.length
            if next_id and (not distance[next_id] or cost < distance[next_id]) then
                distance[next_id], previous[next_id] = cost, { edge=edge, from=step, reverse=b==step }
            end
        end
    end
    local path = {}
    while previous[target] do
        local step = previous[target]
        table.insert(path,1,step)
        target = step.from
    end
    return path
end

-- Scene binding
if ... == "modules.world_interconnect" or not CS or not self then return Link end

local U = CS.UnityEngine
local V = U.Vector3
local logger = require("official.core.logger").create("world-interconnect")

local PAD_RADIUS_SQUARED = 1.52 ^ 2
local PAD_HEIGHT = .40
local ARRIVAL_CLEARANCE = .13
local BOARD_INTERVAL = .05
local EASE_DELAY = .24

local rides = {}
local traveller, trip
local wait_for_exit = false
local next_board_sample = 0
local visuals
local next_visual_sample = 0

local altar_badges = {
    main = "badge_craft_lantern", east = "badge_parkour_wing", west = "badge_puzzle_bell",
    south = "badge_fishing_pearl", north = "badge_race_trophy",
}

local function find_descendant(root, name)
    if root.name == name then return root end
    local direct = root:Find(name)
    if direct then return direct end
    for i = 0, root.childCount - 1 do
        local found = find_descendant(root:GetChild(i), name)
        if found then return found end
    end
end

local function init_visuals()
    local definition = dkjson.decode(VisualDefinitions or "{}")
    if type(definition) ~= "table" or not definition.beams then return end
    visuals = { beams = {}, rings = {}, edges = definition.edges, all_lit = false }
    for _, row in ipairs(definition.beams) do
        local focus = find_descendant(self.transform, "beam_" .. row.island)
        local spark = focus and find_descendant(focus, "spark_" .. row.island)
        if focus and spark then
            local controls = {}
            for i, at in ipairs(row.path) do controls[i] = V(at[1], at[2], at[3]) end
            visuals.beams[#visuals.beams+1] = {
                island = row.island, focus = focus, spark = spark, controls = controls,
                period = row.seconds, phase = #visuals.beams * .173,
            }
            focus.gameObject:SetActive(false)
        else
            logger:warnOnce("energy-" .. row.island, "Missing starlight beam", row.island)
        end
    end
    for _, name in ipairs({ "Lift_Up", "Lift_Down" }) do
        local pad = find_descendant(self.transform, name)
        if pad then
            for i, band in ipairs({ "AirflowLow", "AirflowMiddle", "AirflowHigh" }) do
                local ring = find_descendant(pad, band)
                if ring then visuals.rings[#visuals.rings+1] = { node = ring, phase = (i-.5)/3 } end
            end
        end
    end
    visuals.crown = find_descendant(self.transform, "altar_convergence_crown")
    if visuals.crown then visuals.crown.gameObject:SetActive(false) end
end

-- Draw each player's sky from the same saved records the altar and attractions already use.
local function visual_progress(actor)
    if not actor or not actor.isLocal then return end
    local host = U.GameObject.Find("星潮萌岛五岛白盒")
    local script = host and host:GetDouyinScript("lantern_workshop.lua")
    local workshop = script and script.script
    if workshop and workshop.GetExpansionProfile then return workshop.GetExpansionProfile(actor) end
end

local function unlocked(profile, island)
    if not profile then return false end
    local badge = altar_badges[island]
    if badge then return profile.altar_slots and profile.altar_slots[badge] == true end
    if island == "carnival" then return profile.island6_coaster_completed == true end
    local farm = profile.island7_farm
    if island == "pet_farm" and farm then
        local harvest,nest=Link.farm_ready(profile)
        return (farm.pet_coins_collected or 0)>0 or harvest and nest
    end
end

local function update_visuals(actor, now)
    if not visuals then return end
    if now >= next_visual_sample then
        next_visual_sample = now + .24
        local profile = visual_progress(actor)
        local all = #visuals.beams == 7
        for _, beam in ipairs(visuals.beams) do
            local enabled = unlocked(profile, beam.island) == true
            if beam.focus.gameObject.activeSelf ~= enabled then beam.focus.gameObject:SetActive(enabled) end
            all = all and enabled
        end
        visuals.all_lit = all
        local crown = visuals.crown
        if crown and crown.gameObject.activeSelf ~= all then crown.gameObject:SetActive(all) end
    end
    for _, beam in ipairs(visuals.beams) do
        if beam.focus.gameObject.activeSelf then
            local t = (now/beam.period + beam.phase) % 1
            local u, c = 1-t, beam.controls
            beam.spark.position = c[1]*(u^3) + c[2]*(3*u*u*t) + c[3]*(3*u*t*t) + c[4]*(t^3)
        end
    end
    for _, ring in ipairs(visuals.rings) do
        local step = now/3.6 + ring.phase
        local rise = step % 1
        local scale = (.88+.11*rise) * math.max(.003, math.min(1, rise/.105, (1-rise)/.115))
        ring.node.localPosition = V(0, .509+1.63*rise, 0)
        ring.node.localRotation = U.Quaternion.Euler(0, (step*360)%360, 0)
        ring.node.localScale = V(scale,scale,scale)
    end
end

function GetInterconnectRoutes()
    return visuals and visuals.edges
end

function GetInterconnectVisualSnapshot()
    if not visuals then return end
    local result = { beams = {}, rings = #visuals.rings, all_lit = visuals.all_lit }
    for _, beam in ipairs(visuals.beams) do result.beams[beam.island] = beam.focus.gameObject.activeSelf end
    return result
end

local function pad_at(position)
    for _, ride in ipairs(rides) do
        local p = ride.start
        local dx, dz = position.x - p.x, position.z - p.z
        if dx * dx + dz * dz <= PAD_RADIUS_SQUARED and math.abs(position.y - p.y) <= PAD_HEIGHT then
            return ride
        end
    end
end

local function restore_controls(state)
    local actor = state.actor
    if not actor or not actor.gameObject then return end
    if actor.gravityScale == 0 then actor.gravityScale = state.gravity end
    actor.velocity = V.zero
    actor:Immobilize(false)
end

local function finish_trip(completed)
    local state = trip
    if not state then return end
    trip = nil
    wait_for_exit = true
    restore_controls(state)
    if completed then logger:info("Arrived", state.ride.id) end
end

local Hud = require("runtime.expansion_hud")
local World = require("runtime.expansion_world")
local Lifetime = require("runtime.lifetime")
local guide_definition = [==[{}]==]
local routes, festival, hud, guide, dots, guide_color, sparks, hearts, dance
local task, notice, notice_until, next_task = nil, nil, 0, 0
local cats = {}
local ignore_triggers = U.QueryTriggerInteraction.Ignore
local guide_range = 32

local function point(p)
    return V(p[1] or p.x, p[2] or p.y, p[3] or p.z)
end

local function near(a, b, radius) return b and (a-b).sqrMagnitude <= radius^2 end
local function can_interact(actor) return World.can_act(actor) and actor:IsGrounded() end
local function safe_link(action, now)
    local ok, err = pcall(action,now)
    if not ok then logger:warnOnce("island-links",tostring(err)) end
end

local function ground_at(p, above, below)
    local hits=U.Physics.RaycastAll(p+V(0,above,0),V.down,above+below,-1,ignore_triggers)
    local best,distance
    for i=0,hits.Length-1 do
        local hit=hits:GetValue(i)
        local delta=math.abs(hit.point.y-p.y)
        if hit.normal.y>=.59 and (not distance or delta<distance) then best,distance=hit.point,delta end
    end
    return best
end

local function walkable(from, candidate)
    local p=ground_at(candidate,1.3,1.35)
    if not p or math.abs(p.y-from.y)>1.55 then return end
    local clearance=U.Physics.OverlapCapsule(p+V(0,.42,0),p+V(0,1.48,0),.28,-1,ignore_triggers)
    if clearance.Length>0 then return end
    local offset=p-from
    if offset.magnitude>.05 and U.Physics.Raycast(from+V(0,.76,0),offset.normalized,offset.magnitude,-1,ignore_triggers) then return end
    for _, region in ipairs({Registry,Registry.expansion}) do
        for _, pad in ipairs(region.portal_pads) do
            local q=region.anchors[pad.id].position
            if math.abs(q.y-p.y)<1.4 and (q.x-p.x)^2+(q.z-p.z)^2<2.4^2 then return end
        end
    end
    return p
end

local turns={0,.48,-.48,.96,-.96,1.48,-1.48,2.0,-2.0}
local function approach(from, target)
    local points, length = {}, 0
    while #points<24 and length<guide_range do
        local delta=target-from
        local planar=math.sqrt(delta.x^2+delta.z^2)
        if planar<1.05 then return points,math.abs(delta.y)<1.2 end
        local heading=math.atan(delta.z,delta.x)
        local step=math.min(1.58,planar)
        local next_point, best
        for _, angle in ipairs(turns) do
            local direction=heading+angle
            local next_guess=from+V(step*math.cos(direction),math.max(-.95,math.min(.95,delta.y*step/planar)),step*math.sin(direction))
            local candidate=walkable(from,next_guess)
            if candidate and (#points<3 or not near(candidate,points[#points-2],1.20)) then
                local score=(candidate-target).magnitude+math.abs(angle)*.16
                if not best or score<best then next_point,best=candidate,score end
                if angle==0 then break end
            end
        end
        if not next_point then break end
        length=length+(next_point-from).magnitude
        points[#points+1],from=next_point,next_point
    end
    return points,false
end

local function island_at(p)
    local best,island
    for _, id in ipairs(rules.islands) do
        local c=(Registry.islands[id] or Registry.expansion.islands[id]).center
        local distance=(p.x-c.x)^2+(p.z-c.z)^2+4*(p.y-c.y)^2
        if not best or distance<best then best,island=distance,id end
    end
    return island
end

local targets = { carnival_coaster_station="carnival", carnival_floor_piano="carnival",
    farm_plot_01="pet_farm", farm_nest_01="pet_farm" }

local function target_position(id, origin)
    local node=World.find(id)
    local anchor=Registry.anchors[id] or Registry.expansion.anchors[id]
    local position=node and node.position or anchor and point(anchor.position)
    if id=="race_start" then
        local ramp_from,ramp_to=point(Registry.race.ramp_from),point(Registry.race.ramp_to)
        if origin.y<39.8 then
            position=(origin.y>32.6 or near(origin,ramp_from,3.2)) and ramp_to or ramp_from
        elseif origin.x>16 and origin.z>-174 then position=V(23,41,-181) end
    end
    return position,targets[id] or anchor and anchor.island
end

local function bridge_at(p)
    local best,route,index=2.55^2,nil,nil
    for _, edge in ipairs(routes) do
        for i=4,#edge.path-3 do
            local q=edge.path[i]
            local d=(p.x-q[1])^2+(p.z-q[3])^2+2*(p.y-q[2])^2
            if d<best then best,route,index=d,edge,i end
        end
    end
    return route,index
end

local function remaining(a,b)
    local length=0
    for _,step in ipairs(Link.path(routes,a,b) or {}) do length=length+step.edge.length end
    return length
end

local function append_deck(path,data,start,reverse)
    for i=start,reverse and 1 or #data.path,reverse and -1 or 1 do path[#path+1]=point(data.path[i]) end
    return path,data.id
end

local function plan(origin,id)
    local target,destination=target_position(id,origin)
    if not target or not destination then return {} end
    local bridge,index=bridge_at(origin)
    if bridge then
        local f=index/#bridge.path
        local reverse=remaining(bridge.ends[1],destination)+bridge.length*f
            <remaining(bridge.ends[2],destination)+bridge.length*(1-f)
        return append_deck({},bridge,index,reverse)
    end
    local chain=Link.path(routes,island_at(origin),destination)
    local step=chain and chain[1]
    if not step then return approach(origin,target) end
    local edge=step.edge
    local start=step.reverse and #edge.path or 1
    local entrance=point(edge.path[start])
    if near(origin,entrance,2.45) then return append_deck({},edge,start,step.reverse) end
    local sign=point(edge.signs[step.reverse and 2 or 1])
    sign=sign+(entrance-sign).normalized*.95
    local points,reached
    if near(origin,sign,2.5) then points,reached=approach(origin,entrance)
    else
        points,reached=approach(origin,sign)
        if reached then
            local connector,joined=approach(points[#points] or origin,entrance)
            for _, pos in ipairs(connector) do points[#points+1]=pos end
            reached=joined
        end
    end
    if reached then return append_deck(points,edge,start,step.reverse) end
    return points,edge.id
end

local function hide_guide()
    if dots then for _, instance in ipairs(dots) do instance:SetActive(false) end end
end

local function paint_guide(origin, now)
    if now>=guide.until_time then guide=nil; hide_guide(); return end
    if now>=guide.sample_at then
        guide.sample_at=now+.72
        local raw, edge=plan(origin,guide.target)
        guide.points,guide.bridge={},type(edge)=="string" and edge or nil
        local distance,last=0,origin
        for _, pos in ipairs(raw) do
            distance=distance+(pos-last).magnitude
            if distance>guide_range or #guide.points==25 then break end
            local ground=ground_at(pos,.66,.74)
            if not ground then break end
            guide.points[#guide.points+1],last=ground+V(0,.082,0),pos
        end
    end
    for i=1,25 do
        local p=guide.points[i]
        if p and not dots[i] then dots[i]=Lifetime.keep(World.primitive("IslandGuideGlow_"..i,U.PrimitiveType.Sphere,nil,guide_color,V.one)) end
        local dot=dots[i]
        if dot then
            if p then
                local pulse=.14+.22*math.max(0,math.sin(now*9-i*.8))^2
                dot.transform.position,dot.transform.localScale=p,V(pulse,.055,pulse)
            end
            dot:SetActive(p~=nil)
        end
    end
end

local function message(line, now) notice,notice_until=line,now+2.6 end

function GetFestivalSites() return festival end
function GetInterconnectJournal() return task end

function RequestInterconnectGuide()
    local actor=CS.DouyinActorService.GetLocalActor()
    if not routes or not task or not task.target or not can_interact(actor) then return false end
    local now=U.Time.realtimeSinceStartup
    guide={target=task.target,until_time=now+Registry.gameplay.guidance_seconds,sample_at=0,points={}}
    return true
end

function GetInterconnectGuideSnapshot()
    if not guide then return end
    local samples={}
    for i,p in ipairs(guide.points) do samples[i]={p.x,p.y,p.z} end
    return {target=guide.target,bridge=guide.bridge,points=samples,seconds=math.max(0,guide.until_time-U.Time.realtimeSinceStartup)}
end

local star_colors={U.Color32(255,200,98,255),U.Color32(249,142,187,255),U.Color32(144,224,255,255),
    U.Color32(193,156,255,255),U.Color32(255,240,182,255)}

function EmitInterconnectNote(p,index)
    if not sparks then
        local emitter=Lifetime.keep(U.GameObject("IslandLinkMusicFireworks"))
        sparks=emitter:AddComponent(typeof(U.ParticleSystem))
        local main,emission=sparks.main,sparks.emission
        main.maxParticles,main.playOnAwake=120,false
        main.simulationSpace,main.gravityModifierMultiplier=U.ParticleSystemSimulationSpace.World,.36
        emission.enabled=false
        local renderer=emitter:GetComponent(typeof(U.ParticleSystemRenderer))
        renderer.sharedMaterial=Lifetime.keep(U.Material(U.Shader.Find("Sprites/Default")))
    end
    local emit=U.ParticleSystem.EmitParams()
    emit.position=p+V(0,.45,0)
    for i=1,17 do
        local t=i*2.39996
        emit.velocity=V(math.cos(t)*2.9,1.25+(i%5)*.52,math.sin(t)*2.9)
        emit.startColor=star_colors[(i+index-2)%#star_colors+1]
        emit.startLifetime,emit.startSize=.75+(i%5)*.12,.11+(i%3)*.06
        sparks:Emit(emit,1)
    end
end

local function heart_nodes()
    local result,color={},World.material(U.Color(.99,.35,.59,1))
    for i=1,4 do
        local root=Lifetime.keep(U.GameObject("IslandLinkPetHeart_"..i))
        local left=World.primitive("Lobe",U.PrimitiveType.Sphere,root.transform,color,V(.21,.21,.10))
        local right=World.primitive("Lobe",U.PrimitiveType.Sphere,root.transform,color,V(.21,.21,.10))
        local center=World.primitive("Point",U.PrimitiveType.Cube,root.transform,color,V(.18,.18,.075))
        left.transform.localPosition,right.transform.localPosition=V(-.08,.055,0),V(.08,.055,0)
        center.transform.localPosition,center.transform.localRotation=V(0,-.035,0),U.Quaternion.Euler(0,0,45)
        root:SetActive(false)
        result[i]=root
    end
    return result
end

local function dancing(now)
    if not dance then return end
    local age,target=now-dance.start,dance.node
    if age>=1.48 or not Lifetime.alive(target) then
        if Lifetime.alive(target) then target.localScale,target.localRotation=dance.scale,dance.rotation end
        for _,heart in ipairs(hearts) do heart:SetActive(false) end
        dance=nil
        return
    end
    local bounce=math.sin(age*15)*.13
    local s=dance.scale
    target.localScale=V(s.x*(1-bounce),s.y*(1+bounce),s.z*(1-bounce))
    target.localRotation=dance.rotation*U.Quaternion.Euler(0,math.sin(age*13)*24,math.sin(age*9)*11)
    local camera=CS.DouyinCameraService.GetCamera()
    for i,heart in ipairs(hearts) do
        local t=age-(i-1)*.13
        if t>0 then
            heart.transform.position=target.position+V((i-2.5)*.25+.13*math.sin(t*5+i),.80+t*.78,0)
            if camera then heart.transform.rotation=camera.transform.rotation end
            heart:SetActive(true)
        end
    end
end

local function pet_at(actor,profile)
    local follower=profile.active_pet~="" and World.find("star_cat_active_pet")
    if follower and near(actor.position,follower.position,3.5) then return follower,profile.active_pet end
    local resident=cats[rules.south_pet]
    if Lifetime.alive(resident) and near(actor.position,resident.position,3.25) then return resident end
end

local function feed_pet(now)
    local actor=CS.DouyinActorService.GetLocalActor()
    local workshop=World.workshop()
    if not can_interact(actor) or not workshop or dance then return end
    local profile=workshop.GetExpansionProfile(actor)
    if not profile then return end
    local pet,id=pet_at(actor,profile)
    if not pet then return end
    local coins,reason=workshop.CommitExpansionProfile(actor,function(current) return Link.feed(current,id) end)
    if coins then
        hearts=hearts or heart_nodes()
        dance={node=pet,start=now,scale=pet.localScale,rotation=pet.localRotation}
        message(("萌宠爱心舞  星光币 +%d"):format(coins),now)
    else
        message(reason=="fruit" and "去农场收获星果" or (reason=="full" and "星光币已满" or "暂时无法喂食"),now)
    end
end

local function wake_cat(id, now)
    local actor=CS.DouyinActorService.GetLocalActor()
    local workshop,node=World.workshop(),cats[id]
    if not can_interact(actor) or not workshop or not Lifetime.alive(node) or not near(actor.position,node.position,3) then return end
    local ok,reason=workshop.CommitExpansionProfile(actor,function(profile) return Link.find_cat(profile,id) end)
    if ok then
        EmitInterconnectNote(node.position,2)
        message("找到打盹星猫  音律星片 +1",now)
    elseif reason=="full" then message("音律星片已满",now) end
end

local function draw_links(actor,profile,workshop,now)
    local screen=hud:begin_frame()
    if screen and can_interact(actor) and not U.GameObject.Find("FarmPanel") and not U.GameObject.Find("SevenIslandPanel") then
        local width=math.min(240,screen.lane_right-screen.lane_left)
        local x,y=screen.center-width/2,screen.bottom-174
        if width>=56 and y>=screen.top+65 then
            for _,id in ipairs(Registry.cats) do
                local node=cats[id]
                if not profile.cat_found[id] and Lifetime.alive(node) and near(actor.position,node.position,3) then
                    hud:button("IslandFindCat","轻唤打盹星猫",x,y,width,56,Hud.gold,function(t) wake_cat(id,t) end)
                    y=y-60
                    break
                end
            end
            if not dance and y>=screen.top+65 and pet_at(actor,profile) then
                hud:button("IslandFeedFruit",("喂星果  %d"):format(Link.fruit_count(profile)),x,y,width,56,Hud.mint,feed_pet)
            end
            if task and task.index==8 and near(actor.position,point(Registry.anchors.altar.position),7) then
                local ready=true
                for _,id in ipairs(Registry.badge_order) do ready=ready and profile.altar_slots[id]==true end
                if ready then
                    hud:button("IslandReplayWhale","唤醒星鲸",x,y,width,56,Hud.gold,
                        function() workshop.ReplayInterconnectWhale(actor) end)
                end
            end
        end
    end
    if screen and notice and now<notice_until then
        local w=math.min(360,screen.lane_right-screen.lane_left)
        hud:label("IslandLinkNotice",notice,screen.center-w/2,screen.top+63,w,47,22)
    end
    hud:end_frame()
end

local function init_gameplay()
    local data=dkjson.decode(guide_definition)
    if type(data)~="table" or not data.routes then return end
    routes=data.routes
    festival=Link.firework_sites(routes)
    hud=Hud.new("IslandLinkInteractions",249,safe_link)
    guide_color=Lifetime.keep(U.Material(U.Shader.Find("Sprites/Default")))
    guide_color.color=U.Color(1,.82,.40,1)
    dots={}
end

local function update_links(actor, now)
    dancing(now)
    local workshop=World.workshop()
    local profile=workshop and workshop.GetExpansionProfile and workshop.GetExpansionProfile(actor)
    if not profile or not actor then
        task=nil
        if guide then guide=nil; hide_guide() end
        hud:hide()
        return
    end
    if now>=next_task then
        next_task=now+.30
        for _,id in ipairs(Registry.cats) do
            if not Lifetime.alive(cats[id]) then cats[id]=World.find(id) end
        end
        local index,id,hint=Link.journal(profile)
        task={index=index,target=id,title=rules.stops[index] or "环岛手账已完成",hint=hint}
        if guide and id and id~=guide.target then guide.target,guide.sample_at=id,0 end
    end
    if guide then
        if can_interact(actor) then paint_guide(actor.position,now) else guide=nil; hide_guide() end
    end
    draw_links(actor,profile,workshop,now)
end

local function stop_links()
    guide,task=nil,nil
    hide_guide()
    if hud then hud:hide() end
    if sparks then sparks:Clear() end
    if dance then dancing(dance.start+2) end
end

function Start()
    init_visuals()
    if visuals then init_gameplay() end
    local definitions = dkjson.decode(TravelDefinitions)
    if type(definitions) ~= "table" then
        logger:warnOnce("definitions", "Invalid inter-island travel definitions")
        return
    end
    for _, entry in ipairs(definitions) do
        local root = self.transform:Find(entry.id)
        local start = root and root:Find("Board")
        local finish = root and root:Find("Land")
        local first = root and root:Find("CurveA")
        local last = root and root:Find("CurveB")
        if start and finish and first and last and type(entry.seconds) == "number" and entry.seconds > 0 then
            rides[#rides+1] = {
                id = entry.id, duration = entry.seconds, start = start.position, finish = finish.position,
                first = first.position, last = last.position,
            }
        else
            logger:warnOnce(entry.id, "Missing travel anchors", entry.id)
        end
    end
end

local function fly(state, now)
    local actor, ride = state.actor, state.ride
    -- Ease the time on the authored path so boarding and landing have no speed discontinuity.
    local progress = math.min(1, (now - state.started) / ride.duration)
    local t = progress * progress * (3 - 2 * progress)
    local u = 1 - t
    actor.velocity = V.zero
    actor.position = state.origin * (u^3) + ride.first * (3*u*u*t)
        + ride.last * (3*u*t*t) + (ride.finish + V(0, ARRIVAL_CLEARANCE, 0)) * (t^3)
    if progress >= 1 then finish_trip(true) end
end

function LateUpdate()
    local actor = CS.DouyinActorService.GetLocalActor()
    local now = U.Time.realtimeSinceStartup
    update_visuals(actor, now)
    if routes then safe_link(function() update_links(actor,now) end,now) end
    if #rides == 0 then return end
    if traveller ~= actor then
        finish_trip(false)
        traveller, wait_for_exit = actor, false
    end
    if not actor or not actor.isLocal or not actor.gameObject then return end
    if trip then
        fly(trip, now)
        return
    end
    if now < next_board_sample then return end
    next_board_sample = now + BOARD_INTERVAL
    local ride = pad_at(actor.position)
    if not ride then
        wait_for_exit = false
        return
    end
    if wait_for_exit or not actor:IsGrounded() or not actor:CanMove() or actor:IsSitting() or actor:IsFlying() then return end
    trip = { ride = ride, actor = actor, started = now, origin = actor.position, gravity = actor.gravityScale }
    actor:StopMove()
    actor:Immobilize(true)
    actor.gravityScale = 0
    wait_for_exit = true
    next_board_sample = now + ride.duration + EASE_DELAY
    logger:info("Boarded", ride.id)
end

function OnActorDespawned(actor)
    if trip and trip.actor == actor then finish_trip(false) end
end

function OnDisable()
    finish_trip(false)
    stop_links()
end

function OnDestroy()
    OnDisable()
    Lifetime.dispose()
end
