local registry = require("config.world_registry")
local parts = require("runtime.lantern_workshop_ui").parts
local palette = require("ui.toy_ui_kit").palette
local U = CS.UnityEngine

local ClawView = {}
ClawView.__index = ClawView
local d = registry.hud.touch_target_px
local directions = {
    {name="up",text="上",x=0,z=1,keys={U.KeyCode.W,U.KeyCode.UpArrow}},
    {name="left",text="左",x=-1,z=0,keys={U.KeyCode.A,U.KeyCode.LeftArrow}},
    {name="down",text="下",x=0,z=-1,keys={U.KeyCode.S,U.KeyCode.DownArrow}},
    {name="right",text="右",x=1,z=0,keys={U.KeyCode.D,U.KeyCode.RightArrow}},
}

function ClawView.new(base, actions)
    local self=setmetatable({base=base,actions=actions},ClawView)
    self.prompt=base:button(base.root,"start_claw","accent",actions.begin)
    self.summon=base:button(base.root,"pet_summon","accent",actions.summon)
    self.prompt.root:SetActive(false)
    self.summon.root:SetActive(false)
    return self
end

function ClawView:entry(show,text)
    local s=parts.screen()
    self.prompt.root:SetActive(show and s~=nil and not self.panel)
    if not self.prompt.root.activeSelf then return end
    local width=math.min(295,s.lane-10)
    self.base:place_control(self.prompt,text,s.center-width/2,s.bottom-d-math.min(126,s.h*.18),width,d)
end

function ClawView:pet(id,equipped,show)
    local s=parts.screen()
    self.summon.root:SetActive(show and id~=nil and s~=nil and not self.panel)
    if not self.summon.root.activeSelf then return end
    local width=math.min(174,s.w*.27)
    local title=(equipped and "收起 " or "召唤 ")..registry.items[id].name
    self.base:place_control(self.summon,title,s.right-width-12,s.top+11,width,d)
end

function ClawView:open()
    if not parts.screen() then return false end
    self:close()
    local base=self.base
    local root=parts.image(base.root,"claw_panel",U.Color.clear)
    local panel={root=root,arrows={}}
    self.panel=panel
    for i, spec in ipairs(directions) do
        panel.arrows[i]=base:button(root,"aim_"..spec.name,"accent")
    end
    panel.grab=base:button(root,"claw_grab","primary",self.actions.grab)
    panel.exit=base:button(root,"claw_exit","close",self.actions.exit)
    panel.status=base:card(root,"status")
    panel.timer=parts.label(panel.status.root,"timer")
    panel.stock=parts.label(panel.status.root,"stock")
    panel.cost=parts.label(panel.status.root,"cost")
    self.prompt.root:SetActive(false)
    self.summon.root:SetActive(false)
    return true
end

function ClawView:render(seconds,count,fee,aiming)
    local s,panel=parts.screen(),self.panel
    if not s or not panel then return false end
    local base=self.base
    local left,right=s.center-s.lane/2,s.center+s.lane/2
    local gap=6
    local y=s.bottom-13-d
    local open_layout=s.lane>=350
    local pad_width=open_layout and 3*d+2*gap or 2*d+gap
    local cross=open_layout and {{1,1},{0,0},{1,0},{2,0}}
        or {{0,1},{0,0},{1,0},{1,1}}
    for i,arrow in ipairs(panel.arrows) do
        local xy=cross[i]
        base:place_control(arrow,directions[i].text,left+xy[1]*(d+gap),y-xy[2]*(d+gap),d,d)
        arrow.root:SetActive(aiming)
    end
    local w=math.min(102,open_layout and (right-left-pad_width-18)/2 or right-left-pad_width-8)
    local grab_x=right-w-(open_layout and (w+gap) or 0)
    panel.grab.root:SetActive(aiming)
    panel.grab.button.interactable=aiming
    base:place_control(panel.grab,"抓一下",grab_x,y,w,d)
    base:place_control(panel.exit,"退出",right-w,y-(open_layout and 0 or d+gap),w,d)
    local stat_width=math.min(178,s.w*.28)
    local status_right = s.top+110 <= s.h*.55 and s.right-12 or right
    base:place_card(panel.status,status_right-stat_width,s.top+13,stat_width,97)
    base:text(panel.timer,aiming and string.format("瞄准 %02d 秒",seconds) or "抓取中",
        6,5,stat_width-12,35,25,palette.honey_ink)
    base:text(panel.stock,string.format("箱内 %d / 8",count),6,42,stat_width-12,21,18,palette.ink)
    base:text(panel.cost,fee,6,68,stat_width-12,20,16,palette.muted)
    return true
end

local function over(entry,position)
    return U.RectTransformUtility.RectangleContainsScreenPoint(entry.root.transform,position)
end

function ClawView:direction()
    if not self.panel then return 0,0 end
    local Input=U.Input
    local pointers={}
    for i=0,Input.touchCount-1 do
        local touch=Input.GetTouch(i)
        if touch.phase~=U.TouchPhase.Ended and touch.phase~=U.TouchPhase.Canceled then
            pointers[#pointers+1]=touch.position
        end
    end
    if Input.touchCount==0 and Input.GetMouseButton(0) then
        local mouse=Input.mousePosition
        pointers[1]=U.Vector2(mouse.x,mouse.y)
    end
    local x,z=0,0
    local now=U.Time.realtimeSinceStartup
    for i,entry in ipairs(self.panel.arrows) do
        local spec=directions[i]
        local held=Input.GetKey(spec.keys[1]) or Input.GetKey(spec.keys[2])
        for _,position in ipairs(pointers) do
            if over(entry,position) then held=true break end
        end
        self.base.toy:tick_control(entry,now,held)
        if held then x,z=x+spec.x,z+spec.z end
    end
    local length=math.max(1,math.sqrt(x*x+z*z))
    return x/length,z/length
end

function ClawView:close()
    local panel=self.panel
    self.panel=nil
    if panel then
        panel.root:SetActive(false)
        U.Object.Destroy(panel.root)
    end
end

return ClawView
