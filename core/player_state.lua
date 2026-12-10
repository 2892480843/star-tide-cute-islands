local registry = require("config.world_registry")

local PlayerState = {}
local SCHEMA_VERSION = 1
local MAX_COUNTER = 9007199254740991
local STORE_NAME = "star_tide_player"
local SAVE_KEY = "profile"
local DATA_NOT_FOUND = -10001
local MOUNT_ID = "mount_star_kite"
local lantern_ids = {}
for _, id in ipairs(registry.codex_item_ids) do
    if registry.items[id].kind == "lantern" then lantern_ids[#lantern_ids + 1] = id end
end
local bindings = setmetatable({}, { __mode = "k" })
local saves_in_progress = {}

local function as_table(value)
    if type(value) == "table" then
        return value
    end
    return {}
end

local function integer(value)
    if type(value) == "number" then
        return math.tointeger(value)
    end
end

local function count(value, maximum)
    return math.max(0, math.min(integer(value) or 0, maximum))
end

local function player_key(player_id)
    return type(player_id) == "string" and player_id:match("%S") and player_id or ""
end

local function date_key(value)
    if type(value) ~= "string" then
        return ""
    end
    local year, month, day = value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    if not year or year == 0 or month < 1 or month > 12 or day < 1 then
        return ""
    end
    local month_lengths = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
    if year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0) then
        month_lengths[2] = 29
    end
    return day <= month_lengths[month] and value or ""
end

local function pending_wish(value)
    if type(value) ~= "table" or type(value.room) ~= "string" or #value.room == 0 or #value.room > 128 then
        return nil
    end
    local item = registry.items[value.item_id]
    local player, variant, wish = integer(value.player), integer(value.variant), integer(value.wish)
    local issued, nonce, at_count = integer(value.issued), integer(value.nonce), integer(value.at_count)
    if not item or item.kind ~= "lantern" or not player or player < 0 or player > 2147483647
        or not variant or lantern_ids[variant] ~= value.item_id or not wish or not registry.wishes[wish]
        or not issued or issued < 1 or issued > 9999999999 or not nonce or nonce < 1 or nonce > 2147483647
        or not at_count or at_count < 0 or at_count > 2147483647 then
        return nil
    end
    return { room = value.room, item_id = value.item_id, player = player, variant = variant,
        wish = wish, issued = issued, nonce = nonce, at_count = at_count }
end

