local registry = require("config.world_registry")
local PlayerState = require("core.player_state")
local Altar = require("modules.altar_mix_and_social")
local Room = require("modules.wish_room")
local Social = Altar.Social
local View = require("runtime.wish_view")
local Effects = require("runtime.wish_effects")
local Photo = require("runtime.photo_mode")
local Market = require("runtime.market_polish")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Log = require("official.core.logger").create("star_tide_phase5")

local Phase5 = {}
Phase5.__index = Phase5
local STATION = registry.anchors.wish_launch.position
local HOST_SCRIPT = "modules_star-tide-wish-host.lua"
local SPOT_LABELS = { "廊桥入画", "祈愿留影", "月洞门合影", "星潮共赏" }

local function clock()
    return U.Time.realtimeSinceStartup
end

local function within(position, target, radius)
    return position and (position.x - target.x)^2 + (position.y - target.y)^2 +
        (position.z - target.z)^2 <= radius^2
end

local function local_player()
    return CS.DouyinPlayerService.GetLocalPlayer()
end

local function actor_for(id)
    local player = CS.DouyinPlayerService.GetPlayer(id)
    return player and player:GetActor() or nil
end

function Phase5:available(actor)
    local stage = self.altar.logic and self.altar.logic.show
    return actor ~= nil and actor:CanMove() and self.altar:eligible() and
        not (stage and stage.review) and not (self.photo and self.photo.releases)
end

function Phase5:can_photo(actor)
    return actor ~= nil and actor:CanMove() and self.host.connected and U.Application.isFocused
        and not self.altar:older_controls() and not self.altar.review.lease
end

function Phase5:room_identity(now, connected)
    local host = self.host
    if not connected or self.room_account ~= host.account_id then
        self.room_id, self.room_probe, self.next_room_probe = nil, nil, nil
        self.room_account = host.account_id
    end
    if not connected then return nil end
    if host.local_preview then return "editor-preview" end
    if self.room_id then return self.room_id end
    if not host.profile_id or now < (self.next_room_probe or 0) then return nil end
    local probe = {}
    self.room_probe, self.next_room_probe = probe, now + 3
    local ok = pcall(function()
        DouyinRoomService.GetCurrentRoomInfo(function(info)
            if self.room_probe ~= probe or self.room_account ~= host.account_id then return end
            local id = info and info.roomID
            if type(id) == "string" and id ~= "" and #id <= 128 then self.room_id = id end
        end)
    end)
    if not ok then self.room_probe = nil end
    return self.room_id
end

function Phase5:sync(now)
    if now >= (self.next_clock or 0) then
        self.next_clock = now + 0.16
        local connected = CS.DouyinNetService.isNetworkSettled and not self.host.connection_interrupted
        self.wish_room_id = self:room_identity(now, connected)
        if connected then
            local server_time = tonumber(CS.DouyinUtility.GetServerUnixTime())
            if server_time and server_time > 0 and server_time ~= self.server_time then
                self.server_time, self.server_sample = server_time, now
            end
            self.clock_live = server_time ~= nil and server_time > 0
        else
            self.server_time, self.clock_live = nil, false
        end
        self.ready = false
        if not Lifetime.alive(self.room_object) then
            local object = U.GameObject.Find("star_tide_wish_host")
            local bound = object and object:GetDouyinScript(HOST_SCRIPT)
            self.room_script = bound and bound.script or nil
            self.room_object = self.room_script and object or nil
            if self.room_script and self.teardown then self.room_script.BindLocalRuntimeTeardown(self.teardown) end
        end
        if self.room_script then
            local wire = self.room_script.ReadWishLedger()
            if self.server_time and wire ~= nil and wire ~= self.wire and wire ~= self.bad_wire then
                local room = Room.decode(dkjson, wire)
                if room then
                    self.wire, self.room, self.bad_wire = wire, room, nil
                else
                    self.bad_wire = wire
                    Log:warn("unreadable wish room snapshot")
                end
            end
            self.ready = self.server_time ~= nil and wire ~= nil and wire == self.wire
        end
    end
    if not self.ready or not self.clock_live then return nil end
    return Room.server_time(self.server_time, self.server_sample, now)
end

function Phase5:send(p)
    return self.room_script.SendWishRequest(p.player, p.variant, p.wish, p.issued, p.nonce)
