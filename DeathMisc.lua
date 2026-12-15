
-- DEATH MISC V9 - UNIVERSAL HUB
-- LocalScript for Roblox Studio

local EMBLEM_ID = 130400620122333

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local C = Color3.fromRGB

if PG:FindFirstChild("DeathMiscV9") then
    warn("Unload the existing DEATH MISC hub first.")
    return
end

local RED = C(255,45,60)
local GREEN = C(70,235,125)
local WHITE = C(240,240,245)
local GRAY = C(150,150,160)
local BLACK = C(9,9,11)
local DARK = C(21,21,25)

local running = true
local connections = {}

local state = {
    AFK = true,
    Fly = false,
    ESP = false,
    Camera = true
}

local espSettings = {
    PlayerESP = true,
    Username = true,
    DisplayName = true,
    Distance = true,
    Health = true
}

local speed = 100
local menuKey = Enum.KeyCode.LeftAlt
local changingBind = false
local idleStart = time()
local afkResult = "ARMED"
local checkpoints = {}
local selectedPlayer
local returnPosition
local spectating = false

local function connect(signal,callback)
    local c = signal:Connect(callback)
    table.insert(connections,c)
    return c
end

local function new(class,parent,props)
    local o = Instance.new(class)
    for k,v in pairs(props or {}) do
        o[k] = v
    end
    o.Parent = parent
    return o
end

local function corner(o,r)
    return new("UICorner",o,{
        CornerRadius = UDim.new(0,r or 8)
    })
end

local function border(o,color,thickness)
    return new("UIStroke",o,{
        Color = color or RED,
        Thickness = thickness or 1
    })
end

local function label(parent,text,size,color)
    return new("TextLabel",parent,{
        Size = UDim2.new(1,0,0,26),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or WHITE,
        TextSize = size or 14,
        Font = Enum.Font.SciFi,
        TextWrapped = true
    })
end

local function button(parent,text,callback)
    local b = new("TextButton",parent,{
        Size = UDim2.new(1,0,0,34),
        BackgroundColor3 = C(40,40,46),
        TextColor3 = WHITE,
        Font = Enum.Font.SciFi,
        TextSize = 15,
        Text = text,
        AutoButtonColor = true
    })

    corner(b,7)

    if callback then
        connect(b.Activated,callback)
    end

    return b
end

local function textBox(parent,text)
    local b = new("TextBox",parent,{
        Size = UDim2.new(1,0,0,34),
        BackgroundColor3 = C(30,30,36),
        TextColor3 = WHITE,
        Font = Enum.Font.SciFi,
        TextSize = 15,
        Text = text,
        ClearTextOnFocus = false
    })

    corner(b,7)
    return b
end

