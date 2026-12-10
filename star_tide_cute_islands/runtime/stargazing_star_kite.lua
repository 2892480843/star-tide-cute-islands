local Rules = require("config.world_registry").vehicles.mount_star_kite
local Lifetime = require("runtime.lifetime")
local log = require("official.core.logger").create("stargazing-star-kite")
local U = CS.UnityEngine
local V, Q = U.Vector3, U.Quaternion

local Flight = {}
Flight.__index = Flight

local GLIDE_GRAVITY = .32
local GLIDE_FALL_SPEED = 4.2
local TAU = 2 * math.pi
local prism_colors = {
    { 255, 128, 156 }, { 255, 191, 122 }, { 252, 234, 124 },
    { 122, 240, 172 }, { 108, 218, 255 }, { 190, 155, 255 },
}

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function set_visible(root, visible)
    if Lifetime.alive(root) and root.gameObject.activeSelf ~= visible then
        root.gameObject:SetActive(visible)
    end
end

local function find_part(root, name)
    if root.name == name then return root end
    for i = 0, root.childCount - 1 do
        local part = find_part(root:GetChild(i), name)
        if part then return part end
    end
end

local function actor_alive(actor)
    local ok, object = pcall(function() return actor.gameObject end)
    return ok and Lifetime.alive(object)
end

local function read_stat(actor, field)
    local value = actor[field]
    -- The SDK reports jumpHeight with a negative sign and accepts its magnitude.
    return field == "jumpHeight" and math.abs(value) or value
end

local function set_stat(motion, field, value)
    motion.applied[field] = value
    motion.actor[field] = value
    motion.applied[field] = read_stat(motion.actor, field)
end

local function restore_stat(motion, field)
    local applied = motion.applied[field]
    if applied == nil then return true end
    local ok, err = pcall(function()
        if math.abs(read_stat(motion.actor, field) - applied) < .005 then
            motion.actor[field] = motion.base[field]
        end
    end)
    if ok then
        motion.applied[field] = nil
    else
        log:warnOnce("restore-" .. field, tostring(err))
    end
    return ok
end

local function destroy(object)
    if Lifetime.alive(object) then U.Object.Destroy(object) end
end

