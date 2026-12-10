package.path = "./?.lua;" .. package.path

local Vertical = require("modules.vertical_sky_and_cave")
local Registry = require("config.world_registry")

local function p(x, y, z) return { x = x, y = y, z = z } end
local function distance(a, b) return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2) end
local function difference(a, b) return p(a.x-b.x, a.y-b.y, a.z-b.z) end
local function pose(route, at)
    local x, y, z, dock = Vertical.balloon_pose(route, at)
    return p(x, y, z), dock
end

-- The saved E2 waypoints, including the two high approach points above the decks.
local waypoints = { p(44, 9, -14), p(135, 58, -142), p(144, 58, 6), p(-6, 44, 156),
    p(-136, 49, 142), p(-146, 49, 5), p(-21, 40.5, -175) }
local decks = { main = p(44, 3.2, -14), north = p(-21, 35.2, -175) }
local route = Vertical.route(waypoints, decks)
local sites = {}
for _, id in ipairs(Vertical.islands) do
    local row = Registry.anchors[Registry.teleport_destinations[id]]
        or Registry.expansion.anchors[Registry.expansion.teleport_destinations[id]]
    local point = decks[id] or row.position
    sites[#sites + 1] = { id = id, point = p(point.x, point.y + Vertical.clearance, point.z) }
end

local waypoint_count = 0
for _, leg in ipairs(route.legs) do
    if leg.b then
        waypoint_count = waypoint_count + 1
        assert(distance(pose(route, leg.finish), leg.b) < .000001, "route skips an authored waypoint")
    end
    -- Compare velocity on either side of the seam, including the last-to-first join.
    local t, eps = leg.finish, .0001
    local before, on, after = pose(route, t-eps), pose(route, t), pose(route, t+eps)
    assert(distance(difference(on, before), difference(after, on)) / eps < .01, "route has a velocity jump")
end
assert(waypoint_count == 7 and #route.legs == 9, "expected seven approaches and two docking runs")

for id, window in pairs(route.docks) do
    local at, dock = pose(route, window.opens + .01)
    assert(dock == id and math.abs(at.y-decks[id].y-1.05) < .000001, "basket should pause just above its deck")
    assert(Vertical.dock_wait(route, id, window.opens-1) == 1, "arrival countdown is wrong")
    assert(Vertical.dock_wait(route, id, window.opens+.01) == 0, "docked balloon is boardable")
    assert(Vertical.dock_wait(route, id, window.closes+.01) > 0, "departing balloon remains boardable")
    assert(not Vertical.landing_site(at, sites), "would parachute toward another island from a deck")
end

local preview_spacing = route.docks.north.opens - route.docks.main.opens
local min_spacing = math.huge
for seconds = 0, route.seconds, .1 do
    local first = pose(route, seconds)
    for _, phase in ipairs({ preview_spacing, route.seconds / 2 }) do
        local second = pose(route, seconds + phase)
        min_spacing = math.min(min_spacing, distance(first, second))
    end
    local site = Vertical.landing_site(first, sites)
    if site then
        local glide = Vertical.parachute(first, site.point)
        local last_y = first.y
        for step = 0, 10 do
            local x, y, z, done = Vertical.parachute_pose(glide, (step/10)*glide.seconds, 1)
            assert(y <= last_y + .000001 and y >= site.point.y - .000001, "descent climbs or goes below ground")
            if step == 10 then
                assert(done and distance(p(x, y, z), site.point) < .000001, "steering missed the supported landing")
            end
            last_y = y
        end
    end
end
assert(min_spacing > 12, "balloon envelopes could overlap")

local glide = Vertical.parachute(p(0, 38, 0), p(0, 0, 75))
local right = Vertical.parachute_pose(glide, glide.seconds/2, 1)
local left = Vertical.parachute_pose(glide, glide.seconds/2, -1)
assert(right > 1 and left < -1, "steering is reversed or has no effect")

local points = { p(33, -16.13, 192.6), p(37, -14.184, 198), p(38, -14.184, 202), p(38.5, -16.13, 203.95) }
for i = 1, 3 do
    local a, b, seconds = points[i], points[i+1], Vertical.mushroom_jump_seconds
    local _, apex = Vertical.mushroom_pose(a, b, seconds/2)
    assert(apex > math.max(a.y, b.y) + 1.9, "mushroom has no usable lift")
    local x, y, z, done = Vertical.mushroom_pose(a, b, seconds)
    assert(done and distance(p(x, y, z), b) < .000001, "bounce misses the next surface")
    assert(((x-36)/9.7)^2 + ((z-197)/12.2)^2 < 1, "mushroom landing is above the void")
end

local ground_start = p(33, -16.35, 191.52)
local cap_height = -14.503
local x, y, z = Vertical.mushroom_pose(ground_start, points[2], Vertical.mushroom_jump_seconds * .245, true)
assert(x == ground_start.x and z == ground_start.z, "ground launch crosses the cap before rising above it")
assert(y > cap_height + .15, "ground launch needs clearance above the mushroom")
x, _, z = Vertical.mushroom_pose(ground_start, points[2], Vertical.mushroom_jump_seconds * .5, true)
assert(x > ground_start.x and z > ground_start.z, "ground launch stays above its takeoff point")
x, y, z = Vertical.mushroom_pose(ground_start, points[2], Vertical.mushroom_jump_seconds, true)
assert(distance(p(x, y, z), points[2]) < .000001, "ground launch misses the next cap")

print(("E4 sky/cave paths: seven waypoints, two seamless docks, %.1fm minimum balloon spacing, guided descent and three bounces"):format(min_spacing))
