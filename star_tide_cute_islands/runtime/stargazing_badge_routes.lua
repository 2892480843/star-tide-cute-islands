local Registry = require("config.world_registry")

local Routes = {}
Routes.__index = Routes

local race = Registry.race
local outer_x, outer_z = race.radius_x, race.radius_z
local inner_x, inner_z = outer_x - race.track_width, outer_z - race.track_width
local gate_radius_squared = (race.track_width * .60) ^ 2
local gate_height = .65
local jump_height = 2.75
local parkour_badge, race_badge = "badge_parkour_wing", "badge_race_trophy"

local function find_track(anchors)
    if not anchors then return nil end
    local gates = {}
    for i, name in ipairs(race.checkpoints) do
        local anchor = anchors:Find(name)
        if not anchor then return nil end
        gates[i] = anchor.position
    end
    local east, west = gates[2], gates[4]
    local dx, dz = east.x - west.x, east.z - west.z
    local length = math.sqrt(dx * dx + dz * dz)
    if length == 0 then return nil end
    return {
        gates = gates, y = gates[1].y, x = (east.x + west.x) / 2, z = (east.z + west.z) / 2,
        axis_x = dx / length, axis_z = dz / length,
    }
end

function Routes.new(anchors, get_course_snapshot, grant_badge, notify)
    return setmetatable({
        track = find_track(anchors), get_course_snapshot = get_course_snapshot,
        grant_badge = grant_badge, notify = notify, course_at = 0, start_ready = true,
    }, Routes)
end

local function near_gate(position, gate)
    if math.abs(position.y - gate.y) > gate_height then return false end
    local dx, dz = position.x - gate.x, position.z - gate.z
    return dx * dx + dz * dz <= gate_radius_squared
end

local function track_point(track, position)
    local height = position.y - track.y
    if height < -gate_height or height > jump_height then return nil end
    local dx, dz = position.x - track.x, position.z - track.z
    local x = dx * track.axis_x + dz * track.axis_z
    local z = dz * track.axis_x - dx * track.axis_z
    if (x / outer_x) ^ 2 + (z / outer_z) ^ 2 > 1 then return nil end
    return x / inner_x, z / inner_z
end

local function stays_on_ring(lap, x, z)
    local dx, dz = x - lap.x, z - lap.z
    local length_squared = dx * dx + dz * dz
    if length_squared == 0 then return true end
    -- Calculate the closest point on this movement segment to the inner ellipse.
    local t = math.max(0, math.min(1, -(lap.x * dx + lap.z * dz) / length_squared))
    return (lap.x + t * dx) ^ 2 + (lap.z + t * dz) ^ 2 >= 1
end

local function checkpoint(gates, position, actor)
    for i, gate in ipairs(gates) do
        if near_gate(position, gate) and actor:IsGrounded() then return i end
    end
end

function Routes:busy()
    return self.lap ~= nil or self.parkour_active == true
end

function Routes:reset()
    self.lap, self.parkour_active, self.course_at = nil, false, 0
end

local function settled(accepted, reason)
    return accepted == true or accepted == "owned" or reason == "owned"
end

function Routes:update_parkour(now)
    if now < self.course_at then return end
    self.course_at = now + .12
    local course = self.get_course_snapshot()
    self.parkour_active = course and course.active == true or false
    local finish = course and course.finished == true and course.serial
    if finish and finish ~= self.parkour_settled and settled(self.grant_badge(parkour_badge, now)) then
        self.parkour_settled = finish
    end
end

function Routes:update_race(actor, now)
    local track = self.track
    if not track then return end
    local position, gates = actor.position, track.gates
    local lap = self.lap
    if not lap then
        if not near_gate(position, gates[1]) then
            self.start_ready = true
        elseif self.start_ready and actor:IsGrounded() then
            local x, z = track_point(track, position)
            if x and x * x + z * z >= 1 then
                self.start_ready = false
                self.lap = { start = now, last_gate = 1, x = x, z = z }
                self.notify("星轨竞速开始 · 沿环道往东出发", now)
            end
        end
        return
    end

    local x, z = track_point(track, position)
    if not x or not stays_on_ring(lap, x, z) then
        self.lap = nil
        self.notify("已离开星轨，请返回起点", now)
        return
    end
    lap.x, lap.z = x, z
    local gate = checkpoint(gates, position, actor)
    if not gate or gate == lap.last_gate then return end
    if gate ~= lap.last_gate % #gates + 1 then
        self.lap = nil
        self.notify("检查点顺序有误，请返回起点", now)
    elseif gate == 1 then
        self.lap = nil
        self.race_finish = { ms = math.max(1, math.floor((now - lap.start) * 1000 + .5)), retry = now }
    else
        lap.last_gate = gate
        self.notify(("星轨检查点 %d/%d"):format(gate - 1, #gates - 1), now)
    end
end

function Routes:update(actor, allowed, now)
    if actor ~= self.actor then
        self:reset()
        self.actor, self.start_ready, self.race_finish = actor, true, nil
    end
    if not actor or not allowed then return self:reset() end
    self:update_parkour(now)
    self:update_race(actor, now)
    local finish = self.race_finish
    if finish and now >= finish.retry then
        finish.retry = now + .50
        local accepted, reason = self.grant_badge(race_badge, now, finish.ms)
        if settled(accepted, reason) then
            self.race_finish = nil
            if accepted ~= true then self.notify(("星轨竞速完成 · %.2f 秒"):format(finish.ms / 1000), now) end
        end
    end
end

return Routes
