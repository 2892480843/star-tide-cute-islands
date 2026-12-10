local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local U = CS and CS.UnityEngine
local Actors = CS and CS.DouyinActorService
local log = Actors and require("official.core.logger").create("star_tide_craft")

local Craft = {}
Craft.__index = Craft

local rules = registry.gameplay.craft
local STARSAND = "mat_starsand"
local COST = 3
local SWEEP_SECONDS = 1.75
local TEAL_WIDTH = 0.36
local TAP_COOLDOWN = registry.gameplay.hud.tap_throttle_ms / 1000
local TOUCH_MIN = registry.gameplay.hud.min_touch_px

local function anchor(rect, x, y)
    local previous = rect.anchorMin
    if math.abs(previous.x - x) > 0.0001 or math.abs(previous.y - y) > 0.0001 then
        rect.anchorMin = U.Vector2(x, y)
        rect.anchorMax = U.Vector2(x, y)
    end
end

local function place_button(rect, panel_size, x, up, width)
    -- The HUD retains ownership of anchoredPosition and sizeDelta on resize.
    anchor(rect, x / panel_size.x, 1 + up / panel_size.y)
    local scale = rect.localScale
    local x_scale = width / rect.sizeDelta.x
    if math.abs(scale.x - x_scale) > 0.0001 then
        rect.localScale = U.Vector3(x_scale, scale.y, scale.z)
    end
end

local function layout_quench(ui)
    local panel, hit, feather, shard = ui.panel, ui.hit, ui.feather, ui.shard
    local size, origin = panel.sizeDelta, panel.anchoredPosition
    local width, height, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    local left_edge, right_edge, top_edge = safe.xMin, safe.xMax, safe.yMax
    local last = ui.last
    if last and last.width == width and last.height == height
        and last.left == left_edge and last.right == right_edge and last.top == top_edge
        and last.x == origin.x and last.y == origin.y and last.w == size.x and last.h == size.y then
        return
    end
    local hs, fs, ss = hit.sizeDelta, feather.sizeDelta, shard.sizeDelta
    if math.min(size.x, size.y, hs.x, fs.x, ss.x) <= 0 then return end
    local middle = width / 2
    local hit_width = math.min(hs.x, 2 * math.min(middle - left_edge, math.min(right_edge, width * 0.76) - middle))
    if hit_width <= 0 or height <= 0 then return end
    local hit_y, aux_y = -hit.anchoredPosition.y, -feather.anchoredPosition.y
    local gap = hit_y - aux_y - fs.y
    local rise = height * 0.10
    local room_above = math.max(0, -origin.y - (height - top_edge))
    local panel_rise = math.min(room_above, math.max(0, rise - (hit_y - aux_y + gap)))
    local hit_rise = rise - panel_rise
    local aux_rise, shard_shift, feather_width, shard_width = 0, 0, fs.x, ss.x

    if hit_rise > gap then
        local below = hit_y - hit_rise + hs.y + gap
        if below + fs.y <= size.y - gap then
            aux_rise = aux_y - below
        else
            -- Short screens can use the space to either side of the centered control.
            local left = origin.x + feather.anchoredPosition.x
            local right = origin.x + shard.anchoredPosition.x + ss.x
            local side_width = math.min(middle - left, right - middle)
            local fit = 2 * (side_width - TOUCH_MIN - gap)
            if fit >= TOUCH_MIN then
                hit_width = math.min(hit_width, fit)
                feather_width = math.min(fs.x, middle - hit_width / 2 - gap - left)
                shard_width = math.min(ss.x, right - middle - hit_width / 2 - gap)
                shard_shift = ss.x - shard_width
            else
                panel_rise = math.min(room_above, rise - gap)
                hit_rise = math.min(gap, rise - panel_rise)
            end
        end
    end

    anchor(panel, 0, 1 + panel_rise / height)
    place_button(hit, size, middle - origin.x - hit.anchoredPosition.x - hit_width / 2, hit_rise, hit_width)
    place_button(feather, size, 0, aux_rise, feather_width)
    place_button(shard, size, shard_shift, aux_rise, shard_width)
    ui.last = { width = width, height = height, left = left_edge, right = right_edge, top = top_edge,
        x = origin.x, y = origin.y, w = size.x, h = size.y }
