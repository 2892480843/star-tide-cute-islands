local registry = require("config.world_registry")
local Explore = require("modules.explore_and_puzzle")
local View = require("runtime.explore_view")
local Lifetime = require("runtime.lifetime")
local Market = require("runtime.market_polish")

local U = CS.UnityEngine
local log = require("official.core.logger").create("star_tide_phase3")
local Native = {}
Native.__index = Native

local anchors = registry.anchors
local chimes = {
    chime_blue = { color = { 123, 135, 226 }, paint = "blue_bell", pitch = 523.25 },
    chime_cyan = { color = { 56, 212, 198 }, paint = "glow", pitch = 587.33 },
    chime_amber = { color = { 255, 194, 51 }, paint = "amber", pitch = 880 },
}

local function clock()
    return U.Time.realtimeSinceStartup
end

local function vector(p)
    return U.Vector3(p.x, p.y, p.z)
end

local function rgba(rgb)
    return U.Color(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255, 1)
end

local function group(parent, name)
    local node = U.GameObject(name)
    node.transform:SetParent(parent.transform, true)
    return node
end

local function mesh(parent, name, shape, point, size, material, rotation)
    local part = U.GameObject.CreatePrimitive(shape)
    part.name = name
    part.transform:SetParent(parent.transform, true)
    part.transform.position = vector(point)
    part.transform.localScale = vector(size)
    if rotation then
        part.transform.rotation = rotation
    end
    local collider = part:GetComponent(typeof(U.Collider))
    if collider then
        collider.enabled = false
        U.Object.Destroy(collider)
    end
    part:GetComponent(typeof(U.Renderer)).sharedMaterial = material
    return part
end

function Native:tint(color)
    local material = Lifetime.keep(U.Material(self.shader))
    material.color = color
    return material
end

function Native:build_inscription()
    if self.cartoon and self.cartoon:Find("chime_stele_art") then return end
    local board = group(self.root, "chime_order_stele")
    local stone = self:tint(U.Color(0.20, 0.22, 0.32, 1))
    local inset = self:tint(U.Color(0.08, 0.10, 0.19, 1))
    local gold = self:tint(U.Color(0.98, 0.79, 0.38, 1))
    local cube, disc = U.PrimitiveType.Cube, U.PrimitiveType.Cylinder
    local x, z = -55.5, 6.5
    mesh(board, "stone_foot", cube, { x = x, y = 0.14, z = z }, { x = 0.72, y = 0.28, z = 2.72 }, stone)
    mesh(board, "stone_slab", cube, { x = x, y = 1.05, z = z }, { x = 0.36, y = 1.84, z = 2.62 }, stone)
    mesh(board, "inlaid_panel", cube, { x = x + 0.19, y = 1.32, z = z },
        { x = 0.035, y = 0.76, z = 2.38 }, inset)
    local face_east = U.Quaternion.Euler(0, 0, 90)
    for i, id in ipairs(registry.chime_sequence) do
        local marker_z = z + (i - 2) * 0.78
        mesh(board, id .. "_rune", disc, { x = x + 0.229, y = 1.32, z = marker_z },
            { x = 0.50, y = 0.024, z = 0.50 }, self:tint(rgba(chimes[id].color)), face_east)
        if i < #registry.chime_sequence then
            local tip_z = marker_z + 0.48
            for _, sign in ipairs({ -1, 1 }) do
                mesh(board, "order_arrow", cube, { x = x + 0.222, y = 1.32 + sign * 0.04, z = tip_z },
                    { x = 0.028, y = 0.035, z = 0.15 }, gold, U.Quaternion.Euler(sign * 43, 0, 0))
            end
        end
    end
end

function Native:build_gate()
    local gate = anchors.west_light_gate.position
    local deck
    for _, surface in ipairs(registry.surfaces) do
        if surface.id == anchors.west_light_gate.surface_id then
            deck = surface
            break
        end
    end
    assert(deck, "west curtain surface is missing")
    local root = group(self.root, "west_light_curtain")
    root.transform.position = U.Vector3(deck.position.x, gate.y + 2.25, gate.z)
    local collider = root:AddComponent(typeof(U.BoxCollider))
    collider.size = U.Vector3(deck.width + 0.08, 4.5, 0.24)
    local pane_mat = self:tint(U.Color(0.18, 0.78, 0.76, 0.20))
    local streak_mat = self:tint(U.Color(0.45, 0.94, 0.88, 0.52))
    local panes = group(self.root, "west_curtain_visuals")
    mesh(panes, "celadon_screen", U.PrimitiveType.Cube,
        { x = deck.position.x, y = gate.y + 2.25, z = gate.z },
        { x = deck.width, y = 4.5, z = 0.055 }, pane_mat)
    mesh(panes, "light_gate_center", U.PrimitiveType.Cube,
        { x = gate.x, y = gate.y + 2.25, z = gate.z - 0.05 },
        { x = 4.5, y = 4.5, z = 0.045 }, pane_mat)
    for i = 1, 23 do
        local x = deck.position.x - deck.width / 2 + i * deck.width / 24
        mesh(panes, "light_thread", U.PrimitiveType.Cube, { x = x, y = gate.y + 2.25, z = gate.z - 0.09 },
            { x = i % 3 == 0 and 0.075 or 0.036, y = 4.48, z = 0.035 }, streak_mat)
    end
    self.gate = { collider = collider, panes = panes, pane_mat = pane_mat, streak_mat = streak_mat }
