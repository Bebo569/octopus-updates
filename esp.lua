--// Octopus Hub v3.0 — ESP + Aimbot + Silent Aim + Wall Bang + UI
--// Toggle UI: Right Alt | Kill Switch: End

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local KILLED = false

----------------------------------------------------------------
-- CONFIG
----------------------------------------------------------------
local Config = {
    ESP = {
        Enabled = true,
        ShowBox = true,
        ShowName = true,
        ShowHealth = true,
        ShowDistance = true,
        ShowTracers = false,
        BoxColor = Color3.fromRGB(255, 50, 50),
        NameColor = Color3.fromRGB(255, 255, 255),
        TracerColor = Color3.fromRGB(255, 255, 0),
        MaxDistance = 2000,
        TeamCheck = false,
    },
    Aimbot = {
        Enabled = false,
        Key = Enum.UserInputType.MouseButton2,
        FOV = 120,
        ShowFOV = true,
        Smoothness = 5,
        TargetPart = "Head",
        TeamCheck = false,
        Prediction = 0,
        FOVColor = Color3.fromRGB(255, 255, 255),
    },
    SilentAim = {
        Enabled = false,
        FOV = 150,
        ShowFOV = true,
        TargetPart = "Head",
        TeamCheck = false,
        Prediction = 0.1,
        FOVColor = Color3.fromRGB(255, 100, 255),
        HitChance = 100,
    },
    WallBang = {
        Enabled = false,
        Method = "Raycast",
    },
}

----------------------------------------------------------------
-- UTILITY
----------------------------------------------------------------
local function getHealthColor(ratio)
    if ratio > 0.5 then
        return Color3.fromRGB(math.floor(255 * (1 - ratio) * 2), 255, 0)
    else
        return Color3.fromRGB(255, math.floor(255 * ratio * 2), 0)
    end
end

local function isAlive(character)
    if not character then return false end
    local hum = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    return hum and root and hum.Health > 0
end

local function getClosestPlayerInFOV(fovRadius, targetPartName, teamCheck)
    local closest = nil
    local closestDist = fovRadius
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if teamCheck and player.Team == LocalPlayer.Team then continue end

        local char = player.Character
        if not isAlive(char) then continue end

        local part = char:FindFirstChild(targetPartName)
            or char:FindFirstChild("HumanoidRootPart")
        if not part then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
        if dist < closestDist then
            closestDist = dist
            closest = {Player = player, Part = part}
        end
    end

    return closest
end

----------------------------------------------------------------
-- UI FRAMEWORK
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OctopusHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
end
ScreenGui.Parent = game:GetService("CoreGui")

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 440, 0, 480)
Main.Position = UDim2.new(0.5, -220, 0.5, -240)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Visible = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Color3.fromRGB(100, 60, 200)
mainStroke.Thickness = 1.5
mainStroke.Transparency = 0.3

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -20, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "OCTOPUS HUB"
TitleLabel.TextColor3 = Color3.fromRGB(160, 120, 255)
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local VersionLabel = Instance.new("TextLabel")
VersionLabel.Size = UDim2.new(0, 60, 1, 0)
VersionLabel.Position = UDim2.new(1, -75, 0, 0)
VersionLabel.BackgroundTransparency = 1
VersionLabel.Text = "v3.0"
VersionLabel.TextColor3 = Color3.fromRGB(100, 100, 120)
VersionLabel.TextSize = 12
VersionLabel.Font = Enum.Font.Gotham
VersionLabel.Parent = TitleBar

-- Status indicator
local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(1, -88, 0.5, -4)
StatusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
StatusDot.BorderSizePixel = 0
StatusDot.Parent = TitleBar
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

-- Dragging
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Tab system
local TabHolder = Instance.new("Frame")
TabHolder.Size = UDim2.new(1, -20, 0, 32)
TabHolder.Position = UDim2.new(0, 10, 0, 48)
TabHolder.BackgroundTransparency = 1
TabHolder.Parent = Main

local tabLayout = Instance.new("UIListLayout", TabHolder)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)

