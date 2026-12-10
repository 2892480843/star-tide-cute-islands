local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local atlas = require("runtime.glyphs")
local Atlas = require("runtime.glyph_atlas")
local Lifetime = require("runtime.lifetime")
local Layout = require("runtime.hud_layout")
local U = CS.UnityEngine

local Hud = {}
Hud.__index = Hud

local TOUCH_MIN = registry.gameplay.hud.min_touch_px
local THROTTLE = registry.gameplay.hud.tap_throttle_ms / 1000
local CRAFT_TAPS = registry.gameplay.craft.taps
local palette = {
    panel = U.Color(0.086, 0.106, 0.20, 0.94),
    line = U.Color(0.34, 0.54, 0.59, 0.85),
    button = U.Color(0.17, 0.24, 0.35, 0.98),
    tile = U.Color(0.15, 0.20, 0.31, 0.86),
    ink = U.Color(0.96, 0.95, 0.89, 1),
    muted = U.Color(0.66, 0.73, 0.79, 1),
    teal = U.Color(0.18, 0.77, 0.71, 1),
    amber = U.Color(1, 0.72, 0.10, 1),
    gold = U.Color(1, 0.90, 0.60, 1),
    dim = U.Color(0.27, 0.33, 0.43, 1),
}
local craft_palette = {
    panel = U.Color(0.10, 0.15, 0.27, 0.88),
    status = U.Color(0.07, 0.10, 0.18, 0.86),
    cyan = U.Color(0.24, 0.71, 0.84, 1),
}

local function craft_mask()
    local size, radius = 24, 9
    local texture = Lifetime.keep(U.Texture2D(size, size, U.TextureFormat.RGBA32, false))
    texture.name, texture.wrapMode = "star_tide_craft_mask", U.TextureWrapMode.Clamp
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local dx = math.max(0, radius - x - 0.5, x + 0.5 - size + radius)
            local dy = math.max(0, radius - y - 0.5, y + 0.5 - size + radius)
            local alpha = math.max(0, math.min(1, radius + 0.5 - math.sqrt(dx * dx + dy * dy)))
            texture:SetPixel(x, y, U.Color(1, 1, 1, alpha))
        end
    end
    texture:Apply(false, true)
    return Lifetime.keep(U.Sprite.Create(texture, U.Rect(0, 0, size, size), U.Vector2(0.5, 0.5), 100, 0,
        U.SpriteMeshType.FullRect, U.Vector4(radius, radius, radius, radius)))
end

local function rect(parent, name)
    local object = U.GameObject(name, typeof(U.RectTransform))
    local r = object.transform
    r:SetParent(parent.transform, false)
    r.anchorMin = U.Vector2(0, 1)
    r.anchorMax = U.Vector2(0, 1)
    r.pivot = U.Vector2(0, 1)
    return object
end

local function place(object, x, y, w, h)
    local r = object.transform
    r.anchoredPosition = U.Vector2(x, -y)
    r.sizeDelta = U.Vector2(w, h)
end

local function block(parent, name, color)
    local object = rect(parent, name)
    local image = object:AddComponent(typeof(U.UI.Image))
    image.color = color
    image.raycastTarget = false
    return object, image
end

local function label(parent, name)
    local object = rect(parent, name)
    return { object = object, letters = {} }
end

local function change(object, on)
    if object and object.activeSelf ~= on then
        object:SetActive(on)
    end
end

local function paint(image, color)
    image.color = color
end

local function text(hud, node, value, x, y, w, h, size, color, alignment)
    if node.value == value and node.x == x and node.y == y and node.w == w and
        node.h == h and node.size == size and node.color == color and node.alignment == alignment then
        return
    end
    node.value, node.x, node.y, node.w, node.h = value, x, y, w, h
    node.size, node.color, node.alignment = size, color, alignment

    local length, total, glyphs = 0, 0, {}
    for _, code in utf8.codes(value) do
        local glyph = atlas.glyphs[code] or atlas.glyphs[63]
        length = length + 1
        glyphs[length] = glyph
        total = total + glyph[2]
    end
    local scale = math.min(size / atlas.em, w / math.max(1, total), h / atlas.cell_h)
    local offset = alignment == "left" and 0 or (w - total * scale) / 2
    local top = y + (h - atlas.cell_h * scale) / 2
    for i = 1, length do
        local letter = node.letters[i]
        if not letter then
            local object, image = block(node.object, "glyph", color)
            letter = { object = object, image = image }
            node.letters[i] = letter
        end
        local glyph = glyphs[i]
        letter.image.sprite = hud:sprite(glyph[1])
        letter.image.color = color
        place(letter.object, x + offset - atlas.pad_x * scale, top, atlas.cell_w * scale, atlas.cell_h * scale)
        change(letter.object, true)
        offset = offset + glyph[2] * scale
    end
    for i = length + 1, #node.letters do
        change(node.letters[i].object, false)
    end
