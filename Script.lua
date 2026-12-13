local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function getCamera()
	return workspace.CurrentCamera
end

local function safeDisconnect(key, connTable)
	if connTable[key] then
		pcall(function()
			connTable[key]:Disconnect()
		end)
		connTable[key] = nil
	end
end

if PlayerGui:FindFirstChild("U4erDev_U2_Hub") then
	PlayerGui.U4erDev_U2_Hub:Destroy()
end
if getgenv and getgenv().U2_Cleanup then
	pcall(getgenv().U2_Cleanup)
end

local State = {
	Fly = false,
	FlySpeed = 50,
	InfJump = false,
	InfSpeed = false,
	WalkSpeed = 50,
	Noclip = false,
	CyanESP = false,
	TapTeleport = false,
	Shiftlock = false,
	Invisible = false,
	Freecam = false,
	AdvancedESP = false,
	MusicOn = false,
	ViewingPlayer = false,
	FakeAdmin = false,
	SavedSpawn = nil,
	HitboxOn = false,
	HitboxSize = 10,
	ServerInfoOn = false,
}

local Connections = {}
local ESPObjects = {}
local AdvESPObjects = {}
local SavedOriginalPos = nil
local FreecamCFrame = nil
local FreecamSpeed = 60
local ViewIndex = 1
local FakeTagGui = nil
local InfoFrame = nil

local function getCharacter()
	return LocalPlayer.Character
end

local function getHumanoid()
	local char = getCharacter()
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
	local char = getCharacter()
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function restoreCameraToPlayer()
	pcall(function()
		local cam = getCamera()
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local hum = getHumanoid()
			if hum then
				cam.CameraSubject = hum
			end
		end
	end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "U4erDev_U2_Hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MiniButton = Instance.new("TextButton")
MiniButton.Name = "MiniToggle"
MiniButton.Size = UDim2.new(0, 56, 0, 56)
MiniButton.Position = UDim2.new(0, 20, 0.5, -28)
MiniButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MiniButton.BorderColor3 = Color3.fromRGB(65, 65, 65)
MiniButton.BorderSizePixel = 1
MiniButton.Text = "U2"
MiniButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MiniButton.TextScaled = true
MiniButton.Font = Enum.GothamBold
MiniButton.Visible = false
MiniButton.Active = true
MiniButton.Draggable = true
MiniButton.Parent = ScreenGui

local MiniCorner = Instance.new("UICorner")
MiniCorner.CornerRadius = UDim.new(0, 8)
MiniCorner.Parent = MiniButton

local MainFrame = Instance.new("Frame")
MainFrame.Name = "Homepage"
MainFrame.Size = UDim2.new(0, 440, 0, 460)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -230)
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MainFrame.BorderColor3 = Color3.fromRGB(50, 50, 50)
MainFrame.BorderSizePixel = 1
MainFrame.Visible = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local CloseXButton = Instance.new("TextButton")
CloseXButton.Name = "CloseX"
CloseXButton.Size = UDim2.new(0, 54, 0, 54)
CloseXButton.Position = UDim2.new(1, -62, 0, 8)
CloseXButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
CloseXButton.BorderColor3 = Color3.fromRGB(90, 90, 90)
CloseXButton.BorderSizePixel = 1
CloseXButton.Text = "X"
CloseXButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseXButton.TextSize = 32
CloseXButton.Font = Enum.GothamBlack
CloseXButton.Parent = MainFrame

local XCorner = Instance.new("UICorner")
XCorner.CornerRadius = UDim.new(0, 8)
XCorner.Parent = CloseXButton

