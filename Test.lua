--[[
    ============================================
    🔥 MM2 ULTIMATE MENU v12.0
    ============================================
    ФУНКЦИИ:
    - NoClip (проход сквозь стены)
    - ESP (видеть через стены)
    - Aimbot (авто-прицеливание)
    - Farm (сбор монет)
    - Fly (полёт)
    - Speed (ускорение)
    - Anti-AFK (защита от вылета)
    - Invisible (невидимость для игроков)
    - Stretch (растяг)
    - ПРОКРУТКА МЕНЮ
    ============================================
--]]

-- ==============================================
-- НАСТРОЙКИ
-- ==============================================
local Config = {
    NoClip = {Enabled = false},
    ESP = {Enabled = true, ShowNames = true, ShowBoxes = true, ShowLines = true},
    Aimbot = {Enabled = true, AutoShoot = true, AimPart = "Head", FOV = 200},
    Farm = {Enabled = true, Teleport = true, Radius = 80},
    Fly = {Enabled = false, Speed = 50, Smooth = true},
    Speed = {Enabled = false, Value = 40},
    AntiAFK = {Enabled = true},
    Invisible = {Enabled = false},
    Stretch = {Enabled = false, Value = 5},
}

-- ==============================================
-- ОСНОВНАЯ СИСТЕМА
-- ==============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local VirtualUser = game:GetService("VirtualUser")

-- ==============================================
-- УВЕДОМЛЕНИЯ
-- ==============================================
local function Notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "MM2 MENU",
            Text = text,
            Duration = 1
        })
    end)
end

-- ==============================================
-- ФУНКЦИЯ ОПРЕДЕЛЕНИЯ РОЛИ
-- ==============================================
local function GetPlayerRole(player)
    if not player or not player.Character then return "Innocent" end
    if player.Character:FindFirstChild("Murderer") or player.Backpack:FindFirstChild("Knife") or player.Character:FindFirstChild("Knife") then
        return "Murderer"
    end
    if player.Backpack:FindFirstChild("Gun") or player.Character:FindFirstChild("Gun") or player.Backpack:FindFirstChild("Pistol") then
        return "Sheriff"
    end
    return "Innocent"
end

local function GetRoleColor(role)
    if role == "Murderer" then return Color3.fromRGB(255, 50, 50)
    elseif role == "Sheriff" then return Color3.fromRGB(50, 150, 255)
    else return Color3.fromRGB(50, 255, 50) end
end

local function GetRoleText(role)
    if role == "Murderer" then return "🔴 МАРДЕР"
    elseif role == "Sheriff" then return "🔵 ШЕРИФ"
    else return "🟢 МИРНЫЙ" end
end

-- ==============================================
-- СОЗДАНИЕ GUI
-- ==============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "MM2_MENU"
ScreenGui.ResetOnSpawn = false

-- ГЛАВНОЕ МЕНЮ
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 520)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -260)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

-- ==============================================
-- ЗАГОЛОВОК
-- ==============================================
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
Title.BackgroundTransparency = 0.3
Title.Text = "🔥 MM2 ULTIMATE"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 16)
TitleCorner.Parent = Title

-- КНОПКА ЗАКРЫТЬ
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -40, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 22
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Title

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- ==============================================
-- КОНТЕЙНЕР ДЛЯ КНОПОК (С ПРОКРУТКОЙ)
-- ==============================================
local ScrollContainer = Instance.new("ScrollingFrame")
ScrollContainer.Size = UDim2.new(1, 0, 1, -45)
ScrollContainer.Position = UDim2.new(0, 0, 0, 45)
ScrollContainer.BackgroundTransparency = 1
ScrollContainer.BorderSizePixel = 0
ScrollContainer.ScrollBarThickness = 5
ScrollContainer.ScrollBarImageColor3 = Color3.fromRGB(100, 150, 255)
ScrollContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollContainer.Parent = MainFrame

