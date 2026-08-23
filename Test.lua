--[[
    MM2 Script - ESP & Aimbot
    Работает на большинстве популярных эксплоитов
]]

-- Настройки
local Settings = {
    ESP = {
        Enabled = true,
        ShowMurderer = true,
        ShowSheriff = true,
        ShowInnocent = true,
        ShowDistance = true,
        ShowRole = true,
        BoxColor = Color3.fromRGB(255, 255, 255),
        MurdererColor = Color3.fromRGB(255, 0, 0),
        SheriffColor = Color3.fromRGB(0, 100, 255),
        InnocentColor = Color3.fromRGB(0, 255, 0),
        TeamCheck = true
    },
    Aimbot = {
        Enabled = false,
        AimAtMurderer = true,
        FOV = 100,
        Smoothness = 0.5,
        TeamCheck = true,
        VisibleCheck = true
    },
    GunMods = {
        NoRecoil = true,
        RapidFire = true,
        InfiniteAmmo = true
    }
}

-- Сервисы
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MM2ScriptGUI"
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Position = UDim2.new(0.5, -125, 0.5, -175)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TitleBar.Text = "MM2 Script v1.0"
TitleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleBar.Font = Enum.Font.SourceSansBold
TitleBar.TextSize = 16
TitleBar.Parent = MainFrame

-- Функции ESP
local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.Parent = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.5
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard"
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = character:WaitForChild("Head")
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.TextSize = 14
    textLabel.Parent = billboard
    
    local function updateESP()
        if not character or not character.Parent then return end
        
        local role = "Неизвестно"
        local color = Settings.ESP.BoxColor
        
        -- Определение роли
        local backpack = player:FindFirstChild("Backpack")
        local characterFolder = character:FindFirstChild("Folder")
        
        if characterFolder then
            local knife = characterFolder:FindFirstChild("Knife")
            local gun = characterFolder:FindFirstChild("Gun")
            
            if gun then
                role = "Шериф"
                color = Settings.ESP.SheriffColor
            elseif knife then
                role = "Маньяк"
                color = Settings.ESP.MurdererColor
            else
                role = "Невинный"
                color = Settings.ESP.InnocentColor
            end
        end
        
        highlight.FillColor = color
        highlight.OutlineColor = color
        
        local info = player.Name
        if Settings.ESP.ShowRole then
            info = info .. "\n[" .. role .. "]"
        end
        if Settings.ESP.ShowDistance then
            local distance = math.floor((LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("HumanoidRootPart")) and (LocalPlayer.Character.HumanoidRootPart.Position - character.HumanoidRootPart.Position).Magnitude or 0)
            info = info .. "\nДистанция: " .. distance .. "м"
        end
        
        textLabel.Text = info
        textLabel.TextColor3 = color
    end
    
    updateESP()
    return updateESP
end

-- Aimbot
local function GetClosestMurderer()
    local closest = nil
    local shortestDistance = Settings.Aimbot.FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            
            -- Проверка роли
            local isMurderer = false
            local characterFolder = player.Character:FindFirstChild("Folder")
            if characterFolder then
                local knife = characterFolder:FindFirstChild("Knife")
                if knife then
                    isMurderer = true
                end
            end
            
            if Settings.Aimbot.TeamCheck or isMurderer then
                local screenPos, onScreen = Camera:WorldToScreenPoint(player.Character.HumanoidRootPart.Position)
                
                if onScreen then
                    local mousePos = UserInputService:GetMouseLocation()
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    
                    if distance < shortestDistance then
                        closest = player
                        shortestDistance = distance
                    end
                end
            end
        end
    end
    
    return closest
end

-- Обновление ESP для всех игроков
local espConnections = {}

local function UpdateAllESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if Settings.ESP.Enabled then
                if not espConnections[player] then
                    local updateFunc = CreateESP(player)
                    if updateFunc then
                        espConnections[player] = updateFunc
                    end
                end
            end
        end
    end
end

-- Автоматическое обновление при спавне
Players.PlayerAdded:Connect(function(player)
    if Settings.ESP.Enabled and player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            wait(0.5)
            local updateFunc = CreateESP(player)
            if updateFunc then
                espConnections[player] = updateFunc
            end
        end)
    end
end)

-- Главный цикл
RunService.RenderStepped:Connect(function()
    if Settings.ESP.Enabled then
        for player, updateFunc in pairs(espConnections) do
            if updateFunc then
                updateFunc()
            end
        end
    end
    
    if Settings.Aimbot.Enabled then
        local target = GetClosestMurderer()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            -- Плавное наведение
            local targetPos = Camera:WorldToScreenPoint(target.Character.HumanoidRootPart.Position)
            local mousePos = UserInputService:GetMouseLocation()
            
            local newPos = Vector2.new(
                mousePos.X + (targetPos.X - mousePos.X) * Settings.Aimbot.Smoothness,
                mousePos.Y + (targetPos.Y - mousePos.Y) * Settings.Aimbot.Smoothness
            )
            
            -- Перемещение мыши (может не работать на всех эксплоитах)
            mousemoverel((targetPos.X - mousePos.X) * Settings.Aimbot.Smoothness, (targetPos.Y - mousePos.Y) * Settings.Aimbot.Smoothness)
        end
    end
end)

-- Создание кнопок GUI
local function CreateButton(text, position, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 35)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.SourceSansBold
    button.TextSize = 14
    button.Parent = MainFrame
    
    button.MouseButton1Click:Connect(callback)
    return button
end

-- Кнопки
local yOffset = 40
local function AddButton(text, callback)
    local button = CreateButton(text, UDim2.new(0, 10, 0, yOffset), callback)
    yOffset = yOffset + 40
    return button
end

AddButton("ESP: ВКЛ/ВЫКЛ", function()
    Settings.ESP.Enabled = not Settings.ESP.Enabled
    if Settings.ESP.Enabled then
        UpdateAllESP()
    end
end)

AddButton("Aimbot: ВКЛ/ВЫКЛ", function()
    Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
end)

AddButton("Показать маньяков", function()
    Settings.ESP.ShowMurderer = not Settings.ESP.ShowMurderer
end)

AddButton("No Recoil", function()
    Settings.GunMods.NoRecoil = not Settings.GunMods.NoRecoil
end)

AddButton("Rapid Fire", function()
    Settings.GunMods.RapidFire = not Settings.GunMods.RapidFire
end)

AddButton("Закрыть скрипт", function()
    ScreenGui:Destroy()
end)

-- Инициализация
UpdateAllESP()

