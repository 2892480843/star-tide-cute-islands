local registry = require("config.world_registry")
local U = CS.UnityEngine
local UI = CS.DouyinUIService
local Camera = CS.DouyinCameraService

local Photo = {}
Photo.__index = Photo

function Photo.new()
    return setmetatable({}, Photo)
end

function Photo:restore()
    if not self.releases then return end
    local all_done = true
    for i = #self.releases, 1, -1 do
        local release = self.releases[i]
        if release then
            if pcall(release) then self.releases[i] = false else all_done = false end
        end
    end
    if all_done then
        self.releases, self.actor, self.spot = nil, nil, nil
    end
end

function Photo:finish_camera_restore(now, actor)
    local pending = self.pending_camera
    if self.releases or not pending or now < pending.at then return end
    self.pending_camera = nil
    if actor == pending.actor and now <= pending.at + 0.22 and Camera.GetCamera() == pending.camera
        and not Camera.IsPhotographMode() then
        Camera.SetYaw(pending.yaw)
        Camera.SetPitch(pending.pitch)
    end
end

function Photo:begin(actor, spot)
    if self.releases or not actor or not actor:CanMove() then return false end
    self.pending_camera = nil
    local releases = {}
    self.releases, self.actor, self.spot = releases, actor, spot
    local function reset(action)
        releases[#releases + 1] = action
    end
    local ok = pcall(function()
        for _, name in ipairs({ "star_tide_hud", "star_tide_explore_ui", "star_tide_altar_ui", "star_tide_wish_ui" }) do
            local object = U.GameObject.Find(name)
            if object then
                local canvas = object:GetComponent(typeof(U.Canvas))
                local rays = object:GetComponent(typeof(U.UI.GraphicRaycaster))
                local canvas_was_on, ray_was_on = canvas.enabled, rays.enabled
                reset(function()
                    if object then canvas.enabled, rays.enabled = canvas_was_on, ray_was_on end
                end)
                canvas.enabled, rays.enabled = false, false
            end
        end
        local game_layer = UI.HideUI()
        if game_layer then reset(function() UI.ShowUI(game_layer) end) end
        local native_layer = UI.HideNativeUI()
        if native_layer then reset(function() UI.ShowNativeUI(native_layer) end) end
        if spot then
            local camera = Camera.GetCamera()
            local previous_yaw, previous_pitch, fov = Camera.GetYaw(), Camera.GetPitch(), camera.fieldOfView
            reset(function()
                if Camera.GetCamera() ~= camera then return end
                if spot == 2 or spot == 3 then Camera.SetOffset(U.Vector3.zero) end
                Camera.SetYaw(previous_yaw)
                Camera.SetPitch(previous_pitch)
                camera.fieldOfView = fov
                if spot == 2 then
                    -- The native camera can reapply its photo yaw while the offset settles.
                    self.pending_camera = { actor = actor, camera = camera, yaw = previous_yaw,
                        pitch = previous_pitch, at = U.Time.realtimeSinceStartup + 0.18 }
                end
            end)
            local point, target = actor.position, registry.photo_spots[spot].target
            local dx, dz = target.x - point.x, target.z - point.z
            Camera.SetYaw(math.deg(math.atan(dx, dz)))
            if spot == 2 then
                Camera.SetOffset(U.Vector3(0, 0.70, -2.70))
                Camera.SetPitch(-7)
            elseif spot == 3 then
                -- Back away and look down over the balcony rail so both players fit in frame.
                Camera.SetOffset(U.Vector3(0, 1.55, -3.2))
                Camera.SetPitch(14)
            else
                Camera.SetPitch(math.deg(math.atan(point.y + 1.15 - target.y, math.max(1, math.sqrt(dx^2 + dz^2)))))
            end
            camera.fieldOfView = 64
        end
    end)
    if not ok then
        self:restore()
        return false
    end
    return true
end

return Photo
