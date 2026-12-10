local Lifetime = require("runtime.lifetime")
local ToyArt = require("ui.toy_ui_art")
local U = CS.UnityEngine
local Image, V2 = U.UI.Image, U.Vector2

local Kit = {}
Kit.__index = Kit

local function color(rgb, alpha)
    return U.Color((rgb >> 16) / 255, ((rgb >> 8) & 255) / 255, (rgb & 255) / 255, alpha or 1)
end

local white = color(0xFFFFFF)
local clear = color(0xFFFFFF, 0)
local cream = color(0xFFFBF2)
local cocoa = color(0x4A3327)
local muted = color(0x8C7265)
local shine = color(0xFFFFFF, .48)
local styles = {
    primary = { color(0xFFC43D), color(0xD98A16), color(0x5A3E31), color(0x4D2C14), plate="primary" },
    accent = { color(0x4ECDC4), color(0x2EA69E), color(0x367871), white, color(0x285A55), plate="accent" },
    neutral = { color(0xFFF9F0), color(0xD8C8B8), color(0x9D7F6D), color(0x6E5041), plate="neutral" },
    peach = { color(0xFF8DA1), color(0xD96278), color(0x9D5364), color(0x602E3B) },
}
Kit.ink, Kit.muted = cocoa, muted
Kit.text_scale = 1.26
Kit.palette = {
    paper=cream, ink=cocoa, muted=muted, edge=color(0xE5D4C0), base=color(0xCBB7A3),
    peach=color(0xFFB9BD), mint=color(0xB6E9D9), sand=color(0xF3E6D6),
    honey=color(0xFFC43D), honey_ink=color(0x78501E), teal=color(0x4ECDC4),
}

local function rect(parent, name)
    local node = U.GameObject(name, typeof(U.RectTransform))
    local t = node.transform
    t:SetParent(parent.transform, false)
    t.anchorMin, t.anchorMax, t.pivot = V2(0,1), V2(0,1), V2(0,1)
    return node
end

local function place(node, x, y, w, h)
    node.transform.anchoredPosition = V2(x, -y)
    node.transform.sizeDelta = V2(w, h)
end

local function show(node,visible)
    if node.activeSelf ~= visible then node:SetActive(visible) end
end

local function graphic(node, sprite, tint, sliced)
    local image = node:AddComponent(typeof(Image))
    image.sprite, image.color, image.raycastTarget = sprite, tint, false
    if sliced then image.type = Image.Type.Sliced end
    return image
end

local function image(parent, name, sprite, tint, sliced)
    local node = rect(parent, name)
    return node, graphic(node, sprite, tint, sliced)
end

local function clamp(value)
    return math.max(0, math.min(1, value))
end

function Kit.overlay_scale()
    return math.max(1,math.min(1.36,U.Screen.width/620,U.Screen.height/360))
end

function Kit:set_canvas_scale(canvas,scale)
    if self.scale ~= scale then
        canvas.scaleFactor = scale
        self.scale = scale
    end
end

local function round_box(x, y, cx, cy, half_w, half_h, radius)
    local dx, dy = math.abs(x-cx)-half_w+radius, math.abs(y-cy)-half_h+radius
    return math.sqrt(math.max(dx,0)^2 + math.max(dy,0)^2) + math.min(math.max(dx,dy),0) - radius
end

local function disk(x,y,cx,cy,radius)
    return math.sqrt((x-cx)^2 + (y-cy)^2) - radius
end

local function stroke(x,y,ax,ay,bx,by,radius)
    local dx,dy = bx-ax,by-ay
    local t = clamp(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy))
    return disk(x,y,ax+t*dx,ay+t*dy,radius)
end

local function star(x,y)
    local angle = math.abs((math.atan(x,y)+math.pi/5) % (2*math.pi/5)-math.pi/5)
    return math.sqrt(x*x+y*y)*math.cos(angle-.91)-7.1
end

