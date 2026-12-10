local function point(x, y, z)
    return { x = x, y = y, z = z }
end

local function surface(id, island, x, y, z, width, depth, thickness, end_y)
    return {
        id = id,
        island = island,
        position = point(x, y, z),
        width = width,
        depth = depth,
        thickness = thickness,
        end_y = end_y,
    }
end

local function anchor(zone, surface_id, x, y, z)
    return { zone = zone, surface_id = surface_id, position = point(x, y, z) }
end

-- Coordinates use metres in the editor: +X east, +Y up, +Z north.
-- Flat surfaces are centred on position. A ramp starts at position and runs toward +Z.
local registry = {
    palette = {
        indigo = "#161B33",
        teal = "#2EC4B6",
        wood = "#4A3228",
        amber = "#FFB703",
        gold = "#FFE599",
    },
    world = {
        max_walk_radius_m = 120,
        fall_below_y = -8,
        return_after_fall_seconds = 1,
        horizontal_grid_m = 0.5,
        nominal_avatar_height_m = 1.65, -- Recalibrate with the target avatar in local preview.
        min_door_height_in_avatars = 2.2,
        max_step_height_in_avatars = 0.35,
        max_world_capacity_percent = 75,
        building_triangle_budget = { min = 10000, max = 30000 },
        prop_triangle_limit_exclusive = 3000,
    },
    gameplay = {
        guide_seconds = 8,
        collect_cooldown_seconds = 30,
        daily_starsand = 3,
        zipline_seconds = 6,
        craft = {
            duration_seconds = 15,
            taps = 3,
            gold_score = 2,
            teal_score = 1,
            other_score = 0,
            gold_width_percent = 14,
            gold_width_with_aux_percent = 19,
            rarity_min_score = { r = 0, sr = 3, ssr = 5 },
            ssr_pity_attempt = 5,
        },
        altar = { spectacle_seconds = 15, fireworks_count = 12, camera_seconds = 8 },
        mount = { move_speed_multiplier = 1.4, jump_height_multiplier = 1.6 },
        social = {
            lantern_pool_size = 30,
            lanterns_per_celebration = 10,
            fireworks_seconds = 20,
            collect_buff_seconds = 180,
            collect_multiplier = 2,
        },
        hud = { min_touch_px = 56, tap_throttle_ms = 300, corner_width_percent = 22, corner_height_percent = 45 },
    },
    items = {
        mat_starsand = { name = "流光星砂", kind = "material", rarity = "common", max_stack = 99 },
        mat_cloud_feather = { name = "流云羽", kind = "material", rarity = "rare", max_stack = 20 },
        mat_celadon_shard = { name = "青瓷片", kind = "material", rarity = "rare", max_stack = 20 },
        lnt_classic_warm = { name = "暖玉祝愿灯", kind = "lantern", rarity = "r", max_stack = 50 },
        lnt_lotus_cyan = { name = "青莲流光灯", kind = "lantern", rarity = "r", max_stack = 50 },
        lnt_star_fish = { name = "星鲤琉璃灯", kind = "lantern", rarity = "sr", max_stack = 50 },
        lnt_cloud_palace = { name = "凌霄宫灯", kind = "lantern", rarity = "sr", max_stack = 50 },
        curio_sky_lantern = { name = "苍穹星灯", kind = "curio", rarity = "ssr", max_stack = 5 },
        curio_cloud_kite = { name = "流云纸鸢", kind = "curio", rarity = "ssr", max_stack = 5 },
        curio_celadon_bell = { name = "青瓷风铃", kind = "curio", rarity = "ssr", max_stack = 5 },
        mount_star_kite = { name = "星光飞鸢", kind = "mount", rarity = "legendary", max_stack = 1 },
    },
    codex_item_ids = {
        "mat_starsand", "mat_cloud_feather", "mat_celadon_shard",
        "lnt_classic_warm", "lnt_lotus_cyan", "lnt_star_fish", "lnt_cloud_palace",
        "curio_sky_lantern", "curio_cloud_kite", "curio_celadon_bell",
    },
    quests = {
        { id = "q1", label = "Q1", text = "沿廊桥拾取三颗星砂", event = "starsand_collected", target = 3, anchor_id = "collect_01" },
        { id = "q2", label = "Q2", text = "在灯坊炼造首盏天灯", event = "lantern_crafted", target = 1, anchor_id = "workshop_furnace" },
        { id = "q3", label = "Q3", text = "前往祈愿台放飞天灯", event = "lantern_launched", target = 1, anchor_id = "wish_launch" },
        { id = "q4", label = "Q4", text = "集齐三件奇物点亮祭坛", event = "altar_completed", target = 1, anchor_id = "altar" },
    },
    wishes = {
        "逢考必过，高分上岸", "心仪 Offer，稳稳拿捏", "夜灯长明，诸事顺遂", "暴富暴美，烦恼清零",
        "同频好友，岁岁相见", "灵感爆发，代码零 Bug", "山海可平，热爱常在", "今日份好运已送达",
    },
    islands = {
        main = { name = "栖光长街" },
        east = { name = "采星梯田" },
        west = { name = "听风阁楼" },
    },
    zones = {
        { id = "zone_01", island = "main", name = "渡云牌坊" },
        { id = "zone_02", island = "main", name = "灯笼廊桥" },
        { id = "zone_03", island = "main", name = "百工灯坊" },
        { id = "zone_04", island = "main", name = "祈愿天灯台" },
        { id = "zone_05", island = "east", name = "采星梯田" },
        { id = "zone_06", island = "west", name = "听风阁楼" },
        { id = "zone_07", island = "main", name = "观星祭坛" },
    },
    surfaces = {
        surface("main_south", "main", 0, 0, -34, 18, 16, 2),
        surface("lantern_bridge", "main", 0, 0, -11, 7, 30, 1),
        surface("main_plaza", "main", 0, 0, 13, 30, 18, 3),
        surface("workshop_deck", "main", -24, 0, 10, 18, 16, 2),
        surface("wish_deck", "main", 24, 0, 10, 18, 16, 2),
        surface("east_bridge", "main", 42, 0, 10, 18, 7, 0.5),
        surface("west_bridge", "main", -41.5, 0, 10, 17, 7, 0.5),
        surface("altar_ramp", "main", 0, 0, 22, 7, 40, 1, 18),
        surface("altar_deck", "main", 0, 18, 74, 24, 24, 2),
        surface("east_base", "east", 60, 0, 7, 18, 22, 3),
        surface("east_tier_01", "east", 72.5, 2, 7, 5, 9, 2),
        surface("east_tier_02", "east", 79.5, 4, 7, 5, 9, 2),
        surface("east_tier_03", "east", 86.5, 6, 7, 5, 9, 2),
        surface("east_tier_04", "east", 96, 8, 7, 10, 14, 2),
        surface("west_base", "west", -64, 0, 8, 28, 24, 3),
        surface("west_ramp", "west", -57.5, 0, -3, 3, 10, 0.5, 4.5),
        surface("west_upper", "west", -64.5, 4.5, 12.5, 17, 11, 0.5),
        surface("west_balcony", "west", -68.5, 4.5, 19.5, 9, 3, 0.5),
    },
    anchors = {
        spawn = anchor("zone_01", "main_south", 0, 0, -33),
        cloud_arch = anchor("zone_01", "main_south", 0, 0, -30),
        workshop_furnace = anchor("zone_03", "workshop_deck", -24, 0, 10),
        wish_launch = anchor("zone_04", "wish_deck", 25, 0, 10),
        lotus_pad_01 = anchor("zone_05", "east_base", 66, 0, 7),
        lotus_pad_02 = anchor("zone_05", "east_tier_01", 73, 2, 7),
        lotus_pad_03 = anchor("zone_05", "east_tier_02", 80, 4, 7),
        lotus_pad_04 = anchor("zone_05", "east_tier_03", 87, 6, 7),
        lotus_landing_01 = anchor("zone_05", "east_tier_01", 72, 2, 7),
        lotus_landing_02 = anchor("zone_05", "east_tier_02", 79, 4, 7),
        lotus_landing_03 = anchor("zone_05", "east_tier_03", 86, 6, 7),
        lotus_landing_04 = anchor("zone_05", "east_tier_04", 94, 8, 7),
        zip_start = anchor("zone_05", "east_tier_04", 99, 8, 11),
        zip_end = anchor("zone_04", "wish_deck", 20, 0, 15),
        chime_blue = anchor("zone_06", "west_base", -60.5, 0, 5),
        chime_cyan = anchor("zone_06", "west_base", -64.5, 0, 5),
        chime_amber = anchor("zone_06", "west_base", -68.5, 0, 5),
        west_light_gate = anchor("zone_06", "west_upper", -64, 4.5, 12),
        west_chest = anchor("zone_06", "west_upper", -64, 4.5, 15),
        moon_gate = anchor("zone_06", "west_upper", -68.5, 4.5, 17.5),
        altar = anchor("zone_07", "altar_deck", 0, 18, 74),
        altar_slot_sky_lantern = anchor("zone_07", "altar_deck", -4, 18, 77),
        altar_slot_cloud_kite = anchor("zone_07", "altar_deck", 0, 18, 79),
        altar_slot_celadon_bell = anchor("zone_07", "altar_deck", 4, 18, 77),
        spot_01 = anchor("zone_02", "lantern_bridge", 0, 0, -11),
        spot_02 = anchor("zone_04", "wish_deck", 28, 0, 15),
        spot_03 = anchor("zone_06", "west_balcony", -68.5, 4.5, 19.5),
        spot_04 = anchor("zone_07", "altar_deck", 0, 18, 71),
    },
    lotus_route = {
        { launch_id = "lotus_pad_01", landing_id = "lotus_landing_01" },
        { launch_id = "lotus_pad_02", landing_id = "lotus_landing_02" },
        { launch_id = "lotus_pad_03", landing_id = "lotus_landing_03" },
        { launch_id = "lotus_pad_04", landing_id = "lotus_landing_04" },
    },
    zipline = { start_id = "zip_start", end_id = "zip_end" },
    chime_sequence = { "chime_blue", "chime_cyan", "chime_amber" },
    altar_slots = {
        { item_id = "curio_sky_lantern", anchor_id = "altar_slot_sky_lantern" },
        { item_id = "curio_cloud_kite", anchor_id = "altar_slot_cloud_kite" },
        { item_id = "curio_celadon_bell", anchor_id = "altar_slot_celadon_bell" },
    },
    photo_spots = {
        { id = "spot_01", label = "Spot 01", target = point(0, 12, 74) },
        { id = "spot_02", label = "Spot 02", target = point(38, 8, 20) },
        { id = "spot_03", label = "Spot 03", target = point(-68.5, 7, 17.5) },
        { id = "spot_04", label = "Spot 04", target = point(0, 0, 13) },
    },
    collect_points = {},
}

