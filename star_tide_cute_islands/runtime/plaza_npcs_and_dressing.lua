---@displayName 星潮市集与岛民

local Manifest = require("config.asset_manifest")
local Market = require("modules.plaza_npcs_and_dressing")
local Rewards = require("modules.expansion_e4_rewards")
local Hud = require("runtime.expansion_hud")
local World = require("runtime.expansion_world")
local Photo = require("runtime.expansion_photo")
local Lifetime = require("runtime.lifetime")
local log = require("official.core.logger").create("plaza-market")
local U, Actors, Camera = CS.UnityEngine, CS.DouyinActorService, CS.DouyinCameraService
local V, Q = U.Vector3, U.Quaternion
local bindings = Manifest.expansion.model_bindings
local sites, actions, sugar_sprites = {}, {}, {}
local hud, player_labels, npc_labels, photo, tree, actor, head, title
local current_npc, tea, sugar, leaves, leaf_material, crank, cup_materials, notice
local next_sample, next_bind, paused, suspended = 0, 0, false, false
local last_frame, focused, focus_lost_at

local white = U.Color(1,1,1,1)
local paper = Hud.palette.paper
local leaf_colors = { U.Color32(255,211,114,255), U.Color32(255,168,208,255), U.Color32(255,238,170,255) }

local function visible(object, on)
    if Lifetime.alive(object) and object.activeSelf ~= on then object:SetActive(on) end
end

local function clear_tea()
    if tea then
        if Lifetime.alive(tea.cup) then U.Object.Destroy(tea.cup) end
        tea = nil
    end
end

local function clear_leaves()
    if leaves then
        if Lifetime.alive(leaves.root) then
            visible(leaves.root, false)
            U.Object.Destroy(leaves.root)
        end
        leaves = nil
    end
end

local function reset_npc()
    if not current_npc then return end
    if Lifetime.alive(current_npc.root) then current_npc.root.localScale = current_npc.scale end
    if current_npc.arm_rotation and Lifetime.alive(current_npc.arm) then
        current_npc.arm.localRotation = current_npc.arm_rotation
    end
    current_npc = nil
end

local function reset_crank()
    if not crank then return end
    if Lifetime.alive(crank.pivot) then crank.pivot.localRotation = crank.rotation end
    crank = nil
end

local function quiet(release_tea)
    if photo then photo:close() end
    reset_npc()
    reset_crank()
    clear_leaves()
    if release_tea then clear_tea() elseif tea then visible(tea.cup, false) end
    sugar, notice = nil, nil
    if hud then hud:hide() end
    if player_labels then visible(player_labels.root, false) end
    if npc_labels then visible(npc_labels.root, false) end
    next_sample = 0
end

local function guard(callback, ...)
    local ok, err = pcall(callback, ...)
    if not ok then
        log:warnOnce("market", tostring(err))
        pcall(quiet, true)
    end
end

local function bind_sites(position)
    local x, y, z = position.x, position.y, position.z
    for _, site in ipairs(sites) do
        local spec, root = site.spec, site.root
        local p = spec.position
        local close = (x-p[1])^2 + (y-p[2])^2 + (z-p[3])^2 < 14^2
        if close and not Lifetime.alive(root) then root = World.find(spec.root) end
        if close and Lifetime.alive(root) and (root ~= site.root or not Lifetime.alive(site.point)) then
            local model = spec.model and bindings[spec.model]
            site.root = root
            site.point = spec.anchor and World.child(root, model[spec.anchor]) or (not spec.anchor and root or nil)
            if spec.name then
                site.head = World.child(root, model.head)
                site.arm = World.child(root, model.right_arm)
            end
        end
    end
end

local function distance(position, site)
    if Lifetime.alive(site.point) and site.point.gameObject.activeInHierarchy then
        return (position - site.point.position).sqrMagnitude
    end
    return math.huge
end

local function nearest(position)
    local best, best_distance
    for _, site in ipairs(sites) do
        local squared = distance(position, site)
        if squared <= site.radius^2 and (not best or squared < best_distance) then
            best, best_distance = site, squared
        end
    end
    return best
end