local tabs = {}
local pages = {}
local activeTab = nil

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 78, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(140, 140, 160)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamMedium
    btn.AutoButtonColor = false
    btn.Parent = TabHolder
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -20, 1, -100)
    page.Position = UDim2.new(0, 10, 0, 90)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(100, 60, 200)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Main

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    Instance.new("UIPadding", page).PaddingTop = UDim.new(0, 4)

    tabs[name] = btn
    pages[name] = page

    btn.MouseButton1Click:Connect(function()
        for n, t in pairs(tabs) do
            t.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
            t.TextColor3 = Color3.fromRGB(140, 140, 160)
            pages[n].Visible = false
        end
        btn.BackgroundColor3 = Color3.fromRGB(100, 60, 200)
        btn.TextColor3 = Color3.new(1, 1, 1)
        page.Visible = true
        activeTab = name
    end)

    return page
end

-- UI element builders

local function addSection(parent, text, order)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = "  " .. text
    label.TextColor3 = Color3.fromRGB(100, 60, 200)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.LayoutOrder = order
    label.Parent = parent
end

local function addToggle(parent, text, default, order, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    holder.BorderSizePixel = 0
    holder.LayoutOrder = order
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 210)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local toggleBG = Instance.new("Frame")
    toggleBG.Size = UDim2.new(0, 38, 0, 20)
    toggleBG.Position = UDim2.new(1, -50, 0.5, -10)
    toggleBG.BackgroundColor3 = default and Color3.fromRGB(100, 60, 200) or Color3.fromRGB(50, 50, 65)
    toggleBG.BorderSizePixel = 0
    toggleBG.Parent = holder
    Instance.new("UICorner", toggleBG).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 16, 0, 16)
    circle.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    circle.BackgroundColor3 = Color3.new(1, 1, 1)
    circle.BorderSizePixel = 0
    circle.Parent = toggleBG
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local state = default
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = holder

    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(toggleBG, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Color3.fromRGB(100, 60, 200) or Color3.fromRGB(50, 50, 65)
        }):Play()
        TweenService:Create(circle, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        callback(state)
    end)
end

local function addSlider(parent, text, min, max, default, order, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 50)
    holder.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    holder.BorderSizePixel = 0
    holder.LayoutOrder = order
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 0, 20)
    label.Position = UDim2.new(0, 12, 0, 4)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 210)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0, 50, 0, 20)
    valLabel.Position = UDim2.new(1, -60, 0, 4)
    valLabel.BackgroundTransparency = 1
    valLabel.Text = tostring(default)
    valLabel.TextColor3 = Color3.fromRGB(100, 60, 200)
    valLabel.TextSize = 13
    valLabel.Font = Enum.Font.GothamBold
    valLabel.Parent = holder

    local sliderBG = Instance.new("Frame")
    sliderBG.Size = UDim2.new(1, -24, 0, 6)
    sliderBG.Position = UDim2.new(0, 12, 0, 34)
    sliderBG.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    sliderBG.BorderSizePixel = 0
    sliderBG.Parent = holder
    Instance.new("UICorner", sliderBG).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    local ratio = (default - min) / (max - min)
    fill.Size = UDim2.new(ratio, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 60, 200)
    fill.BorderSizePixel = 0
    fill.Parent = sliderBG
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 20)
    sliderBtn.Position = UDim2.new(0, 0, 0, -10)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderBG

    local sliding = false
    sliderBtn.MouseButton1Down:Connect(function() sliding = true end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end)

    RunService.RenderStepped:Connect(function()
        if not sliding then return end
        local mx = Mouse.X
        local abs = sliderBG.AbsolutePosition.X
        local w = sliderBG.AbsoluteSize.X
        local r = math.clamp((mx - abs) / w, 0, 1)
        fill.Size = UDim2.new(r, 0, 1, 0)
        local val = math.floor(min + (max - min) * r)
        valLabel.Text = tostring(val)
        callback(val)
    end)
end

