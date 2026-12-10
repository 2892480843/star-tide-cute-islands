local U = CS.UnityEngine
local Lifetime = require("runtime.lifetime")
local World = {}

function World.find(name)
    local node = U.GameObject.Find(name)
    return Lifetime.alive(node) and node.transform or nil
end

function World.child(root, name)
    if not root then return end
    if root.name == name then return root end
    local direct = root:Find(name)
    if direct then return direct end
    for i = 0, root.childCount - 1 do
        local found = World.child(root:GetChild(i),name)
        if found then return found end
    end
end

function World.workshop()
    local host = U.GameObject.Find("星潮萌岛五岛白盒")
    if not Lifetime.alive(host) then return end
    local binding = host:GetDouyinScript("lantern_workshop.lua")
    return binding and binding.script
end

function World.server_time()
    local ok, value = pcall(CS.DouyinUtility.GetServerUnixTime)
    local stamp = ok and tonumber(value)
    return stamp and stamp > 0 and stamp or nil
end

function World.preview()
    return U.Application.isEditor or U.Application.platform == U.RuntimePlatform.WebGLPlayer
end

function World.can_act(actor)
    return actor and actor.isLocal and Lifetime.alive(actor.gameObject) and actor:CanMove()
        and not actor:IsSitting() and not actor:IsFlying() and not CS.DouyinCameraService.IsPhotographMode()
end

function World.primitive(name, kind, parent, material, scale)
    local node = U.GameObject.CreatePrimitive(kind)
    node.name = name
    local collider = node:GetComponent(typeof(U.Collider))
    if collider then collider.enabled = false; U.Object.Destroy(collider) end
    local renderer = node:GetComponent(typeof(U.Renderer))
    renderer.sharedMaterial = material
    renderer.shadowCastingMode = U.Rendering.ShadowCastingMode.Off
    if parent then node.transform:SetParent(parent, false) end
    node.transform.localScale = scale
    return node
end

function World.material(color)
    local shader = U.Shader.Find("Standard") or U.Shader.Find("Sprites/Default")
    local material = Lifetime.keep(U.Material(shader))
    material.color = color
    return material
end

return World
