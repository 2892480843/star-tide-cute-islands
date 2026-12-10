local Puzzle = require("modules.cat_bell_puzzle")
local Lifetime = require("runtime.lifetime")
local logger = require("official.core.logger").create("cat-bell-puzzle")
local U = CS.UnityEngine
local V = U.Vector3
local Q = U.Quaternion

local Link = require("modules.world_interconnect")

local Runtime = {}
Runtime.__index = Runtime

local PITCH = { 523.251, 587.330, 659.255, 783.991, 880 }
local TONE_NAMES = { "粉", "蓝", "青", "黄", "紫" }
local BALL_RADIUS = 1.04
local BRIDGE_LENGTH = 14.2
local BRIDGE_TIME = 1.05
local HIT_RADIUS = 1.55

local function clamp(value, low, high)
    return math.max(low, math.min(value, high))
end

local function horizontal(a, b)
    return (a.x - b.x)^2 + (a.z - b.z)^2
end

local function visible(transform, on)
    if transform.gameObject.activeSelf ~= on then transform.gameObject:SetActive(on) end
end

local function find(transform, name)
    if transform.name == name then return transform end
    local direct = transform:Find(name)
    if direct then return direct end
    for i = 0, transform.childCount - 1 do
        local node = find(transform:GetChild(i), name)
        if node then return node end
    end
end

local function part(transform, name)
    return assert(find(transform, name), "Missing cat bell puzzle node: " .. name)
end

local function box(root, name, x, y, z, w, h, d)
    local object = U.GameObject(name)
    object.transform:SetParent(root, true)
    object.transform.position = V(x, y, z)
    local collider = object:AddComponent(typeof(U.BoxCollider))
    collider.size = V(w, h, d)
    return collider
end

local function layout(root)
    local self = {
        bells = {}, balls = {}, plates = {}, deck = {}, clips = {},
        order = part(root, "OrderStele"), curtain = part(root, "Curtain"),
        garden = part(root, "Garden").position, bridge = part(root, "Bridge"),
        chest = part(root, "Treasure"), lid = part(root, "Lid"), reward = part(root, "Reward"),
    }
    self.curtain_position = self.curtain.localPosition
    self.curtain_scale = self.curtain.localScale
    self.bridge_position = self.bridge.position
    self.lid_rotation = self.lid.localRotation
    self.reward_position = self.reward.localPosition
    self.reward_rotation = self.reward.localRotation
    for i = 1, #PITCH do
        local bell = part(root, "Bell_" .. i)
        local swing = part(bell, "BellSwing_" .. i)
        self.bells[i] = {
            strike = part(bell, "BellStrike_" .. i), swing = swing, base = swing.localRotation,
            glow = part(bell, "BellResonance_" .. i), error = part(bell, "BellError_" .. i),
        }
    end
    for i = 1, 2 do
        local ball = part(root, "Ball_" .. i)
        self.balls[i] = { node = ball, spawn = ball.position, rotation = ball.rotation, vx = 0, vz = 0 }
        local plate = part(root, "Plate_" .. i)
        local tread = part(plate, "PlateTread_" .. i)
        self.plates[i] = {
            point = plate.position, tread = tread, base = tread.localPosition,
            light = part(tread, "PlateLit_" .. i),
        }
    end
    return self
end

function Runtime.new(root, access)
    local self = setmetatable(layout(root), Runtime)
    self.access = access
    local x, y, z = self.garden.x, self.garden.y, self.garden.z
    self.barrier = box(root, "Light curtain collision", x, y + 2.06, z, 5.46, 4.14, .50)
    for _, side in ipairs({ -1, 1 }) do
        box(root, "Garden side", x + side * 5.54, y + 1.28, z + 8.13, .75, 2.65, 16.92)
        box(root, "Garden entrance wing", x + side * 4.12, y + 1.22, z, 3.13, 2.50, .73)
        box(root, "Cliff side rail", x + side * 4.06, y + 1.22, z + 16.23, 3.14, 2.50, .73)
    end
    for i = 1, 7 do
        local t = (i - .5) / 7
        local p = self.bridge_position
        local rise = .07 + .16 * math.sin(math.pi * t)
        local collider = box(root, "Rainbow deck", p.x, p.y + rise - .14, p.z + BRIDGE_LENGTH * t,
            4.41 + .49 * math.sin(math.pi * t), .28, BRIDGE_LENGTH / 7 + .025)
        collider.enabled = false
        self.deck[i] = collider
    end
    self.deck_enabled = false
    for _, ball in ipairs(self.balls) do
        local collider = ball.node.gameObject:AddComponent(typeof(U.SphereCollider))
        collider.radius = .87
    end
    for _, bell in ipairs(self.bells) do
        visible(bell.glow, false)
        visible(bell.error, false)
    end
    for _, plate in ipairs(self.plates) do visible(plate.light, false) end
    visible(self.bridge, false)
    visible(self.reward, false)
    logger:info("Five-tone puzzle ready")
    return self