local function addDropdown(parent, text, options, default, order, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    holder.BorderSizePixel = 0
    holder.LayoutOrder = order
    holder.ClipsDescendants = true
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 0, 34)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 210)
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local selected = Instance.new("TextButton")
    selected.Size = UDim2.new(0.4, 0, 0, 26)
    selected.Position = UDim2.new(0.55, 0, 0, 4)
    selected.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    selected.BorderSizePixel = 0
    selected.Text = default
    selected.TextColor3 = Color3.fromRGB(180, 180, 200)
    selected.TextSize = 12
    selected.Font = Enum.Font.Gotham
    selected.Parent = holder
    Instance.new("UICorner", selected).CornerRadius = UDim.new(0, 4)

    local open = false
    selected.MouseButton1Click:Connect(function()
        open = not open
        local totalH = 34 + (open and #options * 26 or 0)
        TweenService:Create(holder, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, totalH)}):Play()
    end)

    for i, opt in ipairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Size = UDim2.new(0.4, 0, 0, 24)
        optBtn.Position = UDim2.new(0.55, 0, 0, 32 + (i - 1) * 26)
        optBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
        optBtn.BorderSizePixel = 0
        optBtn.Text = opt
        optBtn.TextColor3 = Color3.fromRGB(160, 160, 180)
        optBtn.TextSize = 12
        optBtn.Font = Enum.Font.Gotham
        optBtn.Parent = holder
        Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 4)

        optBtn.MouseButton1Click:Connect(function()
            selected.Text = opt
            open = false
            TweenService:Create(holder, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, 34)}):Play()
            callback(opt)
        end)
    end
end

----------------------------------------------------------------
-- PAGES
----------------------------------------------------------------
local espPage = createTab("ESP")
local aimPage = createTab("Aimbot")
local silentPage = createTab("Silent")
local miscPage = createTab("Misc")
local settingsPage = createTab("Config")

tabs["ESP"].BackgroundColor3 = Color3.fromRGB(100, 60, 200)
tabs["ESP"].TextColor3 = Color3.new(1, 1, 1)
espPage.Visible = true
activeTab = "ESP"

-- ESP page
addSection(espPage, "VISUALS", 1)
addToggle(espPage, "Enable ESP", Config.ESP.Enabled, 2, function(v) Config.ESP.Enabled = v end)
addToggle(espPage, "Box", Config.ESP.ShowBox, 3, function(v) Config.ESP.ShowBox = v end)
addToggle(espPage, "Name Tags", Config.ESP.ShowName, 4, function(v) Config.ESP.ShowName = v end)
addToggle(espPage, "Health Bar", Config.ESP.ShowHealth, 5, function(v) Config.ESP.ShowHealth = v end)
addToggle(espPage, "Distance", Config.ESP.ShowDistance, 6, function(v) Config.ESP.ShowDistance = v end)
addToggle(espPage, "Tracers", Config.ESP.ShowTracers, 7, function(v) Config.ESP.ShowTracers = v end)
addSlider(espPage, "Max Distance", 100, 5000, Config.ESP.MaxDistance, 8, function(v) Config.ESP.MaxDistance = v end)
addToggle(espPage, "Team Check", Config.ESP.TeamCheck, 9, function(v) Config.ESP.TeamCheck = v end)

-- Aimbot page
addSection(aimPage, "CAMERA AIMBOT", 1)
addToggle(aimPage, "Enable Aimbot", Config.Aimbot.Enabled, 2, function(v) Config.Aimbot.Enabled = v end)
addToggle(aimPage, "Show FOV Circle", Config.Aimbot.ShowFOV, 3, function(v) Config.Aimbot.ShowFOV = v end)
addSlider(aimPage, "FOV Radius", 20, 500, Config.Aimbot.FOV, 4, function(v) Config.Aimbot.FOV = v end)
addSlider(aimPage, "Smoothness", 1, 20, Config.Aimbot.Smoothness, 5, function(v) Config.Aimbot.Smoothness = v end)
addSlider(aimPage, "Prediction", 0, 20, Config.Aimbot.Prediction * 10, 6, function(v) Config.Aimbot.Prediction = v / 10 end)
addDropdown(aimPage, "Target Part", {"Head", "HumanoidRootPart", "UpperTorso"}, Config.Aimbot.TargetPart, 7, function(v) Config.Aimbot.TargetPart = v end)
addToggle(aimPage, "Team Check", Config.Aimbot.TeamCheck, 8, function(v) Config.Aimbot.TeamCheck = v end)

