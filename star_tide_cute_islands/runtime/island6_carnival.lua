---@displayName 糖果星光游乐场
---@start
---@varSync e3ArenaLedger:string
---@hidden
---@end

local Carnival = require("modules.island6_carnival")
local Link = require("modules.world_interconnect")
local Manifest = require("config.asset_manifest")
local Registry = require("config.world_registry")
local Hud = require("runtime.expansion_hud")
local World = require("runtime.expansion_world")
local Control = require("runtime.expansion_ride_control")
local Audio = require("runtime.carnival_audio")
local Lifetime = require("runtime.lifetime")
local log = require("official.core.logger").create("island-six-carnival")
local U = CS.UnityEngine
local Actors, Players, Net = CS.DouyinActorService, CS.DouyinPlayerService, CS.DouyinNetService
local V, Q = U.Vector3, U.Quaternion
local region = Registry.expansion.islands.carnival.center
local course, train, station, platform, arena, entry, piano, wind, tail, bump_sound, spark_material
local hud, controls, trip, pending, cleanup, state, wire, was_owner
local hall = { cars={}, seats={}, keys={}, contacts={}, sparks={}, pitch_list={} }
local next_bind, next_room, next_key, last_physics, next_sync, next_ping = 0,0,0,0,0,0
local next_clock, sampled, sampled_at, prior_focused, focus_lost_at = 0,nil,nil,nil,nil
local notice, notice_until, serial, piano_plays, impacts = nil,0,0,0,0
local dark_spark = U.Color(1,.81,.32,1)
local rainbow = { U.Color(1,.43,.75,1), U.Color(.98,.56,.38,1), U.Color(1,.83,.31,1),
    U.Color(.40,.96,.63,1), U.Color(.34,.87,1,1), U.Color(.56,.57,1,1), U.Color(.82,.52,.93,1) }

local function note(text, now) notice,notice_until=text,now+2.5 end
local function has_room()
    return e3ArenaLedger ~= nil and self:IsSpawned() and Net.isNetworkSettled
end
local function leader()
    if has_room() then return self:HasOwnership() end
    return World.preview()
end

local function clock(now)
    if not has_room() then return World.preview() and now+10 or nil end
    if now>=next_clock then
        next_clock=now+.16
        local stamp=World.server_time()
        if not stamp then sampled,sampled_at=nil,nil
        elseif stamp~=sampled then sampled,sampled_at=stamp,now end
    end
    if sampled and now-sampled_at<3 then return sampled+math.min(.999,math.max(0,now-sampled_at)) end
end

local function get_player_id(actor)
    local player=Players.GetLocalPlayer()
    return player and player.playerID or (World.preview() and actor.actorID)
end

local function position_near(actor,target,radius)
    return actor and Lifetime.alive(target) and (actor.position-target.position).sqrMagnitude<=radius*radius
end

local function read_state()
    if not has_room() then return Carnival.new_arena() end
    local value=e3ArenaLedger:GetValue()
    if type(value)~="string" or #value==0 or #value>12000 then return Carnival.new_arena() end
    local ok, decoded=pcall(dkjson.decode,value)
    if not ok or type(decoded)~="table" or type(decoded.cars)~="table" or #decoded.cars~=4
        or type(decoded.riders)~="table" or type(decoded.run)~="number" or type(decoded.impact)~="number" then
        return Carnival.new_arena()
    end
    for _, car in ipairs(decoded.cars) do
        if type(car)~="table" or type(car.x)~="number" or type(car.z)~="number"
            or type(car.vx)~="number" or type(car.vz)~="number" or type(car.yaw)~="number" then
            return Carnival.new_arena()
        end
    end
    return decoded
end

local function publish(now)
    if not has_room() or not self:HasOwnership() then return end
    local value=dkjson.encode(state)
    if value~=wire then
        e3ArenaLedger:SetValue(value)
        wire=value
    end
    next_sync=now+.10
end

local function membership(pid)
    if not state then return end
    local rider=state.riders[tostring(pid)]
    if rider then return rider,"coaster",rider.seat end
    for i,car in ipairs(state.cars) do
        if car.player==pid then return car,"bumper",i end
    end
end

