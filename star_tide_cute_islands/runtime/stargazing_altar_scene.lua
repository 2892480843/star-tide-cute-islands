local registry = require("config.world_registry")
local Lifetime = require("runtime.lifetime")
local Sky = require("runtime.sky_atlas")
local atlas = require("runtime.aurora_cubemap")
local U = CS.UnityEngine
local Environment = CS.DouyinEnvironmentService
local log = require("official.core.logger").create("stargazing_altar_scene")
local V, Q, C = U.Vector3, U.Quaternion, U.Color

local Scene = {}
Scene.__index = Scene

local RULES = registry.gameplay.altar
local TAU = 2 * math.pi
local GOLD = C(1, .81, .40, 1)
local PINK = C(1, .65, .83, 1)
local CYAN = C(.37, .89, 1, 1)
local LILAC = C(.77, .62, 1, 1)
local BLUE = C(.52, .71, 1, 1)
local CREAM = C(1, .96, .85, 1)
local RAINBOW = { PINK, GOLD, CYAN, BLUE, LILAC }
local FIREWORK_COLORS = { GOLD, PINK, CYAN }
local COLUMN_SECONDS = 1.85
local FLIGHT_SECONDS = .90
local SPARKS = 39

local function point(p)
    return V(p.x, p.y, p.z)
end

local function tint(c, a)
    return C(c.r, c.g, c.b, a)
end

