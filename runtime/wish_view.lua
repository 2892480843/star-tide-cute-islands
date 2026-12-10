local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Room = require("modules.wish_room")
local Lifetime = require("runtime.lifetime")
local Layout = require("runtime.hud_layout")
local ui = require("runtime.altar_view").ui
local U = CS.UnityEngine

local View = {}
View.__index = View
local PANEL = U.Color(0.086, 0.106, 0.20, 0.96)
local TILE = U.Color(0.16, 0.23, 0.34, 1)
local GOLD = U.Color(1, 0.90, 0.60, 1)
local TEAL = U.Color(0.18, 0.77, 0.71, 1)
local INK = U.Color(0.96, 0.95, 0.89, 1)
local SMOKE = U.Color(0.57, 0.65, 0.70, 1)
local VEIL = U.Color(0.066, 0.13, 0.23, 0.29)
local EXIT = U.Color(0.086, 0.106, 0.20, 0.58)
local SHORT_NAMES = { "暖玉", "青莲", "星鲤", "凌霄" }

local function canvas(name, order)
    local root = Lifetime.keep(U.GameObject(name))
    local layer = root:AddComponent(typeof(U.Canvas))
    layer.renderMode, layer.sortingOrder = U.RenderMode.ScreenSpaceOverlay, order
    root:AddComponent(typeof(U.UI.GraphicRaycaster))
    return root
end

function View.new(hud, clock, actions)
    local root = canvas("star_tide_wish_ui", 340)
    local clean = canvas("star_tide_clean_exit", 430)
    local self = setmetatable({ root = root, clean = clean, hud = hud, clock = clock,
        next_press = 0, lanterns = {}, wishes = {}, page = 1 }, View)
    self.clean_toggle = ui.button(self, root, "clean_photo_toggle", actions.clean)
    self.clean_exit = ui.button(self, clean, "clean_photo_exit", actions.exit)
    self.wish_prompt = ui.button(self, root, "wish_launch_prompt", actions.open)
    self.photo_prompt = ui.button(self, root, "photo_spot_prompt", actions.photo)
    self.modal = ui.image(root, "wish_picker", PANEL)
    self.modal_title = ui.label(self.modal, "wish_title")
    self.modal_close = ui.button(self, self.modal, "wish_close", actions.close)
    self.modal_page = ui.button(self, self.modal, "wish_page", function()
        self.page = self.page % self.pages + 1
    end)
    self.lantern_page = 1
    self.modal_lantern_page = ui.button(self, self.modal, "wish_lantern_page", function()
        self.lantern_page = self.lantern_page == 1 and 2 or 1
    end)
    for index = 1, #Room.lantern_ids do
        self.lanterns[index] = ui.button(self, self.modal, "wish_lantern_" .. index, function()
            actions.variant(index)
        end)
    end
    for index = 1, #registry.wishes do
        local entry = ui.button(self, self.modal, "wish_phrase_" .. index, function()
            actions.wish(index)
        end)
        entry.first_line = ui.label(entry.object, "first_line")
        entry.second_line = ui.label(entry.object, "second_line")
        self.wishes[index] = entry
    end
    self.progress = ui.image(self.modal, "wish_progress", TILE)
    self.fill = ui.image(self.progress, "wish_progress_fill", TEAL)
    self.progress_label = ui.label(self.modal, "wish_progress_text")
    self.release = ui.button(self, self.modal, "wish_release", actions.release)
    self.announcement = ui.image(root, "wish_announcement", VEIL)
    self.headline_card = ui.image(self.announcement, "wish_announcement_card", PANEL)
    self.headline = ui.label(self.headline_card, "wish_announcement_title")
    self.headline_note = ui.label(self.headline_card, "wish_announcement_text")
    self.blessing = ui.image(root, "wish_blessing", PANEL)
    self.blessing_text = ui.label(self.blessing, "wish_blessing_text")
    for _, object in ipairs({ clean, self.modal, self.announcement, self.blessing,
        self.clean_toggle.object, self.photo_prompt.object, self.wish_prompt.object }) do
        ui.visible(object, false)
    end
    return self
