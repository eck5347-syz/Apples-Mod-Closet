--[[
    ╔═══════════════════════════════════════════════════════════╗
    ║   🍎 APPLE'S MOD CLOSET v6.3 — GLASS·BYPASS·VISIBLE 🍎        ║
    ║   🍫 Made for SECRET STAYCATION (by ChocolateAnts)           ║
    ║   ✨ v6.3 FIX: gradients no longer touch text —              ║
    ║      UIGradient tints TEXT too, which made every label     ║
    ║      invisible. All text elements now use solid colors.    ║
    ║   🥷 Bypasses IDontLikeHackers anti-cheat                  ║
    ╚═══════════════════════════════════════════════════════════╝
]]

-- ===== SERVICES =====
local Players          = game:GetService("Players")
local UIS              = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local VirtualUser      = game:GetService("VirtualUser")
local TeleportService  = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local Character, RootPart, Humanoid
local avatarUrl = ""

print("[AMC] v6.3 booting on behalf of " .. LocalPlayer.Name)

-- ================================================================
--  🥷 ANTI-ANTI-CHEAT — silence IDontLikeHackers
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
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.5)
    silenceAntiHackers()
end)
print("[AMC] 🥷 IDontLikeHackers silenced")

-- ================================================================
--  🚨 ERROR WINDOW
-- ================================================================
local function showErrorWindow(errorMessage)
    pcall(function()
        local gui = Instance.new("ScreenGui")
        gui.Name = "ApplesModCloset_ERROR"
        gui.ResetOnSpawn = false
        gui.DisplayOrder = 9999999
        gui.Parent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 420, 0, 200)
        frame.Position = UDim2.new(0.5, -210, 0.5, -100)
        frame.BackgroundColor3 = Color3.fromRGB(45, 12, 20)
        frame.BorderSizePixel = 0
        frame.Parent = gui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(255, 90, 90); st.Thickness = 1.5
        st.Transparency = 0.3; st.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -20, 0, 30); title.Position = UDim2.new(0, 10, 0, 10)
        title.BackgroundTransparency = 1; title.Text = "🍎 Apple's Mod Closet — Error!"
        title.TextColor3 = Color3.fromRGB(255, 130, 130)
        title.Font = Enum.Font.FredokaOne; title.TextSize = 20; title.Parent = frame

        local msg = Instance.new("TextLabel")
        msg.Size = UDim2.new(1, -20, 0, 110); msg.Position = UDim2.new(0, 10, 0, 45)
        msg.BackgroundTransparency = 1; msg.Text = tostring(errorMessage)
        msg.TextColor3 = Color3.fromRGB(255, 225, 225)
        msg.Font = Enum.Font.GothamMedium; msg.TextSize = 12
        msg.TextWrapped = true; msg.TextYAlignment = Enum.TextYAlignment.Top
        msg.Parent = frame

        local close = Instance.new("TextButton")
        close.Size = UDim2.new(0, 120, 0, 32); close.Position = UDim2.new(0.5, -60, 1, -40)
        close.BackgroundColor3 = Color3.fromRGB(255, 70, 80)   -- ✅ solid, no gradient
        close.Text = "Close"
        close.TextColor3 = Color3.fromRGB(255, 255, 255)
        close.Font = Enum.Font.FredokaOne; close.TextSize = 14; close.Parent = frame
        Instance.new("UICorner", close).CornerRadius = UDim.new(1, 0)
        close.MouseButton1Click:Connect(function() gui:Destroy() end)
    end)
    pcall(function()
        if type(setclipboard) == "function" then
            setclipboard("[Apple's Mod Closet v6.3 error] " .. tostring(errorMessage))
        end
    end)
end

-- ================================================================
--        🕵️ EXECUTOR DETECTION (fully safe)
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
        { name = "Script-Ware",test = function() return script_ware ~= nil end },
        { name = "Sirhurt",    test = function() return is_sirhurt_closure ~= nil end },
        { name = "Sentinel",   test = function() return sanity_checks ~= nil end },
        { name = "Krnl",       test = function() return genv.KRNL_LOADED ~= nil end },
        { name = "Hydrogen",   test = function() return genv.Hydrogen ~= nil end },
        { name = "Electron",   test = function() return genv.Electron ~= nil end },
        { name = "Fluxus",     test = function() return genv.isfluxus ~= nil end },
        { name = "Delta",      test = function() return genv.DeltaLoaded ~= nil or genv.isdelta ~= nil end },
        { name = "Solara",     test = function() return genv.Solara ~= nil or genv.solara ~= nil end },
        { name = "Wave",       test = function() return genv.WaveLoaded ~= nil or genv.wave ~= nil end },
        { name = "Xeno",       test = function() return genv.XenoRequest ~= nil or genv.xeno ~= nil end },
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

-- ===== THEME (v6.3: gradients NEVER touch text) =====
local THEME = {
    G1_DARK   = Color3.fromRGB(14, 12, 22),
    G2_DARK   = Color3.fromRGB(26, 20, 38),
    G1_CARD   = Color3.fromRGB(34, 28, 48),
    G2_CARD   = Color3.fromRGB(22, 18, 34),
    G1_LIGHT  = Color3.fromRGB(44, 36, 62),
    G2_LIGHT  = Color3.fromRGB(26, 22, 40),
    A1        = Color3.fromRGB(255, 95, 95),
    A2        = Color3.fromRGB(255, 160, 90),
    A3        = Color3.fromRGB(255, 220, 100),
    P1        = Color3.fromRGB(180, 120, 255),
    P2        = Color3.fromRGB(120, 90, 255),
    B1        = Color3.fromRGB(90, 170, 255),
    B2        = Color3.fromRGB(90, 230, 220),
    GR1       = Color3.fromRGB(90, 240, 160),
    GR2       = Color3.fromRGB(120, 230, 120),
    PINK1     = Color3.fromRGB(255, 120, 210),
    PINK2     = Color3.fromRGB(255, 80, 150),
    TEXT      = Color3.fromRGB(255, 255, 255),
    TEXT_DIM  = Color3.fromRGB(228, 223, 248),
    OUTLINE   = Color3.fromRGB(120, 95, 160),
    FONT_HEAD = Enum.Font.FredokaOne,
    FONT_BODY = Enum.Font.GothamMedium,
    FONT_BOLD = Enum.Font.GothamBold,
}

