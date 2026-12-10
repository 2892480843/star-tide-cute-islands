package.path = "./?.lua;" .. package.path

local Carnival = require("modules.island6_carnival")
local Farm = require("modules.island7_pet_farm")
local PlayerState = require("core.player_state")
local Registry = require("config.world_registry")

local checks = 0
local function eq(actual, expected, message)
    checks = checks + 1
    assert(actual == expected, message .. " (expected " .. tostring(expected) .. ", got " .. tostring(actual) .. ")")
end

local function reject(profile, reason, action, slot, choice, stamp)
    local result, why = Farm.apply(profile, action, slot, choice, stamp)
    eq(result, nil, action .. " rejected")
    eq(why, reason, action .. " rejection reason")
end

local profile = PlayerState.new("e3-player")
eq(profile.island7_farm, nil, "legacy profile has no expansion data")
profile.inventory_map.coin_star = 100
profile.pets.pet_star_cat.owned = true
profile.pets.pet_cloud_bunny.owned = true
reject(profile, "clock", "sow", 1, 1, nil)
reject(profile, "invalid_plot", "sow", 7, 1, 100)
eq(profile.inventory_map.coin_star, 100, "invalid seeds do not spend")
for i = 1, Farm.plot_count do
    local crop = (i - 1) % #Farm.crops + 1
    assert(Farm.apply(profile, "sow", i, crop, 100))
    reject(profile, "not_ripe", "harvest", i, nil, 200)
    assert(Farm.apply(profile, "water", i, nil, 102))
    reject(profile, "already_watered", "water", i, nil, 111)
    reject(profile, "not_ripe", "harvest", i, nil, 146)
    eq(Farm.apply(profile, "harvest", i, nil, 147).coins, Farm.crops[crop].coins, "harvest at 45 seconds")
    reject(profile, "not_ripe", "harvest", i, nil, 147)
end
eq(profile.inventory_map.coin_star, 190, "six seeds and six coin rewards")
eq(PlayerState.quantity(profile, "fruit_starberry"), 2, "fruit is visible through the item counter")

assert(Farm.apply(profile, "assign", 1, "pet_star_cat", 200))
reject(profile, "pet_assigned", "assign", 3, "pet_star_cat", 200)
reject(profile, "pet_required", "assign", 3, "pet_bell_fox", 200)
assert(Farm.apply(profile, "assign", 2, "pet_cloud_bunny", 200))
reject(profile, "empty", "collect_all", nil, nil, 229)
eq(Farm.apply(profile, "collect_one", 1, nil, 230).coins, 1, "pickup at 30 seconds")
eq(Farm.balance(profile.island7_farm.nests["1"], 260), 1, "collecting preserves next coin schedule")
eq(Farm.balance(profile.island7_farm.nests["1"], 987), 10, "nest at cap")
eq(Farm.apply(profile, "collect_all", nil, nil, 987).coins, 20, "all two nests collected once")
reject(profile, "empty", "collect_all", nil, nil, 987)
eq(profile.island7_farm.pet_coins_collected, 21, "pet activity credit")
eq(Farm.balance(profile.island7_farm.nests["1"], 1010), 1, "no retroactive overflow on a full nest")

assert(Farm.apply(profile, "buy", 1, "fruit", 1020))
eq(PlayerState.quantity(profile, "fruit_starberry"), 0, "fruit purchase uses the right crop")
eq(PlayerState.quantity(profile, "headwear_cat_ears"), 1, "first headwear unlocks")
reject(profile, "owned", "buy", 1, "coins", 1020)
local wallet = profile.inventory_map.coin_star
assert(Farm.apply(profile, "buy", 5, "coins", 1020))
eq(profile.inventory_map.coin_star, wallet - Farm.offers[5].coins, "coin purchase spends once")
assert(Farm.apply(profile, "equip", 1, nil, 1020))
eq(profile.island7_farm.outfit.head, nil, "unequip retains ownership")
assert(Farm.apply(profile, "equip", 1, nil, 1021))
profile.island6_coaster_completed = true
local restored = PlayerState.restore("e3-player", profile)
eq(restored.island7_farm.outfit.head, "headwear_cat_ears", "equipped headwear round trip")
eq(restored.island7_farm.outfit.trail, "trail_kart_prism", "equipped trail round trip")
eq(restored.island7_farm.nests["1"].pet, "pet_star_cat", "pet assignment round trip")
eq(restored.island6_coaster_completed, true, "ride credit round trip")
eq(restored.inventory_map.coin_star, profile.inventory_map.coin_star, "same wallet survives restore")
eq(restored.schema_version, profile.schema_version, "unchanged save schema")
assert(Farm.apply(restored, "sow", 3, 3, 1030))
assert(Farm.apply(restored, "water", 3, nil, 1030))
restored.inventory_map.coin_star = Registry.items.coin_star.max_stack
reject(restored, "full", "harvest", 3, nil, 1075)
eq(restored.island7_farm.plots["3"].crop, 3, "full wallet keeps the crop")

local waypoints = {
    {x=0,y=0,z=0}, {x=9,y=6,z=0}, {x=9,y=0,z=8}, {x=0,y=0,z=8},
}
local course = Carnival.course(waypoints)
local begin, _, initial_speed = Carnival.ride_pose(course, 0)
local mid, _, mid_speed = Carnival.ride_pose(course, 17.5)
local finish, _, final_speed = Carnival.ride_pose(course, 35)
eq(Carnival.ride_seconds, 35, "full coaster duration")
eq(course.length > 35, true, "course includes its vertical distance")
eq(mid.x > 7, true, "ride moves through the far side")
eq(mid_speed > initial_speed, true, "coaster accelerates away from the station")
eq(initial_speed, final_speed, "same slow speed at both ends")
eq(finish.x, begin.x, "closed course x")
eq(finish.y, begin.y, "closed course y")
eq(finish.z, begin.z, "closed course z")
eq(table.concat(Carnival.notes, ","), "0,2,4,5,7,9,11,12,14,16,17,19,21,23", "two diatonic octaves")

local arena = Carnival.new_arena()
eq(#arena.cars, 4, "four separately controlled cars")
local a, b = arena.cars[1], arena.cars[2]
a.x,a.z,a.vx,a.player,a.expires = -1.29,0,4,1,110
b.x,b.z,b.vx,b.player,b.expires = 1.29,0,-4,2,110
Carnival.step(arena,.05,100)
eq(a.vx < 0 and b.vx > 0, true, "two-car impact changes both velocities")
eq(a.impact, b.impact, "both cars get the same impact event")
arena.riders.test={seat=1,expires=104}
Carnival.step(arena,.05,104)
eq(arena.riders.test,nil,"missing rider heartbeat frees seat")
Carnival.step(arena,.05,110)
eq(a.player,nil,"timed out driver frees car")
eq(b.player,nil,"second timed out driver frees car")
eq(Carnival.direction(0/0,1),0,"invalid input cannot move the car")

print("E3 expansion checks passed: " .. checks)
