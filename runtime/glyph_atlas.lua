local U = CS.UnityEngine
local Lifetime = require("runtime.lifetime")
local Atlas = {}

function Atlas.texture(data, name)
    local encoded = CS.System.Convert.FromBase64String(table.concat(data.data))
    local runs, i = {}, 1
    while i <= #encoded do
        local entry = encoded:byte(i)
        local length, alpha = math.floor(entry / 16) + 1, entry % 16 * 17
        if length == 16 then
            i = i + 1
            length = length + encoded:byte(i)
        end
        runs[#runs + 1] = string.rep(string.char(255, 255, 255, alpha), length)
        i = i + 1
    end
    local pixels = table.concat(runs)
    assert(#pixels == data.width * data.height * 4, "glyph atlas size mismatch: " .. name)
    local result = Lifetime.keep(U.Texture2D(data.width, data.height, U.TextureFormat.RGBA32, false))
    result:LoadRawTextureData(pixels)
    result:Apply(false, true)
    result.name, result.wrapMode = name, U.TextureWrapMode.Clamp
    return result
end

return Atlas
