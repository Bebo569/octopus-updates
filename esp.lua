--// Roblox ESP Script
--// Toggle: press Insert to enable/disable

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local ESP_ENABLED = true
local TOGGLE_KEY = Enum.KeyCode.Insert

local ESP_CONFIG = {
    BoxColor = Color3.fromRGB(255, 0, 0),
    NameColor = Color3.fromRGB(255, 255, 255),
    HealthBarColor = Color3.fromRGB(0, 255, 0),
    DistanceColor = Color3.fromRGB(200, 200, 200),
    TracerColor = Color3.fromRGB(255, 255, 0),
    MaxDistance = 2000,
    ShowBox = true,
    ShowName = true,
    ShowHealth = true,
    ShowDistance = true,
    ShowTracers = true,
    TeamCheck = false,
    BoxThickness = 1.5,
}

local espObjects = {}

local function createDrawing(type, props)
    local obj = Drawing.new(type)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function createESP(player)
    if player == LocalPlayer then return end

    espObjects[player] = {
        BoxOutline = createDrawing("Square", {
            Color = Color3.new(0, 0, 0),
            Thickness = ESP_CONFIG.BoxThickness + 1,
            Filled = false,
            Visible = false,
        }),
        Box = createDrawing("Square", {
            Color = ESP_CONFIG.BoxColor,
            Thickness = ESP_CONFIG.BoxThickness,
            Filled = false,
            Visible = false,
        }),
        Name = createDrawing("Text", {
            Color = ESP_CONFIG.NameColor,
            Size = 14,
            Center = true,
            Outline = true,
            OutlineColor = Color3.new(0, 0, 0),
            Visible = false,
        }),
        HealthBarBG = createDrawing("Square", {
            Color = Color3.new(0, 0, 0),
            Filled = true,
            Visible = false,
        }),
        HealthBar = createDrawing("Square", {
            Color = ESP_CONFIG.HealthBarColor,
            Filled = true,
            Visible = false,
        }),
        Distance = createDrawing("Text", {
            Color = ESP_CONFIG.DistanceColor,
            Size = 13,
            Center = true,
            Outline = true,
            OutlineColor = Color3.new(0, 0, 0),
            Visible = false,
        }),
        Tracer = createDrawing("Line", {
            Color = ESP_CONFIG.TracerColor,
            Thickness = 1,
            Visible = false,
        }),
    }
end

local function removeESP(player)
    local data = espObjects[player]
    if not data then return end
    for _, obj in pairs(data) do
        obj:Remove()
    end
    espObjects[player] = nil
end

local function hideESP(data)
    for _, obj in pairs(data) do
        obj.Visible = false
    end
end

local function getHealthColor(ratio)
    if ratio > 0.5 then
        return Color3.fromRGB(
            math.floor(255 * (1 - ratio) * 2),
            255,
            0
        )
    else
        return Color3.fromRGB(
            255,
            math.floor(255 * ratio * 2),
            0
        )
    end
end

local function updateESP()
    for player, data in pairs(espObjects) do
        if not ESP_ENABLED then
            hideESP(data)
            continue
        end

        local character = player.Character
        if not character then
            hideESP(data)
            continue
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        local head = character:FindFirstChild("Head")

        if not humanoid or not rootPart or not head or humanoid.Health <= 0 then
            hideESP(data)
            continue
        end

        if ESP_CONFIG.TeamCheck and player.Team == LocalPlayer.Team then
            hideESP(data)
            continue
        end

        local rootPos = rootPart.Position
        local myRoot = LocalPlayer.Character
            and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then
            hideESP(data)
            continue
        end

        local dist = (rootPos - myRoot.Position).Magnitude
        if dist > ESP_CONFIG.MaxDistance then
            hideESP(data)
            continue
        end

        local screenPos, onScreen = Camera:WorldToViewportPoint(rootPos)
        if not onScreen then
            hideESP(data)
            continue
        end

        local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
        local legPos = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

        local boxHeight = math.abs(headPos.Y - legPos.Y)
        local boxWidth = boxHeight * 0.55

        local boxX = screenPos.X - boxWidth / 2
        local boxY = headPos.Y

        -- Box
        if ESP_CONFIG.ShowBox then
            data.BoxOutline.Size = Vector2.new(boxWidth, boxHeight)
            data.BoxOutline.Position = Vector2.new(boxX, boxY)
            data.BoxOutline.Visible = true

            data.Box.Size = Vector2.new(boxWidth, boxHeight)
            data.Box.Position = Vector2.new(boxX, boxY)
            data.Box.Visible = true
        else
            data.Box.Visible = false
            data.BoxOutline.Visible = false
        end

        -- Name
        if ESP_CONFIG.ShowName then
            data.Name.Text = player.DisplayName
            data.Name.Position = Vector2.new(screenPos.X, boxY - 16)
            data.Name.Visible = true
        else
            data.Name.Visible = false
        end

        -- Health bar
        if ESP_CONFIG.ShowHealth then
            local healthRatio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
            local barWidth = 3
            local barX = boxX - barWidth - 3

            data.HealthBarBG.Size = Vector2.new(barWidth, boxHeight)
            data.HealthBarBG.Position = Vector2.new(barX, boxY)
            data.HealthBarBG.Visible = true

            local filledHeight = boxHeight * healthRatio
            data.HealthBar.Size = Vector2.new(barWidth - 1, filledHeight)
            data.HealthBar.Position = Vector2.new(barX + 0.5, boxY + (boxHeight - filledHeight))
            data.HealthBar.Color = getHealthColor(healthRatio)
            data.HealthBar.Visible = true
        else
            data.HealthBar.Visible = false
            data.HealthBarBG.Visible = false
        end

        -- Distance
        if ESP_CONFIG.ShowDistance then
            data.Distance.Text = string.format("[%d studs]", math.floor(dist))
            data.Distance.Position = Vector2.new(screenPos.X, boxY + boxHeight + 2)
            data.Distance.Visible = true
        else
            data.Distance.Visible = false
        end

        -- Tracer
        if ESP_CONFIG.ShowTracers then
            local viewportSize = Camera.ViewportSize
            data.Tracer.From = Vector2.new(viewportSize.X / 2, viewportSize.Y)
            data.Tracer.To = Vector2.new(screenPos.X, boxY + boxHeight)
            data.Tracer.Visible = true
        else
            data.Tracer.Visible = false
        end
    end
end

-- Toggle
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == TOGGLE_KEY then
        ESP_ENABLED = not ESP_ENABLED
    end
end)

-- Player events
for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- Render loop
RunService.RenderStepped:Connect(updateESP)
