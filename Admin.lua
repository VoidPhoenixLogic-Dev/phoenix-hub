-- ==============================================================================
-- //                   MB ADMIN - ULTIMATE FINAL EDITION (v4.0)                //
-- //      Full Mobil Destekli Akıllı Uçuş + Canlı Dönen Gradient + IY Paketi    //
-- ==============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Prefix = ";"

-- ==============================================================================
-- // 1. BUZLU CAM (BLUR) KATMANI
-- ==============================================================================
local Blur = Lighting:FindFirstChild("MB_MasterBlur")
if not Blur then
    Blur = Instance.new("BlurEffect")
    Blur.Name = "MB_MasterBlur"
    Blur.Size = 0
    Blur.Parent = Lighting
end

local function setBlur(active)
    TweenService:Create(Blur, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = active and 20 or 0
    }):Play()
end

-- ==============================================================================
-- // 2. EKRAN GUI
-- ==============================================================================
local oldUI = CoreGui:FindFirstChild("MB_FinalUI") or LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("MB_FinalUI")
if oldUI then oldUI:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MB_FinalUI"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- ==============================================================================
-- // 3. MOBİLDE PARMAKLA SÜRÜKLENEBİLİR FLOATING BUTON
-- ==============================================================================
local OpenButton = Instance.new("TextButton", ScreenGui)
OpenButton.Size = UDim2.new(0, 52, 0, 52)
OpenButton.Position = UDim2.new(0, 16, 0.45, 0)
OpenButton.BackgroundTransparency = 1
OpenButton.Text = ""

local BtnBg = Instance.new("Frame", OpenButton)
BtnBg.Size = UDim2.new(1, 0, 1, 0)
BtnBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
BtnBg.BorderSizePixel = 0
BtnBg.ZIndex = 1
Instance.new("UICorner", BtnBg).CornerRadius = UDim.new(1, 0)

local BtnGradient = Instance.new("UIGradient", BtnBg)
BtnGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(8, 25, 65)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 140, 255)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(0, 255, 255))
})

local BtnStroke = Instance.new("UIStroke", BtnBg)
BtnStroke.Thickness = 2.4
BtnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local BtnStrokeGrad = Instance.new("UIGradient", BtnStroke)
BtnStrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 50, 255)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(0, 180, 255))
})

local BtnLabel = Instance.new("TextLabel", OpenButton)
BtnLabel.Size = UDim2.new(1, 0, 1, 0)
BtnLabel.BackgroundTransparency = 1
BtnLabel.Font = Enum.Font.GothamBold
BtnLabel.Text = "MB"
BtnLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
BtnLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 20)
BtnLabel.TextStrokeTransparency = 0.3
BtnLabel.TextSize = 18
BtnLabel.ZIndex = 2

-- Parmakla Sürükleme Motoru
local dragging = false
local dragStart, startPos
local dragMoved = false

OpenButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragMoved = false
        dragStart = input.Position
        startPos = OpenButton.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then
            dragMoved = true
            OpenButton.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end
end)

-- ==============================================================================
-- // 4. COMMAND BAR & YAZARKEN CANLI YANAN METİN
-- ==============================================================================
local BarFrame = Instance.new("Frame", ScreenGui)
BarFrame.Size = UDim2.new(0.9, 0, 0, 48)
local MaxConstraint = Instance.new("UISizeConstraint", BarFrame)
MaxConstraint.MaxSize = Vector2.new(460, 48)

BarFrame.Position = UDim2.new(0.5, -230, 1, 80)
BarFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
BarFrame.BackgroundTransparency = 0.08
BarFrame.BorderSizePixel = 0
Instance.new("UICorner", BarFrame).CornerRadius = UDim.new(0, 12)

-- Renk Paletleri
local BarColorsNormal = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(15, 12, 28)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 18, 45)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(12, 10, 22))
})
local BarColorsCommand = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(8, 22, 45)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 40, 75)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(5, 18, 35))
})

local StrokeColorsNormal = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(160, 60, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 40, 200)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(190, 80, 255))
})
local StrokeColorsCommand = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 120, 255)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(100, 230, 255))
})

local InputColorsNormal = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(240, 240, 255)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(200, 200, 220))
})
local InputColorsCommand = ColorSequence.new({
    ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 150, 255)),
    ColorSequenceKeypoint.new(1.0, Color3.fromRGB(80, 220, 255))
})

local BarBgGrad = Instance.new("UIGradient", BarFrame)
BarBgGrad.Color = BarColorsNormal

