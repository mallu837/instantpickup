local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- [[ SETTINGS ]] --
local walkspeedValue = 60
local speedEnabled = false
local godModeEnabled = false
local antiKnockbackEnabled = false
local instantStealEnabled = false
local autoStealActive = false
local instantStandUp = false -- NEW
local antiFling = false -- NEW
local selectedMode = "Teleport"
local tweenSpeed = 150

-- Variables for Anti-Fling
local lastSafePosition = nil

-- Target List
local targetRarities = {
    ["Eternal"] = true,
    ["Divine"] = true,
    ["Secret"] = true
}

-- [[ SERVICES ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- [[ CONFIGURATION REGISTER ]] --
pcall(function()
    local productScript = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstAncestor("Products").Internal.CreateStealProductConfig
    require(productScript)(script.Name, "Divine", 3611606880)
    require(productScript)(script.Name, "Secret", 3611606880)
end)

-- [[ BYPASSES ]] --
local mt = getrawmetatable(game)
local oldNewIndex = mt.__newindex
setreadonly(mt, false)
mt.__newindex = newcclosure(function(t, k, v)
    if speedEnabled and not checkcaller() and t:IsA("Humanoid") and k == "WalkSpeed" then
        return nil 
    end
    return oldNewIndex(t, k, v)
end)
setreadonly(mt, true)

-- [[ CREATE WINDOW ]] --
local Window = Rayfield:CreateWindow({
    Name = "JEN HUB v7.0",
    LoadingTitle = "JEN HUB",
    LoadingSubtitle = "made by Jen",
    Theme = "Amethyst",
    ConfigurationSaving = { Enabled = true, FolderName = "JenHubConfig", FileName = "Settings" }
})

local MainTab = Window:CreateTab("Main", 4483362458)

-- [[ AUTOMATION SECTION ]] --
local AutoSection = MainTab:CreateSection("Auto Steal Settings")

MainTab:CreateToggle({
    Name = "Auto Steal (Secret/Eternal/Divine)",
    CurrentValue = false,
    Flag = "AutoSteal",
    Callback = function(Value) autoStealActive = Value end,
})

MainTab:CreateToggle({
    Name = "Instant Steal (No Wait)",
    CurrentValue = false,
    Flag = "InstantSteal",
    Callback = function(Value) instantStealEnabled = Value end,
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
