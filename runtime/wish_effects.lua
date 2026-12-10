local registry = require("config.world_registry")
local Assets = require("runtime.altar_assets")
local Room = require("modules.wish_room")
local Lettering = require("runtime.wish_lettering")
local Lanterns = require("runtime.wish_lanterns")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local V = U.Vector3
local GOLD = U.Color(1, 240 / 255, 168 / 255, 1)
local TEAL = U.Color(56 / 255, 212 / 255, 198 / 255, 1)
local CYAN = U.Color(0.70, 0.93, 0.89, 1)
local PALE = U.Color(1, 194 / 255, 51 / 255, 1)
local STATION = registry.anchors.wish_launch.position
local TAU = 2 * math.pi
local Effects = {}
Effects.__index = Effects

local function clip(name, duration, sample)
    local rate = 8000
    local size = math.floor(rate * duration)
    local values = CS.System.Array.CreateInstance(typeof(CS.System.Single), size)
    for i = 0, size - 1 do values[i] = sample(i / rate, duration) end
    local result = Lifetime.keep(U.AudioClip.Create(name, size, 1, rate, false))
    assert(result:SetData(values, 0), "social audio upload failed")
    return result
end

local function ring(t, hz, decay)
    return math.sin(t * TAU * hz) * math.exp(-t * decay)
end

local function sounding(name, root, loop, volume)
    local source = Assets.group(root, name):AddComponent(typeof(U.AudioSource))
    source.playOnAwake, source.loop = false, loop
    source.spatialBlend, source.volume = 0, volume
    return source
end

local function color32(color)
    return U.Color32(math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255), 242)
end

