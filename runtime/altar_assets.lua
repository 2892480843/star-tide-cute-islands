local U = CS.UnityEngine
local Lifetime = require("runtime.lifetime")
local Market = require("runtime.market_polish")

local Assets = {}
Assets.__index = Assets

local function at(x, y, z)
    return U.Vector3(x, y, z)
end

local function rgb(value)
    return U.Color(math.floor(value / 65536) / 255, math.floor(value / 256) % 256 / 255, value % 256 / 255, 1)
end

function Assets.group(parent, name, position)
    local object = U.GameObject(name)
    object.transform:SetParent(parent.transform, false)
    if position then
        object.transform.localPosition = position
    end
    return object
end

function Assets.new()
    local shader = assert(U.Shader.Find("Sprites/Default"), "altar shader unavailable")
    local self = setmetatable({ shader = shader }, Assets)
    local art = Market.find_art()
    self.prop_library = art and art.transform:Find("star_tide_prop_library")
    if self.prop_library and self.prop_library.gameObject.activeSelf then
        self.prop_library.gameObject:SetActive(false)
    end
    self.palette = {
        indigo = self:material(rgb(0x222B5C)),
        wood = self:material(rgb(0x7A4B33)),
        bronze = self:material(rgb(0xBD8060)),
        gold = self:material(rgb(0xFFF0A8)),
        amber = self:material(rgb(0xFFC233)),
        teal = self:material(rgb(0x38D4C6)),
        tide = self:material(rgb(0x398FA1)),
        frost = self:material(rgb(0xF5EFE6)),
        linen = self:material(rgb(0xFFDB83)),
        petal = self:material(rgb(0xF1B1CA)),
    }
    self.neutral = self:material(U.Color(1, 1, 1, 1))
    return self
end

function Assets:clone_prop(parent, id, name)
    local source = Lifetime.alive(self.prop_library) and self.prop_library:Find(id)
    if not source then return nil end
    local model = U.Object.Instantiate(source.gameObject, parent.transform, false)
    model.name = name or id
    return model
end

function Assets:material(color)
    local material = Lifetime.keep(U.Material(self.shader))
    material.color = color
    return material
end

function Assets:solid(parent, name, shape, position, scale, color)
    local object = U.GameObject.CreatePrimitive(shape)
    object.name = name
    object.transform:SetParent(parent.transform, false)
    object.transform.localPosition = position
    object.transform.localScale = scale
    local collider = object:GetComponent(typeof(U.Collider))
    if collider then
        collider.enabled = false
        U.Object.Destroy(collider)
    end
    object:GetComponent(typeof(U.Renderer)).sharedMaterial = self.palette[color]
    return object
end

