package.path = "./?.lua;" .. package.path
local Registry = require("config.world_registry")
local Profile = require("core.player_state")
local Link = require("modules.world_interconnect")
local Farm = require("modules.island7_pet_farm")
local Forge = require("modules.plaza_craft_and_claw")
local Claw = require("modules.star_cat_claw")
local Room = require("modules.wish_lantern_room")
local function expect(value, reason) assert(value,reason); return value end
local function count(profile, id) return Profile.quantity(profile,id) end
local function load(profile) return Profile.restore("local-player",profile) end

local profile,mode=load({schema_version=1,player_id="local-player",inventory_map={coin_star=300},
    quest_step=4,quest_progress={q4=2},fish_sizes={fish_star={giant=2}},
    pets={pet_star_cat={owned=true,bond=2}},active_pet="pet_star_cat",
    wish_coin_claims={{"room",10,1000,1}}})
expect(mode=="loaded" and profile.quest_step==4 and profile.quest_progress.q4==2 and profile.fish_sizes.fish_star.giant==2,"old state retained")
expect(profile.world_interconnect==nil and count(profile,"link_star_dew")==0 and Room.collected(profile,"room",{10,1000},1),"new counters and original claims")
Link.caught_fish(profile)
expect(Farm.apply(profile,"sow",1,1,1001),"sow")
expect(Farm.apply(profile,"water",1,"dew",1002).seconds==15,"dew ripens in 15 seconds")
expect(not Farm.apply(profile,"water",1,"dew",1003) and count(profile,"link_star_dew")==0,"no second watering")
profile=load(profile)
expect(not Farm.apply(profile,"harvest",1,nil,1016),"cannot harvest early")
local harvest=expect(Farm.apply(profile,"harvest",1,nil,1017),"boosted harvest survives loading")
expect(harvest.amount==2 and Link.fruit_count(profile)==2,"double fruit")
expect(Farm.apply(profile,"sow",1,2,1017) and Farm.apply(profile,"water",1,nil,1017).seconds==45,"plain water retains timing")
profile.inventory_map.mat_starsand=9
local forge=Forge.new(profile)
expect(forge:begin(0) and forge:toggle_auxiliary(Link.fruit_auxiliary,0),"use old fruit as forge ingredient")
expect(math.abs(forge:view(0).perfect_width-Registry.gameplay.craft.perfect_width*1.5)<1e-10,"gold area grows by half")
forge:finish("interrupted")
expect(Link.fruit_count(profile)==2,"cancel leaves fruit")
expect(forge:begin(2) and forge:toggle_auxiliary(Link.fruit_auxiliary,2),"select fruit again")
expect(forge:finish("timeout").item and Link.fruit_count(profile)==1,"cost paid once at settlement")
local balance=count(profile,"coin_star")
expect(Link.feed(profile,"pet_star_cat")==10 and count(profile,"coin_star")==balance+10
    and profile.pets.pet_star_cat.bond==5 and not Link.feed(profile,"pet_star_cat"),"feed owned follower once")

Link.finished_course(profile); Link.finished_course(profile)
local stamp=1765366120
profile.daily={claw_date=Claw.date(stamp),claw_used=Registry.gameplay.claw.daily_free}
profile.claw_pending={room="room",player=7,ticket=stamp..".1",payment="wind"}
profile=load(profile)
expect(profile.claw_pending.payment=="wind" and not Farm.apply(profile,"buy",1,"wind",stamp),"reserved ticket is not spent for headwear")
local receipt={ticket=profile.claw_pending.ticket,accepted_at=stamp,slot=0}
balance=count(profile,"coin_star")
expect(Claw.apply(profile,receipt).paid=="wind" and count(profile,"coin_star")==balance,"claw is free with ticket")
expect(not Claw.apply(profile,receipt) and count(profile,"link_wind_ticket")==1,"no duplicate charge")
profile.claw_pending=nil
Link.finished_course(profile)
expect(Farm.apply(profile,"buy",1,"wind",stamp) and count(profile,"link_wind_ticket")==0,"two tickets exchange headwear")
expect(Link.solved_bells(profile) and Link.find_cat(profile,"sleeping_cat_03"),"bells and hidden cat award shards")
expect(not Link.find_cat(profile,"sleeping_cat_03"),"cat cannot be discovered twice")
balance=count(profile,"coin_star")
expect(Link.redeem_song(profile)==20 and count(profile,"coin_star")==balance+20 and count(profile,"link_melody_shard")==1,"score redemption")
expect(Link.song_note(0)==1 and Link.song_note(14.99)>1 and not Link.song_note(15),"15-second score")

local ledger=Room.new()
for i=1,10 do
    expect(Room.add(ledger,(1000+i)..".1.1",i,"player",1,1,1000+i),"accept room lantern")
end
local wave=ledger.waves[1]
expect(#ledger.waves==1 and wave[1]==10 and wave[2]==1010,"authoritative tenth lantern wave")
expect(not Link.collect_rain(profile,"room",wave,2,1,1010.8),"no pickup before landing")
for island=2,7 do
    expect(Link.collect_rain(profile,"room",wave,island,1,1012),"independent plaza currency")
end
profile=load(profile)
expect(not Link.collect_rain(profile,"room",wave,6,1,1012) and not Link.collect_rain(profile,"room",wave,6,2,1030),"reload/replay and 20-second cutoff")
expect(Room.collect(profile,"room",wave,1,1012),"main plaza keeps original claims")

local journal=Profile.new("visitor")
local function stop(n) expect(Link.journal(journal)==n,"journal stop "..n) end
stop(1); journal.lanterns_launched=1
stop(2); journal.badges.badge_parkour_wing=true
stop(3); journal.island6_coaster_completed=true; stop(3); Link.mark(journal,"piano")
stop(4); journal.badges.badge_race_trophy=true
stop(5); journal.badges.badge_puzzle_bell=true; stop(5); journal.cat_found.sleeping_cat_03=true
stop(6); Link.mark(journal,"harvest"); stop(6); Link.mark(journal,"nest")
stop(7); journal.total_fish=1; stop(7); journal.expansion_e4={cave_rewarded=true}
stop(8); expect(Link.whale_finished(journal),"finale")
stop(9)
local routes={ {id="direct",ends={"main","east"},length=12},{id="farm",ends={"main","pet_farm"},length=9},
    {id="loop",ends={"east","pet_farm"},length=10} }
expect(Link.path(routes,"main","east")[1].edge.id=="direct" and Link.path(routes,"pet_farm","east")[1].reverse,"choose and orient physical routes")
print("L3 tests passed: old saves, resource claims, seven stations, routes and room-wide coin masks")