end

function Phase5:request(now)
    local host = self.host
    local actor = host.world:local_actor()
    if not self.picking or not self:available(actor) or not within(actor.position, STATION, 3) then return end
    local player = local_player()
    if not self.ready or not self.clock_live or not Room.server_time(self.server_time, self.server_sample, now)
        or not self.wish_room_id or not player then
        host:notify("房间同步中")
        return
    end
    if self.last_issued == self.server_time then return end
    local request = Social.reserve(host.state, player.playerID, self.variant, self.wish,
        self.server_time, math.random(1, 2147483647), self.wish_room_id, self.room.count)
    if not request then return end
    host:mark_changed()
    host.next_store = math.min(host.next_store, now)
    self.reservation, self.wish_version, self.sent = request, host.version, false
    self.last_issued, self.next_retry = self.server_time, now
end

function Phase5:resolve_request(now, shared_time)
    local host = self.host
    local pending = host.state.pending_wish
    if not pending or not shared_time or not self.wish_room_id or not host:can_change() then return end
    if Social.acknowledge(host.state, self.room, self.wish_room_id) then
        host.guide:record("lantern_launched", 1)
        host:mark_changed()
        self.quick_until, self.picking = now + 3, false
        host:notify("祈愿天灯已放飞")
        Log:info("wish acknowledged", self.room.count)
        self.reservation = nil
        return
    end
    local ours = self.reservation == pending
    local result = Social.expire(host.state, self.room, self.wish_room_id, shared_time, ours and not self.sent)
    if result then
        self.reservation = nil
        host:mark_changed()
        host:notify(result == "refunded" and "放灯未确认，天灯已退回" or "上一盏放灯回执不可用")
        return
    end
    -- In a cloud session the charge must survive a reload before the room can accept the wish.
    local saved = host.local_preview or not ours or (host.saved_version or -1) >= self.wish_version
    if saved and pending.room == self.wish_room_id and now >= (self.next_retry or 0)
        and self.server_time <= pending.issued + Room.request_seconds then
        self.next_retry = now + 0.85
        if self:send(pending) then self.sent = true end
    end
end

function Phase5:spot(actor, now)
    if not actor then return nil end
    local position = actor.position
    for i, spot in ipairs(registry.photo_spots) do
        if (i ~= 3 or self.host.state.puzzle_west_solved)
            and within(position, registry.anchors[spot.id].position, i == 4 and 2.15 or 1.65) then
            return i
        end
    end
    if now < (self.quick_until or 0) and within(position, STATION, 5.5) then return 2 end
end

function Phase5:play_pose(actor, name)
    if self.room_script and actor and self.room_script.PlayWishPose(actor, name) then
        Log:info("wish pose played", name)
    end
end

function Phase5:enter_photo(now, from_spot)
    local actor = self.host.world:local_actor()
    if not self:can_photo(actor) then return end
    local spot = self:spot(actor, now)
    if from_spot and not spot then return end
    self.picking = false
    if self.photo:begin(actor, spot) then
        self.effects:photo(spot, actor, now)
        if spot == 1 then
            self:play_pose(actor, "lantern")
            self.effects:hold_photo_lantern(actor, now)
        elseif spot == 2 then
            self:play_pose(actor, "prayer")
        end
    end
end

function Phase5:mount()
    local host = self.host
    self.effects = Effects.new(host.world.root, host.hud.texture)
    local function action(fn)
        return function(now) self:guard(function() fn(now) end) end
    end
    self.view = View.new(host.hud, clock, {
        open = action(function()
            local actor = host.world:local_actor()
            if self:available(actor) and within(actor.position, STATION, 3) then
                self.picking = true
                self.variant, self.wish, self.view.page = nil, nil, 1
                for i, id in ipairs(Room.lantern_ids) do
                    if PlayerState.quantity(host.state, id) > 0 then self.variant = i; break end
                end
                self.view.lantern_page = (self.variant or 1) <= 2 and 1 or 2
            end
        end),
        close = action(function() self.picking = false end),
        variant = action(function(index) self.variant = index end),
        wish = action(function(index) self.wish = index end),
        release = action(function(now) self:request(now) end),
        clean = action(function(now) self:enter_photo(now, false) end),
        photo = action(function(now) self:enter_photo(now, true) end),
        exit = action(function() self.photo:restore() end),
    })
    self.photo = Photo.new()
    host.craft_feedback = function() self.effects:craft_feedback() end
    self.audio_at = clock() + 0.65
    Log:info("wish and photo ready")
