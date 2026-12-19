-- [[ PhoenixPrime V6.9 - Wall-Lock + Smooth Body-Cam Anchor (RMB Hold Only) ]] --

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- ====================================================
-- [ 1. CONFIG ]
-- ====================================================
local Config = {
	ThemeColor = Color3.fromRGB(255, 55, 85),
	ToggleKey = Enum.KeyCode.RightShift,

	AimEnabled = false,       -- يبدأ مطفي تماماً
	HoldButton = Enum.UserInputType.MouseButton2, -- يعمل فقط أثناء الضغط على كليك يمين (Aim)
	AimPart = "Head",         -- "Head" or "HumanoidRootPart"
	Smoothness = 0.15,        -- تنعيم خفيف
	MouseAssist = true,
	MouseAssistStrength = 0.45,
	AnchorBodyToCam = true,   -- يثبّت دوران الجسم مع الكاميرا وقت القفل بدون قفز hrp.CFrame
	FOVEnabled = false,
	FOVRadius = 9999,
	TeamCheck = false,
	WallCheck = false,        -- مطفي: يمسك حتى لو العدو خلف حيط
	MaxVerticalDiff = math.huge,

	ESPEnabled = false,
	FlyEnabled = false,
	FlySpeed = 48,
}

local LockedTarget = nil
local Highlights = {}
local SavedAutoRotate = nil

-- ====================================================
-- [ 2. SAFE HELPERS ]
-- ====================================================
local function GetCamera()
	return workspace.CurrentCamera
end

local function GetGuiParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local okCore, core = pcall(function() return game:GetService("CoreGui") end)
	if okCore and core then
		local okTest = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = core
			f:Destroy()
		end)
		if okTest then return core end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function Corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = obj
	return c
end

local function Stroke(obj, color, thickness, trans)
	local s = Instance.new("UIStroke")
	s.Color = color or Config.ThemeColor
	s.Thickness = thickness or 1.4
	s.Transparency = trans or 0.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function CleanupAnchor(hrp)
	if hrp then
		local g = hrp:FindFirstChild("PP_AimAnchorGyro")
		if g then pcall(function() g:Destroy() end) end
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	if hum and SavedAutoRotate ~= nil then
		hum.AutoRotate = SavedAutoRotate
	end
	SavedAutoRotate = nil
end

-- ====================================================
-- [ 3. UI BUILDER ]
-- ====================================================
local GuiParent = GetGuiParent()
local old = GuiParent:FindFirstChild("PhoenixV6_UI")
if old then old:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PhoenixV6_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 2147483647
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = GuiParent

local QuickToggleBtn = Instance.new("TextButton")
QuickToggleBtn.Name = "QuickToggle"
QuickToggleBtn.Size = UDim2.new(0, 124, 0, 38)
QuickToggleBtn.Position = UDim2.new(0, 18, 0.5, -19)
QuickToggleBtn.BackgroundColor3 = Color3.fromRGB(18, 19, 26)
QuickToggleBtn.BackgroundTransparency = 0.15
QuickToggleBtn.Text = "Menu: OPEN"
QuickToggleBtn.TextColor3 = Color3.new(1, 1, 1)
QuickToggleBtn.Font = Enum.Font.GothamBold
QuickToggleBtn.TextSize = 12
QuickToggleBtn.Active = true
QuickToggleBtn.Draggable = true
QuickToggleBtn.ZIndex = 500
QuickToggleBtn.Parent = ScreenGui
Corner(QuickToggleBtn, 12)
local QuickStroke = Stroke(QuickToggleBtn, Config.ThemeColor, 1.8, 0.2)

