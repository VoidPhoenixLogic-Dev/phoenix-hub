local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local parent = (type(gethui) == "function" and gethui()) or player:WaitForChild("PlayerGui")

local old = parent:FindFirstChild("PhoenixSpeed_UI")
if old then old:Destroy() end

local ACCENT = Color3.fromRGB(55, 200, 255)
local DEFAULT_SPEED = 16
local targetSpeed = 36
local enabled = false

local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

-- ScreenGui
local sg = Instance.new("ScreenGui")
sg.Name = "PhoenixSpeed_UI"
sg.ResetOnSpawn = false
sg.Parent = parent

-- Main Card
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 155)
frame.Position = UDim2.new(0.5, -130, 0.5, -77)
frame.BackgroundColor3 = Color3.fromRGB(18, 21, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = sg

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 14)
frameCorner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = ACCENT
stroke.Thickness = 1.3
stroke.Transparency = 0.25
stroke.Parent = frame

-- Top Bar
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 34)
title.Position = UDim2.new(0, 14, 0, 4)
title.BackgroundTransparency = 1
title.Text = "Phoenix Speed"
title.TextColor3 = Color3.fromRGB(240, 246, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(240, 246, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = frame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Speed Label
local valueLbl = Instance.new("TextLabel")
valueLbl.Size = UDim2.new(1, -28, 0, 22)
valueLbl.Position = UDim2.new(0, 14, 0, 42)
valueLbl.BackgroundTransparency = 1
valueLbl.Text = "Speed: " .. tostring(targetSpeed)
valueLbl.TextColor3 = ACCENT
valueLbl.TextXAlignment = Enum.TextXAlignment.Left
valueLbl.Font = Enum.Font.GothamSemibold
valueLbl.TextSize = 13
valueLbl.Parent = frame

-- Slider Track
local track = Instance.new("Frame")
track.Size = UDim2.new(1, -28, 0, 10)
track.Position = UDim2.new(0, 14, 0, 72)
track.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
track.BorderSizePixel = 0
track.Parent = frame

local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = track

local fill = Instance.new("Frame")
fill.Size = UDim2.new((targetSpeed - 16) / (120 - 16), 0, 1, 0)
fill.BackgroundColor3 = ACCENT
fill.BorderSizePixel = 0
fill.Parent = track

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = fill

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -28, 0, 40)
toggleBtn.Position = UDim2.new(0, 14, 0, 98)
toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
toggleBtn.Text = "OFF"
toggleBtn.TextColor3 = Color3.fromRGB(240, 246, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
toggleBtn.Parent = frame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 10)
toggleCorner.Parent = toggleBtn

-- Slider Logic
local dragging = false
local minSpeed, maxSpeed = 16, 120

local function setFromX(x)
	local ratio = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
	targetSpeed = math.floor(minSpeed + (maxSpeed - minSpeed) * ratio)
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	valueLbl.Text = "Speed: " .. tostring(targetSpeed)
end

track.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		setFromX(input.Position.X)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		setFromX(input.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local function refreshToggleUI()
	if enabled then
		toggleBtn.Text = "ON"
		toggleBtn.BackgroundColor3 = ACCENT
		toggleBtn.TextColor3 = Color3.fromRGB(12, 16, 24)
	else
		toggleBtn.Text = "OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
		toggleBtn.TextColor3 = Color3.fromRGB(240, 246, 255)
	end
end

toggleBtn.MouseButton1Click:Connect(function()
	enabled = not enabled
	refreshToggleUI()
	local hum = getHumanoid()
	if hum and not enabled then
		hum.WalkSpeed = DEFAULT_SPEED
	end
end)

-- Keep Speed Applied (handles resets & local overrides)
local hbConn = RunService.Heartbeat:Connect(function()
	if not enabled then return end
	local hum = getHumanoid()
	if hum and hum.WalkSpeed ~= targetSpeed then
		hum.WalkSpeed = targetSpeed
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	enabled = false
	if hbConn then hbConn:Disconnect() end
	local hum = getHumanoid()
	if hum then hum.WalkSpeed = DEFAULT_SPEED end
	sg:Destroy()
end)
