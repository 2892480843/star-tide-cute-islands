---@displayName 祈愿天灯房间同步
---@start
---@varSync wishLedger:string
---@hidden
---@end

local Room = require("modules.wish_lantern_room")
local U = CS.UnityEngine
local Players = CS.DouyinPlayerService
local Network = CS.DouyinNetService
local Utility = CS.DouyinUtility
local logger = require("official.core.logger").create("wish-lantern-room")
local stamp, sampled_at
local room_id, room_probe_at, room_probe, account
local cached_wire, cached_room
local station
local preview = U.Application.isEditor or U.Application.platform == U.RuntimePlatform.WebGLPlayer

local function clock()
    local now = U.Time.realtimeSinceStartup
    local sample = tonumber(Utility.GetServerUnixTime())
    if not sample or sample <= 0 then stamp = nil; return end
    if sample ~= stamp then stamp, sampled_at = sample, now end
    return Room.now(stamp, sampled_at, now)
end

local function shared()
    return wishLedger ~= nil and self:IsSpawned() and Network.isNetworkSettled
end

local function identity(now, player)
    if preview then return "editor-preview" end
    if account ~= player.playerOpenID then
        account, room_id, room_probe, room_probe_at = player.playerOpenID, nil, nil, nil
    end
    if room_id or now < (room_probe_at or 0) then return room_id end
    local probe = {}
    room_probe, room_probe_at = probe, now + 3
    DouyinRoomService.GetCurrentRoomInfo(function(info)
        if room_probe ~= probe then return end
        local id = info and info.roomID
        if type(id) == "string" and #id > 0 and #id <= 100 then room_id = id end
    end)
    return room_id
end

local function station_near(player)
    local actor = player and player:GetActor()
    station = station or self.transform:Find("world_anchors/wish_station")
    if not actor or not station then return false end
    local p, s = actor.position, station.position
    return (p.x - s.x)^2 + (p.y - s.y)^2 + (p.z - s.z)^2 <= (Room.rules.radius + 1.25)^2
end

function ReadWishRoom()
    if not shared() then
        room_id, room_probe, room_probe_at, stamp = nil, nil, nil, nil
        return
    end
    local player, now = Players.GetLocalPlayer(), clock()
    if not player or not now then return end
    local id = identity(now, player)
    if not id then return end
    local wire = wishLedger:GetValue() or ""
    if wire ~= cached_wire then
        cached_wire, cached_room = wire, Room.decode(dkjson, wire)
    end
    return cached_room, id, now, stamp, preview
end

function AcceptWish(player_id, ticket, variant, wish)
    if not shared() or not self:HasOwnership() or type(player_id) ~= "number"
        or not math.tointeger(player_id) or player_id < 0 or player_id > 2147483647 then return end
    local now = clock()
    if not now then return end
    local player = Players.GetPlayer(player_id)
    if not station_near(player) then return end
    local ledger = Room.decode(dkjson, wishLedger:GetValue())
    if ledger and Room.add(ledger, ticket, player_id, player.playerName, variant, wish, stamp) then
        local value = Room.encode(dkjson, ledger)
        if value then
            wishLedger:SetValue(value)
            logger:info("Wish confirmed", ledger.count)
        else
            logger:warnOnce("size", "Wish ledger capacity reached")
        end
    end
end

function SendWish(ticket, variant, wish)
    if not shared() then return false end
    local player = Players.GetLocalPlayer()
    if not player then return false end
    if self:HasOwnership() then
        AcceptWish(player.playerID, ticket, variant, wish)
    else
        self:SendMessageToOwner("AcceptWish", player.playerID, ticket, variant, wish)
    end
    return true
end

return nil
