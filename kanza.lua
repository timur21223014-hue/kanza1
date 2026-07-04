-- ===================================================
--         ROBLOX ULTIMATE MENU (END TO OPEN)
--   Fly | Anti-Aim | Aimbot | Hitbox | Speed Hack
--                    by kanza
-- ===================================================

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")

-- ========== ПЕРЕМЕННЫЕ ==========
local flying = false
local flySpeed = 50
local antiAimEnabled = false
local aimbotEnabled = false
local hitboxEnabled = false
local speedHackEnabled = false
local aimFOV = 200
local hitboxSize = 3
local speedMultiplier = 2
local defaultGravity = game.Workspace.Gravity
local defaultWalkSpeed = 16
local defaultJumpPower = 50

local flyBodyVelocity = nil
local flyBodyGyro = nil
local flyConnections = {}
local antiAimConnection = nil
local aimbotInputBeganConnection = nil
local aimbotInputEndedConnection = nil
local hitboxObjects = {}
local hitboxConnections = {}
local isAiming = false
local aimbotTarget = nil

-- ========== СОЗДАНИЕ ГЛАВНОГО GUI ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UltimateMenu"
screenGui.Parent = player.PlayerGui
screenGui.ResetOnSpawn = false

-- ========== КРАСИВОЕ МЕНЮ ==========
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 480)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -240)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(0, 180, 255)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = false
mainFrame.Parent = screenGui

-- Заголовок
local titleFrame = Instance.new("Frame")
titleFrame.Size = UDim2.new(1, 0, 0, 50)
titleFrame.Position = UDim2.new(0, 0, 0, 0)
titleFrame.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
titleFrame.BorderSizePixel = 0
titleFrame.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 1, 0)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ ULTIMATE MENU"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = titleFrame

-- Надпись by kanza
local creditLabel = Instance.new("TextLabel")
creditLabel.Size = UDim2.new(1, 0, 0, 25)
creditLabel.Position = UDim2.new(0, 0, 0, 455)
creditLabel.BackgroundTransparency = 1
creditLabel.Text = "✦ by kanza ✦"
creditLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
creditLabel.TextScaled = true
creditLabel.Font = Enum.Font.GothamBold
creditLabel.Parent = mainFrame

-- ========== ФУНКЦИЯ СОЗДАНИЯ КНОПОК ==========
local function createButton(text, yPos)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.9, 0, 0, 40)
    button.Position = UDim2.new(0.05, 0, 0, yPos)
    button.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    button.BackgroundTransparency = 0.3
    button.BorderSizePixel = 1
    button.BorderColor3 = Color3.fromRGB(0, 150, 255)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(220, 220, 255)
    button.TextScaled = true
    button.Font = Enum.Font.Gotham
    button.Parent = mainFrame
    
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
    end)
    button.MouseLeave:Connect(function()
        if button.Text:find("ON") then
            button.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        else
            button.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        end
        button.TextColor3 = Color3.fromRGB(220, 220, 255)
    end)
    
    return button
end

-- ========== ФУНКЦИЯ СОЗДАНИЯ ПОЛЗУНКОВ ==========
local function createSlider(text, yPos, minVal, maxVal, defaultVal, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, 55)
    frame.Position = UDim2.new(0.05, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = mainFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 25)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text .. " " .. defaultVal
    label.TextColor3 = Color3.fromRGB(180, 180, 220)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, 0, 0, 18)
    sliderBg.Position = UDim2.new(0, 0, 0, 28)
    sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    sliderBg.BorderSizePixel = 1
    sliderBg.BorderColor3 = Color3.fromRGB(0, 150, 255)
    sliderBg.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
    fill.BorderSizePixel = 0
    fill.Parent = sliderBg
    
    local sliderButton = Instance.new("Frame")
    sliderButton.Size = UDim2.new(0, 18, 0, 18)
    sliderButton.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -9, 0, 0)
    sliderButton.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    sliderButton.BorderSizePixel = 2
    sliderButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
    sliderButton.Parent = sliderBg
    
    local dragging = false
    local value = defaultVal
    
    local function updateSlider(input)
        local relativeX = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(relativeX, 0, 1, 0)
        sliderButton.Position = UDim2.new(relativeX, -9, 0, 0)
        value = minVal + (maxVal - minVal) * relativeX
        label.Text = text .. " " .. math.floor(value)
        if callback then
            callback(math.floor(value))
        end
    end
    
    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updateSlider(input)
        end
    end)
    
    sliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    userInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    userInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(input)
        end
    end)
    
    return frame