end

function Runtime:stop_audio()
    if self.audio then self.audio:Stop() end
    self.previous, self.near_bell = nil, nil
end

local function clip(key)
    local pitch = PITCH[key] or (key == "wrong" and 173.7 or 1046.5)
    local rate = 16000
    local size = key == "wrong" and 4800 or 13280
    local samples = CS.System.Array.CreateInstance(typeof(CS.System.Single), size)
    for i = 0, size - 1 do
        local t = i / rate
        local angle = t * pitch * 2 * math.pi
        local edge = math.min(1, t * 260, (size - i - 1) / 950)
        local soft = math.sin(angle) * math.exp(-5.7*t)
        local ceramic = .38 * math.sin(angle * 2.01) * math.exp(-11.3*t)
        local strike = .20 * math.sin(angle * 3.19) * math.exp(-31*t)
        samples[i] = edge * .49 * (soft + ceramic + strike)
    end
    local audio = Lifetime.keep(U.AudioClip.Create("cat bell " .. tostring(key), size, 1, rate, false))
    assert(audio:SetData(samples, 0), "Could not upload the cat bell tone")
    return audio
end

function Runtime:play(key, position)
    if self.audio_failed then return end
    local ok, error_text = pcall(function()
        if not self.audio then
            local emitter = Lifetime.keep(U.GameObject("Cat bell audio"))
            self.audio = emitter:AddComponent(typeof(U.AudioSource))
            self.audio.playOnAwake, self.audio.loop = false, false
            self.audio.spatialBlend, self.audio.rolloffMode = 1, U.AudioRolloffMode.Linear
            self.audio.minDistance, self.audio.maxDistance = 1.5, 12
        end
        self.clips[key] = self.clips[key] or clip(key)
        self.audio.transform.position = position
        self.audio:PlayOneShot(self.clips[key], .86)
        self.last_sound = key
    end)
    if not ok then
        self.audio_failed = true
        logger:warnOnce("audio", error_text)
    end
end

function Runtime:place_ball(ball, point)
    ball.node.position = V(point.x, point.y + BALL_RADIUS + .24, point.z)
    ball.vx, ball.vz = 0, 0
end

function Runtime:restore(profile)
    self.profile, self.state = profile, Puzzle.restore(profile)
    self.error_at, self.open_at, self.bridge_at, self.lid_at = nil, nil, nil, nil
    self.reward_revision, self.retry_at = nil, 0
    self.previous, self.near_bell, self.near_order, self.hinted_garden = nil, nil, false, false
    for _, bell in ipairs(self.bells) do bell.hit = nil end
    for i, ball in ipairs(self.balls) do
        local p = ball.spawn
        ball.node.position, ball.node.rotation = p, ball.rotation
        ball.vx, ball.vz, ball.plate = 0, 0, nil
        if self.state.bridge then
            ball.plate = i
            self:place_ball(ball, self.plates[i].point)
        end
    end
end

function Runtime:ring(index, now)
    local bell = self.bells[index]
    local outcome = Puzzle.strike(self.state, index)
    bell.hit = now
    if outcome == "wrong" then
        self.error_at = now
        self:play("wrong", bell.swing.position)
        self.access.notice("铃声走偏了，从粉铃重新开始", now)
        return
    end
    self:play(index, bell.swing.position)
    if outcome == "correct" then
        self.access.notice(string.format("%s铃  %d / 5", TONE_NAMES[index], index), now)
    elseif outcome == "gate" then
        self.open_at = now
        local shard = not self.profile.west_puzzle_solved and Link.solved_bells(self.profile)
        self.profile.west_puzzle_solved = true
        if self.access.writable() then self.access.changed(now, true) end
        self.access.notice(shard and "五音齐了 · 音律星片 +1" or "五音齐了，光幕开启", now)
    end
end

