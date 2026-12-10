local Registry = require("config.world_registry")
local Lifetime = require("runtime.lifetime")
local U, Actors, Camera = CS.UnityEngine, CS.DouyinActorService, CS.DouyinCameraService

local Audio = {}
Audio.__index = Audio

local rules = Registry.SKILL_AUDIO
local dash = "sfx_skill_dash_cast"
local cloud_bounce = "sfx_skill_cloud_bounce"
local magnet_wave = "sfx_skill_magnet_wave"
local magnet_collect = "sfx_skill_magnet_collect"
local radar_ping = "sfx_skill_radar_ping"
local bubble_pop = "sfx_skill_bubble_pop"
local levelup = "sfx_skill_levelup"
local cooldown_deny = "sfx_skill_cooldown_deny"

local function within(a, b, radius)
    if not a or not b then return false end
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x*x + y*y + z*z <= radius * radius
end

function Audio.new(root, resolve_clip, read_bgm, read_gain, is_quiet)
    return setmetatable({
        root = root, resolve_clip = resolve_clip, read_bgm = read_bgm, read_gain = read_gain,
        is_quiet = is_quiet or Camera.IsPhotographMode,
        voices = {}, bounce_at = {}, next_pickup = 0, deny_at = 0, seed = 1237,
    }, Audio)
end

local function release(voice)
    if Lifetime.alive(voice.source) then
        voice.source:Stop()
        voice.source.clip = nil
    end
    voice.ends_at, voice.entity, voice.position, voice.distance = nil, nil, nil, nil
end

function Audio:reap(now)
    local listener = Actors.GetLocalActor()
    local quiet = self.is_quiet()
    for _, voice in ipairs(self.voices) do
        if voice.ends_at and (now >= voice.ends_at
            or (voice.entity and not Lifetime.alive(voice.entity))
            or (quiet and voice.ui)
            or (voice.position and (not listener or not within(voice.position, listener.position, voice.distance)))) then
            release(voice)
        end
    end
end

function Audio:levels(now)
    -- Bound the total requested gain before starting a voice, even when full-scale cues coincide.
    local sum = 0
    for _, voice in ipairs(self.voices) do
        if voice.ends_at then
            voice.gain = voice.volume
            if voice.fade then
                voice.gain = voice.gain * math.max(0, math.min(1, (voice.ends_at - now) / voice.fade))
            end
            sum = sum + voice.gain
        end
    end
    local scale = sum > .95 and .95 / sum or 1
    for _, voice in ipairs(self.voices) do
        if voice.ends_at then
            local value = voice.gain * scale
            if voice.applied ~= value then
                voice.source.volume, voice.applied = value, value
            end
        end
    end
end

