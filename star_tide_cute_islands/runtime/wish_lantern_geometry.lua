local U = CS.UnityEngine
local Lifetime = require("runtime.lifetime")

local Geometry = {}
Geometry.__index = Geometry
local COLORS = {
    linen = U.Color(1,.80,.47,1), teal = U.Color(1,.62,.70,1),
    frost = U.Color(1,.92,.73,1), amber = U.Color(1,.69,.35,1),
    gold = U.Color(1,.75,.28,1), cream = U.Color(1,.89,.57,1),
    plaque = U.Color(.23,.13,.24,.94),
}

function Geometry.group(parent, name)
    local object = U.GameObject(name)
    object.transform:SetParent(parent.transform,false)
    return object
end

function Geometry.new()
    local shader = assert(U.Shader.Find("Sprites/Default"),"wish lantern shader unavailable")
    local self = setmetatable({shader=shader,palette={}},Geometry)
    for name, color in pairs(COLORS) do
        local material = Lifetime.keep(U.Material(shader))
        material.color = color
        self.palette[name] = material
    end
    return self
end

-- The separate island scene builds its lanterns from geometry.
function Geometry:clone_prop()
    return nil
end

function Geometry:custom_mesh(parent,name,vertices,indices,color)
    local object = Geometry.group(parent,name)
    local mesh = Lifetime.keep(U.Mesh())
    mesh.name = name
    local points = CS.System.Array.CreateInstance(typeof(U.Vector3),#vertices)
    local shades = CS.System.Array.CreateInstance(typeof(U.Color),#vertices)
    local faces = CS.System.Array.CreateInstance(typeof(CS.System.Int32),#indices)
    local low, high = math.huge, -math.huge
    for i,p in ipairs(vertices) do
        points[i-1], low, high = p, math.min(low,p.y), math.max(high,p.y)
    end
    for i,p in ipairs(vertices) do
        local value = .82+.18*(p.y-low)/math.max(.01,high-low)
        shades[i-1] = U.Color(value,value,value,1)
    end
    for i,index in ipairs(indices) do faces[i-1] = index end
    -- Unity needs the vertex buffer before it can accept indices and colors.
    mesh.vertices = points
    mesh.triangles = faces
    mesh.colors = shades
    mesh:RecalculateNormals()
    mesh:RecalculateBounds()
    object:AddComponent(typeof(U.MeshFilter)).sharedMesh = mesh
    object:AddComponent(typeof(U.MeshRenderer)).sharedMaterial = self.palette[color]
    return object
end

function Geometry:plaque(parent)
    local points = {}
    local corners = { {-.43,-.55,180}, {-.43,-.02,90}, {.43,-.02,0}, {.43,-.55,-90} }
    for _, corner in ipairs(corners) do
        for step=0,3 do
            local angle = math.rad(corner[3]+90-step*30)
            points[#points+1] = U.Vector3(corner[1]+.07*math.cos(angle),corner[2]+.07*math.sin(angle),.025)
        end
    end
    local faces = {}
    for i=1,#points-2 do
        faces[#faces+1],faces[#faces+2],faces[#faces+3] = 0,i,i+1
    end
    return self:custom_mesh(parent,"wish_label_back",points,faces,"plaque")
end

function Geometry:solid(parent,name,shape,x,y,z,sx,sy,sz,color)
    local object = U.GameObject.CreatePrimitive(shape)
    object.name = name
    object.transform:SetParent(parent.transform,false)
    object.transform.localPosition = U.Vector3(x,y,z)
    object.transform.localScale = U.Vector3(sx,sy,sz)
    local collider = object:GetComponent(typeof(U.Collider))
    if collider then
        collider.enabled = false
        U.Object.Destroy(collider)
    end
    object:GetComponent(typeof(U.Renderer)).sharedMaterial = self.palette[color]
    return object
end

return Geometry