-- ==============================================
-- ФУНКЦИЯ ОБНОВЛЕНИЯ КАНВАСА (ПРОКРУТКА)
-- ==============================================
local function UpdateCanvas()
    local totalHeight = 10
    for _, child in pairs(ScrollContainer:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextButton") or child:IsA("TextLabel") then
            totalHeight = totalHeight + child.Size.Y.Offset + 5
        end
    end
    ScrollContainer.CanvasSize = UDim2.new(0, 0, 0, totalHeight + 20)
end

-- ==============================================
-- ФУНКЦИЯ СОЗДАНИЯ КНОПКИ В СТОЛБИК
-- ==============================================
local function CreateMenuButton(text, icon, color, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 48)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = color or Color3.fromRGB(40, 40, 65)
    btn.BackgroundTransparency = 0.3
    btn.Text = icon .. "  " .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 17
    btn.Font = Enum.Font.GothamMedium
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = ScrollContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    
    -- Статус ON/OFF справа
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0, 50, 1, 0)
    status.Position = UDim2.new(1, -55, 0, 0)
    status.BackgroundTransparency = 1
    status.Text = "OFF"
    status.TextColor3 = Color3.fromRGB(200, 50, 50)
    status.TextSize = 14
    status.Font = Enum.Font.GothamBold
    status.TextXAlignment = Enum.TextXAlignment.Right
    status.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        callback(btn, status)
    end)
    
    return btn, status
end

-- ==============================================
-- СОЗДАНИЕ ВСЕХ КНОПОК В СТОЛБИК
-- ==============================================

local yPos = 10

-- 1️⃣ NoClip
local noClipBtn, noClipStatus = CreateMenuButton(
    "NoClip",
    "🧊",
    Color3.fromRGB(50, 200, 200),
    yPos,
    function(btn, status)
        Config.NoClip.Enabled = not Config.NoClip.Enabled
        status.Text = Config.NoClip.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.NoClip.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.NoClip.Enabled and Color3.fromRGB(50, 200, 200) or Color3.fromRGB(40, 40, 65)
        Notify("NoClip: " .. (Config.NoClip.Enabled and "ON" or "OFF"))
    end
)
noClipStatus.Text = Config.NoClip.Enabled and "ON" or "OFF"
noClipStatus.TextColor3 = Config.NoClip.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 2️⃣ ESP
local espBtn, espStatus = CreateMenuButton(
    "ESP",
    "👁️",
    Color3.fromRGB(80, 50, 180),
    yPos,
    function(btn, status)
        Config.ESP.Enabled = not Config.ESP.Enabled
        status.Text = Config.ESP.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.ESP.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.ESP.Enabled and Color3.fromRGB(80, 50, 180) or Color3.fromRGB(40, 40, 65)
        Notify("ESP: " .. (Config.ESP.Enabled and "ON" or "OFF"))
    end
)
espStatus.Text = Config.ESP.Enabled and "ON" or "OFF"
espStatus.TextColor3 = Config.ESP.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 3️⃣ Aimbot
local aimBtn, aimStatus = CreateMenuButton(
    "Aimbot",
    "🎯",
    Color3.fromRGB(180, 50, 50),
    yPos,
    function(btn, status)
        Config.Aimbot.Enabled = not Config.Aimbot.Enabled
        status.Text = Config.Aimbot.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Aimbot.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Aimbot.Enabled and Color3.fromRGB(180, 50, 50) or Color3.fromRGB(40, 40, 65)
        Notify("Aimbot: " .. (Config.Aimbot.Enabled and "ON" or "OFF"))
    end
)
aimStatus.Text = Config.Aimbot.Enabled and "ON" or "OFF"
aimStatus.TextColor3 = Config.Aimbot.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 4️⃣ Farm
local farmBtn, farmStatus = CreateMenuButton(
    "Auto Farm",
    "💰",
    Color3.fromRGB(50, 180, 50),
    yPos,
    function(btn, status)
        Config.Farm.Enabled = not Config.Farm.Enabled
        status.Text = Config.Farm.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Farm.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Farm.Enabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(40, 40, 65)
        Notify("Farm: " .. (Config.Farm.Enabled and "ON" or "OFF"))
    end
)
farmStatus.Text = Config.Farm.Enabled and "ON" or "OFF"
farmStatus.TextColor3 = Config.Farm.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 5️⃣ Fly
local flyBtn, flyStatus = CreateMenuButton(
    "Fly",
    "✈️",
    Color3.fromRGB(50, 150, 255),
    yPos,
    function(btn, status)
        Config.Fly.Enabled = not Config.Fly.Enabled
        status.Text = Config.Fly.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Fly.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Fly.Enabled and Color3.fromRGB(50, 150, 255) or Color3.fromRGB(40, 40, 65)
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.PlatformStand = Config.Fly.Enabled
        end
        Notify("Fly: " .. (Config.Fly.Enabled and "ON" or "OFF"))
    end
)
flyStatus.Text = Config.Fly.Enabled and "ON" or "OFF"
flyStatus.TextColor3 = Config.Fly.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 6️⃣ Speed
local speedBtn, speedStatus = CreateMenuButton(
    "Speed Boost",
    "🏃",
    Color3.fromRGB(200, 150, 50),
    yPos,
    function(btn, status)
        Config.Speed.Enabled = not Config.Speed.Enabled
        status.Text = Config.Speed.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Speed.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Speed.Enabled and Color3.fromRGB(200, 150, 50) or Color3.fromRGB(40, 40, 65)
        if not Config.Speed.Enabled then
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("Humanoid") then
                character.Humanoid.WalkSpeed = 16
            end
        end
        Notify("Speed: " .. (Config.Speed.Enabled and "ON" or "OFF"))
    end
)
speedStatus.Text = Config.Speed.Enabled and "ON" or "OFF"
speedStatus.TextColor3 = Config.Speed.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 7️⃣ Anti-AFK
local afkBtn, afkStatus = CreateMenuButton(
    "Anti-AFK",
    "🛡️",
    Color3.fromRGB(100, 100, 200),
    yPos,
    function(btn, status)
        Config.AntiAFK.Enabled = not Config.AntiAFK.Enabled
        status.Text = Config.AntiAFK.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.AntiAFK.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.AntiAFK.Enabled and Color3.fromRGB(100, 100, 200) or Color3.fromRGB(40, 40, 65)
        Notify("Anti-AFK: " .. (Config.AntiAFK.Enabled and "ON" or "OFF"))
    end
)
afkStatus.Text = Config.AntiAFK.Enabled and "ON" or "OFF"
afkStatus.TextColor3 = Config.AntiAFK.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 8️⃣ Invisible (НЕВИДИМОСТЬ)
local invBtn, invStatus = CreateMenuButton(
    "Invisible",
    "👻",
    Color3.fromRGB(200, 100, 200),
    yPos,
    function(btn, status)
        Config.Invisible.Enabled = not Config.Invisible.Enabled
        status.Text = Config.Invisible.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Invisible.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Invisible.Enabled and Color3.fromRGB(200, 100, 200) or Color3.fromRGB(40, 40, 65)
        
        local character = LocalPlayer.Character
        if character then
            for _, part in pairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.Transparency = Config.Invisible.Enabled and 1 or 0
                end
            end
            if character:FindFirstChild("Head") then
                character.Head.Transparency = Config.Invisible.Enabled and 1 or 0
            end
        end
        Notify("Invisible: " .. (Config.Invisible.Enabled and "ON" or "OFF"))
    end
)
invStatus.Text = Config.Invisible.Enabled and "ON" or "OFF"
invStatus.TextColor3 = Config.Invisible.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

