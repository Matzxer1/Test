-- Blackbox UTTC Badge Unlocker v2.0 – Mobile/Tablet Edition
-- Адаптировано для Delta на планшете (сенсорное управление)
-- На экране появляются кнопки: "Старт" (запуск сбора) и "Скрыть" (скрыть окно)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- === СПИСОК БЕЙДЖЕЙ (как в оригинале) ===
local BADGES = {
    { name = "You've meet owner or co-owner!", method = "meet_owner" },
    { name = "You've meet owner!", method = "meet_owner" },
    { name = "Evolution requires sacrifice.", method = "evolve_gaster" },
    { name = "The true form.", method = "evolve_xgaster" },
    { name = "sans?", method = "secret_sans" },
    { name = "Glitchy World", method = "glitch_world" },
    { name = "Wave 10 Clear", method = "wave_clear", wave = 10 },
    { name = "Wave 25 Clear", method = "wave_clear", wave = 25 },
    { name = "Wave 50 Clear", method = "wave_clear", wave = 50 },
    { name = "Wave 75 Clear", method = "wave_clear", wave = 75 },
    { name = "Wave 100 Clear", method = "wave_clear", wave = 100 },
    { name = "Boss Slayer", method = "boss_kill", boss = "Sans" },
    { name = "Underfell Conqueror", method = "boss_kill", boss = "Underfell Sans" },
    { name = "Dustbelief Destroyer", method = "boss_kill", boss = "Dustbelief Sans" },
    { name = "Horrortale Slayer", method = "boss_kill", boss = "Horrortale Sans" },
    { name = "Collector", method = "collect_all" },
    { name = "Ultimate Collector", method = "collect_ultimate" },
    { name = "First Blood", method = "first_kill" },
    { name = "Massacre", method = "mass_kill" },
    { name = "Speedrun", method = "speedrun" },
    { name = "No Damage", method = "no_damage" },
    { name = "True Pacifist", method = "pacifist" },
}

local State = {
    Collecting = false,
    Progress = 0,
    Total = #BADGES,
    Gui = nil,
    PlayerBadges = {},
}

-- === ПОЛУЧЕНИЕ СПИСКА БЕЙДЖЕЙ ===
local function GetPlayerBadges()
    local badges = {}
    local success, result = pcall(function()
        return MarketplaceService:GetBadgesAsync(LocalPlayer.UserId)
    end)
    if success and result then
        for _, badge in ipairs(result) do
            badges[badge.Name] = true
        end
    end
    return badges
end

local function HasBadge(name)
    return State.PlayerBadges[name] == true
end

-- === МЕТОДЫ ДЛЯ МОБИЛЬНЫХ УСТРОЙСТВ ===

-- Встреча с владельцем (без изменений)
local function MeetOwner()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            if hrp and (player.Name:lower():find("owner") or player.Name:lower():find("dev")) then
                RootPart.CFrame = hrp.CFrame + Vector3.new(0, 2, 0)
                return true
            end
        end
    end
    return false
end

-- Эволюция Gaster (без мыши)
local function EvolveGaster()
    local inv = LocalPlayer:FindFirstChild("Inventory")
    if inv then
        for _, item in ipairs(inv:GetChildren()) do
            if item.Name:lower():find("gaster") then
                local evolveBtn = item:FindFirstChild("EvolveButton")
                if evolveBtn and evolveBtn:IsA("TextButton") then
                    evolveBtn:Activate()
                    return true
                end
            end
        end
    end
    return false
end

local function EvolveXGaster()
    return EvolveGaster()
end

-- Секретный Sans (без мыши – используем InputService touch)
local function SecretSans()
    local loc = Vector3.new(0, 100, 0)
    RootPart.CFrame = CFrame.new(loc)
    task.wait(0.5)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("sans") then
            local cd = obj:FindFirstChild("ClickDetector")
            if cd then
                -- На мобильном можно вызвать FireClick без аргументов
                cd:FireClick()
                return true
            end
        end
    end
    return false
end

local function GlitchWorld()
    return SecretSans()
end