local WelcomeLabel = Instance.new("TextLabel")
WelcomeLabel.Name = "WelcomeLabel"
WelcomeLabel.Size = UDim2.new(0, 260, 0, 26)
WelcomeLabel.Position = UDim2.new(1, -268, 0, 66)
WelcomeLabel.BackgroundTransparency = 1
WelcomeLabel.Text = "welcome back U4erDev (Dani)"
WelcomeLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
WelcomeLabel.TextSize = 13
WelcomeLabel.TextXAlignment = Enum.TextXAlignment.Right
WelcomeLabel.Font = Enum.GothamMedium
WelcomeLabel.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(0, 180, 0, 40)
TitleLabel.Position = UDim2.new(0, 16, 0, 14)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "U2 HUB"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 24
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Font = Enum.GothamBold
TitleLabel.Parent = MainFrame

local ScrollList = Instance.new("ScrollingFrame")
ScrollList.Name = "AbilityList"
ScrollList.Size = UDim2.new(1, -24, 1, -106)
ScrollList.Position = UDim2.new(0, 12, 0, 96)
ScrollList.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
ScrollList.BorderColor3 = Color3.fromRGB(35, 35, 35)
ScrollList.BorderSizePixel = 1
ScrollList.ScrollBarThickness = 5
ScrollList.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollList.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollList.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 8)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ScrollList

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 8)
ListPadding.PaddingBottom = UDim.new(0, 8)
ListPadding.PaddingLeft = UDim.new(0, 8)
ListPadding.PaddingRight = UDim.new(0, 8)
ListPadding.Parent = ScrollList

CloseXButton.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	MiniButton.Visible = true
end)

MiniButton.MouseButton1Click:Connect(function()
	MiniButton.Visible = false
	MainFrame.Visible = true
end)

local orderCounter = 0
local function nextOrder()
	orderCounter += 1
	return orderCounter
end

local function createToggleRow(nameText, onToggle)
	local row = Instance.new("Frame")
	row.Name = nameText .. "_Row"
	row.Size = UDim2.new(1, 0, 0, 42)
	row.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	row.BorderSizePixel = 0
	row.LayoutOrder = nextOrder()
	row.Parent = ScrollList

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = row

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.65, -10, 1, 0)
	label.Position = UDim2.new(0, 12, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = nameText
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.GothamSemibold
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 96, 0, 30)
	btn.Position = UDim2.new(1, -106, 0.5, -15)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	btn.Text = "OFF"
	btn.TextColor3 = Color3.fromRGB(255, 110, 110)
	btn.TextSize = 13
	btn.Font = Enum.GothamBold
	btn.Parent = row

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	local active = false
	local function setVisual(isOn)
		active = isOn
		if active then
			btn.Text = "ON"
			btn.TextColor3 = Color3.fromRGB(110, 255, 140)
			btn.BackgroundColor3 = Color3.fromRGB(25, 55, 32)
		else
			btn.Text = "OFF"
			btn.TextColor3 = Color3.fromRGB(255, 110, 110)
			btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		end
	end

	btn.MouseButton1Click:Connect(function()
		local nextState = not active
		setVisual(nextState)
		local ok, err = pcall(function()
			onToggle(nextState, setVisual)
		end)
		if not ok then
			setVisual(false)
			warn("[" .. nameText .. "] error: " .. tostring(err))
		end
	end)

	return row, setVisual