end

local function button(hud, parent, name, on_click)
    local object, image = block(parent, name, palette.button)
    image.raycastTarget = true
    local control = object:AddComponent(typeof(U.UI.Button))
    control.targetGraphic = image
    local next_press = 0
    control.onClick:AddListener(function()
        local now = hud.clock()
        if now >= next_press then
            next_press = now + THROTTLE
            on_click(now)
        end
    end)
    return { object = object, image = image, control = control, label = label(object, "label") }
end

local function button_text(hud, entry, value, w, h, size, background, foreground)
    paint(entry.image, background or palette.button)
    text(hud, entry.label, value, 4, 0, math.max(1, w - 8), h, size, foreground or palette.ink)
end

function Hud.new(clock, actions)
    local atlas_texture = Atlas.texture(atlas, "star_tide_phase2_glyph_atlas")
    local root = Lifetime.keep(U.GameObject("star_tide_hud"))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode = U.RenderMode.ScreenSpaceOverlay
    canvas.sortingOrder = 250
    root:AddComponent(typeof(U.UI.GraphicRaycaster))

    local self = setmetatable({
        root = root, clock = clock, actions = actions,
        texture = atlas_texture, sprites = {}, pickups = {},
    }, Hud)
    self.top = block(root, "mission_hud", palette.panel)
    self.accent = block(self.top, "accent", palette.teal)
    self.quest = label(self.top, "quest")
    self.guide = button(self, self.top, "guide_button", actions.guide)
    self.inventory = button(self, self.top, "inventory_button", actions.inventory)
    self.popup = button(self, root, "furnace_button", actions.craft)
    self.toast = block(root, "notice", palette.panel)
    self.toast_label = label(self.toast, "label")
    change(self.top, false)
    change(self.popup.object, false)
    change(self.toast, false)
    return self
end

function Hud:sprite(index)
    local sprite = self.sprites[index]
    if not sprite then
        local x = index % atlas.columns * atlas.cell_w
        local y = self.texture.height - (math.floor(index / atlas.columns) + 1) * atlas.cell_h
        sprite = Lifetime.keep(U.Sprite.Create(self.texture,
            U.Rect(x, y, atlas.cell_w, atlas.cell_h), U.Vector2(0.5, 0.5), 100))
        self.sprites[index] = sprite
    end
    return sprite
end

function Hud:viewport()
    local w, h = U.Screen.width, U.Screen.height
    local area = U.Screen.safeArea
    if self.width == w and self.height == h and
        self.safe_x == area.x and self.safe_y == area.y and
        self.safe_w == area.width and self.safe_h == area.height then
        return
    end
    self.width, self.height = w, h
    self.safe_x, self.safe_y, self.safe_w, self.safe_h = area.x, area.y, area.width, area.height
    local margin = math.max(7, h * 0.018)
    self.scale = math.max(0.45, math.min(w / 1000, h / 560))
    self.touch = math.max(TOUCH_MIN, 44 * self.scale)
    local x = math.max(area.xMin, w * 0.225) + margin / 2
    local right = math.min(area.xMax, w * 0.775) - margin / 2
    self.lane_middle, self.lane_width = (x + right) / 2, math.max(0, right - x)
    self.safe_top = h - area.yMax
    self.safe_bottom = h - area.yMin
    self.top_y = math.max(self.safe_top + margin, h * 0.065)
    self.modal_y = math.max(self.safe_top + margin, h * 0.18)
    self.modal_width = math.min(self.lane_width, 626 * self.scale)
    self.toast_y = self.top_y + self.touch + margin
end

