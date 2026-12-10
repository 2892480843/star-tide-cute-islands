local Vertical = {
    islands = { "main", "carnival", "east", "south", "pet_farm", "west", "north" },
    dock_approach_seconds = 2.4,
    dock_hold_seconds = 10,
    boarding_radius = 4.3,
    mushroom_radius = 2.1,
    mushroom_jump_seconds = 1.22,
    clearance = .22,
}

local function clamp(t)
    return math.max(0, math.min(1, t))
end

local function smooth(t)
    t = clamp(t)
    return t*t*(3 - 2*t)
end

local function mix(a, b, t)
    return a + (b - a)*t
end

local function distance(a, b)
    return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
end

local function tangent(a, b)
    local speed = 15 / math.max(.01, distance(a, b))
    return { x = (b.x - a.x)*speed, z = (b.z - a.z)*speed }
end

function Vertical.route(waypoints, decks)
    assert(#waypoints == #Vertical.islands, "sky route needs all seven island waypoints")
    local route = { legs = {}, docks = {}, seconds = 0 }
    local velocities = {}
    for i, island in ipairs(Vertical.islands) do
        local before, after = waypoints[(i-2) % #waypoints + 1], waypoints[i % #waypoints + 1]
        velocities[i] = decks[island] and { x = 0, z = 0 } or tangent(before, after)
    end
    for i, island in ipairs(Vertical.islands) do
        local next_i = i % #Vertical.islands + 1
        local a, b = waypoints[i], waypoints[next_i]
        local deck = decks[island]
        if deck then
            local first = route.seconds + Vertical.dock_approach_seconds
            local last = first + Vertical.dock_hold_seconds
            route.docks[island] = { opens = first, closes = last }
            local finish = last + Vertical.dock_approach_seconds
            route.legs[#route.legs + 1] = {
                island = island, a = a, low_y = deck.y + 1.05, start = route.seconds,
                opens = first, closes = last, finish = finish,
            }
            route.seconds = finish
        end
        local span = math.max(1, distance(a, b) / 15)
        route.legs[#route.legs + 1] = {
            a = a, b = b, da = velocities[i], db = velocities[next_i], span = span,
            island = Vertical.islands[next_i], start = route.seconds, finish = route.seconds + span,
        }
        route.seconds = route.seconds + span
    end
    return route
end

local function hermite(a, b, va, vb, t, span)
    local t2, t3 = t*t, t*t*t
    return (2*t3 - 3*t2 + 1)*a + (-2*t3 + 3*t2)*b
        + (t3 - 2*t2 + t)*span*va + (t3 - t2)*span*vb
end

function Vertical.balloon_pose(route, seconds)
    local phase = seconds % route.seconds
    for _, leg in ipairs(route.legs) do
        if phase < leg.finish then
            if not leg.b then
                local docked = phase >= leg.opens and phase < leg.closes
                local down = phase < leg.opens and smooth((phase-leg.start) / Vertical.dock_approach_seconds)
                    or smooth((leg.finish-phase) / Vertical.dock_approach_seconds)
                return leg.a.x, mix(leg.a.y, leg.low_y, down), leg.a.z, docked and leg.island or nil, leg.island
            end
            local t = (phase - leg.start) / leg.span
            local a, b, da, db = leg.a, leg.b, leg.da, leg.db
            return hermite(a.x, b.x, da.x, db.x, t, leg.span), mix(a.y, b.y, smooth(t)),
                hermite(a.z, b.z, da.z, db.z, t, leg.span), nil, leg.island
        end
    end
end

function Vertical.dock_wait(route, island, seconds)
    local window = route.docks[island]
    if not window then return end
    local phase = seconds % route.seconds
    if phase >= window.opens and phase < window.closes then return 0 end
    return (window.opens - phase) % route.seconds
end

function Vertical.landing_site(start, sites)
    local closest, best
    for _, site in ipairs(sites) do
        local d = (start.x - site.point.x)^2 + (start.z - site.point.z)^2
        if not best or d < best then closest, best = site, d end
    end
    return closest and start.y - closest.point.y >= 2.5 and closest or nil
end

function Vertical.parachute(start, landing)
    local dx, dz = landing.x - start.x, landing.z - start.z
    local length = math.sqrt(dx*dx + dz*dz)
    local height = start.y - landing.y
    return {
        start = start, landing = landing, side_x = length > .01 and dz/length or 1,
        side_z = length > .01 and -dx/length or 0,
        seconds = math.max(4.1, length/14, height/4.6),
        steering_range = math.min(10, height * .22),
    }
end

function Vertical.parachute_pose(glide, elapsed, steering)
    local t = clamp(elapsed / glide.seconds)
    local horizontal = smooth(t / .79)
    local sink = smooth(t)
    local sway = math.min(1, math.max(-1, steering)) * glide.steering_range * math.sin(math.pi*t)^2
    local start, landing = glide.start, glide.landing
    return mix(start.x, landing.x, horizontal) + sway*glide.side_x,
        mix(start.y, landing.y, sink), mix(start.z, landing.z, horizontal) + sway*glide.side_z, t >= 1
end

function Vertical.mushroom_pose(start, landing, elapsed, ground_launch)
    local t = clamp(elapsed / Vertical.mushroom_jump_seconds)
    -- A ground launch rises beside the cap before crossing over it.
    local lift = ground_launch and .26 or 0
    local horizontal = smooth((t - lift) / (1 - lift))
    return mix(start.x, landing.x, horizontal), mix(start.y, landing.y, t) + 12*t*(1-t),
        mix(start.z, landing.z, horizontal), t >= 1
end

return Vertical
