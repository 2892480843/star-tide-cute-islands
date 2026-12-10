local registry = require("config.world_registry")
local atlas = require("runtime.glyphs")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine

local View = {}
View.__index = View

local LABELS = {
    zip_start = "乘风返航",
    zip_exit = "退出滑索",
    chime_blue = "敲响靛蓝 · 宫",
    chime_cyan = "敲响青瓷 · 商",
    chime_amber = "敲响琥珀 · 羽",
    west_chest = "听风宝箱",
}

local navy = U.Color(0.086, 0.106, 0.20, 0.95)
local gold = U.Color(1, 0.90, 0.60, 1)
local teal = U.Color(0.18, 0.77, 0.71, 1)
local WHITE = U.Color(1, 0.99, 0.95, 1)

local function rect(parent, name)
    local object = U.GameObject(name, typeof(U.RectTransform))
    local t = object.transform
    t:SetParent(parent.transform, false)
    t.anchorMin = U.Vector2(0, 1)
    t.anchorMax = U.Vector2(0, 1)
    t.pivot = U.Vector2(0, 1)
    return object
end

local function place(object, x, y, width, height)
    local t = object.transform
    t.anchoredPosition = U.Vector2(x, -y)
    t.sizeDelta = U.Vector2(width, height)
end

function View.new(hud, clock, activate)
    local root = Lifetime.keep(U.GameObject("star_tide_explore_ui"))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode = U.RenderMode.ScreenSpaceOverlay
    canvas.sortingOrder = 320
    root:AddComponent(typeof(U.UI.GraphicRaycaster))

    local object = rect(root, "explore_interaction")
    local background = object:AddComponent(typeof(U.UI.Image))
    local button = object:AddComponent(typeof(U.UI.Button))
    button.targetGraphic = background
    local accent = rect(object, "accent")
    local accent_image = accent:AddComponent(typeof(U.UI.Image))
    accent_image.color = teal
    accent_image.raycastTarget = false

    local veil = rect(root, "cloud_return_fade")
    veil.transform.anchorMin = U.Vector2(0, 0)
    veil.transform.anchorMax = U.Vector2(1, 1)
    veil.transform.offsetMin = U.Vector2.zero
    veil.transform.offsetMax = U.Vector2.zero
    local fade_image = veil:AddComponent(typeof(U.UI.Image))
    fade_image.raycastTarget = false

    local self = setmetatable({
        hud = hud, root = root, button = object, background = background, accent = accent,
        fade_object = veil, fade_image = fade_image, letters = {}, next_press = 0,
    }, View)
    object:SetActive(false)
    veil:SetActive(false)
    button.onClick:AddListener(function()
        local now = clock()
        if self.target and now >= self.next_press then
            self.next_press = now + registry.gameplay.hud.tap_throttle_ms / 1000
            activate(self.target, now)
        end
    end)
    return self
end

function View:fade(alpha)
    self.fade_image.color = U.Color(WHITE.r, WHITE.g, WHITE.b, alpha)
    if self.fade_object.activeSelf ~= (alpha > 0) then
        self.fade_object:SetActive(alpha > 0)
    end
end

function View:set_label(message, width, height, shade)
    if self.message == message and self.width == width and self.height == height then
        return
    end
    self.message, self.width, self.height = message, width, height
    local letters, advances = {}, 0
    for _, code in utf8.codes(message) do
        local glyph = atlas.glyphs[code] or atlas.glyphs[63]
        letters[#letters + 1] = glyph
        advances = advances + glyph[2]
    end
    local scale = math.min(height * 0.58 / atlas.em, height / atlas.cell_h, (width - 15) / advances)
    local x = (width - advances * scale) / 2
    local y = (height - atlas.cell_h * scale) / 2
    for i, glyph in ipairs(letters) do
        local letter = self.letters[i]
        if not letter then
            local object = rect(self.button, "glyph")
            local image = object:AddComponent(typeof(U.UI.Image))
            image.raycastTarget = false
            letter = { object = object, image = image }
            self.letters[i] = letter
        end
        letter.image.sprite = self.hud:sprite(glyph[1])
        letter.image.color = shade
        place(letter.object, x - atlas.pad_x * scale, y, atlas.cell_w * scale, atlas.cell_h * scale)
        letter.object:SetActive(true)
        x = x + glyph[2] * scale
    end
    for i = #letters + 1, #self.letters do
        self.letters[i].object:SetActive(false)
    end
end

function View:update(id)
    self.target = id
    if self.button.activeSelf ~= (id ~= nil) then
        self.button:SetActive(id ~= nil)
    end
    if not id then
        return
    end
    local screen_w, screen_h = U.Screen.width, U.Screen.height
    local safe = U.Screen.safeArea
    local safe_left = math.max(safe.xMin, screen_w * 0.225)
    local safe_right = math.min(safe.xMax, screen_w * 0.775)
    local maximum_width = safe_right - safe_left - 14
    local minimum_hit = registry.gameplay.hud.min_touch_px
    local height = math.max(minimum_hit, screen_h * 0.065)
    local width = math.min(maximum_width, math.max(146, height * 3.75))
    local x, y = (safe_left + safe_right) / 2, screen_h * 0.54
    if id == "zip_exit" then
        y = screen_h * 0.28
    else
        local camera = U.Camera.main
        local point = registry.anchors[id].position
        if camera then
            local projected = camera:WorldToScreenPoint(U.Vector3(point.x, point.y + 2.55, point.z))
            if projected.z > 0 then
                x, y = projected.x, screen_h - projected.y
            end
        end
    end
    x = math.max(safe_left + width / 2, math.min(safe_right - width / 2, x))
    local top = math.max(screen_h - safe.yMax + height / 2, screen_h * 0.26)
    local bottom = math.min(screen_h - safe.yMin - height / 2 - 8, screen_h * 0.69)
    y = math.max(top, math.min(bottom, y))
    place(self.button, x - width / 2, y - height / 2, width, height)
    place(self.accent, 0, 0, math.max(2, height * 0.038), height)
    self.background.color = id == "zip_start" and gold or navy
    self:set_label(LABELS[id], width, height, id == "zip_start" and navy or gold)
end

return View
