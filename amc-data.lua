--[[
    ╔═══════════════════════════════════════════════════════════╗
    ║   🍎 APPLE'S MOD CLOSET v9.0 — ALL-DEVICE 🍎             ║
    ║   🍫 Made for SECRET STAYCATION (by ChocolateAnts)        ║
    ║   🆕 v9.0 - Ask Apple! An AI helper bot that guides you   ║
    ║      through the closet🗄️                                 ║
    ║   ⌨️ COMMAND MODE: RightShift / F2 / K · hide: RCtrl / F3 ║
    ╚═══════════════════════════════════════════════════════════╝
]]

-- ================================================================
--  🚨 ERROR WINDOW
-- ================================================================
local function showErrorWindow(errorMessage)
	pcall(function()
		local Players = game:GetService("Players")
		local LP = Players.LocalPlayer
		local parent
		pcall(function() if gethui then parent = gethui() end end)
		parent = parent or (LP and LP:FindFirstChild("PlayerGui")) or game:GetService("CoreGui")

		local gui = Instance.new("ScreenGui")
		gui.Name = "ApplesModCloset_ERROR"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 9999999
		gui.Parent = parent

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(0, 420, 0, 210)
		frame.Position = UDim2.new(0.5, -210, 0.5, -105)
		frame.BackgroundColor3 = Color3.fromRGB(45, 12, 20)
		frame.BorderSizePixel = 0
		frame.Parent = gui
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(255, 90, 90)
		st.Thickness = 1.5
		st.Transparency = 0.3
		st.Parent = frame

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -20, 0, 30)
		title.Position = UDim2.new(0, 10, 0, 10)
		title.BackgroundTransparency = 1
		title.Text = "🍎 Apple's Mod Closet — Error!"
		title.TextColor3 = Color3.fromRGB(255, 130, 130)
		title.TextSize = 20
		title.Parent = frame

		local msg = Instance.new("TextLabel")
		msg.Size = UDim2.new(1, -20, 0, 110)
		msg.Position = UDim2.new(0, 10, 0, 45)
		msg.BackgroundTransparency = 1
		msg.Text = tostring(errorMessage)
		msg.TextColor3 = Color3.fromRGB(255, 225, 225)
		msg.TextSize = 12
		msg.TextWrapped = true
		msg.TextYAlignment = Enum.TextYAlignment.Top
		msg.Parent = frame

		local copyBtn = Instance.new("TextButton")
		copyBtn.Size = UDim2.new(0, 150, 0, 32)
		copyBtn.Position = UDim2.new(0.5, -160, 1, -40)
		copyBtn.BackgroundColor3 = Color3.fromRGB(90, 60, 110)
		copyBtn.Text = "Copy error"
		copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		copyBtn.TextSize = 12
		copyBtn.Parent = frame
		Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(1, 0)
		copyBtn.MouseButton1Click:Connect(function()
			pcall(function() setclipboard(tostring(errorMessage)) end)
		end)

		local close = Instance.new("TextButton")
		close.Size = UDim2.new(0, 120, 0, 32)
		close.Position = UDim2.new(0.5, 10, 1, -40)
		close.BackgroundColor3 = Color3.fromRGB(255, 70, 80)
		close.Text = "Close"
		close.TextColor3 = Color3.fromRGB(255, 255, 255)
		close.TextSize = 14
		close.Parent = frame
		Instance.new("UICorner", close).CornerRadius = UDim.new(1, 0)
		close.MouseButton1Click:Connect(function() gui:Destroy() end)
	end)
	pcall(function()
		if type(setclipboard) == "function" then
			setclipboard("[Apple's Mod Closet error] " .. tostring(errorMessage))
		end
	end)
end

-- ================================================================
--  BOOT WRAPPER
-- ================================================================
local function boot()

-- FIX: wait for the game to finish loading before touching workspace/camera
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Players         = game:GetService("Players")
local UIS             = game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local RunService      = game:GetService("RunService")
local VirtualUser     = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService     = game:GetService("HttpService")
local Lighting        = game:GetService("Lighting")
local CAS             = game:GetService("ContextActionService") -- FIX: was missing — hotkeys were dead

-- FIX: forward declaration — serverHop() and void safety are defined
-- BEFORE notify() exists, so they must share this upvalue
local notify

local LocalPlayer = Players.LocalPlayer
local waited = 0
while not LocalPlayer and waited < 30 do
	task.wait(0.25)
	waited += 0.25
	LocalPlayer = Players.LocalPlayer
end
if not LocalPlayer then
	error("LocalPlayer never became available (still on loading screen?)")
end

local Character, RootPart, Humanoid

-- connection registry — everything gets cleaned on unload
local cleanupConns = {}
local function track(conn)
	table.insert(cleanupConns, conn)
	return conn
end

-- ================================================================
--  📱 DEVICE DETECTION
-- ================================================================
local IS_TOUCH  = UIS.TouchEnabled
local HAS_KEYS  = UIS.KeyboardEnabled
local IS_MOBILE = IS_TOUCH and not HAS_KEYS

local DEVICE_LABEL = IS_MOBILE and "📱 mobile" or (IS_TOUCH and "📱 touch + ⌨️ keys" or "🖥️ desktop")
print("[AMC] v9.0 booting for " .. LocalPlayer.Name .. " · " .. DEVICE_LABEL)

local function setFont(obj, kind)
	local f
	if kind == "head" then
		f = Enum.Font.FredokaOne
	elseif kind == "bold" then
		f = Enum.Font.GothamBold
	else
		f = Enum.Font.GothamMedium
	end
	if Font and Font.fromEnum then
		local ok = pcall(function() obj.FontFace = Font.fromEnum(f) end)
		if ok then return end
	end
	pcall(function() obj.Font = f end)
end

-- ================================================================
--  🥷 ANTI-ANTI-CHEAT
-- ================================================================
local function silenceAntiHackers()
	pcall(function()
		local starter = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts", true)
		if not starter then return end
		local s = starter:FindFirstChild("IDontLikeHackers", true)
		if s then s.Disabled = true end
	end)
	pcall(function()
		local ps = LocalPlayer:FindFirstChild("PlayerScripts")
		if not ps then return end
		local s = ps:FindFirstChild("IDontLikeHackers", true)
		if s then
			s.Disabled = true
			s:Destroy()
		end
	end)
end
silenceAntiHackers()
track(LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.5)
	silenceAntiHackers()
end))
task.spawn(function()
	for _ = 1, 20 do
		task.wait(3)
		silenceAntiHackers()
	end
end)

-- ================================================================
--  🕵️ EXECUTOR DETECTION
-- ================================================================
local EXECUTOR_NAME = "Unknown"

local function safeGenv()
	if type(getgenv) == "function" then
		local ok, g = pcall(getgenv)
		if ok and type(g) == "table" then return g end
	end
	return {}
end

local function detectExecutor()
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	if type(getexecutorname) == "function" then
		local ok, name = pcall(getexecutorname)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	local genv = safeGenv()
	local signatures = {
		{ name = "Synapse X",   test = function() return is_synapse_function ~= nil end },
		{ name = "Script-Ware", test = function() return script_ware ~= nil end },
		{ name = "Sirhurt",     test = function() return is_sirhurt_closure ~= nil end },
		{ name = "Sentinel",    test = function() return sanity_checks ~= nil end },
		{ name = "Krnl",        test = function() return genv.KRNL_LOADED ~= nil end },
		{ name = "Hydrogen",    test = function() return genv.Hydrogen ~= nil end },
		{ name = "Electron",    test = function() return genv.Electron ~= nil end },
		{ name = "Fluxus",      test = function() return genv.isfluxus ~= nil end },
		{ name = "Delta",       test = function() return genv.DeltaLoaded ~= nil or genv.isdelta ~= nil end },
		{ name = "Solara",      test = function() return genv.Solara ~= nil or genv.solara ~= nil end },
		{ name = "Wave",        test = function() return genv.WaveLoaded ~= nil or genv.wave ~= nil end },
		{ name = "Xeno",        test = function() return genv.XenoRequest ~= nil or genv.xeno ~= nil end },
	}
	for _, sig in ipairs(signatures) do
		local ok, result = pcall(sig.test)
		if ok and result == true then return sig.name end
	end
	return "Unknown"
end

do
	local okDetect, detected = pcall(detectExecutor)
	EXECUTOR_NAME = (okDetect and detected) or "Unknown"
end
print("[AMC] Executor detected: " .. EXECUTOR_NAME)

local HAS_FIRETOUCH = (typeof(firetouchinterest) == "function") or (type(firetouchinterest) == "function")
local function canFireTouch(foodPart, rootPart, state)
	if HAS_FIRETOUCH then
		pcall(firetouchinterest, foodPart, rootPart, state)
		return true
	end
	return false
end
print("[AMC] firetouchinterest: " .. (HAS_FIRETOUCH and "✅" or "❌"))

-- ===== THEME (red / charcoal) =====
local THEME = {
	G1_DARK   = Color3.fromRGB(20, 20, 20),
	G2_DARK   = Color3.fromRGB(40, 8, 8),
	G1_CARD   = Color3.fromRGB(34, 34, 34),
	G2_CARD   = Color3.fromRGB(24, 24, 24),
	G1_LIGHT  = Color3.fromRGB(46, 46, 46),
	G2_LIGHT  = Color3.fromRGB(30, 30, 30),
	A1        = Color3.fromRGB(255, 26, 26),
	A2        = Color3.fromRGB(200, 20, 20),
	A3        = Color3.fromRGB(255, 70, 70),
	P1        = Color3.fromRGB(255, 60, 60),
	P2        = Color3.fromRGB(170, 25, 25),
	B1        = Color3.fromRGB(255, 95, 95),
	B2        = Color3.fromRGB(200, 50, 50),
	GR1       = Color3.fromRGB(255, 125, 125),
	GR2       = Color3.fromRGB(215, 60, 60),
	PINK1     = Color3.fromRGB(255, 40, 40),
	PINK2     = Color3.fromRGB(160, 20, 20),
	TEXT      = Color3.fromRGB(255, 255, 255),
	TEXT_DIM  = Color3.fromRGB(130, 130, 130),
	RED       = Color3.fromRGB(255, 26, 26),
}

local function grad(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rotation or 115
	g.Parent = parent
	return g
end

-- ===== SETTINGS =====
local BASE_DELAY = 0.02
local RANDOM_DELAY_RANGE = 0.015
local RANDOM_DELAY_ENABLED = false

local function getDelay()
	if RANDOM_DELAY_ENABLED then
		return math.random() * (RANDOM_DELAY_RANGE * 2) + (BASE_DELAY - RANDOM_DELAY_RANGE)
	end
	return BASE_DELAY
end

local FOOD_NAMES = {
	"Pancake", "Waffle", "Toast", "Bread", "Baguette", "Croissant", "Donut",
	"Bagel", "Muffin", "Cinnamon Roll", "Pretzel", "French Toast", "Baumkuchen",
	"Cake", "Cupcake", "Cookie", "Macaron", "Ice Cream", "Popsicle",
	"Pudding", "Brownie", "Cheesecake", "Tart", "Chocolate", "Candy",
	"Lollipop", "Marshmallow", "Wafer", "Dango", "Taiyaki", "Daifuku",
	"Mochi", "Bingsoo", "Bingsu", "Shaved Ice", "Sundae", "Parfait",
	"Pizza", "Burger", "Hotdog", "Taco", "Sushi", "Ramen", "Noodle",
	"Sandwich", "Fries", "Popcorn", "Chicken", "Curry", "Rice", "Onigiri",
	"Dumpling", "Egg", "Samgyetang", "Gyoza", "Tempura", "Katsu",
	"Strawberry", "Cherry", "Blueberry", "Raspberry", "Watermelon",
	"Grape", "Orange", "Apple", "Banana", "Peach", "Pineapple", "Mango",
	"Kiwi", "Lemon", "Lime", "Melon", "Pear", "Plum", "Fig", "Coconut",
	"Starfruit", "Dragon Fruit", "Persimmon",
	"Carrot", "Corn", "Broccoli", "Pumpkin", "Cucumber", "Tomato",
	"Pepper", "Eggplant", "Radish", "Potato", "Onion", "Mushroom",
	"Cabbage", "Lettuce", "Avocado", "Pea", "Bok Choy", "Burdock",
	"Boba", "Milk", "Juice", "Coffee", "Tea", "Soda", "Milkshake",
	"Smoothie", "Cocoa", "Matcha", "Ramune", "Calpis", "Cola", "Float",
	"Cheese", "Butter", "Yogurt", "Honey", "Jam", "Ice Cube", "Karintou",
	"Cracker", "Biscuit", "Chips", "Senbei", "Pocky", "Konpeito",
}

-- ===== UTILITIES =====
local function getCharacter()
	Character = LocalPlayer.Character
	RootPart = Character and (Character:FindFirstChild("HumanoidRootPart") or Character.PrimaryPart)
	Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
end

local function unstickCharacter()
	getCharacter()
	if not Character then return end
	for _, part in ipairs(Character:GetDescendants()) do
		if part:IsA("BasePart") and part.Anchored then
			part.Anchored = false
		end
	end
	if Humanoid then
		pcall(function() Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, true) end)
		Humanoid.AutoRotate = true
	end
end

-- last-position memory (auto-saved on every teleport)
local lastSafeCFrame = nil

local function teleportTo(cframe, yOffset)
	getCharacter()
	if RootPart then
		lastSafeCFrame = RootPart.CFrame
		RootPart.CFrame = cframe + Vector3.new(0, yOffset or 3, 0)
		return true
	end
	return false
end

-- getFoods() cached for 2 seconds
local foodCache, foodCacheTime = nil, 0
local function getFoods()
	if foodCache and os.clock() - foodCacheTime < 2 then return foodCache end
	local foods = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		for _, foodName in ipairs(FOOD_NAMES) do
			if string.find(string.lower(obj.Name), string.lower(foodName)) then
				if obj:IsA("BasePart") then
					table.insert(foods, obj)
				elseif obj:IsA("Model") and obj.PrimaryPart then
					table.insert(foods, obj.PrimaryPart)
				end
				break
			end
		end
	end
	foodCache = foods
	foodCacheTime = os.clock()
	return foods
end

local function invalidateFoodCache()
	foodCache = nil
	foodCacheTime = 0
end

local teleportingPlayers = false
local function teleportToAllPlayers()
	if teleportingPlayers then return 0 end
	teleportingPlayers = true
	local count = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
				or player.Character.PrimaryPart
			if targetRoot then
				teleportTo(targetRoot.CFrame, 0)
				count += 1
				task.wait(getDelay())
			end
		end
	end
	teleportingPlayers = false
	return count
end

local teleportingFoods = false
local function teleportToAllFoods()
	if teleportingFoods then return end
	teleportingFoods = true
	invalidateFoodCache()
	for _, food in ipairs(getFoods()) do
		if food and food.Parent then
			teleportTo(food.CFrame)
			task.wait(getDelay())
		end
	end
	teleportingFoods = false
end

local AntiAFKConn = nil
local function setAntiAFK(state)
	if state then
		if AntiAFKConn then AntiAFKConn:Disconnect() end
		AntiAFKConn = LocalPlayer.Idled:Connect(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	elseif AntiAFKConn then
		AntiAFKConn:Disconnect()
		AntiAFKConn = nil
	end
end

local Waypoints = {}

-- ===== FOOD ESP (capped at 30 — Roblox renders max ~31 Highlights) =====
local ESPActive = false
local ESPFolder = nil
local espConn = nil
local espLastRefresh = 0
local ESP_MAX = 30

local espHighlightColors = {
	Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 160, 40),
	Color3.fromRGB(255, 230, 60), Color3.fromRGB(80, 255, 120),
	Color3.fromRGB(80, 180, 255), Color3.fromRGB(200, 100, 255),
	Color3.fromRGB(255, 120, 200),
}

local function setESP(state)
	if state and ESPActive then return end
	ESPActive = state
	if state then
		if ESPFolder then ESPFolder:Destroy() end
		ESPFolder = Instance.new("Folder")
		ESPFolder.Name = "ApplesCloset_ESP"
		ESPFolder.Parent = workspace
		espConn = RunService.Heartbeat:Connect(function()
			if ESPActive and os.clock() - espLastRefresh > 2 then
				espLastRefresh = os.clock()
				if ESPFolder then
					for _, child in ipairs(ESPFolder:GetChildren()) do child:Destroy() end
				end
				local i = 0
				for _, food in ipairs(getFoods()) do
					if i >= ESP_MAX then break end
					if food and food.Parent and ESPFolder then
						i += 1
						local highlight = Instance.new("Highlight")
						highlight.FillColor = espHighlightColors[(i % #espHighlightColors) + 1]
						highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
						highlight.FillTransparency = 0.6
						highlight.OutlineTransparency = 0
						highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						highlight.Adornee = food
						highlight.Parent = ESPFolder
					end
				end
			end
		end)
	else
		if espConn then espConn:Disconnect() espConn = nil end
		if ESPFolder then ESPFolder:Destroy() ESPFolder = nil end
	end
end

-- ===== PLAYER ESP =====
local PESPActive = false
local PESPFolder = nil
local pespConn = nil
local pespLastRefresh = 0

local function setPlayerESP(state)
	if state and PESPActive then return end
	PESPActive = state
	if state then
		if PESPFolder then PESPFolder:Destroy() end
		PESPFolder = Instance.new("Folder")
		PESPFolder.Name = "ApplesCloset_PESP"
		PESPFolder.Parent = workspace
		pespConn = RunService.Heartbeat:Connect(function()
			if PESPActive and os.clock() - pespLastRefresh > 1 then
				pespLastRefresh = os.clock()
				if PESPFolder then
					for _, c in ipairs(PESPFolder:GetChildren()) do c:Destroy() end
				end
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer and p.Character and PESPFolder and p.Character.Parent then
						if p.Character:FindFirstChild("HumanoidRootPart") then
							local hl = Instance.new("Highlight")
							hl.FillColor = Color3.fromRGB(80, 170, 255)
							hl.OutlineColor = Color3.fromRGB(255, 255, 255)
							hl.FillTransparency = 0.65
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.Adornee = p.Character
							hl.Parent = PESPFolder
						end
					end
				end
			end
		end)
	else
		if pespConn then pespConn:Disconnect() pespConn = nil end
		if PESPFolder then PESPFolder:Destroy() PESPFolder = nil end
	end
end

-- ===== JUMP =====
local JUMP_VELOCITY = 60

local function forceJump(power)
	getCharacter()
	if not RootPart then return end
	if Humanoid then
		pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.Freefall) end)
	end
	local vel = RootPart.AssemblyLinearVelocity
	RootPart.AssemblyLinearVelocity = Vector3.new(vel.X, power, vel.Z)
	pcall(function()
		RootPart:ApplyImpulse(Vector3.new(0, RootPart.AssemblyMass * power * 0.15, 0))
	end)
