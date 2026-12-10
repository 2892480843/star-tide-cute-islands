local Room = require("modules.wish_lantern_room")
local Link = require("modules.world_interconnect")
local PlayerState = require("core.player_state")
local View = require("runtime.wish_lantern_view")
local Fx = require("runtime.wish_lantern_fx")
local Pose = require("runtime.wish_pose")
local U = CS.UnityEngine
local Camera, Players, UI = CS.DouyinCameraService, CS.DouyinPlayerService, CS.DouyinUIService
local IS_PREVIEW = U.Application.isEditor or U.Application.platform == U.RuntimePlatform.WebGLPlayer
local logger = require("official.core.logger").create("wish-stage")
local Stage = {}
Stage.__index = Stage

local function distance_squared(a,b)
    return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2
end

local function actor_for(id)
    local player = Players.GetPlayer(id)
    return player and player:GetActor()
end

function Stage.new(station,base,access)
    local self = setmetatable({station=station,base=base,access=access,pose=Pose.new()},Stage)
    self.fx = Fx.new(station,base.text_texture)
    self.view = View.new(base,{
        open=function(now) self:guard(self.open,now) end,
        close=function(now) self:guard(self.close,now) end,
        lantern=function(i) self.variant=i end,
        fortune=function(i) self.fortune=i end,
        release=function(now) self:guard(self.release,now) end,
        photo=function(now) self:guard(self.photo,now) end,
        exit_photo=function() self:stop_photo() end,
    })
    logger:info("Wish stage ready")
    return self
end

function Stage:guard(method,...)
    local ok,err = pcall(method,self,...)
    if not ok then
        pcall(self.interrupt,self)
        logger:warnOnce("wish-stage",tostring(err))
    end
end

function Stage:near(actor)
    return actor and actor.isLocal and actor:CanMove() and actor:IsGrounded()
        and self.access.available() and U.Application.isFocused
        and distance_squared(actor.position,self.station.position)<=Room.rules.radius^2
end

function Stage:open(now)
    if not self:near(self.access.actor()) or Camera.IsPhotographMode() then return end
    local profile = self.access.profile()
    if not profile then return self.base:notify("背包正在加载",now) end
    self.picking,self.variant,self.fortune = true,nil,nil
    for i,id in ipairs(Room.lantern_ids) do
        if PlayerState.quantity(profile,id)>0 then self.variant=i; break end
    end
end

function Stage:close(now)
    self.picking = false
    local profile = self.access.profile()
    local pending = profile and profile.wish_pending
    if pending and pending == self.reserved and self.sent ~= pending.ticket then
        profile.wish_pending,self.reserved = nil,nil
        self.access.changed(now,true)
    end
    self.view.panel:SetActive(false)
end

function Stage:release(now)
    local actor = self.access.actor()
    if not self.picking or not self:near(actor) or not self.variant or not self.fortune then return end
    local profile,writable = self.access.profile()
    local host = self.access.room()
    local room,id,_,stamp,preview
    if host then room,id,_,stamp,preview = host.ReadWishRoom() end
    if not profile or not room or not (writable or preview) then
        return self.base:notify("房间或存档同步中",now)
    end
    local pending,reason = Room.reserve(profile,id,self.variant,self.fortune,stamp)
    if not pending then
        if reason=="full" then self.base:notify("星光币余额已满",now) end
        return
    end
    self.reserved,self.saved_rev,self.retry_at,self.sent = pending,self.access.changed(now,true),now,nil
end

function Stage:reconcile(profile,writable,host,room,id,shared,preview,actor,now)
    local pending = profile.wish_pending
    if not pending or not (writable or preview) then return end
    local result = Room.settle(profile,room,id,shared)
    if result then
        self.reserved,self.sent,self.retry_at = nil,nil,nil
        if result=="accepted" then
            self.access.record()
            self.quick_until,self.picking = now+Room.rules.photo_seconds,false
            self.base:notify("天灯已放飞  星光币 +10",now)
        else
            self.base:notify("放飞未确认  天灯仍在背包",now)
        end
        self.access.changed(now,true)
        return
    end
    local durable = self.reserved ~= pending or self.access.saved(self.saved_rev) or (preview and not writable)
    if durable and now >= (self.retry_at or 0) and self:near(actor) and Room.can_send(pending,id,shared) then
        self.retry_at = now+.76
        if host.SendWish(pending.ticket,pending.variant,pending.wish) then self.sent=pending.ticket end
    end
end

function Stage:photo_camera()
    local shot = self.shot
    shot.uses_native = false
    local main = assert(Camera.GetCamera(),"Main camera unavailable")
    local model = assert(self.station:Find("祈愿天灯台"),"Wish stage model unavailable")
    local object = U.GameObject("wish_photo_camera")
    shot.object = object
    object:SetActive(false)
    local camera = object:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.depth,camera.fieldOfView = main.depth+1,54
    camera.rect = U.Rect(0,0,1,1)
    local v = U.Vector3
    local start = model:TransformPoint(v(-5.8,5.1,-12))
    local target = model:TransformPoint(v(0,2,1))
    object.transform.position = start
    object.transform.rotation = U.Quaternion.LookRotation(target-start,v.up)
    object:SetActive(true)
    self.fx.photo_camera = camera
    shot.ui = UI.HideUI()
    shot.native_ui = UI.HideNativeUI()