end
local function createFlyBlock()
	local container = Instance.new("Frame")
	container.Name = "FlyBlock"
	container.Size = UDim2.new(1, 0, 0, 84)
	container.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	container.BorderSizePixel = 0
	container.LayoutOrder = nextOrder()
	container.Parent = ScrollList

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 36)
	label.Position = UDim2.new(0, 12, 0, 4)
	label.BackgroundTransparency = 1
	label.Text = "Fly"
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.GothamSemibold
	label.Parent = container

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.new(0, 96, 0, 30)
	toggleBtn.Position = UDim2.new(1, -106, 0, 7)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	toggleBtn.Text = "OFF"
	toggleBtn.TextColor3 = Color3.fromRGB(255, 110, 110)
	toggleBtn.TextSize = 13
	toggleBtn.Font = Enum.GothamBold
	toggleBtn.Parent = container

	local tCorner = Instance.new("UICorner")
	tCorner.CornerRadius = UDim.new(0, 6)
	tCorner.Parent = toggleBtn

	local decBtn = Instance.new("TextButton")
	decBtn.Size = UDim2.new(0, 70, 0, 30)
	decBtn.Position = UDim2.new(0, 12, 0, 46)
	decBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	decBtn.Text = "- Speed"
	decBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	decBtn.TextSize = 13
	decBtn.Font = Enum.GothamBold
	decBtn.Parent = container

	local decCorner = Instance.new("UICorner")
	decCorner.CornerRadius = UDim.new(0, 6)
	decCorner.Parent = decBtn

	local speedDisplay = Instance.new("TextLabel")
	speedDisplay.Size = UDim2.new(0, 140, 0, 30)
	speedDisplay.Position = UDim2.new(0.5, -70, 0, 46)
	speedDisplay.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
	speedDisplay.Text = "Speed: " .. tostring(State.FlySpeed)
	speedDisplay.TextColor3 = Color3.fromRGB(120, 230, 255)
	speedDisplay.TextSize = 13
	speedDisplay.Font = Enum.GothamBold
	speedDisplay.Parent = container

	local dispCorner = Instance.new("UICorner")
	dispCorner.CornerRadius = UDim.new(0, 6)
	dispCorner.Parent = speedDisplay

	local incBtn = Instance.new("TextButton")
	incBtn.Size = UDim2.new(0, 70, 0, 30)
	incBtn.Position = UDim2.new(1, -82, 0, 46)
	incBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	incBtn.Text = "+ Speed"
	incBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	incBtn.TextSize = 13
	incBtn.Font = Enum.GothamBold
	incBtn.Parent = container

	local incCorner = Instance.new("UICorner")
	incCorner.CornerRadius = UDim.new(0, 6)
	incCorner.Parent = incBtn

	local bodyVel, bodyGyro

	local function setFlyBtnVisual(isOn)
		if isOn then
			toggleBtn.Text = "ON"
			toggleBtn.TextColor3 = Color3.fromRGB(110, 255, 140)
			toggleBtn.BackgroundColor3 = Color3.fromRGB(25, 55, 32)
		else
			toggleBtn.Text = "OFF"
			toggleBtn.TextColor3 = Color3.fromRGB(255, 110, 110)
			toggleBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
		end
	end

	local function stopFly()
		State.Fly = false
		safeDisconnect("FlyLoop", Connections)
		if bodyVel then pcall(function() bodyVel:Destroy() end) bodyVel = nil end
		if bodyGyro then pcall(function() bodyGyro:Destroy() end) bodyGyro = nil end
		local hum = getHumanoid()
		if hum then
			pcall(function() hum.PlatformStand = false end)
		end
		setFlyBtnVisual(false)
	end

	local function startFly()
		stopFly()
		local root = getRoot()
		local hum = getHumanoid()
		if not root or not hum then return end
		State.Fly = true
		pcall(function() hum.PlatformStand = true end)

		bodyVel = Instance.new("BodyVelocity")
		bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		bodyVel.Velocity = Vector3.zero
		bodyVel.Parent = root

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		bodyGyro.P = 9e4
		bodyGyro.CFrame = root.CFrame
		bodyGyro.Parent = root

		Connections.FlyLoop = RunService.RenderStepped:Connect(function()
			if not State.Fly then return end
			local r = getRoot()
			local cam = getCamera()
			if not r or not bodyVel or not bodyGyro or not cam then return end
			local moveDir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.yAxis end

			if moveDir.Magnitude > 0 then
				moveDir = moveDir.Unit
			end
			bodyVel.Velocity = moveDir * State.FlySpeed
			bodyGyro.CFrame = CFrame.lookAt(r.Position, r.Position + cam.CFrame.LookVector)
		end)

		setFlyBtnVisual(true)
	end

	toggleBtn.MouseButton1Click:Connect(function()
		if State.Fly then
			stopFly()
		else
			startFly()
		end
	end)

	decBtn.MouseButton1Click:Connect(function()
		State.FlySpeed = math.max(5, State.FlySpeed - 10)
		speedDisplay.Text = "Speed: " .. tostring(State.FlySpeed)
	end)

	incBtn.MouseButton1Click:Connect(function()
		State.FlySpeed = math.min(500, State.FlySpeed + 10)
		speedDisplay.Text = "Speed: " .. tostring(State.FlySpeed)
	end)

	return stopFly