end

local infJumpConn = nil
local function setInfJump(state)
	if state then
		if infJumpConn then return end
		infJumpConn = UIS.JumpRequest:Connect(function()
			forceJump(JUMP_VELOCITY)
		end)
	elseif infJumpConn then
		infJumpConn:Disconnect()
		infJumpConn = nil
	end
end

-- ===== FLY =====
local flying = false
local flyConn = nil
local flyLinVel = nil
local flyAlignOri = nil
local flyAttachment = nil
local FLY_SPEED = 50

local function clearFlyBodies()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	flying = false
	if flyLinVel then flyLinVel:Destroy() flyLinVel = nil end
	if flyAlignOri then flyAlignOri:Destroy() flyAlignOri = nil end
	if flyAttachment then flyAttachment:Destroy() flyAttachment = nil end
end

local function setFly(state)
	if state then
		getCharacter()
		if not RootPart then return end
		unstickCharacter()
		getCharacter()
		if not RootPart then return end
		clearFlyBodies()
		flying = true

		flyAttachment = Instance.new("Attachment")
		flyAttachment.Name = "AMC_Attach"
		flyAttachment.Parent = RootPart

		flyLinVel = Instance.new("LinearVelocity")
		flyLinVel.Name = "AMC_LinVel"
		flyLinVel.Attachment0 = flyAttachment
		flyLinVel.MaxForce = math.huge
		flyLinVel.RelativeTo = Enum.ActuatorRelativeTo.World
		flyLinVel.VectorVelocity = Vector3.zero
		flyLinVel.Parent = RootPart

		flyAlignOri = Instance.new("AlignOrientation")
		flyAlignOri.Name = "AMC_Orient"
		flyAlignOri.Attachment0 = flyAttachment
		flyAlignOri.MaxTorque = math.huge
		flyAlignOri.Responsiveness = 200
		flyAlignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
		flyAlignOri.Parent = RootPart

		flyConn = RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera
			if not cam then return end
			getCharacter()
			if not RootPart or not flyLinVel or not flyLinVel.Parent then return end
			local move = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.Up) then move += Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.Down) then move -= Vector3.new(0, 1, 0) end
			-- FIX: mobile — drag anywhere on screen to fly
			if IS_TOUCH then
				for _, inp in ipairs(UIS:GetTouchMoves()) do
					local cam2 = workspace.CurrentCamera
					if cam2 then
						local vp = cam2.ViewportSize
						local dx = (inp.Position.X - vp.X / 2) / (vp.X / 2)
						local dy = (inp.Position.Y - vp.Y / 2) / (vp.Y / 2)
						move += cam2.CFrame.RightVector * dx
						move += (cam2.CFrame.LookVector * -dy) + Vector3.new(0, -dy * 0.3, 0)
					end
				end
			end
			if move.Magnitude > 0 then
				move = move.Unit * FLY_SPEED
			end
			flyLinVel.VectorVelocity = move
			if flyAlignOri and flyAlignOri.Parent then
				flyAlignOri.CFrame = cam.CFrame
			end
		end)
	else
		clearFlyBodies()
		getCharacter()
		if RootPart then
			local current = RootPart.AssemblyLinearVelocity
			pcall(function()
				RootPart.AssemblyLinearVelocity = Vector3.new(current.X, 0, current.Z)
			end)
		end
	end
end

-- ===== FUN =====
local spasmConn = nil
local spasmVel = nil

local function setSpasm(state)
	getCharacter()
	if state then
		if spasmConn or spasmVel then setSpasm(false) end
		getCharacter()
		if not RootPart then return end
		spasmVel = Instance.new("BodyAngularVelocity")
		spasmVel.Name = "SpasmForce"
		spasmVel.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
		spasmVel.P = 10000
		spasmVel.AngularVelocity = Vector3.new(math.random(-30, 30), math.random(-40, 40), math.random(-30, 30))
		spasmVel.Parent = RootPart

		spasmConn = RunService.Heartbeat:Connect(function()
			if spasmVel and spasmVel.Parent then
				spasmVel.AngularVelocity = Vector3.new(math.random(-40, 40), math.random(-50, 50), math.random(-40, 40))
				if math.random(1, 10) == 1 and RootPart and RootPart.Parent then
					pcall(function()
						RootPart:ApplyImpulse(Vector3.new(math.random(-5, 5), RootPart.AssemblyMass * 40, math.random(-5, 5)))
					end)
				end
			elseif spasmConn then
				spasmConn:Disconnect()
				spasmConn = nil
			end
		end)
	else
		if spasmConn then spasmConn:Disconnect() spasmConn = nil end
		if spasmVel then spasmVel:Destroy() spasmVel = nil end
	end
end

local orbitConn = nil
local orbitAngle = 0
local ORBIT_RADIUS = 8
local ORBIT_SPEED = 3

local function startOrbit(targetPlayerName, radius, speed)
	if orbitConn then orbitConn:Disconnect() end
	orbitConn = RunService.RenderStepped:Connect(function(dt)
		local target = Players:FindFirstChild(targetPlayerName)
		if not target or not target.Character then return end
		local tRoot = target.Character:FindFirstChild("HumanoidRootPart") or target.Character.PrimaryPart
		getCharacter()
		if not tRoot or not RootPart then return end
		orbitAngle = orbitAngle + (speed * dt)
		RootPart.CFrame = CFrame.new(
			tRoot.Position + Vector3.new(math.cos(orbitAngle) * radius, 3, math.sin(orbitAngle) * radius),
			tRoot.Position)
	end)
end

local function stopOrbit()
	if orbitConn then orbitConn:Disconnect() orbitConn = nil end
end

local spinConn = nil
local function setSpin(state, speed)
	if state then
		if spinConn then spinConn:Disconnect() end
		spinConn = RunService.RenderStepped:Connect(function()
			getCharacter()
			if RootPart then
				RootPart.CFrame = RootPart.CFrame * CFrame.Angles(0, math.rad(speed), 0)
			end
		end)
	else
		if spinConn then spinConn:Disconnect() spinConn = nil end
	end
end

-- noclip remembers each part's ORIGINAL CanCollide value
local noclipConn = nil
local noclipOriginals = {}

local function setNoclip(state)
	if state and noclipConn then return end
	if state then
		noclipConn = RunService.Stepped:Connect(function()
			getCharacter()
			if Character then
				for _, part in ipairs(Character:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						if noclipOriginals[part] == nil then
							noclipOriginals[part] = part.CanCollide
						end
						part.CanCollide = false
					end
				end
			end
		end)
	else
		if noclipConn then noclipConn:Disconnect() noclipConn = nil end
		for part, original in pairs(noclipOriginals) do
			if part and part.Parent then
				pcall(function() part.CanCollide = original end)
			end
		end
		table.clear(noclipOriginals)
	end
end

-- fling stops the spin when disabled
local flingConn = nil
local function setFling(state)
	if state then
		if flingConn then flingConn:Disconnect() end
		flingConn = RunService.RenderStepped:Connect(function()
			getCharacter()
			if RootPart then
				RootPart.AssemblyAngularVelocity = Vector3.new(0, 150, 0)
				if Humanoid then
					pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.Physics) end)
				end
			end
		end)
	else
		if flingConn then flingConn:Disconnect() flingConn = nil end
		getCharacter()
		if Humanoid then
			pcall(function() Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
		end
		if RootPart then
			pcall(function() RootPart.AssemblyAngularVelocity = Vector3.zero end)
		end
	end
end

-- ================================================================
--  WALK SPEED · GRAVITY · CLICK TP · VOID SAFETY · FPS BOOST · HOP
-- ================================================================
local WALK_SPEED = 16
local GRAV_DEFAULT = workspace.Gravity
local voidSafeEnabled = false
local clickTPConn = nil
local fpsBoostState = false
local fpsBoostDisabled = {}

local function setWalkSpeed(value)
	WALK_SPEED = value
	getCharacter()
	if Humanoid then
		pcall(function() Humanoid.WalkSpeed = value end)
	end
end

local function setGravity(value)
	pcall(function() workspace.Gravity = value end)
end

-- 🖱️ Click Teleport: hold Ctrl and click anywhere (desktop)
local function setClickTP(state)
	if clickTPConn then
		clickTPConn:Disconnect()
		clickTPConn = nil
	end
	if state then
		clickTPConn = UIS.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1
				and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
				local cam = workspace.CurrentCamera
				if not cam then return end
				local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y)
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				getCharacter()
				params.FilterDescendantsInstances = { Character }
				local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
				if hit then
					teleportTo(CFrame.new(hit.Position + Vector3.new(0, 4, 0)), 0)
				end
			end
		end)
	end
end

-- 🛟 Void safety: falling below Y=-60 snaps you back
task.spawn(function()
	while true do
		task.wait(1)
		if voidSafeEnabled then
			getCharacter()
			if RootPart and RootPart.Parent and RootPart.Position.Y < -60 then
				local dest = lastSafeCFrame or CFrame.new(0, 50, 0)
				teleportTo(dest, 2)
				pcall(function()
					notify("🛟 void safety", "caught you falling — teleported back!",
						Color3.fromRGB(90, 170, 255), Color3.fromRGB(90, 230, 220))
				end)
			end
		end
	end
end)

-- ⚡ FPS Boost
local function setFpsBoost(state)
	if state == fpsBoostState then return end
	fpsBoostState = state
	if state then
		fpsBoostDisabled = {}
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 1e6
			Lighting.FogStart = 1e6
		end)
		for _, eff in ipairs(Lighting:GetChildren()) do
			if eff:IsA("PostEffect") and eff.Enabled then
				eff.Enabled = false
				table.insert(fpsBoostDisabled, eff)
			end
		end
		pcall(function() workspace.Terrain.Decoration = false end)
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Trail") then
				if d.Enabled then
					d.Enabled = false
					table.insert(fpsBoostDisabled, d)
				end
			end
		end
	else
		pcall(function()
			Lighting.GlobalShadows = true
			Lighting.FogEnd = 100000
			Lighting.FogStart = 0
		end)
		pcall(function() workspace.Terrain.Decoration = true end)
		for _, eff in ipairs(fpsBoostDisabled) do
			if eff and eff.Parent then
				pcall(function() eff.Enabled = true end)
			end
		end
		table.clear(fpsBoostDisabled)
	end
end

-- 🌐 Server Hop
local function serverHop()
	task.spawn(function()
		local ok, err = pcall(function()
			local url = "https://games.roblox.com/v1/games/" .. game.PlaceId
				.. "/servers/Public?sortOrder=Asc&limit=100&excludeFullGames=true"
			local decoded = HttpService:JSONDecode(game:HttpGet(url))
			local candidates = {}
			for _, s in ipairs(decoded.data or {}) do
				if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then
					table.insert(candidates, s.id)
				end
			end
			if #candidates == 0 then
				notify("🌐 server hop", "no other servers found right now",
					Color3.fromRGB(255, 95, 95), Color3.fromRGB(200, 50, 50))
				return
			end
			local target = candidates[math.random(#candidates)]
			notify("🌐 server hop", "jumping to a new server... see you there!",
				Color3.fromRGB(255, 95, 95), Color3.fromRGB(200, 50, 50))
			task.wait(0.6)
			TeleportService:TeleportToPlaceInstance(game.PlaceId, target, LocalPlayer)
		end)
		if not ok then
			pcall(function()
				notify("🌐 server hop", "HttpGet blocked: " .. tostring(err):sub(1, 40),
					Color3.fromRGB(255, 95, 95), Color3.fromRGB(200, 50, 50))
			end)
		end
	end)
end

local function fakeChat(message)
	local sent = false
	pcall(function()
		local TCS = game:GetService("TextChatService")
		if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
			local channel = TCS.TextChannels and TCS.TextChannels:FindFirstChild("RBXGeneral")
			if channel then
				channel:SendAsync(message)
				sent = true
			end
		end
	end)
	if not sent then
		pcall(function()
			game.ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(message, "All")
		end)
	end
end

local rainActive = false

-- ================================================================
--                     MAIN
-- ================================================================

print("[AMC] Stage 1/7 — building ScreenGui...")

pcall(function()
	local old = game.CoreGui:FindFirstChild("ApplesModCloset")
	if old then old:Destroy() end
end)
pcall(function()
	local old = LocalPlayer.PlayerGui:FindFirstChild("ApplesModCloset")
	if old then old:Destroy() end
end)

local function gradFrame(parent, size, pos, c1, c2, radius)
	local f = Instance.new("Frame")
	f.Size = size
	if pos then f.Position = pos end
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BorderSizePixel = 0
	f.Parent = parent
	grad(f, c1, c2)
	if radius then
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, radius)
	end
	return f
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ApplesModCloset"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
pcall(function()
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
end)

local parentedTo = "nowhere"
do
	local function tryParent(parent, label)
		if not parent then return false end
		local ok = pcall(function() ScreenGui.Parent = parent end)
		if ok and ScreenGui.Parent ~= nil then parentedTo = label return true end
		return false
	end
	tryParent(LocalPlayer:WaitForChild("PlayerGui", 10), "PlayerGui")
	if parentedTo == "nowhere" then tryParent(game:GetService("CoreGui"), "CoreGui") end
	if parentedTo == "nowhere" and gethui and type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then tryParent(hui, "gethui()") end
	end
end
print("[AMC] ScreenGui parented to: " .. parentedTo)
if ScreenGui.Parent == nil then
	error("could not parent ScreenGui anywhere")
end

-- GUI watchdog
do
	local home = ScreenGui.Parent
	task.spawn(function()
		while home do
			task.wait(2)
			if not ScreenGui then break end
			local currentParent
			pcall(function() currentParent = ScreenGui.Parent end)
			if currentParent == nil then break end
			if currentParent ~= home then
				local ok = pcall(function() ScreenGui.Parent = home end)
				if not ok then break end
				warn("[AMC] watchdog: GUI re-parented (game tried to remove it)")
			end
		end
	end)
end

print("[AMC] Stage 2/7 — loading screen...")

-- ===== TOASTS =====
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, IS_MOBILE and 220 or 280, 1, 0)
ToastHolder.Position = UDim2.new(1, IS_MOBILE and -232 or -300, 0, 0)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 500
ToastHolder.Parent = ScreenGui

local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 8)
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastLayout.Parent = ToastHolder