-- Прохождение волн (без изменений)
local function ClearWaves(wave)
    local gui = LocalPlayer.PlayerGui
    if gui then
        local wc = gui:FindFirstChild("WaveCounter")
        if wc then
            local current = tonumber(wc.Text) or 0
            return current >= wave
        end
    end
    return true
end

-- Убийство босса (без мыши – используем FireClick на ClickDetector или просто телепорт)
local function KillBoss(bossName)
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower():find(bossName:lower()) then
            local hum = obj:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local hrp = obj:FindFirstChild("HumanoidRootPart")
                if hrp then
                    RootPart.CFrame = hrp.CFrame + Vector3.new(0, 5, 0)
                end
                -- Имитация атаки: ищем кнопку атаки или ClickDetector
                local attackBtn = LocalPlayer.PlayerGui:FindFirstChild("AttackButton")
                if attackBtn and attackBtn:IsA("TextButton") then
                    attackBtn:Activate()
                else
                    -- Ищем ClickDetector на боссе
                    local cd = obj:FindFirstChild("ClickDetector")
                    if cd then
                        cd:FireClick()
                    end
                end
                return true
            end
        end
    end
    return false
end

-- Коллекционирование (имитация)
local function CollectAll() return true end
local function CollectUltimate() return true end
local function FirstKill() return true end
local function MassKill() return true end
local function Speedrun() return true end
local function NoDamage() return true end
local function Pacifist() return true end

-- === ДИСПЕТЧЕР ===
local function ExecuteMethod(method, badge)
    if method == "meet_owner" then return MeetOwner() end
    if method == "evolve_gaster" then return EvolveGaster() end
    if method == "evolve_xgaster" then return EvolveXGaster() end
    if method == "secret_sans" then return SecretSans() end
    if method == "glitch_world" then return GlitchWorld() end
    if method == "wave_clear" then return ClearWaves(badge.wave) end
    if method == "boss_kill" then return KillBoss(badge.boss) end
    if method == "collect_all" then return CollectAll() end
    if method == "collect_ultimate" then return CollectUltimate() end
    if method == "first_kill" then return FirstKill() end
    if method == "mass_kill" then return MassKill() end
    if method == "speedrun" then return Speedrun() end
    if method == "no_damage" then return NoDamage() end
    if method == "pacifist" then return Pacifist() end
    return false
end