local function particles_material(assets)
    local size, pixels = 24, {}
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local dx, dy = (x + 0.5) / size * 2 - 1, (y + 0.5) / size * 2 - 1
            local distance = math.sqrt(dx^2 + dy^2)
            local alpha = math.floor(255 * math.max(0, 1 - distance)^1.55)
            pixels[#pixels + 1] = string.char(255, 255, 255, alpha)
        end
    end
    local texture = Lifetime.keep(U.Texture2D(size, size, U.TextureFormat.RGBA32, false))
    texture.name, texture.wrapMode = "star_tide_spark_glow", U.TextureWrapMode.Clamp
    texture:LoadRawTextureData(table.concat(pixels))
    texture:Apply(false, true)
    local material = Lifetime.keep(U.Material(assets.shader))
    material.mainTexture = texture
    return material
end

function Effects:emit(origin, count, color, speed, size)
    local params = U.ParticleSystem.EmitParams()
    params.position = origin
    params.startColor = color32(color)
    for i = 1, count do
        local dy = 1 - (i - 0.5) * 2 / count
        local angle, radial = i * 2.39996323, math.sqrt(1 - dy * dy)
        local impulse = speed * (0.65 + (i % 7) * 0.059)
        params.velocity = V(math.cos(angle) * radial * impulse, dy * impulse, math.sin(angle) * radial * impulse)
        params.startLifetime, params.startSize = 0.9 + (i % 8) * 0.12, size * (0.6 + (i % 4) * 0.15)
        self.sparks:Emit(params, 1)
    end
end

function Effects:label(parent, name, size, text)
    return self.lettering:new_label(parent, name, size, text)
end

function Effects:build_spots()
    local raised = { [2] = "wish_terrace_walk", [4] = "observatory_altar_steps" }
    for i, spot in ipairs(registry.photo_spots) do
        local pos = registry.anchors[spot.id].position
        local floor = pos.y
        if raised[i] then
            local platform = U.GameObject.Find(raised[i])
            local renderer = platform and platform:GetComponent(typeof(U.Renderer))
            if renderer then floor = math.max(floor, renderer.bounds.max.y) end
        end
        local root = Assets.group(self.root, spot.id .. "_golden_frame", V(pos.x, floor + 0.075, pos.z))
        local halo = self.assets:circle(root, "photo_halo", i == 4 and 1.9 or 1.05, 0.065, i == 4 and TEAL or GOLD)
        local second
        if i == 3 then
            for _, x in ipairs({ -0.67, 0.67 }) do
                local pair = Assets.group(root, "pair_position", V(x, 0.007, 0))
                self.assets:circle(pair, "pair_halo", 0.38, 0.035, PALE)
            end
            local lamp = Assets.group(root, "moon_soft_light", V(0, 2.65, 0.72)):AddComponent(typeof(U.Light))
            lamp.type, lamp.color, lamp.range, lamp.intensity = U.LightType.Point, PALE, 6, 1.35
            lamp.shadows = U.LightShadows.None
        elseif i == 4 then
            local disc = Assets.group(root, "spinning_star_disc", V(0, 0.025, 0))
            self.assets:circle(disc, "inner_orbit", 1.35, 0.036, GOLD)
            local shape = self.assets:line(disc, "star_chords", 0.047, GOLD, TEAL)
            local points = {}
            for step = 0, 8 do
                local angle = step * 3 * TAU / 8
                points[#points + 1] = V(1.28 * math.cos(angle), 0, 1.28 * math.sin(angle))
            end
            Assets.points(shape, points)
            second = disc
        else
            self.assets:circle(root, "reflected_halo", 0.81, 0.032, i == 1 and TEAL or PALE)
        end
        self.spots[i] = { object = root, halo = halo, disc = second }
    end
    self.title = self:label(self.root, "stargazer_title", 0.42, "星潮共赏")
    self.title:SetActive(false)
end

function Effects:build_column()
    local root = Assets.group(self.root, "shared_wish_progress", V(30.5, 0, 9))
    self.assets:lathe(root, "pedestal", {
        { .41, 0 }, { .39, .33 }, { .30, .47 }, { .18, .60 }, { .08, .68 }, { .01, .61 },
    }, "frost", 24)
    self.assets:lathe(root, "light_tower", {
        { 2.78, 0 }, { 2.72, .13 }, { 2.59, .19 }, { 2.37, .165 },
        { 1.45, .14 }, { .38, .22 }, { .26, 0 },
    }, "wood", 20)
    for i = 1, 10 do
        local y = 0.46 + (i - 1) * 0.22
        self.column[i] = self.assets:lathe(root, "light_" .. i, {
            { y + .075, .19 }, { y + .066, .25 }, { y + .035, .34 },
            { y - .027, .35 }, { y - .065, .28 }, { y - .074, .19 },
        }, "bronze", 16)
    end
    self.column_label, self.column_text = self:label(root, "shared_count_readout", 0.36, "百灯齐明")
    self.column_label.transform.localPosition = V(0, 3.10, 0)
end

function Effects.new(parent, glyph_texture)
    local self = setmetatable({ assets = Assets.new(), spots = {}, pool = {}, column = {} }, Effects)
    self.root = Lifetime.keep(Assets.group(parent, "star_tide_social_world"))
    self.root.transform.position, self.root.transform.rotation = V.zero, U.Quaternion.identity
    self.lettering = Lettering.new(glyph_texture)
    self.lanterns = Lanterns.new(self.root, self.assets)
    local emitter = Assets.group(self.root, "wish_fireworks_particles")
    self.sparks = emitter:AddComponent(typeof(U.ParticleSystem))
    local main = self.sparks.main
    main.playOnAwake, main.maxParticles = false, 390
    main.simulationSpace, main.gravityModifierMultiplier = U.ParticleSystemSimulationSpace.World, 0.27
    local emission = self.sparks.emission
    emission.enabled = false
    emitter:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = particles_material(self.assets)
    self:build_spots()
    self:build_column()
    self.fx = sounding("wish_release_and_fireworks", self.root, false, 0.46)
    self.bgm = sounding("market_ambient_bgm", self.root, true, 0.14)
    return self
end

function Effects:prepare_audio()
    if self.release_clip then return end
    self.release_clip = clip("wish_two_tone", 0.9, function(t, duration)
        return math.min(1, t * 75) * (1 - t / duration) *
            (0.36 * ring(t, 659.25, 5.8) + 0.20 * ring(math.max(0, t - 0.13), 987.77, 6.0))
    end)
    self.rain_clip = clip("distant_firework_chime", 1.15, function(t, duration)
        return (1 - t / duration) * math.min(1, t * 95) *
            (0.35 * ring(t, 70 - t * 22, 10) + 0.18 * ring(t, 1037.2, 5.6) +
                0.09 * ring(t, 1320.4, 7.4))
    end)
    self.craft_clip = clip("craft_glaze_chime", 0.52, function(t, duration)
        return math.min(1, t * 125) * (1 - t / duration) *
            (0.29 * ring(t, 523.25, 8.8) + 0.19 * ring(t, 784, 5.8) + 0.11 * ring(t, 1046.5, 13.5))
    end)
    self.bgm.clip = clip("cloud_market_ambient", 12, function(t, duration)
        local air = (0.021 * math.sin(TAU * 98 * t) + 0.019 * math.sin(TAU * 147 * t)) *
            (0.65 - 0.35 * math.cos(t * TAU / duration))
        local notes = { 293.66, 440.0, 392.0, 587.33, 493.88, 392.0 }
        local section = math.floor(t / 2)
        local local_t = t - section * 2
        local note = notes[section + 1]
        local pluck = math.min(local_t * 34, 1) * math.min((2 - local_t) * 3, 1)
        return air + pluck * (0.078 * ring(local_t, note, 3.0) + 0.025 * ring(local_t, note * 2, 5.9))
    end)
    if self.bgm.clip then self.bgm:Play() end
end

function Effects:craft_feedback()
    if self.craft_clip then self.fx:PlayOneShot(self.craft_clip, 0.57) end
end

local function hand(actor)
    if actor then
        local left = actor:GetBonePosition(U.HumanBodyBones.LeftHand)
        local right = actor:GetBonePosition(U.HumanBodyBones.RightHand)
        if left and right and (left.sqrMagnitude + right.sqrMagnitude) > 0.1 then
            return (left + right) * 0.5 + V(0, 0.18, 0)
        end
        return actor.position + V(0, 1.14, 0) + actor.gameObject.transform.forward * 0.57
    end
    return V(STATION.x, STATION.y + 1.45, STATION.z)
end

local function lane(entry, age)
    local phase = age * 0.11 + entry[1] * 2.39996323
    return V(34 * math.cos(phase), 10 + (entry[1] % 5) * 1.12 + math.sin(phase * 2) * 1.35,
        9 + 36 * math.sin(phase))
end

function Effects:lantern(row)
    local index = (row[1] - 1) % Room.pool_size + 1
    local entry = self.pool[index]
    if not entry then
        local root = Assets.group(self.root, "wish_pool_" .. index)
        local model = self.lanterns:create(root)
        local object, label = self:label(root, "wish_nickname_and_phrase", 0.27)
        object.transform.localPosition = V(0, 1.42, 0)
        entry = { root = root, model = model, label = label, plaque = object }
        self.pool[index] = entry
    end
    if entry.id ~= row[1] then
        entry.id = row[1]
        entry.label:update(row[5] .. "\n" .. registry.wishes[row[4]])
        self.lanterns:set(entry.model, row[3])
    end
    return entry
end

function Effects:update_pool(room, now, initial, actor_for, play_pose)
    local camera = U.Camera.main
    local camera_position = camera and camera.transform.position
    local labels, occupied = {}, {}
    for _, row in ipairs(room.lanterns) do
        local entry = self:lantern(row)
        occupied[entry] = true
        if not entry.root.activeSelf then entry.root:SetActive(true) end
        local age = math.max(0, now - row[2])
        if row[1] > (self.last_count or 0) and not initial and age < 2.3 then
            local actor = actor_for(row[6])
            if actor then play_pose(actor, "release") end
            entry.launch_from = hand(actor)
            self:emit(entry.launch_from, 16, row[3] == 2 and TEAL or GOLD, 2.1, 0.08)
            if self.release_clip then self.fx:PlayOneShot(self.release_clip, 0.65) end
        end
        local position
        if age < 1.25 then
            position = hand(actor_for(row[6]))
            entry.launch_from = position
        else
            local mix = math.min(1, (age - 1.25) / 6.5)
            mix = mix * mix * (3 - 2 * mix)
            local start = entry.launch_from or V(STATION.x, 1.77, STATION.z)
            position = V.Lerp(start + V(0, math.min(1.5, age - 1.25), 0), lane(row, age), mix)
            if mix == 1 then entry.launch_from = nil end
        end
        entry.root.transform.position = position
        entry.model.root.transform.localEulerAngles = V(0, (age * 31 + row[1] * 28) % 360, 0)
        if camera_position then
            local distance = (position - camera_position).sqrMagnitude
            if distance < 29^2 then labels[#labels + 1] = { entry, distance } end
        end
    end
    self.last_count = room.count
    table.sort(labels, function(a, b) return a[2] < b[2] end)
    local shown = {}
    for i = 1, math.min(8, #labels) do
        local entry = labels[i][1]
        entry.plaque.transform.rotation = camera.transform.rotation
        shown[entry] = true
    end
    for _, entry in pairs(self.pool) do
        if not occupied[entry] and entry.root.activeSelf then entry.root:SetActive(false) end
        local visible = shown[entry] == true
        if entry.plaque.activeSelf ~= visible then entry.plaque:SetActive(visible) end
    end
end

function Effects:update_rain(room, rain, room_now)
    local level = rain > 0 and 10 or room.count % 10
    if self.count ~= room.count or self.level ~= level then
        self.count, self.level = room.count, level
        for i, item in ipairs(self.column) do
            item:GetComponent(typeof(U.Renderer)).sharedMaterial =
                self.assets.palette[i <= level and (i % 2 == 0 and "gold" or "teal") or "bronze"]
        end
        self.column_text:update(("百灯齐明  %d/10"):format(level))
    end
    if rain <= 0 then self.pulse = nil; return end
    local elapsed = room_now - room.wave_at
    local pulse = math.floor(elapsed / 1.25)
    local wave = math.floor(room.count / 10)
    if pulse == self.pulse and wave == self.wave then return end
    self.wave, self.pulse = wave, pulse
    for i = 1, 3 do
        local angle = (pulse * 0.52 + i * TAU / 3)
        self:emit(V(math.cos(angle) * 34, 16 + (pulse + i) % 5 * 2.5, 13 + math.sin(angle) * 39),
            29, i == 2 and TEAL or GOLD, 5.4, 0.21)
    end
    if self.rain_clip then self.fx:PlayOneShot(self.rain_clip, 0.48) end
end

function Effects:hide_room()
    for _, entry in pairs(self.pool) do
        entry.root:SetActive(false)
    end
    self.sparks:Clear()
    self.fx:Stop()
    self:update_rain({ count = 0 }, 0, 0)
end

function Effects:photo(index, actor, clock)
    if not index or not actor then return end
    local color = ({ GOLD, CYAN, PALE, TEAL })[index]
    local origin = actor.position
    self:emit(origin + V(0, index == 3 and 1.2 or 0.34, 0), index == 4 and 28 or 19, color,
        index == 3 and 0.65 or 1.1, 0.065)
    if index == 4 then self.title_until = clock + 5 end
end

function Effects:hold_photo_lantern(actor, now)
    if not self.hand_lantern then
        self.hand_lantern = self.assets:lantern(self.root)
        self.hand_lantern.name = "bridge_portrait_lantern"
        self.hand_lantern.transform.localScale = V.one * 0.49
    end
    self.hand_lantern:SetActive(true)
    self.hand_until, self.hand_actor = now + 1.95, actor
end

function Effects:update_spots(clock, actor, west_solved)
    if self.spots[3].object.activeSelf ~= west_solved then self.spots[3].object:SetActive(west_solved) end
    self.spots[4].disc.transform.localEulerAngles = V(0, (clock * 30) % 360, 0)
    local camera = U.Camera.main
    if camera then self.column_label.transform.rotation = camera.transform.rotation end
    local show = actor ~= nil and self.title_until ~= nil and clock < self.title_until
    if self.title.activeSelf ~= show then self.title:SetActive(show) end
    if show then
        self.title.transform.position = actor.position + V(0, 2.18 + 0.09 * math.sin(clock * 2.1), 0)
        if camera then self.title.transform.rotation = camera.transform.rotation end
    end
    if self.hand_lantern and self.hand_lantern.activeSelf then
        if not actor or self.hand_actor ~= actor or clock >= self.hand_until or not actor:IsGrounded() then
            self.hand_lantern:SetActive(false)
        else
            self.hand_lantern.transform.position = actor:GetBonePosition(U.HumanBodyBones.RightHand) + V(0, -0.18, 0)
        end
    end
end

return Effects
