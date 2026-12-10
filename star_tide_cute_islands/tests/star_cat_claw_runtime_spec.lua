local Claw = require("modules.star_cat_claw")
local PlayerState = require("core.player_state")
local stamp = 1796832000
local local_time = 0
local origin = {x=0,y=0,z=0}
local actor = {
    position=origin, isLocal=true,
    IsGrounded=function() return true end,
    CanMove=function() return true end,
}
local players = {}
local function make_player(id,account)
    local player={playerID=id,playerOpenID=account,GetActor=function() return actor end}
    players[id]=player
    return player
end
local a, b = make_player(11,"test_a"), make_player(22,"test_b")

local function copy(value)
    if type(value)~="table" then return value end
    local out={}
    for key,item in pairs(value) do out[key]=copy(item) end
    return out
end

local buffer={}
local codec={
    encode=function(data)
        buffer[#buffer+1]=copy(data)
        return tostring(#buffer)
    end,
    decode=function(key) return copy(buffer[tonumber(key)]),#key+1 end,
}
local input={touchCount=0,GetKey=function() return false end,GetMouseButton=function() return false end}
local U={
    Time={realtimeSinceStartup=0},Application={platform="android"},RuntimePlatform={WebGLPlayer="web"},
    Color=function(...) return {...} end,
    KeyCode={},Input=input,TouchPhase={Began=0,Stationary=2,Ended=3,Canceled=4},
    RectTransformUtility={ RectangleContainsScreenPoint=function(key,point) return key==point end },
}
local net={isNetworkSettled=true}
local rooms={GetCurrentRoomInfo=function(done) done({roomID="test-room"}) end}
CS={
    UnityEngine=U, DouyinCameraService={IsPhotographMode=function() return false end},
    DouyinNetService=net, DouyinRoomService=rooms,
    DouyinUtility={GetServerUnixTime=function() return math.floor(stamp+local_time) end},
}
dkjson=codec
DouyinNetService=net
local saves={}
DouyinDataService={GetDataStore=function(_,account)
    return 0,{
        GetData=function()
            if saves[account] then return 0,saves[account] end
            return -10001
        end,
        SetData=function(_,_,value) saves[account]=value; return 0 end,
        UpdateData=function(_,_,update) saves[account]=update(saves[account]); return 0 end,
    }
end}
package.loaded["official.core.logger"]={create=function() return {warnOnce=function() end} end}
package.loaded["runtime.lantern_workshop_ui"]={parts={}}
package.loaded["ui.toy_ui_kit"]={palette={}}
package.loaded["runtime.lifetime"]={}
local View = require("runtime.star_cat_claw_view")
local Runtime = require("runtime.star_cat_claw")

local checks=0
local function eq(actual,expected)
    checks=checks+1
    assert(actual==expected,string.format("expected %s, got %s",tostring(expected),tostring(actual)))
end

local ledger=""
local outbound={}
local function bind(player,owner)
    local binding=setmetatable({
        CS=setmetatable({DouyinPlayerService={
            GetPlayer=function(id) return players[id] end,
            GetLocalPlayer=function() return player end,
        }},{__index=CS}),
        clawLedger={
            GetValue=function() return ledger end,
            SetValue=function(_,value) ledger=value end,
        },
        self={
            IsSpawned=function() return true end,
            HasOwnership=function() return owner end,
            SendMessageToOwner=function(_,_,...) outbound[#outbound+1]={...} end,
            transform={Find=function() return {position=origin} end},
        },
    },{__index=_G})
    assert(loadfile("runtime/star_cat_claw_room.lua","t",binding))()
    return binding
end
local owner, guest = bind(a,true), bind(b,false)
local function deliver(index)
    return owner.ClawOwnerRequest(table.unpack(table.remove(outbound,index or 1)))
end

local old_ticket=stamp..".1"
guest.RequestClaw("open",old_ticket,0,0)
guest.RequestClaw("cancel",old_ticket,0,0)
eq(deliver(2),true)
eq(deliver(),false)
eq(Claw.closed(owner.ReadClawRoom(),22,old_ticket),true)
eq(owner.ReadClawRoom().round,nil)

local notice, revision, saved_revision = nil, 0, 0
local b_profile=PlayerState.load("test_b")
local writable=false
local access={
    available=function() return true end,actor=function() return actor end,
    profile=function() return b_profile,writable end, room=function() return guest end,
    changed=function(_,urgent)
        eq(urgent,true)
        revision=revision+1
        return revision
    end,
    saved=function(id) return saved_revision>=id end,
}
local function controller()
    return setmetatable({
        station={position=origin},base={notify=function(_,text) notice=text end},
        view={entry=function() end,close=function() end,pet=function() end},access=access,
        paint=function() end,follow=function() end,pets={},started_at=0,status_at=0,
    },Runtime)
end
local client=controller()
client:enter(local_time)
eq(client.session,nil)
eq(#outbound,0)
eq(notice,"存档连接中 暂不可抓取")

writable=true
client:enter(local_time)
local s=assert(client.session)
local ticket=s.ticket
local function try_send()
    local state,_,now,_,room=guest.ReadClawRoom()
    client:update_session(guest,state,now,room,actor,local_time,.05,false)
end
try_send()
eq(#outbound,0)
eq(PlayerState.save(b_profile),true)
saved_revision=revision
try_send()
eq(#outbound,1)
eq(deliver(),true)

local slot=1
local target={x=-1.04,z=-.4}
local_time=1
U.Time.realtimeSinceStartup=local_time
guest.RequestClaw("drop",ticket,target.x,target.z)
local original_random=math.random
math.random=function() return 0 end
eq(deliver(),true)
math.random=original_random
local owner_state=owner.ReadClawRoom()
local guest_state=guest.ReadClawRoom()
eq(Claw.remaining(owner_state),7)
eq(Claw.remaining(guest_state),7)
eq(Claw.has_ball(guest_state,slot),false)
eq(Claw.receipt(owner_state,22,ticket).slot,slot)
eq(Claw.receipt(owner_state,11,ticket),nil)

-- The guest loses its Lua session before seeing the result and rejoins with a new room player ID.
b_profile=PlayerState.load("test_b")
guest=bind(make_player(37,"test_b"),false)
client=controller()
local function settle(room_id)
    local state,_,now=guest.ReadClawRoom()
    client:settle(state,local_time,now,room_id)
end
eq(b_profile.claw_pending.ticket,ticket)
eq(b_profile.daily.claw_used,0)
settle("different-room")
eq(b_profile.claw_pending.ticket,ticket)
eq(b_profile.daily.claw_used,0)
settle("test-room")
eq(b_profile.claw_pending,nil)
eq(b_profile.daily.claw_used,1)
eq(b_profile.pets.pet_star_cat.owned,true)
eq(b_profile.inventory_map.pet_star_cat,1)
eq(b_profile.codex.pet_star_cat,true)
eq(b_profile.last_claw_claim,ticket)
eq(client.result.revision,revision)
settle("test-room")
eq(b_profile.daily.claw_used,1)
client:summon(local_time)
eq(b_profile.active_pet,"")
eq(PlayerState.save(b_profile),true)
saved_revision=revision
client:update(actor,local_time,false)
eq(client.result,nil)
client:summon(local_time+.1)
eq(b_profile.active_pet,"pet_star_cat")
eq(PlayerState.save(b_profile),true)
b_profile=PlayerState.load("test_b")
eq(b_profile.pets.pet_star_cat.owned,true)
eq(b_profile.active_pet,"pet_star_cat")
eq(PlayerState.claw_remaining(b_profile,Claw.date(stamp)),2)
eq(PlayerState.claw_remaining(b_profile,Claw.date(stamp+86400)),3)
eq(PlayerState.load("test_a").daily.claw_used,0)

local touch_frames={}
input.GetTouch=function(i) return touch_frames[i+1] end
local hud=setmetatable({panel={arrows={}},base={toy={tick_control=function() end}}},View)
for i=1,4 do hud.panel.arrows[i]={root={transform=i},graphic={}} end
input.touchCount=1
touch_frames[1]={position=4,phase=U.TouchPhase.Began}
eq(hud:direction(),1)
touch_frames[1].phase=U.TouchPhase.Stationary
for _=1,60 do eq(hud:direction(),1) end
touch_frames[1].phase=U.TouchPhase.Ended
eq(hud:direction(),0)
touch_frames[1].phase=U.TouchPhase.Canceled
eq(hud:direction(),0)
input.touchCount=2
touch_frames[1].phase=U.TouchPhase.Stationary
touch_frames[2]={position=1,phase=U.TouchPhase.Stationary}
local x,z=hud:direction()
eq(x,z)
eq(x,1/math.sqrt(2))
touch_frames[1].position=5
x,z=hud:direction()
eq(x,0)
eq(z,1)
print("Claw transport, persistence and touch checks passed: "..checks)
