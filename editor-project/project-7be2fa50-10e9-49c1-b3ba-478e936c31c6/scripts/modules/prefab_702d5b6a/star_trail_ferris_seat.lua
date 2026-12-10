---@id 1d1558fe-5915-4d02-8f7f-7f5be7e85c4c
---@referenceName star_trail_ferris_seat.lua
---@displayName 星轨摩天轮吊舱座位

local U = CS.UnityEngine
local V = U.Vector3
local seat, boarding, requested, passenger

function Start()
    seat = assert(self.transform:Find("Seat"), "Ferris seat anchor missing")
    boarding = assert(self.transform.parent:Find("BoardingPoint"), "Ferris boarding point missing")
end

function IsAvailable()
    return seat ~= nil and passenger == nil and requested == nil
end

function IsPassenger(actor)
    return passenger ~= nil and passenger.actor == actor
end

function RequestSeat(actor)
    if not IsAvailable() or not actor or not actor.isLocal or actor:IsSitting() then return false end
    requested = actor
    local ok = pcall(function() actor:SitDown(self.gameObject) end)
    if not ok then requested = nil end
    return ok
end

local function align(state)
    local trans = state.actor.gameObject.transform
    if trans.parent ~= seat then
        trans:SetParent(seat, true)
        local s, target = state.worldScale, seat.lossyScale
        trans.localScale = V(s.x / target.x, s.y / target.y, s.z / target.z)
    end
    trans.localPosition = V.zero
    trans.localRotation = U.Quaternion.identity
    if state.hips then trans.position = trans.position + (seat.position - state.hips.position) end
end

function OnSeatEntered(actor)
    if not seat or not actor or not actor.gameObject or passenger then return end
    if actor.isLocal and requested ~= actor then
        actor:StandUp(self.gameObject)
        return
    end
    requested = nil
    local trans = actor.gameObject.transform
    local state = {
        actor = actor, parent = trans.parent, scale = trans.localScale, worldScale = trans.lossyScale,
        colliders = {},
    }
    passenger = state
    local animator = actor.gameObject:GetComponentInChildren(typeof(U.Animator))
    if animator and animator.isHuman then state.hips = animator:GetBoneTransform(U.HumanBodyBones.Hips) end
    local colliders = actor.gameObject:GetComponents(typeof(U.Collider))
    for i = 0, colliders.Length - 1 do
        local c = colliders[i]
        if c.enabled and not c.isTrigger then
            state.colliders[#state.colliders + 1] = c
            c.enabled = false
        end
    end
    if actor.isLocal then
        state.locked = true
        actor:Immobilize(true)
    end
    align(state)
end

local function restore(actor)
    local state = passenger
    if not state or state.actor ~= actor then return end
    passenger = nil
    if not actor.gameObject then return end
    local trans = actor.gameObject.transform
    trans:SetParent(state.parent, true)
    trans.localScale = state.scale
    if actor.isLocal then
        actor:Teleport(boarding.position, boarding.rotation)
    else
        actor.position, actor.rotation = boarding.position, boarding.rotation
    end
    for _, c in ipairs(state.colliders) do c.enabled = true end
    if state.locked then actor:Immobilize(false) end
end

function OnSeatExited(actor)
    if actor == requested then requested = nil end
    restore(actor)
end

function ReleaseSeat(actor)
    if requested ~= actor and not IsPassenger(actor) then return end
    requested = nil
    if actor and actor.gameObject and actor.isLocal then
        pcall(function() actor:StandUp(self.gameObject) end)
    end
    restore(actor)
end

function LateUpdate()
    if not passenger then return end
    if not passenger.actor.gameObject then passenger = nil; return end
    align(passenger)
end

function OnActorDespawned(actor)
    if requested == actor then requested = nil end
    if IsPassenger(actor) then passenger = nil end
end

function OnDisable()
    local actor = passenger and passenger.actor or requested
    if actor then ReleaseSeat(actor) end
end

function OnDestroy()
    OnDisable()
end
