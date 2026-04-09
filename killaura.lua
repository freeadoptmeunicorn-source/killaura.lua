-- [[ V179 - CLEAN VERSION: AIMBOT & ESP ACTIVE ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

_G.Settings = {
    Autoplay = false,
    Aimbot_Aktiv = false,
    Speed_Aktiv = false,
    Noclip_Aktiv = false,
    ESP_Klassisch = false,
    WalkSpeedVal = 65,
    ESP_MaxDistance = 200, 
    TP_Up = 0.3,
    TP_Back = 0.3
}

local ScreenGui = Instance.new("ScreenGui", game.CoreGui)

-- [[ CLEAN BUTTONS ]]
local function createBtn(text, pos, setting)
    local btn = Instance.new("TextButton", ScreenGui)
    btn.Size = UDim2.new(0, 85, 0, 30)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
    btn.Text = text .. ": AUS"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 9
    Instance.new("UICorner", btn)
    btn.MouseButton1Click:Connect(function()
        _G.Settings[setting] = not _G.Settings[setting]
        btn.Text = text .. ": " .. (_G.Settings[setting] and "AN" or "AUS")
        btn.BackgroundColor3 = _G.Settings[setting] and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(180, 0, 0)
    end)
end

-- [[ CLEAN INPUTS (UP/BACK) ]]
local function createInput(text, pos, callback)
    local box = Instance.new("TextBox", ScreenGui)
    box.Size = UDim2.new(0, 85, 0, 30)
    box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    box.Text = text
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 10
    Instance.new("UICorner", box)
    box.FocusLost:Connect(function() callback(box) end)
end

createInput("UP: 1", UDim2.new(0, 460, 0, 10), function(b) 
    local v = tonumber(b.Text:match("%d+")) 
    if v then _G.Settings.TP_Up = v * 0.3 b.Text = "UP: "..v end 
end)
createInput("BACK: 1", UDim2.new(0, 460, 0, 45), function(b) 
    local v = tonumber(b.Text:match("%d+")) 
    if v then _G.Settings.TP_Back = v * 0.3 b.Text = "BACK: "..v end 
end)

createBtn("AUTO", UDim2.new(0, 10, 0, 10), "Autoplay")
createBtn("AIM", UDim2.new(0, 100, 0, 10), "Aimbot_Aktiv")
createBtn("SPEED", UDim2.new(0, 190, 0, 10), "Speed_Aktiv")
createBtn("NOCLIP", UDim2.new(0, 280, 0, 10), "Noclip_Aktiv")
createBtn("ESP", UDim2.new(0, 370, 0, 10), "ESP_Klassisch")

local lastShot = 0
local visualStorage = {}

-- [[ CORE ENGINE ]]
RunService.RenderStepped:Connect(function()
    local mid = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local target = nil
    local minDist = math.huge
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            local hum = p.Character:FindFirstChild("Humanoid")
            local dist = (root.Position - head.Position).Magnitude
            
            -- ESP LOGIK (Linie & Punkt)
            if _G.Settings.ESP_Klassisch and dist <= _G.Settings.ESP_MaxDistance then
                if not visualStorage[p] then
                    visualStorage[p] = {L = Drawing.new("Line"), C = Drawing.new("Circle")}
                    visualStorage[p].L.Color = Color3.new(0, 1, 0)
                    visualStorage[p].C.Color = Color3.new(1, 0, 0)
                    visualStorage[p].C.Radius = 5
                end
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    visualStorage[p].L.Visible = true; visualStorage[p].L.From = mid; visualStorage[p].L.To = Vector2.new(pos.X, pos.Y)
                    visualStorage[p].C.Visible = true; visualStorage[p].C.Position = Vector2.new(pos.X, pos.Y)
                else
                    visualStorage[p].L.Visible = false; visualStorage[p].C.Visible = false
                end
            elseif visualStorage[p] then
                visualStorage[p].L.Visible = false; visualStorage[p].C.Visible = false
            end

            if hum and hum.Health > 0 and dist < minDist then
                minDist = dist
                target = p.Character
            end
        end
    end

    -- AIMBOT & KILL AURA
    if target and target:FindFirstChild("Head") then
        local head = target.Head
        
        -- AIMBOT (Lock auf Kopf)
        if _G.Settings.Aimbot_Aktiv or _G.Settings.Autoplay then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
        end

        -- KILL AURA (TP & AUTO-SHOOT)
        if _G.Settings.Autoplay then
            root.Velocity = Vector3.new(0,0,0)
            root.CFrame = head.CFrame * CFrame.new(0, _G.Settings.TP_Up, _G.Settings.TP_Back)

            if tick() - lastShot >= 0.1 then
                lastShot = tick()
                local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then
                    tool:Activate()
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                    task.wait(0.01)
                    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                end
            end
        end
    end
end)

-- [[ PHYSIC ENGINE ]]
RunService.Stepped:Connect(function()
    if _G.Settings.Autoplay or _G.Settings.Noclip_Aktiv then
        if LocalPlayer.Character then
            for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end)
