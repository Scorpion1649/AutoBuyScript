--========================================================--
--       AUTO-HOLD NEAREST PROXIMITY PROMPT + GUI        --
--========================================================--

getgenv().AutoHoldButtons = false -- Default OFF
local maxDistance = 12 -- Only click prompts within 12 studs

--========= GUI CREATION =========--

local gui = Instance.new("ScreenGui")
gui.Parent = game.CoreGui
gui.ResetOnSpawn = false

-- Open/Close circle button
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.new(0, 40, 0, 40)
openBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
openBtn.Text = "◎"
openBtn.TextScaled = true
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)

-- Main circular-edge panel (smaller)
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 120, 0, 70) -- smaller panel
main.Position = UDim2.new(0.18, 0, 0.35, 0)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.Visible = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 30)

-- ON/OFF toggle (smaller)
local toggle = Instance.new("TextButton", main)
toggle.Size = UDim2.new(0, 90, 0, 40)
toggle.Position = UDim2.new(0.5, -45, 0.5, -20)
toggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
toggle.Text = "OFF"
toggle.TextColor3 = Color3.fromRGB(255, 100, 100)
toggle.TextScaled = true
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 20)

--========= DRAGGING =========--

local function drag(obj)
    local dragging, dragInput, startPos, startDragPos
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = obj.Position
            startDragPos = i.Position
        end
    end)
    obj.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    obj.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            dragInput = i
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(i)
        if dragging and i == dragInput then
            local delta = i.Position - startDragPos
            obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

drag(openBtn)
drag(main)

--========= GUI BEHAVIOR =========--

openBtn.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
end)

toggle.MouseButton1Click:Connect(function()
    getgenv().AutoHoldButtons = not getgenv().AutoHoldButtons
    if getgenv().AutoHoldButtons then
        toggle.Text = "ON"
        toggle.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        toggle.Text = "OFF"
        toggle.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end)

--========= FIND NEAREST PROMPT =========--

local player = game.Players.LocalPlayer

local function getNearestPrompt()
    local char = player.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    local nearest = nil
    local closestDist = maxDistance

    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.Enabled then
            local part = v.Parent
            while part and not part:IsA("BasePart") do
                part = part.Parent
            end
            if part then
                local d = (part.Position - root.Position).Magnitude
                if d < closestDist then
                    nearest = v
                    closestDist = d
                end
            end
        end
    end

    return nearest
end

--========= AUTO-HOLD ONLY NEAREST =========--

task.spawn(function()
    while true do
        task.wait(0.05)
        if getgenv().AutoHoldButtons then
            local prompt = getNearestPrompt()
            if prompt then
                pcall(function()
                    fireproximityprompt(prompt, 1, true)
                end)
            end
        end
    end
end)
