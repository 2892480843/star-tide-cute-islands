local atlas = require("runtime.glyphs")
local Atlas = require("runtime.glyph_atlas")
local Assets = require("runtime.altar_assets")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local Lettering = {}
Lettering.__index = Lettering
local Label = {}
Label.__index = Label

local function array(kind, values)
    local result = CS.System.Array.CreateInstance(typeof(kind), #values)
    for i, value in ipairs(values) do result[i - 1] = value end
    return result
end

local function quad(page, index, x, y, scale)
    local w, h = page.cell_w * scale, page.cell_h * scale
    local u0, du = (index % page.columns) * page.cell_w / page.width, page.cell_w / page.width
    local vt, dv = 1 - math.floor(index / page.columns) * page.cell_h / page.height, page.cell_h / page.height
    return { U.Vector3(x, y - h, 0), U.Vector3(x, y, 0), U.Vector3(x + w, y, 0), U.Vector3(x + w, y - h, 0) },
        { U.Vector2(u0, vt - dv), U.Vector2(u0, vt), U.Vector2(u0 + du, vt), U.Vector2(u0 + du, vt - dv) }
end

function Lettering.new(texture)
    local shader = assert(U.Shader.Find("Sprites/Default"))
    local self = setmetatable({ shader = shader, materials = {} }, Lettering)
    self:material(atlas, texture)
    return self
end

function Lettering:material(page, texture)
    local material = Lifetime.keep(U.Material(self.shader))
    material.mainTexture, material.color = texture, U.Color(1, 0.92, 0.69, 1)
    self.materials[page] = material
end

function Lettering:glyph(code)
    local fixed = atlas.glyphs[code]
    if fixed then return atlas, fixed[1], fixed[2] / atlas.em end
    if code >= 0x4E00 and code <= 0x9FFF then
        if not self.names then
            local names = require("runtime.wish_name_glyphs")
            local index, glyphs = 0, {}
            for _, value in utf8.codes(names.characters) do
                glyphs[value], index = index, index + 1
            end
            names.glyphs = glyphs
            self:material(names, Atlas.texture(names, "star_tide_name_glyph_atlas"))
            self.names = names
        end
        local index = self.names.glyphs[code]
        if index then return self.names, index, 1 end
    end
    local missing = atlas.glyphs[63]
    return atlas, missing[1], missing[2] / atlas.em
end

function Label:update(value)
    local owner, size = self.owner, self.size
    local batches = {}
    local y = 0
    for line in (value .. "\n"):gmatch("([^\n]*)\n") do
        local width, glyphs = 0, {}
        for _, code in utf8.codes(line) do
            local page, index, advance = owner:glyph(code)
            glyphs[#glyphs + 1] = { page, index, advance }
            width = width + advance * size
        end
        local x = -width / 2
        for _, glyph in ipairs(glyphs) do
            local page, index, advance = table.unpack(glyph)
            local batch = batches[page]
            if not batch then
                batch = { vertices = {}, uv = {}, indices = {} }
                batches[page] = batch
            end
            local scale = size / page.em
            local verts, uv = quad(page, index, x - page.pad_x * scale, y, scale)
            local start = #batch.vertices
            for i = 1, 4 do
                batch.vertices[start + i], batch.uv[start + i] = verts[i], uv[i]
            end
            for _, offset in ipairs({ 0, 1, 2, 0, 2, 3 }) do
                batch.indices[#batch.indices + 1] = start + offset
            end
            x = x + advance * size
        end
        y = y - size * 1.27
    end
    for page, batch in pairs(batches) do
        local entry = self.meshes[page]
        if not entry then
            local object = Assets.group(self.object, "billboard_text")
            local mesh = Lifetime.keep(U.Mesh())
            object:AddComponent(typeof(U.MeshFilter)).sharedMesh = mesh
            object:AddComponent(typeof(U.MeshRenderer)).sharedMaterial = owner.materials[page]
            entry = { object = object, mesh = mesh }
            self.meshes[page] = entry
        end
        local mesh = entry.mesh
        mesh:Clear()
        mesh.vertices = array(U.Vector3, batch.vertices)
        mesh.uv = array(U.Vector2, batch.uv)
        mesh.triangles = array(CS.System.Int32, batch.indices)
        mesh:RecalculateBounds()
    end
    for page, entry in pairs(self.meshes) do entry.object:SetActive(batches[page] ~= nil) end
end

function Lettering:new_label(parent, name, size, value)
    local object = Assets.group(parent, name)
    local label = setmetatable({ owner = self, size = size, object = object, meshes = {} }, Label)
    if value then label:update(value) end
    return object, label
end

return Lettering