end

function Phase5:update(now, actor, focused)
    local host = self.host
    local shared_time = self:sync(now)
    if not self.market_ready then self.market_ready = Market.apply(host.world) end
    if not self.view then
        if not host.hud or not host.world.root then return end
        self:mount()
    end
    if self.audio_at and now >= self.audio_at then
        self.audio_at = nil
        self:guard(function() self.effects:prepare_audio() end)
    end
    if not self.cloud_ready and self.market_ready and not (self.altar.logic and self.altar.logic.show) then
        local ok, work, ready = pcall(Market.clouds, self.cloud_build)
        if ok then
            self.cloud_build, self.cloud_ready = work, ready
        else
            self.cloud_ready = true
            Log:warn("dusk sky unavailable", tostring(work))
        end
    end
    self:resolve_request(now, shared_time)
    local rain, blessing = 0, 0
    if shared_time then rain, blessing = Room.timers(self.room, shared_time) end
    host.starsand_blessed_until = blessing > 0 and now + blessing or nil
    if self.photo.releases and (actor ~= self.photo.actor or self.altar:older_controls() or not focused or not host.connected) then
        self.photo:restore()
    end
    if self.photo.pending_camera then
        local player = focused and host.connected and actor and actor:CanMove() and actor or nil
        self.photo:finish_camera_restore(now, player)
    end
    local eligible = self:available(actor)
    local near_wish = eligible and within(actor.position, STATION, 3)
    if self.picking and not near_wish then self.picking = false end
    local spot = actor and self:spot(actor, now)
    if spot and self.last_spot ~= spot and (spot == 3 or spot == 4) then
        self.effects:photo(spot, actor, now)
    end
    self.last_spot = spot
    self.effects:update_spots(now, actor, host.state.puzzle_west_solved == true)
    if shared_time then
        if now >= (self.next_visual or 0) then
            self.next_visual = now + 0.048
            self.effects:update_pool(self.room, shared_time, not self.rendered, actor_for,
                function(a, name) self:play_pose(a, name) end)
            self.rendered = true
        end
        self.effects:update_rain(self.room, rain, shared_time)
    elseif self.rendered then
        self.effects:hide_room()
        self.rendered = false
    end
    local variant_id = Room.lantern_ids[self.variant]
    self.view:update({
        state = host.state, count = shared_time and self.room.count or 0, ready = shared_time ~= nil, blessing = blessing,
        near_wish = near_wish, picking = self.picking == true, waiting = host.state.pending_wish ~= nil,
        can_launch = shared_time ~= nil and self.wish_room_id ~= nil and self.wish ~= nil and variant_id ~= nil
            and PlayerState.quantity(host.state, variant_id) > 0,
        variant = self.variant, wish = self.wish, announce = rain > 15.5,
        photo = eligible and spot and SPOT_LABELS[spot] or nil,
        clean = self.photo.releases ~= nil, can_clean = self:can_photo(actor),
    })
end

function Phase5:guard(fn)
    local ok, err = pcall(fn)
    if not ok then
        if self.photo then self.photo:restore() end
        if tostring(err) ~= self.last_error then
            self.last_error = tostring(err)
            Log:warn("wish runtime error", self.last_error)
        end
    end
end

function Phase5.start(host, altar, teardown)
    return setmetatable({ host = host, altar = altar, teardown = teardown, room = Room.new() }, Phase5)
end

function Phase5:shutdown()
    if self.photo then pcall(self.photo.restore, self.photo) end
    if self.cloud_build then pcall(Market.restore_clouds, self.cloud_build) end
end

function Phase5:disconnect()
    self.room_id, self.room_probe, self.next_room_probe = nil, nil, nil
    self.ready, self.server_time, self.next_clock = false, nil, 0
    self.host.starsand_blessed_until = nil
    if self.photo then self.photo:restore() end
    if self.effects and self.rendered then self.effects:hide_room() end
    self.rendered = false
end

return Phase5
