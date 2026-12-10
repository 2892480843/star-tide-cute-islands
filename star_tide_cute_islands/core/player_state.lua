local registry = require("config.world_registry")
local WishRoom = require("modules.wish_lantern_room")
local Farm = require("modules.island7_pet_farm")
local ExpansionRewards = require("modules.expansion_e4_rewards")
local Link = require("modules.world_interconnect")

local PlayerState = {}
local SCHEMA_VERSION = 1
local STORAGE_NAME = "star_cute_player"
local PROFILE_KEY = "profile"
local DATA_NOT_FOUND = -10001
local MAX_PLAYER_SCOPE_LENGTH = 50
local MAX_PAYLOAD_LENGTH = 6000
local MAX_REVISION = 9007199254740991
local MAX_DURATION_MS = 3600000
local MAX_SKILL_USES = 999999
local MOUNT = "mount_star_kite"
local bindings = setmetatable({}, { __mode = "k" })
local writes = {}

local function table_or_empty(value)
    return type(value) == "table" and value or {}
end

local function integer(value)
    if type(value) == "number" then return math.tointeger(value) end
end

local function count(value, upper)
    return math.max(0, math.min(integer(value) or 0, upper))
end

local function has_badge(badges, inventory, slots, id)
    return badges[id] == true or count(inventory[id], 1) > 0 or slots[id] == true
end

local function player_key(value)
    return type(value) == "string" and #value <= MAX_PLAYER_SCOPE_LENGTH and value:match("%S") and value or ""
end

local function date_key(value)
    if type(value) ~= "string" then return "" end
    local year, month, day = value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    if not year or year < 1 or month < 1 or month > 12 or day < 1 then return "" end
    local lengths = { 31,28,31,30,31,30,31,31,30,31,30,31 }
    if year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0) then lengths[2] = 29 end
    return day <= lengths[month] and value or ""
end

local function claw_ticket(value)
    return type(value) == "string" and #value <= 32 and value:match("^%d+%.%d+$") and value or nil
end

local function restore_claw_pending(raw)
    if type(raw) ~= "table" or type(raw.room) ~= "string" or #raw.room == 0 or #raw.room > 100 then return end
    local player, ticket = integer(raw.player), claw_ticket(raw.ticket)
    if not player or player < 0 or player > 2147483647 or not ticket then return end
    return { room = raw.room, player = player, ticket = ticket,
        payment = raw.payment == "wind" and "wind" or nil }
end