function Assets:custom_mesh(parent, name, vertices, indices, color)
    local object = Assets.group(parent, name)
    local mesh = Lifetime.keep(U.Mesh())
    mesh.name = name
    local points = CS.System.Array.CreateInstance(typeof(U.Vector3), #vertices)
    local shades = CS.System.Array.CreateInstance(typeof(U.Color), #vertices)
    local bottom, top = math.huge, -math.huge
    for i, v in ipairs(vertices) do
        points[i - 1] = v
        bottom, top = math.min(bottom, v.y), math.max(top, v.y)
    end
    for i, v in ipairs(vertices) do
        local light = 0.78 + 0.22 * (v.y - bottom) / math.max(0.01, top - bottom)
        shades[i - 1] = U.Color(light, light * 0.987, math.min(1, light * 1.017), 1)
    end
    local triangles = CS.System.Array.CreateInstance(typeof(CS.System.Int32), #indices)
    for i, index in ipairs(indices) do
        triangles[i - 1] = index
    end
    mesh.vertices = points
    mesh.triangles = triangles
    mesh.colors = shades
    mesh:RecalculateNormals()
    mesh:RecalculateBounds()
    object:AddComponent(typeof(U.MeshFilter)).sharedMesh = mesh
    object:AddComponent(typeof(U.MeshRenderer)).sharedMaterial = self.palette[color]
    return object
end

function Assets:line(parent, name, width, first, last, world_space)
    local line = Assets.group(parent, name):AddComponent(typeof(U.LineRenderer))
    line.sharedMaterial = self.neutral
    line.useWorldSpace = world_space or false
    line.startWidth, line.endWidth = width, width
    line.startColor, line.endColor = first, last
    line.numCapVertices = 2
    line.numCornerVertices = 2
    return line
end

function Assets.points(line, values)
    line.positionCount = #values
    for i, v in ipairs(values) do
        line:SetPosition(i - 1, v)
    end
end

function Assets:circle(parent, name, radius, width, color)
    local line = self:line(parent, name, width, color, color)
    local vertices = {}
    for i = 0, 56 do
        local angle = i * math.pi * 2 / 56
        vertices[#vertices + 1] = at(math.cos(angle) * radius, 0, math.sin(angle) * radius)
    end
    Assets.points(line, vertices)
    return line
end

function Assets:lathe(parent, name, profile, color, sides)
    local points, indices = {}, {}
    for level, ring in ipairs(profile) do
        for i = 0, sides - 1 do
            local a = i * math.pi * 2 / sides
            points[#points + 1] = at(math.cos(a) * ring[2], ring[1], math.sin(a) * ring[2])
            if level < #profile then
                local previous, next_side = (level - 1) * sides + i, (level - 1) * sides + (i + 1) % sides
                for _, index in ipairs({ previous, next_side, previous + sides, next_side, next_side + sides, previous + sides }) do
                    indices[#indices + 1] = index
                end
            end
        end
    end
    return self:custom_mesh(parent, name, points, indices, color)
end

function Assets:lantern(parent)
    local item = Assets.group(parent, "sky_lantern_display")
    self:lathe(item, "warm_glass", {
        { .51, 0 }, { .50, .20 }, { .43, .37 }, { .31, .49 }, { .13, .56 },
        { -.03, .58 }, { -.20, .54 }, { -.37, .44 }, { -.45, .30 }, { -.48, .15 }, { -.48, 0 },
    }, "linen", 24)
    for _, side in ipairs({ -1, 1 }) do
        local y = side * .48
        self:lathe(item, "cream_rim", {
            { y + .075, 0 }, { y + .064, .22 }, { y + .030, .30 },
            { y - .03, .31 }, { y - .064, .24 }, { y - .073, 0 },
        }, "frost", 20)
    end
    self:lathe(item, "rosy_tassel", {
        { -.53, 0 }, { -.55, .066 }, { -.62, .092 }, { -.73, .14 },
        { -.80, .11 }, { -.83, .054 }, { -.83, 0 },
    }, "petal", 14)
    return item
end

local kite_half = {
    { 0, .89 }, { .15, .87 }, { .43, .66 }, { .76, .40 }, { 1.01, .18 },
    { 1.03, .10 }, { .95, .02 }, { .73, -.12 }, { .35, -.46 }, { .12, -.68 }, { 0, -.72 },
}

function Assets:kite(parent, name)
    local item = Assets.group(parent, name or "cloud_kite_display")
    local ridge, outer = .11, {}
    local bright = rgb(0xFFF0A8)
    for _, direction in ipairs({ 1, -1 }) do
        local outline = {}
        for _, p in ipairs(kite_half) do
            outline[#outline + 1] = at(direction * p[1], p[2], .018)
        end
        local points, indices = {}, {}
        for _, face in ipairs({ -1, 1 }) do
            local start = #points
            local depth = face < 0 and -.28 or .16
            for i = 0, 4 do
                local r = .025 + .975 * i / 4
                for j, p in ipairs(outline) do
                    points[#points + 1] = at(p.x * r, ridge + (p.y - ridge) * r, .018 + depth * (1 - r * r))
                    if i < 4 and j < #outline then
                        local a = start + i * #outline + j - 1
                        local b = a + #outline
                        local triangles = face * direction < 0 and { a, b, a + 1, a + 1, b, b + 1 }
                            or { a, a + 1, b, a + 1, b + 1, b }
                        for _, index in ipairs(triangles) do indices[#indices + 1] = index end
                    end
                end
            end
        end
        self:custom_mesh(item, "silk_canopy", points, indices, direction > 0 and "frost" or "teal")
        for i = 1, #outline do outer[#outer + 1] = outline[direction > 0 and i or #outline + 1 - i] end
    end
    Assets.points(self:line(item, "gold_bamboo_frame", .044, bright, bright), outer)
    Assets.points(self:line(item, "kite_spine", .037, bright, bright),
        { at(0,.89,.018), at(0,.58,-.14), at(0,.11,-.264), at(0,-.42,-.14), at(0,-.72,.018) })
    for _, sign in ipairs({ -1, 1 }) do
        Assets.points(self:line(item, "silk_ribbon", .095, rgb(0xFFC233), U.Color(0.22, 0.83, 0.78, .62)), {
            at(0,-.64,-.025), at(sign*.12,-.82,-.010), at(sign*.29,-1.02,.075),
            at(sign*.35,-1.22,-.04), at(sign*.32,-1.43,-.08), at(sign*.26,-1.61,.05),
        })
    end
    return item
end

function Assets:bell(parent)
    local item = Assets.group(parent, "celadon_bell_display")
    self:lathe(item, "celadon_shell", {
        { .54, .04 }, { .51, .21 }, { .44, .36 }, { .30, .46 }, { .10, .49 }, { -.13, .50 },
        { -.29, .55 }, { -.38, .63 }, { -.45, .60 }, { -.46, .51 }, { -.38, .44 }, { -.21, .33 },
    }, "teal", 24)
    self:circle(item, "cream_bell_lip", .60, .066, rgb(0xF5EFE6)).transform.localPosition = at(0,-.413,0)
    self:circle(item, "gold_shoulders", .418, .041, rgb(0xFFF0A8)).transform.localPosition = at(0,.366,0)
    self:lathe(item, "bell_clapper", {
        { -.39, 0 }, { -.43, .09 }, { -.48, .14 }, { -.56, .15 }, { -.64, .08 }, { -.66, 0 },
    }, "gold", 16)
    return item
end

return Assets
