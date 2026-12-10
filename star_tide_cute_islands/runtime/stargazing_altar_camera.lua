local registry = require("config.world_registry")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Camera = CS.DouyinCameraService
local log = require("official.core.logger").create("stargazing_altar_camera")
local V = U.Vector3

local Review = {}
Review.__index = Review

local function smooth(t)
    t = math.max(0, math.min(1, t))
    return t * t * (3 - 2 * t)
end

local function overview()
    local min_x, min_z, max_x, max_z, ground = math.huge, math.huge, -math.huge, -math.huge, 0
    for _, id in ipairs(registry.island_order) do
        local island = registry.islands[id]
        local p = island.center
        min_x, max_x = math.min(min_x, p.x - island.radius_x), math.max(max_x, p.x + island.radius_x)
        min_z, max_z = math.min(min_z, p.z - island.radius_z), math.max(max_z, p.z + island.radius_z)
        ground = ground + p.y
    end
    local span = math.max(max_x - min_x, max_z - min_z)
    return V((min_x + max_x) / 2, ground / #registry.island_order, (min_z + max_z) / 2), span
end

local WORLD, SPAN = overview()

function Review.new()
    return setmetatable({}, Review)
end

function Review:start(actor, altar_point)
    if self.shot or not altar_point then return false end
    local ok, started = pcall(function()
        if not actor or not actor.isLocal or not Lifetime.alive(actor.gameObject) or Camera.IsPhotographMode() then
            return false
        end
        local main = Camera.GetCamera()
        if not Lifetime.alive(main) then return false end

        local object = U.GameObject("stargazing_review_camera")
        self.shot = { object = object, main = main, actor = actor, altar = altar_point }
        object:SetActive(false)
        local camera = object:AddComponent(typeof(U.Camera))
        self.shot.camera = camera
        camera:CopyFrom(main)
        camera.targetTexture = nil
        camera.depth = main.depth + 1
        camera.rect = U.Rect(0, 0, 1, 1)
        camera.clearFlags = U.CameraClearFlags.Skybox
        camera.orthographic = false
        camera.farClipPlane = math.max(main.farClipPlane, SPAN * 2.2)
        object.transform.position = main.transform.position
        object.transform.rotation = main.transform.rotation
        camera.enabled = true
        object:SetActive(true)
        return true
    end)
    if not ok then
        self:stop()
        log:warnOnce("review-start", tostring(started))
    end
    return ok and started == true
end

function Review:update(elapsed, seconds, whale_position)
    local shot = self.shot
    if not shot then return false end
    seconds = seconds or registry.gameplay.altar.review_seconds
    if seconds <= 0 or elapsed >= seconds then
        self:stop()
        return false
    end

    local ok, active = pcall(function()
        if not Lifetime.alive(shot.object) or not Lifetime.alive(shot.camera)
            or not Lifetime.alive(shot.actor.gameObject) or not Lifetime.alive(shot.main)
            or Camera.GetCamera() ~= shot.main or Camera.IsPhotographMode() then
            return false
        end

        local t = math.max(0, elapsed / seconds)
        local open = smooth(t / .15)
        local wide = smooth((t - .13) / .23)
        local closing = smooth((t - .77) / .23)
        local phi = -1.27 + 1.45 * smooth((t - .20) / .57)
        local altar = shot.altar
        local detail_position = altar + V(21, 14, -29)
        local detail_target = altar + V(0, 11.6, 3)
        local horizon_target = WORLD + V(0, 34, 0)
        if whale_position then
            detail_target = V.Lerp(detail_target, whale_position, .21)
            horizon_target = V.Lerp(horizon_target, whale_position, .10)
        end
        local broad_position = WORLD + V(math.cos(phi) * SPAN * .80,
            SPAN * (.47 + .042 * math.sin(math.pi * wide)), math.sin(phi) * SPAN * .80)
        local position = V.Lerp(detail_position, broad_position, wide)
        local target = V.Lerp(detail_target, horizon_target, wide)
        local rotation = U.Quaternion.LookRotation(target - position, V.up)
        local main_transform = shot.main.transform
        local native = main_transform.position
        position = V.Lerp(native, position, open) + V(0, math.sin(math.pi * open) * 6, 0)
        position = V.Lerp(position, native, closing) + V(0, math.sin(math.pi * closing) * 12, 0)
        rotation = U.Quaternion.Slerp(main_transform.rotation, rotation, open * (1 - closing))
        local base_fov = shot.main.fieldOfView
        local fov = 58 + wide * 8

        shot.object.transform.position = position
        shot.object.transform.rotation = rotation
        shot.camera.fieldOfView = base_fov + (fov - base_fov) * open * (1 - closing)
        return true
    end)
    if not ok or not active then
        self:stop()
        if not ok then log:warnOnce("review-frame", tostring(active)) end
        return false
    end
    return true
end

function Review:stop()
    local shot = self.shot
    self.shot = nil
    if not shot then return end
    if Lifetime.alive(shot.camera) then pcall(function() shot.camera.enabled = false end) end
    if Lifetime.alive(shot.object) then
        pcall(function() shot.object:SetActive(false) end)
        pcall(U.Object.Destroy, shot.object)
    end
end

return Review
