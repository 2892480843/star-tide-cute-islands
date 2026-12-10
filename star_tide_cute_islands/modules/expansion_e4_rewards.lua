local Registry = require("config.world_registry")

local Rewards = {}
local currency = "coin_star"
local coin_cap = Registry.items[currency].max_stack
local capsule_price, cave_bonus = 5, 80
local cave_title = "title_hidden_starseeker"
local titles = {
    { id = "title_island_star", name = "全岛最靓的仔" },
    { id = "title_lucky_star", name = "欧皇附体" },
    { id = "title_star_cat_keeper", name = "星猫饲养员" },
    { id = "title_cloud_napper", name = "云朵午睡冠军" },
    { id = "title_candy_scout", name = "糖果侦察员" },
    { id = "title_lantern_delivery", name = "星光速递员" },
}
local names = { [cave_title] = "秘境寻星者" }
for _, title in ipairs(titles) do names[title.id] = title.name end
Rewards.titles = titles
Rewards.cave_title = cave_title

local function fields(value)
    return type(value) == "table" and value or {}
end

function Rewards.title_name(id)
    return names[id]
end

function Rewards.restore(raw)
    if type(raw) ~= "table" then return end
    local record, owned = { titles = {} }, fields(raw.titles)
    if raw.cave_rewarded == true then
        record.cave_rewarded = true
        record.titles[cave_title] = true
    end
    if raw.rainbow_kite == true and record.cave_rewarded then record.rainbow_kite = true end
    for _, title in ipairs(titles) do
        if owned[title.id] == true then record.titles[title.id] = true end
    end
    if record.titles[raw.worn_title] then record.worn_title = raw.worn_title end
    return record
end

function Rewards.check_ultimate(profile)
    if type(profile) ~= "table" or profile.mount_unlocked ~= true or profile.island6_coaster_completed ~= true then
        return false
    end
    local record, farm = profile.expansion_e4, fields(profile.island7_farm)
    local coins = farm.pet_coins_collected
    if type(record) ~= "table" or not record.cave_rewarded or record.rainbow_kite
        or type(coins) ~= "number" or coins < 1 then return false end
    record.rainbow_kite = true
    return true
end

local function wallet(profile)
    local inventory = type(profile) == "table" and profile.inventory_map
    local amount = fields(inventory)[currency]
    if type(amount) == "number" and math.tointeger(amount) and amount >= 0 and amount <= coin_cap then
        return inventory, amount
    end
end

function Rewards.claim_cave(profile)
    local inventory, amount = wallet(profile)
    if not inventory then return nil, "profile" end
    local record = profile.expansion_e4 or Rewards.restore({})
    if record.cave_rewarded then return nil, "claimed" end
    if amount + cave_bonus > coin_cap then return nil, "full" end
    inventory[currency] = amount + cave_bonus
    record.cave_rewarded, record.titles[cave_title], record.worn_title = true, true, cave_title
    profile.expansion_e4 = record
    return { coins = cave_bonus, id = cave_title, name = names[cave_title], ultimate = Rewards.check_ultimate(profile) }
end

function Rewards.draw_title(profile, pick)
    local inventory, amount = wallet(profile)
    if not inventory then return nil, "profile" end
    local record = profile.expansion_e4 or Rewards.restore({})
    local available = {}
    for _, title in ipairs(titles) do
        if not record.titles[title.id] then available[#available+1] = title end
    end
    if #available == 0 then return nil, "complete" end
    if amount < capsule_price then return nil, "coins" end
    local title = available[(pick or math.random)(#available)]
    if not title then return nil, "pick" end
    inventory[currency] = amount - capsule_price
    record.titles[title.id], record.worn_title = true, title.id
    profile.expansion_e4 = record
    return { id = title.id, name = title.name, coins = capsule_price }
end

return Rewards
