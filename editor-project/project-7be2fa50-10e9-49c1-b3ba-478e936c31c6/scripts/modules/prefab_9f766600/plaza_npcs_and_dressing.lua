---@id 8e2b6784-39f3-4ab2-ba81-d7d448bca83e
---@referenceName plaza_npcs_and_dressing.lua

---@displayName 星潮市集与岛民

local WorldRegistry = (function()
local function point(x, y, z)
    return { x = x, y = y, z = z }
end

local expansion_capacity = { total = 5000, target_min = 3300, target_max = 3800, reserve = 1200 }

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
        min_span_m = 375, max_span_m = 425,
        max_capacity_percent = 100 * expansion_capacity.target_max / expansion_capacity.total,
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
        "逢考必过，高分上岸", "心仪 Offer，稳稳拿捏", "夜灯长明，诸事顺遂", "暴富暴美，烦恼清零",
        "同频好友，岁岁相见", "灵感爆发，代码零 Bug", "山海可平，热爱常在", "今日份好运已送达",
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
        fishing = {
            radius = 2.5, charge_seconds = 2, bite_seconds_min = 2, bite_seconds_max = 3,
            safe_min = .35, safe_max = .68, hold_seconds = 4,
            reel_seconds_max = 12, idle_seconds = 2.75, badge_at_catches = 5,
            pressure_seconds = .55, pressure_drop = { .09, .16, .12, .18 },
            tap_tension = .14, held_tension_per_second = .38,
        },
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
    fish_star_ray = entry("星绒鳐", "fish", 99, "rare"),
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
    "fish_moon_koi", "fish_rainbow_lantern", "fish_sunken_chest", "fish_star_ray", "fish_galaxy_whale",
}
Registry.fish_sizes = { "normal", "shiny", "giant" }
Registry.fishing_weights = {
    fish_star = 32, fish_peach_jelly = 25, fish_candy_seahorse = 19, fish_glow_puffer = 11,
    fish_moon_koi = 6, fish_rainbow_lantern = 4, fish_sunken_chest = 2, fish_star_ray = 3, fish_galaxy_whale = 1,
}
Registry.fishing_coins = {
    fish_star = 2, fish_peach_jelly = 3, fish_candy_seahorse = 4, fish_glow_puffer = 7,
    fish_moon_koi = 9, fish_rainbow_lantern = 11, fish_sunken_chest = 20, fish_star_ray = 12, fish_galaxy_whale = 30,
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

-- Authoring reads the manifest separately. The registry is also embedded on its own in existing WPrefabs.
local function placement_anchor(island, x, y, z, source)
    return { island = island, position = point(x, y, z), source = source }
end

Registry.assembly = {
    asset_manifest = "config.asset_manifest",
    main_starsand_count = 6,
    collect_point_ids = {},
    fish_ids = {},
    anchors = {
        plaza_lantern_bridge = placement_anchor("main", 0, 0, -19, "saved_scene"),
        plaza_zipline_landing = placement_anchor("main", 22, 0, 14, "planned"),
        east_rainbow_bridge = placement_anchor("east", 124, 10, -6.5, "saved_scene"),
        east_finish_windmill = placement_anchor("east", 178.5, 37, -13, "saved_scene"),
        east_parkour_time_board = placement_anchor("east", 173, 37, -15.5, "saved_scene"),
        east_parkour_checkpoint_04 = placement_anchor("east", 178.5, 34.5, -5.5, "planned"),
        west_pavilion_model = placement_anchor("west", -145, 5, 13.5, "saved_scene"),
        west_moon_gate = placement_anchor("west", -145, 5, 13.5, "saved_scene"),
        west_cat_bell_puzzle = placement_anchor("west", -145, 5, -7, "saved_scene"),
        west_bell_stele = placement_anchor("west", -121, 5, -10.4, "saved_scene"),
        west_light_gate = placement_anchor("west", -163, 5, 13.5, "saved_scene"),
        west_star_ball_1 = placement_anchor("west", -165.75, 6.04, 17.72, "saved_scene"),
        west_star_ball_2 = placement_anchor("west", -160.25, 6.04, 17.72, "saved_scene"),
        west_plate_1 = placement_anchor("west", -165.75, 5, 25.3, "saved_scene"),
        west_plate_2 = placement_anchor("west", -160.25, 5, 25.3, "saved_scene"),
        west_secret_bridge = placement_anchor("west", -163, 5, 29.54, "saved_scene"),
        west_treasure = placement_anchor("west", -163, 5, 47, "saved_scene"),
        west_mushroom_grove = placement_anchor("west", -170, 5, 9, "saved_scene"),
        west_photo_spot = placement_anchor("west", -145, 8.9, 11.66, "saved_scene"),
        south_fishing_dock = placement_anchor("south", -9, -11.97, 199.5, "saved_scene"),
        south_aquarium = placement_anchor("south", -3.95, -11.97, 195.27, "saved_scene"),
        south_photo_spot = placement_anchor("south", -3, -11.97, 198, "saved_scene"),
        north_race_track = placement_anchor("north", 0, 41, -155, "whitebox"),
        north_race_time_board = placement_anchor("north", 8, 41, -191.5, "saved_scene"),
        north_race_boost_lane = placement_anchor("north", 37.5, 41, -151, "saved_scene"),
        north_car_cat_scooter = placement_anchor("north", 7, 32, -171, "planned"),
        north_car_cloud_kart = placement_anchor("north", 11, 32, -171, "planned"),
        north_car_candy_rocket = placement_anchor("north", 15, 32, -171, "planned"),
        north_armillary = placement_anchor("north", 19, 37.82, -147, "saved_scene"),
        north_altar_slot_1 = placement_anchor("north", 13.9625, 32.84, -147.1583, "saved_scene"),
        north_altar_slot_2 = placement_anchor("north", 17.5939, 32.84, -151.8399, "saved_scene"),
        north_altar_slot_3 = placement_anchor("north", 23.1685, 32.84, -149.8329, "saved_scene"),
        north_altar_slot_4 = placement_anchor("north", 22.9824, 32.84, -143.911, "saved_scene"),
        north_altar_slot_5 = placement_anchor("north", 17.2928, 32.84, -142.258, "saved_scene"),
        north_photo_spot = placement_anchor("north", 23, 32, -138.5, "saved_scene"),
    },
}

for index = 1, 4 do
    Registry.assembly.anchors[string.format("south_fishing_%02d", index)] =
        placement_anchor("south", -18 + (index - 1) * 6, -11.965, 199.5, "saved_scene")
end

-- Keep the existing whitebox and saved fishing catalog readable through the phase transition.
local main_collect_points = 0
for _, collect in ipairs(Registry.collect_points) do
    local is_main = Registry.anchors[collect.id].island == "main"
    if is_main then main_collect_points = main_collect_points + 1 end
    if not is_main or main_collect_points <= Registry.assembly.main_starsand_count then
        local ids = Registry.assembly.collect_point_ids
        ids[#ids + 1] = collect.id
    end
end

for _, id in ipairs(Registry.fish_ids) do
    if id ~= "fish_star_ray" then
        local ids = Registry.assembly.fish_ids
        ids[#ids + 1] = id
    end
end

-- Keep the expansion anchors outside the legacy portal and whitebox tables until E3.
local expansion_anchors = {
    arrival_carnival = placement_anchor("carnival", 135, 24, -135, "authored_scene"),
    arrival_pet_farm = placement_anchor("pet_farm", -135, -4, 135, "authored_scene"),
    gate_to_carnival = placement_anchor("main", 24, 0, -12, "authored_scene"),
    gate_to_pet_farm = placement_anchor("main", -24, 0, -12, "authored_scene"),
    return_from_carnival = placement_anchor("carnival", 127, 24, -135, "authored_scene"),
    return_from_pet_farm = placement_anchor("pet_farm", -127, -4, 135, "authored_scene"),
    spot_07 = placement_anchor("south", 39, -16.35, 195.5, "authored_scene"),
    spot_08 = placement_anchor("main", 26, 0, 32, "authored_scene"),
    main_balloon_boarding = placement_anchor("main", 44, 3.2, -14, "authored_scene"),
    north_balloon_boarding = placement_anchor("north", -21, 35.2, -175, "authored_scene"),
    cave_entry = placement_anchor("south", 33, -16.35, 189, "authored_scene"),
    cave_diamond_cat_reward = placement_anchor("south", 38.5, -16.35, 205, "authored_scene"),
}

Registry.expansion = {
    capacity = expansion_capacity,
    islands = {
        carnival = { number = 6, name = "糖果星光游乐场", center = expansion_anchors.arrival_carnival.position },
        pet_farm = { number = 7, name = "萌宠星光小农场", center = expansion_anchors.arrival_pet_farm.position },
    },
    anchors = expansion_anchors,
    teleport_destinations = { carnival = "arrival_carnival", pet_farm = "arrival_pet_farm" },
    portal_pads = {
        { id = "gate_to_carnival", destination = "carnival", sign = 6 },
        { id = "gate_to_pet_farm", destination = "pet_farm", sign = 7 },
        { id = "return_from_carnival", destination = "main", sign = 3 },
        { id = "return_from_pet_farm", destination = "main", sign = 3 },
    },
    photo_spots = {
        { id = "spot_07", name = "星洞水晶泉", target = point(41, -15.1, 202), model = "star_crystal_cluster" },
        { id = "spot_08", name = "千愿荧光大树", target = point(26, 5, 38), model = "thousand_wish_glow_tree" },
    },
    carnival = {
        station = "startrack_coaster_station", train = "startrack_coaster_train", gate = "startrack_coaster_star_gate",
        piano = "starlight_floor_piano", arena = "candy_bumper_arena_fence", car = "cloud_bumper_car", car_count = 4,
    },
    farm = {
        plot = "starlight_farm_plot", plot_count = 6, nest = "pet_starlight_nest", nest_count = 4,
        crop_models = {
            fruit_starberry = "glowing_starberry_cluster", fruit_cloud_pumpkin = "cloud_star_pumpkin",
            fruit_golden_sunflower = "smiling_golden_sunflower",
        },
    },
    -- PlayerState enumerates Registry.items on every read and write. Reserve IDs
    -- separately until the farm and shop can persist purchases in E3.
    items = {
        fruit_starberry = entry("星莓", "fruit", 99), fruit_cloud_pumpkin = entry("云朵南瓜", "fruit", 99),
        fruit_golden_sunflower = entry("黄金向日葵", "fruit", 99),
        headwear_cat_ears = entry("猫耳发箍", "headwear", 1), headwear_star_crown = entry("星光皇冠", "headwear", 1),
        headwear_cloud_hat = entry("小云朵帽", "headwear", 1),
        trail_kite_prism = entry("飞鸢炫彩拖尾", "trail", 1), trail_kart_prism = entry("赛车炫彩拖尾", "trail", 1),
        skin_kite_rainbow = entry("彩虹流光飞鸢终极皮肤", "mount_skin", 1),
    },
    shop = {
        model = "cat_dessert_house",
        payment_items = { "coin_star", "fruit_starberry", "fruit_cloud_pumpkin", "fruit_golden_sunflower" },
        offers = {
            { item = "headwear_cat_ears", slot = "head" }, { item = "headwear_star_crown", slot = "head" },
            { item = "headwear_cloud_hat", slot = "head" },
            { item = "trail_kite_prism", slot = "trail", vehicles = { "mount_star_kite" } },
            { item = "trail_kart_prism", slot = "trail", vehicles = Registry.race_order },
        },
    },
    sky = {
        balloon = "star_dream_hot_air_balloon", balloon_count = 2, boarding_islands = { "main", "north" },
        boarding_anchors = { "main_balloon_boarding", "north_balloon_boarding" },
        waypoint_prefix = "balloon_waypoint_", waypoint_count = 7,
    },
    cave = {
        island = "south", entrance = "star_sea_cave_arch", crystal = "star_crystal_cluster",
        platform = "cave_bounce_mushroom", platform_count = 3, cat_visual = "diamond_sleeping_star_cat",
    },
    ultimate_reward = { item = "skin_kite_rainbow", base_mount = "mount_star_kite" },
    market = {
        milk_tea = "star_cloud_milk_tea_stand", sugar_art = "star_sugar_art_stand",
        capsule_machine = "lucky_star_capsule_machine", wish_tree = "thousand_wish_glow_tree",
    },
    npc_islands = {
        npc_lamp_chef_cat = "main", npc_farm_cloud_rabbit = "pet_farm", npc_harbor_seal_captain = "south",
        npc_amusement_fox_director = "carnival", npc_stargazing_owl_priest = "north",
    },
    dressing = { fountain = "star_cat_plaza_fountain", garland = "street_lamp_garland" },
}

return Registry
end)()

local SharedLifetime = (function()
local U = CS.UnityEngine
local Lifetime = {}
local owned = {}

function Lifetime.alive(object)
    if object == nil then return false end
    local ok, dead = pcall(function() return object.Equals and object:Equals(nil) end)
    return ok and not dead
end

function Lifetime.keep(object)
    owned[#owned + 1] = object
    return object
end

function Lifetime.dispose()
    for i = #owned, 1, -1 do
        if Lifetime.alive(owned[i]) then pcall(U.Object.Destroy, owned[i]) end
        owned[i] = nil
    end
end

return Lifetime
end)()

local SharedAtlas = (function()
local U = CS.UnityEngine
local Lifetime = SharedLifetime
local Atlas = {}

function Atlas.texture(data, name)
    local encoded = CS.System.Convert.FromBase64String(table.concat(data.data))
    local runs, i = {}, 1
    while i <= #encoded do
        local entry = encoded:byte(i)
        local length, alpha = math.floor(entry / 16) + 1, entry % 16 * 17
        if length == 16 then
            i = i + 1
            length = length + encoded:byte(i)
        end
        runs[#runs + 1] = string.rep(string.char(255, 255, 255, alpha), length)
        i = i + 1
    end
    local pixels = table.concat(runs)
    assert(#pixels == data.width * data.height * 4, "glyph atlas size mismatch: " .. name)
    local result = Lifetime.keep(U.Texture2D(data.width, data.height, U.TextureFormat.RGBA32, false))
    result:LoadRawTextureData(pixels)
    result:Apply(false, true)
    result.name, result.wrapMode = name, U.TextureWrapMode.Clamp
    return result
end

return Atlas
end)()

local ExpansionGlyphs = (function()
return {
    em=34, cell_w=42, cell_h=47, pad_x=4, columns=14,
    width=588, height=1551,
    glyphs={
        [32] = { 0, 11.328 },
        [33] = { 1, 10.578 },
        [34] = { 2, 12.109 },
        [35] = { 3, 22.344 },
        [36] = { 4, 22.094 },
        [37] = { 5, 29.891 },
        [38] = { 6, 27.094 },
        [39] = { 7, 6.625 },
        [40] = { 8, 12.109 },
        [41] = { 9, 12.109 },
        [42] = { 10, 11.766 },
        [43] = { 11, 22.297 },
        [44] = { 12, 8.156 },
        [45] = { 13, 12.172 },
        [46] = { 14, 8.156 },
        [47] = { 15, 16.109 },
        [48] = { 16, 22.344 },
        [49] = { 17, 22.344 },
        [50] = { 18, 22.344 },
        [51] = { 19, 22.344 },
        [52] = { 20, 22.469 },
        [53] = { 21, 22.344 },
        [54] = { 22, 22.344 },
        [55] = { 23, 22.344 },
        [56] = { 24, 22.344 },
        [57] = { 25, 22.344 },
        [58] = { 26, 8.156 },
        [59] = { 27, 8.156 },
        [60] = { 28, 17.406 },
        [61] = { 29, 22.297 },
        [62] = { 30, 17.406 },
        [63] = { 31, 19.406 },
        [64] = { 32, 30.766 },
        [65] = { 33, 25.500 },
        [66] = { 34, 24.203 },
        [67] = { 35, 25.703 },
        [68] = { 36, 25.766 },
        [69] = { 37, 21.859 },
        [70] = { 38, 20.469 },
        [71] = { 39, 25.641 },
        [72] = { 40, 26.453 },
        [73] = { 41, 8.469 },
        [74] = { 42, 17.266 },
        [75] = { 43, 24.031 },
        [76] = { 44, 20.469 },
        [77] = { 45, 32.125 },
        [78] = { 46, 26.312 },
        [79] = { 47, 27.031 },
        [80] = { 48, 22.516 },
        [81] = { 49, 27.031 },
        [82] = { 50, 24.688 },
        [83] = { 51, 22.750 },
        [84] = { 52, 22.062 },
        [85] = { 53, 26.281 },
        [86] = { 54, 24.375 },
        [87] = { 55, 34.203 },
        [88] = { 56, 24.547 },
        [89] = { 57, 23.391 },
        [90] = { 58, 22.750 },
        [91] = { 59, 11.766 },
        [92] = { 60, 16.109 },
        [93] = { 61, 11.766 },
        [94] = { 62, 18.125 },
        [95] = { 63, 17.031 },
        [96] = { 64, 17.000 },
        [97] = { 65, 19.547 },
        [98] = { 66, 21.969 },
        [99] = { 67, 19.656 },
        [100] = { 68, 21.969 },
        [101] = { 69, 19.984 },
        [102] = { 70, 14.172 },
        [103] = { 71, 21.797 },
        [104] = { 72, 20.984 },
        [105] = { 73, 8.094 },
        [106] = { 74, 9.016 },
        [107] = { 75, 19.547 },
        [108] = { 76, 7.891 },
        [109] = { 77, 31.656 },
        [110] = { 78, 21.016 },
        [111] = { 79, 21.250 },
        [112] = { 80, 22.000 },
        [113] = { 81, 21.969 },
        [114] = { 82, 14.625 },
        [115] = { 83, 18.266 },
        [116] = { 84, 13.328 },
        [117] = { 85, 21.016 },
        [118] = { 86, 18.500 },
        [119] = { 87, 26.188 },
        [120] = { 88, 18.219 },
        [121] = { 89, 18.844 },
        [122] = { 90, 16.938 },
        [123] = { 91, 11.797 },
        [124] = { 92, 12.750 },
        [125] = { 93, 11.797 },
        [126] = { 94, 18.469 },
        [183] = { 95, 34.000 },
        [12290] = { 96, 34.000 },
        [19968] = { 97, 34.000 },
        [19969] = { 98, 34.000 },
        [19977] = { 99, 34.000 },
        [19978] = { 100, 34.000 },
        [19979] = { 101, 34.000 },
        [19981] = { 102, 34.000 },
        [19982] = { 103, 34.000 },
        [19990] = { 104, 34.000 },
        [19996] = { 105, 34.000 },
        [20010] = { 106, 34.000 },
        [20013] = { 107, 34.000 },
        [20027] = { 108, 34.000 },
        [20048] = { 109, 34.000 },
        [20107] = { 110, 34.000 },
        [20113] = { 111, 34.000 },
        [20116] = { 112, 34.000 },
        [20142] = { 113, 34.000 },
        [20170] = { 114, 34.000 },
        [20174] = { 115, 34.000 },
        [20180] = { 116, 34.000 },
        [20195] = { 117, 34.000 },
        [20197] = { 118, 34.000 },
        [20202] = { 119, 34.000 },
        [20221] = { 120, 34.000 },
        [20307] = { 121, 34.000 },
        [20316] = { 122, 34.000 },
        [20390] = { 123, 34.000 },
        [20391] = { 124, 34.000 },
        [20809] = { 125, 34.000 },
        [20813] = { 126, 34.000 },
        [20820] = { 127, 34.000 },
        [20840] = { 128, 34.000 },
        [20845] = { 129, 34.000 },
        [20859] = { 130, 34.000 },
        [20869] = { 131, 34.000 },
        [20877] = { 132, 34.000 },
        [20891] = { 133, 34.000 },
        [20892] = { 134, 34.000 },
        [20896] = { 135, 34.000 },
        [20923] = { 136, 34.000 },
        [20986] = { 137, 34.000 },
        [20998] = { 138, 34.000 },
        [21040] = { 139, 34.000 },
        [21152] = { 140, 34.000 },
        [21160] = { 141, 34.000 },
        [21271] = { 142, 34.000 },
        [21315] = { 143, 34.000 },
        [21320] = { 144, 34.000 },
        [21335] = { 145, 34.000 },
        [21345] = { 146, 34.000 },
        [21360] = { 147, 34.000 },
        [21416] = { 148, 34.000 },
        [21435] = { 149, 34.000 },
        [21451] = { 150, 34.000 },
        [21457] = { 151, 34.000 },
        [21462] = { 152, 34.000 },
        [21487] = { 153, 34.000 },
        [21488] = { 154, 34.000 },
        [21494] = { 155, 34.000 },
        [21495] = { 156, 34.000 },
        [21496] = { 157, 34.000 },
        [21516] = { 158, 34.000 },
        [21518] = { 159, 34.000 },
        [21521] = { 160, 34.000 },
        [21548] = { 161, 34.000 },
        [21551] = { 162, 34.000 },
        [21592] = { 163, 34.000 },
        [21628] = { 164, 34.000 },
        [21644] = { 165, 34.000 },
        [21796] = { 166, 34.000 },
        [22242] = { 167, 34.000 },
        [22253] = { 168, 34.000 },
        [22312] = { 169, 34.000 },
        [22330] = { 170, 34.000 },
        [22343] = { 171, 34.000 },
        [22346] = { 172, 34.000 },
        [22363] = { 173, 34.000 },
        [22402] = { 174, 34.000 },
        [22659] = { 175, 34.000 },
        [22771] = { 176, 34.000 },
        [22797] = { 177, 34.000 },
        [22806] = { 178, 34.000 },
        [22812] = { 179, 34.000 },
        [22823] = { 180, 34.000 },
        [22825] = { 181, 34.000 },
        [22836] = { 182, 34.000 },
        [22855] = { 183, 34.000 },
        [22902] = { 184, 34.000 },
        [22909] = { 185, 34.000 },
        [23043] = { 186, 34.000 },
        [23376] = { 187, 34.000 },
        [23384] = { 188, 34.000 },
        [23453] = { 189, 34.000 },
        [23456] = { 190, 34.000 },
        [23467] = { 191, 34.000 },
        [23500] = { 192, 34.000 },
        [23519] = { 193, 34.000 },
        [23547] = { 194, 34.000 },
        [23567] = { 195, 34.000 },
        [23601] = { 196, 34.000 },
        [23614] = { 197, 34.000 },
        [23631] = { 198, 34.000 },
        [23665] = { 199, 34.000 },
        [23681] = { 200, 34.000 },
        [23707] = { 201, 34.000 },
        [23736] = { 202, 34.000 },
        [24037] = { 203, 34.000 },
        [24039] = { 204, 34.000 },
        [24050] = { 205, 34.000 },
        [24065] = { 206, 34.000 },
        [24066] = { 207, 34.000 },
        [24067] = { 208, 34.000 },
        [24102] = { 209, 34.000 },
        [24120] = { 210, 34.000 },
        [24125] = { 211, 34.000 },
        [24179] = { 212, 34.000 },
        [24187] = { 213, 34.000 },
        [24266] = { 214, 34.000 },
        [24320] = { 215, 34.000 },
        [24377] = { 216, 34.000 },
        [24425] = { 217, 34.000 },
        [24433] = { 218, 34.000 },
        [24448] = { 219, 34.000 },
        [24471] = { 220, 34.000 },
        [24494] = { 221, 34.000 },
        [24515] = { 222, 34.000 },
        [24517] = { 223, 34.000 },
        [24635] = { 224, 34.000 },
        [24700] = { 225, 34.000 },
        [24863] = { 226, 34.000 },
        [24895] = { 227, 34.000 },
        [25171] = { 228, 34.000 },
        [25197] = { 229, 34.000 },
        [25235] = { 230, 34.000 },
        [25277] = { 231, 34.000 },
        [25293] = { 232, 34.000 },
        [25302] = { 233, 34.000 },
        [25307] = { 234, 34.000 },
        [25343] = { 235, 34.000 },
        [25353] = { 236, 34.000 },
        [25423] = { 237, 34.000 },
        [25490] = { 238, 34.000 },
        [25509] = { 239, 34.000 },
        [25552] = { 240, 34.000 },
        [25671] = { 241, 34.000 },
        [25688] = { 242, 34.000 },
        [25705] = { 243, 34.000 },
        [25773] = { 244, 34.000 },
        [25910] = { 245, 34.000 },
        [25918] = { 246, 34.000 },
        [26080] = { 247, 34.000 },
        [26085] = { 248, 34.000 },
        [26102] = { 249, 34.000 },
        [26126] = { 250, 34.000 },
        [26143] = { 251, 34.000 },
        [26159] = { 252, 34.000 },
        [26230] = { 253, 34.000 },
        [26242] = { 254, 34.000 },
        [26262] = { 255, 34.000 },
        [26292] = { 256, 34.000 },
        [26368] = { 257, 34.000 },
        [26376] = { 258, 34.000 },
        [26377] = { 259, 34.000 },
        [26421] = { 260, 34.000 },
        [26426] = { 261, 34.000 },
        [26469] = { 262, 34.000 },
        [26495] = { 263, 34.000 },
        [26497] = { 264, 34.000 },
        [26522] = { 265, 34.000 },
        [26524] = { 266, 34.000 },
        [26639] = { 267, 34.000 },
        [26641] = { 268, 34.000 },
        [26684] = { 269, 34.000 },
        [26691] = { 270, 34.000 },
        [26723] = { 271, 34.000 },
        [26725] = { 272, 34.000 },
        [26825] = { 273, 34.000 },
        [27004] = { 274, 34.000 },
        [27169] = { 275, 34.000 },
        [27431] = { 276, 34.000 },
        [27454] = { 277, 34.000 },
        [27573] = { 278, 34.000 },
        [27597] = { 279, 34.000 },
        [27599] = { 280, 34.000 },
        [27665] = { 281, 34.000 },
        [27700] = { 282, 34.000 },
        [27728] = { 283, 34.000 },
        [27785] = { 284, 34.000 },
        [27827] = { 285, 34.000 },
        [27839] = { 286, 34.000 },
        [27849] = { 287, 34.000 },
        [27861] = { 288, 34.000 },
        [27934] = { 289, 34.000 },
        [27969] = { 290, 34.000 },
        [27975] = { 291, 34.000 },
        [28014] = { 292, 34.000 },
        [28023] = { 293, 34.000 },
        [28165] = { 294, 34.000 },
        [28216] = { 295, 34.000 },
        [28286] = { 296, 34.000 },
        [28369] = { 297, 34.000 },
        [28436] = { 298, 34.000 },
        [28526] = { 299, 34.000 },
        [28779] = { 300, 34.000 },
        [28783] = { 301, 34.000 },
        [28789] = { 302, 34.000 },
        [28843] = { 303, 34.000 },
        [28857] = { 304, 34.000 },
        [28860] = { 305, 34.000 },
        [28902] = { 306, 34.000 },
        [28909] = { 307, 34.000 },
        [29031] = { 308, 34.000 },
        [29190] = { 309, 34.000 },
        [29233] = { 310, 34.000 },
        [29255] = { 311, 34.000 },
        [29260] = { 312, 34.000 },
        [29392] = { 313, 34.000 },
        [29420] = { 314, 34.000 },
        [29432] = { 315, 34.000 },
        [29483] = { 316, 34.000 },
        [29645] = { 317, 34.000 },
        [29705] = { 318, 34.000 },
        [29748] = { 319, 34.000 },
        [29827] = { 320, 34.000 },
        [29916] = { 321, 34.000 },
        [29992] = { 322, 34.000 },
        [30011] = { 323, 34.000 },
        [30028] = { 324, 34.000 },
        [30041] = { 325, 34.000 },
        [30333] = { 326, 34.000 },
        [30334] = { 327, 34.000 },
        [30340] = { 328, 34.000 },
        [30343] = { 329, 34.000 },
        [30382] = { 330, 34.000 },
        [30415] = { 331, 34.000 },
        [30418] = { 332, 34.000 },
        [30456] = { 333, 34.000 },
        [30561] = { 334, 34.000 },
        [30721] = { 335, 34.000 },
        [30722] = { 336, 34.000 },
        [31048] = { 337, 34.000 },
        [31085] = { 338, 34.000 },
        [31181] = { 339, 34.000 },
        [31186] = { 340, 34.000 },
        [31192] = { 341, 34.000 },
        [31216] = { 342, 34.000 },
        [31245] = { 343, 34.000 },
        [31283] = { 344, 34.000 },
        [31354] = { 345, 34.000 },
        [31435] = { 346, 34.000 },
        [31456] = { 347, 34.000 },
        [31471] = { 348, 34.000 },
        [31505] = { 349, 34.000 },
        [31548] = { 350, 34.000 },
        [31629] = { 351, 34.000 },
        [31661] = { 352, 34.000 },
        [31665] = { 353, 34.000 },
        [31934] = { 354, 34.000 },
        [31958] = { 355, 34.000 },
        [32456] = { 356, 34.000 },
        [32466] = { 357, 34.000 },
        [32570] = { 358, 34.000 },
        [32593] = { 359, 34.000 },
        [32654] = { 360, 34.000 },
        [32771] = { 361, 34.000 },
        [32773] = { 362, 34.000 },
        [32819] = { 363, 34.000 },
        [32932] = { 364, 34.000 },
        [32982] = { 365, 34.000 },
        [33021] = { 366, 34.000 },
        [33030] = { 367, 34.000 },
        [33050] = { 368, 34.000 },
        [33337] = { 369, 34.000 },
        [33394] = { 370, 34.000 },
        [33457] = { 371, 34.000 },
        [33590] = { 372, 34.000 },
        [33639] = { 373, 34.000 },
        [33683] = { 374, 34.000 },
        [33719] = { 375, 34.000 },
        [33804] = { 376, 34.000 },
        [33853] = { 377, 34.000 },
        [33909] = { 378, 34.000 },
        [34255] = { 379, 34.000 },
        [34425] = { 380, 34.000 },
        [34507] = { 381, 34.000 },
        [34588] = { 382, 34.000 },
        [34913] = { 383, 34.000 },
        [34920] = { 384, 34.000 },
        [35013] = { 385, 34.000 },
        [35199] = { 386, 34.000 },
        [35201] = { 387, 34.000 },
        [35265] = { 388, 34.000 },
        [35266] = { 389, 34.000 },
        [35282] = { 390, 34.000 },
        [35745] = { 391, 34.000 },
        [35760] = { 392, 34.000 },
        [35832] = { 393, 34.000 },
        [35868] = { 394, 34.000 },
        [35895] = { 395, 34.000 },
        [35930] = { 396, 34.000 },
        [35961] = { 397, 34.000 },
        [36153] = { 398, 34.000 },
        [36187] = { 399, 34.000 },
        [36215] = { 400, 34.000 },
        [36339] = { 401, 34.000 },
        [36393] = { 402, 34.000 },
        [36710] = { 403, 34.000 },
        [36712] = { 404, 34.000 },
        [36718] = { 405, 34.000 },
        [36733] = { 406, 34.000 },
        [36798] = { 407, 34.000 },
        [36807] = { 408, 34.000 },
        [36816] = { 409, 34.000 },
        [36830] = { 410, 34.000 },
        [36864] = { 411, 34.000 },
        [36865] = { 412, 34.000 },
        [36882] = { 413, 34.000 },
        [36895] = { 414, 34.000 },
        [36898] = { 415, 34.000 },
        [36930] = { 416, 34.000 },
        [36947] = { 417, 34.000 },
        [37117] = { 418, 34.000 },
        [37266] = { 419, 34.000 },
        [37329] = { 420, 34.000 },
        [38035] = { 421, 34.000 },
        [38050] = { 422, 34.000 },
        [38083] = { 423, 34.000 },
        [38107] = { 424, 34.000 },
        [38134] = { 425, 34.000 },
        [38182] = { 426, 34.000 },
        [38271] = { 427, 34.000 },
        [38401] = { 428, 34.000 },
        [38468] = { 429, 34.000 },
        [38598] = { 430, 34.000 },
        [38646] = { 431, 34.000 },
        [38656] = { 432, 34.000 },
        [38739] = { 433, 34.000 },
        [38899] = { 434, 34.000 },
        [38901] = { 435, 34.000 },
        [39030] = { 436, 34.000 },
        [39034] = { 437, 34.000 },
        [39046] = { 438, 34.000 },
        [39057] = { 439, 34.000 },
        [39063] = { 440, 34.000 },
        [39118] = { 441, 34.000 },
        [39134] = { 442, 34.000 },
        [39282] = { 443, 34.000 },
        [39532] = { 444, 34.000 },
        [39640] = { 445, 34.000 },
        [40060] = { 446, 34.000 },
        [40100] = { 447, 34.000 },
        [40120] = { 448, 34.000 },
        [40144] = { 449, 34.000 },
        [40482] = { 450, 34.000 },
        [40560] = { 451, 34.000 },
        [40644] = { 452, 34.000 },
        [40784] = { 453, 34.000 },
        [40863] = { 454, 34.000 },
        [65292] = { 455, 34.000 },
        [65306] = { 456, 34.000 },
    },
    data={
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wQgED8P/wrAHwCQHwVAgPBfD/8BMMDQ4NCgLwHQIPDvAQBQwOHw4KAuAE8AUBCxwLCNAH",
        "DwsHAvAFBg4H8AAHCwHQCQ8K8DAKDvD/8A8CEAFPCvAQCw2sDQ8N8BAJXw3QBw8E8AQETwqwAw4/DAYB8AAEDB8N4AQfDQPACA8J8BEECgwNDk8O",
        "DAoF8AEEDwLw//ABCgkFAXAHDwUAAQIBAAUPDEAFDAOQBg0KBwQBcAvfDPAQBQQCEQUfBMAMDwzwBAECEQQfAsACBgovDgfABAsfDggB8AADDQ8O",
        "ArAIDwjwEATfCvAAAw8D8P/wAQ4vDQkFATAJDw4BMAIPDEAKDwiQCk8MCQUBMAsPAyABDw4wAg8M8BYMDwfABR8CAQ0M+wAMDQEQCw8F8AABBQwf",
        "DQNwAQcNHw0HAfADAQ0PC7AIDwjwEAkPDAMBYAIFDg8FwAIvBPAXAy8C8OMBCQsOTwwIAxAMDwgwAg8MMAIfApAEBggLDU8MCAMACw8DIAEPDjAC",
        "DwywAQIB8AMREAgPCtANDwgB/wQCEAgPB/ADBA0fA2AMHwsF8AcDHwWgBw8I8AUBAgFwCQ8HoAYPC8ACLwTwFwMvAvDnAQQHCg4vDQcDDw4BIAIP",
        "DDAIDwrwAAEFCQwvDgALDwMgAQ8OMAIPDLAE/wYMEAUPDNAHDwwAAgHwAAECIAcPCfAFCARwBAkD8AoJDwqgBw8I8AUGDwtwCQ8HoAEfAbACLwTw",
        "FwMvAvDsAwcLDwsACQ8IIAIPDCABDg8E8AQBBQkMAAsPAyABDw4wAg8MsAT/BgwQAw8O0AMfATAB8AIFDwvgBw0M+wIMDQTwBQQPDqAHDwjwBQUP",
        "C3AJDwewDg8EsAElAfAXASUB8O8BBAACDw0gAg8MIAcPDPAKCw8EIAEPDjACDwywAQIB8AMBAhACH+AODwMgA/8FDOAG/wYD8AYODwKQBw8I8AUE",
        "DwtwCQ8HgBEACw8H8P/wIQsPBBACDwwgDQ8E8AoMDwUgAQ8OMAMPDvAXHwHQDA8FIAIfC/oBCwrgBQ8MYAYPCnAODwPwBg0PBJAHDwjwBQT/BwsA",
        "CQgB8P/wExFwERAGDwgQAg8MEAcPC+ABcBEAETABDw4wAQMC8BcODwPQCg8HIAEfAVACCAIACQsKBfAEBQ8MYAYPCnAODwPwBgwPBZAHDwjwBQQP",
        "DnwODw58DQ8K8P/wFwifCxADDw0QAg8MAAEODwPgDI8IEgEwAQ8OUAECAeAK/gUfBNAIDwkgAR8BIAIHDB8MAQ4vCPADBQ8MYAYPCnAODwPwBgsP",
        "BZAHDwjwBQQPC3AJDwdwBQ8K8P/wFwcPDRoODwsKCw8LIAgEEAIPDBAECPAACw8LCg0PDAoMDwcJ/wEF4Ar/BwXQBg8KIAEfAQAIDi8KBQEAAQAE",
        "HwHwAgUPDmsNDw57HwPwBgsPBZAHDwjwBQQPC3AJDwdwBQ8K8P/wFwYPBxALDwEAAQ8LYAIPDPAECg8CAAgPBAAFDwcILCsMH0scDQXgCQ8J8AQR",
        "0AUPCyABHwEAAw0JBQFgDQ8E8AIF/wYD8AYLDwaQCA8J8AUEDwtwCQ8HcAUPCvD/8BcGDwcQCw8BAAEPCwADDk0fTQnQCg8CAAgPBAAFDwcAAwIw",
        "AQ8O8AgJDwmgAfAIBQ8MIAEfAcALDwXwAgUPDGAGDwpwDg8D4BFADA8HkAgPCUACAdAEDwtwCQ8HcAUPCvD/8BcGDwcQCw8BAAEPCwACzwnQCg8C",
        "AAgPBAAFDwcEDgwBIAEPDvAICQ8JkAUfDQgB8AQEDwwgAv8CBvACBQ8MYAYPCnAODwPgCw8NCgcDAAMEApACAwIAAwcLDg8J0AQPDnwODw58DQ8K",
        "8P/wFwYPBxALDwEAAQ8LAAEPDYAGDwnQCg8CAAgPBAAFDwcBDQ8JIAEPDvAICQ8JYAQJAAk/CPAEAw8NIAIKSQofiQTwAgUPDGAGDwpwDg8D0ANf",
        "DgsGAZACBgoOTw4CwAT/Bwrw//AXBp8LAAEPDYAGDwnQCo8HAAIODwMQAQ8OMAES8AEJDwkwAwgNHwcCAAEIDw3wBAMPDjAWMAEJDQaAIeAGDw5s",
        "DQ8OfB8D8AACBAYJDD8LBgEwAQYMPw0KBgQC4AQPC3AJDwdwBQ8K8P/wFwYPDBoODyoPCwABDw2ABg8J0AoPGg0PCwoMDwcQBs8M8AEJDwkQCg4/",
        "CwUgAR8B8AMCDw4wDQ4gAe8G4Af/BgTwBQEECQ4fDgcRCA4vCwYC8AQEDwtwCQ8HcAUPCvD/8BcGDwcQCw8BAAEPCwABDw2ABg8J0AoPAgAIDwQA",
        "BQ8HIAwPDowNC/ABCQ8JEAYPDQkFAVANDwTwAwIPDjANDjAPDDUIDwo1BgcD4BFwBg8KgAIB8AkECh8eHwsGAfAHBA8LcAkPB3AFDwrwLAEmAfDl",
        "Bg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAFDw3wDAkPCSABkAsPBfADAg8OMA0OMA8LMAMPB0AB8AoGDwrwFgQ/BfAIAwAEDwtwCQ8H",
        "cAUPCvAsAy8C8OQGBw8HEAsPAQABDwsAAh+NDg8JwAcKDwIACA8EAAUPBzANDwMwAggF8AQJDwnQCw8ZDQ8MA9ACHwADEA0OMN8HsAECAaAGDwqw",
        "AQIB8AYEDg8LDA8OBPAHDQwGDwtwCQ8HcAUPCvAsAy8C8OMHLw0bDg8rDwsAA88KsAsvGw0PDAsMDwcQAwkEARACEAMPDgLwAwr/Bw7QAh8EDwcA",
        "DQ4AAgMADwszBg8JQwKwA/8OBfAFBR8JEAkfBfAFAw4vDn0ODw59Dg8K8CwDLwLw4wENrwwQAZARArAErwgQCA8HIAsOAgAJDwrwAwsOPR9tDi8J",
        "BAIACg8FwAIfAw4PBQwOAAwOAg4LMwYPCUMCsAMOHUwNDw5sDR9cHQ4F8AQFHwcwBx8E8AUBCP8IDPD/8BYDDw4CEAEeAQAR8A0HDwwgDQ8CABEA",
        "AQ4PAhABDw4QAQ4PBPAIDQ8HQAYfCQIwBQ8JwAEfAAIMDw0OAAYPDA7PB/AFBA8MYAQPDPANAg4PB1AJDw4C8AYDDQ8OA2AFHwZgAQLw//AXBw8L",
        "IAYPCCAB4BGwDA8GEAUPCjAHDwogBg8JIAYPDPAIBw8OASAKDw0EUAIOBcABHxABDA8OEAQODwswAw8HMAEC8AUEDwxgBA8M8A0MDwtwDA8L8AcB",
        "Ch8GYAQfBvD/8CAMDwQQAR4BEAkP3g8FsAMPDSANDwIQAQ4PAiANDwIgAQ4PBMABgAIFAiALDw0CYAEC0AEfIAENDwQQBe/wBQQPDGAEDwzwDAcP",
        "DgJwAx8G8AgHHwZgBR8E8P/wHwQPDCAIDwcQCf8ABcAKDwYQBw8JEAEWIAYPCkAIDwvADQ4NHAsaGQgXBgULDw4EAhHwBQIfMAIeAhAJDwokBQ8O",
        "RAXQBA5dH30fXQ4FwAsOTR8OnQ4PDk0OD/ACBh8GYAcPDgPw//AfDF8OEBFAAh8DMAECAcADbwEABwkHBgUDAQQCQAIPCwGwDf8GHh0cB8ACH0AG",
        "BSABCgUwBwVAAQLABP8KBcAL/w3wAwYffR8OAvD/8B4GDw4rDAeACg8L8AYMDw0bDAkAAQ5fDgwJBgMgAtACERIDFBUGFwsfGgsMHQ5fCMAC/wwB",
        "sBFABA8MYAQPDFARwAIBoAEODwegAQLwBAmvDQLw//AeAQ4PArADHwPwBgcPCkACFgcICQsNTw4LCAUC8AkBDg8KMAUMDQEAARIEA8ADDAuaCx+q",
        "CwwB8AMFDwxgBA8M8BIKDw3wEgEODwtwAfD/8CAKDwewCw8K8AcCHwGwAQMGCAsOPwPwCAoPDgEAAggNHwsD8A8BDA8H8BEGDw1gBQ8N8BEFHwXw",
        "EwYfBvD/8CgGCwawAwwC8AgMCgLwAgMIDgbwCAILDgkQAR0IAvARAw4H8BIECQhgBBnwEQQNCvAVCgYB8P/whgEgAfAVAfBCEfD/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8LYGDArwAAoMBvABAgQC8AIR8AwDCQPgAwSwAcAIA7AF",
        "AvAEBAIgCgcBsAEIsAUHApACCwWwAQnwAgcMCDACCwWwAQoBkAEMAfAJAwwI8DsCDR4PDgwE8BAGDi8OCwPwABsG8G4GDwzwAA0PB/ABCQ8HUAkN",
        "BlAEDT8NBuAMDh8NCSABDB8NBgGgBR4BkAUNgAoLAwUfCgKAAw8NAfADDQ4DAAcfDggBgAEMDweQAQ0fCgNgAQwfDQaAAQwPCPABBw8IMAsfDQaA",
        "AQwPCpANDwgwBQTwAgIOHwXwFQIGAvAAAgsD4AZfDvAQCl8OAeANDwfwAQMOLw4LAcADAvEKAgPwCQIBwAES4AX/BAbwAQgPB1AKDwZQB28EwAJf",
        "BhACBwsvDQaABh8OBIABHwVwDA8DBwwfDgVgAg4PDQLwAgcPDgIABAkOHw0FYAINDw4FkAIJDi8JAUABBQovDANQAg0fBvABBg8IIAEGCy8LAlAC",
        "DA8OBJAIDw4BEAYfBfABCS8L8BQJLwTgCR8KAsAEBQMSBR8B8A8GBRMCBh8G4AwPBvABBh8ODR8JwP8OsAUCkAL/AQjgBR/9AB8F8AEHnwVQFgMB",
        "AAIMDwrAAgUDAgELDwhAAgcOHwsBQAEJHw0CoAoPCnAMDwMQBAwfCEACDQ8NAvACAg4PBzABBg0fCUAFDg8NA9AECx8OBmABCA4fBTAEDg8NA7AK",
        "AjAGDwhQAggODw4FMAQODw0CoAEODwgQAgwfB6AIARABHwYODwHwEgs/DgHQBT8IAfAAAR8B8BUKDwrgCw8G8AERIAYPC8D/DqADHw4MCQYDQAIP",
        "Hj0ODw5NDg8I4AUPDPAADQ8F8AEHDw1cDg8FsAQPDvACCA8JYAEIHwwBIAMNHwoBsAMPDnAMDwMwCB8GIAINDw4C8AMKDwxwCB8KEAEJHwwB8AED",
        "Cx8JcAEKHwYAAQkfCwGwCQ8OBCAGDwcwASACCx8FEAcfCwHABw8OIAEKHwaABw8MAQAGDw4ACg8D8BEJHwcCDg8F4AwPDR8OBuABHwHwFQYPDeAL",
        "DwUgAQy7CTAFDwvAAgHwCgECoAUMDV8MCQUCcAUPCvAHBQ8M8AANDwXwAQcPB1AKDwWwAR8C8AEIDwmAAw0PDBAIHw4G4A0PAhADBwYQDA8DQAYf",
        "AwADDg8NAvADBR8DgAUfBwALHwfwBQcfCoAIHwMHHwfQAwwPDgMQBg8HIAMOBTAJHwMHHwfgAR8EMAkfBmACDg8KEAoPCQAIDwbwEAUfBxAJDwng",
        "DA8FAwsfCAAFCASQAR8B8BUDHwHQCw8FMM8LMAUPC/AqAgQHCQw/DQRQBQ8K8AcFDwzwAA0PBfABBw8HUAoPBQARkAwPBPABCA8JkAIODwcACw8L",
        "AvAACg8GEAUPDBALDwNQCg8KAw4PDAHwAwIOHwiQBg8OAgMMA/AHBA4PCIALDwwACQPwAAEKDw4CAAYPBxADDg8KQAsPCwELA/ABCw8IQAkfBFAL",
        "Dw4BEA0PBQAGDwfwEA0PCyAGDwzgDA8FEAYOCAAJDweQAR8B8BYfA9ALDwUwH4AEDwswBQ8L8DADBwoOBVAFDwrwBwUPDPAADQ8F8AEHDwdQCg8F",
        "AAcPCgNwCg8H8AEIDwlAAwYFIAcPDgABBRAFBgTABw8JEAQPCxALDwNQAh8CGwHwBAwPDB8DkAwPB/ALBB8EcAIfA/AECQ8NAQYPBwAEDg8KUAIf",
        "A/ADBw8LUAoPDgIwBh8FEAIfAgAECfAQBR8CIAMf4AwPBSACBAAIDweQAR8BoAECAfACARIgDQ8F0AsPBTAfgAQPCzAFDwvwNAFQBQ8K8AcFH/4A",
        "HwXwAQcPDVsODwUADS8LBVAIDwjwAQgPCUAIDwwgAQ4PAzAMDwjABA8LEAQPCxALDwMABRwgDQ8GARAGDQzwAAkPDgEIDwxACg0HEAcPDCAEHQGw",
        "AkAhBw8NMAoOBxAMDwcQAh8D4AsPCQUPFx8IIAkMBhAMDwcQAR0DwAQfUAEMDwwgAw4PCSAEDw7wFAwPCTABDwjgDA8FUAgPDl0OAhABHwGgBP8G",
        "CiALDwfQCw8FMB+ABA8LMAUPC/ABEfADEfANAgEwBQ8KQBHwAAX/BAXwAQefBQABBAkvDQUwBg8K8AEIDwlABw8LMAwPBjALDwfAAg8NEAMPCxAL",
        "DwMABA8NIAoPCCAFDwzgBx8DAAENDwcwCg8HEAMPDiADH7ADDQcwBQ8OAA0PBiAKDwYQCA8KEAEfAuABDA8IDw4PDgQwCg8GEAgPCiAfAsABHwJQ",
        "Ag4PCAABDA8NASAGDwzwEwQfAkAE8AAMDwVQB48BEAEfAaAE/wYKIAkPCdALDwUwH4sMDwswBQ8L8AEL/wUK8AARcBEADd8I8AAFDwzwAA0PBfAB",
        "Bw8HUAoPBTABBw4fCwIQBQ8L8AEIDwlABg8KMAoPCDAKDwfQDw4QAw8LEAsPAwAEDwwgCA8JIAUPDOAFDwYgBB8CIAkPBhABHwEQAg8OsAUPDgIg",
        "BA8NAAYPDSAJDwYQBg8MIB8B8AACHh8LAkAJDwYQBg8LIB8C0A0PBWAGHwMJDw4CMAgPC/ATCA8L8AcMDwVQBw8HQA4PARABHwGgAQIB8AMBAiAH",
        "DwrQCw8FIAHPDDAFDwvwAQoPDmwfDWwODwnwAAafDQANDj0ODw49Dg8I8AAFDwzwAA0PBfABBw8HUAoPBVABCC8IAAQPDfABCA8JQAYPCjAJDwgw",
        "Cg8H0A4PAQADDwsQCw8DAAMPDCAIDwogBA8M8AACQAoPCiAJDwYgHwIQAg8OwAsPCiADDwwQDQ8EEAkPBRAFDwwgHwHwAQcfCWAJDwUQBQ8MIA4P",
        "AdALDwdwCg8OHwVACQ8J8BMMDwYwAvACDA8FUAcPB0AODwEQAR8B8BYGDwzQCw8FMAGwATAFDwvwAQoPB2AMDwNgCA8J8AAFDw0aDQ8LGg8NYAUP",
        "CvAHBQ8M8AANDwXwAQcPB1AKDwVwAgsPCwADDw7wAQgPCUAGDwowCQ8IMAoPB9ANDwIAAw8LEAsPAwADDwwgBw8KIAQPC/AGAx8DEAkPBiAfAhAC",
        "Dw7AAg4PAhADDwwQCQ8JEAkPBRAEDwwgHwGgBg4NPB8NPA0OBAkPBRAEDwwgDg8B0AkPCXABDh8IUAoPCPASAR8CIAQOCPABDA8FUAcPB0AODwEQ",
        "AR8B8BYEDw3QCw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAHBQ8M8AANDwXwAQcPB1AKDwWQBggAAh/wAQgPCUAGDwowCA8J",
        "MAoPB9AMDwIAAw8LEAsPAwADDwwgBw8KIAQPC/AHCw8KEAkPBiAODwIQAg8O0AgPCRADDwwQBQ8OEAkPBRAEDwwgHwGgBu8ECQ8FEAQPDCAODwHQ",
        "Bw8KcAINHwFQCw8H8BIFDw0gBx8OAfAADA8FUAcPB0AODwEQAR8B8BYDH9ALDwXwBgUPC/ABCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw1gBQ8K8AcG",
        "H/4AHwbwAQcPDVwODwXAAh/wAQgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsPAwADDwwgBw8KIAQPC8ACAXADHwIACQ8GIA4PAhACDw7QAg8OEAMP",
        "DBABHwQACQ8FEAQPDCAfAaARQAYPB0ACAQkPBRAEDwwgDg8B0AYPC2ABDC8FUAwPBvASCA8KAAEKHw0D8AEMDwVQBw8HQA4PARABHwHwAAHwBQIf",
        "AcAM/woL8AEKDwdgDA8DYAgPCfAABA8JEAkPAxAPDWAFDwrwBwb/BAbwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsPAwAD",
        "DwwgBw8KIAQPC8ALvwkACQ8GIA4PAhACDw7gDA8FAAMPDCAMDwgACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B0AUPDGALDw4IDwxQDA8G8BIK",
        "DwcFDh8JAfACDA8FUAcPB0AODwEQAR8B8AAM/wgDwAsN/AkL8AEKDw1sDg98Dg8J8AAEDwkQCQ8DEA8NAAUdLA0PDjwNDPABIfAAIfABEXABcAMO",
        "DwMQAR8C8AAIDwlABg8KMAgPCTAKDwfQCw8EAAMPCxALDwMAAw8MIAcPCiAEDwvACw6NDg0DAAkPBiAODwIQAg8O4AcPCAADDwwgBQYBAAkPBRAE",
        "DwwgHwHwAgYPB2AJDwUQBA8MIA4PAdAEDw1QCg8OAwEODwRADQ8F8BIMDw0fDAPwAAEgDA8FUAgPB0AODwEQAR8B8AAJH70OHw49Dg8F8CoK/wUJ",
        "8AAEnw0ABc8M8DoCDg8LMB8C8AAIDwlABg8KMAkPCTAKDwfQCw8EAAMPCxALDwMAAw8MIAcPCiAEDwvwDAkPBiAODwIQAg8O4AIDEAMPDGAJDwUQ",
        "BA8NIB8BsAENPA0PDTwNAgAJDwUQBA8MIA4PAdADDw5ACR8FEAkPCUANDwXwEg4fDQXwAQQOARAMDwZQCI8BEAEfAfAABg8NwA4PBfAIEfAAEfAF",
        "Cg8HYAwPA2AIDwnwAAQPDRoNDwsaDw0ABA8KIAUPCiADDwzAAgHwCgECoAMOvQowAg0PCwEwHwLwAAgPCUAGDwowCQ8KMAoPB9AKDwQAAw8LEAsP",
        "AwADDwwgBw8KIAQPC/AFCQFACQ8GIB8DEAIPDvADAw8MYAkPBRAFDw0gHwHAzwIACQ8FEAUPDSAODwHQAw8OMAkfBiADDw5ADQ8F8BEBLwrwAg4P",
        "CRANDwcCCAkgCHwNAhABHwHwAAMfwAsPCPAIBP8CBfAFCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvA/w4CkAPPCyADDQ8LAUAf",
        "A/AACA8JQAYPCjAJDAkwCg8H0AoPBAADDwsQCw8DAAMPDCAIDwsgBA8LwAFQCA8LQAkPBhABHwQQAg8OsAcNTA0PDkwNAQkPBRAGDw4gHwHADw4g",
        "Bg8HIAwPAgAJDwUQBQ8NIA4PAdACHyAJHwZADg8EMA0PBPARAg8ODQ8J8AEFHwIAFwQFHwHgAR8B8AABHwKwCA8M8AgEDw7bDg8F8AIGAwAKDwdg",
        "DA8DYAgPCfAABA8JEAkPAxAPDQAEDwogBQ8KIAMPC8Afbi9eH34fApABAgEAESAMDwEQEQAEDg8KAVAfA/AACA8JQAYPCqAKDwfQCg8EAAMPCxAL",
        "DwMAAw8MIAYKCCAEDwuwBAsBMAMfBUAJDwYQARkDEAIPDrAI7wEJDwUQAxYgHwHADw4gBg8HIAwPAgAJDwUQBRogDg8B0AIfEAkfB1AJDwkwDQ8E",
        "8BEDDw0CDg8H8AELDwlADA8H4AEfAfABDg8EsAUPDvAIAw8N0AsPBfABBR8FCg8HYAwPA2AIDwngBQYPCRAJDwMQDw0ABA8KIAUPCiADDwvAAXAO",
        "DwVQDQ8GcAHgBg4GEAcPBxAFDgQCDglwHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQCw8DAAMPDIAEDwuwDA8MARACDQ8JIAIBAAkPBnACDw6wEQAH",
        "DwcQCg8DMAEACQ8FcB8BwA8OIAYPByAMDwIACQ8FcA4PAdACHxAGDwdgBQ8NMA0PBPARAw8NAAQfBPAABA8OATAFDw3gAR8B8AEMDwawAh8D8AcD",
        "Dw3QCw8F8AECCx8ODw5tH30ODwnQBS8NGw0PKw8NAAQPCiAFDwogAw8L8AUEDw4BUAYPDfAICg8FEAEPDRAKDw0RgB8D8AAIDwlABg8OrA4PB9AK",
        "DwQAAw8LEAsPAwADDwyABA8MsAMNDwwRDA8MASAcAQkPBnACDw7gBw8HEAoPA1AJDwVwHwHADw4gBg8HIAwPAgAJDwVwDg8B0AEfIAJwAR8CIA0P",
        "BPARBA8MEAgPDgHwAAwPBkAODwMED44PEAEfAfABCg8IwA0PBvAHAw8N0AsPBfADB/8HCuAMrw4ABM8L8AUIDwpwDQ8F8AYBDg8BIAsPBAABDQ8H",
        "kB8D8AAIDwlAB+8I0AoPBAADDwsQCw8DAATPDMACDQ8MAhwBIAkPDgEJvw7gBw8HEAoPA1AJvwHAHysMDw0rDg8CAAm/AtABH8ANDwYgDQ8E8BEF",
        "DwsgDA8L8AAGDwtACg8IBK8QAR8B8AEIDwvACg8K8AcE/wIF8AQEDg8JcAcPDQFQEeABDg8EIAwPAwARAAQPDisNDw4rDA8L8AUODwVwBw8L8AYG",
        "DwowBg8JEAUPDgGAHwPwAAgPCUARIAQPDlAh0AoPBAADDwsQCw8DAAQNLA0fXAvQAQ0PChEgBR8EAAkNLB8NTA3gBw8HEAoPA1AILA0PDlwCwM8C",
        "AAkNHA0PDkwNAtABHwGwCg8KIA0PBPARBQ8LIAMfBuABjw0AAYABEAEfAfABBw8OwAcPDfAHBA0cuywF8AUDDg8JcAgPDPAIBQ8MIAQPCjAEDwog",
        "BQ8KIAMPC/AEBg8NgAIfAvAFBg0EMAMPDSAMzwPwAAgPCaANDwTwBgoPBAADDwsQCw8DUAEODwPwBQIODwcgAx8FYAwPBvAFBw8HEAoPTQdAAw8O",
        "AfADDw4gBg8HIAwPAkAEDw7wBQEfAbAHCQQgDQ8E8BEGDwwwCg4F8AALDw5NDwXQAR8B8AEDFwGwBB8B8DAEDg8HcAsPCfAICg8GIA0PAyAEDwog",
        "BQ8KIAMPC+ACASAMDwiQCw8IIAEC0BFwBSEABs8EoAEwCA8JoAgPCfAGCg8EAAMPCxALDwNgCQ8J8AYFHwMAAg4PB3AGDwzwBQcPBxAKXwhQCw8H",
        "8AMPDiAGDwcgDA8CUA0PBfAEAh8B8AINDwXwAALwAAYPDTACAfABBw8K8AUBHwHwEQEfBPAxBR8EYAIODwXwBwMPDSAGDwkgBA8KIAUPCiADDwvQ",
        "Av8K0Ai/CQABHwKAEaAHHx4vHh8FUAQPDvAGCg8EAAMPCxAMDwNgBA8O8AcKDwwBDA8JgAEfAvAEBw8HEAoPAyARUAcPDPADDw4gBg8HIAwPAlAI",
        "DwrwBAIfAfACDQ8F4AL/Aw3wBwMPDmABwAEfAvASDA8I8AENDv0JHgvwAwgPDn0ODw4C8AcKbwEQBA8KIAUPCiADDwzQAg8efQ4fDn0eD9AIHSwO",
        "Dw4cHQkQCw8H8AYHrwYCQAEfA2ABArAKDwQABA8LEAwPAxFAAR8DQBHgAQ4PDg8LMAJQDA8HQBHACA8IEAoPA0ACATAEHwEgARKwDw4gBg8HIAwP",
        "AhEwBB8BMBHAA/8HBuAC/wMO8AgfBEACL74fAtAPDv0CDg8M8AEN/wwL8AQMrwwB8AcEHzsJIAQPDiwNDw48DwzwCggPDgGQAfADAh8EYAcPC/AG",
        "AQKAAQL/AgiwCw8EAAQPCxAMDwMF/wAH8AAHHwtA/wAHwAUHBRALDwNADd8HsM8CCt8JwAT/BwfgAQQD8gADBfAIDA8HQAL/AQPQ/wcC8AACAaAJ",
        "Dw0BoAEC8AQDHwVgEfAJDQ8EYAbPDfAJBR8E8A8KDwtwBA8O8BIBDw7dDg8IsAwPBQACBwYQDQ8EBQ4NrB0OB/ABDQ8GQA4NrB0OB/ACCw8DQAwd",
        "jB0OB6ABDRxrLAIKHZwNDgnAAQIB8AMBAgHwLAoPC1ADAdAB4AQS8QMCAfAMBh8F8BMJDw4B8BEIDwlgEaAR8AkFDgjwDwENDwJwAg0KAvAxBQYD",
        "UAUGAvATBgkD8BgKDATwkQYIBfBKAwwJ8BQCHwbwEQQLB/AgAfASAvD/8LIDAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8NAEBQPw3QEUAfB9A/AIIfAWEvBWIfAGAQRQDQ8HYAMMDR4NCfACAfAAAwnwHQkOCfAJAgPQBPAPAh0C8AoFAfAR",
        "Ah8F8AENDh8eCwLQBgkGcAIZAvAXAx0CoAIB8A0BCw8H8AcKDwswAhcBMAYHBAAFDh8OCfAAHwIwDB0LBQAU8AoTAgHwBgECAwLwAQgDsAxPCwPw",
        "AwgPCwMwDA8GYAZfBvABDAoC0A0PCfAFAw0GQAECAbAKDwnwAAEHYAkPDAcCgAEKDwTwAAJgEjABHwHwCQUfCwcD4AQNCbABHwTwAAJvC9AJDwlw",
        "Ax8CMA0OHw4MBuAHDgoFAXACHwFwAQYMDwnwDAMNHwfwBwgPCjADH0ALDwYACU8F4A4PASAEPw4CDQ8IUAgOLwwEsAn/DAnwAAQfCwOAAW8OAfAB",
        "AQ4vCQEQCw8GYAMEAhALDwjwAAUvCAGgBw8OAvAFCh8NBiAF/wAI8AAHDw0FQAw/DAcCQAEMHw3wAA0MBDABHwIwHwEACg4PDgoB8AIHTw4KBgKA",
        "AQovBrAfBPAABQsHBQMECw8N0AgPCXABHwEgA28DwAMOLw4IAlACH2ACCk8D8AoIHw0D8AgIDwkwAg8OQAoPBQADAhELDwfgDg8BIAIDEQwPBQof",
        "CwEgAl8OAaAJ/wwJ8AAIPwkBYAEFAwEAAQQfBvACBz8OBQALDwYAAZAIDwnwAAEOLw4GgAMfBvAGBT8NBAAF/wAH8AAKLwwEIAIfCw4vDAQQAg0f",
        "CwLgBS8LAyAfATAfEA4/B/ADDg8LCg4/DQZQBA4fDggBsB8DMBIBgBEwBQ8N0AgPCXABHwEgAgMBEAEODwXQAgYKDi8KAjABH0ACCi8OCgYB8AkD",
        "DB8MAfAJBw8JMAEPDkAKDwVACQ8H4A0PAWAKDwQABQ4PCyAEDw4CAAMODwSgEgGQBg8MMAECQAES8AENDw4fDgXACQ8K8AIEDw0GDh8DCw8GAAwE",
        "gAcPCfABCw8JCx8NA1ABDQ8M8AgODwkOHwoCAcAKDwfwAQ4PDh8KAhAfAgAECQ4PBwABDR8H8AINPwgBAB8BMB8AAQMBAAgPCfADDA8HEAIGCg4P",
        "C0AILwkB0B8DMAi/CDAFDw3QCA8IcAEfAYAMDwbwAgUMHw4HIAEfMAcvDAXwCwEJTwsC8AgHDwkwAQ8OQAoPBUAJDwfgDQ8BYAoPBBACDg8KEAQP",
        "CyAKDwfwAgULBSAGDwwgBQ8M8AkMDwUGDh8GsAUPDvACBA8MAAEJDwMLDwYHDwyABw8J8AELDwYABQ0PBlALLwTwBw4PAwEJHwPQCg8H8AEODwQI",
        "LwMAHwIwBQQACx8F8AMLDwYLHwkADg8BMB9ABg8J8AMLDwdQBAYwCh8MA/AAHwMwBw8OfA4PBzAFDw3QBw8IcAEfAYAMDwbwBAQLHwwCAAEfEAIM",
        "HwsE8AsBCA4PDgcBBg4fCPAHBw8JMAEPDkAKDwVACQ8H4A0PAWAKDwQgAw4PBQAEDwsgBw8J8AIMDwggBg8MIAEODwbwCAwPBQABCQ8HsAIfAvAB",
        "BA8MIAQCCw8GAg4PBnAHDwnwAQsPBhABCAVACQ8OCw8OAvAGDg8DEAMNAtAKDwfwAQ4PAwACCg8DAB8CUAgfBfAECw8DAAQNCQAODwEwH0AGDwnw",
        "AwsPB5ABCx8J8AIfAzAHDwlwCA8HMAUPDdAHDwhwAR8BgAwPBvAGBA0PDgQBHwADDg8NBPANBQ8OCAEgAQgfDAPwBQcPCTABDw5ACg8FQAkPB+AN",
        "D3oNDwQwBg8NAAQPCyAGDwvwAQMfAiAGDwwwBQ8OAvAHDA8FIBTADg8E8AEEDwxACw8GAAYPDgEwARAHDwnwAQsPBoAJDw4DAQ0PDPAGDg8D8AMK",
        "DwfwAQ4PAyAFAgAfAkACHwfwBQsPAyADAA4PATAfQAYPCfADCw8HkAsfB/ADHwMwBw8JcAgPBzAFDw3QBw8IcAEfAYAMDwbwBwEJDw4EDw4EDg8I",
        "8BAFAWADDA8OBfAEBw8JMAEPDkAKDwVACQ8H4A2vBEALDwYEDwsgBAkE8AEKDwowBg8MQAsPCfAHDA8F8AIMDwbwAQQPDEALDwYQDA8JMA0HAAcP",
        "CfABCw8GcAcfBBADDg8H8AUODwPwAwoPB/ABDg8DUB8CQAsPDPAGCw8DQA4PATAfQAYPCfADCw8HgAkfBvAEHwMwBw8JcAgPBzAFDw3QBw8YDg8O",
        "CSABHwGADA8G0AMRcAcPDi8OBXARA+ACEdABCh8H8AMHDwkwAQ8OQAoPBUAJDwfgDQ8BYAoPBEAEDwwEDwvwBgMfAzAGDwxABB8C8AYMDwWwAUAK",
        "DwjwAQQPDEALDwYQBA8OARAEHwEHDwnwAQsPBnABCgQwBh8C8AQODwNAAQIBoAoPB/ABDg8DUB8CMAIvCgHwBAsPA0AODwEwH0AGDwnwAwsPB3AF",
        "HwfwBR8DMAcPCXAIDwcwBQ8N0AcPCAs/BxABHwFAAiAMDwbQ/w4B0Ar/BQnwAgcPCTABDw5ACg8FQAkPCOANDwFgCg8EAAIYAgANDwYPCwAGCAbw",
        "AgwPCkAGDwxQDQ8K8AYMDwWwCQsDIAgPCvABBA8MQAsPBiALDwcQCg8KAAcPCfABCw8G8AALDwvwBA4PA0AH7wfwAQ4PA1AfAjAJDwsODw0D8AML",
        "DwNADg8BMB9ABg8J8AMLDwdgAQ4PCvAGHwMBAxAHDw58Dg8HEAIABQ8N0AcPCAEQBg8MEAEfATAEDwcQDA8G0A8dnA0frB0PAZADCwUBCQ2sDmwN",
        "BBABBNAI/wgI4A0Peg0PBAADHwIACQ8LDwsACg8K8AIFCwJABg8MUAYIAvAGDA8FoAEODwcgBw8L8AEEDwxACw8GIAUPDQACHwMABw8J8AELDwbw",
        "AAIfBvADDg8DQAfvB/ABDg8DUB8CIAEODwIDDQ8OBPACCw8DQA4PATAfQAYPCfADCw8HYAoPDAHwBh8DBw8NCAm/CggNDxUPDdAHDwggAQ8OEAEf",
        "ATAKDwsQDA8G8AsBH/AJCx8OCgSAAQsOAmACBwwfAsAILFsODw2LLAjgDa8EAAIfAQAFLwwACQ8J0AECAYAGDwyQAQIBwAIBIAwPBRABAgFQBw8O",
        "ASAFDw3AAgEQBA8MEAECAQsPBjANDwQJDwsQBw8JoAEPDi0fDh0ODwmwCA8OAcACASAODwMAARIAEbAKDwewAgEgDg8DEAECAQAfAiAEDwsQAQof",
        "BrACASALDwMQAQIA/wAJ8AMLDwdQBB8D8AcfBAgNLwwFcAUMPwoFDw3QBw8IIAEfEAEfASABHwQQDA8G8AsBH/AJBgoOLwwFUAQNDw4EQAULPw4I",
        "8AcGDwzwDA0PAWAKDwQAAR8BAAIPDhIACQ8J0AP/CgSwAr8GQAEODwgwBA8NsAKvAwsPBjAIDwsODwMQBw8JoAG/CQABkAEODwiwAr/gCg8HoAK/",
        "BwAfAiAJDwYwCh8CkAOvCwENXB9cDQnwAwsPB1AMDwnwCB8DEAIHDR8NBjAFDR8OCQUBAAUPDdAHDwggAg8OEAEfASAIDwwgDA8G8AIKix+rDAbg",
        "AwgOHw0GEAIKHwsCIAEHDS8LBgPwCgsPB/ALDQ8BYAoPBAABHwEAAR8gCA8J0AP/CgSwAg8OLR8OLQ4GQAcPDgEwAw8OsAIPDi0fLQ4DCw8GMAIv",
        "CiAHDwmwAgEgCw8GICEfni8CoAIOPR89DuAKDwegAg8OLR89DgcAHwIgDQ8DQAsFoAMPHh0fDg0eC3Af8AsLDwdABA8OAfAIHwNABAwfDAMCCx8M",
        "BkAFDw3QBw8IIAQPDBABHwEQAg4PBCAMDwbwAg3/BwfwAgULHw0EAh4GIAEIDh8MBgHgAQ7NH80OwA4Pew4PBAABHwEQDg8BEAgPCdABApAGDwyg",
        "EfACDA8FgAEODwdAAh/wAQQPDEALDwZACh8CIAcPCfABCw8GQAHfB/ACDg8D8AMKDwfwAQ4PA1AfAhABH0AR8AILDwOwH/AEAgFADA8HQAsPCJAB",
        "AsAfA2AEDD8NBWAFDw3QBw8IIAgPCQMQHwEQCw8KMAwPBvACDA8EYAgPB5AR8AQDCx8KAwEgBQ4fCgPwAgH/DsAOrwUAAR8BEA0PAhAIDwnwCgYP",
        "DPAPDA8FgAoPDFABHwHwAAQPDEALDwZACw8MMAcPCfABCw8GUAIBoALwAw4PA0ACAbAKDwfwAQ4PA1DfCPACCw8DUAFAH0ARsAL/DgKwHwMAAQkB",
        "MAEMHw4DcAUPDdAHDwggDQ8HDggAHwEABQ8OAjAMDwbwAgwPBGAIDwfwEgUNDw0EAAEKHwkC8AUDAgHwCQEDwAGQEQABHwEQDQ8DEAgPCfAKBg8M",
        "8A8MDwVwBB8EUAEfAvAABA8MQAsPBjAFLwEgBw8J8AELDwbQBgXwBw4PA0D/AAfwAQ4PA1AfDYwODwjwAgsPA0AC3wewAh9OL/4CHwKwHwMACw8O",
        "BRABDA8NCg8OBGAFDw3QBw8IEAUPDAYfAw4PAQAKDwZADA8G8AIMDwRgCA8HcAEC8AMRMAEJHwkNDwwEUAHwDQQJCPAZAR8BEAwPAxAIDwnABAOg",
        "Bg8MsAYF8AEMDwVAAgEABg4IcB8C8AAEDwxACw8GIAENDw4PBSAHDwnwAQsPBsACDg8E8AYODwNA/wAI8AEODwNQHwKACQ8H8AILDwNAAR+bDQ8G",
        "wAFQCw8H8AMBwB8DAAMMHwgBDA8KAQAHHwRQBQ8N0AcPCAABDQ8EAAkPDA4PARAEUAwPBvACDP8FC/ADBl8JBQ4fCANvCfAEBGcABg8NAAIIVwTg",
        "CAzLCAEfARAMDwQQCA8JsAEODwkBEAECATAGDwxAAQIgBQ0PDMAREAwPBRARBA4KEAIBcB8DwBEABA8MEBEACw8GIAkPCwcPCSAHDwnABw4dHw4d",
        "DgwABwJQDA8MQAkBsBIQDg8DAAECAQACQAEfAkASwBEQDg8DEBEQHwKACQ8H0AECEAsPAwABAhABDw6QCQ8G8AQLDwfwER8DIAYfDg8KMAYfBEAF",
        "Dw3QBw8IAAsPCSANLwGADA8G8AIMDwtqDQ8MegsJ4AYNCQAECEcFAAUPCwABCEcIBQAIDQewAwUDAAhfDAAFDwwABG8HAAMFAqAK3woBHwEQDA8E",
        "EAgPCbAFDh8OBwAD/wABAgsvDgSwCY8JBB8GoA4PBMAJfwoACw8GEAQPDgIEDwwgBw8JwAePDAUPDQIwCg8OAjALDwiwCY8EYAEfAvAECY8JEB8C",
        "gAkPB9AHfw4gDw6QCQ8G8AQLDwcgAfANHwMwAw0PDFAHDw4CMAUPDdAHDwgADQ8DIAQvIWAMDwYQAeAMDwRgCA8H8AkGDwuQBA8LoAkPB7AHDwkA",
        "AVABAAUPDBABUAEACw8GoAIBQAoPBDAhHwEQDA8EEAgPCdAFDR8MBg7dDwgvDQYBsAQIjQkACB8CkA4PBLAECH0JAAsPBgACDg8GEB8BEAcPCbAH",
        "EXABBA4PDgIQCQ8OAyABCx8MAZAECX0OBCAICgMAAR8CAAMLBeAFCI0IEB8CgAkPB8AXHUwdIA8OkAkPBvAECw8HEAEODAXwCx8DQAINnwwwBQ8N",
        "0AcPCAAFDwowCh8BBx9eTwygBwEQDA8EYAgPB/AJBQ8LAAMINwgGAAQPCwABCEcIBQAJDwawBg8JAARXBgAEDwsAAmcEAAsPBfACCg8EUAEfARAM",
        "DwQQCA8J8AAGDh8HwAIMHw0G0AUPBrAMDwqQDQ8EoAUPBpALDwYACw8KIAwPAxAHDwmgBg8JoAMNDw0SHgQgAQwfCaAFDwbADA8GAAEfAgAFDwzQ",
        "CA8HsB+dDg8HsAYPBrDfBvAECw8HEAkvDQbwCAEfBFACDg8MSgsMAzAFDw3QBw8IEAwPAyACHwMHzwyQBw8NAgAMDwtqDQ8MegsJ4AQPCwAGXwoA",
        "BA8LAAJvCQAJDwawBg8JAAhfDAAEDwsABG8HAAsPBMABMAoPBCARAAEfARAMDwQQCA8J8AEBCh8KAZAEDg8OB/AACh8DoAMfA4ANDwWgCh8DgAsP",
        "BgELDQEgCA8GEAcPCaAIHwSgAg0PDQEDBCABDB8GsAofA6ABHwIAAR8CEA0PBMAHHwSg3wewCA8OAqAfmw0PBvAECw8HIAQKLw0G8AYCHwRgBQ8O",
        "AqAFDw3QBw8IEAUPCzAKDwkBAgFQDA8GAAECkAQODw4CC/8FC+AEDwsAEUABAAQPCxABUAEACQ8GsAYPCQABUAEABA8LEAFQAQALDwSwAr8IAAEf",
        "ARAMDwUQCA8J8AMFDg8MAnAHHwsC8AEBDQ8MsArPBaABDQ8MgAsPBhACMAYPCRAHDwmwCw8NsAIODwpACg8OBMABDQ8MoAYPDBABHwIQBg8L0AsP",
        "DaAfAoAJDwfADA8LoA8OkAkPBvAECw8HQAEGDR8MBPAEAhoEEAIKAiAbBKAFDw3QBw8IIA0PAyAEDw4BcAwPBtADDg8NDA8EYAgPB3ABAuAEDwuQ",
        "BA8LoAkPBrAGDwmQBA8LoAsPBbACCjkNDws5BgABHwEQDQ8FEAgPCfAEAg0PDgNAAQsfB/AEAg4PBWAREALPBrADDg8FQAECAQsPBmAEDwwQBw8J",
        "sAEODwdgAQIgBB8GIAcfBOACDg8FUAECEAoPBxABHwIQAQ4PAsABDg8GYAIBAB8CgAkPB8ACDg8FUAECEA8OkAkPBvAECw8HYAEHDh8JAfAIDA8M",
        "8AEFDw3QBw8IIAcPCTANDwZwDA8G4AINLwRgCA8H8AkF/wwGsAb/DAXwAgoPBFABHwEQBQYDEAgPCfAFAQsPDgMgAQsPDgTwBgefByAKDwmAEcAH",
        "jwQLDwZgAw8NEAcPCcAFnwwwCA8OAgAFHwXwAQefAAEfARABHwIgCQ8I0AafBwAfAoAJDwfQBo8NAAEPDpAJDwbwBAsPB4ABCh8NBPAGBx8D8AEF",
        "Dw3QBw8IIAIPDgEgCA8LcAwPBvAAAg4fBGAIDweQEcAFDKsMDw67DAewBwyrDA8OuwwF8AIKDwRQAR8BYAgPCfAGAQsPDgIQCw8NAvAHAQ4fXg8H",
        "IAQPDvAJDR8+HwQLDwZgAQIgBw8J0A0fXg8MQAwPCgMODwbwAgEOH04fAAcPCiABHwIgBA8N4A0fbgYAHwKACQ8H4A0PDj0eDQAB3wbwBAwPB6AF",
        "Dh8I8AQDHwYQEdAFDw3QBw8IMAsPBiADHwFgDA8G8AEE/wgF8AoEDwvwFwQPC/AKDEsODwxLBwEfAWAIDwnwBwEMDw0CCQ8OAvAJBw8NsA0PBfAI",
        "Bw8MQAEACw8GsAcPCdAFDw5gAUADHw4PCPAEBw8NUAEACw8EIAEfAjAODALQBQ8OAXAfnQ4PCOAGDw1wAg0cGw4PDCssBvAEDA8HsAILHwXwAgIO",
        "DwogC/8BDtAIDwgwBg8MMA0PBWAMDwbwAgcfDGsMHwxbHA0F8AACAXAEDwuQEfALBA8L8ArfCAG/CfAIAQ0PDg8OA/ALDg8FoAkPCvAIAR8DUAv/",
        "AAngDQ8GwAkfCvAGDg8FcAQwAR8CMALwAQ4PBmAB3wjwAA0PBMAJDwjwCwwPCNAKBvACAQwPDAEgC/8C0AiPAyAJDwpgDA8H8AMKDwpgBQ8M8AoC",
        "/wgF8AAEDg18DQ8OjA0OBNABQAoPBDARAr8K8AkDLwXwDAoPC6AFHwHwCAsPClAMD94PCuAIDw3AAQ4PBvAGCg8LwAIfA/AGCQ8McAKwEfAABw8L",
        "wAQPDfALDg8J8BIKDw0CMAIRwBEC0AkeTQ4KMAUPDmANDwfwAwEODwZAAQ0PBPAKAg4N/AQNDgXwAAT/CATwBAsPBGACEVAhAvAKBg8OAvAMBQoG",
        "oAEHA/AJBgwI8BcDCAXQBgXwBwUKBsACGQPwBgQIBPAXAwoG0AwKAfAvAQoD8CQBDAgBUBsG8AQGDw4CMAQOCvA1AQIB8AQBAgHwBA0PBvAfBQHw",
        "//B7AQUCYAHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//DJETAR8P/w//AVBg8KIAMMDQNg",
        "CA4LAfD/8L4KDgZgFQEQCg8M8AUGDQdwE/AWBQ8JIAQOHwVACi8J8A1h8AEBCwRwBAgLDA0ebx4dHAWgCgVwBAgKDA0eXz4dDAOgCwNgAQQICwwN",
        "Hm8eHRwBoAoEYAEFCAsMDQ5/Hh0cAqAKA2ABBAgLDA0ebx4dHAGgCgVwBAgKDA0eXy4dHAOgCgRwBAgKDA0Ofx4dHAKgCwNgAQUICwwNDn8eHRwB",
        "kAELAmABBQgLDA0ebx4dHAOQAQsCYAEFCAsMDR5fLh0MC+AKDwdgDg8CEAkPC/AFBQ8IcAwPAR69HgzwBAQPCDABCx8GIAYfCQ8OsAsEYAEFCQsN",
        "Dr8eDQSQCA8OAkAFDf8ECpAHHwRABg7/BAiQCA8NAUAHDv8EBZAHDw4CMAEIDv8EBpAIDw0BQAcO/wQFkAcPDgNABg7/BAeQBw8OAkAFDv8EBpAI",
        "Dw0BQAYO/wQFkAoPC0ABCA7/BAeQCg8MATABCA7/BAPQCQ8NbB8CEAkPCvAFBQ8NfA4PAP8ADKAEBgQCATAEDwhQCh8EAAIODwgACw8EkAgPDgIw",
        "AQgO/wQJkAEMDw0CIAgfDgkGBRMiATITBAYHCAqQAQwPDgQgCh8NCAYEAyIRMhMEBQYIB5ACDQ8MASALHw0JBgQTEhEyAwQFBgcJB5ABDA8OAhAB",
        "DR8NCAYEAyIRMgMEBQYHCQeQAg0PCzALHw4JBgQDIhEiEwQFBgcJB5ABDA8OAyAKHw0IBgQDIhEyEwQFBggHkAEMDwwBIAkfDAgGBBMiERITFAUG",
        "CAeQAg0PDAEQAQsfDAgGBAMiETIDFAUHCAaQAw4PCSABDB8OCQYEAyIRIhMEBQYHGZADDg8KIAEMHw0IBgQDIhEiEwQFBgcJBtAJrwEQCA8J8AUE",
        "rw4AAgFACA8GQAECoAk/Dg0LCQoPCWAKDw4CCQ8MEAcPCJABDA8NARABDB8MBwUDAgFAIRIDBAUGB6ABDA8NAwAGHwgB8A8BCx8GAQkPDgTwEAIN",
        "DwwCAAoPDgaAFALwBAEMDw4GAwwPDQXwEAIODwsBAAkfBwHwDwEMDw4GAAkPDgXwEAENDwwCAAkPDQRgAhXwBgINDwwCAQsPDQRwDQ4D8AUEHwgQ",
        "Cg8OBwHwDwMODwsRCw8NBfATCA8HYA4PARAIDwkQAQIB8AAEDwhwDA5wCA8G8AILHp8MCgcFAhALDwwODwQQBA8KoAEMDw0DAQsPDQTwEQELHwwf",
        "BvATCT8NAvACAwXQAgwPDg0PDgKQDQ8H8AYKPw0CAAEE4AYB0AMODw0LHwUAAfAAAeABCj8NAoAaAvAGAQsfDQ8NAXAFDw3wBwELHw4PDAGADQ8C",
        "8AYFHwwKDw4DQAIMLQsE8AYDDQ8ODQ8MAfAUCA8HYA4PARAIDwkACT8LBMAEDwhwDA5wCA8G8AcBAwQFCQ8eTwwAAQ0fDCACDgawAQs/DQHwFAgv",
        "B4AFHg8ODAbwBQUNDw0CEAIB4AkPCdABCh8OA6ALDwXwBwUNDw0BEAcPDgkEoAcPC+ACDS8FAAEOCQHAAg0H8AAGDg8NInAODwLwCAgfDgIAAmAE",
        "DwxwBQLgBw4PDQGQDA8C8AcDDS8EUAZfBfAGAgsfDQIQBB28HQTwAQgPB2AODwEQCA8JAAxPDgOwBA8IcAwOcAgPBvALBA8IAAEDBggbEAQfBzAE",
        "4AcODw0CAAgG8AED8AEDDw6QCF8C8AUGDwsgDg8ODAoIBgQCYAEODwXwAAYPC7ALDwXwCAUPCyAJPw4JA2AGHwrwAAEJDwsQCx8NBKACDQ8OAfAA",
        "Bg8LAAkPCAFQDg8C8AkFDwsABA8JAUAEDwtQAQoPCvAABg8KEA0Maw4PDGsMDeABCg8JEAsIARADAgEAAQkPDPAICA8IIAT/AATwAQgPB2AODwEQ",
        "CA8JAAMBAAEDDA8KsAQPCHAMDiACMAgPBjABAvAFBA8IgAEfC/AFBQ8LAAQfCwLQAw8I8AACDw6QFQMCBh8E8AUGDwsQA58NCwgGAwAIDw3wAQUP",
        "C7AKDwXwCAUPCzAODwkMLwwEMAcfCvACBQ8LEAEHDh8GgAMNDw0C8AEGDwsBDR8OBUANDwEQCw4PDgsC8AEFDwsACx8OBTAEDwtABA4fB/AABg8K",
        "EP8EDvAABw8IAAcvCQJAAR/wCAcPCCAEDwuwDQ8D8AEIDw1sHwEQCA8JUAUPDrAEDw16HhACzwrwBQQPCIAGLwTwBAUPCwACCR8OBMAMDw0B4AIP",
        "DuAODwXwBQYPCxABBg4PCwYICgwOXw4fBfABBQ8LsAoPBfAIBQ8LMAwPBAACCA0PByAIHwnwAwUPCzACCx8HYAQODwwB8AIGDwsQBQ0fCQEgDQ8B",
        "AAFPC/ABBQ8LEAUMHwggBA8LIAEJHwwC8AEGDwoQAgFgDA8CYAEC8AAHDwgQBAovB0AMDwIwBA0B8AAHDwggAw8LsA0PA/ABCK8BEAgPCVAEH7AE",
        "rw4ABQINHBsNDw0bLAnQBwxLDA8NOwwHIAoPDQ8M8AQFDwsgAwwfBqAIHwPwAAIPDuANDwXwBQYPCzAEDw4BQAMFCAsOHwzwAgUPCwARgAoPBWAR",
        "4AUPCzAMDwQwFBAJHwfwBAUPC1AJHwVABh8KAfADBg8LMAYfDAEQDQ8BAAEEAQACH/ABBQ8LMAYODwsBAAQPCxAGDg8OB/ADBg8KoAwPAvAJBw8I",
        "MAIJHw0EIAwPAyAEHwrwAAcPCCADDwuwDQ8DwAIHEAgPB2AODwEQCA8JUAYPDbAEDwhwDA4KDwRACA8G8AQM3wcgDQ8EDg8E8AMFDwtACR8GgAQf",
        "B/ABAg8O4A0PBfAFBg8LQAsPCIADHwXwAgUPCwAJH34vTi8F4AUPCzAMDwRQAQsfBvAFBQ8LYAkPDgIgCR8I8AUGDwtAAw0PDQIADQ8BUAsPA/AA",
        "BQ8LQAMMDwwBBA8LAwwfCgLwBAYPCjACAUAMDwJAAQLwAgcPCFACCh8JAQALDwMQBA4PDQLwAAcPCCADDwuwDQ8DwAoPCwEIDwdgDg8BEAgPCVAI",
        "DwuwBA8IcAwOBg8NQAgPBvAEBQ8OASAEDwgwERABHwEHDwrwAwUPC1AIHwRgAQ4PCvACAg8OgAMBMA0PBfAFBg8LQAMPDgFwCw8L8AMFDwsACf8F",
        "BeAFDwswDA8EQAINLwsC8AQFDwtwDA8KAAIMDw4E8AYGDwtQAQsPDAANDwFQCg8F8AAFDwtQAQkPDAQPDh8LA/AGBg8KIAL/AArwAgcPCHAFDg8N",
        "AgwPAgAFDg8MAfABBw8IIAP/AAPACR8NCw8HYA4PARAIDwlQCw8HsAQPCAYBUAwOAAoPBjAIDwbwBQsPBiAFDwlwBA8NAAEfAfACBQ8LYAoPDWAL",
        "Dw0B8AICDw6ADQwCIA0PBfAFBg8LUAwPB2AEHwLwAwUPCwASgAoPBVABAgHgBQ8LMAwPBDAFDg8MBA0PDgTwAwUPC3ADHwcODwsB8AcGDwtwCw8J",
        "DQ8BUAgPB/AABQ8LcAgPDB8LBPAIBg8KIAIMWg4PWgsI8AIHDwgQGgQwAQoPHg8BBx8K8AMHDwggAw8Ouw4PA9AEDS8HYA4PARAIDwlAAh8CsAQP",
        "Cg8IUAwOAAIPDjwODw08DQ4C0AQPCyAGDwlwBg8KEAoPBvACBQ8LYAENDwdACA8OA/ADAg8OcAYfAyANDwXwBQYPC1AGDw1gDQ8I8AQFDwuwCg8F",
        "8AgFDwswDA8EIAgfCRABCR8I8AIFDwuACx8OBvAJBg8LcAENLwFQBg8I8AAFDwsQEUAIHwxgEfABBg8KoAwPAvAJBw8IAAQvDAQwBy8JHwbwBAcP",
        "CCADDwywDQ8D8AAIvwIQCA8JQAgPDMAEDwgMDgEAAQwvDhAK3wLgDg8CEAQIBnAIDwcQBQ8L8AIFDwtwBQ8OASAFHwXwAAIBEAIPDmABDg8JMA0P",
        "BfAFBg8LUAEODwRACA8NAfAEBQ8LsAoPBfAIBQ8LMAwPBCAEDgZABh8KAfAABQ8LAAECAUAFHwJwAQLwAAYPCxARQAQvAVAFDwnwAAUPCxAD/wIE",
        "8AEGDwqgDA8C8AQRIAcPCRACCA0fDAMgBS8MA/AFBw8JIAMPDLANDwPwAQMNHww7HA0CEAgPCTACDg8DwAQPCAUPBAAEDwsJHhAEDwogCA8GQAGg",
        "AQMCEAoPCJABAgAJDwYQAR8BsAMOLQ4PC4ANDwcQAw4PCPABDl9gCQ8OATANDwXwAAQOLQ4PC2AJDwpADA8F8AACDy0ODwuwCg8F8AMBDw4dDg8L",
        "MAwPBLAFDwjAAiAFDwsAA/8EDKADDz4PCxAI/wMLoAEPDh0ODwwQAh9MDQ8OXB8EsAIPDh0ODwogew4PawwEsANfCUAFDB8HEAMfCfACAw4tDg8J",
        "IAMPDrsODwPwAgEMDwwBgAgPCTAMDwnQBA8IAQ8IAAQPBAAMDiAODwEQCA8G8AED/wIIAAsPBCAMDwawA18MgAcPDAABDQ8K8AJdDgFABh8FQA0P",
        "BfAABF8MYAQfAUAF8AECXwwgAQIBUAoPBSARAgGwAV8MMAwPzQ4EwAJfCwADH14fjg8MoAMfLg8MEAMfXB8NbA0LoAFfDRACDw5ABA8LUAwPA7AC",
        "XwsgDf8BBbADDk0KYAUNDwwCBh8I8AIDXwogA/8AA/AECQ8NAnAIDwkgCw8MAdAEDwgADQoABA8EAAwOIAoMAhAJDwfwAQMODSwODw2MDQgADA8D",
        "IAgPC8ABQAGAAR8CCw8MAfAOBB8IUA0PBfAAEUABcA4PBvAIAUABIAf/AQTAAUABMAzv0AIOTQwQAWAKDweAAbABQAEgDg9QDQ8B8AUBQAIQAg8O",
        "QAQPC1AMDwPAATABBAAHBQMBUA0PAlARAwHwAwMJAzABCB8NDw4PDAPwABEwAQMgAw8MsA0PA/AFBw8OBGAIDwkQDA8MAeAEDwgACwwABA8EAAwO",
        "EBEwAwQCMBHwAQcPCrANDwIgAwYC8A4LDw0PDQHwDgEODwtgDQ8F8AkBAkAJDwygAgHwBQv/AQTwCAwPBJABH/AQCA8I8BALDwNADQ8B8A4CDw5A",
        "BA8LUAwPA/AEBC8MBwIwDg8DMAIHCw4PCPACAQwfDAUwBA4PDAIMDw4F8AoDDwywDQ8D0A9tDh9NDgQIDwkQDA8I8AAEDwgACQ4ABA8EAAwOEA3P",
        "CPABAx8CoA4PAfAUCB8OA/AQBAsBYA0PBfAJBR9OHx1+HwPwBQIMDwlACg8FMAECAfAIDA8EkAEf8BAGDwrwEAkPBkANDwHwDgIPDkAEDwtQDA8D",
        "8AQDBwoOLwsEEBYCAAIHDT8NCvADAgcNHw0FIAwPBRAIHwfwCQQPDLANDwPQ/wEECA8JEAQPDgHgBA8IAAkPAAQPBAAMDhAMDwyLDQ8I8AIGArAf",
        "8BUGHwTwGw0PBfAJBf8FA/AGAw8OATAKDwXwDwwPBJABH/AQBg8K8BAHDw5NH30F8AYCH0wNDw5cHwTwCAQJDh8MBRADCi8NCQUB8AgECx8LAwcP",
        "CzAGHwnwCAQPDrwfA9ACAUAfAQgPDQEQAgEIDwkgCw8I4AQPCAAIDwAEDwQADA4QDA8DgAcPCKADDvwDH2wOAvAEAgFQBA8OcAEC8BINDwXwCQMH",
        "FeQVBwLwBwwPBjALDwXwDwwPBJABH/AQBg8LcAHwBwX/AQXwBgP/AgTwCwQKHw0KHw4JBPAOBAsvDQFABg8KAfAHBf8ABfAFHwEADA8JMAgPCSAE",
        "Dw4B0AUPCAAIDwAEDwQADA4QCw8DgAcPB6AD/w4C8AASEA7/BAHwAQcQAwKhDQ8GIRLwAQYE8BgHAUAGDwswDA8G8AkBBzAM7/AEBQYQAw8OTQ4f",
        "XQ4PDPACBUABUA0PAUAIDwXwAggDEBFQBA8LYBHwAgoFgAINLwgB8AgGgAUNDwwCUAPwAwEMAiARMAUPDGAR8AUfAQADHwUgCA8JMAwPB9AFvxAL",
        "DwOABw8HoAECAVAHDwdwAQ8OUAEC8AEMDgMADg9uH34fAfAACA8KAA3/AwfwAAIODwTwFgUPDQEwAQ4PAiALDAbwCQoPCiAMDw6tH/ADAQ4PBQAD",
        "/wIM8AEEDwmgDQ8BQAgPBfABBQ8OAoAEDwvwCgYfAwEMCAEgAQoPDgwPDgbwBwYPCoABCw8NA/AJCg8NkA0PBPANHwEQBw8OARAIDwkwBQ8N0AUb",
        "Cg0PGw8LCgsMAQALzwfwBAcPB3ABDw4wAQjwAggfBAABcB8CcAHwAAUfCAAN/wMH8AALDw4C8BUCDg8MUAkPCPAOBx8GIAwPBJABH/ADCw8OARAC",
        "ASAFMAcPDTABAvAAAQ0PDKANDwFACA8F8AACDg8LAAFwBA8LgAHgAw4PCgAGHw0DAAIMDwoBAAcODwnwBQMODwoABg4NbB8OXB0O4AYfBAARYAcP",
        "CmABAgHAAgEwHwEAAQIMDwgQCA8JQA4PBfABCA8BBA8EQAsPC4oNDwfAAQJABw8HQAIBAAIPDjAJDwnwAAUfB6AODwPwCAIODwsQAgGgDQ8FIBHg",
        "CB8F8BYLDw4CAAECARADDw6gARLgBR8IMAwPBJABH/ACCB8EYAYPCjANDwbwBQoPDgIQAnANDwFACA8F8AAMDw0BAAcPfh+e0AENDw0BEAIKHwgN",
        "DwgwAw0PCvADAQ0PDQEABv8F0AQfCBAG/wQJwAqfDQQfAgAIDwlACA8L8AEIDwEEDwRACw8DgAcPB8AD7wQAAg8OIAUPDgLgBA4PCbAODwPwBwIN",
        "Dw0B4A0PBfADBh8HQAMRoAEDAvAACh8EEAT/BAnQBR8JQAwPBJABH/ABBh8HcA0PBzAGDw7wBAcfBSAO/wIF4AofAxAH/wQOwAEMDw4CQAUOHwZQ",
        "AgwPCwHwAQwPDgIQETAGDwwgAQ4PBTABAsADDg8LIAYODSwNHw0cDR8NHB0OCcAKHRwNHz0ACw8KAAgPCUADHwLwAAgPAQQPBEALDwOABw8HwAMM",
        "Sw0PDUsMBAACDw4QBR8E4AMODwvADg8E8AYCDQ8NAvAADQ8F8AIFHwlQDe8H4AkfBSAEDx4dDh+NHg8JwAYfClAMDw6tH/AABR8JcAYPDgFADQ8G",
        "8AIGHwcwLSwfDSwfDSwNBdAJHwUgEWAEDwuAArABCw8OA2ACDb8I8AALDw4DcAEODwMwBQ8OAvABAg4PDAGABw8MMAoPCfAJHwEwAx8ECQ8JUAwP",
        "CaABAgEQCA8BBA8EAAECAQAMDwOABw8I8AQHDwdwAw8OAAQPDgTgAg4PDAHADg8E8AYLDw0C8AENDwXwAQIfCmAN7wfQBh8HkAEODwOgAcALDwpg",
        "De8B0AIfCnABDg8HUAcPDfABBh8HkAUPDTAJDwjwAgYfBsAEDwzwBgUPDgSAAQsfiQHgCB8EgAkPCVAKDwrwAQgPDAGAAx8DMAENDwXwBwEfAUAL",
        "DwcJnw6gBc8IAAzPCPAECA8HcAQfEAcD8AEIDAHQDg8E8AYBCgLwAg4PBvACBQpwAxGQERLQAQsHsAoPCfAKBnAB0AHwAAYLgAkPDGABHwXwAAMN",
        "B5ACDg8EMAENDwPwAgkH0AUPDfAHBgSgAQwPCvAIAQsEgAQPDgFQAx8E8AEHAYABDQ8HUAUPDgHwBgEfAUADAgAJjQ4GoAUOHWwdDggACw2cHQjw",
        "BAcLBnACFgHwFR8F8BsZBPA6Bg8MAfA9AgkDcAcE8AIBoAcPCFAGDgfwEgULCvAVAR4E8BMBBgVwCAcB8AwBCApwCwkC8AYDHwLw8RHwawJwAfA8",
        "AfBkEfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w6AcC8CISAfC4Ax+QHwPwBgGwUfAD",
        "BgwL0AsMBfACAfAcAQwOHw0GkAESAfACCgkHBQLwBQUMBbABDAsJBwQB8AMFCgjABPAYAQNwCh8HgAcMDh8ODAXwDwEfA/ARAh4E8A4DHAIgA/AS",
        "Cw8K8BYFYAEICw0OXw4NCwgC8AoCH5AfAvAAESAHC1ACBgoMDo8E8AAGDw3QDg8F8AEJBhAIHw4KAUAHDQ4PDgsC8AgDXwZgBE8OB+AETw4LBgHQ",
        "AgcOHwuwBl8MCQTABAkOLwKgCQ8EgAQICgsNHo8eDQeQBw8MBgFABA0fCWAEfwSQAwcC8AIfAvASHwPwDgMfARAFDwiAAwwODw4I8AIKDwlQAQgM",
        "DU4NDAkD8AIDDwsCQArfDgLwAAcLA1AB3wLwAAcNBBAODwogAQnfCPAABR/eHwTwAAgPDBALDw4fCEALTw4B8AcDBQIRCA8OYAdvBdAFCAkKDA4/",
        "CQKQBQovDggCsAQGBwgKDD8NBwFQAgYKDi8OCQSwCw8LUAMKDv8DDJALLw4JAzABCh8HUAYPDQEQAgwPCZAJHwwHAlAFBmAODwJAAQsE8AoODwLw",
        "DgIfIAofBXAKTwbwAQkPCFAJvwTwAQgfDgcwDQ8KAwJRAgQHDg8J8AANHwgBMAEfnR8B8AANHwkBAw4PCQACDR8LBgMCASAREhPwAAX/AgTwAAQf",
        "AQACEAYPCkAEAhADDg8G8AMLBwFgDg8CUBQCAQACCw8M8AQDBwsvB1ADCQ4vCgXwBgQHDR8NAxAECAw/DQkE4AMfAiABCB8OCwcFBAMCYRIDBAUH",
        "CAGAAQQOPwsFMAkfBUAGDwowAw8NkAcLPwwGARADDg8KAUAODwEwAw0PDQHwCQ4PAvAOAR8wCw8OAmALDwcABg8L8AEIDwhQDA8IAUABAwsPDPAB",
        "AT8MAxAODwSgBw8N8AAMLw0FMB8BgB8B8AAILw0TDg8NDg8MAjAKDAbwBwQPDdAODwTwAQ0PBTAFDwoACgVgCA8KUAIBkAcfDgZQDA8FsAMfAfAG",
        "AgkfCRADCA0vDAYB8AYTAhAEDB8DAQ4fDgoGBAMC8AELDwgQAQsfCAHwEA4PBQovDQYgCw8NQAYPCTABH7AMDwsvDgoEAQkfDQIwDg8BIAMOHwsC",
        "8AkODwLwDgEfMAENDwpgCw8FAAEPDvABCA8HUA0PA3ACHwHwAQ0PCg4fBgAODwOgAx8B4AUfDR8LAhAfAYAfAfAABA8eHwUDDh8JUAsPBvAHBA8N",
        "0A4PBPABCg8IMAUPCgcfCQFABQ8MQAENCpABBw4fDAIwCg8GwA4PBPABEwIwBQ4PBwAIHw0HAgATAvAFDQ8IMAoPDQEGCAQgCg8K8AEFDwwAAQwv",
        "A/ARDg8QCD8NBQABDQ8GMAYPCUAODwKgDA8RBz8NBQMNDw0CIA4PARADDg8NBfALDg8C8A4BH0AEHwNQCw8GEA0PAfAACA8HUA0PA4ANDwPwAQ0P",
        "BQEKDwkADg8DsB8D4AQPDgAHHwUQHwGAHwHwAAMPDAEJDwYABQ8MYAoPBvAHBA8N0A4PBPABBw8KMAUPCgEIHw0CMAQPDUAKHwSgAQcODw4GIAkP",
        "B8ALDwfwAQwPCkAGDw4RCAMwDA8K8AUNDwcwAQ0PBVAJDwnwAQEfAQkPCw0PA2AFCw5PDgwKBNAODxAIDwYFDA8IEAcPDTAGDwlADQ8DoAwPAQAD",
        "DwsFCg8IAAEKDw0BEA4PAQABDg8MAcACEbAODwKQAQKgAQcEASABH1AKDwtQCg8GEAwPApALCAYDEAgPB1ANDwOADA8G8AENDwUQBQcADg8DsA4P",
        "BeAEDw4QAgwEEB8BgB8B8AADDwwQBQQABQ8LAAkCMAoPBTAX8AEEDw3QDg8E8AEEDwwwBQ8KEAMNDw4EIAQPDTAHHwjQAQkfCwEACA8IwAkPCfAB",
        "Cg8JUAwPBmALDwnwBQwPBkAHDwpQCA8J8AILDwgPDAEMDwNQBL8EwA4PEAgPBhAEBRABDg8DIAYPCUAJBLAMDwEAAw8LEAIEIAkPCxAODwEACw8L",
        "AdAM/wwOoAMvDgsHBR9QAh8CQAoPBxALDwOAAk8cDwhQDQ8DgAoPCPABDQ8FQA4PA7ANDwfgBA8OMAEQ3wHwAAMPDEAFDwsHDw0BIAoPBSACDg8D",
        "8AAEDw3QDg8E8AECDw4wBQ8KIAELHwQQAw8MIAIODwrwAQMNDw0CCA8IwAcPC/ABCg8JUAgPCWAKDwnwBQsPBkAEDwxQCA8J8AIHHw4CAAwPA1AH",
        "DwwCMAECBAwPCsAODxAIDwZgCQ8IIAYPCfADDA8BAAMPC3AJDwgADQ8BBw8L8AAMD84frg8OoAQNDm8KBgMwCw8HQAkPBxAHApACCQoMDk8OCgYB",
        "EA0PA4AIBwHwAQ0PBUAODwOwHAPgBA8OYB+cHwHwAAMPDEAFDwsCDQ8KIAoPBSAKDwvwAQQPDdAODwTwAQEfASAFDwpACA8OAwAEDwsgCg8MwBIw",
        "AQoPDgsPB8AGDwzwAQkPCVAEDwxgCg8I8AULDwZAAg8OUAgPCfACBR8HEAwPA1AHDwlwBA8NwA4PEAgPBmAEDwwgBg8JMAMFwAwPAQADDwuACw8D",
        "DQ8CDg0B8AAB0A4PAqAC4AIFCAtPDgoBAAUPDEAJDwjwAwIFC08GEA0PA/ANDQ8FQA4PA7AC8AEEDw4QAjAfAYAfAfAAAw8MQAUPCwACDQ8GEAoP",
        "BRAFDw4CsAQKAhAEDw3QDg8EEAEHBcAODwIgBQ8KUAgPDgIEDwsQBB8CwAsPCQIwCC8GYAMKASAEDw3wAQkPCFADDw5gCg8I8AULDwZAAh8BQAgP",
        "CfACAg8OIAwPA1AHDwlwAR/ADg8QCA8GIAkHEAEfARAGDwkgAh4CsAwPAQADDwuAAg4LDA8JDwPwEA4PAvAOAR8ECAwfAwABHwIwCA8I8AUIDwgC",
        "BQkFEA0PCwTwDA0PBUAODwPwDgQPDgADDwsEEB8BgB8B8AADDwxABQ8LEAMPDgEACg8FAAIODwWwAQ0PDggBBA8N0A4PBAAHDg8NwA0PAyAFDwpg",
        "CA8MBg8KEAsPCMACCi8IASAGHwRgCw8LIAMf8AEJDwhQAh9gCg8I8AALBwIQCw8G0AgPCRADBwsBwB8gDA89DgwABw8JgB8CsA4PEAgPBhABDg8L",
        "AgAMDwMQBg8JEAINDw0CsAwPAQADDwuQBj8J8BEODwLwDgEfIAEFARAMDwYwCA8J8AUIDwdQDS8NBvAKDQ8FQA4PA/AOBA8OAAgvCwMfAYAfAfAA",
        "Aw8MQAUPCyAHDwkACg8FAAsPCMABCA4fDQkf3h8IDS8NA7AMDw4tDg8KAAoGQAoPDg8IAAMPDgHgAgkfDQMgDQ8DUAQfBCACHwHwAAkPCFACHwFQ",
        "Cg8I4AYvCwULDwzbDQ8KBgwvB8AODwEQDF8MAAcPCYAODwKwDg8QCA8GEAIJHw4FCg8FEAYPCQACDQ8NAsAMDwEAAw8ODQ4PBQIBQAwfDgEwARLw",
        "Cg4PAvAOAR9wCA8IMAcPCfAFCA8HUA0PCQ0fDQXwCA0PBUAODwPwDgQPDhABBw4/nR8B8AADDwxABQ8LMAsPAgoPBQgPC/AAAQcO/wcLBNALbwoG",
        "HwsBIAENHwUACQ8H8AICCh8GAAEPDmANDwowAR8B8AAJDwhQARUBUAoPCOACBgoO/wgNCQYCwA0PAhAMDwMgEQAHDwmADQoBsA4PEAhPEgofDQ8H",
        "EAYPCQMODwwB0AwPAgADTwUO/wEJ0AGgDg8CUBEC8AUBH3AFDwswBw8K8AUIDwdQDQ8DAAUNHwsD8AYNDwVADg8D8A4EDw4wAQgO3wLwAAMPDBAB",
        "EAUPCzACDxkPCg8NAfADBx8OBLAFDh8LBPAACw8FIAUPCgAGDg8OAyACDg8DAB4B8AQFDg8KBg8LUAcPDgFAHwLwAAkPCPAACg8J8AMDCA4PDASw",
        "BQ0PDQcC8AENDwMQDA8DUAcPCYAC0A4PEAgPDg0eAhAFDh8JEAYPDQ4PCgHgDQ8DAAMPCxARLUwfDTwdDgnQC/8HAvAEAR9wAw8NMAYPCvAAATAI",
        "DwgAAQIBEA0PAyAGDh8JAfAEDQ8FQA4PA/AOBA8OUAILHwhwEfABAw8MAAFPDEAIDwofDgLwBQMNHwaQCB8OBfACCg8FIAUPChABCh8FIB8ABQ8J",
        "8AASMAELLwdAAx8FUA4PA7AKDAcCCv8ECfAGBg0PCYABCw8NBfAEHQMQDA8DUAcPCfAIHwEACA8GYAILDwkQBi8H8AEODwMAAw8LsA4PAfAFAf8I",
        "AtACHj0fDQ4fBzAfASAGDwvgBq8HEA0PAzABCh8OBfADDQ8FQA4PA5ABAvACBA8OcAYODwwC8AkDDwwAAR4dDgxAAR4fBPAHAQkfCGABCx8KAfAD",
        "Cg8FIAUPCjAGHwYAAx8GCg8E8AAKDwoCMAkfAjABDQ8KYA4PBKADDi8ODwzrLAngAgwLSgsfDHoOH1oLDAHwAgwPA1AHDwnwBwEeAgAIDwZwBA8K",
        "EAYPDgPwAhIBAAMPC7AODwLwBgQNDwlwDg8CYAEC4Am/BzAODwMgBQ8L4AwPDi0ODw4NDg8HEA0PA1AFDg8G8AMNDwVADs8O8AIEDw6AAgwPDQLw",
        "BBEQAw8N0AgfB/AKBx8KQAEMDw4G8AUKDwYgBQ8KQAUfBQg/DvAAAQsvCQEQCA8LQAwPDAFgDQ8EwAMGCx8MBIABFzABBxkEsAL/DgGgAVAMDwMw",
        "AQAHDwnwDAgPBnAEDwsQBg8J8AcDDwtQAkAfAwAGC/AEBA8OAWAODwLwCAMfARABHxAhMAwPBSAFDwvgBg8NIAgPByABEA4PBGACBxABoBEwDQ8F",
        "QN8OwBEgBA8OoAkPDgNwAZAITw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzwAgIIDg8OBgIfAxACAAELDgJwDQ8E8AAC",
        "CR8JcAEPDjAFPwGwAgFgBg8HUAwPAWABA7APXh9ODwEHDwlwEfACCA8GQBEABA8LEAYPCQAE8AUDDwtQCw0CIBEQDA8H8AQMDwhgDg8C8AkMDwUQ",
        "AR+ACw8GIAQPDPAADg8CEAgPByAMBgAfBZAHDKAFbwZAAaAEDw3ABm8Qni9uDwuQCE8OcAbfDPAGBh8IEAsPDQLwBwkPBiAFDwoABAMwBR8KAAIN",
        "DwrwAwEJHw4PCRAHDwQQAYAMDwXwAgMNDwhgAQ8NMAMCAQoPBfAFBg8HUAwPAfAF7wEIrwXQAgEQCA8GAAEgBQ4FAw8LEAYPCQYPCPAAAgEQAw8L",
        "ABEQAQ8OASAYAQADDw4B8AMFDw4BUA4PAvAJBw8JEAEfgAoPByAEDwzwAAoPBhAIDwgQCB8HEwGABx8IkAVvB/ABBA8NwAZvAQAO/wQLkBEgAQJw",
        "EUAKDwUwAQLwBwYfBwkPDQLwCAkPDi0ODwoCDg8IASANDwMQAQwPC/ACAwEEDR8FAAEMDw4CoAwPBcARMAINDwVQAQ8NYAYPCOABCzoMDwxaDg9K",
        "CwLgAgFAHwEgAQIACR5tHwTQjwQQCQ8GAw8LEAYPCQMfA+CPCBAGDwowDQ8BEAgPCfAEDQ8GUB8D8AkDDw0QAh+ACQ8IIAQPDfAABg8KEAkPCBAB",
        "Cx8GkAYfDQOQEUAR8AEEDw3AETABAhACYA4PAgAHDw4CMAEC8AcCMAILBAAKDwUBCQvwAAUNBHAJLw4DgAcMAcAJbwoCCx8NAwAHDwswAQwPC/AB",
        "Cw4CAQkfBgABDA8MoAwPBcAK/wsK4AL/BgLwBh8B8AANDwTQDg9MDg8EEA4PAgMPCxAGDwkACA8L4A4PDDsNDwgQDA8EIAMPCyABDg8C8AMHDw1A",
        "AR8E8AoODwIAAx8CMAEgCA8JIAMPDfAAAg8OEAoPCTAKHwRwBB8MAfAVBA8N8A8ODwIQCg8M8AwBDwkgBg8KAAoPBQAODwPQAg4fCQFQAQwfBoAH",
        "HwjACQ8HIAUPChADDA8OCA8OAkABDQ8K4AMPDSAFDg8JAAIODweQDA8GwAMfCTgLDw1ICQ8OeAkI8AABMAYPB1AMDwEwAfAHHwHwAA0PBNANDwEw",
        "Cg8EAAQPDAADDwsQBg8JAAEODwTQDQ8BMAcPBwAFDwwwCQ8GMAcPCvADAQ4PBTABFQLwCgoPBwABFQEwLw4vPg8O8AENDwQABggGQAoPDgFQAg4P",
        "DAHwFgQPDfAPDg8CIAwPCPALBw8NIAsPBgAKDwUACA8J4AQNHw0CUAIODwlwBx8K0AkPByAFDwowCC8FYAMODwjQCw8GEAUMBg0PCwEFDw4CgAwP",
        "BtAMDwQwAg8NQAEPDfAJETAGDwdQDA8BMBHwBh8B8AANDwTQDQ8BMAoPAwAKDwcAAw8LEAYPCRAHDwvQDQ8BMAcPBwALDwQgAR4BMAEfAvADCA8M",
        "8BIGDwuAzwHwAAkPCIABDQ8LUAwPDQHwFwQPDfAPDg8CIAMfA/AFAjANDwUQAR8BAAoPBQABHwHwAAgfDgRQBQZwCR8J4AkPByAFDwpABA4PB3AG",
        "DAPAAw8NIAwPAwIODwkACh+OHwbQCA8MSA4PWA8OaAnQBAkGCf8GGAoDwAIBMB8BIBGgDQ8E0A0PATAKDwMCHwEAAw8LEAYPCRABDg8DwA0PATAH",
        "DwcQAzAIDwdQCg8JsBFAAh8E8AER0AIPDoADARAHDwtAAvABBQ8MkAMfBjAHHwPwBgUH8AAEDw3wBQkGcA4PAjAHDwzwBAUOBRAGDw0gBg8LEAoP",
        "BRAKDwbwAQQOHwXQCh8H8AAJDwcgBQ8KUAMODwbwBgIjEAYPCxADCQEAAs8H0AT/CA3QBg8KB0oMDwxaDg9KCwYMDwTADL8IoA0PBNANDwEwCg8D",
        "CA8KEAMPCxAGDwkgCQ8JwA0PATAHDwdgAQUBUAQPCbAHLz4v7i8IoBEQDQ8EUAECMAcPC/AEEQABHwFAESAGDw4BEAIfBvAGBB8F4AQPDfAEBx8E",
        "AAwOPR8tDg8FCw8I8AICDg8LAAENDwYgDQ8FEAoPBRAFDwvwAgIMHwSgAQsfBfABCQ8HIAUPCmAEHwPwBQsPDgsHAwIJAmAKDwmAEeABUAgPBjAB",
        "Dw1AAg8N0AUPClAHDwhQDQ8CUAwPBMAMDj0fPQ4IoA0PBNANDwEwCg8DCQ8DEAMPCxAGDwkgAw8OwA0PATAHDwcABw8ODAsJBwUCYALAB/8MCKAH",
        "zwswBw8L8AQHvwgwCw8JEAsPCvAGBA4PDQIQAgGgBA8N8AMHHwsBAAy/BQMfA/AAAQwPDQEACA8MIAUPDSAKDwUQAR8B8AIBDQ8OAoABDA8OBPAC",
        "CQ8HIAUPCgACAUAHDw1gAQKgAQsOPw0JA2AEDw4B8AcCAWAHDwcwAQ8NQAIPDdAFDwpQAgQDUBQBUAwPBPADHwFQAwFwDQ8E0A0PATAKDwQAAiAE",
        "DwsQBg8JMAcBwA0PATAHDwgADA5vDgsIBPABEgFQDA8J4AESoAcPLh9eDwswBw8L8AQHDy4fTg8IMAMfAwUPDgHwBQYfDQIQAe8N8AIJHwsBEAFA",
        "Dg8CIAEQCA8M8AALDw4DAAMfBCALDwcgCg8FIAwPBfADAQ0PDXACDQ8NAvADCQ8HIAUPCgAL/wEO0AIFCQ0vDAZQDQ8G8AcK/wkN0Ab/DATwAx8B",
        "UA6vBNANDwEwCg8EQAQPDBAGDwrwAw4PTQ4PCDABAgQHCQw/DgoFAfAGBR8B8BEfAlABMAcPC/AIAw8OUAFACQ8LDQ8F8AUJHw0CIAHvDvAAAQsf",
        "CgGADg8CUAEODwbQCh8EEAMMCjABCAEgCg8GIAUD8AUDHwhQBA4PCwHwBApvCwALDw7NLvACAwgNHw0HASAIDwvwBwgLagwPDUoPDmoL0AYcmwwf",
        "DJscBfADHwFQDg+ODwXQDn8EQAQPDBAGDwrwA48JoAMIDC8M8AYBDg8I8BEMDwagBw8L8AkODwOgAi8L8AUBDA8LAUACEbAB8AABDA8IoA4PA2AI",
        "BuAEDQRAAZALDwfwCwgPCVALDwnwBgsOPR4MAAHwAQHwBQQMHwkgBR8B8A8GDwkwAQ8O8BMKDwvwEAEfAVAB8AoOHTwdBUAFDw0QBw8L8AMCAVAR",
        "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",
        "DAIQAQ4PAkAJHwXQDx6NT50eD9AODwMQCB8DQASfDdAJ/wwK8AAKDwlQDg8HGgEwCw8J8AYKLwcQCA8LIA0PBwUDEA0PBvABCw8HYAgPCGACHwHw",
        "Aw4PBaAJDwnwAwkfDQcBcAEfAYAECw8NAZARQAsPAwAMfwsAAg8NAAsPBeC/B1ACHwHwBQr/BgngGgUCAXAEDwyAEdADCQABDw4gC68OMAwPBfAH",
        "AQoPDQIACA8JYAsH4P8O0A4PAyAKDwxABQ8NATABBw8N0AIBcAYPDgHQAQLwAAoPCVAMDwZgCg8J8AYDHwsgBw8LIAgPBzAMDwbwAQoPCGAIDwhg",
        "Ah8B8AMODwWgCQ8J8AMDCA0fDgcQCw08HzwdEAQLLwwF8AELDwQADA8YCQ8MGAcABQ8KAAUPCuAfIA4PAhAHDwZQAh8B8AUJHGsMDw57HAnQAy8O",
        "CgRgBQ8N8AkMDwkBDw4gCw8BEAYPBiAPDTAMDwXQAZAJDw0DHwKgAbACAaABCw8KoAEC0A4PAyABDg8EMAUPC1AFDw3wCQsPCfAQCg8JUAoPCGAK",
        "DwnwBggfByAHDwsgBg8JMAwPBvABCQ8JYAgPCGACHwHwAw4PBaAJDwnwBgMKHw0FDb8OAQofDggC8AMKDwUADA8QAg8JMAcPBwABDw7gDg8gDg8C",
        "EAcPBlACHwHwAwOgBA8M8AkCBgkNLw0HATACBQTwCQYfBg8OIAsPARAGDwYgDw0wDA8FwAIfnk+uHwHwBwELDwwB8AsODwMwCA8JMAUPC1AFDw3w",
        "CQMfA/APCg8JUAgPCWAKDwnwBQUvDCAHDwsgBA8MMAwPBvABCA+OD44fAfADDg8FoAkPCfAIAwofDAGgBQ4PDggB8AAIPA4PBQAMDxACDwkwCQ8F",
        "EAwPBNAODyAODwIQBw8GUAIfAfACBg8MAoAEDAvwDQIHDB8OCQcJWgkIBwPwBAUvDiALDwEQBg8GIA8NMAwPBcAC/w4B8AIJDgoQAg0MAfAMDg8D",
        "MAMPDjAFDwtQBQ8N8AAEHGsODw2bDA0D8AIKDwlQCA8KYAoPCfAEAw4PCh8BEAcPCyADDw0wDA8G8AEI/wYB8AMODwWgCQ8J8AkBDR8NA4AILw4F",
        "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",
        "fQ4PB/ABHwTwAwgPDPACBA8OYAgPCYANDwXQBA4PDgRgHwJgBB8MAfACAQcOHwZwBA4fCwTwAwHwAwIfIAEC8AMEDw0QAgwPDgRgAg4PDQPQBw8L",
        "cAMfBZAODwLQAQ0PC1AIDweQCg8H4AUfQAUPCiAEHwhQCR8G0AwPB0AfgAQPDfAGHwFQBg8JEAMPDnABH7ADDw5ADg8ABQ8LIAcPB3AJDwagDA8F",
        "IAMPCwALTwsWDwcFDwkGDR4KAbAHDwpgBg8IIB8BYAkPB/ABHwPwAwQf8AIEDw5gCA8JgAoPB+ACDQ8OA1AfAlADDg8NAvAFAgofCFAGHw4G8AUN",
        "/wsB8AICHzAKDw4DQAENDwwB4AcPC1AfAggPDJAODwLgAg4PBkAIDweQCg8H4AEfAzAFDwowBR8DMAUfBuAHDwpAH4AEDw3wBh8BUAYPCRADDw6A",
        "Dg8CsA4PAjAODwABHyAHDwdwCA8IoAkPByADDwsAAQ8OBQoOPwQFDxk/BrADDw1gBg8IIB8BYAkPB/ABHwPwAwIfAvABBA8OYAgPCYAIDwrwAAEM",
        "Dw0BQB8CQAQODw0C8AgIHwYwBR8MAvAGCB/7Ag4PDSsNAaABUAEfATAKDwxACw8NAfAABg8OXB8RDg8DgA4PAvAABg8OAjAIDweQCg8H8AAMDwYw",
        "BQ8KQAkPCyABDg8J8AAEDw1AH4AEDw3wBh8BUAYPCRADDw6AHQKwDA8EMA4PEA0PAxAHDwdwBggCoAcPCSADDwsQDA8CEAUKHwEFDwkDAgEJDwjA",
        "Dg8BIAMBAAYPCCAfAWAJDwfwAR8D8AMBHwTwAQQPDmAIDwmABg8M8AECDQ8KQB8CMAQODw0C8AoHHwIQAw4PCwHwBwMfAoACDAVACQ8I8AAJDQMw",
        "AR8BMAENDwUgBA8OAvABBZ8BAAkPCIAODwLwAQsPCjAIDweQCg8H8AAKDwgwBQ8KQAEODwUQCQ8NAfAAAR9AH4AEDw3wBh9sDQ8JEAMPDgJwBNAJ",
        "DwYwDg8QCw8FEAcPBxAIHAoC4AUPCyADDwsQBw8HIAEPDAAFDwkgBw8IwAsPAyANDgEGDwggHwFgCQ8H8AEfA/AECgTwAgQPDjABEAgPCYAFDAXw",
        "AgMfBTAfAiAFHwwB8AUGAkALDwoQCw8LEALwBw0PBmABCB8MQAYPCuACDh8IIAEfAUAFDw0gDQ8F8AIFDwtQHwEABQ8MgA4PAvABAh8EIAgPDZwO",
        "DwfwAAgPCjAFDwpQBw8LAAIfA/ACDg8CMB8AAQIBQAQPDVABAgHArwkQAy8NCAPwBAgPBzAODxAJDwcQBw8HEA4vDOADDwwgAw8LEAMPCyAEDwgA",
        "BQ8JIAcPCMAJDwUQAw8LAAYPCCAfAWAJDwfwAR8D8BMCMAQPDiAFDwsECA8JgAHwBQgPCzAfAiALDwoB8AULDwwBMAEODwMEDw4CAAgPCvAGCA8K",
        "QAEHDg8OB1AFDwzwAAEHDg8MAQACH2AMDwUABg8M8AMFDwtQHwEAAs8C8AIJCgAHDAcK3wcCFsAGDwwwBQ8KUAEfAQgPCfADDQ8DMB8ACv8CB8Af",
        "AVAGDwkQAx8OLwwG8AIGDwkwDg8QBw8IEAcPBxADAQIODwLQAg8NIAMPCyAODwEQCQ8DAAUPCSAHDwjABw8HEAkPBQAGDwggHwFgCQ8H8AEfA/AS",
        "Ag4JIAQPDiALLw4PCfAPAQdAHwIwBfAHAg4PCkAIDwkKDwYQBB8I8AUEDw1ABw8OCAFgAw8N8AICCw8NAgMfYAYPCQALDwXwAwUPC1AfARAODw18",
        "HwLwAgEAAQ4vCwSQAQYMHw4BsAUPDTAFDwpgCw8GDg8C8AMLDwQwHwAK/wIHwB8BUAYPCRADDw4ABAkOHw0G8AAFDwowDg8QBg8JEAcPB0AKDwTQ",
        "AQ8OIAMPCyAJDwUQDg0QBQ8JIAcPCMAFDwgAAg8NEAYPCCAfAWAJDwfwAR8D8AMRwAkfCwEAAw8OMAMJLw0D8AoBAgFwHwJgARLwAwQfBTACDw4P",
        "DjAFHwTwAQIBAAEfAkAFAYACDw4gAQLgCQ8NBQ8OYAEPDgEPDPAEBQ8LUB8BEAwPBHAODwLwBQEFCQ4fDARQAgkOPwsDsAQfPh8KYAcPDg8L8AQK",
        "Dw49H4AEDw3wBh8BUAYPCRADDw4gAQcOHw0E0AQPDj0fEAUPChAHDwdACA8G4G8LIAYPCAAEDwgQBQ8JIAcPCMAEDwoACA8FEAYPCCAfAWAJDwfw",
        "AR/+Ax8E0AcfDAEDDw5QAQsvCQHwCAX/BgjwBAgPDUAMHwhACA8NAfAA/w4M8AAHLwtwDA8JDwfwBAUPC1AfARALDwZwDg8C8AIGQAEGDR8LAhAB",
        "CS8NCQUB0AN/CmAELwTwBAp/gAQPDfAGH2wNDwkQAw8OQAEHDh8FwAN/EAQPCxAHDwdABw8H4A4PPQ8LIAIPDAADCgMQBQ8JIAcPCMADDwsQBSAG",
        "DwggHwFgCQ8H8AH/BwPgBA4PCwMPDmAIDw0fDgfwBAEQBQ6NH40OCPAFDQ8HMAgfA1ANDwjwAAwbCg0PDpoLWh8LChsK8AEIHwlwCC8D8AQFDwtQ",
        "HwEQCg8HcA4PAvAAAQwPBWAGDQ8OBwYOHwwF8AICHzAFDwoAAwEwAS8BQAETsAkPBzAfgAQPDfAGrwkQAw8OYAIMCtADDwwwDg8QBA8LEAcPB0AG",
        "DwjgDg8BEAMPCzAODwFABQ8JIAcPCMACDwxQBg8IIB99Dg8I8AEfA2AMDwRwDg8D8AACDQ8LDw5gCA8JAgofDAPwAgwLBaAfAoACCA4H8AIGDQcw",
        "Bh8BUAUJAvAEBQ8McAEKDFANDwPwBgwPBnAGHw7wBQWfARAJDwhwDg8C4AMNHwZwAQg/DAXwBAEfASAFDwoADf8BCLAIDwgwH4AEDw3wBh8BUAYP",
        "CRADG/AIAg8NMA4PEAMPDBAIDwdABg8J4A0PARADDwswCw8FQAUPCSAHDwigBg4NH1wNDwgQAb8J8AEfA2AMDwRwDg8D8AECDh8OYAgPCRAEDR8J",
        "AeAELw0HAXAfAmAECy8OAaABFgGABR+QARYB8AACHwFAAQcODwwCQA0PBOABCgMgAR8CAAIBQAQfCkABAgPABQ8OWx8BEAi/AtAHHw4DIAQBQAEN",
        "Hw4D8AUBHwEgBQ8KAA0PTh9+DwiwCA8IMB+ABA8NYAHQHwFQBg8J8A0CDw0wDg8QAw8MEAiPCuANDwIQAw8LBg4dDg8OLQ4IBQ8JIAcPCKAGvwgg",
        "AZAR8AEfA2AMDwRwDg8D8AIFHw5gCA8JIAEJHw0D4AEGDB8OBwFAAR8CQAQMLwoFAbABHwGABA8OkAIfAfABDg8DMAcODw4GYAwPBeALHwoCAAYP",
        "DRD/AwGwBQ8LUB8BEAgPDnwfAsAKHwsBIAQPDQMgAg0PDAoPDgPwBR8CIAUPCnALDwdwAbAIDwkwHxAMbh9eDwnQHwFQBg8J8A0CDw4wDg8QAg8N",
        "EAeMCeAMDwIQAw8LBp8IBQ8JIAcPCKARAA8OUAYPCPARHwNgDA8EcA4PA/ADCB8DUAgPCUAFDh8G8AEECh8OBTACHwQgAwwfDgcB8AAfAYAFDw6Q",
        "Ah/AAwsBEAwPBjAFDQcBcAsPBuACCA4PDgcMDwYQDx08DR8NTB0PAbAFDwtQHwEQBw8JcA4PAsADDQVAAwwfBQABDQ8LAQAIDw4E8AQfAiAFDwpw",
        "CQ8J8AUHDwkwHxAM/wAJ0B9tDg8KIAUMDk8ODQsF0AEPDjAODxACDw3wDAwPAhADDwsRIAwPAhARBQ8JIAcPCNAPDiACEAYPCAAHCvAKFhAfA2AM",
        "DwRwDg8D8AQKDwxQCA8JUAINHwPwAgMLHwsCEAETAQABCR8NBvADHwGAAhaQAh+wAQ4PDQIACQ8N+wAODwbwAQEJLw4BkB8CQAHgBQ8LUB8BEAcP",
        "CXAODwLwBwkfBgsPCzAHDw4D8AMODwIgBQ8KcAgPCvAFBw8JMB8QAwFABA8NUBLAAa8KEAE/Pj8CwAEPDjAODxACDw3wDAwPAhADDwtADA8CMAUP",
        "CSAHDwjQHyAOCwAGDwgFHwhgAQoOHw4NkAQfCgEfA2AMDwRwDg8D8AQBDg8HQAkPCWABDAXwBQQNHwdABA0PDQbwBR8B8AYCH8ADDQ8NAQj/BAjw",
        "AwQfDgSQHwIwCQ0B0AUPC1AfARAHDwlwDg8C8AMJASAHLwwBQAgPDQLwAg4PPh8KcAgPCvAFBw8JMB+ABA8N8AYBgBEQAw8OAlACDA8HwAEfPR8Q",
        "Ag8N8AwMXwtADA8CMAUPCSAHDwjQHxAEDwoABg8IAQofA1AGXwGAAQkfDB9+H44fA/AFBg8OATAJDwrwEQcfCgEQBh8JAfAG/wzQAg0PCxHwAhHw",
        "AwgPDh8GgB8CIAkfBdAFDwtQHwEQBw8JcA4PAvABAQoPCzAGHwVgCg8MAfABDm8KcAcPC/AFB38wAQsGEAQPDRADCQLwDAEQAw8NcAYPCsABfwAJ",
        "BR/NDg8GsAwPPQ8LQAwPAjAFDwkgBw8I0B8QCg8EAAYPCBALDwtQBw8LIAGwBA7/CATwBg0PBzALDwvwEgMNDw0CBw8OBfAHAf8MAdACDQ8I8BcG",
        "HwMHHwdwHwMAAQsfBeAGnwEQB78D8AACDA8OBEAIvwnwAQ4PAyAFDwoQAUAHDwtQEcAGDw48HzAGDw0QBA8NEAoPC/AACAoIBgUDAUAJDQQDDw1w",
        "BA8MwAEPDjAODwf/AwawCw8CEAMPC0AMDwIwBQ8JIAcPCNAfAAIPDRAGDwgQAh8DQAcPCPABAg0PDgJgAQ0PCGABAgHwBgYEQAECERLwDQMEAwEM",
        "Lw0DABYD8AUB8AoC8AACH/wFDQ4D0AgfBhAGHwVQAR8DAQ0PDgTwAAYNfA0CEAgOnQ4E4AcODw0CYAofahsC8AENDwMgBQ8KEA4fLi9OHwfABg8J",
        "MB8wCw8GEAQPDRABDg8G4A5vDQwKCB8TDw1wAg8MwAEPDjAODwELDw4CQAMPDgIwAQIBsAsPAxADDwsAAgEQDA8CAAECAAUPCSAHDwjQHwAIDwUQ",
        "Bg8IIAoPB0AHDwjwAgIMDw0BYAMODwXwDwgOCmAFDw7wDQkPCgABDB8DEA4PBvAMAgMCYAES8AkH/wgD0AUOBzAJCGABGQMACAwC8CsDHwkBcAEO",
        "DwTwCg0PAyAFDwoQDu8HwAYPCTAfIAMPDgEQBA8NIAUPDgHQBg4PCwcJCw0OPwoAAx8KBVABBtABHzAODxALDwwBQAgPC/ADCw8DEAMPCwALjwAF",
        "DwkgBw8I0B8AAQYgBg8IIAYPCkAHDwjwAwENDwtwBQ8OAvAOCA8KYAQPDfANBw8KEAEMByANDwXwDAkPCWAFDw3wCg0PB/AEAgHgAjACFmACFPAN",
        "BBtgBBvwBwYEMAQKCTAHDw0DGPAHDQ8DIAUPChABQAYPDFARwAYPCTAfIAsPCSAEDw0wCw8H4AQPDgIwAQYPDgIAAz8OCQTwBB8wDg8gCg8KUA0P",
        "BfACCw8DEAMPCwAKDh0fLQ8ABQ8JIAcPCNAfUAYPCCADDwxABw8I8AQCDg8HcAoPDPAGAgFQBw8KYAQPDWABArABYAcPCnAMDwRgAfAECA8JYAQP",
        "DPAKBw8LBAoIYAMKCfANAw8OYAYPC/ANBA8OYAQPDvANBQ8NMAEHAgQPDvAHDg8DIAUPCnAGDwzwBQYPCTAfEAQPDgIgBA8NMAMPDgHgCg8KQAwP",
        "BxADDw0GDC8MBPABAR8wDg8gAQ4PBUAFDw0B8AELDwMQAw8LQAwPAjAFDwkgBw8I0B9cDQ8IIAIPDkAHDwjwBQQfA2ABDg8H8AX/DrAPfh9+H34P",
        "sAIBUAgPCWAEDwxgAQLwAQEDAAUPDGAEDw3wBQIBUAMPDmAFDwtgAQKwAgFQBA8NYAMPDWABArABYAQPDGADDw1wAdAODwMgBQ8KcAYPDPAFBg8J",
        "MB8QDA8IMAQPDUALDwjgAh8DIAcPDCADDw0QAggOHwwF4AEfMA4PMAUPDlwfB/ABCw8DEAMPC0AMDwIwBQ8JIAcPCMABnwkgAQ8OQAcPCPAGCA8O",
        "fQ4fBPAE/w6w/w6gA/8NDrADAVAEDwxgAw8NYAEDAaD/DQ6w/w6wLk0OH20OH10eDwHADg8+HwpwBw8M8AUGDwkwHwEEDw4BMAQPDUAFDw4B4AkP",
        "CxACHwMgAw8NQAYOHwsCwAEfMA4PATAKjwbwAQwPAxADDwtADA8CMAUPTg8J0AEQAw8MIBEgAR9NDg8J8AcMrwwC8AQCYAcPCmADDw1wArACAVAH",
        "DwpwDQ8EUAECoAMPHk0ODw5tDh9NHg8OsP8OA6Afbh9+H24PDrAebR99H20OD7AO/w0BwH8LcAcPDfAFB38BAAIEQAQPDVAIA/AAAx8DEBUwBA8N",
        "UAEIDwvQAX8BMAEfAkAB8AIMXwtADQ8DMAZvCfACDQ8EYAKPCvAHAx8EYBHwDQgPCmAEDw7wDQgPCnANDwXwBAFgCA8JYAQPDHABsA4NXA0PDmwN",
        "H2wNDgOgAWACDw5gBQ8LcAHwBAQPDWADDw3wBQIBUAQPDGADDw1gAQLQAgFAAQJwCA8N8AUIDl0OAnAFDw3wCQwPC3AFDw5wBAHQAh9ODAFACQ8J",
        "8AgNXgxADg8EMBFQAfACCA8JcAIBUBHwCAkPDQHwFQkPC2AFH/ANCQ8LcB8G8AwIDwlgBQ8N8A0EDwxgAw8N8A0DDw5gBg8L8A0FDw5gBA8O8A0E",
        "DwxgBA8N8BgCFPAXBg8O8AkGDQhwAxfwCQHABAwH8BUWAvAPBQ8L8BoDDgoC8BUFCAZgAxjwDQQGBXAVA/AMCA0JYAUNDPANBQ8NYAQPDvANAxtg",
        "BQsJ8A0FHGAEHPANBQ4MYAQODfDeAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//Ax",
        "EwHwDgESYAIEA4ACBAPw//A+BQfwGQUNHgsD8BUEBwTwGgIfA0AGCgaABgoG8AECHwJAHwNACB0ODQkB8AIFDw4QAgQgBQ8MgAcPC/AWAhnwDwED",
        "8BIFCeABBcAJCwfwFgEKBgLwBgMHCwHwCggLDA0ODw4NCAHwCQoLBMAGCwjwFQQaAfAAAw4PDQXAAwsOTw4NCgLQCT8KMAMO7Q4PA8AIDwkgAg4f",
        "DQdQDA4fDg0I8AUfAkAIDwmACQ8I8AEBHwFADg8CQA1PCPACBA8MAAQODCAEH4wNDwnwFAMKLwLwCgIgCg8FUAILDgXwBgMODwwBsAINDwOwCw8I",
        "8AAHDQ4vDgsDwAYvDQgC8AACCA0vBvAKDn8J8AkNDwbACA8K8BUEHwHwAAMKLwiwC58N0AIBAAUPDDAC/wIDwAcPCCAFDh0fATACLw4vA/AEDg8B",
        "QAfPB/ACH1AODwEwAQUDAgEHDwvwAgMPDAACHwQQA88JwAsJBQLwAAEHDS8NBwHACwgDgAgPAgABDB8HMAEMHw4BsAMBcAcfDQKQAw4fCLAKDwfw",
        "AAxvDMAHCw4/CQGwAQlPDAjwCQEJBwQCAQABCQ8OAfAIDP8BCvAVBB/wAwMMHwsBIBoEMA0PBgEgAQIHHwTwAAMPDDABDw7gAdAHDwhgDQ8CMAED",
        "ASANDwXwBA4PAUAHDw6MDg8H8AIfUA4PAYAEDwvwAgMPDBALDwoQAw8MgAcPCbABPw4KBgKAAgcMPwsF4AEvDQcCUAsPCyAIHwggCA8ODQ8EsAkP",
        "DAgFAjAHCw4PDQFwAw4PDgXACg8H8AAFAwEgBQ8O8AADCA0fDgiAAQcOHw0IA/AUAR8E8AgMDw7MDg8J8BUDH/AFCB8NAQAHLw0GEA4PAmAMDwfw",
        "AAMPDDABDw5gDA8D8AQHDwhgDA8CkAwPBdAEQA4PAUAGDwmACQ8H8AIfUA4PAYAEDwvwAgMPCxAFDw4QAw8MgAcPCbACCQsNTw0JBCAFCg0/DAcC",
        "8AECCw4/DAYwAg4PBCAGHwYAAh8EBg8IsAhPDQoHAx8DDg8LYAEODwwC0AoPBwADgAgCgAMPDvADBg4fCwFQAgwfDATwGAwPB/AICw8GwAgPCeAB",
        "AvAEAx/wBgUfDAACBgsvDQYODwJgCg8J8AADDwwwAQ8OYAsPAvAEBw8IYAwPAiARQAwPBcAEDwgwDg8BQAYPCYAJDwfABQQgH1AODwGABA8L0Acg",
        "Aw8LIA4PBAADDwyABw8J8AABBAgLDi8BEAgvCwcC8AcDBwwvDggCEAgPCzAFHwUIDwoAAw8KsAcPCQYJDl8AAw4PCVAMDwwB4AoPBwUOCmAKDwyA",
        "Aw8O8AQBBx8NATACDQ8OBvAaCQ8J8AgLDwbACA8J4AUPDgwKCAcFAwGwAx/wBwQfCiACBw4/AmAIDwrwAAMPDDABDw5gCw8C8AQHDw1rDg8CEAIf",
        "AjAMDwXABh8FIA4PAUAGDwmACQ8HsAIODSAfUA7PC8AHDwYQAw8LIAoPBwADDwyABw8J8AUECQ0CEAEIBAHwDQIHDS8BAAEfAjAIDx4PAgABDwyw",
        "Bw8HEAwPFgkPDhAFHwMwCQ8NAvAACg8HCB8IUAQfCXADDw7wBgQODwwgAw4PDALwGwYPDPAICw8GwAgPCeAGnw0LCggGBQMBIAMf8AgFHwYwAQcO",
        "HwkBUAcOCPAAAw8MMAEPDhAODwEQCw8CBh8NA+AHrwIQAR8BMAwPBdAIDw4BEA4PAUAGDwmACQ8HsAENDwcQH1AODwuKDA8LwAcPDgEAAw8LIAYP",
        "CgADDwyABw8J8BUFDAHwBwQLDwEQCg8HQAsfCyAPCLAHDwcQDA8DEA8OIAkPCyADHwLwAQoPBwAIHwRQBR8DYAMPDvAHAw4PCAABDQ8KAfAcBA8O",
        "8AgLDwbACA8J4AIDBAUGCArPDRsfBQMB8AYIDw4BQAEOHw0DQAIBwAMgAw8MMAEPDhAODyALDwIGCw0PCeAHDwhgDA8CIB9ADA8F4AoPChAODwEA",
        "AQ0EAAYPDowODwfABA8OAQAfUA4PAYAEDwvQCw8IAAMPCyADDwwAA88J8BMCCx8K8AkDIAYPCkABDg8HIATABw8HEAwPAxAPDiABDg8DEAsPCPAC",
        "Cg8HEAkPDQFQCQ8MQAEAAw8O8AgGHwIIDwvwEAMEswUfAfAHC/8BCfAFAh8BAgMFBwkKDA6vDgzwBA0PCFAODw0fB/ADDg8MCQgPDDABDw4QDQ8g",
        "Cw8CEAQPCeAHDwhgDA8CIB9ADA8F4AEODwMADg8BAAgPDAAGzwfQCA8GAB8gCBAODwGABA8L0AIODwEDDwswHwAELBsfOxwJwAMEAfABAQgvCgLw",
        "DQIPDVAODw3wAQcPBxAMDwMQDw4wCQ8JAAQPDQHwAgoPBxABDQ8IMAgRDg8GIAYMAQMPDvAJDA8MDw4B8BAD/wAC8AAHBgEwCw8OzA4PCfAFAh8B",
        "gAIEBQkfDA4vDPAEBQ8OAUAODwIIHwrwAQEOTw4KBQEAAQ8OEA0PIAsPAhAEDwngBw8IYAwPAiAfQAwPBfAABQ8LAA0PAQIfAgAGDwmACQ8H0AEO",
        "DAAODxAGDwkADg+bDA8L4AgPBwIPCxAIAQ0PAlAe8AQJHwwKBwQCkAIJDh8MBPABAQ0JBgOQH0ACLwbwAAcPBxAMDwMQDw4wAg8OAAoPBvADCg8H",
        "IAMfAhAFDwwABw8NEAEODwcDDw7AAw8efQ4vDo0eDwOwEWAMDw69DgTgBR8OCQMQCw8GwAgPCfAFAh8BsAMfEAECFfAFDQ8GQA4PAgAFDg8MAfAB",
        "AQMFCU8HAQ8OEA0PIAsPAhAEDwngB68CIB9ADA8F8AELDwMNDwELDwcQBg8JgAkPB+AIDwMODwABDg8EAA7PC+ABDg0CDwsABA8MCw8DUB7wBA1v",
        "DgwHUAcvDAXwAwVPDAoHBAEwDQ8CMAUPCw8M8AAHDwcQDA8DEA8OQA0PAx8B8AMKDwcwCg8JAAENDwgQDQ8GAAkPDQEDDw7AA/8MA7AHDwoDQAYP",
        "DfANAgcNLwsECw8GwAgPCfAFAh8BsAMf8AsIDwpADg8CEAQODw0B8AMDDwwECAwJAQ8OEA0PIAsPAhAEDwngBw8Naw4PAiAfQAwPBfABAw8JDQ8G",
        "DwwgBg8JgAkPB+ABDwcODwAKDwgQDg8BgAQPC/AACA8FDwsADQ8FCQ8EABwrH0sMBMABCg8MBQgKDR8NAAULAxACDgoEYAIKBKAFDg8NCw4/CzAM",
        "DwMwCA8GDA8E4AcPBxAMDwMQDw5ACQ8MDwrwBAoPBzADDw4ACQ8MIAcPDAQfBAADDw7AAQIBkAsPB6ABAgGgAQ4vDAUgAQ4PBfAPAwgOPwbACA8J",
        "8AUCHwGwAx/wCwMPDkAODwIgBgwF8AQDDwwwAQ8OEA0PIAsPAhAEDwngBw8IYAwPAiAfQAwPBfACCg4NDx4CIAYPCYAJDwfwAAoMDQ8HDwwgDg8B",
        "gAQPC/AAAg8JDwoIDwoACA8GAA6/BOAMDwYgAQUHAQ0fCwIAAWACCR8MsAIODwUAAQQHCgkREAsPBAABAgALDwMFDwrgCA8HEAwPAxAfAAEgBi8F",
        "UBGwCg8HQAwPCR8DIAEfDg8IEAMPDvAKCQ8K8AoBBw0vDAUAAQoPC/ARAQYNHw7NDg8K8AUCHwGwAx/wDA4PAzAODwLwCgMPDDABDw4QDQ8gCw8C",
        "EAQPCeAHDwhgDA8CIB9ADA8F8AIDPwUwBs8H8AAFDw4fDQEgDg8BgAQPC/ABCw0PDQ8NAQAHDwcAATAeMAkPBOACDg8DUAIJLwhgBw4fDggBsAQP",
        "DgNAB38NAA0PAQAeAdAJDwgQDA8DAAEfAi8OP14fB7AKDwdABi8GQAsfDCADDw7wCggNCvANBAovDj/eDwbwBAUNPw6vC/AFAv8C8AIBgAsPBjAO",
        "DwJgEQLwAAMPDDABDw4QDg8rDg8rDA8K4AcPDWsODwIQAR8BMAwPBvADDB8IQAYPDowODwfwAQ4fDgIwDs8M8AEGLw4DEAYPCFAeMAkPBPAABQ8N",
        "AWACCh8MAiACDB8OBwHgBg8NATAGDQwLDg8NLAEfEAkPBdADBQMQDA8DAAEUAv8AB7AKDwdAAR8KUAgfAiADDw7ABwkI9wgYBvABAggO/wQG8AYH",
        "Dh8HkBHwBQIf3h/wAv8NDvAAAw8MMAEPDhAOrwrgCK8DEAIeAjANDwbQESAGHwEQAQIBBg8JgAkPB/ABCh8DQAzb8AEBLwQgBQ8JUB4wCQ8EEeAJ",
        "DwqABA0PDgQABA4fBwHwAgkPC3ALDwQgAg8OEAQPCvADDA8DQAIwDg8BIAEPDgECAbAKDwdACB8EQAQvASADDw7ACv8MCfAEBg0fCwLAAgHwBwEK",
        "HwsC8A8CHwGwAx/wAg+eH+4PDvAAAw8MMAEPDhACASALDwIgEeARgBGQCwwG0Aq/BAYPCYAJDwfwAQYf8BMCIAsPCxARBP8CC+ABDQ8GgAEKHwof",
        "DALwBQwPCGALDwQgAw8NIA4PAbASASAMDwMgAQJADQ8CIAEPDuAKDwcwBS8HMAIOLwQgAw8OwAcJGIcJDw6XGAkG8AYHDh8H8BcFDg8OBPAOAh8B",
        "sAMf8AwEDw2QBQMwAbAKDRwNDw4cDgkBDw5gCw8C8CwJHSwfDRwdBAYPCYAJDwfACD0fLQoS4AECAZACnwsEDw5bHzsODxwKoAoJBwUEBg8OApAI",
        "LwnwAhkHBQQFHwRQCw8EIAUPCyALDwawC89ADA8CIAEPDuAKDwcgAx8JDwogAQwPCwoPByADDw7wCgQPDfAVAQkfDQPwCQIBoAILHweQAQLwAQIf",
        "AbADH/AMAh9wAQoPDQHwAAqPCgEPDmAMDwLwAhIB8AkBAvACDg8BQAcPCYAJDwfACI8LCP8CBZACDj0fLQsDDwtQHjAJDwSwAX8LkAUvBfABAX8N",
        "AUALDwQgBQ8KIAgLBLALDj0fTQ9ACw8DIAEPDuAKDwcQAg4PBgMPDRABCw8MAQcPCiADDw7wCgQPDfAKArADDB8HoAKwCy+uL44fDvABAh8BsAMf",
        "8AwBHwJAAQcODw4G8AEBIAMPDCARDw5gBQYB8AII/wwL8AIODwFAB88HwAEwHyABBwxbDg8MawwF4AMPCzADDwxQHjAJDwSwAQoPDgcICQsODwUQ",
        "BwQwAx8JHwTwAQcfFwgJDQ8KQA0PBSAGDwnwCAwPA5ALDwQgAQ8O4AoPBwACDQ8JEB8BAAsPDQIABA8NIAMPDvAAEXAEDw2AEeAvvi+OL7AL/wwO",
        "8AECHwGwAx/wDAEfBTADDg8OCAHwBgMPDDACH+wNsAgNbB8NTA0ffA0K8AIfAUAHLWwtCOABEB8QAYALDwTwBQEGAQMPCwAFAgADDwwAAgEgHjAJ",
        "DwTQDA8EIAYPDgEFDw4EEAEODwgABw8OAvABCg8KIAIfBTACAwEgBw8J8AMBMAwPA5ALDwQgAQ8O4AoPBwAKDwogDQ8DBw8OAxACHyADDw7wAAr/",
        "Bgng/w6wAgGQBg8LIAkPDgVQAQLwAQL/AvACBA0CQAEIAwEgASAXAQQJAvAFAw8MMAP/AQ7wBAgPC2ALDwnwBQYFIAEfAgUBoAPwBAEPCAAfAAoM",
        "IAIBMAsPBEAB4AQPCAMPCwQPBwACDwwAC78E0AMPDDANDwoACR8EAAkPCiAKDwvwAQIODwQgCA8OAgFwBw8IQBGgBQ4DIAwPA5AKDwUgAQ8O4AoP",
        "BwABBzALDwUACAMwHwIQAw8O8AAKHWwNH3wdCeACAZAHDwkQAQofBVABAvAIBg8LMAYfCPAIAh/eH/ABAQ0PDAEwBg8LEAEJDQFACg8G8AECBhAE",
        "Dw0QBBABgAJQArACCEAFDw4DYAENDwYAAwcB4AUfAxABFAIPDgEAAQkHQAIPDPADBA8HAB8ACQ8CAAHvBNAIDwUDDwsADgwAAg8MAAkLKh9KCwTg",
        "Cw8GIAUOBxAIDw4GDw4BIAENDwfwAQYPDSABDQcED44PXg8FoAsPCyAMDwNAESAKDwUgAQ8O4AoPB2AJDwdgDg8EEAMPDvAKBA8N8BYHDwkwBx8G",
        "8A8GDwtAAw4PCfAHAh8BsAMf8AICDQ8KMAwPAyALDwkwAw8M8AEDDg8GAAESAAQPDCAECkABDgwC8AABDQ8KMAcMBg4KAAEKCyAFDgkBDQ8G8AAK",
        "Dw4BMAYPChAFHwMwCA8I8AMIDwMAHwAFDwcAAQsKOQ0PCzkKCwPQCw8BAw8LAAkPEg8NUA8O8AYEDw0wATAJLwdABB8C8AEMDwdAA/8CBaACDg8E",
        "EAwPA0AJvw7gCg8HYAgPCWAMDwYQAw8O8AoEDw3wFgcPCUAFHwjwDgYPC1ADDg8K8AYCHwGwAx/wAwIODwYQBQ8KMAENDwUgCw8E8AIJHwUwCg8H",
        "EAIODwkwCA8M8AIDDQ8JQAsPBgACDQ8JQAkPCvACCw8KMAwPAyAIDw0gAR4C8AMMDhAfAAEPC3ALDwTwBAEPDAADDwsABQ8GAg8NUBfwBw0PBYAM",
        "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",
        "CATwAAYPDjwNB0AEDR8K8AofMAMfBnAODwPwAwkfCWAJDwhQAQsfB/ADDA8DsB8B8AgLDwZgBg0fDALwCQQPCxAGDg8OBAACH2ALDwfwAwoPBaAD",
        "Dw7wCQcPCEANDwKQAw8N8AEDDwwQDA8IEAMPDVAEDwoAAQ4PBqARoAMfAaABAqABBAPSCw8MggMEAaACAaAHDwqwAQKgAx8MBwJQCA8HEAUPCRAD",
        "DwwgCw8E8AEECx8OA3ADDR8NBvADBm8IYAcfDAHwCB9ACg8LcA4PA/AEBx8HUAkPCEABDB8H8AQMDwOwHwHwCAsPBoAIHw4D8AgEDwsgAgwfBQIf",
        "YAgPCfADCg8FIAYKUAMPDlAHA/ABBw8IQA0PApADDw3wAQMPDBADDw4BAAMPDVADDwkABw8M8AkDHwHwGQQfAvAFAv8OApAGDj8MBwEgCA8HEAUP",
        "CRADDwwgCw8E8AMFDQ8OAlADDg8OB/AFBg8JIAcPB3AEDg8MAfAHH0ADHwFgDg8D8AUHHwVACQ8IMAMNDw4F8AUMDwOwHwHwCAsPBpAFDg8OBPAH",
        "BA8LQAkfBx9gBw8L8AMKDwUQBR8EQAMPDlAODwXwAAcPCEANDwKQAw8N8AEDDwwgCg8HAAMPDTACAQABAAIfBPAJAx8B8BIEAlANDwjwBQIPDq0O",
        "Dw7NDwKwAwcLPwoFAAgPBxAFDwkQAw8MIAsPBPAEAQwPDQIwAg4PDQLwBgYPCSAHDweAAw4PCvAHH1AODwVgDg8D8AYJDw4CMAkPCCAFDg8NA/AB",
        "AjAMDwOwHwHwAwEwCw8GoAINDw4D8AYEDwtQCT9gBg8M8AMKDwUgCw8MQAMPDkAEHwPwAAcPCEANDwKQAw8N8AEDDwwgBA8MAAMPDTAMDQIQDA8J",
        "8AoDHwHwEgsPB0AHDw3wEwcPCvAOAQ4/AggPBxAFDwkQAw8MIAsPBPAFAQsPDSABDQ8MAfAHBg8JIAcPB5AFHwbwBh9QCQ8JYA4PA/AHDA8IMAkP",
        "CCAHDwsB8AEGDQEgDA8DsB8B8AIDDDALDwawAg0PDQHwAAEKIAQPCyAEBRAIL2AFDwnAAQsBIAoPBSACHwQwAw8OQAkPDbAKAyAHDwhADQ+9Dw3A",
        "BiADDwwwDQ4CAw8NIAkPCxAEDw0B8AoDHwHwEg4PB0ABHwXwEgcPCvAPCw8DBgwCCA8HEAUPCRADDwwgCw8E8AYBDg8GEAoPDAHwCAYPCSAHDweg",
        "CA8OAvAFH1AGDwxgDg8D8AcDBEAJDwgwBfADDQ8KIAwPAzAFDwxAHwEwBg0MoAsPByALDwbAAg4PCvAACg8FEAQPCxAGDw0gCB8FUBIABAkCkAkP",
        "CSAKDwUwCg8LMAMPDkAODwigBQ8NARAHDwhADd8NsAQPBxADDwwwAwEABA8OEAgPDQEgEvALAx8B8BECHwRQCg8L8AgBDQxrDQ8OexzwAhcBBw8G",
        "IAgPBxAFDwkQAw8MIAsPBPAHBA8OAQQPDgLwCQYPCSAHDwdwAhUBDA8K4AIJASAfUAQPDmAODwPwAgIRgAkPCIABAgGwAx8EEAwPAzAEDwxAHwEw",
        "Bw8MoAUPDgIQCw8GoAIkHwbgBw8NAQAEDwsQAR8DEAIfDgJwCQ8MkAUfBBAKDwUwAx8CIAMPDjADHwKgAg4PCBAHDwhADQ8CkAMPDbAGDw4CAAMP",
        "DGACFQAEDw0C8BEDHwHwEQUfAVAFHwHwCP8FDvACCw8UDwkgCA8HEAUPCRADDwwgCw8E8AgMDwcMDwXwCgYPCSAHDwdwBh8AAx8D0AsPDAIQHyAE",
        "DBEfAVAODwPwAgv/CQfABg8NEAwPAzAEH00fTQ4PC7AJDwsQCw8GoAYfAAoPDgHgCw8HAAQPCyAKDwgQAi8McAwPCKAJDw0QCg8FQAwPByADDw4w",
        "CA8LwAUfAgAHDwhADQ8CkAMPDcAKDwkAAw8MsAMC8AgBAgFgAx8BYAECAfAHCA8NYAEODwbwCB8B8AADDw3wAgwPAwEPDSAIDwcQBQ8JEAMPDCAL",
        "DwSwAhGABS8MkAESoAEJAAYPCSAHDwdwBQ8OEAsPCtAGDg8OAwAfEAMODwkADg8DUA4PA/AABAALD/4GHwfQCw8GAAwPAxADAAT/AAuwAQ0PBQAL",
        "DwYQCwRgBA8OAAEODwfgAg8OAQQPCyAFDwwQAh8NDwhQAR8EsAwPBgAKDwUQCAIABg8MIAMPDjAODwXQCA8JAAcPCBAMBAANDwKQAw8NwAEODwID",
        "DwwwCA3cDQHwAAP/BgbwBwwPCXAKDwvwCB8B8AADDw3wAg0PAgANDwEQCA8HEAUPCRADDwwgCw8EsAv/DAmgCA8VDwkgBw8HAAFQBA8OEAQfAtAC",
        "DA8OAx8AAw4PCwEADQ8EUA4PA+AFDwsD8AkBBsACDwwADA8DAAEOCgQPDEAfATAHDwvAAw8MAAoPBgAFDwwAAUAEDw4QBg8OAeAIDwcDDwsQAgEf",
        "AQACHwQfA0AFDw7AAg8NAAoPBQAEDwwAAh8CEAMPDiAFDw3gAQ4PAQcPCAAGDwsADQ8CkAMPDdAGDwgDDwwQCgEJ/wDwAQMP/gMfBvAHHwZwBR8B",
        "8AcfAfAAAw8N8AIfAQAKDwQQCf8BBLAL/wwJoAoPDQUPCSAHDwcBCwVABA8NIA0PCPAACg8OHwQODwogCw8FUA4PA+AKLwfwBwMMDwbACQ8ECw8D",
        "AAoPCQQPDEAfATAHDwvQCw8ECg8FAQ0PBQwJQAMPDSAODwfgAQ4NAw8LAAUOAwwPBAACHwAJDwxACQ8J0AkPBAkPBQAMDwUQDA8FEAMPDiALDwfw",
        "AAYPBwYPCAEeAgAND70PDeANDgMPDAAHDwkRwA4P8AIB8AQh8AUEHwJwAR8G8Af/BQ3wAQEPDhAIDwYQCCwbDg8NWxwNBbARoAgPCbARoAEODwkP",
        "CSAHDwcKDwxABA8NIAgPCgAIAdAKTwcwCg8GUA4PA/AABA0fCwLwBAcvDMACDwkLDwMGDw0BBA8MQB8BMAcPC9ADDwoJDwUKDwgHDw4BMAMPDSAI",
        "DwkADAPACA8GDwsBDQ8FCQ8GAAIfAAEODwYgAQ4PBNACDwoJDwUIDwkgCA8JEAMPDhACDw4B8AEdBg8HCw8GEA3fDeAGDwYPDAIeAuAOD+ACDQcB",
        "8AUFDgTwBAkPDZALDwrwBx8L+gALDw3wAQMPDBAGDwlwBQ8M8BMFDwzwCgYPDg8JIAcPBwMfAzAEDw0gAwQAAw8NAdAKHw4EQAkPB1AODwPwAgcf",
        "DQMQEYAREAEKHw4HAdAKDgsPBh4DAAQPDEAfATAHDwvgCw4JDwoPDAABDg8HMAMPDSADBQAFHwGwAg8JDwwKDwgABg8JAAIfEAYPDgEQBQ8O8AAJ",
        "DgkPBw8NASAFDwwQAw8OEAkPCfACBg8IDw0PCiANDwKQAw8N8AAOCg8cDwbwAA4P0AEMHw4G8AMHHw0B8AMNDwiQBh8B8AYfAfAAAw8N8AEFDwoQ",
        "Aw8LgAsPBvASBA8N8AsLHwkgBw8HAAsPCTAEDw1QCQ8N8AALDwpQCQ8IUA4PAxABAgHQAw0PDgQACK8JAAEMHwgB8AAEDw0PDg8FEAQPDEAfATAH",
        "DwvgAw8NHw0BEAcPDDADDw1QCw8L0AsNLwsQBA8LAAIfIAwPCBALDwjwAAMPDR8OAjACCgcQAw8OEAMJAvACAQ4MHwwBIA0PApADDw3wAAgOLwoQ",
        "AQ4drB/gAwkvCwHwAAkfDALwAwMfBJACHwXwBh8B8AADDw3wAQgPCBABDw6ABA8N8AkCIxIgAw8O8AsDfwgABQ8OMAQPDUABDg8H8AACDg8FQAjv",
        "A+ABCR8FCA+ODwkCDQ8NA/ADDS8GIAQPDEAfATAHDwvwAAwfDgMgAh8CIAMPDUADHwTQBS8MARACDw0AAh8gBA8OAQIfAvABDC8EEAcJUAMPDjAF",
        "8AMJHw4CMA0PApADDw3wAAMvDAEQAf8A8AECCR8OBMABCx8KAfAECA8OsA0PCfAGH/sBDA8N8AEKDwYgDg8BCQ5tH20eBOALXw4dHwcFAwHwCAsP",
        "Dk0IEA4PBCAEDw1ABg8OAfABBA8OATAI7wPgAQsvB6ADDQ8LAfAECR8HMAQPDEAfATAHDwvwAAcfBkAMDwYgAw8NQAkPDOABHw4BMAkFAAIfMA0P",
        "BwADB/ACBh8GEAYfA0ADDw4QAQsPBfACBB8HQA0PApADDw3wAQ4PDgIwAgGwDg/wAwQNHwWgAw0fB/AGDQ8KsAoPDvAFAf8FDvABDQ8DIA0PAwr/",
        "AwTQASsMHR5/DgsIBQLwAwUPDnAKDwggBA8NQAsPCPADCQ8KMAgPCaABAgHQAgwPCgYfBYACDg8K8AEBAgEQBB8DEAECBA8MQB8BMAcPC7ACIAIf",
        "BRARAAgPCSADDw0wAQ4PBLACARALDwsgATACHzAGDw4B8AACARACHwQQAQwPDEAEHyAJDw4BwAIBEAEfBxABEA0PvQ8NwAIBEAoPDBAR4A4P8AUK",
        "HwWABx8NBPAGAh8FsAYfBPAFAfADAQLwAAEfMAsPBRHwAAECAfAHAQIEBgcJCw1PDPADDQ8FYAUPCyAEDw0wAx8B8AMCHwMgBw8J8AkGAQIODwgQ",
        "BR8EYAENHwPwAQWvCwQPDEAfATAHDwugAa8FAAUPDSADDw0wBw8MsAKvMAIfMAEODwbgAa8EHwUwBB8wDA8JwAufAgAO3w7AnwQAAQIBoA4P4AwO",
        "BTAIHwRQAQsfCgEQARoB8AICBwGwBA0HAvArAQoLMAoPB/ARAlABCAOAAQQIDQ4D8AMHDwpgAh8gBA8NMAoPCfAFCA8KIAcPCfAIBg8NAwUEMAoP",
        "DgJQCw8ODw4C8AAFDj0fPQsEDwxAHwEwBw8LoAEOPQ4PDh0OBQABHwEQAw8NIAEODwSwAg49Hy0OMAIfQAkPC+ABDz0ODw4dDgIHDwwwBh8BIAIf",
        "A7AKDi0ODw4dDgIAARADEAQPDBABAgABAsAPPR8dDgQBBO/gDQ8FQAkPDgFADQ8OBTACHwHwJg4N/AkdC/ADBALwEAEIDgNABQ8OIAUIUAUDAfAE",
        "Ag8OAWAODwMQBA8NIAIPDgHAAgFQAQ4PAxAHDwnwCAMNDw4EMAkPDg8MQAYPDQEJDw0B8AUMDwMwBP8ADPABCw8GUA4PAxADDw0gBw8K8AIEDwtw",
        "Ax8BMAMfAvAECg8FMAEODwSgCQ8L8AEHDwhgBQ8KAAQPDAAEDgzwBAMPDCAICwQNDDsMHw0bHA0B0AwPBVAKBgFAAwkBQAIf0AQD8ggTwP8NC7AC",
        "AWARAPwACLABDA8OAjAJDwkQBB8EMAIfAvAFDA8EYAsPBRAEDw0gCg8H0A6fCxAHDwnwCQEKHwQAAwwPDAIMDwcgAQ4PAxAKDwzwBQwPAzAFHk0f",
        "Dk0OC/ABCw8GUAwPBRADDw0QAR4C8AIEDwtwBBwCQAsPCPAECg8FQAj/AAPwAAcPCGALDwgABA8MEA0PB/ADAw8MEAIODwwBUAoPCvAECw8F8AYC",
        "H9AM/woMwAIBUAIfAlAHDwxgAQKgAZ8EAA7vCcABDA8MIAEODwIgCQ8NMAgPCvAGCA8IYAkPBxAEDw0QAw8N4C5dHgUQCA8K8AsJDw4DBw8HEAIP",
        "DgIQCA8JMAwPCvAEDA8DsB8B8AgLDwZQCg8IEAMPDRAIDwfwAwQPC8AHAhAGDw3wBAoPBUAC7wrwAQcPCFADHwEABA8MEAQPDgLwAgMPDCACDQ8M",
        "UAIODwTwAwsPBfAGAh/QDP8KDPAFBw8MYAEODwTwAwEOPQ8tDgQADg8DMA4PAjAIDwjQAg4PBxAGDwtADQ8HEAEODwLwBgUPC2AHDQYQBA8NEAcP",
        "BPAFBQNQCR8ODAkGAwHwBgkPDhEwCA8KAAEODwIwAg4PBvADDA8DsB8B8AgLDwZQFQEQAw8NEAEI8AQEDwugAQoPDBACHwPwAwoPBVAMDwagAfAC",
        "Bw8IUAoPCBAEDwwgCg8K8AIDDwwwAQwPCVAIDwzwAwz/C9ACAZABDggBkAEC8AUMDwZwCA8K8AgCDwtADg8DMA4PAjAIDwjgBR8dDg8OHR4IBR8d",
        "Dh9NDg8DoAEgAw8OsAQPDSAC8AUBDg8EQAcMDl8LBQHwBAsPC0ABDg8EBw8JUAUfA8AIDgsIBQ0PA7AfAfAECwkGAwsPBqADDw3wBAINCggHDwuQ",
        "Aw0fCgEQDQ8I0AIODAkGCw8FUAcPC/AKHAkFCA8IQAQPDgEQBA8MIAIfBMAEDAkFBA8MQAIODwVAAQ4PBvACDB+eH54vAfAJCg8OAvALESADDw4B",
        "cAMfAiAR8AIKDwhADg8DMA4PAjAIDwjwAAqfCAAMzwOgTh8+DwRQBA8N8AkIDwyAAQMGCg4vDgkE8AIBDo8IDa8KsAEOXwkDoB8C8AMHXwkBkAQP",
        "DvAECk8OBgFQAQgfDgYwCg8M0AhfCgNAAx8B8AgFXwsDIAENDwUgBA8MMAkPDMAMTw0BQASfDfACAaADDw4CoAHwCQUfBvAMCv8IB/ABAw8OAUAO",
        "DwMwDg8CMAgPCfAAAh8DUBEABg8NkAGwDq8EUAQPDvAIAx8D0AMHDS8MAfABBR8MSwoGDw2LDAHQAgQHCg4vDQgBYAEfAvAEAwUICz8KA3AEDw7w",
        "BQIFCAsOLwoDIAcOHwsCQAQFAeABAwYKDi8MBgEgDg8F8AkBBAcKDi8MBgEFDwowBA8MMAIfA7ABBAcLDi8LBDAIH0scBvAOCw8I8BUDDg8L8A0J",
        "DRxrDB8NaxwNBvABDA8HUB8DMA4PAjAJDwnwAQoPC5AODwTwBgIBgAIBUAUf8AcBDQ8I8AIEDA8G8AMLDwlQCg8G8A4DCA0fC2ACHwPwCAEECi8F",
        "YAUf8AoFCh8JIAgPDATwDgQJDh8EIAsPCfAOBAkOHwgAAgEwBQ8MQAYC8AIECi8FMA0PBPAUBg8NAfAVDA8NAfAYBw8NAfALAg0MYBUBMB8DMAMF",
        "A/ABBB8DgAoPCfAZBBoB8AYBCwzwBQTwBAUPDgFQAgHwEQYMAmACGgPwCwEJCnAEGAHwCwIJQATwEgEHCDAICwbwEQcLcAYODfALAQkKQAcPCvAU",
        "Cw8E8BYBCQLwGAQfBPANAQLAARwE8AkLBwKABQkE8DUB8BsD8PMR8BYD8EMW8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8MUBAvAzCwwFwAENCwXAAx4E8AcDCgnwAgUKCPACAwQD8AIDBAPwAgUfAfABHwfwFRHwAgHwDAGwAQQgCgcC",
        "8AICGPAnAgHwCgEC8AELDQlABgsHkAQIBvBQAw0LsBcDEAENHh8ODAbQAgQCAfAHDg8EwAovDQSgAR8D8AcEDw7wAgcPCvACCg8M8AILDwrwAgQf",
        "AfABHwbgAR4CUBFgCA4/DATgDA/+Cg8NoAMdEAgvCwTAAQYMLwSgBA4d/AkNDgWg/w4C8AALDwhACA8LkAgPCsABAwJgAQMBwAECA+AIDAbwAAgO",
        "Hw4KAcAIHwWgDg8FEAR/AsAE/wwEwAEGCy8IkAEfA/AHA/8GCfACCA8M8gIMDwjwAgP/BgXwAB8CQAMfYAxvA9AM/wwNoAMfBgADCA0vDAWAAggO",
        "PwwFoAT/DgWgDg0MDQ8OPA4PDTwfDTwfDQwNDgLwAAsPCEAHDwuQCA8KwAMPDWAD/wEM4AkPCCACBQSQDU8K0A0PDKANDwQQAgQDEQACDg8FwAIf",
        "/QgfA/AAAwsfCoABHwLwBwIfawwfew0PCfACCP8GCPACAv8GBPAAHwJAAw8OUAEHBAIBAAILDwrQAgGgAw8NsAECsAoPDTAECi8MBEABCA4vCwYB",
        "wBEQBA8MMAYPBzALDwMwDA8DEBHQBA8LMAcPBjAMDwEwDA8E8AQKDwdAB98KwAMPDTAICQADDw5dDw5dDgzgCA8IIAcPCpADAgEABA4PBMAEHwOQ",
        "DQ8EgAwPBcACH/AIDg8D8AIHHweAHwLwBwIPDnAfcAcPCfACCP8GCPACAh8B8AEfBPAADg9uDw3AAx8B8AoDDw3wCgIfBEACCC8JARAFDh8OCALw",
        "BAQPDDAGDwcwCw8DMAwPA/ACBA8LMAcPBjAMDwEwDA8E8AQKDwdABx+eHwnAAg8NMA0PgAQPC/AHBw8OLQ4PCeAJDwjQDQ8JkA0PBIAMDwXAAh/w",
        "CA4PA/ADCB8BcB8C8AcCDw5wH3AHDwnwAggPDPACCw8I8AICHwHwAR8E8AAOjw3QDg8E8AoDDw3wCwoPCmACCR8NBAkfDgcB8AYEDwwwBg8HMAsP",
        "AzAMDwPwAgQPCzAHDwYwDA8BMAwPBPAECg8HQAcPC5AIDwnAAn+ABA8L8AcHbwngBQ8M0AgPDZANDwSADA8FwAIf8AgODwPwBA0PB3AfAvAHAg8O",
        "cB9wBw8J8AIHDwzwAgsPCPACAh8B8AEfBPAADg8CQAMPDdAKDwfwAAIBcAMPDYABAvAABQ8OgAQNPwkB8AgEDwwwBg8HMAsPAzAMDwPwAgQPCzAH",
        "DwYwDA8BMAwPBPAECg8HQAcPC5AIDwnAAh88H4AEDwvwBwcPCCAHDwngAg8O0AMfAoANDwSADA8FwAIfIBHQESAODwPwBAgPDHAfAvAHAg8OcB9w",
        "Bw8J8AIHDwzwAgsPCPACAh8B8AEfBPAADg8CQAMPDdAIDwnwAAn/BgvwAAEfBIAELwrwCgQPDDAGDwcwCw8DMAwPA/ACBA8LMAcPBjAMDwEwDA8E",
        "8AQKDwdABw8LkAgPCcACDwwwDQ+ABA8L8AcHDwggBw8JAAIRYBECEB8C0A4PBoANDwSADA8FwAIfIAf/AAYgDg8D8AQEDw5wHwJQAgPgAv8GCfAC",
        "Bw8M8AILDwjwAgIfAfABHwTwAA4PAkADDw3QBg8L8AAJDo0fjQ4L8AELDwdwAw4PDR8J8AkEDwwwBg8HMAsPAzAMDwPwAgUPCzAHDwYwDA8BMAwP",
        "BPAECg8HQAcPC5AIDwnAAg8MMA0PAI0PDn0M0AcPCCAHDwkBvw0QDA8F0AwPCIANDwSADA8FwAIfIAYPDkwfTA4PBiAODwOgAQ8MCQYCIAIfcB8C",
        "EAIHCg4PDuACH3ofegwPCfACBw8M8AILDwjwAgIfAfABHwTwAA4PAkADDw3QBA8N8AoDDw3wDAgPCmACDg8KAAYfCfAIBQ8OPA0PDjwODw08HwPw",
        "AgUPDjwNDw08Dg9MDg8E4AowCg8HQAcPC5AIDwnAAg8MMA0PAA3/AgzQBw8IIAcPCQG/DRALDwbQCQ8KgA0PBIAMDwXAAh8gBg8JMAEPDUAJDwUg",
        "Dg8DoAhPDQgDAR8BUAEfBQgMTw4F0AIPDnAfcAcPCfACBw8M8AILDwjwAgIfAfABHwTwAA4PAkADDw1wAQ0FIAMPDvAKAw8N8AwFDw1QAQ0PCiAF",
        "HwfwBwb/BgXwAgb/BgXQBw8HIAoPB0AHDwuQCA8JwAIPDDANDwABAAkPBSAEDwswCw8EEdAHDwggBw8JAAIBgAECEAkPCNAIDwuADQ8EgAwPBcAC",
        "HyAGDwkwAQ8NQAkPBSAODwOgAQMGCAwOLw0fAlABXwsHBALwAAIPDnAfcAcPCfACBw8M8AILDwjwAgIfAfABHwTwAA4PAkADDw1wCA8OARABH/AK",
        "Aw8N8AwDHwFACw8MATAHHwXwBhHwBBHwAhHwBBHQBw8OARAKDwdABw8LkAgPCcACDwwwDQ8gCQ8FIAQPCzALDwTAAgsABw8IIAcPCfAABw8K0Ab/",
        "CQXAAh8gBg8JMAEPDUAJDwUgDg8D8AEECQ4vCQEwBA0fDgkE8AUCDw5wH3AHDwnwAgcPDPACCw8I8AIC/wYE8AAODwJAAw8NYAEODwcwHwHAAg8e",
        "fQ4fjR4PA+ABHwIwBg8OAlAKDw4C8AIIDgwKCAYEAcABBQkMHgoB8CcKDwkQCg8HQAffCcACDwwwDQ8gCQ8FIAQPCzALDwTACw8GBw8IIAcPCfAA",
        "Bg8L0AX/CQXAAh8gBg8JMAEPDUAJDwUgDg8D8AQDCx8OBgABCR8MBfAIAh97H3sNDwnwAgcPDPACCw8I8AIC/wYE8AAODwJAAw8NYAkPDUAODwLA",
        "Av8KA/AADg8DIAEODwZgAQ0PDPABAQ5vDQsHA2ACCQ5fCPACBAz7AAwF8AEBDg8DAAoPBxABEAcfnh8JwAJ/IAkPBSAEDwswCw8EwAYPDQcPCCAH",
        "DwnwAAUPDdAEH4ANDwSADA8FwAIfIAYPCTABDw1ACQ8FIA4PA/AGAwsfCg0PDQXwCgP/BgrwAgf/BgjwAgIfAfABHwTwAA4PAkADDw1QAh8FQA4P",
        "A9ACAfAGAQIB8AANDwUgCQ8LgAQfBvABAQIDBAYICw0/DgoFAQABCS8LBwMBAx8B8AEF/wIF8AIGDwoACg8HEAoLAQcPC5AIDwnAAg8OPB8gCQ8F",
        "IAQPCzALDwTQCw8MDwggBw8JEAHAAw8O0AMfAXANDwSADA8FwAIfIAYPCTABDw1ACQ8FIA4PA/AIBy8JAfALEYABkBHwAgf/BgjwAgIfAfABHwTw",
        "AA6PDVALDwtQDQ8E8CkMDwYQAh8DkAoPDgHwCAEEBws/Cg4PDggCQAsPBfABBA8L0AoPBfADDQ8BCg8HAAMfAwcPC5AIDwnAAg8MMA0PLQ4PDi0O",
        "Dw49Dg8ODQ4LoAIvCCAHDwkAAf8B0AIfAXANDwSADA8FwAIfIAb/AAUgDg8D4AIRYAQODwVwAQLwAQOQAQ0J8A0HDwzxAgwPCPACAh8B8AEfBPAA",
        "Dg9tDw1ABw8OAlANDwTwABHwAwHwAwsfHi+uLwjwDAEFCQ4vCAFQCA4F8AEEDwvQCg8F8AMFDwcJDwcACw8IAAcPC5AIDwnAAg8MMA3/BguwCB8I",
        "IAcPCRAN/wACwAIfAXANDwSADA8FwAIfIAYPDkwfTA4PBSAODwPgDv8HAuACDw0IBGAIHwwCIAsNDg8OCgHwAQcPDPACCw8I8AICHwHwAR8E8AAO",
        "DwJAAw8NAAEQAx8FYAwPBeAB/wYC8AIK/wQOAvAOBB8MHw4HQAMC8AIEDwvQCg8F8AQODAkPBwYPDBAHDwuQCA8JwAIPDDANDyAJDwUgBA8LMAsP",
        "BAARsAF/CRALDwdgBg8NEAECAcABHwFwDQ8EgAwPBcACHyAGDwkwAQ8NQAkPBSAODwPgDg8Mew8Oix8B4AU/DgkEIBMGDg8NAQACHx0fC/ABBw8M",
        "8AILDwjwAgIfAfABHwTwAA4PAkADDw0EDgIACg8JcAsPBfAAHwz7AAwfAfACCg8IcAkPCFAR8A4BDg8JAAIJHw0F8AcF/wIF8AQIDwoPCR4CEAcP",
        "C5AIDwnAAg8MMA0PIAkPBSAEDwswCw8E8AAKbwkQCQ8JYAQf8AIBHwJwDQ8EgAwPBcACHyAGDwkwAQ8NQAkPBSAODwPgDQ8DYAIPDXABHwHwAA0P",
        "CgwvDgkECw8FAw0PDAABAyAEHwHwAAcPDPACCw8I8AICHwHwAR8E8AAODwJAAw8NDA8MEAYBcAsPBvAAHwLwAAEfAfACCQ8JcAkPCGADBvAACwgG",
        "BQMCYAkPDDACCx8KAvAAATAEG+oLBTAB4AIPDi8FIAcPC5AIDwnAAg8MMA0PIAkPBSAEDwswCw8E8AAEDwtREAcPCmACHwHwAQH/CQXAAh8gBg8J",
        "MAEPDUAJDwUgDg8D4A0PA2ACDw1wAR/wAQsPBAACBww/DgEAAx8HUAwPBPAABw8M8AILDwjwAgMfAfABHwTwAA4PAkADDw0CDg8IoAsPBvAAHwLw",
        "AAEfAfACCQ8JcAkPCFAEHwTQAW8NDAoJBwYfBFAFDgsC8AALDQbwCAUc8AALLwcwB98JwAIPDDANDyAJDwUgBA8LMAsPBPABDg8BYAUPDHAfA/AB",
        "AR+OH54fBcACHyAGDwkwAQ8NQAkPBSAODwPgDQ8DYAIPDXABH/ABCw8EMAIIHwcgBw8OAkAKDwfwAAcPDPACCw8I8AIE/wYF8AAODwJAAw8NAAQf",
        "ApALDwbwAB8C8AABHwHwAgkPCXAJDwhgCg8N0AEXCAkLDA6PDg0LCQgGFQLwAAUvDQYgEYABAjAGDS8E4AcfCkAHH54fCcACfyAJDwUgBA8LMAsP",
        "BPABCg8EYAMPDnANDwXwAh8DcA0PBIAMDwXAAx8gBg8JMAEPDUAJDwUgHwTgDQ8DYAIPDXABH/ABCw8EQAYPDgEwDA8HQAgPCfAACA8M8AILDwjw",
        "AgQfXh+eHwbwAA4PAkADDw0QCg8KkAsPB/AA/wYB8AIJDwlwCQ8IYAENDwfwBgIDBQYODxwOjw4MCwiwAwkOHwwDAAi/AQAEDS8LBwLgAh8HQAcP",
        "C5AIDwnAAg8OPB8ADA0OD00PDj0ODx0M4AYPCWABHwFgCw8H8AIfA3ANDwSADA8FwAMbARAG/wAGEAEbBOAN/wfwAQsPBDACDg8FQAcPC0AGDwrw",
        "AAgPDPACCw8I8AMBYAsPCfAMDg8CQAMPDRABDg8DgAsPB/AAH/wCHwHwAgkPCXAJDwhwBQ8OAfAIAR8BIAIDBQYICQsMDh8K4AUNHwkILFscDQMK",
        "Hw4IAtANDi0fDh0eAwcPC5AIDwnAAg8MMA0PAA3/AgzgAg8NcB8CYAkPCfACHwNwDQ8EgAwPBfADBx28HQbwBQ0PDGsMH3sMH/ABCw8EMAsPCVAC",
        "H0AFDwvwAAgPDPECDA8I8AsEDw4B8AsfXQ4PDSAIzwjwAB8C8AABHwHwAgkPCXAJDwiADQ8H0AwKBwUEAwEgBA8NwAEDBPABBg4PDgSQBg4PDggB",
        "8AANrwMHDwuQCA8JwAIPDDANDwARUAQPC2AR8AAOD3AfBGAHDwvwAh8DcA0PBIAMDwXwKg0PA2ACDw1wAR/wAQsPBCABCwwBYA4PAjADDw3wAAj/",
        "BgjwDA0PBvALnw4gAc8J8AAfAvAAAR8B8AIK/wgOAcB/Dh0PDQcGBQQCAfAMAQofCGACDB8JAfACATAKDwcgAQAHDwuQCA8JwAIPDDAND4AEDwvw",
        "CQwPAmAbBWAFDw3wAh8DcA0PBIAMDwXwKg0PA2ACDw1wAR/wAQsPBEABcA0PAzACDw7wAAn/BgrwDAgPC/ALARADDw4wATAKDwmAEfAAHwLwAAEf",
        "AfACC/8IDAHAFxgKCwwNDq8NDAsKCAcE8AYGHwwBMAUODw0D8AkKDwdABw8LkAgPCcACDwwwDQ+ABA8L8AkKDwXwAQMf8AIfA3ANDwSADA8F8CoN",
        "DwNgAg8NcAEf8AEMDwgDgAIgCw8FMAIf8AARUAUPDgGQEeACAaADHwKgAQLwAQ0PBXAEDw7wC/8GAfACEYAJDwiQEfAHAQsPCQUHCAkKCw0OTwfw",
        "BwQODw0CEAcfCgHwCgoPB0AHDwuQCA8JwAIPDDANDxALDw4NDAoZDwsB8AQCARAJDwcgAgABoAEfAvAAAf8JBsADAfAJAQID4A0PA2ACDw1wAR8B",
        "8AANPwwIAzAC3/AJDQ8J8AsO/wwO8AEJDwqADg8E8AkBDh1MDg8OfB0OAvANCQ8I8BQMDwVgAwIBAwUIBPAIAgwPDQIHHwbwDAoPB0AH3wrAAh89",
        "HwACDA0Ofw4LCAUC0AKvAQkPrh8E8AAC/wkGwP8OAdAO/wcB8AACBQcKDi8OCQQAAg69DgLwCAYfAfAKDv8MDvABBQ8OAXAJDwnwEgYPDgHwGAkP",
        "CPAUDg8DMAEFCw8M8A4BDA8OHwXwDQoPB0AI3wrAA39QAQIDBQgKDU8NCbACDx5NHg8BCd8H8AECEfADMcAf/gofAdAd/AUNAvAFAwcMLwnwGAEf",
        "CPAKAwHwCgED8AECHwVwBg8O8BIBDg8H8BgKDwnwEwEfAyALLwwG8A8BDR8G8A4LDwjwBAHwEwEDBwsfBvAJI4IjAvAoAfAMAfAwAggL8BoLDAjw",
        "OgcEAXACCAXwEwkLCPAYCQwI8BMCCwwDIAYLBwPwEgIeBPAOCw4I8CwCBvD/8MsDAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/wjAHwAwHwGAHwXAPwSQUE8BEEBQLwOAVwAWABcAEGwAXAAgsMDQwJ8AcEMAQIBQHwAAMHBtAH8AACHwjw",
        "BAoDQAsOCKAEHwLwAQIICx0LAwACDQHAAjAMA7AECg0eCwIQBAUCAdAIDATwBAHwAwHwBgQMC8AECwrwBwUPDgkD8BICBvAhCg8OAvAQDA8GkAYd",
        "Dg0JwAEH8AQDQAIFsAsPCmALDwdADgwCUAcPC6AGDwZwBgEQBk8FUAMJwAgPCgEQDC8MCAOAAwcLLw4BsAoPCOABHwbwAwoPCUAKDwigAx8B8AEG",
        "Tw4BDA8IwAoNBAAEDw0BoApPDhALLw4MCggGBAJgDQ8HsAkMDg8MBxAf/gEfAqADCw0ODw0GIAMPDsAFDwzwBgENPwwF8A8EDQ8JYAIUIAELDh8N",
        "B/AMAg0PDAHwDwsPBZAKTwagAQwPBIADCgUBUA4NAyALDgOgBh8IUAsPBjACHwFAAQ4PB6AKHwJQBA8OCAEDBAIBCQ8HQAcfBbAJHwwRBQgKDi8N",
        "BwEgAQYMPw4LCQOgAQwfBOAfBvADBw8OQAkPB6ACH/ACBggEAQINDxYPDgFACgwIBCAODwMADA8MsAkHAwEDDg8FAA6fDgwJBgMAAx8BoAFfCAD/",
        "BQKgBl8DEAMfzQ4PC/AIAwcNLwwE8A0CCh8LAUAFDw4gBh8NDh8E8AwCDg8L8A8LDwWQExEJDwmgAQ0PDIAILwsHAxAEHwIQBB8IsAYfBEANDwQw",
        "Bg8LUAoPDbABDQ8LUAUMHw4IARAHDwcgAgwfCNAFDg8MATACBw0fDggECi8OCQUC8AABDg8N4B8F8AMCHwMwCQ8HoAIf8AcHDwoADg8HMAE/DgkG",
        "Dw4AAh8E8AEJDwkgAQIEBQcJC38ODwuwAgcDEQcPDgACAWAHDwhwArAFBgIAAQsPCRAC/wEL8AsECi8LA/ANBx8JQAMPDSAHDwkQBw8I8A0DDg8J",
        "8A4LDwXQBg8KsAQfBXAJXw4KCw8MIAwPDgHACQ8NQA4PAjAKDwdABR8DwAQfBCAFChACCA4PDgcABw8HAAEIHwsD8AADDg8LYAMJPw4JBPAFBR8F",
        "0B8F8AQLDwcwCQ8HoAIf8AcEDw0ABw8MQAoPDQw/CQAIDwzwAgUPDIADDw0CBAcJDC8F8AIODwOABw8I8AoFDwwQAg8OQAYPCUAFDwuwAw0HAcAC",
        "CS8H8AQDcAcfBDADDw0gBw8IEAMPC/AOBB8H8AIRgAsPBRAGA2AHCAEGDwrACw8LcAEfBwYKDj8GEAQfB9ABDQ8HIAIPDjABHwIwAg4PB+AJDwog",
        "DQ8FIAEHDg8EBw8IBg4PDQXwAwMODwlQAgs/DALwBwsPDdAfBfAEBw8LMAkPB6ACH/AHAh8AAR8BMAUPCwACBw4PBAANDwbwAgMPDYADDw1ABQ8O",
        "8AMLDwaABw8I8AoCHxACDw5ABg8JQAUPC7AILwoEwAMMHwsB8AEBDgwEYAoPDTADDw0gBw8IEAIPDPAPBh8F8AEFDggCYAsPBQADHw4LCAUBAAEe",
        "AQYPCsAEHwFwDQ8EIAMKHwEQCg8N8AAFDw4BEAUPCzAGDwtADA8K8AACHwIABg8LUAIHAAc/DPAGBB8FMAYODwwEAwwPDgTwBgQfA8AfBfAEAw8N",
        "MAkPB6ACH/AIHwEADA8EMAQPCxACDw4AAx8B8AICH4ADDw1ADA8H8AMJDweABw8I8AsfAQACDw5ABg8JQAUPC7AECQ0vDAbABh8OBPAABC8MBUAB",
        "Dg8DIAMPDSAHDwgQAQ8N8BAIDw4D8AAJLwwGATALDwUABG8NCw8HAAYPCtANDwdwDQ8EMAoPChABHwbwAQwJARACBwUwAwgFMAEIDQHwAQsPBgIe",
        "AwgBIAUPBgAHDw4IDA8HIAEHAvAABw8NAQABCg8OBjAHHwbwBg0PB8AfBfAEAR8BIAkPBwIRcAIfQBHwAQ4PAgAJDwcwBA8LEAcPCAAHDwrwAwEf",
        "AXADDw0wBA8OAfADCA8JEAFQBw8IUBHwAw4PAwACDw5ABg8JQAUPC+ADCi8NBiACcAMNHwbwAAQJDh8NBTAJDwggAw8NIAcPCCAGAfARCQ8OAuAE",
        "CAwvDggCEAsPBRAGDwgCBQgMHw4BAAYPCtAIDwtwDQ8EIAEfBBAGHwHwKQYPCwwPBggPDgYAAx4DAAcPBwABDQ8EAQgODwrwAQwPCAIMDwwCUAUO",
        "DwXwBQkPDMAfBfAFDQ8DIAkPBwr/AwigAkANDwMABg8KMAUPCxANDwIACw8G8AQfAXADDw0wCw8I8AQHDwoAAR9eD14fCPADDg8DAAIPDkAGDwlA",
        "BQ8L8AAFDw0LHwwABg8KBGABCx8G8AEBCC8LAhADDw0gAw8NIAcPCPADAw79Ah8N8AICCD8KAgsPBSANDgEgCQ8GEAYPCtAEH3ANDwQgBw8NIAsP",
        "CvALCg2sHQLgAi8JAAIJHw0ODwUQBw8IEAMPDg0fCwXwAQMfDQ8KAXAEHwXwBAUfwB8F8AUMDwQgCQ8HCh6NH00OCJADDgYwDQ8DAAQPDDAFDwsA",
        "Aw8MEA4PA8AIAkAfAnADDw0gAQwOAdAFQAcPCgAB/wEI8AMNDwQAAg8OQAYPCUAFDwvwAAUPCwADCgwBDC8LA2AKHwXwAQIfDh8IEB8CEAMPDSAH",
        "DwjwAwP/BQbwAwEfCh8FCw8FIAcPBhADDwwgBg8K4A4PBGANDwQgDQ8HIA4PBOAJDl0OCxAK3wHwAA0PCzACCR8JIAcPCCAKHwkC8AQKL6sOHwPw",
        "AwEfA7AfBfAFCg8FIAkPByAaA0ACH/ABCh8FIA0PAwACDw4wBQ8LEAEDAAIPDsAFDw4DMA4PAnADDw1AAdADDwowBg8KEAIBQAcPCFARwAcJMA0P",
        "BAACDw5ABg8JQAUPC/AABQ8LIAEQBAovCgJQCh8F8AACDw4BCA8MEAwPBBADDw0gBw8I8AQBoAEFUAHwBAEPDgACCAQLDwUgAg8MEAYNAiAGDwrg",
        "DA8HYA0PBBAFDw4BEAMPDvAACH8LEAoPBoABHwHwAAkPBVAFDg8HEAgNCBAIDw0D8AYD/wAMAfAEDg8FsB8G8AUJDwYgCQ8HEAUvCgEgAh/wAgkf",
        "BBANDwMQHwEgBQ8LQAUPC8ADDQ8OBCAODwIAAVADDw1gAbAGHwsgBg8KgAcPCPAEAh8LARAMDwQAAv8BC/AABQ8LcAIKHw4GUAsfBOACDw4QAggQ",
        "Cg8FEAMPDSAHDwjgAQsGAbACDA8EcAMIC+ABDw4wCw8FMAwPAmAGDwrgCQ8KYA0PBBACCAcgBw8L8AAIDwcwBA8LEAoPBoABHwHwAAcPBxARIAMN",
        "DwVABw8LARABAgHwAwwPBLAR8AUM/wAG8AUIDwcgCQ8HIAMJHwwBEAIf8AMJDw4BAA0PAhAODwIgBQ8LQAgPCdABCw8OAxAODwEACR9OH04fC8AF",
        "HwsQBg8KgAcPCPAFBQ4PDQEADA8EAAIfTA0PDkwNDwvwAAUPC5ADDB8LATABDg8H4AIPDlAKDwYQAw8NIAcPCOAILwsFgAQODw4FQAEHDC8G0AEP",
        "DjALDww7DQ8MawwPCuAGDwxgDQ8EcAsPB/AACA8HMAQPCxAKDwaAAR8B8AAFDwkQCv8FBfADBw8J8BMK/wAH8AUHHy4fB0ACCw8MEAMfAfADCg8K",
        "AA0PAhAMDwMgBQ8LQAoPB/AACQ8NAQAfAQAI/wAK0AQODwgABg8JgAcPCPAGAg0PDAEMDwMAAg8OQAYPCUAFDwvwAAUPC7AIHwwCMAUE8AACDw5Q",
        "CQ8HEAMPDSAHDwngAwcMLw4IAjABCB8MAjADCj8MCAPQAQ8OMAz/AgvgBA8OYA0PBHAODwTwAAcPBzAEDwsQCg8GgAEfAdABAAMPCxAICjkLDww5",
        "Cw8NOQoLBPADAg8N8BMJDwrAEfAFB28HEBEgCg8JAAIYASAB8AAMDwUODwIQCw8FIAUPC0AMDwXwAQkPCwEfEAgPCDADDw1ABg8K4AQODwQHDwkQ",
        "AgFABw8IUBHgAQwPCg0PAwACDw5ABg8JQAUPC/AABQ8LQAYBUAQODw4D8AUCDw5QCQ8HEAMPDSAHDwnwAgEGDC8KAwABDR8IMAQMLwsGAfABAQ8O",
        "MAFgDg8BYBHgAh8BUA0PBGACH/ABBw8HMAQPCxAKDwaAAR8BsAQNBgACDwxwBQ8IMAQPCfAFBw4dHB+8HQ4H8AMHDwvwFAYPCTAREA7/APAAAh4f",
        "IAoPBSAFDwtADg8D8AILDwkPDhAIDwgwAw8NQAYPCvAABg8NCQ8IAAH/AQjwAAENLwIAAg8OQAYPCUAFDwvwAAUPCzAIDw4IAUACDQ8OA/AEAg8O",
        "UAkPCBAFDw4gCA8K8AUCCA4fCQEFCwMgAgsfDgcC8AQBDw6wCw8E8AgBHwJQDQ8EYAQPDPABBw8HMAQPCxAKDwaAAR8BsAUPCAABDw1wBQ8IMAQP",
        "CfACAgQDB/8GBwIDAfAABg8M8BQGDwlwDQ8MKw0PDksMDw7wAQcfDiAKDwYgBQ8LQB8C8AIBDh8MEAgPCDADDw1ABg8K8AEJLwYQH0wODw5MDg8G",
        "8AEDDh8QAg8OQAYPCUAFDwvwAAUPCzAGDR8OBkABDQ8OA/ADAg8OUAQGBBABFCAFBwXwBwEJHw4EMAgfDQcB8AYBDw5AEUAHDwhQAfACDg8EUA0P",
        "BGAGDwrwAQcPBzAEDwsQCt8BsAIPCxAfIAQLKgsPDDoLDw1KwAcPCwECMAkPCLABAgEKDwfwAAYPDfAUBg8KcA0PASACDw1AAQ8O8AINDwwgCQ8H",
        "IAUPCzABH/AEBR8KEAgPCDADDw1ABg8K8AEBDR8EEA4PQAcPCEAJDwbwAgUPDhACDw5ABg8JQAUPC8AOHQ4PDh0OAhAGDR8LATACDgsB8AARAAIP",
        "DhAB8AIFDALwBQILHwgABA0PDgfwBgEQAQ8OEBEACP8AAvABDQ8FUA0PBGAJDwjwAQcPBzAEDwsQCg28DgLADQ4QDg8BEAX/Ag3ABg8LUAcPC+AK",
        "DwbwAAUPDfAUBg8KcA0PATANDwIwAQ8O8AIGDwsgCQ8HIAUPCzACDw7wBQsPCBAIDwgwAw8NQAYPCvACAx8DEA4PQAcPCEAJDwbwAgUPDBADH00O",
        "Dw5NDg8LwI8CMAYODw4EMAPwAgh/AwAKDg0MCwoJCAcGBQQCAQACDg8I8AcHHw0fCgLwBw1/BQAIDwy6Dg8B8AENDwVQDQ8EYAsPBvABBw8HMAQP",
        "CwAF8A0KDwEADg8KEBEgBQ8IMAQPCSARwAUPC1AGDw3gCg8G8AAFDw3wFAYPCnANDwEwCg8EMAEPDsABMAkPCCAIDwcgBQ8LMAMPDfAFCw8FEAgP",
        "CDADDw1ABg8K8AIBHyAOD0AHDwhACQ8G8AIHDwkQA/8BDMACEAUPCxARQAINHwaABrAIDh0fHQ4DAAzfDg8LwKoLDQ4fCAuqC7AMLR8dDgUABw8H",
        "AAQBUAQBAA0PAfABDA8GUA0PBGANDwTwAQd/CwYPDQTwCwkPAwANHwcgARAFDwgwBA8JIAHQBQ8LUAQJCOAKDwbwAAUPDvEEAgMCwAYfTh8EDQ8B",
        "MAkPBTABDw6wAQ4IIAwPBSAIDwggBQ8LMAQPDOAJAyABHwIQCA8IMAMPDUAGDwrAATAEDwwgDg9ABw8IQAkPBsAHAiAKDwYgAeAR8AAFDwsgCgwD",
        "MAELHwdQBA0PA9ACDw5AAQcPDhMEBQYHCAoLDR8MAcAOrw4DDg0Hvw7gAQ8OQAcPBwQfCQIgCA8MAA0PAfABCw8GUA0PBGAfAvABBw8OPA0PCwgO",
        "HwlACg0OHw0E0AgPBAANDwwPBQAC/wAL0AUPC/AICg8G8AAE/wgGwAaPBA3vDrAJHwsRHwIgCA8IIAUPCzAEDwvQBx8IEAQPDiAIDwgwAw8NQAYP",
        "CsAMCgEQCA8IIA4PTA0PDkwODwawBQ8OBRAODwJQBAkHQAYKB/AEBQ8LEAQvB0AIHwggAQkvCNACDw5gCQ8KcAsPDQHQAUAIDwcgAQACEAEgCw8D",
        "QAHgAQ8OQAcPBwEGDA8OBwMMDw0DAA0PAfABCw8GUA0PBFABHwHwAQcPBzAEDwsAAQcfCwEgDh8eHwLABw8FAA0PAx4SDw64CQ8K0Ab/DAbwAAT/",
        "CAbABg8KIB8RAA0PSw0PDUsPDsAHHwwGDw0wCA8IIAUPCzAFDwrQAwsfDAIIDwogCA8IMAMPDUAGDwqwBR8OBAANDwUgDv8ABrAEDR8IBA8NYAYP",
        "C0AHDwnwBAUPCyADDB8KQAkOBBACDR8LA+ACDw5gAQ0PBlAKDw0C8AUIDwewCw8D8AUBDw5ABw8HIAUNLwkBEA0PAfABCw8HUA0PBFACDw7wAgcP",
        "BzAEDwsgAw0PCxABBAEgCw8HwAYPBgANDwIFDwoBDw2wAw8K0AYNTB9MDQ8OLA4PDUwNBvAABA8OgAIfA2ABAgHABg8KIB8BEA0PATAHDwcwAQ8O",
        "0AMOLwgwCA8IIAUPCzAGDwrwAAUNDw4NDwUgCP8ACsADDB8IDw4wDg9ABw8IQAkPBtAIHw4PCGAFDwpABw8J8AQFDwtACB8MATACEAMODw4F8AEC",
        "Dw5wAw8OASABCw8MAfAGCA8HsAsPA/AFAQ8OQAgPByAFDR8OAyANDwHwAQoPB1ANDwRQAw8N8AIHDwcwBA8LMAIODwZgBg8LwAYMBAANDwIADQ4C",
        "Dw2wAw8K8AQEDwtACA8IIAUPDPAHBA8OgAIfA/AHBg8KIB8BEA0PATAHDwcwAQ8O4AINHwQwCA8IIAUPCzAGDwrwAQEKHw4wCQ9eH14PC+AILwkw",
        "Dg9ABw8IQAkPBuAFDh8DEBEgBQ8KQAcPCSABAgHQBQ8LUAUfDAFABA4PCwLwAgIPDoAJDwowCAwB8AIECikMDwwpCgMQBQopDg8KKQoF8AABDw5A",
        "CQ8IAAQMDw4HBg8OAxAODwLwAQoPB1ANDwRQAw8N8AIHDwcwBA8LQAUPDgFQAw8N8AEMDwIABAIB/wAK8AQKDwVADA8DMAsPB/AGBA8OgAIfA/AH",
        "Bg8KIB8BEA0PATAHDwcwAQ8O8AAHHwowCA8IIAUPCzAGDwnwAwwfCCABUAMPDWAB8AAGHwkwDg9ABw8IQAkPBvAACB8LAQAK/wQF0AUPC2AEDg8L",
        "MAQODwrwBAIPDoABDg8D8AgGrwQQBq8H8AABDw5ACQ4IAAoOCAEQBA8OAgAdA/ABCw8HAUANDwRQBA8M8AIIDwcwBA8LUAwPB1ACDw7wAQ0PAiAB",
        "Dw64Cg8K8AMCDw1AAw8NQAIPDgHwBQQPDoACHwPwBwYPCiAfARANDwEwBw8HMAEPDuABDg8ODwYgCQ8LBQMCBQ8LMAYPCfACBD8IgAMPDfAICC8I",
        "IA4PQAcPCEAJDwbgAg4PDg8LAAoOLQ4PDk0ODw4tDg8F0AUPC3AEHwkQAg4PCfAFAg8OMAYOPR8OjQ4MwBEgCA8HIBEQESALDwMgEfAAAQ8OgBFA",
        "F/AGCz8ODQwKDg8HAkAEDwzwAggPBzAEDwtQBg8MUAEf8AENDwIgAQ8NsAMPCvAAIgkPBkAKDwZQCw8I8AUEDw6AAh8D8AcGDwogHwEQDu8O4AkP",
        "CwMfAxAKbw4IBQEABw8J8AEBDQ8IBR8GcAMPDfAHAx8GHwcQH0AHDwhACQ8G4AoPCgMODwhABQ8KQAcPCfAACA4dDh8dHkAGHwUBDQ8K8AMCEAIP",
        "DhARBv8CDPACCA8HsAsPA/ABAQIBAAEPDgABAgEMDewNDgjwAAsNHo8OCwgFAgUPDPACCA9eDwsADx4tH20fAfAADQ8CIAEPDroLDwrgAW8ODRwf",
        "CQcFBAMBAAUMB/AFBQ8OgAIfA/AHBg8KIB8BECwbDQ8OWxwN0AUfAwAHDw0BAAQWBwkLDU8dDwnwAQsPDBAGHwRgAw8N8AYCDQ8IAAUfBAD/AQfQ",
        "Bw8OAQAFHwUwBQ8KQAcPCfAACI8OUAkPDgsPDPAEjwkRUAgPCmABAsACASAIDwcgERABMAsPAzABsAePBw3/AgjwBQEDBAYICgxfDg8M8AIJfwsA",
        "/wED8AAODwMgAv8AC+AFCzwdDq8ODAoHBQLwAwUfgAIfA/AHBw8LIB8BYAEODwPwBQEODwggDA8JcAEEBgkNPw0HAcAJDw4DIAgPDgJQBA8O8AUB",
        "DQ8MIAgPDgMPDt0OCMAGHwYgCQ8OASAGDwpABw8J8AARYAECUAENHw0B8AQPDk0eCWACHwLwBQK/DAADzwOgBw8OTQ4PBwIBUAQPDWAR8A0DBgkM",
        "Pw4JA+ARUBEAAgHQAfABHwQwAtABAvAJAQIDBAUGCAoLDV8K8AIGHwFwAx8E8AcHDAoQAR8CcAcPDPAGAwowBQ4HwAEGCx8J0AELBTABHQNQBR/w",
        "BgYNASABHQLwDwELCTABDgYwBw8LQAgPCvASBh8G8BYJDwfwBgIbigsKAAIbigsMAqABgAFwCw8G8BoBBQoODw0C8CwUAfApAwUJHQHwAgIVAXAD",
        "HATwDAEZAnACDw4D8AwB8AEDBvAHAwFgARPwDQMB8BgBQAQIBkAECAbwExwE8BcG8EMKDgHwHQEHAvBtAfA8AfDAAfBuAfD/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8PEEBgTw//CrAwYE8BIBA/ATAQXwAQcLDC0LBvAABQNwCQ8JQAELDB0L",
        "BfABAUABBwLwAgMGwAKAAh4BEAEE8AgIA/AIAwnQBeAREgHwBQYD8AcBBQjABgLwCggJAqACCQFgBgkFQAIKA1AGBMACAdABEgHwBgMBcAQIAeAI",
        "BcAFAmAWAkAFBGADB8ABCgFgCA8LYAYOLw0H0AEKAxABCw0BIAYODw4IIAIOHw0I8AABDA8C8AANbwbQBw8LcAgPCEAEXwHgBA0BMAkfCwXQAgkf",
        "A6AHDgGAHxACDA0wAw4fDQfABh8LAvAEAgsfBrAIDwTAA18K8AIDLwoFAfAAAgcMLwWgBQ8MgAQODAkHBgQDAWABDg8GkAEODwtgCA8KQAcPDkAB",
        "Dg8GoAEMCcACPw4G8AMCDQtgAg0fCQKwCQ8OAqAIDw0CUAsPBkANDwVQCw8KoAEMDwlgCA8KYAwPLR8CwAsPChAEHwkgCj8EEAVPA+ADDg8K8AAG",
        "BAIBAAEJDw3QCR8DYAgPCEACBAMRDg8D0AIfCCABCQ0vDQSQAQgvCQKQAh8GgA8OEAIODwcgBk8CsAs/CPACBw4vDAGQAQ4PDgKwBm8F8AEHDD8O",
        "BwGwAwpPDQegBh8HcAiPDQsJBwUDBg8OsAUfB1AJDwhACw8IQAgPDgGgBR8EYAcGIAVfYAkCkAcfCFABBgwfDgeAAQsfB7ADDg8MAUAMDwQwAh8B",
        "QAUfBLAJHwNQBw8JYAIwDQ8EwAUfAxAHHwMQBAIBCQ8IEBIQDA8F8AAGHwPwBQEfAcABDg8KYAgPCJAMDwPgCg8OAUADCQ4fCgFQAggOHwoCwAkP",
        "DYAPDiAHDw4gAgEQDA8EwAMKLwsB0AELLwsEwAMODwuwAgMRAAEODwfwBAQJDh8NBIABCS8NCQQB0AgPDgFgAwsfCwkLDQ6PB8AHHwJACg8HMAEf",
        "AzACDg8GwAoPDVAGHwUQEgEAAh8BQAYPDgGQCh8DcAMLHwsBUAIMDw4E0AMODwlADQ8CMAYPC0ABDg8J0AwPC1AHDwmwDA8E0AoPCyALDwpABA8K",
        "UAoPBfABDA8K8AYMDwXQBx8CUAgPCJAMDwPgAQ0PCGABCB8NAjAJLwoC4AEODwVwDw4wDQ8FUAsPBOADDB8OA7ACDR8OBfAABR8FUAIBgA0PB/AH",
        "Bg4fCGADDh8MBfADDQ8HMAQFIAgPDgIgAQMEBggKDg8OAdALDwpADA8FMAYPDEAKDwzQAQ4PBlAKHwNQDg8BMAEODwiwDA8LkAYODw0CMAUODwwC",
        "8AAEHwQgAR9ACw8HQAoPDQHQAx8EQAcPCbAMDwTQAh8DEAMfAjACDwxQCg8F8AEDHwPwBQkPB9ABDg8IUAgPCJAMDwPwAAYfAnADDQoBMAcPCQLw",
        "AgcPDBABAgEgDw4gAQkPClALDwTwAQcfDgOQAQ0fCgHwAgoPDVAcAXANDwfwCAEJHwpABR8OBfAFBQ8OASAMDwUgCQ8NAXANDwfgAx8DMA4PAjAM",
        "DwYwBB8D4AYPDTAGAQAKDw0BQA4PATAJDw3AAx8EMBIwAgwPDQEQCR8JAfACCA8MIAMPDDACHwEwBw8OA/AACQ8MQAcPDbsODwTgCQ8LIAoPCEAP",
        "DVAKDwXwAgsPCjAR4AgPCeAHDw5QCA8Nmw4PA/ABDA8JMBEgAWABMBHQAQ4PBAAHrwoPDlALDwTwAgUODw4CgAwfCfAEAQ4PBTAJHwRwDQ8H8AoG",
        "HwggBB8MAfAHDQ8FEAQPDgEwCw8LYAYPDgHwAAoPCiABDw4wAw8NMAENDwjwAQ4PBBACDw4RDA8JQA4PASAEHwTQCQ8LMAoOAzABDA8LAAQPDgXw",
        "BAEODwMQBAwIMAQNCjAEHwXwAQIfBDAH/wAE4AIfAhAEDw5ADg9QCg8F8AIEHwIQAv8DC+ABDg8FQAjfA/ABBQ8OASAD/wIF4AkPCQAGDDsfKwwH",
        "Dg8CQAsPBPADAw4PDAFgCR8H8AYIDwsgBR8HgA0PB/AEAVAFHwQAAQ4PCvAJCA8LEAwPBkABDQ8IQAEODwbwAQMPDgEQAgwLMAcPBzAJDwzwAggP",
        "ChAJDwsQAx8DMA4PARABDg8I4AEfAxAEDw4REhACDg8EAAYCAAES8AIEAvACBwbwAwoPCjAHDwmwDA8E8AAJDwggDQ8DMA4PUAoPBfADDA8HIA4P",
        "DfwAC/AACA8LQAgPCJAMDwPwAg0PBiACDw5bDw5bDg8E4AMPDgFQDw5ACg8GQAsPBPAEBR8JUAUfCfAHAh8BAAQfCZANDwfwAwMNCFAIDwwACQ8M",
        "EAHwBwMfAQcPDGADDg8EMAkPDPADBwGgETACCAPwAgMfAAIfAiAIDwswDg8BEAoPDPABCg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC8AADHwEgBw8J",
        "sAwPBPAAAw8OIAkPBzANDwFACg8F8AMFDw0gDA8E8BECHwEwCA8IkAwPA/ACBg8MIAIPC0ACDwxQCg8E8AAMDwVQDw5ABw8IQAsPBPAFCB8DMAEO",
        "DwvwCQwPBgMODwmgDQ8H8AMHHwdAAQ4PBB4CAAEMCwHwBgwPBg4PA3AGDw4CEAQfA/ADEfACEfADDA8ECw8IMAEeAiAODwEAAh4C8AEEDw0ACQ8L",
        "EAQPDiADDw4wAh/wAAsMHQsDEAENDwsBoAEMDwjwAA0PBiAHDwmwDA8E8AEMDwUQBQ8KMAwPAkAKDwXwBA4PAxAJDwbwEgwPBjAIDwiQDA8D8AIB",
        "HwMQAg8LQAIPDFAKDwTwAAgPCVAPDkAFDwpACw8E8AYNDwwwBx8C8AkHDwwODwmwDQ8H8AQGHwVABw8ODwkQAw0PDQLwBQkvB5AKDwwQBQ0I8AQL",
        "/wQM8AMHDwwPDQFAA0AODwEQAQPwAw4PBw8OARADDw0wDg8BIAIPDuACTw0gBx8MAZAILwHgBw8LIAf/AATwAQYPBxACDw0wDA8CCg8OHQ4PDh0O",
        "DwngCQ8JEAcPCNAR8AIHDwowCN8D8AMKDwYQAg8LQAIPDFAKDwTwAAMPDAADCyofKgsCAw8MQAsPBPAGBR8EEAEODwfwCgQvCcANDwfwBQgPDgIw",
        "Ai8CIAEMDw4C8AQGHwygAQ4PCPAIC/8EC/ADBC8EsA4PAfAHCi8EIAMPDTAMDwIgAQ8O4AEDAQACHwEgAw4PC0ACCxABDg8JDwXgAgoBIAcPDbsO",
        "DwTwAQEGMA4PMAsPAwqvCeADDQIQBv8BBfACAgoBMAgPDZoODwPwAwQFIAIPDksMDw5bDg8E8AEJAQADnwIBjwTwBwwPChAGDw3wCwEfCNANDwfw",
        "BgsPCkANDw1QCw8NAfADAx8CsAQfA/AHCg8I8AAHDwvwAwEfCDARYA4PAUAR8AAGHwcwAw8NMAsPBCABDw7wBA4PATADDg8HIAENDwgABQ8KAg8I",
        "8AUHDwmwDA8E8AcMDwIgCw8DESAKDwUQIfAAASAEHMsODwXwCQgPCJAMDwPwCAL/AgTwBAMPClALDwIAH00ODwTwBwQfAQANDwfwDA0PBNANDwfw",
        "BgIfAzALDwtQAQ0PDPAEH1AGCQcFAwIBAAkPDfAHCg8I8AAHDwvwBA4PATAKH14fTh8J8AAEDw1AAw8NMAsPBCABDw7wBA4PAUAEHwMAAQwPDQEA",
        "CQ8GAA8L8AUHDwmwDA8E8AcKDwMgCw8DQAsPBfAZCg8F8AkIDwiQDA8D8AgCDwtAAg8MUAoPBPAEAw8KUAsPAgAODwIwCw8E0AYJcA0PBgMPDgHw",
        "CAIgCw8G0A0PB/AHGQMwCg8JYAMNA+ABByANDwJAC28OHwfwBgoPCPAABw8L4AEGAxANDwIwDv8BCcABEAIPDkADDw0wCg8EIAEPDvAEDg8BUAgP",
        "CwEMDw0BEAwPBAAMDfAFB/8ABfAHCQ8EIAsPBEALDwwB8AgCAdAKDwXwBQMPDQAIDw2cDg8DAB8C8AQCDwtAAg8MUAoPBPAEAw8KUAsPAgANDwMw",
        "Cw8EwAYfBWAJDwoHDwkgBAfwAgELDSAJDwfQDQ8H8A4JDwrwCQoPBBAMDwNACB8MCgsNDj8C8AUKDwjwAAcPC+AGDwcQCw8DMAEMDwhADg8BQAEC",
        "oAQMCSAfATADDw0wCg8FIAEPDvAEDg8BYA0PDQ8MASAODwEACgTwAAIwBwzbDAXwBwgPBiALDwRQBw8NAvACATAN/wEF8AIBBQADDw0ACd8EAB8B",
        "4AQwAg8LQAIPDFAKDwTwBAMPDVoODwIADA8EMAsPBNAMDw1gBQ8NCw8FEAQfBfACDg8CEAgPCdANDwfwDgcLCPAJBQ8IEAoPBFAFDw4BIAECCg8L",
        "8AUKDwjwAAcPC+ADDwsQCg8EQAQPDUAODwHwAgUPDSANDwMwAw8NMAoPBSABDw7QBAcFAhAODwFgBx8MASABDw7wAwYNAfAWBwswBw8+HwRgBg8N",
        "AfAAAg0DICy7LAXwAQINDwMCDw0AEbABEB/gBw8GIAIPDksMDw5bDg8E8AADDQIAA58CAAwPBDALDwTQAh8GUAEfDg8CIAsPDgLwAQsPBhAHDw0C",
        "wA0PB/ADAfAXDwwQCg8FYAgPCkACDg8G8AQKDwjwAAcPC/AAHhAKDwVQDQ8DMA4PAfADDg8CEAwPBDADDw0wCg8FIAEPDtAIPw0fBQFABA4fATAD",
        "DwzwAgYfCAEDAfACAQIBwAkfBiAGbwVwCA8M4AMODwrwFgQODw4EAg8N8AIf0AgfCyAD/wIF4AMODwoAAw8KUAsPAgALDwQwCw8E4AkPDWAMHw0w",
        "AQ0PC/ABBw8JEAYfDQOwDQ8H8AMMH/4G4AwPAQAJDwsBYA0PBEAHDw4B8AMKDwjwAAcPC/AACw8CAAkPBlAHDwgwDg8B8AMLDwYQCw8FMAMPDTAL",
        "DwUgAQ8O0AUJCgwOTw0JAQAGHw4PAzAEDwvwAQgfDAID/wYFoAIMHwgwBg8IMBEAAw9dHwnABQ4PDAEABgJADA0FEAYNC0ABBsABCB8MAgADH/wC",
        "H7ABCh8KATABUAIPDGAR0AQODwwBAAMPClALDwIACw8FMAsPBOACHwVQCh8JQAQfBvAAAw8LEAUvDgOgDQ8H8AMM/wcO4AkPAgAIHwwBUAYPDVAO",
        "DwrwAwv/BAvwAAgPBAAIDw4CEAEQAg8NMA4PAfADBw8JEAoPCzADDw0wCw8FIAEPDvADAQ4PCQsODwMKHwYIDwYwBQ8K4AIMHwoBAAMODWwNDw58",
        "DQ4FkAcfDgVABg8IQAQIA48EoAEJHwsBAAYPDQIwDQ8EEAYPC0AIDwigAg0fCSAE/wYBkAQNHwnAAg8M8AYIHwsBEAMPClALDwIACg8OPR8E8AAL",
        "DwtQCB8HUAkPDgHgAQ8NEAQPDAkPDgOQDQ8H8AMCAfAEBQ8N4AcPBAAIDwwPDAFQDQ8GQAcMA/ADC/8EDPAABw8FAAgfDAEACy4fPh8C8AMFDwsQ",
        "CR8LIAMPDTAJCwUgAQ8O8AQODwEQAwEJDQMABQ8JMAYPCdACDg8OBsAEDwrwBQkPDAJQBQ8JMAMfBAIBUAGwBh8HIAELDwwBIAwPAxAFDwowAx8E",
        "sAsOBEABEA0PAzAIDwcgBw8IEAGgCQ8OBdACDwzwBQUfCDADnwIACn8E8AAFHwFABx8FUAEODwjwAA4PEAQPDQAKDw4CgA0PB/AZBQ8N4AYPBQAH",
        "DwcIDwtQBg8N8AsRYAsPB4AB8AAFDwYACA8MDwkAC68D8AMCDw0QCS8LEAMPDZABDw7wBA4PAUABEAMPCzAGDwngCAsC0AQPCvAFAQZwBQ8JQAsP",
        "DPAGCQNQCw8JIAwPAxAFDwogAQ0PCMARgA0PAzAIDwcgBw8I0AEKAlACAwIIDUwPDlwJAgMCsAgFQAMaGR8ZGgIACg8GMAsPBPABDg8GQAUfBGAI",
        "HwLgDQ8BAAQPDRAMDwwBcA0PB/AZBQ8N4AYPBgAHDwgACg8HQAEODwXwEwsPB/AKBQ8HAAgPBwsPBBEQAw8NIAECAfADAQ8OEAgPCQwPCQADDw2Q",
        "AQ8O8AQODwFwAQ8NMAYPCPAICAxbDA8OWwwNBPAGBQ8JQAIfBPANAQ0PBBAMDwMQBQ8KEAEMDwvwCQ0PAzAIDwcgBw8I8AcHDxnfCggPCfAIDw5Q",
        "Cg8GMAsPBPABCw8KQAUfA2ABDg8J4A0PAgAEDw0QAx8EcA0PB/AEEfADBQ8N4AUPBgAHDwgAAg8HETAJDwuAEfAICw8H8AoEDwcACA8HAg8NQA0P",
        "AvAJHxAIDwgBDQ8GA98O8AQODwGADw4wBg8H8AgJ/wIF8AMDDx4PDj0ODQgPCnAR8AQEDwwQDA8DEAUPChAMDwwB8AQCMA0PCzoMDwcgBw8I8AcG",
        "DwkRsAECCA8I8AgPDlAKDwYwCw8E8AEHDwtABB8DcAkPDeAGBBADDw0gBgSADQ8H8AQH/wYN4AIFAQAGDwgQAwAMLx4vbi8K8AgLDwegEcAEDwgA",
        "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",
        "AgABCQ8JkAEMDw4BIAEGDR8HUAMPDgMwBQ8OsAMODwhwEwEQBB/wBgEfBfADAh8B8AER8AEFDw4gAQLwAR8HBQgMTw1ACB8KAQAHDwuwAQigAR8D",
        "oAgCwAENDw1gBQ0fDALwCQcPDgEwBR8HcAEfAiAKDwegAg4PCPAFCw8H4AUfA0AEDw6gAR8CwAEKLwoBYAEfcAcvDgjADA8LQAMPDgMCBAUHCAoL",
        "DW8KwAkPDgEwCA8K4AIf0AwPDCAFHwhABg8LIAIPDiADDwygAg4PCFAHHwhAAw8NUA4PArAHHwGwAh/wBwkPDDACEcAODwMAEdAE/wkI8AENDwYg",
        "AQQIDB8wBR8JIAQPDqACDA8KkAEfA4ACDA8MAcADHwdgAQkfDgTwCQ0PCUAKDw4BYAEfAiAHDwmwBw8OAvAECw8H8AALDwxABA8OoAEfAuACCR8N",
        "A1ABH1ACDB8NBwHQBB8EQAcPC4ACBAYNDw4CwAEODwgwCA8K4AIf0AMfBCAIHwIwBg8LIAIPDiABDw2wBg8OAlAEHwQwAw8NUAwPA8AMDwiwAh/w",
        "BwIfAyAI/wQJ4A7/CAjwAQ0PBmABBSACDg8KMAEfApACDB8LAXABHwNwBQ4fDgTQCA8OAXAEDg8OBPAIBh8CMAEODwdgAR8CIAYPCsANDwlAIbAL",
        "DwfwAAIfBTAEDw6gAR8C8AEDDB8GQAEfQAMODw4H8AILDwtQDA8FkAIfBuAGDw4BIAcPCuACH+AJDwwwDA8JMAYPCyACDw4wDw7ADA8JYAYPDTAD",
        "Dw1QBgPQBQ8OAaACH/AICw8IIAQfzA4PDgwNCOAJDweABAFACw8HIAHwAQ0PBrAKDw4BQA4KAaABCh8LcAEfA2AHLwkB4AEODwmAAw4PDgPwCA0P",
        "CEAIDw1gAR8CIAUPC8AGHwEwCw8IsAsPB/ABCg8MMAQPDqABHwLwAwofBjABHzAFHwwC8AMDHwNABA8OAYALDwzwAQ0PByAHDwrgAh/gAh8EIAUP",
        "DjAGDwsgAg8OMAoDwAQfAmAODwMgAw8N8AcMDwagAh/wCAUPDTAODwNgBzAHDwrwAgUPDHADDg0CMAkPCfAFDQ8GoAQfBFAD4AgfCGABHwNQBx8O",
        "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",
        "8AMGDwxABx8FUAoPCPAEDQ8GcAkPCfAQAw8OAQABHwUPCwkfCfAGAQsPDAACDQ8OAgAJDwoBUAUPDgHwAQYfDlAJDwhAAR8C8AMBDB8GIAoPCEAH",
        "DwswCw8H8AAGHw0CAAMMHwmAAwoNLg0MBeALDwz7AR8B8AECDR8FkAoPCPAJCQ8OAgAHDwoQAo8IEAIf4AIMHwQQBwwKCQgHBgUEAgFQBx8E4Agf",
        "BhABBAcKDi8MBQACDR8JAwIMDwjQAQofAiAO7w0C8AAIHwgwBA8LIAEMDw0BMAsPBdADBCAFDw4wAg4PBWAKDwjwBA0PBnALDwfwEQ0PBQABHwoP",
        "BAAHHwnwBAMNHwgQAg4PDAEABIAODwfgAQofDQNQCQ8JQAEfAvACAg0fBjAKDwhABw8LMAsPB9ABCh8LATAHHwhwDW8I4AsPBfABHwHwAAQNHwWg",
        "Cg8I8AgKHwkQBw8KIAFwARACH9AEDg8OBCAKrw4MCwkIHwbgCR8KAWADCA0fDQ4PDQMgBQ8LwAIMHwUwAhGQBAEAAeABCh8IQAMPDSAJDw0CQAoP",
        "BsABDQ8FEAQfEyIEBnIKDwnwBA0PBnANDwVgEeABBGIKDwoAAQ8eCyAGHwrwAgcfDgUwAx8JoAgPDdAFDh8KAWAIDwlAAR8C8AEGDg8OBEAKDwhA",
        "Bw8LMAsPB8ADDh8HYAYfA2AfBRABAwQD4AsPBfABHwHgBx8OBLAKDwjwBgIMHwggBw8K4AIfsAEIHw0CMAMIHwcGBwgJCgwNXwjQAwwfCLAFDC8D",
        "MAIPC7AEDg8OBFAHDgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8GwAMOHwUAA/8DCvAEDf8FCuAErxEvBTAGHwnwAA0fCwJQBh8EkAIfA7AB",
        "Dg8OBYAIDwpAAR8C8AAHHwsCUAoPbg8LMAsPB9AcA4AJDwpgHwPwBQsPBfABHwHQBB8MAsAKDwjwBQUODw4FMAcPCuACH7AFHwgBYAcPDQJgAQYf",
        "CdAEHw4E0AwvDgUgAQewAx8LAmAMDwUgBA8NEAEODwPgCQ8MAyAIDw4DAv8AB9ACDB8EAw79AgvwBA3/BQngBJ8IAAEfDVAHHwngBg4GgAoPDaAM",
        "DwjABAgBkAmfAvABCwdwC48MMAsPB9ABoAIfAVAfA/AFC/8FAeAKCeAKDwjwBQUPDAJABw8KAAIBkAIAAh/ABwOQCA8NAVADDg8I8AALCgHQCA8O",
        "AgofCPABF3AEDw4wCA8JIAcPDPAABkACDQ8NAw3MHQjgAQwPDQHwGA0PBvABCA8J4BFwARABHwlgCR8H4AGQAg4PB5AIDw3wBQMLChAKD34PAxAF",
        "CwnwBgGAATALDwfwCw0PBVAfA/AFCw8N+wAMHwHwCAIRQAoPCGABAsAEYAcPCgALvxIf8AoKDwtABB8H8BEDHwQQBg4PCvAKCw8HMAwPBTANDwXw",
        "BgIODwnwEQENDwvwGAwPBvABCA8J8AwBHwVwDA8NAfAKBw8OAoEEHwPwBAMPDvAABw8L8BULDwfwBAELAjAKDwdQHwPwBQsPBfABHwHwCAv/A/AF",
        "Bw8KAAsOnQ4SH/ADA1ABDQ8IMAEIBvASCg8JMAMODwXwCAUPDgEgAw8OATAGDwzwBwMfBPARAg4PB/AEAQIB8AAMDwbwAQgPCfAMAR8CcAMMAfAF",
        "BwZADd8I8AIIBwMPDvAABw8K8AECDQLwAQsPB/ADAQsPDDAIDwhQHwPwBQsPBfABHwHwBQkEAAv/A/ADAgAHDwrgAh/wAggOAlAEHwPwDQEIAAUN",
        "CwkHBRQPDgFAFfAGBwEAAwoGMAkPCUABDg8E8AMJBxAHDw0B8AAB8AAG/wgF8AANDwbwAQgPCfAMAR8C8A8JDw4CMAbPDQLwAQkfBQ8O8AAHDwrw",
        "AAINDwvwAQsPB/ACAQsfBTAHDwlQHwPwBQsPBfABHwHwBAkPDiFQCg8IcALwAgkNAQcPCuACH/ABBx8GCh49Hw6NHgrwAAELDwcGfw4MCggHBQMB",
        "8AYIDwtwAQUCUAoPC/ACCB8DEA0P7h8O8AEL/wcF8AANDwbwAQgPCfAMAR8C8A0CDB8IQAEODweAEfAAAQofCAIPDvAABw8K4AINDw4TAuELDwgB",
        "AgHQAg0fBUAHDwlQHwPwBQz/BQHwAwkfCIAKDwjwCggfBQgPCuACHwHgBx8IAAr/BArgAQsfBQEDBAUHCQuvDQwK8AEIHwcACw4NDAsKCAcFBAJA",
        "BAoD8AEIHwcgBf8CDvABAx8E8AIBAgHwAA3/BQnwDAIfAvAMBg4PDgRgCA8N8AoEDR8GAAMf/gEPCtAFDg8NAgAN/wUDwAUODw4EUAefA/AFDA1c",
        "DR+MDQ4C8AECCx8HkAoPCPAJCR8IAAgPCuACHwHQCB8IEBFgBQ8OAWAR0AMNDw4EYAQPDQABAwUGCAoMDR8M4AEKHwcAAr8MCgcEAfABAQofB0AN",
        "DwfQAQLwAgoPC/AVDg/+Aw8J8AwDHwPwCgEMHwsCcAIfBPAIBB8NBBAD/wQKwAkfDAEQDf8FA8AMDw0CYAefA/ANAR8D8AsDDg8OBqAKDwjwBwIM",
        "HwcQCP8EAcAKHwegAQ0PB/AHBg4PDQNwBw8KkAME0AMNHwYQARIDFAUHCAoMDV8NCQTQCx8GUAcPDfASAx8D8BQB8AUB8AwEHwXwCwoOBaANDwrw",
        "CQsKATAB8AMBwAgPCDACAfACAQIBwAIIAXABgAHwDwoPCvALAQ0MA7ALDwnwBgEODw4EIAke7R4PAsAGDwawCA8N8AgGDwsBgAsPB/AKAw4NA+AB",
        "AwUJDB8OAtADDgRgAh8E8BINDwfwRwIXAvAMAbAJDArwMwPwTgUMCQHwCwLQCgwI8AcECQHwGALAAQkE8AkEoAwPBfALAwHwBQEGBPAKHQbwEgMB",
        "8P/w/2AB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wyBHwayHwGBHwFxIB8AQB8AEBE/BL",
        "AeAC8F0HDgzwDwgOC/AWHgXwFwIfAzABHwKABA8N8AIKDQkAAQwF8BMHDw7wAwIcAvAABw8MIAIMBJAIDArwBAUfoAcPDvAJDA8IAAUOCgcDwAYO",
        "BvAABB8BAAcNCALQAQYLDfAJBQHQBPAADR8OCgEQAw4JwAYPBLAEHAFAAwcC8AAGAfAKAw0eHw0H8AMDCQKQBg8MsAUE8AEIDwsQAgUE8wAFBOAO",
        "DwTQCw4vCwLwAgEfAkAfAoAEDwzwAgoPCQAMHwiABgwOHw4MCAHwAAYPDSABAgHAAh8B8AAGDwsQAQwfCIAJDwzwBAQPDjARQAUPDfAJCg8HAQ0/",
        "DQkDcAQMHw4C4AIPDgABDi8MBJACCT8G8AcFDwwBsAcPBtACTwYQBx8LAZAHHw2wBB8BQAwfCwSgAQgODwnwCgdvB/ACDB8JAnAFDwuAAQYNDw3w",
        "AQcPChAF/wMJ4A0PBBACBYABXwnwAx8BQA7PDPACCQ8IAAMMHwpgAX8K8AAFDwwgA/8CAfAABg8KIAQMHwpwCA8L8AQEDw0gAx8CMAUPDBABDQ4P",
        "DgnwAQoPBwACBAYKDi8LBDADCi8JAfAAAg8OEAEFCg4fCgJQAQgvDAgFAfAHCB8MAZAHHw4BkAMKAAEDEQoPCCAEDg8NAXAGHw0CsAMfQAIJDi8M",
        "BGABCA4vDAHwCRUDAgEDDA8N8AECCT8HYAUPC3AHDi8OBPAABw8KEAX/AwngDQ8DAAEMDgNwAQQCAQAIDwvwAx8BQA4PnQ4PC/ACCQ8HIAgfCFAC",
        "Dw4CIAUfAeAFDwwgAx/eH/ABBQ8KQAcfB2AHDwvwBAMPDSACH0AEDwwQBE8E8AAJDwZQAwgOHwoCAwovCQLwAgIPDkABBw4PDgMwAgwfCgPwABGA",
        "AQcfDIAGHw4DkAEODwUwCA8IMAMODwtgAx8LAcACDw5wBQsvCgIwBA0fDggD8BEDHwLwAgEHDh8MA0AFDwtQAwwfDgoE8AIHDwoQAQIB4AES4AwP",
        "AwABDA8NAbAFDwvwAx8BQA4PAoAEDwvwAgkPBzAHHwVAAg8NQAwPBOAFDwwwAdACH/ABBQ8KUAYfBFAHDwvwBAMPDSABH0AEDwwQAQMBAAsPBvAA",
        "CQ8GgAYOPw4IAfAEAQ8OYAEKDw4EEAMNDwwC8AINvwQODwhgAx8MAbAGDw0BIAgPCEADDg8HQAENDw0B0AIPDpADCh8OBRAILwgB8BQODwXwBAEI",
        "LwYwBQ8LMAEJLwgB8AQHDwrwFgwPAxACDg8JsAUPC/ADHwFADg8CgAQPC/ACCQ8HQAkPDgEwAg8NQAoPBuAFDwzwAwIf8AEFDwpgCA8MUAcPC/AE",
        "Aw8NIAEfQAQPDFAKDwbwAAkPBnADCA4vDAHwBgEPDoAJDw0RDQ8J8AQND54PAAQfA0ABDQ8MAdALDwggCA8IIAkIAQUfAzAIDw4CwAIEAw8OsAQM",
        "HwkKHwwD8AER8AMLDwggEfABAgsfCCAFDwsgAgwfCQLwBgcPCvAWDA8DIAQfBCACYAUPC/ADHwFADg8CgAQPC/ACCQ8HUAwPCDACDw1ACA8I4AUP",
        "DPADAh/wAQUPCmABDg8DQAcPC/AEAw8NIAEfQAQPDFAKDwbwAAkPBkADBwwfDgoHHwjwBgEPDpALDwkKDwrwBQwPBYABEAgPDQEwCQ8NAeADDw4B",
        "EAgPCBABDg8BAAkPCyABHwXQBj8IBQKgCT8I8AME/wsH8AMHHwoQBQ8LEAMODw0E8AgHDwrwFgwPAzAJDwwgDANQBQ8L8AMfAUAODwKABA8L8AIJ",
        "DwdQBQ8OMAIPDUAHDgfgBQ8M8AMCH/ABBQ8KcAkPCEAHDwvwBAMPDSABH0AEDwxQCg8G8AAJDwYwBi8LBgEQBB8F8AUBDw4gEgEwAi8NAVABAgGw",
        "DA8FAAmgDA8IIAMfAvABCw8GEAgPCBAHDwkQAQ4PAxAIDwzgCW8OCwcEcAwfDPAFDh/+Ah8uDwfwBAMODwoABQ8LAAQODwsB8AQHMAcPCvAWDA8D",
        "MAEODwUAAw8LUAUPC/ADHwFADg8CgAQPC/ACCQ8HYA0PBSACDw1AAwHwAAUPDPADAh/wAQUPCnAFDwtABw8L8AQDDw0gAR9ABA8MUAoPBvAACQ8G",
        "QAgPDFAFDw4B8AQBDw4g/wUFsAwPBQkPCZACDw4BEAwPB/ACBQ8LEAgPCAABDg8CIAgPCRAODwTwAAEEDw4JCw4/DglABx8ODwnwBAoPCfABAx/w",
        "CgIODwgFDwoDDg8I8AUIDwQgBw8K8BEECCAMDwNABw8MAAkPB1AFDwvQBQggHwFADg8CgAQPC8ABCyAJDwcQAwEgBw8KIAIPDUADwAMgBQ8MQAIB",
        "sAIfwAIgBQ8KcAIPDkAHDwvwAAQgAw8NIAEfQAQPDFAKDwawBiAJDwZQCw8JUAoPCfAAAQIQAQ8OIA1sDQ8OjA0FsAwPBQQfBEAKAiAKDwcAAw8M",
        "8AMBHwIACA8IAAkPCTABDw4AAw8M8AICDw4gAgUIDA8LMAMfBQQfB/ADBg8NkAIIQAEfAvAKAw4PCg8LDQ8I8AYMDw0BEAcPCvAQAQ4PAhAMDwNA",
        "AQ4PBA4PASADEAUPC8ACDg8CEB8BQA4PAoAEDwvACw8GEAkPBxALDQMQAg8OIAIPDTAEDgigBA4CEAUPDEAN/wCwBA4CEAUPCoAfATAHDwvgAQ4H",
        "EAMPDSABH0AEDwxQCg8GoAgPAhAJDwZQAQ0PBUADHwHgCAsQAQ8OoAIPDvAHDA8FAAcPDgEgBQ8LIAMPDAAJDwXwBAYDEAgPCAACCgFACw8DBw8H",
        "8AICDw5gAQMwDA8IEAUfBPACAh8CcAENDwlADg8E8AACAYAETwiQAQKgAg4PBxAHDwrwEQoPChAMDwNQCA8ODwkgAg8KAAUPC9AMDwkQHwEQAwEA",
        "3wwQAZAHDw4QCQ8HAAIvCBAODwEQAg8NIAUfDKALDwsQBQ8MQA0Pzh+wDQ8KEAUPCoAODwIwBw8L4AYPDgEAAw8NIAEfQAQPDFAKDwagCg8KEAkP",
        "BgAFDj0ODw5dH02QAQ4PBQABDw6wH/AHDA8FEAsPCSANDwYwDQ8BDQ7wCQgPCIAGDwcLDwLwAgIPDrAGDw0wCA8NAfACDQ8GcAsfBEAMDwbwAP8O",
        "AaAGDw4BAAcPCkABBRRzJMACDg8CAAwPA1ADLwIgBQ8KAAUPC9ADHwEAHwEAAh4IDg2sDQwHDQygDA8GAAkPBxACCR8MAgsPBBACDw0QBx8KAaAC",
        "HwQABQ8MQAHAAh+wBB8DAAUPCjAFByAODwIwBw8LIAawCw8IAAMPDSAB/wIGoAEODwMACQ8GAAX/BA6gBw8MAAEPDkAcSx9rDALQDA8FEAEODwIA",
        "Bg8MQAkPBQ8I8AIeTQ4PDj0eIAMPCg4M8AMCDw6wDQ8EQAwPCfACCg8JUAELHwVQCg8I8AAfvh++HwGwCg8IAAcPCkABzwrQBw8IAAwPA2AODwow",
        "CQ8GAAUPC+AJDwcAHwEABg4fDgagBg4vBpAEDwwACQ8HMAMMDw4MDwYQAg8NAQofCNAHDwwABQ8M8AMCH8AIDwsABQ8KIAENDwoQDg8DMAgPCwAB",
        "Cw8EoAIPDgEDDw0gAg1cDQ8ObA0GsAYPCwAJDwYAEUABDg8DgAECsAwPAwEPDkAO/wAB0AwPBSAHDwoBDg8EQAUPCg8E8AIO3w4wDw4PCfADAg8O",
        "oAUPDFADHwPwAQcPDEABCx8FYAgPCvAAAbAFDwvAAcACDw4ABw8KEAkHAAHPCtABDg0ADA8DAAQDIAMfBjANDwEABQ8L4AIPDQAODwEAAQAGDR8N",
        "BGAEDS8KBLAMDwIJDwcQAiAILwgQAg8ODQ8OBPAADA8DBA8MEAXwAAIfwAEODwIFDwogAQsfCwAODwMwCA8LAQ0fCrAJDwYDDw0QAnAEDwzwBg0P",
        "AgkPBoAIDwvwBwUPCQEPDhAFEA4PAbANDwHQDA8FMA0PCw8JUAMvAfACAgGwAQIwDB8G8AMCH24PBhELDwZgCA8M8AEDHzACDQ8OBHAGDwvwDQUP",
        "C/AMCQ8FBg8KAAMPDgIAAgGQAQLgBw8EDA8DAAsOAxAKHwkgAw8LEAUPC/AACg8DDg8BAAoHEAUNHwkwAQovCQLQBA8YDwcABw0CIAMNDwkQAi8K",
        "AfABBQ8JBA8MAAMPCeACH9AHDwgFDwoQDAMABg4PGwoDMAcaDQ8OBsACDwwDDw0QDQlgBA8M8AYGDwcJDwYQAQRAAw0JAXAC0AwOAQ8OAAUPBwAN",
        "DwGwDQ8B0AwPBTAHHw0BYB8NIAHwEwkfBPADAp8GCd8G8AEfAyABCg0CgAUPDPADAQJwBQ8LgBHwAQIPCwYPCgALDwfwDwEPCAwPAwQPDBAEDw4P",
        "DCAIDwYQBQ8L8AADDwcODwEEDw4BIAgfDAIAAg0fCgLwAQ0MCA8HAg4PAzAFDwoQAh8G8AQNDgQPDAALDwYRwAIf4A0OBA8KAAcPDBADDg8IYAEM",
        "Dw0C4AkPBA8NAAYPCwARMAQPDFAB8AAODAgPBgEFCg8KAjACGgFAAwsPBMAFDwUPDgANDwQADQ8BsA0PAdAMDwUwAh8FcA0PCwADCwjwEwgfARAC",
        "AeACDw5gEQnPDQGwESANDwbwAAMPDjAB0Ab/BgfwAgoPBw8KBQ8N8BELDQsPBA0PAxAMDwQODwEQHgEQBQ8L8AENDA0PAg0PBEADDQ8OCA4PDQTw",
        "AwcPCQ8HCg8HQAUPCxACDw3wBQcPBw8MBQ8MAAj/AeAHDwcPCgIeAyAEHwRQCQ8NAvAAAw8HDw0BHgEACe8B4AgPCQ8GBw8KDg8OBSACHzABCi8J",
        "wAEOCA8OBw8JEA0Pyx8B0AwPBTAMHwcQAQUwDA8KAAUPDgLgCQ4NjA0IAAEgBx8QBA0H4AIPDoABwAHACh8eL/4BHx4fC9AEH2wNDw58Dg8G8AIE",
        "DwoPCw0PA/ARBQ8MDwsPBxAIDwoACw8EAAQPCSAFDwvwAQcPDQ8KDwhgAQovCgHwBAIPDA8MDwwgAQIABA8LEAIPDQABA/ACAQ8LDw0eAgAIHk0f",
        "Dk0ODwHQAg8LDwoMDwVABQ8OATAFHwPwAg0LDw0KDwUQCA8NmwwfAeADDwwPBx4CAQkfCBABDw4gBQ4PDggC4AoMDx4NARAN/wAB0AwPBSAIDw0P",
        "DAACDQ4CIAsPCRALDwngCb8JBQwgBh8QBg8OAdACDw6ACgPwCgr/DgvQBA8NYAUPC3ALDwbwAx4vB/ASAT8LEAQPDgIACA8GEBIgBQ8L8AECPwoQ",
        "AVAHLwTwBgwvDQEgBQ4FBA8LEAIPDQIdAfACCj8GkB8C8AcLPwhgCg8HIAEODwfwAwceHwggCA8IkAEf8AEMHw4PBiAEDQ8JAAEPDhAHHwkB8AEE",
        "PwMgDQ8BsA0PAdAMDwUQBQ8OAg4PAgAMDwsgCw8IEAMfAtARoAIODwcQBQ8OIAsPCdACDw5wCQ8OBPAJAgEgBg8NkAFQHwIQAQLQBA8NYAUPC3AL",
        "DwbwAwkvC/AUDB8MARAMDwYQBg8IYAUPC/ACDR8MEAMOBDAGHwoPDgLwBQcvAzAKDwcEDwsQAg8NAAwPCfACBS8JUAQBIB8CAAEJBPADBi8JcAIP",
        "DgEQCA8LQAHQAi8MMAgPCJABH/ABCC8JQAINDwgBDw0ACQ8NBPADAS8GMA0PAbANDwHQDA8FAAMODwUACg8GAAIfBRALDwggCQ8I8AwFHwIABQ8O",
        "IAIfAcACDw5gAQILDw4CUAQMDi8OBuAEH4ABDQRADg8D8AIEDw1gBQ8LcAsPBvADBB8OASABAgGwAQIB4AgfBCACCCAFDwpgBQ8L8AIKHwIQCg8O",
        "AxAEHwQACA8NAfAEBB8IMAEfAgQPCxACDw0AAx8D8AEBHw1gHgMQHwIABw8M8AMBHwwwCE4fLh8+HwrgDQ8OAjAIDwiQAR/wAQMfC2ABDA8GDw0H",
        "DwsB8AUMDw5ADQ8BsA0PAdAMDwUCDg8HEAUPChAIDwwQBggEIAMPDtC7DAsADA8JAAIVMAoPB8ACnwcACw8KUAxfB+ACHwJwCw8OATANDwTwAgQP",
        "DWAFDwtwCw8G8AQODwowBf8ABOAEHwRwBA8MBA9eHx4LoBEQBh8BABELDw0BAg4PBSALDwvwBQ4PBzAGDwsABA8LEAIPDRAJDwvwAgwPDFAEDw4B",
        "EB8CEA0PBfADDA8KMAj/AgrgCQ8NQAgPDawf0AEgDg8GAEEQAQwfDg8KUBGgIQAIDw4QEQAO/wAC0AwPBQQOCiACDw0QAQ4PBHAMDwXADr8NAAQf",
        "AWAEDw7AAh9dDg8HAAIfAkANDwQgEeABHwRgCh8FQAwPBfACBP8GBuAMDi0fDh0OCgX/AASwDi0fDh0LQAMPDQSvC6AIjwwBDQ8JCw8JMAEODwbw",
        "AA0OHR8ODQ4KAA0PBQAEDwsQAg8NEAEODwTADi0OHy0MEAkPCSAfAhAFDw3QAR4dDg8OHQ4MEUAODwJwAQKgDw4dDh8dHgAI78AEjwsG/wINoAWP",
        "CAAsqxwNAtAMDwUAA0AODwEQCA8LcAYPCsABQAsPAzABEA0PBnANDwOwAg8OoAkPB0ANDwLwBQ4PBVAKHwZQCw8G8AIEH2wNDw58Dg8G4AyfCgED",
        "AlEDHwMRAgMBsI8LQAIfEUAFDwsAAQKgCB0cHw0MDQsAAy8NUAUPDgHgDX8LBQ8NEAQPCxACDw0gCA8LwJ8MAAEODwMgHwIgDQ8FwAGfDGAKDwbw",
        "Ba8ACA8IkAEfwAQdHA4PDgwNCgYNXB98DQygBR0MDR8MHQcwAgYFQBYB8AIMDwVgDQ8FEAIffQ4fAfACCw8DYAe/CbACDw6gBQ8LQA0PAvAFDA8H",
        "MAEKHwZgCw8G8AIEDw1gBQ8LcAsPBuABMAcPChARMAEKAiAKDwnwAQEgDA8DEAECASABHwFQBQ8L8AMfAUAHHwRgDA8J4AEgCQ8HEAEMDwcQBA8L",
        "EAIPDSACHwOwASAFDwwgAQAGDw0wHwIgBg8L0AEgBQ8KIAFgBg8K8AUBIAQPDSABAAgPCJABH/ACCQ8GUAUIAQABDw4QAQkF8AQCDw5wBA8MQB8B",
        "8AIMDwVgCQgCIAyvDPADCw8DYAG/BLACDw6gAg8OQA0PAvAFCg8IMAwfBXAKDwfwAgQPDWAFDwtwCw8G8AQHDwpwBQ8NIAMfAvAEDA8DIApvAlAF",
        "DwvwAx8BUAwPBWAEHwLwAgkPByAIDQEQBA8LEAIPDTALDgXwAAUPDEANDwYwHwIgAR8C8AEFDwqgAw8N8AkEDw1ACA8IkAEf8AIJDwZQDQ8EAAEP",
        "DhAEDw4D8AMCDw4gESAEDwtADg8BIAECAbAMDwXACA8LYAECAbALDUwODw08HRAMDwZhEsACHwgEkA4PQA0PAvAFCQ8KMAMNBIAKDwjwAgQPDWAF",
        "DwtwCw8G8AQHDwpwCw8HMAwPCPAEDA8DIAoOTQ4EUAUPC/ADHwFQBb8J8AIJDwdwBA8LEAIPDTADAfABBQ8MMAUPDkAfAjALDwfwAQUPClAJDQwL",
        "CQgfAvAIBA8NQAgPDqwfAfABCQ8GQAYPCxABDw4gBw8NAfACAg8OIAj/BASwDA8FcAECBBAEDw3wBgvfDhAIDwnwBgNPCwYBUA0PATANDwLwBQgP",
        "C/AACQ8J8AIEH20OH30fBvAEBw8KYAMfATAGDw4B8AMMDwPwAgUPC/ADHwFgDA8ObQ4NAvACCQ8HcAUPCxADDw3wBwUPDDAKDwdAHwIwBw8J8AEF",
        "DwpAAQ5/DgsIBPAEBA8NQAnvAfABCQ8GMAIODwMQAQ8OMAsPCfACAg8OIAgdHA0PDkwfDRwdDgSwDc8gDg8C8AUCAUAMDwMwAQIQBA8N8AcEBwoO",
        "Lw4JAjANDwMxDQ8C8AUH/wQK8AIG/wYH8AQHDwtgDA8IQAEfBvADDQ8D8AIFDwzwAx8BYAUPDfAMCQ8HcAUPDBADDw7wBwUPDEAEAUAfAjACBPAC",
        "BQ8KUAIDBAUGBwkLDT8OCwHwAQQPDUARMAkPCVAB8AIJDwcwCw8JIAIPDjACHwPwAQIPDnAEDwtADg8B8AINrh8gCw8G8AwMDwNwAh8B8AoECQ4v",
        "CgEQDH8C8AUHD/4DC/ACAQLwBBHwBAgPC1AEDw4BUAwPC/ADDQ8E8AIGDwzwAx8CYAEODwTwCwkPCHAGDw0QBB/wBwYPDaABHwLwCAYPC+ABBAgM",
        "DwvwAgQPDqADHwHwCAoPBzAGDAEgAx9ACAkC8AECDw5wBA8LQB8B8A8BIAgPCvAMDQ8EgB8E8AwBBg0PCiANfwPwWQYKCWAEBWAV8AQODwXwAgYM",
        "C/ACAR8DcAoMBvALCQ0IcAMXEAIX8AcGHaACGwPwCAcOC/ADAwLwAgUesB4F8AgJDAeQAxsB8AgDHXAECgkwARoC8BMGDw3wDBwFgA0MBfAOAQcB",
        "IAHw//BdAvBsAQLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wcRHwQiHwEgEKAvAA",
        "ERITIgHAARoBYAYKBRAJCgNwGgLwABsE8AEbAvAHAyALCgXABQoB8AQBCy0MBZAB8AsNDwYAApABBwHAAQbgIQIB8AkCFwHwHQYeAfAOBh8QAgfw",
        "GwgNDPAOAh8DQAYEwBTwAAUfAQAGIAYB0ATwAQsPCRABCAHgAgWgAQ0PDQKAAQUICw0OnwjAHwFgCg8HEAwPBHAfAvAADQ8F8AEfAvAGBA8HAAYv",
        "DggCYAIIDh8I0AwJAyAEXwFgAQkOAfAKCw8UDwsDUAEHDg8IsAELDwXAB08OCPAHBR8BYAIeLw0H8A4FDw7wDwQPDgADDQ8GkAQMDg8ODATAAaAH",
        "DwywAfABAR8BAwwBAAMfCgGAAQkPDAHgBB8ACQ8FAAcPDggBkAEKDwTwAAoPCBAJDw4HwAYODwKgBh8NAlADCg7vDMC/BhAMvwHwAAz/BQHgAhgw",
        "CR8HAAMHDB8OCAEgAQk/CwbABS8MBgADBAIRDg8CQAEIDh8G0AwLCAYEAlALDwQJLwgwBA0fDgmwBB8OAbALbwPwBgQfcAVvBPAAAwgBkAQPDaAC",
        "CQfwAQQPDgABDA8OAoAMTw4BoAMOB5AHDwugBw4F8AEfAQ4PCQAEDR8NBGACDB8OBOADDw4ACw8OAQkOHw0FcAQOHwzwAAkPBwABCA4fDQOAAQsv",
        "B7AFDg8MQAdPCgUDESAREgQFwA4PfA4PBhALDw18HwHwAAsPDv0BHwHgAw8OQAcfBSADCh8NBAEHDh8LBQHgAgcLLw0HASANDwMgAQgOHwwE0AJf",
        "DgwKBwUCCg8EAAIKHwwCAAgfDQcB0AYfCrAEAwIBAAIODwXwBgMfcAIDARABDQ8H4AENDw4HAXAEDw2AAgovA/AAAw8NEAEODwqADg8GAAEMDwWQ",
        "AQ0fDAJwBg8LgAMNHw4C8AAfAAUfAxAHDh8GQAQOHwoC8AADDw4AAg4PCAABBw4fCgFACC8IAfAACQ8HIAEIDh8HYAMNHwsD0AUfBxABDB8KAwsP",
        "BvAKDg8BYAoPBhALDwRwHwHwAAsPBfABHwHgAg8OMAcICQ8OAjADDB8OHwoD8AUBBQsfDgYQDQ8DAAIIDh8LBPAAARUHDA8dbwoFAgADDQ8ODB8J",
        "AfABCh8C8AEMDwbwBgMf0AoPB+ADCy8OBWAEDw1gAQk/DATwAAMPDSAFHwJwDg8EEAcPCKAFDR8OBWAGDwtwCC8OB/ABHxALDwsgAgwfByAEDg8O",
        "BfACAw8OEAcPDgEQAQkfDQIgCR8MA/ACCQ8HQAIMHwpABA4PDgbwAQkfAgALDw0EEAsPBvAKDg8BYAoPBhALDwRwHwHwAAsPBfABHwHgAQ8OMA0P",
        "AwgPDFALLwTwAgJgAwkfCQANDwMFLwkD8AYIDwcQAgQHCQ4vChABCh8NBPADAQ4PCfABDA8G8AYDH9AKDwfwAQIJDh8LAkAEDw1QBQ0fDggC8AID",
        "Dw0wDQ8JcA4PBBAFDwqwAQgvCFAGDwtQAQsfDggB8AIfEAMfAzALHwcAAw4PDQLwAwMPDiANDwgwBh8OAwAKHwnwBAkPB2AIHwsgBB8NAvADDA8J",
        "Cg8NAiALDwbwCg4PAWAKDwYQCw8EcB8B8AALDw38AR8B4AF/AgAMDwcwCg8ODA8MAfABDA4HAVADCgQADQ8DAQwHAVAFCwrgCA8HUAoPJiAKHw4D",
        "8AQIHwHwAAwPBvAGAx/QCg8H8AMBCR8OBTAEDw0wAQofDgcB8AQDDw0wBg8OcA4PBBADDwvQAwwfCwEwBg8LQAINHwkB8AQfIAsPCEALHwYNDw0C",
        "8AQDDw4gBg8OQAQODw4MHwbwBQkPB3AFHwoAAw4PDAHwBAQvDQEwCw8G8AoODwFgCg8GEAsPBHAfAfAAC/8FAeABHz0fAgADDw4BAAELDwwCAAkP",
        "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",
        "IAUPDvABLv0ILvAmDj8eDQ8OCQcGBAIBDQ8HQAcPB+ABDw4wDQ8CDf8DBLABAgFACg8EUAkPBUABAgGwBQ4NDA4PDVwODw3MDQ4F8AAGDw3gDA8G",
        "8AIFDg8JAx/QCg8H8AIIA4AEDw7wDAEeAw8NAAgPDBAJDwhQDg8E8AD/DtAGDwUODwACHgIIDwkQDg8CMAIfAfAACg8DDw4ABA8NAQALDwUIDwlQ",
        "Ah8C4AIPCggPBwIODwMKBhAeATAODwPwUwFNDo8GBw8MQAcPB+ABfwIRIAcPB6ARsAT/CgSwBf8OBfAABg8O4AwPBvADAw4PDB/QCg8H8AEKHwsD",
        "YAQPDvANCA8HDw0DDw4CEAgPCVAODwTwAAIBQAEDMAYPCyANDwhgAtABDgkNDwALDwcABw8KAAMPDVAMDwXwAAQPBw8OAQ0PAxAJDwYNDwNgCw8I",
        "8AALDggPBwwPBwgPDgEEDwlACg8I8AQR8AIR8AUJDfwADQjwCAQPDAUGBwkLBQIfATAHDwfgAR89HwJABg8J8AkDDAtKDQ8LWg0PDEoLDASwEfAM",
        "EfAABR/gDA8G8AQDDS/QCg8H8AEDCi8HUAUPDiAFCx4fHg0MA+ABDgsPDg0PBSAIDwlQDg8E8AcHDwggBg8LIAQfAvAGCg0MDwcPCxAGDwsABg8K",
        "UAcPCvABDQsPDgoPByAIDwsPDXAFDw7wAAUPCw8ODwsAAQ4PCQoPBEAGDwzwBAn/BAvwBQn/AgjwCAMPC2ANDwQwBw8H4AEPDjANDwJABA8K8BEK",
        "DwRQCQ8F8DQEHwHQDA8G8AUCDh/eHwjwAwILHwtAAxcQAp8E8AAKPwcwBw8KUA4PBPAHDQ8GIAYPCzAKDwvwBgQPDh8NARAFDwwACQ8HUAIPDgHw",
        "AAc/CjAGLwkgDW8F8AAOLw0BEAUfHlADH/AECA8O/AANDwrwBQkPB9AJDwfwCAMPC2ALDwUwBw8H4AEPDjANDwIADgwbDA8Oiwwd4CEgCg8EUAkP",
        "BTAR8AIDC/oDGwXwBAT/AwbwBgT/AgjwBQgfCIADHwMBEAECBAYC8AAFLwpABg8KUA4PBPAGBg8NMAYPCzACDg8E8AYOHw4DIAXvBfAAAi8MQAUP",
        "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",
        "H/ANAR8BcAsPBRADDw3wBx8CcAIIDi8NAfAHCQ8HIAgPCwwPCRAEDwvwCQ0PAzANDwEwAw8MQAEPDfAACA8IIAMPDBAKjwYQDg8CsAgPCwADAYAC",
        "Dw2QAQLgBA8MMAkPBjABDw1ABQ8L8AYMDwUwAgwfBhABDB8H8AAHDw1ABA8MMAgfCCACDR8G8AIHHw4DUAsPB4AGDwvgAR8D8AADHwHgBh9OHwSw",
        "BA8O8AwKDw2gAw8O8Asf8A0BHwFwCw8FEAMPDfAHHwJAAQYLLwwIHwXwBwkPByABDh8KIAQPC/AJDQ8DMA0PATADDwxAAQ8O8AAIDwggAw8MEAkP",
        "C0oMDwYQDg8CsAQPDgH/CgHQBA8MMAkPBjABDw1ABQ8L4AJQDA8FQAEMHwQACx8F8AEBHwMwAg8OQAcfBgABDA8OBPAEBA4PDgJACw8HgAQPDeAB",
        "HwPwAAMfAeAGjwOwBA8O8AEGBwJwAg4PBZADDw7wCx+QAfACAR8BAAFQCw8FEAMPDUABEuAfAjAKLw4JAxAEDw4D8AYJDwcwCQ8NASAEDwvwCQ0P",
        "AzAODwEwAw8MQAIf8AAIDwggAw8MEAkPBEAFDwYQDg8CsAEfAgyrDw6rDQHQBA8MMAn/AAvgCw4HASAMDwVQAQwPDgkfBfADDA8HQB8BQAcfBQsP",
        "DgTwBgQODwxACw8HgAMPDuABHwPwAAMfAeAGDwpADQ8DsAQPDvABDQ8FQAEWAAcPDJADDw7QAhAHD34fjh8B8AEBHwEADA9OHwUQA48K4B8CMAMO",
        "DwhQBw8N8AYJDwcwAw8NMAQPDkwNDgTwAQ0PAzAYATADDwxAAhnwAAgPCCADDwwQCQ8EQAUPBhAODwLADA8EoAIPDfALBA8MMAkPDDoLDw5KDA8L",
        "0AIvDgkCAAwPBWACDi8H8AQHDwpADg8CUAk/BfAIBB8IMAsPB4ACDw3gAR8D8AADHwHgBg8KQA0PA7AEDw7wAQwPBUACHwABHwKAAw8OwAUPBwAH",
        "/wYB8AEBHwEADH8FEAOPCuAfAkAFDw4CUAwPBfAFCQ8HQA0PAyAEjwTwAQ0PA6ADDwzwCAgPCCADDwwQCA8EQAUPBhAODwLACg8GAAECAWACDw2A",
        "EfAABA8MMAkPBjABDw1ABQ8L4AhPCg0PBXAGHwvwBQMPDUANDwNgDB8H8AoJDw4BIAsPB4ABBPAAAR8D8AADHwHgBg8KQA0PA1AECgEgBA8O8AEM",
        "D24fEAwPBoADDw7ACx8IEXAfgAEC8AIBHwEAAVALDwUQAw8NUBHgHwJQCg8LUAQPDPAFCQ8HQAkPByAEDwtQEfABDQ8DEAUPDl0OH20ODwXQCA8I",
        "IAMPDBAJDwtKDA8GEA4PAsAIDwgABf8GCPAABA8MMAkPBjABDw1ABQ8L4AMPDgQLPwVwCR8N8AUBHwEwDQ8DYAwfBfAKAQ0PCCALDwfwCwEfA/AA",
        "Ax8B4AYPCkANDwNQCw8KIAQPDvABDJ8QBw8JgAMPDtAHHweAH/AKCwYRHwFwCw8FEAMPDfACAQMgHwIQAgEQAQ4PBlANDwQgEaAFARAJDwdABw8L",
        "IAQPC/AJDQ8DEAX/BAWQAQ0GAAgPCCADDwwQCY8HEA4PAsAHDwkABAwLagsPDnoLDAfAAxAEDwwwCQ8GMAEPDUAFDwvgAw8OEAMLHwVgAj8G8AUN",
        "DwMwDA8EUAUvDfALBg8OARALDwfwCwEfA/AAAx8B4AYPCkANDwNABB8EIAQPDvABDA8FQAIfEAUPC4ADDw7gBR8FcB+wAbADHw4JHwFwCw8FEAMP",
        "DfACBg8MBwEfAhAN/wQGoA8OCAIJDwdAAgQwBA8L8AQCDAcCAA0PAxABAmADDwxgAQIBkAUfDg0PCCADDwwQASAHDwUgARAODwLABg8LoAIPDfAH",
        "Aw8KFA8MMAkPDUsPDksMDwvgAw8OMAwPBWAKDwoJDw3wBQoPBTAMDwRQDQ8HDg8G8AsNDwgQCw8H8AsBHwPwAAMfAeAGDwpADQ8DQAwPCzAEDw7w",
        "AQwPBUACHxACzw7wAAYffh+uDwiwAgoOPwNwCw8FEAMPDfACCV8CEA0OPQ4frQ4GkAM/Dg8HoAQPC/AEBS8MDg8DEAEMCFADDwzwBAMJDi8LARAD",
        "DwxQBw8FUA4PAsAEDwygAg8N8AcHLw0PDBAHCwz/AAwHC8ADDw4wDA8FUAQPDhIfBPAECA8GMAsPBUAHDw0ABw8N8AsHDw4QCw8H8AsBHwPwAAMf",
        "AeAGDwpADQ8DMAUfAzAEDw7wAQwPBUACHyAfjQ4PDvABCv8HCOAECy8JAlALDwUQAw8N8AMCBwwvDAVgAh8D8AcBBQsvDAQAAw59Dw5tDg2gAwkM",
        "PwoDAAYfBkADDwzwBwUNHw4GAAMPDFAHDwVQDg8CwAMPDRAEP04fCwoJCAYFAwHwAAMIDh8OBQIvCQEwARNQBQ4fCbADDw4wDA8FUAwPCBALDwnw",
        "BAcPCDALDwVADg8GAAEODwPwCgEfAwALDwfwCwEfA/AAAx8B4AYPCkANDwMgAg4PCUAEDw7wAQwPBUACHyAODwJwAw8O8AEBDg8FQAEfoAEC8AAB",
        "Hw4PDlALDwUQAw8NUAHgAz8MA1AJDwvwCgILLwwH/wMN0AEGDi8LAQYfAzADDwxQAQIB4AgPDh8KAw8MAAo7DQ8MOwkADg8CwAMPDhAJCzo7DA0O",
        "bwwB8AEILwsFCR8MAyACDw4wAQofDggCsAMPDjAMDwUBCCADDw4BEAYPDvAEBg8JMAsPBTAFDw0gCQ8J8AsLDwgACw8H8AsBHwTxAAQfAeAGDwpA",
        "DQ8DIAsPDQFABA8O8AEMDwVAAh8gDQ8DcAMPDvACCA8NQAEfAfAMAR8CCA0EHi0fBRADH14M8AAfCA4PB1ADHwTwCgkPCwwfAwHwAAEC8AANDwkM",
        "DwIACP8BB+AIDwgEDAoDDwwADa8LAA4PAsACDw7wAAECBAYJDATwAgQPDg0PDQADDA8OBRABDw0gBA0PDgcB0AMPDjAMDwYMDwUQCA8JIAEfA/AD",
        "BQ8KMAsPBhUQCw8FIAQPDvALBw8LAAsPB/ALAf8GAeAGDwpADQ8DEAYfA1AEDw7wAQwPBUACHyAMDwRwAw8O8AICDw4CMAIfAvAMAR8BAAEEbwUQ",
        "A38M8AAfAgAXAVAGA5AR4AkPBwAFDQLwEw0PAwADARAMDw7MDQbgCA8IEAIDDwwAAjAHDwUgAQIADg8CwAEfAAMBIAoLAhADCAEgBAwHMAIF4AQP",
        "DAAGCyAGHwUAAQ8NEAUfCQHwAAMPDjAMDwUMDw4BAA4PAjAMDwfwAwQfPh8KDw4RDw5ADg8D4AIDEmEFDw4BCw8HgQIDAuAB/wYB4AaPAxAHDwdg",
        "BA8O8AEMDwVAAh8gCw8FcAMPDvADBFABFAHwDAEfARARMAsPBRADDw1QAfAAHwIQCv8EBuAJDwdAAcAR8AINDwNAAg8OAvANCA8IIAMPDFAHDwVQ",
        "Dg8CwAEfBA4NAhALDwIQCw8NBBAEDwggCB8D0AQPDBABMAQODwQBDw0ABQ8OBfACAw8OMAwPBQMfCQUPC0AJDwrwAwN/Bw0PCQUPCkALDwfgBv8M",
        "B+ABHwPwAAMfAeAGH00fAyACcAQPDvABDA8FQAIfIAsPBnADDw7wAAQd/AId8AMBHwFwCw8FEAMPDfAHHwIQCg6dDg8OTQ4G4AkPB0DvCPACDQ8D",
        "UAoPB3AEBfADCA8IIAMPDFAIDwZQDg8C0B8BBh4DAAsPEQsDBQ0PBwADDwgAAgwPDAXgBA8McAIeBA8MBQ8NAvADAw8OMAwPBQAHHwwPBUAGDw3w",
        "AwMPDVABBB8MDwZACA8K4Ab/DAfgAR8D8AADHwHgBg8KQA0PA7AEDw7wAQyfIAoPB3ADDw7wAAP/BQ7wAwEfAXALDwUQAw8N8AcfAmABCQQwBQ8M",
        "8AYJDwdAHwybDg8H8AINDwNQAgVwBA8OAvACCA8IIAMPDOAODwLQHwEAAg0OAgoPBA0PBgABCQ8IAw8IAw4NBfABBA8MIAFAAx4PDg8MAUABAsAD",
        "Dw4wDA8FEAwvAUAEH/ADAg8NcAkvAUAEDw3gAQIBgAsPB7ABAgHgAR8D8AADHwHgBg8KQA0PAxGQBA8OEBHADA8OTQ4fIAoPng8O8AADDw3wAQMP",
        "DfADAR8BcAsPBRADDw3wBx8CYAUPDEALDwbwBQkPB0AfoAkPB/ACDQ8DUAYPCiABDgkQCQ8K8AIIDwggBP8DA9AfARABHAofCwIwBg8IDwkOCwHw",
        "AgQPDCAO/wMOwAMPDjAMDwUQBB8LUAIfAfACAg8OcAIfDFACH/ALCg8J8A4BHwPwAAMfAeAGDwpADQ8DBv8CBLAMDwVAAh8gCr8O8AADDw3wAQMP",
        "DfAAAgEAAR8BAAFQCw8FEAMPDfACIRAfAgARMAsPBkADDw7wAQIBEAkPBxARAB+gCQ8H8AINDwNQDA8GIAYPDBABDg8E0AEQCA8IABEEDTwfPA0P",
        "DjwNA9AfIQABDR8GEAEAAgEABS8KEBGwAQMBAAQPDAABAwwaCQ4PCgkKDw4ZDQ8MGQoLDcADDw4wDA8FIAwPCFABHwPwAgIPDoAKDwlgHwLwCggP",
        "C/AOAR8D8AADHwHgBg8KQA0PAwb/AgSwDA8FQAIfIAoPB3ADDw7wAAMPDfABAw8N4AF/CwFACw8FEAMPDUAhkASPCCAEDw5gCw8G4AKfBAAfoAkP",
        "B8AEDy4fLgsQBA8OASAKDwcgBg8NwAJ/CEADDw4wAg8OAfADHwELnwGvDLADfwogAg8MEAEPDRADDw0B8AEDDw4wDA8FIAYPDWAfBAABArACAQAC",
        "Dw5QAQIAAw8NYA4PBAAB8AgHDwzwDgEfA/AAAx8B4AYPCkANDwMBAgGABA8OEAECAbAMDwVAAh8gCg8HcAMPDvAAAx/9Ag8N4AEOLR8dCwkfLh8F",
        "EAOPBpAEDw4dHw4NDgggCQ8GYAUPDeACHw4NDg8ODR4EAO8HwASPCxANDwcgAh8BMA0PBrACDg0MDg8OHQhACQ8JQAoPB/ADHwEHCSgNDwkIGQEI",
        "JwkPCycIB7ADDw4NDh8NDgkgCA8HEAEPDSAJDwjwAQMPDjAMDwUgAe8BkALPDhANzwPwBwYPDfAOAR8D8AADHwHgBg8KQA0PA7AEDw7wAQwPBUAC",
        "HyAKDwdwAw8O8AAD/wUN8AMBHwEQCW8FEAOPBqABIB8CIAIBEARwAQYCEBGwASAJDwdAH6sNDwfAESANDwMQAQAGDwwwCQ8IQAYPDfAACA8IYAEO",
        "DwNABA8N8AMfAUAMDwJwBA8J8AUEDwxAAR4BEAEPDSACHwLwAAMPDjAMDwUwCt8BkAIPHi0eLS4QCB99Hg8D8AcFDw3wDgEfA/AAAx8B4AYPCkAN",
        "DwOwBA8O8AEMDwVAAh8gCg8HcAMPDvAAAw8N8AEDDw3wAwEfARARMAsPBRADDw1QEeAfAiAL/wIJ8AAJDwdAH6AJDwfwAg0PA0ADAjAJDgFAAQ4P",
        "BeAIDwggAgEQBg8LYA0PBBABAtAfAkAFBgFwAgcE8AUEDwxABAwIIAEPDTAKDwrwAAMPDjAMDwUwBg8NoAKwAUAIDQRgAw8N8BMFDw7wDgEfA/AA",
        "Ax8B4AYPCkANDwSwBA8O8AEMDwVAAh8gCg8HcAMPDvAAAw8N8AEDDw3wAwEfAXAMDwUQBA8N8AcfAiALDl0OH20OCfAACQ8HQB+gCQ8H8AINDwMg",
        "Bg0MCgkHBgQDAWAGBfAACA8IEAH/BQLAHw38Bw0OAtAEDwwgBAkIFwYEAwIPDTADCQTwAAQfMAwPBTACHwLwDQ0PCHAODwLwBwEEEmEFDw6REgMB",
        "8AABHwTxAAQfAeAHH04fBLAEDw7wAQwfXh8gCg8HcAMPDvAAAw8N8AEDDw3wAwIfAXAMDwUQBA8N8AcfAqAMDwfwCQkPB0AfrA4PB/ACDQ8DIA2P",
        "DQsIBQLwBAkPCBABDQxrDQ8OawwNArAB/wwC0AUPDCALnwwKBwUC8AIDGQEgDA8FQA0PBvAMAh8DcAsPBvAHAv8KBPAAAf8GAeAHjwSwBA8O8AEN",
        "nyALvw7wAAMf/QEODw3wAwIfAXAMDwUQBA8O8AcfApAGDw3wCgoPB0DvCPACDQ8DIBIDBAUGBwkMDk8OCwcE8AAJDwmwDA8H8AcCAZADDw4CkAEC",
        "4AUPDSAUFRYHCAoMDk8ODAgD8AUMDwVACg8J8AwJDwyACA8K8AcC/woE8AAD/wYC4BFgAcAFDw7wAQGAAiALD64P8AAE/wUO8AMDHwJwDQ8GEAUP",
        "DvAGAR8DgAIODwPwCgsPCEABwBHwAg4PBMACBAYJDC8L8AAKDwmgCA8M8BQLDwfwDAYPDdABAgQHCg4PDgLwBQ0PBkAIDw3wCwEfBIAFDw7wCAIB",
        "8AYBAgHwAQHwBAHwFwYf8A8B8A0BAvADAQLwAwMbAnAJCgUQBBnwBgIbA4ABF/ALBwkG8BcdBfACAQcLAfAACAsIoAMKAvATAQsN8A0FGvAEFPAG",
        "GgVABg8OAfAKAgkLkAMNCwHwcAMXAfD/8CUB8EQR8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8E8R0BHw//AXCw0H8AQBHgLwJwHwGwHQIfBkHwOwAx8BsAIOLw0GQBcCoAUHBcAIDg8ODAXwIAgLBaAHCwfwBgcbDAsKBfAKCw8eCwMQ",
        "BQ0JBQHQBwnwKANgAgkMDj8ODQwKBfAHDA8HMAIB0AIfAcAEUAEJDQ5fDg0KBvAEBggAAQkDMAEJDB0uHQwJBEAD0A4vDglwBQ5PDgnwAgQvDQcQ",
        "AwHwAgESoAYfDgwEEAkFYAgPDYAKsAgfDg0HQA4PA7ADDw7ABF8BMA4PBaAKDwrADE8BYAYLDQ5fDg0MCAHABS8ODANACg8HoAoPCPAGDV8D8AlP",
        "DQABDS8OCQOQAgsfBbAFDh8OCwIQAgHwAQECAZABCg8EQAEOvwdACwbgCw8GMA7/AgGwCQ8JQAovDi0ePwgwBgsCoAMPDgEKDw0wC78EIAMPCgGg",
        "Al8FYAh/BvABB08DAP8GCaAJPwwACA8NYAYPDHAHDwsBkAtPAzAN/wAOwAQGAwEFHwMwDQ8FoAoPCcAEAgEDHwNQCN8MwAhPC0AKH64fCPAFAQMC",
        "AQABDA8F8AkCAQAEHxAEBwsOLwwDYAYOHwsCsAhPChAO/wQHoAsPDQEwAx8GAgEQEQIECg8OMAMfBNALDwYwDg/uH8AGHwUwDA8GcAIJDw4gAQ4P",
        "B7ANDwcCDg8HIA0PBwIwAQIEDA8LIAsPDbABAwEAAQ0PCGAWBAIBAAEMDwnwAQIBAAENDwUA/wYJoAIBAAQPDgAEHwZQBg8MYAEODwygAgEAAQ0P",
        "BTAN/wAN8AIfAzAM7wjwAQ4PA1ALDwkCcAEEDg8EsAIBEAcPDkAJ7wfwCwoPBvAMAR9AAQULLwoBIAILHw4G0AIBEAgPDBAOD34fbh8HoAIODwcw",
        "Aw8OgAEfAiAJDwzgCw8GMA0PA8ACH9AIDw4BIAwPBIABHwIQCQ8MwAcPDQAGHwIQDQ8DcAQPDhAFHwTwAQsPCNAKDwnwBQsPBQACMAYPC3AKDwcQ",
        "EdADDw4QCg8MUAUPC2AGHwTgCw8FMA0PAzAEDwxAAw8N8AIODwMwDO8I8AEODwNQDA8DoAkPB/AABA8OQAkPB6AKDwfwCwoPBvAMAR9wAwsfDQMB",
        "CC8KAvADBQ8MEAFwBQ8LcBGwBw8OASADDw6QDQ8EEAIfBeALDwYwDQ8DEAGQAh/gDA8HIAwPBFAFIA0MAgAEDw4CwAEODwQACw8JEA0PAzADBxAB",
        "HxENDwnwAgsPCNAKDwnwBQsPBVAEDw1wCQ8J8AIDDw4QAx8CQAUPC2AMDwvwAAsPBTANDwMwBA8MQAMPDfACDg8DMAwPBaAKDwjwAQ4PA1AMDwKg",
        "Bg8K8AAEDw5ACQ8HoAoPB7ADDg28Dg8NrA0OBNABH5AFDh8NHw0E8AUFDwygBQ8L8AcNDwYgAw8OkAsPBhAJDwvwAAsPBjANDwMCCwqQAh/gBA8O",
        "ARAMDwQwAQsPCBACEAIODwXgCQ8IAAQfAQANDwMgAQ0PBhAKBAAKDw0B8AILDwjQCg8J8AULDwVQAh9wCA8K8AIDDw4gDQ8GQAUPC1ACHwTwAAsP",
        "BTANDwMwBA8MQAMPDfACDg8DMAwPBaAKDwjwAQ4PA1AMDwKgBQ8M8AAEDw5ACQ8HoAoPB7AD/w4E0AEfoAUvDgfwBwUPDKAFDwvwBwcPDCADDw6Q",
        "CAYBAAMfA/AACw8GMA0PAwUfBoACH/AADA8GEA0PBCAEDQ8MAjABDQ8I8AAFDwwQDA8HAA0PBCAJDw4BMAYPDgLwAwsPCNAKDwnwBQsPBWAfAmAH",
        "DwvwAgMPDiAIDwpABQ8LUAcPDvABCw8FMA0PAzAEDwxAAw8N8AIODwMwDA8FoAoPCPABDg8DUAwPAiALDQRABA0G8AAEDw5ACQ8HoAoPB8ABwAoP",
        "BrAR0AEfgAMLPw4C8AcFDwygBQ8L8AcBDg8CEAQPDlAEAlAMDwjwAQsPBjANDwMACB8DQAsFAAIf8AAGDgYQDg8FAAIKHwhQAwwK8AEBHxAHDwwA",
        "Dg8EEAcfAzAEHwXwBAsPCNAKDwnwBQsPBWAODwNgBg8M8AIDDw4gBA8NQAUPC1ALDwjwAQsPBTANDwMwBA8MQAMPDfACDg8DMAwPBaAKDwjwAQ4P",
        "A1AMDwIgCw8DAAocCQLwAgQPDkAJDwegCg8H8AsKDwbwDAEfYAQLLwkCCw8MAfAGBQ8MoAUPC/AICg8HEAQPDkAFDwwBMAgPDQHwAQsPBjANDwMQ",
        "Cg8NASAFHxIfwAEJABEgFQIACQ8LA/AMDQ8DAAIIAQAKCwQABR8EQAEJB/AFCw8I0AoPCfAFCw8FYAwPBWAFDw3wAgMPDiABHwEwBQ8LQAEfBPAB",
        "Cw8FMA0PAzAEDwxAAw8N8AIODwMwDA8FoAoPCPABDg8DUAwPAiALDwMBPwjwAgQPDkAJDwegCg8H0AMMqw4PDJsM8AEBH0AEDB8OCQIQAQ4PCPAG",
        "BQ8MMAIBQAUPC1ABAvAABg4HEAUfMAcfCwEgAQ4PA/ACCw8GMA0PAyAMDwkQAQ0PCQACH7ABDg8FkAMQBgoBUAcNDgfgCg8GAANgAQoEoALwAgsP",
        "CNAKDwnwBQsPBWAKDwdgBA8O8AIDDw4wDQ8EMAUPC0AEHwHwAQsPBTANDwMwBA8MQAMPDfACDg8DMAwPBaAKDwjwAQ4PA1AMDwIgCw8DAQIABA8M",
        "8AIEDw5ACQ8HoAoPB9AE/wrwAQEfQAMfCQFABR8C8AUFDwwwDv8AC/AAATADGAEAAgsfCFABBPADCw8GMA0PAyACHwMACQ8NAQACH8AKDwywAg4P",
        "DAEwCz8D0AgPCAYPDAMgBC8OCgFwCQ4CsAIwCw8I0AoPCfAFCw8FYAkPCWACH+AGEAMPDjALDwYwBQ8LQAcPDNAJBBALDwUwDQ8DMAQPDEADDw3A",
        "AwIgDg8DMAwPBaAKDwiwAgsEEA4PA1AMDwIgCw8DIAEPDtAFARAEDw5ACQ8HoAoPB9ARoAoPBoABAsAEDAcCAR9QCQ8KYAsPCfAFBQ8MMA4PXh9e",
        "DwvwCQYODw4F8AwLDwYwDQ8DMAcPDAQfBBACH8ADHwMQAgFgAQQNDw0CEAoPDgUGDwnQBg8KBw4PDgYQBw8dHwhQAQsfBqACDwwIBAELDwjQCg8J",
        "8AABDgsGAgsPBWAHDwpgAR8BwAMPDgkGDw4wCQ8IMAUPC0AJDwnABB8OCA0PBTANDwMwBA8MQAMPDcAKDwsFAA4PAzAMDwWgCg8IsAYfDQcODwNQ",
        "DA8CIAsPAzAOD8ABDw4IAgQPDkAKDwegCg8H8AsKDwbwCAcvDR9QAQ4PA1AEDw4B8AANCwYCBQ8MMAFQBQ8LYAHwCQUPCgHwDQsPBjANDwNADQ8O",
        "DwggAh/QDA8HEAmPBgIMDw0BBQ8OAxAe0AQPCwABCR8IQAcPCUACDA8OBbAFTw4PCNAKDwnwAANfCgRQBQ8McB8DwAUOPw4BIAgPCjAFDwtADA8G",
        "wAQLDj8IASAN/wANwA0vDR8DMAwPBaAKDwiwBQtPBwEQCwkDDA8CIAsPAzANDwGwAw4vCw8OQArvCPAABjsqGQgNDwkFBAIB8AQECQw/DQcCMAcP",
        "C2ANDwbgAj8ODwygBg8M8BIC8A8LDwYwDQ8DQAUfDDACH9AHDwsQCA8MSgwPBgABDA8MDg8FIAsPAsADDwwgBA4PCTAGDwkwBx8MAsACBggKDj8M",
        "BwKgCg8J8AABBQcLDj8OBzADDw5wDg8E4AMIDR8OCAIABg8LMAUPC0AODwPwAAQJDh8OCAIADQ9eH14PDdADCA4vCwMgDO8I0AEGDC8OCAJPBgEQ",
        "Cw8DMAwPAtAFCy8OAjALD84PCfAAC/8BDg0LCAYE8AEBBk8HIAEODwNQCA8K4AEFCAsOLwsFAXAGDwzwCQv+BA8CwAEJChALDwYwDQ8DQAUfBjAC",
        "H9ADDw4QCA8FQAcPBhABDB8KMAgNAsACDw0wAw4PByAGDwkgCw8OB/AEAwxPDAWACg8J8AUMDwoLDwswAh9wDQ8F8AEDTxUPDDAFDwswAR8B8AIL",
        "Dw0fDAANDwMwBA8MQAMPDfABBD8MBAAM7wjwAQ4PDR8IBwoNLw4KBgwPAzAMDwPwAAIKLwgBAAQI8BATEjMkBQYHCAkKDA0/CfACAR8ECQ4JMAgP",
        "ClAFDw0wAeAHPw4DYAcPDfAJCv8FAdAeEAsPBjANDwMwAw4fCzACH+AfAQAIDwVABw8GIAMfBzADAdABDw5AAwkBIAYPCSADCgLwBgsPCAUJDg8K",
        "gAoPCfAFCw8FAAEDAAIBEB8CYAwPBvABAw8OAQcOBgQPDDAFDwswAg8O8AMLDwUBCAsADQ8DMAQPDEADDw3wAg4PCQwPCwAMDwWgCg8I8AEODwME",
        "CwcgDA8MTwgCIAsPA/ABBB8ODw4FDg8MAvAiAwYI8AMBHyALDz4fbh8uDwvgBQ8MBAoOBAACAcAR8AEJDwnwAAMf4AsPAgALDwYwDQ8DIAENDwof",
        "AiACH+ANDwMACA8FQAcPBiAJHw4C8AQfIAcKWQwPDVkKC/AECw8IIAUGgAoPCfAFCw8FIAH/AAfwAQMPDhABAgMPDTAFDwswBA8N8AMLDwUwDQ8D",
        "MAQPDEADDw3wAg4PAwAEBwAMDwWgCg8I8AEODwMQASAMDwIBBgoOLw0IAwsPBPABBA8OAQkPBQkfDgQwAwweDw4LA/ACBgr5AwfwAwEfIAn/BAvg",
        "BQ8MECH/AATwAQkPCfAAAx/gBw8GAAsPBjANDwMgCw8MAQoPByACH+ALDwQACY8GIA4PCA8M8AQfARAJ/wEO8AQLDwjQCg8J8AULDwUgAf8ACPAB",
        "Aw8OMAMPDjAFDwswBQ8L8AMLDwUwDQ8DMAQPDEADDw3wAg4PAzAMDwWgCg8I8AEODwNQDA8CIAsPCg1PBPABBA8OEAMCAAMMDw4CIAZfDfACCf8E",
        "CvADAR8gAgEwAw8OoAEC4AUPDEAfvR8D8AEJDwnwAAMf4AQPCQALDwYwDQ8DEAgPDgIABg8LIAIf4AoPBgAHigUQBA8LAAwPBfADDg8BEAkPB8AB",
        "Dw7wBAsPCNAKDwnwBQsPBTABIAoPB2AJDwnwAQMPDjACDw4wBQ8LMAYPCvADCw8FMA0PAzAEDwxAAw8N8AIODwMwDA8FoAoPCPABDg8DIAgQDA8D",
        "IAsPAwACBwsfBfABBA8OUAENDw0BEAUGAwIBBR8D8AEIDwfwAAYPCfADAR8wETANDwXwCwUPDEAfAqAODwLwAQkPCfAAAx/gAg8LAAsPBgABEA0P",
        "AwAEHwQQAR8BEAIf4AkPBtAJDwcABA8M8AMODwIQCQ8HwAEPDvAECw8I0AoPCfAFCw8FcAgPCWAHDwvwAQMPDjACDw4wBQ8LMAcPCfADCw8FMA0P",
        "AzAEDwxAAw8N8AIODwMwDA8FoAoPCPABDg8DEAsPCAANDwMgCw8DMAEHBPABBA8OYAIODwlwDA8H8AEIDwfwAAYPCfADAR8wHwIgCA8LcAEeAeAF",
        "DwxAHwKgDg8C8AEJDwnwAAMf8AAPDAALDwYACg0ADQ8EAAUPBjALDwUQAh8B0AgPB9AMDwMQCw8E8AIODwIQCQ8LyAkPDvAECw8I0AoPCfAFCw8F",
        "cAYPC2AGDwzwAQMPDjACHzAFDwswCA8I8AMLDwUwDQ8DMAQPDEADDw3wAg4PAzAMDwWgCg8I8AEODwMQBh8CBwgDIAsPA/AIBA8OcAUPDgFgCA8J",
        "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",
        "8AMEDB8OBQALDweQDA8H8AULDwdgBw8KcAcPCfADBw8IUAkPB5AHDwnwCgUf8AwIHxQHCg1PDIAKDwrQCg8JIAoPBRADCQ4vAwAGDwoAAhABCg8J",
        "8AAIHwwBkAsPCPAKDg8DgAMPDPAEAQ0PDQIgBA8LkAEKHw4E8AIIDwsgDQ8DAAEODwRABQ4PDgPwAwUPDKAFDw3wCQUPDXAGHwZADg8C8AIGDwkg",
        "Cg8HIAMPCQEAAg0PCxADHwjAAgVQAR8DgAgPC/AFBQ4fCQwPB5AIDwrwBQsPB2AHDwpwBw8J8AMHDwhQCQ8HkAcPCfAKBR/wDQoPDQEgAQUJHweA",
        "Bw8M0AUPDCAKDwUwAQ0PCBAGDwpABQ8L8AEGHwiQCw8I8AoMDwUAAxFAAw8MUAECAwGgBh8NARAEDwswBGAFDh8G8AEBDg8EEA0PAwAKDwhgAw0P",
        "DgTwAgUPDKAFDw3wCQUPDWAEHwhQDg8C8AIGDwkgBQ8LIAkfDgUAAg4PBgAMDwrABh4BQAEfA4AFDw0wAwTwAAEKPweQBQ8NMAHwAAsPB2AHDwpw",
        "Bw8J4AgLBQAHDwhQCd8J8AoFH/ANAQ0PCUADHwGABA8O0AIfARAKDwUwBg8MIAYPCkAGDwnwAgkfAoALDwjwCgkPCAD/BASwBA4PDAEABA8LIAcP",
        "BWABDB8I8AEGCAEQDQ8DAAIJgAINDw4D8AEFDwygBQ8N8AkFDw1QBB8JYA4PAvACBg8JIAMPDiADPwoBBA8OCQ8OAcAFHwdAAR8DgAMfMAgPCqAF",
        "BjAFDh8IkAMPDjAIDQTQCw8HYAcPCnAHDwngCg8FAAcPGA8NBhAJDwyaDA8J8AoFH/AOAx8DMAkPCpACHwHQDg8DEAoPBSADDw4CIAYPCkAJDwfw",
        "Aw0PCIALDwjwCggPCQAPDm0fbQ4PBMADDg8JAAQPCxAIDw4FcAEKHwjgETANDwMwAnACDQ8OA/AABQ8MoAUPDfAJBQ8NQAENDwlwDg8C8AIGDwkw",
        "HyABHwMMDwkACS8F4AsPDkABHwOAAh8CIA0PC5AIDw1AAg0fB4ACHwEgDA8K0AsPB2AHDwpwBw8J4AkPBQAHDwgKHw0QCQ8HkAcPCfAKBR/wDwgP",
        "DCABDg8DkAEfA9AMDwUQCg8FIAQMBTAGDwpADQ8E8AMGDw2ACw8I8AoGDwqAAw8M8AgDDg8UDwsACg8NA6AJHwnQCb8OgAINDw4C4AUPDKAFDw3w",
        "CQUPDVABBoAODwLwAgYPCTAODyABHxAICQABDg8K8AAEHwUwAR8DgAEfAxACHwWQAx8FQAsvCXABHwIQAh8F0AsPjh+ODwrgCQ8FAAcPCBEPDhAJ",
        "DweQBw8J8AoFH/AQDQ8HEAgPC7AODwXQCg8HEAoPBVAREAYPCjAFDwzwBAEODwNwCw8I8AoFDwyAAw8M8AkEDw0EDxwPCwHACR8IwAgPDIkPDZAC",
        "DQ8NAtAFDwygBQ8N8AkFDw0ABQ7dHy0OCNAGDwkwDg8BEAEfIAEAAQ4PCvABDQ8KMAEfA4ABDw0DEAcfAaALDwtACw8MHwlgAQgCIAcPDuAM/wYL",
        "4AkPBQAHDwgQHhAJDwyaDA8J8AoFH/AQBA8OAgAJDwWwDA8G0AgPCRAKnwMABg8KMA0PBvAFCw8IcAsPCPAKBA8NgAMPDPAKCA8JLwfwAAwOA8AI",
        "DwdwAQ8NoAMODwbQBQ8MoAUPDfAJBQ8NAAX/BQnQBg8JMA0PARABH0AFLwLwAAcPDjABHwOQBDANDwqwBB8BMAsPBwYfCbAMDwngEXAHDwqQAeAJ",
        "DwUABw8IEB4QCd8JsAECAaAFH7ABAgHwAgoPChACwAsPB9AGDwoQCg8MWw4PAwAGDwogCA8L8AYIDwtwCw8I8AQBQAMfEAoNTA0PDlwNC/ADDB8N",
        "A1ABDAZwEtAIDwdwAQ8NEBgBYAYFsAEQBQ8MMAIRMAUPDVABAgHAARAFDw0AAQIBwA4PAhABAtAGDwkwDm9ACw8LDwjwAAIfAyABHwPQBB8EwA4P",
        "BjALDwcABh8HkAMfA/AJBw8K8AoJDwUABw8IEB4QCQ8HkAcPCbAD/w4D8AICHwTgCg8I0AUPDBAKDwVQCw8DAAYPChAGDw4C8AYFDw1wCw8I8AQM",
        "fwEACv8AC8ABQAMfC2AJHwwD8AYIDw2LDw0AAx8NBfADAQ0FAAUPDDAO/wEDsAIOAwAEDw3wAQ4PAuAJBgAGDwkwDh0cHQ4BIAIPDQMPDfABDQ8H",
        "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",
        "CgcDsAELHwjwAAEPDpAHDwhAAQsPDgTwAQUfCrAEDg8OAfAGBx8EMAsPBKAODwLwAAUfBBANDxAFDwgQDQ8gDA8D8A4BBw4vCPATBAwfDgUgCB8C",
        "8AYDHwMgBw8LMAkPDPAHBw8IQAkPB7AIDwjAAwKRBR+hAgPwAwQfATACAaABAtABDw6tHw6dDg8DwA3/CQXAjwQwBw8OAUACHwLgBggKDA1PDgoG",
        "A5AJHwjgAQ8OkAcPCFABCx8E8AEEDg8JkAgfDQPwCAgPDgIgCw8Mqx8D8AEHDw4CAA0OAQAFDwgQDQ4BEAgPB/AMAggOLwkC8BIDCy8JATADDwwD",
        "8AUCDg8IMAcPCzABDQ8H8AYHDwhACf8ACcAL/woM8AMBHwfwHgUPDgLwCgIB8AYBAgHADx5NDgUgAx8GYAsPCfAFAgYKDT8NCQNwCB8H0ALfCGAB",
        "Cw8OBPABAw4PCWAEDR8JAfAKCw8MARAM7wTwAgsPC0AGDwhgBg8K8AoFCz8KA/ASBQsvCwNgA/AHCA8LQAgPDEAFDgjwBgcPCUAKLZwtCcAL/woM",
        "8AQJBfAeAw4PBvAzAbAKDwpwBR8B8AgCBQkODw4DgAsKAdACCwqZGgdwAQwOBfACBB8HQAofDQTwDAIPDgMQEcAR8AICHwUwBg8JYAQPDvAKCR8O",
        "CALwEwkvCwPwEhFABwwKUAHwBwgPCvAUAgHwCAEC8DQIDwnwQgUBcAEKBfANBQSQAfAZEvAECQsBQAMNB/APBgLwFwcEQAIEA2ACCwgB8AkBCgXw",
        "FgEMCQLwPCHwdQXw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8LoC8O4CE/DpEwLwNQcu",
        "DAQQAQ4LAfALAfAZB0AKB7AJCwfwHAEZA+ADCATwKgESAfABAwbABh8B8EQBIgHwOQccAfAWCw8N8BkODwjwFQcNDPANCj8OEAofDAFgCA0fDgsC",
        "oAELBcAHCw0OXw4NCgWwCQ8FIAofDQWQCg8I8BwCHwXgCx8OCwYB8CUOPw4G0AMeAbAEDw7wQwhfDQbwBAEGCQsdHn8eDQwLCAPwDAgf8BcKDwzw",
        "GQwPB/AVBw8M8AsBABIAAx8BAAINHwpQAy8OHwygCg8MsAg/Tk8EoAsPDSACCA4fCYAKDwjwBAEE8wYEHwTQAgsOTwsF8BEB8AABbwTAAx8IsAQP",
        "DvBDDH8E8AIDDv8GB/ALBw8O8BcJDwvwEBoFUAwPBvAMARNQBg8L8AoHDUAfARACDR8GQAUPDRADHwGQBh8FoAsPCgJwAgsPCqADHwYwAQofCXAJ",
        "DwjwBAT/CgPwAQIGCg4vDgcB8A0CH+0PCgMBAAMODwvQCQ8OsAQPDvAIBgTzCgQFAfAMBgQCARACDA8K8AILHwsHBQSjFAYIDh8C8AoGDw7wDRoG",
        "YAgPCvAQDg8GUAwPBhAMDh8OCwTwAwQfUAYPCyAOHw4MBfAAAQ4PBzAfASABDg8OAjAFDwogCw8EoA0PC6AMDwWQAw8OsAoPDFAHHwVgCQ8H8AQD",
        "/woC8AQBBQovDgfwDAH/AggwBQ8O0AEODwSgBA8O8AcB/w4D8BMFDw7wAg4PCfADAg4PB+AFGgFgBg8O8A0fB2AIDwogBA4vDgsC8AUNDwZQCw8G",
        "AAFfDvADAw8OUAYPCxADTw7wAQcPDTAfARACAAQfCjAFDwogCQ8GoAYfAQABcAwPBaAfAqADHwJQCQ8NYAkPB/AEAx8CcAcPDYACHwLwBwIIDh8N",
        "BPAKAR9QCw8GQAcPCDABHwPQCg8JoAQPDvAHAf8OA/ATAR8D8AEODwXwBAoPCuAHHwFgBg8OIAYdDh8NBvACDg8HYAgPCiAIXwrwBQwPBVALDwYA",
        "AgUCEQQfAvACAw8OUAYPCxABAhEDHwHwAQ0PBSAfARALDAIJHwIgBQ8KIAcPB7AODwUACQ4MCQcGBAIADA8FoB0CsA0PB1ABDg8FUAkPB/AEAx8C",
        "cAcPDYACHwLwCQEHDh8H8AkBH1ALDwZABw8IQA0PBdAFDw2gBA8O8AgDAaAHH7ABAgGQAwoE8AcNDwXwAQ4PBPAEBw8N4AYfcAYPDiAKbwPwAQ0P",
        "BmAIDwogFAIRCg8M8AUMDwVQCw8GYB8D8AIDDw5QBg8LYB8B8AEHDwogHwEQDg8CAQ4PCSAFDwogBw8IsAoPCgAKnwsIBgQCYALQCA8LYAgPCVAJ",
        "DwfwBAMfAnAHDw2AAh8C8AsCDR8K8AgBH1ALDwZABw8IQAsPB9ABHxECAWAEDw6QAQLwCQcf8AkHHw0IA/AECw8I8AEODwTwBAUf4AUfcAYPDiAH",
        "BQMSBB8G8AENDwZgCA8KcAYPDPAFDA8FUAsPBmAfA/ACAw8OUAYPC2AfAfABAQ8OARAfAQAEDwsQBx8BEAUPCiAGCgOwBQ8NABEDBAYICgsNfw4M",
        "CggHBgUCwAQPDmAFDwxQCQ8HUAHAAh8CcAcPDYACHwLwCwg/C/AHAR9QCw8GQAcPCEAJDwjgDA8EBf8I8AkHH/AJCA4/DAcB8AEJDwrwAQ4PBPAE",
        "BB8C0AUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AUMDwVQCw8GYB8D8AIDDw5QBg8LYB8B8AILDwQQHwEACg8GEAEODwcQBQ8K8AICHwGADA8HBQcJ",
        "CwwOXwXAAR8CBA9OH24PXg8KwAIfAnAHDw2AAh8C8AkBCh8KBR8K8AYBH1ALDwZABw8JQAcPCuAKDwYFDx5dDh+NHg/wCQcf8AsDBww/CgPgBw8M",
        "8AEODwTwBAIOCAHQBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwBQwPBVALDwZgHwPwAgMPDlAGDwtgHwHwAggPBxAfEQ8OMAgPDBAFDwrwAw4PBIAM",
        "DwVQAQMEBwkMBNAODxT/BwrAAh8CcAcPDYACHwLwCAIMHwgQBB8J8AUCHwFACw8GQAcPCkAGDwvgCA8IkAQPDqAB8AkHH/AOBU8MBsAFDw7wAQ4P",
        "BPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzgCwcwDA8FUAsPBmAfA/ACAw8OUAYPC2AfAfACBA4HEB8BBg8HMAIfAgAFDwrwAwwPBgALCAYEAiAM",
        "DwXwCwsPBhFAHwJACQ8HQAECwAIfAnAHDw2AAh8C4AkCUAUODw4EMAUfBfAFElALDwZAAgQDQAUPDeAHDwmQBA8O8BUHH/AOBA8OAggOHwawAx8B",
        "8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M0AYfCCAMDwVQCw8GYB8D8AIDDw5QBg8LYB8B8AcfAQADAUAMDwcABQ8K8AMKDwgAXw0LDg8I",
        "BALwCQkPCGAODwNACQ8H8AQCHwJwBw8NgAIfAtAHHwkBEAEJHwsCUAgPDgPwDAsNBsAEDw7gBg8LkAQPDvAVBx/wDgQPDiAGDAawAh8C8AAODwTw",
        "FgUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M0AINHwkQDA8FUAsPBmAfA9AFBwQAAx9uH24fAQAGCQTwAx8BcAcPCwAFDwrwAwgPCgAFBgcJCw1/DQwK",
        "CAYFAwLwAAgPCWAODwNACQ8H8AQCHwJwBw8NgAIfAtAHDh8NBAABCg8HgAwPDPAGAfAFAx8B0AUPDJAEDw7wFQcf8A4EDw5AAbABHwTwAA4PBPAW",
        "BR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzgAQsfCAAMDwVQCw8GYB8D0AkPCAAE/wQCAAsPB8ACDg0sHywdBCADDw4ABQ8K8AMHDwtwAQ0PCgkLDW8J",
        "8AAGDwtgDg8EQAkPB/AEAh8CcAcPDYACHwLgAQgOHwgQApADHwbwBQn/CALQBQ8MEAsOXQ4ffQ4H8AsHH/AOBA8O8AMfBfAADg8E8BYFH3AGDw6A",
        "DQ8H8AENDwZgCA8KcAYPDPABCB8GDA8FUAsPBmAfA9AJDwgAEWAGDwtwARALDwbAAb8DMA4PAwUPC/ADBg8MgAwPBTABAwUHCQwI8AAFDwxgDg8E",
        "QAkPB/AEAh8CcAcPDYACHwLwAQILHwrACQ8OAfAECP8IBNAFDwwQC/8DB/ALBx/wDgQPDvADDQ8G8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAIDwpw",
        "Bg8M8AIIHw4PBVALDwZgHwPQCA8IkAYPC6ALDwbAAR9wDQ8DMAoPBgUPC/ADBQ8NEAoJBwUDAQAMDwXwCwQPDQAJDj0fXQ4PDj0PBNACHwJwBw8N",
        "gAIfAvADCB8LAaABDg8J8AQHDwrwFQQPDRAR8AER8AsHH/AOBA8OYBGQDA8H8AAODw1cuwwNA/ABBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAwj/",
        "BgPQCA8IkAYPC6ALDwbAAR9wDQ8DMAgPCAUPC/ADBA8NAAZfHg8IAvAKAw8OAAn/BQTQAh8CcAcPDYACHwLwBAQO/wEC8AMHDwrwFQQPDfAiBx/w",
        "DgQPDmAIzwnwAA7/BgPwAQUfcAYPDoANDwfwAQ0PBmAIDwpwBg8N8AQIH24ffh8E0AkPCJAGDwugCw8GwAEfcA0PAzAFDwoFDwvwAwQPDgABAwUG",
        "CAoLDT8OCwcD8AYCHwARMAoJAjACHwQgAQIB0AIfAnAHDw2AAh8C8AUELw6NHg8J8AQHDwqgBA4NDAkC8AQEDw3wCAHwCQcf8A4EDw5gA88K8AAO",
        "Dwn2AQcfAvABBR9wBg8OgA0PB/ABDv8GDfAFCw8KUAwPBnAB4AkPvh+uHwbAAR9wDQ8DMAMPDQQPC/ADAw8OgAEDBgkNLw4KBgHwAgEfUAQfA0AI",
        "Dw3wBAIfAnAHDw2AAh8C8AYEHwjwEQcPCnACCQAHPw0B8AMFH/4GHwjwCQcf8A4EDw5wDQ8JgAEC8AAODwTwAQEfAvABBv8IB/ABH34vjg8O8AUB",
        "DQ8GQAwPBvAICv8MB8ABH3ANDwMRIB8FDwsxAtADH9ACBgofCvADAR9AAQ0PCVABDg8H8AMCHwJwBw8NgAIfAvAHBx8E8BAHDwpgBQ4PBgQFBAgf",
        "BvADBv8KCPAJBx/wDgQPDnAIDw3wCw4PBPABAR8C8AEH/wgI8AEBgAgPCpAB8AYDDw4CMAwPB/AIEfAKEcABvwMI3wHAAh/wAQEG8AUfATAIDwxw",
        "CA8OAfACAh8CcAcPDYACHwLwCAwPDgHwDwcPCkAEDB8OBTAJDwvwAxHwCBHwCQcf8A4EDw5wAx8C8AoODwXwAQEfAvABAgQDcgcPDoIDBALwCwgP",
        "CvASCQ8LMA4PCPAMAhRQAhRQARQB8AECDp0OBAjfAcACH/4GDwXwAB8BQAQCcAIHAfADAx8CcAcPDYACHwPwCAMHAvAQBw8KEAEGDC8KAkAEDw7w",
        "OAcf8A4EDw6ADg8G8AoODwXwAQEfAvAMBg8O8BcIDwrwEgEODwXwEgUPDlAHDw1QAx8B8A8RIAsPBFAB0AL/CQTwAB/9BR4E0AQfA3AHDw2AAx8E",
        "4AMP/gYPB/ACBw8KEAkvCgNgAR8C8DcHH/AOBA8OgAoPCvAKHwXwAQEfAvAMBg8O8BcIDwrwCgIBYAYPDQHgAQLwAAQPDVAGDwtQAh/wFQoPBTAV",
        "4AIf8AUMDwTwAA7/CAPQBR8EcAcPDYAEHwXgAv8IBvACBw8KEAEMBwKQDg8E8AMMDv0GDvALBx/wDgQPDoAGDw7wCQEfB/ABAR8C8AwGDw7wCgMR",
        "kAgPCrABAgGQA/8O8AADDw1QBQ8LUAIf8AEP7jAJDwYgAQ0PBNACH/AFDA8E8AAODwPwBA0PA/AKBw8N8AwCH3ACHwFwCw8G8AIHDwrwAAwPBvAD",
        "DP8HDvAABQSDCR+TBAXQAiAEDw4QAQIBMAMfAvAJEfACAR8C8AwGDw7wCQH/DgSQA/8OsAIBEAMPDVAFDwtQAQ8OIAECsO8OMAkPByAJDwvgAh/w",
        "BQwPBPAADg8D8AQNDwPwCgcPDfAMAh9wAh8BcAsPBvACBw8K8AALDwjwAwsPBHALDwZwAg8O8AAN/wkBwK8HQA4PBvAdAR8C8AAFDQwLCgkIBwYE",
        "AwIGDw7wCQH/DgSQAQIBcAEODwTQAQKgA/8OAaACUAUMBTABAjAIDwcQBQ8OAuACH/AFDA8E8AAODwPwBA0PA/AKBw8N8AwCH3ACHwFwCw8G8AII",
        "/wQK8AMLDwRwCw8GcAIPDvAADf8JAcAPjg8HAxEQCw8JYBECAcAUE/IBAx8C8AAK3wkHBQLwBgMBoAcPDgGgAQIB8AYKDwnwCwMfLh9uH24fLh8B",
        "8AILDwmQCA8IAAIODwbwAAIf8AUMDwTwAB8D8AQNDwPwCggPDfAMAh9wAh8BcAsPBvACCA9eH54PDPADDA8FcAsPBnACDw7wAAIB8AYBAtABkAEO",
        "/wEDwA3/BwLwAAQFFgcYCQsMDn8ODAkFAvANAg4PBvAVBg8O8AwBIAMPDFAFDwtQAQ8OMAHwAgQPDgKQCA8JAAgPCfABAv8JBPAA/wkD8AoIDw3w",
        "DAMfAWACHwFwDA8H8AkBDg8F8A4NDwVwDA8GcAMf8DQO/wEDwA3/BwPwDAIEBQcKDA5PDQkF8AoKDwzwFgIfA/APAw8MUAUPC1ACDw7wBgENDwig",
        "CQ8KEAXwAgMPDv0FHgXgAR/+Bg8E8AoKDw7wDAMZAWAEHwJwCAkF8AoGDw3wDgkKBHANDwZwAhoB8DMCAdABAgHAAgHwBCHwEwMGCQ0vBvAJBR8D",
        "8BcODwjwDwQPDVAFDwtQAh/wBgEJDbAEBQTwZAUX8BcDGgLwFg4PB/AYCQoF8J8CGPAKAQYH8BgKCwfwDwMKCVAGDgtQAhoB8N8DBALw//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CxAgoF8AkFAvAvAQLwICHwOQESAwIB8A8DFPA9",
        "AwsE8BkICwfwBAgLB/AACQwG8AQGDAngAQNQBgwdDAsFoAMB8AsFDQ4fDg0JAfAMARIDAvAMCh8OCALwBAEJDwvwDQQNDh8OCwPwAQcNAkABCwwB",
        "cAoNDg8ODQkB0AgKAbANTwvwBAULgAMB0AECAwHwAw1fCfAOCQ8NYAwOHw4LAvAFEwIB8AYBAhOgAQ0fDAKgAwsOXw4MCQHgCg8J8AQLDwjwAAoP",
        "B/AECA8J0AELDwkBMAtfAYAEDgwB8AoKbwfwCgNfDgfwCQIJDj8KA/ABAw0fDQLwDAgfHh8M8AAEHw4CMAQfC3AOXwrABR8NApADbwXwAgQODwsB",
        "UAH/AwPwAgF/BPANBw8MUANfCvAFC/8MC7AFDB8OBpAMrwvgCf8IB/AACf8ICNADDB8NAyAEAwIAAR8DcAUfDQLwCgYFAwIBAgsPCvAKBn8B8AsD",
        "CA4vCgLAAQgvCgHwARkCgBIgBQ8O8AEFDg8OAjAHHwdQAQYEAgECCB8CwAcfDgOAAwUDARAMDwfwAgEJHwtQAR9eL24PA/ACAgUDAgEAAh8G8A0H",
        "DwxQAgMBEAkPDPAFC/8MC9AFDR8KIAIHAiAODwYBMAECCB8B0Aj/CAfwAAkPDXsMDw6LDQ8I8AAFDh8FYA0PBGAIHwoB8AcECXAHDwvwCgUGAwIB",
        "AAYfAvAOBQwfDgegBQ0fDQXwAw4PBNADH/ACAw4PDQEwCB8CsAsPB9ADDg8OAzAIB3ALDwfwBAcfClABYAkPB/ASDA8H8A0HDwugBg8M8AUSAZAJ",
        "DwpgASABEuABCh8KEAsfCgMADg8BcA4PBNAIDwnwBAsPB/AACQ8HcAYPCoAIDwjwAQEKHwZQDQ8EQAMMHwfwCAIODwlgBw8L8BADHwPwEAUNHwoB",
        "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",
        "Av8OAsAELwugAgQJHwoB8A4JDwrwCwwfbh8uH34fDfACBv8CBPAGCg8M2QwPCvAFBB4MDwwBgAkPDQPwFgUY8AYCHwRQAx8DYAoPDfAIAUANDwfw",
        "CAr/DAvQCA8JIAgPBzANDwQgBw9OH9ALDwYwCw8GEVALDwdgAsAJDwcgCQ8GAQ8evR4PAZAC/w4C0AUfDNAEDQ8MAvANCQ8K8AsM/woN8AIGDwvQ",
        "DQ8E8AYJDwbQBg8K8AICAAcPDQMACg8MAWAHHwPwBgECAfACAQLwBAwPCFADHwNQAh8G8AcGDgUwCw8I8AgCEQPwCAEC0AQPDCAFDwowCw8FIAR/",
        "AsAHDwswCA8JcAsPB/AFBQ8LIAYPCQH/AgGgAgGwDA8HoAEC8AAJHwTQAQwPDQLwDAkPCvALAYANDwTAAQLwAgYPC9ANDwTwBgkPBtAGDwrwAQYO",
        "BwMJASANDwwBQAQvDAHwBQf/BvAECA8MUAMfA1AIDw4B8AUCCx8NMAoPCfAKBw8OCwgD8AAEDAXwAQEfARADDwwwCg8HIAEfATAC0AIfASAFDwxw",
        "DA8H8AUBDw4gBA8LAAJQCQ8HYALwCgwPB/ANCB8NARADAgGAAQsPDgPwAQECAWAJDwpwAQLwCwwPBmAIDPAIBg8L0A0PBPAGCg8M2gwPCvABCB8L",
        "ARABCw8ODwowAQ4PAwkPDAHwBAf/BvAEBB8BQAMfA0ABDg8I8AQBCA4fDAMwCQ8K8AkBDE8NCAGQAQYNHwrwAg0PBBABDw4wCQ8IMA0PA/AEDQ8E",
        "IAMPDXANDwnwBgwPAxACDw1wCQ8H8BINDwjwDQQHDQ8JEA7vDQHwAAP/BgHwCgoPB0ABCx8E8AMSEAYPC9ANDwQQEvACC/8CC/ACAwwPDQIDDg8J",
        "AQwPBiAJDwcQCg8L8AQR8AICH/AEAR8FQAMfA0AHDw4B8AIBCA4vB1AIDwvwDAMGCg4fDgVgAgkOHw4IAvACCg8HIB8wCA8JMAsPBvAECQ8IIAIf",
        "cA4fCfACARAJDwcgDw5wCQ8H8BINHwoC8A0DHwQAHr0ODwXgEgP/BgES0AYHAmAKDwgwBw4PDQQgARfAAh8BAAf/AgUAAh8C8AER8AAR8AQIDw0D",
        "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",
        "DgJwBR8MAfADHwIDCy8KAUAIHw4NDh8JAAQPDvABAh8BgAcPDPAGAgcMLwwFgAkPDQFADA8H4AQJLwwEIAYKDi8KA1AMDwXgAQUMLwoCEAQfAYAK",
        "DwfAAgUJDi8NBwEgBA8NkA0PCOALDq0frQ4KsAMHDC8MBTARAAMPDiAIDwgwAfAFAh8BYAIf8AcGDh8HAw0PDQNgAQoPDgTwCQcfBmABHwHwCAsP",
        "BoADDh8OAvALAQsPDgJgBR8K8AoCDQ8NAVADHwoB8AQfAhACCh8MATAKDwcgBA8OAAQPDvABAh8BgAcPDPAJAw4vDQMFDgRADA8KQAoPCPABDg8O",
        "HwsCIAEGDC8KAzALDwfwAQcPDi8HEAwPB4AJDwjwAQQ/DgkgDQ8FcAYPDgHgC/8KCuADCi8MBQAB/wAO8AYNDwNgAh/wCAEJPwoBkAYfBvAJCg8O",
        "AlABHwHwCAsPBnACDg8LDA8MAfALAQ4PC1ABDg8L8AwDDg8JQAENDwzwBh8CMAQODwkwCg8FMA0PAQQPDvABAh8BgAcPDPAKDQ8IDQ8JDh8GMAMf",
        "BDAIDwrwAQ4PBAYNDwZQAwovCgIQCQ8I8AEHDwkCCA8KEAYPDIAHDwrwAh8GDB8gBw8MYAEODwbwAAIBEAIPDkAEDwxABA8NIAEC8AAFDw0MHwkA",
        "H8oPDfAGDA8EYAIf8AoEDg8Oyg0fB/AIAQ0PC1ABHwHwCAsPBmABDQ8LAAENDwrwDAQfBUAKDw0B8A0GHwQwCA8NAfAGHwJAAx8DIAoPBTALDwME",
        "Dw7ABwsBAAIfAYAHDwzwCg0PAwAGBQILHwcwCA8NMAcPC/ABDg8DEAcFcAILLwUACA8J8AEHDwkQAgQQAh8CcAYPC/ACHwEAAwogAR8DUAkPDfAF",
        "Ag8OQAQPDEAEDw3wBQUPCwAEDAgADw6wAg8N8AYLDwVgAh/wCwIM/wEG8AkFHwRAAR8BYAcEoAggCw8GAAoDMAsPDAEQAw4PBvAMCg8NMAUfA/AP",
        "DA8MIAQfA/AHHwJQCg8JIAoPBTAKDxQPDrAEHwwBAh8BgAcPDPAKDQ8DQAgfBiABDg8GIAYPDPABDg8D0AQMDwUABw8K8AEHDwlgDA8FcAUPDPAC",
        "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",
        "A0ADH+AHDwswCA8OfQ4PCTAKDwjgDg8EEAQPDtAFDw3wAAYPDDAFvwEwCw8G0AkPBzAGDwoAAw8OYAUPDfADDg8EEAYPDOAEDw3wAAIfAWAFDw1w",
        "Ah8B0AV/BYAODwPwAwQfCSANDwNQCw8GcAcPCsAGbwJwDg8MDwfwBQ0PBQAJDAOABg8KUAIf8AELDwbwAAcPC/ABHwMwBw8KcAkPCvAJBAsayQof",
        "AvADDQ8EoA4PA0ADH+AHDwswCA8IcAgPCTAKDwjgCw8HEAQPDtAFDw3wAAYPDDAFH20OH0ALDwbQCX8KEB8CUAUPDfADCg8IEAYPDOAEDw3wAAIf",
        "AWAEDw5wAh8B0AUfPh8FgA4PA/AEBR8DEA0PA1ALDwZwBw8KwAYPDi0fEhFACB8MYBECsA0PBQQvB3AGDwpQAh/wAQsPBvAABw8L8AEfAzAHDwpw",
        "CQ8K8AoN/wIE8AMNDwSgDg8DQAMf4AcPCzAIDwhwCA8JMAoPCOAIDwoQBA8O0AUPDfAABg8MMAQPDGACH0ALDwbQCX8KEAwPBVAFDw3wAwcPChAG",
        "/wMO8AACHwFgBA8OcAIfAdAFDwswCw8FgA4PA/AFCA8MEA0PAxACCBALDwZwBw8KwAYPCCANDwIK/wQLsA0PBQACCx8MAlAGDwpQAh/wAQsPBvAA",
        "Bw8L8AEfAzAHDwpwCQ8K8AoGDw7kBQLwAw0PBKAODwNAAx/gBw8LMAgPCHAIDwkwCg8I4AYPDBAEDw7QBQ8N8AAGDwwwBA8MYAIfQAsPBtAJDwcw",
        "BQ8KEAkPCFAFDw3wAwUPDBAH/wMO8AACHwFgBB9wAh8B0AUPCzALDwUCAWAODwNQEQLADA8FAA0PAxALDwgACw8GcAcPCsAGDwggDQ8CCh4PDTwf",
        "DUwfDQ4LsA0PBSAFDg8OBEAGDwpQAh/wAQz/BAvwAR8DMAcPCnAJDwrwCgEODwTwEw0PBKAODwNAAx/gBw8LMAgPCHAIDwkwCg8I4AUPDRAE/wIN",
        "8AAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAcPClAFDw3wAwMPDhAR8AEBAvAAAh8BYAUfAWACHwHQBQ8LMAsPBQz/AwvAAw8MAA0PAwAFHwMACw8G",
        "cAcPCsAGDwggDQ8CEAkPBTAMDwJADQ8B0A0PBTACDB8HMAYPClACH/ABDf8EDfABHwMwBw8KcAkPCvALCg8K8BMNDwSgDg8DQAMf4AcPCzAIDwhw",
        "CA8JMAoPCOADDw4QBf8CDvAABg8MMAQPDGACH0ALDwbQCQ8HMAUPChAGDwtQBQ8N8AMBH/AXAh8BYAUbAmACHwHQBQ8LMAsPBQz/AwvQCQ8EDA8D",
        "AQ0PBxALDwZwBw8KwAYPCCANDwIQCQ8FMAoPBEANDwHQDQ8FUAkfCCAGDwpQAh/wAQHwBAHwAR8DMAcPCnAJDwrwBAIBQAUfAfABAQLgDQ8EoA4P",
        "A0ADH+AHDwswCA8IcAgPCTAKDwjgAh8QEfABAfAABg8MMAQPDGACH0ALDwbQCQ8HMAUPChAEDw1QBQ8N8AQfAfAWAh8B8AICHwHQBQ8LMAsPBQFw",
        "Dg8DYBHQAg8JDA8DCw8JIAsPBnAHDwrABg8IIA0PAhAJDwUwCA8FQA0PAdANDwVgBh8IEAYPClACH/AYBALQHwMwBw8KcAkPCvADAv8OAtAODw6t",
        "HwNAAx/gBw8LMAgPDn0ODwkwCg8I4AEfAfAVBg8MMAQPDGACH0ALDwbQCQ8HMAUPChADDw5QBQ8N8AQODwLwFgIfAfACAh8B0AUPCzALDwUwATAO",
        "DwMgAfAECQ4MDwoPCjALDwZwBw8KwAYPCCANDwIQCQ8FMAcPB0ANDwHQDQ8FcAQfBwAGDwpQAh/wFwEeBMAfAzAHDwoCAwJBCQ8LUQIDBJAC/w4C",
        "0P8ABEADH+AHDwswCb8KMAoPCPAAHwLwFQYPDDAFDwxgAh9ACw8G0AkPBzAFDwoQAg8OUAUPDfAEDQ8D8AIRAwHwAAMf/gQfAtAFDwswCw8FMA4K",
        "IA4PAwACDA0B8AMDPwtACw8GcAcPCsAGDwggDQ8CEAkPBTAGDwhADQ8B0A0PBYAFHwQGDwpQAh/QAwsKCQgHBgUEAwIRsAsPDgPAHwMwBw8KBv8C",
        "DKACAfAKAQLgAdABUAMf4AcPCzARoAEwCg8I8AAODwPwFQYPDDAFv0ALDwbQCQ8HMAUPChABH1AFDw0gARLQDf8HA/AAA/8IA9AFDwswCw8FIAQP",
        "DCAODwMQDA8H8AQNHwpQCw8GcAcPCsAGDwggDQ8CEAkPBTAGDwlADQ8B0A0PBZAHDw0HDwpQAh/QBs8ODQwLCggHBgQDBx8G0B8DMAcPCgb/Agzw",
        "PgMf4AcPC/AGCg8I8AAODwPwBgECwAYPDDAGDo0eATALDwbQCQ8HMAUPChAB/wAJ0Az/BwLwAQHwBgHgBQ8LMAsPBSAJDwcgDg8DEAQPDgHQATAH",
        "HwNQCw8GcAcPCsAGDwggDQ8CEAkPBTAFDwlADQ8B0A0PBaALDw4PClACH9AFDB8KBxgJChsMDQ6vCeAfAzAHDwoBAgFACQ8KUBEC8D4DH+AHDwvw",
        "BgoPCPAADv8JDcAGDwzwBgsPBtAJDwcwBQ8KIP8ACdAMDwbwAgIfAvAoBQ8LMAsPBSAODwIgDg8DIAsPCNAfPh9OCwALDwZwBw8KwAYPCCANDwIQ",
        "CQ8FMAUPCUANDwHQDQ8FAAIBcAEOHwowEQIf8AAHDw4CkAIDBAYHCAsfC/AAHwMwBw8KcAkPCvAICh79AB4I8AECAfABAQIgAx/gBw8LEAHwAAEQ",
        "Cg8I8AAO/wkNwAYPDPAGCw8G0AkPBzAFDwogHwGgARLQDA8G8AICHwLwKAUPCzALDwUQBg8MMA4PAyAEDw4BwM8LAAsPBnAHDwrABg8IIA0PAgUC",
        "Cf8AAtANDwUA/wQHAh/wAQgPDQHQAQwPDQHwAB8DMAcPCnAJDwrwCAn/BAfwAAL/BAwgAx/gBw8LEA4P3h8DAAoPCPAADQ8F8QYCA8AGDwzwBgsP",
        "BtAJDwcwBQ8KIB8B8AwMDwbwAgIfAvACDQ79Ah7wAAUPCzALDwUQDQ8FMA4PAzANDwbAAgEwDQ8DIBEACw8GcAcPCsAGDwggDQ8HDw0LDUwNH1wN",
        "AtANDwUADq0ODw49DgcCH/ACCw8L0AsPDgPwAR8DMAcPCnAJDwrwCAgPCfAACw8H8AAC/wQMIAMf4AcPCxAO/wEDAAoPCPAADQ8E8BUGDwzwBgsP",
        "BtAJDwcwBQ8KIB8C8AwMDwbwAgIfAvACDf8EDfAABQ8LMAsPBQAGDw1ADg8DMAgPDPADDQ8DUAsPBnAHDwrABg8IIA0PAwsPDgJQDA8H8AUNDwXA",
        "Bg8KUAIf8AIBDQ8IsAoPDgPwAh8DMAcPCnAJDwrwCAgPCfAACw8H8AECAfABAQIgAx/gBw8LEALwAAEQCg8I8AANDwXwFQf/CgfQCQ8HMAUPCiAf",
        "AvAMDA8G8AICHwLwAgwPBfAABQ8N8AAFDwswCw8FAAUMBkAODwMwAx8C8AINDwNQCw8GcAcPCsAGDwggDQ8CAAkPDgJAAg4PBPAEDQ8FwAYPClAC",
        "H/ADBB8EkAofBPADHwMwBw8KcAkPCvAICA8J8AALDwfwGQMf4AcPC/AGCg8I8AANDwXwFQf/CgjQCQ8HMAUPChABHwLwDA3/BwLwAgwPBfAABQ8N",
        "8AAFDwswCw8FgA4PA0ANCgLABAEgDQ8DUAsPBnAHDwrABg8IIA0PAhAJDw0BQAYPDfAEDQ8FwAYPC1ACH/AECA8OAXALHwXwBB8DMAcPCnAJDwrw",
        "CAgPCfAACw8H8BkDH+AIDwvwBgoPCPAADg8HAgHwExFgAQ4PBcAR0AkPBzAGDwoQAR8C8AwO/wcD8AIMDwXwAAUPDfAABQ8LMAsPBQAGCAYFAwEQ",
        "Dg8DQAHQBB8MCQYNDwNQDL8LwAcPCCANDwIgCw8LUAwPCPADDQ8FwAcOC1ACH/AFDA8LcAcOBfAFjwpwCQ8K8AgIDwnwAAsPB/ADAwHwBAMf4AgP",
        "C/AGCg8J8AAOXw4NCwoIBgUC8BMJDwzwDQp/ChABHw0KCAYEAfAHAaAKDAFwAfADDA8F8AAFDw3wAAUfPh8FAQ5PDg0fCAPwAwgNXwkDQA2/DMAH",
        "Dw4tHwIgAQ0PBkAEHwLwAg0PBfAGAh8B8AQDHwdwAfAFAQ9uDwtwCQ8K8AgIDwnwAAsPB/AD/wngCP8KCfAAPQ6vDQoHBAHwDQMfA/AMC38LEAN/",
        "DQsHA/ANAQsfB/AMDA8F8AAFDw3wAAZ/BgIGBwkKCw1fDgsIA/ACAwcKDi8NBwIQAhFwEQLACG8DMAOfCvACDh/+Bx8B8AUJHwPwIAkPC/AICf8E",
        "B/AD/wkB0An/CgrwBgECAwUHCQsNbwwJBPALDQ8I8AwBcAEgAgMEBQcKDE8OCgUB8AgDDR8H8A0N/wQN8AARUBFwAgQHCQw/DgoE8AIBBQs/CfAM",
        "AVABUAkfOywE8AL/DAPwBQEODwzwIAoPDPAICg8e7R4I8AMDAfAGAeAR8AgR8A8DBQgMLw4D8AsIDw7wIQMHCy8OA/AHAh8OBPAOLfwAHQ7wFwEF",
        "CQ4PDgLwBQEGDQ8E8BoCHwTwCQIB8AgBAgHwBgcGAfAgCQsK8JgBBQoF8AwEDwwD8CMBBgwE8AkGCwHwUAUE8AkE8BwLDwrw//D/8BsR8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w9gITAfD/8J4H8AABFGAR8AsGAvATBQYE8BsJHwHwFgQd",
        "A/ALCAkF8CEEHgTwGQYc8AgE8DME8AUJBfADAQcE8AIFBgHwAgEHBPAHDg8I8B0JDQ4vDgoD4AoPByABCw0ODw4LAjADHwFQDg8G8AkHDw0CIAMM",
        "DQ4PDgkB8AcNDwmQAfAQCB/wFwQfA/ALDA8IcAQHBTAGDQ4fDgoC8AoDHwPwGQcPDvAHBw4gBQgFA7AOLw4MBfABBAgHBgUDAgHgAQ4MAsAGCSAG",
        "Hw4JAtADCh8NAaACBiABDR8KA9ADCh8M8AcMDwcCDQOgAQoF8AwObwzQAQ0fAhADXwwwAh8BUA4PBPAJCB8MARAGXwjwBwwPCEACCg1PDg0JAfAK",
        "Bw8O8BcDHwLwCwsPB3AIDwowCl8K8AoDHwLwGQYPDvAGAh8FEAo/DAoHBAFABC8OHw7wAQl/DgwLCggHBQQCQAkfBLAFHwgQCA0/CgOQAws/DQWQ",
        "AQwPBxAFDT8MBZADCz8OBPAGDA8GDB8HgAMNDw0B8AoBBwUDAhEIDw7gBB8KEAUOCAQCCR8DIAIfAVAODwTwCggfCRADBAIBAAgPDvAHCw8HQA2f",
        "DQHwCQcPDvAXAx8C8AsLDwdwCA8JMAQDAgEACA8N8AoCHwLwGQYPDfAHDA8LEAcJCw1fDAkFAgACAwIQAh8C8AAJLx0Ovw0LCAYfCcABCx8IIAIH",
        "DS8JAVABCi8NCAOwAw4fCCADCA0vDQRQAQkvDggD8AgLDwYFDh8JYAQOHwsB8BEEH/AACR8DAAFADg8HIAGvBLACCAQBoAkfBVABHwLABgNgCw8H",
        "MAEfBwIBEAECBx8G8AkHDw7wFwMfAvALCw8HcAcPCYAEDw3wCgIfAvALCwkEoAUPDUABEgHQBh8BUAMFCA5PBlAfAvABAg0PCSABAgMFBggKDA1v",
        "DgHgCx8HQAUMHw4FMAYOHw0G8AACDB8GQAQLLwsCIAUNHwwG8AABkAsPBgACCx8KQAUvB/ATAx/wAAEODwtgCQ8KIAGvA7AHLw0KBgNACgkDDA8N",
        "YA0PBbABDg8LBEALDwcwAh8BYAgPCvAJBw8O8BcDHwLwCwsPB3AHDwmABA8N8AoCHwJwAfABAy8NCANwBQ8NIARPDQOwAQ4PBUAGCgMACA8HBgkM",
        "BlAfAvACAw4PBrACBAYMHwXwAQsfA1AGDh8HAAEKHw0G8AMBDB8DUAMLHw4FAQofDQXwAg4MCQYDAUALDwYgCR8JIAQfDgPwFAMf8AEGHwNQBw8M",
        "IAEfAVAODwOwCH8MCAUBDg8EAg4PBlAKDwewBA4vDAQgCw8HMAIfAWAEDw3wCQcPDvAXAx8C8AsLDwdwBw8JgAQPDfAKAh8CUAILDPABAw5PDgkE",
        "QAUPDSAIXwrACw8JQAsPBQADDwyQHwLwAwUfA8ACDg8K8AIBDQ8NAVABCh8KDR8IAfAFAQwPDQFgBQ4fDh8I8AMEXw0KCAUCCw8GMAgfBgACDg8N",
        "AvACBgkG8AADH/ACDQ8JUAQPDiABHwFQDg8DwAcPDgUICg1fDhAIDw4BQAgPCdAECy8LAwALDwcwAh8BYAIfAfAIBw8O8BcDHwLwCwsPB3AHDwmA",
        "BA8N8AoCHwJABg4fBvABCg8JBgo/DgkCEAUPDSATARAIDwzABw8MMAEPDgEQDA8CgB8C8AQJDw0BsAwPDQHwAwMfCnAHLw4E8AgCDg8KcAEMHw4E",
        "8AQCBggMnwsHAyAIHwQMDw4C8AMJDwvwAAMf8AIGDw4BQAIfARABHwFQDg8D0A4PBCABBQkNHwoQAQ4PBUAGDwvwAAIJLwoMDwcwAh8BcB8C8AgH",
        "Dw7wFwMfAvALCw8HAQ4NTA4PDlwNDgEEDw3wCgIfAiACCx8OBvACCg8IEAEFCg4fBxAFDw1wBQ8NwAQPDjAHDwogCA8HQAMgHwLwBAENDwmgCB8E",
        "8AUHHwRgAw4fC/AKBB8FYAQ/BvAHBg8LAgQGCQsOPwowCz8D8AQIDwvwAAMf8AIBDg8GUB8DEAEfAVAODwPQCQ8KYAwPBSAJDwtABA8M8AICCj8H",
        "MAIfAXAODwPwCAcPDvAXAx8C8AsLDwcB/wIBBA8N8AoCHwIAAQgvCQHwAwoPCFAFCgYQBQ8NcAUPDcABHwIgDg8DIAQPDEAdAQAfAvAFBB8FgAQf",
        "B/AHDA8LUAMODwwfCPAKCQ8OAUADDg8aHwPwBgYPC1ALDwoJBzABDR8H8AUHDwuAEUADH/ADCQ8LUA4PBBABHwFQDg8D0AQPDgFAAg8OMAMfATAD",
        "Dw7wBAMMHwcwAh8BcAsF8AkHDw7wFwMfAvALCw8HAAJQBw8JYAIABA8N8AoCHwIGDh8MA/AFCg8IoAUPDXAFDw3QDg8EEAIbQA4PAiADDw0QHwLw",
        "BgkPDgFgAg4PC/AIBB8EMAENDwsBBh8F8AkBDQ8IMAIODwkQDA8NAfAFBg8LUAsPBmAKHwPwBQe/CUADH/ADBB8BQAwPBRABHwFQDg8D4A0PBUAI",
        "DwlADQ8GMAIf8AYLDwcwAh8B8BMHDw7wFwMfAvALCw8HcAcPCYAEDw3wCgIfDR8MBfAHCg8IoAUPDXAFDw3QDA8FkAUCMAkPBxAfAvAGAQ4PClAB",
        "DA8NAfAJCg8MMAoPDQEQCA8OA/AJBR8CIA0PCyABDQ8L8AUGDwtQCw8GUAMvC/AFBx9+HwhAAx/wBA4PBEALDwcQAR8BUA4PA+AIDwtADQ8DQAkP",
        "CTABHwHwBQsPBzACHwHwEwcPDvAXAx8C8AsLDwdwBw8JgAQPDfAKAi8MBfAJCg8IoAUPDXAFDw3QCw8HEAmbEAEODwEQHwLwBwYfBEABCA4C8AoE",
        "HwMQBQ8OAjALDwzwCg0PCRAHDwwBMAMfBPAEBg8LUAsPBlAKDwoODwTwBAcPC3ALDwhAAx/wBAsPCEAJDwgQAR8BUA4PA+ADHwEgBA8MUAUPDEAf",
        "AvAFCw8HMAIfAfATBw8O8AoCAaADHwKgAQLQCw8HABFABw8JUBEABA8N8AoCHwXwCwoPCKAFDw1wBQ8N0AkPCBAKjw0QCA8JIB8C8AgMDw3wFAwP",
        "CAABDg8GQAEODwbwCQUPDgECHwNQCA8N8AQGDwtQCw8GQAIfAggPDPAEBw8LcAsPB0ADH/AEBw8LQAgPCRABHwFQDg8D8AAODwUgCw8GUAIfQA4P",
        "AvAFCw8HMAIfAfATBw8O8Ar/DtALDwcACf8ACQAEDw3wCgIfAvALCg8IoAUPDXAFDw3QCQ8JEAoPBEABDw0AAh8CIB8C0BMCYQQfB8ECE/ADBg8O",
        "AAcPDGAHDw4B8AkNDwYLDwpgAQ4PBvADBg8OXA4PBkAIDwoAAQ4PA/ADBw8LcAsPB0ADH/AEBA8NQAgPChABHwFQDg8D8AALDwkgBAkBYB8DMA4P",
        "A/AFCw8HMAIfAfAGAxGQBw8OsAEDAaD/DtALDwcACB1sHw0cHQkABA8N0AIBkAIfArABAsAKDwigBQ8NcAUPDdAIDwoQCg8EQAEPDQADDQkwHwLQ",
        "Df8MDfADAR8EDg8DcA0PCPAJCA8ODw4CcAcPDgHwAgafBkANDwQQCQ8J8AMHDwtwCw8HQAMf8AQCHwEwBw8KEAEfAVAODwPwAAcPDcAMDwUwDQ8E",
        "8AULDwcwAh8B8Ab/DgKgBBKRBB8DkRIE0AsPB0ADCwQgBg8MUAQPDdAO/wwOwAoPCHARAAUPDXAFDw3QBw8KEAoPBEABDw0gATAfAtAN/wwN8AQL",
        "Dw4PC4AFHwLwCAMvB4ABDg8H8AIGDwtQCw8GMAMPDiADDw4B8AIHDwtwCw8HQAMf8AUODwQwBw8LEAEfAVAODwPwAAMfAbAKDwcwDQ8E8AULDwcw",
        "Ah8LA/AF/w4C8AgDHwLwCwsPB0ALDwUwCw8HQAQPDdAO/wwOwAqvBgAFDw1wBQ8N0AYPCxAKDwRAAQ8NcB8C0AIBoAYPDbABAvAEBz+eHwnwCQ3v",
        "DvACBg8LUAsPBjAIDwkwDA8G8AIHDwtwCw8HQAMf8AUMDwUwBg8LEAEfAVAODwOgETAfBVARMAkPCDANDwXwBQsPBzACPwkB8AMFE5IIDw6yAwUB",
        "wAiQAx8C8AsLDwcwBQ8LQAIPDgIwBA8N0AIBkAgPC8ABAsAKrwYABQ8NcAUPDdAGDwsQCg8EQAEPDQABAgEwHwIBAgHwCAYPDfASA+8OA/AJCB+u",
        "HwfwAgYPC1ALDwYwDA8FMAgPCvACBw8LcAsPB0ADH/AFCw8HMAYPDBABHwFQDg8DoAXvBTAHDwkwDA8F8AULDwcwAh8LHw4F8A8HDw7wCgEKDwiA",
        "Ax8C8AsLDwcgAQ4PA1AKDwkwBA8N8AoIDwvwDAoPCWAhAAUPDXAFDw3QBQ8MEAqPDQAIrwfwCAYPDfATDg8FoBHwCgQPDrAB8AMGDwtQCw8GIAEf",
        "ATADDw7wAgcPC3ALDwdAAx/wBQkPCDAFDwwQAR8BUA4PA6AF7wUwBg8LMAwPBbASYQsPBzACHwEFDh8KAfANBw8O8AsLHwVwAx8C8AsLDwcwAgVg",
        "AgUBMAQPDfAKCA8L8AwKDwmgBQ8NcAUPDdAFDwwQCAtqGwAIDk0fHQ4H8AgGDw3wEwwPCPAXAR8D8A8GDwtQCw8GIAQPDFANDwTwAQcPC3ALDwhA",
        "Ax/wBQgPCTAFDw0QAR8BUA4PA7ABwAECASAFDwwwDA8GsAmfBzACHwEAAQkfDQPwDAcPDvALAQwPDgJgAx8C8AsLD/4GDw3wCggPC/AMCg8JoAUP",
        "DXAFDw3QBQ8M8AUfAvALBg8N8BMJDwrwGA0PBvAPBg8OXA4PBiAHDwlQCQ8I8AEIH34fCEADH/AABgQjCQ8LMwcPDRABHwFQDg8D8AsMzwawCZ8H",
        "MAIfASAFDh8G8AsHDw7wDAIODwtgAx8C8AsM/wgO8AoIDwvwDAoPCaAFDw1wBQ8N0AUPDPAFHwLwCwYPDfATBw8N8BASAUAJDwlwYQID0AafBiAJ",
        "DwdQBg8L8AEJvwlAAx/wAN8NEAEfAVAODwTwCwzPB7ARYAsPBzACHwEwAgwfCgHwCQcPDvANBR8FUAMfAvALEYAMDwWgAfAKCA8LkQID8AAKDwmg",
        "BQ8NcAUPDdAFDwwABw2MHQNQHwLwAQIBcAYPDYABAgHQAgFgBR/wAAEC0An/C9AGDwtQCw8GIAwPBFADDw7wARGQEUADH/AADx4dDh89LhABHwFQ",
        "Dg8E8AsBMAMPDkAR8AULDwcwAh8BUAkfCPAJBw8O8A4KDw1RBB8DgQID8AsLDwbwFgjPDPAACg8JoAUPDXAFDw3QBQ8NAAe/A1AfAvAAAv8IBtD/",
        "DgLAA/8L0AYPC1ALDwYgDQ8DUAEfAvATAx/wAAEwBQ8MgAKvBPAQAw8O8AwLDwcwAh8BYAkL4AIODQwKCQcFAwEABw8O8A4C/wYN8AsKDwfwFgjP",
        "DPAACg8KoAUPDXAFDw3QBA8NABGQAgFAAR8D8AAC/wgG0P8OAtAMDwMwAR8BoAEQAQLQBg8LUAsPBgARHwFgDQ8F8BMDH/AFBA8MgAOvBcAB8AID",
        "Dw7wDAsPBzACHwHwCAiPDg0PDgPwDgn/BQ3QAwGgCQ8HsAED8AgIDwuQAQLwAAsfDgsHAmAFDw1wBQ8N0AUPDfAEAhgC8AEBgAYPDZAR0AMRYA4P",
        "BdARAwHQBw8IQB8DkAQOBPABBg8LUAsPBgHfB/ATAx/wBQQPDYARgBHADB9+HwRAAh/wDAsPBzACHwHwCAYHGAkKDA5/DAgE8AoCHwbwARHQ/w4B",
        "8AcIDwvwDAUJDT8NBwIwBr8N0AUPDfAJAfAJBg8N8BQNDwbwEAIPDkANDwWAAw4PC/ABBg8LUAsPBgHfCbASAfAEAx8AAQIDAfAABA8N8BMMvwRA",
        "Ah/wDAsPBzACHwHwEAECBAcKDU8OCgUB8AcJDw3wEf8OAfAHCA8L8A8BBgs/CwUQBr8O0AUf/ggfAfAIBg8N8BQMDwfwEQ0PBDAMDwdwBA4PCwHQ",
        "Ai4fXh8eDPAKC/8NA/AABA8O8BMCAZARQAMf8AwMDwgwAx8C8BYBBAgMTwsD8AUCHwTwEAIBoAYPC8AC8AgIDwzwEgEHDS8EABGgAtAG/wwB8AgG",
        "Dw3wFAwPCPARCg8JMAoPCGAHHwrwAALvDfAKC/8NA/AABQ8O8CYDHwHwCw0PCTAEHwPwGgIGCx8NAfAGCg8K8B0FDw3wFgkPDfAVBg4K8A4R8AkB",
        "AvAJBg8O8BQMDwnwEQcPDTAJDwpQBR8H8AICAcAB8AoCAfAKAQIB8AAFG/AmAxkB8AsTAjABEwHwHQIJA/AHBg8OAfAcBR/wFggb8BYR8EQGGwHw",
        "EwsMCPARAgcFMAkNCmAFA/D/YAEE8B4BAwLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/wcxMC8CMSAfD/QAMMBwLwFwMB8EIC8AkC4AIMBwHABwoJ8AYFCAfwAyHwAw0PCbAGHi8NCQHwDQMfBfAOBgPwEgEH8CYMDh8OCvAgDg8G4AkD",
        "8D8BDC8KA6AFCw0OLx4MCgXAAR4JA5ACCQwNDj8eDQoEwAQDAvEIAgMEsAcPBPAICg0DsAEMHw4HAaAIDwzwBgkPDfAACg4/DgoB8AAMDwiwCm8K",
        "8A0CHwPwDQIfCwTwAQUMAaABDA8JYAEHCw0ebx4MCgcCwAUEUAIwAl8FYAMBwBHwBw4PBdAIHwkBcAcMHh8NB/AZBB0ODw4MBLABBQgNLwkBcAS/",
        "BrAGPwsDcA3PBrAN/wwMoAUfDgLwBgMfC7ABBQovDQOQCA8L8AYIDwzwAA1vBvAACw8HsBQCIQgPDfANAR8C8A0IPw0GAbABCh8KsAofB1AN/wEO",
        "AqAGDwxABA4JIAIEARAMDwdQAQ4NArAG/woE0AYOHw0DYAtvBfADCg0KBwQB4AlfDvAAAwkfDgZgBw8NAwEwAQMLDwzAAgYMLwkBUB8IAgEwAQIE",
        "Cw8NsA3/DAywCB8MAfAFCh8E4AEILwSABw8L8AYHDwzgAQYEAwEAAQ0PCPAACw8H8AIEDw3wDh8C8A0BDg8NLw4IAYADDR8OB8AKHwIwAh8JAwIB",
        "YAECBAcODwmgBR8FMAofBmAKDwdQCA8OArAF/woE4AEILwZQCQcEAwIEDQ8K8AMNTw0KBgOgBQMBEAIfAvABAgofCVAIDwlwAh/wAAQLHw0CMAEf",
        "AYABHwGgAgGgBg8MsAECwAkfCfAEAx8L8AIDDB8DcAcPC/AGBw8L8AYKDwjwAAsPB/ACBA8N8A4fAvAODA8GAggOLwkCUAUvCgHQAQ4PCTACDw7g",
        "Bg8OsAkPDUALDw4CUAoPB0ACHwfABQ8OggcPDpIODwTwAQMNHwegBw8O8AMGCAkMDk8OCwgEAbAODwPwAwYODwtACA8JgB8C8AEGDg8OAyABHwFQ",
        "CAQQDg8C8AgGDwzwDAwfBPADCh8D8AQLDw1wBw8L8AYHDwvwBgoPCPAACw8H8AIEDw3gAhGwHwKAEQLwAgwPBhABBg0fC0AHHw4E8AEGHwIgAw8N",
        "4AEfAqABDg8GMAENDwtQCg8HQAoPDNAEDw6ABg8OkA4PBPACAQwfBpADHwLwBwIEBw5fCwcDgA4PA/AEAw4PCjAIDwmADg8D8AICDQ8NARABHwFA",
        "CA8OAQANDwPwCAYPDPAMAg4PDfACAx8K8AUBDg8FYAcPC/AGBw8L8AYKDwjwAAsPB/ACBA8N4A3/DQHwAQwPBkAFDAowCB8MAvADDA8HIAMPDWAK",
        "Dh8OCgIQDQ8EsAcPDgEwAx8FQAoPBzAFHwPQBA8OgAYPDpAODwTwAwEMHwKAAR8E8AoNDwQFCAwvDIAODwPwBQQfByAIDwmACgXwBAENDwsQAR8B",
        "MAcfBxAMCAHwCAYPDPANBh8I8AELHwLwBggPC2AHDwvwBgcPC/AGCg8I8AALDwfwAgQPDeAN/w0B8AEMDwZgAiAHHwsB8AQGDwwgAw8NUAFfCRAM",
        "DwawAQ4PB0AJDw1ACg8HIAIODwjgBA8OgAYPDpAODwTwBAENDwyQDg8G8AoNDwMgAQQIChARQA4PA/AGBB8DEAgPCfAQAx8HAAEfASAIHwfwDgYP",
        "DPAODA8OAeADHwngE1ADDw5gBw8LYAEDwAcPC/AGCg8I8AALDwfwAgQPDeACAcAfApABAvACDA8GkAUfCvAGAR8CEAMPDVABAwIBAAYPDBAJBgHA",
        "Bw8NQAEODwUwCg8HIAsPDPAABA8OgAYPDpAODwTwBQUfBYAMDwfwCg0PA3ACHwIwDg8D8AcJDwwQCA8J8BEGDw4RHwEAAQsfB/AGEWAGDwxwEfAE",
        "Ax8I4AsfAtABDQ8LBEAfAlAHDwtAAgkODcAHDwsAFfAACgMACg8IsBIBAAsPB/ACBA8NAAECAfAKHwLwDgwPBoACDg8L8AgMDwUQAw8NoAMPDPAC",
        "AQ4PBUAJDwswCg8HEAcPDgLwAAQPDoAGDw6QDg8E8AYKDw2ACw8I8AoNDwNwAR8BMA4PA/AHAQ4PBAAIDwnwEgwPCAEfAQAHDw4F8AcE/wQE8AUK",
        "Dw4BwAQfCOAGDS8MBCAODwNQBw8LIAIKPwawBw8LAw4PCgHABg8OAQoPCLAI/w4G8AofAvAICgYwDA8GgAsPDQHwCAkPBxADDw2gAw8M8AMIDwtA",
        "Aw0HMAoPBxABCwbwAQQPDoAGDw6QDg8E8AYDHwRwCg8J8AoNDwOAHwEwDg8D8AgIDwsACA8J8BIFDw4BHwEQBwLwCAT/BATwBQMfB8AMDw4B8AED",
        "CQ4fCQEADQ8FUAcPCwABCC8NBwLABw8LAgsfDQOgAg4PCwAKDwiwCA8ODR8ObQ4ffQ4fHg8G8AofAvAHBh8MAxAMDwZwBR8D8AkHDwkQAw8NYAgK",
        "AQADDwzwAwIfAqAKDwfwBgUPDoAGDw6QDg8E8AcNDwlwCQ8K8AMSATANDwNAERAfATAODwPgBB5dDh8NDg8OXQ4I8AMCAVANDwYfAWAR8AQBYAYP",
        "DHAB8AcLDw6wBR8H8AQCCR8NBA4PBlAIDwwDDh8MBPAABw8LEAUODw4EkAwPDgEACg8I8AALDwdgBA8McAQPDfADAQMCAWAfAlABAgMBwAMLLwgA",
        "DA8GYAEOHwsB8AgGDwoQAw8NUAEODwUAAw8M8AQLDwegCg8H8AYFDw6ABg8OkB8E8AcHDw5wCA8L8AMK7wYQHwEwDg8D4AP/BgfwAgL/BgjwDAYP",
        "DPAQBR8EoA0PDfAHAwsfCgIBUAIDCB8NBPACBw8LIAINDw4DcAgfBBAKDwjwAAsPB2AEDwxwBA8N8AMF/wYC4AQMHwwNDwZgBw8eDw4F8AcFDwsQ",
        "Aw8NUAgPDBADDwzwBAYKIBFgCg8HYAHQBh+ABg8OkB8F8AcDHwJgCA8L8AMKDw49Hw49Dg8GEB8BMA4PA+ADDw5gBw8JcAoPBvACAR9tH40ODwfw",
        "DAYPDPARDQ8KkAYfBfAJCB8JcAgfCQHwAwcPCzACDQ8OAVAGHwcgCg8I8AALDwdgBA8McAQPDfADCf8GAvABBg4vBmAODwYCCx8I8AYEDwwQAw8N",
        "QAMfAxADDwzwBAEwCB9eL04fDNAEGQFwBg8OgAEZBPAIHwVgBw8M8AMBUA0PA4AfATAODwPgAg8OYAQPC3AKDwbwAgEPDmAfAnAKDwfwDAYPDPAR",
        "CA8OAXABDg8M8AsFHwdQBh8F8AUHDwtAAg4PC0ADHwkwCg8I8AALDwdgBA8McAQPDfADAQwPCWAfAmABAvADAgwfCFAFDw0gCB8K8AEREAMPDRAD",
        "Dw0QIQ0PCCADDwzwCQz/AgzwCgYPDvAKAZANDwdgBw8MQATwBA0PA4AfATAODwPgAg8OYAIPDnAKDwbwAgEPDmAMDwVwCg8H4AEwAWAGDwxgETAB",
        "8AMDHwZwBx8D8AMCAWAGHwQwBR8FYAECAbAHDwtQBB8EIAIODwtACg8I8AALDw59H40PDfAEAx8CUB8C8A0BCh8HQAoPCDAFDg8LAeAG3wMFDwww",
        "Aw8M8AkEDg8HQAoPB1ABAvAKBg8O8AoMCwEQARIBEAsPCGAHDwwgAQsPAvADDQ8DgB8BMA4PA+ACDw5gAR8BYAoPBvACAQ8OYAkPB3AKDwfgDQoC",
        "EAv/AgcQAgoOAfADDg8KcA4PCvAE/w4DsAcPC2AJDwwQAQwPDAFACg8I8AAL/wYN8AUKDwlQHwLwDwcfBzAODwNAAw4PDQLQBg69DgMAAgEwAw8M",
        "8AoGDwxACg8H8AiSBw8OotAJHw0CAAX/AQ0QAgwfDPADHwRAAwEQHwEwDg8D4AIPDnAODwJgCg8G8AIBDw5gCA8JcAoPB9AJLwcAC/8CBwEIDh8L",
        "8AMIBgFwAggC8AQODYwODw7cDQ4DsAcPC2ACHwQACw8NAlAKDwjwAAsPB2AEDwxwBA8N8AUDHwIwAR8E8BAIHwUQAw8OYAQPDgTwFQMPDPALDg8C",
        "MAoPB/AIDv8HAtAJHw4DBf8BDQADDh8MArAXBgQDAQARUA0MAgAfATAODwPABQECDw5wDg8DYAoPBvAAAgABDw5gBg8LcAoPB9ABBw4fDAUB8AAB",
        "BQ0vCgPwMAQPDgHwDAcPC3AKDxkPDgNgCg8I8AALDwdgBA8McAQPDfAGCg8KMAETAfARCw8OAQAGDwtwBgPwDQMPDl0OHx0ODwHwBggPCDAKDwjw",
        "CA7/BwHgBR8OAwIB0AESDh8I0A1fDQwKCQcFAwcPDgEAHwEwDg8DsAQPDQQPDnANDwRgCg8G4AMOCgEPDmAFDwxwCg8H8AABCC8G8AAILwoD8DML",
        "DwfwDAcPC3AFPwRwCg8I8AALDwdgBA8McAQPDfACERADHwPQAfABEVABDQ8KAAkPCJAR8AsD7wHwBgMPDTALDwjwCA4PBWAGDw5wAh8B8AAEDg8N",
        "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",
        "AzADDw1ABg8LwAQBAAIPDSAKDwUABQ8KEB8QCA8JIA4PA/AFBg8MMAcPC/AKAgMCMQQfAmEFH/A9EvAMBB8ODwdgDg8IDwbwAQEMDwgABQ8NAAL/",
        "BguAAQwfBgAIDwmQDQ8H8AgIDwrwAQoPC/AACw8OAgALDwZQAR8EQAEODwXQAQ4PBwANDwUAAxANPh9uHwIQAaANDwwABQ8MYAUPDAAFDwoABw8M",
        "8AEFDwoQBg8MEAYEQAMfYAECA7AFDwQAAw8OMA0PAzADDw1ABg8LsAINCgACDw0gCg8FAAUPChAfEAgPCSAODwOwEgFQBQ8NMAcPC3ABEuAH/wTw",
        "BxHwAQHwAQYB0AQODAFwAwfwAQEvDHALDw0PAvACCR8EBQ8NAAEDEVABHwNQERKQAQwfAwgPCYABHwTwCAgPCpABUAUfAuACDg8MAAsPBlAGDw1g",
        "CQ8L4AgfAgwPBQMPCAAN7wMAAw0DkAQfCAUPDHAKDxUPCgEeAvABCB8IAAUPDAAGDw0BMAOvDbALDw4SDw4wDQ8DMAQPDkAGDwuwAx8FAg8NIAoP",
        "BQAFDwoQHxAIDwkgDg8DsAv/DArgB/8EAfAFA/8E8AAFDw4IAaAIHw4EUAIKHwTwAQ4fA3AIHw7wBAsPDQUPDaABHwLwBQENDwwHDwkAAgNQAx8B",
        "8AgIDwqQCQsBMAEfBvAAAw4PBwsPBlALDwhgAx8B4AsPCgwPBQofCgIBwAEABh8NoAYfBw8McAEODAUPCgcPB/ADCh8EBQ8MAAMODwswAx9+Dw2w",
        "AQ0PCwIPDjANDwMwBR9ABg8LwAcPDQIPDSAKDwUABQ8KEB8QCA8JIA4PA7AL/wwK4CFACg8KcBHwBgIf6gsPDvAACS8NBXADDB8LAkABCD8I8AEL",
        "DwqABh8M8AQBDQ8KDw2gAR8C8AYDDg8NDwkABx8ODAoJBwkPDgHwCAgPCoADHwlACg8K8AEFDw4LDwZAAR8DcA4PBuACDg8NDwUACB8K4AgfDgSw",
        "Cg8ODwyABw8JDwoODfAFCw8OBg8MEAQfByADH4ABwAIODwYPDjANDwMwAhVABg8L0AsPCA8NIAoPBQAFDwoQHxAIDwkgDg8DsAIBoAgPCrABAvAH",
        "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",
        "8BYIHwMQAQ4PCfBqAfARBR8C8E4EHwTwNQMfDgFABh8K8AsNHwRwDB8E8BQBDR8G8AsKDw3wFQMfBfAYAh8G8BcNDwsQCg8OAfBAA/A7BR8C8E4E",
        "HwTwNAENHwVgDB8G8AkIHwqAAx8N8BUDHw4D8AoKDw3wFQkPDvAZAh8G8BcEHwUEHwXwPwQNDgHwOgUfAvBOBB8E8DQJHwlwAh8OAvAHAx8OApAJ",
        "HwjwFQUfDQHwCQoPDfAUAQ4PCPAZAh8G8BgJDw0MDwvwPgEJHwTwOwYfAvBOBB8E8DMFHw4BgAcfDPAHDB8HoAEOHwPwBggJB6YFCx8M8AkKDw00",
        "8BAGHwPwFQEkBR8G8BgBDh8OAvA9BQ4fBPA8Bx8D8E4EHwXwMgIOHwWgDR8I8AUHHw3ABx8M8AYK/wIB8AgKX/AQDA8M8BYEXwbwGQUfB/A8AQsf",
        "DgTwPQgfBPBOBR8F8DEBDB8MsAUvBfADAy8GwAEOHwjwBQodDu8B8AgKX/APAh8G8BYEXwbwGgsM8D4KDw4E8D4IHwXwTgcfB/CXEfDcCgTw//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8BIF8P/w",
        "RhHw0wcPB/D/EAEIDA4PDgwIAvAQBR8LwAwfDQLwBAXfHQ4D8AcFHwpwBR8GcAgfB9AEHwzABS8I8AoBBQoMDg8ODAkFAfAJBR8L8BwBBQoMDg8N",
        "CwkEEAcfDQHwAwUfC8AELwPwCAEGCg0ODw4NCwcC8BIIHwjwFQQICw0ODw4MCQXwEgkvAfATDg8NsAofBPABBQ5vDgXwDwMfCbAHHw4C8AUD/wED",
        "8AcDHwhwCR8KcAYfBdACHwrADS8G8AkHDo8OB/AIAx8J8BsHDo8MCR8MAfAEAx8JwAgfCvAHAQgOnwoB8BAGHwbwEwMMnw0F8BANLwXwEgMvAqAN",
        "HwfwAAcvDAgGCAsvA/AOAh8IoAMvBPAGAh8LpgcICwLwBwIfB2ABDi8CYAYfBNABHwmwCD8G8AcBDC8OCggGBwkNLwwB8AYCHwnwGQEMLw4JBwYH",
        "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",
        "DwtACw8L8AADHwZQAw4PCEAKDw3wMB8J8BgIHwHwPAT/AgjwLwGfA/A8Dg8I8EMKDwkwDg8E8BQMDwQHDC8J8BMJDwsQAx8LAwEDCh8D8AEGHwUw",
        "Aw4PCFAEHwPwLw4PCvAYCR/wRQEfBfA3AQl4CQLwPA4PCPBDBw8MMAwPB/ARAQUJDl8H8AwECg0PDAkBEAsPCRAGDl8G8AMFDg8JAgADDg8IcA4P",
        "CPAvDQ8L8BgKDw3wRQEfBfCPHwjwQwUPDjAJDwnwDwIJbwwIAvAMCV8OBAABDQ8GEAIJDA4MCQPwBQIKHwkODwmACw0G8C8MDwzwGAsPDPBFAR8F",
        "8I8fCfBDAh8BIAcPDPAOBT8eDwYC8A4HHwkDAQQMDw4CAAIODwTwDwMOLw4JAmAB8DEKDw7wGA0PC/BFAR8F8I8fCfBEHwQgBA8O8A0ELwoDAAwP",
        "AfAOAQ4PCTABDQ8JEAQPDgLwDgkfCg0vCAHwNwcfA/AWAh8I8BYDGAHwGwEfBfCOAR8J8EAxDQ8HIQMfAiHwCQwfBiAMDwHwDgMfAkAHDw0gBw8M",
        "AfAMCB8IEAQMHwwB8DYDHwbwFgUfBPAWAw8O8BwBHwXwjgEfCvAVBQkCEAEJBvATDv8ACPAHAh8KMAwPAfAOBQ8NUAQfMAoPCvALBB8JQAcfCfAK",
        "BQkC8BoODwrwFgkfAfATBQYQDwsQCQLwGAEfBfCOAh8K8BUKDwQQAw8L8BMO/wAI8AcEHwYwDA8B8A4IDwtQAh8CMAwPCPAKCw8NAVAIHwPwCQoP",
        "BPAaCw8OAfAVDg8M8BMBDg8JAA0JAQwPCvAYAR8F8I4CHwrwFQsPBRAEDw3wFwUPDTAKDwnwCwQfBjAMDwEgBA8MBfAHCA8LUAIfAjACDQ8F8Akf",
        "CmACHwbwCQsPBfAaBh8G8BQFHwfwEwEGDA8bCQ0PCwXwugIfC/AVDA8GEAUPDvAXAx8BIAcPC/ALAh8JMAwPASAJHwXwBwYPDVAEH1ADDw4D8AcB",
        "HwhwHwnwCQwPBvAaAQ4PDPAUCw8OAfAWAwofCAHwvAMfC/AVDQ8HEAYf8BgfAyAFDw7wDAwPDgMgDA8BEAQfDgHwBwQfAkAHDw1gBQ8NAfAHDg8L",
        "YAIfCPAJDQ8H8BsJHwTwEgMfCfAWBQsPHQ4JBPC7Ax8L8BUODwgQBx8B8BcMDwYgAh8B8AsFHw0EEAwPAQAFDh8F8AkNDwkwAQ0PCHAIDwzwBwof",
        "BVALHwTwCQ4PCPAbAh8M8BILHwPwFAMODw4EDAgHHwzwugQfDPAVHwkQCB8C8BcKDwgwDg8E8AwILwwJDQ8JDC8I8AoFHwkDAQQMDw4BgAsPCfAG",
        "Ag4fCgUDBAYNHwjwCh8J8BwIHwbwEAUfCfAWCw0CAA4KAAQOB/C6BB8N8BQBHwoQCR8D8BcHDwswDA8G8A0FDX8OBvAMCF8OBJABDQ8H8AYDDX8J",
        "8AoBHwrwHAEODw3wEAwPDgHwFhEAAg8NEALwuwYfDvAUAh8MEAofBPAXBQ8NMAoPCfAPBQgLDg8LCQUB8A4ECg0ODAkBsAIOBvAHAQYLDQ8NCwkC",
        "8AsCHwzwHQUKAfAQAQkG8BoFHwHw//AzDA8B8CUB8P/w9AYH8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wqA==",
    },
}
end)()

local ExpansionHUD = (function()
local glyphs = ExpansionGlyphs
local Atlas = SharedAtlas
local Lifetime = SharedLifetime
local U = CS.UnityEngine

local Hud = {}
Hud.__index = Hud
Hud.ink = U.Color(.98,.95,.93,1)
Hud.dark = U.Color(.20,.14,.25,1)
Hud.panel = U.Color(.14,.12,.26,.94)
Hud.gold = U.Color(1,.80,.43,1)
Hud.peach = U.Color(.99,.69,.80,1)
Hud.mint = U.Color(.63,.90,.84,1)
Hud.muted = U.Color(.45,.43,.63,1)

local function rect(parent, name)
    local node = U.GameObject(name, typeof(U.RectTransform))
    local t = node.transform
    t:SetParent(parent.transform, false)
    t.anchorMin, t.anchorMax, t.pivot = U.Vector2(0,1), U.Vector2(0,1), U.Vector2(0,1)
    return node
end

local function place(node, x, y, width, height)
    node.transform.anchoredPosition = U.Vector2(x, -y)
    node.transform.sizeDelta = U.Vector2(width, height)
end

local function image(parent, name, sprite)
    local node = rect(parent, name)
    local graphic = node:AddComponent(typeof(U.UI.Image))
    graphic.raycastTarget = false
    if sprite then graphic.sprite, graphic.type = sprite, U.UI.Image.Type.Sliced end
    return node, graphic
end

local function pill()
    local texture = Lifetime.keep(U.Texture2D(32,32,U.TextureFormat.RGBA32,false))
    for y = 0, 31 do
        for x = 0, 31 do
            local dx, dy = math.max(0, 14-x, x-17), math.max(0, 14-y, y-17)
            local a = math.max(0, math.min(1, 14.5 - math.sqrt(dx*dx+dy*dy)))
            texture:SetPixel(x,y,U.Color(1,1,1,a))
        end
    end
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:Apply(false,true)
    return Lifetime.keep(U.Sprite.Create(texture,U.Rect(0,0,32,32),U.Vector2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(14,14,14,14)))
end

function Hud.new(name, order, guard, world, shared)
    local root = Lifetime.keep(U.GameObject(name))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode = world and U.RenderMode.WorldSpace or U.RenderMode.ScreenSpaceOverlay
    canvas.sortingOrder = order
    if not world then root:AddComponent(typeof(U.UI.GraphicRaycaster)) end
    local self = setmetatable({ root = root, entries = {}, sprites = shared and shared.sprites or {}, guard = guard }, Hud)
    self.rounded = shared and shared.rounded or pill()
    self.texture = shared and shared.texture or Atlas.texture(glyphs, name .. "Glyphs")
    return self
end

function Hud.screen()
    local width, height, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    if width < height or height < 190 then return end
    return { width = width, height = height, left = safe.xMin+8, right = safe.xMax-8,
        top = height-safe.yMax+8, bottom = height-safe.yMin-8, center = width/2,
        lane_left = math.max(safe.xMin+8,width*.22+8), lane_right = math.min(safe.xMax-8,width*.78-8) }
end

function Hud:begin_frame()
    for _, item in pairs(self.entries) do item.used = false end
    self.pointers = nil
    return Hud.screen()
end

function Hud:end_frame()
    for _, item in pairs(self.entries) do
        if item.node.activeSelf ~= item.used then item.node:SetActive(item.used) end
    end
end

function Hud:hide()
    self:begin_frame()
    self:end_frame()
end

function Hud:shape(id, x, y, w, h, color)
    local item = self.entries[id]
    if not item then
        local node, graphic = image(self.root,id,self.rounded)
        item = { node = node, graphic = graphic, letters = {} }
        self.entries[id] = item
    end
    if item.x ~= x or item.y ~= y or item.w ~= w or item.h ~= h then
        place(item.node,x,y,w,h)
        item.x,item.y,item.w,item.h = x,y,w,h
    end
    if item.color ~= color then item.graphic.color, item.color = color, color end
    item.used = true
    return item
end

function Hud:glyph(index)
    if not self.sprites[index] then
        local x = index % glyphs.columns * glyphs.cell_w
        local y = glyphs.height - (math.floor(index/glyphs.columns)+1)*glyphs.cell_h
        self.sprites[index] = Lifetime.keep(U.Sprite.Create(self.texture,U.Rect(x,y,glyphs.cell_w,glyphs.cell_h),U.Vector2(.5,.5)))
    end
    return self.sprites[index]
end

function Hud:paint(item, text, size, color)
    if item.text == text and item.size == size and item.ink == color and item.paint_w == item.w and item.paint_h == item.h then return end
    item.text,item.size,item.ink,item.paint_w,item.paint_h = text,size,color,item.w,item.h
    local glyph_list, width = {}, 0
    for _, code in utf8.codes(text) do
        local glyph = glyphs.glyphs[code] or glyphs.glyphs[63]
        glyph_list[#glyph_list+1] = glyph
        width = width + glyph[2]
    end
    local scale = math.min(size/glyphs.em, math.max(1,item.w-8)/math.max(1,width), item.h/glyphs.cell_h)
    local offset = (item.w-width*scale)/2
    for i, glyph in ipairs(glyph_list) do
        if not item.letters[i] then
            local node, graphic = image(item.node,"letter")
            item.letters[i] = { node=node, graphic=graphic }
        end
        local letter = item.letters[i]
        letter.graphic.color, letter.graphic.sprite = color, self:glyph(glyph[1])
        place(letter.node,offset-glyphs.pad_x*scale,(item.h-glyphs.cell_h*scale)/2,glyphs.cell_w*scale,glyphs.cell_h*scale)
        letter.node:SetActive(true)
        offset = offset+glyph[2]*scale
    end
    for i = #glyph_list+1, #item.letters do item.letters[i].node:SetActive(false) end
end

function Hud:label(id, text, x, y, w, h, size, color, background)
    local item = self:shape(id,x,y,w,h,background or Hud.panel)
    self:paint(item,text,size or 21,color or Hud.ink)
end

function Hud:button(id, text, x, y, w, h, color, action)
    local item = self:shape(id,x,y,w,h,color or Hud.peach)
    if not item.button then
        item.button = item.node:AddComponent(typeof(U.UI.Button))
        item.button.targetGraphic = item.graphic
        item.graphic.raycastTarget = true
        item.button.onClick:AddListener(function()
            local now = U.Time.realtimeSinceStartup
            if item.used and item.action and now >= (item.next_press or 0) then
                item.next_press = now + .3
                self.guard(item.action,now)
            end
        end)
    end
    item.action = action
    self:paint(item,text,23,Hud.dark)
end

function Hud:held(id, first, second)
    local item = self.entries[id]
    if not item or not item.used then return false end
    local input = U.Input
    if input.GetKey(first) or input.GetKey(second) then return true end
    if not self.pointers then
        self.pointers = {}
        for i=0,input.touchCount-1 do
            local touch = input.GetTouch(i)
            if touch.phase ~= U.TouchPhase.Ended and touch.phase ~= U.TouchPhase.Canceled then
                self.pointers[#self.pointers+1] = touch.position
            end
        end
        if input.touchCount == 0 and input.GetMouseButton(0) then
            local p=input.mousePosition
            self.pointers[1]=U.Vector2(p.x,p.y)
        end
    end
    for _, position in ipairs(self.pointers) do
        if U.RectTransformUtility.RectangleContainsScreenPoint(item.node.transform,position) then return true end
    end
    return false
end

return Hud
end)()

local AssetManifest = (function()
-- Local paths are relative to the five-island project root.
local model_paths = {
    cat_bell_puzzle = "art/models/cat_bell_puzzle.glb",
    cotton_cloud_gate = "art/models/cotton_cloud_gate.glb",
    lantern_workshop = "art/models/lantern_workshop.glb",
    star_cloud_whale = "art/models/observatory/star_cloud_whale.glb",
    stargazing_altar = "art/models/observatory/stargazing_altar.glb",
    mount_star_kite = "art/models/observatory/starlight_kite.glb",
    candy_windmill = "art/models/parkour/candy/candy_windmill.glb",
    floating_star_block = "art/models/parkour/candy/floating_star_block.glb",
    starlight_rainbow_bridge = "art/models/parkour/candy/starlight_rainbow_bridge.glb",
    caramel_swallow_lamp = "art/models/parkour/caramel_swallow_lamp.glb",
    marshmallow_bounce_cloud = "art/models/parkour/marshmallow_bounce_cloud.glb",
    peach_mint_donut = "art/models/parkour/peach_mint_donut.glb",
    star_checkpoint_flag = "art/models/parkour/star_checkpoint_flag.glb",
    starlight_boost_ring = "art/models/parkour/starlight_boost_ring.glb",
    wind_cat_pavilion = "art/models/parkour/wind_cat_pavilion.glb",
    cloud_cushion = "art/models/pet_playground/cloud_cushion.glb",
    gold_bell_yarn_01 = "art/models/pet_playground/gold_bell_yarn_01.glb",
    gold_bell_yarn_02 = "art/models/pet_playground/gold_bell_yarn_02.glb",
    pet_playground = "art/models/pet_playground/pet_playground.glb",
    star_cat_tree = "art/models/pet_playground/star_cat_tree.glb",
    sleeping_starlight_kitten = "art/models/sleeping_starlight_kitten.glb",
    star_cat_claw = "art/models/star_cat_claw.glb",
    fish_candy_seahorse = "art/models/star_sea_catches/fish_candy_seahorse.glb",
    fish_galaxy_whale = "art/models/star_sea_catches/fish_galaxy_whale.glb",
    fish_glow_puffer = "art/models/star_sea_catches/fish_glow_puffer.glb",
    fish_moon_koi = "art/models/star_sea_catches/fish_moon_koi.glb",
    fish_peach_jelly = "art/models/star_sea_catches/fish_peach_jelly.glb",
    fish_rainbow_lantern = "art/models/star_sea_catches/fish_rainbow_lantern.glb",
    fish_star = "art/models/star_sea_catches/fish_star.glb",
    fish_sunken_chest = "art/models/star_sea_catches/fish_sunken_chest.glb",
    star_sea_fishing_dock = "art/models/star_sea_fishing_dock.glb",
    star_trail_ferris = "art/models/star_trail_ferris.glb",
    race_guardrail = "art/models/starlight_asset_pack/race_guardrail.glb",
    startrack_coaster_station = "art/models/star_candy_pack/startrack_coaster_station.glb",
    startrack_coaster_train = "art/models/star_candy_pack/startrack_coaster_train.glb",
    startrack_coaster_star_gate = "art/models/star_candy_pack/startrack_coaster_star_gate.glb",
    starlight_floor_piano = "art/models/star_candy_pack/starlight_floor_piano.glb",
    cloud_bumper_car = "art/models/star_candy_pack/cloud_bumper_car.glb",
    candy_bumper_arena_fence = "art/models/star_candy_pack/candy_bumper_arena_fence.glb",
    star_dream_hot_air_balloon = "art/models/star_candy_pack/star_dream_hot_air_balloon.glb",
    star_cat_plaza_fountain = "art/models/star_candy_pack/star_cat_plaza_fountain.glb",
    street_lamp_garland = "art/models/star_candy_pack/street_lamp_garland.glb",
    starlight_farm_plot = "art/models/star_candy_pack/starlight_farm_plot.glb",
    glowing_starberry_cluster = "art/models/star_candy_pack/glowing_starberry_cluster.glb",
    cloud_star_pumpkin = "art/models/star_candy_pack/cloud_star_pumpkin.glb",
    smiling_golden_sunflower = "art/models/star_candy_pack/smiling_golden_sunflower.glb",
    pet_starlight_nest = "art/models/star_candy_pack/pet_starlight_nest.glb",
    star_sea_cave_arch = "art/models/star_candy_pack/star_sea_cave_arch.glb",
    star_crystal_cluster = "art/models/star_candy_pack/star_crystal_cluster.glb",
    cave_bounce_mushroom = "art/models/star_candy_pack/cave_bounce_mushroom.glb",
    cat_dessert_house = "art/models/star_candy_pack/cat_dessert_house.glb",
    star_cloud_milk_tea_stand = "art/models/star_candy_pack/star_cloud_milk_tea_stand.glb",
    star_sugar_art_stand = "art/models/star_candy_pack/star_sugar_art_stand.glb",
    lucky_star_capsule_machine = "art/models/star_candy_pack/lucky_star_capsule_machine.glb",
    thousand_wish_glow_tree = "art/models/star_candy_pack/thousand_wish_glow_tree.glb",
    npc_lamp_chef_cat = "art/models/star_candy_pack/npc_lamp_chef_cat.glb",
    npc_farm_cloud_rabbit = "art/models/star_candy_pack/npc_farm_cloud_rabbit.glb",
    npc_harbor_seal_captain = "art/models/star_candy_pack/npc_harbor_seal_captain.glb",
    npc_amusement_fox_director = "art/models/star_candy_pack/npc_amusement_fox_director.glb",
    npc_stargazing_owl_priest = "art/models/star_candy_pack/npc_stargazing_owl_priest.glb",
    star_cloud_whale_asset_pack = "art/models/starlight_asset_pack/star_cloud_whale.glb",
    starlight_kite_asset_pack = "art/models/starlight_asset_pack/starlight_kite.glb",
    starlight_lap_board = "art/models/starlight_asset_pack/starlight_lap_board.glb",
    startrail_boost_lane = "art/models/starlight_asset_pack/startrail_boost_lane.glb",
    startrail_start_finish_arch = "art/models/starlight_asset_pack/startrail_start_finish_arch.glb",
    starlight_mushroom_cluster = "art/models/starlight_mushroom_cluster.glb",
    pet_lantern_fish = "art/models/starlight_pets/amber_lanternfish.glb",
    pet_bell_fox = "art/models/starlight_pets/bell_scarf_fox.glb",
    pet_jelly_whale = "art/models/starlight_pets/jelly_cloud_whale.glb",
    pet_cloud_bunny = "art/models/starlight_pets/peach_lop_bunny.glb",
    pet_biscuit_turtle = "art/models/starlight_pets/star_cookie_turtle.glb",
    pet_star_cat = "art/models/starlight_pets/stardust_kitten.glb",
    badge_craft_lantern = "art/models/starlight_props/badge_craft_lantern.glb",
    badge_fishing_pearl = "art/models/starlight_props/badge_fishing_pearl.glb",
    badge_parkour_wing = "art/models/starlight_props/badge_parkour_wing.glb",
    badge_puzzle_bell = "art/models/starlight_props/badge_puzzle_bell.glb",
    badge_race_trophy = "art/models/starlight_props/badge_race_trophy.glb",
    coin_star = "art/models/starlight_props/coin_star.glb",
    lnt_jelly_fish = "art/models/starlight_props/lnt_jelly_fish.glb",
    lnt_peach_cat = "art/models/starlight_props/lnt_peach_cat.glb",
    lnt_star_palace = "art/models/starlight_props/lnt_star_palace.glb",
    lnt_warm_bun = "art/models/starlight_props/lnt_warm_bun.glb",
    mat_celadon_star = "art/models/starlight_props/mat_celadon_star.glb",
    mat_cloud_sugar = "art/models/starlight_props/mat_cloud_sugar.glb",
    mat_starsand = "art/models/starlight_props/mat_starsand.glb",
    caramel_loveseat = "art/models/starlight_scenery/caramel_loveseat.glb",
    cat_moon_streetlamp = "art/models/starlight_scenery/cat_moon_streetlamp.glb",
    marshmallow_cloud_cluster = "art/models/starlight_scenery/marshmallow_cloud_cluster.glb",
    star_gate_portal = "art/models/starlight_scenery/star_gate_portal.glb",
    star_moon_floor_rune = "art/models/starlight_scenery/star_moon_floor_rune.glb",
    starflower_cluster = "art/models/starlight_scenery/starflower_cluster.glb",
    starlight_tree = "art/models/starlight_scenery/starlight_tree.glb",
    sugar_cloud_lantern_bridge = "art/models/starlight_scenery/sugar_cloud_lantern_bridge.glb",
    storybook_wood_wayfinder = "art/models/interconnect/storybook_wood_wayfinder.glb",
    starwind_lift_plinth = "art/models/interconnect/starwind_lift_plinth.glb",
    wish_lantern_stage = "art/models/wish_lantern_stage.glb",
    avatar_actions = "art/player_actions/星潮萌岛-六段仔仔动作.glb",
    five_island_whitebox = "scenes/phase1_whitebox.glb",
}

-- A resource ID is scoped to its owning prefab. The published URI is stored in
-- wprefabs/<prefab>/assets/models/<resource ID>/package/resource.json.
local editor_models = {
    ["model-cat-bell-puzzle"] = {
        model = "cat_bell_puzzle",
        prefabs = { "cute_islands_cat_bell" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-0468ab3b36696adc52947550999ef500ef018b5658b270b02b718dc8ac39a09a"] = {
        model = "parkour_scenery",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-imported-134ba20028d87308e3c90d3f492210d5e82bd669fd4b4c34dd3b001fe19aaf5b"] = {
        model = "starlight_boost_ring",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-396a07aa8f89d23612145959034eebbc291fb7b42d97f8b198729d301c72e5a9"] = {
        model = "peach_mint_donut",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-3e90c487e2a179d94e3d8b97d6b635258676b1de07e5c04324c88f284b597416"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-62af2fda854d7fabf14906b126c4f550f18667d02e2ba88bd7a1517a2a69ddc6"] = {
        model = "wind_cat_pavilion",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-887e49a7d3cc80d8cafd15fe9a5020726dec93d2aa4044620fea54ff4f3053ce"] = {
        model = "star_checkpoint_flag",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-cb038ce5ca1a7a086600b750ce0eebf5118134bf34c19e3142720f1ac1d8ceb1"] = {
        model = "caramel_swallow_lamp",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-d0ad2f4417504d350275d7e4e3f72360edc9f5f5e8abc08b06da76c47d011928"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-d8c529056594b0ad6e5d056eaf61e983e9775bd14df905f6af8902a6ed5989af"] = {
        model = "cotton_cloud_gate",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-ec9c1a713e0c6b77498e36702b3b847512014dfa906ecdd8654d947db1a2b181"] = {
        model = "marshmallow_bounce_cloud",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-ecabd92e9ac7e82cc30f490b9fa43f51de5fc3e8ced5d2f59c7ca18684a6c4d5"] = {
        model = "lantern_workshop",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-f799644524fc89da360f14cf3920c7e00f2fc3dceb8a93b3285c17a6de2a6b7b"] = {
        model = "wish_lantern_stage",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-west-scenery-puzzle"] = {
        model = "west_scenery",
        prefabs = { "cute_islands_cat_bell" },
        referenced_in_saved_scene = true,
    },
    ["model-north-observatory-terrain"] = {
        model = "north_scenery",
        prefabs = { "cute_islands_observatory" },
        referenced_in_saved_scene = true,
    },
    ["model-north-without-placeholders"] = {
        model = "north_scenery",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-observatory-altar"] = {
        model = "stargazing_altar",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-observatory-altar-final"] = {
        model = "stargazing_altar",
        prefabs = { "cute_islands_observatory" },
        referenced_in_saved_scene = true,
    },
    ["model-star-cloud-whale"] = {
        model = "star_cloud_whale",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-star-cloud-whale-final"] = {
        model = "star_cloud_whale",
        prefabs = { "cute_islands_observatory" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-starlight-kite"] = {
        model = "mount_star_kite",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-starlight-kite-final"] = {
        model = "mount_star_kite",
        prefabs = { "cute_islands_observatory" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-62b5a462ffa496afa3d53abc744218c3bc7d40ac869f641f29ad0dcc44d1ae71"] = {
        model = "cat_bell_puzzle",
        prefabs = { "cute_islands_observatory_qa", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-a4badef7f07694a0c1c48ce3911a62995faedc6e3726b934c2c4cbf71a160dee"] = {
        model = "west_scenery",
        prefabs = { "cute_islands_observatory_qa", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-cotton-cloud-gate"] = {
        model = "cotton_cloud_gate",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-five-island-claw-whitebox"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-five-island-whitebox"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-lantern-workshop"] = {
        model = "lantern_workshop",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-star-cat-claw"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-star-cat-claw-final"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-star-cat-claw-release"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-wish-lantern-stage"] = {
        model = "wish_lantern_stage",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-south-shore-scenery"] = {
        model = "south_shore_scenery",
        prefabs = { "cute_islands_star_sea_fishing" },
        referenced_in_saved_scene = true,
    },
    ["model-star-sea-fishing-dock"] = {
        model = "star_sea_fishing_dock",
        prefabs = { "cute_islands_star_sea_fishing" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-9674a83c5786e17c386566d7f08a01978b3b21773beb37d67473d4d5bb83032f"] = {
        model = "star_sea_fishing_dock",
        prefabs = { "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-bd57b5f54cc088129802418bd06c4e678979f51dceadcf7ee59665b0368707b7"] = {
        model = "south_shore_scenery",
        prefabs = { "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-star-trail-ferris"] = {
        model = "star_trail_ferris",
        prefabs = { "star_trail_ferris" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
}

-- Phase 2 imported these model resources through the shared authoring prefab.
local phase2_models = {
    "candy_windmill", "caramel_loveseat", "cat_moon_streetlamp", "floating_star_block",
    "marshmallow_cloud_cluster", "mat_celadon_star", "mat_cloud_sugar", "mat_starsand",
    "pet_playground", "race_guardrail", "sleeping_starlight_kitten", "star_gate_portal",
    "star_moon_floor_rune", "starflower_cluster", "starlight_lap_board", "starlight_mushroom_cluster",
    "starlight_rainbow_bridge", "starlight_tree", "startrail_boost_lane",
    "startrail_start_finish_arch", "sugar_cloud_lantern_bridge",
}
for _, model in ipairs(phase2_models) do
    local resource_id = "model-phase2-" .. model:gsub("_", "-")
    editor_models[resource_id] = {
        model = model, prefabs = { "star_tide_phase2" },
        matches_local_glb = true, referenced_in_saved_scene = true,
    }
end

local scenery = {
    main = "星潮萌岛主岛总装/",
    east = "星潮萌岛东岛总装/",
    west = "星潮萌岛西岛总装/",
    south = "星潮萌岛南岛总装/",
    north = "星潮萌岛北岛总装/",
}

local whitebox = "星潮萌岛五岛白盒/"
local anchors = whitebox .. "world_anchors/"
local parkour = whitebox .. "parkour_art/"
local pavilion = parkour .. "听风猫猫阁楼"
local puzzle = whitebox .. "west_cat_bell"
local dock = whitebox .. "star_sea_fishing_dock"
local altar = whitebox .. "stargazing_altar"

local function placement(model, anchor, scene_path, source_node)
    return { model = model, anchor = anchor, source_node = source_node, scene_path = scene_path }
end

local function anchor_only(anchor, scene_path)
    return { anchor = anchor, scene_path = scene_path }
end

local function placeholder(anchor, scene_path, missing_asset)
    return { anchor = anchor, scene_path = scene_path, missing_asset = missing_asset }
end

-- Scene paths use the names in the saved project. Anchors can be separate from the model pivot.
local placements = {
    main = {
        plaza_cloud_gate = placement("cotton_cloud_gate", "cloud_gate", anchors .. "cloud_gate/棉花云牌坊"),
        plaza_smiling_star_cat_statue = placeholder(
            "star_cat_square", scenery.main .. "phase2_main_anchors/plaza_smiling_star_cat_statue", "独立微笑星猫精模"
        ),
        plaza_teleport_stele = placement("star_gate_portal", "gate_to_main", scenery.main .. "plaza_teleport_stele"),
        plaza_teleport_to_east = placement("star_gate_portal", "gate_to_east", scenery.main .. "plaza_teleport_to_east"),
        plaza_teleport_to_west = placement("star_gate_portal", "gate_to_west", scenery.main .. "plaza_teleport_to_west"),
        plaza_teleport_to_south = placement("star_gate_portal", "gate_to_south", scenery.main .. "plaza_teleport_to_south"),
        plaza_teleport_to_north = placement("star_gate_portal", "gate_to_north", scenery.main .. "plaza_teleport_to_north"),
        plaza_lantern_bridge = placement("sugar_cloud_lantern_bridge", "plaza_lantern_bridge", scenery.main .. "plaza_lantern_bridge"),
        plaza_lantern_workshop = placement("lantern_workshop", "craft_station", anchors .. "craft_station/百工炼灯坊"),
        plaza_craft_furnace = placement(
            "lantern_workshop", "craft_station", anchors .. "craft_station/百工炼灯坊/furnace_body", "furnace_body"
        ),
        plaza_claw_machine = placement("star_cat_claw", "claw_station", anchors .. "claw_station/星猫抓娃娃机"),
        plaza_wish_stage = placement("wish_lantern_stage", "wish_station", anchors .. "wish_station/祈愿天灯台"),
        plaza_wish_pillar = placement(
            "wish_lantern_stage", "wish_station", anchors .. "wish_station/祈愿天灯台/wish_star_pillar", "wish_star_pillar"
        ),
        plaza_zipline_landing = anchor_only(
            "plaza_zipline_landing", scenery.main .. "phase2_main_anchors/plaza_zipline_landing"
        ),
    },
    east = {
        east_teleport_stele = placement("star_gate_portal", "return_from_east", scenery.east .. "east_teleport_stele"),
        east_parkour_start = anchor_only("parkour_start", anchors .. "parkour_start"),
        east_rainbow_bridge = placement("starlight_rainbow_bridge", "east_rainbow_bridge", scenery.east .. "east_rainbow_bridge"),
        east_parkour_finish = anchor_only("parkour_finish", anchors .. "parkour_finish"),
        east_finish_windmill = placement("candy_windmill", "east_finish_windmill", scenery.east .. "east_finish_windmill"),
        east_parkour_time_board = {
            model = "starlight_lap_board",
            anchor = "east_parkour_time_board",
            scene_path = scenery.east .. "east_parkour_time_board",
            reuse_reason = "复用北岛计时屏外壳",
        },
        east_zipline_start = anchor_only("zip_start", anchors .. "zip_start"),
    },
    west = {
        west_teleport_stele = placement("star_gate_portal", "return_from_west", scenery.west .. "west_teleport_stele"),
        west_cat_pavilion = placement("wind_cat_pavilion", "west_pavilion_model", pavilion),
        west_moon_gate = placement("wind_cat_pavilion", "west_moon_gate", pavilion .. "/SecondFloorMoonGate", "SecondFloorMoonGate"),
        west_cat_bell_puzzle = placement("cat_bell_puzzle", "west_cat_bell_puzzle", puzzle),
        west_bell_stele = placement("cat_bell_puzzle", "west_bell_stele", puzzle .. "/OrderStele", "OrderStele"),
        west_light_gate = placement("cat_bell_puzzle", "west_light_gate", puzzle .. "/Gate", "Gate"),
        west_star_ball_1 = placement("cat_bell_puzzle", "west_star_ball_1", puzzle .. "/Garden/Ball_1", "Ball_1"),
        west_star_ball_2 = placement("cat_bell_puzzle", "west_star_ball_2", puzzle .. "/Garden/Ball_2", "Ball_2"),
        west_plate_1 = placement("cat_bell_puzzle", "west_plate_1", puzzle .. "/Garden/Plate_1", "Plate_1"),
        west_plate_2 = placement("cat_bell_puzzle", "west_plate_2", puzzle .. "/Garden/Plate_2", "Plate_2"),
        west_secret_bridge = placement("cat_bell_puzzle", "west_secret_bridge", puzzle .. "/Bridge", "Bridge"),
        west_treasure = placement("cat_bell_puzzle", "west_treasure", puzzle .. "/ChestIslet/Treasure", "Treasure"),
        west_mushroom_grove = placement("starlight_mushroom_cluster", "west_mushroom_grove", scenery.west .. "west_mushroom_grove_1"),
    },
    south = {
        south_teleport_stele = placement("star_gate_portal", "return_from_south", scenery.south .. "south_teleport_stele"),
        south_fishing_dock = placement("star_sea_fishing_dock", "south_fishing_dock", dock),
        south_aquarium = placement("star_sea_fishing_dock", "south_aquarium", dock .. "/aquarium_glass", "aquarium_glass"),
        south_pet_playground = placement("pet_playground", "pet_lawn", scenery.south .. "south_pet_playground"),
    },
    north = {
        north_teleport_stele = placement("star_gate_portal", "return_from_north", scenery.north .. "north_teleport_stele"),
        north_race_track = placement("five_island_whitebox", "north_race_track", whitebox .. "walk_geometry/walk_sky_ring", "walk_sky_ring"),
        north_race_start_finish = placement("startrail_start_finish_arch", "race_start", scenery.north .. "north_race_start_finish"),
        north_race_time_board = placement("starlight_lap_board", "north_race_time_board", scenery.north .. "north_race_time_board"),
        north_race_boost_lane = placement("startrail_boost_lane", "north_race_boost_lane", scenery.north .. "north_race_boost_lane"),
        north_race_guardrail = {
            model = "race_guardrail",
            anchor = "north_race_track",
            scene_path_prefix = scenery.north .. "north_guardrail_",
            source_node = "CandySideRail",
            reuse_reason = "从廊桥侧栏网格提取，按赛道内外沿排布",
        },
        north_car_cat_scooter = placeholder(
            "north_car_cat_scooter", scenery.north .. "phase2_north_anchors/north_car_cat_scooter", "灵巧星猫滑板车"
        ),
        north_car_cloud_kart = placeholder(
            "north_car_cloud_kart", scenery.north .. "phase2_north_anchors/north_car_cloud_kart", "均衡云朵卡丁车"
        ),
        north_car_candy_rocket = placeholder(
            "north_car_candy_rocket", scenery.north .. "phase2_north_anchors/north_car_candy_rocket", "极速糖果火箭车"
        ),
        north_ferris_wheel = placement("star_trail_ferris", "ferris_wheel", "星轨云端摩天轮"),
        north_stargazing_altar = placement("stargazing_altar", "altar", altar),
        north_armillary = placement("stargazing_altar", "north_armillary", altar .. "/Armillary", "Armillary"),
        north_star_cloud_whale = placement("star_cloud_whale", "sleeping_whale_stage", whitebox .. "star_cloud_whale"),
    },
    shared = {
        spot_01 = placement("star_moon_floor_rune", "spot_01", scenery.main .. "photo_spot_01_rune"),
        spot_02 = placement("star_moon_floor_rune", "spot_02", scenery.main .. "photo_spot_02_rune"),
        spot_03 = placement("star_moon_floor_rune", "west_photo_spot", scenery.west .. "photo_spot_03_rune"),
        spot_04 = placement("star_moon_floor_rune", "south_photo_spot", scenery.south .. "photo_spot_04_rune"),
        spot_05 = placement("star_moon_floor_rune", "ferris_board", scenery.north .. "photo_spot_05_rune"),
        spot_06 = placement("star_moon_floor_rune", "north_photo_spot", scenery.north .. "photo_spot_06_rune"),
    },
}

local parkour_models = {
    { kind = "bounce", model = "marshmallow_bounce_cloud" },
    { kind = "moving", model = "peach_mint_donut" },
    { kind = "ring", model = "starlight_boost_ring" },
    { kind = "wind", model = "caramel_swallow_lamp" },
}
for course_index = 1, 11 do
    local art = parkour_models[(course_index - 1) % #parkour_models + 1]
    local stage = string.format("parkour_%02d", course_index)
    local scene_path = parkour .. string.format("%s_%02d", art.kind, course_index)
    placements.east[string.format("east_parkour_stage_%02d", course_index)] = placement(art.model, stage, scene_path)
end
placements.east.east_parkour_stage_12 = placement(
    "five_island_whitebox", "parkour_12", whitebox .. "walk_geometry/walk_parkour_12", "walk_parkour_12"
)

for index = 1, 4 do
    local checkpoint = string.format("parkour_flag_%02d", index)
    placements.east["east_" .. checkpoint] = placement(
        "star_checkpoint_flag", checkpoint, parkour .. string.format("flag_%02d", index)
    )
    local fishing_anchor = string.format("south_fishing_%02d", index)
    -- The imported dock was placed facing the island, reversing its GLB's pad order.
    local pad = string.format("fishing_pad_%02d", 5 - index)
    placements.south[fishing_anchor] = placement("star_sea_fishing_dock", fishing_anchor, dock .. "/" .. pad, pad)
end

local bell_colors = { "pink", "blue", "celadon", "gold", "purple" }
local islands = { "main", "east", "west", "south", "north" }
for index, island in ipairs(islands) do
    local bell = "Bell_" .. index
    local slot = string.format("Slot_%02d", index)
    local altar_anchor = "north_altar_slot_" .. index
    placements.west["west_bell_" .. index] =
        placement("cat_bell_puzzle", "chime_" .. bell_colors[index], puzzle .. "/" .. bell, bell)
    placements.north[altar_anchor] = placement("stargazing_altar", altar_anchor, altar .. "/" .. slot, slot)
    local cat = string.format("sleeping_cat_%02d", index)
    placements[island][cat] = placement("sleeping_starlight_kitten", cat, scenery[island] .. island .. "_sleeping_star_cat")
end

-- Selectors are relative to the GLB in model_paths. An empty table selects its root.
-- Personal-library IDs and prefab resource IDs require separate editor evidence.
local expansion = {
    catalog = "art/models/star_candy_pack/manifest.json",
    editor_binding = "authoring_archived",
    scene_layout = "scenes/expansion_e2_layout.json",
    model_bindings = {
        startrack_coaster_station = { boarding = "PlatformBoarding", track_in = "StationTrackIn", track_out = "StationTrackOut" },
        startrack_coaster_train = {
            cars = { "Car_Lead", "Car_Middle", "Car_Tail" }, seats = { "Seat_Lead", "Seat_Middle", "Seat_Tail" },
            forward = "TrainForward", rail_contact = "TrainRailContact",
        },
        startrack_coaster_star_gate = { center = "StarGateCenter", track_in = "StarGateTrackIn", track_out = "StarGateTrackOut" },
        starlight_floor_piano = {
            -- Physical keys in increasing local X. The score uses two diatonic octaves.
            keys = {
                { node = "Key_E3", note = "C4" },  { node = "Key_F3", note = "D4" },
                { node = "Key_Fs3", note = "E4" }, { node = "Key_G3", note = "F4" },
                { node = "Key_Gs3", note = "G4" }, { node = "Key_A3", note = "A4" },
                { node = "Key_As3", note = "B4" }, { node = "Key_B3", note = "C5" },
                { node = "Key_C4", note = "D5" },  { node = "Key_Cs4", note = "E5" },
                { node = "Key_D4", note = "F5" },  { node = "Key_Ds4", note = "G5" },
                { node = "Key_E4", note = "A5" },  { node = "Key_F4", note = "B5" },
            },
        },
        cloud_bumper_car = { driver_seat = "BumperDriverSeat" },
        candy_bumper_arena_fence = { center = "ArenaCenter", entrance = "ArenaEntry" },
        starlight_farm_plot = { plant = "PlantCenter" },
        glowing_starberry_cluster = {}, cloud_star_pumpkin = {}, smiling_golden_sunflower = {},
        pet_starlight_nest = { cushion = "NestCushion" },
        cat_dessert_house = { entrance = "DessertEntrance", hinge = "DessertDoorHinge", interior = "DessertInterior" },
        star_dream_hot_air_balloon = { center = "BalloonCenter", passenger = "BasketPassenger" },
        star_sea_cave_arch = { threshold = "CaveThreshold" },
        star_crystal_cluster = {},
        cave_bounce_mushroom = { top = "MushroomBounceTop" },
        star_cat_plaza_fountain = { center = "FountainCenter", star = "FountainCatStar" },
        street_lamp_garland = { left = "GarlandPostLeft", right = "GarlandPostRight" },
        star_cloud_milk_tea_stand = { counter = "MilkTeaCounter" },
        star_sugar_art_stand = { counter = "SugarCounter" },
        lucky_star_capsule_machine = { crank = "CapsuleCrank" },
        thousand_wish_glow_tree = { approach = "WishTreeApproach" },
        npc_lamp_chef_cat = {
            head = "npc_lamp_chef_cat_Head",
            left_arm = "npc_lamp_chef_cat_Arm_L", right_arm = "npc_lamp_chef_cat_Arm_R",
        },
        npc_farm_cloud_rabbit = {
            head = "npc_farm_cloud_rabbit_Head",
            left_arm = "npc_farm_cloud_rabbit_Arm_L", right_arm = "npc_farm_cloud_rabbit_Arm_R",
            hat = "RabbitStrawHat", basket = "RabbitHarvestBasket",
        },
        npc_harbor_seal_captain = {
            head = "npc_harbor_seal_captain_Head",
            left_arm = "npc_harbor_seal_captain_Arm_L", right_arm = "npc_harbor_seal_captain_Arm_R",
            hat = "SailorCap",
        },
        npc_amusement_fox_director = {
            head = "npc_amusement_fox_director_Head",
            left_arm = "npc_amusement_fox_director_Arm_L", right_arm = "npc_amusement_fox_director_Arm_R",
            hat = "FoxStarTopHat",
        },
        npc_stargazing_owl_priest = {
            head = "npc_stargazing_owl_priest_Head",
            left_arm = "npc_stargazing_owl_priest_Arm_L", right_arm = "npc_stargazing_owl_priest_Arm_R",
        },
    },
    reuse = {
        portal = "star_gate_portal", photo_marker = "star_moon_floor_rune", tree = "starlight_tree",
        flowers = "starflower_cluster", distant_cloud = "marshmallow_cloud_cluster",
        lamp = "cat_moon_streetlamp", bench = "caramel_loveseat", mushrooms = "starlight_mushroom_cluster",
    },
    pending_visuals = {
        headwear_cat_ears = { kind = "headwear" }, headwear_star_crown = { kind = "headwear" },
        headwear_cloud_hat = { kind = "headwear" },
        trail_kite_prism = { kind = "trail" }, trail_kart_prism = { kind = "trail" },
        skin_kite_rainbow = { kind = "mount_skin", base_model = "mount_star_kite" },
        diamond_sleeping_star_cat = { kind = "material_variant", base_model = "sleeping_starlight_kitten" },
    },
}

return {
    model_paths = model_paths,
    expansion = expansion,
    placements = placements,
    scene_layout = "scenes/phase2_layout.json",
    decorative_reuse = {
        curio_craft_lantern = { model = "lnt_star_palace", reason = "百工珍藏灯缺独立精模，复用星宫天灯外壳" },
    },
    noncolliding_models = {
        marshmallow_cloud_cluster = true,
        star_cloud_whale = true,
    },
    noncolliding_nodes = { north_armillary = true },
    action_assets = {
        avatar_actions = { personal_asset_id = "12808330747138", clip_count = 6 },
    },
    editor = {
        cli_version = "2.0.1",
        project_name = "星潮萌岛奇幻浮空大世界",
        world_id = "12815278255874",
        workspace_id = "workspace_zzqe8o7t",
        models = editor_models,
    },
    blend_sources = {
        "art/models/parkour/candy/candy_parkour.blend",
        "art/models/parkour/star_tide_parkour.blend",
        "art/models/pet_playground/pet_playground.blend",
        "art/models/sleeping_starlight_kitten.blend",
        "art/models/star_sea_catches/star_sea_catches.blend",
        "art/models/star_sea_fishing_dock.blend",
        "art/models/starlight_asset_pack/starlight_assets.blend",
        "art/models/starlight_mushroom_cluster.blend",
        "art/models/starlight_pets/star_tide_pets.blend",
        "art/models/starlight_props/star_tide_props.blend",
        "art/models/starlight_scenery/starlight_scenery.blend",
        "art/models/star_candy_pack/star_candy_assets.blend",
        "art/models/interconnect/storybook_wood_wayfinder.blend",
        "art/models/interconnect/starwind_lift_plinth.blend",
    },
    prefab_archives = {
        "scenes/pre_parkour_backup.wprefab",
        "scenes/star_trail_ferris.wprefab",
        "scenes/stargazing_altar.wprefab",
        "scenes/phase2_islands/main.wprefab",
        "scenes/phase2_islands/east.wprefab",
        "scenes/phase2_islands/west.wprefab",
        "scenes/phase2_islands/south.wprefab",
        "scenes/phase2_islands/north.wprefab",
    },
    model_bundle = "art/models/starlight_props/starlight_props.zip",
    candy_model_bundle = "art/models/star_candy_pack/star_candy_pack.zip",
}
end)()

local ExpansionWorld = (function()
local U = CS.UnityEngine
local Lifetime = SharedLifetime
local World = {}

function World.find(name)
    local node = U.GameObject.Find(name)
    return Lifetime.alive(node) and node.transform or nil
end

function World.child(root, name)
    if not root then return end
    if root.name == name then return root end
    local direct = root:Find(name)
    if direct then return direct end
    for i = 0, root.childCount - 1 do
        local found = World.child(root:GetChild(i),name)
        if found then return found end
    end
end

function World.workshop()
    local host = U.GameObject.Find("星潮萌岛五岛白盒")
    if not Lifetime.alive(host) then return end
    local binding = host:GetDouyinScript("lantern_workshop.lua")
    return binding and binding.script
end

function World.server_time()
    local ok, value = pcall(CS.DouyinUtility.GetServerUnixTime)
    local stamp = ok and tonumber(value)
    return stamp and stamp > 0 and stamp or nil
end

function World.preview()
    return U.Application.isEditor or U.Application.platform == U.RuntimePlatform.WebGLPlayer
end

function World.can_act(actor)
    return actor and actor.isLocal and Lifetime.alive(actor.gameObject) and actor:CanMove()
        and not actor:IsSitting() and not actor:IsFlying() and not CS.DouyinCameraService.IsPhotographMode()
end

function World.primitive(name, kind, parent, material, scale)
    local node = U.GameObject.CreatePrimitive(kind)
    node.name = name
    local collider = node:GetComponent(typeof(U.Collider))
    if collider then collider.enabled = false; U.Object.Destroy(collider) end
    local renderer = node:GetComponent(typeof(U.Renderer))
    renderer.sharedMaterial = material
    renderer.shadowCastingMode = U.Rendering.ShadowCastingMode.Off
    if parent then node.transform:SetParent(parent, false) end
    node.transform.localScale = scale
    return node
end

function World.material(color)
    local shader = U.Shader.Find("Standard") or U.Shader.Find("Sprites/Default")
    local material = Lifetime.keep(U.Material(shader))
    material.color = color
    return material
end

return World
end)()

local ExpansionRewards = (function()
local Registry = WorldRegistry

local Rewards = {}
local currency = "coin_star"
local coin_cap = Registry.items[currency].max_stack
local capsule_price, cave_bonus = 5, 80
local cave_title = "title_hidden_starseeker"
local titles = {
    { id = "title_island_star", name = "全岛最靓的仔" },
    { id = "title_lucky_star", name = "欧皇附体" },
    { id = "title_star_cat_keeper", name = "星猫饲养员" },
    { id = "title_cloud_napper", name = "云朵午睡冠军" },
    { id = "title_candy_scout", name = "糖果侦察员" },
    { id = "title_lantern_delivery", name = "星光速递员" },
}
local names = { [cave_title] = "秘境寻星者" }
for _, title in ipairs(titles) do names[title.id] = title.name end
Rewards.titles = titles
Rewards.cave_title = cave_title

local function fields(value)
    return type(value) == "table" and value or {}
end

function Rewards.title_name(id)
    return names[id]
end

function Rewards.restore(raw)
    if type(raw) ~= "table" then return end
    local record, owned = { titles = {} }, fields(raw.titles)
    if raw.cave_rewarded == true then
        record.cave_rewarded = true
        record.titles[cave_title] = true
    end
    if raw.rainbow_kite == true and record.cave_rewarded then record.rainbow_kite = true end
    for _, title in ipairs(titles) do
        if owned[title.id] == true then record.titles[title.id] = true end
    end
    if record.titles[raw.worn_title] then record.worn_title = raw.worn_title end
    return record
end

function Rewards.check_ultimate(profile)
    if type(profile) ~= "table" or profile.mount_unlocked ~= true or profile.island6_coaster_completed ~= true then
        return false
    end
    local record, farm = profile.expansion_e4, fields(profile.island7_farm)
    local coins = farm.pet_coins_collected
    if type(record) ~= "table" or not record.cave_rewarded or record.rainbow_kite
        or type(coins) ~= "number" or coins < 1 then return false end
    record.rainbow_kite = true
    return true
end

local function wallet(profile)
    local inventory = type(profile) == "table" and profile.inventory_map
    local amount = fields(inventory)[currency]
    if type(amount) == "number" and math.tointeger(amount) and amount >= 0 and amount <= coin_cap then
        return inventory, amount
    end
end

function Rewards.claim_cave(profile)
    local inventory, amount = wallet(profile)
    if not inventory then return nil, "profile" end
    local record = profile.expansion_e4 or Rewards.restore({})
    if record.cave_rewarded then return nil, "claimed" end
    if amount + cave_bonus > coin_cap then return nil, "full" end
    inventory[currency] = amount + cave_bonus
    record.cave_rewarded, record.titles[cave_title], record.worn_title = true, true, cave_title
    profile.expansion_e4 = record
    return { coins = cave_bonus, id = cave_title, name = names[cave_title], ultimate = Rewards.check_ultimate(profile) }
end

function Rewards.draw_title(profile, pick)
    local inventory, amount = wallet(profile)
    if not inventory then return nil, "profile" end
    local record = profile.expansion_e4 or Rewards.restore({})
    local available = {}
    for _, title in ipairs(titles) do
        if not record.titles[title.id] then available[#available+1] = title end
    end
    if #available == 0 then return nil, "complete" end
    if amount < capsule_price then return nil, "coins" end
    local title = available[(pick or math.random)(#available)]
    if not title then return nil, "pick" end
    inventory[currency] = amount - capsule_price
    record.titles[title.id], record.worn_title = true, title.id
    profile.expansion_e4 = record
    return { id = title.id, name = title.name, coins = capsule_price }
end

return Rewards
end)()

local ExpansionPhoto = (function()
local World = ExpansionWorld
local Hud = ExpansionHUD
local Lifetime = SharedLifetime
local U, UI, Cameras = CS.UnityEngine, CS.DouyinUIService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion

local Photo = {}
Photo.__index = Photo

function Photo.new()
    return setmetatable({}, Photo)
end

local function hide_hud(owner, defer)
    local game = UI.HideUI()
    if game then defer(function() UI.ShowUI(game) end) end
    local native = UI.HideNativeUI()
    if native then defer(function() UI.ShowNativeUI(native) end) end
    local canvases = U.Object.FindObjectsOfType(typeof(U.Canvas))
    for i = 0, canvases.Length - 1 do
        local canvas = canvases[i]
        if canvas.gameObject ~= owner and canvas.enabled then
            canvas.enabled = false
            defer(function() if Lifetime.alive(canvas) then canvas.enabled = true end end)
        end
    end
end

local function create_view(main, focus, eye, key, defer)
    local object = U.GameObject(key)
    defer(function()
        if Lifetime.alive(object) then object:SetActive(false); U.Object.Destroy(object) end
    end)
    object:SetActive(false)
    local camera = object:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.targetTexture = nil
    camera.depth, camera.orthographic = main.depth + 1, false
    camera.nearClipPlane, camera.fieldOfView = .12, 54
    object.transform.position = eye
    object.transform.rotation = Q.LookRotation(focus - eye, V.up)
    object:SetActive(true)
    defer(function() if Lifetime.alive(main) then main.enabled = true end end)
    main.enabled = false
end

function Photo:open(actor, aim, offset, owner, key)
    if self.shot or not World.can_act(actor) or not Lifetime.alive(owner) then return false end
    local main = Cameras.GetCamera()
    if not Lifetime.alive(main) or not main.enabled then return false end
    local subject = actor.position + V(0, 1.12, 0)
    local focus = V.Lerp(subject, aim, .28)
    local eye = subject + offset
    if (focus - eye).sqrMagnitude < .25 then return false end
    local shot = { actor = actor, key = key, releases = {} }
    self.shot = shot
    local function defer(release) shot.releases[#shot.releases+1] = release end
    local ok = pcall(function()
        local rotation, player = actor.rotation, actor.gameObject
        actor:StopMove()
        defer(function() if Lifetime.alive(player) then actor:Immobilize(false) end end)
        actor:Immobilize(true)
        defer(function() if Lifetime.alive(player) then actor.rotation = rotation end end)
        local face = eye - subject
        actor.rotation = Q.LookRotation(V(face.x, 0, face.z), V.up)
        create_view(main, focus, eye, key, defer)
        hide_hud(owner, defer)
    end)
    if not ok then self:close() end
    return ok
end

function Photo:is_open()
    return self.shot ~= nil
end

function Photo:draw(hud, screen)
    local shot = self.shot
    if not shot then return end
    if not screen or U.Input.GetKeyDown(U.KeyCode.Escape) then self:close(); return end
    hud:button("E4LeavePhoto_"..shot.key, "退出留影", screen.left, screen.top, 114, 56, Hud.peach,
        function() self:close() end)
end

function Photo:close()
    local shot = self.shot
    if not shot then return true end
    for i = #shot.releases, 1, -1 do
        if pcall(shot.releases[i]) then table.remove(shot.releases, i) end
    end
    if #shot.releases == 0 then
        self.shot = nil
        return true
    end
    return false
end

return Photo
end)()

local MarketRules = (function()
local Market = { tea_seconds = 60, sugar_seconds = 8, npc_radius = 3 }

-- Positions let the host limit queries to the part of the streamed world the player has reached.
Market.sites = {
    { id="E4MilkTea", root="plaza_milk_tea", model="star_cloud_milk_tea_stand", anchor="counter",
        position={15,0,3.13}, text="免费领奶茶", color="mint" },
    { id="E4SugarArt", root="plaza_sugar_art", model="star_sugar_art_stand", anchor="counter",
        position={25,0,2.84}, text="来一份糖画", color="peach" },
    { id="E4Capsule", root="plaza_capsule_machine", model="lucky_star_capsule_machine", anchor="crank",
        position={32,1.098,4.561}, text="扭蛋 · 5 星光币", color="gold" },
    { id="E4WishLeaves", root="plaza_thousand_wish_tree", model="thousand_wish_glow_tree", anchor="approach",
        position={26,0,36.15}, text="摇落星叶", color="peach" },
    { id="E4Spot08", root="spot_08", position={26,0,32}, text="Spot 08 · 拍照", color="gold" },
    { id="E4Talk", root="plaza_lamp_chef", model="npc_lamp_chef_cat", position={-17,0,15},
        name="灯厨猫", tip="带上棉花糖云晶和琉璃星片来炼灯。", head_clearance=.99 },
    { id="E4Talk", root="farm_cloud_rabbit", model="npc_farm_cloud_rabbit", position={-142.1,-4,129},
        name="农场云兔", tip="播种后记得浇水，45 秒后就能摘星果。", head_clearance=.84 },
    { id="E4Talk", root="south_harbor_captain", model="npc_harbor_seal_captain", position={-9,-11.94,194},
        name="海豹船长", tip="码头可以钓鱼，沿岸往东就是水晶洞。", head_clearance=.82 },
    { id="E4Talk", root="carnival_fox_director", model="npc_amusement_fox_director", position={140.4,24,-126.8},
        name="狐狸园长", tip="去踩踩星光钢琴，脚下每格都有一个音。", head_clearance=.99 },
    { id="E4Talk", root="north_stargazing_owl", model="npc_stargazing_owl_priest", position={14,32,-144},
        name="观星猫头鹰祭司", tip="点亮观星祭坛的印记，就能唤出星空表演。", head_clearance=.86 },
}

-- Traces for the pulled-sugar animal silhouettes, in a 32-by-32 square.
Market.sugar_animals = {
    { name="星猫", outline={16,8, 8,9, 4,14, 4,28, 11,23, 21,23, 28,28, 28,14, 24,9, 16,8} },
    { name="云兔", outline={16,8, 9,9, 5,13, 5,17, 9,22, 8,29, 10,31, 13,30, 14,23,
        18,23, 19,30, 22,31, 24,29, 23,22, 27,17, 27,13, 23,9, 16,8} },
    { name="铃狐", outline={16,8, 4,14, 4,27, 13,21, 19,21, 28,27, 28,14, 16,8} },
    { name="海豹", outline={16,8, 10,8, 6,11, 4,15, 4,21, 8,25, 12,27, 20,27, 24,25,
        28,21, 28,15, 26,11, 22,8, 16,8} },
    { name="猫头鹰", outline={16,8, 9,9, 5,14, 5,22, 7,26, 11,23, 16,24, 21,23,
        25,26, 27,22, 27,14, 23,9, 16,8} },
}

return Market
end)()

local Manifest = AssetManifest
local Market = MarketRules
local Rewards = ExpansionRewards
local Hud = ExpansionHUD
local World = ExpansionWorld
local Photo = ExpansionPhoto
local Lifetime = SharedLifetime
local log = require("official.core.logger").create("plaza-market")
local U, Actors, Camera = CS.UnityEngine, CS.DouyinActorService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion
local bindings = Manifest.expansion.model_bindings
local sites, actions, sugar_sprites = {}, {}, {}
local hud, player_labels, npc_labels, photo, tree, actor, head, title
local current_npc, tea, sugar, leaves, leaf_material, crank, cup_materials, notice
local next_sample, next_bind, paused, suspended = 0, 0, false, false
local last_frame, focused, focus_lost_at

local white = U.Color(1,1,1,1)
local night = U.Color(.15,.10,.26,.95)
local leaf_colors = { U.Color32(255,211,114,255), U.Color32(255,168,208,255), U.Color32(255,238,170,255) }

local function visible(object, on)
    if Lifetime.alive(object) and object.activeSelf ~= on then object:SetActive(on) end
end

local function clear_tea()
    if tea then
        if Lifetime.alive(tea.cup) then U.Object.Destroy(tea.cup) end
        tea = nil
    end
end

local function clear_leaves()
    if leaves then
        if Lifetime.alive(leaves.root) then
            visible(leaves.root, false)
            U.Object.Destroy(leaves.root)
        end
        leaves = nil
    end
end

local function reset_npc()
    if not current_npc then return end
    if Lifetime.alive(current_npc.root) then current_npc.root.localScale = current_npc.scale end
    if current_npc.arm_rotation and Lifetime.alive(current_npc.arm) then
        current_npc.arm.localRotation = current_npc.arm_rotation
    end
    current_npc = nil
end

local function reset_crank()
    if not crank then return end
    if Lifetime.alive(crank.pivot) then crank.pivot.localRotation = crank.rotation end
    crank = nil
end

local function quiet(release_tea)
    if photo then photo:close() end
    reset_npc()
    reset_crank()
    clear_leaves()
    if release_tea then clear_tea() elseif tea then visible(tea.cup, false) end
    sugar, notice = nil, nil
    if hud then hud:hide() end
    if player_labels then visible(player_labels.root, false) end
    if npc_labels then visible(npc_labels.root, false) end
    next_sample = 0
end

local function guard(callback, ...)
    local ok, err = pcall(callback, ...)
    if not ok then
        log:warnOnce("market", tostring(err))
        pcall(quiet, true)
    end
end

local function bind_sites(position)
    local x, y, z = position.x, position.y, position.z
    for _, site in ipairs(sites) do
        local spec, root = site.spec, site.root
        local p = spec.position
        local close = (x-p[1])^2 + (y-p[2])^2 + (z-p[3])^2 < 14^2
        if close and not Lifetime.alive(root) then root = World.find(spec.root) end
        if close and Lifetime.alive(root) and (root ~= site.root or not Lifetime.alive(site.point)) then
            local model = spec.model and bindings[spec.model]
            site.root = root
            site.point = spec.anchor and World.child(root, model[spec.anchor]) or (not spec.anchor and root or nil)
            if spec.name then
                site.head = World.child(root, model.head)
                site.arm = World.child(root, model.right_arm)
            end
        end
    end
end

local function distance(position, site)
    if Lifetime.alive(site.point) and site.point.gameObject.activeInHierarchy then
        return (position - site.point.position).sqrMagnitude
    end
    return math.huge
end

local function nearest(position)
    local best, best_distance
    for _, site in ipairs(sites) do
        local squared = distance(position, site)
        if squared <= site.radius^2 and (not best or squared < best_distance) then
            best, best_distance = site, squared
        end
    end
    return best
end

local function texture(name, size, pixel)
    local pixels = {}
    for y=0,size-1 do
        for x=0,size-1 do pixels[#pixels+1] = string.char(pixel(x,y)) end
    end
    local result = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    result.name, result.wrapMode = name, U.TextureWrapMode.Clamp
    result:LoadRawTextureData(table.concat(pixels))
    result:Apply(false,true)
    return result
end

local function clamp(value)
    return math.max(0, math.min(1,value))
end

local function stroke_distance(x,y,path)
    local best = math.huge
    for i=1,#path-2,2 do
        local ax, ay = path[i],path[i+1]
        local dx, dy = path[i+2]-ax,path[i+3]-ay
        local t = clamp(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy))
        best = math.min(best,(x-ax-t*dx)^2+(y-ay-t*dy)^2)
    end
    return best
end

local function sugar_sprite(index)
    if sugar_sprites[index] then return sugar_sprites[index] end
    local outline = Market.sugar_animals[index].outline
    local stick, smile = {16,2,16,8}, {13,13,16,11,19,13}
    local icon = texture("E4SugarArtIcon"..index,32,function(x,y)
        local squared = math.min(stroke_distance(x,y,outline), stroke_distance(x,y,stick),
            stroke_distance(x,y,smile), (x-11)^2+(y-17)^2, (x-21)^2+(y-17)^2)
        local a = math.floor(255 * clamp(1.6-math.sqrt(squared)))
        return 255, 177 + 2*y, 95 + 3*y, a
    end)
    local sprite = Lifetime.keep(U.Sprite.Create(icon,U.Rect(0,0,32,32),U.Vector2(.5,.5)))
    sugar_sprites[index] = sprite
    return sprite
end

local function notify(text, now)
    notice = { text=text, until_at=now+2.6 }
end

local function loose_part(parent,name,kind,material,position,scale,angle)
    local part = World.primitive(name,kind,parent,material,scale)
    part.transform.localPosition = position
    part.transform.localRotation = Q.Euler(0,0,angle or 0)
end

local function find_hand(player)
    local bone = player:GetBoneTransform(U.HumanBodyBones.RightHand)
    if Lifetime.alive(bone) and bone ~= player.gameObject.transform then return bone end
end

local function assemble_cup(root,bone)
    if not cup_materials then
        local shader = assert(U.Shader.Find("Sprites/Default"),"missing glow shader")
        local glow = Lifetime.keep(U.Material(shader))
        glow.color = U.Color(.78,1,.96,1)
        cup_materials = { glow=glow, cream=World.material(U.Color(.99,.94,.82,1)),
            straw=World.material(U.Color(1,.39,.62,1)), tea=World.material(U.Color(.60,.95,.87,1)) }
    end
    local cup = U.GameObject("E4HeldMilkTea")
    tea.cup, tea.bone = cup,bone
    cup.transform:SetParent(bone, false)
    cup.transform.localPosition = V(0,.02,.04)
    local sample = World.child(root,"Little tea sample")
    local filter = sample and sample.gameObject:GetComponent(typeof(U.MeshFilter))
    local shape = U.PrimitiveType.Cylinder
    if Lifetime.alive(filter) and Lifetime.alive(filter.sharedMesh) then
        local body = U.GameObject("E4MilkTeaCupBody")
        body.transform:SetParent(cup.transform,false)
        body.transform.localPosition = V(0,-.12,0)
        body.transform.localScale = V.one*.85
        body:AddComponent(typeof(U.MeshFilter)).sharedMesh = filter.sharedMesh
        local renderer = body:AddComponent(typeof(U.MeshRenderer))
        renderer.sharedMaterial = cup_materials.tea
        renderer.shadowCastingMode = U.Rendering.ShadowCastingMode.Off
    else
        loose_part(cup.transform,"E4MilkTeaCupBody",shape,cup_materials.tea,V.zero,V(.26,.113,.26))
    end
    loose_part(cup.transform,"E4MilkTeaGlowRim",shape,cup_materials.glow,V(0,.099,0),V(.283,.012,.283))
    loose_part(cup.transform,"E4MilkTeaLid",shape,cup_materials.cream,V(0,.127,0),V(.27,.02,.27))
    loose_part(cup.transform,"E4CandyStraw",shape,cup_materials.straw,V(.038,.201,0),V(.034,.087,.034),-14)
    local light = cup:AddComponent(typeof(U.Light))
    light.type, light.color = U.LightType.Point, U.Color(.60,.98,.89,1)
    light.range, light.intensity, light.shadows = .76, .43, U.LightShadows.None
end

local function create_leaves()
    if not leaf_material then
        local shader = assert(U.Shader.Find("Sprites/Default"),"missing leaf shader")
        leaf_material = Lifetime.keep(U.Material(shader))
        leaf_material.mainTexture = texture("E4WishLeafSprite",32,function(x,y)
            local u,v = (x-15.5)/15.5,(y-15.5)/15.5
            local axis = math.abs(u-.14*v)
            local width = .68*(1-math.abs(v)^1.8)
            local edge = clamp((width-axis)*12)
            local glow = .30*clamp((width+.16-axis)*6)*(1-math.abs(v))
            local vein = clamp(1-axis*8) * edge
            return 255, 207+math.floor(48*vein), 155+math.floor(100*vein), math.floor(255*math.max(edge,glow))
        end)
    end
    local root = U.GameObject("E4FallingWishLeaves")
    leaves = { root=root, next_emit=0, index=0 }
    root:SetActive(false)
    root.transform:SetParent(tree.root,false)
    local particles = root:AddComponent(typeof(U.ParticleSystem))
    leaves.particles = particles
    local main = particles.main
    main.playOnAwake, main.maxParticles = false, 36
    main.simulationSpace = U.ParticleSystemSimulationSpace.World
    local emission = particles.emission
    emission.enabled = false
    root:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = leaf_material
    root:SetActive(true)
    particles:Play(false)
end

local function drop_leaves(count)
    if not leaves then create_leaves() end
    local emit, center = U.ParticleSystem.EmitParams(), tree.root.position
    for _=1,count do
        leaves.index=leaves.index+1
        local i = leaves.index
        local phase = i*2.399963
        emit.position = center + V(3.25*math.sin(phase),4.55+.33*(i%5),-2.38+.78*math.cos(phase))
        emit.velocity = V(.39*math.cos(phase),-.91-.065*(i%5),-.37+.22*math.sin(phase))
        emit.startSize, emit.startLifetime = .24+.045*(i%4), 3.45+.20*(i%4)
        emit.rotation, emit.angularVelocity = (i*69)%360, i%2==0 and 63 or -72
        emit.startColor = leaf_colors[1+i%#leaf_colors]
        leaves.particles:Emit(emit,1)
    end
end

local function update_leaves(position,now)
    if not Lifetime.alive(tree.root) or not tree.root.gameObject.activeInHierarchy
        or (position-tree.root.position).sqrMagnitude > 9^2 then
        clear_leaves()
        return
    end
    if not leaves or now>=leaves.next_emit then
        drop_leaves(leaves and 2 or 6)
        leaves.next_emit = now+.60
    end
end

actions.E4MilkTea = function(player,site,now)
    if tea then return end
    local bone = find_hand(player)
    if not bone then notify("角色加载中，稍后再领",now); return end
    tea = { until_at=now+Market.tea_seconds }
    assemble_cup(site.root,bone)
end

actions.E4SugarArt = function(_,_,now)
    local index = math.random(#Market.sugar_animals)
    sugar = { index=index, until_at=now+Market.sugar_seconds }
end

local capsule_messages = { coins="需要 5 星光币", complete="六款称号已集齐", profile="存档连接中" }
actions.E4Capsule = function(player,site,now)
    if crank then return end
    local work = World.workshop()
    if not work or not work.CommitExpansionProfile then notify(capsule_messages.profile,now); return end
    local reward, reason = work.CommitExpansionProfile(player,Rewards.draw_title)
    if not reward then notify(capsule_messages[reason] or "扭蛋暂时不可用",now); return end
    crank = { site=site, pivot=site.point, rotation=site.point.localRotation, started=now }
    title = reward.name
    notify("抽到称号 · "..reward.name,now)
end

actions.E4WishLeaves = function(_,_,now)
    if not leaves or now >= (leaves.next_burst or 0) then
        drop_leaves(12)
        leaves.next_burst = now+1.6
    end
end

actions.E4Spot08 = function(player,site,now)
    if not Lifetime.alive(tree.root) or not tree.root.gameObject.activeInHierarchy then
        notify("千愿树加载中",now)
        return
    end
    local aim = tree.root.position + V(0,5,0)
    local offset = site.point.position - player.position + V(1.1,1.50,-6.1)
    if photo:open(player,aim,offset,hud.root,"E4Spot08Camera") then
        if tea then visible(tea.cup,false) end
        visible(player_labels.root,false)
        visible(npc_labels.root,false)
        notice = nil
    else
        notify("暂时无法开启拍照",now)
    end
end

actions.E4Talk = function(_,site,now) site.wave_at = now end

local function press(site, now)
    local player = Actors.GetLocalActor()
    if not World.can_act(player) or photo:is_open() or distance(player.position,site)>site.radius^2 then return end
    actions[site.spec.id](player,site,now)
end

local function make_billboard(name,width,height)
    local board = Hud.new(name,248,guard,true,hud)
    local t = board.root.transform
    t.pivot, t.sizeDelta = U.Vector2(.5,0), U.Vector2(width,height)
    board.root:SetActive(false)
    return board
end

local function draw_player_labels()
    player_labels:begin_frame()
    if title then
        local width = math.min(232, math.max(122,(utf8.len(title) or 6)*22+28))
        player_labels:label("E4PlayerTitle",title,120-width/2,65,width,36,21,Hud.gold,night)
    end
    if sugar then
        local y = title and 9 or 54
        player_labels:shape("E4SugarBubble",28,y,184,47,night)
        local icon = player_labels:shape("E4SugarAnimal",35,y+2,41,41,white)
        icon.graphic.sprite = sugar_sprite(sugar.index)
        icon.graphic.type = U.UI.Image.Type.Simple
        player_labels:label("E4SugarName","糖画 · "..Market.sugar_animals[sugar.index].name,75,y+2,132,43,22,Hud.peach,night)
    end
    player_labels:end_frame()
end

local function draw_npc_labels(site)
    npc_labels:begin_frame()
    local spec = site.spec
    npc_labels:shape("E4NpcBubble",0,0,380,80,night)
    npc_labels:label("E4NpcBubbleName",spec.name,18,6,344,27,22,Hud.gold,night)
    npc_labels:label("E4NpcBubbleTip",spec.tip,12,36,356,36,23,Hud.ink,night)
    local tail = npc_labels:shape("E4NpcBubbleTail",183,72,14,14,night)
    tail.node.transform.localRotation = Q.Euler(0,0,-45)
    npc_labels:end_frame()
end

local function update_npc(target, now)
    local npc = target and target.spec.name and target or nil
    if current_npc == npc then return end
    reset_npc()
    current_npc = npc
    if npc then
        npc.wave_at, npc.scale = now,npc.root.localScale
        npc.arm_rotation = Lifetime.alive(npc.arm) and npc.arm.localRotation or nil
        draw_npc_labels(npc)
    end
end

local function draw_actions(screen,target,now)
    if tea and target and target.spec.id=="E4MilkTea" then target = nil end
    local width = math.min(tea and target and 384 or 234,screen.lane_right-screen.lane_left)
    if width < 120 then return end
    local x = math.max(screen.lane_left,math.min(screen.center-width/2,screen.lane_right-width))
    local y = screen.bottom-120
    local button_width = tea and target and (width-8)*.51 or width
    if target then
        local spec = target.spec
        hud:button(spec.id,spec.text or "打招呼",x,y,button_width,56,Hud[spec.color or "mint"],
            function(t) press(target,t) end)
    end
    if tea then
        local left = target and x+button_width+8 or x
        local remaining = math.max(0,math.ceil(tea.until_at-now))
        hud:button("E4PutAwayTea",("收起奶茶 · %d 秒"):format(remaining),left,y,width-(left-x),56,Hud.peach,
            function() if Actors.GetLocalActor()==actor and not photo:is_open() then clear_tea() end end)
    end
    if notice and now<notice.until_at then
        local w = math.min(325,screen.lane_right-screen.lane_left)
        local left = math.max(screen.lane_left,math.min(screen.center-w/2,screen.lane_right-w))
        hud:label("E4MarketNotice",notice.text,left,y-43,w,36,21,Hud.ink,night)
    end
end

local function update(now)
    local player = Actors.GetLocalActor()
    if not player or not player.isLocal or not Lifetime.alive(player.gameObject) then
        if actor then quiet(true) end
        actor, head, title = nil,nil,nil
        return
    end
    if actor~=player then
        quiet(true)
        actor, head, title, next_bind = player,nil,nil,0
    end
    if now>=next_bind then
        bind_sites(player.position)
        next_bind = now+.38
    end
    if not Lifetime.alive(head) or head==player.gameObject.transform then
        head = player:GetBoneTransform(U.HumanBodyBones.Head)
    end
    if tea and (now>=tea.until_at or not Lifetime.alive(tea.cup) or not Lifetime.alive(tea.bone)) then clear_tea() end
    if sugar and now>=sugar.until_at then sugar=nil end

    local work = World.workshop()
    local profile = work and work.GetExpansionProfile and work.GetExpansionProfile(player)
    local dressing = profile and profile.expansion_e4
    title = dressing and Rewards.title_name(dressing.worn_title)
    draw_player_labels()
    update_leaves(player.position,now)

    local screen = hud:begin_frame()
    if photo:is_open() then
        reset_npc()
        reset_crank()
        if screen then photo:draw(hud,screen) else photo:close() end
    else
        local target = World.can_act(player) and nearest(player.position) or nil
        update_npc(target,now)
        if crank and target~=crank.site then reset_crank() end
        if screen and World.can_act(player) then draw_actions(screen,target,now) end
    end
    hud:end_frame()
end

local function orient(board, camera, point)
    if not point then visible(board.root,false); return end
    local t, lens = board.root.transform,camera.transform
    local distance = (lens.position-point).magnitude
    t.position, t.rotation = point,lens.rotation
    t.localScale = V.one*math.max(.0035,math.min(.009,distance*.00127))
    visible(board.root,true)
end

local function late_update(now)
    if not actor or not Lifetime.alive(actor.gameObject) then return end
    local taking_photo = photo:is_open() or Camera.IsPhotographMode()
    if tea then
        local cup = tea.cup
        if Lifetime.alive(cup) then
            cup.transform.rotation = Q.Euler(0,actor.rotation.eulerAngles.y,0)
            visible(cup,not taking_photo)
        end
    end
    if crank then
        local t = (now-crank.started)/.82
        if t>=1 or not Lifetime.alive(crank.pivot) then reset_crank()
        else crank.pivot.localRotation = crank.rotation*Q.Euler(0,0,360*(1-(1-t)^2)) end
    end
    local camera = not taking_photo and (title or sugar or current_npc) and Camera.GetCamera() or nil
    if not Lifetime.alive(camera) then
        visible(player_labels.root,false)
        visible(npc_labels.root,false)
        return
    end
    local player_point
    if title or sugar then
        if Lifetime.alive(head) and head~=actor.gameObject.transform then
            player_point = head.position + V(0,.36,0)
        else
            player_point = actor.position + V(0,2.1,0)
        end
    end
    orient(player_labels,camera,player_point)
    local npc_point, npc = nil, current_npc
    if npc and Lifetime.alive(npc.root) then
        local breath = math.sin((now-npc.wave_at)*2.8)
        local scale = npc.scale
        npc.root.localScale = V(scale.x*(1-.008*breath),scale.y*(1+.022*breath),scale.z*(1-.008*breath))
        if Lifetime.alive(npc.arm) and npc.arm_rotation then
            local t = now-npc.wave_at
            local weight = clamp(t/.26) * clamp((1.64-t)/.42)
            npc.arm.localRotation = npc.arm_rotation * Q.Euler(0,0,-breath*2-weight*(67+11*math.sin(t*13)))
        end
        npc_point = Lifetime.alive(npc.head) and npc.head.position+V(0,npc.spec.head_clearance,0)
            or npc.root.position+V(0,2.28,0)
    end
    orient(npc_labels,camera,npc_point)
end

function Start()
    for _, spec in ipairs(Market.sites) do
        local site = { spec=spec, radius=spec.name and Market.npc_radius or (spec.id=="E4Spot08" and 2.6 or 3.1) }
        sites[#sites+1] = site
        if spec.id=="E4WishLeaves" then tree=site end
    end
    photo = Photo.new()
    hud = Hud.new("E4MarketHUD",248,guard)
    player_labels = make_billboard("E4PlayerOverhead",240,102)
    npc_labels = make_billboard("E4NpcOverhead",380,87)
end

function Update()
    if not hud or paused then return end
    local now, focus = U.Time.realtimeSinceStartup, U.Application.isFocused
    if focus then focus_lost_at = nil elseif focused then focus_lost_at = now end
    local frame_gap = last_frame and now-last_frame>1.6
    last_frame, focused = now,focus
    if frame_gap or (focus_lost_at and now-focus_lost_at>.25) then
        if not suspended then quiet(false) end
        suspended = true
        return
    end
    suspended = false
    if now>=next_sample then
        next_sample = now+.10
        guard(update,now)
    end
end

function LateUpdate()
    if hud and not suspended and not paused then guard(late_update,U.Time.realtimeSinceStartup) end
end

function OnApplicationPause(value)
    paused = value
    if paused then quiet(false) end
end

function OnActorDespawned(player)
    if player and player.isLocal then
        quiet(true)
        actor, head, title = nil,nil,nil
    end
end

function OnActorRespawn(player) OnActorDespawned(player) end

function OnDisable() quiet(true) end
function OnDestroy() quiet(true); Lifetime.dispose() end