-- FIX: assignment (not local declaration) so the hoisted upvalue
-- declared at the top of boot() is the SAME function everywhere
notify = function(title, message, c1, c2)
	c1 = c1 or THEME.A1
	c2 = c2 or THEME.A3

	local toast = Instance.new("Frame")
	toast.Size = UDim2.new(1, 0, 0, 62)
	toast.BackgroundColor3 = THEME.G1_CARD
	toast.BackgroundTransparency = 1
	toast.BorderSizePixel = 0
	toast.Parent = ToastHolder
	Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 14)

	local bar = gradFrame(toast, UDim2.new(0, 4, 1, -16), UDim2.new(0, 7, 0, 8), c1, c2)
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -36, 0, 24)
	t.Position = UDim2.new(0, 22, 0, 8)
	t.BackgroundTransparency = 1
	t.Text = title
	t.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(t, "head")
	t.TextSize = 15
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = toast

	local m = Instance.new("TextLabel")
	m.Size = UDim2.new(1, -36, 0, 18)
	m.Position = UDim2.new(0, 22, 0, 34)
	m.BackgroundTransparency = 1
	m.Text = message
	m.TextColor3 = Color3.fromRGB(238, 234, 255)
	setFont(m, "body")
	m.TextSize = 11
	m.TextXAlignment = Enum.TextXAlignment.Left
	m.TextTruncate = Enum.TextTruncate.AtEnd
	m.Parent = toast

	TweenService:Create(toast, TweenInfo.new(0.25), { BackgroundTransparency = 0.05 }):Play()

	task.delay(3, function()
		if not toast.Parent then return end
		pcall(function()
			TweenService:Create(toast, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		end)
		task.wait(0.35)
		pcall(function() toast:Destroy() end)
	end)
end

-- ===== FPS + PING COUNTER =====
local fpsValue, fpsCount, pingMs = 60, 0, 0
track(RunService.RenderStepped:Connect(function()
	fpsCount += 1
end))
task.spawn(function()
	while ScreenGui.Parent do
		task.wait(1)
		fpsValue = fpsCount
		fpsCount = 0
		pcall(function()
			pingMs = math.floor(LocalPlayer:GetNetworkPing() * 1000)
		end)
	end
end)

-- ================================================================
--  🛠 REGISTER FIX 1: loading screen wrapped in do...end
-- ================================================================
do
	local gameIconUrl = "rbxthumb://type=GameIcon&id=" .. game.PlaceId .. "&w=512&h=512"
	local cardW, cardH = 420, 330
	if IS_MOBILE then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(400, 700)
		cardW = math.min(420, vp.X - 40)
		cardH = math.min(330, vp.Y - 80)
	end

	local LoadingScreen = gradFrame(ScreenGui, UDim2.new(1, 0, 1, 0), nil,
		Color3.fromRGB(20, 20, 20), Color3.fromRGB(130, 12, 12))
	LoadingScreen.ZIndex = 100
	LoadingScreen.Active = true
	local lbgr = LoadingScreen:FindFirstChildOfClass("UIGradient")
	if lbgr then lbgr.Rotation = 55 end

	local LoadCard = gradFrame(LoadingScreen, UDim2.new(0, cardW, 0, cardH),
		UDim2.new(0.5, -cardW / 2, 0.5, -cardH / 2), THEME.G1_DARK, THEME.G2_DARK, 22)
	LoadCard.ZIndex = 101

	local iconSize = IS_MOBILE and 84 or 110
	local LoadIcon = Instance.new("ImageLabel")
	LoadIcon.Size = UDim2.new(0, iconSize, 0, iconSize)
	LoadIcon.Position = UDim2.new(0.5, -iconSize / 2, 0, 24)
	LoadIcon.BackgroundTransparency = 1
	LoadIcon.Image = gameIconUrl
	LoadIcon.ZIndex = 102
	LoadIcon.Parent = LoadCard
	Instance.new("UICorner", LoadIcon).CornerRadius = UDim.new(1, 0)

	local LoadTitle = Instance.new("TextLabel")
	LoadTitle.Size = UDim2.new(1, -20, 0, 40)
	LoadTitle.Position = UDim2.new(0, 10, 0, iconSize + 34)
	LoadTitle.BackgroundTransparency = 1
	LoadTitle.Text = "Apple's Mod Closet"
	LoadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(LoadTitle, "head")
	LoadTitle.TextSize = IS_MOBILE and 22 or 28
	LoadTitle.ZIndex = 102
	LoadTitle.Parent = LoadCard

	local ExecBadge = Instance.new("TextLabel")
	ExecBadge.Size = UDim2.new(1, -20, 0, 22)
	ExecBadge.Position = UDim2.new(0, 10, 0, iconSize + 78)
	ExecBadge.BackgroundTransparency = 1
	ExecBadge.Text = "🕵️ " .. EXECUTOR_NAME .. " · " .. DEVICE_LABEL
	ExecBadge.TextColor3 = THEME.A3
	setFont(ExecBadge, "body")
	ExecBadge.TextSize = 12
	ExecBadge.ZIndex = 102
	ExecBadge.Parent = LoadCard

	local ProgBG = Instance.new("Frame")
	ProgBG.Size = UDim2.new(1, -60, 0, 10)
	ProgBG.Position = UDim2.new(0, 30, 0, iconSize + 110)
	ProgBG.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	ProgBG.BorderSizePixel = 0
	ProgBG.ZIndex = 102
	ProgBG.Parent = LoadCard
	Instance.new("UICorner", ProgBG).CornerRadius = UDim.new(1, 0)

	local ProgFill = gradFrame(ProgBG, UDim2.new(0, 0, 1, 0), nil, THEME.A1, THEME.A3)
	ProgFill.ZIndex = 103
	Instance.new("UICorner", ProgFill).CornerRadius = UDim.new(1, 0)

	local StatusText = Instance.new("TextLabel")
	StatusText.Size = UDim2.new(1, -20, 0, 30)
	StatusText.Position = UDim2.new(0, 10, 0, iconSize + 130)
	StatusText.BackgroundTransparency = 1
	StatusText.Text = "opening the closet..."
	StatusText.TextColor3 = THEME.TEXT_DIM
	setFont(StatusText, "body")
	StatusText.TextSize = 12
	StatusText.ZIndex = 102
	StatusText.Parent = LoadCard

	local loadSteps = {
		{ "opening the closet door... 🚪", 0.15 },
		{ "silencing the anti-hacker... 🥷", 0.30 },
		{ "detecting device... " .. DEVICE_LABEL, 0.42 },
		{ "installing Command Mode... ⌨️", 0.55 },
		{ "hanging icons on the topbar... 📊", 0.68 },
		{ "baking staycation foods... 🍰", 0.84 },
		{ "ready. staycation secured 🔒❤️", 1.00 },
	}

	for _, step in ipairs(loadSteps) do
		StatusText.Text = step[1]
		TweenService:Create(ProgFill, TweenInfo.new(0.3, Enum.EasingStyle.Sine), {
			Size = UDim2.new(step[2], 0, 1, 0)
		}):Play()
		task.wait(0.3)
	end

	task.wait(0.25)
	TweenService:Create(LoadCard, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(LoadingScreen, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
	for _, c in ipairs(LoadCard:GetChildren()) do
		pcall(function()
			if c:IsA("TextLabel") then
				TweenService:Create(c, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
			elseif c:IsA("ImageLabel") then
				TweenService:Create(c, TweenInfo.new(0.4), { ImageTransparency = 1 }):Play()
			elseif c:IsA("Frame") then
				TweenService:Create(c, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
			end
		end)
	end
	task.wait(0.55)
	LoadingScreen:Destroy()
end -- 🛠 end loading screen scope

print("[AMC] Stage 3/7 — main window...")

-- ===== MAIN WINDOW =====
local DESKTOP_SIZE = UDim2.new(0, 660, 0, 450)
local expandedSize = DESKTOP_SIZE

local Main = gradFrame(ScreenGui,
	IS_MOBILE and UDim2.new(0, 360, 0, 640) or DESKTOP_SIZE, nil,
	THEME.G1_DARK, THEME.G2_DARK, 20)
Main.BackgroundTransparency = 0.02
Main.ClipsDescendants = true
Main.Active = true
local mainGrad = Main:FindFirstChildOfClass("UIGradient")
if mainGrad then mainGrad.Rotation = 55 end

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.3
MainStroke.Parent = Main
local strokeGrad = grad(MainStroke, THEME.A1, THEME.A2, 60)

task.spawn(function()
	local goingUp = true
	while ScreenGui.Parent do
		TweenService:Create(strokeGrad, TweenInfo.new(2.5, Enum.EasingStyle.Sine), {
			Offset = goingUp and Vector2.new(0.2, 0) or Vector2.new(-0.2, 0)
		}):Play()
		goingUp = not goingUp
		task.wait(2.5)
	end
end)

-- window state (declared before use)
local minimized = false
local draggingMain = false

local function restingPos()
	if IS_MOBILE then return UDim2.new(0.5, 0, 0, 54) end
	return UDim2.new(0.5, -330, 0.5, -225)
end

local function applyLayout()
	if not IS_MOBILE then return end
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(390, 780)
	local w = math.max(300, vp.X - 16)
	local h = math.max(420, vp.Y - 108)
	expandedSize = UDim2.new(0, w, 0, h)
	if not minimized then
		Main.Size = expandedSize
	end
	if not draggingMain then
		Main.Position = restingPos()
	end
end

-- ================================================================
--  🛠 REGISTER FIX 2: hero header wrapped in do...end
--  (drag handlers below re-find the TitleBar from Main's children)
-- ================================================================
local TitleBar

do
	local HEADER_H = IS_MOBILE and 120 or 116

	TitleBar = Instance.new("Frame")
	TitleBar.Size = UDim2.new(1, 0, 0, HEADER_H)
	TitleBar.BackgroundTransparency = 1
	TitleBar.BorderSizePixel = 0
	TitleBar.Active = true
	TitleBar.Parent = Main

	local AvatarRing = Instance.new("Frame")
	AvatarRing.Size = UDim2.new(0, IS_MOBILE and 80 or 90, 0, IS_MOBILE and 80 or 90)
	AvatarRing.Position = UDim2.new(0, 14, 0.5, -(IS_MOBILE and 40 or 45))
	AvatarRing.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	AvatarRing.Parent = TitleBar
	Instance.new("UICorner", AvatarRing).CornerRadius = UDim.new(1, 0)
	local ringStroke = Instance.new("UIStroke")
	ringStroke.Color = THEME.RED
	ringStroke.Thickness = 4
	ringStroke.Parent = AvatarRing

	local Avatar = Instance.new("ImageLabel")
	Avatar.Size = UDim2.new(1, -12, 1, -12)
	Avatar.Position = UDim2.new(0, 6, 0, 6)
	Avatar.BackgroundTransparency = 1
	Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
	Avatar.Parent = AvatarRing
	Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)

	local function greetingWord()
		local h = tonumber(os.date("%H")) or 12
		if h < 12 then return "Good morning"
		elseif h < 18 then return "Good afternoon"
		else return "Good evening" end
	end

	local Greeting = Instance.new("TextLabel")
	Greeting.Size = UDim2.new(1, -(IS_MOBILE and 200 or 230), 0, IS_MOBILE and 30 or 38)
	Greeting.Position = UDim2.new(0, IS_MOBILE and 108 or 120, 0, 14)
	Greeting.BackgroundTransparency = 1
	Greeting.Text = greetingWord() .. ", " .. LocalPlayer.DisplayName .. "!"
	Greeting.TextColor3 = THEME.RED
	setFont(Greeting, "head")
	Greeting.TextSize = IS_MOBILE and 18 or 27
	Greeting.TextXAlignment = Enum.TextXAlignment.Left
	Greeting.TextTruncate = Enum.TextTruncate.AtEnd
	Greeting.Parent = TitleBar

	local HeroSub = Instance.new("TextLabel")
	HeroSub.Size = UDim2.new(1, -(IS_MOBILE and 200 or 230), 0, 20)
	HeroSub.Position = UDim2.new(0, IS_MOBILE and 108 or 120, 0, IS_MOBILE and 46 or 54)
	HeroSub.BackgroundTransparency = 1
	HeroSub.Text = "Executor: " .. EXECUTOR_NAME
	HeroSub.TextColor3 = Color3.fromRGB(140, 140, 140)
	setFont(HeroSub, "bold")
	HeroSub.TextSize = IS_MOBILE and 11 or 14
	HeroSub.TextXAlignment = Enum.TextXAlignment.Left
	HeroSub.TextTruncate = Enum.TextTruncate.AtEnd
	HeroSub.Parent = TitleBar

	-- live clock + FPS + ping, refreshed every second
	task.spawn(function()
		while ScreenGui.Parent do
			pcall(function()
				local t = os.date("%I:%M %p"):gsub("^0", "")
				Greeting.Text = greetingWord() .. ", " .. LocalPlayer.DisplayName .. "!"
				HeroSub.Text = "Executor: " .. EXECUTOR_NAME .. "  •  " .. t
					.. "  •  " .. tostring(fpsValue) .. " FPS  •  " .. tostring(pingMs) .. " ms"
			end)
			task.wait(1)
		end
	end)

	local FoodBadge = Instance.new("TextLabel")
	FoodBadge.Size = UDim2.new(0, IS_MOBILE and 100 or 130, 0, 24)
	FoodBadge.Position = UDim2.new(0, IS_MOBILE and 108 or 120, 0, IS_MOBILE and 76 or 80)
	FoodBadge.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	FoodBadge.BackgroundTransparency = 0.45
	FoodBadge.Text = "  🥞 ???"
	FoodBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(FoodBadge, "head")
	FoodBadge.TextSize = 11
	FoodBadge.TextXAlignment = Enum.TextXAlignment.Left
	FoodBadge.TextTruncate = Enum.TextTruncate.AtEnd
	FoodBadge.Parent = TitleBar
	Instance.new("UICorner", FoodBadge).CornerRadius = UDim.new(1, 0)

	task.spawn(function()
		while ScreenGui.Parent do
			getCharacter()
			pcall(function()
				if Character then
					local cleaned = Character.Name:gsub("^_?", ""):gsub("%d+$", "")
					if cleaned ~= "" and cleaned ~= LocalPlayer.Name then
						FoodBadge.Text = "  🥞 " .. cleaned
					end
				else
					FoodBadge.Text = "  🥞 respawning..."
				end
			end)
			task.wait(2)
		end
	end)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.new(0, 32, 0, 32)
	MinBtn.Position = UDim2.new(1, -42, 0, 12)
	MinBtn.BackgroundColor3 = THEME.A2
	MinBtn.Text = "–"
	MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(MinBtn, "head")
	MinBtn.TextSize = 16
	MinBtn.AutoButtonColor = false
	MinBtn.Parent = TitleBar
	Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)

	MinBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In),
				{ Size = UDim2.new(expandedSize.X.Scale, expandedSize.X.Offset, 0, HEADER_H) }):Play()
			MinBtn.Text = "+"
		else
			TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Size = expandedSize }):Play()
			MinBtn.Text = "–"
		end
	end)
end -- 🛠 end header scope (TitleBar stays alive via the outer local)

-- ===== DRAGGING =====
local dragStart, startPos
local dragMoved = false

local function isDragInput(t)
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

do
	TitleBar.InputBegan:Connect(function(input)
		if isDragInput(input.UserInputType) then
			draggingMain = true
			dragMoved = false
			dragStart = input.Position
			startPos = Main.Position
			if input.UserInputType == Enum.UserInputType.Touch then
				Main.Active = true
			end
		end
	end)
	-- FIX: tracked so it disconnects on unload
	track(UIS.InputChanged:Connect(function(input)
		if not draggingMain then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			if delta.Magnitude > 3 then dragMoved = true end
			Main.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	-- FIX: tracked
	track(UIS.InputEnded:Connect(function(input)
		if not isDragInput(input.UserInputType) then return end
		draggingMain = false
		if not IS_MOBILE then return end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(390, 780)
		local half = Main.AbsoluteSize.X / 2
		local cx = Main.AbsolutePosition.X + half
		local clampedX = math.clamp(cx, half + 4, vp.X - half - 4)
		local clampedY = math.clamp(Main.AbsolutePosition.Y, 4, math.max(4, vp.Y - 120))
		Main.Position = UDim2.new(0.5, clampedX - vp.X / 2, 0, clampedY)
	end))
end

print("[AMC] Stage 4/7 — sidebar & components...")

-- ===== SIDEBAR =====
local Sidebar = gradFrame(Main,
	IS_MOBILE and UDim2.new(1, -16, 0, 40) or UDim2.new(0, 118, 1, -140),
	IS_MOBILE and UDim2.new(0, 8, 0, 116) or UDim2.new(0, 12, 0, 126),
	THEME.G1_LIGHT, THEME.G2_LIGHT, 16)
local sbGrad = Sidebar:FindFirstChildOfClass("UIGradient")
if sbGrad then sbGrad.Rotation = 90 end
Sidebar.BackgroundTransparency = 0.1

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 6)
sideLayout.Parent = Sidebar
if IS_MOBILE then
	sideLayout.FillDirection = Enum.FillDirection.Horizontal
	sideLayout.VerticalAlignment = Enum.VerticalAlignment.Center
else
	sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
end

local sidePad = Instance.new("UIPadding")
if IS_MOBILE then
	sidePad.PaddingLeft = UDim.new(0, 6)
	sidePad.PaddingRight = UDim.new(0, 6)
else
	sidePad.PaddingTop = UDim.new(0, 10)
end
sidePad.Parent = Sidebar

local function createTabButton(text)
	local btn = Instance.new("TextButton")
	btn.Size = IS_MOBILE and UDim2.new(0, 74, 1, -10) or UDim2.new(1, -14, 0, 36)
	btn.BackgroundColor3 = THEME.G1_CARD
	btn.BackgroundTransparency = 0.25
	btn.Text = IS_MOBILE and text:gsub("%s%s+", " ") or text
	btn.TextColor3 = THEME.TEXT_DIM
	setFont(btn, "bold")
	btn.TextSize = IS_MOBILE and 10 or 12
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.AutoButtonColor = false
	btn.Parent = Sidebar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	return btn
end

-- 🛠 REGISTER FIX 3: six tab locals replaced with ONE table local
local tabBtns = {}
tabBtns[1] = createTabButton("⚡ Teleport")
tabBtns[2] = createTabButton("🍕 Foods")
tabBtns[3] = createTabButton("🎉 Fun")
tabBtns[4] = createTabButton("📍 Places")
tabBtns[5] = createTabButton("🏃 Player")
tabBtns[6] = createTabButton("⚙️ Utility")

local PageHolder = Instance.new("Frame")
PageHolder.Size = IS_MOBILE and UDim2.new(1, -16, 1, -224) or UDim2.new(1, -150, 1, -140)
PageHolder.Position = IS_MOBILE and UDim2.new(0, 8, 0, 162) or UDim2.new(0, 140, 0, 126)
PageHolder.BackgroundTransparency = 1
PageHolder.Parent = Main

local SCROLLBAR = IS_MOBILE and 6 or 3

local function createPage()
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = SCROLLBAR
	page.ScrollBarImageColor3 = THEME.A2
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.Visible = false
	page.Parent = PageHolder
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page
	return page
end

local function nextOrder(page)
	page:SetAttribute("Order", (page:GetAttribute("Order") or 0) + 1)
	return page:GetAttribute("Order")
end

local function createSection(page, text)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -8, 0, 24)
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = nextOrder(page)
	holder.Parent = page

	local tick_ = gradFrame(holder, UDim2.new(0, 4, 0, 16), UDim2.new(0, 2, 0, 4), THEME.A1, THEME.A3)
	local tg = tick_:FindFirstChildOfClass("UIGradient")
	if tg then tg.Rotation = 90 end
	Instance.new("UICorner", tick_).CornerRadius = UDim.new(1, 0)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = THEME.A2
	setFont(label, "head")
	label.TextSize = IS_MOBILE and 13 or 15
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = holder
end