end

-- ========== СОЗДАНИЕ КНОПОК ==========
local flyButton = createButton("🌊 FLY: OFF", 55)
local antiAimButton = createButton("🔄 ANTI-AIM: OFF", 100)
local aimbotButton = createButton("🎯 AIMBOT (ПКМ): OFF", 145)
local hitboxButton = createButton("📐 HITBOX: OFF", 190)
local speedButton = createButton("⚡ SPEED HACK: OFF", 235)

-- Ползунки
createSlider("🎯 FOV:", 285, 50, 500, 200, function(value)
    aimFOV = value
end)

createSlider("📐 HITBOX SIZE:", 340, 1, 10, 3, function(value)
    hitboxSize = value
    if hitboxEnabled then
        updateHitboxes()
    end
end)

createSlider("⚡ SPEED:", 395, 1, 10, 2, function(value)
    speedMultiplier = value
    if speedHackEnabled then
        updateSpeed()
    end
end)

-- ========== SPEED HACK ==========
local function updateSpeed()
    if not character or not humanoid then return end
    
    if speedHackEnabled then
        humanoid.WalkSpeed = defaultWalkSpeed * speedMultiplier
        humanoid.JumpPower = defaultJumpPower * speedMultiplier
    else
        humanoid.WalkSpeed = defaultWalkSpeed
        humanoid.JumpPower = defaultJumpPower
    end
end

local function toggleSpeedHack()
    speedHackEnabled = not speedHackEnabled
    
    if speedHackEnabled then
        speedButton.Text = "⚡ SPEED HACK: ON"
        speedButton.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        speedButton.TextColor3 = Color3.fromRGB(0, 255, 150)
        updateSpeed()
    else
        speedButton.Text = "⚡ SPEED HACK: OFF"
        speedButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        speedButton.TextColor3 = Color3.fromRGB(220, 220, 255)
        updateSpeed()
    end
end

-- ========== HITBOX ==========
local function createHitbox(playerObj)
    if not playerObj.Character then return end
    
    local hrp = playerObj.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    local parts = {
        hrp,
        playerObj.Character:FindFirstChild("Head"),
        playerObj.Character:FindFirstChild("Torso"),
        playerObj.Character:FindFirstChild("UpperTorso"),
        playerObj.Character:FindFirstChild("LowerTorso")
    }
    
    for _, part in ipairs(parts) do
        if part then
            local hitbox = Instance.new("Part")
            hitbox.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
            hitbox.Transparency = 1
            hitbox.CanCollide = false
            hitbox.Anchored = false
            hitbox.Name = "HitboxPart"
            hitbox.Parent = playerObj.Character
            
            local weld = Instance.new("Weld")
            weld.Part0 = part
            weld.Part1 = hitbox
            weld.C0 = CFrame.new(0, 0, 0)
            weld.Parent = hitbox
            
            local box = Instance.new("BoxHandleAdornment")
            box.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
            box.Color3 = Color3.fromRGB(160, 160, 170)
            box.Transparency = 0.5
            box.ZIndex = 0
            box.AlwaysOnTop = true
            box.Adornee = hitbox
            box.Parent = hitbox
            
            local outline = Instance.new("BoxHandleAdornment")
            outline.Size = Vector3.new(hitboxSize + 0.3, hitboxSize + 0.3, hitboxSize + 0.3)
            outline.Color3 = Color3.fromRGB(200, 200, 210)
            outline.Transparency = 0.7
            outline.ZIndex = 1
            outline.AlwaysOnTop = true
            outline.Adornee = hitbox
            outline.Parent = hitbox
            
            table.insert(hitboxObjects, hitbox)
            table.insert(hitboxObjects, box)
            table.insert(hitboxObjects, outline)
            table.insert(hitboxObjects, weld)
        end
    end
end