local function vertical(parent,gap)
    return new("UIListLayout",parent,{
        Padding = UDim.new(0,gap or 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
end

local function card(parent,height)
    local f = new("Frame",parent,{
        Size = UDim2.new(1,0,0,height),
        BackgroundColor3 = DARK,
        BorderSizePixel = 0,
        LayoutOrder = #parent:GetChildren()
    })

    corner(f,9)
    return f
end

local function paintToggle(b,name,value)
    b.Text = name.." : "..(value and "ON" or "OFF")
    b.BackgroundColor3 = value and C(22,75,43) or C(85,20,29)
    b.TextColor3 = value and GREEN or RED
end

local function character(p)
    local ch = p and p.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    return ch,hum,root
end

-- CAMERA

local oldCamera = {
    Min = LP.CameraMinZoomDistance,
    Max = LP.CameraMaxZoomDistance,
    Mode = LP.CameraMode
}

local function applyCamera()
    if state.Camera then
        LP.CameraMinZoomDistance = 0.5
        LP.CameraMaxZoomDistance = 99999
        LP.CameraMode = Enum.CameraMode.Classic
    else
        LP.CameraMaxZoomDistance = oldCamera.Max
        LP.CameraMinZoomDistance = oldCamera.Min
        LP.CameraMode = oldCamera.Mode
    end
end

applyCamera()

-- MAIN GUI

local gui = new("ScreenGui",PG,{
    Name = "DeathMiscV9",
    ResetOnSpawn = false,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
})

local main = new("Frame",gui,{
    Size = UDim2.fromOffset(490,590),
    Position = UDim2.fromScale(0.5,0.5),
    AnchorPoint = Vector2.new(0.5,0.5),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
    Active = true
})

corner(main,14)
border(main,RED,2)

local scale = new("UIScale",main,{Scale = 1})

local function resize()
    local cam = workspace.CurrentCamera
    if cam then
        local v = cam.ViewportSize
        scale.Scale = math.min(1,(v.X-24)/490,(v.Y-24)/590)
    end
end

resize()

-- CUSTOM DEATH EMBLEM

local header = new("Frame",main,{
    Size = UDim2.new(1,-20,0,82),
    Position = UDim2.fromOffset(10,8),
    BackgroundTransparency = 1,
    Active = true
})

local emblem = new("ImageLabel",header,{
    Size = UDim2.fromOffset(70,70),
    Position = UDim2.fromOffset(2,4),
    BackgroundColor3 = C(40,8,12),
    Image = "rbxassetid://"..EMBLEM_ID,
    ScaleType = Enum.ScaleType.Fit
})

corner(emblem,10)
border(emblem,RED,1.5)

local title = label(header,"D E A T H",30,RED)
title.Position = UDim2.fromOffset(84,2)
title.Size = UDim2.new(1,-130,0,36)
title.TextXAlignment = Enum.TextXAlignment.Left

local subtitle = label(header,"M I S C / U N I V E R S A L",13,WHITE)
subtitle.Position = UDim2.fromOffset(84,37)
subtitle.Size = UDim2.new(1,-130,0,20)
subtitle.TextXAlignment = Enum.TextXAlignment.Left

local version = label(header,"V9.0 | SYSTEM ONLINE",11,GREEN)
version.Position = UDim2.fromOffset(84,58)
version.Size = UDim2.new(1,-130,0,18)
version.TextXAlignment = Enum.TextXAlignment.Left

local minimize = button(header,"-")
minimize.Size = UDim2.fromOffset(32,30)
minimize.Position = UDim2.new(1,-32,0,3)

local launcher = button(gui,"D E A T H")
launcher.Size = UDim2.fromOffset(145,42)
launcher.Position = UDim2.new(0,12,0.5,-21)
launcher.BackgroundColor3 = BLACK
launcher.TextColor3 = RED
launcher.Visible = false
border(launcher,RED,2)

local function hideHub()
    main.Visible = not main.Visible
    launcher.Visible = not main.Visible
end

connect(minimize.Activated,hideHub)

-- NEW DRAGGABLE DEATH LAUNCHER

local launcherInput
local launcherStart
local launcherPosition
local launcherMoved = false

connect(launcher.InputBegan,function(input)
    if launcherInput then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        launcherInput = input
        launcherStart = input.Position
        launcherPosition = launcher.Position
        launcherMoved = false
    end
end)

connect(UIS.InputChanged,function(input)
    if not launcherInput then return end

    local mouseDrag =
        launcherInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement

    if not mouseDrag and input ~= launcherInput then
        return
    end

    local delta = input.Position - launcherStart

    if delta.Magnitude > 5 then
        launcherMoved = true
    end

    if not launcherMoved then return end

    local screen = gui.AbsoluteSize
    local size = launcher.AbsoluteSize

    local x = launcherPosition.X.Scale * screen.X
        + launcherPosition.X.Offset + delta.X

    local y = launcherPosition.Y.Scale * screen.Y
        + launcherPosition.Y.Offset + delta.Y

    launcher.Position = UDim2.fromOffset(
        math.clamp(x,0,math.max(0,screen.X-size.X)),
        math.clamp(y,0,math.max(0,screen.Y-size.Y))
    )
end)

connect(UIS.InputEnded,function(input)
    if not launcherInput then return end

    local mouseRelease =
        launcherInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseButton1

    if not mouseRelease and input ~= launcherInput then
        return
    end

    launcherInput = nil

    if not launcherMoved and launcher.Visible then
        hideHub()
    end
end)

connect(UIS.WindowFocusReleased,function()
    launcherInput = nil
    launcherMoved = false
end)

-- MAIN GUI DRAGGING

local dragging = false
local dragStart
local startPosition

connect(header.InputBegan,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

connect(UIS.InputChanged,function(input)
    if not dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        local delta = input.Position-dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

connect(UIS.InputEnded,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- NOTIFICATIONS

local notification = label(main,"All systems initialized",12,GRAY)
notification.Size = UDim2.new(1,-24,0,30)
notification.Position = UDim2.new(0,12,1,-91)
notification.BackgroundTransparency = 0
notification.BackgroundColor3 = DARK

corner(notification,6)

local function notify(message,color)
    if running then
        notification.Text = message
        notification.TextColor3 = color or GRAY
    end
end

-- TABS

local tabBar = new("Frame",main,{
    Size = UDim2.new(1,-24,0,72),
    Position = UDim2.fromOffset(12,94),
    BackgroundTransparency = 1
})

new("UIGridLayout",tabBar,{
    CellSize = UDim2.new(1/3,-5,0,32),
    CellPadding = UDim2.fromOffset(5,5),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local pages = {}
local tabs = {}

local tabNames = {
    "Home","Fly","ESP","Checkpoints","Players","Settings"
}

local function openTab(name)
    for n,page in pairs(pages) do
        page.Visible = n == name
        tabs[n].BackgroundColor3 = n == name and C(75,17,25) or DARK
        tabs[n].TextColor3 = n == name and RED or GRAY
    end
end

for i,name in ipairs(tabNames) do
    local tab = button(tabBar,string.upper(name))
    tab.LayoutOrder = i
    tabs[name] = tab

    local page = new("ScrollingFrame",main,{
        Size = UDim2.new(1,-24,1,-274),
        Position = UDim2.fromOffset(12,176),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0,0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = RED,
        Visible = false
    })

    vertical(page,8)
    pages[name] = page

    connect(tab.Activated,function()
        openTab(name)
    end)
end

-- FLIGHT ENGINE

local root,attachment,velocity,hold,orientation
local footHum,savedRotate,savedStand
local lockedHeading
local holding = false
local collisions = {}
local flyStatus

local function flat(v)
    local f = Vector3.new(v.X,0,v.Z)
    return f.Magnitude > 0.001 and f.Unit or Vector3.new(0,0,-1)
end

local function clearFlight()
    for _,v in ipairs({
        orientation or false,
        hold or false,
        velocity or false,
        attachment or false
    }) do
        if v then v:Destroy() end
    end

    if root and root.Parent then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    for p,old in pairs(collisions) do
        if p.Parent then
            p.CanCollide = old
        end
    end

    table.clear(collisions)

    if footHum and footHum.Parent then
        footHum.PlatformStand = savedStand
        footHum.AutoRotate = savedRotate
    end

    root,attachment,velocity,hold,orientation,footHum =
        nil,nil,nil,nil,nil,nil

    lockedHeading = nil
    holding = false
end

local function noclip(p)
    if p:IsA("BasePart") then
        if collisions[p] == nil then
            collisions[p] = p.CanCollide
        end

        p.CanCollide = false
    end
end

local function bindFlight(part,hum,vehicle)
    clearFlight()

    root = part
    lockedHeading = flat(root.CFrame.LookVector)
    attachment = new("Attachment",root,{})

    velocity = new("LinearVelocity",root,{
        Attachment0 = attachment,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
        ForceLimitsEnabled = false,
        VectorVelocity = Vector3.zero
    })

    hold = new("AlignPosition",root,{
        Mode = Enum.PositionAlignmentMode.OneAttachment,
        Attachment0 = attachment,
        ApplyAtCenterOfMass = true,
        RigidityEnabled = true,
        Position = root.Position,
        Enabled = false
    })

    orientation = new("AlignOrientation",root,{
        Mode = Enum.OrientationAlignmentMode.OneAttachment,
        Attachment0 = attachment,
        RigidityEnabled = true,
        ReactionTorqueEnabled = false,
        CFrame = CFrame.lookAt(Vector3.zero,lockedHeading)
    })

    if not vehicle then
        footHum = hum
        savedRotate = hum.AutoRotate
        savedStand = hum.PlatformStand
        hum.AutoRotate = false
        hum.PlatformStand = true
    end
end

local function down(key)
    return UIS:IsKeyDown(key)
end

connect(RS.PreSimulation,function()
    if not running or not state.Fly then return end

    local ch,hum,hrp = character(LP)

    if not hum or not hrp or hum.Health <= 0 then
        clearFlight()
        return
    end

    local seat = hum.SeatPart
    local vehicle = seat ~= nil
    local target = vehicle and (seat.AssemblyRootPart or seat) or hrp

    if target.Anchored then
        clearFlight()
        flyStatus.Text = "ASSEMBLY ANCHORED"
        return
    end

    if target ~= root
        or (vehicle and footHum ~= nil)
        or (not vehicle and footHum ~= hum) then
        bindFlight(target,hum,vehicle)
    end

    for _,p in ipairs(ch:GetDescendants()) do
        noclip(p)
    end

    if vehicle then
        local model = seat:FindFirstAncestorOfClass("Model")

        if model and model ~= ch then
            for _,p in ipairs(model:GetDescendants()) do
                noclip(p)
            end
        end

        for _,p in ipairs(root:GetConnectedParts(true)) do
            noclip(p)
        end

        noclip(root)
        root.AssemblyAngularVelocity = Vector3.zero
        orientation.CFrame = CFrame.lookAt(Vector3.zero,lockedHeading)
    end

    local cam = workspace.CurrentCamera
    local look = cam and cam.CFrame.LookVector or root.CFrame.LookVector
    local forward = vehicle and look or flat(look)
    local right = flat(look):Cross(Vector3.yAxis)
    local move = Vector3.zero

    if not UIS:GetFocusedTextBox() then
        if down(Enum.KeyCode.W) then move += forward end
        if down(Enum.KeyCode.S) then move -= forward end
        if down(Enum.KeyCode.A) then move -= right end
        if down(Enum.KeyCode.D) then move += right end
        if down(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if down(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
    end

    if move.Magnitude > 0 then
        holding = false
        hold.Enabled = false
        velocity.VectorVelocity = move.Unit*speed
        velocity.Enabled = true
        idleStart = time()

        if not vehicle then
            orientation.CFrame = CFrame.lookAt(Vector3.zero,flat(look))
        end

        flyStatus.Text = vehicle and "CAR FLY + NOCLIP" or "PLAYER FLY + NOCLIP"
    else
        if not holding then
            hold.Position = root.Position
            velocity.Enabled = false
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            hold.Enabled = true
            holding = true
        end

        flyStatus.Text = vehicle and "CAR HOVERING" or "PLAYER HOVERING"
    end
end)

-- ESP ENGINE

local espObjects = {}

local function removeESP(p)
    local d = espObjects[p]

    if d then
        d.highlight:Destroy()
        d.billboard:Destroy()
        espObjects[p] = nil
    end
end

local function clearESP()
    for p in pairs(espObjects) do
        removeESP(p)
    end
end

local function createESP(p)
    removeESP(p)

    if p == LP then return end

    local ch,hum,r = character(p)
    local head = ch and ch:FindFirstChild("Head")

    if not hum or not r or not head then return end

    local highlight = new("Highlight",ch,{
        Name = "DeathPlayerESP",
        Adornee = ch,
        FillColor = RED,
        OutlineColor = WHITE,
        FillTransparency = 0.5,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    })

    local billboard = new("BillboardGui",head,{
        Name = "DeathPlayerInfo",
        Adornee = head,
        Size = UDim2.fromOffset(230,100),
        StudsOffsetWorldSpace = Vector3.new(0,3.5,0),
        AlwaysOnTop = true,
        MaxDistance = math.huge
    })

    local text = new("TextLabel",billboard,{
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        TextColor3 = WHITE,
        TextStrokeTransparency = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        RichText = true
    })

    espObjects[p] = {
        character = ch,
        humanoid = hum,
        root = r,
        highlight = highlight,
        billboard = billboard,
        label = text
    }
end

local function escape(s)
    s = s:gsub("&","&amp;")
    s = s:gsub("<","&lt;")
    s = s:gsub(">","&gt;")
    s = s:gsub('"',"&quot;")
    s = s:gsub("'","&apos;")
    return s
end

local function updateESP()
    if not state.ESP then return end

    local _,_,myRoot = character(LP)

    for _,p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end

        local d = espObjects[p]

        if not d or d.character ~= p.Character
            or not d.root.Parent or not d.billboard.Parent then

            createESP(p)
            d = espObjects[p]
        end

        if not d then continue end

        local alive = d.humanoid.Health > 0
        d.highlight.Enabled = espSettings.PlayerESP and alive

        local lines = {}

        if espSettings.DisplayName then
            table.insert(lines,
                '<font color="#FF3545">'..
                escape(p.DisplayName)..'</font>')
        end

        if espSettings.Username then
            table.insert(lines,"@"..escape(p.Name))
        end

        if espSettings.Distance and myRoot then
            local distance = math.floor((myRoot.Position-d.root.Position).Magnitude)
            table.insert(lines,distance.." studs")
        end

        if espSettings.Health then
            local hp = math.floor(d.humanoid.Health)
            local maxHP = math.floor(d.humanoid.MaxHealth)
            local ratio = hp/math.max(maxHP,1)

            local color = ratio > 0.6 and "#55FF77"
                or ratio > 0.3 and "#FFCC33"
                or "#FF4444"

            table.insert(lines,
                '<font color="'..color..'">'..
                hp.."/"..maxHP.." HP</font>")
        end

        d.label.Text = table.concat(lines,"\n")
        d.billboard.Enabled = alive and #lines > 0
    end
end

-- SHARED TOGGLES

local toggleButtons = {
    AFK = {},
    Fly = {},
    ESP = {},
    Camera = {}
}

local function refreshToggles()
    for key,list in pairs(toggleButtons) do
        for _,data in ipairs(list) do
            paintToggle(data.button,data.name,state[key])
        end
    end
end

local function toggleFeature(key)
    state[key] = not state[key]

    if key == "Fly" and not state.Fly then
        clearFlight()
        flyStatus.Text = "FLIGHT STANDBY"

    elseif key == "ESP" and not state.ESP then
        clearESP()

    elseif key == "Camera" then
        applyCamera()

    elseif key == "AFK" then
        idleStart = time()
        afkResult = "ARMED"
    end

    refreshToggles()

    notify(key..(state[key] and " enabled" or " disabled"),
        state[key] and GREEN or RED)
end

local function featureButton(parent,key,name)
    local b = button(parent,name,function()
        toggleFeature(key)
    end)

    table.insert(toggleButtons[key],{button = b,name = name})
    paintToggle(b,name,state[key])

    return b
end

-- HOME TAB

local home = pages.Home

label(home,"S Y S T E M  O V E R V I E W",18,RED)

local afkCard = card(home,125)

local afkTitle = label(afkCard,"D E A T H - A F K  T I M E R",16,RED)
afkTitle.Position = UDim2.fromOffset(0,4)

local timer = label(afkCard,"00:00:00",30,WHITE)
timer.Size = UDim2.new(1,0,0,44)
timer.Position = UDim2.fromOffset(0,28)

local afkStatus = label(afkCard,"ANTI-AFK: ARMED",12,GREEN)
afkStatus.Position = UDim2.fromOffset(0,72)

local idleInfo = label(afkCard,"WASD / ARROWS / SPACE reset timer",11,GRAY)
idleInfo.Position = UDim2.fromOffset(0,97)

featureButton(home,"AFK","ANTI-AFK")
featureButton(home,"Fly","DEATH FLY")
featureButton(home,"ESP","DEATH ESP")
featureButton(home,"Camera","CAMERA UNLOCK")

local checkpointOpen = button(home,"CHECKPOINTS: 0/10",function()
    openTab("Checkpoints")
end)

button(home,"PLAYER TELEPORT",function()
    openTab("Players")
end)

-- ANTI-AFK

connect(LP.Idled,function()
    if not running or not state.AFK then return end

    local success = pcall(function()
        local VU = game:GetService("VirtualUser")
        VU:CaptureController()
        VU:ClickButton2(Vector2.new(0,0))
    end)

    afkResult = success and "INPUT SENT" or "UNAVAILABLE"

    notify(success and "Anti-AFK input sent" or "Anti-AFK input restricted",
        success and GREEN or RED)
end)

local movementKeys = {
    [Enum.KeyCode.W] = true,
    [Enum.KeyCode.A] = true,
    [Enum.KeyCode.S] = true,
    [Enum.KeyCode.D] = true,
    [Enum.KeyCode.Up] = true,
    [Enum.KeyCode.Down] = true,
    [Enum.KeyCode.Left] = true,
    [Enum.KeyCode.Right] = true,
    [Enum.KeyCode.Space] = true
}

local function isMoving()
    if not UIS:GetFocusedTextBox() then
        for key in pairs(movementKeys) do
            if down(key) then return true end
        end

        if state.Fly and down(Enum.KeyCode.LeftControl) then
            return true
        end
    end

    local _,hum = character(LP)

    if not hum or hum.Health <= 0 then
        return true
    end

    return hum.MoveDirection.Magnitude > 0.01
        or hum:GetState() == Enum.HumanoidStateType.Jumping
end

local function updateAFK()
    if not state.AFK then
        idleStart = time()
        timer.Text = "00:00:00"
        afkStatus.Text = "ANTI-AFK: OFF"
        afkStatus.TextColor3 = RED
        return
    end

    afkStatus.Text = "ANTI-AFK: "..afkResult
    afkStatus.TextColor3 = afkResult == "UNAVAILABLE" and RED or GREEN

    if isMoving() then
        idleStart = time()
        timer.TextColor3 = GRAY
    else
        timer.TextColor3 = WHITE
    end

    local t = math.floor(time()-idleStart)

    timer.Text = string.format("%02d:%02d:%02d",
        math.floor(t/3600),
        math.floor(t/60)%60,
        t%60)
end

-- FLY TAB

local flyPage = pages.Fly

label(flyPage,"D E A T H - F L Y",20,RED)
label(flyPage,"CUSTOM FLIGHT SPEED",14,GRAY)

local speedBox = textBox(flyPage,"100")

connect(speedBox.FocusLost,function()
    local n = tonumber(speedBox.Text)

    if n and n == n and n > 0 and n < math.huge then
        speed = n
        notify("Flight speed: "..speed,GREEN)
    else
        notify("Enter a positive finite speed",RED)
    end

    speedBox.Text = tostring(speed)
end)

local presets = card(flyPage,38)

new("UIGridLayout",presets,{
    CellSize = UDim2.new(0.25,-4,1,0),
    CellPadding = UDim2.fromOffset(4,0)
})

for _,n in ipairs({100,500,1000,10000}) do
    button(presets,tostring(n),function()
        speed = n
        speedBox.Text = tostring(n)
        notify("Flight speed: "..n,GREEN)
    end)
end

featureButton(flyPage,"Fly","FLY")
flyStatus = label(flyPage,"FLIGHT STANDBY",16,GREEN)

for _,name in ipairs({
    "PLAYER FLIGHT",
    "VEHICLE FLIGHT",
    "AUTOMATIC NOCLIP",
    "STATIONARY HOVER",
    "VEHICLE ANTI-SPIN"
}) do
    label(flyPage,name,14,WHITE)
end

local flyControls = label(flyPage,"WASD: MOVE\nSPACE: UP | CTRL: DOWN",13,GRAY)
flyControls.Size = UDim2.new(1,0,0,50)

-- ESP TAB

local espPage = pages.ESP

label(espPage,"D E A T H - E S P",20,RED)
featureButton(espPage,"ESP","ESP MASTER")

local espOptions = {
    {"PlayerESP","PLAYER ESP"},
    {"Username","USERNAME"},
    {"DisplayName","DISPLAY NAME"},
    {"Distance","DISTANCE"},
    {"Health","LIVE HEALTH"}
}

for _,option in ipairs(espOptions) do
    local key,name = option[1],option[2]
    local b = button(espPage,name)

    paintToggle(b,name,espSettings[key])

    connect(b.Activated,function()
        espSettings[key] = not espSettings[key]
        paintToggle(b,name,espSettings[key])
    end)
end

label(espPage,"RIGHT SHIFT: TOGGLE ESP",13,GRAY)

-- TELEPORT ENGINE

local function teleportTo(cf)
    local ch,hum,r = character(LP)

    if not ch or not hum or not r or hum.Health <= 0 then
        notify("Character unavailable",RED)
        return false
    end

    if hum.SeatPart then
        notify("Exit your vehicle before teleporting",RED)
        return false
    end

    clearFlight()

    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero

    ch:PivotTo(cf)
    idleStart = time()

    return true
end

-- CHECKPOINTS TAB

local cpPage = pages.Checkpoints

label(cpPage,"D E A T H - C H E C K P O I N T S",18,RED)

local cpCount = label(cpPage,"0/10 LOCATIONS SAVED",13,GRAY)

local function updateCheckpointCount()
    local count = 0

    for _ in pairs(checkpoints) do
        count += 1
    end

    cpCount.Text = count.."/10 LOCATIONS SAVED"
    checkpointOpen.Text = "CHECKPOINTS: "..count.."/10"
end

for i = 1,10 do
    local slot = card(cpPage,88)

    local number = label(slot,string.format("%02d",i),15,RED)
    number.Size = UDim2.fromOffset(32,32)
    number.Position = UDim2.fromOffset(4,5)

    local nameBox = textBox(slot,string.format("Checkpoint %02d",i))
    nameBox.Position = UDim2.fromOffset(40,5)
    nameBox.Size = UDim2.new(1,-82,0,32)

    local savedMark = label(slot,"EMPTY",10,GRAY)
    savedMark.Size = UDim2.fromOffset(40,32)
    savedMark.Position = UDim2.new(1,-41,0,5)

    local actions = new("Frame",slot,{
        Size = UDim2.new(1,-12,0,32),
        Position = UDim2.fromOffset(6,45),
        BackgroundTransparency = 1
    })

    new("UIGridLayout",actions,{
        CellSize = UDim2.new(1/3,-4,1,0),
        CellPadding = UDim2.fromOffset(4,0)
    })

    local save = button(actions,"S A V E",function()
        local ch,hum,r = character(LP)

        if not ch or not hum or not r or hum.Health <= 0 then
            notify("Character unavailable",RED)
            return
        end

        local cam = workspace.CurrentCamera

        checkpoints[i] = {
            CFrame = ch:GetPivot(),
            Camera = cam and cam.CFrame
        }

        savedMark.Text = "SAVED"
        savedMark.TextColor3 = GREEN

        updateCheckpointCount()
        notify("Saved: "..nameBox.Text,GREEN)
    end)

    save.BackgroundColor3 = C(20,60,35)
    save.TextColor3 = GREEN

    local tp = button(actions,"T P",function()
        local data = checkpoints[i]

        if not data then
            notify("Checkpoint is empty",RED)
            return
        end

        if teleportTo(data.CFrame) then
            local cam = workspace.CurrentCamera

            if cam and data.Camera then
                cam.CFrame = data.Camera
            end

            notify("Teleported: "..nameBox.Text,GREEN)
        end
    end)

    tp.BackgroundColor3 = C(23,44,73)
    tp.TextColor3 = C(110,185,255)

    local delete = button(actions,"D E L",function()
        checkpoints[i] = nil

        savedMark.Text = "EMPTY"
        savedMark.TextColor3 = GRAY

        updateCheckpointCount()
        notify("Deleted: "..nameBox.Text,RED)
    end)

    delete.BackgroundColor3 = C(75,20,29)
    delete.TextColor3 = RED
end

button(cpPage,"RELOAD CHARACTER",function()
    local _,hum,r = character(LP)

    clearFlight()

    notify(hum and r and "Character reference refreshed" or "Character unavailable",
        hum and r and GREEN or RED)
end)

-- PLAYERS TAB

local playerPage = pages.Players

label(playerPage,"D E A T H - P L A Y E R  T P",18,RED)

local search = textBox(playerPage,"")
search.PlaceholderText = "Search players..."

local playerCount = label(playerPage,"0 PLAYERS",12,GRAY)

local list = new("ScrollingFrame",playerPage,{
    Size = UDim2.new(1,0,0,165),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0,
    CanvasSize = UDim2.fromOffset(0,0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = RED
})

corner(list,8)
vertical(list,4)

local targetCard = card(playerPage,86)

local avatar = new("ImageLabel",targetCard,{
    Size = UDim2.fromOffset(64,64),
    Position = UDim2.fromOffset(10,10),
    BackgroundColor3 = C(45,15,22)
})

corner(avatar,8)

local targetName = label(targetCard,"SELECT A PLAYER",17,RED)
targetName.Position = UDim2.fromOffset(82,6)
targetName.Size = UDim2.new(1,-90,0,24)
targetName.TextXAlignment = Enum.TextXAlignment.Left

local targetUser = label(targetCard,"",12,GRAY)
targetUser.Position = UDim2.fromOffset(82,30)
targetUser.Size = UDim2.new(1,-90,0,20)
targetUser.TextXAlignment = Enum.TextXAlignment.Left

local targetInfo = label(targetCard,"",13,GREEN)
targetInfo.Position = UDim2.fromOffset(82,52)
targetInfo.Size = UDim2.new(1,-90,0,24)
targetInfo.TextXAlignment = Enum.TextXAlignment.Left

local function thumbnail(p)
    return "rbxthumb://type=AvatarHeadShot&id="..p.UserId.."&w=150&h=150"
end

local oldSubject
local oldCameraType
local spectateButton

local function stopSpectate()
    if not spectating then return end

    spectating = false

    local cam = workspace.CurrentCamera
    local _,hum = character(LP)

    if cam then
        cam.CameraType = oldCameraType or Enum.CameraType.Custom

        if oldSubject and oldSubject.Parent then
            cam.CameraSubject = oldSubject
        elseif hum then
            cam.CameraSubject = hum
        end
    end

    if spectateButton then
        spectateButton.Text = "S P E C T A T E"
    end

    oldSubject = nil
    oldCameraType = nil
end

local playerRows = {}

local function updatePlayerList()
    local count = 0
    local query = string.lower(search.Text)
    local _,_,myRoot = character(LP)

    for i,p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end

        count += 1

        local row = playerRows[p]

        if not row then
            local b = button(list,"")
            b.Size = UDim2.new(1,-6,0,42)
            b.TextXAlignment = Enum.TextXAlignment.Left

            local icon = new("ImageLabel",b,{
                Size = UDim2.fromOffset(34,34),
                Position = UDim2.fromOffset(4,4),
                BackgroundTransparency = 1,
                Image = thumbnail(p)
            })

            corner(icon,6)

            local text = label(b,"",12,WHITE)
            text.Position = UDim2.fromOffset(45,0)
            text.Size = UDim2.new(1,-50,1,0)
            text.TextXAlignment = Enum.TextXAlignment.Left

            row = {button = b,text = text}
            playerRows[p] = row

            connect(b.Activated,function()
                stopSpectate()
                selectedPlayer = p
                notify("Selected: "..p.DisplayName)
            end)
        end

        local _,hum,r = character(p)

        local distance = myRoot and r
            and math.floor((myRoot.Position-r.Position).Magnitude)
            or nil

        row.button.LayoutOrder = i

        row.button.Visible = string.find(
            string.lower(p.Name.." "..p.DisplayName),
            query,1,true
        ) ~= nil

        row.button.BackgroundColor3 = selectedPlayer == p
            and C(75,17,25) or C(29,29,34)

        row.text.Text = p.DisplayName.." @"..p.Name..
            "\n"..(distance and distance.." studs" or "Unavailable")
    end

    playerCount.Text = count.." PLAYERS"

    if selectedPlayer and selectedPlayer.Parent == Players then
        local p = selectedPlayer
        local _,hum,r = character(p)

        targetName.Text = p.DisplayName
        targetUser.Text = "@"..p.Name
        avatar.Image = thumbnail(p)

        local distance = myRoot and r
            and math.floor((myRoot.Position-r.Position).Magnitude)
            or 0

        targetInfo.Text = hum
            and math.floor(hum.Health).."/"..
            math.floor(hum.MaxHealth).." HP | "..distance.." studs"
            or "Character unavailable"

        if spectating and hum and hum.Health > 0 then
            local cam = workspace.CurrentCamera

            if cam then
                cam.CameraSubject = hum
            end
        end
    else
        stopSpectate()
        selectedPlayer = nil

        avatar.Image = ""
        targetName.Text = "SELECT A PLAYER"
        targetUser.Text = ""
        targetInfo.Text = ""
    end
end

connect(search:GetPropertyChangedSignal("Text"),updatePlayerList)

local playerTP = button(playerPage,"T E L E P O R T",function()
    local ch,_,r = character(LP)
    local _,hum,target = character(selectedPlayer)

    if not selectedPlayer or not target or not hum or hum.Health <= 0 then
        notify("Select an available player",RED)
        return
    end

    if not ch or not r then
        notify("Character unavailable",RED)
        return
    end

    local previous = ch:GetPivot()
    local destination = target.CFrame*CFrame.new(0,0,4)

    if teleportTo(destination) then
        returnPosition = previous
        notify("Teleported to "..selectedPlayer.DisplayName,GREEN)
    end
end)

playerTP.BackgroundColor3 = C(175,25,40)

local playerReturn = button(playerPage,"R E T U R N",function()
    if not returnPosition then
        notify("No return location saved",RED)
        return
    end

    if teleportTo(returnPosition) then
        returnPosition = nil
        notify("Returned to previous location",GREEN)
    end
end)

playerReturn.BackgroundColor3 = C(23,44,73)

spectateButton = button(playerPage,"S P E C T A T E",function()
    if spectating then
        stopSpectate()
        notify("Spectate stopped")
        return
    end

    local _,hum = character(selectedPlayer)
    local cam = workspace.CurrentCamera

    if not hum or not cam or hum.Health <= 0 then
        notify("Select an available player",RED)
        return
    end

    oldSubject = cam.CameraSubject
    oldCameraType = cam.CameraType
    spectating = true

    cam.CameraType = Enum.CameraType.Custom
    cam.CameraSubject = hum
    spectateButton.Text = "S T O P  V I E W"

    notify("Spectating "..selectedPlayer.DisplayName,GREEN)
end)

connect(Players.PlayerAdded,function()
    updatePlayerList()
end)

connect(Players.PlayerRemoving,function(p)
    removeESP(p)

    if playerRows[p] then
        playerRows[p].button:Destroy()
        playerRows[p] = nil
    end

    if selectedPlayer == p then
        stopSpectate()
        selectedPlayer = nil
    end
end)

-- SETTINGS TAB

local settingsPage = pages.Settings

label(settingsPage,"D E A T H - S E T T I N G S",20,RED)

local bindButton = button(settingsPage,"MENU KEYBIND: "..menuKey.Name)

connect(bindButton.Activated,function()
    changingBind = true
    bindButton.Text = "PRESS A KEY..."
    notify("Press a new menu keybind")
end)

featureButton(settingsPage,"AFK","ANTI-AFK")
featureButton(settingsPage,"Fly","FLIGHT")
featureButton(settingsPage,"ESP","ESP")
featureButton(settingsPage,"Camera","EXTENDED CAMERA")

label(settingsPage,"THEME: DEATH CRIMSON",14,RED)
label(settingsPage,"REQUESTED MAX ZOOM: 99,999",13,GRAY)
label(settingsPage,"ESP KEYBIND: RIGHT SHIFT",13,GRAY)
label(settingsPage,"CUSTOM EMBLEM: CONFIGURED",12,GREEN)

-- GLOBAL KEYBINDS

connect(UIS.InputBegan,function(input,processed)
    if not running then return end

    if input.UserInputType ~= Enum.UserInputType.Keyboard then
        return
    end

    local key = input.KeyCode

    if not UIS:GetFocusedTextBox() then
        if movementKeys[key]
            or (state.Fly and key == Enum.KeyCode.LeftControl) then
            idleStart = time()
        end
    end

    if changingBind then
        if key == Enum.KeyCode.Escape then
            changingBind = false
            bindButton.Text = "MENU KEYBIND: "..menuKey.Name
            return
        end

        if movementKeys[key]
            or key == Enum.KeyCode.RightShift
            or key == Enum.KeyCode.LeftControl then

            notify("Choose a non-movement key",RED)
            return
        end

        menuKey = key
        changingBind = false
        bindButton.Text = "MENU KEYBIND: "..key.Name

        notify("Menu keybind updated",GREEN)
        return
    end

    if processed or UIS:GetFocusedTextBox() then return end

    if key == menuKey then
        hideHub()
    elseif key == Enum.KeyCode.RightShift then
        toggleFeature("ESP")
    end
end)

-- RESPAWN HANDLING

connect(LP.CharacterRemoving,function()
    clearFlight()
    idleStart = time()
    returnPosition = nil
end)

connect(LP.CharacterAdded,function()
    idleStart = time()
    applyCamera()
    notify("Character reloaded",GREEN)
end)

-- MAIN UPDATE LOOP

local elapsed = 0

connect(RS.Heartbeat,function(dt)
    if not running then return end

    updateAFK()
    elapsed += dt

    if elapsed >= 0.2 then
        elapsed = 0

        updateESP()
        updatePlayerList()
        resize()
    end
end)

-- UNIVERSAL UNLOAD

local unload = button(main,"U N L O A D  A L L")

unload.Position = UDim2.new(0,12,1,-55)
unload.Size = UDim2.new(1,-24,0,32)
unload.BackgroundColor3 = C(175,22,35)
unload.TextColor3 = WHITE

border(unload,RED,1)

local footer = label(main,"D E A T H  S C R I P T S | V9.0",10,GRAY)
footer.Position = UDim2.new(0,0,1,-22)
footer.Size = UDim2.new(1,0,0,20)

connect(unload.Activated,function()
    if not running then return end

    running = false

    state.AFK = false
    state.Fly = false
    state.ESP = false
    state.Camera = false

    clearFlight()
    clearESP()
    stopSpectate()
    applyCamera()

    for _,c in ipairs(connections) do
        c:Disconnect()
    end

    table.clear(connections)
    table.clear(checkpoints)
    table.clear(playerRows)

    gui:Destroy()

    print("DEATH MISC V9 Unloaded")
end)

-- INITIALIZE

refreshToggles()
updatePlayerList()
openTab("Home")

print("DEATH MISC V9 - UNIVERSAL HUB LOADED")