local BUTTON_H = IS_MOBILE and 44 or 40

local function createButton(page, text, c1, c2, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, BUTTON_H)
	btn.BackgroundColor3 = c1
	btn.BackgroundTransparency = 0.05
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(btn, "bold")
	btn.TextSize = IS_MOBILE and 12 or 13
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.AutoButtonColor = false
	btn.LayoutOrder = nextOrder(page)
	btn.Parent = page
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

	local g = gradFrame(btn, UDim2.new(0, 6, 1, -12), UDim2.new(1, -8, 0, 6), c1, c2, 6)
	g.BackgroundTransparency = 0.55
	g.ZIndex = 0

	btn.MouseButton1Click:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.08), { Size = UDim2.new(1, -22, 0, BUTTON_H) }):Play()
		task.delay(0.08, function()
			TweenService:Create(btn, TweenInfo.new(0.08), { Size = UDim2.new(1, -8, 0, BUTTON_H) }):Play()
		end)
		local ok, err = pcall(callback)
		if not ok then
			notify("⚠️ uh oh", tostring(err):sub(1, 60), Color3.fromRGB(255, 90, 110), Color3.fromRGB(255, 60, 60))
		end
	end)
	return btn
end

local ToggleRegistry = {}

local function createToggle(page, text, c1, c2, callback, key)
	local state = false
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -8, 0, BUTTON_H)
	btn.BackgroundColor3 = THEME.G1_CARD
	btn.BackgroundTransparency = 0.15
	btn.Text = "  " .. text
	btn.TextColor3 = THEME.TEXT
	setFont(btn, "body")
	btn.TextSize = IS_MOBILE and 12 or 13
	btn.AutoButtonColor = false
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextTruncate = Enum.TextTruncate.AtEnd
	btn.LayoutOrder = nextOrder(page)
	btn.Parent = page
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

	local trackFrame = Instance.new("Frame")
	trackFrame.Size = UDim2.new(0, 44, 0, 22)
	trackFrame.Position = UDim2.new(1, -54, 0.5, -11)
	trackFrame.BackgroundColor3 = THEME.G2_CARD
	trackFrame.BorderSizePixel = 0
	trackFrame.Parent = btn
	Instance.new("UICorner", trackFrame).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = Color3.fromRGB(200, 196, 225)
	knob.BorderSizePixel = 0
	knob.Parent = trackFrame
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function apply(newState)
		state = newState
		TweenService:Create(trackFrame, TweenInfo.new(0.2), {
			BackgroundColor3 = state and c1 or THEME.G2_CARD
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.2), {
			Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
			BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 196, 225)
		}):Play()
		TweenService:Create(btn, TweenInfo.new(0.2), {
			BackgroundTransparency = state and 0.05 or 0.15
		}):Play()
		pcall(callback, state)
	end

	btn.MouseButton1Click:Connect(function() apply(not state) end)

	if key then
		ToggleRegistry[key] = {
			get = function() return state end,
			set = function(s) if s ~= state then apply(s) end end,
		}
	end
	return btn
end

local function createSlider(page, text, minVal, maxVal, defaultVal, c1, c2, callback)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.new(1, -8, 0, IS_MOBILE and 60 or 52)
	holder.BackgroundColor3 = THEME.G1_CARD
	holder.BackgroundTransparency = 0.15
	holder.BorderSizePixel = 0
	holder.LayoutOrder = nextOrder(page)
	holder.Parent = page
	Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 12)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -90, 0, 22)
	label.Position = UDim2.new(0, 12, 0, 4)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = THEME.TEXT
	setFont(label, "body")
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = holder

	local vtxt = Instance.new("TextLabel")
	vtxt.Size = UDim2.new(0, 70, 0, 22)
	vtxt.Position = UDim2.new(1, -80, 0, 4)
	vtxt.BackgroundTransparency = 1
	vtxt.Text = tostring(defaultVal)
	vtxt.TextColor3 = c2
	setFont(vtxt, "bold")
	vtxt.TextSize = 12
	vtxt.TextXAlignment = Enum.TextXAlignment.Right
	vtxt.Parent = holder

	local trackH = IS_MOBILE and 10 or 7
	local trk = Instance.new("Frame")
	trk.Size = UDim2.new(1, -24, 0, trackH)
	trk.Position = UDim2.new(0, 12, 0, IS_MOBILE and 38 or 34)
	trk.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	trk.BorderSizePixel = 0
	trk.Active = true
	trk.Parent = holder
	Instance.new("UICorner", trk).CornerRadius = UDim.new(1, 0)

	local fill = gradFrame(trk, UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0), nil, c1, c2)
	local fg2 = fill:FindFirstChildOfClass("UIGradient")
	if fg2 then fg2.Rotation = 0 end
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knobSize = IS_MOBILE and 22 or 15
	local knb = Instance.new("TextButton")
	knb.Size = UDim2.new(0, knobSize, 0, knobSize)
	knb.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -knobSize / 2, 0.5, -knobSize / 2)
	knb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knb.Text = ""
	knb.AutoButtonColor = false
	knb.Active = true
	knb.Parent = trk
	Instance.new("UICorner", knb).CornerRadius = UDim.new(1, 0)

	local dragging = false
	local function update(inputPos)
		local rel = math.clamp((inputPos.X - trk.AbsolutePosition.X) / math.max(1, trk.AbsoluteSize.X), 0, 1)
		local value = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knb.Position = UDim2.new(rel, -knobSize / 2, 0.5, -knobSize / 2)
		vtxt.Text = tostring(value)
		pcall(callback, value)
	end

	knb.InputBegan:Connect(function(input)
		if isDragInput(input.UserInputType) then dragging = true end
	end)
	trk.InputBegan:Connect(function(input)
		if isDragInput(input.UserInputType) then
			dragging = true
			update(input.Position)
		end
	end)
	-- FIX: tracked
	track(UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			update(input.Position)
		end
	end))
	-- FIX: tracked
	track(UIS.InputEnded:Connect(function(input)
		if isDragInput(input.UserInputType) then dragging = false end
	end))
end

local PageTeleport  = createPage()
local PageFood      = createPage()
local PageFun       = createPage()
local PageWaypoints = createPage()
local PagePlayer    = createPage()
local PageSettings  = createPage()

print("[AMC] Stage 5/7 — teleport & food pages...")

