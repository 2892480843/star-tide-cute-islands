local Registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Rules = require("modules.stargazing_altar")

local slots = Registry.altar_slots
local currency, mount = "coin_star", "mount_star_kite"
local assertions = 0

local function equal(actual, expected)
    assert(actual == expected, ("expected %s, received %s"):format(tostring(expected), tostring(actual)))
    assertions = assertions + 1
end

local positions = {
    { x = 10, y = 10, z = 10 },
    { x = 12, y = 10, z = 10 },
    { x = 60, y = 10, z = 10 },
    { x = 70, y = 10, z = 10 },
    { x = 80, y = 10, z = 10 },
}
local first, second = slots[1].item_id, slots[2].item_id
local player = PlayerState.restore("viewer", {
    inventory_map = { [currency] = 7, mat_cloud_sugar = 11 },
    codex = { [first] = true, fish_galaxy_whale = true },
    west_puzzle_solved = true,
})

equal(Rules.nearest(player, positions[1], {}), nil)
equal(Rules.nearest(player, nil, positions), nil)
equal(Rules.nearest(player, { x = 10, y = 13, z = 10 }, positions), 1)
equal(Rules.nearest(player, { x = 10, y = 13.01, z = 10 }, positions), nil)
equal(Rules.nearest(player, { x = 10, y = 12.5, z = 12 }, positions), nil)
equal(Rules.nearest(player, { x = 11, y = 10, z = 10 }, positions), 1)
equal(Rules.nearest(player, { x = 11.1, y = 10, z = 10 }, positions), 2)
equal(Rules.prompt(player, 0), nil)
equal(Rules.lit_count(player), 0)
equal(Rules.all_lit(player), false)
equal(Rules.unlock(player), false)

local activities = { "百工炼灯坊", "跑酷", "机关", "银河胖胖鲸", "东、南、西检查点" }
for i, slot in ipairs(slots) do
    local prompt = Rules.prompt(player, i)
    equal(prompt.name, Registry.items[slot.item_id].name)
    equal(prompt.island, Registry.islands[Registry.island_order[i]].name)
    equal(prompt.index, i)
    equal(prompt.owned, false)
    equal(prompt.hint:find(activities[i], 1, true) ~= nil, true)
end

local ok, reason, finished = Rules.light(player, 1, positions[1], positions)
equal(ok, false)
equal(reason, "missing")
equal(finished, false)
equal(player.inventory_map[currency], 7)
equal(player.altar_slots[first], false)

player.badges[first] = true
player.inventory_map[second] = 1
equal(Rules.prompt(player, 1).owned, true)
equal(Rules.prompt(player, 2).owned, true)
equal(select(2, Rules.light(player, 1, { x = 10, y = 13.01, z = 10 }, positions)), "out_of_range")
equal(select(2, Rules.light(player, 1, positions[2], positions)), "out_of_range")
ok, reason, finished = Rules.light(player, 1, { x = 10, y = 13, z = 10 }, positions)
equal(ok, true)
equal(reason, "lit")
equal(finished, false)
equal(player.altar_slots[first], true)
equal(player.inventory_map[currency], 27)
equal(player.codex[currency], true)
equal(Rules.nearest(player, positions[1], positions), 2)
equal(select(2, Rules.light(player, 1, positions[1], positions)), "already_lit")
equal(player.inventory_map[currency], 27)

equal(Rules.light(player, 2, positions[2], positions), true)
equal(player.inventory_map[second], 1)
equal(player.inventory_map[currency], 47)
player = PlayerState.restore("viewer", player)
equal(Rules.lit_count(player), 2)
equal(select(2, Rules.light(player, 2, positions[2], positions)), "already_lit")
equal(player.inventory_map[currency], 47)

for i = 3, #slots do
    player.badges[slots[i].item_id] = true
    ok, reason, finished = Rules.light(player, i, positions[i], positions)
    equal(ok, true)
    equal(reason, "lit")
    equal(finished, i == #slots)
    equal(Rules.all_lit(player), i == #slots)
end
equal(player.inventory_map[currency], 107)
equal(player.inventory_map.mat_cloud_sugar, 11)
equal(player.codex.fish_galaxy_whale, true)
equal(player.west_puzzle_solved, true)
equal(player.mount_unlocked, false)
equal(Rules.nearest(player, positions[5], positions), nil)

player = PlayerState.restore("viewer", player)
equal(Rules.unlock(player), true)
equal(player.mount_unlocked, true)
equal(player.inventory_map[mount], 1)
equal(player.codex[mount], true)
equal(Rules.unlock(player), false)
player = PlayerState.restore("viewer", player)
equal(Rules.all_lit(player), true)
equal(player.inventory_map[currency], 107)
equal(Rules.unlock(player), false)
equal(player.mount_unlocked, true)
equal(player.inventory_map[mount], 1)
equal(player.codex[mount], true)

local cap = Registry.items[currency].max_stack
local capped = PlayerState.restore("capped", {
    inventory_map = { [currency] = cap - 19, [first] = 1 },
})
equal(Rules.prompt(capped, 1).reward_full, true)
equal(select(2, Rules.light(capped, 1, positions[1], positions)), "reward_full")
equal(capped.inventory_map[currency], cap - 19)
equal(capped.altar_slots[first], false)
capped.inventory_map[currency] = cap - 20
equal(Rules.prompt(capped, 1).reward_full, false)
equal(Rules.light(capped, 1, positions[1], positions), true)
capped = PlayerState.restore("capped", capped)
equal(capped.inventory_map[currency], cap)
equal(capped.altar_slots[first], true)
equal(capped.inventory_map[first], 1)

print(("Stargazing altar assertions passed: %d"):format(assertions))
