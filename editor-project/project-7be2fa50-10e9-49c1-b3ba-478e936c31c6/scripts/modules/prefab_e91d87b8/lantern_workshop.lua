---@id a98849a5-cac3-43f5-b5a1-e1ad7a97ba3a
---@sourceScriptId b11d33a2-48d3-4798-b617-dd751181fdce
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
        claw = {
            target_seconds = 20, daily_free = 3, coin_cost = 5, pool_size = 8,
            radius = 3, speed = 1.10, limit_x = 1.30, limit_z = .72,
            catch_radius = .43, grab_seconds = 2.8, chute = point(1.57, 1.23, -.63),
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
        last_claw_claim = type(raw.last_claw_claim) == "string" and #raw.last_claw_claim <= 32
            and raw.last_claw_claim:match("^%d+%.%d+$") and raw.last_claw_claim or "",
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
local ClawRules = (function()
local registry = WorldRegistry
local PlayerState = SharedPlayerState

local Claw = {}
local rules = registry.gameplay.claw
local FULL = (1 << rules.pool_size) - 1
local MAX_RECEIPTS = 24

local function finite(n)
    return type(n)=="number" and n==n and math.abs(n)<math.huge
end

local function integer(n, lo, hi)
    return finite(n) and n%1==0 and n>=lo and n<=hi
end

local function token(value)
    return type(value)=="string" and #value<=32 and value:match("^%d+%.%d+$")~=nil
end

local function valid_aim(x,z)
    return finite(x) and finite(z) and math.abs(x)<=rules.limit_x and math.abs(z)<=rules.limit_z
end

function Claw.date(now)
    if not finite(now) or now<1 or now>4102444800 then return nil end
    return os.date("!%Y-%m-%d",math.floor(now)+28800)
end

function Claw.quote(profile, now)
    if not profile then return nil, "profile_unavailable" end
    local day=Claw.date(now)
    local free=PlayerState.claw_remaining(profile,day)
    if free==nil or day<profile.daily.claw_date then return nil,"clock_unavailable" end
    if free>0 then return "free",free end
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
    local mode,remaining=Claw.quote(profile,receipt.accepted_at)
    if not mode then return nil,remaining end
    local pet=Claw.species(receipt.slot)
    local already=pet and Claw.owns(profile,pet) or false
    if mode=="free" then
        profile.daily.claw_date,profile.daily.claw_used=day,rules.daily_free-remaining+1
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
    return {mask=FULL,receipts={}}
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

local function current(room,player,ticket)
    local round=room.round
    if round and round.player==player and round.ticket==ticket then return round end
end

function Claw.open(room,player,ticket,now)
    if not integer(player,0,2147483647) or not token(ticket) or not Claw.date(now) then return false,"invalid" end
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
    if #receipts>MAX_RECEIPTS then table.remove(receipts,1) end
end

function Claw.drop(room,player,ticket,x,z,now,random)
    local round=current(room,player,ticket)
    if not round or round.phase~="aim" or now>=round.until_at then return false end
    grab(room,round,x,z,now,random)
    return true
end

function Claw.cancel(room,player,ticket)
    if not current(room,player,ticket) then return false end
    room.round=nil
    if room.mask==0 then room.mask=FULL end
    return true
end

function Claw.tick(room,now,present,random)
    local round=room.round
    if not round then return false end
    if not present or (round.phase=="aim" and now-round.beat_at>2.8) then
        return Claw.cancel(room,round.player,round.ticket)
    end
    if now<round.until_at then return false end
    if round.phase=="aim" then
        grab(room,round,round.x,round.z,now,random)
        return true
    end
    return Claw.cancel(room,round.player,round.ticket)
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
        or type(room.receipts)~="table" or #room.receipts>MAX_RECEIPTS then return nil end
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
    width=588, height=1081,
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
        [10003] = { 95, 29.000 },
        [19968] = { 96, 34.000 },
        [19969] = { 97, 34.000 },
        [19977] = { 98, 34.000 },
        [19978] = { 99, 34.000 },
        [19979] = { 100, 34.000 },
        [19981] = { 101, 34.000 },
        [19982] = { 102, 34.000 },
        [19990] = { 103, 34.000 },
        [20013] = { 104, 34.000 },
        [20048] = { 105, 34.000 },
        [20113] = { 106, 34.000 },
        [20116] = { 107, 34.000 },
        [20154] = { 108, 34.000 },
        [20195] = { 109, 34.000 },
        [20313] = { 110, 34.000 },
        [20445] = { 111, 34.000 },
        [20809] = { 112, 34.000 },
        [20813] = { 113, 34.000 },
        [20820] = { 114, 34.000 },
        [20869] = { 115, 34.000 },
        [20877] = { 116, 34.000 },
        [20923] = { 117, 34.000 },
        [20934] = { 118, 34.000 },
        [20986] = { 119, 34.000 },
        [20998] = { 120, 34.000 },
        [21097] = { 121, 34.000 },
        [21152] = { 122, 34.000 },
        [21253] = { 123, 34.000 },
        [21306] = { 124, 34.000 },
        [21345] = { 125, 34.000 },
        [21435] = { 126, 34.000 },
        [21451] = { 127, 34.000 },
        [21462] = { 128, 34.000 },
        [21482] = { 129, 34.000 },
        [21484] = { 130, 34.000 },
        [21491] = { 131, 34.000 },
        [21516] = { 132, 34.000 },
        [21548] = { 133, 34.000 },
        [21796] = { 134, 34.000 },
        [22120] = { 135, 34.000 },
        [22242] = { 136, 34.000 },
        [22312] = { 137, 34.000 },
        [22343] = { 138, 34.000 },
        [22346] = { 139, 34.000 },
        [22363] = { 140, 34.000 },
        [22402] = { 141, 34.000 },
        [22659] = { 142, 34.000 },
        [22812] = { 143, 34.000 },
        [22823] = { 144, 34.000 },
        [22825] = { 145, 34.000 },
        [22855] = { 146, 34.000 },
        [22909] = { 147, 34.000 },
        [22987] = { 148, 34.000 },
        [23043] = { 149, 34.000 },
        [23376] = { 150, 34.000 },
        [23436] = { 151, 34.000 },
        [23453] = { 152, 34.000 },
        [23456] = { 153, 34.000 },
        [23467] = { 154, 34.000 },
        [23567] = { 155, 34.000 },
        [23616] = { 156, 34.000 },
        [23707] = { 157, 34.000 },
        [24037] = { 158, 34.000 },
        [24038] = { 159, 34.000 },
        [24039] = { 160, 34.000 },
        [24046] = { 161, 34.000 },
        [24050] = { 162, 34.000 },
        [24065] = { 163, 34.000 },
        [24066] = { 164, 34.000 },
        [24120] = { 165, 34.000 },
        [24187] = { 166, 34.000 },
        [24213] = { 167, 34.000 },
        [24320] = { 168, 34.000 },
        [24377] = { 169, 34.000 },
        [24405] = { 170, 34.000 },
        [24425] = { 171, 34.000 },
        [24471] = { 172, 34.000 },
        [24517] = { 173, 34.000 },
        [24700] = { 174, 34.000 },
        [24895] = { 175, 34.000 },
        [25104] = { 176, 34.000 },
        [25235] = { 177, 34.000 },
        [25343] = { 178, 34.000 },
        [25423] = { 179, 34.000 },
        [25509] = { 180, 34.000 },
        [25910] = { 181, 34.000 },
        [25918] = { 182, 34.000 },
        [25968] = { 183, 34.000 },
        [26009] = { 184, 34.000 },
        [26029] = { 185, 34.000 },
        [26102] = { 186, 34.000 },
        [26126] = { 187, 34.000 },
        [26143] = { 188, 34.000 },
        [26230] = { 189, 34.000 },
        [26262] = { 190, 34.000 },
        [26376] = { 191, 34.000 },
        [26377] = { 192, 34.000 },
        [26410] = { 193, 34.000 },
        [26412] = { 194, 34.000 },
        [26421] = { 195, 34.000 },
        [26426] = { 196, 34.000 },
        [26495] = { 197, 34.000 },
        [26497] = { 198, 34.000 },
        [26522] = { 199, 34.000 },
        [26524] = { 200, 34.000 },
        [26597] = { 201, 34.000 },
        [26691] = { 202, 34.000 },
        [26816] = { 203, 34.000 },
        [26825] = { 204, 34.000 },
        [27425] = { 205, 34.000 },
        [27491] = { 206, 34.000 },
        [27597] = { 207, 34.000 },
        [27700] = { 208, 34.000 },
        [27728] = { 209, 34.000 },
        [27785] = { 210, 34.000 },
        [27827] = { 211, 34.000 },
        [27969] = { 212, 34.000 },
        [28014] = { 213, 34.000 },
        [28023] = { 214, 34.000 },
        [28140] = { 215, 34.000 },
        [28165] = { 216, 34.000 },
        [28216] = { 217, 34.000 },
        [28286] = { 218, 34.000 },
        [28369] = { 219, 34.000 },
        [28385] = { 220, 34.000 },
        [28526] = { 221, 34.000 },
        [28779] = { 222, 34.000 },
        [28783] = { 223, 34.000 },
        [28789] = { 224, 34.000 },
        [28857] = { 225, 34.000 },
        [28860] = { 226, 34.000 },
        [28902] = { 227, 34.000 },
        [28909] = { 228, 34.000 },
        [29233] = { 229, 34.000 },
        [29255] = { 230, 34.000 },
        [29392] = { 231, 34.000 },
        [29483] = { 232, 34.000 },
        [29645] = { 233, 34.000 },
        [29705] = { 234, 34.000 },
        [29827] = { 235, 34.000 },
        [29992] = { 236, 34.000 },
        [30028] = { 237, 34.000 },
        [30334] = { 238, 34.000 },
        [30415] = { 239, 34.000 },
        [30596] = { 240, 34.000 },
        [30721] = { 241, 34.000 },
        [30722] = { 242, 34.000 },
        [31048] = { 243, 34.000 },
        [31085] = { 244, 34.000 },
        [31186] = { 245, 34.000 },
        [31354] = { 246, 34.000 },
        [31456] = { 247, 34.000 },
        [31548] = { 248, 34.000 },
        [31639] = { 249, 34.000 },
        [31661] = { 250, 34.000 },
        [31665] = { 251, 34.000 },
        [31958] = { 252, 34.000 },
        [32467] = { 253, 34.000 },
        [32771] = { 254, 34.000 },
        [32819] = { 255, 34.000 },
        [32972] = { 256, 34.000 },
        [32982] = { 257, 34.000 },
        [33030] = { 258, 34.000 },
        [33457] = { 259, 34.000 },
        [33639] = { 260, 34.000 },
        [33719] = { 261, 34.000 },
        [33804] = { 262, 34.000 },
        [34255] = { 263, 34.000 },
        [34425] = { 264, 34.000 },
        [34588] = { 265, 34.000 },
        [34913] = { 266, 34.000 },
        [35201] = { 267, 34.000 },
        [35266] = { 268, 34.000 },
        [35299] = { 269, 34.000 },
        [35797] = { 270, 34.000 },
        [35831] = { 271, 34.000 },
        [35868] = { 272, 34.000 },
        [35895] = { 273, 34.000 },
        [35930] = { 274, 34.000 },
        [36153] = { 275, 34.000 },
        [36215] = { 276, 34.000 },
        [36229] = { 277, 34.000 },
        [36275] = { 278, 34.000 },
        [36339] = { 279, 34.000 },
        [36710] = { 280, 34.000 },
        [36733] = { 281, 34.000 },
        [36741] = { 282, 34.000 },
        [36798] = { 283, 34.000 },
        [36807] = { 284, 34.000 },
        [36816] = { 285, 34.000 },
        [36830] = { 286, 34.000 },
        [36864] = { 287, 34.000 },
        [36865] = { 288, 34.000 },
        [36895] = { 289, 34.000 },
        [36898] = { 290, 34.000 },
        [37266] = { 291, 34.000 },
        [37319] = { 292, 34.000 },
        [37329] = { 293, 34.000 },
        [38035] = { 294, 34.000 },
        [38083] = { 295, 34.000 },
        [38107] = { 296, 34.000 },
        [38134] = { 297, 34.000 },
        [38145] = { 298, 34.000 },
        [38182] = { 299, 34.000 },
        [38271] = { 300, 34.000 },
        [38598] = { 301, 34.000 },
        [38646] = { 302, 34.000 },
        [38656] = { 303, 34.000 },
        [38738] = { 304, 34.000 },
        [38901] = { 305, 34.000 },
        [39030] = { 306, 34.000 },
        [39057] = { 307, 34.000 },
        [39063] = { 308, 34.000 },
        [39118] = { 309, 34.000 },
        [39134] = { 310, 34.000 },
        [39532] = { 311, 34.000 },
        [40060] = { 312, 34.000 },
        [40100] = { 313, 34.000 },
        [40120] = { 314, 34.000 },
        [40482] = { 315, 34.000 },
        [40784] = { 316, 34.000 },
        [40863] = { 317, 34.000 },
        [65306] = { 318, 34.000 },
    },
    data={
        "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",
        "AAEKHw0D8AEB8AUCHwHwAAoPB2AMDwNgCA8J8AAEDwkQCQ8DEA8NYAUPCvAEBg8HEAsPAQABDwsAAs8J8AEJDwmQBR8NCAHwAwsPDQoHAwADBAKQ",
        "AgMCAAMHCw4PCdAEDw58Dg8OfA0PCvCtBg8HYAkPBRAEDwwgDg8B0AUPDGALDw4IDwxQDA8G8BIKDwcFDh8JAfACDP8IA/AACg8NbA4PfA4PCfAA",
        "BA8JEAkPAxAPDQAFHSwNDw48DQzQBg8HEAsPAQABDwsAAQ8NgAYPCfABCQ8JYAQJAAk/CPACA18OCwYBkAIGCg5PDgLABP8HCvCtBg8HYAkPBRAE",
        "DwwgDg8B0AQPDVAKDw4DAQ4PBEANDwXwEgwPDR8MA/AECR+9Dh8OPQ4PBfAACv8FCfAABJ8NAAXPDNAGnwsAAQ8NgAYPCfABCQ8JMAMIDR8HAgAB",
        "CA8N8AQCBAYJDD8LBgEwAQYMPw0KBgQC4AQPC3AJDwdwBQ8K8KcBDTwNDw08DQIACQ8FEAQPDCAODwHQAw8OQAkfBRAJDwlADQ8F8BIOHw0F8AYG",
        "Dw3ADg8F8AcKDwdgDA8DYAgPCfAABA8NGg0PCxoPDQAEDwogBQ8KIAMPDNAGDwwaDg8qDwsAAQ8NgAYPCfABCQ8JEAoOPwsFIAEfAfAIAQQJDh8O",
        "BxEIDi8LBgLwBAQPC3AJDwdwBQ8K8KjPAgAJDwUQBQ8NIA4PAdADDw4wCR8GIAMPDkANDwXwEQEvCvAHAx/ACw8I8AcKDwdgDA8DYAgPCfAABA8J",
        "EAkPAxAPDQAEDwogBQ8KIAMPC9AGDwcQCw8BAAEPCwABDw2ABg8J8AEJDwkQBg8NCQUBUA0PBPAMBAofHh8LBgHwBwQPC3AJDwdwBQ8K8AIBJgHw",
        "kQ8OIAYPByAMDwIACQ8FEAUPDSAODwHQAh8gCR8GQA4PBDANDwTwEQIPDg0PCfAGAR8CsAgPDPAEBgMACg8HYAwPA2AIDwnwAAQPCRAJDwMQDw0A",
        "BA8KIAUPCiADDwvQBg8HEAsPAQABDwsAAQ8NgAYPCfABCQ8JIAGQCw8F8A4EPwXwCAMABA8LcAkPB3AFDwrwAgMvAvCRDw4gBg8HIAwPAgAJDwUQ",
        "BRogDg8B0AIfEAkfB1AJDwkwDQ8E8BEDDw0CDg8H8AYODwSwBQ8O8AMFHwUKDwdgDA8DYAgPCeAFBg8JEAkPAxAPDQAEDwogBQ8KIAMPC8AGBw8H",
        "EAsPAQABDwsAAh+NDg8J8AEJDwnQCw8ZDQ8MA/AIBA4PCwwPDgTwBw0MBg8LcAkPB3AFDwrwAgMvAvCRDw4gBg8HIAwPAgAJDwVwDg8B0AIfEAYP",
        "B2AFDw0wDQ8E8BEDDw0ABB8E8AUMDwawAh8D8AICCx8ODw5tH30ODwnQBS8NGw0PKw8NAAQPCiAFDwogAw8LsAcvDRsODysPCwADzwrwAQr/Bw7w",
        "BwUfCRAJHwXwBQMOLw59Dg8OfQ4PCvACAy8C8JEPDiAGDwcgDA8CAAkPBXAODwHQAR8gAnABHwIgDQ8E8BEEDwwQCA8OAfAECg8IwA0PBvAEB/8H",
        "CuAMrw4ABM8LsAENrwwQAZARAvABCw49H20OLwkEAgAKDwXwBQUfBzAHHwTwBQEI/wgM8KgfKwwPDSsODwIACb8C0AEfwA0PBiANDwTwEQUPCyAM",
        "DwvwBAgPC8AKDwrwBQQODwlwBw8NAVAR4AEODwQgDA8DABEABA8OKw0PDisMDwvAAw8OAhABHgEAEfAXDQ8HQAYfCQIwBQ8J8AQCDg8HUAkPDgLw",
        "BgMNDw4DYAUfBmABAvCozwIACQ0cDQ8OTA0C0AEfAbAKDwogDQ8E8BEFDwsgAx8G8AMHDw7ABw8N8AYDDg8JcAgPDPAIBQ8MIAQPCjAEDwogBQ8K",
        "IAMPC9AHDwsgBg8IIAHgEfAFBw8OASAKDw0EUAIOBfAEDA8LcAwPC/AHAQofBmAEHwbwsA8OIAYPByAMDwJABA8O8AUBHwGwBwkEIA0PBPARBg8M",
        "MAoOBfADAxcBsAQfAfAGBA4PB3ALDwnwCAoPBiANDwMgBA8KIAUPCiADDwvgDA8EEAEeARAJD94PBaABgAIFAiALDw0CYAEC8AQHDw4CcAMfBvAI",
        "Bx8GYAUfBPCvDw4gBg8HIAwPAlANDwXwBAIfAfACDQ8F8AAC8AAGDw0wAgHwFAEfBPAHBR8EYAIODwXwBwMPDSAGDwkgBA8KIAUPCiADDwvgBA8M",
        "IAgPBxAJ/wAFoA0ODRwLGhkIFwYFCw8OBAIR8AQLDk0fDp0ODw5NDg/wAgYfBmAHDw4D8K4PDiAGDwcgDA8CUAgPCvAEAh8B8AINDwXgAv8DDfAb",
        "DA8I8AgIDw59Dg8OAvAHCm8BEAQPCiAFDwogAw8M8AAMXw4QEUACHwMwAQIBoA3/Bh4dHAewC/8N8AMGH30fDgLwrQ8OIAYPByAMDwIRMAQfATAR",
        "wAP/BwbgAv8DDvAHDw79Ag4PDPAJDK8MAfAHBB87CSAEDw4sDQ8OPA8M8AAGDw4rDAeACg8L8AMCERIDFBUGFwsfGgsMHQ5fCLACAaABDg8HoAEC",
        "8AQJrw0C8K3PAgrfCcAE/wcH4AEEA/IAAwXwB/8HAvAIAx8FYBHwCQ0PBGAGzw3wAAEODwKwAx8D8A8BDg8KMAUMDQEAARIEA/AJCg8N8BIBDg8L",
        "cAHwrQENHGssAgodnA0OCcABAgHwAwECAfArBBLxAwIB8AkJDw4B8BEIDwlgEaAR8AEKDwewCw8K8BAKDw4BAAIIDR8LA/AOBR8F8BMGHwbw//BX",
        "Ah8G8BEECwfwFwYLBrADDALwDwILDgkQAR0IAvAQBA0K8BUKBgHw//BYAwHwcAEgAfAUEfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/",
        "8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/wywHwjQPwCCHw0iHwBwHwAAMJ8B0JDgnwCQID0ATwBxsGAcAIDPAPAh0C8AoFAfAeAx0CoAIB8A0B",
        "Cw8H8AcKDwswAhcBMAYHBAAFDh8OCfAECAkF8BMCBALwAhHwDAMJA+ADBLAFBwKQAgsFsAEJ8AEIA7AMTwsD8AQMCgLQDQ8J8AUDDQZAAQIBsAoP",
        "CfAAAQdgCQ8MBwKAAQoPBPAACgcgAy8OBwGQCR8G8AACYBIwAR8B8AkFHwsHA+AEDQmwBw4KBQFwAh8BcAEGDA8J8AwDDR8H8AcIDwowAx9ACw8G",
        "AAlPBfADDA8IgAYeHw4MBfACCQ8HUAkNBlAEDT8NBuAMDh8NCSABDB8NBgGgBR4BkAENHwoDYAEMHw0GgAEMDwjgBB8LA4ABbw4B8AIFLwgBoAcP",
        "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",
        "rA5sDQQQAQTQCP8ICPADCw8H4A4PA/ABBw8HUAoPBTABBw4fCwIQBQ8L8AEIDwlABg8KMAoPCDAKDwewBQ8OAiAEDw0ABg8NIAkPBhAGDwwgHwHw",
        "AQwPBaABDg8HIAcPC/ACCw8G8AACHwbwAw4PA0AH7wfwAQ4PA1AfAiABDg8CAw0PDgTwAgsPBkABDw0gBA8KMA4P8AMLDwNADg8BMB9ABg8J8AML",
        "DwdgCg8MAfASAR/wCQsfDgoEgAELDgJgAgcMHwLACCxbDg8NiywI8AML/wMD8AEHDwdQCg8FUAEILwgABA8N8AEIDwlABg8KMAkPCDAKDwfACw8K",
        "IAMPDBANDwQQCQ8FEAUPDCAfAbACASAMDwUQAQIBUAcPDgEgBQ8NsAEPDi0fDh0ODwmwCA8OAcACASAODwMAARIAEbAKDwewAgEgDg8DEAECAQAf",
        "AiAEDwsQAQofBrAHDw4dDg8ODR4PAAEPDSADDwswDg/QAgEgCw8DEAECAP8ACfADCw8HUAQfA/ATAR/wCQYKDi8MBVAEDQ8OBEAFCz8OCPAHBg8M",
        "8BALDw3rHwPwAQcPB1AKDwVwAgsPCwADDw7wAQgPCUAGDwowCQ8IMAoPB8ACDg8CEAMPDBAJDwkQCQ8FEAQPDCAfAaACvwZAAQ4PCDAEDw2wAb8J",
        "AAGQAQ4PCLACv+AKDwegAr8HAB8CIAkPBjAKHwKgB68AAQ8NIAIPDDAOD8ADrwsBDVwfXA0J8AMLDwdQDA8J8AsKix+rDAbgAwgOHw0GEAIKHwsC",
        "IAEHDS8LBgPwCgsPB/APCw8H4A4PA/ABBw8HUAoPBZAGCAACH/ABCA8JQAYPCjAIDwkwCg8H0AgPCRADDwwQBQ8OEAkPBRAEDwwgHwGgAg8OLR8O",
        "LQ4GQAcPDgEwAw8OwAIBIAsPBiAhH54vAqACDj0fPQ7gCg8HoAIPDi0fPQ4HAB8CIA0PA0ALBbARIAsPBiACAAEPDSACDwwwDg/AAw8eHR8ODR4L",
        "cB/wCwsPB0AEDw4B8AsN/wcH8AIFCx8NBAIeBiABCA4fDAYB4AEOzR/NDvABCw8H4A4PA/ABBw8NXA4PBcACH/ABCA8JQAYPCjAIDwkwCg8H0AIP",
        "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",
        "8AkNDwbACR8K8AYODwVwBDABHwIwAvABDg8GYAHfCPAACg8IUAENDwMgAw8NMAMPDfAADQ8EwAkPCPALDA8I0AoG8AUKDwpgBQ8M8AoC/wgF8AAE",
        "Dg18DQ8OjA0OBPALAw8N8A8CHwRgBw8L8AYBAoABAv8CCMAFBwUQCw8DQA3fB9AKDwugBR8B8AgIDw3AAQ4PBvAGCg8LwAIfA/AGCQ8McAKwEfAA",
        "BQ8OAVABBDAEDw5ABQHwAAcPC8AEDw3wCw4PCfAVAQ4PBkABDQ8E8AoCDg38BA0OBfAABP8IBPALAw8O8A8KDwtwBA8O8BIBDw7dDg8I8AILDwNA",
        "DB2MHQ4H0AUKBqABBwPwCQMIBdAGBfAHBQoGwAIZA/AGBAgE8BcBCQYBsAQc8AcDCgbQDAoB8DMGDw4CMAQOCvA1AQIB8AQBAgHwCwQdAfANAQ0P",
        "AnACDQoC8DcKDATw//AtAQUCYAHwjQLw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//DTETAR",
        "8P/w/wIeBPARBg8KIAMMDQNgCA4LAfABAR8FMAIYMAYHA/D/8EQGDQdwE/AaCB7wQx8D8BEFDwkgBA4fBUAKLwnwAh8EMAQPDjALDwYACB8OCfAO",
        "YfABAQsEcAQICwwNHm8eHRwFoAoFcAQICgwNHl8+HQwDoAsDYAEECAsMDR5vHh0cAaAKBGABBQgLDA0Ofx4dHAKgCgNgAQQICwwNHm8eHRwBoAoE",
        "cAQICgwNDn8eHRwCoAsDYAEFCAsMDQ5/Hh0cAaAFDwhwDA8BHr0eDPAIBw8O8AoTAgHwBgECAwLwCw4PAvARBA8IMAELHwYgBh8JDw7wAg4PAzAD",
        "Dw0wCg8FAAweHwOwCwRgAQUJCw0Ovx4NBJAIDw4CQAUN/wQKkAcfBEAGDv8ECJAIDw0BQAcO/wQFkAcPDgIwAQgO/wQGkAgPDQFABw7/BAWQBw8O",
        "AkAFDv8EBpAIDw0BQAYO/wQFoAUPDXwODwD/AAygBAkCkAYPDaAEDAawCf8MCfALDg8C8AgEBgQCATAEDwhQCh8EAAIODwgACw8E8AENDwIwAg8M",
        "MAoPBTAMDwSgCA8OAjABCA7/BAmQAQwPDQIgCB8OCQYFEyIBMhMEBgcICpABDA8OBCAKHw0IBgQDIhEyEwQFBggHkAINDwwBIAsfDQkGBBMSETID",
        "BAUGBwkHkAEMDw4CEAENHw0IBgQDIhEyAwQFBgcJB5ACDQ8LMAsfDgkGBAMiESITBAUGBwkHkAEMDwwBIAkfDAgGBBMiERITFAUGCAeQAg0PDAEQ",
        "AQsfDAgGBAMiETIDFAUHCAagBK8OAAIBQAgPBkABApABDR8JAXAGDw2ABAwfDgKgCf8MCfALDg8C8AgJPw4NCwkKDwlgCg8OAgkPDBAHDwjwAQ0P",
        "AjACDwwwCg8FMAsPBKABDA8NARABDB8MBwUDAgFAIRIDBAUGB6ABDA8NAwAGHwgB8A8BCx8GAQkPDgTwEAINDwwCAAoPDgaAFALwBAEMDw4GAwwP",
        "DQXwEAIODwsBAAkfBwHwDwENDwwCAAkPDQRgAhXwBgINDwwCAQsPDQRwDQ4D8AUEDwhwDA5wCA8G8AECCQ4fDgdgBg8NYAILLw0HAaASAZAGDwww",
        "AQJAARLwCw4PAvAICx6fDAoHBQIQCw8MDg8EEAQPCvABDQ8CMAIPDDAKDwUwCw8EsAEMDw0DAQsPDQTwEQELHwwfBvATCT8NAvACAwXQAgwPDg0P",
        "DgKQDQ8H8AYKPw0CAAEE4AYB0AMODw0LHwUAAfAAAeABCx8NDw0BcAUPDfAHAQsfDg8MAYANDwLwBQQPCHAMDnAIDwbwAwEHDh8MA0AGDw1QBw4f",
        "DAXwBQULBSAGDwwgBQ8M8AQCEbAODwKQAQLwAQEDBAUJDx5PDAABDR8MIAIOBqAKBwQCEA0PAjACDwwwCg8FMAsPBMABCz8NAfAUCC8HgAUeDw4M",
        "BvAFBQ0PDQIQAgHgCQ8J0AEKHw4DoAsPBfAHBQ0PDQEQBw8OCQSgBw8L4AINLwUAAQ4JAcACDQfwAAgfDgIAAmAEDwxwBQLgBw4PDQGQDA8C8AUE",
        "DwhwDA5wCA8G8AUBCC8HMAYPDTACDB8MBfAHDA8IIAYPDCABDg8G8AMM/wwO8AUEDwgAAQMGCBsQBB8HMASgAT8OCw4PBDACDwwwCg8FMAsPBOAH",
        "Dg8NAgAIBvABA/ABAw8OkAhfAvAFBg8LIA4PDgwKCAYEAmABDg8F8AAGDwuwCw8F8AgFDwsgCT8OCQNgBh8K8AABCQ8LEAsfDQSgAg0PDgHwAAUP",
        "CwAEDwkBQAQPC1ABCg8K8AAGDwoQDQxrDg8MawwNsAQPCHAMDiACMAgPBjABAvABAgofCiAGDw0gAw4fB/AIAx8CIAYPDDAFDw4C8AIMD84frg8O",
        "8AUEDwiAAR8L8AACCgsNXw0KBgECDw48Dg8NPA4PBPAABQ8LAAQfCwLQAw8I8AACDw6QFQMCBh8E8AUGDwsQA58NCwgGAwAIDw3wAQUPC7AKDwXw",
        "CAUPCzAODwkMLwwEMAcfCvACBQ8LEAEHDh8GgAMNDw0C8AEFDwsACx8OBTAEDwtABA4fB/AABg8KEP8EDrAEDw16HhACzwrwAwUODwwBAAYPDBAF",
        "HwwC8AkKDwowBg8MQAsPCfACAdAODwKgAvAFBA8IgAYvBPAEAgUODw4vCALvBPAABQ8LAAIJHw4EwAwPDQHgAg8O4A4PBfAFBg8LEAEGDg8LBggK",
        "DA5fDh8F8AEFDwuwCg8F8AgFDwswDA8EAAIIDQ8HIAgfCfADBQ8LMAILHwdgBA4PDAHwAgUPCxAFDB8IIAQPCyABCR8MAvABBg8KEAIBYAwPAmAB",
        "ArAErw4ABQINHBsNDw0bLAnwBAIMDwwBBQ8MAAUfB/AKAx8DMAYPDEAEHwLwEA4PAvAKBwxLDA8NOwwHIAoPDQ8M8AYNDxIFCQYCDwwwCg8FMAsP",
        "BPAABQ8LIAMMHwagCB8D8AACDw7gDQ8F8AUGDwswBA8OAUADBQgLDh8M8AIFDwsAEYAKDwVgEeAFDwswDA8EMBQQCR8H8AQFDwtQCR8FQAYfCgHw",
        "AwUPCzAGDg8LAQAEDwsQBg4PDgfwAwYPCqAMDwLwBQQPCHAMDgoPBEAIDwbwCwEKDwsFDwsEDw4E8AsMDwpABg8MUA0PCvAQDg8C8AoM3wcgDQ8E",
        "Dg8E8AUNDwIwAg8MMAoPBTALDwTwAAUPC0AJHwaABB8H8AECDw7gDQ8F8AUGDwtACw8IgAMfBfACBQ8LAAkffi9OLwXgBQ8LMAwPBFABCx8G8AUF",
        "DwtgCQ8OAiAJHwjwBQUPC0ADDA8MAQQPCwMMHwoC8AQGDwowAgFADA8CQAEC0AQPCHAMDgYPDUAIDwbwDQsPDQ8NHgPwDAULAkAGDwxQBggC8BAO",
        "DwLwCgUPDgEgBA8IMBEQAR8BBw8K8AUNDwIwAg8MMAoPBTALDwTwAAUPC1AIHwRgAQ4PCvACAg8OgAMBMA0PBfAFBg8LQAMPDgFwCw8L8AMFDwsA",
        "Cf8FBeAFDwswDA8EQAINLwsC8AQFDwtwDA8KAAIMDw4E8AYFDwtQAQkPDAQPDh8LA/AGBg8KIAL/AArQBA8IBgFQDA4ACg8GMAgPBvACEYABDD8E",
        "kBHAAQIBgAYPDJABAgHwAAGgDg8CUBEC8AILDwYgBQ8JcAQPDQABHwHwBA0PAjACDwwwCg8FMAsPBPAABQ8LYAoPDWALDw0B8AICDw6ADQwCIA0P",
        "BfAFBg8LUAwPB2AEHwLwAwUPCwASgAoPBVABAgHgBQ8LMAwPBDAFDg8MBA0PDgTwAwUPC3ADHwcODwsB8AcFDwtwCA8MHwsE8AgGDwogAgxaDg9a",
        "CwjQBA8KDwhQDA4AAg8OPA4PDTwNDgKgCf8MCcAD/woE8AAL/wcC8AEEDwsgBg8JcAYPChAKDwbwBA0PAhABAAIPDjwODw08Dg8E8AAFDwtgAQ0P",
        "B0AIDw4D8AMCDw5wBh8DIA0PBfAFBg8LUAYPDWANDwjwBAUPC7AKDwXwCAUPCzAMDwQgCB8JEAEJHwjwAgUPC4ALHw4G8AkFDwsQEUAIHwxgEfAB",
        "Bg8KoAwPAvAFBA8IDA4BAAEMLw4QCt8CoAn/DAnAA/8KBOAB/wgC8AIODwIQBAgGcAgPBxAFDwvQBg49Hw0OHwQC7wTwAAUPC3AFDw4BIAUfBfAA",
        "AgEQAg8OYAEODwkwDQ8F8AUGDwtQAQ4PBEAIDw0B8AQFDwuwCg8F8AgFDwswDA8EIAQOBkAGHwoB8AAFDwsAAQIBQAUfAnABAvAABQ8LEAP/AgTw",
        "AQYPCqAMDwLwBQQPCAUPBAAEDwsJHhAEDwogCA8GQAGwEaAGDw2wAQLAAQKQBg8MoBHwAAQNDwlwDg8CYAEC0AEDAhAKDwiQAQIACQ8GEAEfAcAN",
        "rwQCDwwwCg8FMAsPBKADDi0ODwuADQ8HEAMODwjwAQ5fYAkPDgEwDQ8F8AAEDi0ODwtgCQ8KQAwPBfAAAg8tDg8LsAoPBfADAQ8OHQ4PCzAMDwSw",
        "BQ8IwAIgBQ8LAAP/BAygAQ8OHQ4PDBACH0wNDw5cHwSwAg8OHQ4PCiB7Dg9rDATABA8IAQ8IAAQPBAAMDiAODwEQCA8G8A8GDw1AAvARBg8M8A4E",
        "Dw4BYA4PAvAHA/8CCAALDwQgDA8GwAgPCSANDwIAAQIBAg8MMAoPBTALDwSgA18MgAcPDAABDQ8K8AJdDgFABh8FQA0PBfAABF8MYAQfAUAF8AEC",
        "XwwgAQIBUAoPBSARAgGwAV8MMAwPzQ4EwAJfCwADH14fjg8MoAFfDRACDw5ABA8LUAwPA7ACXwsgDf8BBcAEDwgADQoABA8EAAwOIAoMAhAJDwfw",
        "CAMEQAcPDjAJDwbwEAYPDPAPDA8IYA4PAvAHAw4NLA4PDYwNCAAMDwMgCA8LwAEPDSANDwIwAg8MMAoPBTALDwSwAUABgAEfAgsPDAHwDgQfCFAN",
        "DwXwABFAAXAODwbwCAFAASAH/wEEwAFAATAM79ACDk0MEAFgCg8HgAGwAUACEAIPDkAEDwtQDA8DwAEwAQQABwUDAVANDwJQEQMBoAQPCAALDAAE",
        "DwQADA4QETADBAIwEfACCQ8JMAETMAYPDgHwAgQDoAYPDLAGBfABBQ8OAVAODwLwDQcPCrANDwIgAwYC0AwPAxANDwIwAg8MMAoPBTALDwTwDQsP",
        "DQ8NAfAOAQ4PC2ANDwXwCQECQAkPDKACAfAFC/8BBPAIDA8EkAEf8BAIDwjwDwIPDkAEDwtQDA8D8AQELwwHAjAODwMwAgcLDg8IoAQPCAAJDgAE",
        "DwQADA4QDc8I8AEBDg8FQAYNBTALDwnwAQEODwkBEAECATAGDwxAAQIgBQ0PDPACDQ8GUB8D8A0DHwKgDg8B8AQIDwcQDg8DMAIPDjwODw08Dg8E",
        "8A0IHw4D8BAECwFgDQ8F8AkFH04fHX4fA/AFAgwPCUAKDwUwAQIB8AgMDwSQAR/wEAYPCvAPAg8OQAQPC1AMDwPwBAMHCg4vCwQQFgIAAgcNPw0K",
        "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",
        "AfA9AgkDcAcE8BIFCwrwFQEeBPBJAgcB8AwGDw4C8GEB8KIR8JcB8GsFAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8IcB8P/wxwcC8BADHAEAAcAHDR4MBvAACwoIBwUC8AIFDA0B8AYIAvAQBTACAwIAAwKABgwJ8B0GCgPwCAMGBfAUAbBR",
        "8AMGDAvQCwwF8AIB8BkKCQcFAvAFBQwFsATwGQXwAzHwAgED8BcBA3AKHweABwwOHw4MBdADHwACDgoCcAEFAAxPAtAFXw4LBwOgAQcNLwjQAVAI",
        "HwoCgAkOLw0JAaACDA4BIAcPCgMfDQJgBg8K8AYFA/AEBx8N8AAHYAcPDFAIDh8ODAPwAREgBwtQAgYKDA6PBPAABg8N0A4PBfABCQYQCB8OCgFA",
        "Bw0ODw4LAvAEBE8OCwYB0AIHDh8LoAkPBIAECAoLDR6PHg0HkAkPBXABBQkLDA0Orx4DkAIMDQGwAwcJCw0eTx4DoAcPDAYBQAQNHwlgBH8EwAIP",
        "DgAHLwdQAQwPBAIBAAENDwTQAxYHCQsNPwwHAVADCQ4fDgkD0AcNAkAHDS8IYAZvCqABDg8GIAYPCQYKDQ8HYAYPCvAGDQ8HIAECwAM/A9AEDw0E",
        "QAYPClAMDw4NHwvwAQcNBBAODwogAQnfCPAABR/eHwTwAAgPDBALDw4fCEALTw4B8AMFCAkKDA4/CQKQBQovDggCoAsPC1ADCg7/AwyQCA8MUAUM",
        "/wQHkAQfCoAECQ7fB6ALLw4JAzABCh8HUAYPDQEQAgwPCcACDw4QAgkfCjABDQ8OBDAMDwXwBQEFCQ0fDggBAAIHDS8MBgHgAx8NAlAEDB8MAkAI",
        "DwoBAAEHHwGgCQ8KIAUPCRAGDwhgBQ8J8AUELwsBAAMPDAgEkAsPCwgPB9AFLwoCIAYPClACIAQPDfABDR8JAQMODwkAAg0fCwYDAgEgERIT8AAF",
        "/wIE8AAEHwEAAhAGDwpABAIQAw4PBvAJAwcLLwdQAwkOLwoF0AMfAiABCB8OCwcFBAMCYRIDBAUHCAGAAQ4PAyABCx8NCQYEAhFgEQIDBBWgBR8G",
        "UAILPwwJBgUEMxQFBgWgAQQOPwsFMAkfBUAGDwowAw8NwAIPDjAEDQ8KEAQODwwCQAwPBfAJBAofDgwvDQgD8AMIHw0BYAYODw4FMAkPBzAODwOg",
        "Aw8OIAQPCBAGDwhgBQ8J8AYKLw0DBj8OCQRQAx8DBQ8J4AwvDgcQBg8KkAMPDfABCC8NEw4PDQ4PDAIwCgwG8AcEDw3QDg8E8AENDwUwBQ8KAAoF",
        "YAgPClACAfAEAgkfCRADCA0vDAYB8AELDwgQAQsfCAHwDwgPCBADDQ8OBPARCA8OAjAFDh8JDg8E8AoODwUKLw0GIAsPDUAGDwkwAR/AAg8OQAEN",
        "DwYHHwkBUAwPBfAIAQUJDj8JA/AHBx8LcAELHwUgCQ8HMAsPBrAODwEQBA8IEAYPCGAFDwnwBggPDA0fCAYJDD8OCQMgCA8LAAMPC+ALDwoMHwsA",
        "Bg8KkAMPDfABBA8eHwUDDh8JUAsPBvAHBA8N0A4PBPABCg8IMAUPCgcfCQFABQ8MQAENCuATAjAFDg8HAAgfDQcCABMC8AAFDwwAAQwvA/AQAg8N",
        "AAIOHw1QEZABAuAMDwkgBh8KAgAODwTwCg4PEAg/DQUAAQ0PBjAGDwlADg8CsAIPDlACLw0EcAwPBfAEAQUIDD8LBw4PC/AJCB8HgAkfBBAJDwcw",
        "CQ8IsAsPBBAEDwgQBg8IYAUPCfAGCA8KAQsPDiAGDx4vBxANDwUAAg8L4AsPBwAGDg0ABt8N8AEDDwwBCQ8GAAUPDGAKDwbwBwQPDdAODwTwAQcP",
        "CjAFDwoBCB8NAjAEDw1ACh8E0AwPCkAGDw4RCAMwDA8K8AABHwEJDwsNDwNgBQsOTw4MCgTQDQ8CDA8IDw1QCb8L4AQfAgAEHwggDg8E8AoODxAI",
        "DwYFDA8IEAcPDTAGDwlADQ8DsAIPDhACASAJDwpAAQIgDA8F8AMHPwwIBAEQAg0PC/AJCx8CMAsCIAoPDgEACQ8HMAgMBbAIDwUQBA8IEAYPCAFQ",
        "BQ8J8AYIDwoQCAwgBQ8MAAQKDwcAAx8BAAIJ8AALDwcQAQcABg8NmgsPDfABAw8MEAUEAAUPCwAJAjAKDwUwF/ABBA8N0A4PBPABBA8MMAUPChAD",
        "DQ8OBCAEDw0wBx8I4AoPCVAMDwZgCw8J8AELDwgPDAEMDwNQBL8EwAkPDA8HAg8NUAgPDnwNDwvwAAsPCQEODwgwDg8E8AoODxAIDwYQBAUQAQ4P",
        "AyAGDwlACQTAAg8OEA7fARAMDwXwBAkPDgNgAg0PCfAIAQ0PCyAGDw0wCw8LAAkPB/ADBw8HEAQPCBAGDxgPXg9eDwXgCA8KIAIgBQ8MIAECAAcP",
        "C/AECw8HQAYPCpADDw3wAQMPDEAFDwsHDw0BIAoPBSACDg8D8AAEDw3QDg8E8AECDw4wBQ8KIAELHwQQAw8MIAIODwrwAAoPCVAIDwlgCg8J8AEH",
        "Hw4CAAwPA1AHDwwCMAECBAwPCsAGHwsAAg8NUAgPCHAGDwrwAAQPDgoPCkAODwTwCg4PEAgPBmAJDwggBg8J8AQCDw4QDAs6Dg8LKgsMDQEQDA8F",
        "8AUJDw0BYAUfA/AIBB8FAAEODwkwAh8ECQ8H8AMFDw0cDQ8NHA0PGO8F4AgPCmAFDwxQCg8I8AQLDwdABg8KkAMPDfABAw8MQAUPCwINDwogCg8F",
        "IAoPC/ABBA8N0A4PBPABAR8BIAUPCkAIDw4DAAQPCyAKDwzwAQkPCVAEDwxgCg8I8AEFHwcQDA8DUAcPCXAEDw3ABB8CAAIPDVAIDwhwBg8K8AEM",
        "Hw4BQA4PBPAKDg8QCA8GYAQPDCAGDwkwAwXQAg8OcAwPA4AMDwXwBgsPDHALDwvwCQoPDQAKDw0BAhMQCA8KCQ8HEBMC0ASvCBFABQ8JMAECAeAI",
        "DwpgBQ8MUA0PBPAECw8HQAYPDasPDfABAw8MQAUPCwACDQ8GEAoPBRAFDw4CsAQKAhAEDw3QDg8EEAEHBcAODwIgBQ8KUAgPDgIEDwsQBB8C8AEJ",
        "DwhQAw8OYAoPCPABAg8OIAwPA1AHDwlwAR/AAQ8NEAIPDVAHDwhwBg8K8AEHHwZQDg8EkAHgDg8QCA8GIAkHEAEfARAGDwkgAh4CwAIPDnAICgOA",
        "DA8F0AkeTQ4fDm0OH00eCvABAh8JHwMACQ8NEAIfCw8HEA4PB9AEDwoQBA8IEAYPCAIKBzAFDwnwBggPCmAFDwxAAR8B8AQLDwdABt8N8AEDDwxA",
        "BQ8LEAMPDgEACg8FAAIODwWwAQ0PDggBBA8N0A4PBAAHDg8NwA0PAyAFDwpgCA8MBg8KEAsPCPACCQ8IUAIfYAoPCPACHyAMDz0ODAAHDwmAHwLA",
        "HxACHywNDAAHDwhwBg8K8AECHwJQDr8M4A4PEAgPBhABDg8LAgAMDwMQBg8JEAINDw0CwAEPDiAJCokaMAwPBdAJ/wwK8AIKLwcQCA8LIA0PBwUD",
        "EA0PBtADDwsQBA8IEAYPCAQPDgIgBQ8J8AYIDwpgBQ8MQAMPDvAFCw8HQAYPCpADDw3wAQMPDEAFDwsgBw8JAAoPBQALDwjAAQgOHw0JH94fCA0v",
        "DQOwDA8OLQ4PCgAKBkAKDw4PCAADDw4B8AIJDwhQAh8BUAoPCPACDg8BEAxfDAAHDwmADg8CwA4PAQACXwwABw8IcAYPCvACDA8GUA6/DOAODxAI",
        "DwYQAgkfDgUKDwUQBg8JAAINDw0CoAMJAAEPDiALrw4wDA8F0AIBcAYPDgHQAQLwAgMfCyAHDwsgCA8HMAwPBtADDwsQBA8IEAYPCAAKDwggBQ8J",
        "8AYIDwpgBQ8MQAUPC/AFCw8HQAYPCpADDw3wAQMPDEAFDwswCw8CCg8FCA8L8AABBw7/BwsE0AtvCgYfCwEgAQ0fBQAJDwfwAwkPCFABFQFQCg8I",
        "8AINDwIQDA8DIBEABw8JgA0KAcANDwIAAg8NIAECAAgPCHAGDwrwAggPClAODwSAEeAODxAITxIKHw0PBxAGDwkDDg8MAbAMDwkBDw4gCw8BEAYP",
        "BiAPDTAMDwXwCQsPCfASCB8HIAcPCyAGDwkwDA8G0AIPCxAEDwgQBg8IAAIfLQ4PDi0eBvAACA8KYAUPDEAHDwnwBQsPB0AGDwqQAw8N8AEDDwwQ",
        "ARAFDwswAg8ZDwoPDQHwAwcfDgSwBQ4fCwTwAAsPBSAFDwoABg4PDgMgAg4PAwAeAfADCQ8I8AAKDwnwAg0PAxAMDwNQBw8JgALgDQ8DAAIPDVAI",
        "Dw59Dg8L8AIGDw1QDg8E8AoODxAIDw4NHgIQBQ4fCRAGDw0ODwoBwAYfBg8OIAsPARAGDwYgDw0wDA8F8AkDHwPwEAUvDCAHDwsgBA8MMAwPBtAC",
        "Dw4bDA8NGw0PCBAKvwbwAAgPCjABEAUPDAABAgEACQ8I8AULDwdABt8O8AEDDwwAAU8MQAgPCh8OAvAFAw0fBpAIHw4F8AIKDwUgBQ8KEAEKHwUg",
        "HwAFDwnwAAoMBwIK/wQJ8AIdAxAMDwNQBw8J8AkJCAIAAg8NUAm/DPACAx8CQA4PBPAKHwEACA8GYAILDwkQBi8H8AAFLw4gCw8BEAYPBiAPDTAM",
        "DwXwAAQcaw4PDZsMDQPwAgMODwofARAHDwsgAw8NMAwPBtACrwgQBg8JEAUPCTAR8AAIDwogAo8EAAsPBvAFCw8HQAYsixwN8AEDDwwAAR4dDgxA",
        "AR4fBPAHAQkfCGABCx8KAfADCg8FIAUPCjAGHwYAAx8GCg8E4AMOLw4PDOssCfAHDA8DUAcPCfANAg8NUBGQEfACAQ0JAkAODwTwCQEeAgAIDwZw",
        "BA8KEAYPDgPwAgYfDiALDwoZCw8MKQ8NMAwPBfAABP8IAvABAQ0PCgAODwUQBw8LIAMPDjAMDwbQAg8MEAQPCBAGDwgQAQ8OEAYPCvAGCA8KIAIP",
        "Dk0ODwQADA8F8AULDwfwEhEQAw8N0AgfB/AKBx8KQAEMDw4G8AUKDwYgBQ8KQAUfBQg/DvACAwYLHwwEgAEXMAEHGQTAAVAMDwMwAQAHDwnwBwJA",
        "Ag8NQAEMBvAXDg8E8A4IDwZwBA8LEAYPCfAECA8OARALrw0wDA8F8AADDw1ADA8CMAYPCEAODwLwAAEMDwwBAAsPCBAHDwsgAw8OMAwPBtACDwwQ",
        "BA8IEAYPCCANCwEABw8L8AESIQkPCjABkA0PBPAFCw8HEAIB8AERApAITw1wBh0sDR8NPA0M8AUHHwkgAQwPDgPwBgkPBiAFDwpQBQ8eDwUODwzw",
        "BQIJHwlwAQ8OMAU/AbAPXh9ODwEHDwlwEcAMDw49Hy0ODwofCjAOHw4KAvACAYAODwRwAfAFCA8GQBEABA8LEAYPCQAE8AMMDwoQCw8BEAYPBiAP",
        "DTAMDwXwAAMPDUAMDwIwBg8IQA4PAuABDA8NARAHDwsQBw8LIAMPDjAMDwbQAg8MEAQPCBAGDwgAA0AGCwnwAQdfCuAODwPwAAVfCBAL/wQLkAhP",
        "DnAG3wzwBgYfCBALDw0C8AcJDwYgBQ8KAAQDMAUfCgACDQ8K8AYDDQ8IYAEPDTADAgEKDwWw7wEIrwXACw0OrwIIHwsQA08NAfABDR9uH24vAfAA",
        "AgEQCA8GAAEgBQ4FAw8LEAYPCQYPCPACAh8EAAsPARAGDwYgDw0DDh0fDg0OC8ADDw1ADA8CMAYPCEAODwLgCw8OAyAEDw0QBw8LIAMPDjAMDwbA",
        "AQMPDBAEDwgQBg8IAw8KAfAHB18M4B8C8AAFXwkQCg0cSwwPDlscDQqQESABAnARQAoPBTABAvAHBh8HCQ8NAvAICQ8OLQ4PCgIODwgBIA0PAxAB",
        "DA8L8AARMAINDwVQAQ8NYAYPCLACAUAfASABAgAJHm0fBPADBA8LYAQfBwABAgEAAw4PBPABDP8F8AGPBBAJDwYDDwsQBg8JAx8D8AIIDw0ACw8B",
        "EAYPBiAPDQN/C8ADDw1ADA8CMAYPCEAODwLgCg4DMAIfEAcPCyADHzAMDwawAgwLDw4cDQ8OHA0PCAkfDQIQBC8OCwLAETAR0AEfAfAAAQIBEAES",
        "oAEPDfARAjACCwQACg8FAQkL8AAFDQRwCS8OA4AHDAHACW8KAgsfDQMABw8LMAEMDwvgCv8LCvADHwHwAA0PBPADBA8LcAYfAUAKDwfwAQsPBvAA",
        "Ax/wAQ4PTA4PBBAODwIDDwsQBg8JAAgPC9ACIAEOBwENrw4AAVARwAMPDUAMDwIwBg8IQA4PAvAAAlAfAgAHDwsgAx8wDA8GsAXPCQAFDQ8NAQAH",
        "DAsNHwrwCAIBgAEfQBHwDQEPDfAQAQ8JIAYPCgAKDwUADg8D0AIOHwkBUAEMHwaABx8IwAkPByAFDwoQAwwPDggPDgJAAQ0PCtADHwk4Cw8NSAkP",
        "DngJCPADHwHwAA0PBPADBA8LgAsPB0AHDwnwAQsPBvAAAx/wAQ0PATAKDwQABA8MAAMPCxAGDwkAAQ4PBMAMCSARDA8NOQwPDCkK8AcEDw5LDg8M",
        "Ow0PDUsfAvAHDg8EAAcPCyADHzAMDwbABg8OAiAGDwsQERACDQ8LQAMPDvAHAv8EBvAGAQxbDw5bDAjwCAcPDSALDwYACg8FAAgPCeAEDR8NAlAC",
        "Dg8JcAcfCtAJDwcgBQ8KMAgvBWADDg8I0AwPBDACDw1AAQ8N8A0fAfAADQ8E8AMEDwuABg8MQAYPCvABCw8G8AADH/ABDQ8BMAoPAwAKDwcAAw8L",
        "EAYPCRAHDwuwBR8KMAYfBCACHgLwCgT/CAPwBwwPBgAHDwsgBB8BIAwPBtAJDwowDA8EUAEODwVADQ8D8AMBAgAC/wQG8AYB/wAJ8AMCMA0PBRAB",
        "HwEACg8FAAEfAfAACB8OBFAFBnAJHwngCQ8HIAUPCkAEDg8HcAYMA9AIDwxIDg9YDw5oCeACATAfASARoA0PBNACASAEDwsgETABHwEwBQ8L8AEL",
        "DwbwAAMf8AENDwEwCg8DAh8BAAMPCxAGDwkQAQ4PA7AFHwkwBg8OAiAFDwvwCiFADA8CMAYPCEAh0AIBYAsPBwAHDwsgAhYBIAwPBuANDwQgBA8M",
        "YAYPDEAKDwXwAwoNAQACAYADDw4wAhHwAgsFIAFAAQ8NUBHwAgUOBRAGDw0gBg8LEAoPBRAKDwbwAQQOHwXQCh8H8AAJDwcgBQ8KUAMODwbwCAT/",
        "CA3gDL8IoA0PBNC/CUANDwQwBA8M8AELDwbwAAMf8AENDwEwCg8DCA8KEAMPCxAGDwkgCQ8JwAQfBjAIDwwwCw8G8BEMDwIwBg8I8AYLnwkABw8L",
        "kAwPBuAEDw0wDA8FYA4PAzAIDwfwAgkfBrADDw4gAQ0H8AIKDw4CcAEPDfAJAg4PCwABDQ8GIA0PBRAKDwUQBQ8L8AICDB8EoAELHwXwAQkPByAF",
        "DwpgBB8D8AgBUAgPBjABDw1AAg8N4AwOPR89DgigDQ8E0A4NLA0PDhwdCUALDwUwAw8N8AELDwbwAAMf8AENDwEwCg8DCQ8DEAMPCxAGDwkgAw8O",
        "0AUfBDALDw0sDQ8OAhAePQ4PBvAFDA8CMAYPCPAGC58LAAcPC5AMDwbwAAsPPA0PDQFQCw8GMAcPCfABCR8IwAMPDSAIDwzwAQkfCQAGDGsPDnsM",
        "4AEMDw0BAAgPDCAFDw0gCg8FEAEfAfACAQ0PDgKAAQwPDgTwAgkPByAFDwoAAgFABw8NYAECwAIBYAcPBzABDw1AAg8N8AUfAVADAXANDwTwAwQP",
        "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",
        "Aw8MUAcOCfAABw8GEAMPCyAKDwcAAw8MgAcPCfAEAgYLDwQABg8LkAgPCfATBg8M8AAGnw0LCggGBQMBIAMf8AYFDwzwAA0PBPAABw8KQB+ABA8N",
        "8AUODwIwDg8AAR8gBw8HcAgPCPAABA8OYAgPCYAIDwrwBQgfBjAFHwwC8AQBUAEfATAKDwxACw8NAfAABg8OXB8RDg8DgA4PAsAFDwwQDA8FEA0P",
        "EAIPCTACDi8CEAwP8AEODwIDCA0fBEACHwHwBQgMewwPDmsMCwwJ0AcPDgEAAw8LIAYPCgADDwyABw8J8AcRAAYPC5AIDwnwEwQPDvAAAgMEBQYI",
        "Cs8NGx8FAwHwAwX/BATwAAQPDUAfgAQPDfAFDA8EMA4PEA0PAxAHDwdwBggC8AAEDw5gCA8JgAYPDPAGBx8CEAMODwsB8AUJDQMwAR8BMAENDwUg",
        "BA8OAvABBZ8BAAkPCIAODwLQDQ8BAAgPCBANDxACDwlABx8KIAoD8AEODwIQAw8NUAIfAfAFCP8GCuALDwgAAw8LIAMPDAADzwnwCgYPC5AIDwnw",
        "BQMEswUfAfAFAh8BAgMFBwkKDA6vDgzwAAUf/AAfBPAAAR9AH4AEDw3wBQkPBjAODxALDwUQBw8HEAgcCgLwBAQPDjABEAgPCYAFDAXwAAYCQAsP",
        "ChALDwsQAvADAg4fCCABHwFABQ8NIA0PBfACBQ8LUB8BAAUPDIAODwLQCA8FAAUPCxAMDxACDwkQASAODwXwBg4PAhAKDwVQAh8B8AUIDwhgAw8M",
        "cAcPCeACDg8BAw8LMB8ABCwbHzscCdACoAYPC5AIDwnwBQP/AALwBQIfAYACBAUJHwwOLwzwAAUPDPAADQ8E8AEODwIwHwABAgFABA8NUAECAbAI",
        "DwcwDg8QCQ8HEAcPBxAOLwzgAjAEDw4gBQ8LBAgPCYAB8AELDwwBMAEODwMEDw4CAAgPCvADAQcODwwBAAIfYAwPBQAGDwzwAwUPC1AfAQACzwLQ",
        "BQ8HAAMPDRAMfwsQAh8K8AYODwIAAw8MYAIfAfAFBw8IYAMPDHAHDwnwAAgPBwIPCxAIAQ0PAlAe8AUMDgsIBgNQBg8LkAgPCcARYAwPDr0OBPAF",
        "Ah8BsAMfEAECFfAABQ8M8AANDwTwAQ0PAzAfAAr/AgewBg8JMA4PEAcPCBAHDwcQAwECDg8CwAIOCSAEDw4gCy8ODwnwCwIODwpACA8JCg8GEAQf",
        "CPAEAgsPDQIDH2AGDwkACw8F8AMFDwtQHwEQDg8NfB8C0AQPCQABHxAMD1gPCxAGLwLwBQ4PAgADCgRgAh8B8AUIDwhgAw8McAcPCfAAAQ4NAg8L",
        "AAQPDAsPA1Ae8AQBbwwKBwIABx+uDwnABw8KA0AGDw3wEwIfAbADH/AGBR/8AB8E8AELDwQwHwAK/wIHsAUPCjAODxAGDwkQBw8HQAoPBMAJHwsB",
        "AAMPDjADCS8NA/ALBB8FMAIPDg8OMAUfBPAFCQ8NBQ8OYAEPDgEPDPAEBQ8LUB8BEAwPBHAODwKwCRwPDhsfAQAMD1AOCxAKDwsPCfAFDg8CoAIf",
        "AfAFCA8NawwPDnsNDwrwAQgPBQ8LAA0PBQkPBAAcKx9LDATQBQ4PCgkLDi8IAAffCrABDi8MBSABDg8F8BICHwGwAx/wBgX/BATwAQoPDj0fgAQP",
        "DfAFBA8OPR8QBQ8KEAcPB0AIDwbQBx8MAQMPDlABCy8JAfAKCA8NQAwfCEAIDw0B8AUHLwtwDA8JDwfwBAUPC1AfARALDwZwDg8CsAp/AwAMD1AO",
        "CxAODwIPDuABDj0fPQ4HUAIfAfAFCf8GCvABAg8JDwoIDwoACA8GAA6/BOAEDw4CEAIFCQcAEcABwAEHDS8MBQABCg8L8BICHwGwAx/wBgUPDPAA",
        "DQ8E8AEKf4AEDw3wBQN/EAQPCxAHDwdABw8H4AQODwsDDw5gCA8NHw4H8AoNDwcwCB8DUA0PCPAGCB8JcAgvA/AEBQ8LUB8BEAoPB3AODwKwEUAL",
        "DwMADH8LAAIPDQALDwXgvwdQAh8B8AIaBQIBcAQPDIAR8AILDQ8NDw0BAAcPBwABMB4wCQ8E8AAHDwzwFwQKLw4/3g8G8AIC/wLwBgUPDPAADQ8E",
        "8AEJDwcwH4AEDw3wBQMPDDAODxAEDwsQBw8HQAYPCPAAAg0PCw8OYAgPCQIKHwwD8AgGDQcwBh8BUAUJAvAHDA8GcAYfDvAFBZ8BEAkPCHAODwLw",
        "AwsPBAAMDxgJDwwYBwAFDwoABQ8K4B8gDg8CEAcPBlACHwHwAQMvDgoEYAUPDfANBi8OAxAGDwhQHjAJDwTwAQsPCfAYAggO/wQG8AICH94f8AYF",
        "DwzwAA0PBfABCA8IMB+ABA8N8AUCDw0wDg8QAw8MEAgPB0AGDwnwAQIOHw5gCA8JEAQNHwkB8AABFgGABR+QARYBsAEKAyABHwIAAgFABB8KQAEC",
        "A8AFDw5bHwEQCL8C8AMKDwUADA8QAg8JMAcPBwABDw7gDg8gDg8CEAcPBlACHwHwAQIGCQ0vDQcBMAIFBPANAS8EIAUPCVAeMAkPBBHgAg4PBTAB",
        "AgHAAQLwBAYNHwsCwAIB8AICHwGwAx/wBgUf/QAfBfABCA8IMB+ABA8NYAHAAg8NMA4PEAMPDBAIjwrwAgUfDmAIDwkgAQkfDQPgAR8BgAQPDpAC",
        "HwGwCx8KAgAGDw0Q/wMBsAUPC1AfARAIDw58HwLQCDwODwUADA8QAg8JMAkPBRAMDwTQDg8gDg8CEAcPBlACHwHwBQIHDB8OCQcJWgkIBwPwBAIg",
        "Cw8LEBEE/wIL8AAFDw4CIAP/AAzwBgcOHwfwEAIfAbADH/AGBv8EBvABCA8JMB8QDG4fXg8JwAIPDjAODxACDw0QB4wJ8AMIHwNQCA8JQAUOHwbg",
        "HwGABQ8OkAIfwAIIDg8OBwwPBhAPHTwNHw1MHQ8BsAUPC1AfARAHDwlwDg8C0AlfBQAMDxACDwkQAgALDwMQCA8I0A4PIA4PAhAHDwZQAh8B8AgC",
        "CA7PCTACwAKfCwQPDlsfOw4PHAqgFAEgCg8LIAMfTh9eDwzwBwEJHw0D8A4CHwGwAx/wBhHwAhHwAQcPCTAfEAz/AAnAAQ8OMA4PEAIPDfARCg8M",
        "UAgPCVACDR8D0B8BgAIWkAIf4AEJLw4BkB8CQAHgBQ8LUB8BEAcPCXAODwLQCA8FEAkPBQAMjwAMDwEQBg8M0A4PIA4PAhAHDwZQAh8B8AMBCwcw",
        "BT8JARARAgYfAhABDQqwAg49Hy0LAw8LUB4wCQ8EwAwvDRwfBiABQAIPDWABsAKwAwwfB6AC8AECHwGwAx/wDBYD8A4HDwkwHxADAUAEDw1QEsAB",
        "Dw4wDg8QAg8N8BEBDg8HQAkPCWABDAXgHwHwBgIf8AEEHw4EkB8CMAkNAdAFDwtQHwEQBw8JcA4PAtAIDwUQCQ8FAAl6CwANDwEQAgcB0A4PIA4P",
        "AhAHDwZQAh8B8AMFHwUgBQ8KBQ0PDgdACQ8GEAkPDQHwAAMPCzADDwxQHjAJDwTADB8MDQ4vDgJwAg8N8AQvvi+OL/ABAh8BsAMf8AIMCggFAkAO",
        "DwUwAwkLXAsIAtAHDwkwH4AEDw3wBQEfPR8QAg8N8BIGDw4BMAkPCvAJ/wzwAQgPDh8GgB8CIAkfBdAFDwtQHwEQBw8JcA4PAtAIDwUQCQ8FsA4P",
        "8AQODyAODwIQBw8GUAIfAfAEBQ8OAhAFDwoQBg4PDAMgBg4FAAYfA9ABBgEDDwsABQIAAw8MAAIBIB4wCQ8E0AwPBCABCw8LcAIPDfAE/w7wAQL/",
        "AvABAk8OCwgFAQ0PBCACrw4CwAd/MAELBhAEDw0QAwkC8AABfwAJBR/NDg8G8AMNDwcwCw8L8AgB/wwB4AYfAwcfB3AfAwABCx8F4AafARAHvwPQ",
        "CA8FEAkPBbAPDkABA8AODyAODwIQBw8GUAIfAfAFBw8LEAUPCiABCh8HEBEABB8F4AQPCAMPCwQPBwACDwwAC78E0AMPDDACHwZgAg8N8AQCAZAH",
        "DwkQAQofBVABAvABAh/eH/ABAQUGBwoMbwQgBQ8OBAEwAQMMDwjABg8OPB8wBg8NEAQPDRAKDwvwAAEPDjAODwf/AwbwAwYEQAECERLwBgHwCgLg",
        "CB8GEAYfBVABHwMBDQ8OBPAABg18DQIQCA6dDgTQCQ8FEAr/BwGwDg8gDg8CEAcPBlACHwHwAgIFBAAMDwUABQ8KMAIFDg8KARAEDg8HAwYEwAgP",
        "BQMPCwAODAACDwwACQsqH0oLBOAKDwUwFwECUAIPDWAR8AcHDwkwBx8G8AgCHwGwAx/wCAMGCQ0fBCAGDwtwBQ8LwAYPCTAfMAsPBhAEDw0QAQ4P",
        "BuABDw4wDg8BCw8OAkADDw4CMAECAfADCA4KYAUPDvANAgMCYAES8AcFDgcwCQhgARkDAAgMAvArCQ8GEAkcqwwfKw0cDgGwHy0fLQ4PB1ACHwHw",
        "AgYPCwAEDwwABQ8KIAoOAwIMDw0DAAwPBwAIDwjACw8BAw8LAAkPEg8NUA8O8AYDDw1gL04fTi8E8AcHDwlABR8I8AcCHwGwAx/wDA0PBCAGDwtw",
        "Aw8NwAYPCTAfIAMPDgEQBA8NIAUPDgHQAR8wDg8QCw8MAUAIDwvwCggPCmAEDw3wDQkPCWAFDw3wCAIwAhZgAhTwDQQbYAQb8AYEBgPwAAIPDRAC",
        "DQrQAb8IUAIfAfACBQ8LEAgCAAYPCwABCw8MAhAKDw4EAQUQCA8IsAEPDAADDwsABQ8GAg8NUBfwBwwPBlD/AgTQIVAHDwlAAQYfCPAGAh8BsAMf",
        "8AwNDwQgBg8LcAEH0AYPCTAfIAsPCSAEDw0wCw8H4B8wDg8gCg8KUA0PBfABAgFQBw8KYAQPDWABAvAECA8JYAQPDPANAw8OYAYPC/ANBA8OYAQP",
        "DvANAhiAAg8OAAUODwXgESAODwIgMTACHwEwEbAFDwtABAgGAg4PCQEwGQEwCA8HsAUPCAADDwsAAg8KAx/tDgPQBg8NUAIBQAIPDVABAgHQB/8B",
        "CgQfCPAFAh8BsAMf8AIRcA0PBCAGHw4LBwPwBAYPCTAfEAQPDgIgBA8NMAMPDgHAAR8wDg8gAQ4PBUAFDw0B8AD/DrACAVAIDwlgBA8MYAECsAIB",
        "UAMPDmAFDwtgAQKwAgFQBA8NYAMPDWABAvAEAw8OYAUPDhcBHQPwBQ4PAkAG3w2wBQ8LgAUEwAgPCLAKDwMAAw8LEA4NA/8CA+AODwSwAg8N8AcH",
        "Dw5dDg8OPQ4PCgAFHwfgIRACHwGwAx8gARKwCq8EIAYPHi8OCgUB8AAGDwkwHxAMDwgwBA8NQAsPCMABHzAODzAFDw5cHwfwAP8OoAP/DQ6w/w0O",
        "sP8OsAIBUAIPDWAEDwwgASABAvACDg8CQAbfDbAG/wwIsAkNEAMPDBALChFQAh8DQAECAeAJDwuwAg8N8AcBcAcPCVABEAcfBdAJ/wwLsAoODWwf",
        "BCAGDwsAAwcLDh8OCQPQBg8JMB8BBA8OATAEDw1ABQ8OAbABHzAODwEwCo8G8AACYAcPCmADDw1wAqADDx5NDg8ObQ4fTR4PDrAfbh9+H24PDrAe",
        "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",
        "HwRgAQ0fA/ABAa8FAAUPDSADDw0wBw8M0AwOBTAIHwRQAQsfCgEQARoB8DABHwUwAw4PDggB8AYEDwvwAAQPC/AACA1sHw1MDR98DQrwAh8BQAct",
        "bC0I8AAEH14fnh8G8AcCAwUGDg8cDo8ODAsIwA4PPA4PBUAHDwkwAR/wBAYPCWABHwFgCw8H8AIHDwpgAh8gBA8NMAoPCfAFCA8KIAcPCfAIBg8N",
        "AwUEMAoPDgJQCw8ODw4C8AABDj0ODw4dDgUAAR8BEAMPDSABDg8E0A0PBUAJDw4BQA0PDgUwAh8BsA4N/AkdC7AEDQJAAQgDASABIBcBBAkC8AUF",
        "/wQL8AgIDwtgCw8J8AUGBSABHwIFAaAD8AcBYAsPCfAWAR8BIAIDBQYICQsMDh8KwA4PASAJDwVABg8IQA8O8AQCDw1wHwJgCQ8J8AICDw4BYA4P",
        "AxAEDw0gAg8OAcACAVABDg8DEAcPCfAIAw0PDgQwCQ8ODwxABg8NAQkPDQHwBQsPBlAODwMQAw8NIAcPCuAMDwVQCgYBQAMJAUACH8D/DQugAQ0P",
        "DAEwBg8LEAEJDQFACg8G8AEDCgEABAv6AwnwAAIIQAUPDgNgAQ0PBgADBwHgBR8DEAEUAg8OAQABCQdAAg8M8A4EDw4B8AsMCgcFBAMBIAQPDcAB",
        "AwTADg8BIAkPBUAGDwhADw7wBQ4PcB8EYAcPC/ADDA8EYAsPBRAEDw0gCg8H0A6fCxAHDwnwCQEKHwQAAwwPDAIMDwcgAQ4PAxAKDwzwBQsPBlAM",
        "DwUQAw8NEAEeAuALDwXwBgIfwAIBUAIfAlAHDwxgAQKwAg0PCjAMDwMgCw8JMAMPDPABAQ4PC1ALCQEAAQkHUAUKA/AAAQ0PCjAHDAYOCgABCgsg",
        "BQ4JAQ0PBvAACg8OATAGDwoQBR8DMAgPCPAPDQ8G8At/Dh0PDQcGBQQCAfAHDg8BIAkPBQo9Dg8OTR89DgjgDA8CYBsFYAUPDfADCA8IYAkPBxAE",
        "Dw0QAw8N4C5dHgUQCA8K8AsJDw4DBw8HEAIPDgIQCA8JMAwPCvAECw8GUAoPCBADDw0QCA8H8AALDwXwBgIf8AUHDwxgAQ4PBPAFAg4PBhAFDwow",
        "AQ0PBSALDwTwAgMODwowBQ8LEAQODwUwAQ0PA/ABAw0PCUALDwYAAg0PCUAJDwrwAgsPCjAMDwMgCA8NIAEeAvAPCA8L8AsXGAoLDA0Orw0MCwoI",
        "BwTgDg8BIAkPBQv/AwjgCg8F8AEDH/ADBQ8LYAcNBhAEDw0QBw8E8AUFA1AJHw4MCQYDAfAGCQ8OETAIDwoAAQ4PAjACDg8G8AMLDwZQFQEQAw8N",
        "EAEI8AEM/wvwBQwPBnAIDwrwBgUfHQ4PDi0OCQQfLR9dDgSwAg4PBxABHgIgBB8EIAkPB/ADAg4PBiAIDwgQAQMODwUgBQ8MASABAsABDg8GEAQP",
        "CyARDA8HEAgPCEABArACAaADHwKgAQLwBgELDwkFBwgJCgsNDk8H4A4PASAJDwUBMAYPCEAPDjARoAIBEAkPByACAAGgAR8C0AEgAw8OsAQPDSAC",
        "8AUBDg8EQAcMDl8LBQHwBAsPC0ABDg8EBw8JUAUfA9ALCQYDCw8GoAMPDfAFDB+eH54vAdARIAMPDgFwAx8CIBHwAQqfCQAJzwTABR8cDQ8OLA0J",
        "Bg8OLB88HQ4BwAOvFd8CwASvCAPPDbAO/wwO8AcMDwVgAwIBAwUIBOAODz0ODwVABg8IQA8O8AACrwEJD64fBNBOHz4PBFAEDw3wCQgPDIABAwYK",
        "Di8OCQTwAgEOjwgNrwrAB18JAZAEDw7wBQGgAw8OAqAB4Ar/CAfwAQIfA1ABAgACHwFwAQIB0AmfCgALzwHQCB9cDQ4FAAoPDowNDgLQCg8ObA0I",
        "AAoPDowNDLAO/wwO8AcODwMwAQULDwzwBH8GQAYPCEAf8AACDx5NHg8BCd8H0A6vBFAEDw7wCAMfA9ADBw0vDAHwAQUfDEsKBg8NiwwB0AMFCAs/",
        "CgNwBA8O8BELDwjwDAkNHGsMHw1rHA0G8AIKDwqQCw8H8AkBDg8FUAECAAIfAnABAuABDQ8FgAQfAfAJAh8CgAQPDgHwBgMB8AoBA/AGAR8DIAsv",
        "DAbwEgcPCTABHwHwDCOCIwLQAgGAAgFQBR/wBwENDwjwAgQMDwbwAwsPCVAKDwbwDQEECi8FYAUf8BAGDw0B8BcHDw0B8A0EHwKABg8N8AoIDwyQ",
        "Cg8J8AoHDw2QDA8I8AoLDwmQDQ8G8DoCCwwDIAYLBwPwFAMGBDABFgHwPQQaAfAGAQsM8AUE8AQFDw4BUAIB8BABCQpwBBgB8A8LDwTwFwQfBPAP",
        "DAkCgAEKBvAKAg8MAoAEDwvwCgENCQGABg4I8AoFDgmQBw0H8N0B8BsD8EkD8BkW8DoCsALw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8LMB8AMB8DED8EIEBQLwYgYD8AcBBQjAAgkBYAYJBUACCgNQBgTAAgHQARIB8AYDAXAECAHgCAXA",
        "BQJgFgJABQRgAwfQBDAECAUB8AADBwbQB/AAAh8I8AQCCAsdCwMAAg0BwAIwDAPwBQQMC8AECwrwBwUPDgkD8BICBvAbDA8GkAYdDg0JwAEC8BkB",
        "DQsFwAMeBPAEAy8KBQHwAAIHDC8FoAEODwtgCA8KQAcPDkABDg8GoAEMCcACPw4G8AMCDQtgAg0fCQKwCQ8OAqAIDw0CUAsPBkANDwVQCw8KsAgP",
        "CgEQDC8MCAOAAwcLLw4BsAoPCOABHwbwBAZPDgEMDwjACg0EAAQPDQGQAwsNDg8NBiADDw7ABQ8M8AYBDT8MBfAPBA0PCWACFCABCw4fDQfwBgsP",
        "BZAKTwagAw0LsBcDEAENHh8ODAbgCi8NBKABHwPwBAcMPw4HAbADCk8NB7AFHwdQCQ8IQAsPCEAIDw4BoAUfBGAHBiAFX2AJApAHHwhQAQYMHw4H",
        "gAELHwewAw4PDAFADA8EMAIfAUAFHwSwCR8MEQUICg4vDQcBIAEGDD8OCwkDoAEMHwTgHwbwBAYIBAECDQ8WDw4BQAoMCAQgDg8DAAwPDKAGXwMQ",
        "Ax/NDg8L8AgDBw0vDATwDQIKHwsBQAUPDiAGHw0OHwTwBQsPBZATEQkPCaAIHwWgDg8FEAR/AtABBgsvCJABHwPwBwQJDh8NBIABCS8NCQQB4Acf",
        "AkAKDwcwAR8DMAIODwbACg8NUAYfBRASAQACHwFABg8OAZAKHwNwAwsfCwFQAgwPDgTQAw4PCUANDwIwBg8LQAEODwnQBQ4PDAEwAgcNHw4IBAov",
        "DgkFAvAAAQ4PDeAfBfAJBw8KAA4PBzABPw4JBg8OAAIfBKAFBgIAAQsPCRAC/wEL8AsECi8LA/ANBx8JQAMPDSAHDwkQBw8I8AULDwXQBg8KsA0P",
        "DKANDwQQAgQDEQACDg8F8AEDCx8KgAEfAvAKBg4fCGADDh8MBfAECw8KQAwPBTAGDwxACg8M0AEODwZQCh8DUA4PATABDg8IsAwPC5AGDg8NAjAF",
        "Dg8MAvAABB8EIAEfQAsPB0AKDw0B4AMODwtgAwk/DgkE8AUFHwXQHwXwCQQPDQAHDwxACg8NDD8JAAgPDPABBQ8MEAIPDkAGDwlABQ8LsAMNBwHA",
        "AgkvB/AEA3AHHwQwAw8NIAcPCBADDwuQEYALDwUQBgNgBwgBBg8KsAQfA5ANDwSADA8F8AMHHweAHwLwCwEJHwpABR8OBfAGAx8DMA4PAjAMDwYw",
        "BB8D4AYPDTAGAQAKDw0BQA4PATAJDw3AAx8EMBIwAgwPDQEQCR8JAfACCA8MIAMPDDACHwEwBw8OA/ABAw4PCVACCz8MAvAHCw8N0B8F8AkCHwAB",
        "HwEwBQ8LAAIHDg8EAA0PBvABAh8QAg8OQAYPCUAFDwuwCC8KBMADDB8LAfABAQ4MBGAKDw0wAw8NIAcPCBACDwyQBQ4IAmALDwUAAx8OCwgFAQAB",
        "HgEGDwrADQ8JkA0PBIAMDwXwBAgfAXAfAvANBh8IIAQfDAHwCAoPCiABDw4wAw8NMAENDwjwAQ4PBBACDw4RDA8JQA4PASAEHwTQCQ8LMAoOAzAB",
        "DA8LAAQPDgXwBAEODwMQBAwIMAQNCjAEHwXwAwQfBTAGDg8MBAMMDw4E8AYEHwPAHwXwCh8BAAwPBDAEDwsQAg8OAAMfAfACHwEAAg8OQAYPCUAF",
        "DwuwBAkNLwwGwAYfDgTwAAQvDAVAAQ4PAyADDw0gBw8IEAEPDZAJLwwGATALDwUABG8NCw8HAAYPCsAIDw2QDQ8EgAwPBfAFDQ8HcB8C8AcBUAUf",
        "BAABDg8K8AoDDw4BEAIMCzAHDwcwCQ8M8AIIDwoQCQ8LEAMfAzAODwEQAQ4PCOABHwMQBA8OERIQAg4PBAAGAgABEvACBALwAgcG8AUHDw0BAAEK",
        "Dw4GMAcfBvAGDQ8HwB8F8AoODwIACQ8HMAQPCxAHDwgABw8K8AMODwMAAg8OQAYPCUAFDwvgAwovDQYgAnADDR8G8AAECQ4fDQUwCQ8IIAMPDSAH",
        "DwggBgGQBAgMLw4IAhALDwUQBg8IAgUIDB8OAQAGDwrAAx8CgA0PBIAMDwXwBQgPDHAfAvAGAw0IUAgPDAAJDwwQAfAJBwGgETACCAPwAgMfAAIf",
        "AiAIDwswDg8BEAoPDPABCg8IEA0PBgAFHyAIDwowBB8B8AgCB+AC8AMMDwgCDA8MAlAFDg8F8AUJDwzAHwXwBAJADQ8DAAYPCjAFDwsQDQ8CAAsP",
        "BvADDg8DAAIPDkAGDwlABQ8L8AAFDw0LHwwABg8KBGABCx8G8AEBCC8LAhADDw0gAw8NIAcPCPACAgg/CgILDwUgDQ4BIAkPBhAGDwrQDg8GgA0P",
        "BIAMDwXwBQQPDnAfAlACA9AHHwdAAQ4PBB4CAAEMCwHwBxHwAhHwAwwPBAsPCDABHgIgDg8BAAIeAvABBA8NAAkPCxAEDw4gAw8OMAIf8AALDB0L",
        "AxABDQ8LAaABDA8I8AIDHw0PCgFwBB8F8AQFH8AfBfADAw4GMA0PAwAEDwwwBQ8LAAMPDBAODwPwAw0PBAACDw5ABg8JQAUPC/AABQ8LAAMKDAEM",
        "LwsDYAofBfABAh8OHwgQHwIQAw8NIAcPCPADAR8KHwULDwUgBw8GEAMPDCAGDwrQDA8IgA0PBIAMDwWwAQ8MCQYCIAIfcB8CEAIHCg4PDuAGHwVA",
        "Bw8ODwkQAw0PDQLwBgv/BAzwAwcPDA8NAUADQA4PARABA/ADDg8HDw4BEAMPDTAODwEgAg8O4AJPDSAHHwwBkAgvAfACCi+rDh8D8AMBHwOwHwXw",
        "AwofBSANDwMAAg8OMAUPCxABAwACDw7QBwkwDQ8EAAIPDkAGDwlABQ8L8AAFDwsgARAECi8KAlAKHwXwAAIPDgEIDwwQDA8EEAMPDSAHDwjwAwEP",
        "DgACCAQLDwUgAg8MEAYNAiAGDwrQCQ8KgA0PBIAMDwWwCE8NCAMBHwFQAR8FCAxPDgXgCA8OAjACLwIgAQwPDgLwBQv/BAvwAwQvBLAODwHwBwov",
        "BCADDw0wDA8CIAEPDuABAwEAAh8BIAMODwtAAgsQAQ4PCQ8F8AID/wAMAfAEDg8FsB8G8AQJHwQQDQ8DEB8BIAUPC0AFDwvAAh8LARAMDwQAAv8B",
        "C/AABQ8LcAIKHw4GUAsfBOACDw4QAggQCg8FEAMPDSAHDwjwAwEPDjALDwUwDA8CYAYPCtAIDwuADQ8EgAwPBbABAwYIDA4vDR8CUAFfCwcEAvAC",
        "Cw8KQA0PDVALDw0B8AQKDwjwAAcPC/ADAR8IMBFgDg8BQBHwAAYfBzADDw0wCw8EIAEPDvAEDg8BMAMODwcgAQ0PCAAFDwoCDwjwAwwPBLAR8AUM",
        "/wAG8AUJDw4BAA0PAhAODwIgBQ8LQAgPCdAFDg8NAQAMDwQAAh9MDQ8OTA0PC/AABQ8LkAMMHwsBMAEODwfgAg8OUAoPBhADDw0gBw8I8AMBDw4w",
        "Cw8MOw0PDGsMDwrQBv8JBfACBAkOLwkBMAQNHw4JBPAHAh8DMAsPC1ABDQ8M8AQKDwjwAAcPC/AEDg8BMAofXh9OHwnwAAQPDUADDw0wCw8EIAEP",
        "DvAEDg8BQAQfAwABDA8NAQAJDwYADwvwAwcPCfATCv8AB/AGCg8KAA0PAhAMDwMgBQ8LQAoPB+ACDQ8MAQwPAwACDw5ABg8JQAUPC/AABQ8LsAgf",
        "DAIwBQTwAAIPDlAJDwcQAw8NIAcPCfADAQ8OMAz/AgvQBf8JBfAFAwsfDgYAAQkfDAXwCxkDMAoPCWADDQPwBAoPCPAABw8L4AEGAxANDwIwDv8B",
        "CcABEAIPDkADDw0wCg8EIAEPDvAEDg8BUAgPCwEMDw0BEAwPBAAMDfADAg8N8BMJDwrAEfAHDA8FDg8CEAsPBSAFDwtADA8F8AABDA8KDQ8DAAIP",
        "DkAGDwlABQ8L8AAFDwtABgFQBA4PDgPwBQIPDlAJDwcQAw8NIAcPCfADAQ8OMAFgDg8BYBHQBB+ADQ8EgAwPBfAHAwsfCg0PDQXwFAkPCvAOCg8I",
        "8AAHDwvgBg8HEAsPAzABDA8IQA4PAUABAqAEDAkgHwEwAw8NMAoPBSABDw7wBA4PAWANDw0PDAEgDg8BAAoE0AcOHRwfvB0OB/ADBw8L8BYCHh8g",
        "Cg8FIAUPC0AODwPwAQENLwIAAg8OQAYPCUAFDwvwAAUPCzAIDw4IAUACDQ8OA/AEAg8OUAkPCBAFDw4gCA8K8AMBDw6wCw8E8AcDHwFwDQ8EgAwP",
        "BfAJBy8JAfAVBwsI8A4KDwjwAAcPC+ADDwsQCg8EQAQPDUAODwHwAgUPDSANDwMwAw8NMAoPBSABDw7QBAcFAhAODwFgBx8MASABDw7gAgQDB/8G",
        "BwIDAfAABg8M8BcHHw4gCg8GIAUPC0AfAvACAw4fEAIPDkAGDwlABQ8L8AAFDwswBg0fDgZAAQ0PDgPwAwIPDlAEBgQQARQgBQcF8AMBDw5AEUAH",
        "DwhQAfAAAh8BcA0PBIAMDwXwAAIRYAQODwVwAQLwAQHwGwoPCPAABw8L8AAeEAoPBVANDwMwDg8B8AMODwIQDA8EMAMPDTAKDwUgAQ8O0Ag/DR8F",
        "AUAEDh8BMAMPDOAHDwsBAjAJDwiwAQIBCg8H8AAGDw3wGA0PDCAJDwcgBQ8LMAEf8AQFDw4QAg8OQAYPCUAFDwvADh0ODw4dDgIQBg0fCwEwAg4L",
        "AfAAEQACDw4QAfACBQwCsAEQAQ8OEBEACP8AAuACHwFwDQ8EgAwPBfAADv8HAvAADB/+BvADCg8I8AAHDwvwAAsPAgAJDwZQBw8IMA4PAfADCw8G",
        "EAsPBTADDw0wCw8FIAEPDtAFCQoMDk8NCQEABh8ODwMwBA8L4AYPC1AHDwvgCg8G8AAFDw3wGAYPCyAJDwcgBQ8LMAIPDvAEBQ8MEAMfTQ4PDk0O",
        "DwvAjwIwBg4PDgQwA/ACCH8DAAoODQwLCgkIBwYFBAIBAAIODwiwDX8FAAgPDLoODwHgAR8BcA0PBIAMDwXwAA4PDHsPDosfAfAADP8HDvADC/8E",
        "C/AACA8EAAgPDgIQARACDw0wDg8B8AMHDwkQCg8LMAMPDTALDwUgAQ8O8AMBDg8JCw4PAwofBggPBjAFDwrgBQ8LUAYPDeAKDwbwAAUPDfATATAJ",
        "DwggCA8HIAUPCzADDw3wBAcPCRAD/wEMwAIQBQ8LEBFAAg0fBoAGsAgOHR8dDgMADN8ODwvADC0fHQ4FAAcPBwAEAVAEAQANDwHgAR8CcA0PBIAM",
        "DwXwAA0PA2ACDw1wAR8B8AACAfAEBQ8N8AML/wQM8AAHDwUACB8MAQALLh8+HwLwAwUPCxAJHwsgAw8NMAkLBSABDw7wBA4PARADAQkNAwAFDwkw",
        "Bg8J4AUPC1AECQjgCg8G8AAFDw7xBAIDAqABDgggDA8FIAgPCCAFDwswBA8M4AcCIAoPBiAB4BHwAAUPCyAKDAMwAQsfB1AEDQ8D0AIPDkABBw8O",
        "EwQFBgcICgsNHwwB8AABDw5ABw8HBB8JAiAIDwwADQ8B4AH/CQXwAA0PA2ACDw1wAR/wFwUPDfADEWALDweAAfAABQ8GAAgPDA8JAAuvA/ADAg8N",
        "EAkvCxADDw2QAQ8O8AQODwFAARADDwswBg8J4AUPC/AICg8G8AAE/wgGoAkfCxEfAiAIDwggBQ8LMAQPC9AFDw4FEA4PAlAECQdABgoH8AQFDwsQ",
        "BC8HQAgfCCABCS8I0AIPDmAJDwpwCw8NAfABAQ8OQAcPBwEGDA8OBwMMDw0DAA0PAeABH44fnh8F8AANDwNgAg8NcAEf8BcFDw3wDAsPB/AKBQ8H",
        "AAgPBwsPBBEQAw8NIAECAfADAQ8OEAgPCQwPCQADDw2QAQ8O8AQODwFwAQ8NMAYPCOAG/wwG8AAE/wgGsAcfDAYPDTAIDwggBQ8LMAUPCtAEDR8I",
        "BA8NYAYPC0AHDwnwBAUPCyADDB8KQAkOBBACDR8LA+ACDw5gAQ0PBlAKDw0C8AIBDw5ABw8HIAUNLwkBEA0PAfAAHwNwDQ8EgAwPBfAADQ8DYAIP",
        "DXABH/ACEfADBQ8N8AwLDwfwCgQPBwAIDwcCDw1ADQ8C8AkfEAgPCAENDwYD3w7wBA4PAYAPDjAGDwfgBg1MH0wNDw4sDg8NTA0G8AAEDw6AAh8D",
        "YAECAcADDi8IMAgPCCAFDwswBg8K8AAIHw4PCGAFDwpABw8J8AQFDwtACB8MATACEAMODw4F8AECDw5wAw8OASABCw8MAfADAQ8OQAgPByAFDR8O",
        "AyANDwHwAB8DcA0PBIAMDwXwAA3/B/ACB/8GDfAMCw8HoBHABA8IAAcPCAALDQEwCQ8G8AkODQEACA8JAAQPDgUNPB8NXA3QAQIBIA4PATACASAN",
        "DzAHDwfwBQQPC0AIDwggBQ8M8AcEDw6AAh8D8AgCDR8EMAgPCCAFDwswBg8K8AEFDh8DEBEgBQ8KQAcPCSABAgHQBQ8LUAUfDAFABA4PCwLwAgIP",
        "DoAJDwowCAwB8AQBDw5ACQ8IAAQMDw4HBg8OAxAODwLwAB8DcA0PBIAMDwXwAA0PDGsMH3sMH/ACB/8GDfAMCx+OLwfAAQMQBw8IAAQSASAGDwmQ",
        "EfABCA8JEAgEUAgPCPAFBJ8OAwq/CPAFCg8FQAwPAzALDwfwBgQPDoACHwPwCQcfCjAIDwggBQ8LMAYPCfACCB8LAQAK/wQF0AUPC2AEDg8LMAQO",
        "DwrwBAIPDoABDg8D8AoBDw5ACQ4IAAoOCAEQBA8OAgAdA/AAHwNwDQ8EgAwPBfAADQ8DYAIPDXABH/ACAfAEBQ8N8AwL3wfwAQcPCBAC/wMK8AEI",
        "DwmQAQ4PAvAEBA4NLB8NDA0OAwoPDh0fDi0ODwnwBAIPDUADDw1AAg8OAfAFBA8OgAIfA/AIAQ4PDg8GIAkPCwUDAgUPCzAGDwnwAQIODw4PCwAK",
        "Di0ODw5NDg8OLQ4PBdAFDwtwBB8JEAIODwnwBQIPDjAGDj0fDo0ODOABDw6AEUAX8AUfA3ANDwSADA8F8AANDwNgAg8NcAEf8BcFDw3wDAsPB5AB",
        "AgHwAQcPCBACDx0sDg8NbB0OCvABCA8JoAkPCPAKDg8BgAwPAvAHIgkPBkAKDwZQCw8I8AUEDw6AAh8D8AgJDwsDHwMQCm8OCAUBAAcPCfABCg8K",
        "Aw4PCEAFDwpABw8J8AAIDh0OHx0eQAYfBQENDwrwAwIQAg8OEBEG/wIMoAECAQABDw4AAQIBDA3sDQ4I4B8DcA0PBIAMDwXwAA0PA2ACDw1wAR/w",
        "AQIB8AQFDw3wDAwPB/AOBw8IgAoPBvAMCA8JEAEObQ4fXR4E8AEODwGADA8C8AYBbw4NHB8JBwUEAwEABQwH8AUFDw6AAh8D8AcFHwMABw8NAQAE",
        "FgcJCw1PHQ8J8AAHDw4BAAUfBTAFDwpABw8J8AAIjw5QCQ8OCw8M8ASPCRFQCA8KYAECoAePBw3/AgjQAf8JBvAADQ8DYAIPDXABHwHwAAr/Bw7w",
        "DA0PCPAOCA8IgAcPCvAMCQ8KEAH/AwTwAR8BgAwPA/AGBQs8HQ6vDgwKBwUC8AMFH4ACHwPwBgEODwggDA8JcAEEBgkNPw0HAbAGHwYgCQ8OASAG",
        "DwpABw8J8AARYAECUAENHw0B8AQPDk0eCWACHwLwBAcPDk0ODwcCAVAEDw1gEdAC/wkG8AAO/wcB8AAK/wcO8AwODwnwDgkPCYAEDw7wDAoPCyAC",
        "AeABAgHwAR8BgA0PA/AQAQIDBAUGCAoLDV8K8AIGHwFwAx8E8AcDCjAFDgfAAQYLHwnAAQsJMAEOBjAHDwtACA8K8BIGHwbwFgkPB/AFAYABcAsP",
        "BvAIAhHwAzHwAB38BQ0C8AAR8AYB8AwaB/AOCAwIgAIMCwLwNQEbAoAbBPAbAwUJHQHwAgIVAXADHATwDgHwAQMG8AYBQAQIBkAECAbwExwE8BcG",
        "8BkKDgHw//A2AfCPAfBEAfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w/4AEBgTwtQJQ",
        "BQHwJhHwCAPwPQEK8AAHDA0eDQfwAgXgBw8O8BADBgTwEgED8BMBBfABBwsMLQsG8AAFA3AJDwlAAQsMHQsF8AkUAfAPAoACHgEQAQTwCAgD8AgD",
        "CdAF4BESAfAEAw4GMAYPDQKgBAwOHw4KA7AFDPABBQ4/DgjgAQsCEAQOCwFgAhMwBQwNDg0LBMAIB4ACDQ4fDgsD8AUBDg8G4A1fBvAACQ8F0AYP",
        "DfAGAQoBYAgPC2AGDi8NB9ABCgMQAQsNASAGDg8OCCACDh8NCPAAAQwPAvAADW8G0AcPC3AIDwhABF8B4AELAlAfApAIDQ4PDgwDwAcOAYAfEAIM",
        "DTADDh8NB8AGHwsC8AQCCx8GsAgPBMADXwrwAgwPDgEgCB8NAZAOXw6gBB8H8AAIbwTAAQ0PChALHw0BUAgPDCABbwSgCA8OAXAGXwzwBgkPDeAG",
        "AwEAAQoPDOABDQ8M0AUPDfAFAQwPCWAIDwpgDA8tHwLACw8KEAQfCSAKPwQQBU8D4AMODwrwAAYEAgEAAQkPDdAJHwNgCA8IQAIEAxEODwPgDQ8K",
        "UB8BkA1PCrACHwaADw4QAg4PByAGTwKwCz8I8AIHDi8MAZABDg8OArAGbwXwAQMfCDAEHwuAAR8HEQQODwSgDA8OAeAEAwIBAAEODwfQCB8DEAcf",
        "C1AHDwsgAh8CAAEJDwmgAw4PCHATARAEH/AGAR8F8AMCHwHgAx8EwAUPDPAGCR8DUAcPCWACMA0PBMAFHwMQBx8DEAQCAQkPCBASEAwPBfAABh8D",
        "8AUBHwHAAQ4PCmAIDwiQDA8D4AYfA0AODwGQBQMBAAQPC8AJDw2ADw4gBw8OIAIBEAwPBMADCi8LAdABCy8LBMADDg8LsAIDEQABDg8H8AIHDw4B",
        "MAUfB3ABHwIgCg8HoAIODwjwBQsPB+AMDwwgBR8IQAYPCyACDw4gAw8MsAcfAbACH/AHCQ8MMAIRwA4PAwARwAoPC8AFDwzwBwwPC1AHDwmwDA8E",
        "0AoPCyALDwpABA8KUAoPBfABDA8K8AYMDwXQBx8CUAgPCJAMDwPwAAwPC0AODwFAAwhgAw8LwAEODwVwDw4wDQ8FUAsPBOADDB8OA7ACDR8OBfAA",
        "BR8FUAIBgA0PB/ADDQ8JQAoPDgFgAR8CIAcPCbAHDw4C8AQLDwfgAx8EIAgfAjAGDwsgAg8OIAEPDcAMDwiwAh/wBwIfAyAI/wQJwAMfA7AFDwzw",
        "BwMfBEAHDwmwDA8E0AIfAxADHwIwAg8MUAoPBfABAx8D8AUJDwfQAQ4PCFAIDwiQDA8D8AAEHwMwDg8YMA0PBlADDwvQBw8MEAECASAPDiABCQ8K",
        "UAsPBPABBx8OA5ABDR8KAfACCg8NUBwBcA0PB/ADBh8CMAEODwdgAR8CIAYPCsANDwlAIbALDwfwAAkPDDAMDwkwBg8LIAIPDjAPDsAFDw4BoAIf",
        "8AgLDwggBB/MDg8ODA0I0AsPCbAFDwzwCAkPDEAHDw27Dg8E4AkPCyAKDwhADw1QCg8F8AILDwowEeAIDwngBw8OUAgPDZsODwPwAQsPCjAODw0P",
        "AyADDw4BIAMNBQ8L0AEODwQAB68KDw5QCw8E8AIFDg8OAoAMHwnwBAEODwUwCR8EcA0PB/AEDQ8IQAgPDWABHwIgBQ8LwAYfATALDwiwCw8H8AAC",
        "HwQgBQ8OMAYPCyACDw4wCgPQDA8GoAIf8AgFDw0wDg8DYAcwBw8K8AEEDw4BoAUPDPAIAh8EMAf/AATgAh8CEAQPDkAOD1AKDwXwAgQfAhAC/wML",
        "4AEODwVACN8D8AEDHwIgDg8EDw0BEAIHDwkgCg8IDwvgCQ8JAAYMOx8rDAcODwJACw8E8AMDDg8MAWAJHwfwBggPCyAFHweADQ8H8AQGDw5AAh8D",
        "UAEfAiAFDgjQDQ8HMAoPCLALDwfwAQoPCiABDg8EIAYPCyACDw7wBAYPDBABcAIf8AkODwQgCw8GUAcPCyAFDwzwAg0PBQACEWAFDwxwAQIB0AoP",
        "CjAHDwmwDA8E8AAJDwggDQ8DMA4PUAoPBfADDA8HIA4PDfwAC/AACA8LQAgPCJAMDwPwAgsPCCAODwAIDwcAAQ4IHgEAAw8LAw8L4AMPDgFQDw5A",
        "Cg8GQAsPBPAEBR8JUAUfCfAHAh8BAAQfCZANDwfwBQ4PBUANDwdQAR8CIBHgBw8NMAoPCLALDwfwAQMfAiAKDwcgBg8LIAIPDvAEAR8CAS9uH44P",
        "BdAJDwkgCA8JQAQfBiADDw3wAgcPCgAK/wYG0AMfASAHDwmwDA8E8AADDw4gCQ8HMA0PAUAKDwXwAwUPDSAMDwTwEQIfATAIDwiQDA8D8AIFDw4g",
        "Dg8AAQ4NAAcPGA8GAAsPEw8L8AAMDwVQDw5ABw8IQAsPBPAFCB8DMAEODwvwCQwPBgMODwmgDQ8H8AUIDwtACA8LUAEfAvAEAQ4PBSAKH14PDDAL",
        "DwfwAgwPByAHDwogBg8LIAIPDvAFCg8HAf8GBdAEDw4gBQ8LMAQfCDACDw7wAgIfAQr/BgbgDQ8GIAcPCbAMDwTwAQwPBRAFDwowDA8CQAoPBfAE",
        "Dg8DEAkPBvASDA8GMAgPCJAMDwPwAw0PBRAODxAIDwYeEQ8LBQ8JAAMPC/AACA8JUA8OQAUPCkALDwTwBg0PDDAHHwLwCQcPDA4PCbANDwfwBQIP",
        "C0AEDw5QAR8C8AUJDwkgCo8LMAsPB/ACBw8LIAYPCyAGDwsgAg8O8AUGDwgAAnACH4ACAeAODQEQAw8NIAEODwlAAR/wAwwPBBFwBQ8MgBHgBw8L",
        "IAf/AATwAQYPBxACDw0wDA8CCg8OHQ4PDh0ODwngCQ8JEAcPCNAR8AIHDwowCN8D8AMIDwoQDg8QAi8FEAsPDg0BAAMPC/AAAw8MAAMLKh8qCwID",
        "DwxACw8E8AYFHwQQAQ4PB/AKBC8JwA0PB/AGBlACHwFAAR8C8AUDCTAKDwhABw8LMAsPB/ACAQkBIAUPDCAGDwsgAg8O8AUBB6ACHwfwCQYBMB8B",
        "IAMGYB8BABHgBwWgBQ8N8AoCCgEgBw8Nuw4PBPABAQYwDg8wCw8DCq8J4AMNAhAG/wEF8AICCgEwCA8Nmg4PA/ADAwwCEA4PIA0PCSAIHwMQAw8L",
        "8AEJAQADnwIBjwTwBwwPChAGDw3wCwEfCNANDwfwDg4PA0ABHwLwCwoPCEAHDwswCw8H8AgDDw0gBg8LIAIPDvASAgkODw0F8AkEDx4fzh8OHwnw",
        "AwQMAVAHDw7wEAcPCbAMDwTwBwwPAiALDwMRIAoPBRAh8AABIAQcyw4PBfAJCA8IkAwPA/AIDg8BEAkPAyAEDwkgAw8L8AQDDwpQCw8CAB9NDg8E",
        "8AcEHwEADQ8H8AwNDwTQDQ8H8A4NDwVAAR8C8AsKDwhABw8LMAsPB/AIAw8OIAcPCyADDw7wFAEIHwoB8AcE/wcJ8AIBDg8KcAIIUAQK8AcHDwmw",
        "DA8E8AcKDwMgCw8DQAsPBfAZCg8F8AkIDwiQDA8D8AgODwEQBw8GIAIPCiADDwvwBAMPClALDwIADg8CMAsPBNAGCXANDwYDDw4B8AgCIAsPBtAN",
        "DwfwDgsPBkABHwLwCwoPCEAHDwswCw8H8AgEDw4gCA8MIAMf8BYDDQ8NA/AGAQIQCQ8HUAQDMAwPBAAR8AMDDg8GMAgEAQ4PBjACDg8H8AYH/wAF",
        "8AcJDwQgCw8EQAsPDAHwCAIB0AoPBfAFAw8NAAgPDZwODwMAHwLwBA4PARAFDwgwDwwgAw8M8AQDDwpQCw8CAA0PAzALDwTABh8FYAkPCgcPCSAE",
        "B/ACAQsNIAkPB9ANDwfwBgJgCg8HQAEfAvAFAQQwCg8IQAcPCzALDwfwAgEDMAMaIAITIAMaAQAB8BQBCQ8OBPADA0AHDwhAAg4PBCAMDwTwAgQD",
        "IAYPDgEQBB8CCA8OAhABDA8NAfABAjAHDNsMBfAHCA8GIAsPBFAHDw0C8AIBMA3/AQXwAgEFAAMPDQAJ3wQAHwHgEyAfKQsPDTkfKQoPDPAEAw8N",
        "Wg4PAgAMDwQwCw8E0AwPDWAFDw0LDwUQBB8F8AIODwIQCA8J0A0PB/AFBA4GUAkPCEABHwLwBAELDgIgCg8IQAcPCzALDwfwAQEMDgHwBAsMAvAA",
        "CggwDs0vBfABCA8EMAYPCjABDA8MASALDwXwAQQODQEgCg8IAAENDwgQDA8KAAEMDw0B8AEGDQHwFgcLMAcPPh8EYAYPDQHwAAINAyAsuywF8AEC",
        "DQ8DAg8NABGwARAf4AMODQEQ/wMN8AADDQIAA58CAAwPBDALDwTQAh8GUAEfDg8CIAsPDgLwAQsPBhAHDw0CwA0PB/AEBh8OUAkPCEABHwLwAwEM",
        "HwYgCg8IQAcPCzALDwfwAAIMHwQQBwwKCQgHBgUEAgFQBx8E0AEKHwIgDu8NAvAACB8IMAQPCyABDA8NATALDwXwAAUfDAEgAg8OAQsPCiACDg8D",
        "Cw8NAfABBh8IAQMB8AIBAgHACR8GIAZvBXAIDwzgAw4PCvAWBA4PDgQCDw3wAh/QBA4PDQEQATABDwswDQ9AAeADDg8KAAMPClALDwIACw8EMAsP",
        "BOAJDw1gDB8NMAENDwvwAQcPCRAGHw0DsA0PB/ACAQofDQNQCQ8JQAEfAvACAg0fBjAKDwhABw8LMAsPB+AEDg8OBCAKrw4MCwkIHwbQAgwfBTAC",
        "EZAEAQAB4AEKHwhAAw8NIAkPDQJACg8G4AkfCwFACQ8ODwsBMAkPDg8MAfABCB8MAgP/BgWgAgwfCDAGDwgwEQADD10fCcAFDg8MAQAGAkAMDQUQ",
        "Bg0LQAEGwAEIHwwCAAMf/AIfwAYfDQJwAQ8MMA0PAfADBA4PDAEAAw8KUAsPAgALDwUwCw8E4AIfBVAKHwlABB8G8AADDwsQBS8OA6ANDwfwAQUO",
        "HwoBYAgPCUABHwLwAQYODw4EQAoPCEAHDwswCw8HwAEIHw0CMAMIHwcGBwgJCgwNXwjQBA4PDgRQBw4FIAEIAxAHDwnwAAQNHwYgCgQAAg8OMAcB",
        "UAoPBsADDB8IYAMfDAFAAx8KAfAAAgwfCgEAAw4NbA0PDnwNDgWQBx8OBUAGDwhABAgDjwSgAQkfCwEABg8NAjANDwQQBg8LQAgPCKACDR8JIAT/",
        "BgGgCB8MAZAPDDAMDwHwAggfCwEQAw8KUAsPAgAKDw49HwTwAAsPC1AIHwdQCQ8OAeABDw0QBA8MCQ8OA5ANDwfwAAEODw4FgAgPCkABHwLwAAcf",
        "CwJQCg9uDwswCw8HwAUfCAFgBw8NAmABBh8J0AMfCwJgDA8FIAQPDRABDg8D4AkPDAMgCA8OAwL/AAfABA8NBIANDwRgDA8F8AACDg8OBsAEDwrw",
        "BQkPDAJQBQ8JMAMfBAIBUAGwBh8HIAELDwwBIAwPAxAFDwowAx8EsAsOBEABEA0PAzAIDwcgBw8IEAGgBR8KASABAgEwAQ8NIAEMDwIwAQKgBR8I",
        "MAOfAgAKfwTwAAUfAUAHHwVQAQ4PCPAADg8QBA8NAAoPDgKADQ8H8AEECAGQCZ8C8AELB3ALjwwwCw8H0AcDkAgPDQFQAw4PCPAAF3AEDw4wCA8J",
        "IAcPDPAABkACDQ8NAw3MHQjQBAGQCA8IYAYPCfABCAsC0AQPCvAFAQZwBQ8JQAsPDPAGCQNQCw8JIAwPAxAFDwogAQ0PCMARgA0PAzAIDwcgBw8I",
        "4AkGQAP/BgGgCAVAAxoZHxkaAgAKDwYwCw8E8AEODwZABR8EYAgfAuANDwEABA8NEAwPDAFwDQ8H8AkDCwoQCg9+DwMQBQsJ8AYBgAEwCw8H8AsK",
        "DwtABB8H8AsLDwcwDA8FMA0PBfAGAg4PCfAbBQ8MYAMPDvAKCAxbDA8OWwwNBPAGBQ8JQAIfBPANAQ0PBBAMDwMQBQ8KEAEMDwvwCQ0PAzAIDwcg",
        "Bw8I8AYCDQz7AgwNAfAHDw5QCg8GMAsPBPABCw8KQAUfA2ABDg8J4A0PAgAEDw0QAx8EcA0PB/AJAw8O8AAHDwvwFQsPB/AEA1ABDQ8IMAEIBvAL",
        "BQ8OASADDw4BMAYPDPAHAx8E8BoDDw0BUAEPDgLwCQn/AgXwAwMPHg8OPQ4NCA8KcBHwBAQPDBAMDwMQBQ8KEAwPDAHwBAIwDQ8LOgwPByAHDwjw",
        "DAEUQAEEA/AODw5QCg8GMAsPBPABBw8LQAQfA3AJDw3gBgQQAw8NIAYEgA0PB/AHCAcDDw7wAAcPCvABAg0C8AELDwfwAwgOAlAEHwPwDgcBAAMK",
        "BjAJDwlAAQ4PBPADCQcQBw8NAfAAAfABCQgAATABgAJAAfABAgkQEVAEDwpgEfACAQOfDQGvB/AABQQgCgUQDA8DEAUPChAECgHwBAMOBiANfwgg",
        "Bw8I8AQDBlABHwEwBQ8L8AcIISAPDiABAgAKDwYwCw8E8AESUAQfAnADBvAEAw8N0A0PB/AGCR8FDw7wAAcPCvAAAg0PC/ABCw8H8AIHHwYKHj0f",
        "Do0eCvABCA8LcAEFAlAKDwvwAggfAxAND+4fDvAACB8ECg/+Ag8J8AACDQ8IgAQPCvAJARsBAgEQAg8IIAIACR9eHwfgBA8OEgEwDA8DEAUPClAB",
        "AvAAAg4PDSANDwNAESAHDwjwAwMODwVQH0AFDwrwBgcPCwqfCwAKDwYwCw8E8AkEHwLwDgMPDjACAXANDwcQAQIDAtABCh8IAg8O8AAHDwrgAg0P",
        "DhMC4QsPCAECAdAHHwgACv8ECvAACB8HAAsODQwLCggHBQQCQAQKA/ABCB8HIAX/Ag7gCB8IAAr/BAngAg0PDgMEDWwNDw58DQjQAQsfAzAIDw1A",
        "Aw8OYBHQBA4PCwAN/wXgAg0PDgMgDQ8DkAcPCPACBA4PDAYNDDsfSwwPDiscDQTQBh8KCQwrHysMCgAKDwYwCw8E8AkEHwLwDgMPDjAL/wEJwAQN",
        "HwYAAx/+AQ8K0AUODw0CAA3/BQPACB8IEBFgBQ8OAWAR0AEKHwcAAr8MCgcEAfABAQofB0ANDwfQAQLAAQofCBACAXAODwJgAQLQBQ4PDQIABP8E",
        "CcADDQ8OBDABDg8FUA0PBPAFBR8KEBxrDQ8NewwN0AQODw4EMA0PA5AHDwjwAQcfCwEG/wYEwAcfClAPDlAKDwYwCw8E8AkEHwLwDgQPDjAL/wEJ",
        "sAQfDQQQA/8ECsAJHwwBEA3/BQOwCh8HoAENDwfwBwMNHwYQARIDFAUHCAoMDV8NCQTQCx8GUAcPDfAMAg0fBrAFDwvwBwgfCwEQAQIBUAUPCnAR",
        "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",
        "B+AMDwNgBgoDUAgPCvAEAw8NIAEfQAQPDFAKDwagBB8OBWABDQ8LQAkfBPAHBg8NUAQfAfAKDh/+Ah8uDwewAQofC3ABHwNgBy8JAeABDg8JgAMO",
        "Dw4D8AoDDw1ADA8HYA4PBBACDw3wAB8gAQ4PBFAMHwTwBgMPDjAJDwlQBx8M8AIHASAJDweQBS8NAfAKAw4PCgAFDwsABA4PCwHwCQMPDtAfA/AF",
        "CQ8HYA0PBSACDw1AAwHwAAwPA2AKDwkgCAQAAR8C8AMDDw0gAR9ABA8MUAoPBqABBw4fCGACDg8EIAQfBfAIBg8NUAQfAfAKCg8J8AEDH/ADCB8I",
        "YAEfA1AHHw4F8AIGHwKAAg0PDgLwBAkEIAMPDUAHDwtgDg8EEAIPCqAJAiAfMAoPCUABDh8J8AECCiADDw4wBA8OQAI/B/AABg8IIAkPB6AKHwTw",
        "DAIODwgFDwoDDg8I8AsDDw7QHwPwAAELIAkPBxADASAHDwogAg8NQAPAAyAMDwNgDg8FEAIfAQAKDwjgBCADDw0gAR9ABA8MUAoPBsACDB8LAVAI",
        "DwwgDA8J8AkGDw1QBB8B8AoGDw2QAghAAR8C8AMKHwVQAR8DQAYfDQPwBA0PCZACDg8M8AMFDw0BEAMPDUAEDw5gDg8EEAECoAQPCyAfMAYPDEAI",
        "Dw0fA/AADA8FEAMPDjABHwMwDA8MBh8D4AcfAhAJDweQAg4fCfANAw4PCg8LDQ8I8AwDDw7QHwPwAAsPBhAJDwcQCw0DEAIPDiACDw0wBA4IoAgN",
        "IAwPA1AEDw4BEAUPDBAEDw7QAQ4HEAMPDSABH0AEDwxQCg8G4AgfDAFAAQ4PBQAFDw0B8AkGDw1QBB8B8AoCHwJwAQ0PCUAODwTwBAsPDgJAAR8D",
        "MAUfDALwBQUfAZAEHwnwAgIODwkQAw8NQAIfAVAODwTgBB8EEB8wAx8wAh8ECQ8M8AAJDw4BAAMPDkALDwYgBQ8OAgALDwvwAAwPCRAJDweQCw8M",
        "HwPwAgIBgARPCJABAvABA/8CA/AABw8OEAkPBwACLwgQDg8BEAIPDSAFHwygDg8GEAwPA1AIDwogCA8JIA4PBcAGDw4BAAMPDSABH0AEDwxQCg8G",
        "8AAFDg8NAkAHDwkACw8F8AoGDw1QBB8B8AsNDwZwCx8EQAwPBvAEAQ0PDEABHwMgAg4PDAHwBw0PBaAGHwXwAgQfAwADDw1QHwNQDg8E8AAJDwsQ",
        "H0AfAiAIDwoAAQ4PBfAADQ8HAAMPDkAHDwkgDQ8HEAIfBeACHwIACQ8HgAQPDgILDwrwAv8OAfAAAx/cHwPwAQwPBgAJDwcQAgkfDAILDwQQAg8N",
        "EAcfCgGgBg8NEAwPA1AODwUgDA8FIAgPCtALDwgAAw8NIAH/AgbwAQMODw0CMAIPDQEPDvALBg8NUAQfAfALCg8JUAELHwVQCg8I8AUEHwUwAR8D",
        "EAEMDw0B8AgGB7ADHw0B8AIIDwsAAw8NIAUQDQ8FUA4PBPAAAQ0PAwAfQA0PBSAODwMQBw8M8AADDw4AAw8OQAQPDBAFDw4BIAgPDPAACQ8IAAkP",
        "B4AMDwcABB8C8AEfvh++HwHwAAMPDtAfA/ABBA8MAAkPBzADDA8ODA8GEAIPDQEKHwjQDA8GAAwPA0AFDw4gAR8CIAMfAcACDw4BAw8NIAINXA0P",
        "DmwNBvACAg4PBUAMDwYPCPALBg8NUAQfAfALBw8MQAELHwVgCA8K8AYJDw0wAR8DEAkPDgLwFgUOLwjwAgEODwIDDw0QBg8HAAsPBlAODwTwAQYP",
        "CQAODyAFAAsPBxAFDwwgAQ4PBPAACg8FAg8OEAIKAAEfEAsPBjABDg8D4AEeAAkPBxAMAzAEDw4BEAwPCPABAbAFDwvAAfABAw8O0B8D8AIMDwIJ",
        "DwcQAiAILwgQAg8ODQ8OBOADDwwADA8DQAsPCCAGDwxADg8F0AkPBgMPDRACcAQPDPAMAwpQCA8ODwPwCwYPDVAEHwHwCwMfMAINDw4EcAYPC/AG",
        "AQ4PBiABHwMAAx8F8BYIHw4IHwLwAgcPCQMPDQABDg8IAAoPB1AODwTwAg0OAA4PEAcPBQkPCBAJDwcwCA8K8AACDwsCDw4QCg8GAA4PEg8OAUAI",
        "DwrwAAgPBQkPBwAHDwwwCQ8HIAUPDvAOBQ8L8A8DDw7QHwPwAgQPGA8HAAcNAiADDQ8JEAIvCgHwAQsPAgsPAwAHCxEMDwIgCw8IQAoPC9ACDwwD",
        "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",
        "HwZQCw8G4BFwARABHwlgCR8H4AGQAg4PB5AIDw3ACg4tDh8tDgwABQ8LUA4PBPAACw0sHw0MHQIDDw7wCgIOPR8tDgQAAg8OUAkPB/ABBw4tDg8O",
        "LQ4DEA3fAtAEH2wNDw58Dg8G8AgBDA8KBQ8LBB8F8AYNfwsFDw0QBA8LEAIPDSAIDwuwAp8BEAENDwtAAQ0PDAHgrwAIDwiQAR/wAgkfCSAGH74v",
        "BPAKBB8B8A0MDwcwAQofBmALDwbwDAEfBXAMDw0B8AoHDw4CgQQfA/ABBA8NUAUPDFAODwTwBR9AAw8O8A8DDw5QAR9QBg8K8AYJDwdgCQ8JkAEC",
        "4AQPDWAFDwtwCw8G4AGAAQsPDA8MHgSQAbABIAkPBxABDA8HEAQPCxACDw0gAh8DsAEgDA8DEAEwAx8IMAsPDAHwAAEgBA8NIAEACA8IkAEf8AEJ",
        "HwlADe8MAfAKBB8B8A0KDwgwDB8FcAoPB/AMAR8CcAMMAfAFBwZADd8I8AEEDw1QBQ8MUA4PBPAFH0ADDw7wDwMPDmAfUAIPDvAGCQ8HYAUPDfAL",
        "BA8NYAUPC3ALDwbgCA8OfQ5PDo0ODwrwAAkPByAIDQEQBA8LEAIPDTALDgXwAAwPA3AGHwMQCA8NAfAFBA8NQAgPCJABH+ABCh8JUAgPDKABAgHw",
        "CwQfAfANCQ8KMAMNBIAKDwjwDAEfAvAPCQ8OAjAGzw0C8AEEDw1QBQ8MUA4PBPAFH0AEDw7wDwMPDmAfYA4PAvAFCQ8HYAEfAvAKBA8NYAUPC3AL",
        "DwbgCP8MCvAACQ8HcAQPCxACDw0wAwHwAQwPA4AKDwwABA8OA/AGBA8NQAgPDqwfAcACDB8IYAMfAvALEwKRBR8CcQIT8AIIDwvwAAkPCfAMAR8C",
        "8A0CDB8IQAEODweAEfACBA8NUAafBPAFH0AELy4NCwoJBgQC8AQDDw4gAgEQH2ALDwXwBQkPB3AMDwbwCgQfbQ4ffR8G4BGgBQ8MsAEC8AAJDwdw",
        "BQ8LEAMPDfAHDA8DgAEODwcODwbwBwQPDUAJ7wHAAw4PBoANDwfwCwv/CgvwAgf/BArwDAIfAvAMBg4PDgRgCA8N8A0EDw5QBw9+DwXwBR8BMAUP",
        "Hp8NCgYC8AADDw4gDd8J8AUKDwdwCQ8J8AoG/wYH8AwFDwzwDgkPB3AFDwwQAw8O8AcMDwOQCC8J8AgEDw1AETAJDwlQAeACBJAJDwzwCwv/Cgvw",
        "AgcP/gML8AwDHwPwCgEMHwsCcAIfBPAMBQ8OUAHwDwEfAZABAgMFBgkMPwTwAAMPDiAN3w3wBQoPCHAHDw3wCgEC8AQR8AwGDw3wDgkPCHAGDw0Q",
        "BB/wBwwPBJABDg8MAfAIBA8OoAMfAfARBh8C8AoCAfAIAQLwNAQfBfALCg4FoA0PCvAMBR3wFgIdAvABAQULB/ABBB8gAdAB8AUJDAhwBAgF8D4F",
        "CwrwDgkNCHADFxACF/AHDA4FoAgPCvAJBR6wHgXwEQIGAvBrAhcC8AwBsAkMCvD/8DABA/AZAvD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8C8BA6AC4AGwBAcCkAQKAsADBPABDg8H4Ace8A0VcAQbAfAyCAGwEfAAAfALAQKwARoB",
        "YAYKBRAJCgNwGgLwBAMgCwoFwAUKAbABBuAhAgHwCQIXAfAdCQ4N8BcHG/AXBh4B8AkKDQEQCA4fDQYAAQ4LArAGDbAMHwsFYAENDw4GoAcPDPAB",
        "DQ8F4AYPDvAMBg8OAWAFH/AQAQ0eHw4LAvAJCg8NAYAOPwwDsAMf/gkfDsAfAWAKDwcQDA8EcB8C8AMEDwcABi8OCAJgAggOHwigAQsPBcAHTw4I",
        "8AcFHwFgAh4vDQfwDggPDPAXCA8O8BcFDw7wCQMfCBAMTwIJHw4FgAEKHwmQAQYLLw0GQAQIDh8KAWABCh8OA/AADA8F4AUPDeAhUDEDHwlgBA8O",
        "4AcNCdAEbwvwCQcfDAFgA18LsAP/DQ7AvwYQDL8BsAIYMAkfBwADBwwfDggBIAEJPwsGoAQfDgGwC28D8AYEH3AFbwTwAAQGoAcPC6ACCwTwCQcP",
        "DfAKAwgBkAQPDaACCQewCB8CAAQCEQwPBwAGDh8IYAINHw0DwAEHDR8MAhAIDwYCCh8NAkACDR8KAvABDA8F4AUPDeAF/wACUAQPDeAHDwpACAkD",
        "UAMFAyIIDw3wCgUfCWACBAIBAAcPDbABAgGwH7ABAsAOD3wODwYQCw8NfB8BsAMPDkAHHwUgAwofDQQBBw4fCwUB0AYfCrAEAwIBAAIODwXwBgMf",
        "cAIDARABDQ8H4AIODwsCgAcPC5AIHw0B8AgGDwzwCQENDw4HAXAEDw2AAgovA6ABDg8IQAYPChACCx8JQAINHwnwAgcODw4HDR8LEAUODw0CIAEN",
        "HwbwAwwPBOAFDw3gBB+NHh0PCVAEDw3gBw8KQA0PBLAEDw7wCwYfBaADDw7wCx/wCw4PAWAKDwYQCw8EcB8BsAIPDjAHCAkPDgIwAwwfDh8KA/AC",
        "Ch8C8AEMDwbwBgMf0AoPB+ADDB8OBnAHDwtwAwwvCgLwCAYPDPAJAwsvDgVgBA8NYAEJPwwEsAcPDUAEDwwwCB8IIAINHwbwBAIMLw4GMAINDw0B",
        "EAsPDgTQAQQwDA8E4AUPDeADDw2wBw8OUAQPDeAGH04fBLAEDw7wDAoPDaADDw7wCx/wCw4PAWAKDwYQCw8EcB8BsAEPDjANDwMIDwxQCy8E8AQB",
        "Dg8J8AEMDwbwBgMf0AoPB/ABBw4fCWAHDwtgBQ4fDAPwCgYPDPALAgkOHwsCQAQPDVAFDR8OCALQAR8DMAIPDkAHHwYAAQwPDgTwBAQLPwNQAg0P",
        "DAEKHwTgCA4CIAwPBCAGCASABQ8N4AMPDVAYASABDg8EQAQPDeAGjwOwBA8O8AEGBwJwAg4PBZADDw7wCx+QAfAADg8BYAoPBhALDwRwHwGwAX8C",
        "AAwPBzAKDw4MDwwB8AQIHwHwAAwPBvAGAx/QCg8H8AICCx8LAUAHDwtQBx8OBeADAqAGDwywEuABCR8OBTAEDw0wAQofDgcB8AEMDwdAHwFABx8F",
        "Cw8OBPACAQYMHw4ICg8MYAENDw4fBvAADQ8MIAwPBCAKHw4LBwNABQ8N4AMPDVAfQAoPCEAEDw3gBg8KQA0PA7AEDw7wAQ0PBUABFgAHDwyQAw8O",
        "0AIQBw9+H44fAeAODwFgCg8GEAsPBHAfAbABHz0fAgADDw4BAAELDwwCAAkPDQHwAwEfBvAADA8G8AYDH9AKDwfwBAcfDAEwBw8LQAkfDALwAAwO",
        "BDACATAGDwwwEQIwBA4K8AEDDB8IIAQPDSACDR8JAfADBw8KQA4PAlAJPwXwAwofDQYBAAENDwdgAy8H8AEDDg8GEAwPBCAIDE8OCwcDAAUPDeAD",
        "Dw1QDg9ABg8LQAQPDeAGDwpADQ8DsAQPDvABDA8FQAIfAAEfAoADDw7ABQ8HAAf/BgHgDg97Dg8GEAsPDHsfAbABDw4wDQ8CEAcPCQALDwowCQ8L",
        "8AQLDwrwAAwPBvAGAx/dDg8H8AUEDg8NASAHDwswCh8I8AEHLwYQAe8MIAcvBfACCB8KEAQPDRADDg8NA/AFAw8NQA0PA2AMHwfwBAEODwMwAw8O",
        "AWALHwHwAgUPDgEADA8EEAIBEAMHCw4/DgwPDeADDw0BCTAOD0ACDw5ABA8N4AYPCkANDwNQBAoBIAQPDvABDA9uHxAMDwaAAw8OwAsfCBFwH4AB",
        "AvAADq8GEAu/AbABDw4wDQ8CIA0PCw8KUAwPCPADBw8O8AAMDwbwBgP/AgfwBgINDwwBEAcPCyAJHwXwAwcvCAAB7wwQCi8JAfADBA4PCgAEDw0A",
        "Aw4PCgHwBgEfATANDwNgDB8F8AUGDwxACg8IUAQvCfADCg8HAAwPBBALDAFAAwcLDj8OCwgFoAMPDQoPCSAODyABEA4PAjAEDw3gBg8KQA0PA1AL",
        "DwogBA8O8AEMnxAHDwmAAw8O0AcfB4Af8AsODwFgCg8GEAsPBHAfAbABDw4wDQ8CIAcfC2ACDg8E8AIEHwLgDA8G8AYDH9AKDwfwBwINDwsQBw8L",
        "EAcfBfAFBA0fCAACQAYPDEABAgELHw0E8AYCDQ8IAw8MAQ0PCPAJDQ8DMAwPBFAFLw3wAgIgDA8FMAMPDlALDwsfAvACAQ4NAAsPBAAHDw0BgAMJ",
        "TwygAw8NAw4PBhAODyAMCAAMDwQwBA8N4AYPCkANDwNABB8EIAQPDvABDA8FQAIfEAUPC4ADDw7gBR8FcB+wAdAODwFgCg8GEAsPBHAfAbABDw4w",
        "DQ8CIAEOvwvwAx8G4QwPBvAGAx/QCg8H8AgCDQ8IAAYPCwAEHwXwBwELHwdQBg8MUAELHwoB8AgCDQ8IDwwLDwnwCgoPBTAMDwRQDQ8HDg8G8AHf",
        "BDADDw4BDA8I8AMHDwULDxQPDgKgBQ8NAwgMCaADDw0ABA8OAQAODxAHDwwBCg8GMAQPDeAGDwpADQ8DQAwPCzAEDw7wAQwPBUACHxACzw7wAAYf",
        "fh+uDwjQDg8BYAoPBhALDwRwHwGwAQ8OMA0PAjAJDw16GwLwAw3/AwbwAAkEMAMf0AoPB/AJAg4PBAYPCwENDwXwCgofBkAGDwxAAQsfB/AAEgFw",
        "Ag4/CoABEuAIDwYwCw8FQAcPDQAHDw3wAQ08Dg8OTA0IMAkPCAAFDw3wAwEOCwoPBw4PBHADIAUPDSABoAMPDRAHDwkADg8AAg8OAgAIDwgwBA8N",
        "4AYPCkANDwMwBR8DMAQPDvABDA8FQAIfIB+NDg8O8AEK/wcI0A4PAWAKDwYQCw8EcB8BsAEPDjANDwIwBA8K8A4L/wMG4AcfBiADH9AKDwfwCgQP",
        "DQYPCgkPCPAMCh8EMAYPDEAKHwbwAQj/DAjgBw8IMAsPBUAODwYAAQ4PA/AFBA8NoA4PAhAODwTwAwcPCy8GcAoOAhAFDw3gAw8NIAwPAg4PAAwP",
        "BRAHDwkwBA8N4AYPCkANDwMgAg4PCUAEDw7wAQwPBUACHyAODwJwAw8O8AEBDg8FQAEfoAEC0L8GEAy/AbABDw4wDQ8CMAEPDvAOCQ8L4AwPBuAD",
        "DR8IEAP/AgfwCwcPDQ8MDwzwDgwPDgIgBg8MMAgfBvACCA69H70OCOAGDwkwCw8FMAUPDSAJDwnwAAEDMA4PBFAEEAMPDCAKDwnwAwE/BnAJHwYQ",
        "BQ8N4AMPDSADDwgNDwkPByAGDwowBA8N4AYPCkANDwMgCw8NAUAEDw7wAQwPBUACHyANDwNwAw8O8AIIDw1AAR8B8AkBDRxbLAYQCxxrHA0CsAEP",
        "DjANDwIMDSwfrA0OBPAACA8M4AwPBvAAAQkfCQADH9wODwfwABIRcAsvDgKAARLwAgENDwwgBg8MIAUfCPAQBA8O8A0FDwowCw8GFRALDwUgBA8O",
        "4AELDwYgFQIwAQsPAwAHDwcgBQ8M8AQLHwdwCR8HIAUPDeADDw0wCg4NHwkwBQ8LMAQPDeAGDwpADQ8DEAYfA1AEDw7wAQwPBUACHyAMDwRwAw8O",
        "8AICDw4CMAIfAvAzAQ8OMA0PAg3/AwTwAAYPDeAMDwbwAgUODwkDH9AKDwfwAAn/DAvwAwIODwgQBg8MEAEODwvwBggDgAQPDvANBB8+HwoPDhEP",
        "DkAODwPQAgwfCCAMDwQgAwsPDQAKDwIgAh/gESAGHwQgARACDB8HMAUPDeADDw0wAy8KQAQPDDAEDw3gBo8DEAcPB2AEDw7wAQwPBUACHyALDwVw",
        "Aw8O8AMEUAEUAfAzAX8CESAHDwegEfAABg8O4AwPBvADAw4PDB/QCg8H8AAJ/wwL8AQFHwMABg8MEAoPDQHwBQofCwNgBA8O8A0DfwcNDwkFDwpA",
        "Cw8H8AAHHwkQCw8DAAEKDgMODwYdQA4PA9AGrw0ABQ4PDgVABQ8N4AMPDUAMH1AEDwwwBA8NEAECoAYfTR8DIAJwBA8O8AEMDwVAAh8gCw8GcAMP",
        "DvAABB38Ah3wBQkN/AANCPABAR89HwJABg8J8A0FH+AMDwbwBAMNL9AKDwfwABIBkAcPC6ABEvAFCA8MAAYPDAADDw4D8AYDCi8HUAUPDiAFCx4f",
        "Hg0MA+ADDw1QAQQfDA8GQAgPCvABBA4PBwALDxMNDw4DBg8ODwpACw8F0AYOPR8OLQwABQ8NA1AFDw3gAw8NBQ8OHQ4fLQ4PAQO/DKAGDwpADQ8D",
        "sAQPDvABDJ8gCg8HcAMPDvAAA/8FDvAFCf8CCPABAQ8OMA0PAkAEDwrwDQQfAdAMDwbwBQIOH94fCPANBw8L8BQMDwUGDwwACw8G8AkCCx8LQAMX",
        "EAKfBOACDw1wCS8BQAQPDfACAw4PAwsPCx8JARAMHwdACQ8H8AQMDwRQBAFgBQ8N4AMPDQW/AQO/DKAGDwpADQ8DEZAEDw4QEcAMDw5NDh8gCg+e",
        "Dw7wAAMPDfABAw8N8AUJDwfQCQ8H8AEBDw4wDQ8CAA4MGwwPDosMHfABBP8DBvAGBP8CCPANBw8L8BQDDwwFDwsEDwvwDAgfCIADHwMBEAECBAYC",
        "4AIPDnACHwxQAh/wAwMPDAofCgMwBB8FQAgPCPAAAQYBAAwPBAEHAbAFDw3gAw8NETAODzABAAMPDYABAqAGDwpADQ8DBv8CBLAMDwVAAh8gCr8O",
        "8AADDw3wAQMPDfAFCQ8H0AkPB/ABAQ8OMA0PAgD/Ag7wAQT/AwbwBwcPDdAR8A0HDwvwFQoPCQ8LDA8D8A0GHwRwAw8O8AgCDw6ACg8JYB8C0AIB",
        "IAcPDg8FQAEADA8FQAcPChABwAQPCgAMDwQJDwdwAwoQBQ8N4AMPDRABCgMADg8AAwYgAw8N8AYGDwpADQ8DBv8CBLAMDwVAAh8gCg8HcAMPDvAA",
        "Aw8N8AEDDw3wBQkPB9AJDwfwAQEPDjANDwIAAgEABAEgERAJDwkQAQLwAQMfAdAMDwbwCAwPB/AcBw8L8BUCHg8ODwjwDwoPC3ADDw7wBQIBAAIP",
        "DlABAgADDw1gDg8EAAGwDu8ABh9OLw4PCcAHDwcADA8EAw8NYAIODwcABQ8N4AMPDRAFDwgADg8ACw4BEAIPDfAGBg8KQA0PAwECAYAEDw4QAQIB",
        "sAwPBUACHyAKDwdwAw8O8AADH/0CDw3wBQkPDdsNDwfwAQEPDjANDwIgAR4BEAkOBAABDg8D8AQDHwHQDA8G8AgDDw4C8BsHDwvwCgIDAoEILw6R",
        "AgMC8AMBHwNgAw8O8AQCzw4QDc8DoCw7Dg8MKywAAb8JwAsPAwAMDwQACw8EQAIODw0CAAUPDeADDw0QCA8EAA4PAAYPBhACDw3wBgYPCkANDwOw",
        "BA8O8AEMDwVAAh8gCg8HcAMPDvAAA/8FDfAFCf8CB/ABAQ8OMA0PAiAHDwkQAQ4PARAGDwzwBAMfAdAMDwbwAAMRUAoPCfAAAQLQEgFwBw8LgAES",
        "0Ar/DArwBAsPB2ADDw7wBAIPHi0eLS4QCB99Hg8D0AIgCw8DAAMGQAsPBnARsAEPDhAMDwQABQ8JMAQODw0CEAUPDeADDw0QDA8BAA4PAAEODBAD",
        "Dw3wBgYPCkANDwOwBA8O8AEMDwVAAh8gCg8HcAMPDvAAAw8N8AEDDw3wBQkPB9AJDwfwAQEPDjANDwIQAh4CEAcPCjANDwXwAwMfAdAMDwbwAP8O",
        "AcAK/wgK0Ar/DArwBAcPC2ADDw7wBQFACA0EYAMPDfAKDA4DAAsPAwEODwQwBg8K8AYGDwkQDA8EAAEPDiAGHw0CIAUPDeADDw0AAg8LEA4PEAoP",
        "AgADDw4GAvAEBg8KQA0PBLAEDw7wAQwPBUACHyAKDwdwAw8O8AADDw3wAQMPDfAFCQ8H0AkPB/ABAQ8OMA0PAhAJDwcQAQ4PAjAHDw3wAwMfAdAM",
        "DwbwAP8OAcAK/wgK0BIBkAYPDKARAvAEBQ8NYAMPDvALDQ8IcA4PAvAIBA8NEAsPAwAFDw0BIAIPDvAGDA8EEAwPBBALDwQACB8LATAFDw3gAw8N",
        "AAgPBhAODxAGDwYABD8NCQTwAQcfTh8EsAQPDvABDB9eHyAKDwdwAw8O8AADDw3wAQMPDfAFCQ8H0AkPB/ABAQ8OMA0PAiAFIAEYQAEODwXwAgQf",
        "AtEMDwbwAAMCEVAEDw4BsCED0AIRcAcPC5ABAvALBg8M8BIEDw5gAw8O8AoCHwNwCw8G8AgMDwYQCw8DEAoPBzANDwPwBAEPDSAMDwUQCA8IAAIN",
        "B1AFDw3gBA8OAB4BEA4PEAIPCgACBggLPw0HAdAHjwSwBA8O8AENnyALvw7wAAMf/QEODw3wBQkPDt0ODwfwAQJ/AgAKDh0cCwoJCAUDARAHBgHw",
        "AgT/AwbwCw0PBfAZBw8L8BcGDwzwEgMfYAMPDvAKCQ8MgAgPCvAHBg8MIAsPAxADDw4BIAsPB/AFAQQgDA8FEAMFoAUPDeAFDw4BCAkgDg8gDQdA",
        "AQQJDi8KA7ARYAHABQ8O8AEBgAIgCw+uD/AABP8FDvAFCv8CCPABAx49HgMCDr8ODAoHBPACBf8DB/ALCQ8K8BkHDwvwFwcPDfASAq8O8AkBHwSA",
        "BQ8O8AcFDQMgDA8EIAsKAiAIDwvwCg0PBuAGDw7gBBsBQB8BsAEHDR8K8BMGH/APAfANAQLwAwEC8AUR8AAR8BARAgMEBQYICgwOLwTwARHwARHw",
        "CwYPDgHwGAcPC/AXCA8O8BICv/AJAgkLkAMNCwHwDAkLBIAFCQXwCgoLBeAFGvAHARkB0AEIC/AUAxcB8JcDBwTwMgMKCALwGAkPDfAXCBzw//D/",
        "EBHw//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//DSARLw//CiAfACBPA7IfAGIcAGDw7wDgsO",
        "Hw4LA/ARBg8NUAcC8AsEGfBBCw0H8AQBHgLAAfAjAvBBBxsMCwoF8DQDLgsEEAsODAkFAaACCg8J8AUKCwUACATQAgnABgwD4A4PCvAECD8OB6AE",
        "Dw3wDQFfC6ADCPAEBQ8MQAgfCgPwCQcPDrANDi8NBfABAgZgBAoNDk8ODQoG8AcMDwcwAgHQAh8BsAYIAAEJAzABCQwdLh0MCQRAA8AJBnAFDwoC",
        "sBTQBh8ODAQQCQVgCA8NgArwBQ1fA/AJBQ4fDgsCEAIB8AEBAgGgCD8OAAQOTwsFYAEHDh8MAfAEDQ8GBR8JAaAGDg8HoAMOHwnQDA8J8AQKXwWQ",
        "BA8M8AYIAkABAwIBAAYPDYADCx8E8AMFDwswAQo/CQHwBwYPDaADb/AAAQwPDQUwBc8J8AYLDwYwDv8CAaADDw4BCg8NMAu/BCADDwoBkAgPDWAC",
        "DS8IgAIMHwnACT8MAAgPDWAGDwxwBw8LAfACAQMCAQABDA8F8AkITwoQDv8EB6ASAAMfAhABAwcLLw0HMAYNHw4G8AYMDwUGDh8NAoAJLwugAQgv",
        "DAKwCw8I8AQDAgEAAQoPC5AEDwzwBQYfCwRwAw8OYAEJLw4I8AMEDwtQAQcOHw4G8AYFDw2AAQQCBAIQAh8C4AMMLwoCEAoPDQUCASABAgQKHwLw",
        "BQsPBjAOD+4fwA0PBwIODwcgDQ8HAjABAgQMDwsgCw8NoAMfB3AGDR8MA1AEDj8EsAIBAAQPDgAEHwZQBg8MYAEODwzwCQoPBvAJAgEQCA8MEA4P",
        "fh9uHwfgHwJQAQYMHwwEBg0fDggB8AcMDwUAAQkfDgVQAQwfDQXQAgsfDQGgCw8I8AkDH5ADDwzwBQgOLw0FUAMPDlAGDh8MBgHAAgwCMAQPC3AB",
        "Bw4fCwHwBAUPDYAJDwdADg8C8AEEDB8OBQALDweQDA8H8AULDwYwDQ8DwAIfwAcPDQAGHwIQDQ8DcAQPDhAFHwSwCQ8NkAcfDgUwAw4PDQMIDwrg",
        "Aw8OEAoPDFAFDwtgBh8E8AkKDwbwDQUPDBABcAUPC3AR4B8CgAUNTwkB8AkMDwUgBA4fBTABDB8KAfABCB8MAZALDwjwCg4PA4ADDwzwBwQKDh8N",
        "BTADDw4wAQofDQXgAQ0PDQIgBA8LkAEKHw4E8AMFDw1wBh8GQA4PAvADBQ4fCQwPB5AIDwrwBQsPBjANDwMQAZACH8ABDg8EAAsPCRANDwMwAwcQ",
        "AR8RDQ8JwAIfA5ACDB8HEAENDw0BAAIPDuADDw4QAx8CQAUPC2AMDwugAw4NvA4PDawNDgTgBQ8MoAUPC/AJHwJwAggOLw0B8AsMDwUwAgwfBhAB",
        "DB8H8AQGHwiQCw8I8AoMDwUAAxFAAw8MUAECAwHgAQcNHwsDEAMPDiABDB8H8AIGHw0BEAQPCzAEYAUOHwbwAgUPDWAEHwhQDg8C8AQBCj8HkAUP",
        "DTAB8AALDwYwDQ8DAgsKkAIf0AkPCAAEHwEADQ8DIAENDwYQCgQACg8NAdAMDwcAAwwOHw4KASAJHwcACQ8OAiANDwPQAw8OIA0PBkAFDwtQAh8E",
        "oAP/DgTgBQ8MoAUPC/AJHwJAAQYLLwwIHwXwBAJQDA8FQAEMHwQACx8F8AYJHwKACw8I8AoJDwgA/wQE8AIGDh8HAAMPDhABDQ8MAvAEBA4PDAEA",
        "BA8LIAcPBWABDB8I8AEFDw1QBB8JYA4PAvAABQYwBQ4fCJADDw4wCA0E0AsPBjANDwMFHwaAAh/QBQ8MEAwPBwANDwQgCQ8OATAGDw4C4AcPCgAG",
        "XwkwBx8JHwQwCg8E0AMPDiAIDwpABQ8LUAcPDsABwAoPBrAR4AUPDKAFDwvwCR8CMAovDgkDEAQPDgPwAwsOBwEgDA8FUAEMDw4JHwXwCA0PCIAL",
        "DwjwCggPCQAPDm0fbQ4PBPADAQkPCQADDw0AAQwPCwHwBgMODwkABA8LEAgPDgVwAQofCPAABQ8NQAENDwlwDg8C4AgPDUACDR8HgAIfASAMDwrQ",
        "Cw8GMA0PAwAIHwNACwUAAh/QAR8QBw8MAA4PBBAHHwMwBB8F8AAEDw0AAwQCEAYPDUAHLwpABwTgAw8OIAQPDUAFDwtQCw8I8AsKDwbwDQUPDKAF",
        "DwvwCR8CMAMODwhQBw8N8AICLw4JAgAMDwVgAg4vB/AJBg8NgAsPCPAKBg8KgAMPDPANAwADBgADDw0ACh8NBPAHAw4PFA8LAAoPDQOgCR8J4AUP",
        "DVABBoAODwLgAx8FQAsvCXABHwIQAh8F0AsPBjANDwMQCg8NASAFHxIf4A0PAwACCAEACgsEAAUfBEABCQfwAQEfAVAfAUAIHwTwBgMPDiABHwEw",
        "BQ8LQAEfBNADDKsODwybDPACBQ8MMAIBQAUPC1ABAvABHwJABQ8OAlAMDwXwAghPCg0PBXAGHwvwCgEODwNwCw8I8AoFDwyAAw8M8AsBCg8EIAMP",
        "DAYPGx8JAfAGBA8NBA8cDwsBwAkfCNAFDw0ABQ7dHy0OCLALDwtACw8MHwlgAQgCIAcPDuALDwYwDQ8DIAwPCRABDQ8JAAIf4AoPBgADYAEKBKAC",
        "4A0PBFAMDwNACR8NAfAFAw8OMA0PBDAFDwtABB8B0AT/CvACBQ8MMA7/AAvwAR8CUAoPC1AEDwzwAgMPDgQLPwVwCR8N8AsLDwhwCw8I8AoEDw2A",
        "Aw8M8AoEDR8IIAMPDA4NAQAHHwwC8AYIDwkvB/AADA4D0AUPDQAF/wUJsAQfATALDwcGHwmwDA8J4AsPBjANDwMgAh8DAAkPDQEAAh/gCA8IBg8M",
        "AyAELw4KAXAJDgLQDA8FUAsPBTABDg8NDwnwAgYQAw8OMAsPBjAFDwtABw8M4BGgCg8GgAEC8AIFDwwwDg9eH14PC7ABAyAfAhACARABDg8GUA0P",
        "BCARsAMPDhADCx8FYAI/BvAKCA8LcAsPCPAEAUADHxAKDUwNDw5cDQvwAAEJHw4FMAMvAyAEDg8OBPAGDB8NA1ABDAZwErABEAUPDQABAgHADg8C",
        "EAECwA4PBjALDwcABh8HkAMfA+ALDwYwDQ8DMAcPDAQfBBACH+AGDwoHDg8OBhAHDx0fCFABCx8G0AoPB1AKDwYwBg8MAx8E8AADDw4JBg8OMAkP",
        "CDAFDwtACQ8J8AwKDwbwCQ0LBgIFDwwwAVAFDwtgAbAGDwwHAR8CEA3/BAawAw8OMAwPBWAKDwoJDw3wCgUPDXALDwjwBAx/AQAK/wAL4AYOHwkB",
        "QAMfCEACDR8G4AFAAx8LYAkfDAPwAwIOAwAEDw3wAQ4PAvABCQ8LMAsPBxAHHwWACQ8M8AALDwYwDQ8DQA0PDg8IIAIf4AQPCwABCR8IQAcPCUAC",
        "DA8OBeAIDwhQCQ8HMAoPBwAIDwzwAAUOPw4BIAgPCjAFDwtADA8G8AEGOyoZCA0PCQUEAgHwBAI/Dg8MoAYPDPAECV8CEA0OPQ4frQ4GsAMPDjAM",
        "DwVQBA8OEh8E8AkDDw5wCw8I8AQJDw5NDgIACg8FMAMPDEAFDwrgAg4MA2ADDw4BUAIeBOAJD04vTg8FBAwvCgHwAQsPDgMEDw3wAQ4PAvABBB8B",
        "IAsPByAJDw4DYAEODwbwAAsPBjANDwNABR8MMAIf4AMPDCAEDg8JMAYPCTAHHwwC8AAIDwlQCQ8IMA0PAwABDg8F8AEDCA0fDggCAAYPCzAFDwtA",
        "Dg8D8AEL/wEODQsIBgTQAQUICw4vCwUBcAYPDPAFAgcMLwwFYAIfA/AIAw8OMAwPBVAMDwgQCw8J8AECAwJBAx9xCw8IQRIDsAcPCXAKDwUwAw8M",
        "QAUPCvAAAYADDw5wAwLwAAnvBRAEDB8OA/AAAw4PDQUPDRAKDs0fLQ8B0A4PBCALDwcwCw8NAVAHDw2wAQkKEAsPBjANDwNABR8GMAIf4AIPDTAD",
        "Dg8HIAYPCSALDw4H8AIHDwpQCA8JIAIPDiAHDwzwAwNPFQ8MMAUPCzABHwHwARMSMyQFBgcICQoMDT8J8AMHPw4DYAcPDfAIAz8MA1AJDwvwCAMP",
        "DjAMDwUBCCADDw4BEAYPDvABB/8MDrAFDwtwCg8FMAMPDEAFDwrAAbADDw7AAbARQAQPC0ARMAUNHwbwAAIMDw4PDRAK/wQB0AsPCCALDwcwAQ0P",
        "C0ABDg8FwB4QCw8GMA0PAzADDh8LMAIf4AEPDkADCQEgBg8JIAMKAvADBh9uDwogBQ8LIAEODwTwAgMPDgEHDgYEDwwwBQ8LMAIPDvAWAwYI8AQF",
        "DwwECg4EAAIBwBHwAR8IDg8HUAMfBPAHAw8OMAwPBgwPBRAIDwkgAR8D8AAH/wwOsAMPDXAKDwUwAw8MQAUPCrACL64fri8D8AIFDwuwAQofCfAA",
        "AQsfDRAR8AEBAuAHDwsgCw8HQAMfBjAIDwzQCw8CAAsPBjANDwMgAQ0PCh8CIAIf8AAfIAcKWQwPDVkKC/ABBZ8LIAgPCDAJDwrwAgMPDhABAgMP",
        "DTAFDwswBA8N8AMGCvkDB/AEBQ8MECH/AATwAR8CABcBUAYDkBGwAw8OMAwPBQwPDgEADg8CMAwPB/AAIUABHwJgCw8IUAECsAEfcAr/AAqwAv8O",
        "A/ACBQ8MEBGQBx8L8AABDA8O8BYEDw4gCw8HUAcfAxACHwTQBw8GAAsPBjANDwMgCw8MAQoPByACH/AAHwEQCf8BDvABBQ8LcAEgCg8GMAQfAvAB",
        "Aw8OMAMPDjAFDwswBQ8L8AMJ/wQK8AQFDwxAH70fA/ABHwIQCv8EBrADDw4wDA8FAx8JBQ8LQAkPCvAIAR8CYAsPCPAFHwFgCg8MOgsPDkoMDwrA",
        "AgHwAw4PBTABAgHQDQkBAAETAAQOCKAFHwsB4AIODwkwCtsMA/AAAh8CEAsPB2AMDwwQBg8L4AQPCQALDwYwDQ8DEAgPDgIABg8LIAIf8AAODwEQ",
        "CQ8HwAEPDvABBQ8MsAwPBUAODwfwAQMPDjACDw4wBQ8LMAYPCvADCA8H8AAGDwnwBAUPDEAfAqAODwLwAR8CEAoOnQ4PDk0OBrADDw4wDA8FAAcf",
        "DA8FQAYPDfAIAR8CYAsPCPAFDg9dBAAKDwUwAw8MQAUPCvASDA8H8AQDDw0gGBEODwKgBR8J8AAEHwUgDO8D8AEKBgEQCw8HYAMfBhACA+ACDwsA",
        "Cw8GAAEQDQ8DAAQfBBABHwEQAh/wAA4PAhAJDwfAAQ8O8AEEDwywDg8DQAkGAfABAw8OMAIPDjAFDwswBw8J8AMIDwfwAAYPCfAEBQ8MQB8CoA4P",
        "AvABHwJgAQkEMAUPDPADAw8OMAwPBRAMLwFABB/wCAEfAmALDwjwBQ1vBAAKDwUwAw8MQAUPCvASCg8J8AQIDwggDQ8BAAYPCiACAWAHCwHwAQgP",
        "DSALDwSgDg8C8AYLDwdwCA8OAfADDwwACw8GAAoNAA0PBAAFDwYwCw8FEAIfAeAODwIQCQ8LyAkPDvABBA8MsB8C8AkDDw4wAh8wBQ8LMAgPCPAD",
        "CA8M+QALDwrwBAUPDEAfAqAODwLwAR8CYAUPDEALDwbwAgMPDjAMDwUQBB8LUAIfAfAHAR8CYAsPCPAFAkAMDwQACg8FMAMPDEAFDwrwEggPDPAD",
        "AQ4PAhACDwwgDQ8DEAwNBPAFEiABDg8GEAsPBKAODwLwBgwPB3ABDQ8J8AMNDgALDwYADgsADg8EEAJACA8JEAMfAeAODwIQCf8BDvABBA8MoAEf",
        "AfAGARADDw4QEQIfMAUPCzAIDwjgAyAJ/wQKEAEEsAIBEAUPDBARAB8CoA4PArAhEB8CABEwCw8GQAMPDvACAw8OMAwPBSAMDwhQAR8D8AcBHwJg",
        "Cw8I8AsMDwQACg8NPA0PDkwNDwvwAg8O3Q4PDvADCA8KIAgPCCAHDwoABS8KAfADCw4DIAkPBhALDwSgDg8C8AYNDwmABR8C8AIMDwALDwYEDwYA",
        "FgJwBQ8OEAIWAeANDwIQCQ8HwAEPDvABBA8MoAIfkAGgA48FAR8wBQ8LMAkPB9AEDw0IAgHwBAEECQ4PA5ABnwoA/wACsASPCCAEDw5gCw8G8AED",
        "Dw4wDA8FIAYPDWAfBAABAvAEAR8CYAsPCPALDA8EAAv/AAzwAv8DAfACBw0DIA4PAiABHwIABAwfDQPwAQMOHwUQEyALDwyrHwLwBhUDUAECEAwP",
        "CfACCgsACw8GCg4BsAMLB/AFDQ8CEAkPB8ABDw7wAQUfvh9+Hw6gAw8ODQ4fDR4FAR8wBQ8LMAkPB9ALPwsFIAIBcBEQAQcNPwqQAQ8+Hx4PCgAf",
        "vB8CsAQPDh0fDg0OCCAJDwZgBQ8N8AEDDw4wDA8FIAHvAfADAR8CYAsPCPALDA8EABEgBwEwCg8IIAHwAgLgAR8E8AcEDgtACw8IIAYOHwbwAQIL",
        "HwVQC+8C8A4DDQwQBh8C8AQLDwYEBvAVDQ8DEAn/AQ7wAQb/Cg7gAw8OMAIfMAUPCzAJDwfgAgYKLw0FAAyfCwIIDh8OCgYDsAEgBQ8MIAEAHwKg",
        "Dg8CwAEgHwIgAgEQBHABBgIQEcADDw4wDA8FMArfAcADEiECHwNhCw8IMQIDAfAEDA8EQAUPDgEgAh8C8BYNDwbwAQIJBwUDEBFABgwEMAEMHwjw",
        "AggfBUALDwSgDg8C8A0HLwUQDQ8J8AQLDwYgCg79AQ4M4A0PAxAHClkfaQoL8AERsAUPDVADEAEC4AMPDjACHwIgBQ8LMAkPB/ACAQYMHx0ZaAoO",
        "LwsF8AQFDwxAHwKgDg8C8AEfAiAL/wIJwAMPDjAMDwUwBg8NoALQDf8JBcADAUAMDwRADA8JQAkPCvAWCg8I8AEITw0KBwOwAQsfCPACBx8EMAsP",
        "BKAODwLwCwQMHw4FIAgfAvADCw8GIAr/AwzgDQ8DkA0PBPAXBg8MQAQOCvACAw8OMAM/DhwPDQMBEAkPBvAFAwofDANQBw4PDgkC8AYFDwxAHwKg",
        "Dg8C8AEfAiALDl0OH20OCcAEHzAMDwUwAh8C8AkN/wkFwI8EMAcPDgFAAh8C8AMLD/4BDwvwAQYICgwNTw4KBgOQCR8I8AIIDw4CIAsPDKsfA/AJ",
        "AwsvCQEwAw8MA/ADCw8GIAIBYAoPB2AR4A4PA5AIDwiAEfAMBg8MMAYfCgHwAQMPDjADCgsMDQ5fDAkMDwbwBwIKHwkBEAIMDw4IAfAIBQ8MQB8C",
        "oA4PAvABHwKgDA8H8AYDGQEgDA8FQA0PBvAJAgHwBgECAcAPHk0OBSADHwZgCw8J8AML/wMO8AcCBgoNPw0JA3AIHwfwAgsPDAEQDO8E8AcFCy8L",
        "A2AD8AULDwagAQ4PA/AIDv8JCPAMBw8MEAEKHwfwAwMPDpABAwYICw4/DQcC8AcEDQ8NAwYODwoC8AoGDwxA/wAD8AEfApAGDw3wDgwPBUAKDwnw",
        "MQGwCg8KcAUfAfACAgHwAgHwCwIFCQ4PDgOACwoB8AICDw4DEBHAEfAGCS8LA/APDA8HoAYPDfAJDi38BA0OCPAMCA8NEAsPDQTwBAQf8AADBwwv",
        "C/AJCS8OBfAMBg8NMAEPDr0ODwTwAAEfA4ACDg8D8A4NDwZACA8N8D8FAXABCgXwNwUEkAHwBQYC8BoBDAkC8BEMDQegAwoH8EAHDAsQAQbwBgQb",
        "AfACAggKAfAKBh8H8A0GDQzwFgIbA4ABF/APGgVABg8OAfD/8KkECfBuEfD/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8P/w//D/8P/w//BwCAsH8AQICwfwBwESAwLwCwELAfAAAhwNHg0J8BUBEgHwaAEiAfBjBxwB8BYLDw3wFwkPDPA0AfADAgHwBgoP",
        "CfAECw8I8AUDXw4H8AkNDwjwAAZvCvATDj8OBvAuEhHwAgECA/ANCF8NBvAABwsCIAECAfACARLwAAEGCQsdHn8eDQwLCAPwDAgf8BcKDwzwDRQC",
        "YAgPC/AYAgcBAAEMDQ4fDQkB0AINBFALBoAFDgsgBQwOB+AJ/wgH8AUGfwHwCAoPDgFAFQFgBAYDEQAFHwLwAAHwAAFvBPAoAwEgCf8HDPANDH8E",
        "0AMODw4GEAb/BgvgAw7/BgfwCwcPDvAXCQ8L8A0MDwhgBw8KIAIeHw4KAfAAFwQBgAcPCwAEbwvQCw8MQAUfDggCMAIKHwoBAAo/BNAI/wgH8AUF",
        "BgMCAQAGHwLwCAIfBzABHwLQDA8H4AIf7Q8KAwEAAw4PC9AGBPMKBAUBkAINCyAJ/wcM8A0GBAIBEAIMDwrQAgkvCQAGDw59Hw59DgvgCx8LBwUE",
        "oxQGCA4fAvAKBg8O8A0aBmAIDwrwDQsPB2AHDwogBR8eHwfwAA4vDgoHBAEwDA8IAAQGBAMSCB8DwAMfBDADDj8JAhAMDw0EEAsfCQgPCtAIDwnw",
        "BAsPB/ALAx8D8AkJDwxAHwLQBw8K4AH/AggwBQ8OwAH/DgOQCR8JEBIBcAsPCIABAvAUBQ8O8AACCx8MApAMDwXwCQ4PCfADAg4PB+AFGgFgBg8O",
        "8A0fB2AIDwogBA4vDgsC8AILDwdgBw8KIBEgCQ8J4AEMfwwIBQMfA3AODwfQCg8KQAoPGA4fChMHIAkfBRAODwHACA8J8AQLDwfwCwMfA6ABwAMf",
        "AjAfrQUgBA8N4AEfUAsPBkAHDwgwAR8DsAH/DgOgCh8HsAsPCPAfAR8D8AEGDg8NAoAMDwXwCQ4PBfAECg8K4AcfAWAGDw4gBh0OHw0G8AIODwdg",
        "CA8KIAhfCvACCw8HYAcPCnAHDwnwAQgfFAcKDU8MgAoPCtAEDw4BMAoPBwABBg0fCwEQBB8FIAsPBMAIDwnwBAsPB8ABCgmgAx8DoAsJAbANDwYw",
        "Dr8EIAEfAdABH1ALDwZABw8IQA0PBcADAaAHH7ABAgGwCx8DoAsPCPAGAwoE8AcNDwXwAgMNDw0CcAwPBfAJDg8E8AQHDw3gBh9wBg8OIApvA/AB",
        "DQ8GYAgPCiAUAhEKDwzwAgsPB2AHDwpwBw8J8AIKDw0BIAEFCR8HgAcPDOAODwUwCg8HMAYNDwIQDA8IMAgOBMAIDwnwBAsPB8AKHwSQAx8DkAIf",
        "B7AJDwswDg8CcAwPBDAODwPQAR9QCw8GQAcPCEALDwfwCgcf8AsBDQ8MoAsPCPAGBx8NCAPwBAsPCPADAg0PDAFgDA8F8AkODwTwBAUf4AUfcAYP",
        "DiAHBQMSBB8G8AENDwZgCA8KcAYPDPACCw8HYAcPCnAHDwnwAgENDwlAAx8BgAQPDuAKDwgwCg8HQAEHAgAFDw0BMAQC0AkPCfAECw8HwAIODw2Q",
        "Ax8DkAcfArAEDw4wDg8CcAwPBDAMDwTQAR9QCw8GQAcPCEAJDwjwCgcf8AwDHweQCw8I8AYIDj8MBwHwAQkPCvAEAg4PCWAMDwXwCQ4PBPAEBB8C",
        "0AUfcAYPDoANDwfwAQ0PBmAIDwpwBg8M8AILDwdgBw8KcAcPCfADAx8DMAkPCpACHwHQBg8LMAoPB4ANDwbwBQkf/gQfB9AFHwaAAx8DkAwPC8AB",
        "HwIgDg8CcAwPBDALDwbQAR9QCw8GQAcPCUAHDwrwCgcf8A0HHwKACw8I8AgDBww/CgPgBw8M8AUEHwYBQAwPBVAR8AEODwTwBAIOCAHQBR9wBg8O",
        "gA0PB/ABDQ8GYAgPCnAGDwzwAgsPB2AHDwpwBw8J8AQIDwwgAQ4PA5ABHwPQAw8OMAoPB3ADDw4B8AUK/wgI4AsPDYADHwOAAh8F0A0PBSAODwJw",
        "DA8EMAoPB9ACHwFACw8GQAcPCkAGDwvwCgcf8A4MDwuACw8I8AsFTwwGwAUPDvAGB/8CB/ABDg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAC",
        "Cw+OH44PCvAFDQ8HEAgPC7AODwXQAR8BIAoPB3AIDwnwBgIB8AYBAuADHwZwAx8DgAgPDeAKDwggDg8CcAwPBDAJDwjgElALDwZAAgQDQAUPDfAK",
        "Bx/wDgQfBHALDwjwCwQPDgIIDh8GsAMfAfAGCx/MHQfwAQ4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwAgz/BgvwBQQPDgIACQ8FsAwPBuAf",
        "AyAKDwdwDA8F8DAKDwxwAx8DgA4PCOAIDwogDg+NHwQwCA8K8AcLDQbABA8O8AoHH/APCw8LcAsPCPALBA8OIAYMBrACHwLwBgIfA/AQDg8E8BYF",
        "H3AGDw6ADQ8H8AENDwZgCA8KcAYPDPACEXAHDwqQAfAGCg8KEALACw8H4A0PBCAKDwdgAh8B8DAEHwNgAx8DcAUfAuAHDwsgzwUwBw8K8AEB8AUD",
        "HwHwCQcf8A8EHwNgCw8I8AsEDw5AAbABHwTwBwkPC/AQDg8E8BYFH3AGDw6ADQ8H8AENDwZgCA8KcAYPDPAMBw8K8BECHwTgCg8I4AwPBSAKDw5t",
        "Dh9eHwbwARHwABHwBA0PCGADHwNwDA8L8AAFDw0gAaARMAYPC/ABCf8IAvAJBx/wEAwPCmALDwhQEQLwAgQPDvADHwXwBwEODwPwDw4PBPAWBR9w",
        "Bg8OgA0PB/ABDQ8GYAgPCnAGDwzwBQIBQAcPClABAvAKCA8M4AkPCeALDwcgCv8EBvABB/8CBfAEBw8OYAMfA2ADHwXwAAQPDvAFBg8M8AEI/wgE",
        "8AkHH/AQBv8EC/ACBA8O8AMNDwbADB18Dg8OzB0O4A4PBPAWBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDwzwBQ7/AA7wAxYFBAIBAAEODwbQCA8K4AsP",
        "ByAKDwdgCg8HYBHwAQb/AgTwBAIfBFADHwNgCg8N8AECH/AFBQ8N8AEHDwrwIAcf8BABDv8DC/ACBA8OYBGQDA8HwAz/DeAODw1cuwwNA/ABBR9w",
        "Bg8OgA0PB/ABDQ8GYAgPCnAGDwzwBQ0PDLsMDw3wA28eDw4BwAcPC+AKDwggCg8HYAsPBfAKBg8L0A0PBPAFDA8IUAMfA1ACHwbwAQEf/gUfDvAB",
        "Bw8K8CAHH/ARCQ8M8AABAvACBA8OYAjPCcACAZAODwTAAQPgDv8GA/ABBR9wBg8OgA0PB/ABDQ8GYAgPCnAGDw3wBQ0PA7ADDw3wAgINHw0MDU8H",
        "wAYPDOAJDwkgCg8HYA0PBPAKBg8L0A0PBPAFCA8MUAMfA1AIDw4B8AEB/wrwAQcPCqAEDg0MCQLwDwcf8BECHwLwEwQPDmADzwrwCQsPB/AODg8J",
        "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",
        "/w4J0AUPC0APDrACDw3wAAkvBiADDg8IEAMNDwsBEAIfAvALCg8ZDwfwFAovCvAJCv8MC8ACHwEwDg8DBv8CAqABDg8CIAgPCPABBwbQDg8CIAsP",
        "BHAi8AMC/w4CoAECAfAJEfAJCQ8K8AsMH24fLh9+Hw3wAR8BEBIBMA0PBoABAgGQAgEwAg8OQAQPDEAEDw1AAQLQBQ8LQA8OsAIPDfABDB8GMAYP",
        "DQEADA8JQAsPCPALBg8NDg8B8AgDApEHLwWhAgOwCv8MC9ALDwYwCw8GEVALDwdgAsAJDwcgBQ8LAAQIBgUDAoABDg8GwAkPByAJDwYBDx69Hg8B",
        "kAL/DgLwMgkPCvALDP8KDfABHwEQCv8EBfAAAg8OQAQPDEAEDw3wBQUPCzAB/wAN8AEDHwdADA8JAAEFUAUPDgHwCgMvC/AJDv8MDrACEQPwCAEC",
        "0AcPCzAIDwlwCw8H8AUEDwwgAg8NAAlfDgwKCQcFAgAHDw4BwAUPCyAGDwkB/wIBoAIBsAwPB6ABAvAzCQ8K8AsBgA0PBMABAvABHwEQCv8EBfAA",
        "Ag8OQAQPDEAEDw3wBQUPCzACDRyrHA3wAgcPDgEwAx8DgA0PBvALLwbwCQ7/DA7QBw8OCwgD8AAEDAXwAQIfASAFDwxwDA8H8AUBHwEgHwEJHw4M",
        "Dq8H0AEPDiAEDwsAAlAJDwdgAvAKDA8H8A4B8AIB8AQBAgFgCQ8KcAEC8AsMDwZgCAzwAgECARAfAQABAgHwAhHwAAIPDkAEDwxABA8N8AEBAgEA",
        "BQ8LAAEC8BYMDwlACM8M0AIBoA0fApABErACAaAODwWwAQLAAQxPDQgBkAEGDR8K8AINDwQgAw8NcA0PCfAGCw8FIA0PAwAEHwIQAQIEBggJCw4P",
        "DfAADA8DEAIPDXAJDwfwEg0PCPAKEhALH94fCBASAeAD/wYB8AoKDwdAAQsfBPABBY8K8BESAQACDw5ABA8MQAQPDRABErAGfw4R8AEBAvABAx8D",
        "MAENDw59HgTQDP8MC/AJDA8H8A4DBgoOHw4FYAIJDh8OCALwAgkPCCACH3AOHwnwBQcPCSALDwUQCQ8KcAIODwXAARAJDwcgDw5wCQ8H8BINHwoC",
        "8AcBHwIAC/8CCBAODwTAEgP/BgES0AYHAmAKDwgwBw4PDQQgARewBQ8OHR8NHgrwEQz/CgmwBg8ODQ4fDQ4NB/8EAvABCQ8MQAYPDPAJDP8MC/AJ",
        "Cg8I8BIEDB8JMAULLwsF8AIDAQAFDwwwHwJwBA4PCfABAwIAAw8NIAkPBhACHwJgCg8LwAIfHg8+H3AJDwfwEgYHDR8H8AcfAgAR8AAREA4PA7AB",
        "HwIB8AQBAh8BwA4PBGAJDwkgBh8JATADDw7wAR8B8BQMDh18DR+MHQ4J8AAFDwsgBw08HzwNH0wNAvABAh8FMAEODwTwCBSjCg8LsxTwCQoPCfAU",
        "Bx8IAggOHw0IAvAEvwSAAw4PCfAADp8IIAkPCVAFDw4CwAKvAmAJDwfwFAEIHwwD8AUfAvAHDg8DwB8B8AYCH9ANDwRgCg8LMAYCUAMPDvABHwHw",
        "IAQPDPANBQ8LcAYPCUANDwPwCAoPDEAJDwvwFQgPC/AXCQ8K8BUEPw4KBPAHDx4NHw4tHgaQAw4PB+AuDQ4PDh0eCSADHwIwAg4PBtABBAEAAR8B",
        "EAEDEQMBMAkPB0ACBPAPAwwfBvAEHwLwBw4PA8AfAfAGAh/QDQ8EYAECAbADDw3wAR8B8CAEDwzwDQUPC3ANDwNABQ8L8AECAUADBlADBaABAgHw",
        "CAgPC/AXCQ8K8BYHHwcB8AkBIAoPB/ABBB8F0AEgCQ8IgAsPCDAMDwvwBA4PA0AC7w3wEQgfCfADHwLwBw4PA8AfAfAGAh/QDQ8E8AYDDw3wAR8B",
        "MAIRsBEC8AoEDwzwDQUPCzARAAUPDGANDwMQAcD/DgPwCAcPDPALEgGACA8KkBEC4AsefR8OjR4L8AIHDwrwAggPDgLwAQYPCoAFDw4gAgsOAfAE",
        "DA8FQAIOHSwODw48LfASBR8LAfAB/wwDwP8M0A0f/gcPDvABHwEwC/8AC+ABHBsKCQgHBgUHDwzwDQUPCzAO/wIDsP8OA/AIBw8N8AsJ/woK4Av/",
        "CAvwAgUPDVABAgGAAQwPC/ABAw8NkA4PBjAB8AUKDwewCQ8H8AcBAgHwAAQODwwB4AEfrh++DwSwAf8MAcAO/woO8AABHwEwC/8AC+AHzw4NCwkH",
        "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",
        "CPABDQ8G8AEBCx8DDA8G0AwPBvAABw8LMAgPCHAIDwkwCg8I0AkPBzAFDwoQCQ8IUAUPDfABBg8IIA0PAgoeDw08Hw1MHw0OC9AFDR8GMBEQATAC",
        "DB8LA/AADQ8FIAUODw4EQAYPClACH7AEHwwBAh8BgAcPDPAKDg8D0AQMDwUABw8K8AEHDwlgDA8FcAUPDPAIDA8N8BQMDwgAAQ4PBkABDg8G8AQG",
        "DwtQCw8GQAIfAggPDPADAv8GAfADCv8FBvACAQwPDg0PBtAMDwbwAAcPCzAIDwhwCA8JMAoPCNAJDwcwBQ8KEAcPClAFDw3wAQYPCCANDwIQCQ8F",
        "MAwPAkANDwHwAQEJHwmgBA4PDQTwAg0PBTACDB8HMAYPClACH8AIHwwCHwEAEVAHDwxgEfABDg8D8AAGAgAGDwzwAQcPCWAJDwhwBQ8N0BMCYQQf",
        "B8ECE/ADBg8OAAcPDGAHDw4B8AMGDw5cDg8GQAgPCgABDg8D8AIB/wbwBAv/BQfwAwIN/wQH8AAHDwswCA8IcAgPCTAKDwjQCQ8HMAUPChAGDwtQ",
        "BQ8N8AEGDwggDQ8CEAkPBTAKDwRADQ8B8AMEDg8LgAYfCQHwAw0PBVAJHwggBg8KUAIf0AYfDB8BAAT/AgXwAQ4PA8AYMAUPDPABBw8JYAYPC3AE",
        "Dw3QDf8MDfADAR8EDg8DcA0PCPADBp8GQA0PBBAJDwnwAgEfBPEABB/wAAQMBwLwGwMO/wMI8AAHDwswCA8IcAgPCTAKDwjQCQ8HMAUPChAEDw1Q",
        "BQ8N8AEGDwggDQ8CEAkPBTAIDwVADQ8B8AQDDg8KYAUfBfAFDQ8FYAYfCBAGDwpQAh/gBT8BAAQfTi9eHwXwAQ4PA6AEDR8DIAQPDfABBw8JYAQP",
        "DnAEDw7QDf8MDfAECw8ODwuABR8C8AIGDwtQCw8GMAMPDiADDw4B8AIfA/AAAx/gAQ0vDAbwGgcfA+AR8AAHDwswCA8OfQ4PCTAKDwjQCQ8HMAUP",
        "ChADDw5QBQ8N8AEGDwggDQ8CEAkPBTAHDwdADQ8BwAMBUAINDwlABR8EYAEDwA0PBXAEHwcABg8KUAIf8AAGLwEQAVAHDwxgEfABDg8DgAMLHw4H",
        "ASAEDw3wAQcPCWACH44f0AIBoAYPDbABAvAEBz+eHwnwAgYPC1ALDwYwCA8JMAwPBvACHwPwAAMf8AEECQ4fDgaAAx0OHw4J8AgMDwvwEQcPCzAJ",
        "vwowCg8I0AkPBzAFDwoQAg8OUAUPDfABBg8IIA0PAhAJDwUwBg8IQA0PAcD/DQ7ADQ8FgAUfBAYPClACH/ABBx8DgAcPDPAKDg8DIAQgBAsvCQFA",
        "Aw8O8AEHDwlwz/ALBg8N8BID7w4D8AIGDwtQCw8GMAwPBTAIDwrwAh8D8AADH/ADAQgOHwsBYAZvCfAHAx8E8BAHDwswEaABMAoPCNAJDwcwBQ8K",
        "EAEfUAUPDSABEqAGDwggDQ8CEAkPBTAGDwlADQ8BwA8OjQ4PDn0fPR7ADQ8FkAcPDQcPClACH/ABAh8NAXAHDwzwCg4PAxAGDwgABy8JAmADH/AB",
        "Bw8JcA0PBIAB8AsGDw3wEw4PBaAR8AMGDwtQCw8GIAEfATADDw7wAh8D8AADH/AFAQofDQJQBAUCAQABCB8B8AcJDwzwEAcPC/AGCg8I0AkPBzAF",
        "DwoQAf8ACaAGDwggDQ8CEAkPBTAFDwlADQ8B8AgEDw4DUAsPCvADDQ8FoAsPDg8KUAIf8AEDLwhwBw8M8AURIA4PAxAJHwUBDAgCgAMfwAEgBw8J",
        "cAsPBvAVBg8N8BMMDwjwEAYPC1ALDwYgBA8MUA0PBPABHwPwAAMf8AcFHw0BsA0PBvAHAx8D8A8HDwvwBgoPCNAJDwcwBQ8KIP8ACaAGDwggDQ8C",
        "EAkPBTAFDwlADQ8B8AkGDw0BMAQOC/AEDQ8FAAIBcAEOHwowEQIf8AEBAwQfA2AHDwzwBQYfHh8eDxoPDgKwAx/ADD4PLg8FMAsPBvAVBg8N8BMJ",
        "DwrwEAYPDlwODwYgBw8JUAkPCPABHwPwAAMf8AgEDg8MsAoPCfAICw8K8A8HDwsQAfAAARAKDwjQCQ8HMAUPCiAfAaABEqAGDwggDQ8CBQIJ/wAC",
        "4AoMiw4MBAmLDAfgDQ8FAP8EBwIf8AQIDwxgCA8N8AUGjwoBDA8KsAIfwAyPBTAKDwfwFQYPDfATBw8N8BAGnwYgCQ8HUAYPC/ABHwPwAAMf8AkE",
        "HwegBg8L8AgFHwHwDgcPCxAOD94fAwAKDwjQCQ8HMAUPCiAfAfAJBg8IIA0PBw8NCw1MDR9cDQLgDJ8CEAqfCOANDwUADq0ODw49DgcCH/AEAQ0P",
        "BVAGGvAFESAODwMAEQADHwSgAh/AAgEQBw8JEAIBMAoPB/ALAgFwBg8NgAECAdACAWAFH/AAAQLQBg8LUAsPBiAMDwRQAw8O8AEfA/AAAx/wCgcP",
        "DgKQBA8O4BNyDg8H4gMEwAcPCxAO/wEDAAoPCNAJDwcwBQ8KIB8C8AkGDwggDQ8DCw8OAlAMDwfwBgsPBFANDwEQCg8FUAgPCOANDwXABg8KUAIf",
        "8AUFDw3wEw4PA0AIDwygAh/wAQcPCRABAgEgCg8HkAEC0AL/CAbQ/w4CwAYPC1ALDwYgDQ8DUAEfAvAAHwPwAAMf8AsNDwiQAh8B0Av/DA7ABw8L",
        "EALwAAEQCg8I0AkPBzAFDwogHwLwCQYPCCANDwIACQ8OAkACDg8E8AULDwRQDQ8BEAoPBVAIDwfgDQ8FwAYPClACH8ACEVAMDwfgEQLwAA4PA0AB",
        "Du8B8AAHDwkQB/8EAsAC/wgG0P8OAsAGDwtQCw8GABEfAWANDwXwAB8D8AADH/ALBw8OkAEfA9AL/wwOwAcPC/AGCg8I0AkPBzAFDwoQAR8C8AkG",
        "DwggDQ8CEAkPDQFABg8N8AULDwRQDQ8BEAoPBVAIDwfgDQ8FwAYPC1ACH8AL/w3wAA4PA1AI7wHwAAcPCRAH/wQC0AGABg8NkBHQAxFgDg8F0BED",
        "AcAGDwtQCw8GAd8H8AAfA/AAAx/wCwEfBJAfBNACAYAMDwjQAQLACA8L8AYKDwjQCQ8HMAYPChABHwLwCQcPCCANDwIgCw8LUAwPCPAECw8EUA0P",
        "ARAKDwVQCA8H4A0PBcAHDgtQAh/AC/8N8AAODwNQAh8DgBEC8AEHDwkQEWAEDQVwAvAJBg8N8BQNDwbwDwYPC1ALDwYB3wngAR8E8QAEH/ABEYAM",
        "DweQDg8F8AkHDwzwDQgPC/AGCg8J0Ap/ChABHw0KCAYEAfAEBw8OLR8CIAENDwZABB8C8AMLDwRQDQ8BEAoPBVAIDwfgDQ8F8AYCHwGwAgFwBw8N",
        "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",
        "Hw59Dh99DgfwAAQO/wcI8AAHDwuADQ8IkAoPCPAADA+OH44PDvADBAdQCA8I8BADEAEOHwhQH/AIDg8FYAYPDnACHwHwAgQfCtAKHwTwBAEDAhAf",
        "EBVQCw8FIAwPBLAGBCMJDwszBw8NEAEfAVAODwPQCh8D8AMfAuAHDwsgCR8IgAoPDPAPCA8L8BABDg8JMAgPCjABDQ8L8AUJHwVgAQwPCfAKAg0P",
        "DQJgAQ0PCWAR8AAHDwuACg8IkAoPCPAADf8H8AMNDwZAAw8M8A8FDwYQBh9uH24PBeAODwVgBg8OcAIfAfADBx8FsAYfB/ABC3wffAoACw8FIAwP",
        "BLDfDRABHwFQDg8E0AEMDwzwAx8D4AcPCzAKBJADHwXwDggPC5ECA/AECQ8OATAIDwpAAx8G8AUHHwVgAQwPCvAKAQwPDQFgAg4PBvAIBw8MgQgP",
        "CpELDwnwAAGABA8MkAHwAggfAgABMA4PAsAB4AEODwwgDP8CBeAODwVgBg8OcAIfAfAECg8OApACDg8K8AIM/wILAAsPBSAMDwSwDx4dDh89LhAB",
        "HwFQDg8E4AIfB/ACDg8E4AcPC/ABCg8N8A4IzwzwAwQfBkAIDwpQCA8OAfAFBx8EYAIODwjwCgENDwwBYAQfA/AHB/8KCfAKBA8M8AwEHwcABC8e",
        "L64vBNALDw4DIAQPDgFABg8LQAECAeAODwVgBg8OcAIfAfAEAQ4PCpALDw0B8AIRYB9gEQALDwUgDA8EsAEwBQ8MgAKvBPAACA8OAvABDQ8F4AcP",
        "C/ABBA8KAfANCM8M8AIBDg8KUAgPClABDQ8J8AYIDw4CYAQfBvAKAg4PCXAIDw0B8AYI/woK8AoEDwzwCwIODwsQBP8GBMAIHwVACw8JQAsPBfAH",
        "Dg8FYAYPDnACHwLwBQYfA3AEHwTwDB+QCw8FIAwPBPABBA8MgAOvBfABDR/+AR8F4AgPC/ACA/APCA8LkAEC8AILDw0BUAgPCmAGHwLwBgsPDn0v",
        "BPAKBR8FYAENDwnwBiGAAw8OoBHAArAEDwywAQKwAQ0PDQEQAQIBIAIPDrABAgGwBh8IUAMfAiACDw4B8AcfBWAGDw5wAx8D8AYLDwtwDA8K8AYJ",
        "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",
        "A/AVAQ0PDPAPCg8H8BEK/w4IsAT/CgTwAAcPCnAMDwfwPgEfA/AYCR8H8A0GDw4BcA0PBoABBNABBw4fCgGwBQ4fDATwAgQfAiAHDwqwBg8L8DUO",
        "DwfwFx8F8BcFHwbwDgkPCfECA9ARIAoPCVAJDwhQAw8OMBGwBf8KBfAABQ8McA4PCPA/Dg8F8BgIHwbwDgwPB3AODwVQFPADAgsfDQKAAQofDgbw",
        "BQsPCCAHDwqwBg8L8DUODwfwFx8F8BgMDw4B8A0H/wXwAwoPCVAJDwhQAw8O8AIhgAYPDZAh8AADDw5wGQbwPw0PBvAYBx8E8A4FDw4BYB8EQAMO",
        "DwTwBAYfDgVgAg0fCQHwBgUPDiAHDwqwBg8L8AECEfACEQLwDA4PB/AXHwXwCgMCAaADHweAAQID8AEG/wXwAwoPCVAJDwhQAw8O8A4GDw3wDQEf",
        "AfAWAgHwBAEC8AsLDwjwGAUfA/APDQ8HUAEfAzABDQ8NAvAFAgwfCEAEDg8NBPAJDg8FEAcPCrAGDwvwAAL/CALwCw4PB/AKBAOiHwayAwSgAf8N",
        "DvABBQ8M8AIC8AMKDwlQCQ8IUAMPDvAOBg8N8A4ODwQR8BQK/wYO8AABBANyCw8KshPwCgQfAvAPBw8NUAEfAiACDQ8NAvAHAQofCCAEDg8LAfAK",
        "CQ8LEAcPCrAGDwzwAAL/CALwCx8I8Ar/DQ6gAf8NDvABBA8N8BYKDwlQCg8JUAMf8A4GDw3wDg1vDh0MCwoJBwYDAfAGCv8GDvAAA/8KCfAKBB8C",
        "8A8BHwVAAh8CEAINDw0C8AoJHwgAAw4PCvAMBB8BAAf/AAzwAAEGJPMAJAYB8AoBHwnwCv8NDrAEAvEKAgPwAQQf8BYLDwlQCw8KUAQfAfANBg8N",
        "8A4M/wIMCgXwAxMS8QESBPAAA/8KCfAKBB8D8BALDwpAAh8CAAEODwwB8AwIHwgODwrwDg4PBgAID94PDfA0Ah8K8AoCAfAKAQLwKwMfAfAVDA8L",
        "UAwPC1AFHwLwDQcPDvAOEyITFBUGBwkKDA4/BfAsAgHwBiHwCgUfA/AQBx8BMAQfAxAGCgHwDgovC/APCg8LAAHwAAHwNAETAvBjAx8D8BUICQdQ",
        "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",
        "ARAEHw4B8AcEHwJABw8NYAUPDQHwBw4PC2ACHwjwCQ0PB/AbCR8E8BIDHwnwFgULDx0OCQTwuwMfC/AVDg8IEAcfAfAXDA8GIAIfAfALBR8NBBAM",
        "DwEABQ4fBfAJDQ8JMAENDwhwCA8M8AcKHwVQCx8E8AkODwjwGwIfDPASCx8D8BQDDg8OBAwIBx8M8LoEHwzwFR8JEAgfAvAXCg8IMA4PBPAMCC8M",
        "CQ0PCQwvCPAKBR8JAwEEDA8OAYALDwnwBgIOHwoFAwQGDR8I8AofCfAcCB8G8BAFHwnwFgsNAgAOCgAEDgfwugQfDfAUAR8KEAkfA/AXBw8LMAwP",
        "BvANBQ1/DgbwDAhfDgSQAQ0PB/AGAw1/CfAKAR8K8BwBDg8N8BAMDw4B8BYRAAIPDRAC8LsGHw7wFAIfDBAKHwTwFwUPDTAKDwnwDwUICw4PCwkF",
        "AfAOBAoNDgwJAbACDgbwBwEGCw0PDQsJAvALAh8M8B0FCgHwEAEJBvAaBR8B8P/wMwwPAfAlAfD/8PQGB/D/8P/w//D/8P/w//D/8P/w//D/8P/w",
        "//D/8P/w//D/8Kg=",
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

local function pill_sprite(size,radius)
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

function View:button(parent,name,color,call,sprite)
    local root,graphic=image(parent,name,color,sprite or self.pill)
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
    self.pill=pill_sprite(32,15)
    self.capsule=pill_sprite(64,28)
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
    panel.hit=self:button(body,"quench",gold,self.actions.tap,self.capsule)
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
    self.notice.root:SetActive(false)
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

View.parts = { image=image, label=label, place=place, screen=screen }

return View
end)()
local ClawView = (function()
local registry = WorldRegistry
local parts = WorkshopView.parts
local U = CS.UnityEngine

local ClawView = {}
ClawView.__index = ClawView
local d = registry.hud.touch_target_px
local cream, dark = U.Color(1,.96,.90,1), U.Color(.31,.18,.24,1)
local peach, pressed = U.Color(1,.68,.76,.97), U.Color(1,.85,.60,1)
local shade, gold = U.Color(.27,.17,.25,.88), U.Color(1,.81,.52,1)
local directions = {
    {name="up",text="上",x=0,z=1,keys={U.KeyCode.W,U.KeyCode.UpArrow}},
    {name="left",text="左",x=-1,z=0,keys={U.KeyCode.A,U.KeyCode.LeftArrow}},
    {name="down",text="下",x=0,z=-1,keys={U.KeyCode.S,U.KeyCode.DownArrow}},
    {name="right",text="右",x=1,z=0,keys={U.KeyCode.D,U.KeyCode.RightArrow}},
}

local function button(base,entry,title,x,y,width,height,foreground)
    parts.place(entry.root,x,y,width,height)
    base:text(entry.label,title,4,0,width-8,height,22,foreground or dark)
end

function ClawView.new(base, actions)
    local self=setmetatable({base=base,actions=actions},ClawView)
    self.prompt=base:button(base.root,"start_claw",peach,actions.begin)
    self.summon=base:button(base.root,"pet_summon",peach,actions.summon)
    self.prompt.root:SetActive(false)
    self.summon.root:SetActive(false)
    return self
end

function ClawView:entry(show,text)
    local s=parts.screen()
    self.prompt.root:SetActive(show and s~=nil and not self.panel)
    if not self.prompt.root.activeSelf then return end
    local width=math.min(295,s.lane-10)
    button(self.base,self.prompt,text,s.center-width/2,s.bottom-d-17,width,d)
end

function ClawView:pet(id,equipped,show)
    local s=parts.screen()
    self.summon.root:SetActive(show and id~=nil and s~=nil and not self.panel)
    if not self.summon.root.activeSelf then return end
    local width=math.min(174,s.w*.27)
    local title=(equipped and "收起 " or "召唤 ")..registry.items[id].name
    button(self.base,self.summon,title,s.right-width-12,s.top+11,width,d)
end

function ClawView:open()
    if not parts.screen() then return false end
    self:close()
    local base=self.base
    local root=parts.image(base.root,"claw_panel",U.Color.clear)
    local panel={root=root,arrows={}}
    self.panel=panel
    for i, spec in ipairs(directions) do
        local graphic,glyph=parts.image(root,"aim_"..spec.name,peach,base.pill)
        panel.arrows[i]={root=graphic,graphic=glyph,label=parts.label(graphic,"label")}
    end
    panel.grab=base:button(root,"claw_grab",gold,self.actions.grab,base.capsule)
    panel.exit=base:button(root,"claw_exit",peach,self.actions.exit)
    panel.status=parts.image(root,"status",shade,base.pill)
    panel.timer=parts.label(panel.status,"timer")
    panel.stock=parts.label(panel.status,"stock")
    panel.cost=parts.label(panel.status,"cost")
    self.prompt.root:SetActive(false)
    self.summon.root:SetActive(false)
    return true
end

function ClawView:render(seconds,count,fee,aiming)
    local s,panel=parts.screen(),self.panel
    if not s or not panel then return false end
    local base=self.base
    local left,right=s.center-s.lane/2,s.center+s.lane/2
    local gap=6
    local y=s.bottom-13-d
    local open_layout=s.lane>=350
    local pad_width=open_layout and 3*d+2*gap or 2*d+gap
    local cross=open_layout and {{1,1},{0,0},{1,0},{2,0}}
        or {{0,1},{0,0},{1,0},{1,1}}
    for i,arrow in ipairs(panel.arrows) do
        local xy=cross[i]
        button(base,arrow,directions[i].text,left+xy[1]*(d+gap),y-xy[2]*(d+gap),d,d)
        arrow.root:SetActive(aiming)
    end
    local w=math.min(102,open_layout and (right-left-pad_width-18)/2 or right-left-pad_width-8)
    local grab_x=right-w-(open_layout and (w+gap) or 0)
    button(base,panel.grab,"抓取",grab_x,y,w,d)
    panel.grab.root:SetActive(aiming)
    panel.grab.button.interactable=aiming
    button(base,panel.exit,"退出",right-w,y-(open_layout and 0 or d+gap),w,d)
    local stat_width=math.min(178,s.w*.28)
    parts.place(panel.status,s.right-stat_width-12,s.top+13,stat_width,97)
    base:text(panel.timer,aiming and string.format("瞄准 %02d 秒",seconds) or "抓取中",6,5,stat_width-12,35,25,gold)
    base:text(panel.stock,string.format("箱内 %d / 8",count),6,42,stat_width-12,21,18,cream)
    base:text(panel.cost,fee,6,68,stat_width-12,20,16,cream)
    return true
end

local function over(entry,position)
    return U.RectTransformUtility.RectangleContainsScreenPoint(entry.root.transform,position)
end

function ClawView:direction()
    if not self.panel then return 0,0 end
    local Input=U.Input
    local pointers={}
    for i=0,Input.touchCount-1 do
        local touch=Input.GetTouch(i)
        if touch.phase~=U.TouchPhase.Ended and touch.phase~=U.TouchPhase.Canceled then
            pointers[#pointers+1]=touch.position
        end
    end
    if Input.touchCount==0 and Input.GetMouseButton(0) then
        local mouse=Input.mousePosition
        pointers[1]=U.Vector2(mouse.x,mouse.y)
    end
    local x,z=0,0
    for i,entry in ipairs(self.panel.arrows) do
        local spec=directions[i]
        local held=Input.GetKey(spec.keys[1]) or Input.GetKey(spec.keys[2])
        for _,position in ipairs(pointers) do
            if over(entry,position) then held=true break end
        end
        entry.graphic.color=held and pressed or peach
        if held then x,z=x+spec.x,z+spec.z end
    end
    local length=math.max(1,math.sqrt(x*x+z*z))
    return x/length,z/length
end

function ClawView:close()
    local panel=self.panel
    self.panel=nil
    if panel then
        panel.root:SetActive(false)
        U.Object.Destroy(panel.root)
    end
end

return ClawView
end)()
local ClawRuntime = (function()
local registry = WorldRegistry
local PlayerState = SharedPlayerState
local Claw = ClawRules
local View = ClawView
local Lifetime = SharedLifetime
local U = CS.UnityEngine
local Camera = CS.DouyinCameraService
local logger = require("official.core.logger").create("star-cat-claw")
local rules = registry.gameplay.claw
local Runtime = {}
Runtime.__index = Runtime

local function lerp(a,b,t) return a+(b-a)*t end
local function clamp(t) return math.max(0,math.min(1,t)) end
local function smooth(t)
    t=clamp(t)
    return t*t*(3-2*t)
end

local function distance(a,b)
    return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2
end

local function local_position(obj,x,y,z)
    obj.localPosition=U.Vector3(x,y,z)
end

local function require_node(parent,name)
    return assert(parent:Find(name),"Star cat claw is missing "..name)
end

function Runtime.new(station,base,access)
    local model=require_node(station,"星猫抓娃娃机")
    if not model:Find("claw_head") then model=require_node(model,"star_cat_claw") end
    local head=require_node(model,"claw_head")
    local self=setmetatable({
        station=station,model=model,base=base,access=access,head=head,
        cable=require_node(model,"claw_cable"),bridge=require_node(model,"claw_bridge"),
        marker=require_node(model,"claw_aim"),balls={},pets={},
        left=require_node(head,"pinch_left"),right=require_node(head,"pinch_right"),
        started_at=0,status_at=0,
    },Runtime)
    for index=1,rules.pool_size do
        local prize=require_node(model,string.format("prize_%02d",index))
        self.balls[index]=prize
        local id=Claw.species(index)
        self.pets[id]=require_node(prize,"pet")
    end
    self.view=View.new(base,{
        begin=function(now) self:guard(self.enter,now) end,
        grab=function(now) self:guard(self.grab,now) end,
        exit=function(now) self:guard(self.leave,now) end,
        summon=function(now) self:guard(self.summon,now) end,
    })
    self.marker.gameObject:SetActive(false)
    local ok=pcall(function()
        local lamp=Lifetime.keep(U.GameObject("star_cat_display_light"))
        lamp.transform:SetParent(model,false)
        local_position(lamp.transform,0,3.10,-.24)
        local light=lamp:AddComponent(typeof(U.Light))
        light.type,light.range,light.intensity=U.LightType.Point,2.65,1.16
        light.color=U.Color(1,.76,.52,1)
    end)
    if not ok then logger:warnOnce("display_light","Cabinet warm emissive trim is active") end
    return self
end

function Runtime:guard(handler,...)
    local ok,error_text=pcall(handler,self,...)
    if not ok then
        logger:warnOnce("interaction",tostring(error_text))
        self:leave(U.Time.realtimeSinceStartup)
        return false
    end
    return true
end

function Runtime:room()
    return self.access.room()
end

function Runtime:notice(text,now)
    self.base:notify(text,now)
end

function Runtime:enter(now)
    if self.session or self.cancel_ticket or not self.access.available() then return end
    local actor=self.access.actor()
    if not actor or not actor.isLocal or not actor:IsGrounded() or not actor:CanMove()
        or distance(actor.position,self.station.position)>rules.radius^2
        or Camera.IsPhotographMode() then return end
    local room=self:room()
    if not room then return self:notice("机器连接中",now) end
    local state,player,stamp=room.ReadClawRoom()
    if not state or not stamp or player==nil then return self:notice("机器连接中",now) end
    if state.round then return self:notice("有人正在抓取",now) end
    local profile=self.access.profile()
    local fee,reason=Claw.quote(profile,stamp)
    if not fee then
        return self:notice(reason=="missing_coins" and "免费次数用完 需要5星光币" or "背包正在加载",now)
    end
    local ticket=string.format("%d.%d",math.floor(stamp),math.random(1,999999999))
    self.session={
        ticket=ticket,player=player,actor=actor,stand=actor.position,
        deadline=now+2.65,next_send=now+.38,x=0,z=0,
        fee=fee=="free" and ("免费剩余 "..reason.." 次") or "本局 5 星光币",
    }
    room.RequestClaw("open",ticket,0,0)
    self.view:entry(false)
end

function Runtime:open_camera()
    local main=Camera.GetCamera()
    if not Lifetime.alive(main) then return end
    local object=U.GameObject("star_cat_aim_camera")
    self.camera=object
    object:SetActive(false)
    local camera=object:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.depth=main.depth+1
    camera.rect=U.Rect(0,0,1,1)
    camera.orthographic=true
    camera.orthographicSize=1.75
    camera.nearClipPlane=2.8
    camera.farClipPlane=main.farClipPlane
    local point=self.model:TransformPoint(U.Vector3(0,4.10,-5.28))
    local target=self.model:TransformPoint(U.Vector3(0,2.06,.05))
    object.transform.position=point
    object.transform.rotation=U.Quaternion.LookRotation(
        U.Vector3(target.x-point.x,target.y-point.y,target.z-point.z),U.Vector3.up)
    object:SetActive(true)
end

function Runtime:restore()
    pcall(self.access.release)
    pcall(self.view.close,self.view)
    local camera=self.camera
    self.camera=nil
    if Lifetime.alive(camera) then
        pcall(function() camera:SetActive(false) end)
        pcall(U.Object.Destroy,camera)
    end
end

function Runtime:leave(now)
    local session=self.session
    self.session=nil
    self:restore()
    if not session then return end
    self.cancel_ticket={ticket=session.ticket,until_at=now+2,send_at=now}
    -- Acknowledgement can arrive after the player closes the panel.
    self.claim={ticket=session.ticket,player=session.player,until_at=now+4}
    local room=self:room()
    if room then pcall(room.RequestClaw,"cancel",session.ticket,0,0) end
end

function Runtime:finish(now)
    self.session=nil
    self:restore()
    self.status_at=now
end

function Runtime:grab(now)
    local s=self.session
    if not s or not s.locked or s.dropping then return end
    s.dropping,s.next_send=true,now
end

function Runtime:update_session(room,state,stamp,actor,now,dt,interrupted)
    local s=self.session
    if not s then return end
    local round=state and state.round
    local own=round and round.ticket==s.ticket and round.player==s.player
    if interrupted or actor~=s.actor or not actor or distance(actor.position,s.stand)>1
        or not self.access.available() then
        self:leave(now)
        return
    end
    if not own then
        if s.locked then
            if state then
                self:finish(now)
            elseif now-s.last_sync>1.6 then
                self:leave(now)
            end
        elseif now>=s.deadline or (round and round.player~=s.player) then
            self:leave(now)
            self:notice(round and "有人正在抓取" or "机器连接超时",now)
        elseif room and now>=s.next_send then
            s.next_send=now+.38
            room.RequestClaw("open",s.ticket,0,0)
        end
        return
    end
    if not s.locked then
        if not self.access.lock(actor) or not self.view:open() then
            self:leave(now)
            return
        end
        s.locked=true
        local ready,error_text=pcall(self.open_camera,self)
        if not ready then
            logger:warnOnce("camera",tostring(error_text))
            if Lifetime.alive(self.camera) then U.Object.Destroy(self.camera) end
            self.camera=nil
        end
    end
    s.last_sync=now
    local aiming=round.phase=="aim" and stamp<round.until_at and not s.dropping
    if not self.view:render(math.max(0,math.ceil(round.until_at-stamp)),Claw.remaining(state),s.fee,aiming) then
        self:leave(now)
        return
    end
    if round.phase=="aim" and stamp>=round.until_at+3 then
        self:leave(now)
        return
    end
    if aiming then
        local x,z=self.view:direction()
        s.x=math.max(-rules.limit_x,math.min(rules.limit_x,s.x+x*rules.speed*dt))
        s.z=math.max(-rules.limit_z,math.min(rules.limit_z,s.z+z*rules.speed*dt))
    end
    if round.phase=="aim" and now>=s.next_send then
        s.next_send=now+(s.dropping and .27 or .16)
        room.RequestClaw(s.dropping and "drop" or "move",s.ticket,s.x,s.z)
    end
end

function Runtime:settle(state,now)
    local claim=self.session or self.claim
    if not claim then return end
    local receipt=Claw.receipt(state,claim.player,claim.ticket)
    if not receipt then return end
    local profile=self.access.profile()
    local result,reason=Claw.apply(profile,receipt)
    if result then
        self.access.changed(now)
        if result.pet then self.latest=result.pet end
        self.result=result
    elseif reason~="already_claimed" then
        logger:warnOnce("reward",reason)
        self:notice("结算未完成 请检查背包",now)
    end
    self.claim=nil
end

function Runtime:paint(state,stamp)
    local round=state.round
    local own=round and self.session and self.session.ticket==round.ticket
    local x,z,y,grip=0,0,3.31,0
    local carried,ball_x,ball_y,ball_z
    if round then
        x,z=round.x,round.z
        if round.phase=="aim" and own then x,z=self.session.x,self.session.z end
        if round.phase=="grab" then
            local flight=clamp((stamp-round.grab_at)/rules.grab_seconds)
            local slot=round.slot>0 and rules.slots[round.slot] or nil
            carried=slot and round.slot
            local down=smooth(flight/.29)
            local lift=smooth((flight-.36)/.23)
            local deliver=smooth((flight-.57)/.25)
            local home=smooth((flight-.88)/.12)
            local target_x,target_z=x,z
            if slot then
                target_x,target_z=lerp(x,slot.x,down),lerp(z,slot.z,down)
                target_x,target_z=lerp(target_x,rules.chute.x,deliver),lerp(target_z,rules.chute.z,deliver)
            end
            x,z=lerp(target_x,0,home),lerp(target_z,0,home)
            y=lerp(3.31,1.87,down*(1-lift))
            grip=smooth((flight-.23)/.10)*(1-smooth((flight-.80)/.10))
            if slot then
                local take=smooth((flight-.29)/.07)
                ball_x=lerp(slot.x,x,take)
                ball_y=lerp(slot.y,y-.35,take)
                ball_z=lerp(slot.z,z,take)
                if flight>=.82 then
                    ball_x,ball_z=rules.chute.x,rules.chute.z
                    ball_y=lerp(2.96,.88,clamp((flight-.82)/.16)^1.75)
                end
                if flight>=.98 then carried=nil end
            end
        end
    end
    local marker=round and round.phase=="aim" or false
    if self.marker.gameObject.activeSelf~=marker then self.marker.gameObject:SetActive(marker) end
    local key=string.format("%.3f %.3f %.3f %.3f",x,y,z,grip)
    if key~=self.claw_pose then
        self.claw_pose=key
        local_position(self.head,x,y,z)
        local_position(self.bridge,x,3.527,0)
        local_position(self.cable,x,(3.47+y)/2,z)
        self.cable.localScale=U.Vector3(1,math.max(.01,3.47-y),1)
        local_position(self.marker,x,1.304,z)
        self.left.localEulerAngles=U.Vector3(0,0,-13+31*grip)
        self.right.localEulerAngles=U.Vector3(0,0,13-31*grip)
    end
    if state.mask~=self.mask or carried or self.carried then
        for i,ball in ipairs(self.balls) do
            local visible=Claw.has_ball(state,i) or i==carried
            if ball.gameObject.activeSelf~=visible then ball.gameObject:SetActive(visible) end
            local slot=rules.slots[i]
            if i==carried then
                local_position(ball,ball_x,ball_y,ball_z)
            elseif i==self.carried then
                local_position(ball,slot.x,slot.y,slot.z)
            end
        end
        self.mask,self.carried=state.mask,carried
    end
end

function Runtime:pet_selection(profile)
    if not profile then return nil end
    if self.latest and Claw.owns(profile,self.latest) then return self.latest end
    if self.pets[profile.active_pet] and Claw.owns(profile,profile.active_pet) then return profile.active_pet end
    for _,id in ipairs(rules.pool_species) do
        if Claw.owns(profile,id) then return id end
    end
end

function Runtime:summon(now)
    if self.session or not self.access.available() then return end
    local profile=self.access.profile()
    local id=self:pet_selection(profile)
    if not id then return end
    profile.active_pet=profile.active_pet==id and "" or id
    self.access.changed(now)
    self.status_at=now
end

function Runtime:remove_pet()
    if Lifetime.alive(self.follower) then U.Object.Destroy(self.follower) end
    self.follower,self.following=nil,nil
end

function Runtime:follow(profile,actor,now,dt)
    local id=profile and profile.active_pet
    local original=id and self.pets[id]
    if not actor or not original or not Claw.owns(profile,id) then
        if self.follower then self:remove_pet() end
        return
    end
    local p=actor.position
    local forward=actor.transform.forward
    local side=actor.transform.right
    local x,y,z=p.x+side.x*.96-forward.x*.70,p.y+.69+.12*math.sin(now*3.5),
        p.z+side.z*.96-forward.z*.70
    if self.following~=id or not Lifetime.alive(self.follower) then
        self:remove_pet()
        local follower=U.Object.Instantiate(original.gameObject,self.model,false)
        self.follower,self.following=follower,id
        follower.name="star_cat_active_pet"
        follower.transform.position=U.Vector3(x,y,z)
        follower.transform.localScale=U.Vector3(1.76,1.76,1.76)
        follower:SetActive(true)
    end
    local t=self.follower.transform
    local here=t.position
    local dx,dz=x-here.x,z-here.z
    local blend=distance(here,U.Vector3(x,y,z))>81 and 1 or 1-math.exp(-8*dt)
    t.position=U.Vector3(lerp(here.x,x,blend),lerp(here.y,y,blend),lerp(here.z,z,blend))
    if dx*dx+dz*dz>.024 then
        t.rotation=U.Quaternion.LookRotation(U.Vector3(-dx,0,-dz),U.Vector3.up)
    end
end

function Runtime:update(actor,now,interrupted)
    local dt=math.min(.07,math.max(0,now-self.started_at))
    self.started_at=now
    local room=self:room()
    local state,player,stamp
    if room then state,player,stamp=room.ReadClawRoom() end
    if not stamp then state=nil end
    if self.claim and now>=self.claim.until_at then self.claim=nil end
    if state then self:settle(state,now) end
    self:update_session(room,state,stamp,actor,now,dt,interrupted)
    if not self.session and self.result then
        local result=self.result
        if result.pet then
            self:notice((result.owned and "已收录 " or "解锁 ")..registry.items[result.pet].name,now)
        else
            self:notice("差一点 下次再试",now)
        end
        self.result=nil
    end
    local cancel=self.cancel_ticket
    if cancel then
        if now>=cancel.until_at or (state and (not state.round or state.round.ticket~=cancel.ticket)) then
            self.cancel_ticket=nil
        elseif room and now>=cancel.send_at then
            cancel.send_at=now+.28
            room.RequestClaw("cancel",cancel.ticket,0,0)
        end
    end
    if state then self:paint(state,stamp) end
    local profile=self.access.profile()
    self:follow(profile,actor,now,dt)
    if now<self.status_at then return end
    self.status_at=now+.13
    local available=not self.session and self.access.available()
    local near=available and actor and actor:IsGrounded() and distance(actor.position,self.station.position)<=rules.radius^2
    self.view:entry(near and profile~=nil,state and state.round and "有人正在抓取" or "抓一只萌宠")
    local pet=self:pet_selection(profile)
    self.view:pet(pet,pet and pet==profile.active_pet,available and actor~=nil)
end

function Runtime:snapshot()
    local room=self:room()
    local state,_,stamp,mode
    if room then state,_,stamp,mode=room.ReadClawRoom() end
    local p=self.access.profile()
    local owned={}
    for _,id in ipairs(rules.pool_species) do
        if Claw.owns(p,id) then
            owned[id]={inventory=p.inventory_map[id],codex=p.codex[id]}
        end
    end
    local s=self.session
    return {ready=state~=nil,mode=mode,remaining=state and Claw.remaining(state),active=p and p.active_pet,
        free=p and stamp and PlayerState.claw_remaining(p,Claw.date(stamp)),
        coins=p and p.inventory_map.coin_star,lifetime=p and p.claw_lifetime,pets=owned,
        following=self.following,locked=s and s.locked or false,phase=state and state.round and state.round.phase,
        x=s and s.x,z=s and s.z}
end

function Runtime:stop(now)
    self:leave(now)
    self:remove_pet()
end

return Runtime
end)()
local registry = WorldRegistry
local PlayerState = SharedPlayerState
local Plaza = PlazaRules
local View = WorkshopView
local Lifetime = SharedLifetime
local Claw = ClawRuntime
local scope = require("official.core.runtime_scope").from(self)
local logger = require("official.core.logger").create("lantern-workshop")
local U = CS.UnityEngine
local Actors = CS.DouyinActorService
local Players = CS.DouyinPlayerService
local rules = registry.gameplay.craft
local collect_rules = registry.gameplay.collect

local workshop, profile, plaza, view, control
local claw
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

local function release_actor(activity)
    if not control or control.activity~=activity then return true end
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

local function RestorePlayerControl()
    if view then pcall(function() view:close() end) end
    return release_actor("craft")
end

local function acquire_actor(actor,activity)
    if control or not actor:CanMove() or not actor:IsGrounded() then return false end
    local speed,jump=actor.speed,actor.jumpHeight
    if type(speed)~="number" or type(jump)~="number" or jump~=jump or speed~=speed
        or math.abs(speed)==math.huge or math.abs(jump)==math.huge then return false end
    control={actor=actor,speed=speed,jump=math.abs(jump),stand=actor.position,activity=activity}
    actor:StopMove()
    actor:Immobilize(true)
    actor.speed,actor.jumpHeight=0,0
    return true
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
    if not acquire_actor(actor,"craft") or not view:open() then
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
        local station=anchors:Find("claw_station")
        if station then
            local ok,value=pcall(Claw.new,station,view,{
                actor=function() return Actors.GetLocalActor() end,
                available=function() return not disabled and (not control or control.activity=="claw") end,
                lock=function(actor) return acquire_actor(actor,"claw") end,
                release=function() return release_actor("claw") end,
                profile=function() return profile end,
                changed=changed,
                room=function() return scope:GetScript("star_cat_claw_room.lua") end,
            })
            if ok then claw=value else logger:warnOnce("claw-init",value) end
        end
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

function GetClawSnapshot()
    return claw and claw:snapshot()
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
    elseif control and control.activity=="craft" then
        RestorePlayerControl()
    end
    if claw then claw:guard(claw.update,actor,now,focus_lost or suspended) end
    if control and control.activity=="claw" and (not claw or not claw.session) then release_actor("claw") end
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
        if control.activity=="claw" and claw then
            claw:stop(clock())
        else
            if plaza then plaza:finish("interrupted") end
            RestorePlayerControl()
        end
    end
end

function OnEnable()
    disabled=false
    if view then view.root:SetActive(true) end
end

function OnDisable()
    disabled=true
    if plaza then plaza:finish("interrupted") end
    if claw then pcall(claw.stop,claw,clock()) end
    release_actor("claw")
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