local function texture(name, size, pixel)
    local pixels = {}
    for y=0,size-1 do
        for x=0,size-1 do pixels[#pixels+1] = string.char(pixel(x,y)) end
    end
    local result = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    result.name, result.wrapMode = name, U.TextureWrapMode.Clamp
    result:LoadRawTextureData(table.concat(pixels))
    result:Apply(false,true)
    return result
end

local function clamp(value)
    return math.max(0, math.min(1,value))
end

local function stroke_distance(x,y,path)
    local best = math.huge
    for i=1,#path-2,2 do
        local ax, ay = path[i],path[i+1]
        local dx, dy = path[i+2]-ax,path[i+3]-ay
        local t = clamp(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy))
        best = math.min(best,(x-ax-t*dx)^2+(y-ay-t*dy)^2)
    end
    return best
end

local function sugar_sprite(index)
    if sugar_sprites[index] then return sugar_sprites[index] end
    local outline = Market.sugar_animals[index].outline
    local stick, smile = {16,2,16,8}, {13,13,16,11,19,13}
    local icon = texture("E4SugarArtIcon"..index,32,function(x,y)
        local squared = math.min(stroke_distance(x,y,outline), stroke_distance(x,y,stick),
            stroke_distance(x,y,smile), (x-11)^2+(y-17)^2, (x-21)^2+(y-17)^2)
        local a = math.floor(255 * clamp(1.6-math.sqrt(squared)))
        return 255, 177 + 2*y, 95 + 3*y, a
    end)
    local sprite = Lifetime.keep(U.Sprite.Create(icon,U.Rect(0,0,32,32),U.Vector2(.5,.5)))
    sugar_sprites[index] = sprite
    return sprite
end

local function notify(text, now)
    notice = { text=text, until_at=now+2.6 }
end

local function loose_part(parent,name,kind,material,position,scale,angle)
    local part = World.primitive(name,kind,parent,material,scale)
    part.transform.localPosition = position
    part.transform.localRotation = Q.Euler(0,0,angle or 0)
end

local function find_hand(player)
    local bone = player:GetBoneTransform(U.HumanBodyBones.RightHand)
    if Lifetime.alive(bone) and bone ~= player.gameObject.transform then return bone end
end

local function assemble_cup(root,bone)
    if not cup_materials then
        local shader = assert(U.Shader.Find("Sprites/Default"),"missing glow shader")
        local glow = Lifetime.keep(U.Material(shader))
        glow.color = U.Color(.78,1,.96,1)
        cup_materials = { glow=glow, cream=World.material(U.Color(.99,.94,.82,1)),
            straw=World.material(U.Color(1,.39,.62,1)), tea=World.material(U.Color(.60,.95,.87,1)) }
    end
    local cup = U.GameObject("E4HeldMilkTea")
    tea.cup, tea.bone = cup,bone
    cup.transform:SetParent(bone, false)
    cup.transform.localPosition = V(0,.02,.04)
    local sample = World.child(root,"Little tea sample")
    local filter = sample and sample.gameObject:GetComponent(typeof(U.MeshFilter))
    local shape = U.PrimitiveType.Cylinder
    if Lifetime.alive(filter) and Lifetime.alive(filter.sharedMesh) then
        local body = U.GameObject("E4MilkTeaCupBody")
        body.transform:SetParent(cup.transform,false)
        body.transform.localPosition = V(0,-.12,0)
        body.transform.localScale = V.one*.85
        body:AddComponent(typeof(U.MeshFilter)).sharedMesh = filter.sharedMesh
        local renderer = body:AddComponent(typeof(U.MeshRenderer))
        renderer.sharedMaterial = cup_materials.tea
        renderer.shadowCastingMode = U.Rendering.ShadowCastingMode.Off
    else
        loose_part(cup.transform,"E4MilkTeaCupBody",shape,cup_materials.tea,V.zero,V(.26,.113,.26))
    end
    loose_part(cup.transform,"E4MilkTeaGlowRim",shape,cup_materials.glow,V(0,.099,0),V(.283,.012,.283))
    loose_part(cup.transform,"E4MilkTeaLid",shape,cup_materials.cream,V(0,.127,0),V(.27,.02,.27))
    loose_part(cup.transform,"E4CandyStraw",shape,cup_materials.straw,V(.038,.201,0),V(.034,.087,.034),-14)
    local light = cup:AddComponent(typeof(U.Light))
    light.type, light.color = U.LightType.Point, U.Color(.60,.98,.89,1)
    light.range, light.intensity, light.shadows = .76, .43, U.LightShadows.None
end

