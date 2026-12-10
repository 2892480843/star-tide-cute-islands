package.path = "./?.lua;" .. package.path

local controls, visible, guide_requests, map_panel = {}, {}, 0, nil
local bridge_count = 0
local scale = 1
local teleported
local vector_metatable = {}
local function vector(x,y,z)
    return setmetatable({ x = x, y = y, z = z }, vector_metatable)
end
vector_metatable.__add = function(a,b) return vector(a.x+b.x,a.y+b.y,a.z+b.z) end
local actor = {
    isLocal = true, gameObject = {}, position = { x = 0, y = 0, z = -34 },
    CanMove = function() return true end,
    IsSitting = function() return false end,
    IsFlying = function() return false end,
    IsGrounded = function() return true end,
    StopMove = function() end,
    Teleport = function(_,position) teleported = position end,
}
local unity = {
    Color = function(...) return {...} end,
    Vector3 = vector,
    UI = {Image={}},
    Time = { realtimeSinceStartup = 0 },
    Input = { GetKeyDown = function() return false end },
    KeyCode = { Escape = 27 },
}
CS = {
    UnityEngine = unity,
    DouyinActorService = { GetLocalActor = function() return actor end },
    DouyinCameraService = { IsPhotographMode = function() return false end },
}
package.loaded["official.core.logger"] = {
    create = function() return { warnOnce = function(_,_,error_text) error(error_text) end } end,
}
package.loaded["runtime.expansion_glyphs"] = {}
package.loaded["runtime.glyph_atlas"] = {}
package.loaded["runtime.lifetime"] = {}
package.loaded["ui.toy_ui_art"] = {}
package.loaded["runtime.expansion_photo"] = {
    new = function() return { is_open = function() return false end } end,
}
package.loaded["modules.world_interconnect"] = {
    controller = function()
        return {
            GetInterconnectJournal = function()
                return { index = 2, title = "云谷跑酷", hint = "完成云谷跑酷", target = "parkour_start" }
            end,
            RequestInterconnectGuide = function() guide_requests = guide_requests + 1 end,
        }
    end,
}

local function button(_,id,x,y,w,h,_,action,diameter)
    controls[id] = {x=x*scale,y=y*scale,w=w*scale,h=h*scale,action=action,diameter=diameter and diameter*scale}
    if diameter then visible[id]=(diameter+5)*diameter*math.pi/4*scale^2 end
end
local ToyUI = require("ui.toy_ui_kit")
ToyUI.new = function(hud)
    return {
        hud=hud,
        set_canvas_scale=function(_,_,value) scale=value end,
        begin_frame = function() visible={}; map_panel=nil; bridge_count=0 end, end_frame = function() end,
        pill = function(_,id,_,_,w,h) visible[id]=w*h*scale^2 end,
        neutral = function(self,id,x,y,w,h,value,action,_,diameter)
            button(self,id,x,y,w,h,value,action,diameter)
        end,
        accent = button,
        cream_modal = function(_,id,x,y,w,h)
            if id=="SevenIslandPanel" then map_panel={x=x,y=y,w=w,h=h} end
        end,
        map_bridge = function() bridge_count=bridge_count+1 end,
        map_water = function() end,
        landmark = function(_,id,x,y,w,h,_,action,art,current)
            assert(art==id:gsub("^SevenIsland_","island_"), "each island uses its own landmark art")
            button(nil,id,x,y,w,h,nil,action)
            controls[id].current=current
        end,
    }
end
local Hud = require("runtime.expansion_hud")
Hud.new = function() return {} end
dofile("runtime/navigation_and_hud.lua")
Start()

local function check(width, height, right_inset, expect_second_row)
    unity.Screen = {
        width = width, height = height,
        safeArea = { xMin = 0, xMax = width-right_inset, yMin = 0, yMax = height },
    }
    controls = {}
    Update()
    local guide, map = assert(controls.IslandJournalGuide), assert(controls.SevenIslandOpen)
    if width>=1400 then
        assert(map.w>=76 and map.diameter>=69,"the large-screen toolbar should be visibly larger")
    end
    if expect_second_row then
        assert(guide.y >= map.y+map.h+8, "the guide needs a separate row on a narrow view")
    else
        assert(guide.y == map.y and guide.x+guide.w+8 <= map.x, "map and guide must have separate touch targets")
    end
    if width < 1024 then
        assert(guide.x >= .22*width and guide.x+guide.w <= .78*width, "guide stays between system button zones")
    else
        assert(guide.x+guide.w <= .38*width, "the wide desktop layout leaves room for the keyboard hints")
    end
    assert(map.x+map.w <= width-right_inset and map.y+map.h <= .55*height, "map stays in the safe top area")
    local pixels = 0
    for _,area in pairs(visible) do pixels=pixels+area end
    assert(pixels < .10*width*height,"toolbar and task capsule cover less than ten percent of the screen")
    guide.action()
