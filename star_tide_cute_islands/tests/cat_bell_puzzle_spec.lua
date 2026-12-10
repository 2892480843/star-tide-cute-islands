local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Puzzle = require("modules.cat_bell_puzzle")

local badge = "badge_puzzle_bell"
local assertions = 0
local function equal(actual, expected)
    assert(actual == expected, ("expected %s, received %s"):format(tostring(expected), tostring(actual)))
    assertions = assertions + 1
end

local players, payloads = {}, {}
dkjson = {
    encode = function(profile)
        local key = tostring(#payloads + 1)
        payloads[#payloads + 1] = profile
        return key
    end,
    decode = function(value) return payloads[tonumber(value)], #value + 1 end,
}
DouyinNetService = { isNetworkSettled = true }
DouyinDataService = { GetDataStore = function(name, player, shared)
    equal(name, "star_cute_player")
    equal(shared, false)
    return 0, {
        GetData = function(_, key)
            equal(key, "profile")
            return players[player] and 0 or -10001, players[player]
        end,
        SetData = function(_, key, encoded)
            equal(key, "profile")
            players[player] = encoded
            return 0
        end,
        UpdateData = function(_, key, update)
            equal(key, "profile")
            if not players[player] then return -10001 end
            players[player] = update(players[player])
            return 0
        end,
    }
end }

local profile = PlayerState.load("west-test")
profile.inventory_map.coin_star, profile.inventory_map.mat_starsand = 17, 8
profile.unlocked_islands.north, profile.records.parkour_best_ms = true, 10300
equal(PlayerState.save(profile), true)
local stale = PlayerState.load("west-test")
local stage = Puzzle.restore(profile)
equal(Puzzle.press(stage, 1, 1), nil)
equal(select(2, Puzzle.claim(stage, profile)), "locked")
equal(Puzzle.strike(stage, 1), "correct")
equal(Puzzle.strike(stage, 3), "wrong")
equal(stage.notes, 0)
for i = 1, 4 do equal(Puzzle.strike(stage, i), "correct") end
equal(Puzzle.strike(stage, 5), "gate")
equal(Puzzle.press(stage, 2, 1), "plate")
equal(Puzzle.press(stage, 2, 2), nil)
equal(Puzzle.press(stage, 1, 1), nil)
equal(select(2, Puzzle.claim(stage, profile)), "locked")
equal(Puzzle.press(stage, 1, 2), "bridge")
equal(Puzzle.claim(stage, profile), 30)
equal(Puzzle.claim(stage, profile), nil)
equal(PlayerState.save(profile), true)
stale.inventory_map.coin_star = 999
equal(select(2, PlayerState.save(stale)), "save_conflict")

local reloaded, mode = PlayerState.load("west-test")
equal(mode, "loaded")
stage = Puzzle.restore(reloaded)
equal(stage.gate, true)
equal(stage.bridge, true)
equal(stage.claimed, true)
equal(reloaded.inventory_map[badge], 1)
equal(reloaded.inventory_map.coin_star, 47)
equal(reloaded.inventory_map.mat_starsand, 8)
equal(reloaded.unlocked_islands.north, true)
equal(reloaded.records.parkour_best_ms, 10300)
equal(Puzzle.claim(stage, reloaded), nil)

local old = PlayerState.restore("old", { altar_slots = { [badge] = true } })
equal(Puzzle.restore(old).claimed, true)
local other = PlayerState.load("other")
equal(other.inventory_map.coin_star, 0)
equal(Puzzle.restore(other).bridge, false)
other.west_puzzle_solved, other.west_bridge_opened = true, true
stage = Puzzle.restore(other)
other.inventory_map.coin_star = registry.items.coin_star.max_stack - 29
equal(select(2, Puzzle.claim(stage, other)), "wallet_full")
equal(stage.claimed, false)
other.inventory_map.coin_star = other.inventory_map.coin_star - 1
equal(Puzzle.claim(stage, other), 30)
equal(other.inventory_map.coin_star, registry.items.coin_star.max_stack)
print(("Cat bell puzzle assertions passed: %d"):format(assertions))
