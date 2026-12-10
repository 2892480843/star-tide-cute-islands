local U = CS.UnityEngine
local Sky = require("runtime.sky_atlas")
local registry = require("config.world_registry")
local Market = {}
Market.model_root = "星潮灯市群岛全景"
local previous_cartoon = "星潮灯市卡通精模"

function Market.find_art()
    return U.GameObject.Find(Market.model_root) or U.GameObject.Find(previous_cartoon)
end

local function hide_renderers(root)
    local renderers = root:GetComponentsInChildren(typeof(U.Renderer), true)
    for i = 0, renderers.Length - 1 do
        local renderer = renderers:GetValue(i)
        if renderer then renderer.enabled = false end
    end
end

local function apply_cartoon(root, art)
    local floors = root.transform:Find("walk_surfaces")
    local props = root.transform:Find("whitebox_structure")
    local markers = root.transform:Find("world_anchors")
    if not floors or not props or not markers then return false end
    for _, surface in ipairs(registry.surfaces) do
        if not art:Find("surface_" .. surface.id) then return false end
    end
    hide_renderers(floors.gameObject)
    hide_renderers(props.gameObject)
    local earlier_cartoon = U.GameObject.Find(previous_cartoon)
    if earlier_cartoon and earlier_cartoon.transform ~= art then hide_renderers(earlier_cartoon) end
    local previous_art = U.GameObject.Find("星潮灯市蓝夜精模")
    if previous_art then hide_renderers(previous_art) end

    local collection = {}
    for _, point in ipairs(registry.collect_points) do collection[point.id] = true end
    for id in pairs(registry.anchors) do
        local node = markers:Find(id)
        local model = art:Find("visual_" .. id)
        if id == "cloud_arch" then model = art:Find("cloud_arch") end
        if id == "workshop_furnace" then model = art:Find("workshop_furnace_art") end
        if id == "wish_launch" then model = art:Find("wish_stone_table") end
        if node and model then
            hide_renderers(node.gameObject)
            if collection[id] then model:SetParent(node, true) end
        end
    end
    local chest_lid = markers:Find("west_chest/chest_lid")
    local lid_model = art:Find("west_chest_lid_art")
    if chest_lid and lid_model then lid_model:SetParent(chest_lid, true) end
    return true
end

function Market.apply(world)
    local root = world.root or U.GameObject.Find("星潮灯市三岛白盒")
    if not root then return false end
    local cartoon = Market.find_art()
    if cartoon and apply_cartoon(root, cartoon.transform) then return true end
    local art = U.GameObject.Find("星潮灯市蓝夜精模")
    if not art then return false end
    local props = root.transform:Find("whitebox_structure")
    for i = 0, props.childCount - 1 do
        local node = props:GetChild(i)
        local name = node.name
        if name:match("^workshop_.*roof") or name:match("^workshop_column_")
            or name:match("^pavilion_.*roof") or name:match("^pavilion_column_")
            or name:match("^lantern_bridge_pillar_") or name:match("^lantern_bridge_light_")
            or name == "altar_plinth" then
            hide_renderers(node.gameObject)
        end
    end
    local arch = root.transform:Find("world_anchors/cloud_arch")
    if arch then hide_renderers(arch.gameObject) end
    local station = root.transform:Find("world_anchors/wish_launch")
    if station and art.transform:Find("wish_stone_table") then hide_renderers(station.gameObject) end
    return true
end

function Market.clouds(build)
    build = build or Sky.new(require("runtime.cloud_sea_cubemap"), "star_tide_blue_hour")
    local ready = build:step()
    if ready then
        local sky = U.RenderSettings.skybox
        build.original = sky and sky:GetTexture("_Tex")
        CS.DouyinEnvironmentService.SetEnvironment({ skybox = { texture = ready } }, 0)
    end
    return build, ready ~= nil
end

function Market.restore_clouds(build)
    local sky = U.RenderSettings.skybox
    if build.original and sky and sky:GetTexture("_Tex") == build.texture then
        CS.DouyinEnvironmentService.SetEnvironment({ skybox = { texture = build.original } }, 0)
    end
end

return Market
