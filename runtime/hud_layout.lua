local rules = require("config.world_registry").gameplay.hud
local Layout = {}
local margin = 5

function Layout.shortcut_width(w, h, hit, desired)
    if w * h <= 330000 then return math.min(desired, hit) end
    return desired
end

function Layout.bar_width(w, h, hit)
    local mount = Layout.shortcut_width(w, h, hit, math.max(96, hit * 1.42))
    local clean = Layout.shortcut_width(w, h, hit, hit * 1.94)
    return w * h * 0.117 / hit - mount - clean
end

function Layout.lane(w, safe)
    local corner = rules.corner_width_percent / 100
    return math.max(safe.xMin + margin, w * corner + margin),
        math.min(safe.xMax - margin, w * (1 - corner) - margin)
end

function Layout.shortcut(w, h, safe, x, y, width, height, side, second_row)
    local left, right = Layout.lane(w, safe)
    local top, bottom = h - safe.yMax, h - safe.yMin
    local corner_top = h * (1 - rules.corner_height_percent / 100)
    if x and x >= safe.xMin and x + width <= safe.xMax and y >= top and y + height <= bottom
        and (y + height <= corner_top or (x >= left and x + width <= right)) then
        return x, y, width
    end
    local center = (left + right) / 2
    width = math.min(width, (right - left) / 2 - margin)
    y = math.max(top, math.min(bottom - height, second_row))
    return side == "left" and center - margin - width or center + margin, y, width
end

return Layout
