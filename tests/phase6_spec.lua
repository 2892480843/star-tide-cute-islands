local registry = require("config.world_registry")
local State = require("core.player_state")
local Guide = require("modules.guide_and_collect")
local Craft = require("modules.crafting_mini_game")
local Room = require("modules.wish_room")
local Social = require("modules.altar_mix_and_social").Social
local Layout = require("runtime.hud_layout")

local function eq(actual, expected)
    assert(actual == expected, tostring(actual) .. " ~= " .. tostring(expected))
end

local function near(actual, expected)
    assert(math.abs(actual - expected) < 1e-6)
end

local function test_isolation()
    local a, b = State.new("a"), State.new("b")
    local first, second = Guide.new(a, 100), Guide.new(b, 100)
    local point = registry.collect_points[1]
    eq(first.hud_at, 102)
    eq(first:record("starsand_collected", nil), false)
    eq(#first:collect(102, point.position, true), 1)
    eq(#second:collect(102, point.position, true), 1)
    eq(first.available_at[point.id], 132)
    first:collect(132, nil, true)
    eq(first.available_at[point.id], nil)
    eq(second.available_at[point.id], 132)
    local function session(state)
        State.add_item(state, "mat_starsand", 3)
        local control = false
        local craft = Craft.new(state, {
            lock = function()
                assert(not control)
                control = true
                return function() control = false end
            end,
            open_panel = function() assert(control) end,
            close_panel = function() end,
        })
        return craft, function() return control end
    end
    local ca, locked_a = session(a)
    local cb, locked_b = session(b)
    eq(ca:open(200), true)
    eq(cb:open(200), true)
    eq(ca:exit().reason, "exited")
    eq(locked_a(), false)
    eq(locked_b(), true)
    b.codex_unlocked_list = nil
    eq(cb:tick(215).reason, "inventory_unavailable")
    eq(locked_b(), false)
    eq(State.quantity(b, "mat_starsand"), 4)
end

local function test_hud_layout()
    -- The last two cases exercise the reduced horizontal safe areas and the bottom 45% band.
    for _, v in ipairs({
        { 2990, 1660, 0, 0, 0, 0 }, { 1280, 720, 0, 0, 0, 0 },
        { 844, 390, 44, 28, 0, 21 }, { 667, 375, 37, 7, 10, 8 },
        { 568, 320, 26, 21, 12, 8 }, { 480, 260, 25, 31, 10, 9 },
        { 520, 270, 113, 70, 84, 14 },
    }) do
        local w, h, a, b, c, d = table.unpack(v)
        local hit = 56
        local safe = { xMin = a, xMax = w - b, yMin = d, yMax = h - c }
        local width = Layout.shortcut_width(w, h, hit, 110)
        local x1, y1, w1 = Layout.shortcut(w, h, safe, nil, 0, width, hit, "left", 172)
        local x2, y2, w2 = Layout.shortcut(w, h, safe, w - b - width, 180, width, hit, "right", 172)
        local function check(x, y, length)
            assert(length >= hit and x >= safe.xMin and x + length <= safe.xMax)
            assert(y >= c and y + hit <= h - d)
            assert(y + hit <= h * 0.55 or (x >= w * 0.22 and x + length <= w * 0.78))
        end
        check(x1, y1, w1)
        check(x2, y2, w2)
        assert(x1 + w1 < x2)
        assert((Layout.bar_width(w, h, hit) + 2 * width) * hit / (w * h) < 0.12)
    end
end

local function test_store_creation_and_reservation()
    local profile, writes, reads = nil, 0, 0
    DouyinNetService = { isNetworkSettled = true }
    local functions = {
        GetData = function()
            reads = reads + 1
            if reads == 2 then profile = State.new("owner") end
            return profile and 0 or -10001, profile
        end,
        SetData = function(_, _, value) writes = writes + 1; profile = value; return 0, value end,
        UpdateData = function(_, _, action)
            if not profile then return -10001 end
            profile = action(profile)
            return 0, profile
        end,
    }
    DouyinDataService = { GetDataStore = function() return 0, functions end }
    local stale, status = State.load("owner")
    eq(status, "new")
    local saved, conflict = State.save(stale)
    eq(saved, false)
    eq(conflict, "save_conflict")
    eq(writes, 0)
    eq(State.remove_item({}, "lnt_classic_warm", 1), false)
    eq(State.save(nil), false)

    local state = State.load("owner")
    local item = "lnt_classic_warm"
    eq(State.add_item(state, item, 50), 50)
    local request = assert(Social.reserve(state, 2, 1, 1, 1001, 77, "room-a", 0))
    eq(State.quantity(state, item), 49)
    eq(State.remaining_capacity(state, item), 0)
    eq(State.save(state), true)
    local reopened = State.load("owner")
    eq(reopened.pending_wish.nonce, 77)
    eq(State.quantity(reopened, item), 49)
    local room = Room.new()
    eq(Room.add(room, request, 1002, "旅人"), "accepted")
    room.receipts = {}
    eq(Social.acknowledge(reopened, room, "room-b"), false)
    eq(Social.acknowledge(reopened, room, "room-a"), true)
    eq(Social.acknowledge(reopened, room, "room-a"), false)
    eq(reopened.lanterns_launched_count, 1)
    eq(State.save(reopened), true)
    eq(State.load("owner").pending_wish, nil)
    local other_request = assert(Social.reserve(reopened, 2, 1, 1, 1040, 78, "room-a", 1))
    eq(Social.expire(reopened, room, "room-a", 1062), "refunded")
    eq(State.quantity(reopened, item), 49)
    eq(reopened.pending_wish, nil)
    assert(Social.reserve(reopened, 2, 1, 1, 1080, 79, "room-a", other_request.at_count))
    eq(Social.expire(reopened, Room.new(), "room-b", 1102), "unverified")
    eq(State.quantity(reopened, item), 48)
    eq(reopened.pending_wish, nil)
end

local function test_room_clock()
    eq(Room.server_time(nil, 0, 0), nil)
    near(Room.server_time(1000, 25, 25.7), 1000.7)
    eq(Room.server_time(1000, 25, 28), nil)
    near(Room.server_time(1005, 28, 28.2), 1005.2)
end

local function test_runtime_guards()
    local U = { Time = { realtimeSinceStartup = 10, time = 10 }, Application = { isFocused = true } }
    local player = { playerOpenID = "a" }
    CS = { UnityEngine = U, DouyinNetService = { isNetworkSettled = true },
        DouyinPlayerService = { GetLocalPlayer = function() return player end } }
    DouyinNetService = CS.DouyinNetService
    package.loaded["official.core.logger"] = { create = function()
        return { info = function() end, warn = function() end }
    end }
    package.loaded["runtime.hud"] = {}
    package.loaded["runtime.explore_world"] = {}
    package.loaded["runtime.world"] = { new = function()
        return { set_marker = function() end, set_route = function() end }
    end }
    local queue, lookups, failure = {}, {}, false
    DATASTORE = function(f) queue[#queue + 1] = f end
    DouyinDataService.GetDataStore = function(_, who)
        lookups[#lookups + 1] = who
        if failure then return failure end
        return 0, { GetData = function() return -10001 end }
    end
    local boot = require("runtime.phase2").start()
    boot:update_profile(10)
    eq(boot:can_change(), false)
    eq(#queue, 1)
    U.Time.realtimeSinceStartup = 23
    boot:update_profile(23)
    queue[1]()
    eq(#lookups, 0)
    player = { playerOpenID = "b" }
    boot:update_profile(23)
    queue[2]()
    eq(lookups[1], "b")
    eq(boot.profile_id, "b")
    eq(boot:can_change(), true)
    boot:mark_changed()
    boot:write_failed("save_conflict")
    eq(boot:can_change(), false)
    eq(boot.dirty, true)
    player = { playerOpenID = "c" }
    failure = -10015
    boot:update_profile(23)
    queue[3]()
    eq(boot.profile_id, nil)
    eq(boot.account_id, "c")
    eq(boot.local_preview, true)
    eq(boot:can_change(), true)
    DouyinNetService.isNetworkSettled = false
    boot:update_profile(23)
    eq(boot:can_change(), false)

    local Flight = require("runtime.altar_motion").Flight
    local actor = { speed = 4.2, gameObject = {}, velocity = { x = 0, y = 0, z = 0 },
        IsGrounded = function() return true end }
    local flight = Flight.new({}, {})
    flight.actor, flight.base_speed, flight.applied_speed = actor, 3, 4.2
    eq(flight:suspend(actor), true)
    near(actor.speed, 3)
    actor.speed = 0
    flight:update(actor, true)
    near(actor.speed, 0)
    actor.speed = 3
    flight:update(actor, false)
    near(actor.speed, 4.2)
    local removed = 0
    flight.handler = function() end
    flight.jump_event = { RemoveListener = function() removed = removed + 1 end }
    actor.gameObject = nil
    flight:stop(false)
    flight:stop(false)
    eq(removed, 1)
    eq(flight.actor, nil)
end

test_isolation()
test_hud_layout()
test_store_creation_and_reservation()
test_room_clock()
test_runtime_guards()
print("phase6 concurrent collection and crafting, HUD bounds, save fencing, wish reservation, control handoff, and listener cleanup: PASS")
