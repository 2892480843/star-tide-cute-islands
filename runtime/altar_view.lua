local atlas = require("runtime.glyphs")
local Lifetime = require("runtime.lifetime")
local Layout = require("runtime.hud_layout")
local registry = require("config.world_registry")
local U = CS.UnityEngine
local View = {}
View.__index = View

local PANEL = U.Color(0.086, 0.106, 0.20, 0.94)
local INK = U.Color(0.96, 0.95, 0.89, 1)
local GOLD = U.Color(1, 0.90, 0.60, 1)
local TEAL = U.Color(0.18, 0.77, 0.71, 1)
local MUTED = U.Color(0.72, 0.80, 0.84, 1)
local SHADE = U.Color(0.14, 0.21, 0.31, 0.96)

local function rectangle(parent, name)
    local object = U.GameObject(name, typeof(U.RectTransform))
    local r = object.transform
    r:SetParent(parent.transform, false)
    r.anchorMin, r.anchorMax = U.Vector2(0, 1), U.Vector2(0, 1)
    r.pivot = U.Vector2(0, 1)
    return object
end

local function place(object, x, y, w, h)
    object.transform.anchoredPosition = U.Vector2(x, -y)
    object.transform.sizeDelta = U.Vector2(w, h)
end

local function visible(object, show)
    if object.activeSelf ~= show then
        object:SetActive(show)
    end
end

local function image(parent, name, color)
    local object = rectangle(parent, name)
    local graphic = object:AddComponent(typeof(U.UI.Image))
    graphic.color, graphic.raycastTarget = color, false
    return object, graphic
end

local function label(parent, name)
    return { root = rectangle(parent, name), letters = {} }
end

