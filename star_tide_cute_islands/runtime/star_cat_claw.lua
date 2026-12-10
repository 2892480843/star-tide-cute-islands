local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Claw = require("modules.star_cat_claw")
local View = require("runtime.star_cat_claw_view")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Camera = CS.DouyinCameraService
local logger = require("official.core.logger").create("star-cat-claw")
local rules = registry.gameplay.claw
local Runtime = {}
Runtime.__index = Runtime

local function lerp(a,b,t) return a+(b-a)*t end
local function clamp(t) return math.max(0,math.min(1,t)) end
local function smooth(t)
    t=clamp(t)
    return t*t*(3-2*t)
end

local function distance(a,b)
    return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2
end

local function local_position(obj,x,y,z)
    obj.localPosition=U.Vector3(x,y,z)
end

local function require_node(parent,name)
    return assert(parent:Find(name),"Star cat claw is missing "..name)
end

function Runtime.new(station,base,access)
    local model=require_node(station,"星猫抓娃娃机")
    if not model:Find("claw_head") then model=require_node(model,"star_cat_claw") end
    local head=require_node(model,"claw_head")
    local self=setmetatable({
        station=station,model=model,base=base,access=access,head=head,
        cable=require_node(model,"claw_cable"),bridge=require_node(model,"claw_bridge"),
        marker=require_node(model,"claw_aim"),balls={},pets={},
        left=require_node(head,"pinch_left"),right=require_node(head,"pinch_right"),
        started_at=0,status_at=0,
    },Runtime)
    for index=1,rules.pool_size do
        local prize=require_node(model,string.format("prize_%02d",index))
        self.balls[index]=prize
        local id=Claw.species(index)
        self.pets[id]=require_node(prize,"pet")
    end
    self.view=View.new(base,{
        begin=function(now) self:guard(self.enter,now) end,
        grab=function(now) self:guard(self.grab,now) end,
        exit=function(now) self:guard(self.leave,now) end,
        summon=function(now) self:guard(self.summon,now) end,
    })
    self.marker.gameObject:SetActive(false)
    local ok=pcall(function()
        local lamp=Lifetime.keep(U.GameObject("star_cat_display_light"))
        lamp.transform:SetParent(model,false)
        local_position(lamp.transform,0,3.10,-.24)
        local light=lamp:AddComponent(typeof(U.Light))
        light.type,light.range,light.intensity=U.LightType.Point,2.50,.66
        light.color=U.Color(1,.76,.52,1)
    end)
    if not ok then logger:warnOnce("display_light","Cabinet warm emissive trim is active") end
    return self
end

function Runtime:guard(handler,...)
    local ok,error_text=pcall(handler,self,...)
    if not ok then
        logger:warnOnce("interaction",tostring(error_text))
        self:leave(U.Time.realtimeSinceStartup)
        return false
    end
    return true
end

function Runtime:room()
    return self.access.room()
end

function Runtime:notice(text,now)
    self.base:notify(text,now)
end

function Runtime:enter(now)
    if self.session or self.cancel_ticket or not self.access.available() then return end
    local actor=self.access.actor()
    if not actor or not actor.isLocal or not actor:IsGrounded() or not actor:CanMove()
        or distance(actor.position,self.station.position)>rules.radius^2
        or Camera.IsPhotographMode() then return end
    local room=self:room()
    if not room then return self:notice("机器连接中",now) end
    local state,player,stamp,_,room_id,local_preview=room.ReadClawRoom()
    if not state or not stamp or player==nil then return self:notice("机器连接中",now) end
    if state.round then return self:notice("有人正在抓取",now) end
    local profile,writable=self.access.profile()
    if not local_preview and (not writable or not room_id) then
        return self:notice("存档连接中 暂不可抓取",now)
    end
    if self.result or (profile and profile.claw_pending) then
        return self:notice("上一局正在同步",now)
    end
    local fee,reason=Claw.quote(profile,stamp)
    if not fee then
        return self:notice(reason=="missing_coins" and "免费次数用完 需要5星光币" or "背包正在加载",now)
    end
    local ticket=string.format("%d.%d",math.floor(stamp),math.random(1,999999999))
    local session={
        ticket=ticket,player=player,actor=actor,stand=actor.position,
        deadline=now+2.65,next_send=now,x=0,z=0,
        fee=fee=="free" and ("免费剩余 "..reason.." 次") or (fee=="wind" and "疾风星券抵扣" or "本局 5 星光币"),
    }
    self.session=session
    if not local_preview then
        session.room=room_id
        profile.claw_pending={room=room_id,player=player,ticket=ticket,payment=fee=="wind" and "wind" or nil}
        session.saving=self.access.changed(now,true)
        session.deadline=now+6
    end
    self.view:entry(false)
