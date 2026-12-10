package.path = "./?.lua;"..package.path

local screen, actor
local badges, activity, sounds, boxes = 0, nil, {}, {}
local profile = {}
local root = {SetActive=function(self,active) self.activeSelf=active end}
local clock = {realtimeSinceStartup=0}
local map = {gameObject={activeInHierarchy=false}}
local panels = {Find=function(_,name) if name=="SevenIslandPanel" then return map end end}
local navigation = {transform={Find=function() return panels end}}
CS = {
    UnityEngine={Time=clock,GameObject={Find=function() return navigation end}},
    DouyinActorService={GetLocalActor=function() return actor end},
    DouyinCameraService={IsPhotographMode=function() return false end},
    DouyinUtility={Toast=function() end},
}
actor = {isLocal=true,gameObject={},CanMove=function() return true end,
    IsSitting=function() return false end,IsFlying=function() return false end}
package.loaded["runtime.lifetime"] = {alive=function(value) return value~=nil end}
package.loaded["runtime.expansion_hud"] = {
    new=function() return {root=root} end,
    screen=function() return screen end,
}
package.loaded["ui.toy_ui_kit"] = {new=function()
    return {begin_frame=function() boxes={} end,end_frame=function() end,
        skill_squircle=function(_,id,x,y,size,tone,icon,label,remaining,evolved,action)
            boxes[id]={x=x,y=y,size=size,tone=tone,icon=icon,label=label,remaining=remaining,evolved=evolved,action=action}
        end}
end}

local Skills = require("modules.player_skills")
local skills = Skills.new(function() return activity,badges,profile end,function(slot) sounds[#sounds+1]=slot end)
local targets = {
    {568,320,24,0,0}, {667,375,0,0,0}, {812,375,30,30,12}, {844,390,44,44,16},
    {915,412,47,47,16}, {932,430,52,52,16}, {320,220,18,24,15},
}
local expected = {accents={"accent","neutral","primary","peach"}, labels={"冲刺","云垫","磁吸","泡泡"}}
local specs = require("config.world_registry").SKILLS
for _,target in ipairs(targets) do
    local w,h,left,right,bottom = table.unpack(target)
    screen={width=w,height=h,left=left+8,right=w-right-8,top=8,bottom=h-bottom-8}
    assert(skills:refresh(actor,0))
    local checked={}
    for i,spec in ipairs(specs) do
        local box=assert(boxes[spec.id])
        assert(box.size==58 and box.tone==expected.accents[i] and box.label==expected.labels[i])
        assert(box.x>=math.max(.22*w,screen.left) and box.x+box.size<=math.min(.78*w,screen.right))
        assert(box.y>=screen.top and box.y+box.size<=screen.bottom)
        for _,other in ipairs(checked) do
            assert(box.x+58<=other.x or box.x>=other.x+58 or box.y+58<=other.y or box.y>=other.y+58)
        end
        checked[#checked+1]=box
    end
end

local dash=specs[1].id
boxes[dash].action()
clock.realtimeSinceStartup=1
assert(skills:refresh(actor,1) and boxes[dash].remaining==3 and not boxes[dash].evolved)
boxes[dash].action()
assert(sounds[1]=="sfx_skill_cooldown_deny")
badges=4
assert(skills:refresh(actor,2) and boxes[dash].evolved and sounds[2]=="sfx_skill_levelup")
map.gameObject.activeInHierarchy=true
assert(not skills:refresh(actor,3) and not root.activeSelf)
map.gameObject.activeInHierarchy=false
assert(skills:refresh(actor,4) and boxes[dash].remaining==0)
activity="race"
assert(not skills:refresh(actor,5) and not root.activeSelf)
print("Four fixed skill targets are clear in seven landscapes, and cooldown, upgrade and challenge states passed.")