-- Silent Aim page
addSection(silentPage, "SILENT AIM", 1)
addToggle(silentPage, "Enable Silent Aim", Config.SilentAim.Enabled, 2, function(v) Config.SilentAim.Enabled = v end)
addToggle(silentPage, "Show FOV Circle", Config.SilentAim.ShowFOV, 3, function(v) Config.SilentAim.ShowFOV = v end)
addSlider(silentPage, "FOV Radius", 20, 600, Config.SilentAim.FOV, 4, function(v) Config.SilentAim.FOV = v end)
addSlider(silentPage, "Hit Chance %", 1, 100, Config.SilentAim.HitChance, 5, function(v) Config.SilentAim.HitChance = v end)
addSlider(silentPage, "Prediction", 0, 20, Config.SilentAim.Prediction * 10, 6, function(v) Config.SilentAim.Prediction = v / 10 end)
addDropdown(silentPage, "Target Part", {"Head", "HumanoidRootPart", "UpperTorso"}, Config.SilentAim.TargetPart, 7, function(v) Config.SilentAim.TargetPart = v end)
addToggle(silentPage, "Team Check", Config.SilentAim.TeamCheck, 8, function(v) Config.SilentAim.TeamCheck = v end)

-- Misc page (Wall Bang + Kill Switch)
addSection(miscPage, "WALL BANG", 1)
addToggle(miscPage, "Enable Wall Bang", Config.WallBang.Enabled, 2, function(v) Config.WallBang.Enabled = v end)
addDropdown(miscPage, "Method", {"Raycast", "FindPartOnRay", "Both"}, Config.WallBang.Method, 3, function(v) Config.WallBang.Method = v end)

addSection(miscPage, "KILL SWITCH", 5)

local killBtn = Instance.new("TextButton")
killBtn.Size = UDim2.new(1, 0, 0, 38)
killBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
killBtn.BorderSizePixel = 0
killBtn.Text = "DESTROY HUB  [End]"
killBtn.TextColor3 = Color3.new(1, 1, 1)
killBtn.TextSize = 14
killBtn.Font = Enum.Font.GothamBold
killBtn.AutoButtonColor = true
killBtn.LayoutOrder = 6
killBtn.Parent = miscPage
Instance.new("UICorner", killBtn).CornerRadius = UDim.new(0, 6)

-- Settings page
addSection(settingsPage, "KEYBINDS", 1)

local keybindInfo = Instance.new("TextLabel")
keybindInfo.Size = UDim2.new(1, 0, 0, 80)
keybindInfo.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
keybindInfo.BorderSizePixel = 0
keybindInfo.Text = "  Right Alt — Toggle UI\n  Right Click — Hold to Aim\n  End — Kill Switch (destroy all)\n  Silent Aim — Auto (hooks mouse)"
keybindInfo.TextColor3 = Color3.fromRGB(180, 180, 200)
keybindInfo.TextSize = 12
keybindInfo.Font = Enum.Font.Gotham
keybindInfo.TextXAlignment = Enum.TextXAlignment.Left
keybindInfo.TextYAlignment = Enum.TextYAlignment.Center
keybindInfo.LayoutOrder = 2
keybindInfo.Parent = settingsPage
Instance.new("UICorner", keybindInfo).CornerRadius = UDim.new(0, 6)

local credits = Instance.new("TextLabel")
credits.Size = UDim2.new(1, 0, 0, 40)
credits.BackgroundTransparency = 1
credits.Text = "Octopus Hub v3.0\nby Octopus"
credits.TextColor3 = Color3.fromRGB(80, 80, 100)
credits.TextSize = 12
credits.Font = Enum.Font.Gotham
credits.LayoutOrder = 10
credits.Parent = settingsPage

----------------------------------------------------------------
-- ESP RENDERING
----------------------------------------------------------------
local espObjects = {}