end

function Runtime:open_camera()
    local main=Camera.GetCamera()
    if not Lifetime.alive(main) then return end
    local object=U.GameObject("star_cat_aim_camera")
    self.camera=object
    object:SetActive(false)
    local camera=object:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.depth=main.depth+1
    camera.rect=U.Rect(0,0,1,1)
    camera.orthographic=true
    camera.orthographicSize=2.05
    camera.clearFlags=U.CameraClearFlags.SolidColor
    camera.backgroundColor=U.Color(.25,.20,.36,1)
    camera.nearClipPlane=2.8
    camera.farClipPlane=main.farClipPlane
    local point=self.model:TransformPoint(U.Vector3(0,4.10,-5.28))
    local target=self.model:TransformPoint(U.Vector3(0,1.93,.05))
    object.transform.position=point
    object.transform.rotation=U.Quaternion.LookRotation(
        U.Vector3(target.x-point.x,target.y-point.y,target.z-point.z),U.Vector3.up)
    object:SetActive(true)
end

function Runtime:RestorePlayerControl(session)
    local ok,released=pcall(self.access.release)
    if ok and released and session and session.jump_height then
        -- The shared release checks movement. Verify jump height after it unlocks the actor.
        pcall(function()
            local actor=session.actor
            if math.abs(math.abs(actor.jumpHeight)-session.jump_height)>.005 then
                actor.jumpHeight=session.jump_height
            end
        end)
    end
    pcall(self.view.close,self.view)
    local camera=self.camera
    self.camera=nil
    if Lifetime.alive(camera) then
        pcall(function() camera:SetActive(false) end)
        pcall(U.Object.Destroy,camera)
    end
end

function Runtime:leave(now)
    local session=self.session
    self.session=nil
    self:RestorePlayerControl(session)
    if not session then return end
    if not session.sent then
        local profile=self.access.profile()
        if profile and profile.claw_pending and profile.claw_pending.ticket==session.ticket then
            profile.claw_pending=nil
            self.access.changed(now,true)
        end
        return
    end
    self.cancel_ticket={ticket=session.ticket,player=session.player,room=session.room,until_at=now+2,send_at=now+.28}
    -- Acknowledgement can arrive after the player closes the panel.
    if not session.processed then
        self.claim={ticket=session.ticket,player=session.player,until_at=now+4}
    end
    local room=self:room()
    if room then pcall(room.RequestClaw,"cancel",session.ticket,0,0) end
end

function Runtime:finish(now)
    local session=self.session
    self.session=nil
    self:RestorePlayerControl(session)
    self.status_at=now
end

function Runtime:grab(now)
    local s=self.session
    if not s or not s.locked or s.dropping then return end
    s.dropping,s.next_send=true,now
end

