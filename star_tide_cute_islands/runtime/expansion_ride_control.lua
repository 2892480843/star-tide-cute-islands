local World = require("runtime.expansion_world")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local UI, Camera = CS.DouyinUIService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion
local Control = {}
Control.__index = Control

function Control.new()
    return setmetatable({},Control)
end

function Control:lock(actor, seat)
    if self.rider or not World.can_act(actor) or not Lifetime.alive(seat) then return false end
    local object = actor.gameObject
    local state = { actor=actor, object=object, seat=seat, rotation=actor.rotation, colliders={} }
    self.rider = state
    return pcall(function()
        actor:StopMove()
        state.locked = true
        actor:Immobilize(true)
        local colliders = object:GetComponents(typeof(U.Collider))
        for i=0,colliders.Length-1 do
            local collider=colliders[i]
            if collider.enabled and not collider.isTrigger then
                state.colliders[#state.colliders+1]=collider
                collider.enabled=false
            end
        end
        assert(self:follow(),"seat vanished")
    end)
end

function Control:follow()
    local state=self.rider
    if not state or not Lifetime.alive(state.object) or not Lifetime.alive(state.seat) then return false end
    -- The actor controller owns this pose even while movement is disabled.
    state.actor.position=state.seat:TransformPoint(V(0,.08,0))
    state.actor.rotation=state.seat.rotation
    return true
end

function Control:open_camera()
    if self.shot then return end
    local main = assert(Camera.GetCamera(),"coaster needs the player camera")
    local object = U.GameObject("E3CoasterCamera")
    self.shot = { object=object, main=main, was_on=main.enabled }
    object:SetActive(false)
    local lens=object:AddComponent(typeof(U.Camera))
    lens:CopyFrom(main)
    lens.depth,lens.orthographic=main.depth+1,false
    lens.targetTexture=nil
    lens.nearClipPlane,lens.farClipPlane=.12,math.max(600,main.farClipPlane)
    self.shot.lens=lens
end

function Control:camera_pose(position, ahead, speed)
    local shot=self.shot
    if not shot then return end
    local delta=(ahead-position).normalized
    local up=V.up
    shot.lens.transform.position=position-delta*4.2+up*2.5
    shot.lens.transform.rotation=Q.LookRotation(delta*7+up*.75, up)
    shot.lens.fieldOfView=59+math.min(15,speed*1.6)
    if not shot.object.activeSelf then
        shot.object:SetActive(true)
        if shot.was_on then shot.main.enabled=false end
    end
end

function Control:stop_photo()
    local photo=self.photo
    self.photo=nil
    if not photo then return end
    if photo.native then pcall(UI.ShowNativeUI,photo.native) end
    if photo.game then pcall(UI.ShowUI,photo.game) end
    for _, canvas in ipairs(photo.canvases) do
        if Lifetime.alive(canvas) then pcall(function() canvas.enabled=true end) end
    end
end

function Control:photograph(hud)
    if self.photo or not self.shot then return end
    local photo={canvases={}}
    self.photo=photo
    local ok=pcall(function()
        photo.game=UI.HideUI()
        photo.native=UI.HideNativeUI()
        local canvases=U.Object.FindObjectsOfType(typeof(U.Canvas))
        for i=0,canvases.Length-1 do
            local canvas=canvases[i]
            if canvas.gameObject~=hud and canvas.enabled and canvas.renderMode~=U.RenderMode.WorldSpace then
                photo.canvases[#photo.canvases+1]=canvas
                canvas.enabled=false
            end
        end
    end)
    if not ok then self:stop_photo() end
end

function Control:RestorePlayerControl(actor, landing)
    local state=self.rider
    if not state or state.actor~=actor then return true end
    self:stop_photo()
    local shot=self.shot
    self.shot=nil
    if shot then
        if shot.was_on then pcall(function() shot.main.enabled=true end) end
        pcall(function() shot.object:SetActive(false) end)
        pcall(U.Object.Destroy,shot.object)
    end
    if not Lifetime.alive(state.object) then self.rider=nil; return true end

    for i=#state.colliders,1,-1 do
        local collider=state.colliders[i]
        if not Lifetime.alive(collider) or pcall(function() collider.enabled=true end) then table.remove(state.colliders,i) end
    end
    if state.locked and pcall(function() actor:Immobilize(false) end) then state.locked=false end
    if landing and not state.locked and not state.landed then
        state.landed=pcall(function() actor:Teleport(landing,state.rotation) end)
    end
    if (not landing or state.landed) and not state.locked and #state.colliders==0 then
        self.rider=nil
        return true
    end
    return false
end

return Control
