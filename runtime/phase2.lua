local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Guide = require("modules.guide_and_collect")
local Craft = require("modules.crafting_mini_game")
local Hud = require("runtime.hud")
local World = require("runtime.world")
local Exploration = require("runtime.explore_world")

local U = CS.UnityEngine
local log = require("official.core.logger").create("star_tide_phase2")
local FURNACE = registry.anchors.workshop_furnace.position
local STARSAND = "mat_starsand"
local EDITOR_STORE_DISABLED = -10015
local STORE_QUEUE_TIMEOUT = 12

local Phase2 = {}
Phase2.__index = Phase2

local function clock()
    return U.Time.realtimeSinceStartup
end

local function connected_player()
    if not CS.DouyinNetService.isNetworkSettled then
        return nil
    end
    local ok, id = pcall(function()
        local player = CS.DouyinPlayerService.GetLocalPlayer()
        return player and player.playerOpenID
    end)
    return ok and type(id) == "string" and id ~= "" and id or nil
end

local function server_date()
    local utc = CS.DouyinUtility.GetServerTime()
    if utc and utc.Year >= 2020 then
        return string.format("%04d-%02d-%02d", utc.Year, utc.Month, utc.Day)
    end
end

function Phase2:notify(message)
    if self.hud then
        self.hud:notify(message, clock())
    else
        self.pending_notice = message
    end
end

function Phase2:mark_changed()
    self.version = self.version + 1
    if self.profile_id then
        self.dirty = true
    end
end

function Phase2:can_change()
    return self.connected and (self.profile_id ~= nil or self.local_preview == true)
        and not self.daily_saving and not self.save_conflict
end

function Phase2:replace_profile(state)
    if self.state == state then return end
    self.craft:interrupt()
    if self.exploration then
        self.exploration:interrupt()
        self.exploration:set_state(state)
    end
    self.state, self.craft.state = state, state
    self.guide = Guide.new(state, self.joined_at)
    for _, point in ipairs(registry.collect_points) do
        self.world:set_marker(point, true)
    end
    self.world:set_route(nil)
    self.version = self.version + 1
end

function Phase2:run_store(operation, callback, write)
    local job = { account = self.account_id, since = clock(), write = write }
    self.store_job = job
    local function complete(ok, a, b, c)
        if self.store_job ~= job then return end
        self.store_job = nil
        if self.connection_interrupted or connected_player() ~= job.account then
            self.daily_saving = false
            return
        end
        if not ok then
            log:warn("data operation failed", tostring(a))
        end
        self:guard(function() callback(ok, a, b, c) end)
    end
    local queued, err = pcall(DATASTORE, function()
        if self.store_job ~= job then return end
        if self.connection_interrupted or connected_player() ~= job.account then
            complete(false, "account_changed")
            return
        end
        job.started = true
        local ok, a, b, c = pcall(operation)
        complete(ok, a, b, c)
    end)
    if not queued then
        complete(false, err)
    end
end

function Phase2:write_failed(status)
    self.next_store = clock() + 3
    if status == "save_conflict" then
        if self.dirty then
            self.save_conflict = true
            self:notify("存档已变更，请重新进入")
        else
            self.profile_id = nil
        end
    end
    if self.last_save_error ~= status then
        self.last_save_error = status
        log:warn("save pending", tostring(status))
    end
end

