local registry = require("config.world_registry")
local Room = require("modules.wish_lantern_room")
local Link = require("modules.world_interconnect")
local Geometry = require("runtime.wish_lantern_geometry")
local Lanterns = require("runtime.wish_lanterns")
local Lettering = require("runtime.wish_lettering")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local V = U.Vector3

local Fx = {}
Fx.__index = Fx
local TAU = 2*math.pi
local GOLD = U.Color32(255,212,115,255)
local colors = { GOLD,U.Color32(255,151,176,255),U.Color32(215,177,255,255),U.Color32(255,234,179,255) }

local function spark_material(shader)
    local size, pixels = 24, {}
    for y=0,size-1 do
        for x=0,size-1 do
            local dx,dy = math.abs(x+.5-size/2)/(size/2), math.abs(y+.5-size/2)/(size/2)
            local core = math.max(0,1-math.sqrt(dx*dx+dy*dy))^2
            local ray = math.max(0,1-dx-dy)*math.max(0,1-6*math.min(dx,dy))
            pixels[#pixels+1] = string.char(255,255,255,math.floor(255*math.max(core,ray)))
        end
    end
    local texture = Lifetime.keep(U.Texture2D(size,size,U.TextureFormat.RGBA32,false))
    texture.wrapMode = U.TextureWrapMode.Clamp
    texture:LoadRawTextureData(table.concat(pixels))
    texture:Apply(false,true)
    local material = Lifetime.keep(U.Material(shader))
    material.mainTexture = texture
    return material
end

local function stamp_coin(geometry, parent, front)
    local vertices, faces = { V(0,front,0) }, {}
    for i=0,9 do
        local angle, r = i*TAU/10, i%2 == 0 and .146 or .074
        vertices[#vertices+1] = V(math.cos(angle)*r,front,math.sin(angle)*r)
        faces[#faces+1],faces[#faces+2],faces[#faces+3] = 0,i+1,(i+1)%10+1
    end
    geometry:custom_mesh(parent,"coin_star",vertices,faces,"cream")
end

function Fx.new(stage, texture)
    local self = setmetatable({stage=stage,pool={},coins={},pulses={}},Fx)
    self.root = Lifetime.keep(Geometry.group(stage.gameObject,"wish_lantern_effects"))
    self.geometry = Geometry.new()
    self.lanterns = Lanterns.new(self.root,self.geometry)
    self.lettering = Lettering.new(texture)
    local particle = Geometry.group(self.root,"wish_fireworks")
    self.spark = particle:AddComponent(typeof(U.ParticleSystem))
    local main = self.spark.main
    main.playOnAwake,main.maxParticles = false,720
    main.simulationSpace,main.gravityModifierMultiplier = U.ParticleSystemSimulationSpace.World,.52
    local emission = self.spark.emission
    emission.enabled = false
    particle:GetComponent(typeof(U.ParticleSystemRenderer)).sharedMaterial = spark_material(self.geometry.shader)
    return self
end

function Fx:burst(position,count,color,speed,size,life,phase)
    local emit = U.ParticleSystem.EmitParams()
    emit.position, emit.startColor = position, color
    for i=1,count do
        local a = i*2.399963 + phase
        local h = 1-2*(i-.5)/count
        local r = math.sqrt(1-h*h)
        local power = speed*(.56+.07*(i%7))
        emit.velocity = V(math.cos(a)*r*power,(h*.72+.38)*power,math.sin(a)*r*power)
        emit.startSize = size*(.66+.16*(i%4))
        emit.startLifetime = math.min(life,.68+.14*(i%7))
        self.spark:Emit(emit,1)
    end
end

local function holding(actor, fallback)
    if not actor or not actor.gameObject or (actor.position-fallback).sqrMagnitude > 6^2 then
        return fallback+V(0,1.47,0)
    end
    local a = actor:GetBonePosition(U.HumanBodyBones.LeftHand)
    local b = actor:GetBonePosition(U.HumanBodyBones.RightHand)
    if a and b and (a.sqrMagnitude+b.sqrMagnitude) > .1 then return (a+b)*.5+V(0,.25,0) end
    return actor.position+actor.gameObject.transform.forward*.54+V(0,1.28,0)
end

function Fx:entry(row)
    local index = (row[1]-1)%Room.rules.pool_size+1
    local entry = self.pool[index]
    if not entry then
        local root = Geometry.group(self.root,"wish_flying_lantern_"..index)
        local model = self.lanterns:create(root)
        local ears = Geometry.group(model.root,"peach_cat_ears")
        for _, side in ipairs({-1,1}) do
            local ear = self.geometry:solid(ears,"paper_ear",U.PrimitiveType.Sphere,side*.26,.364,.04,.18,.35,.16,"teal")
            ear.transform.localEulerAngles = V(0,0,-side*26)
        end
        local plaque,label = self.lettering:new_label(root,"nickname_and_wish",.233)
        plaque.transform.localPosition = V(0,1.10,0)
        local backing = self.geometry:plaque(plaque)
        entry = {root=root,model=model,ears=ears,plaque=plaque,label=label,backing=backing}
        self.pool[index] = entry
    end
    if entry.seq ~= row[1] then
        entry.seq,entry.origin = row[1],nil
        self.lanterns:set(entry.model,row[3])
        entry.ears:SetActive(row[3]==2)
        local name, phrase = row[5],registry.wishes[row[4]]
        local chars = math.max(utf8.len(name),utf8.len(phrase))
        entry.label.size = math.min(.233,4.8/chars)
        entry.backing.transform.localScale = V(math.max(1.55,entry.label.size*chars+.28),entry.label.size/.233,1)
        entry.label:update(name.."\n"..phrase)
    end
    if not entry.root.activeSelf then entry.root:SetActive(true) end
    return entry
end

function Fx:lantern_frame(room,now,actor_for,pose)
    local camera = self.photo_camera or U.Camera.main
    local labels = {}
    for _,row in ipairs(room.lanterns) do
        local entry = self:entry(row)
        local age, station = math.max(0,now-row[2]), self.stage.position
        local actor
        if age < 1.25 then actor = actor_for(row[6]) end
        if age < 1.25 and (not self.count or row[1] > self.count) and actor then
            pose:start(actor,"release")
            self:burst(holding(actor,station),13,GOLD,1.8,.12,1.1,age)
        end
        if age < 1.25 then entry.origin = holding(actor,station) end
        local theta = row[1]*2.399963 + age*.13
        local r = 13+(row[1]%5)*1.55
        local orbit = station+V(math.cos(theta)*r,7.5+row[1]%6*.85+math.sin(theta*1.6),math.sin(theta)*r)
        local takeoff = math.max(0,age-1.25)
        local mix = math.min(1,takeoff/7)
        mix = mix*mix*(3-2*mix)
        local origin = entry.origin or station+V(0,1.55,0)
        local uplift = V(math.cos(theta)*math.min(1.9,takeoff*.7),math.min(3,takeoff*.92),
            math.sin(theta)*math.min(1.9,takeoff*.7))
        local position = V.Lerp(origin+uplift,orbit,mix)
        entry.root.transform.position = position
        entry.model.root.transform.localEulerAngles = V(0,(age*24+row[1]*25)%360,math.sin(theta*1.8)*6)
        if camera then
            local distance = (camera.transform.position-position).sqrMagnitude
            if distance<48^2 then labels[#labels+1] = {entry,distance} end
        end
    end
    self.count = room.count
    table.sort(labels,function(a,b) return a[2]<b[2] end)
    local visible = {}
    for i=1,math.min(10,#labels) do
        local entry = labels[i][1]
        entry.plaque.transform.rotation = camera.transform.rotation
        visible[entry] = true
    end
    for _, entry in pairs(self.pool) do
        if entry.seq <= room.count-#room.lanterns or entry.seq > room.count then entry.root:SetActive(false) end
        entry.plaque:SetActive(visible[entry]==true)
    end
end

function Fx:fireworks(waves,now)
    local active = {}
    for _,wave in ipairs(waves) do
        if Room.active(wave,now) then
            local age = now-wave[2]
            local pulse = math.floor(age/.96)
            active[wave[1]] = pulse
            if self.pulses[wave[1]] ~= pulse then
                local sites = self.wave_sites
                if not sites or #sites < 13 then
                    local root = U.GameObject.Find("InterconnectL2")
                    local binding = root and root:GetDouyinScript("world_interconnect_l2.lua")
                    local controller = binding and binding.script
                    sites = controller and controller.GetFestivalSites and controller.GetFestivalSites()
                        or Link.firework_sites({})
                    self.wave_sites = sites
                end
                for i,c in ipairs(sites) do
                    local angle = pulse*.91+i*1.6+wave[1]*.14
                    local plaza = i <= #registry.interconnect.islands
                    local radius = plaza and 8 or 2.1
                    local position = V(c.x+math.cos(angle)*radius,c.y+13+pulse%5*2.0,c.z+math.sin(angle)*radius)
                    self:burst(position,21,colors[(pulse+i)%#colors+1],8.6,.34,
                        Room.rules.fireworks_seconds-age,angle)
                    self:burst(position,7,GOLD,4.1,.48,Room.rules.fireworks_seconds-age,angle+.8)
                end
            end
        end
    end
    self.pulses = active
end

function Fx:coin(index)
    local node = self.coins[index]
    if node then return node end
    node = Geometry.group(self.root,"falling_starlight_coin_"..index)
    local body = self.geometry:solid(node,"gold_disc",U.PrimitiveType.Cylinder,0,0,0,.45,.053,.45,"gold")
    local rim = self.geometry:solid(node,"raised_rim",U.PrimitiveType.Cylinder,0,0,0,.368,.060,.368,"amber")
    stamp_coin(self.geometry,node,.062)
    stamp_coin(self.geometry,node,-.062)
    body.transform.localEulerAngles,rim.transform.localEulerAngles = V.zero,V.zero
    self.coins[index] = node
    return node
end

function Fx:coin_frame(room,now,id,actor,profile,pick)
    local visible, gained = 0, 0
    local plaza, island_number
    if actor then
        local closest = 42^2
        for i,id in ipairs(registry.interconnect.islands) do
            local site = registry.interconnect.plazas[id]
            local distance = (actor.position-V(site.x,site.y,site.z)).sqrMagnitude
            if distance < closest then plaza,island_number,closest=site,i,distance end
        end
    end
    if plaza then
        for w=#room.waves,1,-1 do
            local wave = room.waves[w]
            for index=1,Room.rules.coin_count do
                local x,z,drop,landed = Room.coin(wave,index,now)
                local claimed = profile and ((island_number == 1 and Room.collected(profile,id,wave,index))
                    or (island_number > 1 and Link.rain_claimed(profile,id,wave,island_number,index)))
                if x and not claimed then
                    local ground = V(plaza.x+x,plaza.y+.30,plaza.z+z)
                    local player = actor.position
                    if landed and profile and math.abs(ground.y-player.y)<1.3 and
                        (ground.x-player.x)^2+(ground.z-player.z)^2<=1.16^2
                        and pick(wave,index,island_number) then
                        gained = gained+1
                        self:burst(ground,8,GOLD,1.8,.13,.7,index)
                    elseif visible < Room.rules.coin_count*3 then
                        visible = visible+1
                        local node = self:coin(visible)
                        node.transform.position = ground+V(0,drop+.09*math.sin(now*4+index),0)
                        node.transform.rotation = U.Quaternion.Euler(78,now*124+index*22,0)
                        node:SetActive(true)
                    end
                end
            end
        end
    end
    for i=visible+1,#self.coins do self.coins[i]:SetActive(false) end
    return gained
end

function Fx:hide()
    self.root:SetActive(false)
    self.spark:Clear()
    self.count,self.pulses = nil,{}
end

return Fx
