local U = CS.UnityEngine
local Lifetime = {}
local owned = {}

function Lifetime.alive(object)
    if object == nil then return false end
    local ok, dead = pcall(function() return object.Equals and object:Equals(nil) end)
    return ok and not dead
end

function Lifetime.keep(object)
    owned[#owned + 1] = object
    return object
end

function Lifetime.dispose()
    for i = #owned, 1, -1 do
        if Lifetime.alive(owned[i]) then pcall(U.Object.Destroy, owned[i]) end
        owned[i] = nil
    end
end

return Lifetime