end

function Native:line(name, width, first, last)
    local line = group(self.root, name):AddComponent(typeof(U.LineRenderer))
    line.sharedMaterial = self.neutral
    line.startWidth, line.endWidth = width, width
    line.startColor, line.endColor = first, last
    line.numCapVertices = 3
    line.numCornerVertices = 2
    return line
end

function Native:build_zipline()
    local zip = self:line("star_tide_zipline", 0.115, U.Color(0.21, 0.92, 0.81, 0.94), U.Color(1, 0.83, 0.39, 0.91))
    local trim = self:line("zipline_shimmer", 0.22, U.Color(0.21, 0.66, 0.71, 0.24), U.Color(0.98, 0.76, 0.31, 0.13))
    local nodes = 46
    zip.positionCount, trim.positionCount = nodes, nodes
    for i = 0, nodes - 1 do
        local p = Explore.zip_position(i / (nodes - 1))
        local point = U.Vector3(p.x, p.y + 1.96, p.z)
        zip:SetPosition(i, point)
        trim:SetPosition(i, point)
    end
    self.cable = zip
end

function Native:build()
    self.shader = assert(U.Shader.Find("Sprites/Default"), "exploration effects shader unavailable")
    self.neutral = self:tint(U.Color(1, 1, 1, 1))
    self.root = Lifetime.keep(group(self.world.root, "star_tide_exploration"))
    local art = Market.find_art()
    self.cartoon = art and art.transform
    self:build_inscription()
    self:build_gate()
    self:build_zipline()

    self.red = self:tint(U.Color(1, 0.17, 0.20, 1))
    self.bells = {}
    local anchor_tree = self.world.root.transform:Find("world_anchors")
    for _, id in ipairs(registry.chime_sequence) do
        local art_id = "visual_" .. id
        local model = self.cartoon and self.cartoon:Find(art_id .. "/" .. art_id .. "_" .. chimes[id].paint)
        local node = model or anchor_tree:Find(id .. "/chime")
        local renderer = node and node.gameObject:GetComponent(typeof(U.Renderer))
        if renderer then
            local glow = model and renderer.sharedMaterial or self:tint(rgba(chimes[id].color))
            self.bells[id] = { renderer = renderer, glow = glow }
            renderer.sharedMaterial = self.bells[id].glow
        end
    end
    self.lid = anchor_tree:Find("west_chest/chest_lid")
    self.lid_origin = self.lid and self.lid.localPosition
    self:set_chest(false)
end

function Native:set_chest(claimed)
    if not self.lid_origin or self.lid_claimed == claimed then
        return
    end
    self.lid_claimed = claimed
    local p = self.lid_origin
    self.lid.localPosition = U.Vector3(p.x, p.y + (claimed and 0.13 or 0), p.z + (claimed and 0.22 or 0))
    self.lid.localRotation = U.Quaternion.Euler(claimed and -35 or 0, 0, 0)
end

function Native:update_mechanisms(now)
    local solved = self.play.state.puzzle_west_solved
    local gate = self.gate
    if gate.collider.enabled == solved then
        gate.collider.enabled = not solved
        gate.panes:SetActive(true)
        self.gate_fade_at = solved and now or nil
    end
    if gate.panes.activeSelf then
        local alpha = self.gate_fade_at and math.max(0, 1 - (now - self.gate_fade_at) / 0.64) or 1
        if alpha == 0 then
            gate.panes:SetActive(false)
        else
            local pulse = 0.91 + 0.09 * math.sin(now * 3.3)
            gate.pane_mat.color = U.Color(0.18, 0.78, 0.76, 0.20 * alpha * pulse)
            gate.streak_mat.color = U.Color(0.45, 0.94, 0.88, 0.58 * alpha * pulse)
        end
    end
    local wrong = self.wrong_until ~= nil and now < self.wrong_until
    local red = wrong and math.floor((self.wrong_until - now) * 12) % 2 == 1
    if red ~= self.applied_red then
        self.applied_red = red
        for _, bell in pairs(self.bells) do
            bell.renderer.sharedMaterial = red and self.red or bell.glow
        end
    end
    self:set_chest(self.play.state.west_chest_claimed)
end

