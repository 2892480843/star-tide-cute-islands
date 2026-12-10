local Assets = require("runtime.altar_assets")
local U = CS.UnityEngine
local Lanterns = {}
Lanterns.__index = Lanterns
local V = U.Vector3

local profiles = {
    { { 0, -.44 }, { .20, -.43 }, { .35, -.38 }, { .47, -.23 }, { .51, -.05 },
        { .49, .14 }, { .43, .30 }, { .32, .43 }, { .19, .48 }, { 0, .49 } },
    { { 0, -.35 }, { .20, -.34 }, { .32, -.27 }, { .45, -.12 }, { .54, .07 },
        { .55, .16 }, { .51, .25 }, { .37, .34 }, { .19, .39 }, { 0, .39 } },
    { { 0, -.33 }, { .22, -.32 }, { .36, -.24 }, { .44, -.09 }, { .45, .06 },
        { .39, .21 }, { .31, .30 }, { .19, .35 }, { 0, .36 } },
    { { 0, -.51 }, { .22, -.50 }, { .35, -.45 }, { .37, -.37 }, { .32, -.31 },
        { .33, -.16 }, { .36, .06 }, { .39, .17 }, { .45, .23 }, { .43, .29 },
        { .31, .37 }, { .24, .46 }, { .13, .53 }, { 0, .54 } },
}
local COLORS = { "linen", "teal", "frost", "amber" }

local function surface(points, triangles, profile, segments, style)
    local first = #points
    for j, pair in ipairs(profile) do
        local r, y = pair[1], pair[2]
        for i = 0, segments - 1 do
            local a = 2 * math.pi * i / segments
            local wave = style == 2 and (1 + 0.105 * math.cos(a * 6)) or 1
            local stretch = style == 3 and 1.45 or 1
            points[#points + 1] = V(math.cos(a) * r * wave * stretch, y,
                math.sin(a) * r * wave / stretch)
            if j < #profile then
                local index, next_index = first + (j - 1) * segments + i,
                    first + (j - 1) * segments + (i + 1) % segments
                for _, id in ipairs({ index, index + segments, next_index,
                    next_index, index + segments, next_index + segments }) do
                    triangles[#triangles + 1] = id
                end
            end
        end
    end
end

local function fish_tail(points, triangles)
    local points_per_fin = 16
    for _, sign in ipairs({ -1, 1 }) do
        local offset = #points
        local tilt = sign * .48
        for row = 0, 6 do
            local u = math.pi * row / 6
            for i = 0, points_per_fin - 1 do
                local angle = 2 * math.pi * i / points_per_fin
                local x, y = .287 * math.cos(u), .112 * math.sin(u) * math.sin(angle)
                points[#points + 1] = V(.665 + x * math.cos(tilt) - y * math.sin(tilt),
                    .02 + sign * .13 + x * math.sin(tilt) + y * math.cos(tilt),
                    .12 * math.sin(u) * math.cos(angle))
                if row < 6 then
                    local a = offset + row * points_per_fin + i
                    local b = offset + row * points_per_fin + (i + 1) % points_per_fin
                    for _, id in ipairs({ a, b, a + points_per_fin, b, b + points_per_fin, a + points_per_fin }) do
                        triangles[#triangles + 1] = id
                    end
                end
            end
        end
    end
end

local function mesh(assets, parent, name, color, profile, segments, style, bands)
    local points, indices = {}, {}
    surface(points, indices, profile, segments, style)
    if bands then
        for _, band in ipairs(bands) do
            local r, y = band[1], band[2]
            surface(points, indices, { { r - 0.025, y - 0.028 }, { r, y - 0.015 }, { r, y + 0.016 },
                { r - 0.025, y + 0.028 } }, segments, style)
        end
    elseif style == 3 then
        fish_tail(points, indices)
    end
    return assets:custom_mesh(parent, name, points, indices, color)
end

function Lanterns.new(parent, assets)
    local self = setmetatable({ assets = assets, shapes = {} }, Lanterns)
    local prototypes = Assets.group(parent, "wish_lantern_shapes")
    for i, profile in ipairs(profiles) do
        local name = "wish_lantern_variant_" .. i
        local model = i == 1 and assets:clone_prop(prototypes, "lnt_classic_warm", name)
        if not model then
            model = Assets.group(prototypes, name)
            local segments = i == 1 and 20 or (i == 4 and 16 or 24)
            mesh(assets, model, "glowing_paper", COLORS[i], profile, segments, i)
            local rim = i == 3 and 0.32 or 0.30
            local trim = { { 0.03, profile[1][2] - 0.17 }, { 0.038, profile[1][2] - 0.04 },
                { 0.11, profile[1][2] - 0.025 }, { 0, profile[1][2] } }
            mesh(assets, model, "bronze_trim", "frost", trim, segments, i,
                { { rim, profile[1][2] + 0.032 }, { rim, profile[#profile][2] - 0.035 } })
        end
        self.shapes[i] = model
    end
    prototypes:SetActive(false)
    return self
end

function Lanterns:create(parent)
    local prototype = self.shapes[1]
    local result = { root = U.Object.Instantiate(prototype, parent.transform, false) }
    for _, key in ipairs({ "glowing_paper", "bronze_trim" }) do
        local object = result.root.transform:Find(key)
        result[key] = { filter = object:GetComponent(typeof(U.MeshFilter)),
            renderer = object:GetComponent(typeof(U.Renderer)) }
    end
    return result
end

function Lanterns:set(model, variant)
    local source = self.shapes[variant].transform
    for _, key in ipairs({ "glowing_paper", "bronze_trim" }) do
        local donor = source:Find(key)
        model[key].filter.sharedMesh = donor:GetComponent(typeof(U.MeshFilter)).sharedMesh
        model[key].renderer.sharedMaterial = donor:GetComponent(typeof(U.Renderer)).sharedMaterial
        model[key].filter.transform.localRotation = donor.localRotation
    end
end

return Lanterns
