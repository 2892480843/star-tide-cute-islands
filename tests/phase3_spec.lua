local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Explore = require("modules.explore_and_puzzle")

local anchors = registry.anchors

local function equal(value, expected)
    assert(value == expected, string.format("expected %s, got %s", tostring(expected), tostring(value)))
end

local function near(value, expected, tolerance)
    assert(math.abs(value - expected) <= tolerance, string.format("expected %.4f near %.4f", value, expected))
end

local function avatar(position)
    return { position = position, locked = false, grounded = true, restores = 0 }
end

local function create(state)
    local port = { events = {}, changes = 0, fades = {} }
    local function lock(actor)
        if actor.locked then
            return nil
        end
        actor.locked = true
        return function()
            actor.locked = false
            actor.restores = actor.restores + 1
        end
    end
    port.lock = lock
    port.launch = function(actor, velocity)
        actor.velocity = velocity
        return lock(actor)
    end
    port.warp = function(actor, target)
        actor.position = target
        actor.warps = (actor.warps or 0) + 1
    end
    port.ride = function(actor, target)
        actor.position = target
    end
    port.fade = function(alpha) port.fades[#port.fades + 1] = alpha end
    port.changed = function() port.changes = port.changes + 1 end
    port.effect = function(...) port.events[#port.events + 1] = { ... } end
    return Explore.new(state, port), port
end

local function tick(play, now, actor, interrupted)
    play:update(now, actor, actor and actor.position, actor and actor.grounded, true, interrupted)
end

local function activate(play, id, now, actor, can_change)
    return play:activate(id, now, actor, actor.position, actor.grounded, can_change ~= false)
end

local function test_lotus_and_cloud()
    local state = PlayerState.new("walker")
    PlayerState.add_item(state, "mat_starsand", 5)
    local play, port = create(state)
    local actor = avatar({ x = 64, y = 0.02, z = 7 })
    tick(play, 1, actor)
    actor.position = { x = 66, y = 0.02, z = 7 }
    tick(play, 1.5, actor)
    equal(play.motion.kind, "lotus")
    equal(actor.locked, true)
    assert(actor.velocity.x > 0 and actor.velocity.y == 10 and actor.velocity.z == 0)
    -- Grounded coordinates from the previous frame must not end the native jump immediately.
    tick(play, 1.6, actor)
    equal(actor.restores, 0)
    actor.position = { x = 71, y = 3.4, z = 7 }
    actor.grounded = false
    tick(play, 2, actor)
    actor.position = { x = 72, y = 2.002, z = 7 }
    actor.grounded = true
    tick(play, 2.55, actor)
    equal(actor.restores, 1)

    actor.position = { x = 72, y = 2.002, z = 9.8 }
    tick(play, 2.7, actor)
    actor.grounded = false
    actor.position = { x = 72, y = -8, z = 12 }
    tick(play, 3, actor)
    equal(play.rescue, nil)
    actor.position = { x = 72, y = -8.01, z = 12 }
    tick(play, 3.1, actor)
    assert(play.rescue)
    tick(play, 3.25, actor)
    assert(port.fades[#port.fades] > 0.5)
    equal(actor.warps, nil)
    tick(play, 3.30, actor)
    equal(actor.warps, 1)
    equal(actor.position.x, 72)
    near(actor.position.y, 2.13, 1e-6)
    equal(actor.position.z, 9.8)
    tick(play, 3.8, actor)
    equal(play.rescue, nil)
    equal(port.fades[#port.fades], 0)
    equal(PlayerState.quantity(state, "mat_starsand"), 5)

    local newcomer = avatar({ x = 0, y = -9, z = -18 })
    local fresh = create(PlayerState.new("newcomer"))
    newcomer.grounded = false
    tick(fresh, 4, newcomer)
    tick(fresh, 4.20, newcomer)
    equal(newcomer.position.x, anchors.spawn.position.x)
    equal(newcomer.position.z, anchors.spawn.position.z)
end

local function test_zip()
    local play = create(PlayerState.new("rider"))
    local actor = avatar(anchors.zip_start.position)
    tick(play, 9, actor)
    equal(activate(play, "zip_start", 10, actor), "riding")
    assert(actor.locked)
    equal(play:interaction(actor.position, false), "zip_exit")
    actor.grounded = false
    tick(play, 13, actor)
    assert(actor.position.x < 80 and actor.position.x > 36 and actor.position.y > 8)
    tick(play, 15.99, actor)
    equal(actor.restores, 0)
    tick(play, 16, actor)
    equal(actor.position.x, anchors.zip_end.position.x)
    equal(actor.position.z, anchors.zip_end.position.z)
    equal(actor.restores, 0)
    actor.grounded = true
    tick(play, 16.10, actor)
    equal(actor.restores, 1)
    equal(play.motion, nil)
    equal(play:interaction(actor.position, true), nil)

    actor.position = anchors.zip_start.position
    tick(play, 20, actor)
    equal(activate(play, "zip_start", 20.5, actor), "riding")
    equal(activate(play, "zip_exit", 21, actor), "cancelled")
    equal(actor.restores, 2)
    assert(actor.position.x > 90)

    equal(activate(play, "zip_start", 22, actor), "riding")
    actor.position = { x = 74, y = 9, z = 14 }
    tick(play, 22.1, actor)
    equal(play.motion, nil)
    equal(actor.restores, 3)
    assert(actor.position.x > 90)

    equal(activate(play, "zip_start", 23, actor), "riding")
    tick(play, 25, actor, true)
    equal(actor.restores, 4)
    equal(play.motion, nil)

    equal(activate(play, "zip_start", 26, actor), "riding")
    tick(play, 26.04, nil)
    equal(actor.restores, 5)
    equal(play.motion, nil)

    actor.position = anchors.zip_start.position
    tick(play, 30, actor)
    equal(activate(play, "zip_start", 30.5, actor), "riding")
    actor.position = { x = 97, y = -9, z = 11 }
    actor.grounded = false
    tick(play, 32.25, actor, true)
    equal(actor.restores, 6)
    assert(play.rescue)
    tick(play, 32.48, actor)
    equal(actor.position.x, anchors.zip_start.position.x)
    near(actor.position.y, anchors.zip_start.position.y + 0.13, 1e-6)
end

local function test_west_chimes_and_chest()
    local state = PlayerState.new("bellkeeper")
    local play, port = create(state)
    local actor = avatar(anchors.west_chest.position)
    equal(activate(play, "west_chest", 0, actor), "locked")
    local function ring(id, time)
        actor.position = anchors[id].position
        return activate(play, id, time, actor)
    end
    equal(ring("chime_blue", 1), "step")
    equal(ring("chime_cyan", 1.1), "ignored")
    equal(ring("chime_amber", 1.35), "wrong")
    equal(play.chime_progress, 0)
    equal(state.puzzle_west_solved, false)
    equal(ring("chime_cyan", 1.7), "wrong")
    equal(ring("chime_blue", 2.05), "step")
    equal(ring("chime_cyan", 2.4), "step")
    equal(ring("chime_amber", 2.8), "solved")
    equal(state.puzzle_west_solved, true)
    equal(port.changes, 1)
    equal(ring("chime_amber", 3.15), "already_solved")
    equal(port.changes, 1)

    actor.position = anchors.west_chest.position
    PlayerState.add_item(state, "mat_celadon_shard", 19)
    equal(activate(play, "west_chest", 4, actor, false), "profile_pending")
    equal(activate(play, "west_chest", 4.5, actor), "inventory_full")
    equal(state.west_chest_claimed, false)
    equal(PlayerState.quantity(state, "curio_celadon_bell"), 0)
    PlayerState.remove_item(state, "mat_celadon_shard", 1)
    equal(activate(play, "west_chest", 5, actor), "claimed")
    equal(state.west_chest_claimed, true)
    equal(PlayerState.quantity(state, "curio_celadon_bell"), 1)
    equal(PlayerState.quantity(state, "mat_celadon_shard"), 20)
    equal(activate(play, "west_chest", 6, actor), "already_claimed")
    equal(port.changes, 2)
    local other = create(PlayerState.new("other_bellkeeper"))
    equal(activate(other, "west_chest", 7, actor), "locked")
end

local function test_west_persistence()
    local database = {}
    DouyinNetService = { isNetworkSettled = true }
    DouyinDataService = {
        GetDataStore = function(_, key)
            return 0, {
                GetData = function() return database[key] and 0 or -10001, database[key] end,
                UpdateData = function(_, _, update)
                    if not database[key] then
                        return -10001
                    end
                    database[key] = update(database[key])
                    return 0, database[key]
                end,
                SetData = function(_, _, value)
                    database[key] = value
                    return 0, value
                end,
            }
        end,
    }

    local state = PlayerState.load("tester")
    equal(PlayerState.solve_west_puzzle(state), true)
    equal(PlayerState.save(state), true)
    state = PlayerState.load("tester")
    equal(state.puzzle_west_solved, true)
    equal(state.west_chest_claimed, false)
    equal(PlayerState.claim_west_chest(state), "claimed")
    equal(PlayerState.save(state), true)
    state = PlayerState.load("tester")
    equal(state.west_chest_claimed, true)
    equal(PlayerState.claim_west_chest(state), "already_claimed")
    equal(PlayerState.quantity(state, "curio_celadon_bell"), 1)
    equal(PlayerState.quantity(state, "mat_celadon_shard"), 2)
    equal(PlayerState.load("other_tester").puzzle_west_solved, false)
    DouyinNetService, DouyinDataService = nil, nil
end

test_lotus_and_cloud()
test_zip()
test_west_chimes_and_chest()
test_west_persistence()
print("phase3 lotus, cloud rescue, zipline, chime order, and persisted chest: PASS")
