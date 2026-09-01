local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- [[ 1. INITIALIZE SETTINGS ]] --
_G.JenHubConfig = {
    walkspeedValue = 60,
    speedEnabled = false,
    godModeEnabled = false,
    antiKnockbackEnabled = false,
    instantStealEnabled = false,
    autoStealActive = false,
    instantStandUp = false,
    antiFling = false,
    selectedMode = "Teleport"
}

-- [[ 2. LOAD FILE SYSTEM ]] --
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local fileName = "JenHub_Config.json"

if isfile(fileName) then
    local success, result = pcall(function()
        return HttpService:JSONDecode(readfile(fileName))
    end)
    if success then
        for k, v in pairs(result) do _G.JenHubConfig[k] = v end
    end
end

-- [[ 3. UTILITY FUNCTIONS ]] --
local function SaveSettings()
    local json = HttpService:JSONEncode(_G.JenHubConfig)
    writefile(fileName, json)
    Rayfield:Notify({Title = "Config Saved", Content = "Your settings will auto-load next time!", Duration = 2})
end

local function ServerHop()
    local PlaceID = game.PlaceId
    local Api = "https://games.roblox.com/v1/games/" .. PlaceID .. "/servers/Public?sortOrder=Asc&limit=100"
    
    local success, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(Api))
    end)
    
    if success and result.data then
        for _, server in ipairs(result.data) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(PlaceID, server.id, game:GetService("Players").LocalPlayer)
                return
            end
        end
    end
    Rayfield:Notify({Title = "Error", Content = "Could not find a suitable server.", Duration = 3})
end

-- [[ 4. UI SETUP ]] --
local Window = Rayfield:CreateWindow({
    Name = "JEN HUB v7.0",
    LoadingTitle = "JEN HUB",
    LoadingSubtitle = "made by Jen",
    Theme = "Amethyst",
    ConfigurationSaving = { Enabled = false }
})

local MainTab = Window:CreateTab("Main", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- [[ MAIN TAB ]] --
MainTab:CreateSection("Auto Steal")
MainTab:CreateToggle({
    Name = "Instant Steal (No Wait)",
    CurrentValue = _G.JenHubConfig.instantStealEnabled,
    Callback = function(Value) _G.JenHubConfig.instantStealEnabled = Value end,
})

MainTab:CreateToggle({
    Name = "Auto Steal (Secret/Eternal/Divine)",
    CurrentValue = _G.JenHubConfig.autoStealActive,
    Callback = function(Value) _G.JenHubConfig.autoStealActive = Value end,
})

MainTab:CreateSection("Movement")
MainTab:CreateToggle({
    Name = "Speed Bypass",
    CurrentValue = _G.JenHubConfig.speedEnabled,
    Callback = function(Value) _G.JenHubConfig.speedEnabled = Value end,
})

MainTab:CreateSlider({
    Name = "WalkSpeed Amount",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = _G.JenHubConfig.walkspeedValue,
    Callback = function(Value) _G.JenHubConfig.walkspeedValue = Value end,
})

-- [[ SETTINGS TAB ]] --
SettingsTab:CreateSection("Server Management")

SettingsTab:CreateButton({
    Name = "Server Hop (Lowest Players)",
    Callback = function()
        ServerHop()
    end,
})

SettingsTab:CreateSection("Configuration Management")

SettingsTab:CreateButton({
    Name = "SAVE CONFIG",
    Callback = function()
        SaveSettings()
    end,
})

SettingsTab:CreateParagraph({Title = "Auto-Load Info", Content = "The script loads your last saved config automatically when started."})

-- [[ 5. CORE LOGIC LOOPS ]] --

-- Instant Steal (Aggressive)
task.spawn(function()
    while true do
        task.wait(0.2)
        if _G.JenHubConfig.instantStealEnabled then
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") and v.HoldDuration ~= 0 then
                    v.HoldDuration = 0
                end
            end
        end
    end
end)

-- Auto Steal
task.spawn(function()
    while true do
        task.wait(0.1)
        if _G.JenHubConfig.autoStealActive then
            pcall(function()
                for _, egg in pairs(workspace:GetDescendants()) do
                    if not _G.JenHubConfig.autoStealActive then break end
                    if egg.Name == "Divine" or egg.Name == "Secret" or egg.Name == "Eternal" then
                        local char = game.Players.LocalPlayer.Character
                        if char and char:FindFirstChild("HumanoidRootPart") then
                            char.HumanoidRootPart.CFrame = egg.CFrame + Vector3.new(0, 3, 0)
                        end
                        local prompt = egg:FindFirstChildOfClass("ProximityPrompt") or egg.Parent:FindFirstChildOfClass("ProximityPrompt")
                        if prompt then fireproximityprompt(prompt) end
                    end
                end
            end)
        end
    end
end)

-- Speed
game:GetService("RunService").Stepped:Connect(function()
    pcall(function()
        local hum = game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and _G.JenHubConfig.speedEnabled then 
            hum.WalkSpeed = _G.JenHubConfig.walkspeedValue 
        end
    end)
end)

Rayfield:Notify({Title = "Jen Hub Ready", Content = "Config & Server settings loaded.", Duration = 3})    Callback = function(Value) instantStealEnabled = Value end,
})

