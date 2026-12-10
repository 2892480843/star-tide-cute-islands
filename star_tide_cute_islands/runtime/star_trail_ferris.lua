---@displayName 星轨云端摩天轮

local Hud = require("runtime.expansion_hud")
local Lifetime = require("runtime.lifetime")
local U = CS.UnityEngine
local V, Q = U.Vector3, U.Quaternion
local Actors, Camera, UI = CS.DouyinActorService, CS.DouyinCameraService, CS.DouyinUIService
local period, boardRadiusSq = 105, 9
local model, rotor, dock, aim, restRotation, startedAt, phaseAtStart
local cabins, ride, view = {}, nil, nil
local function rect(parent, name)
    local go = U.GameObject(name, typeof(U.RectTransform))
    local transform = go.transform
    transform:SetParent(parent.transform, false)
    transform.anchorMin, transform.anchorMax = U.Vector2.zero, U.Vector2.zero
    return go, transform
end

local function button(name,text,role,clicked)
    local item=view.hud.toy:control(view.root,name,role,clicked)
    item.text=text
    item.node:SetActive(false)
    return item
end

local function layout()
    local sw,sh,safe = U.Screen.width,U.Screen.height,U.Screen.safeArea
    if sw<sh or sh<190 or safe.width<=0 or safe.height<=0 then return false end
    if sw==view.width and sh==view.height and safe==view.safe then return true end
    local scale = math.max(.78,math.min(1.6,sw/1280,sh/720))
    local height,gap = math.max(56,57*scale),9*scale
    local right = math.min(safe.xMax-gap,safe.xMin+safe.width*.81)
    local top = math.max(sh*.45+height/2,safe.yMax-math.max(height*1.35,safe.height*.14))
    local lane_left,lane_right = math.max(safe.xMin+8,sw*.22+8),math.min(safe.xMax-8,sw*.78-8)
    local board_width = math.min(lane_right-lane_left,226*scale)
    local exit_width,photo_width = math.max(76,94*scale),math.max(108,145*scale)
    if board_width<56 or top+height/2>safe.yMax or right-photo_width-gap-exit_width<safe.xMin then return false end
    view.width,view.height,view.safe = sw,sh,safe
    local function place(item,x,y,w)
        view.hud.toy:paint_control(item,item.text,x-w/2,sh-y-height/2,w,height,item.role,22*scale)
    end
    place(view.board,(lane_left+lane_right)/2,safe.yMin+safe.height*.177+height/2,board_width)
    place(view.photo,right-photo_width/2,top,photo_width)
    place(view.exit,right-photo_width-gap-exit_width/2,top,exit_width)
    place(view.back,right-photo_width/2,top,photo_width)
    return true
end

local function stop_photo()
    local photo = ride and ride.photo
    if not photo then return end
    ride.photo = nil
    if photo.native then pcall(UI.ShowNativeUI, photo.native) end
    if photo.game then pcall(UI.ShowUI, photo.game) end
    for _, canvas in ipairs(photo.canvases) do
        pcall(function() canvas.enabled = true end)
    end
end