function HandleCarnivalRequest(action,pid,ticket,x,z)
    if not leader() or type(pid)~="number" or not math.tointeger(pid) or pid<0 or pid>2147483647
        or type(ticket)~="string" or #ticket<1 or #ticket>56 or not ticket:match("^[%w%.]+$") then return end
    local now=U.Time.realtimeSinceStartup
    local stamp=clock(now)
    if not stamp then return end
    state=state or read_state()
    local member,kind=membership(pid)
    if member then
        if member.ticket~=ticket then return end
        if action=="leave" then
            if kind=="coaster" then
                state.riders[tostring(pid)]=nil
                if next(state.riders)==nil then state.run=0 end
            else member.player,member.ticket,member.input_x,member.input_z=nil,nil,0,0 end
            publish(now)
        elseif action=="keep" then
            member.expires=stamp+Carnival.lease_seconds
            if kind=="bumper" then member.input_x,member.input_z=Carnival.direction(x,z) end
        end
        return
    end
    if action~="coaster" and action~="bumper" then return end
    local player=Players.GetPlayer(pid)
    local actor=player and player:GetActor() or (not has_room() and Actors.GetLocalActor())
    if action=="coaster" then
        if not position_near(actor,platform,5.7) or (state.run>0 and stamp>=state.run) then return end
        local used={}
        for _,rider in pairs(state.riders) do used[rider.seat]=true end
        for i=1,3 do
            if not used[i] then
                if state.run==0 then state.run=stamp+Carnival.board_seconds end
                state.riders[tostring(pid)]={ticket=ticket,seat=i,expires=stamp+Carnival.lease_seconds}
                publish(now)
                return
            end
        end
    elseif position_near(actor,entry,7.2) then
        for _,car in ipairs(state.cars) do
            if not car.player then
                car.player,car.ticket,car.expires=pid,ticket,stamp+Carnival.lease_seconds
                publish(now)
                return
            end
        end
    end
end

local function request(action,pid,ticket,x,z)
    if not pid then return end
    if has_room() and not self:HasOwnership() then
        self:SendMessageToOwner("HandleCarnivalRequest",action,pid,ticket,x or 0,z or 0)
    else
        HandleCarnivalRequest(action,pid,ticket,x or 0,z or 0)
    end
end

local function begin(kind,now)
    local actor=Actors.GetLocalActor()
    if not World.can_act(actor) or trip or pending or cleanup then return end
    if not clock(now) then note("房间时间同步中",now); return end
    if kind=="coaster" and state and state.run>0 and clock(now)>=state.run then
        note("列车巡游中 请等它回站",now)
        return
    end
    local pid=get_player_id(actor)
    if not pid then note("玩家正在连接",now); return end
    serial=serial+1
    local ticket=string.format("%d.%d.%d",pid,math.floor(now*100),serial)
    pending={actor=actor,kind=kind,pid=pid,ticket=ticket,deadline=now+2.9}
    request(kind,pid,ticket)
end

local function stop_audio()
    if Lifetime.alive(wind) then wind:Stop() end
    if Lifetime.alive(tail) then tail.emitting=false; tail:Clear() end
end

local function coaster_reward(actor)
    local host=World.workshop()
    if host and host.CommitExpansionProfile then
        host.CommitExpansionProfile(actor,function(profile)
            if profile.island6_coaster_completed then return end
            profile.island6_coaster_completed=true
            return true
        end)
    end
end

local function leave(now,completed,departed)
    local record=trip or pending
    trip,pending=nil,nil
    local landing
    if record and not departed then landing=record.landing end
    if controls and controls.rider then
        local actor=controls.rider.actor
        if not controls:RestorePlayerControl(actor,landing) then cleanup={actor=actor,landing=landing} end
    end
    stop_audio()
    if hud then hud:hide() end
    if record then
        if Lifetime.alive(record.ribbon) then pcall(U.Object.Destroy,record.ribbon) end
        pcall(request,"leave",record.pid,record.ticket)
        if completed then
            pcall(coaster_reward,record.actor)
            note("全程巡游完成 已返回站台",now)
        end
    end
end

local function guard(action,now)
    local ok,reason=pcall(action,now)
    if not ok then
        pcall(leave,now)
        log:warnOnce("carnival-runtime",tostring(reason))
    end
end

