---@displayName 星光魔法栏
---@start
---@var DashCastClip:UnityEngine.AudioClip=nil
---@name 星尘冲刺音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var CloudSpawnClip:UnityEngine.AudioClip=nil
---@name 召唤棉花云音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var MagnetWaveClip:UnityEngine.AudioClip=nil
---@name 星光磁吸波音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var BubbleCastClip:UnityEngine.AudioClip=nil
---@name 吹出星泡泡音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var DashAirClip:UnityEngine.AudioClip=nil
---@name 空中二段冲刺音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var CloudBounceClip:UnityEngine.AudioClip=nil
---@name 云跳垫弹跳音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var MagnetCollectClip:UnityEngine.AudioClip=nil
---@name 磁吸拾取音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var RadarPingClip:UnityEngine.AudioClip=nil
---@name 寻宝雷达音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var BubblePopClip:UnityEngine.AudioClip=nil
---@name 星泡泡爆裂音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var SkillUpgradeClip:UnityEngine.AudioClip=nil
---@name 技能升级庆祝音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var CooldownTapClip:UnityEngine.AudioClip=nil
---@name 冷却点击提示音效
---@refFrom asset
---@assetCategory Music
---@dataType Audio
---@playbackMode one-shot
---@var SkillUpgradeVolume:number=1
---@name 技能升级音量倍率
---@var CooldownTapVolume:number=1
---@name 冷却提示音量倍率
---@var SkillMusicRoot:UnityEngine.GameObject=nil
---@name 背景音乐节点（可选）
---@refFrom scene
---@end

local Skills = require("modules.player_skills")
local Lifetime = require("runtime.lifetime")
local Audio = require("runtime.skill_audio")
local PCM = require("runtime.player_skill_pcm")
local log = require("official.core.logger").create("player-skills")
local U, Actors, Camera = CS.UnityEngine, CS.DouyinActorService, CS.DouyinCameraService