MainTab:CreateDropdown({
    Name = "Steal Mode",
    Options = {"Teleport", "Tween"},
    CurrentOption = {"Teleport"},
    MultipleOptions = false,
    Flag = "StealMode",
    Callback = function(Option) selectedMode = Option[1] end,
})

-- [[ MOVEMENT SECTION ]] --
local MoveSection = MainTab:CreateSection("Movement & Combat")

MainTab:CreateToggle({
    Name = "Speed Bypass",
    CurrentValue = false,
    Flag = "SpeedToggle",
    Callback = function(Value) speedEnabled = Value end,
})

MainTab:CreateToggle({
    Name = "Anti-Knockback",
    CurrentValue = false,
    Flag = "AntiKB",
    Callback = function(Value) antiKnockbackEnabled = Value end,
})

MainTab:CreateToggle({
    Name = "Instant Stand Up",
    CurrentValue = false,
    Flag = "InstantStand",
    Callback = function(Value) instantStandUp = Value end,
})

MainTab:CreateToggle({
    Name = "Anti-Fling (Return to Position)",
    CurrentValue = false,
    Flag = "AntiFling",
    Callback = function(Value) antiFling = Value end,
})

MainTab:CreateToggle({
    Name = "God Mode (Anti-Hit)",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(Value) godModeEnabled = Value end,
})

MainTab:CreateSlider({
    Name = "WalkSpeed Amount",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 60,
    Flag = "WSlider",
    Callback = function(Value) walkspeedValue = Value end,
})

-- [[ CORE LOGIC FUNCTIONS ]] --

local function movePlayer(targetPos)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if selectedMode == "Teleport" then
        root.CFrame = CFrame.new(targetPos)
    elseif selectedMode == "Tween" then
        local distance = (root.Position - targetPos).Magnitude
        local duration = distance / tweenSpeed
        local tween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
        tween:Play()
        tween.Completed:Wait()
    end
end

-- Position Tracker for Anti-Fling
task.spawn(function()
    while true do
        task.wait(0.5)
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        -- Only save position if we aren't moving at extreme "fling" speeds
        if root and root.Velocity.Magnitude < 100 then
            lastSafePosition = root.CFrame
        end
    end
end)

-- Instant Steal / Prompt Modifier Loop
task.spawn(function()
    while true do
        task.wait(1)
        if instantStealEnabled then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") then
                    v.HoldDuration = 0
                end
            end
        end
    end
end)

-- Auto Steal Loop
task.spawn(function()
    while true do
        task.wait(0.1)
        if autoStealActive then
            pcall(function()
                for _, egg in pairs(workspace:GetDescendants()) do
                    if not autoStealActive then break end
                    if targetRarities[egg.Name] then
                        movePlayer(egg.Position + Vector3.new(0, 3, 0))
                        local prompt = egg:FindFirstChildOfClass("ProximityPrompt") or egg.Parent:FindFirstChildOfClass("ProximityPrompt")
                        if prompt then fireproximityprompt(prompt) task.wait(0.1) end
                    end
                end
            end)
        end
    end
end)

-- Global Loop (Movement & Protection)
RunService.Stepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if hum then
            if speedEnabled then hum.WalkSpeed = walkspeedValue end
            if godModeEnabled then hum.Health = hum.MaxHealth end
            
            -- Instant Stand Up Logic
            if instantStandUp and (hum.Sit or hum:GetState() == Enum.HumanoidStateType.FallingDown) then
                hum.Sit = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end

        if root then
            -- Anti-Fling Logic (If velocity is insane, teleport back)
            if antiFling and lastSafePosition then
                if root.Velocity.Magnitude > 250 or root.RotVelocity.Magnitude > 250 then
                    root.Velocity = Vector3.new(0,0,0)
                    root.RotVelocity = Vector3.new(0,0,0)
                    root.CFrame = lastSafePosition
                end
            end

            -- Standard Anti-Knockback
            if antiKnockbackEnabled then
                root.Velocity = Vector3.new(0, root.Velocity.Y, 0)
                root.RotVelocity = Vector3.new(0, 0, 0)
            end
        end
    end)
end)

local Credits = MainTab:CreateSection("Credits")
MainTab:CreateLabel("Script: JEN HUB v7.0")
MainTab:CreateLabel("Added Anti-Fling & Instant Stand Up")
MainTab:CreateLabel("Made by Jen")