local function create_leaves()
    if not leaf_material then
        local shader = assert(U.Shader.Find("Sprites/Default"),"missing leaf shader")
        leaf_material = Lifetime.keep(U.Material(shader))
        leaf_material.mainTexture = texture("E4WishLeafSprite",32,function(x,y)
            local u,v = (x-15.5)/15.5,(y-15.5)/15.5
            local axis = math.abs(u-.14*v)
            local width = .68*(1-math.abs(v)^1.8)
            local edge = clamp((width-axis)*12)
            local glow = .30*clamp((width+.16-axis)*6)*(1-math.abs(v))
            local vein = clamp(1-axis*8) * edge
            return 255, 207+math.floor(48*vein), 155+math.floor(100*vein), math.floor(255*math.max(edge,glow))
        end)
    end
    local root = U.GameObject("E4FallingWishLeaves")
    leaves = { root=root, next_emit=0, index=0 }
    root:SetActive(false)
    root.transform:SetParent(tree.root,false)
    local particles = root:AddComponent(typeof(U.ParticleSystem))
    leaves.particles = particles
    local main = particles.main
    main.playOnAwake, main.maxParticles = false, 36
    main.simulationSpace = U.ParticleSystemSimulationSpace.World
    local emission = particles.emission
    emission.enabled = false
    root:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = leaf_material
    root:SetActive(true)
    particles:Play(false)
end

