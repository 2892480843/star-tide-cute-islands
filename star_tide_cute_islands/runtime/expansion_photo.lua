local World = require("runtime.expansion_world")
local Hud = require("runtime.expansion_hud")
local Lifetime = require("runtime.lifetime")
local U, UI, Cameras = CS.UnityEngine, CS.DouyinUIService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion

local Photo = {}
Photo.__index = Photo

function Photo.new()
    return setmetatable({}, Photo)
end

local function hide_hud(owner, defer)
    local game = UI.HideUI()
    if game then defer(function() UI.ShowUI(game) end) end
    local native = UI.HideNativeUI()
    if native then defer(function() UI.ShowNativeUI(native) end) end
    local canvases = U.Object.FindObjectsOfType(typeof(U.Canvas))
    for i = 0, canvases.Length - 1 do
        local canvas = canvases[i]
        if canvas.gameObject ~= owner and canvas.enabled then
            canvas.enabled = false
            defer(function() if Lifetime.alive(canvas) then canvas.enabled = true end end)
        end
    end
end

local function create_view(main, focus, eye, key, defer)
    local object = U.GameObject(key)
    defer(function()
        if Lifetime.alive(object) then object:SetActive(false); U.Object.Destroy(object) end
    end)
    object:SetActive(false)
    local camera = object:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.targetTexture = nil
    camera.depth, camera.orthographic = main.depth + 1, false
    camera.nearClipPlane, camera.fieldOfView = .12, 54
    object.transform.position = eye
    object.transform.rotation = Q.LookRotation(focus - eye, V.up)
    object:SetActive(true)
    defer(function() if Lifetime.alive(main) then main.enabled = true end end)
    main.enabled = false
end

function Photo:open(actor, aim, offset, owner, key)
    if self.shot or not World.can_act(actor) or not Lifetime.alive(owner) then return false end
    local main = Cameras.GetCamera()
    if not Lifetime.alive(main) or not main.enabled then return false end
    local subject = actor.position + V(0, 1.12, 0)
    local focus = V.Lerp(subject, aim, .28)
    local eye = subject + offset
    if (focus - eye).sqrMagnitude < .25 then return false end
    local shot = { actor = actor, key = key, releases = {} }
    self.shot = shot
    local function defer(release) shot.releases[#shot.releases+1] = release end
    local ok = pcall(function()
        local rotation, player = actor.rotation, actor.gameObject
        actor:StopMove()
        defer(function() if Lifetime.alive(player) then actor:Immobilize(false) end end)
        actor:Immobilize(true)
        defer(function() if Lifetime.alive(player) then actor.rotation = rotation end end)
        local face = eye - subject
        actor.rotation = Q.LookRotation(V(face.x, 0, face.z), V.up)
        create_view(main, focus, eye, key, defer)
        hide_hud(owner, defer)
    end)
    if not ok then self:close() end
    return ok
end

function Photo:is_open()
    return self.shot ~= nil
end

function Photo:draw(hud, screen)
    local shot = self.shot
    if not shot then return end
    if not screen or U.Input.GetKeyDown(U.KeyCode.Escape) then self:close(); return end
    hud:button("E4LeavePhoto_"..shot.key, "退出留影", screen.left, screen.top, 114, 56, Hud.peach,
        function() self:close() end,"close")
end

function Photo:close()
    local shot = self.shot
    if not shot then return true end
    for i = #shot.releases, 1, -1 do
        if pcall(shot.releases[i]) then table.remove(shot.releases, i) end
    end
    if #shot.releases == 0 then
        self.shot = nil
        return true
    end
    return false
end

return Photo
