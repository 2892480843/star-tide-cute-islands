---@id ee7c57d1-553f-42f8-995d-896d5c9f931e
---@referenceName island7_pet_farm.lua
---@displayName 萌宠星光小农场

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
    width=588, height=1504,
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
        [215] = { 96, 34.000 },
        [19968] = { 97, 34.000 },
        [19969] = { 98, 34.000 },
        [19977] = { 99, 34.000 },
        [19978] = { 100, 34.000 },
        [19979] = { 101, 34.000 },
        [19981] = { 102, 34.000 },
        [19982] = { 103, 34.000 },
        [19990] = { 104, 34.000 },
        [20013] = { 105, 34.000 },
        [20027] = { 106, 34.000 },
        [20048] = { 107, 34.000 },
        [20056] = { 108, 34.000 },
        [20107] = { 109, 34.000 },
        [20113] = { 110, 34.000 },
        [20116] = { 111, 34.000 },
        [20142] = { 112, 34.000 },
        [20170] = { 113, 34.000 },
        [20195] = { 114, 34.000 },
        [20202] = { 115, 34.000 },
        [20221] = { 116, 34.000 },
        [20316] = { 117, 34.000 },
        [20493] = { 118, 34.000 },
        [20808] = { 119, 34.000 },
        [20809] = { 120, 34.000 },
        [20817] = { 121, 34.000 },
        [20820] = { 122, 34.000 },
        [20837] = { 123, 34.000 },
        [20840] = { 124, 34.000 },
        [20851] = { 125, 34.000 },
        [20854] = { 126, 34.000 },
        [20892] = { 127, 34.000 },
        [20896] = { 128, 34.000 },
        [20914] = { 129, 34.000 },
        [20923] = { 130, 34.000 },
        [20986] = { 131, 34.000 },
        [20987] = { 132, 34.000 },
        [20998] = { 133, 34.000 },
        [21040] = { 134, 34.000 },
        [21048] = { 135, 34.000 },
        [21050] = { 136, 34.000 },
        [21069] = { 137, 34.000 },
        [21151] = { 138, 34.000 },
        [21153] = { 139, 34.000 },
        [21253] = { 140, 34.000 },
        [21271] = { 141, 34.000 },
        [21315] = { 142, 34.000 },
        [21335] = { 143, 34.000 },
        [21345] = { 144, 34.000 },
        [21451] = { 145, 34.000 },
        [21452] = { 146, 34.000 },
        [21457] = { 147, 34.000 },
        [21462] = { 148, 34.000 },
        [21482] = { 149, 34.000 },
        [21484] = { 150, 34.000 },
        [21487] = { 151, 34.000 },
        [21516] = { 152, 34.000 },
        [21518] = { 153, 34.000 },
        [21521] = { 154, 34.000 },
        [21548] = { 155, 34.000 },
        [21560] = { 156, 34.000 },
        [21697] = { 157, 34.000 },
        [21709] = { 158, 34.000 },
        [21796] = { 159, 34.000 },
        [22120] = { 160, 34.000 },
        [22238] = { 161, 34.000 },
        [22242] = { 162, 34.000 },
        [22280] = { 163, 34.000 },
        [22312] = { 164, 34.000 },
        [22330] = { 165, 34.000 },
        [22343] = { 166, 34.000 },
        [22346] = { 167, 34.000 },
        [22363] = { 168, 34.000 },
        [22402] = { 169, 34.000 },
        [22443] = { 170, 34.000 },
        [22659] = { 171, 34.000 },
        [22791] = { 172, 34.000 },
        [22812] = { 173, 34.000 },
        [22823] = { 174, 34.000 },
        [22825] = { 175, 34.000 },
        [22855] = { 176, 34.000 },
        [22909] = { 177, 34.000 },
        [22987] = { 178, 34.000 },
        [23043] = { 179, 34.000 },
        [23376] = { 180, 34.000 },
        [23384] = { 181, 34.000 },
        [23427] = { 182, 34.000 },
        [23432] = { 183, 34.000 },
        [23433] = { 184, 34.000 },
        [23436] = { 185, 34.000 },
        [23453] = { 186, 34.000 },
        [23456] = { 187, 34.000 },
        [23467] = { 188, 34.000 },
        [23500] = { 189, 34.000 },
        [23545] = { 190, 34.000 },
        [23547] = { 191, 34.000 },
        [23567] = { 192, 34.000 },
        [23576] = { 193, 34.000 },
        [23614] = { 194, 34.000 },
        [23627] = { 195, 34.000 },
        [23665] = { 196, 34.000 },
        [23681] = { 197, 34.000 },
        [23707] = { 198, 34.000 },
        [23736] = { 199, 34.000 },
        [24037] = { 200, 34.000 },
        [24039] = { 201, 34.000 },
        [24050] = { 202, 34.000 },
        [24065] = { 203, 34.000 },
        [24066] = { 204, 34.000 },
        [24120] = { 205, 34.000 },
        [24125] = { 206, 34.000 },
        [24179] = { 207, 34.000 },
        [24182] = { 208, 34.000 },
        [24187] = { 209, 34.000 },
        [24320] = { 210, 34.000 },
        [24377] = { 211, 34.000 },
        [24402] = { 212, 34.000 },
        [24425] = { 213, 34.000 },
        [24453] = { 214, 34.000 },
        [24459] = { 215, 34.000 },
        [24471] = { 216, 34.000 },
        [24515] = { 217, 34.000 },
        [24517] = { 218, 34.000 },
        [24700] = { 219, 34.000 },
        [24863] = { 220, 34.000 },
        [24895] = { 221, 34.000 },
        [25104] = { 222, 34.000 },
        [25110] = { 223, 34.000 },
        [25163] = { 224, 34.000 },
        [25171] = { 225, 34.000 },
        [25198] = { 226, 34.000 },
        [25214] = { 227, 34.000 },
        [25235] = { 228, 34.000 },
        [25302] = { 229, 34.000 },
        [25317] = { 230, 34.000 },
        [25343] = { 231, 34.000 },
        [25423] = { 232, 34.000 },
        [25442] = { 233, 34.000 },
        [25490] = { 234, 34.000 },
        [25506] = { 235, 34.000 },
        [25509] = { 236, 34.000 },
        [25645] = { 237, 34.000 },
        [25773] = { 238, 34.000 },
        [25805] = { 239, 34.000 },
        [25910] = { 240, 34.000 },
        [25918] = { 241, 34.000 },
        [25968] = { 242, 34.000 },
        [26080] = { 243, 34.000 },
        [26085] = { 244, 34.000 },
        [26102] = { 245, 34.000 },
        [26126] = { 246, 34.000 },
        [26143] = { 247, 34.000 },
        [26230] = { 248, 34.000 },
        [26242] = { 249, 34.000 },
        [26262] = { 250, 34.000 },
        [26292] = { 251, 34.000 },
        [26376] = { 252, 34.000 },
        [26377] = { 253, 34.000 },
        [26381] = { 254, 34.000 },
        [26421] = { 255, 34.000 },
        [26426] = { 256, 34.000 },
        [26495] = { 257, 34.000 },
        [26497] = { 258, 34.000 },
        [26522] = { 259, 34.000 },
        [26524] = { 260, 34.000 },
        [26597] = { 261, 34.000 },
        [26641] = { 262, 34.000 },
        [26684] = { 263, 34.000 },
        [26691] = { 264, 34.000 },
        [26723] = { 265, 34.000 },
        [26825] = { 266, 34.000 },
        [26893] = { 267, 34.000 },
        [27454] = { 268, 34.000 },
        [27491] = { 269, 34.000 },
        [27493] = { 270, 34.000 },
        [27597] = { 271, 34.000 },
        [27599] = { 272, 34.000 },
        [27700] = { 273, 34.000 },
        [27728] = { 274, 34.000 },
        [27785] = { 275, 34.000 },
        [27809] = { 276, 34.000 },
        [27827] = { 277, 34.000 },
        [27839] = { 278, 34.000 },
        [27849] = { 279, 34.000 },
        [27861] = { 280, 34.000 },
        [27873] = { 281, 34.000 },
        [27874] = { 282, 34.000 },
        [27934] = { 283, 34.000 },
        [27966] = { 284, 34.000 },
        [27969] = { 285, 34.000 },
        [27975] = { 286, 34.000 },
        [28014] = { 287, 34.000 },
        [28023] = { 288, 34.000 },
        [28165] = { 289, 34.000 },
        [28216] = { 290, 34.000 },
        [28286] = { 291, 34.000 },
        [28369] = { 292, 34.000 },
        [28385] = { 293, 34.000 },
        [28526] = { 294, 34.000 },
        [28779] = { 295, 34.000 },
        [28783] = { 296, 34.000 },
        [28789] = { 297, 34.000 },
        [28843] = { 298, 34.000 },
        [28857] = { 299, 34.000 },
        [28860] = { 300, 34.000 },
        [28902] = { 301, 34.000 },
        [28909] = { 302, 34.000 },
        [29087] = { 303, 34.000 },
        [29190] = { 304, 34.000 },
        [29233] = { 305, 34.000 },
        [29255] = { 306, 34.000 },
        [29392] = { 307, 34.000 },
        [29483] = { 308, 34.000 },
        [29615] = { 309, 34.000 },
        [29645] = { 310, 34.000 },
        [29664] = { 311, 34.000 },
        [29705] = { 312, 34.000 },
        [29748] = { 313, 34.000 },
        [29827] = { 314, 34.000 },
        [29916] = { 315, 34.000 },
        [29980] = { 316, 34.000 },
        [30000] = { 317, 34.000 },
        [30028] = { 318, 34.000 },
        [30041] = { 319, 34.000 },
        [30142] = { 320, 34.000 },
        [30333] = { 321, 34.000 },
        [30334] = { 322, 34.000 },
        [30340] = { 323, 34.000 },
        [30343] = { 324, 34.000 },
        [30382] = { 325, 34.000 },
        [30415] = { 326, 34.000 },
        [30418] = { 327, 34.000 },
        [30446] = { 328, 34.000 },
        [30456] = { 329, 34.000 },
        [30457] = { 330, 34.000 },
        [30475] = { 331, 34.000 },
        [30707] = { 332, 34.000 },
        [30721] = { 333, 34.000 },
        [30722] = { 334, 34.000 },
        [30913] = { 335, 34.000 },
        [31048] = { 336, 34.000 },
        [31085] = { 337, 34.000 },
        [31181] = { 338, 34.000 },
        [31186] = { 339, 34.000 },
        [31283] = { 340, 34.000 },
        [31354] = { 341, 34.000 },
        [31389] = { 342, 34.000 },
        [31454] = { 343, 34.000 },
        [31456] = { 344, 34.000 },
        [31532] = { 345, 34.000 },
        [31548] = { 346, 34.000 },
        [31561] = { 347, 34.000 },
        [31629] = { 348, 34.000 },
        [31661] = { 349, 34.000 },
        [31665] = { 350, 34.000 },
        [31958] = { 351, 34.000 },
        [32034] = { 352, 34.000 },
        [32456] = { 353, 34.000 },
        [32463] = { 354, 34.000 },
        [32466] = { 355, 34.000 },
        [32654] = { 356, 34.000 },
        [32771] = { 357, 34.000 },
        [32819] = { 358, 34.000 },
        [32932] = { 359, 34.000 },
        [32972] = { 360, 34.000 },
        [32982] = { 361, 34.000 },
        [33030] = { 362, 34.000 },
        [33457] = { 363, 34.000 },
        [33639] = { 364, 34.000 },
        [33683] = { 365, 34.000 },
        [33719] = { 366, 34.000 },
        [33804] = { 367, 34.000 },
        [33909] = { 368, 34.000 },
        [34255] = { 369, 34.000 },
        [34425] = { 370, 34.000 },
        [34588] = { 371, 34.000 },
        [34913] = { 372, 34.000 },
        [35013] = { 373, 34.000 },
        [35199] = { 374, 34.000 },
        [35265] = { 375, 34.000 },
        [35266] = { 376, 34.000 },
        [35299] = { 377, 34.000 },
        [35831] = { 378, 34.000 },
        [35832] = { 379, 34.000 },
        [35868] = { 380, 34.000 },
        [35895] = { 381, 34.000 },
        [35930] = { 382, 34.000 },
        [36134] = { 383, 34.000 },
        [36187] = { 384, 34.000 },
        [36208] = { 385, 34.000 },
        [36215] = { 386, 34.000 },
        [36275] = { 387, 34.000 },
        [36305] = { 388, 34.000 },
        [36339] = { 389, 34.000 },
        [36393] = { 390, 34.000 },
        [36710] = { 391, 34.000 },
        [36712] = { 392, 34.000 },
        [36798] = { 393, 34.000 },
        [36807] = { 394, 34.000 },
        [36816] = { 395, 34.000 },
        [36820] = { 396, 34.000 },
        [36824] = { 397, 34.000 },
        [36825] = { 398, 34.000 },
        [36830] = { 399, 34.000 },
        [36865] = { 400, 34.000 },
        [36895] = { 401, 34.000 },
        [36898] = { 402, 34.000 },
        [36930] = { 403, 34.000 },
        [37096] = { 404, 34.000 },
        [37239] = { 405, 34.000 },
        [37266] = { 406, 34.000 },
        [37319] = { 407, 34.000 },
        [37324] = { 408, 34.000 },
        [37327] = { 409, 34.000 },
        [37329] = { 410, 34.000 },
        [38035] = { 411, 34.000 },
        [38050] = { 412, 34.000 },
        [38075] = { 413, 34.000 },
        [38083] = { 414, 34.000 },
        [38107] = { 415, 34.000 },
        [38134] = { 416, 34.000 },
        [38145] = { 417, 34.000 },
        [38182] = { 418, 34.000 },
        [38271] = { 419, 34.000 },
        [38381] = { 420, 34.000 },
        [38388] = { 421, 34.000 },
        [38598] = { 422, 34.000 },
        [38646] = { 423, 34.000 },
        [38656] = { 424, 34.000 },
        [38706] = { 425, 34.000 },
        [38899] = { 426, 34.000 },
        [38901] = { 427, 34.000 },
        [39030] = { 428, 34.000 },
        [39034] = { 429, 34.000 },
        [39046] = { 430, 34.000 },
        [39057] = { 431, 34.000 },
        [39063] = { 432, 34.000 },
        [39118] = { 433, 34.000 },
        [39134] = { 434, 34.000 },
        [39532] = { 435, 34.000 },
        [39547] = { 436, 34.000 },
        [39640] = { 437, 34.000 },
        [40060] = { 438, 34.000 },
        [40100] = { 439, 34.000 },
        [40120] = { 440, 34.000 },
        [40144] = { 441, 34.000 },
        [40482] = { 442, 34.000 },
        [40644] = { 443, 34.000 },
        [40784] = { 444, 34.000 },
        [40863] = { 445, 34.000 },
        [65292] = { 446, 34.000 },
        [65306] = { 447, 34.000 },
    },
    data={
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AFAQPw//CsAfAJAfBUCA8F8HwGDi8OCwPwBgHwExsG8HsMDQ4NCgLwHQIPDvAQBQwO",
        "Hw4KAuAHDwsHAvAFBg4H8AAHCwHQCQ8K8DAKDvBZAgYC8BAKXw4B8AIBDi8KEAMB0AESsA0PB/ABAw4vDgsBwAMC8QoCA/AJAgHAARLwCAIQAU8K",
        "8BALDawNDw3wEAlfDdADDj8MBgHwAAQMHw3gBB8NA8AIDwnwEQQKDA0OTw4MCgXwAQQPAvBXCS8E8A8GBRMCBh8G8AIDTwcA/wIIsAwPBvABBh8O",
        "DR8JwP8OsAUCkAL/AQigCgkFAXAHDwUAAQIBAAUPDEAFDAOQBg0KBwQBcAvfDPAQBQQCEQUfBOACBgovDgfABAsfDggB8AADDQ8OArAIDwjwEATf",
        "CvAAAw8D8FYLPw4B8BQKDwrwAgIEAgAHDwwA/wIIsAsPBvABESAGDwvA/w6gAx8ODAkGA0ACDx49Dg8OTQ4PCKAOLw0JBQEwCQ8OATACDwxACg8I",
        "kApPDAkFATALDwMgAQ8OMAIPDPAWDA8H8AIBBQwfDQNwAQcNHw0HAfADAQ0PC7AIDwjwEAkPDAMBYAIFDg8FwAIvBPAXAy8C8CkJHwcCDg8F8BQG",
        "Dw3wBgEfAQJgCA8JUBGwCw8FIAEMuwkwBQ8LwAIB8AoBAqAFDA1fDAkFAnAFDwrwAgEJCw5PDAgDEAwPCDACDwwwAh8CkAQGCAsNTwwIAwALDwMg",
        "AQ8OMAIPDLABAgHwAxEQCA8K8AUEDR8DYAwfCwXwBwMfBaAHDwjwBQECAXAJDwegBg8LwAIvBPAXAy8C8CgFHwcQCQ8J8BQDHwHwBgwPBHAIDwnw",
        "BAsPBTDPCzAFDwvwKgIEBwkMPw0EUAUPCvAGAQQHCg4vDQcDDw4BIAIPDDAIDwrwAAEFCQwvDgALDwMgAQ8OMAIPDLAE/wYMEAUPDPAHCARwBAkD",
        "8AoJDwqgBw8I8AUGDwtwCQ8HoAEfAbACLwTwFwMvAvAoDQ8LIAYPDPAVHwOwAwwHA1AJDwdwCA8J8AQLDwUwH4AEDwswBQ8L8DADBwoOBVAFDwrw",
        "CwMHCw8LAAkPCCACDwwgAQ4PBPAEAQUJDAALDwMgAQ8OMAIPDLAE/wYMEAMPDvABBw0M+wIMDQTwBQQPDqAHDwjwBQUPC3AJDwewDg8EsAElAfAX",
        "ASUB8CcFHwIgAx+QAQIB8AIBEiANDwWwBy8NCAMgBw8IcAgPCfAECw8FMB+ABA8LMAUPC/A0AVAFDwrwDgEEAAIPDSACDwwgBw8M8AoLDwQgAQ8O",
        "MAIPDLABAgHwAwECEAIf8AEG/wYD8AYODwKQBw8I8AUEDwtwCQ8HgBEACw8H8GQMDwkwAQ8IkAT/BgogCw8HsAQIDD8MBgAFDwpwCA8J8AQLDwUw",
        "H4AEDwswBQ8L8AER8AMR8A0CATAFDwpAEfALCw8EEAIPDCANDwTwCgwPBSABDw4wAw8O8BcfAfAABQ8MYAYPCnAODwPwBg0PBJAHDwjwBQT/BwsA",
        "CQgB8GMEHwJABKAE/wYKIAkPCeABBQkODw4ABA8McAgPCfAECw8FMB+LDA8LMAUPC/ABC/8FCvAAEXARAA3fCMARcBEQBg8IEAIPDBAHDwvgAXAR",
        "ABEwAQ8OMAEDAvAXDg8D8AAFDwxgBg8KcA4PA/AGDA8FkAcPCPAFBA8OfA4PDnwNDwrwZwgPC/ACAQIB8AMBAiAHDwrwAwQJAAMPDXAIDwnwBAsP",
        "BSABzwwwBQ8L8AEKDw5sHw1sDg8J8AAGnw0ADQ49Dg8OPQ4PCMAInwsQAw8NEAIPDAABDg8D4AyPCBIBMAEPDlABAgHgCv4FHwTwAAUPDGAGDwpw",
        "Dg8D8AYLDwWQBw8I8AUEDwtwCQ8HcAUPCvBnDA8GMALwGAYPDPAGAg8OcAgPCfAECw8FMAGwATAFDwvwAQoPB2AMDwNgCA8J8AAFDw0aDQ8LGg8N",
        "YAUPCvAEBw8NGg4PCwoLDwsgCAQQAg8MEAQI8AALDwsKDQ8MCgwPBwn/AQXgCv8HBfAABQ8Oaw0PDnsfA/AGCw8FkAcPCPAFBA8LcAkPB3AFDwrw",
        "ZgEfAiAEDgjwFwQPDfAGAQ8OEAFACA8JQAHQCw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAEBg8HEAsPAQABDwtgAg8M8AQK",
        "DwIACA8EAAUPBwgsKwwfSxwNBeAJDwnwBBHwAAX/BgPwBgsPBpAIDwnwBQQPC3AJDwdwBQ8K8GYFDw0gBx8OAfAWAx/QEWAfEB9OD04fAsALDwXw",
        "BgUPC/ABCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw1gBQ8K8AQGDwcQCw8BAAEPCwADDk0fTQnQCg8CAAgPBAAFDwcAAwIwAQ8O8AgJDwmgAfAKBQ8M",
        "YAYPCnAODwPgEUAMDweQCA8JQAIB0AQPC3AJDwdwBQ8K8GYIDwoAAQofDQPwAQHwBQIfAcALnwEA7wLADP8KC/ABCg8HYAwPA2AIDwnwAAQPCRAJ",
        "DwMQDw1gBQ8K8AQGDwcQCw8BAAEPCwACzwnQCg8CAAgPBAAFDwcEDgwBIAEPDvAICQ8JkAUfDQgB8AYFDwxgBg8KcA4PA+ALDw0KBwMAAwQCkAID",
        "AgADBwsODwnQBA8OfA4PDnwNDwrwZgoPBwUOHwkB8AIM/wgDwAgPDi0ODw4NDgIAAgEwCA8JMAEC0AsN/AkL8AEKDw1sDg98Dg8J8AAEDwkQCQ8D",
        "EA8NAAUdLA0PDjwNDNAGDwcQCw8BAAEPCwABDw2ABg8J0AoPAgAIDwQABQ8HAQ0PCSABDw7wCAkPCWAECQAJPwjwBgUPDGAGDwpwDg8D0ANfDgsG",
        "AZACBgoOTw4CwAT/BwrwZgwPDR8MA/AECR+9Dh8OPQ4PBcAHDwogBQ8LkAgPCfAxCv8FCfAABJ8NAAXPDNAGnwsAAQ8NgAYPCdAKjwcAAg4PAxAB",
        "Dw4wARLwAQkPCTADCA0fBwIAAQgPDfAGBg8ObA0PDnwfA/AAAgQGCQw/CwYBMAEGDD8NCgYEAuAEDwtwCQ8HcAUPCvBmDh8NBfAGBg8NwA4PBfAE",
        "BQ8LIAMPDJAIDwnwCBHwABHwBQoPB2AMDwNgCA8J8AAEDw0aDQ8LGg8NAAQPCiAFDwogAw8M0AYPDBoODyoPCwABDw2ABg8J0AoPGg0PCwoMDwcQ",
        "Bs8M8AEJDwkQCg4/CwUgAR8B8AUH/wYE8AUBBAkOHw4HEQgOLwsGAvAEBA8LcAkPB3AFDwrwZQEvCvAHAx/ACw8I8AQEDw0gAg8OkAgPCfAIBP8C",
        "BfAFCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAMDw6MDQvwAQkPCRAG",
        "Dw0JBQFQDQ8E8AURcAYPCoACAfAJBAofHh8LBgHwBwQPC3AJDwdwBQ8K8CwBJgHwJAIPDg0PCfAGAR8CsAgPDPAEAg8OMB8BgAgPCfAIBA8O2w4P",
        "BfACBgMACg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAFDw3wDAkPCSAB",
        "kAsPBfAPBg8K8BYEPwXwCAMABA8LcAkPB3AFDwrwLAMvAvAkAw8NAg4PB/AGDg8EsAUPDvAEAR8BIA0PAoAIDwnwCAMPDdALDwXwAQUfBQoPB2AM",
        "DwNgCA8J4AUGDwkQCQ8DEA8NAAQPCiAFDwogAw8LwAYHDwcQCw8BAAEPCwACH40ODwnABwoPAgAIDwQABQ8HMA0PAzACCAXwBAkPCdALDxkNDwwD",
        "sAECAaAGDwqwAQIB8AYEDg8LDA8OBPAHDQwGDwtwCQ8HcAUPCvAsAy8C8CQDDw0ABB8E8AUMDwawAh8D8AQODwIgDA8EgAgPCfAIAw8N0AsPBfAB",
        "AgsfDg8ObR99Dg8J0AUvDRsNDysPDQAEDwogBQ8KIAMPC7AHLw0bDg8rDwsAA88KsAsvGw0PDAsMDwcQAwkEARACEAMPDgLwAwr/Bw6wA/8OBfAF",
        "BR8JEAkfBfAFAw4vDn0ODw59Dg8K8CwDLwLwJAQPDBAIDw4B8AQKDwjADQ8G8AQMDwQgCg8GEAMBQAgPCUABAvABAw8N0AsPBfADB/8HCuAMrw4A",
        "BM8LsAENrwwQAZARArAErwgQCA8HIAsOAgAJDwrwAwsOPR9tDi8JBAIACg8FoAMOHUwNDw5sDR9cHQ4F8AQFHwcwBx8E8AUBCP8IDPBlBQ8LIAwP",
        "C/AECA8LwAoPCvAECw8FIAkPBwAB/wAN8AEE/wIF8AQEDg8JcAcPDQFQEeABDg8EIAwPAwARAAQPDisNDw4rDA8LwAMPDgIQAR4BABHwDQcPDCAN",
        "DwIAEQABDg8CEAEPDhABDg8E8AgNDwdABh8JAjAFDwnwBAQPDGAEDwzwDQIODwdQCQ8OAvAGAw0PDgNgBR8GYAEC8GUFDwsgAx8G8AMHDw7ABw8N",
        "8AQKDwcgBw8JAAEfzg8N8AEEDRy7LAXwBQMODwlwCA8M8AgFDwwgBA8KMAQPCiAFDwogAw8L0AcPCyAGDwggAeARsAwPBhAFDwowBw8KIAYPCSAG",
        "DwzwCAcPDgEgCg8NBFACDgXwBAQPDGAEDwzwDQwPC3AMDwvwBwEKHwZgBB8G8G0GDwwwCg4F8AMDFwGwBB8B8AMJDgggBQ8KEAHgAfArBA4PB3AL",
        "DwnwCAoPBiANDwMgBA8KIAUPCiADDwvgDA8EEAEeARAJD94PBbADDw0gDQ8CEAEODwIgDQ8CIAEODwTAAYACBQIgCw8NAmABAvAFBA8MYAQPDPAM",
        "Bw8OAnADHwbwCAcfBmAFHwTwWwLwAAYPDTACAfAUAR8E8AkEDwyQAQsH8DIFHwRgAg4PBfAHAw8NIAYPCSAEDwogBQ8KIAMPC+AEDwwgCA8HEAn/",
        "AAXACg8GEAcPCRABFiAGDwpACA8LwA0ODRwLGhkIFwYFCw8OBAIR8AUEDl0ffR9dDgXACw5NHw6dDg8OTQ4P8AIGHwZgBw8OA/BZAv8DDfAbDA8I",
        "8AESAUACDw6AAgwfA/ABDQ79CR4L8AMIDw59Dg8OAvAHCm8BEAQPCiAFDwogAw8M8AAMXw4QEUACHwMwAQIBwANvAQAHCQcGBQMBBAJAAg8LAbAN",
        "/wYeHRwHwAT/CgXAC/8N8AMGH30fDgLwWAL/Aw7wBw8O/QIODwzwAQyfAWAEDg8OA/ACDf8MC/AEDK8MAfAHBB87CSAEDw4sDQ8OPA8M8AAGDw4r",
        "DAeACg8L8AYMDw0bDAkAAQ5fDgwJBgMgAtACERIDFBUGFwsfGgsMHQ5fCMARQAQPDGAEDwxQEcACAaABDg8HoAEC8AQJrw0C8FgBBAPyAAMF8Af/",
        "BwLwAAyfA0ABCB8MAfADAgGgCQ8NAaABAvAEAx8FYBHwCQ0PBGAGzw3wAAEODwKwAx8D8AYHDwpAAhYHCAkLDU8OCwgFAvAJAQ4PCjAFDA0BAAES",
        "BAPwBAUPDGAEDwzwEgoPDfASAQ4PC3AB8IUEEvEDAgHwAAIBcBFADA8OB/ARBh8F8BMJDw4B8BEIDwlgEaAR8AEKDwewCw8K8AcCHwGwAQMGCAsO",
        "PwPwCAoPDgEAAggNHwsD8AoGDw1gBQ8N8BEFHwXwEwYfBvDGAwoC8BIDDAnwFAIfBvARBAsH8BcGCwawAwwC8AgMCgLwAgMIDgbwCAILDgkQAR0I",
        "AvAMBAkIYAQZ8BEEDQrwFQoGAfD/8AQDAfCaASAB8D4R8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/wwQEUAfAWARQB8FMD8Agh8CURcBHw//A/Ah8F8AENDh8eCwLAAh8F8AENDi8OCwLwCgMdAqACAfANAQsPB/AHCg8LMAIXATAGBwQABQ4f",
        "DgngDAoHBAGgHwFgDA8E8AEGDArwAAoMBvABAgQC8AIR8AwDCQPgAwSwAcAIA7AFAvAEBAIgCgcBsAEIsAUHApACCwWwAQnwAgcMCDACCwWwAQoB",
        "kAEMAfAJAwwIsAEfBPAAAm8KwAEfBPAAAm8LwAcOCgUBcAIfAXABBgwPCfAMAw0fB/AHCA8KMAMfQAsPBgAJTwXAAk8NCQYDYA4PeQ4PA/ABBg8M",
        "8AANDwfwAQkPB1AJDQZQBA0/DQbgDA4fDQkgAQwfDQYBoAUeAZAFDYAKCwMFHwoCgAMPDQHwAw0OAwAHHw4IAYABDA8HkAENHwoDYAEMHw0GgAEM",
        "DwjwAQcPCDALHw0GgAEMDwqQDQ8IMAUE8AICDh8FsB8E8AAECQYEAwQKDw3QHwTwAAMHBQQTCQ8NsAMOLw4IAlACH2ACCk8D8AoIHw0D8AgIDwkw",
        "Ag8OQAoPBQADAhELDwfAAQUGDg8OPw4KBwMgDq8D8AEF/wQG8AEIDwdQCg8GUAdvBMACXwYQAgcLLw0GgAYfDgSAAR8FcAwPAwcMHw4FYAIODw0C",
        "8AIHDw4CAAQJDh8NBWACDQ8OBZACCQ4vCQFAAQUKLwwDUAINHwbwAQYPCCABBgsvCwJQAgwPDgSQCA8OARAGHwXwAQkvC7AfA/AGBQ8N0B8DMAsP",
        "BuAFDw3AAgYKDi8KAjABH0ACCi8OCgYB8AkDDB8MAfAJBw8JMAEPDkAKDwVACQ8H8AANDwABBg8eLwcQDg8BYAwPA/ABBR/9AB8F8AEHnwVQFgMB",
        "AAIMDwrAAgUDAgELDwhAAgcOHwsBQAEJHw0CoAoPCnAMDwMQBAwfCEACDQ8NAvACAg4PBzABBg0fCUAFDg8NA9AECx8OBmABCA4fBTAEDg8NA7AK",
        "AjAGDwhQAggODw4FMAQODw0CoAEODwgQAgwfB6AIARABHwYODwGgHwNwAR4fDQhgBQ8N0B8DMAoPBuAFDw3wAQUMHw4HIAEfMAcvDAXwCwEJTwsC",
        "8AgHDwkwAQ8OQAoPBUAJDwfwAA0PEAMPCwACBgoGEA4PAWAMDwPwAQUPDPAADQ8F8AEHDw1cDg8FsAQPDvACCA8JYAEIHwwBIAMNHwoBsAMPDnAM",
        "DwMwCB8GIAINDw4C8AMKDwxwCB8KEAEJHwwB8AEDCx8JcAEKHwYAAQkfCwGwCQ8OBCAGDwcwASACCx8FEAcfCwHABw8OIAEKHwaABw8MAQAGDw4A",
        "Cg8DoB8DcANfBVAFDw3QHwMwCQ8IgwQDMAUPDfADBAsfDAIAAR8QAgwfCwTwCwEIDg8OBwEGDh8I8AcHDwkwAQ8OQAoPBUAJDwfwAA0PEAMPC2AO",
        "DwFgDA8D8AEFDwzwAA0PBfABBw8HUAoPBbABHwLwAQgPCYADDQ8MEAgfDgbgDQ8CEAMHBhAMDwNABh8DAAMODw0C8AMFHwOABR8HAAsfB/AFBx8K",
        "gAgfAwcfB9ADDA8OAxAGDwcgAw4FMAkfAwcfB+ABHwQwCR8GYAIODwoQCg8JAAgPBqAfAxAHAjADBAIRCw8IUAUPDdAfAzAJvwgwBQ8N8AUEDQ8O",
        "BAEfAAMODw0E8A0FDw4IASABCB8MA/AFBw8JMAEPDkAKDwVACQ8H8AANDxADDwtAAQAOD3gODwPwAQUPDPAADQ8F8AEHDwdQCg8FABGQDA8E8AEI",
        "DwmQAg4PBwALDwsC8AAKDwYQBQ8MEAsPA1AKDwoDDg8MAfADAg4fCJAGDw4CAwwD8AcEDg8IgAsPDAAJA/AAAQoPDgIABg8HEAMODwpACw8LAQsD",
        "8AELDwhACR8EUAsPDgEQDQ8FAAYPB6AfAwAJDw4HcAgPCFAFDw3QHwMwCQ8NfA4PBzAFDw3wBgEJDw4EDw4EDg8I8BAFAWADDA8OBfAEBw8JMAEP",
        "DkAKDwVACQ8H8AAODxADDw05Aw8LvwgLCOAFDwzwAA0PBfABBw8HUAoPBQAHDwoDcAoPB/ABCA8JQAMGBSAHDw4AAQUQBQYEwAcPCRAEDwsQCw8D",
        "UAIfAhsB8AQMDwwfA5AMDwfwCwQfBHACHwPwBAkPDQEGDwcABA4PClACHwPwAwcPC1AKDw4CMAYfBRACHwIABAmwHwMAAwsfDANQBw8IUAUPDdAf",
        "AzAJDwZwCg8HMAUPDcADEXAHDw4vDgVwEQPgAhHQAQofB/ADBw8JMAEPDkAKDwVACQ8H8AAfAQADTw4HDR8OBwFAAwkOHw3gBR/+AB8F8AEHDw1b",
        "Dg8FAA0vCwVQCA8I8AEIDwlACA8MIAEODwMwDA8IwAQPCxAEDwsQCw8DAAUcIA0PBgEQBg0M8AAJDw4BCA8MQAoNBxAHDwwgBB0BsAJAIQcPDTAK",
        "DgcQDA8HEAIfA+ALDwkFDxcfCCAJDAYQDA8HEAEdA8AEH1ABDA8MIAMODwkgBA8O8AAfAyAFDR8GQAcPCFAFDw3QHwMwCQ8GcAoPBjAFDw3A/w4B",
        "0Ar/BQnwAgcPCTABDw5ACg8FQAkPCOABHwEAAw8LIAEQAwkODw4GEAIKHw4JBPAABf8EBfABB58FAAEECS8NBTAGDwrwAQgPCUAHDwswDA8GMAsP",
        "B8ACDw0QAw8LEAsPAwAEDw0gCg8IIAUPDOAHHwMAAQ0PBzAKDwcQAw8OIAMfsAMNBzAFDw4ADQ8GIAoPBhAIDwoQAR8C4AEMDwgPDg8OBDAKDwYQ",
        "CA8KIB8CwAEfAlACDg8IAAEMDw0BIAYPDPAAHwMwAQofCTAHDwhQBQ8N0B8DMAkPBnAKDwYwBQ8NwA8dnA0frB0PAZADCwUBCQ2sDmwNBBABBNAI",
        "/wgI8AQDDwtwAQcODwwIHwwF8AMFDwzwAA0PBfABBw8HUAoPBTABBw4fCwIQBQ8L8AEIDwlABg8KMAoPCDAKDwfQDw4QAw8LEAsPAwAEDwwgCA8J",
        "IAUPDOAFDwYgBB8CIAkPBhABHwEQAg8OsAUPDgIgBA8NAAYPDSAJDwYQBg8MIB8B8AACHh8LAkAJDwYQBg8LIB8C0A0PBWAGHwMJDw4CMAgPC/AA",
        "HwNQBg4PCwEQBw8IUAUPDdAfAzAJDwZwCg8GMAUPDfAKAR/wCQsfDgoEgAELDgJgAgcMHwLACCxbDg8NiywI4AIJKAkPDSgHUAELHw4E8AUFDwzw",
        "AA0PBfABBw8HUAoPBVABCC8IAAQPDfABCA8JQAYPCjAJDwgwCg8H0A4PAQADDwsQCw8DAAMPDCAIDwogBA8M8AACQAoPCiAJDwYgHwIQAg8OwAsP",
        "CiADDwwQDQ8EEAkPBRAFDwwgHwHwAQcfCWAJDwUQBQ8MIA4PAdALDwdwCg8OHwVACQ8J8AAfA2ADDg8LAQAHDwhQBQ8N0B8DMAkPBnAKDwYwBQ8N",
        "8AoBH/AJBgoOLwwFUAQNDw4EQAULPw4I8AcGDwzwDAOfCwQOBSADDg8ODwjwBQUPDPAADQ8F8AEHDwdQCg8FcAILDwsAAw8O8AEIDwlABg8KMAkP",
        "CDAKDwfQDQ8CAAMPCxALDwMAAw8MIAcPCiAEDwvwBgMfAxAJDwYgHwIQAg8OwAIODwIQAw8MEAkPCRAJDwUQBA8MIB8BoAYODTwfDTwNDgQJDwUQ",
        "BA8MIA4PAdAJDwlwAQ4fCFAKDwjwAB8DcAINDwoABw8IUAUPDdAfAzAJvwYwBQ8N8AEKix+rDAbgAwgOHw0GEAIKHwsCIAEHDS8LBgPwCgsPB/AL",
        "Ag8MUAMPCwcfCAADHgQCDA8K8AQFDwzwAA0PBfABBw8HUAoPBZAGCAACH/ABCA8JQAYPCjAIDwkwCg8H0AwPAgADDwsQCw8DAAMPDCAHDwogBA8L",
        "8AcLDwoQCQ8GIA4PAhACDw7QCA8JEAMPDBAFDw4QCQ8FEAQPDCAfAaAG7wQJDwUQBA8MIA4PAdAHDwpwAg0fAVALDwfwAB8DgAIODxcPCFAFDw3Q",
        "HwMwCQ8NfA4PBjAFDw3wAQ3/BwfwAgULHw0EAh4GIAEIDh8MBgHgAQ7NH80OwAIPDFADDwsAAw0PCh4DIAsPCvADBh/+AB8G8AEHDw1cDg8FwAIf",
        "8AEIDwlABg8KMAgPCTAKDwfQDA8DAAMPCxALDwMAAw8MIAcPCiAEDwvAAgFwAx8CAAkPBiAODwIQAg8O0AIPDhADDwwQAR8EAAkPBRAEDwwgHwGg",
        "EUAGDwdAAgEJDwUQBA8MIA4PAdAGDwtgAQwvBVAMDwbwAB8DkAQfCw8IUAUPDdAfAzAJDwZwCg8GMAUPDfABDA8EYAgPB5AR8AQDCx8KAwEgBQ4f",
        "CgPwAgH/DsACDwxQAw8LEAELDw4CMAELDwrwAgb/BAbwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsPAwADDwwgBw8KIAQP",
        "C8ALvwkACQ8GIA4PAhACDw7gDA8FAAMPDCAMDwgACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B0AUPDGALDw4IDwxQDA8G8AAfAxABcAgvCCAR",
        "AAUPDdAfAzAJDwZwCg8GMAUPDfABDA8EYAgPB/ASBQ0PDQQAAQofCQLwBQMCAfAJAQPAAg8OWQoPCyABDJ8E8AEh8AAh8AERcAFwAw4PAxABHwLw",
        "AAgPCUAGDwowCA8JMAoPB9ALDwQAAw8LEAsPAwADDwwgBw8KIAQPC8ALDo0ODQMACQ8GIA4PAhACDw7gBw8IAAMPDCAFBgEACQ8FEAQPDCAfAfAC",
        "Bg8HYAkPBRAEDwwgDg8B0AQPDVAKDw4DAQ4PBEANDwXwAB8DEA3/AQsABQ8N0B8DMAkPBnAKDwYwBQ8N8AEMDwRgCA8HcAEC8AMRMAEJHwkNDwwE",
        "UAHwDQQJCPALA58MMAIODwlICQbwOwIODwswHwLwAAgPCUAGDwowCQ8JMAoPB9ALDwQAAw8LEAsPAwADDwwgBw8KIAQPC/AMCQ8GIA4PAhACDw7g",
        "AgMQAw8MYAkPBRAEDw0gHwGwAQ08DQ8NPA0CAAkPBRAEDwwgDg8B0AMPDkAJHwUQCQ8JQA0PBfAAHwMQDf8BCwAFDw3QHwMwCQ8GcAoPBjAFDw3w",
        "AQz/BQvwAwZfCQUOHwgDbwnwBARnAAYPDQACCFcE8AIBgAFABw8K8AUCAfAKAQKgAw69CjACDQ8LATAfAvAACA8JQAYPCjAJDwowCg8H0AoPBAAD",
        "DwsQCw8DAAMPDCAHDwogBA8L8AUJAUAJDwYgHwMQAg8O8AMDDwxgCQ8FEAUPDSAfAcDPAgAJDwUQBQ8NIA4PAdADDw4wCR8GIAMPDkANDwXwAB8D",
        "EAKQBw8IMAEABQ8N0B8DMAkPBnAKDwYwBQ8N8AEMDwtqDQ8MegsJ4AYNCQAECEcFAAUPCwABCEcIBQAIDQewAwUDAAhfDAAFDwwABG8HAAMFAvAB",
        "ATARAAYMCxACBTAR8AD/DgKQA88LIAMNDwsBQB8D8AAIDwlABg8KMAkMCTAKDwfQCg8EAAMPCxALDwMAAw8MIAgPCyAEDwvAAVAIDwtACQ8GEAEf",
        "BBACDw6wBw1MDQ8OTA0BCQ8FEAYPDiAfAcAPDiAGDwcgDA8CAAkPBRAFDw0gDg8B0AIfIAkfBkAODwQwDQ8E8AAfA8AIDwhQBQ8N0B8DMAoffh8H",
        "MAUPDfABDA8EYAgPB/AJBg8LkAQPC6AJDwewBw8JAAFQAQAFDwwQAVABAAsPBvAAA18KAAcPCwADbwXwAB9uL14ffh8CkAECAQARIAwPARARAAQO",
        "DwoBUB8D8AAIDwlABg8KoAoPB9AKDwQAAw8LEAsPAwADDwwgBgoIIAQPC7AECwEwAx8FQAkPBhABGQMQAg8OsAjvAQkPBRADFiAfAcAPDiAGDwcg",
        "DA8CAAkPBRAFGiAODwHQAh8QCR8HUAkPCTANDwTwAB8EwAgPCFAFDw3QHwQwCr8HMAUPDcAHARAMDwRgCA8H8AkFDwsAAwg3CAYABA8LAAEIRwgF",
        "AAkPBrAGDwkABFcGAAQPCwACZwQACw8FsAYOCgABFiUGBAAGDwsAARY1BgIACQ4HsAFwDg8FUA0PBnAB4AYOBhAHDwcQBQ4EAg4JcB8D8AAIDwlA",
        "Bg8KoAoPB9AKDwQAAw8LEAsPAwADDwyABA8LsAwPDAEQAg0PCSACAQAJDwZwAg8OsBEABw8HEAoPAzABAAkPBXAfAcAPDiAGDwcgDA8CAAkPBXAO",
        "DwHQAh8QBg8HYAUPDTANDwTgAR8EwAgPCVAFDw3AAR8EMAGgETAFDw2wBw8NAgAMDwtqDQ8MegsJ4AQPCwAGXwoABA8LAAJvCQAJDwawBg8JAAhf",
        "DAAEDwsABG8HAAsPBLAGDwsQAUABAAUPCxABQBEACg8G8AQEDw4BUAYPDfAICg8FEAEPDRAKDw0RgB8D8AAIDwlABg8OrA4PB9AKDwQAAw8LEAsP",
        "AwADDwyABA8MsAMNDwwRDA8MASAcAQkPBnACDw7gBw8HEAoPA1AJDwVwHwHADw4gBg8HIAwPAgAJDwVwDg8B0AEfIAJwAR8CIA0PBOACHwUgAYAG",
        "CQZQBQ8NwAIfBfAGBQ8NsAQODw4CC/8FC+AEDwsAEUABAAQPCxABUAEACQ8GsAYPCQABUAEABA8LEAFQAQALDwSwBQ8LAANfCgAFDwsAA28FAAoP",
        "BvAECA8KcA0PBfAGAQ4PASALDwQAAQ0PB5AfA/AACA8JQAfvCNAKDwQAAw8LEAsPAwAEzwzAAg0PDAIcASAJDw4BCb8O4AcPBxAKDwNQCb8BwB8r",
        "DA8NKw4PAgAJvwLQAR/ADQ8GIA0PBOABFQIQBQ4F8AEFDw3AAhgDEAMMA/ABBQ8NwAMODw0MDwRgCA8HcAEC4AQPC5AEDwugCQ8GsAYPCZAEDwug",
        "Cw8FsAQPCwABFiUGBAAFDwsAARY1BgIACg8G8AQODwVwBw8L8AYGDwowBg8JEAUPDgGAHwPwAAgPCUARIAQPDlAh0AoPBAADDwsQCw8DAAQNLA0f",
        "XAvQAQ0PChEgBR8EAAkNLB8NTA3gBw8HEAoPA1AILA0PDlwCwM8CAAkNHA0PDkwNAtABHwGwCg8KIA0PBPAEAQ0PC/ABBQ8N8AMMDwzwAQUPDdAC",
        "DS8EYAgPB/AJBf8MBrAG/wwFsAQPC5AFDwugCg8G8AMGDw2AAh8C8AUGDQQwAw8NIAzPA/AACA8JoA0PBPAGCg8EAAMPCxALDwNQAQ4PA/AFAg4P",
        "ByADHwVgDA8G8AUHDwcQCg9NB0ADDw4B8AMPDiAGDwcgDA8CQAQPDvAFAR8BsAcJBCANDwTwBAkPDgLwAQUPDfACCA8OAvABBQ8N4AIOHwRgCA8H",
        "kBHABQyrDA8OuwwHsAcMqwwPDrsMBbAF/wwG0AIBIAwPCJALDwggAQLQEXAFIQAGzwSgATAIDwmgCA8J8AYKDwQAAw8LEAsPA2AJDwnwBgUfAwAC",
        "Dg8HcAYPDPAFBw8HEApfCFALDwfwAw8OIAYPByAMDwJQDQ8F8AQCHwHwAg0PBfADBB8FEAIB0AUPDfABBB8GEAIB0AUPDfAABP8IBfAKBA8L8BcE",
        "DwvwCgQJqAoPDbgJBcAC/wrQCL8JAAEfAoARoAcfHi8eHwVQBA8O8AYKDwQAAw8LEAwPA2AEDw7wBwoPDAEMDwmAAR8C8AQHDwcQCg8DIBFQBw8M",
        "8AMPDiAGDwcgDA8CUAgPCvAEAh8B8AINDwXwAgIODwkgC/8BDvAAAg4PCSAL/wEO8AEHHwxrDB8MWxwNBfAAAgFwBA8LkBHwCwQPC/AXBQ8L8AsC",
        "Dx59Dh8OfR4P0AgdLA4PDhwdCRALDwfwBgevBgJAAR8DYAECsAoPBAAEDwsQDA8DEUABHwNAEeABDg8ODwswAlAMDwdAEcAIDwgQCg8DQAIBMAQf",
        "ASABErAPDiAGDwcgDA8CETAEHwEwEcAD/wcG8AEBDA8MMAv/AuABDA8MMAv/AvACCg8KYAUPDPAKAv8IBfAABA4NfA0PDowNDgTwAAEMiwwPDpsM",
        "A/ALCA8OAZAB8AMCHwRgBw8L8AYBAoABAv8CCLALDwQABA8LEAwPAwX/AAfwAAcfC0D/AAfABQcFEAsPA0AN3wewzwIK3wnABP8HB/ABCg8NAjAC",
        "EcARAuAKDw0CMAIRwBEC8AIBDg8GQAENDwTwCgIODfwEDQ4F8AAE/wgE8AAC/wgD8AoFHwTwDwoPC3AEDw7wEgEPDt0ODwiwDA8FAAIHBhANDwQF",
        "Dg2sHQ4H8AENDwZADg2sHQ4H8AILDwNADB2MHQ4HoAENHGssAgodnA0OCcABAgHwAwECAfABAQoD8BcBCgPwGwYPDgIwBA4K8DUBAgHwBAECAfAB",
        "AvAGAgHwCgUOCPAPAQ0PAnACDQoC8DEFBgNQBQYC8BMGCQPwGAoMBPC+AQUCYAHwlAHwEgLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wMQQFA/DQAfBQBg0HcBPwGgge8J0h8AYBBFANDwdgAwwNHg0J8AoDGpADGvACAfAAAwnwHQkO",
        "CfAJAgPQBPAHGwYBwAgM8A8CHQLwCgUB8BEFDwhwDA8BHr0eDPAIBw8O8AoEAwLwCAEDBKABDAv6CgsMAaATAgHwBgECAwLwAQgDsAxPCwPwAwgP",
        "CwMwDA8GYAZfBvAAAQ0HUAQfkAUPDvACDAoC0A0PCfAFAw0GQAECAbAKDwnwAAEHYAkPDAcCgAEKDwTwAAoHIAMvDgcBkAkfBvAAAmASMAEfAfAJ",
        "BR8LBwPgBA0JsAUPDXwODwD/AAygBAkCkAYPDaAEDAaw/w4BkAH/DgGgCf8MCfAABB8LA4ABbw4B8AEBDi8JARALDwZgAwQCEAsPCPAACR8NBTAD",
        "H5AFDw3wAQUvCAGgBw8OAvAFCh8NBiAF/wAI8AAHDw0FQAw/DAcCQAEMHw3gBB8NBRACBwwfDQRgAQsfCfABDQwEMAEfAjAfAQAKDg8OCgHwAgdP",
        "DgoGAoABCi8GoASvDgACAUAIDwZAAQKQAQ0fCQFwBg8NgAQMHw4CoP8OAaACAaACDw2wAQKwCf8MCfAACD8JAWABBQMBAAEEHwbwAgc/DgUACw8G",
        "AAGQCA8J8AAHPwwEEALfDfABAQ4vDgaAAx8G8AYFPw0EAAX/AAfwAAovDAQgAh8LDi8MBBACDR8LAuAFPwsCIAQMHwdAAw0PDgXwAQUvCwMgHwEw",
        "HxAOPwfwAw4PCwoOPw0GUAQOHw4IAaAEDwhwDA5wCA8G8AECCQ4fDgdgBg8NYAILLw0HAaACAaAEDw2wAQLQEYACDw2QEdASAZAGDwwwAQJAARLw",
        "AQ0PDh8OBcAJDwrwAgQPDQYOHwMLDwYADASABw8J8AABHwgOHwoBAt8N8AILDwkLHw0DUAENDwzwCA4PCQ4fCgIBwAoPB/ABDg8OHwoCEB8CAAQJ",
        "Dg8HAAENHwfwAgsPCw4fCDAIHwYgBx8MAvADDT8IAQAfATAfAAEDAQAIDwnwAwwPBxACBgoODwtACC8JAcAEDwhwDA5wCA8G8AMBBw4fDANABg8N",
        "UAcOHwwF8AsEDw3wDAb/CArwBQULBSAGDwwgBQ8M8AkMDwUGDh8GsAUPDvACBA8MAAEJDwMLDwYHDwyABw8J8AEfEgofBQIfkAUPDPACCw8GAAUN",
        "DwZQCy8E8AcODwMBCR8D0AoPB/ABDg8ECC8DAB8CMAUEAAsfBfADCw8GAQkfAjAGHxIMHwjwBQsPBgsfCQAODwEwH0AGDwnwAwsPB1AEBjAKHwwD",
        "4AQPCHAMDnAIDwbwBQEILwcwBg8NMAIMHwwF8A0EDw3wDAUKiQoPDpkKB/AFDA8IIAYPDCABDg8G8AgMDwUAAQkPB7ACHwLwAQQPDCAEAgsPBgIO",
        "DwZwBw8J8AEfAhAEDQUCH5AFDwzwAgsPBhABCAVACQ8OCw8OAvAGDg8DEAMNAtAKDwfwAQ4PAwACCg8DAB8CUAgfBfAECw8GEAQNAQMMCxAJDwoG",
        "Dw0EARwB8AILDwMABA0JAA4PATAfQAYPCfADCw8HkAELHwnwAQQPCHAMDiACMAgPBjABAvABAgofCiAGDw0gAw4fB/APBA8N8BcCDw3wEAMfAiAG",
        "DwwwBQ8OAvAHDA8FIBTADg8E8AEEDwxACw8GAAYPDgEwARAHDwnwAR8CIAESH5AFDwzwAgsPBoAJDw4DAQ0PDPAGDg8D8AMKDwfwAQ4PAyAFAgAf",
        "AkACHwfwBQsPBiABAAMPDRABHwEGAQABHwHwAgsPAyADAA4PATAfQAYPCfADCw8HkAsfB/ACBA8Neh4QAs8K8AMFDg8MAQAGDwwQBR8MAvAFAgGA",
        "BA8NkAEC8AIZaAkPDngJCvAGCg8KMAYPDEALDwnwBwwPBfACDA8G8AEEDwxACw8GEAwPCTANBwAHDwnwAR8CQAIfkAUPDPACCw8GcAcfBBADDg8H",
        "8AUODwPwAwoPB/ABDg8DUB8CQAsPDPAGCw8GQAMPDSALDwQwH/ADCw8DQA4PATAfQAYPCfADCw8HgAkfBvADBK8OAAUCDRwbDQ8NGywJ8AQCDA8M",
        "AQUPDAAFHwfwBgH/CgHwAQ3/BA7wBQMfAzAGDwxABB8C8AYMDwWwAUAKDwjwAQQPDEALDwYQBA8OARAEHwEHDwnwAR8CQAIfkAUPDPACCw8GcAEK",
        "BDAGHwLwBA4PA0ABAgGgCg8H8AEODwNQHwIwAi8KAfAECw8GQAIPDSAIDwcwH/ADCw8DQA4PATAfQAYPCfADCw8HcAUfB/AEBA8IcAwOCg8EQAgP",
        "BvALAQoPCwUPCwQPDgTwBwH/CgHwAQ0PAlACDw1wDw7wBQwPCkAGDwxQDQ8K8AYMDwWwCQsDIAgPCvABBA8MQAsPBiALDwcQCg8KAAcPCfABHwJA",
        "Ah+QBQ8M8AILDwbwAAsPC/AEDg8DQAfvB/ABDg8DUB8CMAkPCw4PDQPwAwsPBkABDw0gBg8JMA4P8AMLDwNADg8BMB9ABg8J8AMLDwdgAQ4PCvAF",
        "BA8IcAwOBg8NQAgPBvANCw8NDw0eA/AJAZAEDw2gAfACDA8CUAIPDXAPDvAFBQsCQAYPDFAGCALwBgwPBaABDg8HIAcPC/ABBA8MQAsPBiAFDw0A",
        "Ah8DAAcPCfABHwJAAh+QBQ8M8AILDwbwAAIfBvADDg8DQAfvB/ABDg8DUB8CIAEODwIDDQ8OBPACCw8GQAEPDSAEDwowDg/wAwsPA0AODwEwH0AG",
        "DwnwAwsPB2AKDwwB8AUEDwgGAVAMDgAKDwYwCA8G8AIRgAEMPwSQEfAJBA8N8A4M/wQO8AEBAgGABg8MkAECAcACASAMDwUQAQIBUAcPDgEgBQ8N",
        "wAIBEAQPDBABAgELDwYwDQ8ECQ8LEAcPCbACASAfAhABAgECH5AFDwywAQ8OLR8OHQ4PCbAIDw4BwAIBIA4PAwABEgARsAoPB7ACASAODwMQAQIB",
        "AB8CIAQPCxABCh8GsAcPDh0ODw4NHg8AAQ8NIAMPCzAOD9ACASALDwMQAQIA/wAJ8AMLDwdQBB8D8AYEDwoPCFAMDgACDw48Dg8NPA0OAqAJ/wwJ",
        "8AkEDw3wDgwPCFcIDw53Dw7wAQP/CgSwAr8GQAEODwgwBA8NsAKvAwsPBjAIDwsODwMQBw8JoAK/BQIfkAUPDbABvwkAAZABDg8IsAK/4AoPB6AC",
        "vwcAHwIgCQ8GMAofAqAHrwABDw0gAg8MMA4PwAOvCwENXB9cDQnwAwsPB1AMDwnwBwQPCAwOAQABDC8OEArfAqAJ/wwJ4AIBcAQPDYABAvADDA8C",
        "UAIPDXAPDvABA/8KBLACDw4tHw4tDgZABw8OATADDw6wAg8OLR8tDgMLDwYwAi8KIAcPCaACDw4tHz0OBQLfDcACASALDwYgIR+eLwKgAg49Hz0O",
        "4AoPB6ACDw4tHz0OBwAfAiANDwNACwWwESALDwYgAgABDw0gAg8MMA4PwAMPHh0fDg0eC3Af8AsLDwdABA8OAfAHBA8IBQ8EAAQPCwkeEAQPCiAI",
        "DwZAAbARoAYPDbABAuAL/wYL8AMNDwlYCQ8OeA8O8AEBApAGDwygEfACDA8FgAEODwdAAh/wAQQPDEALDwZACh8CIAcPCfABHwJAA98O8AILDwZA",
        "Ad8H8AIODwPwAwoPB/ABDg8DUB8CEAEfQBHwAgsPBkABDw0gAg8MMA4P8AMLDwOwH/AEAgFADA8HQAsPCJABArAEDwgBDwgABA8EAAwOIA4PARAI",
        "DwbwDwYPDUAC8AcKDw5tDh99Dg8K8AMN/wXwDQYPDPAPDA8FgAoPDFABHwHwAAQPDEALDwZACw8MMAcPCfABHwJQATAJDwhQAvACCw8GUAIBoALw",
        "Aw4PA0ACAbAKDwfwAQ4PA1DfCPACCw8GQAEPDSACDwwwDg/wAwsPA1ABQB9AEbAC/w4CoAQPCAANCgAEDwQADA4gCgwCEAkPB/AIAwRABw8OMAkP",
        "BvAGCg8IYAQPDXAIDwrwAwHwBAHwDQYPDPAPDA8FcAQfBFABHwLwAAQPDEALDwYwBS8BIAcPCfABHwKgCQ8I8AkLDwbQBgXwBw4PA0D/AAfwAQ4P",
        "A1AfDYwODwjwAgsPBkABDw0gAw8NMA4P8AMLDwNAAt8HsAIfTi/+Ah8CoAQPCAALDAAEDwQADA4QETADBAIwEfACCQ8JMAETMAYPDgHwBQoPCGAE",
        "Dw1wCA8K4AIB8AoBArAEA6AGDwywBgXwAQwPBUACAQAGDghwHwLwAAQPDEALDwYgAQ0PDg8FIAcPCfABHwKgCQ8I8AkLDwbAAg4PBPAGDg8DQP8A",
        "CPABDg8DUB8CgAkPB/ACCw8GQAEPDSACFzAOD/ADCw8DQAEfmw0PBsABUAsPB/ADAbAEDwgACQ4ABA8EAAwOEA3PCPABAQ4PBUAGDQUwCw8J8AUK",
        "DwhgBA8NcAgPCtAB/w4BkAEODwkBEAECATAGDwxAAQIgBQ0PDMAREAwPBRARBA4KEAIBcB8DwBEABA8MEBEACw8GIAkPCwcPCSAHDwnAERAfAhAR",
        "YAkPCPAFBw4dHw4dDgwABwJQDA8MQAkBsBIQDg8DAAECAQACQAEfAkASwBEQDg8DEBEQHwKACQ8H4A8ODQ4PDg0eAwACDw2QDg/gAQIQCw8DAAEC",
        "EAEPDpAJDwbwBAsPB/AQBA8IAAkPAAQPBAAMDhAMDwyLDQ8I8AEHDw1QCw8HMAMfBPAECg8IYAQPDXAIDwrQAQz6DAwBkAUOHw4HAAP/AAECCy8O",
        "BLAJjwkEHwagDg8EwAl/CgALDwYQBA8OAgQPDCAHDwnACY8LYAkPCPAFB48MBQ8NAjAKDw4CMAsPCLAJjwRgAR8C8AQJjwkQHwKACQ8HwAIAjwMA",
        "At/gB38OIA8OkAkPBvAECw8HIAHwDAQPCAAIDwAEDwQADA4QDA8DgAcPCPAAAQ0PB0ABHwJACQ8M8AQKD44fjg8K8CoFDR8MBg7dDwgvDQYBsAQI",
        "jQkACB8CkA4PBLAECH0JAAsPBgACDg8GEB8BEAcPCbAECI0LYAkPCPAEBxFwAQQODw4CEAkPDgMgAQsfDAGQBAl9DgQgCAoDAAEfAgADCwXgBQiN",
        "CBAfAoAJDwfADQUBYAEQAw5NH00OAcAXHUwdIA8OkAkPBvAECw8HEAEODAXwCgUPCAAIDwAEDwQADA4QCw8DgAcPB/AABw8OAUAIDwtQAh8F8AMK",
        "/wYK8AIEKPcAKAXwAgYOHwfAAgwfDQbQBQ8GsAwPCpANDwSgBQ8GkAsPBgALDwogDA8DEAcPCaAFDwbwAQkPCFABEpAGDwmgAw0PDRIeBCABDB8J",
        "oAUPBsAMDwYAAR8CAAUPDNAIDwewH50ODwewBg8OAfAAAw8N8AMGDwaw3wbwBAsPBxAJLw0G8AgFvxALDwOABw8H4AEODwZAAQ4PBGAKDwzwAwoP",
        "CGAEDw1wCA8K8AIH/wYH8AMBCh8KAZAEDg8OB/AACh8DoAMfA4ANDwWgCh8DgAsPBgELDQEgCA8GEAcPCaAKHwPwAAmfCJAIHwSgAg0PDQEDBCAB",
        "DB8GsAofA6ABHwIAAR8CEA0PBMAHHwSg3wewAQ4PCrABAhADDw0gA+AIDw4CoB+bDQ8G8AQLDwcgBAovDQbwBgUbCg0PGw8LCgsMAQALzwfgAgsM",
        "UAgPDHAEHwTwAgoPCGAEDw1wCA8K8AIGDwjwAggPB/AFBQ4PDAJwBx8LAvABAQ0PDLAKzwWgAQ0PDIALDwYQAjAGDwkQBw8JoAENDwzwAAmfCKAL",
        "Dw2wAg4PCkAKDw4EwAENDwygBg8MEAEfAhAGDwvQCw8NoB8CgAkPB8AFHwOgBg4FAAMPDRALDwPgDA8LoA8OkAkPBvAECw8HQAEGDR8MBPAICA8B",
        "BA8EQAsPC4oNDwfwAQFQBQwEgA0PCvACCg8IYAQPDXAIDwrwAgYPCPACCA8H8AYCDQ8OA0ABCx8H8AQCDg8FYBEQAs8GsAMODwVAAQIBCw8GYAQP",
        "DBAHDwmwAg4PBWABAlAJDwhgEaABDg8HYAECIAQfBiAHHwTgAg4PBVABAhAKDwcQAR8CEAEODwLAAQ4PBmACAQAfAoAJDwfQCg8KUAECIAwPBQAD",
        "Dw0QCQ8M4AIODwVQAQIQDw6QCQ8G8AQLDwdgAQcOHwkB8AYIDwEEDwRACw8DgAcPB9AICQgXBhUDAgGgBgcB8AIKDwhgBA8NcAgPCvACBv8GB/AH",
        "AQsPDgMgAQsPDgTwBgefByAKDwmAEcAHjwQLDwZgAw8NEAcPCcAHnwtQCQ8I8AUFnwwwCA8OAgAFHwXwAQefAAEfARABHwIgCQ8I0AafBwAfAoAJ",
        "DwfQAp8QBA8NEAMPDRABDQ8G4AaPDQABDw6QCQ8G8AQLDweAAQofDQTwBQgPAQQPBEALDwOABw8HwAKvDg0LCQcFAvAJCg8IYAQPDXAIDwrwAgYP",
        "C/cCCw8H8AgBCw8OAhALDw0C8AcBDh9eDwcgBA8O8AkNHz4fBAsPBmABAiAHDwnAAQ4fXg8LUAkPCPAGDR9eDwxADA8KAw4PBvACAQ4fTh8ABw8K",
        "IAEfAiAEDw3gDR9uBgAfAoAJDwfgCR9OHxAMDwYQAw8NIAQPDQHgDQ8OPR4NAAHfBvAEDA8HoAUOHwjgAQIBEAgPAQQPBAABAgEADA8DgAcPCMAF",
        "ORoLDA0Ojw0KBgPwBAr/BgrwAgYPCPACBw8H8AkBDA8NAgkPDgLwCQcPDbANDwXwCAcPDEABAAsPBrAHDwnQBw8NYAFQCQ8I8AYFDw5gAUADHw4P",
        "CPAEBw8NUAEACw8EIAEfAjAODALQBQ8OAXAfnQ4PCOACHwJAAQAHDwwgAw8NMAsPB+AGDw1wAg0cGw4PDCssBvAEDA8HsAILHwXQBc8IAAzPCPAI",
        "AQIEBggKDA5PDgsE8AEL/wYL8AIH/wYH8AoBDQ8ODw4D8AsODwWgCQ8K8AgBHwNQC/8ACeAODwXACg8I8AcNDwbACR8K8AYODwVwBDABHwIwAvAB",
        "Dg8GYAHfCPAACg8IUAENDwMgAw8NMAMPDfAADQ8EwAkPCPALDA8I0AoG4AUOHWwdDggACw2cHQjwEAIFCAwfDPACAgHwBAEC8AIFCfgECQXwCwMv",
        "BfAMCg8LoAUfAfAICw8KUAwP3g8K4AoPC8ALDwnwBwgPDcABDg8G8AYKDwvAAh8D8AYJDwxwArAR8AAFDw4BUAEEMAQPDkAFAfAABw8LwAQPDfAL",
        "Dg8J8FICBwHwYAYPDgLwDAUKBqABBwPwCQYMCPAXBQoGwAkLCPAHAwgF0AYF8AcFCgbAAhkD8AYECATwFwEJBgGwBBzwBwMKBtAMCgHw4wUB8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wmQET8DUDHAIgA/DeAfDtHQNgAR0CEAYf",
        "AfAEAggHsAEXAWACF/ADAx8BEAUPCIADDA4PDgjwDWHwAQELBHAECAsMDR5vHh0cBaAKBXAECAoMDR5fPh0MA5ABCwJwBQgLDQ5/Li0MsAsEYAEF",
        "CAoMDR5fLh0cAqAMBmABBQkLDA0uXy4dDAKgCwNgAQQICwwNHm8eHRwBoAoDYAEECAsMDR5vHh0cAaAKBHAECAoMDQ5/Hh0cAqALA2ABBQgLDA0O",
        "fx4dHAGQAQsCYAEFCAsMDR5vHh0cA8AODwNgAR8CEAQPDvAFAQ8NcAcNBBAfAWAFDw3wAwIfIAofBXAKTwagCwRgAQUJCw0Ovx4NBJAIDw4CQAUN",
        "/wQKkAcfBEAGDv8ECJALDw0CQAgO/wQEkAgPDgNABw7/BAaQBx8DQAcO/wQGkAgPDQFABw7/BAWQCA8NAUAHDv8EBZAHDw4CQAUO/wQGkAgPDQFA",
        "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",
        "DwcQCw8EEAMIEg8NoAsPBbAODxAIDwYFDA8IEAcPDTAGDwlADQ8DoAwPAQADDwsFCg8IAAEKDw0BEA4PAQABDg8MAcACEbAODwKQAQLwAAsPBxAB",
        "BwAGDw2aCw8N8AIEDw4QAgwEEB8BgB8B8AADDwwQBQQABQ8LAAkCMAoPBTAX8AEEDw3QDg8E8AEEDwwwBQ8KEAMNDw4EIAQPDTAHHwjgBw8MAQwN",
        "AUAHDwtACQ8M8AQMDwZABw8KUAgPCfAEBg8NCQ8KQB8D8AoLDwgPDAEMDwNQBL8E4AsPCQEODwgwDg8E8AoHDwcQCw8EQAIPDaAGAsAODxAIDwYQ",
        "BAUQAQ4PAyAGDwlACQSwDA8BAAMPCxACBCAJDwsQDg8BAAsPCwHQDP8MDvAACw8HQAYPCpADDw3wAgQPDjABEN8B8AADDwxABQ8LBw8NASAKDwUg",
        "Ag4PA/AABA8N0A4PBPABAg8OMAUPCiABCx8EEAMPDCACDg8KwBURHwEAAgQFAiAHDwswAQ4PBPAECw8GQAQPDFAIDwnwBAEOHw0BQB8D8AoHHw4C",
        "AAwPA1AHDwwCMAECBAwPCuAEDw4KDwpADg8E8AoHDwcQCw8EQAIPDUAGDg8ODAbgDg8QCA8GYAkPCCAGDwnwAwwPAQADDwtwCQ8IAA0PAQcPC/AA",
        "DA/OH64PDvAACw8HQAYPCpADDw3wAgQPDmAfnB8B8AADDwxABQ8LAg0PCiAKDwUgCg8L8AEEDw3QDg8E8AEBHwEgBQ8KQAgPDgMABA8LIAoPDNAO",
        "DwQADA8FEAsPByAHDwswBg8M8AULDwZAAg8OUAgPCfAFCh8FUB8DcBHwAAUfBxAMDwNQBw8JcAQPDfAADB8OAUAODwTwCgcPBxALDwRAAg8NQApP",
        "BdAODxAIDwZgBA8MIAYPCTADBcAMDwEAAw8LgAsPAw0PAg4NAfAAAdAODwKgAvAACw8HQAYPDasPDfACBA8OEAIwHwGAHwHwAAMPDEAFDwsAAg0P",
        "BhAKDwUQBQ8OArAECgIQBA8N0A4PBBABBwXADg8CIAUPClAIDw4CBA8LEAQfAtANDwMACA8HEAoPBiAHDwswDA8G8AULDwZAAh8BQAgPCfAFBR9g",
        "vwXwAAIPDiAMDwNQBw8JcAEf8AAHHwZQDg8EkAHgBw8HEAsPBEACDw1ABAIRCw8J0A4PEAgPBiAJBxABHwEQBg8JIAIeArAMDwEAAw8LgAIOCwwP",
        "CQ8D8BAODwLwDAsPB0AG3w3wAgQPDgADDwsEEB8BgB8B8AADDwxABQ8LEAMPDgEACg8FAAIODwWwAQ0PDggBBA8N0A4PBAAHDg8NwA0PAyAFDwpg",
        "CA8MBg8KEAsPCOANDwMABw8JEAoPBiAHDwsgAg8OAfAACwcCEAsPBtAIDwkQAwcLAeABHwNQvwXwAR8gDA89DgwABw8JgB8C4AIfAlAOvwzgBw8H",
        "EAsPBEACDw2ABQ8M0A4PEAgPBhABDg8LAgAMDwMQBg8JEAINDw0CsAwPAQADDwuQBj8J8BEODwLwDAsPB0AGDwqQAw8N8AIEDw4ACC8LAx8BgB8B",
        "8AADDwxABQ8LIAcPCQAKDwUACw8IwAEIDh8NCR/eHwgNLw0DsAwPDi0ODwoACgZACg8ODwgAAw8OAeANDwMABQ8LEAoPBiAHDwsgBg8K8AAGLwsF",
        "Cw8M2w0PCgYMLwfwAA0PB1AfA3AR8AEODwEQDF8MAAcPCYAODwLwAAwPBlAOvwzgBw8HEAsPDh0ODQACDw1QARACDw7QDg8QCA8GEAIJHw4FCg8F",
        "EAYPCQACDQ8NAsAMDwEAAw8ODQ4PBQIBQAwfDgEwARLwCg4PAvAMCw8HQAYPCpADDw3wAgQPDhABBw4/nR8B8AADDwxABQ8LMAsPAgoPBQgPC/AA",
        "AQcO/wcLBNALbwoGHwsBIAENHwUACQ8H8AANDwMABA8LEAoPBiAHDwsgCg8H8AACBgoO/wgNCQYC8AALDwpQHwLwCw0PAhAMDwMgEQAHDwmADQoB",
        "8AAIDwpQDg8EgBHgBw8IEAtPDQACjwMQHwHADg8QCE8SCh8NDwcQBg8JAw4PDAHQDA8CAANPBQ7/AQnQAaAODwJQEQLwAwsPB0AGDwqQAw8N8AIE",
        "Dw4wAQgO3wLwAAMPDBABEAUPCzACDxkPCg8NAfADBx8OBLAFDh8LBPAACw8FIAUPCgAGDg8OAyACDg8DAB4B8AANDwMABA8MEAoPBiAHDwsgDQ8D",
        "8AQDCA4PDASwBQ0PDQcC8AQIDw1QHwLwCw0PAxAMDwNQBw8JgALwAgYPDVAODwTwCggPCRALDwQQAQIAAh9MDg8CEA0PA8AODxAIDw4NHgIQBQ4f",
        "CRAGDw0ODwoB4A0PAwADDwsQES1MHw08HQ4J0Av/BwLwAgsPB0AG3w7wAgQPDlACCx8IcBHwAQMPDAABTwxACA8KHw4C8AUDDR8GkAgfDgXwAgoP",
        "BSAFDwoQAQofBSAfAAUPCfABDQ8DAAMPDBAKDwYRAAcPCyAPDjABAgHwAQYNDwmAAQsPDQXwBwMEAkABHwPwCx0DEAwPA1AHDwnwDAMfAkAODwTw",
        "CggOCRALDwRAAg8MQAwPAhALDwTAHwEACA8GYAILDwkQBi8H8AEODwMAAw8LsA4PAfAFAf8IAvACCw8HQAYsixwN8AIEDw5wBg4PDALwCQMPDAAB",
        "Hh0ODEABHh8E8AcBCR8IYAELHwoB8AMKDwUgBQ8KMAYfBgADHwYKDwTwAQ0PAwADDwwQCg8GCf8ABpACDAtKCx8Meg4fWgsMAfAIAh8E8BAMDwNQ",
        "Bw8J8AwBDQkCQA4PBPAPCw8EQAIPDEAMDwIQCg8GsAEeAgAIDwZwBA8KEAYPDgPwAhIBAAMPC7AODwLwBgQNDwlwDg8CYAEC8AMLDwfwFwQPDoAC",
        "DA8NAvAEERADDw3QCB8H8AoHHwpAAQwPDgbwBQoPBiAFDwpABR8FCD8O8AINDwMAAw8MEAoPBgkPDi+OHwaQAv8OAaASAZABFQKQARKwAVAMDwMw",
        "AQAHDwnwFQ4PBPAPCw8EQAIPDEAMDwIQCA8H8AEIDwZwBA8LEAYPCfAHAw8LUAJAHwMABgvwBAQPDgFgDg8C8AwLDwcQAgHwARECkBEgBA8OoAkP",
        "DgNwAZAITw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzwAg0PAwADDwwQCg8GIAcPC5ARoAIBYAYPB1AMDwFgAQOwC/8M",
        "C7APXh9ODwEHDwlwEfABAYAODwRwAfAGCw8EQAIPDEAMDwIQCA8I8AEIDwZAEQAEDwsQBg8JAATwBQMPC1ALDQIgERAMDwfwBAwPCGAODwLwBwVf",
        "CBAL/wQLkAZvEJ4vbg8LkAhPDnAG3wzwBgYfCBALDw0C8AcJDwYgBQ8KAAQDMAUfCgACDQ8K8AENDwMAAw8MEAoPBiAHDwvwEAYPB1AMDwHwBQv/",
        "DAuw7wEIrwXwAQ0fbh9uLwHwAAk8Dg8NDB0iDwxADA8CEAcPCcACARAIDwYAASAFDgUDDwsQBg8JBg8I8AACARADDwsAERABDw4BIBgBAAMPDgHw",
        "AwUPDgFQDg8C8AcFXwkQCg0cSwwPDlscDQqQBm8BAA7/BAuQESABAnARQAoPBTABAvAHBh8HCQ8NAvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AAN",
        "DwMAAw8MEAoPBiAHDwsgAfAGAQs6DA8MWg4PSgsC4AIBoAQPDbABArACAUAfASABAgAJHm0fBPABDP8F8AEMnwQOBh9NHwIQBg8KwI8EEAkPBgMP",
        "CxAGDwkDHwPgjwgQBg8KMA0PARAIDwnwBA0PBlAfA/AHAQIBEAESoAEPDfAEETABAhACYA4PAgAHDw4CMAEC8AcCMAILBAAKDwUBCQvwAAUNBHAJ",
        "Lw4DgAcMAcAJbwoCCx8NAwAHDwswAQwPC+ANDwMAAw8MEAoPBiAHDwsQCA4D8AUC/wYC8AwEDw3wER8B8AANDwTwAQsPBvAAAx/wAQwPBFAODwwP",
        "Do8DEAUPCsAOD0wODwQQDg8CAw8LEAYPCQAIDwvgDg8MOw0PCBAMDwQgAw8LIAEODwLwAwcPDUABHwTwGgEPDfAWDg8CEAoPDPAMAQ8JIAYPCgAK",
        "DwUADg8D0AIOHwkBUAEMHwaABx8IwAkPByAFDwoQAwwPDggPDgJAAQ0PCtANDwMAAw8MEAoPBiAHDwsAAg0PDgPwBQEwBg8HUAwPATAB8A0EDw3w",
        "ER8B8AANDwTwAQsPBvAAAx/wAQsPBFAODwMfCGABIAUPC8ANDwEwCg8EAAQPDAADDwsQBg8JAAEODwTQDQ8BMAcPBwAFDwwwCQ8GMAcPCvADAQ4P",
        "BTABFQLwEwEMWw8OWwwI8A4ODwIgDA8I8AsHDw0gCw8GAAoPBQAIDwngBA0fDQJQAg4PCXAHHwrQCQ8HIAUPCjAILwVgAw4PCMANDwMAAw8MEAoP",
        "BiAHDwsQAgwPDQLwAxEwBg8HUAwPATAR8AwEDw3wER8B8AANDwTwAQsPBvAAAx/wAQsPBFAODwEHDw4BkAUPC8ANDwEwCg8DAAoPBwADDwsQBg8J",
        "EAcPC9ANDwEwBw8HAAsPBCABHgEwAR8C8AMIDwzwGwH/AAnwDg4PAiADHwPwBQIwDQ8FEAEfAQAKDwUAAR8B8AAIHw4EUAUGcAkfCeAJDwcgBQ8K",
        "QAQODwdwBgwDwA0PAwAEDw0QCg8GIAcPCyABDQ8M8AAECQYJ/wYYCgPgAgFwBA8NgAEC8AACATAfASARoA0PBPABCw8G8AADH/ABCw8EUA4PAQAN",
        "DwiQBA8MwA0PATAKDwMCHwEAAw8LEAYPCRABDg8DwA0PATAHDwcQAzAIDwdQCg8JsBFAAh8E8AER8AMLBSABQAEPDVAR8AQJBnAODwIwBw8M8AQF",
        "DgUQBg8NIAYPCxAKDwUQCg8G8AEEDh8F0AofB/AACQ8HIAUPClADDg8G8AcNDwMABQ8NEAoPBiAHDwswAg4PCeAGDwoHSgwPDFoOD0oLBgwPBNAC",
        "/wcN8AAMvwigDQ8E8AELDwbwAAMf8AELDwRQDg8BAAQPDgGABA8MwA0PATAKDwMIDwoQAw8LEAYPCSAJDwnADQ8BMAcPB2ABBQFQBA8JsAcvPi/u",
        "LwjwAgoPDgJwAQ8N8AsHHwQADA49Hy0ODwULDwjwAgIODwsAAQ0PBiANDwUQCg8FEAUPC/ACAgwfBKABCx8F8AEJDwcgBQ8KYAQfA/AGDQ8DAAIW",
        "EAoPBiAHDwtABB8F0AUPClAHDwhQDQ8CUAwPBNAC/wcN8AAMDj0fPQ4IoA0PBPABCw8G8AADH/ABCw8EUA4PARAMzwzADQ8BMAoPAwkPAxADDwsQ",
        "Bg8JIAMPDsANDwEwBw8HAAcPDgwLCQcFAmACwAf/DAjwAQkfCQAGDGsPDnsM8AEHHwsBAAy/BQMfA/AAAQwPDQEACA8MIAUPDSAKDwUQAR8B8AIB",
        "DQ8OAoABDA8OBPACCQ8HIAUPCgACAUAHDw1gAQLADQ8DUAoPBiAHDwtQCQ8OAcAFDwpQAgQDUBQBUAwPBOABgAQPDZAB8AYfAVADAXANDwTwAQsP",
        "BvAAAx/wAQwPBFAODwEQBh+dDgzADQ8BMAoPBAACIAQPCxAGDwkwBwHADQ8BMAcPCAAMDm8OCwgE8AESAVAMDwngARLwAAofCRAH/wIO8AAJHwsB",
        "EAFADg8CIAEQCA8M8AALDw4DAAMfBCALDwcgCg8FIAwPBfADAQ0PDXACDQ8NAvADCQ8HIAUPCgAL/wEOwA0PA1AKDwYgBw8LUAEODwnABv8MBPAJ",
        "BA8N8BEfAVAOrwTwAQz/BfABDA9tHwEgDg8E8AgNDwEwCg8EQAQPDBAGDwrwAw4PTQ4PCDABAgQHCQw/DgoFAfAGBR8B8A8BDB8JIBFQAg8NYAEC",
        "0AELHwoBgA4PAlABDg8G0AofBBADDAowAQgBIAoPBiAFA/AFAx8IUAQODwsB8AQKbwsACw8OzS7ADZ8GIAcPC2AGDwvABhybDB8MmxwF8AkEDw7w",
        "ER8BUA4Pjg8F8AEM/wUB8AANnwIgCQ8K8AgOfwRABA8MEAYPCvADjwmgAwgMLwzwBgEODwjwDwQfB7ACDw3wBwEMDwigDg8DYAgG4AQNBEABkAsP",
        "B/ALCA8JUAsPCfAGCw49HgwAAfABAcCdDgYgCQ8NcATwCwoPC/AXBQ8O8BABHwFQAfANAgHwAwLwAQIBcAIwBR8B8AcOHTwdBUAFDw0QBw8L8AMC",
        "AVAR0AIJDgPwBwoPDvAQFMADH/AIAQSgAR8E8BsFBwPwCwEEYAEF8EADFfATAx4C8BcEGQHwDwIcAvBKAg8KAvAWBAkIEAUJB/AdAfAIBgoGAfAf",
        "EfDkAQPwmgHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8PAB8H0B8GwHDAcC8AYDCA0E",
        "8A0FLQwJAvA4BKAB8AILCgcD8AUFBvACBMADCfAxCAcGBRQTAgHwABsB0AMcAQABwAcNHgwG8AUJCwcD8AIBBcABGQLwBAMZ0AUPCwYB4EHwCggC",
        "8BAFMAIDAgADAoAGDAnwAQEOLwsF8AIFDC8K8A0ITw0B8AMIDQ4PDgwFEAwH0AELBvAGAQoPBGAKDi8NBtAFPw4JA/AABAwfBOABCQ8DoAEODwlQ",
        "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",
        "AgwPDQLwAQ4PEw4F8AEFDw3wAgYHBjADHwUDH0AXBvAEBB8FAAEODwkwAh8ECQ8H8AMFDw0cDQ8NHA0PGO8F0AIODwpACA8JCg8GEAQfCPAFBA8N",
        "QAcPDggBYAMPDfACAgsPDQIDH2AGDwkACw8F8AMFDwtQHwEQDg8NfB8C0AkOnQ4frQ4L0AQPCQABHxAMD1gPCxAGLwLwBQ4PAgADCgRgAh8B8AUI",
        "DwhgAw8McAcPCfABAg8OcAwPA4AMDwXwBwUNDwwDAAcPDEABDA8H8AEODwQNHwjwAAUPDfACDA8LQAsPCwMfQAwPCvAFCg8NAAoPDQECExAIDwoJ",
        "DwcQEwLQBK8IEUAFDwkwAQIB4AQfBTACDw4PDjAFHwTwAQIBAAEfAkAFAYACDw4gAQLgCQ8NBQ8OYAEPDgEPDPAEBQ8LUB8BEAwPBHAODwLwCgQP",
        "DfAJCRwPDhsfAQAMD1AOCxAKDwsPCfAFDg8CoAIfAfAFCA8NawwPDnsNDwrwAQIPDnAICgOADA8F0AGAAQkPDgcODwNQAQMgAdAODwMBCh8HYAgN",
        "Di8uDw3wAgsPCkAEHwUfATALDwnwBQIfCR8DAAkPDRACHwsPBxAODwfQBA8KEAQPCBAGDwgCCgcwBQ8J8AcIDw1ADB8IQAgPDQHwAP8ODPAABy8L",
        "cAwPCQ8H8AQFDwtQHwEQCw8GcA4PArABCQSgAh+wAgOgCn8DAAwPUA4LEA4PAg8O4AEOPR89DgdQAh8B8AUJ/wYK8AEBDw4gCQqJGjAMDwXQDx6N",
        "T50eD9AODwMQCB8DQASfDfACCg8JUA4PBxoBMAsPCfAGCi8HEAgPCyANDwcFAxANDwbQAw8LEAQPCBAGDwgEDw4CIAUPCfAIDQ8HMAgfA1ANDwjw",
        "AAwbCg0PDpoLWh8LChsK8AEIHwlwCC8D8AQFDwtQHwEQCg8HcA4PArAJHw0HAXABHwGABAsPDQGQEUALDwMADH8LAAIPDQALDwXgvwdQAh8B8AIa",
        "BQIBcAQPDIAR0AMJAAEPDiALrw4wDA8F0P8O0A4PAyAKDwxABQ8NATABBw8N8AIKDwlQDA8GYAoPCfAGAx8LIAcPCyAIDwcwDA8G0AMPCxAEDwgQ",
        "Bg8IAAoPCCAFDwnwCAYNBzAGHwFQBQkC8AQFDwxwAQoMUA0PA/AGDA8GcAYfDvAFBZ8BEAkPCHAODwKwAwgNHw4HEAsNPB88HRAECy8MBfABCw8E",
        "AAwPGAkPDBgHAAUPCgAFDwrgHyAODwIQBw8GUAIfAfABAy8OCgRgBQ8N8AkMDwkBDw4gCw8BEAYPBiAPDTAMDwXQAgGgAQsPCqABAtAODwMgAQ4P",
        "BDAFDwtQBQ8N8AIKDwlQCg8IYAoPCfAGCB8HIAcPCyAGDwkwDA8G0AIPCxAEDwgQBg8IAAIfLQ4PDi0eBrABFgGABR+QARYB8AACHwFAAQcODwwC",
        "QA0PBOABCgMgAR8CAAIBQAQfCkABAgPABQ8OWx8BEAi/AuADCh8NBQ2/DgEKHw4IAvADCg8FAAwPEAIPCTAHDwcAAQ8O4A4PIA4PAhAHDwZQAh8B",
        "8AECBgkNLw0HATACBQTwCQYfBg8OIAsPARAGDwYgDw0wDA8F8AoBCw8MAfALDg8DMAgPCTAFDwtQBQ8N8AIKDwlQCA8JYAoPCfAFBS8MIAcPCyAE",
        "DwwwDA8G0AIPDhsMDw0bDQ8IEAq/BrABHwGABA8OkAIfAfABDg8DMAcODw4GYAwPBeALHwoCAAYPDRD/AwGwBQ8LUB8BEAgPDnwfAvABAwofDAGg",
        "BQ4PDggB8AAIPA4PBQAMDxACDwkwCQ8FEAwPBNAODyAODwIQBw8GUAIfAfAFAgcMHw4JBwlaCQgHA/AEBS8OIAsPARAGDwYgDw0wDA8F8AUJDgoQ",
        "Ag0MAfAMDg8DMAMPDjAFDwtQBQ8N8AIKDwlQCA8KYAoPCfAEAw4PCh8BEAcPCyADDw0wDA8G0AKvCBAGDwkQBQ8JMBHAHwGABQ8OkAIfwAMLARAM",
        "DwYwBQ0HAXALDwbgAggODw4HDA8GEA8dPA0fDUwdDwGwBQ8LUB8BEAcPCXAODwLwAgENHw0DgAgvDgXwAQlfBQAMDxACDwkQAgALDwMQCA8I0A4P",
        "IA4PAhAHDwZQAh8B8AgCCA7PCTAC4AYfDiALDwoZCw8MKQ8NMAwPBfAFCA8JIBHwDQ4PA0AODwMgBQ8LUAUPDfACCg8JUAcPC2AKDwnwAwENDwoA",
        "Dg8FEAcPCyADDw4wDA8G0AIPDBAEDwgQBg8IEAEPDhAGDwrwAx8BgAIWkAIfsAEODw0CAAkPDfsADg8G8AEBCS8OAZAfAkAB4AUPC1AfARAHDwlw",
        "Dg8C8AECDQ8LCQ8OBGAJDw4VDg8H8AAIDwUQCQ8FAAyPAAwPARAGDwzQDg8gDg8CEAcPBlACHwHwAwELBzAFPwkBEBECBh8CEAENCuAIDw4BEAuv",
        "DTAMDwXQGQMwCA8JAAMP3Q4I4A4PA0AMDwUgBQ8LUAUPDfACCg8JUAcPC2AKDwnwAgEMDwwBAAsPCBAHDwsgAw8OMAwPBtACDwwQBA8IEAYPCCAN",
        "CwEABw8L8AMfAfAGAh/AAw0PDQEI/wQI8AMEHw4EkB8CMAkNAdAFDwtQHwEQBw8JcA4PAvAABA0PCxAGHwVACQ8OAxADDg8H4AgPBRAJDwUACXoL",
        "AA0PARACBwHQDg8gDg8CEAcPBlACHwHwAwUfBSAFDwoFDQ8OB0AJDwYQCQ8NAeAMDwoQCw8BEAYPBiAPDTAMDwXAAS8MBgEABw8JAAP/AAjgDg8D",
        "QAkPByAFDwtQBQ8N8AIKDwlQBw8LYAoPCfABAQwPDQEQBw8LEAcPCyADDw4wDA8G0AIPDBAEDwgQBg8IAANABgsJ8AP/DNACDQ8LEfACEfADCA8O",
        "HwaAHwIgCR8F0AUPC1AfARAHDwlwDg8C4AcfCTAFHwMgCC8JIAMeAdAIDwUQCQ8FsA4P8AQODyAODwIQBw8GUAIfAfAEBQ8OAhAFDwoQBg4PDAMg",
        "Bg4FAAYfA/AAAh8EAAsPARAGDwYgDw0DDh0fDg0OC5ABBgoNHw4ICQ8JEAFABA8LUBHg/wkO8AIJDwlQBw8LYAoPCfABCw8OAyAEDw0QBw8LIAMP",
        "DjAMDwbAAQMPDBAEDwgQBg8IAw8KAfAIAf8MAdACDQ8I8BcGHwMHHwdwHwMAAQsfBeAGnwEQB78D4AIMBlAHDw0BAAQPDQMMDwogAwHgCA8FEAkP",
        "BbAPDkABA8AODyAODwIQBw8GUAIfAfAFBw8LEAUPCiABCh8HEBEABB8F8AIIDw0ACw8BEAYPBiAPDQN/C9ADCA4vCXAEDwvwBgH/CvACCQ8JUAcP",
        "C2AKDwnwAQoOAzACHxAHDwsgAx8wDA8GsAIMCw8OHA0PDhwNDwgJHw0CEAQvDgsC4AHwCgLwAAIf/AUNDgPQCB8GEAYfBVABHwMBDQ8OBPAABg18",
        "DQIQCA6dDgTwAQgNXB8IAQ0OAwABDA8L8AMJDwUQCv8HAbAODyAODwIQBw8GUAIfAfACAgUEAAwPBQAFDwowAgUODwoBEAQODwcDBgSwAiABDgcB",
        "Da8OAAFQEfAAAQYNDwlwBA8L8AcCAVAGDwogBQ8LYAEC8AIJDwlQBw8MYAoPCfACAlAfAgAHDwsgAx8wDA8GsAXPCQAFDQ8NAQAHDAsNHwrwBgID",
        "AmABEvAJB/8IA9AFDgcwCQhgARkDAAgMAvAuCX8NAgkPByABDQkB8AIJDwYQCRyrDB8rDRwOAbAfLR8tDg8HUAIfAfACBg8LAAQPDAAFDwogCg4D",
        "AgwPDQMADA8HAAgPCLAMCSARDA8NOQwPDCkK8AwHDwlwBA8L8A8GDwogBQ8L8AsJDwlQBw8MYAoPCfAJDg8EAAcPCyADHzAMDwbABg8OAiAGDwsQ",
        "ERACDQ8LQAMPDvAGCQ8JYAUPDfAKDQ8H8AQCAeACMAIWYAIU8A0EG2AEG/AJERABAgEAEQABCAAECQcAAfAEBAYD8AACDw0QAg0K0AG/CFACHwHw",
        "AgUPCxAIAgAGDwsAAQsPDAIQCg8OBAEFEAgPCKAFHwowBh8EIAIeAvALAQwEAAcPCXAEDwvwDwUPCyAFDwvwCwkPCVAIDwxgCg8J8AkMDwYABw8L",
        "IAQfASAMDwbQCQ8KMAwPBFABDg8FQA0PA/AFCA8JYAQPDPAKBw8LBAoIYAMKCfANAw8OYAYPC/ANBA8OYAQPDvANCA8KYAYPC/ANAhiAAg8OAAUO",
        "DwXgESAODwIgMTACHwEwEbAFDwtABAgGAg4PCQEwGQEwCA8HsAUfCTAGDw4CIAUPC/ALCg8MAAcPCQAuPQ4fXR4N8AYFDwsgBQ8L8AsJDwlQBgoJ",
        "YAoPCfAAAgFgCw8HAAcPCyACFgEgDA8G4A0PBCAEDwxgBg8MQAoPBcACAVAIDwlgBA8MYAEC8AEBAwAFDwxgBA8N8AUCAVADDw5gBQ8LYAECsAIB",
        "UAQPDWADDw1gAQKwAwFQBw8JYAYPC1ARA/AEAw8OYAUPDhcBHQPwBQ4PAkAG3w2wBQ8LgAUEwAgPCMAEHwYwCA8MMAsPBvAJBg8OAgAHDwkADv8B",
        "DbACAXAFDwsgBQ8LgAEC8AAJDwnwAAoPCfAAC58JAAcPC5AMDwbgBA8NMAwPBWAODwMwCA8HsAP/DQ6wAwFQBA8MYAMPDWABAwGg/w0OsP8OsP8N",
        "DrACAVACDw1gBA8MIAEgAQLwAg4PAkAG3w2wBv8MCNAFHwQwCw8NLA0PDgIQHj0ODwawBB8FEAcPCQACAUAEDwtgAQKgAv8OAeAJDwnwAAoPCfAA",
        "C58LAAcPC5AMDwbwAAsPPA0PDQFQCw8GMAcPCbADDx5NDg8ObQ4fTR4PDrD/DgOgH24ffh9uDw6wHm0ffR9tDg+wDy08Dg8ObA0PDkwtDrD/DvAC",
        "Dg8CQAECAaABArAGDw6tHw6tDgngCA8OASACDl8NARAObwagAw4PByAHDwlwBA8L8AQC/w4B4An/BAnwAAIRUCEAB98G8AAEbwsQBg0sDg8OPA0P",
        "CsABYAgPCWAEDwxwAbAODVwNDw5sDR9sDQ4DoAFgAg8OYAUPC3AB8AQEDw1gAw8N8A0HDwlgBg8L8AUPHUwNH2wNH1wdDvACDg8D8B4FDw4B8A0M",
        "DwowBw8MMAEgAgFAEbAYMAgPCXAFDwzwBQIB8AoBAvAACv8ECvANCN8H8AEMDwRgBs8M8AUIDwlgBQ8N8A0EDwxgAw8N8A0DDw5gBg8L8A0FDw5g",
        "BA8O8A0IDwlgBg8L8A0DDw1gBA8M8AoBHwTwHQENDwfwDgQPDQEgAR8E8BIIDwpwBg8M8DMCIdAhAvANAQIRcBECAfABBw8KYAECoBHwBQgNCWAF",
        "DQzwDQUPDWAEDw7wDQMbYAULCfANBRxgBBzwDQcLCGAGCwnwDQQODWAFDgzwCgEWAvAdAw0M8BAGAUAGBPATBgkHcAQY8IcDDgrw//A4AfD/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wXgESYAIEA4ACBAPw//DrAh8DQAYKBoAGCgbwAQUP",
        "DhACBCAFDwyABw8L8AcLDg8OCwTwIwIZ8DkBA/AHAQoGAvAGAwcLAfAKCAsMDQ4PDg0IAfAXBBoB8AECAZAB8AAC8AAEGPATAvACAxfwBAEEgBLw",
        "EgQaAfAXHwJACA8JgAkPCPABBA8MAAQODCAEH4wNDwnQAw0HUA4/DgGAAgsB8BQDCi8C8AkDAdABAgHwCAIgCg8FUAILDgWwBi8NCALwAAIIDS8G",
        "8AoOfwnwFwQfAfAAAQwHIAsODw4LAQANBtAGDwPgBg8OkAYOPw0G8AAGDgEQBA4PDgwEgAYf8AMCDQsQAg4fDQUDDQdABwwOPw4NCwbwAgUfAWAH",
        "DA5PDg0LBvAEDg8BQAfPB/ABAw8MAAIfBBADzwnAAQ0fDQQwAxEDHwNwBQ4PCsALCQUC8AABBw0vDQcBwAUEAYAO/wEEoAsIA4AIDwIAAQwfBzAB",
        "DB8OAaAHCw4/CQGwAQlPDAjwCQEJBwQCAQABCQ8OAfAWBB/wAQkPDgEAAU8HCB8KAZABCh8M4AUPDZAJDw4dDh8C0AIfBhAHPw2ABQ8O8AMEHwIA",
        "BT8NBw8NMASvB/ABBB8BUAW/CfADDg8BQAcPDowODwfwAQMPDBALDwoQAw8MgAcPCdACCA4fCQFQDg8DUAEKHw4FsAE/DgoGAoACBww/CwXwAA4f",
        "DAgEUB5NDh9tDgSQAS8NBwJQCw8LIAgfCCAIDw4NDwTQAwgNHw4IgAEHDh8NCAPwFAEfBPAWAx/wAQMfBgABAwEACA8KAQkfCwGACx8LAuAFDw2Q",
        "AUAODwTgCQ8MEBIAAh+ABA8N8AQNDwcAEgABHwEODwQgBw8LAkACCA8O8AEEH2AIDw0DATABAwkfAbAEQA4PAUAGDwmACQ8H8AEDDwsQBQ8OEAMP",
        "DIAHDwnwAAIKHwwBQA4PA0AHDh8KAcACCQsNTw0JBCAFCg0/DAcC8AECDk8OCwYCgAQPDvADAgsOPwwGMAIODwQgBh8GAAIfBAYPCPABBg4fCwFQ",
        "AgwfDATwGAwPB/AAAQLwBAMf8AIKDwtABQ8KEAQfC3AKHwfwAQUPDPAADQ8E4AIfAkAfgAQPDfAEBw8LQA4PAAkPCCAHDwdwDQ8D8AAEDw5gCA8J",
        "gA0PBaAEDwgwDg8BQAYPCYAJDwfAByADDwsgDg8EAAMPDIAHDwnwAgUODw0BMA4PAyAFDR8NBPADAQQICw4vARAILwsHAvAGAQMGCg0/DAcBUAQP",
        "DvAGAwcMLw4IAhAIDwswBR8FCA8KAAMPCvACAQcfDQEwAg0PDgbwGgkPCfAABQ8ODAoIBwUDAbADH/ACBR9ABQ8KIAQfCFAJHwbwAgUPDPAADQ8E",
        "8AAMDwdAH4AEDw3wBAMPDkAODwAFDwsgBw8HcAkPBvAABA8OYAgPCYAKDwegBh8FIA4PAUAGDwmACQ8HsAcPBhADDwsgCg8HAAMPDIAHDwnwAwMN",
        "DwwBIA4PAxAHHw4H8AoECQ0CEAEIBAHwDgIGCg4fAlAEDw7wCQIHDS8BAAEfAjAIDx4PAgABDwzwBAQODwwgAw4PDALwGwYPDPAABp8NCwoIBgUD",
        "ASADH/ACAR8DMAUPCjAFHwMwBR8G8AMFDwzwAA0PBPAABw8KQB+ABA8N8AUODwIwDg8AAR8gBw8HcAgPCPAABA8OYAgPCYAIDwqwCA8OARAODwFA",
        "Bg8JgAkPB7AHDw4BAAMPCyAGDwoAAw8MgAcPCfAEAx4EIA4PAxABDAgBMAHwFgUMAfAJBAoCUAQPDvAMBAsPARAKDwdACx8LIA8I8AUDDg8IAAEN",
        "DwoB8BwEDw7wAAIDBAUGCArPDRsfBQMB8AAMDwYwBQ8KQAkPCyABDg8J8AQF/wQE8AAEDw1AH4AEDw3wBQwPBDAODxANDwMQBw8HcAYIAvAABA8O",
        "YAgPCYAGDwzACg8KEA4PAQABDQQABg8OjA4PB8ALDwgAAw8LIAMPDAADzwnwBQMBMA4PA5ALCfATAgsfCvASBA8O8A4DIAYPCkABDg8HIATwBwYf",
        "AggPC/AQAwSzBR8B8AUCHwECAwUHCQoMDq8ODMAKDwgwBQ8KQAEODwUQCQ8NAfAEBR/8AB8E8AABH0AfgAQPDfAFCQ8GMA4PEAsPBRAHDwcQCBwK",
        "AvAEBA8OMAEQCA8JgAUMBcABDg8DAA4PAQAIDwwABs8HwAIODwEDDwswHwAELBsfOxwJ0AgPHg0MCwoZCAcGDg8GAgFgCB8DsAMEAfABAQgvCgLw",
        "EgQPDvASAg8NUA4PDfAMDA8MDw4B8BAD/wAC8AUCHwGAAgQFCR8MDi8MwAgPCjAFDwpQBw8LAAIfA/AFBQ8M8AANDwTwAQ4PAjAfAAECAUAEDw1Q",
        "AQIBsAgPBzAODxAJDwcQBw8HEA4vDOACMAQPDiAFDwsECA8JgAHwAAUPCwANDwECHwIABg8JgAkPB9AIDwcCDwsQCAENDwJQHvAFCf8CDg0MCgkI",
        "HwfACR8MCgcEApACCQ4fDATwAhwIBQPABA8O8AQBDQkGA5AfQAIvBuADDx59Di8OjR4PA7ARYAwPDr0OBPAFAh8BsAMfEAECFcAGDwwwBQ8KUAEf",
        "AQgPCfAGBQ8M8AANDwTwAQ0PAzAfAAr/AgewBg8JMA4PEAcPCBAHDwcQAwECDg8CwAIOCSAEDw4gCy8ODwnwCwsPAw0PAQsPBxAGDwmACQ8H0AEO",
        "DQIPCwAEDwwLDwNQHvAGAgQIDR8MBxMEBQYHCAkKDA1fCdANbw4MB1AHLwwF8AMCXw0KBwUCABEwBA8OQBHABU8MCgcEATANDwIwBQ8LDwzgA/8M",
        "A7AHDwoDQAYPDfATAh8BsAMf8AMFDw0wBQ8KYAsPBg4PAvAGBR/8AB8E8AELDwQwHwAK/wIHsAUPCjAODxAGDwkQBw8HQAoPBMAJHwsBAAMPDjAD",
        "CS8NA/AKAw8JDQ8GDwwgBg8JgAkPB+AIDwUPCwANDwUJDwQAHCsfSwwE8AMCCA4PDgcBgAIHHwrgAQoPDAUICg0fDQAFCwMQAg4KBGACCgSgAQgf",
        "CgsOPwwABe/ABQ4PDQsOPwswDA8DMAgPBgwPBNABAgGQCw8HoAECAaABDi8MBSABDg8F8BICHwGwAx/wAwQfPh8KYAcPDg8L8AcF/wQE8AEKDw49",
        "H4AEDw3wBQQPDj0fEAUPChAHDwdACA8G0AcfDAEDDw5QAQsvCQHwCQoODQ8eAiAGDwmACQ8H4AIPCQ8KCA8KAAgPBgAOvwTwBQEHDg8OCAFgBB8K",
        "8AIMDwYgAQUHAQ0fCwIAAWACCR8MwAYPDQEAAQQHCg0ABQ8OnR4P0AIODwUAAQQHCgkREAsPBAABAgALDwMFDwrwCwkPCvAKAQcNLwwFAAEKDwvw",
        "EgIfAbADH/ADA38KYAQvBPAHBQ8M8AANDwTwAQp/gAQPDfAFA38QBA8LEAcPB0AHDwfgBA4PCwMPDmAIDw0fDgfwCAM/BTAGzwfwAAsNDw0PDQEA",
        "Bw8HAAEwHjAJDwTwAQEJBwYFFAkfDgdABR8K8AMCDg8DUAIJLwhgBw4fDggBwAgPC/AGAeAEDw4DQAd/DQANDwEAHgHwCggNCvANBAovDj/eDwbw",
        "AgL/AvADAh8wBQ8KAAMBMAEvAUABE+AFDwzwAA0PBPABCQ8HMB+ABA8N8AUDDwwwDg8QBA8LEAcPB0AGDwjwAAINDwsPDmAIDwkCCh8MA/AHDB8I",
        "QAYPDowODwfwAAYvDgMQBg8IUB4wCQ8E8AEErw0EIAUPCfAFBQ8NAWACCh8MAiACDB8OBwHwAAwPCFAFBMABBuAGDw0BMAYNDAsODw0sAR8QCQ8F",
        "wAcJCPcIGAbwAQIIDv8EBvACAh/eH/ADAR8BIAUPCgAN/wEI4AUPDPAADQ8F8AEIDwgwH4AEDw3wBQIPDTAODxADDwwQCA8HQAYPCfABAg4fDmAI",
        "DwkQBA0fCQHwABEgBh8BEAECAQYPCYAJDwfwAAEvBCAFDwlQHjAJDwQR4AMJDg8OBwYXCAkLHwoBEAPwBwkPCoAEDQ8OBAAEDh8HAfACAg4PBTAB",
        "Dg8MBJAFDg8D4AkPC3ALDwQgAg8OEAQPCsAK/wwJ8AQGDR8LAsACAfACAh8BsAMf8AMBHwEgBQ8KAA0PTh9+DwjgBR/9AB8F8AEIDwgwH4AEDw1g",
        "AcACDw0wDg8QAw8MEAiPCvACBR8OYAgPCSABCR8NA+AKvwQGDwmACQ8HwAIgCw8LEBEE/wILsAwNBBABCA8OBkAFDg8OBUADHfABAQ0PBoABCh8K",
        "HwwC8AUFDw4CIAQLLwsCUAEKHw4E8AAMDwhgCw8EIAMPDSAODwGwBwkYhwkPDpcYCQbwBgcOHwfwEAIfAbADH/AEHwIgBQ8KcAsPB3AB4Ab/BAbw",
        "AQgPCTAfEAxuH14PCcACDw4wDg8QAg8NEAeMCfADCB8DUAgPCUAFDh8G0AkdLB8NHB0EBg8JgAkPB7ACnwsEDw5bHzsODxwKsA4PBDAEDg8KATAB",
        "Ch8KMAMPDsAKCQcFBAYPDgKQCC8J8AITMAoPDEADCh8OBTAHDh8KAbAZBwUEBR8EUAsPBCAFDwsgCw8G8AkEDw3wFQEJHw0D8A4CHwGwAx/wBB8C",
        "IAUPCnAJDwnwCBHwAhHwAQcPCTAfEAz/AAnAAQ8OMA4PEAIPDfARCg8MUAgPCVACDR8D8AMODwFABw8JgAkPB7ACDj0fLQsDDwtQHjAJDwTQDQ8E",
        "QAINDwwCQAcOBTADDw6wAX8LkAUvBfACCR8NCxofB1ADDB8IAAUNHwwEwAF/DQFACw8EIAUPCiAICwTwCQQPDfAKArADDB8HoALwAQIfAbADH/AE",
        "Dg8CIAUPCnAIDwrwDhYD8A4HDwkwHxADAUAEDw1QEsABDw4wDg8QAg8N8BEBDg8HQAkPCWABDAXwBA4PAUAHzwfwAQMPCzADDwxQHjAJDwTQDQ8E",
        "UAINDw0CQAFAAw8OsAEKDw4HCAkLDg8FEAcEMAMfCR8E8AENjwJgCB8OHw0G8AAHHxcICQ0PCkANDwUgBg8J8AURcAQPDYAR4C++L44v8AECHwGw",
        "Ax/wBA4PPh8KcAgPCvAEDAoIBQJADg8FMAMJC1wLCALQBw8JMB+ABA8N8AUBHz0fEAIPDfASBg8OATAJDwrwDh8BQActbC0I0AEGAQMPCwAFAgAD",
        "DwwAAgEgHjAJDwTQDQ8EYAEKBgGgAw8O0AwPBCAGDw4BBQ8OBBABDg8IAAcPDgLwAAENDwMBAgMFCw8McAQOHwfwAwoPCiACHwUwAgMBIAcPCfAF",
        "Cv8GCeD/DvABAv8C8AQObwpwBw8L8AMCTw4LCAUBDQ8EIAKvDgLAB38wAQsGEAQPDRADCQLwAAF/AAkFH80ODwbwAw0PBzALDwvwCAYFIAEfAgUB",
        "oAPwBAQPCAMPCwQPBwACDwwAC78E0A3/Cg7QAw8MMA0PCgAJHwQACQ8KIAoPC/ABBA8LMAMfB3ADDg8K8AMCDg8EIAgPDgIBcAcPCEAR0AodbA0f",
        "fB0J4AIBkAcPCRABCh8FUAEC8AECH94f8AQODwMgBQ8KEAFABw8LUBGgAQUGBwoMbwQgBQ8OBAEwAQMMDwjABg8OPB8wBg8NEAQPDRAKDwvwAAEP",
        "DjAODwf/AwbwAwYEQAECERLwBAUfAxABFAIPDgEAAQkHQAIPDPADCA8FAw8LAA4MAAIPDAAJCyofSgsE0L0ODw69DuALDwYgBQ4HEAgPDgYPDgEg",
        "AQ0PB/ABDA8EMAkPCIAEDg8I8AMGDw0gAQ0HBA+OD14PBfAIBA8N8BYHDwkwBx8G8AgCHwGwAx/wBA0PAyAFDwoQDh8uL04fB/ACAwYJDR8EIAYP",
        "C3AFDwvABg8JMB8wCw8GEAQPDRABDg8G4AEPDjAODwELDw4CQAMPDgIwAQIB8AMIDgpgBQ8O8AUKDw4BMAYPChAFHwMwCA8I8AMLDwEDDwsACQ8S",
        "Dw1QDw7wEQYPC/AMBA8NMAEwCS8HQAQfAvAABQ8MMAECoAQfBPADDA8HQAP/AgXwCAQPDfAWBw8JQAUfCPAHAh8BsAMf8AQNDwMgBQ8KEA7vB/AG",
        "DQ8EIAYPC3ADDw3ABg8JMB8gAw8OARAEDw0gBQ8OAdABHzAODxALDwwBQAgPC/AKCA8KYAQPDfAGCw8KMAwPAyAIDw0gAR4C8AIBDwwAAw8LAAUP",
        "BgIPDVAX8BEGDwvwDQ0PBYAMDw1gCg8L8AENDwTwAQgPDgHwAgQPDgEwAQIBYAgPBzABAgGwAQIBgAQPDZABAgHwACFQBw8JQAEGHwjwBgIfAbAD",
        "H/AEDQ8DIAUPChABQAYPDFAR8AYNDwQgBg8LcAEH0AYPCTAfIAsPCSAEDw0wCw8H4B8wDg8gCg8KUA0PBfABAgFQBw8KYAQPDWABAsABDg8GEAQP",
        "CyARDA8HEAgPCEABArAFDwgAAw8LAAIPCgMf7Q4DoAECAZAGDwugIeAGDwyAAQ4PbA0fBfAABg8L8AINDwnwAwsPCNAJDwcgBg0DwAP/CgPwAAf/",
        "AQoEHwjwBQIfAbADH/AEDg8DIAUPCnAGDwzwBBFwDQ8EIAYfDgsHA/AEBg8JMB8QBA8OAiAEDw0wAw8OAcABHzAODyABDg8FQAUPDQHwAP8O0ASv",
        "CAPPDbAKDwMAAw8LEA4NA/8CA6AF/wwH4AEODwSAB58NAfAAAQ4PA1ARgAUfA/ACBA8OAcAJDwcQAw4PBcADDh08DR8NPA4PDkwdDgPwAAcPDl0O",
        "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",
        "AUAODwIIHwrwBP8KBbABDk8OCgUBAAEPDhANDyALDwIQBA8J4AcPCGAMDwIgH0AMDwXACw8MAhAfIAQMER8BUA4PA/ACC/8JB8AGDw0QDA8DMAQf",
        "TR9NDg8LsAkPCxALDwagBh8ACg8OAeAKDwkAAw8MsAMC8AgBAgFgAx8BYAECAfAAAf8KBPABCQ8I8AAFDwzwBB8B8AADDw3wAgoPDXsMH7wK8AYN",
        "DwZADg8CAAUODwwB8AICAfAACg8HIAECAdABAwUJTwcBDw4QDQ8gCw8CEAQPCeAHrwIgH0AMDwXABg4PDgMAHxADDg8JAA4PA1AODwPwAAQACw/+",
        "Bh8H0AsPBgAMDwMQAwAE/wALsAENDwUACw8GEAsEYAQPDgABDg8H4AEODwIDDwwwCA3cDQHwAAP/BgbwAAE8awwfezwE8AEJDwjwAAUPDPAEHwHw",
        "AAMPDfACBg8LgB8B8BIIDwpADg8CEAQODw0B8BMKDwfwBwMPDAQIDAkBDw4QDQ8gCw8CEAQPCeAHDw1rDg8CIB9ADA8F0AIMDw4DHwADDg8LAQAN",
        "DwRQDg8D4AUPCwPwCQEGwAIPDAAMDwMAAQ4KBA8MQB8BMAcPC8ADDwwACg8GAAUPDAABQAQPDhAGDw4B4AYPCAMPDBAKAQn/APABAw/+Ax8G8A0f",
        "8A4JDwjwAAUPDPAEHwHwAAMPDfACAh8BcB8B8BIDDw5ADg8CIAYMBfAUCg8H8AcDDwwwAQ8OEA0PIAsPAhAEDwngBw8IYAwPAiAfQAwPBfAACg8O",
        "HwQODwogCw8FUA4PA+AKLwfwBwMMDwbACQ8ECw8DAAoPCQQPDEAfATAHDwvQCw8ECg8FAQ0PBQwJQAMPDSAODwfwAA0OAw8MAAcPCRHADg/wAgHw",
        "BCHwDA4PAfANCQ8I8AAFDwzwBP8FDfADDQ8FcB8B8BMODwMwDg8C8AYLDv0CDg8OTQ4P8AADDwwwAQ8OEA0PIAsPAhAEDwngBw8IYAwPAiAfQAwP",
        "BfABCk8HMAoPBlAODwPwAAQNHwsC8AQHLwzAAg8JCw8DBg8NAQQPDEAfATAHDwvQAw8KCQ8FCg8IBw8OATADDw0gCA8JAAwDwAYPBg8MAh4C4A4P",
        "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",
        "B3ADDg8NHwnwCQQPDDAGDwcwCw8DMAwPA/ACBQ8LMAcPBjAMDwEwDA8E8AIBHwPwAAUf8AUKDwdABw8LkAgPCdAODwIgAw8MgA0PBFABsAINHwYg",
        "CA8J0A0PBNABDQQwBA8O4AUPDfABBw8IIAcPCQG/DRAMDwXQBg8JIAcPB5AFHwbwAgQPCRABDwwgDA8GCw8DMAgPCgQPDPABAh8B8AEfBPAADg8C",
        "QAMPDdAEDw3wCgMPDfAMCA8KYAIODwoABh8J8AgFDw48DQ8OPA4PDTwfA/ACBQ8OPA0PDTwOD0wODwTwAgEfA/AABR/wAAowCg8HQAcPC5AIDwnQ",
        "Dg8CIAMPDIANDwTwBAEMHwcQCA8J0A0PBNALHwUgBA8O4AUPDfABBw8IIAcPCQG/DRALDwbQBg8JIAcPB6AIDw4C8AEEDwkQAQ8MIAMPDQEFQAEO",
        "DwMFBPABAh8B8AEfBPAADg8CQAMPDXABDQUgAw8O8AoDDw3wDAUPDVABDQ8KIAUfB/AHBv8GBfACBv8GBfACAR8D8AAFH+AHDwcgCg8HQAcPC5AI",
        "DwnQDg8CIAMPDBARQA0PBBBB4AkfBQAIDw3aDg8E0AUvBhAEDw7gBQ8N8AEHDwggBw8JAAIBgAECEAkPCNAGDwkgBw8HcAIVAQwPCvABBA8JEAEP",
        "DDAKDwhgCA8J8AMCHwHwAR8E8AAODwJAAw8NcAgPDgEQAR/wCgMPDfAMAx8BQAsPDAEwBx8F8AYR8AQR8AIR8AQR8AIB/wbgBw8OARAKDwdABw8L",
        "kAgPCdAODwIgAw8MEArvCfAACg8OAwj/AgTgAw4fBQAEDw7gBQ8N0AILAAcPCCAHDwnwAAcPCtAGDwkgBw8HcAYfAAMfA/AABA8JEAEPDDADDw4B",
        "UAEfAvACAv8GBPAADg8CQAMPDWABDg8HMB8BwAIPHn0OH40eDwPgAR8CMAYPDgJQCg8OAvACCA4MCggGBAHAAQUJDB4KAfAqAf8G8AAKDwkQCg8H",
        "QAffCdAODwIgAw8MEAkPDj0fDTwODwnwAQsPDQkPCdANDwTwAAIMHwMEDw7gBQ8N0AsPBgcPCCAHDwnwAAYPC6ABCQAGDwkgBw8HcAUPDhALDwrQ",
        "BAEEDwkQAQ8MAAMCAQAKDwgQHAsKCA0PCPACAv8GBPAADg8CQAMPDWAJDw1ADg8CwAL/CgPwAA4PAyABDg8GYAENDwzwAQEObw0LBwNgAgkOXwjw",
        "AgQM+wAMBfAEAR8D8AAFH/AAAQ4PAwAKDwcQARAHH54fCdAObwwQCQ8HMA0PBDAJDwjwAgwvCdANDwTwAQEMDw0FDw7gBQ8N0AYPDQcPCCAHDwnw",
        "AAUPDaAIDxUPCSAHDwcAAVAEDw4QBB8CsAENCgQPCRABDwwDLx4PDgECbw4B8AECHwHwAR8E8AAODwJAAw8NUAIfBUAODwPQAgHwBgECAfAADQ8F",
        "IAkPC4AEHwbwAQECAwQGCAsNPw4KBQEAAQkvCwcDAQMfAfABBf8CBfAEAR8D8AAFH/ABBg8KAAoPBxAKCwEHDwuQCA8J0A4PPA0PDBAJDwcwDQ8E",
        "MAkPCPACAg4fCdANDwTwAgIODw0PDuAFDw3gCw8MDwggBw8JEAHAAw8OoAoPDQUPCSAHDwcBCwVABA8NIA0PCLACHwYPCRABDwwFHxwOHwgBCw8I",
        "AgQGDA8H8AECHwHwAR8E8AAOjw1QCw8LUA0PBPApDA8GEAIfA5AKDw4B8AgBBAcLPwoODw4IAkALDwXwAQQPC9AKDwXwBAEfA/AABR/wAg0PAQoP",
        "BwADHwMHDwuQCA8J0A4PAiADDwwQCQ8HMA0PBDAJDwjwAwX/AwTwAwQvDuAFDw7gAi8IIAcPCQAB/wGgAQ4PCQ8JIAcPBwoPDEAEDw0gCA8KAAgB",
        "kAgPDQ8JEAEPDAAIDwcQBA8OER4BEAUPDfABAh8B8AEfBPAADg9tDw1ABw8OAlANDwTwABHwAwHwAwsfHi+uLwjwDAEFCQ4vCAFQCA4F8AEEDwvQ",
        "Cg8F8AQBHwPwAAUf8AIFDwcJDwcACw8IAAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCPAECQ8O7A0F8AQG/wXwAAgfCCAHDwkQDf8AAqAGDw4P",
        "CSAHDwcDHwMwBA8NIAMEAAMPDQGAAQ0fCRABDwwAAR4BEA0PBgAIDwcgDQ8F8AACHwHwAR8E8AAODwJAAw8NAAEQAx8FYAwPBeAB/wYC8AIK/wQO",
        "AvAOBB8MHw4HQAMC8AIEDwvQCg8F8AQBHwPwAAUf8AMODAkPBwYPDBAHDwuQCA8J0A4PAiADDwwQCQ8HMA0PBDAJDwjwBAEODwPwFQr/BPAAAX8J",
        "EAsPB2AGDw0QAQIBsAsfCSAHDwcACw8JMAQPDVAJDw2gBB8JEAEPDBAGDwgQBw8HAAEeARAHDwvwAAIfAfABHwTwAA4PAkADDw0EDgIACg8JcAsP",
        "BfAAHwz7AAwfAfACCg8IcAkPCFAR8A4BDg8JAAIJHw0F8AcF/wIF8AQBHwPwAAUf8AMIDwoPCR4CEAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkP",
        "CMACAVAFDw3wAQEC8AICHwbwAALwAQpvCRAJDwlgBB/wAQN/CAAFDw4wBA8NQAEODwewC18MEAEeAQACAyAJDwYQAgkB8AACHwHwAR8E8AAODwJA",
        "Aw8NDA8MEAYBcAsPBvAAHwLwAAEfAfACCQ8JcAkPCGADBvAACwgGBQMCYAkPDDACCx8KAvAAATAEG+oLBTAB4AEfA/EABR/wAwIPDi8FIAcPC5AI",
        "DwnQDg8CIAMPDBAJDwcwDQ8EMAkPCcAO/w3wAwgPDfASBA8LURAHDwpgAh8B8AELDw5NCBAODwQgBA8NQAYPDgGwBR8sDQwgCA8HUAMPDfAFAx8B",
        "8AEfBPAADg8CQAMPDQIODwigCw8G8AAfAvAAAR8B8AIJDwlwCQ8IUAQfBNABbw0MCgkHBh8EUAUOCwLwAAsNBvAIBRzgAf8G8AQLLwcwB98J0A4P",
        "AiADDwwQCg8IMA0PBDAKDwnAHh1MDR8N3A0OD/ADAQ4PBvASDg8BYAUPDHAfA/ABBQ8OcAoPCCAEDw1ACw8I0A4PAWACDw5gDA8F8AQE/wYF8AAO",
        "DwJAAw8NAAQfApALDwbwAB8C8AABHwHwAgkPCXAJDwhgCg8N0AEXCAkLDA6PDg0LCQgGFQLwAAUvDQYgEYABAjAGDS8E0AH/BvAEBx8KQAcfnh8J",
        "0A5vDBALDwkwDQ8EMAsPCvAHDQ8F8BUHDw3wEgoPBGADDw5wDQ8F8AINDwVgBQ8LIAQPDTADHwHQCg8GcA0PBVAHDwvwBAQfXh+eHwbwAA4PAkAD",
        "Dw0QCg8KkAsPB/AA/wYB8AIJDwlwCQ8IYAENDwfwBgIDBQYODxwOjw4MCwiwAwkOHwwDAAi/AQAEDS8LBwLQAR8D8AAFH/AEAh8HQAcPC5AIDwnQ",
        "Dg88DQ8MEAIDAjANDwQwIvAHCA8K8BUBDg8G8BEGDwlgAR8BYAsPB/ACBw8KYAIfIAQPDTAKDwngBg8KcAgPC1ACHwLwBAFgCw8J8AwODwJAAw8N",
        "EAEODwOACw8H8AAf/AIfAfACCQ8JcAkPCHAFDw4B8AgBHwEgAgMFBggJCwwOHwrgBQ0fCQgsWxwNAwofDggC8AEBHwPwAAUf8AANDi0fDh0eAwcP",
        "C5AIDwnQDg8CIAMPDIANDwTwBgMBUAMPDgGwAQPwBwoPDPARAg8NcB8CYAkPCfACAg8OAWAODwMQBA8NIAIPDgHgAQ8OcAMPDWAMDgXwDAQPDgHw",
        "Cx9dDg8NIAjPCPAAHwLwAAEfAfACCQ8JcAkPCIANDwfQDAoHBQQDASAEDw3AAQME8AEGDg8OBJAGDg8OCAHwAwEfA/AABR/wAA2vAwcPC5AIDwnQ",
        "Dg8CIAMPDIANDwTwBg7/CA7wBwUfAvARDg9wHwRgBw8L8AMMDwRgCw8FEAQPDSAKDwfwAQ0PAiACASAEcAIBIAEC8AkNDwbwC58OIAHPCfAAHwLw",
        "AAEfAfACCv8IDgHAfw4dDw0HBgUEAgHwDAEKHwhgAgwfCQHwBQEfA/AABR/wAAEwCg8HIAEABw8LkAgPCdAODwIgAw8MAg9uH34PA8AdbA0PDrwd",
        "8AgODwfwEQwPAmAbBWAFDw3wAwgPCGAJDwcQBA8NEAMPDfACCg8FIAv/BALwCAgPC/ALARADDw4wATAKDwmAEfAAHwLwAAEfAfACC/8IDAHAFxgK",
        "CwwNDq8NDAsKCAcE8AYGHwwBMAUODw0D8AcBHwPwAAUf8AUKDwdABw8LkAgPCdAODwIgAw8MAv8DA/AGBA8O8AwSAWAKDwzQARLwAAoPBfABAx/w",
        "AwUPC2AHDQYQBA8NEAcPBPACCA8IIAseLQ4PDi0ODw4tHg8CoAIBoAMfAqABAvABDQ8FcAQPDvAL/wYB8AIRgAkPCJAR8AcBCw8JBQcICQoLDQ5P",
        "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",
        "Bg8MgAcPC5AMDwbwBQ0PB3AfAvAHAg8OcB9wBw8J8AEFDw1wBA4PByADHwrwBQcPDPACCw8I8AUODwMAAg8OQAYPCUAFDwvQBQovDQaQBw8L8AcD",
        "Ci8NBiACcAMNHwbgAQcMLwkCIAUODwsBIAUPCzALHwXABAkOHw0FMAkPCCADDw0gBw8IIAYB8BEJDw4C4AQIDC8OCAIQCw8FEAYPCAIFCAwfDgEA",
        "Bg8K0AgPC3ANDwQgAR8EEAYfAdANDwNQAw8NIB8CYB8C0AYPDIAHDwuQDA8G8AUIDwxwHwLwBwIPDnAfcAcPCfACDg8EcAYfAgABDQ8L8AYHDwzw",
        "AgsPCPAFDg8DAAIPDkAGDwlABQ8L8AACDC8NBXAHDwvwCAUPDQsfDAAGDwoEYAELHwbwAQQLHw4HIAMODwsgBQ8LIAofBPAAAQgvCwIQAw8NIAMP",
        "DSAHDwjwAwMO/QIfDfACAgg/CgILDwUgDQ4BIAkPBhAGDwrQBB9wDQ8EIAcPDSALDwrgDQ8DUAMPDSAfAmAfAtAGDwyABw8LkAwPBvAFBA8OcB8C",
        "UAID4AL/BgnwAgoPCIALDwgACA8L8AcHDwzwAgsPCPAFDQ8EAAIPDkAGDwlABQ8L8AEKDwoNDw5wBw8L8AgFDwsAAwoMAQwvCwNgCh8F8AINLw0E",
        "EAMODwgQBQ8LEAYfBfACAh8OHwgQHwIQAw8NIAcPCPADA/8FBvADAR8KHwULDwUgBw8GEAMPDCAGDwrgDg8EYA0PBCANDwcgDg8E4A0PA1ADDw0g",
        "HwJgHwLQBg8MgAcPC5AMDwawAQ8MCQYCIAIfcB8CEAIHCg4PDuACH3ofegwPCfACBg8LgAIPDgMfAvAHBw8M8AILDwjgBwkwDQ8EAAIPDkAGDwlA",
        "BQ8L8AEKDwUABg1wBw8LcAPgBQ8LIAEQBAovCgJQCh8F8AENDwcMHwYQAw4PBgAFDwsAAg4PBfADAg8OAQgPDBAMDwQQAw8NIAcPCPAEAaABBVAB",
        "8AQBDw4AAggECw8FIAIPDBAGDQIgBg8K4AwPB2ANDwQQBQ8OARADDw7wAA0PA1ADDw0gHwJgHwLQBg8MgAcPC5AMDwawCE8NCAMBHwFQAR8FCAxP",
        "DgXQAg8OcB9wBw8J0AMBEAMPDpALDw4PCPAIBw8M8AILDwjQAh8LARAMDwQAAv8BC/ABCg8FIBZQBw8LYAQPBtAFDwtwAgofDgZQCx8E8AANDwMA",
        "Bg4HIAMeAgUPCgAMDwfwBAIPDhACCBAKDwUQAw8NIAcPCOABCwYBsAIMDwRwAwgL4AEPDjALDwUwDA8CYAYPCuAJDwpgDQ8EEAIIByAHDwvwAA0P",
        "A1ADDw0gHwJgHwLQBg8MgAcPC5AMDwawAQMGCAwOLw0fAlABXwsHBALwAAIPDnAfcAcPCdAMDgcAAR8BAAFgBh8NAXAB4AcPDPACCw8I4AUODw0B",
        "AAwPBAACH0wNDw5MDQ8L8AEKDwUQBR8IQAcPC1ABDg8J0AUPC5ADDB8LATABDg8H8AANDwMQAgMwBQ8LBQ8KBg8K8AUCDw5QCg8GEAMPDSAHDwjg",
        "CC8LBYAEDg8OBUABBwwvBtABDw4wCw8MOw0PDGsMDwrgBg8MYA0PBHALDwfwAA2fDSAfAmAfAtAGDwyABw8LkAwPBvACBAkOLwkBMAQNHw4JBPAF",
        "Ag8OcB9wBw8JwAINHw0EDQ8DBB9uL24vA9AHDwzwAgsPCPAAAg0PDAEMDwMAAg8OQAYPCUAFDwvwAQoPBRACDB8JMAcPC1ALDwwB0AUPC7AIHwwC",
        "MAUE8AENDwOACQ8JDwoODQHwBQIPDlAJDwcQAw8NIAcPCeADBwwvDggCMAEIHwwCMAMKPwwIA9ABDw4wDP8CC+AEDw5gDQ8EcA4PBPAAHi0fLR4g",
        "H34fAtAGDwyABw8LkAwPBvAFAwsfDgYAAQkfDAXwCAIfex97DQ8J4AQLPwUE/wYD0AcPDPACCw8I8AEBDA8KDQ8DAAIPDkAGDwlABQ8L8AEKDwUg",
        "AQofCCAHDwtABw8OAuAFDwtABgFQBA4PDgPwBg0PA4ABDh8ODwTwBgIPDlAJDwcQAw8NIAcPCfACAQYMLwoDAAENHwgwBAwvCwYB8AEBDw4wAWAO",
        "DwFgEeACHwFQDQ8EYAIf8AUCDw5wvwLQBg8MgAcPC5AMDwbwBwMLHwoNDw0F8AoD/wYK8AEEDB8GEXANDwRwAQIB0Af/BgjwAgENLwIAAg8OQAYP",
        "CUAFDwvwAQoPBUAKHwYQBw8LMAMfBfAABQ8LMAgPDggBQAINDw4D8AUNDwMgEUAGLwlgAeACDw5QCQ8IEAUPDiAIDwrwBQIIDh8JAQULAyACCx8O",
        "BwLwBAEPDrALDwTwCAEfAlANDwRgBA8M8AUCDw5wHwJgHwLQBg8MgAcPC5AMDwbwCQcvCQHwCxGAAZAR8AMKDwcAAgwCUAsPBfAJB/8GCPADAw4f",
        "EAIPDkAGDwlABQ8L8AEKDwVQCh8EAAYPCyACDg8J8AEFDwswBg0fDgZAAQ0PDgPwBA0PAyAKH04vbg8L4AIPDlAEBgQQARQgBQcF8AcBCR8OBDAI",
        "Hw0HAfAGAQ8OQBFABw8IUAHwAg4PBFANDwRgBg8K8AUCDw5wHwJgHwLQBv8KBvAAAhFgBA4PBXABAvABA5ABDQnwDgkPCAAMDwxQCg8G8AkHDwzx",
        "AgwPCPAEBQ8OEAIPDkAGDwlABQ8LwAIBEAoPBRABIAEMDw4BBg8LIAwPC+AOHQ4PDh0OAhAGDR8LATACDgsB8AACARANDwMAEQr/AguwEQACDw4Q",
        "AfACBQwC8AUCCx8IAAQNDw4H8AYBEAEPDhARAAj/AALwAQ0PBVANDwRgCQ8I8AUCDw5wHwJgHwLQBh+eH54fBvAADv8HAuACDw0IBGAIHwwCIAsN",
        "Dg8OCgHwAggPCAADDg8HQAoPB/AJBw8M8AILDwjwBAUPDBADH00ODw5NDg8LwAx/DTACDg8KBg8LEAoPDQHgjwIwBg4PDgQwA/ACCn8GAgFQBQ8L",
        "YAECsAh/AwAKDg0MCwoJCAcGBQQCAQACDg8I8AcHHw0fCgLwBw1/BQAIDwy6Dg8B8AENDwVQDQ8EYAsPBvAFAg8OcB8CYB8C0AYPDIAHDwuQDA8G",
        "8AAODwx7Dw6LHwHgBT8OCQQgEwYODw0BAAIfHR8L4BgBCA8JEAYfAjAJDwfwCQcPDPACCw8I8AQHDwkQA/8BDMALDRwODw0MDQxABB8KDwsACA8N",
        "AvAAAhAFDwsQEUACDR8GgAawCg4dHx0OBgADUAUPC/AFCA4dHx0OAwAM3w4PC8CqCw0OHwgLqguwDC0fHQ4FAAcPBwAEAVAEAQANDwHwAQwPBlAN",
        "DwRgDQ8E4AECASACDw4wAQIQHwJgHwLQBg8MgAcPC5AMDwbwAA0PA2ACDw1wAR8B8AANDwoMLw4JBAsPBQMNDwwAAQMgBB8B0A0PAwgPCSALDwkw",
        "CQ8IcAHwAAcPDPACCw8I4AcCIAoPBiAB4BHwAQoPBYAILwsDDw4D8AQFDwsgCgwDMAELHwdQBA0PA+ANDwMQAQsOAUAFDwvwCAIPDkABBw8OEwQF",
        "BgcICgsNHwwBwA6vDgMODQe/DuABDw5ABw8HBB8JAiAIDwwADQ8B8AELDwZQDQ8EYB8C4AffAgAfAmAfAtAGDwyABw8LkAwPBvAADQ8DYAIPDXAB",
        "H/ABCw8EAAIHDD8OAQADHwdQDA8EwAIPDQAIDwkgAx89Dg8OXQ4PCfAABw8M8AILDwjQBQ8OBRAODwJQBAkHQAYKB/AFCg8FkAwfCwAHA/AFBQ8L",
        "EAQvB0AIHwggAQkvCOANDwMQAQ4PCUAFDwvwCAIPDmAJDwpwCw8NAdABQAgPByABAAIQASALDwNAAeABDw5ABw8HAQYMDw4HAwwPDQMADQ8B8AEL",
        "DwZQDQ8EUAEfAeAHHi0OHz0ODwIAHwJgHwLQBg8MgAcPC5AMDwbwAA0PA2ACDw1wAR/wAQsPBDACCB8HIAcPDgJACg8HwAcPCQAIDwkwC/8ACfAA",
        "Bw8M8AILDwjQBA0fCAQPDWAGDwtABw8J8AUKDwWQAx8L8AgFDwsgAwwfCkAJDgQQAg0fCwPwAA0PAyAFHwIwBQ8L8AgCDw5gAQ0PBlAKDw0C8AUI",
        "DwewCw8D8AUBDw5ABw8HIAUNLwkBEA0PAfABCw8HUA0PBFACDw7wBgIPDnAfAmAfAgABsAYPDIAHDwuQDA8G8AANDwNgAg8NcAEf8AELDwRABg8O",
        "ATAMDwdACA8JwA0PBAAIDwkwBQ8OsBEC8AAIDwzwAgsPCPAACB8ODwhgBQ8KQAcPCfAFCg8FoAoPDPAIBQ8LQAgfDAEwAhADDg8OBfACDQ8DMAsP",
        "CTAFDwtQEfAAAg8OcAMPDgEgAQsPDAHwBggPB7ALDwPwBQEPDkAIDwcgBQ0fDgMgDQ8B8AEKDwdQDQ8EUAMPDfAGAg8OQA0PDh9+Hw4PDbAGDwyA",
        "Bw8LkAwPBvAADf8H8AELDwQwAg4PBUAHDwtABg8KsAQPDRAIDwlADg8E8A4IDwzwAgsPCPABBQ4fAxARIAUPCkAHDwkgAQIB4AoPBaACHwPwBwUP",
        "C1AFHwwBQAQODwsC8AMNDwMwAh9OH04fB/AAAg8OgAkPCjAIDAHwAgQKKQwPDCkKAxAFCikODwopCgXwAAEPDkAJDwgABAwPDgcGDw4DEA4PAvAB",
        "Cg8HUA0PBFADDw3wBgIPDkAN/wANsAYPDIAHDwuQDA8G8AANDwxrDB97DB/wAQsPBDALDwlQAh9ABQ8LsAoPBxAIDwlACw8J8A4IDwzxAgwPCPAC",
        "CB8LAQAK/wQF4AoPBbAKDwnwBwUPC2AEDg8LMAQODwrwBQ0PA0AL7wfwAAIPDoABDg8D8AgGrwQQBq8H8AABDw5ACQ4IAAoOCAEQBA8OAgAdA/AB",
        "Cw8HAUANDwRQBA8M8AYCDw5AAhEfAmAfAgECsAYPDIAHDwuQDA8G8AANDwNgAg8NcAEf8AELDwQgAQsMAWAODwIwAw8NsAMMARAIDwlABw4I8A4I",
        "/wYI8AECDg8ODwsACg4tDg8OTQ4PDi0ODwXgCg8FsAMPDgHwBgUPC3AEHwkQAg4PCfAGDQ8DQAUPDCAFDwtAAQIB8AACDw4wBg49Hw6NDgzAESAI",
        "DwcgERARIAsPAyAR8AABDw6AEUAX8AYLPw4NDAoODwcCQAQPDPABBAcEAQACDw5wHwJgHwLQBg8MgAcPC5AMDwbwAA0PA2ACDw1wAR/wAQsPBEAB",
        "cA0PAzACDw7wAQgPCUAR0AEC4An/BgrwAQoPCgMODwhABQ8KQAcPCfABASAKDwUQAQAEAgFQDQ8FQAECAZAIDh0OHx0eQAYfBQENDwrwAwIgDQ8D",
        "EAIQAR8CEAUPC/AFAhACDw4QEQb/AgzwAggPB7ALDwPwAQECAQABDw4AAQIBDA3sDQ4I8AALDR6PDgsIBQIFDwzwAQwvDQoPDnAfAmAfAtAGDwyA",
        "Bw8LkAwPBvAADQ8DYAIPDXABH/ABDA8IA4ACIAsPBTACH/ABCf8IDuARUAUPDgGQEfAABw8OAQAFHwUwBQ8KQAcPCfAAA58CC/8CA5AIjw5QCQ8O",
        "Cw8M8AMCnwIQCw8HEAUPC/AFjwkRUAgPCmABAsACASAIDwcgERABMAsPAzABsAePBw3/AgjwBQEDBAYICgxfDg8M8AABBgkLDj8LBQEwAR8CUAEf",
        "AtAH/woG8AANDwNgAg8NcAEfAfAADT8MCAMwAt/wAQn/CA7wCA0PCfALBh8GIAkPDgEgBg8KQAcPCfAAAw59DgIJDA0O7wOQEWABAlABDR8NAfAD",
        "Ag8OXQ4PAhAHDwwQBQ8L8AUPDk0eCWACHwLwBQK/DAADzwOgBw8OTQ4PBwIBUAQPDWAR8A0DBgkMPw4JA/ACAgYKDh8OCAEQAR8CUAIfAtAI/woI",
        "8AAO/wcB8AACBQcKDi8OCQQAAg69DgLwABGABB8CgAEC8AgGHwHwCgELCTABDgYwBw8LQAgPCvAeAfANBh8G8BIDCAQQBg8L8BYJDwfwBgIbigsK",
        "AAIbigsMAqABgAFwCw8G8BoBBQoODw0C8AYFCx8OAQACHwNQAh8D0BHwCBHwAB38BQ0C8AUDBwwvCfAaAQ0PB/AUAR8I8BIBQAQIBkAECAbwPRwE",
        "8BcGDQvwFwbwQwoOAfAdAQcC8AkEDAQQARcCUAEXAvBbAggL8BsEDQvwFgsMCPBwAfCYAfDoAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//B4AfADAcACgAIeARABBPAICAPwCAMJ0AXgERIB8AUGA/AHAQUIwAYC8AoICQKgAgkBYAYJ",
        "BUACCgNQBgTAAgHQARIB8AYDAXAECAHgCAXABQJgFgJABQRgAwfAAQgBYAYFAUAEAWADBMAFwAILDA0MCfAHBDAECAUB8AADBwbQB/AAAh8I8AQC",
        "CAsdCwMAAg0BwAIwDAOgBw4BgB8QAgwNMAMOHw0HwAYfCwLwBAILHwawCA8EwANfCvACAy8KBQHwAAIHDC8FoAUPDIAEDgwJBwYEAwFgAQ4PBpAB",
        "Dg8LYAgPCkAHDw5AAQ4PBqABDAnAAj8OBvADAg0LYAINHwkCsAkPDgKgCA8NAlALDwZADQ8FUAsPCrAMDwwBUB8CQA4PA1ALDwagBg8GcAYBEAZP",
        "BVADCcAIDwoBEAwvDAgDgAMHCy8OAbAKDwjgAR8G8AQGTw4BDA8IwAoNBAAEDw0BgAIfBoAPDhACDg8HIAZPArALPwjwAgcOLwwBkAEODw4CsAZv",
        "BfABBww/DgcBsAMKTw0HoAYfB3AIjw0LCQcFAwYPDrAFHwdQCQ8IQAsPCEAIDw4BoAUfBGAHBiAFX2AJApAHHwhQAQYMHw4HgAELHwewAw4PDAFA",
        "DA8EMAIfAUAFHwSwBR8KQAEfATADDw5QBR8EoAofAlAEDw4IAQMEAgEJDwdABx8FsAkfDBEFCAoOLw0HASABBgw/DgsJA6ABDB8E4B8G8AQGCAQB",
        "Ag0PFg8OAUAKDAgEIA4PAwAMDwygCQ8NgA8OIAcPDiACARAMDwTAAwovCwHQAQsvCwTAAw4PC7ACAxEAAQ4PB/AEBAkOHw0EgAEJLw0JBAHQCA8O",
        "AWADCx8LCQsNDo8HwAcfAkAKDwcwAR8DMAIODwbACg8NUAYfBRASAQACHwFABg8OAZAKHwNwAwsfCwFQAgwPDgTQAw4PCUANDwIwBg8LQAEODwnQ",
        "BR8HMAIPDkAHDwtAAQ4PCbABDQ8LUAUMHw4IARAHDwcgAgwfCNAFDg8MATACBw0fDggECi8OCQUC8AABDg8N4B8F8AkHDwoADg8HMAE/DgkGDw4A",
        "Ah8EoAEODwVwDw4wDQ8FUAsPBOADDB8OA7ACDR8OBfAABR8FUAIBgA0PB/AHBg4fCGADDh8MBfADDQ8HMAQFIAgPDgIgAQMEBggKDg8OAdALDwpA",
        "DA8FMAYPDEAKDwzQAQ4PBlAKHwNQDg8BMAEODwiwDA8LkAYODw0CMAUODwwC8AAEHwQgAR9ACw8HQAoPDQHgBw8OAiAEDwxADA8GQAoPDQHABB8E",
        "IAUKEAIIDg8OBwAHDwcAAQgfCwPwAAMODwtgAwk/DgkE8AUFHwXQHwXwCQQPDQAHDwxACg8NDD8JAAgPDMAHDwwQAQIBIA8OIAEJDwpQCw8E8AEH",
        "Hw4DkAENHwoB8AIKDw1QHAFwDQ8H8AgBCR8KQAUfDgXwBQUPDgEgDA8FIAkPDQFwDQ8H4AMfAzAODwIwDA8GMAQfA+AGDw0wBgEACg8NAUAODwEw",
        "CQ8NwAMfBDASMAIMDw0BEAkfCQHwAggPDCADDwwwAh8BMAcPDgPwAQ0PCSAHDwkwAw8OATAHDw4D4AkPCiANDwUgAQcODwQHDwgGDg8NBfADAw4P",
        "CVACCz8MAvAHCw8N0B8F8AkCHwABHwEwBQ8LAAIHDg8EAA0PBsABDg8EAAevCg8OUAsPBPACBQ4PDgKADB8J8AQBDg8FMAkfBHANDwfwCgYfCCAE",
        "HwwB8AcNDwUQBA8OATALDwtgBg8OAfAACg8KIAEPDjADDw0wAQ0PCPABDg8EEAIPDhEMDwlADg8BIAQfBNAJDwswCg4DMAEMDwsABA8OBfAEAQ4P",
        "AxAEDAgwBA0KMAQfBfACBA0FIAcOBjAGDgkwAx8F8AACHwIABg8LUAIHAAc/DPAGBB8FMAYODwwEAwwPDgTwBgQfA8AfBfAKHwEADA8EMAQPCxAC",
        "Dw4AAx8B0AkPCQAGDDsfKwwHDg8CQAsPBPADAw4PDAFgCR8H8AYIDwsgBR8HgA0PB/AEAVAFHwQAAQ4PCvAJCA8LEAwPBkABDQ8IQAEODwbwAQMP",
        "DgEQAgwLMAcPBzAJDwzwAggPChAJDwsQAx8DMA4PARABDg8I4AEfAxAEDw4REhACDg8EAAYCAAES8AIEAvACBwbwAwUJGgkEQAYgAUAGB/ACCw8G",
        "Ah4DCAEgBQ8GAAcPDggMDwcgAQcC8AAHDw0BAAEKDw4GMAcfBvAGDQ8HwB8F8AoODwIACQ8HMAQPCxAHDwgABw8K4AMPDgFQDw5ACg8GQAsPBPAE",
        "BR8JUAUfCfAHAh8BAAQfCZANDwfwAwMNCFAIDwwACQ8MEAHwBwMfAQcPDGADDg8EMAkPDPADBwGgETACCAPwAgMfAAIfAiAIDwswDg8BEAoPDPAB",
        "Cg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC8AANTwIgCQ8LAZABCATQBg8LDA8GCA8OBgADHgMABw8HAAENDwQBCA4PCvABDA8IAgwPDAJQBQ4PBfAF",
        "CQ8MwB8F8AQCQA0PAwAGDwowBQ8LEA0PAgALDwbwAAwPBVAPDkAHDwhACw8E8AUIHwMwAQ4PC/AJDA8GAw4PCaANDwfwAwcfB0ABDg8EHgIAAQwL",
        "AfAGDA8GDg8DcAYPDgIQBB8D8AMR8AIR8AMMDwQLDwgwAR4CIA4PAQACHgLwAQQPDQAJDwsQBA8OIAMPDjACH/AACwwdCwMQAQ0PCwGgAQwPCOAF",
        "AgEACw8EIAUODwuQCx8CwAIvCQACCR8NDg8FEAcPCBADDw4NHwsF8AEDHw0PCgFwBB8F8AQFH8AfBfADAw4GMA0PAwAEDwwwBQ8LAAMPDBAODwPw",
        "AAgPCVAPDkAFDwpACw8E8AYNDwwwBx8C8AkHDwwODwmwDQ8H8AQGHwVABw8ODwkQAw0PDQLwBQkvB5AKDwwQBQ0I8AQL/wQM8AMHDwwPDQFAA0AO",
        "DwEQAQPwAw4PBw8OARADDw0wDg8BIAIPDuACTw0gBx8MAZAILwHwAgkPBTADDg8IcAUvCNANDwswAgkfCSAHDwggCh8JAvAECi+rDh8D8AMBHwOw",
        "HwXwAwofBSANDwMAAg8OMAUPCxABAwACDw7wAQMPDAADCyofKgsCAw8MQAsPBPAGBR8EEAEODwfwCgQvCcANDwfwBQgPDgIwAi8CIAEMDw4C8AQG",
        "HwygAQ4PCPAIC/8EC/ADBC8EsA4PAfAHCi8EIAMPDTAMDwIgAQ8O4AEDAQACHwEgAw4PC0ACCxABDg8JDwWgEwEwCQ8FQAUfAyAHAhALDwYNDNAJ",
        "DwVQBQ4PBxAIDQgQCA8NA/AGA/8ADAHwBA4PBbAfBvAECR8EEA0PAxAfASAFDwtABQ8L8AIJAQADnwIBjwTwBwwPChAGDw3wCwEfCNANDwfwBgsP",
        "CkANDw1QCw8NAfADAx8CsAQfA/AHCg8I8AAHDwvwAwEfCDARYA4PAUAR8AAGHwcwAw8NMAsPBCABDw7wBA4PATADDg8HIAENDwgABQ8KAg8IoA0v",
        "Dg0LDQ8JBQMBIAgPDBADDwwQDw4ACg/QBw8HEBEgAw0PBUAHDwsBEAECAfADDA8EsBHwBQz/AAbwBQkPDgEADQ8CEA4PAiAFDwtACA8J8AUDDwpQ",
        "Cw8CAB9NDg8E8AcEHwEADQ8H8AwNDwTQDQ8H8AYCHwMwCw8LUAENDwzwBB9QBgkHBQMCAQAJDw3wBwoPCPAABw8L8AQODwEwCh9eH04fCfAABA8N",
        "QAMPDTALDwQgAQ8O8AQODwFABB8DAAEMDw0BAAkPBgAPC5ABDQwdDn8OCwMBDg8FAQwPCQADDwsACA8DwAUPCRAK/wUF8AMHDwnwEwr/AAfwBgoP",
        "CgANDwIQDA8DIAUPC0AKDwfwBQMPClALDwIADg8CMAsPBNAGCXANDwYDDw4B8AgCIAsPBtANDwfwBxkDMAoPCWADDQPgAQcgDQ8CQAtvDh8H8AYK",
        "DwjwAAcPC+ABBgMQDQ8CMA7/AQnAARACDw5AAw8NMAoPBCABDw7wBA4PAVAIDwsBDA8NARAMDwQADA3wAQEKDwgGCAoMDgQABw8LCQ8NAQAGDwkA",
        "Bg8FoAEAAw8LEAgKOQsPDDkLDw05CgsE8AMCDw3wEwkPCsAR8AcMDwUODwIQCw8FIAUPC0AMDwXwBQMPClALDwIADQ8DMAsPBMAGHwVgCQ8KBw8J",
        "IAQH8AIBCw0gCQ8H0A0PB/AOCQ8K8AkKDwQQDA8DQAgfDAoLDQ4/AvAFCg8I8AAHDwvgBg8HEAsPAzABDA8IQA4PAUABAqAEDAkgHwEwAw8NMAoP",
        "BSABDw7wBA4PAWANDw0PDAEgDg8BAAoE8AIJHggBQAEOHw4DEAgPBgAFCJAEDQYAAg8McAUPCDAEDwnwBQcOHRwfvB0OB/ADBw8L8BYCHh8gCg8F",
        "IAUPC0AODwPwBQMPDVoODwIADA8EMAsPBNAMDw1gBQ8NCw8FEAQfBfACDg8CEAgPCdANDwfwDgcLCPAJBQ8IEAoPBFAFDw4BIAECCg8L8AUKDwjw",
        "AAcPC+ADDwsQCg8EQAQPDUAODwHwAgUPDSANDwMwAw8NMAoPBSABDw7QBAcFAhAODwFgBx8MASABDw7wBwEGDQ4IQAgfBSAKDwXABQ8IAAEPDXAF",
        "DwgwBA8J8AICBAMH/wYHAgMB8AAGDwzwFwcfDiAKDwYgBQ8LQB8C8AEDDQIAA58CAAwPBDALDwTQAh8GUAEfDg8CIAsPDgLwAQsPBhAHDw0CwA0P",
        "B/ADAfAXDwwQCg8FYAgPCkACDg8G8AQKDwjwAAcPC/AAHhAKDwVQDQ8DMA4PAfADDg8CEAwPBDADDw0wCg8FIAEPDtAIPw0fBQFABA4fATADDwzg",
        "AQsKaQofDQMQAg0PDTAMDwPAAg8LEB8gBAsqCw8MOgsPDUrABw8LAQIwCQ8IsAECAQoPB/AABg8N8BgNDwwgCQ8HIAUPCzABH/ABAw4PCgADDwpQ",
        "Cw8CAAsPBDALDwTgCQ8NYAwfDTABDQ8L8AEHDwkQBh8NA7ANDwfwAwwf/gbgDA8BAAkPCwFgDQ8EQAcPDgHwAwoPCPAABw8L8AALDwIACQ8GUAcP",
        "CDAODwHwAwsPBhALDwUwAw8NMAsPBSABDw7QBQkKDA5PDQkBAAYfDg8DMAQPC+ACvw4EAAINLwEgDQ8C0A0OEA4PARAF/wINwAYPC1AHDwvgCg8G",
        "8AAFDw3wGAYPCyAJDwcgBQ8LMAIPDvAABA4PDAEAAw8KUAsPAgALDwUwCw8E4AIfBVAKHwlABB8G8AADDwsQBS8OA6ANDwfwAwz/Bw7gCQ8CAAgf",
        "DAFQBg8NUA4PCvADC/8EC/AACA8EAAgPDgIQARACDw0wDg8B8AMHDwkQCg8LMAMPDTALDwUgAQ8O8AMBDg8JCw4PAwofBggPBjAFDwrwAAGgAQAC",
        "DQ8KCQ8FIA4PAdAKDwEADg8KEBEgBQ8IMAQPCSARwAUPC1AGDw3gCg8G8AAFDw3wEwEwCQ8IIAgPByAFDwswAw8N4AgfCwEQAw8KUAsPAgAKDw49",
        "HwTwAAsPC1AIHwdQCQ8OAeABDw0QBA8MCQ8OA5ANDwfwAwIB8AQFDw3gBw8EAAgPDA8MAVANDwZABwwD8AML/wQM8AAHDwUACB8MAQALLh8+HwLw",
        "AwUPCxAJHwsgAw8NMAkLBSABDw7wBA4PARADAQkNAwAFDwkwBg8J8AEIlwgSDgkABg8IIB/gCQ8DAA0fByABEAUPCDAEDwkgAdAFDwtQBAkI4AoP",
        "BvAABQ8O8QQCAwKgAQ4IIAwPBSAIDwggBQ8LMAQPDNAFHwgwA58CAAp/BPAABR8BQAcfBVABDg8I8AAODxAEDw0ACg8OAoANDwfwGQUPDeAGDwUA",
        "Bw8HCA8LUAYPDfALEWALDweAAfAABQ8GAAgPDA8JAAuvA/ADAg8NEAkvCxADDw2QAQ8O8AQODwFAARADDwswBg8J8AEOrwQAAhAEDwogDw7gCA8E",
        "AA0PDA8FAAL/AAvQBQ8L8AgKDwbwAAT/CAagCR8LER8CIAgPCCAFDwswBA8L4AgFQAMaGR8ZGgIACg8GMAsPBPABDg8GQAUfBGAIHwLgDQ8BAAQP",
        "DRAMDwwBcA0PB/AZBQ8N4AYPBgAHDwgACg8HQAEODwXwEwsPB/AKBQ8HAAgPBwsPBBEQAw8NIAECAfADAQ8OEAgPCQwPCQADDw2QAQ8O8AQODwFw",
        "AQ8NMAYPCPABDQ8BYAoPBDACDwwgDw7gBw8FAA0PAx4SDw64CQ8K0Ab/DAbwAAT/CAawBx8MBg8NMAgPCCAFDwswBQ8K8AsPDlAKDwYwCw8E8AEL",
        "DwpABR8DYAEODwngDQ8CAAQPDRADHwRwDQ8H8AQR8AMFDw3gBQ8GAAcPCAACDwcRMAkPC4AR8AgLDwfwCgQPBwAIDwcCDw1ADQ8C8AkfEAgPCAEN",
        "DwYD3w7wBA4PAYAPDjAGDwfwAQ0PAWAKDwQAARABDw0QAQ8N4AYPBgANDwIFDwoBDw2wAw8K0AYNTB9MDQ8OLA4PDUwNBvAABA8OgAIfA2ABAgHA",
        "Aw4vCDAIDwggBQ8LMAYPCvALDw5QCg8GMAsPBPABBw8LQAQfA3AJDw3gBgQQAw8NIAYEgA0PB/AEB/8GDeACBQEABg8IEAMADC8eL24vCvAICw8H",
        "oBHABA8IAAcPCAALDQEwCQ8G8AkODQEACA8JAAQPDgUNPB8NXA3QAQIBIA4PATACASANDzAHDwfwAQ6vBAANDx4fLg8O4AYMBAANDwIADQ4CDw2w",
        "Aw8K8AQEDwtACA8IIAUPDPAHBA8OgAIfA/AIAg0fBDAIDwggBQ8LMAYPCvAECCEgDw4gAQIACg8GMAsPBPABElAEHwJwAwbwBAMPDdANDwfwBAf/",
        "Bg3wAwYPCDAM/wIK8AgLH44vB8ABAxAHDwgABBIBIAYPCZAR8AEIDwkQCARQCA8I8AUEnw4DCr8I8AEIlwkDAA2f8AMMDwIABAIB/wAK8AQKDwVA",
        "DA8DMAsPB/AGBA8OgAIfA/AJBx8KMAgPCCAFDwswBg8J8AMHDwsKnwsACg8GMAsPBPAJBB8C8A4DDw4wAgFwDQ8HEAECAwLQAfAEBQ8N8AMGDwkw",
        "AgFgDA8IUAEC8AgL3wfwAQcPCBAC/wMK8AEIDwmQAQ4PAvAEBA4NLB8NDA0OAwoPDh0fDi0ODwnwDwIBEA0PARABAvADDQ8CIAEPDrgKDwrwAwIP",
        "DUADDw1AAg8OAfAFBA8OgAIfA/AIAQ4PDg8GIAkPCwUDAgUPCzAGDwnwAgYfCgkMKx8rDAoACg8GMAsPBPAJBB8C8A4DDw4wC/8BCfATBQ8N8AMG",
        "DwmwBg8OAfAQCw8HkAECAfABBw8IEAIPHSwODw1sHQ4K8AEIDwmgCQ8I8AoODwGADA8C8AXqCDAMDwLwBw0PAiABDw2wAw8K8AAiCQ8GQAoPBlAL",
        "DwjwBQQPDoACHwPwCAkPCwMfAxAKbw4IBQEABw8J8AEHHwpQDw5QCg8GMAsPBPAJBB8C8A4EDw4wC/8BCcACAfAEBQ8N8AMGDwmgAQ4PBvARDA8H",
        "8A4HDwiACg8G8AwIDwkQAQ5tDh9dHgTwAQ4PAYAMDwLwBQ7fCjAMDwLwBw0PAiABDw66Cw8K4AFvDg0cHwkHBQQDAQAFDAfwBQUPDoACHwPwBwUf",
        "AwAHDw0BAAQWBwkLDU8dDwngAQofCmAPDlAKfwTwCQQfA/AOBA8OMAIB0AESwAr/Bw7wAwcPCaAKDwzwEg0PCPAOCA8IgAcPCvAMCQ8KEAH/AwTw",
        "AR8BgAwPA/AFAgEwAw8OATARMA0PA/AHDg8DIAL/AAvgBQs8HQ6vDgwKBwUC8AMFH4ACHwPwBgEODwggDA8JcAEEBgkNPw0HAbABCw4GYAEfUAsP",
        "Xg8F8AkFHwTwDgYfAfATCv8HDvADCA8KoAgOAvASDg8J8A4JDwmABA8O8AwKDwsgAgHgAQIB8AEfAYANDwPwCwwPBaAODwTwBx8EMALQAQLwCQEC",
        "AwQFBggKCw1fCvACBh8BcAMfBPAHAwowBQ4HwAEGCx8J0AECcAEaAUAB8BIBEwHwNRHwBgHwAwIEA7AB8BMaB/AOCAwIgAIMCwLwNQEbAoAbBPAK",
        "AgwLsBgD8AcUAfApAwUJHQHwAgIVAXADHATwDgHwAQMG8P/wcAHwVgHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/wcAQGBPA3AfAKAvAPIfAGAUACIAMC4AEC8AQEBgXwEAJAB2AEBqAFBPACA/AaBPA8AQrwAAcMDR4NB/ALAwYE8BIB",
        "A/ATAQXwAQcLDC0LBvAABQNwCQ8JQAELDB0LBfAJFAHwDgMNAlAFAwHgBA8IAaABCwJwAggMDQ5vDg0MCgXQAQwDIAYOAxAMDwgBoAEIDgywAgRQ",
        "Cg8LoAsvDgwEwAcOARABDA8EUAwPDgcBYAIeAqABCwIQBA4LAWACEzAFDA0ODQsEsAIKMAYPDQaQBQsOLw4NCQHACAeAAg0OHw4LA/AFAQ4PBuAN",
        "XwbwAAEKAWAIDwtgBg4vDQfQAQoDEAELDQEgBg4PDgggAg4fDQjwAAEMDwLwAA1vBtAHDwtwCA8IQARfAeABCwJQHwKQCA0ODw4MA7ABDg8JQAQv",
        "DgwLCQcFAwFgDA8NsAwPCWABDv8ACcAMDwsgDA8LAAMOHw4HgAcOLwaQAw4NUAgPCqAOTw2wAx8IIAwPC1AMLw4IAUAMHwSQAQ0PChALHw0BUAgP",
        "DCABbwSQAg4PBiAKLw0EYAE/Hi8JsAgPDgFwBl8M8AYJDw3gBgMBAAEKDwzgAQwPCWAIDwpgDA8tHwLACw8KEAQfCSAKPwQQBU8D4AMODwrwAAYE",
        "AgEAAQkPDdAJHwNgCA8IQAIEAxEODwPgDQ8KUB8BkA1PCsAIHwMwBQ6vDQsJBgQGHwSwCB8DUAQfCAMRQBEDBQsfArAFHwMQBB8EEAYNHwwCQAMN",
        "LwkDoAYfBkAIDwqgAwIBAAUfwAkPDgEQBB8DQAYPCwofDgggCB8GsAgfAxAHHwtQBw8LIAIfAgABCQ8JkAEMDw4BIAEGDR8HUAMPDgMwBQ8OsAMO",
        "DwhwEwEQBB/wBgEfBfADAh8B4AkfA1AHDwlgAjANDwTABR8DEAcfAxAEAgEJDwgQEhAMDwXwAAYfA/AFAR8BwAEODwpgCA8IkAwPA+AGHwNADg8B",
        "kAUDAQAEDwvQDA8LQAMPDgMCBAUHCAoLDW8K0AwPC1AFDw3QDQ8HwAsPCyAKDwowCB8OBCAHLwkC0AkPDgEwCA8K4AIfwAEODwcgCw8JQAYPCgAC",
        "CA4PAQACHwjQDA8MIAUfCEAGDwsgAg8OIAMPDKACDg8IUAcfCEADDw1QDg8CsAcfAbACH/AHCQ8MMAIRwA4PAwARwAwPC1AHDwmwDA8E0AoPCyAL",
        "DwpABA8KUAoPBfABDA8K8AYMDwXQBx8CUAgPCJAMDwPwAAwPC0AODwFAAwhgAw8L0AQfBEAHDwuAAgQGDQ8OAtAEHwNABQ8M0AgPCsAEHwMQBA8O",
        "ATADDB8GAAofDQPwAAEODwgwCA8K4AIf0AcPDSAFDw5ABg8KIAEIAQAKDw0B0AMfBCAIHwIwBg8LIAIPDiABDw2wBg8OAlAEHwQwAw8NUAwPA8AM",
        "DwiwAh/wBwIfAyAI/wQJwAMfBEAHDwmwDA8E0AIfAxADHwIwAg8MUAoPBfABAx8D8AUJDwfQAQ4PCFAIDwiQDA8D8AAEHwMwDg8YMA0PBlADDwvg",
        "Cw8LUAwPBZACHwbwAAsPCkAFDwzQBQ8N0AwPCSANDwVAAQofDR8JAfACBg8OASAHDwrgAh/QAQ4PBBABHwQwBg8KUAIfBPAACQ8MMAwPCTAGDwsg",
        "Ag8OMA8OwAwPCWAGDw0wAw8NUAYD0AUPDgGgAh/wCAsPCCAEH8wODw4MDQjQCQ8MQAcPDbsODwTgCQ8LIAoPCEAPDVAKDwXwAgsPCjAR4AgPCeAH",
        "Dw5QCA8Nmw4PA/ABCw8KMA4PDQ8DIAMPDgEgAw0FDwvgAx8DQAQPDgGACw8M8AEDHwIwBQ8M0AQf0AUPDgEQCQ8KYAcfDgTwBQ0PByAHDwrgAh/g",
        "CQ8LIAsPBzAGDwpQCQ8L8AECHwQgBQ8OMAYPCyACDw4wCgPABB8CYA4PAyADDw3wBwwPBqACH/AIBQ8NMA4PA2AHMAcPCvABAh8EMAf/AATgAh8C",
        "EAQPDkAOD1AKDwXwAgQfAhAC/wML4AEODwVACN8D8AEDHwIgDg8EDw0BEAIHDwkgCg8IDwvwAAoPClAKDwhwBw8OAvACDA8IMAUPDNACDAXgDQ8F",
        "EAUPDWAJLwTwBQYPDiAHDwogAWAREAIf4AMfARAIDwswBg8KUA4PBPACCg8KIAEODwQgBg8LIAIPDvAEDA8IYAkPByADDw3wBwYPDBABcAIf8AkO",
        "DwQgCw8GUAcPCyAFDwzwAgoPCjAHDwmwDA8E8AAJDwggDQ8DMA4PUAoPBfADDA8HIA4PDfwAC/AACA8LQAgPCJAMDwPwAgsPCCAODwAIDwcAAQ4I",
        "HgEAAw8LAw8L8AADHwJAAh8CUAMfBfADBQ8OMAUPDGAFDQ4fDAXwAgcPCxACHwFABQ8OCQ8OAvAFDQ8GEAcPChACjwgQAh/wAAwPBhAFDw4wBg8K",
        "QAUPDPADAx8CIAoPByAGDwsgAg8O8AQEDw4BUAYPCSADDw3wBwEfAgEvbh+ODwXQCQ8JIAgPCUAEHwYgAw8N8AIDHwEgBw8JsAwPBPAAAw8OIAkP",
        "BzANDwFACg8F8AMFDw0gDA8E8BECHwEwCA8IkAwPA/ACBQ8OIA4PAAEODQAHDxgPBgALDxMPC/ABDA8HUAkPCkABDQ8J8AUNDwUgBQ8MYAhfAvAB",
        "Ah8BEA4PAzACDg8EAAoPDPAFBw8MEAcPChACH0wODwcQAh/wAAcPCxACHwEgBg8KQAoPB/AEDA8HIAcPCiAGDwsgAg8O8AUNDwZQBQ8MIAMPDfAI",
        "Cg8HAf8GBdAEDw4gBQ8LMAQfCDACDw7wAw0PBiAHDwmwDA8E8AEMDwUQBQ8KMAwPAkAKDwXwBA4PAxAJDwbwEgwPBjAIDwiQDA8D8AMNDwUQDg8Q",
        "CA8GHhEPCwUPCQADDwvwAQYPB1ABDg8EMAkPDPAGBw8LIAUPDGADAgEAAQwPB/ACDA8FEAsPBjAMDwcQAQ0PB/AEAR8DAAcPChABDw5ACA8HEAIf",
        "8AACDwwgDg8DIAYPCkAODwLwBAcPCyAGDwsgBg8LIAIPDvAFBwwEDl0fPR9tDgPgBg8IAAJwAh+AAgHgDg0BEAMPDSABDg8JQAEf8AMHDwsgB/8A",
        "BPABBg8HEAIPDTAMDwIKDw4dDg8OHQ4PCeAJDwkQBw8I0BHwAgcPCjAI3wPwAwgPChAODxACLwUQCw8ODQEAAw8L8AEBBHAIDwxABQLwBgELAiAF",
        "DwxwASAGDwvwAgcKARAJDwggBg8MMAQPDgHwBAoHEAcPChABDw5ACA8HEAIf8AEIASANDwUgBg8KMAMPDPAFAQkBIAUPDCAGDwsgAg8O8AUBAAL/",
        "BwPgAQegAh8H8AkGATAfASADBmAfAQAR4AIKASAHDw27Dg8E8AEBBjAODzALDwMKrwngAw0CEAb/AQXwAgIKATAIDw2aDg8D8AMDDAIQDg8gDQ8J",
        "IAgfAxADDwvwCwEfBPASBa8gAw8N8AIBMAgPCSANDwNACw8J8AgHDwoQAQ8OQAgPBxACH/AGCw8HIAYPCjAHDwwD8AoDDw0gBg8LIAIPDvAIAgHw",
        "BAIB8AwCCQ4PDQXwCQQPHh/OHw4fCfAFBw8JsAwPBPAHDA8CIAsPAxEgCg8FECHwAAEgBBzLDg8F8AkIDwiQDA8D8AgODwEQCQ8DIAQPCSADDwvw",
        "BAECAUAJDwygEfAFBR9tDw4gAR/wBwYPCxAFDwpQAx8C8AcHDwoQAQ8OQAgPBxACH/AGCQ8IIAYPCjALLwgB8AgDDw4gBw8LIAMPDvA+AQgfCgHw",
        "BwT/BwnwBQcPCbAMDwTwBwoPAyALDwNACw8F8BkKDwXwCQgPCJAMDwPwCA4PARAHDwYgAg8KIAMPC/AEBP8GBfAFBQ8MUAIPDjAfAvAGBQ8MEAsP",
        "A2ALDwjwBwcPChABDw5ACA8HEAIf8AYIDwkgBg8KMA4PBw4PDQTwBwQPDiAIDwwgAx/wCgHwAALwFAMNDw0D8AYBAhAJDwdQBAMwDA8EABHwBQf/",
        "AAXwBwkPBCALDwRACw8MAfAIAgHQCg8F8AUDDw0ACA8NnA4PAwAfAvAEDg8BEAUPCDAPDCADDwzwAQEFAAT/BgXwAAMwBQ8MUAIPDjANDwPwBgQP",
        "DQADDwxwBA8OAfAGBw8KEAEPDkAIDwcQAh/wAQEEIAcPCiAGDwogAg8MAAILHwjwAAEDMAMaIAITIAMaAQAB8AMBEAQPDQoGAoAECh8OBfATAQkP",
        "DgTwAwNABw8IQAIODwQgDA8E8AMCMAcM2wwF8AcIDwYgCw8EUAcPDQLwAgEwDf8BBfACAQUAAw8NAAnfBAAfAeATIB8pCw8NOR8pCg8M8AABDA4C",
        "AQIBYAoPCHABAgHgCg4BIAUPDFACDw4wDA8E8AEFCiAD/wEG8AIJBhAHDwoQAh9MDg8HEAIf8AACDQ4CEAYPCyAGDwogBA8JIAgPDgHQAQwOAfAE",
        "CwwC8AAHDBAMTw0IAzABCl8C8AAKCDAOzS8F8AEIDwQwBg8KMAEMDwwBIAsPBfACBg0B8BYHCzAHDz4fBGAGDw0B8AACDQMgLLssBfABAg0PAwIP",
        "DQARsAEQH+ADDg0BEP8DDeACDR8FkAoPCPAIAQsfBSAFDwxQAg8OMAsPBvAABx8GEAMfXR9NDgwB8AEJDw4CAAcPChACjwgQAh/gAw0PDgMQBQ8L",
        "IAYPCiAHDwcwBgPQAgwfBBAHDAoJCAcGBQQCAVAHHwTgCB8GEAEEBwoOLwwFAAINHwkDAgwPCNABCh8CIA7vDQLwAAgfCDAEDwsgAQwPDQEwCw8F",
        "8AEGHwgBAwHwAgECAcAJHwYgBm8FcAgPDOADDg8K8BYEDg8OBAIPDfACH9AEDg8NARABMAEPCzAND0AB0AQNHwWgCg8I8AcDDB8FEAcABQ8MUAIP",
        "DjAKDwfQAQkfCgEQAh9QDA8E8AcKHwkQBw8KIAFwARACH9AGDg8NAiAFDwwgBg8KIAkPBfADBA4PDgQgCq8ODAsJCB8G4AkfCgFgAwgNHw0ODw0D",
        "IAUPC8ACDB8FMAIRkAQBAAHgAQofCEADDw0gCQ8NAkAKDwbwAAgfDAID/wYFoAIMHwgwBg8IMBEAAw9dHwnABQ4PDAEABgJADA0FEAYNC0ABBsAB",
        "CB8MAgADH/wCH8AGHw0CcAEPDDANDwHwAgcfDgSwCg8I8AYHHw0DEAsPCgafDjAKDwfABQ0fBzACH1AMDwRAAgHQAgwfCCAHDwrgAh+wAQsfCwEw",
        "BA8MIAYPCiALDwTwAQEIHw0CMAMIHwcGBwgJCgwNXwjQAwwfCLAFDC8DMAIPC7AEDg8OBFAHDgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8G",
        "0AIMHwoBAAMODWwNDw58DQ4FkAcfDgVABg8IQAQIA48EoAEJHwsBAAYPDQIwDQ8EEAYPC0AIDwigAg0fCSAE/wYBoAgfDAGQDwwwDA8B8AEEHwwC",
        "wAoPCPAFAg4PCgEgBh8MHm0ODzAJDwiwAQ4PDANAAh9QDA8EMAgPCcAFDg8OBTAHDwrgAh/ADA4GUAQPDCAGHw4MCQ0PA/ABBR8IAWAHDw0CYAEG",
        "HwnQBB8OBNAMLw4FIAEHsAMfCwJgDA8FIAQPDRABDg8D4AkPDAMgCA8OAwL/AAfAAg4PDgbABA8K8AUJDwwCUAUPCTADHwQCAVABsAYfByABCw8M",
        "ASAMDwMQBQ8KMAMfBLALDgRAARANDwMwCA8HIAcPCBABoAUfCgEgAQIBMAEPDSABDA8CMAECsAoJ4AoPCPAGBgVQCQ8OAtAIDwnABAZgAh9QDA8E",
        "MAIODwOwBQ8MAkAHDwoAAgGQAgACH8ASYAQPDCAGDl8OCgYC4AcDkAgPDQFQAw4PCPAACwoB0AgPDgIKHwjwARdwBA8OMAgPCSAHDwzwAAZAAg0P",
        "DQMNzB0I0AgLAtAEDwrwBQEGcAUPCUALDwzwBgkDUAsPCSAMDwMQBQ8KIAENDwjAEYANDwMwCA8HIAcPCOAJBkAD/wYB8AQCEUAKDwhgAQLwBgwP",
        "CtAIDwnwBgIfUAwPBEAHDwzABGAHDwoAC78SH/AGBA8MUAIEBwkNPwwGAfAJCg8LQAQfB/ARAx8EEAYODwrwCgsPBzAMDwUwDQ8F8AYCDg8J8BgI",
        "DFsMDw5bDA0E8AYFDwlAAh8E8A0BDQ8EEAwPAxAFDwoQAQwPC/AJDQ8DMAgPByAHDwjwBgINDPsCDA0B8AQL/wPwBgMfBMAIDwrwAwIBAAIfUAwP",
        "BFANDwXwBAcPCgALDp0OEh/wAwEQBA8MoAIGDB8L8AMDUAENDwgwAQgG8BIKDwkwAw4PBfAIBQ8OASADDw4BMAYPDPAHAx8E8BcJ/wIF8AMDDx4P",
        "Dj0ODQgPCnAR8AQEDwwQDA8DEAUPChAMDwwB8AQCMA0PCzoMDwcgBw8I8AwBFEABBAPwCAkEAAv/A/ACAQYgCQ8LwAcPCvACAg0LAAIfXi9eHw3w",
        "AgIABw8K4AIf8AIGDAEABA8M0AMKAfACCA4CUAQfA/ANAQgABQ0LCQcFFA8OAUAV8AYHAQADCgYwCQ8JQAEODwTwAwkHEAcPDQHwAAHwAQIJEBFQ",
        "BA8KYBHwAgEDnw0BrwfwAAUEIAoFEAwPAxAFDwoQBAoB8AQDDgYgDX8IIAcPCPAEAwZQAR8BMAUPC/AHCQ8OIVAKDwhwAvACCw8GEAEO/wAL8AEC",
        "DQ8NAQP/AwnwAQkNAQcPCuACH/ABBh8GAAUfCwkIBgQB8AwHHwYKHj0fDo0eCvAAAQsPBwZ/DgwKCAcFAwHwBggPC3ABBQJQCg8L8AIIHwMQDQ/u",
        "Hw7wAAINDwiABA8K8AkBGwECARACDwggAgAJH14fB+AEDw4SATAMDwMQBQ8KUAEC8AACDg8NIA0PA0ARIAcPCPADAw4PBVAfQAUPCvAGCR8IgAoP",
        "CPAKCx8FIAj/AAzwAAQODw0BABFgDA8EYALwAQgfBQgPCuACHwHgBh8JEAV/DgsIBAHwBgcfCAAK/wQK4AELHwUBAwQFBwkLrw0MCvABCB8HAAsO",
        "DQwLCggHBQQCQAQKA/ABCB8HIAX/Ag7gAg0PDgMEDWwNDw58DQjQAQsfAzAIDw1AAw8OYBHQBA4PCwAN/wXgAg0PDgMgDQ8DkAcPCPACBA4PDAYN",
        "DDsfSwwPDiscDQTAAgsfB5AKDwjwCAEMDw4FMAEfA8AB4AcfDAGgDA8E8AgJHwgACA8K4AIfAcABCR8JIAESAwUHCQwOTwsGAfACCB8IEBFgBQ8O",
        "AWAR0AMNDw4EYAQPDQABAwUGCAoMDR8M4AEKHwcAAr8MCgcEAfABAQofB0ANDwfQAQLQBQ4PDQIABP8ECcADDQ8OBDABDg8FUA0PBPAFBR8KEBxr",
        "DQ8NewwN0AQODw4EMA0PA5AHDwjwAQcfCwEG/wYEsAMODw4GoAoPCPAHBQ4PDgNQCQ8K8AwEHwoBsAwPBPAGAgwfBxAI/wQBwAsfBsACBgkNPwsF",
        "4AofB6ABDQ8H8AcGDg8NA3AHDwqQAwTQAw0fBhABEgMUBQcICgwNXw0JBNALHwZQBw8N8A0IHwsBEAECAVAFDwpwEbAGHwwCQAkPDGAIDwnwBAkf",
        "CaABDg8E8AcFHw0DQA3fCfAACh8JEAECATAfQAUPCjABAgGwAQ0MA7ALDwnwBwcPCwFgBR8B8AwY0A0PBfAFAQ4PDgQgCR7tHg8CwAMNA/ACAgcN",
        "HwrgBg8GsAgPDfAIBg8LAYALDwfwCgMODQPgAQMFCQwfDgLQAw4EYAIfBPAMBA8IwAUPC/AGAgwHUAMfBGAFDw3wBAkOBrAKDwrwCAMOCgFQDcwN",
        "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",
        "cAEQAR8JYAkfB+ABkAIODweQCA8N8AUDCwoQCg9+DwMQBQsJ8AgHDwtgDg8D8AsBgAEwCw8H8AsNDwVQHwPwBQsPDfsADB8B4K8ACA8IkAEf0I8O",
        "YAkPCPANCw8DYAe/CfAJBB8B8A4fAUAIDwnwDgwPBzABCh8GYAsPBvABAQ0PC/AhAR8FcAwPDQHwCgcPDgKBBB8D8AQDDw7wAAcPC/ADATABHwNQ",
        "Dg8D8BoLDwfwBAELAjAKDwdQHwPwBQsPBfABHwHgASAEDw0gAQAIDwiQAR/QDg0cDg8NDB1gBg8L8A0LDwNgAb8E8AkEHwHwDh8BQAgPng8G8AMK",
        "DwgwDB8FcAoPB/ACAg4PB/AEAQIB8AkBHwJwAwwB8AUHBkAN3wjwAggHAw8O8AAHDwrwAgQOAzALDwZQDg8D8AYCDQLwAQsPB/ADAQsPDDAIDwhQ",
        "HwPwBQsPBfABHwHwAwQPDUAIDwiQAR/wAgwPAxACAVADDw5wIaALDUwODw08HRAMDwZhEvAKBB8B8A0BHwJACL8G8AMJDwowAw0EgAoPCPADBv8I",
        "BfAJAR8C8A8JDw4CMAbPDQLwAQkfBQ8O8AAHDwrwAQUfCjAJDwlQDg8D8AUCDQ8L8AELDwfwAgELHwUwBw8JUB8D8AULDwXwAR8B8AMEDw1ACA8O",
        "rB8B8AEMDwMAAv8FCaAL3w4QCA8J8AYTApEFHwJxAhPwAgIfAkAIDwlwAQIB8AMIDwvwAAkPCfAEC/8HBfAJAR8C8A0CDB8IQAEODweAEfAAAQof",
        "CAIPDvAABw8K8AAHHwsBMAcPClAODwPwBAINDw4TAuELDwgBAgHQAg0fBUAHDwlQHwPwBQz/BQHwAwQPDUAJ7wHwAQwPAwACDw5tDg8OfQ4JoAIB",
        "QAwPAzABAhAEDw3wBgv/CgvwAgIcA0AIDwnwDgf/BArwBAMfBPACAQIB8AkCHwLwDAYODw4EYAgPDfAKBA0fBgADH/4BDwrQAQsfClAGnwPwAwUO",
        "Dw0CAA3/BQPABQ4PDgRQB58D8AUMDVwNH4wNDgLwAwQPDUARMAkPCVAB8AIMDwOgCg8I8AwMDwNwAh8B8AUL/woL8AsIDwnwDgcP/gML8AUKDwvw",
        "HgMfA/AKAQwfCwJwAh8E8AgEHw0EEAP/BArAAQ0fB2AHnwPwAgkfDAEQDf8FA8AMDw0CYAefA/ANAR8D8A4EDw6gAx8B8AgMDwSgCA8K8AwNDwSA",
        "HwTwBQIB8AgBAvALCQ8K8DkDHwPwHQQfBfALCg4FoA0PCvAJCwoBMAHwAwHQBg4EcAGAAfADCA8IMAIB8AIBAgHAAggBcAGAAfAPCg8K8A4FHrAe",
        "BfAIDg8FoAcPDPAMHAWADQwF8DwIDAnwOg0PB/AdAhcC8AwBsAkMCvA0AfAYA/BOBQwJAfAcAvDfAwHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wKBHwQiHwlRHwaAEG4CECAfAJAhcB8BADB7AHCgYAA4AR8AkGHgHwDgYfEAIH8BIC",
        "HwNABgTAFPAABR8BAAYgBgHQBPABCw8JEAEIAeACBfAJBw4M8AoDEfAIEQPwAB4F8BcCHwMwAR8CgAQPDfACCg0JAAEMBfATBw8O8AMCHAKwAQsP",
        "BcAHTw4I8AcFHwFgAh4vDQfwAAMeARAJHg8OCSAJDwkIDgVgBA0I8AkFDw7wDwQPDgADDQ8GkAQMDg8ODATwAAEfAQMMAQADHwoBgAEJDwwB4AQf",
        "AAkPBQAHDw4IAZABCg8E8AAKDwgQCQ8OB8AGDg8CoAMJApAGDwywBQSw/w7wAA4PBNALDi8LAvACAR8CQB8CgAQPDPACCg8JAAwfCIAGDA4fDgwI",
        "AfAABg8NIAECAcACHwGwBB8OAbALbwPwBgQfcAVvBOABDg8HEA1PBRAIDwkNHwZABi8DoAMIAZAEDw2gAgkH8AEEDw4AAQwPDgKADE8OAfAAHwEO",
        "DwkABA0fDQRgAgwfDgTgAw8OAAsPDgEJDh8NBXAEDh8M8AAJDwcAAQgOHw0DgAELLwegDB8JAnAFDwuAAQYNDw2w/w7wAA0PBBACBYABXwnwAx8B",
        "QA7PDPACCQ8IAAMMHwpgAX8K8AAFDwwgA/8CAcAGHwqwBAMCAQACDg8F8AYDH3ACAwEQAQ0PB/AACQ8MEAQCAQAKDwcQCA8IAQsfBiAHHw4GoAEN",
        "Dw4HAXAEDw2AAgovA/AAAw8NEAEODwqADg8GAAEMDwXwAB8ABR8DEAcOHwZABA4fCgLwAAMPDgACDg8IAAEHDh8KAUAILwgB8AAJDwcgAQgOHwdg",
        "Aw0fCwOgAgk/B2AFDwtwBw4vDgSgAgHwCgEC8AANDwMAAQwOA3ABBAIBAAgPC/ADHwFADg+dDg8L8AIJDwcgCB8IUAIPDgIgBR8B4AUPDCADH94f",
        "4AofAvABDA8G8AYDH9AKDwfwAAIfAUAIDwcQCA8IEAgfBAAHHwoBsAMLLw4FYAQPDWABCT8MBPAAAw8NIAUfAnAODwQQBw8I8AAfEAsPCyACDB8H",
        "IAQODw4F8AIDDw4QBw8OARABCR8NAiAJHwwD8AIJDwdAAgwfCkAEDg8OBuABBw4fDANABQ8LUAMMHw4KBPArDA8DAAEMDw0BsAUPC/ADHwFADg8C",
        "gAQPC/ACCQ8HMAcfBUACDw1ADA8E4AUPDDAB0AIf4AEODwnwAQwPBvAGAx/QCg8H8AENDwVACA8HEAgPCCAIDw4IHwjwAAIJDh8LAkAEDw1QBQ0f",
        "DggC8AIDDw0wDQ8JcA4PBBAFDwrwAB8QAx8DMAsfBwADDg8NAvADAw8OIA0PCDAGHw4DAAofCfAECQ8HYAgfCyAEHw0C8AIBCC8GMAUPCzABCS8I",
        "AfAEBQ79AA4E8AUMDwMQAg4PCbAFDwvwAx8BQA4PAoAEDwvwAgkPB0AJDw4BMAIPDUAKDwbgBQ8M8AMCH/AACB8B8AAMDwbwBgMf0AoPB/ABCQ8I",
        "QAgPBxAIDwgwCi8I8AMBCR8OBTAEDw0wAQofDgcB8AQDDw0wBg8OcA4PBBADDwvwAB8gCw8IQAsfBg0PDQLwBAMPDiAGDw5ABA4PDgwfBvAFCQ8H",
        "cAUfCgADDg8MAfAFAgsfCCAFDwsgAgwfCQLwBgT/AgPwBQwPAyAEHwQgAmAFDwvwAx8BQA4PAoAEDwvwAgkPB1AMDwgwAg8NQAgPCOAFDwzwAwIf",
        "8AABHwbwAAwPBvAGAx/QCg8H8AEGDwtACA8HEAgPCDABHwzwBgMMHwggBA8NIAINHwkB8AYDDw0wAR8DYA4PBBADDwzwAB8gBQ8OUAsvDgLwBQMP",
        "DiABDg8FQAINLwXwBgkPB4AEHwkODwwB8AgHHwoQBQ8LEAMODw0E8AgDDw7QHwPwBQwPAzAJDwwgDANQBQ8L8AMfAUAODwKABA8L8AIJDwdQBQ8O",
        "MAIPDUAHDgfgBQ8M8AMCH/ABCw8K8AAMDwbwBgMf3Q4PB/ABBA8NQAgPBxAIDwgwCS8C8AcIHwoQBA8NEAMODw0D8AgDDw1ADA8HYA4PBBACDw3w",
        "AB8gAQ4PBFAMHwTwBgMPDjAJDwlQBx8M8AIHASAJDweQBS8NAfAKAw4PCgAFDwsABA4PCwHwCQMPDtAfA/AFDA8DMAEODwUAAw8LUAUPC/ADHwFA",
        "Dg8CgAQPC/ACCQ8HYA0PBSACDw1AAwHwAAUPDPADAh/wAQcPDvAADA8G8AYD/wIH8AECH0AIDwcQCA8IIAQfCg8L8AgEDg8KAAQPDQADDg8KAfAE",
        "CQQgAw8NQAcPC2AODwQQAg8KoAkCIB8wCg8JQAEOHwnwAQIKIAMPDjAEDw5AAj8H8AAGDwggCQ8HoAofBPAMAg4PCAUPCgMODwjwCwMPDtAfA/AA",
        "BAggDA8DQAcPDAAJDwdQBQ8L0AUIIB8BQA4PAoAEDwvAAQsgCQ8HEAMBIAcPCiACDw1AA8ADIAUPDEACAbACH/ABBB8C4AwPBvAGAx/QCg8H8AIf",
        "ATAIDwcQCA8IIAwPCAEODwTwCAINDwgDDwwBDQ8I8AUFDw0BEAMPDUAEDw5gDg8EEAECoAQPCyAfMAYPDEAIDw0fA/AADA8FEAMPDjABHwMwDA8M",
        "Bh8D4AcfAhAJDweQAg4fCfANAw4PCg8LDQ8I8AwDDw7QHwPgAQ4PAhAMDwNAAQ4PBA4PASADEAUPC8ACDg8CEB8BQA4PAoAEDwvACw8GEAkPBxAL",
        "DQMQAg8OIAIPDTAEDgigBA4CEAUPDEAN/wDwAh8G4QwPBvAGAx/QCg8H8AIODwIwCA8HEAgPCBAEDw4BAAYPDPAJAg0PCA8MCw8J8AYCDg8JEAMP",
        "DUACHwFQDg8E4AQfBBAfMAMfMAIfBAkPDPAACQ8OAQADDw5ACw8GIAUPDgIACw8L8AAMDwkQCQ8HkAsPDB8D8AICAYAETwiQAQLwAQP/AgPwAAoP",
        "ChAMDwNQCA8ODwkgAg8KAAUPC9AMDwkQHwEQAwEA3wwQAZAHDw4QCQ8HAAIvCBAODwEQAg8NIAUfDKALDwsQBQ8MQA0Pzh/wAg3/AwbwAAkEMAMf",
        "0AoPB/ACDX8HEAgPCBAKDwYgDQ8E0BIBcAIOPwqAARKwBB8DAAMPDVAfA1AODwTwAAkPCxAfQB8CIAgPCgABDg8F8AANDwcAAw8OQAcPCSANDwcQ",
        "Ah8F4AIfAgAJDweABA8OAgsPCvAC/w4B8AADH9wfA/AAAg4PAgAMDwNQAy8CIAUPCgAFDwvQAx8BAB8BAAIeCA4NrA0MBw0MoAwPBgAJDwcQAgkf",
        "DAILDwQQAg8NEAcfCgGgAh8EAAUPDEABwAIf8AIL/wMG4AcfBiADH9AKDwfwAgwPDj0ODwcQCA8IAAEPDjAHDwrQCP8MCMAIDwsAAw8NIAUQDQ8F",
        "UA4PBPAAAQ0PAwAfQA0PBSAODwMQBw8M8AADDw4AAw8OQAQPDBAFDw4BIAgPDPAACQ8IAAkPB4AMDwcABB8C8AEfvh++HwHwAAMPDtAfA/ABBw8I",
        "AAwPA2AODwowCQ8GAAUPC+AJDwcAHwEABg4fDgagBg4vBpAEDwwACQ8HMAMMDw4MDwYQAg8NAQofCNAHDwwABQ8M8AMCH/ACCQ8L4AwPBuADDR8I",
        "EAP/AgfwAgwPBTAIDwcQCA8IAAYPCDACDw4BwAgOvR+9DgjAAQ4PAgMPDRAGDwcACw8GUA4PBPABBg8JAA4PIAUACw8HEAUPDCABDg8E8AAKDwUC",
        "Dw4QAgoAAR8QCw8GMAEODwPgAR4ACQ8HEAwDMAQPDgEQDA8I8AEBsAUPC8AB8AEDDw7QHwPwAQEODQAMDwMABAMgAx8GMA0PAQAFDwvgAg8NAA4P",
        "AQABAAYNHw0EYAQNLwoEsAwPAgkPBxACIAgvCBACDw4NDw4E8AAMDwMEDwwQBfAAAh/wAggPDOAMDwbwAAEJHwkAAx/cDg8H8AILDwUwCA8HEAgP",
        "CAAKDwRADA8F8AoEDw7wDAcPCQMPDQABDg8IAAoPB1AODwTwAg0OAA4PEAcPBQkPCBAJDwcwCA8K8AACDwsCDw4QCg8GAA4PEg8OAUAIDwrwAAgP",
        "BQkPBwAHDwwwCQ8HIAUPDvAOBQ8L8A8DDw7QHwPwAgcPBAwPAwALDgMQCh8JIAMPCxAFDwvwAAoPAw4PAQAKBxAFDR8JMAEKLwkC0AQPGA8HAAcN",
        "AiADDQ8JEAIvCgHwAQUPCQQPDAADDwngAh/wAgYPDeAMDwbwAgUODwkDH9AKDwfwAgsPBTAIDwcQCA8IAB5QCA8J4AgDgAQPDvAMAR4DDw0ACA8M",
        "EAkPCFAODwTwAgYPBQ4PAAIeAggPCRAODwIwAh8B8AAKDwMPDgAEDw0BAAsPBQgPCVACHwLgAg8KCA8HAg4PAwoGEB4BMA4PA/ADAQJwBQ8LgBHg",
        "AwEgBB/dHwMgAQTAAQ8IDA8DBA8MEAQPDg8MIAgPBhAFDwvwAAMPBw4PAQQPDgEgCB8MAgACDR8KAvABDQwIDwcCDg8DMAUPChACHwbwBA0OBA8M",
        "AAsPBhHAAh/wAgYPDuAMDwbwAwMODwwf0AoPB/ACCg8GMAgPBxAIzw7QCh8LA2AEDw7wDQgPBw8NAw8OAhAIDwlQDg8E8AIBDgkNDwALDwcABw8K",
        "AAMPDVAMDwXwAAQPBw8OAQ0PAxAJDwYNDwNgCw8I8AALDggPBwwPBwgPDgEEDwlACg8I8AMG/wYH0AENDwoDAAX/AgQABQsfAsALDQsPBA0PAxAM",
        "DwQODwEQHgEQBQ8L8AENDA0PAg0PBEADDQ8OCA4PDQTwAwcPCQ8HCg8HQAUPCxACDw3wBQcPBw8MBQ8MAAj/AfACBR/gDA8G8AQDDS/QCg8H8AIK",
        "DwYwCA8HEAgPDp0OBtADCi8HUAUPDiAFCx4fHg0MA+ABDgsPDg0PBSAIDwlQDg8E8AMKDQwPBw8LEAYPCwAGDwpQBw8K8AENCw8OCg8HIAgPCw8N",
        "cAUPDvAABQ8LDw4PCwABDg8JCg8EQAYPDPADBB9sDQ8OfA4PBtAEDS8LAwHwAAEGDT8IwAUPDA8LDwcQCA8KAAsPBAAEDwkgBQ8L8AEHDw0PCg8I",
        "YAEKLwoB8AQCDwwPDA8MIAECAAQPCxACDw0AAQPwAgEPCw8NHgIACB5NHw5NDg8B8AEEHwHQDA8G8AUCDh/eHwjwAgoPBjAIDwcQCA8I8AwCCx8L",
        "QAMXEAKfBPAACj8HMAcPClAODwTwAwQPDh8NARAFDwwACQ8HUAIPDgHwAAc/CjAGLwkgDW8F8AAOLw0BEAUfHlADH/ADBA8NYAUPC3ALDwbwAAQK",
        "LwkBQAcPDVAEDC8LBgHQAT8LEAQPDgIACA8GEBIgBQ8L8AECPwoQAVAHLwTwBgwvDQEgBQ4FBA8LEAIPDQIdAfACCj8GkB8C8AkE/wMG8AYE/wII",
        "8AIJD14PBxAIDwjwDggfCIADHwMBEAECBAYC8AAFLwpABg8KUA4PBPAEDh8OAyAF7wXwAAIvDEAFDwsEAyAIDw4dHg0B8AAKHw4CMAofCWAfA/AC",
        "BA8NYAUPC3ALDwbwAgIKHw4FMAYPDDABCh8OCALwAgwfDAEQDA8GEAYPCGAFDwvwAg0fDBADDgQwBh8KDw4C8AUHLwMwCg8HBA8LEAIPDQAMDwnw",
        "AgUvCVAEASAfAgABCQTwBQT/AwbwBwcPDdAR8AIJfwcQCA8IMAMbHAkB8AQGHwRwAw8O8AkBHw5QBg8LUA4PBPAECx8EMAQfnR4MAfABDQ8OAUAE",
        "DwxABA8M8AYGHwhAAx8FYAwPBfACBA8NYAUPC3ALDwbwBAMMHwggBQ8LIAMOHwcB8AQIHwQgAgggBQ8KYAUPC/ACCh8CEAoPDgMQBB8EAAgPDQHw",
        "BAQfCDABHwIEDwsQAg8NAAMfA/ABAR8NYB4DEB8CAAcPDPAFAx8B0AwPBvAIDA8H8BEJDwcwCA8HEAgPCDAHTw3wBQoPC3ADDw7wBREgCw8NIAEC",
        "AAYPC1AODwTwAAEgBh8gAQAEDw3wCwEgCQ8OIAEQAw8NQAEfAfABERACHwcQAQIQCw8IYAoPBxAB4AQPDWAFDwtwCw8G8AYHHwoBAAUPCxAGHwwC",
        "8AYEHwRwBA8MBA9eHx4LoBEQBh8BABELDw0BAg4PBSALDwvwBQ4PBzAGDwsABA8LEAIPDRAJDwvwAgwPDFAEDw4BEB8CEA0PBfAEAx8B0AwPBvAI",
        "Aw8OAvAQCQ8HMAgPBxAIDwgwAwIBAAMODwTwBAEfA2ADDw7wBQqvDAAGDwtQDg8E8AAMnwIEDw7wCgKvBAACDw5QDA8E8AEHrwMABR9uXwLQBP8G",
        "BvAHAw0PCwAFDwsABR8H8AUOLR8OHQtAAw8NBK8LoAiPDAENDwkLDwkwAQ4PBvAADQ4dHw4NDgoADQ8FAAQPCxACDw0QAQ4PBMAOLQ4fLQwQCQ8J",
        "IB8CEAUPDfAEAx8B0AwPBvAAAxFQCg8J8AABAtAJDwcwCA8HEAgPCIAKDwfwBQsPB2ADDw7wBQoOLQ4fLQ4MAAUPC1AODwTwAAsNLB8NDB0CAw8O",
        "8AoCDj0fLQ4EAAIPDlAJDwfwAQcOLQ4PDi0OAxAN3wLQBB9sDQ8OfA4PBvAIAQwPCgUPCwQfBfAGjwtAAh8RQAUPCwABAqAIHRwfDQwNCwADLw1Q",
        "BQ8OAeANfwsFDw0QBA8LEAIPDSAIDwvAnwwAAQ4PAyAfAiANDwXwAwMfAdAMDwbwAP8OAcAJDwcwCA8HEAgPCIAHDwnwBQcPC2ADDw7wCgQPDVAF",
        "DwxQDg8E8AUfQAMPDvAPAw8OUAEfUAYPCvAGCQ8HYAkPCZABAuAEDw1gBQ8LcAsPBuABgAELDwwPDB4EkAGwASAMDwMQAQIBIAEfAVAFDwvwAx8B",
        "QAcfBGAMDwngASAJDwcQAQwPBxAEDwsQAg8NIAIfA7ABIAUPDCABAAYPDTAfAiAGDwvwAwMfAdAMDwbwAP8OAcAJDwcwCA8HEAgPCIAGDwrwBQUP",
        "DWADDw7wCgQPDVAFDwxQDg8E8AUfQAMPDvAPAw8OYB9QAg8O8AYJDwdgBQ8N8AsEDw1gBQ8LcAsPBuAIDw59Dk8OjQ4PCvAADA8DIApvAlAFDwvw",
        "Ax8BUAwPBWAEHwLwAgkPByAIDQEQBA8LEAIPDTALDgXwAAUPDEANDwYwHwIgAR8C8AIEHwLRDA8G8AADAhFQBA8OAbAhA9AJDwcwCA8HEAgPCIAF",
        "DwvwBQQPDmADDw7wCgQPDVAFDwxQDg8E8AUfQAQPDvAPAw8OYB9gDg8C8AUJDwdgAR8C8AoEDw1gBQ8LcAsPBuAI/wwK8AAMDwMgCg5NDgRQBQ8L",
        "8AMfAVAFvwnwAgkPB3AEDwsQAg8NMAMB8AEFDwwwBQ8OQB8CMAsPB/ACBP8DBvALDQ8F8A4JHz4fBxAIH44fDPAFAx9gAw8O8AoEDw1QBp8E8AUf",
        "QAQvLg0LCgkGBALwBAMPDiACARAfYAsPBfAFCQ8HcAwPBvAKBB9tDh99HwbgEaAFDwywAQLwAAwPA/ACBQ8L8AMfAWAMDw5tDg0C8AIJDwdwBQ8L",
        "EAMPDfAHBQ8MMAoPB0AfAjAHDwnwAgX/AwfwCwkPCvAOCn8IEAnPDvAFAq8O8AoEDw5QBw9+DwXwBR8BMAUPHp8NCgYC8AADDw4gDd8J8AUKDwdw",
        "CQ8J8AoG/wYH8AwFDwzwDg0PA/ACBQ8M8AMfAWAFDw3wDAkPB3AFDwwQAw8O8AcFDwxABAFAHwIwAgTwAxHwARHwCwYPDgHwDQIBUAIEEBGwAfAF",
        "Ar/wCgUPDlAB8A8BHwGQAQIDBQYJDD8E8AADDw4gDd8N8AUKDwhwBw8N8AoBAvAEEfAMBg8N8A4NDwTwAgYPDPADHwJgAQ4PBPALCQ8IcAYPDRAE",
        "H/AHBg8NoAEfAvA5AwoIAvBkBR3wFgIdAvABAQULB/ABBB8gAdAB8AUJDAhwBAgF8D4FCwrwDg4PBfACBgwL8AIBHwNwCgwG8AsJDQhwAxcQAhfw",
        "BwYdoAIbA/D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//B0EgGwARPwEBHw//DvCS4L",
        "AjALDwawBA8N0AYNHgwEsB8D8A0KCwUACATQAgmwAQOgAuABsAQHApAECgLAAwSgAQTwGwEWAfAAARYB8DMIAbAR8AAB8AsBArABGgFgBgoFEAkK",
        "A3AaAvAAGwTwARsC8AcDIAsKBcAFCgHwBAELLQwFkAHgDj8KMAoPDbsMDwvQCj8NEAEDcA4PAmABBvAEDQ8GBR8JAaAGDg8HoAoNARAIDh8NBgAB",
        "DgsCsAYNsAwfCwVgAQ0PDgagBw8MoAsPCgKgAQgMDk8ODQwIAfAAAx8D8AADHwLwEAENHh8OCwLwCQoPDQGADj8MA7ADH/4JHw7AHwFgCg8HEAwP",
        "BHAfAvAADQ8F8AEfAvAGBA8HAAYvDggCYAIIDh8I0AwJAyAEXwFgAQkOAdADAgAGDwwwCv8AC9ACAQAEHxAJDwoCUA4PAVAFDg8F8AMMDwUGDh8N",
        "AoAJLwuQAx8IEAxPAgkfDgWAAQofCZABBgsvDQZABAgOHwoBYAEKHw4DgAQOLweQCL8NAeACHwTxAAQfAeAHDQnQBG8L8AkHHwwBYANfC7AD/w0O",
        "wL8GEAy/AfAADP8FAeACGDAJHwcAAwcMHw4IASABCT8LBsAFLwwGAAMEAhEODwJAAQgOHwbwAQQPDDAJDwYwAQ8NQAUPC/ABAR8AAQsvB0ANDwEw",
        "AgsfDgfwAwwPBQABCR8OBVABDB8NBbAIHwIABAIRDA8HAAYOHwhgAg0fDQPAAQcNHwwCEAgPBgIKHw0CQAINHwoCoAEIDh8LAXALDwsDQQIDBx8F",
        "4AH/BgHgBw8KQAgJA1ADBQMiCA8N8AoFHwlgAgQCAQAHDw2wAQIBsB+wAQLADg98Dg8GEAsPDXwfAfAACw8O/QEfAeADDw5ABx8FIAMKHw0EAQcO",
        "HwsFAeACBwsvDQcBIA0PAyABCA4fDATwAgQPDDAJDwYwAQ8NQAUPC/ABAR8gAwofDAIgDQ8BIAgfDgcB8AQMDwUgBA4fBTABDB8KAcABDg8IQAYP",
        "ChACCx8JQAINHwnwAgcODw4HDR8LEAUODw0CIAENHwbgAgsfDgNgCw8HgAoPCeAB/wYB4AcPCkANDwSwBA8O8AsGHwWgAw8O8Asf8AsODwFgCg8G",
        "EAsPBHAfAfAACw8F8AEfAeACDw4wBwgJDw4CMAMMHw4fCgPwBQEFCx8OBhANDwMAAggOHwsE8AQEDwwwCQ8GMAEPDUAFDwvwAQEfQAQNDw4DEA0P",
        "AQABCx8IAfAGDA8FMAIMHwYQAQwfB/AABw8NQAQPDDAIHwggAg0fBvAEAgwvDgYwAg0PDQEQCw8OBPACBx8OA1ALDweABg8L4AEfA/AAAx8B4AYf",
        "Th8EsAQPDvAMCg8NoAMPDvALH/ALDg8BYAoPBhALDwRwHwHwAAsPBfABHwHgAQ8OMA0PAwgPDFALLwTwAgJgAwkfCQANDwMFLwkD8AYEDwwwCQ8G",
        "MAEPDUAFDwvwAQEfYAgfBQANDwECDA8MAvABAlAMDwVAAQwfBAALHwXwAQEfAzACDw5ABx8GAAEMDw4E8AQECz8DUAINDwwBCh8E8AQEDg8OAkAL",
        "DweABA8N4AEfA/AAAx8B4AaPA7AEDw7wAQYHAnACDg8FkAMPDvALH5AB8AAODwFgCg8GEAsPBHAfAfAACw8N/AEfAeABfwIADA8HMAoPDgwPDAHw",
        "AQwOBwFQAwoEAA0PAwEMBwFQBQsK4AQPDDAJ/wAL8AEBH3AFDg8EDA8BDQ8J8AMLDgcBIAwPBVABDA8OCR8F8AMMDwdAHwFABx8FCw8OBPACAQYM",
        "Hw4ICg8MYAENDw4fBvAGBA4PDEALDweAAw8O4AEfA/AAAx8B4AYPCkANDwOwBA8O8AENDwVAARYABw8MkAMPDtACEAcPfh+OHwHgDg8BYAoPBhAL",
        "DwRwHwHwAAv/BQHgAR89HwIAAw8OAQABCw8MAgAJDw0B4AUvDgcwBAwBEA0PAxALBzAFDS8E0AQPDDAJDww6Cw8OSgwPC/ABAR+ABB4NDgwPB/AD",
        "Ai8OCQIADA8FYAIOLwfwBAcPCkAODwJQCT8F8AMKHw0GAQABDQ8HYAMvB/AIBB8IMAsPB4ACDw3gAR8D8AADHwHgBg8KQA0PA7AEDw7wAQwPBUAC",
        "HwABHwKAAw8OwAUPBwAH/wYB4A4Pew4PBhALDwx7HwHwAAsPBfABHwHgAQ8OMA0PAhAHDwkACw8KMAkPC/AAAQcNHwwCAAMODwYQDQ8DAAINDwgA",
        "AQofDgkD4AQPDDAJDwYwAQ8NQAUPC/ABAR8QEgFABD8HUAECwAhPCg0PBXAGHwvwBQMPDUANDwNgDB8H8AQBDg8DMAMPDgFgCx8B8AkJDw4BIAsP",
        "B4ABBPAAAR8D8AADHwHgBg8KQA0PA1AECgEgBA8O8AEMD24fEAwPBoADDw7ACx8IEXAfgAEC8AAOrwYQC78B8AALDwXwAR8B4AEPDjANDwIgDQ8L",
        "DwpQDA8I8AIFDB8IDg8HIA0PAxABDA8LDg8NBgHwAQQPDDAJDwYwAQ8NQAUPC/ABAR8QCv8FArADDw4ECz8FcAkfDfAFAR8BMA0PA2AMHwXwBQYP",
        "DEAKDwhQBC8J8AkBDQ8IIAsPB/ALAR8D8AADHwHgBg8KQA0PA1ALDwogBA8O8AEMnxAHDwmAAw8O0AcfB4Af8AsODwFgCg8GEAsPBHAfAfAACw8F",
        "8AEfAeABDw4wDQ8CIAcfC2ACDg8E8AMHLwcwDg8DIAEOHwjwAQMQBA8MMAkPBjABDw1ABQ8L0AEQAR8QCSxbHwxLLA0CsAMPDhADCx8FYAI/BvAF",
        "DQ8DMAwPBFAFLw3wAgIgDA8FMAMPDlALDwsfAvAJBg8OARALDwfwCwEfA/AAAx8B4AYPCkANDwNABB8EIAQPDvABDA8FQAIfEAUPC4ADDw7gBR8F",
        "cB+wAdAODwFgCg8GEAsPBHAfAfAADP8FAeABDw4wDQ8CIAEOvwvwBAMNDwowDg8EIAgPDQPwAQMPChQPDDAJDw1LDw5LDA8LwAEPCgQBH7ANDwHw",
        "BgMPDjAMDwVgCg8KCQ8N8AUKDwUwDA8EUA0PBw4PBvAB3wQwAw8OAQwPCPAKDQ8IEAsPB/ALAR8D8AADHwHgBg8KQA0PA0AMDwswBA8O8AEMDwVA",
        "Ah8QAs8O8AAGH34frg8I0A4PAWAKDwYQCw8EcB8B8AAMDv0DDgLgAQ8OMA0PAjAJDw16GwLQAgFAAg0PCSASARAHDwwCQAECAZAHLw0PDBAHCwz/",
        "AAwHC6AELw4fsA4PAfAGAw8OMAwPBVAEDw4SHwTwBAgPBjALDwVABw8NAAcPDfABDTwODw5MDQgwCQ8IAAUPDfAKBw8OEAsPB/ALAR8D8AADHwHg",
        "Bg8KQA0PAzAFHwMwBA8O8AEMDwVAAh8gH40ODw7wAQr/BwjQDg8BYAoPBhALDwRwHwHwAwMLCVARUAECAeABDw4wDQ8CMAQPCvAIAv8OA6ADCA4f",
        "DgUCLwkBMAETUAUOHwmQAQUJDS8KAwAFClkKFQkKSRoDwAMPDjAMDwVQDA8IEAsPCfAEBw8IMAsPBUAODwYAAQ4PA/AFBA8NoA4PAhAODwTwCQEf",
        "AwALDwfwCwEfA/AAAx8B4AYPCkANDwMgAg4PCUAEDw7wAQwPBUACHyAODwJwAw8O8AEBDg8FQAEfoAEC0L8GEAy/AfADBA8MQAQNCVAJDwngAQ8O",
        "MA0PAjABDw7wCAIMG1oODwtaDQ8MWhsMAtAILwsFCR8MAyACDw4wAQofDggC0AU/F28OEAt/A8ADDw4wDA8FAQggAw8OARAGDw7wBAYPCTALDwUw",
        "BQ8NIAkPCfAAAQMwDg8EUAQQAw8MIAoPCfAKCw8IAAsPB/ALAR8E8QAEHwHgBg8KQA0PAyALDw0BQAQPDvABDA8FQAIfIA0PA3ADDw7wAggPDUAB",
        "HwHwCQENHFssBhALHGscDQKwBQMCASADDwtACR8CQAgPCOABDw4wDQ8CDA0sH6wNDgTwBAoPBFAJDwXwCAQPDg0PDQADDA8OBRABDw0gBA0PDgcB",
        "8AABHwcNCQcPBDAMDhALD0AJDwPAAw8OMAwPBgwPBRAIDwkgAR8D8AMFDwowCw8GFRALDwUgBA8O4AELDwYgFQIwAQsPAwAHDwcgBQ8M8AoHDwsA",
        "Cw8H8AsB/wYB4AYPCkANDwMQBh8DUAQPDvABDA8FQAIfIAwPBHADDw7wAgIPDgIwAh8C8DMOPx4NDw4JBwYEAgENDwdABw8H4AEPDjANDwIN/wME",
        "sAECAUAKDwRQCQ8FQAECAfAABA8MAAYLIAYfBQABDw0QBR8JAfACAR8QAgcPBDAMDhALD0AJDwPAAw8OMAwPBQwPDgEADg8CMAwPB/ADBB8+HwoP",
        "DhEPDkAODwPQAgwfCCAMDwQgAwsPDQAKDwIgAh/gAgMSYQUPDgELDweBAgMC4AH/BgHgBo8DEAcPB2AEDw7wAQwPBUACHyALDwVwAw8O8AMEUAEU",
        "AfAyAU0OjwYHDwxABw8H4AF/AhEgBw8HoBGwBP8KBPAABA8MEAEwBA4PBAEPDQAFDw4F8AQBHyAHDwQwDA4QCw9ACQ8DwAMPDjAMDwUDHwkFDwtA",
        "CQ8K8AMDfwcNDwkFDwpACw8H8AAHHwkQCw8DAAEKDgMODwYdQA4PA9AG/wwH4AEfA/AAAx8B4AYfTR8DIAJwBA8O8AEMDwVAAh8gCw8GcAMPDvAA",
        "BB38Ah3wBQkN/AANCPAIBA8MBQYHCQsFAh8BMAcPB+ABHz0fAkAGDwnwCQMMC0oNDwtaDQ8MSgsMBPAABA8McAIeBA8MBQ8NAvAFAR8gBw8EMAwO",
        "EAsPQAkPA8ADDw4wDA8FAAcfDA8FQAYPDfADAw8NUAEEHwwPBkAIDwrwAQQODwcACw8TDQ8OAwYPDg8KQAsPBdAG/wwH4AEfA/AAAx8B4AYPCkAN",
        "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",
        "EAJwAQ8OgAWwEgADHwIQAQMHCy8NBzAGDR8OBtACAQAEH0AK3w7wBQEJBgQDAgEEHwPwCQEDAQABDQ8IYBYEAgEAAQwPCfABEgEABw8MAAEIHw4C",
        "IAIHBQIRCQ8O8AACARAIDwsQBAsvCwJQBR8JAgwPCbACAQAEDw4ABB8GUAYPDGABDg8M4A4PA1ALDwkCcAEEDg8EsAIQAQ4PBQALDw4BUAIfEAUE",
        "AwkPDfALCg8G8AkCARAIDwwQDg9+H24fB9AEDwxABg4PDgNgBA4fBwHwAAEfAXAMDwUQBA8N8AYCDw4AAQ0MAlABDw5gAw0PBOAfAlABBgwfDAQG",
        "DR8OCAHwAgEfATAKDw6tDw3wDR8E8A4LDwjQCg8J8AUEDwwgAw4PDgJwAR8D8AMFDwswAgofDgUwAg4PCRAEDw7gAw8OEAoPDFAFDwtgBh8E4A4P",
        "A1AMDwOgCQ8H8AAMDwUAAh8GUAEfQAIPDvALCg8G8A0FDwwQAXAFDwtwEdAEDwxQAgsfA0ADDg8NA/ACAR8BcAwPBRAEDw3wBgIPDgAILwdAAQ8O",
        "UAkvCuAfAoAFDU8JAfAEAR8BMAoPBpACDw3wDR8E8A4LDwjQCg8J8AUEDwwwAg0PDQFwDQ8F8AMFDwtQBAwfCSALDwwwDg8D0AMPDhADHwJABQ8L",
        "YAwPC/AADg8DUAwPAqAGDwrwAAwPBRAJDwxQAR9AAg8OsAMODbwODw2sDQ4E4AUPDKAFDwvwCAQPDHAKDw0BIAIODwsB8AMBHwFwCw8FEAMPDfAG",
        "Ag8OEAQNHwkwAQ8OMAELHw0F8AAfAnACCA4vDQHwBgEfATAKDwaQAg8N8A0fBPAOCw8I0AoPCfAFBA8MQAIODwlwCw8I8AMFDwtwCR8LAQQPDgIw",
        "Cw8F0AMPDiANDwZABQ8LUAIfBPAADg8DUAwPAqAFDwzwAAwPBRADHwFAAR9AAg8OsAP/DgTgBQ8MoAUPC/AIBA8MgAsPChABDQ8K8AUBHwFwCw8F",
        "EAMPDfAGAg8OMAgfCwEQAQ8OIAINHwfwAh8CQAEGCy8MCB8F8AYBHwEwCg8GkAIPDfANHwTwDgsPCNAKDwnwBQQPDFAEHwRgCQ8K8AMFDwuABQ4P",
        "DA0PCEAHA+ADDw4gCA8KQAUPC1AHDw7wAQ4PA1AMDwIgCw0EQAQNBvAADA8FIA0PBUABH0ACDw7AAcAKDwawEeAFDwygBQ8L8AgEDwyAAg4PBAAI",
        "DwwB8AUBHwEAAVALDwUQAw8NQAES0AIPDkAEDg8LEAEPDhACDQ8NBPADHwIwCi8OCQMQBA8OA/AFAR8BMAoPBpACDw3wDR8E8A4LDwjQCg8J8AUE",
        "DwxgCQ8MYAcPC/ADBQ8LkAMOLwHwBgMPDiAEDw1ABQ8LUAsPCPABDg8DUAwPAiALDwMAChwJAvACDA8FIAkPCEABH0ACDw7wCwoPBvANBQ8MoAUP",
        "C/AIBA8MkAYPCwMPDgLwBgEfAQAMD04fBRADjwrQAg8OUAINDwoAAQ8OAAEMDwwB8AQfAjADDg8IUAcPDfAFAR8BMAoPBpACDw3wDR8E8A4LDwjQ",
        "Cg8J8AUEDwxgAh8DUAUPDfADBQ8LoAIODw3wBwMPDiABHwEwBQ8LQAEfBPABDg8DUAwPAiALDwMBPwjwAgwPBSAGDwtAAR9AAg8O0AMMqw4PDJsM",
        "8AIFDwwwAgFABQ8LUAEC8AAEDwygDg8NDwbwBwEfAQAMfwUQA48K0AIPDmACDQ8HAQ8OAAoPCwHwBR8CQAUPDgJQDA8F8AQBHwEwCg8OrQ8O8A0f",
        "BPAOCw8I0AoPCfAFBA8McAoPCFAEDw7wAwUPC6ABLwjwBgMPDjANDwQwBQ8LQAQfAfABDg8DUAwPAiALDwMBAgAEDwzwAgwPBSAEDw1AAR9AAg8O",
        "0AT/CvACBQ8MMA7/AAvwAAQPDCACEUAIHwxgEQLQAR8BAAFQCw8FEAMPDVAR0AIPDnACDg8DDw0GDwvwBx8CUAoPC1AEDwzwBAEfATAL7+ADEaAf",
        "BJABErACMAsPCNAKDwnwAQUDEAQPDHAFDw1QAh/gBgIQBQ8LoAUPDh8F8AIGEAMPDjALDwYwBQ8LQAcPDMACCwQQDg8DUAwPAiALDwMgAQ8OwAMI",
        "AhAMDwUgAh9AAR9AAg8O0BGgCg8GgAEC8AIFDwwwDg9eH14PC8ACEAQPDCAK/wQKoAsGER8BcAsPBRADDw3wAgEJAgACDw6ABQ8NDx4NAfACAQMg",
        "HwIQAgEQAQ4PBlANDwQgEaALAgABHwEwEcAB4P8NCKACDwwIBAELDwjQCg8J8AEMDw0IBw8MgB8DQAIfAcABHwsEBQ8LoAkPCQgPDgHwAAMPDgkG",
        "Dw4wCQ8IMAUPC0AJDwnABh8NBw4PA1AMDwIgCw8DMA4PwAgfDAcNDwUw/wEO8AsKDwbwCQ0LBgIFDwwwAVAFDwtgAbADDwoDBA8MIAoeDw08Hw1M",
        "Hw0OCpADHw4JHwFwCw8FEAMPDfACBR8KBg8OIAIBQAgvDgNQAQKgBg8MBwEfAhAN/wQGkAQfCAIfAfAT/w0IoAVPDg8I0AoPCfABDk8OBHAMDwZA",
        "AR8CwAMNLw4PC6ANDwUADA8K8AAFDj8OASAIDwowBQ8LQAwPBsAFC08HARALCQMMDwIgCw8DMA0PAbAHDE8HMA4PDk0fTQ4PDvAABjsqGQgNDwkF",
        "BAIB8AQCPw4PDKAGDwzwBAcvDQ8MQAkPBTAMDwJADQ8BsAIKDj8DcAsPBRADDw3wAgYNPw4gDP8EAZAJXwIQDQ49Dh+tDgaQBAwfDh8BAAMNBvAB",
        "Bg0CoAIBsB8EkCGgAgYICg4/DAcCoAoPCfACAQQIDS8NCAFACQ8IUB8D4AMIDh8OBwFwAR8CAAMfBPABAwgNHw4IAgAGDwswBQ8LQA4PA+ABBgwv",
        "DggCTwYBEAsPAzAMDwLQAQYLLw0GAQANDwMwAR9AAg8O8AAL/wEODQsIBgTQAQUICw4vCwUBcAYPDPAEAQUJDh8OAzAJDwUwCg8EQA0PAeAECy8J",
        "AlALDwUQAw8N8AQDCA4fDQYADA5tH30ODwGgAgcMLwwFYAIfA/AIAwsvBAAMHwwCBA6NCQADDB8J8AkfBPANAwxPDAWACg8J8AUEDw4MHwNABw8J",
        "UB8D8AIILw4HAVADDw0gCA8M8AMDTxUPDDAFDwswAR8B8AIODw0fCAcKDS8OCgYMDwMwDA8D8AEMDw4fDQAMDwQwAR9AAg8O8AATEjMkBQYHCAkK",
        "DA0/CfADBz8OA2AHDw3wBwEJLwkBEAkPBTAIDwVADQ8B8AABHw4PDlALDwUQAw8NUAHgAj8NA2ABDw7wCQM/DANQCQ8L8AoELwoDCS8KnwoJLwsE",
        "8AkfBPAOCw8IBQkODwqACg8J8AUEDwwAAgcBABEQBg8LUB8E8AIFDw0KHwpQBg8LIAEfBvACAw8OAQcOBgQPDDAFDwswAg8O8AMODwMECwcgDA8M",
        "TwgCIAsPA/ABDA8FBAsOAAwPBTABH0ACDw7wFAMGCPAEBQ8MBAoOBAACAcAR8AAEDx4PDgIACQ8FMAcPB0ANDwHwAAEfAggNBB4tHwUQAx9eDOAC",
        "Dw4EDA8FYAEPDvAKHwgODwdQAx8E8AkBHw0PDgQDDB8LAWADDR8LA/ALHwTwDgsPCCAFBoAKDwnwBQQPDCAEAAffBQAHAeAFDwsAAwsKUAgPCTAK",
        "DgbwAgMPDhABAgMPDTAFDwswBA8N8AMODwMQASAMDwIBBgoOLw0IAwsPBPABDA8FEAMACw8FMAEfQAIPDvABBgr5AwfwBAUPDBAh/wAE8AAEDwwB",
        "CA8CAAkPBTAGDwhADQ8B8AABHwEAAQRvBRADfwzgAg8OEAUSUAIfYAHwAh8CABcBUAYDkBHQAR8BCQ8GAAEJHwsBQAQODw4G8AECAZAfBIABAvAD",
        "Cw8I0AoPCfAFBA8MEAkPCAcPvg8GBw8LAdAFDwsgAlAJDwcwAgHwAwMPDjADDw4wBQ8LMAUPC/ADDg8DUAwPAiALDwoNTwTwAQwPBTALDwUwAR9A",
        "Ag8O8AEJ/wQK8AQFDwxAH70fA/AABA8MEAIBAAkPBTAGDwlADQ8B8AABHwEQETALDwUQAw8NUAHgAg8OIAIOCUADHwFAAg4F8AEfAhAK/wQG0AEf",
        "AQAUIAYfCzAFHwwC8AEC/woB8AILDwjQCg8J8AUEDwwQBx8H0AUfCwHQBQ8LMAYIBgMCAAsPBfAJAw8OMAIPDjAFDwswBg8K8AMODwMgCBAMDwMg",
        "Cw8DAAIHCx8F8AEMDwUwCw8FMAEfQAIPDvABCA8H8AAGDwnwBAUPDEAfAqAODwLwAAQPDEAJDwUwBg8JQA0PAfAAAR8BcAsPBRADDw3wBgIPDiAI",
        "HwsBIAEVQAENDwzwAR8CEAoOnQ4PDk0OBtABHwFgBR8KEAYfCgHwAgL/CgHwAgsPCNAKDwnwBQQPDCAIHwOwAw4PC/AABQ8LMAlvCwgGBQMB8AQD",
        "Dw4wAg8OMAUPCzAHDwnwAw4PAxALDwgADQ8DIAsPAzABBwTwAQwPBTALDw5NH10PDvABCA8H8AAGDwnwBAUPDEAfAqAODwLwAAQPDEAJDwUwBg8J",
        "QA0PAfAAAR8BcAsPBRADDw3wBgIPDjAFDg8LAZAKDw4C8AEfAmABCQQwBQ8M8AUBHwFwBh8HBh8I8AUCAZAfBIABAvADCw8I0AoPCfAFBA8MMAoP",
        "DLAMDw0B8AAFDwswBgoLDQ6fDQsKB+ADDw4wAh8wBQ8LMAgPCPADDg8DEAYfAgcIAyALDwPwCAwPBTAL/wAO8AEIDwz5AAsPCvAEBQ8MQB8CoA4P",
        "AvAABA8MIAYDCv8AAvAAAR8BcAsPBRADDw3wBgIPDkADDg8LgAkfBPACHwJgBQ8MQAsPBvAEAR8BgAc/BvASHwTwCQIBIAsPCBABAgGACg8J8AEB",
        "IAQPDDABDQ8HkAYPDgPAAgEQBQ8LEAECQAEfFwkKDA4/CrABEAMPDhARAh8wBQ8LMAgPCNAhEA4PAwARCg8LUAwPBPADAQIBEAwPBRACAAsPBTAB",
        "H0ACDw7AAyAJ/wQKEAEEsAIBEAUPDBARAB8CoA4PAsACAQAEDwwAAQcPDgwNTA0fXA4DwAIBAAEfAQABUAsPBRADDw3wAgECAQACDw4QASADDg8I",
        "YAgfBdAhEB8CABEwCw8GQAMPDvABAwEAAR8BAAIBIAEVAAwfBAAVAfAPHwTwCb8JgAoPCfABCw8uHx4PCgAEDw4BcAIODwfAA58MQAEfAVACBAcG",
        "oAOPBQEfMAUPCzAJDwfQB48IAQ4PBEAGBwLwAwaPDQALDwYwAR9AAg8OsAQPDQgCAfAEAQQJDg8DkAGfCgD/AAKwA38aHwRAAQ0PB/ADAX8LAUAL",
        "DwUQAw8NQCGQBn8OMAQfBEAIHwbgBI8IIAQPDmALDwbgAY8HIAMPDQADDw0CAA0PA/APHwTwCR8uLy4PCYAKDwnwAQuPChALDwhwCg8M0AOfDEAB",
        "HwFABgLQAw8ODQ4fDR4FAR8wBQ8LMAkPB9AHHx4fHg8IAAcPC9ARoAYPDh0fDg0ODQALDwYwAR9AAg8OsAs/CwUgAgFwERABBw0/CpABDz4fHg8K",
        "AB+8HwKwAw8ODQ4fDQ4KAAkfBEACDg8E8AIBDi0fHQsJHy4fBRADjwaQBg8ODQ4fDQ4NBAgFEAcPDQEgCg8OBfAABA8OHR8ODQ4IIAkPBmAFDw3g",
        "AQ8OHR8dDgcgAg8NEAMgDQ8C8AQDAhFgHwTwCQEwCw8IMAGACg8J8AECARAEDwwQERAEDw4BUAMfA+ACARAFDwsQAQJAAh9AAw8OAvABAw8OMAIf",
        "MAUPCzAJDwfQESAODwMQARAN/wAK8AAMDwUwCw8GMAEfQAIPDsACBgovDQUADJ8LAggOHw4KBgOwASAFDwwgAQAfAqAODwLwAAQPDEAIDw4CQAYP",
        "DQHwBQEfARAJbwUQA48G0AIPDiAGDwkgHAIQAg4NAyAKDwawASAfAiACARAEcAEGAhAR4AEfAVABDw1QDQ8CMAHQBU8NDAoIBwUfBPAOCw8IMAMR",
        "YAoPCSABAgHgBA8MYAwPBlAKDwrwBAUPC4ACHzABDQ8K8AIDDw4wAh8CIAUPCzAJDwfwAw4PA0AGH84PCvAADA8FMAsPBjABH0ACDw7wAAEGDB8d",
        "GWgKDi8LBfAEBQ8MQB8CoA4PAvAABA8MUAoPDFAMDwjwBQEfARARMAsPBRADDw1QEdACDw4gBQ8JIAFAAgEwCg8G8AAfAiAL/wIJ4AEfARAPPh9e",
        "H04P0AvPDgsJBgPwCgsPCDD/AgfgBA8MYAYPC0ACHwPwBAUPC4ADHzAKDw0B8AIDDw4wAz8OHA8NAwEQCQ8G8AMODwNAAQ4PAsAB8AAMDwUwCw8G",
        "MAEfQAIPDvADAwofDANQBw4PDgkC8AYFDwxAHwKgDg8C8AAEDwxQAQ0PBkADHwLwBAEfAXAMDwUQBA8N8AYCDw4gBQ8J4AoPBvAAHwIgCw5dDh9t",
        "DgngAR8BEP8F4AESAxQFBwkLDW8OCgYC8AYLDwgw/wIH4AQPDGACHwIwCA8L8AUFDwuAAx8gCQ8OA/ADAw8OMAMKCwwNDl8MCQwPBvADDg8DUAkP",
        "CPAODQ8FMAz/AA7wBQIKHwkBEAIMDw4IAfAIBQ8MQB8CoA4PAvAABQ8MYAOfCvAEAh8BcAwPBRAEDw3wBgMPDiAFDw7tDg8G8AAfAqAMDwfwCAEf",
        "ARACIAEPDVANDwIgAQLwCwIEBwoOTwwE8AQMDwkwAgHQIeAFDw1wDg8FMA0PBfAFBg8MgAMfEAgPDgPwBAMPDpABAwYICw4/DQcC8AEODwNQBA8O",
        "8A4NDwYwDf8B8AcEDQ8NAwYODwoC8AoGDwxA/wAD8AAFDw1wCR87LATwBAIfAXAMDwUQBA8O8AYDHyAG/wMG8AAfApAGDw3wCQIfAVACDw1QDQ8C",
        "8BUCBgsfC/AFDQ8K8BYFDw1wBAEwAgsO8AYHDw2ABB8QAQoE8AUEH/AAAwcMLwvwAR8EYA4PBPANHwcwEeAB8AkJLw4F8AwGDw0wAQ8OvQ4PBPAA",
        "Bg8NcAIfA/ALAx8CcA0PBhAFDw7wBgQfARAR8AER4AEfA4ACDg8D8AkCHwJQAg8OUA0PA/AYAgcB8AUMDQnwFgYd8BcIDg2AAxoB8AkEGwHwAgII",
        "CgHwAAEaBGAZBPANFgPwIAYfB/ANBg0M8BYFG4ALDwrwCwMbAnAJCgUQBBnwBgMYAfAWAhsDgAEX8AoCGAJQARZQFgLw//AmBAnwQwHw//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8BcBEvD/8P8QIfAGIcAGDw7wBwMB8AYBFfAEBg8NUAcC",
        "8AsEGNAB8AgHH6AKDwrwCQQZ8GsLDQfwBAEeAvAnAfAjAvAZAfAPBgwD4A4PCvAECD8OB6AEDw3wBgQODAHwBQQf8AQFDwxACB8KA/AJBw8NoAQO",
        "Lw4MA/AEBg8NoAkPCfAJBw8OsA0OLw0F8AoBCQwOTw4NCwcB8AMCBmAECg0OTw4NCgbwBwwPBzACAdACHwHABFABCQ0OXw4NCgbwBAYIAAEJAzAB",
        "CQwdLh0MCQRAA8AJBnAFDwoCsBTwCAEMDQSQAQkOCwHAAw4fCdAMDwnwBApfBZAEDwzwBQINHwwBYAMSkQUPDvAEBQ8LMAEKPwkB8AcGDwygCF8M",
        "8AQFDw2gCQ8I8AkGDw2gA2/wCgy/C/ACAQwPDQUwBc8J8AYLDwYwDv8CAbAJDwlACi8OLR4/CDAGCwKgAw8OAQoPDTALvwQgAw8KAZAIDw1gAg0v",
        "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",
        "BBAEDwwgCh1MDg8OXB0F8AAFDw0ABf8FCcAHDw4wAR8DkAQwDQ8KsAQfATALDwcGHwmwDA8J4AsPBjANDwMgAh8DAAkPDQEAAh/ACg8MsAIODwwB",
        "MAs/A9AIDwgGDwwDIAQvDgoBcAkOAtAMDwVQCw8FMAEODw0PCfAEBp0OAzAKDw4PCfAKCA8LcAsPCPAEAUADHxAKDUwNDw5cDQvQHwIgAw8N8AAE",
        "Dw7wAwwfDQNQAQwGcBLgBQ8MMAGgAh8gAbAGDwQABA8MIAv/AgbAARAFDw0AAQIBwA4PAhABAsACHwMgAR8D0AQfBMAODwYwCw8HAAYfB5ADHwPg",
        "Cw8GMA0PAzAHDwwEHwQQAh/AAx8DEAIBYAEEDQ8NAhAKDw4FBg8J0AYPCgcODw4GEAcPHR8IUAELHwbQCg8HUAoPBjAGDwwDHwTwAwavAjAODwQf",
        "BPAJBQ8NcAsPCPAEDH8BAAr/AAvQHwIgAR8B4AQPDsABQAMfC2AJHwwD8AMBDAIABQ8MIAQPvh8eHwGgDA8OAwQPDCACAVAIDwhgEbACDgMABA8N",
        "8AEODwLwAg0PByABHwPQCg8N0AkPCzALDwcQBx8FgAkPDPAACw8GMA0PA0ANDw4PCCACH9AMDwcQCY8GAgwPDQEFDw4DEB7QBA8LAAEJHwhABw8J",
        "QAIMDw4F4AgPCFAJDwcwCg8HAAgPDPADBQ8LYA4PAiACDw4ACA8N8AkDDw5wCw8I8AQJDw5NDgIACg8FMAMPDEAFDwrQHwIwHwIgAQIBgAQPDsAJ",
        "D04vTg8FBAwvCgHwAQkPDgMFDwwgBP8DAaABDQ8NBQ8MoAgPCPAFCw8OAwQPDfABDg8C8AIJDwwgAR8DwAEfB9AEHwEgCw8HIAkPDgNgAQ4PBvAA",
        "Cw8GMA0PA0AFHwwwAh/QBw8LEAgPDEoMDwYAAQwPDA4PBSALDwLAAw8MIAQODwkwBg8JMAcfDALwAAgPCVAJDwgwDQ8DAAEODwXwAgUPC2AODwIg",
        "BQ8LAAEODwXwAAIDAkEDH3ELDwhBEgOwBw8JcAoPBTADDwxABQ8K0B8CMA4PAyAHzw7ACe8FEAQMHw4D8AADDQ8NBg8MIAECAZACHxABAsABDQ8N",
        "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",
        "BggKCw1/DgwKCAcGBQLABg8MEAj/BA7wBAkPCvABBgTwBgMfC3AfBPAJAgYLLw4KBAMODwrwDwIfAzACHwHwEwkPCiADDg8H8AsEHwIwDg8FDQ8O",
        "BvAFCR/+BB8H8AAJDwdwBg8KgAgPCPADCg8OAQACHwiAAx/wBgYLAaAHDwvwAwUfBoADHwOQDA8L0AECgAQPDYABAgHgAh8BgAwPBwUHCQsMDl8F",
        "wAMfEBFgBw8KgALwBAkPCvAYAg4PDQFwHwTwBwQNLw4KBQEgBB8H8A8MDwgwAh8B8BMJDwogAwsI8A0LDwgwDg8RCh8J8AQK/wgI8AAJDwdwBg8K",
        "gAgPCPADAg4PBwAMDw1ABAsCEAMf8AACEfABBw8LQAECwAsPDYADHwOAAh8F0Ab/CAXwAA4PBIAMDwVQAQMEBwkMBNAfApAIDwrwDgkPDQcC8BUB",
        "DQ8OA4AfBPAICx8EcAcPDgLwDgkPCzACHwHwCgIBYAkPCnABAvAJBg8NMA4PARAGHwsB8AICAfAGAQLwAAn/CAjwBAcPDggfA0AKDwsQAx/wAAv/",
        "DA3AAx8GcAMfA4AIDw3gBv8IBfAADA8GAAsIBgQCIAwPBfALDA8EkAkPC3AHAfAECT8NCQTwEgwfBJAfBPAIAQ4PCIAMDwrwDgcPDTACHwHwCgz/",
        "BAzwCQEODwMgDg8BIAUfDAHwKwj7CAjwBAEOLwdAAh8EEAMf8AAL/wwN0AoPDHADHwOADg8I4BGABA8NgAECAfAACg8IAF8NCw4PCAQC8AkKDwcQ",
        "BgwKCAcGBAMCEWAIDwzwBAkPDQs/DQgD8A8DDQWgHwTwCQUfA3AEHwPwBBFgBQ8OMAIfAXAR8AAMHl0ODw59DgzwCgsPBiAODwEwBg0G8FsHHwtQ",
        "CQ8LIAMf8AASAfABBw8LQAED0AQfA2ADHwNwBR8C8AoEDw3wDAgPCgAFBgcJCw1/DQwKCAYFAwLwAAkPCRAKjw4NDAsKCQcIHwXwBAkPCgABBQoO",
        "LwwF8BsfBPAKCg8MgAsPCfAEBi9OL04fbi8H8AkJDwrwFAcPCSAODwHwDBHwABHwBgIB8AABAvAICh8FQAMfAyADH/AUCA8L8AYNDwhgAx8DcAwP",
        "C/ALBQ8N8AwHDwtwAQ0PCgkLDW8J8AAHDwoQBA0PDQcJCgsMDQ5/BvAFCQ8KQAYMLw0G8AUBAgHwAR8EMBEC8AMBDg8GcAUPDgHwAwb/DAfwCQkP",
        "CvALAXAEDw0gDg8BgAHwAgf/AgXwBgv/AgvwBwYvCUALDwowAx/wFAgPDPAGBw8OYAMfA2ADHwXwCwYPDvAMBg8MgAwPBTABAwUHCQwI8AAFDwsg",
        "Ag0PBmABAgMKHwbwBgkPCmADCQ4fDQXwAwb/DAywEgFABw8OAWABDg8FQAECsAECAfAJEfAJCQ8K8AsMH24fLh9+Hw3wAgb/AgTwBgoPDNkMDwrw",
        "BgQfCw8NMAYPDgEwAx/wFAUY8AYCHwRQAx8DYAoPDfAMBBjwDAUPDRAKCQcFAwEADA8F8AsEDwwwAw4PBHAHHwbwBwkPCoABCC8MA/ABBv8MDLAI",
        "/wwM8DMJDwrwCwz/Cg3wAgYPC9ANDwTwBgkPBtAGDwrwBQIODwoBHwMQAg4PBkADH/ADAQIB8AIBAvAEDA8IUAMfA1ACHwbwKwQPDQAGXx4PCALw",
        "CgMPDUAGDw0BUAUPDgTwCAkPCqACCh8OAfAAAQIB8AEfBEABArAI/wwM8DMJDwrwCwGADQ8EwAEC8AIGDwvQDQ8E8AYJDwbQBg8K8AQBDQ8MEAsP",
        "ByAHClADH/ADB/8G8AQIDwxQAx8DUAgPDgHgAQwEkAcdsAcB0AQPDgABAwUGCAoLDT8OCwcD8AYCDw5QCw8KYAMCMAECAbADGiAJDwrABg4DAAEa",
        "AvAQHwTwAwIBcA0PCOABAvABAfACAfAEAQIBYAkPCnABAvALDA8GYAgM8AgGDwvQDQ8E8AYKDwzaDA8K8AMBDA8NARAHDwygAx/wAwf/BvAEBB8B",
        "QAMfA0ABDg8I4AENHwWABg8OoAYPDAHAAw8OgAEDBgkNLw4KBgHwAgL/CgWwBB8gCQ8K0AEQAR8DwBMB8AAfBDATAfAGBQ8OAfANEhALH94fCBAS",
        "AeAD/wYB8AoKDwdAAQsfBPADEhAGDwvQDQ8EEBLwAgv/AgvwAwsPDgIgAx8BkAMf8AMR8AICH/AEAR8FQAMfA0AHDw4B8AACDR8FcAUPDZADHwvQ",
        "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",
        "B/8EDvAECw8GIAQMHw4FUAMMLwwGAbACCQ4fDQPwAQYOHw4IAZACCQ4vCQHwAAEKLw4IAfAAGQKAEiAFDw7wAQcfDgOAAwUDARAMDwfwAwQODw4E",
        "cATfAbABCR8LUAEfXi9uDwPwAgIFAwIBAAIfBvANBw8MUAIDARAJDwzwDgEIHw0Ojw0KBw4PBvAJBA8M8BcDDw3wFgUODwYwCA8IQAcPCOAHDwhg",
        "DQ8DUAIPDvAECw8GQAUNHwgwBy8LBPABAgovBuAJLwkB0AEHDh8MAdADDh8OBwHwAg4PBNADH/ACAw4PDgMwCAdwCw8H8AQCDQ8OAjAFEAMPDYAB",
        "HwHQBx8KUAFgCQ8H8BIMDwfwDQcPC6AGDwzwBAECkAkPCAABAgQGCAoMDk8OAfAJBA8M8BcDDw3wFwYPDgEgCA8IQAUPCuAHDwhgDQ8DUAIPDvAE",
        "Cw8GUAEKHwsRCx8NBfAFBA0fBsAKHw0E8AIBCh8NA7AFLwkB8AQOD60wAx/wAwINDw4CEAUfBGALDwfwBQINDwwBEAQPCAADDw2AAR8B4AYfBiAC",
        "DAJgCQ8H8BIMDwfwDQcPC6AGDwzwBAQPDAcBYAIPDgFwAQQHHwfwCgQPDPAXAw8N8AkEDQcBoAsPByAIDwhABAoE4AcPCGANDwNQAg8O8AQLDwZw",
        "Bh8dHwkB8AcBCx8GoAofCwHwBQUODw4EkAYfDQTwBg6vDTADH/AEAg0PCwAEHwtwCw8H8AYDHwgAAg4PDQADDw2AAR8B8AAHDw4CAAMODwtgCQ8H",
        "8BIMDwfwDQcPC6AGDwzwBAg/CwVQCg8HkAYPDgHwCgQPDPAXAw8N8AkILwkDgAYPCyAIDwjwBwcPCGANDwNQAg8O8AQLDwaAAw0fDgTwCwsfBYAJ",
        "HwnwCAMNDw4CcAUfDAHwBw4PBGAFDwwwAx/wBQMfCQ4PDAFwCw8H8AcGHwQNDw4CAAMPDYABHwHwAQsPDAUODw0CYAkPB/ASDA8H8A0HDwugBg8M",
        "8AQCBQkOLw0HASAEDw2QDQ8I4AsOrR+tDgrwAAwdbA0fjA0OB8ADBwwvDAUwEQADDw4gCA8IMAHwAgf/BA7wBAsPBoADDh8OAvALAQsPDgJgBR8K",
        "8AoCDQ8NAVADHwoB8AgODwRgBQ8MMAMf8AYHLwwBgAsPB/AIDC8OAxADDw2AAR8B8AEBDS8LAXAJDwfwEgwPB/ANBw8LoAYPDPAIBD8OCSANDwVw",
        "Bg8OAeAL/woK8AAM/wcH8AADCi8MBQAB/wAO8AIHDw1rHwxbDA8O8AQLDwZwAg4PCwwPDAHwCwEODwtQAQ4PC/AMAw4PCUABDQ8M8AoODwRgBQ8M",
        "MAMf8AYFHw0BkAsPB/AIBR8OAyADDw2AAR8B8AECDB8IIBFACQ8HQBHwCwwPB/ANBw8LoAYPDPAJHwYMHyAHDwxgAQ4PBvAAAgEQAg8OQAQPDEAE",
        "Dw0gAQLwAAIBcAMPDZAR8AEFDw0MHwkAH8oPDfACBw8IYA0PA1ACDw7wBAsPBmABDQ8LAAENDwrwDAQfBUAKDw0B8A0GHwQwCA8NAfAKDg8EYAUP",
        "DDADH/AFCD8CkAsPB/AHBQ4fCjADDw2AAR8B8AAFDi8GIAjvC/ALDA8H8A0HDwugBg8McAHwAB8BAAMKIAEfA1AJDw3wBQIPDkAEDwxABA8N8A8D",
        "Dw3wDQUPCwAEDAgADw6wAg8N8AIHDwhgDQ8DUAIPDvAACCALDwYACgMwCw8MARADDg8G8AwKDw0wBR8D8A8MDwwgBB8D8AsODwRgBQ8MMAMf8AMC",
        "Cx8ICw8JkAsPB/AGCB8MDw4BIAQPDYABHwHQAQkfCQUPCyAIDw49Dg8OPR4L8AsMDwfwCQUBEAcPCwAFD44ffg8D4B8BYAoPCEADHwTwBQIPDkAE",
        "DwxABA8N8A8DDw3wDQUPCyABAA8OsAIPDfACBw8IYA0PA1ACDw7gBw8KEAsPBgkPDgMQBQ8NATAGDw4C8AsCHwUgDQ8I8BAEHwQQDA8J8AwOrw0w",
        "Ax/wAgYODw4FAAQPDgGACw8H8AQCDB8JAAsPBSAEDw2AAR8BwAMODw0EEA0PAoAJDwdQAfALDA8H8AgDDg0CAAcPCwAF/wUD4B8BYAQPDkAFDQnw",
        "BgIPDkAEDwxABA8N8AQMLQsEIAIFAw8OkAQODQPgBQ8LQB/LDw3wAggPDm0ffQ8O4AcfCQALDwYCDQ8NEQ0PAyACBQAMDwrwDAoPCxAGDw4B8BEK",
        "DwoABA8OAfAMDbwwAx/wAQQfCwIgDQ8FgAsPB/ADAQ4PDgUQBQ8LIATfAsABDg8DIAgPB4AJDwfwEgwPB/AIBh8NAgcPCwABAgFgBg8MYAECAeAf",
        "AXANDwRQAfAGAg8OQAQPDEAEDw3wAwNPDSALDw0IBoABDh8M4AUPC0D/AA3QAQIQCP8F8AAGHwUKDwYAAg4PDAkPCCABDQ8EAx8D8AsFHwIADA8G",
        "8BIEHwEKDwfwHgMf8AINDwUwCA8KAAECAUALDwdQAQKwCw8HIAEfARAFD74PA9AKDwcgAw8MgAoPCPASDA8H8AkFHw0JDwugBg8NAfAIHwFwCA8K",
        "8AcJDw49H00OH00OHz0ODwmwAQMBAAIfEAILHw0DMAEIIAc/BNAFDwtADw6wAg8N0AcPDQoHA/ADAwUICw4BsAcPDgsPBhADDh8OARABDA8LEAkP",
        "CvAMDg8GAw8N8BQODwcfAfAIEfAEAx8gEcAIDwswAw8OAAb/AgKgBQ8MMAwPBPAQBA8MMA4PAXALDwnwAwEEA7INDwiiAwQBsAQOLwugBx8OBfAH",
        "HwFwAw8OAfAGCf8OCfABDg8wBA0fBBABDA8JEAwPBgcPCdAFDwtADw6wAg8NwAEMTwwHAsADBwxPB8AJLwYgAw4PCBADDQ8LARACHwLwCwoPGQ8H",
        "8BQKLwrwCQr/DAvAAh8BMA4PAwb/AgKgAQ4PAiAIDwjwAQcG0A4PAiALDwRwIvADAv8OAsAELwugAgQJHwoB8AUfARASATANDwaAAQIBkAIBMAIP",
        "DkAEDwxABA8NQAEC8AEOD0ABCw8OAwIMHwYAAR8RDw3QBQ8LQA8OsAIPDeABBAcMPwsFcAEGDD8OCwgGA9AMHwYwBg8NAQAMDwlACw8I8AsGDw0O",
        "DwHwCAMCkQcvBaECA7AK/wwL0AsPBjALDwYRUAsPB2ACwAkPByAFDwsABAgGBQMCgAEODwbACQ8HIAkPBgEPHr0eDwGQAv8OAtAFHwzQBA0PDALw",
        "BB8BEAr/BAXwAAIPDkAEDwxABA8N8AgOD1ABDA8dDw4EEAQPDRANDtAFDwswAf8ADfADAQULLw4HASABCQ4vDAcD8AMDHwdADA8JAAEFUAUPDgHw",
        "CgMvC/AJDv8MDrACEQPwCAEC0AcPCzAIDwlwCw8H8AUEDwwgAg8NAAlfDgwKCQcFAgAHDw4BwAUPCyAGDwkB/wIBoAIBsAwPB6ABAvAACR8E0AEM",
        "Dw0C8AMfARAK/wQF8AACDw5ABA8MQAQPDfABAggGBQMBAA4PYAEOHwwCIAYPCxAIAdAFDwswAg0cqxwN8AYCBw0fDgYBCA4fDQcC8AcHDw4BMAMf",
        "A4ANDwbwCy8G8AkO/wwO0AcPDgsIA/AABAwF8AECHwEgBQ8McAwPB/AFAR8BIB8BCR8ODA6vB9ABDw4gBA8LAAJQCQ8HYALwCgwPB/ANCB8NARAD",
        "AgGAAQsPDgPAAQIBEB8BAAECAfACEfAAAg8OQAQPDEAEDw3wAQVPDh8LCQYDEAMMLwIwCA8J0AECAQAFDwsAAQLwHAYNTwsE8AsMDwlACM8M0AIB",
        "oA0fApABErACAaAODwWwAQLAAQxPDQgBkAEGDR8K8AINDwQgAw8NcA0PCfAGCw8FIA0PAwAEHwIQAQIEBggJCw4PDfAADA8DEAIPDXAJDwfwEg0P",
        "CPANBAcNDwkQDu8NAbAFjwrwERIBAAIPDkAEDwxABA8NEAESsAQZCgsNDl8GCh8NDA8HMAgPCNAGfw4R8AEBAsAFCAFwAQwvDAHwDAMfAzABDQ8O",
        "fR4E0Az/DAvwCQwPB/AOAwYKDh8OBWACCQ4fDggC8AIJDwggAh9wDh8J8AUHDwkgCw8FEAkPCnACDg8FwAEQCQ8HIA8OcAkPB/ASDR8KAvANAx8E",
        "AB69Dg8FwAUPDh0fDR4K8BEM/woJ8AMODwMFBwoECA4HAQUPDDAJDwfQBg8ODQ4fDQ4NB/8EAqADHw4GUAELDw4KHw0D8AwJDwxABg8M8AkM/wwL",
        "8AkKDwjwEgQMHwkwBQsvCwXwAgMBAAUPDDAfAnAEDg8J8AEDAgADDw0gCQ8GEAIfAmAKDwvAAh8eDz4fcAkPB/ASBgcNHwfwDQgPDfAUHwHwFAwO",
        "HXwNH4wdDgnwAw4PUAEQAR8BIAoPBvACBQ8LIAcNPB88DR9MDQKwBAwfDAIgAg0PDQIAAw0PDgXwCwIfBTABDg8E8AgUowoPC7MU8AkKDwnwFAcf",
        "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",
        "BYAJDw0BQAwPB+AECS8MBCAGCg4vCgNQDA8F4AEFDC8KAhAEHwGACg8H4AYPDDAFvwEwCw8G0AkPBzAGDwoAAw8OYAUPDfABA38CAA0PBUADPwPw",
        "AQIPDmACDw4gCw8FcA4PA7AFfxAJDwYQDW8LEAcPCLAGbwJwDg8MDwfwAwEODQUNDwNACg8EEB9QBQ8LBg0PBLAMDwYwEZARMAYPDNANDwUACQwD",
        "gAYPClACH8ACDw5QDA8BEAcODw4LAgAICQIgHwLwAAIfAYAHDwzwCQMOLw0DBQ4EQAwPCkAKDwjwAQ4PDh8LAiABBgwvCgMwCw8H8AEHDw4vBxAM",
        "DweACQ8I4AYPDDAFH20OH0ALDwbQCX8KEB8CUAUPDfABAx8+HwIABw8KMAENDwoHDwzwAQIPDmACDw4gCw8FcA4PA7AFDwsgAR8QCQ8GEA0PDSwN",
        "DwsQBw8IsAYPDi0fEhFACB8MYBECkAYOPwxLDg8FEB9bDE8JsAwPBjAIvwYwBg8M0A0PBQQvB3AGDwpQAh/AAg8OABEgDA8BEAcKCQsPCWAfAvAA",
        "Ah8BgAcPDPAKDQ8IDQ8JDh8GMAMfBDAIDwrwAQ4PBAYNDwZQAwovCgIQCQ8I8AEHDwkCCA8KEAYPDIAHDwrgBg8MMAQPDGACH0ALDwbQCX8KEAwP",
        "BVAFDw3wAQMPDTAODwIAAQ8OASAIDw0BAAwPB/AAAg8OYAIPDiALDwVwDg8DsAUPCyABHxAJDwYQDA8CIAMPCxAHDwiwBg8IIA0PAgr/BAuwBQyf",
        "BgABrwsFAcAMDwYwBw8OfR8FMAYPDNANDwUAAgsfDAJQBg8KUAIfwAIPDgALDgUQDA8BUA8MIAILCAAfArAHCwEAAh8BgAcPDPAKDQ8DAAYFAgsf",
        "BzAIDw0wBw8L8AEODwMQBwVwAgsvBQAIDwnwAQcPCRACBBACHwJwBg8L4AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQCQ8IUAUPDfABAw8NMA4PAhAM",
        "DwUQAg4PBBACHwPgAg8OYAIPDiALDwVwDg8DsAUPCyABHxAJDwYQDA8CIAMPCxAHDwiwBg8IIA0PAgoeDw08Hw1MHw0OC9AFDR8GMBEQATACDB8L",
        "A/AADA8GMAcPCnAMDwUwBg8M0A0PBSAFDg8OBEAGDwpQAh/AAg8OAgwfCQAMDwFQDQ4QBQ4fAx8CoAQfDAECHwGABw8M8AoNDwNACB8GIAEODwYg",
        "Bg8M8AEODwPQBAwPBQAHDwrwAQcPCWAMDwVwBQ8M4AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBw8KUAUPDfABAw8NMA4PAhAIDwkQCQ8JMAgPC+AD",
        "H34PDiALD44fA7AFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAwPAkANDwHwAQEJHwmgBA4PDQTwAgwPBjAHDwpwDA8FMAYPDNAN",
        "DwUwAgwfBzAGDwpQAh/AAg8OEAUNDwwNDwpZHgAGHwwDAB8CsAgfDAIfAQARUAcPDGAR8AENDwNQBx8EIAgPDiAFDw3wAQ4PA/AABgIABg8M8AEH",
        "DwlgCQ8IcAUPDeAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAYPC1AFDw3wAQMPDTAODwIQBA8MAAEODwIwAQ4PA9AEvyAMvwSwBQ8LIAEfEAkPBhAM",
        "DwIgAw8LEAcPCLAGDwggDQ8CEAkPBTAKDwRADQ8B8AMEDg8LgAYfCQHwAwwPBjAHDwpwDA8FMAYPDNANDwVQCR8IIAYPClACH8ACDw4gAQm/Bw8O",
        "BSAfAsAGHwwfAQAE/wIF8AENDwNgCA8OAhABHwYQBA8O8AEODwPAGDAFDwzwAQcPCWAGDwtwBA8N4AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBA8N",
        "UAUPDfABAw8NMA4PAhABHwEHDwpQCA8J0BGQASABoBGwBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCLAGDwggDQ8CEAkPBTAIDwVADQ8B8AQDDg8KYAUf",
        "BfAFDA8GMAcPCnAMDwUwBg8M0A0PBWAGHwgQBg8KUAIfwAIPDkAHDwwBYAgPDQIwHwLQBT8BAAQfTi9eHwXwAQ0PA3AJDwwgCQ8MEAMPDvABDg8D",
        "oAQNHwMgBA8N8AEHDwlgBA8OcAQPDuAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAMPDlAFDw3wAQMPDTAODwIgDQ8DDA8DUAIfAvAnBQ8LIAEfEAkP",
        "BhAMDwIgAw8LEAcPCLAGDwggDQ8CEAkPBTAHDwdADQ8BwAMBUAINDwlABR8EYAEDwAwPBjAHDwpwDA8FMAYPDNANDwVwBB8HAAYPClACH8ACDw5Q",
        "Bg8LUAUPDQJAHwLgBi8BEAFQBw8MYBHwAQ0PA3ABDQ8HEAIfAwADH/ABDg8DgAMLHw4HASAEDw3wAQcPCWACH44f4AYPDDAFDwxgAh9ACw8G0AkP",
        "BzAFDwoQAg8OUAUPDfABAw8NMA4PAiALDwYPDHALDwjwJwUPCyABHxAJDwYQDA8CIAMPCxAHDwiwBg8IIA0PAhAJDwUwBg8IQA0PAcD/DQ7ADA8G",
        "MAcPCnAMDwUwBg8M0A0PBYAFHwQGDwpQAh/AAg8OAAgLOg4PC0oODwsqCwkAHwLwAAcfA4AHDwzwCg0PA4AEDw4BEAwPCAACH/ABDg8DIAQgBAsv",
        "CQFAAw8O8AEHDwlwz+AGDwwwBb9ACw8G0AkPBzAFDwoQAR9QBQ8NIAESoAMPDTAODwIgCA8NDwZwBQ8OAfABEfAAEfABBQ8LIAEfEAkPBhANbwsQ",
        "Bw8IsAYPCCANDwIQCQ8FMAYPCUANDwHADw6NDg8OfR89HsAMDwYwBw8KcAwPBTAGDwzQDQ8FkAcPDQcPClACH8ACDw4ACv8ECwAfAvAAAh8NAXAH",
        "DwzwCg0PAzABAgEgDA8IEAcPDQACHwHwAA4PAxAGDwgABy8JAmADH/ABBw8JcA0PBIAB4AYPDDAGDo0eATALDwbQCQ8HMAUPChAB/wAJoAMPDTAO",
        "DwIgBi8CIAxvBvABBf8CBfABBQ8LIAEfEAkPBhAMDUwNChAHDwiwBg8IIA0PAhAJDwUwBQ8JQA0PAfAIBA8OA1ALDwrwAwwPBjAHDwpwDA8FMAYP",
        "DNANDwWgCw8ODwpQAh/AAg8OAAIBQAQPCpABAgAfAvAAAy8IcAcPDPAKDQ8DMAf/AQKgESAODwMQCR8FAQwIAoADH8ABIAcPCXALDwbwCQYPDPAG",
        "Cw8G0AkPBzAFDwog/wAJoAMPDTAODwIgBB8NMAgfHS4C8AEEH94fBPABBQ8LIAEfEAkPBsAHDwiwBg8IIA0PAhAJDwUwBQ8JQA0PAfAJBg8NATAE",
        "DgvwBAwPBjAHDwpwDA8FMAYPDNANDwUAAgFwAQ4fCjARAh/AAg8OgA0PAbAfAvAAAQMEHwNgBw8M8AUBBQQTDg8FAxQACj+sHQOgBh8eHx4PGg8O",
        "ArADH8AMPg8uDwUwCw8G8AkGDwzwBgsPBtAJDwcwBQ8KIB8BoAESoAMPDTAODwIgAx8JMAMPDvAHBA8N0A4PBPABBQ8LIAEfEAkPBsAHDwiwBg8I",
        "IA0PAgUCCf8AAuAKDIsODAQJiwwH4AwPBjAHvwUwBg8M0A0PBQD/BAcCH8ACDw4QEUAIDwZwERAfAvADCA8MYAgPDfAFA48NEAMKHwsC8AcGjwoB",
        "DA8KsAIfwAyPBTAKDwfwCQYPDPAGCw8G0AkPBzAFDwogHwHwCQMPDTAODwIgAR8GQA4PA/AGBA8N0A4PA/ABBQ8LIAEfEAkPBsAHDwiwBg8IIA0P",
        "Bw8NCw1MDR9cDQLgDJ8CEAqfCOAMDwYwCA6dDgYwBg8M0A0PBQAOrQ4PDj0OBwIfwAIPDhAG/wIHEB8C8AMBDQ8FUAYa8AUDDAsaHwsKCwowAwwP",
        "DgbwBhEgDg8DABEAAx8EoAIfwAIBEAcPCRACATAKDwfwCQYPDPAGCw8G0AkPBzAFDwogHwLwCQMPDTAODwIwHwNACg8H8AYEDw3QDg8D8AEFDwsg",
        "AR8QCQ8GwAcPCLAGDwggDQ8DCw8OAlAMDwfwBgsPBFANDwEQCg8FUAgPCOAMDwbwBgYPDNANDwXABg8KUAIfwAIPDhAECgkKDw4ZDQ8KGQ0PDBkK",
        "BRAfAvAEBQ8N8BMNDwOABx8LAvAJDg8DQAgPDKACH/ABBw8JEAECASAKDweQAQLAB/8KB9AJDwcwBQ8KIB8C8AkDDw0wDg8CMA4PAUAGDwvwBgQP",
        "DdAODwPwAQUPCyABHxAK/wEJsAYPCCANDwIACQ8OAkACDg8E8AULDwRQDQ8BEAoPBVAIDwfgDA8G8AYGDwzQDQ8FwAYPClACH8ACDw5ABw8IEAYP",
        "BhADDw0BQB8CsAIRUAwPB+ARAvAADQ8DkAMMDw4G8AgODwNAAQ7vAfAABw8JEAf/BAKwB/8KCNAJDwcwBQ8KEAEfAvAJAw8NMA4PAjAND1ADDw7w",
        "BgQPDdAODwPwAQUPCyABHxAK/wEKsAYPCCANDwIQCQ8NAUAGDw3wBQsPBFANDwEQCg8FUAgPB+AMDwbwBgYPDNANDwXABg8LUAIfwAIPDjABHgIQ",
        "Aw8KIAcPCUAfArAL/w3wAA0PA7AJHwoB8AYODwNQCO8B8AAHDwkQB/8EArARYAEODwXAEdAJDwcwBg8KEAEfAvAJAw8NMA4PAjANDwFQDg8C8AUE",
        "Dw3QDg8D8AEFDwsgAR8QETAMDwVwEbAHDwggDQ8CIAsPC1AMDwjwBAsPBFANDwEQCg8FUAgPB+AMDwbwBgYPDdANDwXABw4LUAIfwAIPDjAKDwcw",
        "HiABDg8DMB8CsAv/DfAADQ8DwAUODw0C8AUODwNQAh8DgBEC8AEHDwkQEWAEDQVwAvAHCQ8M8A0KfwoQAR8NCggGBAHwBAR/AgEgDQ8BUAsPBvAF",
        "BA8N0A4PA/ABBn9wBw8L8AYHDw4tHwIgAQ0PBkAEHwLwAwsPBFANDwEQCg8FUAgPB+ANDwbwBgYPDdANDwXwBgIfAbADDw4wAQZADA0CIAQDQB8C",
        "sAIBcAcPDeABAvAADQ8DIAECgAIMDw4F8AQODwNgDA8I8A0HDwmgCQ8L8BADHwPwDAt/CxADfw0LBwPwAAV/Aw3fCfAFBA8N0A4PBPABBg5dDgFg",
        "Ah8C8AUIbwMwA58K8AMLDwRQDQ8BEAoPBVAIDwjgDf8KDdAOH/4HHwGwAw8O8AgfA/AGAR8E8BAODwQgBO8D8AMODwNgBw8N8A0IDwqQAQ4PBfAR",
        "DQ8I8AwBcAEgAgMEBQcKDE8OCgUB8AYN3w3wBQT/AgTwEwwPB/AFAVABUAkfOywE8AMLnwIQC58I4A7/C9D/DAOwBP8MA/AHCg8K8BAODwQgBN8H",
        "8AQfBGADHwLwDAgPCpAGDw7wEggPDvAhAwcLLw4D8AYCAcAB8AUFD/4ADwXwEwgPDPATAh8E8AoKiwwCEAmLDAjgAgHwCAEC0AIB8AgBAgGwBQ4t",
        "/AUdDgTwBwUfAvAPHwUgAQIBoAHwBAEfBXAODwfwDAkPC5ANDwbwEgQPDAPwIwEGDATwYwQLBvAUCw8K8LsBDwwE8A8TAfAWARUCcAkIA/AMAwUE",
        "kAYK8OgR8L0B8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AVAhMB8P/w+wUGBPAbCR8B",
        "8AsICQXwIQQeBPAQCQXwAwEHBPAGAgTwAQPwAgUGAfACAQcE8AcODwjwDQIB8AgD8AIICgbwAQgKBfAQCQ0OLw4KA/ABBwsK8B0DF9ADF/AEAggK",
        "DA0Ojy4NDAkFAfAHDQ8JkAHwEAgf8AwMDwhwBAcFMAYNDh8OCgLwCgMfA/AKBgkgBh8OCQLQAwofDQGgAXABDA8KAsABCw0BoAIGIAENHwoD0AMK",
        "HwzwBwwPBwINA6ABCgWgAw0OBfAGCQ4E8AELDwjwAQ0PB/AQDm8M8AEJDw3gAQ0eHw4NCdAJAkAFDw7QBQ8O8AMDDv8FDQLwBgwPCEACCg1PDg0J",
        "AfAKBw8O8AwLDwdwCA8KMApfCvAKAx8C8AkFHwgQCA0/CgOQAws/DQWgDAhgBA4fDgegAw0fCZABDA8HEAUNPwwFkAMLPw4E8AYMDwYMHweAAw0P",
        "DQGQCS8J8AQGHwrwAQr/BQbwDwEHBQMCEQgPDvABCA8M4AV/BrAIDwtABA8O0AUPDfADCQ8OBgQCITAxAgMEBgkfC/AGCw8HQA2fDQHwCQcPDvAM",
        "Cw8HcAgPCTAEAwIBAAgPDfAKAh8C8AkBCx8IIAIHDS8JAVABCi8NCAOwCR8KYAEILwsBcAMOHwkBkAMOHwggAwgNLw0EUAEJLw4IA/AICw8GBQ4f",
        "CWAEDh8LAaADDR8LAfABBR8L8AIK/wUG8BYEH/ABCA8L4AMEAgEgDQ8IsAgfBDAE/wIN8AMKDwjwAwYfArAGA2ALDwcwAR8HAgEQAQIHHwbwCQcP",
        "DvAMCw8HcAcPCYAEDw3wCgIfAvALCx8HQAUMHw4FMAYOHw0G4AEMHwtwAgsfDgNQAw4fBsACDB8GQAQLLwsCIAUNHwwG8AABkAsPBgACCx8KQAUv",
        "B+AJHw0B4AQfDAHwAgoPCPABDQ8G8BYDH/ABCA8L8AYKDwjADQ8LMAT/Ag3wAwoPB/AEDg8FoAEODwsEQAsPBzACHwFgCA8K8AkHDw7wDAsPB3AH",
        "DwmABA8N8AoCHwJwAfADCx8DUAYOHwcAAQofDQbwAwofCoAIHw4DMAIODw4E4AEMHwNQAwsfDgUBCh8NBfACDgwJBgMBQAsPBiAJHwkgBB8OA/AB",
        "Bh8NAcAEHwwB8AMKDwjwAQ0PBvAWAx/wAQcPC/AGCg8IwAUfAiAEDw7QBQ8N8AMKDwfwBAsPCKAEDi8MBCALDwcwAh8BYAQPDfAJBw8O8AwLDwdw",
        "Bw8JgAQPDfAKAh8CUAILDPADAQ0PDQFQAQofCg0fCAHwBQkfCIAEDg8OAxABDQ8OA/ABAQwPDQFgBQ4fDh8I8AMEXw0KCAUCCw8GMAgfBgACDg8N",
        "AvADBR8MAaAFHwsB8AQKDwjwAQ0PBvADBgkG8AADH/ABBw8L8AYKDwjQDQ8GIAQPDtAFDw3wAwoPB/AECQ8KwAQLLwsDAAsPBzACHwFgAh8B8AgH",
        "Dw7wDAsPB3AHDwmABA8N8AoCHwJABg4fBvADAx8KcAcvDgTwCAofBEAFARACDQ8OAwAKDw4D8AMCDg8KcAEMHw4E8AQCBggMnwsHAyAIHwQMDw4C",
        "8AUEHwuQBR8LAfAFCg8I8AENDwbwAwkPC/AAAx/wAQcPCzARkBEwCg8I0AkPCyAEDw7QBQ8N8AMKDwfwBAcPDOACCS8KDA8HMAIfAXAfAvAIBw8O",
        "8AwLDwcBDg1MDg8OXA0OAQQPDfAKAh8CIAILHw4G8AUHHwRgAw4fC/AJAQwPDQEgAg8LARACDQ8OCB8F8AUEHwVgBD8G8AcGDwsCBAYJCw4/CjAL",
        "PwPwBwYfCHAGHwrwBwoPCPABDQ8G8AMIDwvwAAMf8AEHDwswCb8KMAoPCNADHwEQBA8O0AUPDfADCg8HsAsvDQgQBQgD8AECCj8HMAIfAXAODwPw",
        "CAcPDvAMCw8HAf8CAQQPDfAKAh8CAAEILwkB8AcMDwtQAw4PDB8I8AkDHwggCw8OASACDi8I8AcJDw4BQAMODxofA/AGBg8LUAsPCgkHMAENHwfw",
        "CQkfBFAHHwnwCAoPCPABDQ8G8AMHDwuAEUADH/ABBw8LMAgPDn0ODwkwCg8I4A4PBBAEDw7QBQ8N8AMKDwegAV8H8AcDDB8HMAIfAXALBfAJBw8O",
        "8AwLDwcAAlAHDwlgAgAEDw3wCgIfAgYOHwwD8AkEHwQwAQ0PCwEGHwXwCQcfAgAFHwVAAx8N8AgBDQ8IMAIODwkQDA8NAfAFBg8LUAsPBmAKHwPw",
        "CQENCQJQAQsI8AkKDwjwAQ0PBvADB78JQAMf8AEHDwswCA8IcAgPCTAKDwjgCw8HEAQPDtAFDw3wAwoPB6ABBCIIDw3wCQsPBzACHwHwEwcPDvAM",
        "Cw8HcAcPCYAEDw3wCgIfDR8MBfAMCg8MMAoPDQEQCA8OA/AJDQ8JAQ4PClADLwXwCAUfAiANDwsgAQ0PC/AFBg8LUAsPBlADLwvwLwoPCPABDQ8G",
        "8AMHH34fCEADH/ABBw8LMAgPCHAIDwkwCg8I4AgPChAEDw7QBQ8N8AMKD74KQA4PAvAICw8HMAIfAfATBw8O8AwLDwdwBw8JgAQPDfAKAi8MBfAO",
        "BB8DEAUPDgIwCw8M8AkFHwwPDQFQCS8NAfAIDQ8JEAcPDAEwAx8E8AQGDwtQCw8GUAoPCg4PBPAEAgHwAgEC8AQKDwjwAQ0PBvADBw8LcAsPCEAD",
        "H/ABBw8LMAgPCHAIDwkwCg8I4AYPDBAEDw7QBQ8N8AMKzwlACw8F8AgLDwcwAh8B8BMHDw7wDAsPBwARQAcPCVARAAQPDfAKAh8F8BEMDwgAAQ4P",
        "BkABDg8G8AkMLwRQAR8FHwfwCAUPDgECHwNQCA8N8AQGDwtQCw8GQAIfAggPDPADAv8GAfADCv8FBvADBw8LcAsPB0ADH/ABBw8LMAgPCHAIDwkw",
        "Cg8I4AUPDRAE/wIN8AMKDweABw8JQAkPB/AICw8HMAIfAfATBw8O8AwLDwcACf8ACQAEDw3wCgIfAvARBg8OAAcPDGAHDw4B8AgGHwhgBw8LAAgP",
        "DgHwCA0PBgsPCmABDg8G8AMGDw5cDg8GQAgPCgABDg8D8AIB/wbwBAv/BQfwAwcPC3ALDwdAAx/wAQcPCzAIDwhwCA8JMAoPCOADDw4QBf8CDvAD",
        "Cg8HgAcPCUAHDwnwCAsPBzACHwHwBgMRkAcPDrABAwHACw8HAAgdbB8NHB0JAAQPDdACAZACHwKwAQLwAwEfBA4PA3ANDwjwBwENHwZgDQ8FAAEO",
        "DwfwCAgPDg8OAnAHDw4B8AIGnwZADQ8EEAkPCfACAR8E8QAEH/AABAwHAvAaBw8LcAsPB0ADH/ABBw8LMAgPCHAIDwkwCg8I4AIfEBHwAQHwAwoP",
        "B4AHDwlABg8L8AgLDwcwAh8B8Ab/DgLACw8HQAMLBCAGDwxQBA8N0A7/DA7wBAsPDg8LgAUfAvAGCy8KUAIPDgEQCA8N8AgDLweAAQ4PB/ACBg8L",
        "UAsPBjADDw4gAw8OAfACHwPwAAMf4AENLwwG8BgHDwtwCw8HQAMf8AEHDwswCA8OfQ4PCTAKDwjgAR8B8BUCEAoPB4AHDwlABQ8M8AgLDwcwAh8L",
        "A/AF/w4CwAsPB0ALDwUwCw8HQAQPDdAO/wwO8AQHP54fCfAFCR8GDw5QBg8KIAIfBPAIDe8O8AIGDwtQCw8GMAgPCTAMDwbwAh8D8AADH/ABBAkO",
        "Hw4GgAMdDh8OCfAFBw8LcAsPB0ADH/ABBw8LMAm/CjAKDwjwAB8C8BQFDgIACg8HgAcPCUADDw3wCAsPBzACPwkB8AMFE5IIDw6yAwUBwAsPBzAF",
        "DwtAAg8OAjAEDw3QAgGQCA8LwAEC8AQD7w4D8AQHHwYADQ8EQAoPBjALDwrwCAgfrh8H8AIGDwtQCw8GMAwPBTAIDwrwAh8D8AADH/ADAQgOHwsB",
        "YAZvCfAEBw8LcAsPB0ADH/ABBw8LMBGgATAKDwjwAA4PA/ATAQ4PDQEKDweABw8JQAIf8AgLDwcwAh8LHw4F8A8HDw7wDAsPByABDg8DUAoPCTAE",
        "Dw3wCggPC/AUDg8FoBHwBAYfCBAJDwlADg8CMAYfAfAHBA8OsAHwAwYPC1ALDwYgAR8BMAMPDvACHwPwAAMf8AUBCh8NAlAEBQIBAAEIHwHwAwcP",
        "C3ALDwdAAx/wAQcPC/AGCg8I8AAODwPwBgECsAYfGs8KQAIfAdASYQsPBzACHwEFDh8KAfANBw8O8AwLDwcwAgVgAgUBMAQPDfAKCA8L8BQMDwjw",
        "EAUfCiAFDw0wAw8OQAEfBfAHAR8D8A8GDwtQCw8GIAQPDFANDwTwAR8D8AADH/AHBR8NAbANDwbwAwcPC3ALDwhAAx/wAQcPC/AGCg8I8AAO/wkN",
        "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",
        "DuADBw0vB0AMXw3wCwEfoA1fC+AKDwgQAR8OHwxAAW8J8AYIHw0CUAhvCNAHCg0vDgcBYAV/AvADAQcNHwwDoAIKLwgB8AMBDg8NLw4IAYADDR8O",
        "B8AKHwIwAh8JAwIBYAECBAcODwmgBB8I0AkPCfAFBR8FMAofBmAKDwdQCA8OArAF/woE8AD/Bw3wAQEILwZQCQcEAwIEDQ8K8AMNTw0KBgOgBQMB",
        "EAIfAvABBQwfCwEgBQMRAAQfBPADCAJAAQ8OoAQCARAHDw7gCg8HEBEQBA8NQAIFAwEQCA8L8AcEDg8OA0AWBAMSCg8N8AEDBw0fDQRQBAUDAhEF",
        "Dg8J8AYGDh8GcAIJLwsC8AYMDwYCCA4vCQJQBS8KAdABDg8JMAIPDuAGDw6wCR8CwAkPCfAGCQ8NQAsPDgJQCg8HQAIfB8AFDw6CBw8Okg4PBPAA",
        "Dg8ObQ4ffQ4PDfADAw0fB6AHDw7wAwYICQwOTw4LCAQBsA4PA/ADBx8LgAsPB/ACBw8OAzABDw5QAoADH+AJDwdQAw8OoAYPC/AIAg0PDQGQAx8C",
        "8AMFDR8GsAcPDfAHAgsfCFAILwsE8AgMDwYQAQYNHwtABx8OBPABBh8CIAMPDeABHwKgAQ4PCcAIDwnwBgEODwYwAQ0PC1AKDwdACg8M0AQPDoAG",
        "Dw6QDg8E8AANDwVgAw8OcAUPDfAEAQwfBpADHwLwBwIEBw5fCwcDgA4PA/AEBR8HcAkPCfACBA4PDgMgAQ8OQAIOB3ADH+AJDwdQAw8OoAYPC/AJ",
        "Ag4PC6AODwXwBQkfBaADHwHwCAkOBlADDwoD8AoMDwZABQwKMAgfDALwAwwPByADDw1gCg4fDgoCEA0PBLAGHwKwCA8J8AcHDw4BMAMfBUAKDwcw",
        "BR8D0AQPDoAGDw6QDg8E8AANDwVgAw8OcAUPDfAFAQwfAoABHwTwCg0PBAUIDC8MgA4PA/AFBh8CYAcPC/ADAg0PDgIQAQ8OMAENDw1wAx/gCQ8H",
        "UAMPDqAGDwvQBgGQBB8IkAwPB/AGCR8EoA4PBOADAgFgAnABYAECA/ACDA8GYAIgBx8LAfAEBg8MIAMPDVABXwkQDA8GwAwPCrAIDwnwBwEODwdA",
        "CQ8NQAoPByACDg8I4AQPDoAGDw6QDg8E8AANDwVgAw8OcAUPDfAGAQ0PDJAODwbwCg0PAyABBAgKEBFADg8D8AYKDwtgBQ8M8AQBDA8MAQABDw4w",
        "Cw8NAnADH+AJDwdQAw8OMAoOCDAGDwvAAh8LBQFwBx8DgAoPCfAHCA8OAZALDwfgDv8NAfABDA8GkAUfCvAGAR8CEAMPDVABAwIBAAYPDBAJBgHA",
        "BB8DoAgPCfAIBw8NQAEODwUwCg8HIAsPDPAABA8OgAYPDpAODwTwAA0PBWADDw5wBQ8N8AcFHwWADA8H8AoNDwNwAh8CMA4PA/AGBB8BUAQPDfAF",
        "AQ0PCgABDw4gCg8NAhADGDADH+AJD34PDjAKDwgwBg8LwAU/DgoFYAsPCoAIDwrwCA0PCZAJDwngDv8NAfABDA8GgAIODwvwCAwPBRADDw2gAw8M",
        "8AMLDwqgCA8J8AgBDg8FQAkPCzAKDwcQBw8OAvAABA8OgAYPDpAODwTwAA0PBWADDw5wBQ8N8AgKDw2ACw8I8AoNDwNwAR8BMA4PA7AIBwFwDQ8G",
        "UAMPDkAW4AIODwUBDw4QCg8NAiAFDw4wAx/gCZ8OMAkPCDAGDwvQAQUJDS8OCAIwAx8DcAYPDPAIBR8BgAcPC+ACATADH6ABHwEwAQKwCgYwDA8G",
        "gAsPDQHwCAkPBxADDw2gAw8M8AMEHwIABw0KUAgPCVABHQPgCA8LQAMNBzAKDwcQAQsG8AEEDw6ABg8OkA4PBPAADQ8FYAMPDnAFDw3wCAMfBHAK",
        "DwnwCg0PA4AfATAODwOgBR8NBhACERAJDwpQAh8gBQ0fA+AFDw0BDw4ACg8MATAEDw0wAx/gCQ8HUAMPDjAJDwcwBg8L8AIETwsFIAoPCnAFDw3g",
        "AgFwDA8HgAYPDfAFAx+gAR8B8AEGHwwDEAwPBnAFHwPwCQcPCRADDw1gCAoBAAMPDPAEDA8IAAcPC1AIDwlQAh8C4AIfAqAKDwfwBgUPDoAGDw6Q",
        "Dg8E8AANDwVgAw8OcAYPDfAJDQ8JcAkPCvADEgEwDQ8DQBEQHwEwDg8DoAIJDh8MAwv/AAECCi8MBvAACA8HDw4KDwwBQAQPDTADH+AJDwdQAw8O",
        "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",
        "Ax/gCg+ODzAHCgYwBw8N8AIBHwEgCR8+H24fBsAFDARgCB8OBgcODw4F8AsDH6ABHwHwAw4PBWAJDw0ODwSABA8OwAETBQ9+DIADDwzwBQIQBg8L",
        "UAkPCVACHwHwAAQHUAgPCPAODg8FYAYPDnACHwHwCwMPDvAOBB8K0AofBPADCg8IYAYPDgIgHwEwDg8D8AcCHwHwDBIBIAEfQAECEAQPDTADH+AB",
        "8AYGGvACAR8BIAn/AQewAQ0fCwIwCh8JARACCx8J8AoDH6ABHwHwAw0PBWACHwgGAYAEDw3ABQ8MBY8MgAQPDAAHDAfwAAMPBwAG/wQB8AANDwZA",
        "Aw8M8A4ODwVgBg8OcAIfAfALAw8O8A8HHwWwBh8H8AQBDg8EQAMfBTAfATAODwPQAgFwDA8EoAEC8AUBH4AEDw0wAx/wKwEfASACAUAODwNgEdAG",
        "Dg8OBhALDw4EUAYfCvAJAx+gAR8B8AMMDwVwCQ8LoAQPDcAEDwwRcAGABA8MAAkPB/AADA8NAAf/BALgCB8CAAEwDg8CwAHgDg8FYAYPDnACHwHw",
        "AAMCAXADDw6AAQID8AQKDw4CkAIODwrwBgUPDTACDg8IQB8BMA4PA9AL/wnwBQEfgAQPDTADH8ACAfAKAQLwAAEfAZAODwTwCAEKHxkPDQJwBA4P",
        "C/ACETADH6ABHwEwAQLADA8FcAIfAZAEDw3ABA8M8AQFDAsACQ8H4AcfBAARYAgPCXAB4AQfBwAELx4vri8E0A4PBWAGDw5wAh8B8AAN/wgN8AQB",
        "Dg8KkAsPDQHwBwwPByAFDgpQHwEwDg8D0AsOLQ4PDi0fPR8OPQ4P0AIBQAEfUAECAAQPDTADH8D/DrACARABHwEQAQIBQA0PBPAKBi8NAZAEHwrw",
        "AQf/DA7ADf8KDcAEDwzwCAkPB9AEHwigCA8J8AcCDg8LEAT/BgTQDg8FYAYPDnACHwLwAA3/CA3wBQYfA3AEHwTwCAQPDgEgEVAfATAODwPwAgEO",
        "DwQQAg8OMAgPDQHwA/8BDgAEDw0wAx/ADx5tHw49Dh9tHg+gAr8GQA0PBfALBQ4PDbwOHwjwAAf/DA7Azh/OwAQPDPAICQ8HwAIODwywCA8J8AYB",
        "DQ8NARABAgEgAg8OsAECAdAfBWAGDw5wAx8D8AACEXADDw6QAQLwBgsPC3AMDwrwBAIRIAoPCWABAgABHwEwDg8D8AIJDwswHwIwCw8M8AMfXh9e",
        "Dw4ABA8OMAMfwAFwBQ8OAjADHgNwAaACD54PBkANDwXwDAMO7w4D8AABQAMfoAEfAUAB8AkEDw7wCgX/DAewAg0PDQGwCQ8J8AYLDw4DkA4PA/AL",
        "AR4GYAYPDnAEHgPwCwMPDvASBB8FUAYfAvAECf8BAAIfAjAfA/ABBB8DMA0PBDABDg8I8AIBUAEfYAEABR8wAx/wBQEODwdQBQ8OAvAEAfABDQ8F",
        "8A0DHwegEfAHAx+gAh8B8A8BHwPwCQX/DAiwAw0OA8AJDwrwBgINBKAKDwbwFgYPDvAXAw8O8BMLDwxQDQ8J8AUJH84fAAEUATAfBPAAAQ0PCEAM",
        "DwZABR8D8AgBH4ACFjAEH/AFCw8McAkPDPAWDQ8G8A4HHwPwEwQfAZACHwLwEA4PBvAJEfAKEcABA9AKDwvwFAgPCfAWBx/wFwQf8BMGHwMwBB8C",
        "8AUB8AABcAEfBfAAAggLUAoPCVALCgTwCAIf8AAFHwHwAwgPDgJwAQ0PCPAVDg8H8A8MDw0B8BIEGgGQAhoC8BAMDwrwRAgKCPAUBAkH8BYGGgHw",
        "FgQaAfASAQYBUAEF8CABFAHwCQkPC/ARAhwB4AMYAfACAx8EkAUPDQHwFBcE8A8ECQUB8EQDAvD/8HwBBLAE8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8L8HBQHwJQQMBPAMCg0L8AMFBwPwAQ4PCBAGA/ABAwbgHwgAAQgB8BQHHYAF",
        "HwLwCQoLBTAEBQKgAwUD4AMLBPACIfACBAXwARESEfACBQcB8AEh8AMDAfAYAfAKAfAnBAoE8AgBCAGwAi8KA7ACCg0/DgwIAvALBB8NAfALCg8L",
        "8AECDC8D8AANDwcAAh8LA8ADCx8C0A4PBwEMDw0DUAMNDg8ODQfwBgcPDoAEH/AKDQ8HMAsPB6AKDwngDB8MA7ABCQ1PDgwHwAIODw0GwAkObw4K",
        "AsACDh8KAqAFDA5fDgsEwAEeCQOQAgkMDQ4/Hg0KBMABDQjwCAMNBrAEAwLxCAIDBKABDR8MBvAEAwofCbAFCw4vCwSQC48N8AwJHwnwCwkPCvAA",
        "Aw4/DPAADA8HAAcOLwkBgAEIPwnQDQ8GAQgfDgRABl8G8AUGDw2AAx/wCgwPBjAKDwegCg8I0AIJDi8JAZAInwmwBQwvDAOQBa8NwAQKDi8IgAK/",
        "ArAGPwsDcA3PBrAMHwsB8AUFDh8FoA3/DAygAggNLw0F8AABCT8LAdAECQ4fCgFwDQ8IMAEEDg8F8AwLHwXwCggPCuACDg8OBQMfAuAMDwYQAQcO",
        "Hw0DYAMNLwoD4A0PBRADDR8FMAIDAQABCQ8M8AUGDwyAAx/wCgsPBjAK7wjwAQYNHw0CgAoPCwIgAQIIHwLAAwovBoAHDw0CQAIFDg8F0AEGDR8M",
        "AmAFDw4EATABBA0PCMACBgwvCQFQHwgCATABAgQLDw2wAwwfDQLwAwYvCgGgDf8MDNAECi8LAsAGDh8NBwHwAgEHDg8McA0PBFAIDwnwDAEMDw4D",
        "8AkIDwngDA8OAxALDwbgCw8GMAEJLwdABi8LA/ABDQ8FIAELHwNwAh8B8AQGDwyAAx/wCgsPBjAKH64fCPADBx8OBHALDwhgDA8G4AMMHwhwBw8L",
        "cAkPCfABBx8NAlAGDwxwBw8L8AAECx8NAjABHwGAAR8BwAgfDgPwAQUvBsACAaAGDwywAQLwAAIJHw4FkAEJHw4G8AcCDg8IYA0PBFAFDwzwDQIO",
        "Dw0B8AgIDwnQCB8EIAgPCuALDwZQBA0fCiAJHw0E8AMNDwUwAQwPDQFwDQ8E8AQGDwyAAx/wCgsPBjAKDwegCg8I8AQDDQ8OA2ALDwhgCQ8I8AEJ",
        "HwZgBw8LcAUPDPACBA4PDFAGDwxwBQ8N8AIGDg8OAyABHwFQCAQQDg8C0AUODw4C4AMfDgTwCwYPDPAQAw0fBnABDB8JAfAJBQ8OAVANDwRQAwsF",
        "8A4EHwrwCAgPCcACHwgwBQ8N4AsPBmABCR8LAQofCwHwBA0PBUABDg8IcAsPBvAEBg8MgAMf8AoLDwYwCg8HoAoPCPAFAQ0PDQFQCw8IYAcPCvAC",
        "CR8CUAcPC3ADDw7wAwMfB0AGDwxwBB/wAwINDw0BEAEfAUAIDw4BAA0PA+ADDg8NAcABDQ8OA/AMBg8M8BEBCh8EUAENDw4E8AwNDwVQDQ8E8BgH",
        "HwfwBwgPCcAKDw1AAw8I4AsPBoAGHw4fCfAGDQ8FUAUfAmAIDwjwBAYPDIADH/AKCw8GMAoPB6AKDwjwBgQfB1ALDwhgBg8M8AMLDwtQBw8LcAIf",
        "AfADBg8OATAGDwxwAwwG8AQBDQ8LEAEfATAHHwcQDAgB8AADHwvACx8E8A0GDwzwEwoPDQEwAQwPDQPwDQsPB1ANDwTwGQofA/AGCA8JsAQfBUAB",
        "BfAACw8GkAUvCPAHDQ8FYAwPB2AHDwnwBAYPDIADH4AC8AALDwYwCg8HoAoPCPAHCA8OAUALDwhgBAcC8AMDHwRABw8LgAoC8AUNDwYwBg8M8BAD",
        "HwcAAR8BIAgfB/AHBR8HoAcfB/AOBg8M8BQMDwswCQ8OAvAFBgsIUAkPDlwfBVAHCgXwEAENDw0B8AUIDwmwCw8M8AgLDwaQBC8G8AcNDwVgBg8N",
        "YAUPC/AEBg8MgAMfbi/wAAsPBjAKDwegCg8I8AcCHwVACw8I8A4KDwlABw8L8BAHDwwwBg8M8BEGDw4RHwEAAQsfB/AJCR8CgAEODwrwBhFgBg8M",
        "cBHwCgIODwQQBR8D8AYHDwpQCp8FUAoPB/ARAg4PC/AFCA8JoAEfBfAICw8GgAENDw0fA/AGDQ8FYAEODwJQBA8M8AQGDwyAA7/wAAsPBjAKDweg",
        "Cg8I8AgMDwlACw8I8A4FDw5ABw8L8BADHwEgBg8M8BIMDwgBHwEABw8OBfAKAQ0PDIAJDw4C8AYE/wQE8AsHDwoAAQ4PBvAHBg8KUBFwEVAKDwfw",
        "EgUfCPAECA8JoAYPDvAJCw8GgAkPDgELDwzwBg0PBXALDwdQAw8N8AQGDwyAAx9wAQLwAAsPBjAKD74fCPAIBw8NQAsPCPAPHwMwBw8L8BEODwMg",
        "Bg8M8BIFDw4BHwEQBwLwDAQfBmACHwfwBwT/BATwCwEODwEGDwvwCAYPCvAICg8H4BQD8gEJHwXwAwgPCaAMDwjwCQsPBnADHwYAAh8H8AUNDwVw",
        "CA8KUAIPDvAEBg8MgAMf8AoLDwYwC+8J8AgEH0ALDwjwDwwPBjAHDwvwEQwPBSAGDwzwCwIBUA0PBh8BYBHwCAoPDWAJDw3wCQFgBg8McAHwDQoP",
        "Bw0PA/AIBg8K8AgKDwfg/wgB8AIIDwmQAh8D8AkLDwZwCg8MIAcPDgHwBA0PBXAFDw1QAg8O8AQGDwyAAx/wCgsPBjAB4AHwCAIfAjALDwjwDwkP",
        "CTAHDwvwCwIBMAsPBiAGDwxAAQLwAwL/BgjwCAIfBkACHwbwEQYPDPAKAgGQBS8KkBEDsAf/DAfg/wcH0AEIIAgPCZAGDw7wBgMgCw8GYAMfAyAB",
        "Dg8H8AEBEA0PBXACDw5QAR/wBAYPDIADH/AHARALDwbwFAIRUAIfAjALDwhwAQLwBQgPCjAHDwvwC/8G8AMBH20fjQ4PB/AJCQ8NQAcPDvASBg8M",
        "8AoM/w2wCB38CB0H4AMCAfACAQLgCw8HEAgPCZAJDwrwBQMPBBALDwZgCg8KQAcPDvAABAsQDQ8FcAEfYB8B4AYgBg8MgAMf8AYHDAEACw8GAAHw",
        "BQGwDP8NAvAEBg8MMAcPC/ALDg/+Ag8O8AMBDw5gHwJwCg8H8AkDHwQwDQ8H8BIGDwzwCgz/DfA3EvAFAQwfBgAIDwmQDQ8H8AULDw4CAAsPBlAB",
        "HwRAAQ4PBdABDg8HAA0PBQADEA0+H24fAhABoAUPChAGDwwQBgRAAx9gAQIDoAEfCgALDwYADP8GA6AM/w0CoBIBUAUPDTAHDwtwARLwAA4PA/AA",
        "Aw8O8AMBDw5gDA8FcAoPB/AKDA8KIAQfAfAFATABYAYPDGARMAGwAgGgCw8FsAEC8AER8AEB8AEGAdAEDgwBcAMHoAEMHwMIDwmAAR8E8AUCDg8M",
        "AAsPBlAGDw1gCQ8L4AgfAgwPBQMPCAAN7wMAAw0DkAgfCAAFDwwABg8NATADrw2wBh8GCg8GAAz/BgOgAgGgAh8BoAECsAv/DArwAA4PA/AAAw8O",
        "8AMBDw5gCQ8HcAoPB/AKBh8BEAkPCvAGDQoCEAv/AgcQAgoOAfAICg8G8A4D/wTwAAUPDggBoAgfDgRQAgofBKABDQ8MBw8JAAIDUAMfAfAGAw4P",
        "BwsPBlALDwhgAx8B4AsPCgwPBQofCgIBwAEABh8NoAofBAUPDAADDg8LMAMffg8NwAkPDgsPBgACATACBEAEDw4BQAIBwAQBgAIfAfAJC/8MCvAA",
        "Dg8D8AADDw7wAwEPDmAIDwlwCg8H8AoBDg8GEA4PBfAFCS8HAAv/AgcBCA4fC/AICQ8I8A4CH+oLDw7wAAkvDQVwAwwfCwJAAQg/CLADDg8NDwkA",
        "Bx8ODAoJBwkPDgHwBwUPDgsPBkABHwNwDg8G4AIODw0PBQAIHwrgCB8OBLALDw4GDwwQBB8HIAMfgAHAAQ0vBmAGDwpACw8H8AMEDguAAh8B8AkC",
        "AaAIDwqwAQLwAA4PA/AAAw8O8AECAAEPDmAGDwtwCg8H8AsIDwwABQ8O8AYBBw4fDAUB8AABBQ0vCgPwCAgPCPAOAg8O4AEPDvABAgovCQEwAgkf",
        "DgZQAw0fDggB0AUvCQAIvw0MCggHBQQDAtAKLwZABQ8OgAkPC/AABy8FEAcfCMAJHwwCwAEMDw0PDCAHHwMQAx/wCAQvBmAKDwhABA8OAfACCR8H",
        "cAIfAfAQAkAIDwowBQbwCA4PA/AAAw8O8AADDgoBDw5gBQ8McAoPB/ALAx8CCw8J8AgBCC8G8AAILwoD8AoIDwnwDgIPDuABDw7wAwMMHw0DEAUv",
        "CAFQBy8JAfABCR8JAAECAwQFBwgKDs8CwAEOHwZACQ8KgAUfAfAADB8FIAcfBKAHHwrwAAENHwwwCg8LEAMf8AkKHwZQAQ4PA1AMDwjwAwsfAmAC",
        "HwHwEA0MAiAIDwogBh8E8AcODwPwAAMPDvAABx8MH30ffQ4PB/AMDg8IHwPwCgIMHwnAAgwfDQTwAQIBgAcPCYABEvACAg8O4AEPDvAFBy8FEAsK",
        "AlABCx8NA/ADAQ4PCYALDwgBAwQGCAkLDA4fAdAGHwZADQ8HgAEfBPAABR8FMAoPDgGABB8K8AIEHwwwAQ4PBQADH/AJAh8GUAYPDWAGDw7wAwEN",
        "DwtgAh8B8A8GHwMgCA8KMAsPDgLwBg7/BA7wAQQO/wcI8AwJLw3wDQgfDAKQBA4fCQHwAgv/CArwAgL/BPAGAw0fB4ADDR8J8AYGDw4BcA0PBoAB",
        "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",
        "HwXwDQUfCQ8M8BMNLwdQAz8B8AcMHwIwAQ0PDgLwEQo/AvAPDB8F8BgDHwTwFw4PCfAWCB/wbwQH0AgE8C4DHwbwFAIfCmACDS8F8A0LDwsDHwPw",
        "EQMfCg8MUAgPCg4PBfAHAx8MMAgfBfARAh8HDg8I8A8CDg8OAvAXAx8E8BcODwnwFggf8G4EDg8HsAcPDgTwLQMfBvAUBB8GcAUvBfAMAh8FAA0P",
        "CfARBw8OAx8CQA0PBgsPCvAIBx8HEAQfCvASCQ8OAQkPDvAQBB8MAfAWAx8E8BcODwnwFggf8G4CDR8HkAcfDQLwLQMfBvAUBh8EgAwfBfAMCA8O",
        "AQAHDw4B8BAMDwsADQ8HMAMfAggPDvAJCx8CAQ0PDgHwEQEODwkAAx8F8BAJHwnwFgQfBPAXDg8J8BYHHwHwbgINHwZwBx8NAvAuAx8G8BQGHwOA",
        "Bx8F8AwNDwkQAh8G8A8BHwYACA8MMAgPDAADHwTwCAIODwwJHwTwEgcfAhANDwvwEAENHwXwFQUfA/AXDg8J8BYGHwLwFAUBQAEHCx4LBfA9Ag0f",
        "BlAGHw0C8C8DHwbwFAYfA4AEHwXwCwUfBCALDwzwDwYfAgADHwIgDQ8HEA4PCPAJBT8J8BMODwsgBx8C8BADHw4C8BQKHwHwFw4PCfAWBB8G8BMF",
        "DwwEAQIGC28J8D0CDh8GMAYfDQLwMAMfBvAUBh8DgAMfBfALCw8NMAUfA/AOCg8NIA0PBhACHwIQCg8N8AoKHw0B8BIGHwUgAR8I8BEHHwzwEwsf",
        "CvAYDg8J8BcNHwnwEgqPDAoMLwTwPQIOHwUQBh8OAvAxAx8G8BQGHwOAAx8F8AoCHwcwAQ4PCfAODg8JIAkPCxAHDwwgBh8C8AgBDS8C8BIMDw1A",
        "Cg8O8BILHwnwEQEfDQHwGA4PCfAXAw4PDPATCU8NBwIgAg0H8BgCFwLwEwMOHxUfDgLwMgMfBvAUBh8DgAMfBfAKBx8CQAkPDgHwDAQfBSAEHwEA",
        "DA8HIAEfB/AICR8ODwzwEQQfB0AFHwXwEQEOHwXwEQsfCvAYDg8J8BcNHwjwFAIHCAYDYAHwGAMOHw4C8BMDDj8OA/AHAwIB8AgBAgPQAx8G8BQG",
        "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",
        "GwQfBPASAh8G8JEBHweADR/wCwUvBIACHwvwCAwfAoAJDQnwCg0PDpAFLwTwCAwPDZAFDAYB8AwIHwpQAx8OAvAQCh8B8BAHHwvwFgoPDfAbCg8N",
        "8BMCHwbwkg4PC4AJH/ALBR8LoAofAfAGAR8K8BYCHwmgDB8E8AcBHwfwGwwfBUAMHwXwEQofAfARCx8I8BUKDw3wGgEfB/ATAh8G8JIHHwVwBx/w",
        "CwUfB6AIHwPwBgQfB/AWBR8HoAkfBPAHBB8E8BsDHw4BIAgfCvASCh8B8BEBDh8E8BQKDw3wGgcfAfATAh8G8JMLHwoDUAcf8AsFHwWgBh8F8AYG",
        "HwXwFgYfBaAGHwTwBwYfA/AcBx8KEAMfDQHwEgofAfASBB8OAvATCg8N8BoNDwrwFAIfBvCUCC8OCwkIBwYKH/ALBR8DoAQfBvAGBh8D8BYGHwSg",
        "BR8E8AcG/wAG8A8LHwUADB8E8BMKHwHwEwcfDPATCg8N8BkEHwTwFAIfBvCVAQcLDn/wCwUfBaAFHwXwBgUfBfAWBR8FoAcfBPAHBf8ABfAPAQ4P",
        "DgkfCPATAg4fB/AUCx8I8BIKDw3wGQoPDfAVAh8G8JkCAxUGCx/wCwUfB6AHHwTwBgQfB/AWBB8HoAkfBPAHBB8GkgcfA/AQBT8M8BQLLw4C8BMB",
        "DR8F8BEKDw3wGAEfB/AVAh8G8BIBErATAvBqBx/wCwUfCqAKHwHwBgEfCvAWAR8KoAwfBPAHAR8IkAkPDvASCi8C8BMFHwsfC/AUAx8OAvAQCg8N",
        "8BgGHwLwFQIfBvASBB8IkAcfBvBfAwaACA8O8AsFLwOAAh8M8AgLHwKADAsF8AoMHwKAAy8E8AgLDw2QDQ8J8BEBDS8H8BIBDg8OAQgfBvAUBx8M",
        "8BAKDw3wGAwPC/AWAh8G8BMKHwNwAg4PC/BfCB8FcAoPDPALBS8MgAkfBvAIBR8KcAYfCPAKBR8KgAwvBPAIBR8IcAcfBPARCh8NHwPwEQofBgAB",
        "DQ8OAfAUCh8J8A8KDw3wFwMfBfAWAh8G8BMBDg8LcAofAvBfAg4PDgNQAx8J8AsFHwwPDAJQCB8M8AoLHwoBQAQfDQHwCwwfCQFAAwwPDR8E8AkL",
        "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",
        "8P/w//D/8P/w//D/8P/w//Co",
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

local Island7Rules = (function()
local registry = WorldRegistry
local Link = InterconnectRules

local Farm = { plot_count = 6, nest_count = 4, growth_seconds = 45, coin_seconds = 30, coin_limit = 10, seed_cost = 5 }
Farm.crops = {
    { id = "fruit_starberry", name = "星莓", coins = 15 },
    { id = "fruit_cloud_pumpkin", name = "云朵南瓜", coins = 20 },
    { id = "fruit_golden_sunflower", name = "黄金向日葵", coins = 25 },
}
Farm.offers = {
    { id = "headwear_cat_ears", slot = "head", coins = 24, crop = 1, fruit = 2 },
    { id = "headwear_star_crown", slot = "head", coins = 40, crop = 3, fruit = 2 },
    { id = "headwear_cloud_hat", slot = "head", coins = 32, crop = 2, fruit = 2 },
    { id = "trail_kite_prism", slot = "trail", coins = 55, crop = 3, fruit = 3 },
    { id = "trail_kart_prism", slot = "trail", coins = 55, crop = 1, fruit = 3 },
}

local currency = "coin_star"
local wallet_limit = registry.items[currency].max_stack
local stamp_limit = 4102444800
local pet_ids = {}
for _, id in ipairs(registry.pet_ids) do pet_ids[id] = true end

local function table_or_empty(value)
    return type(value) == "table" and value or {}
end

local function integer(value)
    return type(value) == "number" and math.tointeger(value) or nil
end

local function bounded(value, limit)
    return math.max(0, math.min(integer(value) or 0, limit))
end

function Farm.valid_time(value)
    local stamp = integer(value)
    return stamp and stamp > 0 and stamp <= stamp_limit and stamp or nil
end

function Farm.restore(raw, pets)
    if type(raw) ~= "table" then return nil end
    local out = { plots = {}, nests = {}, fruit = {}, owned = {}, outfit = {}, pet_coins_collected = bounded(raw.pet_coins_collected, 999999) }
    local plots, nests = table_or_empty(raw.plots), table_or_empty(raw.nests)
    local fruit, owned, outfit = table_or_empty(raw.fruit), table_or_empty(raw.owned), table_or_empty(raw.outfit)
    local assigned = {}
    for i = 1, Farm.plot_count do
        local key = tostring(i)
        local row = table_or_empty(plots[key])
        if Farm.crops[integer(row.crop) or 0] then
            local ripe_at = Farm.valid_time(row.ripe_at) or 0
            out.plots[key] = { crop = row.crop, ripe_at = ripe_at,
                link_dew = ripe_at > 0 and row.link_dew == true or nil }
        end
    end
    for i = 1, Farm.nest_count do
        local key = tostring(i)
        local row = table_or_empty(nests[key])
        local pet, at = row.pet, Farm.valid_time(row.at)
        if pet_ids[pet] and at and not assigned[pet] and table_or_empty(pets[pet]).owned then
            out.nests[key] = { pet = pet, at = at, pending = bounded(row.pending, Farm.coin_limit) }
            assigned[pet] = true
        end
    end
    for _, crop in ipairs(Farm.crops) do
        local count = bounded(fruit[crop.id], registry.expansion.items[crop.id].max_stack)
        if count > 0 then out.fruit[crop.id] = count end
    end
    for _, offer in ipairs(Farm.offers) do
        if owned[offer.id] == true then
            out.owned[offer.id] = true
            if outfit[offer.slot] == offer.id then out.outfit[offer.slot] = offer.id end
        end
    end
    return out
end

function Farm.balance(nest, now)
    if not nest then return 0, now end
    if not now or now <= nest.at then return nest.pending, nest.at end
    local ticks = math.floor((now - nest.at) / Farm.coin_seconds)
    return math.min(Farm.coin_limit, nest.pending + ticks), nest.at + ticks * Farm.coin_seconds
end

local function plot_action(profile, data, action, key, choice, now)
    local inventory = profile.inventory_map
    local row = data.plots[key]
    if action == "sow" then
        local crop_index = integer(choice)
        if row then return nil, "occupied" end
        if not Farm.crops[crop_index or 0] then return nil, "invalid_crop" end
        if inventory[currency] < Farm.seed_cost then return nil, "coins" end
        inventory[currency] = inventory[currency] - Farm.seed_cost
        data.plots[key] = { crop = crop_index, ripe_at = 0 }
    elseif action == "water" then
        if not row or row.ripe_at > 0 then return nil, "already_watered" end
        local use_dew = choice == "dew"
        local seconds, reason = Link.water(profile, use_dew, Farm.growth_seconds)
        if not seconds then return nil, reason end
        row.ripe_at, row.link_dew = now + seconds, use_dew or nil
        return { action = action, seconds = seconds }
    elseif action == "harvest" then
        if not row or row.ripe_at == 0 or row.ripe_at > now then return nil, "not_ripe" end
        local crop = Farm.crops[row.crop]
        local amount = data.fruit[crop.id] or 0
        local harvest = Link.crop_quantity(row)
        if amount + harvest > registry.expansion.items[crop.id].max_stack or inventory[currency] + crop.coins > wallet_limit then
            return nil, "full"
        end
        data.plots[key] = nil
        data.fruit[crop.id] = amount + harvest
        inventory[currency] = inventory[currency] + crop.coins
        Link.mark(profile,"harvest")
        return { action = action, coins = crop.coins, item = crop.id, amount = harvest }
    end
    return { action = action }
end

local function assign(data, pets, key, pet, now)
    local current = data.nests[key]
    if current and Farm.balance(current, now) > 0 then return nil, "claim_first" end
    if pet ~= "" then
        if not pet_ids[pet] or not table_or_empty(pets[pet]).owned then return nil, "pet_required" end
        for slot, nest in pairs(data.nests) do
            if nest.pet == pet then return nil, slot == key and "same_pet" or "pet_assigned" end
        end
        data.nests[key] = { pet = pet, at = now, pending = 0 }
    else
        if not current then return nil, "empty" end
        data.nests[key] = nil
    end
    return { action = "assign", pet = pet }
end

local function claim(data, inventory, key, now, one)
    local room = wallet_limit - inventory[currency]
    if room <= 0 then return nil, "full" end
    local amount = 0
    for i = 1, Farm.nest_count do
        local slot = tostring(i)
        local nest = data.nests[slot]
        if nest and (not key or key == slot) then
            local ready, at = Farm.balance(nest, now)
            local take = math.min(ready, room - amount, one and 1 or Farm.coin_limit)
            if take > 0 then
                nest.pending, nest.at = ready - take, at
                amount = amount + take
            end
        end
    end
    if amount == 0 then return nil, "empty" end
    inventory[currency] = inventory[currency] + amount
    data.pet_coins_collected = math.min(999999, data.pet_coins_collected + amount)
    return { action = "claim", coins = amount }
end

local function buy(profile, data, action, offer, payment)
    if not offer then return nil, "invalid_offer" end
    local inventory = profile.inventory_map
    if action == "equip" then
        if not data.owned[offer.id] then return nil, "not_owned" end
        data.outfit[offer.slot] = data.outfit[offer.slot] ~= offer.id and offer.id or nil
        return { action = "equip", item = offer.id }
    end
    if data.owned[offer.id] then return nil, "owned" end
    if payment == "coins" then
        if inventory[currency] < offer.coins then return nil, "coins" end
        inventory[currency] = inventory[currency] - offer.coins
    elseif payment == "fruit" then
        local fruit = Farm.crops[offer.crop].id
        local quantity = data.fruit[fruit] or 0
        if quantity < offer.fruit then return nil, "fruit" end
        data.fruit[fruit] = quantity - offer.fruit
    elseif payment == "wind" then
        local paid, reason = Link.shop_ticket(profile, offer.slot)
        if not paid then return nil, reason end
    else
        return nil, "invalid_payment"
    end
    data.owned[offer.id], data.outfit[offer.slot] = true, offer.id
    return { action = "buy", item = offer.id }
end

-- Successful actions mutate the shared profile once. The world host owns the profile writer.
function Farm.apply(profile, action, index, choice, now)
    now = Farm.valid_time(now)
    if not now then return nil, "clock" end
    if type(profile) ~= "table" or type(profile.inventory_map) ~= "table" or type(profile.pets) ~= "table"
        or not integer(profile.inventory_map[currency]) or not action then return nil, "profile" end
    local data = profile.island7_farm or Farm.restore({}, profile.pets)
    local n = integer(index)
    local result, reason
    if action == "sow" or action == "water" or action == "harvest" then
        if not n or n < 1 or n > Farm.plot_count then return nil, "invalid_plot" end
        result, reason = plot_action(profile, data, action, tostring(n), choice, now)
    elseif action == "assign" or action == "collect_one" or action == "collect_nest" then
        if not n or n < 1 or n > Farm.nest_count then return nil, "invalid_nest" end
        if action == "assign" then
            result, reason = assign(data, profile.pets, tostring(n), choice, now)
            if result and choice ~= "" then Link.mark(profile,"nest") end
        else
            result, reason = claim(data, profile.inventory_map, tostring(n), now, action == "collect_one")
        end
    elseif action == "collect_all" then
        result, reason = claim(data, profile.inventory_map, nil, now)
    elseif action == "buy" or action == "equip" then
        result, reason = buy(profile, data, action, Farm.offers[n or 0], choice)
    end
    if result then profile.island7_farm = data end
    return result, reason
end

return Farm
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

local Registry = WorldRegistry
local Farm = Island7Rules
local Link = InterconnectRules
local Hud = ExpansionHUD
local World = ExpansionWorld
local Lifetime = SharedLifetime
local log = require("official.core.logger").create("island-seven-farm")
local U, Actors = CS.UnityEngine, CS.DouyinActorService
local V, Q = U.Vector3, U.Quaternion
local center = Registry.expansion.islands.pet_farm.center
local plots, nests, crops, pets = {}, {}, {}, {}
local material, costume, costume_key, costume_actor, trail, hud, shop
local panel, selected, notice, notice_until, next_sample, next_pickup, next_bind = nil,nil,nil,0,0,0,0

local messages = { clock="服务器时间同步中", profile="存档连接中", coins="星光币不足", fruit="星果数量不足",
    full="请留出背包或星光币空间", occupied="这格田已经播种", already_watered="这格田已浇水",
    not_ripe="星果还没有成熟", pet_required="请先解锁这只萌宠", claim_first="请先取走小窝前的星光币",
    pet_assigned="这只萌宠已派驻其它小窝", same_pet="这只萌宠正在这里驻守", owned="已拥有这款装扮",
    not_owned="请先兑换这款装扮", empty="目前没有可收取星光币" }

local crops_title = {"星莓", "云朵南瓜", "黄金向日葵"}
local function notify(text, now) notice, notice_until = text, now + 2.4 end

local function guard(action, now)
    local ok, reason = pcall(action,now)
    if not ok then
        panel, selected = nil,nil
        log:warnOnce("farm-action",tostring(reason))
        if hud then hud:hide() end
    end
end

local function bind_world()
    for i = 1, Farm.plot_count do
        if not plots[i] then
            local root = World.find(string.format("farm_plot_%02d",i))
            local point = World.child(root,"PlantCenter")
            if point then plots[i] = { point=point, index=i, kind="plot" } end
        end
    end
    for i = 1, Farm.nest_count do
        if not nests[i] then
            local root = World.find(string.format("farm_nest_%02d",i))
            local point = World.child(root,"NestCushion")
            if point then nests[i] = { point=point, index=i, kind="nest", coins={} } end
        end
    end
    if not shop then
        local root = World.find("farm_dessert_house")
        local point = World.child(root,"DessertEntrance")
        if point then shop = { point=point, kind="shop" } end
    end
    for i = 1, #Farm.crops do crops[i] = crops[i] or World.find("farm_crop_display_"..i) end
    local bank = self.transform:Find("farm_pet_templates")
    if bank then
        for _, id in ipairs(Registry.pet_ids) do
            pets[id] = pets[id] or bank:Find(id)
        end
    end
end

local function clone(template, name, point, scale)
    if not template then return end
    local object = U.Object.Instantiate(template.gameObject)
    object.name = name
    object.transform.position = point
    object.transform.rotation = Q.identity
    object.transform.localScale = V.one * scale
    object:SetActive(true)
    return object
end

local function sync_plot(item, row, stamp)
    local crop = row and row.crop
    if item.crop ~= crop or (crop and not Lifetime.alive(item.display)) then
        if Lifetime.alive(item.display) then U.Object.Destroy(item.display) end
        item.crop, item.display = crop,nil
        if crop then
            item.display = clone(crops[crop],"FarmCropVisual_"..item.index,item.point.position,.20)
        end
    end
    if Lifetime.alive(item.display) then
        local t = stamp and row.ripe_at > 0 and math.max(0,math.min(1,1-(row.ripe_at-stamp)/Farm.growth_seconds)) or 0
        item.display.transform.localScale = V.one * (.20 + .57*t)
    end
end

local function coin_position(item, slot)
    return item.point.position + V((slot-1)%5*.27-.54,.17 + .07*math.floor((slot-1)/5),-1.08)
end

local function sync_nest(item, row, stamp)
    local pet = row and row.pet
    if item.pet ~= pet or (pet and not Lifetime.alive(item.display)) then
        if Lifetime.alive(item.display) then U.Object.Destroy(item.display) end
        item.pet, item.display = pet,nil
        if pet then item.display = clone(pets[pet],"FarmPetVisual_"..item.index, item.point.position + V(0,.10,0),.52) end
    end
    local ready = Farm.balance(row,stamp)
    for i=1, math.max(#item.coins,ready) do
        local coin = item.coins[i]
        if i <= ready then
            if not Lifetime.alive(coin) then
                coin = World.primitive("FarmStarCoin_"..item.index.."_"..i,U.PrimitiveType.Cylinder,nil,material.coin,V(.21,.033,.21))
                item.coins[i] = coin
            end
            coin.transform.position = coin_position(item,i)
            coin.transform.rotation = Q.Euler(78,0,(i%2)*18-9)
            if not coin.activeSelf then coin:SetActive(true) end
        elseif Lifetime.alive(coin) and coin.activeSelf then
            coin:SetActive(false)
        end
    end
    return ready
end

local function accessory(name, parent, color, position, size, angle)
    local object = World.primitive(name,U.PrimitiveType.Sphere,parent,color,size)
    object.transform.localPosition = position
    object.transform.localRotation = Q.Euler(0,0,angle or 0)
    return object
end

local function dress(actor, outfit)
    local item = outfit and outfit.head
    if item ~= costume_key or costume_actor ~= actor or (item and not Lifetime.alive(costume)) then
        if Lifetime.alive(costume) then U.Object.Destroy(costume) end
        costume,costume_key,costume_actor = nil,item,actor
        local head = item and actor and actor:GetBoneTransform(U.HumanBodyBones.Head)
        if Lifetime.alive(head) then
            costume = U.GameObject("StarFarmHeadwear_"..item)
            costume.transform:SetParent(head,false)
            costume.transform.localPosition = V(0,.24,0)
            if item == "headwear_cat_ears" then
                accessory("PeachBand",costume.transform,material.peach,V(0,0,0),V(.33,.055,.27),0)
                for _, sign in ipairs({-1,1}) do
                    accessory("CatEar",costume.transform,material.peach,V(sign*.12,.068,.01),V(.10,.16,.09),sign*-19)
                    accessory("EarInset",costume.transform,material.cream,V(sign*.12,.073,.048),V(.05,.098,.035),sign*-19)
                end
            elseif item == "headwear_star_crown" then
                accessory("GoldCrown",costume.transform,material.coin,V(0,.01,0),V(.27,.10,.25),0)
                for i=1,5 do
                    local a = i*math.pi*2/5
                    accessory("CrownGlint",costume.transform,material.cream,V(.108*math.cos(a),.075,.108*math.sin(a)),V(.052,.093,.052),0)
                end
            else
                for i=-1,1 do
                    accessory("CloudPuff",costume.transform,material.cream,V(i*.09,.04+(.03*(1-math.abs(i))),0),V(.17,.133,.24),0)
                end
            end
        end
    end
    local kite = actor and outfit and outfit.trail == "trail_kite_prism" and World.find("StarlightKite")
    local flying = Lifetime.alive(kite) and actor:CanMove() and not actor:IsGrounded()
        and (actor.position-kite.position).sqrMagnitude<4 and actor.velocity.sqrMagnitude>.04
    if flying and not Lifetime.alive(trail) then
        trail = U.GameObject("FarmKitePrismTrail")
        trail.transform:SetParent(kite,false)
        trail.transform.localPosition = V(0,.15,-.75)
        local ribbon = trail:AddComponent(typeof(U.TrailRenderer))
        ribbon.material = material.prism
        ribbon.time,ribbon.startWidth,ribbon.endWidth = .42,.26,0
        ribbon.startColor,ribbon.endColor = U.Color(1,.45,.8,.93),U.Color(.3,.95,1,0)
    elseif not flying and Lifetime.alive(trail) then
        U.Object.Destroy(trail)
        trail=nil
    end
end

local function nearby(actor, target, radius)
    return actor and target and Lifetime.alive(target.point) and (actor.position - target.point.position).sqrMagnitude <= radius*radius
end

local function run(action, index, option, target, now)
    local actor = Actors.GetLocalActor()
    if not World.can_act(actor) or (target and not nearby(actor,target,3.6)) then return end
    local work = World.workshop()
    if not work or not work.CommitExpansionProfile then notify(messages.profile,now); return end
    local stamp = World.server_time()
    local result, reason = work.CommitExpansionProfile(actor,function(profile)
        return Farm.apply(profile,action,index,option,stamp)
    end)
    if not result then notify(messages[reason] or ({dew="星海露珠不足",wind="疾风星券不足"})[reason] or "暂时无法操作",now); return end
    if action == "harvest" then notify(("收获 %s ×%d  星光币 +%d"):format(Registry.expansion.items[result.item].name,result.amount,result.coins),now)
    elseif action == "sow" then notify("已播种 点击浇水",now)
    elseif action == "water" then notify(("已浇水  %d 秒后成熟"):format(result.seconds),now)
    elseif action == "buy" then notify("兑换成功 已装备",now)
    elseif action == "assign" then notify(option == "" and "萌宠已回背包" or "萌宠开始驻守",now)
    elseif result.coins then notify(("收取星光币 +%d"):format(result.coins),now) end
end

local function sketch(screen,title)
    local width = math.min(584,screen.lane_right-screen.lane_left)
    local total = 230
    if width < 186 or screen.bottom-screen.top < total then return end
    local left, top = screen.center - width/2, screen.top + math.max(0,(screen.bottom-screen.top-total)*.28)
    hud:shape("FarmPanel",left,top,width,total,Hud.panel)
    hud:label("FarmHeader",title,left+8,top+2,width-82,52,24,Hud.ink,Hud.panel)
    hud:button("FarmClose","关闭",left+width-65,top+4,58,56,Hud.peach,function() panel,selected=nil,nil end)
    return left+8,top+64,width-16
end

local function draw_plot(screen,target,data,stamp,profile)
    local row = data.plots and data.plots[tostring(target.index)]
    local title = "第 "..target.index.." 格星果田"
    local x,y,w = sketch(screen,title)
    if not x then return end
    if not row then
        hud:label("FarmInfo","每格播种 5 星光币",x,y,w,36)
        local bw = (w-16)/3
        for i,name in ipairs(crops_title) do
            hud:button("FarmSeed"..i,name,x+(i-1)*(bw+8),y+42,bw,56,Hud.mint,function(now) run("sow",target.index,i,target,now) end)
        end
    elseif row.ripe_at == 0 then
        hud:label("FarmInfo",Farm.crops[row.crop].name.." 等待浇水",x,y,w,42)
        local half = (w-8)/2
        hud:button("FarmWater","清水 45 秒",x,y+49,half,56,Hud.mint,function(now) run("water",target.index,nil,target,now) end)
        local dew = Link.quantity(profile,"link_star_dew")
        hud:button("FarmDew",("星海露珠 %d"):format(dew),x+half+8,y+49,half,56,dew>0 and Hud.gold or Hud.muted,
            function(now) run("water",target.index,"dew",target,now) end)
    elseif stamp and stamp >= row.ripe_at then
        hud:label("FarmInfo",Farm.crops[row.crop].name..(row.link_dew and " 已成熟 · 双倍收获" or " 已成熟"),x,y,w,42)
        hud:button("FarmHarvest","收获",x,y+49,w,56,Hud.gold,function(now) run("harvest",target.index,nil,target,now) end)
    else
        local wait = stamp and ("还需 %d 秒"):format(math.max(0,row.ripe_at-stamp)) or messages.clock
        hud:label("FarmInfo",Farm.crops[row.crop].name.."  "..wait,x,y,w,56)
    end
end

local function draw_nest(screen,target,profile,data,stamp)
    local nest = data.nests and data.nests[tostring(target.index)]
    local x,y,w = sketch(screen,"萌宠小窝 "..target.index)
    if not x then return end
    if nest then
        local ready = Farm.balance(nest,stamp)
        local seconds = stamp and (Farm.coin_seconds - math.max(0,stamp-nest.at)%Farm.coin_seconds) or 0
        local next_text = ready == Farm.coin_limit and "已集满" or ("下枚 %d 秒"):format(seconds)
        hud:label("FarmInfo",("%s  %d 枚  %s"):format(Registry.items[nest.pet].name,ready,next_text),x,y,w,41)
        local bw=(w-8)/2
        hud:button("FarmCollectNest","收取小窝",x,y+48,bw,56,Hud.gold,function(now) run("collect_nest",target.index,nil,target,now) end)
        hud:button("FarmRecallPet","召回萌宠",x+bw+8,y+48,bw,56,Hud.peach,function(now) run("assign",target.index,"",target,now) end)
        return
    end
    local available = {}
    for _,id in ipairs(Registry.pet_ids) do
        if profile.pets[id] and profile.pets[id].owned then available[#available+1] = id end
    end
    if #available == 0 then hud:label("FarmInfo","先在抓娃娃机解锁萌宠",x,y,w,56); return end
    local bw=(w-16)/3
    for i,id in ipairs(available) do
        local col,row=(i-1)%3,math.floor((i-1)/3)
        hud:button("FarmPet"..i,Registry.items[id].name,x+col*(bw+8),y+row*61,bw,56,Hud.mint,
            function(now) run("assign",target.index,id,target,now) end)
    end
end

local function draw_shop(screen,target,data)
    local offer = selected and Farm.offers[selected]
    local title = offer and Registry.expansion.items[offer.id].name or "猫猫甜品屋"
    local x,y,w = sketch(screen,title)
    if not x then return end
    local bw=(w-16)/3
    if not offer then
        for i,row in ipairs(Farm.offers) do
            local col,line=(i-1)%3,math.floor((i-1)/3)
            local owned=(data.owned or {})[row.id]
            hud:button("FarmOffer"..i,Registry.expansion.items[row.id].name,x+col*(bw+8),y+line*61,bw,56,
                owned and Hud.mint or Hud.gold,function() selected=i end)
        end
        return
    end
    local own = (data.owned or {})[offer.id]
    local equipped = (data.outfit or {})[offer.slot] == offer.id
    local crop = Farm.crops[offer.crop]
    hud:label("FarmInfo",own and (equipped and "已装备" or "已收藏") or ("%d 星光币 或 %s ×%d"):format(offer.coins,crop.name,offer.fruit),x,y,w,36)
    hud:button("FarmShopBack","返回",x,y+43,bw,56,Hud.peach,function() selected=nil end)
    if own then
        hud:button("FarmEquip",equipped and "收起" or "装备",x+bw+8,y+43,bw*2+8,56,Hud.mint,
            function(now) run("equip",selected,nil,target,now) end)
    else
        hud:button("FarmPayCoins","星光币兑换",x+bw+8,y+43,bw,56,Hud.gold,function(now) run("buy",selected,"coins",target,now) end)
        hud:button("FarmPayFruit","星果兑换",x+2*(bw+8),y+43,bw,56,Hud.mint,function(now) run("buy",selected,"fruit",target,now) end)
        hud:button("FarmPayWind",("疾风星券 ×%d"):format(Link.offer_tickets(offer.slot)),x,y+103,w,56,Hud.gold,
            function(now) run("buy",selected,"wind",target,now) end)
    end
end

local function active_site(actor)
    if nearby(actor,shop,3.6) then return shop end
    local best,target = 3.25^2
    for _,list in ipairs({plots,nests}) do
        for _,spot in pairs(list) do
            if Lifetime.alive(spot.point) then
                local d=(actor.position-spot.point.position).sqrMagnitude
                if d < best then best,target=d,spot end
            end
        end
    end
    return target
end

local function render(now)
    local screen = hud:begin_frame()
    local actor = Actors.GetLocalActor()
    local workshop = actor and World.workshop()
    local profile = workshop and workshop.GetExpansionProfile and workshop.GetExpansionProfile(actor)
    local data = profile and profile.island7_farm or {}
    dress(actor,data.outfit)
    local p = actor and actor.position
    if not screen or not p or (p.x-center.x)^2+(p.z-center.z)^2 > 48^2 or math.abs(p.y-center.y)>9 then
        panel,selected=nil,nil
        hud:end_frame()
        return
    end
    if now >= next_bind then next_bind=now+1; bind_world() end
    local stamp = World.server_time()
    for i,plot in pairs(plots) do sync_plot(plot,data.plots and data.plots[tostring(i)],stamp) end
    local available, total = World.can_act(actor),0
    for i,nest in pairs(nests) do
        local ready=sync_nest(nest,data.nests and data.nests[tostring(i)],stamp)
        total=total+ready
        if available and ready>0 and not panel and now >= next_pickup
            and (p - coin_position(nest,1)).sqrMagnitude < .75^2 then
            next_pickup=now+.65
            run("collect_one",i,nil,nest,now)
        end
    end
    if available then
        local site = active_site(actor)
        if panel and panel ~= site then panel,selected=nil,nil end
        if not profile then
            hud:label("FarmLoading",messages.profile,screen.center-100,screen.bottom-56,200,56)
        elseif panel then
            if panel.kind=="plot" then draw_plot(screen,panel,data,stamp,profile)
            elseif panel.kind=="nest" then draw_nest(screen,panel,profile,data,stamp)
            else draw_shop(screen,panel,data) end
        elseif site then
            local titles={ plot="查看星果田", nest="萌宠星光小窝", shop="猫猫甜品屋" }
            hud:button("FarmOpen",titles[site.kind],screen.center-101,screen.bottom-56,202,56,Hud.mint,function()
                if nearby(Actors.GetLocalActor(),site,3.6) then panel=site end
            end)
        end
        if profile and not panel and total>0 and screen.top+124<screen.height*.55 then
            hud:button("FarmCollectAll",("全部收取 %d"):format(total),screen.right-136,screen.top+62,136,56,Hud.gold,
                function(t) run("collect_all",nil,nil,nil,t) end)
        end
    else
        panel,selected=nil,nil
    end
    if notice and now<notice_until then
        local w=math.min(310,screen.lane_right-screen.lane_left)
        hud:label("FarmNotice",notice,screen.center-w/2,screen.bottom-112,w,44)
    end
    hud:end_frame()
end

function Start()
    hud=Hud.new("IslandSevenHUD",258,guard)
    material={coin=World.material(U.Color(1,.74,.26,1)),peach=World.material(U.Color(.99,.47,.69,1)),
        cream=World.material(U.Color(1,.96,.84,1)),prism=World.material(U.Color(1,.58,.84,.85))}
    bind_world()
end

function Update()
    local now=U.Time.realtimeSinceStartup
    if hud and now>=next_sample then
        next_sample=now+.18
        guard(render,now)
    end
end

function OnDisable()
    panel,selected=nil,nil
    if hud then hud:hide() end
end

function OnActorDespawned(actor)
    if actor and actor.isLocal then OnDisable(); dress(nil,nil) end
end

function OnDestroy()
    OnDisable()
    dress(nil,nil)
    for _,list in ipairs({plots,nests}) do
        for _,site in pairs(list) do
            if Lifetime.alive(site.display) then U.Object.Destroy(site.display) end
            for _,coin in ipairs(site.coins or {}) do if Lifetime.alive(coin) then U.Object.Destroy(coin) end end
        end
    end
    Lifetime.dispose()
end