local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.new(0, 440, 0, 380)
Main.Position = UDim2.new(0.5, -220, 0.5, -190)
Main.BackgroundColor3 = Color3.fromRGB(15, 16, 22)
Main.BackgroundTransparency = 0.14
Main.Active = true
Main.Draggable = true
Main.ZIndex = 200
Main.Parent = ScreenGui
Corner(Main, 16)
local MainStroke = Stroke(Main, Config.ThemeColor, 1.8, 0.25)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
TopBar.BackgroundTransparency = 0.2
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 205
TopBar.Parent = Main
Corner(TopBar, 16)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -90, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "PHOENIX V6.9  •  ANCHOR WALL-LOCK"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 206
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -42, 0.5, -16)
CloseBtn.BackgroundColor3 = Color3.fromRGB(210, 55, 75)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 210
CloseBtn.Parent = TopBar
Corner(CloseBtn, 9)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 32, 0, 32)
MinBtn.Position = UDim2.new(1, -80, 0.5, -16)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 47, 62)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.ZIndex = 210
MinBtn.Parent = TopBar
Corner(MinBtn, 9)

-- ====================================================
-- [ 4. TARGETING & ESP HELPERS ]
-- ====================================================
local function GetAimPart(char)
	if not char then return nil end
	return char:FindFirstChild(Config.AimPart)
		or char:FindFirstChild("Head")
		or char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChildWhichIsA("BasePart")
end

local function IsSameTeam(plr)
	if not Config.TeamCheck then return false end
	if plr.Team and LocalPlayer.Team then
		return plr.Team == LocalPlayer.Team
	end
	if plr.TeamColor and LocalPlayer.TeamColor then
		return plr.TeamColor == LocalPlayer.TeamColor
	end
	return false
end

local function IsAlive(plr)
	if not plr or plr == LocalPlayer or not plr.Character then return false end
	if IsSameTeam(plr) then return false end
	local char = plr.Character
	local hum = char:FindFirstChildWhichIsA("Humanoid")
	if hum and (hum.Health <= 0.1 or hum:GetState() == Enum.HumanoidStateType.Dead) then
		return false
	end
	return GetAimPart(char) ~= nil
end

local function IsVisible(originPos, targetPart, targetChar)
	if not Config.WallCheck then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	if targetChar then table.insert(ignore, targetChar) end
	params.FilterDescendantsInstances = ignore

	local dir = targetPart.Position - originPos
	local result = workspace:Raycast(originPos, dir, params)
	return result == nil
end

local function GetAimOrigin()
	local cam = GetCamera()
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and cam then
		return Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	end
	local loc = UserInputService:GetMouseLocation()
	return Vector2.new(loc.X, loc.Y)
end

local function PickBestTarget()
	local cam = GetCamera()
	if not cam then return nil end
	local origin = GetAimOrigin()
	local best, bestScore = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if IsAlive(plr) then
			local part = GetAimPart(plr.Character)
			if part then
				local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
				local dist2D = onScreen and (Vector2.new(screenPos.X, screenPos.Y) - origin).Magnitude or math.huge
				local visible = IsVisible(cam.CFrame.Position, part, plr.Character)
				if (not Config.WallCheck or visible) and onScreen and screenPos.Z > 0 and dist2D <= Config.FOVRadius then
					local worldDist = (part.Position - cam.CFrame.Position).Magnitude
					local score = dist2D + worldDist * 0.04
					if score < bestScore then
						bestScore = score
						best = plr
					end
				end
			end
		end
	end
	return best
end

