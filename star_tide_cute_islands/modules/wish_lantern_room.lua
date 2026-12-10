local registry = require("config.world_registry")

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