local function updateHitboxes()
    for _, obj in ipairs(hitboxObjects) do
        if obj and obj.Parent then
            obj:Destroy()
        end
    end
    hitboxObjects = {}
    
    for _, conn in ipairs(hitboxConnections) do
        if conn then
            conn:Disconnect()
        end
    end
    hitboxConnections = {}
    
    if not hitboxEnabled then return end
    
    for _, otherPlayer in ipairs(game.Players:GetPlayers()) do
        if otherPlayer ~= player then
            if otherPlayer.Character then
                createHitbox(otherPlayer)
            end
            
            local conn = otherPlayer.CharacterAdded:Connect(function()
                if hitboxEnabled and otherPlayer ~= player then
                    createHitbox(otherPlayer)
                end
            end)
            table.insert(hitboxConnections, conn)
        end
    end
    
    local newPlayerConn = game.Players.PlayerAdded:Connect(function(newPlayer)
        if hitboxEnabled and newPlayer ~= player then
            newPlayer.CharacterAdded:Connect(function()
                if hitboxEnabled and newPlayer ~= player then
                    createHitbox(newPlayer)
                end
            end)
        end
    end)
    table.insert(hitboxConnections, newPlayerConn)
end

local function toggleHitbox()
    hitboxEnabled = not hitboxEnabled
    
    if hitboxEnabled then
        hitboxButton.Text = "📐 HITBOX: ON"
        hitboxButton.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        hitboxButton.TextColor3 = Color3.fromRGB(0, 255, 150)
        updateHitboxes()
    else
        hitboxButton.Text = "📐 HITBOX: OFF"
        hitboxButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        hitboxButton.TextColor3 = Color3.fromRGB(220, 220, 255)
        
        for _, obj in ipairs(hitboxObjects) do
            if obj and obj.Parent then
                obj:Destroy()
            end
        end
        hitboxObjects = {}
        
        for _, conn in ipairs(hitboxConnections) do
            if conn then
                conn:Disconnect()
            end
        end
        hitboxConnections = {}
    end
end

-- ========== FLY ==========
local function toggleFly()
    flying = not flying
    
    if flying then
        flyBodyVelocity = Instance.new("BodyVelocity")
        flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
        flyBodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
        flyBodyVelocity.Parent = rootPart
        
        flyBodyGyro = Instance.new("BodyGyro")
        flyBodyGyro.CFrame = rootPart.CFrame
        flyBodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
        flyBodyGyro.Parent = rootPart
        
        game.Workspace.Gravity = 0
        
        local moveConnection = userInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or not flying then return end
            
            local vel = Vector3.new(0, 0, 0)
            if input.KeyCode == Enum.KeyCode.W then
                vel = rootPart.CFrame.LookVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.S then
                vel = -rootPart.CFrame.LookVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.A then
                vel = -rootPart.CFrame.RightVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.D then
                vel = rootPart.CFrame.RightVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.Space then
                vel = Vector3.new(0, flySpeed, 0)
            elseif input.KeyCode == Enum.KeyCode.LeftShift then
                vel = Vector3.new(0, -flySpeed, 0)
            end
            
            if flyBodyVelocity then
                flyBodyVelocity.Velocity = vel
            end
        end)
        
        local updateConnection = runService.Heartbeat:Connect(function()
            if flying and flyBodyGyro and rootPart then
                flyBodyGyro.CFrame = rootPart.CFrame
            end
        end)
        
        flyConnections = {moveConnection, updateConnection}
        flyButton.Text = "🌊 FLY: ON"
        flyButton.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        flyButton.TextColor3 = Color3.fromRGB(0, 255, 150)
    else
        game.Workspace.Gravity = defaultGravity
        
        if flyBodyVelocity then
            flyBodyVelocity:Destroy()
            flyBodyVelocity = nil
        end
        if flyBodyGyro then
            flyBodyGyro:Destroy()
            flyBodyGyro = nil
        end
        
        for _, conn in ipairs(flyConnections) do
            conn:Disconnect()
        end
        flyConnections = {}
        
        flyButton.Text = "🌊 FLY: OFF"
        flyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        flyButton.TextColor3 = Color3.fromRGB(220, 220, 255)
    end
end

-- ========== ANTI-AIM ==========
local function toggleAntiAim()
    antiAimEnabled = not antiAimEnabled
    
    if antiAimEnabled then
        antiAimConnection = runService.Heartbeat:Connect(function()
            if character and rootPart and antiAimEnabled then
                rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, math.rad(3), 0)
            end
        end)
        antiAimButton.Text = "🔄 ANTI-AIM: ON"
        antiAimButton.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        antiAimButton.TextColor3 = Color3.fromRGB(0, 255, 150)
    else
        if antiAimConnection then
            antiAimConnection:Disconnect()
            antiAimConnection = nil
        end
        antiAimButton.Text = "🔄 ANTI-AIM: OFF"
        antiAimButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        antiAimButton.TextColor3 = Color3.fromRGB(220, 220, 255)
    end
