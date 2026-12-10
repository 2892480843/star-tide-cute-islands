local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Claw = require("modules.star_cat_claw")
local config = registry.gameplay.claw

local checks=0
local function eq(actual, expected)
    checks=checks+1
    assert(actual==expected, "Expected "..tostring(expected).."; found "..tostring(actual))
end
local function always_hit() return 0 end
local function near_miss() return .999999 end
local start=1796832000
local p1,p2=PlayerState.new("player_a"),PlayerState.new("player_b")
local room=Claw.new_room()
eq(Claw.remaining(room),8)
eq(Claw.date(start),"2026-12-10")
local kinds={"pet_star_cat","pet_cloud_bunny","pet_lantern_fish","pet_biscuit_turtle"}
for i=1,8 do
    eq(Claw.species(i),kinds[math.ceil(i/2)])
    eq(Claw.has_ball(room,i),true)
end

local first=config.slots[1]
local function attempt(i, id, stamp, target, random)
    local token=stamp.."."..i
    eq(Claw.open(room,id,token,stamp),true)
    eq(Claw.drop(room,id,token,target.x,target.z,stamp+1,random or always_hit),true)
    local result=Claw.receipt(room,id,token)
    eq(Claw.drop(room,id,token,target.x,target.z,stamp+1.1,always_hit),false)
    eq(Claw.tick(room,stamp+4,true,always_hit),true)
    return result
end

local token=start..".101"
eq(Claw.open(room,11,token,start),true)
local locked,reason=Claw.open(room,22,start..".202",start)
eq(locked,false)
eq(reason,"busy")
eq(Claw.cancel(room,22,token),false)
eq(Claw.aim(room,22,token,first.x,first.z,start+.5),false)
eq(Claw.aim(room,11,token,-2,0,start+.5),false)
eq(Claw.aim(room,11,token,first.x,first.z,start+.5),true)
eq(Claw.cancel(room,11,token,start+.6),true)
eq(Claw.open(room,11,token,start+.8),false)
eq(Claw.receipt(room,11,token),nil)
eq(Claw.remaining(room),8)
eq(p1.daily.claw_used,0)

local _, perfectly=Claw.target(room,first.x,first.z)
local _, slightly=Claw.target(room,first.x,first.z+.14)
local _, off=Claw.target(room,first.x,first.z+.35)
assert(perfectly>slightly and slightly>off and off>0)
eq(Claw.target(room,config.limit_x,config.limit_z),8)
eq(Claw.target(room,-config.limit_x,0),0)
eq(Claw.target(room,math.huge,0),0)
eq(Claw.target(room,config.limit_x+1,0),0)

local r=attempt(1,11,start+10,first,near_miss)
eq(r.slot,1)
eq(Claw.remaining(room),7)
eq(Claw.apply(p1,r).pet,kinds[1])
eq(Claw.owns(p1,kinds[1]),true)
eq(p1.inventory_map[kinds[1]],1)
eq(p1.codex[kinds[1]],true)
eq(p1.daily.claw_used,1)
eq(p1.inventory_map.coin_star,0)
eq(p2.daily.claw_used,0)
eq(Claw.owns(p2,kinds[1]),false)
local replay,replayed=Claw.apply(p1,r)
eq(replay,nil)
eq(replayed,"already_claimed")
eq(p1.daily.claw_used,1)

r=attempt(2,22,start+20,config.slots[2])
eq(r.slot,2)
eq(Claw.apply(p2,r).pet,kinds[1])
eq(Claw.remaining(room),6)
eq(p2.daily.claw_used,1)
eq(p1.daily.claw_used,1)

r=attempt(3,11,start+30,{x=-1.30,z=0})
eq(r.slot,0)
eq(Claw.apply(p1,r).paid,"free")
eq(p1.daily.claw_used,2)
eq(Claw.remaining(room),6)
r=attempt(4,11,start+40,config.slots[3])
eq(Claw.apply(p1,r).pet,kinds[2])
eq(p1.daily.claw_used,3)
local fee,denied=Claw.quote(p1,start+41)
eq(fee,nil)
eq(denied,"missing_coins")
p1.inventory_map.coin_star=9
eq(Claw.quote(p1,start+42),"coin")
r=attempt(5,11,start+50,config.slots[4])
eq(Claw.apply(p1,r).owned,true)
eq(p1.inventory_map.coin_star,4)
eq(p1.inventory_map[kinds[2]],1)
eq(p1.daily.claw_used,3)

for i=5,8 do
    r=attempt(i+1,22,start+i*10+10,config.slots[i])
    eq(r.slot,i)
    eq(Claw.remaining(room),i==8 and 8 or 8-i)
end
eq(Claw.remaining(room),8)
eq(Claw.quote(p1,start+23*3600+59*60),nil)
local paid,credits=Claw.quote(p1,start+24*3600)
eq(paid,"free")
eq(credits,3)
eq(Claw.apply(p1,{ticket="6.10",slot=0,accepted_at=start+24*3600}).paid,"free")
eq(p1.daily.claw_used,1)
eq(p1.inventory_map.coin_star,4)
eq(p1.daily.claw_date,"2026-12-11")

token=(start+180)..".111"
eq(Claw.open(room,11,token,start+180),true)
for i=1,19 do eq(Claw.aim(room,11,token,first.x,first.z,start+180+i),true) end
eq(Claw.tick(room,start+200,true,always_hit),true)
eq(room.round.phase,"grab")
eq(Claw.receipt(room,11,token).slot,1)
eq(Claw.cancel(room,11,token,start+201),true)
eq(Claw.receipt(room,11,token).slot,1)
eq(Claw.remaining(room),7)

token=(start+220)..".404"
eq(Claw.open(room,22,token,start+220),true)
eq(Claw.tick(room,start+223,true,always_hit),true)
eq(Claw.receipt(room,22,token),nil)
eq(room.round,nil)
eq(Claw.remaining(room),7)

local old=PlayerState.restore("player_a",{ schema_version=1,daily={claw_date="2026-12-10",claw_used=2} })
eq(old.daily.claw_used,2)
eq(old.last_claw_claim,"")
p1.active_pet=kinds[1]
local saved=PlayerState.restore("player_a",p1)
eq(saved.active_pet,kinds[1])
eq(saved.last_claw_claim,"6.10")
eq(saved.daily.claw_used,1)
eq(saved.inventory_map.coin_star,4)
eq(saved.schema_version,1)

print("Star cat claw checks passed: "..checks)
