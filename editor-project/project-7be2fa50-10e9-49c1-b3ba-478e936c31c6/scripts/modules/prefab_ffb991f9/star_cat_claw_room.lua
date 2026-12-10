---@id cebd470e-3c2b-4a83-99b5-7aa5f0b1caa6
---@sourceScriptId 62ff2736-c094-4037-b085-5d57c223298a
---@referenceName star_cat_claw_room.lua
---@displayName 星猫抓娃娃机房间状态
---@start
---@varSync clawLedger:string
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

local WishRules = (function()
local registry = WorldRegistry

local Room = {}
Room.rules = registry.gameplay.wish
Room.lantern_ids = { "lnt_warm_bun", "lnt_peach_cat", "lnt_jelly_fish", "lnt_star_palace" }
Room.request_seconds = 18
local MAX_COUNT, MAX_STAMP = 2147483647, 9999999999
local MAX_RECEIPTS, MAX_WIRE, MAX_CLAIMS, MAX_NICKNAME = 160, 14000, 16, 32
local COIN = "coin_star"

local function integer(value, low, high)
    return type(value) == "number" and math.tointeger(value) and value >= low and value <= high
end

local function ticket_time(ticket)
    if type(ticket) ~= "string" or #ticket > 33 then return end
    local issued, nonce, salt = ticket:match("^(%d+)%.(%d+)%.(%d+)$")
    issued, nonce, salt = tonumber(issued), tonumber(nonce), tonumber(salt)
    if integer(issued, 1, MAX_STAMP) and integer(nonce, 1, MAX_COUNT) and integer(salt, 1, MAX_COUNT) then
        return issued
    end
end

local function valid_room(id)
    return type(id) == "string" and #id > 0 and #id <= 100
end

local function valid_choice(variant, wish)
    return integer(variant, 1, #Room.lantern_ids) and integer(wish, 1, #registry.wishes)
end

function Room.now(stamp, sampled_at, clock)
    if not integer(stamp, 1, MAX_STAMP) or not sampled_at or clock < sampled_at or clock - sampled_at > 2.5 then return end
    return stamp + clock - sampled_at
end

function Room.new()
    return { count = 0, lanterns = {}, receipts = {}, waves = {} }
end

local function nickname(value)
    local chars = {}
    pcall(function()
        for _, code in utf8.codes(type(value) == "string" and value or "") do
            if code >= 32 and code ~= 127 and code ~= 60 and code ~= 62
                and not (code >= 0x202A and code <= 0x202E) and not (code >= 0x2066 and code <= 0x2069) then
                chars[#chars + 1] = utf8.char(code)
                if #chars >= MAX_NICKNAME then break end
            end
        end
    end)
    return #chars > 0 and table.concat(chars) or "祈愿旅人"
end

function Room.received(room, ticket)
    for _, receipt in ipairs(room.receipts) do
        if receipt[1] == ticket then return receipt[2] end
    end
    for _, row in ipairs(room.lanterns) do
        if row[7] == ticket then return row[1] end
    end
end

function Room.add(room, ticket, player, name, variant, wish, now)
    local issued = ticket_time(ticket)
    if not issued or not integer(now, 1, MAX_STAMP) or not integer(player, 0, MAX_COUNT)
        or not valid_choice(variant, wish) or issued < now - Room.request_seconds or issued > now + 2 then return false end
    if room.count >= MAX_COUNT or Room.received(room, ticket) then return false end
    for _, row in ipairs(room.lanterns) do
        if row[6] == player and row[2] == now then return false end
    end

    local seq = room.count + 1
    room.count = seq
    room.lanterns[#room.lanterns + 1] = { seq, now, variant, wish, nickname(name), player, ticket }
    if #room.lanterns > Room.rules.pool_size then table.remove(room.lanterns, 1) end
    room.receipts[#room.receipts + 1] = { ticket, seq }
    if #room.receipts > MAX_RECEIPTS then table.remove(room.receipts, 1) end
    while #room.waves > 0 and room.waves[1][2] + Room.rules.fireworks_seconds <= now do
        table.remove(room.waves, 1)
    end
    if seq % Room.rules.threshold == 0 then room.waves[#room.waves + 1] = { seq, now } end
    return true, seq
end

function Room.encode(json, room)
    local data = json.encode({ room.count, room.lanterns, room.receipts, room.waves })
    return type(data) == "string" and #data <= MAX_WIRE and data or nil
end

local function valid_nickname(value)
    if type(value) ~= "string" or #value > MAX_NICKNAME * 4 then return false end
    local length = utf8.len(value)
    return length and length >= 1 and length <= MAX_NICKNAME and nickname(value) == value
end

function Room.decode(json, wire)
    if wire == nil or wire == "" then return Room.new() end
    if type(wire) ~= "string" or #wire > MAX_WIRE then return nil end
    local ok, data = pcall(json.decode, wire)
    if not ok or type(data) ~= "table" or not integer(data[1], 0, MAX_COUNT) then return nil end
    local count, lanterns, receipts, waves = table.unpack(data, 1, 4)
    if type(lanterns) ~= "table" or #lanterns ~= math.min(count, Room.rules.pool_size)
        or type(receipts) ~= "table" or #receipts > math.min(MAX_RECEIPTS, count)
        or type(waves) ~= "table" or #waves > math.floor(count / Room.rules.threshold) then return nil end
    for i, row in ipairs(lanterns) do
        if type(row) ~= "table" or row[1] ~= count - #lanterns + i or not integer(row[2], 1, MAX_STAMP)
            or not valid_choice(row[3], row[4]) or not valid_nickname(row[5])
            or not integer(row[6], 0, MAX_COUNT) or not ticket_time(row[7]) then return nil end
    end
    for i, receipt in ipairs(receipts) do
        if type(receipt) ~= "table" or not ticket_time(receipt[1]) or receipt[2] ~= count - #receipts + i then
            return nil
        end
    end
    local last = 0
    for _, wave in ipairs(waves) do
        if type(wave) ~= "table" or not integer(wave[1], last + Room.rules.threshold, count)
            or wave[1] % Room.rules.threshold ~= 0 or not integer(wave[2], 1, MAX_STAMP) then return nil end
        last = wave[1]
    end
    return { count = count, lanterns = lanterns, receipts = receipts, waves = waves }
end

function Room.active(wave, now)
    return now >= wave[2] and now < wave[2] + Room.rules.fireworks_seconds
end

function Room.coin(wave, index, now)
    if not Room.active(wave, now) then return end
    local age = now - wave[2] - (index - 1) * .64
    if age < 0 then return end
    local angle = index * math.pi * 2 / Room.rules.coin_count + wave[1] * .073
    local radius = index % 2 == 0 and 6.9 or 5.3
    return math.cos(angle) * radius, math.sin(angle) * radius, math.max(0, 1 - age / 1.10)^2 * 4.2, age >= 1.10
end

function Room.restore_pending(raw)
    if type(raw) ~= "table" or not valid_room(raw.room) or not ticket_time(raw.ticket)
        or not valid_choice(raw.variant, raw.wish) then return end
    return { room = raw.room, ticket = raw.ticket, variant = raw.variant, wish = raw.wish }
end

function Room.restore_claims(raw)
    if type(raw) ~= "table" then return end
    local claims = {}
    local max_mask = (1 << Room.rules.coin_count) - 1
    for i = 1, math.min(#raw, MAX_CLAIMS) do
        local row = raw[i]
        if type(row) == "table" and valid_room(row[1]) and integer(row[2], Room.rules.threshold, MAX_COUNT)
            and integer(row[3], 1, MAX_STAMP) and integer(row[4], 1, max_mask) then
            claims[#claims + 1] = { row[1], row[2], row[3], row[4] }
        end
    end
    return #claims > 0 and claims or nil
end

function Room.reserve(profile, id, variant, wish, issued)
    if profile.wish_pending then return nil, "pending" end
    local item = Room.lantern_ids[variant]
    if not item or (profile.inventory_map[item] or 0) < 1 then return nil, "empty" end
    if profile.inventory_map[COIN] > registry.items[COIN].max_stack - Room.rules.reward then
        return nil, "full"
    end
    if not valid_room(id) or not valid_choice(variant, wish) or not integer(issued,1,MAX_STAMP) then
        return nil, "unavailable"
    end
    local ticket = string.format("%d.%d.%d", issued, math.random(1, MAX_COUNT), math.random(1, MAX_COUNT))
    local pending = { room = id, ticket = ticket, variant = variant, wish = wish }
    profile.wish_pending = pending
    return pending
end

function Room.settle(profile, room, id, now)
    local pending = profile.wish_pending
    if not pending or now < ticket_time(pending.ticket) then return end
    local same_room = pending.room == id
    if same_room and Room.received(room, pending.ticket) then
        local lamp = Room.lantern_ids[pending.variant]
        local inventory = profile.inventory_map
        if inventory[lamp] < 1 or inventory[COIN] > registry.items[COIN].max_stack - Room.rules.reward then
            return
        end
        inventory[lamp] = inventory[lamp] - 1
        inventory[COIN] = inventory[COIN] + Room.rules.reward
        profile.codex[COIN] = true
        profile.lanterns_launched = math.min(999999, profile.lanterns_launched + 1)
        profile.wish_pending = nil
        return "accepted"
    end
    if now > ticket_time(pending.ticket) + Room.request_seconds + 3 then
        profile.wish_pending = nil
        return "expired"
    end
end

function Room.can_send(pending, id, now)
    local issued = ticket_time(pending.ticket)
    return id == pending.room and now >= issued and math.floor(now) <= issued + Room.request_seconds
end

local function own_claim(profile, id, wave)
    for _, row in ipairs(profile.wish_coin_claims or {}) do
        if row[1] == id and row[2] == wave[1] and row[3] == wave[2] then return row end
    end
end

function Room.collected(profile, id, wave, index)
    local row = own_claim(profile, id, wave)
    return row and (row[4] & (1 << (index - 1))) ~= 0
end

function Room.collect(profile, id, wave, index, now)
    if not valid_room(id) or not integer(index, 1, Room.rules.coin_count)
        or Room.collected(profile, id, wave, index) then return false end
    local _, _, _, landed = Room.coin(wave, index, now)
    local reserved = profile.wish_pending and Room.rules.reward or 0
    if not landed or profile.inventory_map[COIN] >= registry.items[COIN].max_stack - reserved then return false end
    local claims = profile.wish_coin_claims or {}
    local claim = own_claim(profile, id, wave)
    if not claim then
        for i = #claims, 1, -1 do
            if claims[i][3] + Room.rules.fireworks_seconds <= now then table.remove(claims, i) end
        end
        if #claims >= MAX_CLAIMS then return false end
        claim = { id, wave[1], wave[2], 0 }
        claims[#claims + 1] = claim
        profile.wish_coin_claims = claims
    end
    claim[4] = claim[4] | (1 << (index - 1))
    profile.inventory_map[COIN] = profile.inventory_map[COIN] + 1
    profile.codex[COIN] = true
    return true
end

return Room
end)()

local SharedPlayerState = (function()
local registry = WorldRegistry
local WishRoom = WishRules

local PlayerState = {}
local SCHEMA_VERSION = 1
local STORAGE_NAME = "star_cute_player"
local PROFILE_KEY = "profile"
local DATA_NOT_FOUND = -10001
local MAX_PLAYER_SCOPE_LENGTH = 50
local MAX_PAYLOAD_LENGTH = 6000
local MAX_REVISION = 9007199254740991
local MAX_DURATION_MS = 3600000
local MOUNT = "mount_star_kite"
local bindings = setmetatable({}, { __mode = "k" })
local writes = {}

local function table_or_empty(value)
    return type(value) == "table" and value or {}
end

local function integer(value)
    if type(value) == "number" then return math.tointeger(value) end
end

local function count(value, upper)
    return math.max(0, math.min(integer(value) or 0, upper))
end

local function player_key(value)
    return type(value) == "string" and #value <= MAX_PLAYER_SCOPE_LENGTH and value:match("%S") and value or ""
end

local function date_key(value)
    if type(value) ~= "string" then return "" end
    local year, month, day = value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    if not year or year < 1 or month < 1 or month > 12 or day < 1 then return "" end
    local lengths = { 31,28,31,30,31,30,31,31,30,31,30,31 }
    if year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0) then lengths[2] = 29 end
    return day <= lengths[month] and value or ""
end

local function claw_ticket(value)
    return type(value) == "string" and #value <= 32 and value:match("^%d+%.%d+$") and value or nil
end

local function restore_claw_pending(raw)
    if type(raw) ~= "table" or type(raw.room) ~= "string" or #raw.room == 0 or #raw.room > 100 then return end
    local player, ticket = integer(raw.player), claw_ticket(raw.ticket)
    if not player or player < 0 or player > 2147483647 or not ticket then return end
    return { room = raw.room, player = player, ticket = ticket }
end

local function origin(player_id, raw)
    raw = table_or_empty(raw)
    local inventory, codex = table_or_empty(raw.inventory_map), table_or_empty(raw.codex)
    local badges, slots = table_or_empty(raw.badges), table_or_empty(raw.altar_slots)
    local pets, fish = table_or_empty(raw.pets), table_or_empty(raw.fish_sizes)
    local scores, daily = table_or_empty(raw.records), table_or_empty(raw.daily)
    local tasks, islands = table_or_empty(raw.quest_progress), table_or_empty(raw.unlocked_islands)
    local state = {
        schema_version = SCHEMA_VERSION, save_revision = count(raw.save_revision, MAX_REVISION),
        player_id = player_id, inventory_map = {}, codex = {}, pets = {}, active_pet = "",
        fish_sizes = {}, badges = {}, altar_slots = {}, unlocked_islands = {},
        quest_step = math.max(1, count(raw.quest_step, #registry.quests + 1)), quest_progress = {},
        records = { parkour_best_ms = count(scores.parkour_best_ms, MAX_DURATION_MS), race_best_lap_ms = {} },
        daily = { claw_date = date_key(daily.claw_date), claw_used = count(daily.claw_used, registry.gameplay.claw.daily_free) },
        cat_found = {}, west_puzzle_solved = raw.west_puzzle_solved == true,
        west_bridge_opened = raw.west_bridge_opened == true,
        claw_lifetime = count(raw.claw_lifetime, 999999),
        last_claw_claim = claw_ticket(raw.last_claw_claim) or "",
        claw_pending = restore_claw_pending(raw.claw_pending),
        total_fish = count(raw.total_fish, 999999), lanterns_launched = count(raw.lanterns_launched, 999999),
        crafts_without_badge = count(raw.crafts_without_badge, registry.gameplay.craft.pity_attempt),
        wish_pending = WishRoom.restore_pending(raw.wish_pending),
        wish_coin_claims = WishRoom.restore_claims(raw.wish_coin_claims),
        mount_unlocked = raw.mount_unlocked == true or count(inventory[MOUNT], 1) > 0,
    }
    for id, item in pairs(registry.items) do
        state.inventory_map[id] = count(inventory[id], item.max_stack)
        state.codex[id] = codex[id] == true or state.inventory_map[id] > 0
    end
    for _, id in ipairs(registry.badge_order) do
        state.altar_slots[id] = slots[id] == true
        state.badges[id] = badges[id] == true or state.inventory_map[id] > 0 or state.altar_slots[id]
        state.codex[id] = state.codex[id] or state.badges[id]
    end
    for _, id in ipairs(registry.pet_ids) do
        local pet = table_or_empty(pets[id])
        local owned = pet.owned == true or state.inventory_map[id] > 0
        state.pets[id] = { owned = owned, bond = owned and count(pet.bond, 100) or 0 }
        state.inventory_map[id] = owned and 1 or 0
        state.codex[id] = state.codex[id] or owned
    end
    local active_pet = type(raw.active_pet) == "string" and state.pets[raw.active_pet]
    if active_pet and active_pet.owned then state.active_pet = raw.active_pet end
    for _, id in ipairs(registry.fish_ids) do
        local sizes = table_or_empty(fish[id])
        state.fish_sizes[id] = {}
        for _, size in ipairs(registry.fish_sizes) do
            local found = count(sizes[size], 9999)
            state.fish_sizes[id][size] = found
            state.codex[id] = state.codex[id] or found > 0
        end
    end
    for _, id in ipairs(registry.island_order) do state.unlocked_islands[id] = id == "main" or islands[id] == true end
    for i, quest in ipairs(registry.quests) do
        state.quest_progress[quest.id] = i < state.quest_step and quest.target or count(tasks[quest.id],quest.target)
    end
    local laps, found = table_or_empty(scores.race_best_lap_ms), table_or_empty(raw.cat_found)
    for _, id in ipairs(registry.race_order) do state.records.race_best_lap_ms[id] = count(laps[id],MAX_DURATION_MS) end
    for _, id in ipairs(registry.cats) do state.cat_found[id] = found[id] == true end
    if state.daily.claw_date == "" then state.daily.claw_used = 0 end
    state.inventory_map[MOUNT] = state.mount_unlocked and 1 or 0
    state.codex[MOUNT] = state.codex[MOUNT] or state.mount_unlocked
    return state
end

function PlayerState.new(player_id)
    return origin(player_key(player_id))
end

local function problem(raw, id)
    if type(raw) ~= "table" then return "invalid_profile" end
    if raw.schema_version ~= nil and raw.schema_version ~= SCHEMA_VERSION then return "unsupported_schema" end
    if raw.player_id ~= nil and raw.player_id ~= id then return "wrong_player" end
    if raw.save_revision ~= nil and count(raw.save_revision, MAX_REVISION) ~= raw.save_revision then
        return "invalid_revision"
    end
end

function PlayerState.restore(player_id, raw)
    local id = player_key(player_id)
    if raw == nil then return origin(id), "new" end
    local invalid = problem(raw, id)
    if invalid then return origin(id), invalid end
    return origin(id, raw), "loaded"
end

function PlayerState.quantity(state, id)
    local item = registry.items[id]
    return item and count(table_or_empty(table_or_empty(state).inventory_map)[id], item.max_stack) or 0
end

function PlayerState.claw_remaining(state, server_date)
    local today = date_key(server_date)
    if today == "" then return nil, "server_date_unavailable" end
    local daily = table_or_empty(table_or_empty(state).daily)
    local limit = registry.gameplay.claw.daily_free
    return daily.claw_date == today and limit - count(daily.claw_used, limit) or limit
end

local function decode(value)
    if type(value) == "table" then return value end
    if type(value) ~= "string" or #value > MAX_PAYLOAD_LENGTH or not dkjson or type(dkjson.decode) ~= "function" then return nil end
    local ok, raw, offset, err = pcall(dkjson.decode, value)
    if ok and not err and type(offset) == "number" and not value:find("%S", offset) then return raw end
end

-- The caller uses DATASTORE in the authenticated player's room context.
function PlayerState.load(player_id)
    local fallback = PlayerState.new(player_id)
    local id = fallback.player_id
    if id == "" then return fallback, "invalid_player_id" end
    if not DouyinNetService or not DouyinNetService.isNetworkSettled or not DouyinDataService then
        return fallback, "storage_unavailable"
    end
    local ok, status, store = pcall(function()
        return DouyinDataService.GetDataStore(STORAGE_NAME, id, false)
    end)
    if not ok or status ~= 0 or not store then return fallback, "store_unavailable" end
    local read, code, value = pcall(function() return store:GetData(PROFILE_KEY) end)
    if not read or (code ~= 0 and code ~= DATA_NOT_FOUND) then return fallback, "read_failed" end
    local exists = code == 0 and value ~= nil
    local state, result = fallback, "new"
    if exists then
        local raw = decode(value)
        local invalid = problem(raw,id)
        if invalid then return fallback, invalid end
        state, result = origin(id,raw), "loaded"
    end
    bindings[state] = { id = id, store = store, revision = state.save_revision, exists = exists }
    return state, result
end

local function persist(binding, payload)
    local encoded = dkjson.encode(payload)
    if type(encoded) ~= "string" or #encoded > MAX_PAYLOAD_LENGTH then return false, "invalid_payload" end
    if not binding.exists then
        -- The SDK has no atomic insert. One designated writer must own first creation.
        local code, current = binding.store:GetData(PROFILE_KEY)
        if code ~= DATA_NOT_FOUND and code ~= 0 then return false, "read_failed", code end
        if code == 0 and current ~= nil then return false, "save_conflict" end
        code = binding.store:SetData(PROFILE_KEY, encoded)
        return code == 0, code == 0 and "saved" or "write_failed", code
    end
    local accepted = false
    local code = binding.store:UpdateData(PROFILE_KEY, function(current)
        local value = decode(current)
        accepted = not problem(value,binding.id) and count(value.save_revision, MAX_REVISION) == binding.revision
        return accepted and encoded or current
    end)
    if code == DATA_NOT_FOUND or (code == 0 and not accepted) then return false, "save_conflict" end
    return code == 0, code == 0 and "saved" or "write_failed", code
end

function PlayerState.save(state)
    local binding = type(state) == "table" and bindings[state]
    if not binding or state.player_id ~= binding.id then return false, "save_not_bound" end
    if not DouyinNetService or not DouyinNetService.isNetworkSettled or not dkjson or type(dkjson.encode) ~= "function" then
        return false, "storage_unavailable"
    end
    if binding.revision >= MAX_REVISION then return false, "revision_limit" end
    if writes[binding.id] then return false, "save_in_progress" end
    local payload = origin(binding.id, state)
    payload.save_revision = binding.revision + 1
    writes[binding.id] = true
    local ok, saved, status, code = pcall(persist,binding,payload)
    writes[binding.id] = nil
    if not ok then return false, "write_exception" end
    if saved then
        binding.revision, binding.exists = payload.save_revision, true
        state.save_revision = payload.save_revision
    end
    return saved, status, code
end

return PlayerState
end)()

local ClawRules = (function()
local registry = WorldRegistry
local PlayerState = SharedPlayerState
local Link = InterconnectRules

local Claw = {}
local rules = registry.gameplay.claw
local FULL = (1 << rules.pool_size) - 1
local MAX_HISTORY = 32
local OPEN_SECONDS = 10

local function finite(n)
    return type(n)=="number" and n==n and math.abs(n)<math.huge
end

local function integer(n, lo, hi)
    return finite(n) and n%1==0 and n>=lo and n<=hi
end

local function token(value)
    return type(value)=="string" and #value<=32 and value:match("^%d+%.%d+$")~=nil
end

local function issued_at(ticket)
    if token(ticket) then return tonumber(ticket:match("^(%d+)")) end
end

local function valid_aim(x,z)
    return finite(x) and finite(z) and math.abs(x)<=rules.limit_x and math.abs(z)<=rules.limit_z
end

function Claw.date(now)
    if not finite(now) or now<1 or now>4102444800 then return nil end
    return os.date("!%Y-%m-%d",math.floor(now)+28800)
end

function Claw.quote(profile, now, payment)
    if not profile then return nil, "profile_unavailable" end
    local day=Claw.date(now)
    local free=PlayerState.claw_remaining(profile,day)
    if free==nil or day<profile.daily.claw_date then return nil,"clock_unavailable" end
    if payment=="wind" then return Link.claw_free(profile) and "wind" or nil,"missing_ticket" end
    if free>0 then return "free",free end
    if Link.claw_free(profile) then return "wind" end
    if PlayerState.quantity(profile,"coin_star")>=rules.coin_cost then return "coin",0 end
    return nil,"missing_coins"
end

function Claw.species(slot)
    return rules.pool_species[math.ceil(slot/2)]
end

function Claw.owns(profile,id)
    return profile and profile.pets[id] and profile.pets[id].owned==true
end

function Claw.apply(profile, receipt)
    if not profile or type(receipt)~="table" or not token(receipt.ticket)
        or not integer(receipt.slot,0,rules.pool_size) then return nil,"invalid_result" end
    if receipt.ticket==profile.last_claw_claim then return nil,"already_claimed" end
    local day=Claw.date(receipt.accepted_at)
    local pending=profile.claw_pending
    local payment=pending and pending.ticket==receipt.ticket and pending.payment
    local mode,remaining=Claw.quote(profile,receipt.accepted_at,payment)
    if not mode then return nil,remaining end
    local pet=Claw.species(receipt.slot)
    local already=pet and Claw.owns(profile,pet) or false
    if mode=="free" then
        profile.daily.claw_date,profile.daily.claw_used=day,rules.daily_free-remaining+1
    elseif mode=="wind" then
        if not Link.use_claw_ticket(profile) then return nil,"missing_ticket" end
    else
        profile.inventory_map.coin_star=PlayerState.quantity(profile,"coin_star")-rules.coin_cost
    end
    if pet then
        profile.pets[pet].owned=true
        profile.inventory_map[pet],profile.codex[pet]=1,true
    end
    profile.claw_lifetime=math.min(999999,profile.claw_lifetime+1)
    profile.last_claw_claim=receipt.ticket
    return {pet=pet,owned=already,paid=mode}
end

function Claw.new_room()
    return {mask=FULL,receipts={},closed={}}
end

function Claw.has_ball(room,index)
    return (room.mask & (1 << (index-1)))~=0
end

function Claw.remaining(room)
    local count=0
    for i=1,rules.pool_size do
        if Claw.has_ball(room,i) then count=count+1 end
    end
    return count
end

function Claw.target(room,x,z)
    if not valid_aim(x,z) then return 0,0 end
    local index,best=0,rules.catch_radius^2
    for i,p in ipairs(rules.slots) do
        local d=(x-p.x)^2+(z-p.z)^2
        if Claw.has_ball(room,i) and d<=best then index,best=i,d end
    end
    if index==0 then return 0,0 end
    local accuracy=math.max(0,1-math.sqrt(best)/rules.catch_radius)
    return index,.12+.88*accuracy^1.55
end

function Claw.receipt(room,player,ticket)
    for i=#room.receipts,1,-1 do
        local r=room.receipts[i]
        if r.player==player and r.ticket==ticket then return r end
    end
end

function Claw.closed(room,player,ticket)
    for _,row in ipairs(room.closed or {}) do
        if row[1]==player and row[2]==ticket then return true end
    end
    return false
end

function Claw.expired(ticket,now)
    local issued=issued_at(ticket)
    return not issued or now>issued+OPEN_SECONDS+rules.target_seconds+rules.grab_seconds+5
end

local function current(room,player,ticket)
    local round=room.round
    if round and round.player==player and round.ticket==ticket then return round end
end

function Claw.open(room,player,ticket,now)
    local issued=issued_at(ticket)
    if not integer(player,0,2147483647) or not issued or not Claw.date(now) then return false,"invalid" end
    if issued<now-OPEN_SECONDS or issued>now+2 then return false,"stale_request" end
    if Claw.closed(room,player,ticket) then return false,"canceled" end
    if room.round then return false,"busy" end
    if Claw.receipt(room,player,ticket) then return false,"already_claimed" end
    room.round={player=player,ticket=ticket,phase="aim",x=0,z=0,beat_at=now,until_at=now+rules.target_seconds}
    return true
end

function Claw.aim(room,player,ticket,x,z,now)
    local round=current(room,player,ticket)
    if not round or round.phase~="aim" or now>=round.until_at or not valid_aim(x,z) then return false end
    if math.abs(x-round.x)<.008 and math.abs(z-round.z)<.008 and now-round.beat_at<.5 then return false end
    round.x,round.z,round.beat_at=x,z,now
    return true
end

local function grab(room,round,x,z,now,random)
    local index,chance=Claw.target(room,x,z)
    local slot=index~=0 and random()<=chance and index or 0
    if valid_aim(x,z) then round.x,round.z=x,z end
    if slot~=0 then room.mask=room.mask & ~(1 << (slot-1)) end
    round.phase,round.slot,round.grab_at="grab",slot,now
    round.until_at=now+rules.grab_seconds
    local receipts=room.receipts
    receipts[#receipts+1]={ player=round.player,ticket=round.ticket,slot=slot,accepted_at=now }
    if #receipts>MAX_HISTORY then table.remove(receipts,1) end
end

function Claw.drop(room,player,ticket,x,z,now,random)
    local round=current(room,player,ticket)
    if not round or round.phase~="aim" or now>=round.until_at then return false end
    grab(room,round,x,z,now,random)
    return true
end

function Claw.cancel(room,player,ticket,now)
    local round=current(room,player,ticket)
    if not round then
        local issued=issued_at(ticket)
        if not integer(player,0,2147483647) or not issued or not Claw.date(now)
            or issued<now-OPEN_SECONDS or issued>now+2
            or Claw.closed(room,player,ticket) or Claw.receipt(room,player,ticket) then return false end
    else
        room.round=nil
        if room.mask==0 then room.mask=FULL end
        if round.phase=="grab" then return true end
    end
    -- A cancel can arrive before its open request on an unordered transport.
    room.closed=room.closed or {}
    room.closed[#room.closed+1]={player,ticket}
    if #room.closed>MAX_HISTORY then table.remove(room.closed,1) end
    return true
end

function Claw.tick(room,now,present,random)
    local round=room.round
    if not round then return false end
    if not present or (round.phase=="aim" and now-round.beat_at>2.8) then
        return Claw.cancel(room,round.player,round.ticket,now)
    end
    if now<round.until_at then return false end
    if round.phase=="aim" then
        grab(room,round,round.x,round.z,now,random)
        return true
    end
    return Claw.cancel(room,round.player,round.ticket,now)
end

function Claw.pack(json,room)
    local wire=json.encode(room)
    return type(wire)=="string" and #wire<=6400 and wire or nil
end

function Claw.unpack(json,wire)
    if wire==nil or wire=="" then return Claw.new_room() end
    if type(wire)~="string" or #wire>6400 then return nil end
    local ok,room=pcall(json.decode,wire)
    if not ok or type(room)~="table" or not integer(room.mask,0,FULL)
        or type(room.receipts)~="table" or #room.receipts>MAX_HISTORY then return nil end
    if room.closed==nil then room.closed={} end
    if type(room.closed)~="table" or #room.closed>MAX_HISTORY then return nil end
    for _,row in ipairs(room.closed) do
        if type(row)~="table" or not integer(row[1],0,2147483647) or not token(row[2]) then return nil end
    end
    local round=room.round
    if round then
        if type(round)~="table" or not integer(round.player,0,2147483647) or not token(round.ticket)
            or not valid_aim(round.x,round.z) or not Claw.date(round.until_at) or not Claw.date(round.beat_at)
            or (round.phase~="aim" and round.phase~="grab") then return nil end
        if round.phase=="grab" and (not Claw.date(round.grab_at) or not integer(round.slot,0,rules.pool_size)) then
            return nil
        end
    elseif room.mask==0 then
        return nil
    end
    for _,r in ipairs(room.receipts) do
        if type(r)~="table" or not integer(r.player,0,2147483647) or not token(r.ticket)
            or not integer(r.slot,0,rules.pool_size) or not Claw.date(r.accepted_at) then return nil end
    end
    return room
end

return Claw
end)()


local Claw = ClawRules
local U = CS.UnityEngine
local Players = CS.DouyinPlayerService
local Network = CS.DouyinNetService
local Utility = CS.DouyinUtility
local Rooms = CS.DouyinRoomService
local log = require("official.core.logger").create("star-cat-claw-room")
local sample_stamp, sample_time
local local_room = Claw.new_room()
local cached_room, cached_wire
local next_tick = 0
local station
local room_id, room_account, room_probe, next_room_probe

local function clock()
    local now=U.Time.realtimeSinceStartup
    local ok,raw=pcall(Utility.GetServerUnixTime)
    local stamp=ok and tonumber(raw)
    if not Claw.date(stamp) then return nil end
    if stamp~=sample_stamp then sample_stamp,sample_time=stamp,now end
    return stamp+math.min(.999,now-sample_time)
end

local function shared()
    return clawLedger~=nil and self:IsSpawned() and Network.isNetworkSettled
end

local function preview()
    return U.Application.platform==U.RuntimePlatform.WebGLPlayer or U.Application.isEditor
end

local function room_identity(player)
    local account=player and player.playerOpenID
    if account~=room_account then
        room_id,room_account,room_probe,next_room_probe=nil,account,nil,nil
    end
    if not account or account=="" then return end
    local now=U.Time.realtimeSinceStartup
    if room_id or now<(next_room_probe or 0) then return room_id end
    local probe={}
    room_probe,next_room_probe=probe,now+3
    pcall(function()
        Rooms.GetCurrentRoomInfo(function(info)
            if room_probe~=probe then return end
            local id=info and info.roomID
            if type(id)=="string" and #id>0 and #id<=100 then room_id=id end
        end)
    end)
    return room_id
end

local function network_room()
    local wire=clawLedger:GetValue()
    if not cached_room or wire~=cached_wire then
        cached_wire,cached_room=wire,Claw.unpack(dkjson,wire)
    end
    return cached_room
end

local function publish(room)
    local wire=Claw.pack(dkjson,room)
    cached_room=nil
    if wire and self:HasOwnership() then
        clawLedger:SetValue(wire)
    elseif not wire then
        log:warnOnce("size","Machine state could not be encoded")
    end
end

local function actor_near(actor,radius)
    if not actor then return false end
    station=station or self.transform:Find("world_anchors/claw_station")
    if not station then return false end
    local spot,pos=station.position,actor.position
    return (pos.x-spot.x)^2+(pos.y-spot.y)^2+(pos.z-spot.z)^2<=radius^2
end

local function player_actor(player_id)
    if type(player_id)~="number" or not math.tointeger(player_id) or player_id<0 or player_id>2147483647 then
        return nil
    end
    local player=Players.GetPlayer(player_id)
    return player and player:GetActor()
end

local function accept(room, action, player, ticket, x, z, now)
    if action=="open" then return Claw.open(room,player,ticket,now) end
    if action=="move" then return Claw.aim(room,player,ticket,x,z,now) end
    if action=="drop" then return Claw.drop(room,player,ticket,x,z,now,math.random) end
    if action=="cancel" then return Claw.cancel(room,player,ticket,now) end
end

function ClawOwnerRequest(action,player,ticket,x,z)
    if not shared() or not self:HasOwnership() then return false end
    if action~="cancel" and not actor_near(player_actor(player),4.6) then return false end
    local data,now=network_room(),clock()
    if not data or not now then return false end
    local changed,reason=accept(data,action,player,ticket,x,z,now)
    if changed then publish(data) end
    return changed,reason
end

function ReadClawRoom()
    local player=Players.GetLocalPlayer()
    local now=clock()
    local local_preview=preview()
    if shared() then
        local id=local_preview and "editor-preview" or room_identity(player)
        return network_room(),player and player.playerID,now,"shared",id,local_preview
    end
    room_id,room_probe,next_room_probe=nil,nil,nil
    if local_preview then return local_room,player and player.playerID or 0,now,"preview","editor-preview",true end
    return nil,nil,now
end

function RequestClaw(action,ticket,x,z)
    local player=Players.GetLocalPlayer()
    if shared() and player then
        if self:HasOwnership() then return ClawOwnerRequest(action,player.playerID,ticket,x,z) end
        self:SendMessageToOwner("ClawOwnerRequest",action,player.playerID,ticket,x,z)
        return true
    end
    if preview() then
        local now=clock()
        if now then return accept(local_room,action,player and player.playerID or 0,ticket,x,z,now) end
    end
    return false,"unavailable"
end

function Update()
    local time=U.Time.realtimeSinceStartup
    if time<next_tick then return end
    next_tick=time+.10
    if shared() then
        if not self:HasOwnership() then return end
        local data=network_room()
        local round=data and data.round
        if not round then return end
        local now=clock()
        if now and Claw.tick(data,now,actor_near(player_actor(round.player),6),math.random) then publish(data) end
    elseif preview() and local_room.round then
        local now=clock()
        if now then
            Claw.tick(local_room,now,actor_near(CS.DouyinActorService.GetLocalActor(),6),math.random)
        end
    end
end
