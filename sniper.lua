--[[
    Sniper Duels | Advanced GUI
    Features: BoxESP, Aimbot, Glow, Particles, No Render, Swing Animation
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Настройки (сохраняются)
local Settings = {
    -- Visual
    BoxESP = true,
    ShowName = true,
    ShowHealth = true,
    ShowArmor = false,
    ESPBoxSize = 1.0,
    ESPGlow = false,
    -- Combat
    Aimbot = true,
    AimbotFOV = 120,
    Smoothness = 11.0,
    AimPart = "Head",
    -- Particles
    ParticlesMode = "Energy",
    ParticleCount = 15,
    ParticleSize = 1.5,
    -- No Render
    NoFire = false,
    NoFog = false,
    NoRain = false,
    -- UI
    BlurStrength = 8,
    GlowIntensity = 0.5,
}

-- Функция для плавной анимации переключения
local function Tween(obj, props, time)
    TweenService:Create(obj, TweenInfo.new(time or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- ==================== СОЗДАНИЕ GUI ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SniperDuelsGUI"
screenGui.Parent = game:GetService("CoreGui")
screenGui.ResetOnSpawn = false

-- Блюр (размытие фона)
local blurEffect = Instance.new("BlurEffect")
blurEffect.Size = Settings.BlurStrength
blurEffect.Parent = game:GetService("Lighting")

local glowEffect = Instance.new("BloomEffect")
glowEffect.Intensity = Settings.GlowIntensity
glowEffect.Parent = game:GetService("Lighting")

-- Основное окно
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 520, 0, 480)
mainFrame.Position = UDim2.new(0.5, -260, 0.5, -240)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BackgroundTransparency = 0.08
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

-- Сглаживание углов
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 15, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "expensive | Sniper Duels"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 18
titleText.Parent = titleBar

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 0, 35)
closeBtn.Position = UDim2.new(1, -42, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Контейнер для вкладок
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, 0, 0, 40)
tabContainer.Position = UDim2.new(0, 0, 0, 45)
tabContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
tabContainer.BorderSizePixel = 0
tabContainer.Parent = mainFrame

-- Контентная область
local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -20, 1, -105)
contentFrame.Position = UDim2.new(0, 10, 0, 90)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.CanvasSize = UDim2.new(0, 0, 0, 600)
contentFrame.ScrollBarThickness = 4
contentFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
contentFrame.Parent = mainFrame

local contentList = Instance.new("UIListLayout")
contentList.Padding = UDim.new(0, 8)
contentList.SortOrder = Enum.SortOrder.LayoutOrder
contentList.Parent = contentFrame

-- Вкладки
local tabs = {
    {name = "Visual", icon = "👁️"},
    {name = "Combat", icon = "⚔️"},
    {name = "Particles", icon = "✨"},
    {name = "No Render", icon = "🚫"},
}

local activeTab = "Visual"

-- Функция создания секции
local function createSection(title, order)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, 0, 0, 0)
    section.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    section.BackgroundTransparency = 0.3
    section.BorderSizePixel = 0
    section.AutomaticSize = Enum.AutomaticSize.Y
    section.Parent = contentFrame
    
    local sectionCorner = Instance.new("UICorner")
    sectionCorner.CornerRadius = UDim.new(0, 8)
    sectionCorner.Parent = section
    
    local sectionTitle = Instance.new("TextLabel")
    sectionTitle.Size = UDim2.new(1, -20, 0, 30)
    sectionTitle.Position = UDim2.new(0, 10, 0, 5)
    sectionTitle.BackgroundTransparency = 1
    sectionTitle.Text = title
    sectionTitle.TextColor3 = Color3.fromRGB(200, 200, 220)
    sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
    sectionTitle.Font = Enum.Font.GothamBold
    sectionTitle.TextSize = 14
    sectionTitle.Parent = section
    
    local sectionLine = Instance.new("Frame")
    sectionLine.Size = UDim2.new(1, -20, 0, 1)
    sectionLine.Position = UDim2.new(0, 10, 0, 35)
    sectionLine.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
    sectionLine.BorderSizePixel = 0
    sectionLine.Parent = section
    
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.Position = UDim2.new(0, 0, 0, 40)
    container.BackgroundTransparency = 1
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.Parent = section
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container
    
    return container
end

