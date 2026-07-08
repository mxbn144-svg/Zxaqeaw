-- Dead Rails: Бессмертие + Проход сквозь стены + Зомби-враги
-- ТЕЛЕФОН ВЕРСИЯ | Все на русском

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- СОЗДАНИЕ ОКНА С КАСТОМНЫМИ ЦВЕТАМИ (сине-зелёный)
local Window = Rayfield:CreateWindow({
    Name = "DEAD RAILS ☠️",
    LoadingTitle = "ЗАГРУЗКА...",
    LoadingSubtitle = "by RailScript",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "DeadRailsHub",
        FileName = "Config"
    },
    Theme = {
        Background = Color3.fromRGB(20, 30, 40),
        Header = Color3.fromRGB(0, 180, 200),
        Text = Color3.fromRGB(200, 255, 255),
        Element = Color3.fromRGB(0, 150, 170)
    }
})

-- СОЗДАНИЕ ВКЛАДОК
local MainTab = Window:CreateTab("ГЛАВНОЕ", nil)
local PlayerTab = Window:CreateTab("ИГРОК", nil)
local ZombieTab = Window:CreateTab("ЗОМБИ", nil)
local ItemsTab = Window:CreateTab("ПРЕДМЕТЫ", nil)
local VisualTab = Window:CreateTab("ВИЗУАЛ", nil)
local AITab = Window:CreateTab("БОТ", nil)

-- ═══════════════════════════════════
-- ГЛОБАЛЬНЫЕ ПЕРЕМЕННЫЕ
-- ═══════════════════════════════════
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")
local noclipEnabled = false
local speedValue = 16
local jumpPower = 50
local espEnabled = false
local espObjects = {}
local godMode = false
local zombieControlEnabled = false
local zombieSpeed = 16
local zombieJump = 50
local espConnections = {}
local noclipConnection = nil
local repelEnabled = false
local repelRadius = 30
local repelForce = 50
local botEnabled = false
local botConnection = nil
local aimbotEnabled = false
local aimbotConnection = nil

-- ═══════════════════════════════════
-- ФУНКЦИЯ ОБНОВЛЕНИЯ СКОРОСТИ/ПРЫЖКА
-- ═══════════════════════════════════
local function UpdatePlayerStats()
    if humanoid then
        humanoid.WalkSpeed = speedValue
        humanoid.JumpPower = jumpPower
    end
end

-- ═══════════════════════════════════
-- БЕССМЕРТИЕ
-- ═══════════════════════════════════
game:GetService("RunService").Stepped:Connect(function()
    if godMode and humanoid then
        humanoid.Health = humanoid.MaxHealth
        humanoid.BreakJointsOnDeath = false
    end
    if humanoid then
        if humanoid.WalkSpeed ~= speedValue then
            humanoid.WalkSpeed = speedValue
        end
        if humanoid.JumpPower ~= jumpPower then
            humanoid.JumpPower = jumpPower
        end
    end
end)

-- ═══════════════════════════════════
-- NOCLIP
-- ═══════════════════════════════════
function ToggleNoclip(state)
    noclipEnabled = state
    if noclipConnection then 
        noclipConnection:Disconnect() 
        noclipConnection = nil
    end
    if state then
        noclipConnection = game:GetService("RunService").Stepped:Connect(function()
            if char and char.PrimaryPart then
                char.PrimaryPart.CanCollide = false
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end
        end)
    else
        if char and char.PrimaryPart then
            char.PrimaryPart.CanCollide = true
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = true
                end
            end
        end
    end
end

-- ═══════════════════════════════════
-- ПОЛУЧЕНИЕ ВСЕХ ЗОМБИ
-- ═══════════════════════════════════
function GetAllZombies()
    local zombies = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            local name = v.Name:lower()
            if name:find("zombie") or name:find("zomb") or name:find("мертвец") or name:find("walking") or name:find("undead") then
                table.insert(zombies, v)
            end
        end
    end
    return zombies
end

-- ═══════════════════════════════════
-- ПОЛУЧЕНИЕ ВСЕХ ПРЕДМЕТОВ
-- ═══════════════════════════════════
function GetAllItems()
    local items = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v:FindFirstChild("TouchInterest") then
            local name = v.Name:lower()
            if name:find("item") or name:find("предмет") or name:find("pickup") or name:find("бонус") or name:find("box") or name:find("ящик") or name:find("сундук") then
                table.insert(items, v)
            end
        end
        if v:IsA("Model") then
            local name = v.Name:lower()
            if name:find("item") or name:find("предмет") or name:find("pickup") or name:find("бонус") or name:find("box") or name:find("ящик") or name:find("сундук") then
                local primary = v:FindFirstChild("PrimaryPart") or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Torso")
                if primary then
                    table.insert(items, primary)
                end
            end
        end
    end
    return items
