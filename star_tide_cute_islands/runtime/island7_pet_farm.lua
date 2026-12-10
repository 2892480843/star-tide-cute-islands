---@displayName 萌宠星光小农场

local Registry = require("config.world_registry")
local Farm = require("modules.island7_pet_farm")
local Link = require("modules.world_interconnect")
local Hud = require("runtime.expansion_hud")
local World = require("runtime.expansion_world")
local Lifetime = require("runtime.lifetime")
local log = require("official.core.logger").create("island-seven-farm")
local U, Actors = CS.UnityEngine, CS.DouyinActorService
local V, Q = U.Vector3, U.Quaternion
local center = Registry.expansion.islands.pet_farm.center
local plots, nests, crops, pets = {}, {}, {}, {}
local material, costume, costume_key, costume_actor, trail, hud, shop
local panel, selected, notice, notice_until, next_sample, next_pickup, next_bind = nil,nil,nil,0,0,0,0

local messages = { clock="服务器时间同步中", profile="存档连接中", coins="星光币不足", fruit="星果数量不足",
    full="请留出背包或星光币空间", occupied="这格田已经播种", already_watered="这格田已浇水",
    not_ripe="星果还没有成熟", pet_required="请先解锁这只萌宠", claim_first="请先取走小窝前的星光币",
    pet_assigned="这只萌宠已派驻其它小窝", same_pet="这只萌宠正在这里驻守", owned="已拥有这款装扮",
    not_owned="请先兑换这款装扮", empty="目前没有可收取星光币" }

local crops_title = {"星莓", "云朵南瓜", "黄金向日葵"}
local function notify(text, now) notice, notice_until = text, now + 2.4 end

local function guard(action, now)
    local ok, reason = pcall(action,now)
    if not ok then
        panel, selected = nil,nil
        log:warnOnce("farm-action",tostring(reason))
        if hud then hud:hide() end
    end
end

local function bind_world()
    for i = 1, Farm.plot_count do
        if not plots[i] then
            local root = World.find(string.format("farm_plot_%02d",i))
            local point = World.child(root,"PlantCenter")
            if point then plots[i] = { point=point, index=i, kind="plot" } end
        end
    end
    for i = 1, Farm.nest_count do
        if not nests[i] then
            local root = World.find(string.format("farm_nest_%02d",i))
            local point = World.child(root,"NestCushion")
            if point then nests[i] = { point=point, index=i, kind="nest", coins={} } end
        end
    end
    if not shop then
        local root = World.find("farm_dessert_house")
        local point = World.child(root,"DessertEntrance")
        if point then shop = { point=point, kind="shop" } end
    end
    for i = 1, #Farm.crops do crops[i] = crops[i] or World.find("farm_crop_display_"..i) end
    local bank = self.transform:Find("farm_pet_templates")
    if bank then
        for _, id in ipairs(Registry.pet_ids) do
            pets[id] = pets[id] or bank:Find(id)
        end
    end
end

local function clone(template, name, point, scale)
    if not template then return end
    local object = U.Object.Instantiate(template.gameObject)
    object.name = name
    object.transform.position = point
    object.transform.rotation = Q.identity
    object.transform.localScale = V.one * scale
    object:SetActive(true)
    return object
end

local function sync_plot(item, row, stamp)
    local crop = row and row.crop
    if item.crop ~= crop or (crop and not Lifetime.alive(item.display)) then
        if Lifetime.alive(item.display) then U.Object.Destroy(item.display) end
        item.crop, item.display = crop,nil
        if crop then
            item.display = clone(crops[crop],"FarmCropVisual_"..item.index,item.point.position,.20)
        end
    end
    if Lifetime.alive(item.display) then
        local t = stamp and row.ripe_at > 0 and math.max(0,math.min(1,1-(row.ripe_at-stamp)/Farm.growth_seconds)) or 0
        item.display.transform.localScale = V.one * (.20 + .57*t)
    end
end

