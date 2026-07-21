-- TCO COHORT CLUSTER V2 – DELTA EXECUTOR READY
-- 🔹 Master: Noob1Noob667  |  Gear ID: 94794847 (Vampire Vanquisher)

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ============================
-- CONFIGURATION
-- ============================
local CONFIG = {
    MasterName = "Noob1Noob667",
    Trigger = "!takeover",
    StopTrigger = "!takeover off",
    GearID = "94794847",                -- Vampire Vanquisher
    EnlightenName = "The Arkenstone",   -- CHANGED FROM "Enlighten"
    DeltaFile = "TCO_Delta_State.txt",
    DonationInterval = 15,              -- seconds between donations
    SniperCooldown = 1.5,               -- seconds between gear commands
    MagnetRadius = 30,                  -- how far to pull items
}

-- ============================
-- STATE (persisted via Delta)
-- ============================
local function loadState()
    if readfile and isfile and isfile(CONFIG.DeltaFile) then
        local ok, data = pcall(readfile, CONFIG.DeltaFile)
        if ok then return data == "ON" end
    end
    return true   -- default ON
end

local function saveState(state)
    if writefile then pcall(writefile, CONFIG.DeltaFile, state and "ON" or "OFF") end
end

local botActive = loadState()
local sniperActive = false
local takeoverRunning = false
local killCount = 0
local gearCooldown = false

-- ============================
-- HELPERS
-- ============================
local function sendCommand(cmd)
    if not botActive then return end
    local chat = TextChatService
    if chat.ChatVersion == Enum.ChatVersion.TextChatService then
        local channel = chat:FindFirstChild("RBXGeneral", true)
        if channel then channel:SendAsync(";" .. cmd) end
    else
        local rs = game:GetService("ReplicatedStorage")
        local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("SayMessageRequest") then
            ev.SayMessageRequest:FireServer(";" .. cmd, "All")
        end
    end
end

local function getBalance()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls then
        local t = ls:FindFirstChild("Time") or ls:FindFirstChild("Timer") or ls:FindFirstChild("Seconds")
        if t and t:IsA("ValueBase") then return tonumber(t.Value) or 0 end
    end
    return 0
end

local function isMasterChosen()
    local master = Players:FindFirstChild(CONFIG.MasterName)
    if not master then return false end
    local mStats = master:FindFirstChild("leaderstats")
    if not mStats then return false end
    local mTime = mStats:FindFirstChild("Time") or mStats:FindFirstChild("Timer")
    if not mTime then return false end
    local high = mTime.Value
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= master then
            local ps = p:FindFirstChild("leaderstats")
            if ps then
                local pt = ps:FindFirstChild("Time") or ps:FindFirstChild("Timer")
                if pt and pt.Value > high then return false end
            end
        end
    end
    return true
end

local function getMasterStatus()
    local master = Players:FindFirstChild(CONFIG.MasterName)
    if not master then return "❌ OFFLINE", Color3.fromRGB(255,80,80) end
    local ls = master:FindFirstChild("leaderstats")
    if not ls then return "🔍 VISIBLE", Color3.fromRGB(255,255,100) end
    local t = ls:FindFirstChild("Time") or ls:FindFirstChild("Timer")
    if not t then return "⏳ NO TIME", Color3.fromRGB(255,200,0) end
    local chosen = isMasterChosen()
    return string.format("👑 %s  %ds  %s", CONFIG.MasterName, math.floor(t.Value), chosen and "🏆" or ""),
           chosen and Color3.fromRGB(255,215,0) or Color3.fromRGB(100,255,100)
end

-- ============================
-- TAKEOVER LOGIC
-- ============================
local takeoverThread = nil

local function stopTakeover()
    takeoverRunning = false
    if takeoverThread then task.cancel(takeoverThread); takeoverThread = nil end
end

local function startTakeover()
    if not botActive or takeoverRunning then return end
    takeoverRunning = true

    -- initial donation
    local bal = getBalance()
    if bal > 0 then sendCommand("donate " .. CONFIG.MasterName .. " " .. tostring(bal)) end

    takeoverThread = task.spawn(function()
        while takeoverRunning and botActive do
            task.wait(CONFIG.DonationInterval)
            if isMasterChosen() then
                takeoverRunning = false
                break
            end
            local bal = getBalance()
            if bal >= 20 then
                sendCommand("donate " .. CONFIG.MasterName .. " 20")
            elseif bal > 0 then
                sendCommand("donate " .. CONFIG.MasterName .. " " .. tostring(bal))
            end
        end
    end)
end

-- ============================
-- THE ARKENSTONE SNIPER
-- ============================
local function hasEnlighten()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    return (backpack and backpack:FindFirstChild(CONFIG.EnlightenName)) or
           (char and char:FindFirstChild(CONFIG.EnlightenName))
end

local function executeGearAttack()
    if gearCooldown then return end
    gearCooldown = true

    local targets = Players:GetPlayers()
    for _, p in ipairs(targets) do
        if p ~= LocalPlayer and p.Name ~= CONFIG.MasterName then
            sendCommand("gear " .. p.Name .. " " .. CONFIG.GearID)
            killCount = killCount + 1
            task.wait(0.2)
        end
    end

    task.wait(CONFIG.SniperCooldown)
    gearCooldown = false
end

-- Sniper loop
task.spawn(function()
    while true do
        task.wait(0.1)
        if not (botActive and sniperActive) then continue end

        -- 1. Pull Arkenstone items to player
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            for _, obj in ipairs(workspace:GetChildren()) do
                if obj:IsA("Tool") and string.lower(obj.Name) == string.lower(CONFIG.EnlightenName) then
                    local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if handle then
                        handle.CFrame = root.CFrame
                    end
                end
            end
        end

        -- 2. If we have the item, execute gear code
        if hasEnlighten() then
            executeGearAttack()
        end
    end
end)

-- ============================
-- UI – CLEAN, MODERN, DRAGGABLE
-- ============================
local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Name = "TCOSuite"
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 210, 0, 185)
frame.Position = UDim2.new(0.05, 0, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(20,20,25)
frame.BackgroundTransparency = 0.15
frame.Active = true
frame.Parent = gui

-- Dragging
local drag, dragStart, startPos
frame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        drag = true
        dragStart = i.Position
        startPos = frame.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then drag = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,25)
title.BackgroundColor3 = Color3.fromRGB(15,15,20)
title.Text = "🚀 TCO COHORT v2"
title.TextColor3 = Color3.fromRGB(0,255,200)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.SourceSansBold
title.Parent = frame

-- Master status
local masterLabel = Instance.new("TextLabel")
masterLabel.Size = UDim2.new(1,0,0,30)
masterLabel.Position = UDim2.new(0,0,0,30)
masterLabel.BackgroundTransparency = 1
masterLabel.Font = Enum.Font.SourceSans
masterLabel.TextSize = 14
masterLabel.Parent = frame

task.spawn(function()
    while true do
        local txt, col = getMasterStatus()
        masterLabel.Text = txt
        masterLabel.TextColor3 = col
        task.wait(1)
    end
end)
