-- DOORS MOBILE SCRIPT
-- Полностью адаптирован под телефон
-- Кнопка скрытия/показа внизу экрана

local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local ws = workspace
local coregui = game:GetService("CoreGui")

-- Очистка старых гуи
for _, v in pairs(coregui:GetChildren()) do
    if v.Name == "DoorMobileHub" then v:Destroy() end
end

-- Создаём GUI
local gui = Instance.new("ScreenGui")
gui.Name = "DoorMobileHub"
gui.ResetOnSpawn = false
gui.Parent = coregui

-- Кнопка открытия/закрытия (всегда на экране)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 60, 0, 60)
ToggleBtn.Position = UDim2.new(0, 10, 1, -70)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
ToggleBtn.Text = "🚪"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.TextSize = 28
ToggleBtn.Font = Enum.Font.SourceSansBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.ZIndex = 100
ToggleBtn.Parent = gui

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 30)

-- Основное окно
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0.92, 0, 0.7, 0)
Main.Position = UDim2.new(0.04, 0, 0.05, 0)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Main.BorderSizePixel = 2
Main.BorderColor3 = Color3.fromRGB(150, 0, 255)
Main.ClipsDescendants = true
Main.Visible = false
Main.ZIndex = 99
Main.Parent = gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

-- Заголовок
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
Header.BorderSizePixel = 0
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, 0, 1, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "DOORS MOBILE"
TitleText.TextColor3 = Color3.new(1, 1, 1)
TitleText.TextSize = 20
TitleText.Font = Enum.Font.SourceSansBold
TitleText.Parent = Header

-- Контент со скроллом
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -8, 1, -50)
Content.Position = UDim2.new(0, 4, 0, 48)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 6
Content.ScrollBarImageColor3 = Color3.fromRGB(150, 0, 255)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.ScrollingDirection = Enum.ScrollingDirection.Y
Content.BorderSizePixel = 0
Content.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.Parent = Content

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)
end)

-- Функция создания крупной кнопки (для пальцев)
local function Button(text, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 45)
    btn.BackgroundColor3 = color or Color3.fromRGB(120, 0, 220)
    btn.Text = text
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 16
    btn.Font = Enum.Font.SourceSansBold
    btn.BorderSizePixel = 0
    btn.Parent = Content
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    btn.MouseButton1Click:Connect(callback)
    
    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = Color3.fromRGB(180, 50, 255)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = color or Color3.fromRGB(120, 0, 220)
    end)
    
    return btn
end

-- Функция создания переключателя
local function Toggle(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 45)
    btn.BackgroundColor3 = Color3.fromRGB(80, 0, 150)
    btn.Text = text .. " [OFF]"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 16
    btn.Font = Enum.Font.SourceSansBold
    btn.BorderSizePixel = 0
    btn.Parent = Content
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local enabled = false
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.Text = text .. (enabled and " [ON]" or " [OFF]")
        btn.BackgroundColor3 = enabled and Color3.fromRGB(0, 180, 80) or Color3.fromRGB(80, 0, 150)
        callback(enabled)
    end)
    
    return btn
end

-- Разделитель
local function Separator(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -8, 0, 30)
    label.BackgroundTransparency = 1
    label.Text = "━━ " .. text .. " ━━"
    label.TextColor3 = Color3.fromRGB(200, 150, 255)
    label.TextSize = 16
    label.Font = Enum.Font.SourceSansBold
    label.Parent = Content
    return label
end

-- Выбор цели
local targetPlayer = nil

-- ============== ФУНКЦИОНАЛ ==============

-- Бессмертие
Toggle("БЕССМЕРТИЕ", function(state)
    if state then
        spawn(function()
            while state do
                task.wait()
                pcall(function()
                    local c = player.Character
                    local h = c and c:FindFirstChild("Humanoid")
                    if h then h.Health = h.MaxHealth + 99999; h.MaxHealth = h.Health end
                end)
            end
        end)
    end
end)

-- Ноклип
Toggle("НОКЛИП (СКВОЗЬ СТЕНЫ)", function(state)
    spawn(function()
        while state do
            task.wait()
            pcall(function()
                local c = player.Character
                if c then
                    for _, p in pairs(c:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
            end)
        end
        pcall(function()
            local c = player.Character
            if c then
                for _, p in pairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = true end
                end
            end
        end)
    end)
end)

-- Скорости
Separator("СКОРОСТЬ")

Button("СКОРОСТЬ x2 (32)", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.WalkSpeed = 32 end
    end)
end)

Button("СКОРОСТЬ x3 (50)", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.WalkSpeed = 50 end
    end)
end)

Button("СКОРОСТЬ x5 (80)", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.WalkSpeed = 80 end
    end)
end)

Button("СБРОС СКОРОСТИ", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.WalkSpeed = 16 end
    end)
end)

-- Прыжки
Separator("ПРЫЖОК")