function Native:emit(point, rgb, count, lift, fan)
    if not self.particles then
        local effect = group(self.root, "wind_sparks")
        local system = effect:AddComponent(typeof(U.ParticleSystem))
        local main = system.main
        main.playOnAwake = false
        main.maxParticles = 160
        main.simulationSpace = U.ParticleSystemSimulationSpace.World
        local emission = system.emission
        emission.enabled = false
        effect:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = self.neutral
        self.particles = system
    end
    local args = U.ParticleSystem.EmitParams()
    args.position = vector(point)
    args.startColor = U.Color32(rgb[1], rgb[2], rgb[3], 235)
    for i = 1, count do
        local angle = i * math.pi * 2 / count
        local bias = fan or 0
        args.velocity = U.Vector3(math.cos(angle) * 1.7 + bias, lift + i % 3 * 0.47, math.sin(angle) * 1.7)
        args.startLifetime = 0.32 + i % 4 * 0.092
        args.startSize = 0.08 + i % 3 * 0.060
        self.particles:Emit(args, 1)
    end
end

function Native:sound(id)
    if not self.audio then
        self.audio = group(self.root, "explore_audio"):AddComponent(typeof(U.AudioSource))
        self.audio.playOnAwake = false
        self.audio.spatialBlend = 0
        self.sounds = {}
    end
    local clip = self.sounds[id]
    if not clip then
        local wind = id == "wind"
        local rate, count = 12000, wind and 5760 or 6840
        local samples = CS.System.Array.CreateInstance(typeof(CS.System.Single), count)
        local noise, seed = 0, 59
        for i = 0, count - 1 do
            local t = i / rate
            local sample
            if wind then
                seed = (seed * 16807) % 2147483647
                noise = noise * 0.78 + (seed / 1073741824 - 1) * 0.22
                local envelope = math.sin(math.pi * i / count) ^ 1.4
                sample = (noise * 0.62 + 0.095 * math.sin(t * (920 + t * 340))) * envelope
            else
                local envelope = math.min(t * 170, 1) * math.exp(-6.8 * t)
                local function tone(hz)
                    local angle = hz * t * 2 * math.pi
                    return math.sin(angle) + 0.32 * math.sin(angle * 2.01) + 0.13 * math.sin(angle * 3.04)
                end
                if id == "chord" then
                    sample = envelope * (tone(523.25) + tone(587.33) + tone(880)) * 0.146
                else
                    sample = envelope * tone(chimes[id].pitch) * 0.34
                end
            end
            samples[i] = sample
        end
        clip = Lifetime.keep(U.AudioClip.Create("star_tide_" .. id, count, 1, rate, false))
        assert(clip:SetData(samples, 0), "exploration audio upload failed")
        self.sounds[id] = clip
    end
    self.audio:PlayOneShot(clip, 0.64)
end

function Native:take_control(actor, kind, velocity)
    if self.native_release or not actor or not actor.isLocal or not actor:CanMove() or not actor:IsGrounded() then
        return nil
    end
    if not self.world:prepare_control(actor) then return nil end
    local restore = {}
    local function release()
        local complete = true
        for i = #restore, 1, -1 do
            if restore[i] then
                if pcall(restore[i]) then
                    restore[i] = false
                else
                    complete = false
                end
            end
        end
        if not complete then
            local ok, object = pcall(function() return actor.gameObject end)
            complete = ok and not Lifetime.alive(object)
        end
        if complete then
            self.native_release = nil
        end
        return complete
    end
    self.native_release = release
    local ok, err = pcall(function()
        actor:StopMove()
        if kind == "lotus" then
            actor:Jump()
        end
        restore[1] = function() actor:Immobilize(false) end
        actor:Immobilize(true)
        if kind == "lotus" then
            actor.velocity = vector(velocity)
        else
            local speed = actor.speed
            restore[2] = function() actor.speed = speed end
            actor.speed = 0
            actor.velocity = U.Vector3.zero
        end
    end)
    if not ok then
        release()
        log:warn("control acquisition failed", tostring(err))
        return nil
    end
    return release
end

local function warp(actor, target)
    actor:StopMove()
    actor:Teleport(vector(target))
    actor.velocity = U.Vector3.zero
end

local function ride(actor, target)
    -- Keep the avatar's gravity scale intact. Clear only frame-to-frame drift along the cable.
    actor.velocity = U.Vector3.zero
    actor.position = vector(target)
end

