local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Altar = require("modules.altar_mix_and_social")

local function equal(value, expected)
    assert(value == expected, string.format("expected %s, got %s", tostring(expected), tostring(value)))
end

local function fixture(state, fail_once)
    local status = { start = 0, restore = 0, changes = {} }
    local play = Altar.new(state, {
        changed = function(...)
            status.changes[#status.changes + 1] = { ... }
        end,
        begin_review = function()
            status.start = status.start + 1
            return function()
                status.restore = status.restore + 1
                if fail_once and status.restore == 1 then
                    error("temporary camera cleanup failure")
                end
                return true
            end
        end,
    })
    return play, status
end

local function stock(state)
    for _, slot in ipairs(registry.altar_slots) do
        PlayerState.add_item(state, slot.item_id, 1)
    end
end

local function offer(play, i, now)
    local slot = registry.altar_slots[i]
    local point = registry.anchors[slot.anchor_id].position
    equal(play:slot_at(point), i)
    equal(play:choose_offer(i, point, now), "selected")
    return play:confirm_offer(i, point, now + 0.4, {})
end

local function test_three_offerings_and_skip()
    local state = PlayerState.new("artisan")
    local play, status = fixture(state)
    local first = registry.anchors[registry.altar_slots[1].anchor_id].position
    local spawn = registry.anchors.spawn.position
    equal(play:choose_offer(1, first, 1), "missing")
    equal(play:choose_offer(1, spawn, 1), "out_of_range")
    stock(state)
    equal(play:choose_offer(1, first, 1), "selected")
    equal(PlayerState.quantity(state, "curio_sky_lantern"), 1)
    equal(play:confirm_offer(1, first, 6), "out_of_range")
    equal(play:choose_offer(1, first, 7), "selected")
    equal(play:confirm_offer(1, spawn, 7.4), "out_of_range")

    equal(offer(play, 1, 10), "offered")
    equal(offer(play, 2, 11), "offered")
    equal(status.start, 0)
    equal(offer(play, 3, 12), "last_offering")
    equal(status.start, 1)
    for _, slot in ipairs(registry.altar_slots) do
        equal(state.altar_slots_state[slot.item_id], true)
        equal(PlayerState.quantity(state, slot.item_id), 0)
    end
    equal(play:slot_at(first), nil)
    equal(state.mount_unlocked, false)
    equal(play.show.review, true)
    play:skip_review()
    equal(status.restore, 1)
    equal(play.show.review, false)
    play:update(27.39, {}, first, true, false)
    equal(state.mount_unlocked, false)
    play:update(27.41, {}, first, true, false)
    equal(state.mount_unlocked, true)
    equal(state.inventory_map.mount_star_kite, 1)
    equal(PlayerState.quantity(state, "mount_star_kite"), 1)
    equal(#status.changes, 4)
    play:update(41, {}, first, true, false)
    equal(status.start, 1)
    equal(#status.changes, 4)
end

local function test_resume_and_cleanup()
    local state = PlayerState.new("returning")
    local play, status = fixture(state, true)
    for _, slot in ipairs(registry.altar_slots) do
        state.altar_slots_state[slot.item_id] = true
    end
    local point = registry.anchors.altar.position
    play:update(10, {}, registry.anchors.spawn.position, true, false)
    equal(status.start, 0)
    play:update(11, {}, point, true, false)
    equal(status.start, 1)
    play:update(18.99, {}, point, false, false)
    equal(play.show.review, true)
    play:update(19, {}, point, false, false)
    equal(play.show.review, false)
    assert(status.restore >= 2)
    equal(play.release, nil)
    equal(state.mount_unlocked, false)
    play:update(26, {}, point, true, false)
    equal(state.mount_unlocked, true)
    equal(status.start, 1)

    local interrupted_state = PlayerState.new("interrupted")
    local interrupted, interrupted_status = fixture(interrupted_state)
    stock(interrupted_state)
    offer(interrupted, 1, 3)
    offer(interrupted, 2, 4)
    offer(interrupted, 3, 5)
    interrupted:update(6.5, {}, point, false, true)
    equal(interrupted.show.review, false)
    equal(interrupted_status.restore, 1)
    interrupted:update(20.5, {}, point, false, false)
    equal(interrupted_state.mount_unlocked, true)
end

local function test_mount()
    local state = PlayerState.new("rider")
    local play = fixture(state)
    equal(play:toggle_mount(true), nil)
    state.mount_unlocked = true
    equal(play:toggle_mount(false), nil)
    equal(play:toggle_mount(true), true)
    equal(play:toggle_mount(true), false)
    assert(math.abs(Altar.mount_speed(3) - 4.2) < 1e-9)
    local launch = Altar.boost_jump(6, 0)
    assert(math.abs((launch / 6) ^ 2 - 1.6) < 1e-9)
    local fast_fall, limit = Altar.glide_speed(-12, nil, 0.03)
    equal(fast_fall, -3.2)
    equal(limit, -3.2)
    equal(Altar.glide_speed(3, limit, 0.03), 3)
    equal(Altar.motion_intensity({ x = 0, y = 0, z = 0 }, true), 0)
    assert(Altar.motion_intensity({ x = 4, y = 0, z = 0 }, true) > Altar.motion_intensity({ x = 1, y = 0, z = 0 }, true))
end

local function test_persisted_altar()
    local saved
    DouyinNetService = { isNetworkSettled = true }
    DouyinDataService = {
        GetDataStore = function()
            return 0, {
                GetData = function() return saved and 0 or -10001, saved end,
                UpdateData = function(_, _, transform)
                    if not saved then
                        return -10001
                    end
                    saved = transform(saved)
                    return 0
                end,
                SetData = function(_, _, payload)
                    saved = payload
                    return 0
                end,
            }
        end,
    }
    local state = PlayerState.load("altar_cloud_test")
    local play = fixture(state)
    stock(state)
    offer(play, 1, 1)
    offer(play, 2, 2)
    offer(play, 3, 3)
    equal(PlayerState.save(state), true)
    state = PlayerState.load("altar_cloud_test")
    equal(state.mount_unlocked, false)
    local resumed, status = fixture(state)
    equal(resumed:all_offered(), true)
    resumed:update(20, {}, registry.anchors.altar.position, true, false)
    resumed:update(35, {}, registry.anchors.altar.position, false, false)
    equal(PlayerState.save(state), true)
    state = PlayerState.load("altar_cloud_test")
    equal(state.mount_unlocked, true)
    equal(state.inventory_map.mount_star_kite, 1)
    for _, slot in ipairs(registry.altar_slots) do
        equal(state.altar_slots_state[slot.item_id], true)
        equal(PlayerState.quantity(state, slot.item_id), 0)
    end
    resumed:set_state(state)
    resumed:update(40, {}, registry.anchors.altar.position, true, false)
    equal(status.start, 1)
    DouyinNetService, DouyinDataService = nil, nil
end

test_three_offerings_and_skip()
test_resume_and_cleanup()
test_mount()
test_persisted_altar()
print("phase4 confirmations, one-time spectacle, controls, star kite, and save: PASS")