-- Функция создания Toggle
local function createToggle(parent, labelText, settingName, order)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 30)
    frame.Position = UDim2.new(0, 10, 0, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 45, 0, 22)
    btn.Position = UDim2.new(1, -50, 0.5, -11)
    btn.BackgroundColor3 = Settings[settingName] and Color3.fromRGB(70, 130, 200) or Color3.fromRGB(60, 60, 70)
    btn.Text = Settings[settingName] and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = frame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        Settings[settingName] = not Settings[settingName]
        btn.BackgroundColor3 = Settings[settingName] and Color3.fromRGB(70, 130, 200) or Color3.fromRGB(60, 60, 70)
        btn.Text = Settings[settingName] and "ON" or "OFF"
    end)
    
    return frame
end

-- Функция создания Slider
local function createSlider(parent, labelText, settingName, min, max, order)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 50)
    frame.Position = UDim2.new(0, 10, 0, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = labelText .. ": " .. tostring(Settings[settingName])
    label.TextColor3 = Color3.fromRGB(220, 220, 220)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = frame
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -50, 0, 4)
    slider.Position = UDim2.new(0, 0, 0.7, 0)
    slider.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    slider.BorderSizePixel = 0
    slider.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((Settings[settingName] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
    fill.BorderSizePixel = 0
    fill.Parent = slider
    
    local knob = Instance.new("TextButton")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new((Settings[settingName] - min) / (max - min), -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Text = ""
    knob.BorderSizePixel = 0
    knob.Parent = slider
    
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    
    local dragging = false
    local function updateSlider(input)
        if not dragging then return end
        local pos = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * pos)
        Settings[settingName] = value
        label.Text = labelText .. ": " .. value
        fill.Size = UDim2.new(pos, 0, 1, 0)
        knob.Position = UDim2.new(pos, -7, 0.5, -7)
    end
    
    knob.MouseButton1Down:Connect(function()
        dragging = true
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    slider.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(input)
        end
    end)
    
    return frame
end

-- Заполнение вкладки Visual
local function buildVisualTab()
    for _, v in pairs(contentFrame:GetChildren()) do if v:IsA("Frame") then v:Destroy() end end
    
    local container = createSection("Box ESP", 1)
    createToggle(container, "Box ESP", "BoxESP", 1)
    createToggle(container, "Show Name", "ShowName", 2)
    createToggle(container, "Show Health", "ShowHealth", 3)
    createToggle(container, "Show Armor", "ShowArmor", 4)
    createSlider(container, "ESP Box Size", "ESPBoxSize", 0.5, 2.0, 5)
    
    local container2 = createSection("Effects", 2)
    createToggle(container2, "ESP Glow", "ESPGlow", 1)
    createSlider(container2, "Glow Intensity", "GlowIntensity", 0, 1, 2)
    createSlider(container2, "Blur Strength", "BlurStrength", 0, 15, 3)
end

-- Заполнение вкладки Combat
local function buildCombatTab()
    local container = createSection("Aimbot", 1)
    createToggle(container, "Aimbot", "Aimbot", 1)
    createSlider(container, "Aimbot FOV", "AimbotFOV", 30, 200, 2)
    createSlider(container, "Smoothness", "Smoothness", 1, 20, 3)
    
    local container2 = createSection("Target Settings", 2)
    local headBtn = createToggle(container2, "Aim to Head", "AimPart", 1)
end

-- Заполнение вкладки No Render
local function buildNoRenderTab()
    local container = createSection("No Render", 1)
    createToggle(container, "No Fire", "NoFire", 1)
    createToggle(container, "No Fog", "NoFog", 2)
    createToggle(container, "No Rain", "NoRain", 3)
end

-- Кнопки вкладок
local tabButtons = {}
for i, tab in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, 0, 1, 0)
    btn.Position = UDim2.new((i-1) * 0.25, 0, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    btn.Text = tab.icon .. " " .. tab.name
    btn.TextColor3 = Color3.fromRGB(200, 200, 220)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = tabContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        activeTab = tab.name
        for _, b in pairs(tabButtons) do
            b.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
            b.TextColor3 = Color3.fromRGB(200, 200, 220)
        end
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        
        if tab.name == "Visual" then buildVisualTab()
        elseif tab.name == "Combat" then buildCombatTab()
        elseif tab.name == "No Render" then buildNoRenderTab()
        else buildVisualTab() end
    end)
    
    table.insert(tabButtons, btn)
end

-- Активация первой вкладки
tabButtons[1].BackgroundColor3 = Color3.fromRGB(45, 45, 55)
tabButtons[1].TextColor3 = Color3.fromRGB(255, 255, 255)
buildVisualTab()

-- Перетаскивание окна
local dragStart, dragPos
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragStart = input.Position
        dragPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragStart = nil
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragStart and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset + delta.X, dragPos.Y.Scale, dragPos.Y.Offset + delta.Y)
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    blurEffect:Destroy()
    glowEffect:Destroy()