function Runtime:push_ball(index, player, dx, dz, dt, now)
    local ball = self.balls[index]
    if ball.plate then return end
    local p, garden = ball.node.position, self.garden
    local ox, oz = p.x - player.x, p.z - player.z
    local distance = math.sqrt(ox*ox + oz*oz)
    local speed = math.sqrt(dx*dx + dz*dz)
    if distance > .1 and distance < HIT_RADIUS and speed > .012
        and (ox*dx + oz*dz) / (distance * speed) > .50 then
        -- Follow the push direction. A radial impulse sends a slightly off-center ball
        -- farther sideways on every frame during a straight push.
        local forward_x, forward_z = dx / speed, dz / speed
        local force = clamp(speed / dt * 1.12, 1.55, 3.25)
        ball.vx = math.abs(forward_x) > .12 and forward_x * force or 0
        ball.vz = math.abs(forward_z) > .12 and forward_z * force or 0
    else
        local friction = math.max(0, 1 - dt * 5)
        ball.vx, ball.vz = ball.vx * friction, ball.vz * friction
    end
    if ball.vx^2 + ball.vz^2 < .0004 then return end
    local x = clamp(p.x + ball.vx * dt, garden.x - 4.12, garden.x + 4.12)
    local z = clamp(p.z + ball.vz * dt, garden.z + 1.35, garden.z + 14.7)
    local next_point = V(x, p.y, z)
    if horizontal(next_point, self.balls[3 - index].node.position) < (2 * BALL_RADIUS - .07)^2 then return end
    local moved_x, moved_z = x - p.x, z - p.z
    local arc = math.sqrt(moved_x^2 + moved_z^2)
    if arc > .0001 then
        ball.node.position = next_point
        ball.node.rotation = Q.AngleAxis(math.deg(arc / BALL_RADIUS),
            V(moved_z / arc, 0, -moved_x / arc)) * ball.node.rotation
    end
    for i, plate in ipairs(self.plates) do
        if horizontal(next_point, plate.point) <= .82^2 then
            local result = Puzzle.press(self.state, index, i)
            if result then
                ball.plate = i
                self:place_ball(ball, plate.point)
                self:play("ready", plate.point + V(0, .65, 0))
                if result == "bridge" then
                    self.bridge_at = now
                    self.profile.west_bridge_opened = true
                    if self.access.writable() then self.access.changed(now, true) end
                    self.access.notice("双星就位，彩虹光桥升起", now)
                else
                    self.access.notice("一块星星压板已点亮", now)
                end
                return
            end
        end
    end
end

function Runtime:open_chest(now)
    if self.state.claimed or now < self.retry_at then return end
    self.retry_at = now + 3
    local writable = self.access.writable()
    if not writable and not self.access.preview then
        self.access.notice("正在连接存档，稍后靠近宝箱领取", now)
        return
    end
    local coins, reason = Puzzle.claim(self.state, self.profile)
    if coins then
        self.access.record()
        if writable then
            self.reward_revision = self.access.changed(now, true)
            self.access.notice("正在保存宝箱奖励", now)
        else
            self:show_reward(now)
        end
    elseif reason == "wallet_full" then
        self.access.notice("星光币容量不足，请留出 30 枚空间", now)
    end
end

function Runtime:show_reward(now)
    self.reward_revision, self.lid_at = nil, now
    self:play("ready", self.chest.position + V(0, 1.30, 0))
    self.access.notice("获得 灵韵星章  ＋  30 星光币", now)
end

