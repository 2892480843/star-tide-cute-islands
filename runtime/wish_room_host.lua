---@displayName 星潮灯市房间天灯
---@start
---@varSync wishLedger:string
---@end

local Room = require("modules.wish_room")
local Pose = require("runtime.wish_pose")
local poses = Pose.new()
local teardown

local function ready()
    return self:IsSpawned() and CS.DouyinNetService.isNetworkSettled
end

local function near_station(player)
    local actor = player and player:GetActor()
    if not actor then return false end
    local p = actor.position
    -- The room owner sees client positions after network interpolation.
    return (p.x - 25)^2 + p.y^2 + (p.z - 10)^2 <= 5^2
end

function ReadWishLedger()
    if ready() then return wishLedger:GetValue() or "" end
end

function ApplyWishRequest(player_id, variant, wish, issued, nonce)
    if not ready() or not self:HasOwnership() then return end
    local now = tonumber(CS.DouyinUtility.GetServerUnixTime())
    local request = { player = player_id, variant = variant, wish = wish, issued = issued, nonce = nonce }
    if not Room.request_valid(request, now) then return end
    local player = CS.DouyinPlayerService.GetPlayer(player_id)
    if not near_station(player) then return end
    local room = Room.decode(dkjson, wishLedger:GetValue())
    if not room then return end
    if Room.add(room, request, now, player.playerName) == "accepted" then
        local encoded = Room.encode(dkjson, room)
        if encoded then wishLedger:SetValue(encoded) end
    end
end

function SendWishRequest(player, variant, wish, issued, nonce)
    if not ready() then return false end
    local current = CS.DouyinPlayerService.GetLocalPlayer()
    if not current or current.playerID ~= player then return false end
    if self:HasOwnership() then
        ApplyWishRequest(player, variant, wish, issued, nonce)
    else
        self:SendMessageToOwner("ApplyWishRequest", player, variant, wish, issued, nonce)
    end
    return true
end

function PlayWishPose(actor, pose_kind)
    return poses:start(actor, pose_kind)
end

function BindLocalRuntimeTeardown(callback)
    if type(callback) ~= "function" then return false end
    if teardown and teardown ~= callback then pcall(teardown) end
    teardown = callback
    return true
end

function LateUpdate()
    poses:update()
end

function OnDisable()
    poses:reset()
end

function OnDestroy()
    pcall(poses.reset, poses)
    if teardown then
        local callback = teardown
        teardown = nil
        pcall(callback)
    end
end