local function smooth(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

local function find(parent, name)
    if not parent then return nil end
    local node = parent:Find(name)
    if node then return node end
    for i = 0, parent.childCount - 1 do
        node = find(parent:GetChild(i), name)
        if node then return node end
    end
end

local function named_slot_part(slot, name, suffix)
    return find(slot, name .. "_" .. suffix) or find(slot, name)
end

local function group(parent, name)
    local object = U.GameObject(name)
    object.transform:SetParent(parent, false)
    return object
end

local function hide(object)
    if Lifetime.alive(object) then pcall(object.SetActive, object, false) end
end

local function destroy(object)
    if Lifetime.alive(object) then pcall(U.Object.Destroy, object) end
end

local function line(parent, name, material, width, count)
    local renderer = group(parent, name):AddComponent(typeof(U.LineRenderer))
    renderer.sharedMaterial = material
    renderer.useWorldSpace = true
    renderer.numCapVertices, renderer.numCornerVertices = 3, 2
    renderer.startWidth, renderer.endWidth = width, width * .17
    renderer.positionCount = count
    return renderer
end

local function texture(owned, name, make_alpha)
    local size, pixels = 32, {}
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local u = math.abs((x + .5) / size * 2 - 1)
            local v = math.abs((y + .5) / size * 2 - 1)
            pixels[#pixels + 1] = string.char(255, 255, 255, math.floor(255 * make_alpha(u, v)))
        end
    end
    local image = U.Texture2D(size, size, U.TextureFormat.RGBA32, false)
    owned[#owned + 1] = image
    image.name, image.wrapMode = name, U.TextureWrapMode.Clamp
    image:LoadRawTextureData(table.concat(pixels))
    image:Apply(false, true)
    return image
end

local function bounds()
    local min_x, min_z, max_x, max_z, top = math.huge, math.huge, -math.huge, -math.huge, -math.huge
    for _, id in ipairs(registry.island_order) do
        local center = registry.islands[id].center
        min_x, max_x = math.min(min_x, center.x), math.max(max_x, center.x)
        min_z, max_z = math.min(min_z, center.z), math.max(max_z, center.z)
        top = math.max(top, center.y)
    end
    return (min_x + max_x) / 2, (min_z + max_z) / 2, (max_x - min_x) / 2 + 9, (max_z - min_z) / 2 + 8, top
end

local ORBIT_X, ORBIT_Z, RADIUS_X, RADIUS_Z, TOP = bounds()

local function orbit(launch, elapsed)
    local angle = elapsed / RULES.show_seconds * TAU - math.pi / 2
    local north = -math.sin(angle)
    local spot = V(ORBIT_X + math.cos(angle) * RADIUS_X,
        TOP + 16 + north * 8 + math.sin(angle * 2) * 3, ORBIT_Z - north * RADIUS_Z)
    return V.Lerp(launch, spot, smooth(elapsed / 1.5))
end

function Scene:build_fx()
    local shader = assert(U.Shader.Find("Sprites/Default"), "Sprite shader unavailable")
    local beam_texture = texture(self.owned, "altar_beam_feather", function(_, v)
        return (1 - v) ^ 1.85
    end)
    local star_texture = texture(self.owned, "altar_four_point_star", function(u, v)
        local core = math.max(0, 1 - math.sqrt(u * u + v * v)) ^ 2.6
        local streak = math.max(0, 1 - u - v) * math.max(0, 1 - 6 * math.min(u, v))
        return math.max(core, streak)
    end)
    local beam_mat, star_mat = U.Material(shader), U.Material(shader)
    self.owned[#self.owned + 1] = beam_mat
    self.owned[#self.owned + 1] = star_mat
    beam_mat.mainTexture, star_mat.mainTexture = beam_texture, star_texture

    self.effects = group(self.altar, "stargazing_altar_effects")
    self.show_fx = group(self.effects.transform, "stargazing_performance")
    self.show_fx:SetActive(false)
    local emitter = group(self.effects.transform, "altar_stars")
    self.stars = emitter:AddComponent(typeof(U.ParticleSystem))
    local main = self.stars.main
    main.playOnAwake, main.maxParticles = false, RULES.fireworks * SPARKS + 120
    main.simulationSpace, main.gravityModifierMultiplier = U.ParticleSystemSimulationSpace.World, .25
    local emission = self.stars.emission
    emission.enabled = false
    emitter:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = star_mat

    for i, slot in ipairs(self.slots) do
        slot.fx = group(self.effects.transform, "offering_column_" .. i)
        slot.fx:SetActive(false)
        slot.column = line(slot.fx.transform, "star_light", beam_mat, 1.08, 2)
        slot.ribbons = {}
        for strand = 1, 3 do
            slot.ribbons[strand] = line(slot.fx.transform, "rainbow_spiral_" .. strand, beam_mat, .21, 15)
        end
        slot.link = line(self.show_fx.transform, "armillary_light_" .. i, beam_mat, .42, 3)
    end
    self.core = line(self.show_fx.transform, "stargazing_beacon", beam_mat, 1.7, 2)
    self.wake = line(self.show_fx.transform, "whale_starlight_wake", beam_mat, .78, 18)
    self.wake.gameObject:SetActive(self.whale ~= nil)

    for i = 1, RULES.fireworks do
        local theta = i * 2.39996323
        local height = 16 + (i * 7 % 12) * 1.18
        local radius = 15 + (i * 5 % 10) + 6 * (i % 3)
        local x, z = math.cos(theta), math.sin(theta)
        local origin = self.base + V(x * 3.15, 1.4, z * 3.15)
        local finish = self.base + V(x * radius, height, z * radius)
        local color = FIREWORK_COLORS[(i - 1) % #FIREWORK_COLORS + 1]
        local trail = line(self.show_fx.transform, "firework_rocket_" .. i, beam_mat, .07, 4)
        trail.startColor, trail.endColor = tint(color, .06), color
        trail.endWidth = .58
        trail.gameObject:SetActive(false)
        self.rockets[i] = { origin = origin, finish = finish, color = color, trail = trail,
            at = 2.35 + (i % 4) * .11, phase = theta }
    end
end

function Scene.new(altar, whale)
    local self = setmetatable({ altar = altar, whale = whale, slots = {}, rockets = {}, fins = {}, owned = {},
        fired_bursts = 0 }, Scene)
    self.base = altar and altar.position or point(registry.anchors.altar.position)
    self.armillary = find(altar, "Armillary")
    if self.armillary then self.armillary_rotation = self.armillary.localRotation end
    for i, definition in ipairs(registry.altar_slots) do
        local suffix = string.format("%02d", i)
        local node = find(altar, "Slot_" .. suffix)
        local lit = named_slot_part(node, "Lit", suffix)
        if lit then hide(lit.gameObject) end
        self.slots[i] = { node = node, lit = lit, socket = named_slot_part(node, "Socket", suffix),
            fallback = point(registry.anchors[definition.anchor_id].position), item = definition.item_id }
    end
    if Lifetime.alive(whale) then
        self.whale_start, self.whale_rotation = whale.position, whale.rotation
        hide(whale.gameObject)
        for _, name in ipairs({ "Tail", "Fin_L", "Fin_R" }) do
            local part = find(whale, name)
            if part then self.fins[#self.fins + 1] = { node = part, neutral = part.localRotation, name = name } end
        end
    else
        self.whale = nil
    end

    if Lifetime.alive(altar) then
        local ok, err = pcall(self.build_fx, self)
        self.fx_ready = ok
        if not ok then
            hide(self.effects)
            log:warnOnce("altar-fx", tostring(err))
        end
    end
    return self
end

function Scene:slot_positions()
    local positions = {}
    for i, slot in ipairs(self.slots) do
        positions[i] = Lifetime.alive(slot.node) and slot.node.position or slot.fallback
    end
    return positions
end

local function socket_point(slot)
    if Lifetime.alive(slot.socket) then return slot.socket.position end
    local floor = Lifetime.alive(slot.node) and slot.node.position or slot.fallback
    return floor + V(0, 1.05, 0)
end

function Scene:light(index, now)
    local slot = self.slots[index]
    if not slot or self.disposed then return false end
    slot.flash = now
    if Lifetime.alive(slot.lit) then slot.lit.gameObject:SetActive(true) end
    return true
end

function Scene:prepare_sky()
    if self.cubemap or self.sky_unavailable then return end
    local ok, err = pcall(function()
        self.sky_build = self.sky_build or Sky.new(atlas, "stargazing_aurora")
        self.cubemap = self.sky_build:step()
        if self.cubemap then self.sky_build = nil end
    end)
    if not ok then
        self.sky_unavailable = true
        if self.sky_build then destroy(self.sky_build.texture) end
        self.sky_build = nil
        log:warnOnce("altar-sky-prepare", tostring(err))
    end
end

local function set_sky(texture_value, seconds)
    return pcall(Environment.SetEnvironment, { skybox = { texture = texture_value } }, seconds)
end

function Scene:restore_sky()
    local sky = self.sky
    if not sky then return end
    self.sky = nil
    local ok, err = set_sky(sky.texture, 0)
    if ok then
        destroy(sky.backup)
        return
    end
    local restored = pcall(function()
        U.RenderSettings.skybox = sky.backup
    end)
    if restored then
        destroy(self.recovery_material)
        self.recovery_material = sky.backup
    else
        destroy(sky.backup)
    end
    log:warnOnce("altar-sky-restore", tostring(err))
end

function Scene:update_sky(elapsed)
    if self.cubemap and not self.sky_attempted then
        self.sky_attempted = true
        local ok, err = pcall(function()
            local material = assert(U.RenderSettings.skybox, "No scene skybox")
            local original = material:GetTexture("_Tex")
            assert(Lifetime.alive(original), "Scene skybox cubemap unavailable")
            self.sky = { texture = original, backup = U.Material(material) }
            local switched, reason = set_sky(self.cubemap, math.max(.25, 3 - elapsed))
            assert(switched, reason)
        end)
        if not ok then
            self:restore_sky()
            log:warnOnce("altar-sky-transition", tostring(err))
        end
    end
    if self.sky and not self.sky.returning and elapsed >= RULES.show_seconds - 1.15 then
        self.sky.returning = true
        set_sky(self.sky.texture, math.max(0, RULES.show_seconds - elapsed))
    end
end

function Scene:emit(position, color, count, power, size, life, phase, lift)
    local params = U.ParticleSystem.EmitParams()
    params.position = position
    local cast = U.Color32(math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255), 255)
    local bright = U.Color32(255, 246, 221, 255)
    for i = 1, count do
        local y = 1 - (i - .5) * 2 / count
        local ring = math.sqrt(1 - y * y)
        local a = i * 2.39996323 + phase
        local speed = power * (.62 + (i % 7) * .065)
        params.velocity = V(math.cos(a) * ring * speed, y * speed + lift, math.sin(a) * ring * speed)
        params.startSize = size * (.61 + (i % 5) * .17)
        params.startLifetime = life * (.55 + (i % 8) * .065)
        params.startColor = i % 6 == 0 and bright or cast
        self.stars:Emit(params, 1)
    end
end

function Scene:update_slots(now, profile)
    if Lifetime.alive(self.armillary) then
        self.armillary.localRotation = self.armillary_rotation * Q.Euler(0, now * 13 % 360, 0)
    end
    local saved = profile and profile.altar_slots
    for i, slot in ipairs(self.slots) do
        local active = slot.flash ~= nil and now < slot.flash + COLUMN_SECONDS
        local lit = active or (saved and saved[slot.item] == true) == true
        if Lifetime.alive(slot.lit) and slot.lit.gameObject.activeSelf ~= lit then
            slot.lit.gameObject:SetActive(lit)
        end
        if self.fx_ready and active then
            local age = math.max(0, now - slot.flash)
            local origin = socket_point(slot)
            local height = 5.7 * smooth(age / .56)
            local alpha = smooth(age / .16) * (1 - smooth((age - .79) / 1.06))
            local lower, upper = RAINBOW[i], RAINBOW[i % #RAINBOW + 1]
            slot.column.startColor, slot.column.endColor = tint(lower, .84 * alpha), tint(upper, .14 * alpha)
            slot.column:SetPosition(0, origin)
            slot.column:SetPosition(1, origin + V(0, height, 0))
            for strand, ribbon in ipairs(slot.ribbons) do
                local shade = i + (strand - 1) * 2
                local start, finish = RAINBOW[(shade - 1) % #RAINBOW + 1], RAINBOW[shade % #RAINBOW + 1]
                ribbon.startColor, ribbon.endColor = tint(start, alpha), tint(finish, .45 * alpha)
                for n = 0, 14 do
                    local t = n / 14
                    local angle = TAU * (t * 1.38 + (strand - 1) / #slot.ribbons) - age * 5
                    local radius = .52 * (1 - t * .48)
                    ribbon:SetPosition(n, origin + V(math.cos(angle) * radius, height * t, math.sin(angle) * radius))
                end
            end
            if not slot.fx.activeSelf then
                slot.fx:SetActive(true)
                self:emit(origin, lower, 13, 1.56, .36, 1.2, i, 3.2)
            end
        elseif not active and slot.flash then
            slot.flash = nil
            hide(slot.fx)
        end
    end
end

local function rocket_position(rocket, t)
    local drift = math.sin(t * math.pi) * 2.15
    local p = V.Lerp(rocket.origin, rocket.finish, t)
    return p + V(math.sin(rocket.phase) * drift, 3.5 * math.sin(math.pi * t), -math.cos(rocket.phase) * drift)
end

function Scene:fireworks(elapsed)
    for _, rocket in ipairs(self.rockets) do
        if not rocket.fired then
            local rise = (elapsed - rocket.at) / FLIGHT_SECONDS + 1
            if rise >= 1 then
                rocket.fired = true
                rocket.trail.gameObject:SetActive(false)
                self:emit(rocket.finish, rocket.color, SPARKS, 8.9, .78, 1.94, rocket.phase, .65)
                self.fired_bursts = self.fired_bursts + 1
            elseif rise >= 0 then
                for j = 0, 3 do
                    rocket.trail:SetPosition(j, rocket_position(rocket, math.max(0, rise - .065 * (3 - j))))
                end
                if not rocket.trail.gameObject.activeSelf then rocket.trail.gameObject:SetActive(true) end
            end
        end
    end
end

function Scene:animate_whale(elapsed)
    local whale = self.whale
    if not Lifetime.alive(whale) then return end
    local position = orbit(self.whale_start, elapsed)
    local next_position = orbit(self.whale_start, elapsed + .04)
    whale.position = position
    whale.rotation = Q.LookRotation(next_position - position, V.up) * Q.Euler(0, 0, 10 + 4 * math.sin(elapsed * .8))
    for _, fin in ipairs(self.fins) do
        local wave = math.sin(elapsed * 4.2)
        if fin.name == "Tail" then
            fin.node.localRotation = fin.neutral * Q.Euler(wave * 14, 0, 0)
        else
            local sign = fin.name == "Fin_L" and -1 or 1
            fin.node.localRotation = fin.neutral * Q.Euler(0, 0, wave * sign * 11)
        end
    end
    if not whale.gameObject.activeSelf then whale.gameObject:SetActive(true) end
    if self.fx_ready then
        local alpha = smooth(elapsed / 1.55) * (1 - smooth((elapsed - 16.75) / 1.25))
        self.wake.startColor, self.wake.endColor = tint(LILAC, .02), tint(CYAN, .68 * alpha)
        self.wake.startWidth, self.wake.endWidth = 1.6, .29
        for j = 0, 17 do
            local age = math.max(0, elapsed - 1.14 * (1 - j / 17))
            self.wake:SetPosition(j, orbit(self.whale_start, age) + V(0, -2.3, 0))
        end
    end
end

function Scene:whale_position()
    if self.started and Lifetime.alive(self.whale) then return self.whale.position end
end

function Scene:firework_count()
    return self.fired_bursts
end

function Scene:start(now)
    if self.started or self.disposed or self.frame_error then return false end
    local ok, err = pcall(function()
        self.started, self.sky_attempted, self.fired_bursts = now, false, 0
        if self.fx_ready then
            for _, rocket in ipairs(self.rockets) do rocket.fired = false end
            self.show_fx:SetActive(true)
        end
        self:update_sky(0)
        self:animate_whale(0)
    end)
    if not ok then
        self:stop()
        log:warnOnce("altar-show-start", tostring(err))
    end
    return ok
end

function Scene:update_frame(now, profile)
    self:prepare_sky()
    self:update_slots(now, profile)
    if not self.started then return end
    local elapsed = math.max(0, now - self.started)
    if elapsed >= RULES.show_seconds then
        self:stop()
        return
    end
    self:update_sky(elapsed)
    self:animate_whale(elapsed)
    if not self.fx_ready then return end

    local brightness = smooth(elapsed / .65) * (1 - smooth((elapsed - 16.7) / 1.3))
    local crown = Lifetime.alive(self.armillary) and self.armillary.position or self.base + V(0, 8, 0)
    self.core.startColor, self.core.endColor = tint(GOLD, brightness * .95), tint(CREAM, brightness * .30)
    self.core:SetPosition(0, self.base + V(0, 1, 0))
    self.core:SetPosition(1, crown + V(0, 7.7 + math.sin(elapsed * 1.3) * .66, 0))
    for i, slot in ipairs(self.slots) do
        local origin = socket_point(slot)
        slot.link.startColor, slot.link.endColor = tint(RAINBOW[i], brightness * .75), tint(GOLD, brightness)
        slot.link:SetPosition(0, origin)
        slot.link:SetPosition(1, V.Lerp(origin, crown, .49) + V(0, .8, 0))
        slot.link:SetPosition(2, crown)
    end
    self:fireworks(elapsed)
end

function Scene:update(now, profile)
    if self.disposed or self.frame_error then return end
    if not Lifetime.alive(self.altar) then
        if self.started then self:stop() end
        return
    end
    local ok, err = pcall(self.update_frame, self, now, profile)
    if not ok then
        self.frame_error = true
        self:stop()
        log:warnOnce("altar-show-frame", tostring(err))
    end
end

function Scene:stop()
    self.started, self.sky_attempted = nil, nil
    self:restore_sky()
    hide(self.show_fx)
    if Lifetime.alive(self.stars) then pcall(self.stars.Clear, self.stars) end
    for _, slot in ipairs(self.slots) do
        slot.flash = nil
        hide(slot.fx)
    end
    for _, rocket in ipairs(self.rockets) do
        if Lifetime.alive(rocket.trail) then hide(rocket.trail.gameObject) end
    end
    if Lifetime.alive(self.whale) then
        hide(self.whale.gameObject)
        pcall(function()
            self.whale.position, self.whale.rotation = self.whale_start, self.whale_rotation
        end)
    end
    for _, fin in ipairs(self.fins) do
        if Lifetime.alive(fin.node) then pcall(function() fin.node.localRotation = fin.neutral end) end
    end
end

function Scene:destroy()
    if self.disposed then return end
    self.disposed = true
    self:stop()
    hide(self.effects)
    destroy(self.effects)
    for i = #self.owned, 1, -1 do destroy(self.owned[i]) end
    if self.sky_build then destroy(self.sky_build.texture) end
    destroy(self.cubemap)
    -- Keep a recovery material alive while RenderSettings still holds it.
    if self.recovery_material and self.recovery_material ~= U.RenderSettings.skybox then
        destroy(self.recovery_material)
    end
    if Lifetime.alive(self.armillary) then
        pcall(function() self.armillary.localRotation = self.armillary_rotation end)
    end
end

return Scene
