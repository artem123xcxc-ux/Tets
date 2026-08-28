--[[
  Warfare Mobile | Delta Mobile (Touch)
  ESP + AUTO AIM (FOV 200) + INF AMMO
  GUI закрывается кнопкой X
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- ==================== GUI ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WarfareGUI"
screenGui.Parent = LP:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 200, 0, 160)
main.Position = UDim2.new(0, 10, 0, 50)
main.BackgroundColor3 = Color3.fromRGB(20,20,20)
main.BackgroundTransparency = 0.2
main.Active = true
main.Draggable = true
main.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 30, 0, 30)
close.Position = UDim2.new(0, 170, 0, 0)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255,0,0)
close.BackgroundTransparency = 1
close.Font = Enum.Font.Gotham
close.TextSize = 20
close.Parent = main
close.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

local function createToggle(text, y, cb)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 120, 0, 30)
    label.Position = UDim2.new(0, 10, 0, y)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255,255,255)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = main

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 25)
    btn.Position = UDim2.new(0, 140, 0, y + 2)
    btn.Text = "OFF"
    btn.TextColor3 = Color3.fromRGB(255,0,0)
    btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.Parent = main

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.TextColor3 = state and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
        cb(state)
    end)
    return btn
end

local espState = false
local aimState = false
local ammoState = false

createToggle("ESP", 30, function(v) espState = v end)
createToggle("AUTO AIM", 60, function(v) aimState = v end)
createToggle("INF AMMO", 90, function(v) ammoState = v end)

-- ==================== ESP ====================
RunService.RenderStepped:Connect(function()
    if not espState then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    local pos, vis = Camera:WorldToScreenPoint(root.Position)
                    if vis then
                        local dist = (root.Position - Camera.CFrame.Position).Magnitude
                        local size = math.clamp(300 / dist, 20, 80)

                        local box = Instance.new("Frame")
                        box.Size = UDim2.new(0, size, 0, size * 1.8)
                        box.Position = UDim2.new(0, pos.X - size/2, 0, pos.Y - size * 1.2)
                        box.BackgroundColor3 = Color3.fromRGB(255,0,0)
                        box.BackgroundTransparency = 0.6
                        box.BorderSizePixel = 1
                        box.BorderColor3 = Color3.fromRGB(255,255,255)
                        box.Parent = LP.PlayerGui

                        local name = Instance.new("TextLabel")
                        name.Size = UDim2.new(0, size, 0, 16)
                        name.Position = UDim2.new(0, pos.X - size/2, 0, pos.Y - size * 1.2 - 16)
                        name.Text = plr.Name
                        name.TextColor3 = Color3.fromRGB(255,255,255)
                        name.BackgroundTransparency = 1
                        name.Font = Enum.Font.Gotham
                        name.TextSize = 12
                        name.Parent = LP.PlayerGui

                        game:GetService("Debris"):AddItem(box, 0.1)
                        game:GetService("Debris"):AddItem(name, 0.1)
                    end
                end
            end
        end
    end
end)

-- ==================== AUTO AIM (FOV) ====================
local FOV = 200 -- радиус вокруг центра экрана

RunService.RenderStepped:Connect(function()
    if not aimState then return end
    local target = nil
    local minDist = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    local sp, vis = Camera:WorldToScreenPoint(root.Position)
                    if vis then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d < FOV and d < minDist then
                            minDist = d
                            target = root
                        end
                    end
                end
            end
        end
    end

    if target then
        Mouse.Target = target
    end
end)

-- ==================== INF AMMO ====================
RunService.Heartbeat:Connect(function()
    if not ammoState then return end
    local backpack = LP:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") then
                local wi = tool:FindFirstChild("WeaponInfo")
                if wi then
                    local ammo = wi:FindFirstChild("Ammo")
                    local max = wi:FindFirstChild("MaxAmmo")
                    if ammo then ammo.Value = 999 end
                    if max then max.Value = 999 end
                end
            end
        end
    end
end)