local bar, mixer, skill_canvas, workshop, controller, current_actor, departing, paused, disabled
local cached, requested = {}, {}
local editor_clips = {
    sfx_skill_dash_cast = function() return DashCastClip end,
    sfx_skill_cloud_spawn = function() return CloudSpawnClip end,
    sfx_skill_magnet_wave = function() return MagnetWaveClip end,
    sfx_skill_bubble_cast = function() return BubbleCastClip end,
    sfx_skill_dash_air = function() return DashAirClip end,
    sfx_skill_cloud_bounce = function() return CloudBounceClip end,
    sfx_skill_magnet_collect = function() return MagnetCollectClip end,
    sfx_skill_radar_ping = function() return RadarPingClip end,
    sfx_skill_bubble_pop = function() return BubblePopClip end,
    sfx_skill_levelup = function() return SkillUpgradeClip end,
    sfx_skill_cooldown_deny = function() return CooldownTapClip end,
}
local preload_order = { "sfx_skill_levelup", "sfx_skill_cooldown_deny" }
for slot in pairs(editor_clips) do
    if slot ~= preload_order[1] and slot ~= preload_order[2] then
        preload_order[#preload_order + 1] = slot
    end
end
local preload_index, preload_at = 1, 0

local function local_clip(slot)
    local pcm = PCM[slot]
    if not pcm and slot ~= "emergency" then return end
    local frames, rate = pcm and pcm.frames or 2520, pcm and pcm.rate or 14000
    local samples = CS.System.Array.CreateInstance(typeof(CS.System.Single), frames)
    if pcm then
        local bytes = CS.System.Convert.FromBase64String(table.concat(pcm.data))
        assert(#bytes == frames * 2, "Invalid skill audio sample count")
        for i = 0, frames - 1 do samples[i] = string.unpack("<i2", bytes, 2 * i + 1) / 32768 end
    else
        -- Maintain audible feedback even in a package with an empty art library.
        for i = 0, frames - 1 do
            local t = i / rate
            local envelope = math.min(1, i / 60, (frames - i - 1) / 160) * math.exp(-21 * t)
            samples[i] = .44 * math.sin(2 * math.pi * (640 * t + 310 * t * t)) * envelope
        end
    end
    local clip = Lifetime.keep(U.AudioClip.Create(pcm and pcm.name or "Skill feedback", frames, 1, rate, false))
    assert(clip:SetData(samples, 0), "Could not load skill audio " .. slot)
    return clip
end

local function editor_clip(slot)
    local get = editor_clips[slot]
    local clip = get and get()
    if not Lifetime.alive(clip) then return end
    local states = U.AudioDataLoadState
    if clip.loadState == states.Unloaded and not requested[clip] then
        requested[clip] = true
        clip:LoadAudioData()
    end
    if clip.loadState == states.Loaded then return clip end
end

local function resolve_clip(slot)
    local ok, clip = pcall(editor_clip, slot)
    if ok and clip then return clip end
    if not ok then log:warnOnce("skill-binding-" .. slot, tostring(clip)) end
    if cached[slot] == nil then
        ok, clip = pcall(local_clip, slot)
        if not ok then log:warnOnce("skill-clip-" .. slot, tostring(clip)) end
        cached[slot] = ok and clip or false
    end
    if cached[slot] then return cached[slot] end
end

local function bgm_source()
    if Lifetime.alive(SkillMusicRoot) then
        return SkillMusicRoot:GetComponent(typeof(U.AudioSource))
    end
end

local function volume_gain(slot)
    local value
    if slot == "sfx_skill_levelup" then value = SkillUpgradeVolume end
    if slot == "sfx_skill_cooldown_deny" then value = CooldownTapVolume end
    return math.max(0, math.min(1, value or 1))
end

local function is_quiet()
    -- Ride photo modes disable screen canvases without switching the native camera mode.
    return Camera.IsPhotographMode() or (Lifetime.alive(skill_canvas) and not skill_canvas.enabled)
end

local function checked(ok, result)
    if not ok then
        log:warnOnce("skill-audio", tostring(result))
        return false
    end
    return result
end

-- Invoke these from successful gameplay events, including each client's existing room event handlers.
function OnPlayerSkillAudio(slot, actor, position, event)
    if not mixer or paused or disabled or departing then return false end
    return checked(pcall(mixer.emit, mixer, slot, actor, position, event))
end

function OnPlayerSkillEntityRemoved(entity)
    if mixer then checked(pcall(mixer.remove_entity, mixer, entity)) end
end

local function stop_sounds()
    if mixer then checked(pcall(mixer.clear, mixer)) end
end

local function read_state(actor)
    if not Lifetime.alive(workshop) then
        workshop = U.GameObject.Find("星潮萌岛五岛白盒")
        controller = nil
    end
    if workshop and not controller then
        local binding = workshop:GetDouyinScript("lantern_workshop.lua")
        controller = binding and binding.script
    end
    if controller and controller.GetPlayerSkillState then
        local activity, badges = controller.GetPlayerSkillState(actor)
        -- Replacing a fallback profile with a loaded save is not a skill upgrade.
        local profile = controller.GetExpansionProfile and controller.GetExpansionProfile(actor)
        return activity, badges, profile
    end
end

local function update()
    local actor = Actors.GetLocalActor()
    if actor ~= departing then departing = nil end
    if departing then actor = nil end
    if current_actor ~= actor then
        stop_sounds()
        current_actor = actor
    end
    bar:refresh(actor, U.Time.realtimeSinceStartup)
end

function Start()
    mixer = Audio.new(self.gameObject, resolve_clip, bgm_source, volume_gain, is_quiet)
    bar = Skills.new(read_state, OnPlayerSkillAudio)
    skill_canvas = bar.hud.root:GetComponent(typeof(U.Canvas))
end

function LateUpdate()
    if not bar or disabled or paused then return end
    local ok, reason = pcall(update)
    if not ok then
        bar:hide()
        log:warnOnce("skill-hud", tostring(reason))
    end
    checked(pcall(mixer.tick, mixer))
    -- Embedded WAVs are built incrementally so the first batch can reuse the cached pickup clip.
    local now = U.Time.realtimeSinceStartup
    local next_clip = preload_order[preload_index]
    if next_clip and now >= preload_at then
        resolve_clip(next_clip)
        preload_at, preload_index = now + .09, preload_index + 1
    end
end

function OnSkillControlChanged(actor)
    if actor and actor.isLocal then LateUpdate() end
end

function RestorePlayerControl(actor)
    OnSkillControlChanged(actor)
end

function OnActorDespawned(actor)
    if actor and actor.isLocal then
        departing = actor
        if bar then bar:detach() end
        stop_sounds()
    end
end

function OnActorRespawn(actor)
    if actor and actor.isLocal then
        departing = nil
        if bar then bar:detach() end
        stop_sounds()
    end
end

function OnApplicationPause(value)
    paused = value
    if paused then
        if bar then bar:hide() end
        stop_sounds()
    end
end

function OnEnable() disabled = false end

function OnDisable()
    disabled = true
    if bar then bar:hide() end
    stop_sounds()
end

function OnDestroy()
    OnDisable()
    if mixer then checked(pcall(mixer.destroy, mixer)) end
    Lifetime.dispose()
    bar, mixer, skill_canvas, workshop, controller, current_actor, departing = nil, nil, nil, nil, nil, nil, nil
end