end

-- ═══════════════════════════════════
-- ТЕЛЕПОРТАЦИЯ К ПРЕДМЕТУ
-- ═══════════════════════════════════
function TeleportToItem(item)
    if not char or not char.PrimaryPart then return end
    if not item then return end
    local pos = item.Position
    char.PrimaryPart.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    print("✅ Телепортирован к предмету: " .. item.Name)
end

-- ═══════════════════════════════════
-- ОТПУГИВАНИЕ ЗОМБИ
-- ═══════════════════════════════════
local repelConnection = nil

function ToggleRepel(state)
    repelEnabled = state
    if repelConnection then
        repelConnection:Disconnect()
        repelConnection = nil
    end
    
    if state then
        repelConnection = game:GetService("RunService").Stepped:Connect(function()
            if not char or not char.PrimaryPart then return end
            
            local playerPos = char.PrimaryPart.Position
            
            for _, z in pairs(GetAllZombies()) do
                local humanoid = z:FindFirstChild("Humanoid")
                local root = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
                
                if humanoid and root and humanoid.Health > 0 then
                    local distance = (root.Position - playerPos).Magnitude
                    
                    if distance < repelRadius then
                        local direction = (root.Position - playerPos).Unit
                        local force = direction * repelForce * (1 - distance / repelRadius)
                        
                        root.Velocity = root.Velocity + force
                        
                        local lookDirection = (root.Position - playerPos).Unit
                        root.CFrame = CFrame.new(root.Position, root.Position + lookDirection * 10)
                        
                        humanoid.WalkSpeed = math.min(zombieSpeed * 1.5, 60)
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                    else
                        if zombieControlEnabled then
                            humanoid.WalkSpeed = zombieSpeed
                        end
                    end
                end
            end
        end)
    end
end

-- ═══════════════════════════════════
-- УПРАВЛЕНИЕ ЗОМБИ
-- ═══════════════════════════════════
game:GetService("RunService").Stepped:Connect(function()
    if not zombieControlEnabled then return end
    for _, z in pairs(GetAllZombies()) do
        local h = z:FindFirstChild("Humanoid")
        if h and h.Health > 0 then
            h.WalkSpeed = zombieSpeed
            h.JumpPower = zombieJump
            h:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end)

-- ═══════════════════════════════════
-- AIMBOT (НАВОДКА НА ЗОМБИ)
-- ═══════════════════════════════════
function ToggleAimbot(state)
    aimbotEnabled = state
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
    if state then
        print("✅ Аимбот включен!")
        aimbotConnection = game:GetService("RunService").RenderStepped:Connect(function()
            if not char or not char.PrimaryPart then return end
            
            local nearest = nil
            local nearestDist = math.huge
            local playerPos = char.PrimaryPart.Position
            
            for _, z in pairs(GetAllZombies()) do
                local h = z:FindFirstChild("Humanoid")
                local head = z:FindFirstChild("Head")
                if h and head and h.Health > 0 then
                    local dist = (head.Position - playerPos).Magnitude
                    if dist < nearestDist and dist < 100 then
                        nearestDist = dist
                        nearest = head
                    end
                end
            end
            
            if nearest then
                local camera = workspace.CurrentCamera
                local direction = (nearest.Position - camera.CFrame.Position).Unit
                camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction * 10)
            end
        end)
    else
        print("❌ Аимбот выключен")
    end
end

