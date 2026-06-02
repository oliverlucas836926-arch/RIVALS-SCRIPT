Made By Vrex488
text

```
================================================================================
  PALOESC (PALO) - CODE SPECIALIST
================================================================================
```

```lua
loadstring([[
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RivalsFarmGUI"
screenGui.Parent = game:GetService("CoreGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 520)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -260)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -35, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Rivals Key Farm + Auto Quest"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 35, 1, 0)
closeBtn.Position = UDim2.new(1, -35, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 5)
closeCorner.Parent = closeBtn

local container = Instance.new("ScrollingFrame")
container.Size = UDim2.new(1, -20, 1, -55)
container.Position = UDim2.new(0, 10, 0, 45)
container.BackgroundTransparency = 1
container.CanvasSize = UDim2.new(0, 0, 0, 520)
container.ScrollBarThickness = 6
container.Parent = mainFrame

local settings = {
    enabled = true,
    autoQueue = true,
    teleportKill = true,
    killDelay = 0.25,
    collectKey = true,
    antiAFK = true,
    autoRejoin = true,
    autoQuest = true,
}

local function getEnemies()
    local enemies = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
            if v ~= LocalPlayer.Character and v.Name ~= LocalPlayer.Name then
                local humanoid = v:FindFirstChild("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    table.insert(enemies, v)
                end
            end
        end
    end
    return enemies
end

local function teleportTo(targetPart)
    if not LocalPlayer.Character then return end
    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and targetPart then
        hrp.CFrame = CFrame.new(targetPart.Position + Vector3.new(0, 2, 0))
    end
end

local function killEnemy(enemy)
    if not enemy or not enemy:FindFirstChild("HumanoidRootPart") then return end
    teleportTo(enemy.HumanoidRootPart)
    wait(settings.killDelay)
    local humanoid = enemy:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = 0
        local attackRemote = ReplicatedStorage:FindFirstChild("Attack")
        if attackRemote then attackRemote:FireServer(enemy) end
    end
end

local function collectKeys()
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("key") or v.Name:lower():find("drop") or v.Name:lower():find("coin")) then
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(v.Position)
                wait(0.1)
                local collectRemote = ReplicatedStorage:FindFirstChild("CollectItem")
                if collectRemote then collectRemote:FireServer(v) end
            end
        end
    end
end

local function joinMatch()
    local queueRemote = ReplicatedStorage:FindFirstChild("Queue") or ReplicatedStorage:FindFirstChild("JoinGame") or ReplicatedStorage:FindFirstChild("StartMatch")
    if queueRemote then
        queueRemote:FireServer()
    else
        local mainMenu = LocalPlayer.PlayerGui:FindFirstChild("MainMenu")
        if mainMenu then
            local playBtn = mainMenu:FindFirstChild("PlayButton")
            if playBtn then playBtn:FireClick() end
        end
    end
    wait(2)
end

local function checkQuest()
    if not settings.autoQuest then return end
    local questsFolder = LocalPlayer:FindFirstChild("Quests") or ReplicatedStorage:FindFirstChild("Quests")
    if questsFolder then
        for _, quest in pairs(questsFolder:GetChildren()) do
            local claimRemote = ReplicatedStorage:FindFirstChild("ClaimQuestReward")
            if claimRemote then claimRemote:FireServer(quest.Name) end
            local acceptRemote = ReplicatedStorage:FindFirstChild("AcceptQuest")
            if acceptRemote then acceptRemote:FireServer(quest.Name) end
        end
    end
    local dailyQuests = LocalPlayer.PlayerGui:FindFirstChild("QuestUI")
    if dailyQuests then
        local completeBtn = dailyQuests:FindFirstChild("ClaimButton")
        if completeBtn and completeBtn.Visible then completeBtn:FireClick() end
    end
    local objectives = LocalPlayer:FindFirstChild("Objectives") or workspace:FindFirstChild("Tasks")
    if objectives then
        for _, task in pairs(objectives:GetChildren()) do
            local completeRemote = ReplicatedStorage:FindFirstChild("CompleteTask")
            if completeRemote then completeRemote:FireServer(task.Name) end
        end
    end
end

local function antiAFK()
    if not settings.antiAFK then return end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.Jump = true
        wait(0.1)
        char.Humanoid.Jump = false
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(500, 500))
        VirtualUser:ClickButton2(Vector2.new(500, 500))
    end)
    local keepAlive = ReplicatedStorage:FindFirstChild("Heartbeat")
    if keepAlive then keepAlive:FireServer() end
end

local function rejoin()
    if not settings.autoRejoin then return end
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end

local yOffset = 5
local function addToggle(text, default, settingKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 310, 0, 35)
    frame.Position = UDim2.new(0, 0, 0, yOffset)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.BorderSizePixel = 0
    frame.Parent = container
    local fCorner = Instance.new("UICorner")
    fCorner.CornerRadius = UDim.new(0, 6)
    fCorner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 200, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(210, 210, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 65, 0, 28)
    btn.Position = UDim2.new(1, -75, 0.5, -14)
    btn.BackgroundColor3 = default and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = frame
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 5)
    btnCorner.Parent = btn
    
    local function update()
        if settings[settingKey] then
            btn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            btn.Text = "ON"
        else
            btn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
            btn.Text = "OFF"
        end
    end
    
    btn.MouseButton1Click:Connect(function()
        settings[settingKey] = not settings[settingKey]
        update()
    end)
    update()
    yOffset = yOffset + 42
end

addToggle("Enable Script", true, "enabled")
addToggle("Auto Join Match", true, "autoQueue")
addToggle("Teleport Kill", true, "teleportKill")
addToggle("Auto Collect Keys", true, "collectKey")
addToggle("Anti-AFK", true, "antiAFK")
addToggle("Auto Rejoin on DC", true, "autoRejoin")
addToggle("Auto Quest/Task", true, "autoQuest")

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 310, 0, 35)
statusLabel.Position = UDim2.new(0, 0, 0, yOffset)
statusLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
statusLabel.BackgroundTransparency = 0.3
statusLabel.Text = "Status: IDLE"
statusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.Parent = container
local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 6)
statusCorner.Parent = statusLabel

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
    settings.enabled = false
end)

local lastAntiAFK = 0
local lastQuestCheck = 0
local reconnectAttempts = 0

spawn(function()
    while screenGui and screenGui.Parent do
        wait(0.3)
        if not settings.enabled then wait(1) goto continue end
        
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Humanoid") then
            statusLabel.Text = "Status: NO CHARACTER"
            wait(2)
            if reconnectAttempts < 3 then
                reconnectAttempts = reconnectAttempts + 1
                rejoin()
            end
            goto continue
        end
        reconnectAttempts = 0
        
        if settings.autoQueue then
            local inGame = LocalPlayer:GetAttribute("InMatch") or false
            if not inGame then
                statusLabel.Text = "Status: JOINING MATCH..."
                joinMatch()
                wait(3)
            end
        end
        
        if settings.teleportKill then
            local enemies = getEnemies()
            for _, enemy in pairs(enemies) do
                if settings.enabled then
                    statusLabel.Text = "Status: KILLING " .. tostring(enemy.Name)
                    killEnemy(enemy)
                    wait(0.2)
                end
            end
        end
        
        if settings.collectKey then
            collectKeys()
        end
        
        if settings.autoQuest and tick() - lastQuestCheck > 30 then
            lastQuestCheck = tick()
            checkQuest()
            statusLabel.Text = "Status: CHECKING QUESTS"
        end
        
        if settings.antiAFK and tick() - lastAntiAFK > 50 then
            lastAntiAFK = tick()
            antiAFK()
        end
        
        statusLabel.Text = "Status: FARMING ACTIVE"
        ::continue::
    end
end)

LocalPlayer.OnTeleport:Connect(function()
    wait(5)
    if settings.autoRejoin and settings.enabled then rejoin() end
end)

print("Rivals Key Farm Loaded")
]])()
```
