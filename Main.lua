-- [[ 1. ล้างของเก่า ]]
for _, v in pairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do
    if v.Name == "LightTargetLockV2" then v:Destroy() end
end

local player = game.Players.LocalPlayer
local lastKey = nil
local isFarming = false
local currentTarget = nil

-- [[ 2. Hook Key (ดักรหัสรีโมท) ]]
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    if getnamecallmethod() == "FireServer" and type(args[1]) == "number" and math.abs(args[1]) > 1000 then
        lastKey = args[1] 
    end
    return old(self, ...)
end)
setreadonly(mt, true)

-- [[ 3. สร้าง UI ใหม่แบบ Modern & Mini ]]
local sg = Instance.new("ScreenGui", player.PlayerGui)
sg.Name = "LightTargetLockV2"
sg.ResetOnSpawn = false

local mainFrame = Instance.new("Frame", sg)
mainFrame.Size = UDim2.new(0, 160, 0, 45)
mainFrame.Position = UDim2.new(0.05, 0, 0.1, 0) -- เริ่มต้นที่มุมซ้ายบน
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BackgroundTransparency = 0.2
mainFrame.Active = true
mainFrame.Draggable = true -- ✨ ลากปุ่มได้อิสระ

local corner = Instance.new("UICorner", mainFrame)
corner.CornerRadius = UDim.new(0, 😎

local stroke = Instance.new("UIStroke", mainFrame)
stroke.Color = Color3.fromRGB(0, 150, 255)
stroke.Thickness = 1.5

local btn = Instance.new("TextButton", mainFrame)
btn.Size = UDim2.new(1, -10, 1, -10)
btn.Position = UDim2.new(0, 5, 0, 5)
btn.BackgroundTransparency = 1
btn.Text = "READY TO FARM"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.TextScaled = true
btn.Font = Enum.Font.GothamBold

-- [[ 4. ฟังก์ชันเลือกมอนสเตอร์ ]]
local function findNewMonster()
    local folder = workspace:FindFirstChild("Enemies") or workspace:FindFirstChild("IslandPirate")
    if folder then
        for _, enemy in pairs(folder:GetChildren()) do
            local hum = enemy:FindFirstChild("Humanoid")
            local hrp = enemy:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and hrp then
                return {model = enemy, part = hrp, hum = hum}
            end
        end
    end
    return nil
end

-- [[ 5. ลูปวาร์ปและยิง ]]
task.spawn(function()
    while task.wait(0.12) do
        if isFarming and lastKey then
            pcall(function()
                if not currentTarget or not currentTarget.model.Parent or not currentTarget.hum or currentTarget.hum.Health <= 0 then
                    currentTarget = findNewMonster()
                end
                
                local char = player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                
                if currentTarget and root then
                    local remote = char:FindFirstChild("Powers") and char.Powers.Light:FindFirstChild("RemoteEvent")
                    
                    local targetPos = currentTarget.part.Position - Vector3.new(0, 5, 0)
                    root.CFrame = CFrame.new(targetPos, currentTarget.part.Position)
                    root.Velocity = Vector3.new(0, 0, 0)
                    char.Humanoid.PlatformStand = true

                    if remote then
                        local myCF = root.CFrame
                        remote:FireServer(lastKey, "LightPower2", "StartCharging", myCF)
                        task.wait(0.01)
                        remote:FireServer(lastKey, "LightPower2", "StopCharging", myCF, currentTarget.part, 100)
                    end
                end
            end)
        else
            -- คืนค่าตัวละครเมื่อหยุดฟาร์ม
            if player.Character and player.Character:FindFirstChild("Humanoid") then
                player.Character.Humanoid.PlatformStand = false
            end
        end
    end
end)

-- [[ 6. คุมปุ่มกด ]]
btn.MouseButton1Click:Connect(function()
    if lastKey then
        isFarming = not isFarming
        currentTarget = nil
        if isFarming then
            btn.Text = "⚡ FARMING..."
            stroke.Color = Color3.fromRGB(0, 255, 120)
            mainFrame.BackgroundColor3 = Color3.fromRGB(0, 60, 30)
        else
            btn.Text = "READY TO FARM"
            stroke.Color = Color3.fromRGB(0, 150, 255)
            mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        end
    else
        btn.Text = "❌ USE SKILL 1st"
        stroke.Color = Color3.fromRGB(255, 50, 50)
        task.wait(1.5)
        btn.Text = "READY TO FARM"
        stroke.Color = Color3.fromRGB(0, 150, 255)
    end
end)
