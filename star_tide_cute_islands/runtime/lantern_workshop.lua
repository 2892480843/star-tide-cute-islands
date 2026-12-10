local registry = require("config.world_registry")
local Link = require("modules.world_interconnect")
local PlayerState = require("core.player_state")
local Plaza = require("modules.plaza_craft_and_claw")
local View = require("runtime.lantern_workshop_ui")
local Lifetime = require("runtime.lifetime")
local Claw = require("runtime.star_cat_claw")
local Wish = require("runtime.wish_lantern_stage")
local CatBell = require("runtime.cat_bell_puzzle")
local Fishing = require("runtime.star_sea_fishing")
local Altar = require("runtime.stargazing_altar")
local BadgeRoutes = require("runtime.stargazing_badge_routes")
local ExpansionRewards = require("modules.expansion_e4_rewards")
local scope = require("official.core.runtime_scope").from(self)
local logger = require("official.core.logger").create("lantern-workshop")
local U = CS.UnityEngine
local Actors = CS.DouyinActorService
local Players = CS.DouyinPlayerService
local rules = registry.gameplay.craft
local collect_rules = registry.gameplay.collect

local workshop, profile, plaza, view, control, wish
local claw, cat_bell, fishing, altar, badge_routes, skill_course
local disabled, disposed, focus, previous_frame
local points = {}
local sample_at = 0
local profile_wait_until, loading, profile_retry_at
local can_save, writing, dirty, written, write_at = false, false, 0, 0, 0
local urgent_revision=0
local local_preview=U.Application.isEditor or U.Application.platform==U.RuntimePlatform.WebGLPlayer

local function clock()
    return U.Time.realtimeSinceStartup
end

local function distance_squared(a,b)
    local x,y,z=a.x-b.x,a.y-b.y,a.z-b.z
    return x*x+y*y+z*z
end

local function init_profile(state, persistent)
    if disposed then return end
    loading=false
    local now=clock()
    profile_retry_at=now+3
    if not persistent and not local_preview then
        -- Live progress must start from the loaded account, even if the read fails or times out.
        view:notify("背包正在加载",now)
        return
    end
    if not profile or (persistent and dirty==0 and not control and not plaza.round) then
        profile,plaza,can_save=state,Plaza.new(state),persistent
    end
end

local function begin_loading(now)
    if loading then
        if now>=loading.deadline then
            init_profile(PlayerState.new(loading.id),false)
            logger:warnOnce("store-timeout","Player inventory read timed out")
        end
        return
    end
    if now<(profile_retry_at or 0) or (plaza and (local_preview or can_save or dirty~=0 or control or plaza.round)) then return end
    local player = Players.GetLocalPlayer()
    local id = player and player.playerOpenID
    if type(id)=="string" and id~="" and DouyinNetService and DouyinNetService.isNetworkSettled
        and type(DATASTORE)=="function" then
        local request={ id=id, deadline=now+6 }
        loading=request
        local ok,err=pcall(DATASTORE,function()
            if loading~=request or disposed then return end
            local state,mode=PlayerState.load(id)
            if loading~=request or disposed then return end
            init_profile(state,mode=="loaded" or mode=="new")
            if not can_save then logger:warnOnce("store-read","Runtime inventory status",mode) end
        end)
        if not ok then
            init_profile(PlayerState.new(id),false)
            logger:warnOnce("store-start",err)
        end
    elseif local_preview and now>=profile_wait_until then
        init_profile(PlayerState.new(id),false)
    end
end

local function changed(now, immediate)
    if ExpansionRewards.check_ultimate(profile) and view then
        pcall(function() view:notify("解锁 彩虹流光飞鸢", now) end)
    end
    dirty=dirty+1
    if immediate then
        urgent_revision=dirty
        write_at=now
    elseif write_at<=now then
        write_at=now+.45
    end
    return dirty
end

local function flush(now)
    if not can_save or writing or written==dirty or now<write_at then return end
    writing=true
    local began,err=pcall(DATASTORE,function()
        repeat
            local revision=dirty
            local saved,mode,code=PlayerState.save(profile)
            if not saved then
                if mode=="save_conflict" or mode=="save_not_bound" or mode=="invalid_payload" then
                    can_save=false
                    logger:warnOnce("store-conflict","Inventory save rejected",mode)
                else
                    write_at=clock()+4
                    logger:warnOnce("store-write","Inventory save unavailable",mode,code)
                end
                break
            end
            written=revision
            write_at=clock()+(urgent_revision>revision and 0 or .45)
            -- A write can yield while the controller is disabled. Finish queued changes before returning.
        until not disabled or written==dirty
        writing=false
    end)
    if not began then
        writing,write_at=false,now+4
        logger:warnOnce("store-exception",err)
    end