function Phase2:update_profile(now)
    local id = not self.connection_interrupted and connected_player() or nil
    self.connected = id ~= nil
    if not id then return end
    if id ~= self.account_id then
        if self.account_id then self:replace_profile(PlayerState.new(id)) end
        self.account_id = id
        self.profile_id, self.local_preview, self.store_job, self.save_conflict = nil, nil, nil, nil
        self.dirty, self.daily_saving, self.daily_pending = false, false, false
        self.saved_version, self.next_store, self.store_retry = nil, now, nil
        self.profile_failure_logged, self.last_save_error = nil, nil
    end
    local job = self.store_job
    if job and now - job.since >= STORE_QUEUE_TIMEOUT and (not job.started or not job.write) then
        self.store_job, self.daily_saving = nil, false
        self.next_store = now + 1
        log:warn("datastore operation timed out before a confirmed write")
    end
    if self.store_job or self.local_preview or self.save_conflict or now < self.next_store then return end
    self.next_store = now + 1
    if not self.profile_id then
        self:run_store(function()
            return PlayerState.load(id)
        end, function(ok, state, status, code)
            if ok and (status == "new" or status == "loaded") then
                self:replace_profile(state)
                self.profile_id = id
                self.daily_pending, self.dirty = true, false
                self.saved_version = self.version
                self.next_store = 0
            elseif ok and code == EDITOR_STORE_DISABLED then
                self:replace_profile(state)
                self.local_preview = true
                log:info("editor storage disabled; using an in-memory preview profile")
            else
                self.store_retry = math.min((self.store_retry or 3) * 2, 30)
                self.next_store = clock() + self.store_retry
                if not self.profile_failure_logged then
                    self.profile_failure_logged = true
                    self:notify("存档加载失败，正在重试")
                    log:warn("profile unavailable", tostring(status), tostring(code))
                end
            end
        end)
        return
    end

    if self.craft:is_open() then
        return
    end
    -- A confirmed reward holds the starsand balance and date in one save revision.
    if self.daily_pending then
        local date = server_date()
        if date and self.state.daily_gift_last_date >= date then
            self.daily_pending = false
        elseif date and PlayerState.quantity(self.state, STARSAND) + registry.gameplay.daily_starsand <=
                registry.items[STARSAND].max_stack then
            self.daily_saving = true
            self:run_store(function()
                return PlayerState.save_daily(self.state, date)
            end, function(ok, amount, result)
                self.daily_saving = false
                if ok and amount > 0 then
                    self.daily_pending, self.dirty = false, false
                    self.version = self.version + 1
                    self.saved_version = self.version
                    self:notify("每日赠礼  流光星砂 +3")
                else
                    self:write_failed(result or "daily_save_failed")
                end
            end, true)
            return
        end
    end

    if self.dirty then
        local version = self.version
        self:run_store(function()
            return PlayerState.save(self.state)
        end, function(ok, saved, status)
            if ok and saved then
                self.dirty = self.version ~= version
                self.saved_version, self.last_save_error = version, nil
            else
                self:write_failed(status or "save_failed")
            end
        end, true)
    end
end

function Phase2:result(result)
    if not result then
        return
    end
    if result.error then
        log:warn("craft interrupted", tostring(result.error))
    end
    if result.item_id then
        if registry.items[result.item_id].kind == "lantern" and self.guide:record("lantern_crafted", 1) then
            PlayerState.add_item(self.state, STARSAND, 3)
        end
        self:mark_changed()
        local prefix = result.reason == "timeout" and "超时结算" or "炼造成功"
        self:notify(string.format("%s  %s %s", prefix, result.tier:upper(), registry.items[result.item_id].name))
        if self.craft_feedback then pcall(self.craft_feedback) end
    else
        local messages = {
            exited = "已退出，材料未扣除",
            interrupted = "炼造中断，已恢复操作",
            missing_materials = "材料不足",
            reward_full = "该品质的物品已满",
            inventory_unavailable = "背包暂不可用",
        }
        self:notify(messages[result.reason] or "已恢复操作")
    end
    log:info("craft finished", result.reason, result.item_id or "-", result.score or 0)
end

function Phase2:guard(action)
    local ok, err = pcall(action)
    if not ok then
        local result = self.craft:interrupt()
        if self.exploration then
            self.exploration:interrupt()
        end
        if self.world.release then
            pcall(self.world.release)
        end
        self.guide:clear_path()
        pcall(self.world.set_route, self.world, nil)
        if result then
            pcall(self.result, self, result)
        end
        local message = tostring(err)
        if message ~= self.last_error then
            self.last_error = message
            log:warn("local runtime error", message)
        end
    end
end

function Phase2:mount_hud()
    local function guarded(action)
        return function(...)
            local args = table.pack(...)
            self:guard(function() action(table.unpack(args, 1, args.n)) end)
        end
    end
    self.hud = Hud.new(clock, {
        guide = guarded(function(now)
            local actor = self.world:local_actor()
            local status, route = self.guide:start_path(now, actor and actor.position)
            if status == "started" then
                self.world:set_route(route)
            elseif status == "nearby" then
                self.world:set_route(nil)
                self:notify("已抵达任务附近")
            elseif status == "no_walkway" then
                self.world:set_route(nil)
                self:notify("请返回相连的步道")
            end
        end),
        inventory = guarded(function()
            if self.hud.bag then
                self.hud:close_bag()
            else
                self.hud:open_bag()
            end
        end),
        craft = guarded(function(now)
            if not self:can_change() or not U.Application.isFocused then
                self:notify("存档连接中")
                return
            end
            local opened, reason, err = self.craft:open(now)
            if opened then
                self.guide:clear_path()
                self.world:set_route(nil)
                log:info("craft started")
            elseif reason == "missing_materials" then
                self:notify("星砂不足，请先采集 3 颗流光星砂")
            elseif reason == "control_unavailable" then
                self:notify("请在炉台旁停稳后重试")
            elseif err then
                log:warn("craft panel failed", tostring(err))
                self:notify("炼造中断，已恢复操作")
            end
        end),
        tap = guarded(function(now) self:result(self.craft:tap(now)) end),
        exit = guarded(function() self:result(self.craft:exit()) end),
        ingredient = guarded(function(id, now) self.craft:select_ingredient(id, now) end),
    })
    if self.pending_notice then
        self:notify(self.pending_notice)
        self.pending_notice = nil
    end
