---@id 6fabbe6f-1ca1-46b3-a86d-a4451044214d
---@sourceScriptId 8ae49358-1b4b-422a-956b-e57a6fc5278c
---@referenceName wish_lantern_room.lua
---@displayName 祈愿天灯房间同步
---@start
---@varSync wishLedger:string
---@hidden
---@end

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
            chute_exit = point(1.275, .71, -1.59),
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
local Room = WishRules
local U = CS.UnityEngine
local Players = CS.DouyinPlayerService
local Network = CS.DouyinNetService
local Utility = CS.DouyinUtility
local logger = require("official.core.logger").create("wish-lantern-room")
local stamp, sampled_at
local room_id, room_probe_at, room_probe, account
local cached_wire, cached_room
local station
local preview = U.Application.isEditor or U.Application.platform == U.RuntimePlatform.WebGLPlayer

local function clock()
    local now = U.Time.realtimeSinceStartup
    local sample = tonumber(Utility.GetServerUnixTime())
    if not sample or sample <= 0 then stamp = nil; return end
    if sample ~= stamp then stamp, sampled_at = sample, now end
    return Room.now(stamp, sampled_at, now)
end

local function shared()
    return wishLedger ~= nil and self:IsSpawned() and Network.isNetworkSettled
end

local function identity(now, player)
    if preview then return "editor-preview" end
    if account ~= player.playerOpenID then
        account, room_id, room_probe, room_probe_at = player.playerOpenID, nil, nil, nil
    end
    if room_id or now < (room_probe_at or 0) then return room_id end
    local probe = {}
    room_probe, room_probe_at = probe, now + 3
    DouyinRoomService.GetCurrentRoomInfo(function(info)
        if room_probe ~= probe then return end
        local id = info and info.roomID
        if type(id) == "string" and #id > 0 and #id <= 100 then room_id = id end
    end)
    return room_id
end

local function station_near(player)
    local actor = player and player:GetActor()
    station = station or self.transform:Find("world_anchors/wish_station")
    if not actor or not station then return false end
    local p, s = actor.position, station.position
    return (p.x - s.x)^2 + (p.y - s.y)^2 + (p.z - s.z)^2 <= (Room.rules.radius + 1.25)^2
end

function ReadWishRoom()
    if not shared() then
        room_id, room_probe, room_probe_at, stamp = nil, nil, nil, nil
        return
    end
    local player, now = Players.GetLocalPlayer(), clock()
    if not player or not now then return end
    local id = identity(now, player)
    if not id then return end
    local wire = wishLedger:GetValue() or ""
    if wire ~= cached_wire then
        cached_wire, cached_room = wire, Room.decode(dkjson, wire)
    end
    return cached_room, id, now, stamp, preview
end

function AcceptWish(player_id, ticket, variant, wish)
    if not shared() or not self:HasOwnership() or type(player_id) ~= "number"
        or not math.tointeger(player_id) or player_id < 0 or player_id > 2147483647 then return end
    local now = clock()
    if not now then return end
    local player = Players.GetPlayer(player_id)
    if not station_near(player) then return end
    local ledger = Room.decode(dkjson, wishLedger:GetValue())
    if ledger and Room.add(ledger, ticket, player_id, player.playerName, variant, wish, stamp) then
        local value = Room.encode(dkjson, ledger)
        if value then
            wishLedger:SetValue(value)
            logger:info("Wish confirmed", ledger.count)
        else
            logger:warnOnce("size", "Wish ledger capacity reached")
        end
    end
end

function SendWish(ticket, variant, wish)
    if not shared() then return false end
    local player = Players.GetLocalPlayer()
    if not player then return false end
    if self:HasOwnership() then
        AcceptWish(player.playerID, ticket, variant, wish)
    else
        self:SendMessageToOwner("AcceptWish", player.playerID, ticket, variant, wish)
    end
    return true
end

return nil