-- ═══════════════════════════════════
-- БОТ-ИГРОК (ИГРАЕТ ЗА ВАС КАК ЧИТЕР)
-- ═══════════════════════════════════
function ToggleBot(state)
    botEnabled = state
    if botConnection then
        botConnection:Disconnect()
        botConnection = nil
    end
    
    if state then
        print("✅ Бот-читер активирован!")
        print("✅ Бот будет: атаковать зомби, уклоняться, собирать предметы")
        
        botConnection = game:GetService("RunService").Stepped:Connect(function()
            if not char or not char.PrimaryPart then return end
            
            local playerPos = char.PrimaryPart.Position
            local nearestZombie = nil
            local nearestDist = math.huge
            
            -- Поиск ближайшего зомби
            for _, z in pairs(GetAllZombies()) do
                local h = z:FindFirstChild("Humanoid")
                local root = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
                if h and root and h.Health > 0 then
                    local dist = (root.Position - playerPos).Magnitude
                    if dist < nearestDist and dist < 60 then
                        nearestDist = dist
                        nearestZombie = z
                    end
                end
            end
            
            if nearestZombie then
                local root = nearestZombie:FindFirstChild("HumanoidRootPart") or nearestZombie:FindFirstChild("Torso")
                if root then
                    local direction = (root.Position - playerPos).Unit
                    local perpendicular = Vector3.new(-direction.Z, 0, direction.X).Unit
                    
                    -- Умная тактика боя
                    if nearestDist < 8 then
                        -- Отскок назад и атака
                        char.PrimaryPart.Velocity = -direction * 40 + perpendicular * 15
                        char.PrimaryPart.CFrame = CFrame.new(char.PrimaryPart.Position, root.Position)
                        
                        -- Авто-атака
                        local tool = char:FindFirstChildWhichIsA("Tool")
                        if tool then
                            tool:Activate()
                        end
                        
                        -- Прыжок для уклонения
                        humanoid.Jump = true
                        
                    elseif nearestDist < 20 then
                        -- Круговое движение вокруг зомби
                        local angle = tick() * 2 % 6.28
                        local circlePos = root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 10
                        char.PrimaryPart.CFrame = CFrame.new(circlePos, root.Position)
                        char.PrimaryPart.Velocity = Vector3.new(math.cos(angle + 0.2), 0, math.sin(angle + 0.2)) * 25
                        
                        -- Стрельба на ходу
                        local tool = char:FindFirstChildWhichIsA("Tool")
                        if tool then
                            tool:Activate()
                        end
                        
                    else
                        -- Бег к зомби
                        char.PrimaryPart.CFrame = CFrame.new(char.PrimaryPart.Position, root.Position)
                        char.PrimaryPart.Velocity = direction * 35
                    end
                end
            else
                -- Если зомби нет, собираем предметы
                local items = GetAllItems()
                if #items > 0 then
                    local nearestItem = nil
                    local nearestItemDist = math.huge
                    for _, item in pairs(items) do
                        local dist = (item.Position - playerPos).Magnitude
                        if dist < nearestItemDist and dist < 50 then
                            nearestItemDist = dist
                            nearestItem = item
                        end
                    end
                    if nearestItem then
                        char.PrimaryPart.CFrame = CFrame.new(char.PrimaryPart.Position, nearestItem.Position)
                        char.PrimaryPart.Velocity = (nearestItem.Position - playerPos).Unit * 30
                    end
                else
                    -- Случайное движение если ничего нет
                    local randomDir = Vector3.new(math.random(-1, 1), 0, math.random(-1, 1)).Unit
                    char.PrimaryPart.Velocity = randomDir * 15
                end
            end
        end)
    else
        print("❌ Бот выключен")
        if botConnection then
            botConnection:Disconnect()
            botConnection = nil
        end
    end
end

-- ═══════════════════════════════════
-- ESP
-- ═══════════════════════════════════
function ClearESP()
    for _, obj in pairs(espObjects) do
        pcall(function() obj:Remove() end)
    end
    espObjects = {}
    for _, conn in pairs(espConnections) do
        pcall(function() conn:Disconnect() end)
    end
    espConnections = {}
end

function ToggleESP(state)
    ClearESP()
    espEnabled = state
    
    if not state then return end
    
    local function UpdateESP()
        if not espEnabled then return end
        ClearESP()
        
        for _, z in pairs(GetAllZombies()) do
            local head = z:FindFirstChild("Head")
            if head then
                local line = Drawing.new("Line")
                line.From = Vector2.new(
                    game:GetService("ViewportSize").X / 2,
                    game:GetService("ViewportSize").Y / 2
                )
                line.To = Vector2.new(
                    game:GetService("ViewportSize").X / 2,
                    game:GetService("ViewportSize").Y / 2
                )
                line.Color = Color3.fromRGB(255, 0, 0)
                line.Thickness = 2
                line.Transparency = 0.7
                table.insert(espObjects, line)
                
                local conn
                conn = game:GetService("RunService").RenderStepped:Connect(function()
                    if not espEnabled or not head or not head.Position then
                        if conn then conn:Disconnect() end
                        return
                    end
                    local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        line.To = Vector2.new(pos.X, pos.Y)
                    end
                end)
                table.insert(espConnections, conn)
            end
        end
    end
    
    UpdateESP()
    
    local conn = game:GetService("RunService").Stepped:Connect(function()
        if espEnabled then
            UpdateESP()
        end
    end)
    table.insert(espConnections, conn)
