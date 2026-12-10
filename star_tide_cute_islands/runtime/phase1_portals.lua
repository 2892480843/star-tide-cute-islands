local Registry = require("config.world_registry")
local Logger = require("official.core.logger")
local logger = Logger.create("island-portals")
local U = CS.UnityEngine
local SAMPLE_SECONDS = 0.05
local MAX_HEIGHT_DIFFERENCE = 1.8
local LANDING_CLEARANCE = 0.22
local radius_squared = Registry.world.teleport_radius_m ^ 2

local pads = {}
local player
local active_pad
local entered_at
local next_sample = 0
local rearm_at = 0

function Start()
    local anchors = self.transform:Find("world_anchors")
    if anchors == nil then
        logger:warnOnce("anchors", "Missing world_anchors")
        return
    end

    for _, definition in ipairs(Registry.portal_pads) do
        local source = anchors:Find(definition.id)
        local destination = anchors:Find(Registry.teleport_destinations[definition.destination])
        if source == nil or destination == nil then
            logger:warnOnce("pad-" .. definition.sign, "Missing portal endpoint", definition.id)
        else
            pads[#pads + 1] = { source = source, destination = destination }
        end
    end
    logger:info("Portal pads ready", #pads)
end

local function pad_at(position)
    for _, pad in ipairs(pads) do
        local point = pad.source.position
        local dx, dz = position.x - point.x, position.z - point.z
        if dx * dx + dz * dz <= radius_squared and math.abs(position.y - point.y) <= MAX_HEIGHT_DIFFERENCE then
            return pad
        end
    end
end

function Update()
    local now = U.Time.realtimeSinceStartup
    if now < next_sample or #pads == 0 then return end
    next_sample = now + SAMPLE_SECONDS

    local actor = CS.DouyinActorService.GetLocalActor()
    if actor ~= player then
        player, active_pad, rearm_at = actor, nil, 0
    end
    if not actor or not actor.isLocal or not actor:IsGrounded() or not actor:CanMove() or now < rearm_at then
        active_pad = nil
        return
    end

    local pad = pad_at(actor.position)
    if pad ~= active_pad then
        active_pad, entered_at = pad, now
        return
    end
    if not pad or now - entered_at < Registry.world.teleport_seconds then return end

    local target = pad.destination.position
    active_pad, rearm_at = nil, now + Registry.world.teleport_rearm_seconds
    local ok, err = pcall(function()
        actor:StopMove()
        actor:Teleport(U.Vector3(target.x, target.y + LANDING_CLEARANCE, target.z))
    end)
    if not ok then logger:warnOnce("teleport", err) end
end
