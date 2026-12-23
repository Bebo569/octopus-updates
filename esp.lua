--// Octopus Hub v6.0
--// Toggle UI: Right Alt | Kill Switch: End | Fly: F

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local KILLED = false
local connections = {}

-- Executor compatibility
local hookFunc = hookmetamethod or hookfunction or nil
local newCC = newcclosure or function(f) return f end
local hasHookMeta = (typeof(hookmetamethod) == "function")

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
        ShowAimLine = true,
        AimLineColor = Color3.fromRGB(255, 50, 50),
        ShowLockOn = true,
    },
    WallBang = {
        Enabled = false,
    },
    TriggerBot = {
        Enabled = false,
        Delay = 50,
        FOV = 80,
        TargetPart = "Head",
        TeamCheck = false,
        BurstMode = false,
        BurstCount = 3,
    },
    Speed = {
        Enabled = false,
        WalkSpeed = 16,
        JumpPower = 50,
    },
    Fly = {
        Enabled = false,
        Speed = 80,
    },
    AntiKick = {
        Enabled = false,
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
-- ANTI-KICK (must be set up early)
----------------------------------------------------------------
local antiKickHooked = false
local oldKick = nil

local function setupAntiKick()
    if antiKickHooked then return end
    antiKickHooked = true

    -- Method 1: Hook Player:Kick via __namecall
    -- (handled in the combined namecall hook below)

    -- Method 2: Hook the Kick function directly
    pcall(function()
        local kickFn = Instance.new("Part").Destroy
        if typeof(LocalPlayer.Kick) == "function" then
            oldKick = hookfunction(LocalPlayer.Kick, newCC(function(self, ...)
                if KILLED then
                    if oldKick then return oldKick(self, ...) end
                    return
                end
                if Config.AntiKick.Enabled and self == LocalPlayer then
                    warn("[Octopus Hub] Kick blocked!")
                    return
                end
                if oldKick then return oldKick(self, ...) end
            end))
        end
    end)

    -- Method 3: Protect against TeleportService kick
    pcall(function()
        local TS = game:GetService("TeleportService")
        local oldTeleport = hookfunction(TS.TeleportToPlaceInstance, newCC(function(self, placeId, instanceId, ...)
            if Config.AntiKick.Enabled and not KILLED then
                warn("[Octopus Hub] Teleport kick blocked!")
                return
            end
            return oldTeleport(self, placeId, instanceId, ...)
        end))
    end)
end

pcall(setupAntiKick)

----------------------------------------------------------------
-- UI FRAMEWORK
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OctopusHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
    end
end)