-- ===== GRADIENT HELPERS (for NON-TEXT objects only!) =====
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

-- 🍓 SECRET STAYCATION FOOD LIST (game by ChocolateAnts)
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

local function teleportTo(cframe)
    getCharacter()
    if RootPart then
        RootPart.CFrame = cframe + Vector3.new(0, 3, 0)
        return true
    end
    return false
end

local function getFoods()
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
    return foods
end

local teleportingPlayers = false
local function teleportToAllPlayers()
    if teleportingPlayers then return end
    teleportingPlayers = true
    local count = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
                or player.Character.PrimaryPart
            if targetRoot then
                teleportTo(targetRoot.CFrame)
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

-- ===== FOOD ESP =====
local ESPActive = false
local ESPFolder = nil
local espConn = nil
local espLastRefresh = 0

local espHighlightColors = {
    Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 160, 40),
    Color3.fromRGB(255, 230, 60), Color3.fromRGB(80, 255, 120),
    Color3.fromRGB(80, 180, 255), Color3.fromRGB(200, 100, 255),
    Color3.fromRGB(255, 120, 200)
}

local function setESP(state)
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

-- ===== PHYSICS JUMP =====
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
        if infJumpConn then infJumpConn:Disconnect() end
        infJumpConn = UIS.JumpRequest:Connect(function()
            forceJump(JUMP_VELOCITY)
        end)
    elseif infJumpConn then
        infJumpConn:Disconnect()
        infJumpConn = nil
    end
end

-- ===== FLY — 🥷 ANTI-CHEAT SAFE (constraint-based) =====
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
        flying = true
        unstickCharacter()
        getCharacter()
        if not RootPart then flying = false return end
        clearFlyBodies()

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
        if not RootPart then return end
        spasmVel = Instance.new("BodyAngularVelocity")
        spasmVel.Name = "SpasmForce"
        spasmVel.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        spasmVel.P = 10000
        spasmVel.AngularVelocity = Vector3.new(
            math.random(-30, 30), math.random(-40, 40), math.random(-30, 30))
        spasmVel.Parent = RootPart

        spasmConn = RunService.Heartbeat:Connect(function()
            if spasmVel and spasmVel.Parent then
                spasmVel.AngularVelocity = Vector3.new(
                    math.random(-40, 40), math.random(-50, 50), math.random(-40, 40))
                if math.random(1, 10) == 1 and RootPart and RootPart.Parent then
                    pcall(function()
                        RootPart:ApplyImpulse(Vector3.new(
                            math.random(-5, 5), RootPart.AssemblyMass * 40, math.random(-5, 5)))
                    end)
                end
            else
                if spasmConn then spasmConn:Disconnect() spasmConn = nil end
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
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
            or target.Character.PrimaryPart
        getCharacter()
        if not tRoot or not RootPart then return end
        orbitAngle = orbitAngle + (speed * dt)
        RootPart.CFrame = CFrame.new(
            tRoot.Position + Vector3.new(
                math.cos(orbitAngle) * radius, 3, math.sin(orbitAngle) * radius),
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

local noclipConn = nil
local noclipOriginals = {}

local function setNoclip(state)
    if state then
        noclipConn = RunService.Stepped:Connect(function()
            getCharacter()
            if Character then
                for _, part in ipairs(Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        noclipOriginals[part] = true
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        getCharacter()
        if Character then
            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") and noclipOriginals[part] then
                    part.CanCollide = true
                end
            end
        end
        table.clear(noclipOriginals)
    end
end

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
    end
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
            game.ReplicatedStorage.DefaultChatSystemChatEvents
                .SayMessageRequest:FireServer(message, "All")
        end)
    end
end

local rainActive = false

-- ================================================================
--                     MAIN SCRIPT
-- ================================================================
local function main()

print("[AMC] Stage 1/7 — building ScreenGui...")

pcall(function()
    local oldGuiA = game.CoreGui:FindFirstChild("ApplesModCloset")
    if oldGuiA then oldGuiA:Destroy() end
end)
pcall(function()
    local oldGuiB = LocalPlayer.PlayerGui:FindFirstChild("ApplesModCloset")
    if oldGuiB then oldGuiB:Destroy() end
end)

-- helper: gradient background frame with NO text on it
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
pcall(function() ScreenGui.IgnoreGuiInset = true end)

local parentedTo = "nowhere"
do
    local function tryParent(parent, label)
        local ok = pcall(function() ScreenGui.Parent = parent end)
        if ok and ScreenGui.Parent ~= nil then parentedTo = label return true end
        return false
    end
    if gethui and type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then tryParent(hui, "gethui()") end
    end
    if parentedTo == "nowhere" then tryParent(game.CoreGui, "CoreGui") end
    if parentedTo == "nowhere" then tryParent(LocalPlayer:WaitForChild("PlayerGui"), "PlayerGui") end
end
print("[AMC] ScreenGui parented to: " .. parentedTo)

print("[AMC] Stage 2/7 — loading screen...")

-- ===== TOASTS =====
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, 280, 1, 0)
ToastHolder.Position = UDim2.new(1, -300, 0, 0)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 500
ToastHolder.Parent = ScreenGui

local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 8)
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastLayout.Parent = ToastHolder

local function notify(title, message, c1, c2)
    c1 = c1 or THEME.A1
    c2 = c2 or THEME.A3
    local toast = Instance.new("Frame")           -- container, no text on it
    toast.Size = UDim2.new(1, 0, 0, 62)
    toast.BackgroundColor3 = THEME.G1_CARD        -- solid — text is on CHILDREN
    toast.BackgroundTransparency = 0.05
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
    t.TextColor3 = Color3.fromRGB(255, 255, 255)   -- ✅ untinted white!
    t.Font = THEME.FONT_HEAD
    t.TextSize = 15
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = toast

    local m = Instance.new("TextLabel")
    m.Size = UDim2.new(1, -36, 0, 18)
    m.Position = UDim2.new(0, 22, 0, 34)
    m.BackgroundTransparency = 1
    m.Text = message
    m.TextColor3 = Color3.fromRGB(238, 234, 255)
    m.Font = THEME.FONT_BODY
    m.TextSize = 11
    m.TextXAlignment = Enum.TextXAlignment.Left
    m.TextTruncate = Enum.TextTruncate.AtEnd
    m.Parent = toast

    toast.Position = UDim2.new(1, 50, 0, 0)
    TweenService:Create(toast, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0)
    }):Play()

    task.delay(3, function()
        pcall(function()
            TweenService:Create(toast, TweenInfo.new(0.3), {
                Position = UDim2.new(1, 50, 0, 0)
            }):Play()
        end)
        task.wait(0.35)
        pcall(function() toast:Destroy() end)
    end)