end

local function button(self, entry, caption, x, y, w, h, selected, enabled)
    entry.object:GetComponent(typeof(U.UI.Button)).interactable = enabled
    local background = selected and TEAL or TILE
    local ink = enabled and (selected and PANEL or GOLD) or SMOKE
    ui.draw_button(self, entry, caption, x, y, w, h, background, ink)
end

function View:draw_picker(data, left, right, height, safe_top, safe_bottom, hit)
    local width = math.min(790, right - left)
    local gap, pad = 6, 8
    local header = hit
    local rows = safe_bottom - safe_top < 5 * hit + 20 and 1 or 2
    local modal_height = (3 + rows) * hit + 20
    local top = math.max(safe_top, math.min(safe_bottom - modal_height, (height - modal_height) / 2))
    ui.place(self.modal, (left + right - width) / 2, top, width, modal_height)
    local id = Room.lantern_ids[data.variant]
    ui.text(self, self.modal_title, id and registry.items[id].name or "选择祈愿天灯",
        hit + 8, 0, width - 2 * hit - 16, header, 24, GOLD)
    button(self, self.modal_close, "关闭", width - hit - pad, 0, hit, hit, false, true)
    local columns = width >= 580 and 4 or 2
    local per_page = columns * rows
    self.pages = math.ceil(#self.wishes / per_page)
    self.page = math.min(self.page, self.pages)
    ui.visible(self.modal_page.object, self.pages > 1)
    if self.pages > 1 then
        button(self, self.modal_page, self.page .. "/" .. self.pages, pad, 0, hit, hit, false, true)
    end
    local cell = (width - 2 * pad - 3 * gap) / 4
    local compact_lanterns = cell < hit
    local first_lantern = compact_lanterns and (self.lantern_page - 1) * 2 + 1 or 1
    if compact_lanterns then cell = (width - 2 * pad - 2 * gap - hit) / 2 end
    ui.visible(self.modal_lantern_page.object, compact_lanterns)
    if compact_lanterns then
        button(self, self.modal_lantern_page, "换灯", width - pad - hit, header, hit, hit, false, not data.waiting)
    end
    for i, item_id in ipairs(Room.lantern_ids) do
        local index = i - first_lantern
        local shown = index >= 0 and index < (compact_lanterns and 2 or 4)
        ui.visible(self.lanterns[i].object, shown)
        if shown then
            local qty = PlayerState.quantity(data.state, item_id)
            button(self, self.lanterns[i], SHORT_NAMES[i] .. " ×" .. qty,
                pad + index * (cell + gap), header, cell, hit, i == data.variant, qty > 0 and not data.waiting)
        end
    end
    cell = (width - 2 * pad - (columns - 1) * gap) / columns
    local first = (self.page - 1) * per_page + 1
    for i, entry in ipairs(self.wishes) do
        local relative = i - first
        local show = relative >= 0 and relative < per_page
        ui.visible(entry.object, show)
        if show then
            local phrase = registry.wishes[i]
            local prefix, suffix = phrase:match("^(.-，)(.+)$")
            local split = prefix ~= nil and cell < 225
            local picked = i == data.wish
            local ink = picked and PANEL or GOLD
            button(self, entry, split and "" or phrase, pad + (relative % columns) * (cell + gap),
                header + 2 + (hit + 2) * (1 + math.floor(relative / columns)),
                cell, hit, picked, not data.waiting)
            ui.visible(entry.first_line.root, split)
            ui.visible(entry.second_line.root, split)
            if split then
                ui.text(self, entry.first_line, prefix, 2, hit * 0.06, cell - 4, hit * 0.44, hit * 0.34, ink)
                ui.text(self, entry.second_line, suffix, 2, hit * 0.49, cell - 4, hit * 0.44, hit * 0.34, ink)
            end
        end
    end
    local release_w = math.min(width * 0.46, hit * 3.4)
    local progress_w = width - release_w - 3 * pad
    local footer = modal_height - hit - pad
    ui.place(self.progress, pad, footer + hit - 14, progress_w, 6)
    ui.place(self.fill, 0, 0, progress_w * (data.count % 10) / 10, 6)
    ui.text(self, self.progress_label, "百灯齐明 " .. (data.count % 10) .. "/10", pad,
        footer - 3, progress_w, hit - 9, 21, INK)
    button(self, self.release, data.waiting and "等待同步" or "放飞天灯",
        width - pad - release_w, footer, release_w, hit, true, data.can_launch and not data.waiting)
end

function View:update(data)
    local w, h, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    local hit = math.max(registry.gameplay.hud.min_touch_px, h * 0.058)
    local top = math.max(h - safe.yMax + 6, self.hud.top_y or 0)
    local first, last = Layout.lane(w, safe)
    local center = (first + last) / 2
    ui.visible(self.clean, data.clean)
    if data.clean then
        ui.draw_button(self, self.clean_exit, "×", safe.xMin + 8, h - safe.yMax + 8,
            hit, hit, EXIT, INK)
        return
    end

    local hud_top = self.hud.top
    ui.visible(self.clean_toggle.object, data.can_clean and hud_top.activeInHierarchy)
    ui.visible(self.wish_prompt.object, data.near_wish and not data.picking)
    ui.visible(self.photo_prompt.object, data.photo ~= nil and not data.picking)
    ui.visible(self.modal, data.picking)
    ui.visible(self.announcement, data.announce)
    ui.visible(self.blessing, data.blessing > 0 and not data.picking and not data.announce)
    local clean_w = Layout.shortcut_width(w, h, hit, hit * 1.94)
    local clean_x, clean_y = safe.xMax - clean_w - 8, top
    if clean_x < hud_top.transform.position.x + hud_top.transform.sizeDelta.x + 5 then
        clean_x = nil
    end
    clean_x, clean_y, clean_w = Layout.shortcut(w, h, safe, clean_x, clean_y, clean_w, hit,
        "left", top + self.hud.touch + 6)
    if self.clean_toggle.object.activeSelf then
        button(self, self.clean_toggle, "纯净留影", clean_x, clean_y, clean_w, hit, false, true)
    end
    if self.wish_prompt.object.activeSelf then
        local prompt_w = math.min((last - first) / 2 - 4, hit * 2.55)
        button(self, self.wish_prompt, "祈愿放灯", center - prompt_w - 4,
            math.min(h * 0.60, h - safe.yMin - hit), prompt_w, hit, false, data.ready)
    end
    if self.photo_prompt.object.activeSelf then
        local prompt_w = math.min((last - first) / 2 - 4, hit * 2.55)
        button(self, self.photo_prompt, data.photo, center + 4,
            math.min(h * 0.60, h - safe.yMin - hit), prompt_w, hit, false, true)
    end
    if data.picking then self:draw_picker(data, first, last, h, h - safe.yMax + 4, h - safe.yMin - 4, hit) end
    if data.announce then
        ui.place(self.announcement, 0, 0, w, h)
        local box_w, box_h = math.min(w * 0.64, 580), math.max(100, h * 0.17)
        ui.place(self.headline_card, (w - box_w) / 2, h * 0.19, box_w, box_h)
        ui.text(self, self.headline, "百灯齐明", 0, 0, box_w, box_h * 0.57, box_h * 0.31, GOLD)
        ui.text(self, self.headline_note, "星辉祝福 · 180 秒星砂采集翻倍", 0,
            box_h * 0.53, box_w, box_h * 0.42, box_h * 0.18, INK)
    elseif self.blessing.activeSelf then
        local badge_w, badge_h = math.min(hit * 3.8, w * 0.31), hit * 0.54
        ui.place(self.blessing, center - badge_w / 2, top + hit + 4, badge_w, badge_h)
        ui.text(self, self.blessing_text, ("星砂 ×2  %d秒"):format(math.ceil(data.blessing)),
            0, 0, badge_w, badge_h, badge_h * 0.58, GOLD)
    end
end

return View