local guiParent = game:FindFirstChild("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.Parent = guiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 480, 0, 510)
Main.Position = UDim2.new(0.5, -240, 0.5, -255)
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
VersionLabel.Text = "v6.0"
VersionLabel.TextColor3 = Color3.fromRGB(100, 100, 120)
VersionLabel.TextSize = 12
VersionLabel.Font = Enum.Font.Gotham
VersionLabel.Parent = TitleBar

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

-- Tab system with two rows
local TabRow1 = Instance.new("Frame")
TabRow1.Size = UDim2.new(1, -16, 0, 28)
TabRow1.Position = UDim2.new(0, 8, 0, 46)
TabRow1.BackgroundTransparency = 1
TabRow1.Parent = Main

local tabLayout1 = Instance.new("UIListLayout", TabRow1)
tabLayout1.FillDirection = Enum.FillDirection.Horizontal
tabLayout1.Padding = UDim.new(0, 4)

local TabRow2 = Instance.new("Frame")
TabRow2.Size = UDim2.new(1, -16, 0, 28)
TabRow2.Position = UDim2.new(0, 8, 0, 78)
TabRow2.BackgroundTransparency = 1
TabRow2.Parent = Main

local tabLayout2 = Instance.new("UIListLayout", TabRow2)
tabLayout2.FillDirection = Enum.FillDirection.Horizontal
tabLayout2.Padding = UDim.new(0, 4)

local tabs = {}
local pages = {}
local activeTab = nil

local function createTab(name, shortName, row)
    local displayName = shortName or name
    local parent = row == 2 and TabRow2 or TabRow1

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 68, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    btn.BorderSizePixel = 0
    btn.Text = displayName
    btn.TextColor3 = Color3.fromRGB(140, 140, 160)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamMedium
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -20, 1, -120)
    page.Position = UDim2.new(0, 10, 0, 112)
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

    local sliderConn = RunService.RenderStepped:Connect(function()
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
    table.insert(connections, sliderConn)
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
-- PAGES (Row 1: ESP, Aimbot, Silent, Trigger | Row 2: Fly, Misc, Config)
----------------------------------------------------------------
local espPage = createTab("ESP", "ESP", 1)
local aimPage = createTab("Aimbot", "Aimbot", 1)
local silentPage = createTab("Silent", "Silent", 1)
local triggerPage = createTab("Trigger", "Trigger", 1)
local flyPage = createTab("Fly", "Fly", 2)
local miscPage = createTab("Misc", "Misc", 2)
local settingsPage = createTab("Config", "Config", 2)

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

addSection(silentPage, "AIM ASSIST", 9)
addToggle(silentPage, "Aim Line", Config.SilentAim.ShowAimLine, 10, function(v) Config.SilentAim.ShowAimLine = v end)
addToggle(silentPage, "Lock-On Marker", Config.SilentAim.ShowLockOn, 11, function(v) Config.SilentAim.ShowLockOn = v end)

-- Trigger Bot page
addSection(triggerPage, "TRIGGER BOT", 1)
addToggle(triggerPage, "Enable Trigger Bot", Config.TriggerBot.Enabled, 2, function(v) Config.TriggerBot.Enabled = v end)
addSlider(triggerPage, "Delay (ms)", 0, 500, Config.TriggerBot.Delay, 3, function(v) Config.TriggerBot.Delay = v end)
addSlider(triggerPage, "FOV Radius", 10, 300, Config.TriggerBot.FOV, 4, function(v) Config.TriggerBot.FOV = v end)
addDropdown(triggerPage, "Target Part", {"Head", "HumanoidRootPart", "UpperTorso"}, Config.TriggerBot.TargetPart, 5, function(v) Config.TriggerBot.TargetPart = v end)
addToggle(triggerPage, "Burst Mode", Config.TriggerBot.BurstMode, 6, function(v) Config.TriggerBot.BurstMode = v end)
addSlider(triggerPage, "Burst Count", 1, 10, Config.TriggerBot.BurstCount, 7, function(v) Config.TriggerBot.BurstCount = v end)
addToggle(triggerPage, "Team Check", Config.TriggerBot.TeamCheck, 8, function(v) Config.TriggerBot.TeamCheck = v end)

-- Fly page
addSection(flyPage, "FLY HACK", 1)
addToggle(flyPage, "Enable Fly  [F]", Config.Fly.Enabled, 2, function(v)
    Config.Fly.Enabled = v
end)
addSlider(flyPage, "Fly Speed", 10, 500, Config.Fly.Speed, 3, function(v) Config.Fly.Speed = v end)

local flyInfo = Instance.new("TextLabel")
flyInfo.Size = UDim2.new(1, 0, 0, 60)
flyInfo.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
flyInfo.BorderSizePixel = 0
flyInfo.Text = "  WASD — Move direction\n  Space — Go up\n  Left Shift — Go down\n  F — Toggle fly on/off"
flyInfo.TextColor3 = Color3.fromRGB(150, 150, 170)
flyInfo.TextSize = 12
flyInfo.Font = Enum.Font.Gotham
flyInfo.TextXAlignment = Enum.TextXAlignment.Left
flyInfo.TextYAlignment = Enum.TextYAlignment.Center
flyInfo.LayoutOrder = 4
flyInfo.Parent = flyPage
Instance.new("UICorner", flyInfo).CornerRadius = UDim.new(0, 6)

-- Misc page
addSection(miscPage, "WALL BANG", 1)
addToggle(miscPage, "Enable Wall Bang", Config.WallBang.Enabled, 2, function(v) Config.WallBang.Enabled = v end)

addSection(miscPage, "SPEED HACK", 4)
addToggle(miscPage, "Enable Speed", Config.Speed.Enabled, 5, function(v) Config.Speed.Enabled = v end)
addSlider(miscPage, "Walk Speed", 16, 500, Config.Speed.WalkSpeed, 6, function(v) Config.Speed.WalkSpeed = v end)
addSlider(miscPage, "Jump Power", 50, 500, Config.Speed.JumpPower, 7, function(v) Config.Speed.JumpPower = v end)

addSection(miscPage, "ANTI-KICK", 9)
addToggle(miscPage, "Enable Anti-Kick", Config.AntiKick.Enabled, 10, function(v) Config.AntiKick.Enabled = v end)

addSection(miscPage, "KILL SWITCH", 12)

local killBtn = Instance.new("TextButton")
killBtn.Size = UDim2.new(1, 0, 0, 38)
killBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
killBtn.BorderSizePixel = 0
killBtn.Text = "DESTROY HUB  [End]"
killBtn.TextColor3 = Color3.new(1, 1, 1)
killBtn.TextSize = 14
killBtn.Font = Enum.Font.GothamBold
killBtn.AutoButtonColor = true
killBtn.LayoutOrder = 13
killBtn.Parent = miscPage
Instance.new("UICorner", killBtn).CornerRadius = UDim.new(0, 6)

-- Config page
addSection(settingsPage, "KEYBINDS", 1)

local keybindInfo = Instance.new("TextLabel")
keybindInfo.Size = UDim2.new(1, 0, 0, 120)
keybindInfo.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
keybindInfo.BorderSizePixel = 0
keybindInfo.Text = "  Right Alt — Toggle UI\n  Right Click — Hold to Aim\n  End — Kill Switch\n  F — Toggle Fly\n  Silent Aim — Bullet auto-redirects\n  Trigger Bot — Auto fires on target"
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
credits.Text = "Octopus Hub v6.0\nby Octopus"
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
        if not head then hideESP(data); continue end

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
local fovCircle = createDrawing("Circle", {
    Color = Config.Aimbot.FOVColor,
    Thickness = 1,
    Filled = false,
    Transparency = 0.6,
    Visible = false,
})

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
-- SILENT AIM + WALL BANG (combined hook with fallbacks)
----------------------------------------------------------------
local silentFOV = createDrawing("Circle", {
    Color = Config.SilentAim.FOVColor,
    Thickness = 1,
    Filled = false,
    Transparency = 0.5,
    Visible = false,
})

local aimLine = createDrawing("Line", {
    Color = Color3.fromRGB(255, 50, 50),
    Thickness = 1.5,
    Visible = false,
})

local lockCircle = createDrawing("Circle", {
    Color = Color3.fromRGB(255, 50, 50),
    Radius = 12,
    Thickness = 2,
    Filled = false,
    Visible = false,
})

local lockCross1 = createDrawing("Line", {
    Color = Color3.fromRGB(255, 50, 50),
    Thickness = 1.5,
    Visible = false,
})

local lockCross2 = createDrawing("Line", {
    Color = Color3.fromRGB(255, 50, 50),
    Thickness = 1.5,
    Visible = false,
})

local silentAimTarget = nil
local mouse1Held = false

local function getSilentTarget()
    if KILLED or not Config.SilentAim.Enabled then return nil, nil end

    local result = getClosestPlayerInFOV(
        Config.SilentAim.FOV,
        Config.SilentAim.TargetPart,
        Config.SilentAim.TeamCheck
    )
    if not result then return nil, nil end

    local targetPos = result.Part.Position
    if Config.SilentAim.Prediction > 0 then
        pcall(function()
            local vel = result.Part.AssemblyLinearVelocity
            if vel then
                targetPos = targetPos + vel * Config.SilentAim.Prediction
            end
        end)
    end

    return result.Part, targetPos
end

local function updateSilentFOV()
    local vp = Camera.ViewportSize
    silentFOV.Position = Vector2.new(vp.X / 2, vp.Y / 2)
    silentFOV.Radius = Config.SilentAim.FOV
    silentFOV.Color = Config.SilentAim.FOVColor
    silentFOV.Visible = Config.SilentAim.Enabled and Config.SilentAim.ShowFOV and not KILLED

    -- Cache target for hooks
    if Config.SilentAim.Enabled and not KILLED then
        local p, tp = getSilentTarget()
        silentAimTarget = p and {Part = p, Position = tp} or nil
    else
        silentAimTarget = nil
    end

    -- Aim line + lock-on visuals
    if silentAimTarget and Config.SilentAim.Enabled and not KILLED then
        local screenPos, onScreen = Camera:WorldToViewportPoint(silentAimTarget.Position)
        if onScreen then
            local vp = Camera.ViewportSize
            local center = Vector2.new(vp.X / 2, vp.Y / 2)
            local tgt = Vector2.new(screenPos.X, screenPos.Y)
            local col = Config.SilentAim.AimLineColor

            if Config.SilentAim.ShowAimLine then
                aimLine.From = center
                aimLine.To = tgt
                aimLine.Color = col
                aimLine.Visible = true
            else
                aimLine.Visible = false
            end

            if Config.SilentAim.ShowLockOn then
                lockCircle.Position = tgt
                lockCircle.Color = col
                lockCircle.Visible = true
                lockCross1.From = Vector2.new(tgt.X - 10, tgt.Y)
                lockCross1.To = Vector2.new(tgt.X + 10, tgt.Y)
                lockCross1.Color = col
                lockCross1.Visible = true
                lockCross2.From = Vector2.new(tgt.X, tgt.Y - 10)
                lockCross2.To = Vector2.new(tgt.X, tgt.Y + 10)
                lockCross2.Color = col
                lockCross2.Visible = true
            else
                lockCircle.Visible = false
                lockCross1.Visible = false
                lockCross2.Visible = false
            end
        else
            aimLine.Visible = false
            lockCircle.Visible = false
            lockCross1.Visible = false
            lockCross2.Visible = false
        end
    else
        aimLine.Visible = false
        lockCircle.Visible = false
        lockCross1.Visible = false
        lockCross2.Visible = false
    end
end

-- Hook setup with full fallback chain
local oldNamecall = nil
local oldIndex = nil
local namecallHooked = false
local indexHooked = false

if hasHookMeta then
    -- __namecall hook: Silent Aim + Wall Bang + Anti-Kick
    pcall(function()
        oldNamecall = hookmetamethod(game, "__namecall", newCC(function(self, ...)
            if KILLED then return oldNamecall(self, ...) end

            local method = getnamecallmethod()

            -- Anti-Kick: block Kick and Destroy on LocalPlayer
            if Config.AntiKick.Enabled then
                if (method == "Kick" or method == "Destroy") and self == LocalPlayer then
                    warn("[Octopus Hub] Kick blocked via namecall!")
                    return
                end
            end

            -- Silent Aim: intercept FireServer/InvokeServer (remote shooting)
            if method == "FireServer" or method == "InvokeServer" then
                if Config.SilentAim.Enabled and silentAimTarget and mouse1Held
                    and math.random(1, 100) <= Config.SilentAim.HitChance then
                    local targetPos = silentAimTarget.Position
                    local targetPart = silentAimTarget.Part
                    local args = {...}
                    local changed = false
                    for i, v in ipairs(args) do
                        if typeof(v) == "CFrame" then
                            args[i] = CFrame.new(targetPos) * v.Rotation
                            changed = true
                        elseif typeof(v) == "Vector3" then
                            args[i] = targetPos
                            changed = true
                        elseif typeof(v) == "Ray" then
                            local origin = v.Origin
                            args[i] = Ray.new(origin, (targetPos - origin).Unit * 1000)
                            changed = true
                        elseif typeof(v) == "Instance" and v:IsA("BasePart") then
                            args[i] = targetPart
                            changed = true
                        end
                    end
                    if changed then
                        return oldNamecall(self, unpack(args))
                    end
                end
                return oldNamecall(self, ...)
            end

            local isRayMethod = (
                method == "Raycast" or
                method == "FindPartOnRay" or
                method == "FindPartOnRayWithIgnoreList" or
                method == "FindPartOnRayWithWhitelist"
            )

            if not isRayMethod then
                return oldNamecall(self, ...)
            end

            -- Silent Aim: redirect ray toward cached target
            if Config.SilentAim.Enabled and silentAimTarget then
                local targetPos = silentAimTarget.Position
                local args = {...}

                if method == "Raycast" then
                    local origin = args[1]
                    if typeof(origin) == "Vector3" then
                        local newDir = (targetPos - origin)
                        args[2] = newDir.Unit * math.max(newDir.Magnitude, 500)
                        return oldNamecall(self, unpack(args))
                    end
                else
                    local ray = args[1]
                    if typeof(ray) == "Ray" then
                        local newDir = (targetPos - ray.Origin)
                        args[1] = Ray.new(ray.Origin, newDir.Unit * 1000)
                        return oldNamecall(self, unpack(args))
                    end
                end
            end

            -- Wall Bang: filter out walls, only hit characters
            if Config.WallBang.Enabled and self == workspace then
                local args = {...}

                if method == "Raycast" then
                    local origin = args[1]
                    local direction = args[2]
                    if typeof(origin) == "Vector3" then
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
                        if result then return result end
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

            return oldNamecall(self, ...)
        end))
        namecallHooked = true
    end)

    -- __index hook: Mouse.Hit / Mouse.Target redirect
    pcall(function()
        oldIndex = hookmetamethod(game, "__index", newCC(function(self, key)
            if KILLED then return oldIndex(self, key) end

            if Config.SilentAim.Enabled and silentAimTarget and self == Mouse then
                if key == "Target" then
                    return silentAimTarget.Part
                elseif key == "Hit" then
                    return CFrame.new(silentAimTarget.Position)
                elseif key == "UnitRay" then
                    local origin = Camera.CFrame.Position
                    local dir = (silentAimTarget.Position - origin).Unit
                    return Ray.new(origin, dir)
                end
            end

            return oldIndex(self, key)
        end))
        indexHooked = true
    end)
end

----------------------------------------------------------------
-- TRIGGER BOT
----------------------------------------------------------------
local lastTriggerTime = 0

local function updateTriggerBot()
    if KILLED or not Config.TriggerBot.Enabled then return end

    local now = tick()
    if (now - lastTriggerTime) * 1000 < Config.TriggerBot.Delay then return end

    local result = getClosestPlayerInFOV(
        Config.TriggerBot.FOV,
        Config.TriggerBot.TargetPart,
        Config.TriggerBot.TeamCheck
    )
    if not result then return end

    local myChar = LocalPlayer.Character
    if not isAlive(myChar) then return end
    local myHead = myChar:FindFirstChild("Head")
    if not myHead then return end

    local origin = myHead.Position
    local direction = (result.Part.Position - origin)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {myChar}

    local rayResult = workspace:Raycast(origin, direction, rayParams)

    if rayResult and rayResult.Instance then
        local hitChar = rayResult.Instance:FindFirstAncestorWhichIsA("Model")
        if hitChar and Players:GetPlayerFromCharacter(hitChar) then
            lastTriggerTime = now

            if Config.TriggerBot.BurstMode then
                task.spawn(function()
                    for i = 1, Config.TriggerBot.BurstCount do
                        if KILLED then break end
                        mouse1click()
                        if i < Config.TriggerBot.BurstCount then
                            task.wait(0.03)
                        end
                    end
                end)
            else
                mouse1click()
            end
        end
    end
end

----------------------------------------------------------------
-- SPEED HACK
----------------------------------------------------------------
local originalWalkSpeed = 16
local originalJumpPower = 50

local function updateSpeed()
    if KILLED then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if Config.Speed.Enabled then
        hum.WalkSpeed = Config.Speed.WalkSpeed
        hum.JumpPower = Config.Speed.JumpPower
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    if KILLED then return end
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    originalWalkSpeed = hum.WalkSpeed
    originalJumpPower = hum.JumpPower
    if Config.Speed.Enabled then
        task.wait(0.2)
        hum.WalkSpeed = Config.Speed.WalkSpeed
        hum.JumpPower = Config.Speed.JumpPower
    end
end)

