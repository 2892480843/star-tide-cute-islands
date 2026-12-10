local Altar = require("modules.altar_mix_and_social")
local Assets = require("runtime.altar_assets")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Camera = CS.DouyinCameraService
local log = require("official.core.logger").create("star_tide_altar_motion")

local Review = {}
Review.__index = Review
local Flight = {}
Flight.__index = Flight

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function smooth(value)
    return value * value * (3 - 2 * value)
end

local function position_delta(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x * x + y * y + z * z
end

local function actor_alive(actor)
    local ok, object = pcall(function() return actor and actor.gameObject end)
    return ok and Lifetime.alive(object)
end

function Review.new()
    return setmetatable({}, Review)
end

function Review:begin(actor)
    if self.lease or not actor or not actor.isLocal or not actor:CanMove() or not actor:IsGrounded() or Camera.IsPhotographMode() then
        return nil
    end
    local cam, yaw, pitch = Camera.GetCamera(), Camera.GetYaw(), Camera.GetPitch()
    if not cam or yaw == nil or pitch == nil then
        return nil
    end
    local point, position, forward = actor.position, cam.transform.position, cam.transform.forward
    local x, z = position.x - point.x, position.z - point.z
    local planar_forward = math.sqrt(forward.x * forward.x + forward.z * forward.z)
    if planar_forward < 0.05 then
        return nil
    end
    local original_distance = math.sqrt(x * x + z * z) / planar_forward
    if original_distance < 0.1 or original_distance ~= original_distance then
        return nil
    end

    local previous = { actor = actor, point = point, camera = cam, yaw = yaw, pitch = pitch,
        distance = original_distance, fov = cam.fieldOfView, speed = actor.speed }
    self.lease = previous
    local cleanup = {}
    local function release()
        local complete = true
        for i = #cleanup, 1, -1 do
            if cleanup[i] then
                if pcall(cleanup[i]) then
                    cleanup[i] = false
                else
                    complete = false
                end
            end
        end
        if complete then
            self.lease, self.pending_restore = nil, nil
            self.settle = { camera = previous.camera, yaw = previous.yaw, pitch = previous.pitch,
                ends_at = U.Time.realtimeSinceStartup + 0.27 }
            log:info("review restored")
        end
        return complete
    end
    self.pending_restore = release
    local ok, err = pcall(function()
        cleanup[1] = function() if actor_alive(actor) then actor:Immobilize(false) end end
        actor:StopMove()
        actor:Immobilize(true)
        cleanup[2] = function() if actor_alive(actor) then actor.speed = previous.speed end end
        actor.speed = 0
        actor.velocity = U.Vector3.zero
        cleanup[3] = function() if Camera.GetCamera() == cam then cam.fieldOfView = previous.fov end end
        cleanup[4] = function() if Camera.GetCamera() == cam then Camera.SetYaw(previous.yaw) end end
        cleanup[5] = function() if Camera.GetCamera() == cam then Camera.SetPitch(previous.pitch) end end
        cleanup[6] = function() if Camera.GetCamera() == cam then Camera.SetDistance(previous.distance) end end
        cleanup[7] = function() if Camera.GetCamera() == cam then Camera.SetOffset(U.Vector3.zero) end end
        Camera.SetDistance(24)
    end)
    if not ok then
        release()
        log:warn("review control unavailable", tostring(err))
        return nil
    end
    log:info("review started", previous.yaw, previous.pitch, previous.distance)
    return release
end

function Review:frame(actor, elapsed, duration)
    local lease = self.lease
    if not lease or actor ~= lease.actor or Camera.GetCamera() ~= lease.camera or Camera.IsPhotographMode() then
        return false
    end
    local point = actor.position
    if position_delta(point, lease.point) > 1.8 ^ 2 then
        return false
    end
    if point.y > lease.point.y + 0.10 then
        actor:Teleport(lease.point)
    end
    actor.velocity = U.Vector3.zero

    local progress = clamp(elapsed / duration, 0, 1)
    local opening = smooth(clamp(elapsed / 0.72, 0, 1))
    local angle = lease.yaw + 360 * smooth(progress)
    local pitch = lease.pitch + (19 + 9 * math.sin(progress * math.pi) - lease.pitch) * opening
    Camera.SetOffset(U.Vector3(0, 2.25 * opening, -15.5 * opening))
    Camera.SetYaw(angle % 360)
    Camera.SetPitch(pitch)
    lease.camera.fieldOfView = lease.fov + (math.max(lease.fov, 66) - lease.fov) * opening
    return true
end

function Review:recover()
    if self.pending_restore then
        return self.pending_restore()
    end
    local settle = self.settle
    if settle then
        if U.Time.realtimeSinceStartup < settle.ends_at and Camera.GetCamera() == settle.camera and not Camera.IsPhotographMode() then
            Camera.SetPitch(settle.pitch)
            Camera.SetYaw(settle.yaw)
        else
            self.settle = nil
        end
    end
    return true
end

local function synthesize(name)
    local rate, length = 12000, 9600
    local buffer = CS.System.Array.CreateInstance(typeof(CS.System.Single), length)
    local filtered, seed = 0, 172
    for i = 0, length - 1 do
        local t = i / rate
        local sample
        if name == "wind" then
            seed = seed * 16807 % 2147483647
            filtered = 0.83 * filtered + 0.17 * (seed / 1073741824 - 1)
            local taper = math.min(i / 720, (length - 1 - i) / 720, 1)
            sample = taper * (filtered * 0.72 + math.sin(t * 155) * 0.044)
        else
            local envelope = math.min(t * 95, 1) * math.exp(-t * 8.7)
            local angular = 784 * math.pi * 2
            sample = envelope * (math.sin(t * angular) * 0.38 + math.sin(t * angular * 2.013) * 0.12)
        end
        buffer[i] = sample
    end
    local clip = Lifetime.keep(U.AudioClip.Create("star_kite_" .. name, length, 1, rate, false))
    assert(clip:SetData(buffer, 0), "star kite audio upload failed")
    return clip
end

function Flight.new(parent, assets)
    return setmetatable({ parent = parent, assets = assets, trails = {}, sound = {} }, Flight)
end

function Flight:build()
    local model = self.assets:clone_prop(self.parent, "mount_star_kite", "star_kite_mount")
        or self.assets:kite(self.parent, "star_kite_mount")
    model.transform.localScale = U.Vector3(1.75, 1.66, 1.25)
    local trails, sound = {}, {}
    local ok, err = pcall(function()
        for _, x in ipairs({ -1.0, 1.0 }) do
            local node = Assets.group(model, "glow_tail", U.Vector3(x, 0.08, 0))
            local trail = node:AddComponent(typeof(U.TrailRenderer))
            trail.sharedMaterial = self.assets.neutral
            trail.time, trail.minVertexDistance = 0.62, 0.075
            trail.numCapVertices = 3
            trail.emitting = false
            trails[#trails + 1] = trail
        end
        for _, name in ipairs({ "wind", "chime" }) do
            local source = Assets.group(model, "flight_" .. name):AddComponent(typeof(U.AudioSource))
            source.clip = synthesize(name)
            source.loop, source.playOnAwake, source.spatialBlend = true, false, 0
            sound[name] = source
        end
        model:SetActive(false)
    end)
    if not ok then
        U.Object.Destroy(model)
        error(err)
    end
    self.model, self.trails, self.sound = model, trails, sound
end

function Flight:start(actor)
    if self.actor or not actor or not actor.isLocal or not actor:CanMove() then
        return false
    end
    if not Lifetime.alive(self.model) then
        self:build()
    end
    local base = actor.speed
    local handler = function()
        if self.applied_speed and not self.stopping then
            self.pending_jump = { at = U.Time.time, y = actor.position.y }
        end
    end
    self.actor, self.base_speed, self.handler = actor, base, handler
    self.stopping = false
    self.jump_event = actor.onJump
    self.jump_event:AddListener(handler)
    self.applied_speed = Altar.mount_speed(base)
    actor.speed = self.applied_speed
    self.model.transform:SetParent(actor.gameObject.transform, false)
    self.model.transform.localPosition = U.Vector3(0, 0.12, 0.36)
    self.model.transform.localRotation = U.Quaternion.Euler(86, 0, 0)
    self.model:SetActive(true)
    log:info("kite mounted", base, actor.speed)
    return true
end

function Flight:hide_fx()
    self.fx_amount = nil
    if self.fx_active then
        self.fx_active = false
        for _, trail in ipairs(self.trails) do
            if Lifetime.alive(trail) then
                pcall(function()
                    trail.emitting = false
                    trail:Clear()
                end)
            end
        end
        for _, source in pairs(self.sound) do
            if Lifetime.alive(source) then pcall(function() source:Stop() end) end
        end
    end
end

function Flight:paint_fx(amount)
    if amount <= 0 then
        self:hide_fx()
        return
    end
    if self.fx_active and math.abs(amount - (self.fx_amount or 0)) < 0.02 then return end
    self.fx_amount = amount
    for i, trail in ipairs(self.trails) do
        local cyan = i == 1
        local alpha = 0.20 + 0.75 * amount
        trail.startColor = cyan and U.Color(0.31, 1, 0.86, alpha) or U.Color(1, 0.85, 0.38, alpha)
        trail.endColor = U.Color(0.15, 0.59, 0.65, 0)
        trail.startWidth, trail.endWidth = 0.083 + 0.18 * amount, 0.008
        trail.emitting = true
    end
    local wind, chime = self.sound.wind, self.sound.chime
    wind.volume, wind.pitch = 0.14 + amount * 0.42, 0.76 + amount * 0.63
    chime.volume, chime.pitch = 0.08 + amount * 0.15, 0.70 + amount * 0.58
    if not self.fx_active then
        self.fx_active = true
        wind:Play()
        chime:Play()
    end
end

function Flight:restore_speed()
    local actor, applied = self.actor, self.applied_speed
    if applied and actor_alive(actor) and math.abs(actor.speed - applied) < 0.005 then
        actor.speed = self.base_speed
    end
    self.applied_speed = nil
end

function Flight:suspend(actor)
    if self.actor == actor and not self.stopping then
        self:restore_speed()
        self.pending_jump, self.glide_limit, self.last_grounded = nil, nil, nil
        self:hide_fx()
    end
    return true
end

function Flight:stop(suppressed)
    local actor = self.actor
    if not actor then
        return
    end
    self:hide_fx()
    self.stopping, self.pending_jump, self.glide_limit = true, nil, nil
    local alive = actor_alive(actor)
    if self.jump_event then
        local ok = pcall(function() self.jump_event:RemoveListener(self.handler) end)
        if ok or not alive then self.jump_event = nil end
    end
    if Lifetime.alive(self.model) then
        self.model:SetActive(false)
        if Lifetime.alive(self.parent) then self.model.transform:SetParent(self.parent.transform, false) end
    else
        self.model, self.trails, self.sound = nil, {}, {}
    end
    if self.jump_event or (suppressed and alive and self.applied_speed) then return end
    self:restore_speed()
    self.actor, self.handler, self.last_clock, self.last_grounded = nil, nil, nil, nil
    log:info("kite stowed", self.base_speed)
end

function Flight:update(actor, suppressed)
    if not self.actor then
        return
    end
    if self.actor ~= actor or self.stopping then
        self:stop(self.actor == actor and suppressed)
        return
    end
    local now = U.Time.time
    local dt = clamp(now - (self.last_clock or now), 0, 0.065)
    self.last_clock = now
    if suppressed then
        self.pending_jump, self.glide_limit, self.last_grounded = nil, nil, nil
        self:hide_fx()
        return
    end
    if not self.applied_speed then
        self.base_speed = actor.speed
        self.applied_speed = Altar.mount_speed(self.base_speed)
        actor.speed = self.applied_speed
    end

    local grounded, velocity = actor:IsGrounded(), actor.velocity
    if self.pending_jump then
        local waited = now - self.pending_jump.at
        if waited > 0.16 then
            self.pending_jump = nil
        elseif not grounded and velocity.y > 0 then
            local boosted = Altar.boost_jump(velocity.y, actor.position.y - self.pending_jump.y)
            actor.velocity = U.Vector3(velocity.x, boosted, velocity.z)
            log:info("kite jump boost", velocity.y, boosted)
            self.pending_jump = nil
            velocity = actor.velocity
        end
    end

    if grounded then
        self.glide_limit = nil
    elseif velocity.y <= 0 then
        local fall, limit = Altar.glide_speed(velocity.y, self.glide_limit, dt)
        self.glide_limit = limit
        if fall > velocity.y + 0.01 then
            actor.velocity = U.Vector3(velocity.x, fall, velocity.z)
            velocity = actor.velocity
        end
    else
        self.glide_limit = nil
    end
    if grounded and self.last_grounded == false then
        self:hide_fx()
    else
        self:paint_fx(Altar.motion_intensity(velocity, grounded))
    end
    self.last_grounded = grounded
end

return { Review = Review, Flight = Flight }