local function make_key(node,i)
    local renderers=node.gameObject:GetComponentsInChildren(typeof(U.Renderer))
    if renderers.Length==0 then return end
    local bounds=renderers[0].bounds
    for idx=1,renderers.Length-1 do bounds:Encapsulate(renderers[idx].bounds) end
    local p,s=bounds.center,bounds.size
    local sensor=Lifetime.keep(U.GameObject("CarnivalPianoSensor_"..i))
    sensor.transform.position=V(p.x,piano.position.y+.47,p.z)
    local box=sensor:AddComponent(typeof(U.BoxCollider))
    box.isTrigger=true
    box.size=V(math.max(.21,s.x*.87),1.26,math.max(.5,s.z*.85))
    local source=Audio.source(sensor,1)
    local color=World.material(rainbow[(i-1)%#rainbow+1])
    local glow=Lifetime.keep(World.primitive("CarnivalPianoGlow_"..i,U.PrimitiveType.Cylinder,sensor.transform,color,V(.15,.54,.15)))
    glow.transform.position=V(p.x,bounds.max.y+.58,p.z)
    glow:SetActive(false)
    return {node=node,box=box,base=node.localPosition,source=source,glow=glow,hit=0}
end

local function piano_walkway()
    local floor=Lifetime.keep(U.GameObject("CarnivalPianoWalkway"))
    floor.transform.position=piano.position
    floor.transform.rotation=piano.rotation
    -- Low front risers lead to the key tops without blocking the main path.
    for _,step in ipairs({{.13,-2.60,.45},{.26,-2.16,.45},{.43,-.30,3.25}}) do
        local box=floor:AddComponent(typeof(U.BoxCollider))
        box.center=V(0,step[1]/2,step[2])
        box.size=V(9.66,step[1],step[3])
    end
    return floor
end

local function piano_score()
    local board=Hud.new("CarnivalPianoScoreBoard",0,guard,true,hud)
    local transform=board.root.transform
    transform.position=piano:TransformPoint(V(6.5,1.85,-.55))
    transform.rotation=piano.rotation
    transform.localScale=V.one*.006
    transform.sizeDelta=U.Vector2(317,108)
    board:card("ScoreFace",0,0,317,108)
    board:label("ScoreName","小星星",10,6,297,32,24,Hud.ink,Hud.palette.mint)
    board:label("ScoreNotesFirst","1 1 5 5 6 6 5",10,40,297,27,20,Hud.ink,U.Color.clear)
    board:label("ScoreNotesSecond","4 4 3 3 2 2 1",10,70,297,27,20,Hud.ink,U.Color.clear)
    board:end_frame()
    return board
end

local function piano_ready()
    if not Lifetime.alive(piano) then piano=World.find("carnival_floor_piano") end
    if not piano then return end
    hall.piano_floor = hall.piano_floor or piano_walkway()
    hall.score = hall.score or piano_score()
    for i,rule in ipairs(Manifest.expansion.model_bindings.starlight_floor_piano.keys) do
        if not hall.keys[i] then
            local key=World.child(piano,rule.node)
            if key then hall.keys[i]=make_key(key,i) end
        end
    end
end

local function score_near(actor, radius)
    return actor and Lifetime.alive(piano)
        and (actor.position-piano:TransformPoint(V(6.5,0,-.55))).sqrMagnitude <= radius^2
end

local function sound_key(index, now, encore)
    local key = hall.keys[index]
    if not key then return end
    key.hit=now
    key.glow:SetActive(true)
    piano_plays=piano_plays+1
    local pitch=2^(Carnival.notes[index]/12)
    hall.pitch_list[index]=pitch
    if encore and not hall.song_source then
        hall.song_source = Audio.source(Lifetime.keep(U.GameObject("IslandSixStarlightScore")),0)
    end
    Audio.play(encore and hall.song_source or key.source,"piano",pitch,encore and .49 or .67)
    if encore then
        local link = Link.controller()
        if link and link.EmitInterconnectNote then link.EmitInterconnectNote(key.glow.transform.position,index) end
    end
end

function ReceiveInterconnectSong(player_id, stamp)
    local now=U.Time.realtimeSinceStartup
    if not has_room() or type(player_id)~="number" or not math.tointeger(player_id)
        or player_id<0 or player_id>2147483647 or type(stamp)~="number" or stamp~=stamp then return end
    local shared_time=clock(now)
    local player=Players.GetPlayer(player_id)
    if not shared_time or not score_near(player and player:GetActor(),7)
        or shared_time<stamp-1 or shared_time>=stamp+Registry.interconnect.song_seconds
        or hall.song_start and stamp<hall.song_start+Registry.interconnect.song_seconds then return end
    hall.song_start,hall.song_beat=stamp,nil
end

local function offer_melody(now)
    local actor=Actors.GetLocalActor()
    if trip or pending or cleanup or not World.can_act(actor) or not actor:IsGrounded() or not score_near(actor,3.7) then return end
    local stamp=clock(now)
    if not stamp then return note("房间同步中",now) end
    if hall.song_start and stamp<hall.song_start+Registry.interconnect.song_seconds then return note("星空演奏进行中",now) end
    local workshop=World.workshop()
    if not workshop or not workshop.CommitExpansionProfile then return end
    local coins,reason=workshop.CommitExpansionProfile(actor,Link.redeem_song)
    if not coins then
        return note(reason=="melody" and "需要 1 枚音律星片" or (reason=="full" and "星光币已满" or "存档同步中"),now)
    end
    hall.song_start,hall.song_beat=stamp,nil
    if has_room() then
        local id=get_player_id(actor)
        if id then self:SendMessageToOthers("ReceiveInterconnectSong",id,stamp) end
    end
    note(("星空自动演奏  星光币 +%d"):format(coins),now)
end

local function piano_actor(actor, now)
    if not actor or not actor.gameObject or not position_near(actor,piano,10) then
        if actor then hall.contacts[actor.actorID]=nil end
        return
    end
    local id=actor.actorID or 0
    local p=actor.position+V(0,.12,0)
    local current
    for i=#Carnival.notes,1,-1 do
        local key=hall.keys[i]
        if key and key.box.bounds:Contains(p) then current=i; break end
    end
    if current and current~=hall.contacts[id] then
        sound_key(current,now,false)
        if actor.isLocal then
            local workshop=World.workshop()
            if workshop and workshop.CommitExpansionProfile then
                workshop.CommitExpansionProfile(actor,function(profile) return Link.mark(profile,"piano") end)
            end
        end
    end
    hall.contacts[id]=current
end

local function play_piano(actor,now,stamp)
    if stamp and hall.song_start then
        local beat,key=Link.song_note(stamp-hall.song_start)
        if beat and hall.song_beat~=beat then
            hall.song_beat=beat
            if key>0 then sound_key(key,now,true) end
        end
    end
    if now>=next_key then
        next_key=now+.05
        local actors=Actors.GetActors()
        local scanned=pcall(function()
            for i=0,actors.Length-1 do piano_actor(actors[i],now) end
        end)
        if not scanned then piano_actor(actor,now) end
    end
    for _,key in pairs(hall.keys) do
        if key.hit>0 then
            local age=now-key.hit
            key.node.localPosition=key.base-V(0,.13*math.max(0,1-age/.26),0)
            if age>.42 then key.hit=0; key.glow:SetActive(false) end
        end
    end
end

local function bind_scene()
    station=station or World.find("carnival_coaster_station")
    train=train or World.find("carnival_coaster_train")
    platform=platform or World.child(station,"PlatformBoarding")
    local ring=World.find("carnival_bumper_arena")
    arena=arena or World.child(ring,"ArenaCenter")
    entry=entry or World.child(ring,"ArenaEntry")
    for i=1,4 do
        if not hall.cars[i] then
            local root=World.find(string.format("carnival_bumper_car_%02d",i))
            local seat=World.child(root,"BumperDriverSeat")
            if seat then hall.cars[i]={root=root,seat=seat,impact=0} end
        end
    end
    if not course then
        local points={}
        for i=1,19 do
            local p=World.find(string.format("coaster_waypoint_%02d",i))
            if not p then return end
            points[#points+1]=p.position
        end
        course=Carnival.course(points)
    end
    if train and not wind then
        for i,name in ipairs({"Seat_Lead","Seat_Middle","Seat_Tail"}) do hall.seats[i]=World.child(train,name) end
        local emitter=Lifetime.keep(U.GameObject("E3CoasterEffects"))
        emitter.transform:SetParent(train,false)
        emitter.transform.localPosition=V(0,1,-3.3)
        wind=Audio.source(emitter,0)
        local ribbon=emitter:AddComponent(typeof(U.TrailRenderer))
        ribbon.material=spark_material
        ribbon.time,ribbon.startWidth,ribbon.endWidth=.35,.22,0
        ribbon.startColor,ribbon.endColor=U.Color(1,.67,.42,.9),U.Color(1,.3,.8,0)
        ribbon.emitting=false
        tail=ribbon
    end
    piano_ready()
end

local function sparkle(position,now)
    if not bump_sound then
        local emitter=Lifetime.keep(U.GameObject("CarnivalBumperImpactAudio"))
        bump_sound=Audio.source(emitter,1)
    end
    bump_sound.transform.position=position
    Audio.play(bump_sound,"bump",1,.48)
    for i=1,5 do
        local index=(impacts*5+i-1)%15+1
        local spark=hall.sparks[index]
        if not spark then
            local object=Lifetime.keep(World.primitive("CarnivalCollisionSpark",U.PrimitiveType.Cube,nil,spark_material,V(.135,.135,.135)))
            spark={object=object}
            hall.sparks[index]=spark
        end
        local angle=i*math.pi*2/5
        spark.position,spark.velocity,spark.ended=position+V(0,.72,0),V(math.sin(angle)*2.2,2,math.cos(angle)*2.2),now+.38
        spark.object.transform.position=spark.position
        spark.object.transform.rotation=Q.Euler(45,i*35,33)
        spark.object:SetActive(true)
    end
    impacts=impacts+1
end

local function room_update(now,stamp)
    local owns=leader()
    if not state or was_owner~=owns then state,was_owner=read_state(),owns end
    if now<next_room then return end
    next_room=now+.05
    if owns then
        Carnival.step(state,last_physics>0 and now-last_physics or .05,stamp)
        last_physics=now
        if now>=next_sync then publish(now) end
    elseif has_room() then
        local value=e3ArenaLedger:GetValue()
        if value~=wire then state,wire=read_state(),value end
    end
end

local function drive(now,dt)
    if not arena or not state then return end
    local base=arena.position
    for i,data in ipairs(state.cars) do
        local car=hall.cars[i]
        if car and Lifetime.alive(car.root) then
            local target=V(base.x+data.x,base.y+.025,base.z+data.z)
            local alpha=math.min(1,dt*12)
            car.root.position=V.Lerp(car.root.position,target,alpha)
            car.root.rotation=Q.Slerp(car.root.rotation,Q.Euler(0,data.yaw,0),alpha)
            if data.impact~=car.impact then
                car.impact=data.impact
                if data.impact>(hall.last_impact or 0) then
                    hall.last_impact=data.impact
                    sparkle(car.root.position,now)
                end
            end
        end
    end
    for _,spark in pairs(hall.sparks) do
        if spark.object.activeSelf then
            local left = spark.ended-now
            if left<=0 then spark.object:SetActive(false)
            else spark.object.transform.position=spark.position+spark.velocity*(.38-left) end
        end
    end
end

local function apply_trail_skin(record,speed)
    if not record or record.kind~="bumper" then return end
    local work=World.workshop()
    local profile=work and work.GetExpansionProfile and work.GetExpansionProfile(record.actor)
    local farm=profile and profile.island7_farm
    local active=farm and farm.outfit and farm.outfit.trail=="trail_kart_prism" and speed>.3
    if active and not record.ribbon then
        local model=hall.cars[record.seat].root
        local obj=U.GameObject("FarmKartPrismTrail")
        obj.transform:SetParent(model,false)
        obj.transform.localPosition=V(0,.45,-1.05)
        record.ribbon=obj
        local renderer=obj:AddComponent(typeof(U.TrailRenderer))
        renderer.material=spark_material
        renderer.time,renderer.startWidth,renderer.endWidth=.36,.25,0
        renderer.startColor,renderer.endColor=U.Color(1,.45,.8,.95),U.Color(.3,.95,1,0)
    elseif not active and record.ribbon then
        U.Object.Destroy(record.ribbon)
        record.ribbon=nil
    end
end

local function ride_update(actor,stamp,now)
    if pending then
        local record=pending
        local member,kind,seat=membership(record.pid)
        if actor~=record.actor or not World.can_act(actor) or now>=record.deadline then
            leave(now,nil,actor~=record.actor)
            note("座位暂不可用 请再试",now)
        elseif member and member.ticket==record.ticket and kind==record.kind then
            record.seat,record.start=seat,state.run
            if kind=="coaster" and Lifetime.alive(platform) then
                record.landing=platform.position+V(0,.22,0)
            elseif Lifetime.alive(entry) then record.landing=entry.position+V(0,.24,-1.5) end
            trip,pending=record,nil
            local anchor=kind=="coaster" and hall.seats[seat] or (hall.cars[seat] and hall.cars[seat].seat)
            if not controls:lock(actor,anchor) then leave(now); return end
            if kind=="coaster" then controls:open_camera() end
            next_ping=0
        end
    end
    if not trip then return end
    local record=trip
    if actor~=record.actor or not Lifetime.alive(actor.gameObject) then leave(now,nil,true); return end
    if record.kind=="coaster" and stamp>=record.start+Carnival.ride_seconds then leave(now,true); return end
    local member=membership(record.pid)
    if not member or member.ticket~=record.ticket then leave(now); return end
    if record.kind=="bumper" then apply_trail_skin(record,math.sqrt(member.vx^2+member.vz^2)) end
    if now>=next_ping then
        next_ping=now+(record.kind=="bumper" and .10 or .56)
        request("keep",record.pid,record.ticket,record.dx,record.dz)
    end
end

local function render(actor,stamp,now)
    local screen=hud:begin_frame()
    if not screen then hud:end_frame(); return end
    local lane = screen.lane_right-screen.lane_left
    local middle = (screen.lane_left+screen.lane_right)/2
    if trip then
        if trip.kind=="coaster" and controls.photo then
            hud:button("CoasterBackFromPhoto","退出留影",screen.left,screen.top,116,56,Hud.peach,
                function() controls:stop_photo() end,"close")
        else
            local x=screen.right-106
            hud:button("CarnivalExit","下车",x,screen.top,106,56,Hud.peach,function(t) leave(t) end,"close")
            if trip.kind=="coaster" then
                hud:button("CoasterCleanPhoto","纯净留影",x-134,screen.top,125,56,Hud.peach,function() controls:photograph(hud.root) end)
                local rest=math.max(0,math.ceil(trip.start+Carnival.ride_seconds-stamp))
                hud:label("CoasterRideTime",("巡游还剩 %d 秒"):format(rest),screen.center-95,screen.top+62,190,38,21)
            else
                local w=56
                local columns=lane>=4*w+9 and 4 or 2
                local x0=middle-(columns*w+(columns-1)*3)/2
                local y=screen.bottom-56
                for i,key in ipairs({"left","forward","back","right"}) do
                    local column,row=(i-1)%columns,math.floor((i-1)/columns)
                    hud:button("Bumper_"..key,({"左","前","后","右"})[i],x0+column*(w+3),y-row*59,w,56,Hud.mint)
                end
                local keys=U.KeyCode
                local left=hud:held("Bumper_left",keys.A,keys.LeftArrow) and 1 or 0
                local right=hud:held("Bumper_right",keys.D,keys.RightArrow) and 1 or 0
                local forward=hud:held("Bumper_forward",keys.W,keys.UpArrow) and 1 or 0
                local back=hud:held("Bumper_back",keys.S,keys.DownArrow) and 1 or 0
                trip.dx,trip.dz=Carnival.direction(right-left,forward-back)
            end
        end
    elseif pending then
        local w=math.min(192,lane)
        hud:label("CarnivalWaiting","正在确认座位",middle-w/2,screen.bottom-57,w,56)
    elseif World.can_act(actor) then
        local w=math.min(260,lane)
        local x,y=middle-w/2,screen.bottom-56
        if position_near(actor,platform,5.7) then
            hud:button("CarnivalBoardCoaster","乘坐过山车",x,y,w,56,Hud.mint,function(t) begin("coaster",t) end)
        elseif position_near(actor,entry,7.2) then
            hud:button("CarnivalBoardBumper","驾驶碰碰车",x,y,w,56,Hud.mint,function(t) begin("bumper",t) end)
        elseif score_near(actor,3.7) then
            local w=math.min(280,screen.lane_right-screen.lane_left)
            hud:button("CarnivalOfferMelody","投入 1 枚音律星片",screen.center-w/2,y,w,56,Hud.gold,offer_melody)
        elseif position_near(actor,piano,7.6) then
            local w=math.min(536,screen.lane_right-screen.lane_left)
            hud:label("CarnivalPianoScore","小星星   1 1 5 5 6 6 5   4 4 3 3 2 2 1",screen.center-w/2,y,w,56,23)
        end
    end
    if notice and now<notice_until and not controls.photo then
        local w=math.min(290,screen.lane_right-screen.lane_left)
        hud:label("CarnivalNotice",notice,screen.center-w/2,screen.bottom-114,w,42)
    end
    hud:end_frame()
end

local function update(now)
    if not hud or not controls then return end
    local actor=Actors.GetLocalActor()
    if cleanup and controls:RestorePlayerControl(cleanup.actor,cleanup.landing) then cleanup=nil end
    local p=actor and actor.position
    local near=p and (p.x-region.x)^2+(p.z-region.z)^2<=53^2 and math.abs(p.y-region.y)<32
    if not near and not trip and not pending and not state then hud:hide(); return end
    if now>=next_bind and near then next_bind=now+1; bind_scene() end
    local dt=math.min(.1,math.max(0,now-(hall.last or now)))
    hall.last=now
    local stamp=clock(now)
    if stamp then
        room_update(now,stamp)
        ride_update(actor,stamp,now)
        if near or trip then drive(now,dt) end
        if (near or trip) and course and Lifetime.alive(train) then
            local elapsed=state.run>0 and stamp-state.run or 0
            local p0,ahead,speed=Carnival.ride_pose(course,elapsed)
            local at,to=V(p0.x,p0.y,p0.z),V(ahead.x,ahead.y,ahead.z)
            train.position=at
            train.rotation=Q.LookRotation(to-at,V.up)
            if trip and trip.kind=="coaster" then
                controls:camera_pose(at,to,speed)
                if elapsed>=0 and Lifetime.alive(tail) then
                    tail.emitting=true
                    tail.startWidth=.10+speed*.038
                    Audio.wind(wind,speed)
                end
            end
        end
    elseif trip or pending then
        leave(now)
        note("房间同步中 已返回",now)
    end
    local focused=U.Application.isFocused
    if focused then focus_lost_at=nil elseif prior_focused then focus_lost_at=now end
    prior_focused=focused
    if trip or pending then
        if (focus_lost_at and now-focus_lost_at>.4) or dt==0 and not actor then leave(now) end
        if U.Input.GetKeyDown(U.KeyCode.Escape) then
            if controls.photo then controls:stop_photo() else leave(now) end
        end
    end
    if Lifetime.alive(piano) and near then play_piano(actor,now,stamp) end
    render(actor,stamp,now)
end

function Start()
    controls=Control.new()
    hud=Hud.new("IslandSixHUD",272,guard)
    spark_material=World.material(dark_spark)
    bind_scene()
    local ok,why=pcall(Audio.warm)
    if not ok then log:warnOnce("carnival-audio",tostring(why)) end
end

function Update() guard(update,U.Time.realtimeSinceStartup) end
function LateUpdate()
    if not trip then return end
    local ok, aligned=pcall(controls.follow,controls)
    if not ok or not aligned then leave(U.Time.realtimeSinceStartup) end
end
function OnActorDespawned(actor)
    if actor then hall.contacts[actor.actorID]=nil end
    if (trip and trip.actor==actor) or (pending and pending.actor==actor) then leave(U.Time.realtimeSinceStartup,nil,true) end
end
function OnApplicationPause(paused) if paused then leave(U.Time.realtimeSinceStartup) end end
function OnDisable()
    leave(U.Time.realtimeSinceStartup)
    if cleanup and controls then controls:RestorePlayerControl(cleanup.actor,cleanup.landing) end
end
function OnDestroy() OnDisable(); Lifetime.dispose() end

function GetCarnivalSnapshot()
    local out={active=trip and trip.kind or "", seated=trip and trip.seat or 0, piano_plays=piano_plays, impacts=impacts,
        piano_pitch=hall.pitch_list, encore_beat=hall.song_beat, encore_started=hall.song_start, ride_seconds=Carnival.ride_seconds, shared=has_room(), length=course and course.length or 0, cars={}}
    for i,car in ipairs(state and state.cars or {}) do out.cars[i]={x=car.x,z=car.z,impact=car.impact} end
    return out
end
