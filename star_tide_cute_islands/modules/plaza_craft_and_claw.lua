local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Link = require("modules.world_interconnect")

local Plaza = {}
Plaza.__index = Plaza

local rules = registry.gameplay.craft
local STARSAND = "mat_starsand"
local CRAFT_BADGE = "badge_craft_lantern"
Plaza.auxiliaries = { "mat_cloud_sugar", "mat_celadon_star", Link.fruit_auxiliary }
local auxiliaries = { mat_cloud_sugar = true, mat_celadon_star = true, [Link.fruit_auxiliary] = true }
local rewards = {
    r = { "lnt_warm_bun", "lnt_peach_cat" },
    sr = { "lnt_jelly_fish", "lnt_star_palace" },
}

function Plaza.record(profile, event)
    local step = profile.quest_step
    local quest = registry.quests[step]
    if not quest or quest.event ~= event then return end
    local count = math.min(quest.target, profile.quest_progress[quest.id] + 1)
    if event == "badges_earned" then
        count = 0
        for _, id in ipairs(registry.badge_order) do
            if profile.badges[id] then count = count + 1 end
        end
    end
    profile.quest_progress[quest.id] = count
    if count == quest.target then
        profile.quest_step = step + 1
        if event == "starsand_collected" and profile.badges[CRAFT_BADGE] then
            Plaza.record(profile, "craft_badge_earned")
        elseif event == "lantern_launched" then
            Plaza.record(profile, "badges_earned")
        elseif event == "badges_earned" and profile.mount_unlocked then
            Plaza.record(profile, "altar_awakened")
        end
    end
end

function Plaza.new(profile)
    return setmetatable({ profile = profile }, Plaza)
end

function Plaza:collect(id)
    if id ~= STARSAND and (not auxiliaries[id] or not registry.items[id]) then return false end
    local profile = self.profile
    local count = PlayerState.quantity(profile, id)
    if count >= registry.items[id].max_stack then return false end
    profile.inventory_map[id], profile.codex[id] = count + 1, true
    if id == STARSAND then Plaza.record(profile, "starsand_collected") end
    return true
end

function Plaza:begin(now)
    if self.round then return false, "busy" end
    if PlayerState.quantity(self.profile, STARSAND) < rules.cost then
        return false, "missing_materials"
    end
    self.round = { start = now, deadline = now + rules.seconds, taps = 0, score = 0 }
    return true
end

local function cursor(round, now)
    return 1 - math.abs((math.max(0, now - round.start) / rules.sweep_seconds) % 2 - 1)
end

local function perfect_width(round)
    return rules.perfect_width * Link.aux_width(round.auxiliary, rules.auxiliary_width_multiplier)
end

function Plaza.zone_edges(width)
    local gold = width / 2
    local teal = gold + rules.teal_width / 2
    return { 0, .5 - teal, .5 - gold, .5 + gold, .5 + teal, 1 }
end

function Plaza.score_at(position, width)
    local distance = math.abs(position - .5)
    if distance <= width / 2 then return 2 end
    if distance <= (width + rules.teal_width) / 2 then return 1 end
    return 0
end

function Plaza:view(now)
    local round = self.round
    if not round then return nil end
    return {
        seconds = math.max(0, math.ceil(round.deadline - now)),
        cursor = cursor(round, now), perfect_width = perfect_width(round),
        score = round.score, remaining = rules.quench_count - round.taps,
        auxiliary = round.auxiliary, can_select = round.taps == 0,
        last_hit = round.last_hit,
    }
end

function Plaza:toggle_auxiliary(id, now)
    local round = self.round
    if not auxiliaries[id] or not round or round.taps > 0 or now >= round.deadline then
        return false, "selection_closed"
    end
    if round.auxiliary == id then
        round.auxiliary = nil
    elseif Link.aux_count(self.profile, id) > 0 then
        round.auxiliary = id
    else
        return false, "ingredient_unavailable"
    end
    return true
end

local function reward_for(profile, tier)
    if tier == "ssr" then
        if not profile.badges[CRAFT_BADGE] then return CRAFT_BADGE end
        return "curio_craft_lantern"
    end
    local first, second = table.unpack(rewards[tier])
    if PlayerState.quantity(profile, first) <= PlayerState.quantity(profile, second) then return first end
    return second
end

function Plaza:finish(reason)
    local round = self.round
    self.round = nil
    if not round then return nil end
    if reason ~= "completed" and reason ~= "timeout" then return { reason = reason } end

    local profile, auxiliary = self.profile, round.auxiliary
    local sand = PlayerState.quantity(profile, STARSAND)
    local extra = auxiliary and Link.aux_count(profile, auxiliary)
    if sand < rules.cost or (auxiliary and extra < 1) then return { reason = "missing_materials" } end

    local grade = round.score >= 5 and "ssr" or (round.score >= 3 and "sr" or "r")
    local misses = profile.crafts_without_badge
    local pity = grade ~= "ssr" and misses >= rules.pity_attempt
    if pity then grade = "ssr" end
    local item = reward_for(profile, grade)
    local previous = PlayerState.quantity(profile, item)
    if previous >= registry.items[item].max_stack then return { reason = "reward_full" } end

    -- Apply the whole settlement in one Lua step, after checking every input and output balance.
    profile.inventory_map[STARSAND] = sand - rules.cost
    if auxiliary then Link.use_aux(profile, auxiliary) end
    profile.inventory_map[item], profile.codex[item] = previous + 1, true
    profile.crafts_without_badge = grade == "ssr" and 0 or misses + 1
    if item == CRAFT_BADGE then
        profile.badges[item] = true
        Plaza.record(profile, "craft_badge_earned")
    end
    return { reason = reason, item = item, grade = grade, score = round.score, pity = pity }
end

function Plaza:tap(now)
    local round = self.round
    if not round then return nil end
    if now >= round.deadline then return self:finish("timeout") end
    if round.next_tap and now < round.next_tap then return nil end
    round.next_tap = now + registry.hud.debounce_seconds
    round.last_hit = Plaza.score_at(cursor(round, now), perfect_width(round))
    round.score, round.taps = round.score + round.last_hit, round.taps + 1
    if round.taps == rules.quench_count then return self:finish("completed") end
end

function Plaza:tick(now)
    if self.round and now >= self.round.deadline then return self:finish("timeout") end
end

return Plaza
