local registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local Explore = {}
Explore.__index = Explore

local anchors = registry.anchors
local ZIP_FROM = anchors[registry.zipline.start_id].position
local ZIP_TO = anchors[registry.zipline.end_id].position
local FALL_Y = registry.world.fall_below_y
local ZIP_SECONDS = registry.gameplay.zipline_seconds
local RESCUE_SECONDS = registry.world.return_after_fall_seconds

local PAD_RADIUS = 0.84
local CHIME_RADIUS = 2.55
local CHECKPOINT_MARGIN = 0.62
local JUMP_UP_SPEED = 10
-- Calibrated with the native Actor on all four Phase 1 terraces.
local JUMP_TRAVEL_SECONDS, AIR_DRAG = 1.09, 0.74
local JUMP_HORIZONTAL_SCALE = AIR_DRAG / (1 - math.exp(-AIR_DRAG * JUMP_TRAVEL_SECONDS))
local FADE_IN, FADE_OUT = RESCUE_SECONDS * 0.18, RESCUE_SECONDS * 0.66
local ZIP_CONTROL_1 = { x = 83, y = 15.5, z = 15 }
local ZIP_CONTROL_2 = { x = 36, y = 10, z = 16.5 }
local exposed_chimes = {}
for _, id in ipairs(registry.chime_sequence) do
    exposed_chimes[id] = true
end

