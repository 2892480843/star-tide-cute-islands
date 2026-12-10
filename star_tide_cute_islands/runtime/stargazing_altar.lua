local Registry = require("config.world_registry")
local Rules = require("modules.stargazing_altar")
local Scene = require("runtime.stargazing_altar_scene")
local Review = require("runtime.stargazing_altar_camera")
local Flight = require("runtime.stargazing_star_kite")
local View = require("runtime.stargazing_altar_view")
local log = require("official.core.logger").create("stargazing-altar")

local Altar = {}
Altar.__index = Altar
local show_rules = Registry.gameplay.altar

function Altar.new(root, whale, kite, workshop_view, access)
    local self = setmetatable({ root = root, access = access, review = Review.new() }, Altar)
    self.scene = Scene.new(root, whale)
    self.positions = self.scene:slot_positions()
    self.flight = Flight.new(kite)
    self.view = View.new({
        light = function(index, now) self:guard(self.light, index, now) end,
        skip = function(now) self:guard(self.finish, now, true) end,
        toggle = function(now) self:guard(self.toggle, now) end,
    }, workshop_view)
    return self
end

function Altar:guard(call, ...)
    local ok, result = pcall(call, self, ...)
    if ok then return result end
    log:warnOnce("altar-error", tostring(result))
    pcall(self.interrupt, self)
end

function Altar:start(actor, now)
    if self.show or self.release_pending or not self.access.lock(actor) then return false end
    self.show = { actor = actor, start = now, until_time = now + show_rules.show_seconds }
    self.scene:start(now)
    self.show.camera = self.review:start(actor, self.root.position)
    log:info("Star Whale awakened")
    return true
end

function Altar:finish(now, unlock)
    local showing = self.show ~= nil
    self.show = nil
    if showing or self.release_pending then
        self.release_pending = self.access.release() ~= true
        self.review:stop()
        self.scene:stop()
    end
    if not (showing and unlock) then return end
    local profile = self.access.profile()
    if not profile then return end
    local unlocked = Rules.unlock(profile)
    local journal = self.access.record("altar_awakened")
    if unlocked or journal then self.access.changed(now) end
    if unlocked then self.access.notice("永久解锁  星光飞鸢", now) end
end

function Altar:light(index, now)
    if self.show or self.release_pending or not self.access.available() then return end
    local actor = self.access.actor()
    local profile, writable = self.access.profile()
    if not actor or not actor.isLocal or not actor:CanMove() or not profile then return end
    if not (writable or self.access.preview) then
        self.access.notice("星章进度暂时无法保存", now)
        return
    end
    local lit, reason, completed = Rules.light(profile, index, actor.position, self.positions)
    if not lit then
        if reason == "reward_full" then self.access.notice("请留出 20 枚星光币空间", now) end
        return
    end
    self.access.changed(now)
    self.scene:light(index, now)
    self.access.notice("点亮星章  星光币 +20", now)
    log:info("Altar badge lit", index)
    if completed and not profile.mount_unlocked then self:start(actor, now) end
end

function Altar:replay(actor, now)
    local profile = self.access.profile()
    return profile and self.access.available() and Rules.all_lit(profile) and self:start(actor,now)
end

function Altar:toggle(now)
    local profile = self.access.profile()
    if not profile or not profile.mount_unlocked or self.show or not self.access.available() then return end
    self.mounted = not self.mounted
    if not self.mounted then self.flight:suspend() end
end

local function near_altar(point, center)
    return (point.x - center.x)^2 + (point.z - center.z)^2 <= 10^2 and math.abs(point.y - center.y) < 5
end

function Altar:update(actor, now, interrupted)
    local profile, writable = self.access.profile()
    local local_actor = actor and actor.isLocal
    local available = local_actor and not interrupted and self.access.available() and actor:CanMove()
    if self.release_pending then self.release_pending = self.access.release() ~= true end
    if self.show then
        local show = self.show
        -- A long frame or temporary focus loss must not restart a running show.
        if actor ~= show.actor then
            self:finish(now, false)
        elseif now >= show.until_time then
            self:finish(now, true)
        elseif show.camera then
            show.camera = self.review:update(now - show.start, show_rules.review_seconds, self.scene:whale_position())
        end
    elseif profile and available and not self.release_pending and (writable or self.access.preview)
        and not profile.mount_unlocked and near_altar(actor.position, self.root.position) and Rules.all_lit(profile) then
        -- Completing the five lights and completing the show are separate saves.
        self:start(actor, now)
    end
    self.scene:update(now, profile)
    local unlocked = profile and profile.mount_unlocked == true
    local rainbow = profile and profile.expansion_e4 and profile.expansion_e4.rainbow_kite == true
    self.flight:update(actor, unlocked and self.mounted, available and not self.show and not self.release_pending, now, rainbow)

    local prompt, lit
    if profile then
        lit = Rules.lit_count(profile)
        if available and not self.show and not self.release_pending then
            local index = Rules.nearest(profile, actor.position, self.positions)
            prompt = Rules.prompt(profile, index)
        end
    end
    self.view:update({ prompt = prompt, lit = lit or 0, time = now, showing = self.show ~= nil,
        unlocked = unlocked, mounted = self.mounted, blocked = not available or self.release_pending == true })
end

function Altar:interrupt()
    self.flight:suspend()
    self:finish(0, false)
end

function Altar:destroy()
    self:interrupt()
    self.review:stop()
    self.scene:destroy()
    self.flight:destroy()
    self.view:destroy()
end

function Altar:snapshot(now)
    local profile = self.access.profile()
    return {
        lit = profile and Rules.lit_count(profile) or 0,
        unlocked = profile and profile.mount_unlocked or false,
        equipped = self.mounted == true,
        elapsed = self.show and now - self.show.start or 0,
        showing = self.show ~= nil, reviewing = self.show and self.show.camera == true or false,
        fireworks = self.scene:firework_count(),
    }
end

return Altar
