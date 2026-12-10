local registry = require("config.world_registry")
local parts = require("runtime.lantern_workshop_ui").parts
local palette = require("ui.toy_ui_kit").palette
local U = CS.UnityEngine

local View = {}
View.__index = View
local rules = registry.gameplay.fishing
local d = registry.hud.touch_target_px
local long_press_seconds = .22
local release_grace_seconds = .12
local place, label = parts.place, parts.label
local ink,muted = palette.ink,palette.muted
local gold,pink,teal = palette.honey,palette.peach,palette.teal
local rarity_labels = { common="普通", rare="稀有", legendary="传说" }

local function unit(n)
    return math.max(0,math.min(1,n or 0))
end

-- Draw the few solid silhouettes locally so they stay crisp at phone HUD sizes.
local function symbol(self, shape)
    local size = 48
    local texture = U.Texture2D(size,size,U.TextureFormat.RGBA32,false)
    local shades={}
    for i=0,4 do shades[i]=U.Color(1,1,1,i/4) end
    for y=0,size-1 do
        for x=0,size-1 do
            local alpha=0
            for dx=.25,.75,.5 do
                for dy=.25,.75,.5 do
                    if shape(2*(x+dx)/size-1,2*(y+dy)/size-1) then alpha=alpha+1 end
                end
            end
            texture:SetPixel(x,y,shades[alpha])
        end
    end
    texture.wrapMode=U.TextureWrapMode.Clamp
    texture:Apply(false,true)
    local sprite=U.Sprite.Create(texture,U.Rect(0,0,size,size),U.Vector2(.5,.5))
    self.assets[#self.assets+1]=texture
    self.assets[#self.assets+1]=sprite
    return sprite
end

local function safe_screen()
    local s=parts.screen()
    if s and s.bottom-s.top>=3*d+44 then return s end
end

local function shell(self,name)
    local base=self.base
    local card=base:card(base.root,name)
    local root=card.root
    local p={root=root,card=card}
    p.header=parts.image(root,"header",palette.mint,base.pill)
    p.title=label(p.header,"title")
    p.exit=base:button(root,"exit","close",self.actions.exit)
    self.panel=p
    self.prompt.root:SetActive(false)
    self.book.root:SetActive(false)
    return p
end

local function frame(self,s,title)
    local p=self.panel
    local w=math.min(620,s.lane-8)
    local h=math.min(332,s.bottom-s.top-8,math.max(3*d+36,(s.bottom-s.top)*.60))
    self.base:place_card(p.card,s.center-w/2,(s.top+s.bottom-h)/2,w,h)
    local cap=math.min(214,w-d-32)
    place(p.header,13,17,cap,34)
    self.base:text(p.title,title,7,0,cap-14,34,24,ink)
    self.base:place_control(p.exit,"退出",w-d-10,6,d,d)
    return w,h
end

function View.new(base,actions)
    local self=setmetatable({base=base,actions=actions,assets={}},View)
    self.fish=symbol(self,function(x,y)
        local body=((x-.15)/.81)^2+(y/.70)^2<1
        local tail=x>=-.95 and x<-.35 and math.abs(y)<(-.35-x)*1.30
        local eye=(x-.58)^2+(y-.15)^2<.018
        return (body or tail) and not eye
    end)
    self.star=symbol(self,function(x,y)
        local sector=2*math.pi/5
        local angle=math.abs((math.atan(y,x)-math.pi/2+sector/2)%sector-sector/2)
        local radius=.94*.43*math.sin(sector/2)/(.43*math.sin(sector/2-angle)+.94*math.sin(angle))
        return x*x+y*y<radius*radius
    end)
    self.prompt=base:button(base.root,"start_star_sea_fishing","accent",actions.begin)
    self.book=base:button(base.root,"open_fish_catalog","neutral",actions.catalog)
    self:entry(false)
    return self
end

function View:entry(show)
    local s=safe_screen()
    local visible=show and s~=nil and not self.panel
    self.prompt.root:SetActive(visible==true)
    self.book.root:SetActive(visible==true)
    if self.panel and self.panel.entries then
        self.panel.root:SetActive(s~=nil)
        if s then self:layout_catalog(s) end
    end
    if not visible then return end
    local w=math.min(335,s.lane-8)
    local short=math.max(d,math.min(90,w*.27))
    local x,y=s.center-w/2,s.bottom-d-12
    self.base:place_control(self.prompt,"星海垂钓",x,y,w-short-6,d,"accent",22)
    self.base:place_control(self.book,"图鉴",x+w-short,y,short,d)
end

function View:open()
    if not safe_screen() then return false end
    self:close()
    local p=shell(self,"star_sea_fishing")
    local base=self.base
    p.hint=label(p.root,"instruction")
    p.charge=base:button(p.root,"cast_charge","neutral",function(now)
        if self.panel==p and p.phase=="ready" then self.actions.cast(now) end
    end)
    p.track=parts.image(p.root,"meter",palette.base,base.pill)
    p.fill=parts.image(p.root,"meter_fill",gold,base.pill)
    p.band=parts.image(p.root,"safe_tension",teal,base.pill)
    p.marker=parts.image(p.root,"fish_marker",ink,self.fish)
    p.bobber,p.bobber_image=parts.image(p.root,"star_bobber",gold,self.star)
    p.reading=label(p.root,"meter_reading")
    p.hold_track=parts.image(p.root,"hold_track",palette.edge,base.pill)
    p.hold_fill=parts.image(p.root,"hold_progress",teal,base.pill)
    p.progress=label(p.root,"progress_text")
    p.primary=base:button(p.root,"rod_control","primary",function(now)
        if self.panel~=p then return end
        if p.phase=="ready" then self.actions.cast(now)
        elseif p.phase=="reeling" then
            -- The UI release callback may run on either side of the input poll.
            local held_long=p.press_at and now-p.press_at>=long_press_seconds
            local just_released=p.suppress_until and now<=p.suppress_until
            p.press_at,p.suppress_until=nil,nil
            if not held_long and not just_released then self.actions.tap(now) end
        end
    end)
    return true
end

function View:render(round,now)
    local p,s=self.panel,safe_screen()
    if not s or not p or not p.primary then return false end
    local base=self.base
    local w,h=frame(self,s,"星海垂钓")
    local phase=round.phase
    p.phase=phase
    local ready,waiting,reeling=phase=="ready",phase=="waiting",phase=="reeling"
    local tension=unit(round.tension)
    local safe=tension>=rules.safe_min and tension<=rules.safe_max
    local elapsed=math.min(rules.hold_seconds,math.max(0,round.safe_elapsed or 0))
    local bite_age=now-(round.bite_at or now)
    local biting=reeling and bite_age>=0 and bite_age<.8
    local pad=math.max(10,math.min(24,w*.04))
    local diameter=math.max(d,math.min(86,h*.28))
    local foot=h-diameter-7
    local meter_y=math.min(foot-d-1,(30+foot)/2)
    local track_x=pad+8
    local track_w=w-2*track_x
    local track_y=meter_y+d-18
    local hint=ready and "看准力度，点击抛竿" or waiting and "留意星漂，等待鱼儿咬钩"
        or biting and "咬钩了！开始收线" or reeling and "按住收线，松开放线"
        or phase=="success" and "鱼儿上钩了" or "鱼儿游走了"
    base:text(p.hint,hint,pad,d+6,w-2*pad,21,20,ink)
    p.charge.root:SetActive(ready)
    p.charge.button.interactable=ready
    base:place_control(p.charge,"",pad,meter_y,w-2*pad,d)
    place(p.track,track_x,track_y,track_w,10)
    p.fill:SetActive(ready or waiting)
    local charge=unit(ready and round.charge or round.cast_strength)
    place(p.fill,track_x,track_y,track_w*charge,10)
    p.band:SetActive(reeling)
    place(p.band,track_x+track_w*rules.safe_min,track_y,track_w*(rules.safe_max-rules.safe_min),10)
    p.marker:SetActive(reeling)
    place(p.marker,track_x+track_w*tension-13,track_y-7,26,23)
    p.bobber:SetActive(waiting or biting)
    p.bobber_image.color=biting and (math.floor(bite_age*10)%2==0 and pink or gold) or gold
    local bob=biting and 28 or 21
    place(p.bobber,track_x+track_w*charge-bob/2,track_y-bob/2+4,bob,bob)
    local reading=ready and string.format("抛竿力度  %d%%",math.floor(charge*100+.5))
        or waiting and "星漂已入水" or reeling and "青色区间内保持张力" or ""
    base:text(p.reading,reading,pad,meter_y+2,w-2*pad,24,18,ink)
    local pw=w-3*pad-diameter
    local progress=ready and "点击力度条也可抛竿" or waiting and "等待咬钩"
        or reeling and string.format("%s  %.1f / %d 秒",safe and "保持" or "归零",elapsed,rules.hold_seconds)
        or phase=="success" and "垂钓成功" or "本次垂钓结束"
    base:text(p.progress,progress,pad,foot+diameter*.18,pw,25,18,muted)
    p.hold_track:SetActive(reeling)
    p.hold_fill:SetActive(reeling and elapsed>0)
    place(p.hold_track,pad,foot+diameter*.69,pw,8)
    place(p.hold_fill,pad,foot+diameter*.69,pw*elapsed/rules.hold_seconds,8)
    p.primary.button.interactable=ready or reeling
    base:place_control(p.primary,ready and "抛竿" or waiting and "候鱼" or "收线",
        w-pad-diameter,foot,diameter,diameter,"primary",22)
    return true
end

local function pointer_over(rect)
    local input=U.Input
    for i=0,input.touchCount-1 do
        local t=input.GetTouch(i)
        if t.phase~=U.TouchPhase.Ended and t.phase~=U.TouchPhase.Canceled
            and U.RectTransformUtility.RectangleContainsScreenPoint(rect,t.position) then return true end
    end
    if input.touchCount==0 and input.GetMouseButton(0) then
        local pos=input.mousePosition
        return U.RectTransformUtility.RectangleContainsScreenPoint(rect,U.Vector2(pos.x,pos.y))
    end
    return false
end

function View:held()
    local p=self.panel
    if not p or p.phase~="reeling" or not p.primary then return false end
    local now=U.Time.realtimeSinceStartup
    if pointer_over(p.primary.root.transform) then
        p.press_at=p.press_at or now
        p.suppress_until=nil
        return true
    end
    if p.press_at then
        if now-p.press_at>=long_press_seconds then p.suppress_until=now+release_grace_seconds end
        p.press_at=nil
    end
    return false
end

function View:layout_catalog(s)
    local p=self.panel
    local found=0
    for _,e in ipairs(p.entries) do if e.found then found=found+1 end end
    local w,h=frame(self,s,string.format("垂钓图鉴  %d/%d",found,#p.entries))
    local gap=5
    local cw=(w-18-2*gap)/3
    local ch=(h-d-23-2*gap)/3
    for i,e in ipairs(p.entries) do
        local c=p.cards[i]
        place(c.root,9+((i-1)%3)*(cw+gap),d+12+math.floor((i-1)/3)*(ch+gap),cw,ch)
        self.base:text(c.name,e.found and e.name or "未发现",2,2,cw-4,ch*.53,19,e.found and ink or muted)
        local tag=e.is_chest and "宝藏" or rarity_labels[e.rarity] or "鱼类"
        self.base:text(c.rarity,e.found and tag or "?",2,ch*.53,cw-4,ch*.43,15,e.found and palette.honey_ink or muted)
    end
end

function View:show_catalog(entries)
    local s=safe_screen()
    if not s then return false end
    self:close()
    local p=shell(self,"star_sea_fish_catalog")
    p.entries,p.cards=entries,{}
    for i,e in ipairs(entries) do
        local card=parts.image(p.root,"fish_card_"..i,e.found and palette.mint or palette.sand,self.base.pill)
        p.cards[i]={root=card,name=label(card,"name"),rarity=label(card,"rarity")}
    end
    self:layout_catalog(s)
    return true
end

local function remove(root)
    root:SetActive(false)
    U.Object.Destroy(root)
end

function View:close()
    if self.panel then remove(self.panel.root) end
    self.panel=nil
end

function View:destroy()
    self:close()
    remove(self.prompt.root)
    remove(self.book.root)
    for i=#self.assets,1,-1 do U.Object.Destroy(self.assets[i]) end
    self.assets={}
end

return View