local function drop_leaves(count)
    if not leaves then create_leaves() end
    local emit, center = U.ParticleSystem.EmitParams(), tree.root.position
    for _=1,count do
        leaves.index=leaves.index+1
        local i = leaves.index
        local phase = i*2.399963
        emit.position = center + V(3.25*math.sin(phase),4.55+.33*(i%5),-2.38+.78*math.cos(phase))
        emit.velocity = V(.39*math.cos(phase),-.91-.065*(i%5),-.37+.22*math.sin(phase))
        emit.startSize, emit.startLifetime = .24+.045*(i%4), 3.45+.20*(i%4)
        emit.rotation, emit.angularVelocity = (i*69)%360, i%2==0 and 63 or -72
        emit.startColor = leaf_colors[1+i%#leaf_colors]
        leaves.particles:Emit(emit,1)
    end
end

local function update_leaves(position,now)
    if not Lifetime.alive(tree.root) or not tree.root.gameObject.activeInHierarchy
        or (position-tree.root.position).sqrMagnitude > 9^2 then
        clear_leaves()
        return
    end
    if not leaves or now>=leaves.next_emit then
        drop_leaves(leaves and 2 or 6)
        leaves.next_emit = now+.60
    end
end

actions.E4MilkTea = function(player,site,now)
    if tea then return end
    local bone = find_hand(player)
    if not bone then notify("角色加载中，稍后再领",now); return end
    tea = { until_at=now+Market.tea_seconds }
    assemble_cup(site.root,bone)
end

actions.E4SugarArt = function(_,_,now)
    local index = math.random(#Market.sugar_animals)
    sugar = { index=index, until_at=now+Market.sugar_seconds }
end

local capsule_messages = { coins="需要 5 星光币", complete="六款称号已集齐", profile="存档连接中" }
actions.E4Capsule = function(player,site,now)
    if crank then return end
    local work = World.workshop()
    if not work or not work.CommitExpansionProfile then notify(capsule_messages.profile,now); return end
    local reward, reason = work.CommitExpansionProfile(player,Rewards.draw_title)
    if not reward then notify(capsule_messages[reason] or "扭蛋暂时不可用",now); return end
    crank = { site=site, pivot=site.point, rotation=site.point.localRotation, started=now }
    title = reward.name
    notify("抽到称号 · "..reward.name,now)
end

actions.E4WishLeaves = function(_,_,now)
    if not leaves or now >= (leaves.next_burst or 0) then
        drop_leaves(12)
        leaves.next_burst = now+1.6
    end
end

actions.E4Spot08 = function(player,site,now)
    if not Lifetime.alive(tree.root) or not tree.root.gameObject.activeInHierarchy then
        notify("千愿树加载中",now)
        return
    end
    local aim = tree.root.position + V(0,5,0)
    local offset = site.point.position - player.position + V(1.1,1.50,-6.1)
    if photo:open(player,aim,offset,hud.root,"E4Spot08Camera") then
        if tea then visible(tea.cup,false) end
        visible(player_labels.root,false)
        visible(npc_labels.root,false)
        notice = nil
    else
        notify("暂时无法开启拍照",now)
    end
end

actions.E4Talk = function(_,site,now) site.wave_at = now end

local function press(site, now)
    local player = Actors.GetLocalActor()
    if not World.can_act(player) or photo:is_open() or distance(player.position,site)>site.radius^2 then return end
    actions[site.spec.id](player,site,now)
end

local function make_billboard(name,width,height)
    local board = Hud.new(name,248,guard,true,hud)
    local t = board.root.transform
    t.pivot, t.sizeDelta = U.Vector2(.5,0), U.Vector2(width,height)
    board.root:SetActive(false)
    return board
end

local function draw_player_labels()
    player_labels:begin_frame()
    if title then
        local width = math.min(232, math.max(122,(utf8.len(title) or 6)*22+28))
        player_labels:label("E4PlayerTitle",title,120-width/2,65,width,36,21,Hud.gold,paper)
    end
    if sugar then
        local y = title and 9 or 54
        player_labels:card("E4SugarBubble",28,y,184,47)
        local icon = player_labels:shape("E4SugarAnimal",35,y+2,41,41,white)
        icon.graphic.sprite = sugar_sprite(sugar.index)
        icon.graphic.type = U.UI.Image.Type.Simple
        player_labels:label("E4SugarName","糖画 · "..Market.sugar_animals[sugar.index].name,75,y+2,132,43,22,Hud.ink,U.Color.clear)
    end
    player_labels:end_frame()
end

local function draw_npc_labels(site)
    npc_labels:begin_frame()
    local spec = site.spec
    local tail = npc_labels:shape("E4NpcBubbleTail",183,72,14,14,Hud.palette.base)
    npc_labels:card("E4NpcBubble",0,0,380,80)
    npc_labels:label("E4NpcBubbleName",spec.name,18,6,344,27,22,Hud.ink,Hud.palette.peach)
    npc_labels:label("E4NpcBubbleTip",spec.tip,12,36,356,36,23,Hud.ink,U.Color.clear)
    tail.node.transform.localRotation = Q.Euler(0,0,-45)
    npc_labels:end_frame()
end

local function update_npc(target, now)
    local npc = target and target.spec.name and target or nil
    if current_npc == npc then return end
    reset_npc()
    current_npc = npc
    if npc then
        npc.wave_at, npc.scale = now,npc.root.localScale
        npc.arm_rotation = Lifetime.alive(npc.arm) and npc.arm.localRotation or nil
        draw_npc_labels(npc)
    end
end

local function draw_actions(screen,target,now)
    if tea and target and target.spec.id=="E4MilkTea" then target = nil end
    local width = math.min(tea and target and 384 or 234,screen.lane_right-screen.lane_left)
    if width < 120 then return end
    local x = math.max(screen.lane_left,math.min(screen.center-width/2,screen.lane_right-width))
    local y = screen.bottom-120
    local button_width = tea and target and (width-8)*.51 or width
    if target then
        local spec = target.spec
        hud:button(spec.id,spec.text or "打招呼",x,y,button_width,56,Hud[spec.color or "mint"],
            function(t) press(target,t) end)
    end
    if tea then
        local left = target and x+button_width+8 or x
        local remaining = math.max(0,math.ceil(tea.until_at-now))
        hud:button("E4PutAwayTea",("收起奶茶 · %d 秒"):format(remaining),left,y,width-(left-x),56,Hud.peach,
            function() if Actors.GetLocalActor()==actor and not photo:is_open() then clear_tea() end end)
    end
    if notice and now<notice.until_at then
        local w = math.min(325,screen.lane_right-screen.lane_left)
        local left = math.max(screen.lane_left,math.min(screen.center-w/2,screen.lane_right-w))
        hud:label("E4MarketNotice",notice.text,left,y-43,w,36,21,Hud.ink,paper)
    end
end

local function update(now)
    local player = Actors.GetLocalActor()
    if not player or not player.isLocal or not Lifetime.alive(player.gameObject) then
        if actor then quiet(true) end
        actor, head, title = nil,nil,nil
        return
    end
    if actor~=player then
        quiet(true)
        actor, head, title, next_bind = player,nil,nil,0
    end
    if now>=next_bind then
        bind_sites(player.position)
        next_bind = now+.38
    end
    if not Lifetime.alive(head) or head==player.gameObject.transform then
        head = player:GetBoneTransform(U.HumanBodyBones.Head)
    end
    if tea and (now>=tea.until_at or not Lifetime.alive(tea.cup) or not Lifetime.alive(tea.bone)) then clear_tea() end
    if sugar and now>=sugar.until_at then sugar=nil end

    local work = World.workshop()
    local profile = work and work.GetExpansionProfile and work.GetExpansionProfile(player)
    local dressing = profile and profile.expansion_e4
    title = dressing and Rewards.title_name(dressing.worn_title)
    draw_player_labels()
    update_leaves(player.position,now)

    local screen = hud:begin_frame()
    if photo:is_open() then
        reset_npc()
        reset_crank()
        if screen then photo:draw(hud,screen) else photo:close() end
    else
        local target = World.can_act(player) and nearest(player.position) or nil
        update_npc(target,now)
        if crank and target~=crank.site then reset_crank() end
        if screen and World.can_act(player) then draw_actions(screen,target,now) end
    end
    hud:end_frame()
end

local function orient(board, camera, point)
    if not point then visible(board.root,false); return end
    local t, lens = board.root.transform,camera.transform
    local distance = (lens.position-point).magnitude
    t.position, t.rotation = point,lens.rotation
    t.localScale = V.one*math.max(.0035,math.min(.009,distance*.00127))
    visible(board.root,true)
end

local function late_update(now)
    if not actor or not Lifetime.alive(actor.gameObject) then return end
    local taking_photo = photo:is_open() or Camera.IsPhotographMode()
    if tea then
        local cup = tea.cup
        if Lifetime.alive(cup) then
            cup.transform.rotation = Q.Euler(0,actor.rotation.eulerAngles.y,0)
            visible(cup,not taking_photo)
        end
    end
    if crank then
        local t = (now-crank.started)/.82
        if t>=1 or not Lifetime.alive(crank.pivot) then reset_crank()
        else crank.pivot.localRotation = crank.rotation*Q.Euler(0,0,360*(1-(1-t)^2)) end
    end
    local camera = not taking_photo and (title or sugar or current_npc) and Camera.GetCamera() or nil
    if not Lifetime.alive(camera) then
        visible(player_labels.root,false)
        visible(npc_labels.root,false)
        return
    end
    local player_point
    if title or sugar then
        if Lifetime.alive(head) and head~=actor.gameObject.transform then
            player_point = head.position + V(0,.36,0)
        else
            player_point = actor.position + V(0,2.1,0)
        end
    end
    orient(player_labels,camera,player_point)
    local npc_point, npc = nil, current_npc
    if npc and Lifetime.alive(npc.root) then
        local breath = math.sin((now-npc.wave_at)*2.8)
        local scale = npc.scale
        npc.root.localScale = V(scale.x*(1-.008*breath),scale.y*(1+.022*breath),scale.z*(1-.008*breath))
        if Lifetime.alive(npc.arm) and npc.arm_rotation then
            local t = now-npc.wave_at
            local weight = clamp(t/.26) * clamp((1.64-t)/.42)
            npc.arm.localRotation = npc.arm_rotation * Q.Euler(0,0,-breath*2-weight*(67+11*math.sin(t*13)))
        end
        npc_point = Lifetime.alive(npc.head) and npc.head.position+V(0,npc.spec.head_clearance,0)
            or npc.root.position+V(0,2.28,0)
    end
    orient(npc_labels,camera,npc_point)
end

function Start()
    for _, spec in ipairs(Market.sites) do
        local site = { spec=spec, radius=spec.name and Market.npc_radius or (spec.id=="E4Spot08" and 2.6 or 3.1) }
        sites[#sites+1] = site
        if spec.id=="E4WishLeaves" then tree=site end
    end
    photo = Photo.new()
    hud = Hud.new("E4MarketHUD",248,guard)
    player_labels = make_billboard("E4PlayerOverhead",240,102)
    npc_labels = make_billboard("E4NpcOverhead",380,87)
end

function Update()
    if not hud or paused then return end
    local now, focus = U.Time.realtimeSinceStartup, U.Application.isFocused
    if focus then focus_lost_at = nil elseif focused then focus_lost_at = now end
    local frame_gap = last_frame and now-last_frame>1.6
    last_frame, focused = now,focus
    if frame_gap or (focus_lost_at and now-focus_lost_at>.25) then
        if not suspended then quiet(false) end
        suspended = true
        return
    end
    suspended = false
    if now>=next_sample then
        next_sample = now+.10
        guard(update,now)
    end
end

function LateUpdate()
    if hud and not suspended and not paused then guard(late_update,U.Time.realtimeSinceStartup) end
end

function OnApplicationPause(value)
    paused = value
    if paused then quiet(false) end
end

function OnActorDespawned(player)
    if player and player.isLocal then
        quiet(true)
        actor, head, title = nil,nil,nil
    end
end

function OnActorRespawn(player) OnActorDespawned(player) end

function OnDisable() quiet(true) end
function OnDestroy() quiet(true); Lifetime.dispose() end