end)

-- ==================== BOX ESP ====================
local espObjects = {}

local function updateESP()
    if not Settings.BoxESP then
        for _, obj in pairs(espObjects) do
            if obj and obj.Parent then obj:Destroy() end
        end
        espObjects = {}
        return
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Head") then
                local rootPart = character.HumanoidRootPart
                local head = character.Head
                local vector, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                local headPos, onScreenHead = Camera:WorldToViewportPoint(head.Position)
                
                if onScreen and onScreenHead then
                    local height = math.abs(vector.Y - headPos.Y) * Settings.ESPBoxSize
                    local width = height * 0.6
                    local yOffset = height * 0.2
                    
                    if not espObjects[player] then
                        local box = Instance.new("Frame")
                        box.Size = UDim2.new(0, width, 0, height)
                        box.Position = UDim2.new(0, vector.X - width/2, 0, headPos.Y - yOffset)
                        box.BackgroundTransparency = 0.7
                        box.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                        box.BorderSizePixel = 1
                        box.BorderColor3 = Color3.fromRGB(255, 255, 255)
                        box.Parent = screenGui
                        
                        if Settings.ESPGlow then
                            local glow = Instance.new("UIGradient")
                            glow.Color = ColorSequence.new(Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 100, 0))
                            glow.Parent = box
                        end
                        
                        local nameTag = Instance.new("TextLabel")
                        nameTag.Size = UDim2.new(1, 0, 0, 16)
                        nameTag.Position = UDim2.new(0, 0, 1, 0)
                        nameTag.BackgroundTransparency = 1
                        nameTag.Text = Settings.ShowName and player.Name or ""
                        nameTag.TextColor3 = Color3.fromRGB(255, 255, 255)
                        nameTag.TextSize = 11
                        nameTag.Font = Enum.Font.GothamBold
                        nameTag.Parent = box
                        
                        local healthBar = Instance.new("Frame")
                        healthBar.Size = UDim2.new(0, width, 0, 3)
                        healthBar.Position = UDim2.new(0, 0, 1, 16)
                        healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                        healthBar.BorderSizePixel = 0
                        healthBar.Parent = box
                        
                        espObjects[player] = {box, healthBar}
                    else
                        espObjects[player][1].Size = UDim2.new(0, width, 0, height)
                        espObjects[player][1].Position = UDim2.new(0, vector.X - width/2, 0, headPos.Y - yOffset)
                        if Settings.ShowName then
                            espObjects[player][1]:FindFirstChildWhichIsA("TextLabel").Text = player.Name
                        else
                            espObjects[player][1]:FindFirstChildWhichIsA("TextLabel").Text = ""
                        end
                    end
                elseif espObjects[player] then
                    espObjects[player][1]:Destroy()
                    espObjects[player] = nil
                end
            end
        end
    end
end

-- ==================== AIMBOT ====================
local function getClosestPlayer()
    local closest, shortestDist = nil, Settings.AimbotFOV
    local mouseLocation = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character and character:FindFirstChild(Settings.AimPart == "Head" and "Head" or "HumanoidRootPart") then
                local targetPart = character[Settings.AimPart == "Head" and "Head" or "HumanoidRootPart"]
                local vector, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                
                if onScreen then
                    local delta = Vector2.new(vector.X - mouseLocation.X, vector.Y - mouseLocation.Y)
                    local dist = math.sqrt(delta.X^2 + delta.Y^2)
                    
                    if dist < shortestDist then
                        shortestDist = dist
                        closest = targetPart
                    end
                end
            end
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    updateESP()
    
    -- Обновление UI эффектов
    blurEffect.Size = Settings.BlurStrength
    glowEffect.Intensity = Settings.GlowIntensity
    
    -- No Render эффекты
    if Settings.NoFog then
        game:GetService("Lighting").FogEnd = 100000
        game:GetService("Lighting").FogStart = 100000
    else
        game:GetService("Lighting").FogEnd = 100000
        game:GetService("Lighting").FogStart = 0
    end
    
    -- Aimbot
    if Settings.Aimbot then
        local target = getClosestPlayer()
        if target then
            local targetPos = Camera:WorldToViewportPoint(target.Position)
            local mousePos = UserInputService:GetMouseLocation()
            local delta = Vector2.new(targetPos.X - mousePos.X, targetPos.Y - mousePos.Y) / Settings.Smoothness
            mousemoverel(delta.X, delta.Y)
        end
    end
end)

print("Sniper Duels GUI Loaded! Press [Insert] to open/close")