-- The close cross and small upgrade star are UI marks outside the painted atlas.
local icons = {
    close = function(x,y)
        return math.min(stroke(x,y,-7,-7,7,7,2.5),stroke(x,y,-7,7,7,-7,2.5)), 99, 0xFFFFFF
    end,
    badge = function(x,y)
        local d = star(x,y)*.68
        return d, d+1.4, 0xFFD16A
    end,
}

local function sprite(size, border, pixel)
    local texture = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    local pixels = {}
    for y = 0,size-1 do
        for x = 0,size-1 do pixels[#pixels+1] = pixel(x+.5-size/2,y+.5-size/2) end
    end
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:LoadRawTextureData(table.concat(pixels))
    texture:Apply(false,true)
    return Lifetime.keep(U.Sprite.Create(texture,U.Rect(0,0,size,size),V2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(border,border,border,border)))
end

local function mask(size, radius, shape)
    local border = radius > 0 and radius+1 or 0
    return sprite(size,border,function(x,y)
        return string.char(255,255,255,math.floor(255*clamp(.5-shape(x,y))))
    end)
end

local function icon_sprite(name)
    local shape = assert(icons[name],name)
    return sprite(32,0,function(x,y)
        local silhouette, accent, rgb = shape(x,y)
        local a, b = clamp(.6-silhouette), clamp(.6-accent)
        local opacity = b+a*(1-b)
        if opacity <= 0 then return "\0\0\0\0" end
        local coat = b/opacity
        local base = name == "close" and 0xF26B6B or 0x6E5041
        local function channel(shift)
            local under,over = (base >> shift)&255,(rgb >> shift)&255
            return math.floor(under+(over-under)*coat)
        end
        return string.char(channel(16),channel(8),channel(0),
            math.floor(255*opacity))
    end)
end

function Kit.new(hud, guard)
    local self = setmetatable({hud=hud,guard=guard,items={},art={}},Kit)
    if not hud then return self end
    self.panels = rect(hud.root,"ToyPanels")
    self.routes = rect(hud.root,"ToyRoutes")
    self.controls = rect(hud.root,"ToyControls")
    for _,layer in ipairs({self.panels,self.routes,self.controls}) do place(layer,0,0,0,0) end
    return self
end

function Kit:shape(name)
    if not self.art[name] then
        if name == "circle" then
            self.art[name] = mask(48,0,function(x,y) return disk(x,y,0,0,23) end)
        elseif name == "squircle" then
            self.art[name] = mask(56,0,function(x,y) return (x^4+y^4)^.25-27 end)
        elseif name == "map_cloud" then
            self.art[name] = mask(48,0,function(x,y)
                return math.min(disk(x,y,-11,-2,8),disk(x,y,-1,2,12),disk(x,y,11,-2,10))
            end)
        else
            local radius = name == "card" and 17 or 13
            self.art[name] = mask(2*radius+6,radius,function(x,y)
                return round_box(x,y,0,0,radius+3,radius+3,radius)
            end)
        end
    end
    return self.art[name]
end

local function painted_sprite(self,name)
    local art = self.art[name]
    if art then return art end
    if not self.skin_texture then
        local texture = Lifetime.keep(U.Texture2D(ToyArt.width,ToyArt.height,U.TextureFormat.RGBA32,false))
        local pixels = CS.System.Convert.FromBase64String(table.concat(ToyArt.rgba))
        assert(#pixels == ToyArt.width*ToyArt.height*4,"soft clay UI atlas size")
        texture:LoadRawTextureData(pixels)
        texture:Apply(false,true)
        texture.name,texture.wrapMode = "SoftClayUIAtlas",U.TextureWrapMode.Clamp
        self.skin_texture = texture
    end
    local entry = assert(ToyArt.sprites[name],name)
    local x,y,w,h,slice_x,slice_y = table.unpack(entry)
    local cap,middle = slice_x or 0,slice_y or 0
    art = Lifetime.keep(U.Sprite.Create(self.skin_texture,U.Rect(x,y,w,h),V2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(cap,middle,cap,middle)))
    art.name = "SoftClayUI_"..name
    self.art[name] = art
    return art
end

function Kit:icon(name)
    if ToyArt.sprites[name] then return painted_sprite(self,name) end
    if not self.art[name] then self.art[name] = icon_sprite(name) end
    return self.art[name]
end

function Kit:begin_frame()
    for _,item in pairs(self.items) do item.used = false end
end

local function depth(item, now, held, scale)
    if not item.hit and held == nil then return end
    local pressed = held
    if pressed == nil then pressed = item.hit.canvasRenderer:GetColor().r < .5 end
    if pressed ~= item.pressed then
        item.pressed, item.began, item.start = pressed, now, item.offset
    end
    local t = clamp((now-item.began)/(pressed and .06 or .12))
    local target = pressed and 3/(scale or 1) or 0
    local offset = item.start+(target-item.start)*(1-(1-t)^2)
    if offset ~= item.offset then
        item.offset = offset
        item.face.transform.anchoredPosition = V2(item.face_x,-item.face_y-offset)
    end
end

function Kit:end_frame(now)
    for _,item in pairs(self.items) do
        show(item.node,item.used)
        if item.used then depth(item,now,nil,self.scale) end
    end
end

function Kit:hide()
    self:begin_frame()
    self:end_frame(0)
end

local function button(self,id,shape,parent,clicked,passive)
    local node = rect(parent or self.controls,id)
    local item = {node=node,pressed=false,began=0,start=0,offset=0}
    if not passive then
        local hit = graphic(node,nil,clear)
        hit.raycastTarget = true
        hit.canvasRenderer.cullTransparentMesh = false
        -- Read the native pressed state without tinting the visible art or moving the touch target.
        local control = node:AddComponent(typeof(U.UI.Button))
        control.targetGraphic, control.transition = hit, U.UI.Selectable.Transition.ColorTint
        local colors = U.UI.ColorBlock.defaultColorBlock
        colors.normalColor, colors.highlightedColor, colors.selectedColor, colors.disabledColor = white,white,white,white
        colors.pressedColor, colors.fadeDuration = color(0x00FFFF),0
        control.colors = colors
        item.hit,item.button = hit,control
        control.onClick:AddListener(clicked or function()
            if not item.used or not item.action then return end
            local now = U.Time.realtimeSinceStartup
            if not self.guard then item.action(now); return end
            if now >= (item.next_press or 0) then
                item.next_press = now+.3
                self.guard(item.action,now)
            end
        end)
    end
    if shape == "landmark" then
        item.face = rect(node,"Face")
    elseif shape == "button" then
        -- Clip only the art. The root Button still covers the original rectangular hit target.
        item.viewport = rect(node,"PlateViewport")
        item.viewport:AddComponent(typeof(U.UI.RectMask2D))
        item.face,item.edge = image(item.viewport,"Face",nil,white,true)
    else
        local art = self:shape(shape)
        item.base,item.base_ink = image(node,"Base",art,cream)
        item.face,item.edge = image(node,"Face",art,cream)
        item.surface,item.surface_ink = image(item.face,"Surface",art,cream)
        item.detail = image(item.face,"Specular",self:shape("button"),shine,true)
    end
    item.label = {node=rect(item.face,"Label"),letters={}}
    return item
end

local function button_style(self,item,style)
    if item.style == style then return end
    item.style = style
    if item.viewport then
        item.edge.sprite = painted_sprite(self,style.plate)
    else
        item.surface_ink.color, item.base_ink.color, item.edge.color = style[1],style[2],style[3]
    end
end

local function body(item,x,y,w,h,visual_w,visual_h,shape)
    if item.x==x and item.y==y and item.w==w and item.h==h and item.visual_w==visual_w and item.visual_h==visual_h then return end
    item.x,item.y,item.w,item.h,item.visual_w,item.visual_h = x,y,w,h,visual_w,visual_h
    place(item.node,x,y,w,h)
    local ox,oy = (w-visual_w)/2,(h-visual_h-5)/2
    if item.viewport then
        item.face_x,item.face_y = 0,0
        place(item.viewport,ox,(h-visual_h)/2,visual_w,visual_h)
        place(item.face,0,item.offset,visual_w,visual_h)
        return true
    end
    local weight = 1.75
    item.face_x,item.face_y = ox,oy
    place(item.base,ox,oy+4.5,visual_w,visual_h)
    place(item.face,ox,oy+item.offset,visual_w,visual_h)
    place(item.surface,weight,weight,visual_w-2*weight,visual_h-2*weight)
    local inset = shape == "circle" and 10 or 8
    place(item.detail,inset,6,10,4)
    return true
end

local function label(self,item,value,x,y,w,h,size,ink,shadow)
    if item.x~=x or item.y~=y or item.w~=w or item.h~=h then
        place(item.node,x,y,w,h)
        item.x,item.y,item.w,item.h = x,y,w,h
    end
    self.hud:paint(item,value,size,ink,shadow)
end

function Kit:control(parent,id,role,clicked,passive)
    local item = button(self,id,role=="close" and "circle" or "button",parent,clicked,passive)
    item.role = role
    if role=="close" then item.icon = image(item.face,"Icon",self:icon("close"),white) end
    return item
end

function Kit:layout_control(item,x,y,w,h,role)
    local close = item.role=="close"
    local diameter = close and math.min(58,w-5,h-5)
    local style = styles[role or item.role] or styles.neutral
    local fw,fh = diameter or w-2,diameter or math.min(66,h-1)
    button_style(self,item,style)
    local moved = body(item,x,y,w,h,fw,fh,close and "circle" or "button")
    if item.icon and moved then
        local size = math.floor(fw*.88)
        place(item.icon,(fw-size)/2,(fh-size)/2,size,size)
    end
    local enabled = not item.button or item.button.interactable
    if item.viewport and item.enabled~=enabled then
        item.edge.color = enabled and white or color(0xFFFFFF,.60)
        item.enabled = enabled
    end
    return fw,fh-4,enabled and style[4] or muted,enabled and style[5] or nil
end

function Kit:tick_control(item,now,held)
    depth(item,now,held,self.scale)
end

function Kit:paint_control(item,value,x,y,w,h,role,size)
    local fw,fh,ink,shadow = self:layout_control(item,x,y,w,h,role)
    if not item.icon then label(self,item.label,value,3,0,fw-6,fh,size or 20,ink,shadow) end
end

local function action_button(self,id,x,y,w,h,value,action,style,icon,diameter)
    local item = self.items[id]
    local shape = diameter and "circle" or "button"
    if not item then
        item = button(self,id,shape)
        if icon then
            item.icon = image(item.face,"Icon",self:icon(icon),white)
        end
        self.items[id] = item
    end
    item.used,item.action = true,action
    button_style(self,item,style)
    local fw,fh = diameter or w-2,diameter or math.min(66,h-1)
    local moved = body(item,x,y,w,h,fw,fh,shape)
    if icon then
        if moved then
            local size = math.floor(fw*.88)
            place(item.icon,(fw-size)/2,(fh-size)/2,size,size)
        end
    else
        label(self,item.label,value,3,0,fw-6,diameter and fh or fh-4,diameter and 17 or 20,style[4],style[5])
    end
    return item
end

function Kit:primary(id,x,y,w,h,text,action)
    return action_button(self,id,x,y,w,h,text,action,styles.primary)
end

function Kit:accent(id,x,y,w,h,text,action,diameter)
    return action_button(self,id,x,y,w,h,text,action,styles.accent,nil,diameter)
end

function Kit:neutral(id,x,y,w,h,text,action,icon,diameter)
    return action_button(self,id,x,y,w,h,text,action,styles.neutral,icon,diameter)
end

function Kit:skill_squircle(id,x,y,size,tone,icon,name,remaining,evolved,action)
    local item = self.items[id]
    if not item then
        item = button(self,id,"squircle")
        item.symbol = image(item.face,"Icon",self:icon(icon),white)
        item.cooldown = image(item.face,"Cooldown",self:shape("squircle"),color(0x482E25,.79))
        item.badge = image(item.face,"LevelTwoStar",self:icon("badge"),white)
        item.label.node.transform:SetAsLastSibling()
        item.counter = {node=rect(item.face,"Seconds"),letters={}}
        self.items[id] = item
    end
    item.used,item.action = true,action
    button_style(self,item,styles[tone])
    local face,height = size-2,size-5
    if body(item,x,y,size,size,face,height,"squircle") then
        local symbol = size-16
        place(item.symbol,(face-symbol)/2,0,symbol,symbol)
        place(item.cooldown,1.75,1.75,face-3.5,height-3.5)
        place(item.badge,face-21,0,21,21)
    end
    local cooling = remaining>0
    show(item.cooldown,cooling)
    show(item.counter.node,cooling)
    show(item.badge,evolved)
    local ink = cooling and white or styles[tone == "accent" and "neutral" or tone][4]
    label(self,item.label,name,4,35,face-8,17,13,ink)
    if cooling then
        label(self,item.counter,tostring(math.ceil(remaining)),0,0,face,36,27,white)
    end
end

local function card(self,id,x,y,w,h,kind)
    local item = self.items[id]
    if not item then
        item = self:paper(self.panels,id,kind=="modal",kind=="modal")
        item.title = {node=rect(item.node,"Title"),letters={}}
        self.items[id] = item
    end
    item.used = true
    local moved = item.x~=x or item.y~=y or item.w~=w or item.h~=h
    if moved then
        item.x,item.y,item.w,item.h = x,y,w,h
        place(item.node,x,y,w,h)
    end
    return item,moved
end

function Kit:paper(parent,id,modal,blocks)
    local node = rect(parent,id)
    local art = self:shape(modal and "card" or "button")
    local base = image(node,"Base",art,modal and Kit.palette.base or color(0xC7AD94,.61),true)
    local edge = image(node,"Edge",art,Kit.palette.edge,true)
    local face,face_graphic = image(node,"Cream",art,cream,true)
    face_graphic.raycastTarget = blocks == true
    return {node=node,base=base,edge=edge,face=face}
end

function Kit:layout_paper(item,x,y,w,h)
    if item.x==x and item.y==y and item.w==w and item.h==h then return end
    item.x,item.y,item.w,item.h = x,y,w,h
    place(item.node,x,y,w,h)
    place(item.base,0,6,w,h-6)
    place(item.edge,0,0,w,h-6)
    place(item.face,1.5,1.5,w-3,h-9)
end

function Kit:cream_modal(id,x,y,w,h,title)
    local item,moved = card(self,id,x,y,w,h,"modal")
    if not item.cap then
        item.cap = image(item.node,"CandyCap",self:shape("button"),color(0xFFB9BD),true)
        item.title.node.transform:SetAsLastSibling()
    end
    if moved then
        place(item.base,0,6,w,h-6)
        place(item.edge,0,0,w,h-6)
        place(item.face,1.5,1.5,w-3,h-9)
        place(item.cap,16,14,math.min(200,w-108),31)
    end
    if title then
        local cap_w = math.min(200,w-108)
        label(self,item.title,title,20,14,cap_w-8,31,22,cocoa)
    end
    show(item.cap,title~=nil)
    show(item.title.node,title~=nil)
end

function Kit:pill(id,x,y,w,h,value)
    local item,moved = card(self,id,x,y,w,h,"pill")
    if moved then
        show(item.edge,false)
        place(item.base,0,2,w,h-2)
        place(item.face,0,0,w,h-2)
    end
    label(self,item.title,value,5,0,w-10,h-2,18,cocoa)
end

function Kit:text(id,x,y,w,h,value,size,ink)
    local item = self.items[id]
    if not item then
        item = {node=rect(self.controls,id),letters={}}
        self.items[id] = item
    end
    item.used = true
    label(self,item,value,x,y,w,h,size,ink or cocoa)
end

local map_water = color(0xD9EEE7)
local map_ripple = color(0xB0D7C9,.65)
local map_cloud = color(0xF8FCF7,.77)
local map_bridge = color(0xC5AA86,.80)
local map_here = color(0xFFE196)
local ripples = {{.12,.32},{.31,.23},{.66,.68},{.91,.70},{.28,.81},{.79,.34}}
local clouds = {{.17,.19},{.82,.84}}

function Kit:map_water(id,x,y,w,h)
    local item = self.items[id]
    if not item then
        item = {node=image(self.routes,id,self:shape("card"),map_water,true),waves={},clouds={}}
        for i in ipairs(ripples) do
            item.waves[i] = image(item.node,"Ripple",self:shape("button"),map_ripple,true)
        end
        for i in ipairs(clouds) do
            item.clouds[i] = image(item.node,"Cloud",self:shape("map_cloud"),map_cloud)
        end
        self.items[id] = item
    end
    item.used = true
    if item.x==x and item.y==y and item.w==w and item.h==h then return end
    item.x,item.y,item.w,item.h = x,y,w,h
    place(item.node,x,y,w,h)
    for i, position in ipairs(ripples) do
        place(item.waves[i],w*position[1]-8,h*position[2],i%2==0 and 12 or 20,2)
    end
    local size = math.min(69,w*.19)
    for i, position in ipairs(clouds) do
        place(item.clouds[i],w*position[1]-size/2,h*position[2]-size/2,size,size)
    end
end

function Kit:landmark(id,x,y,w,h,title,action,icon,current)
    local item = self.items[id]
    if not item then
        item = button(self,id,"landmark")
        item.symbol = image(item.face,"Island",self:icon(icon),white)
        item.caption,item.caption_ink = image(item.face,"Caption",self:shape("button"),cream,true)
        item.star = image(item.face,"CurrentIsland",self:icon("badge"),white)
        item.label.node.transform:SetAsLastSibling()
        self.items[id] = item
    end
    item.used,item.action = true,action
    local chip = math.min(w-2,81)
    local chip_x,chip_y = (w-chip)/2,h-22
    if item.x~=x or item.y~=y or item.w~=w or item.h~=h then
        item.x,item.y,item.w,item.h = x,y,w,h
        local size = math.min(w-4,h-7)
        item.face_x,item.face_y = 0,0
        place(item.node,x,y,w,h)
        place(item.face,0,item.offset,w,h)
        place(item.symbol,(w-size)/2,0,size,size)
        place(item.caption,chip_x,chip_y,chip,21)
        place(item.star,math.min(w-18,(w+size)/2-13),1,17,17)
    end
    if item.current~=current then
        item.current,item.caption_ink.color = current,current and map_here or cream
        show(item.star,current)
    end
    label(self,item.label,title,chip_x+2,chip_y,chip-4,21,17,cocoa)
end

function Kit:map_bridge(id,ax,ay,bx,by)
    local item = self.items[id]
    if not item then
        item = {node=rect(self.routes,id),planks={}}
        item.node.transform.pivot = V2(.5,.5)
        for i=1,4 do
            item.planks[i] = image(item.node,"Plank",self:shape("button"),map_bridge,true)
        end
        self.items[id] = item
    end
    item.used = true
    if item.ax==ax and item.ay==ay and item.bx==bx and item.by==by then return end
    item.ax,item.ay,item.bx,item.by = ax,ay,bx,by
    local dx,dy = bx-ax,by-ay
    -- Span only a small part of the gap, so the bridge reads as a map detail.
    local span = math.min(32,math.sqrt(dx*dx+dy*dy)*.28)
    place(item.node,(ax+bx)/2,(ay+by)/2+3,span,8)
    item.node.transform.localRotation = U.Quaternion.Euler(0,0,-math.deg(math.atan(dy,dx)))
    local step = span/#item.planks
    for i, plank in ipairs(item.planks) do
        place(plank,(i-1)*step,(i==1 or i==#item.planks) and 2 or 0,step-1.5,5)
    end
end

return Kit