end

-- ========== ПОЛУЧЕНИЕ БЛИЖАЙШЕГО ИГРОКА ==========
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = aimFOV
    local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    
    for _, otherPlayer in ipairs(game.Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local otherRoot = otherPlayer.Character.HumanoidRootPart
            local screenPos, onScreen = camera:WorldToViewportPoint(otherRoot.Position)
            
            if onScreen then
                local mousePos = Vector2.new(screenPos.X, screenPos.Y)
                local distance = (mousePos - center).Magnitude
                
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestPlayer = otherPlayer
                end
            end
        end
    end
    
    return closestPlayer
end

-- ========== AIMBOT ==========
local function aimbotLoop()
    if not aimbotEnabled or not isAiming then return end
    
    local target = getClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild("Head") then
        local head = target.Character.Head
        local headPos = head.Position
        
        camera.CFrame = CFrame.new(camera.CFrame.Position, headPos)
        aimbotTarget = target
        
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then
            for _, obj in ipairs(tool:GetDescendants()) do
                if obj:IsA("RemoteEvent") and (obj.Name:lower():find("fire") or obj.Name:lower():find("shoot")) then
                    obj:FireServer(headPos)
                end
            end
        end
    else
        aimbotTarget = nil
    end
end

local function toggleAimbot()
    aimbotEnabled = not aimbotEnabled
    
    if aimbotEnabled then
        aimbotButton.Text = "🎯 AIMBOT (ПКМ): ON"
        aimbotButton.BackgroundColor3 = Color3.fromRGB(0, 100, 50)
        aimbotButton.TextColor3 = Color3.fromRGB(0, 255, 150)
        
        if aimbotInputBeganConnection then
            aimbotInputBeganConnection:Disconnect()
            aimbotInputBeganConnection = nil
        end
        if aimbotInputEndedConnection then
            aimbotInputEndedConnection:Disconnect()
            aimbotInputEndedConnection = nil
        end
        
        aimbotInputBeganConnection = userInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or not aimbotEnabled then return end
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                isAiming = true
            end
        end)
        
        aimbotInputEndedConnection = userInputService.InputEnded:Connect(function(input, gameProcessed)
            if gameProcessed or not aimbotEnabled then return end
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                isAiming = false
                aimbotTarget = nil
            end
        end)
        
        runService.Heartbeat:Connect(function()
            if aimbotEnabled and isAiming then
                aimbotLoop()
            end
        end)
        
    else
        aimbotButton.Text = "🎯 AIMBOT (ПКМ): OFF"
        aimbotButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        aimbotButton.TextColor3 = Color3.fromRGB(220, 220, 255)
        
        if aimbotInputBeganConnection then
            aimbotInputBeganConnection:Disconnect()
            aimbotInputBeganConnection = nil
        end
        if aimbotInputEndedConnection then
            aimbotInputEndedConnection:Disconnect()
            aimbotInputEndedConnection = nil
        end
        
        isAiming = false
        aimbotTarget = nil
    end
end

-- ========== НАЗНАЧАЕМ ОБРАБОТЧИКИ ==========
flyButton.MouseButton1Click:Connect(toggleFly)
antiAimButton.MouseButton1Click:Connect(toggleAntiAim)
aimbotButton.MouseButton1Click:Connect(toggleAimbot)
hitboxButton.MouseButton1Click:Connect(toggleHitbox)
speedButton.MouseButton1Click:Connect(toggleSpeedHack)

-- ========== ОТКРЫТИЕ МЕНЮ ПО END ==========
userInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.End then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- ========== ВОССТАНОВЛЕНИЕ ПРИ СМЕНЕ ПЕРСОНАЖА ==========
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    if flying then
        flying = false
        toggleFly()
    end
    if antiAimEnabled then
        antiAimEnabled = false
        toggleAntiAim()
    end
    if aimbotEnabled then
        aimbotEnabled = false
        toggleAimbot()
    end
    if hitboxEnabled then
        hitboxEnabled = false
        toggleHitbox()
    end
    if speedHackEnabled then
        speedHackEnabled = false
        toggleSpeedHack()
    end
end)

print("✅ Меню загружено! Нажмите END для открытия.")
print("📌 Функции: Fly | Anti-Aim | Aimbot | Hitbox | Speed Hack")
print("by kanza")
