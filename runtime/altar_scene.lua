local registry = require("config.world_registry")
local Assets = require("runtime.altar_assets")
local atlas = require("runtime.aurora_cubemap")
local Sky = require("runtime.sky_atlas")
local Lifetime = require("runtime.lifetime")
local Market = require("runtime.market_polish")

local U = CS.UnityEngine
local Environment = CS.DouyinEnvironmentService
local log = require("official.core.logger").create("star_tide_altar_scene")
local Scene = {}
Scene.__index = Scene

local CENTER = registry.anchors.altar.position
local GOLD = U.Color(1, 240 / 255, 168 / 255, 1)
local AQUA = U.Color(56 / 255, 212 / 255, 198 / 255, 1)
local SLOT_COLORS = { GOLD, AQUA, U.Color(0.62, 0.91, 0.92, 1) }
local SLOT_DISPLAYS = {
    { name = "sky_lantern_display", fallback = Assets.lantern },
    { name = "cloud_kite_display", fallback = Assets.kite },
    { name = "celadon_bell_display", fallback = Assets.bell },
}

local function at(x, y, z)
    return U.Vector3(x, y, z)
end

local function center_at(x, y, z)
    return at(CENTER.x + x, CENTER.y + y, CENTER.z + z)
end

local function tint(color, alpha)
    return U.Color(color.r, color.g, color.b, alpha)
end

function Scene:prepare_sky()
    if self.cubemap or self.sky_error then
        return
    end
    local ok, err = pcall(function()
        self.sky_build = self.sky_build or Sky.new(atlas, "star_tide_aurora")
        self.cubemap = self.sky_build:step()
        if self.cubemap then self.sky_build = nil end
    end)
    if not ok then
        self.sky_error = true
        if self.sky_build then
            U.Object.Destroy(self.sky_build.texture)
            self.sky_build = nil
        end
        log:warn("aurora texture unavailable", tostring(err))
    end
end

