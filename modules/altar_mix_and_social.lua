local registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local Altar = {}
Altar.__index = Altar

local RULES = registry.gameplay.altar
local MOUNT = registry.gameplay.mount
local MOUNT_ID = "mount_star_kite"
local SLOT_RADIUS = 2.55
local ALTAR_RADIUS = 11
local CONFIRM_SECONDS = 5
local NOMINAL_FALL_ACCEL = 14.9
local GLIDE_ACCEL = 4.8
local GLIDE_LIMIT = -3.2

local function distance_squared(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x * x + y * y + z * z
end

function Altar.new(state, port)
    return setmetatable({ state = state, port = port, mounted = false }, Altar)
end

function Altar:all_offered()
    for _, slot in ipairs(registry.altar_slots) do
        if not self.state.altar_slots_state[slot.item_id] then
            return false
        end
    end
    return true
end

function Altar:slot_at(position)
    if not position then
        return nil
    end
    local nearest, distance = nil, SLOT_RADIUS ^ 2
    for i, slot in ipairs(registry.altar_slots) do
        if not self.state.altar_slots_state[slot.item_id] then
            local delta = distance_squared(position, registry.anchors[slot.anchor_id].position)
            if delta <= distance then
                nearest, distance = i, delta
            end
        end
    end
    return nearest
end

function Altar:has_item(index)
    local slot = registry.altar_slots[index]
    return slot ~= nil and PlayerState.quantity(self.state, slot.item_id) > 0
end

function Altar:cancel_offer()
    self.confirm = nil
end

function Altar:choose_offer(index, position, now)
    if self:slot_at(position) ~= index or not registry.altar_slots[index] then
        return "out_of_range"
    end
    if not self:has_item(index) then
        return "missing"
    end
    if self.confirm and self.confirm.index == index and now < self.confirm.ends then
        return "confirm"
    end
    self.confirm = { index = index, ends = now + CONFIRM_SECONDS }
    return "selected"
end

function Altar:confirm_offer(index, position, now, actor)
    if not self.confirm or self.confirm.index ~= index or now >= self.confirm.ends or self:slot_at(position) ~= index then
        self:cancel_offer()
        return "out_of_range"
    end
    self:cancel_offer()
    local item = registry.altar_slots[index].item_id
    if not PlayerState.remove_item(self.state, item, 1) then
        return "missing"
    end

    self.state.altar_slots_state[item] = true
    self.port.changed("offered", index)
    if self:all_offered() and not self.state.mount_unlocked then
        self:begin_show(now, actor)
        return "last_offering"
    end
    return "offered"
end

function Altar:begin_show(now, actor)
    if self.show or self.state.mount_unlocked or not self:all_offered() then
        return false
    end
    self.show = { started = now, camera_until = now + RULES.camera_seconds, ends_at = now + RULES.spectacle_seconds }
    local ok, release = pcall(self.port.begin_review, actor, now)
    if ok and type(release) == "function" then
        self.release = release
        self.show.review = true
    end
    return true
end

function Altar:RestorePlayerControl()
    if self.release then
        local ok, restored = pcall(self.release)
        if ok and restored ~= false then
            self.release = nil
        end
    end
    return self.release == nil
end

function Altar:skip_review()
    if self.show then
        self.show.review = false
    end
    self:RestorePlayerControl()
end

function Altar:finish_show()
    self:skip_review()
    self.show = nil
    if self.state.mount_unlocked or not self:all_offered() then
        return false
    end
    self.state.mount_unlocked = true
    self.state.inventory_map[MOUNT_ID] = 1
    self.port.changed("unlocked")
    return true
end

function Altar:set_state(state)
    self:skip_review()
    self:cancel_offer()
    self.show, self.state, self.mounted = nil, state, false
end

function Altar:update(now, actor, position, can_begin, interrupted)
    if self.confirm and (now >= self.confirm.ends or self:slot_at(position) ~= self.confirm.index) then
        self:cancel_offer()
    end
    if not self.show and can_begin and position and
        distance_squared(position, registry.anchors.altar.position) <= ALTAR_RADIUS ^ 2 then
        self:begin_show(now, actor)
    end
    local show = self.show
    if show and (interrupted or now >= show.camera_until) then
        self:skip_review()
    end
    if show and now >= show.ends_at then
        self:finish_show()
    elseif not show or not show.review then
        self:RestorePlayerControl()
    end
end

function Altar:toggle_mount(can_use)
    if not can_use or not self.state.mount_unlocked or (self.show and self.show.review) then
        return nil
    end
    self.mounted = not self.mounted
    return self.mounted
end

function Altar.mount_speed(base_speed)
    return base_speed * MOUNT.move_speed_multiplier
end

function Altar.boost_jump(upward_speed, rise)
    -- Account for height already gained between the native jump event and the next physics sample.
    local boost = MOUNT.jump_height_multiplier
    return math.sqrt(boost * upward_speed ^ 2 + 2 * NOMINAL_FALL_ACCEL * math.max(0, rise) * (boost - 1))
end

function Altar.glide_speed(vertical_speed, previous, elapsed)
    if vertical_speed > 0 then
        return vertical_speed, nil
    end
    local vertical_limit = math.max(GLIDE_LIMIT, (previous or vertical_speed) - GLIDE_ACCEL * elapsed)
    return math.max(vertical_speed, vertical_limit), vertical_limit
end

function Altar.motion_intensity(velocity, grounded)
    local speed = math.sqrt(velocity.x * velocity.x + velocity.z * velocity.z +
        (grounded and 0 or velocity.y * velocity.y))
    if speed <= 0.13 then
        return 0
    end
    return math.min(1, speed / 4.8)
end

local Room = require("modules.wish_room")
local Social = {}

function Social.reserve(state, player, variant, wish, now, nonce, room_id, count)
    local id = Room.lantern_ids[variant]
    if type(state) ~= "table" or state.pending_wish or not id or type(room_id) ~= "string" or #room_id == 0 then
        return nil
    end
    local request = { player = player, variant = variant, wish = wish, issued = now, nonce = nonce,
        room = room_id, at_count = count, item_id = id }
    if not Room.request_valid(request, now) then return nil end
    if not PlayerState.remove_item(state, id, 1) then return nil end
    state.pending_wish = request
    return request
end

function Social.acknowledge(state, room, room_id)
    local request = state.pending_wish
    if not request or request.room ~= room_id or not Room.received(room, request) then return false end
    state.pending_wish = nil
    state.lanterns_launched_count = math.min(9007199254740991, state.lanterns_launched_count + 1)
    return true
end

function Social.expire(state, room, room_id, now, unsent)
    local request = state.pending_wish
    if not request or now <= request.issued + Room.request_seconds + 3 then return nil end
    local complete_history = request.room == room_id and room.count >= request.at_count
        and room.count - request.at_count <= Room.pool_size
    if not unsent and not complete_history then
        state.pending_wish = nil
        return "unverified"
    end
    state.pending_wish = nil
    if PlayerState.add_item(state, request.item_id, 1) ~= 1 then
        state.pending_wish = request
        return "unverified"
    end
    return "refunded"
end

Altar.Social = Social
return Altar