local function snapshot(player_id, raw)
    raw = as_table(raw)
    local source_inventory = as_table(raw.inventory_map)
    local source_progress = as_table(raw.quest_progress)
    local source_slots = as_table(raw.altar_slots_state)
    local quest_step = math.max(1, count(raw.quest_step, #registry.quests + 1))
    local state = {
        schema_version = SCHEMA_VERSION,
        save_revision = count(raw.save_revision, MAX_COUNTER),
        player_id = player_id,
        quest_step = quest_step,
        quest_progress = {},
        inventory_map = {},
        codex_unlocked_list = {},
        altar_slots_state = {},
        puzzle_west_solved = raw.puzzle_west_solved == true or raw.west_chest_claimed == true,
        west_chest_claimed = raw.west_chest_claimed == true,
        mount_unlocked = raw.mount_unlocked == true or count(source_inventory[MOUNT_ID], 1) > 0,
        daily_gift_last_date = date_key(raw.daily_gift_last_date),
        crafts_without_ssr = count(raw.crafts_without_ssr, registry.gameplay.craft.ssr_pity_attempt),
        lanterns_launched_count = count(raw.lanterns_launched_count, MAX_COUNTER),
        pending_wish = pending_wish(raw.pending_wish),
    }

    for item_id, item in pairs(registry.items) do
        state.inventory_map[item_id] = count(source_inventory[item_id], item.max_stack)
    end
    state.inventory_map[MOUNT_ID] = state.mount_unlocked and 1 or 0

    for index, quest in ipairs(registry.quests) do
        state.quest_progress[quest.id] = index < quest_step and quest.target or count(source_progress[quest.id], quest.target)
    end
    for _, slot in ipairs(registry.altar_slots) do
        state.altar_slots_state[slot.item_id] = source_slots[slot.item_id] == true
    end

    local seen = {}
    for _, item_id in pairs(as_table(raw.codex_unlocked_list)) do
        if type(item_id) == "string" then
            seen[item_id] = true
        end
    end
    for _, item_id in ipairs(registry.codex_item_ids) do
        if seen[item_id] or state.inventory_map[item_id] > 0 or state.altar_slots_state[item_id] then
            state.codex_unlocked_list[#state.codex_unlocked_list + 1] = item_id
        end
    end
    return state
end

local function snapshot_error(player_id, raw)
    if type(raw) ~= "table" then
        return "invalid_save"
    end
    local version = raw.schema_version
    if version ~= nil and version ~= SCHEMA_VERSION then
        return "unsupported_save_version"
    end
    if raw.player_id ~= nil and raw.player_id ~= "" and raw.player_id ~= player_id then
        return "player_id_mismatch"
    end
    if raw.save_revision ~= nil and integer(raw.save_revision) ~= count(raw.save_revision, MAX_COUNTER) then
        return "invalid_save_revision"
    end
    if raw.pending_wish ~= nil and not pending_wish(raw.pending_wish) then
        return "invalid_pending_wish"
    end
end

function PlayerState.new(player_id)
    return snapshot(player_key(player_id))
end

function PlayerState.quantity(state, item_id)
    local item = registry.items[item_id]
    if not item or type(state) ~= "table" then
        return 0
    end
    if item.kind == "mount" and state.mount_unlocked == true then
        return 1
    end
    return count(as_table(state.inventory_map)[item_id], item.max_stack)
end

function PlayerState.remaining_capacity(state, item_id)
    local item = registry.items[item_id]
    if not item or type(state) ~= "table" then return 0 end
    local reserved = as_table(state.pending_wish).item_id == item_id and 1 or 0
    return math.max(0, item.max_stack - PlayerState.quantity(state, item_id) - reserved)
end

function PlayerState.add_item(state, item_id, amount)
    local item = registry.items[item_id]
    amount = integer(amount)
    if not item or item.kind == "mount" or not amount or amount <= 0 or type(state) ~= "table"
        or type(state.inventory_map) ~= "table" or type(state.codex_unlocked_list) ~= "table" then
        return 0
    end
    local previous = PlayerState.quantity(state, item_id)
    local added = math.min(amount, PlayerState.remaining_capacity(state, item_id))
    if added == 0 then
        return 0
    end

    state.inventory_map[item_id] = previous + added
    for _, unlocked in ipairs(state.codex_unlocked_list) do
        if unlocked == item_id then
            return added
        end
    end
    state.codex_unlocked_list[#state.codex_unlocked_list + 1] = item_id
    return added
end

function PlayerState.remove_item(state, item_id, amount)
    local item = registry.items[item_id]
    amount = integer(amount)
    if not item or item.kind == "mount" or not amount or amount <= 0
        or type(state) ~= "table" or type(state.inventory_map) ~= "table" then
        return false
    end
    local previous = PlayerState.quantity(state, item_id)
    if previous < amount then
        return false
    end
    state.inventory_map[item_id] = previous - amount
    return true
end

function PlayerState.solve_west_puzzle(state)
    if type(state) ~= "table" or state.puzzle_west_solved == true then
        return false
    end
    state.puzzle_west_solved = true
    return true
end

function PlayerState.claim_west_chest(state)
    if type(state) ~= "table" or state.puzzle_west_solved ~= true then
        return "locked"
    end
    if state.west_chest_claimed == true then
        return "already_claimed"
    end
    if type(state.inventory_map) ~= "table" or type(state.codex_unlocked_list) ~= "table" then
        return "inventory_unavailable"
    end
    local bell, shard = "curio_celadon_bell", "mat_celadon_shard"
    if PlayerState.quantity(state, bell) + 1 > registry.items[bell].max_stack or
        PlayerState.quantity(state, shard) + 2 > registry.items[shard].max_stack then
        return "inventory_full"
    end

    -- Verify space for both items before mutating the balance or marking the chest claimed.
    PlayerState.add_item(state, bell, 1)
    PlayerState.add_item(state, shard, 2)
    state.west_chest_claimed = true
    return "claimed"
end

function PlayerState.claim_daily(state, server_date)
    local today = date_key(server_date)
    if type(state) ~= "table" or today == "" then
        return 0, "clock_unavailable"
    end
    if date_key(state.daily_gift_last_date) >= today then
        return 0, "already_claimed"
    end

    local item_id = "mat_starsand"
    local gift = registry.gameplay.daily_starsand
    if PlayerState.quantity(state, item_id) + gift > registry.items[item_id].max_stack then
        return 0, "bag_full"
    end
    if PlayerState.add_item(state, item_id, gift) ~= gift then
        return 0, "bag_unavailable"
    end
    state.daily_gift_last_date = today
    return gift, "granted"
end

local function decode_profile(value)
    if type(value) ~= "string" then
        return value
    end
    if dkjson == nil or type(dkjson.decode) ~= "function" then
        return nil
    end
    local ok, raw, next_byte, err = pcall(dkjson.decode, value)
    if not ok or err or (type(next_byte) == "number" and value:find("%S", next_byte)) then
        return nil
    end
    return raw
end

-- The platform caller runs load/save inside DATASTORE after room sync. player_id is playerOpenID.
-- A failed read returns a playable in-memory profile with no binding, so it cannot overwrite a cloud save.
function PlayerState.load(player_id)
    local fallback = PlayerState.new(player_id)
    player_id = fallback.player_id
    if player_id == "" then
        return fallback, "invalid_player_id"
    end
    if DouyinNetService == nil or not DouyinNetService.isNetworkSettled or DouyinDataService == nil then
        return fallback, "storage_unavailable"
    end

    local invoked, store_status, store = pcall(function()
        return DouyinDataService.GetDataStore(STORE_NAME, player_id, false)
    end)
    if not invoked then
        return fallback, "store_exception"
    end
    if store_status ~= 0 or store == nil then
        return fallback, "store_open_failed", store_status
    end

    local read, read_status, raw = pcall(function()
        return store:GetData(SAVE_KEY)
    end)
    if not read then
        return fallback, "read_exception"
    end
    if read_status == DATA_NOT_FOUND or (read_status == 0 and raw == nil) then
        bindings[fallback] = { player_id = player_id, store = store, revision = 0, exists = false }
        return fallback, "new"
    end
    if read_status ~= 0 then
        return fallback, "read_failed", read_status
    end
    raw = decode_profile(raw)
    local invalid = snapshot_error(player_id, raw)
    if invalid then
        return fallback, invalid
    end

    local state = snapshot(player_id, raw)
    bindings[state] = { player_id = player_id, store = store, revision = state.save_revision, exists = true }
    return state, "loaded"
end

local function write_snapshot(binding, payload)
    local encoded = payload
    if dkjson ~= nil and type(dkjson.encode) == "function" then
        encoded = dkjson.encode(payload)
        if type(encoded) ~= "string" or #encoded > 6000 then
            return false, "invalid_save_payload"
        end
    end
    local accepted = false
    local code = binding.store:UpdateData(SAVE_KEY, function(current)
        local decoded = decode_profile(current)
        accepted = binding.exists and snapshot_error(binding.player_id, decoded) == nil
            and count(decoded.save_revision, MAX_COUNTER) == binding.revision
        if accepted then
            return encoded
        end
        return current
    end)
    if code == 0 then
        return accepted, accepted and "saved" or "save_conflict"
    end
    if code ~= DATA_NOT_FOUND then
        return false, "write_failed", code
    end
    if binding.exists then
        return false, "save_conflict"
    end

    -- This SDK does not have atomic creation. Recheck before the first SetData.
    local read_status, current = binding.store:GetData(SAVE_KEY)
    if read_status == 0 and current ~= nil then
        return false, "save_conflict"
    end
    if read_status ~= DATA_NOT_FOUND and read_status ~= 0 then
        return false, "read_before_create_failed", read_status
    end
    code = binding.store:SetData(SAVE_KEY, encoded)
    if code ~= 0 then
        return false, "write_failed", code
    end
    return true, "saved"
end

local function save_snapshot(state, source)
    if type(state) ~= "table" then
        return false, "invalid_save"
    end
    local binding = bindings[state]
    if not binding or state.player_id ~= binding.player_id then
        return false, "save_not_bound"
    end
    if DouyinNetService == nil or not DouyinNetService.isNetworkSettled then
        return false, "storage_unavailable"
    end
    if binding.revision >= MAX_COUNTER then
        return false, "save_revision_limit"
    end
    local player_id = binding.player_id
    if saves_in_progress[player_id] then
        return false, "save_in_progress"
    end

    local payload = snapshot(player_id, source)
    payload.save_revision = binding.revision + 1
    saves_in_progress[player_id] = true
    local invoked, saved, status, code = pcall(write_snapshot, binding, payload)
    saves_in_progress[player_id] = nil
    if not invoked then
        return false, "write_exception"
    end
    if saved then
        binding.revision = payload.save_revision
        binding.exists = true
        state.save_revision = payload.save_revision
    end
    return saved, status, code
end

function PlayerState.save(state)
    return save_snapshot(state, state)
end

function PlayerState.save_daily(state, server_date)
    if type(state) ~= "table" or type(state.inventory_map) ~= "table" then
        return 0, "invalid_save"
    end
    local candidate = snapshot(state.player_id, state)
    local amount, status = PlayerState.claim_daily(candidate, server_date)
    if amount == 0 then
        return 0, status
    end
    local saved, save_status, code = save_snapshot(state, candidate)
    if not saved then
        return 0, save_status, code
    end
    state.inventory_map.mat_starsand = candidate.inventory_map.mat_starsand
    state.codex_unlocked_list = candidate.codex_unlocked_list
    state.daily_gift_last_date = candidate.daily_gift_last_date
    return amount, "granted"
end

return PlayerState
