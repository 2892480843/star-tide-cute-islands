local registry = require("config.world_registry")
local Altar = require("modules.altar_mix_and_social")
local Assets = require("runtime.altar_assets")
local Scene = require("runtime.altar_scene")
local View = require("runtime.altar_view")
local Motion = require("runtime.altar_motion")

local U = CS.UnityEngine
local log = require("official.core.logger").create("star_tide_phase4")
local Phase4 = {}
Phase4.__index = Phase4

local function clock()
    return U.Time.realtimeSinceStartup
end

function Phase4:older_controls()
    local host = self.host
    local explore = host.exploration
    return host.craft:is_open() or host.world.release ~= nil or
        (explore and (explore.play.motion ~= nil or explore.play.rescue ~= nil or explore.native_release ~= nil))
end

function Phase4:eligible()
    local host = self.host
    return not self:older_controls() and not self.review.lease and not host.hud.bag
        and host:can_change() and U.Application.isFocused
end

function Phase4:reward_changed(reason, index)
    local host = self.host
    if reason == "unlocked" then
        host.guide:record("altar_completed", 1)
        host:notify("永久解锁  星光飞鸢")
        log:info("star kite unlocked")
    else
        local slot = registry.altar_slots[index]
        host:notify(registry.items[slot.item_id].name .. "已点亮")
        log:info("altar offering", slot.item_id)
    end
    host:mark_changed()
end

function Phase4:offer(now)
    local actor = self.host.world:local_actor()
    if not actor or not self:eligible() or not actor:CanMove() or not actor:IsGrounded() then
        return
    end
    local point = actor.position
    local index = self.logic:slot_at(point)
    if not index then
        return
    end
    local result = self.logic:choose_offer(index, point, now)
    if result ~= "confirm" then
        return
    end
    if self.logic:confirm_offer(index, point, now, actor) == "last_offering" then
        self.host:notify("星潮降临")
    end
end

function Phase4:toggle_mount()
    local actor = self.host.world:local_actor()
    local ready = actor ~= nil and actor:CanMove() and self:eligible()
    local mounted = self.logic:toggle_mount(ready)
    if mounted == true then
        if not self.flight:start(actor) then
            self.logic.mounted = false
        end
    elseif mounted == false then
        self.flight:stop(false)
    end
end

function Phase4:guard(action)
    local ok, err = pcall(action)
    if not ok then
        if self.logic then
            pcall(self.logic.skip_review, self.logic)
        end
        pcall(self.review.recover, self.review)
        if self.flight then
            pcall(self.flight.stop, self.flight, self:older_controls())
        end
        local message = tostring(err)
        if message ~= self.last_error then
            self.last_error = message
            log:warn("altar runtime error", message)
        end
    end
end

function Phase4:mount()
    local host = self.host
    local assets = Assets.new()
    self.scene = Scene.new(host.world, assets)
    self.flight = Motion.Flight.new(self.scene.root, assets)
    self.logic = Altar.new(host.state, {
        begin_review = function(actor)
            if not host.world:prepare_control(actor) then return nil end
            return self.review:begin(actor)
        end,
        changed = function(...)
            self:reward_changed(...)
        end,
    })
    local function guarded(action)
        return function(now)
            self:guard(function() action(now) end)
        end
    end
    self.view = View.new(host.hud, clock, {
        offer = guarded(function(now) self:offer(now) end),
        cancel = guarded(function() self.logic:cancel_offer() end),
        skip = guarded(function()
            self.logic:skip_review()
            log:info("review skipped")
        end),
        mount = guarded(function() self:toggle_mount() end),
    })
    log:info("altar ready")
end

function Phase4:render(now, stage)
    local ok, err = pcall(function()
        self.scene:prepare_sky()
        self.scene:update_offerings(self.logic.state, now)
        self.scene:update_show(now, stage and stage.started)
    end)
    if not ok and tostring(err) ~= self.last_visual_error then
        self.last_visual_error = tostring(err)
        log:warn("altar effect error", self.last_visual_error)
    end
end

function Phase4:update(now, actor, focused)
    local host = self.host
    if not self.view then
        if not host.hud or not host.world.root or self.initialized then
            return
        end
        self.initialized = true
        self:mount()
    end
    local position = actor and actor.position
    local eligible = actor ~= nil and self:eligible()
    local interrupted = now - (self.last_frame or now) > 1.5 or not focused or not host.connected or
        (self.review.lease and self.review.lease.actor ~= actor)
    self.last_frame = now
    if self.logic.state ~= host.state then
        self.flight:stop(self:older_controls())
        self.logic:set_state(host.state)
    end
    self.logic:update(now, actor, position, eligible and actor:CanMove() and actor:IsGrounded(), interrupted)
    local stage = self.logic.show
    if stage and stage.review then
        if not self.review:frame(actor, now - stage.started, registry.gameplay.altar.camera_seconds) then
            self.logic:skip_review()
        end
    else
        self.review:recover()
    end

    local suppressed = self:older_controls() or self.review.lease ~= nil or not host.connected
        or not focused or (stage and stage.review) or false
    self.flight:update(actor, suppressed)
    if self.logic.mounted and not self.flight.actor then
        self.logic.mounted = false
    end
    if self.logic.state.mount_unlocked and host.guide:record("altar_completed", 1) then
        host:mark_changed()
    end
    self:render(now, stage)

    local slot = eligible and not (stage and stage.review) and self.logic:slot_at(position) or nil
    self.view:update({
        state = self.logic.state, position = position, slot = slot,
        has = slot and self.logic:has_item(slot),
        confirming = self.logic.confirm and self.logic.confirm.index == slot,
        review = stage and stage.review == true or false,
        mount_unlocked = self.logic.state.mount_unlocked == true,
        mount_enabled = eligible and not suppressed and actor:CanMove(),
        mounted = self.logic.mounted,
    })
end

function Phase4.start(host)
    local self = setmetatable({ host = host, review = Motion.Review.new() }, Phase4)
    host.world.before_lock = function(actor)
        if self:older_controls() or self.review.lease or not host.connected or not U.Application.isFocused then
            return false
        end
        return not self.flight or self.flight:suspend(actor)
    end
    return self
end

function Phase4:shutdown()
    self:interrupt_camera()
    if self.flight then pcall(self.flight.stop, self.flight, false) end
    if self.scene then pcall(self.scene.end_show, self.scene) end
end

function Phase4:interrupt_camera()
    if self.logic then pcall(self.logic.skip_review, self.logic) end
    pcall(self.review.recover, self.review)
end

return Phase4
