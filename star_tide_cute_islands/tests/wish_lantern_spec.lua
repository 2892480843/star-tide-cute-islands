local Registry = require("config.world_registry")
local Room = require("modules.wish_lantern_room")
local PlayerState = require("core.player_state")
local Plaza = require("modules.plaza_craft_and_claw")

local checked = 0
local function equal(actual, expected)
    assert(actual == expected, ("expected %s, received %s"):format(tostring(expected),tostring(actual)))
    checked = checked+1
end

local start = 1796832000
local room = Room.new()
local function launch(index, now)
    return Room.add(room,("%d.%d.1"):format(now,index),index,"萌灯"..index,1,8,now)
end
for i=1,10 do equal(launch(i,start),true) end
equal(room.waves[1][1],10)
equal(Room.active(room.waves[1],start-.001),false)
equal(Room.active(room.waves[1],start+19.999),true)
equal(Room.active(room.waves[1],start+20),false)
equal(launch(10,start),false)
for i=11,20 do equal(launch(i,start+5),true) end
equal(#room.waves,2)
equal(Room.active(room.waves[2],start+20),true)
for i=21,31 do equal(launch(i,start+8),true) end
equal(#room.lanterns,30)
equal(room.count,31)
equal(room.lanterns[1][1],2)
equal(room.lanterns[30][1],31)
equal(Room.received(room,start..".1.1"),1)
equal(Room.add(room,(start-24)..".100.1",100,"晚点",1,1,start),false)
equal(Room.add(room,start..".100.1",100,"错",4,9,start),false)
equal(Room.now(start,3,5.5),start+2.5)
equal(Room.now(start,3,5.501),nil)

local payload
local json = {
    encode=function(data) payload=data; return "room-snapshot" end,
    decode=function() return payload end,
}
local wire = assert(Room.encode(json,room))
local handoff = assert(Room.decode(json,wire))
local name_room = Room.new()
local long_name = "SeventeenCharName"
equal(utf8.len(long_name),17)
equal(Room.add(name_room,start..".501.1",501,long_name,3,1,start),true)
equal(name_room.lanterns[1][5],long_name)
equal(Room.decode(json,Room.encode(json,name_room)).lanterns[1][5],long_name)
Room.encode(json,room)
equal(handoff.count,31)
equal(handoff.lanterns[30][5],"萌灯31")
equal(handoff.waves[2][2],start+5)
equal(handoff.receipts[#handoff.receipts][2],31)
payload[2][30][1]=99
equal(Room.decode(json,wire),nil)

local profile = PlayerState.restore("tester",{
    player_id="tester", schema_version=1, quest_step=3,
    inventory_map={mat_starsand=19,lnt_warm_bun=2,lnt_star_palace=1,coin_star=47},
})
equal(profile.wish_pending,nil)
local request = assert(Room.reserve(profile,"room-a",1,2,start+9))
equal(profile.inventory_map.lnt_warm_bun,2)
equal(profile.inventory_map.coin_star,47)
equal(Room.reserve(profile,"room-a",4,3,start+9),nil)
profile = PlayerState.restore("tester",profile)
equal(profile.wish_pending.ticket,request.ticket)
equal(Room.can_send(profile.wish_pending,"room-b",start+10),false)
equal(Room.can_send(profile.wish_pending,"room-a",start+10),true)

equal(Room.add(room,request.ticket,11,"<考生>甲",request.variant,request.wish,start+10),true)
equal(room.lanterns[30][5],"考生甲")
equal(Room.settle(profile,room,"room-a",start+11),"accepted")
Plaza.record(profile,"lantern_launched")
equal(profile.quest_step,4)
equal(Room.settle(profile,room,"room-a",start+11),nil)
equal(profile.inventory_map.lnt_warm_bun,1)
equal(profile.inventory_map.lnt_star_palace,1)
equal(profile.inventory_map.mat_starsand,19)
equal(profile.inventory_map.coin_star,57)
equal(profile.lanterns_launched,1)

local waiting = assert(Room.reserve(profile,"room-a",4,1,start+20))
equal(Room.can_send(waiting,"room-a",start+39),false)
equal(Room.settle(profile,room,"room-b",start+42),"expired")
equal(profile.inventory_map.lnt_star_palace,1)
equal(profile.inventory_map.coin_star,57)

local wave = room.waves[2]
equal(Room.collect(profile,"room-a",wave,1,wave[2]+.3),false)
equal(Room.collect(profile,"room-a",wave,1,wave[2]+2),true)
equal(Room.collect(profile,"room-a",wave,1,wave[2]+2),false)
equal(Room.collect(profile,"room-a",wave,2,wave[2]+20),false)
profile = PlayerState.restore("tester",profile)
equal(Room.collected(profile,"room-a",wave,1),true)
equal(Room.collected(profile,"room-b",wave,1),nil)
equal(Room.collect(profile,"room-a",wave,1,wave[2]+4),false)
equal(Room.collect(profile,"room-a",wave,2,wave[2]+4),true)
equal(profile.inventory_map.coin_star,59)

profile.inventory_map.coin_star = Registry.items.coin_star.max_stack - 9
equal(select(2,Room.reserve(profile,"room-a",1,2,start+21)),"full")
profile.inventory_map.coin_star = Registry.items.coin_star.max_stack - 10
assert(Room.reserve(profile,"room-a",1,2,start+21))
equal(Room.collect(profile,"room-a",wave,3,wave[2]+6),false)

print(("Wish lantern: %d assertions passed"):format(checked))
