package.path = "./?.lua;" .. package.path

local Registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Rewards = require("modules.expansion_e4_rewards")
local checks = 0

local function equal(actual, expected)
    checks = checks+1
    assert(actual==expected, ("expected %s, got %s"):format(tostring(expected),tostring(actual)))
end

local function failure(operation, player, expected)
    local result, reason = operation(player)
    equal(result,nil)
    equal(reason,expected)
end

local profile = PlayerState.new("e4-test")
equal(profile.expansion_e4,nil)
equal(profile.schema_version,1)
failure(Rewards.draw_title,profile,"coins")
equal(profile.expansion_e4,nil)

local cap = Registry.items.coin_star.max_stack
profile.inventory_map.coin_star = cap-79
failure(Rewards.claim_cave,profile,"full")
equal(profile.inventory_map.coin_star,cap-79)
equal(profile.expansion_e4,nil)

profile.inventory_map.coin_star = 100
local result = assert(Rewards.claim_cave(profile))
equal(result.coins,80)
equal(result.name,"秘境寻星者")
equal(result.ultimate,false)
equal(profile.inventory_map.coin_star,180)
equal(profile.expansion_e4.worn_title,Rewards.cave_title)
failure(Rewards.claim_cave,profile,"claimed")
equal(profile.inventory_map.coin_star,180)

local already = {}
for i, title in ipairs(Rewards.titles) do
    local draw = assert(Rewards.draw_title(profile,function() return 1 end))
    equal(draw.name,title.name)
    equal(already[draw.id],nil)
    equal(profile.inventory_map.coin_star,180-i*5)
    already[draw.id] = true
end
failure(Rewards.draw_title,profile,"complete")
equal(profile.inventory_map.coin_star,180-5*#Rewards.titles)

profile.island7_farm = { pet_coins_collected = 9 }
equal(Rewards.check_ultimate(profile),false)
profile.mount_unlocked = true
equal(Rewards.check_ultimate(profile),false)
profile.island6_coaster_completed = true
equal(Rewards.check_ultimate(profile),true)
equal(Rewards.check_ultimate(profile),false)
equal(PlayerState.quantity(profile,Registry.expansion.ultimate_reward.item),1)

local persisted = PlayerState.restore("e4-test",profile)
equal(persisted.expansion_e4.cave_rewarded,true)
equal(persisted.expansion_e4.rainbow_kite,true)
equal(persisted.expansion_e4.worn_title,Rewards.titles[#Rewards.titles].id)
equal(persisted.expansion_e4.titles[Rewards.cave_title],true)
equal(persisted.island7_farm.pet_coins_collected,9)
equal(persisted.island6_coaster_completed,true)
equal(persisted.mount_unlocked,true)
failure(Rewards.claim_cave,persisted,"claimed")
failure(Rewards.draw_title,persisted,"complete")

local sanitized = Rewards.restore({
    rainbow_kite=true,
    titles={title_made_up=true,title_hidden_starseeker=true},
    worn_title="title_made_up",
})
equal(sanitized.rainbow_kite,nil)
equal(sanitized.titles.title_hidden_starseeker,nil)
equal(sanitized.worn_title,nil)
equal(next(sanitized.titles),nil)
print(("E4 reward and compatibility checks passed: %d"):format(checks))
