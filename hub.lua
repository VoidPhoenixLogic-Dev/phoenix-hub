local Players = game:GetService("Players")

local Scripts = {
	Phoenix = "https://raw.githubusercontent.com/VoidPhoenixLogic-Dev/phoenix-hub/main/phoenix.lua",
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
frame.Size = UDim2.new(0, 240, 0, 120)
frame.Position = UDim2.new(0.5, -120, 0.5, -60)
frame.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
frame.Active = true
frame.Draggable = true
frame.Parent = sg

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -20, 0, 44)
btn.Position = UDim2.new(0, 10, 0.5, -22)
btn.BackgroundColor3 = Color3.fromRGB(255, 55, 85)
btn.Text = "Run Phoenix"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 14
btn.Parent = frame

btn.MouseButton1Click:Connect(function()
	RunRemote(Scripts.Phoenix, "Phoenix")
	sg:Destroy()
end)