local function photograph()
    if not ride or not ride.camera or ride.photo then return end
    local photo = { canvases = {}, hintUntil = U.Time.unscaledTime + 2.4 }
    ride.photo = photo
    local ok = pcall(function()
        photo.game = UI.HideUI()
        photo.native = UI.HideNativeUI()
        local canvases = U.Object.FindObjectsOfType(typeof(U.Canvas))
        for i = 0, canvases.Length - 1 do
            local canvas = canvases[i]
            if canvas ~= view.canvas and canvas.enabled and canvas.renderMode ~= U.RenderMode.WorldSpace then
                photo.canvases[#photo.canvases + 1] = canvas
                canvas.enabled = false
            end
        end
    end)
    if not ok then stop_photo() end
end

local function disembark()
    local trip = ride
    if not trip then return end
    stop_photo()
    ride = nil
    trip.cabin.controller.ReleaseSeat(trip.actor)
    if trip.cameraObject then
        trip.cameraObject:SetActive(false)
        U.Object.Destroy(trip.cameraObject)
    end
    if trip.sourceCamera and trip.sourceWasOn then trip.sourceCamera.enabled = true end
end

local function can_board(actor)
    return not ride and actor and actor.gameObject and actor:CanMove() and not actor:IsSitting()
        and not actor:IsFlying() and not Camera.IsPhotographMode()
        and (actor.position - dock.position).sqrMagnitude <= boardRadiusSq
end

local function embark()
    local actor = Actors.GetLocalActor()
    if not can_board(actor) then return end
    local nearest, distance
    for _, cabin in ipairs(cabins) do
        if cabin.controller and cabin.controller.IsAvailable() then
            local d = (cabin.seat.position - actor.position).sqrMagnitude
            if not distance or d < distance then nearest, distance = cabin, d end
        end
    end
    if not nearest then return end
    actor:StopMove()
    ride = { actor = actor, cabin = nearest, deadline = U.Time.unscaledTime + 2.5 }
    if not nearest.controller.RequestSeat(actor) then ride = nil end
end

local function make_view()
    local hud=Hud.new("StarTrailFerrisHUD",280)
    local root=hud.root
    hud.toy.hud=hud
    view={root=root,canvas=root:GetComponent(typeof(U.Canvas)),hud=hud}
    local tap,tr = rect(root,"CleanFrameTouch")
    tr.anchorMin,tr.anchorMax,tr.pivot = U.Vector2(.22,0),U.Vector2(.78,1),U.Vector2(.5,.5)
    tr.anchoredPosition,tr.sizeDelta = U.Vector2.zero,U.Vector2.zero
    local surface = tap:AddComponent(typeof(U.UI.Image))
    surface.color = U.Color.clear
    tap:AddComponent(typeof(U.UI.Button)).onClick:AddListener(stop_photo)
    tap:SetActive(false)
    view.touch = tap
    view.board = button("BoardFerrisWheel","乘坐摩天轮","accent",embark)
    view.exit = button("LeaveFerrisWheel","下车","close",disembark)
    view.photo = button("CleanPhoto","纯净留影","neutral",photograph)
    view.back = button("LeaveCleanPhoto","退出留影","close",stop_photo)
    view.controls = {view.board,view.exit,view.photo,view.back}
end

local function ride_view(now,actor)
    if not view or not view.board then return end
    local show=layout()
    local riding=ride~=nil and ride.camera~=nil
    local photo=riding and ride.photo
    view.board.node:SetActive(show and can_board(actor)==true)
    view.exit.node:SetActive(show and riding and not photo)
    view.photo.node:SetActive(show and riding and not photo)
    view.back.node:SetActive(show and photo~=nil and photo~=false and now<photo.hintUntil)
    view.touch:SetActive(photo~=nil and photo~=false)
    for _,item in ipairs(view.controls) do
        if item.node.activeInHierarchy then view.hud.toy:tick_control(item,now) end
    end
end

local function move_wheel(now)
    local spin = Q.AngleAxis(((phaseAtStart + now - startedAt) % period) * (360 / period), V.forward)
    rotor.localRotation = restRotation * spin
    for _, cabin in ipairs(cabins) do
        cabin.transform.localPosition = rotor.localPosition + spin * cabin.radial
    end
end

local function open_camera()
    local main = assert(Camera.GetCamera(), "Ferris needs the gameplay camera")
    local go = U.GameObject("StarTrailFerrisCamera")
    ride.cameraObject = go
    go:SetActive(false)
    local camera = go:AddComponent(typeof(U.Camera))
    camera:CopyFrom(main)
    camera.depth, camera.orthographic = main.depth + 1, false
    camera.nearClipPlane, camera.farClipPlane = .12, math.max(main.farClipPlane, 590)
    camera.rect = U.Rect(0, 0, 1, 1)
    ride.camera, ride.sourceCamera, ride.sourceWasOn = camera, main, main.enabled
end

local function update_camera()
    local lookout = ride.cabin.lookout
    local p = lookout.position
    local grade = math.max(0, math.min(1, (p.y - dock.position.y - 7) / 13))
    local wide = grade * grade * (3 - 2 * grade)
    local camera = ride.camera
    local point = p + model:TransformDirection(V(-21 * wide, 34 * wide, -79 * wide))
    local target = aim.position + model:TransformDirection(V(0, 40 - 28 * wide, 16 - 9 * wide))
    camera.transform.position = point
    camera.transform.rotation = Q.LookRotation(target - point, V.up)
    camera.fieldOfView = 63 + 12 * wide
    if not ride.cameraObject.activeSelf then
        ride.cameraObject:SetActive(true)
        if ride.sourceWasOn then ride.sourceCamera.enabled = false end
    end
end

function Start()
    model = self.transform
    rotor = assert(model:Find("Rotor"), "Ferris rotor missing")
    dock = assert(model:Find("BoardingPoint"), "Ferris boarding point missing")
    aim = assert(model:Find("PanoramaTarget"), "Ferris panorama target missing")
    restRotation = rotor.localRotation
    startedAt, phaseAtStart = U.Time.unscaledTime, 0
    local ok, stamp = pcall(CS.DouyinUtility.GetServerUnixTime)
    if ok and tonumber(stamp) and tonumber(stamp) > 0 then phaseAtStart = tonumber(stamp) % period end
    for i = 1, 8 do
        local node = assert(model:Find(string.format("Cabin_%02d", i)), "Ferris cabin missing")
        cabins[i] = { transform = node, radial = node.localPosition - rotor.localPosition,
            seat = assert(node:Find("Seat")), lookout = assert(node:Find("Lookout")) }
    end
    make_view()
end

function Update()
    if not rotor then return end
    local actor, now = Actors.GetLocalActor(), U.Time.unscaledTime
    move_wheel(now)
    for _, cabin in ipairs(cabins) do
        if not cabin.controller then
            local bound = cabin.transform.gameObject:GetDouyinScript("star_trail_ferris_seat.lua")
            if bound then cabin.controller = bound.script end
        end
    end
    if ride then
        if actor ~= ride.actor or not actor.gameObject then
            disembark()
        elseif not ride.cabin.controller.IsPassenger(actor) then
            if ride.camera or now >= ride.deadline then disembark() end
        elseif not ride.camera then
            local ok = pcall(open_camera)
            if not ok then disembark() end
        end
    end
    if ride and U.Input.GetKeyDown(U.KeyCode.Escape) then
        if ride.photo then stop_photo() else disembark() end
    end
    ride_view(now, actor)
end

function LateUpdate()
    if ride and ride.camera then update_camera() end
end

function OnApplicationPause(pause)
    if pause then disembark() end
end

function OnDisable()
    disembark()
    if view then view.root:SetActive(false) end
end

function OnEnable()
    if view then view.root:SetActive(true) end
end

function OnDestroy()
    OnDisable()
    if not view then return end
    Lifetime.dispose()
    view = nil
end