function Hud:update_top(guide, now)
    change(self.top, now >= guide.hud_at)
    if now < guide.hud_at then
        return
    end
    local scale, h = self.scale, self.touch
    local control_w = math.max(TOUCH_MIN, 66 * scale)
    local left = self.lane_middle - self.safe_x
    local right = self.safe_x + self.safe_w - self.lane_middle
    local cap = math.max(control_w * 2 + 8, Layout.bar_width(self.width, self.height, h))
    local w = math.min(2 * math.min(left, right) - 12, 710 * scale, cap)
    local quest_w = w - control_w * 2 - 19 * scale
    place(self.top, self.lane_middle - w / 2, self.top_y, w, h)
    place(self.accent, 0, 0, math.max(2, 3 * scale), h)
    place(self.guide.object, w - control_w * 2 - 2 * scale, 0, control_w, h)
    place(self.inventory.object, w - control_w, 0, control_w, h)
    local quest, progress = guide:quest()
    local value = quest and string.format("%s   %s   %d / %d", quest.label, quest.text, progress, quest.target) or "主线已完成"
    if quest and quest_w < 110 then
        value = string.format("%s %d/%d", quest.label, progress, quest.target)
    end
    text(self, self.quest, value, 12 * scale, 0, math.max(1, quest_w), h, 20 * scale, palette.ink, "left")
    local remaining = math.ceil(guide.next_guide_at - now)
    self.guide.control.interactable = quest ~= nil and remaining <= 0 and self.crafting == nil
    self.inventory.control.interactable = self.crafting == nil
    local guide_text = remaining > 0 and string.format("%ds", remaining) or "指引"
    button_text(self, self.guide, guide_text, control_w, h, 18 * scale)
    button_text(self, self.inventory, "背包", control_w, h, 18 * scale)
end

function Hud:update_furnace(near, station)
    local visible = near and not self.crafting and not self.bag
    change(self.popup.object, visible)
    if not visible then
        return
    end
    local size, h = self.scale, self.touch
    local w = math.min(self.lane_width, math.max(120, 156 * size))
    local x, y = self.lane_middle, self.height * 0.56
    local camera = U.Camera.main
    if camera then
        local screen = camera:WorldToScreenPoint(U.Vector3(station.x, station.y + 1.85, station.z))
        if screen.z > 0 then
            x = screen.x
            y = self.height - screen.y
        end
    end
    local inset = (self.lane_width - w) / 2
    x = math.max(self.lane_middle - inset, math.min(self.lane_middle + inset, x))
    y = math.max(self.toast_y + 36 * size, math.min(self.safe_bottom - h - 10, y))
    place(self.popup.object, x - w / 2, y, w, h)
    button_text(self, self.popup, "开始炼造", w, h, 22 * size, palette.amber, palette.panel)
end

function Hud:notify(message, now)
    self.notice = message
    self.notice_until = now + 2.6
end

