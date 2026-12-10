---@id 64979fa9-061e-4bb4-af27-f2c7463b580d
---@referenceName island6_carnival.lua
---@displayName 糖果星光游乐场
---@start
---@varSync e3ArenaLedger:string
---@hidden
---@end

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
        [19968] = { 95, 34.000 },
        [19969] = { 96, 34.000 },
        [19977] = { 97, 34.000 },
        [19978] = { 98, 34.000 },
        [19979] = { 99, 34.000 },
        [19981] = { 100, 34.000 },
        [19982] = { 101, 34.000 },
        [19990] = { 102, 34.000 },
        [19996] = { 103, 34.000 },
        [20013] = { 104, 34.000 },
        [20027] = { 105, 34.000 },
        [20048] = { 106, 34.000 },
        [20056] = { 107, 34.000 },
        [20107] = { 108, 34.000 },
        [20113] = { 109, 34.000 },
        [20116] = { 110, 34.000 },
        [20142] = { 111, 34.000 },
        [20170] = { 112, 34.000 },
        [20174] = { 113, 34.000 },
        [20180] = { 114, 34.000 },
        [20195] = { 115, 34.000 },
        [20202] = { 116, 34.000 },
        [20221] = { 117, 34.000 },
        [20301] = { 118, 34.000 },
        [20316] = { 119, 34.000 },
        [20391] = { 120, 34.000 },
        [20809] = { 121, 34.000 },
        [20820] = { 122, 34.000 },
        [20837] = { 123, 34.000 },
        [20840] = { 124, 34.000 },
        [20845] = { 125, 34.000 },
        [20869] = { 126, 34.000 },
        [20877] = { 127, 34.000 },
        [20892] = { 128, 34.000 },
        [20896] = { 129, 34.000 },
        [20914] = { 130, 34.000 },
        [20923] = { 131, 34.000 },
        [20928] = { 132, 34.000 },
        [20986] = { 133, 34.000 },
        [20998] = { 134, 34.000 },
        [21015] = { 135, 34.000 },
        [21040] = { 136, 34.000 },
        [21048] = { 137, 34.000 },
        [21050] = { 138, 34.000 },
        [21069] = { 139, 34.000 },
        [21097] = { 140, 34.000 },
        [21151] = { 141, 34.000 },
        [21160] = { 142, 34.000 },
        [21271] = { 143, 34.000 },
        [21315] = { 144, 34.000 },
        [21335] = { 145, 34.000 },
        [21345] = { 146, 34.000 },
        [21451] = { 147, 34.000 },
        [21457] = { 148, 34.000 },
        [21462] = { 149, 34.000 },
        [21487] = { 150, 34.000 },
        [21488] = { 151, 34.000 },
        [21491] = { 152, 34.000 },
        [21516] = { 153, 34.000 },
        [21518] = { 154, 34.000 },
        [21521] = { 155, 34.000 },
        [21548] = { 156, 34.000 },
        [21560] = { 157, 34.000 },
        [21709] = { 158, 34.000 },
        [21796] = { 159, 34.000 },
        [22238] = { 160, 34.000 },
        [22242] = { 161, 34.000 },
        [22280] = { 162, 34.000 },
        [22312] = { 163, 34.000 },
        [22330] = { 164, 34.000 },
        [22343] = { 165, 34.000 },
        [22346] = { 166, 34.000 },
        [22352] = { 167, 34.000 },
        [22363] = { 168, 34.000 },
        [22402] = { 169, 34.000 },
        [22443] = { 170, 34.000 },
        [22659] = { 171, 34.000 },
        [22771] = { 172, 34.000 },
        [22797] = { 173, 34.000 },
        [22806] = { 174, 34.000 },
        [22812] = { 175, 34.000 },
        [22823] = { 176, 34.000 },
        [22825] = { 177, 34.000 },
        [22855] = { 178, 34.000 },
        [22863] = { 179, 34.000 },
        [22909] = { 180, 34.000 },
        [23043] = { 181, 34.000 },
        [23376] = { 182, 34.000 },
        [23384] = { 183, 34.000 },
        [23427] = { 184, 34.000 },
        [23433] = { 185, 34.000 },
        [23436] = { 186, 34.000 },
        [23453] = { 187, 34.000 },
        [23456] = { 188, 34.000 },
        [23467] = { 189, 34.000 },
        [23478] = { 190, 34.000 },
        [23500] = { 191, 34.000 },
        [23545] = { 192, 34.000 },
        [23547] = { 193, 34.000 },
        [23567] = { 194, 34.000 },
        [23576] = { 195, 34.000 },
        [23614] = { 196, 34.000 },
        [23631] = { 197, 34.000 },
        [23665] = { 198, 34.000 },
        [23681] = { 199, 34.000 },
        [23707] = { 200, 34.000 },
        [23736] = { 201, 34.000 },
        [24033] = { 202, 34.000 },
        [24037] = { 203, 34.000 },
        [24038] = { 204, 34.000 },
        [24039] = { 205, 34.000 },
        [24050] = { 206, 34.000 },
        [24065] = { 207, 34.000 },
        [24066] = { 208, 34.000 },
        [24067] = { 209, 34.000 },
        [24120] = { 210, 34.000 },
        [24125] = { 211, 34.000 },
        [24179] = { 212, 34.000 },
        [24182] = { 213, 34.000 },
        [24187] = { 214, 34.000 },
        [24231] = { 215, 34.000 },
        [24266] = { 216, 34.000 },
        [24320] = { 217, 34.000 },
        [24377] = { 218, 34.000 },
        [24402] = { 219, 34.000 },
        [24425] = { 220, 34.000 },
        [24433] = { 221, 34.000 },
        [24459] = { 222, 34.000 },
        [24471] = { 223, 34.000 },
        [24494] = { 224, 34.000 },
        [24515] = { 225, 34.000 },
        [24517] = { 226, 34.000 },
        [24635] = { 227, 34.000 },
        [24700] = { 228, 34.000 },
        [24863] = { 229, 34.000 },
        [24895] = { 230, 34.000 },
        [25104] = { 231, 34.000 },
        [25151] = { 232, 34.000 },
        [25163] = { 233, 34.000 },
        [25171] = { 234, 34.000 },
        [25214] = { 235, 34.000 },
        [25235] = { 236, 34.000 },
        [25237] = { 237, 34.000 },
        [25302] = { 238, 34.000 },
        [25343] = { 239, 34.000 },
        [25353] = { 240, 34.000 },
        [25423] = { 241, 34.000 },
        [25490] = { 242, 34.000 },
        [25506] = { 243, 34.000 },
        [25509] = { 244, 34.000 },
        [25552] = { 245, 34.000 },
        [25645] = { 246, 34.000 },
        [25705] = { 247, 34.000 },
        [25910] = { 248, 34.000 },
        [25918] = { 249, 34.000 },
        [26085] = { 250, 34.000 },
        [26102] = { 251, 34.000 },
        [26126] = { 252, 34.000 },
        [26143] = { 253, 34.000 },
        [26230] = { 254, 34.000 },
        [26242] = { 255, 34.000 },
        [26262] = { 256, 34.000 },
        [26292] = { 257, 34.000 },
        [26376] = { 258, 34.000 },
        [26421] = { 259, 34.000 },
        [26426] = { 260, 34.000 },
        [26495] = { 261, 34.000 },
        [26497] = { 262, 34.000 },
        [26522] = { 263, 34.000 },
        [26524] = { 264, 34.000 },
        [26639] = { 265, 34.000 },
        [26641] = { 266, 34.000 },
        [26684] = { 267, 34.000 },
        [26691] = { 268, 34.000 },
        [26723] = { 269, 34.000 },
        [26725] = { 270, 34.000 },
        [26825] = { 271, 34.000 },
        [26893] = { 272, 34.000 },
        [27004] = { 273, 34.000 },
        [27169] = { 274, 34.000 },
        [27491] = { 275, 34.000 },
        [27493] = { 276, 34.000 },
        [27573] = { 277, 34.000 },
        [27597] = { 278, 34.000 },
        [27700] = { 279, 34.000 },
        [27728] = { 280, 34.000 },
        [27785] = { 281, 34.000 },
        [27827] = { 282, 34.000 },
        [27839] = { 283, 34.000 },
        [27849] = { 284, 34.000 },
        [27873] = { 285, 34.000 },
        [27874] = { 286, 34.000 },
        [27934] = { 287, 34.000 },
        [27966] = { 288, 34.000 },
        [27969] = { 289, 34.000 },
        [28014] = { 290, 34.000 },
        [28023] = { 291, 34.000 },
        [28165] = { 292, 34.000 },
        [28216] = { 293, 34.000 },
        [28286] = { 294, 34.000 },
        [28369] = { 295, 34.000 },
        [28385] = { 296, 34.000 },
        [28436] = { 297, 34.000 },
        [28526] = { 298, 34.000 },
        [28779] = { 299, 34.000 },
        [28783] = { 300, 34.000 },
        [28789] = { 301, 34.000 },
        [28843] = { 302, 34.000 },
        [28857] = { 303, 34.000 },
        [28860] = { 304, 34.000 },
        [28902] = { 305, 34.000 },
        [28909] = { 306, 34.000 },
        [29190] = { 307, 34.000 },
        [29233] = { 308, 34.000 },
        [29255] = { 309, 34.000 },
        [29260] = { 310, 34.000 },
        [29392] = { 311, 34.000 },
        [29420] = { 312, 34.000 },
        [29483] = { 313, 34.000 },
        [29609] = { 314, 34.000 },
        [29615] = { 315, 34.000 },
        [29645] = { 316, 34.000 },
        [29664] = { 317, 34.000 },
        [29705] = { 318, 34.000 },
        [29748] = { 319, 34.000 },
        [29827] = { 320, 34.000 },
        [29916] = { 321, 34.000 },
        [29992] = { 322, 34.000 },
        [30028] = { 323, 34.000 },
        [30041] = { 324, 34.000 },
        [30142] = { 325, 34.000 },
        [30333] = { 326, 34.000 },
        [30334] = { 327, 34.000 },
        [30343] = { 328, 34.000 },
        [30382] = { 329, 34.000 },
        [30415] = { 330, 34.000 },
        [30418] = { 331, 34.000 },
        [30456] = { 332, 34.000 },
        [30457] = { 333, 34.000 },
        [30707] = { 334, 34.000 },
        [30721] = { 335, 34.000 },
        [30722] = { 336, 34.000 },
        [30830] = { 337, 34.000 },
        [30896] = { 338, 34.000 },
        [30913] = { 339, 34.000 },
        [31048] = { 340, 34.000 },
        [31085] = { 341, 34.000 },
        [31181] = { 342, 34.000 },
        [31186] = { 343, 34.000 },
        [31243] = { 344, 34.000 },
        [31283] = { 345, 34.000 },
        [31354] = { 346, 34.000 },
        [31389] = { 347, 34.000 },
        [31435] = { 348, 34.000 },
        [31449] = { 349, 34.000 },
        [31454] = { 350, 34.000 },
        [31456] = { 351, 34.000 },
        [31471] = { 352, 34.000 },
        [31505] = { 353, 34.000 },
        [31548] = { 354, 34.000 },
        [31561] = { 355, 34.000 },
        [31629] = { 356, 34.000 },
        [31661] = { 357, 34.000 },
        [31665] = { 358, 34.000 },
        [31934] = { 359, 34.000 },
        [31958] = { 360, 34.000 },
        [32034] = { 361, 34.000 },
        [32431] = { 362, 34.000 },
        [32456] = { 363, 34.000 },
        [32466] = { 364, 34.000 },
        [32570] = { 365, 34.000 },
        [32593] = { 366, 34.000 },
        [32654] = { 367, 34.000 },
        [32771] = { 368, 34.000 },
        [32819] = { 369, 34.000 },
        [32932] = { 370, 34.000 },
        [32982] = { 371, 34.000 },
        [33030] = { 372, 34.000 },
        [33258] = { 373, 34.000 },
        [33457] = { 374, 34.000 },
        [33639] = { 375, 34.000 },
        [33683] = { 376, 34.000 },
        [33719] = { 377, 34.000 },
        [33804] = { 378, 34.000 },
        [33909] = { 379, 34.000 },
        [34255] = { 380, 34.000 },
        [34425] = { 381, 34.000 },
        [34588] = { 382, 34.000 },
        [34892] = { 383, 34.000 },
        [34913] = { 384, 34.000 },
        [35013] = { 385, 34.000 },
        [35199] = { 386, 34.000 },
        [35201] = { 387, 34.000 },
        [35265] = { 388, 34.000 },
        [35266] = { 389, 34.000 },
        [35299] = { 390, 34.000 },
        [35745] = { 391, 34.000 },
        [35748] = { 392, 34.000 },
        [35797] = { 393, 34.000 },
        [35831] = { 394, 34.000 },
        [35832] = { 395, 34.000 },
        [35868] = { 396, 34.000 },
        [35895] = { 397, 34.000 },
        [35930] = { 398, 34.000 },
        [36134] = { 399, 34.000 },
        [36187] = { 400, 34.000 },
        [36305] = { 401, 34.000 },
        [36339] = { 402, 34.000 },
        [36393] = { 403, 34.000 },
        [36710] = { 404, 34.000 },
        [36712] = { 405, 34.000 },
        [36718] = { 406, 34.000 },
        [36798] = { 407, 34.000 },
        [36807] = { 408, 34.000 },
        [36816] = { 409, 34.000 },
        [36820] = { 410, 34.000 },
        [36824] = { 411, 34.000 },
        [36827] = { 412, 34.000 },
        [36830] = { 413, 34.000 },
        [36864] = { 414, 34.000 },
        [36865] = { 415, 34.000 },
        [36895] = { 416, 34.000 },
        [36898] = { 417, 34.000 },
        [36930] = { 418, 34.000 },
        [36947] = { 419, 34.000 },
        [37239] = { 420, 34.000 },
        [37266] = { 421, 34.000 },
        [37319] = { 422, 34.000 },
        [37329] = { 423, 34.000 },
        [38035] = { 424, 34.000 },
        [38050] = { 425, 34.000 },
        [38075] = { 426, 34.000 },
        [38083] = { 427, 34.000 },
        [38107] = { 428, 34.000 },
        [38134] = { 429, 34.000 },
        [38182] = { 430, 34.000 },
        [38271] = { 431, 34.000 },
        [38388] = { 432, 34.000 },
        [38401] = { 433, 34.000 },
        [38598] = { 434, 34.000 },
        [38646] = { 435, 34.000 },
        [38656] = { 436, 34.000 },
        [38706] = { 437, 34.000 },
        [38899] = { 438, 34.000 },
        [38901] = { 439, 34.000 },
        [39030] = { 440, 34.000 },
        [39034] = { 441, 34.000 },
        [39046] = { 442, 34.000 },
        [39057] = { 443, 34.000 },
        [39063] = { 444, 34.000 },
        [39118] = { 445, 34.000 },
        [39134] = { 446, 34.000 },
        [39532] = { 447, 34.000 },
        [39542] = { 448, 34.000 },
        [39547] = { 449, 34.000 },
        [39550] = { 450, 34.000 },
        [39640] = { 451, 34.000 },
        [40060] = { 452, 34.000 },
        [40100] = { 453, 34.000 },
        [40120] = { 454, 34.000 },
        [40144] = { 455, 34.000 },
        [40482] = { 456, 34.000 },
        [40644] = { 457, 34.000 },
        [40784] = { 458, 34.000 },
        [40863] = { 459, 34.000 },
        [65292] = { 460, 34.000 },
        [65306] = { 461, 34.000 },
    },
    data={
        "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",
        "Bw8I8AUEDwtwCQ8HcAUPCvBcAQ8OEAsPChABDw7wDQEPDhABQAgPCUAB8AMIDwmwAg8OMAHQCw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8D",
        "EA8NYAUPCvAEBg8HEAsPAQABDwtgAg8M8AQKDwIACA8EAAUPBwgsKwwfSxwNBeAJDwnwBBHwAAX/BgPwBgsPBpAIDwnwBQQPC3AJDwdwBQ8K8FQR",
        "YB8QAgsDIA4PAfAEEWAfEB9OD04fAvACAw8OwA4PAvACCw8F8AYFDwvwAQoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAEBg8HEAsPAQABDwsA",
        "Aw5NH00J0AoPAgAIDwQABQ8HAAMCMAEPDvAICQ8JoAHwCgUPDGAGDwpwDg8D4BFADA8HkAgPCUACAdAEDwtwCQ8HcAUPCvBUC58RAhEgDQ8CQBHA",
        "C58BAO8C8AMODwWwDA8F8AIM/woL8AEKDwdgDA8DYAgPCfAABA8JEAkPAxAPDWAFDwrwBAYPBxALDwEAAQ8LAALPCdAKDwIACA8EAAUPBwQODAEg",
        "AQ8O8AgJDwmQBR8NCAHwBgUPDGAGDwpwDg8D4AsPDQoHAwADBAKQAgMCAAMHCw4PCdAEDw58Dg8OfA0PCvBUCA8OLQ4PDg0OAgXvBsAIDw4tDg8O",
        "DQ4CAAIBMAgPCTABAvAECg0JsAkPCPACCw38CQvwAQoPDWwOD3wODwnwAAQPCRAJDwMQDw0ABR0sDQ8OPA0M0AYPBxALDwEAAQ8LAAEPDYAGDwnQ",
        "Cg8CAAgPBAAFDwcBDQ8JIAEPDvAICQ8JYAQJAAk/CPAGBQ8MYAYPCnAODwPQA18OCwYBkAIGCg5PDgLABP8HCvBUBw8KIAUPCyAEHz0ODw49Dg8F",
        "wAcPCiAFDwuQCA8J8AcBAgHgBg8L8C8K/wUJ8AAEnw0ABc8M0AafCwABDw2ABg8J0AqPBwACDg8DEAEPDjABEvABCQ8JMAMIDR8HAgABCA8N8AYG",
        "Dw5sDQ8OfB8D8AACBAYJDD8LBgEwAQYMPw0KBgQC4AQPC3AJDwdwBQ8K8FQFDwsgAw8MIAQPCzAKDwUwCg8FwAUPCyADDwyQCA8J8AcH/wMO8AYR",
        "8AAR8AUKDwdgDA8DYAgPCfAABA8NGg0PCxoPDQAEDwogBQ8KIAMPDNAGDwwaDg8qDwsAAQ8NgAYPCdAKDxoNDwsKDA8HEAbPDPABCQ8JEAoOPwsF",
        "IAEfAfAFB/8GBPAFAQQJDh8OBxEIDi8LBgLwBAQPC3AJDwdwBQ8K8FQEDw0gAg8OIAMPCzAJDwYwCg8FwAQPDSACDw6QCA8J8AcGDSzLDA0OAvAF",
        "BP8CBfAFCg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAMDw6MDQvwAQkP",
        "CRAGDw0JBQFQDQ8E8AURcAYPCoACAfAJBAofHh8LBgHwBwQPC3AJDwdwBQ8K8CwBJgHwEwIPDjAfARADDwswCQ8GMAoPBcACDw4wHwGACA8J8DIE",
        "Dw7bDg8F8AIGAwAKDwdgDA8DYAgPCfAABA8JEAkPAxAPDQAEDwogBQ8KIAMPC9AGDwcQCw8BAAEPCwABDw2ABg8J0AoPAgAIDwQABQ8HIAUPDfAM",
        "CQ8JIAGQCw8F8A8GDwrwFgQ/BfAIAwAEDwtwCQ8HcAUPCvAsAy8C8BMBHwEgDQ8CEAMPCzAJDwcwCg8FwAEfASANDwKACA8J8AMKCQHQAXABAgHw",
        "AgMPDdALDwXwAQUfBQoPB2AMDwNgCA8J4AUGDwkQCQ8DEA8NAAQPCiAFDwogAw8LwAYHDwcQCw8BAAEPCwACH40ODwnABwoPAgAIDwQABQ8HMA0P",
        "AzACCAXwBAkPCdALDxkNDwwDsAECAaAGDwqwAQIB8AYEDg8LDA8OBPAHDQwGDwtwCQ8HcAUPCvAsAy8C8BQODwIgDA8EEAMPCzAIDwcwCg8F0A4P",
        "AiAMDwSACA8J8AIGHw4FIAYOHw4KAhABrwfwAgMPDdALDwXwAQILHw4PDm0ffQ4PCdAFLw0bDQ8rDw0ABA8KIAUPCiADDwuwBy8NGw4PKw8LAAPP",
        "CrALLxsNDwwLDA8HEAMJBAEQAhADDw4C8AMK/wcOsAP/DgXwBQUfCRAJHwXwBQMOLw59Dg8OfQ4PCvAsAy8C8BQMDwQgCg8GEAMPCzAIDwcwCg8F",
        "0AwPBCAKDwYQAwFACA8JQAECsAQMHwYQCg0MCw4PCiAfag0PBvACAw8N0AsPBfADB/8HCuAMrw4ABM8LsAENrwwQAZARArAErwgQCA8HIAsOAgAJ",
        "DwrwAwsOPR9tDi8JBAIACg8FoAMOHUwNDw5sDR9cHQ4F8AQFHwcwBx8E8AUBCP8IDPBVCw8FIAkPBxAEDwswCA8HMAoPBdALDwUgCQ8HAAH/AA3Q",
        "CB8FQAIODwEQDw5gCQ8F8AIE/wIF8AQEDg8JcAcPDQFQEeABDg8EIAwPAwARAAQPDisNDw4rDA8LwAMPDgIQAR4BABHwDQcPDCANDwIAEQABDg8C",
        "EAEPDhABDg8E8AgNDwdABh8JAjAFDwnwBAQPDGAEDwzwDQIODwdQCQ8OAvAGAw0PDgNgBR8GYAEC8FUKDwcgBw8JEAQfTg9OHwXQCg8HIAcPCQAB",
        "H84PDeAGDw4BQAsPAxAPDmAJDwXwAgQNHLssBfAFAw4PCXAIDwzwCAUPDCAEDwowBA8KIAUPCiADDwvQBw8LIAYPCCAB4BGwDA8GEAUPCjAHDwog",
        "Bg8JIAYPDPAIBw8OASAKDw0EUAIOBfAEBA8MYAQPDPANDA8LcAwPC/AHAQofBmAEHwbwXQkOCCAFDwoQBe8G0AkOCCAFDwoQAeAB8AAKDwlACg8F",
        "EA8OYAkPBfAsBA4PB3ALDwnwCAoPBiANDwMgBA8KIAUPCiADDwvgDA8EEAEeARAJD94PBbADDw0gDQ8CEAEODwIgDQ8CIAEODwTAAYACBQIgCw8N",
        "AmABAvAFBA8MYAQPDPAMBw8OAnADHwbwCAcfBmAFHwTwYgQPDBABAgEwCA8HQBHwBAQPDJABCwfwBgIPDkAJDwYQDw5gCQ8F8C0FHwRgAg4PBfAH",
        "Aw8NIAYPCSAEDwogBQ8KIAMPC+AEDwwgCA8HEAn/AAXACg8GEAcPCRABFiAGDwpACA8LwA0ODRwLGhkIFwYFCw8OBAIR8AUEDl0ffR9dDgXACw5N",
        "Hw6dDg8OTQ4P8AIGHwZgBw8OA/BZEgFAAg8OgAgPB/ADEgFAAg8OgAIMHwPwAQIREAsPBDAIDwcQDw5gCQ8FwA0O/QkeC/ADCA8OfQ4PDgLwBwpv",
        "ARAEDwogBQ8KIAMPDPAADF8OEBFAAh8DMAECAcADbwEABwkHBgUDAQQCQAIPCwGwDf8GHh0cB8AE/woFwAv/DfADBh99Hw4C8FgMnwFwCA8I8AMM",
        "nwFgBA4PDgPwAt8IEB9rDQ8GwA3/DAvwBAyvDAHwBwQfOwkgBA8OLA0PDjwPDPAABg8OKwwHgAoPC/AGDA8NGwwJAAEOXw4MCQYDIALQAhESAxQV",
        "BhcLHxoLDB0OXwjAEUAEDwxgBA8MUBHAAgGgAQ4PB6ABAvAECa8NAvBYDJ8DcAkPCPADDJ8DQAEIHwwB8AMMOwwPDlsIAAGvBsACAaAJDw0BoAEC",
        "8AQDHwVgEfAJDQ8EYAbPDfAAAQ4PArADHwPwBgcPCkACFgcICQsNTw4LCAUC8AkBDg8KMAUMDQEAARIEA/AEBQ8MYAQPDPASCg8N8BIBDg8LcAHw",
        "WQIBcBFwCg8J8AMCAXARQAwPDgfwCgMPDIABgBHwCQYfBfATCQ8OAfARCA8JYBGgEfABCg8HsAsPCvAHAh8BsAEDBggLDj8D8AgKDw4BAAIIDR8L",
        "A/AKBg8NYAUPDfARBR8F8BMGHwbwdQUHBfAUAwoC8AsCDw7wHgMMCfAUAh8G8BEECwfwFwYLBrADDALwCAwKAvACAwgOBvAIAgsOCRABHQgC8AwE",
        "CQhgBBnwEQQNCvAVCgYB8LoBFPBGAwHwmgEgAfA+EfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P4D8Agh8CURcBHw//CgAx0CoAIB8A0BCw8H8AcKDwswAhcBMAYHBAAFDh8OCeAMCgcEAaAfAWAMDwTwAQYMCvAACgwG8AECBALwAhHwDAMJ",
        "A+ADBLABwAgDsAUC8AQEAiAKBwGwAQiwBQcCkAILBbABCfACBwwIMAILBbABCgGQAQwB8AkDDAjwOQYOLw4LA+AHDgoFAXACHwFwAQYMDwnwDAMN",
        "HwfwBwgPCjADH0ALDwYACU8FwAJPDQkGA2AOD3kODwPwAQYPDPAADQ8H8AEJDwdQCQ0GUAQNPw0G4AwOHw0JIAEMHw0GAaAFHgGQBQ2ACgsDBR8K",
        "AoADDw0B8AMNDgMABx8OCAGAAQwPB5ABDR8KA2ABDB8NBoABDA8I8AEHDwgwCx8NBoABDA8KkA0PCDAFBPACAg4fBfAVAgYC8BAKXw4BwAMOLw4I",
        "AlACH2ACCk8D8AoIHw0D8AgIDwkwAg8OQAoPBQADAhELDwfAAQUGDg8OPw4KBwMgDq8D8AEF/wQG8AEIDwdQCg8GUAdvBMACXwYQAgcLLw0GgAYf",
        "DgSAAR8FcAwPAwcMHw4FYAIODw0C8AIHDw4CAAQJDh8NBWACDQ8OBZACCQ4vCQFAAQUKLwwDUAINHwbwAQYPCCABBgsvCwJQAgwPDgSQCA8OARAG",
        "HwXwAQkvC/AUCS8E8A8GBRMCBh8G0AIGCg4vCgIwAR9AAgovDgoGAfAJAwwfDAHwCQcPCTABDw5ACg8FQAkPB/AADQ8AAQYPHi8HEA4PAWAMDwPw",
        "AQUf/QAfBfABB58FUBYDAQACDA8KwAIFAwIBCw8IQAIHDh8LAUABCR8NAqAKDwpwDA8DEAQMHwhAAg0PDQLwAgIODwcwAQYNHwlABQ4PDQPQBAsf",
        "DgZgAQgOHwUwBA4PDQOwCgIwBg8IUAIIDg8OBTAEDg8NAqABDg8IEAIMHwegCAEQAR8GDg8B8BILPw4B8BQKDwrwAgUMHw4HIAEfMAcvDAXwCwEJ",
        "TwsC8AgHDwkwAQ8OQAoPBUAJDwfwAA0PEAMPCwACBgoGEA4PAWAMDwPwAQUPDPAADQ8F8AEHDw1cDg8FsAQPDvACCA8JYAEIHwwBIAMNHwoBsAMP",
        "DnAMDwMwCB8GIAINDw4C8AMKDwxwCB8KEAEJHwwB8AEDCx8JcAEKHwYAAQkfCwGwCQ8OBCAGDwcwASACCx8FEAcfCwHABw8OIAEKHwaABw8MAQAG",
        "Dw4ACg8D8BEJHwcCDg8F8BQGDw3wBAQLHwwCAAEfEAIMHwsE8AsBCA4PDgcBBg4fCPAHBw8JMAEPDkAKDwVACQ8H8AANDxADDwtgDg8BYAwPA/AB",
        "BQ8M8AANDwXwAQcPB1AKDwWwAR8C8AEIDwmAAw0PDBAIHw4G4A0PAhADBwYQDA8DQAYfAwADDg8NAvADBR8DgAUfBwALHwfwBQcfCoAIHwMHHwfQ",
        "AwwPDgMQBg8HIAMOBTAJHwMHHwfgAR8EMAkfBmACDg8KEAoPCQAIDwbwEAUfBxAJDwnwFAMfAfAFBA0PDgQBHwADDg8NBPANBQ8OCAEgAQgfDAPw",
        "BQcPCTABDw5ACg8FQAkPB/AADQ8QAw8LQAEADg94Dg8D8AEFDwzwAA0PBfABBw8HUAoPBQARkAwPBPABCA8JkAIODwcACw8LAvAACg8GEAUPDBAL",
        "DwNQCg8KAw4PDAHwAwIOHwiQBg8OAgMMA/AHBA4PCIALDwwACQPwAAEKDw4CAAYPBxADDg8KQAsPCwELA/ABCw8IQAkfBFALDw4BEA0PBQAGDwfw",
        "EA0PCyAGDwzwFR8D8AYBCQ8OBA8OBA4PCPAQBQFgAwwPDgXwBAcPCTABDw5ACg8FQAkPB/AADg8QAw8NOQMPC78ICwjgBQ8M8AANDwXwAQcPB1AK",
        "DwUABw8KA3AKDwfwAQgPCUADBgUgBw8OAAEFEAUGBMAHDwkQBA8LEAsPA1ACHwIbAfAEDA8MHwOQDA8H8AsEHwRwAh8D8AQJDw0BBg8HAAQODwpQ",
        "Ah8D8AMHDwtQCg8OAjAGHwUQAh8CAAQJ8BAFHwIgAx+QAQIB8AIBEiANDwXAAxFwBw8OLw4FcBED4AIR0AEKHwfwAwcPCTABDw5ACg8FQAkPB/AA",
        "HwEAA08OBw0fDgcBQAMJDh8N4AUf/gAfBfABBw8NWw4PBQANLwsFUAgPCPABCA8JQAgPDCABDg8DMAwPCMAEDwsQBA8LEAsPAwAFHCANDwYBEAYN",
        "DPAACQ8OAQgPDEAKDQcQBw8MIAQdAbACQCEHDw0wCg4HEAwPBxACHwPgCw8JBQ8XHwggCQwGEAwPBxABHQPABB9QAQwPDCADDg8JIAQPDvAUDA8J",
        "MAEPCJAE/wYKIAsPB8D/DgHQCv8FCfACBw8JMAEPDkAKDwVACQ8I4AEfAQADDwsgARADCQ4PDgYQAgofDgkE8AAF/wQF8AEHnwUAAQQJLw0FMAYP",
        "CvABCA8JQAcPCzAMDwYwCw8HwAIPDRADDwsQCw8DAAQPDSAKDwggBQ8M4AcfAwABDQ8HMAoPBxADDw4gAx+wAw0HMAUPDgANDwYgCg8GEAgPChAB",
        "HwLgAQwPCA8ODw4EMAoPBhAIDwogHwLAAR8CUAIODwgAAQwPDQEgBg8M8BMEHwJABKAE/wYKIAkPCcAPHZwNH6wdDwGQAwsFAQkNrA5sDQQQAQTQ",
        "CP8ICPAEAw8LcAEHDg8MCB8MBfADBQ8M8AANDwXwAQcPB1AKDwUwAQcOHwsCEAUPC/ABCA8JQAYPCjAKDwgwCg8H0A8OEAMPCxALDwMABA8MIAgP",
        "CSAFDwzgBQ8GIAQfAiAJDwYQAR8BEAIPDrAFDw4CIAQPDQAGDw0gCQ8GEAYPDCAfAfAAAh4fCwJACQ8GEAYPCyAfAtANDwVgBh8DCQ8OAjAIDwvw",
        "EwgPC/ACAQIB8AMBAiAHDwrwCgEf8AkLHw4KBIABCw4CYAIHDB8CwAgsWw4PDYssCOACCSgJDw0oB1ABCx8OBPAFBQ8M8AANDwXwAQcPB1AKDwVQ",
        "AQgvCAAEDw3wAQgPCUAGDwowCQ8IMAoPB9AODwEAAw8LEAsPAwADDwwgCA8KIAQPDPAAAkAKDwogCQ8GIB8CEAIPDsALDwogAw8MEA0PBBAJDwUQ",
        "BQ8MIB8B8AEHHwlgCQ8FEAUPDCAODwHQCw8HcAoPDh8FQAkPCfATDA8GMALwGAYPDPAKAR/wCQYKDi8MBVAEDQ8OBEAFCz8OCPAHBg8M8AwDnwsE",
        "DgUgAw4PDg8I8AUFDwzwAA0PBfABBw8HUAoPBXACCw8LAAMPDvABCA8JQAYPCjAJDwgwCg8H0A0PAgADDwsQCw8DAAMPDCAHDwogBA8L8AYDHwMQ",
        "CQ8GIB8CEAIPDsACDg8CEAMPDBAJDwkQCQ8FEAQPDCAfAaAGDg08Hw08DQ4ECQ8FEAQPDCAODwHQCQ8JcAEOHwhQCg8I8BIBHwIgBA4I8BcEDw3w",
        "AQqLH6sMBuADCA4fDQYQAgofCwIgAQcNLwsGA/AKCw8H8AsCDwxQAw8LBx8IAAMeBAIMDwrwBAUPDPAADQ8F8AEHDwdQCg8FkAYIAAIf8AEIDwlA",
        "Bg8KMAgPCTAKDwfQDA8CAAMPCxALDwMAAw8MIAcPCiAEDwvwBwsPChAJDwYgDg8CEAIPDtAIDwkQAw8MEAUPDhAJDwUQBA8MIB8BoAbvBAkPBRAE",
        "DwwgDg8B0AcPCnACDR8BUAsPB/ASBQ8NIAcfDgHwFgMf8AEN/wcH8AIFCx8NBAIeBiABCA4fDAYB4AEOzR/NDsACDwxQAw8LAAMNDwoeAyALDwrw",
        "AwYf/gAfBvABBw8NXA4PBcACH/ABCA8JQAYPCjAIDwkwCg8H0AwPAwADDwsQCw8DAAMPDCAHDwogBA8LwAIBcAMfAgAJDwYgDg8CEAIPDtACDw4Q",
        "Aw8MEAEfBAAJDwUQBA8MIB8BoBFABg8HQAIBCQ8FEAQPDCAODwHQBg8LYAEMLwVQDA8G8BIIDwoAAQofDQPwAQHwBQIfAfAADA8EYAgPB5AR8AQD",
        "Cx8KAwEgBQ4fCgPwAgH/DsACDwxQAw8LEAELDw4CMAELDwrwAgb/BAbwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsPAwAD",
        "DwwgBw8KIAQPC8ALvwkACQ8GIA4PAhACDw7gDA8FAAMPDCAMDwgACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B0AUPDGALDw4IDwxQDA8G8BIK",
        "DwcFDh8JAfACDP8IA/AADA8EYAgPB/ASBQ0PDQQAAQofCQLwBQMCAfAJAQPAAg8OWQoPCyABDJ8E8AEh8AAh8AERcAFwAw4PAxABHwLwAAgPCUAG",
        "DwowCA8JMAoPB9ALDwQAAw8LEAsPAwADDwwgBw8KIAQPC8ALDo0ODQMACQ8GIA4PAhACDw7gBw8IAAMPDCAFBgEACQ8FEAQPDCAfAfACBg8HYAkP",
        "BRAEDwwgDg8B0AQPDVAKDw4DAQ4PBEANDwXwEgwPDR8MA/AECR+9Dh8OPQ4PBfAADA8EYAgPB3ABAvADETABCR8JDQ8MBFAB8A0ECQjwCwOfDDAC",
        "Dg8JSAkG8DsCDg8LMB8C8AAIDwlABg8KMAkPCTAKDwfQCw8EAAMPCxALDwMAAw8MIAcPCiAEDwvwDAkPBiAODwIQAg8O4AIDEAMPDGAJDwUQBA8N",
        "IB8BsAENPA0PDTwNAgAJDwUQBA8MIA4PAdADDw5ACR8FEAkPCUANDwXwEg4fDQXwBgYPDcAODwXwBwz/BQvwAwZfCQUOHwgDbwnwBARnAAYPDQAC",
        "CFcE8AIBgAFABw8K8AUCAfAKAQKgAw69CjACDQ8LATAfAvAACA8JQAYPCjAJDwowCg8H0AoPBAADDwsQCw8DAAMPDCAHDwogBA8L8AUJAUAJDwYg",
        "HwMQAg8O8AMDDwxgCQ8FEAUPDSAfAcDPAgAJDwUQBQ8NIA4PAdADDw4wCR8GIAMPDkANDwXwEQEvCvAHAx/ACw8I8AcMDwtqDQ8MegsJ4AYNCQAE",
        "CEcFAAUPCwABCEcIBQAIDQewAwUDAAhfDAAFDwwABG8HAAMFAvABATARAAYMCxACBTAR8AD/DgKQA88LIAMNDwsBQB8D8AAIDwlABg8KMAkMCTAK",
        "DwfQCg8EAAMPCxALDwMAAw8MIAgPCyAEDwvAAVAIDwtACQ8GEAEfBBACDw6wBw1MDQ8OTA0BCQ8FEAYPDiAfAcAPDiAGDwcgDA8CAAkPBRAFDw0g",
        "Dg8B0AIfIAkfBkAODwQwDQ8E8BECDw4NDwnwBgEfArAIDwzwBwwPBGAIDwfwCQYPC5AEDwugCQ8HsAcPCQABUAEABQ8MEAFQAQALDwbwAANfCgAH",
        "DwsAA28F8AAfbi9eH34fApABAgEAESAMDwEQEQAEDg8KAVAfA/AACA8JQAYPCqAKDwfQCg8EAAMPCxALDwMAAw8MIAYKCCAEDwuwBAsBMAMfBUAJ",
        "DwYQARkDEAIPDrAI7wEJDwUQAxYgHwHADw4gBg8HIAwPAgAJDwUQBRogDg8B0AIfEAkfB1AJDwkwDQ8E8BEDDw0CDg8H8AYODwSwBQ8O8AMHARAM",
        "DwRgCA8H8AkFDwsAAwg3CAYABA8LAAEIRwgFAAkPBrAGDwkABFcGAAQPCwACZwQACw8FsAYOCgABFiUGBAAGDwsAARY1BgIACQ4HsAFwDg8FUA0P",
        "BnAB4AYOBhAHDwcQBQ4EAg4JcB8D8AAIDwlABg8KoAoPB9AKDwQAAw8LEAsPAwADDwyABA8LsAwPDAEQAg0PCSACAQAJDwZwAg8OsBEABw8HEAoP",
        "AzABAAkPBXAfAcAPDiAGDwcgDA8CAAkPBXAODwHQAh8QBg8HYAUPDTANDwTwEQMPDQAEHwTwBQwPBrACHwPwAQcPDQIADA8Lag0PDHoLCeAEDwsA",
        "Bl8KAAQPCwACbwkACQ8GsAYPCQAIXwwABA8LAARvBwALDwSwBg8LEAFAAQAFDwsQAUARAAoPBvAEBA8OAVAGDw3wCAoPBRABDw0QCg8NEYAfA/AA",
        "CA8JQAYPDqwODwfQCg8EAAMPCxALDwMAAw8MgAQPDLADDQ8MEQwPDAEgHAEJDwZwAg8O4AcPBxAKDwNQCQ8FcB8BwA8OIAYPByAMDwIACQ8FcA4P",
        "AdABHyACcAEfAiANDwTwEQQPDBAIDw4B8AQKDwjADQ8G8AEEDg8OAgv/BQvgBA8LABFAAQAEDwsQAVABAAkPBrAGDwkAAVABAAQPCxABUAEACw8E",
        "sAUPCwADXwoABQ8LAANvBQAKDwbwBAgPCnANDwXwBgEODwEgCw8EAAENDweQHwPwAAgPCUAH7wjQCg8EAAMPCxALDwMABM8MwAINDwwCHAEgCQ8O",
        "AQm/DuAHDwcQCg8DUAm/AcAfKwwPDSsODwIACb8C0AEfwA0PBiANDwTwEQUPCyAMDwvwBAgPC8AKDwrwAgMODw0MDwRgCA8HcAEC4AQPC5AEDwug",
        "CQ8GsAYPCZAEDwugCw8FsAQPCwABFiUGBAAFDwsAARY1BgIACg8G8AQODwVwBw8L8AYGDwowBg8JEAUPDgGAHwPwAAgPCUARIAQPDlAh0AoPBAAD",
        "DwsQCw8DAAQNLA0fXAvQAQ0PChEgBR8EAAkNLB8NTA3gBw8HEAoPA1AILA0PDlwCwM8CAAkNHA0PDkwNAtABHwGwCg8KIA0PBPARBQ8LIAMfBvAD",
        "Bw8OwAcPDfADAg0vBGAIDwfwCQX/DAawBv8MBbAEDwuQBQ8LoAoPBvADBg8NgAIfAvAFBg0EMAMPDSAMzwPwAAgPCaANDwTwBgoPBAADDwsQCw8D",
        "UAEODwPwBQIODwcgAx8FYAwPBvAFBw8HEAoPTQdAAw8OAfADDw4gBg8HIAwPAkAEDw7wBQEfAbAHCQQgDQ8E8BEGDwwwCg4F8AMDFwGwBB8B8AMC",
        "Dh8EYAgPB5ARwAUMqwwPDrsMB7AHDKsMDw67DAWwBf8MBtACASAMDwiQCw8IIAEC0BFwBSEABs8EoAEwCA8JoAgPCfAGCg8EAAMPCxALDwNgCQ8J",
        "8AYFHwMAAg4PB3AGDwzwBQcPBxAKXwhQCw8H8AMPDiAGDwcgDA8CUA0PBfAEAh8B8AINDwXwAALwAAYPDTACAfAUAR8E8AQE/wgF8AoEDwvwFwQP",
        "C/AKBAmoCg8NuAkFwAL/CtAIvwkAAR8CgBGgBx8eLx4fBVAEDw7wBgoPBAADDwsQDA8DYAQPDvAHCg8MAQwPCYABHwLwBAcPBxAKDwMgEVAHDwzw",
        "Aw8OIAYPByAMDwJQCA8K8AQCHwHwAg0PBeAC/wMN8BsMDwjwBQcfDGsMHwxbHA0F8AACAXAEDwuQEfALBA8L8BcFDwvwCwIPHn0OHw59Hg/QCB0s",
        "Dg8OHB0JEAsPB/AGB68GAkABHwNgAQKwCg8EAAQPCxAMDwMRQAEfA0AR4AEODw4PCzACUAwPB0ARwAgPCBAKDwNAAgEwBB8BIAESsA8OIAYPByAM",
        "DwIRMAQfATARwAP/BwbgAv8DDvAHDw79Ag4PDPAGCg8KYAUPDPAKAv8IBfAABA4NfA0PDowNDgTwAAEMiwwPDpsMA/ALCA8OAZAB8AMCHwRgBw8L",
        "8AYBAoABAv8CCLALDwQABA8LEAwPAwX/AAfwAAcfC0D/AAfABQcFEAsPA0AN3wewzwIK3wnABP8HB+ABBAPyAAMF8Af/BwLwBQEODwZAAQ0PBPAK",
        "Ag4N/AQNDgXwAAT/CATwAAL/CAPwCgUfBPAPCg8LcAQPDvASAQ8O3Q4PCLAMDwUAAgcGEA0PBAUODawdDgfwAQ0PBkAODawdDgfwAgsPA0AMHYwd",
        "DgegAQ0caywCCh2cDQ4JwAECAfADAQIB8CsEEvEDAgHwBgYPDgIwBA4K8DUBAgHwBAECAfABAvAGAgHwCgUOCPAPAQ0PAnACDQoC8DEFBgNQBQYC",
        "8BMGCQPwGAoMBPC+AQUCYAHwlAHwEgLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "WwQFA/D/cAEUAfAWARQB8BYCCAewARcBYAIXwAYNB3AT8BoIHvBJIfAGAQRQDQ8HYAMMDR4NCfAKAxqQAxrwAgHwAAMJ8B0JDgnwCQID0ATwDwId",
        "AvAKBQHwEQIfBfABDQ4vDgsCwAIfBfABDQ4fHgsCwAEPDXAHDQQQHwFgBQ8NwAUPCHAMDwEevR4M8AgHDw7wChMCAfAGAQIDAvABCAOwDE8LA/AD",
        "CA8LAzAMDwZgBl8G8AABDQdQBB+QBQ8O8AIMCgLQDQ8J8AUDDQZAAQIBsAoPCfAAAQdgCQ8MBwKAAQoPBPAAAmASMAEfAfAJBR8LBwPgBA0JsAEf",
        "BPAAAm8LwAEfBPAAAm8L0A8NcAkPBBAOD34fDMAFDw18Dg8A/wAMoAQJApAGDw2gBAwGsAn/DAnwAAQfCwOAAW8OAfABAQ4vCQEQCw8GYAMEAhAL",
        "DwjwAAkfDQUwAx+QBQ8N8AEFLwgBoAcPDgLwBQofDQYgBf8ACPAABw8NBUAMPwwHAkABDB8N8AANDAQwAR8CMB8BAAoODw4KAfACB08OCgYCgAEK",
        "LwawHwTwAAMHBQQTCQ8N0B8E8AAFCwcFAwQLDw3QvwMQDq8MwASvDgACAUAIDwZAAQKQAQ0fCQFwBg8NgAQMHw4CoAn/DAnwAAg/CQFgAQUDAQAB",
        "BB8G8AIHPw4FAAsPBgABkAgPCfAABz8MBBAC3w3wAQEOLw4GgAMfBvAGBT8NBAAF/wAH8AAKLwwEIAIfCw4vDAQQAg0fCwLgBS8LAyAfATAfEA4/",
        "B/ADDg8LCg4/DQZQBA4fDggBsB8DMAsPBuAFDw3QHwMwEgGAETAFDw3QH3wODwMQDg8BYAUPC8AEDwhwDA5wCA8G8AECCQ4fDgdgBg8NYAILLw0H",
        "AaASAZAGDwwwAQJAARLwAQ0PDh8OBcAJDwrwAgQPDQYOHwMLDwYADASABw8J8AABHwgOHwoBAt8N8AILDwkLHw0DUAENDwzwCA4PCQ4fCgIBwAoP",
        "B/ABDg8OHwoCEB8CAAQJDg8HAAENHwfwAg0/CAEAHwEwHwABAwEACA8J8AMMDwcQAgYKDg8LQAgvCQHQHwMwCg8G4AUPDdAfAzAIvwgwBQ8N0A8N",
        "cAkPAxAODwFgBQ8LwAQPCHAMDnAIDwbwAwEHDh8MA0AGDw1QBw4fDAXwBQULBSAGDwwgBQ8M8AkMDwUGDh8GsAUPDvACBA8MAAEJDwMLDwYHDwyA",
        "Bw8J8AEfEgofBQIfkAUPDPACCw8GAAUNDwZQCy8E8AcODwMBCR8D0AoPB/ABDg8ECC8DAB8CMAUEAAsfBfADCw8GCx8JAA4PATAfQAYPCfADCw8H",
        "UAQGMAofDAPwAB8DMAkPCIMEAzAFDw3QHwMwBw8OfA4PBzAFDw3QDw1wCQ8DEA4PAWAFDwvABA8IcAwOcAgPBvAFAQgvBzAGDw0wAgwfDAXwBwwP",
        "CCAGDwwgAQ4PBvAIDA8FAAEJDwewAh8C8AEEDwwgBAILDwYCDg8GcAcPCfABHwIQBA0FAh+QBQ8M8AILDwYQAQgFQAkPDgsPDgLwBg4PAxADDQLQ",
        "Cg8H8AEODwMAAgoPAwAfAlAIHwXwBAsPAwAEDQkADg8BMB9ABg8J8AMLDweQAQsfCfACHwMwCb8IMAUPDdAfAzAHDwlwCA8HMAUPDdAPDXAJDwMQ",
        "Dg8BYAUPC8AEDwhwDA4gAjAIDwYwAQLwAQIKHwogBg8NIAMOHwfwCAMfAiAGDwwwBQ8OAvAHDA8FIBTADg8E8AEEDwxACw8GAAYPDgEwARAHDwnw",
        "AR8CIAESH5AFDwzwAgsPBoAJDw4DAQ0PDPAGDg8D8AMKDwfwAQ4PAyAFAgAfAkACHwfwBQsPAyADAA4PATAfQAYPCfADCw8HkAsfB/ADHwMwCQ8N",
        "fA4PBzAFDw3QHwMwBw8JcAgPBzAFDw3QDw1wCQ8DEA4PAWAFDwvABA8Neh4QAs8K8AMFDg8MAQAGDwwQBR8MAvAJCg8KMAYPDEALDwnwBwwPBfAC",
        "DA8G8AEEDwxACw8GEAwPCTANBwAHDwnwAR8CQAIfkAUPDPACCw8GcAcfBBADDg8H8AUODwPwAwoPB/ABDg8DUB8CQAsPDPAGCw8DQA4PATAfQAYP",
        "CfADCw8HgAkfBvAEHwMwCQ8GcAoPBzAFDw3QHwMwBw8JcAgPBzAFDw3QvwMQDg8BYAUPC8AErw4ABQINHBsNDw0bLAnwBAIMDwwBBQ8MAAUfB/AK",
        "Ax8DMAYPDEAEHwLwBgwPBbABQAoPCPABBA8MQAsPBhAEDw4BEAQfAQcPCfABHwJAAh+QBQ8M8AILDwZwAQoEMAYfAvAEDg8DQAECAaAKDwfwAQ4P",
        "A1AfAjACLwoB8AQLDwNADg8BMB9ABg8J8AMLDwdwBR8H8AUfAzAJDwZwCg8GMAUPDdAfAzAHDwlwCA8HMAUPDdAfew0PAxAODwFgBQ8MwAQPCHAM",
        "DgoPBEAIDwbwCwEKDwsFDwsEDw4E8AsMDwpABg8MUA0PCvAGDA8FsAkLAyAIDwrwAQQPDEALDwYgCw8HEAoPCgAHDwnwAR8CQAIfkAUPDPACCw8G",
        "8AALDwvwBA4PA0AH7wfwAQ4PA1AfAjAJDwsODw0D8AMLDwNADg8BMB9ABg8J8AMLDwdgAQ4PCvAGHwMwCQ8GcAoPBjAFDw3QHwMBAxAHDw58Dg8H",
        "EAIABQ8N0A8NcAkPAxAOD34fDMAEDwhwDA4GDw1ACA8G8A0LDw0PDR4D8AwFCwJABg8MUAYIAvAGDA8FoAEODwcgBw8L8AEEDwxACw8GIAUPDQAC",
        "HwMABw8J8AEfAkACH5AFDwzwAgsPBvAAAh8G8AMODwNAB+8H8AEODwNQHwIgAQ4PAgMNDw4E8AILDwNADg8BMB9ABg8J8AMLDwdgCg8MAfAGHwMw",
        "CQ8GcAoPBjAFDw3QHwMHDw0ICb8KCA0PFQ8N0A8NcAkPAxC/DcAEDwgGAVAMDgAKDwYwCA8G8AIRgAEMPwSQEcABAgGABg8MkAECAcACASAMDwUQ",
        "AQIBUAcPDgEgBQ8NwAIBEAQPDBABAgELDwYwDQ8ECQ8LEAcPCbACASAfAhABAgECH5AFDwywAQ8OLR8OHQ4PCbAIDw4BwAIBIA4PAwABEgARsAoP",
        "B7ACASAODwMQAQIBAB8CIAQPCxABCh8GsAIBIAsPAxABAgD/AAnwAwsPB1AEHwPwBx8DMAkPBnAKDwYwBQ8N0B8ECA0vDAVwBQw/CgUPDdAPDQYI",
        "UAkPAxABkAECwAQPCg8IUAwOAAIPDjwODw08DQ4CoAn/DAnAA/8KBLACvwZAAQ4PCDAEDw2wAq8DCw8GMAgPCw4PAxAHDwmgAr8FAh+QBQ8NsAG/",
        "CQABkAEODwiwAr/gCg8HoAK/BwAfAiAJDwYwCh8CkAOvCwENXB9cDQnwAwsPB1AMDwnwCB8DMAm/BjAFDw3QHwMQAgcNHw0GMAUNHw4JBQEABQ8N",
        "0A8NDA8CEAUZDQ8D8AwEDwgMDgEAAQwvDhAK3wKgCf8MCcAD/woEsAIPDi0fDi0OBkAHDw4BMAMPDrACDw4tHy0OAwsPBjACLwogBw8JoAIPDi0f",
        "PQ4FAt8NwAIBIAsPBiAhH54vAqACDj0fPQ7gCg8HoAIPDi0fPQ4HAB8CIA0PA0ALBaADDx4dHw4NHgtwH/ALCw8HQAQPDgHwCB8DMAkPDXwODwYw",
        "BQ8N0B8DQAQMHwwDAgsfDAZABQ8N0A8NBA8HEE8D8AwEDwgFDwQABA8LCR4QBA8KIAgPBkABsBGgBg8NsAECwAECkAYPDKAR8AIMDwWAAQ4PB0AC",
        "H/ABBA8MQAsPBkAKHwIgBw8J8AEfAkAD3w7wAgsPBkAB3wfwAg4PA/ADCg8H8AEODwNQHwIQAR9AEfACCw8DsB/wBAIBQAwPB0ALDwiQAQLAHwMw",
        "CQ8GcAoPBjAFDw3QHwNgBAw/DQVgBQ8N0A8NAA4LEA8JAAkPAxLAEqAEDwgBDwgABA8EAAwOIA4PARAIDwbwDwYPDUAC8BEGDwzwDwwPBYAKDwxQ",
        "AR8B8AAEDwxACw8GQAsPDDAHDwnwAR8CUAEwCQ8IUALwAgsPBlACAaAC8AMODwNAAgGwCg8H8AEODwNQ3wjwAgsPA1ABQB9AEbAC/w4CsB8DMAkP",
        "BnAKDwYwBQ8N0B8DAAEJATABDB8OA3AFDw3QDw0ACQ8QDwgACQ8DCO8HoAQPCAANCgAEDwQADA4gCgwCEAkPB/AIAwRABw8OMAkPBvAQBg8M8A8M",
        "DwVwBB8EUAEfAvAABA8MQAsPBjAFLwEgBw8J8AEfAqAJDwjwCQsPBtAGBfAHDg8DQP8AB/ABDg8DUB8NjA4PCPACCw8DQALfB7ACH04v/gIfArAf",
        "AzAJDwZwCg8GMAUPDdAfAwALDw4FEAEMDw0KDw4EYAUPDdAPDQAHDwIADwgACQ8DCA8OPQ4PDk0OB6AEDwgACwwABA8EAAwOEBEwAwQCMBHwAgkP",
        "CTABEzAGDw4B8AIEA6AGDwywBgXwAQwPBUACAQAGDghwHwLwAAQPDEALDwYgAQ0PDg8FIAcPCfABHwKgCQ8I8AkLDwbAAg4PBPAGDg8DQP8ACPAB",
        "Dg8DUB8CgAkPB/ACCw8DQAEfmw0PBsABUAsPB/ADAcAfAzAJDwZwCg8GMAUPDdAfAwADDB8IAQwPCgEABx8EUAUPDdAPDQAFDwQADwgACQ8DYAYP",
        "CPACBA8IAAkOAAQPBAAMDhANzwjwAQEODwVABg0FMAsPCfABAQ4PCQEQAQIBMAYPDEABAiAFDQ8MwBEQDA8FEBEEDgoQAgFwHwPAEQAEDwwQEQAL",
        "DwYgCQ8LBw8JIAcPCcAREB8CEBFgCQ8I8AUHDh0fDh0ODAAHAlAMDwxACQGwEhAODwMAAQIBAAJAAR8CQBLAERAODwMQERAfAoAJDwfQAQIQCw8D",
        "AAECEAEPDpAJDwbwBAsPB/ARHwMwCQ8GcAoPBjAFDw3QHwMgBh8ODwowBh8EQAUPDdAPDQAEDwUADwgACQ8DABQwBg8I8AIEDwgACQ8ABA8EAAwO",
        "EAwPDIsNDwjwAQcPDVALDwcwAx8E8AAFDh8OBwAD/wABAgsvDgSwCY8JBB8GoA4PBMAJfwoACw8GEAQPDgIEDwwgBw8JwAmPC2AJDwjwBQePDAUP",
        "DQIwCg8OAjALDwiwCY8EYAEfAvAECY8JEB8CgAkPB9AHfw4gDw6QCQ8G8AQLDwcgAfANHwMwCh9+HwcwBQ8N0B8DMAMNDwxQBw8OAjAFDw3QDw0A",
        "Aw8FAA8IAAkPAwYPDDAGDwjwAgQPCAAIDwAEDwQADA4QDA8DgAcPCPAAAQ0PB0ABHwJACQ8M8AIFDR8MBg7dDwgvDQYBsAQIjQkACB8CkA4PBLAE",
        "CH0JAAsPBgACDg8GEB8BEAcPCbAECI0LYAkPCPAEBxFwAQQODw4CEAkPDgMgAQsfDAGQBAl9DgQgCAoDAAEfAgADCwXgBQiNCBAfAoAJDwfAFx1M",
        "HSAPDpAJDwbwBAsPBxABDgwF8AsfBDAKvwcwBQ8N0B8DQAINnwwwBQ8N0A8NAAMPBgAPCAAJDwMBDg8EIAYPCPACBQ8IAAgPAAQPBAAMDhALDwOA",
        "Bw8H8AAHDw4BQAgPC1ACHwXwAwYOHwfAAgwfDQbQBQ8GsAwPCpANDwSgBQ8GkAsPBgALDwogDA8DEAcPCaAFDwbwAQkPCFABEpAGDwmgAw0PDRIe",
        "BCABDB8JoAUPBsAMDwYAAR8CAAUPDNAIDwewH50ODwewBg8GsN8G8AQLDwcQCS8NBvAIAR8EMAGgETAFDw3AAR8EUAIODwxKCwwDMAUPDdAfGw8M",
        "Cw8NCw0PBAAHDwogBg8I8AIFvxALDwOABw8H4AEODwZAAQ4PBGAKDwzwBAEKHwoBkAQODw4H8AAKHwOgAx8DgA0PBaAKHwOACw8GAQsNASAIDwYQ",
        "Bw8JoAofA/AACZ8IkAgfBKACDQ8NAQMEIAEMHwawCh8DoAEfAgABHwIQDQ8EwAcfBKDfB7AIDw4CoB+bDQ8G8AQLDwcgBAovDQbwBgIfBfAGBQ8N",
        "wAIfBGAFDw4CoAUPDcACvwQAAR8tDg8OLQ4PCbAFGwoNDxsPCwoLDAEAC88H4AILDFAIDwxwBB8E8AUFDg8MAnAHHwsC8AEBDQ8MsArPBaABDQ8M",
        "gAsPBhACMAYPCRAHDwmgAQ0PDPAACZ8IoAsPDbACDg8KQAoPDgTAAQ0PDKAGDwwQAR8CEAYPC9ALDw2gHwKACQ8HwAwPC6APDpAJDwbwBAsPB0AB",
        "Bg0fDATwBAIYAxADDAPwAQUPDcACGgQQAgoCIBsEoAUPDdABEAMPBgAPCRABIAu/CfAACA8BBA8EQAsPC4oNDwfwAQFQBQwEgA0PCvAGAg0PDgNA",
        "AQsfB/AEAg4PBWAREALPBrADDg8FQAECAQsPBmAEDwwQBw8JsAIODwVgAQJQCQ8IYBGgAQ4PB2ABAiAEHwYgBx8E4AIODwVQAQIQCg8HEAEfAhAB",
        "Dg8CwAEODwZgAgEAHwKACQ8HwAIODwVQAQIQDw6QCQ8G8AQLDwdgAQcOHwkB8AgMDwzwAQUPDfADDA8M8AEFDw3wAQMPBgAPCVAHDwcQBg8IMAEC",
        "8AAIDwEEDwRACw8DgAcPB9AICQgXBhUDAgGgBgcB8AcBCw8OAyABCw8OBPAGB58HIAoPCYARwAePBAsPBmADDw0QBw8JwAefC1AJDwjwBQWfDDAI",
        "Dw4CAAUfBfABB58AAR8BEAEfAiAJDwjQBp8HAB8CgAkPB9AGjw0AAQ8OkAkPBvAECw8HgAEKHw0E8AYIDw4C8AEFDw3wAgcfA/ABBQ8N8AEDDwYA",
        "DwlQBA8LEAYPCPAGCA8BBA8EQAsPA4AHDwfAAq8ODQsJBwUC8A8BCw8OAhALDw0C8AcBDh9eDwcgBA8O8AkNHz4fBAsPBmABAiAHDwnAAQ4fXg8L",
        "UAkPCPAGDR9eDwxADA8KAw4PBvACAQ4fTh8ABw8KIAEfAiAEDw3gDR9uBgAfAoAJDwfgDQ8OPR4NAAHfBvAEDA8HoAUOHwjwBAQfBhACAdAFDw3w",
        "AQMfBhAR0AUPDcACARADDwYADwkQAQIQAQ8OEAYPCfABAQIBEAgPAQQPBAABAgEADA8DgAcPCMAFORoLDA0Ojw0KBgPwCwEMDw0CCQ8OAvAJBw8N",
        "sA0PBfAIBw8MQAEACw8GsAcPCdAHDw1gAVAJDwjwBgUPDmABQAMfDg8I8AQHDw1QAQALDwQgAR8CMA4MAtAFDw4BcB+dDg8I4AYPDXACDRwbDg8M",
        "KywG8AQMDwewAgsfBfACAg4PCSAL/wEO8AACDg8KIAv/AQ7ADs8CEB8BAAcPCfABBc8IAAzPCPAIAQIEBggKDA5PDgsE8AkBDQ8ODw4D8AsODwWg",
        "CQ8K8AgBHwNQC/8ACeAODwXACg8I8AcNDwbACR8K8AYODwVwBDABHwIwAvABDg8GYAHfCPAADQ8EwAkPCPALDA8I0AoG8AIBDA8MMAv/AuABDA8M",
        "ASAL/wLALXwdDwIQBgQQCA8J8AEFDh1sHQ4IAAsNnB0I8BACBQgMHwzwCwMvBfAMCg8LoAUfAfAICw8KUAwP3g8K4AoPC8ALDwnwBwgPDcABDg8G",
        "8AYKDwvAAh8D8AYJDwxwArAR8AAHDwvABA8N8AsODwnwEgoPDQIwAhHAEQLgCg8NAjACEcARAvASBgsI8EQCBwHwDAYPDgLwDAUKBqABBwPwCQYM",
        "CPAXBQoGwAkLCPAHAwgF0AYF8AcFCgbAAhkD8AYECATwFwMKBtAMCgHwLwEKA/AXAQoD8KEFAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P+wCw8K8P/w//AbCg8JUAEIDA1ODQwJA/APYfABAQsEcAQICwwNHm8eHRwFoAoFcAQI",
        "CgwNHl8+HQwDkAELAnAFCAsNDn8uLQywCwRgAQUICgwNHl8uHRwCoAgHcAQICgwNHm8eHRwEoAsDYAEECAsMDR5vHh0cAaAKBGABBQgLDA0Ofx4d",
        "HAKgCgNgAQQICwwNHm8eHRwBoAoEcAQICgwNDn8eHRwCoAsDYAEFCAsMDQ5/Hh0cAZABCwJgAQUICwwNHm8eHRwDkAELAmABBQgLDA0eXy4dDAvw",
        "AgkPCFAJvwTACwRgAQUJCw0Ovx4NBJAIDw4CQAUN/wQKkAcfBEAGDv8ECJALDw0CQAgO/wQEkAgPDgNABw7/BAaQBR8GQAUN/wQJkAgPDQFABw7/",
        "BAWQBw8OAjABCA7/BAaQCA8NAUAHDv8EBZAHDw4CQAUO/wQGkAgPDQFABg7/BAWQCg8LQAEIDv8EB5AKDwwBMAEIDv8EA/ABCA8IUAwPCAFAAQML",
        "DwywCA8OAjABCA7/BAmQAQwPDQIgCB8OCQYFEyIBMhMEBgcICpABDA8OBCAKHw0IBgQDIhEyEwQFBggHkAINDw0DEAIMHwwIBQQCIQAxEgMEBQcI",
        "BpACDQ8OAyALHw0IBgQDIhEyEwQFBggHoAofBiAIHw0IBgQTEhEyEwQFBgcIkAINDwwBIAsfDQkGBBMSETIDBAUGBwkHkAEMDw4CEAENHw0IBgQD",
        "IhEyAwQFBgcJB5ACDQ8LMAsfDgkGBAMiESITBAUGBwkHkAEMDwwBIAkfDAgGBBMiERITFAUGCAeQAg0PDAEQAQsfDAgGBAMiETIDFAUHCAaQAw4P",
        "CSABDB8OCQYEAyIRIhMEBQYHGZADDg8KIAEMHw0IBgQDIhEiEwQFBgcJBvABCA8HUA0PA3ACHwGgAQwPDQEQAQwfDAcFAwIBQCESAwQFBgegAQwP",
        "DQMABh8IAfAPAQsfBgEJDw4E8BABDB8IBQ4PDAPwEAEMDw4FAQoPDQTwEQkfCQMJDw4F8BACDQ8MAgAKDw4GgBQC8AQBDA8OBgMMDw0F8BACDg8L",
        "AQAJHwcB8A8BDQ8MAgAJDw0EYAIV8AYCDQ8MAgELDw0EcA0OA/AFBB8IEAoPDgcB8A8DDg8LEQsPDQXwFggPB1ANDwOADQ8DsAEMDw0DAQsPDQTw",
        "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",
        "AgxaDg9aCwjwAgcPCBAaBDABCg8eDwEHHwrwAwcPCCADDw67Dg8D4AEwCA8IAAECARANDwMgBg4fCQHwAwUPC2ABDQ8HQAgPDgPwAwIPDnAGHwMg",
        "DQ8F8AUGDwtQBg8NYA0PCPAEBw8JMB8BQAkfDg8H8AUHDwkAAQofDQIgAh8BQAcfBfAABQ8MEBIBEA4PAkAGDwogAQPwAAUPC7AKDwXwCAUPCzAM",
        "DwQgCB8JEAEJHwjwAgUPC4ALHw4G8AkFDwsQEUAIHwxgEfABBg8KoAwPAvAJBw8IAAQvDAQwBy8JHwbwBAcPCCADDwywDQ8D0AavBxANDwMwAQof",
        "DgXwAgUPC3AFDw4BIAUfBfAAAgEQAg8OYAEODwkwDQ8F8AUGDwtQAQ4PBEAIDw0B8AACIAcPCjANDwMgAQsPDgQGDw4C8AQHDwogBh8OAhACHwEw",
        "BB8J8AEFDwwQCf8E8AAFDwuwCg8F8AgFDwswDA8EIAQOBkAGHwoB8AAFDwsAAQIBQAUfAnABAvAABQ8LEAP/AgTwAQYPCqAMDwLwBBEgBw8JEAII",
        "DR8MAyAFLwwD8AUHDwkgAw8MsA0PA9AMDw4tDg8ODQ4PBxANDwNQBQ4PBsADDi0ODwuADQ8HEAMODwjwAQ5fYAkPDgEwDQ8F8AAEDi0ODwtgCQ8K",
        "QAwPBfAAAl8KMAsPBRADDQ8MAhALDwvgBg4tDg8KMAQODw4CAAIfASACDg8LwAMOLQ4PDBAJ/wSgAg8tDg8LsAoPBfADAQ8OHQ4PCzAMDwSwBQ8I",
        "wAIgBQ8LAAP/BAygAQ8OHQ4PDBACH0wNDw5cHwSwAg8OHQ4PCiB7Dg9rDASwA18JQAUMHwcQAx8J8AIDDi0ODwkgAw8Ouw4PA9AGDw0gCA8HIAEQ",
        "Dg8EYAIHEAGgA18MgAcPDAABDQ8K8AJdDgFABh8FQA0PBfAABF8MYAQfAUAF8AECDj0OCzAKDwcABR8JASACDg8E0AZfC0ADDg8NAQIfARACDQ8M",
        "AcADXw0QESAIDwdABg8KMAGgAl8MIAECAVAKDwUgEQIBsAFfDDAMD80OBMACXwsAAx9eH44PDKABXw0QAg8OQAQPC1AMDwOwAl8LIA3/AQWwAw5N",
        "CmAFDQ8MAgYfCPACA18KIAP/AAPgDg8CEAgPByAMBgAfBZAHDLABQAGAAR8CCw8MAfAOBB8IUA0PBfAAEUABcA4PBvATCA8IEAkFUAcPC9ARMBFQ",
        "Aw4PCwIfAQABDQ8NAeABQAJgBw8IQAYPCvABAUABIAf/AQTAAUABMAzv0AIOTQwQAWAKDweAAbABQAIQAg8OQAQPC1AMDwPAATABBAAHBQMBUA0P",
        "AlARAwHwAwMJAzABCB8NDw4PDAPwABEwAQMgAw8MsA0PA+AKDwYQCA8IEAgfBxMBgAcfCPAMCw8NDw0B8A4BDg8LYA0PBfAJAQJACQ8MoAIB8AYI",
        "DwiQAQ4PBPAMBA4PCB8BAg0PDQLwDgcPCUAGDwrwCwv/AQTwCAwPBJABH/AQCA8I8A8CDw5ABA8LUAwPA/AEBC8MBwIwDg8DMAIHCw4PCPACAQwf",
        "DAUwBA4PDAIMDw4F8AoDDwywDQ8D4AYPChAJDwgQAQsfBpAGHw0D8AwIHw4D8BAECwFgDQ8F8AkFH04fHX4fA/AGBw8JoAkPC/ANBj8CDQ8NAvAP",
        "Bg8JQAYPCvALAgwPCUAKDwUwAQIB8AgMDwSQAR/wEAYPCvAPAg8OQAQPC1AMDwPwBAMHCg4vCwQQFgIAAgcNPw0K8AMCBw0fDQUgDA8FEAgfB/AJ",
        "BA8MsA0PA+ACDw4QCg8JMAofBHAEHwwB8A0GHwTwGw0PBfAJBf8FA/AGBv8AA/ANCy8BCA0C8BAFDwpABg8K8AwDDw4BMAoPBfAPDA8EkAEf8BAG",
        "DwrwDwIfTA0PDlwfBPAIBAkOHwwFEAMKLw0JBQHwCAQLHwsDBw8LMAYfCfAIBA8OvB8D8AANDwQABggGQAoPDgFQAg4PDAHwBgIBUAQPDnABAvAS",
        "DQ8F8AkDBxXkFQcC8AYG7wvwDgIOHwEAAfARBQ8KQAYPCvANDA8GMAsPBfAPDA8EkAEf8BAGDwtwAfAGA/8CBPALBAofDQofDgkE8A4ECy8NAUAG",
        "DwoB8AcF/wAF8AAJDwiAAQ0PC1AMDw0B8AMSEA7/BAHwAQcQAwKhDQ8GIRLwAQYE8BcBCEAGDwqwAfAEBKAGHwLwCgEHECEQBQ8LQAYPCgARAgHw",
        "AQcBQAYPCzAMDwbwCQEHMAzv8AQFBhADDw5NDh9dDg8M8AIIAxARUAQPC2AR8AIKBYACDS8IAfAIBoAFDQ8MAlAD8AMBDAIgETAFDwxgEfAABQ8M",
        "kAMfBjAHHwPwBAwOAwAOD24ffh8B8AAIDwoADf8DB/AAAg4PBPAWCA8LMAYPCvAQBA8IoAwPCfAKCw8JAAn/AwfwAAUPDQEwAQ4PAiALDAbwCQoP",
        "CiAMDw6tH/ADAQ4PBQAD/wIM8AEFDw4CgAQPC/AKBh8DAQwIASABCg8ODA8OBvAHBg8KgAELDw0D8AkKDw2QDQ8E8AURAAEfAUARIAYPDgEQAh8G",
        "8AQIHwQAAXAfAnAB8AAFHwgADf8DB/AACw8OAvAVBR8GMAYPCvAPAQ0PDKAFHwLwCAcfBwAJ/wMH4AIODwxQCQ8I8A4HHwYgDA8EkAEf8AMLDw4B",
        "EAIBIAUwBw8NMAEC8AACDg8LAAFwBA8LgAHgAw4PCgAGHw0DAAIMDwoBAAcODwnwBQMODwoABg4NbB8OXB0O4AYfBAARYAcPCmABAgGgB78IMAsP",
        "CRALDwrwBAUfB6AODwPwCAIODwsQAgGgDQ8FIBHgCB8F8BUCDg8JQAYPCvAPCg8OArANDwjwBwQfChARIAYPCkAGDwoQAQIB4AsPDgIAAQIBEAMP",
        "DqABEuAFHwgwDA8EkAEf8AIIHwRgBg8KMA0PBvAFDA8NAQAHD34fntABDQ8NARACCh8IDQ8IMAMNDwrwAwENDw0BAAb/BdAEHwgQBv8ECaAHDy4f",
        "Tg8IMAMfAwUPDgHwAwQODwmwDg8D8AcCDQ8NAeANDwXwAwYfB0ADEaABAwLgAg4PDFAGDwrwDggfBCACAXAGDw5AAQIB0AMODwtwBg8KQAYPCvAD",
        "Ch8EEAT/BAnQBR8JQAwPBJABH/ABBh8HcA0PBzAGDw7wBAofAxAH/wQOwAEMDw4CQAUOHwZQAgwPCwHwAQwPDgIQETAGDwwgAQ4PBTABAsADDg8L",
        "IAYODSwNHw0cDR8NHB0OCeADDw5QAUAJDwsNDwXwAwMODwvADg8E8AYCDQ8NAvAADQ8F8AIFHwlQDe8H0AINDw0BUAcPDg0MGwoZCAYFAwLwAQYf",
        "BjAO/wMFwAIODwwBcAYPCkAGDwrwAgkfBSAEDx4dDh+NHg8JwAYfClAMDw6tH/AABR8JcAYPDgFADQ8G8AIJHwUgEWAEDwuAArABCw8OA2ACDb8I",
        "8AALDw4DcAEODwMwBQ8OAvABAg4PDAGABw8MMAoPCfAGDg8DoAIvC/ADAg4PDAHADg8E8AYLDw0C8AENDwXwAQIfCmAN7wfQCg8NAmAI3w4NCgGw",
        "Bh8HQA4P/gAfBbABDg8MAYAHDwpABg8L8AEGHweQAQ4PA6ABwAsPCmAN7wHQAh8KcAEODwdQBw8N8AEGHwbABA8M8AYFDw4EgAELH4kB4AgfBIAJ",
        "DwlQCg8K8AEIDwwBgAMfAzABDQ8F8AUMDwiwCh8D8AQIDAHQDg8E8AYBCgLwAg4PBvACBQpwAxGQERLQAQkCcDESEwUGBwkLDS8IwAMNB1AB8AIR",
        "wAYMAZAIDwtABw8M8AEBCwewCg8J8AoGcAHQAfAABguACQ8MYAEfBfABCQfQBQ8N8AcGBKABDA8K8AgBCwSABA8OAVADHwTwAQcBgAENDwdQBQ8O",
        "AfAECg4JsAQPDAHwFR8F8BsZBPBEAQMG4AHwJgUYQAUY8BAGDwwB8D0CCQNwBwTwEgULCvAVAR4E8BMBBgVwCAcB8AwBCApwCwkC8AQB4ALw//AB",
        "EfCXAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AlBwLwIhIB8GIKAeAEBfAXBgoD",
        "8AgDBgXwGAMfkB8D8AYBsFHwAwYMC9ALDAXwAgHwGAcJ0AUDoAKwAQwLCQcEAfADBQoI8CYBA3AKHweABwwOHw4MBfAPAR8D8BECHgTwDgMcAiAD",
        "8BYJDw0CwAMODQHgBQPwBAcfDfAAB2AHDwxQCA4fDgwD8AsCH5AfAvAAESAHC1ACBgoMDo8E8AAGDw3QDg8F8AEJBhAIHw4KAUAHDQ4PDgsC8AMG",
        "HwsBoAEODwwFcAYOA6AGXwwJBMAECQ4vAqABDgsHA6ABCAwePx4MCgSwBw8MBgFABA0fCWAEfwSQAwcC8AIfAvASHwPwDgMfARAFDwiAAwwODw4I",
        "8AEIASAKHw0BoAIOHwjgDQ8HIAECwAM/A9AEDw0EQAYPClAMDw4NHwvwAgcLA1AB3wLwAAcNBBAODwogAQnfCPAABR/eHwTwAAgPDBALDw4fCEAL",
        "Tw4B8AMHHwxQBwoBEAINLw4JAzAFHw2gBAYHCAoMPw0HAVACBgoOLw4JBLAEPw4KBQFgDD8+TwWgCy8OCQMwAQofB1AGDw0BEAIMDwmQCR8MBwJQ",
        "BQZgDg8CQAELBPAKDg8C8A4CHyAKHwVwCk8G4AQPDgUgCB8LkAENHwjgBC8LAQADDwwIBJALDwsIDwfQBS8KAiAGDwpQAiAEDw3wAg0fCAEwAR+d",
        "HwHwAA0fCQEDDg8JAAINHwsGAwIBIBESE/AABf8CBPAABB8BAAIQBg8KQAQCEAMODwbwBAUODwkwAQ4PByAIDwwKLwgQAw4PDQLwAgQHDR8NAxAE",
        "CAw/DQkE4AIFCl8MBwIgAR8FAVABAgoPDKABBA4/CwUwCR8FQAYPCjADDw2QBws/DAYBEAMODwoBQA4PATADDQ8NAfAJDg8C8A4BHzALDw4CYAsP",
        "BwAGDwvgCC8LAhAIHweACx8G8AEKLw0DBj8OCQRQAx8DBQ8J4AwvDgcQBg8KkAMPDfACDC8NBTAfAYAfAfAACC8NEw4PDQ4PDAIwCgwG8AcEDw3Q",
        "Dg8E8AENDwUwBQ8KAAoFYAgPClACAcAFHwUgCA8OASAHDwsAAQcNCRANDw0C8AETAhAEDB8DAQ4fDgoGBAMC8AIHDwgCBg0/DAcBAg8NkAEfArAO",
        "DwUKLw0GIAsPDUAGDwkwAR+wDA8LLw4KBAEJHw0CMA4PASADDh8LAvAJDg8C8A4BHzABDQ8KYAsPBQABDw7wAA4vDgYQCx8CYAYfB/ACCA8MDR8I",
        "BgkMPw4JAyAIDwsAAw8L4AsPCgwfCwAGDwqQAw8N8AIFHw0fCwIQHwGAHwHwAAQPHh8FAw4fCVALDwbwBwQPDdAODwTwAQoPCDAFDwoHHwkBQAUP",
        "DEABDQrQCQ8OEAMfBTAHDwswAgAHHwPwAg0PCDAKDw0BBggEIAoPCvACBw8HEAsPBwgMHwMCDw2gDA8FsA4PEAg/DQUAAQ0PBjAGDwlADg8CoAwP",
        "EQc/DQUDDQ8NAiAODwEQAw4PDQXwCw4PAvAOAR9ABB8DUAsPBhANDwHgDA8JDR8LEQ0PClACDg8J8AMIDwoBCw8OIAYPHi8HEA0PBQACDwvgCw8H",
        "AAYODQAG3w3wAgQPDgAHHwUQHwGAHwHwAAMPDAEJDwYABQ8MYAoPBvAHBA8N0A4PBPABBw8KMAUPCgEIHw0CMAQPDUAKHwTAAQ0PBgAMDwpABw8L",
        "QAEODwjwAw0PBzABDQ8FUAkPCfACBw8HEAsPBBADCBIPDaALDwWwDg8QCA8GBQwPCBAHDw0wBg8JQA0PA6AMDwEAAw8LBQoPCAABCg8NARAODwEA",
        "AQ4PDAHAAhGwDg8CkAECoAEHBAEgAR9QCg8LUAoPBhAMDwLgDA8GAAcODwMABR8DQAsPDPAECA8KEAgMIAUPDAAECg8HAAMfAQACCfAACw8HEAEH",
        "AAYPDZoLDw3wAgQPDhACDAQQHwGAHwHwAAMPDBAFBAAFDwsACQIwCg8FMBfwAQQPDdAODwTwAQQPDDAFDwoQAw0PDgQgBA8NMAcfCOAHDwwBDA0B",
        "QAcPC0AJDwzwBAwPBkAHDwpQCA8J8AIHDwcQCw8EQAIPDaAGAsAODxAIDwYQBAUQAQ4PAyAGDwlACQSwDA8BAAMPCxACBCAJDwsQDg8BAAsPCwHQ",
        "DP8MDqADLw4LBwUfUAIfAkAKDwcQCw8D4AwPBhACDAIQDA8JMAQfA/AECA8KIAIgBQ8MIAECAAcPC/AECw8HQAYPCpADDw3wAgQPDjABEN8B8AAD",
        "DwxABQ8LBw8NASAKDwUgAg4PA/AABA8N0A4PBPABAg8OMAUPCiABCx8EEAMPDCACDg8KwBURHwEAAgQFAiAHDwswAQ4PBPAECw8GQAQPDFAIDwnw",
        "AgcPBxALDwRAAg8NQAYODw4MBuAODxAIDwZgCQ8IIAYPCfADDA8BAAMPC3AJDwgADQ8BBw8L8AAMD84frg8OoAQNDm8KBgMwCw8HQAkPBxAHAvAA",
        "DA8GYAQfASAMDwnwBQgPCmAFDwxQCg8I8AQLDwdABg8KkAMPDfACBA8OYB+cHwHwAAMPDEAFDwsCDQ8KIAoPBSAKDwvwAQQPDdAODwTwAQEfASAF",
        "DwpACA8OAwAEDwsgCg8M0A4PBAAMDwUQCw8HIAcPCzAGDwzwBQsPBkACDw5QCA8J8AIHDwcQCw8EQAIPDUAKTwXQDg8QCA8GYAQPDCAGDwkwAwXA",
        "DA8BAAMPC4ALDwMNDwIODQHwAAHQDg8CoALgAgUIC08OCgEABQ8MQAkPCPAEDA8GcAwPBhADDw4B8AUIDwpgBQ8MUA0PBPAECw8HQAYPDasPDfAC",
        "BA8OEAIwHwGAHwHwAAMPDEAFDwsAAg0PBhAKDwUQBQ8OArAECgIQBA8N0A4PBBABBwXADg8CIAUPClAIDw4CBA8LEAQfAtANDwMACA8HEAoPBiAH",
        "DwswDA8G8AULDwZAAh8BQAgPCfACBw8HEAsPBEACDw1ABAIRCw8J0A4PEAgPBiAJBxABHwEQBg8JIAIeArAMDwEAAw8LgAIOCwwPCQ8D8BAODwLw",
        "DgEfBAgMHwMAAR8CMAgPCPAEDA8GcAcPCxAJDwnwBggPCmAFDwxAAR8B8AQLDwdABt8N8AIEDw4AAw8LBBAfAYAfAfAAAw8MQAUPCxADDw4BAAoP",
        "BQACDg8FsAENDw4IAQQPDdAODwQABw4PDcANDwMgBQ8KYAgPDAYPChALDwjgDQ8DAAcPCRAKDwYgBw8LIAIPDgHwAAsHAhALDwbQCA8JEAMHCwGw",
        "Bw8HEAsPBEACDw2ABQ8M0A4PEAgPBhABDg8LAgAMDwMQBg8JEAINDw0CsAwPAQADDwuQBj8J8BEODwLwDgEfIAEFARAMDwYwCA8J8AQMDwZwAh8Q",
        "Dg8D8AYIDwpgBQ8MQAMPDvAFCw8HQAYPCpADDw3wAgQPDgAILwsDHwGAHwHwAAMPDEAFDwsgBw8JAAoPBQALDwjAAQgOHw0JH94fCA0vDQOwDA8O",
        "LQ4PCgAKBkAKDw4PCAADDw4B4A0PAwAFDwsQCg8GIAcPCyAGDwrwAAYvCwULDwzbDQ8KBgwvB7AHDwcQCw8OHQ4NAAIPDVABEAIPDtAODxAIDwYQ",
        "AgkfDgUKDwUQBg8JAAINDw0CwAwPAQADDw4NDg8FAgFADB8OATABEvAKDg8C8A4BH3AIDwgwBw8J8AQMDwaACw8TDwzwBwgPCmAFDwxABQ8L8AUL",
        "DwdABg8KkAMPDfACBA8OEAEHDj+dHwHwAAMPDEAFDwswCw8CCg8FCA8L8AABBw7/BwsE0AtvCgYfCwEgAQ0fBQAJDwfwAA0PAwAEDwsQCg8GIAcP",
        "CyAKDwfwAAIGCg7/CA0JBgKwBw8IEAtPDQACjwMQHwHADg8QCE8SCh8NDwcQBg8JAw4PDAHQDA8CAANPBQ7/AQnQAaAODwJQEQLwBQEfcAUPCzAH",
        "DwrwBAwPBoAIDwYHDwfwBwgPCmAFDwxABw8J8AULDwdABg8KkAMPDfACBA8OMAEIDt8C8AADDwwQARAFDwswAg8ZDwoPDQHwAwcfDgSwBQ4fCwTw",
        "AAsPBSAFDwoABg4PDgMgAg4PAwAeAfAADQ8DAAQPDBAKDwYgBw8LIA0PA/AEAwgODwwEsAUNDw0HAvAACA8JEAsPBBABAgACH0wODwIQDQ8DwA4P",
        "EAgPDg0eAhAFDh8JEAYPDQ4PCgHgDQ8DAAMPCxARLUwfDTwdDgnQC/8HAvAEAR9wAw8NMAYPCvAEDA8GgAQPCAoPA/AHCA8KMAEQBQ8MAAECAQAJ",
        "DwjwBQsPB0AG3w7wAgQPDlACCx8IcBHwAQMPDAABTwxACA8KHw4C8AUDDR8GkAgfDgXwAgoPBSAFDwoQAQofBSAfAAUPCfABDQ8DAAMPDBAKDwYR",
        "AAcPCyAPDjABAgHwAQYNDwmAAQsPDQXwAwgOCRALDwRAAg8MQAwPAhALDwTAHwEACA8GYAILDwkQBi8H8AEODwMAAw8LsA4PAfAFAf8IAtACHj0f",
        "DQ4fBzAfASAGDwvwBAwPBoABDwoMDvAICA8KIAKPBAALDwbwBQsPB0AGLIscDfACBA8OcAYODwwC8AkDDwwAAR4dDgxAAR4fBPAHAQkfCGABCx8K",
        "AfADCg8FIAUPCjAGHwYAAx8GCg8E8AENDwMAAw8MEAoPBgn/AAaQAgwLSgsfDHoOH1oLDAHwAQsPBEACDwxADA8CEAoPBrABHgIACA8GcAQPChAG",
        "Dw4D8AISAQADDwuwDg8C8AYEDQ8JcA4PAmABAuAJvwcwDg8DIAUPC/AEDA8GkA4MDwrwCAgPCiACDw5NDg8EAAwPBfAFCw8H8BcEDw6AAgwPDQLw",
        "BBEQAw8N0AgfB/AKBx8KQAEMDw4G8AUKDwYgBQ8KQAUfBQg/DvACDQ8DAAMPDBAKDwYJDw4vjh8GkAL/DgHwAQsPBEACDwxADA8CEAgPB/ABCA8G",
        "cAQPCxAGDwnwBwMPC1ACQB8DAAYL8AQEDw4BYA4PAvAIAx8BEAEfECEwDA8FIAUPC+ABMAwPBpAMHwfwAxIhCQ8KMAGQDQ8E8AULDwcQAgHwAREC",
        "kBEgBA8OoAkPDgNwAZAITw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzwAg0PAwADDwwQCg8GIAcPC5ARoAIBYAYPB1AM",
        "DwFgAQPwAgsPBEACDwxADA8CEAgPCPABCA8GQBEABA8LEAYPCQAE8AUDDwtQCw0CIBEQDA8H8AQMDwhgDg8C8AkMDwUQAR+ACw8GIAQPDNADbwaQ",
        "Ch8F8AMHXwrgDg8D8AAFXwgQC/8EC5AGbxCeL24PC5AITw5wBt8M8AYGHwgQCw8NAvAHCQ8GIAUPCgAEAzAFHwoAAg0PCvABDQ8DAAMPDBAKDwYg",
        "Bw8L8BAGDwdQDA8B8AYJPA4PDQwdIg8MQAwPAhAHDwnAAgEQCA8GAAEgBQ4FAw8LEAYPCQYPCPAAAgEQAw8LABEQAQ8OASAYAQADDw4B8AMFDw4B",
        "UA4PAvAJBw8JEAEfgAoPByAEDwzQA28HkAkfA/ADB18M4B8C8AAFXwkQCg0cSwwPDlscDQqQBm8BAA7/BAuQESABAnARQAoPBTABAvAHBh8HCQ8N",
        "AvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AANDwMAAw8MEAoPBiAHDwsgAfAGAQs6DA8MWg4PSgsC8AAMnwQOBh9NHwIQBg8KwI8EEAkPBgMPCxAG",
        "DwkDHwPgjwgQBg8KMA0PARAIDwnwBA0PBlAfA/AJAw8NEAIfgAkPCCAEDw3QAQIBIAECAZAIHwHwAxEwEdABHwHwAAECARABEqABDw3wBBEwAQIQ",
        "AmAODwIABw8OAjABAvAHAjACCwQACg8FAQkL8AAFDQRwCS8OA4AHDAHACW8KAgsfDQMABw8LMAEMDwvgDQ8DAAMPDBAKDwYgBw8LEAgOA/AFAv8G",
        "AvAADA8EUA4PDA8OjwMQBQ8KwA4PTA4PBBAODwIDDwsQBg8JAAgPC+AODww7DQ8IEAwPBCADDwsgAQ4PAvADBw8NQAEfBPAKDg8CAAMfAjABIAgP",
        "CSADDw3wEQcf8A8CAYABH0AR8A0BDw3wFg4PAhAKDwzwDAEPCSAGDwoACg8FAA4PA9ACDh8JAVABDB8GgAcfCMAJDwcgBQ8KEAMMDw4IDw4CQAEN",
        "DwrQDQ8DAAMPDBAKDwYgBw8LAAINDw4D8AUBMAYPB1AMDwEwAfABCw8EUA4PAx8IYAEgBQ8LwA0PATAKDwQABA8MAAMPCxAGDwkAAQ4PBNANDwEw",
        "Bw8HAAUPDDAJDwYwBw8K8AMBDg8FMAEVAvAKCg8HAAEVATAvDi8+Dw7wEQcPDvAOAv8EBvAGAQxbDw5bDAjwDg4PAiAMDwjwCwcPDSALDwYACg8F",
        "AAgPCeAEDR8NAlACDg8JcAcfCtAJDwcgBQ8KMAgvBWADDg8IwA0PAwADDwwQCg8GIAcPCxACDA8NAvADETAGDwdQDA8BMBHwAAsPBFAODwEHDw4B",
        "kAUPC8ANDwEwCg8DAAoPBwADDwsQBg8JEAcPC9ANDwEwBw8HAAsPBCABHgEwAR8C8AMIDwzwEgYPC4DPAfAQBg8O8AsBAgAC/wQG8AYB/wAJ8A4O",
        "DwIgAx8D8AUCMA0PBRABHwEACg8FAAEfAfAACB8OBFAFBnAJHwngCQ8HIAUPCkAEDg8HcAYMA8ANDwMABA8NEAoPBiAHDwsgAQ0PDPAABAkGCf8G",
        "GAoDwAsPBFAODwEADQ8IkAQPDMANDwEwCg8DAh8BAAMPCxAGDwkQAQ4PA8ANDwEwBw8HEAMwCA8HUAoPCbARQAIfBPABEdACDw6AAwEQBw8LQALw",
        "BgELBXAGDw3wCwoNAQACAYADDw4wAhHwAgsFIAFAAQ8NUBHwBAkGcA4PAjAHDwzwBAUOBRAGDw0gBg8LEAoPBRAKDwbwAQQOHwXQCh8H8AAJDwcg",
        "BQ8KUAMODwbwBw0PAwAFDw0QCg8GIAcPCzACDg8J4AYPCgdKDA8MWg4PSgsGDA8EwAsPBFAODwEABA8OAYAEDwzADQ8BMAoPAwgPChADDwsQBg8J",
        "IAkPCcANDwEwBw8HYAEFAVAEDwmwBy8+L+4vCKAREA0PBFABAjAHDwvwDAsfAmAGDw3wCgkfBrADDw4gAQ0H8AIKDw4CcAEPDfALBx8EAAwOPR8t",
        "Dg8FCw8I8AICDg8LAAENDwYgDQ8FEAoPBRAFDwvwAgIMHwSgAQsfBfABCQ8HIAUPCmAEHwPwBg0PAwACFhAKDwYgBw8LQAQfBdAFDwpQBw8IUA0P",
        "AlAMDwTACw8EUA4PARAMzwzADQ8BMAoPAwkPAxADDwsQBg8JIAMPDsANDwEwBw8HAAcPDgwLCQcFAmACwAf/DAigB88LMAcPC/ALCh8HcAYPDfAJ",
        "CR8IwAMPDSAIDwzwAQkfCQAGDGsPDnsM8AEHHwsBAAy/BQMfA/AAAQwPDQEACA8MIAUPDSAKDwUQAR8B8AIBDQ8OAoABDA8OBPACCQ8HIAUPCgAC",
        "AUAHDw1gAQLADQ8DUAoPBiAHDwtQCQ8OAcAFDwpQAgQDUBQBUAwPBMAMDwRQDg8BEAYfnQ4MwA0PATAKDwQAAiAEDwsQBg8JMAcBwA0PATAHDwgA",
        "DA5vDgsIBPABEgFQDA8J4AESoAcPLh9eDwswBw8L8AkBCx8IgAYPDfAHAQsfCdADDw0QBB8C8AAKHwkQB/8CDvAACR8LARABQA4PAiABEAgPDPAA",
        "Cw8OAwADHwQgCw8HIAoPBSAMDwXwAwENDw1wAg0PDQLwAwkPByAFDwoAC/8BDsANDwNQCg8GIAcPC1ABDg8JwAb/DATADA9tHwEgDg8E8AgNDwEw",
        "Cg8EQAQPDBAGDwrwAw4PTQ4PCDABAgQHCQw/DgoFAfAGBR8B8BEfAlABMAcPC/AIAw4fBpAGDw7wBgENHwfgBA8OAAIODwbgAQwfCSARUAIPDWAB",
        "AtABCx8KAYAODwJQAQ4PBtAKHwQQAwwKMAEIASAKDwYgBQPwBQMfCFAEDg8LAfAECm8LAAsPDs0uwA2fBiAHDwtgBg8LwAYcmwwfDJscBcANnwIg",
        "CQ8K8AgOfwRABA8MEAYPCvADjwmgAwgMLwzwBgEODwjwEQwPBqAHDwvwCAEMDgSgBx/wBwYOBPAABA8OAAoPCfAABB8HsAIPDfAHAQwPCKAODwNg",
        "CAbgBA0EQAGQCw8H8AsIDwlQCw8J8AYLDj0eDAAB8AEBwJ0OBiAJDw1wBPALCg8L8AsCAXACMAUfAfAHDh08HQVABQ8NEAcPC/ADAgFQEdACCQ4D",
        "8AcKDw7wEQkPC6AHDwzwCQECsAES8BoCFxAG8AIUwAMf8AgBBKABHwTwGwUHA/ALAQRgAQXwQAMV8BMDHgLwGgIPCgLwFgQJCBAFCQfwHQHwCAYK",
        "BgHwEAcPDaAGCwrwbBHw5AED8BwB8IoR8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AA",
        "AfDBAeAB8KIEoAHwAgsKBwPwBQUG8AIEwAMJ8DEIBwYFFBMCAfAAGwHwAAMbBJARAgHwBgMcAQABwAcNHgwG8AUJCwcD8AIBBcABGQLwBAMZ4AsK",
        "CAcFAvACBQwNAcAFDwsGAeBB8AoIAvAQBTACAwIAAwKABgwJ8BUKDAvwDgEKDwRgCg4vDQbQBT8OCQPwAAQMHwTgAQkPA6ABDg8JUAgOCLAFAbAS",
        "sQIDAqACrw4NHAoJCAcFBAMBEAoPDgPwAAMfBHAHXwrwBAMfAAIOCgJwAQUADE8C8AMBDi8OCwcDsAULHwPAHwPwBAQPDtAFXw4LBwOgAQcNLwiw",
        "AQ0vDggBgAQMDl8ODQoD0AFQCB8KAoAJDi8NCQGgAgwOASAHDwoDHw0CYAYPCvAHCAGwCw8L8A4CDQ8OAlANX9AFCAsOPwwEsAMLLwwE4AENDwsw",
        "AWAEDg8IMAovA6AODwwIA4AH7wmgBAxbLB0Onw4NDw4D8AECHwNwC28G8AMCDw4ABy8HUAEMDwQCAQABDQ8E8AMBCw8NDD8OCwYBUAUNPwrADg8E",
        "8QQFDw3QAxYHCQsNPwwHAVADCQ4fDgkD0AEFCQ4fDggBYM8DsAcNAkAHDS8IYAZvCqABDg8GIAYPCQYKDQ8HYAYPCvAGBQ8OBqAKDwrwBQIEA2AC",
        "DQ8LQAEFAgEAAh8C8AECBwwvCgFwAgovDQXQAQoCAAMfBCANrwUQBh8NDweQA08OCgUBMAUI7wnwCAMPDAECAwQGBwgLHw0C8AICHwJwBQMCAQAB",
        "DQ8I8AMCDw4QAgkfCjABDQ8OBDAMDwXwBAYPCgABBAgLLwMwBAwvCwYC0A7/CA3wBQEFCQ0fDggBAAIHDS8MBgHwAwEGDR8NBEACHwYCIBEDBw4P",
        "CaADHw0CUAQMHwwCQAgPCgEAAQcfAaAJDwogBQ8JEAYPCGAFDwnwBgovDQSACQ8K8AUHDwtwAx8FkA4PAvAEAggfDgRAAgkvDQbwAAkPDBAIDwog",
        "DQ8rDw0rCg8OEQ4PBQIPC6ABAwUJDD8LBhEPDgIwAh8BQBHwCAMPDFADDQ8MAvADAR8C0AsPCfADAg8OMAQNDwoQBA4PDAJADA8F0AECMAUPCkAB",
        "BAgCEAEKLwkC8AEO/wgN8AkECh8ODC8NCAPwCQcvBzADH4AJDwywCB8NAWAGDg8OBTAJDwcwDg8DoAMPDiAEDwgQBg8IYAUPCfAGAU8KAmAJDwnw",
        "BQcPC1AfAggPDJAODwLwBgIMDw4DEAMKLwwF8AIBDQ8FAAIPDgEQDQ8QAg8JIAEMDwoJDwoQDg3wAAEODw4vDA8KQAIfAfAPAw8MUAcOCfAFAR8C",
        "0AsPCfADAg8OQAENDwYHHwkBUAwPBdAJDwwGAQAFDwqQAw0fCwPwAw4PA/AEBQ8N8AgBBQkOPwkD8A0CDB8GIAMfgAYPDsAHHwtwAQsfBSAJDwcw",
        "Cw8GsA4PARAEDwgQBg8IYAUPCfAHDg8IDB8OBlAJDwnwBQYPDlwfEQ4PA4AODwLwCAoPDQYMLwoD8AUFDwwQDA8FEA0PEAIPCTACDi8CEAwP8AEO",
        "DwIDCA0fBEACHwHwBQgMewwPDmsMCwwJ8AMBHwLQCw8J8AMCDw5QAi8NBHAMDwXAAg0/CggPCoAEDh8G8AUODwPwBAUPDfAEAQUIDD8LBw4PC/AQ",
        "Ch8GEAMfgAQfAcAIHweACR8EEAkPBzAJDwiwCw8EEAQPCBAGDwhgBQ8J8AcODwUABQ4PClAJDwnwBQWfAQAJDwiADg8C8AkLLwwHAfAIDQ8BAAgP",
        "CBANDxACDwlABx8KIAoD8AEODwIQAw8NUAIfAfAFCP8GCvADAR8C0AsPCfADAg8OEAIBIAkPCkABAiAMDwXgAgcLPwpwAx8NHwfwBA4PA/AEBQ8N",
        "8AMHPwwIBAEQAg0PC/AQCR8DAAMfgAMfAtALHwIwCwIgCg8OAQAJDwcwCAwFsAgPBRAEDwgQBg8IAVAFDwnwBw4PBRABCQhQCQ8J8AUFDwtQHwEA",
        "BQ8MgA4PAtASAXADHwSQARLQCA8FAAUPCxAMDxACDwkQASAODwXwBg4PAhAKDwVQAh8B8AUIDwhgAw8McAcPCfADAR8C0AsPCfADAg8OEA7fARAM",
        "DwXwAgIHDR8KAkACDg8JAAUODwsB8AIODwPwBAUPDfAECQ8OA2ACDQ8J8BAMDwwAAx+AAgcC4AENDwsgBg8NMAsPCwAJDwfwAwcPBxAEDwgQBg8Y",
        "D14PXg8F8AAODwUwAVAJDwnwBQUPC1AfAQACzwLQCf8KC9AFDwcAAw8NEAx/CxACHwrwBg4PAgADDwxgAh8B8AUHDwhgAw8McAcPCfADAR8C0AsP",
        "CfADAg8OEAwLOg4PCyoLDA0BEAwPBfAFBQwPDggwDA8JIAIMDw0C8AEODxMOBfABBQ8N8AUJDw0BYAUfA/AIBgcGMAMfBQMfQBcG8AQEHwUAAQ4P",
        "CTACHwQJDwfwAwUPDRwNDw0cDQ8Y7wXwAA4PBaAJDwnwBQUPC1AfARAODw18HwLQCQ6dDh+tDgvQBA8JAAEfEAwPWA8LEAYvAvAFDg8CAAMKBGAC",
        "HwHwBQgPCGADDwxwBw8J8AMBHwLQCw8J8AMCDw5wDA8DgAwPBfAHBQ0PDAMABw8MQAEMDwfwAQ4PBA0fCPAABQ8N8AYLDwxwCw8L8AgMDwtACw8L",
        "Ax9ADA8K8AUKDw0ACg8NAQITEAgPCgkPBxATAtAErwgRQAUPCTABAgHwAA4PBaAJDwnwBQUPC1AfARAMDwRwDg8C8AoEDw3wCQkcDw4bHwEADA9Q",
        "DgsQCg8LDwnwBQ4PAqACHwHwBQgPDWsMDw57DQ8K8AMBHwLQCw8J8AMCDw5wCAoDgAwPBdABgAEJDw4HDg8DUAEDIAHQDg8DAQofB2AIDQ4vLg8N",
        "0AkeTQ4fDm0OH00eCvAACw8KQAQfBR8BMAsPCfAFAh8JHwMACQ8NEAIfCw8HEA4PB9AEDwoQBA8IEAYPCAIKBzAFDwnwBw4PBaAJDwnwBQUPC1Af",
        "ARALDwZwDg8CsAEJBKACH7ACA6AKfwMADA9QDgsQDg8CDw7gAQ49Hz0OB1ACHwHwBQn/BgrwAAEQAR8C0AsPCfADAQ8OIAkKiRowDA8F0A8ejU+d",
        "Hg/QDg8DEAgfA0AEnw3QCf8MCvAACg8JUA4PBxoBMAsPCfAGCi8HEAgPCyANDwcFAxANDwbQAw8LEAQPCBAGDwgEDw4CIAUPCfAHDg8FoAkPCfAF",
        "BQ8LUB8BEAoPB3AODwKwCR8NBwFwAR8BgAQLDw0BkBFACw8DAAx/CwACDw0ACw8F4L8HUAIfAfACGgUCAXAEDwyAEeAFDgMAAR8C0AsPCfAAAwkA",
        "AQ8OIAuvDjAMDwXQ/w7QDg8DIAoPDEAFDw0BMAEHDw3QAgFwBg8OAdABAvAACg8JUAwPBmAKDwnwBgMfCyAHDwsgCA8HMAwPBtADDwsQBA8IEAYP",
        "CAAKDwggBQ8J8AcODwWgCQ8J8AUFnwEQCQ8IcA4PArADCA0fDgcQCw08HzwdEAQLLwwF8AELDwQADA8YCQ8MGAcABQ8KAAUPCuAfIA4PAhAHDwZQ",
        "Ah8B8AEDLw4KBGAFDw3wCg0PDgQBHwLQCw8J8AAMDwkBDw4gCw8BEAYPBiAPDTAMDwXQAgGgAQsPCqABAtAODwMgAQ4PBDAFDwtQBQ8N8AkLDwnw",
        "EAoPCVAKDwhgCg8J8AYIHwcgBw8LIAYPCTAMDwbQAg8LEAQPCBAGDwgAAh8tDg8OLR4G8AEODwWgCQ8J8AUFDw5bHwEQCL8C4AMKHw0FDb8OAQof",
        "DggC8AMKDwUADA8QAg8JMAcPBwABDw7gDg8gDg8CEAcPBlACHwHwAQIGCQ0vDQcBMAIFBPAKAw4PDgMfAtALDwnwAAYfBg8OIAsPARAGDwYgDw0w",
        "DA8F8AoBCw8MAfALDg8DMAgPCTAFDwtQBQ8N8AkDHwPwDwoPCVAIDwlgCg8J8AUFLwwgBw8LIAQPDDAMDwbQAg8OGwwPDRsNDwgQCr8G8AEODwWg",
        "CQ8J8AUFDwtQHwEQCA8OfB8C8AEDCh8MAaAFDg8OCAHwAAg8Dg8FAAwPEAIPCTAJDwUQDA8E0A4PIA4PAhAHDwZQAh8B8AUCBwwfDgkHCVoJCAcD",
        "8AUCDA8NHwLQCw8J8AEFLw4gCw8BEAYPBiAPDTAMDwXwBQkOChACDQwB8AwODwMwAw8OMAUPC1AFDw3wAAQcaw4PDZsMDQPwAgoPCVAIDwpgCg8J",
        "8AQDDg8KHwEQBw8LIAMPDTAMDwbQAq8IEAYPCRAFDwkwEfABDg8FoAkPCfAFBQ8LUB8BEAcPCXAODwLwAgENHw0DgAgvDgXwAQlfBQAMDxACDwkQ",
        "AgALDwMQCA8I0A4PIA4PAhAHDwZQAh8B8AgCCA7PCTAC8AABCy8C0AsPCfACBh8OIAsPChkLDwwpDw0wDA8F8AUIDwkgEfANDg8DQA4PAyAFDwtQ",
        "BQ8N8AAE/wgC8AIKDwlQBw8LYAoPCfADAQ0PCgAODwUQBw8LIAMPDjAMDwbQAg8MEAQPCBAGDwgQAQ8OEAYPCvAHDg8FoAkPCfAFBQ8LUB8BEAcP",
        "CXAODwLwAQINDwsJDw4EYAkPDhUODwfwAAgPBRAJDwUADI8ADA8BEAYPDNAODyAODwIQBw8GUAIfAfADAQsHMAU/CQEQEQIGHwIQAQ0K8AABDB8D",
        "EAECAYALDwkgAQIBwAgPDgEQC68NMAwPBdAZAzAIDwkAAw/dDgjgDg8DQAwPBSAFDwtQBQ8N8AADDw1ADA8CMAYPCEAODwLwAgoPCVAHDwtgCg8J",
        "8AIBDA8MAQALDwgQBw8LIAMPDjAMDwbQAg8MEAQPCBAGDwggDQsBAAcPC/ABAgxfBRABAwJRCQ8KUQIDArAFDwtQHwEQBw8JcA4PAvAABA0PCxAG",
        "HwVACQ8OAxADDg8H4AgPBRAJDwUACXoLAA0PARACBwHQDg8gDg8CEAcPBlACHwHwAwUfBSAFDwoFDQ8OB0AJDwYQCQ8NAfAAAg0PDBAD/wMD0AwP",
        "ChALDwEQBg8GIA8NMAwPBcABLwwGAQAHDwkAA/8ACOAODwNACQ8HIAUPC1AFDw3wAAMPDUAMDwIwBg8IQA4PAvACCg8JUAcPC2AKDwnwAQEMDw0B",
        "EAcPCxAHDwsgAw8OMAwPBtACDwwQBA8IEAYPCAADQAYLCfABBG8FEAT/AwiwBQ8LUB8BEAcPCXAODwLgBx8JMAUfAyAILwkgAx4B0AgPBRAJDwWw",
        "Dg/wBA4PIA4PAhAHDwZQAh8B8AQFDw4CEAUPChAGDg8MAyAGDgUABh8D8AIDDg8IAAP/AwPQAh8EAAsPARAGDwYgDw0DDh0fDg0OC5ABBgoNHw4I",
        "CQ8JEAFABA8LUBHg/wkO8AADDw1ADA8CMAYPCEAODwLwAgkPCVAHDwtgCg8J8AELDw4DIAQPDRAHDwsgAw8OMAwPBsABAw8MEAQPCBAGDwgDDwoB",
        "8AcEDQcBEAEVEAT/AwiwBp8BEAe/A+ACDAZQBw8NAQAEDw0DDA8KIAMB4AgPBRAJDwWwDw5AAQPADg8gDg8CEAcPBlACHwHwBQcPCxAFDwogAQof",
        "BxARAAQfBfAEBR8DAQLwAQIB4AgPDQALDwEQBg8GIA8NA38L0AMIDi8JcAQPC/AGAf8K8AADDw1ADA8CMAYPCEAODwLwAgkPCVAHDwtgCg8J8AEK",
        "DgMwAh8QBw8LIAMfMAwPBrACDAsPDhwNDw4cDQ8ICR8NAhAELw4LAvAIAQIBUAkPCVABAgGwBg18DQIQCA6dDgTwAQgNXB8IAQ0OAwABDA8L8AMJ",
        "DwUQCv8HAbAODyAODwIQBw8GUAIfAfACAgUEAAwPBQAFDwowAgUODwoBEAQODwcDBgTABwEwCw8M8BACIAEOBwENrw4AAVAR8AABBg0PCXAEDwvw",
        "BwIBUAYPCiAFDwtgAQLwAAMPDUAMDwIwBg8IQA4PAvACCQ8JUAcPDGAKDwnwAgJQHwIABw8LIAMfMAwPBrAFzwkABQ0PDQEABwwLDR8K8BEJDwnw",
        "Mgl/DQIJDwcgAQ0JAfACCQ8GEAkcqwwfKw0cDgGwHy0fLQ4PB1ACHwHwAgYPCwAEDwwABQ8KIAoOAwIMDw0DAAwPBwAIDwiwCA8MASACDw0D8A8M",
        "CSARDA8NOQwPDCkK8AwHDwlwBA8L8A8GDwogBQ8L8AkEDw5LDg8MOw0PDUsfAvACCQ8JUAcPDGAKDwnwCQ4PBAAHDwsgAx8wDA8GwAYPDgIgBg8L",
        "EBEQAg0PC0ADDw7wEQkPCfAMBBtgBBvwCREQAQIBABEAAQgABAkHAAHwBAQGA/AAAg8NEAINCtABvwhQAh8B8AIFDwsQCAIABg8LAAELDwwCEAoP",
        "DgQBBRAIDwiwBx8NAiAGAfAPBR8KMAYfBCACHgLwCwEMBAAHDwlwBA8L8A8FDwsgBQ8L8AkE/wgD8AIJDwlQCA8MYAoPCfAJDA8GAAcPCyAEHwEg",
        "DA8G0AkPCjAMDwRQAQ4PBUANDwPwBQSQCQ8J8AwEDw5gBA8O8A0IDwpgBg8L8A0CGIACDw4ABQ4PBeARIA4PAiAxMAIfATARsAUPC0AECAYCDg8J",
        "ATAZATAIDwfAAw0PDgPwFAUfCTAGDw4CIAUPC/ALCg8MAAcPCQAuPQ4fXR4N8AYFDwsgBQ8L8AkhQAwPAjAGDwhAIfACCQ8JUAYKCWAKDwnwAAIB",
        "YAsPBwAHDwsgAhYBIAwPBuANDwQgBA8MYAYPDEAKDwXwBAoPBIAJDwnwBAIBUAQPDWADDw1gAQKwAwFQBw8JYAYPC1ARA/AEAw8OYAUPDhcBHQPw",
        "BQ4PAkAG3w2wBQ8LgAUEwAgPCNACDQ8OAvAUBB8GMAgPDDALDwbwCQYPDgIABw8JAA7/AQ2wAgFwBQ8LIAUPC4ABAvAGDA8CMAYPCPAKCQ8J8AAK",
        "DwnwAAufCQAHDwuQDA8G4AQPDTAMDwVgDg8DMAgPB/ADCR8JgAkPCfAE/w6w/w0OsAIBUAIPDWAEDwwgASABAvACDg8CQAbfDbAG/wwI4AINDw0B",
        "MAIRoBEC4AUfBDALDw0sDQ8OAhAePQ4PBrAEHwUQBw8JAAIBQAQPC2ABAqAC/w4B8AUMDwIwBg8I8AoJDwnwAAoPCfAAC58LAAcPC5AMDwbwAAsP",
        "PA0PDQFQCw8GMAcPCfACCR8KkAkPCfAEHm0ffR9tDg+wDy08Dg8ObA0PDkwtDrD/DvACDg8CQAECAaABArAGDw6tHw6tDgnwAAINDwswDO8L8AAI",
        "Dw4BIAIOXw0BEA5vBqADDg8HIAcPCXAEDwvwBAL/DgGgCB5tH00ODw5tHgrwAAn/BAnwAAIRUCEAB98G8AAEbwsQBg0sDg8OPA0PCvABCh8KoAkP",
        "CvAMBA8NYAMPDfANBw8JYAYPC/AFDx1MDR9sDR9cHQ7wAg4PA/AeBQ8OAfAOAg4PCSAM7wvwAQwPCjAHDwwwASACAUARsBgwCA8JcAUPDPAFAgHw",
        "CgECsAj/DArwAAr/BArwDQjfB/ABDA8EYAbPDOACDB8JsAoPCvAMBQ8OYAQPDvANCA8JYAYPC/ANAw8NYAQPDPAKAR8E8B0BDQ8H8BAFHwUQEcAR",
        "8AEEDw0BIAEfBPASCA8KcAYPDPAvAQIB8AkBAvAAAiHQIQLwDQECEXARAgHwAQcPCmABAqAR4AMODwbACw8L8AwFHGAEHPANBwsIYAYLCfANBA4N",
        "YAUODPAKARYC8B0DDQzwEgoF8BYGAUAGBPATBgkHcAQY8LEDDgrwFgME0AcJCPC6AfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8O0BA/ASBQngAQXACQsH8BYBCgYC8AYDBwsB8AoICwwNDg8ODQgB8BcEGgHwAQIBkAHwAAKwAvAC",
        "AxfwBAEEgBLwEAIFBPACFQHwBAQaAfARBwwHAvAGAwgNBPANBS0MCQLwOQIgCg8FUAILDgXwBgMODwwBsAINDwOwCw8I8AAHDQ4vDgsDwAYvDQgC",
        "8AACCA0vBvAKDn8J8BcEHwHwAAEMByALDg8OCwEADQbQBg8DkAYOARAEDg8ODASABh/wAwINCxACDh8NBQMNB0AHDA4/Dg0LBvAABQ8O8AECHwPw",
        "BAUfAWAHDA5PDg0LBsABDi8LBfACBQwvCvANCE8NAfADCA0ODw4MBRAMB9ABCwawCwgDgAgPAgABDB8HMAEMHw4BsAMBcAcfDQKQAw4fCLAKDwfw",
        "AAxvDMAHCw4/CQGwAQlPDAjwCQEJBwQCAQABCQ8OAfAWBB/wAQkPDgEAAU8HCB8KAZABCh8MgAIfBhAHPw2ABQ8O8AMEHwIABT8NBw8NMASvB+AE",
        "Dw7wAQIfAvAEBB8BUAW/CbABBQkNLw0F0AUNLw4KB/ANAwIBAAMNDwfwAwxfBAgfDAOgAw0PDgKQAS8NBwJQCw8LIAgfCCAIDw4NDwSwCQ8MCAUC",
        "MAcLDg8NAXADDg8OBcAKDwfwAAUDASAFDw7wAAMIDR8OCIABBw4fDQgD8BQBHwTwFgMf8AEDHwYAAQMBAAgPCgEJHwsBgAsfCwKQCQ8MEBIAAh+A",
        "BA8N8AQNDwcAEgABHwEODwQgBw8LAkACCA8O4AP/BgHwBAQfYAgPDQMBMAEDCR8B4AMJDh8MApACCy8MBfAVBg8M8AMFAwEQCg8KAAcOHwSABA4f",
        "CKACCw4/DAYwAg4PBCAGHwYAAh8EBg8IsAhPDQoHAx8DDg8LYAEODwwC0AoPBwADgAgCgAMPDvADBg4fCwFQAgwfDATwGAwPB/AAAQLwBAMf8AIK",
        "DwtABQ8KEAQfC3AKHwewAh8CQB+ABA8N8AQHDwtADg8ACQ8IIAcPB3ANDwPQA/8GAfAEBA8OYAgPCYANDwXwAQEHDh8GcAQOHwsE8AMB8AMCHyAB",
        "AvADBA8NEAIMDw4EYAIODw0D4AMHDC8OCAIQCA8LMAUfBQgPCgADDwqwBw8JBgkOXwADDg8JUAwPDAHgCg8HBQ4KYAoPDIADDw7wBAEHHw0BMAIN",
        "Dw4G8BoJDwnwAAUPDgwKCAcFAwGwAx/wAgUfQAUPCiAEHwhQCR8G0AwPB0AfgAQPDfAEAw8OQA4PAAUPCyAHDwdwCQ8G0AMPDvABAR8B8AQEDw5g",
        "CA8JgAoPB/ADAgofCFAGHw4G8AUN/wsB8AICHzAKDw4DQAENDwwB8AMCBw0vAQABHwIwCA8eDwIAAQ8MsAcPBxAMDxYJDw4QBR8DMAkPDQLwAAoP",
        "BwgfCFAEHwlwAw8O8AYEDg8MIAMODwwC8BsGDwzwAAafDQsKCAYFAwEgAx/wAgEfAzAFDwowBR8DMAUfBuAHDwpAH4AEDw3wBQ4PAjAODwABHyAH",
        "DwdwCA8I0AMPDvABAR8B8AQEDw5gCA8JgAgPCvAFCB8GMAUfDALwBggf+wIODw0rDQGgAVABHwEwCg8MQAsPDQHwBwQLDwEQCg8HQAsfCyAPCLAH",
        "DwcQDA8DEA8OIAkPCyADHwLwAQoPBwAIHwRQBR8DYAMPDvAHAw4PCAABDQ8KAfAcBA8O8AACAwQFBggKzw0bHwUDAfAADA8GMAUPCkAJDwsgAQ4P",
        "CfAABA8NQB+ABA8N8AUMDwQwDg8QDQ8DEAcPB3AGCALQAw8O8AEBHwHwBAQPDmAIDwmABg8M8AYHHwIQAw4PCwHwBwMfAoACDAVACQ8I8AAJDQMw",
        "AR8BMAENDwUgBA8OAvAKAyAGDwpAAQ4PByAEwAcPBxAMDwMQDw4gAQ4PAxALDwjwAgoPBxAJDw0BUAkPDEABAAMPDvAIBh8CCA8L8BADBLMFHwHw",
        "BQIfAQIDBQcJCgwOrw4MwAoPCDAFDwpAAQ4PBRAJDw0B8AABH0AfgAQPDfAFCQ8GMA4PEAsPBRAHDwcQCBwKAvACAw8O8AEBHwHwBAQPDjABEAgP",
        "CYAFDAXwAAYCQAsPChALDwsQAvAHDQ8GYAEIHwxABg8K4AIOHwggAR8BQAUPDSANDwXwDwIPDVAODw3wAQcPBxAMDwMQDw4wCQ8JAAQPDQHwAgoP",
        "BxABDQ8IMAgRDg8GIAYMAQMPDvAJDA8MDw4B8BAD/wAC8AUCHwGAAgQFCR8MDi8MwAgPCjAFDwpQBw8LAAIfA/ACDg8CMB8AAQIBQAQPDVABAgGw",
        "CA8HMA4PEAkPBxAHDwcQDi8M8AIDDw7wAQEfAeACMAQPDiAFDwsECA8JgAHwAQsPDAEwAQ4PAwQPDgIACA8K8AYIDwpAAQcODw4HUAUPDPAAAQcO",
        "DwwBAAIfYAwPBQAGDwzwAgENCQYDkB9AAi8G8AAHDwcQDA8DEA8OMAIPDgAKDwbwAwoPByADHwIQBQ8MAAcPDRABDg8HAw8OwAMPHn0OLw6NHg8D",
        "sBFgDA8OvQ4E8AUCHwGwAx8QAQIVwAYPDDAFDwpQAR8BCA8J8AMNDwMwHwAK/wIHsAYPCTAODxAHDwgQBw8HEAMBAg4PAvABA/8GAdACDgkgBA8O",
        "IAsvDg8J8AsCDg8KQAgPCQoPBhAEHwjwBQQPDUAHDw4IAWADDw3wAgILDw0CAx9gBg8JAAsPBfACBU8MCgcEATANDwIwBQ8LDwzwAAcPBxAMDwMQ",
        "Dw5ADQ8DHwHwAwoPBzAKDwkAAQ0PCBANDwYACQ8NAQMPDsAD/wwDsAcPCgNABg8N8BMCHwGwAx/wAwUPDTAFDwpgCw8GDg8C8AMLDwQwHwAK/wIH",
        "sAUPCjAODxAGDwkQBw8HQAoPBPABA/8GAdAJHwsBAAMPDjADCS8NA/ALBB8FMAIPDg8OMAUfBPABAgEAAR8CQAUBgAIPDiABAuAJDw0FDw5gAQ8O",
        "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",
        "/w7wAQL/AvAEDm8KcAcPC/AFB38wAQsGEAQPDRADCQLwAAF/AAkFH80ODwbQAw8O8AEBHwHwBw0PBzALDwvwCAH/DAHQAg0PCPAXBh8DBx8HcB8D",
        "AAELHwXgAg4PBCAIDw4CAXAHDwhAEaAFDgMgDA8DkAoPBSABDw7gCg8HAAEHMAsPBQAIAzAfAhADDw7wAAodbA0ffB0J4AIBkAcPCRABCh8FUAEC",
        "8AECH94f8AQODwMgBQ8KEAFABw8LUBHABg8OPB8wBg8NEAQPDRAKDwvwAAEPDjAODwf/AwbQAw8O8AEBHwHwBwYEQAECERLwBgHwCgLwAAIf/AUN",
        "DgPQCB8GEAYfBVABHwMBDQ8OBPABBg8NIAENBwQPjg9eDwWgCw8LIAwPA0ARIAoPBSABDw7gCg8HYAkPB2AODwQQAw8O8AoEDw3wFgcPCTAHHwbw",
        "CAIfAbADH/AEDQ8DIAUPChAOHy4vTh8HwAYPCTAfMAsPBhAEDw0QAQ4PBuABDw4wDg8BCw8OAkADDw4CMAECAdADDw7wAQEfAfAHCA4KYAUPDvAN",
        "AgMCYAES8AkH/wgD0AUOBzAJCGABGQMACAwC8AMMDwdAA/8CBaACDg8EEAwPA0AJvw7gCg8HYAgPCWAMDwYQAw8O8AoEDw3wFgcPCUAFHwjwBwIf",
        "AbADH/AEDQ8DIAUPChAO7wfABg8JMB8gAw8OARAEDw0gBQ8OAdABHzAODxALDwwBQAgPC/AFAw8O8AEBHwHwBwgPCmAEDw3wDQkPCWAFDw3wCg0P",
        "B/AEAgHgAjACFmACFPAIBA8OATABAgFgCA8HMAECAbAHDwsQDA8DIAIBCR4dHw49Dg/gCg8HYAcNCGAXAxADDw7QAQIBgAQPDZABAgHwACFQBw8J",
        "QAEGHwjwBgIfAbADH/AEDQ8DIAUPChABQAYPDFARwAYPCTAfIAsPCSAEDw0wCw8H4B8wDg8gCg8KUA0PBfAEBP8GAuACAVAHDwpgBA8NYAEC8AQI",
        "DwlgBA8M8AoHDwsECghgAwoJ8A0DDw5gBg8L8AkLDwjQCQ8HIAYNA8ABDp8EQAoPBUAB4AoPB/AGAw8O0AP/CgPwAAf/AQoEHwjwBQIfAbADH/AE",
        "Dg8DIAUPCnAGDwzwBQYPCTAfEAQPDgIgBA8NMAMPDgHAAR8wDg8gAQ4PBUAFDw0B8AMF/wYD4P8OsAIBUAgPCWAEDwxgAQLwAQEDAAUPDGAEDw3w",
        "BQIBUAMPDmAFDwtgAQLwAAQPDgHACQ8HEAMODwXQCB9tDgRACg8F8AUKDwfwBgMPDtADDh08DR8NPA4PDkwdDgPwAAcPDl0ODw49Dg8KAAUfB+Ah",
        "EAIfAbADHyABEtAODwMgBQ8KcAYPDPAFBg8JMB8QDA8IMAQPDUALDwjAAR8wDg8wBQ8OXB8H8AMBAgFAAx8CgAECAeD/DqAD/w0OsAMBUAQPDGAD",
        "Dw1gAQMBoP8NDvABDA8JwAkPBwACDQ8I4AIPDgHACg8F8AUKH/4HDw7wBggPDEACDg8E8AgBcAcPCVABEAcfBdAJ/wwL0A4PPh8KcAcPDPAFBg8J",
        "MB8BBA8OATAEDw1ABQ8OAbABHzAODwEwCo8G8AwLDwnwCwJgBw8KYAMPDXACoAMPHk0ODw5tDh9NHg8OsP8OA6Afbh9+H24PDvABBh8CsAoPBwIN",
        "DwnwAQwPBcALDwXwBQv/C/AFBR8DUAUPDgLwEAgPCpALDw4BwAn/DAvQfwtwBw8N8AUHfwEAAgRABA8NUAgDwAF/ATABHwJAAfANBR8B8BIIDwpg",
        "BA8O8AUBYAgPCWAEDwxwAbAODVwNDw5sDR9sDQ4DoAFgAg8OYAUPC3AB8AEBDgkCsAsPCAAHCPACBw8KwAwPBvAFAgHwCAEC8AQCDg8HcAsPC/AQ",
        "CA8KkAIMA9AR8AoBAtACAUABAnAIDw3wBQgOXQ4CcAUPDfAFAh9ODAFACQ8J8BMBHwbwEgkPC2AFH/ANCA8JYAUPDfANBA8MYAMPDfANAw8OYAYP",
        "C/ALAdADBALwBQQPDMAKDAbwNQEICoADCQPwEAgNCvBIAhTwFwYPDvAGAcAEDAfwFAsOCPASBQgGYAMY8A0IDQlgBQ0M8A0FDw1gBA8O8A0DG2AF",
        "CwnwMgEC8P/wOQHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8BQFBwbwFQIDAvD/8AYT",
        "AfAOARJgAgQDgAIEA/B8BgQB8AEh8A8IDwzwFQoPCRAhIBEDHg0I0BTwCAQJArAFB/AmAg0eDw4MB/AFBQ0eCwPwFQQHBPAaAh8DQAYKBoAGCgbw",
        "AQIfAkAfA0AIHQ4NCQHwAgUPDhACBCAFDwyABw8L8AcLDg8OCwTwTQIZ0AQvDAcCkAUMDl8OCwTwCggPC/AVCQ8IEAcPCxAEDw0HPwOwAQ0PDgkD",
        "8AIDCQ4fC6ADDg8NBcADCw5PDg0KAvAIARAGbwTwBAk/CjADDu0ODwPACA8JIAIOHw0HUAwOHw4NCPAFHwJACA8JgAkPCPABAR8BQA4PAkANTwjw",
        "AgQPDAAEDgwgBB+MDQ8J0AMNB1AOPw4BgAILAfARBwwOLw4MCAHwEwMKLwLACAsOPwsDYAK/A/AJBw8K8BUIDwgQBg8KEAMPDBEADQ8EsAYOPwsE",
        "0AMLTwwCkAMKLwiwC58N8AcCDgUAEgEQAQ0PB/AEAgEABQ8MMAL/AgPABw8IIAUOHR8BMAIvDi8D8AQODwFAB88H8AIfUA4PATABBQMCAQcPC/AC",
        "Aw8MAAIfBBADzwnAAQ0fDQQwAxEDHwNwBQ4PCsAICgYD4ASPCrALCQUC8AABBw0vDQcB8AACBgsvB1AFDw4EATABAwwPCfAJBw8K8AoGAYAIDwcQ",
        "BQ8JEAMPDCALDwTQBAgNLwoBkAEJLw0IBOADDB8LASAaBDANDwYBIAECBx8E8AUBDA8OAVAKDwfwBwMPDDABDw7gAdAHDwhgDQ8CMAEDASANDwXw",
        "BA4PAUAHDw6MDg8H8AIfUA4PAYAEDwvwAgMPDBALDwoQAw8MgAcPCdACCA4fCQFQDg8DUAEKHw4FwAwvDgsHA6AGDwwBIAEHHwGQAT8OCgYCgAIH",
        "DD8LBfAGAgkfCUAFDwxwBg8MsAIBoAcPCrABAqADHwwHAlAIDwcQBQ8JEAMPDCALDwTwAQQLHw4DcAMNHw0G8AQIHw0BAAcvDQYQDg8CYAwPB/AF",
        "Cx8EYAoPB/AHAw8MMAEPDmAMDwPwBAcPCGAMDwKQDA8F0ARADg8BQAYPCYAJDwfwAh9QDg8BgAQPC/ACAw8LEAUPDhADDwyABw8J8AACCh8MAUAO",
        "DwNABw4fCgHQCgwOTw4KBXAGDwlQCw8FkAIJCw1PDQkEIAUKDT8MBwLwCgUfBjAFDwxwBA8OoAL/DgKQBg4/DAcBIAgPBxAFDwkQAw8MIAsPBPAD",
        "BQ0PDgJQAw4PDgfwBwUfDAACBgsvDQYODwJgCg8J8AMBCx8FcAoPB/AHAw8MMAEPDmALDwLwBAcPCGAMDwIgEUAMDwXABA8IMA4PAUAGDwmACQ8H",
        "wAUEIB9QDg8BgAQPC9AHIAMPCyAODwQAAw8MgAcPCfACBQ4PDQEwDg8DIAUNHw0E8AMBBQgLDh8McAYPCVAIDwfQAQQICw4vARAILwsHAvAOBw8N",
        "MAUPDHADH6ACDw6tDg8OzQ8CsAMHCz8KBQAIDwcQBQ8JEAMPDCALDwTwBAEMDw0CMAIODw0C8AkEHwogAgcOPwJgCA8K8AICDR8FgAoPB/AHAw8M",
        "MAEPDmALDwLwBAcPDWsODwIQAh8CMAwPBcAGHwUgDg8BQAYPCYAJDwewAg4NIB9QDs8LwAcPBhADDwsgCg8HAAMPDIAHDwnwAwMNDwwBIA4PAxAH",
        "Hw4H8AoECQtwBg8JUAcPCfADBAkNAhABCAQB8BEBDg8DIAUPDHACBgHwCQcPCvAOAQ4/AggPBxAFDwkQAw8MIAsPBPAFAQsPDSABDQ8MAfALBR8G",
        "MAEHDh8JAVAHDgjwAgIeBJAKDwfwBwMPDDABDw4QDg8BEAsPAgYfDQPgB68CEAEfATAMDwXQCA8OARAODwFABg8JgAkPB7ABDQ8HEB9QDg8LigwP",
        "C8AHDw4BAAMPCyAGDwoAAw8MgAcPCfAEAx4EIA4PAxABDAgBMAHwEQYPCVAGDgbwEwUMAfAJDA8GIAUPDPAUBw8K8A8LDwMGDAIIDwcQBQ8JEAMP",
        "DCALDwTwBgEODwYQCg8MAfANCA8OAUABDh8NA0ACAfAEEqAKDwfwAwMgAw8MMAEPDhAODyALDwIGCw0PCeAHDwhgDA8CIB9ADA8F4AoPChAODwEA",
        "AQ0EAAYPDowODwfABA8OAQAfUA4PAYAEDwvQCw8IAAMPCyADDwwAA88J8AUDATAODwOQCwnwEAYPCVACAfASAgsfCvADCg8+H04fXg3wAwENDGsN",
        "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",
        "BBnQAw8MMA0PCgAJHwQACQ8KIAoPC/AAAXALDwhQCA8KcAGw/w0LsAIBYBEA/AAIsAEMDw4CMAkPCRAEHwQwAh8C8AABDQ8MATAGDwsQAQkNAUAK",
        "DwbwAAELDQJAAQ4KAQAJDgpQBwgC8AECBhAEDw0QBBABgAJQArACCEAFDw4DYAENDwYAAwcB4AUfAxABFAIPDgEAAQkHQAIPDPADBA8HAB8ACQ8C",
        "AAHvBNAIDwUDDwsADgwAAg8MAAkLKh9KCwTQvQ4PDr0O4AcPCTAJA3AGDwnwBgsPBiAFDgcQCA8OBg8OASABDQ8H8AcCHwJQAR8D8AQCAVACHwJQ",
        "Bw8MYAECoAGfBAAO7wnAAQwPDCABDg8CIAkPDTAIDwrwAgINDwowDA8DIAsPCTADDwzwAQINDw0CMAUPDCADCwEwAQ4PA/AAAw4PBgABEgAEDwwg",
        "BApAAQ4MAvAAAQ0PCjAHDAYOCgABCgsgBQ4JAQ0PBvAACg8OATAGDwoQBR8DMAgPCPADCA8DAB8ABQ8HAAELCjkNDws5CgsD0AsPAQMPCwAJDxIP",
        "DVAPDvARBg8L8AwBDg8CwAYPCWAB0AQPDTABMAkvB0AEHwLwBggPC3AJDwrwDAcPDGABDg8E8AMBDj0PLQ4EAA4PAzAODwIwCA8I0AIODwcQBg8L",
        "QA0PBxABDg8C8AMCDg8GEAUPCjABDQ8FIAsPBPACAQwPDDAMDwUQAQ0PCzAIDwrwAgkfBTAKDwcQAg4PCTAIDwzwAgMNDwlACw8GAAINDwlACQ8K",
        "8AILDwowDA8DIAgPDSABHgLwAwwOEB8AAQ8LcAsPBPAEAQ8MAAMPCwAFDwYCDw1QF/ARBg8L8A0IDwlABh9OL14fBNANDwWADA8NYAoPC/AGDg8E",
        "cAMfAvALDA8GcAgPCvAIAg8LQA4PAzAODwIwCA8I4AUfHQ4PDh0eCAUfHQ4fTQ4PA8AFHx0ODw4tDgkEHy0fXQ4EsAENDwgQBA8MMAMODwgQAh4C",
        "8AMJDw4CEAIPDTAEHwUQAQ4PA/ADAg4PBiAIDwgQAQMODwUgBQ8MASABAsABDg8GEAQPCyARDA8HEAgPCEABArACDwoQHxANDnALDwTwBAUPCAAD",
        "DwsAAg8KAx/tDgOgAQIBkAYPC6Ah4AIfAjAG/wIE0AYPDIABDg9sDR8F4AcNPB+cHw0sDQjwABEgAw8OAXADHwIgEfACCg8IQA4PAzAODwIwCA8I",
        "8AAKnwgADM8D0AqfCQAJzwTAAw4PHQ4PDj0KBB8cDQ8OPB0O0AsPDhwNDw48CQYPDhwNH1wNAcADrxXfAsAErwgDzw2wCA8FEB8QCg8CCQxLDg8M",
        "WwwHsAoPAwADDwsQDg0D/wIDoAX/DAfwAAsPCDARUAYPCWACAdABDg8EgAefDQHgB/8ICPAACv8IB/ABAw8OAUAODwMwDg8CMAgPCfAAAh8DUBEA",
        "Bg8NkAHgAh8DUAECAAIfAXABAgHQB58KAAfP0AEOnwoADM8B0AgfXA0OBQAKDw6MDQ4C0AoPDmwNCAAKDw6MDQywCw8BEB8QCA8EC/8ACLAJDRAD",
        "DwwQCwoRUAIfA0ABAgGgBQ8ejQ4fnR4PB/AABQ8OAaAGDwnwCAoPC5ANDwZQEfAAEYAFDw4BgBHwAAkNHGsMHw1rHA0G8AEMDwdQHwMwDg8CMAkP",
        "CfABCg8LkA4PBPAKCg8KkAsPB/AKDQ8GUAECAAEODwZwAQLgBA8OAVARAAMfAYAC4AENDwWABB8B8AkCHwKABA8OAfAHAiAfEBMAAgFACw8EUBHw",
        "AAQPDLAKDwrwEQYPC8AB8AABDg8GoAcPCvAIBR8CgAYPDfASAQ4PBvAXBw8NAfALAg0MYBUBMB8DMAMFA/ABBB8DgAoPCfAKBB8CgAYPDfAKBw8O",
        "AYAHDw3wCgwPCJAMDwfwCgcPDZAMDwjwCgsPCZANDwbwCgEfAaAMDwTwCAQPDKAEDw4C8BEIDwzwDwoPCKAIDwvwCR4FgAEODwXwEQUOC/AXBB8E",
        "8A0BAsABHATwCQsHAoAFCQTwCwwJAoABCgbwCgELBwGAAQ4KAvAJBg4JkAcOCfAKAQ0JAYAGDgjwCgUOCZAHDQfwCgIeAqALDQXwCAUNDKAFDQbw",
        "EggODPAPAwKwBAYF8AkEAaAHBgHwEgIB8BgW8MQB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8JwBEwHw5gECAVAKCwUB8BUBA/BJBwsEcAQHAuADHwMQAgsBgAIeBvAJCA4vDgnwDwwNBaACHgPwCA0PCBAFCwYB8BADHwIAEfACAfAA",
        "AxnwPgIYAvBMCAsGkAQb4AgPCkAELw4JAvAKARsBMAQMDQFQBAoIAz8NBfAFAQIB8AEBErACBAMwAQgGAwEwCg8GAwFQCQ8I4AIfAQABDg8KkB8E",
        "8AECDQVADF8FgAEMBfACDQ8EoAIfA/AIDA8GAAENLwoC8A4CHwEACC/eLwLgBQ8NEAFABgsOLw4NCgTwARIB8AgBE8ADHwLgAw4vDg0G0AMR8AkB",
        "AgHwCAoPCJAFDw3gBw8KQAEFCQ4vCQHwCR8CMAMfB1AGDwsGTw7QAR0wA/8FC7AGDwowBj8NCwgFDg8JHw0LCAUCAA0PA+ABHwEQCB8FgB8E8AEN",
        "HwgwBQMCEQwPB3ABCx8C8AENDwOgAR8C8AgLDwYAAQYLPwoC8AwCHxAI/wQC4AMPDAAGDgQgAS89LwMQAQ0GoAr/DAzAAh8B4AZvArAC/w4C8AgJ",
        "H54fDOAGDwqABQwfDgbwCA4PAkAHDw5QBQ8KEgEAAg4PAdAfMAMPDk0ODw4dDg8OTQ4LsAUPCjAFHx5PDQtvDg8N8AEfMAsPDYAODwPwAQIMHwlw",
        "CQ8IcAsfCPACDA8DsB8C8AgLDwYwAQYNHw4H8AsBHxARcB8CUAEC8AADDwwACA8NARADDw4BQAkPBxAHDw2gCv8MDMABHwHgAgMBEAENDwOwAv8O",
        "AqACsAjfDOAGDw48DQdABA0fCvAHDg8CMBEODwVABA8KQA4PAdAODzABYAoPBRAKDwXwAwQPCjABBA8OEQQHDA8JAQwPBwMGCAsODwjwAR8wAx8G",
        "cA4PA/ADCR8JYAkPCFABCx8H8AMMDwOwHwHwCAsPBmAGDR8MAvAJAR+wHwLwCAMPDBAMDwgQAw8NUAQPCgABDg8GoBGgAx8BoAEC0B8BAAYOCAGw",
        "AgQQDA8EsAEEA9ILDwyCAwQBkAEPDQkEgAgPCJAFDwzgBm8IYAcfDAHwBQ5vAggPCUAEDwpADg8B0A5fAlAKDwUQCg8F8AMEXw0ACQ8JIAoPBAAD",
        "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",
        "DwRQDg8D4AUPCwPwCQEGwAIPDAAMDwMAAQ4KBA8MQB8BMAcPC8ADDwwACg8GAAUPDAABQAQPDhAGDw4B4AYPCQEfAAENDgNgHwJgAcAGDwgDDwwQ",
        "CgEJ/wDwAQMP/gMfBvANH/ASHwZwBR8B8AUBHxACDwwgCA8IkAUPDLAKDw0FDwkgBw8HAQsFQAQPDSANDwiwAg4PBg0PASANDwEABQ8KMAQPCkAO",
        "DwGgDA8IDQ4gDA8BAAQPDBAKDwUQCg8FAAEPDrACHwYPCRABDwwFHxwOHwgBCw8IAgQGDA8H8AAKDw4fBA4PCiALDwVQDg8D4AovB/AHAwwPBsAJ",
        "DwQLDwMACg8JBA8MQB8BMAcPC9ALDwQKDwUBDQ8FDAlAAw8NIA4PB/AADA8CHwAKDwwGD14fbg8H0A0OAw8MAAcPCRHADg/wAgHwBCHwDA4PAfAQ",
        "BB8CcAEfBvAFAw8NIA4PARAJ3wywAQ4PCQ8JIAcPBwoPDEAEDw0gCA8KAAgBkAYPHQ8BIA0PAQAFDw5NDw5NHwGgAj4gDA8BAAgPCBAKDwUQCg8F",
        "EA0PA7AIDw0PCRABDwwACA8HEAQPDhEeARAFDw3wAQpPBzAKDwZQDg8D8AAEDR8LAvAEBy8MwAIPCQsPAwYPDQEEDwxAHwEwBw8L0AMPCgkPBQoP",
        "CAcPDgEwAw8NIAgPCQAMA8AFDwYfBQ8OAgb/AQfQBg8GDwwCHgLgDg/gAg0HAfAFBQ4E8AIGCmkOD3kH8AgJDw2QCw8K8AUGDwogCw8EEAoPPi9O",
        "Dw3ABg8ODwkgBw8HAx8DMAQPDSADBAADDw0BkAsvASANDwEABf8AAbAHHw4gDA8BAAwPAxAKDwUQCg8FEAkPB7ABDR8JEAEPDAABHgEQDQ8GAAgP",
        "ByANDwXwAQofDgRACQ8HUA4PA/ACBx8NAxARgBEQAQofDgcB0AoOCw8GHgMABA8MQB8BMAcPC+ALDgkPCg8MAAEODwcwAw8NIAMFAAUfAcANCw4P",
        "Dg8FABHQAQIB4A4KDxwPBvAADg/QAQwfDgbwAwcfDQHwAQj/AgvwCA0PCJAGHwHwBAkPByAHDwhwCg8H8AULHwkgBw8HAAsPCTAEDw1QCQ8NoAIv",
        "ASANDwEABQ8LMAQPCkAODwHADQ8OIAwPEQ8OIAoPBRAKDwUQBg8MwAQfCRABDwwQBg8IEAcPBwABHgEQBw8L8AILDwpQCQ8IUA4PAxABAgHQAw0P",
        "DgQACK8JAAEMHwgB8AAEDw0PDg8FEAQPDEAfATAHDwvgAw8NHw0BEAcPDDADDw1QCw8L0AcPDh8H8BQIDi8KEAEOHawf4AMJLwsB8AAJHwwC8AII",
        "DwjQBQ8L8AcDHwSQAh8F8AQMDwQgBQ8LcAoPB/AFA38IAAUPDjAEDw1AAQ4PB7AIfwEABA8LMAQPCkAODwHABm8BBg8JIAoPBRAKDwUQAh8BwAtf",
        "DBABHgEAAgMgCQ8GEAIJAfACAg4PBUAI7wPgAQkfBQgPjg8JAg0PDQPwAw0vBiAEDwxAHwEwBw8L8AAMHw4DIAIfAiADDw1AAx8E0AIvCvAVAy8M",
        "ARAB/wDwAQIJHw4EwAELHwoB8AMIDwjQBQ8L8AcIDw6wDQ8J8AQfASACDw5wCg8H8AYLDw5NCBAODwQgBA8NQAYPDgGwAh9NDgIABA8LMAQPCkAO",
        "DwHAAQ4PDRwdAgkPBSAKDwUQCg8FIB0DwAUfLA0MIAgPB1ADDw3wCAQPDgEwCO8D4AELLwegAw0PCwHwBAkfBzAEDwxAHwEwBw8L8AAHHwZADA8G",
        "IAMPDUAJDwzwAAwfQAYOzQ4D8AEODw4CMAIBsA4P8AMEDR8FoAMNHwfwBQgPCNAFDwvwBw0PCrAKDw7wAwQPDUAODwJgCg8H8AYFDw5wCg8IIAQP",
        "DUALDwjQCg8HQAILBg8LMAQPCkAODwLQCQ8GUAMBIAoPBRAKDwUgAvAADg8BYAIPDmAMDwXwCAkPCjAIDwmgAQIB0AIMDwoGHwWAAg4PCvABAQIB",
        "EAQfAxABAgQPDEAfATAHDwuwAiACHwUQEQAIDwkgAw8NMAEODwSgESAIHyABAAXvAsACARAKDwwQEeAOD/AFCh8FgAcfDQTwAwcNCAr/AgwIDgHw",
        "AwIfBbAGHwTwAgcPCkAMDwVgCg8H8AcNDwVgBQ8LIAQPDTADHwHQBQ8MMAENDw4PDk0PDk0fAtAEDwqgCg8FEAoPBfAECg8GcA0PBVAHDwvwCAIf",
        "AyAHDwnwCQYBAg4PCBAFHwRgAQ0fA/ABBa8LBA8MQB8BMAcPC6ABrwUABQ8NIAMPDTAHDwywBa8CBA8MoB8CwJ8EAAECAaAOD+AMDgUwCB8EUAEL",
        "HwoBEAEaAcABDT8OCcgJDi8G8AQCBwGwBA0HAvACBAgFQAsPBmAKDwfwBwcPCmACHyAEDw0wCg8J8AAODwIwAg7/AQPgHqAKDwUQCg8F8AQGDwpw",
        "CA8LUAIfAvAICA8KIAcPCfAIBg8NAwUEMAoPDgJQCw8ODw4C8AAFDj0fPQsEDwxAHwEwBw8LoAEOPQ4PDh0OBQABHwEQAw8NIAEODwSwBQ49Hy0O",
        "AgQPDKAfAsAPPR8dDgQBBO/gDQ8FQAkPDgFADQ8OBTACHwHgAwcNHw0EoAUNHwwDEfAwAwFwCg8HUAECAdACDw4BYA4PAxAEDw0gAg8OAfAACg8G",
        "QAIODwdAAw8OASABAgHgCg8EIAEPDj0ODw4dDg9NDg8BwAEPDnADDw1gDA4F8AACAVABDg8DEAcPCfAIAw0PDgQwCQ8ODwxABg8NAQkPDQHwBQwP",
        "AzAE/wAM8AELDwZQDg8DEAMPDSAHDwrwAgEfQAQPDKAfAvABAw8MIAgLBA0MOwwfDRscDQHQDA8FUAoGAUADCQFAAh/QHgMQBQwfCXAGDR8MBQAD",
        "Dw7QBAPyCBPAAgGAEVAKnwbgDA8EYAsPBRAEDw0gCg8H8AEGDwpQBQ8OAkAJDwnwBQYPByAB/wQB0A0PAiACASAEcAIBIAECsA6fCxAHDwnwCQEK",
        "HwQAAwwPDAIMDwcgAQ4PAxAKDwzwBQwPAzAFHk0fDk0OC/ABCw8GUAwPBRADDw0QAR4C8AIBH0AEDwygHwLwAQMPDBACDg8MAVAKDwrwBAsPBfAG",
        "Ah/QDg8DMAYODwwBMAUOHwwFIAMPDdAM/woMwA2vCVAKH14fBuAIDwhgCQ8HEAQPDRADDw3wAgIPDWAJDwtAAQ4PAvAEBA8KMAMBIAIDMAUPDDAB",
        "A+AKDwUgC/8EAqAuXR4FEAgPCvALCQ8OAwcPBxACDw4CEAgPCTAMDwrwBAwPA7AfAfAICw8GUAoPCBADDw0QCA8H8AMBH0AEDwygHwLwAQMPDCAC",
        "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",
        "HwRAAggvCQEQBQ4fDggC8AQEDwwwBg8HMAsPAzAMDwPwAgQPCzAHDwYwDA8BMAwPBPAECg8HQAcfnh8J0A4PAyAEDwyADQ8EQAEf8AIE/wMN8AEH",
        "Dw4tDg8J4AkPCNANDwmQDQ8EgAwPBfAECB8BcB8C8AcCDw5wH3AHDwnwAQ0PB2AFDg8KQAUfDAPwAwgPDPACCw8I8AICHwHwAR8E8AwDDw3wCwoP",
        "CmACCR8NBAkfDgcB8AYEDwwwBg8HMAsPAzAMDwPwAgQPCzAHDwYwDA8BMAwPBPAECg8HQAcPC5AIDwnQDm8MgA0PBFAODwLwAQQPDuAFDw3wAQdv",
        "CeAFDwzQCA8NkA0PBIAMDwXwBQ0PB3AfAvAHAg8OcB9wBw8J8AEFDw1wBA4PByADHwrwBQcPDPACCw8I8AICHwHwAR8E8AICAXADDw2AAQLwAAUP",
        "DoAEDT8JAfAIBA8MMAYPBzALDwMwDA8D8AIEDwswBw8GMAwPATAMDwTwBAoPB0AHDwuQCA8J0A4PDSwNDwyADQ8EUAwPBPABBA8O4AUPDfABBw8I",
        "IAcPCeACDw7QAx8CgA0PBIAMDwXwBQgPDHAfAvAHAg8OcB9wBw8J8AIODwRwBh8CAAENDwvwBgcPDPACCw8I8AICHwHwAR8E8AIJ/wYL8AABHwSA",
        "BC8K8AoEDwwwBg8HMAsPAzAMDwPwAgQPCzAHDwYwDA8BMAwPBPAECg8HQAcPC5AIDwnQDg8CIAMPDIANDwRQCwgB8AEEDw7gBQ8N8AEHDwggBw8J",
        "AAIRYBECEB8C0A4PBoANDwSADA8F8AUEDw5wHwJQAgPgAv8GCfACCg8IgAsPCAAIDwvwBwcPDPACCw8I8AICHwHwAR8E8AIJDo0fjQ4L8AELDwdw",
        "Aw4PDR8J8AkEDwwwBg8HMAsPAzAMDwPwAgUPCzAHDwYwDA8BMAwPBPAECg8HQAcPC5AIDwnQDg8CIAMPDIANDwRQAbABDQQwBA8O4AUPDfABBw8I",
        "IAcPCQG/DRAMDwXQDA8IgA0PBIAMDwWwAQ8MCQYCIAIfcB8CEAIHCg4PDuACH3ofegwPCfACBg8LgAIPDgMfAvAHBw8M8AILDwjwAgIfAfABHwTw",
        "DAMPDfAMCA8KYAIODwoABh8J8AgFDw48DQ8OPA4PDTwfA/ACBQ8OPA0PDTwOD0wODwTgCjAKDwdABw8LkAgPCdAODwIgAw8MgA0PBPADCx8FIAQP",
        "DuAFDw3wAQcPCCAHDwkBvw0QCw8G0AkPCoANDwSADA8FsAhPDQgDAR8BUAEfBQgMTw4F0AIPDnAfcAcPCdADARADDw6QCw8ODwjwCAcPDPACCw8I",
        "8AICHwHwAR8E8AwDDw3wDAUPDVABDQ8KIAUfB/AHBv8GBfACBv8GBdAHDwcgCg8HQAcPC5AIDwnQDg8CIAMPDBARQA0PBBBBsAUvBhAEDw7gBQ8N",
        "8AEHDwggBw8JAAIBgAECEAkPCNAIDwuADQ8EgAwPBbABAwYIDA4vDR8CUAFfCwcEAvAAAg8OcB9wBw8J0AwOBwABHwEAAWAGHw0BcAHgBw8M8AIL",
        "DwjwAgIfAfABHwTwDAMPDfAMAx8BQAsPDAEwBx8F8AYR8AQR8AIR8AQR0AcPDgEQCg8HQAcPC5AIDwnQDg8CIAMPDBAK7wnAAw4fBQAEDw7gBQ8N",
        "0AILAAcPCCAHDwnwAAcPCtAG/wkF8AIECQ4vCQEwBA0fDgkE8AUCDw5wH3AHDwnAAg0fDQQNDwMEH24vbi8D0AcPDPACCw8I8AIC/wYE8AACDx59",
        "Dh+NHg8D4AEfAjAGDw4CUAoPDgLwAggODAoIBgQBwAEFCQweCgHwJwoPCRAKDwdAB98J0A4PAiADDwwQCQ8OPR8NPA4PCdACDB8DBA8O4AUPDdAL",
        "DwYHDwggBw8J8AAGDwvQBf8JBfAFAwsfDgYAAQkfDAXwCAIfex97DQ8J4AQLPwUE/wYD0AcPDPACCw8I8AIC/wYE8AAC/woD8AAODwMgAQ4PBmAB",
        "DQ8M8AEBDm8NCwcDYAIJDl8I8AIEDPsADAXwAQEODwMACg8HEAEQBx+eHwnQDm8MEAkPBzANDwQwCQ8I4AEMDw0FDw7gBQ8N0AYPDQcPCCAHDwnw",
        "AAUPDdAEH4ANDwSADA8F8AcDCx8KDQ8NBfAKA/8GCvABBAwfBhFwDQ8EcAECAdAH/wYI8AICHwHwAR8E8AECAfAGAQIB8AANDwUgCQ8LgAQfBvAB",
        "AQIDBAYICw0/DgoFAQABCS8LBwMBAx8B8AEF/wIF8AIGDwoACg8HEAoLAQcPC5AIDwnQDg88DQ8MEAkPBzANDwQwCQ8I8AACDg8NDw7gBQ8N4AsP",
        "DA8IIAcPCRABwAMPDtADHwFwDQ8EgAwPBfAJBy8JAfALEYABkBHwAwoPBwACDAJQCw8F8AkH/wYI8AICHwHwAR8E8CwMDwYQAh8DkAoPDgHwCAEE",
        "Bws/Cg4PDggCQAsPBfABBA8L0AoPBfADDQ8BCg8HAAMfAwcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCPABBC8O4AUPDuACLwggBw8JAAH/AdAC",
        "HwFwDQ8EgAwPBfAAAhFgBA4PBXABAvABA5ABDQnwDgkPCAAMDwxQCg8G8AkHDwzxAgwPCPACAh8B8AEfBPADEfADAfADCx8eL64vCPAMAQUJDi8I",
        "AVAIDgXwAQQPC9AKDwXwAwUPBwkPBwALDwgABw8LkAgPCdAODwIgAw8MEAkPBzANDwQwCQ8I8AIG/wXwAAgfCCAHDwkQDf8AAsACHwFwDQ8EgAwP",
        "BfAADv8HAuACDw0IBGAIHwwCIAsNDg8OCgHwAggPCAADDg8HQAoPB/AJBw8M8AILDwjwAgIfAfABHwTwAgH/BgLwAgr/BA4C8A4EHwwfDgdAAwLw",
        "AgQPC9AKDwXwBA4MCQ8HBg8MEAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCPADCv8E8AABfwkQCw8HYAYPDRABAgHAAR8BcA0PBIAMDwXwAA4P",
        "DHsPDosfAeAFPw4JBCATBg4PDQEAAh8dHwvgGAEIDwkQBh8CMAkPB/AJBw8M8AILDwjwAgIfAfABHwTwAx8M+wAMHwHwAgoPCHAJDwhQEfAOAQ4P",
        "CQACCR8NBfAHBf8CBfAECA8KDwkeAhAHDwuQCA8J0A4PAiADDwwQCQ8HMA0PBDAJDwjwAwIfBvAAAvABCm8JEAkPCWAEH/ACAR8CcA0PBIAMDwXw",
        "AA0PA2ACDw1wAR8B8AANDwoMLw4JBAsPBQMNDwwAAQMgBB8B0A0PAwgPCSALDwkwCQ8IcAHwAAcPDPACCw8I8AICHwHwAR8E8AMfAvAAAR8B8AIJ",
        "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",
        "IAsvDAbwDwENHwbwDgsPCPAEAfAQHwXwOiOCIwLwXAIIC/AbBA0L8BYLDAjwQQkLCPAYCQwI8BMCCwwDIAYLBwPwEgIeBPAOCw4I8CUWA/DmAfDp",
        "AwHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8GIB8AMB8BgB8IYD8CER8EAFBPARBAUC",
        "8DgEMAQIBQHwAAMHBtAH8AACHwjwBAoDQAsOCKAEHwLwAQIICx0LAwACDQHAAjAMA7AECg0eCwIQBAUCAdAIDATwBQQMC8AECwrwBAMF8CMHCwrw",
        "DwUPDgkD8B0HDw3wDAIG8CEKDw4C8BAMDwaQBh0ODQnAAQfwBANAAgWwCA8KARAMLwwIA4ADBwsvDgGwCg8I4AEfBvADCg8JQAoPCKADHwHwAQZP",
        "DgEMDwjACg0EAAQPDQGgCk8OEAsvDgwKCAYEAmANDwegAwsNDg8NBiADDw7ABQ8M8AMBDQ8LAqAJDi8OCwTwDgkPDfAOAQ0/DAXwGwYPC/ALBA0P",
        "CWACFCABCw4fDQfwDAINDwwB8A8LDwWQCk8GoAEMDwSAAwoFAVAODQMgCw4DoAkfDBEFCAoOLw0HASABBgw/DgsJA6ABDB8E4B8G8AMHDw5ACQ8H",
        "oAIf8AIGCAQBAg0PFg8OAUAKDAgEIA4PAwAMDwywCQcDAQMODwUADp8ODAkGAwADHwGgBl8DEAMfzQ4PC/ADBQ4fDgWABW8OAfANCA8M8BADBw0v",
        "DATwGQYPC/ALAgofCwFABQ8OIAYfDQ4fBPAMAg4PC/APCw8FkBMRCQ8JoAENDwyACC8LBwMQBB8CEAQfCLAFDg8MATACBw0fDggECi8OCQUC8AAB",
        "Dg8N4B8F8AMCHwMwCQ8HoAIf8AcHDwoADg8HMAE/DgkGDw4AAh8E8AEJDwkgAQIEBQcJC38ODwuwBQYCAAELDwkQAv8BC/AEAQcvB3AHDwwBEAMO",
        "DwTwDQcPC/ATBAovCwPwDQkDcAUPC3AJAvADBx8JQAMPDSAHDwkQBw8I8A0DDg8J8A4LDwXQBg8KsAQfBXAJXw4KCw8MIAwPDgHAAw4PC2ADCT8O",
        "CQTwBQUfBdAfBfAECw8HMAkPB6ACH/AHBA8NAAcPDEAKDw0MPwkACA8M8AIFDwyAAw8NAgQHCQwvBfABBQ8MEAIPDkAGDwlABQ8LwARwAwwfB2AH",
        "DwswCQ8HkAQIAfAABw8L8AQDDQcBwAIJLwfwBAFQCh8GYAUPC1ABCw8LoANwBx8EMAMPDSAHDwgQAw8L8A4EHwfwAhGACw8FEAYDYAcIAQYPCsAL",
        "DwtwAR8HBgoOPwYQBB8H4AMODwlQAgs/DALwBwsPDdAfBfAEBw8LMAkPB6ACH/AHAh8AAR8BMAUPCwACBw4PBAANDwbwAgMPDYADDw1ABQ8O8AIC",
        "HxACDw5ABg8JQAUPC7ABDw4IAmALHwVQBw8LMAcPCZAIHwoD0AcPC/AECC8KBMADDB8LAfACDQoCMAUOHwlQBQ8LQAEMHwwBgAEODARgCg8NMAMP",
        "DSAHDwgQAg8M8A8GHwXwAQUOCAJgCw8FAAMfDgsIBQEAAR4BBg8KwAQfAXANDwQgAwofARAKDw3wAQQfBTAGDg8MBAMMDw4E8AYEHwPAHwXwBAMP",
        "DTAJDwegAh/wCB8BAAwPBDAEDwsQAg8OAAMfAfACAh+AAw8NQAwPB/ADHwEAAg8OQAYPCUAFDwuwBT8LBVALDw4BQAcPCzAGDwqQCA4vDAWwBw8L",
        "8AQECQ0vDAbABh8OBPAAAy8KAiABCh8KQAUPCzABDB8JoAQvDAVAAQ4PAyADDw0gBw8IEAEPDfAQCA8OA/AACS8MBgEwCw8FAARvDQsPBwAGDwrQ",
        "DQ8HcA0PBDAKDwoQAR8G8AIHDw0BAAEKDw4GMAcfBvAGDQ8HwB8F8AQBHwEgCQ8HAhFwAh9AEfABDg8CAAkPBzAEDwsQBw8IAAcPCvADAR8BcAMP",
        "DTAEDw4B8AMODwMAAg8OQAYPCUAFDwvAAwcMLw0GMAEODwZABw8LMAUPC7AFCi8NBpAHDwvwBwMKLw0GIAJwAw0fBuABBwwvCQIgBQ4PCwEgBQ8L",
        "MAsfBcAECQ4fDQUwCQ8IIAMPDSAHDwggBgHwEQkPDgLgBAgMLw4IAhALDwUQBg8IAgUIDB8OAQAGDwrQCA8LcA0PBCABHwQQBh8B8AMMDwgCDA8M",
        "AlAFDg8F8AUJDwzAHwXwBQ0PAyAJDwcK/wMIoAJADQ8DAAYPCjAFDwsQDQ8CAAsPBvAEHwFwAw8NMAsPCPAEDg8DAAIPDkAGDwlABQ8L8AACDC8N",
        "BwEQBg8NQAcPCzAECgPQAgwvDQVwBw8L8AgFDw0LHwwABg8KBGABCx8G8AEECx8OByADDg8LIAUPCyAKHwTwAAEILwsCEAMPDSADDw0gBw8I8AMD",
        "Dv0CHw3wAgIIPwoCCw8FIA0OASAJDwYQBg8K0AQfcA0PBCAHDw0gCw8K8AQDHw0PCgFwBB8F8AQFH8AfBfAFDA8EIAkPBwoejR9NDgiQAw4GMA0P",
        "AwAEDwwwBQ8LAAMPDBAODwPACAJAHwJwAw8NIAEMDgHwBA0PBAACDw5ABg8JQAUPC/ABCg8KDB8JIA0PBTAHDwvwBgoPCg0PDnAHDwvwCAUPCwAD",
        "CgwBDC8LA2AKHwXwAg0vDQQQAw4PCBAFDwsQBh8F8AICHw4fCBAfAhADDw0gBw8I8AMD/wUG8AMBHwofBQsPBSAHDwYQAw8MIAYPCuAODwRgDQ8E",
        "IA0PByAODwTwBQovqw4fA/ADAR8DsB8F8AUKDwUgCQ8HIBoDQAIf8AEKHwUgDQ8DAAIPDjAFDwsQAQMAAg8OwAUPDgMwDg8CcAMPDUAB4AcJMA0P",
        "BAACDw5ABg8JQAUPC/ABCg8GAAQLCSAIDwowBw8L8AYKDwUABg1wBw8LcAPgBQ8LIAEQBAovCgJQCh8F8AENDwcMHwYQAw4PBgAFDwsAAg4PBfAD",
        "Ag8OAQgPDBAMDwQQAw8NIAcPCPAEAaABBVAB8AQBDw4AAggECw8FIAIPDBAGDQIgBg8K4AwPB2ANDwQQBQ8OARADDw7wBgP/AAwB8AQODwWwHwbw",
        "BQkPBiAJDwcQBS8KASACH/ACCR8EEA0PAxAfASAFDwtABQ8LwAMNDw4EIA4PAgABUAMPDWABsAIfCwEQDA8EAAL/AQvwAQoPBiABIAQPDjAHDwvw",
        "BgoPBSAWUAcPC2AEDwbQBQ8LcAIKHw4GUAsfBPAADQ8DAAYOByADHgIFDwoADA8H8AQCDw4QAggQCg8FEAMPDSAHDwjgAQsGAbACDA8EcAMIC+AB",
        "Dw4wCw8FMAwPAmAGDwrgCQ8KYA0PBBACCAcgBw8L8AcMDwSwEfAFDP8ABvAFCA8HIAkPByADCR8MARACH/ADCQ8OAQANDwIQDg8CIAUPC0AIDwnQ",
        "AQsPDgMQDg8BAAkfTh9OHwvABQ4PDQEADA8EAAIfTA0PDkwNDwvwAQoPBmABHwIgBw8L8AYKDwUQBR8IQAcPC1ABDg8J0AUPC5ADDB8LATABDg8H",
        "8AANDwMQAgMwBQ8LBQ8KBg8K8AUCDw5QCg8GEAMPDSAHDwjgCC8LBYAEDg8OBUABBwwvBtABDw4wCw8MOw0PDGsMDwrgBg8MYA0PBHALDwfwBwcP",
        "CfATCv8AB/AFBx8uHwdAAgsPDBADHwHwAwoPCgANDwIQDA8DIAUPC0AKDwfwAAkPDQEAHwEACP8ACtACDQ8MAQwPAwACDw5ABg8JQAUPC/ABCg8G",
        "cA0PBCAHDwvwBgoPBRACDB8JMAcPC1ALDwwB0AUPC7AIHwwCMAUE8AENDwOACQ8JDwoODQHwBQIPDlAJDwcQAw8NIAcPCeADBwwvDggCMAEIHwwC",
        "MAMKPwwIA9ABDw4wDP8CC+AEDw5gDQ8EcA4PBPAHAg8N8BMJDwrAEfAFB28HEBEgCg8JAAIYASAB8AAMDwUODwIQCw8FIAUPC0AMDwXwAQkPCwEf",
        "EAgPCDADDw1ABg8K4AEMDwoNDwMAAg8OQAYPCUAFDwvwAQoPBnALDwYgBw8L8AYKDwUgAQofCCAHDwtABw8OAuAFDwtABgFQBA4PDgPwBg0PA4AB",
        "Dh8ODwTwBgIPDlAJDwcQAw8NIAcPCfACAQYMLwoDAAENHwgwBAwvCwYB8AEBDw4wAWAODwFgEeACHwFQDQ8EYAIf8AMHDh0cH7wdDgfwAwcPC/AU",
        "Bg8JMBEQDv8A8AACHh8gCg8FIAUPC0AODwPwAgsPCQ8OEAgPCDADDw1ABg8K8AABDS8CAAIPDkAGDwlABQ8L8AEKDwZwCQ8IIAcPC/AGCg8FQAof",
        "BhAHDwswAx8F8AAFDwswCA8OCAFAAg0PDgPwBQ0PAyARQAYvCWAB4AIPDlAJDwgQBQ8OIAgPCvAFAggOHwkBBQsDIAILHw4HAvAEAQ8OsAsPBPAI",
        "AR8CUA0PBGAEDwzwAAIEAwf/BgcCAwHwAAYPDPAUBg8JcA0PDCsNDw5LDA8O8AEHHw4gCg8GIAUPC0AfAvACAQ4fDBAIDwgwAw8NQAYPCvABAw4f",
        "EAIPDkAGDwlABQ8L8AEKDwZwCA8JIAcPC/AGCg8FUAofBAAGDwsgAg4PCfABBQ8LMAYNHw4GQAENDw4D8AQNDwMgCh9OL24PC+ACDw5QBAYEEAEU",
        "IAUHBfAHAQkfDgQwCB8NBwHwBgEPDkARQAcPCFAB8AIODwRQDQ8EYAYPCvAABw8LAQIwCQ8IsAECAQoPB/AABg8N8BQGDwpwDQ8BIAIPDUABDw7w",
        "Ag0PDCAJDwcgBQ8LMAEf8AQFHwoQCA8IMAMPDUAGDwrwAgUPDhACDw5ABg8JQAUPC8ACARAKDwYAAQJACA8KIAcPC/ACAgEQCg8FEAEgAQwPDgEG",
        "DwsgDA8L4A4dDg8OHQ4CEAYNHwsBMAIOCwHwAAIBEA0PAwARCv8CC7ARAAIPDhAB8AIFDALwBQILHwgABA0PDgfwBgEQAQ8OEBEACP8AAvABDQ8F",
        "UA0PBGAJDwjwAAYPC1AHDwvgCg8G8AAFDw3wFAYPCnANDwEwDQ8CMAEPDvACBg8LIAkPByAFDwswAg8O8AULDwgQCA8IMAMPDUAGDwrwAgUPDBAD",
        "H00ODw5NDg8LwAx/DgACARAHDwogBw8LMAECsAx/DTACDg8KBg8LEAoPDQHgjwIwBg4PDgQwA/ACCn8GAgFQBQ8LYAECsAh/AwAKDg0MCwoJCAcG",
        "BQQCAQACDg8I8AcHHw0fCgLwBw1/BQAIDwy6Dg8B8AENDwVQDQ8EYAsPBvAABQ8LUAYPDeAKDwbwAAUPDfAUBg8KcA0PATAKDwQwAQ8OwAEwCQ8I",
        "IAgPByAFDwswAw8N8AULDwUQCA8IMAMPDUAGDwrwAgcPCRAD/wEMwAwtDg8OHQ4A/wOwCw0cDg8NDA0MQAQfCg8LAAgPDQLwAAIQBQ8LEBFAAg0f",
        "BoAGsAoOHR8dDgYAA1AFDwvwBQgOHR8dDgMADN8ODwvAqgsNDh8IC6oLsAwtHx0OBQAHDwcABAFQBAEADQ8B8AEMDwZQDQ8EYA0PBPAABQ8LUAQJ",
        "COAKDwbwAAUPDvEEAgMCwAYfTh8EDQ8BMAkPBTABDw6wAQ4IIAwPBSAIDwggBQ8LMAQPDOAJAyABHwIQCA8IMAMPDUAGDwrABwIgCg8GIAHgEfAB",
        "Cg8GMP8D8AAKDwWACC8LAw8OA/AEBQ8LIAoMAzABCx8HUAQNDwPgDQ8DEAELDgFABQ8L8AgCDw5AAQcPDhMEBQYHCAoLDR8MAcAOrw4DDg0Hvw7g",
        "AQ8OQAcPBwQfCQIgCA8MAA0PAfABCw8GUA0PBGAfAvAABQ8L8AgKDwbwAAT/CAbABo8EDe8OsAkfCxEfAiAIDwggBQ8LMAQPC9AHHwgQBA8OIAgP",
        "CDADDw1ABg8KsAUPDgUQDg8CUAQJB0AGCgfwBQoPBjADAeABA/AACg8FkAwfCwAHA/AFBQ8LEAQvB0AIHwggAQkvCOANDwMQAQ4PCUAFDwvwCAIP",
        "DmAJDwpwCw8NAdABQAgPByABAAIQASALDwNAAeABDw5ABw8HAQYMDw4HAwwPDQMADQ8B8AELDwZQDQ8EUAEfAfAABv8MBvAABP8IBsAGDwogHxEA",
        "DQ9LDQ8NSw8OwAcfDAYPDTAIDwggBQ8LMAUPCtADCx8MAggPCiAIDwgwAw8NQAYPCrAEDR8IBA8NYAYPC0AHDwnwBQoPBvAXCg8FkAMfC/AIBQ8L",
        "IAMMHwpACQ4EEAINHwsD8AANDwMgBR8CMAUPC/AIAg8OYAENDwZQCg8NAvAFCA8HsAsPA/AFAQ8OQAcPByAFDS8JARANDwHwAQsPB1ANDwRQAg8O",
        "8AEGDUwfTA0PDiwODw1MDQbwAAQPDoACHwNgAQIBwAYPCiAfARANDwEwBw8HMAEPDtADDi8IMAgPCCAFDwswBg8K8AAFDQ8ODQ8FIAj/AArQCB8O",
        "DwhgBQ8KQAcPCfAFCg8G8BcKDwWgCg8M8AgFDwtACB8MATACEAMODw4F8AINDwMwCw8JMAUPC1AR8AACDw5wAw8OASABCw8MAfAGCA8HsAsPA/AF",
        "AQ8OQAgPByAFDR8OAyANDwHwAQoPB1ANDwRQAw8N8AcEDwtACA8IIAUPDPAHBA8OgAIfA/AHBg8KIB8BEA0PATAHDwcwAQ8O4AINHwQwCA8IIAUP",
        "CzAGDwrwAQEKHw4wCQ9eH14PC+AFDh8DEBEgBQ8KQAcPCSABAgHgCg8G8BcKDwWgAh8D8AcFDwtQBR8MAUAEDg8LAvADDQ8DMAIfTh9OHwfwAAIP",
        "DoAJDwowCAwB8AIECikMDwwpCgMQBQopDg8KKQoF8AABDw5ACQ8IAAQMDw4HBg8OAxAODwLwAQoPB1ANDwRQAw8N8AcKDwVADA8DMAsPB/AGBA8O",
        "gAIfA/AHBg8KIB8BEA0PATAHDwcwAQ8O8AAHHwowCA8IIAUPCzAGDwnwAwwfCCABUAMPDWAB8AAIHwsBAAr/BAXgCg8G8BcKDwWwCg8J8AcFDwtg",
        "BA4PCzAEDg8K8AUNDwNAC+8H8AACDw6AAQ4PA/AIBq8EEAavB/AAAQ8OQAkOCAAKDggBEAQPDgIAHQPwAQsPBwFADQ8EUAQPDPAGAg8NQAMPDUAC",
        "Dw4B8AUEDw6AAh8D8AcGDwogHwEQDQ8BMAcPBzABDw7gAQ4PDg8GIAkPCwUDAgUPCzAGDwnwAgQ/CIADDw3wBwIODw4PCwAKDi0ODw5NDg8OLQ4P",
        "BeAKDwbwFwoPBbADDw4B8AYFDwtwBB8JEAIODwnwBg0PA0AFDwwgBQ8LQAECAfAAAg8OMAYOPR8OjQ4MwBEgCA8HIBEQESALDwMgEfAAAQ8OgBFA",
        "F/AGCz8ODQwKDg8HAkAEDwzwAyIJDwZACg8GUAsPCPAFBA8OgAIfA/AHBg8KIB8BEA7vDuAJDwsDHwMQCm8OCAUBAAcPCfABAQ0PCAUfBnADDw3w",
        "BwoPCgMODwhABQ8KQAcPCfABAiAKDwYQEQACEaABAgHAASAKDwUQAQAEAgFQDQ8FQAECAZAIDh0OHx0eQAYfBQENDwrwAwIgDQ8DEAIQAR8CEAUP",
        "C/AFAhACDw4QEQb/AgzwAggPB7ALDwPwAQECAQABDw4AAQIBDA3sDQ4I8AALDR6PDgsIBQIFDwzwAgFvDg0cHwkHBQQDAQAFDAfwBQUPDoACHwPw",
        "BwYPCiAfARAsGw0PDlscDdAFHwMABw8NAQAEFgcJCw1PHQ8J8AELDwwQBh8EYAMPDfAGBw8OAQAFHwUwBQ8KQAcPCfAAAp8JAArvBrADnwIL/wID",
        "kAiPDlAJDw4LDwzwAwKfAhALDwcQBQ8L8AWPCRFQCA8KYAECwAIBIAgPByAREAEwCw8DMAGwB48HDf8CCPAFAQMEBggKDF8ODwzwAgULPB0Orw4M",
        "CgcFAvADBR+AAh8D8AcHDwsgHwFgAQ4PA/AFAQ4PCCAMDwlwAQQGCQ0/DQcBwAkPDgMgCA8OAlAEDw7wBQYfBiAJDw4BIAYPCkAHDwnwAAIPDl0e",
        "CQAK7wawAw59DgIJDA0O7wOQEWABAlABDR8NAfADAg8OXQ4PAhAHDwwQBQ8L8AUPDk0eCWACHwLwBQK/DAADzwOgBw8OTQ4PBwIBUAQPDWAR8A0D",
        "BgkMPw4JA/AJAQIDBAUGCAoLDV8K8AIGHwFwAx8E8AcHDAoQAR8CcAcPDPAGAwowBQ4HwAEGCx8J0AELBTABHQNQBR/wBQELCTABDgYwBw8LQAgP",
        "CvANErECAwLwGgHwDQYfBvASAwgEEAYPC/AWCQ8H8AYCG4oLCgACG4oLDAKgAYABcAsPBvAaAQUKDg8NAvAUAwUJHQHwAgIVAXADHATwDAEZAnAC",
        "Dw4D8AwB8AEDBvAHAwFgARPwDQFABAgGQAQIBvBnHATwFwYNC/AXBvBDCg4B8B0BBwLwGQHwPAHw6gHwmAHw//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CdBAYE8P/w9QEF8AEHCwwtCwbwAAUDcAkPCUABCwwdCwXwCRQB8A8BQAEHAvACAwbA",
        "AoACHgEQAQTwCAgD8AgDCdAF4BESAfAFBgPwBwEFCMAGAvAKCAkCoAIJAWAGCQVAAgoDUAYEwAIB0AESAfAGAwFwBAgB4AgFwAUCYBYCQAUEYAMH",
        "wAXAAgsMDQwJ8AUBDA8C8AANbwbQBw8LcAgPCEAEXwHgAQsCUB8CkAgNDg8ODAPABA0BMAkfCwXQAgkfA6AHDgGAHxACDA0wAw4fDQfABh8LAvAE",
        "AgsfBrAIDwTAA18K8AIDLwoFAfAAAgcMLwWgBQ8MgAQODAkHBgQDAWABDg8GkAEODwtgCA8KQAcPDkABDg8GoAEMCcACPw4G8AMCDQtgAg0fCQKw",
        "CQ8OAqAIDw0CUAsPBkANDwVQCw8KoAYPBnAGARAGTwVQAwmwAw4PCvAABgQCAQABCQ8N0AkfA2AIDwhAAgQDEQ4PA+ANDwpQHwGQDU8KsAIfCCAB",
        "CQ0vDQSQAQgvCQKQAh8GgA8OEAIODwcgBk8CsAs/CPACBw4vDAGQAQ4PDgKwBm8F8AEHDD8OBwGwAwpPDQegBh8HcAiPDQsJBwUDBg8OsAUfB1AJ",
        "DwhACw8IQAgPDgGgBR8EYAcGIAVfYAkCkAcfCFABBgwfDgeAAQsfB7ADDg8MAUAMDwQwAh8BQAUfBKAKHwJQBA8OCAEDBAIBCQ8HQAcfBbAGHwPw",
        "BQEfAcABDg8KYAgPCJAMDwPgBh8DQA4PAZAFAwEABA8LwAoPDgFAAwkOHwoBUAIIDh8KAsAJDw2ADw4gBw8OIAIBEAwPBMADCi8LAdABCy8LBMAD",
        "Dg8LsAIDEQABDg8H8AQECQ4fDQSAAQkvDQkEAdAIDw4BYAMLHwsJCw0OjwfABx8CQAoPBzABHwMwAg4PBsAKDw1QBh8FEBIBAAIfAUAGDw4BkAof",
        "A3ADCx8LAVACDA8OBNADDg8JQA0PAjAGDwtAAQ4PCbABDQ8LUAUMHw4IARAHDwcgAgwfCNAMDwrwBgwPBdAHHwJQCA8IkAwPA/AADA8LQA4PAUAD",
        "CGADDwvAAQ0PCGABCB8NAjAJLwoC4AEODwVwDw4wDQ8FUAsPBOADDB8OA7ACDR8OBfAABR8FUAIBgA0PB/AHBg4fCGADDh8MBfADDQ8HMAQFIAgP",
        "DgIgAQMEBggKDg8OAdALDwpADA8FMAYPDEAKDwzQAQ4PBlAKHwNQDg8BMAEODwiwDA8LkAYODw0CMAUODwwC8AAEHwQgAR9ACw8HQAoPDQHABB8E",
        "IAUKEAIIDg8OBwAHDwcAAQgfCwPgAx8D8AUJDwfQAQ4PCFAIDwiQDA8D8AAEHwMwDg8YMA0PBlADDwvQBh8CcAMNCgEwBw8JAvACBw8MEAECASAP",
        "DiABCQ8KUAsPBPABBx8OA5ABDR8KAfACCg8NUBwBcA0PB/AIAQkfCkAFHw4F8AUFDw4BIAwPBSAJDw0BcA0PB+ADHwMwDg8CMAwPBjAEHwPgBg8N",
        "MAYBAAoPDQFADg8BMAkPDcADHwQwEjACDA8NARAJHwkB8AIIDwwgAw8MMAIfATAHDw4D4AkPCiANDwUgAQcODwQHDwgGDg8NBfACCw8KMBHgCA8J",
        "4AcPDlAIDw2bDg8D8AELDwowDg8NDwMgAw8OASADDQUPC+AMDwkwESABYAEwEdABDg8EAAevCg8OUAsPBPACBQ4PDgKADB8J8AQBDg8FMAkfBHAN",
        "DwfwCgYfCCAEHwwB8AcNDwUQBA8OATALDwtgBg8OAfAACg8KIAEPDjADDw0wAQ0PCPABDg8EEAIPDhEMDwlADg8BIAQfBNAJDwswCg4DMAEMDwsA",
        "BA8OBfAEAQ4PAxAEDAgwBA0KMAQfBfAAAh8CAAYPC1ACBwAHPwzwBAQfAhAC/wML4AEODwVACN8D8AEDHwIgDg8EDw0BEAIHDwkgCg8IDwvgBQ8O",
        "ASAD/wIF4AkPCQAGDDsfKwwHDg8CQAsPBPADAw4PDAFgCR8H8AYIDwsgBR8HgA0PB/AEAVAFHwQAAQ4PCvAJCA8LEAwPBkABDQ8IQAEODwbwAQMP",
        "DgEQAgwLMAcPBzAJDwzwAggPChAJDwsQAx8DMA4PARABDg8I4AEfAxAEDw4REhACDg8EAAYCAAES8AIEAvACBwbwAgsPBgIeAwgBIAUPBgAHDw4I",
        "DA8HIAEHAtAMDwcgDg8N/AAL8AAIDwtACA8IkAwPA/ACCw8IIA4PAAgPBwABDggeAQADDwsDDwvwAA0PBiACDw5bDw5bDg8E4AMPDgFQDw5ACg8G",
        "QAsPBPAEBR8JUAUfCfAHAh8BAAQfCZANDwfwAwMNCFAIDwwACQ8MEAHwBwMfAQcPDGADDg8EMAkPDPADBwGgETACCAPwAgMfAAIfAiAIDwswDg8B",
        "EAoPDPABCg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC4AYPCwwPBggPDgYAAx4DAAcPBwABDQ8EAQgODwrQBQ8NIAwPBPARAh8BMAgPCJAMDwPwAgUP",
        "DiAODwABDg0ABw8YDwYACw8TDwvwAAYPDCACDwtAAg8MUAoPBPAADA8FUA8OQAcPCEALDwTwBQgfAzABDg8L8AkMDwYDDg8JoA0PB/ADBx8HQAEO",
        "DwQeAgABDAsB8AYMDwYODwNwBg8OAhAEHwPwAxHwAhHwAwwPBAsPCDABHgIgDg8BAAIeAvABBA8NAAkPCxAEDw4gAw8OMAIf8AALDB0LAxABDQ8L",
        "AaABDA8I0AIvCQACCR8NDg8FEAcPCBADDw4NHwsF4A4PAxAJDwbwEgwPBjAIDwiQDA8D8AMNDwUQDg8QCA8GHhEPCwUPCQADDwvwAAEfAxACDwtA",
        "Ag8MUAoPBPAACA8JUA8OQAUPCkALDwTwBg0PDDAHHwLwCQcPDA4PCbANDwfwBAYfBUAHDw4PCRADDQ8NAvAFCS8HkAoPDBAFDQjwBAv/BAzwAwcP",
        "DA8NAUADQA4PARABA/ADDg8HDw4BEAMPDTAODwEgAg8O4AJPDSAHHwwBkAgvAdANDwswAgkfCSAHDwggCh8JAvABCQ8JEAcPCNAR8AIHDwowCN8D",
        "8AMIDwoQDg8QAi8FEAsPDg0BAAMPC/ABCg8GEAIPC0ACDwxQCg8E8AADDwwAAwsqHyoLAgMPDEALDwTwBgUfBBABDg8H8AoELwnADQ8H8AUIDw4C",
        "MAIvAiABDA8OAvAEBh8MoAEODwjwCAv/BAvwAwQvBLAODwHwBwovBCADDw0wDA8CIAEPDuABAwEAAh8BIAMODwtAAgsQAQ4PCQ8F0AkPBVAFDg8H",
        "EAgNCBAIDw0D8AMDDQIQBv8BBfACAgoBMAgPDZoODwPwAwMMAhAODyANDwkgCB8DEAMPC/ABBAUgAg8OSwwPDlsODwTwAQkBAAOfAgGPBPAHDA8K",
        "EAYPDfALAR8I0A0PB/AGCw8KQA0PDVALDw0B8AMDHwKwBB8D8AcKDwjwAAcPC/ADAR8IMBFgDg8BQBHwAAYfBzADDw0wCw8EIAEPDvAEDg8BMAMO",
        "DwcgAQ0PCAAFDwoCDwjQBw8HEBEgAw0PBUAHDwsBEAECAfAAASAEHMsODwXwCQgPCJAMDwPwCA4PARAJDwMgBA8JIAMPC/AGAv8CBPAEAw8KUAsP",
        "AgAfTQ4PBPAHBB8BAA0PB/AMDQ8E0A0PB/AGAh8DMAsPC1ABDQ8M8AQfUAYJBwUDAgEACQ8N8AcKDwjwAAcPC/AEDg8BMAofXh9OHwnwAAQPDUAD",
        "Dw0wCw8EIAEPDvAEDg8BQAQfAwABDA8NAQAJDwYADwvQBQ8JEAr/BQXwFAoPBfAJCA8IkAwPA/AIDg8BEAcPBiACDwogAw8L8AYCDwtAAg8MUAoP",
        "BPAEAw8KUAsPAgAODwIwCw8E0AYJcA0PBgMPDgHwCAIgCw8G0A0PB/AHGQMwCg8JYAMNA+ABByANDwJAC28OHwfwBgoPCPAABw8L4AEGAxANDwIw",
        "Dv8BCcABEAIPDkADDw0wCg8EIAEPDvAEDg8BUAgPCwEMDw0BEAwPBAAMDbABAAMPCxAICjkLDww5Cw8NOQoLBPAEAgHQCg8F8AUDDw0ACA8NnA4P",
        "AwAfAvAEDg8BEAUPCDAPDCADDwzwBgIPC0ACDwxQCg8E8AQDDwpQCw8CAA0PAzALDwTABh8FYAkPCgcPCSAEB/ACAQsNIAkPB9ANDwfwDgkPCvAJ",
        "Cg8EEAwPA0AIHwwKCw0OPwLwBQoPCPAABw8L4AYPBxALDwMwAQwPCEAODwFAAQKgBAwJIB8BMAMPDTAKDwUgAQ8O8AQODwFgDQ8NDwwBIA4PAQAK",
        "BJAEDQYAAg8McAUPCDAEDwnwBgEwDf8BBfACAQUAAw8NAAnfBAAfAeATIB8pCw8NOR8pCg8M8AEEMAIPC0ACDwxQCg8E8AQDDw1aDg8CAAwPBDAL",
        "DwTQDA8NYAUPDQsPBRAEHwXwAg4PAhAIDwnQDQ8H8A4HCwjwCQUPCBAKDwRQBQ8OASABAgoPC/AFCg8I8AAHDwvgAw8LEAoPBEAEDw1ADg8B8AIF",
        "Dw0gDQ8DMAMPDTAKDwUgAQ8O0AQHBQIQDg8BYAcfDAEgAQ8O0AUPCAABDw1wBQ8IMAQPCfAFAg0DICy7LAXwAQINDwMCDw0AEbABEB/gAw4NARD/",
        "Aw3wAAcPBiACDw5LDA8OWw4PBPAAAw0CAAOfAgAMDwQwCw8E0AIfBlABHw4PAiALDw4C8AELDwYQBw8NAsANDwfwAwHwFw8MEAoPBWAIDwpAAg4P",
        "BvAECg8I8AAHDwvwAB4QCg8FUA0PAzAODwHwAw4PAhAMDwQwAw8NMAoPBSABDw7QCD8NHwUBQAQOHwEwAw8M0AIPCxAfIAQLKgsPDDoLDw1K4AMO",
        "DwrwFgQODw4EAg8N8AIf0AQODw0BEAEwAQ8LMA0PQAHgCB8LIAP/AgXgAw4PCgADDwpQCw8CAAsPBDALDwTgCQ8NYAwfDTABDQ8L8AEHDwkQBh8N",
        "A7ANDwfwAwwf/gbgDA8BAAkPCwFgDQ8EQAcPDgHwAwoPCPAABw8L8AALDwIACQ8GUAcPCDAODwHwAwsPBhALDwUwAw8NMAsPBSABDw7QBQkKDA5P",
        "DQkBAAYfDg8DMAQPC+ANDhAODwEQBf8CDdAFDg8MAQAGAkAMDQUQBg0LQAEGwAEIHwwCAAMf/AIfwAYfDQJwAQ8MMA0PAfACAQofCgEwAVACDwxg",
        "EdAEDg8MAQADDwpQCw8CAAsPBTALDwTgAh8FUAofCUAEHwbwAAMPCxAFLw4DoA0PB/ADDP8HDuAJDwIACB8MAVAGDw1QDg8K8AML/wQL8AAIDwQA",
        "CA8OAhABEAIPDTAODwHwAwcPCRAKDwswAw8NMAsPBSABDw7wAwEODwkLDg8DCh8GCA8GMAUPCuAKDwEADg8KEBEgBQ8IMAQPCSARsAEJHwsBAAYP",
        "DQIwDQ8EEAYPC0AIDwigAg0fCSAE/wYBoAgfDAGQDwwwDA8B8AEEDR8JwAIPDPAGCB8LARADDwpQCw8CAAoPDj0fBPAACw8LUAgfB1AJDw4B4AEP",
        "DRAEDwwJDw4DkA0PB/ADAgHwBAUPDeAHDwQACA8MDwwBUA0PBkAHDAPwAwv/BAzwAAcPBQAIHwwBAAsuHz4fAvADBQ8LEAkfCyADDw0wCQsFIAEP",
        "DvAEDg8BEAMBCQ0DAAUPCTAGDwngCQ8DAA0fByABEAUPCDAEDwkgAcAGHwcgAQsPDAEgDA8DEAUPCjADHwSwCw4EQAEQDQ8DMAgPByAHDwgQAaAF",
        "HwoBIAECATABDw0gAQwPAjABAqAJDw4F0AIPDPAFBR8IMAOfAgAKfwTwAAUfAUAHHwVQAQ4PCPAADg8QBA8NAAoPDgKADQ8H8BkFDw3gBg8FAAcP",
        "BwgPC1AGDw3wCxFgCw8HgAHwAAUPBgAIDwwPCQALrwPwAwIPDRAJLwsQAw8NkAEPDvAEDg8BQAEQAw8LMAYPCeAIDwQADQ8MDwUAAv8AC9AJA1AL",
        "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",
        "8Doh8AYBQAIgAwLgAQLwBAQGBfAQAkAHYAQGoAUE8AID8D0BCvAABwwNHg0H8AsDBgTwEgED8BQGDQEwAQ0PDgfwDQMOBjAGDw0CoAQMDh8OCgOw",
        "BQzwAQUOPw4I4AYPBmAFDw6gAR8D8AYBDQ4vDATwCgELAnACCAwNDm8ODQwKBdABDAMgBg4DEAwPCAGgAQgODLACBFAKDwugCy8ODATABw4BEAEM",
        "DwRQDA8OBwFgAh4CoAELAhAEDgsBYAITMAUMDQ4NCwTACAeAAg0OHw4LA/AFAQ4PBuANXwbwAAEKAWAIDwtgBg4vDQfQAQoDEAELDQEgBg4PDggg",
        "Ag4fDQjwAQQfCjAEDS8NBPALDA8OASAIHw0BkA5fDqAEHwfwAAhvBNAMDw4BUAT/AALgBFAEXwygAwoBsAwPCWABDv8ACcAMDwsgDA8LAAMOHw4H",
        "gAcOLwaQAw4NUAgPCqAOTw2wAx8IIAwPC1AMLw4IAUAMHwSQAQ0PChALHw0BUAgPDCABbwSgCA8OAXAGXwzwBgkPDeAGAwEAAQoPDOABDA8JYAgP",
        "CmAMDy0fAsALDwoQBB8JIAo/BBAFTwPwAQsfBUAFDC8JAfAJAx8IMAQfC4ABHwcRBA4PBKAMDw4B4AQDAgEAAQ4PB9ACDg8JUAT/AALQCA8LAzAC",
        "BAIBAAQPDoADCx8KsAgfA1AEHwgDEUARAwULHwKwBR8DEAQfBBAGDR8MAkADDS8JA6AGHwZACA8KoAMCAQAFH8AJDw4BEAQfA0AGDwsKHw4IIAgf",
        "BrAIHwMQBx8LUAcPCyACHwIAAQkPCaADDg8IcBMBEAQf8AYBHwXwAwIfAeAJHwNQBw8JYAIwDQ8EwAUfAxAHHwMQBAIBCQ8IEBIQDA8F8AEBDQ8N",
        "YAUNHwwC8AkHDw4BMAUfB3ABHwIgCg8HoAIODwjwBQsPB+AFHwNABA8OoAEfAsABCi8KAWABH3AHLw4IwAwPC1AFDw3QDQ8HwAsPCyAKDwowCB8O",
        "BCAHLwkC0AkPDgEwCA8K4AIfwAEODwcgCw8JQAYPCgACCA4PAQACHwjQDA8MIAUfCEAGDwsgAg8OIAMPDLAHHwGwAh/wBwkPDDACEcAODwMAEcAM",
        "DwtQBw8JsAwPBNAKDwsgCw8KQAQPClAKDwXwAgMfB2ABCR8OBPAJDQ8JQAoPDgFgAR8CIAcPCbAHDw4C8AQLDwfwAAsPDEAEDw6gAR8C4AIJHw0D",
        "UAEfUAIMHw0HAdAEHwNABQ8M0AgPCsAEHwMQBA8OATADDB8GAAofDQPwAAEODwgwCA8K4AIf0AcPDSAFDw5ABg8KIAEIAQAKDw0B0AMfBCAIHwIw",
        "Bg8LIAIPDiABDw3ADA8IsAIf8AcCHwMgCP8ECcADHwRABw8JsAwPBNACHwMQAx8CMAIPDFAKDwXwAwgPDgFwBA4PDgTwCAYfAjABDg8HYAEfAiAG",
        "DwrADQ8JQCGwCw8H8AACHwUwBA8OoAEfAvABAwwfBkABH0ADDg8OB/ACCw8KQAUPDNAFDw3QDA8JIA0PBUABCh8NHwkB8AIGDw4BIAcPCuACH9AB",
        "Dg8EEAEfBDAGDwpQAh8E8AAJDwwwDA8JMAYPCyACDw4wDw7ABQ8OAaACH/AICw8IIAQfzA4PDgwNCNAJDwxABw8Nuw4PBOAJDwsgCg8IQA8NUAoP",
        "BfADAQ4PCYADDg8OA/AIDQ8IQAgPDWABHwIgBQ8LwAYfATALDwiwCw8H8AEKDwwwBA8OoAEfAvADCh8GMAEfMAUfDALwAwMfAjAFDwzQBB/QBQ8O",
        "ARAJDwpgBx8OBPAFDQ8HIAcPCuACH+AJDwsgCw8HMAYPClAJDwvwAQIfBCAFDw4wBg8LIAIPDjAKA9AMDwagAh/wCAUPDTAODwNgBzAHDwrwAQIf",
        "BDAH/wAE4AIfAhAEDw5ADg9QCg8F8AQGHwKAAg0PDgLwBwYPDkACHwNQAR8CIAUOCNANDwcwCg8IsAsPB/ABAh8EIAQPDqABHwLwBAgfBiABHyAE",
        "HwrwBgwPCDAFDwzQAgwF4A0PBRAFDw1gCS8E8AUGDw4gBw8KIAFgERACH+ADHwEQCA8LMAYPClAODwTwAgoPCiABDg8EIAYPCyACDw7wBAYPDBAB",
        "cAIf8AkODwQgCw8GUAcPCyAFDwzwAgoPCjAHDwmwDA8E8AAJDwggDQ8DMA4PUAoPBfAFDQ8JkAIODwzwCA4PBUANDwdQAR8CIBHgBw8NMAoPCLAL",
        "DwfwAgoPCiAEDw6gAR8C8AUGHwMQAR8QAg4PDPAHBQ8OMAUPDGAFDQ4fDAXwAgcPCxACHwFABQ8OCQ8OAvAFDQ8GEAcPChACjwgQAh/wAAwPBhAF",
        "Dw4wBg8KQAUPDPADAx8CIAoPByAGDwsgAg8O8AQBHwIBL24fjg8F0AkPCSAIDwlABB8GIAMPDfACAx8BIAcPCbAMDwTwAAMPDiAJDwcwDQ8BQAoP",
        "BfAFBR8BkAQfCfAHCA8LQAgPC1ABHwLwBAEODwUgCh9eDwwwCw8H8AIEHwIQBA8OoAEfAvAGCQ8MEAEfEAwvCwHwBg0PBSAFDwxgCF8C8AECHwEQ",
        "Dg8DMAIODwQACg8M8AUHDwwQBw8KEAIfTA4PBxACH/AABw8LEAIfASAGDwpACg8H8AQMDwcgBw8KIAYPCyACDw7wBQoPBwH/BgXQBA8OIAUPCzAE",
        "HwgwAg8O8AMNDwYgBw8JsAwPBPABDA8FEAUPCjAMDwJACg8F8AYNDwWgBh8F8AYCDwtABA8OUAEfAvAFCQ8JIAqPCzALDwfwAw0KARAEDw6gAR8C",
        "8AcNDwgAAQ8OAAgPCgMNDw4E8AUHDwsgBQ8MYAMCAQABDA8H8AIMDwUQCw8GMAwPBxABDQ8H8AQBHwMABw8KEAEPDkAIDwcQAh/wAAIPDCAODwMg",
        "Bg8KQA4PAvAEBw8LIAYPCyAGDwsgAg8O8AUGDwgAAnACH4ACAeAODQEQAw8NIAEODwlAAR/wAwcPCyAH/wAE8AEGDwcQAg8NMAwPAgoPDh0ODw4d",
        "Dg8J8AEGB7ADHw0B8AYGUAIfAUABHwLwBQMJMAoPCEAHDwswCw8H8AMDMAQPDqABHwLQBA5tDh8DAQ8OAg8MARAJHwfwBAELAiAFDwxwASAGDwvw",
        "AgcKARAJDwggBg8MMAQPDgHwBAoHEAcPChABDw5ACA8HEAIf8AEIASANDwUgBg8KMAMPDPAFAQkBIAUPDCAGDwsgAg8O8AUBB6ACHwfwCQYBMB8B",
        "IAMGYB8BABHgAgoBIAcPDbsODwTwAQEGMA4PMAsPAwqvCfAOBQ4vCPAODg8DQAEfAvALCg8IQAcPCzALDwfwCAT/AALQBJ8KAAEPDQoOAjAGHwjw",
        "CQWvIAMPDfACATAIDwkgDQ8DQAsPCfAIBw8KEAEPDkAIDwcQAh/wBgsPByAGDwowBw8MA/AKAw8NIAYPCyACDw7wEgIJDg8NBfAJBA8eH84fDh8J",
        "8AUHDwmwDA8E8AcMDwIgCw8DESAKDwUQIfANCB8OCB8C8A0NDwVAAR8C8AsKDwhABw8LMAsPB/AIBf8AA9ARcAEQAS8HUAYfBvAIBR9tDw4gAR/w",
        "BwYPCxAFDwpQAx8C8AcHDwoQAQ8OQAgPBxACH/AGCQ8IIAYPCjALLwgB8AgDDw4gBw8LIAMPDvAUAQgfCgHwBwT/BwnwBQcPCbAMDwTwBwoPAyAL",
        "DwNACw8F8AkDUAILHwwCAAwPCvANCw8GQAEfAvALCg8IQAcPCzALDwfwCBHQAfAMAR8OAWAJB/AJBQ8MUAIPDjAfAvAGBQ8MEAsPA2ALDwjwBwcP",
        "ChABDw5ACA8HEAIf8AYIDwkgBg8KMA4PBw4PDQTwBwQPDiAIDwwgAx/wFgMNDw0D8AYBAhAJDwdQBAMwDA8EABHwBQf/AAXwBwkPBCALDwRACw8M",
        "AfAHBw8FMAYOHwkgBB8C8AQCYAoPB0ABHwLwBQEEMAoPCEAHDwswCw8H8AICByACAfATAXABHwdgEfAFAzAFDwxQAg8OMA0PA/AGBA8NAAMPDHAE",
        "Dw4B8AYHDwoQAQ8OQAgPBxACH/ABAQQgBw8KIAYPCiACDwwAAgsfCPAAAQMwAxogAhMgAxoBAAHwFAEJDw4E8AMDQAcPCEACDg8EIAwPBPADAjAH",
        "DNsMBfAHCA8GIAsPBFAHDw0C8AMKEg0fBAABDB8OBUAMDwnwAwQOBlAJDwhAAR8C8AQBCw4CIAoPCEAHDwswCw8H8AEEDg8EAAINDgbwEgz/BQLw",
        "AwoOASAFDwxQAg8OMAwPBPABBQogA/8BBvACCQYQBw8KEAIfTA4PBxACH/AAAg0OAhAGDwsgBg8KIAQPCSAIDw4B0AEMDgHwBAsMAvAACggwDs0v",
        "BfABCA8EMAYPCjABDA8MASALDwXwAgYNAfAWBwswBw8+HwRgBg8NAfAAAQsPDAACDQ8OAgAJDwoBUAUPDgHwAQYfDlAJDwhAAR8C8AMBDB8GIAoP",
        "CEAHDwswCw8H8AAGHw0CAAMMHwmAAwoNLg0MBeALDwz7AR8B8AEBCx8FIAUPDFACDw4wCw8G8AAHHwYQAx9dH00ODAHwAQkPDgIABw8KEAKPCBAC",
        "H+ADDQ8OAxAFDwsgBg8KIAcPBzAGA9ACDB8EEAcMCgkIBwYFBAIBUAcfBNABCh8CIA7vDQLwAAgfCDAEDwsgAQwPDQEwCw8F8AEGHwgBAwHwAgEC",
        "AcAJHwYgBm8FcAgPDOADDR8IEAIODwwBAASADg8H4AEKHw0DUAkPCUABHwLwAgINHwYwCg8IQAcPCzALDwfQAQofCwEwBx8IcA1vCOALDwXwAR8B",
        "8AADDB8FEAcABQ8MUAIPDjAKDwfQAQkfCgEQAh9QDA8E8AcKHwkQBw8KIAFwARACH9AGDg8NAiAFDwwgBg8KIAkPBfADBA4PDgQgCq8ODAsJCB8G",
        "0AIMHwUwAhGQBAEAAeABCh8IQAMPDSAJDw0CQAoPBvAACB8MAgP/BgWgAgwfCDAGDwgwEQADD10fCcAHHw4FMAMfCaAIDw3QBQ4fCgFgCA8JQAEf",
        "AvABBg4PDgRACg8IQAcPCzALDwfAAw4fB2AGHwNgHwUQAQMEA+ALDwXwAR8B4AcfDQMQCw8KBp8OMAoPB8AFDR8HMAIfUAwPBEACAdACDB8IIAcP",
        "CuACH7ABCx8LATAEDwwgBg8KIAsPBPABAQgfDQIwAwgfBwYHCAkKDA1fCNAEDg8OBFAHDgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8G0AIM",
        "HwoBAAMODWwNDw58DQ4FkAcfDgVABg8IQAQIA48EsA0fCwJQBh8EkAIfA7ABDg8OBYAIDwpAAR8C8AAHHwsCUAoPbg8LMAsPB9AcA4AJDwpgHwPw",
        "BQsPBfABHwHQAg4PCgEgBh8MHm0ODzAJDwiwAQ4PDANAAh9QDA8EMAgPCcAFDg8OBTAHDwrgAh/ADA4GUAQPDCAGHw4MCQ0PA/ABBR8IAWAHDw0C",
        "YAEGHwnQAx8LAmAMDwUgBA8NEAEODwPgCQ8MAyAIDw4DAv8AB8ACDg8OBsAEDwrwBQkPDAJQBQ8JMAMfBAIBUAHABg4GgAoPDaAMDwjABAgBkAmf",
        "AvABCwdwC48MMAsPB9ABoAIfAVAfA/AFC/8FAeAGBVAJDw4C0AgPCcAEBmACH1AMDwQwAg4PA7AFDwwCQAcPCgACAZACAAIfwBJgBA8MIAYOXw4K",
        "BgLgBwOQCA8NAVADDg8I8AAXcAQPDjAIDwkgBw8M8AAGQAINDw0DDcwdCNAICwLQBA8K8AUBBnAFDwlACw8M8AcBkAIODweQCA8N8AUDCwoQCg9+",
        "DwMQBQsJ8AYBgAEwCw8H8AsNDwVQHwPwBQsPDfsADB8B8AgMDwrQCA8J8AYCH1AMDwRABw8MwARgBw8KAAu/Eh/wBgQPDFACBAcJDT8MBgHwCQoP",
        "C0AEHwfwCwsPBzAMDwUwDQ8F8AYCDg8J8BgIDFsMDw5bDA0E8AYFDwlAAh8E8BIHDw4CgQQfA/AEAw8O8AAHDwvwFQsPB/AEAQsCMAoPB1AfA/AF",
        "Cw8F8AEfAfAIAx8EwAgPCvADAgEAAh9QDA8EUA0PBfAEBw8KAAsOnQ4SH/ADARAEDwygAgYMHwvwAwNQAQ0PCDABCAbwCwUPDgEgAw8OATAGDwzw",
        "BwMfBPAXCf8CBfADAw8eDw49Dg0IDwpwEfACBwZADd8I8AIIBwMPDvAABw8K8AECDQLwAQsPB/ADAQsPDDAIDwhQHwPwBQsPBfABHwHwBAEGIAkP",
        "C8AHDwrwAgINCwACH14vXh8N8AICAAcPCuACH/ACBgwBAAQPDNADCgHwAggOAlAEHwPwDgcBAAMKBjAJDwlAAQ4PBPADCQcQBw8NAfAAAfABAgkQ",
        "EVAEDwpgEfACAQOfDQGvB/ABCQ8OAjAGzw0C8AEJHwUPDvAABw8K8AACDQ8L8AELDwfwAgELHwUwBw8JUB8D8AULDwXwAR8B8AQLDwYQAQ7/AAvw",
        "AQINDw0BA/8DCfABCQ0BBw8K4AIf8AEGHwYABR8LCQgGBAHwDAcfBgoePR8OjR4K8AEIDwtwAQUCUAoPC/ACCB8DEA0P7h8O8AACDQ8IgAQPCvAJ",
        "ARsBAgEQAg8IIAIACR9eHwfgAgwfCEABDg8HgBHwAAEKHwgCDw7wAAcPCuACDQ8OEwLhCw8IAQIB0AINHwVABw8JUB8D8AUM/wUB8AMLHwUgCP8A",
        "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",
        "DwnwCAYPDVAEHwHwFQMJLwjwBgIEAw8OsAQMHwkKHwwD8AER8AMLDwggEaACDA8KkAEfA4ACDA8MAeAMDwMgBB8EIAJgBQ8L8AMfAUAODwKABA8L",
        "8AIJDwdQDA8IMAIPDUAIDwjgBQ8M8AMCH/ABBQ8KYAEODwNABw8L8AQDDw0gAR9ABA8MUAoPBvAADA8DMAgPDasODwbwAgkPBkADBwwfDgoHHwjw",
        "BgEPDpALDwkKDwrwCQYPDVAEHwHwFwMLHwwC8AQGPwgFAqAJPwjwAwT/CwegAgwfCwFwAR8DcAUOHw4E4AwPAzAJDwwgDANQBQ8L8AMfAUAODwKA",
        "BA8L8AIJDwdQBQ8OMAIPDUAHDgfgBQ8M8AMCH/ABBQ8KcAkPCEAHDwvwBAMPDSABH0AEDwxQCg8G8AAMDwMwCO8G8AIJDwYwBi8LBgEQBB8F8AUB",
        "Dw4gEgEwAi8NAVABAgHwAAYPDVAEHwHwCAINBqAbBAYODw4E8AMJbw4LBwRwDB8M8AUOH/4CHy4PB7ABCh8LcAEfA2AHLwkB8AAMDwMwAQ4PBQAD",
        "DwtQBQ8L8AMfAUAODwKABA8L8AIJDwdgDQ8FIAIPDUADAfAABQ8M8AMCH/ABBQ8KcAUPC0AHDwvwBAMPDSABH0AEDwxQCg8G8AAMDwMwCA8JoAsP",
        "BvACCQ8GQAgPDFAFDw4B8AQBDw4g/wUF8AAGDw1QBB8B8AgLHwmQDg8FAAMNHwXwAwEEDw4JCw4/DglABx8ODwnwBAoPCfABAx/wAwgfCGABHwNQ",
        "Bx8OBcAECCAMDwNABw8MAAkPB1AFDwvQBQggHwFADg8CgAQPC8ABCyAJDwcQAwEgBw8KIAIPDUADwAMgBQ8MQAIBsAIfwAIgBQ8KcAIPDkAHDwvw",
        "AAQgAw8NIAEfQAQPDFAKDwawCyAMDwMwCA8JoAsPBtAGIAkPBlALDwlQCg8J8AABAhABDw4gDWwNDw6MDQXwAAYPDVAEHwHwCAEJHwuADg8EEAEM",
        "HwXwAwIPDiACBQgMDwswAx8FBB8H8AMGDw2QAghAAR8C8AMKHwVQAR8DQAYfDQPAAQ4PAhAMDwNAAQ4PBA4PASADEAUPC8ACDg8CEB8BQA4PAoAE",
        "DwvACw8GEAkPBxALDQMQAg8OIAIPDTAEDgigBA4CEAUPDEAN/wCwBA4CEAUPCoAfATAHDwvgAQ4HEAMPDSABH0AEDwxQCg8GoAkPBhAMDwMwCA8J",
        "oAsPBsAIDwIQCQ8GUAENDwVAAx8B4AgLEAEPDqACDw7wCwYPDVAEHwHwCgUODwtwDQ8EIAELHwTwAgIPDmABAzAMDwgQBR8E8AICHwJwAQ0PCUAO",
        "DwTwBAsPDgJAAR8DMAUfDALgCg8KEAwPA1AIDw4PCSACDwoABQ8L0AwPCRAfARADAQDfDBABkAcPDhAJDwcAAi8IEA4PARACDw0gBR8MoAsPCxAF",
        "DwxADQ/OH7ANDwoQBQ8KgA4PAjAHDwvgBg8OAQADDw0gAR9ABA8MUAoPBqAHDw0QDA8DMAgPDaoODwbACg8KEAkPBgAFDj0ODw5dH02QAQ4PBQAB",
        "Dw6wH/ALBg8NUAQfAfALAw4PCWANDwQwAQwPDgLwAQIPDrAGDw0wCA8NAfACDQ8GcAsfBEAMDwbwBAENDwxAAR8DIAIODwwB8AACDg8CAAwPA1AD",
        "LwIgBQ8KAAUPC9ADHwEAHwEAAh4IDg2sDQwHDQygDA8GAAkPBxACCR8MAgsPBBACDw0QBx8KAaACHwQABQ8MQAHAAh+wBB8DAAUPCjAFByAODwIw",
        "Bw8LIAawCw8IAAMPDSAB/wIGsAwPBQAMDwMwCO8GwAEODwMACQ8GAAX/BA6gBw8MAAEPDkAcSx9rDALwAgYPDVAEHwHwDAMfB1ANDwRAAQ4PDPAB",
        "Ag8OsA0PBEAMDwnwAgoPCVABCx8FUAoPCPAFBB8FMAEfAxABDA8NAfACBw8IAAwPA2AODwowCQ8GAAUPC+AJDwcAHwEABg4fDgagBg4vBpAEDwwA",
        "CQ8HMAMMDw4MDwYQAg8NAQofCNAHDwwABQ8M8AMCH8AIDwsABQ8KIAENDwoQDg8DMAgPCwABCw8EoAIPDgEDDw0gAg1cDQ8ObA0GsAQPCwAMDwMw",
        "CA8JoAsPBtAGDwsACQ8GABFAAQ4PA4ABArAMDwMBDw5ADv8AAfACBg8NUAQfAfANBR8CQA0PBFAEHwjwAAIPDqAFDwxQAx8D8AEHDwxAAQsfBWAI",
        "DwrwBgkPDTABHwMQCQ8OAvADAQ4NAAwPAwAEAyADHwYwDQ8BAAUPC+ACDw0ADg8BAAEABg0fDQRgBA0vCgSwDA8CCQ8HEAIgCC8IEAIPDg0PDgTw",
        "AAwPAwQPDBAF8AACH8ABDg8CBQ8KIAELHwsADg8DMAgPCwENHwqwCQ8GAw8NEAJwBA8M8AYMDwEMDwMAEgAIDwmgCw8G4A0PAgkPBoAIDwvwBwUP",
        "CQEPDhAFEA4PAbANDwHwAgYPDVAEHwHwDgoPC0ANDwRgCh8D4AIfbg8GEQsPBmAIDwzwAQMfMAINDw4EcAYPC/AGAQ4PBiABHwMAAx8F8AUHDwQM",
        "DwMACw4DEAofCSADDwsQBQ8L8AAKDwMODwEACgcQBQ0fCTABCi8JAtAEDxgPBwAHDQIgAw0PCRACLwoB8AEFDwkEDwwAAw8J4AIf0AcPCAUPChAM",
        "AwAGDg8bCgMwBxoNDw4GwAIPDAMPDRANCWAEDwzwBgYPBgsPAwALDQIIDwmgCw8G4AYPBwkPBhABBEADDQkBcALQDA4BDw4ABQ8HAA0PAbANDwHw",
        "AgYPDVAEHwJxAwHwBAIPDAEwDQ8EYAIPCQHgAp8GCd8G8AEfAyABCg0CgAUPDPAHBw8NIAEfAgALDwnwBgEPCAwPAwQPDBAEDw4PDCAIDwYQBQ8L",
        "8AADDwcODwEEDw4BIAgfDAIAAg0fCgLwAQ0MCA8HAg4PAzAFDwoQAh8G8AQNDgQPDAALDwYRwAIf4A0OBA8KAAcPDBADDg8IYAEMDw0C4AkPBA8N",
        "AAYPCwARMAQPDFAB4AEPCgsPAwQPDQAIDw2qDg8G8AAODAgPBgEFCg8KAjACGgFAAwsPBMAFDwUPDgANDwQADQ8BsA0PAfACBg8NUAS/BfAFBFAO",
        "DwRwA/ABAg8OYBEJzw0BsBEgDQ8G8AADDw4wAfACAQ4PBBABHwIFHwXwBwsNCw8EDQ8DEAwPBA4PARAeARAFDwvwAQ0MDQ8CDQ8EQAMNDw4IDg8N",
        "BPADBw8JDwcKDwdABQ8LEAIPDfAFBw8HDwwFDwwACP8B4AcPBw8KAh4DIAQfBFAJDw0C8AADDwcPDQEeAQAJ7wHgCg4KDwQNDwMACO8G8AAIDwkP",
        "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",
        "Ch8C8AEMDwbgAwsvDgVgBA8NYAEJPwwE8AADDw0gBR8CcA4PBBAHDwjwAB8QCw8LIAIMHwcgBA4PDgXwAgMPDhAHDw4BEAEJHw0CIAkfDAPwAgkP",
        "B0ACDB8KQAQODw4G4AEHDh8MA0AFDwtQAwwfDgoE8AIHDwoQAQIB4AES8AcKDw2gAw8O8Asf8AsODwFgCg8GEAsPBHAfAfAACw8F8AEfAeABDw4w",
        "DQ8DCA8MUAsvBPACAmADCR8JAA0PAwUvCQPwBQEODwnwAQwPBvABAgkOHwsCQAQPDVAFDR8OCALwAgMPDTANDwlwDg8EEAUPCvAAHxADHwMwCx8H",
        "AAMODw0C8AMDDw4gDQ8IMAYfDgMACh8J8AQJDwdgCB8LIAQfDQLwAgEILwYwBQ8LMAEJLwgB8AQHDwrwEwYHAnACDg8FkAMPDvALH5AB8AAODwFg",
        "Cg8GEAsPBHAfAfAACw8N/AEfAeABfwIADA8HMAoPDgwPDAHwAQwOBwFQAwoEAA0PAwEMBwFQBQsK4AgfAfAADA8G8AMBCR8OBTAEDw0wAQofDgcB",
        "8AQDDw0wBg8OcA4PBBADDwvwAB8gCw8IQAsfBg0PDQLwBAMPDiAGDw5ABA4PDgwfBvAFCQ8HcAUfCgADDg8MAfAFAgsfCCAFDwsgAgwfCQLwBgcP",
        "CvATDQ8FQAEWAAcPDJADDw7QAhAHD34fjh8B4A4PAWAKDwYQCw8EcB8B8AAL/wUB4AEfPR8CAAMPDgEAAQsPDAIACQ8NAeAFLw4HMAQMARANDwMQ",
        "CwcwBQ0vBNABHwbwAAwPBvAFAwwfCCAEDw0gAg0fCQHwBgMPDTABHwNgDg8EEAMPDPAAHyAFDw5QCy8OAvAFAw8OIAEODwVAAg0vBfAGCQ8HgAQf",
        "CQ4PDAHwCAcfChAFDwsQAw4PDQTwCAcPCvATDA8FQAIfAAEfAoADDw7ABQ8HAAf/BgHgDg97Dg8GEAsPDHsfAfAACw8F8AEfAeABDw4wDQ8CEAcP",
        "CQALDwowCQ8L8AABBw0fDAIAAw4PBhANDwMAAg0PCAABCh8OCQPwAAsPCvAADA8G8AcIHwoQBA8NEAMODw0D8AgDDw1ADA8HYA4PBBACDw3wAB8g",
        "AQ4PBFAMHwTwBgMPDjAJDwlQBx8M8AIHASAJDweQBS8NAfAKAw4PCgAFDwsABA4PCwHwBAcwBw8K8BMMD24fEAwPBoADDw7ACx8IEXAfgAEC8AAO",
        "rwYQC78B8AALDwXwAR8B4AEPDjANDwIgDQ8LDwpQDA8I8AIFDB8IDg8HIA0PAxABDA8LDg8NBgHwAgcPDvAADA8G8AgEDg8KAAQPDQADDg8KAfAE",
        "CQQgAw8NQAcPC2AODwQQAg8KoAkCIB8wCg8JQAEOHwnwAQIKIAMPDjAEDw5AAj8H8AAGDwggCQ8HoAofBPAMAg4PCAUPCgMODwjwBQgPBCAHDwrw",
        "EwyfEAcPCYADDw7QBx8HgB/wCw4PAWAKDwYQCw8EcB8B8AALDwXwAR8B4AEPDjANDwIgBx8LYAIODwTwAwcvBzAODwMgAQ4fCPAFBB8C4AwPBvAJ",
        "Ag0PCAMPDAENDwjwBQUPDQEQAw8NQAQPDmAODwQQAQKgBA8LIB8wBg8MQAgPDR8D8AAMDwUQAw8OMAEfAzAMDwwGHwPgBx8CEAkPB5ACDh8J8A0D",
        "Dg8KDwsNDwjwBgwPDQEQBw8K8BMMDwVAAh8QBQ8LgAMPDuAFHwVwH7AB0A4PAWAKDwYQCw8EcB8B8AAM/wUB4AEPDjANDwIgAQ6/C/AEAw0PCjAO",
        "DwQgCA8NA/AHHwbhDA8G8AoCDQ8IDwwLDwnwBgIODwkQAw8NQAIfAVAODwTgBB8EEB8wAx8wAh8ECQ8M8AAJDw4BAAMPDkALDwYgBQ8OAgALDwvw",
        "AAwPCRAJDweQCw8MHwPwAgIBgARPCJABAqACDg8HEAcPCvATDA8FQAIfEALPDvAABh9+H64PCNAODwFgCg8GEAsPBHAfAfAADA79Aw4C4AEPDjAN",
        "DwIwCQ8NehsC0AIBQAINDwkgEgEQBw8MAkABAgHwAA3/AwbwABIBcAIOPwqAARKwBB8DAAMPDVAfA1AODwTwAAkPCxAfQB8CIAgPCgABDg8F8AAN",
        "DwcAAw8OQAcPCSANDwcQAh8F4AIfAgAJDweABA8OAgsPCvAC/w4BoAYPDgEABw8KQAEFFHMk4AwPBUACHyAfjQ4PDvABCv8HCNAODwFgCg8GEAsP",
        "BHAfAfADAwsJUBFQAQIB4AEPDjANDwIwBA8K8AgC/w4D8AAL/wMG8AAI/wwIwAgPCwADDw0gBRANDwVQDg8E8AABDQ8DAB9ADQ8FIA4PAxAHDwzw",
        "AAMPDgADDw5ABA8MEAUPDgEgCA8M8AAJDwgACQ8HgAwPBwAEHwLwAR++H74fAbAKDwgABw8KQAHPCuAMDwVAAh8gDg8CcAMPDvABAQ4PBUABH6AB",
        "AtC/BhAMvwHwAwQPDEAEDQlQCQ8J4AEPDjANDwIwAQ8O8AgCDBtaDg8LWg0PDFobDALwAAkPC+AMDwbwAAgOvR+9DgjAAQ4PAgMPDRAGDwcACw8G",
        "UA4PBPABBg8JAA4PIAUACw8HEAUPDCABDg8E8AAKDwUCDw4QAgoAAR8QCw8GMAEODwPgAR4ACQ8HEAwDMAQPDgEQDA8I8AEBsAUPC8ABwAIPDgAH",
        "DwoQCQcAAc8K4AwPBUACHyANDwNwAw8O8AIIDw1AAR8B8AkBDRxbLAYQCxxrHA0CsAUDAgEgAw8LQAkfAkAIDwjgAQ8OMA0PAgwNLB+sDQ4E8AQK",
        "DwRQCQ8F8AoIDwzgDA8G8A0EDw7wDAcPCQMPDQABDg8IAAoPB1AODwTwAg0OAA4PEAcPBQkPCBAJDwcwCA8K8AACDwsCDw4QCg8GAA4PEg8OAUAI",
        "DwrwAAgPBQkPBwAHDwwwCQ8HIAUPDvAOBQ8L8AwJDwUGDwoAAw8OAgACAZABAuAMDwVAAh8gDA8EcAMPDvACAg8OAjACHwLwMw4/Hg0PDgkHBgQC",
        "AQ0PB0AHDwfgAQ8OMA0PAg3/AwSwAQIBQAoPBFAJDwVAAQIB8AIGDw3gDA8G8AIIA4AEDw7wDAEeAw8NAAgPDBAJDwhQDg8E8AIGDwUODwACHgII",
        "DwkQDg8CMAIfAfAACg8DDw4ABA8NAQALDwUIDwlQAh8C4AIPCggPBwIODwMKBhAeATAODwPwAwECcAUPC4AR8AECDwsGDwoACw8H8A8MDwVAAh8g",
        "Cw8FcAMPDvADBFABFAHwMgFNDo8GBw8MQAcPB+ABfwIRIAcPB6ARsAT/CgTwAgYPDuAMDwbwAQofCwNgBA8O8A0IDwcPDQMPDgIQCA8JUA4PBPAC",
        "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",
        "Aw8NEAQ/Th8LCgkIBgUDAfABAw8OMAwPBVAMDwgQCw8J8AQHDwgwCw8FQA4PBgABDg8D8AMBHwPwAAMfAeAGDwpADQ8DIAIODwlABA8O8AQODw0f",
        "CAcKDS8OCgYMDwMwDA8D8AATEjMkBQYHCAkKDA0/CfACAR8ECQ4JMAgPClAFDw0wAeAHPw4DYAcPDfAIAR8ODw5QCw8FEAMPDVAB4AI/DQNgAQ8O",
        "8AkDPwwDUAkPC/AKAgsvDAf/Aw3gBC8KAwkvCp8KCS8LBLADDw4QCQs6OwwNDm8MAeADDw4wDA8FAQggAw8OARAGDw7wBAYPCTALDwUwBQ8NIAkP",
        "CfADAR8E8QAEHwHgBg8KQA0PAyALDw0BQAQPDvAEDg8DBAsHIAwPDE8IAiALDwPwFAMGCPADAR8gCw8+H24fLg8L4AUPDAQKDgQAAgHAEfAAAR8C",
        "CA0EHi0fBRADH14M4AIPDgQMDwVgAQ8O8AofCA4PB1ADHwTwCgkPCwwfAwHwAAEC4AEfDQ8OBAMMHwsBYAMNHwsD0AIPDvAAAQIEBgkMBPAAAw8O",
        "MAwPBgwPBRAIDwkgAR8D8AMFDwowCw8GFRALDwUgBA8O8AMB/wYB4AYPCkANDwMQBh8DUAQPDvAEDg8DEAEgDA8CAQYKDi8NCAMLDwTwAQYK+QMH",
        "8AMBHyAJ/wQL4AUPDBAh/wAE8AABHwEAAQRvBRADfwzgAg8OEAUSUAIfYAHwAh8CABcBUAYDkBHgCQ8HAAUNAvASAR8BCQ8GAAEJHwsBQAQODw4G",
        "8AABHwADASAKCwIQAwgBIAQMBzACBcADDw4wDA8FDA8OAQAODwIwDA8H8AMEHz4fCg8OEQ8OQA4PA/ACAf8GAeAGjwMQBw8HYAQPDvAEDg8DUAwP",
        "AiALDwoNTwTwAQn/BArwAwEfIAIBMAMPDqABAuAFDwxAH70fA/AAAR8BEBEwCw8FEAMPDVAB4AIPDiACDglAAx8BQAIOBfABHwIQCv8EBuAJDwdA",
        "AcAR8AEBHwEAFCAGHwswBR8MAvABAR8EDg0CEAsPAhALDw0EEAQPCCAIHwOwAw8OMAwPBQMfCQUPC0AJDwrwAwN/Bw0PCQUPCkALDwfwAgEfA/AA",
        "Ax8B4AYfTR8DIAJwBA8O8AQODwMgCBAMDwMgCw8DAAIHCx8F8AEIDwfwAAYPCfADAR8wETANDwXwCwUPDEAfAqAODwLwAAEfAXALDwUQAw8N8AYC",
        "Dw4gCB8LASABFUABDQ8M8AEfAhAKDp0ODw5NDgbgCQ8HQO8I8AEBHwFgBR8KEAYfCgHwAx8BBh4DAAsPEQsDBQ0PBwADDwgAAgwPDAXAAw8OMAwP",
        "BQAHHwwPBUAGDw3wAwMPDVABBB8MDwZACA8K8AIBHwPwAAMfAeAGDwpADQ8DsAQPDvAEDg8DEAsPCAANDwMgCw8DMAEHBPABCA8H8AAGDwnwAwEf",
        "MB8CIAgPC3ABHgHgBQ8MQB8CoA4PAvAAAR8BcAsPBRADDw3wBgIPDjAFDg8LAZAKDw4C8AEfAmABCQQwBQ8M8AYJDwdAHwybDg8H8AEBHwFwBh8H",
        "Bh8I8AUfAQACDQ4CCg8EDQ8GAAEJDwgDDwgDDg0F4AMPDjAMDwUQDC8BQAQf8AMCDw1wCS8BQAQPDfACAR8D8AADHwHgBg8KQA0PAxGQBA8OEBHw",
        "AA4PAxAGHwIHCAMgCw8D8AgIDwz5AAsPCvADAR8wDg8CIAMfAWABH/AABQ8MQB8CoA4PAvAAAR8BcAsPBRADDw3wBgIPDkADDg8LgAkfBPACHwJg",
        "BQ8MQAsPBvAFCQ8HQB+gCQ8H8AEBHwGABz8G8AYfARABHAofCwIwBg8IDwkOCwHwAAMPDjAMDwUQBB8LUAIfAfACAg8OcAIfDFACH/ACAR8D8AAD",
        "HwHgBg8KQA0PAwb/AgSQIRAODwMAEQoPC1AMDwTwBAMgCf8EChABBLACEQIfEQIADg8CMA4PBmABH7ACARAFDwwQEQAfAqAODwLAAgEAAR8BAAFQ",
        "Cw8FEAMPDfACAQIBAAIPDhABIAMODwhgCB8F0CEQHwIAETALDwZAAw8O8AECARAJDwcQEQAfoAkPB9ADAQABHwEAAgEgARUADB8EABUB8AMfIQAB",
        "DR8GEAEAAgEABS8KEBHQAw8OMAwPBSAMDwhQAR8D8AICDw6ACg8JYB8C8AEBHwPwAAMfAeAGDwpADQ8DBv8CBJAHjwgBDg8EQAYHAvADBA8NCAIB",
        "8AQBBAkODwOQAo8DDg8CMAkLBmABH6ABnwoA/wACsAF/CwFACw8FEAMPDUAhkAZ/DjAEHwRACB8G4ASPCCAEDw5gCw8G4AKfBAAfoAkPB8ABjwcg",
        "Aw8NAAMPDQIADQ8D8AMfAQufAa8M0AMPDjAMDwUgBg8NYB8EAAECsAIBAAIPDlABAgADDw1gDg8EAAHgAR8D8AADHwHgBg8KQA0PAwECAYAEDw4Q",
        "AQIBkAcfHh8eDwgABw8L0BGgCz8LBSACAXAREAEHDT8KkAKPAw4PAtABH6ABDz4fHg8KAB+8HwKwAQ4tHx0LCR8uHwUQA48GkAYPDg0OHw0ODQQI",
        "BRAHDw0BIAoPDgXwAAQPDh0fDg0OCCAJDwZgBQ8N4AIfDg0ODw4NHgQA7wfAAQ8OHR8dDgcgAg8NEAMgDQ8C8AMfAQcJKA0PCQgZAQgnCQ8LJwgH",
        "0AMPDjAMDwUgAe8BkALPDhANzwPQAR8D8AADHwHgBg8KQA0PA7AEDw7gESAODwMQARAN/wAKsAIGCi8NBQAMnwsCCA4fDgoGA7ACAQABHxABAA7/",
        "A7ABIAUPDCABAB8CoA4PAvAAAR8BEAlvBRADjwbQAg8OIAYPCSAcAhACDg0DIAoPBrABIB8CIAIBEARwAQYCEBGwASAJDwdAH6sNDwfwAQEfAVAB",
        "Dw1QDQ8CMAHQHwFADA8CcAQPCfADAw8OMAwPBTAK3wGQAg8eLR4tLhAIH30eDwPQAR8D8AADHwHgBg8KQA0PA7AEDw7wBA4PA0AGH84PCuABBgwf",
        "HRloCg4vCwXwAwEfMA8ObR8OTQ4fAeAFDwxAHwKgDg8C8AABHwEQETALDwUQAw8NUBHQAg8OIAUPCSABQAIBMAoPBvAAHwIgC/8CCfAACQ8HQB+g",
        "CQ8H8AEBHwEQDz4fXh9OD9AfAkAFBgFwAgcE8AMDDw4wDA8FMAYPDaACsAFACA0EYAMPDfAKAR8D8AADHwHgBg8KQA0PBLAEDw7wBA4PA0ABDg8C",
        "wAHwAgMKHwwDUAcODw4JAvAFAR+wAh8EYAHwAAUPDEAfAqAODwLwAAEfAXAMDwUQBA8N8AYCDw4gBQ8J4AoPBvAAHwIgCw5dDh9tDgnwAAkPB0Af",
        "oAkPB/ABAR8BEP8F0B8N/AcNDgKwBB8wDA8FMAIfAvANDQ8IcA4PAvAJAR8E8QAEHwHgBx9OHwSwBA8O8AQODwNQCQ8I8BICCh8JARACDA8OCAHw",
        "BwIfsAgPC/AJBQ8MQB8CoA4PAvAAAh8BcAwPBRAEDw3wBgMPDiAFDw7tDg8G8AAfAqAMDwfwCQkPB0AfrA4PB/ABAR8BEAIgAQ8NUA0PAiABAsAB",
        "/wwCsAMZASAMDwVADQ8G8AwCHwNwCw8G8AkB/wYB4AePBLAEDw7wBA4PA1AEDw7wFAQNDw0DBg4PCgLwCQIfAZACHwPwCQYPDED/AAPwAAIfAXAM",
        "DwUQBA8O8AYDHyAG/wMG8AAfApAGDw3wCgoPB0DvCPABAh8BUAIPDVANDwLwAwIBkAMPDgKQAQLwBAwPBUAKDwnwDAkPDIAIDwrwCQP/BgLgEWAB",
        "wAUPDvAEHwRgDg8E8BUJLw4F8AsDHwKQCg8J8AoGDw0wAQ8OvQ4PBPAAAx8CcA0PBhAFDw7wBgQfARAR8AER4AEfA4ACDg8D8AoLDwhAAcAR8AEC",
        "HwJQAg8OUA0PA/APCw8H8BENDwZACA8N8AsBHwSABQ8O8AoB8AQB8BcGH/ADARoEYBkE8BYGHwfwDAMbApABBwHwCgYNDPAWAxsCcAkKBRAEGfAG",
        "AxgB8BYCGwOAARfwCwcJBvAWAhgCUAEWUBYC8A4BCw3wEhoFQAYPDgHwCgIJC5ADDQsB8EYDFwHwNwQJ8P/wMAHwGhHw//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w7gkPC7ADAZAB8H0LDQfwBAEeAvAnAfAjAvATBQgB8D8B0CHwBwHw",
        "BwQC8FQHDwoAAQ0DYAINDAJwAQwF8AQBCQwOTw4NCwcB8AMCBmAECg0OTw4NCgbwBQNgAgkMDj8ODQwKBfAHDA8HMAIB0AIfAcAEUAEJDQ5fDg0K",
        "BvAEBggAAQkDMAEJDB0uHQwJBEADwAkGcAUPCgKwFMABCwYQAQ0PDgZwDA0OHw4NB/AIBwwNDh8ODAXwCw4vDglwBQ5PDgnwAgYvDgsBEAEMBrAF",
        "Dh8HwAYfDgwEEAkFYAgPDYAKsAQfDg0IEAIOCwUBwAEHDAfQBw8JAAwPDgFQBh8NAlABDB8C8AMMvwvwAgEMDw0FMAXPCfACAQoPBEABDr8HQAsG",
        "4AsPBjAO/wIBsAkPCUAKLw4tHj8IMAYLAqADDw4BCg8NMAu/BCADDwoBkAgPDWACDS8IgAIMHwmwCQ8OAQABCA4fCgFAAz8OLwjwBwx/AfAJAl8F",
        "YAh/BvABCk8JAAELHw0FgAdPArAJPwwACA8NYAYPDHAHDwsBkAdPBgALLw4IAYADCi8OAsAGDwkAAg0PCWAEDg8NAkAKHwfwBB8LBQMiAwQGCx8E",
        "8AEDDC8KAhAKDw0FAgEgAQIECh8C8AILDw0BMAMfBgIBEBECBAoPDjADHwTQCw8GMA4P7h/ABh8FMAwPBnACCQ8OIAEODwewDQ8HAg4PByANDwcC",
        "MAECBAwPCyALDw2gAx8HcAYNHwwDUAQOPwSgAg4PCCABCR8MATACBAIwCA8O8AYBCQYEAwIBBB8D8AkBAwEAAQ0PCGAWBAIBAAEMDwnwAQIBEAgP",
        "CxAECy8LAlAFHwkCDA8JsAIBAAQPDgAEHwZQBg8MYAEODwygAgEQDA8IAAEFCj8IAUABCj8MBgHABg8JEAMfAjADEAINDw0BIAcfB/AEAR8DgAwP",
        "CPADBAwfDgUACw8HkAwPB/ACAg4PBzADDw6AAR8CIAkPDOALDwYwDQ8DwAIf0AgPDgEgDA8EgAEfAhAJDwzABw8NAAYfAhANDwNwBA8OEAUfBLAJ",
        "Dw2QBx8OBTADDg8NAwgPCrAHDw5ABA4PDKABHwPwDR8E8A4LDwjQCg8J8AUFDwswAgofDgUwAg4PCRAEDw7gAw8OEAoPDFAFDwtgBh8E4AoPCDAB",
        "Bw0fDQQgBA4fDQcC8AAGDwkgCg8HIAMPCQEAAg0PCxADHwjAAgVQAR8DgAgPC/AFBQ4fCQwPB5AIDwrwAwcPDgEgAw8OkA0PBBACHwXgCw8GMA0P",
        "AxABkAIf4AwPByAMDwRQBSANDAIABA8OAsABDg8EAAsPCRANDwMwAwcQAR8RDQ8JwAIfA5ACDB8HEAENDw0BAAIPDrABDg8FQAIODwmgDQ8F8A0f",
        "BPAOCw8I0AoPCfAFBQ8LUAQMHwkgCw8MMA4PA9ADDw4QAx8CQAUPC2AMDwvwAAoPCGAHDh8JAQkfDgbwAwYPCSAFDwsgCR8OBQACDg8GAAwPCsAG",
        "HgFAAR8DgAUPDTADBPAAAQo/B5AFDw0wAeANDwYgAw8OkAsPBhAJDwvwAAsPBjANDwMCCwqQAh/gBA8OARAMDwQwAQsPCBACEAIODwXgCQ8IAAQf",
        "AQANDwMgAQ0PBhAKBAAKDw0B0AwPBwADDA4fDgoBIAkfBwAJDw4CIA0PA7AJDwpQAx8EkAsPB/ANHwTwDgsPCNAKDwnwBQUPC3AJHwsBBA8OAjAL",
        "DwXQAw8OIA0PBkAFDwtQAh8E8AAKDwhwAQpPCQHwBAYPCSADDw4gAz8KAQQPDgkPDgHABR8HQAEfA4ADHzAIDwqgBQYwBQ4fCJADDw4wCA0EwAcP",
        "DCADDw6QCAYBAAMfA/AACw8GMA0PAwUfBoACH/AADA8GEA0PBCAEDQ8MAjABDQ8I8AAFDwwQDA8HAA0PBCAJDw4BMAYPDgLgBw8KAAZfCTAHHwkf",
        "BDAKDwSwBA8OYAgPC5AJDwnwDR8E8A4LDwjQCg8J8AUFDwuABQ4PDA0PCEAHA+ADDw4gCA8KQAUPC1AHDw7wAQoPCJAHLwfwBgYPCTAfIAEfAwwP",
        "CQAJLwXgCw8OQAEfA4ACHwIgDQ8LkAgPDUACDR8HgAIfASAMDwrAAQ4PAhAEDw5QBAJQDA8I8AELDwYwDQ8DAAgfA0ALBQACH/AABg4GEA4PBQAC",
        "Ch8IUAMMCvABAR8QBw8MAA4PBBAHHwMwBB8F8AAEDw0AAwQCEAYPDUAHLwpABwTAAR8CYA4PBIAIDwvwDR8E8A4LDwjQCg8J8AUFDwuQAw4vAfAG",
        "Aw8OIAQPDUAFDwtQCw8I8AEKDwiAAQwvDgLwBQYPCTAODyABHxAICQABDg8K8AAEHwUwAR8DgAEfAxACHwWQAx8FQAsvCXABHwIQAh8F0AoPBxAE",
        "Dw5ABQ8MATAIDw0B8AELDwYwDQ8DEAoPDQEgBR8SH8ABCQARIBUCAAkPCwPwDA0PAwACCAEACgsEAAUfBEABCQfwAQEfAVAfAUAIHwTwBQwPBWAH",
        "zwzwDR8E8A4LDwjQCg8J8AUFDwugAg4PDfAHAw8OIAEfATAFDwtAAR8E8AEKDwiACg8NAgwPDQHwBAYPCTAODwEQAR8gAQABDg8K8AENDwowAR8D",
        "gAEPDQMQBx8BoAsPC0ALDwwfCWABCAIgBw8O4AYOBxAFHzAHHwsBIAEODwPwAgsPBjANDwMgDA8JEAENDwkAAh+wAQ4PBZADEAYKAVAHDQ4H4AoP",
        "BgADYAEKBKAC4A0PBFAMDwNACR8NAfAECQ8IYAIfDHss8A0fBPAOCw8I0AoPCfAFBQ8LoAEvCPAGAw8OMA0PBDAFDwtABB8B8AEKDwhwBw8OAgAB",
        "DA8MAfADBg8JMA0PARABH0AFLwLwAAcPDjABHwOQBDANDwqwBB8BMAsPBwYfCbAMDwngATADGAEAAgsfCFABBPADCw8GMA0PAyACHwMACQ8NAQAC",
        "H8AKDwywAg4PDAEwCz8D0AgPCAYPDAMgBC8OCgFwCQ4C0AwPBVALDwUwAQ4PDQ8J8AQHDwpwDg8D8AoDEaAfBJABErACMAsPCNAKDwnwAQYCEAUP",
        "C6AFDw4fBfACBhADDw4wCw8GMAUPC0AHDwzQBCAKDwhgAx8EIAENDwnwAwYPCTAOb0ALDwsPCPAAAh8DIAEfA9AEHwTADg8GMAsPBwAGHweQAx8D",
        "8AgGDg8OBfAMCw8GMA0PAzAHDwwEHwQQAh/AAx8DEAIBYAEEDQ8NAhAKDw4FBg8J0AYPCgcODw4GEAcPHR8IUAELHwbQCg8HUAoPBjAGDwwDHwTw",
        "AwUPDHALDwbwCv8NCKACDwwIBAELDwjQCg8J8AABHwsEBQ8LoAkPCQgPDgHwAAMPDgkGDw4wCQ8IMAUPC0AJDwnAAg8NBwEKDwhgCw8IQAMfBeAJ",
        "BgAGDwkwDh0cHQ4BIAIPDQMPDfABDQ8HIAEfA9AKDw3QCQ8LMAsPBxAHHwWACQ8M8AkFDwoB8A0LDwYwDQ8DQA0PDg8IIAIf0AwPBxAJjwYCDA8N",
        "AQUPDgMQHtAEDwsAAQkfCEAHDwlAAgwPDgXgCA8IUAkPBzAKDwcACA8M8AMEDw0AAgFACg8IsBGw/w0IoAVPDg8I0AoPCfAAAw0vDg8LoA0PBQAM",
        "DwrwAAUOPw4BIAgPCjAFDwtADA8GwAU/Dg8IUAQPDQFQBw8OAcADHwcGDwnwAAYPCAAMDwLwAAkPDCABHwPAAR8H0AQfASALDwcgCQ8OA2ABDg8G",
        "8AoC8A8LDwYwDQ8DQAUfDDACH9AHDwsQCA8MSgwPBgABDA8MDg8FIAsPAsADDwwgBA4PCTAGDwkwBx8MAvAACA8JUAkPCDANDwMAAQ4PBfACAg8O",
        "AA7/BgewAgGwHwSQIaACBggKDj8MBwKgCg8J8AIDCA4fDgcBcAEfAgADHwTwAQMIDR8OCAIABg8LMAUPC0AODwPQAQUKDh8NBwEwCg8GcA0PCdAG",
        "HwsPCfAACQ8CAAgPB/AABR8BEAEfA8AHDw4B4A4PBCALDwcwCw8NAVAHDw3wAgv+BA8CwAEJChALDwYwDQ8DQAUfBjACH9ADDw4QCA8FQAcPBhAB",
        "DB8KMAgNAsACDw0wAw4PByAGDwkgCw8OB/ACBw8KUAgPCSACDw4gBw8M8AICHwAOHWwfDWwdDgfwCh8E8A0DDE8MBYAKDwnwBQgvDgcBUAMPDSAI",
        "DwzwAwNPFQ8MMAUPCzABHwHwAQELLw4HAg8OH54fAtAELwkQCJ0JAQAMDRAFDwvwAAEfBBABHwOwAQ4PCPAACw8IIAsPBzABDQ8LQAEODwXwAgr/",
        "BQHQHhALDwYwDQ8DMAMOHwswAh/gHwEACA8FQAcPBiADHwcwAwHQAQ8OQAMJASAGDwkgAwoC8AMGH24PCiAFDwsgAQ4PBPABAR8BgAUPDfAWHwTw",
        "DgsPCAUJDg8KgAoPCfAFBQ8NCh8KUAYPCyABHwbwAgMPDgEHDgYEDwwwBQ8LMAIPDvADCg8KCQ8NAu8K8AAGHwkQCJ8MDQYPChABDw3wAQ0PBxAB",
        "HwOwBx8C8AAHDwsgCw8HQAMfBjAIDwzwAwkPCfAAAx/gCw8CAAsPBjANDwMgAQ0PCh8CIAIf4A0PAwAIDwVABw8GIAkfDgLwBB8gBwpZDA8NWQoL",
        "8AEFnwsgCA8IMAkPCvABAR8BcAEODwbwFh8E8A4LDwggBQaACg8J8AUFDwsAAwsKUAgPCTAKDgbwAgMPDhABAgMPDTAFDwswBA8N8AMKDwgAAgcA",
        "AsAB8AIIDw4BABFwAQYPDg8HIA4PAfAACg8JEAEfA6ABDg8I8AEEDw4gCw8HUAcfAxACHwTwAwkPCfAAAx/gBw8GAAsPBjANDwMgCw8MAQoPByAC",
        "H+ALDwQACY8GIA4PCA8M8AQfARAJ/wEO8AEFDwtwASAKDwYwBB8C8AEfAXAJDwvwCwIBkB8EgAEC8AMLDwjQCg8J8AUFDwsgAlAJDwcwAgHwAwMP",
        "DjADDw4wBQ8LMAUPC/ADCg8IMALwEQwPCcANHwUgDA8E8AAIDwwQAR8DoAkPDgHwAQIfAhALDwdgDA8MEAYPC/AECQ8J8AADH+AEDwkACw8GMA0P",
        "AxAIDw4CAAYPCyACH+AKDwYAB4oFEAQPCwAMDwXwAw4PARAJDwfAAQ8O8AEFDwywDA8FQA4PB/ABHwJwAQgCkBHQAv8KAfACCw8I0AoPCfAFBQ8L",
        "MAYIBgMCAAsPBfAJAw8OMAIPDjAFDwswBg8K8AMKDwggCQ4E8BADHwIAAYABBR8EIAoPBvAABAgDEAEfA6ADCwfwAwoGARALDwdgAx8GEAID8AQJ",
        "DwnwAAMf4AIPCwALDwYAARANDwMABB8EEAEfARACH+AJDwbQCQ8HAAQPDPADDg8CEAkPB8ABDw7wAQQPDLAODwNACQYB8AEO/wgE0AL/CgHwAgsP",
        "CNAKDwnwBQUPCzAJbwsIBgUDAfAEAw8OMAIPDjAFDwswBw8J8AMKDwgQAg4fA3AGDA4fDg0MAuAJDwoADp8ADQ8DIAgPB/AFAh8D8BYLDwdwCA8O",
        "AfAHCQ8J8AADH/AADwwACw8GAAoNAA0PBAAFDwYwCw8FEAIfAdAIDwfQDA8DEAsPBPACDg8CEAkPC8gJDw7wAQQPDLAfAvAJDg8N/AQfA+ACAZAf",
        "BIABAvADCw8I0AoPCfAFBQ8LMAYKCw0Onw0LCgfgAw8OMAIfMAUPCzAIDwjwAwoPCCACDQ8NAWAObwOgAiACHwMNDxsNDw0bHwAHDwcgBw8I8AUC",
        "HwTwFgwPB3ABDQ8J8AcJDwnwAAMf8AANDgALDwYADgsADg8EEAJACA8JEAMfAdAIDwcGDIsMBAEfIAYPC/ACDg8CEAn/AQ7wAQQPDKABHwHwCQ4P",
        "A/AEDg8D8AsfBPAJAgEgCw8IEAECAYAKDwnwAQIBEAUPCxABAkABHxcJCgwOPwqwARADDw4QEQIfMAUPCzAIDwjwAwoPCDACDg8IYB8EIAIEAZAE",
        "DwYgCAUADQ8QBQ8IEA0PAAEPDSAGDwoBAvADBB8F8BYNDwmABR8C8AYJ/wXwAAwPAAsPBgQPBgAWAnAFDw4QAhYB0AgPCAavBQMPDSABDw4C8AEN",
        "DwIQCQ8HwAEPDvABBA8MoAIfkAHgDg8D8AQODwPwCx8E8Am/CYAKDwnwAAOfDEABHwFQAgQHBqADjwUBHzAFDwswCQ8H0AMPLh8uDwgABg8OYB8C",
        "8AAIHwhADQ8QBQ8IEA0PEAp/DPADARQCYAcD8A0VA1ABAhAMDwnwBgoOrQ4fPQ4PAeAKCwALDwYKDgGwAwsH8AQIDwgRgAEABg8KMAPwAw0PAhAJ",
        "DwfAAQ8O8AEFH74ffh8O4A4PA/AEDg8D8AsfBPAJHy4vLg8JgAoPCfAAA58MQAEfAUAGAtADDw4NDh8NHgUBHzAFDwswCQ8H0AOfCBAODwVQHwLw",
        "AQYfCTANDxAFDwgQDQ8QBR9NDgzwDAMMDw0B8BQDDQwQBh8C8AoBBFABDg8F8AgLDwYEBvAUCA8IwAgPB/AIDQ8DEAn/AQ7wAQb/Cg7gDg8D8AQO",
        "DwPwAAMCEWAfBPAJATALDwgwAYAKDwnwAQIBEAUPCxABAkACH0ADDw4C8AEDDw4wAh8wBQ8LMAkPB+ABIAoPCBAREAoPCVAfAvACBR8HIA0PEAUP",
        "CBANDxABDw7wEQEJLw0D8BMHLwUQDQ8J8AoIDwpQBQ8OAfAHCw8GIAoO/QEODNAIDw7NDg8ObQ4L4A0PAxAHClkfaQoL8AERsAUPDVADEAEC4A4P",
        "BfIEDg8D4AVPDQwKCAcFHwTwDgsPCDADEWAKDwkgAQIB4AUPC4ACHzABDQ8K8AIDDw4wAh8CIAUPCzAJDwfwAwoPCFAHDwtQHwLwAwUfBBANDxAF",
        "DwgQDQ8gDA8D8A4BBw4vCPATBAwfDgUgCB8C8AgCHwZgCg8K8AcLDwYgCv8DDNAK/woL4A0PA5ANDwTwFwYPDEAEDgrwAg7/CAPgC88OCwkGA/AK",
        "Cw8IMP8CB+AFDwuAAx8wCg8NAfACAw8OMAM/DhwPDQMBEAkPBvADCg8IUAUPDFAfAvAEBw8OAgANDgEABQ8IEA0OARAIDwfwDAIIDi8JAvASAwsv",
        "CQEwAw8MA/AICw8McAIfBPAGCw8GIAIBYAoPB2AR0BHQDQ8CIAIMBgABAuAODwOQCA8IgBHwDAYPDDAGHwoB8AEdnB8NaxwNA/AAARIDFAUHCQsN",
        "bw4KBgLwBgsPCDD/AgfgBQ8LgAMfIAkPDgPwAwMPDjADCgsMDQ5fDAkMDwbwAwoPCFAEDw1QHwLwBQsPC0AGDwhgBg8K8AoFCz8KA/ASBQsvCwNg",
        "A/AJCA8OAoAJDwzwBgsPBqABDg8D8BcODwIQBQ4PDPACDv8JCPAMBw8MEAEKHwfwDgoPDQHwFwIEBwoOTwwE8AQMDwkwAgHQIeAGDwyAAx8QCA8O",
        "A/AEAw8OkAEDBggLDj8NBwLwAQoPCFAEnwLwBQIfBTAGDwlgBA8O8AoJHw4IAvATCS8LA/ASBR8FkAMfBfAFDA8HoAYPDfAYHwIBCh8I8AMOLfwE",
        "DQ4I8AwIDw0QCw8NBPAOCg8OAvAdAgYLHwvwBQ0PCvAWBw8NgAQfEAEKBPAFBB/wAAMHDC8L8AELDwlQBJ8D8AYHBEACBANgAgsIAfAJAQoF8BYB",
        "DAkC8BUFB7AKBwLwBQwNB6ADCgfwFwIdAgAHDQTwOwcMCxABBvAPAx4D8CECBwHwBQwNCfAWCA4NgAMaAfAJBBsB8AICCAoB8AEMDwrw//BhAgPw",
        "tyHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CsARMB8O0BEvDkCQ8M8A4JDgpQCAsFkAUL",
        "CfAKCB8D8AoJA/AACAkH8C4CIAHwCBGgBPACCA8M8Bch8AYhwAYPDvAHAwHwBgEV8AQGDw1QBwLwCAEwCy0HYBXwCgcfoAoPCvAJBBnwFxQCYAgP",
        "C/AOCA8JUAoPB5AHDwvwCgcfAvAJBx8JAdAMDwrwEgIHAQABDA0OHw0JAdAEDgUAAy/+BC8FkAcPAiABDQcBkAcPC/AFBgwD4A4PCvAECD8OB6AE",
        "Dw3wBgQODAHwBQQf8AQFDwxACB8KA/AFAQsJEAJPAkACDg8LA/AIBg8NoAkPCfAJBw8OsA0OLw0F8AQMDwhgBw8KIAIeHw4KAfADBw8JUAnfCvAK",
        "Bh8B8AkIDh8NAsALDwjwBRcEAYAHDwsABG8L0AsPDAAD/woFkA4PCSAHLwoEQAcIAAYPCvAEAw4fCdAMDwnwBApfBZAEDwzwBQINHwwBYAMSkQUP",
        "DvAEBQ8LMAEKPwkB8AMEDg8JAAEEAgEODwMgAg0HDS8H8AcFDw2gCQ8I8AkGDw2gA2/wBAsPB2AHDwogBR8eHwfwAwcPCFAJDw2cDQ8J8AoFH/AL",
        "AQkfDgOwCg8I8AUOLw4KBwQBMAwPCAAEBgQDEggfA8AEHwMAApAEDwyQAQIBkAcPDiADDj8NCAIQDQ8EBg8KAAcODw4MBMABCC8MArALDwjwBAMC",
        "AQABCg8LkAQPDPAGAQsfDAFAAe8O8AQEDwtQAQcOHw4G8AMDDg8GMA0PAyAKDwkABQ0fCwHwBQUPDKAIDwjwCQUPDYABBAIEAhACHwLwAwsPB2AH",
        "DwogESAJDwnwAwcPCFAJDweQBw8J8AoFH/ANBA4PDgOgCg8I8AQBDH8MCAUDHwNwDg8H0A0PCbAEDwzwBwEODwQgCg8XDS8KCA8LAAYPCgALDw4v",
        "A9ACCx8NAaALDwjwCQMfkAMPDPAICR8JQAHvDsACDAIwBA8LcAEHDh8LAfACBA8OAiANDwMQBA8NARABCR8NAvAEBA8MoAgPCPAJBQ8NgAkPB0AO",
        "DwLwAwsPB2AHDwpwBw8J8AMHDwhQCQ8HkAcPCfAKBR/wDgIODwygCg8I8AYIHxQHCg1PDIAKDwrQBg8OsAQPDPAICg8JIAoPBRADCQ4vAwAGDwoA",
        "AhABCg8J8AAIHwwBkAsPCPAKDg8DgAMPDPAJCR8FQAIBoAQPDrABDQ8NAiAEDwuQAQofDgTwAggPCyANDwMAAQ4PBEAFDg8OA/ADBA8MAAECAWAI",
        "DwiAEdAFDw1wBh8GQA4PAvADCw8HYAcPCnAHDwnwAwcPCFAJDweQBw8J8AoFH/APAx8HkAoPCPAHCg8NASABBQkfB4AHDwzQAh8DoAQPDPAIBQ8M",
        "IAoPBTABDQ8IEAYPCkAFDwvwAQYfCJALDwjwCgwPBQADEUADDwxQAQIDAfAACw8OAfABBA8OwAYfDQEQBA8LMARgBQ4fBvABAQ4PBBANDwMACg8I",
        "YAMNDw4E8AIEDwwAA/8GBdAFDw1gBB8IUA4PAvADCw8HYAcPCnAHDwngCAsFAAcPCFAJ3wnwCgUf8BAJDw2QCg8I8AcBDQ8JQAMfAYAEDw7gDQ8G",
        "oAQPDPAIAh8BEAoPBTAGDwwgBg8KQAYPCfACCR8CgAsPCPAKCQ8IAP8EBPAAAg4PB/ABBA8O0AQODwwBAAQPCyAHDwVgAQwfCPABBggBEA0PAwAC",
        "CYACDQ8OA/ABBA8MAAMPfQ4PDo0OBdAFDw1QBB8JYA4PAvADCw8HYAcPCnAHDwngCg8FAAcPGA8NBhAJDwyaDA8J8AoFH/AQAh8EgAoPCPAIAx8D",
        "MAkPCpACHwHQCg8JEBFgBA8McAEC4A4PAxAKDwUgAw8OAiAGDwpACQ8H8AMNDwiACw8I8AoIDwkADw5tH20ODwTwAQcPDfABBA8O4AMODwkABA8L",
        "EAgPDgVwAQofCOARMA0PAzACcAINDw4D8AAEDwygCA8I8AkFDw1AAQ0PCXAODwLwAwsPB2AHDwpwBw8J4AkPBQAHDwgKHw0QCQ8HkAcPCfAKBR/w",
        "EQkPCoAKDwjwCQgPDCABDg8DkAEfA9AHDwwQCP8F4AwPBRAKDwUgBAwFMAYPCkANDwTwAwYPDYALDwjwCgYPCoADDwzwBQEdAxABDg8E8AAEDw7w",
        "AAMODxQPCwAKDw0DoAkfCdAJvw6AAg0PDgLgBA8MoAgPCPAJBQ8NUAEGgA4PAvADCw+OH44PCuAJDwUABw8IEQ8OEAkPB5AHDwnwCgUf8BEEDw2A",
        "Cg8I8AoNDwcQCA8LsA4PBdAFDw4QCA5tDh99Dg/gCg8HEAoPBVAREAYPCjAFDwzwBAEODwNwCw8I8AoFDwyAAw8M8AYfAiAKDwfwAAQPDvABBA8N",
        "BA8cDwsBwAkfCMAIDwyJDw2QAg0PDQLQBA8MoAgPCPAJBQ8NAAUO3R8tDgjgDP8GC+AJDwUABw8IEB4QCQ8MmgwPCfAKBR/wEQEfAXAKDwjwCgQP",
        "DgIACQ8FsAwPBtADH6AEDwzwCQgPCRAKnwMABg8KMA0PBvAFCw8IcAsPCPAKBA8NgAMPDPAGHwIgBg8K8AAEDw7wAggPCS8H8AAMDgPACA8HcAEP",
        "DaADDg8GoAQQBA8MIAodTA4PDlwdBfAABQ8NAAX/BQngEXAHDwqQAeAJDwUABw8IEB4QCd8JsAECAaAFH7ABAgHwAw0PBHAKDwjwCwoPChACwAsP",
        "B9ABHwIAAnAEDwzwCQYPChAKDwxbDg8DAAYPCiAIDwvwBggPC3ALDwjwBAFAAx8QCg1MDQ8OXA0L0B8CIAMPDfAABA8O8AMMHw0DUAEMBnAS0AgP",
        "B3ABDw0QGAFgBgWgBg8EAAQPDCAL/wIGwAEQBQ8NAAECAcAODwIQAQLwCQcPCvAKCQ8FAAcPCBAeEAkPB5AHDwmwA/8OA6ADEUALDwZwCg8IQBEC",
        "AfACAh8E4AoPCOAfBAoOAkAFAAQPDAEJB1AFCwHABQ8MEAoPBVALDwMABg8KEAYPDgLwBgUPDXALDwjwBAx/AQAK/wAL0B8CIAEfAeAEDw7AAUAD",
        "HwtgCR8MA/AGCA8Niw8NAAMfDQXwAwwPDgMEDwwgAgFQCA8IYBGwAg4DAAQPDfABDg8C8AYCAUAHDwpQAQLwAgkPBQAHDwgQHhAJDweQBw8JsAP/",
        "DgOgDv8NBfADCA8M4AkPCeANDwQLDwwwBw8IBA8MBB8EMAMODwXABA8NEAoPBVALDwMABg8KAAcPDgPwBwMPDnALDwjwBAkPDk0OAgAKDwUwAw8M",
        "QAUPCtAfAjAfAiABAgGABA8OwAkPTi9ODwUEDC8KAfAECb8OAAEHDh8JAfABAQ0PDQUPDKAIDwjwBQsPDgMEDw3wAQ4PAvAGDv8ADvACCQ8FAAcP",
        "CBAeEAkPB5AHDwmwAQMCoQYfsQIDAaAO/w0FsBYFBAIBAAEODwbQCA8K4AwPBQENDwcQBA8OAwQPDAAGDw4BEAINDwjQAw8OEAoPBVALDwMABg8K",
        "AAgPC/AAAgMCQQMfcQsPCEESA7AHDwlwCg8FMAMPDEAFDwrQHwIwDg8DIAfPDsAJ7wUQBAwfDgPwAwGwASABCh8NAvABAQ0PDQ8MoAgPCPAFAw4P",
        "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",
        "8BYDDg8G8DMBsAoPCnAFHwHwBg0PB/AZAgUJDg8OA4ALCgHQAgsKmRoHcAEMDgXwAgoPDgJwCQ8J8AsCDw4DEBHAEfAEEUAHDApQAfAHCA8K8BQC",
        "AfAIAQLwAwYNCaABDgwE8DkEDgXwFwgPCfBCBQFwAQoF8AccB/AdBQSQAfAZEvADAQ0GgAoPCvAMBgLwQCHwUgHwPAHwGQXw//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wLAIT8P/wLhMC8AgB8BkHQAoHsAkLB/AcARkD4AMIBPAqARIB",
        "8AEDBsAGHwHwmAEiAfA5BxwB8BYLDw3wGQ4PCPAHAQsFwAcLDQ5fDg0KBbAJDwUgCh8NBZAKDwjwHAIfBeALHw4LBgHwJQ4/DgbQAx4BsAQPDvAH",
        "AQsBYAEFCQsMDR5fLh0MC/ArEhHwAgECA/ANCF8NBvAEAQYJCx0efx4NDAsIA/AMCB/wFwoPDPAZDA8H8AcKDwywCD9OTwSgCw8NIAIIDh8JgAoP",
        "CPAEAQTzBgQfBNACCw5PCwXwEQHwAAFvBMADHwiwBA8O8AcLDwtAAQgO/wQC8CUDASAJ/wcM8A0MfwTwAgMO/wYH8AsHDw7wFwkPC/AQGgVQDA8G",
        "8AcGHwWgCw8KAnACCw8KoAMfBjABCh8JcAkPCPAEBP8KA/ABAgYKDi8OBwHwDQIf7Q8KAwEAAw4PC9AJDw6wBA8O8AcEDg8JIAENHw0IBgQDIhEi",
        "EwQFBgcJBaAGBPMKBAUBkAINCyAJ/wcM8A0GBAIBEAIMDwrwAgsfCwcFBKMUBggOHwLwCgYPDvANGgZgCA8K8BAODwZQDA8GEAwOHw4LBOANDwug",
        "DA8FkAMPDrAKDwxQBx8FYAkPB/AEA/8KAvAEAQUKLw4H8AwB/wIIMAUPDtABDg8EoAQPDvAIBB8JAAEMDw0F8A8B/w4DkAkfCRASAXALDwiAAQLw",
        "FAUPDvACDg8J8AMCDg8H4AUaAWAGDw7wDR8HYAgPCiAEDi8OCwLwBQ0PBlALDwYAAV8O4AYfAQABcAwPBaAfAqADHwJQCQ8NYAkPB/AEAx8CcAcP",
        "DYACHwLwBwIIDh8NBPAKAR9QCw8GQAcPCDABHwPQCg8JoAQPDvAJBA4PHQ8NAjAC8AsB/w4DoAofB7ALDwjwHwEfA/ABDg8F8AQKDwrgBx8BYAYP",
        "DiAGHQ4fDQbwAg4PB2AIDwogCF8K8AUMDwVQCw8GAAIFAhEEHwLgDg8FAAkODAkHBgQCAAwPBaAdArANDwdQAQ4PBVAJDwfwBAMfAnAHDw2AAh8C",
        "8AkBBw4fB/AJAR9QCw8GQAcPCEANDwXQBQ8NoAQPDvAKAw0fDgJAHAQwBwVQCQOwAwGgBx+wAQIBsAsfA6ALDwjwBgMKBPAHDQ8F8AEODwTwBAcP",
        "DeAGH3AGDw4gCm8D8AENDwZgCA8KIBQCEQoPDPAFDA8FUAsPBmAfA+AKDwoACp8LCAYEAmAC0AgPC2AIDwlQCQ8H8AQDHwJwBw8NgAIfAvALAg0f",
        "CvAIAR9QCw8GQAcPCEALDwfQAR8RAgFgBA8OkAEC8AALDwdAAh8FMA4PBzAEHwPwCAcf8AsBDQ8MoAsPCPAGBx8NCAPwBAsPCPABDg8E8AQFH+AF",
        "H3AGDw4gBwUDEgQfBvABDQ8GYAgPCnAGDwzwBQwPBVALDwZgHwPgBQ8NABEDBAYICgsNfw4MCggHBgUCwAQPDmAFDwxQCQ8HUAHAAh8CcAcPDYAC",
        "HwLwCwg/C/AHAR9QCw8GQAcPCEAJDwjgDA8EBf8I8AAKDwdABg8OASAEHwIwCg8N8AkHH/AMAx8HkAsPCPAGCA4/DAcB8AEJDwrwAQ4PBPAEBB8C",
        "0AUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AUMDwVQCw8GYB8D4AIfAYAMDwcFBwkLDA5fBcABHwIED04fbg9eDwrAAh8CcAcPDYACHwLwCQEKHwoF",
        "HwrwBgEfUAsPBkAHDwlABw8K4AoPBgUPHl0OH40eD/AACg8HQAsPCjAKDwswAh8G8AkHH/ANBx8CgAsPCPAIAwcMPwoD4AcPDPABDg8E8AQCDggB",
        "0AUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AUMDwVQCw8GYB8D8AAODwSADA8FUAEDBAcJDATQDg8U/wcKwAIfAnAHDw2AAh8C8AgCDB8IEAQfCfAF",
        "Ah8BQAsPBkAHDwpABg8L4AgPCJAEDw6gAfAACg8HMAIfBCABDg8FMAgPDgHwCQcf8A4MDwuACw8I8AsFTwwGwAUPDvABDg8E8BYFH3AGDw6ADQ8H",
        "8AENDwZgCA8KcAYPDOALBzAMDwVQCw8GYB8D8AAMDwYACwgGBAIgDA8F8AsLDwYRQB8CQAkPB0ABAsACHwJwBw8NgAIfAuAJAlAFDg8OBDAFHwXw",
        "BRJQCw8GQAIEA0AFDw3gBw8JkAQPDvAMCg8HMAcPDTAGDw4wAQ4PB/AKBx/wDgQfBHALDwjwCwQPDgIIDh8GsAMfAfAADg8E8BYFH3AGDw6ADQ8H",
        "8AENDwZgCA8KcAYPDNAGHwggDA8FUAsPBmAfA/AACg8IAF8NCw4PCAQC8AkJDwhgDg8DQAkPB/AEAh8CcAcPDYACHwLQBx8JARABCR8LAlAIDw4D",
        "8AwLDQbABA8O4AYPC5AEDw7wDAoPBzANDwcwDQ8HMAcPDgHwCgcf8A8LDwtwCw8I8AsEDw4gBgwGsAIfAvAADg8E8BYFH3AGDw6ADQ8H8AENDwZg",
        "CA8KcAYPDNACDR8JEAwPBVALDwZgHwPwAAgPCgAFBgcJCw1/DQwKCAYFAwLwAAgPCWAODwNACQ8H8AQCHwJwBw8NgAIfAtAHDh8NBAABCg8HgAwP",
        "DPAGAfAFAx8B0AUPDJAEDw7wDAoPByAEDw4BIAQfASABDg8H8AsHH/APBB8DYAsPCPALBA8OQAGwAR8E8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAI",
        "DwpwBg8M4AELHwgADA8FUAsPBmAfA/AABw8LcAENDwoJCw1vCfAABg8LYA4PBEAJDwfwBAIfAnAHDw2AAh8C4AEIDh8IEAKQAx8G8AUJ/wgC0AUP",
        "DBALDl0OH30OB/ACCg8HIAsPCDALDwgwBw8N8AwHH/AQDA8KYAsPCFARAvACBA8O8AMfBfAADg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAB",
        "CB8GDA8FUAsPBmAfA/AABg8MgAwPBTABAwUHCQwI8AAFDwxgDg8EQAkPB/AEAh8CcAcPDYACHwLwAQILHwrACQ8OAfAECP8IBNAFDwwQC/8DB8AR",
        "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",
        "BQo/DQgEAvADCB8OA6ABHwHwCAsPBiAEDB8OBVADDC8MBgGwAgkOHw0D8AEGDh8OCAGQAgkOLwkB8AABCi8OCAHwABkCgBIgBQ8O8AcDCA0fDQVQ",
        "AwkOHw4JAuAHHw4DgAMFAwEQDA8H8AIBCR8LUAEfXi9uDwPwBAEIHw0Ojw0KBw4PBvAJBA8M8BcDDw3wFgUODwYwCA8IQAcPCOACDA8OA4ACH1AH",
        "DwrwBgQIDE8LBgLwCAUODw4DkAEfAfAICw8GQAUNHwgwBy8LBPABAgovBuAJLwkB0AEHDh8MAdADDh8OBwHwAg4PBNADH/AKAwofBxABBgwvDQcB",
        "8AIDDg8OAzAIB3ALDwfwBAcfClABYAkPB/ADAQKQCQ8IAAECBAYICgwOTw4B8AkEDwzwFwMPDfAXBg8OASAIDwhABQ8K8AELDw2AAh9QBQ8MwAUD",
        "cAILTwwD8AoDDg8OAoABHwHwCAsPBlABCh8LEQsfDQXwBQQNHwbACh8NBPACAQofDQOwBS8JAfAEDg+tMAMf8AwEDg8ICQ4fDgkD8AYCDQ8OAhAF",
        "HwRgCw8H8AUGHwYgAgwCYAkPB/ADBA8MBwFgAg8OAXABBAcfB/AKBA8M8BcDDw3wCQQNBwGgCw8HIAgPCEAECgTwAQENDwZwAh9QBA4JsAQODwhQ",
        "Bx8OBwEFDB8IAfAJBB8NAXABHwHwCAsPBnAGHx0fCQHwBwELHwagCh8LAfAFBQ4PDgSQBh8NBPAGDq8NMAMf8A0FLw4KBfAKAg0PCwAEHwtwCw8H",
        "8AYHDw4CAAMODwtgCQ8H8AMIPwsFUAoPB5AGDw4B8AoEDwzwFwMPDfAJCC8JA4AGDwsgCA8I8AoHDwxwAh9QEcAEDB8NAxABCx8IATAFDQ8NAvAJ",
        "BR8LcAEfAfAICw8GgAMNHw4E8AsLHwWACR8J8AgDDQ8OAnAFHwwB8AcODwRgBQ8MMAMf8AUCAWAMDwoBYAEC8AQDHwkODwwBcAsPB/AHCw8MBQ4P",
        "DQJgCQ8H8AMCBQkOLw0HASAEDw2QDQ8I4AsOrR+tDgrwAAwdbA0fjA0OB8ADBwwvDAUwEQADDw4gCA8IMAHwBQIfAWACH/AHBg4fBwMNDw0DYAEK",
        "Dw4E8AkHHwZgAR8B8AgLDwaAAw4fDgLwCwELDw4CYAUfCvAKAg0PDQFQAx8KAfAIDg8EYAUPDDADH/AFDP8EC/AFBy8MAYALDwfwBwENLwsBcAkP",
        "B/AHBD8OCSANDwVwBg8OAeAL/woK8AAM/wcH8AADCi8MBQAB/wAO8AYNDwNgAh/wCAEJPwoBkAYfBvAJCg8OAlABHwHwCAsPBnACDg8LDA8MAfAL",
        "AQ4PC1ABDg8L8AwDDg8JQAENDwzwCg4PBGAFDwwwAx/wARYQCwxrDB97DAoQFfABBR8NAZALDwfwBwIMHwggEUAJDwdAEfABHwYMHyAHDwxgAQ4P",
        "BvAAAgEQAg8OQAQPDEAEDw0gAQLwAAIBcAMPDZAR8AEFDw0MHwkAH8oPDfAGDA8EYAIf8AoEDg8Oyg0fB/AIAQ0PC1ABHwHwCAsPBmABDQ8LAAEN",
        "DwrwDAQfBUAKDw0B8A0GHwQwCA8NAfAKDg8EYAUPDDADH/AABA4PCgGAAh+QAgsPDgLgCD8CkAsPB/AGBQ4vBiAI7wvwAR8BAAMKIAEfA1AJDw3w",
        "BQIPDkAEDwxABA8N8A8DDw3wDQUPCwAEDAgADw6wAg8N8AYLDwVgAh/wCwIM/wEG8AkFHwRAAR8BYAcEoAggCw8GAAoDMAsPDAEQAw4PBvAMCg8N",
        "MAUfA/APDA8MIAQfA/ALDg8EYAUPDDADH/AAAwwfDQNwAR8BcAYvDQXAAgsfCAsPCZALDwfwBAEJHwkFDwsgCA8OPQ4PDj0eC/ABHwFgCg8IQAMf",
        "BPAFAg8OQAQPDEAEDw3wDwMPDfANBQ8LIAEADw6wAg8N8AYLDwVgAh/wDAEMDwwBoBHwCwsPDEABHwFQBw8OAYAHDwoQCw8GCQ8OAxAFDw0BMAYP",
        "DgLwCwIfBSANDwjwEAQfBBAMDwnwDA6vDTADH/ACBg4PDgUQAgEwHwIgEQABCh8NBdAGDg8OBQAEDw4BgAsPB/ADAw4PDQQQDQ8CgAkPB1AB8AEf",
        "AWAEDw5ABQ0J8AYCDw5ABA8MQAQPDfAEDC0LBCACBQMPDpAEDg0D4AUPC0Afyw8N4BFADL9QEfAFAQ0PCvAYCh8EMAEfAUAHHwwBgAcfCQALDwYC",
        "DQ8NEQ0PAyACBQAMDwrwDAoPCxAGDw4B8BEKDwoABA8OAfAMDbwwAx/wAwIMHwYADr8IAQwfCOAEHwsCIA0PBYALDwfwAwEODwMgCA8HgAkPB/AI",
        "HwFwDQ8EUAHwBgIPDkAEDwxABA8N8AMDTw0gCw8NCAaAAQ4fDOAFDwtA/wAN0AMPDUAMrQ4BQA4PAvABBQwbDR/LBvAABgNgCi8KMAEfATAGHwwB",
        "oAYfBQoPBgACDg8MCQ8IIAENDwQDHwPwCwUfAgAMDwbwEgQfAQoPB/AeAx/wBQkfBRuKGwgNDwwD8AENDwUwCA8KAAECAUALDwdQAQKwCg8HIAMP",
        "DIAKDwjwCB8BcAgPCvAHCQ8OPR9NDh9NDh89Dg8JsAEDAQACHxACCx8NAzABCCAHPwTQBQ8LQA8OsAIPDdACDw3wCA4PAfABBf8DB+AEDw4BQAof",
        "CR8BIAEfASAGHwwBwAcPDgsPBhADDh8OARABDA8LEAkPCvAMDg8GAw8N8BQODwcfAfAIEfAEAx8gEfABBx8FoAENDwnwAwgPCzADDw4ABv8CAqAE",
        "DwwwDg8BcAsPCfAIHwFwAw8OAfAGCf8OCfABDg8wBA0fBBABDA8JEAwPBgcPCdAFDwtADw6wAg8N0AIPDfAIDg8B8AEFDwzgCg8G4AMODwwgAgwP",
        "DgQADg8GIAEfARAIHwsB4AkvBiADDg8IEAMNDwsBEAIfAvALCg8ZDwfwFAovCvAJCv8MC/ACBQ4PBZALDwjwBAIfATAODwMG/wICsA4PAiALDwRw",
        "IvAIHwEQEgEwDQ8GgAECAZACATACDw5ABA8MQAQPDUABAvABDg9AAQsPDgMCDB8GAAEfEQ8N0AUPC0APDrACDw3QAg8N8AgODwHwAQUPDOAKDwbw",
        "AAQfCAAFDg8NAxAJDwsgAR8RCx8K8AIMHwYwBg8NAQAMDwlACw8I8AsGDw0ODwHwCAMCkQcvBaECA7AK/wwLoAYOXQ4fnR9dHtALDwYwCw8GEVAL",
        "DwdgAsAJDwcgCQ8GAQ8evR4PAeAfARAK/wQF8AACDw5ABA8MQAQPDfAIDg9QAQwPHQ8OBBAEDw0QDQ7QBQ8LMAH/AA3QAv8MAvABBQ8M4AoPBvAB",
        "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",
        "ChAKHwsB0AYPCzAVEAkPBsAHDwiwCQ8IkAINDwswAQwPDgTwAQwPBvAGBg8M0A0PBfAGAh/AAg8OYAUIKgsqCQgEQB8C8AACHwGABw8M8AUDBgGg",
        "AQofBmAFHwGwAgwGAfAGBQ8M0AsMBgFQAx8JkAMf8AwEDw7wCw0PBiAEDw7QBQ8N8AAGDwzwBgsPBtAJDAVgBB8DYAUPDfABBQ8NUAgPDVAGHxof",
        "CPAABg8LIAEfAQAJDwbABw8IsAgPCCAHCAJAAQ0PCCALDwwB8AIMDwbwBgYPDNANDwVwBA0OHw4JAVACH8ACDw5QCL8JMB8C8AACHwGABw8M8AUH",
        "Dw4IAqAJHwVQAR8DsAYfDgkDYAcMBgGAAx8BwC8OCQJABx8DkB8D8AsEDw7wCwkPCyAEDw7QBQ8N8AAGDwzwBgsPBtALDwcwAgUEAA0PB2AFDw3w",
        "AQQPDTAaAgwPB1AEDi8G8AEFDwsgAR8QCQ8GwAcPCLAHDwggDQ8DUAMODwMABg8NAvADDA8G8AYGDwzQDQ8FcAhfB1ACH8ACDw5QCw8HAgEwAQIG",
        "HwEgHwLwAAIfAYAHDwzwBQk/CwSQCB8EUA4PBbADCA0vCwRADR8OCAJwHwPABQkOLwoDMAwPCpAMDwXwCwQPDvALAx8BEAQPDtAFDw3wAAYPDDAR",
        "kAFACw8G0AoPBzAFDwsACA8LYAUPDfABBA8NMA4PAgUPDgFQCB8K8AIFDw49HxAJDwYQAgFQARAHDwiwBw8IIA0PAmAGDwoCHgLwBAwPBvAGBg8M",
        "0A0PBXAEAwEQCA8KUAIfwAIPDlAMDwGACg8EIB8C8AACHwGABw8M8AYCBwwvDAWACQ8NAUAMDwfgBAkvDAQgBgoOLwoDUAwPBeABBQwvCgIQBB8B",
        "gAoPB/ALBA8O8AwODwQQBA8O0AUPDfAABg8MMAW/ATALDwbQCQ8HMAYPCgADDw5gBQ8N8AEDfwIADQ8FQAM/A/ABBX8QCQ8GEA1vCxAHDwiwBm8C",
        "cA4PDA8H8AUMDwYwEZARMAYPDNANDwUACQwDgAYPClACH8ACDw5QDA8BEAcODw4LAgAICQIgHwLwAAIfAYAHDwzwCQMOLw0DBQ4EQAwPCkAKDwjw",
        "AQ4PDh8LAiABBgwvCgMwCw8H8AEHDw4vBxAMDweACQ8I8AABAgFwBQ8OgAECAfAACw8HEAQPDtAFDw3wAAYPDDAFH20OH0ALDwbQCX8KEB8CUAUP",
        "DfABAx8+HwIABw8KMAENDwoHDwzwAQUPCyABHxAJDwYQDQ8NLA0PCxAHDwiwBg8OLR8SEUAIHwxgEQKwDA8GMAi/BjAGDwzQDQ8FBC8HcAYPClAC",
        "H8ACDw4AESAMDwEQBwoJCw8JYB8C8AACHwGABw8M8AoNDwgNDwkOHwYwAx8EMAgPCvABDg8EBg0PBlADCi8KAhAJDwjwAQcPCQIIDwoQBg8MgAcP",
        "CvAABf8IBfAACA8KEAQPDtAFDw3wAAYPDDAEDwxgAh9ACw8G0Al/ChAMDwVQBQ8N8AEDDw0wDg8CAAEPDgEgCA8NAQAMDwfwAAUPCyABHxAJDwYQ",
        "DA8CIAMPCxAHDwiwBg8IIA0PAgr/BAuwDA8GMAcPDn0fBTAGDwzQDQ8FAAILHwwCUAYPClACH8ACDw4ACw4FEAwPAVAPDCACCwgAHwKwBwsBAAIf",
        "AYAHDwzwCg0PAwAGBQILHwcwCA8NMAcPC/ABDg8DEAcFcAILLwUACA8J8AEHDwkQAgQQAh8CcAYPC/AABf8IBfAABg8MEAQPDtAFDw3wAAYPDDAE",
        "DwxgAh9ACw8G0AkPBzAFDwoQCQ8IUAUPDfABAw8NMA4PAhAMDwUQAg4PBBACHwPgBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCLAGDwggDQ8CCh4PDTwf",
        "DUwfDQ4LsAwPBjAHDwpwDA8FMAYPDNANDwUgBQ4PDgRABg8KUAIfwAIPDgIMHwkADA8BUA0OEAUOHwMfAqAEHwwBAh8BgAcPDPAKDQ8DQAgfBiAB",
        "Dg8GIAYPDPABDg8D0AQMDwUABw8K8AEHDwlgDA8FcAUPDPAAEYAEDw6QEfAABQ8NEAT/Ag3wAAYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBw8KUAUP",
        "DfABAw8NMA4PAhAIDwkQCQ8JMAgPC+AFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAwPAkANDwHQDA8GMAcPCnAMDwUwBg8M0A0P",
        "BTACDB8HMAYPClACH8ACDw4QBQ0PDA0PClkeAAYfDAMAHwKwCB8MAh8BABFQBw8MYBHwAQ0PA1AHHwQgCA8OIAUPDfABDg8D8AAGAgAGDwzwAQcP",
        "CWAJDwhwBQ8N8AsEDw7wDAMPDhAF/wIO8AAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAYPC1AFDw3wAQMPDTAODwIQBA8MAAEODwIwAQ4PA9AFDwsg",
        "AR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAoPBEANDwHQDA8GMAcPCnAMDwUwBg8M0A0PBVAJHwggBg8KUAIfwAIPDiABCb8HDw4FIB8C",
        "wAYfDB8BAAT/AgXwAQ0PA2AIDw4CEAEfBhAEDw7wAQ4PA8AYMAUPDPABBw8JYAYPC3AEDw3QAgsBYAEGAAQPDgACDAJwCwLQAh8QEfABAfAABg8M",
        "MAQPDGACH0ALDwbQCQ8HMAUPChAEDw1QBQ8N8AEDDw0wDg8CEAEfAQcPClAIDwnQBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCLAGDwggDQ8CEAkPBTAI",
        "DwVADQ8B0AwPBjAHDwpwDA8FMAYPDNANDwVgBh8IEAYPClACH8ACDw5ABw8MAWAIDw0CMB8C0AU/AQAEH04vXh8F8AENDwNwCQ8MIAkPDBADDw7w",
        "AQ4PA6AEDR8DIAQPDfABBw8JYAQPDnAEDw7AAQ4PC2AKDwcEDw4ADQ8MYAcPDgHAAR8B8BUGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAMPDlAFDw3w",
        "AQMPDTAODwIgDQ8DDA8DUAIfAsAFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAcPB0ANDwHQDA8GMAcPCnAMDwUwBg8M0A0PBXAE",
        "HwcABg8KUAIfwAIPDlAGDwtQBQ8NAkAfAuAGLwEQAVAHDwxgEfABDQ8DcAENDwcQAh8DAAMf8AEODwOAAwsfDgcBIAQPDfABBw8JYAIfjh/QBh8H",
        "QAQfBQQPDgAEHwdAAg4PB+AfAvAVBg8MMAUPDGACH0ALDwbQCQ8HMAUPChACDw5QBQ8N8AEDDw0wDg8CIAsPBg8McAsPCMAFDwsgAR8QCQ8GEAwP",
        "AiADDwsQBw8IsAYPCCANDwIQCQ8FMAYPCEANDwHQDA8GMAcPCnAMDwUwBg8M0A0PBYAFHwQGDwpQAh/AAg8OAAgLOg4PC0oODwsqCwkAHwLwAAcf",
        "A4AHDwzwCg0PA4AEDw4BEAwPCAACH/ABDg8DIAQgBAsvCQFAAw8O8AEHDwlwz+AIHwIgAQ0PCgAEDw4QBh8DMAwPC/AADg8D8BUGDwwwBb9ACw8G",
        "0AkPBzAFDwoQAR9QBQ8NIAESoAMPDTAODwIgCA8NDwZwBQ8OAbAFDwsgAR8QCQ8GEA1vCxAHDwiwBg8IIA0PAhAJDwUwBg8JQA0PAdAMDwYwBw8K",
        "cAwPBTAGDwzQDQ8FkAcPDQcPClACH8ACDw4ACv8ECwAfAvAAAh8NAXAHDwzwCg0PAzABAgEgDA8IEAcPDQACHwHwAA4PAxAGDwgABy8JAmADH/AB",
        "Bw8JcA0PBIAB8AAMDwsgCg8NAQAEDw4gCw8KIAgPDgLwAA4PA/AGAQLABg8MMAYOjR4BMAsPBtAJDwcwBQ8KEAH/AAmgAw8NMA4PAiAGLwIgDG8G",
        "sAUPCyABHxAJDwYQDA1MDQoQBw8IsAYPCCANDwIQCQ8FMAUPCUANDwHQDA8GMAcPCnAMDwUwBg8M0A0PBaALDw4PClACH8ACDw4AAgFABA8KkAEC",
        "AB8C8AADLwhwBw8M8AoNDwMwB/8BAqARIA4PAxAJHwUBDAgCgAMfwAEgBw8JcAsPBvAKAx8DAAcfAxAEDw4gAh8DAAUfBfABDv8JDcAGDwzwBgsP",
        "BtAJDwcwBQ8KIP8ACaADDw0wDg8CIAQfDTAIHx0uArAFDwsgAR8QCQ8GwAcPCLAGDwggDQ8CEAkPBTAFDwlADQ8B0AwPBjAHDwpwDA8FMAYPDNAN",
        "DwUAAgFwAQ4fCjARAh/AAg8OgA0PAbAfAvAAAQMEHwNgBw8M8AUBBQQTDg8FAxQACj+sHQOgBh8eHx4PGg8OArADH8AMPg8uDwUwCw8G8AsKDwoE",
        "HwYgBA8OMAoPCgMODwjwAg7/CQ3ABg8M8AYLDwbQCQ8HMAUPCiAfAaABEqADDw0wDg8CIAMfCTADDw7wAgUPCyABHxAJDwbABw8IsAYPCCANDwIF",
        "Agn/AALQDA8GMAe/BTAGDwzQDQ8FAP8EBwIfwAIPDhARQAgPBnAREB8C8AMIDwxgCA8N8AUDjw0QAwofCwLwBwaPCgEMDwqwAh/ADI8FMAoPB/AL",
        "Ah8ODwkwBA8OMAMfDQ8L8AMNDwXxBgIDwAYPDPAGCw8G0AkPBzAFDwogHwHwCQMPDTAODwIgAR8GQA4PA/ABBQ8LIAEfEAkPBsAHDwiwBg8IIA0P",
        "Bw8NCw1MDR9cDQLQDA8GMAgOnQ4GMAYPDNANDwUADq0ODw49DgcCH8ACDw4QBv8CBxAfAvADAQ0PBVAGGvAFAwwLGh8LCgsKMAMMDw4G8AYRIA4P",
        "AwARAAMfBKACH8ACARAHDwkQAgEwCg8H8AwKHwtABA8OQAwfDAHwAw0PBPAVBg8M8AYLDwbQCQ8HMAUPCiAfAvAJAw8NMA4PAjAfA0AKDwfwAQUP",
        "CyABHxAJDwbABw8IsAYPCCANDwMLDw4CUAwPB/AFDA8G8AYGDwzQDQ8FwAYPClACH8ACDw4QBAoJCg8OGQ0PChkNDwwZCgUQHwLwBAUPDfATDQ8D",
        "gAcfCwLwCQ4PA0AIDwygAh/wAQcPCRABAgEgCg8HkAEC8AAFHwFABA8OQAYPDgHwBA0PBfAVB/8KB9AJDwcwBQ8KIB8C8AkDDw0wDg8CMA4PAUAG",
        "DwvwAQUPCyABHxAK/wEJsAYPCCANDwIACQ8OAkACDg8E8AQMDwbwBgYPDNANDwXABg8KUAIfwAIPDkAHDwgQBg8GEAMPDQFAHwKwAhFQDA8H4BEC",
        "8AANDwOQAwwPDgbwCA4PA0ABDu8B8AAHDwkQB/8EAvAADg8EQAQPDkABHwLwBA0PBfAVB/8KCNAJDwcwBQ8KEAEfAvAJAw8NMA4PAjAND1ADDw7w",
        "AQUPCyABHxAK/wEKsAYPCCANDwIQCQ8NAUAGDw3wBAwPBvAGBg8M0A0PBcAGDwtQAh/AAg8OMAEeAhADDwogBw8JQB8CsAv/DfAADQ8DsAkfCgHw",
        "Bg4PA1AI7wHwAAcPCRAH/wQC8AAKDwhABA8OUAwPBvAEDg8HAgHwExFgAQ4PBcAR0AkPBzAGDwoQAR8C8AkDDw0wDg8CMA0PAVAODwLwAAUPCyAB",
        "HxARMAwPBXARsAcPCCANDwIgCw8LUAwPCPADDA8G8AYGDw3QDQ8FwAcOC1ACH8ACDw4wCg8HMB4gAQ4PAzAfArAL/w3wAA0PA8AFDg8NAvAFDg8D",
        "UAIfA4ARAvABBw8JEBFgBA0FcALwAQYPDEAEDw5QCQ8K8AQOXw4NCwoIBgUC8BMJDwzwDQp/ChABHw0KCAYEAfAEBH8CASANDwFQCw8G8AAGf3AH",
        "DwvwBgcPDi0fAiABDQ8GQAQfAvACDQ8G8AYGDw3QDQ8F8AYCHwGwAw8OMAEGQAwNAiAEA0AfArACAXAHDw3gAQLwAA0PAyABAoACDA8OBfAEDg8D",
        "YAwPCPANBw8JoAkPC/AKAx8BMAQPDlAGDw7wBD0Orw0KBwQB8A0DHwPwDAt/CxADfw0LBwPwAAV/Aw3fCfAABg5dDgFgAh8C8AUIbwMwA58K8AIN",
        "/woN0A4f/gcfAbADDw7wCB8D8AYBHwTwEA4PBCAE7wPwAw4PA2AHDw3wDQgPCpABDg8F8AoBDw4EMAQPDlAEDw0C8AkBAgMFBwkLDW8MCQTwCw0P",
        "CPAMAXABIAIDBAUHCgxPDgoFAfAGDd8N8BIMDwfwBQFQAVAJHzssBPACDv8L0P8MA7AE/wwD8AcKDwrwEA4PBCAE3wfwBB8EYAMfAvAMCA8KkAYP",
        "DvAMA1AFDw5QAQLwFAMFCAwvDgPwCwgPDvAhAwcLLw4D8AYCAcAB8BIIDwzwEwIfBPAJAgHwCAEC0AIB8AgBAgGwBQ4t/AUdDgTwBwUfAvAPHwUg",
        "AQIBoAHwBAEfBXAODwfwDAkPC5ANDwbwEwUf8CABBQoF8AwEDwwD8CMBBgwE8DkECwbwFAsPCvCRAQ8MBPAPEwHwFgEVAnAJCAPwDAMFBJAGCvAU",
        "BRsB8OoR8JMB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CTAhMB8P/wfAMfAvAXB/Ae",
        "BgLwEwUGBPAbCR8B8AsICQXwIQQeBPAQCQXwAwEHBPACBQYB8AIBBwTwBw4PCPAdCQ0OLw4KA/AEDA0G8AAGDQzwBx0G0AsOCPAABwsK8B4BHwGA",
        "Ag0OHw4MBfAFCQ8MAWADDB4PDg0I8AwHDw0CIAMMDQ4PDgkB8AcNDwmQAfAQCB/wDAwPCHAEBwUwBg0OHw4KAvAKAx8D8AoGCSAGHw4JAtADCh8N",
        "AaACBiABDR8KA9ADCh8M8AcMDwcCDQOgAQoF8AwObwzwBAwPB/AABw8N8AcNDwbQDA8H8AAJDw3gAQ0eHw4NCdACAVABH5AHXw4B8AQIHw0CUAhv",
        "CPALCB8MARAGXwjwBwwPCEACCg1PDg0JAfAKBw8O8AwLDwdwCA8KMApfCvAKAx8C8AkFHwgQCA0/CgOQAws/DQWQAQwPBxAFDT8MBZADCz8OBPAG",
        "DA8GDB8HgAMNDw0B8AoBBwUDAhEIDw7wBAv/BAzwBw3/AgbwAAgPDOAFfwbADA0EUB+QEwIBAAEODwPwBQQODw4DQBYEAxIKDw3wDAgfCRADBAIB",
        "AAgPDvAHCw8HQA2fDQHwCQcPDvAMCw8HcAgPCTAEAwIBAAgPDfAKAh8C8AkBCx8IIAIHDS8JAVABCi8NCAOwAw4fCCADCA0vDQRQAQkvDggD8AgL",
        "DwYFDh8JYAQOHwsB8BEEH/AEC/8EC/AHDP8CBvAACA8L4AMEAgEgDQ8IsAUvCEAfQAIHgAwPBPAGAg0PDQGQAx8CwAIIBAGgCR8FUAEfAsAGA2AL",
        "DwcwAR8HAgEQAQIHHwbwCQcPDvAMCw8HcAcPCYAEDw3wCgIfAvALCx8HQAUMHw4FMAYOHw0G8AACDB8GQAQLLwsCIAUNHwwG8AABkAsPBgACCx8K",
        "QAUvB/ATAx/wBAsPBvAABw8L8AcMDwbQDA8G8AAIDwvwBgoPCMACCx8KASAfQAwPCHAMDwTwBwIODwugDg8FwAcvDQoGA0AKCQMMDw1gDQ8FsAEO",
        "DwsEQAsPBzACHwFgCA8K8AkHDw7wDAsPB3AHDwmABA8N8AoCHwJwAfADCx8DUAYOHwcAAQofDQbwAwEMHwNQAwsfDgUBCh8NBfACDgwJBgMBQAsP",
        "BiAJHwkgBB8OA/AUAx/wBAsPBvAABw8L8AcMDwbQDA8G8AAHDwvwBgoPCOAGHwwBEB8wCQ8OA3AMDwSwBgGQBB8IkAwPB8AIfwwIBQEODwQCDg8G",
        "UAoPB7AEDi8MBCALDwcwAh8BYAQPDfAJBw8O8AwLDwdwBw8JgAQPDfAKAh8CUAILDPADAQ0PDQFQAQofCg0fCAHwBQEMDw0BYAUOHw4fCPADBF8N",
        "CggFAgsPBjAIHwYAAg4PDQLwAgYJBvAAAx/wBAsPBvAABw8L8AcMDwbQDA8G8AAHDwvwBgoPCPAAAw0PCxAfIAcfBIAMDwSgAh8LBQFwBx8DgAoP",
        "CdAHDw4FCAoNXw4QCA8OAUAIDwnQBAsvCwMACw8HMAIfAWACHwHwCAcPDvAMCw8HcAcPCYAEDw3wCgIfAkAGDh8G8AMDHwpwBy8OBPAIAg4PCnAB",
        "DB8OBPAEAgYIDJ8LBwMgCB8EDA8OAvADCQ8L8AADH/AECw8G8AAHDwvwAAIFQAwPBtAMDwbwAAcPCzARkBEwCg8I8AEBDQ8JAB8QBh8FMAUGAyAM",
        "DwSgBT8OCgVgCw8KgAgPCuAODwQgAQUJDR8KEAEODwVABg8L8AACCS8KDA8HMAIfAXAfAvAIBw8O8AwLDwcBDg1MDg8OXA0OAQQPDfAKAh8CIAIL",
        "Hw4G8AUHHwRgAw4fC/AKBB8FYAQ/BvAHBg8LAgQGCQsOPwowCz8D8AQIDwvwAAMf8AQLDwbwAAcPC+ABDA8HMAwPBtAMDwbwAAcPCzAJvwowCg8I",
        "8AICDQ8FDg8ABh8FQAwPBiAMDwSwAQUJDS8OCAIwAx8DcAYPDOAJDwpgDA8FIAkPC0AEDwzwAgIKPwcwAh8BcA4PA/AIBw8O8AwLDwcB/wIBBA8N",
        "8AoCHwIAAQgvCQHwBwwPC1ADDg8MHwjwCgkPDgFAAw4PGh8D8AYGDwtQCw8KCQcwAQ0fB/AFBw8LgBFAAx/wBAsPBvAABw8L4AMOHwggDA8G0AwP",
        "BvAABw8LMAgPDn0ODwkwCg8I8AMCHh8GDw4EUAsPBSAMDwTwAARPCwUgCg8KcAUPDeAEDw4BQAIPDjADHwEwAw8O8AQDDB8HMAIfAXALBfAJBw8O",
        "8AwLDwcAAlAHDwlgAgAEDw3wCgIfAgYOHwwD8AkEHwQwAQ0PCwEGHwXwCQENDwgwAg4PCRAMDw0B8AUGDwtQCw8GYAofA/AFB78JQAMf8AQLDwbw",
        "AAcPC/AAAg0fCBAMDwbQDA8G8AAHDwswCA8IcAgPCTAKDwjAASADCAYFPw0DYAsPBSAMDwTwAAEfBAkOHwYQAx8BYAQPDvAADQ8FQAgPCUANDwYw",
        "Ah/wBgsPBzACHwHwEwcPDvAMCw8HcAcPCYAEDw3wCgIfDR8MBfAMCg8MMAoPDQEQCA8OA/AJBR8CIA0PCyABDQ8L8AUGDwtQCw8GUAMvC/AFBx9+",
        "HwhAAx/wBAsPBvAABw8L8AEBDB8GAAwPBtAMDwbwAAcPCzAIDwhwCA8JMAoPCMAJDQcCBA8JAAkfDAEDDA4PDgoBAAsPBSAMDwTwAAEfARAFDAcg",
        "DQ8FYAMfAeAIDwtADQ8DQAkPCTABHwHwBQsPBzACHwHwEwcPDvAMCw8HcAcPCYAEDw3wCgIvDAXwDgQfAxAFDw4CMAsPDPAKDQ8JEAcPDAEwAx8E",
        "8AQGDwtQCw8GUAoPCg4PBPAEBw8LcAsPCEADH/AECw8G8AAHDwvwAgELHwMMDwbQDA8G8AAHDwswCA8IcAgPCTAKDwjADC8LDwkAAR8BAAsPDAoM",
        "DwcACw8FIAwPBPAAAR8BMAEgBw8JYAIfAuADHwEgBA8MUAUPDEAfAvAFCw8HMAIfAfATBw8O8AwLDwcAEUAHDwlQEQAEDw3wCgIfBfARDA8IAAEO",
        "DwZAAQ4PBvAJBQ8OAQIfA1AIDw3wBAYPC1ALDwZAAh8CCA8M8AQHDwtwCw8HQAMf8AQM/wQL8AMBDA8ODQ8G0AwPBvAABw8LMAgPCHAIDwkwCg8I",
        "0AIGDB8JEB8QDQ4gDgsACw8FIAwPBPAAAR8BcAMPDWABHwLwAA4PBSALDwZQAh9ADg8C8AULDwcwAh8B8BMHDw7wDAsPBwAJ/wAJAAQPDfAKAh8C",
        "8BEGDw4ABw8MYAcPDgHwCQ0PBgsPCmABDg8G8AMGDw5cDg8GQAgPCgABDg8D8AMHDwtwCw8HQAMf8AQN/wQN8AQCDf8EB/AABw8LMAgPCHAIDwkw",
        "Cg8I8AEEDwkQHxAdIBwACw8FIAwPBPAAAR8BgB8CYB8D8AALDwkgBAkBYB8DMA4PA/AFCw8HMAIfAfAGAxGQBw8OsAEDAcALDwcACB1sHw0cHQkA",
        "BA8N0AIBkAIfArABAvADAR8EDg8DcA0PCPAJCA8ODw4CcAcPDgHwAgafBkANDwQQCQ8J8AMHDwtwCw8HQAMf8AQB8AQB8AUDDv8DCPAABw8LMAgP",
        "CHAIDwkwCg8I8AEDDwkQHxANDgEQBRALDwUgDA8E8AABHwGADA8GYB8E8AAHDw3ADA8FMA0PBPAFCw8HMAIfAfAG/w4CwAsPB0ADCwQgBg8MUAQP",
        "DdAO/wwO8AQLDw4PC4AFHwLwCAMvB4ABDg8H8AIGDwtQCw8GMAMPDiADDw4B8AIHDwtwCw8HQAMf8BsEAvADBx8D4BHwAAcPCzAIDw59Dg8JMAoP",
        "CPABAw8JEB8QDQ8OBjALDwUgDA8E8AABHwGACQ8JYA4PBPAAAx8BsAoPBzANDwTwBQsPBzACHwsD8AX/DgLACw8HQAsPBTALDwdABA8N0A7/DA7w",
        "BAc/nh8J8AkN7w7wAgYPC1ALDwYwCA8JMAwPBvACBw8LcAsPB0ADH/AaAR4E8AMMDwvwEQcPCzAJvwowCg8IwAgLGgsPCRAfEA0ODA8NBBALDwUg",
        "DA8E8AABHwGABw8LYA4PBaARMB8FUBEwCQ8IMA0PBfAFCw8HMAI/CQHwAwUTkggPDrIDBQHACw8HMAUPC0ACDw4CMAQPDdACAZAIDwvAAQLwBAPv",
        "DgPwCQgfrh8H8AIGDwtQCw8GMAwPBTAIDwrwAgcPC3ALDwdAAx/wAQMLCgkIBwYFBAMCEbALDw4D8AMDHwTwEAcPCzARoAEwCg8IwAlPCRAfEB0A",
        "Bg4PCAALDwUgDA8E8AABHwGABQ8NYA0PBaAF7wUwBw8JMAwPBfAFCw8HMAIfCx8OBfAPBw8O8AwLDwcgAQ4PA1AKDwkwBA8N8AoIDwvwFA4PBaAR",
        "8AoEDw6wAfADBg8LUAsPBiABHwEwAw8O8AIHDwtwCw8HQAMf8AEGzw4NDAsKCAcGBAMHHwbwBQkPDPAQBw8L8AYKDwjAERADDwkQHxAdEAIMAwAL",
        "DwUgDA8E8AABHwEgAUADH2ANDwagBe8FMAYPCzAMDwWwEmELDwcwAh8BBQ4fCgHwDQcPDvAMCw8HMAIFYAIFATAEDw3wCggPC/AUDA8I8BcBHwPw",
        "DwYPC1ALDwYgBA8MUA0PBPABBw8LcAsPCEADH/ABBQwfCgcYCQobDA0OrwnwBgMfA/APBw8L8AYKDwjwAQQPChAfEB5QCw8FIAwPBPAAAR8BIAkf",
        "Ph9uHwawAcABAgEgBQ8MMAwPBrAJnwcwAh8BAAEJHw0D8AwHDw7wDAsP/gYPDfAKCA8L8BQJDwrwGA0PBvAPBg8OXA4PBiAHDwlQCQ8I8AEIH34f",
        "CEADH/ADBw8OApACAwQGBwgLHwvwCAsPCvAPBw8LEAHwAAEQCg8I8AEBAwIQHxAVUAsPBSAMDwTwAAEfASAJ/wEH8AsMzwawCZ8HMAIfASAFDh8G",
        "8AsHDw7wDAz/CA7wCggPC/AUBw8N8BASAUAJDwlwYQID0AafBiAJDwdQBg8L8AEJvwlAAx/wBAgPDQHQAQwPDQHwCAUfAfAOBw8LEA4P3h8DAAoP",
        "CMALfB98CgALDwUgDA8E8AABHwEgAgFADg8DYBHwCwzPB7ARYAsPBzACHwEwAgwfCgHwCQcPDvAMEYAMDwWgAfAKCA8LkQID4AIBYAUf8AABAtAJ",
        "/wvQBg8LUAsPBiAMDwRQAw8O8AERkBFAAx/wBQsPC9ALDw4D8AATcg4PB+IDBMAHDwsQDv8BAwAKDwjADP8CCwALDwUgDA8E8AABHwGQDg8E8BQB",
        "MAMPDkAR8AULDwcwAh8BUAkfCPAJBw8O8BcLDwbwFgjPDOD/DgLAA/8L0AYPC1ALDwYgDQ8DUAEfAvATAx/wBQENDwiwCg8OA/ABC/8MDsAHDwsQ",
        "AvAAARAKDwjAEWAfYBEACw8FIAwPBLACARABHwEQAQIBQA0PBPAZAw8O8AwLDwcwAh8BYAkL4AIODQwKCQcFAwEABw8O8BcKDwfwFgjPDOD/DgLQ",
        "DA8DMAEfAaABEAEC0AYPC1ALDwYAER8BYA0PBfATAx/wBgQfBJAKHwTwAgv/DA7ABw8L8AYKDwjwBh+QCw8FIAwPBKACvwZADQ8F8AYB8AIDDw7w",
        "DAsPBzACHwHwCAiPDg0PDgPwCQMBoAkPB7ABA/AICA8LkAEC4AMRYA4PBdARAwHQBw8IQB8DkAQOBPABBg8LUAsPBgHfB/ATAx/wBwgPDgFwCx8F",
        "8AMCAYAMDwjQAQLACA8L8AYKDwjgCQgHBQMBAB+QCw8FIAwPBKACD54PBkANDwXwBgwffh8EQAIf8AwLDwcwAh8B8AgGBxgJCgwOfwwIBPAF/w4B",
        "8AcIDwvwFQ0PBvAQAg8OQA0PBYADDg8L8AEGDwtQCw8GAd8JsBIB8AQDHwABAgMB8AMMDwtwBw4F8A8HDwzwDQgPC/AGCg8J0ARfDh8HBQJgDA8G",
        "IAwPBLAB8AENDwXwBgy/BEACH/AMCw8HMAIfAfAQAQIEBwoNTw4KBQHwAf8OAfAHCA8L8BUMDwfwEQ0PBDAMDwdwBA4PCwHQAi4fXh8eDPAKC/8N",
        "A/ADAx8HcAHwEAMfAvAMCP8KCdAEBwgJCgsNXw4KBwQgDQ8HIA0PBfAODQ8G8AYCAZARQAMf8AwMDwgwAx8C8BYBBAgMTwsD4AIBoAYPC8AC8AgI",
        "DwzwFQwPCPARCg8JMAoPCGAHHwrwAALvDfAKC/8NA/AECR8D8BkODwbwDAn/CgrwBgMFCAoNLwiADg8G8A4ODwfwGQMfAfALDQ8JMAQfA/AaAgYL",
        "Hw0B8AwFDw3wFgkPDfAVDA8J8BEHDw0wCQ8KUAUfB/ACAgHAAfAKAgHwCgECAfAEAQ4PDPAZDA8L8AwR8AgR8AsCBwmQFwPwDhcE8BkDGQHwCxMC",
        "MAETAfAdAgkD8A0FH/AWCBvwFQsMCPARAgcFMAkNCmAFA/BhBwYB8BkICwjw//AFAQMC8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CwEwLw//D+BQgH8AMh8AMNDwmwBh4vDQkB8AUGA/ASAQfwKQcJB/AUDA4fDgrwSg4PBuAJA/AYBPAD",
        "MfAsAg0IArAB8A4CGgHwEQUGBPAWCQ8N8AAKDj8OCgHwAAwPCLAKbwrwBAIfCwTwAQUMAaABDA8JYAEHCw0ebx4MCgcC0AHgCg8L8AYFBFACMAJf",
        "BWADAfAICw4fDg0H8AgR8AcODwXQCB8JAXAHDB4fDQfwBQMPCwHgBU8OCfATBB0ODw4MBNABDC8KAlAIDj8MAvALAh8BkAgOLw4LAuALDwkgDA4P",
        "DgwEUAsOLw4LAeAIDwzwAA1vBvAACw8HsBQCIQgPDfAECD8NBgGwAQofCrAKHwdQDf8BDgKwBg0B0AkPCvAFBg8MQAQOCSACBAEQDA8HUAEODQKg",
        "FIACLw4vAvAHBv8KBNAGDh8NA2ALbwXwBAkfDgTQCW8EwAoNCgcEAeAJXw7gAwcNLwdADF8N8AsBH6ANXwvgCg8IEAEfDh8MQAFvCeAHDwzgAQYE",
        "AwEAAQ0PCPAACw8H8AIEDw3wBAEODw0vDggBgAMNHw4HwAofAjACHwkDAgFgAQIEBw4PCaAEHwjQCQ8J8AUFHwUwCh8GYAoPB1AIDw4CkAcPDIAB",
        "AwEgDQ8E8AcF/woE4AEILwZQCQcEAwIEDQ8K8AUFDh8FwAQDEQABDA8HwA1PDQoGA6AFAwEQAh8C8AEFDB8LASAFAxEABB8E8AMIAkABDw6gBAIB",
        "EAcPDuAKDwcQERAEDw1AAgUDARAIDwvgBw8L8AYKDwjwAAsPB/ACBA8N8AUMDwYCCA4vCQJQBS8KAdABDg8JMAIPDuAGDw6wCR8CwAkPCfAGCQ8N",
        "QAsPDgJQCg8HQAIfB6AGHwTQDA8E8AcFDw6CBw8Okg4PBPABAw0fB6AHDw7wBgIMHwbwAgoPB8AGCAkMDk8OCwgEAbAODwPwAwcfC4ALDwfwAgcP",
        "DgMwAQ8OUAKAAx/gCQ8HUAMPDqAGDwvgBw8L8AYKDwjwAAsPB/ACBA8N8AUMDwYQAQYNHwtABx8OBPABBh8CIAMPDeABHwKgAQ4PCcAIDwnwBgEO",
        "DwYwAQ0PC1AKDwdACg8MwAoPC9AMDwTwBwQPDoAGDw6QDg8E8AIBDB8GkAMfAvAGAQsfBPABCg8H8AICBAcOXwsHA4AODwPwBAUfB3AJDwnwAgQO",
        "Dw4DIAEPDkACDgdwAx/gCQ8HUAMPDqAGDwvgBw8L8AYKDwjwAAsPB/ACBA8N8AUMDwZABQwKMAgfDALwAwwPByADDw1gCg4fDgoCEA0PBLAGHwKw",
        "CA8J8AcHDw4BMAMfBUAKDwcwBR8DwAIfA8AMDwTwBwQPDoAGDw6QDg8E8AMBDB8CgAEfBPAHAQsPDgPwAAoPB/AFDQ8EBQgMLwyADg8D8AUGHwJg",
        "Bw8L8AMCDQ8OAhABDw4wAQ0PDXADH+AJDwdQAw8OoAYPC+AHDwvwBgoPCPAACw8H8AIEDw3wBQwPBmACIAcfCwHwBAYPDCADDw1QAV8JEAwPBsAM",
        "DwqwCA8J8AcBDg8HQAkPDUAKDwcgAg4PCOAKDwrADA8EQAQPDuAEDw6ABg8OkA4PBPAEAQ0PDJAODwbwCAEMDwzwAAoPB/AFDQ8DIAEECAoQEUAO",
        "DwPwBgoPC2AFDwzwBAEMDwwBAAEPDjALDw0CcAMf4AkPB1ADDw4wCg4IMAYPC+AHDwvwBgoPCPAACw8H8AIEDw3wBQwPBpAFHwrwBgEfAhADDw1Q",
        "AQMCAQAGDwwQCQYBwAQfA6AIDwnwCAcPDUABDg8FMAoPByALDwzwAAMfAjABYAwPBEAEDw3gBA8OgAYPDpAODwTwBQUfBYAMDwfwCQIODwhgBRtA",
        "Cg8H8AUNDwNwAh8CMA4PA/AGBB8BUAQPDfAFAQ0PCgABDw4gCg8NAhADGDADH+AJD34PDjAKDwgwBg8L4AcPCwAV8AAKAwAKDwiwEgEACw8H8AIE",
        "Dw0AAQIB8AEMDwaAAg4PC/AIDA8FEAMPDaADDwzwAwsPCqAIDwnwCAEODwVACQ8LMAoPBxAHDw4C8AEMDwcwH14fbg8M4AQPDoAGDw6QDg8E8AYK",
        "Dw2ACw8I8AoGHwJQBQ8OQAoPB/AFDQ8DcAEfATAODwOwCAcBcA0PBlADDw5AFuACDg8FAQ8OEAoPDQIgBQ8OMAMf4AmfDjAJDwgwBg8L4AcPCwMO",
        "DwoBwAYPDgEKDwiwCP8OBqAKBjAMDwaACw8NAfAICQ8HEAMPDaADDwzwAwQfAgAHDQpQCA8JUAEdA+AIDwtAAw0HMAoPBxABCwbwAgUPDTD/Agzg",
        "BA8OgAYPDpAODwTwBgMfBHAKDwnwCwwPClAEDw5ACg8H8AUNDwOAHwEwDg8DoAUfDQYQAhEQCQ8KUAIfIAUNHwPgBQ8NAQ8OAAoPDAEwBA8NMAMf",
        "4AkPB1ADDw4wCQ8HMAYPC+AHDwsCCx8NA6ACDg8LAAoPCLAIDw4NHw5tDh99Dh8eDwaQBh8MAxAMDwZwBR8D8AkHDwkQAw8NYAgKAQADDwzwBAwP",
        "CAAHDwtQCA8JUAIfAuACHwKgCg8H8AgODwMgAgFQDA8EQAQPC+AFDw6ABg8OkA4PBPAHDQ8JcAkPCvALBR8CQAQPDkAKDwfQEgEwDQ8DQBEQHwEw",
        "Dg8DoAIJDh8MAwv/AAECCi8MBvAACA8HDw4KDwwBQAQPDTADH+AJDwdQAw8OMAkPBzAGDwvgBw8LEAUODw4EkAwPDgEACg8I8AALDwdgBA8McAQP",
        "DdADCy8IAAwPBmABDh8LAfAIBg8KEAMPDVABDg8FAAMPDPAEBg8NAAb/BAHwAAsPB6AKDwfwCAoPCKAMDwRABA8L4AUPDoAGDw6QHwTwBwcPDnAI",
        "DwvwAgJgAw4fCEAEDw5ACg8H0ArvBhAfATAODwPAAQcOHx7dDggODw4JAtAHCQQAAQ0eHwsBUAQPDTADH+AJDwdQAw8OMAkPBzAGDwvgBw8LIAIN",
        "Dw4DcAgfBBAKDwjwAAsPB2AEDwxwBA8N8AAEDB8MDQ8GYAcPHg8OBfAHBQ8LEAMPDVAIDwwQAw8M8AQBDw4CBv8EAfAABgogEWAKDwdgAfAABQ8K",
        "oAwPBEAEDwvgBh+ABg8OkB8F8AcDHwJgCA8L8AIMCkADDg8NDw5ABA8OQAoPB9AKDw49Hw49Dg8GEB8BMA4PA+ABBw4PDAKwAQofCQLwAAwPBhAD",
        "LwkABw8ODQUQBA8NMAMf4AkPB1ADDw4wCQ8HMAYPC+AHDwswAg0PDgFQBh8HIAoPCPAACw8HYAQPDHAEDw3wAgYOLwZgDg8GAgsfCPAGBA8MEAMP",
        "DUADHwMQAw8M8AUJAwAGDwtQCA8JUAIfAfAAATAIH14vTh8M8AABCwEAAYAMDwRABA8L4AQZAXAGDw6AARkE8AgfBWAHDwzwAQUfCCAGDg8KAR8E",
        "MAQPDkAKDwfQAVANDwOAHwEwDg8D8AECCw8OBJACDQ8MAvACCw8FIAofEAkNDg8NEAQPDTADH+AJnw4wCQ8HMAYPC+AHDwtAAg4PC0ADHwkwCg8I",
        "8AALDwdgBA8McAQPDfADAgwfCFAFDw0gCB8K8AEREAMPDRADDw0QIQ0PCCADDwzwCAYPC1AIDwlQAh8B8AUM/wIM8AMDH34fbh8ODwfwCAYPDvAK",
        "AZANDwdgBw8MQASwCB8FAAofCRAKDwgwBA8OQAoPB/AFDQ8DgB8BMA4PA/ADBx8EcAMODwjwBAsPBSACHzABDw4QBA8NMAMf4AkPDl0ODw4wCQ8H",
        "MAYPC+AHDwtQBB8EIAIODwtACg8I8AALDw59H40PDfAEAQofB0AKDwgwBQ4PCwHgBt8DBQ8MMAMPDPAIBg8LUAgPCVACHwHwBQQODwdACg8HUAEC",
        "8AMD/wcH8AgGDw7wCgwLARABEgEQCw8IYAcPDCABCw8CsAkPDgEJDgUgBQ8MMAQPDkAKDwfwBQ0PA4AfATAODwOwAWAGDw4DUAMODwZgAcALDwUg",
        "AR9AHxAEDw0wAx/gCQ8HUAMPDjAJDwcwBg8L4AcPC2AJDwwQAQwPDAFACg8I8AAL/wYN8AYHHwcwDg8DQAMODw0C0AYOvQ4DAAIBMAMPDPAIBg8L",
        "UAgPCVACHwHwBgYPDEAKDwfwCwECAXAMDwRABA8LABHQkgcPDqLQCR8NAgAF/wENEAIMHwywAQwPCQEDMAEfASAEDw5ACg8H8AUfBEADARAfATAO",
        "DwOwL14vXi9eLwGwCw8FIAEfQB8QBA8NMAMf4AkPB1ADDw4wCQ8HMAYPC+AHDwtgAh8EAAsPDQJQCg8I8AALDwdgBA8McAQPDfAHCB8FEAMPDmAE",
        "Dw4E8BUDDwzwCAYPC1AIDwlQAh8B8AcODwIwCg8H8BYMDwRABA8L8AEO/wcC0AkfDgMF/wENAAMOHwwCwAMfA1ANDwQgBA8OQAoPB9AXBgQDAQAR",
        "UA0MAgAfATAODwOw/w4BsAsPBSABH0AfEAQPDTADH+AJDwdQAw8OMAkPBzAGDwvgBw8LcAoPGQ8OA2AKDwjwAAsPB2AEDwxwBA8N8AgLDw4BAAYP",
        "C3AGA/ANAw8OXQ4fHQ4PAfADBg8LUAgPCVACHwHwBwgPCDAKDwjwFgwPBEAEDwvwAQ7/BwHgBR8OAwIB0AESDh8I8AAJDwpQCg8HIAQPDkAKDwfQ",
        "DV8NDAoJBwUDBw8OAQAfATAODwOwAwFwAh8C0AEDwAsPBSABH0AfEAQPDTADH+AJDwdQAw8OMAkPCDAGDwzgBw8LcAU/BHAKDwjwAAsPB2AEDwxw",
        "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",
        "AVABBfAgAgMC8BcBFAHwCQkPC/ARAhwB4AMYAfACAx8EkAUPDQHwDwETAfBBAwLwlgHw/+ABBLAE8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8HkEDATwEwHwEQUa8BgKDQvwAwUHA/ABDg8IEAYD8AEDBuAfCAABCAHwEwkMCvAYBx2A",
        "BR8C8AgDGRABBfARBAXwARESEfACAwHwGAHwCgHwKALwCQLwDAQfDQHwBwUDcAELCuAGB+AHH1AKDQ4fDgsE8AoKDwvwAQIMLwPwAA0PBwACHwsD",
        "wAMLHwLQDg8HAQwPDQNQAw0ODw4NB/AFCg8LAAEDAfACARLgBw8OgAQf8AkEDw4QCg8HYAEMBBAHLw4MBbACDg8NBsAJDm8OCgLAAR4JA5ACCQwN",
        "Dj8eDQoEwAENCPAIAw0GsAQDAvEIAgMEsAcPBPAICg0D8AsJHwnwBgQODQFgCR8JwAUfBdAGDw5Qbw7wCgkPCvAAAw4/DPAADA8HAAcOLwkBgAEI",
        "PwnQDQ8GAQgfDgRABl8G8AQJDwoAA/8GCeAGDw2AAx/wCQMPDgACDR8JUAoPDRALHw4vAaAFDC8MA5AFrw3ABj8LA3ANzwawDB8LAfAFBQ4fBaAN",
        "/wwMoAUfDgLwBgMfC/AMCx8F8AUHHwpwCh8IoAUvBdAFDw1AAQcFAxIGHwLwCQgPCuACDg8OBQMfAuAMDwYQAQcOHw0DYAMNLwoD4A0PBRADDR8F",
        "MAIDAQABCQ8M8AQIDwkAA/8GCeAGDwyAAx/wCQMPDRABCR8IMAgPDgMQAgEQAR8DwAMKLwaABw8NAkACBQ4PBcACBgwvCQFQHwgCATABAgQLDw2w",
        "AwwfDQLwAwYvCgGgDf8MDLAIHwwB8AUKHwTwDAEMDw4D8AUKHwZwCh8EgAIODw4E4AUPDaABHwLwCQgPCeAMDw4DEAsPBuALDwYwAQkvB0AGLwsD",
        "8AENDwUgAQsfA3ACHwHwAwgPCQABAgGABg8NYAEC4AYPDIADH/AJAg8NMAgfBBAIHwRwDg8D4AMMHwhwBw8LcAkPCfAABAsfDQIwAR8BgAEfAcAI",
        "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",
        "8AUDDwQQCw8GYAoPCkAHDw7wAAQLEA0PBXABH2AfAdAFCxAIDwlQDg8GcA4PBvAABiAGDwyAAx/wBgQBAAIPDSAKDwUABQ8KEB8QCA8JIA4PA/AF",
        "Bg8MMAcPC/AKAQ8OYB8CcAoPB/AJAx8EMA0PB/ASBg8M8BEIDw4BcAEODwzwFBLwDAQfDg8HYA4PCA8G8AEBDA8IAAUPDQAC/wYLgAEMHwYACA8J",
        "kA0PB/AFCw8OAgALDwZQAR8EQAEODwXQAQ4PBwANDwUAAxANPh9uHwIQAZABDg8IAAcPCUAFHwJwCw8K4AUPChAGDwwQBgRAAx9gAQIDoAINCgAC",
        "Dw0gCg8FAAUPChAfEAgPCSAODwOwEgFQBQ8NMAcPC3ABEuABDw5gDA8FcAoPB/AKDA8KIAQfAfAFATABYAYPDGARMAHwAwMfBnAHHwPwAwYB0AQO",
        "DAFwAwfwAQEvDHALDw0PAvACCR8EBQ8NAAEDEVABHwNQERKQAQwfAwgPCYABHwTwBQIODwwACw8GUAYPDWAJDwvgCB8CDA8FAw8IAA3vAwADDQOQ",
        "CR8DBw8JQAoPDIAHDw7gCB8IAAUPDAAGDw0BMAOvDaADHwUCDw0gCg8FAAUPChAfEAgPCSAODwOwC/8MCuABDw5gCQ8HcAoPB/AKBh8BEAkPCvAG",
        "DQoCEAv/AgcQAgoOAfADDg8KcA4PCvADBQ8OCAGgCB8OBFACCh8E8AEOHwNwCB8O8AQLDw0FDw2gAR8C8AUBDQ8MBw8JAAIDUAMfAfAGAw4PBwsP",
        "BlALDwhgAx8B4AsPCgwPBQofCgIBwAEABh8NkAENDwwHDwlADg8HgAQfA+AKHwQFDwwAAw4PCzADH34PDbAHDw0CDw0gCg8FAAUPChAfEAgPCSAO",
        "DwOwC/8MCuABDw5gCA8JcAoPB/AKAQ4PBhAODwXwBQkvBwAL/wIHAQgOHwvwAwgGAXACCALwAwkvDQVwAwwfCwJAAQg/CPABCw8KgAYfDPAEAQ0P",
        "Cg8NoAEfAvAGAw4PDQ8JAAcfDgwKCQcJDw4B8AcFDw4LDwZAAR8DcA4PBuACDg8NDwUACB8K4AgfDgSgAw4PDA8JMAQfAoACHwfwAAsPDgYPDBAE",
        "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",
        "BHAJDwtwBQTwCAsffA0MAfAMAQ0fCgHwGAo/BPATAx8K8BcDLwbwDwUfA3ACHwbwCgcPDvAYBx8BMAQfAxAGCgHwCAMfA0ACDg8J8AwEHwFAAwQg",
        "AgoN8AoMDwpgDA8F8A4JDw1ACg8L8A0MDwcBgAFgARsE8AkKDwzwEgEODwjwFwUOBvAaAQ4fCPAUDA8OAfAYCh8C8A8BEwGAEgHwCgMIAvAYAwcC",
        "UBHwDw4LA1AECvANAQ4KAvAXCQ4IcAXwDwYLBUAGCgXwDQYF8CAEFfATBh8D8BcB8BwHHwPwFAIJBfAZAgoE8I8B8EIB8JsHA/BGCQLw//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8OUR8OgCGQXwFx0J8GgBIgHwGAgd8EAB8BoFHwPwEQcN",
        "Lg0JAfAkAwHwKQcFAfAWFQQD8gcTBQLwBwIfB/AXDg8J8BgKDA0eDw4NCQLwBhLxBBIE8AYDTwsB8BYHDw7wCgMR8AgBAgPwBQo/DQjwCgIFoAMf",
        "AaACBvAEDF8H8AwBBQMCAfADDQ4FsAEDEfAJAQIBoAIvCgOwAgoNPw4MCAKwAf8OBvAHAR8G8BcNDwnwFwSPDQHwBQv/CMAWYAZfBaAJAfAJBw8N",
        "8AkC/w4CoAEKAVAOXwSQCQjACw8NBgFwAh+QAwofBPADBAMBEAkPCvAMBj8ODQwLCQgHBQQCAWAGHwWwA/8OBKAFCw4vCwSQC48NsAH/DgbwBwEf",
        "BfAXDA8I8BcGCQcFBAMCAwcfCfAFCv8IsAUfCwFAEgEAAQ0PBpAJDwvwCQYPDfAJAv8OAqALDw4EMAEEAgEAAQ0PBoAFHwagAwwvDgZgAh9wAws/",
        "CfAIBQ8L8AwK7w4MCwkGBAINDwzAA/8OBNAECQ4fCgFwDQ8IMAEEDg8FsAIBoA4PB7ABAgHwCB8F8BcMDwjwIAgPDvAFCg8J8AQBArABCR8NA4AL",
        "DwaABh8J8AkGDw3wCgMRkAgPDaARA7AGDh8FgAsPB3ACDg8NAcADCA4fDANAAh9QAQkvDAYB8AkFDwtwARXwAgYfBgIDBAUHCAoLDQ6fA8ABBBIx",
        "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",
        "EgMJDR4NCQMQAx8I8A4EHwvwFAEfCXAGHwPwBQEOHwRwAQ4fBPAQDA8N8BAOrw4d8A4DHwTwFw4PCfAWCB/wcAIFAwIBAAENDwvwCQr/DArgCF8K",
        "8BEHfwkAAx8G8A4ILwHwEwQfDXAKHwfwBgQfDHAJHwjwEQwfBPAPDs8N8A4DHwTwFw4PCfAWCB/wdwoPDPAJCv8MCuAfDgcFBw0F8BAGLwkFAwUJ",
        "HwoEHwXwDg4vBvATCS8CYA4fC/AHCB8HUAQfC/ARBC8L8A8KHwtkFQcJ8A4DHwTwFw4PCfAWCB/wdwoPDPAJBAYF9AgFBgTQAh8I8BUNHwRAAw0P",
        "CR8F8A0FHwkPDPATDS8HUAM/AfAHDB8CMAENDw4C8BEKPwLwDwwfBfAYAx8E8BcODwnwFggf8HcKDwzwNQMfBvAUAh8KYAINLwXwDQsPCwMfA/AR",
        "Ax8KDwxQCA8KDg8F8AcDHwwwCB8F8BECHwcODwjwDwIODw4C8BcDHwTwFw4PCfAWCB/wdwoPDPA1Ax8G8BQEHwZwBS8F8AwCHwUADQ8J8BEHDw4D",
        "HwJADQ8GCw8K8AgHHwcQBB8K8BIJDw4BCQ8O8BAEHwwB8BYDHwTwFw4PCfAWCB/wdwoPDPA1Ax8G8BQGHwSADB8F8AwIDw4BAAcPDgHwEAwPCwAN",
        "DwcwAx8CCA8O8AkLHwIBDQ8OAfARAQ4PCQADHwXwEAkfCfAWBB8E8BcODwnwFgcfAfB2Cg8M8DUDHwbwFAYfA4AHHwXwDA0PCRACHwbwDwEfBgAI",
        "DwwwCA8MAAMfBPAIAg4PDAkfBPASBx8CEA0PC/AQAQ0fBfAVBR8D8BcODwnwFgYfAvAUBQFAAQcLHgsF8EQKDwzwNQMfBvAUBh8DgAQfBfALBR8E",
        "IAsPDPAPBh8CAAMfAiANDwcQDg8I8AkFPwnwEw4PCyAHHwLwEAMfDgLwFAofAfAXDg8J8BYEHwbwEwUPDAQBAgYLbwnwQwoPDPA1Ax8G8BQGHwOA",
        "Ax8F8AsLDw0wBR8D8A4KDw0gDQ8GEAIfAhAKDw3wCgofDQHwEgYfBSABHwjwEQcfDPATCx8K8BgODwnwFw0fCfASCo8MCgwvBPBCCg8M8DUDHwbw",
        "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",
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
    star_moon_cream_plaza = "art/models/terrain_kit/star_moon_cream_plaza.glb",
    fairytale_pebble_tiles = "art/models/terrain_kit/fairytale_pebble_tiles.glb",
    candy_cliff_cloud_edging = "art/models/terrain_kit/candy_cliff_cloud_edging.glb",
    star_flowerbed_fence = "art/models/terrain_kit/star_flowerbed_fence.glb",
    fairytale_cake_terrace = "art/models/terrain_kit/fairytale_cake_terrace.glb",
    starlight_shrub_cluster = "art/models/terrain_kit/starlight_shrub_cluster.glb",
    star_sea_waterfall_pool = "art/models/terrain_kit/star_sea_waterfall_pool.glb",
    galaxy_marshmallow_cloud_bed = "art/models/terrain_kit/galaxy_marshmallow_cloud_bed.glb",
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

-- Project WAVs are the packaged fallback for optional editor AudioClip bindings.
-- A WAV named after its slot takes precedence over the existing file name.
local skill_audio_paths = {
    sfx_skill_dash_cast = "art/audio/magic_skills/01_magic_dash.wav",
    sfx_skill_cloud_spawn = "art/audio/magic_skills/02_cloud_summon.wav",
    sfx_skill_magnet_wave = "art/audio/magic_skills/03_magic_wave.wav",
    sfx_skill_bubble_cast = "art/audio/magic_skills/04_bubble_cast.wav",
    sfx_skill_dash_air = "art/audio/magic_skills/05_air_double_dash.wav",
    sfx_skill_cloud_bounce = "art/audio/magic_skills/06_spring_pad_bounce.wav",
    sfx_skill_magnet_collect = "art/audio/magic_skills/07_item_pickup.wav",
    sfx_skill_radar_ping = "art/audio/magic_skills/08_treasure_radar.wav",
    sfx_skill_bubble_pop = "art/audio/magic_skills/09_big_bubble_pop.wav",
    sfx_skill_levelup = "art/audio/11_skill_upgrade.wav",
    sfx_skill_cooldown_deny = "art/audio/12_button_cooldown.wav",
    stardust_pickup = "art/audio/02_stardust_pickup.wav",
    cloud_jump_boost = "art/audio/05_cloud_jump_boost.wav",
    claw_prize_cat = "art/audio/04_claw_prize_cat.wav",
    lantern_perfect = "art/audio/03_lantern_perfect.wav",
}

return {
    model_paths = model_paths,
    skill_audio_paths = skill_audio_paths,
    expansion = expansion,
    terrain_kit = {
        catalog = "art/models/terrain_kit/manifest.json",
        scene_layout = "scenes/terrain_kit_layout.json",
        prefab = "cute_islands_terrain_kit",
        resource_id = "model-terrain-kit-scene",
    },
    placements = placements,
    scene_layout = "scenes/phase2_layout.json",
    decorative_reuse = {
        curio_craft_lantern = { model = "lnt_star_palace", reason = "百工珍藏灯缺独立精模，复用星宫天灯外壳" },
    },
    noncolliding_models = {
        marshmallow_cloud_cluster = true,
        star_cloud_whale = true,
        star_moon_cream_plaza = true,
        fairytale_pebble_tiles = true,
        candy_cliff_cloud_edging = true,
        star_flowerbed_fence = true,
        starlight_shrub_cluster = true,
        star_sea_waterfall_pool = true,
        galaxy_marshmallow_cloud_bed = true,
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

local CarnivalRules = (function()
local Carnival = { ride_seconds = 35, board_seconds = 1, car_count = 4, lease_seconds = 3, car_radius = 1.32, arena_radius = 8.5 }
Carnival.notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23 }

local function blend(a, b, t)
    return { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t, z = a.z + (b.z - a.z) * t }
end

local function distance(a, b)
    return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2)
end

local function curve(a, b, c, d)
    local t1 = math.max(.0001, math.sqrt(distance(a, b)))
    local t2 = t1 + math.max(.0001, math.sqrt(distance(b, c)))
    local t3 = t2 + math.max(.0001, math.sqrt(distance(c, d)))
    return function(u)
        local t = t1 + (t2 - t1) * u
        local ab, bc, cd = blend(a, b, t / t1), blend(b, c, u), blend(c, d, (t - t2) / (t3 - t2))
        local abc = blend(ab, bc, t / t2)
        local bcd = blend(bc, cd, (t - t1) / (t3 - t1))
        return blend(abc, bcd, u)
    end
end

function Carnival.course(waypoints)
    assert(#waypoints >= 4, "closed coaster spline needs four points")
    local arc = { points = { waypoints[1] }, cumulative = { 0 }, length = 0 }
    for i = 1, #waypoints do
        local count = #waypoints
        local sample = curve(waypoints[(i - 2) % count + 1], waypoints[i],
            waypoints[i % count + 1], waypoints[(i + 1) % count + 1])
        for step = 1, 16 do
            local point = sample(step / 16)
            arc.length = arc.length + distance(arc.points[#arc.points], point)
            arc.points[#arc.points + 1] = point
            arc.cumulative[#arc.cumulative + 1] = arc.length
        end
    end
    return arc
end

local function at_distance(course, meters)
    meters = meters % course.length
    local low, high = 1, #course.points
    while low + 1 < high do
        local mid = math.floor((low + high) / 2)
        if course.cumulative[mid] <= meters then low = mid else high = mid end
    end
    local start, last = course.cumulative[low], course.cumulative[high]
    return blend(course.points[low], course.points[high], (meters - start) / math.max(.0001, last - start))
end

function Carnival.ride_pose(course, elapsed)
    local u = math.max(0, math.min(1, elapsed / Carnival.ride_seconds))
    local meters = (u - .11 * math.sin(2 * math.pi * u)) * course.length
    return at_distance(course, meters), at_distance(course, meters + .55),
        course.length / Carnival.ride_seconds * (1 - .22 * math.pi * math.cos(2 * math.pi * u))
end

function Carnival.new_arena()
    local state = { cars = {}, riders = {}, run = 0, impact = 0 }
    for i, point in ipairs({ {-3.6,-4}, {3.6,-4}, {-3.6,4}, {3.6,4} }) do
        state.cars[i] = { x = point[1], z = point[2], vx = 0, vz = 0, yaw = i > 2 and 180 or 0,
            input_x = 0, input_z = 0, impact = 0 }
    end
    return state
end

function Carnival.direction(x, z)
    if type(x) ~= "number" or type(z) ~= "number" or x ~= x or z ~= z or math.abs(x) > 1 or math.abs(z) > 1 then
        return 0, 0
    end
    local length = math.max(1, math.sqrt(x*x + z*z))
    return x / length, z / length
end

local function impact(state, a, b)
    state.impact = state.impact + 1
    a.impact = state.impact
    if b then b.impact = state.impact end
end

local function boundary(state, car)
    local r = Carnival.arena_radius - Carnival.car_radius
    local d = math.sqrt(car.x^2 + car.z^2)
    if d <= r then return end
    local nx, nz = car.x / d, car.z / d
    car.x, car.z = nx * r, nz * r
    local outward = car.vx * nx + car.vz * nz
    if outward > 0 then
        car.vx, car.vz = car.vx - 1.67 * outward * nx, car.vz - 1.67 * outward * nz
        if outward > .8 then impact(state, car) end
    end
end

local function collide(state, a, b)
    local dx, dz = b.x - a.x, b.z - a.z
    local minimum = 2 * Carnival.car_radius
    local d = math.sqrt(dx*dx + dz*dz)
    if d >= minimum then return end
    local nx, nz = 1, 0
    if d > .001 then nx, nz = dx / d, dz / d end
    local push = (minimum - d) / 2
    a.x, a.z = a.x - nx * push, a.z - nz * push
    b.x, b.z = b.x + nx * push, b.z + nz * push
    local speed = (a.vx - b.vx) * nx + (a.vz - b.vz) * nz
    if speed > 0 then
        local impulse = .86 * speed
        a.vx, a.vz = a.vx - impulse * nx, a.vz - impulse * nz
        b.vx, b.vz = b.vx + impulse * nx, b.vz + impulse * nz
        if speed > .65 then impact(state, a, b) end
    end
end

function Carnival.step(state, dt, now)
    dt = math.max(0, math.min(.10, dt))
    local friction = math.exp(-dt * 2.9)
    for _, car in ipairs(state.cars) do
        if car.player and now >= car.expires then
            car.player, car.ticket, car.input_x, car.input_z = nil, nil, 0, 0
        end
        car.vx = car.vx * friction + (car.input_x or 0) * dt * 15
        car.vz = car.vz * friction + (car.input_z or 0) * dt * 15
        local speed = math.sqrt(car.vx^2 + car.vz^2)
        if speed > 5.8 then car.vx, car.vz = car.vx * 5.8 / speed, car.vz * 5.8 / speed end
        car.x, car.z = car.x + car.vx * dt, car.z + car.vz * dt
        if speed > .32 then car.yaw = math.deg(math.atan(car.vx, car.vz)) end
        boundary(state, car)
    end
    for i, a in ipairs(state.cars) do
        for j = i + 1, #state.cars do collide(state, a, state.cars[j]) end
    end
    for _, car in ipairs(state.cars) do boundary(state, car) end
    for key, rider in pairs(state.riders) do
        if now >= rider.expires then state.riders[key] = nil end
    end
    if state.run > 0 and (now >= state.run + Carnival.ride_seconds or next(state.riders) == nil) then
        state.run = 0
        state.riders = {}
    end
end

return Carnival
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

local CarnivalAudio = (function()
local Lifetime = SharedLifetime
local U = CS.UnityEngine
local Audio = {}
local clips = {}
local tau = 2 * math.pi

local function create(kind)
    local rate = 12000
    local length = kind == "wind" and 9600 or (kind == "piano" and 8640 or 3120)
    local samples = CS.System.Array.CreateInstance(typeof(CS.System.Single),length)
    local seed, air = 41, 0
    for i=0,length-1 do
        local t=i/rate
        local a=math.min(1,t*280,(length-i-1)/300)
        local value
        if kind=="piano" then
            local f=t*tau*261.625565
            value=.47*(math.sin(f)*math.exp(-5.7*t)+.30*math.sin(f*2.002)*math.exp(-10*t)
                +.21*math.sin(f*3.006)*math.exp(-18*t))
        elseif kind=="wind" then
            seed = (seed*1664525+1013904223)%4294967296
            air = .82*air+.18*(seed/2147483648-1)
            local swell = .48 + .26*math.sin(t*12)
            value=.72*air*swell+.06*math.sin(tau*(155*t+36*t*t))*(math.sin(t*9)^2)
        else
            value=.53*math.sin(tau*(228*t-300*t*t))*math.exp(-14*t)+.22*math.sin(tau*712*t)*math.exp(-27*t)
        end
        samples[i]=value*a
    end
    local clip=Lifetime.keep(U.AudioClip.Create("Carnival "..kind,length,1,rate,false))
    assert(clip:SetData(samples,0),"carnival audio samples unavailable")
    return clip
end

function Audio.source(parent, spatial)
    local source=parent:AddComponent(typeof(U.AudioSource))
    source.playOnAwake,source.loop,source.spatialBlend=false,false,spatial
    source.minDistance,source.maxDistance=1.3,17
    return source
end

function Audio.play(source, kind, pitch, volume)
    clips[kind]=clips[kind] or create(kind)
    source.pitch=pitch
    source:PlayOneShot(clips[kind],volume)
end

function Audio.wind(source, speed)
    if not source.isPlaying then
        clips.wind=clips.wind or create("wind")
        source.clip,source.loop=clips.wind,true
        source:Play()
    end
    source.pitch=.78+math.min(.8,speed*.055)
    source.volume=math.min(.75,.09+speed*.06)
end

function Audio.warm()
    clips.piano=clips.piano or create("piano")
    clips.bump=clips.bump or create("bump")
    clips.wind=clips.wind or create("wind")
end

return Audio
end)()

local Carnival = CarnivalRules
local Link = InterconnectRules
local Manifest = AssetManifest
local Registry = WorldRegistry
local Hud = ExpansionHUD
local World = ExpansionWorld
local Control = RideControl
local Audio = CarnivalAudio
local Lifetime = SharedLifetime
local log = require("official.core.logger").create("island-six-carnival")
local U = CS.UnityEngine
local Actors, Players, Net = CS.DouyinActorService, CS.DouyinPlayerService, CS.DouyinNetService
local V, Q = U.Vector3, U.Quaternion
local region = Registry.expansion.islands.carnival.center
local course, train, station, platform, arena, entry, piano, wind, tail, bump_sound, spark_material
local hud, controls, trip, pending, cleanup, state, wire, was_owner
local hall = { cars={}, seats={}, keys={}, contacts={}, sparks={}, pitch_list={} }
local next_bind, next_room, next_key, last_physics, next_sync, next_ping = 0,0,0,0,0,0
local next_clock, sampled, sampled_at, prior_focused, focus_lost_at = 0,nil,nil,nil,nil
local notice, notice_until, serial, piano_plays, impacts = nil,0,0,0,0
local dark_spark = U.Color(1,.81,.32,1)
local rainbow = { U.Color(1,.43,.75,1), U.Color(.98,.56,.38,1), U.Color(1,.83,.31,1),
    U.Color(.40,.96,.63,1), U.Color(.34,.87,1,1), U.Color(.56,.57,1,1), U.Color(.82,.52,.93,1) }

local function note(text, now) notice,notice_until=text,now+2.5 end
local function has_room()
    return e3ArenaLedger ~= nil and self:IsSpawned() and Net.isNetworkSettled
end
local function leader()
    if has_room() then return self:HasOwnership() end
    return World.preview()
end

local function clock(now)
    if not has_room() then return World.preview() and now+10 or nil end
    if now>=next_clock then
        next_clock=now+.16
        local stamp=World.server_time()
        if not stamp then sampled,sampled_at=nil,nil
        elseif stamp~=sampled then sampled,sampled_at=stamp,now end
    end
    if sampled and now-sampled_at<3 then return sampled+math.min(.999,math.max(0,now-sampled_at)) end
end

local function get_player_id(actor)
    local player=Players.GetLocalPlayer()
    return player and player.playerID or (World.preview() and actor.actorID)
end

local function position_near(actor,target,radius)
    return actor and Lifetime.alive(target) and (actor.position-target.position).sqrMagnitude<=radius*radius
end

local function read_state()
    if not has_room() then return Carnival.new_arena() end
    local value=e3ArenaLedger:GetValue()
    if type(value)~="string" or #value==0 or #value>12000 then return Carnival.new_arena() end
    local ok, decoded=pcall(dkjson.decode,value)
    if not ok or type(decoded)~="table" or type(decoded.cars)~="table" or #decoded.cars~=4
        or type(decoded.riders)~="table" or type(decoded.run)~="number" or type(decoded.impact)~="number" then
        return Carnival.new_arena()
    end
    for _, car in ipairs(decoded.cars) do
        if type(car)~="table" or type(car.x)~="number" or type(car.z)~="number"
            or type(car.vx)~="number" or type(car.vz)~="number" or type(car.yaw)~="number" then
            return Carnival.new_arena()
        end
    end
    return decoded
end

local function publish(now)
    if not has_room() or not self:HasOwnership() then return end
    local value=dkjson.encode(state)
    if value~=wire then
        e3ArenaLedger:SetValue(value)
        wire=value
    end
    next_sync=now+.10
end

local function membership(pid)
    if not state then return end
    local rider=state.riders[tostring(pid)]
    if rider then return rider,"coaster",rider.seat end
    for i,car in ipairs(state.cars) do
        if car.player==pid then return car,"bumper",i end
    end
end

function HandleCarnivalRequest(action,pid,ticket,x,z)
    if not leader() or type(pid)~="number" or not math.tointeger(pid) or pid<0 or pid>2147483647
        or type(ticket)~="string" or #ticket<1 or #ticket>56 or not ticket:match("^[%w%.]+$") then return end
    local now=U.Time.realtimeSinceStartup
    local stamp=clock(now)
    if not stamp then return end
    state=state or read_state()
    local member,kind=membership(pid)
    if member then
        if member.ticket~=ticket then return end
        if action=="leave" then
            if kind=="coaster" then
                state.riders[tostring(pid)]=nil
                if next(state.riders)==nil then state.run=0 end
            else member.player,member.ticket,member.input_x,member.input_z=nil,nil,0,0 end
            publish(now)
        elseif action=="keep" then
            member.expires=stamp+Carnival.lease_seconds
            if kind=="bumper" then member.input_x,member.input_z=Carnival.direction(x,z) end
        end
        return
    end
    if action~="coaster" and action~="bumper" then return end
    local player=Players.GetPlayer(pid)
    local actor=player and player:GetActor() or (not has_room() and Actors.GetLocalActor())
    if action=="coaster" then
        if not position_near(actor,platform,5.7) or (state.run>0 and stamp>=state.run) then return end
        local used={}
        for _,rider in pairs(state.riders) do used[rider.seat]=true end
        for i=1,3 do
            if not used[i] then
                if state.run==0 then state.run=stamp+Carnival.board_seconds end
                state.riders[tostring(pid)]={ticket=ticket,seat=i,expires=stamp+Carnival.lease_seconds}
                publish(now)
                return
            end
        end
    elseif position_near(actor,entry,7.2) then
        for _,car in ipairs(state.cars) do
            if not car.player then
                car.player,car.ticket,car.expires=pid,ticket,stamp+Carnival.lease_seconds
                publish(now)
                return
            end
        end
    end
end

local function request(action,pid,ticket,x,z)
    if not pid then return end
    if has_room() and not self:HasOwnership() then
        self:SendMessageToOwner("HandleCarnivalRequest",action,pid,ticket,x or 0,z or 0)
    else
        HandleCarnivalRequest(action,pid,ticket,x or 0,z or 0)
    end
end

local function begin(kind,now)
    local actor=Actors.GetLocalActor()
    if not World.can_act(actor) or trip or pending or cleanup then return end
    if not clock(now) then note("房间时间同步中",now); return end
    if kind=="coaster" and state and state.run>0 and clock(now)>=state.run then
        note("列车巡游中 请等它回站",now)
        return
    end
    local pid=get_player_id(actor)
    if not pid then note("玩家正在连接",now); return end
    serial=serial+1
    local ticket=string.format("%d.%d.%d",pid,math.floor(now*100),serial)
    pending={actor=actor,kind=kind,pid=pid,ticket=ticket,deadline=now+2.9}
    request(kind,pid,ticket)
end

local function stop_audio()
    if Lifetime.alive(wind) then wind:Stop() end
    if Lifetime.alive(tail) then tail.emitting=false; tail:Clear() end
end

local function coaster_reward(actor)
    local host=World.workshop()
    if host and host.CommitExpansionProfile then
        host.CommitExpansionProfile(actor,function(profile)
            if profile.island6_coaster_completed then return end
            profile.island6_coaster_completed=true
            return true
        end)
    end
end

local function leave(now,completed,departed)
    local record=trip or pending
    trip,pending=nil,nil
    local landing
    if record and not departed then landing=record.landing end
    if controls and controls.rider then
        local actor=controls.rider.actor
        if not controls:RestorePlayerControl(actor,landing) then cleanup={actor=actor,landing=landing} end
    end
    stop_audio()
    if hud then hud:hide() end
    if record then
        if Lifetime.alive(record.ribbon) then pcall(U.Object.Destroy,record.ribbon) end
        pcall(request,"leave",record.pid,record.ticket)
        if completed then
            pcall(coaster_reward,record.actor)
            note("全程巡游完成 已返回站台",now)
        end
    end
end

local function guard(action,now)
    local ok,reason=pcall(action,now)
    if not ok then
        pcall(leave,now)
        log:warnOnce("carnival-runtime",tostring(reason))
    end
end

local function make_key(node,i)
    local renderers=node.gameObject:GetComponentsInChildren(typeof(U.Renderer))
    if renderers.Length==0 then return end
    local bounds=renderers[0].bounds
    for idx=1,renderers.Length-1 do bounds:Encapsulate(renderers[idx].bounds) end
    local p,s=bounds.center,bounds.size
    local sensor=Lifetime.keep(U.GameObject("CarnivalPianoSensor_"..i))
    sensor.transform.position=V(p.x,piano.position.y+.47,p.z)
    local box=sensor:AddComponent(typeof(U.BoxCollider))
    box.isTrigger=true
    box.size=V(math.max(.21,s.x*.87),1.26,math.max(.5,s.z*.85))
    local source=Audio.source(sensor,1)
    local color=World.material(rainbow[(i-1)%#rainbow+1])
    local glow=Lifetime.keep(World.primitive("CarnivalPianoGlow_"..i,U.PrimitiveType.Cylinder,sensor.transform,color,V(.15,.54,.15)))
    glow.transform.position=V(p.x,bounds.max.y+.58,p.z)
    glow:SetActive(false)
    return {node=node,box=box,base=node.localPosition,source=source,glow=glow,hit=0}
end

local function piano_walkway()
    local floor=Lifetime.keep(U.GameObject("CarnivalPianoWalkway"))
    floor.transform.position=piano.position
    floor.transform.rotation=piano.rotation
    -- Low front risers lead to the key tops without blocking the main path.
    for _,step in ipairs({{.13,-2.60,.45},{.26,-2.16,.45},{.43,-.30,3.25}}) do
        local box=floor:AddComponent(typeof(U.BoxCollider))
        box.center=V(0,step[1]/2,step[2])
        box.size=V(9.66,step[1],step[3])
    end
    return floor
end

local function piano_score()
    local board=Hud.new("CarnivalPianoScoreBoard",0,guard,true,hud)
    local transform=board.root.transform
    transform.position=piano:TransformPoint(V(6.5,1.85,-.55))
    transform.rotation=piano.rotation
    transform.localScale=V.one*.006
    transform.sizeDelta=U.Vector2(317,108)
    board:shape("ScoreFace",0,0,317,108,Hud.panel)
    board:label("ScoreName","小星星",10,4,297,35,24,Hud.gold,Hud.panel)
    board:label("ScoreNotesFirst","1 1 5 5 6 6 5",10,40,297,27,20,Hud.ink,Hud.panel)
    board:label("ScoreNotesSecond","4 4 3 3 2 2 1",10,70,297,27,20,Hud.ink,Hud.panel)
    board:end_frame()
    return board
end

local function piano_ready()
    if not Lifetime.alive(piano) then piano=World.find("carnival_floor_piano") end
    if not piano then return end
    hall.piano_floor = hall.piano_floor or piano_walkway()
    hall.score = hall.score or piano_score()
    for i,rule in ipairs(Manifest.expansion.model_bindings.starlight_floor_piano.keys) do
        if not hall.keys[i] then
            local key=World.child(piano,rule.node)
            if key then hall.keys[i]=make_key(key,i) end
        end
    end
end

local function score_near(actor, radius)
    return actor and Lifetime.alive(piano)
        and (actor.position-piano:TransformPoint(V(6.5,0,-.55))).sqrMagnitude <= radius^2
end

local function sound_key(index, now, encore)
    local key = hall.keys[index]
    if not key then return end
    key.hit=now
    key.glow:SetActive(true)
    piano_plays=piano_plays+1
    local pitch=2^(Carnival.notes[index]/12)
    hall.pitch_list[index]=pitch
    if encore and not hall.song_source then
        hall.song_source = Audio.source(Lifetime.keep(U.GameObject("IslandSixStarlightScore")),0)
    end
    Audio.play(encore and hall.song_source or key.source,"piano",pitch,encore and .49 or .67)
    if encore then
        local link = Link.controller()
        if link and link.EmitInterconnectNote then link.EmitInterconnectNote(key.glow.transform.position,index) end
    end
end

function ReceiveInterconnectSong(player_id, stamp)
    local now=U.Time.realtimeSinceStartup
    if not has_room() or type(player_id)~="number" or not math.tointeger(player_id)
        or player_id<0 or player_id>2147483647 or type(stamp)~="number" or stamp~=stamp then return end
    local shared_time=clock(now)
    local player=Players.GetPlayer(player_id)
    if not shared_time or not score_near(player and player:GetActor(),7)
        or shared_time<stamp-1 or shared_time>=stamp+Registry.interconnect.song_seconds
        or hall.song_start and stamp<hall.song_start+Registry.interconnect.song_seconds then return end
    hall.song_start,hall.song_beat=stamp,nil
end

local function offer_melody(now)
    local actor=Actors.GetLocalActor()
    if trip or pending or cleanup or not World.can_act(actor) or not actor:IsGrounded() or not score_near(actor,3.7) then return end
    local stamp=clock(now)
    if not stamp then return note("房间同步中",now) end
    if hall.song_start and stamp<hall.song_start+Registry.interconnect.song_seconds then return note("星空演奏进行中",now) end
    local workshop=World.workshop()
    if not workshop or not workshop.CommitExpansionProfile then return end
    local coins,reason=workshop.CommitExpansionProfile(actor,Link.redeem_song)
    if not coins then
        return note(reason=="melody" and "需要 1 枚音律星片" or (reason=="full" and "星光币已满" or "存档同步中"),now)
    end
    hall.song_start,hall.song_beat=stamp,nil
    if has_room() then
        local id=get_player_id(actor)
        if id then self:SendMessageToOthers("ReceiveInterconnectSong",id,stamp) end
    end
    note(("星空自动演奏  星光币 +%d"):format(coins),now)
end

local function piano_actor(actor, now)
    if not actor or not actor.gameObject or not position_near(actor,piano,10) then
        if actor then hall.contacts[actor.actorID]=nil end
        return
    end
    local id=actor.actorID or 0
    local p=actor.position+V(0,.12,0)
    local current
    for i=#Carnival.notes,1,-1 do
        local key=hall.keys[i]
        if key and key.box.bounds:Contains(p) then current=i; break end
    end
    if current and current~=hall.contacts[id] then
        sound_key(current,now,false)
        if actor.isLocal then
            local workshop=World.workshop()
            if workshop and workshop.CommitExpansionProfile then
                workshop.CommitExpansionProfile(actor,function(profile) return Link.mark(profile,"piano") end)
            end
        end
    end
    hall.contacts[id]=current
end

local function play_piano(actor,now,stamp)
    if stamp and hall.song_start then
        local beat,key=Link.song_note(stamp-hall.song_start)
        if beat and hall.song_beat~=beat then
            hall.song_beat=beat
            if key>0 then sound_key(key,now,true) end
        end
    end
    if now>=next_key then
        next_key=now+.05
        local actors=Actors.GetActors()
        local scanned=pcall(function()
            for i=0,actors.Length-1 do piano_actor(actors[i],now) end
        end)
        if not scanned then piano_actor(actor,now) end
    end
    for _,key in pairs(hall.keys) do
        if key.hit>0 then
            local age=now-key.hit
            key.node.localPosition=key.base-V(0,.13*math.max(0,1-age/.26),0)
            if age>.42 then key.hit=0; key.glow:SetActive(false) end
        end
    end
end

local function bind_scene()
    station=station or World.find("carnival_coaster_station")
    train=train or World.find("carnival_coaster_train")
    platform=platform or World.child(station,"PlatformBoarding")
    local ring=World.find("carnival_bumper_arena")
    arena=arena or World.child(ring,"ArenaCenter")
    entry=entry or World.child(ring,"ArenaEntry")
    for i=1,4 do
        if not hall.cars[i] then
            local root=World.find(string.format("carnival_bumper_car_%02d",i))
            local seat=World.child(root,"BumperDriverSeat")
            if seat then hall.cars[i]={root=root,seat=seat,impact=0} end
        end
    end
    if not course then
        local points={}
        for i=1,19 do
            local p=World.find(string.format("coaster_waypoint_%02d",i))
            if not p then return end
            points[#points+1]=p.position
        end
        course=Carnival.course(points)
    end
    if train and not wind then
        for i,name in ipairs({"Seat_Lead","Seat_Middle","Seat_Tail"}) do hall.seats[i]=World.child(train,name) end
        local emitter=Lifetime.keep(U.GameObject("E3CoasterEffects"))
        emitter.transform:SetParent(train,false)
        emitter.transform.localPosition=V(0,1,-3.3)
        wind=Audio.source(emitter,0)
        local ribbon=emitter:AddComponent(typeof(U.TrailRenderer))
        ribbon.material=spark_material
        ribbon.time,ribbon.startWidth,ribbon.endWidth=.35,.22,0
        ribbon.startColor,ribbon.endColor=U.Color(1,.67,.42,.9),U.Color(1,.3,.8,0)
        ribbon.emitting=false
        tail=ribbon
    end
    piano_ready()
end

local function sparkle(position,now)
    if not bump_sound then
        local emitter=Lifetime.keep(U.GameObject("CarnivalBumperImpactAudio"))
        bump_sound=Audio.source(emitter,1)
    end
    bump_sound.transform.position=position
    Audio.play(bump_sound,"bump",1,.48)
    for i=1,5 do
        local index=(impacts*5+i-1)%15+1
        local spark=hall.sparks[index]
        if not spark then
            local object=Lifetime.keep(World.primitive("CarnivalCollisionSpark",U.PrimitiveType.Cube,nil,spark_material,V(.135,.135,.135)))
            spark={object=object}
            hall.sparks[index]=spark
        end
        local angle=i*math.pi*2/5
        spark.position,spark.velocity,spark.ended=position+V(0,.72,0),V(math.sin(angle)*2.2,2,math.cos(angle)*2.2),now+.38
        spark.object.transform.position=spark.position
        spark.object.transform.rotation=Q.Euler(45,i*35,33)
        spark.object:SetActive(true)
    end
    impacts=impacts+1
end

local function room_update(now,stamp)
    local owns=leader()
    if not state or was_owner~=owns then state,was_owner=read_state(),owns end
    if now<next_room then return end
    next_room=now+.05
    if owns then
        Carnival.step(state,last_physics>0 and now-last_physics or .05,stamp)
        last_physics=now
        if now>=next_sync then publish(now) end
    elseif has_room() then
        local value=e3ArenaLedger:GetValue()
        if value~=wire then state,wire=read_state(),value end
    end
end

local function drive(now,dt)
    if not arena or not state then return end
    local base=arena.position
    for i,data in ipairs(state.cars) do
        local car=hall.cars[i]
        if car and Lifetime.alive(car.root) then
            local target=V(base.x+data.x,base.y+.025,base.z+data.z)
            local alpha=math.min(1,dt*12)
            car.root.position=V.Lerp(car.root.position,target,alpha)
            car.root.rotation=Q.Slerp(car.root.rotation,Q.Euler(0,data.yaw,0),alpha)
            if data.impact~=car.impact then
                car.impact=data.impact
                if data.impact>(hall.last_impact or 0) then
                    hall.last_impact=data.impact
                    sparkle(car.root.position,now)
                end
            end
        end
    end
    for _,spark in pairs(hall.sparks) do
        if spark.object.activeSelf then
            local left = spark.ended-now
            if left<=0 then spark.object:SetActive(false)
            else spark.object.transform.position=spark.position+spark.velocity*(.38-left) end
        end
    end
end

local function apply_trail_skin(record,speed)
    if not record or record.kind~="bumper" then return end
    local work=World.workshop()
    local profile=work and work.GetExpansionProfile and work.GetExpansionProfile(record.actor)
    local farm=profile and profile.island7_farm
    local active=farm and farm.outfit and farm.outfit.trail=="trail_kart_prism" and speed>.3
    if active and not record.ribbon then
        local model=hall.cars[record.seat].root
        local obj=U.GameObject("FarmKartPrismTrail")
        obj.transform:SetParent(model,false)
        obj.transform.localPosition=V(0,.45,-1.05)
        record.ribbon=obj
        local renderer=obj:AddComponent(typeof(U.TrailRenderer))
        renderer.material=spark_material
        renderer.time,renderer.startWidth,renderer.endWidth=.36,.25,0
        renderer.startColor,renderer.endColor=U.Color(1,.45,.8,.95),U.Color(.3,.95,1,0)
    elseif not active and record.ribbon then
        U.Object.Destroy(record.ribbon)
        record.ribbon=nil
    end
end

local function ride_update(actor,stamp,now)
    if pending then
        local record=pending
        local member,kind,seat=membership(record.pid)
        if actor~=record.actor or not World.can_act(actor) or now>=record.deadline then
            leave(now,nil,actor~=record.actor)
            note("座位暂不可用 请再试",now)
        elseif member and member.ticket==record.ticket and kind==record.kind then
            record.seat,record.start=seat,state.run
            if kind=="coaster" and Lifetime.alive(platform) then
                record.landing=platform.position+V(0,.22,0)
            elseif Lifetime.alive(entry) then record.landing=entry.position+V(0,.24,-1.5) end
            trip,pending=record,nil
            local anchor=kind=="coaster" and hall.seats[seat] or (hall.cars[seat] and hall.cars[seat].seat)
            if not controls:lock(actor,anchor) then leave(now); return end
            if kind=="coaster" then controls:open_camera() end
            next_ping=0
        end
    end
    if not trip then return end
    local record=trip
    if actor~=record.actor or not Lifetime.alive(actor.gameObject) then leave(now,nil,true); return end
    if record.kind=="coaster" and stamp>=record.start+Carnival.ride_seconds then leave(now,true); return end
    local member=membership(record.pid)
    if not member or member.ticket~=record.ticket then leave(now); return end
    if record.kind=="bumper" then apply_trail_skin(record,math.sqrt(member.vx^2+member.vz^2)) end
    if now>=next_ping then
        next_ping=now+(record.kind=="bumper" and .10 or .56)
        request("keep",record.pid,record.ticket,record.dx,record.dz)
    end
end

local function render(actor,stamp,now)
    local screen=hud:begin_frame()
    if not screen then hud:end_frame(); return end
    if trip then
        if trip.kind=="coaster" and controls.photo then
            hud:button("CoasterBackFromPhoto","退出留影",screen.left,screen.top,116,56,Hud.peach,function() controls:stop_photo() end)
        else
            local x=screen.right-106
            hud:button("CarnivalExit","下车",x,screen.top,106,56,Hud.peach,function(t) leave(t) end)
            if trip.kind=="coaster" then
                hud:button("CoasterCleanPhoto","纯净留影",x-134,screen.top,125,56,Hud.gold,function() controls:photograph(hud.root) end)
                local rest=math.max(0,math.ceil(trip.start+Carnival.ride_seconds-stamp))
                hud:label("CoasterRideTime",("巡游还剩 %d 秒"):format(rest),screen.center-95,screen.top+62,190,38,21)
            else
                local w=56
                local x0=screen.center-(2*w+4)
                local y=screen.bottom-56
                for i,key in ipairs({"left","forward","back","right"}) do
                    hud:button("Bumper_"..key,({"左","前","后","右"})[i],x0+(i-1)*(w+3),y,w,56,Hud.gold)
                end
                local keys=U.KeyCode
                local left=hud:held("Bumper_left",keys.A,keys.LeftArrow) and 1 or 0
                local right=hud:held("Bumper_right",keys.D,keys.RightArrow) and 1 or 0
                local forward=hud:held("Bumper_forward",keys.W,keys.UpArrow) and 1 or 0
                local back=hud:held("Bumper_back",keys.S,keys.DownArrow) and 1 or 0
                trip.dx,trip.dz=Carnival.direction(right-left,forward-back)
            end
        end
    elseif pending then
        hud:label("CarnivalWaiting","正在确认座位",screen.center-96,screen.bottom-57,192,56)
    elseif World.can_act(actor) then
        local x,y=screen.center-130,screen.bottom-56
        if position_near(actor,platform,5.7) then
            hud:button("CarnivalBoardCoaster","乘坐过山车",x,y,260,56,Hud.gold,function(t) begin("coaster",t) end)
        elseif position_near(actor,entry,7.2) then
            hud:button("CarnivalBoardBumper","驾驶碰碰车",x,y,260,56,Hud.mint,function(t) begin("bumper",t) end)
        elseif score_near(actor,3.7) then
            local w=math.min(280,screen.lane_right-screen.lane_left)
            hud:button("CarnivalOfferMelody","投入 1 枚音律星片",screen.center-w/2,y,w,56,Hud.gold,offer_melody)
        elseif position_near(actor,piano,7.6) then
            local w=math.min(536,screen.lane_right-screen.lane_left)
            hud:label("CarnivalPianoScore","小星星   1 1 5 5 6 6 5   4 4 3 3 2 2 1",screen.center-w/2,y,w,56,23)
        end
    end
    if notice and now<notice_until and not controls.photo then
        local w=math.min(290,screen.lane_right-screen.lane_left)
        hud:label("CarnivalNotice",notice,screen.center-w/2,screen.bottom-114,w,42)
    end
    hud:end_frame()
end

local function update(now)
    if not hud or not controls then return end
    local actor=Actors.GetLocalActor()
    if cleanup and controls:RestorePlayerControl(cleanup.actor,cleanup.landing) then cleanup=nil end
    local p=actor and actor.position
    local near=p and (p.x-region.x)^2+(p.z-region.z)^2<=53^2 and math.abs(p.y-region.y)<32
    if not near and not trip and not pending and not state then hud:hide(); return end
    if now>=next_bind and near then next_bind=now+1; bind_scene() end
    local dt=math.min(.1,math.max(0,now-(hall.last or now)))
    hall.last=now
    local stamp=clock(now)
    if stamp then
        room_update(now,stamp)
        ride_update(actor,stamp,now)
        if near or trip then drive(now,dt) end
        if (near or trip) and course and Lifetime.alive(train) then
            local elapsed=state.run>0 and stamp-state.run or 0
            local p0,ahead,speed=Carnival.ride_pose(course,elapsed)
            local at,to=V(p0.x,p0.y,p0.z),V(ahead.x,ahead.y,ahead.z)
            train.position=at
            train.rotation=Q.LookRotation(to-at,V.up)
            if trip and trip.kind=="coaster" then
                controls:camera_pose(at,to,speed)
                if elapsed>=0 and Lifetime.alive(tail) then
                    tail.emitting=true
                    tail.startWidth=.10+speed*.038
                    Audio.wind(wind,speed)
                end
            end
        end
    elseif trip or pending then
        leave(now)
        note("房间同步中 已返回",now)
    end
    local focused=U.Application.isFocused
    if focused then focus_lost_at=nil elseif prior_focused then focus_lost_at=now end
    prior_focused=focused
    if trip or pending then
        if (focus_lost_at and now-focus_lost_at>.4) or dt==0 and not actor then leave(now) end
        if U.Input.GetKeyDown(U.KeyCode.Escape) then
            if controls.photo then controls:stop_photo() else leave(now) end
        end
    end
    if Lifetime.alive(piano) and near then play_piano(actor,now,stamp) end
    render(actor,stamp,now)
end

function Start()
    controls=Control.new()
    hud=Hud.new("IslandSixHUD",272,guard)
    spark_material=World.material(dark_spark)
    bind_scene()
    local ok,why=pcall(Audio.warm)
    if not ok then log:warnOnce("carnival-audio",tostring(why)) end
end

function Update() guard(update,U.Time.realtimeSinceStartup) end
function LateUpdate()
    if not trip then return end
    local ok, aligned=pcall(controls.follow,controls)
    if not ok or not aligned then leave(U.Time.realtimeSinceStartup) end
end
function OnActorDespawned(actor)
    if actor then hall.contacts[actor.actorID]=nil end
    if (trip and trip.actor==actor) or (pending and pending.actor==actor) then leave(U.Time.realtimeSinceStartup,nil,true) end
end
function OnApplicationPause(paused) if paused then leave(U.Time.realtimeSinceStartup) end end
function OnDisable()
    leave(U.Time.realtimeSinceStartup)
    if cleanup and controls then controls:RestorePlayerControl(cleanup.actor,cleanup.landing) end
end
function OnDestroy() OnDisable(); Lifetime.dispose() end

function GetCarnivalSnapshot()
    local out={active=trip and trip.kind or "", seated=trip and trip.seat or 0, piano_plays=piano_plays, impacts=impacts,
        piano_pitch=hall.pitch_list, encore_beat=hall.song_beat, encore_started=hall.song_start, ride_seconds=Carnival.ride_seconds, shared=has_room(), length=course and course.length or 0, cars={}}
    for i,car in ipairs(state and state.cars or {}) do out.cars[i]={x=car.x,z=car.z,impact=car.impact} end
    return out
end