end

-- ===== LOADING SCREEN =====
local gameIconUrl = "rbxthumb://type=GameIcon&id=" .. game.PlaceId .. "&w=512&h=512"

local LoadingScreen = gradFrame(ScreenGui, UDim2.new(1, 0, 1, 0), nil,
    Color3.fromRGB(16, 10, 28), Color3.fromRGB(38, 14, 40))
LoadingScreen.ZIndex = 100
LoadingScreen.Active = true
local lbgr = LoadingScreen:FindFirstChildOfClass("UIGradient")
lbgr.Rotation = 30

local LoadCard = gradFrame(LoadingScreen, UDim2.new(0, 420, 0, 330),
    UDim2.new(0.5, -210, 0.5, -165), THEME.G1_DARK, THEME.G2_DARK, 22)
LoadCard.ZIndex = 101

local LoadIcon = Instance.new("ImageLabel")
LoadIcon.Size = UDim2.new(0, 110, 0, 110)
LoadIcon.Position = UDim2.new(0.5, -55, 0, 24)
LoadIcon.BackgroundTransparency = 1
LoadIcon.Image = gameIconUrl
LoadIcon.ZIndex = 102
LoadIcon.Parent = LoadCard
Instance.new("UICorner", LoadIcon).CornerRadius = UDim.new(1, 0)

local LoadTitle = Instance.new("TextLabel")
LoadTitle.Size = UDim2.new(1, -20, 0, 44)
LoadTitle.Position = UDim2.new(0, 10, 0, 140)
LoadTitle.BackgroundTransparency = 1
LoadTitle.Text = "Apple's Mod Closet"
LoadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadTitle.Font = THEME.FONT_HEAD
LoadTitle.TextSize = 28
LoadTitle.ZIndex = 102
LoadTitle.Parent = LoadCard

local ExecBadge = Instance.new("TextLabel")
ExecBadge.Size = UDim2.new(1, -20, 0, 24)
ExecBadge.Position = UDim2.new(0, 10, 0, 188)
ExecBadge.BackgroundTransparency = 1
ExecBadge.Text = "🕵️ running on " .. EXECUTOR_NAME
ExecBadge.TextColor3 = THEME.A3
ExecBadge.Font = THEME.FONT_BODY
ExecBadge.TextSize = 14
ExecBadge.ZIndex = 102
ExecBadge.Parent = LoadCard

local ProgBG = Instance.new("Frame")
ProgBG.Size = UDim2.new(1, -60, 0, 10)
ProgBG.Position = UDim2.new(0, 30, 0, 224)
ProgBG.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
ProgBG.BorderSizePixel = 0
ProgBG.ZIndex = 102
ProgBG.Parent = LoadCard
Instance.new("UICorner", ProgBG).CornerRadius = UDim.new(1, 0)

local ProgFill = gradFrame(ProgBG, UDim2.new(0, 0, 1, 0), nil, THEME.A1, THEME.A3)
ProgFill.ZIndex = 103
Instance.new("UICorner", ProgFill).CornerRadius = UDim.new(1, 0)

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, -20, 0, 30)
StatusText.Position = UDim2.new(0, 10, 0, 248)
StatusText.BackgroundTransparency = 1
StatusText.Text = "opening the closet..."
StatusText.TextColor3 = THEME.TEXT_DIM
StatusText.Font = THEME.FONT_BODY
StatusText.TextSize = 13
StatusText.ZIndex = 102
StatusText.Parent = LoadCard

task.spawn(function()
    pcall(function()
        avatarUrl = Players:GetUserThumbnailAsync(LocalPlayer.UserId,
            Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420) or ""
    end)
    avatarUrl = avatarUrl or ""
end)

local loadSteps = {
    {"opening the closet door... 🚪", 0.15},
    {"silencing the anti-hacker... 🥷", 0.30},
    {"baking staycation foods... 🍰", 0.45},
    {"chilling your food form... 🥞", 0.60},
    {"unsticking tiny legs... 🦵", 0.75},
    {"hanging up neon lights... 🖼️", 0.88},
    {"ready. staycation secured 🔒💜", 1.00},
}

for _, step in ipairs(loadSteps) do
    StatusText.Text = step[1]
    TweenService:Create(ProgFill, TweenInfo.new(0.35, Enum.EasingStyle.Sine), {
        Size = UDim2.new(step[2], 0, 1, 0)
    }):Play()
    task.wait(0.4)