function Hud:show_pickup(position, item_name, now, amount)
    local record
    for _, pickup in ipairs(self.pickups) do
        if not pickup.start then
            record = pickup
            break
        end
    end
    if not record then
        if #self.pickups == 8 then
            return
        end
        record = label(self.root, "pickup_float")
        self.pickups[#self.pickups + 1] = record
    end
    record.point = position
    record.message = "+" .. tostring(amount or 1) .. " " .. item_name
    record.start = now
end

function Hud:update_notices(now)
    local show = self.notice_until ~= nil and now < self.notice_until
    change(self.toast, show)
    if show then
        local s = self.scale
        local w, h = math.min(self.lane_width, 370 * s), 38 * s
        place(self.toast, self.lane_middle - w / 2, self.toast_y, w, h)
        text(self, self.toast_label, self.notice, 8, 0, w - 16, h, 18 * s, palette.gold)
    end
    local camera = U.Camera.main
    for _, pickup in ipairs(self.pickups) do
        local elapsed = pickup.start and now - pickup.start
        local screen
        if elapsed and elapsed < 1.6 and camera then
            local p = pickup.point
            screen = camera:WorldToScreenPoint(U.Vector3(p.x, p.y + 0.9 + elapsed * 0.7, p.z))
        elseif elapsed and elapsed >= 1.6 then
            pickup.start = nil
        end
        local visible = screen ~= nil and screen.z > 0
        change(pickup.object, visible)
        if visible then
            local w, h = 145 * self.scale, 36 * self.scale
            place(pickup.object, screen.x - w / 2, self.height - screen.y, w, h)
            text(self, pickup, pickup.message, 0, 0, w, h, 20 * self.scale, palette.gold)
        end
    end
end

function Hud:open_bag()
    if self.bag or self.crafting then
        return
    end
    local panel = block(self.root, "inventory_panel", palette.panel)
    local bag = { panel = panel, tab = "inventory", tiles = {}, version = -1 }
    self.bag = bag
    bag.inventory = button(self, panel, "inventory_tab", function() bag.tab = "inventory" end)
    bag.codex = button(self, panel, "codex_tab", function() bag.tab = "codex" end)
    bag.exit = button(self, panel, "close_inventory", function() self:close_bag() end)
    bag.tally = label(panel, "tally")
    for _, id in ipairs(registry.codex_item_ids) do
        local background = block(panel, id, palette.tile)
        bag.tiles[#bag.tiles + 1] = {
            item_id = id, background = background, title = label(background, "item_name"),
            value = label(background, "item_value"),
        }
    end
end

function Hud:close_bag()
    if self.bag then
        self.bag.panel:SetActive(false)
        U.Object.Destroy(self.bag.panel)
        self.bag = nil
    end
end

function Hud:update_bag(state, version)
    local bag = self.bag
    if not bag then
        return
    end
    local w, y, s, hit = self.modal_width, self.modal_y, self.scale, self.touch
    if bag.version == version and bag.current_tab == bag.tab and bag.width == w and bag.y == y and bag.scale == s then
        return
    end
    bag.version, bag.current_tab, bag.width, bag.y, bag.scale = version, bag.tab, w, y, s
    local pad, tab_w = 8 * s, math.max(TOUCH_MIN, 79 * s)
    local row_h = math.min(49 * s, (self.safe_bottom - y - hit - pad * 8 - 22 * s) / 5)
    local panel_h = hit + pad * 8 + row_h * 5 + 22 * s
    local cell_w = (w - pad * 3) / 2
    local codex = bag.tab == "codex"
    place(bag.panel, self.lane_middle - w / 2, y, w, panel_h)
    place(bag.inventory.object, pad, pad, tab_w, hit)
    place(bag.codex.object, pad * 2 + tab_w, pad, tab_w, hit)
    place(bag.exit.object, w - hit - pad, pad, hit, hit)
    button_text(self, bag.inventory, "背包", tab_w, hit, 19 * s,
        codex and palette.button or palette.teal, codex and palette.ink or palette.panel)
    button_text(self, bag.codex, "图鉴", tab_w, hit, 19 * s,
        codex and palette.teal or palette.button, codex and palette.panel or palette.ink)
    button_text(self, bag.exit, "关闭", hit, hit, 18 * s)
    local unlocked = {}
    for _, item_id in ipairs(state.codex_unlocked_list) do
        unlocked[item_id] = true
    end
    local tally = codex and string.format("已收录 %d / 10", #state.codex_unlocked_list) or "材料与奇物"
    text(self, bag.tally, tally, pad, hit + pad * 2, w - pad * 2, 22 * s, 16 * s, palette.muted, "left")
    for i, tile in ipairs(bag.tiles) do
        local name = registry.items[tile.item_id].name
        local quantity = PlayerState.quantity(state, tile.item_id)
        local obtained = unlocked[tile.item_id]
        local value = codex and (obtained and "已收录" or "未收录") or tostring(quantity)
        local top = hit + pad * (3 + math.floor((i - 1) / 2)) + 22 * s + math.floor((i - 1) / 2) * row_h
        place(tile.background, pad + (i - 1) % 2 * (cell_w + pad), top, cell_w, row_h)
        text(self, tile.title, name, pad, 0, cell_w * 0.66 - pad, row_h, 18 * s,
            (codex and not obtained) and palette.muted or palette.ink, "left")
        text(self, tile.value, value, cell_w * 0.66, 0, cell_w * 0.34 - pad, row_h, 16 * s,
            codex and obtained and palette.teal or palette.muted)
    end
end

function Hud:open_craft()
    self:close_bag()
    self.craft_mask = self.craft_mask or craft_mask()
    local panel, panel_image = block(self.root, "craft_panel", craft_palette.panel)
    local craft = { panel = panel }
    self.crafting = craft
    local status, status_image = block(panel, "craft_status", craft_palette.status)
    craft.status = status
    craft.title = label(panel, "title")
    craft.time = label(panel, "time")
    craft.remaining = label(panel, "remaining")
    craft.score = label(panel, "score")
    craft.exit = button(self, panel, "exit_craft", self.actions.exit)
    craft.hit = button(self, panel, "quench", self.actions.tap)
    craft.feather = button(self, panel, "aux_feather", function(now) self.actions.ingredient("mat_cloud_feather", now) end)
    craft.shard = button(self, panel, "aux_shard", function(now) self.actions.ingredient("mat_celadon_shard", now) end)
    craft.track = block(panel, "heat_track", palette.dim)
    craft.cyan = block(craft.track, "cyan_zone", craft_palette.cyan)
    craft.gold = block(craft.track, "gold_zone", palette.amber)
    craft.cursor = block(craft.track, "cursor", palette.ink)
    for _, image in ipairs({ panel_image, status_image, craft.exit.image, craft.hit.image,
        craft.feather.image, craft.shard.image }) do
        image.sprite, image.type = self.craft_mask, U.UI.Image.Type.Sliced
    end
end

function Hud:close_craft()
    if self.crafting then
        self.crafting.panel:SetActive(false)
        U.Object.Destroy(self.crafting.panel)
        self.crafting = nil
    end
end

function Hud:update_craft(view)
    local craft = self.crafting
    if not craft or not view then
        return
    end
    local s, hit, w = self.scale, self.touch, self.modal_width
    local pad = math.max(5, 10 * s)
    local y = math.min(self.modal_y, math.max(self.toast_y + 12 * s, self.height * 0.20))
    local track_h = math.max(18, 21 * s)
    local info_h = math.max(20, 30 * s)
    local track_y = hit + 2 * pad
    local aux_y = track_y + track_h + info_h + pad
    local hit_y = aux_y + hit + pad
    local height = hit_y + hit + pad
    y = math.max(self.safe_top + 4, math.min(y, self.safe_bottom - height - pad))
    local span = w - pad * 4
    local aux_w = (w - pad * 3) / 2
    local hit_w = math.min(w - pad * 2, math.max(132, 215 * s))
    local top_w = w - hit - pad * 3
    local status_w = math.min(top_w * 0.48, math.max(102 * s, hit * 1.5))
    local status_x = pad + top_w - status_w
    if craft.layout_w ~= w or craft.layout_y ~= y or craft.layout_scale ~= s then
        craft.layout_w, craft.layout_y, craft.layout_scale = w, y, s
        place(craft.panel, self.lane_middle - w / 2, y, w, height)
        place(craft.exit.object, w - hit - pad, pad, hit, hit)
        place(craft.status, status_x, pad, status_w, hit)
        place(craft.track, pad * 2, track_y, span, track_h)
        place(craft.feather.object, pad, aux_y, aux_w, hit)
        place(craft.shard.object, pad * 2 + aux_w, aux_y, aux_w, hit)
        place(craft.hit.object, (w - hit_w) / 2, hit_y, hit_w, hit)
    end
    local cyan, gold = (view.teal_width + view.gold_width) * span, view.gold_width * span
    if craft.gold_width ~= view.gold_width or craft.span ~= span then
        craft.gold_width, craft.span = view.gold_width, span
        place(craft.cyan, (span - cyan) / 2, 0, cyan, track_h)
        place(craft.gold, (span - gold) / 2, 0, gold, track_h)
    end
    place(craft.cursor, view.position * span - 2 * s, -4 * s, math.max(3, 4 * s), track_h + 8 * s)
    text(self, craft.title, "百工奇物灯坊", pad, pad, top_w - status_w - pad, hit, 24 * s, palette.ink, "left")
    text(self, craft.time, string.format("%d 秒", view.seconds), status_x, pad,
        status_w, hit * 0.53, 22 * s, palette.gold)
    text(self, craft.remaining, string.format("可淬火 %d / %d", CRAFT_TAPS - #view.hits, CRAFT_TAPS),
        status_x + 3, pad + hit * 0.50, status_w - 6, hit * 0.43, 16 * s, palette.ink)
    text(self, craft.score, string.format("得分 %d / 6", view.score),
        pad, track_y + track_h, w - pad * 2, info_h, 17 * s, palette.ink)
    button_text(self, craft.exit, "退出", hit, hit, 18 * s)
    button_text(self, craft.hit, "淬火", hit_w, hit, 24 * s, palette.amber, palette.panel)
    for _, choice in ipairs({
        { craft.feather, "mat_cloud_feather", view.feather },
        { craft.shard, "mat_celadon_shard", view.shard },
    }) do
        local entry, id, count = choice[1], choice[2], choice[3]
        local selected = view.ingredient == id
        entry.control.interactable = count > 0 and #view.hits == 0
        local value = registry.items[id].name .. (selected and " 已选" or " ×" .. tostring(count))
        button_text(self, entry, value, aux_w, hit, 18 * s,
            selected and craft_palette.cyan or palette.button, selected and palette.panel or palette.ink)
    end
end

return Hud
