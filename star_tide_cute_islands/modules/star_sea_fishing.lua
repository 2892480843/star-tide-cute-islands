local registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local Fishing = {}
local rules = registry.gameplay.fishing
local CHEST = "fish_sunken_chest"
local WHALE = "fish_galaxy_whale"
local BADGE = "badge_fishing_pearl"
local FISH_SIZE_LIMIT = 9999
local CATCH_LIMIT = 999999
local EPSILON = 1e-9

local total_weight = 0
for _, id in ipairs(registry.fish_ids) do
    total_weight = total_weight + registry.fishing_weights[id]
end

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function clamp_unit(value)
    return math.max(0, math.min(1, value))
end

local function random_unit(random)
    local value = (random or math.random)()
    return finite(value) and clamp_unit(value) or 0
end

local function in_band(tension)
    return tension >= rules.safe_min and tension <= rules.safe_max
end

local function can_show(id, item)
    return id ~= CHEST and (item.rarity == "rare" or item.rarity == "legendary")
end

function Fishing.new(now)
    now = finite(now) and now or 0
    return {
        phase = "ready", start_at = now, updated_at = now,
        charge = 0, cast_strength = 0, tension = 0, safe_elapsed = 0,
        pressed = false, reel_elapsed = 0, last_input_elapsed = 0, pressure_step = 0,
    }
end

local function finish(round, phase, failure)
    round.phase, round.failure, round.pressed = phase, failure, false
end

local function apply_tension(round, slope, duration)
    local before = round.tension
    local entry = (rules.safe_min - before) / slope
    local exit = (rules.safe_max - before) / slope
    if slope < 0 then entry, exit = exit, entry end

    -- Count only the part of this frame the line spent inside the safety band.
    local start = math.max(0, entry)
    local stop = math.min(duration, exit)
    if stop >= start then
        local carried = start == 0 and round.safe_elapsed or 0
        local elapsed = carried + (stop - start)
        if elapsed + EPSILON >= rules.hold_seconds then
            local win_at = math.min(stop, start + rules.hold_seconds - carried)
            round.tension = clamp_unit(before + slope * win_at)
            round.safe_elapsed = rules.hold_seconds
            finish(round, "success")
            return
        end
        round.safe_elapsed = stop == duration and elapsed or 0
    else
        round.safe_elapsed = 0
    end

    round.tension = clamp_unit(before + slope * duration)
    if round.tension == 0 then finish(round, "failed", "fish_escaped") end
    if round.tension == 1 then finish(round, "failed", "line_broke") end
end