function Native:feedback(kind, a, b, c)
    if kind == "lotus" then
        self:emit({ x = a.x, y = a.y + 0.23, z = a.z }, { 57, 225, 203 }, 16, 2.3, 2.15)
        self:sound("wind")
        log:info("lotus launched", b)
    elseif kind == "zip_started" then
        self:emit({ x = a.x, y = a.y + 0.8, z = a.z }, { 129, 247, 221 }, 14, 0.68, -2)
        self:sound("wind")
        self.next_zip_fx = 0
        log:info("zip started")
    elseif kind == "motion_finished" then
        log:info("motion finished", a, b, c or "-")
        if a == "zip" and b == "arrived" then
            self.notify("已抵达祈愿台")
        end
    elseif kind == "rescue_started" then
        log:info("fall threshold", a.y)
    elseif kind == "rescued" then
        log:info("cloud return", a)
    elseif kind == "chime" then
        log:info("chime", a, b, c)
        local point = anchors[a].position
        if b == "wrong" then
            self.wrong_until = clock() + 0.52
            for _, id in ipairs(registry.chime_sequence) do
                local p = anchors[id].position
                self:emit({ x = p.x, y = p.y + 2.04, z = p.z }, { 244, 54, 69 }, 8, 0.7)
            end
            self:sound(a)
            self.notify("色序有误，可重新敲击")
        elseif b == "solved" then
            self.wrong_until = nil
            local gate = anchors.west_light_gate.position
            self:emit({ x = gate.x, y = gate.y + 1.65, z = gate.z }, { 99, 228, 215 }, 24, 1)
            self:sound("chord")
            self.notify("风铃齐鸣，光幕已开启")
        else
            self:emit({ x = point.x, y = point.y + 2.14, z = point.z }, chimes[a].color, 10, 0.76)
            self:sound(a)
            if b == "step" then
                self.notify(string.format("音律 %d / 3", c))
            end
        end
    elseif kind == "chest" then
        log:info("chest", a)
        local messages = {
            claimed = "青瓷风铃 +1  青瓷片 +2",
            already_claimed = "听风宝箱已领取",
            inventory_full = "请先腾出风铃和青瓷片的容量",
            inventory_unavailable = "背包暂不可用",
            locked = "请先解开三色风铃",
        }
        if messages[a] then
            self.notify(messages[a])
        end
        if a == "claimed" then
            local p = anchors.west_chest.position
            self:emit({ x = p.x, y = p.y + 1.14, z = p.z }, { 255, 215, 106 }, 18, 1.4)
            self:sound("chord")
        end
    end
end

function Native:interrupt()
    pcall(self.play.interrupt, self.play, self.actor)
    if self.native_release then
        pcall(self.native_release)
    end
    if self.view then
        pcall(self.view.update, self.view, nil)
        pcall(self.view.fade, self.view, 0)
    end
end

function Native:guard(action)
    local ok, err = pcall(action)
    if not ok then
        self:interrupt()
        local message = tostring(err)
        if self.last_error ~= message then
            log:warn("exploration runtime error", message)
            self.last_error = message
        end
    end
end

function Native.new(world, hud, state, callbacks)
    local self = setmetatable({
        world = world, notify = callbacks.notify, can_act = callbacks.can_act,
        can_change = callbacks.can_change,
    }, Native)
    self.play = Explore.new(state, {
        lock = function(actor, kind) return self:take_control(actor, kind) end,
        launch = function(actor, velocity) return self:take_control(actor, "lotus", velocity) end,
        warp = warp,
        ride = ride,
        fade = function(alpha) self.view:fade(alpha) end,
        changed = callbacks.changed,
        effect = function(...)
            local ok, err = pcall(self.feedback, self, ...)
            if not ok then
                local message = tostring(err)
                if self.last_visual_error ~= message then
                    log:warn("exploration effect error", message)
                    self.last_visual_error = message
                end
            end
        end,
    })
    self:build()
    self.view = View.new(hud, clock, function(id, now)
        self:guard(function()
            local actor = self.world:local_actor()
            if not actor or not self.can_act() then
                return
            end
            local result = self.play:activate(id, now, actor, actor.position, actor:IsGrounded(), self.can_change())
            if result == "profile_pending" then
                self.notify("存档连接中")
            elseif result == "busy" then
                self.notify("请在滑索旁停稳后重试")
            end
        end)
    end)
    log:info("exploration ready")
    return self
end

function Native:set_state(state)
    self.play:set_state(state)
end

function Native:update(now, actor, interrupted)
    self.actor = actor
    self:guard(function()
        local position = actor and actor.position
        local grounded = actor and actor:IsGrounded()
        local can_act = self.can_act()
        self.play:update(now, actor, position, grounded, can_act, interrupted)
        if not self.play.release and self.native_release then
            self.native_release()
        end
        self:update_mechanisms(now)
        self.view:update(can_act and self.play:interaction(position, grounded) or nil)
        local motion = self.play.motion
        if position and motion and motion.kind == "zip" and now >= self.next_zip_fx then
            self.next_zip_fx = now + 0.13
            self:emit({ x = position.x, y = position.y + 1.12, z = position.z }, { 162, 244, 219 }, 3, 0.35, 2.8)
        end
    end)
end

return Native