end

-- ═══════════════════════════════════
-- МЕНЮ - ГЛАВНОЕ
-- ═══════════════════════════════════
MainTab:CreateToggle({
    Name = "🛡️ БЕССМЕРТИЕ",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(v)
        godMode = v
        if v and humanoid then
            humanoid.Health = humanoid.MaxHealth
            humanoid.BreakJointsOnDeath = false
        end
    end
})

MainTab:CreateToggle({
    Name = "🌀 ПРОХОД СКВОЗЬ СТЕНЫ",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(v)
        ToggleNoclip(v)
    end
})

-- ═══════════════════════════════════
-- МЕНЮ - ИГРОК
-- ═══════════════════════════════════
PlayerTab:CreateSlider({
    Name = "💨 СКОРОСТЬ ИГРОКА",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = 16,
    Flag = "Speed",
    Callback = function(v)
        speedValue = v
        UpdatePlayerStats()
    end
})

PlayerTab:CreateSlider({
    Name = "🦘 ПРЫЖОК ИГРОКА",
    Range = {0, 200},
    Increment = 1,
    CurrentValue = 50,
    Flag = "Jump",
    Callback = function(v)
        jumpPower = v
        UpdatePlayerStats()
    end
})

PlayerTab:CreateButton({
    Name = "🔄 ОБНОВИТЬ СТАТЫ",
    Callback = function()
        UpdatePlayerStats()
        print("✅ Статы обновлены")
    end
})

-- ═══════════════════════════════════
-- МЕНЮ - ЗОМБИ
-- ═══════════════════════════════════
ZombieTab:CreateToggle({
    Name = "🧟 УПРАВЛЯТЬ ЗОМБИ",
    CurrentValue = false,
    Flag = "ZombieControl",
    Callback = function(v)
        zombieControlEnabled = v
    end
})

ZombieTab:CreateSlider({
    Name = "🏃 СКОРОСТЬ ЗОМБИ",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = 16,
    Flag = "ZombieSpeed",
    Callback = function(v)
        zombieSpeed = v
    end
})

ZombieTab:CreateSlider({
    Name = "🦘 ПРЫЖОК ЗОМБИ",
    Range = {0, 200},
    Increment = 1,
    CurrentValue = 50,
    Flag = "ZombieJump",
    Callback = function(v)
        zombieJump = v
    end
})

ZombieTab:CreateButton({
    Name = "💀 УБИТЬ ВСЕХ ЗОМБИ",
    Callback = function()
        for _, z in pairs(GetAllZombies()) do
            local h = z:FindFirstChild("Humanoid")
            if h and h.Health > 0 then
                h.Health = 0
            end
        end
        print("✅ Все зомби убиты")
    end
})

ZombieTab:CreateToggle({
    Name = "👻 ОТПУГИВАТЬ ЗОМБИ",
    CurrentValue = false,
    Flag = "Repel",
    Callback = function(v)
        ToggleRepel(v)
        if v then
            print("✅ Зомби убегают от вас!")
        else
            print("❌ Отпугивание выключено")
        end
    end
})

ZombieTab:CreateSlider({
    Name = "📏 РАДИУС ОТПУГИВАНИЯ",
    Range = {5, 100},
    Increment = 1,
    CurrentValue = 30,
    Flag = "RepelRadius",
    Callback = function(v)
        repelRadius = v
    end
})

ZombieTab:CreateSlider({
    Name = "💥 СИЛА ОТПУГИВАНИЯ",
    Range = {10, 200},
    Increment = 1,
    CurrentValue = 50,
    Flag = "RepelForce",
    Callback = function(v)
        repelForce = v
    end
})

ZombieTab:CreateButton({
    Name = "🔥 СУПЕР-ОТПУГИВАНИЕ",
    Callback = function()
        if not char or not char.PrimaryPart then return end
        
        local playerPos = char.PrimaryPart.Position
        local count = 0
        
        for _, z in pairs(GetAllZombies()) do
            local h = z:FindFirstChild("Humanoid")
            local root = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
            
            if h and root and h.Health > 0 then
                local direction = (root.Position - playerPos).Unit
                root.Velocity = direction * 150
                h.WalkSpeed = 80
                count = count + 1
            end
        end
        
        print("✅ Отпугнуто зомби: " .. count)
    end
})

-- ═══════════════════════════════
