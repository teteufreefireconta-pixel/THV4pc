-- [[ TH SYSTEM V4 - COMPLETO & OTIMIZADO ]] --
local Player = game:GetService("Players").LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")

-- CONFIGURAÇÃO FIREBASE
local FB_URL = "https://th-system-database-default-rtdb.firebaseio.com/Whitelist/"
local Settings = {Aimbot = false, ESP = false, AutoFish = false, AntiLag = false}

-- [ FUNÇÃO ANIMAR ]
local function Animate(obj, goal, duration)
    local info = TweenInfo.new(duration or 0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tween = TS:Create(obj, info, goal)
    tween:Play()
    return tween
end

-- [ ANTI-LAG ]
local function AtivarAntiLag()
    for _, v in pairs(game:GetDescendants()) do
        if v:IsA("Part") or v:IsA("MeshPart") then
            v.Material = Enum.Material.SmoothPlastic
            v.CastShadow = false
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("ParticleEmitter") or v:IsA("Explosion") then
            v.Enabled = false
        end
    end
end

-- [ CONTADOR DE FPS ]
local function ShowFPS(parent)
    local fpsLabel = Instance.new("TextLabel", parent)
    fpsLabel.Size = UDim2.new(0, 100, 0, 30); fpsLabel.Position = UDim2.new(1, -110, 0, 10)
    fpsLabel.BackgroundTransparency = 1; fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
    fpsLabel.Font = "GothamBold"; fpsLabel.TextSize = 16; fpsLabel.TextXAlignment = "Right"
    local lastUpdate = 0
    RS.RenderStepped:Connect(function(dt)
        lastUpdate = lastUpdate + dt
        if lastUpdate >= 0.5 then
            fpsLabel.Text = "FPS: " .. math.floor(1/dt)
            lastUpdate = 0
        end
    end)
end

-- [ LÓGICA ESP NOME + DISTÂNCIA ]
local function ApplyESP(char)
    if not char or char == Player.Character then return end
    local head = char:WaitForChild("Head", 5)
    if not head then return end
    local bgui = Instance.new("BillboardGui", PlayerGui)
    bgui.Name = "TH_ESP_" .. char.Name; bgui.Adornee = head; bgui.Size = UDim2.new(0, 100, 0, 50); bgui.AlwaysOnTop = true; bgui.StudsOffset = Vector3.new(0, 3, 0)
    local tl = Instance.new("TextLabel", bgui)
    tl.BackgroundTransparency = 1; tl.Size = UDim2.new(1, 0, 1, 0); tl.TextColor3 = Color3.fromRGB(255, 0, 150); tl.Font = "GothamBold"; tl.TextSize = 12
    RS.RenderStepped:Connect(function()
        if Settings.ESP and char:FindFirstChild("Head") and Player.Character:FindFirstChild("HumanoidRootPart") then
            bgui.Enabled = true
            local dist = math.floor((Player.Character.HumanoidRootPart.Position - char.Head.Position).Magnitude)
            tl.Text = char.Name .. "\n[" .. dist .. "m]"
        else bgui.Enabled = false end
    end)
end

-- [ AIMBOT NO GATILHO (MOUSE 1) ]
RS.RenderStepped:Connect(function()
    if Settings.Aimbot and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local target = nil; local lastDist = 250
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= Player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - UIS:GetMouseLocation()).Magnitude
                    if dist < lastDist then target = p.Character.Head; lastDist = dist end
                end
            end
        end
        if target then Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), 0.12) end
    end
end)

-- [ AUTO PESCA (E) ]
task.spawn(function()
    while task.wait(0.2) do
        if Settings.AutoFish then
            pcall(function()
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("ProximityPrompt") and v.Enabled then
                        fireproximityprompt(v)
                    end
                end
            end)
        end
    end
end)

