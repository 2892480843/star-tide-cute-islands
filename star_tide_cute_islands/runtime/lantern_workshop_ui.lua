local registry = require("config.world_registry")
local Plaza = require("modules.plaza_craft_and_claw")
local glyphs = require("runtime.lantern_workshop_glyphs")
local Atlas = require("runtime.glyph_atlas")
local Lifetime = require("runtime.lifetime")
local ToyUI = require("ui.toy_ui_kit")
local U = CS.UnityEngine

local View = {}
View.__index = View
local hud = registry.hud
local rules = registry.gameplay.craft
local palette = ToyUI.palette
local ink,muted = palette.ink,palette.muted

local function make_rect(parent, name)
    local game_object = U.GameObject(name, typeof(U.RectTransform))
    local rect = game_object.transform
    rect:SetParent(parent.transform, false)
    rect.anchorMin, rect.anchorMax, rect.pivot = U.Vector2(0,1), U.Vector2(0,1), U.Vector2(0,1)
    return game_object
end

local function place(object, x, y, w, h)
    object.transform.anchoredPosition = U.Vector2(x, -y)
    object.transform.sizeDelta = U.Vector2(w, h)
end

local function image(parent, name, color, sprite)
    local game_object = make_rect(parent,name)
    local graphic = game_object:AddComponent(typeof(U.UI.Image))
    graphic.color, graphic.raycastTarget = color, false
    if sprite then
        graphic.sprite, graphic.type = sprite, U.UI.Image.Type.Sliced
    end
    return game_object, graphic
end

local function pill_sprite(size,radius)
    local texture = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    for y=0,size-1 do
        for x=0,size-1 do
            local dx = math.max(0,radius-x-.5,x+.5-size+radius)
            local dy = math.max(0,radius-y-.5,y+.5-size+radius)
            local alpha = math.max(0,math.min(1,radius+.5-math.sqrt(dx*dx+dy*dy)))
            texture:SetPixel(x,y,U.Color(1,1,1,alpha))
        end
    end
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:Apply(false,true)
    return Lifetime.keep(U.Sprite.Create(texture,U.Rect(0,0,size,size),U.Vector2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(radius,radius,radius,radius)))
end

local function label(parent,name)
    return { root=make_rect(parent,name), letters={} }
end

function View:glyph(index)
    local sprite = self.sprites[index]
    if not sprite then
        local x = index % glyphs.columns * glyphs.cell_w
        local y = glyphs.height - (math.floor(index/glyphs.columns)+1)*glyphs.cell_h
        sprite = Lifetime.keep(U.Sprite.Create(self.text_texture,
            U.Rect(x,y,glyphs.cell_w,glyphs.cell_h),U.Vector2(.5,.5)))
        self.sprites[index] = sprite
    end
    return sprite
end