local function origin(player_id, raw)
    raw = table_or_empty(raw)
    local inventory, codex = table_or_empty(raw.inventory_map), table_or_empty(raw.codex)
    local badges, slots = table_or_empty(raw.badges), table_or_empty(raw.altar_slots)
    local pets, fish = table_or_empty(raw.pets), table_or_empty(raw.fish_sizes)
    local scores, daily = table_or_empty(raw.records), table_or_empty(raw.daily)
    local tasks, islands = table_or_empty(raw.quest_progress), table_or_empty(raw.unlocked_islands)
    local state = {
        schema_version = SCHEMA_VERSION, save_revision = count(raw.save_revision, MAX_REVISION),
        player_id = player_id, inventory_map = {}, codex = {}, pets = {}, active_pet = "",
        fish_sizes = {}, badges = {}, altar_slots = {}, unlocked_islands = {}, skill_uses = {},
        quest_step = math.max(1, count(raw.quest_step, #registry.quests + 1)), quest_progress = {},
        records = { parkour_best_ms = count(scores.parkour_best_ms, MAX_DURATION_MS), race_best_lap_ms = {} },
        daily = { claw_date = date_key(daily.claw_date), claw_used = count(daily.claw_used, registry.gameplay.claw.daily_free) },
        cat_found = {}, west_puzzle_solved = raw.west_puzzle_solved == true,
        west_bridge_opened = raw.west_bridge_opened == true,
        claw_lifetime = count(raw.claw_lifetime, 999999),
        last_claw_claim = claw_ticket(raw.last_claw_claim) or "",
        claw_pending = restore_claw_pending(raw.claw_pending),
        total_fish = count(raw.total_fish, 999999), lanterns_launched = count(raw.lanterns_launched, 999999),
        crafts_without_badge = count(raw.crafts_without_badge, registry.gameplay.craft.pity_attempt),
        wish_pending = WishRoom.restore_pending(raw.wish_pending),
        wish_coin_claims = WishRoom.restore_claims(raw.wish_coin_claims),
        mount_unlocked = raw.mount_unlocked == true or count(inventory[MOUNT], 1) > 0,
    }
    for id, item in pairs(registry.items) do
        state.inventory_map[id] = count(inventory[id], item.max_stack)
        state.codex[id] = codex[id] == true or state.inventory_map[id] > 0
    end
    for _, id in ipairs(registry.badge_order) do
        state.altar_slots[id] = slots[id] == true
        state.badges[id] = has_badge(badges, state.inventory_map, state.altar_slots, id)
        state.codex[id] = state.codex[id] or state.badges[id]
    end
    local skill_uses = table_or_empty(raw.skill_uses)
    for _, skill in ipairs(registry.SKILLS) do
        local used = count(skill_uses[skill.id], MAX_SKILL_USES)
        if used > 0 then state.skill_uses[skill.id] = used end
    end
    for _, id in ipairs(registry.pet_ids) do
        local pet = table_or_empty(pets[id])
        local owned = pet.owned == true or state.inventory_map[id] > 0
        state.pets[id] = { owned = owned, bond = owned and count(pet.bond, 100) or 0 }
        state.inventory_map[id] = owned and 1 or 0
        state.codex[id] = state.codex[id] or owned
    end
    local active_pet = type(raw.active_pet) == "string" and state.pets[raw.active_pet]
    if active_pet and active_pet.owned then state.active_pet = raw.active_pet end
    state.island7_farm = Farm.restore(raw.island7_farm, state.pets)
    if raw.island6_coaster_completed == true then state.island6_coaster_completed = true end
    state.expansion_e4 = ExpansionRewards.restore(raw.expansion_e4)
    state.world_interconnect = Link.restore(raw.world_interconnect)
    for _, id in ipairs(registry.fish_ids) do
        local sizes = table_or_empty(fish[id])
        state.fish_sizes[id] = {}
        for _, size in ipairs(registry.fish_sizes) do
            local found = count(sizes[size], 9999)
            state.fish_sizes[id][size] = found
            state.codex[id] = state.codex[id] or found > 0
        end
    end
    for _, id in ipairs(registry.island_order) do state.unlocked_islands[id] = id == "main" or islands[id] == true end
    for i, quest in ipairs(registry.quests) do
        state.quest_progress[quest.id] = i < state.quest_step and quest.target or count(tasks[quest.id],quest.target)
    end
    local laps, found = table_or_empty(scores.race_best_lap_ms), table_or_empty(raw.cat_found)
    for _, id in ipairs(registry.race_order) do state.records.race_best_lap_ms[id] = count(laps[id],MAX_DURATION_MS) end
    for _, id in ipairs(registry.cats) do state.cat_found[id] = found[id] == true end
    if state.daily.claw_date == "" then state.daily.claw_used = 0 end
    state.inventory_map[MOUNT] = state.mount_unlocked and 1 or 0
    state.codex[MOUNT] = state.codex[MOUNT] or state.mount_unlocked
    ExpansionRewards.check_ultimate(state)
    return state
end

function PlayerState.new(player_id)
    return origin(player_key(player_id))
end

local function problem(raw, id)
    if type(raw) ~= "table" then return "invalid_profile" end
    if raw.schema_version ~= nil and raw.schema_version ~= SCHEMA_VERSION then return "unsupported_schema" end
    if raw.player_id ~= nil and raw.player_id ~= id then return "wrong_player" end
    if raw.save_revision ~= nil and count(raw.save_revision, MAX_REVISION) ~= raw.save_revision then
        return "invalid_revision"
    end
end

function PlayerState.restore(player_id, raw)
    local id = player_key(player_id)
    if raw == nil then return origin(id), "new" end
    local invalid = problem(raw, id)
    if invalid then return origin(id), invalid end
    return origin(id, raw), "loaded"
end

function PlayerState.GetUnlockedBadgeCount(state)
    state = table_or_empty(state)
    local badges = table_or_empty(state.badges)
    local inventory = table_or_empty(state.inventory_map)
    local slots = table_or_empty(state.altar_slots)
    local unlocked = 0
    for _, id in ipairs(registry.badge_order) do
        if has_badge(badges, inventory, slots, id) then unlocked = unlocked + 1 end
    end
    return unlocked
end

function PlayerState.quantity(state, id)
    local item = registry.items[id]
    if item then return count(table_or_empty(table_or_empty(state).inventory_map)[id], item.max_stack) end
    item = registry.expansion.items[id]
    if not item then return 0 end
    if id == registry.expansion.ultimate_reward.item then
        return table_or_empty(table_or_empty(state).expansion_e4).rainbow_kite == true and 1 or 0
    end
    local farm = table_or_empty(table_or_empty(state).island7_farm)
    if item.kind == "fruit" then return count(table_or_empty(farm.fruit)[id], item.max_stack) end
    return table_or_empty(farm.owned)[id] == true and 1 or 0
end

function PlayerState.claw_remaining(state, server_date)
    local today = date_key(server_date)
    if today == "" then return nil, "server_date_unavailable" end
    local daily = table_or_empty(table_or_empty(state).daily)
    local limit = registry.gameplay.claw.daily_free
    return daily.claw_date == today and limit - count(daily.claw_used, limit) or limit
end

local function decode(value)
    if type(value) == "table" then return value end
    if type(value) ~= "string" or #value > MAX_PAYLOAD_LENGTH or not dkjson or type(dkjson.decode) ~= "function" then return nil end
    local ok, raw, offset, err = pcall(dkjson.decode, value)
    if ok and not err and type(offset) == "number" and not value:find("%S", offset) then return raw end
end

-- The caller uses DATASTORE in the authenticated player's room context.
function PlayerState.load(player_id)
    local fallback = PlayerState.new(player_id)
    local id = fallback.player_id
    if id == "" then return fallback, "invalid_player_id" end
    if not DouyinNetService or not DouyinNetService.isNetworkSettled or not DouyinDataService then
        return fallback, "storage_unavailable"
    end
    local ok, status, store = pcall(function()
        return DouyinDataService.GetDataStore(STORAGE_NAME, id, false)
    end)
    if not ok or status ~= 0 or not store then return fallback, "store_unavailable" end
    local read, code, value = pcall(function() return store:GetData(PROFILE_KEY) end)
    if not read or (code ~= 0 and code ~= DATA_NOT_FOUND) then return fallback, "read_failed" end
    local exists = code == 0 and value ~= nil
    local state, result = fallback, "new"
    if exists then
        local raw = decode(value)
        local invalid = problem(raw,id)
        if invalid then return fallback, invalid end
        state, result = origin(id,raw), "loaded"
    end
    bindings[state] = { id = id, store = store, revision = state.save_revision, exists = exists }
    return state, result
end

local function persist(binding, payload)
    local encoded = dkjson.encode(payload)
    if type(encoded) ~= "string" or #encoded > MAX_PAYLOAD_LENGTH then return false, "invalid_payload" end
    if not binding.exists then
        -- The SDK has no atomic insert. One designated writer must own first creation.
        local code, current = binding.store:GetData(PROFILE_KEY)
        if code ~= DATA_NOT_FOUND and code ~= 0 then return false, "read_failed", code end
        if code == 0 and current ~= nil then return false, "save_conflict" end
        code = binding.store:SetData(PROFILE_KEY, encoded)
        return code == 0, code == 0 and "saved" or "write_failed", code
    end
    local accepted = false
    local code = binding.store:UpdateData(PROFILE_KEY, function(current)
        local value = decode(current)
        accepted = not problem(value,binding.id) and count(value.save_revision, MAX_REVISION) == binding.revision
        return accepted and encoded or current
    end)
    if code == DATA_NOT_FOUND or (code == 0 and not accepted) then return false, "save_conflict" end
    return code == 0, code == 0 and "saved" or "write_failed", code
end

function PlayerState.save(state)
    local binding = type(state) == "table" and bindings[state]
    if not binding or state.player_id ~= binding.id then return false, "save_not_bound" end
    if not DouyinNetService or not DouyinNetService.isNetworkSettled or not dkjson or type(dkjson.encode) ~= "function" then
        return false, "storage_unavailable"
    end
    if binding.revision >= MAX_REVISION then return false, "revision_limit" end
    if writes[binding.id] then return false, "save_in_progress" end
    local payload = origin(binding.id, state)
    if next(payload.skill_uses) == nil then payload.skill_uses = nil end
    payload.save_revision = binding.revision + 1
    writes[binding.id] = true
    local ok, saved, status, code = pcall(persist,binding,payload)
    writes[binding.id] = nil
    if not ok then return false, "write_exception" end
    if saved then
        binding.revision, binding.exists = payload.save_revision, true
        state.save_revision = payload.save_revision
    end
    return saved, status, code
end

return PlayerState