-- [ MENU PRINCIPAL ]
local function AbrirMenu()
    local HUD = Instance.new("ScreenGui", PlayerGui); HUD.Name = "TH_V4_FINAL"; HUD.ResetOnSpawn = false
    ShowFPS(HUD)

    local Main = Instance.new("Frame", HUD)
    Main.Size = UDim2.new(0, 220, 0, 300); Main.Position = UDim2.new(0.5, -110, 0.5, -150); Main.BackgroundColor3 = Color3.fromRGB(12, 12, 15); Instance.new("UICorner", Main); Instance.new("UIStroke", Main).Color = Color3.fromRGB(255, 0, 150)
    
    local Floating = Instance.new("TextButton", HUD)
    Floating.Size = UDim2.new(0, 100, 0, 35); Floating.Position = UDim2.new(0.02, 0, 0.4, 0); Floating.Visible = false; Floating.Text = "ABRIR TH"; Floating.BackgroundColor3 = Color3.fromRGB(15, 15, 15); Floating.TextColor3 = Color3.fromRGB(255, 0, 150); Instance.new("UICorner", Floating); Instance.new("UIStroke", Floating).Color = Color3.fromRGB(255, 0, 150)

    local Content = Instance.new("Frame", Main); Content.Size = UDim2.new(1, -20, 1, -60); Content.Position = UDim2.new(0, 10, 0, 50); Content.BackgroundTransparency = 1; Instance.new("UIListLayout", Content).Padding = UDim.new(0, 8)

    local function AddBtn(name, key, callback)
        local btn = Instance.new("TextButton", Content); btn.Size = UDim2.new(1, 0, 0, 35); btn.BackgroundColor3 = Color3.fromRGB(20, 20, 25); btn.Text = name; btn.TextColor3 = Color3.fromRGB(200, 200, 200); btn.Font = "GothamBold"; Instance.new("UICorner", btn)
        btn.MouseButton1Click:Connect(function()
            Settings[key] = not Settings[key]
            btn.TextColor3 = Settings[key] and Color3.fromRGB(255, 0, 150) or Color3.fromRGB(200, 200, 200)
            if callback then callback() end
        end)
    end

    AddBtn("AUTO PESCA (E)", "AutoFish")
    AddBtn("AIMBOT (MOUSE 1)", "Aimbot")
    AddBtn("ESP NOME/DIST", "ESP")
    AddBtn("ANTI-LAG (ON)", "AntiLag", AtivarAntiLag)

    local X = Instance.new("TextButton", Main); X.Size = UDim2.new(0, 25, 0, 25); X.Position = UDim2.new(1, -30, 0, 5); X.Text = "X"; X.BackgroundColor3 = Color3.fromRGB(200, 0, 50); Instance.new("UICorner", X); X.MouseButton1Click:Connect(function() HUD:Destroy() end)
    local Min = Instance.new("TextButton", Main); Min.Size = UDim2.new(0, 25, 0, 25); Min.Position = UDim2.new(1, -60, 0, 5); Min.Text = "-"; Min.BackgroundColor3 = Color3.fromRGB(40, 40, 45); Instance.new("UICorner", Min)

    Min.MouseButton1Click:Connect(function() Main.Visible = false; Floating.Visible = true end)
    Floating.MouseButton1Click:Connect(function() Floating.Visible = false; Main.Visible = true end)
    
    for _, p in pairs(game.Players:GetPlayers()) do if p.Character then ApplyESP(p.Character) end end
    game.Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(ApplyESP) end)
end

-- [ LOADER FIREBASE ]
local function IniciarLoader()
    local LGui = Instance.new("ScreenGui", PlayerGui); local LFrame = Instance.new("Frame", LGui)
    LFrame.Size = UDim2.new(0, 280, 0, 120); LFrame.Position = UDim2.new(0.5, -140, 0.5, -60); LFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12); Instance.new("UICorner", LFrame); Instance.new("UIStroke", LFrame).Color = Color3.fromRGB(255, 0, 150)
    local LText = Instance.new("TextLabel", LFrame); LText.Size = UDim2.new(1, 0, 1, 0); LText.Text = "TH SYSTEM: VERIFICANDO..."; LText.TextColor3 = Color3.fromRGB(255, 0, 150); LText.Font = "GothamBold"; LText.BackgroundTransparency = 1
    
    local success, result = pcall(function() return game:HttpGet(FB_URL .. Player.Name .. ".json") end)
    task.wait(1.5)

    if success and result ~= "null" then
        LGui:Destroy(); AbrirMenu()
    else
        LText.Text = "SEM ACESSO!"; task.wait(2); Player:Kick("TH SYSTEM: Whitelist Error.")
    end
end

IniciarLoader()