end

local stopFlyFunc = createFlyBlock()

createToggleRow("Rejoin", function(isOn, setVisual)
	if isOn then
		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end)
		if not ok then
			warn("[Rejoin] failed: " .. tostring(err))
		end
		task.delay(1.5, function()
			if setVisual then setVisual(false) end
		end)
	end
end)
createToggleRow("Infinite Jump", function(isOn)
	State.InfJump = isOn
	safeDisconnect("InfJump", Connections)
	if isOn then
		Connections.InfJump = UserInputService.JumpRequest:Connect(function()
			if State.InfJump then
				local hum = getHumanoid()
				if hum then
					pcall(function()
						hum:ChangeState(Enum.HumanoidStateType.Jumping)
					end)
				end
			end
		end)
	end
end)

createToggleRow("Inf Speed", function(isOn)
	State.InfSpeed = isOn
	safeDisconnect("InfSpeed", Connections)
	if isOn then
		Connections.InfSpeed = RunService.Heartbeat:Connect(function()
			if State.InfSpeed then
				local hum = getHumanoid()
				if hum then
					pcall(function()
						hum.WalkSpeed = State.WalkSpeed
					end)
				end
			end
		end)
	else
		local hum = getHumanoid()
		if hum then
			pcall(function()
				hum.WalkSpeed = 16
			end)
		end
	end
end)

createToggleRow("Noclip", function(isOn)
	State.Noclip = isOn
	safeDisconnect("Noclip", Connections)
	if isOn then
		Connections.Noclip = RunService.Stepped:Connect(function()
			if State.Noclip then
				local char = getCharacter()
				if char then
					for _, part in ipairs(char:GetDescendants()) do
						if part:IsA("BasePart") then
							part.CanCollide = false
						end
					end
				end
			end
		end)
	end
end)
local function clearCyanESP()
	for _, hl in ipairs(ESPObjects) do
		if hl and hl.Parent then
			pcall(function() hl:Destroy() end)
		end
	end
	table.clear(ESPObjects)
end

local function refreshCyanESP()
	clearCyanESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			pcall(function()
				local hl = Instance.new("Highlight")
				hl.Name = "U2_CyanESP"
				hl.FillColor = Color3.fromRGB(0, 255, 255)
				hl.OutlineColor = Color3.fromRGB(0, 200, 255)
				hl.FillTransparency = 0.45
				hl.OutlineTransparency = 0
				hl.Adornee = plr.Character
				hl.Parent = plr.Character
				table.insert(ESPObjects, hl)
			end)
		end
	end
end

createToggleRow("ESP Cyan All Player", function(isOn)
	State.CyanESP = isOn
	safeDisconnect("CyanESP", Connections)
	if isOn then
		refreshCyanESP()
		Connections.CyanESP = RunService.Heartbeat:Connect(function()
			if State.CyanESP and #ESPObjects ~= math.max(0, #Players:GetPlayers() - 1) then
				refreshCyanESP()
			end
		end)
	else
		clearCyanESP()
	end
end)