local function text(view, node, value, x, y, width, height, size, color)
    if node.value == value and node.w == width and node.h == height and node.x == x and node.y == y
        and node.size == size and node.color == color then
        return
    end
    node.value, node.w, node.h, node.x, node.y, node.size = value, width, height, x, y, size
    node.color = color
    local glyphs, advance = {}, 0
    for _, code in utf8.codes(value) do
        local glyph = atlas.glyphs[code] or atlas.glyphs[63]
        glyphs[#glyphs + 1] = glyph
        advance = advance + glyph[2]
    end
    local scale = math.min(size / atlas.em, height / atlas.cell_h, (width - 8) / math.max(1, advance))
    local offset, top = (width - scale * advance) / 2, y + (height - atlas.cell_h * scale) / 2
    for i, glyph in ipairs(glyphs) do
        local letter = node.letters[i]
        if not letter then
            local object, graphic = image(node.root, "glyph", color)
            letter = { object = object, graphic = graphic }
            node.letters[i] = letter
        end
        letter.graphic.sprite, letter.graphic.color = view.hud:sprite(glyph[1]), color
        place(letter.object, x + offset - atlas.pad_x * scale, top, atlas.cell_w * scale, atlas.cell_h * scale)
        visible(letter.object, true)
        offset = offset + glyph[2] * scale
    end
    for i = #glyphs + 1, #node.letters do
        visible(node.letters[i].object, false)
    end
end

local function button(view, parent, name, action)
    local object, bg = image(parent, name, PANEL)
    local control = object:AddComponent(typeof(U.UI.Button))
    control.targetGraphic = bg
    bg.raycastTarget = true
    control.onClick:AddListener(function()
        local now = view.clock()
        if now >= view.next_press then
            view.next_press = now + registry.gameplay.hud.tap_throttle_ms / 1000
            action(now)
        end
    end)
    return { object = object, bg = bg, caption = label(object, "label") }
end

local function draw_button(view, entry, value, x, y, w, h, color, ink)
    place(entry.object, x, y, w, h)
    entry.bg.color = color
    text(view, entry.caption, value, 0, 0, w, h, h * 0.47, ink)
end

function View.new(hud, clock, action)
    local root = Lifetime.keep(U.GameObject("star_tide_altar_ui"))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode, canvas.sortingOrder = U.RenderMode.ScreenSpaceOverlay, 330
    root:AddComponent(typeof(U.UI.GraphicRaycaster))
    local self = setmetatable({ root = root, hud = hud, clock = clock, next_press = 0 }, View)
    self.mount = button(self, root, "kite_toggle", action.mount)
    self.skip = button(self, root, "skip_review", action.skip)
    self.card = image(root, "altar_prompt", PANEL)
    self.title = label(self.card, "item_name")
    self.hint = label(self.card, "source_hint")
    self.offer = button(self, self.card, "offer_curio", action.offer)
    self.cancel = button(self, self.card, "cancel_offer", action.cancel)
    for _, o in ipairs({ self.mount.object, self.skip.object, self.card }) do
        visible(o, false)
    end
    return self
end

local function text_right(label_data)
    for i = #label_data.letters, 1, -1 do
        local letter = label_data.letters[i].object
        if letter.activeInHierarchy then
            return letter.transform.position.x + letter.transform.sizeDelta.x
        end
    end
    return 0
end

function View:draw_mount(mounted, enabled, safe, w, h)
    local guide_x = self.hud.guide.object.transform.position.x
    local header = self.hud.top.transform
    local height = math.max(registry.gameplay.hud.min_touch_px, header.sizeDelta.y)
    local width = Layout.shortcut_width(w, h, height, math.max(96, height * 1.42))
    local margin = math.max(5, h * 0.009)
    local x, y = guide_x - width - margin, h - header.position.y
    if x < text_right(self.hud.quest) + margin then
        x = nil
    end
    x, y, width = Layout.shortcut(w, h, safe, x, y, width, height, "right", y + height + margin)
    local bg = enabled and (mounted and TEAL or SHADE) or PANEL
    local ink = enabled and (mounted and PANEL or GOLD) or MUTED
    draw_button(self, self.mount, mounted and "收起飞鸢" or "唤出飞鸢", x, y, width, height, bg, ink)
end

local function compass(to, from)
    local dx, dz = to.x - from.x, to.z - from.z
    local sector = math.floor((math.atan(dx, dz) + math.pi / 8) / (math.pi / 4)) % 8 + 1
    local dirs = { "北", "东北", "东", "东南", "南", "西南", "西", "西北" }
    return dirs[sector] .. " " .. math.floor(math.sqrt(dx * dx + dz * dz) + 0.5) .. "m"
end

local function source(index, state)
    if index == 1 then
        return registry.anchors.workshop_furnace.position, "百工灯坊 · 控火炼造"
    elseif index == 2 then
        if (state.inventory_map.mat_cloud_feather or 0) > 0 then
            return registry.anchors.workshop_furnace.position, "百工灯坊 · 加流云羽炼造"
        end
        return registry.anchors.collect_15.position, "采星梯田 · 拾流云羽后炼造"
    elseif state.west_chest_claimed then
        return registry.anchors.workshop_furnace.position, "百工灯坊 · 加青瓷片炼造"
    elseif state.puzzle_west_solved then
        return registry.anchors.west_chest.position, "听风阁楼二层 · 开宝箱"
    end
    return registry.anchors.chime_blue.position, "听风阁楼 · 解谜开宝箱"
end

function View:draw_card(data, screen_w, screen_h, safe, hit)
    local row = hit * 0.63
    local left, right = Layout.lane(screen_w, safe)
    local width = math.min(right - left, math.max(215, 4.30 * hit))
    local height = hit + row + 9
    local slot = registry.altar_slots[data.slot]
    local point = registry.anchors[slot.anchor_id].position
    local camera = CS.DouyinCameraService.GetCamera()
    local x, y = screen_w / 2, screen_h * 0.48
    if camera then
        local p = camera:WorldToScreenPoint(U.Vector3(point.x, point.y + 1.52, point.z))
        if p.z > 0 then
            x, y = p.x, screen_h - p.y
        end
    end
    x = math.max(left + width / 2, math.min(right - width / 2, x))
    y = math.max(screen_h - safe.yMax, math.min(screen_h - safe.yMin - height,
        math.max(screen_h * 0.29, math.min(screen_h * 0.58, y))))
    place(self.card, x - width / 2, y, width, height)
    local name = registry.items[slot.item_id].name
    local slot_label = string.char(64 + data.slot) .. " · " .. name
    text(self, self.title, data.has and slot_label or "缺少 " .. name, 4, 0, width - 8, row, hit * 0.39, GOLD)
    visible(self.hint.root, not data.has)
    visible(self.offer.object, data.has)
    visible(self.cancel.object, data.has and data.confirming)
    if data.has then
        local cancel_width = data.confirming and hit * 1.18 or 0
        draw_button(self, self.offer, data.confirming and "确认供奉" or "供奉信物", 5, row,
            width - cancel_width - 10, hit, TEAL, PANEL)
        if data.confirming then
            draw_button(self, self.cancel, "取消", width - cancel_width - 2, row, cancel_width - 3, hit, SHADE, INK)
        end
    else
        local target, guidance = source(data.slot, data.state)
        text(self, self.hint, guidance .. "  " .. compass(target, data.position),
            4, row, width - 8, hit, hit * 0.33, MUTED)
    end
end

function View:update(data)
    local w, h, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    local hit = math.max(registry.gameplay.hud.min_touch_px, h * 0.058)
    visible(self.mount.object, data.mount_unlocked and self.hud.top.activeInHierarchy)
    visible(self.skip.object, data.review)
    visible(self.card, data.slot ~= nil)
    if self.mount.object.activeSelf then
        self:draw_mount(data.mounted, data.mount_enabled, safe, w, h)
    end
    if data.review then
        local left, right = Layout.lane(w, safe)
        local width = math.min(right - left - 6, math.max(135, hit * 2.75))
        local bottom = math.min(h - safe.yMin, h * 0.88)
        draw_button(self, self.skip, "跳过观赏", right - width - 6, bottom - hit, width, hit, PANEL, GOLD)
    end
    if data.slot then
        self:draw_card(data, w, h, safe, hit)
    end
end

View.ui = { place = place, visible = visible, image = image, label = label, text = text,
    button = button, draw_button = draw_button }

return View