local BarStroke = Instance.new("UIStroke", BarFrame)
BarStroke.Thickness = 2
local BarStrokeGrad = Instance.new("UIGradient", BarStroke)
BarStrokeGrad.Color = StrokeColorsNormal

local ModeIndicator = Instance.new("TextLabel", BarFrame)
ModeIndicator.Size = UDim2.new(0, 45, 1, 0)
ModeIndicator.Position = UDim2.new(0, 8, 0, 0)
ModeIndicator.BackgroundTransparency = 1
ModeIndicator.Font = Enum.Font.GothamBold
ModeIndicator.Text = "MB"
ModeIndicator.TextColor3 = Color3.fromRGB(255, 255, 255)
ModeIndicator.TextSize = 14

local TextGrad = Instance.new("UIGradient", ModeIndicator)
TextGrad.Color = StrokeColorsNormal

local CmdBox = Instance.new("TextBox", BarFrame)
CmdBox.Size = UDim2.new(1, -95, 1, 0)
CmdBox.Position = UDim2.new(0, 52, 0, 0)
CmdBox.BackgroundTransparency = 1
CmdBox.Font = Enum.Font.GothamBold
CmdBox.PlaceholderText = "';' yazınca yazı mavi gradient olur amk..."
CmdBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 140)
CmdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
CmdBox.TextSize = 15
CmdBox.ClearTextOnFocus = false
CmdBox.TextXAlignment = Enum.TextXAlignment.Left

-- Metnin Kendi Üzerine Canlı Gradient
local BoxTextGrad = Instance.new("UIGradient", CmdBox)
BoxTextGrad.Color = InputColorsNormal

-- Kutusuz Minimalist Yukarı Ok (↑)
local SendBtn = Instance.new("TextButton", BarFrame)
SendBtn.Size = UDim2.new(0, 36, 0, 36)
SendBtn.Position = UDim2.new(1, -40, 0.5, -18)
SendBtn.BackgroundTransparency = 1
SendBtn.BorderSizePixel = 0
SendBtn.Font = Enum.Font.GothamBold
SendBtn.Text = "↑"
SendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SendBtn.TextSize = 24

local SendBtnGrad = Instance.new("UIGradient", SendBtn)
SendBtnGrad.Color = StrokeColorsNormal

-- ==============================================================================
-- // 5. CANLI DÖNÜŞ VE REAKTİF RENK DEĞİŞİMİ
-- ==============================================================================
local rot = 0
RunService.RenderStepped:Connect(function(dt)
    rot = (rot + dt * 80) % 360
    BtnGradient.Rotation = rot
    BtnStrokeGrad.Rotation = (rot + 90) % 360
    BarBgGrad.Rotation = (rot * 0.5) % 360
    BarStrokeGrad.Rotation = rot
    TextGrad.Rotation = rot
    SendBtnGrad.Rotation = rot
    BoxTextGrad.Rotation = rot
end)

-- Metin Kutusu Dinleyicisi (Yazarken Anında Mavi Fırtına)
CmdBox:GetPropertyChangedSignal("Text"):Connect(function()
    local text = CmdBox.Text
    local isCommand = text:sub(1, 1) == Prefix

    if isCommand then
        BarBgGrad.Color = BarColorsCommand
        BarStrokeGrad.Color = StrokeColorsCommand
        TextGrad.Color = StrokeColorsCommand
        SendBtnGrad.Color = StrokeColorsCommand
        BoxTextGrad.Color = InputColorsCommand
        ModeIndicator.Text = "CMD"
    else
        BarBgGrad.Color = BarColorsNormal
        BarStrokeGrad.Color = StrokeColorsNormal
        TextGrad.Color = StrokeColorsNormal
        SendBtnGrad.Color = StrokeColorsNormal
        BoxTextGrad.Color = InputColorsNormal
        ModeIndicator.Text = "MB"
    end
end)

-- ==============================================================================
-- // 6. AÇILMA / KAPANMA
-- ==============================================================================
local isOpen = false

local function toggleBar(state)
    isOpen = state
    setBlur(isOpen)
    local targetPos = isOpen and UDim2.new(0.5, -BarFrame.AbsoluteSize.X / 2, 1, -75) or UDim2.new(0.5, -BarFrame.AbsoluteSize.X / 2, 1, 80)
    BarFrame:TweenPosition(targetPos, isOpen and Enum.EasingDirection.Out or Enum.EasingDirection.In, Enum.EasingStyle.Quart, 0.35, true)

    if isOpen then
        task.wait(0.05)
        CmdBox:CaptureFocus()
    else
        CmdBox:ReleaseFocus()
    end