end

local function notify_skill_control(actor, restored)
    pcall(function()
        local node = U.GameObject.Find("StarlightPlayerSkills")
        local binding = node and node:GetDouyinScript("player_skills.lua")
        local skills = binding and binding.script
        if skills then
            local hook = restored and skills.RestorePlayerControl or skills.OnSkillControlChanged
            if hook then hook(actor) end
        end
    end)
end

local function release_actor(activity)
    if not control or control.activity~=activity then return true end
    local saved=control
    local actor=saved.actor
    local ok,object=pcall(function() return actor.gameObject end)
    if ok and not Lifetime.alive(object) then
        control=nil
        return true
    end
    local speed=pcall(function() actor.speed=saved.speed end)
    local jump=pcall(function() actor.jumpHeight=saved.jump end)
    local unlock=pcall(function() actor:Immobilize(false) end)
    local valid,move=pcall(function() return actor:CanMove() end)
    if speed and jump and unlock and valid and move then
        control=nil
        notify_skill_control(actor, true)
        logger:info("Movement and jump restored")
        return true
    end
    return false
end

local function RestorePlayerControl()
    if view then pcall(function() view:close() end) end
    return release_actor("craft")
end

local function acquire_actor(actor,activity)
    if control or not actor:CanMove() or (activity~="altar" and not actor:IsGrounded()) then return false end
    if altar and not altar.flight:suspend() then return false end
    local speed,jump=actor.speed,actor.jumpHeight
    if type(speed)~="number" or type(jump)~="number" or jump~=jump or speed~=speed
        or math.abs(speed)==math.huge or math.abs(jump)==math.huge then return false end
    control={actor=actor,speed=speed,jump=math.abs(jump),stand=actor.position,activity=activity}
    actor:StopMove()
    actor:Immobilize(true)
    actor.speed,actor.jumpHeight=0,0
    notify_skill_control(actor, false)
    return true
end

local function conclude(result, now)
    RestorePlayerControl()
    if not result then return end
    if result.item then
        changed(now)
        local prefix=result.pity and "保底获得 " or "获得 "
        view:notify(prefix..registry.items[result.item].name.." "..string.upper(result.grade),now)
    elseif result.reason=="missing_materials" then
        view:notify("流光星砂不足 请去采集",now)
    elseif result.reason=="reward_full" then
        view:notify("背包已满",now)
    elseif result.reason=="interrupted" then
        view:notify("本次炼灯已中断",now)
    end
end

local function guarded(call, ...)
    local ok,err=pcall(call,...)
    if not ok then
        logger:warnOnce("workshop-error",err)
        if altar then pcall(altar.interrupt,altar) end
        if fishing then fishing:stop(clock()) end
        if plaza then plaza:finish("interrupted") end
        RestorePlayerControl()
        if claw and control and control.activity=="claw" then
            pcall(claw.leave,claw,clock())
            release_actor("claw")
        end
    end
end

local function grant_badge(id, now, elapsed_ms)
    if not profile or (not can_save and not local_preview) then return false, "not_writable" end
    local fresh = not profile.badges[id]
    local ticket = Link.finished_course(profile)
    if fresh then
        profile.badges[id],profile.codex[id],profile.inventory_map[id]=true,true,1
        Plaza.record(profile,"badges_earned")
    end
    if not fresh and not ticket then return false, "owned" end
    changed(now,true)
    local time=elapsed_ms and ("  %.2f 秒"):format(elapsed_ms/1000) or ""
    local title = fresh and ("获得 "..registry.items[id].name) or "完赛"
    view:notify(title..time..(ticket and "  疾风星券 +1" or ""),now)
    return true
end