function Scene:build_altar()
    self.armillary = Assets.group(self.root, "star_armillary", at(0, 8.65, 0))
    local art = Market.find_art()
    local ring = art and art.transform:Find("observatory_star_ring")
    if ring then
        ring:SetParent(self.armillary.transform, true)
        ring.localPosition = U.Vector3.zero
    else
        local axes = { { 30, 0, 0 }, { -28, 42, 54 }, { 58, 20, 132 } }
        for i, rotation in ipairs(axes) do
            local circle = self.assets:circle(self.armillary, "armillary_ring_" .. i, 2.32 - i * 0.26,
                0.077, i == 2 and AQUA or GOLD)
            circle.transform.localRotation = U.Quaternion.Euler(rotation[1], rotation[2], rotation[3])
        end
        self.assets:solid(self.armillary, "armillary_star", U.PrimitiveType.Sphere, at(0, 0, 0), at(0.48, 0.48, 0.48), "gold")
    end
    self.assets:circle(self.root, "altar_inlay", 10.34, 0.033, tint(GOLD, 0.48)).transform.localPosition = at(0, 0.125, 0)
    self.assets:circle(self.root, "inner_inlay", 3.0, 0.038, tint(AQUA, 0.55)).transform.localPosition = at(0, 0.13, 0)
    self.slots = {}
    for i, definition in ipairs(registry.altar_slots) do
        local p = registry.anchors[definition.anchor_id].position
        local holder = Assets.group(self.root, "altar_slot_" .. string.char(96 + i), at(p.x - CENTER.x, 0, p.z - CENTER.z))
        self.assets:circle(holder, "slot_inlay", 0.62, 0.037, tint(SLOT_COLORS[i], 0.70)).transform.localPosition = at(0, 0.97, 0)
        local beam = self.assets:line(holder, "slot_light", 0.31, tint(SLOT_COLORS[i], 0.83), tint(SLOT_COLORS[i], 0.04))
        Assets.points(beam, { at(0, 0.98, 0), at(0, 4.45, 0) })
        beam.gameObject:SetActive(false)
        self.slots[i] = { node = holder, beam = beam }
    end

    self.show_root = Assets.group(self.root, "star_tide_spectacle")
    self.convergence = {}
    for i, _ in ipairs(registry.altar_slots) do
        local line = self.assets:line(self.show_root, "converge_" .. i, 0.32, SLOT_COLORS[i], GOLD)
        local p = self.slots[i].node.transform.localPosition
        Assets.points(line, { at(p.x, 2.75, p.z), at(p.x * 0.54, 3.7, p.z * 0.58), at(0, 4.73, 0) })
        self.convergence[i] = line
    end
    self.outer_column = self.assets:line(self.show_root, "star_column_glow", 1.17, tint(AQUA, 0.68), tint(GOLD, 0.35))
    self.core_column = self.assets:line(self.show_root, "star_column_core", 0.34, GOLD, GOLD)
    Assets.points(self.outer_column, { at(0, 0.42, 0), at(0, 8.65, 0) })
    Assets.points(self.core_column, { at(0, 0.42, 0), at(0, 8.65, 0) })

    self.rockets = {}
    for i = 1, registry.gameplay.altar.fireworks_count do
        local angle = (i - 0.5) * math.pi / 6
        local radius = 19 + (i % 3) * 5.3
        local start = center_at(math.cos(angle) * radius, 1.8 + i % 2, math.sin(angle) * radius)
        local finish = center_at(math.cos(angle) * (radius + 1.9), 12.6 + i % 3 * 2.6, math.sin(angle) * (radius + 1.9))
        local color = i % 2 == 0 and AQUA or GOLD
        local trail = self.assets:line(self.show_root, "firework_rocket_" .. i, 0.22, tint(color, 0.06), color, true)
        trail.gameObject:SetActive(false)
        self.rockets[i] = { start = start, finish = finish, color = color, trail = trail }
    end

    local emitter = Assets.group(self.show_root, "twelve_firework_bursts")
    self.sparks = emitter:AddComponent(typeof(U.ParticleSystem))
    local main = self.sparks.main
    main.playOnAwake = false
    main.simulationSpace = U.ParticleSystemSimulationSpace.World
    main.gravityModifierMultiplier = 0.24
    main.maxParticles = 650
    local emission = self.sparks.emission
    emission.enabled = false
    emitter:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = self.assets.neutral
    self.show_root:SetActive(false)
end

function Scene.new(world, assets)
    local self = setmetatable({ assets = assets }, Scene)
    self.root = Lifetime.keep(Assets.group(world.root, "star_tide_observatory"))
    self.root.transform.position = center_at(0, 0, 0)
    self.root.transform.rotation = U.Quaternion.identity
    self:build_altar()
    return self
end

function Scene:update_offerings(state, now)
    self.armillary.transform.localRotation = U.Quaternion.Euler(8, now * 12 % 360, 0)
    for i, definition in ipairs(registry.altar_slots) do
        local slot = self.slots[i]
        local offered = state.altar_slots_state[definition.item_id] == true
        if offered and not slot.model then
            local display = SLOT_DISPLAYS[i]
            slot.model = self.assets:clone_prop(slot.node, definition.item_id, display.name)
                or display.fallback(self.assets, slot.node)
            slot.orbit = slot.model.transform:Find("orbit_ring")
        end
        if slot.beam.gameObject.activeSelf ~= offered then
            slot.beam.gameObject:SetActive(offered)
            if slot.model then
                slot.model:SetActive(offered)
            end
        end
        if offered and slot.model then
            slot.model.transform.localPosition = at(0, 1.76 + math.sin(now * 2.15 + i) * 0.085, 0)
            slot.model.transform.localRotation = U.Quaternion.Euler(0, (now * 46 + i * 25) % 360, 0)
            if slot.orbit then
                slot.orbit.localRotation = U.Quaternion.Euler(0, now * 83 % 360, 0)
            end
        end
    end
end