function Runtime:animate(now)
    local state = self.state
    local wrong_age = self.error_at and now - self.error_at or 1
    local red = wrong_age < .75 and math.floor(wrong_age * 12) % 2 == 0
    for i, bell in ipairs(self.bells) do
        local age = bell.hit and now - bell.hit or 3
        if bell.hit then
            local swing = age < 1.25 and 20 * math.sin(age * 14) * math.exp(-3.9 * age) or 0
            bell.swing.localRotation = bell.base * Q.Euler(0, 0, swing)
            if age >= 1.25 then bell.hit = nil end
        end
        visible(bell.error, red)
        visible(bell.glow, wrong_age >= .75 and (i <= state.notes or age < .65))
    end
    local dissolve = self.open_at and clamp((now-self.open_at)/.78, 0, 1) or (state.gate and 1 or 0)
    self.barrier.enabled = not state.gate
    if dissolve < 1 then
        local from, scale = self.curtain_position, self.curtain_scale
        self.curtain.localPosition = V(from.x, from.y + dissolve*1.32, from.z)
        self.curtain.localScale = V(scale.x*(1-.50*dissolve), scale.y*(1-.96*dissolve), scale.z)
    end
    visible(self.curtain, dissolve < 1)
    for i, plate in ipairs(self.plates) do
        local on = state.plates[i] ~= false
        local from = plate.base
        if plate.light.gameObject.activeSelf ~= on then
            plate.tread.localPosition = V(from.x, from.y - (on and .105 or 0), from.z)
            visible(plate.light, on)
        end
    end
    local rise = self.bridge_at and clamp((now-self.bridge_at)/BRIDGE_TIME, 0, 1) or (state.bridge and 1 or 0)
    if state.bridge then
        local p = self.bridge_position
        local ease = rise*rise*(3 - 2*rise)
        self.bridge.position = V(p.x, p.y - 2.2*(1-ease), p.z)
    end
    visible(self.bridge, state.bridge)
    if self.deck_enabled ~= (rise == 1) then
        self.deck_enabled = rise == 1
        for _, collider in ipairs(self.deck) do collider.enabled = self.deck_enabled end
    end
    local open = state.claimed and not self.reward_revision
    local amount = self.lid_at and clamp((now-self.lid_at)/.55, 0, 1) or (open and 1 or 0)
    self.lid.localRotation = self.lid_rotation * Q.Euler(78*math.sin(math.pi*.5*amount), 0, 0)
    if open then
        local p = self.reward_position
        local hover = .59*amount + .065*math.sin(now*2.5)
        self.reward.localPosition = V(p.x, p.y+hover, p.z)
        self.reward.localRotation = self.reward_rotation * Q.Euler(0, now*27%360, 0)
    end
    visible(self.reward, open)
end

function Runtime:update(actor, now)
    local profile = self.access.profile()
    if self.profile ~= profile then self:restore(profile) end
    if self.reward_revision and self.access.saved(self.reward_revision) then self:show_reward(now) end
    local p = actor and actor.isLocal and actor.position
    if not p or p.x > -108 or p.x < -187 or p.z < -18 or p.z > 53 or p.y < 2 or p.y > 12 then
        self.previous, self.near_bell, self.near_order = nil, nil, false
        return
    end
    local grounded = actor:IsGrounded() and actor:CanMove()
    local previous, dt = self.previous, clamp(now - (self.last_update or now), .005, .08)
    self.previous, self.last_update = p, now
    local active
    for i, bell in ipairs(self.bells) do
        local target = bell.strike.position
        local r = self.near_bell == i and 1.98 or 1.50
        if math.abs(p.y-target.y) < 1.25 and horizontal(p, target) <= r*r then
            active = i
            break
        end
    end
    if active ~= self.near_bell and (not active or grounded) then
        self.near_bell = active
        if active then self:ring(active, now) end
    end
    local near_order = horizontal(p, self.order.position) < 3.9^2
    if near_order and not self.near_order and not self.state.gate then
        self.access.notice("依次靠近敲铃  粉 → 蓝 → 青 → 黄 → 紫", now)
    end
    self.near_order = near_order
    if self.state.gate and not self.state.bridge then
        local garden = self.garden
        if p.z > garden.z + .6 and p.z < garden.z + 15.8
            and math.abs(p.x-garden.x) < 5.34 and math.abs(p.y-garden.y) < 1.25 then
            if not self.hinted_garden then
                self.hinted_garden = true
                self.access.notice("把两颗星球推上星星压板", now)
            end
            local dx, dz = 0, 0
            if grounded and previous and horizontal(p, previous) < .8^2 then
                dx, dz = p.x-previous.x, p.z-previous.z
            end
            for i = 1, 2 do self:push_ball(i, p, dx, dz, dt, now) end
        end
    end
    if self.deck_enabled and grounded and horizontal(p,self.chest.position) <= 2.6^2
        and math.abs(p.y-self.chest.position.y) < 1.25 then self:open_chest(now) end
    self:animate(now)
end

function Runtime:snapshot()
    if not self.state then return nil end
    return {
        notes = self.state.notes, gate = self.state.gate, bridge = self.deck_enabled,
        plates = { self.state.plates[1], self.state.plates[2] },
        claimed = self.state.claimed and not self.reward_revision, last_sound = self.last_sound or "",
        curtain = self.curtain.gameObject.activeSelf, error = self.bells[1].error.gameObject.activeSelf,
    }
end

return Runtime