local collect_rows = {
    { "zone_02", "lantern_bridge",       "mat_starsand",       -2.5, 0, -25 },
    { "zone_02", "lantern_bridge",       "mat_starsand",        2.5, 0, -21.5 },
    { "zone_02", "lantern_bridge",       "mat_starsand",       -2.5, 0, -17.5 },
    { "zone_02", "lantern_bridge",       "mat_starsand",        2.5, 0, -7.5 },
    { "zone_02", "lantern_bridge",       "mat_starsand",       -2.5, 0, -3 },
    { "zone_02", "lantern_bridge",       "mat_starsand",        2.5, 0, 1 },
    { "zone_05", "east_base",            "mat_starsand",         56, 0, 5 },
    { "zone_05", "east_base",            "mat_starsand",         59, 0, 11 },
    { "zone_05", "east_tier_01",         "mat_starsand",         72, 2, 4.5 },
    { "zone_05", "east_tier_01",         "mat_starsand",         73, 2, 9.5 },
    { "zone_05", "east_tier_02",         "mat_starsand",         79, 4, 4.5 },
    { "zone_05", "east_tier_02",         "mat_starsand",         80, 4, 9.5 },
    { "zone_05", "east_tier_03",         "mat_starsand",         86, 6, 4.5 },
    { "zone_05", "east_tier_03",         "mat_starsand",         87, 6, 9.5 },
    { "zone_05", "east_tier_04",         "mat_cloud_feather",    96, 8, 10 },
    { "zone_05", "east_tier_04",         "mat_cloud_feather",    98, 8, 5 },
    { "zone_06", "west_base",            "mat_celadon_shard",   -71, 0, 8 },
    { "zone_06", "west_base",            "mat_celadon_shard",   -74, 0, 14 },
}

for index, row in ipairs(collect_rows) do
    local id = string.format("collect_%02d", index)
    local zone, surface_id, item_id, x, y, z = table.unpack(row)
    local entry = anchor(zone, surface_id, x, y, z)
    entry.id = id
    entry.item_id = item_id
    registry.anchors[id] = entry
    registry.collect_points[index] = entry
end

for _, spot in ipairs(registry.photo_spots) do
    local entry = registry.anchors[spot.id]
    spot.position = entry.position
    spot.zone = entry.zone
end

local function readonly(value)
    if type(value) ~= "table" then
        return value
    end
    local entries = {}
    for key, entry in pairs(value) do
        entries[key] = readonly(entry)
    end
    return setmetatable({}, {
        __index = entries,
        __newindex = function() error("world registry is read-only", 2) end,
        __len = function() return #entries end,
        __pairs = function()
            return function(_, key) return next(entries, key) end, nil, nil
        end,
        __metatable = false,
    })
end

return readonly(registry)