----------------------------------------------------------------
-- FLY HACK
----------------------------------------------------------------
local flyBV = nil
local flyBG = nil
local flying = false
local flyKeys = {W = false, A = false, S = false, D = false, Space = false, LeftShift = false}

local function startFly()
    if flying then return end
    flying = true

    local char = LocalPlayer.Character
    if not char then flying = false; return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then flying = false; return end

    hum.PlatformStand = true

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = root

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBG.D = 100
    flyBG.P = 10000
    flyBG.CFrame = root.CFrame
    flyBG.Parent = root
end

local function stopFly()
    if not flying then return end
    flying = false

    pcall(function()
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
    end)

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

local function updateFly()
    if KILLED or not Config.Fly.Enabled or not flying then return end

    local char = LocalPlayer.Character
    if not char then stopFly(); return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then stopFly(); return end
    if not flyBV or not flyBV.Parent then stopFly(); return end

    local speed = Config.Fly.Speed
    local camCF = Camera.CFrame
    local direction = Vector3.zero

    if flyKeys.W then direction = direction + camCF.LookVector end
    if flyKeys.S then direction = direction - camCF.LookVector end
    if flyKeys.A then direction = direction - camCF.RightVector end
    if flyKeys.D then direction = direction + camCF.RightVector end
    if flyKeys.Space then direction = direction + Vector3.new(0, 1, 0) end
    if flyKeys.LeftShift then direction = direction - Vector3.new(0, 1, 0) end

    if direction.Magnitude > 0 then
        flyBV.Velocity = direction.Unit * speed
    else
        flyBV.Velocity = Vector3.zero
    end

    flyBG.CFrame = camCF
