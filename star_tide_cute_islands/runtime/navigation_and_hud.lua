---@displayName 七岛星图

local Registry = require("config.world_registry")
local Hud = require("runtime.expansion_hud")
local ToyUI = require("ui.toy_ui_kit")
local World = require("runtime.expansion_world")
local Photo = require("runtime.expansion_photo")
local Lifetime = require("runtime.lifetime")
local Link = require("modules.world_interconnect")
local log = require("official.core.logger").create("seven-island-map")
local U = CS.UnityEngine
local Actors, Camera = CS.DouyinActorService, CS.DouyinCameraService
local V = U.Vector3
local toy, photo, map_page, sheet, sheet_page, pending_pad, entered, rearm, sampled
local sheet_rows, sheet_message, sheet_sampled
local islands, destinations = {}, {}
local map_positions = {
    main = {.5,.5}, east = {1,.5}, west = {0,.5}, north = {.43,0},
    south = {.59,1}, carnival = {.93,0}, pet_farm = {.09,1},
}
local map_bridges = {{"main","east"},{"west","pet_farm"}}
local map_labels = {main="灯市主岛",east="云谷东岛",west="猫铃西岛",north="观星北岛",
    south="星海南岛",carnival="糖果乐园",pet_farm="萌宠农场"}
local top_bar_height, top_bar_gap, tool_gap = 56, 8, 3
local compact_button_height, compact_gap = 56, 6

local function point(row) return V(row.x,row.y,row.z) end

local function available(actor)
    return actor and actor.isLocal and actor.gameObject and actor:CanMove() and not actor:IsSitting()
        and not actor:IsFlying() and actor:IsGrounded() and not Camera.IsPhotographMode()
end

local function travel(id, now)
    local actor, landing = Actors.GetLocalActor(), destinations[id]
    if not landing or not available(actor) or now < (rearm or 0) then return false end
    map_page, pending_pad, entered, rearm = nil, nil, nil, now + .72
    actor:StopMove()
    actor:Teleport(landing.position + V(0,.22,0))
    return true
end

local function guard(action, now)
    local ok, reason = pcall(action, now)
    if not ok then
        map_page = nil
        log:warnOnce("map", tostring(reason))
    end
end