function Scene:set_sky(texture, seconds)
    local ok, err = pcall(Environment.SetEnvironment, { skybox = { texture = texture } }, seconds)
    if not ok then
        log:warn("skybox transition failed", tostring(err))
    end
    return ok
end

function Scene:begin_show(started)
    self.started = started
    self.show_root:SetActive(true)
    self.bursts_played = false
    self.return_sky_at = nil
    local material = U.RenderSettings.skybox
    self.original_sky = material and material:GetTexture("_Tex")
    self.sky_started = false
    self.sparks:Clear()
end

function Scene:end_show()
    if not self.started then
        return
    end
    if self.sky_started and self.original_sky then
        self:set_sky(self.original_sky, 0)
    end
    self.sparks:Clear()
    self.show_root:SetActive(false)
    self.started, self.original_sky, self.sky_started = nil, nil, false
    for _, rocket in ipairs(self.rockets) do
        rocket.trail.gameObject:SetActive(false)
    end
end

function Scene:burst()
    local params = U.ParticleSystem.EmitParams()
    for _, rocket in ipairs(self.rockets) do
        params.position = rocket.finish
        local c = rocket.color
        for i = 1, 32 do
            local y = 1 - (i - 0.5) * 2 / 32
            local ring = math.sqrt(1 - y * y)
            local angle = i * 2.3999632297
            local force = 3.35 + (i % 6) * 0.35
            params.velocity = at(math.cos(angle) * ring * force, y * force, math.sin(angle) * ring * force)
            params.startSize = 0.14 + i % 3 * 0.073
            params.startLifetime = 0.99 + i % 8 * 0.082
            local glow = i % 5 == 0 and GOLD or c
            params.startColor = U.Color32(math.floor(glow.r * 255), math.floor(glow.g * 255), math.floor(glow.b * 255), 247)
            self.sparks:Emit(params, 1)
        end
    end
    self.bursts_played = true
    log:info("fireworks fired", #self.rockets)
end

function Scene:update_show(now, started)
    if not started then
        self:end_show()
        return
    end
    if self.started ~= started then
        self:end_show()
        self:begin_show(started)
    end
    local elapsed = math.max(0, now - started)
    if self.cubemap and self.original_sky and not self.sky_started then
        self.sky_started = self:set_sky(self.cubemap, math.max(0, 3 - elapsed))
        if not self.sky_started then
            self.original_sky = nil
        else
            log:info("aurora transition", math.max(0, 3 - elapsed))
        end
    end
    local finale_at = registry.gameplay.altar.spectacle_seconds
    if self.sky_started and not self.return_sky_at and elapsed >= finale_at - 0.6 then
        self.return_sky_at = now
        self:set_sky(self.original_sky, math.max(0, finale_at - elapsed))
    end
    local bright = math.min(1, elapsed / 0.7, math.max(0, (finale_at - elapsed) / 0.55))
    self.outer_column.startColor = tint(AQUA, 0.55 * bright)
    self.outer_column.endColor = tint(GOLD, 0.30 * bright)
    self.core_column.startColor = tint(GOLD, 0.96 * bright)
    self.core_column.endColor = tint(GOLD, bright)
    for i, line in ipairs(self.convergence) do
        line.startColor = tint(SLOT_COLORS[i], bright)
        line.endColor = tint(GOLD, bright)
    end
    local rise = (elapsed - 0.56) / 1.24
    if rise > 0 and rise < 1 then
        for _, rocket in ipairs(self.rockets) do
            rocket.trail.gameObject:SetActive(true)
            local position = U.Vector3.Lerp(rocket.start, rocket.finish, rise)
            local tail = U.Vector3.Lerp(rocket.start, rocket.finish, math.max(0, rise - 0.17))
            Assets.points(rocket.trail, { tail, position })
        end
    elseif rise >= 1 and not self.bursts_played then
        for _, rocket in ipairs(self.rockets) do
            rocket.trail.gameObject:SetActive(false)
        end
        self:burst()
    end
end

return Scene