end

task.wait(0.3)
TweenService:Create(LoadCard, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
TweenService:Create(LoadingScreen, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
for _, c in ipairs(LoadCard:GetChildren()) do
    pcall(function()
        TweenService:Create(c, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        TweenService:Create(c, TweenInfo.new(0.4), {ImageTransparency = 1}):Play()
        TweenService:Create(c, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    end)
end
task.wait(0.55)
LoadingScreen:Destroy()

print("[AMC] Stage 3/7 — main window...")
notify("🍎 welcome!", "v6.3 visible text on " .. EXECUTOR_NAME, THEME.A1, THEME.A3)

-- ===== MAIN WINDOW =====
local Main = gradFrame(ScreenGui, UDim2.new(0, 660, 0, 450),
    UDim2.new(0.5, -330, -0.5, 0), THEME.G1_DARK, THEME.G2_DARK, 20)
Main.BackgroundTransparency = 0.02
Main.ClipsDescendants = true
local mainGrad = Main:FindFirstChildOfClass("UIGradient")
mainGrad.Rotation = 125

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.5
MainStroke.Transparency = 0.3
MainStroke.Parent = Main
local strokeGrad = grad(MainStroke, THEME.A1, THEME.A3, 60)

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

-- ===== TITLEBAR (gradient on the BAR only; text on children) =====
local TitleBar = gradFrame(Main, UDim2.new(1, 0, 0, 58), nil, THEME.G1_LIGHT, THEME.G2_LIGHT, 20)
local tbGrad = TitleBar:FindFirstChildOfClass("UIGradient")
tbGrad.Rotation = 90
TitleBar.BorderSizePixel = 0

local BypassBadge = Instance.new("TextLabel")
BypassBadge.Size = UDim2.new(0, 26, 0, 34)
BypassBadge.Position = UDim2.new(0, 12, 0.5, -17)
BypassBadge.BackgroundColor3 = THEME.P2         -- ✅ solid color
BypassBadge.Text = "🥷"
BypassBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
BypassBadge.Font = THEME.FONT_BOLD
BypassBadge.TextSize = 15
BypassBadge.Parent = TitleBar
Instance.new("UICorner", BypassBadge).CornerRadius = UDim.new(1, 0)

local FoodBadge = Instance.new("TextLabel")
FoodBadge.Size = UDim2.new(0, 122, 0, 34)
FoodBadge.Position = UDim2.new(0, 44, 0.5, -17)
FoodBadge.BackgroundColor3 = THEME.P1          -- ✅ solid color
FoodBadge.Text = "  🥞 ???"
FoodBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
FoodBadge.Font = THEME.FONT_HEAD
FoodBadge.TextSize = 13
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

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -380, 1, 0)
TitleLabel.Position = UDim2.new(0, 174, 0, -10)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Apple's Mod Closet"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = THEME.FONT_HEAD
TitleLabel.TextSize = 21
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = TitleBar

local VerLabel = Instance.new("TextLabel")
VerLabel.Size = UDim2.new(0, 90, 0, 20)
VerLabel.Position = UDim2.new(0, 174, 1, -16)
VerLabel.BackgroundTransparency = 1
VerLabel.Text = "v6.3"
VerLabel.TextColor3 = THEME.TEXT_DIM
VerLabel.Font = THEME.FONT_BODY
VerLabel.TextSize = 9
VerLabel.TextXAlignment = Enum.TextXAlignment.Left
VerLabel.Parent = TitleBar

local ExecPill = Instance.new("TextLabel")
ExecPill.Size = UDim2.new(0, 140, 0, 28)
ExecPill.Position = UDim2.new(1, -192, 0.5, -14)
ExecPill.BackgroundColor3 = Color3.fromRGB(40, 31, 58)  -- ✅ solid
ExecPill.Text = "  🕵️ " .. EXECUTOR_NAME
ExecPill.TextColor3 = THEME.A3
ExecPill.Font = THEME.FONT_BOLD
ExecPill.TextSize = 11
ExecPill.TextXAlignment = Enum.TextXAlignment.Left
ExecPill.TextTruncate = Enum.TextTruncate.AtEnd
ExecPill.Parent = TitleBar
Instance.new("UICorner", ExecPill).CornerRadius = UDim.new(1, 0)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 32, 0, 32)
MinBtn.Position = UDim2.new(1, -42, 0.5, -16)
MinBtn.BackgroundColor3 = THEME.P2               -- ✅ solid
MinBtn.Text = "–"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = THEME.FONT_HEAD
MinBtn.TextSize = 16
MinBtn.AutoButtonColor = false
MinBtn.Parent = TitleBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(1, 0)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In),
            {Size = UDim2.new(0, 660, 0, 58)}):Play()
        MinBtn.Text = "+"
    else
        TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            {Size = UDim2.new(0, 660, 0, 450)}):Play()
        MinBtn.Text = "–"
    end
end)

do
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local WelcomeLabel = Instance.new("TextLabel")
WelcomeLabel.Size = UDim2.new(1, -28, 0, 26)
WelcomeLabel.Position = UDim2.new(0, 14, 0, 64)
WelcomeLabel.BackgroundTransparency = 1
WelcomeLabel.Text = "👋  Hello, " .. LocalPlayer.Name .. "!"
WelcomeLabel.TextColor3 = THEME.TEXT_DIM
WelcomeLabel.Font = THEME.FONT_BODY
WelcomeLabel.TextSize = 13
WelcomeLabel.TextXAlignment = Enum.TextXAlignment.Center
WelcomeLabel.Parent = Main

print("[AMC] Stage 4/7 — sidebar & components...")

-- ===== SIDEBAR =====
local Sidebar = gradFrame(Main, UDim2.new(0, 118, 1, -112), UDim2.new(0, 12, 0, 98),
    THEME.G1_LIGHT, THEME.G2_LIGHT, 16)
