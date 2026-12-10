---@id e3d72bad-f214-47da-948c-ecb30dd54bac
---@referenceName navigation_and_hud.lua
---@displayName 七岛星图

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
    link_star_dew = entry("星海露珠", "material", 99),
    link_wind_ticket = entry("疾风星券", "voucher", 99),
    link_melody_shard = entry("音律星片", "material", 99),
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

Registry.interconnect = {
    dew_seconds = 15, dew_yield = 2,
    fruit_width = 1.50, pet_reward = 10,
    song_seconds = 15, song_reward = 20,
    shop_tickets = { head = 2, trail = 3 },
    fruits = { "fruit_starberry", "fruit_cloud_pumpkin" },
    islands = { "main", "east", "carnival", "north", "west", "pet_farm", "south" },
    stops = {
        "主岛炼灯放愿", "云谷跑酷", "糖果岛过山车与钢琴", "北岛星轨竞速",
        "西岛解铃寻星猫", "萌宠农场种星果", "南岛垂钓探水晶洞", "归返祭坛唤醒星鲸",
    },
    plazas = {
        main = Registry.anchors.star_cat_square.position, east = point(127,10,-8),
        carnival = point(135,24,-135), north = point(3,32,-158), west = point(-132,5,1),
        pet_farm = point(-135,-4,135), south = point(0,-12,145),
    },
    west_cat = "sleeping_cat_03",
    south_pet = "sleeping_cat_04",
}

Registry.SKILL_AUDIO = {
    sfx_skill_dash_cast = {
        volume = .85, distance = 18, pitch_range = { .96, 1.05 },
        fallback = { "sfx_skill_dash_air", "cloud_jump_boost" },
    },
    sfx_skill_cloud_spawn = {
        volume = .85, distance = 20,
        fallback = { "sfx_skill_cloud_bounce", "cloud_jump_boost", "sfx_skill_dash_cast" },
    },
    sfx_skill_magnet_wave = {
        volume = .85, self_2d = true, nearby_volume = .30, distance = 15,
        fallback = { "lantern_perfect", "sfx_skill_cloud_spawn" },
    },
    sfx_skill_bubble_cast = {
        volume = .85, distance = 18,
        fallback = { "sfx_skill_bubble_pop", "sfx_skill_cloud_spawn", "cloud_jump_boost" },
    },
    sfx_skill_dash_air = {
        volume = .90, distance = 18, pitch = 1.12, dash_cast_pitch = 1.18,
        fallback = { "sfx_skill_dash_cast", "cloud_jump_boost" },
    },
    sfx_skill_cloud_bounce = {
        volume = .92, distance = 22, pitch_range = { .95, 1.08 }, cooldown = .60,
        fallback = { "cloud_jump_boost", "sfx_skill_cloud_spawn", "sfx_skill_dash_cast" },
    },
    sfx_skill_magnet_collect = {
        volume = .78, spacing = .07, max_cues = 8, voice_seconds = .20, tail_fade = .04,
        pitch = .95, pitch_step = .06, pitch_cap = 1.35,
        fallback = { "stardust_pickup", "sfx_skill_levelup" },
    },
    sfx_skill_radar_ping = {
        volume = .88, delay = .35, target_radius = 35,
        fallback = { "claw_prize_cat", "stardust_pickup", "sfx_skill_magnet_wave" },
    },
    sfx_skill_bubble_pop = {
        volume = .90, rainbow_volume = .95, distance = 22,
        fallback = { "sfx_skill_bubble_cast", "sfx_skill_cloud_spawn", "cloud_jump_boost" },
    },
    sfx_skill_levelup = {
        volume = .95, duck_gain = .75, duck_seconds = 1.5, duck_attack = .12, duck_release = .22,
        fallback = { "lantern_perfect", "sfx_skill_magnet_wave", "stardust_pickup" },
    },
    sfx_skill_cooldown_deny = {
        volume = .65, cooldown = .35,
        fallback = { "stardust_pickup", "sfx_skill_bubble_cast" },
    },
}
Registry.skill_bubble_friend_audio = { slot = "sfx_skill_radar_ping", volume = .85, pitch = 1.08 }

Registry.SKILLS = {
    {
        id = "skill_star_dash", name = "星尘冲刺",
        color = Registry.palette.peach, accent = Registry.palette.celadon,
        distance_m = 9, duration_seconds = .35,
        levels = {
            { badges_required = 0, cooldown_seconds = 4, air_dashes = 0 },
            { badges_required = 2, cooldown_seconds = 3, air_dashes = 1 },
        },
    },
    {
        id = "skill_cloud_pad", name = "棉花云跳垫",
        color = Registry.palette.cream, accent = Registry.palette.gold,
        model = "marshmallow_bounce_cloud", spawn_ahead_m = 2, bounce_height_m = 6,
        duration_seconds = 8, contact_cooldown_seconds = .6,
        levels = {
            { badges_required = 0, cooldown_seconds = 7 },
            { badges_required = 3, cooldown_seconds = 7, rainbow = true, slow_fall_seconds = 2 },
        },
    },
    {
        id = "skill_magnet_pulse", name = "星光磁吸波",
        color = Registry.palette.gold, accent = Registry.palette.celadon,
        model = "starlight_boost_ring", attract_seconds = .4, radar_radius_m = 35, radar_seconds = 4,
        levels = {
            { badges_required = 0, cooldown_seconds = 10, radius_m = 18 },
            { badges_required = 4, cooldown_seconds = 10, radius_m = 26 },
        },
    },
    {
        id = "skill_star_bubble", name = "派对星泡泡",
        color = Registry.palette.peach, accent = Registry.palette.celadon,
        spawn_ahead_m = 2.2, diameter_m = 2.2, duration_seconds = 8,
        hover_height_m = 1.5, hover_seconds = 4, friend_coins = 2, friend_cooldown_seconds = 60,
        levels = {
            { badges_required = 0, cooldown_seconds = 12, fireworks_multiplier = 1 },
            { badges_required = 5, cooldown_seconds = 12, fireworks_multiplier = 2 },
        },
    },
}

return Registry
end)()