end

function Stage:photo(now)
    if self.shot or now >= (self.quick_until or 0) or not self.access.available()
        or Camera.IsPhotographMode() or not U.Application.isFocused then return end
    local actor = self.access.actor()
    if not actor or not actor:CanMove() then return end
    self.quick_until,self.shot = nil,{actor=actor,asked=now}
    if IS_PREVIEW then
        self:photo_camera()
    else
        self.shot.uses_native = pcall(Camera.StartPhotograph)
        if not self.shot.uses_native then self:photo_camera() end
    end
end

function Stage:stop_photo()
    local shot = self.shot
    if not shot then return end
    local restored = true
    if shot.uses_native then
        shot.uses_native = not pcall(Camera.StopPhotograph)
        restored = not shot.uses_native
    end
    if shot.object then
        pcall(function() shot.object:SetActive(false) end)
        pcall(U.Object.Destroy,shot.object)
        shot.object,self.fx.photo_camera = nil,nil
    end
    if shot.native_ui then
        if pcall(UI.ShowNativeUI,shot.native_ui) then shot.native_ui=nil else restored=false end
    end
    if shot.ui then
        if pcall(UI.ShowUI,shot.ui) then shot.ui=nil else restored=false end
    end
    if restored then self.shot=nil end
end

function Stage:interrupt()
    self:close(U.Time.realtimeSinceStartup)
    self.quick_until = nil
    self:stop_photo()
    self.pose:reset()
    self.view:hide()
    if self.rendering then
        self.fx:hide()
        self.rendering = false
    end
end

function Stage:late_update()
    self.pose:update()
end

function Stage:update(actor,now,interrupted)
    local profile,writable = self.access.profile()
    local host = self.access.room()
    local room,id,shared,stamp,preview
    if host then room,id,shared,stamp,preview = host.ReadWishRoom() end
    local lost_room = self.room_ready and not room
    self.count,self.room_ready,self.shared_time = room and room.count or 0, room~=nil, shared
    local focused = U.Application.isFocused
    if interrupted or lost_room or not focused and (self.picking or self.shot) then
        self:interrupt()
        if interrupted then return end
    end
    local near = self:near(actor) == true and not Camera.IsPhotographMode()
    if self.picking and not near then self:close(now) end
    local shot = self.shot
    if shot then
        if shot.actor~=actor or not self.access.available() then
            self:stop_photo()
        elseif shot.uses_native then
            if Camera.IsPhotographMode() then
                shot.native_open = true
            elseif shot.native_open then
                self:stop_photo()
            elseif now>shot.asked+.45 then
                pcall(Camera.StopPhotograph)
                self:photo_camera()
            end
        end
    end
    if profile and room then self:reconcile(profile,writable,host,room,id,shared,preview,actor,now) end
    if now < (self.next_frame or 0) then return end
    self.next_frame = now+.05

    local announce = false
    if room then
        if not self.rendering then self.fx.root:SetActive(true); self.rendering=true end
        self.fx:lantern_frame(room,shared,actor_for,self.pose)
        self.fx:fireworks(room.waves,shared)
        local gained = self.fx:coin_frame(room,shared,id,actor,profile,function(wave,index,island)
            if not self.access.available() or not (writable or preview) then return false end
            if island == 1 then return Room.collect(profile,id,wave,index,shared) end
            return Link.collect_rain(profile,id,wave,island,index,shared)
        end)
        if gained>0 then
            self.access.changed(now,true)
            self.base:notify("拾取星光币  +"..gained,now)
        end
        local wave = room.waves[#room.waves]
        announce = wave and shared>=wave[2] and shared<wave[2]+3.2 or false
    end

    local counts,sum = {},0
    if self.picking then
        for i,item in ipairs(Room.lantern_ids) do
            counts[i]=PlayerState.quantity(profile,item)
            sum=sum+counts[i]
        end
    end
    local ready = room and (writable or preview) and profile~=nil
    self.view:layout({
        near=near,open=self.picking,photo=self.shot~=nil,
        quick=focused and self.access.available() and (self.quick_until or 0)-now or 0,announce=announce,
        ready=ready,waiting=profile and profile.wish_pending~=nil,empty=sum==0,
        progress=self.count%Room.rules.threshold,counts=counts,
        variant=self.variant,fortune=self.fortune,
        can_release=ready and self.variant and self.fortune and (counts[self.variant] or 0)>0,
    })
end

function Stage:snapshot()
    return { count=self.count, ready=self.room_ready, open=self.picking==true,
        server_time=self.shared_time, photo=self.shot~=nil, quick_until=self.quick_until }
end

return Stage
