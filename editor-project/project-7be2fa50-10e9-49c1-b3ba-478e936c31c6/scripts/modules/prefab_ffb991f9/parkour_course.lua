---@id 45d8ea19-c257-4e8a-92b5-3c341dce92a7
---@sourceScriptId 75650099-e4c1-4cb8-98d9-04bb9a5cb616
---@referenceName parkour_course.lua

local Registry = (function()
local function point(x, y, z)
    return { x = x, y = y, z = z }
end

local Registry = {
    title = "星潮萌岛：奇幻浮空大世界",
    palette = {
        night = "#2B3570", cream = "#FFF8EE", peach = "#FF9EB5",
        celadon = "#4AE3D6", wood = "#8C583A", gold = "#FFD15C",
        lavender = "#AD9BEC", blue = "#7BACE8", cloud = "#D7D9FA",
    },
    world = {
        avatar_height_m = 1.65, door_height_multiplier = 2.4, max_step_multiplier = 0.35,
        grid_m = 0.5, fall_below_y = -20, rescue_seconds = 1,
        teleport_seconds = 1, teleport_radius_m = 2.05, teleport_rearm_seconds = 0.65,
        min_span_m = 375, max_span_m = 425, max_capacity_percent = 78,
        building_min_faces = 10000, building_max_faces = 30000, prop_limit_exclusive = 4000,
    },
    hud = { corner_width = 0.22, corner_height = 0.45, touch_target_px = 56, debounce_seconds = 0.30 },
    island_order = { "main", "east", "west", "south", "north" },
    islands = {
        main = { name = "糖云萌灯市", center = point(0, 0, 0), radius_x = 65, radius_z = 60,
            floor = "#EADAF0", rock = "#A094CF", portal = "#FFD15C" },
        east = { name = "彩虹弹跳云谷", center = point(140, 10, 0), radius_x = 54, radius_z = 39,
            floor = "#BAE8E7", rock = "#83AAD2", portal = "#4AE3D6" },
        west = { name = "听风猫铃谜境", center = point(-140, 5, 0), radius_x = 51, radius_z = 38,
            floor = "#DDD0F6", rock = "#9B89C4", portal = "#AD9BEC" },
        south = { name = "星海垂钓与萌宠湾", center = point(0, -12, 145), radius_x = 41, radius_z = 50,
            floor = "#FFE1E5", rock = "#B894CB", portal = "#FF9EB5" },
        north = { name = "观星游乐云顶", center = point(0, 32, -155), radius_x = 49, radius_z = 46,
            floor = "#CBD9F7", rock = "#8F9CCD", portal = "#7BACE8" },
    },
    wishes = {
        "逢考必过", "Offer拿捏", "夜灯长明", "烦恼清零", "同频好友", "代码零Bug", "热爱常在", "好运送达",
    },
    quests = {
        { id = "q1", event = "starsand_collected", target = 3, text = "收集三颗流光星砂", anchor = "collect_main_01" },
        { id = "q2", event = "craft_badge_earned", target = 1, text = "在百工炼灯坊获得百工星灯", anchor = "craft_station" },
        { id = "q3", event = "lantern_launched", target = 1, text = "放飞一盏祈愿天灯", anchor = "wish_station" },
        { id = "q4", event = "badges_earned", target = 5, text = "集齐五枚星章", anchor = "teleport_hub" },
        { id = "q5", event = "altar_awakened", target = 1, text = "在观星祭坛唤醒星鲸", anchor = "altar" },
    },
    gameplay = {
        guidance_seconds = 8,
        collect = { radius = 2.5, respawn_seconds = 30 },
        craft = { cost = 3, seconds = 15, quench_count = 3, perfect_width = 0.14,
            auxiliary_width_multiplier = 1.35, pity_attempt = 4, radius = 3,
            sweep_seconds = 1.75, teal_width = 0.36 },
        claw = {
            target_seconds = 20, daily_free = 3, coin_cost = 5, pool_size = 8,
            radius = 3, speed = 1.10, limit_x = 1.30, limit_z = .72,
            catch_radius = .43, grab_seconds = 2.8, chute = point(1.57, 1.23, -.63),
            chute_exit = point(1.275, .71, -1.59),
            pool_species = { "pet_star_cat", "pet_cloud_bunny", "pet_lantern_fish", "pet_biscuit_turtle" },
            slots = {
                point(-1.04,1.52,-.40), point(-1.04,1.52,.45),
                point(-.35,1.52,-.40), point(-.35,1.52,.45),
                point(.35,1.52,-.40), point(.35,1.52,.45),
                point(1.04,1.52,-.40), point(1.04,1.52,.45),
            },
        },
        fishing = { reel_seconds_min = 8, reel_seconds_max = 12, badge_at_catches = 5 },
        levels = { checkpoint_count = 4, parkour_count = 12 },
        altar = { show_seconds = 18, fireworks = 16, review_seconds = 8 },
        wish = {
            radius = 3, pool_size = 30, threshold = 10, fireworks_seconds = 20,
            reward = 10, coin_count = 12, photo_seconds = 3,
        },
        photo_spots = 6,
    },
}

local function entry(name, kind, max_stack, rarity)
    return { name = name, kind = kind, max_stack = max_stack, rarity = rarity }
end

Registry.items = {
    coin_star = entry("星光币", "currency", 999999),
    mat_starsand = entry("流光星砂", "material", 99),
    mat_cloud_sugar = entry("棉花糖云晶", "material", 30),
    mat_celadon_star = entry("琉璃星片", "material", 30),
    lnt_warm_bun = entry("暖团天灯", "lantern", 50, "r"),
    lnt_peach_cat = entry("蜜桃猫灯", "lantern", 50, "r"),
    lnt_jelly_fish = entry("果冻星鱼灯", "lantern", 50, "sr"),
    lnt_star_palace = entry("星宫天灯", "lantern", 50, "sr"),
    badge_craft_lantern = entry("百工星灯", "badge", 1),
    curio_craft_lantern = entry("百工珍藏灯", "curio", 50, "ssr"),
    badge_parkour_wing = entry("弹跳星章", "badge", 1),
    badge_puzzle_bell = entry("灵韵星章", "badge", 1),
    badge_fishing_pearl = entry("汐光星章", "badge", 1),
    badge_race_trophy = entry("极速星章", "badge", 1),
    pet_star_cat = entry("星光团子猫", "pet", 1),
    pet_cloud_bunny = entry("棉花云兔", "pet", 1),
    pet_lantern_fish = entry("胖胖灯笼鱼", "pet", 1),
    pet_biscuit_turtle = entry("脆脆星龟", "pet", 1),
    pet_jelly_whale = entry("果冻小云鲸", "pet", 1),
    pet_bell_fox = entry("铃铛耳小狐", "pet", 1),
    fish_star = entry("小星鱼", "fish", 99, "common"),
    fish_peach_jelly = entry("蜜桃水母", "fish", 99, "common"),
    fish_candy_seahorse = entry("糖果海马", "fish", 99, "common"),
    fish_glow_puffer = entry("荧光团子豚", "fish", 99, "rare"),
    fish_moon_koi = entry("月光锦鲤", "fish", 99, "rare"),
    fish_rainbow_lantern = entry("彩虹灯笼鱼", "fish", 99, "rare"),
    fish_sunken_chest = entry("沉星宝箱", "fish", 99, "rare"),
    fish_galaxy_whale = entry("银河胖胖鲸", "fish", 99, "legendary"),
    car_cat_scooter = entry("灵巧星猫滑板车", "vehicle", 1),
    car_cloud_kart = entry("均衡云朵卡丁车", "vehicle", 1),
    car_candy_rocket = entry("极速糖果火箭车", "vehicle", 1),
    mount_star_kite = entry("星光飞鸢", "vehicle", 1, "legendary"),
}

Registry.pet_ids = {
    "pet_star_cat", "pet_cloud_bunny", "pet_lantern_fish",
    "pet_biscuit_turtle", "pet_jelly_whale", "pet_bell_fox",
}
Registry.pets = {
    pet_star_cat = { source = "claw", bond_per_pet = 3, coin_per_pet = 2 },
    pet_cloud_bunny = { source = "claw", bond_per_pet = 3, coin_per_pet = 2 },
    pet_lantern_fish = { source = "fishing", bond_per_pet = 4, coin_per_pet = 3 },
    pet_biscuit_turtle = { source = "claw", bond_per_pet = 3, coin_per_pet = 2 },
    pet_jelly_whale = { source = "fishing", bond_per_pet = 4, coin_per_pet = 4 },
    pet_bell_fox = { source = "claw", bond_per_pet = 3, coin_per_pet = 2 },
}
Registry.fish_ids = {
    "fish_star", "fish_peach_jelly", "fish_candy_seahorse", "fish_glow_puffer",
    "fish_moon_koi", "fish_rainbow_lantern", "fish_sunken_chest", "fish_galaxy_whale",
}
Registry.fish_sizes = { "normal", "shiny", "giant" }
Registry.fishing_weights = {
    fish_star = 32, fish_peach_jelly = 25, fish_candy_seahorse = 19, fish_glow_puffer = 11,
    fish_moon_koi = 6, fish_rainbow_lantern = 4, fish_sunken_chest = 2, fish_galaxy_whale = 1,
}
Registry.race_order = { "car_cat_scooter", "car_cloud_kart", "car_candy_rocket" }
Registry.vehicles = {
    car_cat_scooter = { max_speed = 12, acceleration = 16, steering = 1.28, grip = 1.20, braking = 1.12, mass = 52 },
    car_cloud_kart = { max_speed = 15, acceleration = 15, steering = 1.03, grip = 0.86, braking = 1.00, mass = 84 },
    car_candy_rocket = { max_speed = 19, acceleration = 20, steering = 0.77, grip = 0.68, braking = 0.83, mass = 115 },
    mount_star_kite = { speed_multiplier = 1.45, jump_multiplier = 1.65, glide = true },
}

Registry.anchors = {}
local function anchor(id, island, x, y, z, kind, surface)
    Registry.anchors[id] = { island = island, position = point(x,y,z), kind = kind, surface = surface or island }
end

anchor("spawn", "main", 0, 0, -34, "spawn")
anchor("cloud_gate", "main", 0, 0, -25, "landmark")
anchor("teleport_hub", "main", 0, 0, -7, "sign")
anchor("star_cat_square", "main", 0, 0, 6, "landmark")
anchor("craft_station", "main", -22, 0, 12, "station")
anchor("claw_station", "main", -21, 0, -2, "station")
anchor("wish_station", "main", 22, 0, 14, "station")
anchor("zip_return", "main", 40, 0, -4, "zip")

Registry.teleport_destinations = {
    main = "arrival_main", east = "arrival_east", west = "arrival_west",
    south = "arrival_south", north = "arrival_north",
}
anchor("arrival_main", "main", 0, 0, -30, "arrival")
anchor("arrival_east", "east", 108, 10, -7, "arrival")
anchor("arrival_west", "west", -110, 5, -8, "arrival")
anchor("arrival_south", "south", 0, -12, 119, "arrival")
anchor("arrival_north", "north", 0, 32, -176, "arrival")
Registry.portal_pads = {}
local function portal(id, island, x, y, z, destination, sign)
    anchor(id, island, x, y, z, "portal")
    Registry.portal_pads[#Registry.portal_pads + 1] = { id = id, destination = destination, sign = sign }
end
portal("gate_to_west", "main", -16, 0, -12, "west", 1)
portal("gate_to_south", "main", -8, 0, -12, "south", 2)
portal("gate_to_main", "main", 0, 0, -12, "main", 3)
portal("gate_to_north", "main", 8, 0, -12, "north", 4)
portal("gate_to_east", "main", 16, 0, -12, "east", 5)
portal("return_from_east", "east", 109, 10, -14, "main", 3)
portal("return_from_west", "west", -111, 5, -15, "main", 3)
portal("return_from_south", "south", 7, -12, 120, "main", 3)
portal("return_from_north", "north", 8, 32, -177, "main", 3)

Registry.collect_points = {}
local function collect(id, island, x, y, z, item)
    anchor(id, island, x,y,z, "collect")
    Registry.collect_points[#Registry.collect_points+1] = { id=id, item=item }
end
for i, p in ipairs({ {-4,-21},{4,-20},{-7,-3},{7,-2},{-9,12},{9,12},{-9,23},{11,26} }) do
    collect(string.format("collect_main_%02d",i), "main",p[1],0,p[2],"mat_starsand")
end
collect("collect_east_01", "east", 111,10,5,"mat_cloud_sugar")
collect("collect_east_02", "east", 139,10,-16,"mat_cloud_sugar")
collect("collect_west_01", "west", -123,5,10,"mat_celadon_star")
collect("collect_west_02", "west", -163,5,-12,"mat_celadon_star")

anchor("parkour_start", "east", 110, 10, 6, "start")
Registry.parkour = {}
local steps = {
    {114,10,6,"bounce"},{122,12,6,"moving"},{130,14.5,9,"ring"},
    {138,17,11,"wind"},{146,19.5,11,"bounce"},{154,22,13,"moving"},
    {161,24.5,13,"ring"},{168,27,11,"wind"},{173,29.5,5,"bounce"},
    {177,32,-1,"moving"},{178,34.5,-7,"ring"},{176,37,-14,"finish"},
}
Registry.checkpoints = {}
for i, stage in ipairs(steps) do
    local id = string.format("parkour_%02d", i)
    local x, y, z, kind = table.unpack(stage)
    anchor(id, "east", x, y, z, "parkour", id)
    Registry.parkour[i] = { id = id, kind = kind, width = i == 12 and 9 or 6, depth = i == 12 and 8 or 5 }
    if i % 3 == 0 then
        local flag = string.format("parkour_flag_%02d", i / 3)
        anchor(flag, "east", x+.5, y, z+1.5, "checkpoint", id)
        Registry.checkpoints[#Registry.checkpoints+1] = flag
    end
end
anchor("parkour_finish", "east", 176,37,-14, "finish", "parkour_12")
anchor("zip_start", "east", 177,37,-16, "zip", "parkour_12")

Registry.chime_order = { "chime_pink", "chime_blue", "chime_celadon", "chime_gold", "chime_purple" }
for i, id in ipairs(Registry.chime_order) do
    anchor(id, "west", -161+(i-1)*8, 5,-7, "chime")
end
anchor("chime_order_marker", "west", -121,5,-10, "sign")
anchor("chime_gate", "west", -140,5,6, "gate")
anchor("west_pavilion", "west", -145,5,15, "landmark")
anchor("star_ball", "west", -132,5,12, "ball")
anchor("pressure_plate_left", "west", -151,5,21, "pressure")
anchor("pressure_plate_right", "west", -141,5,21, "pressure")
anchor("secret_bridge", "west", -149,5,28, "bridge")
anchor("west_chest", "west", -151,5,31, "chest")

Registry.cats = { "sleeping_cat_01", "sleeping_cat_02", "sleeping_cat_03", "sleeping_cat_04", "sleeping_cat_05" }
anchor(Registry.cats[1], "main", -30,0,18, "cat")
anchor(Registry.cats[2], "east", 143,10,-17, "cat")
anchor(Registry.cats[3], "west", -160,5,13, "cat")
anchor(Registry.cats[4], "south", -17,-12,135, "cat")
anchor(Registry.cats[5], "north", 20,32,-162, "cat")

anchor("aquarium", "south", 15,-12,148, "landmark")
anchor("pet_lawn", "south", -16,-12,141, "lawn")
anchor("bait_counter", "south", -6,-12,136, "station")
Registry.fishing_spots = { "fishing_01", "fishing_02", "fishing_03", "fishing_04" }
for i, id in ipairs(Registry.fishing_spots) do anchor(id, "south", -18+(i-1)*6, -12, 173, "fishing") end

Registry.race = {
    center = point(0,41,-155), radius_x = 43, radius_z = 39, track_width = 9,
    ramp_from = point(10,32,-160), ramp_to = point(36,41,-160), ramp_width = 7.5,
    ramp_landing_m = 4,
    checkpoints = { "race_start", "race_check_east", "race_check_south", "race_check_west" },
}
anchor("race_garage", "north", 11,32,-171, "station")
anchor("race_start", "north", 0,41,-189.5, "start", "sky_ring")
anchor("race_check_east", "north", 38.5,41,-155, "race", "sky_ring")
anchor("race_check_south", "north", 0,41,-120.5, "race", "sky_ring")
anchor("race_check_west", "north", -38.5,41,-155, "race", "sky_ring")
anchor("ferris_wheel", "north", -20,32,-151, "landmark")
anchor("ferris_board", "north", -20,32,-145, "station")
anchor("altar", "north", 19,32,-147, "altar")
Registry.badge_order = {
    "badge_craft_lantern", "badge_parkour_wing", "badge_puzzle_bell", "badge_fishing_pearl", "badge_race_trophy",
}
Registry.altar_slots = {}
for i, p in ipairs({ {-4,-1},{-2,3},{0,4},{2,3},{4,-1} }) do
    local id = string.format("altar_slot_%02d",i)
    anchor(id,"north",19+p[1],32,-147+p[2],"offering")
    Registry.altar_slots[i] = { anchor_id = id, item_id = Registry.badge_order[i] }
end
anchor("sleeping_whale_stage", "north", 19,48,-147, "visual", "air")
anchor("spot_01", "main", -8,0,-20, "photo")
anchor("spot_02", "main", 26,0,21, "photo")
anchor("spot_03", "west", -146,5,17, "photo")
anchor("spot_04", "south", 15,-12,158, "photo")
anchor("spot_05", "north", -20,54,-151, "photo", "ferris_cabin")
anchor("spot_06", "north", 23,32,-141, "photo")
Registry.photo_spots = {
    { id="spot_01", target=point(-1,7,-4) }, { id="spot_02", target=point(37,7,28) },
    { id="spot_03", target=point(-145,9,28) }, { id="spot_04", target=point(15,-3,148) },
    { id="spot_05", target=point(14,42,-141) }, { id="spot_06", target=point(19,47,-148) },
}

return Registry
end)()
local Logger = require("official.core.logger")
local logger = Logger.create("cloud-parkour")
local U = CS.UnityEngine

local RUN_SPEED = 6.7
local RUN_JUMP = 4.0
local BOUNCE_JUMP = 4.65
local BOOST_SPEED = 9.45
local BOOST_SECONDS = 0.90
local FALL_BELOW = 2.45
local FALL_DELAY = 0.32
local CONTACT_HEIGHT = 0.38
local RING_RADIUS = 1.35

local stages, flags = {}, {}
local start
local actor, run, presentation, ready
local run_number = 0

local function horizontal(point, other)
    local dx, dz = point.x - other.x, point.z - other.z
    return math.sqrt(dx * dx + dz * dz)
end

local function point(x, y, z)
    return U.Vector3(x, y, z)
end

local function towards(a, b)
    local distance = horizontal(a, b)
    return (b.x - a.x) / distance, (b.z - a.z) / distance
end

local function motion(speed, jump)
    if not actor or not run then return end
    if speed then
        if math.abs(actor.speed - speed) > .005 then actor.speed = speed end
        run.applied_speed = actor.speed
    end
    if jump then
        if math.abs(math.abs(actor.jumpHeight) - jump) > .005 then actor.jumpHeight = jump end
        run.applied_jump = true
    end
end

local function stop_guidance()
    if actor and run and run.launch then actor:StopMove() end
    if run then run.launch = nil end
end

local function release_motion()
    if not run or not actor then return end
    stop_guidance()
    if run.applied_speed and math.abs(actor.speed - run.applied_speed) < .005 then
        actor.speed = run.original_speed
    end
    if run.applied_jump then actor.jumpHeight = math.abs(run.original_jump) end
    run.applied_speed, run.applied_jump = nil, nil
end

local function begin_run()
    release_motion()
    run_number = run_number + 1
    run = {
        serial = run_number, stage = 0, checkpoint = 0, active = true, bounces = 0, boosts = 0, falls = 0,
        original_speed = actor.speed, original_jump = actor.jumpHeight,
    }
    logger:info("Course started")
end

local function contact_at(position)
    for i, stage in ipairs(stages) do
        local p = stage.position
        if math.abs(position.y - p.y) < CONTACT_HEIGHT then
            local dx, dz = position.x - p.x, position.z - p.z
            if stage.kind == "moving" then
                local radial = dx * dx + dz * dz
                if radial >= .56 ^ 2 and radial <= 2.78 ^ 2 then return i end
            elseif stage.kind == "bounce" then
                if (dx / 2.71) ^ 2 + (dz / 2.12) ^ 2 <= 1 then return i end
            elseif math.abs(dx) <= stage.width / 2 and math.abs(dz) <= stage.depth / 2 then
                return i
            end
        end
    end
end

local function root_animation(node)
    if not node then return end
    return { node = node, rotation = node.localRotation, scale = node.localScale, position = node.localPosition }
end

function Start()
    local anchors = self.transform:Find("world_anchors")
    local art = self.transform:Find("parkour_art")
    if not anchors or not art then
        logger:warnOnce("layout", "Missing parkour anchors or visual group")
        return
    end
    local start_node = anchors:Find("parkour_start")
    if not start_node then return end
    start = start_node.position
    presentation = {}
    for i, definition in ipairs(Registry.parkour) do
        local anchor = anchors:Find(definition.id)
        if not anchor then
            logger:warnOnce("stage", "Missing stage ", definition.id)
            return
        end
        local visual = art:Find(string.format("%s_%02d", definition.kind, i))
        local stage = {
            position = anchor.position,
            kind = definition.kind,
            width = definition.width,
            depth = definition.depth,
            visual = root_animation(visual),
        }
        if stage.visual then presentation[#presentation + 1] = stage end
        stages[i] = stage
    end
    for i, _ in ipairs(Registry.checkpoints) do
        flags[i * 3] = root_animation(art:Find(string.format("flag_%02d", i)))
    end
    for i = 1, #stages - 1 do
        local stage, following = stages[i], stages[i + 1]
        stage.dx, stage.dz = towards(stage.position, following.position)
        local target = following.position
        local inset = following.kind == "moving" and 1.52 or .12
        stage.target = point(target.x - stage.dx * inset, target.y, target.z - stage.dz * inset)
        if stage.kind == "ring" and stage.visual then stage.ring = stage.visual.node end
    end
    ready = true
    logger:info("Course ready", #stages, #Registry.checkpoints)
end

local function animate(now)
    for _, stage in ipairs(presentation) do
        local item = stage.visual
        if stage.kind == "moving" then
            item.node.localRotation = item.rotation * U.Quaternion.Euler(0, (now * 90) % 360, 0)
        elseif stage.kind == "ring" then
            local base = item.position
            item.node.localPosition = point(base.x, base.y + .105 * math.sin(now * 2.62), base.z)
        elseif stage.kind == "bounce" and stage.pulse then
            local t = now - stage.pulse
            local drop = t < .52 and math.sin(t * 15) * math.exp(-t * 6) * .15 or 0
            local s = item.scale
            item.node.localScale = point(s.x * (1 + drop * .55), s.y * (1 - drop), s.z * (1 + drop * .55))
            if t >= .52 then stage.pulse = nil end
        end
    end
    for _, flag in pairs(flags) do
        if flag.pulse then
            local t = now - flag.pulse
            local bump = t < .5 and math.sin(t * math.pi / .5) * .15 or 0
            local s = flag.scale
            flag.node.localScale = point(s.x * (1 + bump), s.y * (1 + bump), s.z * (1 + bump))
            if t >= .5 then flag.pulse = nil end
        end
    end
end

local function ring_crossed(stage, from, to)
    if not stage or not stage.ring or not from then return false end
    local center = stage.ring.position
    local ax, az = from.x - center.x, from.z - center.z
    local bx, bz = to.x - center.x, to.z - center.z
    local before, after = ax * stage.dx + az * stage.dz, bx * stage.dx + bz * stage.dz
    if before >= 0 or after < 0 or after - before < .001 then return false end
    local t = -before / (after - before)
    local across = -(ax + (bx - ax) * t) * stage.dz + (az + (bz - az) * t) * stage.dx
    local height = from.y + (to.y - from.y) * t + .78 - center.y
    return across * across + height * height <= RING_RADIUS ^ 2
end

local function bounce(stage, now)
    stage.pulse = now
    run.last_bounce = run.stage
    run.bounces = run.bounces + 1
    local position = actor.position
    local dx, dz = towards(position, stage.target)
    -- Releasing movement in midair retains momentum. Aim for the landing at
    -- the measured descent time and hold that heading through the whole jump.
    local rise = stage.target.y - position.y
    local flight = 1.29 - math.max(0, rise - 2) * .095
    local speed = math.max(3.8, math.min(9.4, horizontal(position, stage.target) / flight))
    run.launch = { dx = dx, dz = dz, expires = now + flight + .34 }
    motion(speed, BOUNCE_JUMP)
    actor:MoveContinuously(U.Vector2(dx, dz))
    actor:Jump()
    logger:info("Bounce", run.stage)
end

local function guide_launch(now, hit)
    local launch = run.launch
    if not launch then return end
    if now >= launch.expires or (hit and hit > run.stage) then
        stop_guidance()
        return
    end
    actor:MoveContinuously(U.Vector2(launch.dx, launch.dz))
end

local function save_checkpoint(index, now)
    if index % 3 ~= 0 or index <= run.checkpoint then return end
    run.checkpoint = index
    if flags[index] then flags[index].pulse = now end
    logger:info("Checkpoint saved", index / 3)
end

local function rescue(now)
    local checkpoint = run.checkpoint
    local landing = checkpoint == 0 and start or stages[checkpoint].position
    if checkpoint > 0 and stages[checkpoint].kind == "moving" then
        landing = stages[checkpoint - 1].target
    end
    release_motion()
    actor:StopMove()
    actor:Teleport(point(landing.x, landing.y + .24, landing.z))
    run.stage, run.previous, run.fall_due, run.boost_until = checkpoint, nil, nil, nil
    run.resume_after, run.last_bounce = now + .55, nil
    run.falls = run.falls + 1
    logger:info("Returned to checkpoint", checkpoint / 3)
end

function Update()
    if not ready then return end
    local now = U.Time.realtimeSinceStartup
    animate(now)
    local player = CS.DouyinActorService.GetLocalActor()
    if player ~= actor then
        release_motion()
        actor, run = player, nil
    end
    if not actor or not actor.isLocal or not actor:CanMove() then return end
    local position = actor.position
    local grounded = actor:IsGrounded()
    local hit = grounded and contact_at(position) or nil
    local at_start = grounded and math.abs(position.y - start.y) < .45 and horizontal(position, start) <= 1.42
    if (not run or not run.active) and (at_start or hit == 1) then begin_run() end
    if not run or not run.active then return end

    if position.x < 99 or position.x > 194 or position.z < -28 or position.z > 32 then
        release_motion()
        run.active = false
        return
    end
    local current = stages[run.stage]
    local airborne_floor = current and current.position.y or start.y
    if position.y < airborne_floor - FALL_BELOW then
        run.fall_due = run.fall_due or now + FALL_DELAY
        if now >= run.fall_due then rescue(now) end
        return
    end
    run.fall_due = nil

    guide_launch(now, hit)
    if current and run.boost_stage ~= run.stage and ring_crossed(current, run.previous, position) then
        run.boost_stage, run.boost_until = run.stage, now + BOOST_SECONDS
        run.boosts = run.boosts + 1
        logger:info("Star boost", run.stage)
    end
    run.previous = position
    if run.resume_after and now < run.resume_after then return end
    if hit and hit == run.stage + 1 then
        stop_guidance()
        run.stage, current = hit, stages[hit]
        save_checkpoint(hit, now)
        if hit == #stages then
            release_motion()
            run.active, run.finished = false, true
            logger:info("Course finished", run.bounces, run.boosts, run.falls)
            return
        end
    end
    if current and hit == run.stage and current.kind == "bounce" and run.last_bounce ~= run.stage then
        bounce(current, now)
    elseif not run.launch then
        motion(run.boost_until and now < run.boost_until and BOOST_SPEED or RUN_SPEED,
            grounded and RUN_JUMP or nil)
    end
end

function OnDestroy()
    release_motion()
end

function CourseSnapshot()
    if not run then return { ready = ready == true, stage = 0 } end
    return {
        ready = true, serial = run.serial, stage = run.stage, checkpoint = run.checkpoint, active = run.active,
        bounces = run.bounces, boosts = run.boosts, falls = run.falls,
        guided = run.launch ~= nil, finished = run.finished == true,
    }
end
