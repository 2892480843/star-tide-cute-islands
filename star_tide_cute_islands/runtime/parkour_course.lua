local Registry = require("config.world_registry")
local Logger = require("official.core.logger")
local logger = Logger.create("cloud-parkour")
local U = CS.UnityEngine

local RUN_SPEED = 6.7
local RUN_JUMP = 4.0
local BOUNCE_JUMP = 4.65
local BOOST_SPEED = 9.45
local BOOST_SECONDS = 0.90
local FALL_BELOW = 2.45
local FALL_DELAY = 0.32
local CONTACT_HEIGHT = 0.38
local RING_RADIUS = 1.35

local stages, flags = {}, {}
local start
local actor, run, presentation, ready
local run_number = 0

local function horizontal(point, other)
    local dx, dz = point.x - other.x, point.z - other.z
    return math.sqrt(dx * dx + dz * dz)
end

local function point(x, y, z)
    return U.Vector3(x, y, z)
end

local function towards(a, b)
    local distance = horizontal(a, b)
    return (b.x - a.x) / distance, (b.z - a.z) / distance
end

local function motion(speed, jump)
    if not actor or not run then return end
    if speed then
        if math.abs(actor.speed - speed) > .005 then actor.speed = speed end
        run.applied_speed = actor.speed
    end
    if jump then
        if math.abs(math.abs(actor.jumpHeight) - jump) > .005 then actor.jumpHeight = jump end
        run.applied_jump = true
    end
end

local function stop_guidance()
    if actor and run and run.launch then actor:StopMove() end
    if run then run.launch = nil end
end

local function release_motion()
    if not run or not actor then return end
    stop_guidance()
    if run.applied_speed and math.abs(actor.speed - run.applied_speed) < .005 then
        actor.speed = run.original_speed
    end
    if run.applied_jump then actor.jumpHeight = math.abs(run.original_jump) end
    run.applied_speed, run.applied_jump = nil, nil
end

local function begin_run()
    release_motion()
    run_number = run_number + 1
    run = {
        serial = run_number, stage = 0, checkpoint = 0, active = true, bounces = 0, boosts = 0, falls = 0,
        original_speed = actor.speed, original_jump = actor.jumpHeight,
    }
    logger:info("Course started")
end

local function contact_at(position)
    for i, stage in ipairs(stages) do
        local p = stage.position
        if math.abs(position.y - p.y) < CONTACT_HEIGHT then
            local dx, dz = position.x - p.x, position.z - p.z
            if stage.kind == "moving" then
                local radial = dx * dx + dz * dz
                if radial >= .56 ^ 2 and radial <= 2.78 ^ 2 then return i end
            elseif stage.kind == "bounce" then
                if (dx / 2.71) ^ 2 + (dz / 2.12) ^ 2 <= 1 then return i end
            elseif math.abs(dx) <= stage.width / 2 and math.abs(dz) <= stage.depth / 2 then
                return i
            end
        end
    end
end

local function root_animation(node)
    if not node then return end
    return { node = node, rotation = node.localRotation, scale = node.localScale, position = node.localPosition }
end