-- ==================== TELEPORT ====================
createSection(PageTeleport, "Player Teleportation")
createButton(PageTeleport, "⚡ Teleport to ALL Players", THEME.A1, THEME.A2, function()
	task.spawn(function()
		local n = teleportToAllPlayers()
		notify("⚡ whoosh!", "visited " .. tostring(n or 0) .. " players", THEME.A1, THEME.A2)
	end)
end)
createButton(PageTeleport, "👤 Teleport to Random Player", THEME.B1, THEME.B2, function()
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(others, p) end
	end
	if #others == 0 then
		notify("👤 hm", "no other players here!", THEME.A3, THEME.A2)
		return
	end
	local t = others[math.random(#others)]
	if t.Character then
		local tRoot = t.Character:FindFirstChild("HumanoidRootPart") or t.Character.PrimaryPart
		if tRoot then
			teleportTo(tRoot.CFrame, 0)
			notify("👤 whoosh!", "teleported to " .. t.Name, THEME.B1, THEME.B2)
		end
	end
end)

-- position memory + click TP
createSection(PageTeleport, "Position Memory 🧠")
createButton(PageTeleport, "↩️ Go Back to Last Position", THEME.B1, THEME.B2, function()
	if not lastSafeCFrame then
		notify("↩️ go back", "no previous position remembered yet", THEME.A3, THEME.A2)
		return
	end
	teleportTo(lastSafeCFrame, 0)
	notify("↩️ whoosh!", "back where you were", THEME.B1, THEME.B2)
end)
createToggle(PageTeleport, "🖱️ Click Teleport (Ctrl + Click)", THEME.B1, THEME.B2, function(state)
	if state and IS_MOBILE then
		notify("🖱️ click tp", "desktop only (needs Ctrl + mouse)", THEME.A3, THEME.A2)
	end
	setClickTP(state)
end, "clicktp")

createSection(PageTeleport, "Specific Player · live list")

-- 🛠 REGISTER FIX 4: player list wrapped in do...end
do
	local PlayerListFrame = Instance.new("ScrollingFrame")
	PlayerListFrame.Size = UDim2.new(1, -8, 0, IS_MOBILE and 190 or 150)
	PlayerListFrame.BackgroundColor3 = THEME.G1_CARD
	PlayerListFrame.BackgroundTransparency = 0.15
	PlayerListFrame.BorderSizePixel = 0
	PlayerListFrame.ScrollBarThickness = SCROLLBAR
	PlayerListFrame.ScrollBarImageColor3 = THEME.A2
	PlayerListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	PlayerListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	PlayerListFrame.LayoutOrder = nextOrder(PageTeleport)
	PlayerListFrame.Parent = PageTeleport
	Instance.new("UICorner", PlayerListFrame).CornerRadius = UDim.new(0, 12)

	local plLayout = Instance.new("UIListLayout")
	plLayout.Padding = UDim.new(0, 4)
	plLayout.Parent = PlayerListFrame
	local plPad = Instance.new("UIPadding")
	plPad.PaddingTop = UDim.new(0, 4)
	plPad.PaddingLeft = UDim.new(0, 4)
	plPad.PaddingRight = UDim.new(0, 4)
	plPad.Parent = PlayerListFrame

	local playerListQueued = false
	local function refreshPlayerList()
		if playerListQueued then return end
		playerListQueued = true
		task.defer(function()
			task.wait(0.2)
			playerListQueued = false
			if not ScreenGui.Parent then return end
			for _, c in ipairs(PlayerListFrame:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					local pb = Instance.new("TextButton")
					pb.Size = UDim2.new(1, -8, 0, IS_MOBILE and 38 or 30)
					pb.BackgroundColor3 = THEME.G1_LIGHT
					pb.Text = "  👤  " .. p.Name
					pb.TextColor3 = THEME.TEXT
					setFont(pb, "body")
					pb.TextSize = 12
					pb.TextXAlignment = Enum.TextXAlignment.Left
					pb.TextTruncate = Enum.TextTruncate.AtEnd
					pb.AutoButtonColor = false
					pb.Parent = PlayerListFrame
					Instance.new("UICorner", pb).CornerRadius = UDim.new(1, 0)
					pb.MouseButton1Click:Connect(function()
						if p.Character then
							local tRoot = p.Character:FindFirstChild("HumanoidRootPart") or p.Character.PrimaryPart
							if tRoot then
								teleportTo(tRoot.CFrame, 0)
								notify("👤 whoosh!", "teleported to " .. p.Name, THEME.B1, THEME.B2)
							end
						end
					end)
				end
			end
		end)
	end
	refreshPlayerList()
	track(Players.PlayerAdded:Connect(function() task.wait(1) refreshPlayerList() end))
	track(Players.PlayerRemoving:Connect(refreshPlayerList))
end -- 🛠 end player list scope

-- ==================== FOODS ====================
createSection(PageFood, "Food Teleportation & Collection")
createButton(PageFood, "🍕 Teleport to ALL Foods", THEME.A1, THEME.A2, function()
	task.spawn(function()
		teleportToAllFoods()
		notify("🍕 done!", "visited every food in the game", THEME.A1, THEME.A2)
	end)
end)

-- collect nearest foods
createSection(PageFood, "Smart Collection 🎯")
createButton(PageFood, "🎯 Collect 25 NEAREST Foods", THEME.GR1, THEME.GR2, function()
	getCharacter()
	if not RootPart then return end
	task.spawn(function()
		invalidateFoodCache()
		local sorted = {}
		for _, food in ipairs(getFoods()) do
			if food and food.Parent then
				table.insert(sorted, food)
			end
		end
		table.sort(sorted, function(a, b)
			local da = (a.Position - RootPart.Position).Magnitude
			local db = (b.Position - RootPart.Position).Magnitude
			return da < db
		end)
		local n = 0
		for i, food in ipairs(sorted) do
			if i > 25 then break end
			if food and food.Parent then
				if HAS_FIRETOUCH then
					canFireTouch(food, RootPart, 0)
					canFireTouch(food, RootPart, 1)
				else
					pcall(function() RootPart.CFrame = food.CFrame + Vector3.new(0, 2, 0) end)
					task.wait(0.05)
				end
				n += 1
			end
		end
		notify("🎯 collected!", "grabbed " .. n .. " nearest foods", THEME.GR1, THEME.GR2)
	end)
end)

createSection(PageFood, "ESP & Farming")
createToggle(PageFood, "👁️ Food ESP (see through walls)", THEME.A1, THEME.A2, setESP, "esp")
createToggle(PageFood, "👥 Player ESP (see players)", THEME.B1, THEME.B2, setPlayerESP, "pesp")

local farmActive = false
createToggle(PageFood, "♻️ Auto-Farm Foods (continuous)", THEME.GR1, THEME.GR2, function(state)
	farmActive = state
	if state then
		task.spawn(function()
			while farmActive and ScreenGui.Parent do
				getCharacter()
				if RootPart then
					invalidateFoodCache()
					for _, food in ipairs(getFoods()) do
						if not farmActive then break end
						if food and food.Parent then
							if HAS_FIRETOUCH then
								canFireTouch(food, RootPart, 0)
								canFireTouch(food, RootPart, 1)
							else
								pcall(function()
									RootPart.CFrame = food.CFrame + Vector3.new(0, 2, 0)
								end)
								task.wait(0.05)
							end
						end
					end
				end
				task.wait(0.5)
			end
		end)
	end
end, "farm")

print("[AMC] Stage 6/7 — fun, waypoints, player, utility pages...")

-- ==================== FUN ====================
createSection(PageFun, "Chaos Mode 😈")
createToggle(PageFun, "💀 SPASM (wiggle violently!)", THEME.PINK1, THEME.PINK2, setSpasm, "spasm")

createSection(PageFun, "Orbit a Player 🪐")

-- 🛠 REGISTER FIX 5: orbit list wrapped in do...end
do
	local orbitStatusLabel = Instance.new("TextLabel")
	orbitStatusLabel.Size = UDim2.new(1, -8, 0, 32)
	orbitStatusLabel.BackgroundColor3 = THEME.G1_CARD
	orbitStatusLabel.BackgroundTransparency = 0.15
	orbitStatusLabel.Text = "  🪐 orbiting: nobody"
	orbitStatusLabel.TextColor3 = THEME.TEXT_DIM
	setFont(orbitStatusLabel, "body")
	orbitStatusLabel.TextSize = 12
	orbitStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	orbitStatusLabel.LayoutOrder = nextOrder(PageFun)
	orbitStatusLabel.Parent = PageFun
	Instance.new("UICorner", orbitStatusLabel).CornerRadius = UDim.new(1, 0)

	local OrbitListFrame = Instance.new("ScrollingFrame")
	OrbitListFrame.Size = UDim2.new(1, -8, 0, IS_MOBILE and 150 or 110)
	OrbitListFrame.BackgroundColor3 = THEME.G1_CARD
	OrbitListFrame.BackgroundTransparency = 0.15
	OrbitListFrame.BorderSizePixel = 0
	OrbitListFrame.ScrollBarThickness = SCROLLBAR
	OrbitListFrame.ScrollBarImageColor3 = THEME.A2
	OrbitListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	OrbitListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	OrbitListFrame.LayoutOrder = nextOrder(PageFun)
	OrbitListFrame.Parent = PageFun
	Instance.new("UICorner", OrbitListFrame).CornerRadius = UDim.new(0, 12)

	local olLayout = Instance.new("UIListLayout")
	olLayout.Padding = UDim.new(0, 4)
	olLayout.Parent = OrbitListFrame
	local olPad = Instance.new("UIPadding")
	olPad.PaddingTop = UDim.new(0, 4)
	olPad.PaddingLeft = UDim.new(0, 4)
	olPad.PaddingRight = UDim.new(0, 4)
	olPad.Parent = OrbitListFrame

	local orbitListQueued = false
	local function refreshOrbitList()
		if orbitListQueued then return end
		orbitListQueued = true
		task.defer(function()
			task.wait(0.2)
			orbitListQueued = false
			if not ScreenGui.Parent then return end
			for _, c in ipairs(OrbitListFrame:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					local pb = Instance.new("TextButton")
					pb.Size = UDim2.new(1, -8, 0, IS_MOBILE and 38 or 30)
					pb.BackgroundColor3 = THEME.G1_LIGHT
					pb.Text = "  🪐  Orbit " .. p.Name
					pb.TextColor3 = THEME.TEXT
					setFont(pb, "body")
					pb.TextSize = 12
					pb.TextXAlignment = Enum.TextXAlignment.Left
					pb.TextTruncate = Enum.TextTruncate.AtEnd
					pb.AutoButtonColor = false
					pb.Parent = OrbitListFrame
					Instance.new("UICorner", pb).CornerRadius = UDim.new(1, 0)
					pb.MouseButton1Click:Connect(function()
						startOrbit(p.Name, ORBIT_RADIUS, ORBIT_SPEED)
						orbitStatusLabel.Text = "  🪐 orbiting: " .. p.Name
					end)
				end
			end
		end)
	end
	refreshOrbitList()
	track(Players.PlayerAdded:Connect(function() task.wait(1) refreshOrbitList() end))
	track(Players.PlayerRemoving:Connect(refreshOrbitList))

	createButton(PageFun, "🛑 Stop Orbiting", THEME.P1, THEME.P2, function()
		stopOrbit()
		orbitStatusLabel.Text = "  🪐 orbiting: nobody"
	end)
end -- 🛠 end orbit list scope

createSection(PageFun, "More Fun Stuff 🎪")
createToggle(PageFun, "🌀 Spin Mode (beyblade!)", THEME.P1, THEME.P2, function(state)
	setSpin(state, 720)
end, "spin")
createButton(PageFun, "🚀 ROCKET LAUNCH (launch yourself!)", THEME.A3, THEME.PINK1, function()
	forceJump(250)
end)
createToggle(PageFun, "👻 Noclip (walk through walls)", THEME.B1, THEME.B2, setNoclip, "noclip")
createToggle(PageFun, "🥏 Fling Mode (spin & yeet!)", THEME.PINK1, THEME.PINK2, setFling, "fling")

createButton(PageFun, "💬 Send Chat Message", THEME.GR1, THEME.GR2, function()
	local popupW = 340
	local chatPopup = gradFrame(ScreenGui, UDim2.new(0, popupW, 0, 130),
		UDim2.new(0.5, -popupW / 2, 0.35, 0), THEME.G1_DARK, THEME.G2_DARK, 18)
	chatPopup.ZIndex = 700

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -24, 0, 40)
	box.Position = UDim2.new(0, 12, 0, 12)
	box.BackgroundColor3 = THEME.G1_CARD
	box.PlaceholderText = "type your message..."
	box.PlaceholderColor3 = THEME.TEXT_DIM
	box.Text = ""
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(box, "body")
	box.TextSize = 13
	box.ClearTextOnFocus = false
	box.Parent = chatPopup
	box.ZIndex = 701
	Instance.new("UICorner", box).CornerRadius = UDim.new(1, 0)

	local sendBtn = Instance.new("TextButton")
	sendBtn.Size = UDim2.new(1, -24, 0, 36)
	sendBtn.Position = UDim2.new(0, 12, 0, 60)
	sendBtn.BackgroundColor3 = THEME.GR1
	sendBtn.Text = "SEND IT 📨"
	sendBtn.TextColor3 = Color3.fromRGB(15, 15, 15)
	setFont(sendBtn, "head")
	sendBtn.TextSize = 14
	sendBtn.AutoButtonColor = false
	sendBtn.Parent = chatPopup
	sendBtn.ZIndex = 701
	Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(1, 0)

	local function send()
		if box.Text ~= "" then fakeChat(box.Text) end
		chatPopup:Destroy()
	end
	sendBtn.MouseButton1Click:Connect(send)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then send() end
	end)

	local cancel = Instance.new("TextButton")
	cancel.Size = UDim2.new(0, 60, 0, 24)
	cancel.Position = UDim2.new(1, -66, 0, 100)
	cancel.BackgroundColor3 = THEME.PINK2
	cancel.Text = "cancel"
	cancel.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(cancel, "bold")
	cancel.TextSize = 11
	cancel.Parent = chatPopup
	Instance.new("UICorner", cancel).CornerRadius = UDim.new(1, 0)
	cancel.MouseButton1Click:Connect(function() chatPopup:Destroy() end)

	task.defer(function()
		task.wait(0.35)
		pcall(function() box:CaptureFocus() end)
	end)
end)

-- clones need Archivable = true or Clone() returns nil
createToggle(PageFun, "🌧️ RAINING CHARACTERS (clones!)", THEME.B1, THEME.P1, function(state)
	rainActive = state
	if state then
		task.spawn(function()
			while rainActive do
				getCharacter()
				if Character and RootPart then
					pcall(function() Character.Archivable = true end)
					local okClone, clone = pcall(function() return Character:Clone() end)
					if okClone and clone then
						clone.Name = "Raindrop_" .. tostring(math.random(1000, 9999))
						for _, d in ipairs(clone:GetDescendants()) do
							if d:IsA("LocalScript") or d:IsA("Script") then d:Destroy() end
						end
						local cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
						if cloneHumanoid then
							cloneHumanoid.WalkSpeed = 0
							cloneHumanoid.JumpPower = 0
							cloneHumanoid.PlatformStand = true
						end
						local offset = Vector3.new(
							math.random(-30, 30), math.random(50, 80), math.random(-30, 30))
						pcall(function() clone:PivotTo(RootPart.CFrame + offset) end)
						pcall(function() clone.Parent = workspace end)
						local cr = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
						if cr then
							cr.AssemblyAngularVelocity = Vector3.new(
								math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
						end
						task.delay(8, function()
							if clone and clone.Parent then clone:Destroy() end
						end)
					end
				end
				task.wait(0.3)
			end
		end)
	end
end, "rain")

createSection(PageFun, "Orbit Settings")
createSlider(PageFun, "Orbit Distance", 3, 25, 8, THEME.A2, THEME.P1, function(value)
	ORBIT_RADIUS = value
end)
createSlider(PageFun, "Orbit Speed", 1, 10, 3, THEME.A2, THEME.P1, function(value)
	ORBIT_SPEED = value
end)

-- ==================== WAYPOINTS ====================
-- 🛠 REGISTER FIX 6: rebuildWaypointList stays OUTSIDE (commands and
-- config need it), but the list UI is wrapped in do...end
local rebuildWaypointList

createSection(PageWaypoints, "Save Current Position")
createButton(PageWaypoints, "📍 SAVE Waypoint Here", THEME.GR1, THEME.GR2, function()
	getCharacter()
	local name = "Spot #" .. tostring(#Waypoints + 1)
	table.insert(Waypoints, { name = name, cframe = RootPart and RootPart.CFrame or CFrame.new() })
	rebuildWaypointList()
end)

createSection(PageWaypoints, "Saved Places")

do
	local WaypointListFrame = Instance.new("ScrollingFrame")
	WaypointListFrame.Size = UDim2.new(1, -8, 0, IS_MOBILE and 220 or 200)
	WaypointListFrame.BackgroundColor3 = THEME.G1_CARD
	WaypointListFrame.BackgroundTransparency = 0.15
	WaypointListFrame.BorderSizePixel = 0
	WaypointListFrame.ScrollBarThickness = SCROLLBAR
	WaypointListFrame.ScrollBarImageColor3 = THEME.A2
	WaypointListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	WaypointListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	WaypointListFrame.LayoutOrder = nextOrder(PageWaypoints)
	WaypointListFrame.Parent = PageWaypoints
	Instance.new("UICorner", WaypointListFrame).CornerRadius = UDim.new(0, 12)

	local wpLayout = Instance.new("UIListLayout")
	wpLayout.Padding = UDim.new(0, 4)
	wpLayout.Parent = WaypointListFrame
	local wpPad = Instance.new("UIPadding")
	wpPad.PaddingTop = UDim.new(0, 4)
	wpPad.PaddingLeft = UDim.new(0, 4)
	wpPad.PaddingRight = UDim.new(0, 4)
	wpPad.Parent = WaypointListFrame

	local emptyWPLabel = Instance.new("TextLabel")
	emptyWPLabel.Size = UDim2.new(1, 0, 0, 30)
	emptyWPLabel.BackgroundTransparency = 1
	emptyWPLabel.Text = "no waypoints saved yet... 🌙"
	emptyWPLabel.TextColor3 = THEME.TEXT_DIM
	setFont(emptyWPLabel, "body")
	emptyWPLabel.TextSize = 12
	emptyWPLabel.Parent = WaypointListFrame

	rebuildWaypointList = function()
		if not ScreenGui.Parent then return end
		emptyWPLabel.Visible = (#Waypoints == 0)
		for _, c in ipairs(WaypointListFrame:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		for i, wp in ipairs(Waypoints) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, IS_MOBILE and 40 or 34)
			row.BackgroundColor3 = THEME.G1_LIGHT
			row.Parent = WaypointListFrame
			Instance.new("UICorner", row).CornerRadius = UDim.new(1, 0)

			local tpBtn = Instance.new("TextButton")
			tpBtn.Size = UDim2.new(1, -52, 1, 0)
			tpBtn.BackgroundTransparency = 1
			tpBtn.Text = "  📍  " .. wp.name
			tpBtn.TextColor3 = THEME.TEXT
			setFont(tpBtn, "body")
			tpBtn.TextSize = 12
			tpBtn.TextXAlignment = Enum.TextXAlignment.Left
			tpBtn.TextTruncate = Enum.TextTruncate.AtEnd
			tpBtn.Parent = row
			tpBtn.MouseButton1Click:Connect(function()
				teleportTo(wp.cframe)
			end)

			local delBtn = Instance.new("TextButton")
			delBtn.Size = UDim2.new(0, 34, 1, -8)
			delBtn.Position = UDim2.new(1, -38, 0, 4)
			delBtn.BackgroundColor3 = THEME.PINK2
			delBtn.Text = "✕"
			delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			setFont(delBtn, "bold")
			delBtn.TextSize = 12
			delBtn.AutoButtonColor = false
			delBtn.Parent = row
			Instance.new("UICorner", delBtn).CornerRadius = UDim.new(1, 0)
			delBtn.MouseButton1Click:Connect(function()
				table.remove(Waypoints, i)
				rebuildWaypointList()
			end)
		end
	end
	rebuildWaypointList()
end -- 🛠 end waypoint list scope

-- ==================== PLAYER ====================
createSection(PagePlayer, "Movement · anti-cheat SAFE 🥷")
createToggle(PagePlayer, "🦘 Infinite Jump", THEME.B1, THEME.B2, setInfJump, "infjump")
createToggle(PagePlayer, "🛫 FLY MODE (undetectable)", THEME.GR1, THEME.GR2, setFly, "fly")

createSection(PagePlayer, "Speed & Gravity")
createSlider(PagePlayer, "Walk Speed", 8, 250, 16, THEME.B1, THEME.P1, function(value)
	setWalkSpeed(value)
end)
createButton(PagePlayer, "↺ Reset Walk Speed to 16", THEME.G1_LIGHT, THEME.G1_CARD, function()
	setWalkSpeed(16)
	notify("↺ speed", "walk speed reset to 16", THEME.B1, THEME.B2)
end)
createSlider(PagePlayer, "Gravity", 20, 400, math.floor(GRAV_DEFAULT), THEME.A2, THEME.P1, function(value)
	setGravity(value)
end)
createButton(PagePlayer, "↺ Reset Gravity to Default", THEME.G1_LIGHT, THEME.G1_CARD, function()
	setGravity(GRAV_DEFAULT)
	notify("↺ gravity", "gravity reset to default", THEME.A2, THEME.P1)
end)

createSection(PagePlayer, "Jump / Fly Settings")
createSlider(PagePlayer, "Jump Velocity", 20, 300, 60, THEME.B1, THEME.P1, function(value)
	JUMP_VELOCITY = value
end)
createSlider(PagePlayer, "Fly Speed", 10, 200, 50, THEME.GR1, THEME.A3, function(value)
	FLY_SPEED = value
end)

createSection(PagePlayer, "Safety Net 🛟")
createToggle(PagePlayer, "🛟 Void Safety (catch falls)", THEME.B1, THEME.B2, function(state)
	voidSafeEnabled = state
end, "voidsafe")

createSection(PagePlayer, "One-Shot Boosts")
createButton(PagePlayer, "🚀 Super Jump (one big hop!)", THEME.A3, THEME.PINK1, function()
	forceJump(JUMP_VELOCITY * 1.5)
end)

-- ==================== UTILITY ====================
createSection(PageSettings, "Performance ⚡")
createToggle(PageSettings, "⚡ FPS Boost (shadows/fog/particles off)", THEME.GR1, THEME.GR2, function(state)
	setFpsBoost(state)
end, "fpsboost")

createSection(PageSettings, "Config 💾")
local CONFIG_FILE = "ApplesModCloset_config.json"

local function hasFileApi()
	return type(writefile) == "function" and type(readfile) == "function"
end

local function buildConfigData()
	local data = { toggles = {}, settings = {}, waypoints = {} }
	for key, entry in pairs(ToggleRegistry) do
		data.toggles[key] = entry.get()
	end
	data.settings.walkSpeed = WALK_SPEED
	data.settings.flySpeed = FLY_SPEED
	data.settings.jumpVel = JUMP_VELOCITY
	data.settings.orbitR = ORBIT_RADIUS
	data.settings.orbitS = ORBIT_SPEED
	data.settings.gravity = workspace.Gravity
	for i, wp in ipairs(Waypoints) do
		local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = wp.cframe:GetComponents()
		data.waypoints[i] = {
			name = wp.name,
			c = { x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 },
		}
	end
	return data
end

local function applyConfigData(data)
	if type(data) ~= "table" then return end
	if type(data.toggles) == "table" then
		for key, on in pairs(data.toggles) do
			local entry = ToggleRegistry[key]
			if entry and type(on) == "boolean" then
				pcall(function() entry.set(on) end)
			end
		end
	end
	if type(data.settings) == "table" then
		local s = data.settings
		if type(s.walkSpeed) == "number" then setWalkSpeed(s.walkSpeed) end
		if type(s.flySpeed) == "number" then FLY_SPEED = s.flySpeed end
		if type(s.jumpVel) == "number" then JUMP_VELOCITY = s.jumpVel end
		if type(s.orbitR) == "number" then ORBIT_RADIUS = s.orbitR end
		if type(s.orbitS) == "number" then ORBIT_SPEED = s.orbitS end
		if type(s.gravity) == "number" then setGravity(s.gravity) end
	end
	if type(data.waypoints) == "table" then
		Waypoints = {}
		for _, w in ipairs(data.waypoints) do
			if type(w) == "table" and type(w.c) == "table" and #w.c >= 12 then
				local cf = CFrame.new(w.c[1], w.c[2], w.c[3],
					w.c[4], w.c[5], w.c[6], w.c[7], w.c[8], w.c[9], w.c[10], w.c[11], w.c[12])
				table.insert(Waypoints, { name = tostring(w.name or "Spot"), cframe = cf })
			end
		end
		rebuildWaypointList()
	end
end

createButton(PageSettings, "💾 Save Config (toggles + waypoints)", THEME.A3, THEME.A1, function()
	if not hasFileApi() then
		notify("💾 config", "your executor has no writefile/readfile", THEME.PINK2, THEME.P1)
		return
	end
	local ok = pcall(function()
		writefile(CONFIG_FILE, HttpService:JSONEncode(buildConfigData()))
	end)
	if ok then
		notify("💾 saved!", "config written to " .. CONFIG_FILE, THEME.A3, THEME.A1)
	else
		notify("💾 config", "write failed — executor blocked it", THEME.PINK2, THEME.P1)
	end
end)
createButton(PageSettings, "📂 Load Config", THEME.A3, THEME.A1, function()
	if not hasFileApi() then
		notify("📂 config", "your executor has no writefile/readfile", THEME.PINK2, THEME.P1)
		return
	end
	local ok, raw = pcall(function() return readfile(CONFIG_FILE) end)
	if not ok or type(raw) ~= "string" then
		notify("📂 config", "no saved config found yet — save one first", THEME.A3, THEME.A2)
		return
	end
	local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if okDec then
		applyConfigData(data)
		notify("📂 loaded!", "toggles + waypoints restored", THEME.A3, THEME.A1)
	else
		notify("📂 config", "config file was corrupted", THEME.PINK2, THEME.P1)
	end
end)

createSection(PageSettings, "Servers 🌐")
createButton(PageSettings, "🌐 Server Hop (new server, same game)", THEME.P1, THEME.P2, function()
	serverHop()
end)

createSection(PageSettings, "Bypass Status 🥷")
local execInfo = Instance.new("TextLabel")
execInfo.Size = UDim2.new(1, -8, 0, IS_MOBILE and 104 or 84)
execInfo.BackgroundColor3 = THEME.G1_CARD
execInfo.BackgroundTransparency = 0.15
execInfo.BorderSizePixel = 0
execInfo.TextColor3 = THEME.TEXT_DIM
setFont(execInfo, "body")
execInfo.TextSize = 11
execInfo.TextWrapped = true
execInfo.Text = "📱 Device: " .. DEVICE_LABEL .. " (touch=" .. tostring(IS_TOUCH) .. ", keys=" .. tostring(HAS_KEYS) .. ")"
	.. "\n🥷 IDontLikeHackers: disabled + destroyed"
	.. "\n🛫 Fly: LinearVelocity + AlignOrientation (undetectable)"
	.. "\n🕵️ " .. EXECUTOR_NAME .. " · via " .. parentedTo
	.. "\nfiretouchinterest: " .. (HAS_FIRETOUCH and "✅" or "❌ fallback")
execInfo.LayoutOrder = nextOrder(PageSettings)
execInfo.Parent = PageSettings
Instance.new("UICorner", execInfo).CornerRadius = UDim.new(0, 12)

createSection(PageSettings, "Executor Info 🕵️")
createButton(PageSettings, "📋 Copy Executor Info", THEME.A3, THEME.A1, function()
	local info = "Apple's Mod Closet v8.0.2 | Executor: " .. EXECUTOR_NAME
		.. " | Device: " .. DEVICE_LABEL
		.. " | Parented: " .. parentedTo
		.. " | Place: " .. game.PlaceId .. " | Player: " .. LocalPlayer.Name
	if type(setclipboard) == "function" then
		setclipboard(info)
		notify("📋 copied!", "executor info in clipboard", THEME.A3, THEME.A1)
	end
end)

createSection(PageSettings, "Anti-Report")
createToggle(PageSettings, "🤖 Randomized Delays (human-like)", THEME.A3, THEME.A1, function(state)
	RANDOM_DELAY_ENABLED = state
end, "delays")
createSection(PageSettings, "Session")
createToggle(PageSettings, "💤 Anti-AFK (never get kicked)", THEME.A3, THEME.A2, setAntiAFK, "antiafk")
createToggle(PageSettings, "📊 Topbar Icons (when available)", THEME.B1, THEME.B2, function() end, "topbar")
createButton(PageSettings, "🔄 Rejoin Server", THEME.PINK1, THEME.PINK2, function()
	TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)

-- ===== TOPBAR FORWARD DECLS =====
local topbarIcons = {}
local topbarReady = false
local topbarSyncing = false
local fabHolder = nil
local buildTopbarIcons
local syncTopbarWindowState = function() end

local function shutdown()
	farmActive = false
	rainActive = false
	voidSafeEnabled = false
	setESP(false)
	setPlayerESP(false)
	setClickTP(false)
	setFpsBoost(false)
	setNoclip(false)
	setSpin(false)
	setFling(false)
	if AntiAFKConn then AntiAFKConn:Disconnect() AntiAFKConn = nil end
	if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
	if spasmConn then spasmConn:Disconnect() spasmConn = nil end
	if spasmVel then spasmVel:Destroy() spasmVel = nil end
	if orbitConn then orbitConn:Disconnect() orbitConn = nil end
	clearFlyBodies()
	stopOrbit()
	for _, conn in ipairs(cleanupConns) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(cleanupConns)
	pcall(function() setGravity(GRAV_DEFAULT) end)
	pcall(function() CAS:UnbindAction("AMC_OpenCmd") end)
	pcall(function() CAS:UnbindAction("AMC_ToggleWindow") end)
	for _, entry in ipairs(topbarIcons) do
		pcall(function() entry.ref:destroy() end)
		pcall(function() entry.ref:remove() end)
	end
	table.clear(topbarIcons)
	ScreenGui:Destroy()
end

createButton(PageSettings, "❌ Unload Apple's Mod Closet", THEME.P1, THEME.P2, function()
	shutdown()
end)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -8, 0, 58)
infoLabel.BackgroundColor3 = THEME.G1_CARD
infoLabel.BackgroundTransparency = 0.15
infoLabel.BorderSizePixel = 0
infoLabel.TextColor3 = THEME.TEXT_DIM
setFont(infoLabel, "body")
infoLabel.TextSize = 11
infoLabel.TextWrapped = true
infoLabel.Text = "🍎 Apple's Mod Closet v8.0.2 · Secret Staycation 🍫"
	.. "\n⌨️ RightShift / F2 / K = commands · RightCtrl / F3 = hide"
	.. "\n🖱️ Ctrl + Click = teleport · 💾 configs save between sessions"
infoLabel.LayoutOrder = 99
infoLabel.Parent = PageSettings
Instance.new("UICorner", infoLabel).CornerRadius = UDim.new(0, 12)

-- ================================================================
--  ⌨️  COMMAND MODE
-- ================================================================
local function cmdFindPlayer(query)
	if not query or query == "" then return nil end
	query = query:lower()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower() == query then return p end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():sub(1, #query) == query then return p end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if string.find(p.Name:lower(), query, 1, true) then return p end
	end
	return nil
end

local commandList = {}
local function addCommand(names, usage, desc, run)
	table.insert(commandList, { names = names, usage = usage, desc = desc, run = run })
end

local function isOn(key)
	local t = ToggleRegistry[key]
	return t and t.get() or false
end
local function setFeature(key, on)
	local t = ToggleRegistry[key]
	if not t then
		notify("⌨️ command mode", "unknown feature: " .. key, THEME.PINK2, THEME.P1)
		return
	end
	t.set(on)
	notify("⌨️ " .. key, on and "turned ON ✅" or "turned OFF ⛔",
		on and THEME.GR1 or THEME.PINK2, on and THEME.GR2 or THEME.PINK1)
end

local function showHelp()
	local helpW = IS_MOBILE and 340 or 470
	local HW = Instance.new("Frame")
	HW.Size = UDim2.new(0, helpW, 0, 400)
	HW.Position = UDim2.new(0.5, -helpW / 2, 0.5, -200)
	HW.BackgroundColor3 = THEME.G1_DARK
	HW.BorderSizePixel = 0
	HW.ZIndex = 700
	HW.Parent = ScreenGui
	Instance.new("UICorner", HW).CornerRadius = UDim.new(0, 16)
	local hs = Instance.new("UIStroke")
	hs.Color = THEME.P1
	hs.Thickness = 1.5
	hs.Transparency = 0.3
	hs.Parent = HW

	local ht = Instance.new("TextLabel")
	ht.Size = UDim2.new(1, -50, 0, 34)
	ht.Position = UDim2.new(0, 12, 0, 8)
	ht.BackgroundTransparency = 1
	ht.Text = "⌨️ Command Mode — all commands"
	ht.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(ht, "head")
	ht.TextSize = 15
	ht.TextXAlignment = Enum.TextXAlignment.Left
	ht.TextTruncate = Enum.TextTruncate.AtEnd
	ht.ZIndex = 701
	ht.Parent = HW

	local hx = Instance.new("TextButton")
	hx.Size = UDim2.new(0, 32, 0, 32)
	hx.Position = UDim2.new(1, -40, 0, 10)
	hx.BackgroundColor3 = THEME.PINK2
	hx.Text = "✕"
	hx.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(hx, "bold")
	hx.TextSize = 12
	hx.ZIndex = 701
	hx.Parent = HW
	Instance.new("UICorner", hx).CornerRadius = UDim.new(1, 0)
	hx.MouseButton1Click:Connect(function() HW:Destroy() end)

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, -24, 1, -60)
	list.Position = UDim2.new(0, 12, 0, 48)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = SCROLLBAR
	list.ScrollBarImageColor3 = THEME.P2
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.ZIndex = 701
	list.Parent = HW
	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 6)
	ll.Parent = list

	for _, cmd in ipairs(commandList) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 40)
		row.BackgroundColor3 = THEME.G1_CARD
		row.BackgroundTransparency = 0.15
		row.BorderSizePixel = 0
		row.Parent = list
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
		local u = Instance.new("TextLabel")
		u.Size = UDim2.new(1, -16, 0, 20)
		u.Position = UDim2.new(0, 8, 0, 2)
		u.BackgroundTransparency = 1
		u.Text = cmd.usage
		u.TextColor3 = THEME.A3
		setFont(u, "bold")
		u.TextSize = 11
		u.TextXAlignment = Enum.TextXAlignment.Left
		u.TextTruncate = Enum.TextTruncate.AtEnd
		u.Parent = row
		local d = Instance.new("TextLabel")
		d.Size = UDim2.new(1, -16, 0, 16)
		d.Position = UDim2.new(0, 8, 0, 22)
		d.BackgroundTransparency = 1
		d.Text = cmd.desc
		d.TextColor3 = THEME.TEXT_DIM
		setFont(d, "body")
		d.TextSize = 10
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.TextTruncate = Enum.TextTruncate.AtEnd
		d.Parent = row
	end
end

addCommand({ "help", "cmds" }, "help", "show every command", function() showHelp() end)

addCommand({ "tp" }, "tp <player>", "teleport INTO a player", function(args)
	local p = cmdFindPlayer(args[1])
	if not p then notify("⌨️ tp", "player not found: " .. tostring(args[1] or "?"), THEME.PINK2, THEME.P1) return end
	if p.Character then
		local tRoot = p.Character:FindFirstChild("HumanoidRootPart") or p.Character.PrimaryPart
		if tRoot then
			teleportTo(tRoot.CFrame, 0)
			notify("⌨️ tp", "teleported into " .. p.Name, THEME.A1, THEME.A2)
		end
	end
end)

addCommand({ "tpall" }, "tpall", "teleport to every player", function()
	task.spawn(function()
		local n = teleportToAllPlayers()
		notify("⚡ whoosh!", "visited " .. tostring(n or 0) .. " players", THEME.A1, THEME.A2)
	end)
end)

addCommand({ "tprand", "tprandom" }, "tprand", "teleport to a random player", function()
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(others, p) end
	end
	if #others == 0 then notify("⌨️ tprand", "no other players!", THEME.A3, THEME.A2) return end
	local p = others[math.random(#others)]
	if p.Character then
		local tRoot = p.Character:FindFirstChild("HumanoidRootPart") or p.Character.PrimaryPart
		if tRoot then teleportTo(tRoot.CFrame, 0) end
	end
end)

addCommand({ "tppos" }, "tppos <x> <y> <z>", "teleport to coordinates", function(args)
	local x, y, z = tonumber(args[1]), tonumber(args[2]), tonumber(args[3])
	if x and y and z then
		teleportTo(CFrame.new(x, y, z), 0)
		notify("⌨️ tppos", "moved to " .. x .. ", " .. y .. ", " .. z, THEME.B1, THEME.B2)
	else
		notify("⌨️ tppos", "usage: tppos <x> <y> <z>", THEME.PINK2, THEME.P1)
	end
end)

addCommand({ "back" }, "back", "go back to your last position", function()
	if lastSafeCFrame then
		teleportTo(lastSafeCFrame, 0)
		notify("↩️ whoosh!", "back where you were", THEME.B1, THEME.B2)
	else
		notify("↩️ back", "no previous position yet", THEME.A3, THEME.A2)
	end
end)

addCommand({ "foods", "tpfoods" }, "foods", "teleport to all foods", function()
	task.spawn(function() teleportToAllFoods() end)
	notify("🍕 whoosh!", "visiting all foods...", THEME.A1, THEME.A2)
end)

addCommand({ "collect" }, "collect", "collect all foods instantly", function()
	getCharacter()
	if not RootPart then return end
	if HAS_FIRETOUCH then
		local n = 0
		for _, food in ipairs(getFoods()) do
			if food and food.Parent then
				canFireTouch(food, RootPart, 0)
				canFireTouch(food, RootPart, 1)
				n += 1
			end
		end
		notify("🍩 yum!", "touched " .. n .. " foods instantly", THEME.A3, THEME.A1)
	else
		task.spawn(teleportToAllFoods)
	end
end)

addCommand({ "speed" }, "speed <8-250>", "set walk speed", function(args)
	local n = tonumber(args[1] or "")
	if n then
		setWalkSpeed(math.clamp(n, 8, 250))
		notify("🏃 speed", "walk speed = " .. WALK_SPEED, THEME.B1, THEME.P1)
	end
end)

addCommand({ "grav", "gravity" }, "grav <20-400>", "set gravity", function(args)
	local n = tonumber(args[1] or "")
	if n then
		setGravity(math.clamp(n, 20, 400))
		notify("🌍 gravity", "gravity = " .. math.floor(math.clamp(n, 20, 400)), THEME.A2, THEME.P1)
	end
end)

addCommand({ "hop", "serverhop" }, "hop", "jump to a different server", function()
	serverHop()
end)

for _, keyName in ipairs({ "esp", "pesp", "farm", "fly", "infjump", "noclip", "spasm", "spin", "fling", "rain", "antiafk", "delays", "topbar", "clicktp", "voidsafe", "fpsboost" }) do
	addCommand({ keyName }, keyName, "toggle " .. keyName .. " on/off", function()
		setFeature(keyName, not isOn(keyName))
	end)
end

addCommand({ "orbit" }, "orbit <player> [speed] [radius]", "orbit someone", function(args)
	local p = cmdFindPlayer(args[1])
	if not p then
		notify("🪐 orbit", "player not found: " .. tostring(args[1] or "?"), THEME.PINK2, THEME.P1)
		return
	end
	local speed = math.clamp(tonumber(args[2] or "") or ORBIT_SPEED, 1, 10)
	local radius = math.clamp(tonumber(args[3] or "") or ORBIT_RADIUS, 3, 25)
	startOrbit(p.Name, radius, speed)
	notify("🪐 orbit", "orbiting " .. p.Name .. " · speed " .. speed .. " · radius " .. radius, THEME.P1, THEME.P2)
end)
addCommand({ "stoporbit" }, "stoporbit", "stop orbiting", function()
	stopOrbit()
	notify("🪐 orbit", "stopped", THEME.P1, THEME.P2)
end)
addCommand({ "orbitdist" }, "orbitdist <3-25>", "set orbit distance", function(args)
	local n = tonumber(args[1] or "")
	if n then
		ORBIT_RADIUS = math.clamp(n, 3, 25)
		notify("🪐", "distance = " .. ORBIT_RADIUS, THEME.A2, THEME.P1)
	end
end)
addCommand({ "orbitspeed" }, "orbitspeed <1-10>", "set orbit speed", function(args)
	local n = tonumber(args[1] or "")
	if n then
		ORBIT_SPEED = math.clamp(n, 1, 10)
		notify("🪐", "speed = " .. ORBIT_SPEED, THEME.A2, THEME.P1)
	end
end)

addCommand({ "flyspeed", "fspeed" }, "flyspeed <10-200>", "set fly speed", function(args)
	local n = tonumber(args[1] or "")
	if n then
		FLY_SPEED = math.clamp(n, 10, 200)
		notify("🛫 fly", "fly speed = " .. FLY_SPEED, THEME.GR1, THEME.A3)
	end
end)
addCommand({ "jumpvel", "jv" }, "jumpvel <20-300>", "set jump velocity", function(args)
	local n = tonumber(args[1] or "")
	if n then
		JUMP_VELOCITY = math.clamp(n, 20, 300)
		notify("🦘 jump", "jump velocity = " .. JUMP_VELOCITY, THEME.B1, THEME.P1)
	end
end)
addCommand({ "rocket" }, "rocket", "launch yourself into the sky", function() forceJump(250) end)

addCommand({ "say", "chat" }, "say <message>", "send a chat message", function(_, rest)
	if rest ~= "" then fakeChat(rest) end
end)

addCommand({ "wp" }, "wp save/go/list/del ...", "manage waypoints", function(args, rest)
	local sub = (args[1] or ""):lower()
	if sub == "save" then
		local name = rest:sub(#"save" + 2)
		if name == "" then name = "Spot #" .. tostring(#Waypoints + 1) end
		getCharacter()
		table.insert(Waypoints, { name = name, cframe = RootPart and RootPart.CFrame or CFrame.new() })
		rebuildWaypointList()
		notify("📍 saved!", name, THEME.GR1, THEME.GR2)
	elseif sub == "go" then
		local q = args[2]
		if not q then return end
		local idx = tonumber(q)
		if not idx then
			for i, wp in ipairs(Waypoints) do
				if string.find(wp.name:lower(), q:lower(), 1, true) then
					idx = i
					break
				end
			end
		end
		if idx and Waypoints[idx] then
			teleportTo(Waypoints[idx].cframe)
			notify("📍 whoosh!", Waypoints[idx].name, THEME.GR1, THEME.GR2)
		else
			notify("📍 wp", "no waypoint: " .. q, THEME.PINK2, THEME.P1)
		end
	elseif sub == "list" then
		if #Waypoints == 0 then notify("📍 wp", "no waypoints yet", THEME.A3, THEME.A2) end
		for i, wp in ipairs(Waypoints) do
			task.delay(i * 0.12, function()
				notify("📍 " .. i .. " — " .. wp.name, "wp go " .. i, THEME.B1, THEME.B2)
			end)
		end
	elseif sub == "del" then
		local idx = tonumber(args[2] or "")
		if idx and Waypoints[idx] then
			notify("📍 deleted", Waypoints[idx].name, THEME.PINK1, THEME.PINK2)
			table.remove(Waypoints, idx)
			rebuildWaypointList()
		end
	else
		notify("📍 wp", "usage: wp save/go/list/del", THEME.A3, THEME.A2)
	end
end)

addCommand({ "rejoin" }, "rejoin", "rejoin the server", function()
	TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)

addCommand({ "unload" }, "unload", "turn everything off, remove GUI", function()
	for _, k in ipairs({ "esp", "pesp", "farm", "rain", "fly", "spasm", "spin", "fling", "noclip", "infjump", "antiafk", "clicktp", "fpsboost" }) do
		if isOn(k) then setFeature(k, false) end
	end
	stopOrbit()
	notify("👋 bye!", "unloading Apple's Mod Closet...", THEME.P1, THEME.P2)
	task.delay(0.5, shutdown)
end)

-- ===== PARSER =====
local function runCommand(raw)
	raw = (raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then return end
	local first = raw:match("^(%S+)")
	if not first then return end
	local rest = raw:sub(#first + 1):gsub("^%s+", "")
	local args = {}
	for w in rest:gmatch("%S+") do table.insert(args, w) end
	local lower = first:lower()
	for _, cmd in ipairs(commandList) do
		for _, alias in ipairs(cmd.names) do
			if alias == lower then
				local ok, err = pcall(cmd.run, args, rest)
				if not ok then
					notify("⌨️ command error", tostring(err):sub(1, 60), THEME.PINK2, THEME.PINK1)
				end
				return
			end
		end
	end
	notify("⌨️ command mode", "unknown: " .. lower .. " — try help", THEME.PINK2, THEME.P1)
end

-- ===== COMMAND BAR =====
local cmdBarOpen = false
local openCmdBar
local toggleWindow

local function closeCmdBar()
	local bar = ScreenGui:FindFirstChild("CmdBar")
	if bar then bar:Destroy() end
	cmdBarOpen = false
end

openCmdBar = function()
	if cmdBarOpen then return end
	cmdBarOpen = true

	local bar = Instance.new("Frame")
	bar.Name = "CmdBar"
	bar.ZIndex = 800
	bar.Active = true
	bar.BorderSizePixel = 0
	bar.BackgroundColor3 = THEME.G1_DARK
	bar.BackgroundTransparency = 0.03
	bar.Parent = ScreenGui
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 14)
	local bs = Instance.new("UIStroke")
	bs.Color = THEME.P1
	bs.Thickness = 1.5
	bs.Transparency = 0.2
	bs.Parent = bar

	if IS_MOBILE then
		bar.Size = UDim2.new(1, -24, 0, 50)
		bar.Position = UDim2.new(0.5, 0, 1, -132)
	else
		bar.Size = UDim2.new(0, 520, 0, 52)
		bar.Position = UDim2.new(0.5, -260, 0, 24)
	end

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.new(0, 34, 1, 0)
	tag.Position = UDim2.new(0, 4, 0, 0)
	tag.BackgroundTransparency = 1
	tag.Text = "⌨️"
	tag.TextSize = 16
	tag.TextColor3 = THEME.P1
	tag.ZIndex = 801
	tag.Parent = bar

	local goBtn = Instance.new("TextButton")
	goBtn.Size = UDim2.new(0, IS_MOBILE and 46 or 0, 1, -16)
	goBtn.AnchorPoint = Vector2.new(1, 0)
	goBtn.Position = UDim2.new(1, -8, 0, 8)
	goBtn.BackgroundColor3 = THEME.GR1
	goBtn.Text = "GO"
	goBtn.TextColor3 = Color3.fromRGB(15, 15, 15)
	setFont(goBtn, "head")
	goBtn.TextSize = 13
	goBtn.AutoButtonColor = false
	goBtn.Visible = IS_MOBILE
	goBtn.ZIndex = 801
	goBtn.Parent = bar
	Instance.new("UICorner", goBtn).CornerRadius = UDim.new(1, 0)

	local esc = Instance.new("TextButton")
	esc.Size = UDim2.new(0, 34, 1, -16)
	esc.AnchorPoint = Vector2.new(1, 0)
	esc.Position = UDim2.new(1, IS_MOBILE and -58 or -8, 0, 8)
	esc.BackgroundColor3 = THEME.PINK2
	esc.Text = "✕"
	esc.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(esc, "bold")
	esc.TextSize = 12
	esc.ZIndex = 801
	esc.Parent = bar
	Instance.new("UICorner", esc).CornerRadius = UDim.new(1, 0)

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, IS_MOBILE and -150 or -92, 1, -16)
	box.Position = UDim2.new(0, 38, 0, 8)
	box.BackgroundColor3 = THEME.G2_CARD
	box.BorderSizePixel = 0
	box.PlaceholderText = IS_MOBILE and "command... (help)" or "type a command... (help for list)"
	box.PlaceholderColor3 = THEME.TEXT_DIM
	box.Text = ""
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	setFont(box, "body")
	box.TextSize = 14
	box.ClearTextOnFocus = false
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ZIndex = 801
	box.Parent = bar
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

	local submitted = false
	local function submit()
		if submitted then return end
		submitted = true
		local txt = box.Text
		if txt ~= "" then
			task.spawn(runCommand, txt)
		end
		closeCmdBar()
	end

	box.FocusLost:Connect(function(enter)
		if enter then
			submit()
		end
	end)
	goBtn.MouseButton1Click:Connect(submit)
	esc.MouseButton1Click:Connect(closeCmdBar)
	bar.Destroying:Connect(function() cmdBarOpen = false end)

	task.defer(function()
		task.wait(IS_MOBILE and 0.35 or 0.05)
		pcall(function() box:CaptureFocus() end)
	end)
end

toggleWindow = function()
	Main.Visible = not Main.Visible
	if Main.Visible then
		Main.Position = restingPos() - UDim2.fromOffset(0, 40)
		TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = restingPos()
		}):Play()
	end
	syncTopbarWindowState()
end

-- ⌨️ hardware keys — now actually works because CAS is defined
pcall(function()
	local function onCmd(_, state)
		if state == Enum.UserInputState.Begin then openCmdBar() end
		return Enum.ContextActionResult.Sink
	end
	local function onToggle(_, state)
		if state == Enum.UserInputState.Begin then toggleWindow() end
		return Enum.ContextActionResult.Sink
	end
	CAS:BindActionAtPriority("AMC_OpenCmd", onCmd, false, 3000,
		Enum.KeyCode.RightShift, Enum.KeyCode.F2, Enum.KeyCode.K)
	CAS:BindActionAtPriority("AMC_ToggleWindow", onToggle, false, 3000,
		Enum.KeyCode.RightControl, Enum.KeyCode.F3)
end)

-- FIX: tracked
track(UIS.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if input.KeyCode == Enum.KeyCode.Escape and cmdBarOpen then
		closeCmdBar()
	end
end))

-- ================================================================
--  📱 FLOATING BUTTONS (fallback if topbar unavailable)
-- ================================================================
fabHolder = Instance.new("Frame")
fabHolder.Name = "AMC_FABs"
fabHolder.BackgroundTransparency = 1
fabHolder.Size = UDim2.new(0, 60, 0, 130)
fabHolder.AnchorPoint = Vector2.new(1, 1)
fabHolder.Position = UDim2.new(1, -12, 1, -12)
fabHolder.ZIndex = 900
fabHolder.Parent = ScreenGui

local fabMoved = false

local function makeFAB(emoji, order, color, onTap)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 54, 0, 54)
	b.Position = UDim2.new(0.5, -27, 0, order * 62)
	b.BackgroundColor3 = color
	b.BackgroundTransparency = 0.08
	b.Text = emoji
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 22
	b.AutoButtonColor = false
	b.ZIndex = 901
	b.Parent = fabHolder
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Thickness = 1.5
	s.Transparency = 0.5
	s.Parent = b

	b.MouseButton1Click:Connect(function()
		if fabMoved then return end
		pcall(onTap)
	end)
	return b
end

makeFAB("⌨️", 0, THEME.P2, function() openCmdBar() end)
makeFAB("🍎", 1, THEME.A1, function() toggleWindow() end)

do
	local fDrag, fStart, fStartPos
	fabHolder.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			fDrag = true
			fabMoved = false
			fStart = input.Position
			fStartPos = fabHolder.Position
		end
	end)
	-- FIX: tracked
	track(UIS.InputChanged:Connect(function(input)
		if not fDrag then return end
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - fStart
			if delta.Magnitude > 6 then fabMoved = true end
			fabHolder.Position = UDim2.new(
				fStartPos.X.Scale, fStartPos.X.Offset + delta.X,
				fStartPos.Y.Scale, fStartPos.Y.Offset + delta.Y)
		end
	end))
	-- FIX: tracked
	track(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			fDrag = false
			task.delay(0.05, function() fabMoved = false end)
		end
	end))
