package.path = "./?.lua;" .. package.path

local now, quiet, played, calls = 0, false, {}, {}
local me = { isLocal = true, position = { x = 0, y = 0, z = 0 } }
local friend = { isLocal = false, position = { x = 2, y = 0, z = 0 } }
local function object()
    local go = { transform = { SetParent = function() end } }
    function go:AddComponent()
        local source = {}
        function source:Play()
            self.isPlaying = true
            played[#played + 1] = {
                time = now, clip = self.clip.name, pitch = self.pitch, distance = self.maxDistance,
                blend = self.spatialBlend, volume = self.volume, source = self,
            }
        end
        function source:Stop() self.stopped, self.isPlaying = true, false end
        calls[#calls + 1] = source
        return source
    end
    return go
end

typeof = function(class) return class end
CS = {
    UnityEngine = {
        GameObject = object, AudioSource = {}, AudioRolloffMode = { Linear = 1 },
        Time = setmetatable({}, { __index = function() return now end }),
        Object = { Destroy = function(go) go.destroyed = true end },
    },
    DouyinActorService = { GetLocalActor = function() return me end },
    DouyinCameraService = { IsPhotographMode = function() return quiet end },
}
package.loaded["runtime.lifetime"] = {
    alive = function(value) return value ~= nil and not value.destroyed end,
}

local Audio = require("runtime.skill_audio")
local function mix(clips, bgm, before_load)
    played, calls, now, quiet = {}, {}, 0, false
    return Audio.new(object(), function(name)
        if before_load then before_load(name) end
        if clips[name] then return { name = name, length = .50 } end
    end, function() return bgm end)
end

local dash = "sfx_skill_dash_cast"
local air = "sfx_skill_dash_air"
local wave = "sfx_skill_magnet_wave"
local collect = "sfx_skill_magnet_collect"
local ping = "sfx_skill_radar_ping"
local deny = "sfx_skill_cooldown_deny"
local bounce = "sfx_skill_cloud_bounce"
local pop = "sfx_skill_bubble_pop"
local evolve = "sfx_skill_levelup"

local output = mix({ [dash] = true })
assert(output:emit(air, me, me.position))
assert(played[1].clip == dash and played[1].pitch == 1.18)
assert(played[1].blend == 1 and played[1].distance == 18)
assert(not output:emit(dash, friend, { x = 24, y = 0, z = 0 }))
assert(#played == 1)
output = mix({ [air] = true })
assert(output:emit(air, me, me.position) and played[1].pitch == 1.12)

output = mix({ [wave] = true, stardust_pickup = true })
assert(output:emit(wave, me, me.position, { wave = "coins" }))
for i = 1, 20 do
    assert(output:emit(collect, me, nil, { wave = "coins" }) == (i <= 8))
end
assert(not output:emit(wave, me, me.position, { wave = "coins" }), "replayed cast may not reset the cap")
assert(not output:emit(collect, me, nil, { wave = "old" }), "a stale wave may not enqueue a cue")
assert(#played == 1, "collection should queue rather than play immediately")
output:tick()
assert(#played == 2 and played[2].blend == 0 and played[2].clip == "stardust_pickup")
now = .069
output:tick()
assert(#played == 2, "minimum gap")
now = .29
output:tick()
assert(#played == 3, "slow frames may not trigger catch-up audio")
output:tick()
assert(#played == 3, "more than one pickup in a frame")
for i = 1, 13 do now = now + .071; output:tick() end
assert(#played == 9, "exactly eight pickup cues for twenty acquisitions")
for i = 2, #played do
    assert(math.abs(played[i].pitch - math.min(1.35, .95 + .06 * (i - 2))) < .00001)
    if i > 2 then assert(played[i].time - played[i - 1].time >= .07) end
end
assert(#calls <= 4, "pickup tails should reuse independent voices")
assert(played[2].source ~= played[3].source or played[3].time - played[2].time >= .20)
local sum = 0
for _, source in ipairs(calls) do if source.isPlaying then sum = sum + source.volume end end
assert(sum <= .95 + .00001, "concurrent clip gain budget")

local cold = true
output = mix({ [wave] = true, [collect] = true }, nil, function(name)
    if name == collect and cold then
        now, cold = now + .09, false
    end
end)
assert(output:emit(wave, me, me.position))
assert(output:emit(collect, me) and output:emit(collect, me))
output:tick()
now = .14
output:tick()
assert(#played == 2, "time spent decoding a clip does not count toward the playback gap")
now = .161
output:tick()
assert(#played == 3)

output = mix({ [wave] = true, [ping] = true, [deny] = true })
assert(output:emit(wave, friend, friend.position))
assert(played[1].blend == 1 and played[1].distance == 15 and played[1].volume < .85)
assert(output:emit(wave, me, me.position, { wave = 1 }))
assert(played[2].blend == 0)
assert(not output:emit(ping, me, me.position, { target = { x = 36, y = 0, z = 0 }, wave = 1 }))
assert(output:emit(ping, me, me.position, { target = { x = 35, y = 0, z = 0 }, wave = 1 }))
now = .349
output:tick()
assert(#played == 2)
now = .350
output:tick()
assert(played[3].clip == ping and played[3].blend == 0)
assert(output:emit(deny, me))
assert(not output:emit(deny, me))
now = .701
assert(output:emit(deny, me))
quiet = true
output:tick()
assert(not output:emit(deny, me) and not output:emit("bubble_friend", friend, nil, { other = me }))
assert(not played[5].source.isPlaying)

output = mix({ [bounce] = true, [pop] = true, [ping] = true })
local cloud = object()
assert(output:emit(bounce, friend, friend.position, { entity = cloud }))
assert(played[1].distance == 22 and played[1].pitch >= .95 and played[1].pitch <= 1.08)
assert(not output:emit(bounce, friend, friend.position, { entity = cloud }))
assert(output:emit(bounce, me, me.position, { entity = cloud }), "different players have independent locks")
output:remove_entity(cloud)
assert(not played[1].source.isPlaying and not played[2].source.isPlaying)
assert(output:emit(pop, friend, friend.position, { level = 2 }))
assert(played[3].distance == 22 and played[3].volume == .95)
assert(output:emit("bubble_friend", friend, nil, { other = me }))
assert(played[4].pitch == 1.08 and played[4].blend == 0)

output = mix({ emergency = true })
assert(not output:emit(pop, friend, { x = 22.01, y = 0, z = 0 }))
assert(output:emit(pop, friend, { x = 21.99, y = 0, z = 0 }))
assert(played[1].clip == "emergency")

local bgm = { volume = .80 }
output = mix({ [evolve] = true }, bgm)
assert(output:emit(evolve, me))
now = .20
output:tick()
assert(math.abs(bgm.volume - .60) < .00001)
now = 1.60
output:tick()
assert(bgm.volume > .60 and bgm.volume < .80)
output:clear()
assert(bgm.volume == .80 and not played[1].source.isPlaying)
output:destroy()

print("Skill audio checks passed: mappings, world range, dense pickup timing, local cues and cleanup")