Button("СУПЕР ПРЫЖОК (150)", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.JumpPower = 150 end
    end)
end)

Button("МЕГА ПРЫЖОК (300)", function()
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChild("Humanoid")
        if h then h.JumpPower = 300 end
    end)
end)

-- Мир
Separator("МИР")

Toggle("ФУЛЛБРАЙТ (ЯРКО)", function(state)
    if state then
        game.Lighting.Brightness = 5
        game.Lighting.ClockTime = 12
        game.Lighting.FogEnd = 999999
    else
        game.Lighting.Brightness = 1
        game.Lighting.FogEnd = 1000
    end
end)

Button("ПОДОБРАТЬ ВСЁ", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            fireproximityprompt(v)
        end
    end
end, Color3.fromRGB(0, 150, 80))

Button("УБИТЬ ВСЕХ МОНСТРОВ", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v ~= player.Character then
            v.Humanoid.Health = 0
        end
    end
end, Color3.fromRGB(200, 30, 30))

-- Телепорты
Separator("ТЕЛЕПОРТЫ")

Button("ТП К ШКАФУ", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name == "Wardrobe" and v:IsA("Model") then
            local p = v:FindFirstChildOfClass("BasePart")
            if p then
                player.Character.HumanoidRootPart.CFrame = p.CFrame + Vector3.new(0, 3, 0)
                break
            end
        end
    end
end, Color3.fromRGB(100, 100, 220))

Button("ТП К СЛЕД. ДВЕРИ", function()
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == "Door" and v:FindFirstChild("Door") then
            local d = v.Door
            if d:IsA("BasePart") and d.Transparency < 0.5 then
                root.CFrame = d.CFrame + d.CFrame.LookVector * 4
                break
            end
        end
    end
end, Color3.fromRGB(100, 100, 220))

-- Авто-фарм
Separator("АВТО")

Toggle("АВТО-ФАРМ", function(state)
    if state then
        spawn(function()
            while state do
                task.wait(0.3)
                pcall(function()
                    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                    if not root then return end
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("Model") and v.Name == "Door" and v:FindFirstChild("Door") then
                            local d = v.Door
                            if d:IsA("BasePart") and d.Transparency < 0.5 then
                                root.CFrame = d.CFrame + d.CFrame.LookVector * 3
                                task.wait(0.1)
                                fireproximityprompt(d)
                            end
                        end
                    end
                end)
            end
        end)
    end
end)

Toggle("АВТО-ПРЯТКИ", function(state)
    if state then
        spawn(function()
            while state do
                task.wait(0.5)
                pcall(function()
                    local char = player.Character
                    if not char then return end
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj.Name == "Wardrobe" or obj.Name == "Bed" then
                            local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                            if pp then
                                fireproximityprompt(pp)
                                break
                            end
                        end
                    end
                end)
            end
        end)
    end
end)

-- ESP
Separator("ESP")

Toggle("ESP МОНСТРОВ", function(state)
    if state then
        spawn(function()
            while state do
                task.wait(0.2)
                pcall(function()
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("Head") and v ~= player.Character then
                            if not v:FindFirstChild("ESP_M") then
                                local h = Instance.new("Highlight")
                                h.Name = "ESP_M"
                                h.FillColor = Color3.fromRGB(255, 0, 0)
                                h.FillTransparency = 0.4
                                h.Parent = v
                            end
                        end
                    end
                end)
            end
            for _, v in pairs(workspace:GetDescendants()) do
                if v:FindFirstChild("ESP_M") then v.ESP_M:Destroy() end
            end
        end)
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:FindFirstChild("ESP_M") then v.ESP_M:Destroy() end
        end
    end
end)

Toggle("ESP ПРЕДМЕТОВ", function(state)
    if state then
        spawn(function()
            while state do
                task.wait(0.2)
                pcall(function()
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("Model") and (v.Name:find("Key") or v.Name:find("Crucifix") or v.Name:find("Book") or v.Name == "GoldPile") then
                            if not v:FindFirstChild("ESP_I") then
                                local h = Instance.new("Highlight")
                                h.Name = "ESP_I"
                                h.FillColor = Color3.fromRGB(255, 255, 0)
                                h.FillTransparency = 0.4
                                h.Parent = v
                            end
                        end
                    end
                end)
            end
            for _, v in pairs(workspace:GetDescendants()) do
                if v:FindFirstChild("ESP_I") then v.ESP_I:Destroy() end
            end
        end)
    else
        for _, v in pairs(workspace:GetDescendants()) do
            if v:FindFirstChild("ESP_I") then v.ESP_I:Destroy() end
        end
    end
end)

-- ============== ВЫДАЧА ДРУГИМ ==============
Separator("ВЫДАТЬ ДРУГОМУ")

-- Список игроков
for _, plr in pairs(game.Players:GetPlayers()) do
    if plr ~= player then
        Button("🎯 " .. plr.Name, function()
            targetPlayer = plr
        end, Color3.fromRGB(60, 60, 80))
    end
