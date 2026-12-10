local Registry = require("config.world_registry")
local Rules = require("modules.stargazing_altar")
local WorkshopView = require("runtime.lantern_workshop_ui")
local Lifetime = require("runtime.lifetime")
local palette = require("ui.toy_ui_kit").palette
local U = CS.UnityEngine

local View = {}
View.__index = View

local parts = WorkshopView.parts
local hit = Registry.hud.touch_target_px
local total = #Registry.altar_slots
local ink,muted = palette.ink,palette.muted

local function visible(object, show)
    if object.activeSelf ~= show then object:SetActive(show) end
end

function View.new(actions, base)
    local owned_base = base == nil
    base = base or WorkshopView.new({})
    local root = parts.label(base.root, "stargazing_altar").root
    local self = setmetatable({ root = root, base = base, actions = actions, owned_base = owned_base }, View)

    self.frame = base:card(root,"altar_prompt")
    self.card = self.frame.root
    self.surface = parts.label(self.card,"altar_surface").root
    self.cap = parts.image(self.surface,"altar_title_cap",palette.peach,base.pill)
    self.name = parts.label(self.surface, "badge_name")
    self.progress = parts.label(self.surface, "altar_progress")
    self.island = parts.label(self.surface, "badge_island")
    self.hint = parts.label(self.surface, "badge_hint")
    self.light = base:button(self.surface, "light_star_badge", "primary", function(now)
        if self.actions and self.light_index and self.light.root.activeInHierarchy then
            self.actions.light(self.light_index, now)
        end
    end)

    self.banner = parts.image(root, "altar_show_title", palette.paper, base.pill)
    self.banner_text = parts.label(self.banner, "title")
    self.skip = base:button(root, "skip_altar_show", "neutral", function(now)
        if self.actions and self.skip.root.activeInHierarchy then self.actions.skip(now) end
    end)
    self.mount = base:button(root, "toggle_star_kite", "accent", function(now)
        if self.actions and self.mount.root.activeInHierarchy then self.actions.toggle(now) end
    end)
    root:SetActive(false)
    return self
end

local function prompt_kind(prompt)
    if not prompt then return nil end
    if prompt.lit then return "lit" end
    if not prompt.owned then return "missing" end
    if prompt.reward_full then return "full" end
    return "ready"
end

function View:draw_prompt(screen, prompt, lit, kind)
    local base = self.base
    local ready = kind == "ready"
    local missing = kind == "missing"
    local width = math.min(372, screen.lane - 12)
    local height = ready and hit + 73 or missing and 115 or 88
    local bottom = math.min(screen.bottom - 12, screen.h * .77)
    local y = math.max(screen.top + 12, bottom - height)
    local inner_width = width - 4
    base:place_card(self.frame,screen.center-width/2,y,width,height)
    parts.place(self.surface, 2, 2, inner_width, height - 4)
    local title = (missing and "缺少 " or "") .. prompt.name
    local cap=math.min(210,inner_width-78)
    parts.place(self.cap,10,8,cap,32)
    base:text(self.name,title,14,7,cap-8,34,22,ink)
    base:text(self.progress, ("%d/%d"):format(lit, total), inner_width - 65, 8, 53, 35, 18, muted)
    visible(self.island.root, missing)
    if missing then
        base:text(self.island, prompt.island, 10, 44, inner_width - 20, 26, 20, palette.honey_ink)
    end
    local hint = ready and ("+%d 星光币"):format(Rules.reward)
        or missing and prompt.hint
        or kind == "full" and ("请腾出 %d 枚星光币的空间"):format(Rules.reward)
        or "已点亮"
    base:text(self.hint, hint, 10, missing and 72 or 43, inner_width - 20, 27, 17, muted)
    self.light.button.interactable = ready
    visible(self.light.root, ready)
    if ready then
        base:place_control(self.light,"点亮星章",10,66,inner_width-20,hit)
    end
end

local function same_screen(a, b)
    return a and a.w == b.w and a.h == b.h and a.left == b.left and a.right == b.right
        and a.top == b.top and a.bottom == b.bottom
end

function View:update(state)
    if not self.actions then return end
    if self.owned_base then self.base:expire_notice(U.Time.realtimeSinceStartup) end
    local showing = state.showing == true
    local available = not showing and not state.blocked
    local prompt = available and state.prompt or nil
    local show_mount = available and state.unlocked == true
    local screen = (showing or prompt or show_mount) and parts.screen()
    visible(self.root, not not screen)
    if not screen then
        self.light_index = nil
        return
    end

    local kind = prompt_kind(prompt)
    local index = prompt and prompt.index
    self.light_index = kind == "ready" and index or nil
    if same_screen(self.screen, screen) and self.prompt_index == index and self.kind == kind
        and self.lit == state.lit and self.showing == showing and self.show_mount == show_mount
        and self.mounted == state.mounted then return end
    self.screen, self.prompt_index, self.kind, self.lit = screen, index, kind, state.lit
    self.showing, self.show_mount, self.mounted = showing, show_mount, state.mounted

    visible(self.card, prompt ~= nil)
    visible(self.banner, showing)
    visible(self.skip.root, showing)
    visible(self.mount.root, show_mount)
    if prompt then self:draw_prompt(screen, prompt, state.lit, kind) end
    local lane_right = screen.center + screen.lane / 2
    if showing then
        local width = math.min(382, screen.lane - 12)
        local y = screen.top + math.min(124, math.max(64, screen.h * .11))
        parts.place(self.banner, screen.center - width / 2, y, width, 42)
        self.base:text(self.banner_text,"星鲸苏醒·星潮狂欢",8,0,width-16,42,25,palette.honey_ink)
        local skip_width = math.min(156, screen.lane - 12)
        local bottom = math.min(screen.bottom - 12, screen.h * .78)
        self.base:place_control(self.skip,"跳过观赏",lane_right-skip_width-6,bottom-hit,skip_width,hit)
    end
    if show_mount then
        local width = math.min(140, screen.lane - 12)
        local y = screen.top + math.min(128, math.max(hit + 18, (screen.bottom - screen.top) * .35))
        self.base:place_control(self.mount,state.mounted and "收起飞鸢" or "唤出飞鸢",
            lane_right-width-6,y,width,hit,state.mounted and "neutral" or "accent")
    end
end

function View:destroy()
    if not self.actions then return end
    self.actions, self.light_index = nil, nil
    if not Lifetime.alive(self.root) then return end
    self.root:SetActive(false)
    for _, control in ipairs({ self.light, self.skip, self.mount }) do
        control.button.onClick:RemoveAllListeners()
    end
    U.Object.Destroy(self.owned_base and self.base.root or self.root)
end

return View
