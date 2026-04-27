-- ========== CORPSE FPS CONTROLLER ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local FPS_IDLE   = 20
local FPS_ACTIVE = 40

local PRIORITY = {
    "SaintsLeftArm","SaintsRibcage","SaintsRightArm","SaintsLeftLeg","SaintsRightLeg",
}

local CORPSE_ZONES = {
    Vector3.new(-1756.38, 58.40, -2985.11),
    Vector3.new(-2898.57, 73.23, -1753.96),
    Vector3.new(-4115.34, 64.52, -4983.41),
    Vector3.new(-7779.00, 46.77, -4506.00),
    Vector3.new(-4480.00, 45.26, -2003.00),
    Vector3.new(-4184.57, 46.35, -3998.02),
    Vector3.new(-4018.00, 45.00, -2765.00),
    Vector3.new(-3801.00, 242.55, -5997.00),
}
local ZONE_SIZE = Vector3.new(20, 6, 20)

pcall(function() setfpscap(FPS_IDLE) end)

-- ========== FPS UI ==========
local fpsGui = Instance.new("ScreenGui", playerGui)
fpsGui.Name = "CorpseFPS_UI"
fpsGui.ResetOnSpawn = false

local frame = Instance.new("Frame", fpsGui)
frame.Size = UDim2.new(0, 140, 0, 40)
frame.Position = UDim2.new(0.5, -70, 0.5, -20)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.4
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local fpsLabel = Instance.new("TextLabel", frame)
fpsLabel.Size = UDim2.new(1, 0, 1, 0)
fpsLabel.BackgroundTransparency = 1
fpsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsLabel.TextScaled = true
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.Text = "FPS: -- | 🔍"

-- ========== HELPER ==========
local function isInSaintZone(part)
    if not part or not part.Parent then return false end
    local pos = part.Position
    for _, center in ipairs(CORPSE_ZONES) do
        if math.abs(pos.X - center.X) <= ZONE_SIZE.X / 2
        and math.abs(pos.Y - center.Y) <= ZONE_SIZE.Y / 2
        and math.abs(pos.Z - center.Z) <= ZONE_SIZE.Z / 2 then
            return true
        end
    end
    return false
end

local function findRealCorpseInZone()
    for _, name in ipairs(PRIORITY) do
        for _, child in ipairs(workspace:GetChildren()) do
            if child.Name == name
            and child:GetAttribute("DespawnTimerId") ~= nil
            and child:IsA("BasePart")
            and isInSaintZone(child) then
                return child, name
            end
        end
    end
    return nil, nil
end

-- ========== LOOP ==========
local lastFpsUpdate = tick()
local frameCount    = 0
local corpseActive  = false

RunService.Heartbeat:Connect(function()
    frameCount += 1
    local now = tick()
    if now - lastFpsUpdate >= 1 then
        fpsLabel.Text = "FPS: "..frameCount.." | "..(corpseActive and "⚡" or "🔍")
        frameCount    = 0
        lastFpsUpdate = now
    end

    local corpse = findRealCorpseInZone()
    local shouldBoost = corpse ~= nil

    if shouldBoost and not corpseActive then
        corpseActive = true
        pcall(function() setfpscap(FPS_ACTIVE) end)
        frame.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
    elseif not shouldBoost and corpseActive then
        corpseActive = false
        pcall(function() setfpscap(FPS_IDLE) end)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    end
end)