createToggleRow("Teleport (Tap Screen)", function(isOn)
	State.TapTeleport = isOn
	safeDisconnect("TapTeleport", Connections)
	if isOn then
		Connections.TapTeleport = UserInputService.InputBegan:Connect(function(input, processed)
			if not State.TapTeleport or processed then return end
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				local cam = getCamera()
				local root = getRoot()
				if not cam or not root then return end
				local pos = input.Position
				local ray = cam:ViewportPointToRay(pos.X, pos.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local char = getCharacter()
				if char then
					params.FilterDescendantsInstances = {char}
				end
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
				if hit then
					root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
				end
			end
		end)
	end
end)

createToggleRow("Shiftlock", function(isOn)
	State.Shiftlock = isOn
	safeDisconnect("Shiftlock", Connections)
	if isOn then
		pcall(function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end)
		Connections.Shiftlock = RunService.RenderStepped:Connect(function()
			if not State.Shiftlock then return end
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end)
			local root = getRoot()
			local hum = getHumanoid()
			local cam = getCamera()
			if root and hum and cam then
				hum.AutoRotate = false
				local _, y, _ = cam.CFrame:ToOrientation()
				root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, y, 0)
			end
		end)
	else
		pcall(function()
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end)
		local hum = getHumanoid()
		if hum then
			pcall(function() hum.AutoRotate = true end)
		end
	end
end)
createToggleRow("Invisible", function(isOn)
	State.Invisible = isOn
	safeDisconnect("InvisLoop", Connections)
	local root = getRoot()
	local cam = getCamera()
	if isOn then
		if root then
			SavedOriginalPos = root.CFrame
			local aboveCF = cam and cam.CFrame
			root.CFrame = CFrame.new(root.Position.X, -350, root.Position.Z)
			if cam and aboveCF then
				cam.CameraType = Enum.CameraType.Scriptable
				cam.CFrame = aboveCF
			end
		end
		Connections.InvisLoop = RunService.Heartbeat:Connect(function()
			if State.Invisible then
				local r = getRoot()
				if r then
					r.CFrame = CFrame.new(r.Position.X, -350, r.Position.Z)
				end
			end
		end)
	else
		restoreCameraToPlayer()
		local r = getRoot()
		if r and SavedOriginalPos then
			r.CFrame = SavedOriginalPos
		end
	end
end)

createToggleRow("Freecam", function(isOn)
	State.Freecam = isOn
	safeDisconnect("Freecam", Connections)
	local cam = getCamera()
	if isOn then
		if not cam then return end
		FreecamCFrame = cam.CFrame
		cam.CameraType = Enum.CameraType.Scriptable
		Connections.Freecam = RunService.RenderStepped:Connect(function(dt)
			if not State.Freecam then return end
			local c = getCamera()
			if not c or not FreecamCFrame then return end
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += FreecamCFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= FreecamCFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += FreecamCFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= FreecamCFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				move += Vector3.yAxis
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				move -= Vector3.yAxis
			end
			if move.Magnitude > 0 then
				move = move.Unit
			end
			FreecamCFrame = CFrame.new(FreecamCFrame.Position + move * FreecamSpeed * dt) * FreecamCFrame.Rotation
			c.CFrame = FreecamCFrame
		end)
	else
		restoreCameraToPlayer()
	end
end)
local function clearAdvESP()
	for _, gui in ipairs(AdvESPObjects) do
		if gui and gui.Parent then
			pcall(function() gui:Destroy() end)
		end
	end
	table.clear(AdvESPObjects)
end

local function refreshAdvESP()
	clearAdvESP()
	local myRoot = getRoot()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local head = plr.Character:FindFirstChild("Head")
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if head and root then
				pcall(function()
					local bGui = Instance.new("BillboardGui")
					bGui.Name = "U2_AdvESP"
					bGui.Adornee = head
					bGui.Size = UDim2.new(0, 160, 0, 52)
					bGui.StudsOffset = Vector3.new(0, 2.5, 0)
					bGui.AlwaysOnTop = true
					bGui.Parent = PlayerGui

					local txt = Instance.new("TextLabel")
					txt.Size = UDim2.new(1, 0, 1, 0)
					txt.BackgroundTransparency = 0.4
					txt.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					txt.TextColor3 = Color3.fromRGB(255, 255, 255)
					txt.TextSize = 12
					txt.Font = Enum.GothamBold
					local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
					local hp = hum and math.floor(hum.Health) or 0
					txt.Text = string.format("%s\nHP: %d | Dist: %d", plr.Name, hp, dist)
					txt.Parent = bGui

					table.insert(AdvESPObjects, bGui)
				end)
			end
		end
	end