end

-- ================================================================
--  📊 TOPBARPLUS INTEGRATION
-- ================================================================
local function validIconModule(mod)
	return type(mod) == "table" and (type(mod.new) == "function" or type(mod.Icon) == "table")
end

local function findModuleNamed(root, name)
	if not root then return nil end
	local direct = root:FindFirstChild(name, true)
	if direct and direct:IsA("ModuleScript") then return direct end
	return nil
end

local function tryRequirePath(root, name)
	local obj = findModuleNamed(root, name)
	if not obj then return nil end
	local ok, mod = pcall(require, obj)
	if ok and validIconModule(mod) then return mod end
	return nil
end

local NANOBLOX_URLS = {
	"https://cdn.nanoblox.com/topbarplus/source.lua",
	"https://cdn.nanoblox.com/topbarplus",
}

local function tryLoadstring()
	if type(loadstring) ~= "function" or type(game.HttpGet) ~= "function" then
		return nil
	end
	for _, url in ipairs(NANOBLOX_URLS) do
		local ok, src = pcall(function() return game:HttpGet(url) end)
		if ok and type(src) == "string" and #src > 100 then
			local fn = loadstring(src)
			if fn then
				local ran, ret = pcall(fn)
				if ran and validIconModule(ret) then return ret end
				local g = safeGenv()
				for _, k in ipairs({ "Icon", "TopbarPlus" }) do
					if validIconModule(g[k]) then return g[k] end
				end
			end
		end
	end
	return nil
