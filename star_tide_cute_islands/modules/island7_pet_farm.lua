local registry = require("config.world_registry")
local Link = require("modules.world_interconnect")

local Farm = { plot_count = 6, nest_count = 4, growth_seconds = 45, coin_seconds = 30, coin_limit = 10, seed_cost = 5 }
Farm.crops = {
    { id = "fruit_starberry", name = "星莓", coins = 15 },
    { id = "fruit_cloud_pumpkin", name = "云朵南瓜", coins = 20 },
    { id = "fruit_golden_sunflower", name = "黄金向日葵", coins = 25 },
}
Farm.offers = {
    { id = "headwear_cat_ears", slot = "head", coins = 24, crop = 1, fruit = 2 },
    { id = "headwear_star_crown", slot = "head", coins = 40, crop = 3, fruit = 2 },
    { id = "headwear_cloud_hat", slot = "head", coins = 32, crop = 2, fruit = 2 },
    { id = "trail_kite_prism", slot = "trail", coins = 55, crop = 3, fruit = 3 },
    { id = "trail_kart_prism", slot = "trail", coins = 55, crop = 1, fruit = 3 },
}

local currency = "coin_star"
local wallet_limit = registry.items[currency].max_stack
local stamp_limit = 4102444800
local pet_ids = {}
for _, id in ipairs(registry.pet_ids) do pet_ids[id] = true end

local function table_or_empty(value)
    return type(value) == "table" and value or {}
end

local function integer(value)
    return type(value) == "number" and math.tointeger(value) or nil
end

local function bounded(value, limit)
    return math.max(0, math.min(integer(value) or 0, limit))
end

function Farm.valid_time(value)
    local stamp = integer(value)
    return stamp and stamp > 0 and stamp <= stamp_limit and stamp or nil
end

function Farm.restore(raw, pets)
    if type(raw) ~= "table" then return nil end
    local out = { plots = {}, nests = {}, fruit = {}, owned = {}, outfit = {}, pet_coins_collected = bounded(raw.pet_coins_collected, 999999) }
    local plots, nests = table_or_empty(raw.plots), table_or_empty(raw.nests)
    local fruit, owned, outfit = table_or_empty(raw.fruit), table_or_empty(raw.owned), table_or_empty(raw.outfit)
    local assigned = {}
    for i = 1, Farm.plot_count do
        local key = tostring(i)
        local row = table_or_empty(plots[key])
        if Farm.crops[integer(row.crop) or 0] then
            local ripe_at = Farm.valid_time(row.ripe_at) or 0
            out.plots[key] = { crop = row.crop, ripe_at = ripe_at,
                link_dew = ripe_at > 0 and row.link_dew == true or nil }
        end
    end
    for i = 1, Farm.nest_count do
        local key = tostring(i)
        local row = table_or_empty(nests[key])
        local pet, at = row.pet, Farm.valid_time(row.at)
        if pet_ids[pet] and at and not assigned[pet] and table_or_empty(pets[pet]).owned then
            out.nests[key] = { pet = pet, at = at, pending = bounded(row.pending, Farm.coin_limit) }
            assigned[pet] = true
        end
    end
    for _, crop in ipairs(Farm.crops) do
        local count = bounded(fruit[crop.id], registry.expansion.items[crop.id].max_stack)
        if count > 0 then out.fruit[crop.id] = count end
    end
    for _, offer in ipairs(Farm.offers) do
        if owned[offer.id] == true then
            out.owned[offer.id] = true
            if outfit[offer.slot] == offer.id then out.outfit[offer.slot] = offer.id end
        end
    end
    return out
end

function Farm.balance(nest, now)
    if not nest then return 0, now end
    if not now or now <= nest.at then return nest.pending, nest.at end
    local ticks = math.floor((now - nest.at) / Farm.coin_seconds)
    return math.min(Farm.coin_limit, nest.pending + ticks), nest.at + ticks * Farm.coin_seconds
end

local function plot_action(profile, data, action, key, choice, now)
    local inventory = profile.inventory_map
    local row = data.plots[key]
    if action == "sow" then
        local crop_index = integer(choice)
        if row then return nil, "occupied" end
        if not Farm.crops[crop_index or 0] then return nil, "invalid_crop" end
        if inventory[currency] < Farm.seed_cost then return nil, "coins" end
        inventory[currency] = inventory[currency] - Farm.seed_cost
        data.plots[key] = { crop = crop_index, ripe_at = 0 }
    elseif action == "water" then
        if not row or row.ripe_at > 0 then return nil, "already_watered" end
        local use_dew = choice == "dew"
        local seconds, reason = Link.water(profile, use_dew, Farm.growth_seconds)
        if not seconds then return nil, reason end
        row.ripe_at, row.link_dew = now + seconds, use_dew or nil
        return { action = action, seconds = seconds }
    elseif action == "harvest" then
        if not row or row.ripe_at == 0 or row.ripe_at > now then return nil, "not_ripe" end
        local crop = Farm.crops[row.crop]
        local amount = data.fruit[crop.id] or 0
        local harvest = Link.crop_quantity(row)
        if amount + harvest > registry.expansion.items[crop.id].max_stack or inventory[currency] + crop.coins > wallet_limit then
            return nil, "full"
        end
        data.plots[key] = nil
        data.fruit[crop.id] = amount + harvest
        inventory[currency] = inventory[currency] + crop.coins
        Link.mark(profile,"harvest")
        return { action = action, coins = crop.coins, item = crop.id, amount = harvest }
    end
    return { action = action }
