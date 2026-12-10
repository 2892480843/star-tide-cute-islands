---@displayName 星猫抓娃娃机房间状态
---@start
---@varSync clawLedger:string
---@end

local Claw = require("modules.star_cat_claw")
local U = CS.UnityEngine
local Players = CS.DouyinPlayerService
local Network = CS.DouyinNetService
local Utility = CS.DouyinUtility
local Rooms = CS.DouyinRoomService
local log = require("official.core.logger").create("star-cat-claw-room")
local sample_stamp, sample_time
local local_room = Claw.new_room()
local cached_room, cached_wire
local next_tick = 0
local station
local room_id, room_account, room_probe, next_room_probe

local function clock()
    local now=U.Time.realtimeSinceStartup
    local ok,raw=pcall(Utility.GetServerUnixTime)
    local stamp=ok and tonumber(raw)
    if not Claw.date(stamp) then return nil end
    if stamp~=sample_stamp then sample_stamp,sample_time=stamp,now end
    return stamp+math.min(.999,now-sample_time)
end

local function shared()
    return clawLedger~=nil and self:IsSpawned() and Network.isNetworkSettled
end

local function preview()
    return U.Application.platform==U.RuntimePlatform.WebGLPlayer or U.Application.isEditor
end

local function room_identity(player)
    local account=player and player.playerOpenID
    if account~=room_account then
        room_id,room_account,room_probe,next_room_probe=nil,account,nil,nil
    end
    if not account or account=="" then return end
    local now=U.Time.realtimeSinceStartup
    if room_id or now<(next_room_probe or 0) then return room_id end
    local probe={}
    room_probe,next_room_probe=probe,now+3
    pcall(function()
        Rooms.GetCurrentRoomInfo(function(info)
            if room_probe~=probe then return end
            local id=info and info.roomID
            if type(id)=="string" and #id>0 and #id<=100 then room_id=id end
        end)
    end)
    return room_id
end

local function network_room()
    local wire=clawLedger:GetValue()
    if not cached_room or wire~=cached_wire then
        cached_wire,cached_room=wire,Claw.unpack(dkjson,wire)
    end
    return cached_room
end

local function publish(room)
    local wire=Claw.pack(dkjson,room)
    cached_room=nil
    if wire and self:HasOwnership() then
        clawLedger:SetValue(wire)
    elseif not wire then
        log:warnOnce("size","Machine state could not be encoded")
    end
end

local function actor_near(actor,radius)
    if not actor then return false end
    station=station or self.transform:Find("world_anchors/claw_station")
    if not station then return false end
    local spot,pos=station.position,actor.position
    return (pos.x-spot.x)^2+(pos.y-spot.y)^2+(pos.z-spot.z)^2<=radius^2
end

local function player_actor(player_id)
    if type(player_id)~="number" or not math.tointeger(player_id) or player_id<0 or player_id>2147483647 then
        return nil
    end
    local player=Players.GetPlayer(player_id)
    return player and player:GetActor()
end

local function accept(room, action, player, ticket, x, z, now)
    if action=="open" then return Claw.open(room,player,ticket,now) end
    if action=="move" then return Claw.aim(room,player,ticket,x,z,now) end
    if action=="drop" then return Claw.drop(room,player,ticket,x,z,now,math.random) end
    if action=="cancel" then return Claw.cancel(room,player,ticket,now) end
end

function ClawOwnerRequest(action,player,ticket,x,z)
    if not shared() or not self:HasOwnership() then return false end
    if action~="cancel" and not actor_near(player_actor(player),4.6) then return false end
    local data,now=network_room(),clock()
    if not data or not now then return false end
    local changed,reason=accept(data,action,player,ticket,x,z,now)
    if changed then publish(data) end
    return changed,reason
end

function ReadClawRoom()
    local player=Players.GetLocalPlayer()
    local now=clock()
    local local_preview=preview()
    if shared() then
        local id=local_preview and "editor-preview" or room_identity(player)
        return network_room(),player and player.playerID,now,"shared",id,local_preview
    end
    room_id,room_probe,next_room_probe=nil,nil,nil
    if local_preview then return local_room,player and player.playerID or 0,now,"preview","editor-preview",true end
    return nil,nil,now
end

function RequestClaw(action,ticket,x,z)
    local player=Players.GetLocalPlayer()
    if shared() and player then
        if self:HasOwnership() then return ClawOwnerRequest(action,player.playerID,ticket,x,z) end
        self:SendMessageToOwner("ClawOwnerRequest",action,player.playerID,ticket,x,z)
        return true
    end
    if preview() then
        local now=clock()
        if now then return accept(local_room,action,player and player.playerID or 0,ticket,x,z,now) end
    end
    return false,"unavailable"
end

function Update()
    local time=U.Time.realtimeSinceStartup
    if time<next_tick then return end
    next_tick=time+.10
    if shared() then
        if not self:HasOwnership() then return end
        local data=network_room()
        local round=data and data.round
        if not round then return end
        local now=clock()
        if now and Claw.tick(data,now,actor_near(player_actor(round.player),6),math.random) then publish(data) end
    elseif preview() and local_room.round then
        local now=clock()
        if now then
            Claw.tick(local_room,now,actor_near(CS.DouyinActorService.GetLocalActor(),6),math.random)
        end
    end
end