end

local PUBLIC_IDS = { 11146663271 }

local function resolveIconModule()
	local rs = game:GetService("ReplicatedStorage")
	for _, name in ipairs({ "TopbarPlus", "Icon" }) do
		local m = tryRequirePath(rs, name)
		if m then return m, "ReplicatedStorage." .. name end
	end
	for _, rootName in ipairs({ "PlayerScripts", "PlayerGui" }) do
		local root = LocalPlayer:FindFirstChild(rootName)
		for _, name in ipairs({ "TopbarPlus", "Icon" }) do
			local m = tryRequirePath(root, name)
			if m then return m, rootName .. "." .. name end
		end
	end
	local loaded = tryLoadstring()
	if loaded then return loaded, "cdn" end
	for _, id in ipairs(PUBLIC_IDS) do
		local ok, mod = pcall(require, id)
		if ok and validIconModule(mod) then return mod, "asset " .. tostring(id) end
	end
	return nil, "none"
end

local function bindIcon(icon, event, fn)
	local ok = pcall(function() icon:bindEvent(event, fn) end)
	if ok then return end
	pcall(function() icon.clicked:Connect(fn) end)
end

local function styleTopbarIcon(icon, label, caption, order)
	local tries = {
		function() icon:setText(label) end,
		function() icon:setLabel(label) end,
		function() icon:setCaption(caption) end,
		function() icon:setTip(caption) end,
		function() icon:setOrder(order) end,
		function() icon:setCornerRadius(UDim.new(1, 0)) end,
		function() icon:autoDeselect(false) end,
	}
	for _, f in ipairs(tries) do pcall(f) end
end

local function newIcon(factory)
	local ok, icon = pcall(factory)
	if ok and type(icon) == "table" then return icon end
	return nil
end

buildTopbarIcons = function()
	if topbarReady then return true end
	local mod, source = resolveIconModule()
	if not mod then
		print("[AMC] topbar: TopbarPlus not found — keeping FABs")
		return false
	end
	local factory = mod.new or (type(mod.Icon) == "table" and mod.Icon.new)
	if type(factory) ~= "function" then
		print("[AMC] topbar: module has no icon factory — keeping FABs")
		return false
	end

	local probe = newIcon(function() return factory() end)
	if not probe then
		print("[AMC] topbar: Icon.new() threw — keeping FABs")
		return false
	end
	pcall(function() probe:destroy() end)
	pcall(function() probe:remove() end)

	print("[AMC] topbar: TopbarPlus via " .. source)

	local appleIcon = newIcon(function() return factory() end)
	local cmdIcon = newIcon(function() return factory() end)
	if not appleIcon or not cmdIcon then
		print("[AMC] topbar: icon creation failed mid-way — reverting")
		pcall(function() if appleIcon then appleIcon:destroy() end end)
		return false
	end

	styleTopbarIcon(appleIcon, "🍎", "Apple's Mod Closet (RightCtrl)", 1)
	bindIcon(appleIcon, "selected", function()
		if topbarSyncing then return end
		if not Main.Visible then toggleWindow() end
	end)
	bindIcon(appleIcon, "deselected", function()
		if topbarSyncing then return end
		if Main.Visible then toggleWindow() end
	end)

	styleTopbarIcon(cmdIcon, "⌨️", "Commands (RightShift)", 2)
	bindIcon(cmdIcon, "selected", function()
		if topbarSyncing then return end
		openCmdBar()
		task.delay(0.15, function()
			topbarSyncing = true
			pcall(function() cmdIcon:deselect() end)
			task.delay(0.1, function() topbarSyncing = false end)
		end)
	end)

	topbarIcons[1] = { ref = appleIcon }
	topbarIcons[2] = { ref = cmdIcon }
	topbarReady = true

	if fabHolder then fabHolder.Visible = false end
	local t = ToggleRegistry["topbar"]
	if t and not t.get() then t.set(true) end
	notify("📊 topbar", "icons added to the top bar", THEME.B1, THEME.B2)
	return true
end

syncTopbarWindowState = function()
	if not topbarReady or topbarSyncing then return end
	local apple = topbarIcons[1] and topbarIcons[1].ref
	if not apple then return end
	topbarSyncing = true
	pcall(function()
		if Main.Visible then apple:select() else apple:deselect() end
	end)
	task.delay(0.12, function() topbarSyncing = false end)
end

local topbarTries = 0
task.spawn(function()
	while topbarTries < 12 do
		topbarTries += 1
		if buildTopbarIcons() then break end
		task.wait(topbarTries <= 4 and 2 or 5)
	end
end)

createSection(PageSettings, "⌨️ Command Mode")
createButton(PageSettings, "⌨️ Open Command Bar", THEME.P1, THEME.P2, function()
	openCmdBar()
end)
createSection(PageSettings, "Window")
createButton(PageSettings, "👁️ Show / Hide Window", THEME.B1, THEME.B2, function()
	toggleWindow()
end)

-- ===== TAB SWITCHING =====
local pages = { PageTeleport, PageFood, PageFun, PageWaypoints, PagePlayer, PageSettings }
-- (tabBtns already exists from the sidebar section in Part 1)

local function selectTab(index)
	for i, page in ipairs(pages) do
		page.Visible = (i == index)
		local btn = tabBtns[i]
		if i == index then
			TweenService:Create(btn, TweenInfo.new(0.2), {
				BackgroundColor3 = THEME.A1,
				BackgroundTransparency = 0,
				TextColor3 = Color3.fromRGB(255, 255, 255)
			}):Play()
		else
			TweenService:Create(btn, TweenInfo.new(0.2), {
				BackgroundColor3 = THEME.G1_CARD,
				BackgroundTransparency = 0.25,
				TextColor3 = THEME.TEXT_DIM
			}):Play()
		end
	end
end

for i, btn in ipairs(tabBtns) do
	btn.MouseButton1Click:Connect(function() selectTab(i) end)
end
selectTab(1)

-- ===== LAYOUT START =====
Main.AnchorPoint = IS_MOBILE and Vector2.new(0.5, 0) or Vector2.new(0, 0)
applyLayout()
Main.Position = restingPos() - UDim2.fromOffset(0, 600)
TweenService:Create(Main, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Position = restingPos()
}):Play()

if IS_MOBILE then
	local camConn = nil
	local function hook()
		if camConn then camConn:Disconnect() end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)
		end
	end
	hook()
	track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook))
end