local function createDrawing(dtype, props)
    local obj = Drawing.new(dtype)
    for k, v in pairs(props) do obj[k] = v end
    return obj
end

local function createESPDrawings(player)
    if player == LocalPlayer then return end
    espObjects[player] = {
        BoxOutline = createDrawing("Square", {Color = Color3.new(0,0,0), Thickness = 2.5, Filled = false, Visible = false}),
        Box = createDrawing("Square", {Color = Config.ESP.BoxColor, Thickness = 1.5, Filled = false, Visible = false}),
        Name = createDrawing("Text", {Color = Config.ESP.NameColor, Size = 14, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false}),
        HealthBG = createDrawing("Square", {Color = Color3.new(0,0,0), Filled = true, Visible = false}),
        HealthBar = createDrawing("Square", {Color = Color3.fromRGB(0,255,0), Filled = true, Visible = false}),
        Distance = createDrawing("Text", {Color = Color3.fromRGB(200,200,200), Size = 13, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false}),
        Tracer = createDrawing("Line", {Color = Config.ESP.TracerColor, Thickness = 1, Visible = false}),
    }
end

local function removeESP(player)
    local data = espObjects[player]
    if not data then return end
    for _, obj in pairs(data) do obj:Remove() end
    espObjects[player] = nil
end

local function hideESP(data)
    for _, obj in pairs(data) do obj.Visible = false end
end

local function renderESP()
    for player, data in pairs(espObjects) do
        if not Config.ESP.Enabled or KILLED then hideESP(data); continue end

        local char = player.Character
        if not isAlive(char) then hideESP(data); continue end

        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")

        if Config.ESP.TeamCheck and player.Team == LocalPlayer.Team then hideESP(data); continue end

        local myChar = LocalPlayer.Character
        if not isAlive(myChar) then hideESP(data); continue end
        local myRoot = myChar:FindFirstChild("HumanoidRootPart")

        local dist = (root.Position - myRoot.Position).Magnitude
        if dist > Config.ESP.MaxDistance then hideESP(data); continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen then hideESP(data); continue end

        local headScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local legScreen = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
        local boxH = math.abs(headScreen.Y - legScreen.Y)
        local boxW = boxH * 0.55
        local bx = screenPos.X - boxW / 2
        local by = headScreen.Y

        if Config.ESP.ShowBox then
            data.BoxOutline.Size = Vector2.new(boxW, boxH)
            data.BoxOutline.Position = Vector2.new(bx, by)
            data.BoxOutline.Visible = true
            data.Box.Size = Vector2.new(boxW, boxH)
            data.Box.Position = Vector2.new(bx, by)
            data.Box.Color = Config.ESP.BoxColor
            data.Box.Visible = true
        else
            data.Box.Visible = false
            data.BoxOutline.Visible = false
        end

        if Config.ESP.ShowName then
            data.Name.Text = player.DisplayName
            data.Name.Position = Vector2.new(screenPos.X, by - 16)
            data.Name.Visible = true
        else
            data.Name.Visible = false
        end

        if Config.ESP.ShowHealth then
            local hr = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            local bw = 3
            data.HealthBG.Size = Vector2.new(bw, boxH)
            data.HealthBG.Position = Vector2.new(bx - bw - 3, by)
            data.HealthBG.Visible = true
            local fh = boxH * hr
            data.HealthBar.Size = Vector2.new(bw - 1, fh)
            data.HealthBar.Position = Vector2.new(bx - bw - 2.5, by + (boxH - fh))
            data.HealthBar.Color = getHealthColor(hr)
            data.HealthBar.Visible = true
        else
            data.HealthBG.Visible = false
            data.HealthBar.Visible = false
        end

        if Config.ESP.ShowDistance then
            data.Distance.Text = string.format("[%d studs]", math.floor(dist))
            data.Distance.Position = Vector2.new(screenPos.X, by + boxH + 2)
            data.Distance.Visible = true
        else
            data.Distance.Visible = false
        end

        if Config.ESP.ShowTracers then
            local vp = Camera.ViewportSize
            data.Tracer.From = Vector2.new(vp.X / 2, vp.Y)
            data.Tracer.To = Vector2.new(screenPos.X, by + boxH)
            data.Tracer.Color = Config.ESP.TracerColor
            data.Tracer.Visible = true
        else
            data.Tracer.Visible = false
        end
    end