end

OpenButton.MouseButton1Click:Connect(function()
    if not dragMoved then
        toggleBar(not isOpen)
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Backquote or input.KeyCode == Enum.KeyCode.F2 then
        toggleBar(not isOpen)
    end
end)

-- ==============================================================================
-- // 7. YARDIMCI OYUNCU FONKSİYONLARI
-- ==============================================================================
local function getCharacter() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end
local function getHumanoid() local c = getCharacter() return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot() local c = getCharacter() return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso")) end
local function findPlayer(name)
    if not name or name == "" then return nil end
    name = name:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and (p.Name:lower():sub(1, #name) == name or p.DisplayName:lower():sub(1, #name) == name) then
            return p
        end
    end
    return nil
end

-- ==============================================================================
-- // 8. KOMUTLAR & MOBİL UYUMLU AKILLI UÇUŞ
-- ==============================================================================
local Commands = {}
local States = { Noclip = false, Flying = false, InfJump = false, ClickTp = false }
local flySpeed = 50
local flyBV, flyBG
local spinBV
local antiFlingActive = false

-- [KUSURSUZ MOBİL & PC UYUMLU SMART FLY]
Commands["fly"] = function(args)
    if States.Flying then return end
    States.Flying = true
    flySpeed = tonumber(args[1]) or 50

    local root = getRoot()
    local hum = getHumanoid()
    if not root or not hum then return end

    hum.PlatformStand = true

    flyBV = Instance.new("BodyVelocity", root)
    flyBV.Velocity = Vector3.zero
    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)

    flyBG = Instance.new("BodyGyro", root)
    flyBG.CFrame = root.CFrame
    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyBG.P = 9e4

    task.spawn(function()
        while States.Flying and root and hum and flyBV and flyBG do
            local moveDir = Vector3.zero

            if hum.MoveDirection.Magnitude > 0 then
                local flatLook = Vector3.new(Camera.CFrame.LookVector.X, 0, Camera.CFrame.LookVector.Z).Unit
                local flatRight = Vector3.new(Camera.CFrame.RightVector.X, 0, Camera.CFrame.RightVector.Z).Unit

                local forwardAmount = hum.MoveDirection:Dot(flatLook)
                local rightAmount = hum.MoveDirection:Dot(flatRight)

                moveDir = (Camera.CFrame.LookVector * forwardAmount) + (Camera.CFrame.RightVector * rightAmount)
                if moveDir.Magnitude > 0 then
                    moveDir = moveDir.Unit
                end
            end

            flyBV.Velocity = moveDir * flySpeed
            flyBG.CFrame = Camera.CFrame
            task.wait()
        end
    end)
end

Commands["unfly"] = function()
    States.Flying = false
    local hum = getHumanoid()
    if hum then hum.PlatformStand = false end
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
end

-- [TEMEL HAREKET]
Commands["speed"] = function(args) local h = getHumanoid() if h then h.WalkSpeed = tonumber(args[1]) or 16 end end
Commands["jump"] = function(args) local h = getHumanoid() if h then h.UseJumpPower = true h.JumpPower = tonumber(args[1]) or 50 end end
Commands["noclip"] = function() States.Noclip = true end
Commands["clip"] = function() States.Noclip = false end
Commands["infjump"] = function() States.InfJump = not States.InfJump end
Commands["clicktp"] = function() States.ClickTp = not States.ClickTp end

-- [TROLL & COMBAT]
Commands["fling"] = function(args)
    local target = findPlayer(args[1] or "")
    local root = getRoot()
    if not target or not target.Character or not root then return end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart") or target.Character:FindFirstChild("Torso")
    if not tRoot then return end

    local bav = Instance.new("BodyAngularVelocity", root)
    bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bav.AngularVelocity = Vector3.new(99999, 99999, 99999)

    local flingActive = true
    task.spawn(function()
        local t0 = tick()
        while flingActive and (tick() - t0 < 2.5) and tRoot and root do
            root.CFrame = tRoot.CFrame * CFrame.new(math.random(-1, 1), 0, math.random(-1, 1))
            task.wait()
        end
        bav:Destroy()
    end)
end

Commands["antifling"] = function()
    antiFlingActive = not antiFlingActive
    if antiFlingActive then
        RunService.Stepped:Connect(function()
            if antiFlingActive then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        for _, part in ipairs(p.Character:GetDescendants()) do
                            if part:IsA("BasePart") then part.CanCollide = false end
                        end
                    end
                end
            end
        end)
    end
end

Commands["invis"] = function()
    local char = getCharacter()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("Decal") then part.Transparency = 1 end
    end
end

Commands["vis"] = function()
    local char = getCharacter()
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Transparency = 0
        elseif part:IsA("Decal") then
            part.Transparency = 0
        end
    end
end

Commands["spin"] = function(args)
    local root = getRoot()
    if not root then return end
    local spd = tonumber(args[1]) or 30
    if spinBV then spinBV:Destroy() end
    spinBV = Instance.new("BodyAngularVelocity", root)
    spinBV.MaxTorque = Vector3.new(0, math.huge, 0)
    spinBV.AngularVelocity = Vector3.new(0, spd, 0)
end

Commands["unspin"] = function()
    if spinBV then spinBV:Destroy() end
end

-- [GÖRSEL & EXPLOIT ARAÇLARI]
Commands["esp"] = function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and not p.Character:FindFirstChild("MB_HL") then
            local hl = Instance.new("Highlight", p.Character)
            hl.Name = "MB_HL"
            hl.FillColor = Color3.fromRGB(0, 229, 255)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        end
    end
end

Commands["unesp"] = function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and p.Character:FindFirstChild("MB_HL") then
            p.Character.MB_HL:Destroy()
        end
    end
end

Commands["fb"] = function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
end

Commands["btools"] = function()
    for i = 1, 4 do
        local t = Instance.new("HopperBin")
        t.BinType = i
        t.Parent = LocalPlayer.Backpack
    end
end

Commands["dex"] = function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Babyhamsta/RBLX_Scripts/main/Universal/BypassedDarkDexV3.lua"))()
end

Commands["rspy"] = function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/exxtremestuffs/SimpleSpy/master/source.lua"))()
end

-- [TELEPORT & SUNUCU]
Commands["tp"] = function(args)
    local target = findPlayer(args[1])
    local root = getRoot()
    if target and target.Character and root then
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart") or target.Character:FindFirstChild("Torso")
        if tRoot then root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end
    end
end

Commands["view"] = function(args)
    local t = findPlayer(args[1] or "")
    if t and t.Character and t.Character:FindFirstChildOfClass("Humanoid") then
        Camera.CameraSubject = t.Character:FindFirstChildOfClass("Humanoid")
    end
end

Commands["unview"] = function()
    local h = getHumanoid()
    if h then Camera.CameraSubject = h end
end

Commands["rj"] = function()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end

Commands["shop"] = function()
    local placeId = game.PlaceId
    local serversUrl = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
    local success, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(serversUrl))
    end)
    if success and result and result.data then
        for _, s in ipairs(result.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(placeId, s.id, LocalPlayer)
                break
            end
        end
    end
end
Commands["serverhop"] = Commands["shop"]

-- ==============================================================================
-- // 9. KOMUT ÇALIŞTIRICI & SİSTEM BAĞLANTILARI
-- ==============================================================================
local function executeText(text)
    if not text or text == "" then return end
    if text:sub(1, #Prefix) == Prefix then text = text:sub(#Prefix + 1) end

    local args = {}
    for word in text:gmatch("%S+") do table.insert(args, word) end

    local cmd = table.remove(args, 1)
    if cmd and Commands[cmd:lower()] then
        pcall(function() Commands[cmd:lower()](args) end)
    end
end

SendBtn.MouseButton1Click:Connect(function()
    executeText(CmdBox.Text)
    CmdBox.Text = ""
    toggleBar(false)
end)

CmdBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        executeText(CmdBox.Text)
        CmdBox.Text = ""
        toggleBar(false)
    end
end)

RunService.Stepped:Connect(function()
    if States.Noclip then
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if States.InfJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed or not States.ClickTp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        local m = LocalPlayer:GetMouse()
        local r = getRoot()
        if r and m.Hit then r.CFrame = CFrame.new(m.Hit.Position + Vector3.new(0, 3, 0)) end
    end
end)

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.MessageReceived:Connect(function(msg)
        if msg.TextSource and msg.TextSource.UserId == LocalPlayer.UserId then
            executeText(msg.Text)
        end
    end)
else
    LocalPlayer.Chatted:Connect(function(msg) executeText(msg) end)
end

print("MB Admin Final v4.0 Yüklendi! PC & Mobil Tam Uyumlu amk!")
