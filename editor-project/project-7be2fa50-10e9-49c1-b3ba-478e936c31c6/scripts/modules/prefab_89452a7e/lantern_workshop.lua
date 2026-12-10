---@id b11d33a2-48d3-4798-b617-dd751181fdce
---@referenceName lantern_workshop.lua

local WorldRegistry = (function()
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
        claw = { target_seconds = 20, daily_free = 3, coin_cost = 5, pool_size = 8,
            pool_species = { "pet_star_cat", "pet_cloud_bunny", "pet_biscuit_turtle", "pet_bell_fox" } },
        fishing = { reel_seconds_min = 8, reel_seconds_max = 12, badge_at_catches = 5 },
        levels = { checkpoint_count = 4, parkour_count = 12 },
        altar = { show_seconds = 18, fireworks = 16, review_seconds = 8 },
        wish = { pool_size = 30, threshold = 10, fireworks_seconds = 20 },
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
local SharedPlayerState = (function()
local registry = WorldRegistry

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
        total_fish = count(raw.total_fish, 999999), lanterns_launched = count(raw.lanterns_launched, 999999),
        crafts_without_badge = count(raw.crafts_without_badge, registry.gameplay.craft.pity_attempt),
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
local PlazaRules = (function()
local registry = WorldRegistry
local PlayerState = SharedPlayerState

local Plaza = {}
Plaza.__index = Plaza

local rules = registry.gameplay.craft
local STARSAND = "mat_starsand"
local CRAFT_BADGE = "badge_craft_lantern"
Plaza.auxiliaries = { "mat_cloud_sugar", "mat_celadon_star" }
local auxiliaries = { mat_cloud_sugar = true, mat_celadon_star = true }
local rewards = {
    r = { "lnt_warm_bun", "lnt_peach_cat" },
    sr = { "lnt_jelly_fish", "lnt_star_palace" },
}

local function advance(profile, event)
    local step = profile.quest_step
    local quest = registry.quests[step]
    if not quest or quest.event ~= event then return end
    local count = math.min(quest.target, profile.quest_progress[quest.id] + 1)
    profile.quest_progress[quest.id] = count
    if count == quest.target then
        profile.quest_step = step + 1
        if event == "starsand_collected" and profile.badges[CRAFT_BADGE] then
            advance(profile, "craft_badge_earned")
        end
    end
end

function Plaza.new(profile)
    return setmetatable({ profile = profile }, Plaza)
end

function Plaza:collect(id)
    if id ~= STARSAND and not auxiliaries[id] then return false end
    local profile = self.profile
    local count = PlayerState.quantity(profile, id)
    if count >= registry.items[id].max_stack then return false end
    profile.inventory_map[id], profile.codex[id] = count + 1, true
    if id == STARSAND then advance(profile, "starsand_collected") end
    return true
end

function Plaza:begin(now)
    if self.round then return false, "busy" end
    if PlayerState.quantity(self.profile, STARSAND) < rules.cost then
        return false, "missing_materials"
    end
    self.round = { start = now, deadline = now + rules.seconds, taps = 0, score = 0 }
    return true
end

local function cursor(round, now)
    return 1 - math.abs((math.max(0, now - round.start) / rules.sweep_seconds) % 2 - 1)
end

local function perfect_width(round)
    return rules.perfect_width * (round.auxiliary and rules.auxiliary_width_multiplier or 1)
end

function Plaza.zone_edges(width)
    local gold = width / 2
    local teal = gold + rules.teal_width / 2
    return { 0, .5 - teal, .5 - gold, .5 + gold, .5 + teal, 1 }
end

function Plaza.score_at(position, width)
    local distance = math.abs(position - .5)
    if distance <= width / 2 then return 2 end
    if distance <= (width + rules.teal_width) / 2 then return 1 end
    return 0
end

function Plaza:view(now)
    local round = self.round
    if not round then return nil end
    return {
        seconds = math.max(0, math.ceil(round.deadline - now)),
        cursor = cursor(round, now), perfect_width = perfect_width(round),
        score = round.score, remaining = rules.quench_count - round.taps,
        auxiliary = round.auxiliary, can_select = round.taps == 0,
        last_hit = round.last_hit,
    }
end

function Plaza:toggle_auxiliary(id, now)
    local round = self.round
    if not auxiliaries[id] or not round or round.taps > 0 or now >= round.deadline then
        return false, "selection_closed"
    end
    if round.auxiliary == id then
        round.auxiliary = nil
    elseif PlayerState.quantity(self.profile, id) > 0 then
        round.auxiliary = id
    else
        return false, "ingredient_unavailable"
    end
    return true
end

local function reward_for(profile, tier)
    if tier == "ssr" then
        if not profile.badges[CRAFT_BADGE] then return CRAFT_BADGE end
        return "curio_craft_lantern"
    end
    local first, second = table.unpack(rewards[tier])
    if PlayerState.quantity(profile, first) <= PlayerState.quantity(profile, second) then return first end
    return second
end

function Plaza:finish(reason)
    local round = self.round
    self.round = nil
    if not round then return nil end
    if reason ~= "completed" and reason ~= "timeout" then return { reason = reason } end

    local profile, auxiliary = self.profile, round.auxiliary
    local sand = PlayerState.quantity(profile, STARSAND)
    local extra = auxiliary and PlayerState.quantity(profile, auxiliary)
    if sand < rules.cost or (auxiliary and extra < 1) then return { reason = "missing_materials" } end

    local grade = round.score >= 5 and "ssr" or (round.score >= 3 and "sr" or "r")
    local misses = profile.crafts_without_badge
    local pity = grade ~= "ssr" and misses >= rules.pity_attempt
    if pity then grade = "ssr" end
    local item = reward_for(profile, grade)
    local previous = PlayerState.quantity(profile, item)
    if previous >= registry.items[item].max_stack then return { reason = "reward_full" } end

    -- Apply the whole settlement in one Lua step, after checking every input and output balance.
    profile.inventory_map[STARSAND] = sand - rules.cost
    if auxiliary then profile.inventory_map[auxiliary] = extra - 1 end
    profile.inventory_map[item], profile.codex[item] = previous + 1, true
    profile.crafts_without_badge = grade == "ssr" and 0 or misses + 1
    if item == CRAFT_BADGE then
        profile.badges[item] = true
        advance(profile, "craft_badge_earned")
    end
    return { reason = reason, item = item, grade = grade, score = round.score, pity = pity }
end

function Plaza:tap(now)
    local round = self.round
    if not round then return nil end
    if now >= round.deadline then return self:finish("timeout") end
    if round.next_tap and now < round.next_tap then return nil end
    round.next_tap = now + registry.hud.debounce_seconds
    round.last_hit = Plaza.score_at(cursor(round, now), perfect_width(round))
    round.score, round.taps = round.score + round.last_hit, round.taps + 1
    if round.taps == rules.quench_count then return self:finish("completed") end
end

function Plaza:tick(now)
    if self.round and now >= self.round.deadline then return self:finish("timeout") end
end

return Plaza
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
local WorkshopGlyphs = (function()
return {
    em=34, cell_w=42, cell_h=47, pad_x=4, columns=14,
    width=588, height=940,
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
        [10003] = { 95, 34.000 },
        [19968] = { 96, 34.000 },
        [19969] = { 97, 34.000 },
        [19977] = { 98, 34.000 },
        [19981] = { 99, 34.000 },
        [19982] = { 100, 34.000 },
        [19990] = { 101, 34.000 },
        [20013] = { 102, 34.000 },
        [20048] = { 103, 34.000 },
        [20113] = { 104, 34.000 },
        [20116] = { 105, 34.000 },
        [20195] = { 106, 34.000 },
        [20313] = { 107, 34.000 },
        [20445] = { 108, 34.000 },
        [20809] = { 109, 34.000 },
        [20820] = { 110, 34.000 },
        [20923] = { 111, 34.000 },
        [20986] = { 112, 34.000 },
        [20998] = { 113, 34.000 },
        [21097] = { 114, 34.000 },
        [21253] = { 115, 34.000 },
        [21306] = { 116, 34.000 },
        [21345] = { 117, 34.000 },
        [21435] = { 118, 34.000 },
        [21451] = { 119, 34.000 },
        [21516] = { 120, 34.000 },
        [21548] = { 121, 34.000 },
        [21796] = { 122, 34.000 },
        [22242] = { 123, 34.000 },
        [22312] = { 124, 34.000 },
        [22343] = { 125, 34.000 },
        [22346] = { 126, 34.000 },
        [22363] = { 127, 34.000 },
        [22402] = { 128, 34.000 },
        [22659] = { 129, 34.000 },
        [22812] = { 130, 34.000 },
        [22823] = { 131, 34.000 },
        [22825] = { 132, 34.000 },
        [22855] = { 133, 34.000 },
        [22909] = { 134, 34.000 },
        [22987] = { 135, 34.000 },
        [23376] = { 136, 34.000 },
        [23453] = { 137, 34.000 },
        [23456] = { 138, 34.000 },
        [23467] = { 139, 34.000 },
        [23567] = { 140, 34.000 },
        [23707] = { 141, 34.000 },
        [24037] = { 142, 34.000 },
        [24039] = { 143, 34.000 },
        [24050] = { 144, 34.000 },
        [24065] = { 145, 34.000 },
        [24066] = { 146, 34.000 },
        [24120] = { 147, 34.000 },
        [24187] = { 148, 34.000 },
        [24213] = { 149, 34.000 },
        [24320] = { 150, 34.000 },
        [24377] = { 151, 34.000 },
        [24425] = { 152, 34.000 },
        [24471] = { 153, 34.000 },
        [24517] = { 154, 34.000 },
        [24700] = { 155, 34.000 },
        [24895] = { 156, 34.000 },
        [25343] = { 157, 34.000 },
        [25423] = { 158, 34.000 },
        [25910] = { 159, 34.000 },
        [25918] = { 160, 34.000 },
        [26009] = { 161, 34.000 },
        [26029] = { 162, 34.000 },
        [26126] = { 163, 34.000 },
        [26143] = { 164, 34.000 },
        [26230] = { 165, 34.000 },
        [26262] = { 166, 34.000 },
        [26376] = { 167, 34.000 },
        [26412] = { 168, 34.000 },
        [26421] = { 169, 34.000 },
        [26495] = { 170, 34.000 },
        [26497] = { 171, 34.000 },
        [26522] = { 172, 34.000 },
        [26524] = { 173, 34.000 },
        [26691] = { 174, 34.000 },
        [26825] = { 175, 34.000 },
        [27425] = { 176, 34.000 },
        [27597] = { 177, 34.000 },
        [27700] = { 178, 34.000 },
        [27728] = { 179, 34.000 },
        [27785] = { 180, 34.000 },
        [27827] = { 181, 34.000 },
        [27969] = { 182, 34.000 },
        [28014] = { 183, 34.000 },
        [28023] = { 184, 34.000 },
        [28140] = { 185, 34.000 },
        [28165] = { 186, 34.000 },
        [28216] = { 187, 34.000 },
        [28286] = { 188, 34.000 },
        [28369] = { 189, 34.000 },
        [28385] = { 190, 34.000 },
        [28526] = { 191, 34.000 },
        [28779] = { 192, 34.000 },
        [28783] = { 193, 34.000 },
        [28789] = { 194, 34.000 },
        [28860] = { 195, 34.000 },
        [28902] = { 196, 34.000 },
        [28909] = { 197, 34.000 },
        [29233] = { 198, 34.000 },
        [29255] = { 199, 34.000 },
        [29392] = { 200, 34.000 },
        [29483] = { 201, 34.000 },
        [29645] = { 202, 34.000 },
        [29705] = { 203, 34.000 },
        [29827] = { 204, 34.000 },
        [30028] = { 205, 34.000 },
        [30334] = { 206, 34.000 },
        [30415] = { 207, 34.000 },
        [30721] = { 208, 34.000 },
        [30722] = { 209, 34.000 },
        [31048] = { 210, 34.000 },
        [31085] = { 211, 34.000 },
        [31186] = { 212, 34.000 },
        [31354] = { 213, 34.000 },
        [31456] = { 214, 34.000 },
        [31548] = { 215, 34.000 },
        [31661] = { 216, 34.000 },
        [31665] = { 217, 34.000 },
        [31958] = { 218, 34.000 },
        [32771] = { 219, 34.000 },
        [32819] = { 220, 34.000 },
        [32972] = { 221, 34.000 },
        [32982] = { 222, 34.000 },
        [33030] = { 223, 34.000 },
        [33457] = { 224, 34.000 },
        [33639] = { 225, 34.000 },
        [33719] = { 226, 34.000 },
        [33804] = { 227, 34.000 },
        [34255] = { 228, 34.000 },
        [34425] = { 229, 34.000 },
        [34588] = { 230, 34.000 },
        [34913] = { 231, 34.000 },
        [35266] = { 232, 34.000 },
        [35831] = { 233, 34.000 },
        [35868] = { 234, 34.000 },
        [35895] = { 235, 34.000 },
        [35930] = { 236, 34.000 },
        [36275] = { 237, 34.000 },
        [36339] = { 238, 34.000 },
        [36710] = { 239, 34.000 },
        [36741] = { 240, 34.000 },
        [36798] = { 241, 34.000 },
        [36807] = { 242, 34.000 },
        [36816] = { 243, 34.000 },
        [36864] = { 244, 34.000 },
        [36865] = { 245, 34.000 },
        [36895] = { 246, 34.000 },
        [36898] = { 247, 34.000 },
        [37266] = { 248, 34.000 },
        [37319] = { 249, 34.000 },
        [37329] = { 250, 34.000 },
        [38035] = { 251, 34.000 },
        [38083] = { 252, 34.000 },
        [38107] = { 253, 34.000 },
        [38134] = { 254, 34.000 },
        [38182] = { 255, 34.000 },
        [38271] = { 256, 34.000 },
        [38598] = { 257, 34.000 },
        [38646] = { 258, 34.000 },
        [38738] = { 259, 34.000 },
        [38901] = { 260, 34.000 },
        [39030] = { 261, 34.000 },
        [39057] = { 262, 34.000 },
        [39063] = { 263, 34.000 },
        [39118] = { 264, 34.000 },
        [39134] = { 265, 34.000 },
        [39532] = { 266, 34.000 },
        [40060] = { 267, 34.000 },
        [40100] = { 268, 34.000 },
        [40120] = { 269, 34.000 },
        [40482] = { 270, 34.000 },
        [40784] = { 271, 34.000 },
        [40863] = { 272, 34.000 },
        [65306] = { 273, 34.000 },
    },
    data={
        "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",
        "IAMf8AALDwZwBx8EEAMODwfwBQ4PA/ADCg8H8AEODwNQHwJACw8M8AYLDwNADg8BMB9ABg8J8AMLDweACR8G8AMDEXAHDw4vDgVwEQPgAhHQAQof",
        "B/AGCw8H4A4PA/ABBw8NWw4PBQANLwsFUAgPCPABCA8JQAgPDCABDg8DMAwPCMACQCEHDw0wCg4HEAwPBxACHwPgCw8JBQ8XHwggCQwGEAwPBxAB",
        "HQPABB9QAQwPDCADDg8JIAQPDvAUDA8JMAEPCPAACw8GcAEKBDAGHwLwBA4PA0ABAgGgCg8H8AEODwNQHwIwAi8KAfAECw8DQA4PATAfQAYPCfAD",
        "Cw8HcAUfB/AE/w4B0Ar/BQnwBQsPB+AODwPwAQefBQABBAkvDQUwBg8K8AEIDwlABw8LMAwPBjALDwewAw0HMAUPDgANDwYgCg8GEAgPChABHwLg",
        "AQwPCA8ODw4EMAoPBhAIDwogHwLAAR8CUAIODwgAAQwPDQEgBg8M8BMEHwJABPABCw8G8AALDwvwBA4PA0AH7wfwAQ4PA1AfAjAJDwsODw0D8AML",
        "DwNADg8BMB9ABg8J8AMLDwdgAQ4PCvAFDx2cDR+sHQ8BkAMLBQEJDawObA0EEAEE8AELDwfgDg8D8AEHDwdQCg8FMAEHDh8LAhAFDwvwAQgPCUAG",
        "DwowCg8IMAoPB7AFDw4CIAQPDQAGDw0gCQ8GEAYPDCAfAfAAAh4fCwJACQ8GEAYPCyAfAtANDwVgBh8DCQ8OAjAIDwvwEwgPC/AICw8G8AACHwbw",
        "Aw4PA0AH7wfwAQ4PA1AfAiABDg8CAw0PDgTwAgsPA0AODwEwH0AGDwnwAwsPB2AKDwwB8BIBH/AJCx8OCgSAAQsOAmACBwwfAvAAC/8DA/ABBw8H",
        "UAoPBVABCC8IAAQPDfABCA8JQAYPCjAJDwgwCg8HwAsPCiADDwwQDQ8EEAkPBRAFDwwgHwHwAQcfCWAJDwUQBQ8MIA4PAdALDwdwCg8OHwVACQ8J",
        "8BMMDwYwAsABDw4tHw4dDg8JsAgPDgHAAgEgDg8DAAESABGwCg8HsAIBIA4PAxABAgEAHwIgBA8LEAEKHwawAgEgCw8DEAECAP8ACfADCw8HUAQf",
        "A/ATAR/wCQYKDi8MBVAEDQ8OBEAFCz8OCPAACw8N6x8D8AEHDwdQCg8FcAILDwsAAw8O8AEIDwlABg8KMAkPCDAKDwfAAg4PAhADDwwQCQ8JEAkP",
        "BRAEDwwgHwGgBg4NPB8NPA0OBAkPBRAEDwwgDg8B0AkPCXABDh8IUAoPCPASAR8CIAQOCLABvwkAAZABDg8IsAK/4AoPB6ACvwcAHwIgCQ8GMAof",
        "ApADrwsBDVwfXA0J8AMLDwdQDA8J8AsKix+rDAbgAwgOHw0GEAIKHwsCIAEHDS8LBgPwAgsPB+AODwPwAQcPB1AKDwWQBggAAh/wAQgPCUAGDwow",
        "CA8JMAoPB9AIDwkQAw8MEAUPDhAJDwUQBA8MIB8BoAbvBAkPBRAEDwwgDg8B0AcPCnACDR8BUAsPB/ASBQ8NIAcfDgGwAgEgCw8GICEfni8CoAIO",
        "PR89DuAKDwegAg8OLR89DgcAHwIgDQ8DQAsFoAMPHh0fDg0eC3Af8AsLDwdABA8OAfALDf8HB/ACBQsfDQQCHgYgAQgOHwwGAfAFCw8H4A4PA/AB",
        "Bw8NXA4PBcACH/ABCA8JQAYPCjAIDwkwCg8H0AIPDhADDwwQAR8EAAkPBRAEDwwgHwGgEUAGDwdAAgEJDwUQBA8MIA4PAdAGDwtgAQwvBVAMDwbw",
        "EggPCgABCh8NA/ACCw8GQAHfB/ACDg8D8AMKDwfwAQ4PA1AfAhABH0AR8AILDwOwH/AEAgFADA8HQAsPCJABAvAADA8EYAgPB5AR8AQDCx8KAwEg",
        "BQ4fCgPwCAv/AwPwAQifBnAFBCABHwHwAAgPCUAGDwowCA8JMAoPB+AMDwUAAw8MIAwPCAAJDwUQBA8MIB8B8AIGDwdgCQ8FEAQPDCAODwHQBQ8M",
        "YAsPDggPDFAMDwbwEgoPBwUOHwkB8AMLDwZQAgGgAvADDg8DQAIBsAoPB/ABDg8DUN8I8AILDwNQAUAfQBGwAv8OAuAMDwRgCA8H8BIFDQ8NBAAB",
        "Ch8JAvAKCvsCDATwARFwAXADDg8DEAEfAvAACA8JQAYPCjAIDwkwCg8H4AcPCAADDwwgBQYBAAkPBRAEDwwgHwHwAgYPB2AJDwUQBA8MIA4PAdAE",
        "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",
        "HwXwAQefAAEfARABHwIgCQ8I0AafBwAfAoAJDwfQBo8NAAEPDpAJDwbwBAsPB4ABCh8NBPADAg4fBGAIDweQEcAFDKsMDw67DAfAEZADDw2gEcAR",
        "cAUhAAbPBKABMAgPCaAIDwnwBwcPBxAKXwhQCw8H8AMPDiAGDwcgDA8CUA0PBfAEAh8B8AINDwXwAALwAAYPDTACAfABDR9eDwxADA8KAw4PBvAC",
        "AQ4fTh8ABw8KIAEfAiAEDw3gDR9uBgAfAoAJDwfgDQ8OPR4NAAHfBvAEDA8HoAUOHwjwAwT/CAXwCgQPC/ALBf8KB8AIvwkAAR8CgBGgBx8eLx4f",
        "BVAEDw7wBwcPBxAKDwMgEVAHDwzwAw8OIAYPByAMDwJQCA8K8AQCHwHwAg0PBeAC/wMN8AcFDw5gAUADHw4PCPAEBw8NUAEACw8EIAEfAjAODALQ",
        "BQ8OAXAfnQ4PCOAGDw1wAg0cGw4PDCssBvAEDA8HsAILHwXwAwcfDGsMHwxbHA0F8AACAXAEDwuQEeAFDZsMDw6rDAbACB0sDg8OHB0JEAsPB/AG",
        "B68GAkABHwNgAQLACA8IEAoPA0ACATAEHwEgARKwDw4gBg8HIAwPAhEwBB8BMBHAA/8HBuAC/wMO8AgNDwbACR8K8AYODwVwBDABHwIwAvABDg8G",
        "YAHfCPAADQ8EwAkPCPALDA8I0AoG8AUKDwpgBQ8M8AoC/wgF8AsDDw3wDwIfBGAHDwvwBgECgAEC/wIIwAUHBRALDwNADd8HsM8CCt8JwAT/Bwfg",
        "AQQD8gADBfAICA8NwAEODwbwBgoPC8ACHwPwBgkPDHACsBHwAAcPC8AEDw3wCw4PCfAVAQ4PBkABDQ8E8AoCDg38BA0OBfALAw8O8A8KDwtwBA8O",
        "8BIBDw7dDg8I8AILDwNADB2MHQ4HoAENHGssAgodnA0OCcABAgHwAwECAfAsAwgF0AYF8AcFCgbAAhkD8AYECATwFwMKBtAMCgHwMwYPDgIwBA4K",
        "8EAEHQHwDQENDwJwAg0KAvA3CgwE8P/wVwEFAmAB8GMC8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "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",
        "Ag8O4A4PBfAFBg8LEAEGDg8LBggKDA5fDh8F8AEFDwswDA8EAAIIDQ8HIAgfCfADBQ8LMAILHwdgBA4PDAHwAgUPCxAFDB8IIAQPCyABCR8MAvAB",
        "Bg8KEAIBYAwPAmABArAErw4ABQINHBsNDw0bLAnwBAIMDwwBBQ8MAAUfB/AKAx8DMAYPDEAEHwLwBgwPBbABQAoPCNAODxAIDwYgCQcQAR8BEAYP",
        "CSACHgLwCg4PAvAODQ8SBQkGAg8MMAoPBTALDwTwAAUPCyADDB8GoAgfA/AAAg8O4A0PBfAFBg8LMAQPDgFAAwUICw4fDPACBQ8LMAwPBDAUEAkf",
        "B/AEBQ8LUAkfBUAGHwoB8AMFDwswBg4PCwEABA8LEAYODw4H8AMGDwqgDA8C8AUEDwhwDA4KDwRACA8G8AsBCg8LBQ8LBA8OBPALDA8KQAYPDFAN",
        "DwrwBgwPBbAJCwMgCA8K0A4PEAgPBhABDg8LAgAMDwMQBg8JEAINDw0C8AoODwLwDg0PAjACDwwwCg8FMAsPBPAABQ8LQAkfBoAEHwfwAQIPDuAN",
        "DwXwBQYPC0ALDwiAAx8F8AIFDwswDA8EUAELHwbwBQUPC2AJDw4CIAkfCPAFBQ8LQAMMDwwBBA8LAwwfCgLwBAYPCjACAUAMDwJAAQLQBA8IcAwO",
        "Bg8NQAgPBvANCw8NDw0eA/AMBQsCQAYPDFAGCALwBgwPBaABDg8HIAcPC9AODxAIDwYQAgkfDgUKDwUQBg8JAAINDw0C8AsODwLwDg0PAjACDwww",
        "Cg8FMAsPBPAABQ8LUAgfBGABDg8K8AICDw6AAwEwDQ8F8AUGDwtAAw8OAXALDwvwAwUPCzAMDwRAAg0vCwLwBAUPC3AMDwoAAgwPDgTwBgUPC1AB",
        "CQ8MBA8OHwsD8AYGDwogAv8ACtAEDwgGAVAMDgAKDwYwCA8G8AIRgAEMPwSQEcABAgGABg8MkAECAcACASAMDwUQAQIBUAcPDgEgBQ8N0A4PEAhP",
        "EgofDQ8HEAYPCQMODwwB8AABoA4PAlARAvAFDQ8CMAIPDDAKDwUwCw8E8AAFDwtgCg8NYAsPDQHwAgIPDoANDAIgDQ8F8AUGDwtQDA8HYAQfAvAD",
        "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",
        "AQsG8AYBCg8EYAoOLw0G8AABCQ8DoAEODwlQCA4IsAUBsBKxAgMCoAKvDg0cCgkIBwUEAwEQCg8OA9ADHwACDgoCcAEFAAxPAuABUAgfCgKACQ4v",
        "DQkB8AAHYAcPDFAIDh8ODAPwAREgBwtQAgYKDA6PBPAABg8N0A4PBfABCQYQCB8OCgFABw0ODw4LAvADAgwNAbADBwkLDR5PHgPwAQQfAVAFvwmw",
        "AQUJDS8NBdAFDS8OCgfQDF8ECB8MA6ADDQ8OAvAFAg0PDgJQDV/wAAENDwswAWAEDg8IMAovA6AODwwIA4AH7wmgBAxbLB0Onw4NDw4D4AIPDgAH",
        "LwdQAQwPBAIBAAENDwTQBw0CQAcNLwhgBm8K4AQPDQRABg8KUAwPDg0fC/ABBw0EEA4PCiABCd8I8AAFH94fBPAACA8MEAsPDh8IQAtPDgHwAgQf",
        "CoAECQ7fB/ABBB9gCA8NAwEwAQMJHwHgAwkOHwwCkAILLwwF8AEFAwEQCg8KAAcOHwSABA4fCMACBANgAg0PC0ABBQIBAAIfArABCgIAAx8EIA2v",
        "BRAGHw0PB5ADTw4KBQEwBQjvCfAIAw8MAQIDBAYHCAsfDQLwAAIPDhACCR8KMAENDw4EMAwPBcADHw0CUAQMHwwCQAgPCgEAAQcfAdAFLwoCIAYP",
        "ClACIAQPDfABDR8JAQMODwkAAg0fCwYDAgEgERIT8AAF/wIE8AAEHwEAAhAGDwpABAIQAw4PBvADBR8GUAILPwwJBgUEMxQFBgXwAQQPDmAIDwmA",
        "DQ8F8AEBBw4fBnAEDh8LBPAIBA8NEAIMDw4EYAIODw0D0AcPC3ADHwWQDg8CsAkPDBAIDwogDQ8rDw0rCg8OEQ4PBQIPC6ABAwUJDD8LBhEPDgIw",
        "Ah8BQBHwCAMPDFADDQ8MAvABAg8OMAQNDwoQBA4PDAJADA8F0AgfDQFgBg4PDgUwCQ8HMA4PA+AMLw4HEAYPCpADDw3wAQgvDRMODw0ODwwCMAoM",
        "BvAHBA8N0A4PBPABDQ8FMAUPCgAKBWAIDwpQAgGwCA8OAjAFDh8JDg8E8A4EDw5gCA8JgAoPB/ADAgofCFAGHw4G8AoCHzAKDw4DQAENDwwB4AcP",
        "C1AfAggPDJAODwKwAQ0PBQACDw4BEA0PEAIPCSABDA8KCQ8KEA4N8AABDg8OLwwPCkACHwHwDwMPDFAHDgnwAwIPDkABDQ8GBx8JAVAMDwXgBx8L",
        "cAELHwUgCQ8HMAsPBuALDwoMHwsABg8KkAMPDfABBA8eHwUDDh8JUAsPBvAHBA8N0A4PBPABCg8IMAUPCgcfCQFABQ8MQAENCsAMDwkgBh8KAgAO",
        "DwTwDgQPDmAIDwmACA8K8AUIHwYwBR8MAvAEAVABHwEwCg8MQAsPDQHwAAYPDlwfEQ4PA4AODwLABQ8MEAwPBRANDxACDwkwAg4vAhAMD/ABDg8C",
        "AwgNHwRAAh8B8AUIDHsMDw5rDAsMCfABAg8OUAIvDQRwDA8F8AAIHweACR8EEAkPBzAJDwjgCw8HAAYODQAG3w3wAQMPDAEJDwYABQ8MYAoPBvAH",
        "BA8N0A4PBPABBw8KMAUPCgEIHw0CMAQPDUAKHwSwBB8CAAQfCCAODwTwDgQPDmAIDwmABg8M8AYHHwIQAw4PCwHwBQkNAzABHwEwAQ0PBSAEDw4C",
        "8AEFnwEACQ8IgA4PAtANDwEACA8IEA0PEAIPCUAHHwogCgPwAQ4PAhADDw1QAh8B8AUI/wYK8AECDw4QAgEgCQ8KQAECIAwPBfABCx8CMAsCIAoP",
        "DgEACQ8HMAgMBeALDwcQAQcABg8NmgsPDfABAw8MEAUEAAUPCwAJAjAKDwUwF/ABBA8N0A4PBPABBA8MMAUPChADDQ8OBCAEDw0wBx8I0AsPCQEO",
        "DwgwDg8E8A4EDw4wARAIDwmABQwF8AAGAkALDwoQCw8LEALwAwIOHwggAR8BQAUPDSANDwXwAgUPC1AfAQAFDwyADg8C0AgPBQAFDwsQDA8QAg8J",
        "EAEgDg8F8AYODwIQCg8FUAIfAfAFCA8IYAMPDHAHDwnwAQIPDhAO3wEQDA8F8AEBDQ8LIAYPDTALDwsACQ8H8AYLDwdABg8KkAMPDfABAw8MQAUP",
        "CwcPDQEgCg8FIAIODwPwAAQPDdAODwTwAQIPDjAFDwogAQsfBBADDwwgAg4PCuAEDw4KDwpADg8E8AkCMAQPDiAFDwsECA8JgAHwAQsPDAEwAQ4P",
        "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",
        "Dh8G4B8BgAUPDpACH8ACCA4PDgcMDwYQDx08DR8NTB0PAbAFDwtQHwEQBw8JcA4PAtAJXwUADA8QAg8JEAIACw8DEAgPCNAODyAODwIQBw8GUAIf",
        "AfAIAggOzwkwAuAGHw4gCw8KGQsPDCkPDTAMDwXwAQENDwoADg8FEAcPCyADDw4wDA8G8AELDwfwEhEQAw8N0AgfB/AKBx8KQAEMDw4G8AUKDwYg",
        "BQ8KQAUfBQg/DvAPDg8E8A8KDwxQCA8JUAINHwPQHwGAAhaQAh/gAQkvDgGQHwJAAeAFDwtQHwEQBw8JcA4PAtAIDwUQCQ8FAAyPAAwPARAGDwzQ",
        "Dg8gDg8CEAcPBlACHwHwAwELBzAFPwkBEBECBh8CEAENCuAIDw4BEAuvDTAMDwXwAAEMDwwBAAsPCBAHDwsgAw8OMAwPBvABCw8HEAIB8AERApAI",
        "Tw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzwBQGADg8EcAHwBgEODwdACQ8JYAEMBeAfAfAGAh/wAQQfDgSQHwIwCQ0B",
        "0AUPC1AfARAHDwlwDg8C0AgPBRAJDwUACXoLAA0PARACBwHQDg8gDg8CEAcPBlACHwHwAwUfBSAFDwoFDQ8OB0AJDwYQCQ8NAeAMDwoQCw8BEAYP",
        "BiAPDTAMDwXgAQwPDQEQBw8LEAcPCyADDw4wDA8GsAVfCBAL/wQLkAhPDnAG3wzwBgYfCBALDw0C8AcJDwYgBQ8KAAQDMAUfCgACDQ8K8AQNH24f",
        "bi8B8AYGDw4BMAkPCvAJ/wzwAQgPDh8GgB8CIAkfBdAFDwtQHwEQBw8JcA4PAtAIDwUQCQ8FsA4P8AQODyAODwIQBw8GUAIfAfAEBQ8OAhAFDwoQ",
        "Bg4PDAMgBg4FAAYfA/AAAh8EAAsPARAGDwYgDw0DDh0fDg0OC7ALDw4DIAQPDRAHDwsgAw8OMAwPBrAFXwkQCg0cSwwPDlscDQqQESABAnARQAoP",
        "BTABAvAHBh8HCQ8NAvAICQ8OLQ4PCgIODwgBIA0PAxABDA8L8AMM/wXwCA0PBzALDwvwCAH/DAHgBh8DBx8HcB8DAAELHwXgBp8BEAe/A9AIDwUQ",
        "CQ8FsA8OQAEDwA4PIA4PAhAHDwZQAh8B8AUHDwsQBQ8KIAEKHwcQEQAEHwXwAggPDQALDwEQBg8GIA8NA38LsAoOAzACHxAHDwsgAx8wDA8GsAEC",
        "ARABEqABDw3wEQIwAgsEAAoPBQEJC/AABQ0EcAkvDgOABwwBwAlvCgILHw0DAAcPCzABDA8L8AILDwbwAAMf8AgGBEABAhES8AYB8AoC4AgfBhAG",
        "HwVQAR8DAQ0PDgTwAAYNfA0CEAgOnQ4E0AkPBRAK/wcBsA4PIA4PAhAHDwZQAh8B8AICBQQADA8FAAUPCjACBQ4PCgEQBA4PBwMGBLACIAEOBwEN",
        "rw4AAVARwAJQHwIABw8LIAMfMAwPBvAPAQ8N8BABDwkgBg8KAAoPBQAODwPQAg4fCQFQAQwfBoAHHwjACQ8HIAUPChADDA8OCA8OAkABDQ8K8AEL",
        "DwbwAAMf8AgIDgpgBQ8O8A0CAwJgARLwBwUOBzAJCGABGQMACAwC8CsJDwYQCRyrDB8rDRwOAbAfLR8tDg8HUAIfAfACBg8LAAQPDAAFDwogCg4D",
        "AgwPDQMADA8HAAgPCLAMCSARDA8NOQwPDCkK8A4ODwQABw8LIAMfMAwPBvAIAQxbDw5bDAjwCAcPDSALDwYACg8FAAgPCeAEDR8NAlACDg8JcAcf",
        "CtAJDwcgBQ8KMAgvBWADDg8I8AALDwbwAAMf8AgIDwpgBA8N8A0JDwlgBQ8N8AgCMAIWYAIU8A0EG2AEG/AGBAYD8AACDw0QAg0K0AG/CFACHwHw",
        "AgUPCxAIAgAGDwsAAQsPDAIQCg8OBAEFEAgPCKAFHwowBh8EIAIeAvARDA8GAAcPCyAEHwEgDA8G8AgB/wAJ8AMCMA0PBRABHwEACg8FAAEfAfAA",
        "CB8OBFAFBnAJHwngCQ8HIAUPCkAEDg8HcAYMA/AACw8G8AADH/AAAgFQBw8KYAQPDWABAvAECA8JYAQPDPANAw8OYAYPC/ANBA8OYAQPDvANAhiA",
        "Ag8OAAUODwXgESAODwIgMTACHwEwEbAFDwtABAgGAg4PCQEwGQEwCA8HsAUfCTAGDw4CIAUPC/AIAgFgCw8HAAcPCyACFgEgDA8G8AQLBSABQAEP",
        "DVAR8AIFDgUQBg8NIAYPCxAKDwUQCg8G8AEEDh8F0AofB/AACQ8HIAUPClADDg8G8AoLDwbwAAMf8AD/DrACAVAIDwlgBA8MYAECsAIBUAMPDmAF",
        "DwtgAQKwAgFQBA8NYAMPDWABAvAEAw8OYAUPDhcBHQPwBQ4PAkAG3w2wBQ8LgAUEwAgPCMAEHwYwCA8MMAsPBvAHC58JAAcPC5AMDwbwAwoPDgJw",
        "AQ8N8AkCDg8LAAENDwYgDQ8FEAoPBRAFDwvwAgIMHwSgAQsfBfABCQ8HIAUPCmAEHwPwCQsPBvAAAx/wAP8OoAP/DQ6w/w0OsP8OsAIBUAIPDWAE",
        "DwwgASABAvACDg8CQAbfDbAG/wwI0AUfBDALDw0sDQ8OAhAePQ4PBqALnwsABw8LkAwPBvACCR8JAAYMaw8OewzgAQwPDQEACA8MIAUPDSAKDwUQ",
        "AR8B8AIBDQ8OAoABDA8OBPACCQ8HIAUPCgACAUAHDw1gAQLwAAsPBvAAAx/wAAJgBw8KYAMPDXACoAMPHk0ODw5tDh9NHg8OsB9uH34fbg8OsB5t",
        "H30fbQ4PsP8O8AIODwJAAQIBoAECsAYPDq0fDq0OCeAIDw4BIAIOXw0BEA5vBqACEVAhAAffBvABCh8JEAf/Ag7gCw8OAwADHwQgCw8HIAoPBSAM",
        "DwXwAwENDw1wAg0PDQLwAwkPByAFDwoAC/8BDvAADP8F8AgIDwpgBA8O8AUBYAgPCWAEDwxwAbABYAIPDmAFDwtwAfAEBA8NYAMPDfAFDx1MDR9s",
        "DR9cHQ7wAg4PA/AeBQ8OAfANDA8KMAcPDDABIAIBQBHwCAjfB+ABDB8JIBFQAg8NYAEC0AofBBADDAowAQgBIAoPBiAFA/AFAx8IUAQODwsB8AQK",
        "bwsACw8OzS7wAAz/BQHwBwkPC2AFH/ANCA8JYAUPDfANAw8OYAYPC/ANBQ8OYAQPDvANAw8NYAQPDPAKAR8E8B0BDQ8H8A4EDw0BIAEfBPAYAQIR",
        "cBECAeAEHwewAg8N8AcEDQRAAZALDwfwCwgPCVALDwnwBgsOPR4MAAHwAQHwAAIB8AMC8AgFCAZgAxjwDQgNCWAFDQzwDQMbYAULCfANBRxgBBzw",
        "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",
        "Kh9KCwTwCQcPCTAHHwbwCAIfAbADH/AIAwYJDR8EIAYPC3AFDwvABg8JMB8wCw8GEAQPDRABDg8G4AEPDjAODwELDw4CQAMPDgIwAQIBoA6fCxAH",
        "DwnwCQEKHwQAAwwPDAIMDwcgAQ4PAxAKDwzwBQsPBlAMDwUQAw8NEAEeAuALDwXwBgIfwAIBUAIfAlAHDwxgAQKwAg0PCjAMDwMgCw8JMAMPDPAB",
        "AQ0PCjAHDAYOCgABCgsgBQ4JAQ0PBvAACg8OATAGDwoQBR8DMAgPCPADCw8BAw8LAAkPEg8NUA8O8BAHDwlABR8I8AcCHwGwAx/wDA0PBCAGDwtw",
        "Aw8NwAYPCTAfIAMPDgEQBA8NIAUPDgHQAR8wDg8QCw8MAUAIDwvwAi5dHgUQCA8K8AsJDw4DBw8HEAIPDgIQCA8JMAwPCvAECw8GUAoPCBADDw0Q",
        "CA8H8AALDwXwBgIf8AUHDwxgAQ4PBPAFAg4PBhAFDwowAQ0PBSALDwTwAgMNDwlACw8GAAINDwlACQ8K8AILDwowDA8DIAgPDSABHgLwAgEPDAAD",
        "DwsABQ8GAg8NUBfwByFQBw8JQAEGHwjwBgIfAbADH/AMDQ8EIAYPC3ABB9AGDwkwHyALDwkgBA8NMAsPB+AfMA4PIAoPClANDwXwBwUDUAkfDgwJ",
        "BgMB8AYJDw4RMAgPCgABDg8CMAIODwbwAwsPBlAVARADDw0QAQjwAQz/C/AFDA8GcAgPCvAGBR8dDg8OLQ4JBB8tH10OBLACDg8GIAgPCBABAw4P",
        "BSAFDwwBIAECwAEODwYQBA8LIBEMDwcQCA8IQAECsAUPCAADDwsAAg8KAx/tDgPQB/8BCgQfCPAFAh8BsAMf8AIRcA0PBCAGHw4LBwPwBAYPCTAf",
        "EAQPDgIgBA8NMAMPDgHAAR8wDg8gAQ4PBUAFDw0B8AUBDg8EQAcMDl8LBQHwBAsPC0ABDg8EBw8JUAUfA9ALCQYDCw8GoAMPDfAFDB+eH54vAdAR",
        "IAMPDgFwAx8CIBHwAQqfCQAJzwTAA68V3wLABK8IA88NsAoPAwADDwsQDg0D/wID0AcPDl0ODw49Dg8KAAUfB+AhEAIfAbADHyABErAKrwQgBg8e",
        "Lw4KBQHwAAYPCTAfEAwPCDAEDw1ACw8IwAEfMA4PMAUPDlwfB/AFCA8MgAEDBgoOLw4JBPACAQ6PCA2vCsAHXwkBkAQPDvAFAaADDw4CoAHgCv8I",
        "B/ABAh8DUAECAAIfAXABAgHQCB9cDQ4FAAoPDowNDgLQCg8ObA0IAAoPDowNDLAJDRADDwwQCwoRUAIfA0ABAgHQAXAHDwlQARAHHwXQCf8MC7AK",
        "Dg1sHwQgBg8LAAMHCw4fDgkD0AYPCTAfAQQPDgEwBA8NQAUPDgGwAR8wDg8BMAqPBvAEAx8D0AMHDS8MAfABBR8MSwoGDw2LDAHQAwUICz8KA3AE",
        "Dw7wEQsPCPAMCQ0cawwfDWscDQbwAgoPCpALDwfwCQENDwWABB8B8AkCHwKABA8OAfAKBA8MsAoPCvAQCA8KkAsPDgHACf8MC/AGDQ8EIAYPC0AF",
        "Ch8L0Ad/AQACBEAEDw1QCAPAAX8BMAEfAkAB8AQBDQ8I8AIEDA8G8AMLDwlQCg8G8A0BBAovBWAFH/AQBg8NAfAXBw8NAfANBB8CgAYPDfAKBw8N",
        "kAwPCPAKCw8JkA0PBvAKBA8MoAQPDgLwEAgPCpACDAPQEfAKAQLwBg0PBSAGDwtgAggB0AgOXQ4CcAUPDfAFAh9ODAFACQ8J8AoBCwzwBQTwBAUP",
        "DgFQAgHwEAEJCnAEGAHwDwsPBPAXBB8E8A8MCQKAAQoG8AoBDQkBgAYOCPAKBQ4JkAcNB/AKBQ0MoAUNBvARCA0K8D8ODwYgCA8M8BoGDw7wBgHA",
        "BAwH8AwB8BsD8EkD8BkW8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8FAB8AMB8DED",
        "8EIEBQLw3wMBcAQIAeAIBcAFAmAWAkAFBGADB9AEMAQIBQHwAAMHBtAH8AACHwjwBAIICx0LAwACDQHAAjAMA/AFBAwLwAQLCvAHBQ8OCQPwEgIG",
        "8BsMDwaQBh0ODQnQAQ0LBcADHgTwBwUfAfABHwfwVQECAVAKCwUB8AoCDQtgAg0fCQKwCQ8OAqAIDw0CUAsPBkANDwVQCw8KsAgPCgEQDC8MCAOA",
        "AwcLLw4BsAoPCOABHwbwBAZPDgEMDwjACg0EAAQPDQGQAwsNDg8NBiADDw7ABQ8M8AYBDT8MBfAPBA0PCWACFCABCw4fDQfwBgsPBZAKTwbACi8N",
        "BKABHwPwBwQfAfABHwbQBA4d/AkNDgXACAwG8AAIDh8OCgHwAAgPCkAELw4JAvAIBx8IUAEGDB8OB4ABCx8HsAMODwwBQAwPBDACHwFABR8EsAkf",
        "DBEFCAoOLw0HASABBgw/DgsJA6ABDB8E4B8G8AQGCAQBAg0PFg8OAUAKDAgEIA4PAwAMDwygBl8DEAMfzQ4PC/AIAwcNLwwE8A0CCh8LAUAFDw4g",
        "Bh8NDh8E8AULDwWQExEJDwnAAQYLLwiQAR8D8AcD/wYF0AT/DgXACQ8IIAIFBJANTwrwAAcPCkABBQkOLwkB8AcKHwNwAwsfCwFQAgwPDgTQAw4P",
        "CUANDwIwBg8LQAEODwnQBQ4PDAEwAgcNHw4IBAovDgkFAvAAAQ4PDeAfBfAJBw8KAA4PBzABPw4JBg8OAAIfBKAFBgIAAQsPCRAC/wEL8AsECi8L",
        "A/ANBx8JQAMPDSAHDwkQBw8I8AULDwXQBg8K8AADCx8KgAEfAvAHAv8GBNAREAQPDDAGDwcwCw8DMAwPAxARwAgPCCAHDwqQAwIBAAQODwTgBg8K",
        "gAUMHw4G8AcMDwuQBg4PDQIwBQ4PDALwAAQfBCABH0ALDwdACg8NAeADDg8LYAMJPw4JBPAFBR8F0B8F8AkEDw0ABw8MQAoPDQw/CQAIDwzwAQUP",
        "DBACDw5ABg8JQAUPC7ADDQcBwAIJLwfwBANwBx8EMAMPDSAHDwgQAw8LkBGACw8FEAYDYAcIAQYPCvACBx8HgB8C8AcCHwHwAR8E8AIEDwwwBg8H",
        "MAsPAzAMDwPwAQcPDi0ODwngCQ8I4AYPDjwNB0AEDR8K8AYDHwQwEjACDA8NARAJHwkB8AIIDwwgAw8MMAIfATAHDw4D8AEDDg8JUAILPwwC8AcL",
        "Dw3QHwXwCQIfAAEfATAFDwsAAgcODwQADQ8G8AECHxACDw5ABg8JQAUPC7AILwoEwAMMHwsB8AEBDgwEYAoPDTADDw0gBw8IEAIPDJAFDggCYAsP",
        "BQADHw4LCAUBAAEeAQYPCvADCB8BcB8C8AcCHwHwAR8E8AIEDwwwBg8HMAsPAzAMDwPwAQdvCeAFDwzgBm8IYAcfDAHwBQkPCzAKDgMwAQwPCwAE",
        "Dw4F8AQBDg8DEAQMCDAEDQowBB8F8AMEHwUwBg4PDAQDDA8OBPAGBB8DwB8F8AofAQAMDwQwBA8LEAIPDgADHwHwAh8BAAIPDkAGDwlABQ8LsAQJ",
        "DS8MBsAGHw4E8AAELwwFQAEODwMgAw8NIAcPCBABDw2QCS8MBgEwCw8FAARvDQsPBwAGDwrwBA0PB3AfAvAHAh8B8AEfBPACBA8MMAYPBzALDwMw",
        "DA8D8AEHDwggBw8J4AIPDuAGDwkgBw8HcAQODwwB8AQBHwMQBA8OERIQAg4PBAAGAgABEvACBALwAgcG8AUHDw0BAAEKDw4GMAcfBvAGDQ8HwB8F",
        "8AoODwIACQ8HMAQPCxAHDwgABw8K8AMODwMAAg8OQAYPCUAFDwvgAwovDQYgAnADDR8G8AAECQ4fDQUwCQ8IIAMPDSAHDwggBgGQBAgMLw4IAhAL",
        "DwUQBg8IAgUIDB8OAQAGDwrwBAgPDHAfAvAHAh8B8AEfBPACBA8MMAYPBzALDwMwDA8D8AEHDwggBw8JAAIRYBECEB8C0AYPCSAHDweAAw4PCvAF",
        "Cg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC8AMMDwgCDA8MAlAFDg8F8AUJDwzAHwXwBAJADQ8DAAYPCjAFDwsQDQ8CAAsPBvADDg8DAAIPDkAGDwlA",
        "BQ8L8AAFDw0LHwwABg8KBGABCx8G8AEBCC8LAhADDw0gAw8NIAcPCPACAgg/CgILDwUgDQ4BIAkPBhAGDwrwBAQPDnAfAlACA+ACHwHwAR8E8AIE",
        "DwwwBg8HMAsPAzAMDwPwAQcPCCAHDwkBvw0QDA8F0AYPCSAHDweQBR8G8AQEDw0ACQ8LEAQPDiADDw4wAh/wAAsMHQsDEAENDwsBoAEMDwjwAgMf",
        "DQ8KAXAEHwXwBAUfwB8F8AMDDgYwDQ8DAAQPDDAFDwsAAw8MEA4PA/ADDQ8EAAIPDkAGDwlABQ8L8AAFDwsAAwoMAQwvCwNgCh8F8AECHw4fCBAf",
        "AhADDw0gBw8I8AMBHwofBQsPBSAHDwYQAw8MIAYPCqABDwwJBgIgAh9wHwIQAgcKDg8O4AIfAfABHwTwAgUPDjwNDw48Dg8NPB8D8AEHDwggBw8J",
        "Ab8NEAsPBtAGDwkgBw8HoAgPDgLwBA4PBw8OARADDw0wDg8BIAIPDuACTw0gBx8MAZAILwHwAgovqw4fA/ADAR8DsB8F8AMKHwUgDQ8DAAIPDjAF",
        "DwsQAQMAAg8O0AcJMA0PBAACDw5ABg8JQAUPC/AABQ8LIAEQBAovCgJQCh8F8AACDw4BCA8MEAwPBBADDw0gBw8I8AMBDw4AAggECw8FIAIPDBAG",
        "DQIgBg8KoAhPDQgDAR8BUAEfBQgMTw4F0AIfAfABHwTwAgb/BgXwAQcPCCAHDwkAAgGAAQIQCQ8I0AYPCSAHDwdwAhUBDA8K8AQKLwQgAw8NMAwP",
        "AiABDw7gAQMBAAIfASADDg8LQAILEAEODwkPBfACA/8ADAHwBA4PBbAfBvAECR8EEA0PAxAfASAFDwtABQ8LwAIfCwEQDA8EAAL/AQvwAAUPC3AC",
        "Ch8OBlALHwTgAg8OEAIIEAoPBRADDw0gBw8I8AMBDw4wCw8FMAwPAmAGDwqgAQMGCAwOLw0fAlABXwsHBALwAAIfAfABHwTwAhHwBBHQAgsABw8I",
        "IAcPCfAABw8K0AYPCSAHDwdwBh8AAx8D8AMGHwcwAw8NMAsPBCABDw7wBA4PATADDg8HIAENDwgABQ8KAg8I8AMMDwSwEfAFDP8ABvAFCQ8OAQAN",
        "DwIQDg8CIAUPC0AIDwnQBQ4PDQEADA8EAAIfTA0PDkwNDwvwAAUPC5ADDB8LATABDg8H4AIPDlAKDwYQAw8NIAcPCPADAQ8OMAsPDDsNDwxrDA8K",
        "8AEECQ4vCQEwBA0fDgkE8AUC/wYE4AgODAoIBgQBwAEFCQweCgGwCw8GBw8IIAcPCfAABg8LoAEJAAYPCSAHDwdwBQ8OEAsPCvADBA8NQAMPDTAL",
        "DwQgAQ8O8AQODwFABB8DAAEMDw0BAAkPBgAPC/ADBw8J8BMK/wAH8AYKDwoADQ8CEAwPAyAFDwtACg8H4AINDwwBDA8DAAIPDkAGDwlABQ8L8AAF",
        "DwuwCB8MAjAFBPAAAg8OUAkPBxADDw0gBw8J8AMBDw4wDP8CC/AEAwsfDgYAAQkfDAXwCAL/BgTQAQ5vDQsHA2ACCQ5fCLAGDw0HDwggBw8J8AAF",
        "Dw2gCA8VDwkgBw8HAAFQBA8OEAQfAuABEAIPDkADDw0wCg8EIAEPDvAEDg8BUAgPCwEMDw0BEAwPBAAMDfADAg8N8BMJDwrAEfAHDA8FDg8CEAsP",
        "BSAFDwtADA8F8AABDA8KDQ8DAAIPDkAGDwlABQ8L8AAFDwtABgFQBA4PDgPwBQIPDlAJDwcQAw8NIAcPCfADAQ8OMAFgDg8BYBHwBgMLHwoNDw0F",
        "8AoCHwHwAR8E4AECAwQGCAsNPw4KBQEAAQkvCwcDAQMfAbALDwwPCCAHDwkQAcADDw6gCg8NBQ8JIAcPBwELBUAEDw0gDQ8IwAQMCSAfATADDw0w",
        "Cg8FIAEPDvAEDg8BYA0PDQ8MASAODwEACgTQBw4dHB+8HQ4H8AMHDwvwFgIeHyAKDwUgBQ8LQA4PA/ABAQ0vAgACDw5ABg8JQAUPC/AABQ8LMAgP",
        "DggBQAINDw4D8AQCDw5QCQ8IEAUPDiAIDwrwAwEPDrALDwTwEQcvCQHwCwIfAfABHwTwBwEEBws/Cg4PDggCQAsPBbACLwggBw8JAAH/AaABDg8J",
        "DwkgBw8HCg8MQAQPDSAIDwoACAGQBQ8NIA0PAzADDw0wCg8FIAEPDtAEBwUCEA4PAWAHHwwBIAEPDuACBAMH/wYHAgMB8AAGDwzwFwcfDiAKDwYg",
        "BQ8LQB8C8AIDDh8QAg8OQAYPCUAFDwvwAAUPCzAGDR8OBkABDQ8OA/ADAg8OUAQGBBABFCAFBwXwAwEPDkARQAcPCFAB8AECEWAEDg8FcAEC8AIC",
        "HwHwAR8E8AsBBQkOLwgBUAgOBcAIHwggBw8JEA3/AAKgBg8ODwkgBw8HAx8DMAQPDSADBAADDw0BkA4PAhAMDwQwAw8NMAoPBSABDw7QCD8NHwUB",
        "QAQOHwEwAw8M4AcPCwECMAkPCLABAgEKDwfwAAYPDfAYDQ8MIAkPByAFDwswAR/wBAUPDhACDw5ABg8JQAUPC8AOHQ4PDh0OAhAGDR8LATACDgsB",
        "8AARAAIPDhAB8AIFDAKwARABDw4QEQAI/wAC8AAO/wcC8AECHwHwAR8E8A0EHwwfDgdAAwLQAX8JEAsPB2AGDw0QAQIBsAsfCSAHDwcACw8JMAQP",
        "DVAJDw2gCw8GEAsPBTADDw0wCw8FIAEPDtAFCQoMDk8NCQEABh8ODwMwBA8L4AYPC1AHDwvgCg8G8AAFDw3wGAYPCyAJDwcgBQ8LMAIPDvAEBQ8M",
        "EAMfTQ4PDk0ODwvAjwIwBg4PDgQwA/ACCH8DAAoODQwLCgkIBwYFBAIBAAIODwiwDX8FAAgPDLoODwHwAA4PDHsPDosfAfABAh8B8AEfBPAMAQ4P",
        "CQACCR8NBfAECm8JEAkPCWAEH/ABA38IAAUPDjAEDw1AAQ4PB6AHDwkQCg8LMAMPDTALDwUgAQ8O8AMBDg8JCw4PAwofBggPBjAFDwrgBQ8LUAYP",
        "DeAKDwbwAAUPDfATATAJDwggCA8HIAUPCzADDw3wBAcPCRAD/wEMwAIQBQ8LEBFAAg0fBoAGsAgOHR8dDgMADN8ODwvADC0fHQ4FAAcPBwAEAVAE",
        "AQANDwHwAA0PA2ACDw1wAR8B8AECHwHwAR8E4AsIBgUDAmAJDwwwAgsfCgLwAgQPC1EQBw8KYAIfAfABCw8OTQgQDg8EIAQPDUAGDw4BoAUPCxAJ",
        "HwsgAw8NMAkLBSABDw7wBA4PARADAQkNAwAFDwkwBg8J4AUPC1AECQjgCg8G8AAFDw7xBAIDAqABDgggDA8FIAgPCCAFDwswBA8M4AcCIAoPBiAB",
        "4BHwAAUPCyAKDAMwAQsfB1AEDQ8D0AIPDkABBw8OEwQFBgcICgsNHwwB8AABDw5ABw8HBB8JAiAIDwwADQ8B8AANDwNgAg8NcAEf8AIDHwHwAR8E",
        "0AFvDQwKCQcGHwRQBQ4LAvADDg8BYAUPDHAfA/ABBQ8OcAoPCCAEDw1ACw8IsAIPDRAJLwsQAw8NkAEPDvAEDg8BQAEQAw8LMAYPCeAFDwvwCAoP",
        "BvAABP8IBqAJHwsRHwIgCA8IIAUPCzAEDwvQBQ8OBRAODwJQBAkHQAYKB/AEBQ8LEAQvB0AIHwggAQkvCNACDw5gCQ8KcAsPDQHwAQEPDkAHDwcB",
        "BgwPDgcDDA8NAwANDwHwAA0PA2ACDw1wAR/wAgT/BgXQARcICQsMDo8ODQsJCAYVAvAECg8EYAMPDnANDwXwAg0PBWAFDwsgBA8NMAMfAbABDw4Q",
        "CA8JDA8JAAMPDZABDw7wBA4PAXABDw0wBg8I4Ab/DAbwAAT/CAawBx8MBg8NMAgPCCAFDwswBQ8K0AQNHwgEDw1gBg8LQAcPCfAEBQ8LIAMMHwpA",
        "CQ4EEAINHwsD4AIPDmABDQ8GUAoPDQLwAgEPDkAHDwcgBQ0vCQEQDQ8B8AANDwNgAg8NcAEf8AIEH14fnh8G8AcCAwUGDg8cDo8ODAsI4AYPCWAB",
        "HwFgCw8H8AIHDwpgAh8gBA8NMAoPCdAfEAgPCAENDwYD3w7wBA4PAYAPDjAGDwfgBg1MH0wNDw4sDg8NTA0G8AAEDw6AAh8DYAECAcADDi8IMAgP",
        "CCAFDwswBg8K8AAIHw4PCGAFDwpABw8J8AQFDwtACB8MATACEAMODw4F8AECDw5wAw8OASABCw8MAfADAQ8OQAgPByAFDR8OAyANDwHwAA3/B/AD",
        "AWALDwnwFgEfASACAwUGCAkLDA4fCuACDw1wHwJgCQ8J8AICDw4BYA4PAxAEDw0gAg8OAdAODQEACA8JAAQPDgUNPB8NXA3QAQIBIA4PATACASAN",
        "DzAHDwfwBQQPC0AIDwggBQ8M8AcEDw6AAh8D8AgCDR8EMAgPCCAFDwswBg8K8AEFDh8DEBEgBQ8KQAcPCSABAgHQBQ8LUAUfDAFABA4PCwLwAgIP",
        "DoAJDwowCAwB8AQBDw5ACQ8IAAQMDw4HBg8OAxAODwLwAA0PDGsMH3sMH/ALBA8OAfALDAoHBQQDASAEDw3AAQME8AAOD3AfBGAHDwvwAwwPBGAL",
        "DwUQBA8NIAoPB/ADCA8JEAgEUAgPCPAFBJ8OAwq/CPAFCg8FQAwPAzALDwfwBgQPDoACHwPwCQcfCjAIDwggBQ8LMAYPCfACCB8LAQAK/wQF0AUP",
        "C2AEDg8LMAQODwrwBAIPDoABDg8D8AoBDw5ACQ4IAAoOCAEQBA8OAgAdA/AADQ8DYAIPDXABH/AMDQ8G8At/Dh0PDQcGBQQCAfAKDA8CYBsFYAUP",
        "DfADCA8IYAkPBxAEDw0QAw8N8AQIDwmQAQ4PAvAEBA4NLB8NDA0OAwoPDh0fDi0ODwnwBAIPDUADDw1AAg8OAfAFBA8OgAIfA/AIAQ4PDg8GIAkP",
        "CwUDAgUPCzAGDwnwAQIODw4PCwAKDi0ODw5NDg8OLQ4PBdAFDwtwBB8JEAIODwnwBQIPDjAGDj0fDo0ODOABDw6AEUAX8AUNDwNgAg8NcAEf8AwI",
        "DwvwCxcYCgsMDQ6vDQwLCggHBPACCg8F8AEDH/ADBQ8LYAcNBhAEDw0QBw8E8AQIDwmgCQ8I8AoODwGADA8C8AciCQ8GQAoPBlALDwjwBQQPDoAC",
        "HwPwCAkPCwMfAxAKbw4IBQEABw8J8AEKDwoDDg8IQAUPCkAHDwnwAAgOHQ4fHR5ABh8FAQ0PCvADAhACDw4QEQb/AgygAQIBAAEPDgABAgEMDewN",
        "DgjgDQ8DYAIPDXABH+ACAaADHwKgAQLwBgELDwkFBwgJCgsNDk8H0AIBEAkPByACAAGgAR8C0AEgAw8OsAQPDSAC8AUIDwkQAQ5tDh9dHgTwAQ4P",
        "AYAMDwLwBgFvDg0cHwkHBQQDAQAFDAfwBQUPDoACHwPwBwUfAwAHDw0BAAQWBwkLDU8dDwnwAAcPDgEABR8FMAUPCkAHDwnwAAiPDlAJDw4LDwzw",
        "BI8JEVAIDwpgAQKgB48HDf8CCOANDwNgAg8NcAEfAdAO/wwO8AcMDwVgAwIBAwUIBMACrwEJD64fBNBOHz4PBFAEDw3wCQkPChAB/wME8AEfAYAM",
        "DwPwBgULPB0Orw4MCgcFAvADBR+AAh8D8AYBDg8IIAwPCXABBAYJDT8NBwGwBh8GIAkPDgEgBg8KQAcPCfAAEWABAlABDR8NAfAEDw5NHglgAh8C",
        "8AQHDw5NDg8HAgFQBA8NYBHgDv8HAdAO/wwO8AcODwMwAQULDwzwAgIPHk0eDwEJ3wfQDq8EUAQPDvAJCg8LIAIB4AECAfABHwGADQ8D8BABAgME",
        "BQYICgsNXwrwAgYfAXADHwTwBwMKMAUOB8ABBgsfCcABCwkwAQ4GMAcPC0AIDwrwEgYfBvAWCQ8H8AUBgAFwCw8G8Agd/AUNAtADAfAKAQPwBgEf",
        "AyALLwwG8A8jgiMC0AIBgAIBUAUf8DMBGwKAGwTwGwMFCR0B8AICFQFwAxwE8A4B8AEDBvAGAUAECAZABAgG8BMcBPAXBvAZCg4B8GMCCwwDIAYL",
        "BwPwQgQaAfBxAfCPAfBEAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//AjBAYE8P/g",
        "A/A9AQrwAAcMDR4NB/ACBeAHDw7wEAMGBPASAQPwEwEF8AEHCwwtCwbwAAUDcAkPCUABCwwdCwXwCRQB8A8CgAIeARABBPAICAPwCAMJ0AXgERIB",
        "8AUGA/AHAQUIwAIB0AESAfAGAQsCEAQOCwFgAhMwBQwNDg0LBMAIB4ACDQ4fDgsD8AUBDg8G4A1fBvAACQ8F0AYPDfAGAQoBYAgPC2AGDi8NB9AB",
        "CgMQAQsNASAGDg8OCCACDh8NCPAAAQwPAvAADW8G0AcPC3AIDwhABF8B4AELAlAfApAIDQ4PDgwDwAcOAYAfEAIMDTADDh8NB8AGHwsC8AQCCx8G",
        "sAgPBMADXwrwAgMvCgUB8AACBwwvBaABDAnAAj8OBvADAQ0PChALHw0BUAgPDCABbwSgCA8OAXAGXwzwBgkPDeAGAwEAAQoPDOABDQ8M0AUPDfAF",
        "AQwPCWAIDwpgDA8tHwLACw8KEAQfCSAKPwQQBU8D4AMODwrwAAYEAgEAAQkPDdAJHwNgCA8IQAIEAxEODwPgDQ8KUB8BkA1PCrACHwaADw4QAg4P",
        "ByAGTwKwCz8I8AIHDi8MAZABDg8OArAGbwXwAQcMPw4HAbADCk8NB6AFHwRgBwYgBV9gCQKgCB8DEAcfC1AHDwsgAh8CAAEJDwmgAw4PCHATARAE",
        "H/AGAR8F8AMCHwHgAx8EwAUPDPAGCR8DUAcPCWACMA0PBMAFHwMQBx8DEAQCAQkPCBASEAwPBfAABh8D8AUBHwHAAQ4PCmAIDwiQDA8D4AYfA0AO",
        "DwGQBQMBAAQPC8AJDw2ADw4gBw8OIAIBEAwPBMADCi8LAdABCy8LBMADDg8LsAIDEQABDg8H8AQECQ4fDQSAAQkvDQkEAdAKDw1QBh8FEBIBAAIf",
        "AUAGDw4BoAwPDCAFHwhABg8LIAIPDiADDwywBx8BsAIf8AcJDwwwAhHADg8DABHACg8LwAUPDPAHDA8LUAcPCbAMDwTQCg8LIAsPCkAEDwpQCg8F",
        "8AEMDwrwBgwPBdAHHwJQCA8IkAwPA/AADA8LQA4PAUADCGADDwvAAQ4PBXAPDjANDwVQCw8E4AMMHw4DsAINHw4F8AAFHwVQAgGADQ8H8AcGDh8I",
        "YAMOHwwF8AIBDg8GUAofA1AODwEwAQ4PCLADHwQgCB8CMAYPCyACDw4gAQ8NwAwPCLACH/AHAh8DIAj/BAnAAx8DsAUPDPAHAx8EQAcPCbAMDwTQ",
        "Ah8DEAMfAjACDwxQCg8F8AEDHwPwBQkPB9ABDg8IUAgPCJAMDwPwAAQfAzAODxgwDQ8GUAMPC9AHDwwQAQIBIA8OIAEJDwpQCw8E8AEHHw4DkAEN",
        "HwoB8AIKDw1QHAFwDQ8H8AgBCR8KQAUfDgXwBQYPDTAGAQAKDw0BQA4PATAJDw3QCQ8MMAwPCTAGDwsgAg8OMA8OwAUPDgGgAh/wCAsPCCAEH8wO",
        "Dw4MDQjQCw8JsAUPDPAICQ8MQAcPDbsODwTgCQ8LIAoPCEAPDVAKDwXwAgsPCjAR4AgPCeAHDw5QCA8Nmw4PA/ABCw8KMA4PDQ8DIAMPDgEgAw0F",
        "DwvQAQ4PBAAHrwoPDlALDwTwAgUODw4CgAwfCfAEAQ4PBTAJHwRwDQ8H8AoGHwggBB8MAfAHDg8EEAIPDhEMDwlADg8BIAQfBNACHwQgBQ8OMAYP",
        "CyACDw4wCgPQDA8GoAIf8AgFDw0wDg8DYAcwBw8K8AEEDw4BoAUPDPAIAh8EMAf/AATgAh8CEAQPDkAOD1AKDwXwAgQfAhAC/wML4AEODwVACN8D",
        "8AEDHwIgDg8EDw0BEAIHDwkgCg8IDwvgCQ8JAAYMOx8rDAcODwJACw8E8AMDDg8MAWAJHwfwBggPCyAFHweADQ8H8AQBUAUfBAABDg8K8AkIDwoQ",
        "CQ8LEAMfAzAODwEQAQ4PCPAACg8KIAEODwQgBg8LIAIPDvAEBg8MEAFwAh/wCQ4PBCALDwZQBw8LIAUPDPACDQ8FAAIRYAUPDHABAgHQCg8KMAcP",
        "CbAMDwTwAAkPCCANDwMwDg9QCg8F8AMMDwcgDg8N/AAL8AAIDwtACA8IkAwPA/ACCw8IIA4PAAgPBwABDggeAQADDwsDDwvgAw8OAVAPDkAKDwZA",
        "Cw8E8AQFHwlQBR8J8AcCHwEABB8JkA0PB/ADAw0IUAgPDAAJDwwQAfAHAx8AAh8CIAgPCzAODwEQCg8M8AEDHwIgCg8HIAYPCyACDw7wBAEfAgEv",
        "bh+ODwXQCQ8JIAgPCUAEHwYgAw8N8AIHDwoACv8GBtADHwEgBw8JsAwPBPAAAw8OIAkPBzANDwFACg8F8AMFDw0gDA8E8BECHwEwCA8IkAwPA/AC",
        "BQ8OIA4PAAEODQAHDxgPBgALDxMPC/AADA8FUA8OQAcPCEALDwTwBQgfAzABDg8L8AkMDwYDDg8JoA0PB/ADBx8HQAEODwQeAgABDAsB8AYMDwQL",
        "DwgwAR4CIA4PAQACHgLwAgwPByAHDwogBg8LIAIPDvAFCg8HAf8GBdAEDw4gBQ8LMAQfCDACDw7wAgIfAQr/BgbgDQ8GIAcPCbAMDwTwAQwPBRAF",
        "DwowDA8CQAoPBfAEDg8DEAkPBvASDA8GMAgPCJAMDwPwAw0PBRAODxAIDwYeEQ8LBQ8JAAMPC/AACA8JUA8OQAUPCkALDwTwBg0PDDAHHwLwCQcP",
        "DA4PCbANDwfwBAYfBUAHDw4PCRADDQ8NAvAFBw8MDw0BQANADg8BEAED8AMHDwsgBg8LIAYPCyACDw7wBQYPCAACcAIfgAIB4A4NARADDw0gAQ4P",
        "CUABH/ADDA8EEXAFDwyAEeAHDwsgB/8ABPABBg8HEAIPDTAMDwIKDw4dDg8OHQ4PCeAJDwkQBw8I0BHwAgcPCjAI3wPwAwgPChAODxACLwUQCw8O",
        "DQEAAw8L8AADDwwAAwsqHyoLAgMPDEALDwTwBgUfBBABDg8H8AoELwnADQ8H8AUIDw4CMAIvAiABDA8OAvAEBC8EsA4PAfAHAQkBIAUPDCAGDwsg",
        "Ag8O8AUBB6ACHwfwCQYBMB8BIAMGYB8BABHgBwWgBQ8N8AoCCgEgBw8Nuw4PBPABAQYwDg8wCw8DCq8J4AMNAhAG/wEF8AICCgEwCA8Nmg4PA/AD",
        "AwwCEA4PIA0PCSAIHwMQAw8L8AEJAQADnwIBjwTwBwwPChAGDw3wCwEfCNANDwfwBgsPCkANDw1QCw8NAfADAR8IMBFgDg8BQBHwBgMPDSAGDwsg",
        "Ag8O8BICCQ4PDQXwCQQPHh/OHw4fCfADBAwBUAcPDvAQBw8JsAwPBPAHDA8CIAsPAxEgCg8FECHwAAEgBBzLDg8F8AkIDwiQDA8D8AgODwEQCQ8D",
        "IAQPCSADDwvwBAMPClALDwIAH00ODwTwBwQfAQANDwfwDA0PBNANDwfwBgIfAzALDwtQAQ0PDPAEDg8BMAofXh9OHwnwBgMPDiAHDwsgAw8O8BQB",
        "CB8KAfAHBP8HCfACAQ4PCnACCFAECvAHBw8JsAwPBPAHCg8DIAsPA0ALDwXwGQoPBfAJCA8IkAwPA/AIDg8BEAcPBiACDwogAw8L8AQDDwpQCw8C",
        "AA4PAjALDwTQBglwDQ8GAw8OAfAIAiALDwbQDQ8H8AcZAzAKDwlgAw0D4AEGAxANDwIwDv8BCfAGBA8OIAgPDCADH/AWAw0PDQPwBgECEAkPB1AE",
        "AzAMDwQAEfADAw4PBjAIBAEODwYwAg4PB/AGB/8ABfAHCQ8EIAsPBEALDwwB8AgCAdAKDwXwBQMPDQAIDw2cDg8DAB8C8AQODwEQBQ8IMA8MIAMP",
        "DPAEAw8KUAsPAgANDwMwCw8EwAYfBWAJDwoHDwkgBAfwAgELDSAJDwfQDQ8H8A4JDwrwCQYPBxALDwMwAQwPCEAODwFAAQLwAAEDMAMaIAITIAMa",
        "AQAB8BQBCQ8OBPADA0AHDwhAAg4PBCAMDwTwAgQDIAYPDgEQBB8CCA8OAhABDA8NAfABAjAHDNsMBfAHCA8GIAsPBFAHDw0C8AIBMA3/AQXwAgEF",
        "AAMPDQAJ3wQAHwHgEyAfKQsPDTkfKQoPDPAEAw8NWg4PAgAMDwQwCw8E0AwPDWAFDw0LDwUQBB8F8AIODwIQCA8J0A0PB/AOBwsI8AkDDwsQCg8E",
        "QAQPDUAODwHwBgEMDgHwBAsMAvAACggwDs0vBfABCA8EMAYPCjABDA8MASALDwXwAQQODQEgCg8IAAENDwgQDA8KAAEMDw0B8AEGDQHwFgcLMAcP",
        "Ph8EYAYPDQHwAAINAyAsuywF8AECDQ8DAg8NABGwARAf4AMODQEQ/wMN8AADDQIAA58CAAwPBDALDwTQAh8GUAEfDg8CIAsPDgLwAQsPBhAHDw0C",
        "wA0PB/ADAfAXHhAKDwVQDQ8DMA4PAfAFAgwfBBAHDAoJCAcGBQQCAVAHHwTQAQofAiAO7w0C8AAIHwgwBA8LIAEMDw0BMAsPBfAABR8MASACDw4B",
        "Cw8KIAIODwMLDw0B8AEGHwgBAwHwAgECAcAJHwYgBm8FcAgPDOADDg8K8BYEDg8OBAIPDfACH9AEDg8NARABMAEPCzAND0AB4AMODwoAAw8KUAsP",
        "AgALDwQwCw8E4AkPDWAMHw0wAQ0PC/ABBw8JEAYfDQOwDQ8H8AMMH/4G4AsPAgAJDwZQBw8IMA4PAfAEBA4PDgQgCq8ODAsJCB8G0AIMHwUwAhGQ",
        "BAEAAeABCh8IQAMPDSAJDw0CQAoPBuAJHwsBQAkPDg8LATAJDw4PDAHwAQgfDAID/wYFoAIMHwgwBg8IMBEAAw9dHwnABQ4PDAEABgJADA0FEAYN",
        "C0ABBsABCB8MAgADH/wCH8AGHw0CcAEPDDANDwHwAwQODwwBAAMPClALDwIACw8FMAsPBOACHwVQCh8JQAQfBvAAAw8LEAUvDgOgDQ8H8AMM/wcO",
        "4AgPBAAIDw4CEAEQAg8NMA4PAfACAQgfDQIwAwgfBwYHCAkKDA1fCNAEDg8OBFAHDgUgAQgDEAcPCfAABA0fBiAKBAACDw4wBwFQCg8GwAMMHwhg",
        "Ax8MAUADHwoB8AACDB8KAQADDg1sDQ8OfA0OBZAHHw4FQAYPCEAECAOPBKABCR8LAQAGDw0CMA0PBBAGDwtACA8IoAINHwkgBP8GAaAIHwwBkA8M",
        "MAwPAfACCB8LARADDwpQCw8CAAoPDj0fBPAACw8LUAgfB1AJDw4B4AEPDRAEDwwJDw4DkA0PB/ADAgHwBAUPDeAHDwUACB8MAQALLh8+HwLwAgUf",
        "CAFgBw8NAmABBh8J0AMfCwJgDA8FIAQPDRABDg8D4AkPDAMgCA8OAwL/AAfABA8NBIANDwRgDA8F8AACDg8OBsAEDwrwBQkPDAJQBQ8JMAMfBAIB",
        "UAGwBh8HIAELDwwBIAwPAxAFDwowAx8EsAsOBEABEA0PAzAIDwcgBw8IEAGgBR8KASABAgEwAQ8NIAEMDwIwAQKgBR8IMAOfAgAKfwTwAAUfAUAH",
        "HwVQAQ4PCPAADg8QBA8NAAoPDgKADQ8H8BkFDw3gBQ8GAAgPDA8JAAuvA/ADBwOQCA8NAVADDg8I8AAXcAQPDjAIDwkgBw8M8AAGQAINDw0DDcwd",
        "CNAEAZAIDwhgBg8J8AEICwLQBA8K8AUBBnAFDwlACw8M8AYJA1ALDwkgDA8DEAUPCiABDQ8IwBGADQ8DMAgPByAHDwjgCQZAA/8GAaAIBUADGhkf",
        "GRoCAAoPBjALDwTwAQ4PBkAFHwRgCB8C4A0PAQAEDw0QDA8MAXANDwfwGQUPDeAFDwcACA8HCw8EERADDw0gAQIB8BAKDwtABB8H8AsLDwcwDA8F",
        "MA0PBfAGAg4PCfAbBQ8MYAMPDvAKCAxbDA8OWwwNBPAGBQ8JQAIfBPANAQ0PBBAMDwMQBQ8KEAEMDwvwCQ0PAzAIDwcgBw8I8AYCDQz7AgwNAfAH",
        "Dw5QCg8GMAsPBPABCw8KQAUfA2ABDg8J4A0PAgAEDw0QAx8EcA0PB/AEEfADBQ8N4AQPBwAIDwcCDw1ADQ8C8A4DUAENDwgwAQgG8AsFDw4BIAMP",
        "DgEwBg8M8AcDHwTwGgMPDQFQAQ8OAvAJCf8CBfADAw8eDw49Dg0IDwpwEfAEBA8MEAwPAxAFDwoQDA8MAfAEAjANDws6DA8HIAcPCPAMARRAAQQD",
        "8A4PDlAKDwYwCw8E8AEHDwtABB8DcAkPDeAGBBADDw0gBgSADQ8H8AQH/wYN4AQPCAAHDwgACw0BMAkPBvANCA4CUAQfA/AOBwEAAwoGMAkPCUAB",
        "Dg8E8AMJBxAHDw0B8AAB8AEJCAABMAGAAkAB8AECCRARUAQPCmAR8AIBA58NAa8H8AAFBCAKBRAMDwMQBQ8KEAQKAfAEAw4GIA1/CCAHDwjwBAMG",
        "UAEfATAFDwvwBwghIA8OIAECAAoPBjALDwTwARJQBB8CcAMG8AQDDw3QDQ8H8AQH/wYN4AEDEAcPCAAEEgEgBg8JkBHwAAcfBgoePR8OjR4K8AEI",
        "DwtwAQUCUAoPC/ACCB8DEA0P7h8O8AAIHwQKD/4CDwnwAAINDwiABA8K8AkBGwECARACDwggAgAJH14fB+AEDw4SATAMDwMQBQ8KUAEC8AACDg8N",
        "IA0PA0ARIAcPCPADAw4PBVAfQAUPCvAGBw8LCp8LAAoPBjALDwTwCQQfAvAOAw8OMAIBcA0PBxABAgMC0AHwBAUPDfADBw8IEAL/AwrgBx8IAAr/",
        "BArwAAgfBwALDg0MCwoIBwUEAkAECgPwAQgfByAF/wIO4AgfCAAK/wQJ4AINDw4DBA1sDQ8OfA0I0AELHwMwCA8NQAMPDmAR0AQODwsADf8F4AIN",
        "Dw4DIA0PA5AHDwjwAgQODwwGDQw7H0sMDw4rHA0E0AYfCgkMKx8rDAoACg8GMAsPBPAJBB8C8A4DDw4wC/8BCfATBQ8N8AMHDwgQAg8dLA4PDWwd",
        "DgrQCB8IEBFgBQ8OAWAR0AEKHwcAAr8MCgcEAfABAQofB0ANDwfQAQLAAQofCBACAXAODwJgAQLQBQ4PDQIABP8ECcADDQ8OBDABDg8FUA0PBPAF",
        "BR8KEBxrDQ8NewwN0AQODw4EMA0PA5AHDwjwAQcfCwEG/wYEwAcfClAPDlAKDwYwCw8E8AkEHwLwDgQPDjAL/wEJwAIB8AQFDw3wAwcPCIAKDwbw",
        "CAofB6ABDQ8H8AcDDR8GEAESAxQFBwgKDA1fDQkE0AsfBlAHDw3wDAINHwawBQ8L8AcIHwsBEAECAVAFDwpwEbAGHwwCQAkPDGAIDwnwBAkfCaAB",
        "Dg8E8AcFHw0DQA3fCfAACh8JEAECATAfQAUPCjABAgGgAQofCmAPDlAKfwTwCQQfA/AOBA8OMAIB0AESwAr/Bw7wAwgPCIAHDwrwCAYPBrAIDw3w",
        "CAMODQPgAQMFCQwfDgLQAw4EYAIfBPAMCg4EwAwPBfAHBA8IwAUPC/AGAgwHUAMfBGAFDw3wBAkOBrAKDwrwCAMOCgFQDcwNCfAACQ8GkB9ABQ8L",
        "8AIBCw4GYAEfUAsPXg8F8AkFHwTwDgYfAfATCv8HDvADCQ8JgAQPDvAJAsABCQTwCQMB8AUBBgTwCh0G8A0BwAELDPAJAtAGDgvwEAcIcAMOCwHw",
        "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",
        "DwagAQcOHwhgAg4PBCAEHwXwBQoPCfABAx/wAwgfCGABHwNQBx8OBfACBh8CgAINDw4C8AcGDw5AAh8DUAEfAiAFDgjQDQ8HMAoPCLALDwfQBy8I",
        "AAHvDBAKLwkB8AMEDg8KAAQPDQADDg8KAfAECQIgHzAKDwlAAQ4fCfABAgogAw8OMAQPDkACPwfwAAYPCCAJDwegCh8E8AwCDg8IBQ8KAw4PCPAF",
        "AQsgCQ8HEAMBIAcPCiACDw1AA8AEIAMPDSABH0AEDwxQCg8GwAIMHwsBUAgPDCAMDwnwBgYPDZACCEABHwLwAwofBVABHwNABh8NA/AEDQ8JkAIO",
        "DwzwCA4PBUANDwdQAR8CIBHgBw8NMAoPCLALDwfgBA0fCAACQAYPDEABAgELHw0E8AYCDQ8IAw8MAQ0PCPAFBA8LIB8wBg8MQAgPDR8D8AAMDwUQ",
        "Aw8OMAEfAzAMDwwGHwPgBx8CEAkPB5ACDh8J8A0DDg8KDwsNDwjwBgsPBhAJDwcQCw0DEAIPDiACDw0wBA4IoAEOBxADDw0gAR9ABA8MUAoPBuAI",
        "HwwBQAEODwUABQ8NAfAGAh8CcAENDwlADg8E8AQLDw4CQAEfAzAFHwwC8AUFHwGQBB8J8AcIDwtACA8LUAEfAvAEAQ4PBSAKH14PDDALDwfwAAEL",
        "HwdQBg8MUAELHwoB8AgCDQ8IDwwLDwnwBgQfBBAfMAMfMAIfBAkPDPAACQ8OAQADDw5ACw8GIAUPDgIACw8L8AAMDwkQCQ8HkAsPDB8D8AICAYAE",
        "TwiQAQKgBw8OEAkPBwACLwgQDg8BEAIPDSAFHwygBg8OAQADDw0gAR9ABA8MUAoPBvAABQ4PDQJABw8JAAsPBfAIDQ8GcAsfBEAMDwbwBAENDwxA",
        "AR8DIAIODwwB8AcNDwWgBh8F8AYCDwtABA8OUAEfAvAFCQ8JIAqPCzALDwfwAgofBkAGDwxAAQsfB/AAEgFwAg4/CoABErAJDwsQH0AfAiAIDwoA",
        "AQ4PBfAADQ8HAAMPDkAHDwkgDQ8HEAIfBeACHwIACQ8HgAQPDgILDwrwAv8OAaAMDwYACQ8HEAIJHwwCCw8EEAIPDRAHHwoBsAsPCAADDw0gAf8C",
        "BvABAw4PDQIwAg8NAQ8O8AkKDwlQAQsfBVAKDwjwBQQfBTABHwMQAQwPDQHwCAYHsAMfDQHwBgZQAh8BQAEfAvAFAwkwCg8IQAcPCzALDwfwAwof",
        "BDAGDwxACh8G8AEI/wwIsAENDwMAH0ANDwUgDg8DEAcPDPAAAw8OAAMPDkAEDwwQBQ8OASAIDwzwAAkPCAAJDweADA8HAAQfAvABH74fvh8BoAQP",
        "DAAJDwcwAwwPDgwPBhACDw0BCh8I0AIPDgEDDw0gAg1cDQ8ObA0G8AICDg8FQAwPBg8I8AkHDwxAAQsfBWAIDwrwBgkPDTABHwMQCQ8OAvAWBQ4v",
        "CPAODg8DQAEfAvALCg8IQAcPCzALDwfwBAwPDgIgBg8MMAgfBvACCA69H70OCMAGDwkADg8gBQALDwcQBQ8MIAEODwTwAAoPBQIPDhACCgABHxAL",
        "DwYwAQ4PA+ABHgAJDwcQDAMwBA8OARAMDwjwAQGwBQ8LwAHADA8CCQ8HEAIgCC8IEAIPDg0PDgTwAAkPBgMPDRACcAQPDPAMAwpQCA8ODwPwCQMf",
        "MAINDw4EcAYPC/AGAQ4PBiABHwMAAx8F8BYIHw4IHwLwDQ0PBUABHwLwCwoPCEAHDwswCw8H8AQBDQ8MIAYPDCAFHwjwEAQPDvAMDQ4ADg8QBw8F",
        "CQ8IEAkPBzAIDwrwAAIPCwIPDhAKDwYADg8SDw4BQAgPCvAACA8FCQ8HAAcPDDAJDwcgBQ8O8A4FDwvwCwQPGA8HAAcNAiADDQ8JEAIvCgHwAQIP",
        "DAMPDRANCWAEDwzwFAQfDvALHwMgAQoNAoAFDwzwBwcPDSABHwIACw8J8A4DUAILHwwCAAwPCvANCw8GQAEfAvALCg8IQAcPCzALDwfwBQIODwgQ",
        "Bg8MEAEODwvwBggDgAQPDvAMBg8FDg8AAh4CCA8JEA4PAjACHwHwAAoPAw8OAAQPDQEACw8FCA8JUAIfAuACDwoIDwcCDg8DCgYQHgEwDg8D8AMB",
        "AnAFDwuAEfABDQwIDwcCDg8DMAUPChACHwbwBAkPBA8NAAYPCwARMAQPDFAB8AYRQAEfCyAEDQPwABEgDQ8G8AADDw4wAfACAQ4PBBABHwIFHwXw",
        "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",
        "Dw4CMAMMHw4fCgPwAgofAvABDA8G8AMFDh8JDA8HkAgPCvAFCw8GMA0PAxABkAIfwAEODwQACw8JEA0PAzADBxABHxENDwmwAw4NvA4PDawNDgTg",
        "BQ8MoAUPC/ANDA8FMAIMHwYQAQwfB/AABw8NQAQPDDAIHwggAg0fBtABBDAMDwTgBQ8N4AMPDbAHDw5QBA8N8AsKDw2gAw8O8Asf8AsODwFgCg8G",
        "EAsPBHAfAbABDw4wDQ8DCA8MUAsvBPAEAQ4PCfABDA8G8AQBCj8HkAUPDTAB8AALDwYwDQ8DAgsKkAIf0AkPCAAEHwEADQ8DIAENDwYQCgQACg8N",
        "AbAD/w4E4AUPDKAFDwvwBgJQDA8FQAEMHwQACx8F8AEBHwMwAg8OQAcfBgABDA8OBOAIDgIgDA8EIAYIBIAFDw3gAw8NUBgBIAEODwRABA8N8AAG",
        "BwJwAg4PBZADDw7wCx+QAfAADg8BYAoPBhALDwRwHwGwAX8CAAwPBzAKDw4MDwwB8AQIHwHwAAwPBvAABQYwBQ4fCJADDw4wCA0E0AsPBjANDwMF",
        "HwaAAh/QBQ8MEAwPBwANDwQgCQ8OATAGDw4C0AHACg8GsBHgBQ8MoAUPC/AGCw4HASAMDwVQAQwPDgkfBfADDA8HQB8BQAcfBQsPDgTwAA0PDCAM",
        "DwQgCh8OCwcDQAUPDeADDw1QH0AKDwhABA8N8AANDwVAARYABw8MkAMPDtACEAcPfh+OHwHgDg8BYAoPBhALDwRwHwGwAR89HwIAAw8OAQABCw8M",
        "AgAJDw0B8AMBHwbwAAwPBuAIDw1AAg0fB4ACHwEgDA8K0AsPBjANDwMACB8DQAsFAAIf0AEfEAcPDAAODwQQBx8DMAQfBfANCg8G8A0FDwygBQ8L",
        "8AUCLw4JAgAMDwVgAg4vB/AEBw8KQA4PAlAJPwXwAQMODwYQDA8EIAgMTw4LBwMABQ8N4AMPDVAOD0AGDwtABA8N8AAMDwVAAh8AAR8CgAMPDsAF",
        "DwcAB/8GAeAOD3sODwYQCw8Mex8BsAEPDjANDwIQBw8JAAsPCjAJDwvwBAsPCvAADA8G4AMfBUALLwlwAR8CEAIfBdALDwYwDQ8DEAoPDQEgBR8S",
        "H+ANDwMAAggBAAoLBAAFHwRAAQkH8AEDDKsODwybDPACBQ8MMAIBQAUPC1ABAtAITwoNDwVwBh8L8AUDDw1ADQ8DYAwfB/ADBQ8OAQAMDwQQAgEQ",
        "AwcLDj8ODA8N4AMPDQEJMA4PQAIPDkAEDw3wAAwPbh8QDA8GgAMPDsALHwgRcB+AAQLwAA6vBhALvwGwAQ8OMA0PAiANDwsPClAMDwjwAwcPDvAA",
        "DA8G8AALDwtACw8MHwlgAQgCIAcPDuALDwYwDQ8DIAwPCRABDQ8JAAIf4AoPBgADYAEKBKAC0AT/CvACBQ8MMA7/AAvQAw8OBAs/BXAJHw3wBQEf",
        "ATANDwNgDB8F8AQKDwcADA8EEAsMAUADBwsOPw4LCAWgAw8NCg8JIA4PIAEQDg8CMAQPDfAADJ8QBw8JgAMPDtAHHweAH/ALDg8BYAoPBhALDwRw",
        "HwGwAQ8OMA0PAiAHHwtgAg4PBPACBB8C4AwPBvAABB8BMAsPBwYfCbAMDwngCw8GMA0PAyACHwMACQ8NAQACH+AIDwgGDwwDIAQvDgoBcAkOAsAR",
        "oAoPBoABAvACBQ8MMA4PXh9eDwvQAw8OEAMLHwVgAj8G8AUNDwMwDA8EUAUvDfAEAQ4NAAsPBAAHDw0BgAMJTwygAw8NAw4PBhAODyAMCAAMDwQw",
        "BA8N8AAMDwVAAh8QBQ8LgAMPDuAFHwVwH7AB0A4PAWAKDwYQCw8EcB8BsAEPDjANDwIgAQ6/C/ADHwbhDA8G8AEODwYwCw8HAAYfB5ADHwPgCw8G",
        "MA0PAzAHDwwEHwQQAh/gBg8KBw4PDgYQBw8dHwhQAQsfBvAKCg8G8AkNCwYCBQ8MMAFQBQ8LYAHQAw8OMAwPBWAKDwoJDw3wBQoPBTAMDwRQDQ8H",
        "Dg8G8AQHDwULDxQPDgKgBQ8NAwgMCaADDw0ABA8OAQAODxAHDwwBCg8GMAQPDfAADA8FQAIfEALPDvAABh9+H64PCNAODwFgCg8GEAsPBHAfAbAB",
        "Dw4wDQ8CMAkPDXobAvADDf8DBvABCQ8LMAsPBxAHHwWACQ8M8AALDwYwDQ8DQA0PDg8IIAIf4AQPCwABCR8IQAcPCUACDA8OBfAABjsqGQgNDwkF",
        "BAIB8AQCPw4PDKAGDwzwBgMPDjAMDwVQBA8OEh8E8AQIDwYwCw8FQAcPDQAHDw3wBAEOCwoPBw4PBHADIAUPDSABoAMPDRAHDwkADg8AAg8OAgAI",
        "DwgwBA8N8AAMDwVAAh8gH40ODw7wAQr/BwjQDg8BYAoPBhALDwRwHwGwAQ8OMA0PAjAEDwrwDgv/AwbwAQQfASALDwcgCQ8OA2ABDg8G8AALDwYw",
        "DQ8DQAUfDDACH+ADDwwgBA4PCTAGDwkwBx8MAvABC/8BDg0LCAYE0AEFCAsOLwsFAXAGDwzwBgMPDjAMDwVQDA8IEAsPCfAEBw8IMAsPBUAODwYA",
        "AQ4PA/AEBw8LLwZwCg4CEAUPDeADDw0gDA8CDg8ADA8FEAcPCTAEDw3wAAwPBUACHyAODwJwAw8O8AEBDg8FQAEfoAEC0L8GEAy/AbABDw4wDQ8C",
        "MAEPDvAOCQ8L4AwPBvACDg8EIAsPBzALDw0BUAcPDbABCQoQCw8GMA0PA0AFHwYwAh/gAg8NMAMODwcgBg8JIAsPDgfwAxMSMyQFBgcICQoMDT8J",
        "8AMHPw4DYAcPDfAGAw8OMAwPBQEIIAMPDgEQBg8O8AQGDwkwCw8FMAUPDSAJDwnwBAE/BnAJHwYQBQ8N4AMPDSADDwgNDwkPByAGDwowBA8N8AAM",
        "DwVAAh8gDQ8DcAMPDvACCA8NQAEfAfAJAQ0cWywGEAscaxwNArABDw4wDQ8CDA0sH6wNDgTwAAgPDOAMDwbwAgsPCCALDwcwAQ0PC0ABDg8FwB4Q",
        "Cw8GMA0PAzADDh8LMAIf4AEPDkADCQEgBg8JIAMKAvAYAwYI8AQFDwwECg4EAAIBwBHQAw8OMAwPBgwPBRAIDwkgAR8D8AMFDwowCw8GFRALDwUg",
        "BA8O8AULHwdwCR8HIAUPDeADDw0wCg4NHwkwBQ8LMAQPDfAADA8FQAIfIAwPBHADDw7wAgIPDgIwAh8C8DMBDw4wDQ8CDf8DBPAABg8N4AwPBvAC",
        "Bw8LIAsPB0ADHwYwCA8M0AsPAgALDwYwDQ8DIAENDwofAiACH/AAHyAHClkMDw1ZCgvwAwYK+QMH8AQFDwwQIf8ABNADDw4wDA8FDA8OAQAODwIw",
        "DA8H8AMEHz4fCg8OEQ8OQA4PA+ARIAYfBCABEAIMHwcwBQ8N4AMPDTADLwpABA8MMAQPDfAADA8FQAIfIAsPBXADDw7wAwRQARQB8DMBfwIRIAcP",
        "B6AR8AAGDw7gDA8G8AIEDw4gCw8HUAcfAxACHwTQBw8GAAsPBjANDwMgCw8MAQoPByACH/AAHwEQCf8BDvADCf8ECvAEBQ8MQB+9HwPQAw8OMAwP",
        "BQMfCQUPC0AJDwrwAwN/Bw0PCQUPCkALDwfgBq8NAAUODw4FQAUPDeADDw1ADB9QBA8MMAQPDRABArAMDwVAAh8gCw8GcAMPDvAABB38Ah3wBQkN",
        "/AANCPABAR89HwJABg8J8A0FH+AMDwbwAgIfAhALDwdgDA8MEAYPC+AEDwkACw8GMA0PAxAIDw4CAAYPCyACH/AADg8BEAkPB8ABDw7wAwgPB/AA",
        "Bg8J8AQFDwxAHwKgDg8C0AMPDjAMDwUABx8MDwVABg8N8AMDDw1QAQQfDA8GQAgPCuAGDj0fDi0MAAUPDQNQBQ8N4AMPDQUPDh0OHy0ODwEDvwyw",
        "DJ8gCg8HcAMPDvAAA/8FDvAFCf8CCPABAQ8OMA0PAkAEDwrwDQQfAdAMDwbwAwoGARALDwdgAx8GEAID4AIPCwALDwYAARANDwMABB8EEAEfARAC",
        "H/AADg8CEAkPB8ABDw7wAwgPB/AABg8J8AQFDwxAHwKgDg8C0AMPDjAMDwUQDC8BQAQf8AMCDw1wCS8BQAQPDfAFDA8EUAQBYAUPDeADDw0FvwED",
        "vwywDA8OTQ4fIAoPng8O8AADDw3wAQMPDfAFCQ8H0AkPB/ABAQ8OMA0PAgAODBsMDw6LDB3wAQT/AwbwCAsPB3AIDw4B8AMPDAALDwYACg0ADQ8E",
        "AAUPBjALDwUQAh8B4A4PAhAJDwvICQ8O8AMIDwz5AAsPCvAEBQ8MQB8CoA4PAtADDw4wDA8FEAQfC1ACHwHwAgIPDnACHwxQAh/wAQEGAQAMDwQB",
        "BwGwBQ8N4AMPDREwDg8wAQADDw2AAQKwDA8FQAIfIAq/DvAAAw8N8AEDDw3wBQkPB9AJDwfwAQEPDjANDwIA/wIO8AEE/wMG8AgMDwdwAQ0PCfAD",
        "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",
        "Ch8OBPADBQ8NcAYfBkAODwLgAQoJoAMfA6ALCQGwAR9QCw8GQAcPCEANDwXAAwGgBx+wAQIBkAMKBPAHDQ8F8AEODwTwBAcPDeAGH3AGDw4gCm8D",
        "8AENDwZgCA8KIBQCEQoPDPACCw8HYAcPCnAHDwnwAgoPDQEgAQUJHweABw8M4A4PBTAKDwcwBg0PAhAMDwgwCA4E8AAGHwiQCw8I8AoMDwUAAxFA",
        "Aw8MUAECAwGgBh8NARAEDwswBGAFDh8G8AIFDw1gBB8IUA4PAuAKHwSQAx8DkAIfB7ABH1ALDwZABw8IQAsPB/AKBx/wCQcfDQgD8AQLDwjwAQ4P",
        "BPAEBR/gBR9wBg8OIAcFAxIEHwbwAQ0PBmAIDwpwBg8M8AILDwdgBw8KcAcPCfACAQ0PCUADHwGABA8O4AoPCDAKDwdAAQcCAAUPDQEwBALwAgkf",
        "AoALDwjwCgkPCAD/BASwBA4PDAEABA8LIAcPBWABDB8I8AEFDw1QBB8JYA4PAuACDg8NkAMfA5AHHwKwAR9QCw8GQAcPCEAJDwjwCgcf8AkIDj8M",
        "BwHwAQkPCvABDg8E8AQEHwLQBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAgsPB2AHDwpwBw8J8AMDHwMwCQ8KkAIfAdAGDwswCg8HgA0PBvAKDQ8I",
        "gAsPCPAKCA8JAA8ObR9tDg8EwAMODwkABA8LEAgPDgVwAQofCPAABQ8NQAENDwlwDg8C8AAFHwaAAx8DkAwPC8ABH1ALDwZABw8JQAcPCvAKBx/w",
        "CwMHDD8KA+AHDwzwAQ4PBPAEAg4IAdAFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPACCw8HYAcPCnAHDwnwBAgPDCABDg8DkAEfA9ADDw4wCg8HcAMP",
        "DgHwCgYPDYALDwjwCgYPCoADDwzwCAMODxQPCwAKDw0DoAkfCeAFDw1QAQaADg8C8AELDw2AAx8DgAIfBcACHwFACw8GQAcPCkAGDwvwCgcf8A4F",
        "TwwGwAUPDvABDg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPACCw+OH44PCvAFDQ8HEAgPC7AODwXQAR8BIAoPB3AIDwnwCwEODwNwCw8I8AoF",
        "DwyAAw8M8AkEDw0EDxwPCwHACR8I0AUPDQAFDt0fLQ4IwAMfBnADHwOACA8N4BJQCw8GQAIEA0AFDw3wCgcf8A4EDw4CCA4fBrADHwHwAA4PBPAW",
        "BR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAgz/BgvwBQQPDgIACQ8FsAwPBuAfAyAKDwdwDA8F8AwLDwhwCw8I8AoEDw2AAw8M8AoIDwkvB/AADA4D",
        "0AUPDQAF/wUJ0AoPDHADHwOADg8I8AcLDQbABA8O8AoHH/AOBA8OIAYMBrACHwLwAA4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAhFwBw8K",
        "kAHwBgoPChACwAsPB+ANDwQgCg8HYAIfAfAMCA8LcAsPCPAEAUADHxAKDUwNDw5cDQvwAwwfDQNQAQwGcBKwARAFDw0AAQIBwA4PAhABAtAEHwNg",
        "Ax8DcAUfAvABAfAFAx8B8AkHH/AOBA8OQAGwAR8E8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AwHDwrwEQIfBOAKDwjgDA8FIAoPDm0O",
        "H14fBvAEBQ8NcAsPCPAEDH8BAAr/AAvAAUADHwtgCR8MA/ADAg4DAAQPDfABDg8C8AMNDwhgAx8DcAwPC/ACCf8IAvAJBx/wDgQPDvADHwXwAA4P",
        "BPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwBQIBQAcPClABAvAKCA8M4AkPCeALDwcgCv8EBvAEAw8OcAsPCPAECQ8OTQ4CAAoPBTADDwxABQ8K",
        "wAkPTi9ODwUEDC8KAfABCw8OAwQPDfABDg8C8AMHDw5gAx8DYAMfBfACCP8IBPAJBx/wDgQPDvADDQ8G8AAODwTwFgUfcAYPDoANDwfwAQ0PBmAI",
        "DwpwBg8M8AUO/wAO8AMWBQQCAQABDg8G0AgPCuALDwcgCg8HYAoPB2ARsAIDAkEDH3ELDwhBEgOwBw8JcAoPBTADDwxABQ8KwAnvBRAEDB8OA/AA",
        "Aw4PDQUPDRAKDs0fLQ8B4AIfBFADHwNgCg8N8AMHDwrwIAcf8A4EDw5gEZAMDwfwAA4PDVy7DA0D8AEFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAF",
        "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",
        "DgPwCAkPDgIgAgkfDgZgCg0F0AgPCfAECw8H8AABBQwvCgIQBB8BgAoPB8ACBQkOLw0HASAEDw2QDQ8I4AsOrR+tDgqwAwcMLwwFMBEAAw8OIAgP",
        "CDAB8AILDwaAAw4fDgLwCwELDw4CYAUfCvAKAg0PDQFQAx8KAfAIDg8EYAUPDDADH/AGBy8MAYALDwfwCAwvDgMQAw8NgAEfAfALDA8H8BYJDwow",
        "BB8F8AoNDwpADi8LAkAD8AAJDwnwBAsPB/ACBw8OLwcQDA8HgAkPCPABBD8OCSANDwVwBg8OAeAL/woK4AMKLwwFAAH/AA7wAgsPBnACDg8LDA8M",
        "AfALAQ4PC1ABDg8L8AwDDg8JQAENDwzwCg4PBGAFDwwwAx/wBgUfDQGQCw8H8AgFHw4DIAMPDYABHwHwCwwPB/AWCQ8KIAMODwfwCwQfAjAODwUN",
        "Dw4G8AUJH/4EHwfwAgcPCQIIDwoQBg8MgAcPCvACHwYMHyAHDwxgAQ4PBvAAAgEQAg8OQAQPDEAEDw0gAQLwAAUPDQwfCQAfyg8N8AILDwZgAQ0P",
        "CwABDQ8K8AwEHwVACg8NAfANBh8EMAgPDQHwCg4PBGAFDwwwAx/wBQg/ApALDwfwBwUOHwowAw8NgAEfAfALDA8H8BYJDwogAwsI8A0LDwgwDg8R",
        "Ch8J8AQK/wgI8AIHDwkQAgQQAh8CcAYPC/ACHwEAAwogAR8DUAkPDfAFAg8OQAQPDEAEDw3wBQUPCwAEDAgADw6wAg8N0AggCw8GAAoDMAsPDAEQ",
        "Aw4PBvAMCg8NMAUfA/APDA8MIAQfA/ALDg8EYAUPDDADH/ADAgsfCAsPCZALDwfwBggfDA8OASAEDw2AAR8B8AsMDwfwDQIBYAkPCnABAvAJBg8N",
        "MA4PARAGHwsB8AICAfAGAQLwAgcPCWAMDwVwBQ8M8AIfAWAKDwhAAx8E8AUCDw5ABA8MQAQPDfAFBQ8LIAEADw6wAg8NwAcPChALDwYJDw4DEAUP",
        "DQEwBg8OAvALAh8FIA0PCPAQBB8EEAwPCfAMDq8NMAMf8AIGDg8OBQAEDw4BgAsPB/AEAgwfCQALDwUgBA8NgAEfAfALDA8H8A0M/wQM8AkBDg8D",
        "IA4PASAFHwwB8C0HDwlgCQ8IcAUPDfACHwFgBA8OQAUNCfAGAg8OQAQPDEAEDw3wBQUPC0Afyw8NwAcfCQALDwYCDQ8NEQ0PAyACBQAMDwrwDAoP",
        "CxAGDw4B8BEKDwoABA8OAfAMDbwwAx/wAQQfCwIgDQ8FgAsPB/ADAQ4PDgUQBQ8LIATfAvALDA8H8A0MHl0ODw59DgzwCgsPBiAODwEwBg0G8C4H",
        "DwlgBg8LcAQPDfACHwFwDQ8EUAHwBgIPDkAEDwxABA8N8AUFDwtA/wAN0AYfBQoPBgACDg8MCQ8IIAENDwQDHwPwCwUfAgAMDwbwEgQfAQoPB/Ae",
        "Ax/wAg0PBTAIDwoAAQIBQAsPB1ABArALDwcgAR8BEAUPvg8D8AsMDwfwFgkPCvAUBw8JIA4PAfAMEfAAEfAFBw8JYAQPDnAEDw7wAh8BcAgPCvAH",
        "CQ8OPR9NDh9NDh89Dg8J0AUPC0APDrACDw3gBw8OCw8GEAMOHw4BEAEMDwsQCQ8K8AwODwYDDw3wFA4PBx8B8AgR8AQDHyARwAgPCzADDw4ABv8C",
        "AqAFDwwwDA8E8A4BBAOyDQ8IogMEAfAICQ8K8AsBcAQPDSAODwGAAfACB/8CBfAFBw8JYAIfjh/wAh8BcAMPDgHwBgn/DgnQBQ8LQA8OsAIPDfAA",
        "CS8GIAMODwgQAw0PCwEQAh8C8AsKDxkPB/AUCi8K8AkK/wwLwAIfATAODwMG/wICoAEODwIgCA8I8AEHBqAC/w4C8AgJDwrwCwwfbh8uH34fDfAC",
        "Bv8CBPAFBw8JcM/wAh8BEBIBMA0PBoABAgGQAgEwAg8OQAQPDEAEDw1AAQLQBQ8LQA8OsAIPDfABDB8GMAYPDQEADA8JQAsPCPALBg8NDg8B8AgD",
        "ApEHLwWhAgOwCv8MC9ALDwYwCw8GEVALDwdgAsAJDwcgBQ8LAAQIBgUDAoABDg8GkAL/DgLwCAkPCvALDP8KDfACBg8L0A0PBPAFBw8JcA0PBIAB",
        "8AIfARAK/wQF8AACDw5ABA8MQAQPDfAFBQ8LMAH/AA3wAQMfB0AMDwkAAQVQBQ8OAfAKAy8L8AkO/wwOsAIRA/AIAQLQBw8LMAgPCXALDwfwBQQP",
        "DCACDw0ACV8ODAoJBwUCAAcPDgGgAgGwDA8HoAEC8AkJDwrwCwGADQ8EwAEC8AIGDwvQDQ8E8AEBIAcPCXALDwbwDB8BEAr/BAXwAAIPDkAEDwxA",
        "BA8N8AUFDwswAg0cqxwN8AIHDw4BMAMfA4ANDwbwCy8G8AkO/wwO0AcPDgsIA/AABAwF8AECHwEgBQ8McAwPB/AFAR8BIB8BCR8ODA6vB/AKDA8H",
        "8AwBAgFgCQ8KcAEC8AsMDwZgCAzwCAYPC9ANDwTwAQw+Dy4PBTALDwbwBwECARAfAQABAgHwAhHwAAIPDkAEDwxABA8N8AEBAgEABQ8LAAEC8BYM",
        "DwlACM8M0AIBoA0fApABErACAaAODwWwAQLAAQxPDQgBkAEGDR8K8AINDwQgAw8NcA0PCfAGCw8FIA0PAwAEHwIQAQIEBggJCw4PDfALDQ8I8AwD",
        "/wYB8AoKDwdAAQsfBPADEhAGDwvQDQ8EEBLADI8FMAoPB/AHBY8K8BESAQACDw5ABA8MQAQPDRABErAGfw4R8AEBAvABAx8DMAENDw59HgTQDP8M",
        "C/AJDA8H8A4DBgoOHw4FYAIJDh8OCALwAgkPCCACH3AOHwnwBQcPCSALDwUQCQ8KcAIODwXwCw0fCgLwCBID/wYBEtAGBwJgCg8IMAcODw0EIAEX",
        "wAIfAQAH/wIFAAIfArACARAHDwkQAgEwCg8H8AcFDw4dHw0eCvARDP8KCbAGDw4NDh8NDg0H/wQC8AEJDwxABg8M8AkM/wwL8AkKDwjwEgQMHwkw",
        "BQsvCwXwAgMBAAUPDDAfAnAEDg8J8AEDAgADDw0gCQ8GEAIfAmAKDwvwDAYHDR8H8AYBHwIB8AQBAh8BwA4PBGAJDwkgBh8JATADDw7AAR8BAAf/",
        "AgUAAh8B8AAHDwkQAQIBIAoPB5ABAvAAHwHwFAwOHXwNH4wdDgnwAAUPCyAHDTwfPA0fTA0C8AECHwUwAQ4PBPAIFKMKDwuzFPAJCg8J8BQHHwgC",
        "CA4fDQgC8AS/BIADDg8J8AAOnwggCQ8JUAUPDgLwDgEIHwwD8AUfAfAGAh/QDQ8EYAoPCzAGAlADDw7QHwEAAQIB4BEAAh/wAQcPCRAH/wQC4B8B",
        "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",
        "8AgLDwxwBQ8N8AEJDwiQAg0PCzABDA8OBPABDQ8F8AYCH/ABAh8BgAcPDPAFAgwGAfAGBQ8M4AQPDoAGDw6QDg8E8AMBDB8CgAEfBPAEBh8MARAf",
        "MAkPDgNwDA8E8AAKDwfwBAsPCMAHDwsQAwkB8B0CHwJQAgsM8AYFHwPAAg4PCvACAQ0PDQFQAQofCg0fCAHwBAcPC/AGCg8I0AkMBWAEHwNgBQ8N",
        "8AEIDwggBwgCQAENDwggCw8MAfACDQ8FcAQNDh8OCQFQAh/wAQIfAYAHDwzwBQYfDgkDYAcMBgGAAx8B0AQPDoAGDw6QDg8E8AQBDQ8MkA4PBvAF",
        "Aw0PCxAfIAcfBIAMDwTwAAoPB/AECQ8KwAcPCwACDg8OBdAHCfAMAh8CQAYOHwbwBgkPDQGwDA8NAfADAx8KcAcvDgTwBgcPCzARkBEwCg8I0AsP",
        "BzACBQQADQ8HYAUPDfABBw8IIA0PA1ADDg8DAAYPDQLwAw0PBXAIXwdQAh/wAQIfAYAHDwzwBQMIDS8LBEANHw4IAnAfA9AEDw6ABg8OkA4PBPAF",
        "BR8FgAwPB/AGAQ0PCQAfEAYfBTAFBgMgDA8E8AAKDwfwBAcPDMAHDwsQBy8JAaAGHwXwCwIfAiACCx8OBvAHAQ0PCaAIHwTwBQcfBGADDh8L8AcH",
        "DwswCb8KMAoPCNAKDwcwBQ8LAAgPC2AFDw3wAQcPCCANDwJgBg8KAh4C8AQNDwVwBAMBEAgPClACH/ABAh8BgAcPDPAIBAkvDAQgBgoOLwoDUAwP",
        "BdAEDw6ABg8OkA4PBPAGCg8NgAsPCPAHAg0PBQ4PAAYfBUAMDwYgDA8E8AAKDwewCy8NCBAFCAPABw8LIAIMHwwCgAYfDQLwCwIfAgABCC8JAfAJ",
        "BB8FgAQfB/AHDA8LUAMODwwfCPAGBw8LMAgPDn0ODwkwCg8I0AkPBzAGDwoAAw8OYAUPDfABBm8CcA4PDA8H8AUNDwUACQwDgAYPClACH/ABAh8B",
        "gAcPDPAKDg8OHwsCIAEGDC8KAzALDwfQBA8OgAYPDpAODwTwBgMfBHAKDwnwCAIeHwYPDgRQCw8FIAwPBPAACg8HoAFfB/ABBw8LQAgfDgRgBh8N",
        "AvAMAh8CBg4fDAPwDAkPDgFgAg4PC/AIBB8EMAENDwsBBh8F8AUHDwswCA8IcAgPCTAKDwjQCX8KEB8CUAUPDfABBg8OLR8SEUAIHwxgEQKwDQ8F",
        "BC8HcAYPClACH/ABAh8BgAcPDPAKDg8EBg0PBlADCi8KAhAJDwjQBQ8OgAYPDpAODwTwBw0PCXAJDwrwAgEgAwgGBT8NA2ALDwUgDA8E8AAKDweg",
        "AQQiCA8N8AEHDwtQBA4fBUAGHw0C8A0CHw0fDAXwDgEODwpQAQwPDQHwCQoPDDAKDw0BEAgPDgPwBAcPCzAIDwhwCA8JMAoPCNAJfwoQDA8FUAUP",
        "DfABBg8IIA0PAgr/BAuwDQ8FAAILHwwCUAYPClACH8AHCwEAAh8BgAcPDPAKDg8DEAcFcAILLwUACA8J0AUPDoAGDw6QHwTwBwcPDnAIDwvwAgkN",
        "BwIEDwkACR8MAQMMDg8OCgEACw8FIAwPBPAACg++CkAODwLwAAcPC2ACDR8FIAcfDAHwDgIvDAXwEQYfBEABCA4C8AoEHwMQBQ8OAjALDwzwBAcP",
        "CzAIDwhwCA8JMAoPCNAJDwcwBQ8KEAkPCFAFDw3wAQYPCCANDwIKHg8NPB8NTB8NDguwDQ8FIAUODw4EQAYPClACH7AEHwwBAh8BgAcPDPAKDg8D",
        "0AQMDwUABw8K0AYfgAYPDpAfBfAHAx8CYAgPC/ACDC8LDwkAAR8BAAsPDAoMDwcACw8FIAwPBPAACs8JQAsPBfAABw8LcAELHwQACB8LAfAPAh8F",
        "8BQMDw3wFAwPCAABDg8GQAEODwbwAwcPCzAIDwhwCA8JMAoPCNAJDwcwBQ8KEAcPClAFDw3wAQYPCCANDwIQCQ8FMAwPAkANDwHQDQ8FMAIMHwcw",
        "Bg8KUAIfwAgfDAIfAQARUAcPDGAR8AEODwPwAAYCAAYPDNAEGQFwBg8OgAEZBPAIHwVgBw8M8AMCBgwfCRAfEA0OIA4LAAsPBSAMDwTwAAoPB4AH",
        "DwlACQ8H8AAHDwuAAQsfCx8K8BECHwLwChMCYQQfB8ECE/ADBg8OAAcPDGAHDw4B8AIHDwswCA8IcAgPCTAKDwjQCQ8HMAUPChAGDwtQBQ8N8AEG",
        "DwggDQ8CEAkPBTAKDwRADQ8B0A0PBVAJHwggBg8KUAIf0AYfDB8BAAT/AgXwAQ4PA8AYMAUPDPAKBg8O8AoBkA0PB2AHDwxABPAABA8JEB8QHSAc",
        "AAsPBSAMDwTwAAoPB4AHDwlABw8J8AAHDwuQAQsvCPAGAgGQAh8CsAECsA3/DA3wAwEfBA4PA3ANDwjwAgcPCzAIDwhwCA8JMAoPCNAJDwcwBQ8K",
        "EAQPDVAFDw3wAQYPCCANDwIQCQ8FMAgPBUANDwHQDQ8FYAYfCBAGDwpQAh/gBT8BAAQfTi9eHwXwAQ4PA6AEDR8DIAQPDfAKBg8O8AoMCwEQARIB",
        "EAsPCGAHDwwgAQsPAuADDwkQHxANDgEQBRALDwUgDA8E8AAKDweABw8JQAYPC/AABw8LkAMNHw4B8AYO/wwOsA3/DA3wBAsPDg8LgAUfAvABBw8L",
        "MAgPDn0ODwkwCg8I0AkPBzAFDwoQAw8OUAUPDfABBg8IIA0PAhAJDwUwBw8HQA0PAdANDwVwBB8HAAYPClACH/AABi8BEAFQBw8MYBHwAQ4PA4AD",
        "Cx8OBwEgBA8N8ACSBw8OotAJHw0CAAX/AQ0QAgwfDOADDwkQHxANDw4GMAsPBSAMDwTAAhAKDweABw8JQAUPDPAABw8LgAUODx4PCfAGDv8MDrAC",
        "AaAGDw2wAQLwBAc/nh8J8AEHDwswCb8KMAoPCNAJDwcwBQ8KEAIPDlAFDw3wAQYPCCANDwIQCQ8FMAYPCEANDwHQDQ8FgAUfBAYPClACH/ABBx8D",
        "gAcPDPAKDg8DIAQgBAsvCQFAAw8O8AAO/wcC0AkfDgMF/wENAAMOHwwCoAgLGgsPCRAfEA0ODA8NBBALDwUgDA8EsAUOAgAKDweABw8JQAMPDfAA",
        "Bw8LcAkfDAIFHwXwBQIBkAgPC8ABAvAJBg8N8BID7w4D8AEHDwswEaABMAoPCNAJDwcwBQ8KEAEfUAUPDSABEqAGDwggDQ8CEAkPBTAGDwlADQ8B",
        "0A0PBZAHDw0HDwpQAh/wAQIfDQFwBw8M8AoODwMQBg8IAAcvCQJgAx/wAA7/BwHgBR8OAwIB0AESDh8IwAlPCRAfEB0ABg4PCAALDwUgDA8EoAEO",
        "Dw0BCg8HgAcPCUACH/AABw8LUAIMHwkgCg8OAvAQCA8L8BgGDw3wEw4PBaAR8AIHDwvwBgoPCNAJDwcwBQ8KEAH/AAmgBg8IIA0PAhAJDwUwBQ8J",
        "QA0PAdANDwWgCw8ODwpQAh/wAQMvCHAHDwzwBREgDg8DEAkfBQEMCAKAAx/wAA4PBWAGDw5wAh8B8AAEDg8NAvAAAg0fBdAREAMPCRAfEB0QAgwD",
        "AAsPBSAMDwSwBh8azwpAAh8B4AcPC0AGDg8OBTABDg8K8BAIDwvwGAYPDfATDA8I8A8HDwvwBgoPCNAJDwcwBQ8KIP8ACaAGDwggDQ8CEAkPBTAF",
        "DwlADQ8B0A0PBQACAXABDh8KMBECH/ABAQMEHwNgBw8M8AUGHx4fHg8aDw4CsAMf8AAODwVgBg8OcAIfAfABBA4PDQHQAQ0fBfADBA8KEB8QHlAL",
        "DwUgDA8EwAcfLo0ODwtAAR8C4AcPCyACCx8MAlAEHwPwDwgPC/AYBg8N8BMJDwrwDwcPCxAB8AABEAoPCNAJDwcwBQ8KIB8BoAESoAYPCCANDwIF",
        "Agn/AALQDQ8FAP8EBwIf8AQIDwxgCA8N8AUGjwoBDA8KsAIf8AAODwVgBg8OcAIfAfACBB8K0AofBPAEAQMCEB8QFVALDwUgDA8E0AofA/ADHwLg",
        "Bw8LIAkfCIAKDwzwDwgPC/AYBg8N8BMHDw3wDwcPCxAOD94fAwAKDwjQCQ8HMAUPCiAfAfAJBg8IIA0PBw8NCw1MDR9cDQLQDQ8FAA6tDg8OPQ4H",
        "Ah/wBAENDwVQBhrwBREgDg8DABEAAx8EoAIf8AAODwVgBg8OcAIfAfADBx8FsAYfB/ABC3wffAoACw8FIAwPBNABDA8M8AMfA+AHDwswCgSQAx8F",
        "8A4IDwuRAgPwAgIBcAYPDYABAgHQAgFgBR/wAAECwAcPCxAO/wEDAAoPCNAJDwcwBQ8KIB8C8AkGDwggDQ8DCw8OAlAMDwfwBQ0PBcAGDwpQAh/w",
        "BQUPDfATDg8DQAgPDKACH/AADg8FYAYPDnACHwHwBAoPDgKQAg4PCvACDP8CCwALDwUgDA8E4AIfB/ACDg8E4AcPC/ABCg8N8A4IzwzwAQL/CAbQ",
        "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",
    },
}
end)()
local WorkshopView = (function()
local registry = WorldRegistry
local Plaza = PlazaRules
local glyphs = WorkshopGlyphs
local Atlas = SharedAtlas
local Lifetime = SharedLifetime
local U = CS.UnityEngine

local View = {}
View.__index = View
local hud = registry.hud
local rules = registry.gameplay.craft
local ink = U.Color(.98,.95,.91,1)
local muted = U.Color(.78,.81,.91,1)
local panel_color = U.Color(.15,.17,.30,.91)
local header_color = U.Color(.20,.24,.39,.96)
local peach = U.Color(.94,.61,.70,1)
local rose = U.Color(.58,.35,.50,1)
local gold = U.Color(1,.79,.36,1)
local teal = U.Color(.26,.76,.73,1)
local rim = U.Color(.35,.38,.56,1)
local dark = U.Color(.22,.16,.22,1)

local function make_rect(parent, name)
    local game_object = U.GameObject(name, typeof(U.RectTransform))
    local rect = game_object.transform
    rect:SetParent(parent.transform, false)
    rect.anchorMin, rect.anchorMax, rect.pivot = U.Vector2(0,1), U.Vector2(0,1), U.Vector2(0,1)
    return game_object
end

local function place(object, x, y, w, h)
    object.transform.anchoredPosition = U.Vector2(x, -y)
    object.transform.sizeDelta = U.Vector2(w, h)
end

local function image(parent, name, color, sprite)
    local game_object = make_rect(parent,name)
    local graphic = game_object:AddComponent(typeof(U.UI.Image))
    graphic.color, graphic.raycastTarget = color, false
    if sprite then
        graphic.sprite, graphic.type = sprite, U.UI.Image.Type.Sliced
    end
    return game_object, graphic
end

local function pill_sprite()
    local size, radius = 32, 15
    local texture = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    for y=0,size-1 do
        for x=0,size-1 do
            local dx = math.max(0,radius-x-.5,x+.5-size+radius)
            local dy = math.max(0,radius-y-.5,y+.5-size+radius)
            local alpha = math.max(0,math.min(1,radius+.5-math.sqrt(dx*dx+dy*dy)))
            texture:SetPixel(x,y,U.Color(1,1,1,alpha))
        end
    end
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:Apply(false,true)
    return Lifetime.keep(U.Sprite.Create(texture,U.Rect(0,0,size,size),U.Vector2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(radius,radius,radius,radius)))
end

local function label(parent,name)
    return { root=make_rect(parent,name), letters={} }
end

function View:glyph(index)
    local sprite = self.sprites[index]
    if not sprite then
        local x = index % glyphs.columns * glyphs.cell_w
        local y = glyphs.height - (math.floor(index/glyphs.columns)+1)*glyphs.cell_h
        sprite = Lifetime.keep(U.Sprite.Create(self.text_texture,
            U.Rect(x,y,glyphs.cell_w,glyphs.cell_h),U.Vector2(.5,.5)))
        self.sprites[index] = sprite
    end
    return sprite
end

function View:text(node, value, x, y, w, h, size, color)
    if node.value==value and node.x==x and node.y==y and node.w==w
        and node.h==h and node.size==size and node.color==color then return end
    node.value,node.x,node.y,node.w,node.h,node.size,node.color = value,x,y,w,h,size,color
    local codes,width = {},0
    for _, code in utf8.codes(value) do
        local entry = glyphs.glyphs[code] or glyphs.glyphs[63]
        codes[#codes+1],width = entry,width+entry[2]
    end
    place(node.root,x,y,w,h)
    local scale=math.min(size/glyphs.em,w/math.max(1,width),h/glyphs.cell_h)
    local offset=(w-width*scale)/2
    for index,entry in ipairs(codes) do
        local letter=node.letters[index]
        if not letter then
            local object,graphic=image(node.root,"glyph",ink)
            letter={ root=object,graphic=graphic }
            node.letters[index]=letter
        end
        letter.graphic.color,letter.graphic.sprite = color,self:glyph(entry[1])
        place(letter.root,offset-glyphs.pad_x*scale,(h-glyphs.cell_h*scale)/2,
            glyphs.cell_w*scale,glyphs.cell_h*scale)
        offset=offset+entry[2]*scale
        letter.root:SetActive(true)
    end
    for index=#codes+1,#node.letters do node.letters[index].root:SetActive(false) end
end

function View:button(parent,name,color,call)
    local root,graphic=image(parent,name,color,self.pill)
    graphic.raycastTarget=true
    local button=root:AddComponent(typeof(U.UI.Button))
    button.targetGraphic=graphic
    local next_press=0
    button.onClick:AddListener(function()
        local time=U.Time.realtimeSinceStartup
        if time<next_press or not button.interactable then return end
        next_press=time+hud.debounce_seconds
        call(time)
    end)
    return {root=root,graphic=graphic,button=button,label=label(root,"label")}
end

local function screen()
    local w,h,safe=U.Screen.width,U.Screen.height,U.Screen.safeArea
    local left,right,top,bottom=safe.xMin,safe.xMax,h-safe.yMax,h-safe.yMin
    local center=w/2
    local lane=2*math.min(center-math.max(left+4,w*hud.corner_width+4),
        math.min(right-4,w*(1-hud.corner_width)-4)-center)
    if w<h or h<220 or lane<3*hud.touch_target_px+18 then return nil end
    return {w=w,h=h,left=left,right=right,top=top,bottom=bottom,center=center,lane=lane}
end

function View.new(actions)
    local root=Lifetime.keep(U.GameObject("star_cute_workshop"))
    local canvas=root:AddComponent(typeof(U.Canvas))
    canvas.renderMode,canvas.sortingOrder=U.RenderMode.ScreenSpaceOverlay,235
    root:AddComponent(typeof(U.UI.GraphicRaycaster))
    local self=setmetatable({root=root,actions=actions,sprites={}},View)
    self.pill=pill_sprite()
    self.text_texture=Atlas.texture(glyphs,"star_cute_craft_characters")
    self.prompt=self:button(root,"start_workshop",peach,actions.begin)
    self.prompt.root:SetActive(false)
    local backdrop=image(root,"craft_notice",panel_color,self.pill)
    self.notice={root=backdrop,label=label(backdrop,"label"),deadline=0}
    backdrop:SetActive(false)
    return self
end

function View:prompt_at_forge(visible,count)
    local s=screen()
    local show=visible and s~=nil and not self.panel
    local prompt=self.prompt
    prompt.root:SetActive(show)
    if not show then return end
    local w=math.min(s.lane-8,330)
    local h=hud.touch_target_px
    place(prompt.root,s.center-w/2,s.bottom-h-16,w,h)
    self:text(prompt.label,string.format("开始炼灯  星砂 %d/%d",count,rules.cost),8,0,w-16,h,24,dark)
end

function View:notify(value,now)
    local s=screen()
    if not s then return end
    local notice=self.notice
    local w=math.min(s.right-s.left-18,460)
    place(notice.root,s.center-w/2,s.top+16,w,52)
    self:text(notice.label,value,12,0,w-24,52,22,ink)
    notice.root.transform:SetAsLastSibling()
    notice.root:SetActive(true)
    notice.deadline=now+2.7
end

function View:expire_notice(now)
    if self.notice.root.activeSelf and now>=self.notice.deadline then
        self.notice.root:SetActive(false)
    end
end

local function button_place(self,entry,value,x,y,w,h,color,foreground,size)
    entry.graphic.color=color
    place(entry.root,x,y,w,h)
    self:text(entry.label,value,4,0,w-8,h,size or 20,foreground or ink)
end

function View:open()
    if not screen() then return false end
    self:close()
    local body=image(self.root,"craft_panel",panel_color,self.pill)
    local panel={root=body,tracks={}}
    self.panel=panel
    panel.header=image(body,"craft_header",header_color,self.pill)
    panel.title=label(panel.header,"title")
    panel.status=label(body,"craft_status")
    panel.legend=label(body,"hit_legend")
    panel.hit=self:button(body,"quench",gold,self.actions.tap)
    panel.exit=self:button(body,"exit_craft",rose,self.actions.exit)
    panel.auxiliary={}
    for i,id in ipairs(Plaza.auxiliaries) do
        panel.auxiliary[i]=self:button(body,id,rim,function(now) self.actions.auxiliary(id,now) end)
    end
    local colors={rim,teal,gold,teal,rim}
    for index,color in ipairs(colors) do
        local track={}
        panel.tracks[index]=track
        for slice=1,7 do
            local segment=image(body,"arc_segment",color,self.pill)
            segment.transform.pivot=U.Vector2(.5,.5)
            track[slice]=segment
        end
    end
    panel.cursor=image(body,"arc_cursor",ink,self.pill)
    self.prompt.root:SetActive(false)
    return true
end

local function arc_point(layout,t)
    local angle=(t-.5)*1.93
    return layout.w*.5 + layout.w*.40*math.sin(angle),
        layout.arc_y + layout.arc_rise*(1-math.cos(angle))/(1-math.cos(.965))
end

local function layout_for(s)
    local w=math.min(s.w*.67,730,2*math.min(s.center-s.left,s.right-s.center)-14)
    local h=math.min((s.bottom-s.top)*.87,545)
    local d=hud.touch_target_px
    local compact=h<310
    local hit_y=h-d-13
    local arc_y=compact and 92 or math.max(114,h*.29)
    local clearance=hit_y-arc_y-(compact and 12 or d+23)
    return {
        w=w,h=h,d=d,compact=compact,
        x=s.center-w/2,y=(s.top+s.bottom-h)/2,
        lane=math.min(s.lane-10,w-18),hit_y=hit_y,
        arc_y=arc_y,arc_rise=math.max(4,math.min(clearance,h*.17)),
    }
end

function View:render(session,counts)
    local s=screen()
    local panel=self.panel
    if not s or not panel then return false end
    local l=layout_for(s)
    local w,h,d=l.w,l.h,l.d
    place(panel.root,l.x,l.y,w,h)
    place(panel.header,8,8,w-16,d)
    self:text(panel.title,"百工炼灯坊",13,0,w-d-51,d,26,ink)
    button_place(self,panel.exit,"退出",w-d-16,8,d,d,rose,ink,19)
    self:text(panel.status,string.format("%d秒   剩余%d次   %d分",session.seconds,session.remaining,session.score),
        8,64,w-16,22,21,ink)
    if not l.compact then self:text(panel.legend,"金区 2分   青区 1分",8,88,w-16,22,18,muted) end

    local aux_width=math.max(d,math.min(150,l.lane*.42))
    local hit_width=math.max(d,math.min(216,l.lane*.84))
    local aux_y=l.hit_y-d-9
    if l.compact then
        aux_width=d
        hit_width=math.max(d,math.min(145,l.lane-2*d-8))
        aux_y=l.hit_y
    end
    button_place(self,panel.hit,"淬火",(w-hit_width)/2,l.hit_y,hit_width,d,gold,dark,24)
    for index, name in ipairs({"云晶","星片"}) do
        local control=panel.auxiliary[index]
        local selected=session.auxiliary==Plaza.auxiliaries[index]
        local offset=l.compact and (hit_width/2+4+aux_width/2) or (l.lane/2-aux_width/2)
        local x=w/2+(index==1 and -offset or offset)-aux_width/2
        control.button.interactable=session.can_select
        button_place(self,control,(selected and "✓ " or "")..name.." "..counts[index],
            x,aux_y,aux_width,d,selected and teal or rim,ink,l.compact and 16 or 20)
    end

    local layout_key=string.format("%.2f:%.2f:%.4f",w,h,session.perfect_width)
    if panel.track_layout~=layout_key then
        panel.track_layout=layout_key
        local edges=Plaza.zone_edges(session.perfect_width)
        for index,track in ipairs(panel.tracks) do
            local start,stop=edges[index],edges[index+1]
            for i,segment in ipairs(track) do
                local x1,y1=arc_point(l,start+(stop-start)*(i-1)/#track)
                local x2,y2=arc_point(l,start+(stop-start)*i/#track)
                local dx,dy=x2-x1,y2-y1
                segment.transform.localEulerAngles=U.Vector3(0,0,-math.deg(math.atan(dy,dx)))
                place(segment,(x1+x2)/2,(y1+y2)/2,math.sqrt(dx*dx+dy*dy)+2.5,math.max(9,h*.040))
            end
        end
    end
    local px,py=arc_point(l,session.cursor)
    local dot=math.max(16,math.min(27,h*.067))
    place(panel.cursor,px-dot/2,py-dot/2,dot,dot)
    return true
end

function View:close()
    local panel=self.panel
    self.panel=nil
    if panel then
        panel.root:SetActive(false)
        U.Object.Destroy(panel.root)
    end
end

return View
end)()
local registry = WorldRegistry
local PlayerState = SharedPlayerState
local Plaza = PlazaRules
local View = WorkshopView
local Lifetime = SharedLifetime
local logger = require("official.core.logger").create("lantern-workshop")
local U = CS.UnityEngine
local Actors = CS.DouyinActorService
local Players = CS.DouyinPlayerService
local rules = registry.gameplay.craft
local collect_rules = registry.gameplay.collect

local workshop, profile, plaza, view, control
local disabled, disposed, focus, previous_frame
local points = {}
local sample_at = 0
local profile_wait_until, loading
local can_save, writing, dirty, written, write_at = false, false, 0, 0, 0

local function clock()
    return U.Time.realtimeSinceStartup
end

local function distance_squared(a,b)
    local x,y,z=a.x-b.x,a.y-b.y,a.z-b.z
    return x*x+y*y+z*z
end

local function init_profile(state, persistent)
    if disposed then return end
    profile,plaza,can_save,loading=state,Plaza.new(state),persistent,false
end

local function begin_loading(now)
    if plaza then return end
    if loading then
        if now>=loading.deadline then
            init_profile(PlayerState.new(loading.id),false)
            logger:warnOnce("store-timeout","Player inventory read timed out")
        end
        return
    end
    local player = Players.GetLocalPlayer()
    local id = player and player.playerOpenID
    if type(id)=="string" and id~="" and DouyinNetService and DouyinNetService.isNetworkSettled
        and type(DATASTORE)=="function" then
        local request={ id=id, deadline=now+6 }
        loading=request
        local ok,err=pcall(DATASTORE,function()
            local state,mode=PlayerState.load(id)
            if loading~=request or disposed then return end
            init_profile(state,mode=="loaded" or mode=="new")
            if not can_save then logger:warnOnce("store-read","Runtime inventory status",mode) end
        end)
        if not ok then
            init_profile(PlayerState.new(id),false)
            logger:warnOnce("store-start",err)
        end
    elseif now>=profile_wait_until then
        init_profile(PlayerState.new(id),false)
    end
end

local function changed(now)
    dirty=dirty+1
    if write_at<=now then write_at=now+.45 end
end

local function flush(now)
    if not can_save or writing or written==dirty or now<write_at then return end
    local revision=dirty
    writing=true
    local began,err=pcall(DATASTORE,function()
        local saved,mode,code=PlayerState.save(profile)
        writing=false
        if saved then
            written=revision
            write_at=clock()+.45
        elseif mode=="save_conflict" or mode=="save_not_bound" or mode=="invalid_payload" then
            can_save=false
            logger:warnOnce("store-conflict","Inventory save rejected",mode)
        else
            write_at=clock()+4
            logger:warnOnce("store-write","Inventory save unavailable",mode,code)
        end
    end)
    if not began then
        writing,write_at=false,now+4
        logger:warnOnce("store-exception",err)
    end
end

local function RestorePlayerControl()
    if view then pcall(function() view:close() end) end
    if not control then return true end
    local saved=control
    local actor=saved.actor
    local ok,object=pcall(function() return actor.gameObject end)
    if ok and not Lifetime.alive(object) then
        control=nil
        return true
    end
    local speed=pcall(function() actor.speed=saved.speed end)
    local jump=pcall(function() actor.jumpHeight=saved.jump end)
    local unlock=pcall(function() actor:Immobilize(false) end)
    local valid,move=pcall(function() return actor:CanMove() end)
    if speed and jump and unlock and valid and move then
        control=nil
        logger:info("Movement and jump restored")
        return true
    end
    return false
end

local function conclude(result, now)
    RestorePlayerControl()
    if not result then return end
    if result.item then
        changed(now)
        local prefix=result.pity and "保底获得 " or "获得 "
        view:notify(prefix..registry.items[result.item].name.." "..string.upper(result.grade),now)
    elseif result.reason=="missing_materials" then
        view:notify("流光星砂不足 请去采集",now)
    elseif result.reason=="reward_full" then
        view:notify("背包已满",now)
    elseif result.reason=="interrupted" then
        view:notify("本次炼灯已中断",now)
    end
end

local function guarded(call, ...)
    local ok,err=pcall(call,...)
    if not ok then
        logger:warnOnce("workshop-error",err)
        if plaza then plaza:finish("interrupted") end
        RestorePlayerControl()
    end
end

local function activate(now)
    if disabled or not plaza or control or plaza.round then return end
    local actor=Actors.GetLocalActor()
    if not actor or not actor.isLocal or not actor:IsGrounded() or not actor:CanMove()
        or distance_squared(actor.position,workshop.position)>rules.radius^2 then return end
    local ready,reason=plaza:begin(now)
    if not ready then
        conclude({reason=reason},now)
        return
    end
    local speed,jump=actor.speed,actor.jumpHeight
    if type(speed)~="number" or type(jump)~="number" or jump~=jump or speed~=speed
        or math.abs(speed)==math.huge or math.abs(jump)==math.huge then
        conclude(plaza:finish("interrupted"),now)
        return
    end
    local stand=workshop:TransformPoint(U.Vector3(0,.05,-2.23))
    control={actor=actor,speed=speed,jump=math.abs(jump),stand=stand}
    actor:StopMove()
    actor:Teleport(stand,workshop.rotation)
    actor:Immobilize(true)
    actor.speed,actor.jumpHeight=0,0
    if not view:open() then
        conclude(plaza:finish("interrupted"),now)
        return
    end
    plaza.round.start=clock()
    plaza.round.deadline=plaza.round.start+rules.seconds
end

local function tap(now)
    if not plaza then return end
    local result=plaza:tap(now)
    if result then conclude(result,now) end
end

local function auxiliary(id,now)
    if not plaza then return end
    local result,reason=plaza:toggle_auxiliary(id,now)
    if not result and reason=="ingredient_unavailable" then view:notify("辅料不足",now) end
end

local function leave(now)
    if plaza then conclude(plaza:finish("exited"),now) end
end

function Start()
    guarded(function()
        local anchors=self.transform:Find("world_anchors")
        workshop=anchors and anchors:Find("craft_station/百工炼灯坊")
        if not workshop then
            disabled=true
            logger:warnOnce("no-forge","Workshop anchor or model missing")
            return
        end
        for _, spec in ipairs(registry.collect_points) do
            local anchor=anchors:Find(spec.id)
            local prop=anchor and anchor:Find("material_pickup")
            if prop then points[#points+1]={ id=spec.item, transform=anchor, object=prop.gameObject } end
        end
        view=View.new({
            begin=function(time) guarded(activate,time) end,
            tap=function(time) guarded(tap,time) end,
            exit=function(time) guarded(leave,time) end,
            auxiliary=function(id,time) guarded(auxiliary,id,time) end,
        })
        profile_wait_until=clock()+3
        focus=U.Application.isFocused
    end)
end

local function update_pickups(actor,now)
    local position=actor.position
    for _,point in ipairs(points) do
        if point.respawn and now>=point.respawn then
            point.respawn=nil
            point.object:SetActive(true)
        end
        if not point.respawn and distance_squared(position,point.transform.position)<=collect_rules.radius^2
            and plaza:collect(point.id) then
            point.respawn=now+collect_rules.respawn_seconds
            point.object:SetActive(false)
            changed(now)
            view:notify("采集  "..registry.items[point.id].name.."  +1",now)
        end
    end
end

function GetWorkshopSnapshot()
    if not profile then return nil end
    local counts={}
    for id,value in pairs(profile.inventory_map) do counts[id]=value end
    return {
        inventory=counts, quest_step=profile.quest_step, misses=profile.crafts_without_badge,
        round=plaza:view(clock()), persistent=can_save, locked=control~=nil,
    }
end

local function update()
    if disabled or not view then return end
    local now=clock()
    local actor=Actors.GetLocalActor()
    local focused=U.Application.isFocused
    local focus_lost=focus and not focused
    local suspended=previous_frame and now-previous_frame>1.8
    focus,previous_frame=focused,now
    view:expire_notice(now)
    begin_loading(now)
    if not plaza then return end
    if plaza.round then
        if focus_lost or suspended or not control or actor~=control.actor
            or distance_squared(actor.position,control.stand)>1 then
            conclude(plaza:finish("interrupted"),now)
        else
            local result=plaza:tick(now)
            if result then
                conclude(result,now)
            elseif not view:render(plaza:view(now),{
                PlayerState.quantity(profile,"mat_cloud_sugar"),
                PlayerState.quantity(profile,"mat_celadon_star"),
            }) then
                conclude(plaza:finish("interrupted"),now)
            end
        end
    elseif control then
        RestorePlayerControl()
    end
    if now>=sample_at then
        sample_at=now+.095
        local eligible=not control and actor and actor.isLocal and actor:IsGrounded()
        if eligible then update_pickups(actor,now) end
        local near=eligible and distance_squared(actor.position,workshop.position)<=rules.radius^2
        view:prompt_at_forge(near,PlayerState.quantity(profile,"mat_starsand"))
    end
    flush(now)
end

function Update()
    guarded(update)
end

function OnActorDespawned(actor)
    if control and actor==control.actor then
        if plaza then plaza:finish("interrupted") end
        RestorePlayerControl()
    end
end

function OnEnable()
    disabled=false
    if view then view.root:SetActive(true) end
end

function OnDisable()
    disabled=true
    if plaza then plaza:finish("interrupted") end
    RestorePlayerControl()
    if control then RestorePlayerControl() end
    if view then view.root:SetActive(false) end
    write_at=0
    pcall(flush,clock())
end

function OnDestroy()
    OnDisable()
    disposed=true
    Lifetime.dispose()
end