end

----------------------------------------------------------------
-- AIMBOT
----------------------------------------------------------------
local fovCircle = Drawing.new("Circle")
fovCircle.Color = Config.Aimbot.FOVColor
fovCircle.Thickness = 1
fovCircle.Filled = false
fovCircle.Transparency = 0.6
fovCircle.Visible = false

local aiming = false

local function updateAimbot()
    local vp = Camera.ViewportSize
    fovCircle.Position = Vector2.new(vp.X / 2, vp.Y / 2)
    fovCircle.Radius = Config.Aimbot.FOV
    fovCircle.Color = Config.Aimbot.FOVColor
    fovCircle.Visible = Config.Aimbot.Enabled and Config.Aimbot.ShowFOV and not KILLED

    if KILLED or not Config.Aimbot.Enabled or not aiming then return end

    local result = getClosestPlayerInFOV(Config.Aimbot.FOV, Config.Aimbot.TargetPart, Config.Aimbot.TeamCheck)
    if not result then return end

    local targetPos = result.Part.Position
    if Config.Aimbot.Prediction > 0 then
        local vel = result.Part.AssemblyLinearVelocity or result.Part.Velocity or Vector3.zero
        targetPos = targetPos + vel * Config.Aimbot.Prediction
    end

    local aimCF = CFrame.lookAt(Camera.CFrame.Position, targetPos)
    local smooth = math.clamp(Config.Aimbot.Smoothness, 1, 20)
    Camera.CFrame = Camera.CFrame:Lerp(aimCF, 1 / smooth)
end

----------------------------------------------------------------
-- SILENT AIM
----------------------------------------------------------------
local silentFOV = Drawing.new("Circle")
silentFOV.Color = Config.SilentAim.FOVColor
silentFOV.Thickness = 1
silentFOV.Filled = false
silentFOV.Transparency = 0.5
silentFOV.Visible = false

local function getSilentTarget()
    if KILLED or not Config.SilentAim.Enabled then return nil end
    if math.random(1, 100) > Config.SilentAim.HitChance then return nil end

    local result = getClosestPlayerInFOV(
        Config.SilentAim.FOV,
        Config.SilentAim.TargetPart,
        Config.SilentAim.TeamCheck
    )
    if not result then return nil end

    local targetPos = result.Part.Position
    if Config.SilentAim.Prediction > 0 then
        local vel = result.Part.AssemblyLinearVelocity or result.Part.Velocity or Vector3.zero
        targetPos = targetPos + vel * Config.SilentAim.Prediction
    end

    return result.Part, targetPos
end

local function updateSilentFOV()
    local vp = Camera.ViewportSize
    silentFOV.Position = Vector2.new(vp.X / 2, vp.Y / 2)
    silentFOV.Radius = Config.SilentAim.FOV
    silentFOV.Color = Config.SilentAim.FOVColor
    silentFOV.Visible = Config.SilentAim.Enabled and Config.SilentAim.ShowFOV and not KILLED
end

-- Hook mouse.Hit and mouse.Target for silent aim
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
    local method = getnamecallmethod()

    if KILLED then
        return oldNamecall(self, ...)
    end

    if Config.SilentAim.Enabled then
        if method == "FindPartOnRayWithIgnoreList"
        or method == "FindPartOnRayWithWhitelist"
        or method == "FindPartOnRay"
        or method == "Raycast" then
            local part, targetPos = getSilentTarget()
            if part then
                local args = {...}
                if method == "Raycast" then
                    local origin = args[1]
                    if typeof(origin) == "Vector3" then
                        local dir = (targetPos - origin).Unit * (targetPos - origin).Magnitude
                        args[2] = dir
                        return oldNamecall(self, unpack(args))
                    end
                else
                    local ray = args[1]
                    if typeof(ray) == "Ray" then
                        local dir = (targetPos - ray.Origin).Unit * 1000
                        args[1] = Ray.new(ray.Origin, dir)
                        return oldNamecall(self, unpack(args))
                    end
                end
            end
        end
    end

    return oldNamecall(self, ...)
