local glyphs = require("runtime.expansion_glyphs")
local Atlas = require("runtime.glyph_atlas")
local Lifetime = require("runtime.lifetime")
local ToyUI = require("ui.toy_ui_kit")
local U = CS.UnityEngine

local Hud = {}
Hud.__index = Hud
Hud.palette = ToyUI.palette
Hud.ink, Hud.dark, Hud.panel = Hud.palette.ink,Hud.palette.ink,Hud.palette.paper
Hud.gold, Hud.peach, Hud.mint, Hud.muted = Hud.palette.honey,Hud.palette.peach,Hud.palette.mint,Hud.palette.muted

local function rect(parent, name)
    local node = U.GameObject(name, typeof(U.RectTransform))
    local t = node.transform
    t:SetParent(parent.transform, false)
    t.anchorMin, t.anchorMax, t.pivot = U.Vector2(0,1), U.Vector2(0,1), U.Vector2(0,1)
    return node
end

local function place(node, x, y, width, height)
    node.transform.anchoredPosition = U.Vector2(x, -y)
    node.transform.sizeDelta = U.Vector2(width, height)
end

local function image(parent, name, sprite)
    local node = rect(parent, name)
    local graphic = node:AddComponent(typeof(U.UI.Image))
    graphic.raycastTarget = false
    if sprite then graphic.sprite, graphic.type = sprite, U.UI.Image.Type.Sliced end
    return node, graphic
end

local function pill()
    local texture = Lifetime.keep(U.Texture2D(32,32,U.TextureFormat.RGBA32,false))
    for y = 0, 31 do
        for x = 0, 31 do
            local dx, dy = math.max(0, 14-x, x-17), math.max(0, 14-y, y-17)
            local a = math.max(0, math.min(1, 14.5 - math.sqrt(dx*dx+dy*dy)))
            texture:SetPixel(x,y,U.Color(1,1,1,a))
        end
    end
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:Apply(false,true)
    return Lifetime.keep(U.Sprite.Create(texture,U.Rect(0,0,32,32),U.Vector2(.5,.5),100,0,
        U.SpriteMeshType.FullRect,U.Vector4(14,14,14,14)))
end

function Hud.new(name, order, guard, world, shared)
    local root = Lifetime.keep(U.GameObject(name))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode = world and U.RenderMode.WorldSpace or U.RenderMode.ScreenSpaceOverlay
    canvas.sortingOrder = order
    if not world then root:AddComponent(typeof(U.UI.GraphicRaycaster)) end
    local self = setmetatable({ root = root, canvas = canvas, world = world, entries = {},
        sprites = shared and shared.sprites or {}, guard = guard }, Hud)
    self.toy = shared and shared.toy or ToyUI.new()
    self.rounded = shared and shared.rounded or pill()
    self.texture = shared and shared.texture or Atlas.texture(glyphs, name .. "Glyphs")
    return self
end

function Hud.screen(scale)
    local width, height, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    if width < height or height < 190 then return end
    scale = scale or 1
    width,height = width/scale,height/scale
    local left,right = safe.xMin/scale+8,safe.xMax/scale-8
    return { width = width, height = height, left = left, right = right, scale = scale,
        top = height-safe.yMax/scale+8, bottom = height-safe.yMin/scale-8, center = width/2,
        lane_left = math.max(left,width*.22+8), lane_right = math.min(right,width*.78-8) }
end

function Hud:begin_frame()
    for _, item in pairs(self.entries) do item.used = false end
    self.pointers = nil
    if self.world then return Hud.screen() end
    local scale = ToyUI.overlay_scale()
    self.toy:set_canvas_scale(self.canvas,scale)
    return Hud.screen(scale)
end

function Hud:end_frame()
    local now = U.Time.realtimeSinceStartup
    for _, item in pairs(self.entries) do
        if item.node.activeSelf ~= item.used then item.node:SetActive(item.used) end
        if item.used and item.button then self.toy:tick_control(item,now) end
    end
end

function Hud:card(id,x,y,w,h)
    local item = self.entries[id]
    if not item then
        item = self.toy:paper(self.root,id,true)
        self.entries[id] = item
    end
    item.used = true
    self.toy:layout_paper(item,x,y,w,h)
end

function Hud:hide()
    self:begin_frame()
    self:end_frame()
end

function Hud:shape(id, x, y, w, h, color)
    local item = self.entries[id]
    if not item then
        local node, graphic = image(self.root,id,self.rounded)
        item = { node = node, graphic = graphic, letters = {} }
        self.entries[id] = item
    end
    if item.x ~= x or item.y ~= y or item.w ~= w or item.h ~= h then
        place(item.node,x,y,w,h)
        item.x,item.y,item.w,item.h = x,y,w,h
    end
    if item.color ~= color then item.graphic.color, item.color = color, color end
    item.used = true
    return item