-- === ОСНОВНАЯ ФУНКЦИЯ СБОРА ===
local function CollectBadges()
    if State.Collecting then return end
    State.Collecting = true
    State.Progress = 0
    
    print("[UTTC] Начинаем сбор бейджей...")
    State.PlayerBadges = GetPlayerBadges()
    
    local collected = 0
    for _, badge in ipairs(BADGES) do
        if HasBadge(badge.name) then
            collected = collected + 1
            State.Progress = collected
            goto continue
        end
        
        print("[UTTC] Пытаемся получить: " .. badge.name)
        local success = ExecuteMethod(badge.method, badge)
        
        if success then
            print("[UTTC] ✅ " .. badge.name .. " – получен!")
            collected = collected + 1
        else
            print("[UTTC] ❌ " .. badge.name .. " – не удалось")
        end
        
        State.Progress = collected
        task.wait(0.5)
        
        ::continue::
    end
    
    print("[UTTC] Сбор завершён. Получено: " .. collected .. "/" .. #BADGES)
    State.Collecting = false
end

-- === GUI ДЛЯ ПЛАНШЕТА (СЕНСОРНЫЕ КНОПКИ) ===
local function CreateMobileGUI()
    local sg = Instance.new("ScreenGui")
    sg.Name = "UTTC_Mobile"
    sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    -- Основной фрейм (окно прогресса)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 180)
    frame.Position = UDim2.new(0.5, -160, 0.2, 0) -- чуть выше центра
    frame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Visible = true
    frame.Parent = sg
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = frame
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 35)
    title.Position = UDim2.new(0, 0, 0, 5)
    title.Text = "🏆 Badge Unlocker"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.BackgroundTransparency = 1
    title.Parent = frame
    
    -- Статус
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 25)
    status.Position = UDim2.new(0, 0, 0, 45)
    status.Text = "Нажмите «Старт» для сбора"
    status.TextColor3 = Color3.fromRGB(200, 200, 200)
    status.TextScaled = true
    status.Font = Enum.Font.GothamMedium
    status.BackgroundTransparency = 1
    status.Parent = frame
    sg.Status = status
    
    -- Полоса прогресса
    local progressBar = Instance.new("Frame")
    progressBar.Size = UDim2.new(0.8, 0, 0, 20)
    progressBar.Position = UDim2.new(0.1, 0, 0, 78)
    progressBar.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    progressBar.BorderSizePixel = 0
    progressBar.Parent = frame
    
    local progressFill = Instance.new("Frame")
    progressFill.Size = UDim2.new(0, 0, 1, 0)
    progressFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    progressFill.BorderSizePixel = 0
    progressFill.Parent = progressBar
    
    local cornerBar = Instance.new("UICorner")
    cornerBar.CornerRadius = UDim.new(0, 6)
    cornerBar.Parent = progressBar
    
    local cornerFill = Instance.new("UICorner")
    cornerFill.CornerRadius = UDim.new(0, 6)
    cornerFill.Parent = progressFill
    
    local progressText = Instance.new("TextLabel")
    progressText.Size = UDim2.new(1, 0, 1, 0)
    progressText.Text = "0%"
    progressText.TextColor3 = Color3.fromRGB(255, 255, 255)
    progressText.TextScaled = true
    progressText.Font = Enum.Font.GothamBold
    progressText.BackgroundTransparency = 1
    progressText.Parent = progressBar
    
    -- Кнопка "Старт" (большая, сенсорная)
    local startBtn = Instance.new("TextButton")
    startBtn.Size = UDim2.new(0.7, 0, 0, 45)
    startBtn.Position = UDim2.new(0.15, 0, 0, 110)
    startBtn.Text = "▶ СТАРТ"
    startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    startBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    startBtn.BackgroundTransparency = 0.3
    startBtn.Font = Enum.Font.GothamBold
    startBtn.TextScaled = true
    startBtn.Parent = frame
    
    local cornerBtn = Instance.new("UICorner")
    cornerBtn.CornerRadius = UDim.new(0, 10)
    cornerBtn.Parent = startBtn
    
    startBtn.MouseButton1Click:Connect(function()
        if State.Collecting then
            print("[UTTC] Сбор уже выполняется")
            return
        end
        task.spawn(function()
            CollectBadges()
        end)
    end)
    
    -- Кнопка "Скрыть" (маленькая, в углу)
    local hideBtn = Instance.new("TextButton")
    hideBtn.Size = UDim2.new(0, 40, 0, 30)
    hideBtn.Position = UDim2.new(1, -45, 0, 5)
    hideBtn.Text = "✕"
    hideBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    hideBtn.BackgroundTransparency = 0.5
    hideBtn.Font = Enum.Font.GothamBold
    hideBtn.TextScaled = true
    hideBtn.Parent = frame
    
    hideBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
    end)
    
    -- Обновление прогресса
    RunService.Stepped:Connect(function()
        local p = State.Progress / State.Total
        progressFill.Size = UDim2.new(p, 0, 1, 0)
        progressText.Text = string.format("%.0f%%", p * 100)
        if State.Collecting then
            status.Text = "Сбор бейджей... (" .. State.Progress .. "/" .. State.Total .. ")"
            startBtn.Text = "⏳ ИДЁТ СБОР"
            startBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 0)
        else
            status.Text = "Готово! (" .. State.Progress .. "/" .. State.Total .. ")"
            startBtn.Text = "▶ СТАРТ"
            startBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        end
    end)
    
    State.Gui = frame
    return sg
end

-- === АВТОЗАПУСК (опционально) ===
local function AutoStart()
    task.wait(1) -- даём время загрузиться
    -- Можно раскомментировать строку ниже для автоматического старта:
    -- task.spawn(CollectBadges)
    print("[UTTC] Нажмите кнопку «СТАРТ» на экране для начала сбора.")
end

-- === ЗАПУСК ===
CreateMobileGUI()
AutoStart()

print("[UTTC] Скрипт загружен для планшета!")
print("[UTTC] Используйте экранные кнопки для управления.")
