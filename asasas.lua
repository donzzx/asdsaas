local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- Настройки
getgenv().Config = {
    SilentAim = false,
    AimBots = false,
    Fov = 150,
    MaxDistance = 500,
    WallCheck = false,
    EspPlayers = false,
    EspBots = false
}

local Window = Rayfield:CreateWindow({
    Name = "Project Delta | ESP & Aim",
    LoadingTitle = "Загрузка интерфейса...",
    LoadingStatus = "By Gemini",
    ConfigurationSaving = { Enabled = false }
})

-- ВКЛАДКА АИМА
local AimTab = Window:CreateTab("Silent Aim", 4483362458)

AimTab:CreateToggle({
    Name = "Аим на Игроков",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.SilentAim = v end,
})

AimTab:CreateToggle({
    Name = "Аим на Ботов (NPC)",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.AimBots = v end,
})

AimTab:CreateSlider({
    Name = "FOV Radius",
    Range = {10, 800},
    Increment = 10,
    Suffix = "px",
    CurrentValue = 150,
    Callback = function(v) getgenv().Config.Fov = v end,
})

-- ВКЛАДКА ВИЗУАЛОВ
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

VisualsTab:CreateToggle({
    Name = "ESP Игроки (Ники + Дист)",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspPlayers = v end,
})

VisualsTab:CreateToggle({
    Name = "ESP Боты (Ники + Дист)",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspBots = v end,
})

---------------------------------------------------------
-- ЛОГИКА ESP (Ники и Дистанция)
---------------------------------------------------------

local Player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera

task.spawn(function()
    while task.wait(0.3) do
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
                local isPlayer = game.Players:GetPlayerFromCharacter(v)
                local isBot = not isPlayer and v ~= Player.Character
                
                local shouldShow = (isPlayer and isPlayer ~= Player and getgenv().Config.EspPlayers) or (isBot and getgenv().Config.EspBots)
                
                if shouldShow and v.Humanoid.Health > 0 then
                    local hrp = v.HumanoidRootPart
                    -- Создаем или находим GUI
                    local folder = hrp:FindFirstChild("GeminiFolder") or Instance.new("Folder", hrp)
                    folder.Name = "GeminiFolder"
                    
                    local gui = folder:FindFirstChild("EspGui") or Instance.new("BillboardGui", folder)
                    gui.Name = "EspGui"
                    gui.AlwaysOnTop = true
                    gui.Size = UDim2.new(0, 200, 0, 50)
                    gui.ExtentsOffset = Vector3.new(0, 3, 0) -- Надпись над головой
                    gui.Adornee = v
                    
                    local label = gui:FindFirstChild("NameTag") or Instance.new("TextLabel", gui)
                    label.Name = "NameTag"
                    label.BackgroundTransparency = 1
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.Font = Enum.Font.SourceSansBold
                    label.TextSize = 14
                    label.OutlineTransparency = 0 -- Обводка букв, чтобы лучше видеть
                    
                    -- Цвет: Красный для игроков, Зеленый для ботов
                    label.TextColor3 = isPlayer and Color3.new(1, 0.2, 0.2) or Color3.new(0.2, 1, 0.2)
                    
                    -- Обновление текста (Ник + Дистанция)
                    local dist = math.floor((Player.Character.HumanoidRootPart.Position - hrp.Position).Magnitude)
                    label.Text = v.Name .. " [" .. dist .. "m]"
                else
                    -- Удаляем ESP, если выключено или цель мертва
                    if v:FindFirstChild("HumanoidRootPart") and v.HumanoidRootPart:FindFirstChild("GeminiFolder") then
                        v.HumanoidRootPart.GeminiFolder:Destroy()
                    end
                end
            end
        end
    end
end)

---------------------------------------------------------
-- ЛОГИКА АИМА (Silent Aim)
---------------------------------------------------------

local Mouse = Player:GetMouse()

local function GetTarget()
    local target = nil
    local shortestDist = getgenv().Config.Fov
    
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
            if v.Humanoid.Health > 0 then
                local isPlayer = game.Players:GetPlayerFromCharacter(v)
                local isBot = not isPlayer and v ~= Player.Character
                
                if (isPlayer and isPlayer ~= Player and getgenv().Config.SilentAim) or (isBot and getgenv().Config.AimBots) then
                    local hrp = v.HumanoidRootPart
                    local worldDist = (Player.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                    
                    if worldDist <= getgenv().Config.MaxDistance then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                        if onScreen then
                            local mouseDist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(screenPos.X, screenPos.Y)).Magnitude
                            if mouseDist < shortestDist then
                                target = hrp
                                shortestDist = mouseDist
                            end
                        end
                    end
                end
            end
        end
    end
    return target
end

local oldIndex; oldIndex = hookmetamethod(game, "__index", function(self, key)
    if self == Mouse and key == "Hit" and (getgenv().Config.SilentAim or getgenv().Config.AimBots) then
        local t = GetTarget()
        if t then return t.CFrame end
    end
    return oldIndex(self, key)
end)

Rayfield:Notify({
    Title = "ESP & AIM LOADED",
    Content = "Удачной охоты!",
    Duration = 5
})