end

function Hud:glyph(index)
    if not self.sprites[index] then
        local x = index % glyphs.columns * glyphs.cell_w
        local y = glyphs.height - (math.floor(index/glyphs.columns)+1)*glyphs.cell_h
        self.sprites[index] = Lifetime.keep(U.Sprite.Create(self.texture,U.Rect(x,y,glyphs.cell_w,glyphs.cell_h),U.Vector2(.5,.5)))
    end
    return self.sprites[index]
end

function Hud:paint(item, text, size, color, shadow)
    if item.text == text and item.size == size and item.ink == color and item.shadow == shadow
        and item.paint_w == item.w and item.paint_h == item.h then return end
    item.text,item.size,item.ink,item.paint_w,item.paint_h = text,size,color,item.w,item.h
    item.shadow = shadow
    local glyph_list, width = {}, 0
    for _, code in utf8.codes(text) do
        local glyph = glyphs.glyphs[code] or glyphs.glyphs[63]
        glyph_list[#glyph_list+1] = glyph
        width = width + glyph[2]
    end
    local scale = math.min(size*ToyUI.text_scale/glyphs.em,
        math.max(1,item.w-8)/math.max(1,width), item.h*1.06/glyphs.cell_h)
    local offset = (item.w-width*scale)/2
    for i, glyph in ipairs(glyph_list) do
        if not item.letters[i] then
            local node, graphic = image(item.node,"letter")
            item.letters[i] = { node=node, graphic=graphic }
        end
        local letter = item.letters[i]
        letter.graphic.color, letter.graphic.sprite = color, self:glyph(glyph[1])
        if shadow and not letter.shadow then
            letter.shadow = letter.node:AddComponent(typeof(U.UI.Shadow))
            letter.shadow.effectDistance = U.Vector2(0,-1)
        end
        if letter.shadow then
            letter.shadow.enabled = shadow ~= nil
            if shadow then letter.shadow.effectColor = shadow end
        end
        place(letter.node,offset-glyphs.pad_x*scale,(item.h-glyphs.cell_h*scale)/2,glyphs.cell_w*scale,glyphs.cell_h*scale)
        letter.node:SetActive(true)
        offset = offset+glyph[2]*scale
    end
    for i = #glyph_list+1, #item.letters do item.letters[i].node:SetActive(false) end
end

function Hud:label(id, text, x, y, w, h, size, color, background)
    local item = self:shape(id,x,y,w,h,background or Hud.panel)
    if color == Hud.gold then color = Hud.palette.honey_ink end
    if color == Hud.peach then color = Hud.palette.muted end
    self:paint(item,text,size or 21,color or Hud.ink)
end

function Hud:button(id, text, x, y, w, h, color, action, style)
    local role = style or (color==Hud.gold and "primary" or color==Hud.mint and "accent" or "neutral")
    local item = self.entries[id]
    if not item then
        item = self.toy:control(self.root,id,role,function()
            local now = U.Time.realtimeSinceStartup
            if item.used and item.action and now >= (item.next_press or 0) then
                item.next_press = now + .3
                self.guard(item.action,now)
            end
        end)
        self.entries[id] = item
    end
    item.used,item.action = true,action
    local fw,fh,ink,shadow = self.toy:layout_control(item,x,y,w,h,role)
    if not item.icon then
        local caption = item.label
        if caption.w~=fw-6 or caption.h~=fh then
            caption.w,caption.h = fw-6,fh
            place(caption.node,3,0,caption.w,caption.h)
        end
        self:paint(caption,text,22,ink,shadow)
    end
end

function Hud:held(id, first, second)
    local item = self.entries[id]
    if not item or not item.used then return false end
    local input = U.Input
    if input.GetKey(first) or input.GetKey(second) then return true end
    if not self.pointers then
        self.pointers = {}
        for i=0,input.touchCount-1 do
            local touch = input.GetTouch(i)
            if touch.phase ~= U.TouchPhase.Ended and touch.phase ~= U.TouchPhase.Canceled then
                self.pointers[#self.pointers+1] = touch.position
            end
        end
        if input.touchCount == 0 and input.GetMouseButton(0) then
            local p=input.mousePosition
            self.pointers[1]=U.Vector2(p.x,p.y)
        end
    end
    for _, position in ipairs(self.pointers) do
        if U.RectTransformUtility.RectangleContainsScreenPoint(item.node.transform,position) then return true end
    end
    return false
end

return Hud
