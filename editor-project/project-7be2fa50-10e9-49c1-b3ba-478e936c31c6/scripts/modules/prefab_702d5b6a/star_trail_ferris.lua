---@id 916108c0-eff8-4348-bc2e-6078acb7582d
---@referenceName star_trail_ferris.lua
---@displayName 星轨云端摩天轮

local U = CS.UnityEngine
local V, Q = U.Vector3, U.Quaternion
local Actors, Camera, UI = CS.DouyinActorService, CS.DouyinCameraService, CS.DouyinUIService
local period, boardRadiusSq = 105, 9
local model, rotor, dock, aim, restRotation, startedAt, phaseAtStart
local cabins, ride, view = {}, nil, nil
local labelRLE = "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"

local function caption_texture()
    -- Four CJK captions baked from Source Han Sans SC, encoded as 4-bit alpha runs.
    local encoded = CS.System.Convert.FromBase64String(labelRLE)
    local runs, i = {}, 1
    while i <= #encoded do
        local entry = encoded:byte(i)
        local length, alpha = math.floor(entry / 16) + 1, entry % 16 * 17
        if length == 16 then
            i = i + 1
            length = length + encoded:byte(i)
        end
        runs[#runs + 1] = string.rep(string.char(255, 255, 255, alpha), length)
        i = i + 1
    end
    local pixels = table.concat(runs)
    assert(#pixels == 192 * 224 * 4, "Ferris caption atlas size mismatch")
    local texture = U.Texture2D(192, 224, U.TextureFormat.RGBA32, false)
    texture:LoadRawTextureData(pixels)
    texture:Apply(false, true)
    texture.wrapMode = U.TextureWrapMode.Clamp
    return texture
end

local function rect(parent, name)
    local go = U.GameObject(name, typeof(U.RectTransform))
    local transform = go.transform
    transform:SetParent(parent.transform, false)
    transform.anchorMin, transform.anchorMax = U.Vector2.zero, U.Vector2.zero
    return go, transform
end

local function rounded_sprite()
    local size, radius = 32, 14
    local tex = U.Texture2D(size, size, U.TextureFormat.RGBA32, false)
    for y = 0, size - 1 do
        for x = 0, size - 1 do
            local dx = math.max(0, radius - x - .5, x + .5 - size + radius)
            local dy = math.max(0, radius - y - .5, y + .5 - size + radius)
            local alpha = math.max(0, math.min(1, radius + .5 - math.sqrt(dx * dx + dy * dy)))
            tex:SetPixel(x, y, U.Color(1, 1, 1, alpha))
        end
    end
    tex:Apply(false, true)
    return tex, U.Sprite.Create(tex, U.Rect(0, 0, size, size), U.Vector2(.5, .5), 100, 0,
        U.SpriteMeshType.FullRect, U.Vector4(radius, radius, radius, radius))
end

local function button(name, caption, width, color, clicked)
    local go, transform = rect(view.root, name)
    local image = go:AddComponent(typeof(U.UI.Image))
    image.sprite, image.type, image.color = view.sprite, U.UI.Image.Type.Sliced, color
    local input = go:AddComponent(typeof(U.UI.Button))
    input.targetGraphic = image
    input.onClick:AddListener(clicked)
    local labelGo, label = rect(go, "Label")
    label.anchorMin, label.anchorMax = U.Vector2(.5, .5), U.Vector2(.5, .5)
    local ink = labelGo:AddComponent(typeof(U.UI.RawImage))
    ink.texture, ink.raycastTarget = view.labels, false
    ink.color = U.Color(.25, .13, .22, 1)
    ink.uvRect = U.Rect((192 - width) / 384, (4 - caption) / 4, width / 192, .25)
    go:SetActive(false)
    return { go = go, rect = transform, label = label, labelWidth = width }
end

local function layout()
    local sw, sh, safe = U.Screen.width, U.Screen.height, U.Screen.safeArea
    if safe.width <= 0 or safe.height <= 0 then return end
    if sw == view.width and sh == view.height and safe == view.safe then return end
    view.width, view.height, view.safe = sw, sh, safe
    local scale = math.max(.78, math.min(1.6, sw / 1280, sh / 720))
    local h, gap = math.max(56, 57 * scale), 9 * scale
    local right = math.min(safe.xMax - gap, safe.xMin + safe.width * .81)
    local top = safe.yMax - math.max(h * 1.35, safe.height * .14)
    local boardWidth = math.min(safe.width - 16, 226 * scale)
    local exitWidth, photoWidth = math.max(76, 94 * scale), math.max(108, 145 * scale)
    local function place(item, x, y, w)
        item.rect.anchoredPosition = U.Vector2(x, y)
        item.rect.sizeDelta = U.Vector2(w, h)
        item.label.sizeDelta = U.Vector2(item.labelWidth * .80 * scale, 44 * scale)
    end
    place(view.board, safe.center.x, safe.yMin + safe.height * .177 + h / 2, boardWidth)
    place(view.photo, right - photoWidth / 2, top, photoWidth)
    place(view.exit, right - photoWidth - gap - exitWidth / 2, top, exitWidth)
    place(view.back, right - photoWidth / 2, top, photoWidth)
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
    local root = U.GameObject("StarTrailFerrisHUD", typeof(U.RectTransform))
    local canvas = root:AddComponent(typeof(U.Canvas))
    canvas.renderMode, canvas.sortingOrder = U.RenderMode.ScreenSpaceOverlay, 280
    root:AddComponent(typeof(U.UI.GraphicRaycaster))
    view = { root = root, canvas = canvas }
    view.texture, view.sprite = rounded_sprite()
    view.labels = caption_texture()
    local tap, tr = rect(root, "CleanFrameTouch")
    tr.anchorMax, tr.pivot = U.Vector2.one, U.Vector2(.5, .5)
    tr.anchoredPosition, tr.sizeDelta = U.Vector2.zero, U.Vector2.zero
    local surface = tap:AddComponent(typeof(U.UI.Image))
    surface.color = U.Color(0, 0, 0, 0)
    tap:AddComponent(typeof(U.UI.Button)).onClick:AddListener(stop_photo)
    tap:SetActive(false)
    view.touch = tap
    local cream, pink = U.Color(1, .90, .68, .97), U.Color(1, .81, .85, .97)
    view.board = button("BoardFerrisWheel", 1, 164, cream, embark)
    view.exit = button("LeaveFerrisWheel", 2, 70, pink, disembark)
    view.photo = button("CleanPhoto", 3, 134, cream, photograph)
    view.back = button("LeaveCleanPhoto", 4, 134, cream, stop_photo)
end

local function ride_view(now, actor)
    if not view or not view.board then return end
    layout()
    local riding = ride ~= nil and ride.camera ~= nil
    local photo = riding and ride.photo
    view.board.go:SetActive(can_board(actor) == true)
    view.exit.go:SetActive(riding and not photo)
    view.photo.go:SetActive(riding and not photo)
    view.back.go:SetActive(photo ~= nil and photo ~= false and now < photo.hintUntil)
    view.touch:SetActive(photo ~= nil and photo ~= false)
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
    U.Object.Destroy(view.root)
    U.Object.Destroy(view.sprite)
    U.Object.Destroy(view.texture)
    U.Object.Destroy(view.labels)
    view = nil
end