-- ================================================================
--  🍎 APPLE ASSISTANT — the Apple from Secret Staycation helps you!
-- ================================================================
do
	local APPLE_IMG = "rbxassetid://129174339835839"
	local API_KEY = AQ.Ab8RN6KPu_tjcx2m6wQOfJlvank_MxnS6AOZuuxCELA3waOdEg

	-- ===== 🧠 OFFLINE APPLE BRAIN =====
	local brain = {
		{ q = { "teleport", "tp ", "tp", "warp" },
		  a = "Teleporting! Open the ⚡ Teleport tab to visit players, or type commands like 'tp <name>' in the command bar (RightShift). Ctrl+Click on the ground teleports you there instantly. 'back' returns you to your last spot! 🍎" },
		{ q = { "farm", "auto", "collect", "grind" },
		  a = "Auto-Farm is in the 🍕 Foods tab! It flies you to every food continuously — toggle '♻️ Auto-Farm Foods'. For a quick snack run, '🎯 Collect 25 NEAREST Foods' grabs what's closest. Pro tip: enable 🤖 Randomized Delays in Utility to look natural! 😉" },
		{ q = { "esp", "see through", "highlight" },
		  a = "ESP highlights things through walls! 👁️ Food ESP colors every food, 👥 Player ESP outlines other players in blue. Both live in the 🍕 Foods tab. Fun fact: I'm capped at 30 highlights because Roblox gets grumpy above that! 🍎" },
		{ q = { "fly", "flying" },
		  a = "FLY MODE! 🛫 Toggle it in the 🏃 Player tab, then: WASD to move, Space up, Shift down. On mobile, drag on the screen! Adjust Fly Speed with the slider. It uses physics forces so it's nice and smooth. Up, up and away~ 🍎" },
		{ q = { "noclip", "through wall", "walls" },
		  a = "Noclip lets you walk through walls like a ghost! 👻 It remembers every part's original collision so walls come back when you turn it off. Toggle it in the 🎉 Fun tab. Careful not to noclip into the void — that's what 🛟 Void Safety is for!" },
		{ q = { "waypoint", "place", "save location", "marker" },
		  a = "Waypoints are in the 📍 Places tab! Stand somewhere cool, hit 'SAVE Waypoint Here', and it's saved forever — they even survive relogging if you 💾 Save Config. Then click them to zip back anytime! 📍" },
		{ q = { "command", "cmd", "how do i use" },
		  a = "Press RightShift (or F2 or K) to open the ⌨️ command bar! Type 'help' to see EVERYTHING. Try: tp, foods, speed 50, fly, orbit <player>, hop, wp save... The command bar is honestly my favorite closet feature! ⌨️🍎" },
		{ q = { "speed", "walk", "fast", "run" },
		  a = "Walk Speed slider is in the 🏃 Player tab — default is 16, you can go up to 250! Your speed now survives respawning too. 'speed 50' in the command bar works as well. Zoom zoom! 🏃💨" },
		{ q = { "orbit", "circle", "around player" },
		  a = "Orbiting! 🪐 Pick a player in the 🎉 Fun tab and you'll circle around them like a little moon. Adjust distance and speed with the sliders. 'orbit <player> 5 10' = speed 5, radius 10. It's adorably chaotic!" },
		{ q = { "config", "save settings", "remember" },
		  a = "💾 Save Config (in ⚙️ Utility) writes your toggles, sliders AND waypoints to a file! Next session, hit 📂 Load Config and everything's back. Needs an executor with writefile support. Tidy closet = tidy settings! 🍎" },
		{ q = { "server", "hop", "switch server", "lag" },
		  a = "Server Hop (⚙️ Utility) finds a fresh server and teleports you there — great for farming food respawns or escaping lag! 'hop' in the command bar works too. 🌐" },
		{ q = { "afk", "kick", "idle" },
		  a = "💤 Anti-AFK (⚙️ Utility) keeps you from getting kicked while idle — it subtly wiggles your camera so Roblox thinks you're active. Perfect for overnight farming runs! 💤" },
		{ q = { "jump", "inf jump", "infinite" },
		  a = "🦘 Infinite Jump in the 🏃 Player tab — jump mid-air as many times as you want! Tune Jump Velocity with the slider, or hit 🚀 Super Jump / ROCKET LAUNCH for one massive hop! 🚀" },
		{ q = { "hide", "close menu", "minimize" },
		  a = "RightCtrl or F3 hides/shows the whole window! On mobile, tap the 🍎 floating button. The ⌨️ button opens commands. I'm always here in the closet even when hidden~ 🍎" },
		{ q = { "apple", "who are you", "your name", "hello", "hi", "hey" },
		  a = { "Hi hi! I'm the Apple from Secret Staycation! 🍎 Ask me about ANY feature — teleporting, farming, flying, commands... I know all the closet secrets!",
			    "Heyyy! 🍎 Apple here, your staycation guide! Try asking 'how does farming work' or 'what commands are there'!",
			    "Hii! 🍎 I live in this mod closet full-time. Rent is paid in pancakes. Ask me anything about the menu!" } },
		{ q = { "secret staycation", "game", "what is this" },
		  a = "Secret Staycation is the cozy game where you play AS food hiding around the house! 🍰 You transform into whichever food you touch. This mod menu helps you zip between foods, find players, and cause friendly chaos. 🍎" },
		{ q = { "thank", "thx", "ty", "cool", "awesome", "love" },
		  a = { "Aww, you're the sweetest! 🍎💕", "Any time! That's what closet apples are for! 🍎", "Hehe, glad I could help! Come back anytime~ 🍎" } },
		{ q = { "help me", "what can you", "what do you do", "capabilities" },
		  a = "I'm your guide to the whole closet! 🍎 Ask me about: teleporting, food farming, ESP, flying, noclip, orbiting, waypoints, commands, configs, server hopping, anti-AFK... anything in the menu! Try 'how do commands work'!" },
	}

	local function brainAnswer(question)
		local q = (question or ""):lower()
		local best, bestScore = nil, 0
		for _, entry in ipairs(brain) do
			for _, kw in ipairs(entry.q) do
				if q:find(kw, 1, true) then
					local score = #kw
					if score > bestScore then
						best, bestScore = entry, score
					end
				end
			end
		end
		if best then
			local a = best.a
			if type(a) == "table" then a = a[math.random(#a)] end
			return a
		end
		local fallbacks = {
			"Hmm, I don't know that one yet! 🍎 Try asking about: teleporting, farming, ESP, flying, noclip, waypoints, commands, configs, or server hopping!",
			"That's beyond my apple knowledge for now! 🍎 But typing 'help' in the command bar shows every feature. Or ask me about farming — that's my specialty!",
			"Ooh, good question! My brain is still small (I'm an apple 🍎). Try: 'how does ESP work', 'what are waypoints', or 'server hop'!",
		}
		return fallbacks[math.random(#fallbacks)]
	end

	-- ===== 🌐 OPTIONAL REAL-AI MODE =====
	local function aiRequest(question)
		if not API_KEY then
			local ok, g = pcall(getgenv)
			if ok and g and g.APPLE_AI_KEY then API_KEY = g.APPLE_AI_KEY end
		end
		if not API_KEY then return nil end
		local req = (type(request) == "function" and request)
			or (type(http_request) == "function" and http_request)
			or (http and type(http.request) == "function" and http.request)
		if not req then return nil end
		local ok, result = pcall(function()
			local body = HttpService:JSONEncode({
				model = "gemini-2.0-flash",
				messages = {
					{ role = "system", content = "You are Apple, a cute helpful apple character from the Roblox game Secret Staycation, living inside a mod menu called Apple's Mod Closet. Be friendly, brief (2-3 sentences max), use occasional fruit/food emojis, and help with questions about the mod menu features: teleporting, food farming, ESP, fly, noclip, orbit, waypoints, configs, commands, server hop." },
					{ role = "user", content = question },
				},
				max_tokens = 150,
			})
			local resp = req({
				Url = "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions",
				Method = "POST",
				Headers = {
					["Content-Type"] = "application/json",
					["Authorization"] = "Bearer " .. API_KEY,
				},
				Body = body,
			})
			local decoded = HttpService:JSONDecode(resp.Body)
			return decoded.choices and decoded.choices[1]
				and decoded.choices[1].message and decoded.choices[1].message.content
		end)
		return ok and result or nil
	end

	-- ===== 💬 CHAT WINDOW =====
	local chatW, chatH = IS_MOBILE and 320 or 360, IS_MOBILE and 400 or 440
	local Chat = gradFrame(ScreenGui, UDim2.new(0, chatW, 0, chatH),
		UDim2.new(0.5, -chatW / 2, 0.5, -chatH / 2), THEME.G1_DARK, THEME.G2_DARK, 18)
	Chat.Name = "AppleChat"
	Chat.ZIndex = 750
	Chat.Visible = false
	local chatStroke = Instance.new("UIStroke")
	chatStroke.Color = THEME.A1
	chatStroke.Thickness = 1.5
	chatStroke.Transparency = 0.25
	chatStroke.Parent = Chat

	-- header with the Apple decal
	local Head = Instance.new("Frame")
	Head.Size = UDim2.new(1, 0, 0, 64)
	Head.BackgroundTransparency = 1
	Head.Parent = Chat

	local AppleFace = Instance.new("ImageLabel")
	AppleFace.Size = UDim2.new(0, 48, 0, 48)
	AppleFace.Position = UDim2.new(0, 10, 0, 8)
	AppleFace.BackgroundTransparency = 1
	AppleFace.Image = APPLE_IMG
	AppleFace.ZIndex = 751
	AppleFace.Parent = Head
	Instance.new("UICorner", AppleFace).CornerRadius = UDim.new(1, 0)
	local faceRing = Instance.new("UIStroke")
	faceRing.Color = THEME.RED
	faceRing.Thickness = 2.5
	faceRing.Parent = AppleFace

	local AppleName = Instance.new("TextLabel")
	AppleName.Size = UDim2.new(1, -80, 0, 26)
	AppleName.Position = UDim2.new(0, 66, 0, 10)
	AppleName.BackgroundTransparency = 1
	AppleName.Text = "Apple 🍎 · your helper"
	AppleName.TextColor3 = THEME.RED
	setFont(AppleName, "head")
	AppleName.TextSize = 16
	AppleName.TextXAlignment = Enum.TextXAlignment.Left
	AppleName.ZIndex = 751
	AppleName.Parent = Head

	local AppleSub = Instance.new("TextLabel")
	AppleSub.Size = UDim2.new(1, -80, 0, 16)
	AppleSub.Position = UDim2.new(0, 66, 0, 36)
	AppleSub.BackgroundTransparency = 1
	AppleSub.Text = API_KEY and "brain: online AI 🌐" or "brain: offline 🧠 (no key set)"
	AppleSub.TextColor3 = THEME.TEXT_DIM
	setFont(AppleSub, "body")
	AppleSub.TextSize = 10
	AppleSub.TextXAlignment = Enum.TextXAlignment.Left
	AppleSub.ZIndex = 751
	AppleSub.Parent = Head

	local ChatX = Instance.new("TextButton")
	ChatX.Size = UDim2.new(0, 28, 0, 28)
	ChatX.Position = UDim2.new(1, -36, 0, 8)
	ChatX.BackgroundColor3 = THEME.PINK2
	ChatX.Text = "✕"
	ChatX.TextColor3 = Color3.new(1, 1, 1)
	setFont(ChatX, "bold")
	ChatX.TextSize = 12
	ChatX.ZIndex = 752
	ChatX.Parent = Head
	Instance.new("UICorner", ChatX).CornerRadius = UDim.new(1, 0)

	-- message list
	local MsgList = Instance.new("ScrollingFrame")
	MsgList.Size = UDim2.new(1, -16, 1, -134)
	MsgList.Position = UDim2.new(0, 8, 0, 64)
	MsgList.BackgroundTransparency = 1
	MsgList.BorderSizePixel = 0
	MsgList.ScrollBarThickness = 4
	MsgList.ScrollBarImageColor3 = THEME.A2
	MsgList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	MsgList.CanvasSize = UDim2.new(0, 0, 0, 0)
	MsgList.ZIndex = 751
	MsgList.Parent = Chat

	local ui = {}

	local container = Instance.new ("Frame")

	do	
	local mlLayout = Instance.new("UIListLayout")
	mlLayout.Padding = UDim.new(0, 6)
	mlLayout.SortOrder = Enum.SortOrder.LayoutOrder
	mlLayout.Parent = container
	local mlPad = Instance.new("UIPadding")
	mlPad.PaddingTop = UDim.new(0, 4)
	mlPad.PaddingBottom = UDim.new(0, 4)
	mlPad.PaddingLeft = UDim.new(0, 2)
	mlPad.PaddingRight = UDim.new(0, 2)
	mlPad.Parent = container

	local function addBubble(text, fromApple)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 0)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.BackgroundTransparency = 1
		row.LayoutOrder = nextOrder and 0 or 0
		row.LayoutOrder = #MsgList:GetChildren()
		row.ZIndex = 751
		row.Parent = MsgList

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = fromApple and UDim.new(0, 0) or UDim.new(0, 40)
		pad.PaddingRight = fromApple and UDim.new(0, 40) or UDim.new(0, 0)
		pad.Parent = row

		local bubble = Instance.new("TextLabel")
		bubble.Size = UDim2.new(1, 0, 0, 0)
		bubble.AutomaticSize = Enum.AutomaticSize.Y
		bubble.BackgroundColor3 = fromApple and THEME.G1_LIGHT or THEME.A2
		bubble.BackgroundTransparency = 0.12
		bubble.Text = (fromApple and "🍎  " or "You  ") .. text
		bubble.TextColor3 = Color3.new(1, 1, 1)
		setFont(bubble, "body")
		bubble.TextSize = 12
		bubble.TextWrapped = true
		bubble.TextXAlignment = Enum.TextXAlignment.Left
		bubble.TextYAlignment = Enum.TextYAlignment.Top
		bubble.PaddingLeft = UDim.new(0, 12)
		bubble.Parent = row
		Instance.new("UICorner", bubble).CornerRadius = UDim.new(0, 12)
		local bubPad = Instance.new("UIPadding")
		bubPad.PaddingTop = UDim.new(0, 8)
		bubPad.PaddingBottom = UDim.new(0, 8)
		bubPad.PaddingLeft = UDim.new(0, 10)
		bubPad.PaddingRight = UDim.new(0, 10)
		bubPad.Parent = bubble

		task.defer(function()
			MsgList.CanvasPosition = Vector2.new(0, math.max(0, MsgList.AbsoluteCanvasSize.Y))
		end)
	end

	-- input row
	local InputBox = Instance.new("TextBox")
	InputBox.Size = UDim2.new(1, -84, 0, 40)
	InputBox.Position = UDim2.new(0, 10, 1, -58)
	InputBox.BackgroundColor3 = THEME.G2_CARD
	InputBox.BorderSizePixel = 0
	InputBox.PlaceholderText = "ask Apple anything... 🍎"
	InputBox.PlaceholderColor3 = THEME.TEXT_DIM
	InputBox.Text = ""
	InputBox.TextColor3 = Color3.new(1, 1, 1)
	setFont(InputBox, "body")
	InputBox.TextSize = 13
	InputBox.ClearTextOnFocus = false
	InputBox.TextXAlignment = Enum.TextXAlignment.Left
	InputBox.ZIndex = 751
	InputBox.Parent = Chat
	Instance.new("UICorner", InputBox).CornerRadius = UDim.new(0, 12)
	local inPad = Instance.new("UIPadding")
	inPad.PaddingLeft = UDim.new(0, 10)
	inPad.Parent = InputBox

	local SendBtn = Instance.new("TextButton")
	SendBtn.Size = UDim2.new(0, 62, 0, 40)
	SendBtn.Position = UDim2.new(1, -72, 1, -58)
	SendBtn.BackgroundColor3 = THEME.A1
	SendBtn.Text = "Ask 🍎"
	SendBtn.TextColor3 = Color3.new(1, 1, 1)
	setFont(SendBtn, "bold")
	SendBtn.TextSize = 13
	SendBtn.AutoButtonColor = false
	SendBtn.ZIndex = 751
	SendBtn.Parent = Chat
	Instance.new("UICorner", SendBtn).CornerRadius = UDim.new(0, 12)

	local busy = false
	local function ask(question)
		if busy or question == "" then return end
		busy = true
		addBubble(question, false)
		InputBox.Text = ""
		AppleSub.Text = "Apple is thinking... 💭"
		task.spawn(function()
			local reply = nil
			if API_KEY then
				reply = aiRequest(question)
			end
			if not reply then
				task.wait(0.5 + math.random() * 0.7) -- thinking pause
				reply = brainAnswer(question)
			end
			if Chat.Parent then
				addBubble(reply, true)
				AppleSub.Text = API_KEY and "brain: online AI 🌐" or "brain: offline 🧠 (no key set)"
			end
			busy = false
		end)
	end

	SendBtn.MouseButton1Click:Connect(function() ask(InputBox.Text) end)
	InputBox.FocusLost:Connect(function(enter) if enter then ask(InputBox.Text) end end)
	ChatX.MouseButton1Click:Connect(function() Chat.Visible = false end)

	local function toggleChat()
		Chat.Visible = not Chat.Visible
		if Chat.Visible then
			task.defer(function()
				pcall(function() InputBox:CaptureFocus() end)
			end)
		end
	end

	-- greeting
	addBubble("Hi hi! I'm the Apple from Secret Staycation! 🍎 Ask me how anything in this mod menu works — farming, teleporting, commands, you name it!", true)

	-- expose: command + Utility button
	addCommand({ "apple", "ask" }, "apple [question]", "chat with the Apple helper 🍎", function(args, rest)
		toggleChat()
		if rest ~= "" then
			task.delay(0.2, function() ask(rest) end)
		end
	end)
	createButton(PageSettings, "🍎 Ask the Apple (helper bot)", THEME.GR1, THEME.GR2, function()
		toggleChat()
	end)

	print("[AMC] 🍎 Apple Assistant loaded (brain: " .. (API_KEY and "online AI" or "offline") .. ")")
end

-- ===== RESPAWN =====
track(LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	getCharacter()
	unstickCharacter()
	clearFlyBodies()
	if Humanoid then
		pcall(function() Humanoid.WalkSpeed = WALK_SPEED end)
	end
	task.wait(0.5)
	if Humanoid then
		pcall(function() Humanoid.WalkSpeed = WALK_SPEED end)
	end
	silenceAntiHackers()
end))
getCharacter()
unstickCharacter()

notify("🍎 welcome!", "v9.0 · " .. DEVICE_LABEL, THEME.A1, THEME.A3)
task.delay(1.2, function()
	if IS_MOBILE then
		notify("📱 mobile", "tap 🍎 to hide · tap ⌨️ for commands", THEME.B1, THEME.B2)
	else
		notify("⌨️ keys", "RightShift / F2 / K = commands", THEME.B1, THEME.B2)
	end
end)

print("[AMC] Stage 7/7 — ✅ v9.0 loaded! " .. DEVICE_LABEL)

end -- boot()

local ok, err = xpcall(boot, function(e)
	if type(debug) == "table" and debug.traceback then
		return tostring(e) .. "\n" .. debug.traceback("", 2)
	end
	return tostring(e)
end)

if not ok then
	print("[AMC] ❌ BOOT FAILED: " .. tostring(err))
	warn("[AMC] ❌ BOOT FAILED: " .. tostring(err))
	showErrorWindow(err)
end