end

function Phase2:mount_exploration()
    local ok, exploration = pcall(Exploration.new, self.world, self.hud, self.state, {
        notify = function(message) self:notify(message) end,
        can_act = function()
            return self.connected and U.Application.isFocused and not self.craft:is_open()
                and not self.hud.bag and not self.world.release
        end,
        can_change = function() return self:can_change() end,
        changed = function() self:mark_changed() end,
    })
    if ok then
        self.exploration = exploration
    else
        log:warn("exploration initialization failed", tostring(exploration))
    end
end

function Phase2:scan(now, actor)
    local position = actor and actor.position
    local can_pick_up = actor ~= nil and not self.craft:is_open() and self:can_change()
    local multiplier = self.starsand_blessed_until and now < self.starsand_blessed_until and 2 or 1
    local picked, respawned, amounts = self.guide:collect(now, position, can_pick_up, multiplier)
    for _, point in ipairs(respawned) do
        self.world:set_marker(point, true)
    end
    if #picked > 0 then
        self:mark_changed()
    end
    for _, point in ipairs(picked) do
        self.world:set_marker(point, false)
        self.hud:show_pickup(point.position, registry.items[point.item_id].name, now, amounts[point.id])
        local particles, particle_error = pcall(self.world.pickup_particles, self.world, point)
        if not particles and not self.logged_particles then
            self.logged_particles = true
            log:warn("pickup particles", tostring(particle_error))
        end
        local audio, audio_error = pcall(self.world.pickup_audio, self.world)
        if not audio and not self.logged_audio then
            self.logged_audio = true
            log:warn("pickup audio", tostring(audio_error))
        end
    end
    if self.guide.guide_until or self.world.path_points then
        self.world:set_route(self.guide:path(now, position))
    end
end

function Phase2:update(now, actor, focused)
    self:update_profile(now)
    if not self.hud then
        if now < self.guide.hud_at or not actor or not self.world:resolve() then
            return
        end
        self:mount_hud()
        log:info("HUD ready")
        self:mount_exploration()
    end
    local interrupted = now - self.last_frame > 1.5 or not focused or not self.connected
    if self.craft:is_open() and
        (not self.world:lock_valid(actor) or interrupted) then
        self:result(self.craft:interrupt())
    end
    self.last_frame = now
    self:result(self.craft:tick(now))
    if not self.craft:is_open() and self.world.release then
        self.world.release()
    end
    if self.exploration then
        self.exploration:update(now, actor, interrupted)
    end

    if now >= self.next_scan then
        self.next_scan = now + 0.10
        self:scan(now, actor)
    end
    self.world:animate_route(now)
    local hud = self.hud
    hud:viewport()
    hud:update_top(self.guide, now)
    hud:update_furnace(self.world:near_furnace(actor), FURNACE)
    hud:update_notices(now)
    hud:update_bag(self.state, self.version)
    hud:update_craft(self.craft:view(now))
end

function Phase2.start()
    local now = clock()
    local state = PlayerState.new()
    local self = setmetatable({
        state = state, guide = Guide.new(state, now), world = World.new(),
        version = 0, joined_at = now, last_frame = now, next_scan = now, next_store = now,
    }, Phase2)
    self.craft = Craft.new(state, {
        lock = function() return self.world:lock(self.world:local_actor()) end,
        open_panel = function(view)
            self.hud:open_craft()
            self.hud:update_craft(view)
        end,
        close_panel = function() self.hud:close_craft() end,
    })
    return self
end

function Phase2:interrupt_controls()
    local ok, result = pcall(self.craft.interrupt, self.craft)
    if ok and result then pcall(self.result, self, result) end
    if self.exploration then pcall(self.exploration.interrupt, self.exploration) end
    if self.world.release then pcall(self.world.release) end
end

function Phase2:shutdown()
    self.store_job = nil
    self:interrupt_controls()
end

return Phase2