-- 9️⃣ Stretch (РАСТЯГ)
local strBtn, strStatus = CreateMenuButton(
    "Stretch",
    "📏",
    Color3.fromRGB(255, 100, 50),
    yPos,
    function(btn, status)
        Config.Stretch.Enabled = not Config.Stretch.Enabled
        status.Text = Config.Stretch.Enabled and "ON" or "OFF"
        status.TextColor3 = Config.Stretch.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
        btn.BackgroundColor3 = Config.Stretch.Enabled and Color3.fromRGB(255, 100, 50) or Color3.fromRGB(40, 40, 65)
        
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChild("Humanoid")
            if humanoid then
                if Config.Stretch.Enabled then
                    humanoid.HipHeight = Config.Stretch.Value
                else
                    humanoid.HipHeight = 0
                end
            end
        end
        Notify("Stretch: " .. (Config.Stretch.Enabled and "ON" or "OFF"))
    end
)
strStatus.Text = Config.Stretch.Enabled and "ON" or "OFF"
strStatus.TextColor3 = Config.Stretch.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
yPos = yPos + 53

UpdateCanvas()

-- ==============================================
-- КНОПКА ОТКРЫТИЯ МЕНЮ
-- ==============================================
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 60, 0, 60)
OpenBtn.Position = UDim2.new(0, 15, 0, 200)
OpenBtn.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
OpenBtn.BackgroundTransparency = 0.15
OpenBtn.Text = "🔥"
OpenBtn.TextSize = 32
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0)
OpenCorner.Parent = OpenBtn

OpenBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ==============================================
-- 1️⃣ NOCLIP СИСТЕМА
-- ==============================================
local function NoClip()
    if not Config.NoClip.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

RunService.RenderStepped:Connect(NoClip)

-- ==============================================
-- 2️⃣ ESP СИСТЕМА
-- ==============================================
local ESPObjects = {}

local function CreateESPForPlayer(player)
    if player == LocalPlayer then return end
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 200, 0, 40)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = ScreenGui
    nameLabel.ZIndex = 10
    nameLabel.Visible = false
    
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 0, 0, 0)
    box.BackgroundTransparency = 0.6
    box.BorderSizePixel = 2
    box.Parent = ScreenGui
    box.ZIndex = 9
    box.Visible = false
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 2, 0, 0)
    line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    line.BackgroundTransparency = 0.4
    line.Parent = ScreenGui
    line.ZIndex = 8
    line.Visible = false
    
    ESPObjects[player] = {NameLabel = nameLabel, Box = box, Line = line}
end

local function UpdateESP()
    for player, data in pairs(ESPObjects) do
        if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
            if data.NameLabel then data.NameLabel.Visible = false end
            if data.Box then data.Box.Visible = false end
            if data.Line then data.Line.Visible = false end
            continue
        end
        
        local rootPart = player.Character.HumanoidRootPart
        local role = GetPlayerRole(player)
        local color = GetRoleColor(role)
        local roleText = GetRoleText(role)
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(rootPart.Position)
        
        if onScreen and Config.ESP.Enabled then
            if data.NameLabel and Config.ESP.ShowNames then
                data.NameLabel.Visible = true
                data.NameLabel.Position = UDim2.new(0, screenPos.X - 100, 0, screenPos.Y - 70)
                data.NameLabel.Text = player.Name .. "\n" .. roleText
                data.NameLabel.TextColor3 = color
            else
                data.NameLabel.Visible = false
            end
            
            if data.Box and Config.ESP.ShowBoxes then
                data.Box.Visible = true
                local distance = (Camera.CFrame.Position - rootPart.Position).Magnitude
                local boxSize = math.clamp(400 / distance * 5, 30, 80)
                data.Box.Position = UDim2.new(0, screenPos.X - boxSize/2, 0, screenPos.Y - boxSize/2)
                data.Box.Size = UDim2.new(0, boxSize, 0, boxSize)
                data.Box.BorderColor3 = color
                data.Box.BackgroundColor3 = color
            else
                data.Box.Visible = false
            end
            
            if data.Line and Config.ESP.ShowLines then
                data.Line.Visible = true
                data.Line.Position = UDim2.new(0, screenPos.X - 1, 0, screenPos.Y + 20)
                data.Line.Size = UDim2.new(0, 2, 0, Camera.ViewportSize.Y - screenPos.Y - 20)
                data.Line.BackgroundColor3 = color
            else
                data.Line.Visible = false
            end
        else
            if data.NameLabel then data.NameLabel.Visible = false end
            if data.Box then data.Box.Visible = false end
            if data.Line then data.Line.Visible = false end
        end
    end
end

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then CreateESPForPlayer(player) end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(0.5)
        if not ESPObjects[player] then CreateESPForPlayer(player) end
    end)
    if player.Character then wait(0.5); CreateESPForPlayer(player) end
end)

Players.PlayerRemoving:Connect(function(player)
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            if obj then obj:Destroy() end
        end
        ESPObjects[player] = nil
    end
end)

RunService.RenderStepped:Connect(UpdateESP)

-- ==============================================
-- 3️⃣ AIMBOT СИСТЕМА
-- ==============================================
local function GetBestTarget()
    if not Config.Aimbot.Enabled then return nil end
    
    local bestTarget, bestDistance = nil, Config.Aimbot.FOV
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        if GetPlayerRole(player) ~= "Murderer" then continue end
        
        local rootPart = player.Character:FindFirstChild(Config.Aimbot.AimPart) or player.Character.HumanoidRootPart
        if not rootPart then continue end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(rootPart.Position)
        if not onScreen then continue end
        
        local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
        if distance < bestDistance then
            bestDistance = distance
            bestTarget = player
        end
    end
    return bestTarget
end

