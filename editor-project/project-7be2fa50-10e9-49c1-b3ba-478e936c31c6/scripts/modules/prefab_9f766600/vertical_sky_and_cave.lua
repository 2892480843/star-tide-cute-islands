---@id 7a38c684-8730-4100-99da-71c31f1830db
---@referenceName vertical_sky_and_cave.lua

---@displayName 星梦巡航与瀑布秘境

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
    width=588, height=1457,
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
        [12289] = { 96, 34.000 },
        [19968] = { 97, 34.000 },
        [19969] = { 98, 34.000 },
        [19977] = { 99, 34.000 },
        [19978] = { 100, 34.000 },
        [19981] = { 101, 34.000 },
        [19982] = { 102, 34.000 },
        [19990] = { 103, 34.000 },
        [19996] = { 104, 34.000 },
        [20013] = { 105, 34.000 },
        [20027] = { 106, 34.000 },
        [20048] = { 107, 34.000 },
        [20107] = { 108, 34.000 },
        [20113] = { 109, 34.000 },
        [20116] = { 110, 34.000 },
        [20170] = { 111, 34.000 },
        [20174] = { 112, 34.000 },
        [20180] = { 113, 34.000 },
        [20195] = { 114, 34.000 },
        [20202] = { 115, 34.000 },
        [20221] = { 116, 34.000 },
        [20254] = { 117, 34.000 },
        [20307] = { 118, 34.000 },
        [20316] = { 119, 34.000 },
        [20390] = { 120, 34.000 },
        [20391] = { 121, 34.000 },
        [20809] = { 122, 34.000 },
        [20820] = { 123, 34.000 },
        [20840] = { 124, 34.000 },
        [20845] = { 125, 34.000 },
        [20859] = { 126, 34.000 },
        [20869] = { 127, 34.000 },
        [20877] = { 128, 34.000 },
        [20891] = { 129, 34.000 },
        [20892] = { 130, 34.000 },
        [20896] = { 131, 34.000 },
        [20923] = { 132, 34.000 },
        [20986] = { 133, 34.000 },
        [20998] = { 134, 34.000 },
        [21069] = { 135, 34.000 },
        [21160] = { 136, 34.000 },
        [21271] = { 137, 34.000 },
        [21315] = { 138, 34.000 },
        [21320] = { 139, 34.000 },
        [21335] = { 140, 34.000 },
        [21345] = { 141, 34.000 },
        [21451] = { 142, 34.000 },
        [21457] = { 143, 34.000 },
        [21462] = { 144, 34.000 },
        [21487] = { 145, 34.000 },
        [21488] = { 146, 34.000 },
        [21491] = { 147, 34.000 },
        [21516] = { 148, 34.000 },
        [21518] = { 149, 34.000 },
        [21521] = { 150, 34.000 },
        [21548] = { 151, 34.000 },
        [21592] = { 152, 34.000 },
        [21644] = { 153, 34.000 },
        [21796] = { 154, 34.000 },
        [22238] = { 155, 34.000 },
        [22242] = { 156, 34.000 },
        [22312] = { 157, 34.000 },
        [22330] = { 158, 34.000 },
        [22343] = { 159, 34.000 },
        [22346] = { 160, 34.000 },
        [22363] = { 161, 34.000 },
        [22402] = { 162, 34.000 },
        [22659] = { 163, 34.000 },
        [22771] = { 164, 34.000 },
        [22797] = { 165, 34.000 },
        [22806] = { 166, 34.000 },
        [22812] = { 167, 34.000 },
        [22823] = { 168, 34.000 },
        [22825] = { 169, 34.000 },
        [22855] = { 170, 34.000 },
        [22909] = { 171, 34.000 },
        [23043] = { 172, 34.000 },
        [23376] = { 173, 34.000 },
        [23384] = { 174, 34.000 },
        [23433] = { 175, 34.000 },
        [23453] = { 176, 34.000 },
        [23456] = { 177, 34.000 },
        [23467] = { 178, 34.000 },
        [23500] = { 179, 34.000 },
        [23519] = { 180, 34.000 },
        [23547] = { 181, 34.000 },
        [23567] = { 182, 34.000 },
        [23614] = { 183, 34.000 },
        [23631] = { 184, 34.000 },
        [23665] = { 185, 34.000 },
        [23681] = { 186, 34.000 },
        [23707] = { 187, 34.000 },
        [23736] = { 188, 34.000 },
        [24033] = { 189, 34.000 },
        [24037] = { 190, 34.000 },
        [24038] = { 191, 34.000 },
        [24039] = { 192, 34.000 },
        [24050] = { 193, 34.000 },
        [24065] = { 194, 34.000 },
        [24066] = { 195, 34.000 },
        [24067] = { 196, 34.000 },
        [24120] = { 197, 34.000 },
        [24125] = { 198, 34.000 },
        [24179] = { 199, 34.000 },
        [24187] = { 200, 34.000 },
        [24230] = { 201, 34.000 },
        [24266] = { 202, 34.000 },
        [24320] = { 203, 34.000 },
        [24377] = { 204, 34.000 },
        [24425] = { 205, 34.000 },
        [24433] = { 206, 34.000 },
        [24448] = { 207, 34.000 },
        [24471] = { 208, 34.000 },
        [24494] = { 209, 34.000 },
        [24515] = { 210, 34.000 },
        [24517] = { 211, 34.000 },
        [24635] = { 212, 34.000 },
        [24700] = { 213, 34.000 },
        [24863] = { 214, 34.000 },
        [24895] = { 215, 34.000 },
        [25171] = { 216, 34.000 },
        [25214] = { 217, 34.000 },
        [25235] = { 218, 34.000 },
        [25269] = { 219, 34.000 },
        [25302] = { 220, 34.000 },
        [25343] = { 221, 34.000 },
        [25353] = { 222, 34.000 },
        [25423] = { 223, 34.000 },
        [25490] = { 224, 34.000 },
        [25552] = { 225, 34.000 },
        [25705] = { 226, 34.000 },
        [25910] = { 227, 34.000 },
        [25918] = { 228, 34.000 },
        [26085] = { 229, 34.000 },
        [26102] = { 230, 34.000 },
        [26126] = { 231, 34.000 },
        [26143] = { 232, 34.000 },
        [26230] = { 233, 34.000 },
        [26242] = { 234, 34.000 },
        [26262] = { 235, 34.000 },
        [26292] = { 236, 34.000 },
        [26368] = { 237, 34.000 },
        [26376] = { 238, 34.000 },
        [26421] = { 239, 34.000 },
        [26426] = { 240, 34.000 },
        [26469] = { 241, 34.000 },
        [26495] = { 242, 34.000 },
        [26497] = { 243, 34.000 },
        [26522] = { 244, 34.000 },
        [26524] = { 245, 34.000 },
        [26639] = { 246, 34.000 },
        [26641] = { 247, 34.000 },
        [26684] = { 248, 34.000 },
        [26691] = { 249, 34.000 },
        [26723] = { 250, 34.000 },
        [26725] = { 251, 34.000 },
        [26790] = { 252, 34.000 },
        [26825] = { 253, 34.000 },
        [27004] = { 254, 34.000 },
        [27169] = { 255, 34.000 },
        [27431] = { 256, 34.000 },
        [27491] = { 257, 34.000 },
        [27493] = { 258, 34.000 },
        [27573] = { 259, 34.000 },
        [27597] = { 260, 34.000 },
        [27668] = { 261, 34.000 },
        [27700] = { 262, 34.000 },
        [27728] = { 263, 34.000 },
        [27785] = { 264, 34.000 },
        [27827] = { 265, 34.000 },
        [27839] = { 266, 34.000 },
        [27849] = { 267, 34.000 },
        [27850] = { 268, 34.000 },
        [27934] = { 269, 34.000 },
        [27969] = { 270, 34.000 },
        [28014] = { 271, 34.000 },
        [28023] = { 272, 34.000 },
        [28165] = { 273, 34.000 },
        [28216] = { 274, 34.000 },
        [28286] = { 275, 34.000 },
        [28369] = { 276, 34.000 },
        [28385] = { 277, 34.000 },
        [28526] = { 278, 34.000 },
        [28689] = { 279, 34.000 },
        [28779] = { 280, 34.000 },
        [28783] = { 281, 34.000 },
        [28789] = { 282, 34.000 },
        [28843] = { 283, 34.000 },
        [28860] = { 284, 34.000 },
        [28902] = { 285, 34.000 },
        [28909] = { 286, 34.000 },
        [29190] = { 287, 34.000 },
        [29233] = { 288, 34.000 },
        [29255] = { 289, 34.000 },
        [29260] = { 290, 34.000 },
        [29392] = { 291, 34.000 },
        [29420] = { 292, 34.000 },
        [29483] = { 293, 34.000 },
        [29616] = { 294, 34.000 },
        [29645] = { 295, 34.000 },
        [29699] = { 296, 34.000 },
        [29705] = { 297, 34.000 },
        [29827] = { 298, 34.000 },
        [29916] = { 299, 34.000 },
        [29992] = { 300, 34.000 },
        [30028] = { 301, 34.000 },
        [30041] = { 302, 34.000 },
        [30331] = { 303, 34.000 },
        [30333] = { 304, 34.000 },
        [30334] = { 305, 34.000 },
        [30340] = { 306, 34.000 },
        [30343] = { 307, 34.000 },
        [30382] = { 308, 34.000 },
        [30415] = { 309, 34.000 },
        [30418] = { 310, 34.000 },
        [30456] = { 311, 34.000 },
        [30528] = { 312, 34.000 },
        [30561] = { 313, 34.000 },
        [30707] = { 314, 34.000 },
        [30721] = { 315, 34.000 },
        [30722] = { 316, 34.000 },
        [31048] = { 317, 34.000 },
        [31085] = { 318, 34.000 },
        [31186] = { 319, 34.000 },
        [31192] = { 320, 34.000 },
        [31245] = { 321, 34.000 },
        [31283] = { 322, 34.000 },
        [31354] = { 323, 34.000 },
        [31435] = { 324, 34.000 },
        [31449] = { 325, 34.000 },
        [31456] = { 326, 34.000 },
        [31471] = { 327, 34.000 },
        [31505] = { 328, 34.000 },
        [31548] = { 329, 34.000 },
        [31629] = { 330, 34.000 },
        [31661] = { 331, 34.000 },
        [31665] = { 332, 34.000 },
        [31934] = { 333, 34.000 },
        [31958] = { 334, 34.000 },
        [32422] = { 335, 34.000 },
        [32456] = { 336, 34.000 },
        [32466] = { 337, 34.000 },
        [32570] = { 338, 34.000 },
        [32593] = { 339, 34.000 },
        [32654] = { 340, 34.000 },
        [32771] = { 341, 34.000 },
        [32773] = { 342, 34.000 },
        [32819] = { 343, 34.000 },
        [32932] = { 344, 34.000 },
        [32982] = { 345, 34.000 },
        [33030] = { 346, 34.000 },
        [33150] = { 347, 34.000 },
        [33322] = { 348, 34.000 },
        [33457] = { 349, 34.000 },
        [33639] = { 350, 34.000 },
        [33683] = { 351, 34.000 },
        [33719] = { 352, 34.000 },
        [33735] = { 353, 34.000 },
        [33804] = { 354, 34.000 },
        [33853] = { 355, 34.000 },
        [33909] = { 356, 34.000 },
        [34255] = { 357, 34.000 },
        [34425] = { 358, 34.000 },
        [34588] = { 359, 34.000 },
        [34913] = { 360, 34.000 },
        [35013] = { 361, 34.000 },
        [35199] = { 362, 34.000 },
        [35265] = { 363, 34.000 },
        [35266] = { 364, 34.000 },
        [35745] = { 365, 34.000 },
        [35797] = { 366, 34.000 },
        [35831] = { 367, 34.000 },
        [35832] = { 368, 34.000 },
        [35843] = { 369, 34.000 },
        [35868] = { 370, 34.000 },
        [35895] = { 371, 34.000 },
        [35930] = { 372, 34.000 },
        [36187] = { 373, 34.000 },
        [36339] = { 374, 34.000 },
        [36393] = { 375, 34.000 },
        [36710] = { 376, 34.000 },
        [36712] = { 377, 34.000 },
        [36718] = { 378, 34.000 },
        [36798] = { 379, 34.000 },
        [36807] = { 380, 34.000 },
        [36816] = { 381, 34.000 },
        [36820] = { 382, 34.000 },
        [36864] = { 383, 34.000 },
        [36865] = { 384, 34.000 },
        [36882] = { 385, 34.000 },
        [36895] = { 386, 34.000 },
        [36898] = { 387, 34.000 },
        [36930] = { 388, 34.000 },
        [36947] = { 389, 34.000 },
        [37266] = { 390, 34.000 },
        [37329] = { 391, 34.000 },
        [38035] = { 392, 34.000 },
        [38075] = { 393, 34.000 },
        [38083] = { 394, 34.000 },
        [38107] = { 395, 34.000 },
        [38134] = { 396, 34.000 },
        [38182] = { 397, 34.000 },
        [38271] = { 398, 34.000 },
        [38388] = { 399, 34.000 },
        [38401] = { 400, 34.000 },
        [38468] = { 401, 34.000 },
        [38470] = { 402, 34.000 },
        [38477] = { 403, 34.000 },
        [38598] = { 404, 34.000 },
        [38646] = { 405, 34.000 },
        [38739] = { 406, 34.000 },
        [38901] = { 407, 34.000 },
        [39030] = { 408, 34.000 },
        [39034] = { 409, 34.000 },
        [39057] = { 410, 34.000 },
        [39063] = { 411, 34.000 },
        [39118] = { 412, 34.000 },
        [39134] = { 413, 34.000 },
        [39282] = { 414, 34.000 },
        [39532] = { 415, 34.000 },
        [39640] = { 416, 34.000 },
        [40060] = { 417, 34.000 },
        [40100] = { 418, 34.000 },
        [40120] = { 419, 34.000 },
        [40144] = { 420, 34.000 },
        [40482] = { 421, 34.000 },
        [40644] = { 422, 34.000 },
        [40784] = { 423, 34.000 },
        [40863] = { 424, 34.000 },
        [65292] = { 425, 34.000 },
        [65306] = { 426, 34.000 },
    },
    data={
        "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",
        "BB8G8P/wcwMPDSANDwIQAQ4PAiANDwIgAQ4PBMABgAIFAiALDw0CYAEC8AUEDwxgBA8M8AwHDw4CcAMfBvAIBx8GYAUfBPD/8HMKDwYQBw8JEAEW",
        "IAYPCkAIDwvADQ4NHAsaGQgXBgULDw4EAhHwBQQOXR99H10OBcALDk0fDp0ODw5NDg/wAgYfBmAHDw4D8P/wcgNvAQAHCQcGBQMBBAJAAg8LAbAN",
        "/wYeHRwHwAT/CgXAC/8N8AMGH30fDgLw//ByDA8NGwwJAAEOXw4MCQYDIALQAhESAxQVBhcLHxoLDB0OXwjAEUAEDwxgBA8MUBHAAgGgAQ4PB6AB",
        "AvAECa8NAvD/8HIHDwpAAhYHCAkLDU8OCwgFAvAJAQ4PCjAFDA0BAAESBAPwBAUPDGAEDwzwEgoPDfASAQ4PC3AB8P/wcwIfAbABAwYICw4/A/AI",
        "Cg8OAQACCA0fCwPwCgYPDWAFDw3wEQUfBfATBh8G8P/wfAwKAvACAwgOBvAIAgsOCRABHQgC8AwECQhgBBnwEQQNCvAVCgYB8P/wsAEgAfA+EfD/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w2RLw//D/8BwfAjAMHQsFABTwCwIEAvACEfAM",
        "AwkD4AMEsAHACAOwBQKwBQcCkAILBbABCfACBwwIMAILBbABCgGQAQwB8AkDDAjwOwINHg8ODATwEAYOLw4LA/AAGwbwewwNDg0KAvAEDg8BIAQ/",
        "DgINDwhQCA4vDATACQ8HUAkNBlAEDT8NBuAMDh8NCSABDB8NBgGgBR4BkAUNgAoLAwUfCgKAAw8NAZABDR8KA2ABDB8NBoABDA8I8AEHDwgwCx8N",
        "BoABDA8KkA0PCDAFBPACAg4fBfAVAgYC8AACCwPgBl8O8BAKXw4B4A0PB/ABAw4vDgsBwAMC8QoCA/AJAgHAARLwCAIQAU8K8AQODwEgAgMRDA8F",
        "Ch8LASACXw4BsAgPB1AKDwZQB28EwAJfBhACBwsvDQaABh8OBIABHwVwDA8DBwwfDgVgAg4PDQKQAgkOLwkBQAEFCi8MA1ACDR8G8AEGDwggAQYL",
        "LwsCUAIMDw4EkAgPDgEQBh8F8AEJLwvwFAkvBOAJHwoCwAQFAxIFHwHwDwYFEwIGHwbgDA8G8AEGHw4NHwnA/w6wBQKQAv8BCKAKCQUBcAcPBQAB",
        "AgEABQ8MQAUMA7ANDwFgCg8EAAUODwsgBA8OAgADDg8EsAefBVAWAwEAAgwPCsACBQMCAQsPCEACBw4fCwFAAQkfDQKgCg8KcAwPAxAEDB8IQAIN",
        "Dw0C0AQLHw4GYAEIDh8FMAQODw0DsAoCMAYPCFACCA4PDgUwBA4PDQKgAQ4PCBACDB8HoAgBEAEfBg4PAfASCz8OAdAFPwgB8AABHwHwFQoPCuAL",
        "DwbwAREgBg8LwP8OoAMfDgwJBgNAAg8ePQ4PDk0ODwigDi8NCQUBMAkPDgEwAg8MQAoPCLANDwFgCg8EEAIODwoQBA8LIAoPB7AHDw1cDg8FsAQP",
        "DvACCA8JYAEIHwwBIAMNHwoBsAMPDnAMDwMwCB8GIAINDw4C8AEDCx8JcAEKHwYAAQkfCwGwCQ8OBCAGDwcwASACCx8FEAcfCwHABw8OIAEKHwaA",
        "Bw8MAQAGDw4ACg8D8BEJHwcCDg8F4AwPDR8OBuABHwHwFQYPDeALDwUgAQy7CTAFDwvAAgHwCgECoAUMDV8MCQUCcAUPCvACAQkLDk8MCAMQDA8I",
        "MAIPDDACHwKwDQ8BYAoPBCADDg8FAAQPCyAHDwmwBw8HUAoPBbABHwLwAQgPCYADDQ8MEAgfDgbgDQ8CEAMHBhAMDwNABh8DAAMODw0C8AQHHwqA",
        "CB8DBx8H0AMMDw4DEAYPByADDgUwCR8DBx8H4AEfBDAJHwZgAg4PChAKDwkACA8G8BAFHwcQCQ8J4AwPBQMLHwgABQgEkAEfAfAVAx8B0AsPBTDP",
        "CzAFDwvwKgIEBwkMPw0EUAUPCvAGAQQHCg4vDQcDDw4BIAIPDDAIDwrADQ96DQ8EMAYPDQAEDwsgBg8LsAcPB1AKDwUAEZAMDwTwAQgPCZACDg8H",
        "AAsPCwLwAAoPBhAFDwwQCw8DUAoPCgMODwwB8AYEDg8IgAsPDAAJA/AAAQoPDgIABg8HEAMODwpACw8LAQsD8AELDwhACR8EUAsPDgEQDQ8FAAYP",
        "B/AQDQ8LIAYPDOAMDwUQBg4IAAkPB5ABHwHwFh8D0AsPBTAfgAQPCzAFDwvwMAMHCg4FUAUPCvALAwcLDwsACQ8IIAIPDCABDg8EwA2vBEALDwYE",
        "DwsgBAkEsAcPB1AKDwUABw8KA3AKDwfwAQgPCUADBgUgBw8OAAEFEAUGBMAHDwkQBA8LEAsPA1ACHwIbAfAIBB8EcAIfA/AECQ8NAQYPBwAEDg8K",
        "UAIfA/ADBw8LUAoPDgIwBh8FEAIfAgAECfAQBR8CIAMf4AwPBSACBAAIDweQAR8BoAECAfACARIgDQ8F0AsPBTAfgAQPCzAFDwvwNAFQBQ8K8A4B",
        "BAACDw0gAg8MIAcPDNANDwFgCg8EQAQPDAQPC/ACBw8NWw4PBQANLwsFUAgPCPABCA8JQAgPDCABDg8DMAwPCMAEDwsQBA8LEAsPAwAFHCANDwYB",
        "EAYNDMACQCEHDw0wCg4HEAwPBxACHwPgCw8JBQ8XHwggCQwGEAwPBxABHQPABB9QAQwPDCADDg8JIAQPDvAUDA8JMAEPCOAMDwVQCA8OXQ4CEAEf",
        "AaAE/wYKIAsPB9ALDwUwH4AEDwswBQ8L8AER8AMR8A0CATAFDwpAEfALCw8EEAIPDCANDwTQDQ8BYAoPBAACGAIADQ8GDwsABggG0AefBQABBAkv",
        "DQUwBg8K8AEIDwlABw8LMAwPBjALDwfAAg8NEAMPCxALDwMABA8NIAoPCCAFDwywAw0HMAUPDgANDwYgCg8GEAgPChABHwLgAQwPCA8ODw4EMAoP",
        "BhAIDwogHwLAAR8CUAIODwgAAQwPDQEgBg8M8BMEHwJABPAADA8FUAePARABHwGgBP8GCiAJDwnQCw8FMB+LDA8LMAUPC/ABC/8FCvAAEXARAA3f",
        "CMARcBEQBg8IEAIPDBAHDwvgDQ96DQ8EAAMfAgAJDwsPCwAKDwrQBw8HUAoPBTABBw4fCwIQBQ8L8AEIDwlABg8KMAoPCDAKDwfQDw4QAw8LEAsP",
        "AwAEDwwgCA8JIAUPDLAFDw4CIAQPDQAGDw0gCQ8GEAYPDCAfAfAAAh4fCwJACQ8GEAYPCyAfAtANDwVgBh8DCQ8OAjAIDwvwEwgPC/AHDA8FUAcP",
        "B0AODwEQAR8BoAECAfADAQIgBw8K0AsPBSABzwwwBQ8L8AEKDw5sHw1sDg8J8AAGnw0ADQ49Dg8OPQ4PCMAInwsQAw8NEAIPDAABDg8D4A2vBAAC",
        "HwEABS8MAAkPCdAHDwdQCg8FUAEILwgABA8N8AEIDwlABg8KMAkPCDAKDwfQDg8BAAMPCxALDwMAAw8MIAgPCiAEDwzACw8KIAMPDBANDwQQCQ8F",
        "EAUPDCAfAfABBx8JYAkPBRAFDwwgDg8B0AsPB3AKDw4fBUAJDwnwEwwPBjAC8AIMDwVQBw8HQA4PARABHwHwFgYPDNALDwUwAbABMAUPC/ABCg8H",
        "YAwPA2AIDwnwAAUPDRoNDwsaDw1gBQ8K8AQHDw0aDg8LCgsPCyAIBBACDwwQBAjwAA0PAWAKDwQAAR8BAAIPDhIACQ8J0AcPB1AKDwVwAgsPCwAD",
        "Dw7wAQgPCUAGDwowCQ8IMAoPB9ANDwIAAw8LEAsPAwADDwwgBw8KIAQPC8ACDg8CEAMPDBAJDwkQCQ8FEAQPDCAfAaAGDg08Hw08DQ4ECQ8FEAQP",
        "DCAODwHQCQ8JcAEOHwhQCg8I8BIBHwIgBA4I8AEMDwVQBw8HQA4PARABHwHwFgQPDdALDwXwBgUPC/ABCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw1g",
        "BQ8K8AQGDwcQCw8BAAEPC2ACDwzwBA0PAWAKDwQAAR8BAAEfIAgPCdAHDwdQCg8FkAYIAAIf8AEIDwlABg8KMAgPCTAKDwfQDA8CAAMPCxALDwMA",
        "Aw8MIAcPCiAEDwvQCA8JEAMPDBAFDw4QCQ8FEAQPDCAfAaAG7wQJDwUQBA8MIA4PAdAHDwpwAg0fAVALDwfwEgUPDSAHHw4B8AAMDwVQBw8HQA4P",
        "ARABHwHwFgMf0AsPBfAGBQ8L8AEKDwdgDA8DYAgPCfAABA8JEAkPAxAPDWAFDwrwBAYPBxALDwEAAQ8LAAMOTR9NCdAOD3sODwQAAR8BEA4PARAI",
        "DwnQBw8NXA4PBcACH/ABCA8JQAYPCjAIDwkwCg8H0AwPAwADDwsQCw8DAAMPDCAHDwogBA8L0AIPDhADDwwQAR8EAAkPBRAEDwwgHwGgEUAGDwdA",
        "AgEJDwUQBA8MIA4PAdAGDwtgAQwvBVAMDwbwEggPCgABCh8NA/ABDA8FUAcPB0AODwEQAR8B8AAB8AUCHwHADP8KC/ABCg8HYAwPA2AIDwnwAAQP",
        "CRAJDwMQDw1gBQ8K8AQGDwcQCw8BAAEPCwACzwnQDq8FAAEfARANDwIQCA8J0AifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsP",
        "AwADDwwgBw8KIAQPC+AMDwUAAw8MIAwPCAAJDwUQBA8MIB8B8AIGDwdgCQ8FEAQPDCAODwHQBQ8MYAsPDggPDFAMDwbwEgoPBwUOHwkB8AIMDwVQ",
        "Bw8HQA4PARABHwHwAAz/CAPACw38CQvwAQoPDWwOD3wODwnwAAQPCRAJDwMQDw0ABR0sDQ8OPA0M0AYPBxALDwEAAQ8LAAEPDYAGDwnQAZARAAEf",
        "ARANDwMQCA8J0BFwAXADDg8DEAEfAvAACA8JQAYPCjAIDwkwCg8H0AsPBAADDwsQCw8DAAMPDCAHDwogBA8L4AcPCAADDwwgBQYBAAkPBRAEDwwg",
        "HwHwAgYPB2AJDwUQBA8MIA4PAdAEDw1QCg8OAwEODwRADQ8F8BIMDw0fDAPwAAEgDA8FUAgPB0AODwEQAR8B8AAJH70OHw49Dg8F8CoK/wUJ8AAE",
        "nw0ABc8M0AafCwABDw2ABg8J8AwBHwEQDA8DEAgPCfAQAg4PCzAfAvAACA8JQAYPCjAJDwkwCg8H0AsPBAADDwsQCw8DAAMPDCAHDwogBA8L4AID",
        "EAMPDGAJDwUQBA8NIB8BsAENPA0PDTwNAgAJDwUQBA8MIA4PAdADDw5ACR8FEAkPCUANDwXwEg4fDQXwAQQOARAMDwZQCI8BEAEfAfAABg8NwA4P",
        "BfAIEfAAEfAFCg8HYAwPA2AIDwnwAAQPDRoNDwsaDw0ABA8KIAUPCiADDwzQBg8MGg4PKg8LAAEPDYAGDwmwCAzLCAEfARAMDwQQCA8JsAMOvQow",
        "Ag0PCwEwHwLwAAgPCUAGDwowCQ8KMAoPB9AKDwQAAw8LEAsPAwADDwwgBw8KIAQPC/ADAw8MYAkPBRAFDw0gHwHAzwIACQ8FEAUPDSAODwHQAw8O",
        "MAkfBiADDw5ADQ8F8BEBLwrwAg4PCRANDwcCCAkgCHwNAhABHwHwAAMfwAsPCPAIBP8CBfAFCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUP",
        "CiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCbAK3woBHwEQDA8EEAgPCbADzwsgAw0PCwFAHwPwAAgPCUAGDwowCQwJMAoPB9AKDwQAAw8LEAsPAwAD",
        "DwwgCA8LIAQPC7AHDUwNDw5MDQEJDwUQBg8OIB8BwA8OIAYPByAMDwIACQ8FEAUPDSAODwHQAh8gCR8GQA4PBDANDwTwEQIPDg0PCfABBR8CABcE",
        "BR8B4AEfAfAAAR8CsAgPDPAIBA8O2w4PBfACBgMACg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYP",
        "CbACAUAKDwQwIR8BEAwPBBAIDwmwAQIBABEgDA8BEBEABA4PCgFQHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQCw8DAAMPDCAGCgggBA8LsAjvAQkP",
        "BRADFiAfAcAPDiAGDwcgDA8CAAkPBRAFGiAODwHQAh8QCR8HUAkPCTANDwTwEQMPDQIODwfwAQsPCUAMDwfgAR8B8AEODwSwBQ8O8AgDDw3QCw8F",
        "8AEFHwUKDwdgDA8DYAgPCeAFBg8JEAkPAxAPDQAEDwogBQ8KIAMPC8AGBw8HEAsPAQABDwsAAh+NDg8J8AMKDwRQAR8BEAwPBBAIDwnwAAYOBhAH",
        "DwcQBQ4EAg4JcB8D8AAIDwlABg8KoAoPB9AKDwQAAw8LEAsPAwADDwyABA8LsBEABw8HEAoPAzABAAkPBXAfAcAPDiAGDwcgDA8CAAkPBXAODwHQ",
        "Ah8QBg8HYAUPDTANDwTwEQMPDQAEHwTwAAQPDgEwBQ8N4AEfAfABDA8GsAIfA/AHAw8N0AsPBfABAgsfDg8ObR99Dg8J0AUvDRsNDysPDQAEDwog",
        "BQ8KIAMPC7AHLw0bDg8rDwsAA88K0AEwCg8EIBEAAR8BEAwPBBAIDwnwAAoPBRABDw0QCg8NEYAfA/AACA8JQAYPDqwODwfQCg8EAAMPCxALDwMA",
        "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",
        "CfAFAw0GQAECAbAKDwnwAAEHYAkPDAcCgAEKDwTwAAJgEjABHwHwCQUfCwcD4AQNCbABHwTwAAJvC8ABHwTwAAJvC9AJDwlwAx8CMA0OHw4MBvAA",
        "Dg8FcAHACA8K0A0PBvAAHwLwAwcOCgUBcAIfAXABBgwPCfAMAw0fB/AJBB8LA4ABbw4B8AIJHw0FMAMfkAUPDfABBS8IAaAHDw4C8AUKHw0GIAX/",
        "AAjwAAcPDQVADD8MBwJAAQwfDfAADQwEMAEfAjAfAQAKDg8OCgHwAgdPDgoGAoABCi8GsB8E8AADBwUEEwkPDdAfBPAABQsHBQMECw8N0AgPCXAB",
        "HwEgA28D4A4PBHAND74fCdAMDwXwAA4PAvACAw4vDggCUAIfYAIKTwPwCggfDQPwCgg/CQFgAQUDAQABBB8G8AIHPwwEEALfDfABAQ4vDgaAAx8G",
        "8AYFPw0EAAX/AAfwAAovDAQgAh8LDi8MBBACDR8LAuAFLwsDIB8BMB8QDj8H8AMODwsKDj8NBlAEDh8OCAGwHwMwCw8G4AUPDdAfAzASAYARMAUP",
        "DdAIDwlwAR8BIAIDARABDg8F4A0PBHAM7wnQDA8F8AAODwHwAwIGCg4vCgIwAR9AAgovDgoGAfAJAwwfDAHwDA0PDh8OBcAJDwrwAgEfCA4fCgEC",
        "3w3wAgsPCQsfDQNQAQ0PDPAIDg8JDh8KAgHACg8H8AEODw4fCgIQHwIABAkODwcAAQ0fB/ACDT8IAQAfATAfAAEDAQAIDwnwAwwPBxACBgoODwtA",
        "CC8JAdAfAzAKDwbgBQ8N0B8DMAi/CDAFDw3QCA8IcAEfAYAMDwbgDQ8EcAwPBjAKDwYwCQ8J0AwPBfAADg8B8AcFDB8OByABHzAHLwwF8AsBCU8L",
        "AvALDA8FBg4fBrAFDw7wAx8SCh8FAh+QBQ8M8AILDwYABQ0PBlALLwTwBw4PAwEJHwPQCg8H8AEODwQILwMAHwIwBQQACx8F8AMLDwYLHwkADg8B",
        "MB9ABg8J8AMLDwdQBAYwCh8MA/AAHwMwCQ8IgwQDMAUPDdAfAzAHDw58Dg8HMAUPDdAHDwhwAR8BgAwPBuANDwRwDA8GMAoPBjAJDwnQDA8FUAEC",
        "AWAODwFQEfABBAsfDAIAAR8QAgwfCwTwCwEIDg8OBwEGDh8I8AoMDwUAAQkPB7ACHwLwAh8CEAQNBQIfkAUPDPACCw8GEAEIBUAJDw4LDw4C8AYO",
        "DwMQAw0C0AoPB/ABDg8DAAIKDwMAHwJQCB8F8AQLDwMABA0JAA4PATAfQAYPCfADCw8HkAELHwnwAh8DMAm/CDAFDw3QHwMwBw8JcAgPBzAFDw3Q",
        "Bw8IcAEfAYAMDwbgDQ8EcAwPBjAKDwYwCQ8J0AwPBVAB/wMG8AMEDQ8OBAEfAAMODw0E8A0FDw4IASABCB8MA/AIDA8FIBTADg8E8AIfAiABEh+Q",
        "BQ8M8AILDwaACQ8OAwENDwzwBg4PA/ADCg8H8AEODwMgBQIAHwJAAh8H8AULDwMgAwAODwEwH0AGDwnwAwsPB5ALHwfwAx8DMAkPDXwODwcwBQ8N",
        "0B8DMAcPCXAIDwcwBQ8N0AcPCHABHwGADA8G4A0PBHAMDwYwCg8GMAkPCdAMDwVgCg8OXR9tDgbwBAEJDw4EDw4EDg8I8BAFAWADDA8OBfAHDA8F",
        "8AIMDwbwAh8CQAIfkAUPDPACCw8GcAcfBBADDg8H8AUODwPwAwoPB/ABDg8DUB8CQAsPDPAGCw8DQA4PATAfQAYPCfADCw8HgAkfBvAEHwMwCQ8G",
        "cAoPBzAFDw3QHwMwBw8JcAgPBzAFDw3QBw8YDg8OCSABHwGADA8G4A0PBAANDw4LBBAMDwYwCg8GMAkPCdAMDwVgBQ8LUA4PAfADAxFwBw8OLw4F",
        "cBED4AIR0AEKHwfwBgwPBbABQAoPCPACHwJAAh+QBQ8M8AILDwZwAQoEMAYfAvAEDg8DQAECAaAKDwfwAQ4PA1AfAjACLwoB8AQLDwNADg8BMB9A",
        "Bg8J8AMLDwdwBR8H8AUfAzAJDwZwCg8GMAUPDdAfAzAHDwlwCA8HMAUPDdAHDwgLPwcQAR8BQAIgDA8G4A0PBAEPDi8CAAwPBjAKDwYwCQ8J0AwP",
        "BQcfDgoBEA4PAkAODwHwA/8OAdAK/wUJ8AUMDwWwCQsDIAgPCvACHwJAAh+QBQ8M8AILDwbwAAsPC/AEDg8DQAfvB/ABDg8DUB8CMAkPCw4PDQPw",
        "AwsPA0AODwEwH0AGDwnwAwsPB2ABDg8K8AYfAzAJDwZwCg8GMAUPDdAfAwEDEAcPDnwODwcQAgAFDw3QBw8IARAGDwwQAR8BMAQPBxAMDwbgDQ8E",
        "IAINDwcADA8GMAoPBjAJDwnQDA8FCg4vCxAKDwdADg8B8AMPHZwNH6wdDwGQAwsFAQkNrA5sDQQQAQTwAQwPBaABDg8HIAcPC/ACHwJAAh+QBQ8M",
        "8AILDwbwAAIfBvADDg8DQAfvB/ABDg8DUB8CIAEODwIDDQ8OBPACCw8DQA4PATAfQAYPCfADCw8HYAoPDAHwBh8DMAkPBnAKDwYwBQ8N0B8DBw8N",
        "CAm/CggNDxUPDdAHDwggAQ8OEAEfATAKDwsQDA8G4A0PBDAIDwoADQ8GMAoPBjAJDwnQDA8FARADHwIABg8LQA4PAfAQAR/wCQsfDgoEgAELDgJg",
        "AgcMHwKgAgEgDA8FEAECAVAHDw4BIAUPDcACASAfAhABAgECH5AFDwywAQ8OLR8OHQ4PCbAIDw4BwAIBIA4PAwABEgARsAoPB7ACASAODwMQAQIB",
        "AB8CIAQPCxABCh8GsAIBIAsPAxABAgD/AAnwAwsPB1AEHwPwBx8DMAkPBnAKDwYwBQ8N0B8ECA0vDAVwBQw/CgUPDdAHDwggAR8QAR8BIAEfBBAM",
        "DwbgDQ8EMAgPCQANDwYwCg8GMAoPCdAMDwUwDA8EARJQDg8BQAIB8AkBH/AJBgoOLwwFUAQNDw4EQAULPw4IkAK/BkABDg8IMAQPDbACvwUCH5AF",
        "Dw2wAb8JAAGQAQ4PCLACv+AKDwegAr8HAB8CIAkPBjAKHwKQA68LAQ1cH1wNCfADCw8HUAwPCfAIHwMwCb8GMAUPDdAfAxACBw0fDQYwBQ0fDgkF",
        "AQAFDw3QBw8IIAIPDhABHwEgCA8MIAwPBuANDwQwCg8HABwGMAoPBjAJDAnQDA8FMAwPBAf/AQPwAAqLH6sMBuADCA4fDQYQAgofCwIgAQcNLwsG",
        "A7ACDw4tHw4tDgZABw8OATADDw6wAg8OLR89DgUC3w3AAgEgCw8GICEfni8CoAIOPR89DuAKDwegAg8OLR89DgcAHwIgDQ8DQAsFoAMPHh0fDg0e",
        "C3Af8AsLDwdABA8OAfAIHwMwCQ8NfA4PBjAFDw3QHwNABAwfDAMCCx8MBkAFDw3QBw8IIAQPDBABHwEQAg4PBCAMDwbgDQ8EMA0PBHAKDwbwBQwP",
        "BTAODwMHDm0fXQ4D8AAN/wcH8AIFCx8NBAIeBiABCA4fDAYB8AUMDwWAAQ4PB0ACH/ACHwJAA98O8AILDwZAAd8H8AIODwPwAwoPB/ABDg8DUB8C",
        "EAEfQBHwAgsPA7Af8AQCAUAMDwdACw8IkAECwB8DMAkPBnAKDwYwBQ8N0B8DYAQMPw0FYAUPDdAHDwggCA8JAxAfARALDwowDA8G4A0PBCAEDw2A",
        "Cg8G8AUMDwUgAR8BgA4PAvAHDA8EYAgPB5AR8AQDCx8KAwEgBQ4fCgPwCAwPBYAKDwxQAR8B8AEfAlABMAkPCFAC8AILDwZQAgGgAvADDg8DQAIB",
        "sAoPB/ABDg8DUN8I8AILDwNQAUAfQBGwAv8OArAfAzAJDwZwCg8GMAUPDdAfAwABCQEwAQwfDgNwBQ8N0AcPCCANDwcOCAAfAQAFDw4CMAwPBuAN",
        "DwQgCg8IAAFgCg8GcAGwDA8FIAYPCgELBgFQHwJAAQUC4AwPBGAIDwfwEgUNDw0EAAEKHwkC8AoMDwVwBB8EUAEfAvABHwKgCQ8I8AkLDwbQBgXw",
        "Bw4PA0D/AAfwAQ4PA1AfDYwODwjwAgsPA0AC3wewAh9OL/4CHwKwHwMwCQ8GcAoPBjAFDw3QHwMACw8OBRABDA8NCg8OBGAFDw3QBw8IEAUPDAYf",
        "Aw4PAQAKDwZADA8G4A0PBBAEDw4BBR9eL14fCbAMDwUgDQ8FCi8KAyABHwMgBQsfCuAMDwRgCA8HcAEC8AMRMAEJHwkNDwwEUAHwBQwPBUACAQAG",
        "DghwHwLwAR8CoAkPCPAJCw8GwAIODwTwBg4PA0D/AAjwAQ4PA1AfAoAJDwfwAgsPA0ABH5sNDwbAAVALDwfwAwHAHwMwCQ8GcAoPBjAFDw3QHwMA",
        "AwwfCAEMDwoBAAcfBFAFDw3QBw8IAAENDwQACQ8MDg8BEARQDA8G4A0PBAACDQ8FAAX/AwmwDA8FEAUPDQABBgsvCwMQERAHDi8LCOAM/wUL8AMG",
        "XwkFDh8IA28J8AEREAwPBRARBA4KEAIBcB8DwBEQHwIQEWAJDwjwBQcOHR8OHQ4MAAcCUAwPDEAJAbASEA4PAwABAgEAAkABHwJAEsAREA4PAxAR",
        "EB8CgAkPB9ABAhALDwMAAQIQAQ8OkAkPBvAECw8H8BEfAzAJDwZwCg8GMAUPDdAfAyAGHw4PCjAGHwRABQ8N0AcPCAALDwkgDS8BgAwPBuANDwQA",
        "DA8JEAECYAoPBlABErAMDwUAAg4PBDACBw0fCQEQBQ0fCwYB8AEMDwtqDQ8MegsJ4AYNCQAECEcFAAUPCwABCEcIBQAIDQfACY8JBB8GoA4PBMAJ",
        "jwtgCQ8I8AUHjwwFDw0CMAoPDgIwCw8IsAmPBGABHwLwBAmPCRAfAoAJDwfQB38OIA8OkAkPBvAECw8HIAHwDR8DMAoffh8HMAUPDdAfAzADDQ8M",
        "UAcPDgIwBQ8N0AcPCAANDwMgBC8hYAwPBhABsA0PBAALDwigCg8G8AUMDwUBDA8IYAEHDg8OBwwfCwPwBAwPBGAIDwfwCQYPC5AEDwugCQ8HsAQI",
        "jQkACB8CkA4PBLAECI0LYAkPCPAEBxFwAQQODw4CEAkPDgMgAQsfDAGQBAl9DgQgCAoDAAEfAgADCwXgBQiNCBAfAoAJDwfAFx1MHSAPDpAJDwbw",
        "BAsPBxABDgwF8AsfBDAKvwcwBQ8N0B8DQAINnwwwBQ8N0AcPCAAFDwowCh8BBx9eTwywDQ8EAAMPDgGQCg8G8AUMDwUADQ8EgAEJLwsD8AIHARAM",
        "DwRgCA8H8AkFDwsAAwg3CAYABA8LAAEIRwgFAAkPBqAFDwawDA8KkA0PBKAFDwbwAQkPCFABEpAGDwmgAw0PDRIeBCABDB8JoAUPBsAMDwYAAR8C",
        "AAUPDNAIDwewH50ODwewBg8GsN8G8AQLDwcQCS8NBvAIAR8EMAGgETAFDw3AAR8EUAIODwxKCwwDMAUPDdAHDwgQDA8DIAIfAwfPDLANDwQQCw8H",
        "kAoPBvAFDA8FAAQPDBADCQFACS8MAvABBw8NAgAMDwtqDQ8MegsJ4AQPCwAGXwoABA8LAAJvCQAJDwagCh8DoAMfA4ANDwWgCh8D8AAJnwiQCB8E",
        "oAINDw0BAwQgAQwfBrAKHwOgAR8CAAEfAhANDwTABx8EoN8HsAgPDgKgH5sNDwbwBAsPByAECi8NBvAGAh8F8AYFDw3AAh8EYAUPDgKgBQ8N0AcP",
        "CBAFDwswCg8JAQIBUAwPBgABArANDwQQBA8NkAoPBvAFDA8FEAsPBQEODw0DIAoPDQMKDw0C8AAEDg8OAgv/BQvgBA8LABFAAQAEDwsQAVABAAkP",
        "BqABDQ8MsArPBaABDQ8M8AAJnwigCw8NsAIODwpACg8OBMABDQ8MoAYPDBABHwIQBg8L0AsPDaAfAoAJDwfADA8LoA8OkAkPBvAECw8HQAEGDR8M",
        "BPAEAhgDEAMMA/ABBQ8NwAIaBBACCgIgGwSgBQ8N0AcPCCANDwMgBA8OAXAMDwbgDQ8EIA0PBRACAUAKDwZAAQLQDA8FEAMPDQACDA8OBAAJDwwB",
        "EAgPDgPwAAMODw0MDwRgCA8HcAEC4AQPC5AEDwugCQ8GsAIODwVgERACzwawAg4PBWABAlAJDwhgEaABDg8HYAECIAQfBiAHHwTgAg4PBVABAhAK",
        "DwcQAR8CEAEODwLAAQ4PBmACAQAfAoAJDwfAAg4PBVABAhAPDpAJDwbwBAsPB2ABBw4fCQHwCAwPDPABBQ8N8AMMDwzwAQUPDdAHDwggBw8JMA0P",
        "BnAMDwbgDQ8EIAcPDBD/AA3QDA8FIAsPBRAIHwoPDQEwCA8NAvAAAg0vBGAIDwfwCQX/DAbAB58HIAoPCYARwAefC1AJDwjwBQWfDDAIDw4CAAUf",
        "BfABB58AAR8BEAEfAiAJDwjQBp8HAB8CgAkPB9AGjw0AAQ8OkAkPBvAECw8HgAEKHw0E8AYIDw4C8AEFDw3wAgcfA/ABBQ8N0AcPCCACDw4BIAgP",
        "C3AMDwbgDQ8EIAEfAwD/AA3QDA8FIAUPDCAGHw4CUAoPDPABAg4fBGAIDweQEcAFDKsMDw67DAfAAQ4fXg8HIAQPDvAIAQ4fXg8LUAkPCPAGDR9e",
        "DwxADA8KAw4PBvACAQ4fTh8ABw8KIAEfAiAEDw3gDR9uBgAfAoAJDwfgDQ8OPR4NAAHfBvAEDA8HoAUOHwjwBAQfBhACAdAFDw3wAQMfBhAR0AUP",
        "DdAHDwgwCw8GIAMfAWAMDwbgDQ8EMAoPCQACUAoPBkABAtAMDwUwDg8EIAYPDmwNHwnwAQT/CAXwCgQPC/AMBw8NsA0PBfAIBw8NYAFQCQ8I8AYF",
        "Dw5gAUADHw4PCPAEBw8NUAEACw8EIAEfAjAODALQBQ8OAXAfnQ4PCOAGDw1wAg0cGw4PDCssBvAEDA8HsAILHwXwAgIODwkgC/8BDvAAAg4PCiAL",
        "/wEO0AgPCDAGDwwwDQ8FYAwPBuAODwQwBQ8OAWAKDwbwBQwPBTAIDwswCa8G8AIHHwxrDB8MWxwNBfAAAgFwBA8LkBHwAQ4PBaAJDwrwCQ4PBcAK",
        "DwjwBw0PBsAJHwrwBg4PBXAEMAEfAjAC8AEODwZgAd8I8AANDwTACQ8I8AsMDwjQCgbwAgEMDwwwC/8C4AEMDwwBIAv/AtAIjwMgCQ8KYAwPB+Cf",
        "B2ALDwfwBQyPAiABDQ8IYAHwBAoPCmAFDwzwCgL/CAXwAQoPC6AFHwHwCAoPC8ALDwnwBwgPDcABDg8G8AYKDwvAAh8D8AYJDwxwArAR8AAHDwvA",
        "BA8N8AsODwnwEgoPDQIwAhHAEQLgCg8NAjACEcARAtAJHk0OCjAFDw5gDQ8H4A5tDgwBYAwPCPAFDA5NHgpABB8C8AsBDg8GQAENDwTwCgIODfwE",
        "DQ4F8AEFCgagAQcD8AkFCgbACQsI8AcDCAXQBgXwBwUKBsACGQPwBgQIBPAXAwoG0AwKAfAvAQoD8BcBCgPwJAEMCAFQGwbwEQgJBfAVDA8H8AwG",
        "Dw4CMAQOCvD/8P8wAgHwDQEFAmAB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8J8L",
        "Dwrw//DQBg0HcBPwPQoPCVABCAwNTg0MCQPwD2HwAQELBHAECAsMDR5vHh0cBaAKBXAECAoMDR5fPh0MA5ABCwJwBQgLDQ5/Li0MsAoEYAEFCAsM",
        "DQ5/Hh0cAqAKA2ABBAgLDA0ebx4dHAGgCgVwBAgKDA0eXy4dHAOgCgRwBAgKDA0Ofx4dHAKgCwNgAQUICwwNDn8eHRwBkAELAmABBQgLDA0ebx4d",
        "HAOQAQsCYAEFCAsMDR5fLh0MC7AFDwhwDA8BHr0eDKATAgHwBgECAwLwAgkPCFAJvwTACwRgAQUJCw0Ovx4NBJAIDw4CQAUN/wQKkAcfBEAGDv8E",
        "CJALDw0CQAgO/wQEkAcPDgIwAQgO/wQGkAgPDQFABw7/BAWQBw8OA0AGDv8EB5AHDw4CQAUO/wQGkAgPDQFABg7/BAWQCg8LQAEIDv8EB5AKDwwB",
        "MAEIDv8EA6AFDw18Dg8A/wAMoAn/DAnwAggPCFAMDwgBQAEDCw8MsAgPDgIwAQgO/wQJkAEMDw0CIAgfDgkGBRMiATITBAYHCAqQAQwPDgQgCh8N",
        "CAYEAyIRMhMEBQYIB5ACDQ8NAxACDB8MCAUEAiEAMRIDBAUHCAaQAQwPDgIQAQ0fDQgGBAMiETIDBAUGBwkHkAINDwswCx8OCQYEAyIRIhMEBQYH",
        "CQeQAQwPDgMgCh8NCAYEAyIRMhMEBQYIB5ABDA8MASAJHwwIBgQTIhESExQFBggHkAINDwwBEAELHwwIBgQDIhEyAxQFBwgGkAMODwkgAQwfDgkG",
        "BAMiESITBAUGBxmQAw4PCiABDB8NCAYEAyIRIhMEBQYHCQagBK8OAAIBQAgPBkABAqAJ/wwJ8AIIDwdQDQ8DcAIfAaABDA8NARABDB8MBwUDAgFA",
        "IRIDBAUGB6ABDA8NAwAGHwgB8A8BCx8GAQkPDgTwEAEMHwgFDg8MA/AQAQwPDgYDDA8NBfAQAg4PCwEACR8HAfAPAQwPDgYACQ8OBfAQAQ0PDAIA",
        "CQ8NBGACFfAGAg0PDAIBCw8NBHANDgPwBQQfCBAKDw4HAfAPAw4PCxELDw0F8BAEDwhwDA5wCA8G8AISAZAGDwwwAQJAARLwAggPB1ANDwOADQ8D",
        "sAEMDw0DAQsPDQTwEQELHwwfBvATCT8NAvACAwXQAQk/CxEgCAfwDQo/DQIAAQTgBgHQAw4PDQsfBQAB8AAB4AEKPw0CgBoC8AYBCx8NDw0BcAUP",
        "DfAHAQsfDg8MAYANDwLwBgUfDAoPDgNAAgwtCwTwBgMNDw4NDwwB8BEEDwhwDA5wCA8G8AkFCwUgBg8MIAUPDPAECwgGAxAIDwdQDQ8DgAwPBsAB",
        "Cz8NAfAUCC8HgAUeDw4MBvAFBQ0PDQIQAgHgCQ8J4AQMDwsAAg0EAAYfDQWAAQXwAQUNDw0BEAcPDgkEoAcPC+ACDS8FAAEOCQHAAg0H8AAGDg8N",
        "InAODwLwCAgfDgIAAmAEDwxwBQLgBw4PDQGQDA8C8AcDDS8EUAZfBfAGAgsfDQIQBB28HQTQBA8IcAwOcAgPBvAJDA8IIAYPDCABDg8G8AICTxwP",
        "CFANDwOACg8I4AcODw0CAAgG8AED8AEDDw6QCF8C8AUGDwsgDg8ODAoIBgQCYAEODwXwAAcPCQAKDwwAAQgvCQFgCw8H8AEFDwsgCT8OCQNgBh8K",
        "8AABCQ8LEAsfDQSgAg0PDgHwAAYPCwAJDwgBUA4PAvAJBQ8LAAQPCQFABA8LUAEKDwrwAAYPChANDGsODwxrDA3gAQoPCRALCAEQAwIBAAEJDwzw",
        "CAgPCCAE/wAE0AQPCHAMDiACMAgPBjABAvACAx8CIAYPDDAFDw4C8AECCQoMDk8OCgYBEA0PA4AIBwHwAAUPCwAEHwsC0AMPCPAAAg8OkBUDAgYf",
        "BPAFBg8LEAOfDQsIBgMACA8N8AEHDwkAAg4PBhACCh8NAkAKHwfwAQUPCzAODwkMLwwEMAcfCvACBQ8LEAEHDh8GgAMNDw0C8AEGDwsBDR8OBUAN",
        "DwEQCw4PDgsC8AEFDwsACx8OBTAEDwtABA4fB/AABg8KEP8EDvAABw8IAAcvCQJAAR/wCAcPCCAEDwuwDQ8D0AQPDXoeEALPCvACCg8KMAYPDEAL",
        "DwnwBgIFC08GEA0PA/AMBQ8LAAIJHw4EwAwPDQHgAg8O4A4PBfAFBg8LEAEGDg8LBggKDA5fDh8F8AEHDwkQCA8MMAUODw4DIAkfCPACBQ8LMAwP",
        "BAACCA0PByAIHwnwAwUPCzACCx8HYAQODwwB8AIGDwsQBQ0fCQEgDQ8BAAFPC/ABBQ8LEAUMHwggBA8LIAEJHwwC8AEGDwoQAgFgDA8CYAEC8AAH",
        "DwgQBAovB0AMDwIwBA0B8AAHDwggAw8LsA0PA9AErw4ABQINHBsNDw0bLAnwAQMfAzAGDwxABB8C8AcIDwgCBQkFEA0PCwTwCwUPCyADDB8GoAgf",
        "A/AAAg8O4A0PBfAFBg8LMAQPDgFAAwUICw4fDPACBw8JEAIfAjACDQ8OAwAIHwjwAwUPCzAMDwQwFBAJHwfwBAUPC1AJHwVABh8KAfADBg8LMAYf",
        "DAEQDQ8BAAEEAQACH/ABBQ8LMAYODwsBAAQPCxAGDg8OB/ADBg8KoAwPAvAJBw8IMAIJHw0EIAwPAyAEHwrwAAcPCCADDwuwDQ8D0AQPCHAMDgoP",
        "BEAIDwbwBwwPCkAGDwxQDQ8K8AcIDwdQDS8NBvAJBQ8LQAkfBoAEHwfwAQIPDuANDwXwBQYPC0ALDwiAAx8F8AIHDwkgDA8HQAEMDw4JHwjwBAUP",
        "CzAMDwRQAQsfBvAFBQ8LYAkPDgIgCR8I8AUGDwtAAw0PDQIADQ8BUAsPA/AABQ8LQAMMDwwBBA8LAwwfCgLwBAYPCjACAUAMDwJAAQLwAgcPCFAC",
        "Ch8JAQALDwMQBA4PDQLwAAcPCCADDwuwDQ8D0AQPCHAMDgYPDUAIDwbwBwULAkAGDwxQBggC8AcIDwdQDQ8JDR8NBfAHBQ8LUAgfBGABDg8K8AIC",
        "Dw6AAwEwDQ8F8AUGDwtAAw8OAXALDwvwAwcPCSAHDwtQAQwvCPAFBQ8LMAwPBEACDS8LAvAEBQ8LcAwPCgACDA8OBPAGBg8LUAELDwwADQ8BUAoP",
        "BfAABQ8LUAEJDwwEDw4fCwPwBgYPCiAC/wAK8AIHDwhwBQ4PDQIMDwIABQ4PDAHwAQcPCCAD/wAD0AQPCAYBUAwOAAoPBjAIDwbwAwECAYAGDwyQ",
        "AQIB8AMIDwdQDQ8DAAUNHwsD8AUFDwtgCg8NYAsPDQHwAgIPDoANDAIgDQ8F8AUGDwtQDA8HYAQfAvADBw8JIAMPDWAJHw3wBgUPCzAMDwQwBQ4P",
        "DAQNDw4E8AMFDwtwAx8HDg8LAfAHBg8LcAsPCQ0PAVAIDwfwAAUPC3AIDwwfCwTwCAYPCiACDFoOD1oLCPACBw8IEBoEMAEKDx4PAQcfCvADBw8I",
        "IAMPDrsODwPQBA8KDwhQDA4AAg8OPA4PDTwNDgKwA/8KBNABMAgPCAABAgEQDQ8DIAYOHwkB8AMFDwtgAQ0PB0AIDw4D8AMCDw5wBh8DIA0PBfAF",
        "Bg8LUAYPDWANDwjwBAcPCTAfAUAJHw4PB/AFBQ8LMAwPBCAIHwkQAQkfCPACBQ8LgAsfDgbwCQYPC3ABDS8BUAYPCPAABQ8LEBFACB8MYBHwAQYP",
        "CqAMDwLwCQcPCAAELwwEMAcvCR8G8AQHDwggAw8MsA0PA9AEDwgMDgEAAQwvDhAK3wKwA/8KBMAGrwcQDQ8DMAEKHw4F8AIFDwtwBQ8OASAFHwXw",
        "AAIBEAIPDmABDg8JMA0PBfAFBg8LUAEODwRACA8NAfAAAiAHDwowDQ8DIAELDw4EBg8OAvAEBQ8LMAwPBCAEDgZABh8KAfAABQ8LAAECAUAFHwJw",
        "AQLwAAYPCxARQAQvAVAFDwnwAAUPCxAD/wIE8AEGDwqgDA8C8AQRIAcPCRACCA0fDAMgBS8MA/AFBw8JIAMPDLANDwPQBA8IBQ8EAAQPCwkeEAQP",
        "CiAIDwZAAcABApAGDwygEcAMDw4tDg8ODQ4PBxANDwNQBQ4PBsADDi0ODwuADQ8HEAMODwjwAQ5fYAkPDgEwDQ8F8AAEDi0ODwtgCQ8KQAwPBfAA",
        "Al8KMAsPBRADDQ8MAhALDwvgAQ8OHQ4PCzAMDwSwBQ8IwAIgBQ8LAAP/BAygAw8+DwsQCP8DC6ABDw4dDg8MEAIfTA0PDlwfBLACDw4dDg8KIHsO",
        "D2sMBLADXwlABQwfBxADHwnwAgMOLQ4PCSADDw67Dg8D0AQPCAEPCAAEDwQADA4gDg8BEAgPBvAPBg8M8AoGDw0gCA8HIAEQDg8EYAIHEAGgA18M",
        "gAcPDAABDQ8K8AJdDgFABh8FQA0PBfAABF8MYAQfAUAF8AECDj0OCzAKDwcABR8JASACDg8E0AFfDDAMD80OBMACXwsAAx9eH44PDKADHy4PDBAD",
        "H1wfDWwNC6ABXw0QAg8OQAQPC1AMDwOwAl8LIA3/AQWwAw5NCmAFDQ8MAgYfCPACA18KIAP/AAPQBA8IAA0KAAQPBAAMDiAKDAIQCQ8H8A8GDwzw",
        "Cw4PAhAIDwcgDAYAHwWQBwywAUABgAEfAgsPDAHwDgQfCFANDwXwABFAAXAODwbwEwgPCBAJBVAHDwvgAUABMAzv0AIOTQwQAWAKDweAAbABQAEg",
        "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",
        "DwGwCB8HgAkfBBAJDwcwCQ8I8AAODwUABQ4PClAJDwnwCAgPCgELDw4gBg8eLwcQDQ8FAAIPC+ALDwcABg4NAAbfDfACBA8OAAcfBRAfAYAfAfAA",
        "Ai8NAwAfAxAKfwQQDg8B4AMPDAEJDwYABQ8MYAoPBvAHBA8N0A4PBPABBw8KMAUPCgEIHw0CMAQPDUAKHwTgDQ8HMAENDwVQCQ8J8AIODxAIDwYF",
        "DA8IEAcPDTAGDwlADQ8DoAwPAQADDwsFCg8IAAEKDw0BEA4PAQABDg8MAcACEbAODwKQAQKgAQcEASABH1AKDwtQCg8GEAwPAsALHwIwCwIgCg8O",
        "AQAJDwcwCAwF8AAODwUQAQkIUAkPCfAICA8KEAgMIAUPDAAECg8HAAMfAQACCfAACw8HEAEHAAYPDZoLDw3wAgQPDhACDAQQHwGAHwHwAQ4PDh8G",
        "DA8GEAoPDDsNDwQQDg8B4AMPDBAFBAAFDwsACQIwCg8FMBfwAQQPDdAODwTwAQQPDDAFDwoQAw0PDgQgBA8NMAcfCPAADA8GQAcPClAIDwnwAg4P",
        "EAgPBhAEBRABDg8DIAYPCUAJBLAMDwEAAw8LEAIEIAkPCxAODwEACw8LAdAM/wwOoAMvDgsHBR9QAh8CQAoPBxALDwPAAQ0PCyAGDw0wCw8LAAkP",
        "B/AHDg8FMAFQCQ8J8AgIDwogAiAFDwwgAQIABw8L8AQLDwdABg8KkAMPDfACBA8OMAEQ3wHwAQ4PBAoPCAkPCBAKDwMwCQ8DEA4PAeADDwxABQ8L",
        "Bw8NASAKDwUgAg4PA/AABA8N0A4PBPABAg8OMAUPCiABCx8EEAMPDCACDg8K8AELDwZABA8MUAgPCfACDg8QCA8GYAkPCCAGDwnwAwwPAQADDwtw",
        "CQ8IAA0PAQcPC/AADA/OH64PDqAEDQ5vCgYDMAsPB0AJDwcQBwLgBB8FAAEODwkwAh8ECQ8H8AcODwWgCQ8J8AgIDwpgBQ8MUAoPCPAECw8HQAYP",
        "CpADDw3wAgQPDmAfnB8B8AEODwMACAYHDwoQCg8DMAkPAxAODwHgAw8MQAUPCwINDwogCg8FIAoPC/ABBA8N0A4PBPABAR8BIAUPCkAIDw4DAAQP",
        "CyAKDwzwAgsPBkACDw5QCA8J8AIODxAIDwZgBA8MIAYPCTADBcAMDwEAAw8LgAsPAw0PAg4NAfAAAdAODwKgAuACBQgLTw4KAQAFDwxACQ8I8AQK",
        "Dw0ACg8NAQITEAgPCgkPBxATAvACDg8FoAkPCfAICA8KYAUPDFANDwTwBAsPB0AGDw2rDw3wAgQPDhACMB8BgB8B8AEODwMgBQ8LEAoPAzAJDwMQ",
        "Dg8B4AMPDEAFDwsAAg0PBhAKDwUQBQ8OArAECgIQBA8N0A4PBBABBwXADg8CIAUPClAIDw4CBA8LEAQfAvACCw8GQAIfAUAIDwnwAg4PEAgPBiAJ",
        "BxABHwEQBg8JIAIeArAMDwEAAw8LgAIOCwwPCQ8D8BAODwLwDgEfBAgMHwMAAR8CMAgPCPAEAh8JHwMACQ8NEAIfCw8HEA4PB/ACDg8FoAkPCfAI",
        "CA8KYAUPDEABHwHwBAsPB0AG3w3wAgQPDgADDwsEEB8BgB8B8AEODwMgBA8MEAoPAzAJDwMQDg8B4AMPDEAFDwsQAw8OAQAKDwUAAg4PBbABDQ8O",
        "CAEEDw3QDg8EAAcODw3ADQ8DIAUPCmAIDwwGDwoQCw8I0AsHAhALDwbQCA8JEAMHCwGwDg8QCA8GEAEODwsCAAwPAxAGDwkQAg0PDQKwDA8BAAMP",
        "C5AGPwnwEQ4PAvAOAR8gAQUBEAwPBjAIDwnwBQovBxAIDwsgDQ8HBQMQDQ8G8AIODwWgCQ8J8AgIDwpgBQ8MQAMPDvAFCw8HQAYPCpADDw3wAgQP",
        "DgAILwsDHwGAHwHwAQ4PAyADDw0QCg8LOg0PBBAODwHgAw8MQAUPCyAHDwkACg8FAAsPCMABCA4fDQkf3h8IDS8NA7AMDw4tDg8KAAoGQAoPDg8I",
        "AAMPDgHABi8LBQsPDNsNDwoGDC8HsA4PEAgPBhACCR8OBQoPBRAGDwkAAg0PDQLADA8BAAMPDg0ODwUCAUAMHw4BMAES8AoODwLwDgEfcAgPCDAH",
        "DwnwBQMfCyAHDwsgCA8HMAwPBvACDg8FoAkPCfAICA8KYAUPDEAFDwvwBQsPB0AGDwqQAw8N8AIEDw4QAQcOP50fAfABDg8DIAIPDhALfwUQDg8B",
        "4AMPDEAFDwswCw8CCg8FCA8L8AABBw7/BwsE0AtvCgYfCwEgAQ0fBQAJDwfQAgYKDv8IDQkGArAODxAITxIKHw0PBxAGDwkDDg8MAdAMDwIAA08F",
        "Dv8BCdABoA4PAlARAvAFAR9wBQ8LMAcPCvAFCB8HIAcPCyAGDwkwDA8G8AIODwWgCQ8J8AgIDwpgBQ8MQAcPCfAFCw8HQAYPCpADDw3wAgQPDjAB",
        "CA7fAvABDg8DIAIPDhARUAEgDg8B4AMPDBABEAUPCzACDxkPCg8NAfADBx8OBLAFDh8LBPAACw8FIAUPCgAGDg8OAyACDg8DAB4B8AIDCA4PDASw",
        "BQ0PDQcC8AAODxAIDw4NHgIQBQ4fCRAGDw0ODwoB4A0PAwADDwsQES1MHw08HQ4J0Av/BwLwBAEfcAMPDTAGDwrwBAUvDCAHDwsgBA8MMAwPBvAC",
        "Dg8FoAkPCfAICA8KMAEQBQ8MAAECAQAJDwjwBQsPB0AG3w7wAgQPDlACCx8IcBHwAg4PAyACDw7QDg8B4AMPDAABTwxACA8KHw4C8AUDDR8GkAgf",
        "DgXwAgoPBSAFDwoQAQofBSAfAAUPCfAGBg0PCYABCw8NBfADHwEACA8GYAILDwkQBi8H8AEODwMAAw8LsA4PAfAFAf8IAtACHj0fDQ4fBzAfASAG",
        "DwvwAwMODwofARAHDwsgAw8NMAwPBvACDg8FoAkPCfAICA8KIAKPBAALDwbwBQsPB0AGLIscDfACBA8OcAYODwwC8AoODwMgAR8AAgFwEQAODwHg",
        "Aw8MAAEeHQ4MQAEeHwTwBwEJHwhgAQsfCgHwAwoPBSAFDwowBh8GAAMfBgoPBOACDAtKCx8Meg4fWgsMAaABHgIACA8GcAQPChAGDw4D8AISAQAD",
        "DwuwDg8C8AYEDQ8JcA4PAmABAuAJvwcwDg8DIAUPC/ACAQ0PCgAODwUQBw8LIAMPDjAMDwbwAg4PBaAJDwnwCAgPCiACDw5NDg8EAAwPBfAFCw8H",
        "8BcEDw6AAgwPDQLwCQ4PAyABHwCvCwAODwGgERADDw3QCB8H8AoHHwpAAQwPDgbwBQoPBiAFDwpABR8FCD8O8AAC/w4B8AAIDwZwBA8LEAYPCfAH",
        "Aw8LUAJAHwMABgvwBAQPDgFgDg8C8AgDHwEQAR8QITAMDwUgBQ8L8AEBDA8MAQALDwgQBw8LIAMPDjAMDwawAgxfBRABAwJRCQ8KUQIDApASIQkP",
        "CjABkA0PBPAFCw8HEAIB8AERApARIAQPDqAJDw4DcAGQESAODwMgAR8ADRwLDA8OGxwJAA4PAaAITw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkP",
        "BiAFDwpQBQ8eDwUODwzwAQIBYAYPB1AMDwFgAQPwAQgPBkARAAQPCxAGDwkABPAFAw8LUAsNAiAREAwPB/AEDA8IYA4PAvAJDA8FEAEfgAsPBiAE",
        "DwzwAAEMDw0BEAcPCxAHDwsgAw8OMAwPBrAEbwUQBP8DCJAHXwrgDg8D8AAFXwgQC/8EC5AGbxCeL24PC5AHXwQwH0ADDwpQDg8BoAhPDnAG3wzw",
        "BgYfCBALDw0C8AcJDwYgBQ8KAAQDMAUfCgACDQ8K8AkGDwdQDA8B8AYCARAIDwYAASAFDgUDDwsQBg8JBg8I8AACARADDwsAERABDw4BIBgBAAMP",
        "DgHwAwUPDgFQDg8C8AkHDwkQAR+ACg8HIAQPDPAACw8OAyAEDw0QBw8LIAMPDjAMDwawBA0HARABFRAE/wMIkAdfDOAfAvAABV8JEAoNHEsMDw5b",
        "HA0KkAZvAQAO/wQLkAdfBTAfQAMPClAODwGgESABAnARQAoPBTABAvAHBh8HCQ8NAvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AIBCzoMDwxaDg9K",
        "CwLwAI8EEAkPBgMPCxAGDwkDHwPgjwgQBg8KMA0PARAIDwnwBA0PBlAfA/AJAw8NEAIfgAkPCCAEDw3wAAoOAzACHxAHDwsgAx8wDA8G8AcBAgFQ",
        "CQ8JUAECAZARMBHQAR8B8AABAgEQARKgAQ8N8AQRMAECEAJgDg8CAAcPDgIwAQKQAUARMB8BMAMPClAODwHwCAIwAgsEAAoPBQEJC/AABQ0EcAkv",
        "DgOABwwBwAlvCgILHw0DAAcPCzABDA8L8AEC/wYC8AAOD0wODwQQDg8CAw8LEAYPCQAIDwvgDg8MOw0PCBAMDwQgAw8LIAEODwLwAwcPDUABHwTw",
        "Cg4PAgADHwIwASAIDwkgAw8N8AECUB8CAAcPCyADHzAMDwbwEAkPCfAOAgGAAR9AEfANAQ8N8BYODwIQCg8M8AwfAQYMGwwPDisMAwAODwHwBwEP",
        "CSAGDwoACg8FAA4PA9ACDh8JAVABDB8GgAcfCMAJDwcgBQ8KEAMMDw4IDw4CQAENDwrwAQEwBg8HUAwPATAB8AENDwEwCg8EAAQPDAADDwsQBg8J",
        "AAEODwTQDQ8BMAcPBwAFDwwwCQ8GMAcPCvADAQ4PBTABFQLwCgoPBwABFQEwLw4vPg8O8AgODwQABw8LIAMfMAwPBvAQCQ8J8A0C/wQG8AYBDFsP",
        "DlsMCPAODg8CIAwPCPALHwEInwMADg8B8AcHDw0gCw8GAAoPBQAIDwngBA0fDQJQAg4PCXAHHwrQCQ8HIAUPCjAILwVgAw4PCOARMAYPB1AMDwEw",
        "EfAADQ8BMAoPAwAKDwcAAw8LEAYPCRAHDwvQDQ8BMAcPBwALDwQgAR4BMAEfAvADCA8M8BIGDwuAzwHwBwwPBgAHDwsgBB8BIAwPBvAFBJAJDwnw",
        "CgECAAL/BAbwBgH/AAnwDg4PAiADHwPwCh8hEAMPChAREA4PAfACAjANDwUQAR8BAAoPBQABHwHwAAgfDgRQBQZwCR8J4AkPByAFDwpABA4PB3AG",
        "DAOwBAkGCf8GGAoDwA0PATAKDwMCHwEAAw8LEAYPCRABDg8DwA0PATAHDwcQAzAIDwdQCg8JsBFAAh8E8AER0AIPDoADARAHDwtAAuACAWALDwcA",
        "Bw8LIAIWASAMDwbwBAoPBIAJDwnwCgoNAQACAYADDw4wAhHwAgsFIAFAAQ8NUBHwBAkGcA4PAjAHDwzwBQQDIB8BMAMPClAODwHwAQUOBRAGDw0g",
        "Bg8LEAoPBRAKDwbwAQQOHwXQCh8H8AAJDwcgBQ8KUAMODwbwBgYPCgdKDA8MWg4PSgsGDA8EwA0PATAKDwMIDwoQAw8LEAYPCSAJDwnADQ8BMAcP",
        "B2ABBQFQBA8JsAcvPi/uLwigERANDwRQAQIwBw8L8AULnwkABw8LkAwPBvADCR8JgAkPCfAJCR8GsAMPDiABDQfwAgoPDgJwAQ8N8AsHHwQADA49",
        "Hy0ODwULDwjwAwIeARAfATAEDwtQDg8B8AACDg8LAAENDwYgDQ8FEAoPBRAFDwvwAgIMHwSgAQsfBfABCQ8HIAUPCmAEHwPwBQUPClAHDwhQDQ8C",
        "UAwPBMANDwEwCg8DCQ8DEAMPCxAGDwkgAw8OwA0PATAHDwcABw8ODAsJBwUCYALAB/8MCKAHzwswBw8L8AULnwsABw8LkAwPBvACCR8KkAkPCfAI",
        "CR8IwAMPDSAIDwzwAQkfCQAGDGsPDnsM8AEHHwsBAAy/BQMfA/ACDB8FEB8BMAIEA1AODwHgAQwPDQEACA8MIAUPDSAKDwUQAR8B8AIBDQ8OAoAB",
        "DA8OBPACCQ8HIAUPCgACAUAHDw1gAQKwBQ8KUAIEA1AUAVAMDwTADQ8BMAoPBAACIAQPCxAGDwkwBwHADQ8BMAcPCAAMDm8OCwgE8AESAVAMDwng",
        "ARKgBw8uH14PCzAHDwvwBQIRUCEAB98G8AEKHwqgCQ8K8AYBCx8J0AMPDRAEHwLwAAofCRAH/wIO8AAJHwsBEAFADg8CIAEQCA8M8AABCx8GEAEf",
        "AcAODwLgCw8OAwADHwQgCw8HIAoPBSAMDwXwAwENDw1wAg0PDQLwAwkPByAFDwoAC/8BDrAG/wwEwA0PATAKDwRABA8MEAYPCvADDg9NDg8IMAEC",
        "BAcJDD8OCgUB8AYFHwHwER8CUAEwBw8L8BII3wfgAgwfCbAKDwrwBQENHwfgBA8OAAIODwbgAQwfCSARUAIPDWABAtABCx8KAYAODwJQAQ4PBtAB",
        "DB8HIAH/AgLQCh8EEAMMCjABCAEgCg8GIAUD8AUDHwhQBA4PCwHwBApvCwALDw7NLrAGHJsMHwybHAXADn8EQAQPDBAGDwrwA48JoAMIDC8M8AYB",
        "Dg8I8BEMDwagBw8L8BIBAhFwEQIB4AMODwbACw8L8AYGDgTwAAQPDgAKDwnwAAQfB7ACDw3wBwEMDwigDg8DYAgG4AkPDgUwAx7dHgPQBA0EQAGQ",
        "Cw8H8AsIDwlQCw8J8AYLDj0eDAAB8AEB8AkKDwvwCw4dPB0FQAUPDRAHDwvwAwIBUBHQAgkOA/AHCg8O8BEJDwugBw8M8DIDBNAHCQjwGQIXEAbw",
        "AhTAAx/wCAEEoAEfBPAJCAPwKgUHA/ALAQRgAQXwPAMeAvAaBAkIEAUJB/AdAfAIBgoGAfAQBw8NoAYLCvCWEfDkAQPwjRHw//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8NIB8H0B8BgHDAcC8AYDCA0E8A0FLQwJAvAsAgwDkAIbAYAGCwjw",
        "CQSgAfACAYAHCgWQBwoF8AALCgcD8AUFBvACBMADCfAxCAcGBRQTAgHwABsB0AMcAQABwAcNHgwG8AUJCwcD8AIBBcABGQLwBAMZ0AUPCwYB4EHw",
        "AAEOLwsF8AIFDC8K8A0ITw0B8AMIDQ4PDgwFEAwH0AELBrAMHwaAAR8BgAgPCfAHAQoPBGAKDi8NBtABDQhwCQ8HkAoPB+AFPw4JA/AABAwfBOAB",
        "CQ8DoAEODwlQCA4IsAUBsBKxAgMCoAKvDg0cCgkIBwUEAwEQCg8OA9ADHwACDgoCcAEFAAxPAvADAQ4vDgsHA7AFCx8DwB8D8AQEDw7AAQ0vDggB",
        "gAQMDl8ODQoDsAEFCQ0vDQXQBQ0vDgoH8A0DAgEAAw0PB/ADDF8ECB8MA6ADDQ8OAqADDB8JcAHfCfAHAg0PDgJQDV/QCx8EYAjfB+AFCAsOPwwE",
        "sAMLLwwE4AENDwswAWAEDg8IMAovA6AODwwIA4AH7wmgBAxbLB0Onw4NDw4D4AIPDgAHLwdQAQwPBAIBAAENDwTwAwELDw0MPw4LBgFQBQ0/CsAO",
        "DwTxBAUPDdABBQkOHw4IAWDPA+ADCQ4fDAKQAgsvDAXwFQYPDPADBQMBEAoPCgAHDh8EgAQOHwjQCR8JMAcJEB8NjA4PCNACBANgAg0PC0ABBQIB",
        "AAIfAsABDA8OAVAIDw2cDg8H8AMCBwwvCgFwAgovDQXQAQoCAAMfBCANrwUQBh8NDweQA08OCgUBMAUI7wnwCAMPDAECAwQGBwgLHw0C8AACDw4Q",
        "AgkfCjABDQ8OBDAMDwXwBAYPCgABBAgLLwMwBAwvCwYC0A7/CA3wAQEGDR8NBEACHwYCIBEDBw4PCfABAQcOHwZwBA4fCwTwAwHwAwIfIAEC8AME",
        "Dw0QAgwPDgRgAg4PDQPwAAYfBwABCh8EAB8BgAgPCNAHDwtwAx8FkA4PAtABDQ8LUAgPB5AKDwfwBgIIHw4EQAIJLw0G8AAJDwwQCA8KIA0PKw8N",
        "KwoPDhEODwUCDwugAQMFCQw/CwYRDw4CMAIfAUAR8AgDDwxQAw0PDALwAQIPDjAEDQ8KEAQODwwCQAwPBdABAjAFDwpAAQQIAhABCi8JAvABDv8I",
        "DfAEBy8HMAMfgAkPDPADAgofCFAGHw4G8AUN/wsB8AICHzAKDw4DQAENDwwB8AIIHwYNHwkBAB8BgAgPCNAHDwtQHwIIDwyQDg8C4AIODwZACA8H",
        "kAoPB/AIAgwPDgMQAwovDAXwAgENDwUAAg8OARANDxACDwkgAQwPCgkPChAODfAAAQ4PDi8MDwpAAh8B8A8DDwxQBw4J8AMCDw5AAQ0PBgcfCQFQ",
        "DA8F0AkPDAYBAAUPCpADDR8LA/ADDg8D8AQFDw3wBQIMHwYgAx+ABg8O8AUIHwYwBR8MAvAGCB/7Ag4PDSsNAaABUAEfATAKDwxACw8NAfAECS8O",
        "BSAfAYAIDwjQBg8OXB8RDg8DgA4PAvAABg8OAjAIDweQCg8H8AoKDw0GDC8KA/AFBQ8MEAwPBRANDxACDwkwAg4vAhAMD/ABDg8CAwgNHwRAAh8B",
        "8AUIDHsMDw5rDAsMCfABAg8OUAIvDQRwDA8FwAINPwoIDwqABA4fBvAFDg8D8AQFDw3wBwofBhADH4AEHwHwBQcfAhADDg8LAfAHAx8CgAIMBUAJ",
        "DwjwAAkNAzABHwEwAQ0PBSAEDw4C8AQEDR8MATAfAYAIDwjQBZ8BAAkPCIAODwLwAQsPCjAIDweQCg8H8AsLLwwHAfAIDQ8BAAgPCBANDxACDwlA",
        "Bx8KIAoD8AEODwIQAw8NUAIfAfAFCP8GCvABAg8OEAIBIAkPCkABAiAMDwXgAgcLPwpwAx8NHwfwBA4PA/AEBQ8N8AgJHwMAAx+AAx8C4AYCQAsP",
        "ChALDwsQAvAHDQ8GYAEIHwxABg8K4AIOHwggAR8BQAUPDSANDwXwAwMLHw0PDgEwHwGACA8I0AUPC1AfAQAFDwyADg8C8AECHwQgCA8NnA4PB/AA",
        "EgFwAx8EkAES0AgPBQAFDwsQDA8QAg8JEAEgDg8F8AYODwIQCg8FUAIfAfAFCA8IYAMPDHAHDwnwAQIPDhAO3wEQDA8F8AICBw0fCgJAAg4PCQAF",
        "Dg8LAfACDg8D8AQFDw3wCQwPDAADH4ACBwLgCw8MATABDg8DBA8OAgAIDwrwBggPCkABBw4PDgdQBQ8M8AABBw4PDAEAAh9gDA8FAAYPDPACAgkf",
        "DgYACw8IIAEfAYAIDwnQBQ8LUB8BAALPAvACCQoABwwHCt8HAhbACf8KC9AFDwcAAw8NEAx/CxACHwrwBg4PAgADDwxgAh8B8AUHDwhgAw8McAcP",
        "CfABAg8OEAwLOg4PCyoLDA0BEAwPBfAFBQwPDggwDA8JIAIMDw0C8AEODxMOBfABBQ8N8AIGBwYwAx8FAx9AFwbwAwIODwpACA8JCg8GEAQfCPAF",
        "BA8NQAcPDggBYAMPDfACAgsPDQIDH2AGDwkACw8F8AIFHwgBEAQPDSABH5wODwnQBQ8LUB8BEA4PDXwfAvACAQABDi8LBJABBgwfDgGwCQ6dDh+t",
        "DgvQBA8JAAEfEAwPWA8LEAYvAvAFDg8CAAMKBGACHwHwBQgPCGADDwxwBw8J8AECDw5wDA8DgAwPBfAHBQ0PDAMABw8MQAEMDwfwAQ4PBA0fCPAA",
        "BQ8N8AIMDwtACw8LAx9ADA8K8AQEHwUwAg8ODw4wBR8E8AECAQABHwJABQGAAg8OIAEC4AkPDQUPDmABDw4BDwzwBA0PBjAODwMQAt8K0AUPC1Af",
        "ARAMDwRwDg8C8AUBBQkOHwwEUAIJDj8LA/AIBA8N8AkJHA8OGx8BAAwPUA4LEAoPCw8J8AUODwKgAh8B8AUIDw1rDA8Oew0PCvABAg8OcAgKA4AM",
        "DwXQAYABCQ8OBw4PA1ABAyAB0A4PAwEKHwdgCA0OLy4PDfACCw8KQAQfBR8BMAsPCfAFCA8NQAwfCEAIDw0B8AD/DgzwAAcvC3AMDwkPB/AEBg8M",
        "MAkPCCARMB8BQAHQBQ8LUB8BEAsPBnAODwLwAgZAAQYNHwsCEAEJLw0JBQGwAQkEoAIfsAIDoAp/AwAMD1AOCxAODwIPDuABDj0fPQ4HUAIfAfAF",
        "Cf8GCvABAQ8OIAkKiRowDA8F0A8ejU+dHg/QDg8DEAgfA0AEnw3wAgoPCVAODwcaATALDwnwBg0PBzAIHwNQDQ8I8AAMGwoNDw6aC1ofCwobCvAB",
        "CB8JcAgvA/AEAQ4PAyAEDwuAHwHwBAUPC1AfARAKDwdwDg8C8AABDA8FYAYNDw4HBg4fDAXwAAkfDQcBcAEfAYAECw8NAZARQAsPAwAMfwsAAg8N",
        "AAsPBeC/B1ACHwHwAhoFAgFwBA8MgBHQAwkAAQ8OIAuvDjAMDwXQ/w7QDg8DIAoPDEAFDw0BMAEHDw3wAgoPCVAMDwZgCg8J8AYGDQcwBh8BUAUJ",
        "AvAEBQ8McAEKDFANDwPwBgwPBnAGHw7wBgkPCSABDw6AHwHwBAWfARAJDwhwDg8C4AMNHwZwAQg/DAXwAgMIDR8OBxALDTwfPB0QBAsvDAXwAQsP",
        "BAAMDxgJDwwYBwAFDwoABQ8K4B8gDg8CEAcPBlACHwHwAQMvDgoEYAUPDfAJDA8JAQ8OIAsPARAGDwYgDw0wDA8F0AIBoAELDwqgAQLQDg8DIAEO",
        "DwQwBQ8LUAUPDfACCg8JUAoPCGAKDwnwAAEWAYAFH5ABFgHwAAIfAUABBw4PDAJADQ8E4AEKAyABHwIAAgFABB8KQAECA9ADDw4wDg8CcB8B8AQF",
        "Dw5bHwEQCL8C0AcfDgMgBAFAAQ0fDgPwBgMKHw0FDb8OAQofDggC8AMKDwUADA8QAg8JMAcPBwABDw7gDg8gDg8CEAcPBlACHwHwAQIGCQ0vDQcB",
        "MAIFBPAJBh8GDw4gCw8BEAYPBiAPDTAMDwXwCgELDwwB8AsODwMwCA8JMAUPC1AFDw3wAgoPCVAIDwlgCg8J8AABHwGABA8OkAIfAfABDg8DMAcO",
        "Dw4GYAwPBeALHwoCAAYPDRD/AwHQDQ8EIAwPBHAfAfAEBQ8LUB8BEAgPDnwfAsAKHwsBIAQPDQMgAg0PDAoPDgPwBwMKHwwBoAUODw4IAfAACDwO",
        "DwUADA8QAg8JMAkPBRAMDwTQDg8gDg8CEAcPBlACHwHwBQIHDB8OCQcJWgkIBwPwBAUvDiALDwEQBg8GIA8NMAwPBfAFCQ4KEAINDAHwDA4PAzAD",
        "Dw4wBQ8LUAUPDfACCg8JUAgPCmAKDwnwAR8BgAUPDpACH8ADCwEQDA8GMAUNBwFwCw8G4AIIDg8OBwwPBhAPHTwNHw1MHQ8BoAEQCA8JIAoPBgEC",
        "AUAfAUABAsAFDwtQHwEQBw8JcA4PAsADDQVAAwwfBQABDQ8LAQAIDw4E8AcBDR8NA4AILw4F8AEJXwUADA8QAg8JEAIACw8DEAgPCNAODyAODwIQ",
        "Bw8GUAIfAfAIAggOzwkwAuAGHw4gCw8KGQsPDCkPDTAMDwXwBQgPCSAR8A0ODwNADg8DIAUPC1AFDw3wAgoPCVAHDwtgCg8J8AEfAYACFpACH7AB",
        "Dg8NAgAJDw37AA4PBvABAQkvDgGQHwJAAdBfLh8IBv8BA7AFDwtQHwEQBw8JcA4PAvAHCR8GCw8LMAcPDgPwBQINDwsJDw4EYAkPDhUODwfwAAgP",
        "BRAJDwUADI8ADA8BEAYPDNAODyAODwIQBw8GUAIfAfADAQsHMAU/CQEQEQIGHwIQAQ0K4AgPDgEQC68NMAwPBdAZAzAIDwkAAw/dDgjgDg8DQAwP",
        "BSAFDwtQBQ8N8AIKDwlQBw8LYAoPCfABHwHwBgIfwAMNDw0BCP8ECPADBB8OBJAfAjAJDQHArwoGDh08Hw08HQ4DsAUPC1AfARAHDwlwDg8C8AMJ",
        "ASAHLwwBQAgPDQLwAwQNDwsQBh8FQAkPDgMQAw4PB+AIDwUQCQ8FAAl6CwANDwEQAgcB0A4PIA4PAhAHDwZQAh8B8AMFHwUgBQ8KBQ0PDgdACQ8G",
        "EAkPDQHgDA8KEAsPARAGDwYgDw0wDA8FwAEvDAYBAAcPCQAD/wAI4A4PA0AJDwcgBQ8LUAUPDfACCg8JUAcPC2AKDwnwAf8M0AINDwsR8AIR8AMI",
        "Dw4fBoAfAiAJHwXAAgEQCg8HIBFwHwHwBAUPC1AfARAHDwlwDg8C8AEBCg8LMAYfBWAKDwwB8AEHHwkwBR8DIAgvCSADHgHQCA8FEAkPBbAOD/AE",
        "Dg8gDg8CEAcPBlACHwHwBAUPDgIQBQ8KEAYODwwDIAYOBQAGHwPwAAIfBAALDwEQBg8GIA8NAw4dHw4NDguQAQYKDR8OCAkPCRABQAQPC1AR4P8J",
        "DvACCQ8JUAcPC2AKDwnwAAH/DAHQAg0PCPAXBh8DBx8HcB8DAAELHwXwAgcPCsAfAfAEBp8BEAe/A/AAAgwPDgRACL8J8AECDAZQBw8NAQAEDw0D",
        "DA8KIAMB4AgPBRAJDwWwDw5AAQPADg8gDg8CEAcPBlACHwHwBQcPCxAFDwogAQofBxARAAQfBfACCA8NAAsPARAGDwYgDw0DfwvQAwgOLwlwBA8L",
        "8AYB/wrwAgkPCVAHDwtgCg8J8AEB8AoC8AACH/wFDQ4D0AgfBhAGHwVQAR8DAQ0PDgTwAwMPDrABHwHwBAYNfA0CEAgOnQ4E4AcODw0CYAofahsC",
        "8AMIDVwfCAENDgMAAQwPC/ADCQ8FEAr/BwGwDg8gDg8CEAcPBlACHwHwAgIFBAAMDwUABQ8KMAIFDg8KARAEDg8HAwYEsAIgAQ4HAQ2vDgABUBHw",
        "AAEGDQ8JcAQPC/AHAgFQBg8KIAUPC2ABAvACCQ8JUAcPDGAKDwnwCAIDAmABEvAJB/8IA9AFDgcwCQhgARkDAAgMAvAEAR8CoAIfAvAuAx8JAXAB",
        "Dg8E8AwJfw0CCQ8HIAENCQHwAgkPBhAJHKsMHysNHA4BsB8tHy0ODwdQAh8B8AIGDwsABA8MAAUPCiAKDgMCDA8NAwAMDwcACA8IsAwJIBEMDw05",
        "DA8MKQrwDAcPCXAEDwvwDwYPCiAFDwvwCwkPCVAHDwxgCg8J8AgJDwlgBQ8N8AoNDwfwBAIB4AIwAhZgAhTwCgsKAwYPDGAFHgkC8AsEG2AEG/AH",
        "BgQwBAoJMAcPDQMY8AkREAECAQARAAEIAAQJBwAB8AQEBgPwAAIPDRACDQrQAb8IUAIfAfACBQ8LEAgCAAYPCwABCw8MAhAKDw4EAQUQCA8IoAUf",
        "CjAGHwQgAh4C8AsBDAQABw8JcAQPC/APBQ8LIAUPC/ALCQ8JUAgPDGAKDwnwCAgPCWAEDwzwCgcPCwQKCGADCgnwDQMPDmAGDwvwDQUPC2AEDw3w",
        "DQQPDmAEDw7wDQUPDTABBwIEDw7wDQgPCmAGDwvwDQIYgAIPDgAFDg8F4BEgDg8CIDEwAh8BMBGwBQ8LQAQIBgIODwkBMBkBMAgPB7AFHwkwBg8O",
        "AiAFDwvwCwoPDAAHDwkALj0OH10eDfAGBQ8LIAUPC/ALCQ8JUAYKCWAKDwnwAAIBUAgPCWAEDwxgAQLwAQEDAAUPDGAEDw3wBQIBUAMPDmAFDwtg",
        "AQKwAgFQBQ8LYAQPDWABArACAVAEDw1gAw8NYAECsAFgBA8MYAMPDXABsAMBUAcPCWAGDwtQEQPwBAMPDmAFDw4XAR0D8AUODwJABt8NsAUPC4AF",
        "BMAIDwjABB8GMAgPDDALDwbwCQYPDgIABw8JAA7/AQ2wAgFwBQ8LIAUPC4ABAvAACQ8J8AAKDwngA/8NDrADAVAEDwxgAw8NYAEDAaD/DQ6w/w6w",
        "/w6wLk0OH20OH10eDwGg/w0OsAIBUAIPDWAEDwwgASABAvACDg8CQAbfDbAG/wwI0AUfBDALDw0sDQ8OAhAePQ4PBrAEHwUQBw8JAAIBQAQPC2AB",
        "AqAC/w4B4AkPCfAACg8J4AMPHk0ODw5tDh9NHg8OsP8OA6Afbh9+H24PDrD/DrAebR99H20OD7AO/w0BoA8tPA4PDmwNDw5MLQ6w/w7wAg4PAkAB",
        "AgGgAQKwBg8OrR8OrQ4J4AgPDgEgAg5fDQEQDm8GoAMODwcgBw8JcAQPC/AEAv8OAeAJ/wQJ8AABYAgPCWAEDwxwAbAODVwNDw5sDR9sDQ4DoAFg",
        "Ag8OYAUPC3ABsAJgBQ8LYAQPDXAC8AQEDw1gAw8N8AUCAVAEDwxgAw8NYAEC8AQHDwlgBg8L8AUPHUwNH2wNH1wdDvACDg8D8B4FDw4B8A0MDwow",
        "Bw8MMAEgAgFAEbAYMAgPCXAFDwzwBQIB8AoBAvAACv8ECvAICA8JYAUPDfANBA8MYAMPDfANAw8OYAYPC/ANBg8MYAUPDvANBQ8OYAQPDvANBA8M",
        "YAQPDfANCA8JYAYPC/ANAw8NYAQPDPAKAR8E8B0BDQ8H8A4EDw0BIAEfBPASCA8KcAYPDPAzAiHQIQLwCAgNCWAFDQzwDQUPDWAEDw7wDQMbYAUL",
        "CfANBgwLYAUc8A0FHGAEHPANBQ4MYAQODfANBwsIYAYLCfANBA4NYAUODPAKARYC8B0DDQzwEAYBQAYE8BMGCQdwBBjw//DSAfD/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8CMCGfAPAQPwEgUJ4AEFwAkLB/AWAQoGAvAGAwcLAfAK",
        "CAsMDQ4PDg0IAfAJCgsEwAYLCPAVBBoB8AECAZAB8AACsALwAgMX8AQBBIAS8A0B8AYB8AIJsAUK8BAEGgHwKAMKLwLwCgIgCg8FUAILDgXwBgMO",
        "DwwBsAINDwOwCw8I8AAHDQ4vDgsDwAYvDQgC8AACCA0vBvAKDn8J8AkNDwbACA8K8BUEHwHwAAEMByALDg8OCwEADQbQBg8DkAYOARAEDg8ODASA",
        "Bh/wAwINCxACDh8NBQMNB0AHDA4/Dg0LBrABDQMQDh8NBaADPw0G0AwPBTABDA0ODQgDHwhwBQ0ODw4I8AEFHwFgBwwOTw4NCwbQCwkFAvAAAQcN",
        "Lw0HAcALCAOACA8CAAEMHwcwAQwfDgGwAwFwBx8NApADDh8IsAoPB/AADG8MwAcLDj8JAbABCU8MCPAJAQkHBAIBAAEJDw4B8AgM/wEK8BUEH/AB",
        "CQ8OAQABTwcIHwoBkAEKHwyAAh8GEAc/DYAFDw7wAwQfAgAFPw0HDw0wBK8HoAoPCQACPw2gBl8IwAkPDDADTwULHwNgDk8E8AAEHwFQBb8JsAE/",
        "DgoGAoACBww/CwXgAS8NBwJQCw8LIAgfCCAIDw4NDwSwCQ8MCAUCMAcLDg8NAXADDg8OBcAKDwfwAAUDASAFDw7wAAMIDR8OCIABBw4fDQgD8BQB",
        "HwTwCAwPDswODwnwFQMf8AEDHwYAAQMBAAgPCgEJHwsBgAsfCwKQCQ8MEBIAAh+ABA8N8AQNDwcAEgABHwEODwQgBw8LAkACCA8OoAUPDgARAAEO",
        "D6ADAgEAAQcPDgGwAh8CIAIEAQAIDwgBDA8MYB8FAgkPCPAABB9gCA8NAwEwAQMJHwGgAgkLDU8NCQQgBQoNPwwHAvABAgsOPwwGMAIODwQgBh8G",
        "AAIfBAYPCLAITw0KBwMfAw4PC2ABDg8MAtAKDwcAA4AIAoADDw7wAwYOHwsBUAIMHwwE8BgMDwfwCAsPBsAIDwngAQLwBAMf8AIKDwtABQ8KEAQf",
        "C3AKHwewAh8CQB+ABA8N8AQHDwtADg8ACQ8IIAcPB3ANDwOgDg8DMA0PAAECAYABAgEADA8EwAsPBmAGDwgAAh8EUB8BAAMPCvAABA8OYAgPCYAN",
        "DwXgAQQICw4vARAILwsHAvAHAwcMLw4IAhAIDwswBR8FCA8KAAMPCrAHDwkGCQ5fAAMODwlQDA8MAeAKDwcFDgpgCg8MgAMPDvAEAQcfDQEwAg0P",
        "DgbwGgkPCfAICw8GwAgPCeAFDw4MCggHBQMBsAMf8AIFH0AFDwogBB8IUAkfBtAMDwdAH4AEDw3wBAMPDkAODwAFDwsgBw8HcAkPBqAKDwYwDQ8A",
        "B88GAAgPCMAGDwtgBg8IEAkPClAfAQACDwvwAAQPDmAIDwmACg8H8AQECQ0CEAEIBAHwDQIHDS8BAAEfAjAIDx4PAgABDwywBw8HEAwPFgkPDhAF",
        "HwMwCQ8NAvAACg8HCB8IUAQfCXADDw7wBgQODwwgAw4PDALwGwYPDPAICw8GwAgPCeAGnw0LCggGBQMBIAMf8AIBHwMwBQ8KMAUfAzAFHwbgBw8K",
        "QB+ABA8N8AUODwIwDg8AAR8gBw8HcAgPCKAHDwkwDQ8ABgsaaRoLBQAFDwvAAg8OMAQQBg8IEAQPDlAfAQABDwzwAAQPDmAIDwmACA8K8BQFDAHw",
        "BwQLDwEQCg8HQAsfCyAPCLAHDwcQDA8DEA8OIAkPCyADHwLwAQoPBwAIHwRQBR8DYAMPDvAHAw4PCAABDQ8KAfAcBA8O8AgLDwbACA8J4AIDBAUG",
        "CArPDRsfBQMB8AAMDwYwBQ8KQAkPCyABDg8J8AAEDw1AH4AEDw3wBQwPBDAODxANDwMQBw8HcAYIAqAEDwswDQ/wAQMPDtANDwEgHQAGDwggDg8C",
        "QB8BAAEPDfAABA8OYAgPCYAGDwzwEgILHwrwCQMgBg8KQAEODwcgBMAHDwcQDA8DEA8OIAEODwMQCw8I8AIKDwcQCQ8NAVAJDwxAAQADDw7wCAYf",
        "AggPC/AQAwSzBR8B8AcL/wEJ8AUCHwECAwUHCQoMDq8ODMAKDwgwBQ8KQAEODwUQCQ8NAfAAAR9AH4AEDw3wBQkPBjAODxALDwUQBw8HEAgcCgLg",
        "Ag8NMA0P8AEBHwHACw8EEAMPDAAGDwggCw8FQB8BAAEPDfAABA8OMAEQCA8JgAUMBbADBAHwAQEILwoC8A0CDw1QDg8N8AEHDwcQDA8DEA8OMAkP",
        "CQAEDw0B8AIKDwcQAQ0PCDAIEQ4PBiAGDAEDDw7wCQwPDA8OAfAQA/8AAvAABwYBMAsPDswODwnwBQIfAYACBAUJHwwOLwzACA8KMAUPClAHDwsA",
        "Ah8D8AIODwIwHwABAgFABA8NUAECAbAIDwcwDg8QCQ8HEAcPBxAOLwzgAR8wDQ8gB9sfA8AJDwYQCA8GAAYPCCAJDwdAHwEQDgigAjAEDw4gBQ8L",
        "BAgPCYAB0AkfDAoHBAKQAgkOHwwE8AEBDQkGA5AfQAIvBvAABw8HEAwPAxAPDjACDw4ACg8G8AMKDwcgAx8CEAUPDAAHDw0QAQ4PBwMPDsADDx59",
        "Di8OjR4PA7ARYAwPDr0OBOAFHw4JAxALDwbACA8J8AUCHwGwAx8QAQIVwAYPDDAFDwpQAR8BCA8J8AMNDwMwHwAK/wIHsAYPCTAODxAHDwgQBw8H",
        "EAMBAg4PAuAODwEgDQ8gBP8ABcAGDwgQDg8BAAYPCCAHDwlAHwEQAqACDgkgBA8OIAsvDg8J8AgNbw4MB1AHLwwF8AMFTwwKBwQBMA0PAjAFDwsP",
        "DPAABw8HEAwPAxAPDkANDwMfAfADCg8HMAoPCQABDQ8IEA0PBgAJDw0BAw8OwAP/DAOwBw8KA0AGDw3wDQIHDS8LBAsPBsAIDwnwBQIfAbADH/AD",
        "BQ8NMAUPCmALDwYODwLwAwsPBDAfAAr/AgewBQ8KMA4PEAYPCRAHDwdACg8E4A0PAiANDzAODwNQBw8JIBHABQ8JAAUPCRAGDwggBQ8KQB8B0Akf",
        "CwEAAw8OMAMJLw0D8AcBCg8MBQgKDR8NAAULAxACDgoEYAIKBKAFDg8NCw4/CzAMDwMwCA8GDA8E4AcPBxAMDwMQDw5ACQ8MDwrwBAoPBzADDw4A",
        "CQ8MIAcPDAQfBAADDw7AAQIBkAsPB6ABAgGgAQ4vDAUgAQ4PBfAPAwgOPwbACA8J8AUCHwGwAx/wAwQfPh8KYAcPDg8L8AQKDw49H4AEDw3wBQQP",
        "Dj0fEAUPChAHDwdACA8G4AwPPR8wCw8GUAIPDvACBA8KAAQMAxAGDwggBA8LQB8B4AcfDAEDDw5QAQsvCQHwBwwPBiABBQcBDR8LAgABYAIJHwyw",
        "Ag4PBQABBAcKCREQCw8EAAECAAsPAwUPCuAIDwcQDA8DEB8AASAGLwVQEbAKDwdADA8JHwMgAR8ODwgQAw8O8AoJDwrwCgEHDS8MBQABCg8L8BEB",
        "Bg0fDs0ODwrwBQIfAbADH/ADA38KYAQvBPAECn+ABA8N8AUDfxAEDwsQBw8HQAcPB+ALbzAIDwpgDA8E8AEDDwtQBg8IIAQPDEAfAfAABA4PCwMP",
        "DmAIDw0fDgfwBgIODwNQAgkvCGAHDh8OCAGwBA8OA0AHfw0ADQ8BAB4B0AkPCBAMDwMAAR8CLw4/Xh8HsAoPB0AGLwZACx8MIAMPDvAKCA0K8A0E",
        "Ci8OP94PBvAEBQ0/Dq8L8AUC/wLwAwIfMAUPCgADATABLwFAAROwCQ8HMB+ABA8N8AUDDwwwDg8QBA8LEAcPB0AGDwjgCg8FIA0PAAYCAAIVYAcP",
        "CCAHBbACDwxQBg8IIAMPDEAfAfABAg0PCw8OYAgPCQIKHwwD8AUFDw0BYAIKHwwCIAIMHw4HAeAGDw0BMAYNDAsODw0sAR8QCQ8F0AMFAxAMDwMA",
        "ARQC/wAHsAoPB0ABHwpQCB8CIAMPDsAHCQj3CBgG8AECCA7/BAbwBgcOHweQEfAFAh/eH/ADAR8BIAUPCgAN/wEIsAgPCDAfgAQPDfAFAg8NMA4P",
        "EAMPDBAIDwdABg8J4AkPBSANDwYPDgUHDQxrDA8NAAEMDw4CgAUcDw5bDQ8IIAMPDUAfAfACAg4fDmAIDwkQBA0fCQHwBAkPCoAEDQ8OBAAEDh8H",
        "AfACCQ8LcAsPBCACDw4QBA8K8AMMDwNAAjAODwEgAQ8OAQIBsAoPB0AIHwRABC8BIAMPDsAK/wwJ8AQGDR8LAsACAfAHAQofCwLwDwIfAbADH/AD",
        "AR8BIAUPCgAND04ffg8IsAgPCDAfgAQPDWABwAIPDTAODxADDwwQCI8K4AkPBSANDwILHw2/BA0PDQSQBr8IIAIPDUAfAfADBR8OYAgPCSABCR8N",
        "A/ADAQ0PBoABCh8KHwwC8AUMDwhgCw8EIAMPDSAODwGwEgEgDA8DIAECQA0PAiABDw7gCg8HMAUvBzACDi8EIAMPDsAHCRiHCQ8OlxgJBvAGBw4f",
        "B/AXBQ4PDgTwDgIfAbADH/AEHwIgBQ8KcAsPB3ABsAgPCTAfEAxuH14PCcACDw4wDg8QAg8NEAeMCeAIDwUgDQ8QBh8MAYACDQ8KAaARAA8OUAYP",
        "CCACDw1AHwHwBAgfA1AIDwlABQ4fBtAKCQcFBAYPDgKQCC8J8AIZBwUEBR8EUAsPBCAFDwsgCw8GsAvPQAwPAiABDw7gCg8HIAMfCQ8KIAEMDwsK",
        "DwcgAw8O8AoEDw3wFQEJHw0D8AkCAaACCx8HkAEC8AECHwGwAx/wBB8CIAUPCnAJDwnwBQcPCTAfEAz/AAnAAQ8OMA4PEAIPDfAMCA8GIA0PIAQf",
        "CYALDwrwAA8OIAMBAAYPCCACDw1AHwHwBQoPDFAIDwlQAg0fA7ABfwuQBS8F8AEBfw0BQAsPBCAFDwogCAsEsAsOPR9ND0ALDwMgAQ8O4AoPBxAC",
        "Dg8GAw8NEAELDwwBBw8KIAMPDvAKBA8N8AoCsAMMHwegArALL64vjh8O8AECHwGwAx/wBA4PAiAFDwpwCA8K8AUHDwkwHxADAUAEDw1QEsABDw4w",
        "Dg8QAg8N8AwIDwYgDQ8wBR8FYAUPC/ABHiAMDgEGDwggAh9OHwHwBQEODwdACQ8JYAEMBcABCg8OBwgJCw4PBRAHBDADHwkfBPABBx8XCAkNDwpA",
        "DQ8FIAYPCfAIDA8DkAsPBCABDw7gCg8HAAINDwkQHwEACw8NAgAEDw0gAw8O8AARcAQPDYAR4C++L44vsAv/DA7wAQIfAbADH/AEDg8+HwpwCA8K",
        "8AUHDwkwH4AEDw3wBQEfPR8QAg8N8AwIDw4tHwAHChkNDw5pDg8KGQsFwA4PEAIPDAAGDwggA48C8AYGDw4BMAkPCvAJDA8EIAYPDgEFDw4EEAEO",
        "DwgABw8OAvABCg8KIAIfBTACAwEgBw8J8AMBMAwPA5ALDwQgAQ8O4AoPBwAKDwogDQ8DBw8OAxACHyADDw7wAAr/Bgng/w6wAgGQBg8LIAkPDgVQ",
        "AQLwAQL/AvAEDm8KcAcPC/AFB38wAQsGEAQPDRADCQLwAAF/AAkFH80ODwawB28ACv8DBsAODxAIDwYABg8IMAFgAfAIDQ8HMAsPC/AJAw8MMA0P",
        "CgAJHwQACQ8KIAoPC/ABAg4PBCAIDw4CAXAHDwhAEaAFDgMgDA8DkAoPBSABDw7gCg8HAAEHMAsPBQAIAzAfAhADDw7wAAodbA0ffB0J4AIBkAcP",
        "CRABCh8FUAEC8AgGDwswBh8I8AgCH94f8AQODwMgBQ8KEAFABw8LUBHABg8OPB8wBg8NEAQPDRAKDwvwAAEPDjAODwf/AwawBw8HIA0PABEwDA8G",
        "kBHADg8AAR4BAAYPCPAVBgRAAQIREvAHCw8GIAUOBxAIDw4GDw4BIAENDwfwAQYPDSABDQcED44PXg8FoAsPCyAMDwNAESAKDwUgAQ8O4AoPB2AJ",
        "DwdgDg8EEAMPDvAKBA8N8BYHDwkwBx8G8A8GDwtAAw4PCfAHAh8BsAMf8AQNDwMgBQ8KEA4fLi9OHwfABg8JMB8wCw8GEAQPDRABDg8G4AEPDjAO",
        "DwELDw4CQAMPDgIwAQIBsAcPByAND2ADDw3wCQ4PAAcPBxAGDwjwFQgOCmAFDw7wBwQPDTABMAkvB0AEHwLwAQwPB0AD/wIFoAIODwQQDA8DQAm/",
        "DuAKDwdgCA8JYAwPBhADDw7wCgQPDfAWBw8JQAUfCPAOBg8LUAMODwrwBgIfAbADH/AEDQ8DIAUPChAO7wfABg8JMB8gAw8OARAEDw0gBQ8OAdAB",
        "HzAODxALDwwBQAgPC/ADBw8HIA0PEBEwCw8FcAHgDg8AAggBEAYPCBHQEfADCA8KYAQPDfAIDQ8FgAwPDWAKDwvwAQQPDgEwAQIBYAgPBzABAgGw",
        "Bw8LEAwPAyACAQkeHR8OPQ4P4AoPB2AHDQhgFwMQAw8O0AECAYAEDw2QAQIB8AAhUAcPCUABBh8I8AQIHl0ODw5NDgkDDg8J8AUCHwGwAx/wBA0P",
        "AyAFDwoQAUAGDwxQEcAGDwkwHyALDwkgBA8NMAsPB+AfMA4PIAoPClANDwXwAgcPByANDxAG/wAO4A4PUAYPCAb/AAegAgFQBw8KYAQPDWABAuAG",
        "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",
        "DQYQDg8CYAwPB/AAAw8MMAEPDmAMDwPwBAcPCGAMDwKQDA8F0ARADg8BQAYPCYAJDwfwAh9QDg8BgAQPC/ACAw8LEAUPDhADDwyABw8JwA1fDgoG",
        "AtAGDw3wAgMPDBADDw4BAAMPDVADDwkABw8M8AkDHwHwGQQfAvAFBD8OCQRQCA8IkAUPC7AC/w4CkAYOPwwHASAIDwcQBQ8JEAMPDCALDwTwAwUN",
        "Dw4CUAMODw4H8AcFHwwAAgYLLw0GDg8CYAoPCfAAAw8MMAEPDmALDwLwBAcPCGAMDwIgEUAMDwXABA8IMA4PAUAGDwmACQ8HwAUEIB9QDg8BgAQP",
        "C9AHIAMPCyAODwQAAw8MgAcPCdABAwYIDE8NBbACHwLwAQMPDCAKDwcAAw8NMAIBAAEAAh8E8AkDHwHwEgQCUA0PCPAFAQMGCg4vDggDIAgPCJAF",
        "DwuwAg8OrQ4PDs0PArADBws/CgUACA8HEAUPCRADDwwgCw8E8AQBDA8NAjACDg8NAvAJBB8KIAIHDj8CYAgPCvAAAw8MMAEPDmALDwLwBAcPDWsO",
        "DwIQAh8CMAwPBcAGHwUgDg8BQAYPCYAJDwewAg4NIB9QDs8LwAcPBhADDwsgCg8HAAMPDIAHDwnwBAMHCx8HwA4PBPABAw8MIAQPDAADDw0wDA0C",
        "EAwPCfAKAx8B8BILDwdABw8N8AoECQ4vDAYBCA8IkAUPC/AKBw8K8A4BDj8CCA8HEAUPCRADDwwgCw8E8AUBCw8NIAENDwwB8AsFHwYwAQcOHwkB",
        "UAcOCPAAAw8MMAEPDhAODwEQCw8CBh8NA+AHrwIQAR8BMAwPBdAIDw4BEA4PAUAGDwmACQ8HsAENDwcQH1AODwuKDA8LwAcPDgEAAw8LIAYPCgAD",
        "DwyABw8J8AcBBQTACw8GwAYgAw8MMA0OAgMPDSAJDwsQBA8NAfAKAx8B8BIODwdAAR8F8AsGDw0OHwUIDwiQBQ8L8AoHDwrwDwsPAwYMAggPBxAF",
        "DwkQAw8MIAsPBPAGAQ4PBhAKDwwB8A0IDw4BQAEOHw0DQAIBwAMgAw8MMAEPDhAODyALDwIGCw0PCeAHDwhgDA8CIB9ADA8F4AoPChAODwEAAQ0E",
        "AAYPDowODwfABA8OAQAfUA4PAYAEDwvQCw8IAAMPCyADDwwAA88J8BcJDwmwBA8HEAMPDDADAQAEDw4QCA8NASAS8AsDHwHwEQIfBFAKDwvwCBQA",
        "Ag8LAAULBQgPCJAFDwvwAAENDGsNDw57HPACFwEHDwYgCA8HEAUPCRADDwwgCw8E8AcEDw4BBA8OAvAPDQ8IUA4PDR8H8AMODwwJCA8MMAEPDhAN",
        "DyALDwIQBA8J4AcPCGAMDwIgH0AMDwXgAQ4PAwAODwEACA8MAAbPB9AIDwYAHyAIEA4PAYAEDwvQAg4PAQMPCzAfAAQsGx87HAnwFwgPCrAGDw4C",
        "AAMPDGACFQAEDw0C8BEDHwHwEQUfAVAFHwHwBwoPBgANDwEgCA8IkAUPC/AB/wUO8AILDxQPCSAIDwcQBQ8JEAMPDCALDwTwCAwPBwwPBfAQBQ8O",
        "AUAODwIIHwrwAQEOTw4KBQEAAQ8OEA0PIAsPAhAEDwngBw8IYAwPAiAfQAwPBfAABQ8LAA0PAQIfAgAGDwmACQ8H0AEODAAODxAGDwkADg+bDA8L",
        "4AgPBwIPCxAIAQ0PAlAe8AUcCQYDAcADCgEgBg8MwAoPCQADDwywAwLwCAECAWADHwFgAQIB8AcIDw1gAQ4PBvAHDA8EAAoPBCAIDwiQBQ8L8AEf",
        "AfAAAw8N8AIMDwMBDw0gCA8HEAUPCRADDwwgCw8EsAIRgAUvDJABEvAFDQ8GQA4PAgAFDg8MAfABAQMFCU8HAQ8OEA0PIAsPAhAEDwngB68CIB9A",
        "DA8F8AELDwMNDwELDwcQBg8JgAkPB+AIDwMODwABDg8EAA7PC+ABDg0CDwsABA8MCw8DUB7wBAFfDQoIBQJwCw8MIAUPDcABDg8CAw8MMAgN3A0B",
        "8AAD/wYG8AcMDwlwCg8L8AcODwIABg8IIAgPCJAFDwzwAR8B8AADDw3wAg0PAgANDwEQCA8HEAUPCRADDwwgCw8EsAv/DAnwBQgPCkAODwIQBA4P",
        "DQHwAwMPDAQIDAkBDw4QDQ8gCw8CEAQPCeAHDw1rDg8CIB9ADA8F8AEDDwkNDwYPDCAGDwmACQ8H4AEPBw4PAAoPCBAODwGABA8L8AAIDwUPCwAN",
        "DwUJDwQAHCsfSwwEwAEIHxsOTwFQBB8FIAQPDtAGDwgDDwwQCgEJ/wDwAQMP/gMfBvAHHwZwBR8B8AUBHxACDwwgCA8IkAUPDPABHwHwAAMPDfAC",
        "HwEACg8EEAn/AQSwC/8MCfAFAw8OQA4PAiAGDAXwBAMPDDABDw4QDQ8gCw8CEAQPCeAHDwhgDA8CIB9ADA8F8AIKDg0PHgIgBg8JgAkPB/AACgwN",
        "DwcPDCAODwGABA8L8AACDwkPCggPCgAIDwYADr8E4AUPDQEAAgUHCw4CUAwPCzADH+ANDgMPDAAHDwkRwA4P8AIB8AQh8AUEHwJwAR8G8AUDDw0g",
        "Dg8BEAnfDPAB/wUN8AEBDw4QCA8GEAgsGw4PDVscDQWwEaAIDwmwEfAGDg8DMA4PAvAKAw8MMAEPDhANDyALDwIQBA8J4AcPCGAMDwIgH0AMDwXw",
        "AgM/BTAGzwfwAAUPDh8NASAODwGABA8L8AELDQ8NDw0BAAcPBwABMB4wCQ8E8AAIDwuwBw8OAjACHwHQBg8GDwwCHgLgDg/gAg0HAfAFBQ4E8AQJ",
        "Dw2QCw8K8AUGDwogCw8EEAoPPi9ODw3wAR8L+gALDw3wAQMPDBAGDwlwBQ8M8BMFDwzwCgGACw8GMA4PAmARAvAAAw8MMAEPDhAODysODysMDwrg",
        "Bw8Naw4PAhABHwEwDA8G8AMMHwhABg8OjA4PB/ABDh8OAjAOzwzwAQYvDgMQBg8IUB4wCQ8E8AEMDwmQAg4PB0ABHwLgDgoPHA8G8AAOD9ABDB8O",
        "BvADBx8NAfADDQ8IkAYfAfAECQ8HIAcPCHAKDwfwCB8B8AADDw3wAQUPChADDwuACw8G8BIEDw3wCv8NDvAAAw8MMAEPDhAOrwrgCK8DEAIeAjAN",
        "DwbQESAGHwEQAQIBBg8JgAkPB/ABCh8DQAzb8AEBLwQgBQ8JUB4wCQ8EEeACDg8GgAwPC1ABHwLgCA4vChABDh2sH+ADCS8LAfAACR8MAvADAx8E",
        "kAIfBfAEDA8EIAUPC3AKDwfwCB8B8AADDw3wAQgPCBABDw6ABA8N8AkCIxIgAw8O8AoPnh/uDw7wAAMPDDABDw4QAgEgCw8CIBHgEYARkAsMBtAK",
        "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",
        "8AQKDwdABw8LkAgPCfAECg8G0A4PA+ACf4AEDwvwCwQPDuAFDw3wAQdvCeAFDwzgBm8IYAcfDAHwCB9ACg8LcA4PA/AEBx8HUAkPCEABDB8H8AQL",
        "DwaACB8OA/AIBA8LIAIMHwUCH2AIDwnwAwcPCEANDwKQAw8N0AUPDoAEDT8JAfAIBA8MMAYPBzALDwMwDA8D8AIEDwswBw8GMAwPATAMDwTwBAoP",
        "B0AHDwuQCA8JwAcLATAK/wID4AIfPB+ABA8L8AsEDw7gBQ8N8AEHDwggBw8J4AIPDuAGDwkgBw8HcAQODwwB8AcfQAMfAWAODwPwBQcfBUAJDwgw",
        "Aw0PDgXwBQsPBpAFDg8OBPAHBA8LQAkfBx9gBw8L8AMHDwhADQ8CkAMPDdABHwSABC8K8AoEDwwwBg8HMAsPAzAMDwPwAgQPCzAHDwYwDA8BMAwP",
        "BPAECg8HQAcPC5AIDwmwBB8NAyAKDwzZHwPgAg8MMA0PgAQPC/ALBA8O4AUPDfABBw8IIAcPCQACEWARAhAfAtAGDwkgBw8HgAMODwrwBx9QDg8F",
        "YA4PA/AGCQ8OAjAJDwggBQ4PDQPwAQEwCw8GoAINDw4D8AYEDwtQCT9gBg8M8AMHDwhADQ8CkAMPDeALDwdwAw4PDR8J8AkEDwwwBg8HMAsPAzAM",
        "DwPwAgUPCzAHDwYwDA8BMAwPBPAECg8HQAcPC5AIDwnABh8OBBAKDwbQDg8D4AIPDDANDwCNDw59DKABDQQwBA8O4AUPDfABBw8IIAcPCQG/DRAM",
        "DwXQBg8JIAcPB5AFHwbwBh9QCQ8JYA4PA/AHDA8IMAkPCCAHDwsB8AEDDDALDwawAg0PDQHwAAEKIAQPCyAEBRAIL2AFDwnQCgMgBw8IQA0PvQ8N",
        "4AgPCmACDg8KAAYfCfAIBQ8OPA0PDjwODw08HwPwAgUPDjwNDw08Dg9MDg8E4AowCg8HQAcPC5AIDwnQAw0PDgQACQ8G0A4PA+ACDwwwDQ8ADf8C",
        "DKALHwUgBA8O4AUPDfABBw8IIAcPCQG/DRALDwbQBg8JIAcPB6AIDw4C8AUfUAYPDGAODwPwBwMEQAkPCDAF8AMLDwcgCw8GwAIODwrwAAoPBRAE",
        "DwsQBg8NIAgfBVASAAQJApAFDw0BEAcPCEAN3w3gBQ8NUAENDwogBR8H8AcG/wYF8AIG/wYF0AcPByAKDwdABw8LkAgPCeABCw8OAwn/AgPgAg8M",
        "MA0PAAEACQ8FIAQPCzALDwQRoAUvBhAEDw7gBQ8N8AEHDwggBw8JAAIBgAECEAkPCNAGDwkgBw8HcAIVAQwPCuACCQEgH1AEDw5gDg8D8AICEYAJ",
        "DwiAAQIBsAUPDgIQCw8GoAIkHwbgBw8NAQAEDwsQAR8DEAIfDgJwCQ8MkAIODwgQBw8IQA0PApADDw3gAx8BQAsPDAEwBx8F8AYR8AQR8AIR8AQR",
        "0AcPDgEQCg8HQAcPC5AIDwnwAQoPDgsPDNkfA+ACDwwwDQ8gCQ8FIAQPCzALDwTQAw4fBQAEDw7gBQ8N0AILAAcPCCAHDwnwAAcPCtAGDwkgBw8H",
        "cAYfAAMfA9ALDwwCEB8gBAwRHwFQDg8D8AIL/wkHwAkPCxALDwagBh8ACg8OAeALDwcABA8LIAoPCBACLwxwDA8IoAUfAgAHDwhADQ8CkAMPDeAB",
        "HwIwBg8OAlAKDw4C8AIIDgwKCAYEAcABBQkMHgoB8CcKDwkQCg8HQAffCfACCi8G0A4PA+ACDwwwDQ8gCQ8FIAQPCzALDwTgAgwfAwQPDuAFDw3Q",
        "Cw8GBw8IIAcPCfAABg8LoAEJAAYPCSAHDwdwBQ8OEAsPCtAGDg8OAwAfEAMODwkADg8DUA4PA/AABAALD/4GHwfAAQ0PBQALDwYQCwRgBA8OAAEO",
        "DwfgAg8OAQQPCyAFDwwQAh8NDwhQAR8EsAgPCQAHDwgQDAQADQ8CkAMPDfAADg8DIAEODwZgAQ0PDPABAQ5vDQsHA2ACCQ5fCPACBAz7AAwF8AEB",
        "Dg8DAAoPBxABEAcfnh8J8AMMHwbQDg8D4AJ/IAkPBSAEDwswCw8E8AABDA8NBQ8O4AUPDdAGDw0HDwggBw8J8AAFDw2gCA8VDwkgBw8HAAFQBA8O",
        "EAQfAtACDA8OAx8AAw4PCwEADQ8EUA4PA+AFDwsD8AkBBsADDwwACg8GAAUPDAABQAQPDhAGDw4B4AgPBwMPCxACAR8BAAIfBB8DQAUPDsABDg8B",
        "Bw8IAAYPCwANDwKQAw8N8AANDwUgCQ8LgAQfBvABAQIDBAYICw0/DgoFAQABCS8LBwMBAx8B8AEF/wIF8AIGDwoACg8HEAoLAQcPC5AIDwnwAwEN",
        "/wID4AIPDjwfIAkPBSAEDwswCw8E8AECDg8NDw7gBQ8N4AsPDA8IIAcPCRABwAMPDqAKDw0FDwkgBw8HAQsFQAQPDSANDwjwAAoPDh8EDg8KIAsP",
        "BVAODwPgCi8H8AcDDA8GwAsPBAoPBQENDwUMCUADDw0gDg8H4AEODQMPCwAFDgMMDwQAAh8ACQ8MQAkPCdAGDwcGDwgBHgIADQ+9Dw3wAAwPBhAC",
        "HwOQCg8OAfAIAQQHCz8KDg8OCAJACw8F8AEEDwvQCg8F8AMNDwEKDwcAAx8DBw8LkAgPCfAEAx8NyxwE4AIPDDANDy0ODw4tDg8OPQ4PDg0OC+AE",
        "Lw7gBQ8O4AIvCCAHDwkAAf8BoAEODwkPCSAHDwcKDwxABA8NIAgPCgAIAdAKTwcwCg8GUA4PA/AABA0fCwLwBAcvDMADDwoJDwUKDwgHDw4BMAMP",
        "DSAIDwkADAPACA8GDwsBDQ8FCQ8GAAIfAAEODwYgAQ4PBOAdBg8HCw8GEA3fDfAACx8eL64vCPAMAQUJDi8IAVAIDgXwAQQPC9AKDwXwAwUPBwkP",
        "BwALDwgABw8LkAgPCfAFCA8N8A8CDwwwDf8GC/AABv8F8AAIHwggBw8JEA3/AAKgBg8ODwkgBw8HAx8DMAQPDSADBAADDw0B0AofDgRACQ8HUA4P",
        "A/ACBx8NAxARgBEQAQofDgcB0AsOCQ8KDwwAAQ4PBzADDw0gAwUABR8BsAIPCQ8MCg8IAAYPCQACHxAGDw4BEAUPDvAABg8IDw0PCiANDwKQAw8N",
        "8AAK/wQOAvAOBB8MHw4HQAMC8AIEDwvQCg8F8AQODAkPBwYPDBAHDwuQCA8JwAIBUAENDwbwAAECsAIPDDANDyAJDwUgBA8LMAsPBAAR8AEK/wTw",
        "AAF/CRALDwdgBg8NEAECAbALHwkgBw8HAAsPCTAEDw1QCQ8N8AALDwpQCQ8IUA4PAxABAgHQAw0PDgQACK8JAAEMHwgB8AADDw0fDQEQBw8MMAMP",
        "DVALDwvQCw0vCxAEDwsAAh8gDA8IEAsPCPAAAQ4MHwwBIA0PApADDw3wAAoPCHAJDwhQEfAOAQ4PCQACCR8NBfAHBf8CBfAECA8KDwkeAhAHDwuQ",
        "CA8JwA3/DA6wAg8MMA0PIAkPBSAEDwswCw8E8AQCHwbwAALwAQpvCRAJDwlgBB/wAQN/CAAFDw4wBA8NQAEODwfwAAIODwVACO8D4AEJHwUID44P",
        "CQINDw0D8AMMHw4DIAIfAiADDw1AAx8E0AUvDAEQAg8NAAIfIAQPDgECHwLwAQkfDgIwDQ8CkAMPDfAACQ8JcAkPCGADBvAACwgGBQMCYAkPDDAC",
        "Cx8KAvAAATAEG+oLBTAB4AIPDi8FIAcPC5AIDwnAPFsODw7LLA2wAg8MMA0PIAkPBSAEDwswCw8E8AUIDw3wEgQPC1EQBw8KYAIfAfABCw8OTQgQ",
        "Dg8EIAQPDUAGDw4B8AEEDw4BMAjvA+ABCy8HoAMNDwsB8AQHHwZADA8GIAMPDUAJDwzgAR8OATAJBQACHzANDwcAAwfwAgQfB0ANDwKQAw8N8AAJ",
        "DwlwCQ8IUAQfBNABbw0MCgkHBh8EUAUOCwLwAAsNBvAIBRzwAAsvBzAH3wnwBwUPDfANAg8MMA0PIAkPBSAEDwswCw8E8AUBDg8G8BIODwFgBQ8M",
        "cB8D8AEFDw5wCg8IIAQPDUALDwjwAwkPCjAIDwmgAQIB0AIMDwoGHwWAAg4PCvACAiACHwUQEQAIDwkgAw8NMAEODwSwAgEQCw8LIAEwAh8wBg8O",
        "AfAAAgEQAR8HEAEQDQ+9Dw3wAAkPCXAJDwhgCg8N0AEXCAkLDA6PDg0LCQgGFQLwAAUvDQYgEYABAjAGDS8E4AcfCkAHH54fCfAIDQ8E8AwCfyAJ",
        "DwUgBA8LMAsPBPAGBw8N8BIKDwRgAw8OcA0PBfACDQ8FYAUPCyAEDw0wAx8B8AMCHwMgBw8J8AkGAQIODwgQBR8EYAENHwPwAQGvBQAFDw0gAw8N",
        "MAcPDLACrzACHzABDg8G8AALnwIADt8O8AAJDwlwCQ8IYAENDwfwBgIDBQYODxwOjw4MCwiwAwkOHwwDAAi/AQAEDS8LBwLgAh8HQAcPC5AIDwnw",
        "AHsNDw27DOACDw48HwAMDQ4PTQ8OPQ4PHQzwBAEODwbwEQYPCWABHwFgCw8H8AIHDwpgAh8gBA8NMAoPCfAFCA8KIAcPCfAIBg8NAwUEMAoPDgJQ",
        "Cw8ODw4C8AABDj0ODw4dDgUAAR8BEAMPDSABDg8EsAIOPR8tDjACH0AJDwvwAAoOLQ4PDh0OAgABEAMQBA8MEAECAAEC8AAJDwlwCQ8IcAUPDgHw",
        "CAEfASACAwUGCAkLDA4fCuAFDR8JCCxbHA0DCh8OCALQDQ4tHw4dHgMHDwuQCA8J8AAN/wfgAg8MMA0PAA3/AgzwBQoPDPARAg8NcB8CYAkPCfAC",
        "Ag8OAWAODwMQBA8NIAIPDgHAAgFQAQ4PAxAHDwnwCAMNDw4EMAkPDg8MQAYPDQEJDw0B8AULDwZQDg8DEAMPDSAHDwrwAgQPC3ADHwEwAx8C8AQH",
        "DwhgBQ8KAAQPDAAEDgzwAwkPCXAJDwiADQ8H0AwKBwUEAwEgBA8NwAEDBPABBg4PDgSQBg4PDggB8AANrwMHDwuQCA8J8AABcA0PA6AC4AIPDDAN",
        "DwARUAQPC2AR8AUFHwLwEQ4PcB8EYAcPC/ADDA8EYAsPBRAEDw0gCg8H0A6fCxAHDwnwCQEKHwQAAwwPDAIMDwcgAQ4PAxAKDwzwBQsPBlAMDwUQ",
        "Aw8NEAEeAvACBA8LcAQcAkALDwjwBAcPCGALDwgABA8MEA0PB/ACCv8IDgHAfw4dDw0HBgUEAgHwDAEKHwhgAgwfCQHwAgEwCg8HIAEABw8LkAgP",
        "CfAJCA8H8AsCDwwwDQ+ABA8L8A8ODwfwEQwPAmAbBWAFDw3wAwgPCGAJDwcQBA8NEAMPDeAuXR4FEAgPCvALCQ8OAwcPBxACDw4CEAgPCTAMDwrw",
        "BAsPBlAKDwgQAw8NEAgPB/ADBA8LwAcCEAYPDfAEBw8IUAMfAQAEDwwQBA8OAvABC/8IDAHAFxgKCwwNDq8NDAsKCAcE8AYGHwwBMAUODw0D8AkK",
        "DwdABw8LkAgPCdAGDIsMDw27DAfAAg8MMA0PgAQPC/AFEgFgCg8M0AES8AAKDwXwAQMf8AMFDwtgBw0GEAQPDRAHDwTwBQUDUAkfDgwJBgMB8AYJ",
        "Dw4RMAgPCgABDg8CMAIODwbwAwsPBlAVARADDw0QAQjwBAQPC6ABCg8MEAIfA/ADBw8IUAoPCBAEDwwgCg8K8AERgAkPCJAR8AcBCw8JBQcICQoL",
        "DQ5PB/AHBA4PDQIQBx8KAfAKCg8HQAcPC5AIDwnQB/8KCMACDwwwDQ8QCw8ODQwKGQ8LAfAEB/8MCbACARAJDwcgAgABoAEfAtABIAMPDrAEDw0g",
        "AvAFAQ4PBEAHDA5fCwUB8AQLDwtAAQ4PBAcPCVAFHwPQCwkGAwsPBqADDw3wBAINCggHDwuQAw0fCgEQDQ8I4BwJBQgPCEAEDw4BEAQPDCACHwTw",
        "CwkPCPAUDA8FYAMCAQMFCATwCAIMDw0CBx8G8AwKDwdAB98K0BFQCg8IQAENDwZQEcACHz0fAAIMDQ5/DgsIBQLgB/8MCaACrwEJD64fBNBOHz4P",
        "BFAEDw3wCQgPDIABAwYKDi8OCQTwAgEOjwgNrwrAB18JAZAEDw7wBApPDgYBUAEIHw4GMAoPDNAFXwsDIAENDwUgBA8MMAkPDPALCQ8I8BQODwMw",
        "AQULDwzwDgEMDw4fBfANCg8HQAjfCvAFBQ8OAVACDg8F8AQDf1ABAgMFCAoNTw0JwAIDEfAGEQMCoAIPHk0eDwEJ3wfQDq8EUAQPDvAIAx8D0AMH",
        "DS8MAfABBR8MSwoGDw2LDAHQAwUICz8KA3AEDw7wBQIFCAsOLwoDIAcOHwsCQAQFAeABBAcKDi8MBgEFDwowBA8MMAIfA/AKCg8J8BMBHwMgCy8M",
        "BvAPAQ0fBvAOCw8I8AQB8AQCDg8FcAYPDgLwGQEDBwsfBvAzI4IjAtACAYACAVAFH/AHAQ0PCPACBAwPBvADCw8JUAoPBvANAQQKLwVgBR/wCgUK",
        "HwkgCA8MBPAOBAkOHwgAAgEwBQ8MQAYC8AsJDAjwEwILDAMgBgsHA/ASAh4E8A4LDgjwGQgPCZALDgbwHQIG8GUEGgHwBgELDPAFBPAEBQ8OAVAC",
        "AfAQAQkKcAQYAfALAglABPATBwtwBg4N8GYDAfA8AaAB8LIB8BsD8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w/QPwbAQFAvD/8IAFBgHwGQUPDgkD8BgHDh8ODQnwDQIG8BsMDwaQBh0ODQnAAQfwBANAAgWwAQLwGQENCwXAAx4E8AcDCgnw",
        "AgUKCOAB8AwB4AMEA/ACAwQD8AIFHwHwAR8H8BUR8AIB8AwB8AMCDh8KA3AGDS8ODAgB8AUBDT8MBfAWC18G8AsEDQ8JYAIUIAELDh8NB/AGCw8F",
        "kApPBqABDA8EgAMKBQFQDg0DIAsOA5ADDQuwFwMQAQ0eHw4MBuAKLw0EoAEfA/AHBA8O8AIHDwrgL/4ILwHQCg8M8AILDwrwAgQfAfABHwbgAR4C",
        "UBFgCA4/DATgDA/+Cg8N8AMECg4vCwNQDm8K8AcDBw0vDATwFAUDARALDwdwAfACAgofCwFABQ8OIAYfDQ4fBPAFCw8FkBMRCQ8JoAENDwyACC8L",
        "BwMQBB8CEAQfCJAIHwWgDg8FEAR/AtABBgsvCJABHwPwBwP/Bgng/w4B0AgPDPICDA8I8AID/wYF8AAfAkADH2AMbwPQDP8MDfAGBAsvCDABHwMQ",
        "AQcfAfAJBAovCwPwFwgPB2AEDgLwAwcfCUADDw0gBw8JEAcPCPAFCw8F0AYPCrAEHwVwCV8OCgsPDCAMDw4BoA0PDKANDwQQAgQDEQACDg8F8AED",
        "Cx8KgAEfAvAHAh9rDB97DQ8J4AIBYAUPDVAMDwZgAQLgCP8GCPACAv8GBPAAHwJAAw8OUAEHBAIBAAILDwrQAgGgAw8NsAECsAUBkAIKHwsgAQ8O",
        "QA4PA5ADDQcBwAIJLwfwBAVwCAJgCA8HUAQODwygA3AHHwQwAw8NIAcPCBADDwuQEYALDwUQBgNgBwgBBg8KwAsPC3ABHwcGCg4/BhAEHwewBB8D",
        "kA0PBIAMDwXwAwcfB4AfAvAHAg8OcB9wBw8J8AgMDwZQBA8OAfAHCP8GCPACAh8B8AEfBPAADg9uDw3AAx8B8AoDDw3wCh4JA5AFDg8KEAEPDkAL",
        "DwWQCC8KBMADDB8LAfABAg8NBkAEDw4FUAgPB0AELwaQAQ4MBGAKDw0wAw8NIAcPCBACDwyQBQ4IAmALDwUAAx8OCwgFAQABHgEGDwrABB8BcA0P",
        "BCADCh8BEAoPDdANDwmQDQ8EgAwPBfAECB8BcB8C8AcCDw5wH3AHDwnwBwUPDgFgCw8I8AcIDwzwAgsPCPACAh8B8AEfBPAADo8N0A4PBPAKAw8N",
        "8AkEPwwFgAMODwgAAQ8OQAkPB5AECQ0vDAbABh8OBPAABy8NBiAHLwoBMAgPBzACDg8OA6AELwwFQAEODwMgAw8NIAcPCBABDw2QCS8MBgEwCw8F",
        "AARvDQsPBwAGDwrQDQ8HcA0PBDAKDwoQAR8G0AgPDZANDwSADA8F8AUNDwdwHwLwBwIPDnAfcAcPCfAHDQ8HcAUPDgHwBgcPDPACCw8I8AICHwHw",
        "AR8E8AAODwJAAw8N0AoPB/AAAgFwAw8NgAEC4AMHDC8NBXAEHwMBDw5ACQsEwAMKLw0GIAJwAw0fBuABBQsvDQUQAgofDgUgCA8HMAwPDgPABAkO",
        "Hw0FMAkPCCADDw0gBw8IIAYBkAQIDC8OCAIQCw8FEAYPCAIFCAwfDgEABg8K0AgPC3ANDwQgAR8EEAYfAdADHwKADQ8EgAwPBfAFCA8McB8C8AcC",
        "Dw5wH3AHDwnwBwIHAYAJA/AHBw8M8AILDwjwAgIfAfABHwTwAA4PAkADDw3QCA8J8AAJ/wYL8AIDDC8MBGAKDwoBDw7wBgUPDQsfDAAGDwoEYAEL",
        "HwbwAQIJLwsCEAQNHwkQCA8HIAcfA/AAAQgvCwIQAw8NIAMPDSAHDwjwAgIIPwoCCw8FIA0OASAJDwYQBg8K0AQfcA0PBCAHDw0gCw8K8AAODwaA",
        "DQ8EgAwPBfAFBA8OcB8CUAID4AL/BgnwBAv9AgrwBAcPDPACCw8I8AICHwHwAR8E8AAODwJAAw8N0AYPC/AACQ6NH40OC/ADCg8LDh8KAAQFAxAC",
        "HwQPDhABFQHwAAUPCwADCgwBDC8LA2AKHwXwAk8HEAEIHwwBCA8HEAMfBvACAh8OHwgQHwIQAw8NIAcPCPADAR8KHwULDwUgBw8GEAMPDCAGDwrg",
        "Dg8EYA0PBCANDwcgDg8E8AAMDwiADQ8EgAwPBbABDwwJBgIgAh9wHwIQAgcKDg8O4AIfeh96DA8J8AQL/wIK8AQHDwzwAgsPCPACAh8B8AEfBPAA",
        "Dg8CQAMPDdAEDw3wCgMPDfAOCg8GAAYODAAMDwkgDA8IHxACHwTwAAUPCyABEAQKLwoCUAofBfABHwQLHwUgBA4PBQgPBxALDwrwAwIPDgEIDwwQ",
        "DA8EEAMPDSAHDwjwAwEPDgACCAQLDwUgAg8MEAYNAiAGDwrgDA8HYA0PBBAFDw4BEAMPDvABCQ8KgA0PBIAMDwWwCE8NCAMBHwFQAR8FCAxPDgXQ",
        "Ag8OcB9wBw8J8AQLDwbQBw8K8AQHDwzwAgsPCPACAh8B8AEfBPAADg8CQAMPDXABDQUgAw8O8AoDDw3wDgoPBhABBgAKDwggCA8MHyAfA/AABQ8L",
        "cAIKHw4GUAsfBPAAHwEABA0EMAEJAAgPBwAEDw4B8AMCDw4QAggQCg8FEAMPDSAHDwjwAwEPDjALDwUwDA8CYAYPCuAJDwpgDQ8EEAIIByAHDwvw",
        "AQgPC4ANDwSADA8FsAEDBggMDi8NHwJQAV8LBwQC8AACDw5wH3AHDwnwBAsPBtAHDwrwBAcPDPACCw8I8AICHwHwAR8E8AAODwJAAw8NcAgPDgEQ",
        "AR/wCgMPDfAOCg8GQAoPByAFDw0UIB8C8AAFDwuQAwwfCwEwAQ4PB/AAHwEgAWAIDwcACw8H8AQCDw5QCg8GEAMPDSAHDwjwAwEPDjALDww7DQ8M",
        "awwPCuAGDwxgDQ8EcAsPB/ABBv8JBfACBAkOLwkBMAQNHw4JBPAFAg8OcB9wBw8J8AQLDwbQBw8K8AQHDwzwAgsPCPACAv8GBPAADg8CQAMPDWAB",
        "Dg8HMB8BwAIPHn0OH40eDwPwAQoPBkAJDwcgAw8OQA4PAvAABQ8LsAgfDAIwBQTwAR8BoAgPBwMPDfAFAg8OUAkPBxADDw0gBw8J8AMBDw4wDP8C",
        "C+AEDw5gDQ8EcA4PBPABBf8JBfAFAwsfDgYAAQkfDAXwCAIfex97DQ8J8AQLDwbQBw8K8AQHDwzwAgsPCPACAv8GBPAADg8CQAMPDWAJDw1ADg8C",
        "wAL/CgPwAQoPBkAJDwcgAh9ADg8C8AAFDwtABgFQBA4PDgPwBh8BYAYBEAgPBwgPBgMF8AMCDw5QCQ8HEAMPDSAHDwnwAwEPDjABYA4PAWAR4AIf",
        "AVANDwRgAh/wAgQfgA0PBIAMDwXwBwMLHwoNDw0F8AoD/wYK8AQLDwbQBw8K8AQH/wYI8AICHwHwAR8E8AAODwJAAw8NUAIfBUAODwPQAgHwBgEC",
        "AfABCg8GQAkPByABHwEwDg8C8AAFDwswCA8OCAFAAg0PDgPwBR8BUAIPDgEACA8GHQIeAvACAg8OUAkPCBAFDw4gCA8K8AMBDw6wCw8E8AgBHwJQ",
        "DQ8EYAQPDPACAx8BcA0PBIAMDwXwCQcvCQHwCxGAAZAR8AQL/wIK8AQH/wYI8AICHwHwAR8E8AAOjw1QCw8LUA0PBPAqCg8GQAkPBzAfAjAODwLw",
        "AAUPCzAGDR8OBkABDQ8OA/AEHwFQCA8LEAgPCA8HAAsPC/ACAg8OUAQGBBABFCAFBwXwAwEPDkARQAcPCFAB8AIODwRQDQ8EYAYPCvACAh8BcA0P",
        "BIAMDwXwAAIRYAQODwVwAQLwAQOQAQ0J8AoMCwMQC/0CChACCQzgBw8M8QIMDwjwAgIfAfABHwTwAA4PbQ8NQAcPDgJQDQ8E8AAR8AMB8AABAhAK",
        "DwYAERAJDwcwHwIwDg8CwA4dDg8OHQ4CEAYNHwsBMAIOCwHwAAIgHwEAERABDg8EEAgPCw8CAAEODwfQEQACDw4QAfACBQwCsAEQAQ8OEBEACP8A",
        "AvABDQ8FUA0PBGAJDwjwAgIfAXANDwSADA8F8AAO/wcC4AIPDQgEYAgfDAIgCw0ODw4KAcAFLwsD8AUIDh8G0AcPDPACCw8I8AICHwHwAR8E8AAO",
        "DwJAAw8NAAEQAx8FYAwPBeAB/wYC4AiPAgAJDwcwHwIwDg8CwI8CMAYODw4EMAPwAo8JEAoPCyAIDw0LIAUPDgHACH8DAAoODQwLCgkIBwYFBAIB",
        "AAIODwiwDX8FAAgPDLoODwHwAQ0PBVANDwRgCw8G8AIBHwFwDQ8EgAwPBfAADg8Mew8Oix8B4AU/DgkEIBMGDg8NAQACHx0fC9ADCQ4fCAHwAQQN",
        "HwoE4AcPDPACCw8I8AICHwHwAR8E8AAODwJAAw8NBA4CAAoPCXALDwXwAB8M+wAMHwHgCA4dDg8OHQ4CAAkPBzAfAzAODwLAAhAFDwsQEUACDR8G",
        "gAawDi0fHQ4IAAUPDgIgCB8GMAsPCsAIDh0fHQ4DAAzfDg8LwAwtHx0OBQAHDwcABAFQBAEADQ8B8AEMDwZQDQ8EYA0PBPACAR8CcA0PBIAMDwXw",
        "AA0PA2ACDw1wAR8B8AANDwoMLw4JBAsPBQMNDwwAAQMgBB8B4AEJHwwCAAkNfB0DAAcfDAPwAQcPDPACCw8I8AICHwHwAR8E8AAODwJAAw8NDA8M",
        "EAYBcAsPBvAAHwLwAAEfAfADCg8GQAkPBzAfAzAODwLwAAUPCyAKDAMwAQsfB1AEDQ8D4B8BMA0PBTAIHwEwAw8OAeACDw5AAQcPDhMEBQYHCAoL",
        "DR8MAfAAAQ8OQAcPBwQfCQIgCA8MAA0PAfABCw8GUA0PBGAfAvACAf8JBfAADQ8DYAIPDXABH/ABCw8EAAIHDD8OAQADHwdQDA8E8AEDDQ8OBAmv",
        "BAofB/ADBw8M8AILDwjwAgMfAfABHwTwAA4PAkADDw0CDg8IoAsPBvAAHwLwAAEfAfADCg8GQAkPBzAfAzAODwLwAAUPCxAELwdACB8IIAEJLwjg",
        "HwEwAQVACA8MUAYB8AACDw5gCQ8KcAsPDQHwAQEPDkAHDwcBBgwPDgcDDA8NAwANDwHwAQsPBlANDwRQAR8B8AIBH44fnh8F8AANDwNgAg8NcAEf",
        "8AELDwQwAggfByAHDw4CQAoPB/ACAQsfBQGAAgsfDgLwAwcPDPACCw8I8AIE/wYF8AAODwJAAw8NAAQfApALDwbwAB8C8AABHwHwAwoPBkAJDwcw",
        "HwMwDg8C8AAFDwsgAwwfCkAJDgQQAg0fCwPwAB8BoAgPCfAIAg8OYAENDwZQCg8NAvACAQ8OQAcPByAFDS8JARANDwHwAQsPB1ANDwRQAg8O8AQf",
        "A3ANDwSADA8F8AANDwNgAg8NcAEf8AELDwRABg8OATAMDwdACA8J8AMGHw4DgAoPDQkPDgLwAggPDPACCw8I8AIEH14fnh8G8AAODwJAAw8NEAoP",
        "CpALDwfwAP8GAfADCg8GQAkPBzAfBDAODwLwAAUPC0AIHwwBMAIQAw4PDgXwAh8BEAEPDl0ODw5dHg8E0AIPDnADDw4BIAELDwwB8AMBDw5ACA8H",
        "IAUNHw4DIA0PAfABCg8HUA0PBFADDw3wBB8DcA0PBIAMDwXwAA3/B/ABCw8EMAIODwVABw8LQAYPCvACBh8MDw4CYAcPDgIACg8NAvABCA8M8AIL",
        "DwjwAwFgCw8J8AwODwJAAw8NEAEODwOACw8H8AAf/AIfAfADCg8GQAkPByABHwUwDg8C8AAFDwtQBR8MAUAEDg8LAvADHwEQAf8EBNACDw6ACQ8K",
        "MAgMAfAEAQ8OQAkPCAAEDA8OBwYPDgMQDg8C8AEKDwdQDQ8EUAMPDfAEHwNwDQ8EgAwPBfAADQ8Mawwfewwf8AELDwQwCw8JUAIfQAUPC/ABBx8I",
        "AAsPDFAEHwQgCw8MAfAACA8M8QIMDwjwCwQPDgHwCx9dDg8NIAjPCPAAHwLwAAEfAfADCg8GQAkPByABFQIwDg8C8AAFDwtgBA4PCzAEDg8K8AUf",
        "ASADAVAIDwdgAQIB0AIPDoABDg8D8AoBDw5ACQ4IAAoOCAEQBA8OAgAdA/ABCw8HAUANDwRQBA8M8AQfA3ANDwSADA8F8AANDwNgAg8NcAEf8AEL",
        "DwQgAQsMAWAODwIwAw8N8AAJHwcQAQ0PCDACDg8MMAEODwnwAAj/BgjwDA0PBvALnw4gAc8J8AAfAvAAAR8B8AMKDwZACQ8HoA4PAvAABQ8LcAQf",
        "CRACDg8J8AYfAaAIDwdAAgPwAQIPDjAGDj0fDo0ODOABDw6AEUAX8AYLPw4NDAoODwcCQAQPDPAEHwNwDQ8EgAwPBfAADQ8DYAIPDXABH/ABCw8E",
        "QAFwDQ8DMAIPDuAJHwUwAx8DIAovCjAFCQHwAAn/BgrwDAgPC/ALARADDw4wATAKDwmAEfAAHwLwAAEfAeACIAoPBhARAAkPB6AODwKwCA4dDh8d",
        "HkAGHwUBDQ8K8AIBAiAfARARYAgPBzACHQHAAhACDw4QEQb/AgygAQIBAAEPDgABAgEMDewNDgjwAAsNHo8OCwgFAgUPDPAEHwNwDQ8EgAwPBfAA",
        "DQ8DYAIPDXABH/ABDA8IA4ACIAsPBTACH+ABCwNQCA8LEAMPDgMNDwjwBhFQBQ8OAZAR4AIBoAMfAqABAvABDQ8FcAQPDvAL/wYB0AGfCgAK7wOw",
        "CI8OUAkPDgsPDPADBp8HYAgPCCADDQ8OA8CPCRFQCA8KYAECoAePBw3/AgjwBQEDBAYICgxfDg8M8AMB/wkG8AANDwNgAg8NcAEfAfAADT8MCAMw",
        "At/wARFAAQ0PBAALDwcAAw4PBvAODQ8J8AsO/wwO8AEJDwqADg8E8AkBDh1MDg8OfB0OAtABDw5dHgoAC+8DsBFgAQJQAQ0fDQHwAwYPDl0eB2AJ",
        "DwgQBx8LAdAPDk0eCWACHwLwBAcPDk0ODwcCAVAEDw1gEfANAwYJDD8OCQPwAAL/CQbwAA7/BwHwAAIFBwoOLw4JBAACDr0OAvAACY8IBA8NIAYP",
        "DQHwDQYfAfAKDv8MDvABBQ8OAXAJDwnwEgYPDgHwFgIhgBECAfAOBh8G8BcKDwkACA8OB/ARCQ8H8AUBgAFwCw8G8BoBBQoODw0C8AECEfADMfAA",
        "HfwFDQLwBQMHDC8J8BAIDVwNCwAIDwUwBwHwDgEfCPAKAwHwCgED8AECHwVwBg8O8BIBDg8H8EYcBPAXCAoHEAcC8BMG8BkKDgHwHQEHAvBdAggL",
        "8B0F8BYLDAjwOgcEAXACCAXwEwkLCPBGAfBuAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8GIB8AMB8BgB8CgIA/AIAwnQBeAREgHwBQYD8AcBBQjABgLwCggJAqACAdABEgHwBgMBcAQIAeAIBcAFAmAWAkAFBGADB8AFwAILDA0M",
        "CfAHBDAECAUB8AADBwbQB/AAAh8I8AQKA0ALDgigBB8C8AECCAsdCwMAAg0BwAIwDAOwBAoNHgsCEAQFAgHQCAwE8AUEDAvABAsKwAYfCwLwBAIL",
        "HwawCA8EwANfCvACAy8KBQHwAAIHDC8FoAUPDIAEDgwJBwYEAwFgAQ4PBpABDAnAAj8OBvADAg0LYAINHwkCsAkPDgKgCA8NAlALDwZADQ8FUAsP",
        "CqAGDwZwBgEQBk8FUAMJwAgPCgEQDC8MCAOAAwcLLw4BsAoPCOABHwbwAwoPCUAKDwigAx8B8AEGTw4BDA8IwAoNBAAEDw0BoApPDhALLw4MCggG",
        "BAJgDQ8HoAMLDQ4PDQYgAw8OwAUPDMALPwjwAgcOLwwBkAEODw4CsAZvBfABBww/DgcBsAMKTw0HoAYfB3AIjw0LCQcFAwYPDqAFHwRgBwYgBV9g",
        "CQKQBx8IUAEGDB8OB4ABCx8HsAMODwwBQAwPBDACHwFABR8EoAofAlAEDw4IAQMEAgEJDwdABx8FsAkfDBEFCAoOLw0HASABBgw/DgsJA6ABDB8E",
        "4B8G8AMHDw5ACQ8HoAIf8AIGCAQBAg0PFg8OAUAKDAgEIA4PAwAMDwywCQcDAQMODwUADp8ODAkGAwADHwGgBl8DEAMfzQ4PC9ADCi8LAdABCy8L",
        "BMADDg8LsAIDEQABDg8H8AQECQ4fDQSAAQkvDQkEAdAIDw4BYAMLHwsJCw0OjwewCg8NUAYfBRASAQACHwFABg8OAZAKHwNwAwsfCwFQAgwPDgTQ",
        "Aw4PCUANDwIwBg8LQAEODwmwAQ0PC1AFDB8OCAEQBw8HIAIMHwjQBQ4PDAEwAgcNHw4IBAovDgkFAvAAAQ4PDeAfBfADAh8DMAkPB6ACH/AHBw8K",
        "AA4PBzABPw4JBg8OAAIfBPABCQ8JIAECBAUHCQt/Dg8LsAUGAgABCw8JEAL/AQvwAAMMHw4DsAINHw4F8AAFHwVQAgGADQ8H8AcGDh8IYAMOHwwF",
        "8AMNDwcwBAUgCA8OAiABAwQGCAoODw4BsAEODwZQCh8DUA4PATABDg8IsAwPC5AGDg8NAjAFDg8MAvAABB8EIAEfQAsPB0AKDw0BwAQfBCAFChAC",
        "CA4PDgcABw8HAAEIHwsD8AADDg8LYAMJPw4JBPAFBR8F0B8F8AQLDwcwCQ8HoAIf8AcEDw0ABw8MQAoPDQw/CQAIDwzwAgUPDIADDw0CBAcJDC8F",
        "8AEFDwwQAg8OQAYPCUAFDwvwAgcfDgOQAQ0fCgHwAgoPDVAcAXANDwfwCAEJHwpABR8OBfAFBQ8OASAMDwUgCQ8NAXANDwfQBg8NMAYBAAoPDQFA",
        "Dg8BMAkPDcADHwQwEjACDA8NARAJHwkB8AIIDwwgAw8MMAIfATAHDw4D4AkPCiANDwUgAQcODwQHDwgGDg8NBfADAw4PCVACCz8MAvAHCw8N0B8F",
        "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",
        "Cw8MEAMfAfADCg8KAA0PAhAMDwMgBQ8LQAoPB/AACQ8NAQAfAQAI/wAK0AINDwwBDA8DAAIPDkAGDwlABQ8L4AYJcA0PBgMPDgHwCAIgCw8G0A0P",
        "B/AHGQMwCg8JYAMNA+ABByANDwJAC28OHwfwAQEGAxANDwIwDv8BCcABEAIPDkADDw0wCg8EIAEPDvAEDg8BUAgPCwEMDw0BEAwPBAAMDbABAAMP",
        "CxAICjkLDww5Cw8NOQoLBPADAg8N8BMJDwrAEfAFB28HEBEgCg8JAAIYASAB8AAMDwUODwIQCw8FIAUPC0AMDwXwAQkPCwEfEAgPCDADDw1ABg8K",
        "4AEMDwoNDwMAAg8OQAYPCUAFDwvQBh8FYAkPCgcPCSAEB/ACAQsNIAkPB9ANDwfwDgkPCvAJCg8EEAwPA0AIHwwKCw0OPwLwAAYPBxALDwMwAQwP",
        "CEAODwFAAQKgBAwJIB8BMAMPDTAKDwUgAQ8O8AQODwFgDQ8NDwwBIA4PAQAKBJAEDQYAAg8McAUPCDAEDwnwBQcOHRwfvB0OB/ADBw8L8BQGDwkw",
        "ERAO/wDwAAIeHyAKDwUgBQ8LQA4PA/ACCw8JDw4QCA8IMAMPDUAGDwrwAAENLwIAAg8OQAYPCUAFDwvgDA8NYAUPDQsPBRAEHwXwAg4PAhAIDwnQ",
        "DQ8H8A4HCwjwCQUPCBAKDwRQBQ8OASABAgoPC/AAAw8LEAoPBEAEDw1ADg8B8AIFDw0gDQ8DMAMPDTAKDwUgAQ8O0AQHBQIQDg8BYAcfDAEgAQ8O",
        "0AUPCAABDw1wBQ8IMAQPCfACAgQDB/8GBwIDAfAABg8M8BQGDwlwDQ8MKw0PDksMDw7wAQcfDiAKDwYgBQ8LQB8C8AIBDh8MEAgPCDADDw1ABg8K",
        "8AEDDh8QAg8OQAYPCUAFDwvgAh8GUAEfDg8CIAsPDgLwAQsPBhAHDw0CwA0PB/ADAfAXDwwQCg8FYAgPCkACDg8G8AAeEAoPBVANDwMwDg8B8AMO",
        "DwIQDA8EMAMPDTAKDwUgAQ8O0Ag/DR8FAUAEDh8BMAMPDNACDwsQHyAECyoLDww6Cw8NSsAHDwsBAjAJDwiwAQIBCg8H8AAGDw3wFAYPCnANDwEg",
        "Ag8NQAEPDvACDQ8MIAkPByAFDwswAR/wBAUfChAIDwgwAw8NQAYPCvACBQ8OEAIPDkAGDwlABQ8L8AAJDw1gDB8NMAENDwvwAQcPCRAGHw0DsA0P",
        "B/ADDB/+BuAMDwEACQ8LAWANDwRABw8OAeALDwIACQ8GUAcPCDAODwHwAwsPBhALDwUwAw8NMAsPBSABDw7QBQkKDA5PDQkBAAYfDg8DMAQPC+AN",
        "DhAODwEQBf8CDcAGDwtQBw8L4AoPBvAABQ8N8BQGDwpwDQ8BMA0PAjABDw7wAgYPCyAJDwcgBQ8LMAIPDvAFCw8IEAgPCDADDw1ABg8K8AIFDwwQ",
        "Ax9NDg8OTQ4PC/AAAh8FUAofCUAEHwbwAAMPCxAFLw4DoA0PB/ADDP8HDuAJDwIACB8MAVAGDw1QDg8K4AgPBAAIDw4CEAEQAg8NMA4PAfADBw8J",
        "EAoPCzADDw0wCw8FIAEPDvADAQ4PCQsODwMKHwYIDwYwBQ8K4AoPAQAODwoQESAFDwgwBA8JIBHABQ8LUAYPDeAKDwbwAAUPDfAUBg8KcA0PATAK",
        "DwQwAQ8OwAEwCQ8IIAgPByAFDwswAw8N8AULDwUQCA8IMAMPDUAGDwrwAgcPCRAD/wEM8AELDwtQCB8HUAkPDgHgAQ8NEAQPDAkPDgOQDQ8H8AMC",
        "AfAEBQ8N4AcPBAAIDwwPDAFQDQ8GQAcMA+AHDwUACB8MAQALLh8+HwLwAwUPCxAJHwsgAw8NMAkLBSABDw7wBA4PARADAQkNAwAFDwkwBg8J4AkP",
        "AwANHwcgARAFDwgwBA8JIAHQBQ8LUAQJCOAKDwbwAAUPDvEEAgMCwAYfTh8EDQ8BMAkPBTABDw6wAQ4IIAwPBSAIDwggBQ8LMAQPDOAJAyABHwIQ",
        "CA8IMAMPDUAGDwrABwIgCg8GIAHgEfABBR8BQAcfBVABDg8I8AAODxAEDw0ACg8OAoANDwfwGQUPDeAGDwUABw8HCA8LUAYPDfAHBQ8GAAgPDA8J",
        "AAuvA/ADAg8NEAkvCxADDw2QAQ8O8AQODwFAARADDwswBg8J4AgPBAANDwwPBQAC/wAL0AUPC/AICg8G8AAE/wgGwAaPBA3vDrAJHwsRHwIgCA8I",
        "IAUPCzAEDwvQBx8IEAQPDiAIDwgwAw8NQAYPCrAFDw4FEA4PAlAECQdABgoH8AYODwZABR8EYAgfAuANDwEABA8NEAwPDAFwDQ8H8BkFDw3gBg8G",
        "AAcPCAAKDwdAAQ4PBfAGBQ8HAAgPBwsPBBEQAw8NIAECAfADAQ8OEAgPCQwPCQADDw2QAQ8O8AQODwFwAQ8NMAYPCOAHDwUADQ8DHhIPDrgJDwrQ",
        "Bv8MBvAABP8IBsAGDwogHxEADQ9LDQ8NSw8OwAcfDAYPDTAIDwggBQ8LMAUPCtADCx8MAggPCiAIDwgwAw8NQAYPCrAEDR8IBA8NYAYPC0AHDwnw",
        "BgsPCkAFHwNgAQ4PCeANDwIABA8NEAMfBHANDwfwBBHwAwUPDeAFDwYABw8IAAIPBxEwCQ8LgBGgBA8HAAgPBwIPDUANDwLwCR8QCA8IAQ0PBgPf",
        "DvAEDg8BgA8OMAYPB+AGDwYADQ8CBQ8KAQ8NsAMPCtAGDUwfTA0PDiwODw1MDQbwAAQPDoACHwNgAQIBwAYPCiAfARANDwEwBw8HMAEPDtADDi8I",
        "MAgPCCAFDwswBg8K8AAFDQ8ODQ8FIAj/AArQCB8ODwhgBQ8KQAcPCfAGBw8LQAQfA3AJDw3gBgQQAw8NIAYEgA0PB/AEB/8GDeACBQEABg8IEAMA",
        "DC8eL24vCqAEDwgABw8IAAsNATAJDwbwCQ4NAQAIDwkABA8OBQ08Hw1cDdABAgEgDg8BMAIBIA0PMAcPB+AGDAQADQ8CAA0OAg8NsAMPCvAEBA8L",
        "QAgPCCAFDwzwBwQPDoACHwPwBwYPCiAfARANDwEwBw8HMAEPDuACDR8EMAgPCCAFDwswBg8K8AEBCh8OMAkPXh9eDwvgBQ4fAxARIAUPCkAHDwkg",
        "AQIB8AASUAQfAnADBvAEAw8N0A0PB/AEB/8GDfADBg8IMAz/AgqgAQMQBw8IAAQSASAGDwmQEfABCA8JEAgEUAgPCPAFBJ8OAwq/CPADDA8CAAQC",
        "Af8ACvAECg8FQAwPAzALDwfwBgQPDoACHwPwBwYPCiAfARANDwEwBw8HMAEPDvAABx8KMAgPCCAFDwswBg8J8AMMHwggAVADDw1gAfAACB8LAQAK",
        "/wQF8AgEHwLwDgMPDjACAXANDwcQAQIDAtAB8AQFDw3wAwYPCTACAWAMDwhQAQLgBw8IEAL/AwrwAQgPCZABDg8C8AQEDg0sHw0MDQ4DCg8OHR8O",
        "LQ4PCfADDQ8CIAEPDrgKDwrwAwIPDUADDw1AAg8OAfAFBA8OgAIfA/AHBg8KIB8BEA0PATAHDwcwAQ8O4AEODw4PBiAJDwsFAwIFDwswBg8J8AIE",
        "PwiAAw8N8AcCDg8ODwsACg4tDg8OTQ4PDi0ODwXwCAQfAvAOAw8OMAv/AQnwEwUPDfADBg8JsAYPDgHwBwcPCBACDx0sDg8NbB0OCvABCA8JoAkP",
        "CPAKDg8BgAwPAvAJDQ8CIAEPDbADDwrwACIJDwZACg8GUAsPCPAFBA8OgAIfA/AHBg8KIB8BEA7vDuAJDwsDHwMQCm8OCAUBAAcPCfABAQ0PCAUf",
        "BnADDw3wBwoPCgMODwhABQ8KQAcPCfAOBB8C8A4EDw4wC/8BCcACAfAEBQ8N8AMGDwmgAQ4PBvAIBw8IgAoPBvAMCA8JEAEObQ4fXR4E8AEODwGA",
        "DA8C8AkNDwIgAQ8OugsPCuABbw4NHB8JBwUEAwEABQwH8AUFDw6AAh8D8AcGDwogHwEQLBsNDw5bHA3QBR8DAAcPDQEABBYHCQsNTx0PCfABCw8M",
        "EAYfBGADDw3wBgcPDgEABR8FMAUPCkAHDwnwDgQfA/AOBA8OMAIB0AESwAr/Bw7wAwcPCaAKDwzwCQgPCIAHDwrwDAkPChAB/wME8AEfAYAMDwPw",
        "CQ4PAyAC/wAL4AULPB0Orw4MCgcFAvADBR+AAh8D8AcHDwsgHwFgAQ4PA/AFAQ4PCCAMDwlwAQQGCQ0/DQcBwAkPDgMgCA8OAlAEDw7wBQYfBiAJ",
        "Dw4BIAYPCkAHDwnwDgUfBPAOBh8B8BMK/wcO8AMIDwqgCA4C8AkJDwmABA8O8AwKDwsgAgHgAQIB8AEfAYANDwPwCR8EMALQAQLwCQECAwQFBggK",
        "Cw1fCvACBh8BcAMfBPAHBwwKEAEfAnAHDwzwBgMKMAUOB8ABBgsfCdABCwUwAR0DUAUf8AUBCwkwAQ4GMAcPC0AIDwrwDgETAfA1EfAGAfADAgQD",
        "sAHwCggMCIACDAsC8DUBGwKAGwTwCRQB8CkDBQkdAfACAhUBcAMcBPAMARkCcAIPDgPwDAHwAQMG8AcDAWABE/ANAUAECAZABAgG8P/wXAHwPAHw",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wTQQGBPCLBHAFDg2gAR4D8CkBcBQCwAME",
        "A/AFBAYF8BUD8D0BCvAABwwNHg0H8AsDBgTwEgED8BMBBfABBwsMLQsG8AAFA3AJDwlAAQsMHQsF8AkUAfAPAoACHgEQAQTwCAHwGAYPBmAFDw6g",
        "AR8D8AYBDQ4vDATwCgEMBGAODwbACw8JwAIEUAoPC6ALLw4MBMABCwIQBA4LAWACEzAFDA0ODQsEwAgHgAINDh8OCwPwBQEODwbgDV8G8AABCgFg",
        "CA8LYAYOLw0H0AEKAxABCw0BIAYODw4IIAIOHw0I8AABDA8C8AANbwbQBw8LcAgPCEAEXwHgAQsCUB8CkAgNDg8ODAPABw4BgB8QAgwNMAMOHw0H",
        "wAQOAaANDg8ODAPwBgwPDgFQBP8AAuAEUARfDKADCgGwDA8MYA0PBsALDwiwAw4NUAgPCqAOTw2wAQ0PChALHw0BUAgPDCABbwSgCA8OAXAGXwzw",
        "BgkPDeAGAwEAAQoPDOABDA8JYAgPCmAMDy0fAsALDwoQBB8JIAo/BBAFTwPgAw4PCvAABgQCAQABCQ8N0AkfA2AIDwhAAgQDEQ4PA+ANDwpQHwGQ",
        "DU8KsAIfBoAPDhACDg8HIAZPAqABDg8JQAEIARACDw4NDg8KUAEJBcACDg8JUAT/AALQCA8LAzACBAIBAAQPDoADCx8KsAYfBlAM/wEHsAYfBkAI",
        "DwqgAwIBAAUfwAgfAxAHHwtQBw8LIAIfAgABCQ8JoAMODwhwEwEQBB/wBgEfBfADAh8B4AkfA1AHDwlgAjANDwTABR8DEAcfAxAEAgEJDwgQEhAM",
        "DwXwAAYfA/AFAR8BwAEODwpgCA8IkAwPA+AGHwNADg8BkAUDAQAEDwvACQ8NgA8OIAcPDiACARAMDwSwBh8CMAgPDggCERAEDwxAAwwPDdAFHwNA",
        "BA8OoAEfAsABCi8KAWABH3AHLw4IwAoPDgFADP8BB8AJDw4BMAgPCuACH9AMDwwgBR8IQAYPCyACDw4gAw8MsAcfAbACH/AHCQ8MMAIRwA4PAwAR",
        "wAwPC1AHDwmwDA8E0AoPCyALDwpABA8KUAoPBfABDA8K8AYMDwXQBx8CUAgPCJAMDwPwAAwPC0AODwFAAwhgAw8LwAEODwVwDw4wDQ8FUAsPBMAM",
        "DwkwBQsvCQIQAw8MIAEJHwoC4AsPDEAEDw6gAR8C4AIJHw0DUAEfUAIMHw0HAdABDg8HQAsPBsALDwfAAQ4PCDAIDwrgAh/QAx8EIAgfAjAGDwsg",
        "Ag8OIAEPDcAMDwiwAh/wBwIfAyAI/wQJwAMfBEAHDwmwDA8E0AIfAxADHwIwAg8MUAoPBfABAx8D8AUJDwfQAQ4PCFAIDwiQDA8D8AAEHwMwDg8Y",
        "MA0PBlADDwvQBw8MEAECASAPDiABCQ8KUAsPBMAFDw4BQAEGDB8IAQMPDBAGDg8MBPABAh8FMAQPDqABHwLwAQMMHwZAAR9AAw4PDgfwAggPDgEw",
        "Cw8GwAsPB9AGDw4BIAcPCuACH+AJDwwwDA8JMAYPCyACDw4wDw7ABQ8OAaACH/AICw8IIAQfzA4PDgwNCNAJDwxABw8Nuw4PBOAJDwsgCg8IQA8N",
        "UAoPBfACCw8KMBHgCA8J4AcPDlAIDw2bDg8D8AELDwowDg8NDwMgAw8OASADDQUPC9ABDg8EAAevCg8OUAsPBNANDwdwBQ0PBgMPDAUMDw0G8AQK",
        "DwwwBA8OoAEfAvADCh8GMAEfMAUfDALwAwEODwYwCw8GwAsPB+ANDwcgBw8K4AIf4AIfBCAFDw4wBg8LIAIPDjAKA9AMDwagAh/wCAUPDTAODwNg",
        "BzAHDwrwAQIfBDAH/wAE4AIfAhAEDw5ADg9QCg8F8AIEHwIQAv8DC+ABDg8FQAjfA/ABAx8CIA4PBA8NARACBw8JIAoPCA8L4AkPCQAGDDsfKwwH",
        "Dg8CQAsPBNAFDw0QA1ADBgEDTwXwBQIfBCAEDw6gAR8C8AQIHwYgAR8gBB8K8AYHDw0wCw8GwAsPB+AGDw4gBw8KIAFgERACH/AACg8KIAEODwQg",
        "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",
        "EAcPChACH0wODwcQAh/wAAEMDgHwBAsMAvAACggwDs0vBfABCA8EMAYPCjABDA8MASALDwXwAgYNAfAWBwswBw8+HwRgBg8NAfAAAg0DICy7LAXw",
        "AQINDwMCDw0AEbABEB/gAw4NARD/Aw3wAAMNAgADnwIADA8EMAsPBOAGDw0BAAYLKgsPDUoOD0oI4AYfDQIAAwwfCYADCg0uDQwF4AsPDPsBHwHw",
        "AggfDSALDwbACw8H8AAJDw4CAAcPChACjwgQAh/gAgwfBBAHDAoJCAcGBQQCAVAHHwTQAQofAiAO7w0C8AAIHwgwBA8LIAEMDw0BMAsPBfABBh8I",
        "AQMB8AIBAgHACR8GIAZvBXAIDwzgAw4PCvAWBA4PDgQCDw3wAh/QBA4PDQEQATABDwswDQ9AAeADDg8KAAMPClALDwIACw8EMAsPBNAIHwoQB/8D",
        "CsABCh8LATAHHwhwDW8I4AsPBfABHwHwAAMMHwoBIAsPBsALDwfgCh8JEAcPCiABcAEQAh/QBA4PDgQgCq8ODAsJCB8G0AIMHwUwAhGQBAEAAeAB",
        "Ch8IQAMPDSAJDw0CQAoPBvAACB8MAgP/BgWgAgwfCDAGDwgwEQADD10fCcAFDg8MAQAGAkAMDQUQBg0LQAEGwAEIHwwCAAMf/AIfwAYfDQJwAQ8M",
        "MA0PAfADBA4PDAEAAw8KUAsPAgALDwUwCw8EsAEKHwogESADDwlACw8BIBGwAw4fB2AGHwNgHwUQAQMEA+ALDwXwAR8B0AEJHw4GQAsPBsALDwfA",
        "AgwfCCAHDwrgAh+wAQgfDQIwAwgfBwYHCAkKDA1fCNAEDg8OBFAHDgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8G0AIMHwoBAAMODWwNDw58",
        "DQ4FkAcfDgVABg8IQAQIA48EoAEJHwsBAAYPDQIwDQ8EEAYPC0AIDwigAg0fCSAE/wYBoAgfDAGQDwwwDA8B8AIIHwsBEAMPClALDwIACg8OPR8E",
        "oAMNHwiAAw8JQAsPAfACHAOACQ8KYB8D8AULDwXwAR8B4AwPCQFQCw8GwAsPB7AFDg8OBTAHDwrgAh+wBR8IAWAHDw0CYAEGHwnQAx8LAmAMDwUg",
        "BA8NEAEODwPgCQ8MAyAIDw4DAv8AB8ACDg8OBsAEDwrwBQkPDAJQBQ8JMAMfBAIBUAGwBh8HIAELDwwBIAwPAxAFDwowAx8EsAsOBEABEA0PAzAI",
        "DwcgBw8IEAGgBR8KASABAgEwAQ8NIAEMDwIwAQKgBR8IMAOfAgAKfwSgBQ8OBVADGgkLDw1JDg8KGQoF0AGgAh8BUB8D8AUL/wUB4AIDcAwPBsAL",
        "DwewBQ8MAkAHDwoAAgGQAgACH8AHA5AIDw0BUAMODwjwABdwBA8OMAgPCSAHDwzwAAZAAg0PDQMNzB0I0AgLAtAEDwrwBQEGcAUPCUALDwzwBgkD",
        "UAsPCSAMDwMQBQ8KIAENDwjAEYANDwMwCA8HIAcPCOAJBkAD/wYBoAgFQAMaGR8ZGgIACg8GMAsPBLAGAmAD/wEG8AsNDwVQHwPwBQsPDfsADB8B",
        "8AkMDwbACw8HwARgBw8KAAu/Eh/wCgoPC0AEHwfwCwsPBzAMDwUwDQ8F8AYCDg8J8BgIDFsMDw5bDA0E8AYFDwlAAh8E8A0BDQ8EEAwPAxAFDwoQ",
        "AQwPC/AJDQ8DMAgPByAHDwjwBgINDPsCDA0B8AcPDlAKDwYwCw8E8AUDDwzACQ8G8AQBCwIwCg8HUB8D8AULDwXwAR8B8AYBEAz/AQjwBQcPCgAL",
        "Dp0OEh/wAwNQAQ0PCDABCAbwCwUPDgEgAw8OATAGDwzwBwMfBPAXCf8CBfADAw8eDw49Dg0IDwpwEfAEBA8MEAwPAxAFDwoQDA8MAfAEAjANDws6",
        "DA8HIAcPCPAMARRAAQQD8A4PDlAKDwYwCw8E8AUDDwzACQ8G8AMBCw8MMAgPCFAfA/AFCw8F8AEfAfAFCQwQDf8BCfADAgAHDwrgAh/wAggOAlAE",
        "HwPwDgcBAAMKBjAJDwlAAQ4PBPADCQcQBw8NAfAAAfABAgkQEVAEDwpgEfACAQOfDQGvB/AABQQgCgUQDA8DEAUPChAECgHwBAMOBiANfwggBw8I",
        "8AQDBlABHwEwBQ8L8AcIISAPDiABAgAKDwYwCw8E8AECBhADDw7JDA8G8AIBCx8FMAcPCVAfA/AFCw8F8AEfAfAECh8GABEwBw8MYAES8AIJDQEH",
        "DwrgAh/wAQcfBgoePR8OjR4K8AEIDwtwAQUCUAoPC/ACCB8DEA0P7h8O8AACDQ8IgAQPCvAJARsBAgEQAg8IIAIACR9eHwfgBA8OEgEwDA8DEAUP",
        "ClABAvAAAg4PDSANDwNAESAHDwjwAwMODwVQH0AFDwrwBgcPCwqfCwAKDwYwCw8E8AABDQ8FAAP/AQbwAQINHwVABw8JUB8D8AUM/wUB8AIBCx8I",
        "cAEfBPAKCB8FCA8K4AIfAeAHHwgACv8ECvAACB8HAAsODQwLCggHBQQCQAQKA/ABCB8HIAX/Ag7gAg0PDgMEDWwNDw58DQjQAQsfAzAIDw1AAw8O",
        "YBHQBA4PCwAN/wXgAg0PDgMgDQ8DkAcPCPACBA4PDAYNDDsfSwwPDiscDQTQBh8KCQwrHysMCgAKDwYwCw8E4AINDw0CAAMPDMAJDwbwAAUODw4E",
        "UAefA/AFDA1cDR+MDQ4C8AEEDR8GkAoPCvAJCR8IAAgPCuACHwHQCB8IEBFgBQ8OAWAR0AEKHwcAAr8MCgcEAfABAQofB0ANDwfQAQLQBQ4PDQIA",
        "BP8ECcADDQ8OBDABDg8FUA0PBPAFBR8KEBxrDQ8NewwN0AQODw4EMA0PA5AHDwjwAQcfCwEG/wYEwAcfClAPDlAKDwYwCw8E0AQODw0CEAMPDMAJ",
        "DwbwAAwPDQJgB58D8A0BHwPwCwQfDQSgBR8B8AYCDB8HEAj/BAHACh8HoAENDwfwBwMNHwYQARIDFAUHCAoMDV8NCQTQCx8GUAcPDfANCB8LARAB",
        "AgFQBQ8KcBGwBh8MAkAJDwxgCA8J8AQJHwmgAQ4PBPAHBR8NA0AN3wnwAAofCRABAgEwH0AFDwowAQIBoAEKHwpgDw5QCn8EwAcfCwEgA/8BB/AA",
        "AggBcAGAAfAPCg8K8AwLCgGwAR8G8AUBDg8OBCAJHu0eDwLABg8GsAgPDfAIAw4NA+ABAwUJDB8OAtADDgRgAh8E8AwEDwjABQ8L8AYCDAdQAx8E",
        "YAUPDfAECQ4GsAoPCvAIAw4KAVANzA0J8AAJDwaQH0AFDwvwAgELDgZgAR9QCw9eDwXABw8IQAMLGrkaBfA1BQwJAfAbCgcC8AYECQHwGALAAQkE",
        "8AkDAfAFAQYE8AodBvANAtAGDgvwEAcIcAMOCwHwBAKwBA8OAvAJAvAZApABHwEwBg8M8AMBAnABGgFAAfAHA/D/8BAB8HECBPBAEVAR8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wvRHwFxIB8AQB8AEBE/D/8KsFCgUB8BgFH6AHDw7wCQwP",
        "CAAFDgoHA8AGDgbwAAQfAQAHDQgC0AEGCw3wCQUB0ATwKRcFA/AUBBwBQAMHAvAABgHwCgMNHh8NB/AdBQcC8Agh8A4BUAMHAfAPAlAFAfAmEfAE",
        "DC8MCAPwFQQPDjARQAUPDfAJCg8HAQ0/DQkDcAQMHw4C4AIPDgABDi8MBJACCT8G8AcFDwwBsAcPBqADEfAIEQPQAj8ODAgD8BAEHwFADB8LBKAB",
        "CA4PCfAKB28H8BsJHw4B8AQEDj8OB/ALBg0BMAENDw4H8A0DDgYwBg8NAqAEDA4fDgoDsAUM8AEFDj8OCPAAAwoNTwwGAfASBA8NIAMfAjAFDwwQ",
        "AQ0ODw4J8AEKDwcAAgQGCg4vCwQwAwovCQHwAAIPDhABBQoOHwoCUAEILwwIBQHwBwgfDAGQBx8OAZD/DQ7QBgwOXwwHAvANAx9AAgkOLwwEYAEI",
        "Di8MAfAJFQMCAQMMDw3wGgY/B/AEB28B8AkEHwowBA0vDQTwCwwPDgEgCB8NAZAOXw6gBB8H8AAIbwTwAgEECQ0/CQHwEAMPDSACH0AEDwwQBE8E",
        "8AAJDwZQAwgOHwoCAwovCQLwAgIPDkABBw4PDgMwAgwfCgPwABGAAQcfDIAGHw4DoP8NDvACAwUICz8LBPALAg8OcAULLwoCMAQNHw4IA/ARAx8C",
        "8BkODwsFDwzwBBQCAQAEHwLwCgsfBUAFDC8JAfAJAx8IMAQfC4ABHwcRBA4PBKAMDw4B4AQDAgEAAQ4PB/AGAwgOHw4IAfAOAw8NIAEfQAQPDBAB",
        "AwEACw8G8AAJDwaABg4/DggB8AQBDw5gAQoPDgQQAw0PDALwAg2/BA4PCGADHwwBsAQCIQcPDVEEHwKRAgTwBgEFCy8LA/AJAg8OkAMKHw4FEAgv",
        "CAHwFA4PBfAYBg8OAgAOD7ABCKABHwOgCALAAQ0PDWAFDR8MAvAJBw8OATAFHwdwAR8CIAoPB6ACDg8I8AULDwfwCQUMHw4F8A0DDw0gAR9ABA8M",
        "UAoPBvAACQ8GcAMIDi8MAfAGAQ8OgAkPDRENDwnwBA0Png8ABB8DQAENDwwB8AIGDw1QBB8B8BUDCS8I8AYCBAMPDrAEDB8JCh8MA/ABEfADCw8I",
        "IBHwEw0PCBAMDwOQAgwPCpABHwOAAgwPDAHAAx8HYAEJHw4E8AkNDwlACg8OAWABHwIgBw8JsAcPDgLwBAsPB/ALBg0fCQHwCwMPDSABH0AEDwxQ",
        "Cg8G8AAJDwZAAwcMHw4KBx8I8AYBDw6QCw8JCg8K8AUMDwWAARAIDw0BMAkPDQHwAwYPDVAEHwHwFwMLHwwC8AQGPwgFAqAJPwjwAwT/CwfwEgQf",
        "AhAJDwWQAgwfCwFwAR8DcAUOHw4E0AgPDgFwBA4PDgTwCAYfAjABDg8HYAEfAiAGDwrADQ8JQCGwCw8H8AsCDC8NA/AKAw8NIAEfQAQPDFAKDwbw",
        "AAkPBjAGLwsGARAEHwXwBQEPDiASATACLw0BUAECAbAMDwUACaAMDwggAx8C8AQGDw1QBB8B8AgCDQagGwQGDg8OBPADCW8OCwcEcAwfDPAFDh/+",
        "Ah8uDwfwEgcPDSAIDwegAQofC3ABHwNgBy8JAeABDg8JgAMODw4D8AgNDwhACA8NYAEfAiAFDwvABh8BMAsPCLALDwfwAAGABx8OBw0fBfAJAw8N",
        "IAEfQAQPDFAKDwbwAAkPBkAIDwxQBQ8OAfAEAQ8OIP8FBbAMDwUJDwmQAg8OARAMDwfwBQYPDVAEHwHwCAsfCZAODwUAAw0fBfADAQQPDgkLDj8O",
        "CUAHHw4PCfAECg8J8AEDH/AXCg8JIBfQCB8IYAEfA1AHHw4F8AIGHwKAAg0PDgLwBwYPDkACHwNQAR8CIAUOCNANDwcwCg8IsAsPB/AACg0GQAQM",
        "HwoBAAELHwfwBAQgAw8NIAEfQAQPDFAKDwawBiAJDwZQCw8JUAoPCfAAAQIQAQ8OIA1sDQ8OjA0FsAwPBQQfBEAKAiAKDwcAAw8M8AYGDw1QBB8B",
        "8AgBCR8LgA4PBBABDB8F8AMCDw4gAgUIDA8LMAMfBQQfB/ADBg8NkAIIQAEfAvAWDg8F8AQKHwVQAR8DQAYfDQPwBA0PCZACDg8M8AgODwVADQ8H",
        "UAEfAiAR4AcPDTAKDwiwCw8H4AUvDQQQCx8MBEAJHwfwAgEOBxADDw0gAR9ABA8MUAoPBqAIDwIQCQ8GUAENDwVAAx8B4AgLEAEPDqACDw7wBwwP",
        "BQAHDw4BIAUPCyADDwwACQ8F8AYGDw1QBB8B8AoFDg8LcA0PBCABCx8E8AICDw5gAQMwDA8IEAUfBPACAh8CcAENDwlADg8E8BUCHwLwBQsPDgJA",
        "AR8DMAUfDALwBQUfAZAEHwnwBwgPC0AIDwtQAR8C8AQBDg8FIAofXg8MMAsPB/AAAwovCQECCwZwCB8G8AEGDw4BAAMPDSABH0AEDwxQCg8GoAoP",
        "ChAJDwYABQ49Dg8OXR9NkAEODwUAAQ8OsB/wBwwPBRALDwkgDQ8GMA0PAQ0O8AcGDw1QBB8B8AsDDg8JYA0PBDABDA8OAvABAg8OsAYPDTAIDw0B",
        "8AINDwZwCx8EQAwPBvAVBB/wBgENDwxAAR8DIAIODwwB8AcNDwWgBh8F8AYCDwtABA8OUAEfAvAFCQ8JIAqPCzALDwfwAgIKHwwCoAgfA/ABCw8I",
        "AAMPDSAB/wIGoAEODwMACQ8GAAX/BA6gBw8MAAEPDkAcSx9rDALQDA8FEAEODwIABg8MQAkPBQ8I8AcGDw1QBB8B8AwDHwdQDQ8EQAEODwzwAQIP",
        "DrANDwRADA8J8AIKDwlQAQsfBVAKDwjwFQUPDvAHBB8FMAEfAxABDA8NAfAIBgewAx8NAfAGBlACHwFAAR8C8AUDCTAKDwhABw8LMAsPB/AEBQ4P",
        "DgOgCg8OAvAAAg8OAQMPDSACDVwNDw5sDQawBg8LAAkPBgARQAEODwOAAQKwDA8DAQ8OQA7/AAHQDA8FIAcPCgEODwRABQ8KDwTwBwYPDVAEHwHw",
        "DQUfAkANDwRQBB8I8AACDw6gBQ8MUAMfA/ABBw8MQAELHwVgCA8K8BUGDw7wCAkPDTABHwMQCQ8OAvAWBQ4vCPAODg8DQAEfAvALCg8IQAcPCzAL",
        "DwfwBQEL/wAL8AEJDwYDDw0QAnAEDwzwBg0PAgkPBoAIDwvwBwUPCQEPDhAFEA4PAbANDwHQDA8FMA0PCw8JUAMvAfAHBg8NUAQfAfAOCg8LQA0P",
        "BGAKHwPgAh9uDwYRCw8GYAgPDPABAx8wAg0PDgRwBg8L8BUHDw3wCAEODwYgAR8DAAMfBfAWCB8OCB8C8A0NDwVAAR8C8AsKDwhABw8LMAsPB/AH",
        "Ch8OjB0OBPABAg8MAw8NEA0JYAQPDPAGBg8HCQ8GEAEEQAMNCQFwAtAMDgEPDgAFDwcADQ8BsA0PAdAMDwUwBx8NAWAfDSAB8AQGDw1QBB8CcQMB",
        "8AQCDwwBMA0PBGACDwkB4AKfBgnfBvABHwMgAQoNAoAFDwzwAQECAfABBw8N8AkHDw0gAR8CAAsPCfAOA1ACCx8MAgAMDwrwDQsPBkABHwLwCwoP",
        "CEAHDwswCw8H8AgJDw4C8A4JDwQPDQAGDwsAETAEDwxQAfAADgwIDwYBBQoPCgIwAhoBQAMLDwTABQ8FDw4ADQ8EAA0PAbANDwHQDA8FMAIfBXAN",
        "DwsAAwsI8AQGDw1QBL8F8AUEUA4PBHAD8AECDw5gEQnPDQGwESANDwbwAAMPDjABsAX/BQ7wCQEODwQQAR8CBR8F8A0HDwUwBg4fCSAEHwLwBAJg",
        "Cg8HQAEfAvAFAQQwCg8IQAcPCzALDwfwBRUBAAsPDQFAAgUE8AUDDwcPDQEeAQAJ7wHgCA8JDwYHDwoODw4FIAIfMAEKLwnAAQ4IDw4HDwkQDQ/L",
        "HwHQDA8FMAwfBxABBTAMDwoABQ8OAvADBw8OUAS/BfAMHwbwCgIPDoABwAHACh8eL/4BHx4fC7AFH/4CH/AKCQ8JEAEfAQwvB/AJChINHwQAAQwf",
        "DgVADA8J8AMEDgZQCQ8IQAEfAvAEAQsOAiAKDwhABw8LMAsPB9AVQB8BAAIIEwEwBQ8LQAQK4A0LDw0KDwUQCA8NmwwfAeADDwwPBx4CAQkfCBAB",
        "Dw4gBQ4PDggC4AoMDx4NARAN/wAB0AwPBSAIDw0PDAACDQ4CIAsPCRALDwnwAwcPDlAEHwFgAQIB0AIRoBMBoAECwAIPDoAKA/AKCv8OC7AR8AQB",
        "8AoDDw4BAAEfBQ8LCR8J8AYBCw8MAAINDw4CAAkPCgFQBQ8OAfABBh8OUAkPCEABHwLwAwEMHwYgCg8IQAcPCzALDwfAAw4PCDAODzADDgwCIAQP",
        "CjAIHwbQBx4fCCAIDwiQAR/wAQwfDg8GIAQNDwkAAQ8OEAcfCQHwAQQ/AyANDwGwDQ8B0AwPBRAFDw4CDg8CAAwPCyALDwgQAx8C8AIIH1AEHwHw",
        "CP8OAbACDw5wCQ8OBPAJAgEgBg8NkAFQHwIQAQKgCAvwIQ0PBQABHwoPBAAHHwnwBAMNHwgQAg4PDAEABIAODwfgAQofDQNQCQ8JQAEfAvACAg0f",
        "BjAKDwhABw8LMAsPB9AHDg8KIA0PIAIDDA8OAxAEDwoQAQofCQHQAi8MMAgPCJABH/ABCC8JQAINDwgBDw0ACQ8NBPADAS8GMA0PAbANDwHQDA8F",
        "AAMODwUACg8GAAIfBRALDwggCQ8I8AIFGAFABB8B8Aj/DgGwAg8OYAECCw8OAlAEDA4vDgbgBB+AAQ0EQA4PA9AFHwnwBQHwAQEEYgoPCgABDx4L",
        "IAYfCvACBx8OBTADHwmgCA8N0AUOHwoBYAgPCUABHwLwAQYODw4EQAoPCEAHDwswCw8H4AIMDwsQDQ8QBQ8FAAcPDgQABA8KAAEMDwwD8AENDw4C",
        "MAgPCJABH/ABAx8LYAEMDwYPDQcPCwHwBQwPDkANDwGwDQ8B0AwPBQIODwcQBQ8KEAgPDBAGCAQgAw8O8AsEHwHwCAFAHwFACA8JsAHAAp8HAAsP",
        "ClAMXwfgAh8CcAsPDgEwDQ8E4AcfBwAGD/4BDwPwAASvES8FMAYfCfAADR8LAlAGHwSQAh8DsAEODw4FgAgPCkABHwLwAAcfCwJQCg9uDwswCw8H",
        "8AABCg8JAA0PAAYfBhAEHgMEDwoACg8JAfACCQ8NQAgPDawf0AEgDg8GAEEQAQwfDg8KUBGgIQAIDw4QEQAO/wAC0AwPBQQOCiACDw0QAQ4PBHAM",
        "DwXwCgQfAfAOHwFACA8J8AoCH10ODwcAAh8CQA0PBCAR4AEfBGAKHwVADA8F8AAHHwQG/wMD8AAEnwgAAR8NUAcfCeAGDgaACg8NoAwPCMAECAGQ",
        "CZ8C8AELB3ALjwwwCw8H8AILDwUNDwkPDgMwAw4NBA8JBw8I8AAPDh0OHx0eAAjvwASPCwb/Ag2gBY8IACyrHA0C0AwPBQADQA4PARAIDwtwBg8K",
        "8AoEHwHwDh8BQAgPCfAKAg8OoAkPB0ANDwLwBQ4PBVAKHwZQCw8G8AEKDw0CAfABAvABEXABEAEfCWAJHwfgAZACDg8HkAgPDfAFAwsKEAoPfg8D",
        "EAULCfAGAYABMAsPB/ADDB0fCgFQAw8LDwsPCfABrwAIDwiQAR/ABB0cDg8ODA0KBg1cH3wNDKAFHQwNHwwdBzACBgVAFgHwAgwPBWANDwUQAh99",
        "Dh8B8AkEHwHwDh8BQAgPCfAKAg8OoAUPC0ANDwLwBQwPBzABCh8GYAsPBvABAQ0PCfAhAR8FcAwPDQHwCgcPDgKBBB8D8AQDDw7wAAcPC/AVCw8H",
        "8AMCDh8FgAcvDPACASAEDw0gAQAIDwiQAR/wAgkPBlAFCAEAAQ8OEAEJBfAEAg8OcAQPDEAfAfACDA8FYAkIAiAMrwzwCgQfAfAOHwFACA+eDwbg",
        "Ag8OoAIPDkANDwLwBQoPCDAMHwVwCg8H8AIEHwTwBALwCwEfAnADDAHwBQcGQA3fCPACCAcDDw7wAAcPCvABAg0C8AELDwfQDA08Dh8sDQsACg0s",
        "Lw08DQ7wAAQPDUAIDwiQAR/wAgkPBlANDwQAAQ8OEAQPDgPwAwIPDiARIAQPC0AODwEgAQIBsAwPBcAIDwtgAQIB8AoEHwHwDQEfAkAIvwbgAh8I",
        "BJAOD0ANDwLwBQkPCjADDQSACg8I8AMKH/4BP/ALAR8C8A8JDw4CMAbPDQLwAQkfBQ8O8AAHDwrwAAINDwvwAQsPB9AMvwwAC9/wAAQPDUAIDw6s",
        "HwHwAQkPBkAGDwsQAQ8OIAcPDQHwAgIPDiAI/wQEsAwPBXABAgQQBA8N8AcTApEFHwJxAhPwAgIfAkAIDwlwAQIB4ANPCwYBUA0PATANDwLwBQgP",
        "C/AACQ8J8AMC/wfwCwEfAvANAgwfCEABDg8HgBHwAAEKHwgCDw7wAAcPCuACDQ8OEwLhCw8IAQIBoAIBQA0PMAEAESAEDwpQAvAABA8NQAnvAfAB",
        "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",
        "Dw0wBg8OcA4PBBADDwvQAwwfCwEwBg8LQAINHwkB8AQfIAsPCEALHwYNDw0C8AQDDw4gBg8OQAQODw4MHwbwBQkPB3AFHwoAAw4PDAHwBQILHwgg",
        "BQ8LIAIMHwkC8AYHDwrwFgwPAyAEHwQgAmAFDwvwAx8BQA4PAoAEDwvwAgkPB1AMDwgwAg8NQAgPCOAFDwzwAwIf8AEFDwpgAQ4PA0AHDwvwAwEf",
        "BvAADA8G8AUDDB8IIAQPDSACDR8JAfAGAw8NMAEfA2AODwQQAw8M8AAJHwwBIAYPCzAEDg8OBfAGHyAFDw5QCy8OAvAFAw8OIAEODwVAAg0vBfAG",
        "CQ8HgAQfCQ4PDAHwCAcfChAFDwsQAw4PDQTwCAcPCvAWDA8DMAkPDCAMA1AFDwvwAx8BQA4PAoAEDwvwAgkPB1AFDw4wAg8NQAcOB+AFDwzwAwIf",
        "8AEFDwpwCQ8IQAcPC/AECw8K8AAMDwbwBwgfChAEDw0QAw4PDQPwCAMPDUAMDwdgDg8EEAIPDfABBx8MARAGDwsgBB8NAvAHHyABDg8EUAwfBPAG",
        "Aw8OMAkPCVAHHwzwAgcBIAkPB5AFLw0B8AoDDg8KAAUPCwAEDg8LAfAEBzAHDwrwFgwPAzABDg8FAAMPC1AFDwvwAx8BQA4PAoAEDwvwAgkPB2AN",
        "DwUgAg8NQAMB8AAFDwzwAwIf8AEFDwpwBQ8LQAcPC/AEBw8O8AAMDwbwCAQODwoABA8NAAMODwoB8AQJBCADDw1ABw8LYA4PBBACDwrwAgUfChAG",
        "DwsQAw4PCwHwAwkCIB8wCg8JQAEOHwnwAQIKIAMPDjAEDw5AAj8H8AAGDwggCQ8HoAofBPAMAg4PCAUPCgMODwjwBQgPBCAHDwrwEQQIIAwPA0AH",
        "DwwACQ8HUAUPC9AFCCAfAUAODwKABA8LwAELIAkPBxADASAHDwogAg8NQAPAAyAFDwxAAgGwAh/AAiAFDwpwAg8OQAcPC/AEBB8C4AwPBvAJAg0P",
        "CAMPDAENDwjwBQUPDQEQAw8NQAQPDmAODwQQAQLwBAQODwcABg8KAAIODwvwBAQPCyAfMAYPDEAIDw0fA/AADA8FEAMPDjABHwMwDA8MBh8D4Acf",
        "AhAJDweQAg4fCfANAw4PCg8LDQ8I8AYMDw0BEAcPCvAQAQ4PAhAMDwNAAQ4PBA4PASADEAUPC8ACDg8CEB8BQA4PAoAEDwvACw8GEAkPBxALDQMQ",
        "Ag8OIAIPDTAEDgigBA4CEAUPDEAN/wCwBA4CEAUPCoAfATAHDwvwBR8G4QwPBvAKAg0PCA8MCw8J8AYCDg8JEAMPDUACHwFQDg8E8AkDDg8EBg8K",
        "AAwPCvAFBB8EEB8wAx8wAh8ECQ8M8AAJDw4BAAMPDkALDwYgBQ8OAgALDwvwAAwPCRAJDweQCw8MHwPwAgIBgARPCJABAqACDg8HEAcPCvARCg8K",
        "EAwPA1AIDw4PCSACDwoABQ8L0AwPCRAfARADAQDfDBABkAcPDhAJDwcAAi8IEA4PARACDw0gBR8MoAsPCxAFDwxADQ/OH7ANDwoQBQ8KgA4PAjAH",
        "DwvwBQ3/AwbwABIBcAIOPwqAARKwBB8DAAMPDVAfA1AODwTwCgQPDQYPCQgPC/AHCQ8LEB9AHwIgCA8KAAEODwXwAA0PBwADDw5ABw8JIA0PBxAC",
        "HwXgAh8CAAkPB4AEDw4CCw8K8AL/DgGgBg8OAQAHDwpAAQUUcyTAAg4PAgAMDwNQAy8CIAUPCgAFDwvQAx8BAB8BAAIeCA4NrA0MBw0MoAwPBgAJ",
        "DwcQAgkfDAILDwQQAg8NEAcfCgGgAh8EAAUPDEABwAIfsAQfAwAFDwowBQcgDg8CMAcPCyAG8AEL/wMG8AAI/wwIwAgPCwADDw0gBRANDwVQDg8E",
        "8AsHDwwPDA8NAfAHAQ0PAwAfQA0PBSAODwMQBw8M8AADDw4AAw8OQAQPDBAFDw4BIAgPDPAACQ8IAAkPB4AMDwcABB8C8AEfvh++HwGwCg8IAAcP",
        "CkABzwrQBw8IAAwPA2AODwowCQ8GAAUPC+AJDwcAHwEABg4fDgagBg4vBpAEDwwACQ8HMAMMDw4MDwYQAg8NAQofCNAHDwwABQ8M8AMCH8AIDwsA",
        "BQ8KIAENDwoQDg8DMAgPCwABCw8E8AAJDwvgDA8G8AAIDr0fvQ4IwAEODwIDDw0QBg8HAAsPBlAODwTwAAMCAYALLw4CgBEDwAYPCQAODyAFAAsP",
        "BxAFDwwgAQ4PBPAACg8FAg8OEAIKAAEfEAsPBjABDg8D4AEeAAkPBxAMAzAEDw4BEAwPCPABAbAFDwvAAcACDw4ABw8KEAkHAAHPCtABDg0ADA8D",
        "AAQDIAMfBjANDwEABQ8L4AIPDQAODwEAAQAGDR8NBGAEDS8KBLAMDwIJDwcQAiAILwgQAg8ODQ8OBPAADA8DBA8MEAXwAAIfwAEODwIFDwogAQsf",
        "CwAODwMwCA8LAQ0fCvAACA8M4AwPBvANBA8O8AwHDwkDDw0AAQ4PCAAKDwdQDg8E8AD/DtANDgAODxAHDwUJDwgQCQ8HMAgPCvAAAg8LAg8OEAoP",
        "BgAODxIPDgFACA8K8AAIDwUJDwcABw8MMAkPByAFDw7wDgUPC/AMCQ8FBg8KAAMPDgIAAgGQAQLgBw8EDA8DAAsOAxAKHwkgAw8LEAUPC/AACg8D",
        "Dg8BAAoHEAUNHwkwAQovCQLQBA8YDwcABw0CIAMNDwkQAi8KAfABBQ8JBA8MAAMPCeACH9AHDwgFDwoQDAMABg4PGwoDMAcaDQ8OBvABBg8N4AwP",
        "BvACCAOABA8O8AwBHgMPDQAIDwwQCQ8IUA4PBPAA/w7QBg8FDg8AAh4CCA8JEA4PAjACHwHwAAoPAw8OAAQPDQEACw8FCA8JUAIfAuACDwoIDwcC",
        "Dg8DCgYQHgEwDg8D8AMBAnAFDwuAEfABAg8LBg8KAAsPB/APAQ8IDA8DBA8MEAQPDg8MIAgPBhAFDwvwAAMPBw4PAQQPDgEgCB8MAgACDR8KAvAB",
        "DQwIDwcCDg8DMAUPChACHwbwBA0OBA8MAAsPBhHAAh/gDQ4EDwoABw8MEAMODwhgAQwPDQLwAgYPDuAMDwbwAQofCwNgBA8O8A0IDwcPDQMPDgIQ",
        "CA8JUA4PBPAAAgFAAQMwBg8LIA0PCGAC0AEOCQ0PAAsPBwAHDwoAAw8NUAwPBfAABA8HDw4BDQ8DEAkPBg0PA2ALDwjwAAsOCA8HDA8HCA8OAQQP",
        "CUAKDwjwAwb/BgfwAgoPBw8KBQ8N8BELDQsPBA0PAxAMDwQODwEQHgEQBQ8L8AENDA0PAg0PBEADDQ8OCA4PDQTwAwcPCQ8HCg8HQAUPCxACDw3w",
        "BQcPBw8MBQ8MAAj/AeAHDwcPCgIeAyAEHwRQCQ8NAvADBR/gDA8G8AEDCi8HUAUPDiAFCx4fHg0MA+ABDgsPDg0PBSAIDwlQDg8E8AcHDwggBg8L",
        "IAQfAvAGCg0MDwcPCxAGDwsABg8KUAcPCvABDQsPDgoPByAIDwsPDXAFDw7wAAUPCw8ODwsAAQ4PCQoPBEAGDwzwAwQfbA0PDnwODwbwAgQPCg8L",
        "DQ8D8BEFDwwPCw8HEAgPCgALDwQABA8JIAUPC/ABBw8NDwoPCGABCi8KAfAEAg8MDwwPDCABAgAEDwsQAg8NAAED8AIBDwsPDR4CAAgeTR8OTQ4P",
        "AdACDwsPCgwPBUAFDw4BMAUfA/AEBB8B0AwPBvADAgsfC0ADFxACnwTwAAo/BzAHDwpQDg8E8AcNDwYgBg8LMAoPC/AGBA8OHw0BEAUPDAAJDwdQ",
        "Ag8OAfAABz8KMAYvCSANbwXwAA4vDQEQBR8eUAMf8AMEDw1gBQ8LcAsPBvADHi8H8BIBPwsQBA8OAgAIDwYQEiAFDwvwAQI/ChABUAcvBPAGDC8N",
        "ASAFDgUEDwsQAg8NAh0B8AIKPwaQHwLwBws/CGAKDwcgAQ4PB/AFBP8DBvAFCB8IgAMfAwEQAQIEBgLwAAUvCkAGDwpQDg8E8AYGDw0wBg8LMAIO",
        "DwTwBg4fDgMgBe8F8AACLwxABQ8LBAMgCA8OHR4NAfAACh8OAjAKHwlgHwPwAgQPDWAFDwtwCw8G8AMJLwvwFAwfDAEQDA8GEAYPCGAFDwvwAg0f",
        "DBADDgQwBh8KDw4C8AUHLwMwCg8HBA8LEAIPDQAMDwnwAgUvCVAEASAfAgABCQTwAwYvCXACDw4BEAgPC0AB8AAE/wMG8AYGHwRwAw8O8AkBHw5Q",
        "Bg8LUA4PBPAFAQ0PBjAGDwtACA8L8AYLHwQwBB+dHgwB8AENDw4BQAQPDEAEDwzwBgYfCEADHwVgDA8F8AIEDw1gBQ8LcAsPBvADBB8OASABAgGw",
        "AQIB4AgfBCACCCAFDwpgBQ8L8AIKHwIQCg8OAxAEHwQACA8NAfAEBB8IMAEfAgQPCxACDw0AAx8D8AEBHw1gHgMQHwIABw8M8AMBHwwwCE4fLh8+",
        "HwrwAAMfAdAMDwbwBwoPC3ADDw7wBREgCw8NIAECAAYPC1AODwTwBQgPDUAGDwtAAh8E8AEBIAYfIAEABA8N8AsBIAkPDiABEAMPDUABHwHwAREQ",
        "Ah8HEAECEAsPCGAKDwcQAeAEDw1gBQ8LcAsPBvAEDg8KMAX/AATgBB8EcAQPDAQPXh8eC6AREAYfAQARCw8NAQIODwUgCw8L8AUODwcwBg8LAAQP",
        "CxACDw0QCQ8L8AIMDwxQBA8OARAfAhANDwXwAwwPCjAI/wIK8AADHwHQDA8G8AcBHwNgAw8O8AUKrwwABg8LUA4PBPAEAg4PBUAGDwtQCg8L8AEM",
        "nwIEDw7wCgKvBAACDw5QDA8E8AEHrwMABR9uXwLQBP8GBuAMDi0fDh0OCgX/AASwDi0fDh0LQAMPDQSvC6AIjwwBDQ8JCw8JMAEODwbwAA0OHR8O",
        "DQ4KAA0PBQAEDwsQAg8NEAEODwTADi0OHy0MEAkPCSAfAhAFDw3QAR4dDg8OHQ4MEUAODwJwAQLwAAMfAdAMDwbwCAsPB2ADDw7wBQoOLQ4fLQ4M",
        "AAUPC1AODwTwBQYJUAYPC1AECQPwAQsNLB8NDB0CAw8O8AoCDj0fLQ4EAAIPDlAJDwfwAQcOLQ4PDi0OAxAN3wLQBB9sDQ8OfA4PBuAMnwoBAwJR",
        "Ax8DEQIDAbCPC0ACHxFABQ8LAAECoAgdHB8NDA0LAAMvDVAFDw4B4A1/CwUPDRAEDwsQAg8NIAgPC8CfDAABDg8DIB8CIA0PBcABnwxgCg8G8AoD",
        "HwHQDA8G8AgHDwtgAw8O8AoEDw1QBQ8MUA4PBPABAQMCAXAGDwuQAQLwAx9AAw8O8A8DDw5QAR9QBg8K8AYJDwdgCQ8JkAEC4AQPDWAFDwtwCw8G",
        "4AEwBw8KEBEwAQoCIAoPCfABASAMDwMQAQIBIAEfAVAFDwvwAx8BQAcfBGAMDwngASAJDwcQAQwPBxAEDwsQAg8NIAIfA7ABIAUPDCABAAYPDTAf",
        "AiAGDwvQASAFDwogAWAGDwrwCgMfAdAMDwbwCAUPDWADDw7wCgQPDVAFDwxQDg8E8AED/woC8AIfQAMPDvAPAw8OYB9QAg8O8AYJDwdgBQ8N8AsE",
        "Dw1gBQ8LcAsPBvAEBw8KcAUPDSADHwLwBAwPAyAKbwJQBQ8L8AMfAVAMDwVgBB8C8AIJDwcgCA0BEAQPCxACDw0wCw4F8AAFDwxADQ8GMB8CIAEf",
        "AvABBQ8KoAMPDfAKBB8C0QwPBvAIBA8OYAMPDvAKBA8NUAUPDFAODwTwAQMfnh+eHwLwAh9ABA8O8A8DDw5gH2AODwLwBQkPB2ABHwLwCgQPDWAF",
        "DwtwCw8G8AQHDwpwCw8HMAwPCPAEDA8DIAoOTQ4EUAUPC/ADHwFQBb8J8AIJDwdwBA8LEAIPDTADAfABBQ8MMAUPDkAfAjALDwfwAQUPClAJDQwL",
        "CQgfAvAJBP8DBvAIAx9gAw8O8AoEDw1QBp8E8AIBkAYPC6AB8AMfQAQvLg0LCgkGBALwBAMPDiACARAfYAsPBfAFCQ8HcAwPBvAKBB9tDh99Hwbw",
        "BAcPCmADHwEwBg8OAfADDA8D8AIFDwvwAx8BYAwPDm0ODQLwAgkPB3AFDwsQAw8N8AcFDwwwCg8HQB8CMAcPCfABBQ8KQAEOfw4LCATwBQX/Awfw",
        "CAKvDvAKBA8OUAcPfg8F8A0GDwvwDx8BMAUPHp8NCgYC8AADDw4gDd8J8AUKDwdwCQ8J8AoG/wYH8AQHDwtgDA8IQAEfBvADDQ8D8AIFDwzwAx8B",
        "YAUPDfAMCQ8HcAUPDBADDw7wBwUPDEAEAUAfAjACBPACBQ8KUAIDBAUGBwkLDT8OCwHwAhHwARHwCAK/8AoFDw5QAfAYBw8L8A4BHwGQAQIDBQYJ",
        "DD8E8AADDw4gDd8N8AUKDwhwBw8N8AoBAvAEEfAECA8LUAQPDgFQDA8L8AMNDwTwAgYPDPADHwJgAQ4PBPALCQ8IcAYPDRAEH/AHBg8NoAEfAvAI",
        "Bg8L4AEECAwPC/BXBR3wHwgOC/AOAh0C8AEBBQsH8AEEHyAB0AHwBQkMCHAECAXwNgYKCWAEBWAV8AQODwXwAgYMC/ACAR8DcAoMBvALCQ0IcAMX",
        "EAIX8AcGHaACGwPwCAcOC/ADAwLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wlgHw",
        "//D6Ag0eDASAHAcQBRwB8AIJDh8NCAADDAjwEAaQCywLCAHwEAoLBQAIBNACCbABA6AC4AHgARYB8AABFgHwMwgBsBHwAAHwCwECsAEaAWAGCgUQ",
        "CQoDcBoC8AAbBPABGwLwBwMgCwoFwAUKAfAEAQstDAWQAfALDQ8GAAKQAQcBsAU/DYANDwcQBR/wAw1PFR8FYAMHCQsNLj8BkAoPBHAEXwnwEA0P",
        "BgUfCQGgBg4PB6AKDQEQCA4fDQYAAQ4LArAGDeADHwPwAAMfAvAQAQ0eHw4LAvAJCg8NAYAOPwwDsAMf/gkfDsAfAWAKDwcQDA8EcB8C8AANDwXw",
        "AR8C8AYEDwcABi8OCAJgAggOHwjQDAkDIARfAWABCQ4B8AoLDxQPCwNQAQcODwiwAgEABB+ADA8GEAQPDvADAwEAAQwPBwAHDw4CIAEIDr8FkAsP",
        "CnACBAIBAAUPDPAQDA8FBg4fDQKACS8LkAMfCBAMTwIJHw4FgAEKHwnQAh8E8QAEHwHgBw0J0ARvC/AJBx8MAWADXwuwA/8NDsC/BhAMvwHwAAz/",
        "BQHgAhgwCR8HAAMHDB8OCAEgAQk/CwbABS8MBgADBAIRDg8CQAEIDh8G0AwLCAYEAlALDwQJLwgwBA0fDgngAR8BcAwPBRAEDw3wBwkPBxALDwkQ",
        "Ag0fDA8MAxEgERKQBB8CsAIPDfAQDA8FAAEJHw4FUAEMHw0FsAgfAgAEAhEMDwcABg4fCGACDR8NA9AB/wYB4AcPCkAICQNQAwUDIggPDfAKBR8J",
        "YAIEAgEABw8NsAECAbAfsAECwA4PfA4PBhALDw18HwHwAAsPDv0BHwHgAw8OQAcfBSADCh8NBAEHDh8LBQHgAgcLLw0HASANDwMgAQgOHwwE0AJf",
        "DgwKBwUCCg8EAAIKHwwCAAgfDQcB8AABHwFwDA8FEAQPDfAHCQ8HEAIODwMCDg8MAwQPC/AFDQ8HsAIPDfAQDA8FIAQOHwUwAQwfCgHAAQ4PCEAG",
        "DwoQAgsfCUACDR8J8AAB/wYB4AcPCkANDwSwBA8O8AsGHwWgAw8O8Asf8AsODwFgCg8GEAsPBHAfAfAACw8F8AEfAeACDw4wBwgJDw4CMAMMHw4f",
        "CgPwBQEFCx8OBhANDwMAAggOHwsE8AABFQcMDx1vCgUCAAMNDw4MHwkB8AIBHwFwCw8FEAMPDfAHCQ8HIAgPCwwPCRAEDwvwBQgPCwADAYACDw2Q",
        "AQLwBAwPBTACDB8GEAEMHwfwAAcPDUAEDwwwCB8IIAINHwbwAQEfA/AAAx8B4AYfTh8EsAQPDvAMCg8NoAMPDvALH/ALDg8BYAoPBhALDwRwHwHw",
        "AAsPBfABHwHgAQ8OMA0PAwgPDFALLwTwAgJgAwkfCQANDwMFLwkD8AYIDwcQAgQHCQ4vChABCh8NBPAEAR8BcAsPBRADDw3wBwkPByABDh8KIAQP",
        "C/AFBA8OAf8KAbACUAwPBUABDB8EAAsfBfABAR8DMAIPDkAHHwYAAQwPDgTwAgEfA/AAAx8B4AaPA7AEDw7wAQYHAnACDg8FkAMPDvALH5AB8AAO",
        "DwFgCg8GEAsPBHAfAfAACw8N/AEfAeABfwIADA8HMAoPDgwPDAHwAQwOBwFQAwoEAA0PAwEMBwFQBQsK4AgPB1AKDyYgCh8OA/AEAR8BAAFQCw8F",
        "EAMPDUABEuAJDwcwCQ8NASAEDwvwBQEfAgyrDw6rDQGwCw4HASAMDwVQAQwPDgkfBfADDA8HQB8BQAcfBQsPDgTwAwEfA/AAAx8B4AYPCkANDwOw",
        "BA8O8AENDwVAARYABw8MkAMPDtACEAcPfh+OHwHgDg8BYAoPBhALDwRwHwHwAAv/BQHgAR89HwIAAw8OAQABCw8MAgAJDw0B4AUvDgcwBAwBEA0P",
        "AxALBzAFDS8E0AgPB1AKDwQwBg8NCQ8NAfADAR8BAAwPTh8FEAOPCuAJDwcwAw8NMAQPDkwNDgTQDA8EoAIPDfAIAi8OCQIADA8FYAIOLwfwBAcP",
        "CkAODwJQCT8F8AQBHwPwAAMfAeAGDwpADQ8DsAQPDvABDA8FQAIfAAEfAoADDw7ABQ8HAAf/BgHgDg97Dg8GEAsPDHsfAfAACw8F8AEfAeABDw4w",
        "DQ8CEAcPCQALDwowCQ8L8AABBw0fDAIAAw4PBhANDwMAAg0PCAABCh8OCQPgCJ8EIAMPDgIACw8L8AMBHwEADH8FEAOPCuAJDwdADQ8DIASPBNAK",
        "DwYAAQIBYAIPDYAR0AhPCg0PBXAGHwvwBQMPDUANDwNgDB8H8AUBHwPwAAMfAeAGDwpADQ8DUAQKASAEDw7wAQwPbh8QDA8GgAMPDsALHwgRcB+A",
        "AQLwAA6vBhALvwHwAAsPBfABHwHgAQ8OMA0PAiANDwsPClAMDwjwAgUMHwgODwcgDQ8DEAEMDwsODw0GAfABCA8MWQ0PBCALDwUQAQ0PBvACAR8B",
        "AAFQCw8FEAMPDVAR4AkPB0AJDwcgBA8LUBHQCA8IAAX/BgjQAw8OBAs/BXAJHw3wBQEfATANDwNgDB8F8AUBHwPwAAMfAeAGDwpADQ8DUAsPCiAE",
        "Dw7wAQyfEAcPCYADDw7QBx8HgB/wCw4PAWAKDwYQCw8EcB8B8AALDwXwAR8B4AEPDjANDwIgBx8LYAIODwTwAwcvBzAODwMgAQ4fCPAECA8HUAoP",
        "BBADDwwwBA8OAdALBhEfAXALDwUQAw8N8AMFARAJDwdABw8LIAQPC/AGBw8JAAQMC2oLDw56CwwH0AMPDhADCx8FYAI/BvAFDQ8DMAwPBFAFLw3w",
        "BQEfA/AAAx8B4AYPCkANDwNABB8EIAQPDvABDA8FQAIfEAUPC4ADDw7gBR8FcB+wAdAODwFgCg8GEAsPBHAfAfAADP8FAeABDw4wDQ8CIAEOvwvw",
        "BAMNDwowDg8EIAgPDQPwBQgPB1AKDwQQCQ8FQAoPCMADHw4JHwFwCw8FEAMPDfADDw4IAgkPB0ACBDAEDwvwBgYPC6ACDw3wCQMPDjAMDwVgCg8K",
        "CQ8N8AUKDwUwDA8EUA0PBw4PBvAEAR8D8AADHwHgBg8KQA0PA0AMDwswBA8O8AEMDwVAAh8QAs8O8AAGH34frg8I0A4PAWAKDwYQCw8EcB8B8AAM",
        "Dv0DDgLgAQ8OMA0PAjAJDw16GwLQAgFAAg0PCSASARAHDwwCQAECAdAIDwxZDQ8ECAwfWwwfArACCg4/A3ALDwUQAw8N8AIDPw4PB6AEDwvwBgQP",
        "DKACDw3wCQMPDjAMDwVQBA8OEh8E8AQIDwYwCw8FQAcPDQAHDw3wBAEfA/AAAx8B4AYPCkANDwMwBR8DMAQPDvABDA8FQAIfIB+NDg8O8AEK/wcI",
        "0A4PAWAKDwYQCw8EcB8B8AMDCwlQEVABAgHgAQ8OMA0PAjAEDwrwCAL/DgPQCJ8ECa8LAeAECy8JAlALDwUQAw8N8AMBBQsvDAQAAw59Dw5tDg3A",
        "Aw8NEAQ/Th8LCgkIBgUDAfABAw8OMAwPBVAMDwgQCw8J8AQHDwgwCw8FQA4PBgABDg8D8AMBHwPwAAMfAeAGDwpADQ8DIAIODwlABA8O8AEMDwVA",
        "Ah8gDg8CcAMPDvABAQ4PBUABH6ABAtC/BhAMvwHwAwQPDEAEDQlQCQ8J4AEPDjANDwIwAQ8O8AgCDBtaDg8LWg0PDFobDALQCA8HUAoPBBGAAfAC",
        "AR8ODw5QCw8FEAMPDVAB4AILLwwH/wMNwAMPDhAJCzo7DA0ObwwB4AMPDjAMDwUBCCADDw4BEAYPDvAEBg8JMAsPBTAFDw0gCQ8J8AMBHwTxAAQf",
        "AeAGDwpADQ8DIAsPDQFABA8O8AEMDwVAAh8gDQ8DcAMPDvACCA8NQAEfAfAJAQ0cWywGEAscaxwNArAFAwIBIAMPC0AJHwJACA8I4AEPDjANDwIM",
        "DSwfrA0OBPAECg8EUAkPBfAICA8HUAoPBPAOAR8CCA0EHi0fBRADH14M8AAJDwsMHwMB8AABAsACDw7wAAECBAYJDATwAAMPDjAMDwYMDwUQCA8J",
        "IAEfA/ADBQ8KMAsPBhUQCw8FIAQPDvADAf8GAeAGDwpADQ8DEAYfA1AEDw7wAQwPBUACHyAMDwRwAw8O8AICDw4CMAIfAvAzDj8eDQ8OCQcGBAIB",
        "DQ8HQAcPB+ABDw4wDQ8CDf8DBLABAgFACg8EUAkPBUABAgGwBQ4NDA4PDVwODw3MDQ4F0AEfAQABBG8FEAN/DPAACQ8HAAUNAvAQAR8AAwEgCgsC",
        "EAMIASAEDAcwAgXAAw8OMAwPBQwPDgEADg8CMAwPB/ADBB8+HwoPDhEPDkAODwPwAgH/BgHgBo8DEAcPB2AEDw7wAQwPBUACHyALDwVwAw8O8AME",
        "UAEUAfAyAU0OjwYHDwxABw8H4AF/AhEgBw8HoBGwBP8KBLAF/w4F0AEfARARMAsPBRADDw1QAfAACQ8HQAHAEeABHwQODQIQCw8CEAsPDQQQBA8I",
        "IAgfA7ADDw4wDA8FAx8JBQ8LQAkPCvADA38HDQ8JBQ8KQAsPB/ACAR8D8AADHwHgBh9NHwMgAnAEDw7wAQwPBUACHyALDwZwAw8O8AAEHfwCHfAF",
        "CQ38AA0I8AgEDwwFBgcJCwUCHwEwBw8H4AEfPR8CQAYPCfAJAwwLSg0PC1oNDwxKCwwEsBHwDBHQAR8BcAsPBRADDw3wBwkPB0DvCPAAHwEGHgMA",
        "Cw8RCwMFDQ8HAAMPCAACDA8MBcADDw4wDA8FAAcfDA8FQAYPDfADAw8NUAEEHwwPBkAIDwrwAgEfA/AAAx8B4AYPCkANDwOwBA8O8AEMnyAKDwdw",
        "Aw8O8AAD/wUO8AUJ/wII8AgDDwtgDQ8EMAcPB+ABDw4wDQ8CQAQPCvARCg8EUAkPBfAyAR8BcAsPBRADDw3wBwkPB0AfDJsODwfwAB8BAAINDgIK",
        "DwQNDwYAAQkPCAMPCAMODQXgAw8OMAwPBRAMLwFABB/wAwIPDXAJLwFABA8N8AIBHwPwAAMfAeAGDwpADQ8DEZAEDw4QEcAMDw5NDh8gCg+eDw7w",
        "AAMPDfABAw8N8AUJDwfQCQ8H8AgDDwtgCw8FMAcPB+ABDw4wDQ8CAA4MGwwPDosMHeAhIAoPBFAJDwUwEfACAwv6AxsF8AIBHwFwCw8FEAMPDfAH",
        "CQ8HQB+gCQ8H8AAfARABHAofCwIwBg8IDwkOCwHwAAMPDjAMDwUQBB8LUAIfAfACAg8OcAIfDFACH/ACAR8D8AADHwHgBg8KQA0PAwb/AgSwDA8F",
        "QAIfIAq/DvAAAw8N8AEDDw3wBQkPB9AJDwfwAQIPXQ8OLQ4PCgAJDwYwBw8H4AEPDjANDwIA/wIO4AX/BgbwAgL/BgbgAgEAAR8BAAFQCw8FEAMP",
        "DfADAgEQCQ8HEBEAH6AJDwfwAB8hAAENHwYQAQACAQAFLwoQEdADDw4wDA8FIAwPCFABHwPwAgIPDoAKDwlgHwLwAQEfA/AAAx8B4AYPCkANDwMG",
        "/wIEsAwPBUACHyAKDwdwAw8O8AADDw3wAQMPDfAFCQ8H0AkPB/ABBt8KAAgPDj0ODw4dDgigAQ8OMA0PAgACAQAEASAREAkPCRABAuAEDw35Ag0P",
        "BfACAg8N8AIKDwXQAX8LAUALDwUQAw8NQCGQAp8EAB+gCQ8H8AAfAQufAa8M0AMPDjAMDwUgBg8NYB8EAAECsAIBAAIPDlABAgADDw1gDg8EAAHg",
        "AR8D8AADHwHgBg8KQA0PAwECAYAEDw4QAQIBsAwPBUACHyAKDwdwAw8O8AADH/0CDw3wBQkPDdsNDwfwAQEIDw4BEAMPCyABEgAHvwigAQ8OMA0P",
        "AiABHgEQCQ4EAAEODwPwAgQPC/ACCQ8F8AICDw3wAgoPBdABDi0fHQsJHy4fBRADjwaQAh8ODQ4PDg0eBADvB/AAHwEHCSgNDwkIGQEIJwkPCycI",
        "B9ADDw4wDA8FIAHvAZACzw4QDc8D0AEfA/AAAx8B4AYPCkANDwOwBA8O8AEMDwVAAh8gCg8HcAMPDvAAA/8FDfAFCf8CB/ADDA8GEAQPDGAHDwiA",
        "EaABDw4wDQ8CIAcPCRABDg8BEAYPDPACBA8L8AIJDwXwAgIPDvoCDQ8F8AIBHwEQCW8FEAOPBqABIAkPB0Afqw0PB/AAHwFADA8CcAQPCfADAw8O",
        "MAwPBTAK3wGQAg8eLR4tLhAIH30eDwPQAR8D8AADHwHgBg8KQA0PA7AEDw7wAQwPBUACHyAKDwdwAw8O8AADDw3wAQMPDfAFCQ8H0AkPB/ADBQ8N",
        "EAUPDWAHDwjwBgEPDjANDwIQAh4CEAcPCjANDwXwAQT/BgXwAgL/BgXwAgEfARARMAsPBRADDw1QEeAJDwdAH6AJDwfwAB8CQAUGAXACBwTwAwMP",
        "DjAMDwUwBg8NoAKwAUAIDQRgAw8N8AoBHwPwAAMfAeAGDwpADQ8EsAQPDvABDA8FQAIfIAoPB3ADDw7wAAMPDfABAw8N8AUJDwfQCQ8H8AQNDwQQ",
        "EWAHDwjwBgEPDjANDwIQCQ8HEAEODwIwBw8N8AEEDw34Ag0PBfACAg8N8AIKDwXwAgEfAXAMDwUQBA8N8AcJDwdAH6AJDwfwAB8N/AcNDgKwBB8w",
        "DA8FMAIfAvANDQ8IcA4PAvAJAR8E8QAEHwHgBx9OHwSwBA8O8AEMH14fIAoPB3ADDw7wAAMPDfABAw8N8AUJDwfQCQ8H8AABAgEACA8KYAESAAcP",
        "CgHwBQEPDjANDwIgBSABGEABDg8F8AAEDwvwAgkPBfACAg8N8AIKDwXwAgIfAXAMDwUQBA8N8AcJDwdAH6wODwfgAf8MArADGQEgDA8FQA0PBvAM",
        "Ah8DcAsPBvAJAf8GAeAHjwSwBA8O8AENnyALvw7wAAMf/QEODw3wBQkPDt0ODwfwAAXvCAAILw4MCQYB8AACfwIACg4dHAsKCQgFAwEQBwYB8AAE",
        "DwvwAgkPBfACAg8N8AIKDwXwAgIfAXAMDwUQBA8O8AcKDwdA7wjwAAIBkAMPDgKQAQLwBAwPBUAKDwnwDAkPDIAIDwrwCQP/BgLgEWABwAUPDvAB",
        "AYACIAsPrg/wAAT/BQ7wBQr/AgjwAAUOHQwNH0wdDggABgoLDU8LBwLAAx49HgMCDr8ODAoHBPAABP8GBvACAv8GBvACAx8CcA0PBhAFDw7wBwsP",
        "CEABwBHwDAsPB/ARDQ8GQAgPDfALAR8EgAUPDvAKAfAEAfAXBh/wDwHwDQEC8AMBAvAFEfAAEfAFAh8C0AMGCz8F8AsRAgMEBQYICgwOLwTgBAwL",
        "+gIbBfACAwz7BAwG8AIDGwJwCQoFEAQZ8AcHCQbwIAELDfASGgVABg8OAfAKAgkLkAMNCwHwRgMXAfCCDA8K8AEBBg0K8BcDBwTwtAHwGhHw/5AD",
        "AvD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8GkLDQfwBAEeAvAnAfAbAdAh8AcB",
        "8AcEAvAoCh8ODAXgAwjwAwgODw4MBfAdBxsMCwoF8AoLDx4LAxAFDQkFAdAHCfAwAQkMDk8ODQsHAfADAgZgBAoNDk8ODQoG8AUDYAIJDA4/Dg0M",
        "CgXwBwwPBzACAdACHwHABFABCQ0OXw4NCgbwBAYIAAEJAzABCQwdLh0MCQRAA9AOLw4JcAUOTw4J8AIGLw4LARABDAawBQ4fB8AGHw4MBBAJBWAI",
        "Dw2ACrAOT0ACDARQBh8FEAMHA8AMTwFgBgsNDl8ODQwIAfAGDV8D8AlPDQABDS8OCQOQAgsfBbAFDh8OCwIQAgHwAQECAfAEDL8L8AIBDA8NBTAF",
        "zwnwAgEKDwRAAQ6/B0ALBuALDwYwDv8CAbAJDwlACi8OLR4/CDAGCwKgAw8OAQoPDTALvwQgAw8KAaACXwVgCH8G8AEKTwkAAQsfDQWAB08CsAk/",
        "DAAIDw1gBg8McAcPCwGQAwEAAx8CMAsfCQEgCB8HEAYvArAEAgEDHwNQCN8M8AUBAwIBAAEMDwXwCQIBAAQfEAQHCw4vDANgBg4fCwKwCE8KEA7/",
        "BAfwBB8LBQMiAwQGCx8E8AEDDC8KAhAKDw0FAgEgAQIECh8C8AILDw0BMAMfBgIBEBECBAoPDjADHwTQCw8GMA4P7h/ABh8FMAwPBnACCQ8OIAEO",
        "DwewDQ8HAg4PByANDwcCMAECBAwPCyALDw2wAQMBAAENDwhgFgQCAQABDA8J8AECARAIDwsQBAsvCwJQBR8JAgwPCbACAQAEDw4ABB8GUAYPDGAB",
        "Dg8M4B8CMAgvDgYABA8OBRAEPwnwAA4PA1ALDwkCcAEEDg8E8AoKDwbwDAEfQAEFCy8KASACCx8OBtACARAIDwwQDg9+H24fB/ADAR8DgAwPCPAD",
        "BAwfDgUACw8HkAwPB/ACAg4PBzADDw6AAR8CIAkPDOALDwYwDQ8DwAIf0AgPDgEgDA8EgAEfAhAJDwzABw8NAAYfAhANDwNwBA8OEAUfBPABCw8I",
        "0AoPCfAFBQ8LMAIKHw4FMAIODwkQBA8O4AMPDhAKDwxQBQ8LYAYfBOAfAjAFHw4fCwIFAhABDQ8MAw8O8AAODwNQDA8DoAkPB/AKCg8G8AwBH3AD",
        "Cx8NAwEILwoC8AMFDwwQAXAFDwtwEaACBVABHwOACA8L8AUFDh8JDA8HkAgPCvADBw8OASADDw6QDQ8EEAIfBeALDwYwDQ8DEAGQAh/gDA8HIAwP",
        "BFAFIA0MAgAEDw4CwAEODwQACw8JEA0PAzADBxABHxENDwnwAgsPCNAKDwnwBQUPC1AEDB8JIAsPDDAODwPQAw8OEAMfAkAFDwtgDA8L8AAfAjAF",
        "Dw0CCi8HIAcPDgIADA8D4A4PA1AMDwKgBg8KoAMODbwODw2sDQ4E0AEfkAUOHw0fDQTwBQUPDKAFDwvwBAYeAUABHwOABQ8NMAME8AABCj8HkAUP",
        "DTAB4A0PBiADDw6QCw8GEAkPC/AACw8GMA0PAwILCpACH+AEDw4BEAwPBDABCw8IEAIQAg4PBeAJDwgABB8BAA0PAyABDQ8GEAoEAAoPDQHwAgsP",
        "CNAKDwnwBQUPC3AJHwsBBA8OAjALDwXQAw8OIA0PBkAFDwtQAh8E8AAfAjAFDw0QBAwfCAABDg8HEAkPBuAODwNQDA8CoAUPDKAD/w4E0AEfoAUv",
        "DgfwBwUPDKAFDwvwBAUfB0ABHwOAAx8wCA8KoAUGMAUOHwiQAw8OMAgNBMAHDwwgAw8OkAgGAQADHwPwAAsPBjANDwMFHwaAAh/wAAwPBhANDwQg",
        "BA0PDAIwAQ0PCPAABQ8MEAwPBwANDwQgCQ8OATAGDw4C8AMLDwjQCg8J8AUFDwuABQ4PDA0PCEAHA+ADDw4gCA8KQAUPC1AHDw7wAR8CMAUPDTAH",
        "DwkABg8OARAHDwjgDg8DUAwPAiALDQRABA0GsAHACg8GsBHQAR+AAws/DgLwBwUPDKAFDwvwBQsPDkABHwOAAh8CIA0PC5AIDw1AAg0fB4ACHwEg",
        "DA8KwAEODwIQBA8OUAQCUAwPCPABCw8GMA0PAwAIHwNACwUAAh/wAAYOBhAODwUAAgofCFADDArwAQEfEAcPDAAODwQQBx8DMAQfBfAECw8I0AoP",
        "CfAFBQ8LkAMOLwHwBgMPDiAEDw1ABQ8LUAsPCPABHwIwBQ8NQAMHAAsPCSAGCwHgDg8DUAwPAiALDwMAChwJAvAMCg8G8AwBH2AECy8JAgsPDAHw",
        "BgUPDKAFDwvwBQQfBTABHwOAAR8DEAIfBZADHwVACy8JcAEfAhACHwXQCg8HEAQPDkAFDwwBMAgPDQHwAQsPBjANDwMQCg8NASAFHxIfwAEJABEg",
        "FQIACQ8LA/AMDQ8DAAIIAQAKCwQABR8EQAEJB/AFCw8I0AoPCfAFBQ8LoAIODw3wBwMPDiABHwEwBQ8LQAEfBPABHwIwBQ8NYAEfBCAB8AEODwNQ",
        "DA8CIAsPAwE/COADDKsODwybDPABAR9ABAwfDgkCEAEODwjwBgUPDDACAUAFDwtQAQLQDQ8KMAEfA4ABDw0DEAcfAaALDwtACw8MHwlgAQgCIAcP",
        "DuAGDgcQBR8wBx8LASABDg8D8AILDwYwDQ8DIAwPCRABDQ8JAAIfsAEODwWQAxAGCgFQBw0OB+AKDwYAA2ABCgSgAvACCw8I0AoPCfAFBQ8LoAEv",
        "CPAGAw8OMA0PBDAFDwtABB8B8AEfAjAFDw1gBA8O8AYODwNQDA8CIAsPAwECAAQPDOAE/wrwAQEfQAMfCQFABR8C8AUFDwwwDv8AC9AHDw4wAR8D",
        "kAQwDQ8KsAQfATALDwcGHwmwDA8J4AEwAxgBAAILHwhQAQTwAwsPBjANDwMgAh8DAAkPDQEAAh/ACg8MsAIODwwBMAs/A9AIDwgGDwwDIAQvDgoB",
        "cAkOArACMAsPCNAKDwnwAQYCEAUPC6AFDw4fBfACBhADDw4wCw8GMAUPC0AHDwzAAQoGAQAfAjAFDw1gCA8L8AECCwQQDg8DUAwPAiALDwMgAQ8O",
        "4BGgCg8GgAECwAQMBwIBH1AJDwpgCw8J8AUFDwwwDg9eH14PC9ACHwMgAR8D0AQfBMAODwYwCw8HAAYfB5ADHwPwCAYODw4F8AwLDwYwDQ8DMAcP",
        "DAQfBBACH8ADHwMQAgFgAQQNDw0CEAoPDgUGDwnQBg8KBw4PDgYQBw8dHwhQAQsfBqACDwwIBAELDwjQCg8J8AABHwsEBQ8LoAkPCQgPDgHwAAMP",
        "DgkGDw4wCQ8IMAUPC0AJDwnABR8OCB8CMAUPDWALDwjwAQYfDQcODwNQDA8CIAsPAzAOD/AMCg8G8AgHLw0fUAEODwNQBA8OAfAADQsGAgUPDDAB",
        "UAUPC2AB4A0PByABHwPQCg8N0AkPCzALDwcQBx8FgAkPDPAJBQ8KAfANCw8GMA0PA0ANDw4PCCACH9AMDwcQCY8GAgwPDQEFDw4DEB7QBA8LAAEJ",
        "HwhABw8JQAIMDw4FsAVPDg8I0AoPCfAAAw0vDg8LoA0PBQAMDwrwAAUOPw4BIAgPCjAFDwtADA8GwAUMTwUwBQ8NYA4PBfABBQtPBwEQCwkDDA8C",
        "IAsPAzANDwHwAAY7KhkIDQ8JBQQCAfAEBAkMPw0HAjAHDwtgDQ8G4AI/Dg8MoAYPDPAHCQ8MIAEfA8ABHwfQBB8BIAsPByAJDw4DYAEODwbwCgLw",
        "DwsPBjANDwNABR8MMAIf0AcPCxAIDwxKDA8GAAEMDwwODwUgCw8CwAMPDCAEDg8JMAYPCTAHHwwCwAIGCAoOPwwHAqAKDwnwAgMIDh8OBwFwAR8C",
        "AAMfBPABAwgNHw4IAgAGDwswBQ8LQA4PA+ABBgwvDAQQBQ8NUAEfAvADAQYMLw4IAk8GARALDwMwDA8C8AAL/wEODQsIBgTwAQEGTwcgAQ4PA1AI",
        "DwrgAQUICw4vCwUBcAYPDPAHBR8BEAEfA8AHDw4B4A4PBCALDwcwCw8NAVAHDw3wAgv+BA8CwAEJChALDwYwDQ8DQAUfBjACH9ADDw4QCA8FQAcP",
        "BhABDB8KMAgNAsACDw0wAw4PByAGDwkgCw8OB/AEAwxPDAWACg8J8AUILw4HAVADDw0gCA8M8AMDTxUPDDAFDwswAR8B8AJPCwAFDw1QAw8O8AcO",
        "Dw0fCAcKDS8OCgYMDwMwDA8D8AATEjMkBQYHCAkKDA0/CfACAR8ECQ4JMAgPClAFDw0wAeAHPw4DYAcPDfAHAR8EEAEfA7ABDg8I8AALDwggCw8H",
        "MAENDwtAAQ4PBfACCv8FAdAeEAsPBjANDwMwAw4fCzACH+AfAQAIDwVABw8GIAMfBzADAdABDw5AAwkBIAYPCSADCgLwBgsPCAUJDg8KgAoPCfAF",
        "BQ8NCh8KUAYPCyABHwbwAgMPDgEHDgYEDwwwBQ8LMAIPDvADHwMHDQ8ABQ8NUAUPDEAR8AAODwMECwcgDA8MTwgCIAsPA/AUAwYI8AMBHyALDz4f",
        "bh8uDwvgBQ8MBAoOBAACAcAR8AANDwcQAR8DsAcfAvAABw8LIAsPB0ADHwYwCA8M8AMJDwnwAAMf4AsPAgALDwYwDQ8DIAENDwofAiACH+ANDwMA",
        "CA8FQAcPBiAJHw4C8AQfIAcKWQwPDVkKC/AECw8IIAUGgAoPCfAFBQ8LAAMLClAIDwkwCg4G8AIDDw4QAQIDDw0wBQ8LMAQPDfADHwIQBgAF/wEH",
        "8AAODwMQASAMDwIBBgoOLw0IAwsPBPABBgr5AwfwAwEfIAn/BAvgBQ8MECH/AATwAAoPCRABHwOgAQ4PCPABBA8OIAsPB1AHHwMQAh8E8AMJDwnw",
        "AAMf4AcPBgALDwYwDQ8DIAsPDAEKDwcgAh/gCw8EAAmPBiAODwgPDPAEHwEQCf8BDvAECw8I0AoPCfAFBQ8LIAJQCQ8HMAIB8AMDDw4wAw8OMAUP",
        "CzAFDwvwAx8CMAUfXQ4PDk0OB/AADg8DUAwPAiALDwoNTwTwAQn/BArwAwEfIAIBMAMPDqABAuAFDwxAH70fA/AACA8MEAEfA6AJDw4B8AECHwIQ",
        "Cw8HYAwPDBAGDwvwBAkPCfAAAx/gBA8JAAsPBjANDwMQCA8OAgAGDwsgAh/gCg8GAAeKBRAEDwsADA8F8AMODwEQCQ8HwAEPDvAECw8I0AoPCfAF",
        "BQ8LMAYIBgMCAAsPBfAJAw8OMAIPDjAFDwswBg8K8AMfAjAFDw1QCg8I8AcODwMgCBAMDwMgCw8DAAIHCx8F8AEIDwfwAAYPCfADAR8wETANDwXw",
        "CwUPDEAfAqAODwLwAAQIAxABHwOgAwsH8AMKBgEQCw8HYAMfBhACA/AECQ8J8AADH+ACDwsACw8GAAEQDQ8DAAQfBBABHwEQAh/gCQ8G0AkPBwAE",
        "DwzwAw4PAhAJDwfAAQ8O8AQLDwjQCg8J8AUFDwswCW8LCAYFAwHwBAMPDjACDw4wBQ8LMAcPCfADHwIwBQ8NUAsPB/AHDg8DEAsPCAANDwMgCw8D",
        "MAEHBPABCA8H8AAGDwnwAwEfMB8CIAgPC3ABHgHgBQ8MQB8CoA4PAvAFAh8D8BYLDwdwCA8OAfAHCQ8J8AADH/AADwwACw8GAAoNAA0PBAAFDwYw",
        "Cw8FEAIfAdAIDwfQDA8DEAsPBPACDg8CEAkPC8gJDw7wBAsPCNAKDwnwBQUPCzAGCgsNDp8NCwoH4AMPDjACHzAFDwswCA8I8AMfAjAFDw1QDA8G",
        "8AcODwMQBh8CBwgDIAsPA/AICA8M+QALDwrwAwEfMA4PAiADHwFgAR/wAAUPDEAfAqAODwLwBQIfBPAWDA8HcAENDwnwBwkPCfAAAx/wAA0OAAsP",
        "BgAOCwAODwQQAkAIDwkQAx8B0AgPBwYMiwwEAR8gBg8L8AIODwIQCf8BDuACASALDwgQAQIBgAoPCfABAgEQBQ8LEAECQAEfFwkKDA4/CrABEAMP",
        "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",
        "DwsgDQ8DAAEODwRABQ4PDgPwAwUPDKAFDw3wCQUPDXAGHwZADg8C8AIGDwkgCg8HIAMPCQEAAg0PCxADHwjwAwwPBVALDwZgHwPwAQsPB2AHDwpw",
        "Bw8J8AMHDwhQCQ8HkAcPCfAKBR/wDQoPDQEgAQUJHweABw8M0AEfBYACDA8OCx8J8AUFDwwgCg8FMAENDwgQBg8KQAUPC/ABBh8IkAsPCPAKDA8F",
        "AAMRQAMPDFABAgMBoAYfDQEQBA8LMARgBQ4fBvABAQ4PBBANDwMACg8IYAMNDw4E8AIFDwygBQ8N8AkFDw1gBB8IUA4PAvACBg8JIAUPCyAJHw4F",
        "AAIODwYADA8K8AQMDwVQCw8GYB8D8AELDwdgBw8KcAcPCeAICwUABw8IUAnfCfAKBR/wDQENDwlAAx8BgAQPDuALDwhwAw0PCwIABQ4PCwHwAwIf",
        "ARAKDwUwBg8MIAYPCkAGDwnwAgkfAoALDwjwCgkPCAD/BASwBA4PDAEABA8LIAcPBWABDB8I8AEGCAEQDQ8DAAIJgAINDw4D8AEFDwygBQ8N8AkF",
        "Dw1QBB8JYA4PAvACBg8JIAMPDiADPwoBBA8OCQ8OAfAEDA8FUAsPBmAfA/ABCw8HYAcPCnAHDwngCg8FAAcPGA8NBhAJDwyaDA8J8AoFH/AOAx8D",
        "MAkPCpACHwHQBw8LYAIODwkwAg0PDAHwAw4PAxAKDwUgAw8OAiAGDwpACQ8H8AMNDwiACw8I8AoIDwkADw5tH20ODwTAAw4PCQAEDwsQCA8OBXAB",
        "Ch8I4BEwDQ8DMAJwAg0PDgPwAAUPDKAFDw3wCQUPDUABDQ8JcA4PAvACBg8JMB8gAR8DDA8JAAkvBfAFDA8FUAsPBmAfA/ABCw8HYAcPCnAHDwng",
        "CQ8FAAcPCAofDRAJDweQBw8J8AoFH/APCA8MIAEODwOQAR8D0AQPDlABDA8KUAINDwsB8AIMDwUQCg8FIAQMBTAGDwpADQ8E8AMGDw2ACw8I8AoG",
        "DwqAAw8M8AgDDg8UDwsACg8NA6AJHwnQCb8OgAINDw4C4AUPDKAFDw3wCQUPDVABBoAODwLwAgYPCTAODyABHxAICQABDg8K8AALBzAMDwVQCw8G",
        "YB8D8AELD44fjg8K4AkPBQAHDwgRDw4QCQ8HkAcPCfAKBR/wEA0PBxAIDwuwDg8F0AIfAUAJDwwBYAINDwvwAgoPBxAKDwVQERAGDwowBQ8M8AQB",
        "Dg8DcAsPCPAKBQ8MgAMPDPAJBA8NBA8cDwsBwAkfCMAIDwyJDw2QAg0PDQLQBQ8MoAUPDfAJBQ8NAAUO3R8tDgjQBg8JMA4PARABHyABAAEODwrg",
        "Bh8IIAwPBVALDwZgHwPwAQz/BgvgCQ8FAAcPCBAeEAkPDJoMDwnwCgUf8BAEDw4CAAkPBbAMDwbgHwMABw0cHw2MDR8J8AEIDwkQCp8DAAYPCjAN",
        "DwbwBQsPCHALDwjwCgQPDYADDwzwCggPCS8H8AAMDgPACA8HcAEPDaADDg8G0AUPDKAFDw3wCQUPDQAF/wUJ0AYPCTANDwEQAR9ABS8C0AINHwkQ",
        "DA8FUAsPBmAfA/ABEXAHDwqQAeAJDwUABw8IEB4QCd8JsAECAaAFH7ABAgHwAgoPChACwAsPB+ANDwQAB/8BDgTwAQYPChAKDwxbDg8DAAYPCiAI",
        "DwvwBggPC3ALDwjwBAFAAx8QCg1MDQ8OXA0L8AMMHw0DUAEMBnAS0AgPB3ABDw0QGAFgBgWwARAFDwwwAhEwBQ8NUAECAcABEAUPDQABAgHADg8C",
        "EAEC0AYPCTAOb0ALDwsPCOABCx8IAAwPBVALDwZgHwPwCwcPCvAKCQ8FAAcPCBAeEAkPB5AHDwmwA/8OA/ACAh8E4AoPCOAMDwYAEfAAAfACBQ8M",
        "EAoPBVALDwMABg8KEAYPDgLwBgUPDXALDwjwBAx/AQAK/wALwAFAAx8LYAkfDAPwBggPDYsPDQADHw0F8AMBDQUABQ8MMA7/AQOwAg4DAAQPDfAB",
        "Dg8C4AkGAAYPCTAOHRwdDgEgAg8NAw8N8AEIHwYMDwVQCw8GYB8D8AQCAUAHDwpQAQLwAgkPBQAHDwgQHhAJDweQBw8JsAP/DgPwAwgPDOAJDwng",
        "Cw8H8BYEDw0QCg8FUAsPAwAGDwoABw8OA/AHAw8OcAsPCPAECQ8OTQ4CAAoPBTADDwxABQ8KwAkPTi9ODwUEDC8KAfAECb8OAAEHDh8JAfABCR8F",
        "BA8MMA4PXh9eHwOwCw8OAwQPDfABDg8C0AMfBwYPCfAABg8IAAwPAvABCB8ODwVQCw8GYB8D8AQO/wAO8AIJDwUABw8IEB4QCQ8HkAcPCbABAwKh",
        "Bh+xAgMBsBYFBAIBAAEODwbQCA8K4AoPCPABAfAEAw8OEAoPBVALDwMABg8KAAgPC/AAAgMCQQMfcQsPCEESA7AHDwlwCg8FMAMPDEAFDwrACe8F",
        "EAQMHw4D8AMBsAEgAQofDQLwAAEMHwcPDDABUAUPDWABwAMODw0FDw0QCg7NHy0PAaAGHwsPCfAACQ8CAAgPB/ACCP8GA/AEDQ8MuwwPDfACCQ8F",
        "AAcPCBAeEAnfCfAKBR8wAQbwBW8eDw4BwAcPC+AJDwlAAr/wBAIPDhAKnwMABg8KEAsPBeAH/wwOsAUPC3AKDwUwAw8MQAUPCsARQAQPC0ARMAUN",
        "HwbwFQUODw4D8AABCy8MoAUPDfAGAgwPDg8NEAr/BAGwBC8JEAidCQEADA0QBQ8L8AMIH24ffh8E8AQNDwOwAw8N8AIJDwUABw8IEB4QCSx7LAnw",
        "BAkKAiAFHyADDg8F8AMCDR8NDA1PB8AGDwzgCA8JQAIfex/wBAIfEAoPDFoODwMABg8KEAIeAdAH/wwOsAMPDXAKDwUwAw8MQAUPCvAEBQ8LsAEK",
        "HwnQAw4N3A0OAiADDg8OBPABCh8MoAUPDfAHAQsfDRAR8AEBAtAGHwkQCJ8MDQYPChABDw3wBAsPClAMDwZwAfAFDQ8DsAMPDfACCQ8FAAcPCBAe",
        "8BUBDg8IIAUfMAsPDgHwBAwPCiABAggPDgGwBg8N4AgPCkABH2ACDw7wBAEfEAoPBVALDwMABg8KIAcPCtAhQAEfAmALDwhQAQKwAR9wCv8ACvAE",
        "BQ8MEBGQBx8LwAP/AgIwAgwfBPAAAQwPDaAFDw3wCAEMDw7wFggPDgEAEXABBg8ODwcgDg8B8AMBDQ8GQAwPBvAIARQgDQ8DsAMPDRABFcAJDwUA",
        "Bw8IEB4ABAYEAAFgAQIABAYE8AIFHwIgBR8wAg4PCPAEAx8CQA4PB7AFDw3gBw8KQAEfYAIPDvAFHwEACg8FUAsPAwAGDwowDQ8E8AUBHwJgCw8I",
        "8AUfAWAKDww6Cw8OSgwPCvAADQkBAAETAAQOCKAFHwsBsAIBQAIODwVQAlABCw8OBPAAAg4PCJAFDw3wCQIODwkwCtsMA/ABDA8JwA0fBSAMDwTw",
        "BAMPDgIwDA8H8AgCHwEQDQ8NvA0PDRACH8AJDwUABw8IEB4ACg8IA58CCQ8J8AILDwswBR9ABw8OAvAECg8JQAcPDgGgBA8O4AcPC0ABH2ACDw7w",
        "BR8BAAoPBVALDwMABg8KMAUPDPAFAR8CYAsPCPAFDg9dBAAKDwUwAw8MQAUPCuADDw0gGBEODwKgBR8J8AMKDwrgAQsPDgTwAAUfA4AFDw3wCgQf",
        "BSAM7wPwAQMfAgABgAEFHwQgCg8G8AUJDwswDg8I8AgBHwEQDv8ADhACH8AJDwUABw8IEB4ACQ8HAgtqCwwCCA8I8AEDHwUwBR9AAQ0PCfAEAh8C",
        "MAIfB6AEDw7gBw8OXR99H10OAsAfAQAKnwMABg8KQAwPBfAEAR8CYAsPCPAFDW8EAAoPBTADDwxABQ8K4AgPCCANDwEABg8KIAIBYAcLAcACC0oO",
        "C1oHgAENDwbwAQkPDIAFDw3wCwgPDSALDwSgDg8C8AIJDwoADp8ADQ8DIAgPB/AFAQ4PBfAOAR8BEAIB4AIQAh/ACQ8FAAcPCBAeAAkPB7AIDwjw",
        "AQoPDUAFH1AGDw4B8AQKDwlACg8JoAMf4Af/CwLAHwIACTsMDSsMAwAGDw5NDg8N8AQBHwJgCw8I8AUCQAwPBAAKDwUwAw8MQAUPCtABDg8CEAIP",
        "DCANDwMQDA0E8AYC3wgABAgBUAME8AIBDg8HEVAFDw1gAQIBsBIgAQ4PBhALDwSgDg8C0AIgAh8DDQ8bDQ8NGx8ABw8HIAcPCMACAWAGDw0B4AEC",
        "sAEfAfAGAh/ACQ8FAAcPCBAeAAkPB7AIDwjwAAMfBUAFH1ABDg8H8AQEDw4BMBOwAx/gBw8LQAEfYAIPDlAC0B8CQAEMDgNAB48J8AQBHwJgCw8I",
        "8AsMDwQACg8NPA0PDkwNDwvQCA8KIAgPCCAHDwoABS8KAfAEAQ8OkAcPCAENDw4G8AQDAjAIDAMJ/wMHsAsOAyAJDwYQCw8EoA4PAsAEDwYgCAUA",
        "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",
        "CgYPDvANGgZgCA8K8BcDHwPwCQ0PC6AMDwWQAw8OsAoPDFAHHwVgCQ8H8AQD/woC8AQBBQovDgfwDAH/AggwBQ8O0AEODwSgBA8O8AgEHwkAAQwP",
        "DQXwDwH/DgOQCR8JEBIBcAsPCIABAvAUBQ8O8AIODwnwAwIODwfgBRoBYAYPDvANHwdgCA8KIAQOLw4LAvAMAx8DoAHABh8BAAFwDA8FoB8CoAMf",
        "AlAJDw1gCQ8H8AQDHwJwBw8NgAIfAvAHAggOHw0E8AoBH1ALDwZABw8IMAEfA9AKDwmgBA8O8AkEDg8dDw0CMALwCwH/DgOgCh8HsAsPCPAfAR8D",
        "8AEODwXwBAoPCuAHHwFgBg8OIAYdDh8NBvACDg8HYAgPCiAIXwrQAQoJoAMfA6ALCQGwDg8FAAkODAkHBgQCAAwPBaAdArANDwdQAQ4PBVAJDwfw",
        "BAMfAnAHDw2AAh8C8AkBBw4fB/AJAR9QCw8GQAcPCEANDwXQBQ8NoAQPDvAKAw0fDgJAHAQwBwVQCQOwAwGgBx+wAQIBsAsfA6ALDwjwBgMKBPAH",
        "DQ8F8AEODwTwBAcPDeAGH3AGDw4gCm8D8AENDwZgCA8KIBQCEQoPDNAKHwSQAx8DkAIfB7AKDwoACp8LCAYEAmAC0AgPC2AIDwlQCQ8H8AQDHwJw",
        "Bw8NgAIfAvALAg0fCvAIAR9QCw8GQAcPCEALDwfQAR8RAgFgBA8OkAEC8AALDwdAAh8FMA4PBzAEHwPwCAcf8AsBDQ8MoAsPCPAGBx8NCAPwBAsP",
        "CPABDg8E8AQFH+AFH3AGDw4gBwUDEgQfBvABDQ8GYAgPCnAGDwzQAg4PDZADHwOQBx8CsAUPDQARAwQGCAoLDX8ODAoIBwYFAsAEDw5gBQ8MUAkP",
        "B1ABwAIfAnAHDw2AAh8C8AsIPwvwBwEfUAsPBkAHDwhACQ8I4AwPBAX/CPAACg8HQAYPDgEgBB8CMAoPDfAJBx/wDAMfB5ALDwjwBggOPwwHAfAB",
        "CQ8K8AEODwTwBAQfAtAFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDOAFHwaAAx8DkAwPC8ACHwGADA8HBQcJCwwOXwXAAR8CBA9OH24PXg8KwAIfAnAH",
        "Dw2AAh8C8AkBCh8KBR8K8AYBH1ALDwZABw8JQAcPCuAKDwYFDx5dDh+NHg/wAAoPB0ALDwowCg8LMAIfBvAJBx/wDQcfAoALDwjwCAMHDD8KA+AH",
        "DwzwAQ4PBPAEAg4IAdAFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAACw8NgAMfA4ACHwXQDg8EgAwPBVABAwQHCQwE0A4PFP8HCsACHwJwBw8NgAIf",
        "AvAIAgwfCBAEHwnwBQIfAUALDwZABw8KQAYPC+AIDwiQBA8OoAHwAAoPBzACHwQgAQ4PBTAIDw4B8AkHH/AODA8LgAsPCPALBU8MBsAFDw7wAQ4P",
        "BPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAAMfBnADHwOACA8N4AwPBgALCAYEAiAMDwXwCwsPBhFAHwJACQ8HQAECwAIfAnAHDw2AAh8C4AkC",
        "UAUODw4EMAUfBfAFElALDwZAAgQDQAUPDeAHDwmQBA8O8AwKDwcwBw8NMAYPDjABDg8H8AoHH/AOBB8EcAsPCPALBA8OAggOHwawAx8B8AAODwTw",
        "FgUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AEKDwxwAx8DgA4PCOAKDwgAXw0LDg8IBALwCQkPCGAODwNACQ8H8AQCHwJwBw8NgAIfAtAHHwkBEAEJ",
        "HwsCUAgPDgPwDAsNBsAEDw7gBg8LkAQPDvAMCg8HMA0PBzANDwcwBw8OAfAKBx/wDwsPC3ALDwjwCwQPDiAGDAawAh8C8AAODwTwFgUfcAYPDoAN",
        "DwfwAQ0PBmAIDwpwBg8M8AEEHwNgAx8DcAUfAuAIDwoABQYHCQsNfw0MCggGBQMC8AAIDwlgDg8DQAkPB/AEAh8CcAcPDYACHwLQBw4fDQQAAQoP",
        "B4AMDwzwBgHwBQMfAdAFDwyQBA8O8AwKDwcgBA8OASAEHwEgAQ4PB/ALBx/wDwQfA2ALDwjwCwQPDkABsAEfBPAADg8E8BYFH3AGDw6ADQ8H8AEN",
        "DwZgCA8KcAYPDPACDQ8IYAMfA3AMDwvwAAcPC3ABDQ8KCQsNbwnwAAYPC2AODwRACQ8H8AQCHwJwBw8NgAIfAuABCA4fCBACkAMfBvAFCf8IAtAF",
        "DwwQCw5dDh99DgfwAgoPByALDwgwCw8IMAcPDfAMBx/wEAwPCmALDwhQEQLwAgQPDvADHwXwAA4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzw",
        "AgcPDmADHwNgAx8F8AAGDwyADA8FMAEDBQcJDAjwAAUPDGAODwRACQ8H8AQCHwJwBw8NgAIfAvABAgsfCsAJDw4B8AQI/wgE0AUPDBAL/wMHwBEg",
        "Cg8HEAMPDgEgBA8OASABDg8F8AwHH/AQBv8EC/ACBA8O8AMNDwbwAA4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAgIfBFADHwNgCg8N8AEF",
        "Dw0QCgkHBQMBAAwPBfALBA8NAAkOPR9dDg8OPQ8E0AIfAnAHDw2AAh8C8AMIHwsBoAEODwnwBAcPCvAVBA8NEBHwARHABl8HEAsPCDALDwgwCQ8L",
        "8A0HH/AQAQ7/AwvwAgQPDmARkAwPB/AADg8NXLsMDQPwAQUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AMMDwhQAx8DUAIfBvABBA8NAAZfHg8IAvAK",
        "Aw8OAAn/BQTQAh8CcAcPDYACHwLwBAQO/wEC8AMHDwrwFQQPDfAUBg49DggABA8OASAFDw4BIAMPDgLwDQcf8BEJDwzwAAEC8AIEDw5gCM8J8AAO",
        "/wYD8AEFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDfADCA8MUAMfA1AIDw4B8AEEDw4AAQMFBggKCw0/DgsHA/AGAh8AETAKCQIwAh8EIAECAdACHwJw",
        "Bw8NgAIfAvAFBC8OjR4PCfAEBw8KoAQODQwJAvAEBA8N8AgB8AQMDwgwDQ8GIAENDwbwDgcf8BECHwLwEwQPDmADzwrwAA4PCfYBBx8C8AEFH3AG",
        "Dw6ADQ8H8AEO/wYN8AMEHwFAAx8DQAEODwjwAgMPDoABAwYJDS8OCgYB8AIBH1AEHwNACA8N8AQCHwJwBw8NgAIfAvAGBB8I8BEHDwpwAgkABz8N",
        "AfADBR/+Bh8I8AMBDg8FIAQPDjAFDw7wDwcf8BINDwfwEwQPDnANDwmAAQLwAA4PBPABAR8C8AEG/wgH8AEffi+ODw7wAwEfBUADHwNABw8OAfAC",
        "Ax/QAgYKHwrwAwEfQAENDwlQAQ4PB/ADAh8CcAcPDYACHwLwBwcfBPAQBw8KYAUODwYEBQQIHwbwAwb/CgjwBAcPDDAMDwYwDQ8G8A4HH/ASCA8M",
        "8BMEDw5wCA8N8AsODwTwAQEfAvABB/8ICPABAYAIDwqQAfAEDQ8IQAMfA0ANDwjwAwIf8AEBBvAFHwEwCA8McAgPDgHwAgIfAnAHDw2AAh8C8AgM",
        "Dw4B8A8HDwpABAwfDgUwCQ8L8AMR8AgR8AQBDg8EIAQPDgEgBg8OAfANBx/wEgQfAfASBA8OcAMfAvAKDg8F8AEBHwLwAQIEA3IHDw6CAwQC8AsI",
        "DwrwDwsPDEADHwMwBR8B8AMCH/4GDwXwAB8BQAQCcAIHAfADAx8CcAcPDYACHwPwCAMHAvAQBw8KEAEGDC8KAkAEDw7wNAgPDDALDwcwDA8I8A0H",
        "H/ATHwTwEgQPDoAODwbwCg4PBfABAR8C8AwGDw7wFwgPCvAPBANQAx8DQAMG8AQC/wkE8AAf/QUeBNAEHwNwBw8NgAMfBOADD/4GDwfwAgcPChAJ",
        "LwoDYAEfAvAvBAEQAQ4PBCADDw4BIAQPDgHwDAcf8AoBAgFQCw8I4BED8AAEDw6ACg8K8AofBfABAR8C8AwGDw7wFwgPCvAXAx8D8AsCH/AFDA8E",
        "8AAO/wgD0AUfBHAHDw2ABB8F4AL/CAbwAgcPChABDAcCkA4PBPADDA79Bg7wAgIODAIQCQ8KMAsPCDAMDwjwDAcf8AoH/wwO8AAEDw6ABg8O8AkB",
        "HwfwAQEfAvAMBg8O8AoDEZAIDwqwAQIB8AgDHwPwCwIf8AUMDwTwAA4PA/AEDQ8D8AoHDw3wDAIfcAIfAXALDwbwAgcPCvAADA8G8AMM/wcO8AIM",
        "Dw0BEAMfAiAFDw4BIAUPDgHwAAUEgwkfkwQF0Af/DA6wAiAEDw4QAQIBMAMfAvAJEfACAR8C8AwGDw7wCQH/DgTwCAMfA/ALAh/wBQwPBPAADg8D",
        "8AQNDwPwCgcPDfAMAh9wAh8BcAsPBvACBw8K8AALDwjwAwsPBHALDwZwAg8O8AEJHwMwDA8IMA0PBjAODwfwAA3/CQHAAgMRQAMfAsARAgOwrwdA",
        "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",
        "Aw8N0B8B8AYCH9AfIfACEQAfwAUPCzAMDwdAAgiQCw8G8AAh8AACH/ANBw8M8AsSAYAIDwqQEQLgCx59Hw6NHgvwAgcPCvACCA8OAvABDA8FQAIO",
        "HSwODw48LfASBR8LAfAADP8MDbAB/wzQ/wzQDR/+Bw8OwAH/DAHAHwHwBx/ABQ8LMAQLBPABCw8G8BMCH/ANBw8N8AsJ/woK4Av/CAvwAgUPDVAB",
        "AgGAAQwPC/ABCg8HsAkPB/AHAQIB8AAEDg8MAeAM/wwNsAL/DAGwAf8MAcAO/woOwAL/DAGwAR/9CB8BsAUPDv0IDg8G8AAR8AECH/ANCA8N8AsJ",
        "/woK4AIBgAIfkAEC8AICH1AH7wbwAAgPCrAJDwfwBwf/BgzgAgFwBg8N4AECwAGgBB8CoAHQAaACHwOgAdACAZACHwOAEQLQAhGAAQwPC5ABAsAC",
        "/wwCsAb/DAfwAA7/BfANCA8O8AsSAfAGEQLwCw4PA/AOHwNAB98MAfAABg8MsAoPCPAHB/8GBfAJAQ4PBfAZDA8J8BcJDwvwFwoPC/AWAQwPDAHw",
        "CgGgBg8OAaABwBGgCg8KsBHwAA7/BQHwDAof8EINDwbwDg0PBUAhoBHwAQUfsAsPCfAHEhHwABEC8AsKDwvwGAcPDgLwFgQfA/AWBR8D8BYLDwwB",
        "8BYCDg8G8BYEDw4C8A4CAfACEfANAhPwQhgE8A4NDgfwFgIIBwGgBAUE8DkGDw4B8BcGDgbwFwUOCPAXBA0I8BcDCwHwFwMd8BcDDAfw//AtAQLw",
        "GgHwGQHwbgLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wzQcMBfABBQ0FsB8G8AYG",
        "H9AODwXwBgIfA/AAAxoC8CUCAyQC8BcR8AkDCQHwaxoFAfAQBQbwFwUKCAUD8AMBBAYICgfQBwHQAxwD8AgLDQgQCgTwAQULA/ACAg4fDATAAwwf",
        "DLANDwbwBgYPDdAODwXwBgIfAfAAAx8iAfAAAQID8AcKBlAKTw0E8BIMDj8LAvAFAw4PDAJgCQ0OHw4KA/AcCQTQAQIB8AQBAgHwBAUvDggCYAEJ",
        "DT8ODASwAQ0PDgfQBAsOLw4NCgPADE8MCQYCkAEGCg1PDsAIDwwCwAMfA/AIDA8IAAcfDATABw0fC/ADBQsvCQGQBy8MBrAN/woN0A0f/gcfAfAA",
        "Ah8BCv8EDvAGCR8LAjANXw4C8BACbw3wBggfDgNQDV8OAvAJDAsJBwUDAZACHwTABP8IA/AEAwcKDh8OBlAGLy4vAaADCi8NA7AvPR8OAqABBwkK",
        "DA5PDQkFMAEHDF8NCwoIArALHw4DsAIfAvAICw8HAAUMLwoCgAYNPwoB8AQDCx8MAWABCh8MBNAM/woM0A3/C/ABAh8BCv8EDvAGAgofDgQQAQUC",
        "AQABBh8I8BADBgQCAQAEHwTwBgQODw4CQAYEAhEEDg8H8AgBbw4MCggFAwEgCA8N0AQPHm0OH30eDwPwCAQLHwhACA8KMAEMDwbAAQgODw4FkAIf",
        "AjABDA8H8AEBBAcLPw4JBQo/DQgEAvADCB8OA6ABHwHwCAsPBiAEDB8OBVADDC8MBgGwIYAFDg8NAUABDB8H8AAMDwbwBgYPDNANDwXwBgIf8AEC",
        "HyFgBw8MgAHwCAQNHwVwCQ8M8BcKDwnQAXADDg8MAZAHDwzwCAEIHw0Ojw0KBw4PBvAJBA8M8BYFDg8GMAgPCEAHDwjgAgwPDgOAAh9QBw8K8AYE",
        "CAxPCwYC8AgFDg8OA5ABHwHwCAsPBkAFDR8IMAcvCwTgCQ8IkAINDwswAQwPDgTwAQwPBvAGBg8M0A0PBfAGAh/wAQIfAYAHDwzwBQMGAaABCh8G",
        "YAUfAbACDAYB8AYFDwzQCwwGAVADHwmQAx/QAQKQCQ8IAAECBAYICgwOTw4B8AkEDwzwFwYPDgEgCA8IQAUPCvABCw8NgAIfUAUPDMAFA3ACC08M",
        "A/AKAw4PDgKAAR8B8AgLDwZQAQofCxELHw0F8AEIDwggBwgCQAENDwggCw8MAfACDA8G8AYGDwzQDQ8FcAQNDh8OCQFQAh/wAQIfAYAHDwzwBQcP",
        "DggCoAkfBVABHwOwBh8OCQNgBwwGAYADHwHALw4JAkAHHwOQHwPABA8MBwFgAg8OAXABBAcfB/AKBA8M8AkEDQcBoAsPByAIDwhABAoE8AEBDQ8G",
        "cAIfUAQOCbAEDg8IUAcfDgcBBQwfCAHwCQQfDQFwAR8B8AgLDwZwBh8dHwkB8AIHDwggDQ8DUAMODwMABg8NAvADDA8G8AYGDwzQDQ8FcAhfB1AC",
        "H/ABAh8BgAcPDPAFCT8LBJAIHwRQDg8FsAMIDS8LBEANHw4IAnAfA8AFCQ4vCgMwDA8KkAwPBcAIPwsFUAoPB5AGDw4B8AoEDwzwCQgvCQOABg8L",
        "IAgPCPAKBw8McAIfUBHABAwfDQMQAQsfCAEwBQ0PDQLwCQUfC3ABHwHwCAsPBoADDR8OBPAEBw8IIA0PAmAGDwoCHgLwBAwPBvAGBg8M0A0PBXAE",
        "AwEQCA8KUAIf8AECHwGABw8M8AYCBwwvDAWACQ8NAUAMDwfgBAkvDAQgBgoOLwoDUAwPBeABBQwvCgIQBB8BgAoPB8ACBQkOLw0HASAEDw2QDQ8I",
        "4AsOrR+tDgqwAwcMLwwFMBEAAw8OIAgPCDAB8AUCHwFgAh/wBwYOHwcDDQ8NA2ABCg8OBPAJBx8GYAEfAfAICw8GgAMOHw4C8AQGbwJwDg8MDwfw",
        "BQwPBjARkBEwBg8M0A0PBQAJDAOABg8KUAIf8AECHwGABw8M8AkDDi8NAwUOBEAMDwpACg8I8AEODw4fCwIgAQYMLwoDMAsPB/ABBw8OLwcQDA8H",
        "gAkPCPABBD8OCSANDwVwBg8OAeAL/woK4AMKLwwFAAH/AA7wBg0PA2ACH/AIAQk/CgGQBh8G8AkKDw4CUAEfAfAICw8GcAIODwsMDwwB8AMGDw4t",
        "HxIRQAgfDGARArAMDwYwCL8GMAYPDNANDwUELwdwBg8KUAIf8AECHwGABw8M8AoNDwgNDwkOHwYwAx8EMAgPCvABDg8EBg0PBlADCi8KAhAJDwjw",
        "AQcPCQIIDwoQBg8MgAcPCvACHwYMHyAHDwxgAQ4PBvAAAgEQAg8OQAQPDEAEDw0gAQLwAAUPDQwfCQAfyg8N8AYMDwRgAh/wCgQODw7KDR8H8AgB",
        "DQ8LUAEfAfAICw8GYAENDwsAAQ0PCvADBg8IIA0PAgr/BAuwDA8GMAcPDn0fBTAGDwzQDQ8FAAILHwwCUAYPClACH8AHCwEAAh8BgAcPDPAKDQ8D",
        "AAYFAgsfBzAIDw0wBw8L8AEODwMQBwVwAgsvBQAIDwnwAQcPCRACBBACHwJwBg8L8AIfAQADCiABHwNQCQ8N8AUCDw5ABA8MQAQPDfAFBQ8LAAQM",
        "CAAPDrACDw3wBgsPBWACH/ALAgz/AQbwCQUfBEABHwFgBwSgCCALDwYACgMwCw8MARADDg8G8AIGDwggDQ8CCh4PDTwfDUwfDQ4LsAwPBjAHDwpw",
        "DA8FMAYPDNANDwUgBQ4PDgRABg8KUAIfsAQfDAECHwGABw8M8AoNDwNACB8GIAEODwYgBg8M8AEODwPQBAwPBQAHDwrwAQcPCWAMDwVwBQ8M8AIf",
        "AWAKDwhAAx8E8AUCDw5ABA8MQAQPDfAFBQ8LIAEADw6wAg8N8AYLDwVgAh/wDAEMDwwBoBHwCwsPDEABHwFQBw8OAYAHDwoQCw8GCQ8OAxAFDw0B",
        "MAYPDgLwAQYPCCANDwIQCQ8FMAwPAkANDwHQDA8GMAcPCnAMDwUwBg8M0A0PBTACDB8HMAYPClACH8AIHwwCHwEAEVAHDwxgEfABDQ8DUAcfBCAI",
        "Dw4gBQ8N8AEODwPwAAYCAAYPDPABBw8JYAkPCHAFDw3wAh8BYAQPDkAFDQnwBgIPDkAEDwxABA8N8AUFDwtAH8sPDeARQAy/UBHwBQENDwrwGAof",
        "BDABHwFABx8MAYAHHwkACw8GAg0PDRENDwMgAgUADA8K8AEGDwggDQ8CEAkPBTAKDwRADQ8B0AwPBjAHDwpwDA8FMAYPDNANDwVQCR8IIAYPClAC",
        "H9AGHwwfAQAE/wIF8AENDwNgCA8OAhABHwYQBA8O8AEODwPAGDAFDwzwAQcPCWAGDwtwBA8N8AIfAXANDwRQAfAGAg8OQAQPDEAEDw3wBQUPC0D/",
        "AA3QAw8NQAytDgFADg8C8AEFDBsNH8sG8AAGA2AKLwowAR8BMAYfDAGgBh8FCg8GAAIODwwJDwggAQ0PBAMfA/AABg8IIA0PAhAJDwUwCA8FQA0P",
        "AdAMDwYwBw8KcAwPBTAGDwzQDQ8FYAYfCBAGDwpQAh/gBT8BAAQfTi9eHwXwAQ0PA3AJDwwgCQ8MEAMPDvABDg8DoAQNHwMgBA8N8AEHDwlgBA8O",
        "cAQPDvACHwFwCA8K8AcJDw49H00OH00OHz0ODwnQBQ8LQA8OsAIPDdACDw3wCA4PAfABBf8DB+AEDw4BQAofCR8BIAEfASAGHwwBwAcPDgsPBhAD",
        "Dh8OARABDA8LEAkPCvAABg8IIA0PAhAJDwUwBw8HQA0PAdAMDwYwBw8KcAwPBTAGDwzQDQ8FcAQfBwAGDwpQAh/wAAYvARABUAcPDGAR8AENDwNw",
        "AQ0PBxACHwMAAx/wAQ4PA4ADCx8OBwEgBA8N8AEHDwlgAh+OH/ACHwFwAw8OAfAGCf8OCdAFDwtADw6wAg8N0AIPDfAIDg8B8AEFDwzgCg8G4AMO",
        "DwwgAgwPDgQADg8GIAEfARAIHwsB4AkvBiADDg8IEAMNDwsBEAIfAuAGDwggDQ8CEAkPBTAGDwhADQ8B0AwPBjAHDwpwDA8FMAYPDNANDwWABR8E",
        "Bg8KUAIf8AEHHwOABw8M8AoNDwOABA8OARAMDwgAAh/wAQ4PAyAEIAQLLwkBQAMPDvABBw8JcM/wAh8BEBIBMA0PBoABAgGQAgEwAg8OQAQPDEAE",
        "Dw1AAQLQBQ8LQA8OsAIPDdACDw3wCA4PAfABBQ8M4AoPBvAABB8IAAUODw0DEAkPCyABHxELHwrwAgwfBjAGDw0BAAwPCUALDwjgBg8IIA0PAhAJ",
        "DwUwBg8JQA0PAdAMDwYwBw8KcAwPBTAGDwzQDQ8FkAcPDQcPClACH/ABAh8NAXAHDwzwCg0PAzABAgEgDA8IEAcPDQACHwHwAA4PAxAGDwgABy8J",
        "AmADH/ABBw8JcA0PBIAB8AIfARAK/wQF8AACDw5ABA8MQAQPDfAFBQ8LMAH/AA3QAv8MAvABBQ8M4AoPBvABBh8DCA8LASADDw4gAR8DDB8H8AMD",
        "HwdADA8JAAEFUAUPDgHQBg8IIA0PAhAJDwUwBQ8JQA0PAdAMDwYwBw8KcAwPBTAGDwzQDQ8FoAsPDg8KUAIf8AEDLwhwBw8M8AoNDwMwB/8BAqAR",
        "IA4PAxAJHwUBDAgCgAMfwAEgBw8JcAsPBvAMHwEQCv8EBfAAAg8OQAQPDEAEDw3wBQUPCzACDRyrHA3QAgz7CgwC8AEF/wMG8AILDwwAB1ANDwQQ",
        "AR8ODw4E8AUHDw4BMAMfA4ANDwbQBg8IIA0PAhAJDwUwBQ8JQA0PAdAMDwYwBw8KcAwPBTAGDwzQDQ8FAAIBcAEOHwowEQIf8AEBAwQfA2AHDwzw",
        "BQEFBBMODwUDFAAKP6wdA6AGHx4fHg8aDw4CsAMfwAw+Dy4PBTALDwbwBwECARAfAQABAgHwAhHwAAIPDkAEDwxABA8N8AEBAgEABQ8LAAEC8EAF",
        "Dw7qDQ8G8AICDg8GYAkPCBABLwwC8AcMDwlACM8M0AYPCCANDwIFAgn/AALQDA8GMAe/BTAGDwzQDQ8FAP8EBwIf8AQIDwxgCA8N8AUDjw0QAwof",
        "CwLwBwaPCgEMDwqwAh/ADI8FMAoPB/AHBY8K8BESAQACDw5ABA8MQAQPDRABErAGfw4R8AEBAuAR8AQR8AAHCwEABQ8M4AoPBvADBw8OYAUPCxAB",
        "HwjwCQMfAzABDQ8OfR4E0AYPCCANDwcPDQsNTA0fXA0C0AwPBjAIDp0OBjAGDwzQDQ8FAA6tDg8OPQ4HAh/wBAENDwVQBhrwBQMMCxofCwoLCjAD",
        "DA8OBvAGESAODwMAEQADHwSgAh/AAgEQBw8JEAIBMAoPB/AHBQ8OHR8NHgrwEQz/CgmwBg8ODQ4fDQ4NB/8EAtAO/wYM4AUfDAEFDwzgCg8G8AQN",
        "DwdQAg8OEAEfAfAKCQ8MQAYPDPAJBg8IIA0PAwsPDgJQDA8H8AUMDwbwBgYPDNANDwXABg8KUAIf8AUFDw3wEw0PA4AHHwsC8AkODwNACA8MoAIf",
        "8AEHDwkQAQIBIAoPB5ABAvAAHwHwFAwOHXwNH4wdDgnwAAUPCyAHDTwfPA0fTA0C0CxrDQ8OaywK8AAEDg8LBv8DB/AEBg8NYA4PAQABHwHwCgIf",
        "BTABDg8E8AgGDwggDQ8CAAkPDgJAAg4PBPAEDA8G8AYGDwzQDQ8FwAYPClACH8ACEVAMDwfgEQLwAA0PA5ADDA8OBvAIDg8DQAEO7wHwAAcPCRAH",
        "/wQC4B8B8CAEDwzwDQUPC3AGDwlADQ8D8A4GDwrwDAMODwwb6hsG8AUNDwVQCw8EAAEfAfALCg8MQAkPC/AIBg8IIA0PAhAJDw0BQAYPDfAEDA8G",
        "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",
        "IAkfCSAEHw4D8BQDH/AECw8G8AAHDwvwBwwPBtAMDwbwAAcPC/AGCg8IwAUfAiAEDw7QBQ8N8AAGDwzwBgsPBvAICw8McAUPDfADAxgCQAUfCgAF",
        "Hw0JBBADGALwBA0PA1ALvwrgCw8HcAcPCYAEDw3wCgIfAlACCwzwAwENDw0BUAEKHwoNHwgB8AUBDA8NAWAFDh8OHwjwAwRfDQoIBQILDwYwCB8G",
        "AAIODw0C8AIGCQbwAAMf8AQLDwbwAAcPC/AHDA8G0AwPBvAABw8L8AYKDwjQDQ8GIAQPDtAFDw3wAAYPDPAGCw8G0AkMBWAEHwNgBQ8N8AMEHwJQ",
        "BR8CAAcDQAQfAvAEDQ8DUAsPBnAHDwrgCw8HcAcPCYAEDw3wCgIfAkAGDh8G8AMDHwpwBy8OBPAIAg4PCnABDB8OBPAEAgYIDJ8LBwMgCB8EDA8O",
        "AvADCQ8L8AADH/AECw8G8AAHDwvwAAIFQAwPBtAMDwbwAAcPCzARkBEwCg8I0AkPCyAEDw7QBQ8N8AAGDwzwBgsPBtALDwcwAgUEAA0PB2AFDw3w",
        "AwMfAmAMDwhwAx8CwAIMAjANDwNQCw8GcAcPCuALDwcBDg1MDg8OXA0OAQQPDfAKAh8CIAILHw4G8AUHHwRgAw4fC/AKBB8FYAQ/BvAHBg8LAgQG",
        "CQsOPwowCz8D8AQIDwvwAAMf8AQLDwbwAAcPC+ABDA8HMAwPBtAMDwbwAAcPCzAJvwowCg8I0AMfARAEDw7QBQ8N8AAGDwwwEZABQAsPBtAKDwcw",
        "BQ8LAAgPC2AFDw3wAwIfAWAIDwtwAx8BwAsPDAEgDQ8DUAsPBnAHDwrgCw8HAf8CAQQPDfAKAh8CAAEILwkB8AcMDwtQAw4PDB8I8AoJDw4BQAMO",
        "DxofA/AGBg8LUAsPCgkHMAENHwfwBQcPC4ARQAMf8AQLDwbwAAcPC+ADDh8IIAwPBtAMDwbwAAcPCzAIDw59Dg8JMAoPCOAODwQQBA8O0AUPDfAA",
        "Bg8MMAW/ATALDwbQCQ8HMAYPCgADDw5gBQ8N8AMCHwFgBQ8NcAIfAcAEHwkgDQ8DUAsPBnAHDwrgCw8HAAJQBw8JYAIABA8N8AoCHwIGDh8MA/AJ",
        "BB8EMAENDwsBBh8F8AkBDQ8IMAIODwkQDA8NAfAFBg8LUAsPBmAKHwPwBQe/CUADH/AECw8G8AAHDwvwAAINHwgQDA8G0AwPBvAABw8LMAgPCHAI",
        "DwkwCg8I4AsPBxAEDw7QBQ8N8AAGDwwwBR9tDh9ACw8G0Al/ChAfAlAFDw3wAwIfAWAEDw5wAh8B0AUfAxANDwNQCw8GcAcPCuALDwdwBw8JgAQP",
        "DfAKAh8NHwwF8AwKDwwwCg8NARAIDw4D8AkFHwIgDQ8LIAENDwvwBQYPC1ALDwZQAy8L8AUHH34fCEADH/AECw8G8AAHDwvwAQEMHwYADA8G0AwP",
        "BvAABw8LMAgPCHAIDwkwCg8I4AgPChAEDw7QBQ8N8AAGDwwwBA8MYAIfQAsPBtAJfwoQDA8FUAUPDfADAh8BYAQPDnACHwHgCA8MEA0PAxACCBAL",
        "DwZwBw8K4AsPB3AHDwmABA8N8AoCLwwF8A4EHwMQBQ8OAjALDwzwCg0PCRAHDwwBMAMfBPAEBg8LUAsPBlAKDwoODwTwBAcPC3ALDwhAAx/wBAsP",
        "BvAABw8L8AIBCx8DDA8G0AwPBvAABw8LMAgPCHAIDwkwCg8I4AYPDBAEDw7QBQ8N8AAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAkPCFAFDw3wAwIf",
        "AWAEH3ACHwHwAAwPBQANDwMQCw8IAAsPBnAHDwrgCw8HABFABw8JUBEABA8N8AoCHwXwEQwPCAABDg8GQAEODwbwCQUPDgECHwNQCA8N8AQGDwtQ",
        "Cw8GQAIfAggPDPAEBw8LcAsPB0ADH/AEDP8EC/ADAQwPDg0PBtAMDwbwAAcPCzAIDwhwCA8JMAoPCOAFDw0QBP8CDfAABg8MMAQPDGACH0ALDwbQ",
        "CQ8HMAUPChAHDwpQBQ8N8AMCHwFgBR8BYAIfAfAAAw8MAA0PAwAFHwMACw8GcAcPCuALDwcACf8ACQAEDw3wCgIfAvARBg8OAAcPDGAHDw4B8AkN",
        "DwYLDwpgAQ4PBvADBg8OXA4PBkAIDwoAAQ4PA/ADBw8LcAsPB0ADH/AEDf8EDfAEAg3/BAfwAAcPCzAIDwhwCA8JMAoPCOADDw4QBf8CDvAABg8M",
        "MAQPDGACH0ALDwbQCQ8HMAUPChAGDwtQBQ8N8AMCHwFgBRsCYAIfAfABCQ8EDA8DAQ0PBxALDwZwBw8K4AsPBwAIHWwfDRwdCQAEDw3QAgGQAh8C",
        "sAEC8AMBHwQODwNwDQ8I8AkIDw4PDgJwBw8OAfACBp8GQA0PBBAJDwnwAwcPC3ALDwdAAx/wBAHwBAHwBQMO/wMI8AAHDwswCA8IcAgPCTAKDwjg",
        "Ah8QEfABAfAABg8MMAQPDGACH0ALDwbQCQ8HMAUPChAEDw1QBQ8N8AMCHwHwAgIfAfABAg8JDA8DCw8JIAsPBnAHDwrgCw8HQAMLBCAGDwxQBA8N",
        "0A7/DA7wBAsPDg8LgAUfAvAIAy8HgAEODwfwAgYPC1ALDwYwAw8OIAMPDgHwAgcPC3ALDwdAAx/wGwQC8AMHHwPgEfAABw8LMAgPDn0ODwkwCg8I",
        "4AEfAfAVBg8MMAQPDGACH0ALDwbQCQ8HMAUPChADDw5QBQ8N8AMCHwHwAgIfAfACCQ4MDwoPCjALDwZwBw8K4AsPB0ALDwUwCw8HQAQPDdAO/wwO",
        "8AQHP54fCfAJDe8O8AIGDwtQCw8GMAgPCTAMDwbwAgcPC3ALDwdAAx/wGgEeBPADDA8L8BEHDwswCb8KMAoPCPAAHwLwFQYPDDAFDwxgAh9ACw8G",
        "0AkPBzAFDwoQAg8OUAUPDfADAx/+BB8C8AIDPwtACw8GcAcPCuALDwcwBQ8LQAIPDgIwBA8N0AIBkAgPC8ABAvAEA+8OA/AJCB+uHwfwAgYPC1AL",
        "DwYwDA8FMAgPCvACBw8LcAsPB0ADH/ABAwsKCQgHBgUEAwIRsAsPDgPwAwMfBPAQBw8LMBGgATAKDwjwAA4PA/AVBg8MMAW/QAsPBtAJDwcwBQ8K",
        "EAEfUAUPDSABEsAD/wgD8AMNHwpQCw8GcAcPCuALDwcgAQ4PA1AKDwkwBA8N8AoIDwvwFA4PBaAR8AoEDw6wAfADBg8LUAsPBiABHwEwAw8O8AIH",
        "DwtwCw8HQAMf8AEGzw4NDAsKCAcGBAMHHwbwBQkPDPAQBw8L8AYKDwjwAA4PA/AGAQLABg8MMAYOjR4BMAsPBtAJDwcwBQ8KEAH/AAnQAfAGAeAB",
        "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",
        "AvARCA8LYAcPC/AGBw8L8AYKDwjwAAsPB/ACBA8N4A3/DQHwAQwPBmACIAcfCwHwBAYPDCADDw1QAV8JEAwPBrABDg8HQAkPDUAKDwcgAg4PCOAE",
        "Dw6ABg8OkA4PBPAEAQ0PDJAODwbwBAkPB1ADDw4wCg4IMAYPC+AHDw4FCAoNXw4QCA8OAUAIDwnQBAsvCwMACw8HMAIfAWACHwHwCAcPDvAXAx8C",
        "8AkTUAMPDmAHDwtgAQPABw8L8AYKDwjwAAsPB/ACBA8N4AIBwB8CkAEC8AIMDwaQBR8K8AYBHwIQAw8NUAEDAgEABg8MEAkGAcAHDw1AAQ4PBTAK",
        "DwcgCw8M8AAEDw6ABg8OkA4PBPAFBR8FgAwPB/AECQ9+Dw4wCg8IMAYPC/AADg8EIAEFCQ0fChABDg8FQAYPC/AAAgkvCgwPBzACHwFwHwLwCAcP",
        "DvAXAx8C8AgBDQ8LBEAfAlAHDwtAAgkODcAHDwsAFfAACgMACg8IsBIBAAsPB/ACBA8NAAECAfAKHwLwDgwPBoACDg8L8AgMDwUQAw8NoAMPDPAC",
        "AQ4PBUAJDwswCg8HEAcPDgLwAAQPDoAGDw6QDg8E8AYKDw2ACw8I8AQJnw4wCQ8IMAYPC/AACQ8KYAwPBSAJDwtABA8M8AICCj8HMAIfAXAODwPw",
        "CAcPDvAXAx8C8AgGDS8MBCAODwNQBw8LIAIKPwawBw8LAw4PCgHABg8OAQoPCLAI/w4G8AofAvAICgYwDA8GgAsPDQHwCAkPBxADDw2gAw8M8AMI",
        "DwtAAw0HMAoPBxABCwbwAQQPDoAGDw6QDg8E8AYDHwRwCg8J8AQJDwdQAw8OMAkPBzAGDwvwAAQPDgFAAg8OMAMfATADDw7wBAMMHwcwAh8BcAsF",
        "8AkHDw7wFwMfAvAKAwkOHwkBAA0PBVAHDwsAAQgvDQcCwAcPCwILHw0DoAIODwsACg8IsAgPDg0fDm0OH30OHx4PBvAKHwLwBwYfDAMQDA8GcAUf",
        "A/AJBw8JEAMPDWAICgEAAw8M8AMCHwKgCg8H8AYFDw6ABg8OkA4PBPAHDQ8JcAkPCvAECQ8HUAMPDjAJDwcwBg8L8AENDwVACA8JQA0PBjACH/AG",
        "Cw8HMAIfAfATBw8O8BcDHwLwDAIJHw0EDg8GUAgPDAMOHwwE8AAHDwsQBQ4PDgSQDA8OAQAKDwjwAAsPB2AEDwxwBA8N8AMBAwIBYB8CUAECAwHA",
        "AwsvCAAMDwZgAQ4fCwHwCAYPChADDw1QAQ4PBQADDwzwBAsPB6AKDwfwBgUPDoAGDw6QHwTwBwcPDnAIDwvwBAkPB1ADDw4wCQ8HMAYPC/ABCA8L",
        "QA0PA0AJDwkwAR8B8AULDwcwAh8B8BMHDw7wFwMfAvAOAwsfCgIBUAIDCB8NBPACBw8LIAINDw4DcAgfBBAKDwjwAAsPB2AEDwxwBA8N8AMF/wYC",
        "4AQMHwwNDwZgBw8eDw4F8AcFDwsQAw8NUAgPDBADDwzwBAYKIBFgCg8HYAHQBh+ABg8OkB8F8AcDHwJgCA8L8AQJDwdQAw8OMAkPBzAGDwvwAQMf",
        "ASAEDwxQBQ8MQB8C8AULDwcwAh8B8BMHDw7wCgIBoAMfAqABAvADCB8JcAgfCQHwAwcPCzACDQ8OAVAGHwcgCg8I8AALDwdgBA8McAQPDfADCf8G",
        "AvABBg4vBmAODwYCCx8I8AYEDwwQAw8NQAMfAxADDwzwBAEwCB9eL04fDNAEGQFwBg8OgAEZBPAIHwVgBw8M8AQJnw4wCQ8HMAYPC/ACDg8FIAsP",
        "BlACH0AODwLwBQsPBzACHwHwEwcPDvAK/w7wBAUfB1AGHwXwBQcPC0ACDg8LQAMfCTAKDwjwAAsPB2AEDwxwBA8N8AMBDA8JYB8CYAEC8AMCDB8I",
        "UAUPDSAIHwrwAREQAw8NEAMPDRAhDQ8IIAMPDPAJDP8CDPAKBg8O8AoBkA0PB2AHDwxABNAJDw5dDg8OMAkPBzAGDwvwAgsPCSAECQFgHwMwDg8D",
        "8AULDwcwAh8B8AYDEZAHDw6wAQMBoP8OsAIBYAYfBDAFHwVgAQIBsAcPC1AEHwQgAg4PC0AKDwjwAAsPDn0fjQ8N8AQDHwJQHwLwDQEKHwdACg8I",
        "MAUODwsB4AbfAwUPDDADDwzwCQQODwdACg8HUAEC8AoGDw7wCgwLARABEgEQCw8IYAcPDCABCw8CwAkPB1ADDw4wCQ8HMAYPC/ACBw8NwAwPBTAN",
        "DwTwBQsPBzACHwHwBv8OAqAEEpEEHwOREgSw/w4DsAcPC2AJDwwQAQwPDAFACg8I8AAL/wYN8AUKDwlQHwLwDwcfBzAODwNAAw4PDQLQBg69DgMA",
        "AgEwAw8M8AoGDwxACg8H8AiSBw8OotAJHw0CAAX/AQ0QAgwfDMAJDwdQAw8OMAkPBzAGDwvwAgMfAbAKDwcwDQ8E8AULDwcwAh8LA/AF/w4C8AgD",
        "HwLwCQ4NjA4PDtwNDgOwBw8LYAIfBAALDw0CUAoPCPAACw8HYAQPDHAEDw3wBQMfAjABHwTwEAgfBRADDw5gBA8OBPAVAw8M8AsODwIwCg8H8AgO",
        "/wcC0AkfDgMF/wENAAMOHwwCwAkPB1ADDw4wCQ8HMAYPC8ARMB8FUBEwCQ8IMA0PBfAFCw8HMAI/CQHwAwUTkggPDrIDBQHACJADHwLwFAQPDgHw",
        "DAcPC3AKDxkPDgNgCg8I8AALDwdgBA8McAQPDfAGCg8KMAETAfARCw8OAQAGDwtwBgPwDQMPDl0OHx0ODwHwBggPCDAKDwjwCA7/BwHgBR8OAwIB",
        "0AESDh8I4AkPB1ADDw4wCQ8IMAYPDMAF7wUwBw8JMAwPBfAFCw8HMAIfCx8OBfAPBw8O8AoBCg8IgAMfAvAVCw8H8AwHDwtwBT8EcAoPCPAACw8H",
        "YAQPDHAEDw3wAhEQAx8D0AHwARFQAQ0PCgAJDwiQEfALA+8B8AYDDw0wCw8I8AgODwVgBg8OcAIfAfAABA4PDQLwAAINHwXwAAqfDjAKDwgwBg8M",
        "wAXvBTAGDwswDA8FsBJhCw8HMAIfAQUOHwoB8A0HDw7wCwsfBXADHwLwDAcMaw0PDpsc8AAHDwtwAS8GgAoPCPAACw8HYAQPDHAEDw3wAgT/BgPw",
        "AB8FUAMfBAwPBoAEH/AMAgFQAw8MIALwCA0PAyAHCQbwCA4PBWAGDw5wAh8B8AEEDg8NAdABDR8F8AEKD44PMAcKBjAHDw3QAcABAgEgBQ8MMAwP",
        "BrAJnwcwAh8BAAEJHw0D8AwHDw7wCwEMDw4CYAMfAvAMCP8GDvAABw8LgA0PCJAKDwjwAAwPjh+ODw7wAgT/BgPwAA4PBWAJDw0ODwSABA8OwAET",
        "BQ9+DIADDwzwBAQHUAgPCPAODg8FYAYPDnACHwHwAgQfCtAKHwTwAgHwBgYa8A0MzwawCZ8HMAIfASAFDh8G8AsHDw7wDAIODwtgAx8C8AwRcAwP",
        "B4ABAvAABw8LgAoPCJAKDwjwAA3/B+ADHhIBIAwPCbABEh4CwA0PBWACHwgGAYAEDw3ABQ8MBY8MgAQPDAAHDAfwAA0PBkADDwzwDg4PBWAGDw5w",
        "Ah8B8AMHHwWwBh8H8DoMzwewEWALDwcwAh8BMAIMHwoB8AkHDw7wDQUfBVADHwLwFgkPCvALBw8MgQgPCpELDwnwAAGABA8MkAHgAh8BQAYPDgHA",
        "Ah8BwAwPBXAJDwugBA8NwAQPDBFwAYAEDwwACQ8H4AgfAgABMA4PAsAB4A4PBWAGDw5wAh8B8AQKDw4CkAIODwrwAgIB8AoBAvALATADDw5AEfAF",
        "Cw8HMAIfAVAJHwjwCQcPDvAOCg8NUQQfA4ECA+ABAgGABg8MoBHQB/8KCfAKBA8M8AoBHwFAAR8IwAIf0AwPBXACHwGQBA8NwAQPDPAEBQwLAAkP",
        "B9AEHwcABC8eL64vBNAODwVgBg8OcAIfAfAEAQ4PCpALDw0B8AL/DvAQAw8O8AwLDwcwAh8BYAkL4AIODQwKCQcFAwEABw8O8A4C/wYN4Ab/CgjQ",
        "CP8KCvAKBA8M8AoBHwFQCQcCwAIf0A3/Cg3ABA8M8AgJDwfAAg4PCxAE/wYE0A4PBWAGDw5wAh8C8AUGHwNwBB8E8AMPHm0fDj0OH20eD8AB8AID",
        "Dw7wDAsPBzACHwHwCAiPDg0PDgPwDgn/BQ3gBQ0cOwwfDDsMHwxLDA0I0CGAAw8OoBHAArAEDwywAQKwAR8B8AYCH9DOH87ABA8M8AgJDwewAQ0P",
        "DQEQAQIBIAIPDrABAgHQHwVgBg8OcAMfA/AGCw8LcAwPCvAEAXAFDw4CMAMeA3ABwAwffh8EQAIf8AwLDwcwAh8B8AgGBxgJCgwOfwwIBPAKAh8G",
        "8AER8AcJDwtQCw8K8BIDH/AKDh+eL64vA6ABH/4IH/AKBA8O8AoF/wwHsAsPDgOQDg8D8AsBHgZgBg8OcAQeA/AGBB8FUAYfAvAMAQ4PB1AFDw4C",
        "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",
        "Cw8GUAYPDWAJDwvgCB8CDA8FAw8IAA3vAwADDQPwAQ0PBzAEDwxABR8C8AAEHwgFDwxwCg8VDwoBHgLwAQgfCAAFDwwABg8NATADrw2wCw8OEg8O",
        "MA0PAzAEDw5ABg8LsAMfBQIPDSAKDwUABQ8KEB8QCA8JIA4PA7AL/wwK4AEPDmAJDwdwCg8H4A0KAhAL/wIHEAIKDgHwAw4PCnAODwrwCg4fA3AI",
        "Hw7wBAsPDQUPDaABHwLwBQENDwwHDwkAAgNQAx8B8AYDDg8HCw8GUAsPCGADHwHgCw8KDA8FCh8KAgHAAQAGHw3wAAYPDgEwBA8MUA4PCfABBh8H",
        "DwxwAQ4MBQ8KBw8H8AMKHwQFDwwAAw4PCzADH34PDbABDQ8LAg8OMA0PAzAFH0AGDwvABw8NAg8NIAoPBQAFDwoQHxAIDwkgDg8DsAv/DArgAQ8O",
        "YAgPCXAKDwfQCS8HAAv/AgcBCA4fC/ADCAYBcAIIAvAKCw8KgAYfDPAEAQ0PCg8NoAEfAvAGAw4PDQ8JAAcfDgwKCQcJDw4B8AcFDw4LDwZAAR8D",
        "cA4PBuACDg8NDwUACB8K4AgfDgSgBQYgCA4GQAQPDFAHDwogAwoBsAoPDg8MgAcPCQ8KDg3wBQsPDgYPDBAEHwcgAx+AAcACDg8GDw4wDQ8DMAIV",
        "QAYPC9ALDwgPDSAKDwUABQ8KEB8QCA8JIA4PA7ACAaAIDwqwAQLAAgABDw5gBg8LcAoPB9ABBw4fDAUB8AABBQ0vCgPwKwkPCYAFHwnwBQQvDaAB",
        "HwwC8AYFLwkACL8NDAoIBwUEAwLQCi8GQAUPDoAJDwvwAAcvBRAHHwjACR8MAqABDQ8NBhABUAQPDFABAhAECx8JsAENHwyAAR4PDg8F8AUBDA8N",
        "DwwgBx8DEAMf8AgFDw4PDjANDwOwBg8L0AIeDw0gCg8FAAUPChAfEAgPCSAODwPwAwJACA8KMAUG8AQDDgoBDw5gBQ8McAoPB/AAAQgvBvAACC8K",
        "A/AtCA8KgAMfB/AGCB8NoAILDQ8OBfAGCR8JAAECAwQFBwgKDs8CwAEOHwZACQ8KgAUfAfAADB8FIAcfBKAHHwrABAwvDQVgBQ8McAQMLw4KAbAE",
        "HwwQEgFABy8McBHAAQ0fDDAKDwsQAx/wCQkfDjANDwOwBg8L4AcfDSAKDwUABQ8KEB8QCA8JIA4PA/ADDQwCIAgPCiAGHwTwAwcfDB99H30ODwfw",
        "AgIMHwnAAgwfDQTwLwcPDIACHwbwBgENDw3AAQkfCPAFAQ4PCYALDwgBAwQGCAkLDA4fAdAGHwZADQ8HgAEfBPAABR8FMAoPDgGABB8K8AADCS8L",
        "AkAFDw1QAgovDAYB4AsPDBAO/wUG0AQfDDABDg8FAAMf8AkBDg8OMA3/AAvwAA0PDSAKDwUABQ8KEB8QCA8JIA4PA/ACBh8DIAgPCjALDw4C8AME",
        "Dv8HCPAECB8MApAEDh8JAfAABhTzCBQF8AIFDw2AAR8G8AcFDw4B0AUODwsB8AQGDw4BcA0PBoABBPAADQ8IMAEfBJAODwjwAQwPCDABDQ8KcAEN",
        "DwvwAwIJLwcwBg8OQAgvDATwAgMfAwAO/wUG4AkPDkAGDw4BAx+QAeAHHwEgbR8ObQvwAAcPDiAKDwUABg8LEB8QCA8JIA4PA/ABAQ4PCTAIDwow",
        "AQ0PC/AEAg0PDQJgAQ0PCWAR8AUEDg8NAnAGHw4F8AL/DQ7wAgUPDoABHwXwCAwPB+ADDg8MAfAEDA8HcA4PBVAU8AMGDw4BIAUfQAMHMAsPC/AB",
        "BQ8OQAMfBGAJDw0B8AUDDR8KARABEyADDB8NBfAFCg8KAAIBYAUPCnABAgHgAQ4PBkANHw4fjh8B0AEODweQDA8E8AgBDg8FEAoPBQAHDwsQHxAI",
        "DwkgDg8D8AEJDw4BMAgPCkADHwbwBAEMDw0BYAIODwbwDgMNDw4CUAYfDALwA/8NDvACBB+AAR8F8AgFDw4B4AMODwzwBAUPDgFgHwRAAw4PBPAD",
        "Dg8GIAgPDEALDwogCA8O8AIODwZACQ8NUAMfBPAICB8MAlAFDg8OB/AHAx8CgAUPCvALCA8NQAb/AAHgBg8OAYAMDwTwCQkPCxAKDwUABQsJEB8Q",
        "CA8JIA4PA/AABB8GQAgPClAIDw4B8AQBDQ8MAWAEHwPwDgINDw0CMAYfCwHwBAIBsAsPDaABAvACBB+QHwTwCQ0PBhABAgGgAw4PCvAEDQ8HUAEf",
        "AzABDQ8NAvADCA8MIAkPCjAEHwQgBh8C8AEIDwxAAQ4PB0AKDwrwCgMNDw4DMAcfDALwCQwPB4AFDwrwCwEODwVADg8GoAEC8AENDweADA8EYAES",
        "4AIfAgAKDwVQHxAIDwkgDg8D4AEODwpQCA8KUAENDwnwBQIODwlwCA8NAfAOAg4PDCAEHwvwEwQfBfAPAx8BgB8E8AkHDwwQBP8BBvADBw8NUAEf",
        "AiACDQ8NAvAEAh8CMAIwDQ8KMAUfBvABAx8CQAcPDgEgAh8C8AsCDA8OAhAIHwnwCwYPDYAFDwrwDAgPC0AIDwvwDgYPDoAMrwnwAAsPCAAKDwVQ",
        "HwEACA8KIA4PA+ALDw0BUAgPCmAGHwLwBQUfBWABDQ8J8A8DHwkAAg4PDPAUDA8M8BADHwGAHwXwCQIfBAAE/wAMAfADAR8FQAIfAhACDQ8NAvAG",
        "DA8IcAkPDgIwBA8LBfACDQ8HQAEfByAJDwrwDQEMDw0CCB8G8AwBHwNwBg8L8AwDHwIwAx8B8A0BDg8FcAwPfh8J8AAFDw0ACw8NXB8BAAkPCyAO",
        "DwTQBQ8OA2AIDwpwDQ8I8AYIzwXwDwUfBQwPDgLwEwcfBPAQBB8CcAEfBfAKCw8JAAECAcAR8AULDwpAAh8CAAEODwwB8AcHDw1gBR8GQBHwBAgP",
        "DFAKDwsgDg8E8A4BDg8OHwbwDgsPCHAHDwvwDQ0PB0ANDwbwDgkPC3ANDwSAAfAAAR8CDJ8BYB8E4AIEcAkPC3AFBPAICx98DQwB8BAKPwTwEwMf",
        "CvARBR8DcAIfBvAKBw8O8BgHHwEwBB8DEAYKAfAIAx8DQAIODwnwDAQfAUADBCACCg3wEAUvBvAPCA8OcAgPDPANCQ8NQAoPC/AOBR8CYA0PBfAL",
        "DA8HAYABYAEbBPAJCg8M8BIBDg8I8BoBDh8I8BQMDw4B8BEBEwGAEgHwCgMIAvAYAwcCUBHwDw4LA1AECvANAQ4KAvAeCh8D8A8ECQRwBRjwDQYL",
        "BUAGCgXwDgEMCAJgHAXwCwYF8CAEFfATBh8D8BoHHwPwFAIJBfCRAfBJAQoD8OYHA/AcCQLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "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",
        "AvAMCV8OBAABDQ8GEAIJDA4MCQPwBQIKHwkODwmACw0G8C8MDwzwGAsPDPBFAR8F8I8fCfBDAh8BIAcPDPAOBT8eDwYC8A4HHwkDAQQMDw4CAAIO",
        "DwTwDwMOLw4JAmAB8DEKDw7wGA0PC/BFAR8F8I8fCfBEHwQgBA8O8A0ELwoDAAwPAfAOAQ4PCTABDQ8JEAQPDgLwDgkfCg0vCAHwNwcfA/AWAh8I",
        "8BYDGAHwGwEfBfCOAR8J8EAxDQ8HIQMfAiHwCQwfBiAMDwHwDgMfAkAHDw0gBw8MAfAMCB8IEAQMHwwB8DYDHwbwFgUfBPAWAw8O8BwBHwXwjgEf",
        "CvAVBQkCEAEJBvATDv8ACPAHAh8KMAwPAfAOBQ8NUAQfMAoPCvALBB8JQAcfCfAKBQkC8BoODwrwFgkfAfATBQYQDwsQCQLwGAEfBfCOAh8K8BUK",
        "DwQQAw8L8BMO/wAI8AcEHwYwDA8B8A4IDwtQAh8CMAwPCPAKCw8NAVAIHwPwCQoPBPAaCw8OAfAVDg8M8BMBDg8JAA0JAQwPCvAYAR8F8I4CHwrw",
        "FQsPBRAEDw3wFwUPDTAKDwnwCwQfBjAMDwEgBA8MBfAHCA8LUAIfAjACDQ8F8AkfCmACHwbwCQsPBfAaBh8G8BQFHwfwEwEGDA8bCQ0PCwXwugIf",
        "C/AVDA8GEAUPDvAXAx8BIAcPC/ALAh8JMAwPASAJHwXwBwYPDVAEH1ADDw4D8AcBHwhwHwnwCQwPBvAaAQ4PDPAUCw8OAfAWAwofCAHwvAMfC/AV",
        "DQ8HEAYf8BgfAyAFDw7wDAwPDgMgDA8BEAQfDgHwBwQfAkAHDw1gBQ8NAfAHDg8LYAIfCPAJDQ8H8BsJHwTwEgMfCfAWBQsPHQ4JBPC7Ax8L8BUO",
        "DwgQBx8B8BcMDwYgAh8B8AsFHw0EEAwPAQAFDh8F8AkNDwkwAQ0PCHAIDwzwBwofBVALHwTwCQ4PCPAbAh8M8BILHwPwFAMODw4EDAgHHwzwugQf",
        "DPAVHwkQCB8C8BcKDwgwDg8E8AwILwwJDQ8JDC8I8AoFHwkDAQQMDw4BgAsPCfAGAg4fCgUDBAYNHwjwCh8J8BwIHwbwEAUfCfAWCw0CAA4KAAQO",
        "B/C6BB8N8BQBHwoQCR8D8BcHDwswDA8G8A0FDX8OBvAMCF8OBJABDQ8H8AYDDX8J8AoBHwrwHAEODw3wEAwPDgHwFhEAAg8NEALwuwYfDvAUAh8M",
        "EAofBPAXBQ8NMAoPCfAPBQgLDg8LCQUB8A4ECg0ODAkBsAIOBvAHAQYLDQ8NCwkC8AsCHwzwHQUKAfAQAQkG8BoFHwHw//AzDA8B8CUB8P/w9AYH",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wqA==",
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

local RideControl = (function()
local World = ExpansionWorld
local Lifetime = SharedLifetime
local U = CS.UnityEngine
local UI, Camera = CS.DouyinUIService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion
local Control = {}
Control.__index = Control

function Control.new()
    return setmetatable({},Control)
end

function Control:lock(actor, seat)
    if self.rider or not World.can_act(actor) or not Lifetime.alive(seat) then return false end
    local object = actor.gameObject
    local state = { actor=actor, object=object, seat=seat, rotation=actor.rotation, colliders={} }
    self.rider = state
    return pcall(function()
        actor:StopMove()
        state.locked = true
        actor:Immobilize(true)
        local colliders = object:GetComponents(typeof(U.Collider))
        for i=0,colliders.Length-1 do
            local collider=colliders[i]
            if collider.enabled and not collider.isTrigger then
                state.colliders[#state.colliders+1]=collider
                collider.enabled=false
            end
        end
        assert(self:follow(),"seat vanished")
    end)
end

function Control:follow()
    local state=self.rider
    if not state or not Lifetime.alive(state.object) or not Lifetime.alive(state.seat) then return false end
    -- The actor controller owns this pose even while movement is disabled.
    state.actor.position=state.seat:TransformPoint(V(0,.08,0))
    state.actor.rotation=state.seat.rotation
    return true
end

function Control:open_camera()
    if self.shot then return end
    local main = assert(Camera.GetCamera(),"coaster needs the player camera")
    local object = U.GameObject("E3CoasterCamera")
    self.shot = { object=object, main=main, was_on=main.enabled }
    object:SetActive(false)
    local lens=object:AddComponent(typeof(U.Camera))
    lens:CopyFrom(main)
    lens.depth,lens.orthographic=main.depth+1,false
    lens.targetTexture=nil
    lens.nearClipPlane,lens.farClipPlane=.12,math.max(600,main.farClipPlane)
    self.shot.lens=lens
end

function Control:camera_pose(position, ahead, speed)
    local shot=self.shot
    if not shot then return end
    local delta=(ahead-position).normalized
    local up=V.up
    shot.lens.transform.position=position-delta*4.2+up*2.5
    shot.lens.transform.rotation=Q.LookRotation(delta*7+up*.75, up)
    shot.lens.fieldOfView=59+math.min(15,speed*1.6)
    if not shot.object.activeSelf then
        shot.object:SetActive(true)
        if shot.was_on then shot.main.enabled=false end
    end
end

function Control:stop_photo()
    local photo=self.photo
    self.photo=nil
    if not photo then return end
    if photo.native then pcall(UI.ShowNativeUI,photo.native) end
    if photo.game then pcall(UI.ShowUI,photo.game) end
    for _, canvas in ipairs(photo.canvases) do
        if Lifetime.alive(canvas) then pcall(function() canvas.enabled=true end) end
    end
end

function Control:photograph(hud)
    if self.photo or not self.shot then return end
    local photo={canvases={}}
    self.photo=photo
    local ok=pcall(function()
        photo.game=UI.HideUI()
        photo.native=UI.HideNativeUI()
        local canvases=U.Object.FindObjectsOfType(typeof(U.Canvas))
        for i=0,canvases.Length-1 do
            local canvas=canvases[i]
            if canvas.gameObject~=hud and canvas.enabled and canvas.renderMode~=U.RenderMode.WorldSpace then
                photo.canvases[#photo.canvases+1]=canvas
                canvas.enabled=false
            end
        end
    end)
    if not ok then self:stop_photo() end
end

function Control:RestorePlayerControl(actor, landing)
    local state=self.rider
    if not state or state.actor~=actor then return true end
    self:stop_photo()
    local shot=self.shot
    self.shot=nil
    if shot then
        if shot.was_on then pcall(function() shot.main.enabled=true end) end
        pcall(function() shot.object:SetActive(false) end)
        pcall(U.Object.Destroy,shot.object)
    end
    if not Lifetime.alive(state.object) then self.rider=nil; return true end

    for i=#state.colliders,1,-1 do
        local collider=state.colliders[i]
        if not Lifetime.alive(collider) or pcall(function() collider.enabled=true end) then table.remove(state.colliders,i) end
    end
    if state.locked and pcall(function() actor:Immobilize(false) end) then state.locked=false end
    if landing and not state.locked and not state.landed then
        state.landed=pcall(function() actor:Teleport(landing,state.rotation) end)
    end
    if (not landing or state.landed) and not state.locked and #state.colliders==0 then
        self.rider=nil
        return true
    end
    return false
end

return Control
end)()

local VerticalRules = (function()
local Vertical = {
    islands = { "main", "carnival", "east", "south", "pet_farm", "west", "north" },
    dock_approach_seconds = 2.4,
    dock_hold_seconds = 10,
    boarding_radius = 4.3,
    mushroom_radius = 2.1,
    mushroom_jump_seconds = 1.22,
    clearance = .22,
}

local function clamp(t)
    return math.max(0, math.min(1, t))
end

local function smooth(t)
    t = clamp(t)
    return t*t*(3 - 2*t)
end

local function mix(a, b, t)
    return a + (b - a)*t
end

local function distance(a, b)
    return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
end

local function tangent(a, b)
    local speed = 15 / math.max(.01, distance(a, b))
    return { x = (b.x - a.x)*speed, z = (b.z - a.z)*speed }
end

function Vertical.route(waypoints, decks)
    assert(#waypoints == #Vertical.islands, "sky route needs all seven island waypoints")
    local route = { legs = {}, docks = {}, seconds = 0 }
    local velocities = {}
    for i, island in ipairs(Vertical.islands) do
        local before, after = waypoints[(i-2) % #waypoints + 1], waypoints[i % #waypoints + 1]
        velocities[i] = decks[island] and { x = 0, z = 0 } or tangent(before, after)
    end
    for i, island in ipairs(Vertical.islands) do
        local next_i = i % #Vertical.islands + 1
        local a, b = waypoints[i], waypoints[next_i]
        local deck = decks[island]
        if deck then
            local first = route.seconds + Vertical.dock_approach_seconds
            local last = first + Vertical.dock_hold_seconds
            route.docks[island] = { opens = first, closes = last }
            local finish = last + Vertical.dock_approach_seconds
            route.legs[#route.legs + 1] = {
                island = island, a = a, low_y = deck.y + 1.05, start = route.seconds,
                opens = first, closes = last, finish = finish,
            }
            route.seconds = finish
        end
        local span = math.max(1, distance(a, b) / 15)
        route.legs[#route.legs + 1] = {
            a = a, b = b, da = velocities[i], db = velocities[next_i], span = span,
            island = Vertical.islands[next_i], start = route.seconds, finish = route.seconds + span,
        }
        route.seconds = route.seconds + span
    end
    return route
end

local function hermite(a, b, va, vb, t, span)
    local t2, t3 = t*t, t*t*t
    return (2*t3 - 3*t2 + 1)*a + (-2*t3 + 3*t2)*b
        + (t3 - 2*t2 + t)*span*va + (t3 - t2)*span*vb
end

function Vertical.balloon_pose(route, seconds)
    local phase = seconds % route.seconds
    for _, leg in ipairs(route.legs) do
        if phase < leg.finish then
            if not leg.b then
                local docked = phase >= leg.opens and phase < leg.closes
                local down = phase < leg.opens and smooth((phase-leg.start) / Vertical.dock_approach_seconds)
                    or smooth((leg.finish-phase) / Vertical.dock_approach_seconds)
                return leg.a.x, mix(leg.a.y, leg.low_y, down), leg.a.z, docked and leg.island or nil, leg.island
            end
            local t = (phase - leg.start) / leg.span
            local a, b, da, db = leg.a, leg.b, leg.da, leg.db
            return hermite(a.x, b.x, da.x, db.x, t, leg.span), mix(a.y, b.y, smooth(t)),
                hermite(a.z, b.z, da.z, db.z, t, leg.span), nil, leg.island
        end
    end
end

function Vertical.dock_wait(route, island, seconds)
    local window = route.docks[island]
    if not window then return end
    local phase = seconds % route.seconds
    if phase >= window.opens and phase < window.closes then return 0 end
    return (window.opens - phase) % route.seconds
end

function Vertical.landing_site(start, sites)
    local closest, best
    for _, site in ipairs(sites) do
        local d = (start.x - site.point.x)^2 + (start.z - site.point.z)^2
        if not best or d < best then closest, best = site, d end
    end
    return closest and start.y - closest.point.y >= 2.5 and closest or nil
end

function Vertical.parachute(start, landing)
    local dx, dz = landing.x - start.x, landing.z - start.z
    local length = math.sqrt(dx*dx + dz*dz)
    local height = start.y - landing.y
    return {
        start = start, landing = landing, side_x = length > .01 and dz/length or 1,
        side_z = length > .01 and -dx/length or 0,
        seconds = math.max(4.1, length/14, height/4.6),
        steering_range = math.min(10, height * .22),
    }
end

function Vertical.parachute_pose(glide, elapsed, steering)
    local t = clamp(elapsed / glide.seconds)
    local horizontal = smooth(t / .79)
    local sink = smooth(t)
    local sway = math.min(1, math.max(-1, steering)) * glide.steering_range * math.sin(math.pi*t)^2
    local start, landing = glide.start, glide.landing
    return mix(start.x, landing.x, horizontal) + sway*glide.side_x,
        mix(start.y, landing.y, sink), mix(start.z, landing.z, horizontal) + sway*glide.side_z, t >= 1
end

function Vertical.mushroom_pose(start, landing, elapsed, ground_launch)
    local t = clamp(elapsed / Vertical.mushroom_jump_seconds)
    -- A ground launch rises beside the cap before crossing over it.
    local lift = ground_launch and .26 or 0
    local horizontal = smooth((t - lift) / (1 - lift))
    return mix(start.x, landing.x, horizontal), mix(start.y, landing.y, t) + 12*t*(1-t),
        mix(start.z, landing.z, horizontal), t >= 1
end

return Vertical
end)()

local Vertical = VerticalRules
local Rewards = ExpansionRewards
local Registry = WorldRegistry
local Manifest = AssetManifest
local World = ExpansionWorld
local Control = RideControl
local Photo = ExpansionPhoto
local Hud = ExpansionHUD
local Lifetime = SharedLifetime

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
    hud:button("E4SkyReturn", "返回站台", x, screen.top, width, 56, Hud.peach, return_to_dock)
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