local function update_reel(round, elapsed)
    local idle_at = round.pressed and math.huge or round.last_input_elapsed + rules.idle_seconds
    local deadline = math.min(rules.reel_seconds_max, idle_at)
    local target = math.min(elapsed, deadline)

    while round.phase == "reeling" and round.reel_elapsed < target do
        local step = round.pressure_step
        local change_at = (step + 1) * rules.pressure_seconds
        local endpoint = math.min(target, change_at)
        local pressure = rules.pressure_drop[step % #rules.pressure_drop + 1]
        local slope = (round.pressed and rules.held_tension_per_second or 0) - pressure
        apply_tension(round, slope, endpoint - round.reel_elapsed)
        round.reel_elapsed = endpoint
        if endpoint == change_at then round.pressure_step = step + 1 end
    end

    if round.phase == "reeling" and elapsed >= deadline then
        finish(round, "failed", idle_at < rules.reel_seconds_max and "idle_timeout" or "reel_timeout")
    end
end

function Fishing.update(round, now)
    if not finite(now) or now < round.updated_at then return round.phase end
    round.updated_at = now

    if round.phase == "ready" then
        local position = ((now - round.start_at) % rules.charge_seconds) / rules.charge_seconds
        round.charge = 1 - math.abs(1 - 2 * position)
    elseif round.phase == "waiting" and now >= round.bite_at then
        round.phase = "reeling"
        round.tension = .45 + .08 * round.cast_strength
    end
    if round.phase == "reeling" then update_reel(round, now - round.bite_at) end
    return round.phase
end

function Fishing.cast(round, now, random)
    if round.phase ~= "ready" or not finite(now) or now < round.updated_at then return false end
    Fishing.update(round, now)
    local range = rules.bite_seconds_max - rules.bite_seconds_min
    round.bite_at = now + rules.bite_seconds_min + range * random_unit(random)
    round.cast_strength, round.phase = round.charge, "waiting"
    return true
end

function Fishing.tap(round, now)
    if not finite(now) or now < round.updated_at or Fishing.update(round, now) ~= "reeling" then return false end
    round.last_input_elapsed = round.reel_elapsed
    round.tension = clamp_unit(round.tension + rules.tap_tension)
    if not in_band(round.tension) then round.safe_elapsed = 0 end
    if round.tension == 1 then finish(round, "failed", "line_broke") end
    return true
end

function Fishing.hold(round, now, pressed)
    if not finite(now) or now < round.updated_at then return round.phase end
    if Fishing.update(round, now) == "reeling" and round.pressed ~= (pressed == true) then
        round.pressed, round.last_input_elapsed = pressed == true, round.reel_elapsed
    end
    return round.phase
end

local function choose_catch(random)
    local weight = random_unit(random) * total_weight
    for _, id in ipairs(registry.fish_ids) do
        weight = weight - registry.fishing_weights[id]
        if weight < 0 then return id end
    end
    return registry.fish_ids[#registry.fish_ids]
end

function Fishing.settle(round, profile, random)
    if round.settled then return nil, "already_settled" end
    if round.phase ~= "success" then return nil, "round_incomplete" end
    if type(profile) ~= "table" or type(profile.inventory_map) ~= "table"
        or type(profile.codex) ~= "table" or type(profile.fish_sizes) ~= "table"
        or type(profile.badges) ~= "table" then return nil, "profile_unavailable" end

    local id = choose_catch(random)
    local item = registry.items[id]
    local is_chest = id == CHEST
    local balance = PlayerState.quantity(profile, "coin_star")
    local coins = math.min(registry.items.coin_star.max_stack - balance, registry.fishing_coins[id])
    round.settled = true
    profile.inventory_map.coin_star = balance + coins
    profile.codex[id] = true
    profile.total_fish = profile.total_fish or 0
    if not is_chest then
        local sizes = profile.fish_sizes[id] or {}
        sizes.normal = math.min(FISH_SIZE_LIMIT, (sizes.normal or 0) + 1)
        profile.fish_sizes[id] = sizes
        profile.total_fish = math.min(CATCH_LIMIT, profile.total_fish + 1)
    end

    local badge_awarded = profile.badges[BADGE] ~= true
        and (profile.total_fish >= rules.badge_at_catches or id == WHALE)
    if badge_awarded then
        profile.badges[BADGE], profile.codex[BADGE], profile.inventory_map[BADGE] = true, true, 1
    end
    return {
        id = id, name = item.name, rarity = item.rarity, coins = coins,
        badge_awarded = badge_awarded, total_fish = profile.total_fish,
        is_chest = is_chest, display = can_show(id, item),
    }
end

local function found(profile, id)
    if not profile then return false end
    if profile.codex and profile.codex[id] == true then return true end
    if PlayerState.quantity(profile, id) > 0 then return true end
    local sizes = profile.fish_sizes and profile.fish_sizes[id]
    if sizes then
        for _, size in ipairs(registry.fish_sizes) do
            if (sizes[size] or 0) > 0 then return true end
        end
    end
    return false
end

function Fishing.catalog(profile)
    local items = {}
    for _, id in ipairs(registry.fish_ids) do
        local item = registry.items[id]
        items[#items + 1] = {
            id = id, name = item.name, rarity = item.rarity,
            found = found(profile, id), is_chest = id == CHEST,
        }
    end
    return items
end

function Fishing.display_ids(profile)
    local ids = {}
    for _, id in ipairs(registry.fish_ids) do
        if can_show(id, registry.items[id]) and found(profile, id) then ids[#ids + 1] = id end
    end
    return ids
end

return Fishing