local function distance_squared(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x * x + y * y + z * z
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function smooth(value)
    return value * value * (3 - 2 * value)
end

local function above(position, height)
    return { x = position.x, y = position.y + height, z = position.z }
end

local function floor_checkpoint(position)
    local best, height_error = nil, 0.40
    for _, floor in ipairs(registry.surfaces) do
        local origin = floor.position
        local start_z = floor.end_y and origin.z or origin.z - floor.depth / 2
        local end_z = start_z + floor.depth
        local left, right = origin.x - floor.width / 2, origin.x + floor.width / 2
        if position.x > left + CHECKPOINT_MARGIN and position.x < right - CHECKPOINT_MARGIN and
            position.z > start_z + CHECKPOINT_MARGIN and position.z < end_z - CHECKPOINT_MARGIN then
            local y = origin.y
            if floor.end_y then
                y = y + (floor.end_y - origin.y) * (position.z - start_z) / floor.depth
            end
            local error_y = math.abs(y - position.y)
            if error_y < height_error then
                best, height_error = { x = position.x, y = y + 0.13, z = position.z }, error_y
            end
        end
    end
    if best then
        for _, jump in ipairs(registry.lotus_route) do
            local pad = anchors[jump.launch_id].position
            if distance_squared(best, pad) < 1.1 ^ 2 then
                -- Leave recovering players beside the pad with room to approach it again.
                best.x = pad.x - 1.2
            end
        end
    end
    return best
end

local function pad_at(position)
    for _, jump in ipairs(registry.lotus_route) do
        local pad = anchors[jump.launch_id].position
        if distance_squared(position, pad) <= PAD_RADIUS ^ 2 then
            return jump
        end
    end
end

function Explore.zip_position(progress)
    local t = clamp(progress, 0, 1)
    local u = 1 - t
    local function axis(key, start_offset, end_offset)
        return u ^ 3 * (ZIP_FROM[key] + start_offset) + 3 * u ^ 2 * t * ZIP_CONTROL_1[key] +
            3 * u * t ^ 2 * ZIP_CONTROL_2[key] + t ^ 3 * (ZIP_TO[key] + end_offset)
    end
    return { x = axis("x", 0, 0), y = axis("y", 0.14, 0.045), z = axis("z", 0, 0) }
end

function Explore.new(state, port)
    return setmetatable({
        state = state,
        port = port,
        checkpoint = above(anchors.spawn.position, 0.16),
        chime_progress = 0,
        next_chime_at = 0,
        pad_ready_at = 0,
    }, Explore)
end

function Explore:set_state(state)
    self.state = state
    self.chime_progress = 0
end

function Explore:interaction(position, grounded)
    if self.rescue or self.release then
        return self.motion and self.motion.kind == "zip" and "zip_exit" or nil
    end
    if not position or not grounded then
        return nil
    end
    if distance_squared(position, ZIP_FROM) <= 2.85 ^ 2 then
        return "zip_start"
    end
    if distance_squared(position, anchors.west_chest.position) <= 2.45 ^ 2 then
        return "west_chest"
    end
    local nearest, best = nil, CHIME_RADIUS ^ 2
    for _, id in ipairs(registry.chime_sequence) do
        local distance = distance_squared(position, anchors[id].position)
        if distance <= best then
            nearest, best = id, distance
        end
    end
    return nearest
end

function Explore:ring_chime(id, now)
    if not exposed_chimes[id] or now < self.next_chime_at then
        return "ignored"
    end
    self.next_chime_at = now + registry.gameplay.hud.tap_throttle_ms / 1000
    if self.state.puzzle_west_solved then
        return "already_solved"
    end
    if id ~= registry.chime_sequence[self.chime_progress + 1] then
        self.chime_progress = 0
        return "wrong"
    end
    self.chime_progress = self.chime_progress + 1
    if self.chime_progress < #registry.chime_sequence then
        return "step"
    end
    self.chime_progress = 0
    PlayerState.solve_west_puzzle(self.state)
    self.port.changed()
    return "solved"
end

function Explore:RestorePlayerControl()
    if self.release then
        local ok, released = pcall(self.release)
        if ok and released ~= false then
            self.release = nil
        end
    end
    return self.release == nil
end

function Explore:finish_motion(reason, actor, now)
    local motion = self.motion
    self.motion = nil
    self:RestorePlayerControl()
    if not motion then
        return
    end
    if motion.kind == "zip" and motion.actor == actor and (reason == "cancelled" or reason == "interrupted") then
        self.port.warp(actor, self.checkpoint)
    end
    self.port.effect("motion_finished", motion.kind, reason, now and now - motion.started)
end

function Explore:interrupt(actor, now)
    self:finish_motion("interrupted", actor, now)
    if self.rescue then
        self.rescue = nil
        self.port.fade(0)
    end
end

function Explore:start_zip(now, actor)
    if not self:RestorePlayerControl() then
        return false
    end
    local release = self.port.lock(actor, "zip")
    if not release then
        return false
    end
    self.release = release
    local start = Explore.zip_position(0)
    self.motion = { actor = actor, kind = "zip", started = now, expected = start }
    self.port.ride(actor, start)
    self.port.effect("zip_started", ZIP_FROM)
    return true
end

function Explore:activate(id, now, actor, position, grounded, can_change)
    if self:interaction(position, grounded) ~= id or id == nil then
        return "out_of_range"
    end
    if id == "zip_exit" then
        self:finish_motion("cancelled", actor, now)
        return "cancelled"
    end
    if id == "zip_start" then
        return self:start_zip(now, actor) and "riding" or "busy"
    end
    if not can_change then
        return "profile_pending"
    end
    if id == "west_chest" then
        local result = PlayerState.claim_west_chest(self.state)
        if result == "claimed" then
            self.port.changed()
        end
        self.port.effect("chest", result)
        return result
    end
    local result = self:ring_chime(id, now)
    if result ~= "ignored" then
        self.port.effect("chime", id, result, self.chime_progress)
    end
    return result
end

function Explore:launch(now, actor, position, jump)
    local landing = anchors[jump.landing_id].position
    local velocity = {
        x = (landing.x - position.x) * JUMP_HORIZONTAL_SCALE,
        y = JUMP_UP_SPEED,
        z = (landing.z - position.z) * JUMP_HORIZONTAL_SCALE,
    }
    local release = self.port.launch(actor, velocity)
    self.pad_latch = jump.launch_id
    if release then
        self.release = release
        self.motion = { actor = actor, kind = "lotus", started = now, jump = jump }
        self.port.effect("lotus", anchors[jump.launch_id].position, jump.launch_id)
    end
end

function Explore:update_rescue(now, actor)
    local rescue = self.rescue
    local elapsed = now - rescue.started
    if not rescue.warped and elapsed >= FADE_IN then
        self.port.warp(actor, rescue.target)
        rescue.warped = true
        self.pad_ready_at = now + 0.55
        self.port.effect("rescued", elapsed)
    end
    if elapsed >= FADE_OUT then
        self.rescue = nil
        self.port.fade(0)
        return
    end
    local alpha = elapsed < FADE_IN and smooth(clamp(elapsed / FADE_IN, 0, 1)) or
        1 - smooth(clamp((elapsed - FADE_IN - 0.06) / (FADE_OUT - FADE_IN - 0.06), 0, 1))
    self.port.fade(alpha * 0.95)
end

function Explore:update_motion(now, actor, position, grounded)
    local motion = self.motion
    local elapsed = now - motion.started
    if motion.kind == "zip" then
        if distance_squared(position, motion.expected) > 2.25 ^ 2 then
            self:finish_motion("interrupted", actor, now)
            return
        end
        if motion.touchdown_at then
            if not grounded and now >= motion.touchdown_at + 0.28 then
                self.port.warp(actor, above(ZIP_TO, 0.025))
                grounded = true
            end
            if grounded then
                self.checkpoint = above(ZIP_TO, 0.13)
                self:finish_motion("arrived", actor, now)
            end
            return
        end
        local progress = math.min(1, elapsed / ZIP_SECONDS)
        local point = Explore.zip_position(progress)
        motion.expected = point
        self.port.ride(actor, point)
        if progress >= 1 then
            motion.touchdown_at = now
        end
        return
    end
    local landing = anchors[motion.jump.landing_id].position
    if grounded and elapsed > 0.18 then
        local landed = distance_squared(position, landing) <= 1.9 ^ 2
        self:finish_motion(landed and "landed" or "interrupted", actor, now)
        self.pad_ready_at = now + 0.18
    elseif elapsed >= 1.8 then
        self:finish_motion("interrupted", actor, now)
        self.pad_ready_at = now + 0.18
    end
end

function Explore:update(now, actor, position, grounded, free_to_use, interrupted)
    if self.motion and (self.motion.actor ~= actor or not position) then
        self:interrupt(actor, now)
        return
    end
    if not self.motion then
        self:RestorePlayerControl()
    end
    if self.rescue and (self.rescue.actor ~= actor or not position) then
        self.rescue = nil
        self.port.fade(0)
    end
    if not actor or not position then
        return
    end
    if position.y < FALL_Y and not self.rescue then
        self:finish_motion("rescue", actor, now)
        self.rescue = { actor = actor, started = now, target = self.checkpoint }
        self.port.effect("rescue_started", position)
    end
    if self.rescue then
        self:update_rescue(now, actor)
        return
    end
    if self.motion then
        if interrupted then
            self:interrupt(actor, now)
        else
            self:update_motion(now, actor, position, grounded)
        end
        return
    end
    if interrupted then return end
    if grounded then
        self.checkpoint = floor_checkpoint(position) or self.checkpoint
    end
    local pad = grounded and pad_at(position)
    if not pad then
        self.pad_latch = nil
    elseif free_to_use and now >= self.pad_ready_at and self.pad_latch ~= pad.launch_id and not self.release then
        self:launch(now, actor, position, pad)
    end
end

return Explore
