local Registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local Rules = { radius = 3, reward = 20 }
local slots = Registry.altar_slots
local currency, mount = "coin_star", "mount_star_kite"
local coin_cap = Registry.items[currency].max_stack
local sources = {
    badge_craft_lantern = { island = "main", hint = "在百工炼灯坊炼出 SSR 品质" },
    badge_parkour_wing = { island = "east", hint = "完成岛上的跑酷路线" },
    badge_puzzle_bell = { island = "west", hint = "解开猫铃机关并开启宝箱" },
    badge_fishing_pearl = { island = "south", hint = ("成功垂钓 %d 次，或钓到%s"):format(
        Registry.gameplay.fishing.badge_at_catches, Registry.items.fish_galaxy_whale.name) },
    badge_race_trophy = { island = "north", hint = "沿星轨依次经过东、南、西检查点并返回起点" },
}

local function owns_badge(profile, item)
    return profile.badges[item] == true or PlayerState.quantity(profile, item) > 0
end

function Rules.nearest(profile, position, positions)
    if not position or not positions then return nil end
    local nearest_index, nearest_distance
    for index, slot in ipairs(slots) do
        local point = positions[index]
        if point and profile.altar_slots[slot.item_id] ~= true then
            local dx, dy, dz = point.x - position.x, point.y - position.y, point.z - position.z
            local distance = dx * dx + dy * dy + dz * dz
            if distance <= Rules.radius ^ 2 and (not nearest_distance or distance < nearest_distance) then
                nearest_index, nearest_distance = index, distance
            end
        end
    end
    return nearest_index
end

function Rules.prompt(profile, index)
    local slot = slots[index]
    if not slot then return nil end
    local item = slot.item_id
    local source = sources[item]
    return {
        index = index, item_id = item, name = Registry.items[item].name,
        island = Registry.islands[source.island].name, hint = source.hint,
        owned = owns_badge(profile, item), lit = profile.altar_slots[item] == true,
        reward_full = PlayerState.quantity(profile, currency) > coin_cap - Rules.reward,
    }
end

function Rules.lit_count(profile)
    local count = 0
    for _, slot in ipairs(slots) do
        if profile.altar_slots[slot.item_id] == true then count = count + 1 end
    end
    return count
end

function Rules.all_lit(profile)
    return Rules.lit_count(profile) == #slots
end

function Rules.light(profile, index, position, positions)
    local slot = slots[index]
    if not slot then return false, "invalid_slot", false end
    local item = slot.item_id
    if profile.altar_slots[item] == true then return false, "already_lit", false end
    if Rules.nearest(profile, position, positions) ~= index then return false, "out_of_range", false end
    if not owns_badge(profile, item) then return false, "missing", false end

    local balance = PlayerState.quantity(profile, currency)
    if balance > coin_cap - Rules.reward then return false, "reward_full", false end
    -- Keep the slot and its full reward in the same profile update.
    profile.altar_slots[item] = true
    profile.inventory_map[currency], profile.codex[currency] = balance + Rules.reward, true
    return true, "lit", Rules.all_lit(profile)
end

function Rules.unlock(profile)
    if not Rules.all_lit(profile) then return false end
    if profile.mount_unlocked == true and profile.inventory_map[mount] == 1 and profile.codex[mount] == true then
        return false
    end
    profile.mount_unlocked, profile.inventory_map[mount], profile.codex[mount] = true, 1, true
    return true
end

return Rules