local sbGrad = Sidebar:FindFirstChildOfClass("UIGradient")
sbGrad.Rotation = 90
Sidebar.BackgroundTransparency = 0.1

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 6)
sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideLayout.Parent = Sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 10)
sidePad.Parent = Sidebar

-- ✅ v6.3: tabs are SOLID — no gradient touching text
local function createTabButton(text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -14, 0, 36)
    btn.BackgroundColor3 = THEME.G1_CARD
    btn.BackgroundTransparency = 0.25
    btn.Text = text
    btn.TextColor3 = THEME.TEXT_DIM
    btn.Font = THEME.FONT_BOLD
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    return btn
end

local TabBtnTeleport  = createTabButton("⚡  Teleport")
local TabBtnFood      = createTabButton("🍕  Foods")
local TabBtnFun       = createTabButton("🎉  Fun")
local TabBtnWaypoints = createTabButton("📍  Places")
local TabBtnPlayer    = createTabButton("🏃  Player")
local TabBtnSettings  = createTabButton("⚙️  Utility")

local PageHolder = Instance.new("Frame")
PageHolder.Size = UDim2.new(1, -150, 1, -112)
PageHolder.Position = UDim2.new(0, 140, 0, 98)
PageHolder.BackgroundTransparency = 1
PageHolder.Parent = Main

local function createPage()
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = THEME.A2
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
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
    tg.Rotation = 90
    Instance.new("UICorner", tick_).CornerRadius = UDim.new(1, 0)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.new(0, 14, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = THEME.A2
    label.Font = THEME.FONT_HEAD
    label.TextSize = 15
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.Parent = holder
end

-- ✅ v6.3: SOLID buttons — gradient lives on an inner frame, text never tinted
local function createButton(page, text, c1, c2, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 40)
    btn.BackgroundColor3 = c1                    -- solid accent
    btn.BackgroundTransparency = 0.05
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = THEME.FONT_BOLD
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.LayoutOrder = nextOrder(page)
    btn.Parent = page
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

    local g = gradFrame(btn, UDim2.new(0, 6, 1, -12), UDim2.new(1, -8, 0, 6), c1, c2, 6)
    g.BackgroundTransparency = 0.55               -- subtle gradient strip at the bottom
    g.ZIndex = 0

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.05}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), {Size = UDim2.new(1, -22, 0, 40)}):Play()
        task.delay(0.08, function()
            TweenService:Create(btn, TweenInfo.new(0.08), {Size = UDim2.new(1, -8, 0, 40)}):Play()
        end)
        local ok, err = pcall(callback)
        if not ok then
            notify("⚠️ uh oh", tostring(err):sub(1, 60), Color3.fromRGB(255, 90, 110), Color3.fromRGB(255, 60, 60))
        end
    end)
    return btn
end

-- ✅ v6.3: toggle — all solid; only the knob/track keep gradients (no text there)
local function createToggle(page, text, c1, c2, callback)
    local state = false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 40)
    btn.BackgroundColor3 = THEME.G1_CARD
    btn.BackgroundTransparency = 0.15
    btn.Text = "  " .. text
    btn.TextColor3 = THEME.TEXT
    btn.Font = THEME.FONT_BODY
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.LayoutOrder = nextOrder(page)
    btn.Parent = page
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 44, 0, 22)
    track.Position = UDim2.new(1, -54, 0.5, -11)
    track.BackgroundColor3 = THEME.G2_CARD
    track.BorderSizePixel = 0
    track.Parent = btn
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(200, 196, 225)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(track, TweenInfo.new(0.2), {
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
    end)
    return btn
end

local function createSlider(page, text, minVal, maxVal, defaultVal, c1, c2, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -8, 0, 52)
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
    label.Font = THEME.FONT_BODY
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local vtxt = Instance.new("TextLabel")
    vtxt.Size = UDim2.new(0, 70, 0, 22)
    vtxt.Position = UDim2.new(1, -80, 0, 4)
    vtxt.BackgroundTransparency = 1
    vtxt.Text = tostring(defaultVal)
    vtxt.TextColor3 = c2
    vtxt.Font = THEME.FONT_BOLD
    vtxt.TextSize = 12
    vtxt.TextXAlignment = Enum.TextXAlignment.Right
    vtxt.Parent = holder

    local trk = Instance.new("Frame")
    trk.Size = UDim2.new(1, -24, 0, 7)
    trk.Position = UDim2.new(0, 12, 0, 34)
    trk.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
    trk.BorderSizePixel = 0
    trk.Parent = holder
    Instance.new("UICorner", trk).CornerRadius = UDim.new(1, 0)

    local fill = gradFrame(trk, UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0), nil, c1, c2)
    local fg2 = fill:FindFirstChildOfClass("UIGradient")
    fg2.Rotation = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knb = Instance.new("TextButton")
    knb.Size = UDim2.new(0, 15, 0, 15)
    knb.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -7, 0.5, -4)
    knb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knb.Text = ""
    knb.AutoButtonColor = false
    knb.Parent = trk
    Instance.new("UICorner", knb).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(inputPos)
        local rel = math.clamp((inputPos.X - trk.AbsolutePosition.X) / trk.AbsoluteSize.X, 0, 1)
        local value = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knb.Position = UDim2.new(rel, -7, 0.5, -7)
        vtxt.Text = tostring(value)
        pcall(callback, value)
    end
    knb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    trk.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input.Position)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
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
            teleportTo(tRoot.CFrame)
            notify("👤 whoosh!", "teleported to " .. t.Name, THEME.B1, THEME.B2)
        end
    end
end)
createSection(PageTeleport, "Specific Player  ·  live list")