function Runtime:update_session(room,state,stamp,room_id,actor,now,dt,interrupted)
    local s=self.session
    if not s then return end
    local round=state and state.round
    local own=round and round.ticket==s.ticket and round.player==s.player
    if interrupted or (s.room and room_id and room_id~=s.room)
        or actor~=s.actor or not actor or distance(actor.position,s.stand)>1
        or not self.access.available() then
        self:leave(now)
        return
    end
    if s.saving then
        if self.access.saved(s.saving) then
            s.saving,s.deadline=nil,now+2.65
        elseif now>=s.deadline then
            self:leave(now)
            self:notice("存档同步超时 请重试",now)
            return
        else
            return
        end
    end
    if not own then
        if s.locked then
            if state then
                self:finish(now)
            elseif now-s.last_sync>1.6 then
                self:leave(now)
            end
        elseif now>=s.deadline or (round and round.player~=s.player) then
            self:leave(now)
            self:notice(round and "有人正在抓取" or "机器连接超时",now)
        elseif room and state and (not s.room or s.room==room_id) and now>=s.next_send then
            s.sent,s.next_send=true,now+.38
            room.RequestClaw("open",s.ticket,0,0)
        end
        return
    end
    -- A stale room update can leave either phase past its deadline.
    if stamp>=round.until_at+3 then
        self:leave(now)
        return
    end
    if not s.locked then
        local jump_height=actor.jumpHeight
        if not self.access.lock(actor) then
            self:leave(now)
            return
        end
        s.locked,s.jump_height=true,math.abs(jump_height)
        if not self.view:open() then
            self:leave(now)
            return
        end
        local ready,error_text=pcall(self.open_camera,self)
        if not ready then
            logger:warnOnce("camera",tostring(error_text))
            if Lifetime.alive(self.camera) then U.Object.Destroy(self.camera) end
            self.camera=nil
        end
    end
    s.last_sync=now
    local aiming=round.phase=="aim" and stamp<round.until_at and not s.dropping
    if not self.view:render(math.max(0,math.ceil(round.until_at-stamp)),Claw.remaining(state),s.fee,aiming) then
        self:leave(now)
        return
    end
    if aiming then
        local panel=self.view.panel
        local grab=panel.grab.root.transform
        local position,size=grab.anchoredPosition,grab.sizeDelta
        local right_arrow=panel.arrows[#panel.arrows].root.transform
        local min_x=right_arrow.anchoredPosition.x+right_arrow.sizeDelta.x+2
        grab.anchoredPosition=U.Vector2(math.max(min_x,position.x-size.x*.12),position.y+size.y*.12)

        local x,z=self.view:direction()
        s.x=math.max(-rules.limit_x,math.min(rules.limit_x,s.x+x*rules.speed*dt))
        s.z=math.max(-rules.limit_z,math.min(rules.limit_z,s.z+z*rules.speed*dt))
    end
    if round.phase=="aim" and now>=s.next_send then
        s.next_send=now+(s.dropping and .27 or .16)
        room.RequestClaw(s.dropping and "drop" or "move",s.ticket,s.x,s.z)
    end
end

function Runtime:settle(state,now,stamp,room_id)
    local profile,writable=self.access.profile()
    local pending=profile and profile.claw_pending
    local claim=pending or self.session or self.claim
    if not claim or claim.processed then return end
    if pending and not writable then return end
    local same_room=state and (not pending or pending.room==room_id)
    local receipt=same_room and Claw.receipt(state,claim.player,claim.ticket)
    if not receipt then
        if pending and ((same_room and Claw.closed(state,claim.player,claim.ticket))
            or (stamp and Claw.expired(claim.ticket,stamp))) then
            profile.claw_pending=nil
            self.access.changed(now,true)
        end
        return
    end
    local result,reason=Claw.apply(profile,receipt)
    if result or reason=="already_claimed" then
        if pending then profile.claw_pending=nil end
        if self.session and self.session.ticket==claim.ticket then self.session.processed=true end
        self.claim=nil
        local revision=self.access.changed(now,true)
        if not result then return end
        result.revision=writable and revision or nil
        if result.pet then self.latest=result.pet end
        self.result=result
    else
        if not pending then claim.processed=true end
        logger:warnOnce("reward",reason)
        if self.bad_receipt~=claim.ticket then
            self.bad_receipt=claim.ticket
            self:notice("结算未完成 请检查背包",now)
        end
    end
end

function Runtime:paint(state,stamp)
    local round=state.round
    if not round and not self.had_round and self.mask==state.mask then return end
    self.had_round=round~=nil
    local own=round and self.session and self.session.ticket==round.ticket
    local x,z,y,grip=0,0,3.31,0
    local carried,ball_x,ball_y,ball_z
    if round then
        x,z=round.x,round.z
        if round.phase=="aim" and own then x,z=self.session.x,self.session.z end
        if round.phase=="grab" then
            local flight=clamp((stamp-round.grab_at)/rules.grab_seconds)
            local slot=round.slot>0 and rules.slots[round.slot] or nil
            carried=slot and round.slot
            local down=smooth(flight/.29)
            local lift=smooth((flight-.36)/.23)
            local deliver=smooth((flight-.57)/.25)
            local home=smooth((flight-.88)/.12)
            local target_x,target_z=x,z
            if slot then
                target_x,target_z=lerp(x,slot.x,down),lerp(z,slot.z,down)
                target_x,target_z=lerp(target_x,rules.chute.x,deliver),lerp(target_z,rules.chute.z,deliver)
            end
            x,z=lerp(target_x,0,home),lerp(target_z,0,home)
            y=lerp(3.31,1.87,down*(1-lift))
            grip=smooth((flight-.23)/.10)*(1-smooth((flight-.80)/.10))
            if slot then
                local take=smooth((flight-.29)/.07)
                ball_x=lerp(slot.x,x,take)
                ball_y=lerp(slot.y,y-.35,take)
                ball_z=lerp(slot.z,z,take)
                if flight>=.82 then
                    ball_x,ball_z=rules.chute.x,rules.chute.z
                    ball_y=lerp(2.96,.74,clamp((flight-.82)/.095)^1.75)
                end
                if flight>=.915 then
                    local slide=smooth((flight-.915)/.065)
                    ball_x=lerp(ball_x,rules.chute_exit.x,slide)
                    ball_z=lerp(ball_z,rules.chute_exit.z,slide)
                    ball_y=lerp(ball_y,rules.chute_exit.y,slide)+.08*math.sin(math.pi*slide)
                end
                if flight>=.993 then carried=nil end
            end
        end
    end
    local marker=round and round.phase=="aim" or false
    if self.marker.gameObject.activeSelf~=marker then self.marker.gameObject:SetActive(marker) end
    local key=string.format("%.3f %.3f %.3f %.3f",x,y,z,grip)
    if key~=self.claw_pose then
        self.claw_pose=key
        local_position(self.head,x,y,z)
        local_position(self.bridge,x,3.527,0)
        local_position(self.cable,x,(3.47+y)/2,z)
        self.cable.localScale=U.Vector3(1,math.max(.01,3.47-y),1)
        local_position(self.marker,x,1.304,z)
        self.left.localEulerAngles=U.Vector3(0,0,-13+31*grip)
        self.right.localEulerAngles=U.Vector3(0,0,13-31*grip)
    end
    if state.mask~=self.mask or carried or self.carried then
        for i,ball in ipairs(self.balls) do
            local visible=Claw.has_ball(state,i) or i==carried
            if ball.gameObject.activeSelf~=visible then ball.gameObject:SetActive(visible) end
            local slot=rules.slots[i]
            if i==carried then
                local_position(ball,ball_x,ball_y,ball_z)
            elseif i==self.carried then
                local_position(ball,slot.x,slot.y,slot.z)
            end
        end
        self.mask,self.carried=state.mask,carried
    end
end

function Runtime:pet_selection(profile)
    if not profile then return nil end
    if self.latest and Claw.owns(profile,self.latest) then return self.latest end
    if self.pets[profile.active_pet] and Claw.owns(profile,profile.active_pet) then return profile.active_pet end
    for _,id in ipairs(rules.pool_species) do
        if Claw.owns(profile,id) then return id end
    end
end

function Runtime:summon(now)
    if self.session or self.result or not self.access.available() then return end
    local profile=self.access.profile()
    local id=self:pet_selection(profile)
    if not id then return end
    profile.active_pet=profile.active_pet==id and "" or id
    self.access.changed(now,true)
    self.status_at=now
end

function Runtime:remove_pet()
    if Lifetime.alive(self.follower) then U.Object.Destroy(self.follower) end
    self.follower,self.following=nil,nil
end

function Runtime:follow(profile,actor,now,dt)
    local id=profile and profile.active_pet
    local original=id and self.pets[id]
    if not actor or not original or not Claw.owns(profile,id) then
        if self.follower then self:remove_pet() end
        return
    end
    local p=actor.position
    local object=actor.gameObject
    if not Lifetime.alive(object) then return end
    local forward=object.transform.forward
    local side=object.transform.right
    local x,y,z=p.x+side.x*.96-forward.x*.70,p.y+.69+.12*math.sin(now*3.5),
        p.z+side.z*.96-forward.z*.70
    if self.following~=id or not Lifetime.alive(self.follower) then
        self:remove_pet()
        local follower=U.Object.Instantiate(original.gameObject,self.model,false)
        self.follower,self.following=follower,id
        follower.name="star_cat_active_pet"
        follower.transform.position=U.Vector3(x,y,z)
        follower.transform.localScale=U.Vector3(1.76,1.76,1.76)
        follower:SetActive(true)
    end
    local t=self.follower.transform
    local here=t.position
    local dx,dz=x-here.x,z-here.z
    local blend=distance(here,U.Vector3(x,y,z))>81 and 1 or 1-math.exp(-8*dt)
    t.position=U.Vector3(lerp(here.x,x,blend),lerp(here.y,y,blend),lerp(here.z,z,blend))
    if dx*dx+dz*dz>.024 then
        t.rotation=U.Quaternion.LookRotation(U.Vector3(-dx,0,-dz),U.Vector3.up)
    end
end

function Runtime:update(actor,now,interrupted)
    local dt=math.min(.07,math.max(0,now-self.started_at))
    self.started_at=now
    local room=self:room()
    local state,_,stamp,_,room_id
    if room then state,_,stamp,_,room_id=room.ReadClawRoom() end
    if not stamp then state=nil end
    if self.claim and now>=self.claim.until_at then self.claim=nil end
    if stamp then self:settle(state,now,stamp,room_id) end
    self:update_session(room,state,stamp,room_id,actor,now,dt,interrupted)
    if not self.session and self.result then
        local result=self.result
        if not result.revision or self.access.saved(result.revision) then
            if result.pet then
                self:notice((result.owned and "已收录 " or "解锁 ")..registry.items[result.pet].name,now)
            else
                self:notice("差一点 下次再试",now)
            end
            self.result=nil
        elseif not result.reported then
            result.reported=true
            self:notice("抓取结果同步中",now)
        end
    end
    local cancel=self.cancel_ticket
    if cancel then
        local same_room=not cancel.room or cancel.room==room_id
        local closed=state and same_room and (Claw.closed(state,cancel.player,cancel.ticket)
            or (not state.round and Claw.receipt(state,cancel.player,cancel.ticket)))
        if now>=cancel.until_at or closed then
            self.cancel_ticket=nil
        elseif room and same_room and now>=cancel.send_at then
            cancel.send_at=now+.28
            room.RequestClaw("cancel",cancel.ticket,0,0)
        end
    end
    if state then self:paint(state,stamp) end
    local profile=self.access.profile()
    if not self.follow_retry or now>=self.follow_retry then
        local ok,error_text=pcall(self.follow,self,profile,actor,now,dt)
        if not ok then
            self.follow_retry=now+2
            pcall(self.remove_pet,self)
            logger:warnOnce("pet_follow",tostring(error_text))
        end
    end
    if now<self.status_at then return end
    self.status_at=now+.13
    local available=not self.session and self.access.available()
    local near=available and actor and actor:IsGrounded() and distance(actor.position,self.station.position)<=rules.radius^2
    self.view:entry(near and profile~=nil,state and state.round and "有人正在抓取" or "抓一只萌宠")
    local pet=self:pet_selection(profile)
    self.view:pet(pet,pet and pet==profile.active_pet,available and actor~=nil and not self.result)
end

function Runtime:snapshot()
    local room=self:room()
    local state,_,stamp,mode
    if room then state,_,stamp,mode=room.ReadClawRoom() end
    local p,writable=self.access.profile()
    local owned={}
    for _,id in ipairs(rules.pool_species) do
        if Claw.owns(p,id) then
            owned[id]={inventory=p.inventory_map[id],codex=p.codex[id]}
        end
    end
    local s=self.session
    return {ready=state~=nil,mode=mode,persistent=writable,settling=p and (p.claw_pending~=nil or self.result~=nil),
        remaining=state and Claw.remaining(state),active=p and p.active_pet,
        free=p and stamp and PlayerState.claw_remaining(p,Claw.date(stamp)),
        coins=p and p.inventory_map.coin_star,lifetime=p and p.claw_lifetime,pets=owned,
        following=self.following,locked=s and s.locked or false,phase=state and state.round and state.round.phase,
        x=s and s.x,z=s and s.z}
end

function Runtime:stop(now)
    self:leave(now)
    self:remove_pet()
end

return Runtime
