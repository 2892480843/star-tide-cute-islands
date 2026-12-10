local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Fishing = require("modules.star_sea_fishing")
local rules = registry.gameplay.fishing

local checks = 0
local function equal(actual, expected)
    checks = checks + 1
    assert(actual == expected, "Expected " .. tostring(expected) .. ", found " .. tostring(actual))
end

local function near(actual, expected)
    checks = checks + 1
    assert(math.abs(actual - expected) < 1e-7,
        "Expected " .. tostring(expected) .. ", found " .. tostring(actual))
end

local function fixed(value)
    return function() return value end
end

local function cast(now, roll)
    local round = Fishing.new(now)
    equal(Fishing.cast(round, now, fixed(roll or 0)), true)
    return round
end

local function reel_with_taps(round)
    local start = round.bite_at
    for frame = 0, 120 do
        local now = start + frame / 20
        Fishing.update(round, now)
        if round.phase ~= "reeling" then return end
        if round.tension < rules.safe_min + .07 then Fishing.tap(round, now) end
    end
end

local function reel_with_hold(round)
    local start = round.bite_at
    for frame = 0, 120 do
        local now = start + frame / 20
        Fishing.update(round, now)
        if round.phase ~= "reeling" then return end
        if round.tension < rules.safe_min + .07 then
            Fishing.hold(round, now, true)
        elseif round.tension > rules.safe_max - .07 then
            Fishing.hold(round, now, false)
        end
    end
end

local function won(now, roll)
    local round = cast(now, roll)
    reel_with_taps(round)
    equal(round.phase, "success")
    equal(round.safe_elapsed, 4)
    return round
end

-- The charge animation captures its sampled strength, and both bite limits are inclusive.
local round = Fishing.new(30)
equal(round.phase, "ready")
near(round.charge, 0)
Fishing.update(round, 30 + rules.charge_seconds / 4)
near(round.charge, .5)
equal(Fishing.cast(round, 30 + rules.charge_seconds / 2, fixed(1)), true)
near(round.cast_strength, 1)
local cast_at = 30 + rules.charge_seconds / 2
near(round.bite_at, cast_at + 3)
equal(Fishing.cast(round, cast_at + 1, fixed(0)), false)
equal(Fishing.tap(round, round.bite_at - .001), false)
equal(Fishing.update(round, round.bite_at - .000001), "waiting")
equal(Fishing.update(round, round.bite_at), "reeling")
near(round.safe_elapsed, 0)
near(cast(50).bite_at, 52)
near(cast(70, .27).bite_at, 72.27)

-- Stepping across a bite or a pressure change produces the same elapsed time and tension.
local smooth, skipped = cast(100), cast(100)
for frame = 1, 35 do Fishing.update(smooth, 100 + frame / 10) end
Fishing.update(skipped, 103.5)
near(smooth.safe_elapsed, skipped.safe_elapsed)
near(smooth.tension, skipped.tension)
equal(Fishing.tap(skipped, 103.4), false)

round = cast(180)
Fishing.update(round, round.bite_at + .4)
assert(round.safe_elapsed > 0)
assert(Fishing.tap(round, round.bite_at + .4))
assert(Fishing.tap(round, round.bite_at + .4))
assert(round.tension > rules.safe_max)
near(round.safe_elapsed, 0)
Fishing.update(round, round.bite_at + 1)
assert(round.tension < rules.safe_max)
assert(round.safe_elapsed > 0 and round.safe_elapsed < .6)
equal(Fishing.update(round, round.bite_at + 4), "failed")
equal(round.failure, "idle_timeout")

round = cast(200)
equal(Fishing.hold(round, round.bite_at, true), "reeling")
equal(Fishing.update(round, round.bite_at + 3), "failed")
equal(round.failure, "line_broke")
near(round.tension, 1)

round = cast(220)
Fishing.update(round, round.bite_at + 2.5)
Fishing.hold(round, round.bite_at + 2.5, true)
Fishing.hold(round, round.bite_at + 2.51, false)
equal(Fishing.update(round, round.bite_at + 4.8), "failed")
equal(round.failure, "fish_escaped")
near(round.tension, 0)

round = cast(240)
reel_with_hold(round)
equal(round.phase, "success")
near(round.safe_elapsed, 4)
equal(Fishing.hold(round, round.bite_at + 12, true), "success")
equal(Fishing.tap(round, round.bite_at + 12), false)

round = cast(260)
for frame = 0, 79 do
    local now = round.bite_at + frame / 20
    equal(Fishing.update(round, now), "reeling")
    if round.tension < rules.safe_min + .07 then Fishing.tap(round, now) end
end
equal(Fishing.update(round, round.bite_at + 3.999), "reeling")
near(round.safe_elapsed, 3.999)
equal(Fishing.update(round, round.bite_at + 4), "success")
near(round.safe_elapsed, 4)

round = cast(280)
for frame = 0, 239 do
    local now = round.bite_at + frame / 20
    assert(Fishing.update(round, now) == "reeling")
    if round.tension < .55 then
        Fishing.tap(round, now)
        Fishing.tap(round, now)
    end