local PlayerListFrame = Instance.new("ScrollingFrame")
PlayerListFrame.Size = UDim2.new(1, -8, 0, 150)
PlayerListFrame.BackgroundColor3 = THEME.G1_CARD   -- ✅ solid
PlayerListFrame.BackgroundTransparency = 0.15
PlayerListFrame.BorderSizePixel = 0
PlayerListFrame.ScrollBarThickness = 3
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

local function refreshPlayerList()
    if not ScreenGui.Parent then return end
    for _, c in ipairs(PlayerListFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local pb = Instance.new("TextButton")
            pb.Size = UDim2.new(1, -8, 0, 30)
            pb.BackgroundColor3 = THEME.G1_LIGHT       -- ✅ solid
            pb.Text = "  👤  " .. p.Name
            pb.TextColor3 = THEME.TEXT
            pb.Font = THEME.FONT_BODY
            pb.TextSize = 12
            pb.TextXAlignment = Enum.TextXAlignment.Left
            pb.AutoButtonColor = false
            pb.Parent = PlayerListFrame
            Instance.new("UICorner", pb).CornerRadius = UDim.new(1, 0)
            pb.MouseButton1Click:Connect(function()
                if p.Character then
                    local tRoot = p.Character:FindFirstChild("HumanoidRootPart") or p.Character.PrimaryPart
                    if tRoot then
                        teleportTo(tRoot.CFrame)
                        notify("👤 whoosh!", "teleported to " .. p.Name, THEME.B1, THEME.B2)
                    end
                end
            end)
        end
    end
end
refreshPlayerList()
Players.PlayerAdded:Connect(function() task.wait(1) refreshPlayerList() end)
Players.PlayerRemoving:Connect(refreshPlayerList)

-- ==================== FOODS ====================
createSection(PageFood, "Food Teleportation & Collection")
createButton(PageFood, "🍕 Teleport to ALL Foods", THEME.A1, THEME.A2, function()
    task.spawn(function()
        teleportToAllFoods()
        notify("🍕 done!", "visited every food in the game", THEME.A1, THEME.A2)
    end)
end)
createSection(PageFood, "Instant Collection")
createButton(PageFood, "🍩 Collect All Foods (" .. (HAS_FIRETOUCH and "instant" or "teleport") .. ")",
    THEME.A3, THEME.A1, function()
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
        task.spawn(function()
            teleportToAllFoods()
            notify("🍩 done!", "teleport-touched all foods", THEME.A3, THEME.A1)
        end)
    end
end)
createSection(PageFood, "ESP & Farming")
createToggle(PageFood, "👁️ Food ESP (see foods through walls)", THEME.A1, THEME.A2, setESP)

local farmActive = false
createToggle(PageFood, "♻️ Auto-Farm Foods (continuous)", THEME.GR1, THEME.GR2, function(state)
    farmActive = state
    if state then
        task.spawn(function()
            while farmActive and ScreenGui.Parent do
                getCharacter()
                if RootPart then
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
end)

print("[AMC] Stage 6/7 — fun, waypoints, player, utility pages...")

-- ==================== FUN ====================
createSection(PageFun, "Chaos Mode 😈")
createToggle(PageFun, "💀 SPASM (wiggle violently!)", THEME.PINK1, THEME.PINK2, setSpasm)

createSection(PageFun, "Orbit a Player 🪐")
local orbitStatusLabel = Instance.new("TextLabel")
orbitStatusLabel.Size = UDim2.new(1, -8, 0, 32)
orbitStatusLabel.BackgroundColor3 = THEME.G1_CARD   -- ✅ solid
orbitStatusLabel.BackgroundTransparency = 0.15
orbitStatusLabel.Text = "  🪐 orbiting: nobody"
orbitStatusLabel.TextColor3 = THEME.TEXT_DIM
orbitStatusLabel.Font = THEME.FONT_BODY
orbitStatusLabel.TextSize = 12
orbitStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
orbitStatusLabel.LayoutOrder = nextOrder(PageFun)
orbitStatusLabel.Parent = PageFun
Instance.new("UICorner", orbitStatusLabel).CornerRadius = UDim.new(1, 0)

local OrbitListFrame = Instance.new("ScrollingFrame")
OrbitListFrame.Size = UDim2.new(1, -8, 0, 110)
OrbitListFrame.BackgroundColor3 = THEME.G1_CARD
OrbitListFrame.BackgroundTransparency = 0.15
OrbitListFrame.BorderSizePixel = 0
OrbitListFrame.ScrollBarThickness = 3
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

local function refreshOrbitList()
    if not ScreenGui.Parent then return end
    for _, c in ipairs(OrbitListFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local pb = Instance.new("TextButton")
            pb.Size = UDim2.new(1, -8, 0, 30)
            pb.BackgroundColor3 = THEME.G1_LIGHT       -- ✅ solid
            pb.Text = "  🪐  Orbit " .. p.Name
            pb.TextColor3 = THEME.TEXT
            pb.Font = THEME.FONT_BODY
            pb.TextSize = 12
            pb.TextXAlignment = Enum.TextXAlignment.Left
            pb.AutoButtonColor = false
            pb.Parent = OrbitListFrame
            Instance.new("UICorner", pb).CornerRadius = UDim.new(1, 0)
            pb.MouseButton1Click:Connect(function()
                if orbitConn then orbitConn:Disconnect() end
                startOrbit(p.Name, ORBIT_RADIUS, ORBIT_SPEED)
                orbitStatusLabel.Text = "  🪐 orbiting: " .. p.Name
            end)
        end
    end
end
refreshOrbitList()
Players.PlayerAdded:Connect(function() task.wait(1) refreshOrbitList() end)
Players.PlayerRemoving:Connect(refreshOrbitList)

createButton(PageFun, "🛑 Stop Orbiting", THEME.P1, THEME.P2, function()
    stopOrbit()
    orbitStatusLabel.Text = "  🪐 orbiting: nobody"
end)

createSection(PageFun, "More Fun Stuff 🎪")
createToggle(PageFun, "🌀 Spin Mode (beyblade!)", THEME.P1, THEME.P2, function(state)
    setSpin(state, 720)
end)
createButton(PageFun, "🚀 ROCKET LAUNCH (launch yourself!)", THEME.A3, THEME.PINK1, function()
    forceJump(250)
end)
createToggle(PageFun, "👻 Noclip (walk through walls)", THEME.B1, THEME.B2, setNoclip)
createToggle(PageFun, "🥏 Fling Mode (spin & yeet people!)", THEME.PINK1, THEME.PINK2, setFling)

createButton(PageFun, "💬 Send Chat Message", THEME.GR1, THEME.GR2, function()
    local chatPopup = gradFrame(ScreenGui, UDim2.new(0, 330, 0, 120),
        UDim2.new(0.5, -165, 0.35, 0), THEME.G1_DARK, THEME.G2_DARK, 18)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -24, 0, 38)
    box.Position = UDim2.new(0, 12, 0, 12)
    box.BackgroundColor3 = THEME.G1_CARD
    box.PlaceholderText = "type your message..."
    box.PlaceholderColor3 = THEME.TEXT_DIM
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = THEME.FONT_BODY
    box.TextSize = 13
    box.ClearTextOnFocus = false
    box.Parent = chatPopup
    Instance.new("UICorner", box).CornerRadius = UDim.new(1, 0)
    task.defer(function() pcall(function() box:CaptureFocus() end) end)

    local sendBtn = Instance.new("TextButton")
    sendBtn.Size = UDim2.new(1, -24, 0, 34)
    sendBtn.Position = UDim2.new(0, 12, 0, 58)
    sendBtn.BackgroundColor3 = THEME.GR1        -- ✅ solid
    sendBtn.Text = "SEND IT 📨"
    sendBtn.TextColor3 = Color3.fromRGB(15, 15, 15)
    sendBtn.Font = THEME.FONT_HEAD
    sendBtn.TextSize = 14
    sendBtn.AutoButtonColor = false
    sendBtn.Parent = chatPopup
    Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(1, 0)

    local function send()
        if box.Text ~= "" then fakeChat(box.Text) end
        chatPopup:Destroy()
    end
    sendBtn.MouseButton1Click:Connect(send)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then send() end
    end)
end)

createToggle(PageFun, "🌧️ RAINING CHARACTERS (spawn clones!)", THEME.B1, THEME.P1, function(state)
    rainActive = state
    if state then
        task.spawn(function()
            while rainActive do
                getCharacter()
                if Character and RootPart then
                    local clone = Character:Clone()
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
                    clone:PivotTo(RootPart.CFrame + offset)
                    clone.Parent = workspace
                    local cr = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
                    if cr then
                        cr.AssemblyAngularVelocity = Vector3.new(
                            math.random(-15, 15), math.random(-15, 15), math.random(-15, 15))
                    end
                    task.delay(8, function()
                        if clone and clone.Parent then clone:Destroy() end
                    end)
                end
                task.wait(0.3)
            end
        end)
    end
end)

createSection(PageFun, "Orbit Settings")
createSlider(PageFun, "Orbit Distance", 3, 25, 8, THEME.A2, THEME.P1, function(value)
    ORBIT_RADIUS = value
end)
createSlider(PageFun, "Orbit Speed", 1, 10, 3, THEME.A2, THEME.P1, function(value)
    ORBIT_SPEED = value
end)

-- ==================== WAYPOINTS ====================
local rebuildWaypointList

createSection(PageWaypoints, "Save Current Position")
createButton(PageWaypoints, "📍 SAVE Waypoint Here", THEME.GR1, THEME.GR2, function()
    getCharacter()
    local name = "Spot #" .. tostring(#Waypoints + 1)
    table.insert(Waypoints, {name = name, cframe = RootPart and RootPart.CFrame or CFrame.new()})
    rebuildWaypointList()
end)

createSection(PageWaypoints, "Saved Places")

local WaypointListFrame = Instance.new("ScrollingFrame")
WaypointListFrame.Size = UDim2.new(1, -8, 0, 200)
WaypointListFrame.BackgroundColor3 = THEME.G1_CARD
WaypointListFrame.BackgroundTransparency = 0.15
WaypointListFrame.BorderSizePixel = 0
WaypointListFrame.ScrollBarThickness = 3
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
emptyWPLabel.Font = THEME.FONT_BODY
emptyWPLabel.TextSize = 12
emptyWPLabel.Parent = WaypointListFrame

function rebuildWaypointList()
    emptyWPLabel.Visible = (#Waypoints == 0)
    for _, c in ipairs(WaypointListFrame:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for i, wp in ipairs(Waypoints) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 34)
        row.BackgroundColor3 = THEME.G1_LIGHT       -- ✅ solid
        row.Parent = WaypointListFrame
        Instance.new("UICorner", row).CornerRadius = UDim.new(1, 0)

        local tpBtn = Instance.new("TextButton")
        tpBtn.Size = UDim2.new(1, -48, 1, 0)
        tpBtn.BackgroundTransparency = 1
        tpBtn.Text = "  📍  " .. wp.name
        tpBtn.TextColor3 = THEME.TEXT
        tpBtn.Font = THEME.FONT_BODY
        tpBtn.TextSize = 12
        tpBtn.TextXAlignment = Enum.TextXAlignment.Left
        tpBtn.Parent = row
        tpBtn.MouseButton1Click:Connect(function()
            teleportTo(wp.cframe)
        end)

        local delBtn = Instance.new("TextButton")
        delBtn.Size = UDim2.new(0, 32, 1, -8)
        delBtn.Position = UDim2.new(1, -36, 0, 4)
        delBtn.BackgroundColor3 = THEME.PINK2          -- ✅ solid
        delBtn.Text = "✕"
        delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        delBtn.Font = THEME.FONT_BOLD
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

-- ==================== PLAYER ====================
createSection(PagePlayer, "Movement  ·  anti-cheat SAFE 🥷")
createToggle(PagePlayer, "🦘 Infinite Jump (physics-fixed)", THEME.B1, THEME.B2, setInfJump)
createToggle(PagePlayer, "🛫 FLY MODE (invisible to anti-cheat!)", THEME.GR1, THEME.GR2, setFly)

createSection(PagePlayer, "Jump / Fly Settings")
createSlider(PagePlayer, "Jump Velocity", 20, 300, 60, THEME.B1, THEME.P1, function(value)
    JUMP_VELOCITY = value
end)
createSlider(PagePlayer, "Fly Speed", 10, 200, 50, THEME.GR1, THEME.A3, function(value)
    FLY_SPEED = value
end)

createSection(PagePlayer, "One-Shot Boosts")
createButton(PagePlayer, "🚀 Super Jump (one big hop!)", THEME.A3, THEME.PINK1, function()
    forceJump(JUMP_VELOCITY * 1.5)
end)

-- ==================== UTILITY ====================
createSection(PageSettings, "Bypass Status 🥷")
local execInfo = Instance.new("TextLabel")
execInfo.Size = UDim2.new(1, -8, 0, 84)
execInfo.BackgroundColor3 = THEME.G1_CARD
execInfo.BackgroundTransparency = 0.15
execInfo.BorderSizePixel = 0
execInfo.TextColor3 = THEME.TEXT_DIM
execInfo.Font = THEME.FONT_BODY
execInfo.TextSize = 12
execInfo.TextWrapped = true
execInfo.Text = "🥷 IDontLikeHackers: disabled + destroyed"
    .. "\n🛫 Fly method: LinearVelocity + AlignOrientation (undetectable)"
    .. "\n🕵️ Executor: " .. EXECUTOR_NAME .. " · Parented via: " .. parentedTo
    .. "\nfiretouchinterest: " .. (HAS_FIRETOUCH and "✅ supported" or "❌ fallback active")
execInfo.LayoutOrder = nextOrder(PageSettings)
execInfo.Parent = PageSettings
Instance.new("UICorner", execInfo).CornerRadius = UDim.new(0, 12)

createSection(PageSettings, "Executor Info 🕵️")
createButton(PageSettings, "📋 Copy Executor Info", THEME.A3, THEME.A1, function()
    local info = "Apple's Mod Closet v6.3 | Executor: " .. EXECUTOR_NAME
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
end)
createSection(PageSettings, "Session")
createToggle(PageSettings, "💤 Anti-AFK (never get kicked)", THEME.A3, THEME.A2, setAntiAFK)
createButton(PageSettings, "🔄 Rejoin Server", THEME.PINK1, THEME.PINK2, function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
createButton(PageSettings, "❌ Unload Apple's Mod Closet", THEME.P1, THEME.P2, function()
    farmActive = false
    rainActive = false
    ESPActive = false
    if espConn then espConn:Disconnect() end
    if AntiAFKConn then AntiAFKConn:Disconnect() end
    if infJumpConn then infJumpConn:Disconnect() end
    if spasmConn then spasmConn:Disconnect() end
    if spasmVel then spasmVel:Destroy() end
    if orbitConn then orbitConn:Disconnect() end
    if spinConn then spinConn:Disconnect() end
    if noclipConn then noclipConn:Disconnect() end
    if flingConn then flingConn:Disconnect() end
    clearFlyBodies()
    if ESPFolder then ESPFolder:Destroy() end
    ScreenGui:Destroy()
end)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -8, 0, 50)
infoLabel.BackgroundColor3 = THEME.G1_CARD
infoLabel.BackgroundTransparency = 0.15
infoLabel.BorderSizePixel = 0
infoLabel.TextColor3 = THEME.TEXT_DIM
infoLabel.Font = THEME.FONT_BODY
infoLabel.TextSize = 12
infoLabel.TextWrapped = true
infoLabel.Text = "🍎 Apple's Mod Closet v6.3 · Secret Staycation by ChocolateAnts 🍫"
    .. "\nRightCtrl toggles the window · " .. EXECUTOR_NAME .. " · made with 💜"
infoLabel.LayoutOrder = 99
infoLabel.Parent = PageSettings
Instance.new("UICorner", infoLabel).CornerRadius = UDim.new(0, 12)

-- ===== TAB SWITCHING (solid color tweens) =====
local pages = {PageTeleport, PageFood, PageFun, PageWaypoints, PagePlayer, PageSettings}
local tabBtns = {TabBtnTeleport, TabBtnFood, TabBtnFun, TabBtnWaypoints, TabBtnPlayer, TabBtnSettings}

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

-- ===== RIGHTCTRL =====
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        Main.Visible = not Main.Visible
        if Main.Visible then
            Main.Position = UDim2.new(0.5, -330, -0.5, 0)
            TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, -330, 0.5, -225)
            }):Play()
        end
    end
end)

-- ===== ENTRANCE =====
TweenService:Create(Main, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, -330, 0.5, -225)
}):Play()

-- ===== RESPAWN =====
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    getCharacter()
    unstickCharacter()
    clearFlyBodies()
end)
getCharacter()
unstickCharacter()

print("[AMC] Stage 7/7 — ✅ v6.3 fully loaded! Welcome, " .. LocalPlayer.Name .. "!")

end -- end of main()

-- ===== RUN IT =====
local ok, err = xpcall(main, function(e)
    if type(debug) == "table" and debug.traceback then
        return e .. "\n" .. debug.traceback("", 2)
    end
    return e
end)
if not ok then
    print("[AMC] ❌ FAILED: " .. tostring(err))
    showErrorWindow(err)
end