local function AimAt(target)
    if not target or not target.Character then return end
    local aimPart = target.Character:FindFirstChild(Config.Aimbot.AimPart) or target.Character.HumanoidRootPart
    if not aimPart then return end
    
    local direction = (aimPart.Position - Camera.CFrame.Position).Unit
    local newCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + direction)
    Camera.CFrame = Camera.CFrame:Lerp(newCFrame, 0.7)
end

RunService.RenderStepped:Connect(function()
    local target = GetBestTarget()
    if target then
        AimAt(target)
        if Config.Aimbot.AutoShoot then
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name == "Gun" or tool.Name == "Pistol") then
                local mouse = LocalPlayer:GetMouse()
                if mouse then
                    mouse.Button1Down:Fire()
                    wait(0.05)
                    mouse.Button1Up:Fire()
                end
            end
        end
    end
end)

-- ==============================================
-- 4️⃣ AUTO FARM СИСТЕМА
-- ==============================================
local function CollectCoins()
    if not Config.Farm.Enabled then return end
    local playerPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not playerPos then return end
    
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            if name:find("coin") or name:find("money") or name:find("cash") then
                local distance = (obj.Position - playerPos.Position).Magnitude
                if distance < Config.Farm.Radius then
                    if Config.Farm.Teleport and distance > 10 then
                        playerPos.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                        wait(0.05)
                    end
                    pcall(function()
                        firetouchinterest(playerPos, obj, 0)
                        wait(0.05)
                        firetouchinterest(playerPos, obj, 1)
                    end)
                end
            end
        end
    end
end

RunService.RenderStepped:Connect(CollectCoins)

-- ==============================================
-- 5️⃣ FLY СИСТЕМА
-- ==============================================
local function Fly()
    if not Config.Fly.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    humanoid.PlatformStand = true
    local camera = workspace.CurrentCamera
    local forward = camera.CFrame.LookVector * Vector3.new(1, 0, 1)
    local right = camera.CFrame.RightVector * Vector3.new(1, 0, 1)
    forward = forward.Unit
    right = right.Unit
    
    local moveVector = forward
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector = forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector = -forward end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector = -right end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector = right end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector = Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVector = Vector3.new(0, -1, 0) end
    
    if Config.Fly.Smooth then
        rootPart.Velocity = rootPart.Velocity:Lerp(moveVector * Config.Fly.Speed, 0.3)
    else
        rootPart.Velocity = moveVector * Config.Fly.Speed
    end
end

RunService.RenderStepped:Connect(Fly)

-- ==============================================
-- 6️⃣ SPEED BOOST СИСТЕМА
-- ==============================================
local function ApplySpeed()
    if not Config.Speed.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    if humanoid.WalkSpeed < Config.Speed.Value then
        humanoid.WalkSpeed = math.min(humanoid.WalkSpeed + 5, Config.Speed.Value)
    elseif humanoid.WalkSpeed > Config.Speed.Value then
        humanoid.WalkSpeed = math.max(humanoid.WalkSpeed - 5, Config.Speed.Value)
    end
end

RunService.RenderStepped:Connect(ApplySpeed)

-- ==============================================
-- 7️⃣ ANTI-AFK СИСТЕМА
-- ==============================================
local function AntiAFK()
    if not Config.AntiAFK.Enabled then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end

RunService.RenderStepped:Connect(AntiAFK)

-- ==============================================
-- 8️⃣ INVISIBLE СИСТЕМА (НЕВИДИМОСТЬ)
-- ==============================================
local function UpdateInvisible()
    if not Config.Invisible.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.Transparency = 1
        end
    end
end

RunService.RenderStepped:Connect(UpdateInvisible)

-- ==============================================
-- 9️⃣ STRETCH СИСТЕМА (РАСТЯГ)
-- ==============================================
local function UpdateStretch()
    if not Config.Stretch.Enabled then return end
    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.HipHeight = Config.Stretch.Value
    end
end

RunService.RenderStepped:Connect(UpdateStretch)

-- ==============================================
-- ИНФОРМАЦИЯ
-- ==============================================
print("========================================")
print("  🔥 MM2 ULTIMATE MENU v12.0 загружен!")
print("========================================")
print("  ✅ Все функции в столбик!")
print("  ✅ Прокрутка меню!")
print("  ✅ Невидимость (Invisible)!")
print("  ✅ Растяг (Stretch)!")
print("  📱 Нажми 🔥 для открытия меню")
print("========================================")

Notify("🔥 Нажми 🔥 для открытия меню!")
