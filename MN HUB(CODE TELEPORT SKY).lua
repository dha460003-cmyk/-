-- MN HUB MENU: Sửa lỗi sau khi chết/respawn, bật lại GAROU DAME [ON] dùng được ngay

local player = game.Players.LocalPlayer
local teleportHeight = 350
local garouOn = false

local lethalAnimIds = {
    "rbxassetid://18464372850",
    "rbxassetid://12296113986"
}

-- Tạo GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MNHubMenu"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 120)
frame.Position = UDim2.new(0.5, -130, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 40)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MN HUB"
title.Font = Enum.Font.GothamBold
title.TextSize = 24
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Parent = frame

-- Nút thu/phóng
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 40, 0, 40)
minimizeBtn.Position = UDim2.new(1, -40, 0, 0)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
minimizeBtn.Text = "-"
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 28
minimizeBtn.TextColor3 = Color3.fromRGB(255,255,255)
minimizeBtn.Parent = frame

local menuHeight = 120
local minimized = false

minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        frame.Size = UDim2.new(0, 260, 0, 40)
        minimizeBtn.Text = "+"
        for _, child in ipairs(frame:GetChildren()) do
            if child ~= title and child ~= minimizeBtn then
                child.Visible = false
            end
        end
    else
        frame.Size = UDim2.new(0, 260, 0, menuHeight)
        minimizeBtn.Text = "-"
        for _, child in ipairs(frame:GetChildren()) do
            if child ~= title and child ~= minimizeBtn then
                child.Visible = true
            end
        end
    end
end)

-- Nút GAROU DAME (ON/OFF)
local garouBtn = Instance.new("TextButton")
garouBtn.Size = UDim2.new(0, 200, 0, 50)
garouBtn.Position = UDim2.new(0.5, -100, 0, 50)
garouBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 255)
garouBtn.Font = Enum.Font.GothamBold
garouBtn.TextSize = 22
garouBtn.TextColor3 = Color3.new(1, 1, 1)
garouBtn.Text = "GAROU DAME [OFF]"
garouBtn.Parent = frame

local currentHumanoid = nil -- Biến lưu Humanoid hiện tại

local function setGarouState(on)
    garouOn = on
    if garouOn then
        garouBtn.Text = "GAROU DAME [ON]"
        garouBtn.BackgroundColor3 = Color3.fromRGB(120, 220, 120)
    else
        garouBtn.Text = "GAROU DAME [OFF]"
        garouBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 255)
    end
end

garouBtn.MouseButton1Click:Connect(function()
    setGarouState(not garouOn)
end)

local function autoTeleportOnSkill()
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = root.CFrame + Vector3.new(0, teleportHeight, 0)
end

local function connectHumanoid(humanoid)
    -- Ngắt kết nối humanoid cũ
    if currentHumanoid and currentHumanoid ~= humanoid then
        for _, conn in pairs(currentHumanoid:GetChildren()) do
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            end
        end
    end
    currentHumanoid = humanoid

    -- Lắng nghe animation và chết
    humanoid.AnimationPlayed:Connect(function(animTrack)
        if garouOn and animTrack.Animation and animTrack.Animation.AnimationId then
            for _, id in pairs(lethalAnimIds) do
                if tostring(animTrack.Animation.AnimationId) == id then
                    autoTeleportOnSkill()
                    break
                end
            end
        end
    end)
    humanoid.Died:Connect(function()
        setGarouState(false)
    end)
end

local function onCharacterAdded(char)
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        connectHumanoid(humanoid)
    end
    char.ChildAdded:Connect(function(obj)
        if obj:IsA("Humanoid") then
            connectHumanoid(obj)
        end
    end)
    setGarouState(false) -- Reset về OFF khi respawn
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

-- Code draggable
local UIS = game:GetService("UserInputService")
local dragging = false
local dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 and UIS:GetFocusedTextBox() == nil then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)