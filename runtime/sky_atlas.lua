local U = CS.UnityEngine
local Lifetime = require("runtime.lifetime")
local Sky = {}
Sky.__index = Sky

local function pixels(face, palette, expected)
    local data = CS.System.Convert.FromBase64String(table.concat(face.data))
    local buffer = CS.System.Array.CreateInstance(typeof(U.Color), expected)
    local count = 0
    if data:byte(1) == 0 then
        for i = 2, #data do
            buffer[count] = palette[data:byte(i)]
            count = count + 1
        end
    else
        for i = 2, #data, 2 do
            local run, index = data:byte(i, i + 1)
            for _ = 1, run do
                buffer[count] = palette[index]
                count = count + 1
            end
        end
    end
    assert(count == expected, "cubemap face is incomplete")
    return buffer
end

function Sky.new(atlas, name)
    local texture = Lifetime.keep(U.Cubemap(atlas.size, U.TextureFormat.RGBA32, false))
    texture.name = name
    local palette = {}
    local linear = U.QualitySettings.activeColorSpace == U.ColorSpace.Linear
    for i, value in ipairs(atlas.palette) do
        local swatch = U.Color(math.floor(value / 65536) / 255,
            math.floor(value / 256) % 256 / 255, value % 256 / 255, 1)
        -- The runtime RGBA32 cubemap stores linear pixels in a linear scene.
        palette[i - 1] = linear and swatch.linear or swatch
    end
    return setmetatable({ texture = texture, palette = palette, atlas = atlas, face = 1 }, Sky)
end

function Sky:step()
    local face = self.atlas.faces[self.face]
    self.texture:SetPixels(pixels(face, self.palette, self.atlas.size^2), U.CubemapFace[face.name], 0)
    self.face = self.face + 1
    if self.face > #self.atlas.faces then
        self.texture:Apply(false, true)
        return self.texture
    end
end

return Sky
