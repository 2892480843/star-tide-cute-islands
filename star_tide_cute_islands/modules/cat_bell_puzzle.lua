local registry = require("config.world_registry")

local Puzzle = {}
local NOTE_COUNT = #registry.chime_order
local BADGE = "badge_puzzle_bell"
local COINS = "coin_star"
local REWARD = 30

function Puzzle.restore(profile)
    local claimed = profile.badges[BADGE] == true
    local bridge = claimed or profile.west_bridge_opened == true
    local gate = bridge or profile.west_puzzle_solved == true
    return {
        notes = gate and NOTE_COUNT or 0, gate = gate, bridge = bridge, claimed = claimed,
        plates = { bridge and 1 or false, bridge and 2 or false },
    }
end

function Puzzle.strike(state, index)
    if state.gate then return "note" end
    if index ~= state.notes + 1 then
        state.notes = 0
        return "wrong"
    end
    state.notes = index
    if index < NOTE_COUNT then return "correct" end
    state.gate = true
    return "gate"
end

function Puzzle.press(state, ball, plate)
    if not state.gate or state.bridge or state.plates[plate] or
        state.plates[1] == ball or state.plates[2] == ball then
        return nil
    end
    state.plates[plate] = ball
    state.bridge = state.plates[1] ~= false and state.plates[2] ~= false
    return state.bridge and "bridge" or "plate"
end

function Puzzle.claim(state, profile)
    if not state.bridge or not state.gate then return nil, "locked" end
    if state.claimed or profile.badges[BADGE] then return nil, "claimed" end
    local balance = profile.inventory_map[COINS]
    if balance > registry.items[COINS].max_stack - REWARD then return nil, "wallet_full" end

    -- One profile write commits the receipt, milestone flags, and both grants.
    profile.inventory_map[COINS] = balance + REWARD
    profile.inventory_map[BADGE] = 1
    profile.badges[BADGE] = true
    profile.codex[BADGE], profile.codex[COINS] = true, true
    profile.west_puzzle_solved, profile.west_bridge_opened = true, true
    state.claimed = true
    return REWARD
end

return Puzzle