end

local auxiliaries = {
    mat_cloud_feather = "curio_cloud_kite",
    mat_celadon_shard = "curio_celadon_bell",
}

local rewards = { r = {}, sr = {}, ssr = {} }
for _, id in ipairs(registry.codex_item_ids) do
    local tier = registry.items[id].rarity
    if rewards[tier] then
        rewards[tier][#rewards[tier] + 1] = id
    end
end

local function select_reward(state, tier, ingredient)
    local available = {}
    local first_missing
    for _, id in ipairs(rewards[tier]) do
        local quantity = PlayerState.quantity(state, id)
        if PlayerState.remaining_capacity(state, id) > 0 then
            available[#available + 1] = id
            if tier == "ssr" and quantity == 0 and not state.altar_slots_state[id] then
                if auxiliaries[ingredient] == id then
                    return id
                end
                first_missing = first_missing or id
            end
        end
    end
    if first_missing then
        return first_missing
    end
    return #available > 0 and available[math.random(#available)] or nil
end

local function cursor(session, now)
    local phase = math.max(0, now - session.started_at) / SWEEP_SECONDS
    return 1 - math.abs(phase % 2 - 1)
end

local function gold_width(session)
    return (session.ingredient and rules.gold_width_with_aux_percent or rules.gold_width_percent) / 100
end

local function evaluate(session, now)
    local distance = math.abs(cursor(session, now) - 0.5)
    local gold_half = gold_width(session) / 2
    if distance <= gold_half then
        return rules.gold_score
    end
    if distance <= gold_half + TEAL_WIDTH / 2 then
        return rules.teal_score
    end
    return rules.other_score
end

local function settle(state, session, reason)
    if type(state) ~= "table" or type(state.inventory_map) ~= "table"
        or type(state.codex_unlocked_list) ~= "table" or type(state.altar_slots_state) ~= "table" then
        return { reason = "inventory_unavailable" }
    end
    if PlayerState.quantity(state, STARSAND) < COST or
        (session.ingredient and PlayerState.quantity(state, session.ingredient) < 1) then
        return { reason = "missing_materials" }
    end

    local tier = "r"
    if session.score >= rules.rarity_min_score.ssr then
        tier = "ssr"
    elseif session.score >= rules.rarity_min_score.sr then
        tier = "sr"
    end
    local attempts = (state.crafts_without_ssr or 0) + 1
    local pity = tier ~= "ssr" and attempts >= rules.ssr_pity_attempt
    if pity then
        tier = "ssr"
    end
    local reward = select_reward(state, tier, session.ingredient)
    if not reward then
        return { reason = "reward_full" }
    end

    -- All balances and output capacity were checked above. No callback or yield occurs during settlement.
    PlayerState.remove_item(state, STARSAND, COST)
    if session.ingredient then
        PlayerState.remove_item(state, session.ingredient, 1)
    end
    PlayerState.add_item(state, reward, 1)
    state.crafts_without_ssr = tier == "ssr" and 0 or attempts
    return { reason = reason, item_id = reward, tier = tier, score = session.score, pity = pity }
end

function Craft.new(state, port)
    return setmetatable({ state = state, port = port }, Craft)
end

function Craft:is_open()
    return self.session ~= nil
end

function Craft:can_afford()
    return PlayerState.quantity(self.state, STARSAND) >= COST
end

function Craft:view(now)
    local session = self.session
    if not session then
        return nil
    end
    return {
        seconds = math.max(0, math.ceil(session.ends_at - now)),
        position = cursor(session, now),
        gold_width = gold_width(session),
        teal_width = TEAL_WIDTH,
        score = session.score,
        hits = session.hits,
        ingredient = session.ingredient,
        feather = PlayerState.quantity(self.state, "mat_cloud_feather"),
        shard = PlayerState.quantity(self.state, "mat_celadon_shard"),
    }
end

function Craft:open(now)
    if self.session or not self:RestorePlayerControl() then
        return false, "busy"
    end
    if not self:can_afford() then
        return false, "missing_materials"
    end

    local actor = Actors and Actors.GetLocalActor()
    local jump_height = actor and actor.jumpHeight
    local ok, release = pcall(self.port.lock)
    if not ok or type(release) ~= "function" then
        self:RestorePlayerControl()
        return false, "control_unavailable"
    end
    self.release, self.timeout_control = release, nil
    self.session = { started_at = now, ends_at = now + rules.duration_seconds, score = 0, hits = {} }
    if type(jump_height) == "number" then
        self.session.control = { actor = actor, jump_height = math.abs(jump_height), checks = 0 }
    end
    self.panel_owned = true
    local mounted, err = pcall(function()
        self.port.open_panel(self:view(now))
        local root = U and U.GameObject.Find("star_tide_hud")
        local panel = root and root.transform:Find("craft_panel")
        if not panel then return end
        local hit, feather, shard = panel:Find("quench"), panel:Find("aux_feather"), panel:Find("aux_shard")
        if hit and feather and shard then
            self.quench_ui = { panel = panel, hit = hit, feather = feather, shard = shard }
            layout_quench(self.quench_ui)
        end
    end)
    if not mounted then
        self:interrupt()
        return false, "panel_failed", err
    end
    return true
end

function Craft:select_ingredient(item_id, now)
    local session = self.session
    if not session or now >= session.ends_at or #session.hits ~= 0 or not auxiliaries[item_id] then
        return false, "selection_closed"
    end
    if session.ingredient == item_id then
        session.ingredient = nil
    elseif PlayerState.quantity(self.state, item_id) == 0 then
        return false, "ingredient_unavailable"
    else
        session.ingredient = item_id
    end
    return true
end

local function verify_timeout_control(control)
    local actor = control.actor
    if not actor or Actors.GetLocalActor() ~= actor then return false, false end
    local move = actor:CanMove()
    -- Verify the effective jump height after releasing movement.
    if move and control.jump_height > 0 and actor.jumpHeight == 0 then
        actor.jumpHeight = control.jump_height
    end
    return move, type(actor.jumpHeight) == "number" and math.abs(actor.jumpHeight) > 0
end

function Craft:RestorePlayerControl()
    if self.release then
        local ok, released = pcall(self.release)
        if ok and released ~= false then
            self.release = nil
        end
    end
    if self.panel_owned then
        if pcall(self.port.close_panel) then
            self.panel_owned = false
            self.quench_ui = nil
        end
    end
    local restored = self.release == nil and not self.panel_owned
    local control = self.timeout_control
    if restored and control then
        local ok, move, jump = pcall(verify_timeout_control, control)
        control.checks = control.checks + 1
        if ok and move and jump then
            self.timeout_control = nil
            log:info("craft timeout controls restored", "move=true", "jump=true")
        elseif control.checks >= 3 then
            self.timeout_control = nil
            log:warn("craft timeout controls unconfirmed", "move=" .. tostring(ok and move),
                "jump=" .. tostring(ok and jump))
        end
    end
    return restored
end

function Craft:finish(reason, should_settle)
    local session = self.session
    self.session = nil
    if session and reason == "timeout" then
        self.timeout_control = session.control
    end
    self:RestorePlayerControl()
    if not session then
        return nil
    end
    if not should_settle then
        return { reason = reason }
    end
    local success, result = pcall(settle, self.state, session, reason)
    if not success then
        return { reason = "interrupted", error = result }
    end
    return result
end

function Craft:tap(now)
    local session = self.session
    if not session then
        return nil
    end
    if now >= session.ends_at then
        return self:finish("timeout", true)
    end
    if session.last_tap and now - session.last_tap < TAP_COOLDOWN then
        return nil
    end
    session.last_tap = now
    local hit = evaluate(session, now)
    session.hits[#session.hits + 1] = hit
    session.score = session.score + hit
    if #session.hits == rules.taps then
        return self:finish("completed", true)
    end
end

function Craft:tick(now)
    if self.session and now >= self.session.ends_at then
        return self:finish("timeout", true)
    end
    if self.quench_ui and self.session then
        layout_quench(self.quench_ui)
    elseif not self.session then
        self:RestorePlayerControl()
    end
end

function Craft:exit()
    return self:finish("exited", false)
end

function Craft:interrupt()
    return self:finish("interrupted", false)
end

return Craft
