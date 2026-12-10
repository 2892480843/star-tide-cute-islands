local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Guide = require("modules.guide_and_collect")
local Craft = require("modules.crafting_mini_game")

local STARSAND = "mat_starsand"
local FEATHER = "mat_cloud_feather"
local SHARD = "mat_celadon_shard"

local function equal(actual, expected)
    assert(actual == expected, ("expected %s, got %s"):format(tostring(expected), tostring(actual)))
end

local function test_guide()
    local state = PlayerState.new("collector_a")
    local guide = Guide.new(state, 10)
    local other = Guide.new(PlayerState.new("collector_b"), 10)
    local spawn = registry.anchors.spawn.position
    equal(guide.hud_at, 12)
    local status, path = guide:start_path(12, spawn)
    equal(status, "started")
    equal(path[1].z, spawn.z)
    equal(path[#path].x, registry.collect_points[1].position.x)
    equal(guide:start_path(13, spawn), "cooldown")
    assert(guide:path(19.99, spawn))
    equal(guide:path(20, spawn), nil)
    equal(guide:start_path(20, spawn), "started")
    equal(guide:path(21, registry.collect_points[1].position), nil)

    local first = registry.collect_points[1].position
    local outside = { x = first.x, y = first.y + 2.51, z = first.z }
    equal(#guide:collect(21, outside, true), 0)
    equal(#guide:collect(21, first, true), 1)
    equal(#guide:collect(21, first, true), 0)
    equal(#other:collect(21, first, true), 1)
    local picked, respawned = guide:collect(50.99, first, true)
    equal(#picked, 0)
    equal(#respawned, 0)
    picked, respawned = guide:collect(51, first, true)
    equal(#picked, 0)
    equal(respawned[1].id, "collect_01")
    guide:collect(51.1, spawn, true)
    equal(#guide:collect(51.2, first, true), 1)
    equal(#guide:collect(51.3, registry.collect_points[2].position, true), 1)
    equal(guide:quest().id, "q2")
    equal(guide:start_path(53, spawn), "started")
    guide:record("lantern_crafted", 1)
    equal(guide:quest().id, "q3")
    local redirected = guide:path(54, spawn)
    equal(redirected[#redirected].x, registry.anchors.wish_launch.position.x)
    guide:record("lantern_launched", 1)
    equal(guide:quest().id, "q4")
    guide:record("altar_completed", 1)
    equal(guide:quest(), nil)

    local all = Guide.new(PlayerState.new("collector_c"), 10)
    for _, point in ipairs(registry.collect_points) do
        local taken = all:collect(80, point.position, true)
        assert(#taken > 0 and taken[1].id == point.id, point.id)
    end
    equal(PlayerState.quantity(all.state, STARSAND), 14)
    equal(PlayerState.quantity(all.state, FEATHER), 2)
    equal(PlayerState.quantity(all.state, SHARD), 2)
end

local function test_daily()
    local state = PlayerState.new("daily")
    equal(PlayerState.claim_daily(state, nil), 0)
    equal(PlayerState.claim_daily(state, "2026-02-29"), 0)
    equal(PlayerState.claim_daily(state, "2026-12-09"), 3)
    equal(PlayerState.claim_daily(state, "2026-12-09"), 0)
    equal(PlayerState.claim_daily(state, "2026-12-08"), 0)
    equal(PlayerState.claim_daily(state, "2026-12-10"), 3)
    equal(PlayerState.quantity(state, STARSAND), 6)
    PlayerState.add_item(state, STARSAND, 99)
    equal(PlayerState.claim_daily(state, "2026-12-11"), 0)
    equal(state.daily_gift_last_date, "2026-12-10")
    assert(PlayerState.remove_item(state, STARSAND, 3))
    equal(PlayerState.claim_daily(state, "2026-12-11"), 3)
end

local function test_daily_storage()
    local profiles = {}
    local reject_write = true
    DouyinNetService = { isNetworkSettled = true }
    DouyinDataService = {
        GetDataStore = function(_, id)
            return 0, {
                GetData = function()
                    return profiles[id] and 0 or -10001, profiles[id]
                end,
                UpdateData = function(_, _, update)
                    if not profiles[id] then
                        return -10001
                    end
                    if reject_write then
                        return -42
                    end
                    profiles[id] = update(profiles[id])
                    return 0, profiles[id]
                end,
                SetData = function(_, _, value)
                    if reject_write then
                        return -42
                    end
                    profiles[id] = value
                    return 0, value
                end,
            }
        end,
    }
    local state, status = PlayerState.load("daily_persisted")
    equal(status, "new")
    equal(PlayerState.save_daily(state, "2026-12-09"), 0)
    equal(PlayerState.quantity(state, STARSAND), 0)
    equal(#state.codex_unlocked_list, 0)
    equal(state.daily_gift_last_date, "")
    reject_write = false
    equal(PlayerState.save_daily(state, "2026-12-09"), 3)
    local next_session = PlayerState.load("daily_persisted")
    local stale_session = PlayerState.load("daily_persisted")
    equal(PlayerState.save_daily(next_session, "2026-12-09"), 0)
    equal(PlayerState.save_daily(next_session, "2026-12-10"), 3)
    local missed, conflict = PlayerState.save_daily(stale_session, "2026-12-10")
    equal(missed, 0)
    equal(conflict, "save_conflict")
    equal(PlayerState.quantity(stale_session, STARSAND), 3)
    local persisted = PlayerState.load("daily_persisted")
    equal(persisted.daily_gift_last_date, "2026-12-10")
    equal(PlayerState.quantity(persisted, STARSAND), 6)
    local other = PlayerState.load("daily_other")
    equal(PlayerState.save_daily(other, "2026-12-10"), 3)
    DouyinDataService, DouyinNetService = nil, nil
end

local function player_with_furnace()
    local state = PlayerState.new("crafter")
    local control = { locked = false, panel = false, restores = 0 }
    local craft = Craft.new(state, {
        lock = function()
            assert(not control.locked)
            control.locked = true
            return function()
                control.restores = control.restores + 1
                control.locked = false
            end
        end,
        open_panel = function() control.panel = true end,
        close_panel = function() control.panel = false end,
    })
    return state, control, craft
end

local function test_craft()
    local state, status, craft = player_with_furnace()
    local opened, reason = craft:open(0)
    equal(opened, false)
    equal(reason, "missing_materials")
    equal(status.restores, 0)
    PlayerState.add_item(state, STARSAND, 30)
    PlayerState.add_item(state, FEATHER, 1)
    assert(craft:open(0))
    assert(status.locked and status.panel)
    equal(craft:view(0).gold_width, 0.14)
    assert(craft:select_ingredient(FEATHER, 0.2))
    equal(craft:view(0).gold_width, 0.19)
    craft:tap(0.735) -- 42% on the gauge is gold only with the auxiliary.
    craft:tap(0.8)
    equal(#craft:view(1).hits, 1)
    equal(craft:view(1).score, 2)
    equal(craft:select_ingredient(FEATHER, 1), false)
    craft:tap(2.625)
    local earned = craft:tap(4.375)
    equal(earned.score, 6)
    equal(earned.item_id, "curio_cloud_kite")
    equal(PlayerState.quantity(state, FEATHER), 0)
    equal(PlayerState.quantity(state, STARSAND), 27)
    assert(not status.locked and not status.panel)

    assert(craft:open(10))
    craft:tap(10.53)
    craft:tap(12.97)
    earned = craft:tap(14.03)
    equal(earned.tier, "sr")
    equal(earned.score, 3)
    assert(not status.locked and not status.panel)

    assert(craft:open(20))
    equal(craft:exit().reason, "exited")
    equal(PlayerState.quantity(state, STARSAND), 24)
    assert(not status.locked and not status.panel)

    assert(craft:open(30))
    craft:tap(30.875)
    equal(craft:tick(44.99), nil)
    local timed_out = craft:tick(45)
    equal(timed_out.reason, "timeout")
    equal(timed_out.score, 2)
    equal(timed_out.tier, "r")
    equal(PlayerState.quantity(state, STARSAND), 21)
    assert(not status.locked and not status.panel)

    assert(craft:open(50))
    equal(craft:interrupt().reason, "interrupted")
    equal(PlayerState.quantity(state, STARSAND), 21)
    assert(not status.locked and not status.panel)
    equal(status.restores, 5)

    local original_open = craft.port.open_panel
    craft.port.open_panel = function()
        original_open()
        error("panel initialization failed")
    end
    local mounted, failed = craft:open(60)
    equal(mounted, false)
    equal(failed, "panel_failed")
    assert(not status.locked and not status.panel)
    equal(status.restores, 6)

    craft.port.open_panel = original_open
    local parallel, parallel_status, other_craft = player_with_furnace()
    PlayerState.add_item(parallel, STARSAND, 3)
    assert(craft:open(70))
    assert(other_craft:open(70))
    craft:exit()
    assert(not status.locked and parallel_status.locked)
    equal(other_craft:tick(85).tier, "r")
    assert(not parallel_status.locked)
end

local function test_pity()
    local state, control, craft = player_with_furnace()
    local function fail_at(now)
        assert(craft:open(now))
        craft:tap(now + 0.1)
        craft:tap(now + 1.65)
        return craft:tap(now + 3.4)
    end
    PlayerState.add_item(state, STARSAND, 15)
    state.altar_slots_state.curio_sky_lantern = true
    PlayerState.add_item(state, "curio_cloud_kite", 1)
    for i = 0, 3 do
        local result = fail_at(i * 10)
        equal(result.tier, "r")
        equal(result.pity, false)
    end
    local reward = fail_at(40)
    equal(reward.tier, "ssr")
    equal(reward.item_id, "curio_celadon_bell")
    equal(reward.pity, true)
    equal(state.crafts_without_ssr, 0)
    equal(control.restores, 5)

    for _, id in ipairs({ "curio_sky_lantern", "curio_cloud_kite", "curio_celadon_bell" }) do
        PlayerState.add_item(state, id, registry.items[id].max_stack)
    end
    PlayerState.add_item(state, STARSAND, 3)
    state.crafts_without_ssr = 4
    equal(fail_at(50).reason, "reward_full")
    equal(PlayerState.quantity(state, STARSAND), 3)
    equal(state.crafts_without_ssr, 4)
    assert(not control.locked and not control.panel)
end

test_guide()
test_daily()
test_daily_storage()
test_craft()
test_pity()
print("phase2 guide, collection, daily reward, craft, control restore, and pity: PASS")
