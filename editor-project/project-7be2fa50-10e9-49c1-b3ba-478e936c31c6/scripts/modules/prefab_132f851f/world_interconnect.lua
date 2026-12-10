---@id a283d62b-ffdb-4ac3-9d82-46c8837fbd3f
---@referenceName modules_world_interconnect.lua
---@displayName 七岛连通
---@var TravelDefinitions:string="[]"

local U = CS.UnityEngine
local V = U.Vector3
local logger = require("official.core.logger").create("world-interconnect")

local PAD_RADIUS_SQUARED = 1.52 ^ 2
local PAD_HEIGHT = .40
local ARRIVAL_CLEARANCE = .13
local BOARD_INTERVAL = .05
local EASE_DELAY = .24

local rides = {}
local traveller, trip
local wait_for_exit = false
local next_board_sample = 0

local function pad_at(position)
    for _, ride in ipairs(rides) do
        local p = ride.start
        local dx, dz = position.x - p.x, position.z - p.z
        if dx * dx + dz * dz <= PAD_RADIUS_SQUARED and math.abs(position.y - p.y) <= PAD_HEIGHT then
            return ride
        end
    end
end

local function restore_controls(state)
    local actor = state.actor
    if not actor or not actor.gameObject then return end
    if actor.gravityScale == 0 then actor.gravityScale = state.gravity end
    actor.velocity = V.zero
    actor:Immobilize(false)
end

local function finish_trip(completed)
    local state = trip
    if not state then return end
    trip = nil
    wait_for_exit = true
    restore_controls(state)
    if completed then logger:info("Arrived", state.ride.id) end
end

function Start()
    local definitions = dkjson.decode(TravelDefinitions)
    if type(definitions) ~= "table" then
        logger:warnOnce("definitions", "Invalid inter-island travel definitions")
        return
    end
    for _, entry in ipairs(definitions) do
        local root = self.transform:Find(entry.id)
        local start = root and root:Find("Board")
        local finish = root and root:Find("Land")
        local first = root and root:Find("CurveA")
        local last = root and root:Find("CurveB")
        if start and finish and first and last and type(entry.seconds) == "number" and entry.seconds > 0 then
            rides[#rides+1] = {
                id = entry.id, duration = entry.seconds, start = start.position, finish = finish.position,
                first = first.position, last = last.position,
            }
        else
            logger:warnOnce(entry.id, "Missing travel anchors", entry.id)
        end
    end
end

local function fly(state, now)
    local actor, ride = state.actor, state.ride
    -- Ease the time on the authored path so boarding and landing have no speed discontinuity.
    local progress = math.min(1, (now - state.started) / ride.duration)
    local t = progress * progress * (3 - 2 * progress)
    local u = 1 - t
    actor.velocity = V.zero
    actor.position = state.origin * (u^3) + ride.first * (3*u*u*t)
        + ride.last * (3*u*t*t) + (ride.finish + V(0, ARRIVAL_CLEARANCE, 0)) * (t^3)
    if progress >= 1 then finish_trip(true) end
end

function LateUpdate()
    if #rides == 0 then return end
    local actor = CS.DouyinActorService.GetLocalActor()
    if traveller ~= actor then
        finish_trip(false)
        traveller, wait_for_exit = actor, false
    end
    if not actor or not actor.isLocal or not actor.gameObject then return end
    local now = U.Time.realtimeSinceStartup
    if trip then
        fly(trip, now)
        return
    end
    if now < next_board_sample then return end
    next_board_sample = now + BOARD_INTERVAL
    local ride = pad_at(actor.position)
    if not ride then
        wait_for_exit = false
        return
    end
    if wait_for_exit or not actor:IsGrounded() or not actor:CanMove() or actor:IsSitting() or actor:IsFlying() then return end
    trip = { ride = ride, actor = actor, started = now, origin = actor.position, gravity = actor.gravityScale }
    actor:StopMove()
    actor:Immobilize(true)
    actor.gravityScale = 0
    wait_for_exit = true
    next_board_sample = now + ride.duration + EASE_DELAY
    logger:info("Boarded", ride.id)
end

function OnActorDespawned(actor)
    if trip and trip.actor == actor then finish_trip(false) end
end

function OnDisable()
    finish_trip(false)
end

function OnDestroy()
    finish_trip(false)
end