end))

-- Hook mouse index for Target and Hit
local oldIndex
oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
    if KILLED then
        return oldIndex(self, key)
    end

    if Config.SilentAim.Enabled and self == Mouse then
        if key == "Target" or key == "Hit" then
            local part, targetPos = getSilentTarget()
            if part then
                if key == "Target" then
                    return part
                elseif key == "Hit" then
                    return CFrame.new(targetPos)
                end
            end
        end
    end

    return oldIndex(self, key)
end))

----------------------------------------------------------------
-- WALL BANG
----------------------------------------------------------------
local oldWBNamecall
local wallBangHooked = false

local function setupWallBang()
    if wallBangHooked then return end
    wallBangHooked = true

    oldWBNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()

        if KILLED or not Config.WallBang.Enabled then
            return oldWBNamecall(self, ...)
        end

        local shouldHook = false
        if Config.WallBang.Method == "Raycast" and method == "Raycast" then
            shouldHook = true
        elseif Config.WallBang.Method == "FindPartOnRay" and (
            method == "FindPartOnRay" or
            method == "FindPartOnRayWithIgnoreList" or
            method == "FindPartOnRayWithWhitelist"
        ) then
            shouldHook = true
        elseif Config.WallBang.Method == "Both" then
            if method == "Raycast" or method == "FindPartOnRay"
            or method == "FindPartOnRayWithIgnoreList"
            or method == "FindPartOnRayWithWhitelist" then
                shouldHook = true
            end
        end

        if shouldHook and self == workspace then
            local args = {...}

            if method == "Raycast" then
                local origin = args[1]
                local direction = args[2]
                local params = args[3]

                if typeof(params) == "RaycastParams" then
                    local newParams = RaycastParams.new()
                    newParams.FilterType = Enum.RaycastFilterType.Exclude
                    newParams.FilterDescendantsInstances = {}
                    newParams.IgnoreWater = true

                    local allParts = {}
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            table.insert(allParts, player.Character)
                        end
                    end
                    newParams.FilterDescendantsInstances = allParts
                    newParams.FilterType = Enum.RaycastFilterType.Include

                    local result = workspace:Raycast(origin, direction, newParams)
                    if result then
                        return result
                    end
                end
            else
                local ray = args[1]
                if typeof(ray) == "Ray" then
                    local ignoreList = {}
                    for _, obj in ipairs(workspace:GetChildren()) do
                        if not obj:IsA("Model") then
                            table.insert(ignoreList, obj)
                        end
                    end

                    local part, pos, normal, material = workspace:FindPartOnRayWithIgnoreList(ray, ignoreList)
                    if part then
                        local charCheck = part:FindFirstAncestorWhichIsA("Model")
                        if charCheck and Players:GetPlayerFromCharacter(charCheck) then
                            return part, pos, normal, material
                        end
                    end
                end
            end
        end

        return oldWBNamecall(self, ...)
    end))
end

-- WallBang uses the same namecall. Merge into the silent aim hook.
-- The above is a fallback; the primary hook chain handles both.
-- Reconstruct combined hook:

-- Unhook the separate wallbang to avoid double-hook conflicts.
-- Instead, integrate wall bang logic into the main namecall.

