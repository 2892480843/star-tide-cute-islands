local registry = require("config.world_registry")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine

local World = {}
World.__index = World

local WHITEBOX = "星潮灯市三岛白盒"
local FURNACE = registry.anchors.workshop_furnace.position
local MATERIAL_COLORS = {
    mat_starsand = { 255, 240, 168 },
    mat_cloud_feather = { 222, 235, 248 },
    mat_celadon_shard = { 56, 212, 198 },
}

local function vector(point)
    return U.Vector3(point.x, point.y, point.z)
end

local function distance_squared(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x * x + y * y + z * z
end

local function child(root, name)
    local object = U.GameObject(name)
    object.transform:SetParent(root.transform, false)
    return object
end

function World.new()
    return setmetatable({ markers = {} }, World)
end

function World:resolve()
    if self.root then
        return true
    end
    local root = U.GameObject.Find(WHITEBOX)
    if not root then
        return false
    end
    local markers = {}
    for _, point in ipairs(registry.collect_points) do
        local transform = root.transform:Find("world_anchors/" .. point.id)
        if not transform then
            return false
        end
        markers[point.id] = transform.gameObject
    end
    self.root = root
    self.markers = markers
    self.effects = Lifetime.keep(child(root, "star_tide_phase2_effects"))
    return true
end

function World:local_actor()
    local actor = CS.DouyinActorService.GetLocalActor()
    return actor and actor.isLocal and Lifetime.alive(actor.gameObject) and actor or nil
end

function World:near_furnace(actor)
    return actor ~= nil and distance_squared(actor.position, FURNACE) <= 3 ^ 2
end

function World:set_marker(point, active)
    local object = self.markers[point.id]
    if object and object.activeSelf ~= active then
        object:SetActive(active)
    end
end

function World:sprite_material()
    if not self.material then
        self.material = Lifetime.keep(U.Material(U.Shader.Find("Sprites/Default")))
    end
    return self.material
end

function World:pickup_particles(point)
    if not self.sparks then
        local object = child(self.effects, "collection_sparks")
        local system = object:AddComponent(typeof(U.ParticleSystem))
        local main = system.main
        main.playOnAwake = false
        main.simulationSpace = U.ParticleSystemSimulationSpace.World
        main.gravityModifierMultiplier = 0.35
        main.maxParticles = 100
        local emission = system.emission
        emission.enabled = false
        object:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = self:sprite_material()
        self.sparks = system
    end
    local pos, rgb = point.position, MATERIAL_COLORS[point.item_id]
    local params = U.ParticleSystem.EmitParams()
    params.position = U.Vector3(pos.x, pos.y + 0.6, pos.z)
    for i = 1, 10 do
        local angle = i * math.pi * 2 / 10
        local radius = i % 2 == 0 and 1.55 or 2.1
        params.velocity = U.Vector3(math.cos(angle) * radius, 1.4 + i % 3 * 0.47, math.sin(angle) * radius)
        params.startSize = i % 2 == 0 and 0.11 or 0.19
        params.startLifetime = 0.37 + i % 3 * 0.10
        params.startColor = U.Color32(rgb[1], rgb[2], rgb[3], 240)
        self.sparks:Emit(params, 1)
    end
end

function World:pickup_audio()
    if not self.audio then
        self.audio = child(self.effects, "collection_chime"):AddComponent(typeof(U.AudioSource))
        self.audio.playOnAwake = false
        self.audio.spatialBlend = 0
    end
    if not self.chime then
        local rate, samples = 12000, 2640
        local data = CS.System.Array.CreateInstance(typeof(CS.System.Single), samples)
        for i = 0, samples - 1 do
            local t = i / rate
            local envelope = math.min(t * 240, 1) * math.exp(-21 * t)
            data[i] = 0.26 * envelope * (math.sin(t * 2 * math.pi * 783.99) + 0.38 * math.sin(t * 2 * math.pi * 1174.66))
        end
        local clip = Lifetime.keep(U.AudioClip.Create("star_tide_pickup", samples, 1, rate, false))
        assert(clip:SetData(data, 0), "phase2: collection audio upload failed")
        self.chime = clip
    end
    self.audio:PlayOneShot(self.chime, 0.52)
end

local function beam(world, root, name, width, color)
    local line = child(root, name):AddComponent(typeof(U.LineRenderer))
    line.sharedMaterial = world:sprite_material()
    line.startWidth, line.endWidth = width, width
    line.startColor, line.endColor = color, color
    line.numCornerVertices = 2
    line.numCapVertices = 2
    return line
end

function World:set_route(points)
    if points == self.path_points then return end
    self.path_points = points
    if not points then
        if self.route_root then
            self.route_root:SetActive(false)
        end
        return
    end
    if not self.route_root then
        self.route_root = child(self.effects, "task_flow_path")
        self.rail = beam(self, self.route_root, "celadon_guide", 0.32, U.Color(0.18, 0.9, 0.78, 0.68))
        self.glints = {}
        for i = 1, 3 do
            self.glints[i] = beam(self, self.route_root, "gold_flow_" .. i, 0.43, U.Color(1, 0.87, 0.47, 0.97))
            self.glints[i].positionCount = 2
        end
    end
    if not self.route_root.activeSelf then
        self.route_root:SetActive(true)
    end
    local offsets = { 0 }
    self.rail.positionCount = #points
    for i, point in ipairs(points) do
        self.rail:SetPosition(i - 1, vector(point))
        if i > 1 then
            offsets[i] = offsets[i - 1] + math.sqrt(distance_squared(point, points[i - 1]))
        end
    end
    self.route_offsets = offsets
end

local function sample(points, offsets, distance)
    for i = 2, #points do
        local span = offsets[i] - offsets[i - 1]
        if distance <= offsets[i] and span > 0 then
            local a, b = points[i - 1], points[i]
            local t = (distance - offsets[i - 1]) / span
            return U.Vector3(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t + 0.025, a.z + (b.z - a.z) * t)
        end
    end
    return vector(points[#points])
end

function World:animate_route(now)
    if not self.path_points or not self.glints then
        return
    end
    local points, offsets = self.path_points, self.route_offsets
    local length = offsets[#offsets]
    if length < 0.1 then
        return
    end
    for i, glow in ipairs(self.glints) do
        local head = (now * 6.2 + (i - 1) * length / #self.glints) % length
        glow:SetPosition(0, sample(points, offsets, math.max(0, head - 1.05)))
        glow:SetPosition(1, sample(points, offsets, head))
    end
end

function World:lock(actor)
    if self.release or not self:near_furnace(actor) or not actor:CanMove() or not actor:IsGrounded() then
        return nil
    end
    local speed, jump = actor.speed, actor.jumpHeight
    if type(jump) ~= "number" or jump ~= jump or math.abs(jump) == math.huge then
        return nil
    end
    if not self:prepare_control(actor) then return nil end
    speed = actor.speed
    -- The native getter can return a signed height. The setter takes a positive distance.
    local jump_distance = math.abs(jump)
    local steps = {}
    local function release()
        local finished = true
        for i = #steps, 1, -1 do
            local step = steps[i]
            if step then
                local ok = pcall(step)
                if ok then
                    steps[i] = false
                else
                    finished = false
                end
            end
        end
        if not finished then
            local valid, object = pcall(function() return actor.gameObject end)
            finished = valid and not Lifetime.alive(object)
        end
        if finished then
            self.release, self.locked_actor, self.stand = nil, nil, nil
        end
        return finished
    end
    self.release = release
    local stand = U.Vector3(FURNACE.x, FURNACE.y + 0.05, FURNACE.z - 2.2)
    local locked = pcall(function()
        steps[1] = function() actor:Immobilize(false) end
        actor:Immobilize(true)
        steps[2] = function() actor.speed = speed end
        actor.speed = 0
        steps[3] = function() actor.jumpHeight = jump_distance end
        actor.jumpHeight = 0
        actor:StopMove()
        actor:Teleport(stand, U.Quaternion.identity)
    end)
    if not locked then
        release()
        return nil
    end
    self.locked_actor, self.stand = actor, stand
    return release
end

function World:prepare_control(actor)
    return not self.before_lock or self.before_lock(actor)
end

function World:lock_valid(actor)
    return actor ~= nil and self.locked_actor == actor and self.stand ~= nil
        and distance_squared(actor.position, self.stand) < 0.95 ^ 2
end

return World