function Audio:idle_voice()
    for _, voice in ipairs(self.voices) do
        if not voice.ends_at then return voice end
    end
    if #self.voices >= 10 then return end
    local node = U.GameObject("SkillAudioEmitter")
    node.transform:SetParent(self.root.transform, false)
    local source = node:AddComponent(typeof(U.AudioSource))
    source.playOnAwake, source.loop = false, false
    source.rolloffMode, source.minDistance, source.dopplerLevel = U.AudioRolloffMode.Linear, 1.5, 0
    local voice = { node = node, source = source }
    self.voices[#self.voices + 1] = voice
    return voice
end

function Audio:resolve(slot, rule)
    local clip = self.resolve_clip(slot)
    if clip then return clip, slot end
    for _, candidate in ipairs(rule.fallback) do
        clip = self.resolve_clip(candidate)
        if clip then return clip, candidate end
    end
    return self.resolve_clip("emergency")
end

function Audio:play(slot, position, volume, pitch, entity)
    local rule = rules[slot]
    local clip, resolved = self:resolve(slot, rule)
    volume = volume * (self.read_gain and self.read_gain(slot) or 1)
    if not clip or volume <= 0 then return false end

    if not pitch and rule.pitch_range then
        self.seed = (self.seed * 1664525 + 1013904223) % 4294967296
        local low, high = table.unpack(rule.pitch_range)
        pitch = low + (high - low) * self.seed / 4294967296
    end
    pitch = pitch or (resolved == dash and rule.dash_cast_pitch) or rule.pitch or 1
    local duration = clip.length / pitch
    if duration <= 0 then return false end
    local now = U.Time.realtimeSinceStartup
    self:reap(now)
    local voice = self:idle_voice()
    if not voice then return false end

    local source = voice.source
    source.clip, source.pitch = clip, pitch
    source.spatialBlend = position and 1 or 0
    source.priority = position and 140 or 96
    if position then
        voice.node.transform.position = position
        source.maxDistance = rule.distance
    end
    voice.position, voice.distance, voice.entity = position, rule.distance, entity
    voice.volume, voice.ui, voice.fade = volume, not position, rule.tail_fade
    voice.ends_at = now + math.min(duration, rule.voice_seconds or duration)
    self:levels(now)
    source:Play()
    return true
end

function Audio:start_duck(now, rule)
    local source = self.read_bgm and self.read_bgm()
    if not Lifetime.alive(source) then return end
    local duck = self.duck
    if duck and duck.source == source and math.abs(source.volume - duck.applied) < .0001 then
        duck.from, duck.began, duck.hold_until = source.volume, now, now + rule.duck_seconds
        return
    end
    if duck then self:stop_duck() end
    self.duck = {
        source = source, initial = source.volume, from = source.volume, applied = source.volume,
        began = now, hold_until = now + rule.duck_seconds, rule = rule,
    }
end

function Audio:stop_duck()
    local duck = self.duck
    if duck and Lifetime.alive(duck.source) and math.abs(duck.source.volume - duck.applied) < .0001 then
        duck.source.volume = duck.initial
    end
    self.duck = nil
end

function Audio:update_duck(now)
    local duck = self.duck
    if not duck then return end
    if not Lifetime.alive(duck.source) or math.abs(duck.source.volume - duck.applied) >= .0001 then
        self.duck = nil
        return
    end
    local rule = duck.rule
    local low = duck.initial * rule.duck_gain
    if now < duck.hold_until then
        local attack = math.min(1, (now - duck.began) / rule.duck_attack)
        duck.applied = duck.from + (low - duck.from) * attack
    else
        local recovery = (now - duck.hold_until) / rule.duck_release
        if recovery >= 1 then self:stop_duck(); return end
        duck.applied = low + (duck.initial - low) * recovery
    end
    duck.source.volume = duck.applied
end

function Audio:emit(slot, actor, position, event)
    if not actor then return false end
    local now = U.Time.realtimeSinceStartup
    event = event or {}
    if slot == "bubble_friend" then
        if self.is_quiet() or not (actor.isLocal or (event.other and event.other.isLocal)) then
            return false
        end
        local cue = Registry.skill_bubble_friend_audio
        return self:play(cue.slot, nil, cue.volume, cue.pitch)
    end

    local rule = rules[slot]
    if not rule then return false end
    local listener = Actors.GetLocalActor()
    local spatial = rule.distance and not (rule.self_2d and actor.isLocal)
    local origin = position or actor.position
    if spatial then
        if not listener or not within(origin, listener.position, rule.distance) then return false end
    elseif not actor.isLocal or self.is_quiet() then
        return false
    end

    if slot == magnet_wave and actor.isLocal then
        if event.wave ~= nil and self.wave and self.wave.key == event.wave then return false end
        self.wave = { key = event.wave, queued = 0, played = 0 }
        self.radar_at = nil
    elseif slot == magnet_collect or slot == radar_ping then
        local wave = self.wave
        if not wave or (event.wave ~= nil and wave.key ~= event.wave) then return false end
        if slot == magnet_collect then
            if wave.queued >= rule.max_cues then return false end
            wave.queued = wave.queued + 1
        else
            if wave.radar or not within(origin, event.target, rule.target_radius) then return false end
            wave.radar, self.radar_at = true, now + rule.delay
        end
        return true
    elseif slot == cloud_bounce then
        local key = actor.actorID or actor
        if now < (self.bounce_at[key] or 0) then return false end
        self.bounce_at[key] = now + rule.cooldown
    elseif slot == cooldown_deny then
        if now < self.deny_at then return false end
        self.deny_at = now + rule.cooldown
    end

    local volume = spatial and rule.nearby_volume or rule.volume
    if slot == bubble_pop and event.level == 2 then volume = rule.rainbow_volume end
    local started = self:play(slot, spatial and origin or nil, volume, nil, event.entity)
    if started and slot == levelup then self:start_duck(U.Time.realtimeSinceStartup, rule) end
    return started
end

function Audio:tick()
    local now = U.Time.realtimeSinceStartup
    self:reap(now)
    for key, until_at in pairs(self.bounce_at) do
        if now >= until_at then self.bounce_at[key] = nil end
    end

    if self.is_quiet() then
        self.wave, self.radar_at = nil, nil
        self:stop_duck()
    else
        local wave = self.wave
        if wave and wave.played < wave.queued and now >= self.next_pickup then
            local rule = rules[magnet_collect]
            local pitch = math.min(rule.pitch_cap, rule.pitch + wave.played * rule.pitch_step)
            wave.played = wave.played + 1
            -- Schedule from actual playback, so a slow frame never drains the queue in a burst.
            self:play(magnet_collect, nil, rule.volume, pitch)
            self.next_pickup = U.Time.realtimeSinceStartup + rule.spacing
        end
        if self.radar_at and now >= self.radar_at then
            self.radar_at = nil
            self:play(radar_ping, nil, rules[radar_ping].volume)
        end
        self:update_duck(now)
    end
    self:levels(now)
end

function Audio:remove_entity(entity)
    if not entity then return end
    for _, voice in ipairs(self.voices) do
        if voice.ends_at and voice.entity == entity then release(voice) end
    end
    self:levels(U.Time.realtimeSinceStartup)
end

function Audio:clear()
    self.wave, self.radar_at, self.next_pickup, self.deny_at = nil, nil, 0, 0
    self.bounce_at = {}
    for _, voice in ipairs(self.voices) do
        if voice.ends_at then release(voice) end
    end
    self:stop_duck()
end

function Audio:destroy()
    self:clear()
    for _, voice in ipairs(self.voices) do
        if Lifetime.alive(voice.node) then U.Object.Destroy(voice.node) end
    end
    self.voices = {}
end

return Audio