function Start()
    for _, id in ipairs(Registry.island_order) do
        local route = Registry.anchors[Registry.teleport_destinations[id]]
        local island = Registry.islands[id]
        islands[#islands+1] = id
        destinations[id] = { name = island.name, position = point(route.position), center = point(island.center) }
    end
    local expansion = Registry.expansion
    for _, id in ipairs({ "carnival", "pet_farm" }) do
        local island = expansion.islands[id]
        local route = expansion.anchors[expansion.teleport_destinations[id]]
        islands[#islands+1] = id
        destinations[id] = { name = island.name, position = point(route.position), center = point(island.center) }
    end
    toy = ToyUI.new(Hud.new("SevenIslandHUD", 252, guard),guard)
    photo = Photo.new()
end

local function pad_update(actor, now)
    if now < (sampled or 0) then return end
    sampled = now + .10
    if not available(actor) or now < (rearm or 0) then
        pending_pad = nil
        return
    end
    local p, match = actor.position
    local expansion = Registry.expansion
    for _, pad in ipairs(expansion.portal_pads) do
        local q = expansion.anchors[pad.id].position
        if math.abs(p.y-q.y)<1.6 and (p.x-q.x)^2+(p.z-q.z)^2<=Registry.world.teleport_radius_m^2 then
            match = pad
            break
        end
    end
    if match ~= pending_pad then
        pending_pad, entered = match, now
    elseif match and now - entered >= Registry.world.teleport_seconds then
        travel(match.destination, now)
    end
end

local function map_layout(screen)
    local width = math.min(524, screen.lane_right-screen.lane_left)
    local height = screen.bottom-screen.top
    local total = math.min(300,height)
    local rows
    if width < 232 or total < 248 then
        rows = math.min(3, math.floor((height-compact_gap)/(compact_button_height+compact_gap)))
        if width < 2*compact_button_height+3*compact_gap or rows < 2 then return end
        total = rows*(compact_button_height+compact_gap)+compact_gap
    end
    return {
        x = (screen.lane_left+screen.lane_right-width)/2,
        y = screen.top + (height-total)*.40,
        width = width, height = total, rows = rows,
    }
end

local function destination_button(id,nearest,x,y,w,h)
    toy:landmark("SevenIsland_"..id,x,y,w,h,map_labels[id],
        function(now) travel(id,now) end,"island_"..id,id==nearest)
end

local function compact_map(layout, nearest)
    local h, gap = compact_button_height, compact_gap
    local x, y = layout.x+gap, layout.y+gap
    local w = (layout.width-3*gap)/2
    local page_size = 2*(layout.rows-1)
    local pages = math.ceil(#islands/page_size)
    map_page = math.min(map_page,pages)
    toy:accent("SevenIslandNext",x,y,w,h,("%d/%d ›"):format(map_page,pages),
        function() map_page = map_page%pages+1 end)
    toy:neutral("SevenIslandClose",x+w+gap,y,w,h,"",function() map_page = nil end,"close",49)
    local first = (map_page-1)*page_size+1
    for i = first,math.min(first+page_size-1,#islands) do
        local id, index = islands[i], i-first
        local column, row = index%2, math.floor(index/2)+1
        destination_button(id,nearest,x+column*(w+gap),y+row*(h+gap),w,h)
    end
end

local function map(layout, actor)
    local nearest, length
    local p = actor.position
    for _, id in ipairs(islands) do
        local c = destinations[id].center
        local score = (p.x-c.x)^2+(p.z-c.z)^2
        if not length or score < length then nearest,length = id,score end
    end
    local x,y,width = layout.x,layout.y,layout.width
    toy:cream_modal("SevenIslandPanel",x,y,width,layout.height,not layout.rows and "七岛星图" or nil)
    if layout.rows then
        toy:map_water("SevenIslandWater",x+4,y+4,width-8,layout.height-12)
        compact_map(layout,nearest)
        return
    end
    local coast_y,coast_h = y+52,layout.height-63
    toy:map_water("SevenIslandWater",x+10,coast_y,width-20,coast_h)
    toy:neutral("SevenIslandClose",x+width-61,y+2,56,56,"",function() map_page = nil end,"close",49)
    local w,h = math.min(88,math.floor((width-44)/3)),math.min(74,math.floor((coast_h-15)/3))
    local points = {}
    for _, id in ipairs(islands) do
        local slot = map_positions[id]
        points[id] = {
            x=x+15+w/2+(width-30-w)*slot[1],
            y=coast_y+7+h/2+(coast_h-14-h)*slot[2],
        }
    end
    for i, bridge in ipairs(map_bridges) do
        local a,b = points[bridge[1]],points[bridge[2]]
        toy:map_bridge("SevenIslandBridge_"..i,a.x,a.y,b.x,b.y)
    end
    for _, id in ipairs(islands) do
        local q = points[id]
        destination_button(id,nearest,q.x-w/2,q.y-h/2,w,h)
    end
end

local function journal(screen, tool_left)
    local controller = Link.controller()
    local task = controller and controller.GetInterconnectJournal and controller.GetInterconnectJournal()
    if not task then return end
    local left, right, y = screen.lane_left, screen.lane_right, screen.top
    local beside_map = math.min(right,tool_left-top_bar_gap)
    if beside_map-left >= 160 then
        right = beside_map
    else
        y = y+top_bar_height+top_bar_gap
    end
    local width = math.min(340,right-left)
    if width < 160 then return end
    local x = math.max(left,math.min(screen.center-width/2,right-width))
    -- Keep the wide-screen center free for the editor's native keyboard hints.
    if screen.width*screen.scale>=1024 and y==screen.top then x=screen.left end
    local action = task.target and top_bar_height or 0
    local label_w = math.min(width-action, screen.height<270 and 133 or 268)
    local hint = task.hint or task.title
    local title = task.index<=7 and ("%d/7 · %s"):format(task.index,hint) or task.title
    return {x=x,y=y,w=label_w,title=title,guide=task.target and controller.RequestInterconnectGuide or nil}
end

local function collection(screen, actor, now)
    local width = math.min(392,screen.lane_right-screen.lane_left)
    local height = screen.bottom-screen.top
    if width < 140 or height < 156 then sheet=nil; return end
    if now >= (sheet_sampled or 0) then
        sheet_sampled = now+.25
        sheet_rows = {}
        local source = World.workshop()
        local profile = source and source.GetExpansionProfile and source.GetExpansionProfile(actor)
        if not profile then
            sheet_message = "正在读取"
        elseif sheet == "pet" then
            sheet_message = "还没有收集到萌宠"
            for _,id in ipairs(Registry.pet_ids) do
                local pet = profile.pets[id]
                if pet and pet.owned then
                    local status = profile.active_pet == id and "跟随中" or ("亲密度 %d"):format(pet.bond)
                    sheet_rows[#sheet_rows+1] = {Registry.items[id].name,status}
                end
            end
        else
            sheet_message = "背包还是空的"
            for id,count in pairs(profile.inventory_map) do
                local item = Registry.items[id]
                if item and count>0 then sheet_rows[#sheet_rows+1] = {item.name,("×%d"):format(count)} end
            end
            table.sort(sheet_rows,function(a,b) return a[1]<b[1] end)
        end
    end
    local row_h = 32
    local rows = math.max(1,math.min(7,math.floor((height-125)/row_h)))
    local pages = math.max(1,math.ceil(#sheet_rows/rows))
    sheet_page = math.min(sheet_page,pages)
    local body_h = 64+math.max(1,math.min(rows,#sheet_rows))*row_h+(pages>1 and 60 or 10)
    local x,y = (screen.lane_left+screen.lane_right-width)/2, screen.top+(height-body_h)*.3
    toy:cream_modal("CollectionPanel",x,y,width,body_h,sheet=="pet" and "萌宠" or "背包")
    toy:neutral("CollectionClose",x+width-64,y+4,56,56,"",function() sheet=nil end,"close",49)
    if #sheet_rows==0 then
        toy:text("CollectionEmpty",x+12,y+61,width-24,row_h,sheet_message,18,ToyUI.muted)
    else
        local first = (sheet_page-1)*rows+1
        for i=first,math.min(first+rows-1,#sheet_rows) do
            local row,dy = sheet_rows[i],y+60+(i-first)*row_h
            toy:text("CollectionName"..(i-first),x+10,dy,width*.60-10,row_h,row[1],18)
            toy:text("CollectionCount"..(i-first),x+width*.60,dy,width*.40-7,row_h,row[2],16,ToyUI.muted)
        end
    end
    if pages>1 then
        toy:accent("CollectionNext",x+(width-96)/2,y+body_h-58,96,56,("%d/%d ›"):format(sheet_page,pages),
            function() sheet_page=sheet_page%pages+1 end)
    end
end

local function open_sheet(key)
    sheet,sheet_page,sheet_sampled = key,1,nil
end

local function quick_photo()
    local actor, main = Actors.GetLocalActor(),Camera.GetCamera()
    if not available(actor) or not Lifetime.alive(main) then return end
    photo:open(actor,actor.position,main.transform.position-actor.position,toy.hud.root,"QuickPhoto")
end

local function toolbar(screen, layout)
    local h = top_bar_height
    local can_collect = screen.lane_right-screen.lane_left >= 140 and screen.bottom-screen.top >= 156
    local count = 1+(layout and 1 or 0)+(can_collect and 2 or 0)
    local x = screen.right-count*h-(count-1)*tool_gap
    if x < screen.left then return end
    local task = journal(screen,x)
    local diameter = math.floor(math.max(29,math.min(51,screen.height*.137)))
    if task then
        local circles = count+(task.guide and 1 or 0)
        local budget = .10*screen.width*screen.height
        -- Include the buttons' visible thickness and the task capsule in the HUD coverage.
        while diameter>24 and circles*math.pi/4*diameter*(diameter+5)+task.w*math.min(40,diameter)>=budget do
            diameter=diameter-1
        end
        local label_h = math.min(40,diameter)
        toy:pill("IslandJournalPanel",task.x,task.y+(h-label_h)/2,task.w,label_h,task.title)
        if task.guide then
            toy:accent("IslandJournalGuide",task.x+task.w,task.y,h,h,"指引",function() task.guide() end,diameter)
        end
    end
    if layout then
        toy:neutral("SevenIslandOpen",x,screen.top,h,h,"",function()
            if available(Actors.GetLocalActor()) then map_page=1 end
        end,"map",diameter)
        x=x+h+tool_gap
    end
    if can_collect then
        toy:neutral("IslandInventory",x,screen.top,h,h,"",function() open_sheet("bag") end,"bag",diameter)
        toy:neutral("IslandPets",x+h+tool_gap,screen.top,h,h,"",function() open_sheet("pet") end,"pet",diameter)
    end
    toy:neutral("IslandQuickPhoto",screen.right-h,screen.top,h,h,"",quick_photo,"photo",diameter)
end

local function update(now)
    if not toy then return end
    local actor = Actors.GetLocalActor()
    pad_update(actor,now)
    toy:begin_frame()
    local scale = map_page and 1 or ToyUI.overlay_scale()
    toy:set_canvas_scale(toy.hud.canvas,scale)
    local screen = Hud.screen(scale)
    if photo:is_open() then
        if not screen or U.Input.GetKeyDown(U.KeyCode.Escape) then
            photo:close()
        else
            toy:neutral("QuickPhotoExit",screen.left,screen.top,56,56,"",function() photo:close() end,"close",49)
        end
    elseif screen and available(actor) then
        local layout = map_layout(screen)
        if U.Input.GetKeyDown(U.KeyCode.Escape) then map_page,sheet=nil,nil end
        if map_page and not layout then map_page=nil end
        if map_page then
            map(layout,actor)
        elseif sheet then
            collection(screen,actor,now)
        else
            toolbar(screen,layout)
        end
    else
        map_page,sheet = nil,nil
    end
    toy:end_frame(now)
end

function Update() guard(update,U.Time.realtimeSinceStartup) end
function OnDisable()
    map_page,sheet,pending_pad=nil,nil,nil
    if photo then photo:close() end
    if toy then toy:hide() end
end
function OnActorDespawned(actor) if actor and actor.isLocal then OnDisable() end end
function OnDestroy() OnDisable(); Lifetime.dispose() end