end

check(568,320,24,false)
check(320,220,0,true)
check(667,375,0,false)
check(844,390,40,false)
check(915,412,44,false)
check(932,430,44,false)
check(1422,760,0,false)
assert(guide_requests == 7)

local registry = require("config.world_registry")
local ids = {"main", "east", "west", "north", "south", "carnival", "pet_farm"}
local function frame()
    controls = {}
    Update()
    return controls
end

local function check_open_map(width,height,safe,pages)
    unity.Screen = { width=width, height=height, safeArea=safe }
    assert(frame().SevenIslandOpen,"the star map needs an entry point").action()
    frame()
    local seen = {}
    for page = 1,pages do
        assert(map_panel and map_panel.w<=524 and map_panel.h<=300,"the illustrated map is compact")
        assert(map_panel.x>=math.max(safe.xMin,width*.22) and map_panel.x+map_panel.w<=math.min(safe.xMax,width*.78),
            "the map background also stays outside the system control reserves")
        assert(bridge_count==(pages==1 and 2 or 0),"only the overview has two bridge details")
        assert(controls.SevenIslandClose, "clicking the map entry must show the map and its close button")
        local targets = {}
        for id, box in pairs(controls) do
            assert(box.w >= 56 and box.h >= 56, id .. " touch target is too small")
            assert(box.x >= math.max(safe.xMin,width*.22) and box.x+box.w <= math.min(safe.xMax,width*.78),
                id .. " obstructs a reserved system control area")
            assert(box.y >= height-safe.yMax and box.y+box.h <= height-safe.yMin, id .. " is outside the safe area")
            for _,other in ipairs(targets) do
                assert(box.x+box.w <= other.x or other.x+other.w <= box.x
                    or box.y+box.h <= other.y or other.y+other.h <= box.y, id .. " overlaps another button")
            end
            targets[#targets+1] = box
        end
        for _,id in ipairs(ids) do
            if controls["SevenIsland_"..id] then seen[id] = true end
        end
        if page < pages then
            assert(controls.SevenIslandNext,"every compact page needs a way to reach the other islands").action()
            frame()
        end
    end
    for _,id in ipairs(ids) do assert(seen[id], "map cannot reach "..id) end
    if pages==1 then
        assert(controls.SevenIsland_main.current,"the current island is marked")
        assert(controls.SevenIsland_north.y<controls.SevenIsland_main.y
            and controls.SevenIsland_south.y>controls.SevenIsland_main.y
            and controls.SevenIsland_west.x<controls.SevenIsland_main.x
            and controls.SevenIsland_east.x>controls.SevenIsland_main.x,"the landmarks follow island geography")
    end
    if pages > 1 then
        assert(controls.SevenIslandNext).action()
        assert(frame().SevenIsland_main,"paging should wrap to the first island")
        for _ = 2,pages do
            assert(controls.SevenIslandNext).action()
            frame()
        end
    end
end

check_open_map(568,320,{xMin=0,xMax=544,yMin=0,yMax=320},1)
controls.SevenIslandClose.action()
check_open_map(480,270,{xMin=0,xMax=480,yMin=0,yMax=270},1)
controls.SevenIslandClose.action()
check_open_map(320,220,{xMin=18,xMax=296,yMin=0,yMax=220},2)
controls.SevenIslandClose.action()
check_open_map(320,220,{xMin=18,xMax=296,yMin=15,yMax=220},4)
assert(controls.SevenIsland_pet_farm).action(unity.Time.realtimeSinceStartup)
local farm = registry.expansion.anchors[registry.expansion.teleport_destinations.pet_farm].position
assert(teleported and teleported.x == farm.x and teleported.z == farm.z,"compact destinations must teleport normally")
assert(frame().SevenIslandOpen, "teleport closes the map")

unity.Screen = { width=215, height=200, safeArea={xMin=0,xMax=215,yMin=0,yMax=200} }
assert(not frame().SevenIslandOpen, "a viewport with no room for the panel must not offer a dead entry point")
print("Journal, landscape map, compact paging and destination controls passed.")