local function coin_position(item, slot)
    return item.point.position + V((slot-1)%5*.27-.54,.17 + .07*math.floor((slot-1)/5),-1.08)
end

local function sync_nest(item, row, stamp)
    local pet = row and row.pet
    if item.pet ~= pet or (pet and not Lifetime.alive(item.display)) then
        if Lifetime.alive(item.display) then U.Object.Destroy(item.display) end
        item.pet, item.display = pet,nil
        if pet then item.display = clone(pets[pet],"FarmPetVisual_"..item.index, item.point.position + V(0,.10,0),.52) end
    end
    local ready = Farm.balance(row,stamp)
    for i=1, math.max(#item.coins,ready) do
        local coin = item.coins[i]
        if i <= ready then
            if not Lifetime.alive(coin) then
                coin = World.primitive("FarmStarCoin_"..item.index.."_"..i,U.PrimitiveType.Cylinder,nil,material.coin,V(.21,.033,.21))
                item.coins[i] = coin
            end
            coin.transform.position = coin_position(item,i)
            coin.transform.rotation = Q.Euler(78,0,(i%2)*18-9)
            if not coin.activeSelf then coin:SetActive(true) end
        elseif Lifetime.alive(coin) and coin.activeSelf then
            coin:SetActive(false)
        end
    end
    return ready
end

local function accessory(name, parent, color, position, size, angle)
    local object = World.primitive(name,U.PrimitiveType.Sphere,parent,color,size)
    object.transform.localPosition = position
    object.transform.localRotation = Q.Euler(0,0,angle or 0)
    return object
end

local function dress(actor, outfit)
    local item = outfit and outfit.head
    if item ~= costume_key or costume_actor ~= actor or (item and not Lifetime.alive(costume)) then
        if Lifetime.alive(costume) then U.Object.Destroy(costume) end
        costume,costume_key,costume_actor = nil,item,actor
        local head = item and actor and actor:GetBoneTransform(U.HumanBodyBones.Head)
        if Lifetime.alive(head) then
            costume = U.GameObject("StarFarmHeadwear_"..item)
            costume.transform:SetParent(head,false)
            costume.transform.localPosition = V(0,.24,0)
            if item == "headwear_cat_ears" then
                accessory("PeachBand",costume.transform,material.peach,V(0,0,0),V(.33,.055,.27),0)
                for _, sign in ipairs({-1,1}) do
                    accessory("CatEar",costume.transform,material.peach,V(sign*.12,.068,.01),V(.10,.16,.09),sign*-19)
                    accessory("EarInset",costume.transform,material.cream,V(sign*.12,.073,.048),V(.05,.098,.035),sign*-19)
                end
            elseif item == "headwear_star_crown" then
                accessory("GoldCrown",costume.transform,material.coin,V(0,.01,0),V(.27,.10,.25),0)
                for i=1,5 do
                    local a = i*math.pi*2/5
                    accessory("CrownGlint",costume.transform,material.cream,V(.108*math.cos(a),.075,.108*math.sin(a)),V(.052,.093,.052),0)
                end
            else
                for i=-1,1 do
                    accessory("CloudPuff",costume.transform,material.cream,V(i*.09,.04+(.03*(1-math.abs(i))),0),V(.17,.133,.24),0)
                end
            end
        end
    end
    local kite = actor and outfit and outfit.trail == "trail_kite_prism" and World.find("StarlightKite")
    local flying = Lifetime.alive(kite) and actor:CanMove() and not actor:IsGrounded()
        and (actor.position-kite.position).sqrMagnitude<4 and actor.velocity.sqrMagnitude>.04
    if flying and not Lifetime.alive(trail) then
        trail = U.GameObject("FarmKitePrismTrail")
        trail.transform:SetParent(kite,false)
        trail.transform.localPosition = V(0,.15,-.75)
        local ribbon = trail:AddComponent(typeof(U.TrailRenderer))
        ribbon.material = material.prism
        ribbon.time,ribbon.startWidth,ribbon.endWidth = .42,.26,0
        ribbon.startColor,ribbon.endColor = U.Color(1,.45,.8,.93),U.Color(.3,.95,1,0)
    elseif not flying and Lifetime.alive(trail) then
        U.Object.Destroy(trail)
        trail=nil
    end
end

local function nearby(actor, target, radius)
    return actor and target and Lifetime.alive(target.point) and (actor.position - target.point.position).sqrMagnitude <= radius*radius
end

local function run(action, index, option, target, now)
    local actor = Actors.GetLocalActor()
    if not World.can_act(actor) or (target and not nearby(actor,target,3.6)) then return end
    local work = World.workshop()
    if not work or not work.CommitExpansionProfile then notify(messages.profile,now); return end
    local stamp = World.server_time()
    local result, reason = work.CommitExpansionProfile(actor,function(profile)
        return Farm.apply(profile,action,index,option,stamp)
    end)
    if not result then notify(messages[reason] or ({dew="星海露珠不足",wind="疾风星券不足"})[reason] or "暂时无法操作",now); return end
    if action == "harvest" then notify(("收获 %s ×%d  星光币 +%d"):format(Registry.expansion.items[result.item].name,result.amount,result.coins),now)
    elseif action == "sow" then notify("已播种 点击浇水",now)
    elseif action == "water" then notify(("已浇水  %d 秒后成熟"):format(result.seconds),now)
    elseif action == "buy" then notify("兑换成功 已装备",now)
    elseif action == "assign" then notify(option == "" and "萌宠已回背包" or "萌宠开始驻守",now)
    elseif result.coins then notify(("收取星光币 +%d"):format(result.coins),now) end
end

local function sketch(screen,title)
    local width = math.min(612,screen.lane_right-screen.lane_left)
    local total = 230
    if width < 186 or screen.bottom-screen.top < total then return end
    local left, top = screen.center - width/2, screen.top + math.max(0,(screen.bottom-screen.top-total)*.28)
    hud:card("FarmPanel",left,top,width,total)
    hud:label("FarmHeader",title,left+14,top+15,math.min(208,width-90),34,23,Hud.ink,Hud.palette.peach)
    hud:button("FarmClose","关闭",left+width-65,top+4,58,56,Hud.peach,function() panel,selected=nil,nil end,"close")
    return left+8,top+64,width-16
end

local function draw_plot(screen,target,data,stamp,profile)
    local row = data.plots and data.plots[tostring(target.index)]
    local title = "第 "..target.index.." 格星果田"
    local x,y,w = sketch(screen,title)
    if not x then return end
    if not row then
        hud:label("FarmInfo","每格播种 5 星光币",x,y,w,36)
        local bw = (w-16)/3
        for i,name in ipairs(crops_title) do
            hud:button("FarmSeed"..i,name,x+(i-1)*(bw+8),y+42,bw,56,Hud.mint,function(now) run("sow",target.index,i,target,now) end)
        end
    elseif row.ripe_at == 0 then
        hud:label("FarmInfo",Farm.crops[row.crop].name.." 等待浇水",x,y,w,42)
        local half = (w-8)/2
        hud:button("FarmWater","清水 45 秒",x,y+49,half,56,Hud.mint,function(now) run("water",target.index,nil,target,now) end)
        local dew = Link.quantity(profile,"link_star_dew")
        hud:button("FarmDew",("星海露珠 %d"):format(dew),x+half+8,y+49,half,56,dew>0 and Hud.gold or Hud.muted,
            function(now) run("water",target.index,"dew",target,now) end)
    elseif stamp and stamp >= row.ripe_at then
        hud:label("FarmInfo",Farm.crops[row.crop].name..(row.link_dew and " 已成熟 · 双倍收获" or " 已成熟"),x,y,w,42)
        hud:button("FarmHarvest","收获",x,y+49,w,56,Hud.gold,function(now) run("harvest",target.index,nil,target,now) end)
    else
        local wait = stamp and ("还需 %d 秒"):format(math.max(0,row.ripe_at-stamp)) or messages.clock
        hud:label("FarmInfo",Farm.crops[row.crop].name.."  "..wait,x,y,w,56)
    end
end

local function draw_nest(screen,target,profile,data,stamp)
    local nest = data.nests and data.nests[tostring(target.index)]
    local x,y,w = sketch(screen,"萌宠小窝 "..target.index)
    if not x then return end
    if nest then
        local ready = Farm.balance(nest,stamp)
        local seconds = stamp and (Farm.coin_seconds - math.max(0,stamp-nest.at)%Farm.coin_seconds) or 0
        local next_text = ready == Farm.coin_limit and "已集满" or ("下枚 %d 秒"):format(seconds)
        hud:label("FarmInfo",("%s  %d 枚  %s"):format(Registry.items[nest.pet].name,ready,next_text),x,y,w,41)
        local bw=(w-8)/2
        hud:button("FarmCollectNest","收取小窝",x,y+48,bw,56,Hud.gold,function(now) run("collect_nest",target.index,nil,target,now) end)
        hud:button("FarmRecallPet","召回萌宠",x+bw+8,y+48,bw,56,Hud.peach,function(now) run("assign",target.index,"",target,now) end)
        return
    end
    local available = {}
    for _,id in ipairs(Registry.pet_ids) do
        if profile.pets[id] and profile.pets[id].owned then available[#available+1] = id end
    end
    if #available == 0 then hud:label("FarmInfo","先在抓娃娃机解锁萌宠",x,y,w,56); return end
    local bw=(w-16)/3
    for i,id in ipairs(available) do
        local col,row=(i-1)%3,math.floor((i-1)/3)
        hud:button("FarmPet"..i,Registry.items[id].name,x+col*(bw+8),y+row*61,bw,56,Hud.mint,
            function(now) run("assign",target.index,id,target,now) end)
    end
end

local function draw_shop(screen,target,data)
    local offer = selected and Farm.offers[selected]
    local title = offer and Registry.expansion.items[offer.id].name or "猫猫甜品屋"
    local x,y,w = sketch(screen,title)
    if not x then return end
    local bw=(w-16)/3
    if not offer then
        for i,row in ipairs(Farm.offers) do
            local col,line=(i-1)%3,math.floor((i-1)/3)
            local owned=(data.owned or {})[row.id]
            hud:button("FarmOffer"..i,Registry.expansion.items[row.id].name,x+col*(bw+8),y+line*61,bw,56,
                owned and Hud.mint or Hud.gold,function() selected=i end)
        end
        return
    end
    local own = (data.owned or {})[offer.id]
    local equipped = (data.outfit or {})[offer.slot] == offer.id
    local crop = Farm.crops[offer.crop]
    hud:label("FarmInfo",own and (equipped and "已装备" or "已收藏") or ("%d 星光币 或 %s ×%d"):format(offer.coins,crop.name,offer.fruit),x,y,w,36)
    hud:button("FarmShopBack","返回",x,y+43,bw,56,Hud.peach,function() selected=nil end)
    if own then
        hud:button("FarmEquip",equipped and "收起" or "装备",x+bw+8,y+43,bw*2+8,56,Hud.mint,
            function(now) run("equip",selected,nil,target,now) end)
    else
        hud:button("FarmPayCoins","星光币兑换",x+bw+8,y+43,bw,56,Hud.gold,function(now) run("buy",selected,"coins",target,now) end)
        hud:button("FarmPayFruit","星果兑换",x+2*(bw+8),y+43,bw,56,Hud.mint,function(now) run("buy",selected,"fruit",target,now) end)
        hud:button("FarmPayWind",("疾风星券 ×%d"):format(Link.offer_tickets(offer.slot)),x,y+103,w,56,Hud.gold,
            function(now) run("buy",selected,"wind",target,now) end)
    end
end

local function active_site(actor)
    if nearby(actor,shop,3.6) then return shop end
    local best,target = 3.25^2
    for _,list in ipairs({plots,nests}) do
        for _,spot in pairs(list) do
            if Lifetime.alive(spot.point) then
                local d=(actor.position-spot.point.position).sqrMagnitude
                if d < best then best,target=d,spot end
            end
        end
    end
    return target
end

local function render(now)
    local screen = hud:begin_frame()
    local actor = Actors.GetLocalActor()
    local workshop = actor and World.workshop()
    local profile = workshop and workshop.GetExpansionProfile and workshop.GetExpansionProfile(actor)
    local data = profile and profile.island7_farm or {}
    dress(actor,data.outfit)
    local p = actor and actor.position
    if not screen or not p or (p.x-center.x)^2+(p.z-center.z)^2 > 48^2 or math.abs(p.y-center.y)>9 then
        panel,selected=nil,nil
        hud:end_frame()
        return
    end
    if now >= next_bind then next_bind=now+1; bind_world() end
    local stamp = World.server_time()
    for i,plot in pairs(plots) do sync_plot(plot,data.plots and data.plots[tostring(i)],stamp) end
    local available, total = World.can_act(actor),0
    for i,nest in pairs(nests) do
        local ready=sync_nest(nest,data.nests and data.nests[tostring(i)],stamp)
        total=total+ready
        if available and ready>0 and not panel and now >= next_pickup
            and (p - coin_position(nest,1)).sqrMagnitude < .75^2 then
            next_pickup=now+.65
            run("collect_one",i,nil,nest,now)
        end
    end
    if available then
        local site = active_site(actor)
        if panel and panel ~= site then panel,selected=nil,nil end
        if not profile then
            hud:label("FarmLoading",messages.profile,screen.center-100,screen.bottom-56,200,56)
        elseif panel then
            if panel.kind=="plot" then draw_plot(screen,panel,data,stamp,profile)
            elseif panel.kind=="nest" then draw_nest(screen,panel,profile,data,stamp)
            else draw_shop(screen,panel,data) end
        elseif site then
            local titles={ plot="查看星果田", nest="萌宠星光小窝", shop="猫猫甜品屋" }
            hud:button("FarmOpen",titles[site.kind],screen.center-101,screen.bottom-56,202,56,Hud.mint,function()
                if nearby(Actors.GetLocalActor(),site,3.6) then panel=site end
            end)
        end
        if profile and not panel and total>0 and screen.top+124<screen.height*.55 then
            hud:button("FarmCollectAll",("全部收取 %d"):format(total),screen.right-136,screen.top+62,136,56,Hud.mint,
                function(t) run("collect_all",nil,nil,nil,t) end)
        end
    else
        panel,selected=nil,nil
    end
    if notice and now<notice_until then
        local w=math.min(310,screen.lane_right-screen.lane_left)
        hud:label("FarmNotice",notice,screen.center-w/2,screen.bottom-112,w,44)
    end
    hud:end_frame()
end

function Start()
    hud=Hud.new("IslandSevenHUD",258,guard)
    material={coin=World.material(U.Color(1,.74,.26,1)),peach=World.material(U.Color(.99,.47,.69,1)),
        cream=World.material(U.Color(1,.96,.84,1)),prism=World.material(U.Color(1,.58,.84,.85))}
    bind_world()
end

function Update()
    local now=U.Time.realtimeSinceStartup
    if hud and now>=next_sample then
        next_sample=now+.18
        guard(render,now)
    end
end

function OnDisable()
    panel,selected=nil,nil
    if hud then hud:hide() end
end

function OnActorDespawned(actor)
    if actor and actor.isLocal then OnDisable(); dress(nil,nil) end
end

function OnDestroy()
    OnDisable()
    dress(nil,nil)
    for _,list in ipairs({plots,nests}) do
        for _,site in pairs(list) do
            if Lifetime.alive(site.display) then U.Object.Destroy(site.display) end
            for _,coin in ipairs(site.coins or {}) do if Lifetime.alive(coin) then U.Object.Destroy(coin) end end
        end
    end
    Lifetime.dispose()
end