end
equal(Fishing.update(round, round.bite_at + 11.999), "reeling")
equal(Fishing.update(round, round.bite_at + 12), "failed")
equal(round.failure, "reel_timeout")

-- Every registry outcome is reachable, real fish receive a size, and chests stay out of the display.
local total_weight = 0
for _, id in ipairs(registry.fish_ids) do total_weight = total_weight + registry.fishing_weights[id] end
local next_weight, first_catches, coin_total = 0, 0, 0
local player = PlayerState.new("angler_one")
local other = PlayerState.new("angler_two")
local names = Fishing.catalog(player)
equal(#names, 9)
for _, item in ipairs(names) do equal(item.found, false) end
local used_ids = {}
for _, id in ipairs(registry.fish_ids) do
    local weight = registry.fishing_weights[id]
    local unit = (next_weight + weight / 2) / total_weight
    next_weight = next_weight + weight
    round = won(300 + next_weight * 20)
    local catch, reason = Fishing.settle(round, player, fixed(unit))
    assert(catch, reason)
    local item = registry.items[id]
    local chest = id == "fish_sunken_chest"
    equal(catch.id, id)
    equal(catch.name, item.name)
    equal(catch.rarity, item.rarity)
    equal(catch.is_chest, chest)
    equal(catch.display, not chest and item.rarity ~= "common")
    equal(used_ids[id], nil)
    used_ids[id] = true
    if not chest then first_catches = first_catches + 1 end
    equal(player.codex[id], true)
    equal(player.fish_sizes[id].normal, chest and 0 or 1)
    equal(catch.total_fish, first_catches)
    equal(catch.badge_awarded, not chest and first_catches == rules.badge_at_catches)
    assert(catch.coins > 0)
    coin_total = coin_total + catch.coins
    equal(player.inventory_map.coin_star, coin_total)
    local replay, replay_reason = Fishing.settle(round, player, fixed(unit))
    equal(replay, nil)
    equal(replay_reason, "already_settled")
    equal(Fishing.settle(round, other, fixed(unit)), nil)
end
equal(player.total_fish, 8)
equal(other.total_fish, 0)
equal(other.inventory_map.coin_star, 0)
equal(player.badges.badge_fishing_pearl, true)
equal(player.inventory_map.badge_fishing_pearl, 1)
equal(player.codex.badge_fishing_pearl, true)
local showcase = Fishing.display_ids(player)
equal(#showcase, 5)
for _, id in ipairs(showcase) do
    assert(id ~= "fish_sunken_chest" and registry.items[id].rarity ~= "common")
end
for _, item in ipairs(Fishing.catalog(player)) do equal(item.found, true) end

local legacy = PlayerState.restore("legacy", {
    schema_version = 1, total_fish = 4,
    inventory_map = { coin_star = 999998, mat_starsand = 3 },
    fish_sizes = { fish_sunken_chest = { giant = 1 }, fish_moon_koi = { shiny = 2 } },
    records = { parkour_best_ms = 12345 },
})
equal(Fishing.display_ids(legacy)[1], "fish_moon_koi")
local old_catalog = {}
for _, item in ipairs(Fishing.catalog(legacy)) do old_catalog[item.id] = item end
equal(old_catalog.fish_sunken_chest.is_chest, true)
equal(old_catalog.fish_sunken_chest.found, true)
equal(old_catalog.fish_star_ray.found, false)
equal(old_catalog.fish_galaxy_whale.found, false)
local first = assert(Fishing.settle(won(6000), legacy, fixed(0)))
equal(first.id, "fish_star")
equal(first.coins, 1)
equal(first.badge_awarded, true)
equal(Fishing.settle(won(6020), legacy, fixed(0)).coins, 0)
local restored, status = PlayerState.restore("legacy", legacy)
equal(status, "loaded")
equal(restored.total_fish, 6)
equal(restored.inventory_map.coin_star, 999999)
equal(restored.inventory_map.mat_starsand, 3)
equal(restored.fish_sizes.fish_sunken_chest.giant, 1)
equal(restored.fish_sizes.fish_moon_koi.shiny, 2)
equal(restored.fish_sizes.fish_star.normal, 2)
equal(restored.fish_sizes.fish_star_ray.normal, 0)
equal(restored.records.parkour_best_ms, 12345)

local whale = assert(Fishing.settle(won(7000), other, fixed(1)))
equal(whale.id, "fish_galaxy_whale")
equal(whale.total_fish, 1)
equal(whale.badge_awarded, true)
equal(Fishing.settle(won(7020), other, fixed(1)).badge_awarded, false)
equal(other.inventory_map.badge_fishing_pearl, 1)

local empty = Fishing.new(9000)
local invalid, incomplete = Fishing.settle(empty, other, fixed(1))
equal(invalid, nil)
equal(incomplete, "round_incomplete")
equal(other.total_fish, 2)

print("Star sea fishing checks passed: " .. checks)