end

----------------------------------------------------------------
-- KILL SWITCH
----------------------------------------------------------------
local function killAll()
    KILLED = true

    Config.ESP.Enabled = false
    Config.Aimbot.Enabled = false
    Config.SilentAim.Enabled = false
    Config.WallBang.Enabled = false
    Config.TriggerBot.Enabled = false
    Config.Speed.Enabled = false
    Config.Fly.Enabled = false
    Config.AntiKick.Enabled = false

    stopFly()

    pcall(function()
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = originalWalkSpeed
                hum.JumpPower = originalJumpPower
            end
        end
    end)

    for _, data in pairs(espObjects) do
        for _, obj in pairs(data) do
            pcall(function() obj.Visible = false; obj:Remove() end)
        end
    end
    espObjects = {}

    pcall(function() fovCircle.Visible = false; fovCircle:Remove() end)
    pcall(function() silentFOV.Visible = false; silentFOV:Remove() end)
    pcall(function() aimLine.Visible = false; aimLine:Remove() end)
    pcall(function() lockCircle.Visible = false; lockCircle:Remove() end)
    pcall(function() lockCross1.Visible = false; lockCross1:Remove() end)
    pcall(function() lockCross2.Visible = false; lockCross2:Remove() end)

    pcall(function()
        if oldNamecall and namecallHooked then
            hookmetamethod(game, "__namecall", oldNamecall)
        end
    end)
    pcall(function()
        if oldIndex and indexHooked then
            hookmetamethod(game, "__index", oldIndex)
        end
    end)

    for _, conn in ipairs(connections) do
        pcall(function()
            if conn.Connected then conn:Disconnect() end
        end)
    end

    pcall(function() ScreenGui:Destroy() end)
