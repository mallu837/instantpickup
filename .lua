local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- [[ SETTINGS ]] --
local walkspeedValue = 60
local speedEnabled = false
local godModeEnabled = false
local antiKnockbackEnabled = false
local instantInteractEnabled = false
local instantStandUp = false
local antiFling = false
local autoPickUpEnabled = false
local pickUpRange = 50 

-- [[ TARGET LIST ]] --
local targetNames = {
    ["Eternal"] = true,
    ["Divine"] = true,
    ["Secret"] = true,
    ["Egg"] = true
}

local lastSafePosition = nil

-- [[ SERVICES ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local LocalPlayer = Players.LocalPlayer

-- [[ CREATE WINDOW ]] --
local Window = Rayfield:CreateWindow({
    Name = "JEN HUB v7.0",
    LoadingTitle = "JEN HUB",
    LoadingSubtitle = "made by Jen",
    Theme = "Amethyst",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "JenHubConfig", 
        FileName = "JenHub_Settings"
    }
})

-- [[ MAIN TAB ]] --
local MainTab = Window:CreateTab("Main", 4483362458)

local MoveSection = MainTab:CreateSection("Movement & Protection")

MainTab:CreateToggle({
    Name = "Speed Bypass",
    CurrentValue = false,
    Flag = "Toggle_Speed", 
    Callback = function(Value) speedEnabled = Value end,
})

MainTab:CreateSlider({
    Name = "WalkSpeed Amount",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 60,
    Flag = "Slider_WS",
    Callback = function(Value) walkspeedValue = Value end,
})

MainTab:CreateToggle({
    Name = "Anti-Knockback",
    CurrentValue = false,
    Flag = "Toggle_AKB",
    Callback = function(Value) antiKnockbackEnabled = Value end,
})

MainTab:CreateToggle({
    Name = "Instant Stand Up",
    CurrentValue = false,
    Flag = "Toggle_ISU",
    Callback = function(Value) instantStandUp = Value end,
})

MainTab:CreateToggle({
    Name = "Anti-Fling (Return to Position)",
    CurrentValue = false,
    Flag = "Toggle_AFling",
    Callback = function(Value) antiFling = Value end,
})

MainTab:CreateToggle({
    Name = "God Mode",
    CurrentValue = false,
    Flag = "Toggle_God",
    Callback = function(Value) godModeEnabled = Value end,
})

local UtilSection = MainTab:CreateSection("Target Utilities")

MainTab:CreateToggle({
    Name = "Instant Pick Up (Aggressive)",
    CurrentValue = false,
    Flag = "Toggle_AutoPickUp",
    Callback = function(Value) autoPickUpEnabled = Value end,
})

MainTab:CreateSlider({
    Name = "Pick Up Range",
    Range = {5, 200},
    Increment = 1,
    CurrentValue = 50,
    Flag = "Slider_PickUpRange",
    Callback = function(Value) pickUpRange = Value end,
})

MainTab:CreateToggle({
    Name = "Instant Interact (0 Delay)",
    CurrentValue = false,
    Flag = "Toggle_InstantInt",
    Callback = function(Value) instantInteractEnabled = Value end,
})

-- [[ SETTINGS TAB ]] --
local SettingsTab = Window:CreateTab("Settings", 4483362458)

SettingsTab:CreateButton({
    Name = "Find 1 Player Server",
    Callback = function()
        local Api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local success, servers = pcall(function() return HttpService:JSONDecode(game:HttpGet(Api)) end)
        if success and servers then
            for _, s in pairs(servers.data) do
                if s.playing == 1 and s.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end
        Rayfield:Notify({Title = "Server Hop", Content = "No 1-player servers found.", Duration = 3})
    end,
})

SettingsTab:CreateButton({
    Name = "Save Current Config",
    Callback = function()
        pcall(function() Rayfield:SaveConfiguration() end)
        Rayfield:Notify({Title = "Config", Content = "Settings Saved!", Duration = 2})
    end,
})

-- [[ CORE LOGIC ]] --

-- Faster Anti-Fling Tracker
task.spawn(function()
    while true do
        task.wait(0.2)
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and root.Velocity.Magnitude < 30 then
            lastSafePosition = root.CFrame
        end
    end
end)

-- SUPER FAST PICK UP LOGIC
-- We use PromptShown because it triggers the instant the Egg drops near you
ProximityPromptService.PromptShown:Connect(function(prompt)
    if not autoPickUpEnabled then return end
    
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Check by Name, ObjectText ("Egg"), or ActionText ("Steal")
    local isTarget = targetNames[prompt.Parent.Name] or 
                     targetNames[prompt.ObjectText] or 
                     prompt.ActionText == "Steal" or 
                     prompt.ActionText == "Pick Up"

    if isTarget then
        local promptPos = prompt.Parent:IsA("BasePart") and prompt.Parent.Position or prompt.Parent:GetPivot().Position
        local dist = (root.Position - promptPos).Magnitude
        
        if dist <= pickUpRange then
            -- Set to 0 and fire instantly
            prompt.HoldDuration = 0
            fireproximityprompt(prompt)
        end
    end
end)

-- Secondary Loop (In case PromptShown misses it)
task.spawn(function()
    while true do
        task.wait(0.1)
        if not autoPickUpEnabled and not instantInteractEnabled then continue end
        
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then continue end

        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                if instantInteractEnabled then v.HoldDuration = 0 end
                
                if autoPickUpEnabled then
                    if targetNames[v.Parent.Name] or targetNames[v.ObjectText] or v.ActionText == "Steal" then
                        local pPos = v.Parent:IsA("BasePart") and v.Parent.Position or v.Parent:GetPivot().Position
                        if (root.Position - pPos).Magnitude <= pickUpRange then
                            fireproximityprompt(v)
                        end
                    end
                end
            end
        end
    end
end)

-- Movement & Protection Loop
RunService.Stepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if hum then
            if speedEnabled then hum.WalkSpeed = walkspeedValue end
            if godModeEnabled then hum.Health = hum.MaxHealth end
            
            -- INSTANT STAND UP (Critical for picking items up after a fling)
            if instantStandUp then
                if hum.Sit or hum:GetState() == Enum.HumanoidStateType.FallingDown or hum:GetState() == Enum.HumanoidStateType.Ragdoll then
                    hum.Sit = false
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
            end
        end

        if root then
            -- Anti-Fling
            if antiFling and lastSafePosition and (root.Velocity.Magnitude > 250 or root.RotVelocity.Magnitude > 250) then
                root.Velocity = Vector3.zero
                root.RotVelocity = Vector3.zero
                root.CFrame = lastSafePosition
            end

            if antiKnockbackEnabled then
                root.Velocity = Vector3.new(0, root.Velocity.Y, 0)
                root.RotVelocity = Vector3.zero
            end
        end
    end)
end)

-- [[ FINISH ]] --
Rayfield:LoadConfiguration()

local Credits = MainTab:CreateSection("Credits")
MainTab:CreateLabel("Script: JEN HUB v7.0")
MainTab:CreateLabel("Status: Aggressive Pick Up Active")
MainTab:CreateLabel("Made by Jen")