local function glint_texture()
    local size, pixels = 24, {}
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local dx, dy = math.abs(x + .5 - size / 2) / (size / 2), math.abs(y + .5 - size / 2) / (size / 2)
            local core = math.max(0, 1 - 1.8 * math.sqrt(dx * dx + dy * dy)) ^ 2
            local glint = math.max(0, 1 - dx - dy) * math.max(0, 1 - 10 * math.min(dx, dy))
            pixels[#pixels + 1] = string.char(255, 255, 255, math.floor(255 * math.max(core, glint)))
        end
    end
    return table.concat(pixels)
end

local function chime_samples()
    local rate, length = 12000, 14880
    local buffer = CS.System.Array.CreateInstance(typeof(CS.System.Single), length)
    local notes = { { .035, 783.99, .26 }, { .285, 1046.50, .20 }, { .61, 1174.66, .15 } }
    local wind, seed = 0, 172
    for i = 0, length - 1 do
        local t = i / rate
        seed = seed * 16807 % 2147483647
        wind = .86 * wind + .14 * (seed / 1073741824 - 1)
        local sample = .25 * wind
        for _, note in ipairs(notes) do
            local age = t - note[1]
            if age >= 0 then
                local angle = TAU * note[2] * age
                local envelope = math.min(1, age * 190) * math.exp(-age * 8.9)
                sample = sample + note[3] * envelope * (math.sin(angle) + .22 * math.sin(2.01 * angle))
            end
        end
        buffer[i] = sample * math.min(1, i / 260, (length - i - 1) / 580)
    end
    return buffer, rate, length
end

function Flight.new(root)
    local self = setmetatable({ root = root, ribbons = {}, emission = 0, dust_index = 0 }, Flight)
    if not Lifetime.alive(root) then return self end
    set_visible(root, false)
    local nose = find_part(root, "KiteNose")
    if nose then
        local offset = root:InverseTransformPoint(nose.position)
        self.alignment = Q.Euler(0, -math.deg(math.atan(offset.x, offset.z)), 0)
    else
        self.alignment = Q.identity
    end
    self.left_dust = find_part(root, "StardustLeft")
    self.right_dust = find_part(root, "StardustRight")
    for i, name in ipairs({ "RibbonLeft", "RibbonRight" }) do
        local node = find_part(root, name)
        if node then self.ribbons[#self.ribbons + 1] = { node = node, rest = node.localRotation, side = i * 2 - 3 } end
    end
    return self
end

function Flight:build_effects()
    if self.effects_built then return end
    self.effects_built = true
    self.effects = U.GameObject("StarlightKite Effects")
    self.effects:SetActive(false)
    self.effects.transform:SetParent(self.root, false)

    local dust_ok, dust_err = pcall(function()
        local shader = assert(U.Shader.Find("Sprites/Default"), "starlight particle shader missing")
        self.texture = U.Texture2D(24, 24, U.TextureFormat.RGBA32, false)
        self.texture.wrapMode = U.TextureWrapMode.Clamp
        self.texture:LoadRawTextureData(glint_texture())
        self.texture:Apply(false, true)
        self.material = U.Material(shader)
        self.material.mainTexture = self.texture
        local dust = self.effects:AddComponent(typeof(U.ParticleSystem))
        local main = dust.main
        main.playOnAwake, main.maxParticles = false, 72
        main.simulationSpace = U.ParticleSystemSimulationSpace.World
        main.gravityModifierMultiplier = .09
        local emission = dust.emission
        emission.enabled = false
        self.effects:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = self.material
        self.dust = dust
    end)
    if not dust_ok then log:warnOnce("stardust", tostring(dust_err)) end

    local audio_ok, audio_err = pcall(function()
        local buffer, rate, length = chime_samples()
        self.clip = U.AudioClip.Create("Starlight kite flight", length, 1, rate, false)
        assert(self.clip:SetData(buffer, 0), "could not fill starlight chime")
        local audio = self.effects:AddComponent(typeof(U.AudioSource))
        audio.playOnAwake, audio.loop, audio.spatialBlend = false, true, 0
        audio.clip = self.clip
        self.audio = audio
    end)
    if not audio_ok then log:warnOnce("chime", tostring(audio_err)) end
    self.effects:SetActive(true)
end

function Flight:quiet()
    self.emission = 0
    if not self.effects_active then return end
    self.effects_active = false
    for _, ribbon in ipairs(self.prism or {}) do
        if Lifetime.alive(ribbon) then ribbon.emitting=false; ribbon:Clear() end
    end
    if Lifetime.alive(self.dust) then self.dust:Stop(false, U.ParticleSystemStopBehavior.StopEmittingAndClear) end
    if Lifetime.alive(self.audio) then self.audio:Stop() end
end

function Flight:land(motion)
    self:quiet()
    restore_stat(motion, "gravityScale")
end

function Flight:equip(actor)
    local speed, jump, gravity = actor.speed, read_stat(actor, "jumpHeight"), actor.gravityScale
    if not (speed > 0 and speed < math.huge and jump > 0 and jump < math.huge
        and gravity > 0 and gravity < math.huge) then return false end
    local motion = { actor = actor, base = { speed = speed, jumpHeight = jump, gravityScale = gravity }, applied = {} }
    self.motion = motion
    local ok, err = pcall(function()
        set_stat(motion, "speed", speed * Rules.speed_multiplier)
        set_stat(motion, "jumpHeight", jump * Rules.jump_multiplier)
        motion.landing_event = actor.onFallingGround
        motion.on_land = function()
            if self.motion == motion and not motion.releasing then
                motion.touched_down = true
                self:land(motion)
            end
        end
        motion.landing_event:AddListener(motion.on_land)
    end)
    if not ok then
        self:suspend()
        log:warnOnce("equip", tostring(err))
        return false
    end
    return true
end

function Flight:suspend()
    self.last_time = nil
    local motion = self.motion
    if motion then motion.releasing = true end
    self:quiet()
    set_visible(self.root, false)
    if not motion then return true end

    local alive, released = actor_alive(motion.actor), true
    if motion.landing_event then
        local ok = pcall(function() motion.landing_event:RemoveListener(motion.on_land) end)
        if ok or not alive then motion.landing_event = nil else released = false end
    end
    if alive then
        for _, field in ipairs({ "speed", "jumpHeight", "gravityScale" }) do
            if not restore_stat(motion, field) then released = false end
        end
    end
    if released then self.motion = nil end
    return released
end

function Flight:pose(actor, velocity, grounded, now)
    local facing = actor.gameObject.transform.eulerAngles.y
    local yaw = math.rad(facing)
    local forward_x, forward_z = math.sin(yaw), math.cos(yaw)
    local point = actor.position
    local drift = math.cos(yaw) * velocity.x - forward_x * velocity.z
    local pitch = grounded and -1.5 or clamp(-velocity.y * 1.9, -12, 8)
    local roll = clamp(-drift * 2.2, -6, 6) + math.sin(now * 3.1) * (grounded and .75 or 1.8)
    self.root.position = V(point.x + forward_x * .17, point.y + .19, point.z + forward_z * .17)
    self.root.rotation = Q.Euler(pitch, facing, roll) * self.alignment
    for _, ribbon in ipairs(self.ribbons) do
        local wave = math.sin(now * 7 + ribbon.side) * (grounded and 2.5 or 7)
        ribbon.node.localRotation = ribbon.rest * Q.Euler(wave, wave * .58, 0)
    end
end

function Flight:prism_trails()
    if not self.material or self.prism_unavailable then return end
    if not self.prism then
        self.prism={}
        local ok, err=pcall(function()
            for index, side in ipairs({-1,1}) do
                local streamer=U.GameObject("PrismKiteRibbon_"..index)
                streamer.transform:SetParent(self.effects.transform,false)
                streamer.transform.localPosition=V(side*.38,.04,-.75)
                local ribbon=streamer:AddComponent(typeof(U.TrailRenderer))
                self.prism[index]=ribbon
                ribbon.sharedMaterial=self.material
                ribbon.time,ribbon.startWidth,ribbon.endWidth=.58,.16,0
                ribbon.minVertexDistance=.075
                ribbon.startColor=index==1 and U.Color(1,.52,.69,.95) or U.Color(.45,.88,1,.95)
                ribbon.endColor=index==1 and U.Color(1,.81,.40,0) or U.Color(.72,.55,1,0)
            end
        end)
        if not ok then
            self.prism_unavailable=true
            log:warnOnce("prism-trails",tostring(err))
        end
    end
    for _, ribbon in ipairs(self.prism) do ribbon.emitting=true end
end

function Flight:trail(velocity, amount, dt, rainbow)
    if not self.effects_active then
        self.effects_active = true
        if self.dust then self.dust:Play(false) end
    end
    if self.audio then
        self.audio.pitch = .82 + .48 * amount
        self.audio.volume = .66 * amount
        if not self.audio.isPlaying then self.audio:Play() end
    end
    if not self.dust then return end
    if rainbow then self:prism_trails() end
    self.emission = math.min(self.emission + dt * (8 + 44 * amount), 5)
    local count = math.floor(self.emission)
    self.emission = self.emission - count
    if count == 0 then return end
    local emit = U.ParticleSystem.EmitParams()
    for _ = 1, count do
        self.dust_index = (self.dust_index + 1) % 60
        local index = self.dust_index
        local side = index % 2 * 2 - 1
        local anchor = side == -1 and self.left_dust or self.right_dust
        emit.position = anchor and anchor.position or self.root:TransformPoint(V(side * .38, .04, -.75))
        local phase = index * 2.399963
        emit.velocity = V(-velocity.x * .14 + .32 * math.sin(phase), .27 + .12 * math.cos(phase),
            -velocity.z * .14 + .32 * math.cos(phase))
        local alpha = math.floor(72 + 182 * amount)
        if rainbow then
            local color=prism_colors[index%#prism_colors+1]
            emit.startColor=U.Color32(color[1],color[2],color[3],alpha)
        else
            emit.startColor = index % 3 == 0 and U.Color32(144, 227, 255, alpha) or U.Color32(255, 215, 119, alpha)
        end
        emit.startLifetime = .33 + .21 * amount + .026 * (index % 4)
        emit.startSize = (.10 + .14 * amount) * (.72 + .18 * (index % 5))
        self.dust:Emit(emit, 1)
    end
end

function Flight:update(actor, equipped, allowed, now, rainbow)
    if self.destroyed or not equipped or not allowed or not Lifetime.alive(self.root)
        or not actor or not actor.isLocal or not actor:CanMove() then
        self:suspend()
        return false
    end
    local motion = self.motion
    if motion and (motion.actor ~= actor or motion.releasing) and not self:suspend() then return false end
    if not self.motion and not self:equip(actor) then return false end
    motion = self.motion
    self:build_effects()
    local dt = clamp(now - (self.last_time or now), 0, .065)
    self.last_time = now
    local grounded, velocity = actor:IsGrounded(), actor.velocity
    if grounded or (motion.touched_down and velocity.y <= 0) then
        self:land(motion)
        if grounded then motion.touched_down = nil end
        self:pose(actor, velocity, true, now)
        set_visible(self.root, true)
        return true
    end
    motion.touched_down = nil

    if Rules.glide and velocity.y <= 0 then
        if not motion.applied.gravityScale and math.abs(actor.gravityScale - motion.base.gravityScale) < .005 then
            set_stat(motion, "gravityScale", motion.base.gravityScale * GLIDE_GRAVITY)
        end
        if motion.applied.gravityScale and math.abs(actor.gravityScale - motion.applied.gravityScale) < .005
            and velocity.y < -GLIDE_FALL_SPEED then
            velocity = V(velocity.x, -GLIDE_FALL_SPEED, velocity.z)
            actor.velocity = velocity
        end
    else
        restore_stat(motion, "gravityScale")
    end

    self:pose(actor, velocity, false, now)
    set_visible(self.root, true)
    local speed = math.sqrt(velocity.x ^ 2 + velocity.z ^ 2 + (.42 * velocity.y) ^ 2)
    if speed > .12 then
        self:trail(velocity, math.min(1, speed / math.max(5, motion.applied.speed * 1.15)), dt, rainbow)
    else
        self:quiet()
    end
    return true
end

function Flight:destroy()
    self.destroyed = true
    self:suspend()
    destroy(self.effects)
    destroy(self.clip)
    destroy(self.material)
    destroy(self.texture)
    self.effects, self.clip, self.material, self.texture, self.dust, self.audio = nil, nil, nil, nil, nil, nil
end

return Flight
