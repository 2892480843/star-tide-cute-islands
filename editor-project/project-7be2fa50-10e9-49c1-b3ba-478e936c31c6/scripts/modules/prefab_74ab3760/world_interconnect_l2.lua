---@id 3355e29c-a31a-4f67-8e79-962f0d23bba1
---@referenceName world_interconnect_l2.lua
---@displayName 七岛连通
---@var TravelDefinitions:string="[]"
---@var VisualDefinitions:string="{}"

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
    width=588, height=1316,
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
        [21435] = { 131, 34.000 },
        [21451] = { 132, 34.000 },
        [21457] = { 133, 34.000 },
        [21462] = { 134, 34.000 },
        [21487] = { 135, 34.000 },
        [21516] = { 136, 34.000 },
        [21521] = { 137, 34.000 },
        [21548] = { 138, 34.000 },
        [21560] = { 139, 34.000 },
        [21709] = { 140, 34.000 },
        [21796] = { 141, 34.000 },
        [21890] = { 142, 34.000 },
        [22242] = { 143, 34.000 },
        [22270] = { 144, 34.000 },
        [22280] = { 145, 34.000 },
        [22312] = { 146, 34.000 },
        [22330] = { 147, 34.000 },
        [22343] = { 148, 34.000 },
        [22346] = { 149, 34.000 },
        [22363] = { 150, 34.000 },
        [22402] = { 151, 34.000 },
        [22443] = { 152, 34.000 },
        [22659] = { 153, 34.000 },
        [22812] = { 154, 34.000 },
        [22823] = { 155, 34.000 },
        [22825] = { 156, 34.000 },
        [22855] = { 157, 34.000 },
        [22909] = { 158, 34.000 },
        [23376] = { 159, 34.000 },
        [23433] = { 160, 34.000 },
        [23436] = { 161, 34.000 },
        [23453] = { 162, 34.000 },
        [23456] = { 163, 34.000 },
        [23467] = { 164, 34.000 },
        [23500] = { 165, 34.000 },
        [23545] = { 166, 34.000 },
        [23547] = { 167, 34.000 },
        [23567] = { 168, 34.000 },
        [23576] = { 169, 34.000 },
        [23614] = { 170, 34.000 },
        [23665] = { 171, 34.000 },
        [23681] = { 172, 34.000 },
        [23707] = { 173, 34.000 },
        [23736] = { 174, 34.000 },
        [24037] = { 175, 34.000 },
        [24039] = { 176, 34.000 },
        [24050] = { 177, 34.000 },
        [24065] = { 178, 34.000 },
        [24066] = { 179, 34.000 },
        [24120] = { 180, 34.000 },
        [24125] = { 181, 34.000 },
        [24179] = { 182, 34.000 },
        [24182] = { 183, 34.000 },
        [24187] = { 184, 34.000 },
        [24320] = { 185, 34.000 },
        [24341] = { 186, 34.000 },
        [24377] = { 187, 34.000 },
        [24402] = { 188, 34.000 },
        [24425] = { 189, 34.000 },
        [24459] = { 190, 34.000 },
        [24471] = { 191, 34.000 },
        [24515] = { 192, 34.000 },
        [24517] = { 193, 34.000 },
        [24700] = { 194, 34.000 },
        [24863] = { 195, 34.000 },
        [24895] = { 196, 34.000 },
        [25104] = { 197, 34.000 },
        [25163] = { 198, 34.000 },
        [25171] = { 199, 34.000 },
        [25214] = { 200, 34.000 },
        [25302] = { 201, 34.000 },
        [25343] = { 202, 34.000 },
        [25351] = { 203, 34.000 },
        [25423] = { 204, 34.000 },
        [25490] = { 205, 34.000 },
        [25506] = { 206, 34.000 },
        [25645] = { 207, 34.000 },
        [25910] = { 208, 34.000 },
        [25918] = { 209, 34.000 },
        [26080] = { 210, 34.000 },
        [26085] = { 211, 34.000 },
        [26102] = { 212, 34.000 },
        [26126] = { 213, 34.000 },
        [26143] = { 214, 34.000 },
        [26230] = { 215, 34.000 },
        [26242] = { 216, 34.000 },
        [26262] = { 217, 34.000 },
        [26292] = { 218, 34.000 },
        [26376] = { 219, 34.000 },
        [26421] = { 220, 34.000 },
        [26495] = { 221, 34.000 },
        [26497] = { 222, 34.000 },
        [26522] = { 223, 34.000 },
        [26524] = { 224, 34.000 },
        [26641] = { 225, 34.000 },
        [26691] = { 226, 34.000 },
        [26825] = { 227, 34.000 },
        [26893] = { 228, 34.000 },
        [27597] = { 229, 34.000 },
        [27700] = { 230, 34.000 },
        [27728] = { 231, 34.000 },
        [27785] = { 232, 34.000 },
        [27827] = { 233, 34.000 },
        [27839] = { 234, 34.000 },
        [27849] = { 235, 34.000 },
        [27861] = { 236, 34.000 },
        [27873] = { 237, 34.000 },
        [27874] = { 238, 34.000 },
        [27934] = { 239, 34.000 },
        [27966] = { 240, 34.000 },
        [27969] = { 241, 34.000 },
        [28014] = { 242, 34.000 },
        [28023] = { 243, 34.000 },
        [28165] = { 244, 34.000 },
        [28216] = { 245, 34.000 },
        [28286] = { 246, 34.000 },
        [28369] = { 247, 34.000 },
        [28385] = { 248, 34.000 },
        [28526] = { 249, 34.000 },
        [28779] = { 250, 34.000 },
        [28783] = { 251, 34.000 },
        [28789] = { 252, 34.000 },
        [28843] = { 253, 34.000 },
        [28857] = { 254, 34.000 },
        [28860] = { 255, 34.000 },
        [28902] = { 256, 34.000 },
        [28909] = { 257, 34.000 },
        [29190] = { 258, 34.000 },
        [29233] = { 259, 34.000 },
        [29255] = { 260, 34.000 },
        [29392] = { 261, 34.000 },
        [29483] = { 262, 34.000 },
        [29615] = { 263, 34.000 },
        [29645] = { 264, 34.000 },
        [29664] = { 265, 34.000 },
        [29705] = { 266, 34.000 },
        [29748] = { 267, 34.000 },
        [29827] = { 268, 34.000 },
        [29916] = { 269, 34.000 },
        [30028] = { 270, 34.000 },
        [30142] = { 271, 34.000 },
        [30333] = { 272, 34.000 },
        [30334] = { 273, 34.000 },
        [30343] = { 274, 34.000 },
        [30382] = { 275, 34.000 },
        [30415] = { 276, 34.000 },
        [30418] = { 277, 34.000 },
        [30456] = { 278, 34.000 },
        [30457] = { 279, 34.000 },
        [30707] = { 280, 34.000 },
        [30721] = { 281, 34.000 },
        [30722] = { 282, 34.000 },
        [30913] = { 283, 34.000 },
        [31048] = { 284, 34.000 },
        [31085] = { 285, 34.000 },
        [31181] = { 286, 34.000 },
        [31283] = { 287, 34.000 },
        [31354] = { 288, 34.000 },
        [31389] = { 289, 34.000 },
        [31454] = { 290, 34.000 },
        [31456] = { 291, 34.000 },
        [31548] = { 292, 34.000 },
        [31629] = { 293, 34.000 },
        [31661] = { 294, 34.000 },
        [31665] = { 295, 34.000 },
        [31958] = { 296, 34.000 },
        [32034] = { 297, 34.000 },
        [32456] = { 298, 34.000 },
        [32466] = { 299, 34.000 },
        [32654] = { 300, 34.000 },
        [32771] = { 301, 34.000 },
        [32819] = { 302, 34.000 },
        [32932] = { 303, 34.000 },
        [32982] = { 304, 34.000 },
        [33030] = { 305, 34.000 },
        [33310] = { 306, 34.000 },
        [33457] = { 307, 34.000 },
        [33639] = { 308, 34.000 },
        [33683] = { 309, 34.000 },
        [33719] = { 310, 34.000 },
        [33804] = { 311, 34.000 },
        [33909] = { 312, 34.000 },
        [34255] = { 313, 34.000 },
        [34425] = { 314, 34.000 },
        [34588] = { 315, 34.000 },
        [34913] = { 316, 34.000 },
        [35199] = { 317, 34.000 },
        [35265] = { 318, 34.000 },
        [35266] = { 319, 34.000 },
        [35299] = { 320, 34.000 },
        [35832] = { 321, 34.000 },
        [35868] = { 322, 34.000 },
        [35895] = { 323, 34.000 },
        [35930] = { 324, 34.000 },
        [36134] = { 325, 34.000 },
        [36187] = { 326, 34.000 },
        [36305] = { 327, 34.000 },
        [36339] = { 328, 34.000 },
        [36393] = { 329, 34.000 },
        [36710] = { 330, 34.000 },
        [36712] = { 331, 34.000 },
        [36731] = { 332, 34.000 },
        [36798] = { 333, 34.000 },
        [36807] = { 334, 34.000 },
        [36816] = { 335, 34.000 },
        [36820] = { 336, 34.000 },
        [36865] = { 337, 34.000 },
        [36895] = { 338, 34.000 },
        [36898] = { 339, 34.000 },
        [36930] = { 340, 34.000 },
        [37239] = { 341, 34.000 },
        [37266] = { 342, 34.000 },
        [37319] = { 343, 34.000 },
        [37329] = { 344, 34.000 },
        [38035] = { 345, 34.000 },
        [38050] = { 346, 34.000 },
        [38075] = { 347, 34.000 },
        [38083] = { 348, 34.000 },
        [38107] = { 349, 34.000 },
        [38134] = { 350, 34.000 },
        [38182] = { 351, 34.000 },
        [38271] = { 352, 34.000 },
        [38381] = { 353, 34.000 },
        [38598] = { 354, 34.000 },
        [38646] = { 355, 34.000 },
        [38706] = { 356, 34.000 },
        [38899] = { 357, 34.000 },
        [38901] = { 358, 34.000 },
        [39030] = { 359, 34.000 },
        [39034] = { 360, 34.000 },
        [39046] = { 361, 34.000 },
        [39057] = { 362, 34.000 },
        [39063] = { 363, 34.000 },
        [39118] = { 364, 34.000 },
        [39134] = { 365, 34.000 },
        [39135] = { 366, 34.000 },
        [39532] = { 367, 34.000 },
        [39547] = { 368, 34.000 },
        [39640] = { 369, 34.000 },
        [40060] = { 370, 34.000 },
        [40100] = { 371, 34.000 },
        [40120] = { 372, 34.000 },
        [40144] = { 373, 34.000 },
        [40482] = { 374, 34.000 },
        [40644] = { 375, 34.000 },
        [40784] = { 376, 34.000 },
        [40863] = { 377, 34.000 },
        [65292] = { 378, 34.000 },
        [65306] = { 379, 34.000 },
    },
    data={
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8CsBA/D/8P/wHAgPBfD/8P/wHAoO8P/w//AcBA8C8P/w//AbAw8D8P/w//AZAi8E8BcDLwLw",
        "//D8Ai8E8BcDLwLw//D8Ai8E8BcDLwLw//D8ASUB8BcBJQHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/QAEmAfD/8P/wGQMvAvD/8P/wGQMvAvD/8P/wGQMvAvD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8MAB8AkB8FEBDAHwCQMMCPArBgQB8AED",
        "CgHwEQYOLw4LA/AGAfATGwbwewwNDg0KAvAdAg8O8BAFDA4fDgoC4AcPCwcC8AUGDgfwAAcLAdAJDwrwLA0PCDAFBPACAg4fBfAVAgYC8AECLwwJ",
        "BQKwBg4PCvARCl8OAfACAQ4vChADAdABErANDwfwAQMOLw4LAcADAvEKAgPwCQIBwAES8AgCEAFPCvAQCw2sDQ8N8BAJXw3QAw4/DAYB8AAEDB8N",
        "4AQfDQPACA8J8BEECgwNDk8ODAoFwAgPDgEQBh8F8AEJLwvwFAkvBPAABW8NCQUBUAILHw0D8BEGBRMCBh8G8AIDTwcA/wIIsAwPBvABBh8ODR8J",
        "wP8OsAUCkAL/AQigCgkFAXAHDwUAAQIBAAUPDEAFDAOQBg0KBwQBcAvfDPAQBQQCEQUfBOACBgovDgfABAsfDggB8AADDQ8OArAIDwjwEATfCrAB",
        "Dg8IEAIMHwegCAEQAR8GDg8B8BILPw4B8AALDwoFCQw/DkAHLwjwGQoPCvACAgQCAAcPDAD/AgiwCw8G8AERIAYPC8D/DqADHw4MCQYDQAIPHj0O",
        "Dw5NDg8IoA4vDQkFATAJDw4BMAIPDEAKDwiQCk8MCQUBMAsPAyABDw4wAg8M8BYMDwfwAgEFDB8NA3ABBw0fDQcB8AMBDQ8LsAgPCPAQCQ8MAwFg",
        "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",
        "BVAMDwbwEggPCgABCh8NA/ACCA8J0A4PA/AFAfAFAh8BwAufAQDvAsAM/woL8AEKDwdgDA8DYAgPCfAABA8JEAkPAxAPDWAFDwrwBAYPBxALDwEA",
        "AQ8LAALPCdAKDwIACA8EAAUPBwQODAEgAQ8O8AgJDwmQBR8NCAHwBgUPDGAGDwpwDg8D4AsPDQoHAwADBAKQAgMCAAMHCw4PCdAEDw58Dg8OfA0P",
        "CvABBQ8MYAsPDggPDFAMDwbwEgoPBwUOHwkB8AMIDwnQDg8D8AUM/wgDwAgPDi0ODw4NDgIAAgEwCA8JMAEC0AsN/AkL8AEKDw1sDg98Dg8J8AAE",
        "DwkQCQ8DEA8NAAUdLA0PDjwNDNAGDwcQCw8BAAEPCwABDw2ABg8J0AoPAgAIDwQABQ8HAQ0PCSABDw7wCAkPCWAECQAJPwjwBgUPDGAGDwpwDg8D",
        "0ANfDgsGAZACBgoOTw4CwAT/BwrwAQQPDVAKDw4DAQ4PBEANDwXwEgwPDR8MA/AFCA8O3B8D8AUJH70OHw49Dg8FwAcPCiAFDwuQCA8J8DEK/wUJ",
        "8AAEnw0ABc8M0AafCwABDw2ABg8J0AqPBwACDg8DEAEPDjABEvABCQ8JMAMIDR8HAgABCA8N8AYGDw5sDQ8OfB8D8AACBAYJDD8LBgEwAQYMPw0K",
        "BgQC4AQPC3AJDwdwBQ8K8AEDDw5ACR8FEAkPCUANDwXwEg4fDQXwBwj/AgPwBQYPDcAODwXwBAUPCyADDwyQCA8J8AgR8AAR8AUKDwdgDA8DYAgP",
        "CfAABA8NGg0PCxoPDQAEDwogBQ8KIAMPDNAGDwwaDg8qDwsAAQ8NgAYPCdAKDxoNDwsKDA8HEAbPDPABCQ8JEAoOPwsFIAEfAfAFB/8GBPAFAQQJ",
        "Dh8OBxEIDi8LBgLwBAQPC3AJDwdwBQ8K8AEDDw4wCR8GIAMPDkANDwXwEQEvCvAICA8J0A4PA/AFAx/ACw8I8AQEDw0gAg8OkAgPCfAIBP8CBfAF",
        "Cg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0ABA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCdAKDwIACA8EAAUPByAMDw6MDQvwAQkPCRAGDw0J",
        "BQFQDQ8E8AURcAYPCoACAfAJBAofHh8LBgHwBwQPC3AJDwdwBQ8K8AECHyAJHwZADg8EMA0PBPARAg8ODQ8J8AcJDwnQDg8D8AUBHwKwCA8M8AQC",
        "Dw4wHwGACA8J8AgEDw7bDg8F8AIGAwAKDwdgDA8DYAgPCfAABA8JEAkPAxAPDQAEDwogBQ8KIAMPC9AGDwcQCw8BAAEPCwABDw2ABg8J0AoPAgAI",
        "DwQABQ8HIAUPDfAMCQ8JIAGQCw8F8A8GDwrwFgQ/BfAIAwAEDwtwCQ8HcAUPCvABAh8QCR8HUAkPCTANDwTwEQMPDQIODwfwAQsIARAJDwnQDg8D",
        "EAMJDPABDg8EsAUPDvAEAR8BIA0PAoAIDwnwCAMPDdALDwXwAQUfBQoPB2AMDwNgCA8J4AUGDwkQCQ8DEA8NAAQPCiAFDwogAw8LwAYHDwcQCw8B",
        "AAEPCwACH40ODwnABwoPAgAIDwQABQ8HMA0PAzACCAXwBAkPCdALDxkNDwwDsAECAaAGDwqwAQIB8AYEDg8LDA8OBPAHDQwGDwtwCQ8HcAUPCvAB",
        "Ah8QBg8HYAUPDTANDwTwEQMPDQAEHwTgBi8JAgn/AgMECy8E8AAMDwawAh8D8AQODwIgDA8EgAgPCfAIAw8N0AsPBfABAgsfDg8ObR99Dg8J0AUv",
        "DRsNDysPDQAEDwogBQ8KIAMPC7AHLw0bDg8rDwsAA88KsAsvGw0PDAsMDwcQAwkEARACEAMPDgLwAwr/Bw6wA/8OBfAFBR8JEAkfBfAFAw4vDn0O",
        "Dw59Dg8K8AEBHyACcAEfAiANDwTwEQQPDBAIDw4B0AIIDi8ODWwfDVwPDS8MCAPwAAoPCMANDwbwBAwPBCAKDwYQAwFACA8JQAEC8AEDDw3QCw8F",
        "8AMH/wcK4AyvDgAEzwuwAQ2vDBABkBECsASvCBAIDwcgCw4CAAkPCvADCw49H20OLwkEAgAKDwWgAw4dTA0PDmwNH1wdDgXwBAUfBzAHHwTwBQEI",
        "/wgM8AEBH8ANDwYgDQ8E8BEFDwsgDA8L8AEFCx8OBUAFDw5AAgovCQPwAwgPC8AKDwrwBAsPBSAJDwcAAf8ADfABBP8CBfAEBA4PCXAHDw0BUBHg",
        "AQ4PBCAMDwMAEQAEDw4rDQ8OKwwPC8ADDw4CEAEeAQAR8A0HDwwgDQ8CABEAAQ4PAhABDw4QAQ4PBPAIDQ8HQAYfCQIwBQ8J8AQEDwxgBA8M8A0C",
        "Dg8HUAkPDgLwBgMNDw4DYAUfBmABAvABAR8BsAoPCiANDwTwEQUPCyADHwbwAgMLHwoBEAENDwYwBw4fCQLwBQcPDsAHDw3wBAoPByAHDwkAAR/O",
        "Dw3wAQQNHLssBfAFAw4PCXAIDwzwCAUPDCAEDwowBA8KIAUPCiADDwvQBw8LIAYPCCAB4BGwDA8GEAUPCjAHDwogBg8JIAYPDPAIBw8OASAKDw0E",
        "UAIOBfAEBA8MYAQPDPANDA8LcAwPC/AHAQofBmAEHwbwCQEfAbAHCQQgDQ8E8BEGDwwwCg4F8AQGDg8OBAAIDwwgAgwfCgLwBwMXAbAEHwHwAwkO",
        "CCAFDwoQAeAB8CsEDg8HcAsPCfAICg8GIA0PAyAEDwogBQ8KIAMPC+AMDwQQAR4BEAkP3g8FsAMPDSANDwIQAQ4PAiANDwIgAQ4PBMABgAIFAiAL",
        "Dw0CYAEC8AUEDwxgBA8M8AwHDw4CcAMfBvAIBx8GYAUfBPAIAh8B8AINDwXwAALwAAYPDTACAfAGAQsfBwAGAxAEDg8NBPAZAR8E8AkEDwyQAQsH",
        "8DIFHwRgAg4PBfAHAw8NIAYPCSAEDwogBQ8KIAMPC+AEDwwgCA8HEAn/AAXACg8GEAcPCRABFiAGDwpACA8LwA0ODRwLGhkIFwYFCw8OBAIR8AUE",
        "Dl0ffR9dDgXACw5NHw6dDg8OTQ4P8AIGHwZgBw8OA/AHAh8B8AINDwXgAv8DDfAOBx8IIAYfCwHwGwwPCPABEgFAAg8OgAIMHwPwAQ0O/QkeC/AD",
        "CA8OfQ4PDgLwBwpvARAEDwogBQ8KIAMPDPAADF8OEBFAAh8DMAECAcADbwEABwkHBgUDAQQCQAIPCwGwDf8GHh0cB8AE/woFwAv/DfADBh99Hw4C",
        "8AYD/wcG4AL/Aw7wDwQODwkABx8H8AkPDv0CDg8M8AEMnwFgBA4PDgPwAg3/DAvwBAyvDAHwBwQfOwkgBA8OLA0PDjwPDPAABg8OKwwHgAoPC/AG",
        "DA8NGwwJAAEOXw4MCQYDIALQAhESAxQVBhcLHxoLDB0OXwjAEUAEDwxgBA8MUBHAAgGgAQ4PB6ABAvAECa8NAvAGBP8HB+ABBAPyAAMF8BADDg8M",
        "HwbwCv8HAvAADJ8DQAEIHwwB8AMCAaAJDw0BoAEC8AQDHwVgEfAJDQ8EYAbPDfAAAQ4PArADHwPwBgcPCkACFgcICQsNTw4LCAUC8AkBDg8KMAUM",
        "DQEAARIEA/AEBQ8MYAQPDPASCg8N8BIBDg8LcAHwBwECAfADAQIB8DUELwbwCwQS8QMCAfAAAgFwEUAMDw4H8BEGHwXwEwkPDgHwEQgPCWARoBHw",
        "AQoPB7ALDwrwBwIfAbABAwYICw4/A/AICg8OAQACCA0fCwPwCgYPDWAFDw3wEQUfBfATBh8G8G4FDw4D8EQDCgLwEgMMCfAUAh8G8BEECwfwFwYL",
        "BrADDALwCAwKAvACAwgOBvAIAgsOCRABHQgC8AwECQhgBBnwEQQNCvAVCgYB8G8FAfCSAwHwmgEgAfA+EfD/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8OsBFAHwUwPwFhFwEfD/8CICA9AE8A8CHQLwCgUB8BECHwXwAQ0OHx4LAvAKAx0CoAIB",
        "8A0BCw8H8AUMCgcEAaAfAWAMDwTwAQYMCvAACgwG8AECBALwAhHwDAMJA+ADBLABwAgDsAUC8AQEAiAKBwGwAQiwBQcCkAILBbABCfACBwwIMAIL",
        "BbABCgHgAQdgCQ8MBwKAAQoPBPAAAmASMAEfAfAJBR8LBwPgBA0JsAEfBPAAAm8KwAcOCgUBcAIfAXABBgwPCfAMAw0fB/AEAk8NCQYDYA4PeQ4P",
        "A/ABBg8M8AANDwfwAQkPB1AJDQZQBA0/DQbgDA4fDQkgAQwfDQYBoAUeAZAFDYAKCwMFHwoCgAMPDQHwAw0OAwAHHw4IAYABDA8HkAENHwoDYAEM",
        "Hw0GgAEMDwjwAQcPCDALHw0GgAEMDwrgBw8NBUAMPwwHAkABDB8N8AANDAQwAR8CMB8BAAoODw4KAfACB08OCgYCgAEKLwawHwTwAAQJBgQDBAoP",
        "DbADDi8OCAJQAh9gAgpPA/AKCB8NA/AFAQUGDg8OPw4KBwMgDq8D8AEF/wQG8AEIDwdQCg8GUAdvBMACXwYQAgcLLw0GgAYfDgSAAR8FcAwPAwcM",
        "Hw4FYAIODw0C8AIHDw4CAAQJDh8NBWACDQ8OBZACCQ4vCQFAAQUKLwwDUAINHwbwAQYPCCABBgsvCwJQAgwPDgTgCi8MBCACHwsOLwwEEAINHwsC",
        "4AUvCwMgHwEwHxAOPwfwAw4PCwoOPw0GUAQOHw4IAbAfA/AGBQ8NwAIGCg4vCgIwAR9AAgovDgoGAfAJAwwfDAHwCQ0PAAEGDx4vBxAODwFgDA8D",
        "8AEFH/0AHwXwAQefBVAWAwEAAgwPCsACBQMCAQsPCEACBw4fCwFAAQkfDQKgCg8KcAwPAxAEDB8IQAINDw0C8AICDg8HMAEGDR8JQAUODw0D0AQL",
        "Hw4GYAEIDh8FMAQODw0DsAoCMAYPCFACCA4PDgUwBA4PDQLwAQ4PDh8KAhAfAgAECQ4PBwABDR8H8AINPwgBAB8BMB8AAQMBAAgPCfADDA8HEAIG",
        "Cg4PC0AILwkB0B8DcAEeHw0IYAUPDfABBQwfDgcgAR8wBy8MBfALAQlPCwLwCA0PEAMPCwACBgoGEA4PAWAMDwPwAQUPDPAADQ8F8AEHDw1cDg8F",
        "sAQPDvACCA8JYAEIHwwBIAMNHwoBsAMPDnAMDwMwCB8GIAINDw4C8AMKDwxwCB8KEAEJHwwB8AEDCx8JcAEKHwYAAQkfCwGwCQ8OBCAGDwcwASAC",
        "Cx8FEAcfCwHwAg4PBAgvAwAfAjAFBAALHwXwAwsPBgsfCQAODwEwH0AGDwnwAwsPB1AEBjAKHwwD8AAfA3ADXwVQBQ8N8AMECx8MAgABHxACDB8L",
        "BPALAQgODw4HAQYOHwjwBw0PEAMPC2AODwFgDA8D8AEFDwzwAA0PBfABBw8HUAoPBbABHwLwAQgPCYADDQ8MEAgfDgbgDQ8CEAMHBhAMDwNABh8D",
        "AAMODw0C8AMFHwOABR8HAAsfB/AFBx8KgAgfAwcfB9ADDA8OAxAGDwcgAw4FMAkfAwcfB/AEDg8DAAIKDwMAHwJQCB8F8AQLDwMABA0JAA4PATAf",
        "QAYPCfADCw8HkAELHwnwAh8DEAcCMAMEAhELDwhQBQ8N8AUEDQ8OBAEfAAMODw0E8A0FDw4IASABCB8MA/AFDQ8QAw8LQAEADg94Dg8D8AEFDwzw",
        "AA0PBfABBw8HUAoPBQARkAwPBPABCA8JkAIODwcACw8LAvAACg8GEAUPDBALDwNQCg8KAw4PDAHwAwIOHwiQBg8OAgMMA/AHBA4PCIALDwwACQPw",
        "AAEKDw4CAAYPBxADDg8KQAsPCwELA/AFDg8DIAUCAB8CQAIfB/AFCw8DIAMADg8BMB9ABg8J8AMLDweQCx8H8AMfAwAJDw4HcAgPCFAFDw3wBgEJ",
        "Dw4EDw4EDg8I8BAFAWADDA8OBfAEDg8QAw8NOQMPC78ICwjgBQ8M8AANDwXwAQcPB1AKDwUABw8KA3AKDwfwAQgPCUADBgUgBw8OAAEFEAUGBMAH",
        "DwkQBA8LEAsPA1ACHwIbAfAEDA8MHwOQDA8H8AsEHwRwAh8D8AQJDw0BBg8HAAQODwpQAh8D8AcODwNQHwJACw8M8AYLDwNADg8BMB9ABg8J8AML",
        "DweACR8G8AQfAwADCx8MA1AHDwhQBQ8NwAMRcAcPDi8OBXARA+ACEdABCh8H8AMfAQADTw4HDR8OBwFAAwkOHw3gBR/+AB8F8AEHDw1bDg8FAA0v",
        "CwVQCA8I8AEIDwlACA8MIAEODwMwDA8IwAQPCxAEDwsQCw8DAAUcIA0PBgEQBg0M8AAJDw4BCA8MQAoNBxAHDwwgBB0BsAJAIQcPDTAKDgcQDA8H",
        "EAIfA+ALDwkFDxcfCCAJDAYQDA8HEAEdA/ABDg8DUB8CMAIvCgHwBAsPA0AODwEwH0AGDwnwAwsPB3AFHwfwBR8DIAUNHwZABw8IUAUPDcD/DgHQ",
        "Cv8FCfABAR8BAAMPCyABEAMJDg8OBhACCh8OCQTwAAX/BAXwAQefBQABBAkvDQUwBg8K8AEIDwlABw8LMAwPBjALDwfAAg8NEAMPCxALDwMABA8N",
        "IAoPCCAFDwzgBx8DAAENDwcwCg8HEAMPDiADH7ADDQcwBQ8OAA0PBiAKDwYQCA8KEAEfAuABDA8IDw4PDgQwCg8GEAgPCiAfAvABDg8DUB8CMAkP",
        "Cw4PDQPwAwsPA0AODwEwH0AGDwnwAwsPB2ABDg8K8AYfAzABCh8JMAcPCFAFDw3ADx2cDR+sHQ8BkAMLBQEJDawObA0EEAEE8AIDDwtwAQcODwwI",
        "HwwF8AMFDwzwAA0PBfABBw8HUAoPBTABBw4fCwIQBQ8L8AEIDwlABg8KMAoPCDAKDwfQDw4QAw8LEAsPAwAEDwwgCA8JIAUPDOAFDwYgBB8CIAkP",
        "BhABHwEQAg8OsAUPDgIgBA8NAAYPDSAJDwYQBg8MIB8B8AACHh8LAkAJDwYQBg8LIB8C8AEODwNQHwIgAQ4PAgMNDw4E8AILDwNADg8BMB9ABg8J",
        "8AMLDwdgCg8MAfAGHwNQBg4PCwEQBw8IUAUPDfAKAR/wCQsfDgoEgAELDgJgAgcMHwKwAgkoCQ8NKAdQAQsfDgTwBQUPDPAADQ8F8AEHDwdQCg8F",
        "UAEILwgABA8N8AEIDwlABg8KMAkPCDAKDwfQDg8BAAMPCxALDwMAAw8MIAgPCiAEDwzwAAJACg8KIAkPBiAfAhACDw7ACw8KIAMPDBANDwQQCQ8F",
        "EAUPDCAfAfABBx8JYAkPBRAFDwwgDg8BsAIBIA4PAxABAgEAHwIgBA8LEAEKHwawAgEgCw8DEAECAP8ACfADCw8HUAQfA/AHHwNgAw4PCwEABw8I",
        "UAUPDfAKAR/wCQYKDi8MBVAEDQ8OBEAFCz8OCLADnwsEDgUgAw4PDg8I8AUFDwzwAA0PBfABBw8HUAoPBXACCw8LAAMPDvABCA8JQAYPCjAJDwgw",
        "Cg8H0A0PAgADDwsQCw8DAAMPDCAHDwogBA8L8AYDHwMQCQ8GIB8CEAIPDsACDg8CEAMPDBAJDwkQCQ8FEAQPDCAfAaAGDg08Hw08DQ4ECQ8FEAQP",
        "DCAODwGgAr8HAB8CIAkPBjAKHwKQA68LAQ1cH1wNCfADCw8HUAwPCfAIHwNwAg0PCgAHDwhQBQ8N8AEKix+rDAbgAwgOHw0GEAIKHwsCIAEHDS8L",
        "BgPQAg8MUAMPCwcfCAADHgQCDA8K8AQFDwzwAA0PBfABBw8HUAoPBZAGCAACH/ABCA8JQAYPCjAIDwkwCg8H0AwPAgADDwsQCw8DAAMPDCAHDwog",
        "BA8L8AcLDwoQCQ8GIA4PAhACDw7QCA8JEAMPDBAFDw4QCQ8FEAQPDCAfAaAG7wQJDwUQBA8MIA4PAaACDw4tHz0OBwAfAiANDwNACwWgAw8eHR8O",
        "DR4LcB/wCwsPB0AEDw4B8AgfA4ACDg8XDwhQBQ8N8AEN/wcH8AIFCx8NBAIeBiABCA4fDAYB8AECDwxQAw8LAAMNDwoeAyALDwrwAwYf/gAfBvAB",
        "Bw8NXA4PBcACH/ABCA8JQAYPCjAIDwkwCg8H0AwPAwADDwsQCw8DAAMPDCAHDwogBA8LwAIBcAMfAgAJDwYgDg8CEAIPDtACDw4QAw8MEAEfBAAJ",
        "DwUQBA8MIB8BoBFABg8HQAIBCQ8FEAQPDCAODwHwAQ4PA1AfAhABH0AR8AILDwOwH/AEAgFADA8HQAsPCJABAsAfA5AEHwsPCFAFDw3wAQwPBGAI",
        "DweQEfAEAwsfCgMBIAUOHwoD8AQCDwxQAw8LEAELDw4CMAELDwrwAgb/BAbwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB9AMDwMAAw8LEAsP",
        "AwADDwwgBw8KIAQPC8ALvwkACQ8GIA4PAhACDw7gDA8FAAMPDCAMDwgACQ8FEAQPDCAfAfACBg8HYAkPBRAEDwwgDg8B8AEODwNQ3wjwAgsPA1AB",
        "QB9AEbAC/w4CsB8DEAFwCC8IIBEABQ8N8AEMDwRgCA8H8BIFDQ8NBAABCh8JAvAGAg8OWQoPCyABDJ8E8AEh8AAh8AERcAFwAw4PAxABHwLwAAgP",
        "CUAGDwowCA8JMAoPB9ALDwQAAw8LEAsPAwADDwwgBw8KIAQPC8ALDo0ODQMACQ8GIA4PAhACDw7gBw8IAAMPDCAFBgEACQ8FEAQPDCAfAfACBg8H",
        "YAkPBRAEDwwgDg8B8AEODwNQHw2MDg8I8AILDwNAAt8HsAIfTi/+Ah8CsB8DEA3/AQsABQ8N8AEMDwRgCA8HcAEC8AMRMAEJHwkNDwwEUAHwAQOf",
        "DDACDg8JSAkG8DsCDg8LMB8C8AAIDwlABg8KMAkPCTAKDwfQCw8EAAMPCxALDwMAAw8MIAcPCiAEDwvwDAkPBiAODwIQAg8O4AIDEAMPDGAJDwUQ",
        "BA8NIB8BsAENPA0PDTwNAgAJDwUQBA8MIA4PAfABDg8DUB8CgAkPB/ACCw8DQAEfmw0PBsABUAsPB/ADAcAfAxAN/wELAAUPDfABDP8FC/ADBl8J",
        "BQ4fCANvCfACAYABQAcPCvAFAgHwCgECoAMOvQowAg0PCwEwHwLwAAgPCUAGDwowCQ8KMAoPB9AKDwQAAw8LEAsPAwADDwwgBw8KIAQPC/AFCQFA",
        "CQ8GIB8DEAIPDvADAw8MYAkPBRAFDw0gHwHAzwIACQ8FEAUPDSAODwHAERAODwMQERAfAoAJDwfQAQIQCw8DAAECEAEPDpAJDwbwBAsPB/ARHwMQ",
        "ApAHDwgwAQAFDw3wAQwPC2oNDwx6CwngBg0JAAQIRwUABQ8LAAEIRwgFAAgNB/ABATARAAYMCxACBTAR8AD/DgKQA88LIAMNDwsBQB8D8AAIDwlA",
        "Bg8KMAkMCTAKDwfQCg8EAAMPCxALDwMAAw8MIAgPCyAEDwvAAVAIDwtACQ8GEAEfBBACDw6wBw1MDQ8OTA0BCQ8FEAYPDiAfAcAPDiAGDwcgDA8C",
        "AAkPBRAFDw0gDg8BwAmPCRAfAoAJDwfQB38OIA8OkAkPBvAECw8HIAHwDR8DwAgPCFAFDw3wAQwPBGAIDwfwCQYPC5AEDwugCQ8H8AADXwoABw8L",
        "AANvBfAAH24vXh9+HwKQAQIBABEgDA8BEBEABA4PCgFQHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQCw8DAAMPDCAGCgggBA8LsAQLATADHwVACQ8G",
        "EAEZAxACDw6wCO8BCQ8FEAMWIB8BwA8OIAYPByAMDwIACQ8FEAUaIA4PAbAFCI0IEB8CgAkPB8AXHUwdIA8OkAkPBvAECw8HEAEODAXwCx8EwAgP",
        "CFAFDw3ABwEQDA8EYAgPB/AJBQ8LAAMINwgGAAQPCwABCEcIBQAJDwawBg4KAAEWJQYEAAYPCwABFjUGAgAJDgewAXAODwVQDQ8GcAHgBg4GEAcP",
        "BxAFDgQCDglwHwPwAAgPCUAGDwqgCg8H0AoPBAADDwsQCw8DAAMPDIAEDwuwDA8MARACDQ8JIAIBAAkPBnACDw6wEQAHDwcQCg8DMAEACQ8FcB8B",
        "wA8OIAYPByAMDwIACQ8FcA4PAaAIDwewH50ODwewBg8GsN8G8AQLDwcQCS8NBvAIAR8EwAgPCVAFDw2wBw8NAgAMDwtqDQ8MegsJ4AQPCwAGXwoA",
        "BA8LAAJvCQAJDwawBg8LEAFAAQAFDwsQAUARAAoPBvAEBA8OAVAGDw3wCAoPBRABDw0QCg8NEYAfA/AACA8JQAYPDqwODwfQCg8EAAMPCxALDwMA",
        "Aw8MgAQPDLADDQ8MEQwPDAEgHAEJDwZwAg8O4AcPBxAKDwNQCQ8FcB8BwA8OIAYPByAMDwIACQ8FcA4PAaAHHwSg3wewCA8OAqAfmw0PBvAECw8H",
        "IAQKLw0G8AYCHwUgAYAGCQZQBQ8NsAQODw4CC/8FC+AEDwsAEUABAAQPCxABUAEACQ8GsAUPCwADXwoABQ8LAANvBQAKDwbwBAgPCnANDwXwBgEO",
        "DwEgCw8EAAENDweQHwPwAAgPCUAH7wjQCg8EAAMPCxALDwMABM8MwAINDwwCHAEgCQ8OAQm/DuAHDwcQCg8DUAm/AcAfKwwPDSsODwIACb8CsAsP",
        "DaAfAoAJDwfADA8LoA8OkAkPBvAECw8HQAEGDR8MBPAEARUCEAUOBfABBQ8NwAMODw0MDwRgCA8HcAEC4AQPC5AEDwugCQ8GsAQPCwABFiUGBAAF",
        "DwsAARY1BgIACg8G8AQODwVwBw8L8AYGDwowBg8JEAUPDgGAHwPwAAgPCUARIAQPDlAh0AoPBAADDwsQCw8DAAQNLA0fXAvQAQ0PChEgBR8EAAkN",
        "LB8NTA3gBw8HEAoPA1AILA0PDlwCwM8CAAkNHA0PDkwNArABDg8GYAIBAB8CgAkPB8ACDg8FUAECEA8OkAkPBvAECw8HYAEHDh8JAfAHAQ0PC/AB",
        "BQ8N0AINLwRgCA8H8AkF/wwGsAQPC5AFDwugCg8G8AMGDw2AAh8C8AUGDQQwAw8NIAzPA/AACA8JoA0PBPAGCg8EAAMPCxALDwNQAQ4PA/AFAg4P",
        "ByADHwVgDA8G8AUHDwcQCg9NB0ADDw4B8AMPDiAGDwcgDA8CQAQPDvAEBp8HAB8CgAkPB9AGjw0AAQ8OkAkPBvAECw8HgAEKHw0E8AYJDw4C8AEF",
        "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",
        "DQ8M8AgODwkOHwoCAcAKDwfAAQk/CxEgCAfwDAMODw0LHwUAAfAAAeABCx8NDw0BcAUPDfAHAQsfDg8MAYANDwLwBgUfDAoPDgNAAgwtCwTwBg8N",
        "cAkPAxAODwFgBQ8LwAQPCHAMDnAIDwbwAwEHDh8MA0AGDw1QBw4fDAXwBQULBSAGDwwgBQ8M8AkMDwUGDh8GsAUPDvACBA8MAAEJDwMLDwYHDwyA",
        "Bw8J8AEfEgofBQIfkAUPDPACCw8GAAUNDwZQCy8E8AcODwMBCR8D0AoPB+AEDA8LAAINBAAGHw0FgAEF8AACDS8FAAEOCQHAAg0H8AAIHw4CAAJg",
        "BA8McAUC4AcODw0BkAwPAvAHAw0vBFAGXwXwBQ8NcAkPAxAODwFgBQ8LwAQPCHAMDnAIDwbwBQEILwcwBg8NMAIMHwwF8AcMDwggBg8MIAEODwbw",
        "CAwPBQABCQ8HsAIfAvABBA8MIAQCCw8GAg4PBnAHDwnwAR8CEAQNBQIfkAUPDPACCw8GEAEIBUAJDw4LDw4C8AYODwMQAw0C0AoPB/AABw8JAAoP",
        "DAABCC8JAWALDwfwAAEJDwsQCx8NBKACDQ8OAfAABQ8LAAQPCQFABA8LUAEKDwrwAAYPChANDGsODwxrDA3gAQoPCRALCAEQAwIBAAEJDwzwBQ8N",
        "cAkPAxAODwFgBQ8LwAQPCHAMDiACMAgPBjABAvABAgofCiAGDw0gAw4fB/AIAx8CIAYPDDAFDw4C8AcMDwUgFMAODwTwAQQPDEALDwYABg8OATAB",
        "EAcPCfABHwIgARIfkAUPDPACCw8GgAkPDgMBDQ8M8AYODwPwAwoPB/AABw8JAAIODwYQAgofDQJACh8H8AEFDwsQAQcOHwaAAw0PDQLwAQUPCwAL",
        "Hw4FMAQPC0AEDh8H8AAGDwoQ/wQO8AAHDwgABy8JAkABH/AFDw1wCQ8DEA4PAWAFDwvABA8Neh4QAs8K8AMFDg8MAQAGDwwQBR8MAvAJCg8KMAYP",
        "DEALDwnwBwwPBfACDA8G8AEEDwxACw8GEAwPCTANBwAHDwnwAR8CQAIfkAUPDPACCw8GcAcfBBADDg8H8AUODwPwAwoPB/AABw8JEAgPDDAFDg8O",
        "AyAJHwjwAgUPCzACCx8HYAQODwwB8AIFDwsQBQwfCCAEDwsgAQkfDALwAQYPChACAWAMDwJgAQLwAAcPCBAECi8HQAwPAjAEDQHAvwMQDg8BYAUP",
        "C8AErw4ABQINHBsNDw0bLAnwBAIMDwwBBQ8MAAUfB/AKAx8DMAYPDEAEHwLwBgwPBbABQAoPCPABBA8MQAsPBhAEDw4BEAQfAQcPCfABHwJAAh+Q",
        "BQ8M8AILDwZwAQoEMAYfAvAEDg8DQAECAaAKDwfwAAcPCRACHwIwAg0PDgMACB8I8AMFDwtQCR8FQAYfCgHwAwUPCzAGDg8LAQAEDwsQBg4PDgfw",
        "AwYPCqAMDwLwCQcPCDACCR8NBCAMDwMgBB8KwB97DQ8DEA4PAWAFDwzABA8IcAwOCg8EQAgPBvALAQoPCwUPCwQPDgTwCwwPCkAGDwxQDQ8K8AYM",
        "DwWwCQsDIAgPCvABBA8MQAsPBiALDwcQCg8KAAcPCfABHwJAAh+QBQ8M8AILDwbwAAsPC/AEDg8DQAfvB/AABw8JIAwPB0ABDA8OCR8I8AQFDwtg",
        "CQ8OAiAJHwjwBQUPC0ADDA8MAQQPCwMMHwoC8AQGDwowAgFADA8CQAEC8AIHDwhQAgofCQEACw8DEAQODw0CwA8NcAkPAxAOD34fDMAEDwhwDA4G",
        "Dw1ACA8G8A0LDw0PDR4D8AwFCwJABg8MUAYIAvAGDA8FoAEODwcgBw8L8AEEDwxACw8GIAUPDQACHwMABw8J8AEfAkACH5AFDwzwAgsPBvAAAh8G",
        "8AMODwNAB+8H8AAHDwkgBw8LUAEMLwjwBQUPC3AMDwoAAgwPDgTwBgUPC1ABCQ8MBA8OHwsD8AYGDwogAv8ACvACBw8IcAUODw0CDA8CAAUODwwB",
        "0A8NcAkPAxC/DcAEDwgGAVAMDgAKDwYwCA8G8AIRgAEMPwSQEcABAgGABg8MkAECAcACASAMDwUQAQIBUAcPDgEgBQ8NwAIBEAQPDBABAgELDwYw",
        "DQ8ECQ8LEAcPCbACASAfAhABAgECH5AFDwywAQ8OLR8OHQ4PCbAIDw4BwAIBIA4PAwABEgARsAoPB/AABw8JIAMPDWAJHw3wBgUPC3ADHwcODwsB",
        "8AcFDwtwCA8MHwsE8AgGDwogAgxaDg9aCwjwAgcPCBAaBDABCg8eDwEHHwrwAA8NBghQCQ8DEAGQAQLABA8KDwhQDA4AAg8OPA4PDTwNDgKgCf8M",
        "CcAD/woEsAK/BkABDg8IMAQPDbACrwMLDwYwCA8LDg8DEAcPCaACvwUCH5AFDw2wAb8JAAGQAQ4PCLACv+AKDwfwAAcPCTAfAUAJHw4PB/AFBQ8L",
        "gAsfDgbwCQUPCxARQAgfDGAR8AEGDwqgDA8C8AkHDwgABC8MBDAHLwkfBvABDw0MDwIQBRkNDwPwDAQPCAwOAQABDC8OEArfAqAJ/wwJwAP/CgSw",
        "Ag8OLR8OLQ4GQAcPDgEwAw8OsAIPDi0fLQ4DCw8GMAIvCiAHDwmgAg8OLR89DgUC3w3AAgEgCw8GICEfni8CoAIOPR89DuAKDwewAiAHDwowDQ8D",
        "IAELDw4EBg8OAvAEBQ8LAAECAUAFHwJwAQLwAAUPCxAD/wIE8AEGDwqgDA8C8AQRIAcPCRACCA0fDAMgBS8MA/ACDw0EDwcQTwPwDAQPCAUPBAAE",
        "DwsJHhAEDwogCA8GQAGwEaAGDw2wAQLAAQKQBg8MoBHwAgwPBYABDg8HQAIf8AEEDwxACw8GQAofAiAHDwnwAR8CQAPfDvACCw8GQAHfB/ACDg8D",
        "8AMKDwegAl8KMAsPBRADDQ8MAhALDwvwAAIgBQ8LAAP/BAygAQ8OHQ4PDBACH0wNDw5cHwSwAg8OHQ4PCiB7Dg9rDASwA18JQAUMHwcQAx8J8AQP",
        "DQAOCxAPCQAJDwMSwBKgBA8IAQ8IAAQPBAAMDiAODwEQCA8G8A8GDw1AAvARBg8M8A8MDwWACg8MUAEfAfAABA8MQAsPBkALDwwwBw8J8AEfAlAB",
        "MAkPCFAC8AILDwZQAgGgAvADDg8DQAIBsAoPB6ACDj0OCzAKDwcABR8JASACDg8E0AJfCwADH14fjg8MoAFfDRACDw5ABA8LUAwPA7ACXwsgDf8B",
        "BbADDk0KYAUNDwwCBh8I8AQPDQAJDxAPCAAJDwMI7wegBA8IAA0KAAQPBAAMDiAKDAIQCQ8H8AgDBEAHDw4wCQ8G8BAGDwzwDwwPBXAEHwRQAR8C",
        "8AAEDwxACw8GMAUvASAHDwnwAR8CoAkPCPAJCw8G0AYF8AcODwNA/wAH8AcIDwgQCQVQBw8L0AIOTQwQAWAKDweAAbABQAIQAg8OQAQPC1AMDwPA",
        "ATABBAAHBQMBUA0PAlARAwHwAwMJAzABCB8NDw4PDAPwAg8NAAcPAgAPCAAJDwMIDw49Dg8OTQ4HoAQPCAALDAAEDwQADA4QETADBAIwEfACCQ8J",
        "MAETMAYPDgHwAgQDoAYPDLAGBfABDA8FQAIBAAYOCHAfAvAABA8MQAsPBiABDQ8ODwUgBw8J8AEfAqAJDwjwCQsPBsACDg8E8AYODwNA/wAI8AcI",
        "DwiQAQ4PBPAPCA8I8A8CDw5ABA8LUAwPA/AEBC8MBwIwDg8DMAIHCw4PCPACAQwfDAUwBA4PDAIMDw4F8AEPDQAFDwQADwgACQ8DYAYPCPACBA8I",
        "AAkOAAQPBAAMDhANzwjwAQEODwVABg0FMAsPCfABAQ4PCQEQAQIBMAYPDEABAiAFDQ8MwBEQDA8FEBEEDgoQAgFwHwPAEQAEDwwQEQALDwYgCQ8L",
        "Bw8JIAcPCcAREB8CEBFgCQ8I8AUHDh0fDh0ODAAHAlAMDwxACQGwEhAODwMAAQIBAAJAAR8CQBLwBwcPCaAJDwvwDwYPCvAPAg8OQAQPC1AMDwPw",
        "BAMHCg4vCwQQFgIAAgcNPw0K8AMCBw0fDQUgDA8FEAgfB/AADw0ABA8FAA8IAAkPAwAUMAYPCPACBA8IAAkPAAQPBAAMDhAMDwyLDQ8I8AEHDw1Q",
        "Cw8HMAMfBPAABQ4fDgcAA/8AAQILLw4EsAmPCQQfBqAODwTACX8KAAsPBhAEDw4CBA8MIAcPCcAJjwtgCQ8I8AUHjwwFDw0CMAoPDgIwCw8IsAmP",
        "BGABHwLwDgb/AAPwDgYPCvAPAh9MDQ8OXB8E8AgECQ4fDAUQAwovDQkFAfAIBAsfCwMHDwswBh8J4A8NAAMPBQAPCAAJDwMGDwwwBg8I8AIEDwgA",
        "CA8ABA8EAAwOEAwPA4AHDwjwAAENDwdAAR8CQAkPDPACBQ0fDAYO3Q8ILw0GAbAECI0JAAgfApAODwSwBAh9CQALDwYAAg4PBhAfARAHDwmwBAiN",
        "C2AJDwjwBAcRcAEEDg8OAhAJDw4DIAELHwwBkAQJfQ4EIAgKAwABHwIAAwsF8AoG7wvwDwYPC3AB8AYD/wIE8AsECh8NCh8OCQTwDgQLLw0BQAYP",
        "CgHQDw0AAw8GAA8IAAkPAwEODwQgBg8I8AIFDwgACA8ABA8EAAwOEAsPA4AHDwfwAAcPDgFACA8LUAIfBfADBg4fB8ACDB8NBtAFDwawDA8KkA0P",
        "BKAFDwaQCw8GAAsPCiAMDwMQBw8JoAUPBvABCQ8IUAESkAYPCaADDQ8NEh4EIAEMHwmgBQ8GwAwPBgABHwIABQ8M8AMBCEAGDwqwAfAEBQYQAw8O",
        "TQ4fXQ4PDPACCAMQEVAEDwtgEfACCgWAAg0vCAHwCAaABQ0PDAJQA/AAHxsPDAsPDQsNDwQABw8KIAYPCPACBb8QCw8DgAcPB+ABDg8GQAEODwRg",
        "Cg8M8AQBCh8KAZAEDg8OB/AACh8DoAMfA4ANDwWgCh8DgAsPBgELDQEgCA8GEAcPCaAKHwPwAAmfCJAIHwSgAg0PDQEDBCABDB8GsAofA6ABHwIA",
        "AR8CEA0PBPACCA8LMAYPCvAQAQ4PBQAD/wIM8AEFDw4CgAQPC/AKBh8DAQwIASABCg8ODA8OBvAHBg8KgAELDw0D8AUCvwQAAR8tDg8OLQ4PCbAF",
        "GwoNDxsPCwoLDAEAC88H4AILDFAIDwxwBB8E8AUFDg8MAnAHHwsC8AEBDQ8MsArPBaABDQ8MgAsPBhACMAYPCRAHDwmgAQ0PDPAACZ8IoAsPDbAC",
        "Dg8KQAoPDgTAAQ0PDKAGDwwQAR8CEAYPC/ABBR8GMAYPCvAQCw8OARACASAFMAcPDTABAvAAAg4PCwABcAQPC4AB4AMODwoABh8NAwACDA8KAQAH",
        "Dg8J8AUDDg8KAAYODWwfDlwdDsABEAMPBgAPCRABIAu/CfAACA8BBA8EQAsPC4oNDwfwAQFQBQwEgA0PCvAGAg0PDgNAAQsfB/AEAg4PBWAREALP",
        "BrADDg8FQAECAQsPBmAEDwwQBw8JsAIODwVgAQJQCQ8IYBGgAQ4PB2ABAiAEHwYgBx8E4AIODwVQAQIQCg8HEAEfAhABDg8C4AIODwlABg8K8A8I",
        "HwRgBg8KMA0PBvAFDA8NAQAHD34fntABDQ8NARACCh8IDQ8IMAMNDwrwAwENDw0BAAb/BfAAAw8GAA8JUAcPBxAGDwgwAQLwAAgPAQQPBEALDwOA",
        "Bw8H0AgJCBcGFQMCAaAGBwHwBwELDw4DIAELDw4E8AYHnwcgCg8JgBHAB48ECw8GYAMPDRAHDwnAB58LUAkPCPAFBZ8MMAgPDgIABR8F8AEHnwAB",
        "HwEQAR8CIAkPCNACDg8MUAYPCvAOBh8HcA0PBzAGDw7wBAofAxAH/wQOwAEMDw4CQAUOHwZQAgwPCwHwAQwPDgIQETAGDwwgAQ4PBTABAvAAAw8G",
        "AA8JUAQPCxAGDwjwBggPAQQPBEALDwOABw8HwAKvDg0LCQcFAvAPAQsPDgIQCw8NAvAHAQ4fXg8HIAQPDvAJDR8+HwQLDwZgAQIgBw8JwAEOH14P",
        "C1AJDwjwBg0fXg8MQAwPCgMODwbwAgEOH04fAAcPCiABHwIgBA8NwAINDw0BUAcPDg0MGwoZCAYFAwLwAQUfCXAGDw4BQA0PBvACCR8FIBFgBA8L",
        "gAKwAQsPDgNgAg2/CPAACw8OA3ABDg8DMAUPDgLwAQIBEAMPBgAPCRABAhABDw4QBg8J8AEBAgEQCA8BBA8EAAECAQAMDwOABw8IwAU5GgsMDQ6P",
        "DQoGA/ALAQwPDQIJDw4C8AkHDw2wDQ8F8AgHDwxAAQALDwawBw8J0AcPDWABUAkPCPAGBQ8OYAFAAx8ODwjwBAcPDVABAAsPBCABHwIwDgwCsAoP",
        "DQJgCN8ODQoBsAIfCnABDg8HUAcPDfABBh8GwAQPDPAGBQ8OBIABCx+JAeAIHwSACQ8JUAoPCvABDs8CEB8BAAcPCfABBc8IAAzPCPAIAQIEBggK",
        "DA5PDgsE8AkBDQ8ODw4D8AsODwWgCQ8K8AgBHwNQC/8ACeAODwXACg8I8AcNDwbACR8K8AYODwVwBDABHwIwAtABCQJwMRITBQYHCQsNLwjQBguA",
        "CQ8MYAEfBfABCQfQBQ8N8AcGBKABDA8K8AgBCwSABA8OAVADHwTwAC18HQ8CEAYEEAgPCfABBQ4dbB0OCAALDZwdCPAQAgUIDB8M8AsDLwXwDAoP",
        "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",
        "Dg8BAAsPCwHQDP8MDqADLw4LBwUfUAIfAkAKDwcQCw8DgAE/DRsPCqADDw7wBgcODw0CAAgG8AED8AEDDw6QCF8C8AUGDwsgDg8ODAoIBgQCYAEO",
        "DwXgAw8MQAUPCwcPDQEgCg8FIAIODwPwAAQPDdAODwTwAQIPDjAFDwogAQsfBBADDwwgAg4PCsAVER8BAAIEBQIgBw8LMAEODwTwBAsPBkAEDwxQ",
        "CA8J8AIHDwcQCw8EQAIPDUAGDg8ODAbgDg8QCA8GYAkPCCAGDwnwAwwPAQADDwtwCQ8IAA0PAQcPC/AADA/OH64PDqAEDQ5vCgYDMAsPB0AJDwcQ",
        "BwKQAgkKCw1PDQkGAmADDw7wBwUPCwAEHwsC0AMPCPAAAg8OkBUDAgYfBPAFBg8LEAOfDQsIBgMACA8N8AADDwxABQ8LAg0PCiAKDwUgCg8L8AEE",
        "Dw3QDg8E8AEBHwEgBQ8KQAgPDgMABA8LIAoPDNAODwQADA8FEAsPByAHDwswBg8M8AULDwZAAg8OUAgPCfACBw8HEAsPBEACDw1ACk8F0A4PEAgP",
        "BmAEDwwgBg8JMAMFwAwPAQADDwuACw8DDQ8CDg0B8AAB0A4PAqAC4AIFCAtPDgoBAAUPDEAJDwjwAwEDCQ8eLwJQAw8O8AcFDwsAAgkfDgTADA8N",
        "AeACDw7gDg8F8AUGDwsQAQYODwsGCAoMDl8OHwXwAAMPDEAFDwsAAg0PBhAKDwUQBQ8OArAECgIQBA8N0A4PBBABBwXADg8CIAUPClAIDw4CBA8L",
        "EAQfAtANDwMACA8HEAoPBiAHDwswDA8G8AULDwZAAh8BQAgPCfACBw8HEAsPBEACDw1ABAIRCw8J0A4PEAgPBiAJBxABHwEQBg8JIAIeArAMDwEA",
        "Aw8LgAIOCwwPCQ8D8BAODwLwDgEfBAgMHwMAAR8CMAgPCPAFBg8KAAMHCgJQAw8O8AcFDwsgAwwfBqAIHwPwAAIPDuANDwXwBQYPCzAEDw4BQAMF",
        "CAsOHwzwAQMPDEAFDwsQAw8OAQAKDwUAAg4PBbABDQ8OCAEEDw3QDg8EAAcODw3ADQ8DIAUPCmAIDwwGDwoQCw8I4A0PAwAHDwkQCg8GIAcPCyAC",
        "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",
        "UAwPAfAGCTwODw0MHSIPDEAMDwIQBw8JwAIBEAgPBgABIAUOBQMPCxAGDwkGDwjwAAIBEAMPCwAREAEPDgEgGAEAAw8OAfADBQ8OAVAODwLwCQcP",
        "CRABH4AKDwcgBA8M8AAIDwkQBg8KUAEGDh8IEAMMHw0E8A4LDw0PDQHwDgEODwtgDQ8F8AkBAkAJDwygAgGQESABAnARQAoPBTABAvAHBh8HCQ8N",
        "AvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AANDwMAAw8MEAoPBiAHDwsgAfAGAQs6DA8MWg4PSgsC8AAMnwQOBh9NHwIQBg8KwI8EEAkPBgMPCxAG",
        "DwkDHwPgjwgQBg8KMA0PARAIDwnwBA0PBlAfA/AJAw8NEAIfgAkPCCAEDw3wAAQPDRAGDwtwAQkfDAofDgfwEAgfDgPwEAQLAWANDwXwCQUfTh8d",
        "fh8D8AcCMAILBAAKDwUBCQvwAAUNBHAJLw4DgAcMAcAJbwoCCx8NAwAHDwswAQwPC+ANDwMAAw8MEAoPBiAHDwsQCA4D8AUC/wYC8AAMDwRQDg8M",
        "Dw6PAxAFDwrADg9MDg8EEA4PAgMPCxAGDwkACA8L4A4PDDsNDwgQDA8EIAMPCyABDg8C8AMHDw1AAR8E8AoODwIAAx8CMAEgCA8JIAMPDfABDg8C",
        "AAgPDJAEDi8JAfARBh8E8BsNDwXwCQX/BQPwBgEPCSAGDwoACg8FAA4PA9ACDh8JAVABDB8GgAcfCMAJDwcgBQ8KEAMMDw4IDw4CQAENDwrQDQ8D",
        "AAMPDBAKDwYgBw8LAAINDw4D8AUBMAYPB1AMDwEwAfABCw8EUA4PAx8IYAEgBQ8LwA0PATAKDwQABA8MAAMPCxAGDwkAAQ4PBNANDwEwBw8HAAUP",
        "DDAJDwYwBw8K8AMBDg8FMAEVAvAKCg8HAAEVATAvDi8+Dw7wAQsPBgAFCQigAgwPDQHwCgIBUAQPDnABAvASDQ8F8AkDBxXkFQcC8AYHDw0gCw8G",
        "AAoPBQAIDwngBA0fDQJQAg4PCXAHHwrQCQ8HIAUPCjAILwVgAw4PCMANDwMAAw8MEAoPBiAHDwsQAgwPDQLwAxEwBg8HUAwPATAR8AALDwRQDg8B",
        "Bw8OAZAFDwvADQ8BMAoPAwAKDwcAAw8LEAYPCRAHDwvQDQ8BMAcPBwALDwQgAR4BMAEfAvADCA8M8BIGDwuAzwHwAAcPCvAAAQ0PCvAGEhAO/wQB",
        "8AEHEAMCoQ0PBiES8AEGBPAZAjANDwUQAR8BAAoPBQABHwHwAAgfDgRQBQZwCR8J4AkPByAFDwpABA4PB3AGDAPADQ8DAAQPDRAKDwYgBw8LIAEN",
        "DwzwAAQJBgn/BhgKA8ALDwRQDg8BAA0PCJAEDwzADQ8BMAoPAwIfAQADDwsQBg8JEAEODwPADQ8BMAcPBxADMAgPB1AKDwmwEUACHwTwARHQAg8O",
        "gAMBEAcPC0AC8AECDw7wAQMfBvAFDA4DAA4Pbh9+HwHwAAgPCgAN/wMH8AACDg8E8BcFDgUQBg8NIAYPCxAKDwUQCg8G8AEEDh8F0AofB/AACQ8H",
        "IAUPClADDg8G8AcNDwMABQ8NEAoPBiAHDwswAg4PCeAGDwoHSgwPDFoOD0oLBgwPBMALDwRQDg8BAAQPDgGABA8MwA0PATAKDwMIDwoQAw8LEAYP",
        "CSAJDwnADQ8BMAcPB2ABBQFQBA8JsAcvPi/uLwigERANDwRQAQIwBw8L8AQREA0PA0ABApAHDw4C8AMIHwQAAXAfAnAB8AAFHwgADf8DB/AACw8O",
        "AvAWAg4PCwABDQ8GIA0PBRAKDwUQBQ8L8AICDB8EoAELHwXwAQkPByAFDwpgBB8D8AYNDwMAAhYQCg8GIAcPC0AEHwXQBQ8KUAcPCFANDwJQDA8E",
        "wAsPBFAODwEQDM8MwA0PATAKDwMJDwMQAw8LEAYPCSADDw7ADQ8BMAcPBwAHDw4MCwkHBQJgAsAH/wwIoAfPCzAHDwvwBAbPoA0PC/ACBR8HoA4P",
        "A/AIAg4PCxACAaANDwUgEeAIHwXwFgEMDw0BAAgPDCAFDw0gCg8FEAEfAfACAQ0PDgKAAQwPDgTwAgkPByAFDwoAAgFABw8NYAECwA0PA1AKDwYg",
        "Bw8LUAkPDgHABQ8KUAIEA1AUAVAMDwTADA8EUA4PARAGH50ODMANDwEwCg8EAAIgBA8LEAYPCTAHAcANDwEwBw8IAAwObw4LCATwARIBUAwPCeAB",
        "EqAHDy4fXg8LMAcPC/AEBh8eHz4voAYfBPAABA4PCbAODwPwBwINDw0B4A0PBfADBh8HQAMRoAEDAvABCw8OAwADHwQgCw8HIAoPBSAMDwXwAwEN",
        "Dw1wAg0PDQLwAwkPByAFDwoAC/8BDsANDwNQCg8GIAcPC1ABDg8JwAb/DATADA9tHwEgDg8E8AgNDwEwCg8EQAQPDBAGDwrwAw4PTQ4PCDABAgQH",
        "CQw/DgoFAfAGBR8B8BEfAlABMAcPC/AEExACH0ABBgAUAmABDQ8K4AMODwvADg8E8AYCDQ8NAvAADQ8F8AIFHwlQDe8H8AAKHwQQAwwKMAEIASAK",
        "DwYgBQPwBQMfCFAEDg8LAfAECm8LAAsPDs0uwA2fBiAHDwtgBg8LwAYcmwwfDJscBcANnwIgCQ8K8AgOfwRABA8MEAYPCvADjwmgAwgMLwzwBgEO",
        "DwjwEQwPBqAHDwvwCR8DYAnPBMACDg8MAcAODwTwBgsPDQLwAQ0PBfABAh8KYA3vB/AABA0EQAGQCw8H8AsIDwlQCw8J8AYLDj0eDAAB8AEBwJ0O",
        "BiAJDw1wBPALCg8L8AsCAXACMAUfAfAHDh08HQVABQ8NEAcPC/ADAgFQEdACCQ4D8AcKDw7wEQkPC6AHDwzwCQwPB2AJvwvgCAwB0A4PBPAGAQoC",
        "8AIODwbwAgUKcAMRkBES8BMFBwPwCwEEYAEF8EADFfATAx4C8BoCDwoC8BYECQgQBQkH8B0B8AgGCgYB8BAHDw2gBgsK8AkJDwxgEZAB8BEfBfAb",
        "GQTw4AED8BwB8IoR8BgDBgTw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8PsB8FMB8JYH",
        "DAcC8AYDCA0E8A0FLQwJAvA4BKAB8AILCgcD8AUFBvACBMADCfAxCAcGBRQTAgHwABsB0AMcAQABwAcNHgwG8AABGQLwBAMZ0AUPCwYB4EHwCggC",
        "8BAFMAIDAgADAoAGDAnwDwMfkB8DsAEOLwsF8AIFDC8K8A0ITw0B8AMIDQ4PDgwFEAwH0AELBvAGAQoPBGAKDi8NBtAFPw4JA/AABAwfBOABCQ8D",
        "oAEODwlQCA4IsAUBsBKxAgMCoAKvDg0cCgkIBwUEAwEQCg8OA9ADHwACDgoCcAEFAAxPAvAAHwPwBAQPDsABDS8OCAGABAwOXw4NCgPQAVAIHwoC",
        "gAkOLw0JAaACDA4BIAcPCgMfDQJgBg8K8A8CH5AfArABBQkNLw0F0AUNLw4KB/ANAwIBAAMNDwfwAwxfBAgfDAOgAw0PDgLwBQINDw4CUA1f0AUI",
        "Cw4/DASwAwsvDATgAQ0PCzABYAQODwgwCi8DoA4PDAgDgAfvCaAEDFssHQ6fDg0PDgPgAg8OAAcvB1ABDA8EAgEAAQ0PBPAADg8E8QQFDw3QAQUJ",
        "Dh8OCAFgzwOwBw0CQAcNLwhgBm8KoAEODwYgBg8JBgoNDwdgBg8K8AYHCwNQAd8C8AADCQ4fDAKQAgsvDAXwFQYPDPADBQMBEAoPCgAHDh8EgAQO",
        "HwjAAgQDYAINDwtAAQUCAQACHwLwAQIHDC8KAXACCi8NBdABCgIAAx8EIA2vBRAGHw0PB5ADTw4KBQEwBQjvCfAIAw8MAQIDBAYHCAsfDQLwAAIP",
        "DhACCR8KMAENDw4EMAwPBfAADv8IDfABAQYNHw0EQAIfBgIgEQMHDg8JoAMfDQJQBAwfDAJACA8KAQABBx8BoAkPCiAFDwkQBg8IYAUPCfAGDR8I",
        "ATABH50fAfACAQcOHwZwBA4fCwTwAwHwAwIfIAEC8AMEDw0QAgwPDgRgAg4PDQPQBw8LcAMfBZAODwLwBAIIHw4EQAIJLw0G8AAJDwwQCA8KIA0P",
        "Kw8NKwoPDhEODwUCDwugAQMFCQw/CwYRDw4CMAIfAUAR8AgDDwxQAw0PDALwAQIPDjAEDQ8KEAQODwwCQAwPBfAADv8IDfAEBy8HMAMfgAkPDLAI",
        "Hw0BYAYODw4FMAkPBzAODwOgAw8OIAQPCBAGDwhgBQ8J8AYMLw0FMB8BgB8B8AQCCh8IUAYfDgbwBQ3/CwHwAgIfMAoPDgNAAQ0PDAHgBw8LUB8C",
        "CA8MkA4PAvAGAgwPDgMQAwovDAXwAgENDwUAAg8OARANDxACDwkgAQwPCgkPChAODfAAAQ4PDi8MDwpAAh8B8A8DDwxQBw4J8AMCDw5AAQ0PBgcf",
        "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",
        "MAYfAVAFCQLwBAUPDHABCgxQDQ8D8AYMDwZwBh8O8AUFnwEQCQ8IcA4PArADCA0fDgcQCw08HzwdEAQLLwwF8AELDwQADA8YCQ8MGAcABQ8KAAUP",
        "CuAfIA4PAhAHDwZQAh8B8AEDLw4KBGAFDw3wCQwPCQEPDiALDwEQBg8GIA8NMAwPBfAADg8DIAEODwQwBQ8LUAUPDfACCg8JUAoPCGAKDwnwBggf",
        "ByAHDwsgBg8JMAwPBtACDwsQBA8IEAYPCAACHy0ODw4tHgbwAAQPDjABCA7fAsABFgGABR+QARYB8AACHwFAAQcODwwCQA0PBOABCgMgAR8CAAIB",
        "QAQfCkABAgPABQ8OWx8BEAi/AuADCh8NBQ2/DgEKHw4IAvADCg8FAAwPEAIPCTAHDwcAAQ8O4A4PIA4PAhAHDwZQAh8B8AECBgkNLw0HATACBQTw",
        "CQYfBg8OIAsPARAGDwYgDw0wDA8F8AAODwMwCA8JMAUPC1AFDw3wAgoPCVAIDwlgCg8J8AUFLwwgBw8LIAQPDDAMDwbQAg8OGwwPDRsNDwgQCr8G",
        "8AAEDw5QAgsfCHAR0AEfAYAEDw6QAh8B8AEODwMwBw4PDgZgDA8F4AsfCgIABg8NEP8DAbAFDwtQHwEQCA8OfB8C8AEDCh8MAaAFDg8OCAHwAAg8",
        "Dg8FAAwPEAIPCTAJDwUQDA8E0A4PIA4PAhAHDwZQAh8B8AUCBwwfDgkHCVoJCAcD8AQFLw4gCw8BEAYPBiAPDTAMDwXwAA4PAzADDw4wBQ8LUAUP",
        "DfACCg8JUAgPCmAKDwnwBAMODwofARAHDwsgAw8NMAwPBtACrwgQBg8JEAUPCTAR8AAEDw5wBg4PDALwBx8BgAUPDpACH8ADCwEQDA8GMAUNBwFw",
        "Cw8G4AIIDg8OBwwPBhAPHTwNHw1MHQ8BsAUPC1AfARAHDwlwDg8C8AIBDR8NA4AILw4F8AEJXwUADA8QAg8JEAIACw8DEAgPCNAODyAODwIQBw8G",
        "UAIfAfAIAggOzwkwAuAGHw4gCw8KGQsPDCkPDTAMDwXwAA4PA0AODwMgBQ8LUAUPDfACCg8JUAcPC2AKDwnwAwENDwoADg8FEAcPCyADDw4wDA8G",
        "0AIPDBAEDwgQBg8IEAEPDhAGDwrwBgQPDoACDA8NAvAGHwGAAhaQAh+wAQ4PDQIACQ8N+wAODwbwAQEJLw4BkB8CQAHgBQ8LUB8BEAcPCXAODwLw",
        "AQINDwsJDw4EYAkPDhUODwfwAAgPBRAJDwUADI8ADA8BEAYPDNAODyAODwIQBw8GUAIfAfADAQsHMAU/CQEQEQIGHwIQAQ0K4AgPDgEQC68NMAwP",
        "BfAADg8DQAwPBSAFDwtQBQ8N8AIKDwlQBw8LYAoPCfACAQwPDAEACw8IEAcPCyADDw4wDA8G0AIPDBAEDwgQBg8IIA0LAQAHDwvwAREgBA8OoAkP",
        "DgNwAbAfAfAGAh/AAw0PDQEI/wQI8AMEHw4EkB8CMAkNAdAFDwtQHwEQBw8JcA4PAvAABA0PCxAGHwVACQ8OAxADDg8H4AgPBRAJDwUACXoLAA0P",
        "ARACBwHQDg8gDg8CEAcPBlACHwHwAwUfBSAFDwoFDQ8OB0AJDwYQCQ8NAeAMDwoQCw8BEAYPBiAPDTAMDwXwAA4PA0AJDwcgBQ8LUAUPDfACCg8J",
        "UAcPC2AKDwnwAQEMDw0BEAcPCxAHDwsgAw8OMAwPBtACDwwQBA8IEAYPCAADQAYLCfABBm8Qni9uDwuw/wzQAg0PCxHwAhHwAwgPDh8GgB8CIAkf",
        "BdAFDwtQHwEQBw8JcA4PAuAHHwkwBR8DIAgvCSADHgHQCA8FEAkPBbAOD/AEDg8gDg8CEAcPBlACHwHwBAUPDgIQBQ8KEAYODwwDIAYOBQAGHwPw",
        "AAIfBAALDwEQBg8GIA8NAw4dHw4NDgvA/wkO8AIJDwlQBw8LYAoPCfABCw8OAyAEDw0QBw8LIAMPDjAMDwbAAQMPDBAEDwgQBg8IAw8KAfAHBm8B",
        "AA7/BAugAf8MAdACDQ8I8BcGHwMHHwdwHwMAAQsfBeAGnwEQB78D4AIMBlAHDw0BAAQPDQMMDwogAwHgCA8FEAkPBbAPDkABA8AODyAODwIQBw8G",
        "UAIfAfAFBw8LEAUPCiABCh8HEBEABB8F8AIIDw0ACw8BEAYPBiAPDQN/C7AB/wrwAgkPCVAHDwtgCg8J8AEKDgMwAh8QBw8LIAMfMAwPBrACDAsP",
        "DhwNDw4cDQ8ICR8NAhAELw4LAsARMAECEAJgDg8CAAcPDgIwAQKwAfAKAvAAAh/8BQ0OA9AIHwYQBh8FUAEfAwENDw4E8AAGDXwNAhAIDp0OBPAB",
        "CA1cHwgBDQ4DAAEMDwvwAwkPBRAK/wcBsA4PIA4PAhAHDwZQAh8B8AICBQQADA8FAAUPCjACBQ4PCgEQBA4PBwMGBLACIAEOBwENrw4AAVARwAIB",
        "UAYPCiAFDwtgAQLwAgkPCVAHDwxgCg8J8AICUB8CAAcPCyADHzAMDwawBc8JAAUNDw0BAAcMCw0fCvAPDg8CEAoPDPAJAgMCYAES8AkH/wgD0AUO",
        "BzAJCGABGQMACAwC8C4Jfw0CCQ8HIAENCQHwAgkPBhAJHKsMHysNHA4BsB8tHy0ODwdQAh8B8AIGDwsABA8MAAUPCiAKDgMCDA8NAwAMDwcACA8I",
        "sAwJIBEMDw05DA8MKQrwDwYPCiAFDwvwCwkPCVAHDwxgCg8J8AkODwQABw8LIAMfMAwPBsAGDw4CIAYPCxAREAINDwtAAw8O8A8ODwIgDA8I8AgJ",
        "DwlgBQ8N8AoNDwfwBAIB4AIwAhZgAhTwDQQbYAQb8AkREAECAQARAAEIAAQJBwAB8AQEBgPwAAIPDRACDQrQAb8IUAIfAfACBQ8LEAgCAAYPCwAB",
        "Cw8MAhAKDw4EAQUQCA8IoAUfCjAGHwQgAh4C8BIFDwsgBQ8L8AsJDwlQCA8MYAoPCfAJDA8GAAcPCyAEHwEgDA8G0AkPCjAMDwRQAQ4PBUANDwPw",
        "Dg4PAiADHwPwBwgPCWAEDwzwCgcPCwQKCGADCgnwDQMPDmAGDwvwDQQPDmAEDw7wDQgPCmAGDwvwDQIYgAIPDgAFDg8F4BEgDg8CIDEwAh8BMBGw",
        "BQ8LQAQIBgIODwkBMBkBMAgPB7AFHwkwBg8OAiAFDwvwEgUPCyAFDwvwCwkPCVAGCglgCg8J8AACAWALDwcABw8LIAIWASAMDwbgDQ8EIAQPDGAG",
        "DwxACg8F8AQJBnAODwIwBw8M4AIBUAgPCWAEDwxgAQLwAQEDAAUPDGAEDw3wBQIBUAMPDmAFDwtgAQKwAgFQBA8NYAMPDWABArADAVAHDwlgBg8L",
        "UBED8AQDDw5gBQ8OFwEdA/AFDg8CQAbfDbAFDwuABQTACA8IwAQfBjAIDwwwCw8G8AcCAXAFDwsgBQ8LgAEC8AAJDwnwAAoPCfAAC58JAAcPC5AM",
        "DwbgBA8NMAwPBWAODwMwCA8H8AMHHwQADA49Hy0ODwULDwjAA/8NDrADAVAEDwxgAw8NYAEDAaD/DQ6w/w6w/w0OsAIBUAIPDWAEDwwgASABAvAC",
        "Dg8CQAbfDbAG/wwI0AUfBDALDw0sDQ8OAhAePQ4PBpAC/w4B4AkPCfAACg8J8AALnwsABw8LkAwPBvAACw88DQ8NAVALDwYwBw8J8AIHHwsBAAy/",
        "BQMfA7ADDx5NDg8ObQ4fTR4PDrD/DgOgH24ffh9uDw6wHm0ffR9tDg+wDy08Dg8ObA0PDkwtDrD/DvACDg8CQAECAaABArAGDw6tHw6tDgngCA8O",
        "ASACDl8NARAObwaQAv8OAeAJ/wQJ8AACEVAhAAffBvAABG8LEAYNLA4PDjwNDwrwAQkfCwEQAUAODwIgARAIDwzAAWAIDwlgBA8McAGwDg1cDQ8O",
        "bA0fbA0OA6ABYAIPDmAFDwtwAfAEBA8NYAMPDfANBw8JYAYPC/AFDx1MDR9sDR9cHQ7wAg4PA/AeBQ8OAfANDA8KMAcPDDABIAIBQBGgAgHwCgEC",
        "8AAK/wQK8A0I3wfwAQwPBGAGzwzgAQsfCgGADg8CUAEODwbwBAgPCWAFDw3wDQQPDGADDw3wDQMPDmAGDwvwDQUPDmAEDw7wDQgPCWAGDwvwDQMP",
        "DWAEDwzwCgEfBPAdAQ0PB/AOBA8NASABHwTwOQIh0CEC8A0BAhFwEQIB8AEHDwpgAQKgEeABDA8IoA4PA2AIBvAFCA0JYAUNDPANBQ8NYAQPDvAN",
        "AxtgBQsJ8A0FHGAEHPANBwsIYAYLCfANBA4NYAUODPAKARYC8B0DDQzwEAYBQAYE8I4DDgrwFgEEoAEfBPD/8CsB8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CIARJgAgQDgAIEA/D/8H4h8C0EBwTwGgIfA0AGCgaABgoG8AEFDw4QAgQg",
        "BQ8MgAcPC/AHCw4PDgsE8CMCGfAPAQPwBwEKBgLwBgMHCwHwCggLDA0ODw4NCAHwFwQaAfABAgGQAfAAArAC8AIDF/AEAQSAEvAODAoD8AIKDwnw",
        "BgQaAfATCA8JIAIOHw0HUAwOHw4NCPAFHwJACA8JgAkPCPABBA8MAAQODCAEH4wNDwnQAw0HUA4/DgGAAgsB8BQDCi8C8AoCIAoPBVACCw4FsAYv",
        "DQgC8AACCA0vBvAKDn8J8BcEHwHwAAEMByALDg8OCwEADQbQBg8DkAYOARAEDg8ODASABh/wAwINCxACDh8NBQMNB0AHDA4/Dg0LBsAHLwsD8AAJ",
        "DwjwBgUfAWAHDA5PDg0LBvAABw8IIAUOHR8BMAIvDi8D8AQODwFAB88H8AEDDwwAAh8EEAPPCcABDR8NBDADEQMfA3AFDg8KwAsJBQLwAAEHDS8N",
        "BwHACwgDgAgPAgABDB8HMAEMHw4BoAcLDj8JAbABCU8MCPAJAQkHBAIBAAEJDw4B8BYEH/ABCQ8OAQABTwcIHwoBkAEKHwyAAh8GEAc/DYAFDw7w",
        "AwQfAgAFPw0HDw0wBK8HwAMIDh8JAdAIDwfwBgQfAVAFvwngBw8IYA0PAjABAwEgDQ8F8AQODwFABw8OjA4PB/ABAw8MEAsPChADDwyABw8J0AII",
        "Dh8JAVAODwNQAQofDgWwAT8OCgYCgAIHDD8LBeABLw0HAlALDwsgCB8IIAgPDg0PBNADCA0fDgiAAQcOHw0IA/AUAR8E8BYDH/ABAx8GAAEDAQAI",
        "DwoBCR8LAYALHwsCkAkPDBASAAIfgAQPDfAEDQ8HABIAAR8BDg8EIAcPCwJAAggPDuABCB8NAsAHDwfwBgQfYAgPDQMBMAEDCR8B0AcPCGAMDwKQ",
        "DA8F0ARADg8BQAYPCYAJDwfwAQMPCxAFDw4QAw8MgAcPCfAAAgofDAFADg8DQAcOHwoBwAIJCw1PDQkEIAUKDT8MBwLwAQILDj8MBjACDg8EIAYf",
        "BgACHwQGDwjwAQYOHwsBUAIMHwwE8BgMDwfwAAEC8AQDH/ACCg8LQAUPChAEHwtwCh8HsAIfAkAfgAQPDfAEBw8LQA4PAAkPCCAHDwdwDQ8D8AAC",
        "DA8OAyAHfA0PDTwNA/AABA8OYAgPCYANDwXQBw8IYAwPAiARQAwPBcAEDwgwDg8BQAYPCYAJDwfAByADDwsgDg8EAAMPDIAHDwnwAgUODw0BMA4P",
        "AyAFDR8NBPADAQQICw4vARAILwsHAvAHAwcMLw4IAhAIDwswBR8FCA8KAAMPCvACAQcfDQEwAg0PDgbwGgkPCfAABQ8ODAoIBwUDAbADH/ACBR9A",
        "BQ8KIAQfCFAJHwbQDA8HQB+ABA8N8AQDDw5ADg8ABQ8LIAcPB3AJDwbwAgoPDgIQAf8AA/AABA8OYAgPCYAKDwfQBw8Naw4PAhACHwIwDA8FwAYf",
        "BSAODwFABg8JgAkPB7AHDwYQAw8LIAoPBwADDwyABw8J8AMDDQ8MASAODwMQBx8OB/AKBAkNAhABCAQB8A0CBw0vAQABHwIwCA8eDwIAAQ8M8AQE",
        "Dg8MIAMODwwC8BsGDwzwAAafDQsKCAYFAwEgAx/wAgEfAzAFDwowBR8DMAUfBuAHDwpAH4AEDw3wBQ4PAjAODwABHyAHDwdwCA8IoAJAAg0fDQEQ",
        "Cg8HQAcPBzAB8AEEDw5gCA8JgAgPCtAHrwIQAR8BMAwPBdAIDw4BEA4PAUAGDwmACQ8HsAcPDgEAAw8LIAYPCgADDwyABw8J8AQDHgQgDg8DEAEM",
        "CAEwAfAWBQwB8AcECw8BEAoPB0ALHwsgDwjwBQMODwgAAQ0PCgHwHAQPDvAAAgMEBQYICs8NGx8FAwHwAAwPBjAFDwpACQ8LIAEODwnwAAQPDUAf",
        "gAQPDfAFDA8EMA4PEA0PAxAHDwdwBggCkAENDAMQBA4PBwoPCxAEDw5ABw8H8AYEDw5gCA8JgAYPDNAHDwhgDA8CIB9ADA8F4AoPChAODwEAAQ0E",
        "AAYPDowODwfACw8IAAMPCyADDwwAA88J8AUDATAODwOQCwnwEwILHwrwCQMgBg8KQAEODwcgBPAHBh8CCA8L8BADBLMFHwHwBQIfAQIDBQcJCgwO",
        "rw4MwAoPCDAFDwpAAQ4PBRAJDw0B8AABH0AfgAQPDfAFCQ8GMA4PEAsPBRAHDwcQCBwKAtADDQ8OBQMPDgUAAQ0PBxAODwUwBw8H8AYEDw4wARAI",
        "DwmABQwF0AcPCGAMDwIgH0AMDwXgAQ4PAwAODwEACA8MAAbPB8ACDg8BAw8LMB8ABCwbHzscCdAIDx4NDAsKGQgHBg4PBgIBYAgfA7ADBAHwAQEI",
        "LwoC8A0CDw1QDg8N8AwMDwwPDgHwEAP/AALwBQIfAYACBAUJHwwOLwzACA8KMAUPClAHDwsAAh8D8AIODwIwHwABAgFABA8NUAECAbAIDwcwDg8Q",
        "CQ8HEAcPBxAOLwzwAAgfBQYCIAQfAgAJCgMwBw8H8AECMAQPDiAFDwsECA8JgAHwAAcPCGAMDwIgH0AMDwXwAAUPCwANDwECHwIABg8JgAkPB9AI",
        "DwcCDwsQCAENDwJQHvAFCf8CDg0MCgkIHwfACR8MCgcEApACCQ4fDATwAQENCQYDkB9AAi8G4AMPHn0OLw6NHg8DsBFgDA8OvQ4E8AUCHwGwAx8Q",
        "AQIVwAYPDDAFDwpQAR8BCA8J8AMNDwMwHwAK/wIHsAYPCTAODxAHDwgQBw8HEAMBAg4PAvAABR8FQAsPCgABUAcPBxARsAIOCSAEDw4gCy8ODwnw",
        "CgevAiAfQAwPBfABCw8DDQ8BCw8HEAYPCYAJDwfQAQ4NAg8LAAQPDAsPA1Ae8AYCBAgNHwwHEwQFBgcICQoMDV8J0A1vDgwHUAcvDAXwAwVPDAoH",
        "BAEwDQ8CMAUPCw8M4AP/DAOwBw8KA0AGDw3wEwIfAbADH/ADBQ8NMAUPCmALDwYODwLwAwsPBDAfAAr/AgewBQ8KMA4PEAYPCRAHDwdACg8E8AEF",
        "H0sMHwjfsAkfCwEAAw8OMAMJLw0D8AkHDw1rDg8CIB9ADA8F8AEDDwkNDwYPDCAGDwmACQ8H4AgPBQ8LAA0PBQkPBAAcKx9LDATwAwIIDg8OBwGA",
        "AgcfCuABCg8MBQgKDR8NAAULAxACDgoEYAIKBKAFDg8NCw4/CzAMDwMwCA8GDA8E0AECAZALDwegAQIBoAEOLwwFIAEODwXwEgIfAbADH/ADBB8+",
        "HwpgBw8ODwvwBAoPDj0fgAQPDfAFBA8OPR8QBQ8KEAcPB0AIDwbwAgd/CwQMWw0PDSsMwAcfDAEDDw5QAQsvCQHwBwcPCGAMDwIgH0AMDwXwAgoO",
        "DQ8eAiAGDwmACQ8H4AIPCQ8KCA8KAAgPBgAOvwTwBQEHDg8OCAFgBB8K8AIMDwYgAQUHAQ0fCwIAAWACCR8MsAIODwUAAQQHCgkREAsPBAABAgAL",
        "DwMFDwrwCwkPCvAKAQcNLwwFAAEKDwvwEgIfAbADH/ADA38KYAQvBPAECn+ABA8N8AUDfxAEDwsQBw8HQAcPB/ADCQ8KMAGACA8H8AIEDg8LAw8O",
        "YAgPDR8OB/AGBw8IYAwPAiAfQAwPBfACAz8FMAbPB/AACw0PDQ8NAQAHDwcAATAeMAkPBPABAQkHBgUUCR8OB0AFHwrwAwIODwNQAgkvCGAHDh8O",
        "CAGwBA8OA0AHfw0ADQ8BAB4B8AoIDQrwDQQKLw4/3g8G8AIC/wLwAwIfMAUPCgADATABLwFAAROwCQ8HMB+ABA8N8AUDDwwwDg8QBA8LEAcPB0AG",
        "DwjwAwEODwTACQ8I8AMCDQ8LDw5gCA8JAgofDAPwBAcPDWsODwIQAR8BMAwPBvADDB8IQAYPDowODwfwAAYvDgMQBg8IUB4wCQ8E8AEErw0EIAUP",
        "CfAFBQ8NAWACCh8MAiACDB8OBwHgBg8NATAGDQwLDg8NLAEfEAkPBcAHCQj3CBgG8AECCA7/BAbwAgIf3h/wAwEfASAFDwoADf8BCLAIDwgwH4AE",
        "Dw3wBQIPDTAODxADDwwQCA8HQAYPCcABAgEwBwgB0AEwARLQAg4fDmAIDwkQBA0fCQHwAgivAxACHgIwDQ8G0BEgBh8BEAECAQYPCYAJDwfwAAEv",
        "BCAFDwlQHjAJDwQR4AMJDg8OBwYXCAkLHwoBEAPwBwkPCoAEDQ8OBAAEDh8HAfACCQ8LcAsPBCACDw4QBA8KwAr/DAnwBAYNHwsCwAIB8AICHwGw",
        "Ax/wAwEfASAFDwoADQ9OH34PCLAIDwgwH4AEDw1gAcACDw0wDg8QAw8MEAiPCsAD/w4I4AUfDmAIDwkgAQkfDQPwARGAEZALDAbQCr8EBg8JgAkP",
        "B8ACIAsPCxARBP8CC7AMDQQQAQgPDgZABQ4PDgVAAx3wAQENDwaAAQofCh8MAvAFDA8IYAsPBCADDw0gDg8BsAcJGIcJDw6XGAkG8AYHDh8H8BAC",
        "HwGwAx/wBB8CIAUPCnALDwdwAbAIDwkwHxAMbh9eDwnAAg8OMA4PEAIPDRAHjAnAAw0cGw4PDCsfKwwPDisMDw4bHA0I8AAIHwNQCA8JQAUOHwbw",
        "KAkdLB8NHB0EBg8JgAkPB7ACnwsEDw5bHzsODxwKsA4PBDAEDg8KATABCh8KMAMPDsAKCQcFBAYPDgKQCC8J8AIZBwUEBR8EUAsPBCAFDwsgCw8G",
        "8AkEDw3wFQEJHw0D8A4CHwGwAx/wBB8CIAUPCnAJDwnwBQcPCTAfEAz/AAnAAQ8OMA4PEAIPDfAQCg8DIB4gAg8LIAQPCvAHCg8MUAgPCVACDR8D",
        "wBIB8AkBAvACDg8BQAcPCYAJDwewAg49Hy0LAw8LUB4wCQ8E0A0PBEACDQ8MAkAHDgUwAw8OsAF/C5AFLwXwAQF/DQFACw8EIAUPCiAICwTwCQQP",
        "DfAKArADDB8HoALwAQIfAbADH/AEDg8CIAUPCnAIDwrwBQcPCTAfEAMBQAQPDVASwAEPDjAODxACDw3wEAoPAyAeIAIPCyAEDwrwBwEODwdACQ8J",
        "YAEMBdAI/wwL8AIODwFAB88H8AEDDwswAw8MUB4wCQ8E0A0PBFACDQ8NAkABQAMPDrABCg8OBwgJCw4PBRAHBDADHwkfBPABBx8XCAkNDwpADQ8F",
        "IAYPCfAFEXAEDw2AEeAvvi+OL/ABAh8BsAMf8AQODz4fCnAIDwrwBQcPCTAfgAQPDfAFAR89HxACDw3wEAoPAyAeIAIPCyAEDwrwCAYPDgEwCQ8K",
        "8AgIDWwfDUwNH3wNCvACHwFABy1sLQjQAQYBAw8LAAUCAAMPDAACASAeMAkPBNANDwRgAQoGAaADDw7QDA8EIAYPDgEFDw4EEAEODwgABw8OAvAB",
        "Cg8KIAIfBTACAwEgBw8J8AUK/wYJ4P8O8AEC/wLwBA5vCnAHDwvwBQd/MAELBhAEDw0QAwkC8AABfwAJBR/NDg8GsAECAQAKDwMgHiACDwsgBA8K",
        "EAED8AUNDwcwCw8L8BAIDwtgCw8J8AUGBSABHwIFAaAD8AQEDwgDDwsEDwcAAg8MAAu/BNAN/woO0AMPDDANDwoACR8EAAkPCiAKDwvwAQIODwQg",
        "CA8OAgFwBw8IQBHQCh1sDR98HQngAgGQBw8JEAEKHwVQAQLwAQIf3h/wBA4PAyAFDwoQAUAHDwtQEcAGDw48HzAGDw0QBA8NEAoPC/AAAQ8OMA4P",
        "B/8DBrAD/wsB8AQGBEABAhES8AUCCEAFDw4DYAENDwYAAwcB4AUfAxABFAIPDgEAAQkHQAIPDPADCA8FAw8LAA4MAAIPDAAJCyofSgsE0L0ODw69",
        "DuALDwYgBQ4HEAgPDgYPDgEgAQ0PB/ABBg8NIAENBwQPjg9eDwXwCAQPDfAWBw8JMAcfBvAIAh8BsAMf8AQNDwMgBQ8KEA4fLi9OHwfABg8JMB8w",
        "Cw8GEAQPDRABDg8G4AEPDjAODwELDw4CQAMPDgIwAQIBsAMNHA4PDCsfKwwPDisMDw4sDQHwBAgOCmAFDw7wBAENDwowBwwGDgoAAQoLIAUOCQEN",
        "DwbwAAoPDgEwBg8KEAUfAzAIDwjwAwsPAQMPCwAJDxIPDVAPDvARBg8L8AwEDw0wATAJLwdABB8C8AEMDwdAA/8CBfAIBA8N8BYHDwlABR8I8AcC",
        "HwGwAx/wBA0PAyAFDwoQDu8HwAYPCTAfIAMPDgEQBA8NIAUPDgHQAR8wDg8QCw8MAUAIDwvwBAYQCg8DIB4gAg8LIAQPCvAJCA8KYAQPDfAFAw0P",
        "CUALDwYAAg0PCUAJDwrwAgsPCjAMDwMgCA8NIAEeAvACAQ8MAAMPCwAFDwYCDw1QF/ARBg8L8A0NDwWADA8NYAoPC/ABBA8OATABAgFgCA8HMAEC",
        "AbABAgGABA8NkAECAfAAIVAHDwlAAQYfCPAGAh8BsAMf8AQNDwMgBQ8KEAFABg8MUBHABg8JMB8gCw8JIAQPDTALDwfgHzAODyAKDwpQDQ8F8AIJ",
        "DwsBCg8DIB4gAg8LIAQPCvABAgFQBw8KYAQPDWABAsACDg8GIAgPCBABAw4PBSAFDwwBIAECwAEODwYQBA8LIBEMDwcQCA8IQAECsAUPCAADDwsA",
        "Ag8KAx/tDgOgAQIBkAYPC6Ah4AYPDIABDg9sDR8F8AELDwjQCQ8HIAYNA8AD/woD8AAH/wEKBB8I8AUCHwGwAx/wBA4PAyAFDwpwBg8M8AUGDwkw",
        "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",
        "B/AEDA8DsB8B8AcDDwwQAw8OAQADDw1QAw8JAAcPDPAJAx8B8AsfEQwvCAFwAQgPDQEADA8E8AUFHwYwBQ8McAQPDqAC/w4C4AUfDAACBgsvDQYO",
        "DwJgCg8J8AADDwwwAQ8OYAsPAvAIBA8O4AUPDfABBw8IIAcPCeACDw7gBg8JIAcPB3AEDg8MAfADBA8OLQ8MAAEODwMQHiAJDwgQBQ8L8AIfQAMf",
        "AWAODwPwBQcfBUAJDwgwAw0PDgXwBQwPA7AfAfAHAw8MIAoPBwADDw0wAgEAAQACHwTwCQMfAfALHwEQAggODw0DUAUNHwoBAAwPBPAGBw8NMAUP",
        "DHADH6ACDw6tDg8OzQ8C8AAEHwogAgcOPwJgCA8K8AADDwwwAQ8OYAsPAvAIBA8O4AUPDfABBw8IIAcPCQACEWARAhAfAtAGDwkgBw8HgAMODwrw",
        "AwQPCRABDwwQBQ8MAAUPCSABDg8CAAwPBPACH1AODwVgDg8D8AYJDw4CMAkPCCAFDg8NA/ABAjAMDwOwHwHwBwMPDCAEDwwAAw8NMAwNAhAMDwnw",
        "CgMfAfALHwEwAQkfBSAFDR8KAyAMDwTwBgEODwMgBQ8McAIGAfAJBw8K8BAFHwYwAQcOHwkBUAcOCPAAAw8MMAEPDhAODwEQCw8CBh8NA7ABDQQw",
        "BA8O4AUPDfABBw8IIAcPCQG/DRAMDwXQBg8JIAcPB5AFHwbwAgQPCRABDwwgDA8GCw8DMAgPCgQPDPADH1AJDwlgDg8D8AcMDwgwCQ8IIAcPCwHw",
        "AQYNASAMDwOwHwHwAwYgAw8MMA0OAgMPDSAJDwsQBA8NAfAKAx8B8AsfAVAGHwMGDR8KA0AMDwTwBwwPBiAFDwzwFAcPCvARCA8OAUABDh8NA0AC",
        "AcADIAMPDDABDw4QDg8gCw8CBgsNDwmwCx8FIAQPDuAFDw3wAQcPCCAHDwkBvw0QCw8G0AYPCSAHDwegCA8OAvABBA8JEAEPDCADDw0BBUABDg8D",
        "BQTwAx9QBg8MYA4PA/AHAwRACQ8IMAXwAw0PCiAMDwMwBQ8MQB8BMAYNDKAEDwcQAw8MMAMBAAQPDhAIDw0BIBLwCwMfAfALHwFgBi8OCQJgDA8E",
        "8AEKDz4fTh9eDfADAQ0Maw0PDnsc8AgNDwhQDg8NHwfwAw4PDAkIDwwwAQ8OEA0PIAsPAhAEDwmwBS8GEAQPDuAFDw3wAQcPCCAHDwkAAgGAAQIQ",
        "CQ8I0AYPCSAHDwdwAhUBDA8K8AEEDwkQAQ8MMAoPCGAIDwngAgkBIB9QBA8OYA4PA/ACAhGACQ8IgAECAbADHwQQDA8DMAQPDEAfATAHDwygBg8O",
        "AgADDwxgAhUABA8NAvARAx8B8AoBHwFwDA8JAYAMDwTwAQn/BAzwBP8FDvAIBQ8OAUAODwIIHwrwAQEOTw4KBQEAAQ8OEA0PIAsPAhAEDwnAAw4f",
        "BQAEDw7gBQ8N0AILAAcPCCAHDwnwAAcPCtAGDwkgBw8HcAYfAAMfA/AABA8JEAEPDDADDw4BUAEfAtALDwwCEB8gBAwRHwFQDg8D8AIL/wkHwAYP",
        "DRAMDwMwBB9NH00ODwuwCg8JAAMPDLADAvAIAQIBYAMfAWABAgHwAAH/CgTwAQkPCPAABQ8M8AQfAfAAAw8N8AkNDwZADg8CAAUODwwB8AEBAwUJ",
        "TwcBDw4QDQ8gCw8CEAQPCdACDB8DBA8O4AUPDdALDwYHDwggBw8J8AAGDwugAQkABg8JIAcPB3AFDw4QCw8K0AQBBA8JEAEPDAADAgEACg8IEBwL",
        "CggNDwjQBg4PDgMAHxADDg8JAA4PA1AODwPwAAQACw/+Bh8H0AsPBgAMDwMQAwAE/wALsAEODwIDDwwwCA3cDQHwAAP/BgbwAAE8awwfezwE8AEJ",
        "DwjwAAUPDPAEHwHwAAMPDfAJCA8KQA4PAhAEDg8NAfADAw8MBAgMCQEPDhANDyALDwIQBA8J4AEMDw0FDw7gBQ8N0AYPDQcPCCAHDwnwAAUPDaAI",
        "DxUPCSAHDwcAAVAEDw4QBB8CsAENCgQPCRABDwwDLx4PDgECbw4B0AIMDw4DHwADDg8LAQANDwRQDg8D4AUPCwPwCQEGwAIPDAAMDwMAAQ4KBA8M",
        "QB8BMAcPC8AGDwgDDwwQCgEJ/wDwAQMP/gMfBvANH/AOCQ8I8AAFDwzwBB8B8AADDw3wCQMPDkAODwIgBgwF8AQDDwwwAQ8OEA0PIAsPAhAEDwnw",
        "AAIODw0PDuAFDw3gCw8MDwggBw8JEAHAAw8OoAoPDQUPCSAHDwcBCwVABA8NIA0PCLACHwYPCRABDwwFHxwOHwgBCw8IAgQGDA8H8AAKDw4fBA4P",
        "CiALDwVQDg8D4AovB/AHAwwPBsAJDwQLDwMACg8JBA8MQB8BMAcPC9ANDgMPDAAHDwkRwA4P8AIB8AQh8AwODwHwDQkPCPAABQ8M8AT/BQ3wCg4P",
        "AzAODwLwCgMPDDABDw4QDQ8gCw8CEAQPCfABBC8O4AUPDuACLwggBw8JAAH/AaABDg8JDwkgBw8HCg8MQAQPDSAIDwoACAGQCA8NDwkQAQ8MAAgP",
        "BxAEDw4RHgEQBQ8N8AEKTwcwCg8GUA4PA/AABA0fCwLwBAcvDMACDwkLDwMGDw0BBA8MQB8BMAcPC9AGDwYPDAIeAuAOD+ACDQcB8AUFDgTwAgYK",
        "aQ4PeQfwBQkPCPAABQ8M8AQfC/oACw8N8AABgAsPBjAODwJgEQLwAAMPDDABDw4QDg8rDg8rDA8K8AIG/wXwAAgfCCAHDwkQDf8AAqAGDw4PCSAH",
        "DwcDHwMwBA8NIAMEAAMPDQGAAQ0fCRABDwwAAR4BEA0PBgAIDwcgDQ8F8AEKHw4EQAkPB1AODwPwAgcfDQMQEYAREAEKHw4HAdAKDgsPBh4DAAQP",
        "DEAfATAHDwvgDgoPHA8G8AAOD9ABDB8OBvADBx8NAfABCP8CC/AFCR/+AB8M8AQfAfAAAw8N8AD/DQ7wAAMPDDABDw4QDq8K8AMK/wTwAAF/CRAL",
        "DwdgBg8NEAECAbALHwkgBw8HAAsPCTAEDw1QCQ8NoAQfCRABDwwQBg8IEAcPBwABHgEQBw8L8AILDwpQCQ8IUA4PAxABAgHQAw0PDgQACK8JAAEM",
        "HwgB8AAEDw0PDg8FEAQPDEAfATAHDwvgCA4vChABDh2sH+ADCS8LAfAACR8MAvACCA8I0AUPC/AFCv8EDfAEHwHwAAMPDfAAD54f7g8O8AADDwww",
        "AQ8OEAIBIAsPAiAR8AMCHwbwAALwAQpvCRAJDwlgBB/wAQN/CAAFDw4wBA8NQAEODwewC18MEAEeAQACAyAJDwYQAgkB8AICDg8FQAjvA+ABCR8F",
        "CA+ODwkCDQ8NA/ADDS8GIAQPDEAfATAHDwvgAy8MARAB/wDwAQIJHw4EwAELHwoB8AMIDwjQBQ8L8AUCAfACAQLwBB/7AQwPDfAKBA8NkAUDMAGw",
        "Cg0cDQ8OHA4JAQ8OYAsPAvAJCA8N8BIEDwtREAcPCmACHwHwAQsPDk0IEA4PBCAEDw1ABg8OAbAFHywNDCAIDwdQAw8N8AgEDw4BMAjvA+ABCy8H",
        "oAMNDwsB8AQJHwcwBA8MQB8BMAcPC/AADg8OAjACAbAOD/ADBA0fBaADDR8H8AUIDwjQBQ8L8C4B/wUO8AoCH3ABCg8NAfAACo8KAQ8OYAwPAvAJ",
        "AQ4PBvASDg8BYAUPDHAfA/ABBQ8OcAoPCCAEDw1ACw8I0A4PAWACDw5gDA8F8AgJDwowCA8JoAECAdACDA8KBh8FgAIODwrwAQECARAEHwMQAQIE",
        "DwxAHwEwBw8LsAIBEAoPDBAR4A4P8AUKHwWABx8NBPADBw0ICv8CDAgOAdACAfAKAQLwAAHwAwEC8AoBHwJAAQcODw4G8AEBIAMPDCARDw5gBQYB",
        "8AoHDw3wEgoPBGADDw5wDQ8F8AINDwVgBQ8LIAQPDTADHwHQCg8GcA0PBVAHDwvwCAIfAyAHDwnwCQYBAg4PCBAFHwRgAQ0fA/ABBa8LBA8MQB8B",
        "MAcPC7CfBAABAgGgDg/gDA4FMAgfBFABCx8KARABGgHAAQ0/DgnICQ4vBtAM/wwO8DABHwUwAw4PDggB8AYDDwwwAh/sDfAEAQ4PBvARBg8JYAEf",
        "AWALDwfwAgcPCmACHyAEDw0wCg8J4AYPCnAIDwtQAh8C8AgIDwogBw8J8AgGDw0DBQQwCg8OAlALDw4PDgLwAAUOPR89CwQPDEAfATAHDwuwDz0f",
        "HQ4EAQTv4A0PBUAJDw4BQA0PDgUwAh8B4AMHDR8NBKAFDR8MAxHADB5dDh9dHw5dLrAODfwJHQuwBA0CQAEIAwEgASAXAQQJAvAFAw8MMAP/AQ7w",
        "BQoPDPARAg8NcB8CYAkPCfACAg8OAWAODwMQBA8NIAIPDgHgAQ8OcAMPDWAMDgXwAAIBUAEODwMQBw8J8AgDDQ8OBDAJDw4PDEAGDw0BCQ8NAfAF",
        "DA8DMAT/AAzwAAMPDCAICwQNDDsMHw0bHA0B0AwPBVAKBgFAAwkBQAIf0B4DEAUMHwlwBg0fDAUAAw8OwAFwCw8IUAgPCnABsP8NC6ABDQ8MATAG",
        "DwsQAQkNAUAKDwbwAQIGEAQPDRAEEAGAAlAC8AUFHwLwEQ4PcB8EYAcPC/ADDA8EYAsPBRAEDw0gCg8H8AENDwIgAgEgBHACASABArAOnwsQBw8J",
        "8AkBCh8EAAMMDwwCDA8HIAEODwMQCg8M8AUMDwMwBR5NHw5NDgvwAAMPDBACDg8MAVAKDwrwBAsPBfAGAh/QDg8DMAYODwwBMAUOHwwFIAMPDfAF",
        "Ah8CUAEfA/AEAgFQAh8CUAcPDGABArACDQ8KMAwPAyALDwkwAw8M8AEDDg8GAAESAAQPDCAECkABDgwC8AsODwfwEQwPAmAbBWAFDw3wAwgPCGAJ",
        "DwcQBA8NEAMPDfACCg8FIAv/BAKgLl0eBRAIDwrwCwkPDgMHDwcQAg8OAhAIDwkwDA8K8AQMDwOwHwHwBwMPDCACDQ8MUAIODwTwAwsPBfAGAh/Q",
        "DQ8DQAMNCEACDgsEQAMPDfAFCA8LcAkPCvAMBw8MYAEODwTwBQIODwYQBQ8KMAENDwUgCw8E8AIJHwUwCg8HEAIODwkwCA8M8AISAWAKDwzQARLw",
        "AAoPBfABAx/wAwUPC2AHDQYQBA8NEAcPBPACCA8IIAseLQ4PDi0ODw4tHg8C8AEFA1AJHw4MCQYDAfAGCQ8OETAIDwoAAQ4PAjACDg8G8AMMDwOw",
        "HwHwBwMPDDABDA8JUAgPDPADDP8L0A0PA9ABYAMPDfAFDg8EcAMfAvALDA8GcAgPCvAGBR8dDg8OLQ4JBB8tH10OBLAJDw4CEAIPDTAEHwUQAQ4P",
        "A/ACB/8MCbACARAJDwcgAgABoAEfAtABIAMPDrAEDw0gAvADBg8KgAwPBSAEDw0B8AYBDg8EQAcMDl8LBQHwBAsPC0ABDg8EBw8JUAUfA8AIDgsI",
        "BQ0PA7AfAfADBAwJBQQPDEACDg8FQAEODwbwAgwfnh+eLwHADv8KDeAHDTwfnB8NLA0I8AARIAMPDgFwAx8CIBHwAQqfCQAJzwTACw8OHA0PDjwJ",
        "Bg8OHA0fXA0BoAf/DAmgAq8BCQ+uHwTQTh8+DwRQBA8N8AMCDy4fLg8wBg8MQAgPC/AGCA8MgAEDBgoOLw4JBPACAQ6PCA2vCrABDl8JA6AfAvAD",
        "DE8NAUAEnw3wAgGgAw8OAqAB0A0siw4PDns84Af/CAjwAAr/CAfwAQIfA1ABAgACHwFwAQIBwAEOnwoADM8BoAIDEfAGEQMCoAIPHk0eDwEJ3wfQ",
        "Dq8EUAQPDvADAp8gAg4PBEABDg8F8AQDHwPQAwcNLwwB8AEFHwxLCgYPDYsMAdACBAcKDi8NCAFgAR8C8AMBBAcLDi8LBDAIH0scBvAOCw8I8BcC",
        "Dg8D8AsRgAUPDgGAEfAACQ0cawwfDWscDQbwAgoPCpALDwfwCQQPDgFQEQADHwGAAvAyI4IjAtACAYACAVAFH/AEAgFgAiALDwpgCQ8N8AMBDQ8I",
        "8AIEDA8G8AMLDwlQCg8G8A4DCA0fC2ACHwPwCAQKLwUwDQ8E8BQGDw0B8BYBDQ8I8BYBDg8G8BcHDw0B8A0EHwKABg8N8AoMDwiQDA8H8G0EGgHw",
        "EAIJAmADCALwAwELDPAFBPAEBQ8OAVACAfARBgwCYAIaA/AKAQkKQAcPCvAUCw8E8BcBCgvwFwUOC/AXBB8E8A8MCQKAAQoG8AoGDgmQBw4J8LMB",
        "8BsD8EsR8BYD8EMCAfAYFvBGAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8HsFBPARBAUC",
        "8P/w0wIG8CEKDw4C8BAMDwaQBh0ODQnAAQfwBANAAgXAAQ0LBcADHgTwBAMGQAgC8AMCBuADBAPwAgMEA/ACBR8B8AEfB+AB8AwBsAEEIAoHAvAC",
        "AhjwJwIB8AoBAvABCw0JQAYLB5AECAbwLQQNDwlgAhQgAQsOHw0H8AwCDQ8MAfAPCw8FkApPBqABDA8EgAMKBQFQDg0DIAsOA7AKLw0EoAEfA/AD",
        "BQ4PAyAHHwsE4AIKHwTQCg8M8AILDwrwAgQfAfABHwbgDA/+Cg8NoAMdEAgvCwTAAQYMLwSgBA4d/AkNDgWg/w4C8AALDwhACA8LkAgPCtAUAeAB",
        "Cg0vHgsG8AMCCh8LAUAFDw4gBh8NDh8E8AwCDg8L8A8LDwWQExEJDwmgAQ0PDIAILwsHAxAEHwIQBB8IsAEGCy8IkAEfA/ADAQ0PDSAHDC8LArAI",
        "PwnQCA8M8gIMDwjwAgP/BgXgDP8MDaADHwYAAwgNLwwFgAIIDj8MBaAE/w4FoA4NDA0PDjwODw08Hw08Hw0MDQ4C8AALDwhABw8LkAgPCtAfA+AK",
        "Lx4/BvAEBx8JQAMPDSAHDwkQBw8I8A0DDg8J8A4LDwXQBg8KsAQfBXAJXw4KCw8MIAwPDgHgAwsfCoABHwLwBAMODwgwAwkfDgaAAQwfDQcB4Aj/",
        "BgjwAgL/BgTgAgGgAw8NsAECsAoPDTAECi8MBEABCA4vCwYBwBEQBA8MMAYPBzALDwMwDA8DEBHQBA8LMAcPBjAMDwEwDA8E8AQKDwdAB98K0A4P",
        "AyADCwmADA8HMAEJDwywA3AHHwQwAw8NIAcPCBADDwvwDgQfB/ACEYALDwUQBgNgBwgBBg8KwAsPC3ABHwcGCg4/BhAEHwfwAgcfB4AfAvAFBh8B",
        "QAEKHwlgAw4fB/ACCP8GCPACAh8B8AEfBPAMAw8N8AoCHwRAAggvCQEQBQ4fDggC8AQEDwwwBg8HMAsPAzAMDwPwAgQPCzAHDwYwDA8BMAwPBPAE",
        "Cg8HQAcfnh8J0A4PAyAEDwyADQ8EQAEfoAEODARgCg8NMAMPDSAHDwgQAg8M8A8GHwXwAQUOCAJgCw8FAAMfDgsIBQEAAR4BBg8KwAQfAXANDwQg",
        "AwofARAKDw3wBAgfAXAfAvAGDQ8HYAUODwpABR8MA/ADCA8M8AILDwjwAgIfAfABHwTwDAMPDfALCg8KYAIJHw0ECR8OBwHwBgQPDDAGDwcwCw8D",
        "MAwPA/ACBA8LMAcPBjAMDwEwDA8E8AQKDwdABw8LkAgPCdAObwyADQ8EUA4PApAELwwFQAEODwMgAw8NIAcPCBABDw3wEAgPDgPwAAkvDAYBMAsP",
        "BQAEbw0LDwcABg8K0A0PB3ANDwQwCg8KEAEfBvAFDQ8HcB8C8AYFDw1wBA4PByADHwrwBQcPDPACCw8I8AICHwHwAR8E8AICAXADDw2AAQLwAAUP",
        "DoAEDT8JAfAIBA8MMAYPBzALDwMwDA8D8AIEDwswBw8GMAwPATAMDwTwBAoPB0AHDwuQCA8J0A4PDSwNDwyADQ8EUAwPBKAECQ4fDQUwCQ8IIAMP",
        "DSAHDwggBgHwEQkPDgLgBAgMLw4IAhALDwUQBg8IAgUIDB8OAQAGDwrQCA8LcA0PBCABHwQQBh8B8AUIDwxwHwLwBw4PBHAGHwIAAQ0PC/AGBw8M",
        "8AILDwjwAgIfAfABHwTwAgn/BgvwAAEfBIAELwrwCgQPDDAGDwcwCw8DMAwPA/ACBA8LMAcPBjAMDwEwDA8E8AQKDwdABw8LkAgPCdAODwIgAw8M",
        "gA0PBFALCAHAAQgvCwIQAw8NIAMPDSAHDwjwAwMO/QIfDfACAgg/CgILDwUgDQ4BIAkPBhAGDwrQBB9wDQ8EIAcPDSALDwrwBgQPDnAfAlACA+AK",
        "DwiACw8IAAgPC/AHBw8M8AILDwjwAgIfAfABHwTwAgkOjR+NDgvwAQsPB3ADDg8NHwnwCQQPDDAGDwcwCw8DMAwPA/ACBQ8LMAcPBjAMDwEwDA8E",
        "8AQKDwdABw8LkAgPCdAODwIgAw8MgA0PBFAB8AACHw4fCBAfAhADDw0gBw8I8AMD/wUG8AMBHwofBQsPBSAHDwYQAw8MIAYPCuAODwRgDQ8EIA0P",
        "ByAODwTAAQ8MCQYCIAIfcB8CEAIHCg4PDuAGDwuAAg8OAx8C8AcHDwzwAgsPCPACAh8B8AEfBPAMAw8N8AwIDwpgAg4PCgAGHwnwCAUPDjwNDw48",
        "Dg8NPB8D8AIFDw48DQ8NPA4PTA4PBOAKMAoPB0AHDwuQCA8J0A4PAiADDwyADQ8E8AcCDw4BCA8MEAwPBBADDw0gBw8I8AQBoAEFUAHwBAEPDgAC",
        "CAQLDwUgAg8MEAYNAiAGDwrgDA8HYA0PBBAFDw4BEAMPDtAITw0IAwEfAVABHwUIDE8OBZADARADDw6QCw8ODwjwCAcPDPACCw8I8AICHwHwAR8E",
        "8AwDDw3wDAUPDVABDQ8KIAUfB/AHBv8GBfACBv8GBdAHDwcgCg8HQAcPC5AIDwnQDg8CIAMPDBARQA0PBBBB8AACDw4QAggQCg8FEAMPDSAHDwjg",
        "AQsGAbACDA8EcAMIC+ABDw4wCw8FMAwPAmAGDwrgCQ8KYA0PBBACCAcgBw8L0AEDBggMDi8NHwJQAV8LBwQCsAwOBwABHwEAAWAGHw0BcAHgBw8M",
        "8AILDwjwAgIfAfABHwTwDAMPDfAMAx8BQAsPDAEwBx8F8AYR8AQR8AIR8AQR0AcPDgEQCg8HQAcPC5AIDwnQDg8CIAMPDBAK7wnwAAIPDlAKDwYQ",
        "Aw8NIAcPCOAILwsFgAQODw4FQAEHDC8G0AEPDjALDww7DQ8MawwPCuAGDwxgDQ8EcAsPB/AEBAkOLwkBMAQNHw4JBPAAAg0fDQQNDwMEH24vbi8D",
        "0AcPDPACCw8I8AIC/wYE8AACDx59Dh+NHg8D4AEfAjAGDw4CUAoPDgLwAggODAoIBgQBwAEFCQweCgHwJwoPCRAKDwdAB98J0A4PAiADDwwQCQ8O",
        "PR8NPA4PCfAAAg8OUAkPBxADDw0gBw8J4AMHDC8OCAIwAQgfDAIwAwo/DAgD0AEPDjAM/wIL4AQPDmANDwRwDg8E8AcDCx8OBgABCR8MBfAFBAs/",
        "BQT/BgPQBw8M8AILDwjwAgL/BgTwAAL/CgPwAA4PAyABDg8GYAENDwzwAQEObw0LBwNgAgkOXwjwAgQM+wAMBfABAQ4PAwAKDwcQARAHH54fCdAO",
        "bwwQCQ8HMA0PBDAJDwjwAAIPDlAJDwcQAw8NIAcPCfACAQYMLwoDAAENHwgwBAwvCwYB8AEBDw4wAWAODwFgEeACHwFQDQ8EYAIf8AoDCx8KDQ8N",
        "BfAJBAwfBhFwDQ8EcAECAdAH/wYI8AICHwHwAR8E8AECAfAGAQIB8AANDwUgCQ8LgAQfBvABAQIDBAYICw0/DgoFAQABCS8LBwMBAx8B8AEF/wIF",
        "8AIGDwoACg8HEAoLAQcPC5AIDwnQDg88DQ8MEAkPBzANDwQwCQ8I8AACDw5QCQ8IEAUPDiAIDwrwBQIIDh8JAQULAyACCx8OBwLwBAEPDrALDwTw",
        "CAEfAlANDwRgBA8M8AwHLwkB8AwKDwcAAgwCUAsPBfAJB/8GCPACAh8B8AEfBPAsDA8GEAIfA5AKDw4B8AgBBAcLPwoODw4IAkALDwXwAQQPC9AK",
        "DwXwAw0PAQoPBwADHwMHDwuQCA8J0A4PAiADDwwQCQ8HMA0PBDAJDwjwAAIPDlAEBgQQARQgBQcF8AcBCR8OBDAIHw0HAfAGAQ8OQBFABw8IUAHw",
        "Ag4PBFANDwRgBg8K8AMCEWAEDg8FcAEC8AMJDwgADA8MUAoPBvAJBw8M8QIMDwjwAgIfAfABHwTwAxHwAwHwAwsfHi+uLwjwDAEFCQ4vCAFQCA4F",
        "8AEEDwvQCg8F8AMFDwcJDwcACw8IAAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCMARAAIPDhAB8AIFDALwBQILHwgABA0PDgfwBgEQAQ8OEBEA",
        "CP8AAvABDQ8FUA0PBGAJDwjwAw7/BwLwAggPCAADDg8HQAoPB/AJBw8M8AILDwjwAgIfAfABHwTwAgH/BgLwAgr/BA4C8A4EHwwfDgdAAwLwAgQP",
        "C9AKDwXwBA4MCQ8HBg8MEAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCMAIfwMACg4NDAsKCQgHBgUEAgEAAg4PCPAHBx8NHwoC8AcNfwUACA8M",
        "ug4PAfABDQ8FUA0PBGALDwbwAw4PDHsPDosfAeAYAQgPCRAGHwIwCQ8H8AkHDwzwAgsPCPACAh8B8AEfBPADHwz7AAwfAfACCg8IcAkPCFAR8A4B",
        "Dg8JAAIJHw0F8AcF/wIF8AQIDwoPCR4CEAcPC5AIDwnQDg8CIAMPDBAJDwcwDQ8EMAkPCMAIDh0fHQ4DAAzfDg8LwKoLDQ4fCAuqC7AMLR8dDgUA",
        "Bw8HAAQBUAQBAA0PAfABDA8GUA0PBGANDwTwAw0PA2ACDw1wAR8B4A0PAwgPCSALDwkwCQ8IcAHwAAcPDPACCw8I8AICHwHwAR8E8AMfAvAAAR8B",
        "8AIJDwlwCQ8IYAMG8AALCAYFAwJgCQ8MMAILHwoC8AABMAQb6gsFMAHgAg8OLwUgBw8LkAgPCdAODwIgAw8MEAkPBzANDwQwCQ8J8AACDw5AAQcP",
        "DhMEBQYHCAoLDR8MAcAOrw4DDg0Hvw7gAQ8OQAcPBwQfCQIgCA8MAA0PAfABCw8GUA0PBGAfAvADDQ8DYAIPDXABH+ACDw0ACA8JIAMfPQ4PDl0O",
        "DwnwAAcPDPACCw8I8AIDHwHwAR8E8AMfAvAAAR8B8AIJDwlwCQ8IUAQfBNABbw0MCgkHBh8EUAUOCwLwAAsNBvAIBRzwAAsvBzAH3wnQDg8CIAMP",
        "DBAKDwgwDQ8EMAoPCfAAAg8OYAkPCnALDw0B0AFACA8HIAEAAhABIAsPA0AB4AEPDkAHDwcBBgwPDgcDDA8NAwANDwHwAQsPBlANDwRQAR8B8AMN",
        "DwNgAg8NcAEf4AcPCQAIDwkwC/8ACfAABw8M8AILDwjwAgT/BgXwAx8C8AABHwHwAgkPCXAJDwhgCg8N0AEXCAkLDA6PDg0LCQgGFQLwAAUvDQYg",
        "EYABAjAGDS8E4AcfCkAHH54fCdAObwwQCw8JMA0PBDALDwrwAAIPDmABDQ8GUAoPDQLwBQgPB7ALDwPwBQEPDkAHDwcgBQ0vCQEQDQ8B8AELDwdQ",
        "DQ8EUAIPDvAEDQ8DYAIPDXABH+ANDwQACA8JMAUPDrARAvAACA8M8AILDwjwAgQfXh+eHwbwA/8GAfACCQ8JcAkPCGABDQ8H8AYCAwUGDg8cDo8O",
        "DAsIsAMJDh8MAwAIvwEABA0vCwcC4AIfB0AHDwuQCA8J0A4PPA0PDBACAwIwDQ8EMCLwAAIPDnADDw4BIAELDwwB8AYIDwewCw8D8AUBDw5ACA8H",
        "IAUNHw4DIA0PAfABCg8HUA0PBFADDw3wBA3/B9AEDw0QCA8JQA4PBPAOCA8M8AILDwjwAwFgCw8J8A8f/AIfAfACCQ8JcAkPCHAFDw4B8AgBHwEg",
        "AgMFBggJCwwOHwrgBQ0fCQgsWxwNAwofDggC0A0OLR8OHR4DBw8LkAgPCdAODwIgAw8MgA0PBPAHAg8OgAkPCjAIDAHwAgQKKQwPDCkKAxAFCikO",
        "DwopCgXwAAEPDkAJDwgABAwPDgcGDw4DEA4PAvABCg8HUA0PBFADDw3wBA0PDGsMH3sMH9AKDwcQCA8JQAsPCfAOCA8M8QIMDwjwCwQPDgHwDh8C",
        "8AABHwHwAgkPCXAJDwiADQ8H0AwKBwUEAwEgBA8NwAEDBPABBg4PDgSQBg4PDggB8AANrwMHDwuQCA8J0A4PAiADDwyADQ8E8AcCDw6AAQ4PA/AI",
        "Bq8EEAavB/AAAQ8OQAkOCAAKDggBEAQPDgIAHQPwAQsPBwFADQ8EUAQPDPAEDQ8DYAIPDXABH9ADDAEQCA8JQAcOCPAOCP8GCPAMDQ8G8A4fAvAA",
        "AR8B8AIK/wgOAcB/Dh0PDQcGBQQCAfAMAQofCGACDB8JAfACATAKDwcgAQAHDwuQCA8J0A4PAiADDwwCD24ffg8D0AIPDjAGDj0fDo0ODMARIAgP",
        "ByAREBEgCw8DIBHwAAEPDoARQBfwBgs/Dg0MCg4PBwJABA8M8AQNDwNgAg8NcAEf8AMIDwlAEdABAuAJ/wYK8AwIDwvwDh8C8AABHwHwAgv/CAwB",
        "wBcYCgsMDQ6vDQwLCggHBPAGBh8MATAFDg8NA/AJCg8HQAcPC5AIDwnQDg8CIAMPDAL/AwOgAhACDw4QEQb/AgzwAggPB7ALDwPwAQECAQABDw4A",
        "AQIBDA3sDQ4I8AALDR6PDgsIBQIFDwzwBA0PA2ACDw1wAR/wAwn/CA7gEVAFDw4BkBHgAgGgAx8CoAEC8AD/BgHwAhGACQ8IkBHwBwELDwkFBwgJ",
        "CgsNDk8H8AcEDg8NAhAHHwoB8AoKDwdABw8LkAgPCdAODwIgAw8MAAIBUA0PBFABAgGgjwkRUAgPCmABAsACASAIDwcgERABMAsPAzABsAePBw3/",
        "AgjwBQEDBAYICgxfDg8M8AQNDwNgAg8NcAEfAfACCf8IDvAIDQ8J8AsO/wwO4AEOHUwODw58HQ4C8A0JDwjwFAwPBWADAgEDBQgE8AgCDA8NAgcf",
        "BvAMCg8HQAffCtAODz0ODwyADQ8E8AQPDk0eCWACHwLwBQK/DAADzwOgBw8OTQ4PBwIBUAQPDWAR8A0DBgkMPw4JA/ABDv8HAfACEYAEHwKAAQLw",
        "CAYfAfAKDv8MDvAIBg8OAfAYCQ8I8BQODwMwAQULDwzwDgEMDw4fBfANCg8HQAjfCtB/DYAODwTwFQkPB/AGAhuKCwoAAhuKCwwCoAGAAXALDwbw",
        "GgEFCg4PDQLwAR38BQ0C8AwBDQ8H8BQBHwjwCgMB8AoBA/AIAQ4PB/AYCg8J8BMBHwMgCy8MBvAPAQ0fBvAOCw8I8AQB8BAfBfAWBvBDCg4B8B0B",
        "BwLwNwQNC/AWCwwI8EEJCwjwGAkMCPATAgsMAyAGCwcD8BICHgTwDgsOCPAlFgPwawHwagHw6QMB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/oAHwAwHwWwPwIRHwBgYD8AcBBQjABgLwCggJAqACCQFgBgkFQAIKA1AGBMACAdABEgHw",
        "BgMBcAQIAeAIBcAFAmAWAkAFBGADB8AFwAILDA0MCfAHBDAECAUB8AADBwbQB/AAAh8I8AQCCAsdCwMAAg0BwAIwDAPwBQQMC8AECwrwDwcLCvAP",
        "BQ8OCQPwHQcPDfAFAy8KBQHwAAIHDC8FoAUPDIAEDgwJBwYEAwFgAQ4PBpABDg8LYAgPCkAHDw5AAQ4PBqABDAnAAj8OBvADAg0LYAINHwkCsAkP",
        "DgKgCA8NAlALDwZADQ8FUAsPCqAGDwZwBgEQBk8FUAMJwAgPCgEQDC8MCAOAAwcLLw4BsAoPCOABHwbwBAZPDgEMDwjACg0EAAQPDQGQAwsNDg8N",
        "BiADDw7ABQ8M8A8JDw3wDgENPwwF8BsGDwvwBQcMPw4HAbADCk8NB6AGHwdwCI8NCwkHBQMGDw6wBR8HUAkPCEALDwhACA8OAaAFHwRgBwYgBV9g",
        "CQKQBx8IUAEGDB8OB4ABCx8HsAMODwwBQAwPBDACHwFABR8EoAofAlAEDw4IAQMEAgEJDwdABx8FsAkfDBEFCAoOLw0HASABBgw/DgsJA6ABDB8E",
        "4B8G8AQGCAQBAg0PFg8OAUAKDAgEIA4PAwAMDwygBl8DEAMfzQ4PC/APCA8M8BADBw0vDATwGQYPC/AIBAkOHw0EgAEJLw0JBAHQCA8OAWADCx8L",
        "CQsNDo8HwAcfAkAKDwcwAR8DMAIODwbACg8NUAYfBRASAQACHwFABg8OAZAKHwNwAwsfCwFQAgwPDgTQAw4PCUANDwIwBg8LQAEODwmwAQ0PC1AF",
        "DB8OCAEQBw8HIAIMHwjQBQ4PDAEwAgcNHw4IBAovDgkFAvAAAQ4PDeAfBfAJBw8KAA4PBzABPw4JBg8OAAIfBKAFBgIAAQsPCRAC/wEL8A8HDwvw",
        "EwQKLwsD8A0JA3AFDwtwCQLwAQYOHwhgAw4fDAXwAw0PBzAEBSAIDw4CIAEDBAYICg4PDgHQCw8KQAwPBTAGDwxACg8M0AEODwZQCh8DUA4PATAB",
        "Dg8IsAwPC5AGDg8NAjAFDg8MAvAABB8EIAEfQAsPB0AKDw0BwAQfBCAFChACCA4PDgcABw8HAAEIHwsD8AADDg8LYAMJPw4JBPAFBR8F0B8F8AkE",
        "Dw0ABw8MQAoPDQw/CQAIDwzwAQUPDBACDw5ABg8JQAUPC7AECAHwAAcPC/AEAw0HAcACCS8H8AQBUAofBmAFDwtQAQsPC/ACAQkfCkAFHw4F8AUF",
        "Dw4BIAwPBSAJDw0BcA0PB+ADHwMwDg8CMAwPBjAEHwPgBg8NMAYBAAoPDQFADg8BMAkPDcADHwQwEjACDA8NARAJHwkB8AIIDwwgAw8MMAIfATAH",
        "Dw4D4AkPCiANDwUgAQcODwQHDwgGDg8NBfADAw4PCVACCz8MAvAHCw8N0B8F8AkCHwABHwEwBQ8LAAIHDg8EAA0PBvABAh8QAg8OQAYPCUAFDwuw",
        "CB8KA9AHDwvwBAgvCgTAAwwfCwHwAg0KAjAFDh8JUAUPC0ABDB8MAfADBh8IIAQfDAHwBw0PBRAEDw4BMAsPC2AGDw4B8AAKDwogAQ8OMAMPDTAB",
        "DQ8I8AEODwQQAg8OEQwPCUAODwEgBB8E0AkPCzAKDgMwAQwPCwAEDw4F8AQBDg8DEAQMCDAEDQowBB8F8AACHwIABg8LUAIHAAc/DPAGBB8FMAYO",
        "DwwEAwwPDgTwBgQfA8AfBfAKHwEADA8EMAQPCxACDw4AAx8B8AIfAQACDw5ABg8JQAUPC7AIDi8MBbAHDwvwBAQJDS8MBsAGHw4E8AADLwoCIAEK",
        "HwpABQ8LMAEMHwngAVAFHwQAAQ4PCvAJCA8LEAwPBkABDQ8IQAEODwbwAQMPDgEQAgwLMAcPBzAJDwzwAggPChAJDwsQAx8DMA4PARABDg8I4AEf",
        "AxAEDw4REhACDg8EAAYCAAES8AIEAvACBwbwAgsPBgIeAwgBIAUPBgAHDw4IDA8HIAEHAvAABw8NAQABCg8OBjAHHwbwBg0PB8AfBfAKDg8CAAkP",
        "BzAEDwsQBw8IAAcPCvADDg8DAAIPDkAGDwlABQ8L0AUKLw0GkAcPC/AHAwovDQYgAnADDR8G4AEHDC8JAiAFDg8LASAFDwswCx8F4AMNCFAIDwwA",
        "CQ8MEAHwBwMfAQcPDGADDg8EMAkPDPADBwGgETACCAPwAgMfAAIfAiAIDwswDg8BEAoPDPABCg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC4AYPCwwP",
        "BggPDgYAAx4DAAcPBwABDQ8EAQgODwrwAQwPCAIMDwwCUAUODwXwBQkPDMAfBfAEAkANDwMABg8KMAUPCxANDwIACw8G8AMODwMAAg8OQAYPCUAF",
        "DwvwAAIMLw0FcAcPC/AIBQ8NCx8MAAYPCgRgAQsfBvABBAsfDgcgAw4PCyAFDwsgCh8E8AAHHwdAAQ4PBB4CAAEMCwHwBgwPBg4PA3AGDw4CEAQf",
        "A/ADEfACEfADDA8ECw8IMAEeAiAODwEAAh4C8AEEDw0ACQ8LEAQPDiADDw4wAh/wAAsMHQsDEAENDwsBoAEMDwjQAi8JAAIJHw0ODwUQBw8IEAMP",
        "Dg0fCwXwAQMfDQ8KAXAEHwXwBAUfwB8F8AMDDgYwDQ8DAAQPDDAFDwsAAw8MEA4PA/ADDQ8EAAIPDkAGDwlABQ8L8AEKDwoNDw5wBw8L8AgFDwsA",
        "AwoMAQwvCwNgCh8F8AINLw0EEAMODwgQBQ8LEAYfBfACBh8FQAcPDg8JEAMNDw0C8AUJLweQCg8MEAUNCPAEC/8EDPADBw8MDw0BQANADg8BEAED",
        "8AMODwcPDgEQAw8NMA4PASACDw7gAk8NIAcfDAGQCC8B0A0PCzACCR8JIAcPCCAKHwkC8AQKL6sOHwPwAwEfA7AfBfADCh8FIA0PAwACDw4wBQ8L",
        "EAEDAAIPDtAHCTANDwQAAg8OQAYPCUAFDwvwAQoPBQAGDXAHDwtwA+AFDwsgARAECi8KAlAKHwXwAQ0PBwwfBhADDg8GAAUPCwACDg8F8AQIDw4C",
        "MAIvAiABDA8OAvAEBh8MoAEODwjwCAv/BAvwAwQvBLAODwHwBwovBCADDw0wDA8CIAEPDuABAwEAAh8BIAMODwtAAgsQAQ4PCQ8F0AkPBVAFDg8H",
        "EAgNCBAIDw0D8AYD/wAMAfAEDg8FsB8G8AQJHwQQDQ8DEB8BIAUPC0AFDwvAAh8LARAMDwQAAv8BC/ABCg8FIBZQBw8LYAQPBtAFDwtwAgofDgZQ",
        "Cx8E8AANDwMABg4HIAMeAgUPCgAMDwfwBgsPCkANDw1QCw8NAfADAx8CsAQfA/AHCg8I8AAHDwvwAwEfCDARYA4PAUAR8AAGHwcwAw8NMAsPBCAB",
        "Dw7wBA4PATADDg8HIAENDwgABQ8KAg8I0AcPBxARIAMNDwVABw8LARABAgHwAwwPBLAR8AUM/wAG8AUJDw4BAA0PAhAODwIgBQ8LQAgPCdAFDg8N",
        "AQAMDwQAAh9MDQ8OTA0PC/ABCg8FEAUfCEAHDwtQAQ4PCdAFDwuQAwwfCwEwAQ4PB/AADQ8DEAIDMAUPCwUPCgYPCvAHAh8DMAsPC1ABDQ8M8AQf",
        "UAYJBwUDAgEACQ8N8AcKDwjwAAcPC/AEDg8BMAofXh9OHwnwAAQPDUADDw0wCw8EIAEPDvAEDg8BQAQfAwABDA8NAQAJDwYADwvQBQ8JEAr/BQXw",
        "AwcPCfATCv8AB/AGCg8KAA0PAhAMDwMgBQ8LQAoPB+ACDQ8MAQwPAwACDw5ABg8JQAUPC/ABCg8FEAIMHwkwBw8LUAsPDAHQBQ8LsAgfDAIwBQTw",
        "AQ0PA4AJDwkPCg4NAfAIGQMwCg8JYAMNA+ABByANDwJAC28OHwfwBgoPCPAABw8L4AEGAxANDwIwDv8BCcABEAIPDkADDw0wCg8EIAEPDvAEDg8B",
        "UAgPCwEMDw0BEAwPBAAMDbABAAMPCxAICjkLDww5Cw8NOQoLBPADAg8N8BMJDwrAEfAHDA8FDg8CEAsPBSAFDwtADA8F8AABDA8KDQ8DAAIPDkAG",
        "DwlABQ8L8AEKDwUgAQofCCAHDwtABw8OAuAFDwtABgFQBA4PDgPwBg0PA4ABDh8ODwTwEAkPCvAJCg8EEAwPA0AIHwwKCw0OPwLwBQoPCPAABw8L",
        "4AYPBxALDwMwAQwPCEAODwFAAQKgBAwJIB8BMAMPDTAKDwUgAQ8O8AQODwFgDQ8NDwwBIA4PAQAKBJAEDQYAAg8McAUPCDAEDwnwBQcOHRwfvB0O",
        "B/ADBw8L8BYCHh8gCg8FIAUPC0AODwPwAQENLwIAAg8OQAYPCUAFDwvwAQoPBUAKHwYQBw8LMAMfBfAABQ8LMAgPDggBQAINDw4D8AUNDwMgEUAG",
        "LwlgAfAJBwsI8AkFDwgQCg8EUAUPDgEgAQIKDwvwBQoPCPAABw8L4AMPCxAKDwRABA8NQA4PAfACBQ8NIA0PAzADDw0wCg8FIAEPDtAEBwUCEA4P",
        "AWAHHwwBIAEPDtAFDwgAAQ8NcAUPCDAEDwnwAgIEAwf/BgcCAwHwAAYPDPAXBx8OIAoPBiAFDwtAHwLwAgMOHxACDw5ABg8JQAUPC/ABCg8FUAof",
        "BAAGDwsgAg4PCfABBQ8LMAYNHw4GQAENDw4D8AQNDwMgCh9OL24PC9AB8BcPDBAKDwVgCA8KQAIODwbwBAoPCPAABw8L8AAeEAoPBVANDwMwDg8B",
        "8AMODwIQDA8EMAMPDTAKDwUgAQ8O0Ag/DR8FAUAEDh8BMAMPDNACDwsQHyAECyoLDww6Cw8NSsAHDwsBAjAJDwiwAQIBCg8H8AAGDw3wGA0PDCAJ",
        "DwcgBQ8LMAEf8AQFDw4QAg8OQAYPCUAFDwvAAgEQCg8FEAEgAQwPDgEGDwsgDA8L4A4dDg8OHQ4CEAYNHwsBMAIOCwHwAAIBEA0PAwARCv8CC9AM",
        "H/4G4AwPAQAJDwsBYA0PBEAHDw4B8AMKDwjwAAcPC/AACw8CAAkPBlAHDwgwDg8B8AMLDwYQCw8FMAMPDTALDwUgAQ8O0AUJCgwOTw0JAQAGHw4P",
        "AzAEDwvgDQ4QDg8BEAX/Ag3ABg8LUAcPC+AKDwbwAAUPDfAYBg8LIAkPByAFDwswAg8O8AQFDwwQAx9NDg8OTQ4PC8AMfw0wAg4PCgYPCxAKDw0B",
        "4I8CMAYODw4EMAPwAgp/BgIBUAUPC2ABAtAM/wcO4AkPAgAIHwwBUAYPDVAODwrwAwv/BAvwAAgPBAAIDw4CEAEQAg8NMA4PAfADBw8JEAoPCzAD",
        "Dw0wCw8FIAEPDvADAQ4PCQsODwMKHwYIDwYwBQ8K4AoPAQAODwoQESAFDwgwBA8JIBHABQ8LUAYPDeAKDwbwAAUPDfATATAJDwggCA8HIAUPCzAD",
        "Dw3wBAcPCRAD/wEMwAsNHA4PDQwNDEAEHwoPCwAIDw0C8AACEAUPCxARQAINHwaABrAKDh0fHQ4GAANQBQ8L8AcCAfAEBQ8N4AcPBAAIDwwPDAFQ",
        "DQ8GQAcMA/ADC/8EDPAABw8FAAgfDAEACy4fPh8C8AMFDwsQCR8LIAMPDTAJCwUgAQ8O8AQODwEQAwEJDQMABQ8JMAYPCeAJDwMADR8HIAEQBQ8I",
        "MAQPCSAB0AUPC1AECQjgCg8G8AAFDw7xBAIDAqABDgggDA8FIAgPCCAFDwswBA8M4AcCIAoPBiAB4BHwAQoPBYAILwsDDw4D8AQFDwsgCgwDMAEL",
        "HwdQBA0PA+ANDwMQAQsOAUAFDwvwHQUPDeAGDwUABw8HCA8LUAYPDfALEWALDweAAfAABQ8GAAgPDA8JAAuvA/ADAg8NEAkvCxADDw2QAQ8O8AQO",
        "DwFAARADDwswBg8J4AgPBAANDwwPBQAC/wAL0AUPC/AICg8G8AAE/wgGoAkfCxEfAiAIDwggBQ8LMAQPC9AFDw4FEA4PAlAECQdABgoH8AUKDwWQ",
        "DB8LAAcD8AUFDwsQBC8HQAgfCCABCS8I4A0PAxABDg8JQAUPC/AdBQ8N4AYPBgAHDwgACg8HQAEODwXwEwsPB/AKBQ8HAAgPBwsPBBEQAw8NIAEC",
        "AfADAQ8OEAgPCQwPCQADDw2QAQ8O8AQODwFwAQ8NMAYPCOAHDwUADQ8DHhIPDrgJDwrQBv8MBvAABP8IBrAHHwwGDw0wCA8IIAUPCzAFDwrQBA0f",
        "CAQPDWAGDwtABw8J8AUKDwWQAx8L8AgFDwsgAwwfCkAJDgQQAg0fCwPwAA0PAyAFHwIwBQ8L8AgR8AMFDw3gBQ8GAAcPCAACDwcRMAkPC4AR8AgL",
        "DwfwCgQPBwAIDwcCDw1ADQ8C8AkfEAgPCAENDwYD3w7wBA4PAYAPDjAGDwfgBg8GAA0PAgUPCgEPDbADDwrQBg1MH0wNDw4sDg8NTA0G8AAEDw6A",
        "Ah8DYAECAcADDi8IMAgPCCAFDwswBg8K8AAIHw4PCGAFDwpABw8J8AUKDwWgCg8M8AgFDwtACB8MATACEAMODw4F8AINDwMwCw8JMAUPC1AR8AAH",
        "/wYN4AIFAQAGDwgQAwAMLx4vbi8K8AgLDwegEcAEDwgABw8IAAsNATAJDwbwCQ4NAQAIDwkABA8OBQ08Hw1cDdABAgEgDg8BMAIBIA0PMAcPB+AG",
        "DAQADQ8CAA0OAg8NsAMPCvAEBA8LQAgPCCAFDwzwBwQPDoACHwPwCAINHwQwCA8IIAUPCzAGDwrwAQUOHwMQESAFDwpABw8JIAECAeAKDwWgAh8D",
        "8AcFDwtQBR8MAUAEDg8LAvADDQ8DMAIfTh9OHwfwAAf/Bg3wAwYPCDAM/wIK8AgLH44vB8ABAxAHDwgABBIBIAYPCZAR8AEIDwkQCARQCA8I8AUE",
        "nw4DCr8I8AMMDwIABAIB/wAK8AQKDwVADA8DMAsPB/AGBA8OgAIfA/AJBx8KMAgPCCAFDwswBg8J8AIIHwsBAAr/BAXgCg8FsAoPCfAHBQ8LYAQO",
        "DwswBA4PCvAFDQ8DQAvvB/AAAfAEBQ8N8AMGDwkwAgFgDA8IUAEC8AgL3wfwAQcPCBAC/wMK8AEIDwmQAQ4PAvAEBA4NLB8NDA0OAwoPDh0fDi0O",
        "DwnwAw0PAiABDw64Cg8K8AMCDw1AAw8NQAIPDgHwBQQPDoACHwPwCAEODw4PBiAJDwsFAwIFDwswBg8J8AECDg8ODwsACg4tDg8OTQ4PDi0ODwXg",
        "Cg8FsAMPDgHwBgUPC3AEHwkQAg4PCfAGDQ8DQAUPDCAFDwtAAQIB8BUFDw3wAwYPCbAGDw4B8BALDweQAQIB8AEHDwgQAg8dLA4PDWwdDgrwAQgP",
        "CaAJDwjwCg4PAYAMDwLwCQ0PAiABDw2wAw8K8AAiCQ8GQAoPBlALDwjwBQQPDoACHwPwCAkPCwMfAxAKbw4IBQEABw8J8AEKDwoDDg8IQAUPCkAH",
        "DwnwAQEgCg8FEAEABAIBUA0PBUABAgGQCA4dDh8dHkAGHwUBDQ8K8AMCIA0PAxACEAEfAhAFDwvwBwIB8AQFDw3wAwYPCaABDg8G8BEMDwfwDgcP",
        "CIAKDwbwDAgPCRABDm0OH10eBPABDg8BgAwPAvAJDQ8CIAEPDroLDwrgAW8ODRwfCQcFBAMBAAUMB/AFBQ8OgAIfA/AHBR8DAAcPDQEABBYHCQsN",
        "Tx0PCfAABw8OAQAFHwUwBQ8KQAcPCfAAA58CC/8CA5AIjw5QCQ8OCw8M8AMCnwIQCw8HEAUPC/AHCv8HDvADBw8JoAoPDPASDQ8I8A4IDwiABw8K",
        "8AwJDwoQAf8DBPABHwGADA8D8AkODwMgAv8AC+AFCzwdDq8ODAoHBQLwAwUfgAIfA/AGAQ4PCCAMDwlwAQQGCQ0/DQcBsAYfBiAJDw4BIAYPCkAH",
        "DwnwAAMOfQ4CCQwNDu8DkBFgAQJQAQ0fDQHwAwIPDl0ODwIQBw8MEAUPC/AHCv8HDvADCA8KoAgOAvASDg8J8A4JDwmABA8O8AwKDwsgAgHgAQIB",
        "8AEfAYANDwPwCR8EMALQAQLwCQECAwQFBggKCw1fCvACBh8BcAMfBPAHAwowBQ4HwAEGCx8JwAELCTABDgYwBw8LQAgPCvAeAfANBh8G8BIDCAQQ",
        "Bg8L8AcR8AYB8AMCBAOwAfATGgfwDggMCIACDAsC8DUBGwKAGwTwCRQB8CkDBQkdAfACAhUBcAMcBPAOAfABAwbwBgFABAgGQAQIBvA9HATwFwYN",
        "C/D/8DYB8LkB8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//DfBAYE8LUBQAIgAwLgAQLw",
        "BAQGBfAQAkAHYAQGoAUE8AID8D0BCvAABwwNHg0H8AsDBgTwEgED8BMBBfABBwsMLQsG8AAFA3AJDwlAAQsMHQsF8AkUAfAPAoACHgEQAQTwCAgD",
        "8AgDCdAF4BESAfAEAQwDIAYOAxAMDwgBoAEIDgywAgRQCg8LoAsvDgwEwAcOARABDA8EUAwPDgcBYAIeAqABCwIQBA4LAWACEzAFDA0ODQsEwAgH",
        "gAINDh8OCwPwBQEODwbgDV8G8AABCgFgCA8LYAYOLw0H0AEKAxABCw0BIAYODw4IIAIOHw0I8AABDA8C8AANbwbQBw8LcAgPCEAEXwHgAQsCUB8C",
        "kAgNDg8ODAPABw4BgB8QAgwNMAMOHw0HwAYfCwLwBAILHwawCA8EwANfCvACDA8LIAwPCwADDh8OB4AHDi8GkAMODVAIDwqgDk8NsAMfCCAMDwtQ",
        "DC8OCAFADB8EkAENDwoQCx8NAVAIDwwgAW8EoAgPDgFwBl8M8AYJDw3gBgMBAAEKDwzgAQwPCWAIDwpgDA8tHwLACw8KEAQfCSAKPwQQBU8D4AMO",
        "DwrwAAYEAgEAAQkPDdAJHwNgCA8IQAIEAxEODwPgDQ8KUB8BkA1PCrACHwaADw4QAg4PByAGTwKwCz8I8AIHDi8MAZABDg8OArAGbwXwAQUfAxAE",
        "HwQQBg0fDAJAAw0vCQOgBh8GQAgPCqADAgEABR/ACQ8OARAEHwNABg8LCh8OCCAIHwawCB8DEAcfC1AHDwsgAh8CAAEJDwmgAw4PCHATARAEH/AG",
        "AR8F8AMCHwHgCR8DUAcPCWACMA0PBMAFHwMQBx8DEAQCAQkPCBASEAwPBfAABh8D8AUBHwHAAQ4PCmAIDwiQDA8D4AYfA0AODwGQBQMBAAQPC8AJ",
        "Dw2ADw4gBw8OIAIBEAwPBMADCi8LAdABCy8LBMADDg8LsAIDEQABDg8H8AILDwsgCg8KMAgfDgQgBy8JAtAJDw4BMAgPCuACH8ABDg8HIAsPCUAG",
        "DwoAAggODwEAAh8I0AwPDCAFHwhABg8LIAIPDiADDwywBx8BsAIf8AcJDwwwAhHADg8DABHADA8LUAcPCbAMDwTQCg8LIAsPCkAEDwpQCg8F8AEM",
        "DwrwBgwPBdAHHwJQCA8IkAwPA/AADA8LQA4PAUADCGADDwvAAQ4PBXAPDjANDwVQCw8E4AMMHw4DsAINHw4F8AAFHwVQAgGADQ8H8AIEHwMQBA8O",
        "ATADDB8GAAofDQPwAAEODwgwCA8K4AIf0AcPDSAFDw5ABg8KIAEIAQAKDw0B0AMfBCAIHwIwBg8LIAIPDiABDw3ADA8IsAIf8AcCHwMgCP8ECcAD",
        "HwRABw8JsAwPBNACHwMQAx8CMAIPDFAKDwXwAQMfA/AFCQ8H0AEODwhQCA8IkAwPA/AABB8DMA4PGDANDwZQAw8L0AcPDBABAgEgDw4gAQkPClAL",
        "DwTwAQcfDgOQAQ0fCgHwAgoPDVAcAXANDwfwAwwPCSANDwVAAQofDR8JAfACBg8OASAHDwrgAh/QAQ4PBBABHwQwBg8KUAIfBPAACQ8MMAwPCTAG",
        "DwsgAg8OMA8OwAUPDgGgAh/wCAsPCCAEH8wODw4MDQjQCQ8MQAcPDbsODwTgCQ8LIAoPCEAPDVAKDwXwAgsPCjAR4AgPCeAHDw5QCA8Nmw4PA/AB",
        "Cw8KMA4PDQ8DIAMPDgEgAw0FDwvQAQ4PBAAHrwoPDlALDwTwAgUODw4CgAwfCfAEAQ4PBTAJHwRwDQ8H8AMFDw4BEAkPCmAHHw4E8AUNDwcgBw8K",
        "4AIf4AkPCyALDwcwBg8KUAkPC/ABAh8EIAUPDjAGDwsgAg8OMAoD0AwPBqACH/AIBQ8NMA4PA2AHMAcPCvABAh8EMAf/AATgAh8CEAQPDkAOD1AK",
        "DwXwAgQfAhAC/wML4AEODwVACN8D8AEDHwIgDg8EDw0BEAIHDwkgCg8IDwvgCQ8JAAYMOx8rDAcODwJACw8E8AMDDg8MAWAJHwfwBggPCyAFHweA",
        "DQ8H8AQNDwUQBQ8NYAkvBPAFBg8OIAcPCiABYBEQAh/gAx8BEAgPCzAGDwpQDg8E8AIKDwogAQ4PBCAGDwsgAg8O8AQGDwwQAXACH/AJDg8EIAsP",
        "BlAHDwsgBQ8M8AIKDwowBw8JsAwPBPAACQ8IIA0PAzAOD1AKDwXwAwwPByAODw38AAvwAAgPC0AIDwiQDA8D8AILDwggDg8ACA8HAAEOCB4BAAMP",
        "CwMPC+ADDw4BUA8OQAoPBkALDwTwBAUfCVAFHwnwBwIfAQAEHwmQDQ8H8AQHDwsQAh8BQAUPDgkPDgLwBQ0PBhAHDwoQAo8IEAIf8AAMDwYQBQ8O",
        "MAYPCkAFDwzwAwMfAiAKDwcgBg8LIAIPDvAEAR8CAS9uH44PBdAJDwkgCA8JQAQfBiADDw3wAgMfASAHDwmwDA8E8AADDw4gCQ8HMA0PAUAKDwXw",
        "AwUPDSAMDwTwEQIfATAIDwiQDA8D8AIFDw4gDg8AAQ4NAAcPGA8GAAsPEw8L8AAMDwVQDw5ABw8IQAsPBPAFCB8DMAEODwvwCQwPBgMODwmgDQ8H",
        "8AQCHwEQDg8DMAIODwQACg8M8AUHDwwQBw8KEAIfTA4PBxACH/AABw8LEAIfASAGDwpACg8H8AQMDwcgBw8KIAYPCyACDw7wBQoPBwH/BgXQBA8O",
        "IAUPCzAEHwgwAg8O8AMNDwYgBw8JsAwPBPABDA8FEAUPCjAMDwJACg8F8AQODwMQCQ8G8BIMDwYwCA8IkAwPA/ADDQ8FEA4PEAgPBh4RDwsFDwkA",
        "Aw8L8AAIDwlQDw5ABQ8KQAsPBPAGDQ8MMAcfAvAJBw8MDg8JsA0PB/AFDA8FEAsPBjAMDwcQAQ0PB/AEAR8DAAcPChABDw5ACA8HEAIf8AACDwwg",
        "Dg8DIAYPCkAODwLwBAcPCyAGDwsgBg8LIAIPDvAFBg8IAAJwAh+AAgHgDg0BEAMPDSABDg8JQAEf8AMHDwsgB/8ABPABBg8HEAIPDTAMDwIKDw4d",
        "Dg8OHQ4PCeAJDwkQBw8I0BHwAgcPCjAI3wPwAwgPChAODxACLwUQCw8ODQEAAw8L8AADDwwAAwsqHyoLAgMPDEALDwTwBgUfBBABDg8H8AoELwnA",
        "DQ8H8AUHCgEQCQ8IIAYPDDAEDw4B8AQKBxAHDwoQAQ8OQAgPBxACH/ABCAEgDQ8FIAYPCjADDwzwBQEJASAFDwwgBg8LIAIPDvAFAQegAh8H8AkG",
        "ATAfASADBmAfAQAR4AIKASAHDw27Dg8E8AEBBjAODzALDwMKrwngAw0CEAb/AQXwAgIKATAIDw2aDg8D8AMDDAIQDg8gDQ8JIAgfAxADDwvwAQkB",
        "AAOfAgGPBPAHDA8KEAYPDfALAR8I0A0PB/AFATAIDwkgDQ8DQAsPCfAIBw8KEAEPDkAIDwcQAh/wBgsPByAGDwowBw8MA/AKAw8NIAYPCyACDw7w",
        "EgIJDg8NBfAJBA8eH84fDh8J8AUHDwmwDA8E8AcMDwIgCw8DESAKDwUQIfAAASAEHMsODwXwCQgPCJAMDwPwCA4PARAJDwMgBA8JIAMPC/AEAw8K",
        "UAsPAgAfTQ4PBPAHBB8BAA0PB/AMDQ8E0A0PB/AKBg8LEAUPClADHwLwBwcPChABDw5ACA8HEAIf8AYJDwggBg8KMAsvCAHwCAMPDiAHDwsgAw8O",
        "8BQBCB8KAfAHBP8HCfAFBw8JsAwPBPAHCg8DIAsPA0ALDwXwGQoPBfAJCA8IkAwPA/AIDg8BEAcPBiACDwogAw8L8AQDDwpQCw8CAA4PAjALDwTQ",
        "BglwDQ8GAw8OAfAIAiALDwbQDQ8H8AoFDwwQCw8DYAsPCPAHBw8KEAEPDkAIDwcQAh/wBggPCSAGDwowDg8HDg8NBPAHBA8OIAgPDCADH/AWAw0P",
        "DQPwBgECEAkPB1AEAzAMDwQAEfAFB/8ABfAHCQ8EIAsPBEALDwwB8AgCAdAKDwXwBQMPDQAIDw2cDg8DAB8C8AQODwEQBQ8IMA8MIAMPDPAEAw8K",
        "UAsPAgANDwMwCw8EwAYfBWAJDwoHDwkgBAfwAgELDSAJDwfQDQ8H8AoEDw0AAw8McAQPDgHwBgcPChABDw5ACA8HEAIf8AEBBCAHDwogBg8KIAIP",
        "DAACCx8I8AABAzADGiACEyADGgEAAfAUAQkPDgTwAwNABw8IQAIODwQgDA8E8AMCMAcM2wwF8AcIDwYgCw8EUAcPDQLwAgEwDf8BBfACAQUAAw8N",
        "AAnfBAAfAeATIB8pCw8NOR8pCg8M8AQDDw1aDg8CAAwPBDALDwTQDA8NYAUPDQsPBRAEHwXwAg4PAhAIDwnQDQ8H8AUFCiAD/wEG8AIJBhAHDwoQ",
        "Ah9MDg8HEAIf8AACDQ4CEAYPCyAGDwogBA8JIAgPDgHQAQwOAfAECwwC8AAKCDAOzS8F8AEIDwQwBg8KMAEMDwwBIAsPBfACBg0B8BYHCzAHDz4f",
        "BGAGDw0B8AACDQMgLLssBfABAg0PAwIPDQARsAEQH+ADDg0BEP8DDfAAAw0CAAOfAgAMDwQwCw8E0AIfBlABHw4PAiALDw4C8AELDwYQBw8NAsAN",
        "DwfwBAcfBhADH10fTQ4MAfABCQ8OAgAHDwoQAo8IEAIf4AMNDw4DEAUPCyAGDwogBw8HMAYD0AIMHwQQBwwKCQgHBgUEAgFQBx8E0AEKHwIgDu8N",
        "AvAACB8IMAQPCyABDA8NATALDwXwAQYfCAEDAfACAQIBwAkfBiAGbwVwCA8M4AMODwrwFgQODw4EAg8N8AIf0AQODw0BEAEwAQ8LMA0PQAHgAw4P",
        "CgADDwpQCw8CAAsPBDALDwTgCQ8NYAwfDTABDQ8L8AEHDwkQBh8NA7ANDwfwAgEJHwoBEAIfUAwPBPAHCh8JEAcPCiABcAEQAh/QBg4PDQIgBQ8M",
        "IAYPCiAJDwXwAwQODw4EIAqvDgwLCQgfBtACDB8FMAIRkAQBAAHgAQofCEADDw0gCQ8NAkAKDwbwAAgfDAID/wYFoAIMHwgwBg8IMBEAAw9dHwnA",
        "BQ4PDAEABgJADA0FEAYNC0ABBsABCB8MAgADH/wCH8AGHw0CcAEPDDANDwHwAwQODwwBAAMPClALDwIACw8FMAsPBOACHwVQCh8JQAQfBvAAAw8L",
        "EAUvDgOgDQ8H8AEFDR8HMAIfUAwPBEACAdACDB8IIAcPCuACH7ABCx8LATAEDwwgBg8KIAsPBPABAQgfDQIwAwgfBwYHCAkKDA1fCNAEDg8OBFAH",
        "DgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8G0AIMHwoBAAMODWwNDw58DQ4FkAcfDgVABg8IQAQIA48EoAEJHwsBAAYPDQIwDQ8EEAYPC0AI",
        "DwigAg0fCSAE/wYBoAgfDAGQDwwwDA8B8AIIHwsBEAMPClALDwIACg8OPR8E8AALDwtQCB8HUAkPDgHgAQ8NEAQPDAkPDgOQDQ8H8AABDg8MA0AC",
        "H1AMDwQwCA8JwAUODw4FMAcPCuACH8AMDgZQBA8MIAYfDgwJDQ8D8AEFHwgBYAcPDQJgAQYfCdADHwsCYAwPBSAEDw0QAQ4PA+AJDwwDIAgPDgMC",
        "/wAHwAIODw4GwAQPCvAFCQ8MAlAFDwkwAx8EAgFQAbAGHwcgAQsPDAEgDA8DEAUPCjADHwSwCw4EQAEQDQ8DMAgPByAHDwgQAaAFHwoBIAECATAB",
        "Dw0gAQwPAjABAqAFHwgwA58CAAp/BPAABR8BQAcfBVABDg8I8AAODxAEDw0ACg8OAoANDwfwAQQGYAIfUAwPBDACDg8DsAUPDAJABw8KAAIBkAIA",
        "Ah/AEmAEDwwgBg5fDgoGAuAHA5AIDw0BUAMODwjwABdwBA8OMAgPCSAHDwzwAAZAAg0PDQMNzB0I0AgLAtAEDwrwBQEGcAUPCUALDwzwBgkDUAsP",
        "CSAMDwMQBQ8KIAENDwjAEYANDwMwCA8HIAcPCOAJBkAD/wYBoAgFQAMaGR8ZGgIACg8GMAsPBPABDg8GQAUfBGAIHwLgDQ8BAAQPDRAMDwwBcA0P",
        "B/AKAh9QDA8EQAcPDMAEYAcPCgALvxIf8AYEDwxQAgQHCQ0/DAYB8AkKDwtABB8H8AsLDwcwDA8FMA0PBfAGAg4PCfAYCAxbDA8OWwwNBPAGBQ8J",
        "QAIfBPANAQ0PBBAMDwMQBQ8KEAEMDwvwCQ0PAzAIDwcgBw8I8AYCDQz7AgwNAfAHDw5QCg8GMAsPBPABCw8KQAUfA2ABDg8J4A0PAgAEDw0QAx8E",
        "cA0PB/AHAgEAAh9QDA8EUA0PBfAEBw8KAAsOnQ4SH/ADARAEDwygAgYMHwvwAwNQAQ0PCDABCAbwCwUPDgEgAw8OATAGDwzwBwMfBPAXCf8CBfAD",
        "Aw8eDw49Dg0IDwpwEfAEBA8MEAwPAxAFDwoQDA8MAfAEAjANDws6DA8HIAcPCPAMARRAAQQD8A4PDlAKDwYwCw8E8AEHDwtABB8DcAkPDeAGBBAD",
        "Dw0gBgSADQ8H8AYCDQsAAh9eL14fDfACAgAHDwrgAh/wAgYMAQAEDwzQAwoB8AIIDgJQBB8D8A4HAQADCgYwCQ8JQAEODwTwAwkHEAcPDQHwAAHw",
        "AQIJEBFQBA8KYBHwAgEDnw0BrwfwAAUEIAoFEAwPAxAFDwoQBAoB8AQDDgYgDX8IIAcPCPAEAwZQAR8BMAUPC/AHCCEgDw4gAQIACg8GMAsPBPAB",
        "ElAEHwJwAwbwBAMPDdANDwfwBQINDw0BA/8DCfABCQ0BBw8K4AIf8AEGHwYABR8LCQgGBAHwDAcfBgoePR8OjR4K8AEIDwtwAQUCUAoPC/ACCB8D",
        "EA0P7h8O8AACDQ8IgAQPCvAJARsBAgEQAg8IIAIACR9eHwfgBA8OEgEwDA8DEAUPClABAvAAAg4PDSANDwNAESAHDwjwAwMODwVQH0AFDwrwBgcP",
        "CwqfCwAKDwYwCw8E8AkEHwLwDgMPDjACAXANDwcQAQIDAtAEDg8NAQARYAwPBGAC8AEIHwUIDwrgAh8B4AYfCRAFfw4LCAQB8AYHHwgACv8ECvAA",
        "CB8HAAsODQwLCggHBQQCQAQKA/ABCB8HIAX/Ag7gAg0PDgMEDWwNDw58DQjQAQsfAzAIDw1AAw8OYBHQBA4PCwAN/wXgAg0PDgMgDQ8DkAcPCPAC",
        "BA4PDAYNDDsfSwwPDiscDQTQBh8KCQwrHysMCgAKDwYwCw8E8AkEHwLwDgMPDjAL/wEJwAcfDAGgDA8E8AgJHwgACA8K4AIfAcABCR8JIAESAwUH",
        "CQwOTwsGAfACCB8IEBFgBQ8OAWAR0AEKHwcAAr8MCgcEAfABAQofB0ANDwfQAQLQBQ4PDQIABP8ECcADDQ8OBDABDg8FUA0PBPAFBR8KEBxrDQ8N",
        "ewwN0AQODw4EMA0PA5AHDwjwAQcfCwEG/wYEwAcfClAPDlAKDwYwCw8E8AkEHwLwDgQPDjAL/wEJsAQfCgGwDA8E8AYCDB8HEAj/BAHACx8GwAIG",
        "CQ0/CwXgCh8HoAENDwfwBwMNHwYQARIDFAUHCAoMDV8NCQTQCx8GUAcPDfANCB8LARABAgFQBQ8KcBGwBh8MAkAJDwxgCA8J8AQJHwmgAQ4PBPAH",
        "BR8NA0AN3wnwAAofCRABAgEwH0AFDwowAQIBoAEKHwpgDw5QCn8E8AkEHwPwDgQPDjACAdABEsAY0A0PBfAFAQ4PDgQgCR7tHg8CwAMNA/ACAgcN",
        "HwrgBg8GsAgPDfAIAw4NA+ABAwUJDB8OAtADDgRgAh8E8AwEDwjABQ8L8AYCDAdQAx8EYAUPDfAECQ4GsAoPCvAIAw4KAVANzA0J8AAJDwaQH0AF",
        "DwvwAgELDgZgAR9QCw9eDwXwCQUfBPAOBh8B8CMODwbwBgQJAfAvBQjwAQLAAQkE8AkDAfAFAQYE8AodBvANAtAGDgvwEAcIcAMOCwHwBAKwBA8O",
        "AvAJAvAZApABHwEwBg8M8AMBAnABGgFAAfASARMB8P/wAgHwcQIE8EARUBHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8CwR8BcR8P/wjAcODPAOHgXwFwoNCQABDAXwEwUfoAcPDvAJDg8FAAHwBBHwCgMNHh8NB/AOIfAOAVADBwHwDwJQ",
        "BQHwJhHwAwRwBQ4NoAEeA/ApAfAKAvAPIfAFAwkCkAYPDLAFBPAADg8E0AsOLwsC8AIKDwkADB8IgAYMDh8ODAgB8AAEDw4wEUAFDw3wCQ0PBAP/",
        "BgnwCgdvB/AKBA4/DgfwCwYNATABDQ8OB/ANAw4GMAYPDQKgBAwOHw4KA7AFDPABBQ4/DgjgBg8GYAUPDqABHwPwBgENDi8MBPAKAw0CUAUDAeAE",
        "DwgBoAELAnACCAwNDm8ODQwKBdAMHwkCcAUPC4ABBg0PDfAADQ8EEAIFgAFfCfACCQ8IAAMMHwpgAX8K8AAEDw0gAx8CMAUPDBABDQ4PDgnwAQwP",
        "BAP/BgnwChUDAgEDDA8N8AoHbwHwCQQfCjAEDS8NBPALDA8OASAIHw0BkA5fDqAEHwfwAAhvBNAMDw4BUAT/AALgBFAEXwygAwoBoAEODwlABC8O",
        "DAsJBwUDAWAMDw2wDA8JYAEO/wAJsAIJPwdgBQ8LcAcOLw4E4A0PAwABDA4DcAEEAgEACA8L8AIJDwcgCB8IUAIPDgIgBR8B4AMPDSACH0AEDwwQ",
        "BE8E8AAMDwMBAgEACA8JoAsPBgAR8BADHwLwCRQCAQAEHwLwCgsfBUAFDC8JAfAJAx8IMAQfC4ABHwcRBA4PBKAMDw4B4AQDAgEAAQ4PB9ACDg8J",
        "UAT/AALQCA8LAzACBAIBAAQPDoADCx8KsAgfAzAFDq8NCwkGBAYfBLAIHwNQBB8IAxFAEQMFCx8CwAEHDh8MA0AFDwtQAwwfDgoE8AEMDwMAAQwP",
        "DQGwBQ8L8AIJDwcwBx8FQAIPDUAMDwTgAw8NIAEfQAQPDBABAwEACw8G8AAMDwMwCA8JoAsPBvAUDg8F8AEBCKABHwOgCALAAQ0PDWAFDR8MAvAJ",
        "Bw8OATAFHwdwAR8CIAoPB6ACDg8I8AULDwfgBR8DQAQPDqABHwLAAQovCgFgAR9wBy8OCMAMDwtAAw8OAwIEBQcICgsNbwrQDA8LUAUPDdANDwfg",
        "AQgvBjAFDwswAQkvCAHwAwwPAxACDg8JsAUPC/ACCQ8HQAkPDgEwAg8NQAoPBuADDw0gAR9ABA8MUAoPBvAADA8DMAgPCaALDwbgEfADCw8IIBGg",
        "AgwPCpABHwOAAgwPDAHAAx8HYAEJHw4E8AkNDwlACg8OAWABHwIgBw8JsAcPDgLwBAsPB/AACw8MQAQPDqABHwLgAgkfDQNQAR9QAgwfDQcB0AQf",
        "BEAHDwuAAgQGDQ8OAtAEHwNABQ8M0AgPCvABAgsfCCAFDwsgAgwfCQLwBQwPAyAEHwQgAmAFDwvwAgkPB1AMDwgwAg8NQAgPCOADDw0gAR9ABA8M",
        "UAoPBvAADA8DMAgPDasODwbgBP8LB6ACDB8LAXABHwNwBQ4fDgTQCA8OAXAEDg8OBPAIBh8CMAEODwdgAR8CIAYPCsANDwlAIbALDwfwAAIfBTAE",
        "Dw6gAR8C8AEDDB8GQAEfQAMODw4H8AILDwtQDA8FkAIfBvAACw8KQAUPDNAFDw3wAwcfChAFDwsQAw4PDQTwBwwPAzAJDwwgDANQBQ8L8AIJDwdQ",
        "BQ8OMAIPDUAHDgfgAw8NIAEfQAQPDFAKDwbwAAwPAzAI7wbwAA4f/gIfLg8HsAEKHwtwAR8DYAcvCQHgAQ4PCYADDg8OA/AIDQ8IQAgPDWABHwIg",
        "BQ8LwAYfATALDwiwCw8H8AEKDwwwBA8OoAEfAvADCh8GMAEfMAUfDALwAwMfA0AEDw4BgAsPDPABAx8CMAUPDNAEH/AEAw4PCgAFDwsABA4PCwHw",
        "CAwPAzABDg8FAAMPC1AFDwvwAgkPB2ANDwUgAg8NQAMB8AADDw0gAR9ABA8MUAoPBvAADA8DMAgPCaALDwbwAAoPCfABAx/wAwgfCGABHwNQBx8O",
        "BfACBh8CgAINDw4C8AcGDw5AAh8DUAEfAiAFDgjQDQ8HMAoPCLALDwfwAQIfBCAEDw6gAR8C8AQIHwYgAR8gBB8K8AYKDwpQCg8IcAcPDgLwAgwP",
        "CDAFDwzQAgwF8AUCDg8IBQ8KAw4PCPAFBAggDA8DQAcPDAAJDwdQBQ8LwAELIAkPBxADASAHDwogAg8NQAPABCADDw0gAR9ABA8MUAoPBrALIAwP",
        "AzAIDwmgCw8G8AAGDw2QAghAAR8C8AMKHwVQAR8DQAYfDQPwBA0PCZACDg8M8AgODwVADQ8HUAEfAiAR4AcPDTAKDwiwCw8H8AIKDwogBA8OoAEf",
        "AvAFBh8DEAEfEAIODwzwBwMfAkACHwJQAx8F8AMFDw4wBQ8MYAUNDh8MBfAJAw4PCg8LDQ8I8AUBDg8CEAwPA0ABDg8EDg8BIAMQBQ8LwAsPBhAJ",
        "DwcQCw0DEAIPDiACDw0wBA4IoAEOBxADDw0gAR9ABA8MUAoPBqAJDwYQDA8DMAgPCaALDwbwAAIfAnABDQ8JQA4PBPAECw8OAkABHwMwBR8MAvAF",
        "BR8BkAQfCfAHCA8LQAgPC1ABHwLwBAEODwUgCh9eDwwwCw8H8AIEHwIQBA8OoAEfAvAGCQ8MEAEfEAwvCwHwBgwPB1AJDwpAAQ0PCfAFDQ8FIAUP",
        "DGAIXwLQAgGABE8IkAECoAoPChAMDwNQCA8ODwkgAg8KAAUPC8AHDw4QCQ8HAAIvCBAODwEQAg8NIAUfDKAGDw4BAAMPDSABH0AEDwxQCg8GoAcP",
        "DRAMDwMwCA8Nqg4PBvABDQ8GcAsfBEAMDwbwBAENDwxAAR8DIAIODwwB8AcNDwWgBh8F8AYCDwtABA8OUAEfAvAFCQ8JIAqPCzALDwfwAw0KARAE",
        "Dw6gAR8C8AcNDwgAAQ8OAAgPCgMNDw4E8AUGDwdQAQ4PBDAJDwzwBgcPCyAFDwxgAwIBAAEMDwfQ/w4BkAIODwIADA8DUAMvAiAFDwoABQ8L0AwP",
        "BgAJDwcQAgkfDAILDwQQAg8NEAcfCgGwCw8IAAMPDSAB/wIGsAwPBQAMDwMwCO8G8AEKDwlQAQsfBVAKDwjwBQQfBTABHwMQAQwPDQHwCAYHsAMf",
        "DQHwBgZQAh8BQAEfAvAFAwkwCg8IQAcPCzALDwfwAwMwBA8OoAEfAtAEDm0OHwMBDw4CDwwBEAkfB/AEAQRwCA8MQAUC8AYBCwIgBQ8McAEgBg8L",
        "0B++H74fAaAHDwgADA8DYA4PCjAJDwYABQ8L0AQPDAAJDwcwAwwPDgwPBhACDw0BCh8I0AIPDgEDDw0gAg1cDQ8ObA0GsAQPCwAMDwMwCA8JoAsP",
        "BvABBw8MQAELHwVgCA8K8AYJDw0wAR8DEAkPDgLwFgUOLwjwDg4PA0ABHwLwCwoPCEAHDwswCw8H8AgE/wAC0ASfCgABDw0KDgIwBh8I8A0BHwTw",
        "EgWvIAMPDdABsAUPC8ABsAEODQAMDwMABAMgAx8GMA0PAQAFDwvgDA8CCQ8HEAIgCC8IEAIPDg0PDgTwAAkPBgMPDRACcAQPDPAGDA8BDA8DABIA",
        "CA8JoAsPBvABAx8wAg0PDgRwBg8L8AYBDg8GIAEfAwADHwXwFggfDggfAvANDQ8FQAEfAvALCg8IQAcPCzALDwfwCAX/AAPQEXABEAEvB1AGHwbw",
        "BQECAUAJDwygEfAFBR9tDw4gAR/wCwUPC/ALBw8EDA8DAAsOAxAKHwkgAw8LEAUPC+AEDxgPBwAHDQIgAw0PCRACLwoB8AECDwwDDw0QDQlgBA8M",
        "8AYGDwYLDwMACw0CCA8JoAsPBvACHwMgAQoNAoAFDwzwBwcPDSABHwIACw8J8A4DUAILHwwCAAwPCvANCw8GQAEfAvALCg8IQAcPCzALDwfwCBHQ",
        "AfAMAR8OAWAJB/AGBP8GBfAFBQ8MUAIPDjAfAvAAAQJwBQ8LgBHwAAEPCAwPAwQPDBAEDw4PDCAIDwYQBQ8L8AANDAgPBwIODwMwBQ8KEAIfBvAE",
        "CQ8EDw0ABg8LABEwBA8MUAHgAQ8KCw8DBA8NAAgPDaoODwbAESANDwbwAAMPDjAB8AIBDg8EEAEfAgUfBfANBw8FMAYOHwkgBB8C8AQCYAoPB0AB",
        "HwLwBQEEMAoPCEAHDwswCw8H8AICByACAfATAXABHwdgEfAEAQUABP8GBfAAAzAFDwxQAg8OMA0PA/AABv8GB/ABCw0LDwQNDwMQDA8EDg8BEB4B",
        "EAUPC/AABw8JDwcKDwdABQ8LEAIPDfAFAw8HDw0BHgEACe8B4AoOCg8EDQ8DAAjvBsAKHx4v/gEfHh8L8AMJDwkQAR8BDC8H8AkKEg0fBAABDB8O",
        "BUAMDwnwAwQOBlAJDwhAAR8C8AQBCw4CIAoPCEAHDwswCw8H8AEEDg8EAAINDgbwEgz/BQLwAgEMDgIBAgFgCg8IcAECAeAKDgEgBQ8MUAIPDjAM",
        "DwTwAAQfbA0PDnwODwbwAQUPDA8LDwcQCA8KAAsPBAAEDwkgBQ8L8AACDwwPDA8MIAECAAQPCxACDw0AAQPwAw0LDw0KDwUQCA8NmwwfAeAFDwwP",
        "DA8IEAgPCaALDwbACv8OC/ADAw8OAQABHwUPCwkfCfAGAQsPDAACDQ8OAgAJDwoBUAUPDgHwAQYfDlAJDwhAAR8C8AMBDB8GIAoPCEAHDwswCw8H",
        "8AAGHw0CAAMMHwmAAwoNLg0MBeALDwz7AR8B8AECDR8FkAoPCPAIAQsfBSAFDwxQAg8OMAsPBvAABA8NYAUPC3ALDwbwAQE/CxAEDw4CAAgPBhAS",
        "IAUPC/ABDC8NASAFDgUEDwsQAg8NAh0B8AIHHh8IIAgPCJABH/ABPwsgCA8JoAsPBsACASAGDw2QAVAfAhABAvAEDQ8FAAEfCg8EAAcfCfAEAw0f",
        "CBACDg8MAQAEgA4PB+ABCh8NA1AJDwlAAR8C8AICDR8GMAoPCEAHDwswCw8H0AEKHwsBMAcfCHANbwjgCw8F8AEfAfAABA0fBaAKDwjwBwMMHwUQ",
        "BwAFDwxQAg8OMAoPB/AABA8NYAUPC3ALDwbwAgwfDAEQDA8GEAYPCGAFDwvwAQcvAzAKDwcEDwsQAg8NAAwPCfACAi8MMAgPCJABH/ABCx8NASAI",
        "DwmgCw8G8AIEH4ABDQRADg8D4AEEYgoPCgABDx4LIAYfCvACBx8OBTADHwmgCA8N0AUOHwoBYAgPCUABHwLwAQYODw4EQAoPCEAHDwswCw8HwAMO",
        "HwdgBh8DYB8FEAEDBAPgCw8F8AEfAeAHHw4EsAoPCPAGBx8NAxALDwoGnw4wCg8H8AAEDw1gBQ8LcAsPBvACCB8EIAIIIAUPCmAFDwvwAQQfCDAB",
        "HwIEDwsQAg8NAAMfA/ACDQ8OAjAIDwiQAR/wAQgfBDAIDw2rDg8H8AICHwJwCw8OATANDwTgBK8RLwUwBh8J8AANHwsCUAYfBJACHwOwAQ4PDgWA",
        "CA8KQAEfAvAABx8LAlAKD24PCzALDwfQHAOACQ8KYB8D8AULDwXwAR8B0AQfDALACg8I8AUCDg8KASAGHwwebQ4PMAkPCPAABA8NYAUPC3ALDwbw",
        "AgQfBHAEDwwED14fHgvgDg8HMAYPCwAEDwsQAg8NEAkPC/ACCQ8NQAgPDawf8AEFHwMwCe8H8AIBHwRgCh8FQAwPBeAEnwgAAR8NUAcfCeAGDgaA",
        "Cg8NoAwPCMAECAGQCZ8C8AELB3ALjwwwCw8H0AGgAh8BUB8D8AUL/wUB4AoJ4AoPCPAGBgVQCQ8OAtAIDwnwAAT/BgbgDi0fDh0LQAMPDQSvC6AN",
        "Dh0fDg0OCgANDwUABA8LEAIPDRABDg8EwA8OHQ4fHR4ACO/QCAIAAx8DAAEGAAQCMAwPBUABE/ADDg8FUAofBlALDwbgEXABEAEfCWAJHwfgAZAC",
        "Dg8HkAgPDfAFAwsKEAoPfg8DEAULCfAGAYABMAsPB/ALDQ8FUB8D8AULDw37AAwfAfAIAhFACg8IYAEC8AYMDwrQCA8J8AAEH2wNDw58Dg8G4I8L",
        "QAIfEUAFDwsAAQKgDX8LBQ8NEAQPCxACDw0gCA8LwK8ACA8IkAEf0I8OYAkPCPALDA8HMAEKHwZgCw8G8AwBHwVwDA8NAfAKBw8OAoEEHwPwBAMP",
        "DvAABw8L8BULDwfwBAELAjAKDwdQHwPwBQsPBfABHwHwCAv/A/AGAx8EwAgPCvAABA8NYAUPC3ALDwbgASAMDwMQAQIBIAEfAVAFDwvQASAJDwcQ",
        "AQwPBxAEDwsQAg8NIAIfA7ABIAQPDSABAAgPCJABH9AODRwODw0MHWAGDwvwCwoPCDAMHwVwCg8H8AwBHwJwAwwB8AUHBkAN3wjwAggHAw8O8AAH",
        "DwrwAQINAvABCw8H8AMBCw8MMAgPCFAfA/AFCw8F8AEfAfAFCQQAC/8D8AIBBiAJDwvABw8K8AAEDw1gBQ8LcAsPBvADDA8DIApvAlAFDwvwAgkP",
        "ByAIDQEQBA8LEAIPDTALDgXwAAQPDUAIDwiQAR/wAgwPAxACAVADDw5wIfAACQ8KMAMNBIAKDwjwDAEfAvAPCQ8OAjAGzw0C8AEJHwUPDvAABw8K",
        "8AACDQ8L8AELDwfwAgELHwUwBw8JUB8D8AULDwXwAR8B8AQJDw4hUAoPCHAC8AILDwYQAQ7/AAvwAAQPDWAFDwtwCw8G8AMMDwMgCg5NDgRQBQ8L",
        "8AIJDwdwBA8LEAIPDTADAfABBA8NQAgPDqwfAfABDA8DAAL/BQnwAAgPC/AACQ8J8AwBHwLwDQIMHwhAAQ4PB4AR8AABCh8IAg8O8AAHDwrgAg0P",
        "DhMC4QsPCAECAdACDR8FQAcPCVAfA/AFDP8FAfADCR8IgAoPCPAKCx8FIAj/AAzwAAQfbQ4ffR8G8AMMDwPwAgUPC/ACCQ8HcAUPCxADDw3wBwQP",
        "DUAJ7wHwAQwPAwACDw5tDg8OfQ4J8AAH/wQK8AwCHwLwDAYODw4EYAgPDfAKBA0fBgADH/4BDwrQBQ4PDQIADf8FA8AFDg8OBFAHnwPwBQwNXA0f",
        "jA0OAvABAgsfB5AKDwjwCAEMDw4FMAEfA8AB8AAG/wYH8AMNDwPwAgUPDPACCQ8HcAUPDBADDw7wBwQPDUARMAkPCVAB8AIMDwOgCg8I8AoHD/4D",
        "C/AMAx8D8AoBDB8LAnACHwTwCAQfDQQQA/8ECsAJHwwBEA3/BQPADA8NAmAHnwPwDQEfA/ALAw4PDgagCg8I8AcFDg8OA1AJDwrwDgEC8AQR8AMN",
        "DwTwAgYPDPACCQ8IcAYPDRAEH/AHBA8OoAMfAfAIDA8EoAgPCvA8BB8F8AsKDgWgDQ8K8AkLCgEwAfADAcAIDwgwAgHwAgECAcACCAFwAYAB8A8K",
        "DwrwCwENDAOwCw8J8AcHDwsBYAUfAfA4Dg8F8AIGDAvwAgkNCHADFxACF/AHBR6wHgXwCA4PBaAHDwzwPAIXAvAMAbAJDArwMwPwTgUMCQHwCwLQ",
        "CgwI8AgEgAEMCQLwmwLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//CIEfBCIfAS",
        "AQTwGwEWAfAAARYB8DMIAbAR8AAB8AsBArABGgFgBgoFEAkKA3AaAvAAGwTwARsC8AcDIAsKBcAFCgHwBAELLQwFkAHwAAEG4CECAfAQBh4B8A0C",
        "HwNABgTAFPAABR8BAAYgBgHQBPABCw8JEAEIAeACBbALDwoCoAEIDA5PDg0MCAHwAAMfA/AAAx8C8BABDR4fDgsC8AkKDw0BgA4/DAOwAx/+CR8O",
        "wB8BYAoPBxAMDwRwHwLwAA0PBfABHwLwBgQPBwAGLw4IAmACCA4fCNAMCQMgBF8BYAEJDgHQAQsPBcAHTw4I8A4FDw7wDgEfAQMMAQADHwoBgAEJ",
        "DwwB4AQfAAkPBQAHDw4IAZABCg8E8AAKDwgQCQ8OB8AGDg8CkAQOLweQCL8NAeACHwTxAAQfAeAHDQnQBG8L8AkHHwwBYANfC7AD/w0OwL8GEAy/",
        "AfAADP8FAeACGDAJHwcAAwcMHw4IASABCT8LBsAFLwwGAAMEAhEODwJAAQgOHwbQBB8OAbALbwPwAAMIAZAEDw2gAgkH8AEfAQ4PCQAEDR8NBGAC",
        "DB8OBOADDw4ACw8OAQkOHw0FcAQOHwzwAAkPBwABCA4fDQOAAQsvB6ABCA4fCwFwCw8LA0ECAwcfBeAB/wYB4AcPCkAICQNQAwUDIggPDfAKBR8J",
        "YAIEAgEABw8NsAECAbAfsAECwA4PfA4PBhALDw18HwHwAAsPDv0BHwHgAw8OQAcfBSADCh8NBAEHDh8LBQHgAgcLLw0HASANDwMgAQgOHwwE8AAG",
        "HwqwBAMCAQACDg8F4AENDw4HAXAEDw2AAgovA/AAHwAFHwMQBw4fBkAEDh8KAvAAAw8OAAIODwgAAQcOHwoBQAgvCAHwAAkPByABCA4fB2ADDR8L",
        "A9ACCx8OA2ALDweACg8J4AH/BgHgBw8KQA0PBLAEDw7wCwYfBaADDw7wCx/wCw4PAWAKDwYQCw8EcB8B8AALDwXwAR8B4AIPDjAHCAkPDgIwAwwf",
        "Dh8KA/AFAQULHw4GEA0PAwACCA4fCwTwAwofAvABDA8G4AMLLw4FYAQPDWABCT8MBPAAHxALDwsgAgwfByAEDg8OBfACAw8OEAcPDgEQAQkfDQIg",
        "CR8MA/ACCQ8HQAIMHwpABA4PDgbwAgcfDgNQCw8HgAYPC+ABHwPwAAMfAeAGH04fBLAEDw7wDAoPDaADDw7wCx/wCw4PAWAKDwYQCw8EcB8B8AAL",
        "DwXwAR8B4AEPDjANDwMIDwxQCy8E8AICYAMJHwkADQ8DBS8JA/AFAQ4PCfABDA8G8AECCQ4fCwJABA8NUAUNHw4IAvACHxADHwMwCx8HAAMODw0C",
        "8AMDDw4gDQ8IMAYfDgMACh8J8AQJDwdgCB8LIAQfDQLwBAQODw4CQAsPB4AEDw3gAR8D8AADHwHgBo8DsAQPDvABBgcCcAIODwWQAw8O8AsfkAHw",
        "AA4PAWAKDwYQCw8EcB8B8AALDw38AR8B4AF/AgAMDwcwCg8ODA8MAfABDA4HAVADCgQADQ8DAQwHAVAFCwrgCB8B8AAMDwbwAwEJHw4FMAQPDTAB",
        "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",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/gAES8BEDBALwYQHwIwLwOwHQIfAHAfAHBALQCA4PDgwF8B0HGwwLCgXwFgYMCZACHPAoAg0eDASAHAcQ",
        "BRwB8AIEHw4LA6AEHwHwBQcODw4MBEALDwaQAx7wBwoLBQAIBNACCbABA6AC4AGwBggAAQkDMAEJDB0uHQwJBEADwAkGcAUPCgKwFPAFBwwNDh8O",
        "DAXwCw4vDglwBQ5PDgnwAgYvDgsBEAEMBrAFDh8HwAxPAWAGCw0OXw4NDAgB8AYNXwPwCQMOHw4MBEAHDwqQAw8O0AUOHw4LAhACAfABAQIBoAU/",
        "DYANDwcQBR/wAwg/DKACH/AGCz8NQAoPBpADDw7wBw0PBgUfCQGgBg4PB6AKDQEQCA4fDQYAAQ4LArAGDaADDw4BCg8NMAu/BCADDwoBkAgPDWAC",
        "DS8IgAIMHwnwBAx/AfAJAl8FYAh/BvABCk8JAAELHw0FgAdPArAEAgEDHwNQCN8M8AUBAwIBAAEMDwXwCQVPDkAGDw6dDg8O0AhPChAO/wQHoAIB",
        "AAQfgAwPBhAEDw7wAwIBAAYPDhACcAEPDoAFsAIBAAQfQArfDvAHDA8FBg4fDQKACS8LkAMfCBAMTwIJHw4FgAEKHwmgDQ8HAg4PByANDwcCMAEC",
        "BAwPCyALDw2gAx8HcAYNHwwDUAQOPwTwAgEJBgQDAgEEHwPwCQEDAQABDQ8IYBYEAgEAAQwPCfABAgEQCA8LEAQLLwsCUAUfCQIMDwnwAA4PA1AL",
        "DwkCcAEEDg8E8AoKDwbwCRMCAAQfATAG3w7QAgEQCA8MEA4Pfh9uHwfQAR8BcAwPBRAEDw3wBgIPDgABDQwCUAEPDmADDQ8E0AEfATAKDw6tDw3w",
        "BwwPBQABCR8OBVABDB8NBbAIHwIABAIRDA8HAAYOHwhgAg0fDQOgBw8NAAYfAhANDwNwBA8OEAUfBLAJDw2QBx8OBTADDg8NAwgPCvAKHwTwDgsP",
        "CNAKDwnwBQUPCzACCh8OBTACDg8JEAQPDvAADg8DUAwPA6AJDwfwCgoPBvANAR8BMAYPCpADDw7wAgUPDBABcAUPC3AR0AEfAXAMDwUQBA8N8AYC",
        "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",
        "CpADDw7AAj8ODwygBg8M8AQCCg4/A3ALDwUQAw8N8AIGDT8OIAz/BAGQBAwfDh8BAAMNBvABBg0CsAMPDjAMDwVQBA8OEh8E8AQIDwYwCw8FQAcP",
        "DQAHDw3wAwMPDCAEDg8JMAYPCTAHHwwC8AAIDwlQCQ8IMA0PAwABDg8F8AACAbAfBJAhoAIGCAoOPwwHAqAKDwnwAgMIDh8OBwFwAR8CAAMfBPAB",
        "AQYMLw4IAk8GARALDwMwDA8C8AAL/wEODQsIBgTwAAIFCg4vDQcBAAYPDp0ODw7AAQUICw4vCwUBcAYPDPAHBAsvCQJQCw8FEAMPDfAEAwgOHw0G",
        "AAwObR99Dg8BsAMLLwQADB8MAgQOjQkAAwwfCbADDw4wDA8FUAwPCBALDwnwBAcPCDALDwVADg8GAAEODwPwAgIPDTADDg8HIAYPCSALDw4H8AIH",
        "DwpQCA8JIAIPDiAHDwzwDh8E8A0DDE8MBYAKDwnwBQgvDgcBUAMPDSAIDwzwBA4PDR8IBwoNLw4KBgwPAzAMDwPwABMSMyQFBgcICQoMDT8J8AMB",
        "Hw4vAQfv8AIHPw4DYAcPDfAIAR8ODw5QCw8FEAMPDVAB4AI/DQNgAQ8O8AkELwoDCS8KnwoJLwsEsAMPDjAMDwUBCCADDw4BEAYPDvAEBg8JMAsP",
        "BTAFDw0gCQ8J8AIBDw5AAwkBIAYPCSADCgLwAwYfbg8KIAUPCyABDg8E8A0fBPAOCw8IBQkODwqACg8J8AUFDw0KHwpQBg8LIAEfBvADDg8DBAsH",
        "IAwPDE8IAiALDwPwFAMGCPAEAR8BAwkOIcAB8AIFDwwECg4EAAIBwBHwAAEfAggNBB4tHwUQAx9eDOACDw4EDA8FYAEPDvAJAR8NDw4EAwwfCwFg",
        "Aw0fCwPQAw8OMAwPBgwPBRAIDwkgAR8D8AMFDwowCw8GFRALDwUgBA8O8AMfIAcKWQwPDVkKC/ABBZ8LIAgPCDAJDwrwDR8E8A4LDwggBQaACg8J",
        "8AUFDwsAAwsKUAgPCTAKDgbwAw4PAxABIAwPAgEGCg4vDQgDCw8E8AEGCvkDB/AEAR8B8BYFDwwQIf8ABPAAAR8BAAEEbwUQA38M4AIPDhAFElAC",
        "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",
        "UwgfA/AKCQPwAAgJB/BBIfAbAhkF8AEhwAYPDvAHAwHwBgEV8AQGDw1QBwLwCwcfoAoPCvAJBBnwawsNB/AEAR4C8DMHHwLwCQcfCQHQDA8K8BIC",
        "BwEAAQwNDh8NCQHwAAYMA+AODwrwBwEKCw0eDw4MB5ACHwfgCD8OB6AEDw3wBgQODAHwBQQf8AQFDwxACB8KA/AJBg8NoAkPCfAJBw8OsA0OLw0F",
        "8AoBCQwOTw4NCwcB8AMCBmAECg0OTw4NCgbwBwwPBzACAdACHwHABFABCQ0OXw4NCgbwEQYfAfAJCA4fDQLACw8I8AUXBAGABw8LAARvC+ADDh8J",
        "0AwPCfAHA48JkB8F4ApfBZAEDwzwBQINHwwBYAMSkQUPDvAEBQ8LMAEKPwkB8AcFDw2gCQ8I8AkGDw2gA2/wCgy/C/ACAQwPDQUwBc8J8AYLDwYw",
        "Dv8CAbAJDwlACi8OLR4/CDAGCwLwCQUf8AsBCR8OA7AKDwjwBQ4vDgoHBAEwDA8IAAQGBAMSCB8D0AEILwwCsAsPCPAHBQoIBQMSBAsfAYAfBeAD",
        "AgEAAQoPC5AEDwzwBgELHwwBQAHvDvAEBA8LUAEHDh8OBvAGBQ8MoAgPCPAJBQ8NgAEEAgQCEAIfAvAJHwsFAyIDBAYLHwTwAQMMLwoCEAoPDQUC",
        "ASABAgQKHwLwBQsPBjAOD+4fwAYfBTAMDwZwAgkPDiABDg8H8AkFH/ANBA4PDgOgCg8I8AQBDH8MCAUDHwNwDg8H8AACCx8NAaALDwjwDwEfBoAf",
        "BfAEAx+QAw8M8AgJHwlAAe8OwAIMAjAEDwtwAQcOHwsB8AQEDwygCA8I8AkFDw2ACQ8HQA4PAvAIAR8DgAwPCPADBAwfDgUACw8HkAwPB/AFCw8G",
        "MA0PA8ACH9AIDw4BIAwPBIABHwIQCQ8M8AoFH/AOAg4PDKAKDwjwBggfFAcKDU8MgAoPCvACCB8MAZALDwjwEAoPCoAfBfAFDg8DgAMPDPAJCR8F",
        "QAIBoAQPDrABDQ8NAiAEDwuQAQofDgTwAwQPDAABAgFgCA8IgBHQBQ8NcAYfBkAODwLwAAIFUAEfA4AIDwvwBQUOHwkMDweQCA8K8AULDwYwDQ8D",
        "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",
        "DwMgB88OwAnvBRAEDB8OA/ABAQ0PDQ8MoAgPCPAFAw4PDQUPDRAKDs0fLQ8B0AUfARABHwPABw8OAeAODwQgCw8HMAsPDQFQBw8NsAEJChALDwYw",
        "DQ8DQAUfBjACH9ADDw4QCA8FQAcPBhABDB8KMAgNAvAIBR8wAQbwBAIBUAcPCnAKDwhQAQIBsG8eDw4BwAcPC8AH/wwO0AkPCPADHwXgBQ8LcAoP",
        "BTADDwxABQ8K0B8CMA0PBCAHzw7AEUAEDwtAETAFDR8G8AEBDR8MIAMdTA4PDlwNCtACDA8ODw0QCv8EAdABHwQQAR8DsAEODwjwAAsPCCALDwcw",
        "AQ0PC0ABDg8FwB4QCw8GMA0PAzADDh8LMAIf4B8BAAgPBUAHDwYgAx8HMAMB8AMJCgIgBR8gAw4PBfALBg8LcAoPCPAEAg0fDQwNTwfABg8MwAf/",
        "DA7QBg8L8AMfBeADDw1wCg8FMAMPDEAFDwrQHwIwDQ8EIBKRBQ8O8AQFDwuwAQofCfABAx8MIAP/AQvgAQsfDRAR8AEBAvAADQ8HEAEfA7AHHwLw",
        "AAcPCyALDwdAAx8GMAgPDNALDwIACw8GMA0PAyABDQ8KHwIgAh/gDQ8DAAgPBUAHDwYgCR8OAvAHAQ4PCCAFHzALDw4B8AoGDwtwCg8I8AYMDwog",
        "AQIIDw4BsAYPDcAhQAEfAmALDwhQAQLQAw8O8AMfBeABH3AK/wAK0B8CMAwPBeAEDw7wBAUPDBARkAcfC/ABBx8CEAECUAgPCEAEDwvwAAEMDw7w",
        "FwoPCRABHwOgAQ4PCPABBA8OIAsPB1AHHwMQAh8E0AcPBgALDwYwDQ8DIAsPDAEKDwcgAh/gCw8EAAmPBiAODwgPDPAHBR8CIAUfMAIODwjwCgYP",
        "DHAKDwjwBgMfAkAODwewBQ8N8AUBHwJgCw8I8AYCHwLwAh8F8AAfAWAKDww6Cw8OSgwPCtAfAjAMDwXgBA8O8AANCQEAARMABA4IoAUfCwHwAA0P",
        "CZAIDwhABA8L8AECDg8JMArbDAPwAQgPDBABHwOgCQ8OAfABAh8CEAsPB2AMDwwQBg8L4AQPCQALDwYwDQ8DEAgPDgIABg8LIAIf4AoPBgAHigUQ",
        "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",
        "Cg8K4AcfAWAGDw4gBh0OHw0G8AIODwdgCA8KIAhfCvACCw8HYAcPCnAHDwnwAwcPCFAJDweQBw8JsAEKCaADHwOgCwkB8AgEDw3wCw4PBQAJDgwJ",
        "BwYEAgAMDwWgHQKwAx8CcAcPDYACHwLwCQEHDh8H8AkBH1ALDwZABw8IQA0PBdAFDw2gBA8O8AgDAaAHH7ABAgGQAwoE8AcNDwXwAQ4PBPAEBw8N",
        "4AYfcAYPDiAKbwPwAQ0PBmAIDwogFAIRCg8M8AILDwdgBw8KcAcPCfADBw8IUAkPB5AHDwmwCh8EkAMfA5ACHwfwCAQPDfALCg8KAAqfCwgGBAJg",
        "AtADHwJwBw8NgAIfAvALAg0fCvAIAR9QCw8GQAcPCEALDwfQAR8RAgFgBA8OkAEC8AkHH/AJBx8NCAPwBAsPCPABDg8E8AQFH+AFH3AGDw4gBwUD",
        "EgQfBvABDQ8GYAgPCnAGDwzwAgsPB2AHDwpwBw8J4AgLBQAHDwhQCd8JsAIODw2QAx8DkAcfAvAIBA8N8AsFDw0AEQMEBggKCw1/DgwKCAcGBQLA",
        "Ah8CcAcPDYACHwLwCwg/C/AHAR9QCw8GQAcPCEAJDwjgDA8EBf8I8AkHH/AJCA4/DAcB8AEJDwrwAQ4PBPAEBB8C0AUfcAYPDoANDwfwAQ0PBmAI",
        "DwpwBg8M8AILDwdgBw8KcAcPCeAKDwUABw8YDw0GEAkPDJoMDwnABR8GgAMfA5AMDwvQAQKABA8NgAECAeACHwGADA8HBQcJCwwOXwXAAh8CcAcP",
        "DYACHwLwCQEKHwoFHwrwBgEfUAsPBkAHDwlABw8K4AoPBgUPHl0OH40eD/AJBx/wCwMHDD8KA+AHDwzwAQ4PBPAEAg4IAdAFH3AGDw6ADQ8H8AEN",
        "DwZgCA8KcAYPDPACCw8HYAcPCnAHDwngCQ8FAAcPCAofDRAJDweQBw8J0AsPDYADHwOAAh8F0Ab/CAXwAA4PBIAMDwVQAQMEBwkMBMACHwJwBw8N",
        "gAIfAvAIAgwfCBAEHwnwBQIfAUALDwZABw8KQAYPC+AIDwiQBA8OoAHwCQcf8A4FTwwGwAUPDvABDg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYP",
        "DPACCw+OH44PCuAJDwUABw8IEQ8OEAkPB5AHDwnQAx8GcAMfA4AIDw3gBv8IBfAADA8GAAsIBgQCIAwPBfAKAh8CcAcPDYACHwLgCQJQBQ4PDgQw",
        "BR8F8AUSUAsPBkACBANABQ8N4AcPCZAEDw7wFQcf8A4EDw4CCA4fBrADHwHwAA4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAgz/BgvgCQ8F",
        "AAcPCBAeEAkPDJoMDwngCg8McAMfA4AODwjgEYAEDw2AAQIB8AAKDwgAXw0LDg8IBALwCAIfAnAHDw2AAh8C0AcfCQEQAQkfCwJQCA8OA/AMCw0G",
        "wAQPDuAGDwuQBA8O8BUHH/AOBA8OIAYMBrACHwLwAA4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAhFwBw8KkAHgCQ8FAAcPCBAeEAnfCeAE",
        "HwNgAx8DcAUfAvAKBA8N8AwIDwoABQYHCQsNfw0MCggGBQMC4AIfAnAHDw2AAh8C0AcOHw0EAAEKDweADA8M8AYB8AUDHwHQBQ8MkAQPDvAVBx/w",
        "DgQPDkABsAEfBPAADg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAMBw8K8AoJDwUABw8IEB4QCQ8HkAcPCfAADQ8IYAMfA3AMDwvwCwUPDfAM",
        "Bw8LcAENDwoJCw1vCeACHwJwBw8NgAIfAuABCA4fCBACkAMfBvAFCf8IAtAFDwwQCw5dDh99DgfwCwcf8A4EDw7wAx8F8AAODwTwFgUfcAYPDoAN",
        "DwfwAQ0PBmAIDwpwBg8M8AUCAUAHDwpQAQLwAgkPBQAHDwgQHhAJDweQBw8J8AAHDw5gAx8DYAMfBfALBg8O8AwGDwyADA8FMAEDBQcJDAjgAh8C",
        "cAcPDYACHwLwAQILHwrACQ8OAfAECP8IBNAFDwwQC/8DB/ALBx/wDgQPDvADDQ8G8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AUO/wAO",
        "8AIJDwUABw8IEB4QCQ8HkAcPCfAAAh8EUAMfA2AKDw3wDAQY8AwFDw0QCgkHBQMBAAwPBfAKAh8CcAcPDYACHwLwAwgfCwGgAQ4PCfAEBw8K8BUE",
        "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",
        "CQkPCvAUBw8JIA4PAfAMEfAAEfAGAgHwAAEC8AgKHwVAAx8DIAMf8BQIDwvwBAcPDgsPBhADDh8OARABDA8LEAkPCvAMDg8GAw8N8BQODwcfAfAI",
        "EfAEAx8gEcAIDwswAw8OAAb/AgKAAQQDsg0PCKIDBAHwAgEODwZwBQ8OAfADBv8MB/AJCQ8K8AsBcAQPDSAODwGAAfACB/8CBfAGC/8CC/AHBi8J",
        "QAsPCjADH/AUCA8M8AUJLwYgAw4PCBADDQ8LARACHwLwCwoPGQ8H8BQKLwrwCQr/DAvAAh8BMA4PAwb/AgKAAv8OAqASAUAHDw4BYAEODwVAAQKw",
        "AQIB8AkR8AkJDwrwCwwfbh8uH34fDfACBv8CBPAGCg8M2QwPCvAGBB8LDw0wBg8OATADH/AUBRjwBgwfBjAGDw0BAAwPCUALDwjwCwYPDQ4PAfAI",
        "AwKRBy8FoQIDsAr/DAvQCw8GMAsPBhFQCw8HYAKQAv8OAqAI/wwM8DMJDwrwCwz/Cg3wAgYPC9ANDwTwBgkPBtAGDwrwBQIODwoBHwMQAg4PBkAD",
        "H/ADAQIB8AIBAvADAx8HQAwPCQABBVAFDw4B8AoDLwvwCQ7/DA6wAhED8AgBAtAHDwswCA8JcAsPB/ADAgGwDA8HoAECsAj/DAzwMwkPCvALAYAN",
        "DwTAAQLwAgYPC9ANDwTwBgkPBtAGDwrwBAENDwwQCw8HIAcKUAMf8AMH/wbwBAcPDgEwAx8DgA0PBvALLwbwCQ7/DA7QBw8OCwgD8AAEDAXwAQIf",
        "ASAFDwxwDA8H8BEMDwfwCQIBcA0PCOABAvABAfACAfAEAQIBYAkPCnABAvALDA8GYAgM8AgGDwvQDQ8E8AYKDwzaDA8K8AMBDA8NARAHDwygAx/w",
        "Awf/BvAFDA8JQAjPDNACAaANHwKQARKwAgGgDg8FsAECwAEMTw0IAZABBg0fCvACDQ8EIAMPDXANDwnwEQ0PCPATBQ8OAfANEhALH94fCBASAeAD",
        "/wYB8AoKDwdAAQsfBPADEhAGDwvQDQ8EEBLwAgv/AgvwAwsPDgIgAx8BkAMf8AMR8AICH/AFAx8DMAENDw59HgTQDP8MC/AJDA8H8A4DBgoOHw4F",
        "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",
        "Aw8NsAEC8AYECx8IQAgPCjABDA8GoAULCHAJDwbACA8IsCGABQ4PDQFAAQwfB/ALCw8FIAQJAhAGHw0E4A0PBfAGAh/AAR8B8AYBHwGwAg8O8Agf",
        "AvAAAh8hYAcPDIAB8AgEDR8FcAkPDPAXCg8J0AFwAw4PDAGQBw8M8AgBCB8NDo8NCgcODwbwCQQPDPAXAw8N8BYFDg8GMAgPCEAHDwigBg8LMBUQ",
        "CQ8GwAcPCLAJDwiQAg0PCzABDA8OBPAABgsHgAsPBWAGHwoB8AANDwXwBgIfwAEfAfAAAwUwAR8BsAIPDmAFCCoLKgkIBEAfAvAAAh8BgAcPDPAF",
        "AwYBoAEKHwZgBR8BsAIMBgHwBgUPDNALDAYBUAMfCZADH9ABApAJDwgAAQIEBggKDA5PDgHwCQQPDPAXAw8N8BcGDw4BIAgPCEAFDwqgBg8LIAEf",
        "AQAJDwbABw8IsAgPCCAHCAJAAQ0PCCALDwwB8AEIDwkgARUgCw8FUAUfCPACDQ8FcAQNDh8OCQFQAh/AAR8BwAQIDQ8OASABHwGwAg8OUAi/CTAf",
        "AvAAAh8BgAcPDPAFBw8OCAKgCR8FUAEfA7AGHw4JA2AHDAYBgAMfAcAvDgkCQAcfA5AfA8AEDwwHAWACDw4BcAEEBx8H8AoEDwzwFwMPDfAJBA0H",
        "AaALDwcgCA8IQAQKBKAFDwsgAR8QCQ8GwAcPCLAHDwggDQ8DUAMODwMABg8NAvACBw8JIAMPDSALDwVAAQ4PDQLwAg0PBXAIXwdQAh/AAR8BcAEE",
        "BwsOLw0IASABHwGwAg8OUAsPBwIBMAECBh8BIB8C8AACHwGABw8M8AUJPwsEkAgfBFAODwWwAwgNLwsEQA0fDggCcB8DwAUJDi8KAzAMDwqQDA8F",
        "wAg/CwVQCg8HkAYPDgHwCgQPDPAXAw8N8AkILwkDgAYPCyAIDwjwAwUPDj0fEAkPBhACAVABEAcPCLAHDwggDQ8CYAYPCgIeAvADBw8JIAMPDCAL",
        "DwVACg8NDw4E8AENDwVwBAMBEAgPClACH8ABHwEgAwYICg0/DgoGAlABHwGwAg8OUAwPAYAKDwQgHwLwAAIfAYAHDwzwBgIHDC8MBYAJDw0BQAwP",
        "B+AECS8MBCAGCg4vCgNQDA8F4AEFDC8KAhAEHwGACg8HwAIFCQ4vDQcBIAQPDZANDwjgCw6tH60OCvAADB1sDR+MDQ4HwAMHDC8MBTARAAMPDiAI",
        "DwgwAdAFfxAJDwYQDW8LEAcPCLAGbwJwDg8MDwfwBAYPDi0ODwwgCw8FMAUPDAAGHwbwAA0PBQAJDAOABg8KUAIfwAEfASAJPwwJBgOQAR8BsAIP",
        "DlAMDwEQBw4PDgsCAAgJAiAfAvAAAh8BgAcPDPAJAw4vDQMFDgRADA8KQAoPCPABDg8OHwsCIAEGDC8KAzALDwfwAQcPDi8HEAwPB4AJDwjwAQQ/",
        "DgkgDQ8FcAYPDgHgC/8KCvAADP8HB/AAAwovDAUAAf8ADtAFDwsgAR8QCQ8GEA0PDSwNDwsQBw8IsAYPDi0fEhFACB8MYBECoAZvDCALDwUwDQ8D",
        "EAQODwfgDQ8FBC8HcAYPClACH8ABHwEgAgcFA2ATUAEfAbACDw4AESAMDwEQBwoJCw8JYB8C8AACHwGABw8M8AoNDwgNDwkOHwYwAx8EMAgPCvAB",
        "Dg8EBg0PBlADCi8KAhAJDwjwAQcPCQIIDwoQBg8MgAcPCvACHwYMHyAHDwxgAQ4PBvAAAgEQAg8OQAQPDEAEDw0gAQLwAAIBcAMPDZAR8AEFDw0M",
        "HwkAH8oPDdAFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIK/wQLoAYPCSADDwwgCw8FIAQPCzAEHwXQDQ8FAAILHwwCUAYPClACH8ABHwGg",
        "AQYMDwtQAR8BsAIPDgALDgUQDA8BUA8MIAILCAAfArAHCwEAAh8BgAcPDPAKDQ8DAAYFAgsfBzAIDw0wBw8L8AEODwMQBwVwAgsvBQAIDwnwAQcP",
        "CRACBBACHwJwBg8L8AIfAQADCiABHwNQCQ8N8AUCDw5ABA8MQAQPDfAPAw8N8A0FDwsABAwIAA8OsAIPDdAFDwsgAR8QCQ8GEAwPAiADDwsQBw8I",
        "sAYPCCANDwIKHg8NPB8NTB8NDgugBg8JIAMPDCALDwUgCQ8FQAcKAdANDwUgBQ4PDgRABg8KUAIfwAEfEQJQAgcLLwwGUAEfAbACDw4CDB8JAAwP",
        "AVANDhAFDh8DHwKgBB8MAQIfAYAHDwzwCg0PA0AIHwYgAQ4PBiAGDwzwAQ4PA9AEDA8FAAcPCvABBw8JYAwPBXAFDwzwAh8BYAoPCEADHwTwBQIP",
        "DkAEDwxABA8N8A8DDw3wDQUPCyABAA8OsAIPDdAFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAwPAkANDwHABg8JIAMPDAACAQsP",
        "BSAODwFgAQIBsA0PBTACDB8HMAYPClACH8ABHwEKDwwHARAILw0IAzACBwwKAR8BsAIPDhAFDQ8MDQ8KWR4ABh8MAwAfArAIHwwCHwEAEVAHDwxg",
        "EfABDQ8DUAcfBCAIDw4gBQ8N8AEODwPwAAYCAAYPDPABBw8JYAkPCHAFDw3wAh8BYAQPDkAFDQnwBgIPDkAEDwxABA8N8AQMLQsEIAIFAw8OkAQO",
        "DQPgBQ8LQB/LDw3QBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCLAGDwggDQ8CEAkPBTAKDwRADQ8BwAYPCSADDwwC/wQDsA0PBVAJHwggBg8KUAIfwAEf",
        "AgoOLwoDAgsHAzABBgw/BB8BsAIPDiABCb8HDw4FIB8CwAYfDB8BAAT/AgXwAQ0PA2AIDw4CEAEfBhAEDw7wAQ4PA8AYMAUPDPABBw8JYAYPC3AE",
        "Dw3wAh8BcA0PBFAB8AYCDw5ABA8MQAQPDfADA08NIAsPDQgGgAEOHwzgBQ8LQP8ADdAFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8F",
        "MAgPBUANDwHABg8JIAMPDAIODfwADQ4DsA0PBWAGHwgQBg8KUAIfwAEfARAECQ4fCwMwAQgOHw4JBREfAbACDw5ABw8MAWAIDw0CMB8C0AU/AQAE",
        "H04vXh8F8AENDwNwCQ8MIAkPDBADDw7wAQ4PA6AEDR8DIAQPDfABBw8JYAQPDnAEDw7wAh8BcAgPCvAHCQ8OPR9NDh9NDh89Dg8JsAEDAQACHxAC",
        "Cx8NAzABCCAHPwTQBQ8LQA8OsAIPDdAFDwsgAR8QCQ8GEAwPAiADDwsQBw8IsAYPCCANDwIQCQ8FMAcPB0ANDwHABg8JIAMPDPASDQ8FcAQfBwAG",
        "DwpQAh/AAR8BQAUNHwoBAAcOHwoEMAEfAbACDw5QBg8LUAUPDQJAHwLgBi8BEAFQBw8MYBHwAQ0PA3ABDQ8HEAIfAwADH/ABDg8DgAMLHw4HASAE",
        "Dw3wAQcPCWACH44f8AIfAXADDw4B8AYJ/w4J8AEODzAEDR8EEAEMDwkQDA8GBw8J0AUPC0APDrACDw3QBQ8LIAEfEAkPBhAMDwIgAw8LEAcPCLAG",
        "DwggDQ8CEAkPBTAGDwhADQ8BwAYPCSADDwzwEg0PBYAFHwQGDwpQAh/AAR8BYAYNDw4NHwoDUAEfAbACDw4ACAs6Dg8LSg4PCyoLCQAfAvAABx8D",
        "gAcPDPAKDQ8DgAQPDgEQDA8IAAIf8AEODwMgBCAECy8JAUADDw7wAQcPCXDP8AIfARASATANDwaAAQIBkAIBMAIPDkAEDwxABA8NQAEC8AEOD0AB",
        "Cw8OAwIMHwYAAR8RDw3QBQ8LQA8OsAIPDdAFDwsgAR8QCQ8GEA1vCxAHDwiwBg8IIA0PAhAJDwUwBg8JQA0PAcAGDwkgAw8MEAMM2wwF0A0PBZAH",
        "Dw0HDwpQAh/AAR8BgAovBHABHwGwAg8OAAr/BAsAHwLwAAIfDQFwBw8M8AoNDwMwAQIBIAwPCBAHDw0AAh8B8AAODwMQBg8IAAcvCQJgAx/wAQcP",
        "CXANDwSAAfACHwEQCv8EBfAAAg8OQAQPDEAEDw3wCA4PUAEMDx0PDgQQBA8NEA0O0AUPCzAB/wAN0AUPCyABHxAJDwYQDA1MDQoQBw8IsAYPCCAN",
        "DwIQCQ8FMAUPCUANDwHABg8JIAMPDBAD/wAF0A0PBaALDw4PClACH8ABHwEABgdABx8NDwwBYAEfAbACDw4AAgFABA8KkAECAB8C8AADLwhwBw8M",
        "8AoNDwMwB/8BAqARIA4PAxAJHwUBDAgCgAMfwAEgBw8JcAsPBvAMHwEQCv8EBfAAAg8OQAQPDEAEDw3wAQIIBgUDAQAOD2ABDh8MAiAGDwsQCAHQ",
        "BQ8LMAINHKscDdAFDwsgAR8QCQ8GwAcPCLAGDwggDQ8CEAkPBTAFDwlADQ8BwAYPCSADDwwQAw8LQA8NQAoPBdANDwUAAgFwAQ4fCjARAh/AAR8B",
        "Ax8LARAJDw0DAAkPDQJQAR8BsAIPDoANDwGwHwLwAAEDBB8DYAcPDPAFAQUEEw4PBQMUAAo/rB0DoAYfHh8eDxoPDgKwAx/ADD4PLg8FMAsPBvAH",
        "AQIBEB8BAAECAfACEfAAAg8OQAQPDEAEDw3wAQVPDh8LCQYDEAMMLwIwCA8J0AECAQAFDwsAAQLwEQUPCyABHxAJDwbABw8IsAYPCCANDwIFAgn/",
        "AALABg8JIAMPDBADDwtADw1ACg8F0A0PBQD/BAcCH8ABHwEAAwwPDQIIDwwBIAgPDQFAAR8BsAIPDhARQAgPBnAREB8C8AMIDwxgCA8N8AUDjw0Q",
        "AwofCwLwBwaPCgEMDwqwAh/ADI8FMAoPB/AHBY8K8BESAQACDw5ABA8MQAQPDRABErAEGQoLDQ5fBgofDQwPBzAIDwjQBn8OEfABAQKwBQ8LIAEf",
        "EAkPBsAHDwiwBg8IIA0PBw8NCw1MDR9cDQLABg8JIAMPDBADDwtADw1ACg8F0A0PBQAOrQ4PDj0OBwIfwAEfASAJDw4PDQFACQ8MQAEfAbACDw4Q",
        "Bv8CBxAfAvADAQ0PBVAGGvAFAwwLGh8LCgsKMAMMDw4G8AYRIA4PAwARAAMfBKACH8ACARAHDwkQAgEwCg8H8AcFDw4dHw0eCvARDP8KCfADDg8D",
        "BQcKBAgOBwEFDwwwCQ8H0AYPDg0OHw0ODQf/BAKgBQ8LIAEfEAkPBsAHDwiwBg8IIA0PAwsPDgJQDA8H8AQGDwkgAw8MEAMPC0APDUAKDwXQDQ8F",
        "wAYPClACH8ABHwEwBx8EYAsPCjABHwGwAg8OEAQKCQoPDhkNDwoZDQ8MGQoFEB8C8AQFDw3wEw0PA4AHHwsC8AkODwNACA8MoAIf8AEHDwkQAQIB",
        "IAoPB5ABAvAAHwHwFAwOHXwNH4wdDgnwAw4PUAEQAR8BIAoPBvACBQ8LIAcNPB88DR9MDQKgBQ8LIAEfEAr/AQmwBg8IIA0PAgAJDw4CQAIODwTw",
        "AwYPCSADDwwQA/8ABdANDwXABg8KUAIfwAEfAUAHvwQgAR8BsAIPDkAHDwgQBg8GEAMPDQFAHwKwAhFQDA8H4BEC8AANDwOQAwwPDgbwCA4PA0AB",
        "Du8B8AAHDwkQB/8EAuAfAfAgBA8M8BAOD5ANDwMgCw8G8AIFDwtwBg8JQA0PA/ABBQ8LIAEfEAr/AQqwBg8IIA0PAhAJDw0BQAYPDfADBg8JIAMP",
        "DBADDw5KDw5KDQ8F0A0PBcAGDwtQAh/AAR8BUAoPDmkKCDABHwGwAg8OMAEeAhADDwogBw8JQB8CsAv/DfAADQ8DsAkfCgHwBg4PA1AI7wHwAAcP",
        "CRAH/wQC4B8B8CAEDwzwCgIBMA4PIAEAESALDwQgCw8F8AIFDwtwDQ8DQAUPC/ABBQ8LIAEfEBEwDA8FcBGwBw8IIA0PAiALDwtQDA8I8AIHDwkg",
        "Aw8MEAMPC0APDUAKDwXQDQ8FwAcOC1ACH8ABHwFQAQ4PBLABHwGwAg8OMAoPBzAeIAEODwMwHwKwC/8N8AANDwPABQ4PDQLwBQ4PA1ACHwOAEQLw",
        "AQcPCRARYAQNBXAC8AAfATACEbARAvAKBA8M8Aq/Awe/BfACBQ8LMBEABQ8MYA0PAxABwAZ/cAcPC/AGBw8OLR8CIAENDwZABB8C8AEHDw4tDg8M",
        "EAMPC0APDUAKDwXQDQ8F8AYCHwGwAh8BYAQDwAEfArADDw4wAQZADA0CIAQDQB8CsAIBcAcPDeABAvAADQ8DIAECgAIMDw4F8AQODwNgDA8I8A0H",
        "DwmgCQ8L8AkfATAL/wAL4AEcGwoJCAcGBQcPDPAKDk0fLQ4DBw4tDg8OPQ4G8AIFDwswDv8CA7AGDl0OAWACHwLwBQhvAzADnwrwAQhvDRADDwtA",
        "Dw1ACg8F0A4f/gcfAbACH/0IHwOwAw8O8AgfA/AGAR8E8BAODwQgBO8D8AMODwNgBw8N8A0IDwqQAQ4PBfAIAR8BMAv/AAvgB88ODQsJBwQB8AkO",
        "D5AJDwfwCAUPDDAcWw0PDmsMA/AODA8H8AUBUAFQCR87LATwARFAAQMQA/8ABdD/DAOwA/8MA7AE/wwD8AcKDwrwEA4PBCAE3wfwBB8EYAMfAvAM",
        "CA8KkAYPDvAJAR8BMBHQEeATFBUWBwgKCwwObw4LCAPwBR+QCQ8I8AgGDwywCw8G8BcIDwzwEwIfBPATBCybLAXQAgHwCAECAbABAgHwCAECAbAF",
        "Di38BR0OBPAHBR8C8A8fBSABAgGgAfAEAR8FcA4PB/AMCQ8LkA0PBvAJAh8C8CQCBAcJDC8OAvAFHwGACg8I8AgHDw2gAw8OAfAXBAsG8BQLDwrw",
        "uwEPDATwDxMB8BYBFQJwCQgD8AwDBQSQBgrwCgIaAvApAQQJBfAFARoBgAoNCfAIBBegCA8I8D8R8L0B8P/wDAMB8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wnwITAfD/8NEH8BkFBgTwGwkfAfALCAkF8CEEHgTwJATwBQkF8AMBBwTwAgUG",
        "AfACAQcE8AcODwjwHQkNDi8OCgPwAQcLCvAXAxXwIAKgBRoB8AcFMAcC4AUG8AMJDwwBYAMMHg8ODQjwCA0PCZAB8BAIH/AMDA8IcAQHBTAGDQ4f",
        "DgoC8AoDHwPwDAQIBwYFAwIB4AEODALABgkgBh8OCQLQAwofDQGgAgYgAQ0fCgPQAwofDPAHDA8HAg0DoAEKBfAMDm8M8AEJDw3gAQ0eHw4NCeAI",
        "Dw7wAAYNDh8ODQfwBwMOB5AHH/AHCg8GEAYfCgKgAQkPDgHwAggfDQJQCG8I8AcMDwhAAgoNTw4NCQHwCgcPDvAMCw8HcAgPCjAKXwrwCgMfAvAM",
        "CX8ODAsKCAcFBAJACR8EsAUfCBAIDT8KA5ADCz8NBZABDA8HEAUNPwwFkAMLPw4E8AYMDwYMHweAAw0PDQHwCgEHBQMCEQgPDvABCA8M4AV/BtAG",
        "Dw3wAApvA/AGDR8DgAYPDvAGAQwfBAAHDS8IAXADDR8OBPADBA4PDgNAFgQDEgoPDfAHCw8HQA2fDQHwCQcPDvAMCw8HcAgPCTAEAwIBAAgPDfAK",
        "Ah8C8AwJLx0Ovw0LCAYfCcABCx8IIAIHDS8JAVABCi8NCAOwAw4fCCADCA0vDQRQAQkvDggD8AgLDwYFDh8JYAQOHwsB8BEEH/ABCA8L4AMEAgEg",
        "DQ8I0AYPDPAABgUDAgECDQ8G8AYCDg8MgAUPDfAHAQwPDgIQBQwfDQRQBi8KAfAFAg0PDQGQAx8CwAYDYAsPBzABHwcCARABAgcfBvAJBw8O8AwL",
        "DwdwBw8JgAQPDfAKAh8C8A0CDQ8JIAECAwUGCAoMDW8OAeALHwdABQwfDgUwBg4fDQbwAAIMHwZABAsvCwIgBQ0fDAbwAAGQCw8GAAILHwpABS8H",
        "8BMDH/ABCA8L8AYKDwjQBg8M8AYLDwbwBwYfBXAFDw3wCAENDwswBg0fBzAIHw4F8AgCDg8LoA4PBbABDg8LBEALDwcwAh8BYAgPCvAJBw8O8AwL",
        "DwdwBw8JgAQPDfAKAh8CcAHwBQMODwawAgQGDB8F8AELHwNQBg4fBwABCh8NBvADAQwfA1ADCx8OBQEKHw0F8AIODAkGAwFACw8GIAkfCSAEHw4D",
        "8BQDH/ABBw8L8AYKDwjQBg8M8AYLDwbwCAsPDHAFDw3wAQQKCEADHwUwAQofChAKHwsB0AYBkAQfCJAMDwewBA4vDAQgCw8HMAIfAWAEDw3wCQcP",
        "DvAMCw8HcAcPCYAEDw3wCgIfAlACCwzwBgUfA8ACDg8K8AIBDQ8NAVABCh8KDR8IAfAFAQwPDQFgBQ4fDh8I8AMEXw0KCAUCCw8GMAgfBgACDg8N",
        "AvACBgkG8AADH/ABBw8L8AYKDwjQBg8M8AYLDwbQCQwFYAQfA2AFDw3wAQUPDVAIDw1QBh8aHwjgAh8LBQFwBx8DgAoPCdAECy8LAwALDwcwAh8B",
        "YAIfAfAIBw8O8AwLDwdwBw8JgAQPDfAKAh8CQAYOHwbwBgkPDQGwDA8NAfADAx8KcAcvDgTwCAIODwpwAQwfDgTwBAIGCAyfCwcDIAgfBAwPDgLw",
        "AwkPC/AAAx/wAQcPCzARkBEwCg8I0AYPDPAGCw8G0AsPBzACBQQADQ8HYAUPDfABBA8NMBoCDA8HUAQOLwbwAAU/DgoFYAsPCoAIDwrwAAIJLwoM",
        "DwcwAh8BcB8C8AgHDw7wDAsPBwEODUwODw5cDQ4BBA8N8AoCHwIgAgsfDgbwBwENDwmgCB8E8AUHHwRgAw4fC/AKBB8FYAQ/BvAHBg8LAgQGCQsO",
        "PwowCz8D8AQIDwvwAAMf8AEHDwswCb8KMAoPCNAGDwwwEZABQAsPBtAKDwcwBQ8LAAgPC2AFDw3wAQQPDTAODwIFDw4BUAgfCvACAQUJDS8OCAIw",
        "Ax8DcAYPDPACAgo/BzACHwFwDg8D8AgHDw7wDAsPBwH/AgEEDw3wCgIfAgABCC8JAfAJBB8FgAQfB/AHDA8LUAMODwwfCPAKCQ8OAUADDg8aHwPw",
        "BgYPC1ALDwoJBzABDR8H8AUHDwuAEUADH/ABBw8LMAgPDn0ODwkwCg8I0AYPDDAFvwEwCw8G0AkPBzAGDwoAAw8OYAUPDfABA38CAA0PBUADPwPw",
        "BQRPCwUgCg8KcAUPDfAEAwwfBzACHwFwCwXwCQcPDvAMCw8HAAJQBw8JYAIABA8N8AoCHwIGDh8MA/AMCQ8OAWACDg8L8AgEHwQwAQ0PCwEGHwXw",
        "CQENDwgwAg4PCRAMDw0B8AUGDwtQCw8GYAofA/AFB78JQAMf8AEHDwswCA8IcAgPCTAKDwjQBg8MMAUfbQ4fQAsPBtAJfwoQHwJQBQ8N8AEDHz4f",
        "AgAHDwowAQ0PCgcPDPAFAR8ECQ4fBhADHwFgBA8O8AYLDwcwAh8B8BMHDw7wDAsPB3AHDwmABA8N8AoCHw0fDAXwDgEODwpQAQwPDQHwCQoPDDAK",
        "Dw0BEAgPDgPwCQUfAiANDwsgAQ0PC/AFBg8LUAsPBlADLwvwBQcffh8IQAMf8AEHDwswCA8IcAgPCTAKDwjQBg8MMAQPDGACH0ALDwbQCX8KEAwP",
        "BVAFDw3wAQMPDTAODwIAAQ8OASAIDw0BAAwPB/AEAR8BEAUMByANDwVgAx8B8AULDwcwAh8B8BMHDw7wDAsPB3AHDwmABA8N8AoCLwwF8BEGHwRA",
        "AQgOAvAKBB8DEAUPDgIwCw8M8AoNDwkQBw8MATADHwTwBAYPC1ALDwZQCg8KDg8E8AQHDwtwCw8IQAMf8AEHDwswCA8IcAgPCTAKDwjQBg8MMAQP",
        "DGACH0ALDwbQCQ8HMAUPChAJDwhQBQ8N8AEDDw0wDg8CEAwPBRACDg8EEAIfA/ADAR8BMAEgBw8JYAIfAvAFCw8HMAIfAfATBw8O8AwLDwcAEUAH",
        "DwlQEQAEDw3wCgIfBfAUDA8N8BQMDwgAAQ4PBkABDg8G8AkFDw4BAh8DUAgPDfAEBg8LUAsPBkACHwIIDwzwBAcPC3ALDwdAAx/wAQcPCzAIDwhw",
        "CA8JMAoPCNAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAcPClAFDw3wAQMPDTAODwIQCA8JEAkPCTAIDwvwAwEfAXADDw1gAR8C8AULDwcwAh8B8BMH",
        "Dw7wDAsPBwAJ/wAJAAQPDfAKAh8C8AoTAmEEHwfBAhPwAwYPDgAHDwxgBw8OAfAJDQ8GCw8KYAEODwbwAwYPDlwODwZACA8KAAEODwPwAwcPC3AL",
        "DwdAAx/wAQcPCzAIDwhwCA8JMAoPCNAGDwwwBA8MYAIfQAsPBtAJDwcwBQ8KEAYPC1AFDw3wAQMPDTAODwIQBA8MAAEODwIwAQ4PA/ACAR8BgB8C",
        "YB8D8AULDwcwAh8B8AYDEZAHDw6wAQMBwAsPBwAIHWwfDRwdCQAEDw3QAgGQAh8CsAECsA3/DA3wAwEfBA4PA3ANDwjwCQgPDg8OAnAHDw4B8AIG",
        "nwZADQ8EEAkPCfADBw8LcAsPB0ADH/ABBw8LMAgPCHAIDwkwCg8I0AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQBA8NUAUPDfABAw8NMA4PAhABHwEH",
        "DwpQCA8J8AIBHwGADA8GYB8E8AULDwcwAh8B8Ab/DgLACw8HQAMLBCAGDwxQBA8N0A7/DA6wDf8MDfAECw8ODwuABR8C8AgDLweAAQ4PB/ACBg8L",
        "UAsPBjADDw4gAw8OAfACBw8LcAsPB0ADH/ABBw8LMAgPDn0ODwkwCg8I0AYPDDAEDwxgAh9ACw8G0AkPBzAFDwoQAw8OUAUPDfABAw8NMA4PAiAN",
        "DwMMDwNQAh8C8AEBHwGACQ8JYA4PBPAFCw8HMAIfCwPwBf8OAsALDwdACw8FMAsPB0AEDw3QDv8MDrACAaAGDw2wAQLwBAc/nh8J8AkN7w7wAgYP",
        "C1ALDwYwCA8JMAwPBvACBw8LcAsPB0ADH/ABBw8LMAm/CjAKDwjQBg8MMAUPDGACH0ALDwbQCQ8HMAUPChACDw5QBQ8N8AEDDw0wDg8CIAsPBg8M",
        "cAsPCPABAR8BgAcPC2AODwXwBQsPBzACPwkB8AMFE5IIDw6yAwUBwAsPBzAFDwtAAg8OAjAEDw3QAgGQCA8LwAEC8AkGDw3wEgPvDgPwCQgfrh8H",
        "8AIGDwtQCw8GMAwPBTAIDwrwAgcPC3ALDwdAAx/wAQcPCzARoAEwCg8I0AYPDDAFv0ALDwbQCQ8HMAUPChABH1AFDw0gARKgAw8NMA4PAiAIDw0P",
        "BnAFDw4B8AABHwGABQ8NYA0PBfAFCw8HMAIfCx8OBfAPBw8O8AwLDwcgAQ4PA1AKDwkwBA8N8AoIDwvwGAYPDfATDg8FoBHwCgQPDrAB8AMGDwtQ",
        "Cw8GIAEfATADDw7wAgcPC3ALDwdAAx/wAQcPC/AGCg8I0AYPDDAGDo0eATALDwbQCQ8HMAUPChAB/wAJoAMPDTAODwIgBi8CIAxvBvAAAR8BIAFA",
        "Ax9gDQ8GsBJhCw8HMAIfAQUOHwoB8A0HDw7wDAsPBzACBWACBQEwBA8N8AoIDwvwGAYPDfATDA8I8BcBHwPwDwYPC1ALDwYgBA8MUA0PBPABBw8L",
        "cAsPCEADH/ABBw8L8AYKDwjQBg8M8AYLDwbQCQ8HMAUPCiD/AAmgAw8NMA4PAiAEHw0wCB8dLgLwAAEfASAJHz4fbh8GsAmfBzACHwEAAQkfDQPw",
        "DAcPDvAMCw/+Bg8N8AoIDwvwGAYPDfATCQ8K8BgNDwbwDwYPDlwODwYgBw8JUAkPCPABCB9+HwhAAx/wAQcPCxAB8AABEAoPCNAGDwzwBgsPBtAJ",
        "DwcwBQ8KIB8BoAESoAMPDTAODwIgAx8JMAMPDvAGAR8BIAn/AQewCZ8HMAIfASAFDh8G8AsHDw7wDAz/CA7wCggPC/AYBg8N8BMHDw3wEBIBQAkP",
        "CXBhAgPQBp8GIAkPB1AGDwvwAQm/CUADH/ABBw8LEA4P3h8DAAoPCNAGDwzwBgsPBtAJDwcwBQ8KIB8B8AkDDw0wDg8CIAEfBkAODwPwBQEfASAC",
        "AUAODwNgEbARYAsPBzACHwEwAgwfCgHwCQcPDvAMEYAMDwWgAfAKCA8LkQID8AICAXAGDw2AAQIB0AIBYAUf8AABAtAJ/wvQBg8LUAsPBiAMDwRQ",
        "Aw8O8AERkBFAAx/wAQcPCxAO/wEDAAoPCNAGDwzwBgsPBtAJDwcwBQ8KIB8C8AkDDw0wDg8CMB8DQAoPB/AFAR8BkA4PBPAOCw8HMAIfAVAJHwjw",
        "CQcPDvAXCw8G8BYIzwzwAQL/CAbQ/w4CwAP/C9AGDwtQCw8GIA0PA1ABHwLwEwMf8AEHDwsQAvAAARAKDwjQB/8KB9AJDwcwBQ8KIB8C8AkDDw0w",
        "Dg8CMA4PAUAGDwvwAQIBEAEfARABAgFADQ8E8A4LDwcwAh8BYAkL4AIODQwKCQcFAwEABw8O8BcKDwfwFgjPDPABAv8IBtD/DgLQDA8DMAEfAaAB",
        "EAEC0AYPC1ALDwYAER8BYA0PBfATAx/wAQcPC/AGCg8I0Af/CgjQCQ8HMAUPChABHwLwCQMPDTAODwIwDQ9QAw8O8AACvwZADQ8F8A4LDwcwAh8B",
        "8AgIjw4NDw4D8AkDAaAJDwewAQPwCAgPC5ABAvACAYAGDw2QEdADEWAODwXQEQMB0AcPCEAfA5AEDgTwAQYPC1ALDwYB3wfwEwMf8AEIDwvwBgoP",
        "CNARYAEODwXAEdAJDwcwBg8KEAEfAvAJAw8NMA4PAjANDwFQDg8C4AIPng8GQA0PBfAOCw8HMAIfAfAIBgcYCQoMDn8MCATwBf8OAfAHCA8L8BgG",
        "Dw3wFA0PBvAQAg8OQA0PBYADDg8L8AEGDwtQCw8GAd8JsBIB8AQDHwABAgMBsAgPC/AGCg8J8AgJDwzwDQp/ChABHw0KCAYEAfAEBH8CASANDwFQ",
        "Cw8G8AAB8AENDwXwDgsPBzACHwHwEAECBAcKDU8OCgUB8AH/DgHwBwgPC/AYBg8N8BQMDwfwEQ0PBDAMDwdwBA4PCwHQAi4fXh8eDPAKC/8NA7AI",
        "/woJ8AgDHwPwDAt/CxADfw0LBwPwAAV/Aw3fCfASDQ8G8A4MDwgwAx8C8BYBBAgMTwsD4AIBoAYPC8AC8AgIDwzwGAYPDfAUDA8I8BEKDwkwCg8I",
        "YAcfCvAAAu8N8AoL/w0DsAn/CgrwCQ0PCPAMAXABIAIDBAUHCgxPDgoFAfAGDd8N8BIODwfwDg0PCTAEHwPwGgIGCx8NAfAMBQ8N8BYJDw3wGAYP",
        "DvAUDA8J8BEHDw0wCQ8KUAUfB/ACAgHAAfAKAgHwCgECAbAR8AgR8AkIDw7wIQMHCy8OA/AGAgHAAfASFwTwDhMCMAETAfAdAgkD8A0FH/AWCBvw",
        "GAYbAfATCwwI8BECBwUwCQ0KYAUD8I0EDwwD8CMBBgwE8LIBAwLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/kA4PCBAGA/ABAwbgHwgAAQgB8BAEBfABERIR8AIDAfAYAfAKAcAECgTwCAEIAfACBgPwEgEH8CkHCQfwFAwOHw4K",
        "8AgJA/BCAg0IArAB8A4CGgHwEw0PBwACHwsDwAMLHwLQDg8HAQwPDQNQAw0ODw4NB/ABAg4PDQbACQ5vDgoCwAEeCQOQAgkMDQ4/Hg0KBMABDQjw",
        "CAMNBqABDR8MBvAEAwofCfABAh8LBPABBQwBoAEMDwlgAQcLDR5vHgwKBwLQAeAKDwvwBgUEUAIwAl8FYAMBwAgfCQFwBwweHw0H8BkEHQ4PDgwE",
        "0AEMLwoCUAgOPwwC8AsCHwGQCA4vDgsC8AEMDwcABw4vCQGAAQg/CdANDwYBCB8OBEAGXwbwAAUMLwwDkAWvDcAGPwsDcA3PBrAMHwsB8AUFDh8F",
        "kAIIDS8NBfAAAQk/CwHwAAg/DQYBsAEKHwqwCh8HUA3/AQ4CsAYNAdAJDwrwBQYPDEAEDgkgAgQBEAwPB1ABDg0CsAYOHw0DYAtvBfADCg0KBwQB",
        "4AlfDuADBw0vB0AMXw3wCwEfoA1fC/ABDA8GEAEHDh8NA2ADDS8KA+ANDwUQAw0fBTACAwEAAQkPDPACAwovBoAHDw0CQAIFDg8FwAIGDC8JAVAf",
        "CAIBMAECBAsPDbADDB8NAvADBi8KAcAECi8LAsAGDh8NBwHwAgEODw0vDggBgAMNHw4HwAofAjACHwkDAgFgAQIEBw4PCaAEHwjQCQ8J8AUFHwUw",
        "Ch8GYAoPB1AIDw4CwAEILwZQCQcEAwIEDQ8K8AMNTw0KBgOgBQMBEAIfAvABBQwfCwEgBQMRAAQfBPADCAJAAQ8OoAQCARAHDw7wAQsPBjABCS8H",
        "QAYvCwPwAQ0PBSABCx8DcAIfAfADAwwfCHAHDwtwCQ8J8AAECx8NAjABHwGAAR8BwAgfDgPwAQUvBvABAgkfDgWQAQkfDgbwBgwPBgIIDi8JAlAF",
        "LwoB0AEODwkwAg8O4AYPDrAJHwLACQ8J8AYJDw1ACw8OAlAKDwdAAh8H8AADDR8HoAcPDvADBggJDA5PDgsIBAGwDg8D8AMHHwuACw8H8AIHDw4D",
        "MAEPDlACgAMf8AELDwZQBA0fCiAJHw0E8AMNDwUwAQwPDQFwDQ8E8AUJHwZgBw8LcAUPDPACBg4PDgMgAR8BUAgEEA4PAtAFDg8OAuADHw4E8AQD",
        "DR8GcAEMHwkB8AcMDwYQAQYNHwtABx8OBPABBh8CIAMPDeABHwKgAQ4PCcAIDwnwBgEODwYwAQ0PC1AKDwdACg8M8AIBDB8GkAMfAvAHAgQHDl8L",
        "BwOADg8D8AQFHwdwCQ8J8AIEDg8OAyABDw5AAg4HcAMf8AELDwZgAQkfCwEKHwsB8AQNDwVAAQ4PCHALDwbwBgkfAlAHDwtwAw8O8AMCDQ8NARAB",
        "HwFACA8OAQANDwPgAw4PDQHAAQ0PDgPwBgEKHwRQAQ0PDgTwCQwPBkAFDAowCB8MAvADDA8HIAMPDWAKDh8OCgIQDQ8EsAYfArAIDwnwBwcPDgEw",
        "Ax8FQAoPBzAFHwPwAwEMHwKAAR8E8AoNDwQFCAwvDIAODwPwBQYfAmAHDwvwAwINDw4CEAEPDjABDQ8NcAMf8AELDwaABh8OHwnwBg0PBVAFHwJg",
        "CA8I8AcLDwtQBw8LcAIfAfADAQ0PCxABHwEwBx8HEAwIAfAAAx8LwAsfBPAJCg8NATABDA8NA/AKDA8GYAIgBx8LAfAEBg8MIAMPDVABXwkQDA8G",
        "wAwPCrAIDwnwBwEODwdACQ8NQAoPByACDg8I8AUBDQ8MkA4PBvAKDQ8DIAEECAoQEUAODwPwBgoPC2AFDwzwBAEMDwwBAAEPDjALDw0CcAMf8AEL",
        "DwaQBS8I8AcNDwVgDA8HYAcPCfAHAx8EQAcPC4AKAvAFAx8HAAEfASAIHwfwBwUfB6AHHwfwCwwPCzAJDw4C8AsMDwaQBR8K8AYBHwIQAw8NUAED",
        "AgEABg8MEAkGAcAEHwOgCA8J8AgHDw1AAQ4PBTAKDwcgCw8M8AcFHwWADA8H8AoNDwNwAh8CMA4PA/AGBB8BUAQPDfAFAQ0PCgABDw4gCg8NAhAD",
        "GDADH/ABCw8GkAQvBvAHDQ8FYAYPDWAFDwvwCAoPCUAHDwvwEQYPDhEfAQABCx8H8AkJHwKAAQ4PCvAMAg4PBBAFHwPwDAwPBoACDg8L8AgMDwUQ",
        "Aw8NoAMPDPADCw8KoAgPCfAIAQ4PBUAJDwswCg8HEAcPDgLwCAoPDYALDwjwCg0PA3ABHwEwDg8DsAgHAXANDwZQAw8OQBbgAg4PBQEPDhAKDw0C",
        "IAUPDjADH/ABCw8GgAENDw0fA/AGDQ8FYAEODwJQBA8M8AgFDw5ABw8L8BIMDwgBHwEABw8OBfAKAQ0PDIAJDw4C8A0HDwoAAQ4PBvAHCgYwDA8G",
        "gAsPDQHwCAkPBxADDw2gAw8M8AMEHwIABw0KUAgPCVABHQPgCA8LQAMNBzAKDwcQAQsG8AkDHwRwCg8J8AoNDwOAHwEwDg8DoAUfDQYQAhEQCQ8K",
        "UAIfIAUNHwPgBQ8NAQ8OAAoPDAEwBA8NMAMf8AELDwaACQ8OAQsPDPAGDQ8FcAsPB1ADDw3wCR8DMAcPC/ASBQ8OAR8BEAcC8AwEHwZgAh8H8A4B",
        "Dg8BBg8L8AcGHwwDEAwPBnAFHwPwCQcPCRADDw1gCAoBAAMPDPAEDA8IAAcPC1AIDwlQAh8C4AIfAqAKDwfwDw0PCXAJDwrwAxIBMA0PA0AREB8B",
        "MA4PA6ACCQ4fDAML/wABAgovDAbwAAgPBw8OCg8MAUAEDw0wAx/wAQsPBnADHwYAAh8H8AUNDwVwCA8KUAIPDvAJDA8GMAcPC/ALAgFQDQ8GHwFg",
        "EfAICg8NYAkPDfAQCg8HDQ8D8AcDCy8IAAwPBmABDh8LAfAIBg8KEAMPDVABDg8FAAMPDPAEBg8NAAb/BAHwAAsPB6AKDwfwDwcPDnAIDwvwAwrv",
        "BhAfATAODwPAAQcOHx7dDggODw4JAtAHCQQAAQ0eHwsBUAQPDTADH/ABCw8GcAoPDCAHDw4B8AQNDwVwBQ8NUAIPDvAJCQ8JMAcPC/AKAv8GCPAI",
        "Ah8GQAIfBvAEAgGQBS8KkBEDwAQMHwwNDwZgBw8eDw4F8AcFDwsQAw8NUAgPDBADDwzwBAEPDgIG/wQB8AAGCiARYAoPB2AB8AcDHwJgCA8L8AMK",
        "Dw49Hw49Dg8GEB8BMA4PA+ABBw4PDAKwAQofCQLwAAwPBhADLwkABw8ODQUQBA8NMAMfwAMgCw8GYAMfAyABDg8H8AEBEA0PBXACDw5QAR/wCQgP",
        "CjAHDwvwCgEfbR+NDg8H8AkJDw1ABw8O8AUM/w3gBg4vBmAODwYCCx8I8AYEDwwQAw8NQAMfAxADDwzwBQkDAAYPC1AIDwlQAh8B8AABMAgfXi9O",
        "HwzwCB8FYAcPDPADAVANDwOAHwEwDg8D8AECCw8OBJACDQ8MAvACCw8FIAofEAkNDg8NEAQPDTADH7ADDwQQCw8GYAoPCkAHDw7wAAQLEA0PBXAB",
        "H2AfAfAIBg8MMAcPC/AKAQ8OYB8CcAoPB/AJAx8EMA0PB/AFDP8N8AACDB8IUAUPDSAIHwrwAREQAw8NEAMPDRAhDQ8IIAMPDPAIBg8LUAgPCVAC",
        "HwHwBQz/AgzAAZANDwdgBw8MQATwBA0PA4AfATAODwPwAwcfBHADDg8I8AQLDwUgAh8wAQ8OEAQPDTADH7ALDw4CAAsPBlABHwRAAQ4PBdABDg8H",
        "AA0PBQADEA0+H24fAhABsBIBUAUPDTAHDwtwARLgAQ8OYAwPBXAKDwfwCgwPCiAEHwHwBQIBoAsPBbABAvABAQofB0AKDwgwBQ4PCwHgBt8DBQ8M",
        "MAMPDPAIBg8LUAgPCVACHwHwBQQODwdACg8HUAECwAwLARABEgEQCw8IYAcPDCABCw8C8AMNDwOAHwEwDg8DsAFgBg8OA1ADDg8GYAHACw8FIAEf",
        "QB8QBA8NMAMfsAIODwwACw8GUAYPDWAJDwvgCB8CDA8FAw8IAA3vAwADDQOgC/8MCuABDw5gCQ8HcAoPB/AKBh8BEAkPCvATCg8G8BEHHwcwDg8D",
        "QAMODw0C0AYOvQ4DAAIBMAMPDPAIBg8LUAgPCVACHwHwBgYPDEAKDwfwBAkfDQIABf8BDRACDB8M8AMfBEADARAfATAODwOwL14vXi9eLwGwCw8F",
        "IAEfQB8QBA8NMAMfwAMODwcLDwZQCw8IYAMfAeALDwoMDwUKHwoCAcABAAYfDaAL/wwK4AEPDmAIDwlwCg8H8AoBDg8GEA4PBfATCQ8I8BIIHwUQ",
        "Aw8OYAQPDgTwFQMPDPAIBg8LUAgPCVACHwHwBw4PAjAKDwfwBQkfDgMF/wENAAMOHwwCsBcGBAMBABFQDQwCAB8BMA4PA7D/DgGwCw8FIAEfQB8Q",
        "BA8NMAMf0AUPDgsPBkABHwNwDg8G4AIODw0PBQAIHwrgCB8OBKACAaAIDwqwAQLAAgABDw5gBg8LcAoPB/ALCA8MAAUPDvAUCA8I8BMLDw4BAAYP",
        "C3AGA/ANAw8OXQ4fHQ4PAfADBg8LUAgPCVACHwHwBwgPCDAKDwjwBgUfDgMCAdABEg4fCNANXw0MCgkHBQMHDw4BAB8BMA4PA7ADAXACHwLQAQPA",
        "Cw8FIAEfQB8QBA8NMAMf4AovBkAFDw6ACQ8L8AAHLwUQBx8IwAkfDALwAwJACA8KMAUG8AQDDgoBDw5gBQ8McAoPB/ALAx8CCw8J8BQIDwnwCxFQ",
        "AQ0PCgAJDwiQEfALA+8B8AMGDwtQCA8JUAIfAfAHAw8NMAsPCPAHBA4PDQLwAAINHwXgCR8MCw0OjwUQHwEwDg8D8AcLDwfwDQsPTR9NHxAEDw0w",
        "Ax/gAQ4fBkAJDwqABR8B8AAMHwUgBx8EoAcfCvAFDQwCIAgPCiAGHwTwAwcfDB99H30ODwfwDA4PCB8D8AkCAYAHDwmAARLgHwVQAx8EDA8GgAQf",
        "8AwCAVADDwwgAvAEBg8LUAgPCVACHwHwCA0PAyAHCQbwCAQODw0B0AENHwXwAQYPDDABAwUGCB8LIB8BMA4PA/AHBg8M8A0M7wEABA8NMAMf8AAG",
        "HwZADQ8HgAEfBPAABR8FMAoPDgGABB8K8AUGHwMgCA8KMAsPDgLwAwQO/wcI8AwJLw3wCgv/CArgDg8FYAkPDQ4PBIAEDw7AARMFD34MgAMPDPAF",
        "AhAGDwtQCQ8JUAIfAfAABAdQCA8I8A8EHwrQCh8E8AMKDwhgBg8OAiAfATAODwPwBwIfAfAMEgEgAR9AAQIQBA8NMAMf8AENDwgwAR8EkA4PCPAB",
        "DA8IMAENDwpwAQ0PC/AFAQ4PCTAIDwowAQ0PC/AEAg0PDQJgAQ0PCWAR8AwFLwfwCgv/CArgDQ8FYAIfCAYBgAQPDcAFDwwFjwyABA8MAAcMB/AA",
        "Aw8HAAb/BAHwAA0PBkADDwzwEAcfBbAGHwfwBAEODwRAAx8FMB8BMA4PA9ACAXAMDwSgAQLwBQEfgAQPDTADH/ABBg8OASAFH0ADBzALDwvwAQUP",
        "DkADHwRgCQ8NAfAFCQ8OATAIDwpAAx8G8AQBDA8NAWACDg8G8BQBHw4B8AoCAUACAWAMDwlAAQLgDA8FcAkPC6AEDw3ABA8MEXABgAQPDAAJDwfw",
        "AAwPDQAH/wQC4AgfAgABMA4PAsAB8AIKDw4CkAIODwrwBgUPDTACDg8IQB8BMA4PA9AL/wnwBQEfgAQPDTADH/ACDg8GIAgPDEALDwogCA8O8AIO",
        "DwZACQ8NUAMfBPAFBB8GQAgPClAIDw4B8AQBDQ8MAWAEHwPwEwQfB/ASDA4EUAMfA/AFDA8FcAIfAZAEDw3ABA8M8AQFDAsACQ8H4AcfBAARYAgP",
        "CXAB4AQfBwAELx4vri8E8AEBDg8KkAsPDQHwBwwPByAFDgpQHwEwDg8D0AsOLQ4PDi0fPR8OPQ4P0AIBQAEfUAECAAQPDTADH/ACCA8MIAkPCjAE",
        "HwQgBh8C8AEIDwxAAQ4PB0AKDwrwBQEODwpQCA8KUAENDwnwBQIODwlwCA8NAfARAw4PC/ASBB8DYAkPDPAFDf8KDcAEDwzwCAkPB9AEHwigCA8J",
        "8AcCDg8LEAT/BgTwAgYfA3AEHwTwCAQPDgEgEVAfATAODwPwAgEODwQQAg8OMAgPDQHwA/8BDgAEDw0wAx/wAgIfAjACMA0PCjAFHwbwAQMfAkAH",
        "Dw4BIAIfAvAFCw8NAVAIDwpgBh8C8AUFHwVgAQ0PCfAQBQ4PDQHwEgwPCnABDg8F8ATOH87ABA8M8AgJDwfAAg4PDLAIDwnwBgENDw0BEAECASAC",
        "Dw6wAQIB8AMLDwtwDA8K8AQCESAKDwlgAQIAAR8BMA4PA/ACCQ8LMB8CMAsPDPADH14fXg8OAAQPDjADH/ADDA8IcAkPDgIwBA8LBfACDQ8HQAEf",
        "ByAJDwrwBQUPDgNgCA8KcA0PCPAGCM8F8A0BCR8MAfASCA8OAoAIDwzwEAQPDvAKBf8MB7ACDQ8NAbAJDwnwBgsPDgOQDg8D8BEEHwVQBh8C8AQJ",
        "/wEAAh8CMB8D8AEEHwMwDQ8EMAEODwjwAgFQAR9gAQAFHzADH/ADBw8NYAUfBkAR8AQIDwxQCg8LIA4PBPAGAgRwCQ8LcAUE8AgLH3wNDAHwDAEN",
        "HwoB8BIEHweQAh8F8A8BHwPwCQX/DAiwAw0OA8AJDwrwBgINBKAKDwbwEgsPDFANDwnwBQkfzh8AARQBMB8E8AABDQ8IQAwPBkAFHwPwCAEfgAIW",
        "MAQf8AMDHwNAAg4PCfAMBB8BQAMEIAIKDfARCg8M8BIBDg8I8BcFDgbwFAkPC7ALDwvwEA4PBvAJEfAKEcABA9AKDwvwFAgPCfASBh8DMAQfAvAF",
        "AfAAAXABHwXwAAIIC1AKDwlQCwoE8AgCH/AABR8B8AMOCwNQBArwDQEOCgLwHgQV8BMGHwPwFwHwFgMCsAQF8BEMDwrwRAgKCPAUBAkH8BIBBgFQ",
        "AQXwIAEUAfAJCQ8L8BECHAHgAxgB8AMB8HAHA/BwAwLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/wfhHw//D/AfAaBR8D8BEHDS4NCQHwJAMB8CkHBQHwJQQMBPAMCg0L8AMFBwPwDAFCAfAuFQQD8gcTBQLwCQoMDR4PDg0JAvAGEvEE",
        "EgTAAxHwCAECA/AFCj8NCPAKAgWgAx8BoAIG8AQMXwfwDAEFAwIB8AMNDgWwAQMR8AkBAgGgAi8KA7ACCg0/DgwIAvALBB8NAfALCg8L8AECDC8D",
        "8AcECw6PDQkC8AASAfAIARKgAf8OBvAIBI8NAfAFC/8IsAL/DgKgAQoBUA5fBJAJCMALDw0GAXACH5ADCh8E8AMEAwEQCQ8K8AwGPw4NDAsJCAcF",
        "BAIBYAYfBbAD/w4EoAULDi8LBJALjw3wDAkfCfALCQ8K8AADDj8M8AYE3w4B4Ar/DAqgAf8OBvAIBgkHBQQDAgMHHwnwBQr/CLAC/w4CoAsPDgQw",
        "AQQCAQABDQ8GgAUfBqADDC8OBmACH3ADCz8J8AgFDwvwDArvDgwLCQYEAg0PDMAD/w4E0AQJDh8KAXANDwgwAQQODwXwDAsfBfAKCA8K4AIODw4F",
        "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",
        "EwUPDAQBAgYLbwnwbQoPDPALAx8G8BQGHwOAAx8F8AsLDw0wBR8D8A4KDw0gDQ8GEAIfAhAKDw3wCgofDQHwEgYfBSABHwjwEQcfDPATCx8K8BgO",
        "DwnwFw0fCfASCo8MCgwvBPBsCg8M8AsDHwbwFAYfA4ADHwXwCgIfBzABDg8J8A4ODwkgCQ8LEAcPDCAGHwLwCAENLwLwEgwPDUAKDw7wEgsfCfAR",
        "AR8NAfAYDg8J8BcDDg8M8BMJTw0HAiACDQfwGAIXAvBBCg8M8AsDHwbwFAYfA4ADHwXwCgcfAkAJDw4B8AwEHwUgBB8BAAwPByABHwfwCAkfDg8M",
        "8BEEHwdABR8F8BEBDh8F8BELHwrwGA4PCfAXDR8I8BQCBwgGA2AB8BgDDh8OAvAIAwIB8AgBAgPwCgoPDPALAx8G8BQGHwOAAx8F8AoNDwtQBB8G",
        "8AwJHwEwDg8GAh8DMAwPC/AHBB8JBB8I8BALDw4BUA4PC/ASBB8OAvARCh8B8BcODwnwFgQfBvBKCj8J8Aj/DQ7wCgoPDPALAx8G8BQGHwOAAx8F",
        "8AkEHwVgDQ8M8AwNDwtACQ8KBw8NQAgfAfAFAQ0PDQEACh8D8A4CHwlgCB8C8BIJHwzwEQUfA/AXDg8J8BYGHwLwSgs/C/AI/w0O8AoKDwzwCwMf",
        "BvAUBh8DgAMfBfAJCg8OAWAHHwPwCgMfB0AEDw4LDwhABB8G8AUKHwQQAQ4PDQHwDQkfA2ADHwjwEgENHwnwEAQfBPAXDg8J8BYHHwHwSgY/BvAI",
        "CAcG9QgGBwjwCgoPDPALAx8G8BQGHwOABB8F8AgCHwlwAh8J8AoHHwNQDi8DUA4PCvAEBR8IMAUfCPAMAQ4PC4AMDw4B8BIDDh8G8A8DHwTwFw4P",
        "CfAWCB/wTAgODQfwQQoPDPAHBAUEAwUfByMEA/APBh8DgAQfBfAICB8EgAwPDgHwCQwPDmAJHw1gCw8O8AMCDg8NAUAKHwTwCwcfBoAGHwbwCQMJ",
        "BgVUCS8C8A4DHwTwFw4PCfAWCB/woQoPDPAHCq8H8A8HHwSABR8G8AcBDg8OkAcfBvAIAh8LYAUfCWAIHwTwAgsfBFACDg8NAfAKDh8BgAIfDPAJ",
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

local Hud = ExpansionHUD
local World = ExpansionWorld
local Lifetime = SharedLifetime
local guide_definition = [==[{"routes":[{"id":"main_east","ends":["main","east"],"length":52.292,"path":[[53.0,0.035,7.0],[54.201,0.035,6.988],[55.402,0.035,6.964],[56.603,0.035,6.946],[57.803,0.035,6.952],[59.0,0.035,7.0],[60.146,0.105,7.093],[61.289,0.298,7.221],[62.431,0.585,7.373],[63.573,0.94,7.538],[64.714,1.334,7.705],[65.856,1.742,7.863],[67.0,2.135,8.0],[68.221,2.575,8.139],[69.442,3.08,8.287],[70.664,3.634,8.438],[71.887,4.218,8.585],[73.11,4.815,8.72],[74.333,5.408,8.836],[75.555,5.979,8.926],[76.778,6.51,8.983],[78.0,6.985,9.0],[79.112,7.406,8.974],[80.223,7.855,8.911],[81.335,8.31,8.817],[82.447,8.752,8.7],[83.558,9.159,8.566],[84.669,9.511,8.422],[85.78,9.789,8.275],[86.89,9.97,8.132],[88.0,10.035,8.0],[89.144,10.035,7.867],[90.287,10.035,7.726],[91.429,10.035,7.58],[92.572,10.035,7.431],[93.714,10.035,7.283],[94.857,10.035,7.139],[96.0,10.035,7.0],[97.124,10.035,6.869],[98.249,10.035,6.741],[99.374,10.035,6.616],[100.499,10.035,6.492],[101.624,10.035,6.37],[102.75,10.035,6.247],[103.875,10.035,6.124],[105.0,10.035,6.0]],"signs":[[51.3,0.007,11.05],[106.2424,10.007,1.787]]},{"id":"main_west","ends":["main","west"],"length":52.151,"path":[[-51.0,0.035,5.0],[-52.143,0.035,5.0],[-53.286,0.035,5.0],[-54.429,0.035,5.0],[-55.571,0.035,5.0],[-56.714,0.035,5.0],[-57.857,0.035,5.0],[-59.0,0.035,5.0],[-60.182,0.059,5.005],[-61.365,0.125,5.017],[-62.547,0.229,5.035],[-63.73,0.365,5.054],[-64.913,0.525,5.073],[-66.095,0.705,5.087],[-67.277,0.898,5.095],[-68.459,1.099,5.093],[-69.64,1.301,5.079],[-70.821,1.498,5.049],[-72.0,1.685,5.0],[-73.113,1.865,4.933],[-74.226,2.063,4.847],[-75.337,2.275,4.745],[-76.449,2.495,4.63],[-77.559,2.721,4.507],[-78.669,2.947,4.379],[-79.78,3.17,4.249],[-80.89,3.384,4.121],[-82.0,3.585,4.0],[-83.125,3.798,3.878],[-84.25,4.032,3.751],[-85.375,4.274,3.621],[-86.499,4.506,3.491],[-87.624,4.714,3.361],[-88.749,4.882,3.235],[-89.874,4.994,3.114],[-91.0,5.035,3.0],[-92.199,5.035,2.887],[-93.398,5.035,2.779],[-94.598,5.035,2.676],[-95.798,5.035,2.576],[-96.998,5.035,2.479],[-98.198,5.035,2.384],[-99.399,5.035,2.29],[-100.599,5.035,2.195],[-101.8,5.035,2.099],[-103.0,5.035,2.0]],"signs":[[-49.3,0.007,0.95],[-106.3467,5.007,-2.3931]]},{"id":"main_south","ends":["main","south"],"length":62.784,"path":[[-5.0,0.035,46.0],[-4.986,0.035,47.202],[-4.949,0.035,48.407],[-4.901,0.035,49.613],[-4.848,0.035,50.82],[-4.803,0.035,52.026],[-4.773,0.035,53.23],[-4.768,0.035,54.431],[-4.798,0.035,55.627],[-4.872,0.035,56.817],[-5.0,0.035,58.0],[-5.186,-0.025,59.115],[-5.436,-0.192,60.22],[-5.734,-0.449,61.319],[-6.068,-0.776,62.413],[-6.421,-1.157,63.504],[-6.781,-1.572,64.595],[-7.133,-2.003,65.688],[-7.463,-2.433,66.785],[-7.757,-2.843,67.888],[-8.0,-3.215,69.0],[-8.204,-3.566,70.112],[-8.392,-3.929,71.231],[-8.56,-4.3,72.355],[-8.705,-4.675,73.483],[-8.825,-5.053,74.613],[-8.916,-5.43,75.743],[-8.975,-5.801,76.873],[-9.0,-6.165,78.0],[-8.985,-6.522,79.111],[-8.932,-6.885,80.223],[-8.847,-7.248,81.336],[-8.736,-7.61,82.448],[-8.605,-7.966,83.561],[-8.46,-8.313,84.673],[-8.307,-8.647,85.783],[-8.151,-8.966,86.893],[-8.0,-9.265,88.0],[-7.83,-9.595,89.204],[-7.643,-9.948,90.406],[-7.443,-10.31,91.605],[-7.233,-10.668,92.804],[-7.019,-11.008,94.002],[-6.803,-11.316,95.2],[-6.589,-11.58,96.398],[-6.381,-11.785,97.597],[-6.184,-11.918,98.798],[-6.0,-11.965,100.0],[-5.84,-11.965,101.14],[-5.691,-11.965,102.282],[-5.549,-11.965,103.425],[-5.411,-11.965,104.569],[-5.276,-11.965,105.713],[-5.14,-11.965,106.857],[-5.0,-11.965,108.0]],"signs":[[-9.05,0.007,44.3],[-0.4231,-11.993,111.1567]]},{"id":"main_north","ends":["main","north"],"length":106.872,"path":[[-7.0,0.035,-47.0],[-6.92,0.035,-48.243],[-6.76,0.035,-49.528],[-6.641,0.035,-50.792],[-6.68,0.035,-51.971],[-7.0,0.035,-53.0],[-7.576,0.091,-53.898],[-8.292,0.251,-54.729],[-9.13,0.501,-55.499],[-10.069,0.826,-56.218],[-11.092,1.213,-56.892],[-12.179,1.649,-57.528],[-13.312,2.118,-58.136],[-14.472,2.607,-58.722],[-15.639,3.102,-59.293],[-16.796,3.589,-59.859],[-17.922,4.055,-60.425],[-19.0,4.485,-61.0],[-20.079,4.903,-61.548],[-21.199,5.336,-62.034],[-22.349,5.78,-62.478],[-23.512,6.235,-62.899],[-24.675,6.697,-63.315],[-25.825,7.164,-63.746],[-26.946,7.634,-64.211],[-28.025,8.104,-64.729],[-29.048,8.572,-65.319],[-30.0,9.035,-66.0],[-30.954,9.511,-66.803],[-31.91,9.988,-67.687],[-32.836,10.465,-68.64],[-33.705,10.945,-69.649],[-34.485,11.426,-70.701],[-35.147,11.909,-71.786],[-35.662,12.396,-72.889],[-36.0,12.885,-74.0],[-36.146,13.341,-75.069],[-36.151,13.801,-76.212],[-36.03,14.264,-77.398],[-35.796,14.729,-78.601],[-35.462,15.196,-79.791],[-35.042,15.661,-80.94],[-34.55,16.125,-82.019],[-34.0,16.585,-83.0],[-33.365,17.049,-83.901],[-32.632,17.514,-84.744],[-31.815,17.979,-85.537],[-30.929,18.445,-86.288],[-29.988,18.909,-87.004],[-29.007,19.372,-87.693],[-27.999,19.832,-88.363],[-26.981,20.289,-89.021],[-25.965,20.742,-89.675],[-24.966,21.191,-90.332],[-24.0,21.635,-91.0],[-23.011,22.078,-91.662],[-21.98,22.511,-92.279],[-20.919,22.936,-92.866],[-19.843,23.356,-93.434],[-18.764,23.774,-93.997],[-17.697,24.192,-94.567],[-16.654,24.614,-95.159],[-15.649,25.041,-95.786],[-14.697,25.477,-96.459],[-13.809,25.924,-97.193],[-13.0,26.385,-98.0],[-12.287,26.839,-98.857],[-11.613,27.314,-99.809],[-11.014,27.803,-100.827],[-10.522,28.299,-101.884],[-10.173,28.795,-102.951],[-10.0,29.285,-104.0],[-10.041,29.806,-104.986],[-10.267,30.404,-105.993],[-10.627,31.003,-107.01],[-11.07,31.525,-108.025],[-11.545,31.895,-109.025],[-12.0,32.035,-110.0],[-12.491,32.035,-111.037],[-13.023,32.035,-112.056],[-13.588,32.035,-113.061],[-14.177,32.035,-114.054],[-14.78,32.035,-115.04],[-15.391,32.035,-116.021],[-16.0,32.035,-117.0],[-16.642,32.035,-118.015],[-17.302,32.035,-119.019],[-17.974,32.035,-120.016],[-18.651,32.035,-121.01],[-19.328,32.035,-122.003],[-20.0,32.035,-123.0]],"signs":[[-2.95,0.007,-45.3],[-24.3128,32.007,-122.1679]]},{"id":"main_carnival","ends":["main","carnival"],"length":115.6,"path":[[35.0,0.035,-31.0],[35.861,0.035,-31.71],[36.728,0.035,-32.413],[37.596,0.035,-33.115],[38.462,0.035,-33.821],[39.321,0.035,-34.533],[40.168,0.035,-35.258],[41.0,0.035,-36.0],[41.907,0.061,-36.839],[42.805,0.137,-37.69],[43.694,0.258,-38.55],[44.575,0.419,-39.418],[45.449,0.616,-40.293],[46.319,0.845,-41.173],[47.185,1.1,-42.058],[48.048,1.377,-42.946],[48.909,1.671,-43.835],[49.771,1.978,-44.725],[50.633,2.294,-45.614],[51.497,2.613,-46.501],[52.365,2.931,-47.384],[53.237,3.244,-48.263],[54.115,3.547,-49.135],[55.0,3.835,-50.0],[55.875,4.117,-50.848],[56.75,4.411,-51.697],[57.624,4.718,-52.546],[58.499,5.034,-53.395],[59.375,5.36,-54.243],[60.252,5.694,-55.09],[61.13,6.034,-55.935],[62.011,6.379,-56.779],[62.893,6.728,-57.62],[63.779,7.08,-58.458],[64.667,7.433,-59.293],[65.559,7.786,-60.123],[66.454,8.138,-60.95],[67.353,8.488,-61.771],[68.257,8.834,-62.587],[69.166,9.174,-63.398],[70.08,9.508,-64.202],[71.0,9.835,-65.0],[71.925,10.154,-65.78],[72.866,10.47,-66.543],[73.82,10.784,-67.293],[74.786,11.095,-68.03],[75.761,11.405,-68.757],[76.743,11.713,-69.477],[77.729,12.02,-70.191],[78.718,12.327,-70.902],[79.708,12.632,-71.613],[80.696,12.937,-72.324],[81.68,13.242,-73.04],[82.658,13.548,-73.76],[83.628,13.854,-74.489],[84.587,14.16,-75.228],[85.533,14.468,-75.979],[86.465,14.778,-76.745],[87.38,15.089,-77.528],[88.275,15.402,-78.33],[89.149,15.717,-79.153],[90.0,16.035,-80.0],[90.859,16.371,-80.895],[91.704,16.719,-81.807],[92.537,17.077,-82.733],[93.357,17.443,-83.674],[94.165,17.814,-84.628],[94.96,18.19,-85.594],[95.744,18.569,-86.573],[96.516,18.947,-87.562],[97.277,19.324,-88.562],[98.028,19.698,-89.571],[98.767,20.066,-90.588],[99.497,20.428,-91.614],[100.216,20.78,-92.646],[100.926,21.121,-93.684],[101.627,21.45,-94.728],[102.318,21.764,-95.777],[103.001,22.061,-96.829],[103.675,22.34,-97.884],[104.342,22.599,-98.941],[105.0,22.835,-100.0],[105.554,23.04,-100.967],[106.056,23.249,-101.967],[106.524,23.45,-102.988],[106.978,23.636,-104.018],[107.434,23.797,-105.046],[107.911,23.923,-106.06],[108.427,24.005,-107.048],[109.0,24.035,-108.0],[109.635,24.035,-108.909],[110.319,24.035,-109.786],[111.037,24.035,-110.64],[111.778,24.035,-111.48],[112.527,24.035,-112.314],[113.273,24.035,-113.151],[114.0,24.035,-114.0]],"signs":[[36.2868,0.007,-26.8004],[113.1806,24.007,-119.4992]]},{"id":"main_farm","ends":["main","pet_farm"],"length":106.927,"path":[[-34.0,0.035,37.0],[-34.858,0.035,37.713],[-35.718,0.035,38.424],[-36.578,0.035,39.135],[-37.437,0.035,39.847],[-38.295,0.035,40.561],[-39.149,0.035,41.278],[-40.0,0.035,42.0],[-40.898,0.031,42.767],[-41.795,0.019,43.535],[-42.692,0.001,44.304],[-43.589,-0.024,45.073],[-44.484,-0.055,45.843],[-45.379,-0.092,46.615],[-46.273,-0.132,47.387],[-47.165,-0.177,48.161],[-48.056,-0.225,48.937],[-48.946,-0.277,49.714],[-49.834,-0.33,50.492],[-50.721,-0.385,51.273],[-51.606,-0.441,52.055],[-52.489,-0.497,52.84],[-53.37,-0.553,53.626],[-54.249,-0.609,54.415],[-55.126,-0.663,55.206],[-56.0,-0.715,56.0],[-56.921,-0.77,56.84],[-57.84,-0.828,57.681],[-58.759,-0.889,58.523],[-59.676,-0.952,59.367],[-60.592,-1.017,60.213],[-61.506,-1.085,61.06],[-62.419,-1.153,61.909],[-63.331,-1.224,62.759],[-64.24,-1.295,63.612],[-65.148,-1.368,64.466],[-66.054,-1.441,65.322],[-66.959,-1.515,66.18],[-67.861,-1.589,67.04],[-68.761,-1.663,67.903],[-69.659,-1.737,68.767],[-70.555,-1.811,69.633],[-71.449,-1.884,70.502],[-72.341,-1.956,71.373],[-73.23,-2.027,72.246],[-74.116,-2.097,73.122],[-75.0,-2.165,74.0],[-75.86,-2.232,74.86],[-76.718,-2.301,75.722],[-77.574,-2.372,76.586],[-78.428,-2.445,77.452],[-79.28,-2.519,78.321],[-80.129,-2.594,79.192],[-80.977,-2.67,80.064],[-81.823,-2.745,80.939],[-82.667,-2.821,81.815],[-83.509,-2.897,82.693],[-84.35,-2.972,83.572],[-85.189,-3.046,84.453],[-86.027,-3.118,85.336],[-86.864,-3.189,86.219],[-87.699,-3.258,87.104],[-88.533,-3.324,87.99],[-89.366,-3.388,88.877],[-90.198,-3.449,89.765],[-91.029,-3.507,90.654],[-91.859,-3.561,91.544],[-92.689,-3.611,92.434],[-93.517,-3.657,93.325],[-94.345,-3.698,94.216],[-95.173,-3.734,95.108],[-96.0,-3.765,96.0],[-96.831,-3.793,96.898],[-97.659,-3.82,97.797],[-98.486,-3.847,98.699],[-99.31,-3.871,99.603],[-100.132,-3.894,100.508],[-100.952,-3.914,101.417],[-101.768,-3.931,102.328],[-102.581,-3.945,103.241],[-103.391,-3.956,104.158],[-104.197,-3.963,105.077],[-105.0,-3.965,106.0],[-105.726,-3.965,106.847],[-106.445,-3.965,107.7],[-107.159,-3.965,108.558],[-107.869,-3.965,109.418],[-108.578,-3.965,110.28],[-109.288,-3.965,111.141],[-110.0,-3.965,112.0]],"signs":[[-35.2868,0.007,32.8004],[-107.977,-3.993,115.8987]]},{"id":"east_carnival","ends":["east","carnival"],"length":79.665,"path":[[137.0,10.035,-27.0],[137.007,10.035,-28.143],[137.023,10.035,-29.287],[137.042,10.035,-30.431],[137.056,10.035,-31.574],[137.058,10.035,-32.717],[137.042,10.035,-33.859],[137.0,10.035,-35.0],[136.93,10.088,-36.113],[136.836,10.236,-37.225],[136.724,10.459,-38.336],[136.6,10.739,-39.446],[136.469,11.058,-40.556],[136.338,11.395,-41.666],[136.212,11.733,-42.776],[136.097,12.052,-43.888],[136.0,12.335,-45.0],[135.914,12.612,-46.199],[135.841,12.889,-47.398],[135.778,13.166,-48.599],[135.724,13.442,-49.801],[135.675,13.719,-51.003],[135.63,13.996,-52.205],[135.586,14.273,-53.407],[135.541,14.552,-54.609],[135.492,14.831,-55.811],[135.438,15.111,-57.012],[135.376,15.392,-58.212],[135.303,15.675,-59.411],[135.218,15.96,-60.609],[135.118,16.246,-61.805],[135.0,16.535,-63.0],[134.867,16.829,-64.193],[134.721,17.132,-65.385],[134.565,17.442,-66.577],[134.399,17.757,-67.767],[134.224,18.076,-68.956],[134.041,18.396,-70.144],[133.851,18.716,-71.332],[133.655,19.035,-72.519],[133.454,19.351,-73.705],[133.25,19.662,-74.891],[133.043,19.967,-76.076],[132.834,20.263,-77.261],[132.624,20.55,-78.446],[132.414,20.825,-79.631],[132.206,21.088,-80.815],[132.0,21.335,-82.0],[131.798,21.574,-83.145],[131.587,21.825,-84.289],[131.37,22.083,-85.431],[131.148,22.343,-86.573],[130.922,22.601,-87.714],[130.695,22.852,-88.855],[130.467,23.09,-89.995],[130.241,23.313,-91.136],[130.018,23.514,-92.278],[129.799,23.689,-93.42],[129.586,23.833,-94.563],[129.381,23.942,-95.707],[129.185,24.011,-96.853],[129.0,24.035,-98.0],[128.832,24.035,-99.139],[128.679,24.035,-100.28],[128.537,24.035,-101.423],[128.403,24.035,-102.567],[128.272,24.035,-103.712],[128.139,24.035,-104.856],[128.0,24.035,-106.0]],"signs":[[141.05,10.007,-25.3],[123.7704,24.007,-107.1845]]},{"id":"carnival_north","ends":["carnival","north"],"length":64.698,"path":[[101.0,24.035,-142.0],[100.0,24.035,-142.2],[99.0,24.035,-142.4],[98.0,24.035,-142.6],[97.0,24.035,-142.8],[96.0,24.035,-143.0],[94.846,24.056,-143.232],[93.693,24.116,-143.465],[92.54,24.211,-143.699],[91.387,24.335,-143.934],[90.234,24.484,-144.169],[89.081,24.654,-144.404],[87.927,24.84,-144.638],[86.774,25.038,-144.871],[85.62,25.242,-145.102],[84.466,25.449,-145.331],[83.311,25.653,-145.557],[82.156,25.85,-145.78],[81.0,26.035,-146.0],[79.789,26.227,-146.231],[78.577,26.43,-146.467],[77.366,26.641,-146.705],[76.155,26.86,-146.945],[74.944,27.084,-147.184],[73.732,27.313,-147.42],[72.519,27.545,-147.652],[71.306,27.779,-147.877],[70.092,28.013,-148.095],[68.876,28.246,-148.303],[67.66,28.476,-148.499],[66.442,28.701,-148.682],[65.222,28.922,-148.85],[64.0,29.135,-149.0],[62.807,29.35,-149.131],[61.613,29.582,-149.248],[60.416,29.828,-149.353],[59.218,30.082,-149.446],[58.019,30.34,-149.528],[56.819,30.596,-149.602],[55.618,30.846,-149.666],[54.416,31.085,-149.724],[53.214,31.308,-149.774],[52.011,31.51,-149.82],[50.808,31.686,-149.861],[49.606,31.831,-149.898],[48.403,31.941,-149.933],[47.201,32.011,-149.967],[46.0,32.035,-150.0],[44.876,32.035,-150.024],[43.751,32.035,-150.035],[42.626,32.035,-150.037],[41.501,32.035,-150.031],[40.376,32.035,-150.022],[39.25,32.035,-150.012],[38.125,32.035,-150.003],[37.0,32.035,-150.0]],"signs":[[101.8727,24.007,-137.6953],[35.3,32.007,-145.95]]},{"id":"north_west","ends":["north","west"],"length":139.034,"path":[[-37.0,32.035,-134.0],[-38.026,32.035,-133.362],[-39.051,32.035,-132.724],[-40.0,32.035,-132.0],[-40.865,32.008,-131.184],[-41.693,31.932,-130.328],[-42.491,31.813,-129.439],[-43.264,31.656,-128.522],[-44.017,31.467,-127.584],[-44.756,31.253,-126.63],[-45.487,31.019,-125.666],[-46.214,30.772,-124.698],[-46.944,30.516,-123.731],[-47.682,30.259,-122.772],[-48.434,30.006,-121.827],[-49.205,29.762,-120.901],[-50.0,29.535,-120.0],[-50.822,29.312,-119.111],[-51.653,29.082,-118.23],[-52.493,28.845,-117.358],[-53.341,28.602,-116.492],[-54.196,28.355,-115.633],[-55.056,28.102,-114.779],[-55.922,27.847,-113.93],[-56.791,27.587,-113.084],[-57.663,27.326,-112.24],[-58.537,27.062,-111.399],[-59.412,26.798,-110.558],[-60.287,26.533,-109.717],[-61.161,26.268,-108.876],[-62.033,26.004,-108.032],[-62.902,25.741,-107.186],[-63.767,25.481,-106.336],[-64.627,25.224,-105.481],[-65.482,24.97,-104.621],[-66.329,24.72,-103.755],[-67.169,24.475,-102.882],[-68.0,24.235,-102.0],[-68.829,23.999,-101.107],[-69.654,23.766,-100.21],[-70.476,23.537,-99.31],[-71.294,23.31,-98.407],[-72.109,23.085,-97.501],[-72.92,22.863,-96.591],[-73.729,22.643,-95.679],[-74.535,22.424,-94.764],[-75.339,22.207,-93.847],[-76.14,21.99,-92.928],[-76.939,21.774,-92.007],[-77.736,21.559,-91.084],[-78.531,21.343,-90.159],[-79.325,21.127,-89.233],[-80.117,20.91,-88.305],[-80.908,20.692,-87.377],[-81.698,20.473,-86.447],[-82.487,20.252,-85.517],[-83.275,20.03,-84.586],[-84.062,19.805,-83.655],[-84.85,19.577,-82.724],[-85.637,19.347,-81.792],[-86.424,19.113,-80.861],[-87.212,18.876,-79.93],[-88.0,18.635,-79.0],[-88.802,18.386,-78.051],[-89.601,18.136,-77.099],[-90.398,17.883,-76.145],[-91.193,17.629,-75.189],[-91.985,17.372,-74.231],[-92.775,17.114,-73.271],[-93.564,16.854,-72.311],[-94.352,16.591,-71.349],[-95.139,16.327,-70.387],[-95.925,16.061,-69.423],[-96.71,15.794,-68.46],[-97.496,15.524,-67.496],[-98.281,15.252,-66.533],[-99.067,14.978,-65.569],[-99.853,14.703,-64.606],[-100.64,14.425,-63.644],[-101.428,14.146,-62.683],[-102.218,13.864,-61.723],[-103.009,13.581,-60.764],[-103.803,13.296,-59.807],[-104.598,13.008,-58.852],[-105.396,12.719,-57.899],[-106.196,12.428,-56.948],[-107.0,12.135,-56.0],[-107.778,11.851,-55.108],[-108.58,11.56,-54.229],[-109.401,11.262,-53.362],[-110.237,10.959,-52.503],[-111.083,10.651,-51.651],[-111.935,10.338,-50.802],[-112.788,10.023,-49.955],[-113.638,9.706,-49.106],[-114.481,9.388,-48.253],[-115.312,9.07,-47.394],[-116.127,8.752,-46.527],[-116.921,8.437,-45.648],[-117.689,8.124,-44.755],[-118.428,7.815,-43.847],[-119.134,7.511,-42.919],[-119.8,7.212,-41.971],[-120.424,6.92,-40.998],[-121.0,6.635,-40.0],[-121.487,6.316,-38.919],[-121.848,5.964,-37.77],[-122.131,5.619,-36.58],[-122.385,5.322,-35.372],[-122.658,5.113,-34.17],[-123.0,5.035,-33.0],[-123.367,5.035,-31.989],[-123.763,5.035,-30.987],[-124.175,5.035,-29.991],[-124.592,5.035,-28.997],[-125.0,5.035,-28.0]],"signs":[[-37.8321,32.007,-138.3128],[-121.4718,5.007,-24.1654]]},{"id":"west_farm","ends":["west","pet_farm"],"length":87.452,"path":[[-135.0,5.035,27.0],[-135.027,5.035,28.171],[-135.087,5.035,29.348],[-135.147,5.035,30.525],[-135.174,5.035,31.697],[-135.136,5.035,32.857],[-135.0,5.035,34.0],[-134.768,5.012,35.202],[-134.491,4.947,36.401],[-134.173,4.847,37.596],[-133.816,4.717,38.786],[-133.425,4.563,39.97],[-133.002,4.392,41.148],[-132.552,4.209,42.317],[-132.077,4.021,43.476],[-131.581,3.833,44.625],[-131.067,3.652,45.763],[-130.539,3.484,46.888],[-130.0,3.335,48.0],[-129.443,3.204,49.045],[-128.823,3.075,50.065],[-128.153,2.947,51.064],[-127.444,2.821,52.046],[-126.71,2.695,53.016],[-125.963,2.57,53.98],[-125.215,2.445,54.941],[-124.479,2.319,55.905],[-123.766,2.193,56.876],[-123.09,2.065,57.858],[-122.463,1.936,58.857],[-121.898,1.805,59.878],[-121.406,1.671,60.924],[-121.0,1.535,62.0],[-120.649,1.392,63.153],[-120.342,1.248,64.34],[-120.078,1.103,65.555],[-119.859,0.957,66.792],[-119.685,0.809,68.046],[-119.557,0.659,69.312],[-119.475,0.507,70.582],[-119.441,0.353,71.853],[-119.454,0.196,73.117],[-119.516,0.036,74.37],[-119.627,-0.127,75.605],[-119.788,-0.294,76.817],[-120.0,-0.465,78.0],[-120.271,-0.639,79.134],[-120.617,-0.824,80.256],[-121.028,-1.016,81.367],[-121.497,-1.215,82.469],[-122.016,-1.418,83.56],[-122.577,-1.623,84.643],[-123.171,-1.829,85.716],[-123.792,-2.033,86.781],[-124.43,-2.234,87.839],[-125.078,-2.429,88.889],[-125.728,-2.618,89.932],[-126.371,-2.797,90.969],[-127.0,-2.965,92.0],[-127.679,-3.142,93.025],[-128.429,-3.332,94.011],[-129.215,-3.521,94.978],[-130.001,-3.693,95.942],[-130.75,-3.834,96.922],[-131.429,-3.93,97.935],[-132.0,-3.965,99.0],[-132.432,-3.965,100.075],[-132.775,-3.965,101.192],[-133.053,-3.965,102.338],[-133.289,-3.965,103.504],[-133.51,-3.965,104.677],[-133.739,-3.965,105.846],[-134.0,-3.965,107.0]],"signs":[[-139.05,5.007,25.3],[-130.4832,-3.993,109.6315]]},{"id":"farm_south","ends":["pet_farm","south"],"length":67.596,"path":[[-98.0,-3.965,144.0],[-96.748,-3.965,144.022],[-95.495,-3.965,144.058],[-94.244,-3.965,144.065],[-93.0,-3.965,144.0],[-91.849,-3.982,143.876],[-90.701,-4.031,143.719],[-89.556,-4.108,143.536],[-88.413,-4.209,143.329],[-87.272,-4.331,143.105],[-86.132,-4.47,142.867],[-84.993,-4.623,142.619],[-83.854,-4.786,142.366],[-82.715,-4.955,142.113],[-81.576,-5.126,141.865],[-80.435,-5.296,141.624],[-79.292,-5.462,141.397],[-78.147,-5.62,141.188],[-77.0,-5.765,141.0],[-75.791,-5.911,140.817],[-74.582,-6.057,140.636],[-73.371,-6.203,140.459],[-72.159,-6.351,140.286],[-70.946,-6.501,140.119],[-69.733,-6.652,139.957],[-68.518,-6.806,139.803],[-67.303,-6.962,139.657],[-66.087,-7.12,139.519],[-64.871,-7.282,139.392],[-63.654,-7.447,139.275],[-62.436,-7.615,139.171],[-61.218,-7.788,139.079],[-60.0,-7.965,139.0],[-58.789,-8.147,138.932],[-57.576,-8.335,138.871],[-56.361,-8.529,138.818],[-55.145,-8.729,138.774],[-53.928,-8.934,138.739],[-52.71,-9.142,138.714],[-51.493,-9.353,138.701],[-50.276,-9.568,138.7],[-49.059,-9.783,138.712],[-47.844,-10.0,138.738],[-46.63,-10.218,138.779],[-45.417,-10.435,138.836],[-44.207,-10.651,138.909],[-43.0,-10.865,139.0],[-41.795,-11.116,139.136],[-40.594,-11.406,139.328],[-39.396,-11.68,139.552],[-38.199,-11.885,139.784],[-37.0,-11.965,140.0],[-35.8,-11.965,140.2],[-34.6,-11.965,140.4],[-33.4,-11.965,140.6],[-32.2,-11.965,140.8],[-31.0,-11.965,141.0]],"signs":[[-99.7,-3.993,148.05],[-29.9889,-11.993,145.2744]]},{"id":"south_east","ends":["south","east"],"length":132.442,"path":[[20.0,-11.965,109.0],[20.731,-11.965,107.982],[21.449,-11.965,106.952],[22.193,-11.965,105.946],[23.0,-11.965,105.0],[23.845,-11.946,104.136],[24.72,-11.893,103.3],[25.619,-11.808,102.488],[26.539,-11.696,101.696],[27.477,-11.56,100.921],[28.427,-11.404,100.157],[29.386,-11.231,99.401],[30.35,-11.046,98.649],[31.314,-10.851,97.898],[32.274,-10.65,97.142],[33.227,-10.448,96.379],[34.169,-10.247,95.603],[35.094,-10.051,94.812],[36.0,-9.865,94.0],[36.904,-9.676,93.157],[37.798,-9.476,92.302],[38.683,-9.268,91.439],[39.561,-9.051,90.566],[40.432,-8.827,89.688],[41.298,-8.596,88.804],[42.161,-8.361,87.916],[43.022,-8.121,87.026],[43.883,-7.878,86.135],[44.744,-7.632,85.245],[45.607,-7.385,84.357],[46.473,-7.138,83.472],[47.344,-6.891,82.593],[48.221,-6.646,81.72],[49.106,-6.404,80.855],[50.0,-6.165,80.0],[50.882,-5.933,79.166],[51.765,-5.701,78.333],[52.649,-5.469,77.5],[53.535,-5.237,76.668],[54.422,-5.006,75.838],[55.311,-4.774,75.01],[56.201,-4.541,74.183],[57.094,-4.308,73.359],[57.99,-4.074,72.537],[58.888,-3.84,71.719],[59.789,-3.604,70.903],[60.693,-3.367,70.092],[61.6,-3.129,69.284],[62.511,-2.89,68.48],[63.425,-2.649,67.681],[64.343,-2.407,66.887],[65.266,-2.163,66.098],[66.192,-1.917,65.314],[67.123,-1.668,64.537],[68.059,-1.418,63.765],[69.0,-1.165,63.0],[69.964,-0.905,62.228],[70.935,-0.644,61.465],[71.911,-0.382,60.708],[72.894,-0.117,59.959],[73.881,0.149,59.216],[74.873,0.416,58.479],[75.869,0.685,57.747],[76.869,0.956,57.019],[77.872,1.229,56.296],[78.878,1.503,55.576],[79.886,1.779,54.859],[80.897,2.057,54.144],[81.908,2.337,53.431],[82.921,2.618,52.719],[83.934,2.901,52.008],[84.947,3.186,51.297],[85.959,3.473,50.585],[86.971,3.762,49.873],[87.982,4.052,49.158],[88.99,4.345,48.442],[89.996,4.639,47.723],[91.0,4.935,47.0],[91.998,5.252,46.279],[92.997,5.607,45.558],[93.996,5.992,44.839],[94.996,6.398,44.12],[95.996,6.817,43.401],[96.996,7.242,42.683],[97.997,7.665,41.965],[98.998,8.077,41.247],[99.998,8.47,40.529],[100.999,8.837,39.811],[102.0,9.17,39.093],[103.0,9.46,38.375],[104.001,9.7,37.657],[105.001,9.881,36.939],[106.001,9.995,36.22],[107.0,10.035,35.5],[108.007,10.035,34.786],[109.023,10.035,34.083],[110.044,10.035,33.385],[111.064,10.035,32.687],[112.08,10.035,31.983],[113.086,10.035,31.267],[114.078,10.035,30.536],[115.051,10.035,29.782],[116.0,10.035,29.0],[116.876,10.035,28.216],[117.721,10.035,27.397],[118.546,10.035,26.554],[119.36,10.035,25.699],[120.175,10.035,24.843],[121.0,10.035,24.0]],"signs":[[22.22,-11.993,112.79],[119.3383,10.007,19.9341]]}]}]==]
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
