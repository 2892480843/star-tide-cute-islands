local Room = {}

Room.lantern_ids = {
    "lnt_classic_warm", "lnt_lotus_cyan", "lnt_star_fish", "lnt_cloud_palace",
}
Room.pool_size = 30
Room.rain_seconds = 20
Room.blessing_seconds = 180
Room.request_seconds = 18
local RECEIPT_SECONDS = Room.request_seconds + 10
local MAX_WIRE_BYTES = 14000
local MAX_RECEIPTS = 160

function Room.server_time(stamp, sampled_at, now)
    if type(stamp) ~= "number" or type(sampled_at) ~= "number" then return nil end
    local elapsed = now - sampled_at
    if elapsed < 0 or elapsed > 2.5 then return nil end
    return stamp + elapsed
end

function Room.new()
    return { count = 0, wave_at = 0, lanterns = {}, receipts = {} }
end

local function integer(value, low, high)
    return type(value) == "number" and value % 1 == 0 and value >= low and value <= high
end

local function nickname(value)
    local chars = {}
    pcall(function()
        for _, code in utf8.codes(type(value) == "string" and value or "") do
            if code >= 32 and code ~= 60 and code ~= 62 and code ~= 127
                and not (code >= 0x202A and code <= 0x202E)
                and not (code >= 0x2066 and code <= 0x2069) then
                chars[#chars + 1] = utf8.char(code)
                if #chars == 16 then break end
            end
        end
    end)
    return #chars > 0 and table.concat(chars) or "旅人"
end

function Room.request_valid(request, now)
    return type(request) == "table" and integer(now, 1, 9999999999)
        and integer(request.player, 0, 2147483647)
        and integer(request.issued, now - Room.request_seconds, now + 2)
        and integer(request.nonce, 1, 2147483647)
        and integer(request.variant, 1, #Room.lantern_ids)
        and integer(request.wish, 1, 8)
end

function Room.received(room, request)
    for _, row in ipairs(room.receipts) do
        if row[1] == request.player and row[2] == request.issued and row[3] == request.nonce then
            return row[4]
        end
    end
    for _, row in ipairs(room.lanterns) do
        if row[6] == request.player and row[7] == request.issued and row[8] == request.nonce then
            return row[1]
        end
    end
    return nil
end

function Room.add(room, request, now, player_name)
    if not Room.request_valid(request, now) then return "expired" end
    if room.count >= 2147483647 then return "room_limit" end
    local duplicate = Room.received(room, request)
    if duplicate then return "already", duplicate end

    local receipts = {}
    for _, entry in ipairs(room.receipts) do
        if entry[1] == request.player then
            -- A player starts the next request after acknowledging the previous request.
            if entry[2] >= request.issued then return "cooldown" end
        elseif entry[2] >= now - RECEIPT_SECONDS then
            receipts[#receipts + 1] = entry
        end
    end
    local seq = room.count + 1
    receipts[#receipts + 1] = { request.player, request.issued, request.nonce, seq }
    room.receipts = receipts
    room.count = seq
    while #receipts > MAX_RECEIPTS do table.remove(receipts, 1) end
    room.lanterns[#room.lanterns + 1] = {
        seq, now, request.variant, request.wish, nickname(player_name), request.player, request.issued, request.nonce,
    }
    if #room.lanterns > Room.pool_size then table.remove(room.lanterns, 1) end
    if seq % 10 == 0 then room.wave_at = now end
    return "accepted", seq
end

function Room.timers(room, now)
    if room.wave_at == 0 or now < room.wave_at then return 0, 0 end
    local elapsed = now - room.wave_at
    return math.max(0, Room.rain_seconds - elapsed), math.max(0, Room.blessing_seconds - elapsed)
end

-- Keep one atomic network variable. The owner can recover it after a handoff.
function Room.encode(json, room)
    local wire = json.encode({ room.count, room.wave_at, room.lanterns, room.receipts })
    return type(wire) == "string" and #wire <= MAX_WIRE_BYTES and wire or nil
end

function Room.decode(json, wire)
    if wire == nil or wire == "" then return Room.new() end
    if type(wire) == "string" and #wire > MAX_WIRE_BYTES then return nil end
    local ok, data = pcall(json.decode, wire)
    if not ok or type(data) ~= "table" or not integer(data[1], 0, 2147483647)
        or not integer(data[2], 0, 9999999999) or type(data[3]) ~= "table"
        or type(data[4]) ~= "table" or #data[3] ~= math.min(data[1], Room.pool_size)
        or #data[4] > MAX_RECEIPTS then
        return nil
    end
    for i, row in ipairs(data[3]) do
        if type(row) ~= "table" or row[1] ~= data[1] - #data[3] + i
            or not integer(row[2], 1, 9999999999) or not integer(row[3], 1, #Room.lantern_ids)
            or not integer(row[4], 1, 8) or type(row[5]) ~= "string"
            or not integer(row[6], 0, 2147483647) then
            return nil
        end
        local length = utf8.len(row[5])
        if not length or length < 1 or length > 16 then return nil end
        if (row[7] ~= nil or row[8] ~= nil)
            and (not integer(row[7], 1, 9999999999) or not integer(row[8], 1, 2147483647)) then
            return nil
        end
    end
    for _, receipt in ipairs(data[4]) do
        if type(receipt) ~= "table" or not integer(receipt[1], 0, 2147483647)
            or not integer(receipt[2], 1, 9999999999) or not integer(receipt[3], 1, 2147483647)
            or not integer(receipt[4], 1, data[1]) then
            return nil
        end
    end
    return { count = data[1], wave_at = data[2], lanterns = data[3], receipts = data[4] }
end

return Room
