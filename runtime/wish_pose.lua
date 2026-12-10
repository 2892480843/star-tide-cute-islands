local U = CS.UnityEngine
local V, Q = U.Vector3, U.Quaternion
local Bone = U.HumanBodyBones
local Pose = {}
Pose.__index = Pose

local DETAILS = {
    release = { duration = 1.65, fade = 0.26 },
    lantern = { duration = 2.15, fade = 0.34 },
    prayer = { duration = 2.20, fade = 0.34 },
}
local ARM_BONES = {
    { Bone.LeftUpperArm, Bone.LeftLowerArm, Bone.LeftHand, -1 },
    { Bone.RightUpperArm, Bone.RightLowerArm, Bone.RightHand, 1 },
}

local function smooth(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

local function restore(record)
    for i = #record.edits, 1, -1 do
        local edit = record.edits[i]
        local bone = edit.bone
        if bone and math.abs(Q.Dot(bone.localRotation, edit.applied)) > 0.99999 then
            bone.localRotation = edit.original
        end
        record.edits[i] = nil
    end
end

local function rotate(record, bone, desired, weight)
    local original = bone.localRotation
    bone.rotation = Q.Slerp(bone.rotation, desired, weight)
    record.edits[#record.edits + 1] = { bone = bone, original = original, applied = bone.localRotation }
end

local function reach(record, arm, target, outward, weight)
    local shoulder, elbow, wrist = arm.upper.position, arm.lower.position, arm.hand.position
    local upper, lower = (elbow - shoulder).magnitude, (wrist - elbow).magnitude
    local reach_vector = target - shoulder
    if math.min(upper, lower, reach_vector.magnitude) < 0.035 then return end
    local direction = reach_vector.normalized
    local extension = math.max(math.abs(upper - lower) + 0.005,
        math.min(upper + lower - 0.008, reach_vector.magnitude))
    local along = (upper^2 - lower^2 + extension^2) / (2 * extension)
    local bend = (outward - direction * V.Dot(outward, direction)).normalized
    local next_elbow = shoulder + direction * along + bend * math.sqrt(math.max(0, upper^2 - along^2))
    local next_wrist = shoulder + direction * extension
    rotate(record, arm.upper, Q.FromToRotation(elbow - shoulder, next_elbow - shoulder) * arm.upper.rotation, weight)
    local lower_end = arm.lower.position
    rotate(record, arm.lower, Q.FromToRotation(arm.hand.position - lower_end, next_wrist - lower_end) *
        arm.lower.rotation, weight)
end

function Pose.new()
    return setmetatable({ records = {} }, Pose)
end

function Pose:start(actor, kind)
    local detail = DETAILS[kind]
    if not detail or not actor or not actor.gameObject or not actor:IsGrounded() then return false end
    local arms = {}
    for _, bones in ipairs(ARM_BONES) do
        local upper = actor:GetBoneTransform(bones[1])
        local lower = actor:GetBoneTransform(bones[2])
        local hand = actor:GetBoneTransform(bones[3])
        if upper and lower and hand and upper ~= lower and lower ~= hand then
            arms[#arms + 1] = { upper = upper, lower = lower, hand = hand, side = bones[4] }
        end
    end
    if #arms ~= 2 then return false end
    local id = actor.actorID
    if self.records[id] then restore(self.records[id]) end
    self.records[id] = { actor = actor, root = actor.gameObject.transform, arms = arms,
        head = actor:GetBoneTransform(Bone.Head), edits = {}, position = actor.position,
        started = U.Time.realtimeSinceStartup, detail = detail, kind = kind }
    return true
end

function Pose:frame(record, t)
    local arms, root, kind = record.arms, record.root, record.kind
    local center = (arms[1].upper.position + arms[2].upper.position) * 0.5
    local width = (arms[1].upper.position - arms[2].upper.position).magnitude
    local weight = smooth(t / 0.23) * smooth((record.detail.duration - t) / record.detail.fade)
    local forward, side, up = root.forward, root.right, root.up
    local lift = kind == "release" and smooth((t - 0.34) / 0.79) or 0
    for _, arm in ipairs(arms) do
        local reach_side, reach_up, reach_forward = 0.23 + 0.56 * lift, -0.24 + 1.0 * lift, 1.22
        if kind == "prayer" then
            reach_side, reach_up, reach_forward = 0.1, -0.06, 0.83
        elseif kind == "lantern" then
            reach_side, reach_up, reach_forward = 0.55, 0.12, 1.03
        end
        if kind ~= "lantern" or arm.side == 1 then
            local goal = center + width * (forward * reach_forward + side * (arm.side * reach_side) + up * reach_up)
            reach(record, arm, goal, side * arm.side - up * 0.85, weight)
        end
    end
    local head = record.head
    if head and head ~= root and kind ~= "release" then
        local change = kind == "lantern" and Q.AngleAxis(-32, up) or Q.AngleAxis(17, side)
        rotate(record, head, change * head.rotation, weight)
    end
end

function Pose:update()
    local now = U.Time.realtimeSinceStartup
    for id, record in pairs(self.records) do
        local ok, keep = pcall(function()
            restore(record)
            local actor = record.actor
            local elapsed = now - record.started
            if elapsed >= record.detail.duration or not actor.gameObject or not actor:IsGrounded()
                or (actor.position - record.position).sqrMagnitude > 0.49 then
                return false
            end
            self:frame(record, elapsed)
            return true
        end)
        if not ok or not keep then
            if not ok then pcall(restore, record) end
            self.records[id] = nil
        end
    end
end

function Pose:reset()
    for _, record in pairs(self.records) do pcall(restore, record) end
    self.records = {}
end

return Pose
