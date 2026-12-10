local Registry = require("config.world_registry")
local Hud = require("runtime.expansion_hud")
local ToyUI = require("ui.toy_ui_kit")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Actors, Camera = CS.DouyinActorService, CS.DouyinCameraService

local Skills = {}
Skills.__index = Skills

local TARGET = 58
local STRIDE = TARGET*1.15
local HALF_GRID = (TARGET+STRIDE)/2
local art = {
    skill_star_dash = {tone="accent",icon="dash",label="冲刺"},
    skill_cloud_pad = {tone="neutral",icon="cloud",label="云垫"},
    skill_magnet_pulse = {tone="primary",icon="magnet",label="磁吸"},
    skill_star_bubble = {tone="peach",icon="bubble",label="泡泡"},
}

local function fit(screen)
    if not screen then return end
    local min_x = math.max(screen.left,screen.width*.22+2)+HALF_GRID
    local max_x = math.min(screen.right,screen.width*.78-2)-HALF_GRID
    local min_y,max_y = screen.top+HALF_GRID,screen.bottom-HALF_GRID
    if min_x>max_x or min_y>max_y then return end
    local old_left,old_right = math.max(screen.left,screen.width*.62),math.min(screen.right,screen.width*.75)
    local old_top,old_bottom = math.max(screen.top,screen.height*.56),math.min(screen.bottom,screen.height*.82)
    return math.max(min_x,math.min(max_x,(old_left+old_right)/2)),
        math.max(min_y,math.min(max_y,(old_top+old_bottom)/2))
end

local function navigation_panel_open(self,now)
    if not Lifetime.alive(self.navigation_panels) and now>=(self.next_nav_check or 0) then
        self.next_nav_check=now+.4
        local root=U.GameObject.Find("SevenIslandHUD")
        if Lifetime.alive(root) then self.navigation_panels=root.transform:Find("ToyPanels") end
    end
    local panels=self.navigation_panels
    if not Lifetime.alive(panels) then return false end
    local map,collection=panels:Find("SevenIslandPanel"),panels:Find("CollectionPanel")
    return (Lifetime.alive(map) and map.gameObject.activeInHierarchy)
        or (Lifetime.alive(collection) and collection.gameObject.activeInHierarchy)
end

function Skills.new(read_state, play_sound)
    local hud = Hud.new("StarlightSkillHUD",251)
    local self = setmetatable({hud=hud,toy=ToyUI.new(hud),read_state=read_state,play_sound=play_sound,entries={}},Skills)
    for i,spec in ipairs(Registry.SKILLS) do
        local item = {spec=spec,art=assert(art[spec.id],spec.id)}
        item.action = function() self:press(item) end
        self.entries[i] = item
    end
    hud.root:SetActive(false)
    return self
end

function Skills:hide()
    self.hud.root:SetActive(false)
end

function Skills:detach()
    self:hide()
    self.actor, self.activity, self.next_press = nil, nil, nil
    self.profile, self.badges = nil, nil
    for _, item in ipairs(self.entries) do item.started, item.ends_at = nil, nil end
end

function Skills:refresh(actor, now)
    if actor ~= self.actor then
        self:detach()
        self.actor = actor
    end
    if not actor or not actor.isLocal or not Lifetime.alive(actor.gameObject) then
        self:hide()
        return false
    end
    local activity, badges, profile = self.read_state(actor)
    local previous_badges = profile and profile == self.profile and self.badges
    self.profile, self.badges = profile, badges
    if previous_badges and badges and badges > previous_badges then
        for _, item in ipairs(self.entries) do
            local required = item.spec.levels[2].badges_required
            if previous_badges < required and badges >= required then
                self.play_sound("sfx_skill_levelup", actor)
                break
            end
        end
    end
    local x,y = fit(Hud.screen())
    if not x then
        self:hide()
        return false
    end
    if activity ~= self.activity then
        self.activity = activity
        if activity == "parkour" or activity == "race" then
            pcall(CS.DouyinUtility.Toast, "竞速挑战中已暂禁技能")
        end
    end
    if badges == nil or activity or not actor:CanMove() or actor:IsSitting() or actor:IsFlying()
        or Camera.IsPhotographMode() or navigation_panel_open(self,now) then
        self:hide()
        return false
    end
    if not self.hud.root.activeSelf then self.hud.root:SetActive(true) end
    self.toy:begin_frame()
    for i,item in ipairs(self.entries) do
        item.level = badges>=item.spec.levels[2].badges_required and 2 or 1
        local column,row = (i-1)%2,math.floor((i-1)/2)
        local left,top = x-HALF_GRID+column*STRIDE,y-HALF_GRID+row*STRIDE
        local skin = item.art
        self.toy:skill_squircle(item.spec.id,left,top,TARGET,skin.tone,skin.icon,skin.label,
            math.max(0,(item.ends_at or 0)-now),item.level==2,item.action)
    end
    self.toy:end_frame(now)
    return true
end

function Skills:press(item)
    local now = U.Time.realtimeSinceStartup
    if not self.hud.root.activeSelf then return end
    local actor = Actors.GetLocalActor()
    if not self:refresh(actor, now) then
        if self.activity == "parkour" or self.activity == "race" then
            self.play_sound("sfx_skill_cooldown_deny", actor)
        end
        return
    end
    if now < (item.ends_at or 0) then
        self.play_sound("sfx_skill_cooldown_deny", actor)
        return
    end
    if now < (self.next_press or 0) then return end
    self.next_press = now + Registry.hud.debounce_seconds
    -- S1 uses the real cooldown durations to preview the control without casting a skill.
    item.started, item.ends_at = now, now + item.spec.levels[item.level].cooldown_seconds
end

return Skills