function Start()
    local anchors = self.transform:Find("world_anchors")
    local art = self.transform:Find("parkour_art")
    if not anchors or not art then
        logger:warnOnce("layout", "Missing parkour anchors or visual group")
        return
    end
    local start_node = anchors:Find("parkour_start")
    if not start_node then return end
    start = start_node.position
    presentation = {}
    for i, definition in ipairs(Registry.parkour) do
        local anchor = anchors:Find(definition.id)
        if not anchor then
            logger:warnOnce("stage", "Missing stage ", definition.id)
            return
        end
        local visual = art:Find(string.format("%s_%02d", definition.kind, i))
        local stage = {
            position = anchor.position,
            kind = definition.kind,
            width = definition.width,
            depth = definition.depth,
            visual = root_animation(visual),
        }
        if stage.visual then presentation[#presentation + 1] = stage end
        stages[i] = stage
    end
    for i, _ in ipairs(Registry.checkpoints) do
        flags[i * 3] = root_animation(art:Find(string.format("flag_%02d", i)))
    end
    for i = 1, #stages - 1 do
        local stage, following = stages[i], stages[i + 1]
        stage.dx, stage.dz = towards(stage.position, following.position)
        local target = following.position
        local inset = following.kind == "moving" and 1.52 or .12
        stage.target = point(target.x - stage.dx * inset, target.y, target.z - stage.dz * inset)
        if stage.kind == "ring" and stage.visual then stage.ring = stage.visual.node end
    end
    ready = true
    logger:info("Course ready", #stages, #Registry.checkpoints)
end

local function animate(now)
    for _, stage in ipairs(presentation) do
        local item = stage.visual
        if stage.kind == "moving" then
            item.node.localRotation = item.rotation * U.Quaternion.Euler(0, (now * 90) % 360, 0)
        elseif stage.kind == "ring" then
            local base = item.position
            item.node.localPosition = point(base.x, base.y + .105 * math.sin(now * 2.62), base.z)
        elseif stage.kind == "bounce" and stage.pulse then
            local t = now - stage.pulse
            local drop = t < .52 and math.sin(t * 15) * math.exp(-t * 6) * .15 or 0
            local s = item.scale
            item.node.localScale = point(s.x * (1 + drop * .55), s.y * (1 - drop), s.z * (1 + drop * .55))
            if t >= .52 then stage.pulse = nil end
        end
    end
    for _, flag in pairs(flags) do
        if flag.pulse then
            local t = now - flag.pulse
            local bump = t < .5 and math.sin(t * math.pi / .5) * .15 or 0
            local s = flag.scale
            flag.node.localScale = point(s.x * (1 + bump), s.y * (1 + bump), s.z * (1 + bump))
            if t >= .5 then flag.pulse = nil end
        end
    end
end

local function ring_crossed(stage, from, to)
    if not stage or not stage.ring or not from then return false end
    local center = stage.ring.position
    local ax, az = from.x - center.x, from.z - center.z
    local bx, bz = to.x - center.x, to.z - center.z
    local before, after = ax * stage.dx + az * stage.dz, bx * stage.dx + bz * stage.dz
    if before >= 0 or after < 0 or after - before < .001 then return false end
    local t = -before / (after - before)
    local across = -(ax + (bx - ax) * t) * stage.dz + (az + (bz - az) * t) * stage.dx
    local height = from.y + (to.y - from.y) * t + .78 - center.y
    return across * across + height * height <= RING_RADIUS ^ 2
end

local function bounce(stage, now)
    stage.pulse = now
    run.last_bounce = run.stage
    run.bounces = run.bounces + 1
    local position = actor.position
    local dx, dz = towards(position, stage.target)
    -- Releasing movement in midair retains momentum. Aim for the landing at
    -- the measured descent time and hold that heading through the whole jump.
    local rise = stage.target.y - position.y
    local flight = 1.29 - math.max(0, rise - 2) * .095
    local speed = math.max(3.8, math.min(9.4, horizontal(position, stage.target) / flight))
    run.launch = { dx = dx, dz = dz, expires = now + flight + .34 }
    motion(speed, BOUNCE_JUMP)
    actor:MoveContinuously(U.Vector2(dx, dz))
    actor:Jump()
    logger:info("Bounce", run.stage)
end

local function guide_launch(now, hit)
    local launch = run.launch
    if not launch then return end
    if now >= launch.expires or (hit and hit > run.stage) then
        stop_guidance()
        return
    end
    actor:MoveContinuously(U.Vector2(launch.dx, launch.dz))
end

local function save_checkpoint(index, now)
    if index % 3 ~= 0 or index <= run.checkpoint then return end
    run.checkpoint = index
    if flags[index] then flags[index].pulse = now end
    logger:info("Checkpoint saved", index / 3)
end

local function rescue(now)
    local checkpoint = run.checkpoint
    local landing = checkpoint == 0 and start or stages[checkpoint].position
    if checkpoint > 0 and stages[checkpoint].kind == "moving" then
        landing = stages[checkpoint - 1].target
    end
    release_motion()
    actor:StopMove()
    actor:Teleport(point(landing.x, landing.y + .24, landing.z))
    run.stage, run.previous, run.fall_due, run.boost_until = checkpoint, nil, nil, nil
    run.resume_after, run.last_bounce = now + .55, nil
    run.falls = run.falls + 1
    logger:info("Returned to checkpoint", checkpoint / 3)
end

function Update()
    if not ready then return end
    local now = U.Time.realtimeSinceStartup
    animate(now)
    local player = CS.DouyinActorService.GetLocalActor()
    if player ~= actor then
        release_motion()
        actor, run = player, nil
    end
    if not actor or not actor.isLocal or not actor:CanMove() then return end
    local position = actor.position
    local grounded = actor:IsGrounded()
    local hit = grounded and contact_at(position) or nil
    local at_start = grounded and math.abs(position.y - start.y) < .45 and horizontal(position, start) <= 1.42
    if (not run or not run.active) and (at_start or hit == 1) then begin_run() end
    if not run or not run.active then return end

    if position.x < 99 or position.x > 194 or position.z < -28 or position.z > 32 then
        release_motion()
        run.active = false
        return
    end
    local current = stages[run.stage]
    local airborne_floor = current and current.position.y or start.y
    if position.y < airborne_floor - FALL_BELOW then
        run.fall_due = run.fall_due or now + FALL_DELAY
        if now >= run.fall_due then rescue(now) end
        return
    end
    run.fall_due = nil

    guide_launch(now, hit)
    if current and run.boost_stage ~= run.stage and ring_crossed(current, run.previous, position) then
        run.boost_stage, run.boost_until = run.stage, now + BOOST_SECONDS
        run.boosts = run.boosts + 1
        logger:info("Star boost", run.stage)
    end
    run.previous = position
    if run.resume_after and now < run.resume_after then return end
    if hit and hit == run.stage + 1 then
        stop_guidance()
        run.stage, current = hit, stages[hit]
        save_checkpoint(hit, now)
        if hit == #stages then
            release_motion()
            run.active, run.finished = false, true
            logger:info("Course finished", run.bounces, run.boosts, run.falls)
            return
        end
    end
    if current and hit == run.stage and current.kind == "bounce" and run.last_bounce ~= run.stage then
        bounce(current, now)
    elseif not run.launch then
        motion(run.boost_until and now < run.boost_until and BOOST_SPEED or RUN_SPEED,
            grounded and RUN_JUMP or nil)
    end
end

function OnDestroy()
    release_motion()
end

function CourseSnapshot()
    if not run then return { ready = ready == true, stage = 0 } end
    return {
        ready = true, serial = run.serial, stage = run.stage, checkpoint = run.checkpoint, active = run.active,
        bounces = run.bounces, boosts = run.boosts, falls = run.falls,
        guided = run.launch ~= nil, finished = run.finished == true,
    }
end