local InterconnectRules = (function()
local Registry = WorldRegistry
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

return Link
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
    width=588, height=1269,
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
        [19968] = { 96, 34.000 },
        [19969] = { 97, 34.000 },
        [19971] = { 98, 34.000 },
        [19977] = { 99, 34.000 },
        [19978] = { 100, 34.000 },
        [19982] = { 101, 34.000 },
        [19990] = { 102, 34.000 },
        [20027] = { 103, 34.000 },
        [20048] = { 104, 34.000 },
        [20056] = { 105, 34.000 },
        [20107] = { 106, 34.000 },
        [20113] = { 107, 34.000 },
        [20116] = { 108, 34.000 },
        [20142] = { 109, 34.000 },
        [20170] = { 110, 34.000 },
        [20195] = { 111, 34.000 },
        [20202] = { 112, 34.000 },
        [20221] = { 113, 34.000 },
        [20809] = { 114, 34.000 },
        [20820] = { 115, 34.000 },
        [20837] = { 116, 34.000 },
        [20851] = { 117, 34.000 },
        [20892] = { 118, 34.000 },
        [20896] = { 119, 34.000 },
        [20914] = { 120, 34.000 },
        [20923] = { 121, 34.000 },
        [20998] = { 122, 34.000 },
        [21040] = { 123, 34.000 },
        [21048] = { 124, 34.000 },
        [21050] = { 125, 34.000 },
        [21151] = { 126, 34.000 },
        [21271] = { 127, 34.000 },
        [21315] = { 128, 34.000 },
        [21335] = { 129, 34.000 },
        [21345] = { 130, 34.000 },
        [21451] = { 131, 34.000 },
        [21457] = { 132, 34.000 },
        [21462] = { 133, 34.000 },
        [21487] = { 134, 34.000 },
        [21516] = { 135, 34.000 },
        [21521] = { 136, 34.000 },
        [21548] = { 137, 34.000 },
        [21560] = { 138, 34.000 },
        [21709] = { 139, 34.000 },
        [21796] = { 140, 34.000 },
        [22242] = { 141, 34.000 },
        [22270] = { 142, 34.000 },
        [22280] = { 143, 34.000 },
        [22312] = { 144, 34.000 },
        [22330] = { 145, 34.000 },
        [22343] = { 146, 34.000 },
        [22346] = { 147, 34.000 },
        [22363] = { 148, 34.000 },
        [22402] = { 149, 34.000 },
        [22443] = { 150, 34.000 },
        [22659] = { 151, 34.000 },
        [22812] = { 152, 34.000 },
        [22823] = { 153, 34.000 },
        [22825] = { 154, 34.000 },
        [22855] = { 155, 34.000 },
        [22909] = { 156, 34.000 },
        [23376] = { 157, 34.000 },
        [23433] = { 158, 34.000 },
        [23436] = { 159, 34.000 },
        [23453] = { 160, 34.000 },
        [23456] = { 161, 34.000 },
        [23467] = { 162, 34.000 },
        [23500] = { 163, 34.000 },
        [23545] = { 164, 34.000 },
        [23547] = { 165, 34.000 },
        [23567] = { 166, 34.000 },
        [23576] = { 167, 34.000 },
        [23614] = { 168, 34.000 },
        [23665] = { 169, 34.000 },
        [23681] = { 170, 34.000 },
        [23707] = { 171, 34.000 },
        [23736] = { 172, 34.000 },
        [24037] = { 173, 34.000 },
        [24039] = { 174, 34.000 },
        [24050] = { 175, 34.000 },
        [24065] = { 176, 34.000 },
        [24066] = { 177, 34.000 },
        [24120] = { 178, 34.000 },
        [24125] = { 179, 34.000 },
        [24179] = { 180, 34.000 },
        [24182] = { 181, 34.000 },
        [24187] = { 182, 34.000 },
        [24320] = { 183, 34.000 },
        [24341] = { 184, 34.000 },
        [24377] = { 185, 34.000 },
        [24402] = { 186, 34.000 },
        [24425] = { 187, 34.000 },
        [24459] = { 188, 34.000 },
        [24471] = { 189, 34.000 },
        [24515] = { 190, 34.000 },
        [24517] = { 191, 34.000 },
        [24700] = { 192, 34.000 },
        [24863] = { 193, 34.000 },
        [24895] = { 194, 34.000 },
        [25104] = { 195, 34.000 },
        [25163] = { 196, 34.000 },
        [25171] = { 197, 34.000 },
        [25214] = { 198, 34.000 },
        [25302] = { 199, 34.000 },
        [25343] = { 200, 34.000 },
        [25351] = { 201, 34.000 },
        [25423] = { 202, 34.000 },
        [25490] = { 203, 34.000 },
        [25506] = { 204, 34.000 },
        [25645] = { 205, 34.000 },
        [25910] = { 206, 34.000 },
        [25918] = { 207, 34.000 },
        [26085] = { 208, 34.000 },
        [26126] = { 209, 34.000 },
        [26143] = { 210, 34.000 },
        [26230] = { 211, 34.000 },
        [26262] = { 212, 34.000 },
        [26292] = { 213, 34.000 },
        [26376] = { 214, 34.000 },
        [26421] = { 215, 34.000 },
        [26495] = { 216, 34.000 },
        [26497] = { 217, 34.000 },
        [26522] = { 218, 34.000 },
        [26524] = { 219, 34.000 },
        [26641] = { 220, 34.000 },
        [26691] = { 221, 34.000 },
        [26825] = { 222, 34.000 },
        [26893] = { 223, 34.000 },
        [27597] = { 224, 34.000 },
        [27700] = { 225, 34.000 },
        [27728] = { 226, 34.000 },
        [27785] = { 227, 34.000 },
        [27827] = { 228, 34.000 },
        [27839] = { 229, 34.000 },
        [27849] = { 230, 34.000 },
        [27873] = { 231, 34.000 },
        [27874] = { 232, 34.000 },
        [27934] = { 233, 34.000 },
        [27966] = { 234, 34.000 },
        [27969] = { 235, 34.000 },
        [28014] = { 236, 34.000 },
        [28023] = { 237, 34.000 },
        [28165] = { 238, 34.000 },
        [28216] = { 239, 34.000 },
        [28286] = { 240, 34.000 },
        [28369] = { 241, 34.000 },
        [28526] = { 242, 34.000 },
        [28779] = { 243, 34.000 },
        [28783] = { 244, 34.000 },
        [28789] = { 245, 34.000 },
        [28843] = { 246, 34.000 },
        [28857] = { 247, 34.000 },
        [28860] = { 248, 34.000 },
        [28902] = { 249, 34.000 },
        [28909] = { 250, 34.000 },
        [29190] = { 251, 34.000 },
        [29233] = { 252, 34.000 },
        [29255] = { 253, 34.000 },
        [29392] = { 254, 34.000 },
        [29483] = { 255, 34.000 },
        [29615] = { 256, 34.000 },
        [29645] = { 257, 34.000 },
        [29664] = { 258, 34.000 },
        [29705] = { 259, 34.000 },
        [29748] = { 260, 34.000 },
        [29827] = { 261, 34.000 },
        [29916] = { 262, 34.000 },
        [30028] = { 263, 34.000 },
        [30142] = { 264, 34.000 },
        [30334] = { 265, 34.000 },
        [30343] = { 266, 34.000 },
        [30382] = { 267, 34.000 },
        [30415] = { 268, 34.000 },
        [30456] = { 269, 34.000 },
        [30457] = { 270, 34.000 },
        [30707] = { 271, 34.000 },
        [30721] = { 272, 34.000 },
        [30722] = { 273, 34.000 },
        [30913] = { 274, 34.000 },
        [31048] = { 275, 34.000 },
        [31085] = { 276, 34.000 },
        [31181] = { 277, 34.000 },
        [31283] = { 278, 34.000 },
        [31354] = { 279, 34.000 },
        [31389] = { 280, 34.000 },
        [31454] = { 281, 34.000 },
        [31456] = { 282, 34.000 },
        [31548] = { 283, 34.000 },
        [31629] = { 284, 34.000 },
        [31661] = { 285, 34.000 },
        [31665] = { 286, 34.000 },
        [31958] = { 287, 34.000 },
        [32034] = { 288, 34.000 },
        [32456] = { 289, 34.000 },
        [32466] = { 290, 34.000 },
        [32654] = { 291, 34.000 },
        [32771] = { 292, 34.000 },
        [32819] = { 293, 34.000 },
        [32932] = { 294, 34.000 },
        [32982] = { 295, 34.000 },
        [33030] = { 296, 34.000 },
        [33457] = { 297, 34.000 },
        [33639] = { 298, 34.000 },
        [33683] = { 299, 34.000 },
        [33719] = { 300, 34.000 },
        [33804] = { 301, 34.000 },
        [33909] = { 302, 34.000 },
        [34255] = { 303, 34.000 },
        [34425] = { 304, 34.000 },
        [34588] = { 305, 34.000 },
        [34913] = { 306, 34.000 },
        [35199] = { 307, 34.000 },
        [35265] = { 308, 34.000 },
        [35266] = { 309, 34.000 },
        [35299] = { 310, 34.000 },
        [35832] = { 311, 34.000 },
        [35868] = { 312, 34.000 },
        [35895] = { 313, 34.000 },
        [35930] = { 314, 34.000 },
        [36134] = { 315, 34.000 },
        [36187] = { 316, 34.000 },
        [36305] = { 317, 34.000 },
        [36339] = { 318, 34.000 },
        [36393] = { 319, 34.000 },
        [36710] = { 320, 34.000 },
        [36712] = { 321, 34.000 },
        [36798] = { 322, 34.000 },
        [36807] = { 323, 34.000 },
        [36816] = { 324, 34.000 },
        [36820] = { 325, 34.000 },
        [36865] = { 326, 34.000 },
        [36895] = { 327, 34.000 },
        [36898] = { 328, 34.000 },
        [36930] = { 329, 34.000 },
        [37239] = { 330, 34.000 },
        [37266] = { 331, 34.000 },
        [37319] = { 332, 34.000 },
        [37329] = { 333, 34.000 },
        [38035] = { 334, 34.000 },
        [38050] = { 335, 34.000 },
        [38075] = { 336, 34.000 },
        [38083] = { 337, 34.000 },
        [38107] = { 338, 34.000 },
        [38134] = { 339, 34.000 },
        [38182] = { 340, 34.000 },
        [38271] = { 341, 34.000 },
        [38381] = { 342, 34.000 },
        [38598] = { 343, 34.000 },
        [38646] = { 344, 34.000 },
        [38706] = { 345, 34.000 },
        [38899] = { 346, 34.000 },
        [38901] = { 347, 34.000 },
        [39030] = { 348, 34.000 },
        [39034] = { 349, 34.000 },
        [39046] = { 350, 34.000 },
        [39057] = { 351, 34.000 },
        [39063] = { 352, 34.000 },
        [39118] = { 353, 34.000 },
        [39134] = { 354, 34.000 },
        [39532] = { 355, 34.000 },
        [39547] = { 356, 34.000 },
        [39640] = { 357, 34.000 },
        [40060] = { 358, 34.000 },
        [40100] = { 359, 34.000 },
        [40120] = { 360, 34.000 },
        [40144] = { 361, 34.000 },
        [40482] = { 362, 34.000 },
        [40644] = { 363, 34.000 },
        [40784] = { 364, 34.000 },
        [40863] = { 365, 34.000 },
        [65292] = { 366, 34.000 },
        [65306] = { 367, 34.000 },
    },
    data={
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8H8BA/D/8P/wHAgPBfD/8NcHCwHQCQ8K8DAKDvD/8NYEHw0DwAgPCfARBAoMDQ5PDgwKBfAB",
        "BA8C8P/w1gMNDw4CsAgPCPAQBN8K8AADDwPw//DXAQ0PC7AIDwjwEAkPDAMBYAIFDg8FwAIvBPAXAy8C8P/wrAMfBaAHDwjwBQECAXAJDwegBg8L",
        "wAIvBPAXAy8C8P/wrQkPCqAHDwjwBQYPC3AJDwegAR8BsAIvBPAXAy8C8P/wrQQPDqAHDwjwBQUPC3AJDwewDg8EsAElAfAXASUB8P/wrg4PApAH",
        "DwjwBQQPC3AJDweAEQALDwfw//DrDQ8EkAcPCPAFBP8HCwAJCAHw//DrDA8FkAcPCPAFBA8OfA4PDnwNDwrw//DvCw8FkAcPCPAFBA8LcAkPB3AF",
        "Dwrw//DvCw8FkAcPCPAFBA8LcAkPB3AFDwrw//DvCw8GkAgPCfAFBA8LcAkPB3AFDwrw//DoEUAMDweQCA8JQAIB0AQPC3AJDwdwBQ8K8P/w6AsP",
        "DQoHAwADBAKQAgMCAAMHCw4PCdAEDw58Dg8OfA0PCvD/8OcDXw4LBgGQAgYKDk8OAsAE/wcK8P/w6QIEBgkMPwsGATABBgw/DQoGBALgBA8LcAkP",
        "B3AFDwrw//DuAQQJDh8OBxEIDi8LBgLwBAQPC3AJDwdwBQ8K8P/w8gQKHx4fCwYB8AcEDwtwCQ8HcAUPCvAsASYB8P/wswQ/BfAIAwAEDwtwCQ8H",
        "cAUPCvAsAy8C8P/wsgQODwsMDw4E8AcNDAYPC3AJDwdwBQ8K8CwDLwLw//CxBR8JEAkfBfAFAw4vDn0ODw59Dg8K8CwDLwLw//CwBR8HMAcfBPAF",
        "AQj/CAzw//DwAg4PB1AJDw4C8AYDDQ8OA2AFHwZgAQLw//DwDA8LcAwPC/AHAQofBmAEHwbw//D3Bw8OAnADHwbwCAcfBmAFHwTw//DvCw5NHw6d",
        "Dg8OTQ4P8AIGHwZgBw8OA/D/8O4L/w3wAwYffR8OAvD/8O0CAaABDg8HoAEC8AQJrw0C8P/w+goPDfASAQ4PC3AB8P/w+gUfBfATBh8G8P/w/yAE",
        "DQrwFQoGAfD/8P8wEfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wTAHwCQHw",
        "BgQCIAoHAbABCLAFBwKQAgsFsAEJ8AIHDAgwAgsFsAEKAZABDAHwCQMMCPA5Bg4vDgsD8AYB8BMbBvB7DA0ODQoC8B0CDw7wEAUMDh8OCgLgBw8L",
        "BwLwBQYOB/AFDQ4DAAcfDggBgAEMDweQAQ0fCgNgAQwfDQaAAQwPCPABBw8IMAsfDQaAAQwPCpANDwgwBQTwAgIOHwXwFQIGAvAQCl8OAfACAQ4v",
        "ChADAdABErANDwfwAQMOLw4LAcADAvEKAgPwCQIBwAES8AgCEAFPCvAQCw2sDQ8N8BAJXw3QAw4/DAYB8AAEDB8N8AQHDw4CAAQJDh8NBWACDQ8O",
        "BZACCQ4vCQFAAQUKLwwDUAINHwbwAQYPCCABBgsvCwJQAgwPDgSQCA8OARAGHwXwAQkvC/AUCS8E8A8GBRMCBh8G8AIDTwcA/wIIsAwPBvABBh8O",
        "DR8JwP8OsAUCkAL/AQigCgkFAXAHDwUAAQIBAAUPDEAFDAOQBg0KBwQBcAvfDPAQBQQCEQUfBOACBgovDgfABAsfDggB8AMCDg8HMAEGDR8JQAUO",
        "Dw0D0AQLHw4GYAEIDh8FMAQODw0DsAoCMAYPCFACCA4PDgUwBA4PDQKgAQ4PCBACDB8HoAgBEAEfBg4PAfASCz8OAfAUCg8K8AICBAIABw8MAP8C",
        "CLALDwbwAREgBg8LwP8OoAMfDgwJBgNAAg8ePQ4PDk0ODwigDi8NCQUBMAkPDgEwAg8MQAoPCJAKTwwJBQEwCw8DIAEPDjACDwzwFgwPB/ACAQUM",
        "Hw0DcAEHDR8NBwHwBQoPDHAIHwoQAQkfDAHwAQMLHwlwAQofBgABCR8LAbAJDw4EIAYPBzABIAILHwUQBx8LAcAHDw4gAQofBoAHDwwBAAYPDgAK",
        "DwPwEQkfBwIODwXwFAYPDfAGAR8BAmAIDwlQEbALDwUgAQy7CTAFDwvAAgHwCgECoAUMDV8MCQUCcAUPCvACAQkLDk8MCAMQDA8IMAIPDDACHwKQ",
        "BAYICw1PDAgDAAsPAyABDw4wAg8MsAECAfADERAIDwrwBQQNHwNgDB8LBfAHBR8DgAUfBwALHwfwBQcfCoAIHwMHHwfQAwwPDgMQBg8HIAMOBTAJ",
        "HwMHHwfgAR8EMAkfBmACDg8KEAoPCQAIDwbwEAUfBxAJDwnwFAMfAfAGDA8EcAgPCfAECw8FMM8LMAUPC/AqAgQHCQw/DQRQBQ8K8AYBBAcKDi8N",
        "BwMPDgEgAg8MMAgPCvAAAQUJDC8OAAsPAyABDw4wAg8MsAT/BgwQBQ8M8AcIBHAECQPwCAIOHwiQBg8OAgMMA/AHBA4PCIALDwwACQPwAAEKDw4C",
        "AAYPBxADDg8KQAsPCwELA/ABCw8IQAkfBFALDw4BEA0PBQAGDwfwEA0PCyAGDwzwFR8DsAMMBwNQCQ8HcAgPCfAECw8FMB+ABA8LMAUPC/AwAwcK",
        "DgVQBQ8K8AsDBwsPCwAJDwggAg8MIAEODwTwBAEFCQwACw8DIAEPDjACDwywBP8GDBADDw7wAQcNDPsCDA0E8AMMDwwfA5AMDwfwCwQfBHACHwPw",
        "BAkPDQEGDwcABA4PClACHwPwAwcPC1AKDw4CMAYfBRACHwIABAnwEAUfAiADH5ABAgHwAgESIA0PBbAHLw0IAyAHDwhwCA8J8AQLDwUwH4AEDwsw",
        "BQ8L8DQBUAUPCvAOAQQAAg8NIAIPDCAHDwzwCgsPBCABDw4wAg8MsAECAfADAQIQAh/wAQb/BgPwAgkPDgEIDwxACg0HEAcPDCAEHQGwAkAhBw8N",
        "MAoOBxAMDwcQAh8D4AsPCQUPFx8IIAkMBhAMDwcQAR0DwAQfUAEMDwwgAw4PCSAEDw7wFAwPCTABDwiQBP8GCiALDwewBAgMPwwGAAUPCnAIDwnw",
        "BAsPBTAfgAQPCzAFDwvwARHwAxHwDQIBMAUPCkAR8AsLDwQQAg8MIA0PBPAKDA8FIAEPDjADDw7wFx8B8AAFDwxgBg8KcA4PA/ABBx8DAAENDwcw",
        "Cg8HEAMPDiADH7ADDQcwBQ8OAA0PBiAKDwYQCA8KEAEfAuABDA8IDw4PDgQwCg8GEAgPCiAfAsABHwJQAg4PCAABDA8NASAGDwzwEwQfAkAEoAT/",
        "BgogCQ8J4AEFCQ4PDgAEDwxwCA8J8AQLDwUwH4sMDwswBQ8L8AEL/wUK8AARcBEADd8IwBFwERAGDwgQAg8MEAcPC+ABcBEAETABDw4wAQMC8BcO",
        "DwPwAAUPDGAGDwpwDg8D8AEFDwYgBB8CIAkPBhABHwEQAg8OsAUPDgIgBA8NAAYPDSAJDwYQBg8MIB8B8AACHh8LAkAJDwYQBg8LIB8C0A0PBWAG",
        "HwMJDw4CMAgPC/ATCA8L8AIBAgHwAwECIAcPCvADBAkAAw8NcAgPCfAECw8FIAHPDDAFDwvwAQoPDmwfDWwODwnwAAafDQANDj0ODw49Dg8IwAif",
        "CxADDw0QAg8MAAEODwPgDI8IEgEwAQ8OUAECAeAK/gUfBPAABQ8MYAYPCnAODwPwAgJACg8KIAkPBiAfAhACDw7ACw8KIAMPDBANDwQQCQ8FEAUP",
        "DCAfAfABBx8JYAkPBRAFDwwgDg8B0AsPB3AKDw4fBUAJDwnwEwwPBjAC8BgGDwzwBgIPDnAIDwnwBAsPBTABsAEwBQ8L8AEKDwdgDA8DYAgPCfAA",
        "BQ8NGg0PCxoPDWAFDwrwBAcPDRoODwsKCw8LIAgEEAIPDBAECPAACw8LCg0PDAoMDwcJ/wEF4Ar/BwXwAAUPDmsNDw57HwPwCAMfAxAJDwYgHwIQ",
        "Ag8OwAIODwIQAw8MEAkPCRAJDwUQBA8MIB8BoAYODTwfDTwNDgQJDwUQBA8MIA4PAdAJDwlwAQ4fCFAKDwjwEgEfAiAEDgjwFwQPDfAGAQ8OEAFA",
        "CA8JQAHQCw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAEBg8HEAsPAQABDwtgAg8M8AQKDwIACA8EAAUPBwgsKwwfSxwNBeAJ",
        "DwnwBBHwAAX/BgPwCQsPChAJDwYgDg8CEAIPDtAIDwkQAw8MEAUPDhAJDwUQBA8MIB8BoAbvBAkPBRAEDwwgDg8B0AcPCnACDR8BUAsPB/ASBQ8N",
        "IAcfDgHwFgMf0BFgHxAfTg9OHwLACw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAEBg8HEAsPAQABDwsAAw5NH00J0AoPAgAI",
        "DwQABQ8HAAMCMAEPDvAICQ8JoAHwCgUPDGAGDwpwDg8D4AIBcAMfAgAJDwYgDg8CEAIPDtACDw4QAw8MEAEfBAAJDwUQBA8MIB8BoBFABg8HQAIB",
        "CQ8FEAQPDCAODwHQBg8LYAEMLwVQDA8G8BIIDwoAAQofDQPwAQHwBQIfAcALnwEA7wLADP8KC/ABCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw1gBQ8K",
        "8AQGDwcQCw8BAAEPCwACzwnQCg8CAAgPBAAFDwcEDgwBIAEPDvAICQ8JkAUfDQgB8AYFDwxgBg8KcA4PA+ALvwkACQ8GIA4PAhACDw7gDA8FAAMP",
        "DCAMDwgACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B0AUPDGALDw4IDwxQDA8G8BIKDwcFDh8JAfACDP8IA8AIDw4tDg8ODQ4CAAIBMAgPCTAB",
        "AtALDfwJC/ABCg8NbA4PfA4PCfAABA8JEAkPAxAPDQAFHSwNDw48DQzQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPBwENDwkgAQ8O8AgJ",
        "DwlgBAkACT8I8AYFDwxgBg8KcA4PA+ALDo0ODQMACQ8GIA4PAhACDw7gBw8IAAMPDCAFBgEACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B0AQP",
        "DVAKDw4DAQ4PBEANDwXwEgwPDR8MA/AECR+9Dh8OPQ4PBcAHDwogBQ8LkAgPCfAxCv8FCfAABJ8NAAXPDNAGnwsAAQ8NgAYPCdAKjwcAAg4PAxAB",
        "Dw4wARLwAQkPCTADCA0fBwIAAQgPDfAGBg8ObA0PDnwfA/AOCQ8GIA4PAhACDw7gAgMQAw8MYAkPBRAEDw0gHwGwAQ08DQ8NPA0CAAkPBRAEDwwg",
        "Dg8B0AMPDkAJHwUQCQ8JQA0PBfASDh8NBfAGBg8NwA4PBfAEBQ8LIAMPDJAIDwnwCBHwABHwBQoPB2AMDwNgCA8J8AAEDw0aDQ8LGg8NAAQPCiAF",
        "DwogAw8M0AYPDBoODyoPCwABDw2ABg8J0AoPGg0PCwoMDwcQBs8M8AEJDwkQCg4/CwUgAR8B8AUH/wYE8AcJAUAJDwYgHwMQAg8O8AMDDwxgCQ8F",
        "EAUPDSAfAcDPAgAJDwUQBQ8NIA4PAdADDw4wCR8GIAMPDkANDwXwEQEvCvAHAx/ACw8I8AQEDw0gAg8OkAgPCfAIBP8CBfAFCg8HYAwPA2AIDwnw",
        "AAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAMDw6MDQvwAQkPCRAGDw0JBQFQDQ8E8AURcAYP",
        "CoACAeABUAgPC0AJDwYQAR8EEAIPDrAHDUwNDw5MDQEJDwUQBg8OIB8BwA8OIAYPByAMDwIACQ8FEAUPDSAODwHQAh8gCR8GQA4PBDANDwTwEQIP",
        "Dg0PCfAGAR8CsAgPDPAEAg8OMB8BgAgPCfAIBA8O2w4PBfACBgMACg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQAB",
        "DwsAAQ8NgAYPCdAKDwIACA8EAAUPByAFDw3wDAkPCSABkAsPBfAPBg8K8AkECwEwAx8FQAkPBhABGQMQAg8OsAjvAQkPBRADFiAfAcAPDiAGDwcg",
        "DA8CAAkPBRAFGiAODwHQAh8QCR8HUAkPCTANDwTwEQMPDQIODwfwBg4PBLAFDw7wBAEfASANDwKACA8J8AgDDw3QCw8F8AEFHwUKDwdgDA8DYAgP",
        "CeAFBg8JEAkPAxAPDQAEDwogBQ8KIAMPC8AGBw8HEAsPAQABDwsAAh+NDg8JwAcKDwIACA8EAAUPBzANDwMwAggF8AQJDwnQCw8ZDQ8MA7ABAgGg",
        "Bg8KsAECAZAMDwwBEAINDwkgAgEACQ8GcAIPDrARAAcPBxAKDwMwAQAJDwVwHwHADw4gBg8HIAwPAgAJDwVwDg8B0AIfEAYPB2AFDw0wDQ8E8BED",
        "Dw0ABB8E8AUMDwawAh8D8AQODwIgDA8EgAgPCfAIAw8N0AsPBfABAgsfDg8ObR99Dg8J0AUvDRsNDysPDQAEDwogBQ8KIAMPC7AHLw0bDg8rDwsA",
        "A88KsAsvGw0PDAsMDwcQAwkEARACEAMPDgLwAwr/Bw6wA/8OBZADDQ8MEQwPDAEgHAEJDwZwAg8O4AcPBxAKDwNQCQ8FcB8BwA8OIAYPByAMDwIA",
        "CQ8FcA4PAdABHyACcAEfAiANDwTwEQQPDBAIDw4B8AQKDwjADQ8G8AQMDwQgCg8GEAMBQAgPCUABAvABAw8N0AsPBfADB/8HCuAMrw4ABM8LsAEN",
        "rwwQAZARArAErwgQCA8HIAsOAgAJDwrwAwsOPR9tDi8JBAIACg8FoAMOHUwNDw5sDR9cHQ4FoAINDwwCHAEgCQ8OAQm/DuAHDwcQCg8DUAm/AcAf",
        "KwwPDSsODwIACb8C0AEfwA0PBiANDwTwEQUPCyAMDwvwBAgPC8AKDwrwBAsPBSAJDwcAAf8ADfABBP8CBfAEBA4PCXAHDw0BUBHgAQ4PBCAMDwMA",
        "EQAEDw4rDQ8OKwwPC8ADDw4CEAEeAQAR8A0HDwwgDQ8CABEAAQ4PAhABDw4QAQ4PBPAIDQ8HQAYfCQIwBQ8J8AQEDwxgBA8M8AYBDQ8KESAFHwQA",
        "CQ0sHw1MDeAHDwcQCg8DUAgsDQ8OXALAzwIACQ0cDQ8OTA0C0AEfAbAKDwogDQ8E8BEFDwsgAx8G8AMHDw7ABw8N8AQKDwcgBw8JAAEfzg8N8AEE",
        "DRy7LAXwBQMODwlwCA8M8AgFDwwgBA8KMAQPCiAFDwogAw8L0AcPCyAGDwggAeARsAwPBhAFDwowBw8KIAYPCSAGDwzwCAcPDgEgCg8NBFACDgXw",
        "BAQPDGAEDwzwBwIODwcgAx8FYAwPBvAFBw8HEAoPTQdAAw8OAfADDw4gBg8HIAwPAkAEDw7wBQEfAbAHCQQgDQ8E8BEGDwwwCg4F8AMDFwGwBB8B",
        "8AMJDgggBQ8KEAHgAfArBA4PB3ALDwnwCAoPBiANDwMgBA8KIAUPCiADDwvgDA8EEAEeARAJD94PBbADDw0gDQ8CEAEODwIgDQ8CIAEODwTAAYAC",
        "BQIgCw8NAmABAvAFBA8MYAQPDPAIBR8DAAIODwdwBg8M8AUHDwcQCl8IUAsPB/ADDw4gBg8HIAwPAlANDwXwBAIfAfACDQ8F8AAC8AAGDw0wAgHw",
        "FAEfBPAJBA8MkAELB/AyBR8EYAIODwXwBwMPDSAGDwkgBA8KIAUPCiADDwvgBA8MIAgPBxAJ/wAFwAoPBhAHDwkQARYgBg8KQAgPC8ANDg0cCxoZ",
        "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",
        "BAsPA0AODwEwH0AGDwnwAwsPB3AFHwfwBR8DIAUNHwZABw8IUAUPDcD/DgHQCv8FCfABAR8BAAMPCyABEAMJDg8OBhACCh8OCQTwAAX/BAXwAQef",
        "BQABBAkvDQUwBg8K8AEIDwlABw8LMAwPBjALDwfAAg8NEAMPCxALDwMABA8NIAoPCCAFDwzwAh8CQAIfkAUPDPACCw8G8AALDwvwBA4PA0AH7wfw",
        "AQ4PA1AfAjAJDwsODw0D8AMLDwNADg8BMB9ABg8J8AMLDwdgAQ4PCvAGHwMwAQofCTAHDwhQBQ8NwA8dnA0frB0PAZADCwUBCQ2sDmwNBBABBPAC",
        "Aw8LcAEHDg8MCB8MBfADBQ8M8AANDwXwAQcPB1AKDwUwAQcOHwsCEAUPC/ABCA8JQAYPCjAKDwgwCg8H0A8OEAMPCxALDwMABA8MIAgPCSAFDwzw",
        "Ah8CQAIfkAUPDPACCw8G8AACHwbwAw4PA0AH7wfwAQ4PA1AfAiABDg8CAw0PDgTwAgsPA0AODwEwH0AGDwnwAwsPB2AKDwwB8AYfA1AGDg8LARAH",
        "DwhQBQ8N8AoBH/AJCx8OCgSAAQsOAmACBwwfArACCSgJDw0oB1ABCx8OBPAFBQ8M8AANDwXwAQcPB1AKDwVQAQgvCAAEDw3wAQgPCUAGDwowCQ8I",
        "MAoPB9AODwEAAw8LEAsPAwADDwwgCA8KIAQPDMACASAfAhABAgECH5AFDwywAQ8OLR8OHQ4PCbAIDw4BwAIBIA4PAwABEgARsAoPB7ACASAODwMQ",
        "AQIBAB8CIAQPCxABCh8GsAIBIAsPAxABAgD/AAnwAwsPB1AEHwPwBx8DYAMODwsBAAcPCFAFDw3wCgEf8AkGCg4vDAVQBA0PDgRABQs/DgiwA58L",
        "BA4FIAMODw4PCPAFBQ8M8AANDwXwAQcPB1AKDwVwAgsPCwADDw7wAQgPCUAGDwowCQ8IMAoPB9ANDwIAAw8LEAsPAwADDwwgBw8KIAQPC7ACvwUC",
        "H5AFDw2wAb8JAAGQAQ4PCLACv+AKDwegAr8HAB8CIAkPBjAKHwKQA68LAQ1cH1wNCfADCw8HUAwPCfAIHwNwAg0PCgAHDwhQBQ8N8AEKix+rDAbg",
        "AwgOHw0GEAIKHwsCIAEHDS8LBgPQAg8MUAMPCwcfCAADHgQCDA8K8AQFDwzwAA0PBfABBw8HUAoPBZAGCAACH/ABCA8JQAYPCjAIDwkwCg8H0AwP",
        "AgADDwsQCw8DAAMPDCAHDwogBA8LsAIPDi0fPQ4FAt8NwAIBIAsPBiAhH54vAqACDj0fPQ7gCg8HoAIPDi0fPQ4HAB8CIA0PA0ALBaADDx4dHw4N",
        "HgtwH/ALCw8HQAQPDgHwCB8DgAIODxcPCFAFDw3wAQ3/BwfwAgULHw0EAh4GIAEIDh8MBgHwAQIPDFADDwsAAw0PCh4DIAsPCvADBh/+AB8G8AEH",
        "Dw1cDg8FwAIf8AEIDwlABg8KMAgPCTAKDwfQDA8DAAMPCxALDwMAAw8MIAcPCiAEDwvwAh8CQAPfDvACCw8GQAHfB/ACDg8D8AMKDwfwAQ4PA1Af",
        "AhABH0AR8AILDwOwH/AEAgFADA8HQAsPCJABAsAfA5AEHwsPCFAFDw3wAQwPBGAIDweQEfAEAwsfCgMBIAUOHwoD8AQCDwxQAw8LEAELDw4CMAEL",
        "DwrwAgb/BAbwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsPAwADDwwgBw8KIAQPC/ACHwJQATAJDwhQAvACCw8GUAIBoALw",
        "Aw4PA0ACAbAKDwfwAQ4PA1DfCPACCw8DUAFAH0ARsAL/DgKwHwMQAXAILwggEQAFDw3wAQwPBGAIDwfwEgUNDw0EAAEKHwkC8AYCDw5ZCg8LIAEM",
        "nwTwASHwACHwARFwAXADDg8DEAEfAvAACA8JQAYPCjAIDwkwCg8H0AsPBAADDwsQCw8DAAMPDCAHDwogBA8L8AIfAqAJDwjwCQsPBtAGBfAHDg8D",
        "QP8AB/ABDg8DUB8NjA4PCPACCw8DQALfB7ACH04v/gIfArAfAxAN/wELAAUPDfABDA8EYAgPB3ABAvADETABCR8JDQ8MBFAB8AEDnwwwAg4PCUgJ",
        "BvA7Ag4PCzAfAvAACA8JQAYPCjAJDwkwCg8H0AsPBAADDwsQCw8DAAMPDCAHDwogBA8L8AIfAqAJDwjwCQsPBsACDg8E8AYODwNA/wAI8AEODwNQ",
        "HwKACQ8H8AILDwNAAR+bDQ8GwAFQCw8H8AMBwB8DEA3/AQsABQ8N8AEM/wUL8AMGXwkFDh8IA28J8AIBgAFABw8K8AUCAfAKAQKgAw69CjACDQ8L",
        "ATAfAvAACA8JQAYPCjAJDwowCg8H0AoPBAADDwsQCw8DAAMPDCAHDwogBA8L0BEQHwIQEWAJDwjwBQcOHR8OHQ4MAAcCUAwPDEAJAbASEA4PAwAB",
        "AgEAAkABHwJAEsAREA4PAxAREB8CgAkPB9ABAhALDwMAAQIQAQ8OkAkPBvAECw8H8BEfAxACkAcPCDABAAUPDfABDA8Lag0PDHoLCeAGDQkABAhH",
        "BQAFDwsAAQhHCAUACA0H8AEBMBEABgwLEAIFMBHwAP8OApADzwsgAw0PCwFAHwPwAAgPCUAGDwowCQwJMAoPB9AKDwQAAw8LEAsPAwADDwwgCA8L",
        "IAQPC9AJjwtgCQ8I8AUHjwwFDw0CMAoPDgIwCw8IsAmPBGABHwLwBAmPCRAfAoAJDwfQB38OIA8OkAkPBvAECw8HIAHwDR8DwAgPCFAFDw3wAQwP",
        "BGAIDwfwCQYPC5AEDwugCQ8H8AADXwoABw8LAANvBfAAH24vXh9+HwKQAQIBABEgDA8BEBEABA4PCgFQHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQ",
        "Cw8DAAMPDCAGCgggBA8LwAQIjQtgCQ8I8AQHEXABBA4PDgIQCQ8OAyABCx8MAZAECX0OBCAICgMAAR8CAAMLBeAFCI0IEB8CgAkPB8AXHUwdIA8O",
        "kAkPBvAECw8HEAEODAXwCx8EwAgPCFAFDw3ABwEQDA8EYAgPB/AJBQ8LAAMINwgGAAQPCwABCEcIBQAJDwawBg4KAAEWJQYEAAYPCwABFjUGAgAJ",
        "DgewAXAODwVQDQ8GcAHgBg4GEAcPBxAFDgQCDglwHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQCw8DAAMPDIAEDwuwBQ8G8AEJDwhQARKQBg8JoAMN",
        "Dw0SHgQgAQwfCaAFDwbADA8GAAEfAgAFDwzQCA8HsB+dDg8HsAYPBrDfBvAECw8HEAkvDQbwCAEfBMAIDwlQBQ8NsAcPDQIADA8Lag0PDHoLCeAE",
        "DwsABl8KAAQPCwACbwkACQ8GsAYPCxABQAEABQ8LEAFAEQAKDwbwBAQPDgFQBg8N8AgKDwUQAQ8NEAoPDRGAHwPwAAgPCUAGDw6sDg8H0AoPBAAD",
        "DwsQCw8DAAMPDIAEDwywCh8D8AAJnwiQCB8EoAINDw0BAwQgAQwfBrAKHwOgAR8CAAEfAhANDwTABx8EoN8HsAgPDgKgH5sNDwbwBAsPByAECi8N",
        "BvAGAh8FIAGABgkGUAUPDbAEDg8OAgv/BQvgBA8LABFAAQAEDwsQAVABAAkPBrAFDwsAA18KAAUPCwADbwUACg8G8AQIDwpwDQ8F8AYBDg8BIAsP",
        "BAABDQ8HkB8D8AAIDwlAB+8I0AoPBAADDwsQCw8DAATPDLABDQ8M8AAJnwigCw8NsAIODwpACg8OBMABDQ8MoAYPDBABHwIQBg8L0AsPDaAfAoAJ",
        "DwfADA8LoA8OkAkPBvAECw8HQAEGDR8MBPAEARUCEAUOBfABBQ8NwAMODw0MDwRgCA8HcAEC4AQPC5AEDwugCQ8GsAQPCwABFiUGBAAFDwsAARY1",
        "BgIACg8G8AQODwVwBw8L8AYGDwowBg8JEAUPDgGAHwPwAAgPCUARIAQPDlAh0AoPBAADDwsQCw8DAAQNLA0fXAvAAg4PBWABAlAJDwhgEaABDg8H",
        "YAECIAQfBiAHHwTgAg4PBVABAhAKDwcQAR8CEAEODwLAAQ4PBmACAQAfAoAJDwfAAg4PBVABAhAPDpAJDwbwBAsPB2ABBw4fCQHwBwENDwvwAQUP",
        "DdACDS8EYAgPB/AJBf8MBrAEDwuQBQ8LoAoPBvADBg8NgAIfAvAFBg0EMAMPDSAMzwPwAAgPCaANDwTwBgoPBAADDwsQCw8DUAEODwPwBAefC1AJ",
        "DwjwBQWfDDAIDw4CAAUfBfABB58AAR8BEAEfAiAJDwjQBp8HAB8CgAkPB9AGjw0AAQ8OkAkPBvAECw8HgAEKHw0E8AYJDw4C8AEFDw3gAg4fBGAI",
        "DweQEcAFDKsMDw67DAewBf8MBtACASAMDwiQCw8IIAEC0BFwBSEABs8EoAEwCA8JoAgPCfAGCg8EAAMPCxALDwNgCQ8J8AQBDh9eDwtQCQ8I8AYN",
        "H14PDEAMDwoDDg8G8AIBDh9OHwAHDwogAR8CIAQPDeANH24GAB8CgAkPB+ANDw49Hg0AAd8G8AQMDwegBQ4fCPAEBB8FEAIB0AUPDfAABP8IBfAK",
        "BA8L8AoECagKDw24CQXAAv8K0Ai/CQABHwKAEaAHHx4vHh8FUAQPDvAGCg8EAAMPCxAMDwNgBA8O8AUHDw1gAVAJDwjwBgUPDmABQAMfDg8I8AQH",
        "Dw1QAQALDwQgAR8CMA4MAtAFDw4BcB+dDg8I4AYPDXACDRwbDg8MKywG8AQMDwewAgsfBfACAg4PCSAL/wEO8AEHHwxrDB8MWxwNBfAAAgFwBA8L",
        "kBHwCwUPC/ALAg8efQ4fDn0eD9AIHSwODw4cHQkQCw8H8AYHrwYCQAEfA2ABArAKDwQABA8LEAwPAxFAAR8DQBHQDg8FwAoPCPAHDQ8GwAkfCvAG",
        "Dg8FcAQwAR8CMALwAQ4PBmAB3wjwAA0PBMAJDwjwCwwPCNAKBvACAQwPDDAL/wLwAgoPCmAFDwzwCgL/CAXwAAEMiwwPDpsMA/ALCA8OAZAB8AMC",
        "HwRgBw8L8AYBAoABAv8CCLALDwQABA8LEAwPAwX/AAfQCg8LwAsPCfAHCA8NwAEODwbwBgoPC8ACHwPwBgkPDHACsBHwAAcPC8AEDw3wCw4PCfAS",
        "Cg8NAjACEcARAvACAQ4PBkABDQ8E8AoCDg38BA0OBfAAAv8IA/AKBR8E8A8KDwtwBA8O8BIBDw7dDg8IsAwPBQACBwYQDQ8EBQ4NrB0OB9AFCgbA",
        "CQsI8AcDCAXQBgXwBwUKBsACGQPwBgQIBPAXAwoG0AwKAfAvAQoD8BsGDw4CMAQOCvA2AvAGAgHwCgUOCPAPAQ0PAnACDQoC8DEFBgNQBQYC8P/w",
        "KgEFAmAB8GoB8BIC8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8K8EBQPw//BMAggH",
        "sAEXAWACF8AGDQdwE/AaCB7wSSHwBgEEUA0PB2ADDA0eDQnwDmHwAQELBHAECAsMDR5vHh0cBaAKBXAECAoMDR5fPh0MA5ABCwJwBQgLDQ5/Li0M",
        "sAoDYAEECAsMDR5vHh0cAaAKBHAECAoMDQ5/Hh0cAqALA2ABBQgLDA0Ofx4dHAGQAQsCYAEFCAsMDR5vHh0cA6ABDw1wBw0EEB8BYAUPDcAFDwhw",
        "DA8BHr0eDPAIBw8O8AoTAgHwBgECAwLwAQgDsAxPCwPwAwgPCwMwDA8GYAZfBrALBGABBQkLDQ6/Hg0EkAgPDgJABQ3/BAqQBx8EQAYO/wQIkAsP",
        "DQJACA7/BASQCA8NAUAHDv8EBZAHDw4CQAUO/wQGkAgPDQFABg7/BAWQCg8LQAEIDv8EB7APDXAJDwQQDg9+HwzABQ8NfA4PAP8ADKAECQKQBg8N",
        "oAQMBrAJ/wwJ8AAEHwsDgAFvDgHwAQEOLwkBEAsPBmADBAIQCw8IoAgPDgIwAQgO/wQJkAEMDw0CIAgfDgkGBRMiATITBAYHCAqQAQwPDgQgCh8N",
        "CAYEAyIRMhMEBQYIB5ACDQ8NAxACDB8MCAUEAiEAMRIDBAUHCAaQAg0PCzALHw4JBgQDIhEiEwQFBgcJB5ABDA8MASAJHwwIBgQTIhESExQFBggH",
        "kAINDwwBEAELHwwIBgQDIhEyAxQFBwgGkAMODwkgAQwfDgkGBAMiESITBAUGBxmwvwMQDq8MwASvDgACAUAIDwZAAQKQAQ0fCQFwBg8NgAQMHw4C",
        "oAn/DAnwAAg/CQFgAQUDAQABBB8G8AIHPw4FAAsPBgABkAgPCaABDA8NARABDB8MBwUDAgFAIRIDBAUGB6ABDA8NAwAGHwgB8A8BCx8GAQkPDgTw",
        "EAEMHwgFDg8MA/AQAg4PCwEACR8HAfAPAQ0PDAIACQ8NBGACFfAGAg0PDAIBCw8NBHANDgPwBQQfCBAKDw4HAfAQH3wODwMQDg8BYAUPC8AEDwhw",
        "DA5wCA8G8AECCQ4fDgdgBg8NYAILLw0HAaASAZAGDwwwAQJAARLwAQ0PDh8OBcAJDwrwAgQPDQYOHwMLDwYADASABw8JsAEMDw0DAQsPDQTwEQEL",
        "HwwfBvATCT8NAvACAwXQAQk/CxEgCAfwDAMODw0LHwUAAfAAAeABCx8NDw0BcAUPDfAHAQsfDg8MAYANDwLwBgUfDAoPDgNAAgwtCwTwBg8NcAkP",
        "AxAODwFgBQ8LwAQPCHAMDnAIDwbwAwEHDh8MA0AGDw1QBw4fDAXwBQULBSAGDwwgBQ8M8AkMDwUGDh8GsAUPDvACBA8MAAEJDwMLDwYHDwyABw8J",
        "wAELPw0B8BQILweABR4PDgwG8AUFDQ8NAhACAeAJDwngBAwPCwACDQQABh8NBYABBfAAAg0vBQABDgkBwAINB/AACB8OAgACYAQPDHAFAuAHDg8N",
        "AZAMDwLwBwMNLwRQBl8F8AUPDXAJDwMQDg8BYAUPC8AEDwhwDA5wCA8G8AUBCC8HMAYPDTACDB8MBfAHDA8IIAYPDCABDg8G8AgMDwUAAQkPB7AC",
        "HwLwAQQPDCAEAgsPBgIODwZwBw8J4AcODw0CAAgG8AED8AEDDw6QCF8C8AUGDwsgDg8ODAoIBgQCYAEODwXwAAcPCQAKDwwAAQgvCQFgCw8H8AAB",
        "CQ8LEAsfDQSgAg0PDgHwAAUPCwAEDwkBQAQPC1ABCg8K8AAGDwoQDQxrDg8MawwN4AEKDwkQCwgBEAMCAQABCQ8M8AUPDXAJDwMQDg8BYAUPC8AE",
        "DwhwDA4gAjAIDwYwAQLwAQIKHwogBg8NIAMOHwfwCAMfAiAGDwwwBQ8OAvAHDA8FIBTADg8E8AEEDwxACw8GAAYPDgEwARAHDwnwAAUPCwAEHwsC",
        "0AMPCPAAAg8OkBUDAgYfBPAFBg8LEAOfDQsIBgMACA8N8AEHDwkAAg4PBhACCh8NAkAKHwfwAQUPCxABBw4fBoADDQ8NAvABBQ8LAAsfDgUwBA8L",
        "QAQOHwfwAAYPChD/BA7wAAcPCAAHLwkCQAEf8AUPDXAJDwMQDg8BYAUPC8AEDw16HhACzwrwAwUODwwBAAYPDBAFHwwC8AkKDwowBg8MQAsPCfAH",
        "DA8F8AIMDwbwAQQPDEALDwYQDA8JMA0HAAcPCfAABQ8LAAIJHw4EwAwPDQHgAg8O4A4PBfAFBg8LEAEGDg8LBggKDA5fDh8F8AEHDwkQCA8MMAUO",
        "Dw4DIAkfCPACBQ8LMAILHwdgBA4PDAHwAgUPCxAFDB8IIAQPCyABCR8MAvABBg8KEAIBYAwPAmABAvAABw8IEAQKLwdADA8CMAQNAcC/AxAODwFg",
        "BQ8LwASvDgAFAg0cGw0PDRssCfAEAgwPDAEFDwwABR8H8AoDHwMwBg8MQAQfAvAGDA8FsAFACg8I8AEEDwxACw8GEAQPDgEQBB8BBw8J8AAFDwsg",
        "AwwfBqAIHwPwAAIPDuANDwXwBQYPCzAEDw4BQAMFCAsOHwzwAgcPCRACHwIwAg0PDgMACB8I8AMFDwtQCR8FQAYfCgHwAwUPCzAGDg8LAQAEDwsQ",
        "Bg4PDgfwAwYPCqAMDwLwCQcPCDACCR8NBCAMDwMgBB8KwB97DQ8DEA4PAWAFDwzABA8IcAwOCg8EQAgPBvALAQoPCwUPCwQPDgTwCwwPCkAGDwxQ",
        "DQ8K8AYMDwWwCQsDIAgPCvABBA8MQAsPBiALDwcQCg8KAAcPCfAABQ8LQAkfBoAEHwfwAQIPDuANDwXwBQYPC0ALDwiAAx8F8AIHDwkgDA8HQAEM",
        "Dw4JHwjwBAUPC2AJDw4CIAkfCPAFBQ8LQAMMDwwBBA8LAwwfCgLwBAYPCjACAUAMDwJAAQLwAgcPCFACCh8JAQALDwMQBA4PDQLADw1wCQ8DEA4P",
        "fh8MwAQPCHAMDgYPDUAIDwbwDQsPDQ8NHgPwDAULAkAGDwxQBggC8AYMDwWgAQ4PByAHDwvwAQQPDEALDwYgBQ8NAAIfAwAHDwnwAAUPC1AIHwRg",
        "AQ4PCvACAg8OgAMBMA0PBfAFBg8LQAMPDgFwCw8L8AMHDwkgBw8LUAEMLwjwBQUPC3AMDwoAAgwPDgTwBgUPC1ABCQ8MBA8OHwsD8AYGDwogAv8A",
        "CvACBw8IcAUODw0CDA8CAAUODwwB0A8NcAkPAxC/DcAEDwgGAVAMDgAKDwYwCA8G8AIRgAEMPwSQEcABAgGABg8MkAECAcACASAMDwUQAQIBUAcP",
        "DgEgBQ8NwAIBEAQPDBABAgELDwYwDQ8ECQ8LEAcPCfAABQ8LYAoPDWALDw0B8AICDw6ADQwCIA0PBfAFBg8LUAwPB2AEHwLwAwcPCSADDw1gCR8N",
        "8AYFDwtwAx8HDg8LAfAHBQ8LcAgPDB8LBPAIBg8KIAIMWg4PWgsI8AIHDwgQGgQwAQoPHg8BBx8K8AAPDQYIUAkPAxABkAECwAQPCg8IUAwOAAIP",
        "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",
        "Dw0B4A0PBfADBh8HQAMRoAEDAuACDg8MUAYPCvAOBh8HcA0PBzAGDw7wBAofAxAH/wQOwAEMDw4CQAUOHwZQAgwPCwHwAQwPDgIQETAGDwwgAQ4P",
        "BTABAvAAAw8GAA8JUAQPCxAGDwjwBggPAQQPBEALDwOABw8HwAKvDg0LCQcFAvAPAQsPDgIQCw8NAvAHAQ4fXg8HIAQPDvAJDR8+HwQLDwZgAQIg",
        "Bw8JwAMODwvADg8E8AYCDQ8NAvAADQ8F8AIFHwlQDe8H0AINDw0BUAcPDg0MGwoZCAYFAwLwAQUfCXAGDw4BQA0PBvACCR8FIBFgBA8LgAKwAQsP",
        "DgNgAg2/CPAACw8OA3ABDg8DMAUPDgLwAQIBEAMPBgAPCRABAhABDw4QBg8J8AEBAgEQCA8BBA8EAAECAQAMDwOABw8IwAU5GgsMDQ6PDQoGA/AL",
        "AQwPDQIJDw4C8AkHDw2wDQ8F8AgHDwxAAQALDwawBw8JsAIODwwBwA4PBPAGCw8NAvABDQ8F8AECHwpgDe8H0AoPDQJgCN8ODQoBsAIfCnABDg8H",
        "UAcPDfABBh8GwAQPDPAGBQ8OBIABCx+JAeAIHwSACQ8JUAoPCvABDs8CEB8BAAcPCfABBc8IAAzPCPAIAQIEBggKDA5PDgsE8AkBDQ8ODw4D8AsO",
        "DwWgCQ8K8AgBHwNQC/8ACcAIDAHQDg8E8AYBCgLwAg4PBvACBQpwAxGQERLQAQkCcDESEwUGBwkLDS8I0AYLgAkPDGABHwXwAQkH0AUPDfAHBgSg",
        "AQwPCvAIAQsEgAQPDgFQAx8E8AAtfB0PAhAGBBAIDwnwAQUOHWwdDggACw2cHQjwEAIFCAwfDPALAy8F8AwKDwugBR8B8AgLDwpQDA/eDwrwDh8F",
        "8BsZBPBEAQMG8AoCCQNwBwTwEgULCvAVAR4E8BMBBgVwCAcB8BUGCwjwRAIHAfAMBg8OAvAMBQoGoAEHA/AJBgwI8P/wEQHwvwUB8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wlwHw//CNBwLwIhIB8FcFDwsGAeBB8AoIAvAQBTACAwIAAwKA",
        "BgwJ8A8DH5AfA/AGAbBR8AMGDAvQCwwF8AIB8BgHCdAFA6ACsAEMCwkHBAHwAwUKCPAmAQNwCh8HgAcMDh8ODAXwDwEfA/ARAh4E8A4DHAIgA/AL",
        "AQ0vDggBgAQMDl8ODQoD0AFQCB8KAoAJDi8NCQGgAgwOASAHDwoDHw0CYAYPCvAPAh+QHwLwABEgBwtQAgYKDA6PBPAABg8N0A4PBfABCQYQCB8O",
        "CgFABw0ODw4LAvADBh8LAaABDg8MBXAGDgOgBl8MCQTABAkOLwKgAQ4LBwOgAQgMHj8eDAoEsAcPDAYBQAQNHwlgBH8EkAMHAvACHwLwEh8D8A4D",
        "HwEQBQ8IgAMMDg8OCLABBQkOHw4IAWDPA7AHDQJABw0vCGAGbwqgAQ4PBiAGDwkGCg0PB2AGDwrwBgcLA1AB3wLwAAcNBBAODwogAQnfCPAABR/e",
        "HwTwAAgPDBALDw4fCEALTw4B8AMHHwxQBwoBEAINLw4JAzAFHw2gBAYHCAoMPw0HAVACBgoOLw4JBLAEPw4KBQFgDD8+TwWgCy8OCQMwAQofB1AG",
        "Dw0BEAIMDwmQCR8MBwJQBQZgDg8CQAELBPAKDg8C8A4CHyAKHwVwCk8G0AEGDR8NBEACHwYCIBEDBw4PCaADHw0CUAQMHwwCQAgPCgEAAQcfAaAJ",
        "DwogBQ8JEAYPCGAFDwnwBg0fCAEwAR+dHwHwAA0fCQEDDg8JAAINHwsGAwIBIBESE/AABf8CBPAABB8BAAIQBg8KQAQCEAMODwbwBAUODwkwAQ4P",
        "ByAIDwwKLwgQAw4PDQLwAgQHDR8NAxAECAw/DQkE4AIFCl8MBwIgAR8FAVABAgoPDKABBA4/CwUwCR8FQAYPCjADDw2QBws/DAYBEAMODwoBQA4P",
        "ATADDQ8NAfAJDg8C8A4BHzALDw4CYAsPBwAGDwvwAQcvBzADH4AJDwywCB8NAWAGDg8OBTAJDwcwDg8DoAMPDiAEDwgQBg8IYAUPCfAGDC8NBTAf",
        "AYAfAfAACC8NEw4PDQ4PDAIwCgwG8AcEDw3QDg8E8AENDwUwBQ8KAAoFYAgPClACAcAFHwUgCA8OASAHDwsAAQcNCRANDw0C8AETAhAEDB8DAQ4f",
        "DgoGBAMC8AIHDwgCBg0/DAcBAg8NkAEfArAODwUKLw0GIAsPDUAGDwkwAR+wDA8LLw4KBAEJHw0CMA4PASADDh8LAvAJDg8C8A4BHzABDQ8KYAsP",
        "BQABDw7wAgIMHwYgAx+ABg8OwAcfC3ABCx8FIAkPBzALDwawDg8BEAQPCBAGDwhgBQ8J8AYFHw0fCwIQHwGAHwHwAAQPHh8FAw4fCVALDwbwBwQP",
        "DdAODwTwAQoPCDAFDwoHHwkBQAUPDEABDQrQCQ8OEAMfBTAHDwswAgAHHwPwAg0PCDAKDw0BBggEIAoPCvACBw8HEAsPBwgMHwMCDw2gDA8FsA4P",
        "EAg/DQUAAQ0PBjAGDwlADg8CoAwPEQc/DQUDDQ8NAiAODwEQAw4PDQXwCw4PAvAOAR9ABB8DUAsPBhANDwHwAwofBhADH4AEHwHACB8HgAkfBBAJ",
        "DwcwCQ8IsAsPBBAEDwgQBg8IYAUPCfAGBA8OAAcfBRAfAYAfAfAAAw8MAQkPBgAFDwxgCg8G8AcEDw3QDg8E8AEHDwowBQ8KAQgfDQIwBA8NQAof",
        "BMABDQ8GAAwPCkAHDwtAAQ4PCPADDQ8HMAENDwVQCQ8J8AIHDwcQCw8EEAMIEg8NoAsPBbAODxAIDwYFDA8IEAcPDTAGDwlADQ8DoAwPAQADDwsF",
        "Cg8IAAEKDw0BEA4PAQABDg8MAcACEbAODwKQAQKgAQcEASABH1AKDwtQCg8GEAwPAvAECR8DAAMfgAMfAtALHwIwCwIgCg8OAQAJDwcwCAwFsAgP",
        "BRAEDwgQBg8IAVAFDwnwBgQPDhACDAQQHwGAHwHwAAMPDBAFBAAFDwsACQIwCg8FMBfwAQQPDdAODwTwAQQPDDAFDwoQAw0PDgQgBA8NMAcfCOAH",
        "DwwBDA0BQAcPC0AJDwzwBAwPBkAHDwpQCA8J8AIHDwcQCw8EQAIPDaAGAsAODxAIDwYQBAUQAQ4PAyAGDwlACQSwDA8BAAMPCxACBCAJDwsQDg8B",
        "AAsPCwHQDP8MDqADLw4LBwUfUAIfAkAKDwcQCw8D8AUMDwwAAx+AAgcC4AENDwsgBg8NMAsPCwAJDwfwAwcPBxAEDwgQBg8YD14PXg8F4AQPDjAB",
        "EN8B8AADDwxABQ8LBw8NASAKDwUgAg4PA/AABA8N0A4PBPABAg8OMAUPCiABCx8EEAMPDCACDg8KwBURHwEAAgQFAiAHDwswAQ4PBPAECw8GQAQP",
        "DFAIDwnwAgcPBxALDwRAAg8NQAYODw4MBuAODxAIDwZgCQ8IIAYPCfADDA8BAAMPC3AJDwgADQ8BBw8L8AAMD84frg8OoAQNDm8KBgMwCw8HQAkP",
        "BxAHAuAGBwYwAx8FAx9AFwbwBAQfBQABDg8JMAIfBAkPB/ADBQ8NHA0PDRwNDxjvBeAEDw5gH5wfAfAAAw8MQAUPCwINDwogCg8FIAoPC/ABBA8N",
        "0A4PBPABAR8BIAUPCkAIDw4DAAQPCyAKDwzQDg8EAAwPBRALDwcgBw8LMAYPDPAFCw8GQAIPDlAIDwnwAgcPBxALDwRAAg8NQApPBdAODxAIDwZg",
        "BA8MIAYPCTADBcAMDwEAAw8LgAsPAw0PAg4NAfAAAdAODwKgAuACBQgLTw4KAQAFDwxACQ8I8AMMDwtACw8LAx9ADA8K8AUKDw0ACg8NAQITEAgP",
        "CgkPBxATAtAErwgRQAUPCTABAgHgBA8OEAIwHwGAHwHwAAMPDEAFDwsAAg0PBhAKDwUQBQ8OArAECgIQBA8N0A4PBBABBwXADg8CIAUPClAIDw4C",
        "BA8LEAQfAtANDwMACA8HEAoPBiAHDwswDA8G8AULDwZAAh8BQAgPCfACBw8HEAsPBEACDw1ABAIRCw8J0A4PEAgPBiAJBxABHwEQBg8JIAIeArAM",
        "DwEAAw8LgAIOCwwPCQ8D8BAODwLwDgEfBAgMHwMAAR8CMAgPCPADCw8KQAQfBR8BMAsPCfAFAh8JHwMACQ8NEAIfCw8HEA4PB9AEDwoQBA8IEAYP",
        "CAIKBzAFDwnwBgQPDgADDwsEEB8BgB8B8AADDwxABQ8LEAMPDgEACg8FAAIODwWwAQ0PDggBBA8N0A4PBAAHDg8NwA0PAyAFDwpgCA8MBg8KEAsP",
        "COANDwMABw8JEAoPBiAHDwsgAg8OAfAACwcCEAsPBtAIDwkQAwcLAbAHDwcQCw8EQAIPDYAFDwzQDg8QCA8GEAEODwsCAAwPAxAGDwkQAg0PDQKw",
        "DA8BAAMPC5AGPwnwEQ4PAvAOAR8gAQUBEAwPBjAIDwnwAwoPCVAODwcaATALDwnwBgovBxAIDwsgDQ8HBQMQDQ8G0AMPCxAEDwgQBg8IBA8OAiAF",
        "DwnwBgQPDgAILwsDHwGAHwHwAAMPDEAFDwsgBw8JAAoPBQALDwjAAQgOHw0JH94fCA0vDQOwDA8OLQ4PCgAKBkAKDw4PCAADDw4B4A0PAwAFDwsQ",
        "Cg8GIAcPCyAGDwrwAAYvCwULDwzbDQ8KBgwvB7AHDwcQCw8OHQ4NAAIPDVABEAIPDtAODxAIDwYQAgkfDgUKDwUQBg8JAAINDw0CwAwPAQADDw4N",
        "Dg8FAgFADB8OATABEvAKDg8C8A4BH3AIDwgwBw8J8AMKDwlQDA8GYAoPCfAGAx8LIAcPCyAIDwcwDA8G0AMPCxAEDwgQBg8IAAoPCCAFDwnwBgQP",
        "DhABBw4/nR8B8AADDwxABQ8LMAsPAgoPBQgPC/AAAQcO/wcLBNALbwoGHwsBIAENHwUACQ8H8AANDwMABA8LEAoPBiAHDwsgCg8H8AACBgoO/wgN",
        "CQYCsAcPCBALTw0AAo8DEB8BwA4PEAhPEgofDQ8HEAYPCQMODwwB0AwPAgADTwUO/wEJ0AGgDg8CUBEC8AUBH3AFDwswBw8K8AMKDwlQCg8IYAoP",
        "CfAGCB8HIAcPCyAGDwkwDA8G0AIPCxAEDwgQBg8IAAIfLQ4PDi0eBvAABA8OMAEIDt8C8AADDwwQARAFDwswAg8ZDwoPDQHwAwcfDgSwBQ4fCwTw",
        "AAsPBSAFDwoABg4PDgMgAg4PAwAeAfAADQ8DAAQPDBAKDwYgBw8LIA0PA/AEAwgODwwEsAUNDw0HAvAACA8JEAsPBBABAgACH0wODwIQDQ8DwA4P",
        "EAgPDg0eAhAFDh8JEAYPDQ4PCgHgDQ8DAAMPCxARLUwfDTwdDgnQC/8HAvAEAR9wAw8NMAYPCvADCg8JUAgPCWAKDwnwBQUvDCAHDwsgBA8MMAwP",
        "BtACDw4bDA8NGw0PCBAKvwbwAAQPDlACCx8IcBHwAQMPDAABTwxACA8KHw4C8AUDDR8GkAgfDgXwAgoPBSAFDwoQAQofBSAfAAUPCfABDQ8DAAMP",
        "DBAKDwYRAAcPCyAPDjABAgHwAQYNDwmAAQsPDQXwAwgOCRALDwRAAg8MQAwPAhALDwTAHwEACA8GYAILDwkQBi8H8AEODwMAAw8LsA4PAfAFAf8I",
        "AtACHj0fDQ4fBzAfASAGDwvwAwoPCVAIDwpgCg8J8AQDDg8KHwEQBw8LIAMPDTAMDwbQAq8IEAYPCRAFDwkwEfAABA8OcAYODwwC8AkDDwwAAR4d",
        "DgxAAR4fBPAHAQkfCGABCx8KAfADCg8FIAUPCjAGHwYAAx8GCg8E8AENDwMAAw8MEAoPBgn/AAaQAgwLSgsfDHoOH1oLDAHwAQsPBEACDwxADA8C",
        "EAoPBrABHgIACA8GcAQPChAGDw4D8AISAQADDwuwDg8C8AYEDQ8JcA4PAmABAuAJvwcwDg8DIAUPC/ADCg8JUAcPC2AKDwnwAwENDwoADg8FEAcP",
        "CyADDw4wDA8G0AIPDBAEDwgQBg8IEAEPDhAGDwrwBgQPDoACDA8NAvAEERADDw3QCB8H8AoHHwpAAQwPDgbwBQoPBiAFDwpABR8FCD8O8AINDwMA",
        "Aw8MEAoPBgkPDi+OHwaQAv8OAfABCw8EQAIPDEAMDwIQCA8H8AEIDwZwBA8LEAYPCfAHAw8LUAJAHwMABgvwBAQPDgFgDg8C8AgDHwEQAR8QITAM",
        "DwUgBQ8L8AMKDwlQBw8LYAoPCfACAQwPDAEACw8IEAcPCyADDw4wDA8G0AIPDBAEDwgQBg8IIA0LAQAHDwvwAREgBA8OoAkPDgNwAZAITw1wBh0s",
        "DR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzwAg0PAwADDwwQCg8GIAcPC5ARoAIBYAYPB1AMDwFgAQPwAgsPBEACDwxADA8CEAgP",
        "CPABCA8GQBEABA8LEAYPCQAE8AUDDwtQCw0CIBEQDA8H8AQMDwhgDg8C8AkMDwUQAR+ACw8GIAQPDPADCg8JUAcPC2AKDwnwAQEMDw0BEAcPCxAH",
        "DwsgAw8OMAwPBtACDwwQBA8IEAYPCAADQAYLCfABBm8Qni9uDwuQCE8OcAbfDPAGBh8IEAsPDQLwBwkPBiAFDwoABAMwBR8KAAINDwrwAQ0PAwAD",
        "DwwQCg8GIAcPC/AQBg8HUAwPAfAGCTwODw0MHSIPDEAMDwIQBw8JwAIBEAgPBgABIAUOBQMPCxAGDwkGDwjwAAIBEAMPCwAREAEPDgEgGAEAAw8O",
        "AfADBQ8OAVAODwLwCQcPCRABH4AKDwcgBA8M8AMJDwlQBw8LYAoPCfABCw8OAyAEDw0QBw8LIAMPDjAMDwbAAQMPDBAEDwgQBg8IAw8KAfAHBm8B",
        "AA7/BAuQESABAnARQAoPBTABAvAHBh8HCQ8NAvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AANDwMAAw8MEAoPBiAHDwsgAfAGAQs6DA8MWg4PSgsC",
        "8AAMnwQOBh9NHwIQBg8KwI8EEAkPBgMPCxAGDwkDHwPgjwgQBg8KMA0PARAIDwnwBA0PBlAfA/AJAw8NEAIfgAkPCCAEDw3wAwkPCVAHDwtgCg8J",
        "8AEKDgMwAh8QBw8LIAMfMAwPBrACDAsPDhwNDw4cDQ8ICR8NAhAELw4LAsARMAECEAJgDg8CAAcPDgIwAQLwBwIwAgsEAAoPBQEJC/AABQ0EcAkv",
        "DgOABwwBwAlvCgILHw0DAAcPCzABDA8L4A0PAwADDwwQCg8GIAcPCxAIDgPwBQL/BgLwAAwPBFAODwwPDo8DEAUPCsAOD0wODwQQDg8CAw8LEAYP",
        "CQAIDwvgDg8MOw0PCBAMDwQgAw8LIAEODwLwAwcPDUABHwTwCg4PAgADHwIwASAIDwkgAw8N8AMJDwlQBw8MYAoPCfACAlAfAgAHDwsgAx8wDA8G",
        "sAXPCQAFDQ8NAQAHDAsNHwrwDw4PAhAKDwzwDAEPCSAGDwoACg8FAA4PA9ACDh8JAVABDB8GgAcfCMAJDwcgBQ8KEAMMDw4IDw4CQAENDwrQDQ8D",
        "AAMPDBAKDwYgBw8LAAINDw4D8AUBMAYPB1AMDwEwAfABCw8EUA4PAx8IYAEgBQ8LwA0PATAKDwQABA8MAAMPCxAGDwkAAQ4PBNANDwEwBw8HAAUP",
        "DDAJDwYwBw8K8AMBDg8FMAEVAvAKCg8HAAEVATAvDi8+Dw7wAwkPCVAHDwxgCg8J8AkODwQABw8LIAMfMAwPBsAGDw4CIAYPCxAREAINDwtAAw8O",
        "8A8ODwIgDA8I8AsHDw0gCw8GAAoPBQAIDwngBA0fDQJQAg4PCXAHHwrQCQ8HIAUPCjAILwVgAw4PCMANDwMAAw8MEAoPBiAHDwsQAgwPDQLwAxEw",
        "Bg8HUAwPATAR8AALDwRQDg8BBw8OAZAFDwvADQ8BMAoPAwAKDwcAAw8LEAYPCRAHDwvQDQ8BMAcPBwALDwQgAR4BMAEfAvADCA8M8BIGDwuAzwHw",
        "AgkPCVAIDwxgCg8J8AkMDwYABw8LIAQfASAMDwbQCQ8KMAwPBFABDg8FQA0PA/AODg8CIAMfA/AFAjANDwUQAR8BAAoPBQABHwHwAAgfDgRQBQZw",
        "CR8J4AkPByAFDwpABA4PB3AGDAPADQ8DAAQPDRAKDwYgBw8LIAENDwzwAAQJBgn/BhgKA8ALDwRQDg8BAA0PCJAEDwzADQ8BMAoPAwIfAQADDwsQ",
        "Bg8JEAEODwPADQ8BMAcPBxADMAgPB1AKDwmwEUACHwTwARHQAg8OgAMBEAcPC0AC8AMJDwlQBgoJYAoPCfAAAgFgCw8HAAcPCyACFgEgDA8G4A0P",
        "BCAEDwxgBg8MQAoPBfAECQZwDg8CMAcPDPAEBQ4FEAYPDSAGDwsQCg8FEAoPBvABBA4fBdAKHwfwAAkPByAFDwpQAw4PBvAHDQ8DAAUPDRAKDwYg",
        "Bw8LMAIODwngBg8KB0oMDwxaDg9KCwYMDwTACw8EUA4PAQAEDw4BgAQPDMANDwEwCg8DCA8KEAMPCxAGDwkgCQ8JwA0PATAHDwdgAQUBUAQPCbAH",
        "Lz4v7i8IoBEQDQ8EUAECMAcPC/AJCQ8J8AAKDwnwAAufCQAHDwuQDA8G4AQPDTAMDwVgDg8DMAgPB/ADBx8EAAwOPR8tDg8FCw8I8AICDg8LAAEN",
        "DwYgDQ8FEAoPBRAFDwvwAgIMHwSgAQsfBfABCQ8HIAUPCmAEHwPwBg0PAwACFhAKDwYgBw8LQAQfBdAFDwpQBw8IUA0PAlAMDwTACw8EUA4PARAM",
        "zwzADQ8BMAoPAwkPAxADDwsQBg8JIAMPDsANDwEwBw8HAAcPDgwLCQcFAmACwAf/DAigB88LMAcPC/AJCQ8J8AAKDwnwAAufCwAHDwuQDA8G8AAL",
        "DzwNDw0BUAsPBjAHDwnwAgcfCwEADL8FAx8D8AABDA8NAQAIDwwgBQ8NIAoPBRABHwHwAgENDw4CgAEMDw4E8AIJDwcgBQ8KAAIBQAcPDWABAsAN",
        "DwNQCg8GIAcPC1AJDw4BwAUPClACBANQFAFQDA8EwAwPBFAODwEQBh+dDgzADQ8BMAoPBAACIAQPCxAGDwkwBwHADQ8BMAcPCAAMDm8OCwgE8AES",
        "AVAMDwngARKgBw8uH14PCzAHDwvwCQn/BAnwAAIRUCEAB98G8AAEbwsQBg0sDg8OPA0PCvABCR8LARABQA4PAiABEAgPDPAACw8OAwADHwQgCw8H",
        "IAoPBSAMDwXwAwENDw1wAg0PDQLwAwkPByAFDwoAC/8BDsANDwNQCg8GIAcPC1ABDg8JwAb/DATADA9tHwEgDg8E8AgNDwEwCg8EQAQPDBAGDwrw",
        "Aw4PTQ4PCDABAgQHCQw/DgoFAfAGBR8B8BEfAlABMAcPC/AJCv8ECvANCN8H8AEMDwRgBs8M4AELHwoBgA4PAlABDg8G0AofBBADDAowAQgBIAoP",
        "BiAFA/AFAx8IUAQODwsB8AQKbwsACw8OzS7ADZ8GIAcPC2AGDwvABhybDB8MmxwFwA2fAiAJDwrwCA5/BEAEDwwQBg8K8AOPCaADCAwvDPAGAQ4P",
        "CPARDA8GoAcPC/AJAiHQIQLwDQECEXARAgHwAQcPCmABAqAR4AEMDwigDg8DYAgG4AQNBEABkAsPB/ALCA8JUAsPCfAGCw49HgwAAfABAcCdDgYg",
        "CQ8NcATwCwoPC/ALAgFwAjAFHwHwBw4dPB0FQAUPDRAHDwvwAwIBUBHQAgkOA/AHCg8O8BEJDwugBw8M8F0DDgrwFgEEoAEfBPAbBQcD8AsBBGAB",
        "BfBAAxXwEwMeAvAaAg8KAvAWBAkIEAUJB/AdAfAIBgoGAfAQBw8NoAYLCvD/8FMBA/AcAfCKEfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AXAfBSAgGQAfAAArAC8AIDF/AEAQSAEvASBBoB8BEHDAcC8AYDCA0E8A0FLQwJAvA4BKAB",
        "8AILCgcD8AUFBvACBMADCfAxCAcGBRQTAgHwABsB0AMcAQABwAcNHgwG8AABGQLwBAMZwAEMByALDg8OCwEADQbQBg8DkAYOARAEDg8ODASABh/w",
        "AwINCxACDh8NBQMNB0AHDA4/Dg0LBvACBR8BYAcMDk8ODQsGwAEOLwsF8AIFDC8K8A0ITw0B8AMIDQ4PDgwFEAwH0AELBvAGAQoPBGAKDi8NBtAF",
        "Pw4JA/AABAwfBOABCQ8DoAEODwlQCA4IsAUBsBKxAgMCoAKvDg0cCgkIBwUEAwEQCg8OA9ADHwACDgoCcAEFAAxPAvAAHwPwBAQPDsAJDw4BAAFP",
        "BwgfCgGQAQofDIACHwYQBz8NgAUPDvADBB8CAAU/DQcPDTAErwfwAQQfAVAFvwmwAQUJDS8NBdAFDS8OCgfwDQMCAQADDQ8H8AMMXwQIHwwDoAMN",
        "Dw4C8AUCDQ8OAlANX9AFCAsOPwwEsAMLLwwE4AENDwswAWAEDg8IMAovA6AODwwIA4AH7wmgBAxbLB0Onw4NDw4D4AIPDgAHLwdQAQwPBAIBAAEN",
        "DwTwAA4PBPEEBQ8NwAMfBgABAwEACA8KAQkfCwGACx8LApAJDwwQEgACH4AEDw3wBA0PBwASAAEfAQ4PBCAHDwsCQAIIDw7wAQQfYAgPDQMBMAED",
        "CR8B4AMJDh8MApACCy8MBfAVBg8M8AMFAwEQCg8KAAcOHwSABA4fCMACBANgAg0PC0ABBQIBAAIfAvABAgcMLwoBcAIKLw0F0AEKAgADHwQgDa8F",
        "EAYfDQ8HkANPDgoFATAFCO8J8AgDDwwBAgMEBgcICx8NAvAAAg8OEAIJHwowAQ0PDgQwDA8F8AAO/wgN0AoPC0AFDwoQBB8LcAofB7ACHwJAH4AE",
        "Dw3wBAcPC0AODwAJDwggBw8HcA0PA/AABA8OYAgPCYANDwXwAQEHDh8GcAQOHwsE8AMB8AMCHyABAvADBA8NEAIMDw4EYAIODw0D0AcPC3ADHwWQ",
        "Dg8C8AQCCB8OBEACCS8NBvAACQ8MEAgPCiANDysPDSsKDw4RDg8FAg8LoAEDBQkMPwsGEQ8OAjACHwFAEfAIAw8MUAMNDwwC8AECDw4wBA0PChAE",
        "Dg8MAkAMDwXwAA7/CA3QBR9ABQ8KIAQfCFAJHwbQDA8HQB+ABA8N8AQDDw5ADg8ABQ8LIAcPB3AJDwbwAAQPDmAIDwmACg8H8AMCCh8IUAYfDgbw",
        "BQ3/CwHwAgIfMAoPDgNAAQ0PDAHgBw8LUB8CCA8MkA4PAvAGAgwPDgMQAwovDAXwAgENDwUAAg8OARANDxACDwkgAQwPCgkPChAODfAAAQ4PDi8M",
        "DwpAAh8B8A8DDwxQBw4J8AMCDw5AAQ0PBgcfCQFQDA8F8AAODwPwBAUPDdABHwMwBQ8KMAUfAzAFHwbgBw8KQB+ABA8N8AUODwIwDg8AAR8gBw8H",
        "cAgPCPAABA8OYAgPCYAIDwrwBQgfBjAFHwwC8AYIH/sCDg8NKw0BoAFQAR8BMAoPDEALDw0B8AAGDw5cHxEODwOADg8C8AgKDw0GDC8KA/AFBQ8M",
        "EAwPBRANDxACDwkwAg4vAhAMD/ABDg8CAwgNHwRAAh8B8AUIDHsMDw5rDAsMCfABAg8OUAIvDQRwDA8F8AAODwPwBAUPDeAMDwYwBQ8KQAkPCyAB",
        "Dg8J8AAEDw1AH4AEDw3wBQwPBDAODxANDwMQBw8HcAYIAvAABA8OYAgPCYAGDwzwBgcfAhADDg8LAfAHAx8CgAIMBUAJDwjwAAkNAzABHwEwAQ0P",
        "BSAEDw4C8AEFnwEACQ8IgA4PAvAJCy8MBwHwCA0PAQAIDwgQDQ8QAg8JQAcfCiAKA/ABDg8CEAMPDVACHwHwBQj/BgrwAQIPDhACASAJDwpAAQIg",
        "DA8F8AAODwPwBAUPDeAKDwgwBQ8KQAEODwUQCQ8NAfAAAR9AH4AEDw3wBQkPBjAODxALDwUQBw8HEAgcCgLwBAQPDjABEAgPCYAFDAXwAAYCQAsP",
        "ChALDwsQAvAHDQ8GYAEIHwxABg8K4AIOHwggAR8BQAUPDSANDwXwAgUPC1AfAQAFDwyADg8C0BIBcAMfBJABEtAIDwUABQ8LEAwPEAIPCRABIA4P",
        "BfAGDg8CEAoPBVACHwHwBQgPCGADDwxwBw8J8AECDw4QDt8BEAwPBfAADg8D8AQFDw3gCA8KMAUPClAHDwsAAh8D8AIODwIwHwABAgFABA8NUAEC",
        "AbAIDwcwDg8QCQ8HEAcPBxAOLwzgAjAEDw4gBQ8LBAgPCYAB8AELDwwBMAEODwMEDw4CAAgPCvAGCA8KQAEHDg8OB1AFDwzwAAEHDg8MAQACH2AM",
        "DwUABg8M8AMFDwtQHwEAAs8C0An/CgvQBQ8HAAMPDRAMfwsQAh8K8AYODwIAAw8MYAIfAfAFBw8IYAMPDHAHDwnwAQIPDhAMCzoODwsqCwwNARAM",
        "DwXwAA4PEw4F8AEFDw3gBg8MMAUPClABHwEIDwnwAw0PAzAfAAr/AgewBg8JMA4PEAcPCBAHDwcQAwECDg8CwAIOCSAEDw4gCy8ODwnwCwIODwpA",
        "CA8JCg8GEAQfCPAFBA8NQAcPDggBYAMPDfACAgsPDQIDH2AGDwkACw8F8AMFDwtQHwEQDg8NfB8C0AkOnQ4frQ4L0AQPCQABHxAMD1gPCxAGLwLw",
        "BQ4PAgADCgRgAh8B8AUIDwhgAw8McAcPCfABAg8OcAwPA4AMDwXwAA4PBA0fCPAABQ8N4AUPDTAFDwpgCw8GDg8C8AMLDwQwHwAK/wIHsAUPCjAO",
        "DxAGDwkQBw8HQAoPBMAJHwsBAAMPDjADCS8NA/ALBB8FMAIPDg8OMAUfBPABAgEAAR8CQAUBgAIPDiABAuAJDw0FDw5gAQ8OAQ8M8AQFDwtQHwEQ",
        "DA8EcA4PAvAKBA8N8AkJHA8OGx8BAAwPUA4LEAoPCw8J8AUODwKgAh8B8AUIDw1rDA8Oew0PCvABAg8OcAgKA4AMDwXwAA4PAwEKHwdgCA0OLy4P",
        "DeAEHz4fCmAHDw4PC/AECg8OPR+ABA8N8AUEDw49HxAFDwoQBw8HQAgPBtAHHwwBAw8OUAELLwkB8AoIDw1ADB8IQAgPDQHwAP8ODPAABy8LcAwP",
        "CQ8H8AQFDwtQHwEQCw8GcA4PArABCQSgAh+wAgOgCn8DAAwPUA4LEA4PAg8O4AEOPR89DgdQAh8B8AUJ/wYK8AEBDw4gCQqJGjAMDwXwAA4PAxAI",
        "HwNABJ8N4AN/CmAELwTwBAp/gAQPDfAFA38QBA8LEAcPB0AHDwfgBA4PCwMPDmAIDw0fDgfwCg0PBzAIHwNQDQ8I8AAMGwoNDw6aC1ofCwobCvAB",
        "CB8JcAgvA/AEBQ8LUB8BEAoPB3AODwKwCR8NBwFwAR8BgAQLDw0BkBFACw8DAAx/CwACDw0ACw8F4L8HUAIfAfACGgUCAXAEDwyAEdADCQABDw4g",
        "C68OMAwPBfAADg8DIAoPDEAFDw0BMAEHDw3gAh8wBQ8KAAMBMAEvAUABE7AJDwcwH4AEDw3wBQMPDDAODxAEDwsQBw8HQAYPCPAAAg0PCw8OYAgP",
        "CQIKHwwD8AgGDQcwBh8BUAUJAvAEBQ8McAEKDFANDwPwBgwPBnAGHw7wBQWfARAJDwhwDg8CsAMIDR8OBxALDTwfPB0QBAsvDAXwAQsPBAAMDxgJ",
        "DwwYBwAFDwoABQ8K4B8gDg8CEAcPBlACHwHwAQMvDgoEYAUPDfAJDA8JAQ8OIAsPARAGDwYgDw0wDA8F8AAODwMgAQ4PBDAFDwtQBQ8N4AEfASAF",
        "DwoADf8BCLAIDwgwH4AEDw3wBQIPDTAODxADDwwQCA8HQAYPCfABAg4fDmAIDwkQBA0fCQHwAAEWAYAFH5ABFgHwAAIfAUABBw4PDAJADQ8E4AEK",
        "AyABHwIAAgFABB8KQAECA8AFDw5bHwEQCL8C4AMKHw0FDb8OAQofDggC8AMKDwUADA8QAg8JMAcPBwABDw7gDg8gDg8CEAcPBlACHwHwAQIGCQ0v",
        "DQcBMAIFBPAJBh8GDw4gCw8BEAYPBiAPDTAMDwXwAA4PAzAIDwkwBQ8LUAUPDeABHwEgBQ8KAA0PTh9+DwiwCA8IMB+ABA8NYAHAAg8NMA4PEAMP",
        "DBAIjwrwAgUfDmAIDwkgAQkfDQPgAR8BgAQPDpACHwHwAQ4PAzAHDg8OBmAMDwXgCx8KAgAGDw0Q/wMBsAUPC1AfARAIDw58HwLwAQMKHwwBoAUO",
        "Dw4IAfAACDwODwUADA8QAg8JMAkPBRAMDwTQDg8gDg8CEAcPBlACHwHwBQIHDB8OCQcJWgkIBwPwBAUvDiALDwEQBg8GIA8NMAwPBfAADg8DMAMP",
        "DjAFDwtQBQ8N8AAfAiAFDwpwCw8HcAGwCA8JMB8QDG4fXg8JwAIPDjAODxACDw0QB4wJ8AMIHwNQCA8JQAUOHwbgHwGABQ8OkAIfwAMLARAMDwYw",
        "BQ0HAXALDwbgAggODw4HDA8GEA8dPA0fDUwdDwGwBQ8LUB8BEAcPCXAODwLwAgENHw0DgAgvDgXwAQlfBQAMDxACDwkQAgALDwMQCA8I0A4PIA4P",
        "AhAHDwZQAh8B8AgCCA7PCTAC4AYfDiALDwoZCw8MKQ8NMAwPBfAADg8DQA4PAyAFDwtQBQ8N8AAfAiAFDwpwCQ8J8AUHDwkwHxAM/wAJwAEPDjAO",
        "DxACDw3wEQoPDFAIDwlQAg0fA9AfAYACFpACH7ABDg8NAgAJDw37AA4PBvABAQkvDgGQHwJAAeAFDwtQHwEQBw8JcA4PAvABAg0PCwkPDgRgCQ8O",
        "FQ4PB/AACA8FEAkPBQAMjwAMDwEQBg8M0A4PIA4PAhAHDwZQAh8B8AMBCwcwBT8JARARAgYfAhABDQrgCA8OARALrw0wDA8F8AAODwNADA8FIAUP",
        "C1AFDw3wAA4PAiAFDwpwCA8K8AUHDwkwHxADAUAEDw1QEsABDw4wDg8QAg8N8BEBDg8HQAkPCWABDAXgHwHwBgIfwAMNDw0BCP8ECPADBB8OBJAf",
        "AjAJDQHQBQ8LUB8BEAcPCXAODwLwAAQNDwsQBh8FQAkPDgMQAw4PB+AIDwUQCQ8FAAl6CwANDwEQAgcB0A4PIA4PAhAHDwZQAh8B8AMFHwUgBQ8K",
        "BQ0PDgdACQ8GEAkPDQHgDA8KEAsPARAGDwYgDw0wDA8F8AAODwNACQ8HIAUPC1AFDw3wAA4PPh8KcAgPCvAFBw8JMB+ABA8N8AUBHz0fEAIPDfAS",
        "Bg8OATAJDwrwCf8M0AINDwsR8AIR8AMIDw4fBoAfAiAJHwXQBQ8LUB8BEAcPCXAODwLgBx8JMAUfAyAILwkgAx4B0AgPBRAJDwWwDg/wBA4PIA4P",
        "AhAHDwZQAh8B8AQFDw4CEAUPChAGDg8MAyAGDgUABh8D8AACHwQACw8BEAYPBiAPDQMOHR8ODQ4LwP8JDvAADm8KcAcPC/AFB38wAQsGEAQPDRAD",
        "CQLwAAF/AAkFH80ODwbwAw0PBzALDwvwCAH/DAHQAg0PCPAXBh8DBx8HcB8DAAELHwXgBp8BEAe/A+ACDAZQBw8NAQAEDw0DDA8KIAMB4AgPBRAJ",
        "DwWwDw5AAQPADg8gDg8CEAcPBlACHwHwBQcPCxAFDwogAQofBxARAAQfBfACCA8NAAsPARAGDwYgDw0DfwuwAf8K8AAODwMgBQ8KEAFABw8LUBHA",
        "Bg8OPB8wBg8NEAQPDRAKDwvwAAEPDjAODwf/AwbwAwYEQAECERLwBgHwCgLwAAIf/AUNDgPQCB8GEAYfBVABHwMBDQ8OBPAABg18DQIQCA6dDgTw",
        "AQgNXB8IAQ0OAwABDA8L8AMJDwUQCv8HAbAODyAODwIQBw8GUAIfAfACAgUEAAwPBQAFDwowAgUODwoBEAQODwcDBgSwAiABDgcBDa8OAAFQEcAC",
        "AVAGDwogBQ8LYAEC8AANDwMgBQ8KEA4fLi9OHwfABg8JMB8wCw8GEAQPDRABDg8G4AEPDjAODwELDw4CQAMPDgIwAQIB8AMIDgpgBQ8O8A0CAwJg",
        "ARLwCQf/CAPQBQ4HMAkIYAEZAwAIDALwLgl/DQIJDwcgAQ0JAfACCQ8GEAkcqwwfKw0cDgGwHy0fLQ4PB1ACHwHwAgYPCwAEDwwABQ8KIAoOAwIM",
        "Dw0DAAwPBwAIDwiwDAkgEQwPDTkMDwwpCvAPBg8KIAUPC/AJDQ8DIAUPChAO7wfABg8JMB8gAw8OARAEDw0gBQ8OAdABHzAODxALDwwBQAgPC/AK",
        "CA8KYAQPDfANCQ8JYAUPDfAKDQ8H8AQCAeACMAIWYAIU8A0EG2AEG/AJERABAgEAEQABCAAECQcAAfAEBAYD8AACDw0QAg0K0AG/CFACHwHwAgUP",
        "CxAIAgAGDwsAAQsPDAIQCg8OBAEFEAgPCKAFHwowBh8EIAIeAvASBQ8LIAUPC/AJDQ8DIAUPChABQAYPDFARwAYPCTAfIAsPCSAEDw0wCw8H4B8w",
        "Dg8gCg8KUA0PBfABAgFQBw8KYAQPDWABAvAECA8JYAQPDPAKBw8LBAoIYAMKCfANAw8OYAYPC/ANBA8OYAQPDvANCA8KYAYPC/ANAhiAAg8OAAUO",
        "DwXgESAODwIgMTACHwEwEbAFDwtABAgGAg4PCQEwGQEwCA8HsAUfCTAGDw4CIAUPC/ASBQ8LIAUPC/AJDg8DIAUPCnAGDwzwBQYPCTAfEAQPDgIg",
        "BA8NMAMPDgHAAR8wDg8gAQ4PBUAFDw0B8AD/DrACAVAIDwlgBA8MYAEC8AEBAwAFDwxgBA8N8AUCAVADDw5gBQ8LYAECsAIBUAQPDWADDw1gAQKw",
        "AwFQBw8JYAYPC1ARA/AEAw8OYAUPDhcBHQPwBQ4PAkAG3w2wBQ8LgAUEwAgPCMAEHwYwCA8MMAsPBvAHAgFwBQ8LIAUPC4ABAtAODwMgBQ8KcAYP",
        "DPAFBg8JMB8QDA8IMAQPDUALDwjAAR8wDg8wBQ8OXB8H8AD/DqAD/w0OsAMBUAQPDGADDw1gAQMBoP8NDrD/DrD/DQ6wAgFQAg8NYAQPDCABIAEC",
        "8AIODwJABt8NsAb/DAjQBR8EMAsPDSwNDw4CEB49Dg8GkAL/DgHADg8+HwpwBw8M8AUGDwkwHwEEDw4BMAQPDUAFDw4BsAEfMA4PATAKjwbwAAJg",
        "Bw8KYAMPDXACoAMPHk0ODw5tDh9NHg8OsP8OA6Afbh9+H24PDrAebR99H20OD7APLTwODw5sDQ8OTC0OsP8O8AIODwJAAQIBoAECsAYPDq0fDq0O",
        "CeAIDw4BIAIOXw0BEA5vBpAC/w4BwH8LcAcPDfAFB38BAAIEQAQPDVAIA8ABfwEwAR8CQAHwCQgPCmAEDw7wBQFgCA8JYAQPDHABsA4NXA0PDmwN",
        "H2wNDgOgAWACDw5gBQ8LcAHwBAQPDWADDw3wDQcPCWAGDwvwBQ8dTA0fbA0fXB0O8AIODwPwHgUPDgHwDQwPCjAHDwwwASACAUARoAIB8AoBAtAC",
        "AUABAnAIDw3wBQgOXQ4CcAUPDfAFAh9ODAFACQ8J8A8JDwtgBR/wDQgPCWAFDw3wDQQPDGADDw3wDQMPDmAGDwvwDQUPDmAEDw7wDQgPCWAGDwvw",
        "DQMPDWAEDwzwCgEfBPAdAQ0PB/AOBA8NASABHwTwSAIU8BcGDw7wBgHABAwH8A8FCAZgAxjwDQgNCWAFDQzwDQUPDWAEDw7wDQMbYAULCfANBRxg",
        "BBzwDQcLCGAGCwnwDQQODWAFDgzwCgEWAvAdAw0M8BAGAUAGBPD/8P8wAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8PgFBwbwtgESYAIEA4ACBAPw+gIYAvAWBgQB8AEh8A8IDwzwCgUH8BkFDR4LA/AVBAcE8BoCHwNABgoGgAYKBvABBQ8O",
        "EAIEIAUPDIAHDwvwBwsODw4LBPAjAhnwDwED8AcBCgYC8AYDBwsB8AoICwwNDg8ODQgB8BcEGgHwAgMfAuADDi8ODQbQBC8MBwKQBQwOXw4LBPAK",
        "CA8L8AkDDg8NBcADCw5PDg0KAtAJPwowAw7tDg8DwAgPCSACDh8NB1AMDh8ODQjwBR8CQAgPCYAJDwjwAQQPDAAEDgwgBB+MDQ8J0AMNB1AOPw4B",
        "gAILAfAUAwovAvAKAiAKDwVQAgsOBbAGLw0IAvAAAggNLwbwCg5/CfAXBB8B8AICHwHgBm8CwAgLDj8LA2ACvwPwCQcPCvAJAwovCLALnw3QAgEA",
        "BQ8MMAL/AgPABw8IIAUOHR8BMAIvDi8D8AQODwFAB88H8AEDDwwAAh8EEAPPCcABDR8NBDADEQMfA3AFDg8KwAsJBQLwAAEHDS8NBwHACwgDgAgP",
        "AgABDB8HMAEMHw4BoAcLDj8JAbABCU8MCPAJAQkHBAIBAAEJDw4B8BYEH/ADAR8B4AIDARABDQ8D8AACBgsvB1AFDw4EATABAwwPCfAJBw8K8AsD",
        "DB8LASAaBDANDwYBIAECBx8E8AADDwwwAQ8O4AHQBw8IYA0PAjABAwEgDQ8F8AQODwFABw8OjA4PB/ABAw8MEAsPChADDwyABw8J0AIIDh8JAVAO",
        "DwNQAQofDgWwAT8OCgYCgAIHDD8LBeABLw0HAlALDwsgCB8IIAgPDg0PBNADCA0fDgiAAQcOHw0IA/AUAR8E8BYDH/AEHwEABg4IAbACBBAMDwTw",
        "AwIJHwlABQ8McAYPDLACAaAHDwqwAQLgCB8NAQAHLw0GEA4PAmAMDwfwAAMPDDABDw5gDA8D8AQHDwhgDA8CkAwPBdAEQA4PAUAGDwmACQ8H8AED",
        "DwsQBQ8OEAMPDIAHDwnwAAIKHwwBQA4PA0AHDh8KAcACCQsNTw0JBCAFCg0/DAcC8AECCw4/DAYwAg4PBCAGHwYAAh8EBg8I8AEGDh8LAVACDB8M",
        "BPAYDA8H8AABAvAEAx/wBB8RDC8IAXABCA8NAQAMDwTwBQUfBjAFDwxwBA8OoAL/DgLgBR8MAAIGCy8NBg4PAmAKDwnwAAMPDDABDw5gCw8C8AQH",
        "DwhgDA8CIBFADA8FwAQPCDAODwFABg8JgAkPB8AHIAMPCyAODwQAAw8MgAcPCfACBQ4PDQEwDg8DIAUNHw0E8AMBBAgLDi8BEAgvCwcC8AcDBwwv",
        "DggCEAgPCzAFHwUIDwoAAw8K8AIBBx8NATACDQ8OBvAaCQ8J8AAFDw4MCggHBQMBsAMf8AQfARACCA4PDQNQBQ0fCgEADA8E8AYHDw0wBQ8McAMf",
        "oAIPDq0ODw7NDwLwAAQfCiACBw4/AmAIDwrwAAMPDDABDw5gCw8C8AQHDw1rDg8CEAIfAjAMDwXABh8FIA4PAUAGDwmACQ8HsAcPBhADDwsgCg8H",
        "AAMPDIAHDwnwAwMNDwwBIA4PAxAHHw4H8AoECQ0CEAEIBAHwDQIHDS8BAAEfAjAIDx4PAgABDwzwBAQODwwgAw4PDALwGwYPDPAABp8NCwoIBgUD",
        "ASADH/AEHwEwAQkfBSAFDR8KAyAMDwTwBgEODwMgBQ8McAIGAfAJBw8K8BAFHwYwAQcOHwkBUAcOCPAAAw8MMAEPDhAODwEQCw8CBh8NA+AHrwIQ",
        "AR8BMAwPBdAIDw4BEA4PAUAGDwmACQ8HsAcPDgEAAw8LIAYPCgADDwyABw8J8AQDHgQgDg8DEAEMCAEwAfAWBQwB8AcECw8BEAoPB0ALHwsgDwjw",
        "BQMODwgAAQ0PCgHwHAQPDvAAAgMEBQYICs8NGx8FAwHwAR8BUAYfAwYNHwoDQAwPBPAHDA8GIAUPDPAUBw8K8BEIDw4BQAEOHw0DQAIBwAMgAw8M",
        "MAEPDhAODyALDwIGCw0PCeAHDwhgDA8CIB9ADA8F4AoPChAODwEAAQ0EAAYPDowODwfACw8IAAMPCyADDwwAA88J8AUDATAODwOQCwnwEwILHwrw",
        "CQMgBg8KQAEODwcgBPAHBh8CCA8L8BADBLMFHwHwBQIfAQIDBQcJCgwOrw4M0B8BYAYvDgkCYAwPBPABCg8+H04fXg3wAwENDGsNDw57HPAIDQ8I",
        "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",
        "CfACGQcFBAUfBFALDwQgBQ8LIAsPBvAJBA8N8BUBCR8NA/AOAh8BsAMf8AcIDwjQBQ8L8C4B/wUO8AoCH3ABCg8NAfAACo8KAQ8OYAwPAvACEgHw",
        "CQEC8AIODwFABw8JgAkPB7ACDj0fLQsDDwtQHjAJDwTQDQ8EQAINDwwCQAcOBTADDw6wAX8LkAUvBfABAX8NAUALDwQgBQ8KIAgLBPAJBA8N8AoC",
        "sAMMHwegAvABAh8BsAMf8AQHDQgK/wIMCA4B0AIB8AoBAvAAAfADAQLwCgEfAkABBw4PDgbwAQEgAw8MIBEPDmAFBgHwAgj/DAvwAg4PAUAHzwfw",
        "AQMPCzADDwxQHjAJDwTQDQ8EUAINDw0CQAFAAw8OsAEKDw4HCAkLDg8FEAcEMAMfCR8E8AEHHxcICQ0PCkANDwUgBg8J8AURcAQPDYAR4C++L44v",
        "8AECHwGwAx/wAwENPw4JyAkOLwbQDP8MDvAwAR8FMAMODw4IAfAGAw8MMAIf7A2wCA1sHw1MDR98DQrwAh8BQActbC0I0AEGAQMPCwAFAgADDwwA",
        "AgEgHjAJDwTQDQ8EYAEKBgGgAw8O0AwPBCAGDw4BBQ8OBBABDg8IAAcPDgLwAQoPCiACHwUwAgMBIAcPCfAFCv8GCeD/DvABAv8C8AUDBw0fDQSg",
        "BQ0fDAMRwAweXQ4fXR8OXS6wDg38CR0LsAQNAkABCAMBIAEgFwEECQLwBQMPDDAD/wEO8AQIDwtgCw8J8AUGBSABHwIFAaAD8AQEDwgDDwsEDwcA",
        "Ag8MAAu/BNAN/woO0AMPDDANDwoACR8EAAkPCiAKDwvwAQIODwQgCA8OAgFwBw8IQBHQCh1sDR98HQngAgGQBw8JEAEKHwVQAQLwAQIf3h/wAx4D",
        "EAUMHwlwBg0fDAUAAw8OwAFwCw8IUAgPCnABsP8NC6ABDQ8MATAGDwsQAQkNAUAKDwbwAQIGEAQPDRAEEAGAAlACsAIIQAUPDgNgAQ0PBgADBwHg",
        "BR8DEAEUAg8OAQABCQdAAg8M8AMIDwUDDwsADgwAAg8MAAkLKh9KCwTQvQ4PDr0O4AsPBiAFDgcQCA8OBg8OASABDQ8H8AEGDw0gAQ0HBA+OD14P",
        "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",
        "MAwPA/AECg8HQAcPC5AIDwnQDg8CIAMPDIANDwRQCwgB8AEEDw7gBQ8N8AEHDwggBw8JAAIRYBECEB8C0AYPCSAHDweAAw4PCvADBA8JEAEPDBAF",
        "DwwABQ8JIAEODwIADA8E8AIfUA4PBWAODwPwBgkPDgIwCQ8IIAUODw0D8AECMAwPA7AfAfAHAw8MIAQPDAADDw0wDA0CEAwPCfAKAx8B8AwJDo0f",
        "jQ4L8AELDwdwAw4PDR8J8AkEDwwwBg8HMAsPAzAMDwPwBAoPB0AHDwuQCA8J0A4PAiADDwyADQ8EUAGwAQ0EMAQPDuAFDw3wAQcPCCAHDwkBvw0Q",
        "DA8F0AYPCSAHDweQBR8G8AIEDwkQAQ8MIAwPBgsPAzAIDwoEDwzwAx9QCQ8JYA4PA/AHDA8IMAkPCCAHDwsB8AEGDQEgDA8DsB8B8AMGIAMPDDAN",
        "DgIDDw0gCQ8LEAQPDQHwCgMfAfAWAw8N8AwIDwpgAg4PCgAGHwnwCAUPDjwNDw48Dg8NPB8D4AowCg8HQAcPC5AIDwnQDg8CIAMPDIANDwTwAwsf",
        "BSAEDw7gBQ8N8AEHDwggBw8JAb8NEAsPBtAGDwkgBw8HoAgPDgLwAQQPCRABDwwgAw8NAQVAAQ4PAwUE8AMfUAYPDGAODwPwBwMEQAkPCDAF8AMN",
        "DwogDA8DMAUPDEAfATAGDQygBA8HEAMPDDADAQAEDw4QCA8NASAS8AsDHwHwFgMPDfAMBQ8NUAENDwogBR8H8AcG/wYF0AcPByAKDwdABw8LkAgP",
        "CdAODwIgAw8MEBFADQ8EEEGwBS8GEAQPDuAFDw3wAQcPCCAHDwkAAgGAAQIQCQ8I0AYPCSAHDwdwAhUBDA8K8AEEDwkQAQ8MMAoPCGAIDwngAgkB",
        "IB9QBA8OYA4PA/ACAhGACQ8IgAECAbADHwQQDA8DMAQPDEAfATAHDwygBg8OAgADDwxgAhUABA8NAvARAx8B8BYDDw3wDAMfAUALDwwBMAcfBfAG",
        "EfAEEdAHDw4BEAoPB0AHDwuQCA8J0A4PAiADDwwQCu8JwAMOHwUABA8O4AUPDdACCwAHDwggBw8J8AAHDwrQBg8JIAcPB3AGHwADHwPwAAQPCRAB",
        "DwwwAw8OAVABHwLQCw8MAhAfIAQMER8BUA4PA/ACC/8JB8AGDw0QDA8DMAQfTR9NDg8LsAoPCQADDwywAwLwCAECAWADHwFgAQIB8AACDx59Dh+N",
        "Hg8D4AEfAjAGDw4CUAoPDgLwAggODAoIBgQBwAEFCQweCgHACg8JEAoPB0AH3wnQDg8CIAMPDBAJDw49Hw08Dg8J0AIMHwMEDw7gBQ8N0AsPBgcP",
        "CCAHDwnwAAYPC6ABCQAGDwkgBw8HcAUPDhALDwrQBAEEDwkQAQ8MAAMCAQAKDwgQHAsKCA0PCNAGDg8OAwAfEAMODwkADg8DUA4PA/AABAALD/4G",
        "HwfQCw8GAAwPAxADAAT/AAuwAQ4PAgMPDDAIDdwNAfAAA/8GBvAAAv8KA/AADg8DIAEODwZgAQ0PDPABAQ5vDQsHA2ACCQ5fCMABDg8DAAoPBxAB",
        "EAcfnh8J0A5vDBAJDwcwDQ8EMAkPCOABDA8NBQ8O4AUPDdAGDw0HDwggBw8J8AAFDw2gCA8VDwkgBw8HAAFQBA8OEAQfArABDQoEDwkQAQ8MAy8e",
        "Dw4BAm8OAdACDA8OAx8AAw4PCwEADQ8EUA4PA+AFDwsD8AkBBsACDwwADA8DAAEOCgQPDEAfATAHDwvABg8IAw8MEAoBCf8A8AEDD/4DHwbwAQIB",
        "8AYBAgHwAA0PBSAJDwuABB8G8AEBAgMEBggLDT8OCgUBAAEJLwsHAwEDHwHABg8KAAoPBxAKCwEHDwuQCA8J0A4PPA0PDBAJDwcwDQ8EMAkPCPAA",
        "Ag4PDQ8O4AUPDeALDwwPCCAHDwkQAcADDw6gCg8NBQ8JIAcPBwELBUAEDw0gDQ8IsAIfBg8JEAEPDAUfHA4fCAELDwgCBAYMDwfwAAoPDh8EDg8K",
        "IAsPBVAODwPgCi8H8AcDDA8GwAkPBAsPAwAKDwkEDwxAHwEwBw8L0A0OAw8MAAcPCRHADg/wAgHwBCHwKwwPBhACHwOQCg8OAfAIAQQHCz8KDg8O",
        "CAJACw8F0A0PAQoPBwADHwMHDwuQCA8J0A4PAiADDwwQCQ8HMA0PBDAJDwjwAQQvDuAFDw7gAi8IIAcPCQAB/wGgAQ4PCQ8JIAcPBwoPDEAEDw0g",
        "CA8KAAgBkAgPDQ8JEAEPDAAIDwcQBA8OER4BEAUPDfABCk8HMAoPBlAODwPwAAQNHwsC8AQHLwzAAg8JCw8DBg8NAQQPDEAfATAHDwvQBg8GDwwC",
        "HgLgDg/gAg0HAfAFBQ4E8AER8AMB8AMLHx4vri8I8AwBBQkOLwgBUAgOBdAFDwcJDwcACw8IAAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCPAC",
        "Bv8F8AAIHwggBw8JEA3/AAKgBg8ODwkgBw8HAx8DMAQPDSADBAADDw0BgAENHwkQAQ8MAAEeARANDwYACA8HIA0PBfABCh8OBEAJDwdQDg8D8AIH",
        "Hw0DEBGAERABCh8OBwHQCg4LDwYeAwAEDwxAHwEwBw8L4A4KDxwPBvAADg/QAQwfDgbwAwcfDQHgAf8GAvACCv8EDgLwDgQfDB8OB0ADAvAADgwJ",
        "DwcGDwwQBw8LkAgPCdAODwIgAw8MEAkPBzANDwQwCQ8I8AMK/wTwAAF/CRALDwdgBg8NEAECAbALHwkgBw8HAAsPCTAEDw1QCQ8NoAQfCRABDwwQ",
        "Bg8IEAcPBwABHgEQBw8L8AILDwpQCQ8IUA4PAxABAgHQAw0PDgQACK8JAAEMHwgB8AAEDw0PDg8FEAQPDEAfATAHDwvgCA4vChABDh2sH+ADCS8L",
        "AfAACR8MAvABHwz7AAwfAfACCg8IcAkPCFAR8A4BDg8JAAIJHw0F8AUIDwoPCR4CEAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCPADAh8G8AAC",
        "8AEKbwkQCQ8JYAQf8AEDfwgABQ8OMAQPDUABDg8HsAtfDBABHgEAAgMgCQ8GEAIJAfACAg4PBUAI7wPgAQkfBQgPjg8JAg0PDQPwAw0vBiAEDwxA",
        "HwEwBw8L4AMvDAEQAf8A8AECCR8OBMABCx8KAfACHwLwAAEfAfACCQ8JcAkPCGADBvAACwgGBQMCYAkPDDACCx8KAvADAg8OLwUgBw8LkAgPCdAO",
        "DwIgAw8MEAkPBzANDwQwCQ8J8AQIDw3wEgQPC1EQBw8KYAIfAfABCw8OTQgQDg8EIAQPDUAGDw4BsAUfLA0MIAgPB1ADDw3wCAQPDgEwCO8D4AEL",
        "LwegAw0PCwHwBAkfBzAEDwxAHwEwBw8L8AAODw4CMAIBsA4P8AMEDR8FoAMNHwfwBB8C8AABHwHwAgkPCXAJDwhQBB8E0AFvDQwKCQcGHwRQBQ4L",
        "AvAECy8HMAffCdAODwIgAw8MEAoPCDANDwQwCg8J8AQBDg8G8BIODwFgBQ8McB8D8AEFDw5wCg8IIAQPDUALDwjQDg8BYAIPDmAMDwXwCAkPCjAI",
        "DwmgAQIB0AIMDwoGHwWAAg4PCvABAQIBEAQfAxABAgQPDEAfATAHDwuwAgEQCg8MEBHgDg/wBQofBYAHHw0E8AUfAvAAAR8B8AIJDwlwCQ8IYAoP",
        "DdABFwgJCwwOjw4NCwkIBhUC8AUHHwpABx+eHwnQDm8MEAsPCTANDwQwCw8K8AUHDw3wEgoPBGADDw5wDQ8F8AINDwVgBQ8LIAQPDTADHwHQCg8G",
        "cA0PBVAHDwvwCAIfAyAHDwnwCQYBAg4PCBAFHwRgAQ0fA/ABBa8LBA8MQB8BMAcPC7CfBAABAgGgDg/gDA4FMAgfBFABCx8KARABGgHwAP8GAfAC",
        "CQ8JcAkPCGABDQ8H8AYCAwUGDg8cDo8ODAsI8AACHwdABw8LkAgPCdAODzwNDwwQAgMCMA0PBDAi8AUBDg8G8BEGDwlgAR8BYAsPB/ACBw8KYAIf",
        "IAQPDTAKDwngBg8KcAgPC1ACHwLwCAgPCiAHDwnwCAYPDQMFBDAKDw4CUAsPDg8OAvAABQ49Hz0LBA8MQB8BMAcPC7APPR8dDgQBBO/gDQ8FQAkP",
        "DgFADQ8OBTACHwHwAB/8Ah8B8AIJDwlwCQ8IcAUPDgHwCAEfASACAwUGCAkLDA4fCrANDi0fDh0eAwcPC5AIDwnQDg8CIAMPDIANDwTwDQoPDPAR",
        "Ag8NcB8CYAkPCfACAg8OAWAODwMQBA8NIAIPDgHgAQ8OcAMPDWAMDgXwAAIBUAEODwMQBw8J8AgDDQ8OBDAJDw4PDEAGDw0BCQ8NAfAFDA8DMAT/",
        "AAzwAAMPDCAICwQNDDsMHw0bHA0B0AwPBVAKBgFAAwkBQAIf8AEfAvAAAR8B8AIJDwlwCQ8IgA0PB9AMCgcFBAMBIAQPDcABAwSwDa8DBw8LkAgP",
        "CdAODwIgAw8MgA0PBPANBR8C8BEOD3AfBGAHDwvwAwwPBGALDwUQBA8NIAoPB/ABDQ8CIAIBIARwAgEgAQKwDp8LEAcPCfAJAQofBAADDA8MAgwP",
        "ByABDg8DEAoPDPAFDA8DMAUeTR8OTQ4L8AADDwwQAg4PDAFQCg8K8AQLDwXwBgIf8AEfAvAAAR8B8AIK/wgOAcB/Dh0PDQcGBQQCAfAGATAKDwcg",
        "AQAHDwuQCA8J0A4PAiADDwwCD24ffg8D8AUODwfwEQwPAmAbBWAFDw3wAwgPCGAJDwcQBA8NEAMPDfACCg8FIAv/BAKgLl0eBRAIDwrwCwkPDgMH",
        "DwcQAg8OAhAIDwkwDA8K8AQMDwOwHwHwBwMPDCACDQ8MUAIODwTwAwsPBfAGAh/wAR8C8AABHwHwAgv/CAwBwBcYCgsMDQ6vDQwLCggHBPADCg8H",
        "QAcPC5AIDwnQDg8CIAMPDAL/AwOgEgFgCg8M0AES8AAKDwXwAQMf8AMFDwtgBw0GEAQPDRAHDwTwAggPCCALHi0ODw4tDg8OLR4PAvABBQNQCR8O",
        "DAkGAwHwBgkPDhEwCA8KAAEODwIwAg4PBvADDA8DsB8B8AcDDwwwAQwPCVAIDwzwAwz/C/AB/wYB8AIRgAkPCJAR8AcBCw8JBQcICQoLDQ5PB/AD",
        "Cg8HQAcPC5AIDwnQDg8CIAMPDAACAVANDwRQAQIBoAf/DAmwAgEQCQ8HIAIAAaABHwLQASADDw6wBA8NIALwAwYPCoAMDwUgBA8NAfAGAQ4PBEAH",
        "DA5fCwUB8AQLDwtAAQ4PBAcPCVAFHwPACA4LCAUNDwOwHwHwAwQMCQUEDwxAAg4PBUABDg8G8AIMH54fni8B4AEOHUwODw58HQ4C8A0JDwjwFAwP",
        "BWADAgEDBQgE8AMKDwdAB98K0A4PPQ4PDIANDwTwBAf/DAmgAq8BCQ+uHwTQTh8+DwRQBA8N8AMCDy4fLg8wBg8MQAgPC/AGCA8MgAEDBgoOLw4J",
        "BPACAQ6PCA2vCrABDl8JA6AfAvADDE8NAUAEnw3wAgGgAw8OAqAB8AkGDw4B8BgJDwjwFA4PAzABBQsPDPAICg8HQAjfCtB/DYAODwTwBAIDEfAG",
        "EQMCoAIPHk0eDwEJ3wfQDq8EUAQPDvADAp8gAg4PBEABDg8F8AQDHwPQAwcNLwwB8AEFHwxLCgYPDYsMAdACBAcKDi8NCAFgAR8C8AMBBAcLDi8L",
        "BDAIH0scBvAOCw8I8BYBDg8H8BgKDwnwEwEfAyALLwwG8AgLDwjwBAHwEB8F8DojgiMC0AIBgAIBUAUf8AQCAWACIAsPCmAJDw3wAwENDwjwAgQM",
        "DwbwAwsPCVAKDwbwDgMIDR8LYAIfA/AIBAovBTANDwTwFAYPDQHwFwkLCPAYCQwI8BMCCwwDIAYLBwPwCgsOCPAlFgPwawQaAfAQAgkCYAMIAvAD",
        "AQsM8AUE8AQFDw4BUAIB8BEGDAJgAhoD8AoBCQpABw8K8BQLDwTw//B7AfAbA/BLEfAWA/D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8KEB8AMB8FsD8CER8EAFBPARBAUC8LYEMAQIBQHwAAMHBtAH8AACHwjwBAIICx0LAwACDQHAAjAMA/AF",
        "BAwLwAQLCvAPBwsK8A8FDw4JA/AdBw8N8AwCBvAhCg8OAvAQDA8GkAYdDg0JwAEH8AQDQAIFwAENCwXAAx4E8AQDBkAIAvADAgbgBR8B8AEfB+AI",
        "DwoBEAwvDAgDgAMHCy8OAbAKDwjgAR8G8AQGTw4BDA8IwAoNBAAEDw0BkAMLDQ4PDQYgAw8OwAUPDPAPCQ8N8A4BDT8MBfAbBg8L8AsEDQ8JYAIU",
        "IAELDh8NB/AMAg0PDAHwDwsPBZAKTwagAQwPBIADCgUBUA4NAyALDgOwCi8NBKABHwPwAwUODwMgBx8LBOACCh8E0AQfAfABHwbgCR8MEQUICg4v",
        "DQcBIAEGDD8OCwkDoAEMHwTgHwbwBAYIBAECDQ8WDw4BQAoMCAQgDg8DAAwPDKAGXwMQAx/NDg8L8A8IDwzwEAMHDS8MBPAZBg8L8AsCCh8LAUAF",
        "Dw4gBh8NDh8E8AwCDg8L8A8LDwWQExEJDwmgAQ0PDIAILwsHAxAEHwIQBB8IsAEGCy8IkAEfA/ADAQ0PDSAHDC8LArAIPwnQA/8GBfAABQ4PDAEw",
        "AgcNHw4IBAovDgkFAvAAAQ4PDeAfBfAJBw8KAA4PBzABPw4JBg8OAAIfBKAFBgIAAQsPCRAC/wEL8A8HDwvwEwQKLwsD8A0JA3AFDwtwCQLwAwcf",
        "CUADDw0gBw8JEAcPCPANAw4PCfAOCw8F0AYPCrAEHwVwCV8OCgsPDCAMDw4B4AMLHwqAAR8C8AQDDg8IMAMJHw4GgAEMHw0HAeAC/wYE8AEDDg8L",
        "YAMJPw4JBPAFBR8F0B8F8AkEDw0ABw8MQAoPDQw/CQAIDwzwAQUPDBACDw5ABg8JQAUPC7AECAHwAAcPC/AEAw0HAcACCS8H8AQBUAofBmAFDwtQ",
        "AQsPC6ADcAcfBDADDw0gBw8IEAMPC/AOBB8H8AIRgAsPBRAGA2AHCAEGDwrACw8LcAEfBwYKDj8GEAQfB/ACBx8HgB8C8AUGHwFAAQofCWADDh8H",
        "8AICHwHwAR8E8AIDDg8JUAILPwwC8AcLDw3QHwXwCQIfAAEfATAFDwsAAgcODwQADQ8G8AECHxACDw5ABg8JQAUPC7AIHwoD0AcPC/AECC8KBMAD",
        "DB8LAfACDQoCMAUOHwlQBQ8LQAEMHwwBgAEODARgCg8NMAMPDSAHDwgQAg8M8A8GHwXwAQUOCAJgCw8FAAMfDgsIBQEAAR4BBg8KwAQfAXANDwQg",
        "AwofARAKDw3wBAgfAXAfAvAGDQ8HYAUODwpABR8MA/ADAh8B8AEfBPADBB8FMAYODwwEAwwPDgTwBgQfA8AfBfAKHwEADA8EMAQPCxACDw4AAx8B",
        "8AIfAQACDw5ABg8JQAUPC7AIDi8MBbAHDwvwBAQJDS8MBsAGHw4E8AADLwoCIAEKHwpABQ8LMAEMHwmgBC8MBUABDg8DIAMPDSAHDwgQAQ8N8BAI",
        "Dw4D8AAJLwwGATALDwUABG8NCw8HAAYPCtANDwdwDQ8EMAoPChABHwbwBQ0PB3AfAvAGBQ8NcAQODwcgAx8K8AUCHwHwAR8E8AQHDw0BAAEKDw4G",
        "MAcfBvAGDQ8HwB8F8AoODwIACQ8HMAQPCxAHDwgABw8K8AMODwMAAg8OQAYPCUAFDwvQBQovDQaQBw8L8AcDCi8NBiACcAMNHwbgAQcMLwkCIAUO",
        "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",
        "sAsPBPAIAR8CUA0PBGAEDwzwDAcvCQHwDAoPBwACDAJQCw8F8AkCHwHwAR8E4AIEAwf/BgcCAwHwAAYPDPAXBx8OIAoPBiAFDwtAHwLwAgMOHxAC",
        "Dw5ABg8JQAUPC/ABCg8FUAofBAAGDwsgAg4PCfABBQ8LMAYNHw4GQAENDw4D8AQNDwMgCh9OL24PC+ACDw5QBAYEEAEUIAUHBfAHAQkfDgQwCB8N",
        "BwHwBgEPDkARQAcPCFAB8AIODwRQDQ8EYAYPCvADAhFgBA4PBXABAvADCQ8IAAwPDFAKDwbwCQIfAfABHwTgBw8LAQIwCQ8IsAECAQoPB/AABg8N",
        "8BgNDwwgCQ8HIAUPCzABH/AEBQ8OEAIPDkAGDwlABQ8LwAIBEAoPBRABIAEMDw4BBg8LIAwPC+AOHQ4PDh0OAhAGDR8LATACDgsB8AACARANDwMA",
        "EQr/AguwEQACDw4QAfACBQwC8AUCCx8IAAQNDw4H8AYBEAEPDhARAAj/AALwAQ0PBVANDwRgCQ8I8AMO/wcC8AIIDwgAAw4PB0AKDwfwCQIfAfAB",
        "HwTgBg8LUAcPC+AKDwbwAAUPDfAYBg8LIAkPByAFDwswAg8O8AQFDwwQAx9NDg8OTQ4PC8AMfw0wAg4PCgYPCxAKDw0B4I8CMAYODw4EMAPwAgp/",
        "BgIBUAUPC2ABArAIfwMACg4NDAsKCQgHBgUEAgEAAg4PCPAHBx8NHwoC8AcNfwUACA8Mug4PAfABDQ8FUA0PBGALDwbwAw4PDHsPDosfAeAYAQgP",
        "CRAGHwIwCQ8H8AkCHwHwAR8E4AUPC1AGDw3gCg8G8AAFDw3wEwEwCQ8IIAgPByAFDwswAw8N8AQHDwkQA/8BDMALDRwODw0MDQxABB8KDwsACA8N",
        "AvAAAhAFDwsQEUACDR8GgAawCg4dHx0OBgADUAUPC/AFCA4dHx0OAwAM3w4PC8CqCw0OHwgLqguwDC0fHQ4FAAcPBwAEAVAEAQANDwHwAQwPBlAN",
        "DwRgDQ8E8AMNDwNgAg8NcAEfAeANDwMIDwkgCw8JMAkPCHAB8AACHwHwAR8E4AUPC1AECQjgCg8G8AAFDw7xBAIDAqABDgggDA8FIAgPCCAFDwsw",
        "BA8M4AcCIAoPBiAB4BHwAQoPBYAILwsDDw4D8AQFDwsgCgwDMAELHwdQBA0PA+ANDwMQAQsOAUAFDwvwCAIPDkABBw8OEwQFBgcICgsNHwwBwA6v",
        "DgMODQe/DuABDw5ABw8HBB8JAiAIDwwADQ8B8AELDwZQDQ8EYB8C8AMNDwNgAg8NcAEf4AIPDQAIDwkgAx89Dg8OXQ4PCfAAAx8B8AEfBOAFDwvw",
        "CAoPBvAABP8IBqAJHwsRHwIgCA8IIAUPCzAEDwvQBQ8OBRAODwJQBAkHQAYKB/AFCg8FkAwfCwAHA/AFBQ8LEAQvB0AIHwggAQkvCOANDwMQAQ4P",
        "CUAFDwvwCAIPDmAJDwpwCw8NAdABQAgPByABAAIQASALDwNAAeABDw5ABw8HAQYMDw4HAwwPDQMADQ8B8AELDwZQDQ8EUAEfAfADDQ8DYAIPDXAB",
        "H+AHDwkACA8JMAv/AAnwAAT/BgXgBv8MBvAABP8IBrAHHwwGDw0wCA8IIAUPCzAFDwrQBA0fCAQPDWAGDwtABw8J8AUKDwWQAx8L8AgFDwsgAwwf",
        "CkAJDgQQAg0fCwPwAA0PAyAFHwIwBQ8L8AgCDw5gAQ0PBlAKDw0C8AUIDwewCw8D8AUBDw5ABw8HIAUNLwkBEA0PAfABCw8HUA0PBFACDw7wBA0P",
        "A2ACDw1wAR/gDQ8EAAgPCTAFDw6wEQLwAAQfXh+eHwbgBg1MH0wNDw4sDg8NTA0G8AAEDw6AAh8DYAECAcADDi8IMAgPCCAFDwswBg8K8AAIHw4P",
        "CGAFDwpABw8J8AUKDwWgCg8M8AgFDwtACB8MATACEAMODw4F8AINDwMwCw8JMAUPC1AR8AACDw5wAw8OASABCw8MAfAGCA8HsAsPA/AFAQ8OQAgP",
        "ByAFDR8OAyANDwHwAQoPB1ANDwRQAw8N8AQN/wfQBA8NEAgPCUAODwTwDwFgCw8J8BEEDwtACA8IIAUPDPAHBA8OgAIfA/AIAg0fBDAIDwggBQ8L",
        "MAYPCvABBQ4fAxARIAUPCkAHDwkgAQIB4AoPBaACHwPwBwUPC1AFHwwBQAQODwsC8AMNDwMwAh9OH04fB/AAAg8OgAkPCjAIDAHwAgQKKQwPDCkK",
        "AxAFCikODwopCgXwAAEPDkAJDwgABAwPDgcGDw4DEA4PAvABCg8HUA0PBFADDw3wBA0PDGsMH3sMH9AKDwcQCA8JQAsPCfAXBA8OAfAQCg8FQAwP",
        "AzALDwfwBgQPDoACHwPwCQcfCjAIDwggBQ8LMAYPCfACCB8LAQAK/wQF4AoPBbAKDwnwBwUPC2AEDg8LMAQODwrwBQ0PA0AL7wfwAAIPDoABDg8D",
        "8AgGrwQQBq8H8AABDw5ACQ4IAAoOCAEQBA8OAgAdA/ABCw8HAUANDwRQBA8M8AQNDwNgAg8NcAEf0AMMARAIDwlABw4I8BgNDwbwDwIPDUADDw1A",
        "Ag8OAfAFBA8OgAIfA/AIAQ4PDg8GIAkPCwUDAgUPCzAGDwnwAQIODw4PCwAKDi0ODw5NDg8OLQ4PBeAKDwWwAw8OAfAGBQ8LcAQfCRACDg8J8AYN",
        "DwNABQ8MIAUPC0ABAgHwAAIPDjAGDj0fDo0ODMARIAgPByAREBEgCw8DIBHwAAEPDoARQBfwBgs/Dg0MCg4PBwJABA8M8AQNDwNgAg8NcAEf8AMI",
        "DwlAEdABAvAJCA8L8AwiCQ8GQAoPBlALDwjwBQQPDoACHwPwCAkPCwMfAxAKbw4IBQEABw8J8AEKDwoDDg8IQAUPCkAHDwnwAQEgCg8FEAEABAIB",
        "UA0PBUABAgGQCA4dDh8dHkAGHwUBDQ8K8AMCIA0PAxACEAEfAhAFDwvwBQIQAg8OEBEG/wIM8AIIDwewCw8D8AEBAgEAAQ8OAAECAQwN7A0OCPAA",
        "Cw0ejw4LCAUCBQ8M8AQNDwNgAg8NcAEf8AMJ/wgOsAIBoAMfAqABAsABbw4NHB8JBwUEAwEABQwH8AUFDw6AAh8D8AcFHwMABw8NAQAEFgcJCw1P",
        "HQ8J8AAHDw4BAAUfBTAFDwpABw8J8AADnwIL/wIDkAiPDlAJDw4LDwzwAwKfAhALDwcQBQ8L8AWPCRFQCA8KYAECwAIBIAgPByAREAEwCw8DMAGw",
        "B48HDf8CCPAFAQMEBggKDF8ODwzwBA0PA2ACDw1wAR8B8AIJ/wgOsA7/DA7ABQs8HQ6vDgwKBwUC8AMFH4ACHwPwBgEODwggDA8JcAEEBgkNPw0H",
        "AbAGHwYgCQ8OASAGDwpABw8J8AADDn0OAgkMDQ7vA5ARYAECUAENHw0B8AMCDw5dDg8CEAcPDBAFDwvwBQ8OTR4JYAIfAvAFAr8MAAPPA6AHDw5N",
        "Dg8HAgFQBA8NYBHwDQMGCQw/DgkD8AEO/wcB8AIRgAQfAoABArAO/wwO8AcBAgMEBQYICgsNXwrwAgYfAXADHwTwBwMKMAUOB8ABBgsfCcABCwkw",
        "AQ4GMAcPC0AIDwrwHgHwDQYfBvASAwgEEAYPC/AWCQ8H8AYCG4oLCgACG4oLDAKgAYABcAsPBvAaAQUKDg8NAvABHfwFDQLwDAENDwfwCAMB8AoB",
        "A/ASAwUJHQHwAgIVAXADHATwDgHwAQMG8AYBQAQIBkAECAbwPRwE8BcGDQvwFwbwQwoOAfAdAQcC8DcEDQvwTQHwuQHwmAHwagHw//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D0BAYE8P/wqwMGBPASAQPwEwEF8AEHCwwtCwbwAAUDcAkPCUAB",
        "CwwdCwXwAQKAAh4BEAEE8AgIA/AIAwnQBeAREgHwBQYD8AcBBQjABgLwCggJAqACCQFgBgkFQAIKA1AGBMACAdABEgHwBgMBcAQIAeAIBcAFAmAW",
        "AkAFBGADB8AFwAILDA0MCfAGAQoBYAgPC2AGDi8NB9ABCgMQAQsNASAGDg8OCCACDh8NCPAAAQwPAvAADW8G0AcPC3AIDwhABF8B4AcOAYAfEAIM",
        "DTADDh8NB8AGHwsC8AQCCx8GsAgPBMADXwrwAgMvCgUB8AACBwwvBaAFDwyABA4MCQcGBAMBYAEODwaQAQ4PC2AIDwpABw8OQAEODwagAQwJwAI/",
        "DgbwAwINC2ACDR8JArAJDw4CoAgPDQJQCw8GQA0PBVALDwqgBg8GcAYBEAZPBVADCbABDA8JYAgPCmAMDy0fAsALDwoQBB8JIAo/BBAFTwPgAw4P",
        "CvAABgQCAQABCQ8N0AkfA2AIDwhAAgQDEQ4PA9ACHwaADw4QAg4PByAGTwKwCz8I8AIHDi8MAZABDg8OArAGbwXwAQcMPw4HAbADCk8NB6AGHwdw",
        "CI8NCwkHBQMGDw6wBR8HUAkPCEALDwhACA8OAaAFHwRgBwYgBV9gCQKQBx8IUAEGDB8OB4ABCx8HsAMODwwBQAwPBDACHwFABR8EoAofAlAEDw4I",
        "AQMEAgEJDwdABx8FsAkfA1AHDwlgAjANDwTABR8DEAcfAxAEAgEJDwgQEhAMDwXwAAYfA/AFAR8BwAEODwpgCA8IkAwPA+AJDw2ADw4gBw8OIAIB",
        "EAwPBMADCi8LAdABCy8LBMADDg8LsAIDEQABDg8H8AQECQ4fDQSAAQkvDQkEAdAIDw4BYAMLHwsJCw0OjwfABx8CQAoPBzABHwMwAg4PBsAKDw1Q",
        "Bh8FEBIBAAIfAUAGDw4BkAofA3ADCx8LAVACDA8OBNADDg8JQA0PAjAGDwtAAQ4PCbABDQ8LUAUMHw4IARAHDwcgAgwfCNAMDwtQBw8JsAwPBNAK",
        "DwsgCw8KQAQPClAKDwXwAQwPCvAGDA8F0AcfAlAIDwiQDA8D4AEODwVwDw4wDQ8FUAsPBOADDB8OA7ACDR8OBfAABR8FUAIBgA0PB/AHBg4fCGAD",
        "Dh8MBfADDQ8HMAQFIAgPDgIgAQMEBggKDg8OAdALDwpADA8FMAYPDEAKDwzQAQ4PBlAKHwNQDg8BMAEODwiwDA8LkAYODw0CMAUODwwC8AAEHwQg",
        "AR9ACw8HQAoPDQHABB8EIAUKEAIIDg8OBwAHDwcAAQgfCwPgAx8EQAcPCbAMDwTQAh8DEAMfAjACDwxQCg8F8AEDHwPwBQkPB9ABDg8IUAgPCJAM",
        "DwPwAAcPDBABAgEgDw4gAQkPClALDwTwAQcfDgOQAQ0fCgHwAgoPDVAcAXANDwfwCAEJHwpABR8OBfAFBQ8OASAMDwUgCQ8NAXANDwfgAx8DMA4P",
        "AjAMDwYwBB8D4AYPDTAGAQAKDw0BQA4PATAJDw3AAx8EMBIwAgwPDQEQCR8JAfACCA8MIAMPDDACHwEwBw8OA+AJDwogDQ8FIAEHDg8EBw8IBg4P",
        "DQXwAgkPDEAHDw27Dg8E4AkPCyAKDwhADw1QCg8F8AILDwowEeAIDwngBw8OUAgPDZsODwPwAAEODwQAB68KDw5QCw8E8AIFDg8OAoAMHwnwBAEO",
        "DwUwCR8EcA0PB/AKBh8IIAQfDAHwBw0PBRAEDw4BMAsPC2AGDw4B8AAKDwogAQ8OMAMPDTABDQ8I8AEODwQQAg8OEQwPCUAODwEgBB8E0AkPCzAK",
        "DgMwAQwPCwAEDw4F8AQBDg8DEAQMCDAEDQowBB8F8AACHwIABg8LUAIHAAc/DPAEAh8EMAf/AATgAh8CEAQPDkAOD1AKDwXwAgQfAhAC/wML4AEO",
        "DwVACN8D8AEJDwkABgw7HysMBw4PAkALDwTwAwMODwwBYAkfB/AGCA8LIAUfB4ANDwfwBAFQBR8EAAEODwrwCQgPCxAMDwZAAQ0PCEABDg8G8AED",
        "Dw4BEAIMCzAHDwcwCQ8M8AIIDwoQCQ8LEAMfAzAODwEQAQ4PCOABHwMQBA8OERIQAg4PBAAGAgABEvACBALwAgcG8AILDwYCHgMIASAFDwYABw8O",
        "CAwPByABBwLQCg8KMAcPCbAMDwTwAAkPCCANDwMwDg9QCg8F8AMMDwcgDg8N/AAL8AAIDwtACA8IkAwPA/ABAw8OAVAPDkAKDwZACw8E8AQFHwlQ",
        "BR8J8AcCHwEABB8JkA0PB/ADAw0IUAgPDAAJDwwQAfAHAx8BBw8MYAMODwQwCQ8M8AMHAaARMAIIA/ACAx8AAh8CIAgPCzAODwEQCg8M8AEKDwgQ",
        "DQ8GAAUfIAgPCjAEHwHwCAIH4ALgBg8LDA8GCA8OBgADHgMABw8HAAENDwQBCA4PCtADHwEgBw8JsAwPBPAAAw8OIAkPBzANDwFACg8F8AMFDw0g",
        "DA8E8BECHwEwCA8IkAwPA/ACDA8FUA8OQAcPCEALDwTwBQgfAzABDg8L8AkMDwYDDg8JoA0PB/ADBx8HQAEODwQeAgABDAsB8AYMDwYODwNwBg8O",
        "AhAEHwPwAxHwAhHwAwwPBAsPCDABHgIgDg8BAAIeAvABBA8NAAkPCxAEDw4gAw8OMAIf8AALDB0LAxABDQ8LAaABDA8I0AIvCQACCR8NDg8FEAcP",
        "CBADDw4NHwsF4A0PBiAHDwmwDA8E8AEMDwUQBQ8KMAwPAkAKDwXwBA4PAxAJDwbwEgwPBjAIDwiQDA8D8AIIDwlQDw5ABQ8KQAsPBPAGDQ8MMAcf",
        "AvAJBw8MDg8JsA0PB/AEBh8FQAcPDg8JEAMNDw0C8AUJLweQCg8MEAUNCPAEC/8EDPADBw8MDw0BQANADg8BEAED8AMODwcPDgEQAw8NMA4PASAC",
        "Dw7gAk8NIAcfDAGQCC8B0A0PCzACCR8JIAcPCCAKHwkC8AEHDwsgB/8ABPABBg8HEAIPDTAMDwIKDw4dDg8OHQ4PCeAJDwkQBw8I0BHwAgcPCjAI",
        "3wPwAgMPDAADCyofKgsCAw8MQAsPBPAGBR8EEAEODwfwCgQvCcANDwfwBQgPDgIwAi8CIAEMDw4C8AQGHwygAQ4PCPAIC/8EC/ADBC8EsA4PAfAH",
        "Ci8EIAMPDTAMDwIgAQ8O4AEDAQACHwEgAw4PC0ACCxABDg8JDwXQCQ8FUAUODwcQCA0IEAgPDQPwAwIKASAHDw27Dg8E8AEBBjAODzALDwMKrwng",
        "Aw0CEAb/AQXwAgIKATAIDw2aDg8D8AMJAQADnwIBjwTwBwwPChAGDw3wCwEfCNANDwfwBgsPCkANDw1QCw8NAfADAx8CsAQfA/AHCg8I8AAHDwvw",
        "AwEfCDARYA4PAUAR8AAGHwcwAw8NMAsPBCABDw7wBA4PATADDg8HIAENDwgABQ8KAg8I0AcPBxARIAMNDwVABw8LARABAgHwBQcPCbAMDwTwBwwP",
        "AiALDwMRIAoPBRAh8AABIAQcyw4PBfAJCA8IkAwPA/AGAw8KUAsPAgAfTQ4PBPAHBB8BAA0PB/AMDQ8E0A0PB/AGAh8DMAsPC1ABDQ8M8AQfUAYJ",
        "BwUDAgEACQ8N8AcKDwjwAAcPC/AEDg8BMAofXh9OHwnwAAQPDUADDw0wCw8EIAEPDvAEDg8BQAQfAwABDA8NAQAJDwYADwvQBQ8JEAr/BQXwBQcP",
        "CbAMDwTwBwoPAyALDwNACw8F8BkKDwXwCQgPCJAMDwPwBgMPClALDwIADg8CMAsPBNAGCXANDwYDDw4B8AgCIAsPBtANDwfwBxkDMAoPCWADDQPg",
        "AQcgDQ8CQAtvDh8H8AYKDwjwAAcPC+ABBgMQDQ8CMA7/AQnAARACDw5AAw8NMAoPBCABDw7wBA4PAVAIDwsBDA8NARAMDwQADA2wAQADDwsQCAo5",
        "Cw8MOQsPDTkKCwTwBQf/AAXwBwkPBCALDwRACw8MAfAIAgHQCg8F8AUDDw0ACA8NnA4PAwAfAvACAw8KUAsPAgANDwMwCw8EwAYfBWAJDwoHDwkg",
        "BAfwAgELDSAJDwfQDQ8H8A4JDwrwCQoPBBAMDwNACB8MCgsNDj8C8AUKDwjwAAcPC+AGDwcQCw8DMAEMDwhADg8BQAECoAQMCSAfATADDw0wCg8F",
        "IAEPDvAEDg8BYA0PDQ8MASAODwEACgSQBA0GAAIPDHAFDwgwBA8J8AcCMAcM2wwF8AcIDwYgCw8EUAcPDQLwAgEwDf8BBfACAQUAAw8NAAnfBAAf",
        "AfACAw8NWg4PAgAMDwQwCw8E0AwPDWAFDw0LDwUQBB8F8AIODwIQCA8J0A0PB/AOBwsI8AkFDwgQCg8EUAUPDgEgAQIKDwvwBQoPCPAABw8L4AMP",
        "CxAKDwRABA8NQA4PAfACBQ8NIA0PAzADDw0wCg8FIAEPDtAEBwUCEA4PAWAHHwwBIAEPDtAFDwgAAQ8NcAUPCDAEDwnwBgYNAfAWBwswBw8+HwRg",
        "Bg8NAfAAAg0DICy7LAXwAQINDwMCDw0AEbABEB/gAw0CAAOfAgAMDwQwCw8E0AIfBlABHw4PAiALDw4C8AELDwYQBw8NAsANDwfwAwHwFw8MEAoP",
        "BWAIDwpAAg4PBvAECg8I8AAHDwvwAB4QCg8FUA0PAzAODwHwAw4PAhAMDwQwAw8NMAoPBSABDw7QCD8NHwUBQAQOHwEwAw8M0AIPCxAfIAQLKgsP",
        "DDoLDw1K8AAGHwgBAwHwAgECAcAJHwYgBm8FcAgPDOADDg8K8BYEDg8OBAIPDfACH9ADDg8KAAMPClALDwIACw8EMAsPBOAJDw1gDB8NMAENDwvw",
        "AQcPCRAGHw0DsA0PB/ADDB/+BuAMDwEACQ8LAWANDwRABw8OAfADCg8I8AAHDwvwAAsPAgAJDwZQBw8IMA4PAfADCw8GEAsPBTADDw0wCw8FIAEP",
        "DtAFCQoMDk8NCQEABh8ODwMwBA8L4A0OEA4PARAF/wIN4AgfDAID/wYFoAIMHwgwBg8IMBEAAw9dHwnABQ4PDAEABgJADA0FEAYNC0ABBsABCB8M",
        "AgADH/wCH8AEDg8MAQADDwpQCw8CAAsPBTALDwTgAh8FUAofCUAEHwbwAAMPCxAFLw4DoA0PB/ADDP8HDuAJDwIACB8MAVAGDw1QDg8K8AML/wQL",
        "8AAIDwQACA8OAhABEAIPDTAODwHwAwcPCRAKDwswAw8NMAsPBSABDw7wAwEODwkLDg8DCh8GCA8GMAUPCuAKDwEADg8KEBEgBQ8IMAQPCSARwAIM",
        "HwoBAAMODWwNDw58DQ4FkAcfDgVABg8IQAQIA48EoAEJHwsBAAYPDQIwDQ8EEAYPC0AIDwigAg0fCSAE/wYBoAgfCwEQAw8KUAsPAgAKDw49HwTw",
        "AAsPC1AIHwdQCQ8OAeABDw0QBA8MCQ8OA5ANDwfwAwIB8AQFDw3gBw8EAAgPDA8MAVANDwZABwwD8AML/wQM8AAHDwUACB8MAQALLh8+HwLwAwUP",
        "CxAJHwsgAw8NMAkLBSABDw7wBA4PARADAQkNAwAFDwkwBg8J4AkPAwANHwcgARAFDwgwBA8JIAHAAg4PDgbABA8K8AUJDwwCUAUPCTADHwQCAVAB",
        "sAYfByABCw8MASAMDwMQBQ8KMAMfBLALDgRAARANDwMwCA8HIAcPCBABoAUfCDADnwIACn8E8AAFHwFABx8FUAEODwjwAA4PEAQPDQAKDw4CgA0P",
        "B/AZBQ8N4AYPBQAHDwcIDwtQBg8N8AsRYAsPB4AB8AAFDwYACA8MDwkAC68D8AMCDw0QCS8LEAMPDZABDw7wBA4PAUABEAMPCzAGDwngCA8EAA0P",
        "DA8FAAL/AAvQCAsC0AQPCvAFAQZwBQ8JQAsPDPAGCQNQCw8JIAwPAxAFDwogAQ0PCMARgA0PAzAIDwcgBw8I4AgFQAMaGR8ZGgIACg8GMAsPBPAB",
        "Dg8GQAUfBGAIHwLgDQ8BAAQPDRAMDwwBcA0PB/AZBQ8N4AYPBgAHDwgACg8HQAEODwXwEwsPB/AKBQ8HAAgPBwsPBBEQAw8NIAECAfADAQ8OEAgP",
        "CQwPCQADDw2QAQ8O8AQODwFwAQ8NMAYPCOAHDwUADQ8DHhIPDrgJDwrwBwgMWwwPDlsMDQTwBgUPCUACHwTwDQENDwQQDA8DEAUPChABDA8L8AkN",
        "DwMwCA8HIAcPCPALDw5QCg8GMAsPBPABCw8KQAUfA2ABDg8J4A0PAgAEDw0QAx8EcA0PB/AEEfADBQ8N4AUPBgAHDwgAAg8HETAJDwuAEfAICw8H",
        "8AoEDwcACA8HAg8NQA0PAvAJHxAIDwgBDQ8GA98O8AQODwGADw4wBg8H4AYPBgANDwIFDwoBDw2wAw8K8AcJ/wIF8AMDDx4PDj0ODQgPCnAR8AQE",
        "DwwQDA8DEAUPChAMDwwB8AQCMA0PCzoMDwcgBw8I8AsPDlAKDwYwCw8E8AEHDwtABB8DcAkPDeAGBBADDw0gBgSADQ8H8AQH/wYN4AIFAQAGDwgQ",
        "AwAMLx4vbi8K8AgLDwegEcAEDwgABw8IAAsNATAJDwbwCQ4NAQAIDwkABA8OBQ08Hw1cDdABAgEgDg8BMAIBIA0PMAcPB+AGDAQADQ8CAA0OAg8N",
        "sAMPCvADAgkQEVAEDwpgEfACAQOfDQGvB/AABQQgCgUQDA8DEAUPChAECgHwBAMOBiANfwggBw8I8AQIISAPDiABAgAKDwYwCw8E8AESUAQfAnAD",
        "BvAEAw8N0A0PB/AEB/8GDfADBg8IMAz/AgrwCAsfji8HwAEDEAcPCAAEEgEgBg8JkBHwAQgPCRAIBFAIDwjwBQSfDgMKvwjwAwwPAgAEAgH/AArw",
        "AgINDwiABA8K8AkBGwECARACDwggAgAJH14fB+AEDw4SATAMDwMQBQ8KUAEC8AACDg8NIA0PA0ARIAcPCPADBw8LCp8LAAoPBjALDwTwCQQfAvAO",
        "Aw8OMAIBcA0PBxABAgMC0AHwBAUPDfADBg8JMAIBYAwPCFABAvAIC98H8AEHDwgQAv8DCvABCA8JkAEODwLwBAQODSwfDQwNDgMKDw4dHw4tDg8J",
        "8AMNDwIgAQ8OuAoPCvABAg0PDgMEDWwNDw58DQjQAQsfAzAIDw1AAw8OYBHQBA4PCwAN/wXgAg0PDgMgDQ8DkAcPCPACBh8KCQwrHysMCgAKDwYw",
        "Cw8E8AkEHwLwDgMPDjAL/wEJ8BMFDw3wAwYPCbAGDw4B8BALDweQAQIB8AEHDwgQAg8dLA4PDWwdDgrwAQgPCaAJDwjwCg4PAYAMDwLwCQ0PAiAB",
        "Dw2wAw8K8AAFDg8NAgAE/wQJwAMNDw4EMAEODwVQDQ8E8AUFHwoQHGsNDw17DA3QBA4PDgQwDQ8DkAcPCPABBx8KUA8OUAoPBjALDwTwCQQfAvAO",
        "BA8OMAv/AQnAAgHwBAUPDfADBg8JoAEODwbwEQwPB/AOBw8IgAoPBvAMCA8JEAEObQ4fXR4E8AEODwGADA8C8AkNDwIgAQ8OugsPCuAIHwsBEAEC",
        "AVAFDwpwEbAGHwwCQAkPDGAIDwnwBAkfCaABDg8E8AcFHw0DQA3fCeABCh8KYA8OUAp/BPAJBB8D8A4EDw4wAgHQARLACv8HDvADBw8JoAoPDPAS",
        "DQ8I8A4IDwiABw8K8AwJDwoQAf8DBPABHwGADA8D8AkODwMgAv8AC+AEDwjABQ8L8AYCDAdQAx8EYAUPDfAECQ4GsAoPCvAIAw4KAVANzA0J4AEL",
        "DgZgAR9QCw9eDwXwCQUfBPAOBh8B8BMK/wcO8AMIDwqgCA4C8BIODwnwDgkPCYAEDw7wDAoPCyACAeABAgHwAR8BgA0PA/AJHwQwAtABAvAAAtAG",
        "DgvwEAcIcAMOCwHwBAKwBA8OAvAJAvAYAQJwARoBQAHwEgETAfA1EfAGAfADAgQDsAHwExoH8A4IDAiAAgwLAvA1ARsCgBsE8AkUAfB3AgTw//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8C0DDR4fDQfwDiHwDgFQAwcB8A8CUAUB",
        "8CYR8AMEcAUODaABHgPwOiHwBgFAAiADAuABAvAEBAYF8BACQAdgBAagBQTwAgPwPQEK8AAHDA0eDQfwEAdvB/AKBA4/DgfwCwYNATABDQ8OB/AN",
        "Aw4GMAYPDQKgBAwOHw4KA7AFDPABBQ4/DgjgBg8GYAUPDqABHwPwBgENDi8MBPAKAQsCcAIIDA0Obw4NDAoF0AEMAyAGDgMQDA8IAaABCA4MsAIE",
        "UAoPC6ALLw4MBMAHDgEQAQwPBFAMDw4HAWACHgKgAQsCEAQOCwFgAhMwBQwNDg0LBMAIB4ACDQ4fDgsD8AUBDg8G4A1fBvAPFQMCAQMMDw3wCgdv",
        "AfAJBB8KMAQNLw0E8AsMDw4BIAgfDQGQDl8OoAQfB/AACG8E0AwPDgFQBP8AAuAEUARfDKADCgGwDA8JYAEO/wAJwAwPCyAMDwsAAw4fDgeABw4v",
        "BpADDg1QCA8KoA5PDbADHwggDA8LUAwvDggBQAwfBJABDQ8KEAsfDQFQCA8MIAFvBKAIDw4BcAZfDPAGCQ8N4AYDAQABCg8M8BUDHwLwCRQCAQAE",
        "HwLwCgsfBUAFDC8JAfAJAx8IMAQfC4ABHwcRBA4PBKAMDw4B4AQDAgEAAQ4PB9ACDg8JUAT/AALQCA8LAzACBAIBAAQPDoADCx8KsAgfA1AEHwgD",
        "EUARAwULHwKwBR8DEAQfBBAGDR8MAkADDS8JA6AGHwZACA8KoAMCAQAFH8AJDw4BEAQfA0AGDwsKHw4IIAgfBrAIHwMQBx8LUAcPCyACHwIAAQkP",
        "CaADDg8IcBMBEAQf8AYBHwXwAwIfAfAVDg8F8AEBCKABHwOgCALAAQ0PDWAFDR8MAvAJBw8OATAFHwdwAR8CIAoPB6ACDg8I8AULDwfgBR8DQAQP",
        "DqABHwLAAQovCgFgAR9wBy8OCMAMDwtQBQ8N0A0PB8ALDwsgCg8KMAgfDgQgBy8JAtAJDw4BMAgPCuACH8ABDg8HIAsPCUAGDwoAAggODwEAAh8I",
        "0AwPDCAFHwhABg8LIAIPDiADDwywBx8BsAIf8AcJDwwwAhHADg8DABHAEfADCw8IIBGgAgwPCpABHwOAAgwPDAHAAx8HYAEJHw4E8AkNDwlACg8O",
        "AWABHwIgBw8JsAcPDgLwBAsPB/AACw8MQAQPDqABHwLgAgkfDQNQAR9QAgwfDQcB0AQfA0AFDwzQCA8KwAQfAxAEDw4BMAMMHwYACh8NA/AAAQ4P",
        "CDAIDwrgAh/QBw8NIAUPDkAGDwogAQgBAAoPDQHQAx8EIAgfAjAGDwsgAg8OIAEPDcAMDwiwAh/wBwIfAyAI/wQJwAT/CwegAgwfCwFwAR8DcAUO",
        "Hw4E0AgPDgFwBA4PDgTwCAYfAjABDg8HYAEfAiAGDwrADQ8JQCGwCw8H8AACHwUwBA8OoAEfAvABAwwfBkABH0ADDg8OB/ACCw8KQAUPDNAFDw3Q",
        "DA8JIA0PBUABCh8NHwkB8AIGDw4BIAcPCuACH9ABDg8EEAEfBDAGDwpQAh8E8AAJDwwwDA8JMAYPCyACDw4wDw7ABQ8OAaACH/AICw8IIAQfzA4P",
        "DgwNCNAOH/4CHy4PB7ABCh8LcAEfA2AHLwkB4AEODwmAAw4PDgPwCA0PCEAIDw1gAR8CIAUPC8AGHwEwCw8IsAsPB/ABCg8MMAQPDqABHwLwAwof",
        "BjABHzAFHwwC8AMDHwIwBQ8M0AQf0AUPDgEQCQ8KYAcfDgTwBQ0PByAHDwrgAh/gCQ8LIAsPBzAGDwpQCQ8L8AECHwQgBQ8OMAYPCyACDw4wCgPQ",
        "DA8GoAIf8AgFDw0wDg8DYAcwBw8K8AEKDwnwAQMf8AMIHwhgAR8DUAcfDgXwAgYfAoACDQ8OAvAHBg8OQAIfA1ABHwIgBQ4I0A0PBzAKDwiwCw8H",
        "8AECHwQgBA8OoAEfAvAECB8GIAEfIAQfCvAGDA8IMAUPDNACDAXgDQ8FEAUPDWAJLwTwBQYPDiAHDwogAWAREAIf4AMfARAIDwswBg8KUA4PBPAC",
        "Cg8KIAEODwQgBg8LIAIPDvAEBg8MEAFwAh/wCQ4PBCALDwZQBw8LIAUPDPABBg8NkAIIQAEfAvADCh8FUAEfA0AGHw0D8AQNDwmQAg4PDPAIDg8F",
        "QA0PB1ABHwIgEeAHDw0wCg8IsAsPB/ACCg8KIAQPDqABHwLwBQYfAxABHxACDg8M8AcFDw4wBQ8MYAUNDh8MBfACBw8LEAIfAUAFDw4JDw4C8AUN",
        "DwYQBw8KEAKPCBACH/AADA8GEAUPDjAGDwpABQ8M8AMDHwIgCg8HIAYPCyACDw7wBAEfAgEvbh+ODwXQCQ8JIAgPCUAEHwYgAw8N8AECHwJwAQ0P",
        "CUAODwTwBAsPDgJAAR8DMAUfDALwBQUfAZAEHwnwBwgPC0AIDwtQAR8C8AQBDg8FIAofXg8MMAsPB/ACBB8CEAQPDqABHwLwBgkPDBABHxAMLwsB",
        "8AYNDwUgBQ8MYAhfAvABAh8BEA4PAzACDg8EAAoPDPAFBw8MEAcPChACH0wODwcQAh/wAAcPCxACHwEgBg8KQAoPB/AEDA8HIAcPCiAGDwsgAg8O",
        "8AUKDwcB/wYF0AQPDiAFDwswBB8IMAIPDvACDQ8GcAsfBEAMDwbwBAENDwxAAR8DIAIODwwB8AcNDwWgBh8F8AYCDwtABA8OUAEfAvAFCQ8JIAqP",
        "CzALDwfwAw0KARAEDw6gAR8C8AcNDwgAAQ8OAAgPCgMNDw4E8AUHDwsgBQ8MYAMCAQABDA8H8AIMDwUQCw8GMAwPBxABDQ8H8AQBHwMABw8KEAEP",
        "DkAIDwcQAh/wAAIPDCAODwMgBg8KQA4PAvAEBw8LIAYPCyAGDwsgAg8O8AUGDwgAAnACH4ACAeAODQEQAw8NIAEODwlAAR/wAgoPCVABCx8FUAoP",
        "CPAFBB8FMAEfAxABDA8NAfAIBgewAx8NAfAGBlACHwFAAR8C8AUDCTAKDwhABw8LMAsPB/ADAzAEDw6gAR8C0AQObQ4fAwEPDgIPDAEQCR8H8AQB",
        "CwIgBQ8McAEgBg8L8AIHCgEQCQ8IIAYPDDAEDw4B8AQKBxAHDwoQAQ8OQAgPBxACH/ABCAEgDQ8FIAYPCjADDwzwBQEJASAFDwwgBg8LIAIPDvAF",
        "AQegAh8H8AkGATAfASADBmAfAQAR0AcPDEABCx8FYAgPCvAGCQ8NMAEfAxAJDw4C8BYFDi8I8A4ODwNAAR8C8AsKDwhABw8LMAsPB/AIBP8AAtAE",
        "nwoAAQ8NCg4CMAYfCPAJBa8gAw8N8AIBMAgPCSANDwNACw8J8AgHDwoQAQ8OQAgPBxACH/AGCw8HIAYPCjAHDwwD8AoDDw0gBg8LIAIPDvASAgkO",
        "Dw0F8AkEDx4fzh8OHwnQAx8wAg0PDgRwBg8L8AYBDg8GIAEfAwADHwXwFggfDggfAvANDQ8FQAEfAvALCg8IQAcPCzALDwfwCAX/AAPQEXABEAEv",
        "B1AGHwbwCAUfbQ8OIAEf8AcGDwsQBQ8KUAMfAvAHBw8KEAEPDkAIDwcQAh/wBgkPCCAGDwowCy8IAfAIAw8OIAcPCyADDw7wFAEIHwoB8AcE/wcJ",
        "4B8DIAEKDQKABQ8M8AcHDw0gAR8CAAsPCfAOA1ACCx8MAgAMDwrwDQsPBkABHwLwCwoPCEAHDwswCw8H8AgR0AHwDAEfDgFgCQfwCQUPDFACDw4w",
        "HwLwBgUPDBALDwNgCw8I8AcHDwoQAQ8OQAgPBxACH/AGCA8JIAYPCjAODwcODw0E8AcEDw4gCA8MIAMf8BYDDQ8NA/AGAQIQCQ8HUAQDMAwPBAAR",
        "kBEgDQ8G8AADDw4wAfACAQ4PBBABHwIFHwXwDQcPBTAGDh8JIAQfAvAEAmAKDwdAAR8C8AUBBDAKDwhABw8LMAsPB/ACAgcgAgHwEwFwAR8HYBHw",
        "BQMwBQ8MUAIPDjANDwPwBgQPDQADDwxwBA8OAfAGBw8KEAEPDkAIDwcQAh/wAQEEIAcPCiAGDwogAg8MAAILHwjwAAEDMAMaIAITIAMaAQAB8BQB",
        "CQ8OBPADA0AHDwhAAg4PBCAMDwTACh8eL/4BHx4fC/ADCQ8JEAEfAQwvB/AJChINHwQAAQwfDgVADA8J8AMEDgZQCQ8IQAEfAvAEAQsOAiAKDwhA",
        "Bw8LMAsPB/ABBA4PBAACDQ4G8BIM/wUC8AMKDgEgBQ8MUAIPDjAMDwTwAQUKIAP/AQbwAgkGEAcPChACH0wODwcQAh/wAAINDgIQBg8LIAYPCiAE",
        "DwkgCA8OAdABDA4B8AQLDALwAAoIMA7NLwXwAQgPBDAGDwowAQwPDAEgCw8FwAr/DgvwAwMPDgEAAR8FDwsJHwnwBgELDwwAAg0PDgIACQ8KAVAF",
        "Dw4B8AEGHw5QCQ8IQAEfAvADAQwfBiAKDwhABw8LMAsPB/AABh8NAgADDB8JgAMKDS4NDAXgCw8M+wEfAfABAQsfBSAFDwxQAg8OMAsPBvAABx8G",
        "EAMfXR9NDgwB8AEJDw4CAAcPChACjwgQAh/gAw0PDgMQBQ8LIAYPCiAHDwcwBgPQAgwfBBAHDAoJCAcGBQQCAVAHHwTQAQofAiAO7w0C8AAIHwgw",
        "BA8LIAEMDw0BMAsPBcACASAGDw2QAVAfAhABAvAEDQ8FAAEfCg8EAAcfCfAEAw0fCBACDg8MAQAEgA4PB+ABCh8NA1AJDwlAAR8C8AICDR8GMAoP",
        "CEAHDwswCw8H0AEKHwsBMAcfCHANbwjgCw8F8AEfAfAAAwwfBRAHAAUPDFACDw4wCg8H0AEJHwoBEAIfUAwPBPAHCh8JEAcPCiABcAEQAh/QBg4P",
        "DQIgBQ8MIAYPCiAJDwXwAwQODw4EIAqvDgwLCQgfBtACDB8FMAIRkAQBAAHgAQofCEADDw0gCQ8NAkAKDwbwAgQfgAENBEAODwPgAQRiCg8KAAEP",
        "HgsgBh8K8AIHHw4FMAMfCaAIDw3QBQ4fCgFgCA8JQAEfAvABBg4PDgRACg8IQAcPCzALDwfAAw4fB2AGHwNgHwUQAQMEA+ALDwXwAR8B4AcfDQMQ",
        "Cw8KBp8OMAoPB8AFDR8HMAIfUAwPBEACAdACDB8IIAcPCuACH7ABCx8LATAEDwwgBg8KIAsPBPABAQgfDQIwAwgfBwYHCAkKDA1fCNAEDg8OBFAH",
        "DgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8G8AICHwJwCw8OATANDwTgBK8RLwUwBh8J8AANHwsCUAYfBJACHwOwAQ4PDgWACA8KQAEfAvAA",
        "Bx8LAlAKD24PCzALDwfQHAOACQ8KYB8D8AULDwXwAR8B0AIODwoBIAYfDB5tDg8wCQ8IsAEODwwDQAIfUAwPBDAIDwnABQ4PDgUwBw8K4AIfwAwO",
        "BlAEDwwgBh8ODAkNDwPwAQUfCAFgBw8NAmABBh8J0AMfCwJgDA8FIAQPDRABDg8D4AkPDAMgCA8OAwL/AAfwAgEfBGAKHwVADA8F4ASfCAABHw1Q",
        "Bx8J4AYOBoAKDw2gDA8IwAQIAZAJnwLwAQsHcAuPDDALDwfQAaACHwFQHwPwBQv/BQHgBgVQCQ8OAtAIDwnABAZgAh9QDA8EMAIODwOwBQ8MAkAH",
        "DwoAAgGQAgACH8ASYAQPDCAGDl8OCgYC4AcDkAgPDQFQAw4PCPAAF3AEDw4wCA8JIAcPDPAABkACDQ8NAw3MHQjwAw4PBVAKHwZQCw8G4BFwARAB",
        "HwlgCR8H4AGQAg4PB5AIDw3wBQMLChAKD34PAxAFCwnwBgGAATALDwfwCw0PBVAfA/AFCw8N+wAMHwHwCAwPCtAIDwnwBgIfUAwPBEAHDwzABGAH",
        "DwoAC78SH/AGBA8MUAIEBwkNPwwGAfAJCg8LQAQfB/ALCw8HMAwPBTANDwXwBgIODwnwFAwPBzABCh8GYAsPBvAMAR8FcAwPDQHwCgcPDgKBBB8D",
        "8AQDDw7wAAcPC/AVCw8H8AQBCwIwCg8HUB8D8AULDwXwAR8B8AgDHwTACA8K8AMCAQACH1AMDwRQDQ8F8AQHDwoACw6dDhIf8AMBEAQPDKACBgwf",
        "C/ADA1ABDQ8IMAEIBvALBQ8OASADDw4BMAYPDPAHAx8E8BMKDwgwDB8FcAoPB/AMAR8CcAMMAfAFBwZADd8I8AIIBwMPDvAABw8K8AECDQLwAQsP",
        "B/ADAQsPDDAIDwhQHwPwBQsPBfABHwHwBAEGIAkPC8AHDwrwAgINCwACH14vXh8N8AICAAcPCuACH/ACBgwBAAQPDNADCgHwAggOAlAEHwPwDgcB",
        "AAMKBjAJDwlAAQ4PBPADCQcQBw8NAfAAAfABCQ8KMAMNBIAKDwjwDAEfAvAPCQ8OAjAGzw0C8AEJHwUPDvAABw8K8AACDQ8L8AELDwfwAgELHwUw",
        "Bw8JUB8D8AULDwXwAR8B8AQLDwYQAQ7/AAvwAQINDw0BA/8DCfABCQ0BBw8K4AIf8AEGHwYABR8LCQgGBAHwDAcfBgoePR8OjR4K8AEIDwtwAQUC",
        "UAoPC/ACCB8DEA0P7h8O8AEIDwvwAAkPCfAMAR8C8A0CDB8IQAEODweAEfAAAQofCAIPDvAABw8K4AINDw4TAuELDwgBAgHQAg0fBUAHDwlQHwPw",
        "BQz/BQHwAwsfBSAI/wAM8AAEDg8NAQARYAwPBGAC8AEIHwUIDwrgAh8B4AYfCRAFfw4LCAQB8AYHHwgACv8ECvAACB8HAAsODQwLCggHBQQCQAQK",
        "A/ABCB8HIAX/Ag7wAQf/BArwDAIfAvAMBg4PDgRgCA8N8AoEDR8GAAMf/gEPCtAFDg8NAgAN/wUDwAUODw4EUAefA/AFDA1cDR+MDQ4C8AEBDA8O",
        "BTABHwPAAeAHHwwBoAwPBPAICR8IAAgPCuACHwHAAQkfCSABEgMFBwkMDk8LBgHwAggfCBARYAUPDgFgEdABCh8HAAK/DAoHBAHwAQEKHwdADQ8H",
        "0AEC8AEHD/4DC/AMAx8D8AoBDB8LAnACHwTwCAQfDQQQA/8ECsAJHwwBEA3/BQPADA8NAmAHnwPwDQEfA/ALBQ4PDgNQCQ8K8AwEHwoBsAwPBPAG",
        "AgwfBxAI/wQBwAsfBsACBgkNPwsF4AofB6ABDQ8H8AcDDR8GEAESAxQFBwgKDA1fDQkE0AsfBlAHDw3wQwQfBfALCg4FoA0PCvAJCwoBMAHwAwHA",
        "CA8IMAIB8AIBAgHAAggBcAGAAfAPCg8K8AsHDwsBYAUfAfAMGNANDwXwBQEODw4EIAke7R4PAsADDQPwAgIHDR8K4AYPBrAIDw3wCAMODQPgAQMF",
        "CQwfDgLQAw4EYAIfBPBCAhcC8AwBsAkMCvAzA/BOBQwJAfALBIABDAkC8BwODwbwBgQJAfAvBQjwAQLAAQkE8AkDAfAFAQYE8AodBvD/8P/wGwHw",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8DcR8EIh8JUR8BcR8BQB8AsBArABGgFgBgoF",
        "EAkKA3AaAvAEAyALCgXABQoB8AQBCy0MBZAB8AABBuAhAgHwEAYeAfANAh8DQAYEwBTwAAUfAQAGIAYB0ATwAQsPCRABCAHgAgXwCQcODPAOHgXw",
        "FwoNCQABDAXwEwUfoAcPDvAJDg8FAAHwBBGQAx/+CR8OwB8BYAoPBxAMDwRwHwLwAwQPBwAGLw4IAmACCA4fCNAMCQMgBF8BYAEJDgHQAQsPBcAH",
        "Tw4I8A4FDw7wDgEfAQMMAQADHwoBgAEJDwwB4AQfAAkPBQAHDw4IAZABCg8E8AAKDwgQCQ8OB8AGDg8CoAMJApAGDwywBQTwAA4PBNALDi8LAvAC",
        "Cg8JAAwfCIAGDA4fDgwIAfAABA8OMBFABQ8N8AkNDwQD/wYJkAP/DQ7AvwYQDL8BsAIYMAkfBwADBwwfDggBIAEJPwsGwAUvDAYAAwQCEQ4PAkAB",
        "CA4fBtAEHw4BsAtvA/AAAwgBkAQPDaACCQfwAR8BDg8JAAQNHw0EYAIMHw4E4AMPDgALDw4BCQ4fDQVwBA4fDPAACQ8HAAEIDh8NA4ABCy8HoAwf",
        "CQJwBQ8LgAEGDQ8N8AANDwQQAgWAAV8J8AIJDwgAAwwfCmABfwrwAAQPDSADHwIwBQ8MEAENDg8OCfABDA8EA/8GCZABAgGwH7ABAsAOD3wODwYQ",
        "Cw8NfB8BsAMPDkAHHwUgAwofDQQBBw4fCwUB4AIHCy8NBwEgDQ8DIAEIDh8MBPAABh8KsAQDAgEAAg4PBeABDQ8OBwFwBA8NgAIKLwPwAB8ABR8D",
        "EAcOHwZABA4fCgLwAAMPDgACDg8IAAEHDh8KAUAILwgB8AAJDwcgAQgOHwdgAw0fCwOgAgk/B2AFDwtwBw4vDgTgDQ8DAAEMDgNwAQQCAQAIDwvw",
        "AgkPByAIHwhQAg8OAiAFHwHgAw8NIAIfQAQPDBAETwTwAAwPAwECAQAIDwmgCw8GABHwCR/wCw4PAWAKDwYQCw8EcB8BsAIPDjAHCAkPDgIwAwwf",
        "Dh8KA/AFAQULHw4GEA0PAwACCA4fCwTwAwofAvABDA8G4AMLLw4FYAQPDWABCT8MBPAAHxALDwsgAgwfByAEDg8OBfACAw8OEAcPDgEQAQkfDQIg",
        "CR8MA/ACCQ8HQAIMHwpABA4PDgbgAQcOHwwDQAUPC1ADDB8OCgTwAQwPAwABDA8NAbAFDwvwAgkPBzAHHwVAAg8NQAwPBOADDw0gAR9ABA8MEAED",
        "AQALDwbwAAwPAzAIDwmgCw8G8Awf8AsODwFgCg8GEAsPBHAfAbABDw4wDQ8DCA8MUAsvBPACAmADCR8JAA0PAwUvCQPwBQEODwnwAQwPBvABAgkO",
        "HwsCQAQPDVAFDR8OCALwAh8QAx8DMAsfBwADDg8NAvADAw8OIA0PCDAGHw4DAAofCfAECQ8HYAgfCyAEHw0C8AIBCC8GMAUPCzABCS8IAfADDA8D",
        "EAIODwmwBQ8L8AIJDwdACQ8OATACDw1ACg8G4AMPDSABH0AEDwxQCg8G8AAMDwMwCA8JoAsPBvAMH5AB8AAODwFgCg8GEAsPBHAfAbABfwIADA8H",
        "MAoPDgwPDAHwAQwOBwFQAwoEAA0PAwEMBwFQBQsK4AgfAfAADA8G8AMBCR8OBTAEDw0wAQofDgcB8AQfIAsPCEALHwYNDw0C8AQDDw4gBg8OQAQO",
        "Dw4MHwbwBQkPB3AFHwoAAw4PDAHwBQILHwggBQ8LIAIMHwkC8AUMDwMgBB8EIAJgBQ8L8AIJDwdQDA8IMAIPDUAIDwjgAw8NIAEfQAQPDFAKDwbw",
        "AAwPAzAIDw2rDg8G4AIQBw9+H44fAeAODwFgCg8GEAsPBHAfAbABHz0fAgADDw4BAAELDwwCAAkPDQHgBS8OBzAEDAEQDQ8DEAsHMAUNLwTQAR8G",
        "8AAMDwbwBQMMHwggBA8NIAINHwkB8AYfIAUPDlALLw4C8AUDDw4gAQ4PBUACDS8F8AYJDweABB8JDg8MAfAIBx8KEAUPCxADDg8NBPAHDA8DMAkP",
        "DCAMA1AFDwvwAgkPB1AFDw4wAg8NQAcOB+ADDw0gAR9ABA8MUAoPBvAADA8DMAjvBtAFDwcAB/8GAeAOD3sODwYQCw8Mex8BsAEPDjANDwIQBw8J",
        "AAsPCjAJDwvwAAEHDR8MAgADDg8GEA0PAwACDQ8IAAEKHw4JA/AACw8K8AAMDwbwBwgfChAEDw0QAw4PDQPwCB8gAQ4PBFAMHwTwBgMPDjAJDwlQ",
        "Bx8M8AIHASAJDweQBS8NAfAKAw4PCgAFDwsABA4PCwHwCAwPAzABDg8FAAMPC1AFDwvwAgkPB2ANDwUgAg8NQAMB8AADDw0gAR9ABA8MUAoPBvAA",
        "DA8DMAgPCaALDwbQCx8IEXAfgAEC8AAOrwYQC78BsAEPDjANDwIgDQ8LDwpQDA8I8AIFDB8IDg8HIA0PAxABDA8LDg8NBgHwAgcPDvAADA8G8AgE",
        "Dg8KAAQPDQADDg8KAfAECQIgHzAKDwlAAQ4fCfABAgogAw8OMAQPDkACPwfwAAYPCCAJDwegCh8E8AwCDg8IBQ8KAw4PCPAFBAggDA8DQAcPDAAJ",
        "DwdQBQ8LwAELIAkPBxADASAHDwogAg8NQAPABCADDw0gAR9ABA8MUAoPBrALIAwPAzAIDwmgCw8G4AcfB4Af8AsODwFgCg8GEAsPBHAfAbABDw4w",
        "DQ8CIAcfC2ACDg8E8AMHLwcwDg8DIAEOHwjwBQQfAuAMDwbwCQINDwgDDwwBDQ8I8AUEDwsgHzAGDwxACA8NHwPwAAwPBRADDw4wAR8DMAwPDAYf",
        "A+AHHwIQCQ8HkAIOHwnwDQMODwoPCw0PCPAFAQ4PAhAMDwNAAQ4PBA4PASADEAUPC8ALDwYQCQ8HEAsNAxACDw4gAg8NMAQOCKABDgcQAw8NIAEf",
        "QAQPDFAKDwagCQ8GEAwPAzAIDwmgCw8G8AAFHwVwH7AB0A4PAWAKDwYQCw8EcB8BsAEPDjANDwIgAQ6/C/AEAw0PCjAODwQgCA8NA/AHHwbhDA8G",
        "8AoCDQ8IDwwLDwnwBgQfBBAfMAMfMAIfBAkPDPAACQ8OAQADDw5ACw8GIAUPDgIACw8L8AAMDwkQCQ8HkAsPDB8D8AICAYAETwiQAQKgCg8KEAwP",
        "A1AIDw4PCSACDwoABQ8LwAcPDhAJDwcAAi8IEA4PARACDw0gBR8MoAYPDgEAAw8NIAEfQAQPDFAKDwagBw8NEAwPAzAIDw2qDg8G8AEGH34frg8I",
        "0A4PAWAKDwYQCw8EcB8BsAEPDjANDwIwCQ8NehsC0AIBQAINDwkgEgEQBw8MAkABAgHwAA3/AwbwABIBcAIOPwqAARKwCQ8LEB9AHwIgCA8KAAEO",
        "DwXwAA0PBwADDw5ABw8JIA0PBxACHwXgAh8CAAkPB4AEDw4CCw8K8AL/DgGQAg4PAgAMDwNQAy8CIAUPCgAFDwvQDA8GAAkPBxACCR8MAgsPBBAC",
        "Dw0QBx8KAbALDwgAAw8NIAH/AgawDA8FAAwPAzAI7wbwAgr/BwjQDg8BYAoPBhALDwRwHwGwAQ8OMA0PAjAEDwrwCAL/DgPwAAv/AwbwAAj/DAiw",
        "AQ0PAwAfQA0PBSAODwMQBw8M8AADDw4AAw8OQAQPDBAFDw4BIAgPDPAACQ8IAAkPB4AMDwcABB8C8AEfvh++HwGgBw8IAAwPA2AODwowCQ8GAAUP",
        "C9AEDwwACQ8HMAMMDw4MDwYQAg8NAQofCNACDw4BAw8NIAINXA0PDmwNBrAEDwsADA8DMAgPCaALDwbwAgEODwVAAR+gAQLQvwYQDL8BsAEPDjAN",
        "DwIwAQ8O8AgCDBtaDg8LWg0PDFobDALwAAkPC+AMDwbwAAgOvR+9DgjABg8JAA4PIAUACw8HEAUPDCABDg8E8AAKDwUCDw4QAgoAAR8QCw8GMAEO",
        "DwPgAR4ACQ8HEAwDMAQPDgEQDA8I8AEBsAUPC8ABsAEODQAMDwMABAMgAx8GMA0PAQAFDwvgDA8CCQ8HEAIgCC8IEAIPDg0PDgTwAAkPBgMPDRAC",
        "cAQPDPAGDA8BDA8DABIACA8JoAsPBvADCA8NQAEfAfAJAQ0cWywGEAscaxwNArABDw4wDQ8CDA0sH6wNDgTwBAoPBFAJDwXwCggPDOAMDwbwDQQP",
        "DvAMDQ4ADg8QBw8FCQ8IEAkPBzAIDwrwAAIPCwIPDhAKDwYADg8SDw4BQAgPCvAACA8FCQ8HAAcPDDAJDwcgBQ8O8A4FDwvwCwcPBAwPAwALDgMQ",
        "Ch8JIAMPCxAFDwvgBA8YDwcABw0CIAMNDwkQAi8KAfABAg8MAw8NEA0JYAQPDPAGBg8GCw8DAAsNAggPCaALDwbwAwIPDgIwAh8C8DMBDw4wDQ8C",
        "Df8DBLABAgFACg8EUAkPBUABAgHwAgYPDeAMDwbwAggDgAQPDvAMBg8FDg8AAh4CCA8JEA4PAjACHwHwAAoPAw8OAAQPDQEACw8FCA8JUAIfAuAC",
        "DwoIDwcCDg8DCgYQHgEwDg8D8AMBAnAFDwuAEfAAAQ8IDA8DBA8MEAQPDg8MIAgPBhAFDwvwAA0MCA8HAg4PAzAFDwoQAh8G8AQJDwQPDQAGDwsA",
        "ETAEDwxQAeABDwoLDwMEDw0ACA8Nqg4PBvAEBFABFAHwMwF/AhEgBw8HoBGwBP8KBPACBg8O4AwPBvABCh8LA2AEDw7wDAEOCQ0PAAsPBwAHDwoA",
        "Aw8NUAwPBfAABA8HDw4BDQ8DEAkPBg0PA2ALDwjwAAsOCA8HDA8HCA8OAQQPCUAKDwjwAwb/BgfwAQsNCw8EDQ8DEAwPBA4PARAeARAFDwvwAAcP",
        "CQ8HCg8HQAUPCxACDw3wBQMPBw8NAR4BAAnvAeAKDgoPBA0PAwAI7wbwAQQd/AId8AUJDfwADQjwAQEfPR8CQAYPCfAJAwwLSg0PC1oNDwxKCwwE",
        "8AIFH+AMDwbwAQMKLwdQBQ8OIAULHh8eDQwD4AoNDA8HDwsQBg8LAAYPClAHDwrwAQ0LDw4KDwcgCA8LDw1wBQ8O8AAFDwsPDg8LAAEODwkKDwRA",
        "Bg8M8AMEH2wNDw58Dg8G8AEFDwwPCw8HEAgPCgALDwQABA8JIAUPC/AAAg8MDwwPDCABAgAEDwsQAg8NAAED8AMNCw8NCg8FEAgPDZsMHwHgBQ8M",
        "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",
        "jwbQAg8OIAYPCSAcAhACDg0DIAoPBuABHwFQAQ8NUA0PAjABwAMPDjAMDwUwCt8BkAIPHi0eLS4QCB99Hg8D0AEfA/AAAx8B8AAMDwVAAh8gCg8H",
        "cAMPDuAFTw0MCggHBR8E8A4LDwgwAxFgCg8JIAECAeAFDwuAAh8wAQ0PCvADDg8DQAYfzg8K4AEGDB8dGWgKDi8LBfAEAR8BMAZvDQkFAfAGBQ8M",
        "QB8CoA4PAvAAAR8BEBEwCw8FEAMPDVAR0AIPDiAFDwkgAUACATAKDwbgAR8BEA8+H14fTg/AAw8OMAwPBTAGDw2gArABQAgNBGADDw3wCgEfA/AA",
        "Ax8B8AAMDwVAAh8gCg8HcAMPDuALzw4LCQYD8AoLDwgw/wIH4AUPC4ADHzAKDw0B8AMODwNAAQ4PAsAB8AIDCh8MA1AHDg8OCQLwBgEfATAGDwsD",
        "BgkLDj8MBwLwAwUPDEAfAqAODwLwAAEfAXAMDwUQBA8N8AYCDw4gBQ8J4AoPBuABHwEQ/wXABB8wDA8FMAIfAvANDQ8IcA4PAvAJAR8E8QAEHwHw",
        "AAwfXh8gCg8HcAMPDvAAARIDFAUHCQsNbw4KBgLwBgsPCDD/AgfgBQ8LgAMfIAkPDgPwBA4PA1AJDwjwEgIKHwkBEAIMDw4IAfAIAR8BMAYPCkAD",
        "Bws/CwTwAQUPDEAfAqAODwLwAAIfAXAMDwUQBA8N8AYDDw4gBQ8O7Q4PBuABHwEQAiABDw1QDQ8CIAECwAMZASAMDwVADQ8G8AwCHwNwCw8G8AkB",
        "/wYB8AANnyALvw7wDAIEBwoOTwwE8AQMDwkwAgHQIeAGDwyAAx8QCA8OA/AFDg8DUAQPDvAUBA0PDQMGDg8KAvAKAh8CMAcPC3ACBw0PDQHwAQYP",
        "DED/AAPwAAIfAXAMDwUQBA8O8AYDHyAG/wMG4AIfAVACDw1QDQ8C8AkMDwVACg8J8AwJDwyACA8K8AkD/wYC8AABgAIgCw+uD/ARAgYLHwvwBQ0P",
        "CvAWBw8NgAQfEAEKBPAGHwRgDg8E8BUJLw4F8AwDHwMwBw8LoAYD8AIGDw0wAQ8OvQ4PBPAAAx8CcA0PBhAFDw7wBgQfARAR8AER4AIfAlACDw5Q",
        "DQ8D8AkNDwZACA8N8AsBHwSABQ8O8AoB8AQB8A8B8CECBwHwBQwNCfAWCA4NgAMaAfAJARoEYBkE8BYGHwfwDQMdBDAHCwrwDwYNDPAWAxsCcAkK",
        "BRAEGfAGAxgB8BYCGAJQARZQFgLwCRoFQAYPDgHwCgIJC5ADDQsB8P/wAAQJ8OwR8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//A/ARLw//DXIfAbAhkF8AEhwAYPDvAHAwHwBgEV8AQGDw1QBwLwCwcfoAoPCvAJBBnwawsNB/AEAR4C8CcB",
        "8CMC8BwCBwEAAQwNDh8NCQHwAAYMA+AODwrwBwEKCw0eDw4MB5ACHwfgCD8OB6AEDw3wBgQODAHwBQQf8AQFDwxACB8KA/AJBg8NoAkPCfAJBw8O",
        "sA0OLw0F8AoBCQwOTw4NCwcB8AMCBmAECg0OTw4NCgbwBwwPBzACAdACHwHABFABCQ0OXw4NCgbwBAYIAAEJAzABCQwdLh0MCQRAA8AJBnAFDwoC",
        "sBTgFwQBgAcPCwAEbwvgAw4fCdAMDwnwBwOPCZAfBeAKXwWQBA8M8AUCDR8MAWADEpEFDw7wBAUPCzABCj8JAfAHBQ8NoAkPCPAJBg8NoANv8AoM",
        "vwvwAgEMDw0FMAXPCfAGCw8GMA7/AgGwCQ8JQAovDi0ePwgwBgsCoAMPDgEKDw0wC78EIAMPCgGQCA8NYAINLwiAAgwfCdAOLw4KBwQBMAwPCAAE",
        "BgQDEggfA9ABCC8MArALDwjwBwUKCAUDEgQLHwGAHwXgAwIBAAEKDwuQBA8M8AYBCx8MAUAB7w7wBAQPC1ABBw4fDgbwBgUPDKAIDwjwCQUPDYAB",
        "BAIEAhACHwLwCR8LBQMiAwQGCx8E8AEDDC8KAhAKDw0FAgEgAQIECh8C8AULDwYwDg/uH8AGHwUwDA8GcAIJDw4gAQ4PB7ANDwcCDg8HIA0PBwIw",
        "AQIEDA8LIAsPDaADHwdwBg0fDANQBA4/BLABDH8MCAUDHwNwDg8H8AACCx8NAaALDwjwDwEfBoAfBfAEAx+QAw8M8AgJHwlAAe8OwAIMAjAEDwtw",
        "AQcOHwsB8AQEDwygCA8I8AkFDw2ACQ8HQA4PAvAIAR8DgAwPCPADBAwfDgUACw8HkAwPB/AFCw8GMA0PA8ACH9AIDw4BIAwPBIABHwIQCQ8MwAcP",
        "DQAGHwIQDQ8DcAQPDhAFHwSwCQ8NkAcfDgUwAw4PDQMIDwrQCB8UBwoNTwyACg8K8AIIHwwBkAsPCPAQCg8KgB8F8AUODwOAAw8M8AkJHwVAAgGg",
        "BA8OsAENDw0CIAQPC5ABCh8OBPADBA8MAAECAWAIDwiAEdAFDw1wBh8GQA4PAvAAAgVQAR8DgAgPC/AFBQ4fCQwPB5AIDwrwBQsPBjANDwMQAZAC",
        "H+AMDwcgDA8EUAUgDQwCAAQPDgLAAQ4PBAALDwkQDQ8DMAMHEAEfEQ0PCcACHwOQAgwfBxABDQ8NAQACDw7gCg8NASABBQkfB4AHDwzwAwYfCJAL",
        "DwjwEAcPDYAfBfAFDA8FAAMRQAMPDFABAgMB8AALDw4B8AEEDw7ABh8NARAEDwswBGAFDh8G8AIEDwwAA/8GBdAFDw1gBB8IUA4PAuAGHgFAAR8D",
        "gAUPDTADBPAAAQo/B5AFDw0wAfAACw8GMA0PAwILCpACH+AEDw4BEAwPBDABCw8IEAIQAg4PBeAJDwgABB8BAA0PAyABDQ8GEAoEAAoPDQHQDA8H",
        "AAMMDh8OCgEgCR8HAAkPDgIgDQ8D0AENDwlAAx8BgAQPDvAECR8CgAsPCPAQBB8BcB8F8AUJDwgA/wQE8AACDg8H8AEEDw7QBA4PDAEABA8LIAcP",
        "BWABDB8I8AEEDwwAAw99Dg8OjQ4F0AUPDVAEHwlgDg8C4AUfB0ABHwOAAx8wCA8KoAUGMAUOHwiQAw8OMAgNBNALDwYwDQ8DBR8GgAIf8AAMDwYQ",
        "DQ8EIAQNDwwCMAENDwjwAAUPDBAMDwcADQ8EIAkPDgEwBg8OAuAHDwoABl8JMAcfCR8EMAoPBOADHwMwCQ8KkAIfAfAEDQ8IgAsPCPAQAR8DcB8F",
        "8AUIDwkADw5tH20ODwTwAQcPDfABBA8O4AMODwkABA8LEAgPDgVwAQofCPAABA8MoAgPCPAJBQ8NQAENDwlwDg8C8AALDw5AAR8DgAIfAiANDwuQ",
        "CA8NQAINHweAAh8BIAwPCtALDwYwDQ8DAAgfA0ALBQACH/AABg4GEA4PBQACCh8IUAMMCvABAR8QBw8MAA4PBBAHHwMwBB8F8AAEDw0AAwQCEAYP",
        "DUAHLwpABwTwAQgPDCABDg8DkAEfA/AEBg8NgAsPCPARDg8FcB8F8AUGDwqAAw8M8AUBHQMQAQ4PBPAABA8O8AADDg8UDwsACg8NA6AJHwngBA8M",
        "oAgPCPAJBQ8NUAEGgA4PAvAABB8FMAEfA4ABHwMQAh8FkAMfBUALLwlwAR8CEAIfBdALDwYwDQ8DEAoPDQEgBR8SH8ABCQARIBUCAAkPCwPwDA0P",
        "AwACCAEACgsEAAUfBEABCQfwAQEfAVAfAUAIHwTwCQ0PBxAIDwuwDg8F8AQBDg8DcAsPCPARDA8HcB8F8AUFDwyAAw8M8AYfAiAKDwfwAAQPDvAB",
        "BA8NBA8cDwsBwAkfCNAEDwygCA8I8AkFDw0ABQ7dHy0OCMANDwowAR8DgAEPDQMQBx8BoAsPC0ALDwwfCWABCAIgBw8O4AsPBjANDwMgDA8JEAEN",
        "DwkAAh+wAQ4PBZADEAYKAVAHDQ4H4AoPBgADYAEKBKAC4A0PBFAMDwNACR8NAfAIBA8OAgAJDwWwDA8G8AULDwhwCw8I8BELDwhwHwXwBQQPDYAD",
        "DwzwBh8CIAYPCvAABA8O8AIIDwkvB/AADA4DoAQQBA8MIAodTA4PDlwdBfAABQ8NAAX/BQnABw8OMAEfA5AEMA0PCrAEHwEwCw8HBh8JsAwPCeAL",
        "DwYwDQ8DIAIfAwAJDw0BAAIfwAoPDLACDg8MATALPwPQCA8IBg8MAyAELw4KAXAJDgLQDA8FUAsPBTABDg8NDwnwCQoPChACwAsPB/AFCA8LcAsP",
        "CPAFEZAJDwpwHwXgAUADHxAKDUwNDw5cDQvQHwIgAw8N8AAEDw7wAwwfDQNQAQwGcBKgBg8EAAQPDCAL/wIGwAEQBQ8NAAECAcAODwIQAQLAAh8D",
        "IAEfA9AEHwTADg8GMAsPBwAGHweQAx8D4AsPBjANDwMwBw8MBB8EEAIfwAMfAxACAWABBA0PDQIQCg8OBQYPCdAGDwoHDg8OBhAHDx0fCFABCx8G",
        "0AoPB1AKDwYwBg8MAx8E8AgCHwTgCg8I8AUFDw1wCw8I8AUFzwtwHwXgDH8BAAr/AAvQHwIgAR8B4AQPDsABQAMfC2AJHwwD8AMMDw4DBA8MIAIB",
        "UAgPCGARsAIOAwAEDw3wAQ4PAvACDQ8HIAEfA9AKDw3QCQ8LMAsPBxAHHwWACQ8M8AALDwYwDQ8DQA0PDg8IIAIf0AwPBxAJjwYCDA8NAQUPDgMQ",
        "HtAEDwsAAQkfCEAHDwlAAgwPDgXgCA8IUAkPBzAKDwcACA8M8AkIDwzgCQ8J8AUDDw5wCw8I8AUBH54PDXAfBeAJDw5NDgIACg8FMAMPDEAFDwrQ",
        "HwIwHwIgAQIBgAQPDsAJD04vTg8FBAwvCgHwAQENDw0FDwygCA8I8AULDw4DBA8N8AEODwLwAgkPDCABHwPAAR8H0AQfASALDwcgCQ8OA2ABDg8G",
        "8AALDwYwDQ8DQAUfDDACH9AHDwsQCA8MSgwPBgABDA8MDg8FIAsPAsADDwwgBA4PCTAGDwkwBx8MAvAACA8JUAkPCDANDwMAAQ4PBfABFgUEAgEA",
        "AQ4PBtAIDwrAAgMCQQMfcQsPCEESA9AMDwSQAXAfBeAHDwlwCg8FMAMPDEAFDwrQHwIwDg8DIAfPDsAJ7wUQBAwfDgPwAQENDw0PDKAIDwjwBQMO",
        "Dw0FDw0QCg7NHy0PAdAFHwEQAR8DwAcPDgHgDg8EIAsPBzALDw0BUAcPDbABCQoQCw8GMA0PA0AFHwYwAh/QAw8OEAgPBUAHDwYQAQwfCjAIDQLA",
        "Ag8NMAMODwcgBg8JIAsPDgfwAgcPClAIDwkgAg8OIAcPDPABbx4PDgHABw8LwAf/DA7QCQ8I8AMfBeAFDwtwCg8FMAMPDEAFDwrQHwIwDQ8EIAfP",
        "DsARQAQPC0ARMAUNHwbwAQENHwwgAx1MDg8OXA0K0AIMDw4PDRAK/wQB0AEfBBABHwOwAQ4PCPAACw8IIAsPBzABDQ8LQAEODwXAHhALDwYwDQ8D",
        "MAMOHwswAh/gHwEACA8FQAcPBiADHwcwAwHQAQ8OQAMJASAGDwkgAwoC8AMGH24PCiAFDwsgAQ4PBOACDR8NDA1PB8AGDwzAB/8MDtAGDwvwAx8F",
        "4AMPDXAKDwUwAw8MQAUPCtAfAjANDwQgEpEFDw7wBAUPC7ABCh8J8AEDHwwgA/8BC+ABCx8NEBHwAQEC8AANDwcQAR8DsAcfAvAABw8LIAsPB0AD",
        "HwYwCA8M0AsPAgALDwYwDQ8DIAENDwofAiACH+ANDwMACA8FQAcPBiAJHw4C8AQfIAcKWQwPDVkKC/ABBZ8LIAgPCDAJDwrwAQwPCiABAggPDgGw",
        "Bg8NwCFAAR8CYAsPCFABAtADDw7wAx8F4AEfcAr/AArQHwIwDA8F4AQPDvAEBQ8MEBGQBx8L8AEHHwIQAQJQCA8IQAQPC/AAAQwPDvAXCg8JEAEf",
        "A6ABDg8I8AEEDw4gCw8HUAcfAxACHwTQBw8GAAsPBjANDwMgCw8MAQoPByACH+ALDwQACY8GIA4PCA8M8AQfARAJ/wEO8AEFDwtwASAKDwYwBB8C",
        "8AADHwJADg8HsAUPDfAFAR8CYAsPCPAGAh8C8AIfBfAAHwFgCg8MOgsPDkoMDwrQHwIwDA8F4AQPDvAADQkBAAETAAQOCKAFHwsB8AANDwmQCA8I",
        "QAQPC/ABAg4PCTAK2wwD8AEIDwwQAR8DoAkPDgHwAQIfAhALDwdgDA8MEAYPC+AEDwkACw8GMA0PAxAIDw4CAAYPCyACH+AKDwYAB4oFEAQPCwAM",
        "DwXwAw4PARAJDwfAAQ8O8AEFDwywDA8FQA4PB/ABCg8JQAcPDgGgBA8O8AUBHwJgCw8I8Acffh8JcB8F8AAOD10EAAoPBTADDwxABQ8K0B8CMAwP",
        "BuAEDw7gAw8NIBgRDg8CoAUfCfAABR8CgAgPCEAEDwvwAgQfBSAM7wPwAQQIAxABHwOgAwsH8AMKBgEQCw8HYAMfBhACA+ACDwsACw8GAAEQDQ8D",
        "AAQfBBABHwEQAh/gCQ8G0AkPBwAEDwzwAw4PAhAJDwfAAQ8O8AEEDwywDg8DQAkGAfABAh8CMAIfB6AEDw7wBQEfAmALDwjwBw2vCHAfBfAADW8E",
        "AAoPBTADDwxABQ8K0B8CMAwPBuAEDw7gCA8IIA0PAQAGDwogAgFgBwsB8AEMDwgBAgFQCA8IQAQPCwAR8AAIDw0gCw8EoA4PAvAGAh8D8BYLDwdw",
        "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",
        "EB7wFQEODwggBR8wCw8OAfAKBg8LcAoPCPAGAw8OgAEDBgkNLw4KBgHwAQIfAnAHDw2AAh8C8AYEHwjwEQcPCnACCQAHPw0B8AMFH/4GHwjwCQcf",
        "8A4EDw5wDQ8JgAEC8AAODwTwAQEfAvABBv8IB/ABH34vjg8O4AEUIA0PA7ADDw0QARXACQ8FAAcPCBAeAAQGBAABYAECAAQGBPACBR8CIAUfMAIO",
        "DwjwCgYPDHAKDwjwBgMf0AIGCh8K8AICHwJwBw8NgAIfAvAHBx8E8BAHDwpgBQ4PBgQFBAgfBvADBv8KCPAJBx/wDgQPDnAIDw3wCw4PBPABAR8C",
        "8AEH/wgI8AEBgAgPCpAB4AIfARANDw28DQ8NEAIfwAkPBQAHDwgQHgAKDwgDnwIJDwnwAgsPCzAFH0AHDw4C8AkGDwxwCg8I8AYCH/ABAQbwAwIf",
        "AnAHDw2AAh8C8AgMDw4B8A8HDwpABAwfDgUwCQ8L8AMR8AgR8AkHH/AOBA8OcAMfAvAKDg8F8AEBHwLwAQIEA3IHDw6CAwQC8AsIDwrwCgEfARAO",
        "/wAOEAIfwAkPBQAHDwgQHgAJDwcCC2oLDAIIDwjwAQMfBTAFH0ABDQ8J8AkGDwxwCg8I8AYCH/4GDwXQAx8CcAcPDYACHwPwCAMHAvAQBw8KEAEG",
        "DC8KAkAEDw7wOAcf8A4EDw6ADg8G8AoODwXwAQEfAvAMBg8O8BcIDwrwCgEfARACAeACEAIfwAkPBQAHDwgQHgAJDwewCA8I8AEKDw1ABR9QBg8O",
        "AfABEUAGDwxwCg8IQBHgAv8JBNAEHwNwBw8NgAMfBOADD/4GDwfwAgcPChAJLwoDYAEfAvA3Bx/wDgQPDoAKDwrwCh8F8AEBHwLwDAYPDvAXCA8K",
        "8AoBHwHwBgIfwAkPBQAHDwgQHgAJDwewCA8I8AADHwVABR9QAQ4PB/ABCP8KC+ACH/AFDA8E0AUfBHAHDw2ABB8F4AL/CAbwAgcPChABDAcCkA4P",
        "BPADDA79Bg7wCwcf8A4EDw6ABg8O8AkBHwfwAQEfAvAMBg8O8AoDEZAIDwqwAQIBoAEfAfAGAh/ACY8OAAkPBwIMewwCCA8I8AALDwxQBR9gCQ8N",
        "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",
        "Aw8N0B8B8AYCH9AfAQb/BAYAHwHwBgYPDAABcAMf8AQE/wXwDQMfA/ANAg4PCEAFDw1gCB8G8AwJDwrwFgcfBwHwCQEgCg8H8AEEHwXwEggfCfAD",
        "HwHwBgIf0B8C8AcODwPAHwHwBgIf0A0PBPAGAw8N0B8B8AYCH9AfIfACEQAfwAKABA8OkAMf8AQh8AACH/ANAx8D8A4GHwIwBQ8NUAcfB/ABEgGA",
        "CA8KkBEC4AsefR8OjR4L8AIHDwrwAggPDgLwEgUfCwHwAAH/DND/DAPA/wzQDR/+Bw8OwAH/DAHAHwHwBx/ADr8CgAMf8BcCH/ANAx8D8A8LDwsw",
        "BQ8NQAYfB/ACCf8KCuAL/wgL8AIFDw1QAQIBgAEMDwvwAAECAfAABA4PDAHgAv8MAbABH64fvg8EsAH/DAHADv8KDsAC/wwBsAEf/QgfAbAOvwSA",
        "Ax/wBBHwAQIf8A0DHwPwDwMfBCAFDw0wBR8H8AMJ/woK4AIBgAIfkAEC8AICH1AH7wbgB/8GDPAAAaAEHwKgAfAKBB8C8AoBoAIfA6AB0AIBkAIf",
        "A4ARAtACEYABDA8LkAECwAL/DAKwAhFwIYADH/AEDv8F8A0DHwPwEAkHMAUPDTACDAfwBBIB8AYRAvALDg8D8A4fA0AH3wwB4Af/BgXwDAwPCfAX",
        "DA8K8BcJDwvwFwoPC/AWAQwPDAHwCgGgBg8OAaAB8BQEHwHwAw7/BQHwDAMfA/AWBQ8N8EINDwbwDg0PBUAhoBHwABIR8AARAvAMBw8OAvAWBg8O",
        "AvAWBB8D8BYFHwPwFgsPDAHwFgIODwbwIQUfAvADAgHwAhHwDQQfBfAWBg8O8EIYBPAODQ4H8EgGDgbwFwUNB/AXBQ4I8BcEDQjwFwMLAfAXAx3w",
        "IgETAfA2AhUC8BYHHvC/AfAZAfAZAfBuAvD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8BIHDAXwAQUNBbAODwXwBgIfA7ADHAHwBgEcA7AEHfAIHQTwAAMaAvAlAgMkAvAXEfAJAwkB8JUaBQHwEwsNCBAKBPABBQsDoAED8AoBAvAD",
        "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",
        "DAkPCCABDQ8EAx8D8AsFHwIADA8G8AcGDwggDQ8CEAkPBTAIDwVADQ8B0A0PBWAGHwgQBg8KUAIfwAEfARAECQ4fCwMwAQgOHw4JBREfAbACDw5A",
        "Bw8MAWAIDw0CMB8C0AU/AQAEH04vXh8F8AENDwNwCQ8MIAkPDBADDw7wAQ4PA6AEDR8DIAQPDfABBw8JYAQPDnAEDw7wAh8BcAgPCvAHCQ8OPR9N",
        "Dh9NDh89Dg8JsAEDAQACHxACCx8NAzABCCAHPwTQBQ8LQA8OsAIPDeAHDw4LDwYQAw4fDgEQAQwPCxAJDwrwDA4PBgMPDfAIBg8IIA0PAhAJDwUw",
        "Bw8HQA0PAdANDwVwBB8HAAYPClACH8ABHwFABQ0fCgEABw4fCgQwAR8BsAIPDlAGDwtQBQ8NAkAfAuAGLwEQAVAHDwxgEfABDQ8DcAENDwcQAh8D",
        "AAMf8AEODwOAAwsfDgcBIAQPDfABBw8JYAIfjh/wAh8BcAMPDgHwBgn/DgnwAQ4PMAQNHwQQAQwPCRAMDwYHDwnQBQ8LQA8OsAIPDfAACS8GIAMO",
        "DwgQAw0PCwEQAh8C8AsKDxkPB/AIBg8IIA0PAhAJDwUwBg8IQA0PAdANDwWABR8EBg8KUAIfwAEfAWAGDQ8ODR8KA1ABHwGwAg8OAAgLOg4PC0oO",
        "DwsqCwkAHwLwAAcfA4AHDwzwCg0PA4AEDw4BEAwPCAACH/ABDg8DIAQgBAsvCQFAAw8O8AEHDwlwz/ACHwEQEgEwDQ8GgAECAZACATACDw5ABA8M",
        "QAQPDUABAvABDg9AAQsPDgMCDB8GAAEfEQ8N0AUPC0APDrACDw3wAQwfBjAGDw0BAAwPCUALDwjwCwYPDQ4PAfAIBg8IIA0PAhAJDwUwBg8JQA0P",
        "AdANDwWQBw8NBw8KUAIfwAEfAYAKLwRwAR8BsAIPDgAK/wQLAB8C8AACHw0BcAcPDPAKDQ8DMAECASAMDwgQBw8NAAIfAfAADg8DEAYPCAAHLwkC",
        "YAMf8AEHDwlwDQ8EgAHwAh8BEAr/BAXwAAIPDkAEDwxABA8N8AgOD1ABDA8dDw4EEAQPDRANDtAFDwswAf8ADfABAx8HQAwPCQABBVAFDw4B8AoD",
        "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",
        "BQ4fCWAEDh8LAfARBB/wAQgPC+ADBAIBIA0PCNAGDwzwAAYFAwIBAg0PBvAGAg4PDIAFDw3wBwEMDw4CEAUMHw0EUAYvCgHwBgkPBnAEAyEKDwjw",
        "BgINDw0BkAMfAsAGA2ALDwcwAR8HAgEQAQIHHwbwCQcPDvAMCw8HcAcPCYAEDw3wCgIfAvALCx8HQAUMHw4FMAYOHw0G8AACDB8GQAQLLwsCIAUN",
        "HwwG8AABkAsPBgACCx8KQAUvB/ATAx/wAQgPC/AGCg8I0AYPDPAGCw8G8AcGHwVwBQ8N8AgBDQ8LMAYNHwcwCB8OBcAFCwhwCQ8GwAgPCPAHAg4P",
        "C6AODwWwAQ4PCwRACw8HMAIfAWAIDwrwCQcPDvAMCw8HcAcPCYAEDw3wCgIfAnAB8AMLHwNQBg4fBwABCh8NBvADAQwfA1ADCx8OBQEKHw0F8AIO",
        "DAkGAwFACw8GIAkfCSAEHw4D8BQDH/ABBw8L8AYKDwjQBg8M8AYLDwbwCAsPDHAFDw3wAQQKCEADHwUwAQofChAKHwsB0AYPCzAVEAkPBsAHDwiw",
        "BgGQBB8IkAwPB7AEDi8MBCALDwcwAh8BYAQPDfAJBw8O8AwLDwdwBw8JgAQPDfAKAh8CUAILDPADAQ0PDQFQAQofCg0fCAHwBQEMDw0BYAUOHw4f",
        "CPADBF8NCggFAgsPBjAIHwYAAg4PDQLwAgYJBvAAAx/wAQcPC/AGCg8I0AYPDPAGCw8G0AkMBWAEHwNgBQ8N8AEFDw1QCA8NUAYfGh8I8AAGDwsg",
        "AR8BAAkPBsAHDwigAh8LBQFwBx8DgAoPCdAECy8LAwALDwcwAh8BYAIfAfAIBw8O8AwLDwdwBw8JgAQPDfAKAh8CQAYOHwbwAwMfCnAHLw4E8AgC",
        "Dg8KcAEMHw4E8AQCBggMnwsHAyAIHwQMDw4C8AMJDwvwAAMf8AEHDwswEZARMAoPCNAGDwzwBgsPBtALDwcwAgUEAA0PB2AFDw3wAQQPDTAaAgwP",
        "B1AEDi8G8AEFDwsgAR8QCQ8GwAcPCKAFPw4KBWALDwqACA8K8AACCS8KDA8HMAIfAXAfAvAIBw8O8AwLDwcBDg1MDg8OXA0OAQQPDfAKAh8CIAIL",
        "Hw4G8AUHHwRgAw4fC/AKBB8FYAQ/BvAHBg8LAgQGCQsOPwowCz8D8AQIDwvwAAMf8AEHDwswCb8KMAoPCNAGDwwwEZABQAsPBtAKDwcwBQ8LAAgP",
        "C2AFDw3wAQQPDTAODwIFDw4BUAgfCvACBQ8OPR8QCQ8GEAIBUAEQBw8IsAEFCQ0vDggCMAMfA3AGDwzwAgIKPwcwAh8BcA4PA/AIBw8O8AwLDwcB",
        "/wIBBA8N8AoCHwIAAQgvCQHwBwwPC1ADDg8MHwjwCgkPDgFAAw4PGh8D8AYGDwtQCw8KCQcwAQ0fB/AFBw8LgBFAAx/wAQcPCzAIDw59Dg8JMAoP",
        "CNAGDwwwBb8BMAsPBtAJDwcwBg8KAAMPDmAFDw3wAQN/AgANDwVAAz8D8AEFfxAJDwYQDW8LEAcPCPAABE8LBSAKDwpwBQ8N8AQDDB8HMAIfAXAL",
        "BfAJBw8O8AwLDwcAAlAHDwlgAgAEDw3wCgIfAgYOHwwD8AkEHwQwAQ0PCwEGHwXwCQENDwgwAg4PCRAMDw0B8AUGDwtQCw8GYAofA/AFB78JQAMf",
        "8AEHDwswCA8IcAgPCTAKDwjQBg8MMAUfbQ4fQAsPBtAJfwoQHwJQBQ8N8AEDHz4fAgAHDwowAQ0PCgcPDPABBQ8LIAEfEAkPBhANDw0sDQ8LEAcP",
        "CPAAAR8ECQ4fBhADHwFgBA8O8AYLDwcwAh8B8BMHDw7wDAsPB3AHDwmABA8N8AoCHw0fDAXwDAoPDDAKDw0BEAgPDgPwCQUfAiANDwsgAQ0PC/AF",
        "Bg8LUAsPBlADLwvwBQcffh8IQAMf8AEHDwswCA8IcAgPCTAKDwjQBg8MMAQPDGACH0ALDwbQCX8KEAwPBVAFDw3wAQMPDTAODwIAAQ8OASAIDw0B",
        "AAwPB/AABQ8LIAEfEAkPBhAMDwIgAw8LEAcPCPAAAR8BEAUMByANDwVgAx8B8AULDwcwAh8B8BMHDw7wDAsPB3AHDwmABA8N8AoCLwwF8A4EHwMQ",
        "BQ8OAjALDwzwCg0PCRAHDwwBMAMfBPAEBg8LUAsPBlAKDwoODwTwBAcPC3ALDwhAAx/wAQcPCzAIDwhwCA8JMAoPCNAGDwwwBA8MYAIfQAsPBtAJ",
        "DwcwBQ8KEAkPCFAFDw3wAQMPDTAODwIQDA8FEAIODwQQAh8D4AUPCyABHxAJDwYQDA8CIAMPCxAHDwjwAAEfATABIAcPCWACHwLwBQsPBzACHwHw",
        "EwcPDvAMCw8HABFABw8JUBEABA8N8AoCHwXwEQwPCAABDg8GQAEODwbwCQUPDgECHwNQCA8N8AQGDwtQCw8GQAIfAggPDPAEBw8LcAsPB0ADH/AB",
        "Bw8LMAgPCHAIDwkwCg8I0AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBw8KUAUPDfABAw8NMA4PAhAIDwkQCQ8JMAgPC+AFDwsgAR8QCQ8GEAwPAiAD",
        "DwsQBw8I8AABHwFwAw8NYAEfAvAFCw8HMAIfAfATBw8O8AwLDwcACf8ACQAEDw3wCgIfAvARBg8OAAcPDGAHDw4B8AkNDwYLDwpgAQ4PBvADBg8O",
        "XA4PBkAIDwoAAQ4PA/ADBw8LcAsPB0ADH/ABBw8LMAgPCHAIDwkwCg8I0AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBg8LUAUPDfABAw8NMA4PAhAE",
        "DwwAAQ4PAjABDg8D0AUPCyABHxAJDwYQDA8CIAMPCxAHDwjwAAEfAYAfAmAfA/AFCw8HMAIfAfAGAxGQBw8OsAEDAcALDwcACB1sHw0cHQkABA8N",
        "0AIBkAIfArABAvADAR8EDg8DcA0PCPAJCA8ODw4CcAcPDgHwAgafBkANDwQQCQ8J8AMHDwtwCw8HQAMf8AEHDwswCA8IcAgPCTAKDwjQBg8MMAQP",
        "DGACH0ALDwbQCQ8HMAUPChAEDw1QBQ8N8AEDDw0wDg8CEAEfAQcPClAIDwnQBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCPAAAR8BgAwPBmAfBPAFCw8H",
        "MAIfAfAG/w4CwAsPB0ADCwQgBg8MUAQPDdAO/wwO8AQLDw4PC4AFHwLwCAMvB4ABDg8H8AIGDwtQCw8GMAMPDiADDw4B8AIHDwtwCw8HQAMf8AEH",
        "DwswCA8OfQ4PCTAKDwjQBg8MMAQPDGACH0ALDwbQCQ8HMAUPChADDw5QBQ8N8AEDDw0wDg8CIA0PAwwPA1ACHwLABQ8LIAEfEAkPBhAMDwIgAw8L",
        "EAcPCPAAAR8BgAkPCWAODwTwBQsPBzACHwsD8AX/DgLACw8HQAsPBTALDwdABA8N0A7/DA7wBAc/nh8J8AkN7w7wAgYPC1ALDwYwCA8JMAwPBvAC",
        "Bw8LcAsPB0ADH/ABBw8LMAm/CjAKDwjQBg8MMAUPDGACH0ALDwbQCQ8HMAUPChACDw5QBQ8N8AEDDw0wDg8CIAsPBg8McAsPCMAFDwsgAR8QCQ8G",
        "EAwPAiADDwsQBw8I8AABHwGABw8LYA4PBfAFCw8HMAI/CQHwAwUTkggPDrIDBQHACw8HMAUPC0ACDw4CMAQPDdACAZAIDwvAAQLwBAPvDgPwCQgf",
        "rh8H8AIGDwtQCw8GMAwPBTAIDwrwAgcPC3ALDwdAAx/wAQcPCzARoAEwCg8I0AYPDDAFv0ALDwbQCQ8HMAUPChABH1AFDw0gARKgAw8NMA4PAiAI",
        "Dw0PBnAFDw4BsAUPCyABHxAJDwYQDW8LEAcPCPAAAR8BgAUPDWANDwXwBQsPBzACHwsfDgXwDwcPDvAMCw8HIAEODwNQCg8JMAQPDfAKCA8L8BQO",
        "DwWgEfAKBA8OsAHwAwYPC1ALDwYgAR8BMAMPDvACBw8LcAsPB0ADH/ABBw8L8AYKDwjQBg8MMAYOjR4BMAsPBtAJDwcwBQ8KEAH/AAmgAw8NMA4P",
        "AiAGLwIgDG8GsAUPCyABHxAJDwYQDA1MDQoQBw8I8AABHwEgAUADH2ANDwawEmELDwcwAh8BBQ4fCgHwDQcPDvAMCw8HMAIFYAIFATAEDw3wCggP",
        "C/AUDA8I8BcBHwPwDwYPC1ALDwYgBA8MUA0PBPABBw8LcAsPCEADH/ABBw8L8AYKDwjQBg8M8AYLDwbQCQ8HMAUPCiD/AAmgAw8NMA4PAiAEHw0w",
        "CB8dLgKwBQ8LIAEfEAkPBsAHDwjwAAEfASAJHz4fbh8GsAmfBzACHwEAAQkfDQPwDAcPDvAMCw/+Bg8N8AoIDwvwFAkPCvAYDQ8G8A8GDw5cDg8G",
        "IAcPCVAJDwjwAQgffh8IQAMf8AEHDwsQAfAAARAKDwjQBg8M8AYLDwbQCQ8HMAUPCiAfAaABEqADDw0wDg8CIAMfCTADDw7wAgUPCyABHxAJDwbA",
        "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",
        "sAYOHw0DYAtvBfADCg0KBwQB4AlfDuADBw0vB0AMXw3wCwEfoA1fC/ABDA8GEAEHDh8NA2ADDS8KA+ANDwUQAw0fBTACAwEAAQkPDPACAwovBoAH",
        "Dw0CQAIFDg8FwAIGDC8JAVAfCAIBMAECBAsPDbADDB8NAvADBi8KAcAECi8LAsAGDh8NBwHwAgEODw0vDggBgAMNHw4HwAofAjACHwkDAgFgAQIE",
        "Bw4PCaAEHwjQCQ8J8AUFHwUwCh8GYAoPB1AIDw4CwAEILwZQCQcEAwIEDQ8K8AMNTw0KBgOgBQMBEAIfAvABBQwfCwEgBQMRAAQfBPADCAJAAQ8O",
        "oAQCARAHDw7wAQsPBjABCS8HQAYvCwPwAQ0PBSABCx8DcAIfAfADAwwfCHAHDwtwCQ8J8AAECx8NAjABHwGAAR8BwAgfDgPwAQUvBvABAgkfDgWQ",
        "AQkfDgbwBgwPBgIIDi8JAlAFLwoB0AEODwkwAg8O4AYPDrAJHwLACQ8J8AYJDw1ACw8OAlAKDwdAAh8H8AADDR8HoAcPDvADBggJDA5PDgsIBAGw",
        "Dg8D8AMHHwuACw8H8AIHDw4DMAEPDlACgAMf8AELDwZQBA0fCiAJHw0E8AMNDwUwAQwPDQFwDQ8E8AUJHwZgBw8LcAUPDPACBg4PDgMgAR8BUAgE",
        "EA4PAtAFDg8OAuADHw4E8AQDDR8GcAEMHwkB8AcMDwYQAQYNHwtABx8OBPABBh8CIAMPDeABHwKgAQ4PCcAIDwnwBgEODwYwAQ0PC1AKDwdACg8M",
        "8AIBDB8GkAMfAvAHAgQHDl8LBwOADg8D8AQFHwdwCQ8J8AIEDg8OAyABDw5AAg4HcAMf8AELDwZgAQkfCwEKHwsB8AQNDwVAAQ4PCHALDwbwBgkf",
        "AlAHDwtwAw8O8AMCDQ8NARABHwFACA8OAQANDwPgAw4PDQHAAQ0PDgPwBgEKHwRQAQ0PDgTwCQwPBkAFDAowCB8MAvADDA8HIAMPDWAKDh8OCgIQ",
        "DQ8EsAYfArAIDwnwBwcPDgEwAx8FQAoPBzAFHwPwAwEMHwKAAR8E8AoNDwQFCAwvDIAODwPwBQYfAmAHDwvwAwINDw4CEAEPDjABDQ8NcAMf8AEL",
        "DwaABh8OHwnwBg0PBVAFHwJgCA8I8AcLDwtQBw8LcAIfAfADAQ0PCxABHwEwBx8HEAwIAfAAAx8LwAsfBPAJCg8NATABDA8NA/AKDA8GYAIgBx8L",
        "AfAEBg8MIAMPDVABXwkQDA8GwAwPCrAIDwnwBwEODwdACQ8NQAoPByACDg8I8AUBDQ8MkA4PBvAKDQ8DIAEECAoQEUAODwPwBgoPC2AFDwzwBAEM",
        "DwwBAAEPDjALDw0CcAMf8AELDwaQBS8I8AcNDwVgDA8HYAcPCfAHAx8EQAcPC4AKAvAFAx8HAAEfASAIHwfwBwUfB6AHHwfwCwwPCzAJDw4C8AsM",
        "DwaQBR8K8AYBHwIQAw8NUAEDAgEABg8MEAkGAcAEHwOgCA8J8AgHDw1AAQ4PBTAKDwcgCw8M8AcFHwWADA8H8AoNDwNwAh8CMA4PA/AGBB8BUAQP",
        "DfAFAQ0PCgABDw4gCg8NAhADGDADH/ABCw8GkAQvBvAHDQ8FYAYPDWAFDwvwCAoPCUAHDwvwEQYPDhEfAQABCx8H8AkJHwKAAQ4PCvAMAg4PBBAF",
        "HwPwDAwPBoACDg8L8AgMDwUQAw8NoAMPDPADCw8KoAgPCfAIAQ4PBUAJDwswCg8HEAcPDgLwCAoPDYALDwjwCg0PA3ABHwEwDg8DsAgHAXANDwZQ",
        "Aw8OQBbgAg4PBQEPDhAKDw0CIAUPDjADH/ABCw8GgAENDw0fA/AGDQ8FYAEODwJQBA8M8AgFDw5ABw8L8BIMDwgBHwEABw8OBfAKAQ0PDIAJDw4C",
        "8A0HDwoAAQ4PBvAHCgYwDA8GgAsPDQHwCAkPBxADDw2gAw8M8AMEHwIABw0KUAgPCVABHQPgCA8LQAMNBzAKDwcQAQsG8AkDHwRwCg8J8AoNDwOA",
        "HwEwDg8DoAUfDQYQAhEQCQ8KUAIfIAUNHwPgBQ8NAQ8OAAoPDAEwBA8NMAMf8AELDwaACQ8OAQsPDPAGDQ8FcAsPB1ADDw3wCR8DMAcPC/ASBQ8O",
        "AR8BEAcC8AwEHwZgAh8H8A4BDg8BBg8L8AcGHwwDEAwPBnAFHwPwCQcPCRADDw1gCAoBAAMPDPAEDA8IAAcPC1AIDwlQAh8C4AIfAqAKDwfwDw0P",
        "CXAJDwrwAxIBMA0PA0AREB8BMA4PA6ACCQ4fDAML/wABAgovDAbwAAgPBw8OCg8MAUAEDw0wAx/wAQsPBnADHwYAAh8H8AUNDwVwCA8KUAIPDvAJ",
        "DA8GMAcPC/ALAgFQDQ8GHwFgEfAICg8NYAkPDfAQCg8HDQ8D8AcDCy8IAAwPBmABDh8LAfAIBg8KEAMPDVABDg8FAAMPDPAEBg8NAAb/BAHwAAsP",
        "B6AKDwfwDwcPDnAIDwvwAwrvBhAfATAODwPAAQcOHx7dDggODw4JAtAHCQQAAQ0eHwsBUAQPDTADH/ABCw8GcAoPDCAHDw4B8AQNDwVwBQ8NUAIP",
        "DvAJCQ8JMAcPC/AKAv8GCPAIAh8GQAIfBvAEAgGQBS8KkBEDwAQMHwwNDwZgBw8eDw4F8AcFDwsQAw8NUAgPDBADDwzwBAEPDgIG/wQB8AAGCiAR",
        "YAoPB2AB8AcDHwJgCA8L8AMKDw49Hw49Dg8GEB8BMA4PA+ABBw4PDAKwAQofCQLwAAwPBhADLwkABw8ODQUQBA8NMAMfwAMgCw8GYAMfAyABDg8H",
        "8AEBEA0PBXACDw5QAR/wCQgPCjAHDwvwCgEfbR+NDg8H8AkJDw1ABw8O8AUM/w3gBg4vBmAODwYCCx8I8AYEDwwQAw8NQAMfAxADDwzwBQkDAAYP",
        "C1AIDwlQAh8B8AABMAgfXi9OHwzwCB8FYAcPDPADAVANDwOAHwEwDg8D8AECCw8OBJACDQ8MAvACCw8FIAofEAkNDg8NEAQPDTADH7ADDwQQCw8G",
        "YAoPCkAHDw7wAAQLEA0PBXABH2AfAfAIBg8MMAcPC/AKAQ8OYB8CcAoPB/AJAx8EMA0PB/AFDP8N8AACDB8IUAUPDSAIHwrwAREQAw8NEAMPDRAh",
        "DQ8IIAMPDPAIBg8LUAgPCVACHwHwBQz/AgzAAZANDwdgBw8MQATwBA0PA4AfATAODwPwAwcfBHADDg8I8AQLDwUgAh8wAQ8OEAQPDTADH7ALDw4C",
        "AAsPBlABHwRAAQ4PBdABDg8HAA0PBQADEA0+H24fAhABsBIBUAUPDTAHDwtwARLgAQ8OYAwPBXAKDwfwCgwPCiAEHwHwBQIBoAsPBbABAvABAQof",
        "B0AKDwgwBQ4PCwHgBt8DBQ8MMAMPDPAIBg8LUAgPCVACHwHwBQQODwdACg8HUAECwAwLARABEgEQCw8IYAcPDCABCw8C8AMNDwOAHwEwDg8DsAFg",
        "Bg8OA1ADDg8GYAHACw8FIAEfQB8QBA8NMAMfsAIODwwACw8GUAYPDWAJDwvgCB8CDA8FAw8IAA3vAwADDQOgC/8MCuABDw5gCQ8HcAoPB/AKBh8B",
        "EAkPCvATCg8G8BEHHwcwDg8DQAMODw0C0AYOvQ4DAAIBMAMPDPAIBg8LUAgPCVACHwHwBgYPDEAKDwfwBAkfDQIABf8BDRACDB8M8AMfBEADARAf",
        "ATAODwOwL14vXi9eLwGwCw8FIAEfQB8QBA8NMAMfwAMODwcLDwZQCw8IYAMfAeALDwoMDwUKHwoCAcABAAYfDaAL/wwK4AEPDmAIDwlwCg8H8AoB",
        "Dg8GEA4PBfATCQ8I8BIIHwUQAw8OYAQPDgTwFQMPDPAIBg8LUAgPCVACHwHwBw4PAjAKDwfwBQkfDgMF/wENAAMOHwwCsBcGBAMBABFQDQwCAB8B",
        "MA4PA7D/DgGwCw8FIAEfQB8QBA8NMAMf0AUPDgsPBkABHwNwDg8G4AIODw0PBQAIHwrgCB8OBKACAaAIDwqwAQLAAgABDw5gBg8LcAoPB/ALCA8M",
        "AAUPDvAUCA8I8BMLDw4BAAYPC3AGA/ANAw8OXQ4fHQ4PAfADBg8LUAgPCVACHwHwBwgPCDAKDwjwBgUfDgMCAdABEg4fCNANXw0MCgkHBQMHDw4B",
        "AB8BMA4PA7ADAXACHwLQAQPACw8FIAEfQB8QBA8NMAMf4AovBkAFDw6ACQ8L8AAHLwUQBx8IwAkfDALwAwJACA8KMAUG8AQDDgoBDw5gBQ8McAoP",
        "B/ALAx8CCw8J8BQIDwnwCxFQAQ0PCgAJDwiQEfALA+8B8AMGDwtQCA8JUAIfAfAHAw8NMAsPCPAHBA4PDQLwAAINHwXgCR8MCw0OjwUQHwEwDg8D",
        "8AcLDwfwDQsPTR9NHxAEDw0wAx/gAQ4fBkAJDwqABR8B8AAMHwUgBx8EoAcfCvAFDQwCIAgPCiAGHwTwAwcfDB99H30ODwfwDA4PCB8D8AkCAYAH",
        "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",
        "BB8H8BYFHwegCR8E8AcEHwTwGwMfDgEgCB8K8BIKHwHwEQEOHwTwFAoPDfAaBx8B8BMCHwbwkwsfCgNQBx/wCwUfBaAGHwXwBgYfBfAWBh8FoAYf",
        "BPAHBh8D8BwHHwoQAx8NAfASCh8B8BIEHw4C8BMKDw3wGg0PCvAUAh8G8JQILw4LCQgHBgof8AsFHwOgBB8G8AYGHwPwFgYfBKAFHwTwBwb/AAbw",
        "DwsfBQAMHwTwEwofAfATBx8M8BMKDw3wGQQfBPAUAh8G8JUBBwsOf/ALBR8FoAUfBfAGBR8F8BYFHwWgBx8E8AcF/wAF8A8BDg8OCR8I8BMCDh8H",
        "8BQLHwjwEgoPDfAZCg8N8BUCHwbwmQIDFQYLH/ALBR8HoAcfBPAGBB8H8BYEHwegCR8E8AcEHwaSBx8D8BAFPwzwFAsvDgLwEwENHwXwEQoPDfAY",
        "AR8H8BUCHwbwEgESsBMC8GoHH/ALBR8KoAofAfAGAR8K8BYBHwqgDB8E8AcBHwiQCQ8O8BIKLwLwEwUfCx8L8BQDHw4C8BAKDw3wGAYfAvAVAh8G",
        "8BIEHwiQBx8G8F8DBoAIDw7wCwUvA4ACHwzwCAsfAoAMCwXwCgwfAoADLwTwCAsPDZANDwnwEQENLwfwEgEODw4BCB8G8BQHHwzwEAoPDfAYDA8L",
        "8BYCHwbwEwofA3ACDg8L8F8IHwVwCg8M8AsFLwyACR8G8AgFHwpwBh8I8AoFHwqADC8E8AgFHwhwBx8E8BEKHw0fA/ARCh8GAAENDw4B8BQKHwnw",
        "DwoPDfAXAx8F8BYCHwbwEwEODwtwCh8C8F8CDg8OA1ADHwnwCwUfDA8MAlAIHwzwCgsfCgFABB8NAfALDB8JAUADDA8NHwTwCQsfBlAGHwrwEQYf",
        "CgIODw3wEAQfCyAFHwrwFAENHwXwDgoPDfAXCQ8O8BcCHwbwFAYfBVAEHwfwYQUvCAQCAQIHDg8OAvALBR8DDQ8OCQUDBQgMHw4D8AoBDR8NBwQD",
        "BQofDgPwDAINHw0IBQQHCh8NBB8E8AkCDR8LBgMEBgsfDQHwEAIODw4BAAYfCfAOAQ0fAjAKHwXwFAMfDgLwDQoPDfAWAQ4PCPAXAh8G8BULDw4B",
        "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",
        "8P/w//D/8Kg=",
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

local Registry = WorldRegistry
local Hud = ExpansionHUD
local Lifetime = SharedLifetime
local Link = InterconnectRules
local log = require("official.core.logger").create("seven-island-map")
local U = CS.UnityEngine
local Actors, Camera = CS.DouyinActorService, CS.DouyinCameraService
local V = U.Vector3
local hud, map_page, pending_pad, entered, rearm, sampled
local islands, destinations, edges = {}, {}, nil
local map_positions = {
    main = {.50,.51}, east = {.84,.51}, west = {.16,.51}, north = {.50,.15},
    south = {.52,.86}, carnival = {.84,.15}, pet_farm = {.16,.86},
}
local inner_color = U.Color(.99,.76,.44,.76)
local outer_color = U.Color(.59,.76,1,.78)
local map_button_width, top_bar_height, top_bar_gap = 120, 56, 8
local compact_button_height, compact_gap = 56, 6

local function point(row) return V(row.x,row.y,row.z) end

local function available(actor)
    return actor and actor.isLocal and actor.gameObject and actor:CanMove() and not actor:IsSitting()
        and not actor:IsFlying() and actor:IsGrounded() and not Camera.IsPhotographMode()
end

local function travel(id, now)
    local actor, landing = Actors.GetLocalActor(), destinations[id]
    if not landing or not available(actor) or now < (rearm or 0) then return false end
    map_page, pending_pad, entered, rearm = nil, nil, nil, now + .72
    actor:StopMove()
    actor:Teleport(landing.position + V(0,.22,0))
    return true
end

local function guard(action, now)
    local ok, reason = pcall(action, now)
    if not ok then
        map_page = nil
        log:warnOnce("map", tostring(reason))
    end
end

function Start()
    for _, id in ipairs(Registry.island_order) do
        local route = Registry.anchors[Registry.teleport_destinations[id]]
        local island = Registry.islands[id]
        islands[#islands+1] = id
        destinations[id] = { name = island.name, position = point(route.position), center = point(island.center) }
    end
    local expansion = Registry.expansion
    for _, id in ipairs({ "carnival", "pet_farm" }) do
        local island = expansion.islands[id]
        local route = expansion.anchors[expansion.teleport_destinations[id]]
        islands[#islands+1] = id
        destinations[id] = { name = island.name, position = point(route.position), center = point(island.center) }
    end
    hud = Hud.new("SevenIslandHUD", 252, guard)
end

local function pad_update(actor, now)
    if now < (sampled or 0) then return end
    sampled = now + .10
    if not available(actor) or now < (rearm or 0) then
        pending_pad = nil
        return
    end
    local p, match = actor.position
    local expansion = Registry.expansion
    for _, pad in ipairs(expansion.portal_pads) do
        local q = expansion.anchors[pad.id].position
        if math.abs(p.y-q.y)<1.6 and (p.x-q.x)^2+(p.z-q.z)^2<=Registry.world.teleport_radius_m^2 then
            match = pad
            break
        end
    end
    if match ~= pending_pad then
        pending_pad, entered = match, now
    elseif match and now - entered >= Registry.world.teleport_seconds then
        travel(match.destination, now)
    end
end

local function route_data()
    if edges then return edges end
    local controller = Link.controller()
    if controller and controller.GetInterconnectRoutes then edges = controller.GetInterconnectRoutes() end
    return edges or {}
end

local function draw_routes(points)
    for i, edge in ipairs(route_data()) do
        local a, b = points[edge[1]], points[edge[2]]
        if a and b then
            local dx, dy = b.x-a.x, b.y-a.y
            local line = hud:shape("SevenIslandRoute_"..i,a.x,a.y-2,math.sqrt(dx*dx+dy*dy),4,
                edge[1]=="main" and inner_color or outer_color)
            line.node.transform.localRotation = U.Quaternion.Euler(0,0,-math.deg(math.atan(dy,dx)))
        end
    end
end

local function map_layout(screen)
    local width = math.min(668, screen.lane_right-screen.lane_left)
    local height = screen.bottom-screen.top
    local graph_height = math.min(282, height-66)
    local total = graph_height+64
    local rows
    if width < 232 or graph_height < 190 then
        rows = math.min(3, math.floor((height-compact_gap)/(compact_button_height+compact_gap)))
        if width < 2*compact_button_height+3*compact_gap or rows < 2 then return end
        total = rows*(compact_button_height+compact_gap)+compact_gap
    end
    return {
        x = (screen.lane_left+screen.lane_right-width)/2,
        y = screen.top + (height-total)*.32,
        width = width, height = total, graph_height = graph_height, rows = rows,
    }
end

local function compact_map(layout, nearest)
    local h, gap = compact_button_height, compact_gap
    local x, y = layout.x+gap, layout.y+gap
    local w = (layout.width-3*gap)/2
    local page_size = 2*(layout.rows-1)
    local pages = math.ceil(#islands/page_size)
    map_page = math.min(map_page,pages)
    hud:button("SevenIslandNext",("%d/%d >"):format(map_page,pages),x,y,w,h,Hud.mint,
        function() map_page = map_page%pages+1 end)
    hud:button("SevenIslandClose","关闭",x+w+gap,y,w,h,Hud.peach,function() map_page = nil end)
    local first = (map_page-1)*page_size+1
    for i = first,math.min(first+page_size-1,#islands) do
        local id, index = islands[i], i-first
        local column, row = index%2, math.floor(index/2)+1
        hud:button("SevenIsland_"..id,destinations[id].name,x+column*(w+gap),y+row*(h+gap),w,h,
            nearest==id and Hud.mint or Hud.gold,function(now) travel(id,now) end)
    end
end

local function map(layout, actor)
    local nearest, length
    local p = actor.position
    for _, id in ipairs(islands) do
        local c = destinations[id].center
        local score = (p.x-c.x)^2+(p.z-c.z)^2
        if not length or score < length then nearest,length = id,score end
    end
    local x, y, width, graph_height = layout.x, layout.y, layout.width, layout.graph_height
    hud:shape("SevenIslandPanel",x,y,width,layout.height,Hud.panel)
    if layout.rows then
        compact_map(layout,nearest)
        return
    end
    hud:label("SevenIslandTitle","七岛星图",x+8,y+4,width-82,53,25,Hud.ink,Hud.panel)
    hud:button("SevenIslandClose","关闭",x+width-68,y+4,60,56,Hud.peach,function() map_page = nil end)
    local points = {}
    for _, id in ipairs(islands) do
        local slot = map_positions[id]
        points[id] = { x=x+width*slot[1], y=y+61+graph_height*slot[2] }
    end
    draw_routes(points)
    local w = math.min(160,width*.30-5)
    for _, id in ipairs(islands) do
        local q = points[id]
        hud:button("SevenIsland_"..id,destinations[id].name,q.x-w/2,q.y-28,w,56,
            nearest==id and Hud.mint or Hud.gold,function(now) travel(id,now) end)
    end
end

local function journal(screen)
    local controller = Link.controller()
    local task = controller and controller.GetInterconnectJournal and controller.GetInterconnectJournal()
    if not task then return end
    local left, right, y = screen.lane_left, screen.lane_right, screen.top
    local beside_map = math.min(right,screen.right-map_button_width-top_bar_gap)
    if beside_map-left >= 160 then
        right = beside_map
    else
        y = y+top_bar_height+top_bar_gap
    end
    local width = math.min(422,right-left)
    if width < 160 then return end
    local x = math.max(left,math.min(screen.center-width/2,right-width))
    local action = task.target and 64 or 0
    local label = width-action-(action>0 and 5 or 0)
    local title = task.index<=7 and ("环岛手账 %d/7 · %s"):format(task.index,task.title) or task.title
    hud:shape("IslandJournalPanel",x,y,label,top_bar_height,Hud.panel)
    hud:label("IslandJournalTitle",title,x+5,y+1,label-10,28,21,Hud.gold,Hud.panel)
    if task.target then
        hud:label("IslandJournalTask",task.hint,x+5,y+25,label-10,29,18,Hud.ink,Hud.panel)
        hud:button("IslandJournalGuide","指引",x+width-action,y,action,top_bar_height,Hud.mint,
            function() controller.RequestInterconnectGuide() end)
    end
end

local function update(now)
    if not hud then return end
    local actor = Actors.GetLocalActor()
    pad_update(actor,now)
    local screen = hud:begin_frame()
    if screen and available(actor) then
        local layout = map_layout(screen)
        if map_page and (not layout or U.Input.GetKeyDown(U.KeyCode.Escape)) then map_page=nil end
        if map_page then
            map(layout,actor)
        else
            journal(screen)
            if layout then
                hud:button("SevenIslandOpen","七岛星图",screen.right-map_button_width,screen.top,map_button_width,top_bar_height,Hud.gold,function()
                    if available(Actors.GetLocalActor()) then map_page = 1 end
                end)
            end
        end
    else
        map_page = nil
    end
    hud:end_frame()
end

function Update() guard(update,U.Time.realtimeSinceStartup) end
function OnActorDespawned(actor)
    if actor and actor.isLocal then map_page,pending_pad=nil,nil; if hud then hud:hide() end end
end
function OnDisable() map_page,pending_pad=nil,nil; if hud then hud:hide() end end
function OnDestroy() OnDisable(); Lifetime.dispose() end