end

local function assign(data, pets, key, pet, now)
    local current = data.nests[key]
    if current and Farm.balance(current, now) > 0 then return nil, "claim_first" end
    if pet ~= "" then
        if not pet_ids[pet] or not table_or_empty(pets[pet]).owned then return nil, "pet_required" end
        for slot, nest in pairs(data.nests) do
            if nest.pet == pet then return nil, slot == key and "same_pet" or "pet_assigned" end
        end
        data.nests[key] = { pet = pet, at = now, pending = 0 }
    else
        if not current then return nil, "empty" end
        data.nests[key] = nil
    end
    return { action = "assign", pet = pet }
end

local function claim(data, inventory, key, now, one)
    local room = wallet_limit - inventory[currency]
    if room <= 0 then return nil, "full" end
    local amount = 0
    for i = 1, Farm.nest_count do
        local slot = tostring(i)
        local nest = data.nests[slot]
        if nest and (not key or key == slot) then
            local ready, at = Farm.balance(nest, now)
            local take = math.min(ready, room - amount, one and 1 or Farm.coin_limit)
            if take > 0 then
                nest.pending, nest.at = ready - take, at
                amount = amount + take
            end
        end
    end
    if amount == 0 then return nil, "empty" end
    inventory[currency] = inventory[currency] + amount
    data.pet_coins_collected = math.min(999999, data.pet_coins_collected + amount)
    return { action = "claim", coins = amount }
end

local function buy(profile, data, action, offer, payment)
    if not offer then return nil, "invalid_offer" end
    local inventory = profile.inventory_map
    if action == "equip" then
        if not data.owned[offer.id] then return nil, "not_owned" end
        data.outfit[offer.slot] = data.outfit[offer.slot] ~= offer.id and offer.id or nil
        return { action = "equip", item = offer.id }
    end
    if data.owned[offer.id] then return nil, "owned" end
    if payment == "coins" then
        if inventory[currency] < offer.coins then return nil, "coins" end
        inventory[currency] = inventory[currency] - offer.coins
    elseif payment == "fruit" then
        local fruit = Farm.crops[offer.crop].id
        local quantity = data.fruit[fruit] or 0
        if quantity < offer.fruit then return nil, "fruit" end
        data.fruit[fruit] = quantity - offer.fruit
    elseif payment == "wind" then
        local paid, reason = Link.shop_ticket(profile, offer.slot)
        if not paid then return nil, reason end
    else
        return nil, "invalid_payment"
    end
    data.owned[offer.id], data.outfit[offer.slot] = true, offer.id
    return { action = "buy", item = offer.id }
end

-- Successful actions mutate the shared profile once. The world host owns the profile writer.
function Farm.apply(profile, action, index, choice, now)
    now = Farm.valid_time(now)
    if not now then return nil, "clock" end
    if type(profile) ~= "table" or type(profile.inventory_map) ~= "table" or type(profile.pets) ~= "table"
        or not integer(profile.inventory_map[currency]) or not action then return nil, "profile" end
    local data = profile.island7_farm or Farm.restore({}, profile.pets)
    local n = integer(index)
    local result, reason
    if action == "sow" or action == "water" or action == "harvest" then
        if not n or n < 1 or n > Farm.plot_count then return nil, "invalid_plot" end
        result, reason = plot_action(profile, data, action, tostring(n), choice, now)
    elseif action == "assign" or action == "collect_one" or action == "collect_nest" then
        if not n or n < 1 or n > Farm.nest_count then return nil, "invalid_nest" end
        if action == "assign" then
            result, reason = assign(data, profile.pets, tostring(n), choice, now)
            if result and choice ~= "" then Link.mark(profile,"nest") end
        else
            result, reason = claim(data, profile.inventory_map, tostring(n), now, action == "collect_one")
        end
    elseif action == "collect_all" then
        result, reason = claim(data, profile.inventory_map, nil, now)
    elseif action == "buy" or action == "equip" then
        result, reason = buy(profile, data, action, Farm.offers[n or 0], choice)
    end
    if result then profile.island7_farm = data end
    return result, reason
end

return Farm
