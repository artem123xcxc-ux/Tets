--[[
  Warfare Mobile | Delta (УНИВЕРСАЛЬНЫЙ)
  ESP | AIM (Голова / FOV) | INF AMMO
  РАБОТАЕТ НА ЛЮБЫХ ПЕРСОНАЖАХ
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()

-- ==================== GUI ====================
local scr = Instance.new("ScreenGui")
scr.Name = "WarfGUI"
scr.Parent = LP:WaitForChild("PlayerGui")
scr.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 260)
frame.Position = UDim2.new(0, 10, 0, 50)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BackgroundTransparency = 0.3
frame.Active = true
frame.Draggable = true
frame.Parent = scr

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 30, 0, 30)
close.Position = UDim2.new(0, 220, 0, 0)
close.Text = "X"
close.TextColor3 = Color3.fromRGB(255,0,0)
close.BackgroundTransparency = 1
close.Font = Enum.Font.Gotham
close.TextSize = 20
close.Parent = frame
close.MouseButton1Click:Connect(function()
    scr:Destroy()
end)

local function toggle(text, y, cb)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 130, 0, 30)
    lbl.Position = UDim2.new(0, 10, 0, y)
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255,255,255)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 50, 0, 25)
    btn.Position = UDim2.new(0, 180, 0, y + 2)
    btn.Text = "OFF"
    btn.TextColor3 = Color3.fromRGB(255,0,0)
    btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.Parent = frame

    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = state and "ON" or "OFF"
        btn.TextColor3 = state and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
        cb(state)
    end)
end

-- настройки
local espOn = false
local aimOn = false
local aimHead = false
local ammoOn = false
local fovRadius = 250

toggle("ESP", 30, function(v) espOn = v end)
toggle("AIM (AUTO)", 60, function(v) aimOn = v end)
toggle("AIM -> HEAD", 90, function(v) aimHead = v end)
toggle("INF AMMO", 120, function(v) ammoOn = v end)

-- FOV Slider
local fovLabel = Instance.new("TextLabel")
fovLabel.Size = UDim2.new(0, 130, 0, 30)
fovLabel.Position = UDim2.new(0, 10, 0, 160)
fovLabel.Text = "FOV: 250"
fovLabel.TextColor3 = Color3.fromRGB(255,255,255)
fovLabel.BackgroundTransparency = 1
fovLabel.Font = Enum.Font.Gotham
fovLabel.TextSize = 14
fovLabel.TextXAlignment = Enum.TextXAlignment.Left
fovLabel.Parent = frame

local fovSlider = Instance.new("TextButton")
fovSlider.Size = UDim2.new(0, 50, 0, 25)
fovSlider.Position = UDim2.new(0, 180, 0, 160)
fovSlider.Text = "+"
fovSlider.TextColor3 = Color3.fromRGB(255,255,255)
fovSlider.BackgroundColor3 = Color3.fromRGB(40,40,40)
fovSlider.Font = Enum.Font.Gotham
fovSlider.TextSize = 20
fovSlider.Parent = frame
fovSlider.MouseButton1Click:Connect(function()
    fovRadius = math.min(600, fovRadius + 20)
    fovLabel.Text = "FOV: " .. fovRadius
end)

local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.new(0, 30, 0, 25)
fovMinus.Position = UDim2.new(0, 150, 0, 160)
fovMinus.Text = "-"
fovMinus.TextColor3 = Color3.fromRGB(255,255,255)
fovMinus.BackgroundColor3 = Color3.fromRGB(40,40,40)
fovMinus.Font = Enum.Font.Gotham
fovMinus.TextSize = 20
fovMinus.Parent = frame
fovMinus.MouseButton1Click:Connect(function()
    fovRadius = math.max(50, fovRadius - 20)
    fovLabel.Text = "FOV: " .. fovRadius
end)

-- ==================== ESP ====================
RunService.RenderStepped:Connect(function()
    if not espOn then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Root") or char:FindFirstChild("Torso")
                if root then
                    local pos, vis = Camera:WorldToScreenPoint(root.Position)
                    if vis then
                        local dist = (root.Position - Camera.CFrame.Position).Magnitude
                        local size = math.clamp(300 / dist, 20, 80)

                        local box = Instance.new("Frame")
                        box.Size = UDim2.new(0, size, 0, size * 2)
                        box.Position = UDim2.new(0, pos.X - size/2, 0, pos.Y - size)
                        box.BackgroundColor3 = Color3.fromRGB(255,0,0)
                        box.BackgroundTransparency = 0.5
                        box.BorderSizePixel = 1
                        box.BorderColor3 = Color3.fromRGB(255,255,255)
                        box.Parent = LP.PlayerGui

                        local nam = Instance.new("TextLabel")
                        nam.Size = UDim2.new(0, size, 0, 16)
                        nam.Position = UDim2.new(0, pos.X - size/2, 0, pos.Y - size - 16)
                        nam.Text = plr.Name
                        nam.TextColor3 = Color3.fromRGB(255,255,255)
                        nam.BackgroundTransparency = 1
                        nam.Font = Enum.Font.Gotham
                        nam.TextSize = 12
                        nam.Parent = LP.PlayerGui

                        game:GetService("Debris"):AddItem(box, 0.1)
                        game:GetService("Debris"):AddItem(nam, 0.1)
                    end
                end
            end
        end
    end
end)

-- ==================== AIM + HEADSHOT + FOV ====================
RunService.RenderStepped:Connect(function()
    if not aimOn then return end
    local target = nil
    local minDist = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local char = plr.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local aimPart = nil
                if aimHead then
                    aimPart = char:FindFirstChild("Head")
                end
                if not aimPart then
                    aimPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Root") or char:FindFirstChild("Torso")
                end
                if aimPart then
                    local sp, vis = Camera:WorldToScreenPoint(aimPart.Position)
                    if vis then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d < fovRadius and d < minDist then
                            minDist = d
                            target = aimPart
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
    if not ammoOn then return end
    local bp = LP:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and tool:FindFirstChild("WeaponInfo") then
                local wi = tool.WeaponInfo
                if wi:FindFirstChild("Ammo") then wi.Ammo.Value = 999 end
                if wi:FindFirstChild("MaxAmmo") then wi.MaxAmmo.Value = 999 end
            end
        end
    end
end)