end

killBtn.MouseButton1Click:Connect(killAll)

----------------------------------------------------------------
-- INPUT
----------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, processed)
    if KILLED then return end

    if input.KeyCode == Enum.KeyCode.End then
        killAll()
        return
    end

    -- Track mouse1 for silent aim remote interception
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        mouse1Held = true
    end

    -- Fly key tracking (even when GUI is focused)
    if input.KeyCode == Enum.KeyCode.W then flyKeys.W = true end
    if input.KeyCode == Enum.KeyCode.A then flyKeys.A = true end
    if input.KeyCode == Enum.KeyCode.S then flyKeys.S = true end
    if input.KeyCode == Enum.KeyCode.D then flyKeys.D = true end
    if input.KeyCode == Enum.KeyCode.Space then flyKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then flyKeys.LeftShift = true end

    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightAlt then
        Main.Visible = not Main.Visible
    end

    if input.KeyCode == Enum.KeyCode.F then
        Config.Fly.Enabled = not Config.Fly.Enabled
        if Config.Fly.Enabled then
            startFly()
        else
            stopFly()
        end
    end

    if input.UserInputType == Config.Aimbot.Key then
        aiming = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        mouse1Held = false
    end

    if input.KeyCode == Enum.KeyCode.W then flyKeys.W = false end
    if input.KeyCode == Enum.KeyCode.A then flyKeys.A = false end
    if input.KeyCode == Enum.KeyCode.S then flyKeys.S = false end
    if input.KeyCode == Enum.KeyCode.D then flyKeys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then flyKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then flyKeys.LeftShift = false end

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
    Camera = workspace.CurrentCamera
    renderESP()
    updateAimbot()
    updateSilentFOV()
    updateTriggerBot()
    updateSpeed()
    updateFly()
end)
table.insert(connections, renderConn)