local function SetAimbotEnabled(state)
	Config.AimEnabled = state
	LockedTarget = nil
	if not state then
		CleanupAnchor(LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
	end
end

SetAimbotEnabled(false)

-- ====================================================
-- [ 5. MENU CONTROLS ]
-- ====================================================
local function SetMenuOpen(open)
	Main.Visible = open
	QuickToggleBtn.Text = open and "Menu: OPEN" or "Menu: CLOSED"
	QuickStroke.Transparency = open and 0.15 or 0.55
end

QuickToggleBtn.MouseButton1Click:Connect(function()
	SetMenuOpen(not Main.Visible)
end)

MinBtn.MouseButton1Click:Connect(function()
	SetMenuOpen(false)
end)

local FOVCircle = nil
pcall(function()
	if Drawing then
		FOVCircle = Drawing.new("Circle")
		FOVCircle.Thickness = 1.8
		FOVCircle.NumSides = 64
		FOVCircle.Filled = false
		FOVCircle.Transparency = 0.9
		FOVCircle.Visible = false
	end
end)

local function CleanupFly(hrp)
	if not hrp then return end
	for _, n in ipairs({ "PP_FlyVel", "PP_FlyGyro" }) do
		local o = hrp:FindFirstChild(n)
		if o then o:Destroy() end
	end
end

local function ClearESP()
	for plr, hl in pairs(Highlights) do
		if hl then pcall(function() hl:Destroy() end) end
		Highlights[plr] = nil
	end
end

local RenderConn
CloseBtn.MouseButton1Click:Connect(function()
	SetAimbotEnabled(false)
	Config.FOVEnabled = false
	Config.ESPEnabled = false
	Config.FlyEnabled = false
	ClearESP()
	CleanupFly(LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
	if RenderConn then RenderConn:Disconnect() RenderConn = nil end
	if FOVCircle then pcall(function() FOVCircle:Remove() end) end
	ScreenGui:Destroy()
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Config.ToggleKey and ScreenGui.Parent then
		SetMenuOpen(not Main.Visible)
	end
end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -24, 1, -64)
Scroll.Position = UDim2.new(0, 12, 0, 56)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new(0, 0, 0, 620)
Scroll.ZIndex = 205
Scroll.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.Parent = Scroll

local AccentTargets = { MainStroke, QuickStroke }

local function MakeToggle(label, initial, onChanged)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -6, 0, 42)
	row.BackgroundColor3 = Color3.fromRGB(27, 28, 38)
	row.BackgroundTransparency = 0.18
	row.Text = ""
	row.AutoButtonColor = false
	row.ZIndex = 208
	row.Parent = Scroll
	Corner(row, 11)
	local st = Stroke(row, Color3.new(1, 1, 1), 1, 0.85)

	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -90, 1, 0)
	txt.Position = UDim2.new(0, 14, 0, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = Color3.new(1, 1, 1)
	txt.Font = Enum.Font.GothamSemibold
	txt.TextSize = 13
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 209
	txt.Parent = row

	local pill = Instance.new("TextLabel")
	pill.Size = UDim2.new(0, 58, 0, 26)
	pill.Position = UDim2.new(1, -70, 0.5, -13)
	pill.Font = Enum.Font.GothamBold
	pill.TextSize = 11
	pill.ZIndex = 209
	pill.Parent = row
	Corner(pill, 8)

	local state = initial
	local function Paint()
		if state then
			pill.Text = "ON"
			pill.BackgroundColor3 = Config.ThemeColor
			pill.TextColor3 = Color3.new(1, 1, 1)
			st.Color = Config.ThemeColor
			st.Transparency = 0.35
		else
			pill.Text = "OFF"
			pill.BackgroundColor3 = Color3.fromRGB(52, 54, 70)
			pill.TextColor3 = Color3.fromRGB(205, 208, 225)
			st.Color = Color3.new(1, 1, 1)
			st.Transparency = 0.86
		end
	end
	Paint()

	row.MouseButton1Click:Connect(function()
		state = not state
		Paint()
		onChanged(state)
	end)
end

local function MakeCycle(label, options, startIdx, onChanged)
	local idx = startIdx or 1
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 40)
	btn.BackgroundColor3 = Color3.fromRGB(27, 28, 38)
	btn.BackgroundTransparency = 0.18
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.ZIndex = 208
	btn.Parent = Scroll
	Corner(btn, 11)
	Stroke(btn, Config.ThemeColor, 1, 0.65)

	local function Refresh()
		btn.Text = label .. ":  " .. tostring(options[idx])
	end
	Refresh()

	btn.MouseButton1Click:Connect(function()
		idx = (idx % #options) + 1
		Refresh()
		onChanged(options[idx])
	end)
end

MakeToggle("Aimbot Lock (Hold RMB Only)", false, function(v)
	SetAimbotEnabled(v)
end)

MakeToggle("Through Walls (Wall Lock)", not Config.WallCheck, function(v)
	Config.WallCheck = not v
	LockedTarget = nil
end)

MakeToggle("Anchor Body To Camera", Config.AnchorBodyToCam, function(v)
	Config.AnchorBodyToCam = v
	if not v then
		CleanupAnchor(LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
	end
end)

MakeToggle("FPS Mouse Assist", Config.MouseAssist, function(v)
	Config.MouseAssist = v
end)

MakeCycle("Assist Strength", { 0.25, 0.45, 0.65, 0.85 }, 2, function(v)
	Config.MouseAssistStrength = v
end)

MakeToggle("FOV Circle", false, function(v)
	Config.FOVEnabled = v
end)

MakeToggle("Team Check", Config.TeamCheck, function(v)
	Config.TeamCheck = v
end)

MakeCycle("Aim Part", { "Head", "HumanoidRootPart" }, 1, function(v)
	Config.AimPart = v
end)

MakeCycle("FOV Size", { 320, 600, 1500, 9999 }, 4, function(v)
	Config.FOVRadius = v
end)

MakeCycle("Smoothness", { 0, 0.15, 0.3, 0.5 }, 2, function(v)
	Config.Smoothness = v
end)

MakeToggle("ESP Highlights (Stable)", false, function(v)
	Config.ESPEnabled = v
	if not v then ClearESP() end
end)

MakeToggle("Fly Mode (WASD + Space/Ctrl)", false, function(v)
	Config.FlyEnabled = v
end)

local ColorBtn = Instance.new("TextButton")
ColorBtn.Size = UDim2.new(1, -6, 0, 40)
ColorBtn.BackgroundColor3 = Config.ThemeColor
ColorBtn.Text = "Random Accent Color"
ColorBtn.TextColor3 = Color3.new(1, 1, 1)
ColorBtn.Font = Enum.Font.GothamBold
ColorBtn.TextSize = 13
ColorBtn.ZIndex = 208
ColorBtn.Parent = Scroll
Corner(ColorBtn, 11)

ColorBtn.MouseButton1Click:Connect(function()
	Config.ThemeColor = Color3.fromHSV(math.random(), 0.85, 1)
	ColorBtn.BackgroundColor3 = Config.ThemeColor
	for _, s in ipairs(AccentTargets) do
		if s and s.Parent then s.Color = Config.ThemeColor end
	end
end)

-- ====================================================
-- [ 6. FLICKER-FREE ESP ]
-- ====================================================
local function GetESPContainer()
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then
		local okTest = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = core
			f:Destroy()
		end)
		if okTest then return core end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local ESPContainer = GetESPContainer()

local function SyncESP()
	if not Config.ESPEnabled then
		ClearESP()
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local valid = IsAlive(plr)
			local hl = Highlights[plr]

			if valid then
				local char = plr.Character
				if not hl or not hl.Parent then
					hl = Instance.new("Highlight")
					hl.Name = "PP_ESP_" .. plr.UserId
					hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					hl.FillTransparency = 0.65
					hl.OutlineColor = Color3.new(1, 1, 1)
					hl.OutlineTransparency = 0.1
					pcall(function() hl.Parent = ESPContainer end)
					Highlights[plr] = hl
				end
				if hl.Adornee ~= char then
					hl.Adornee = char
				end
				hl.FillColor = Config.ThemeColor
				hl.Enabled = true
			elseif hl then
				hl.Enabled = false
				hl.Adornee = nil
			end
		end
	end
end

Players.PlayerRemoving:Connect(function(plr)
	if Highlights[plr] then
		pcall(function() Highlights[plr]:Destroy() end)
		Highlights[plr] = nil
	end
end)

-- ====================================================
-- [ 7. MAIN LOOP ]
-- ====================================================
local lastESP = 0

RenderConn = RunService.RenderStepped:Connect(function(dt)
	local cam = GetCamera()
	local origin = GetAimOrigin()

	if FOVCircle then
		pcall(function()
			FOVCircle.Visible = Config.FOVEnabled and ScreenGui.Parent ~= nil
			FOVCircle.Position = origin
			FOVCircle.Radius = math.min(Config.FOVRadius, 900)
			FOVCircle.Color = Config.ThemeColor
		end)
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")

	-- Fly
	if Config.FlyEnabled and cam and hrp and hum and hum.Health > 0 then
		local bv = hrp:FindFirstChild("PP_FlyVel") or Instance.new("BodyVelocity")
		bv.Name = "PP_FlyVel"
		bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		bv.Parent = hrp

		local bg = hrp:FindFirstChild("PP_FlyGyro") or Instance.new("BodyGyro")
		bg.Name = "PP_FlyGyro"
		bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
		bg.P = 9000
		bg.Parent = hrp

		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

		bv.Velocity = (dir.Magnitude > 0) and (dir.Unit * Config.FlySpeed) or Vector3.zero
		bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z))
	else
		CleanupFly(hrp)
	end

	-- Aimbot (يمسك ورا الحيط + يثبّت دوران الجسم مع الكاميرا بـ BodyGyro وقت RMB فقط)
	local holdingAim = UserInputService:IsMouseButtonPressed(Config.HoldButton)
	if Config.AimEnabled and holdingAim and cam then
		if hum and SavedAutoRotate == nil then
			SavedAutoRotate = hum.AutoRotate
			hum.AutoRotate = false
		end

		if LockedTarget then
			local part = GetAimPart(LockedTarget.Character)
			if not IsAlive(LockedTarget) or not part or (Config.WallCheck and not IsVisible(cam.CFrame.Position, part, LockedTarget.Character)) then
				LockedTarget = nil
			end
		end
		if not LockedTarget then
			LockedTarget = PickBestTarget()
		end
		if LockedTarget then
			local part = GetAimPart(LockedTarget.Character)
			if part then
				local targetCF = CFrame.lookAt(cam.CFrame.Position, part.Position)
				if Config.Smoothness > 0 then
					local alpha = math.clamp(1 - math.exp(-dt * (24 / (Config.Smoothness * 10 + 1))), 0.16, 1)
					cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
				else
					cam.CFrame = targetCF
				end

				if Config.AnchorBodyToCam and hrp then
					local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
					if flat.Magnitude > 1e-3 then
						local gyro = hrp:FindFirstChild("PP_AimAnchorGyro") or Instance.new("BodyGyro")
						gyro.Name = "PP_AimAnchorGyro"
						gyro.MaxTorque = Vector3.new(0, 1e6, 0)
						gyro.P = 18000
						gyro.D = 1200
						gyro.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit)
						gyro.Parent = hrp
					end
				end

				if Config.MouseAssist then
					local sp, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and sp.Z > 0 then
						local dx = (sp.X - origin.X) * Config.MouseAssistStrength
						local dy = (sp.Y - origin.Y) * Config.MouseAssistStrength
						if math.abs(dx) > 1 or math.abs(dy) > 1 then
							pcall(function()
								if mousemoverel then
									mousemoverel(dx, dy)
								elseif mouse_event then
									mouse_event(1, dx, dy, 0, 0)
								end
							end)
						end
					end
				end
			end
		end
	else
		LockedTarget = nil
		CleanupAnchor(hrp)
	end

	if tick() - lastESP >= 0.25 then
		lastESP = tick()
		SyncESP()
	end
end)

print("PhoenixPrime V6.9 loaded (Anchor Wall-Lock).")
