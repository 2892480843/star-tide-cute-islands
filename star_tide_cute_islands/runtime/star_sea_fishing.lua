local registry = require("config.world_registry")
local Fishing = require("modules.star_sea_fishing")
local View = require("runtime.star_sea_fishing_view")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Camera = CS.DouyinCameraService
local logger = require("official.core.logger").create("star-sea-fishing")
local rules = registry.gameplay.fishing
local ready_timeout = 25

local Link = require("modules.world_interconnect")

local Runtime = {}
Runtime.__index = Runtime

local failure_message = {
    line_broke = "线绷得太紧，星鱼溜走了",
    fish_escaped = "钓线松掉了，星鱼溜走了",
    idle_timeout = "星鱼等不及，游回星海了",
    reel_timeout = "星鱼游回星海了",
}

local function distance_squared(a, b)
    return (a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2
end

local function descendant(parent, name)
    if parent.name == name then return parent end
    for i = 0, parent.childCount - 1 do
        local child = descendant(parent:GetChild(i), name)
        if child then return child end
    end
end

function Runtime.new(anchors, dock, base, access)
    local self = setmetatable({base = base, access = access, spots = {}, fish = {}}, Runtime)
    for _, id in ipairs(registry.fishing_spots) do
        local spot = assert(anchors:Find(id), "Missing fishing position " .. id)
        self.spots[#self.spots + 1] = spot
    end
    local aquarium = descendant(dock, "aquarium_fish")
    for index, id in ipairs(registry.fish_ids) do
        local fish = aquarium and descendant(aquarium, id)
        if fish then
            self.fish[id] = {
                node = fish, position = fish.localPosition, rotation = fish.localRotation,
                scale = fish.localScale, offset = index * 1.41,
            }
            fish.gameObject:SetActive(false)
        end
    end
    self.bobber_source = descendant(dock, "fishing_bobber")
    self.view = View.new(base, {
        begin = function(now) self:guard(self.enter, now) end,
        cast = function(now) self:guard(self.cast, now) end,
        tap = function(now) self:guard(self.tap, now) end,
        exit = function(now) self:stop(now) end,
        catalog = function(now) self:guard(self.open_catalog, now) end,
    })
    return self
end

function Runtime:guard(call, ...)
    local ok, err = pcall(call, self, ...)
    if not ok then
        self:stop(U.Time.realtimeSinceStartup)
        logger:warnOnce("interaction", tostring(err))
    end
end

function Runtime:nearest(actor)
    if not self.access.available() or not actor or not actor.isLocal or not actor:IsGrounded()
        or not actor:CanMove() or Camera.IsPhotographMode() then return end
    local nearest, best = nil, rules.radius^2
    local position = actor.position
    for _, spot in ipairs(self.spots) do
        local distance = distance_squared(position, spot.position)
        if distance <= best then nearest, best = spot, distance end
    end
    return nearest
end

function Runtime:enter(now)
    if self.session or self.catalog_open then return end
    local actor = self.access.actor()
    local spot = self:nearest(actor)
    if not spot then return end
    local profile, writable = self.access.profile()
    if not profile or (not writable and not self.access.preview) then
        return self.base:notify("正在连接存档，稍后开始垂钓", now)
    end
    local position = spot.position
    local side = (tonumber(actor.actorID) or 1) % 3 - 1
    local stand = U.Vector3(position.x + side * .42, position.y + .12, position.z)
    self.session = {actor = actor, stand = stand, spot = spot, round = Fishing.new(now), started = now}
    if not self.access.lock(actor) then return self:stop(now) end
    actor:Teleport(stand, U.Quaternion.identity)
    local ok, yaw = pcall(Camera.GetYaw)
    if ok and type(yaw) == "number" then
        self.session.camera_yaw = yaw
        pcall(Camera.SetYaw, 0)
    end
    if not self.view:open() then return self:stop(now) end
    self.view:entry(false)
    if not self.view:render(self.session.round, now) then self:stop(now) end
end

function Runtime:open_catalog(now)
    if self.session or not self:nearest(self.access.actor()) then return end
    local profile = self.access.profile()
    if not profile then return self.base:notify("钓鱼图鉴加载中", now) end
    self.catalog_open = self.view:show_catalog(Fishing.catalog(profile))
end

function Runtime:cast(now)
    local session = self.session
    if not session or not Fishing.cast(session.round, now) then return end
    local source = self.bobber_source
    if not source then return end
    local ok, object = pcall(U.Object.Instantiate, source.gameObject)
    if not ok or not Lifetime.alive(object) then
        logger:warnOnce("bobber", "Could not create the world fishing bobber")
        return
    end
    self.bobber = object
    local spot = session.spot.position
    session.float_position = U.Vector3(session.stand.x, spot.y - 1, spot.z + 3.6 + session.round.cast_strength * 1.6)
    self:update_bobber(now)
end

function Runtime:tap(now)
    if self.session then Fishing.tap(self.session.round, now) end
end

function Runtime:update_bobber(now)
    if not Lifetime.alive(self.bobber) then return end
    local session = self.session
    local world = session.float_position
    local since_bite = now - session.round.bite_at
    local flicker = since_bite >= 0 and since_bite < .86
    self.bobber:SetActive(not flicker or math.floor(since_bite * 10) % 2 == 0)
    local bob = math.sin(now * 5.4) * .045
    if flicker then bob = bob + math.abs(math.sin(since_bite * 15)) * .18 end
    self.bobber.transform.position = U.Vector3(world.x, world.y + bob, world.z)
end

function Runtime:stop(_)
    local session, bobber = self.session, self.bobber
    self.session, self.bobber, self.catalog_open = nil, nil, false
    pcall(self.access.release)
    pcall(self.view.close, self.view)
    if session and session.camera_yaw then pcall(Camera.SetYaw, session.camera_yaw) end
    if Lifetime.alive(bobber) then pcall(U.Object.Destroy, bobber) end
end

function Runtime:refresh_aquarium(profile)
    if self.display_profile == profile then return end
    self.display_profile = profile
    local found = {}
    for _, id in ipairs(Fishing.display_ids(profile)) do found[id] = true end
    for id, fish in pairs(self.fish) do
        fish.showing = found[id] == true
        fish.node.gameObject:SetActive(fish.showing)
    end
end

function Runtime:swim(now)
    for _, fish in pairs(self.fish) do
        if fish.showing then
            local t = now * .82 + fish.offset
            local p, scale = fish.position, fish.scale
            local progress = fish.entered and math.min(1, (now - fish.entered) / 1.3) or 1
            local glide = (1 - progress)^2
            local size = 1 - .42 * glide
            fish.node.localPosition = U.Vector3(p.x + .21 * math.sin(t) - .78 * glide,
                p.y + .095 * math.sin(.69 * t) - .16 * glide, p.z + .13 * math.cos(t))
            fish.node.localRotation = fish.rotation * U.Quaternion.Euler(0, 13 * math.cos(t), 0)
            fish.node.localScale = U.Vector3(scale.x * size, scale.y * size, scale.z * size)
        end
    end
end

function Runtime:finish(round, profile, now)
    self:stop(now)
    if round.phase == "failed" then
        return self.base:notify(failure_message[round.failure] or "星鱼游回星海了", now)
    end
    local result = Fishing.settle(round, profile)
    if not result then return self.base:notify("垂钓结算失败，请重试", now) end
    local dew = Link.caught_fish(profile)
    if result.badge_awarded then self.access.record_badge() end
    self.access.changed(now, true)
    self.last_result = result
    if self.fish[result.id] then self.fish[result.id].entered = now end
    self.display_profile = nil
    self:refresh_aquarium(profile)
    local extra = result.badge_awarded and "  获得汐光星章" or (result.display and "  已入水族馆" or "")
    self.base:notify(string.format("钓获 %s  +%d 星光币%s", result.name, result.coins, extra..(dew and "  星海露珠 +1" or "")), now)
end

function Runtime:update(actor, now, interrupted)
    local profile, writable = self.access.profile()
    self:refresh_aquarium(profile)
    self:swim(now)
    local session = self.session
    if not session then
        local near = not interrupted and self:nearest(actor) or nil
        self.nearby = near
        if self.catalog_open and not near then self:stop(now) end
        self.view:entry(near ~= nil)
        return
    end
    if interrupted or actor ~= session.actor or not actor or not actor.isLocal
        or not self.access.available() or Camera.IsPhotographMode()
        or distance_squared(actor.position, session.stand) > 1
        or not profile or (not writable and not self.access.preview) then
        return self:stop(now)
    end
    local round = session.round
    if round.phase == "ready" and now - session.started >= ready_timeout then
        self:stop(now)
        return self.base:notify("垂钓已取消，可以再次抛竿", now)
    end
    local phase = Fishing.hold(round, now, self.view:held())
    if phase == "success" or phase == "failed" then return self:finish(round, profile, now) end
    self:update_bobber(now)
    if not self.view:render(round, now) then self:stop(now) end
end

function Runtime:snapshot()
    local round = self.session and self.session.round
    local displayed = 0
    for _, fish in pairs(self.fish) do if fish.showing then displayed = displayed + 1 end end
    local profile = self.access.profile()
    return {
        nearby = self.nearby and self.nearby.name, phase = round and round.phase,
        charge = round and round.charge, tension = round and round.tension,
        bite_at = round and round.bite_at, safe_elapsed = round and round.safe_elapsed,
        result = self.last_result, catalog_open = self.catalog_open == true, displayed = displayed,
        total_fish = profile and profile.total_fish, coins = profile and profile.inventory_map.coin_star,
    }
end

return Runtime