local function init_altar(anchors)
    local wrapper=self.transform:Find("stargazing_altar")
    if not wrapper then return end
    local root=wrapper:Find("Observatory") or wrapper
    local whale=self.transform:Find("star_cloud_whale")
    local kite=self.transform:Find("StarlightKite")
    if not whale or not kite then error("Observatory whale or star kite is missing") end
    badge_routes=BadgeRoutes.new(anchors,function()
        local course=scope and scope:GetScript("parkour_course.lua")
        return course and course.CourseSnapshot and course.CourseSnapshot()
    end,grant_badge,function(message,now) view:notify(message,now) end)
    altar=Altar.new(root,whale,kite,view,{
        actor=function() return Actors.GetLocalActor() end,
        available=function()
            return not disabled and not control and (not claw or not claw.session)
                and not badge_routes:busy() and not CS.DouyinCameraService.IsPhotographMode()
        end,
        lock=function(actor) return acquire_actor(actor,"altar") end,
        release=function() return release_actor("altar") end,
        profile=function() return profile,can_save end,
        preview=local_preview,
        changed=function(now) changed(now,true) end,
        record=function(event)
            Plaza.record(profile,event)
            return Link.whale_finished(profile)
        end,
        notice=function(message,now) view:notify(message,now) end,
    })
end

local function activate(now)
    if disabled or not plaza or control or plaza.round then return end
    local actor=Actors.GetLocalActor()
    if not actor or not actor.isLocal or not actor:IsGrounded() or not actor:CanMove()
        or distance_squared(actor.position,workshop.position)>rules.radius^2 then return end
    local ready,reason=plaza:begin(now)
    if not ready then
        conclude({reason=reason},now)
        return
    end
    if not acquire_actor(actor,"craft") or not view:open() then
        conclude(plaza:finish("interrupted"),now)
        return
    end
    plaza.round.start=clock()
    plaza.round.deadline=plaza.round.start+rules.seconds
end

local function tap(now)
    if not plaza then return end
    local result=plaza:tap(now)
    if result then conclude(result,now) end
end

local function auxiliary(id,now)
    if not plaza then return end
    local result,reason=plaza:toggle_auxiliary(id,now)
    if not result and reason=="ingredient_unavailable" then view:notify("辅料不足",now) end
end

local function leave(now)
    if plaza then conclude(plaza:finish("exited"),now) end
end