end

createToggleRow("Advanced ESP", function(isOn)
	State.AdvancedESP = isOn
	safeDisconnect("AdvESP", Connections)
	if isOn then
		refreshAdvESP()
		Connections.AdvESP = RunService.Heartbeat:Connect(function()
			if State.AdvancedESP then
				refreshAdvESP()
			end
		end)
	else
		clearAdvESP()
	end
end)

createToggleRow("Server Hop", function(isOn, setVisual)
	if isOn then
		task.spawn(function()
			local ok, body = pcall(function()
				local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
				return HttpService:JSONDecode(game:HttpGet(url))
			end)
			if ok and type(body) == "table" and type(body.data) == "table" then
				for _, server in ipairs(body.data) do
					if tostring(server.id) ~= tostring(game.JobId) and tonumber(server.playing) < tonumber(server.maxPlayers) then
						pcall(function()
							TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
						end)
						break
					end
				end
			else
				warn("[Server Hop] could not fetch servers.")
			end
			task.delay(1.5, function()
				if setVisual then setVisual(false) end
			end)
		end)
	end
end)

local StressSound = Instance.new("Sound")
StressSound.Name = "U2_StressReliefMusic"
StressSound.SoundId = "rbxassetid://1843554976"
StressSound.Looped = true
StressSound.Volume = 0.5
StressSound.Parent = SoundService

