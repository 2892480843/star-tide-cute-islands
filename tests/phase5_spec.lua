local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Guide = require("modules.guide_and_collect")
local Room = require("modules.wish_room")
local Social = require("modules.altar_mix_and_social").Social

local function equal(actual, expected)
    assert(actual == expected, tostring(actual) .. " ~= " .. tostring(expected))
end

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for k, v in pairs(value) do result[k] = copy(v) end
    return result
end

local function request(i, time, player)
    return { player = player or (i % 3 + 1), variant = i % 4 + 1, wish = i % 8 + 1, issued = time, nonce = i }
end

local rules = registry.gameplay.social
equal(Room.pool_size, rules.lantern_pool_size)
equal(Room.rain_seconds, rules.fireworks_seconds)
equal(Room.blessing_seconds, rules.collect_buff_seconds)

local room = Room.new()
local encoded
local json = {
    encode = function(value) encoded = copy(value); return "snapshot" end,
    decode = function(wire) if wire == "snapshot" then return copy(encoded) end end,
}
local start = 1796810000
for i = 1, 9 do
    equal(Room.add(room, request(i, start + i), start + i, "蓝・青"), "accepted")
end
equal(Room.timers(room, start + 9), 0)
equal(Room.add(room, request(10, start + 10), start + 10, "祈愿<玩家>"), "accepted")
local rain, blessing = Room.timers(room, start + 10)
equal(rain, 20)
equal(blessing, 180)
equal(room.lanterns[10][5], "祈愿玩家")
local clone = Room.decode(json, Room.encode(json, room))
equal(Room.add(clone, request(10, start + 10), start + 11, "祈愿玩家"), "already")
equal(clone.count, 10)
for i = 11, 31 do
    equal(Room.add(clone, request(i, start + i), start + i, "旅人"), "accepted")
end
equal(room.count, 10)
equal(#clone.lanterns, 30)
equal(clone.lanterns[1][1], 2)
equal(clone.lanterns[30][1], 31)
equal(clone.wave_at, start + 30)
equal(Room.timers(clone, start + 50), 0)
rain, blessing = Room.timers(clone, start + 209)
equal(blessing, 1)
rain, blessing = Room.timers(clone, start + 210)
equal(blessing, 0)
equal(Room.add(clone, request(100, start + 1), start + 35, "旅人"), "expired")
local invalid = request(100, start + 35)
invalid.wish = 9
equal(Room.add(clone, invalid, start + 35, "旅人"), "expired")

local state = PlayerState.new("player")
PlayerState.add_item(state, "curio_sky_lantern", 1)
PlayerState.add_item(state, "lnt_classic_warm", 2)
local guide = Guide.new(state, 0)
state.quest_step = 3
equal(Social.reserve(state, 2, 5, 2, start, 51, "room", 0), nil)
local sending = assert(Social.reserve(state, 2, 1, 2, start, 51, "room", 0))
equal(Social.reserve(state, 2, 1, 1, start, 52, "room", 0), nil)
equal(PlayerState.quantity(state, "lnt_classic_warm"), 1)
equal(Social.acknowledge(state, room, "room"), false)
local mine = Room.new()
equal(Room.add(mine, sending, start, "旅人"), "accepted")
equal(Social.acknowledge(state, mine, "other-room"), false)
equal(Social.acknowledge(state, mine, "room"), true)
equal(Social.acknowledge(state, mine, "room"), false)
equal(PlayerState.quantity(state, "lnt_classic_warm"), 1)
equal(PlayerState.quantity(state, "curio_sky_lantern"), 1)
equal(state.lanterns_launched_count, 1)
equal(guide:record("lantern_launched", 1), true)
equal(guide:quest().id, "q4")

local points = {}
for _, point in ipairs(registry.collect_points) do
    if not points[point.item_id] then points[point.item_id] = point end
end
local other_state = PlayerState.new("friend")
local active_guide = Guide.new(other_state, 0)
local sand, shard = points.mat_starsand, points.mat_celadon_shard
local picked, _, amounts = active_guide:collect(0, sand.position, true, 2)
equal(#picked, 1)
equal(amounts[sand.id], 2)
equal(active_guide.available_at[sand.id], 30)
equal(PlayerState.quantity(other_state, "mat_starsand"), 2)
picked, _, amounts = active_guide:collect(1, shard.position, true, 2)
equal(amounts[shard.id], 1)
PlayerState.add_item(other_state, "mat_starsand", 96)
picked, _, amounts = active_guide:collect(31, sand.position, true, 2)
equal(amounts[sand.id], 1)
equal(PlayerState.quantity(other_state, "mat_starsand"), 99)

print("phase5 room replay, 30-slot FIFO, peer handoff, 20/180-second deadlines, wish inventory, Q3, and starsand blessing: PASS")
