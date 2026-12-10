local Carnival = { ride_seconds = 35, board_seconds = 1, car_count = 4, lease_seconds = 3, car_radius = 1.32, arena_radius = 8.5 }
Carnival.notes = { 0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23 }

local function blend(a, b, t)
    return { x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t, z = a.z + (b.z - a.z) * t }
end

local function distance(a, b)
    return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2)
end

local function curve(a, b, c, d)
    local t1 = math.max(.0001, math.sqrt(distance(a, b)))
    local t2 = t1 + math.max(.0001, math.sqrt(distance(b, c)))
    local t3 = t2 + math.max(.0001, math.sqrt(distance(c, d)))
    return function(u)
        local t = t1 + (t2 - t1) * u
        local ab, bc, cd = blend(a, b, t / t1), blend(b, c, u), blend(c, d, (t - t2) / (t3 - t2))
        local abc = blend(ab, bc, t / t2)
        local bcd = blend(bc, cd, (t - t1) / (t3 - t1))
        return blend(abc, bcd, u)
    end
end

function Carnival.course(waypoints)
    assert(#waypoints >= 4, "closed coaster spline needs four points")
    local arc = { points = { waypoints[1] }, cumulative = { 0 }, length = 0 }
    for i = 1, #waypoints do
        local count = #waypoints
        local sample = curve(waypoints[(i - 2) % count + 1], waypoints[i],
            waypoints[i % count + 1], waypoints[(i + 1) % count + 1])
        for step = 1, 16 do
            local point = sample(step / 16)
            arc.length = arc.length + distance(arc.points[#arc.points], point)
            arc.points[#arc.points + 1] = point
            arc.cumulative[#arc.cumulative + 1] = arc.length
        end
    end
    return arc
end

local function at_distance(course, meters)
    meters = meters % course.length
    local low, high = 1, #course.points
    while low + 1 < high do
        local mid = math.floor((low + high) / 2)
        if course.cumulative[mid] <= meters then low = mid else high = mid end
    end
    local start, last = course.cumulative[low], course.cumulative[high]
    return blend(course.points[low], course.points[high], (meters - start) / math.max(.0001, last - start))
end

function Carnival.ride_pose(course, elapsed)
    local u = math.max(0, math.min(1, elapsed / Carnival.ride_seconds))
    local meters = (u - .11 * math.sin(2 * math.pi * u)) * course.length
    return at_distance(course, meters), at_distance(course, meters + .55),
        course.length / Carnival.ride_seconds * (1 - .22 * math.pi * math.cos(2 * math.pi * u))
end

function Carnival.new_arena()
    local state = { cars = {}, riders = {}, run = 0, impact = 0 }
    for i, point in ipairs({ {-3.6,-4}, {3.6,-4}, {-3.6,4}, {3.6,4} }) do
        state.cars[i] = { x = point[1], z = point[2], vx = 0, vz = 0, yaw = i > 2 and 180 or 0,
            input_x = 0, input_z = 0, impact = 0 }
    end
    return state
end

function Carnival.direction(x, z)
    if type(x) ~= "number" or type(z) ~= "number" or x ~= x or z ~= z or math.abs(x) > 1 or math.abs(z) > 1 then
        return 0, 0
    end
    local length = math.max(1, math.sqrt(x*x + z*z))
    return x / length, z / length
end

local function impact(state, a, b)
    state.impact = state.impact + 1
    a.impact = state.impact
    if b then b.impact = state.impact end
end

local function boundary(state, car)
    local r = Carnival.arena_radius - Carnival.car_radius
    local d = math.sqrt(car.x^2 + car.z^2)
    if d <= r then return end
    local nx, nz = car.x / d, car.z / d
    car.x, car.z = nx * r, nz * r
    local outward = car.vx * nx + car.vz * nz
    if outward > 0 then
        car.vx, car.vz = car.vx - 1.67 * outward * nx, car.vz - 1.67 * outward * nz
        if outward > .8 then impact(state, car) end
    end
end

local function collide(state, a, b)
    local dx, dz = b.x - a.x, b.z - a.z
    local minimum = 2 * Carnival.car_radius
    local d = math.sqrt(dx*dx + dz*dz)
    if d >= minimum then return end
    local nx, nz = 1, 0
    if d > .001 then nx, nz = dx / d, dz / d end
    local push = (minimum - d) / 2
    a.x, a.z = a.x - nx * push, a.z - nz * push
    b.x, b.z = b.x + nx * push, b.z + nz * push
    local speed = (a.vx - b.vx) * nx + (a.vz - b.vz) * nz
    if speed > 0 then
        local impulse = .86 * speed
        a.vx, a.vz = a.vx - impulse * nx, a.vz - impulse * nz
        b.vx, b.vz = b.vx + impulse * nx, b.vz + impulse * nz
        if speed > .65 then impact(state, a, b) end
    end
end

function Carnival.step(state, dt, now)
    dt = math.max(0, math.min(.10, dt))
    local friction = math.exp(-dt * 2.9)
    for _, car in ipairs(state.cars) do
        if car.player and now >= car.expires then
            car.player, car.ticket, car.input_x, car.input_z = nil, nil, 0, 0
        end
        car.vx = car.vx * friction + (car.input_x or 0) * dt * 15
        car.vz = car.vz * friction + (car.input_z or 0) * dt * 15
        local speed = math.sqrt(car.vx^2 + car.vz^2)
        if speed > 5.8 then car.vx, car.vz = car.vx * 5.8 / speed, car.vz * 5.8 / speed end
        car.x, car.z = car.x + car.vx * dt, car.z + car.vz * dt
        if speed > .32 then car.yaw = math.deg(math.atan(car.vx, car.vz)) end
        boundary(state, car)
    end
    for i, a in ipairs(state.cars) do
        for j = i + 1, #state.cars do collide(state, a, state.cars[j]) end
    end
    for _, car in ipairs(state.cars) do boundary(state, car) end
    for key, rider in pairs(state.riders) do
        if now >= rider.expires then state.riders[key] = nil end
    end
    if state.run > 0 and (now >= state.run + Carnival.ride_seconds or next(state.riders) == nil) then
        state.run = 0
        state.riders = {}
    end
end

return Carnival