createToggleRow("One Music (Stress Relief)", function(isOn)
	State.MusicOn = isOn
	if isOn then
		pcall(function() StressSound:Play() end)
	else
		pcall(function() StressSound:Stop() end)
	end
end)
createToggleRow("View Player", function(isOn)
	State.ViewingPlayer = isOn
	if isOn then
		local others = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(others, p) end
		end
		if #others > 0 then
			ViewIndex = (ViewIndex % #others) + 1
			local target = others[ViewIndex]
			local tHum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
			local cam = getCamera()
			if tHum and cam then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = tHum
			end
		end
	else
		restoreCameraToPlayer()
	end
end)

local function clearFakeAdminTag()
	if FakeTagGui then
		pcall(function() FakeTagGui:Destroy() end)
		FakeTagGui = nil
	end
end

local function applyFakeAdminTag()
	clearFakeAdminTag()
	local char = getCharacter()
	local head = char and char:FindFirstChild("Head")
	if head then
		FakeTagGui = Instance.new("BillboardGui")
		FakeTagGui.Name = "U2_FakeAdminTag"
		FakeTagGui.Adornee = head
		FakeTagGui.Size = UDim2.new(0, 140, 0, 32)
		FakeTagGui.StudsOffset = Vector3.new(0, 3.2, 0)
		FakeTagGui.AlwaysOnTop = true
		FakeTagGui.Parent = PlayerGui

		local tagLbl = Instance.new("TextLabel")
		tagLbl.Size = UDim2.new(1, 0, 1, 0)
		tagLbl.BackgroundColor3 = Color3.fromRGB(140, 0, 0)
		tagLbl.Text = "[ADMIN] U4erDev"
		tagLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		tagLbl.TextSize = 13
		tagLbl.Font = Enum.GothamBlack
		tagLbl.Parent = FakeTagGui
	end
end

createToggleRow("FAKE Admin Tag", function(isOn)
	State.FakeAdmin = isOn
	if isOn then
		applyFakeAdminTag()
	else
		clearFakeAdminTag()
	end
end)

createToggleRow("Spawn Point Saver", function(isOn)
	safeDisconnect("SpawnRespawn", Connections)
	local root = getRoot()
	if isOn then
		if root then
			State.SavedSpawn = root.CFrame
		end
		Connections.SpawnRespawn = LocalPlayer.CharacterAdded:Connect(function(newChar)
			if State.SavedSpawn then
				local r = newChar:WaitForChild("HumanoidRootPart", 5)
				if r then
					task.wait(0.1)
					pcall(function() r.CFrame = State.SavedSpawn end)
				end
			end
			if State.FakeAdmin then
				task.wait(0.2)
				pcall(applyFakeAdminTag)
			end
		end)
	end
end)

createToggleRow("Hitbox", function(isOn)
	State.HitboxOn = isOn
	safeDisconnect("Hitbox", Connections)
	if isOn then
		Connections.Hitbox = RunService.Heartbeat:Connect(function()
			if not State.HitboxOn then return end
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						pcall(function()
							hrp.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
							hrp.Transparency = 0.7
							hrp.CanCollide = false
						end)
					end
				end
			end
		end)
	else
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp then
					pcall(function()
						hrp.Size = Vector3.new(2, 2, 1)
						hrp.Transparency = 1
					end)
				end
			end
		end
	end
end)

createToggleRow("Server Info", function(isOn)
	State.ServerInfoOn = isOn
	if InfoFrame then
		pcall(function() InfoFrame:Destroy() end)
		InfoFrame = nil
	end
	if isOn then
		InfoFrame = Instance.new("Frame")
		InfoFrame.Name = "U2_ServerInfo"
		InfoFrame.Size = UDim2.new(0, 230, 0, 92)
		InfoFrame.Position = UDim2.new(1, -242, 0, 16)
		InfoFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		InfoFrame.BorderColor3 = Color3.fromRGB(80, 80, 80)
		InfoFrame.BorderSizePixel = 1
		InfoFrame.Parent = ScreenGui

		local iCorner = Instance.new("UICorner")
		iCorner.CornerRadius = UDim.new(0, 8)
		iCorner.Parent = InfoFrame

		local iLabel = Instance.new("TextLabel")
		iLabel.Size = UDim2.new(1, -12, 1, -12)
		iLabel.Position = UDim2.new(0, 6, 0, 6)
		iLabel.BackgroundTransparency = 1
		iLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		iLabel.TextSize = 12
		iLabel.TextXAlignment = Enum.TextXAlignment.Left
		iLabel.TextYAlignment = Enum.TextYAlignment.Top
		iLabel.Font = Enum.GothamMedium
		iLabel.Parent = InfoFrame

		task.spawn(function()
			while State.ServerInfoOn and InfoFrame and InfoFrame.Parent do
				pcall(function()
					local pingMs = math.floor((LocalPlayer:GetNetworkPing() or 0) * 1000)
					local dt = RunService.RenderStepped:Wait()
					local fps = math.floor(1 / math.max(dt, 0.001))
					iLabel.Text = string.format(
						"PlaceId: %d\nPlayers: %d/%d\nPing: %d ms | FPS: %d",
						game.PlaceId,
						#Players:GetPlayers(),
						Players.MaxPlayers,
						pingMs,
						fps
					)
				end)
				task.wait(1)
			end
		end)
	end
end)

if getgenv then
	getgenv().U2_Cleanup = function()
		State.Fly = false
		State.InfJump = false
		State.InfSpeed = false
		State.Noclip = false
		State.CyanESP = false
		State.TapTeleport = false
		State.Shiftlock = false
		State.Invisible = false
		State.Freecam = false
		State.AdvancedESP = false
		State.MusicOn = false
		State.ViewingPlayer = false
		State.FakeAdmin = false
		State.HitboxOn = false
		State.ServerInfoOn = false
		if stopFlyFunc then stopFlyFunc() end
		for k in pairs(Connections) do
			safeDisconnect(k, Connections)
		end
		clearCyanESP()
		clearAdvESP()
		clearFakeAdminTag()
		restoreCameraToPlayer()
		pcall(function() StressSound:Stop() end)
		if ScreenGui and ScreenGui.Parent then
			ScreenGui:Destroy()
		end
	end
end
