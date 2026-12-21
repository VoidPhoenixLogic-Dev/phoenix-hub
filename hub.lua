local Players = game:GetService("Players")

local Scripts = {
	{
		Name = "Run Phoenix",
		Color = Color3.fromRGB(255, 55, 85),
		Url = "https://raw.githubusercontent.com/VoidPhoenixLogic-Dev/phoenix-hub/main/phoenix.lua",
	},
	
	{
		Name = "Run Admin",
		Color = Color3.fromRGB(55, 145, 255),
		Url = "https://raw.githubusercontent.com/VoidPhoenixLogic-Dev/phoenix-hub/main/Admin.lua"
	},

	{
		Name = "Run Speed",
		Color = Color3.fromRGB(95, 145, 255),
		Url = "https://raw.githubusercontent.com/VoidPhoenixLogic-Dev/phoenix-hub/main/Speed.lua"
	},
	
	-- زوّد أي سكربت جديد بنفس الشكل هنا
}

local function RunRemote(url, name)
	local ok, err = pcall(function()
		local code = game:HttpGet(url)
		local fn = loadstring(code)
		if type(fn) ~= "function" then
			error("الكود مش صالح للتشغيل")
		end
		fn()
	end)
	if not ok then
		warn("فشل تشغيل " .. tostring(name) .. ": " .. tostring(err))
	end
end

local player = Players.LocalPlayer
local parent = (type(gethui) == "function" and gethui()) or player:WaitForChild("PlayerGui")

local old = parent:FindFirstChild("SimpleHub_UI")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "SimpleHub_UI"
sg.ResetOnSpawn = false
sg.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 56 + (#Scripts * 52))
frame.Position = UDim2.new(0.5, -130, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
frame.Active = true
frame.Draggable = true
frame.Parent = sg

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = frame

for _, item in ipairs(Scripts) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 44)
	btn.BackgroundColor3 = item.Color or Color3.fromRGB(255, 55, 85)
	btn.Text = item.Name
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.Parent = frame

	btn.MouseButton1Click:Connect(function()
		RunRemote(item.Url, item.Name)
		sg:Destroy()
	end)
end