function View:text(node, value, x, y, w, h, size, color, shadow)
    if node.value==value and node.x==x and node.y==y and node.w==w
        and node.h==h and node.size==size and node.color==color and node.shadow==shadow then return end
    node.value,node.x,node.y,node.w,node.h,node.size,node.color = value,x,y,w,h,size,color
    node.shadow = shadow
    local codes,width = {},0
    for _, code in utf8.codes(value) do
        local entry = glyphs.glyphs[code] or glyphs.glyphs[63]
        codes[#codes+1],width = entry,width+entry[2]
    end
    place(node.root,x,y,w,h)
    local scale=math.min(size*ToyUI.text_scale/glyphs.em,w/math.max(1,width),h*1.06/glyphs.cell_h)
    local offset=(w-width*scale)/2
    for index,entry in ipairs(codes) do
        local letter=node.letters[index]
        if not letter then
            local object,graphic=image(node.root,"glyph",ink)
            letter={ root=object,graphic=graphic }
            node.letters[index]=letter
        end
        letter.graphic.color,letter.graphic.sprite = color,self:glyph(entry[1])
        if shadow and not letter.shadow then
            letter.shadow = letter.root:AddComponent(typeof(U.UI.Shadow))
            letter.shadow.effectDistance = U.Vector2(0,-1)
        end
        if letter.shadow then
            letter.shadow.enabled = shadow~=nil
            if shadow then letter.shadow.effectColor = shadow end
        end
        place(letter.root,offset-glyphs.pad_x*scale,(h-glyphs.cell_h*scale)/2,
            glyphs.cell_w*scale,glyphs.cell_h*scale)
        offset=offset+entry[2]*scale
        letter.root:SetActive(true)
    end
    for index=#codes+1,#node.letters do node.letters[index].root:SetActive(false) end
end

function View:button(parent,name,role,call)
    local entry
    local next_press=0
    local function clicked()
        local time=U.Time.realtimeSinceStartup
        if time<next_press or not entry.button.interactable then return end
        next_press=time+hud.debounce_seconds
        call(time)
    end
    entry = self.toy:control(parent,name,role,call and clicked or nil,not call)
    entry.root,entry.label.root = entry.node,entry.label.node
    if call then self.buttons[#self.buttons+1] = entry end
    return entry
end

function View:place_control(entry,text,x,y,w,h,role,size)
    local fw,fh,color,shadow = self.toy:layout_control(entry,x,y,w,h,role)
    if not entry.icon then self:text(entry.label,text,4,0,fw-8,fh,size or 20,color,shadow) end
end

function View:card(parent,name)
    local surface = self.toy:paper(parent,name,true)
    surface.root = surface.node
    return surface
end

function View:place_card(surface,x,y,w,h)
    self.toy:layout_paper(surface,x,y,w,h)
end

local function screen()
    local w,h,safe=U.Screen.width,U.Screen.height,U.Screen.safeArea
    local scale=ToyUI.overlay_scale()
    w,h=w/scale,h/scale
    local left,right,top,bottom=safe.xMin/scale,safe.xMax/scale,h-safe.yMax/scale,h-safe.yMin/scale
    local center=w/2
    local lane=2*math.min(center-math.max(left+4,w*hud.corner_width+4),
        math.min(right-4,w*(1-hud.corner_width)-4)-center)
    if w<h or h<220 or lane<3*hud.touch_target_px+18 then return nil end
    return {w=w,h=h,left=left,right=right,top=top,bottom=bottom,center=center,lane=lane,scale=scale}
end

function View.new(actions)
    local root=Lifetime.keep(U.GameObject("star_cute_workshop"))
    local canvas=root:AddComponent(typeof(U.Canvas))
    canvas.renderMode,canvas.sortingOrder=U.RenderMode.ScreenSpaceOverlay,235
    root:AddComponent(typeof(U.UI.GraphicRaycaster))
    local self=setmetatable({root=root,canvas=canvas,actions=actions,sprites={},buttons={},toy=ToyUI.new()},View)
    self.toy:set_canvas_scale(canvas,ToyUI.overlay_scale())
    self.pill=pill_sprite(32,15)
    self.capsule=pill_sprite(64,28)
    self.text_texture=Atlas.texture(glyphs,"star_cute_craft_characters")
    self.prompt=self:button(root,"start_workshop","accent",actions.begin)
    self.prompt.root:SetActive(false)
    local backdrop=image(root,"craft_notice",palette.paper,self.pill)
    self.notice={root=backdrop,label=label(backdrop,"label"),deadline=0}
    backdrop:SetActive(false)
    return self
end

function View:prompt_at_forge(visible,count)
    local s=screen()
    local show=visible and s~=nil and not self.panel
    local prompt=self.prompt
    prompt.root:SetActive(show)
    if not show then return end
    local w=math.min(s.lane-8,330)
    local h=hud.touch_target_px
    self:place_control(prompt,string.format("炼灯  星砂 %d/%d",count,rules.cost),
        s.center-w/2,s.bottom-h-16,w,h,"accent",22)
end

function View:notify(value,now)
    local s=screen()
    if not s then return end
    local notice=self.notice
    local w=math.min(s.right-s.left-18,460)
    place(notice.root,s.center-w/2,s.top+(s.w*s.scale>=1024 and 58 or 16),w,52)
    self:text(notice.label,value,12,0,w-24,52,22,ink)
    notice.root.transform:SetAsLastSibling()
    notice.root:SetActive(true)
    notice.deadline=now+2.7
end

function View:expire_notice(now)
    self.toy:set_canvas_scale(self.canvas,ToyUI.overlay_scale())
    for i=#self.buttons,1,-1 do
        local item=self.buttons[i]
        if not Lifetime.alive(item.root) then
            table.remove(self.buttons,i)
        elseif item.root.activeInHierarchy then
            self.toy:tick_control(item,now)
        end
    end
    if self.notice.root.activeSelf and now>=self.notice.deadline then
        self.notice.root:SetActive(false)
    end
end

function View:open()
    if not screen() then return false end
    self:close()
    local card=self:card(self.root,"craft_panel")
    local body=card.root
    local panel={root=body,card=card,tracks={}}
    self.panel=panel
    panel.header=image(body,"craft_header",palette.peach,self.pill)
    panel.title=label(panel.header,"title")
    panel.status=label(body,"craft_status")
    panel.legend=label(body,"hit_legend")
    panel.hit=self:button(body,"quench","primary",self.actions.tap)
    panel.exit=self:button(body,"exit_craft","close",self.actions.exit)
    panel.auxiliary={}
    for i,id in ipairs(Plaza.auxiliaries) do
        panel.auxiliary[i]=self:button(body,id,"neutral",function(now) self.actions.auxiliary(id,now) end)
    end
    local colors={palette.edge,palette.teal,palette.honey,palette.teal,palette.edge}
    for index,color in ipairs(colors) do
        local track={}
        panel.tracks[index]=track
        for slice=1,7 do
            local segment=image(body,"arc_segment",color,self.pill)
            segment.transform.pivot=U.Vector2(.5,.5)
            track[slice]=segment
        end
    end
    panel.cursor=image(body,"arc_cursor",ink,self.pill)
    self.prompt.root:SetActive(false)
    self.notice.root:SetActive(false)
    return true
end

local function arc_point(layout,t)
    local angle=(t-.5)*1.93
    return layout.w*.5 + layout.w*.40*math.sin(angle),
        layout.arc_y + layout.arc_rise*(1-math.cos(angle))/(1-math.cos(.965))
end

local function layout_for(s)
    local w=math.min(770,s.lane)
    local h=math.min((s.bottom-s.top)*.87,545)
    local d=hud.touch_target_px
    local compact=h<310
    local hit_y=h-d-13
    local arc_y=compact and 92 or math.max(114,h*.29)
    local clearance=hit_y-arc_y-(compact and 12 or d+23)
    return {
        w=w,h=h,d=d,compact=compact,
        x=s.center-w/2,y=(s.top+s.bottom-h)/2,
        lane=math.min(s.lane-10,w-18),hit_y=hit_y,
        arc_y=arc_y,arc_rise=math.max(4,math.min(clearance,h*.17)),
    }
end

function View:render(session,counts)
    local s=screen()
    local panel=self.panel
    if not s or not panel then return false end
    local l=layout_for(s)
    local w,h,d=l.w,l.h,l.d
    self:place_card(panel.card,l.x,l.y,w,h)
    local title_width=math.min(206,w-d-36)
    place(panel.header,14,18,title_width,34)
    self:text(panel.title,"百工炼灯坊",7,0,title_width-14,34,24,ink)
    self:place_control(panel.exit,"退出",w-d-16,8,d,d)
    self:text(panel.status,string.format("%d秒   剩余%d次   %d分",session.seconds,session.remaining,session.score),
        8,64,w-16,22,21,ink)
    if not l.compact then self:text(panel.legend,"金区 2分   青区 1分",8,88,w-16,22,18,muted) end

    local one_row = l.compact and l.lane >= 4*d+18
    local gap = one_row and 6 or math.max(1,math.min(8,(l.lane-3*d)/2))
    local columns = one_row and 4 or 3
    local aux_width = math.min(146,(l.lane-gap*(columns-1))/columns)
    local row_width = columns*aux_width+gap*(columns-1)
    local left = (w-row_width)/2
    local aux_y = one_row and l.hit_y or l.hit_y-d-8
    local hit_width = one_row and aux_width or math.min(216,l.lane*.84)
    local hit_x = one_row and left+3*(aux_width+gap) or (w-hit_width)/2
    self:place_control(panel.hit,"淬火",hit_x,l.hit_y,hit_width,d,"primary",one_row and 19 or 24)
    for index, name in ipairs({"云晶","星片","星果"}) do
        local control=panel.auxiliary[index]
        local selected=session.auxiliary==Plaza.auxiliaries[index]
        local x=left+(index-1)*(aux_width+gap)
        control.button.interactable=session.can_select
        self:place_control(control,(selected and "✓ " or "")..name.." "..counts[index],
            x,aux_y,aux_width,d,selected and "accent" or "neutral",l.compact and 16 or 20)
    end

    local layout_key=string.format("%.2f:%.2f:%.4f",w,h,session.perfect_width)
    if panel.track_layout~=layout_key then
        panel.track_layout=layout_key
        local edges=Plaza.zone_edges(session.perfect_width)
        for index,track in ipairs(panel.tracks) do
            local start,stop=edges[index],edges[index+1]
            for i,segment in ipairs(track) do
                local x1,y1=arc_point(l,start+(stop-start)*(i-1)/#track)
                local x2,y2=arc_point(l,start+(stop-start)*i/#track)
                local dx,dy=x2-x1,y2-y1
                segment.transform.localEulerAngles=U.Vector3(0,0,-math.deg(math.atan(dy,dx)))
                place(segment,(x1+x2)/2,(y1+y2)/2,math.sqrt(dx*dx+dy*dy)+2.5,math.max(9,h*.040))
            end
        end
    end
    local px,py=arc_point(l,session.cursor)
    local dot=math.max(16,math.min(27,h*.067))
    place(panel.cursor,px-dot/2,py-dot/2,dot,dot)
    return true
end

function View:close()
    local panel=self.panel
    self.panel=nil
    if panel then
        panel.root:SetActive(false)
        U.Object.Destroy(panel.root)
    end
end

View.parts = { image=image, label=label, place=place, screen=screen }

return View