-- Replace the main namecall hook with a combined one:
if oldNamecall then
    hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()

        if KILLED then
            return oldNamecall(self, ...)
        end

        -- Silent Aim hook
        if Config.SilentAim.Enabled then
            if method == "FindPartOnRayWithIgnoreList"
            or method == "FindPartOnRayWithWhitelist"
            or method == "FindPartOnRay"
            or method == "Raycast" then
                local part, targetPos = getSilentTarget()
                if part then
                    local args = {...}
                    if method == "Raycast" then
                        local origin = args[1]
                        if typeof(origin) == "Vector3" then
                            local dir = (targetPos - origin).Unit * (targetPos - origin).Magnitude
                            args[2] = dir
                            return oldNamecall(self, unpack(args))
                        end
                    else
                        local ray = args[1]
                        if typeof(ray) == "Ray" then
                            local dir = (targetPos - ray.Origin).Unit * 1000
                            args[1] = Ray.new(ray.Origin, dir)
                            return oldNamecall(self, unpack(args))
                        end
                    end
                end
            end
        end

        -- Wall Bang hook
        if Config.WallBang.Enabled and self == workspace then
            local shouldHook = false
            if Config.WallBang.Method == "Raycast" and method == "Raycast" then
                shouldHook = true
            elseif Config.WallBang.Method == "FindPartOnRay" and (
                method == "FindPartOnRay" or
                method == "FindPartOnRayWithIgnoreList" or
                method == "FindPartOnRayWithWhitelist"
            ) then
                shouldHook = true
            elseif Config.WallBang.Method == "Both" then
                if method == "Raycast" or method == "FindPartOnRay"
                or method == "FindPartOnRayWithIgnoreList"
                or method == "FindPartOnRayWithWhitelist" then
                    shouldHook = true
                end
            end

            if shouldHook then
                local args = {...}
                if method == "Raycast" then
                    local origin = args[1]
                    local direction = args[2]
                    local newParams = RaycastParams.new()
                    newParams.FilterType = Enum.RaycastFilterType.Include
                    local charList = {}
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= LocalPlayer and player.Character then
                            table.insert(charList, player.Character)
                        end
                    end
                    newParams.FilterDescendantsInstances = charList
                    newParams.IgnoreWater = true

                    local result = oldNamecall(self, origin, direction, newParams)
                    if result then
                        return result
                    end
                else
                    local ray = args[1]
                    if typeof(ray) == "Ray" then
                        local ignoreList = {}
                        for _, obj in ipairs(workspace:GetChildren()) do
                            if not obj:IsA("Model") or not Players:GetPlayerFromCharacter(obj) then
                                table.insert(ignoreList, obj)
                            end
                        end
                        return oldNamecall(self, ray, ignoreList)
                    end
                end
            end
        end

        return oldNamecall(self, ...)
    end))
end

----------------------------------------------------------------
-- KILL SWITCH
----------------------------------------------------------------
local connections = {}

local function killAll()
    KILLED = true

    -- Hide all ESP drawings
    for _, data in pairs(espObjects) do
        for _, obj in pairs(data) do
            obj.Visible = false
            obj:Remove()
        end
    end
    espObjects = {}

    -- Hide FOV circles
    fovCircle.Visible = false
    fovCircle:Remove()
    silentFOV.Visible = false
    silentFOV:Remove()

    -- Disable all features
    Config.ESP.Enabled = false
    Config.Aimbot.Enabled = false
    Config.SilentAim.Enabled = false
    Config.WallBang.Enabled = false

    -- Restore hooks
    if oldNamecall then
        hookmetamethod(game, "__namecall", oldNamecall)
    end
    if oldIndex then
        hookmetamethod(game, "__index", oldIndex)
    end

    -- Destroy GUI
    ScreenGui:Destroy()

    -- Disconnect render loop
    for _, conn in ipairs(connections) do
        if conn.Connected then
            conn:Disconnect()
        end
    end
end

killBtn.MouseButton1Click:Connect(killAll)

----------------------------------------------------------------
-- INPUT
----------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, processed)
    if KILLED then return end
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightAlt then
        Main.Visible = not Main.Visible
    end

    if input.KeyCode == Enum.KeyCode.End then
        killAll()
    end

    if input.UserInputType == Config.Aimbot.Key then
        aiming = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Config.Aimbot.Key then
        aiming = false
    end
end)

----------------------------------------------------------------
-- MAIN LOOP
----------------------------------------------------------------
for _, player in ipairs(Players:GetPlayers()) do
    createESPDrawings(player)
end
Players.PlayerAdded:Connect(createESPDrawings)
Players.PlayerRemoving:Connect(removeESP)

local renderConn = RunService.RenderStepped:Connect(function()
    if KILLED then return end
    renderESP()
    updateAimbot()
    updateSilentFOV()
end)

table.insert(connections, renderConn)