end

Button("ОБНОВИТЬ ИГРОКОВ", function()
    -- Перезапусти скрипт
end, Color3.fromRGB(80, 80, 80))

Button("-> БЕССМЕРТИЕ", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local h = c and c:FindFirstChild("Humanoid")
    if h then h.MaxHealth = 99999; h.Health = 99999 end
    spawn(function()
        while targetPlayer do
            task.wait()
            pcall(function()
                local cc = targetPlayer.Character
                local hh = cc and cc:FindFirstChild("Humanoid")
                if hh then hh.Health = 99999 end
            end)
        end
    end)
end, Color3.fromRGB(0, 160, 80))

Button("-> НОКЛИП", function()
    if not targetPlayer then return end
    spawn(function()
        while targetPlayer do
            task.wait()
            pcall(function()
                local c = targetPlayer.Character
                if c then
                    for _, p in pairs(c:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
            end)
        end
    end)
end, Color3.fromRGB(0, 160, 80))

Button("-> ТП КО МНЕ", function()
    if not targetPlayer then return end
    local tc = targetPlayer.Character
    local mc = player.Character
    if tc and mc and tc:FindFirstChild("HumanoidRootPart") and mc:FindFirstChild("HumanoidRootPart") then
        tc.HumanoidRootPart.CFrame = mc.HumanoidRootPart.CFrame + Vector3.new(3, 0, 0)
    end
end, Color3.fromRGB(80, 80, 220))

Button("-> ТП К НЕМУ", function()
    if not targetPlayer then return end
    local tc = targetPlayer.Character
    local mc = player.Character
    if tc and mc and tc:FindFirstChild("HumanoidRootPart") and mc:FindFirstChild("HumanoidRootPart") then
        mc.HumanoidRootPart.CFrame = tc.HumanoidRootPart.CFrame + Vector3.new(3, 0, 0)
    end
end, Color3.fromRGB(80, 80, 220))

Button("-> УБИТЬ", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local h = c and c:FindFirstChild("Humanoid")
    if h then h.Health = 0 end
end, Color3.fromRGB(200, 30, 30))

Button("-> ВЗОРВАТЬ", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r then
        local exp = Instance.new("Explosion")
        exp.Position = r.Position
        exp.BlastRadius = 20
        exp.BlastPressure = 999999
        exp.Parent = workspace
        local h = c:FindFirstChild("Humanoid")
        if h then h.Health = 0 end
    end
end, Color3.fromRGB(255, 80, 0))

Button("-> ФЛИНГ (ОТБРОСИТЬ)", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r then
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(999999, 999999, 999999)
        bv.Velocity = Vector3.new(math.random(-400, 400), 1000, math.random(-400, 400))
        bv.Parent = r
        task.delay(1, function() bv:Destroy() end)
    end
end, Color3.fromRGB(255, 150, 0))

Button("-> ЗАМОРОЗИТЬ", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r then r.Anchored = true end
end, Color3.fromRGB(0, 180, 255))

Button("-> РАЗМОРОЗИТЬ", function()
    if not targetPlayer then return end
    local c = targetPlayer.Character
    local r = c and c:FindFirstChild("HumanoidRootPart")
    if r then r.Anchored = false end
end, Color3.fromRGB(0, 180, 255))

Button("-> ДАТЬ ВСЕ ПРЕДМЕТЫ", function()
    if not targetPlayer then return end
    local tools = {"Crucifix", "Flashlight", "Lighter", "Lockpick", "Vitamins"}
    for _, name in pairs(tools) do
        local t = Instance.new("Tool")
        t.Name = name
        t.RequiresHandle = false
        t.ToolTip = name
        pcall(function() t.Parent = targetPlayer.Backpack end)
    end
end, Color3.fromRGB(200, 200, 0))

-- Кнопка закрытия в меню
Button("❌ ЗАКРЫТЬ МЕНЮ", function()
    Main.Visible = false
end, Color3.fromRGB(180, 40, 40))

-- Обработчик кнопки открытия/закрытия
ToggleBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- Жест свайпа для открытия (дополнительно)
local swipeStart = nil
Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        swipeStart = input.Position
    end
end)

Main.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch and swipeStart then
        local delta = input.Position - swipeStart
        if delta.Y > 100 then
            Main.Visible = false
        end
        swipeStart = nil
    end
end)

-- Анти-АФК
player.Idled:Connect(function()
    game:GetService("VirtualUser"):CaptureController()
    game:GetService("VirtualUser"):ClickButton2(Vector2.new())
end)

-- Обновление размера канваса
Content.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)

print("DOORS MOBILE ЗАГРУЖЕН!")
print("Нажми фиолетовую кнопку 🚪 внизу слева чтобы открыть меню")
print("Потяни меню вниз чтобы закрыть")