function Start()
    guarded(function()
        local anchors=self.transform:Find("world_anchors")
        workshop=anchors and anchors:Find("craft_station/百工炼灯坊")
        if not workshop then
            disabled=true
            logger:warnOnce("no-forge","Workshop anchor or model missing")
            return
        end
        for _, spec in ipairs(registry.collect_points) do
            local anchor=anchors:Find(spec.id)
            local prop=anchor and anchor:Find("material_pickup")
            if prop then points[#points+1]={ id=spec.item, transform=anchor, object=prop.gameObject } end
        end
        view=View.new({
            begin=function(time) guarded(activate,time) end,
            tap=function(time) guarded(tap,time) end,
            exit=function(time) guarded(leave,time) end,
            auxiliary=function(id,time) guarded(auxiliary,id,time) end,
        })
        profile_wait_until=clock()+3
        focus=U.Application.isFocused
        local station=anchors:Find("claw_station")
        if station then
            local ok,value=pcall(Claw.new,station,view,{
                actor=function() return Actors.GetLocalActor() end,
                available=function() return not disabled and (not control or control.activity=="claw") end,
                lock=function(actor) return acquire_actor(actor,"claw") end,
                release=function() return release_actor("claw") end,
                profile=function() return profile,can_save end,
                changed=changed,
                saved=function(revision) return can_save and written>=revision end,
                room=function()
                    local script=self.gameObject:GetDouyinScript("star_cat_claw_room.lua")
                    return script and script.script
                end,
            })
            if ok then claw=value else logger:warnOnce("claw-init",value) end
        end
        local wish_station=anchors:Find("wish_station")
        if wish_station and wish_station:Find("祈愿天灯台") then
            local ok,value=pcall(Wish.new,wish_station,view,{
                actor=function() return Actors.GetLocalActor() end,
                available=function() return not disabled and not control and (not claw or not claw.session) end,
                profile=function() return profile,can_save end,
                record=function() Plaza.record(profile,"lantern_launched") end,
                changed=changed,
                saved=function(revision) return can_save and written>=revision end,
                room=function()
                    local binding=self.gameObject:GetDouyinScript("wish_lantern_room.lua")
                    return binding and binding.script
                end,
            })
            if ok then wish=value else logger:warnOnce("wish-init",value) end
        end
        local west = self.transform:Find("west_cat_bell")
        if west then
            local ok, value = pcall(CatBell.new, west, {
                profile = function() return profile end,
                writable = function() return can_save end,
                preview = local_preview,
                changed = changed,
                saved = function(revision) return can_save and written >= revision end,
                record = function() Plaza.record(profile, "badges_earned") end,
                notice = function(message, now) view:notify(message, now) end,
            })
            if ok then cat_bell = value else logger:warnOnce("cat-bell-init", value) end
        end
        local dock = self.transform:Find("star_sea_fishing_dock")
        if dock then
            local ok, value = pcall(Fishing.new, anchors, dock, view, {
                actor = function() return Actors.GetLocalActor() end,
                available = function()
                    return not disabled and (not control or control.activity == "fishing")
                        and (not claw or not claw.session) and (not badge_routes or not badge_routes:busy())
                end,
                lock = function(actor) return acquire_actor(actor, "fishing") end,
                release = function() return release_actor("fishing") end,
                profile = function() return profile, can_save end,
                preview = local_preview,
                changed = changed,
                record_badge = function() Plaza.record(profile, "badges_earned") end,
            })
            if ok then fishing = value else logger:warnOnce("fishing-init", value) end
        end
        local ready, err = pcall(init_altar,anchors)
        if not ready then logger:warnOnce("altar-init",err) end
    end)
end

local function update_pickups(actor,now)
    local position=actor.position
    for _,point in ipairs(points) do
        if point.respawn and now>=point.respawn then
            point.respawn=nil
            point.object:SetActive(true)
        end
        if not point.respawn and distance_squared(position,point.transform.position)<=collect_rules.radius^2
            and plaza:collect(point.id) then
            point.respawn=now+collect_rules.respawn_seconds
            point.object:SetActive(false)
            changed(now)
            view:notify("采集  "..registry.items[point.id].name.."  +1",now)
        end
    end
end

function GetWorkshopSnapshot()
    if not profile then return nil end
    local counts={}
    for id,value in pairs(profile.inventory_map) do counts[id]=value end
    return {
        inventory=counts, quest_step=profile.quest_step, misses=profile.crafts_without_badge,
        round=plaza:view(clock()), persistent=can_save, locked=control~=nil,
    }
end

function GetExpansionProfile(actor)
    if disabled or not actor or actor ~= Actors.GetLocalActor() or not actor.isLocal then return end
    return profile, can_save, local_preview
end

function GetPlayerSkillState(actor)
    if disabled or not actor or actor ~= Actors.GetLocalActor() or not actor.isLocal then return end
    local activity = control and control.actor == actor and control.activity
    if not activity and badge_routes and badge_routes.actor == actor and badge_routes.lap then
        activity = "race"
    end
    if not activity then
        if not skill_course then
            local binding = self.gameObject:GetDouyinScript("parkour_course.lua")
            skill_course = binding and binding.script
        end
        local course = skill_course and skill_course.CourseSnapshot and skill_course.CourseSnapshot()
        if course and course.active then activity = "parkour" end
    end
    return activity, PlayerState.GetUnlockedBadgeCount(profile)
end

function CommitExpansionProfile(actor, edit)
    if type(edit) ~= "function" then return nil, "profile" end
    local state, writable, preview = GetExpansionProfile(actor)
    if not state or not (writable or preview) then return nil, "profile" end
    local result, reason = edit(state)
    if result then changed(clock(), true) end
    return result, reason
end

function ReplayInterconnectWhale(actor)
    local state, writable, preview = GetExpansionProfile(actor)
    if not state or not (writable or preview) or Link.journal(state) ~= 8 or not altar then return false end
    if not actor:IsGrounded() or distance_squared(actor.position,altar.root.position) > 7^2 then return false end
    return altar:replay(actor,clock())
end

function GetClawSnapshot()
    return claw and claw:snapshot()
end

local function update()
    if disabled or not view then return end
    local now=clock()
    local actor=Actors.GetLocalActor()
    local focused=U.Application.isFocused
    local focus_lost=focus and not focused
    local suspended=previous_frame and now-previous_frame>1.8
    focus,previous_frame=focused,now
    view:expire_notice(now)
    begin_loading(now)
    if not plaza then return end
    if plaza.round then
        if focus_lost or suspended or not control or actor~=control.actor
            or distance_squared(actor.position,control.stand)>1 then
            conclude(plaza:finish("interrupted"),now)
        else
            local result=plaza:tick(now)
            if result then
                conclude(result,now)
            elseif not view:render(plaza:view(now),{
                PlayerState.quantity(profile,"mat_cloud_sugar"),
                PlayerState.quantity(profile,"mat_celadon_star"),
                Link.fruit_count(profile),
            }) then
                conclude(plaza:finish("interrupted"),now)
            end
        end
    elseif control and control.activity=="craft" then
        RestorePlayerControl()
    end
    if claw then claw:guard(claw.update,actor,now,focus_lost or suspended) end
    if control and control.activity=="claw" and (not claw or not claw.session) then release_actor("claw") end
    if wish then wish:guard(wish.update,actor,now,focus_lost or suspended) end
    if fishing then fishing:guard(fishing.update, actor, now, focus_lost or suspended) end
    if control and control.activity == "fishing" and (not fishing or not fishing.session) then
        release_actor("fishing")
    end
    if cat_bell and not control then
        local ok, error_text = pcall(cat_bell.update, cat_bell, actor, now)
        if not ok then logger:warnOnce("cat-bell-update", error_text) end
    end
    if badge_routes then
        local was_racing = badge_routes.lap ~= nil
        badge_routes:update(actor,focused and not suspended and not control,now)
        if was_racing ~= (badge_routes.lap ~= nil) then notify_skill_control(actor, was_racing) end
    end
    if altar then altar:guard(altar.update,actor,now,not focused or suspended) end
    if now>=sample_at then
        sample_at=now+.095
        local eligible=not control and actor and actor.isLocal and actor:IsGrounded()
        if eligible then update_pickups(actor,now) end
        local near=eligible and distance_squared(actor.position,workshop.position)<=rules.radius^2
        view:prompt_at_forge(near,PlayerState.quantity(profile,"mat_starsand"))
    end
    flush(now)
end

function Update()
    guarded(update)
end

function LateUpdate()
    if wish then wish:guard(wish.late_update) end
end

function GetWishSnapshot()
    return wish and wish:snapshot()
end

function GetCatBellPuzzleSnapshot()
    return cat_bell and cat_bell:snapshot()
end

function GetFishingSnapshot()
    return fishing and fishing:snapshot()
end

function GetStargazingAltarSnapshot()
    return altar and altar:snapshot(clock())
end

function OnActorDespawned(actor)
    local local_actor = actor and ((control and actor==control.actor) or actor.isLocal)
    if fishing and local_actor then fishing:stop(clock()) end
    if local_actor then
        if badge_routes then pcall(badge_routes.reset, badge_routes) end
        if altar then pcall(altar.guard, altar, altar.interrupt) end
    end
    if cat_bell and local_actor then pcall(cat_bell.stop_audio, cat_bell) end
    if wish and local_actor then wish:guard(wish.interrupt) end
    if control and actor==control.actor then
        if control.activity=="claw" and claw then
            claw:stop(clock())
        elseif control.activity == "fishing" then
            release_actor("fishing")
        elseif control.activity == "altar" then
            release_actor("altar")
        else
            if plaza then plaza:finish("interrupted") end
            RestorePlayerControl()
        end
    end
end

function OnEnable()
    disabled=false
    if view then view.root:SetActive(true) end
end

function OnDisable()
    disabled=true
    if fishing then fishing:stop(clock()) end
    release_actor("fishing")
    if badge_routes then pcall(badge_routes.reset, badge_routes) end
    if altar then pcall(altar.guard, altar, altar.interrupt) end
    if cat_bell then pcall(cat_bell.stop_audio, cat_bell) end
    if wish then wish:guard(wish.interrupt) end
    if plaza then plaza:finish("interrupted") end
    if claw then pcall(claw.stop,claw,clock()) end
    release_actor("claw")
    RestorePlayerControl()
    if control then RestorePlayerControl() end
    if view then view.root:SetActive(false) end
    write_at=0
    pcall(flush,clock())
end

function OnDestroy()
    OnDisable()
    disposed=true
    if fishing then pcall(fishing.view.destroy, fishing.view) end
    if altar then altar:guard(altar.destroy) end
    Lifetime.dispose()
end
