local registry = require("config.world_registry")
local PlayerState = require("core.player_state")

local Guide = {}
Guide.__index = Guide

local PICKUP_RADIUS = 2.5
local ARRIVAL_RADIUS = 4
local HUD_DELAY_SECONDS = 2
local GUIDE_COOLDOWN_SECONDS = 2
local FLOOR_OFFSET = 0.08

local function distance_squared(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return x * x + y * y + z * z
end

local function floor_y(surface, z)
    local pos = surface.position
    if surface.end_y == nil then
        return pos.y
    end
    return pos.y + (surface.end_y - pos.y) * (z - pos.z) / surface.depth
end

local function bounds(surface)
    local pos = surface.position
    local z = surface.end_y and pos.z or pos.z - surface.depth / 2
    return pos.x - surface.width / 2, pos.x + surface.width / 2, z, z + surface.depth
end

-- Link adjoining pieces from the same floor dimensions that define the whitebox.
-- Elevated floors and intentional gaps cannot become a walkable shortcut.
local function portal_between(a, b)
    local ax1, ax2, az1, az2 = bounds(a)
    local bx1, bx2, bz1, bz2 = bounds(b)
    local left, right = math.max(ax1, bx1), math.min(ax2, bx2)
    local near, far = math.max(az1, bz1), math.min(az2, bz2)
    if left > right or near > far then
        return nil
    end
    local low = floor_y(a, near) - floor_y(b, near)
    local high = floor_y(a, far) - floor_y(b, far)
    local z
    if low == 0 and high == 0 then
        z = (near + far) / 2
    elseif low * high <= 0 and low ~= high then
        z = near + (far - near) * low / (low - high)
    end
    if z then
        return { x = (left + right) / 2, y = floor_y(a, z) + FLOOR_OFFSET, z = z }
    end
end

local links = {}
for i, a in ipairs(registry.surfaces) do
    links[a.id] = links[a.id] or {}
    for j = i + 1, #registry.surfaces do
        local b = registry.surfaces[j]
        local portal = portal_between(a, b)
        if portal then
            links[b.id] = links[b.id] or {}
            links[a.id][#links[a.id] + 1] = { to = b.id, point = portal }
            links[b.id][#links[b.id] + 1] = { to = a.id, point = portal }
        end
    end
end

local function surface_at(position)
    local nearest, height_error = nil, 1.5
    for _, surface in ipairs(registry.surfaces) do
        local left, right, near, far = bounds(surface)
        if position.x >= left and position.x <= right and position.z >= near and position.z <= far then
            local error_y = math.abs(position.y - floor_y(surface, position.z))
            if error_y < height_error then
                nearest, height_error = surface, error_y
            end
        end
    end
    return nearest
end

local function route(position, goal)
    local source = surface_at(position)
    if not source then
        return nil
    end
    local queue, came_from = { source.id }, { [source.id] = false }
    local index = 1
    while index <= #queue and came_from[goal.surface_id] == nil do
        local id = queue[index]
        index = index + 1
        for _, link in ipairs(links[id]) do
            if came_from[link.to] == nil then
                came_from[link.to] = { from = id, point = link.point }
                queue[#queue + 1] = link.to
            end
        end
    end
    if came_from[goal.surface_id] == nil then
        return nil
    end

    local reversed = {}
    local step = came_from[goal.surface_id]
    while step do
        reversed[#reversed + 1] = step.point
        step = came_from[step.from]
    end
    local points = { { x = position.x, y = floor_y(source, position.z) + FLOOR_OFFSET, z = position.z } }
    for i = #reversed, 1, -1 do
        points[#points + 1] = reversed[i]
    end
    local destination = goal.position
    points[#points + 1] = { x = destination.x, y = destination.y + FLOOR_OFFSET, z = destination.z }
    return points
end

function Guide.new(state, joined_at)
    return setmetatable({
        state = state,
        hud_at = joined_at + HUD_DELAY_SECONDS,
        available_at = {},
        must_leave = {},
        next_guide_at = 0,
    }, Guide)
end

function Guide:quest()
    local quest = registry.quests[self.state.quest_step]
    return quest, quest and self.state.quest_progress[quest.id] or 0
end

function Guide:record(event, amount)
    local quest, previous = self:quest()
    if quest == nil or quest.event ~= event or type(amount) ~= "number"
        or amount ~= amount or amount <= 0 then
        return false
    end
    local progress = math.min(quest.target, previous + amount)
    self.state.quest_progress[quest.id] = progress
    if progress == quest.target then
        self.state.quest_step = self.state.quest_step + 1
    end
    return true
end

function Guide:collect(now, position, can_pick_up, starsand_multiplier)
    local picked, respawned, amounts = {}, {}, {}
    for _, point in ipairs(registry.collect_points) do
        local id = point.id
        local in_range = position and distance_squared(position, point.position) <= PICKUP_RADIUS ^ 2
        if not in_range then
            self.must_leave[id] = nil
        end
        if self.available_at[id] and now >= self.available_at[id] then
            self.available_at[id] = nil
            respawned[#respawned + 1] = point
        end
        if can_pick_up and in_range and not self.available_at[id] and not self.must_leave[id] then
            local base = point.item_id == "mat_starsand" and starsand_multiplier == 2 and 2 or 1
            local added = PlayerState.add_item(self.state, point.item_id, base)
            if added > 0 then
                self.available_at[id] = now + registry.gameplay.collect_cooldown_seconds
                self.must_leave[id] = true
                picked[#picked + 1] = point
                amounts[id] = added
                if point.item_id == "mat_starsand" then
                    self:record("starsand_collected", added)
                end
            end
        end
    end
    return picked, respawned, amounts
end

function Guide:target(position)
    local quest = self:quest()
    if not quest then
        return nil
    end
    if quest.id == "q1" then
        local nearest, best_distance
        for _, point in ipairs(registry.collect_points) do
            if point.zone == "zone_02" and not self.available_at[point.id] then
                local distance = distance_squared(position, point.position)
                if best_distance == nil or distance < best_distance then
                    nearest, best_distance = point, distance
                end
            end
        end
        if nearest then
            return nearest
        end
    end
    return registry.anchors[quest.anchor_id]
end

function Guide:start_path(now, position)
    if now < self.next_guide_at then
        return "cooldown"
    end
    local target = position and self:target(position)
    if not target then
        return "no_target"
    end
    self.next_guide_at = now + GUIDE_COOLDOWN_SECONDS
    if distance_squared(position, target.position) <= ARRIVAL_RADIUS ^ 2 then
        self:clear_path()
        return "nearby"
    end
    local points = route(position, target)
    if not points then
        self:clear_path()
        return "no_walkway"
    end
    self.guide_until = now + registry.gameplay.guide_seconds
    self.guide_step = self.state.quest_step
    self.guide_target = target
    self.guide_origin, self.guide_route = points[1], points
    return "started", points
end

function Guide:path(now, position)
    if not self.guide_until or now >= self.guide_until or not position then
        self:clear_path()
        return nil
    end
    if self.guide_step ~= self.state.quest_step then
        self.guide_target = self:target(position)
        self.guide_step = self.state.quest_step
        self.guide_origin, self.guide_route = nil, nil
    end
    local target = self.guide_target
    if not target or distance_squared(position, target.position) <= ARRIVAL_RADIUS ^ 2 then
        self:clear_path()
        return nil
    end
    if self.guide_origin and distance_squared(position, self.guide_origin) <= 0.14 ^ 2 then
        return self.guide_route
    end
    self.guide_origin = { x = position.x, y = position.y, z = position.z }
    self.guide_route = route(position, target)
    return self.guide_route
end

function Guide:clear_path()
    self.guide_until = nil
    self.guide_target = nil
    self.guide_origin, self.guide_route = nil, nil
end

return Guide
