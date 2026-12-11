-- Kyroz Hub (AimBot) - Xeno PC - complete single-file
-- Fixes: sens/mira stuck, aim drifting up, Q toggle, custom controls, center FOV/crosshair
-- Auto HOOK/CAMLOCK (real API detection only). GUI safe parent (gethui/PlayerGui).

local env = getgenv and getgenv() or _G
env.ObsidianSilent = env.ObsidianSilent or {}
local Config = env.ObsidianSilent

if Config.Destroy then pcall(Config.Destroy) end

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ====== API DETECTION (real only) ======
local function hasFn(name)
	local ok, v = pcall(function()
		return (env and rawget(env, name)) or rawget(_G, name) or (getfenv and rawget(getfenv(), name))
	end)
	return ok and type(v) == "function", ok and v or nil
end

local HAS_HOOKMM, hookmetamethod = hasFn("hookmetamethod")
local HAS_GETNAMECALL, getnamecallmethod = hasFn("getnamecallmethod")
local HAS_NEWCLOSURE, newcclosure = hasFn("newcclosure")
local HAS_GETHUI, gethui = hasFn("gethui")
local HAS_MOUSEMOVE, mousemoverel = hasFn("mousemoverel")

local function protectFn(fn)
	if HAS_NEWCLOSURE and type(newcclosure) == "function" then
		local ok, wrapped = pcall(newcclosure, fn)
		if ok and wrapped then return wrapped end
	end
	return fn
end

-- ====== CONFIG ======
Config.Version = "xeno-obsidian-silent-3"
Config.GuiName = "KyrozHubUI"
Config.Open = true
Config.AimbotEnabled = false
Config.AimMode = "Perfecto" -- God / Duro / Suave / VisibleCerca / Perfecto
Config.Mode = (HAS_HOOKMM and HAS_GETNAMECALL) and "HOOK" or "CAMLOCK" -- auto; hook only if real
Config.HookSupported = HAS_HOOKMM and HAS_GETNAMECALL
Config.TeamCheck = true
Config.AliveCheck = true
Config.VisibilityCheck = true
Config.IgnoreFriends = false
Config.UsePrediction = true
Config.Prediction = 0.125
Config.PredictionHorizontal = 1.0
Config.PredictionVertical = 0.0 -- FIX: 0 prevents aim drifting upward on jumps
Config.StickyAim = true
Config.StickyRadiusMultiplier = 1.25
Config.LockTargetWhileAiming = true
Config.AimPart = "Head" -- Head/Body/Nearest
Config.TargetPriority = "Crosshair" -- Crosshair/Distance/Health
Config.FovEnabled = true
Config.FovRadius = 140
Config.FovFollowMouse = false -- fixed center (fixes sens/mouse fight)
Config.ShowFov = true
Config.ShowCrosshair = true
Config.CrosshairSize = 8
Config.CrosshairGap = 4
Config.CrosshairThickness = 2
Config.CrosshairDot = true
Config.CrosshairColor = Color3.fromRGB(255, 90, 90)
Config.CrosshairTargetColor = Color3.fromRGB(90, 255, 140)
Config.MaxDistance = 2500
Config.VisibleMaxDistance = 600
Config.Smoothness = 0.18 -- Suave blend
Config.DuroStrength = 0.65 -- Duro (menos brusco para no sentirse pegado)
Config.VisibleStrength = 0.55 -- VisibleCerca
Config.HardModes = { God = true, Duro = true }
Config.DeadzoneRadius = 0 -- 0 = max pegado a la parte seleccionada
Config.AimSmoothingByDistance = false
Config.RequireAimKey = false -- hold key to aim
Config.AimHoldKey = Enum.UserInputType.MouseButton2
Config.AimToggleKey = Enum.KeyCode.Q -- toggle autopuntado (PC)
Config.UseToggleKey = true
Config.PanelToggleKey = Enum.KeyCode.RightShift
Config.MobileMode = "Auto" -- Auto / On / Off
Config.ShowMobileButtons = true
Config.AimbotToggleKey = Enum.KeyCode.RightControl

-- Anti-recoil (compensa el kick de camara hacia arriba al disparar)
Config.AntiRecoilEnabled = true
Config.AntiRecoilStrength = 1.2 -- positivo baja la mira (compensa recoil que sube). negativo invierte
Config.AntiRecoilMode = "Hold" -- Hold = mientras MB1 presionado; Shot = por disparo
Config.AntiRecoilAllowTouch = false -- mobile: activa solo si tu executor no dispara MouseButton1
Config.TracersEnabled = true
Config.TracerDuration = 0.7
Config.ImpactSize = 0.35
Config.MaxTracers = 30

-- ESP / Visuals
Config.EspEnabled = true
Config.EspMaxDistance = 3000
Config.EspBox = true
Config.EspBoxStyle = "Corner" -- Full / Corner
Config.EspBoxFilled = false
Config.EspBoxFillTransparency = 0.85
Config.EspBoxThickness = 1
Config.EspBoxOutline = true
Config.EspCornerSize = 0.28
Config.EspName = true
Config.EspHealthBar = true
Config.EspHealthText = true
Config.EspDistance = true
Config.EspEquipped = true
Config.EspInventory = true
Config.EspInventoryLines = 3
Config.EspShowTargetOnly = false
Config.EspHighlight = true
Config.EspTracer = false
Config.EspTracerFrom = "Bottom" -- Bottom/Center
Config.EspColorByHealth = true
Config.EspEnemyColor = Color3.fromRGB(255, 80, 80)
Config.EspTeamColor = Color3.fromRGB(80, 200, 255)
Config.EspTargetColor = Color3.fromRGB(255, 230, 80)
Config.EspVisibleColor = Color3.fromRGB(120, 255, 120)
Config.EspTextSize = 13
Config.EspSkeleton = false
Config.EspHeadDot = false
Config.EspLookLine = false
Config.EspChamsTransparency = 0.75
Config.EspDistanceFade = false
Config.EspRainbow = false
Config.EspRainbowSpeed = 1
Config.EspTargetLine = false
Config.EspSnaplineThickness = 1
Config.EspUseVisibleColor = false
Config.ShowDistance = true
Config.ShowEquipped = true
Config.ShowInventory = true
Config.ShowInventoryPanel = true
Config.InventoryPanelMaxItems = 18
Config.ScanInterval = 0.05
Config.EspUpdateInterval = 0.1

-- Streamer mode (oculta TODO lo visual en pantalla; aimbot sigue activo)
Config.StreamerMode = false
Config.StreamerHideGui = true
Config.StreamerHideEsp = true
Config.StreamerHideFov = true
Config.StreamerHideCrosshair = true
Config.StreamerHideTracers = true
Config.StreamerModeKey = Enum.KeyCode.Insert

-- ====== KYROZ PvP / UI / OPTIMIZER defaults ======
Config.UIAccent = Color3.fromRGB(255, 45, 70)
Config.UIAccent2 = Color3.fromRGB(255, 90, 90)
Config.UITheme = "ObsidianRed" -- ObsidianRed / Crimson / Mono
Config.GuiScale = 1
Config.GuiBlur = false
Config.UIAnimations = true
Config.UISounds = false
Config.UINotifications = true
Config.Minimized = false

Config.SilentAim = true
Config.SilentAimEnabled = true
Config.Triggerbot = false
Config.TriggerbotDelay = 0.06
Config.AimFov = 140
Config.AimSmoothness = 18 -- 0-100 visual scale

-- Combat
Config.AutoClicker = false
Config.AutoClickerCPS = 10
Config.CPSLimiter = true
Config.CPSLimit = 14
Config.HitboxVisualizer = false
Config.ReachDisplay = false
Config.ReachDistance = 8
Config.AutoBlock = false
Config.CriticalsDisplay = false
Config.TargetStrafe = false
Config.TargetStrafeSpeed = 8
Config.TargetStrafeRadius = 8
Config.ComboCounter = false

-- Movement
Config.Sprint = false
Config.SprintSpeed = 24
Config.SpeedDisplay = true
Config.StrafeEnabled = false
Config.NoSlow = false
Config.StepEnabled = false
Config.StepHeight = 2
Config.Fly = false
Config.FlySpeed = 60
Config.MovementHUD = true

-- Player / World displays
Config.PlayerInfo = true
Config.TargetInfo = true
Config.HealthDisplay = true
Config.DistanceDisplay = true
Config.EquipmentDisplay = true
Config.StatusIndicators = true
Config.Fullbright = false
Config.EntityIndicators = false
Config.DroppedItems = false
Config.LocationHUD = false
Config.WorldInfo = false

-- Optimizer
Config.OptimizerMode = "Off" -- Off / Ligero / Moderado / OP
Config._OptimizerBackup = Config._OptimizerBackup or nil

-- Custom behavior toggles (fix sens/mira stuck)
Config.UseCameraAim = true      -- camlock camera steering (main)
Config.UseMouseMove = false     -- OFF by default (can break sens/camera feel on some executors)
Config.MouseMoveScale = 0.35
Config.LockMouseOnHard = false  -- DEFAULT FALSE: prevents sens death/stuck mouse
Config.ForceMouseUnlock = true  -- keep mouse free when not aiming
Config.RestoreSensitivityOnDisable = true
Config.OriginalMouseDeltaSensitivity = nil -- unused

local State = {
	Target = nil,
	TargetPart = nil,
	AimPoint2D = nil,
	AimWorldPos = nil,
	LastScan = 0,
	LastEsp = 0,
	AimHeld = false,
	Connections = {},
	Tracers = {},
	Esp = {}, -- [player] = {hl, bb, nameLbl, hpLbl, invLbl, distLbl}
	InventorySignature = nil,
	Destroyed = false,
	GuiOk = false,
	Refs = {},
	HookInstalled = false,
	OldNamecall = nil,
	MouseLockedByScript = false,
	SensZeroedByScript = false,
	OriginalMouseDeltaSensitivity = nil, -- unused
	Mouse1Held = false,
	TouchShootHeld = false,
	LastAutoClick = 0,
	LastTrigger = 0,
	StrafeAngle = 0,
	OriginalWalkSpeed = nil,
	OriginalJumpPower = nil,
	OriginalAutoRotate = nil,
	FlyBV = nil,
	FlyBG = nil,
	Blur = nil,
	OptimizerApplied = "Off",
	OptimizerBackup = nil,
}

local aimBindName = "ObsidianSilent_AimBind_" .. tostring(math.random(10000,99999))

local function now() return os.clock() end
local function safeDisconnect(c) if c then pcall(function() c:Disconnect() end) end end

local function isAlive(plr)
	if not Config.AliveCheck then return true end
	local char = plr and plr.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

local function isTeammate(plr)
	if not Config.TeamCheck then return false end
	if not LocalPlayer.Team or not plr.Team then return false end
	return LocalPlayer.Team == plr.Team
end

local function getCharacter(plr)
	return plr and plr.Character or nil
end

local function getHumanoid(plr)
	local char = getCharacter(plr)
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end

local function getNearestPartToCursor(char)
	if not char then return nil end
	local aimPoint = getAimPoint()
	local best, bestDist = nil, math.huge
	local candidates = {"Head", "UpperTorso", "HumanoidRootPart", "LowerTorso", "Torso"}
	for _, name in ipairs(candidates) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			local sp, onScreen, depth = worldToScreen(part.Position)
			if onScreen and depth > 0 then
				local d = (sp - aimPoint).Magnitude
				if d < bestDist then
					bestDist = d
					best = part
				end
			end
		end
	end
	return best or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function getAimPart(char)
	if not char then return nil end
	if Config.AimPart == "Nearest" then
		return getNearestPartToCursor(char)
	end
	if Config.AimPart == "Body" then
		return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
	end
	-- Head mode: prefer actual Head for "pegar la mira al la parte seleccionada"
	return char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
end

local function getAimPoint()
	if Config.FovFollowMouse then
		local m = UIS:GetMouseLocation()
		return Vector2.new(m.X, m.Y)
	end
	local vp = Camera.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

local function worldToScreen(pos)
	local v3, onScreen = Camera:WorldToViewportPoint(pos)
	return Vector2.new(v3.X, v3.Y), onScreen, v3.Z
end

local function getViewportCenter()
	return getAimPoint()
end

local function worldToViewport(pos)
	local v2, on, depth = worldToScreen(pos)
	return v2, on, depth
end

local function hasLineOfSight(char, worldPos)
	if not Config.VisibilityCheck then return true end
	local origin = Camera.CFrame.Position
	local dir = (worldPos - origin)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = {LocalPlayer.Character}
	for _, t in ipairs(State.Tracers) do
		if t.part and t.part.Parent then table.insert(filter, t.part) end
	end
	params.FilterDescendantsInstances = filter
	params.IgnoreWater = true
	local result = Workspace:Raycast(origin, dir, params)
	if not result then return true end
	return result.Instance and result.Instance:IsDescendantOf(char)
end

local function predictPos(part)
	local pos = part.Position
	if not Config.UsePrediction then return pos end
	local vel = part.AssemblyLinearVelocity or part.Velocity or Vector3.new(0,0,0)
	-- FIX: vertical prediction default 0 so it doesn't aim upward when target jumps
	local pred = Vector3.new(
		vel.X * Config.Prediction * (Config.PredictionHorizontal or 1),
		vel.Y * Config.Prediction * (Config.PredictionVertical or 0),
		vel.Z * Config.Prediction * (Config.PredictionHorizontal or 1)
	)
	return pos + pred
end
-- ====== INVENTORY / RARITY (OP display) ======
local RARITY_COLORS = {
	common = Color3.fromRGB(180,180,180),
	uncommon = Color3.fromRGB(90, 220, 120),
	rare = Color3.fromRGB(90, 170, 255),
	epic = Color3.fromRGB(180, 100, 255),
	legendary = Color3.fromRGB(255, 170, 60),
	mythic = Color3.fromRGB(255, 90, 90),
}

local function detectRarity(obj, name)
	local n = (name or (obj and obj.Name) or ""):lower()
	local function fromText(t)
		if not t then return nil end
		t = tostring(t):lower()
		if t:find("myth") then return "mythic" end
		if t:find("legend") then return "legendary" end
		if t:find("epic") then return "epic" end
		if t:find("rare") then return "rare" end
		if t:find("uncommon") or t:find("green") then return "uncommon" end
		if t:find("common") or t:find("gray") or t:find("grey") then return "common" end
		return nil
	end
	if obj and obj.GetAttributes then
		local ok, attrs = pcall(function() return obj:GetAttributes() end)
		if ok and type(attrs) == "table" then
			for k,v in pairs(attrs) do
				local kl = tostring(k):lower()
				if kl:find("rarity") or kl:find("tier") or kl:find("quality") then
					local rr = fromText(v)
					if rr then return rr end
				end
			end
		end
	end
	local r = fromText(n)
	if r then return r end
	if obj then
		for _, d in ipairs(obj:GetDescendants()) do
			if d:IsA("StringValue") then
				local rr = fromText(d.Value)
				if rr then return rr end
			elseif d:IsA("TextLabel") then
				local rr = fromText(d.Text)
				if rr then return rr end
			end
		end
	end
	if n:find("god") or n:find("divine") then return "mythic" end
	return "common"
end

local function rarityColor(r) return RARITY_COLORS[r] or RARITY_COLORS.common end
local function colorToRich(c3)
	return string.format("rgb(%d,%d,%d)", math.floor(c3.R*255+0.5), math.floor(c3.G*255+0.5), math.floor(c3.B*255+0.5))
end

local function getToolIcon(obj)
	if not obj then return nil end
	if obj:IsA("Tool") and obj.TextureId and obj.TextureId ~= "" then return obj.TextureId end
	for _, d in ipairs(obj:GetDescendants()) do
		if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image and d.Image ~= "" then return d.Image end
		if d:IsA("Decal") and d.Texture and d.Texture ~= "" then return d.Texture end
	end
	return nil
end

local function collectItems(plr)
	local items = {}
	local function addFrom(container, equippedFlag)
		if not container then return end
		for _, obj in ipairs(container:GetChildren()) do
			if obj:IsA("Tool") or obj:IsA("Model") then
				table.insert(items, {name = obj.Name, obj = obj, equipped = equippedFlag})
			end
		end
	end
	local char = getCharacter(plr)
	local equippedTool = char and char:FindFirstChildOfClass("Tool") or nil
	addFrom(char, true)
	addFrom(plr:FindFirstChildOfClass("Backpack"), false)
	addFrom(plr:FindFirstChildOfClass("StarterGear"), false)

	-- dedupe by name preferring equipped
	local byName = {}
	for _, it in ipairs(items) do
		local prev = byName[it.name]
		if not prev or (it.equipped and not prev.equipped) then
			byName[it.name] = it
		end
	end
	local out = {}
	for _, v in pairs(byName) do table.insert(out, v) end
	table.sort(out, function(a,b)
		if a.equipped ~= b.equipped then return a.equipped end
		return a.name:lower() < b.name:lower()
	end)
	return out, equippedTool and equippedTool.Name or nil
end

local function itemsSignature(items, equippedName)
	local parts = {equippedName or "-"}
	for i, it in ipairs(items) do
		parts[#parts+1] = (it.equipped and "E:" or "B:") .. it.name .. ":" .. detectRarity(it.obj, it.name)
		if i > 30 then break end
	end
	return table.concat(parts, "|")
end

-- ====== MOUSE / SENS SAFETY ======
-- NEVER touch MouseBehavior. Never lock mouse.
-- NEVER change sens during aim. Only emergency repair if sens is already 0
-- (can happen from older broken builds). This runs once on init/manual button.
local function captureSensitivity()
	local ok, v = pcall(function() return UIS.MouseDeltaSensitivity end)
	if ok and type(v) == "number" and v > 0 then
		State.OriginalMouseDeltaSensitivity = v
	end
end

local function repairSensitivityIfZero()
	local ok, v = pcall(function() return UIS.MouseDeltaSensitivity end)
	if not ok or type(v) ~= "number" then return end
	if v == 0 then
		local fix = State.OriginalMouseDeltaSensitivity
		if type(fix) ~= "number" or fix <= 0 then fix = 1 end
		pcall(function() UIS.MouseDeltaSensitivity = fix end)
	end
end

local function restoreMouse(_force) end
local function applyAimMouseBehavior(_isAiming) end

-- ====== GUI ======
local function resolveGuiParent()
	if HAS_GETHUI and type(gethui) == "function" then
		local ok, pgui = pcall(gethui)
		if ok and pgui then return pgui end
	end
	local ok2, pg = pcall(function() return LocalPlayer:WaitForChild("PlayerGui", 5) end)
	if ok2 and pg then return pg end
	return nil
end

local function destroyGui()
	local refs = State.Refs
	if refs and refs.ScreenGui then
		pcall(function() refs.ScreenGui:Destroy() end)
	end
	State.Refs = {}
	State.GuiOk = false
end

local function mk(class, props, parent)
	local obj = Instance.new(class)
	for k,v in pairs(props or {}) do
		pcall(function() obj[k] = v end)
	end
	if parent then obj.Parent = parent end
	return obj
end

local function corner(parent, r) return mk("UICorner", {CornerRadius = UDim.new(0, r or 8)}, parent) end
local function stroke(parent, color, thickness, trans)
	return mk("UIStroke", {Color = color or Color3.fromRGB(70, 80, 110), Thickness = thickness or 1, Transparency = trans or 0}, parent)
end

local function styleButton(btn, kind)
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(240,232,234)
	if kind == "danger" then
		btn.BackgroundColor3 = Color3.fromRGB(70, 24, 30)
		stroke(btn, Color3.fromRGB(140, 50, 60), 1, 0.35)
	elseif kind == "accent" then
		btn.BackgroundColor3 = Color3.fromRGB(120, 28, 42)
		stroke(btn, accent(), 1, 0.25)
	elseif kind == "ghost" then
		btn.BackgroundColor3 = Color3.fromRGB(24, 20, 22)
		stroke(btn, Color3.fromRGB(60, 42, 48), 1, 0.45)
	else
		btn.BackgroundColor3 = Color3.fromRGB(34, 24, 28)
		stroke(btn, Color3.fromRGB(70, 44, 52), 1, 0.4)
	end
	corner(btn, 8)
end

local function tween(obj, props, t)
	if Config.UIAnimations == false then
		for k,v in pairs(props) do pcall(function() obj[k]=v end) end
		return nil
	end
	local ok, tw = pcall(function()
		local tw = TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end)
	return ok and tw or nil
end

local function makeSlider(parent, text, minV, maxV, getVal, setVal, y, fmt)
	local row = mk("Frame", {Size=UDim2.new(1,-10,0,46), Position=UDim2.new(0,5,0,y), BackgroundColor3=Color3.fromRGB(22,16,18), BorderSizePixel=0}, parent)
	corner(row, 8); stroke(row, Color3.fromRGB(58,36,42), 1, 0.45)
	local lbl = mk("TextLabel", {Size=UDim2.new(1,-80,0,18), Position=UDim2.new(0,10,0,5), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamSemibold, TextSize=12, TextColor3=Color3.fromRGB(236,228,230), TextXAlignment=Enum.TextXAlignment.Left}, row)
	local val = mk("TextLabel", {Size=UDim2.new(0,70,0,18), Position=UDim2.new(1,-78,0,5), BackgroundTransparency=1, Text="", Font=Enum.Font.GothamBold, TextSize=11, TextColor3=accent(), TextXAlignment=Enum.TextXAlignment.Right}, row)
	local bar = mk("Frame", {Size=UDim2.new(1,-20,0,6), Position=UDim2.new(0,10,0,30), BackgroundColor3=Color3.fromRGB(38,28,32), BorderSizePixel=0}, row)
	corner(bar, 99)
	local fill = mk("Frame", {Size=UDim2.new(0,0,1,0), BackgroundColor3=accent(), BorderSizePixel=0}, bar)
	corner(fill, 99)
	local knob = mk("Frame", {Size=UDim2.new(0,12,0,12), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0,0,0.5,0), BackgroundColor3=Color3.fromRGB(255,235,238), BorderSizePixel=0}, bar)
	corner(knob, 99)
	local function fmtVal(v)
		if fmt == "int" then return tostring(math.floor(v+0.5)) end
		if fmt == "deg" then return tostring(math.floor(v+0.5)) .. "°" end
		if fmt == "pct" then return tostring(math.floor(v+0.5)) .. "%" end
		if fmt == "float2" then return string.format("%.2f", v) end
		if fmt == "float1" then return string.format("%.1f", v) end
		return tostring(v)
	end
	local function setFromX(x)
		local ax = math.clamp(x - bar.AbsolutePosition.X, 0, math.max(1, bar.AbsoluteSize.X))
		local ratio = (bar.AbsoluteSize.X > 0) and (ax / bar.AbsoluteSize.X) or 0
		local raw = minV + (maxV-minV)*ratio
		if fmt == "int" or fmt == "deg" or fmt == "pct" then raw = math.floor(raw + 0.5) end
		setVal(raw)
		local shown = tonumber(getVal()) or raw
		local r2 = (maxV-minV) ~= 0 and math.clamp((shown-minV)/(maxV-minV),0,1) or 0
		fill.Size = UDim2.new(r2,0,1,0)
		knob.Position = UDim2.new(r2,0,0.5,0)
		val.Text = fmtVal(shown)
		refreshStatus()
	end
	local function sync()
		local v = tonumber(getVal()) or minV
		local r = (maxV-minV) ~= 0 and math.clamp((v-minV)/(maxV-minV),0,1) or 0
		fill.Size = UDim2.new(r,0,1,0)
		knob.Position = UDim2.new(r,0,0.5,0)
		val.Text = fmtVal(v)
	end
	local dragging = false
	bar.InputBegan:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then dragging=true; setFromX(inp.Position.X) end end)
	bar.InputEnded:Connect(function(inp) if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
	UIS.InputChanged:Connect(function(inp) if dragging and (inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch) then setFromX(inp.Position.X) end end)
	sync()
	return row, sync
end

local function makeDropdown(parent, text, options, getVal, setVal, y)
	local rowH = 34
	local row = mk("Frame", {Size=UDim2.new(1,-10,0,rowH), Position=UDim2.new(0,5,0,y), BackgroundColor3=Color3.fromRGB(22,16,18), BorderSizePixel=0, ClipsDescendants=true, ZIndex=5}, parent)
	corner(row, 8); stroke(row, Color3.fromRGB(58,36,42), 1, 0.45)
	local lbl = mk("TextLabel", {Size=UDim2.new(1,-140,0,18), Position=UDim2.new(0,10,0,8), BackgroundTransparency=1, Text=text, Font=Enum.Font.GothamSemibold, TextSize=12, TextColor3=Color3.fromRGB(236,228,230), TextXAlignment=Enum.TextXAlignment.Left, ZIndex=6}, row)
	local btn = mk("TextButton", {Size=UDim2.new(0,120,0,24), Position=UDim2.new(1,-126,0,5), Text="", Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.fromRGB(245,230,232), BackgroundColor3=Color3.fromRGB(38,22,28), BorderSizePixel=0, ZIndex=6, AutoButtonColor=false}, row)
	corner(btn, 7); stroke(btn, accent(), 1, 0.5)
	local list = mk("Frame", {Size=UDim2.new(1,-12,0,#options*26), Position=UDim2.new(0,6,0,34), BackgroundTransparency=1, ZIndex=6}, row)
	local open = false
	local function refresh()
		btn.Text = tostring(getVal()) .. "  ▾"
	end
	local function rebuild()
		for _,c in ipairs(list:GetChildren()) do c:Destroy() end
		for i,opt in ipairs(options) do
			local o = mk("TextButton", {Size=UDim2.new(1,0,0,24), Position=UDim2.new(0,0,0,(i-1)*26), BackgroundColor3=(tostring(getVal())==tostring(opt)) and Color3.fromRGB(70,24,34) or Color3.fromRGB(30,22,26), Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=11, TextColor3=Color3.fromRGB(235,225,228), BorderSizePixel=0, ZIndex=7, AutoButtonColor=false}, list)
			corner(o,6)
			o.MouseButton1Click:Connect(function()
				setVal(opt)
				open=false
				row.Size = UDim2.new(1,-10,0,rowH)
				refresh(); rebuild(); refreshStatus()
			end)
		end
	end
	btn.MouseButton1Click:Connect(function()
		open = not open
		row.Size = UDim2.new(1,-10,0, open and (rowH + 6 + #options*26) or rowH)
		refresh(); rebuild()
	end)
	rebuild(); refresh()
	return row, refresh
end

local function styleLabel(lbl, size, color, bold)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color or Color3.fromRGB(230,230,235)
	lbl.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	lbl.TextSize = size or 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.BorderSizePixel = 0
end

local function statusMode()
	return Config.Mode .. (Config.HookSupported and " (hook ok)" or " (hook ausente)")
end

local function accent()
	return Config.UIAccent or Color3.fromRGB(255,45,70)
end
local function accent2()
	return Config.UIAccent2 or Color3.fromRGB(255,90,90)
end
local function themeBg()
	local t = Config.UITheme
	if t == "Crimson" then return Color3.fromRGB(18,8,10), Color3.fromRGB(24,10,13), Color3.fromRGB(34,14,18) end
	if t == "Mono" then return Color3.fromRGB(12,12,14), Color3.fromRGB(18,18,20), Color3.fromRGB(26,26,30) end
	return Color3.fromRGB(10,10,12), Color3.fromRGB(16,14,16), Color3.fromRGB(24,18,20) -- ObsidianRed
end

local function notify(text, kind)
	if Config.UINotifications == false then return end
	local refs = State.Refs
	local host = refs and refs.NotifHost
	if not host or not host.Parent then
		warn("[KYROZ] " .. tostring(text))
		return
	end
	local col = accent()
	if kind == "warn" then col = Color3.fromRGB(255, 170, 70) end
	if kind == "bad" then col = Color3.fromRGB(255, 80, 80) end
	if kind == "ok" then col = Color3.fromRGB(90, 255, 150) end
	local f = mk("Frame", {Size=UDim2.new(1,0,0,34), BackgroundColor3=Color3.fromRGB(20,16,18), BorderSizePixel=0, BackgroundTransparency=0.08}, host)
	corner(f, 8); stroke(f, col, 1, 0.35)
	mk("Frame", {Size=UDim2.new(0,3,1,-10), Position=UDim2.new(0,6,0,5), BackgroundColor3=col, BorderSizePixel=0}, f)
	local l = mk("TextLabel", {Size=UDim2.new(1,-18,1,0), Position=UDim2.new(0,14,0,0), BackgroundTransparency=1, Text=tostring(text), TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamSemibold, TextSize=11, TextColor3=Color3.fromRGB(235,225,228), TextTruncate=Enum.TextTruncate.AtEnd}, f)
	task.delay(2.2, function()
		if f and f.Parent then
			pcall(function()
				if Config.UIAnimations ~= false then
					TweenService:Create(f, TweenInfo.new(0.2), {BackgroundTransparency=1}):Play()
					TweenService:Create(l, TweenInfo.new(0.2), {TextTransparency=1}):Play()
					task.wait(0.22)
				end
				f:Destroy()
			end)
		end
	end)
end


local StateFullbrightBackup = nil
local function applyFullbright(on)
	local L = game:GetService("Lighting")
	if on then
		if not State._FullbrightBackup then
			State._FullbrightBackup = {
				Brightness = L.Brightness,
				ClockTime = L.ClockTime,
				FogEnd = L.FogEnd,
				GlobalShadows = L.GlobalShadows,
				Ambient = L.Ambient,
				OutdoorAmbient = L.OutdoorAmbient,
			}
		end
		pcall(function()
			L.Brightness = 2
			L.ClockTime = 14
			L.FogEnd = 100000
			L.GlobalShadows = false
			L.Ambient = Color3.fromRGB(178,178,178)
			L.OutdoorAmbient = Color3.fromRGB(178,178,178)
		end)
	else
		local b = State._FullbrightBackup
		if b then
			pcall(function()
				L.Brightness = b.Brightness
				L.ClockTime = b.ClockTime
				L.FogEnd = b.FogEnd
				L.GlobalShadows = b.GlobalShadows
				L.Ambient = b.Ambient
				L.OutdoorAmbient = b.OutdoorAmbient
			end)
		end
	end
end
local function setBlurEnabled(on)
	pcall(function()
		if on then
			local b = Lighting:FindFirstChild("KyrozBlur")
			if not b then b = Instance.new("BlurEffect"); b.Name="KyrozBlur"; b.Parent = Lighting end
			b.Size = 10
			b.Enabled = true
			State.Blur = b
		else
			local b = Lighting:FindFirstChild("KyrozBlur")
			if b then b.Enabled = false end
			if State.Blur then State.Blur.Enabled = false end
		end
	end)
end


local function getEquippedToolName(plr)
	local char = plr and plr.Character
	if not char then return nil end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then return tool.Name end
	-- some games store equipped in attributes
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		local ok, v = pcall(function() return hum:GetAttribute("Equipped") or hum:GetAttribute("CurrentWeapon") end)
		if ok and v then return tostring(v) end
	end
	return nil
end
local function getHumanoidLocal()
	local char = LocalPlayer and LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid") or nil
end
local function getHRP()
	local char = LocalPlayer and LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart") or nil
end

local function applyOptimizer(mode)
	mode = mode or Config.OptimizerMode or "Off"
	if State.OptimizerApplied == mode and mode ~= "Off" then return end
	-- backup once
	if not State.OptimizerBackup then
		State.OptimizerBackup = {
			GlobalShadows = Lighting.GlobalShadows,
			FogEnd = Lighting.FogEnd,
			Brightness = Lighting.Brightness,
			ClockTime = Lighting.ClockTime,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
			QualityLevel = settings().Rendering and settings().Rendering.QualityLevel or nil,
			parts = {},
			effects = {},
		}
	end
	local function setQuality(level)
		pcall(function()
			if settings() and settings().Rendering then settings().Rendering.QualityLevel = level end
		end)
	end
	local function restoreVisuals()
		local b = State.OptimizerBackup
		if not b then return end
		pcall(function()
			Lighting.GlobalShadows = b.GlobalShadows
			Lighting.FogEnd = b.FogEnd
			Lighting.Brightness = b.Brightness
			Lighting.EnvironmentDiffuseScale = b.EnvironmentDiffuseScale
			Lighting.EnvironmentSpecularScale = b.EnvironmentSpecularScale
		end)
		if b.QualityLevel then setQuality(b.QualityLevel) end
		for obj, st in pairs(b.parts) do
			pcall(function()
				if obj and obj.Parent then
					if st.Material ~= nil then obj.Material = st.Material end
					if st.Reflectance ~= nil then obj.Reflectance = st.Reflectance end
					if st.CastShadow ~= nil then obj.CastShadow = st.CastShadow end
				end
			end)
		end
		for obj, st in pairs(b.effects) do
			pcall(function() if obj and obj.Parent and st.Enabled ~= nil then obj.Enabled = st.Enabled end end)
		end
	end
	local function stripEffects(disableAll, materialsSimple)
		for _, obj in ipairs(game:GetDescendants()) do
			if materialsSimple and obj:IsA("BasePart") then
				if State.OptimizerBackup.parts[obj] == nil then
					State.OptimizerBackup.parts[obj] = {Material=obj.Material, Reflectance=obj.Reflectance, CastShadow=obj.CastShadow}
				end
				pcall(function()
					obj.Material = Enum.Material.Plastic
					obj.Reflectance = 0
					obj.CastShadow = false
				end)
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
				if State.OptimizerBackup.effects[obj] == nil then State.OptimizerBackup.effects[obj] = {Enabled=obj.Enabled} end
				pcall(function() obj.Enabled = false end)
			elseif disableAll and (obj:IsA("BloomEffect") or obj:IsA("SunRaysEffect") or obj:IsA("ColorCorrectionEffect") or obj:IsA("DepthOfFieldEffect") or obj:IsA("BlurEffect") or obj:IsA("Atmosphere")) then
				if obj.Name ~= "KyrozBlur" then
					if State.OptimizerBackup.effects[obj] == nil then State.OptimizerBackup.effects[obj] = {Enabled=obj.Enabled} end
					pcall(function() obj.Enabled = false end)
				end
			elseif (not disableAll) and (obj:IsA("DepthOfFieldEffect") or obj:IsA("SunRaysEffect")) then
				if State.OptimizerBackup.effects[obj] == nil then State.OptimizerBackup.effects[obj] = {Enabled=obj.Enabled} end
				pcall(function() obj.Enabled = false end)
			end
		end
	end

	if mode == "Off" then
		restoreVisuals()
		State.OptimizerApplied = "Off"
		notify("Optimizer: OFF", "ok")
		return
	end
	if mode == "Ligero" then
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0
		end)
		setQuality(Enum.QualityLevel.Level04)
		stripEffects(false, false)
		State.OptimizerApplied = "Ligero"
		notify("Optimizer: LIGERO aplicado", "ok")
		return
	end
	if mode == "Moderado" then
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
			Lighting.Brightness = 1
			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0
		end)
		setQuality(Enum.QualityLevel.Level02)
		stripEffects(true, false)
		State.OptimizerApplied = "Moderado"
		notify("Optimizer: MODERADO aplicado", "ok")
		return
	end
	if mode == "OP" then
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
			Lighting.Brightness = 1
			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0
			for _,v in ipairs(Lighting:GetChildren()) do
				if v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("PostEffect") then
					if State.OptimizerBackup.effects[v] == nil then State.OptimizerBackup.effects[v] = {Enabled = v.Enabled ~= false} end
					pcall(function() if v:IsA("PostEffect") then v.Enabled=false end end)
				end
			end
		end)
		setQuality(Enum.QualityLevel.Level01)
		stripEffects(true, true)
		-- extra terrain/water cheapening
		pcall(function()
			local t = Workspace:FindFirstChildOfClass("Terrain")
			if t then
				t.WaterWaveSize = 0; t.WaterWaveSpeed = 0; t.WaterReflectance = 0; t.WaterTransparency = 1
				if State.OptimizerBackup.Decoration == nil then State.OptimizerBackup.Decoration = t.Decoration end
				t.Decoration = false
			end
		end)
		State.OptimizerApplied = "OP"
		notify("Optimizer: OP aplicado (max FPS)", "ok")
		return
	end
end

local function isMobileDevice()
	local mode = Config.MobileMode or "Auto"
	if mode == "On" then return true end
	if mode == "Off" then return false end
	local okT, touch = pcall(function() return UIS.TouchEnabled end)
	local okK, kb = pcall(function() return UIS.KeyboardEnabled end)
	local touchOn = okT and touch or false
	local kbOn = okK and kb or false
	return touchOn and (not kbOn)
end

local function statusText()
	local t = State.Target and State.Target.Name or "ninguno"
	local lock = (Config.AimbotEnabled and "ON" or "OFF")
	local ar = (Config.AntiRecoilEnabled and ("ON " .. string.format("%.1f", tonumber(Config.AntiRecoilStrength) or 0)) or "OFF")
	local platform = isMobileDevice() and "MOBILE" or "PC"
	local sm = Config.StreamerMode and " | STREAMER" or ""
	return string.format("Aim:%s | Mode:%s | Part:%s | Pri:%s | AR:%s | FOV:%d | T:%s | %s | %s%s",
		lock, Config.AimMode, Config.AimPart, (Config.TargetPriority or "Crosshair"), ar, Config.FovRadius, t, platform, statusMode(), sm)
end

local function refreshStatus()
	local r = State.Refs
	if r and r.Status and r.Status.Parent then
		r.Status.Text = statusText()
	end
	if r and r.SubStatus and r.SubStatus.Parent then
		r.SubStatus.Text = (Config.AimbotEnabled and "Aim ON" or "Aim OFF") .. " | " .. (Config.StreamerMode and "Stream" or "Live")
	end
	if r and r.StatusDot and r.StatusDot.Parent then
		r.StatusDot.BackgroundColor3 = Config.AimbotEnabled and accent() or Color3.fromRGB(120,120,120)
	end
	if r and r.AimMobileBtn and r.AimMobileBtn.Parent then
		r.AimMobileBtn.Text = Config.AimbotEnabled and "AIM: ON" or "AIM: OFF"
		r.AimMobileBtn.BackgroundColor3 = Config.AimbotEnabled and accent() or Color3.fromRGB(70, 24, 30)
	end
	if r and r.ARValue and r.ARValue.Parent then
		r.ARValue.Text = string.format("%.1f", tonumber(Config.AntiRecoilStrength) or 0)
	end
	if r and r.FovValue and r.FovValue.Parent then
		r.FovValue.Text = tostring(Config.FovRadius)
	end
	if r and r.EspDistValue and r.EspDistValue.Parent then
		r.EspDistValue.Text = tostring(Config.EspMaxDistance)
	end
	if r and r.EspLinesValue and r.EspLinesValue.Parent then
		r.EspLinesValue.Text = tostring(Config.EspInventoryLines)
	end
	if r and r.EspTextValue and r.EspTextValue.Parent then
		r.EspTextValue.Text = tostring(Config.EspTextSize)
	end
	if r and r.AimMobileBtn and r.AimMobileBtn.Parent then
		r.AimMobileBtn.Text = Config.AimbotEnabled and "AIM: ON" or "AIM: OFF"
		r.AimMobileBtn.BackgroundColor3 = Config.AimbotEnabled and Color3.fromRGB(46, 126, 78) or Color3.fromRGB(82, 48, 48)
	end
	if r and r.MobileBar and r.MobileBar.Parent then
		r.MobileBar.Visible = Config.ShowMobileButtons ~= false
	end
end


local function makeToggle(parent, text, desc, getVal, setVal, y)
	local row = mk("Frame", {
		Size = UDim2.new(1, -10, 0, desc and 42 or 32),
		Position = UDim2.new(0, 5, 0, y),
		BackgroundColor3 = Color3.fromRGB(22,16,18),
		BorderSizePixel = 0,
	}, parent)
	corner(row, 8)
	stroke(row, Color3.fromRGB(58, 36, 42), 1, 0.45)
	mk("TextLabel", {
		Size = UDim2.new(1, -78, 0, 18),
		Position = UDim2.new(0, 10, 0, desc and 4 or 7),
		Text = text,
		BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(236,228,230),
		Font = Enum.Font.GothamSemibold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	if desc then
		mk("TextLabel", {
			Size = UDim2.new(1, -78, 0, 14),
			Position = UDim2.new(0, 10, 0, 22),
			Text = desc,
			BackgroundTransparency = 1,
			TextColor3 = Color3.fromRGB(145,130,135),
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
	end
	local btn = mk("TextButton", {
		Size = UDim2.new(0, 46, 0, 22),
		Position = UDim2.new(1, -56, 0.5, -11),
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, row)
	corner(btn, 99)
	local knob = mk("Frame", {
		Size = UDim2.new(0, 16, 0, 16),
		Position = UDim2.new(0, 3, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(245,235,236),
		BorderSizePixel = 0,
	}, btn)
	corner(knob, 99)
	local function refresh()
		local on = not not getVal()
		btn.BackgroundColor3 = on and accent() or Color3.fromRGB(55, 40, 44)
		tween(knob, {Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}, 0.14)
	end
	btn.MouseButton1Click:Connect(function()
		setVal(not getVal()); refresh(); refreshStatus()
		if Config.UISounds then end
	end)
	refresh()
	return row, refresh
end

local function makeButton(parent, text, y, cb, kind)
	local btn = mk("TextButton", {Size = UDim2.new(1, -10, 0, 30), Position = UDim2.new(0, 5, 0, y), Text = text}, parent)
	styleButton(btn, kind)
	btn.MouseEnter:Connect(function() tween(btn, {BackgroundTransparency = 0.12}, 0.12) end)
	btn.MouseLeave:Connect(function() tween(btn, {BackgroundTransparency = 0}, 0.12) end)
	btn.MouseButton1Click:Connect(function() pcall(cb); refreshStatus() end)
	return btn
end

local function makeValueRow(parent, label, getValue, onMinus, onPlus, y)
	local row = mk("Frame", {Size = UDim2.new(1, -10, 0, 34), Position = UDim2.new(0, 5, 0, y), BackgroundColor3 = Color3.fromRGB(22,16,18), BorderSizePixel = 0}, parent)
	corner(row, 8); stroke(row, Color3.fromRGB(58, 36, 42), 1, 0.45)
	mk("TextLabel", {Size = UDim2.new(1, -140, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = label, BackgroundTransparency=1, Font=Enum.Font.GothamSemibold, TextSize=12, TextColor3=Color3.fromRGB(236,228,230), TextXAlignment=Enum.TextXAlignment.Left}, row)
	local minus = mk("TextButton", {Size = UDim2.new(0, 28, 0, 24), Position = UDim2.new(1, -126, 0.5, -12), Text = "-"}, row)
	styleButton(minus, "ghost")
	local value = mk("TextLabel", {Size = UDim2.new(0, 58, 0, 24), Position = UDim2.new(1, -94, 0.5, -12), Text = tostring(getValue()), BackgroundTransparency=0, BackgroundColor3=Color3.fromRGB(16,12,14), Font=Enum.Font.GothamBold, TextSize=12, TextColor3=accent(), TextXAlignment=Enum.TextXAlignment.Center}, row)
	corner(value, 6)
	local plus = mk("TextButton", {Size = UDim2.new(0, 28, 0, 24), Position = UDim2.new(1, -32, 0.5, -12), Text = "+"}, row)
	styleButton(plus, "ghost")
	local function sync() value.Text = tostring(getValue()) end
	minus.MouseButton1Click:Connect(function() pcall(onMinus); sync(); refreshStatus() end)
	plus.MouseButton1Click:Connect(function() pcall(onPlus); sync(); refreshStatus() end)
	sync()
	return row, value
end

local function makeSectionTitle(parent, text, y)
	mk("TextLabel", {Size=UDim2.new(1,-10,0,20), Position=UDim2.new(0,8,0,y), Text=string.upper(text), BackgroundTransparency=1, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=accent(), TextXAlignment=Enum.TextXAlignment.Left}, parent)
	mk("Frame", {Size=UDim2.new(1,-16,0,1), Position=UDim2.new(0,8,0,y+20), BackgroundColor3=accent(), BackgroundTransparency=0.75, BorderSizePixel=0}, parent)
	return y + 26
end

local function makeParagraph(parent, text, y, h)
	mk("TextLabel", {Size=UDim2.new(1,-16,0,h or 28), Position=UDim2.new(0,8,0,y), Text=text, BackgroundTransparency=1, Font=Enum.Font.Gotham, TextSize=11, TextColor3=Color3.fromRGB(170,150,156), TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, TextWrapped=true}, parent)
	return y + (h or 28) + 4
end

local function setPanelOpen(open)
	Config.Open = not not open
	local r = State.Refs
	if r and r.Main then
		r.Main.Visible = Config.Open
		if Config.Open then
			r.Main.BackgroundTransparency = 0
			if Config.UIAnimations ~= false and r.UIScale then
				local sc = r.UIScale.Scale
				r.UIScale.Scale = sc * 0.96
				tween(r.UIScale, {Scale = sc}, 0.16)
			end
		end
	end
	if Config.Open and Config.GuiBlur then setBlurEnabled(true) end
	if (not Config.Open) then setBlurEnabled(false) end
end

local function toggleAimEnabled()
	Config.AimbotEnabled = not Config.AimbotEnabled
	if not Config.AimbotEnabled then
		State.AimHeld = false; State.Target=nil; State.TargetPart=nil; State.AimWorldPos=nil
	end
	refreshStatus()
	local r = State.Refs
	if r and r.AimMobileBtn then
		r.AimMobileBtn.Text = Config.AimbotEnabled and "AIM: ON" or "AIM: OFF"
		r.AimMobileBtn.BackgroundColor3 = Config.AimbotEnabled and accent() or Color3.fromRGB(70, 24, 30)
	end
end

local applyStreamerMode
local updateHud
local disableFly
local enableFly
local updateCombatMovement
local updateCombatAutomation

local function doMouseClick()
	-- executor-safe best effort
	local vu = game:GetService("VirtualUser")
	local cam = workspace.CurrentCamera
	pcall(function()
		if type(mouse1click) == "function" then mouse1click() return end
		if type(mouse1press) == "function" then mouse1press() task.wait(0.01) if type(mouse1release)=="function" then mouse1release() end return end
	end)
	pcall(function() vu:Button1Down(Vector2.new(0,0), cam and cam.CFrame or CFrame.new()) end)
	task.wait(0.01)
	pcall(function() vu:Button1Up(Vector2.new(0,0), cam and cam.CFrame or CFrame.new()) end)
end

disableFly = function()
	local h = getHumanoidLocal()
	local hrp = getHRP()
	if hrp then
		for _,obj in ipairs(hrp:GetChildren()) do
			if obj:IsA("BodyVelocity") or obj:IsA("BodyGyro") then pcall(function() obj:Destroy() end) end
		end
	end
	if h then pcall(function() h.PlatformStand = false end) end
	State.FlyBV, State.FlyBG = nil, nil
end

enableFly = function()
	local hrp = getHRP(); local h = getHumanoidLocal(); local cam = workspace.CurrentCamera
	if not hrp or not h or not cam then return end
	if State.FlyBV and State.FlyBV.Parent then return end
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(1e6,1e6,1e6)
	bv.Velocity = Vector3.new(0,0,0)
	bv.P = 10000
	bv.Parent = hrp
	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(1e6,1e6,1e6)
	bg.P = 10000
	bg.CFrame = cam.CFrame
	bg.Parent = hrp
	State.FlyBV, State.FlyBG = bv, bg
	h.PlatformStand = true
end

updateCombatMovement = function()
	local h = getHumanoidLocal()
	local hrp = getHRP()
	if h then
		if not State.OriginalWalkSpeed then State.OriginalWalkSpeed = h.WalkSpeed end
		if not State.OriginalJumpPower then State.OriginalJumpPower = h.JumpPower end
		if Config.Sprint then
			local moving = (UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.D))
			if moving then h.WalkSpeed = tonumber(Config.SprintSpeed) or 24
			else h.WalkSpeed = State.OriginalWalkSpeed or 16 end
		elseif State.OriginalWalkSpeed and not Config.Fly then
			if math.abs((h.WalkSpeed or 16) - (tonumber(Config.SprintSpeed) or 24)) < 0.01 then
				h.WalkSpeed = State.OriginalWalkSpeed
			end
		end
		if Config.NoSlow then
			local moving = (UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.A) or UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.D))
			if moving and h.WalkSpeed < 16 then h.WalkSpeed = 16 end
		end
		if Config.StepEnabled then
			pcall(function() h.UseJumpPower = true; h.HipHeight = math.clamp(tonumber(Config.StepHeight) or 2, 0, 10) end)
		else
			pcall(function() if h.HipHeight and h.HipHeight > 0 then h.HipHeight = 0 end end)
		end
	end

	if Config.Fly then
		if not (State.FlyBV and State.FlyBV.Parent and State.FlyBG and State.FlyBG.Parent) then enableFly() end
		local bv, bg = State.FlyBV, State.FlyBG
		local cam = workspace.CurrentCamera
		if bv and bg and hrp and cam then
			local dir = Vector3.new(0,0,0)
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
			if dir.Magnitude > 0 then dir = dir.Unit end
			bv.Velocity = dir * (tonumber(Config.FlySpeed) or 60)
			bg.CFrame = cam.CFrame
			if h then h.PlatformStand = true end
		end
	elseif State.FlyBV or State.FlyBG then
		disableFly()
	end

	if Config.TargetStrafe and hrp and State.TargetPart and State.TargetPart.Parent then
		local tpos = State.TargetPart.Position
		State.StrafeAngle = (State.StrafeAngle or 0) + math.rad((tonumber(Config.TargetStrafeSpeed) or 8) * 2)
		local r = tonumber(Config.TargetStrafeRadius) or 8
		local offset = Vector3.new(math.cos(State.StrafeAngle)*r, 0, math.sin(State.StrafeAngle)*r)
		local goal = tpos + offset
		local look = CFrame.lookAt(Vector3.new(hrp.Position.X, hrp.Position.Y, hrp.Position.Z), Vector3.new(tpos.X, hrp.Position.Y, tpos.Z))
		pcall(function() hrp.CFrame = CFrame.new(goal.X, hrp.Position.Y, goal.Z) * (look - look.Position) end)
	end

	if Config.AutoBlock and (State.Mouse1Held or State.TouchShootHeld) then
		pcall(function() if type(keypress)=="function" then keypress(0x46) end end)
	end
end

updateCombatAutomation = function()
	-- Triggerbot: fire when crosshair near target
	if Config.Triggerbot and State.TargetPart and State.TargetPart.Parent then
		local t = now()
		if (t - (State.LastTrigger or 0)) >= (tonumber(Config.TriggerbotDelay) or 0.06) then
			local v2, on = worldToViewport(State.TargetPart.Position)
			if on then
				local center = getViewportCenter()
				local d = (Vector2.new(v2.X,v2.Y)-center).Magnitude
				if d <= math.min(40, (tonumber(Config.FovRadius) or 140) * 0.25) then
					State.LastTrigger = t
					task.spawn(doMouseClick)
				end
			end
		end
	end

	-- AutoClicker
	if Config.AutoClicker and (State.Mouse1Held or State.TouchShootHeld) then
		local cps = math.clamp(tonumber(Config.AutoClickerCPS) or tonumber(Config.CPSLimit) or 10, 1, 30)
		if Config.CPSLimiter == false then cps = math.clamp(tonumber(Config.AutoClickerCPS) or 10, 1, 30) end
		local interval = 1 / math.max(1, cps)
		local t = now()
		if (t - (State.LastAutoClick or 0)) >= interval then
			State.LastAutoClick = t
			task.spawn(doMouseClick)
		end
	end

	-- Combo counter
	if Config.ComboCounter and State.Target and State.Target.Parent then
		local hum = State.Target:FindFirstChildOfClass("Humanoid")
		if hum then
			local hp = hum.Health
			if State.LastTargetHealth == nil or State.LastTargetName ~= State.Target.Name then
				State.LastTargetHealth = hp
				State.LastTargetName = State.Target.Name
			elseif hp < (State.LastTargetHealth - 0.5) then
				State.ComboCount = (State.ComboCount or 0) + 1
				State.LastTargetHealth = hp
				State.LastComboTime = now()
			elseif now() - (State.LastComboTime or 0) > 2.5 then
				State.ComboCount = 0
				State.LastTargetHealth = hp
			end
		end
	else
		if now() - (State.LastComboTime or 0) > 2.5 then State.ComboCount = 0 end
	end

	-- Hitbox visualizer (highlight target)
	if Config.HitboxVisualizer and State.Target and State.Target.Parent then
		local hl = State.Target:FindFirstChild("_KyrozHitbox")
		if not hl then
			hl = Instance.new("Highlight")
			hl.Name = "_KyrozHitbox"
			hl.FillTransparency = 0.8
			hl.OutlineTransparency = 0.2
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = State.Target
		end
		hl.Adornee = State.Target
		hl.FillColor = accent()
		hl.OutlineColor = Color3.fromRGB(255,255,255)
		hl.Enabled = true
	else
		if State.Target and State.Target.Parent then
			local hl = State.Target:FindFirstChild("_KyrozHitbox")
			if hl then hl.Enabled = false end
		end
	end
end

updateHud = function()
	local r = State.Refs
	local lpChar = getCharacter(LocalPlayer)
	local hum = lpChar and lpChar:FindFirstChildOfClass("Humanoid")
	local hrp = lpChar and lpChar:FindFirstChild("HumanoidRootPart")
	local dist = 0
	if hrp and State.TargetPart and State.TargetPart.Parent then
		dist = (State.TargetPart.Position - hrp.Position).Magnitude
	end
	local speed = 0
	if hrp then speed = Vector3.new(hrp.Velocity.X,0,hrp.Velocity.Z).Magnitude end

	local playerText = ""
	if Config.PlayerInfo or Config.StatusIndicators then playerText = playerText .. "Local: " .. tostring(LocalPlayer and LocalPlayer.Name or "?") .. "\n" end
	if Config.HealthDisplay and hum then playerText = playerText .. string.format("HP: %d/%d\n", math.floor(hum.Health+0.5), math.floor((hum.MaxHealth>0 and hum.MaxHealth or 100)+0.5)) end
	if Config.SpeedDisplay or Config.MovementHUD then playerText = playerText .. string.format("Speed: %.1f\n", speed) end
	if Config.EquipmentDisplay then playerText = playerText .. "Equip: " .. tostring(getEquippedToolName(LocalPlayer) or "-") .. "\n" end
	if Config.StatusIndicators then
		playerText = playerText .. "Aim: " .. (Config.AimbotEnabled and "ON" or "OFF") .. "  Silent: " .. (Config.SilentAim and "ON" or "OFF") .. "\n"
		playerText = playerText .. "Fly: " .. (Config.Fly and "ON" or "OFF") .. "  Opt: " .. tostring(Config.OptimizerMode) .. "\n"
	end
	if Config.TargetInfo then playerText = playerText .. "Target: " .. tostring((State.Target and State.Target.Name) or "-") .. "\n" end
	if Config.DistanceDisplay then playerText = playerText .. string.format("TargetDist: %.1f\n", dist) end
	if Config.ReachDisplay then playerText = playerText .. "Reach: " .. tostring(Config.ReachDistance) .. " studs\n" end
	if Config.ComboCounter then playerText = playerText .. "Combo: " .. tostring(State.ComboCount or 0) .. "\n" end
	if Config.CriticalsDisplay then local c=State.ComboCount or 0; playerText = playerText .. "Critical: " .. ((c>0 and c%3==0) and "READY" or "N/A") .. "\n" end
	if playerText == "" then playerText = "HUD apagado." end
	if r.PlayerInfoLabel then r.PlayerInfoLabel.Text = playerText end

	local worldText = ""
	if Config.LocationHUD and hrp then local ppos=hrp.Position; worldText = worldText .. string.format("Pos: %.0f, %.0f, %.0f\n", ppos.X, ppos.Y, ppos.Z) end
	if Config.WorldInfo then worldText = worldText .. "Players: " .. tostring(#Players:GetPlayers()) .. "\nPlace: " .. tostring(game.PlaceId) .. "\n" end
	if Config.EntityIndicators then worldText = worldText .. "Entities: " .. tostring(math.max(0,#Players:GetPlayers()-1)) .. " players\n" end
	if Config.DroppedItems then worldText = worldText .. "DroppedItems: scan best-effort\n" end
	if worldText == "" then worldText = "World HUD apagado." end
	if r.WorldInfoLabel then r.WorldInfoLabel.Text = worldText end

	if r.ConfigInfoLabel then
		r.ConfigInfoLabel.Text = "Aimbot="..tostring(Config.AimbotEnabled).." Silent="..tostring(Config.SilentAim).." Trigger="..tostring(Config.Triggerbot)
			.. "\nFOV="..tostring(Config.FovRadius).." Smooth="..string.format("%.2f", tonumber(Config.Smoothness) or 0).." Pred="..string.format("%.2f", tonumber(Config.Prediction) or 0)
			.. "\nOptimizer="..tostring(Config.OptimizerMode).." Theme="..tostring(Config.UITheme)
			.. "\nGUI="..string.format("%.2f", tonumber(Config.GuiScale) or 1).." Blur="..tostring(Config.GuiBlur)
	end
	if r.OptimizerModeLabel then r.OptimizerModeLabel.Text = "Modo actual: "..tostring(Config.OptimizerMode) end
	if r.Status then r.Status.Text = statusText() end
end

local function buildGui()
	destroyGui()
	local parent = resolveGuiParent()
	if not parent then return false end

	local ok, err = pcall(function()
		local isMobile = isMobileDevice()
		local baseW, baseH = 760, 500
		local sg = mk("ScreenGui", {Name = Config.GuiName, ResetOnSpawn=false, IgnoreGuiInset=true, ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, parent)
		local scaleVal = (tonumber(Config.GuiScale) or 1)
		if isMobile then scaleVal = math.min(scaleVal, 0.78) end
		local scale = mk("UIScale", {Scale = scaleVal}, sg)
		State.Refs.UIScale = scale
		State.Refs.ScreenGui = sg

		local bg0,bg1,bg2 = themeBg()
		local main = mk("Frame", {
			Name="Main", Size=UDim2.new(0,baseW,0,baseH), Position=UDim2.new(0.5,-baseW/2,0.5,-baseH/2),
			BackgroundColor3=bg0, BorderSizePixel=0, Visible=Config.Open, Active=true, ClipsDescendants=true,
		}, sg)
		corner(main, 14); stroke(main, accent(), 1, 0.25)
		mk("UIGradient", {Color=ColorSequence.new({ColorSequenceKeypoint.new(0,bg1), ColorSequenceKeypoint.new(1,bg0)}), Rotation=135}, main)

		local glow = mk("Frame", {Size=UDim2.new(1,-40,0,1), Position=UDim2.new(0,20,0,58), BackgroundColor3=accent(), BackgroundTransparency=0.35, BorderSizePixel=0}, main)
		mk("UIGradient", {Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.2,0), NumberSequenceKeypoint.new(0.8,0), NumberSequenceKeypoint.new(1,1)})}, glow)

		local top = mk("Frame", {Size=UDim2.new(1,0,0,58), BackgroundColor3=Color3.fromRGB(14,11,13), BackgroundTransparency=0.15, BorderSizePixel=0}, main)
		mk("Frame", {Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,-1), BackgroundColor3=Color3.fromRGB(60,30,38), BorderSizePixel=0}, top)
		local logoDot = mk("Frame", {Size=UDim2.new(0,10,0,10), Position=UDim2.new(0,18,0,18), BackgroundColor3=accent(), BorderSizePixel=0}, top); corner(logoDot,99)
		mk("Frame", {Size=UDim2.new(0,4,0,4), Position=UDim2.new(0,21,0,21), BackgroundColor3=Color3.fromRGB(255,220,225), BorderSizePixel=0}, top); corner(select(1, mk("Frame",{Size=UDim2.new(0,4,0,4),Position=UDim2.new(0,21,0,21),BackgroundColor3=Color3.fromRGB(255,220,225),BorderSizePixel=0}, top)),99))
		mk("TextLabel", {Size=UDim2.new(0,260,0,22), Position=UDim2.new(0,36,0,10), BackgroundTransparency=1, Text="KYROZ HUB", Font=Enum.Font.GothamBold, TextSize=18, TextColor3=Color3.fromRGB(245,236,238), TextXAlignment=Enum.TextXAlignment.Left}, top)
		mk("TextLabel", {Size=UDim2.new(0,360,0,14), Position=UDim2.new(0,36,0,32), BackgroundTransparency=1, Text="PvP Interface  ?  Xeno / Delta / Mobile / PC", Font=Enum.Font.Gotham, TextSize=10, TextColor3=Color3.fromRGB(150,120,128), TextXAlignment=Enum.TextXAlignment.Left}, top)

		local statusPill = mk("Frame", {Size=UDim2.new(0,220,0,24), Position=UDim2.new(0.5,-110,0,17), BackgroundColor3=Color3.fromRGB(24,16,18), BorderSizePixel=0}, top)
		corner(statusPill, 99); stroke(statusPill, Color3.fromRGB(70,35,42), 1, 0.35)
		local statusDot = mk("Frame", {Size=UDim2.new(0,7,0,7), Position=UDim2.new(0,10,0.5,-3), BackgroundColor3=accent(), BorderSizePixel=0}, statusPill); corner(statusDot,99)
		local status = mk("TextLabel", {Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,22,0,0), BackgroundTransparency=1, Text=statusText(), Font=Enum.Font.GothamSemibold, TextSize=10, TextColor3=Color3.fromRGB(210,185,190), TextXAlignment=Enum.TextXAlignment.Left, TextTruncate=Enum.TextTruncate.AtEnd}, statusPill)

		local mini = mk("TextButton", {Size=UDim2.new(0,34,0,28), Position=UDim2.new(1,-82,0,15), Text="?", BackgroundColor3=Color3.fromRGB(30,24,26), TextColor3=Color3.fromRGB(220,210,212), Font=Enum.Font.GothamBold, TextSize=14, BorderSizePixel=0, AutoButtonColor=false}, top)
		corner(mini,8); stroke(mini, Color3.fromRGB(70,45,52),1,0.4)
		local close = mk("TextButton", {Size=UDim2.new(0,34,0,28), Position=UDim2.new(1,-42,0,15), Text="X", BackgroundColor3=Color3.fromRGB(70,20,28), TextColor3=Color3.fromRGB(255,210,215), Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false}, top)
		corner(close,8); stroke(close, Color3.fromRGB(140,50,60),1,0.35)
		mini.MouseEnter:Connect(function() tween(mini,{BackgroundColor3=Color3.fromRGB(45,34,38)},0.1) end)
		mini.MouseLeave:Connect(function() tween(mini,{BackgroundColor3=Color3.fromRGB(30,24,26)},0.1) end)
		close.MouseEnter:Connect(function() tween(close,{BackgroundColor3=Color3.fromRGB(110,30,42)},0.1) end)
		close.MouseLeave:Connect(function() tween(close,{BackgroundColor3=Color3.fromRGB(70,20,28)},0.1) end)

		-- sidebar
		local side = mk("Frame", {Size=UDim2.new(0, 156, 1, -74), Position=UDim2.new(0, 10, 0, 66), BackgroundColor3=Color3.fromRGB(14,11,13), BackgroundTransparency=0.2, BorderSizePixel=0}, main)
		corner(side, 10); stroke(side, Color3.fromRGB(55,32,38),1,0.45)
		local sideList = mk("Frame", {Size=UDim2.new(1,-12,1,-70), Position=UDim2.new(0,6,0,8), BackgroundTransparency=1}, side)
		local profile = mk("Frame", {Size=UDim2.new(1,-12,0,48), Position=UDim2.new(0,6,1,-56), BackgroundColor3=Color3.fromRGB(24,16,20), BorderSizePixel=0}, side)
		corner(profile,8); stroke(profile, Color3.fromRGB(60,35,42),1,0.5)
		mk("TextLabel", {Size=UDim2.new(1,-12,0,14), Position=UDim2.new(0,8,0,7), BackgroundTransparency=1, Text="KYROZ PvP", Font=Enum.Font.GothamBold, TextSize=11, TextColor3=Color3.fromRGB(240,225,228), TextXAlignment=Enum.TextXAlignment.Left}, profile)
		local subStatus = mk("TextLabel", {Size=UDim2.new(1,-12,0,14), Position=UDim2.new(0,8,0,24), BackgroundTransparency=1, Text="Ready", Font=Enum.Font.Gotham, TextSize=10, TextColor3=Color3.fromRGB(150,120,128), TextXAlignment=Enum.TextXAlignment.Left}, profile)

		local content = mk("Frame", {Size=UDim2.new(1,-186,1,-74), Position=UDim2.new(0,176,0,66), BackgroundTransparency=1}, main)

		local pages = {}
		local tabButtons = {}
		local tabDefs = {
			{id="aim", icon="?", label="Aim Assist"},
			{id="combat", icon="?", label="Combat"},
			{id="visuals", icon="?", label="Visuals"},
			{id="movement", icon="?", label="Movement"},
			{id="player", icon="?", label="Player"},
			{id="world", icon="?", label="World"},
			{id="optimizer", icon="?", label="Optimizer"},
			{id="settings", icon="?", label="Settings"},
			{id="configs", icon="?", label="Configs"},
		}

		local function makePage()
			local page = mk("Frame", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false}, content)
			local left = mk("ScrollingFrame", {Size=UDim2.new(0.5,-6,1,0), Position=UDim2.new(0,0,0,0), BackgroundColor3=Color3.fromRGB(16,12,14), BorderSizePixel=0, ScrollBarThickness=4, ScrollBarImageColor3=accent(), CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y}, page)
			corner(left,10); stroke(left, Color3.fromRGB(55,32,38),1,0.45)
			mk("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)}, left)
			local right = mk("ScrollingFrame", {Size=UDim2.new(0.5,-6,1,0), Position=UDim2.new(0.5,6,0,0), BackgroundColor3=Color3.fromRGB(16,12,14), BorderSizePixel=0, ScrollBarThickness=4, ScrollBarImageColor3=accent(), CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y}, page)
			corner(right,10); stroke(right, Color3.fromRGB(55,32,38),1,0.45)
			mk("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)}, right)
			return page, left, right
		end

		for i,def in ipairs(tabDefs) do
			local page,l,r = makePage()
			pages[def.id] = {page=page,left=l,right=r}
			local b = mk("TextButton", {Size=UDim2.new(1,0,0,34), Position=UDim2.new(0,0,0,(i-1)*38), BackgroundColor3=Color3.fromRGB(24,16,20), BackgroundTransparency=0.35, BorderSizePixel=0, AutoButtonColor=false, Text="", ZIndex=3}, sideList)
			corner(b,8)
			local ic = mk("TextLabel", {Size=UDim2.new(0,24,1,0), Position=UDim2.new(0,8,0,0), BackgroundTransparency=1, Text=def.icon, Font=Enum.Font.GothamBold, TextSize=13, TextColor3=Color3.fromRGB(180,150,156), ZIndex=4}, b)
			local tx = mk("TextLabel", {Size=UDim2.new(1,-40,1,0), Position=UDim2.new(0,34,0,0), BackgroundTransparency=1, Text=def.label, Font=Enum.Font.GothamSemibold, TextSize=12, TextColor3=Color3.fromRGB(205,190,194), TextXAlignment=Enum.TextXAlignment.Left, ZIndex=4}, b)
			local bar = mk("Frame", {Size=UDim2.new(0,3,0,16), Position=UDim2.new(0,0,0.5,-8), BackgroundColor3=accent(), BorderSizePixel=0, Visible=false, ZIndex=4}, b)
			corner(bar,99)
			tabButtons[def.id] = {btn=b, ic=ic, tx=tx, bar=bar}
		end

		local activeTab = "aim"
		local function selectTab(id)
			activeTab = id
			for k,v in pairs(pages) do
				local on = (k==id)
				v.page.Visible = on
				if on and Config.UIAnimations ~= false then
					v.page.Position = UDim2.new(0,8,0,0)
					v.page.BackgroundTransparency = 1
					tween(v.page, {Position=UDim2.new(0,0,0,0)}, 0.14)
				end
			end
			for k,v in pairs(tabButtons) do
				local on = (k==id)
				v.btn.BackgroundColor3 = on and Color3.fromRGB(58,20,30) or Color3.fromRGB(24,16,20)
				v.btn.BackgroundTransparency = on and 0 or 0.35
				v.ic.TextColor3 = on and accent() or Color3.fromRGB(180,150,156)
				v.tx.TextColor3 = on and Color3.fromRGB(255,235,238) or Color3.fromRGB(205,190,194)
				v.bar.Visible = on
			end
			subStatus.Text = (id:gsub("^%l", string.upper)) .. " ready"
		end
		for id,v in pairs(tabButtons) do
			v.btn.MouseEnter:Connect(function() if activeTab~=id then tween(v.btn,{BackgroundTransparency=0.1},0.1) end end)
			v.btn.MouseLeave:Connect(function() if activeTab~=id then tween(v.btn,{BackgroundTransparency=0.35},0.1) end end)
			v.btn.MouseButton1Click:Connect(function() selectTab(id) end)
		end

		-- ==================== AIM ASSIST ====================
		do
			local L,R = pages.aim.left, pages.aim.right
			local y=0
			y = makeSectionTitle(L, "Aim Assist", y)
			y = makeParagraph(L, "Asistencia de punteria para PvP. PC, mobile, Xeno y Delta.", y, 24)
			makeToggle(L, "Aim Assist", "Activa asistencia de punteria (camlock).", function() return Config.AimbotEnabled end, function(v) Config.AimbotEnabled=v; if not v then State.Target=nil; State.TargetPart=nil end; refreshStatus() end, y); y=y+48
			makeToggle(L, "Aimbot", "Lock fuerte al target dentro del FOV.", function() return Config.AimbotEnabled end, function(v) Config.AimbotEnabled=v; refreshStatus() end, y); y=y+48
			makeToggle(L, "Silent Aim", "Redirige disparos/raycast al target (hook).", function() return Config.SilentAim end, function(v) Config.SilentAim=v; Config.SilentAimEnabled=v; refreshStatus() end, y); y=y+48
			makeToggle(L, "Triggerbot", "Click automatico cuando el crosshair esta en target.", function() return Config.Triggerbot end, function(v) Config.Triggerbot=v; refreshStatus() end, y); y=y+48
			makeToggle(L, "Team Check", "Ignora companeros de equipo.", function() return Config.TeamCheck end, function(v) Config.TeamCheck=v end, y); y=y+48
			makeToggle(L, "Wall Check", "Solo apunta a enemigos visibles.", function() return Config.VisibilityCheck end, function(v) Config.VisibilityCheck=v end, y); y=y+48
			makeToggle(L, "Show FOV", "Muestra el circulo FOV.", function() return Config.ShowFov end, function(v) Config.ShowFov=v end, y); y=y+48
			makeToggle(L, "FOV Circle", "Activa limite por FOV.", function() return Config.FovEnabled end, function(v) Config.FovEnabled=v end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Aim Assist Configuration", y)
			y = makeParagraph(R, "Ajustes en vivo. Todo funcional.", y, 22)
			makeSlider(R, "FOV", 30, 240, function() return Config.FovRadius end, function(v) Config.FovRadius=math.floor(v+0.5); Config.AimFov=Config.FovRadius end, y, "deg"); y=y+54
			makeSlider(R, "Smoothness", 0, 100, function() return math.floor((1 - math.clamp(tonumber(Config.Smoothness) or 0.18,0.01,1)) * 100 + 0.5) end, function(v)
				local pct = math.clamp(v,0,100); Config.AimSmoothness=pct
				Config.Smoothness = math.clamp(1 - (pct/100), 0.01, 1)
			end, y, "pct"); y=y+54
			makeDropdown(R, "Target Part", {"Head","Torso","Closest"}, function()
				if Config.AimPart == "Body" then return "Torso" end
				if Config.AimPart == "Nearest" then return "Closest" end
				return "Head"
			end, function(v)
				if v=="Torso" then Config.AimPart="Body" elseif v=="Closest" then Config.AimPart="Nearest" else Config.AimPart="Head" end
			end, y); y=y+42
			makeDropdown(R, "Target Priority", {"Crosshair","Distance","Health"}, function() return Config.TargetPriority or "Crosshair" end, function(v) Config.TargetPriority=v end, y); y=y+42
			makeSlider(R, "Prediction", 0, 0.30, function() return tonumber(Config.Prediction) or 0.125 end, function(v) Config.Prediction=math.clamp(tonumber(v) or 0,0,0.5); Config.UsePrediction = Config.Prediction > 0 end, y, "float2"); y=y+54
			makeToggle(R, "Prediction", "Compensa movimiento del objetivo.", function() return Config.UsePrediction end, function(v) Config.UsePrediction=v end, y); y=y+48
			makeToggle(R, "Sticky Aim", "Mantiene el target actual.", function() return Config.StickyAim end, function(v) Config.StickyAim=v end, y); y=y+48
		end

		-- ==================== COMBAT ====================
		do
			local L,R = pages.combat.left, pages.combat.right
			local y=0
			y = makeSectionTitle(L, "Combat", y)
			y = makeParagraph(L, "Modulos de combate funcionales y visuales.", y, 22)
			makeToggle(L, "AutoClicker", "Clicks automaticos mientras mantienes ataque.", function() return Config.AutoClicker end, function(v) Config.AutoClicker=v end, y); y=y+48
			makeToggle(L, "CPS Limiter", "Limita clicks por segundo.", function() return Config.CPSLimiter end, function(v) Config.CPSLimiter=v end, y); y=y+48
			makeSlider(L, "CPS Limit", 1, 30, function() return Config.CPSLimit end, function(v) Config.CPSLimit=math.floor(v+0.5); Config.AutoClickerCPS=Config.CPSLimit end, y, "int"); y=y+54
			makeToggle(L, "Hitbox Visualizer", "Resalta el target actual.", function() return Config.HitboxVisualizer end, function(v) Config.HitboxVisualizer=v end, y); y=y+48
			makeToggle(L, "Reach Display", "Muestra alcance en HUD.", function() return Config.ReachDisplay end, function(v) Config.ReachDisplay=v; updateHud() end, y); y=y+48
			makeSlider(L, "Reach Distance", 1, 30, function() return Config.ReachDistance end, function(v) Config.ReachDistance=math.floor(v+0.5); updateHud() end, y, "int"); y=y+54
			makeToggle(L, "AutoBlock", "Mantiene bloqueo (best effort).", function() return Config.AutoBlock end, function(v) Config.AutoBlock=v end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Combat Extras", y)
			makeToggle(R, "Criticals Display", "Indicador critico en HUD.", function() return Config.CriticalsDisplay end, function(v) Config.CriticalsDisplay=v; updateHud() end, y); y=y+48
			makeToggle(R, "Target Strafe", "Orbita alrededor del target.", function() return Config.TargetStrafe end, function(v) Config.TargetStrafe=v end, y); y=y+48
			makeSlider(R, "Strafe Speed", 1, 20, function() return Config.TargetStrafeSpeed end, function(v) Config.TargetStrafeSpeed=math.floor(v+0.5) end, y, "int"); y=y+54
			makeSlider(R, "Strafe Radius", 2, 20, function() return Config.TargetStrafeRadius end, function(v) Config.TargetStrafeRadius=math.floor(v+0.5) end, y, "int"); y=y+54
			makeToggle(R, "Combo Counter", "Contador de combo en HUD.", function() return Config.ComboCounter end, function(v) Config.ComboCounter=v; updateHud() end, y); y=y+48
			makeToggle(R, "Anti-Recoil", "Compensa recoil vertical.", function() return Config.AntiRecoilEnabled end, function(v) Config.AntiRecoilEnabled=v end, y); y=y+48
		end

		-- ==================== VISUALS ====================
		do
			local L,R = pages.visuals.left, pages.visuals.right
			local y=0
			y = makeSectionTitle(L, "Visuals", y)
			makeToggle(L, "Player ESP", "Activa ESP de jugadores.", function() return Config.EspEnabled end, function(v) Config.EspEnabled=v end, y); y=y+48
			makeToggle(L, "Box ESP", "Caja 2D por jugador.", function() return Config.EspBox end, function(v) Config.EspBox=v end, y); y=y+48
			makeToggle(L, "Skeleton ESP", "Esqueleto (R15 best-effort).", function() return Config.EspSkeleton end, function(v) Config.EspSkeleton=v end, y); y=y+48
			makeToggle(L, "Health ESP", "Barra y texto de vida.", function() return Config.EspHealthBar end, function(v) Config.EspHealthBar=v; Config.EspHealthText=v end, y); y=y+48
			makeToggle(L, "Name ESP", "Nombre del jugador.", function() return Config.EspName end, function(v) Config.EspName=v end, y); y=y+48
			makeToggle(L, "Distance ESP", "Distancia en studs.", function() return Config.EspDistance end, function(v) Config.EspDistance=v; Config.ShowDistance=v end, y); y=y+48
			makeToggle(L, "Tracers", "Lineas hacia jugadores.", function() return Config.EspTracer end, function(v) Config.EspTracer=v end, y); y=y+48
			makeToggle(L, "Chams", "Highlight/chams en personaje.", function() return Config.EspHighlight end, function(v) Config.EspHighlight=v end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Visual Settings", y)
			makeToggle(R, "Item ESP / Equipped", "Muestra item equipado/inventario.", function() return Config.EspEquipped end, function(v) Config.EspEquipped=v; Config.ShowEquipped=v; Config.EspInventory=v; Config.ShowInventory=v end, y); y=y+48
			makeToggle(R, "FOV Circle", "Muestra FOV del aim.", function() return Config.ShowFov end, function(v) Config.ShowFov=v end, y); y=y+48
			makeToggle(R, "Rainbow ESP", "Color arcoiris.", function() return Config.EspRainbow end, function(v) Config.EspRainbow=v end, y); y=y+48
			makeSlider(R, "ESP Distance", 100, 5000, function() return Config.EspMaxDistance end, function(v) Config.EspMaxDistance=math.floor(v+0.5) end, y, "int"); y=y+54
			makeSlider(R, "Text Size", 9, 20, function() return Config.EspTextSize end, function(v) Config.EspTextSize=math.floor(v+0.5) end, y, "int"); y=y+54
			makeDropdown(R, "Box Style", {"Corner","Full"}, function() return Config.EspBoxStyle end, function(v) Config.EspBoxStyle=v end, y); y=y+42
		end

		-- ==================== MOVEMENT ====================
		do
			local L,R = pages.movement.left, pages.movement.right
			local y=0
			y = makeSectionTitle(L, "Movement", y)
			makeToggle(L, "Sprint", "Aumenta velocidad al moverte.", function() return Config.Sprint end, function(v) Config.Sprint=v; if not v then local h=getHumanoidLocal(); if h and State.OriginalWalkSpeed then h.WalkSpeed=State.OriginalWalkSpeed end end end, y); y=y+48
			makeSlider(L, "Sprint Speed", 16, 80, function() return Config.SprintSpeed end, function(v) Config.SprintSpeed=math.floor(v+0.5) end, y, "int"); y=y+54
			makeToggle(L, "Speed Display", "Muestra velocidad en HUD.", function() return Config.SpeedDisplay end, function(v) Config.SpeedDisplay=v; updateHud() end, y); y=y+48
			makeToggle(L, "Strafe", "A/D strafe assist manual.", function() return Config.StrafeEnabled end, function(v) Config.StrafeEnabled=v end, y); y=y+48
			makeToggle(L, "No Slow", "Reduce slowdown (best effort).", function() return Config.NoSlow end, function(v) Config.NoSlow=v end, y); y=y+48
			makeToggle(L, "Step", "StepHeight alto para subir bordes.", function() return Config.StepEnabled end, function(v) Config.StepEnabled=v end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Movement Extras", y)
			makeSlider(R, "Step Height", 0, 10, function() return Config.StepHeight end, function(v) Config.StepHeight=math.floor(v+0.5) end, y, "int"); y=y+54
			makeToggle(R, "Fly", "Vuelo WASD + Space/CTRL.", function() return Config.Fly end, function(v) Config.Fly=v; if not v then disableFly() end end, y); y=y+48
			makeSlider(R, "Fly Speed", 10, 200, function() return Config.FlySpeed end, function(v) Config.FlySpeed=math.floor(v+0.5) end, y, "int"); y=y+54
			makeToggle(R, "Movement HUD", "Muestra HUD de movimiento.", function() return Config.MovementHUD end, function(v) Config.MovementHUD=v; updateHud() end, y); y=y+48
			makeToggle(R, "Target Strafe", "Orbitar target (desde Combat).", function() return Config.TargetStrafe end, function(v) Config.TargetStrafe=v end, y); y=y+48
		end

		-- ==================== PLAYER ====================
		do
			local L,R = pages.player.left, pages.player.right
			local y=0
			y = makeSectionTitle(L, "Player", y)
			makeToggle(L, "Player Information", "Info del jugador local.", function() return Config.PlayerInfo end, function(v) Config.PlayerInfo=v; updateHud() end, y); y=y+48
			makeToggle(L, "Target Information", "Info del target.", function() return Config.TargetInfo end, function(v) Config.TargetInfo=v; updateHud() end, y); y=y+48
			makeToggle(L, "Health Display", "Muestra vida.", function() return Config.HealthDisplay end, function(v) Config.HealthDisplay=v; updateHud() end, y); y=y+48
			makeToggle(L, "Distance Display", "Distancia al target.", function() return Config.DistanceDisplay end, function(v) Config.DistanceDisplay=v; updateHud() end, y); y=y+48
			makeToggle(L, "Equipment Display", "Muestra equipamiento.", function() return Config.EquipmentDisplay end, function(v) Config.EquipmentDisplay=v; updateHud() end, y); y=y+48
			makeToggle(L, "Status Indicators", "Indicadores de estado.", function() return Config.StatusIndicators end, function(v) Config.StatusIndicators=v; updateHud() end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Local Status", y)
			y = makeParagraph(R, "HUD compacto PvP. Actualiza en tiempo real.", y, 22)
			local info = mk("TextLabel", {Size=UDim2.new(1,-16,0,230), Position=UDim2.new(0,8,0,y), BackgroundColor3=Color3.fromRGB(20,14,16), BorderSizePixel=0, Text="", Font=Enum.Font.Code, TextSize=12, TextColor3=Color3.fromRGB(220,200,205), TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, TextWrapped=true}, R)
			corner(info,8); stroke(info, Color3.fromRGB(60,35,42),1,0.5)
			mk("UIPadding",{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)}, info)
			State.Refs.PlayerInfoLabel = info
		end

		-- ==================== WORLD ====================
		do
			local L,R = pages.world.left, pages.world.right
			local y=0
			y = makeSectionTitle(L, "World", y)
			makeToggle(L, "Fullbright Display", "Ilumina el mapa.", function() return Config.Fullbright end, function(v) Config.Fullbright=v; applyFullbright(v) end, y); y=y+48
			makeToggle(L, "Entity Indicators", "Indicadores de entidades/jugadores.", function() return Config.EntityIndicators end, function(v) Config.EntityIndicators=v; updateHud() end, y); y=y+48
			makeToggle(L, "Dropped Items", "Resalta items dropeados (best effort).", function() return Config.DroppedItems end, function(v) Config.DroppedItems=v; updateHud() end, y); y=y+48
			makeToggle(L, "Location HUD", "Muestra coordenadas.", function() return Config.LocationHUD end, function(v) Config.LocationHUD=v; updateHud() end, y); y=y+48
			makeToggle(L, "World Information", "Informacion del mundo/servidor.", function() return Config.WorldInfo end, function(v) Config.WorldInfo=v; updateHud() end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "World Status", y)
			local w = mk("TextLabel", {Size=UDim2.new(1,-16,0,220), Position=UDim2.new(0,8,0,y), BackgroundColor3=Color3.fromRGB(20,14,16), BorderSizePixel=0, Text="", Font=Enum.Font.Code, TextSize=12, TextColor3=Color3.fromRGB(220,200,205), TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, TextWrapped=true}, R)
			corner(w,8); stroke(w, Color3.fromRGB(60,35,42),1,0.5)
			mk("UIPadding",{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)}, w)
			State.Refs.WorldInfoLabel = w
		end

		-- ==================== OPTIMIZER ====================
		do
			local L,R = pages.optimizer.left, pages.optimizer.right
			local y=0
			y = makeSectionTitle(L, "Optimizer", y)
			y = makeParagraph(L, "3 modos reales para FPS. Cambios reversibles.", y, 24)
			local modeLabel = mk("TextLabel", {Size=UDim2.new(1,-16,0,28), Position=UDim2.new(0,8,0,y), BackgroundColor3=Color3.fromRGB(28,18,22), Text="Modo actual: "..tostring(Config.OptimizerMode), Font=Enum.Font.GothamBold, TextSize=12, TextColor3=accent(), BorderSizePixel=0}, L)
			corner(modeLabel,8); stroke(modeLabel, Color3.fromRGB(70,35,42),1,0.4)
			State.Refs.OptimizerModeLabel = modeLabel
			y = y + 38
			local function optBtn(name, desc, mode, yy)
				local b = mk("TextButton", {Size=UDim2.new(1,-16,0,52), Position=UDim2.new(0,8,0,yy), BackgroundColor3=Color3.fromRGB(24,16,20), BorderSizePixel=0, AutoButtonColor=false, Text=""}, L)
				corner(b,10); stroke(b, (Config.OptimizerMode==mode) and accent() or Color3.fromRGB(60,35,42), 1, 0.35)
				mk("TextLabel",{Size=UDim2.new(1,-20,0,18),Position=UDim2.new(0,10,0,8),BackgroundTransparency=1,Text=name,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=Color3.fromRGB(245,235,238),TextXAlignment=Enum.TextXAlignment.Left},b)
				mk("TextLabel",{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,28),BackgroundTransparency=1,Text=desc,Font=Enum.Font.Gotham,TextSize=10,TextColor3=Color3.fromRGB(160,135,142),TextXAlignment=Enum.TextXAlignment.Left},b)
				b.MouseEnter:Connect(function() tween(b,{BackgroundColor3=Color3.fromRGB(34,20,26)},0.1) end)
				b.MouseLeave:Connect(function() tween(b,{BackgroundColor3=Color3.fromRGB(24,16,20)},0.1) end)
				b.MouseButton1Click:Connect(function()
					Config.OptimizerMode = mode
					applyOptimizer(mode)
					modeLabel.Text = "Modo actual: "..tostring(Config.OptimizerMode)
					refreshStatus(); updateHud()
				end)
				return yy + 58
			end
			y = optBtn("1. LIGERO", "Sombras off, calidad baja, menos efectos.", "Ligero", y)
			y = optBtn("2. MODERADO", "Post-effects off, calidad minima, mas FPS.", "Moderado", y)
			y = optBtn("3. OP", "Maximo FPS: materiales simples, efectos off.", "OP", y)
			y = optBtn("OFF", "Restaura ajustes guardados.", "Off", y)

			y=0
			y = makeSectionTitle(R, "Optimizer Info", y)
			y = makeParagraph(R, "Ligero: seguro para juego normal.\nModerado: balance FPS/calidad.\nOP: maximo rendimiento para PvP en equipos bajos.\n\nLos cambios se revierten con OFF.", y, 110)
			makeButton(R, "Aplicar modo seleccionado", y, function() applyOptimizer(Config.OptimizerMode); if State.Refs.OptimizerModeLabel then State.Refs.OptimizerModeLabel.Text = "Modo actual: "..tostring(Config.OptimizerMode) end refreshStatus(); updateHud() end, "accent"); y=y+36
			makeButton(R, "Restaurar (OFF)", y, function() Config.OptimizerMode="Off"; applyOptimizer("Off"); if State.Refs.OptimizerModeLabel then State.Refs.OptimizerModeLabel.Text = "Modo actual: Off" end refreshStatus(); updateHud() end, "ghost"); y=y+36
		end

		-- ==================== SETTINGS ====================
		do
			local L,R = pages.settings.left, pages.settings.right
			local y=0
			y = makeSectionTitle(L, "Settings", y)
			makeDropdown(L, "UI Theme", {"ObsidianRed","Crimson","Mono"}, function() return Config.UITheme end, function(v) Config.UITheme=v; notify("Theme: "..v.." (reabre GUI para aplicar completo)", "warn") end, y); y=y+42
			makeSlider(L, "GUI Scale", 70, 120, function() return math.floor((tonumber(Config.GuiScale) or 1)*100+0.5) end, function(v) Config.GuiScale = math.clamp(v,70,120)/100; if State.Refs.UIScale then State.Refs.UIScale.Scale = Config.GuiScale end end, y, "pct"); y=y+54
			makeToggle(L, "GUI Blur", "Blur de fondo al abrir.", function() return Config.GuiBlur end, function(v) Config.GuiBlur=v; setBlurEnabled(v and Config.Open) end, y); y=y+48
			makeToggle(L, "Animations", "Animaciones suaves UI.", function() return Config.UIAnimations end, function(v) Config.UIAnimations=v end, y); y=y+48
			makeToggle(L, "Sounds", "Sonidos UI (placeholder seguro).", function() return Config.UISounds end, function(v) Config.UISounds=v end, y); y=y+48
			makeToggle(L, "Notifications", "Notificaciones en pantalla.", function() return Config.UINotifications end, function(v) Config.UINotifications=v end, y); y=y+48

			y=0
			y = makeSectionTitle(R, "Controls / Accent", y)
			makeDropdown(R, "Accent Color", {"Red","Crimson","Pink","White"}, function()
				local c = Config.UIAccent
				if c == Color3.fromRGB(255,80,120) then return "Pink" end
				if c == Color3.fromRGB(220,220,225) then return "White" end
				if c == Color3.fromRGB(200,30,50) then return "Crimson" end
				return "Red"
			end, function(v)
				if v=="Pink" then Config.UIAccent=Color3.fromRGB(255,80,120); Config.UIAccent2=Color3.fromRGB(255,140,170)
				elseif v=="White" then Config.UIAccent=Color3.fromRGB(220,220,225); Config.UIAccent2=Color3.fromRGB(255,255,255)
				elseif v=="Crimson" then Config.UIAccent=Color3.fromRGB(200,30,50); Config.UIAccent2=Color3.fromRGB(255,70,90)
				else Config.UIAccent=Color3.fromRGB(255,45,70); Config.UIAccent2=Color3.fromRGB(255,90,90) end
				notify("Accent: "..v.." (reabre GUI para aplicar completo)", "warn")
			end, y); y=y+42
			makeDropdown(R, "Toggle Key (Panel)", {"RightShift","Insert","Delete","F1","RightControl"}, function()
				local name = tostring((Config.PanelToggleKey and Config.PanelToggleKey.Name) or "RightShift")
				return name
			end, function(v)
				local map = {RightShift=Enum.KeyCode.RightShift, Insert=Enum.KeyCode.Insert, Delete=Enum.KeyCode.Delete, F1=Enum.KeyCode.F1, RightControl=Enum.KeyCode.RightControl}
				Config.PanelToggleKey = map[v] or Enum.KeyCode.RightShift
				notify("Panel key: "..v, "ok")
			end, y); y=y+42
			makeToggle(R, "Show Mobile Buttons", "Botones flotantes para movil.", function() return Config.ShowMobileButtons end, function(v) Config.ShowMobileButtons=v; if State.Refs.MobileBar then State.Refs.MobileBar.Visible=v end end, y); y=y+48
			makeToggle(R, "Streamer Mode", "Oculta visuals para stream.", function() return Config.StreamerMode end, function(v) Config.StreamerMode=v; applyStreamerMode(); refreshStatus() end, y); y=y+48
		end

		-- ==================== CONFIGS ====================
		do
			local L,R = pages.configs.left, pages.configs.right
			local y=0
			y = makeSectionTitle(L, "Configs", y)
			y = makeParagraph(L, "Guarda/carga configuracion en memoria (executor-safe).", y, 24)
			local nameBox = mk("TextBox", {Size=UDim2.new(1,-16,0,34), Position=UDim2.new(0,8,0,y), BackgroundColor3=Color3.fromRGB(24,16,20), Text=Config._LastConfigName or "default", PlaceholderText="config name", Font=Enum.Font.Gotham, TextSize=12, TextColor3=Color3.fromRGB(235,225,228), BorderSizePixel=0, ClearTextOnFocus=false}, L)
			corner(nameBox,8); stroke(nameBox, Color3.fromRGB(70,35,42),1,0.4)
			y = y + 42
			makeButton(L, "Guardar Config", y, function()
				local name = tostring(nameBox.Text or "default")
				Config._LastConfigName = name
				local store = env.KyrozConfigStore or {}; env.KyrozConfigStore = store
				local snap = {}
				for k,v in pairs(Config) do
					local tv = typeof(v)
					if tv=="boolean" or tv=="number" or tv=="string" or tv=="EnumItem" then snap[k]=v end
				end
				store[name]=snap
				notify("Config guardada: "..name, "ok")
			end, "accent"); y=y+36
			makeButton(L, "Cargar Config", y, function()
				local name = tostring(nameBox.Text or "default")
				local store = env.KyrozConfigStore or {}
				local snap = store[name]
				if type(snap) ~= "table" then notify("No existe config: "..name, "warn") return end
				for k,v in pairs(snap) do Config[k]=v end
				notify("Config cargada: "..name, "ok")
				refreshStatus(); updateHud(); applyOptimizer(Config.OptimizerMode or "Off")
			end, "ghost"); y=y+36
			makeButton(L, "Reset Defaults", y, function()
				Config.AimbotEnabled=false; Config.SilentAim=true; Config.Triggerbot=false; Config.FovRadius=140; Config.Smoothness=0.18; Config.EspEnabled=true; Config.OptimizerMode="Off"; applyOptimizer("Off")
				notify("Defaults aplicados", "ok"); refreshStatus(); updateHud()
			end, "danger"); y=y+36

			y=0
			y = makeSectionTitle(R, "Config Status", y)
			local cfg = mk("TextLabel", {Size=UDim2.new(1,-16,0,170), Position=UDim2.new(0,8,0,y), BackgroundColor3=Color3.fromRGB(20,14,16), BorderSizePixel=0, Text="", Font=Enum.Font.Code, TextSize=11, TextColor3=Color3.fromRGB(220,200,205), TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, TextWrapped=true}, R)
			corner(cfg,8); stroke(cfg, Color3.fromRGB(60,35,42),1,0.5)
			mk("UIPadding",{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)}, cfg)
			State.Refs.ConfigInfoLabel = cfg
		end

		-- notifications host
		local notifHost = mk("Frame", {Name="NotifHost", Size=UDim2.new(0,260,0,200), Position=UDim2.new(1,-270,1,-210), BackgroundTransparency=1}, sg)
		mk("UIListLayout", {Padding=UDim.new(0,6), VerticalAlignment=Enum.VerticalAlignment.Bottom, SortOrder=Enum.SortOrder.LayoutOrder}, notifHost)
		State.Refs.NotifHost = notifHost

		-- mobile floating controls
		local mobileBar = mk("Frame", {Name="MobileBar", Size=UDim2.new(0,220,0,44), Position=isMobile and UDim2.new(0.5,-110,1,-58) or UDim2.new(1,-240,1,-58), BackgroundColor3=Color3.fromRGB(18,14,16), BorderSizePixel=0, Visible=Config.ShowMobileButtons ~= false, Active=true}, sg)
		corner(mobileBar, 10); stroke(mobileBar, accent(), 1, 0.25)
		local btnMenu = mk("TextButton", {Size=UDim2.new(0.5,-8,1,-10), Position=UDim2.new(0,6,0,5), Text="MENU"}, mobileBar)
		styleButton(btnMenu, "accent"); btnMenu.TextSize=12
		btnMenu.MouseButton1Click:Connect(function() setPanelOpen(not Config.Open) end)
		local btnAim = mk("TextButton", {Size=UDim2.new(0.5,-8,1,-10), Position=UDim2.new(0.5,2,0,5), Text=Config.AimbotEnabled and "AIM: ON" or "AIM: OFF"}, mobileBar)
		styleButton(btnAim, Config.AimbotEnabled and "accent" or "danger"); btnAim.TextSize=12
		btnAim.MouseButton1Click:Connect(function() toggleAimEnabled() end)

		-- drag
		do
			local dragging, dragStart, startPos
			top.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true; dragStart = input.Position; startPos = main.Position
				end
			end)
			top.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
			end)
			State.Connections[#State.Connections+1] = UIS.InputChanged:Connect(function(input)
				if not dragging then return end
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					local delta = input.Position - dragStart
					main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end
			end)
		end

		mini.MouseButton1Click:Connect(function()
			Config.Minimized = not Config.Minimized
			if Config.Minimized then
				State.Refs._oldSize = main.Size
				tween(main, {Size=UDim2.new(0, baseW, 0, 58)}, 0.18)
				notify("Minimizado", "ok")
			else
				tween(main, {Size=State.Refs._oldSize or UDim2.new(0,baseW,0,baseH)}, 0.18)
			end
		end)
		close.MouseButton1Click:Connect(function() setPanelOpen(false) end)

		State.Refs.Main = main
		State.Refs.Top = top
		State.Refs.Status = status
		State.Refs.StatusDot = statusDot
		State.Refs.MobileBar = mobileBar
		State.Refs.AimMobileBtn = btnAim
		State.Refs.MenuMobileBtn = btnMenu
		State.Refs.SubStatus = subStatus
		State.Refs.StreamerBadge = mk("TextLabel", {Visible=false, Size=UDim2.new(0,0,0,0), BackgroundTransparency=1}, top)
		State.Refs.Mini = mini

		selectTab("aim")
		refreshStatus()
		if updateHud then updateHud() end
		notify("KYROZ HUB cargado", "ok")
	end)

	if not ok then
		warn("[KyrozHub] GUI no pudo crearse: " .. tostring(err))
		destroyGui()
		return false
	end
	State.GuiOk = true
	return true
end

-- ====== DRAWING (FOV + Crosshair) ======-- ====== DRAWING (FOV + Crosshair) ======
local function makeCircle(props)
	local ok, obj = pcall(function()
		local d = Drawing.new("Circle")
		for k,v in pairs(props or {}) do d[k] = v end
		return d
	end)
	if ok then return obj end
	return nil
end
local function makeLine(props)
	local ok, obj = pcall(function()
		local d = Drawing.new("Line")
		for k,v in pairs(props or {}) do d[k] = v end
		return d
	end)
	if ok then return obj end
	return nil
end

local Draw = {Fov = nil, Cross = {}, CrossDot = nil, TargetLine = nil}
function Draw.Init()
	pcall(function()
		Draw.Fov = makeCircle({Thickness=2, NumSides=80, Filled=false, Transparency=1, Visible=false, Radius=Config.FovRadius, Color=Color3.fromRGB(255,255,255)})
		local c = Config.CrosshairColor or Color3.fromRGB(255, 90, 90)
		Draw.Cross.up = makeLine({Thickness=Config.CrosshairThickness, Transparency=1, Visible=false, Color=c})
		Draw.Cross.down = makeLine({Thickness=Config.CrosshairThickness, Transparency=1, Visible=false, Color=c})
		Draw.Cross.left = makeLine({Thickness=Config.CrosshairThickness, Transparency=1, Visible=false, Color=c})
		Draw.Cross.right = makeLine({Thickness=Config.CrosshairThickness, Transparency=1, Visible=false, Color=c})
		Draw.CrossDot = makeCircle({Thickness=1, NumSides=24, Filled=true, Transparency=1, Visible=false, Radius=2, Color=c})
		Draw.TargetLine = makeLine({Thickness=1, Transparency=1, Visible=false, Color=Color3.fromRGB(255,230,80)})
	end)
end

local function streamerVisualHidden(kind)
	if not Config.StreamerMode then return false end
	if kind == "gui" then return Config.StreamerHideGui ~= false end
	if kind == "esp" then return Config.StreamerHideEsp ~= false end
	if kind == "fov" then return Config.StreamerHideFov ~= false end
	if kind == "crosshair" then return Config.StreamerHideCrosshair ~= false end
	if kind == "tracer" then return Config.StreamerHideTracers ~= false end
	return true
end

function Draw.Update()
	local aim = getAimPoint()
	local streamer = Config.StreamerMode
	if Draw.Fov then
		local showFov = Config.ShowFov and Config.FovEnabled and not streamerVisualHidden("fov")
		Draw.Fov.Visible = showFov
		Draw.Fov.Position = aim
		Draw.Fov.Radius = Config.FovRadius
		Draw.Fov.Color = State.Target and (Config.CrosshairTargetColor or Color3.fromRGB(90,255,140)) or Color3.fromRGB(255,255,255)
	end
	local g = Config.CrosshairGap
	local s = Config.CrosshairSize
	local on = Config.ShowCrosshair and not streamerVisualHidden("crosshair")
	local col = State.Target and (Config.CrosshairTargetColor or Color3.fromRGB(90,255,140)) or (Config.CrosshairColor or Color3.fromRGB(255,90,90))
	local function setLine(line, from, to)
		if not line then return end
		line.Visible = on
		line.From = from
		line.To = to
		line.Thickness = Config.CrosshairThickness
		line.Color = col
	end
	setLine(Draw.Cross.up,    Vector2.new(aim.X, aim.Y - g), Vector2.new(aim.X, aim.Y - (g+s)))
	setLine(Draw.Cross.down,  Vector2.new(aim.X, aim.Y + g), Vector2.new(aim.X, aim.Y + (g+s)))
	setLine(Draw.Cross.left,  Vector2.new(aim.X - g, aim.Y), Vector2.new(aim.X - (g+s), aim.Y))
	setLine(Draw.Cross.right, Vector2.new(aim.X + g, aim.Y), Vector2.new(aim.X + (g+s), aim.Y))
	if Draw.CrossDot then
		Draw.CrossDot.Visible = on and (Config.CrosshairDot == true)
		Draw.CrossDot.Position = aim
		Draw.CrossDot.Color = col
		Draw.CrossDot.Radius = 2
	end
	if Draw.TargetLine then
		local showTl = on and (Config.EspTargetLine == true) and State.Target ~= nil and not streamerVisualHidden("esp")
		if showTl then
			local part = State.TargetPart or getAimPart(getCharacter(State.Target))
			local p2, onScreen, z = worldToScreen(part and part.Position)
			showTl = p2 and onScreen and z and z > 0
			if showTl then
				Draw.TargetLine.From = aim
				Draw.TargetLine.To = Vector2.new(p2.X, p2.Y)
				Draw.TargetLine.Color = Config.EspTargetColor or Color3.fromRGB(255,230,80)
				Draw.TargetLine.Thickness = 1
			end
		end
		Draw.TargetLine.Visible = showTl
	end
end

function Draw.Destroy()
	pcall(function() if Draw.Fov then Draw.Fov:Remove() end end)
	pcall(function() if Draw.CrossDot then Draw.CrossDot:Remove() end end)
	pcall(function() if Draw.TargetLine then Draw.TargetLine:Remove() end end)
	for _,l in pairs(Draw.Cross) do pcall(function() l:Remove() end) end
	Draw.Fov = nil
	Draw.CrossDot = nil
	Draw.TargetLine = nil
	Draw.Cross = {}
end
-- ====== ESP ======
local function newDrawing(className, props)
	local ok, obj = pcall(function()
		local d = Drawing.new(className)
		for k,v in pairs(props or {}) do pcall(function() d[k] = v end) end
		return d
	end)
	if ok then return obj end
	return nil
end

local function removeDrawing(obj)
	if obj then pcall(function() obj:Remove() end) end
end

local function clearEspForPlayer(plr)
	local e = State.Esp[plr]
	if not e then return end
	pcall(function() if e.hl then e.hl:Destroy() end end)
	pcall(function() if e.bb then e.bb:Destroy() end end)
	removeDrawing(e.box)
	removeDrawing(e.boxOutline)
	removeDrawing(e.boxFill)
	removeDrawing(e.healthBack)
	removeDrawing(e.healthFill)
	removeDrawing(e.nameText)
	removeDrawing(e.infoText)
	removeDrawing(e.tracer)
	removeDrawing(e.headDot)
	removeDrawing(e.lookLine)
	if e.corner then for _,ln in pairs(e.corner) do removeDrawing(ln) end end
	if e.skel then for _,ln in pairs(e.skel) do removeDrawing(ln) end end
	State.Esp[plr] = nil
end

local function ensureEsp(plr)
	if plr == LocalPlayer then return nil end
	local e = State.Esp[plr]
	if e and e.bb and e.bb.Parent and e.hl and e.hl.Parent then return e end
	clearEspForPlayer(plr)

	local char = getCharacter(plr)
	if not char then return nil end
	local head = char:FindFirstChild("Head") or getAimPart(char)
	if not head then return nil end

	local hl = Instance.new("Highlight")
	hl.Name = "ObsidianSilentHL"
	hl.FillTransparency = 0.75
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Adornee = char
	hl.Parent = char

	local bb = Instance.new("BillboardGui")
	bb.Name = "ObsidianSilentBB"
	bb.Adornee = head
	bb.Size = UDim2.new(0, 260, 0, 110)
	bb.StudsOffset = Vector3.new(0, 3.2, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Parent = head

	local nameLbl = mk("TextLabel", {Name="Name", Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,0,0),BackgroundTransparency=1,TextStrokeTransparency=0.2,TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=13,Text="player"}, bb)
	local hpLbl = mk("TextLabel", {Name="HP", Size=UDim2.new(1,0,0,16),Position=UDim2.new(0,0,0,18),BackgroundTransparency=1,TextStrokeTransparency=0.2,TextColor3=Color3.fromRGB(120,255,120),Font=Enum.Font.Gotham,TextSize=11,Text="HP: ?"}, bb)
	local distLbl = mk("TextLabel", {Name="Dist", Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,0,34),BackgroundTransparency=1,TextStrokeTransparency=0.3,TextColor3=Color3.fromRGB(220,220,220),Font=Enum.Font.Gotham,TextSize=10,Text=""}, bb)
	local invLbl = mk("TextLabel", {Name="Inv", Size=UDim2.new(1,0,0,50),Position=UDim2.new(0,0,0,48),BackgroundTransparency=1,TextStrokeTransparency=0.25,TextColor3=Color3.fromRGB(255,220,150),Font=Enum.Font.Gotham,TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,Text="",RichText=true}, bb)

	-- Drawing extras (box/tracer/side labels). Safe if Drawing unsupported.
	local boxOutline = newDrawing("Square", {Thickness=3, Filled=false, Transparency=1, Visible=false, Color=Color3.fromRGB(0,0,0), ZIndex=1})
	local box = newDrawing("Square", {Thickness=1, Filled=false, Transparency=1, Visible=false, Color=Color3.fromRGB(255,80,80), ZIndex=2})
	local boxFill = newDrawing("Square", {Thickness=1, Filled=true, Transparency=0.85, Visible=false, Color=Color3.fromRGB(255,80,80), ZIndex=0})
	local healthBack = newDrawing("Line", {Thickness=3, Transparency=1, Visible=false, Color=Color3.fromRGB(0,0,0), ZIndex=1})
	local healthFill = newDrawing("Line", {Thickness=2, Transparency=1, Visible=false, Color=Color3.fromRGB(90,255,90), ZIndex=2})
	local nameText = newDrawing("Text", {Size=13, Center=true, Outline=true, Transparency=1, Visible=false, Color=Color3.fromRGB(255,255,255), Text="", ZIndex=3})
	local infoText = newDrawing("Text", {Size=12, Center=true, Outline=true, Transparency=1, Visible=false, Color=Color3.fromRGB(220,220,220), Text="", ZIndex=3})
	local tracer = newDrawing("Line", {Thickness=1, Transparency=1, Visible=false, Color=Color3.fromRGB(255,80,80), ZIndex=1})
	local headDot = newDrawing("Circle", {Thickness=1, NumSides=20, Filled=true, Transparency=1, Visible=false, Radius=3, Color=Color3.fromRGB(255,255,255), ZIndex=3})
	local lookLine = newDrawing("Line", {Thickness=1, Transparency=1, Visible=false, Color=Color3.fromRGB(255,255,255), ZIndex=2})
	-- corner box lines (8 lines = 4 corners * 2 segments)
	local corner = {}
	for i=1,8 do corner[i] = newDrawing("Line", {Thickness=1, Transparency=1, Visible=false, Color=Color3.fromRGB(255,80,80), ZIndex=2}) end
	-- skeleton lines (R15 common pairs; best-effort)
	local skel = {}
	for i=1,12 do skel[i] = newDrawing("Line", {Thickness=1, Transparency=1, Visible=false, Color=Color3.fromRGB(255,255,255), ZIndex=2}) end

	e = {
		hl=hl, bb=bb,
		nameLbl=nameLbl, hpLbl=hpLbl, invLbl=invLbl, distLbl=distLbl,
		box=box, boxOutline=boxOutline, boxFill=boxFill,
		healthBack=healthBack, healthFill=healthFill,
		nameText=nameText, infoText=infoText,
		tracer=tracer, headDot=headDot, lookLine=lookLine,
		corner=corner, skel=skel,
	}
	State.Esp[plr] = e
	return e
end

local function getEspColor(plr, hpPct)
	if State.Target == plr then return Config.EspTargetColor or Color3.fromRGB(255,230,80) end
	if Config.TeamCheck and isTeammate(plr) then return Config.EspTeamColor or Color3.fromRGB(80,200,255) end
	if Config.EspColorByHealth then
		local p = math.clamp(hpPct or 0, 0, 1)
		return Color3.fromRGB(255 * (1 - p), 255 * p, 70)
	end
	return Config.EspEnemyColor or Color3.fromRGB(255,80,80)
end

local function hideEspDrawings(e)
	if not e then return end
	if e.box then e.box.Visible = false end
	if e.boxOutline then e.boxOutline.Visible = false end
	if e.boxFill then e.boxFill.Visible = false end
	if e.healthBack then e.healthBack.Visible = false end
	if e.healthFill then e.healthFill.Visible = false end
	if e.nameText then e.nameText.Visible = false end
	if e.infoText then e.infoText.Visible = false end
	if e.tracer then e.tracer.Visible = false end
	if e.headDot then e.headDot.Visible = false end
	if e.lookLine then e.lookLine.Visible = false end
	if e.corner then
		for _,ln in pairs(e.corner) do if ln then ln.Visible = false end end
	end
	if e.skel then
		for _,ln in pairs(e.skel) do if ln then ln.Visible = false end end
	end
end

applyStreamerMode = function()
	local refs = State.Refs
	local on = Config.StreamerMode == true
	local hideGui = on and (Config.StreamerHideGui ~= false)
	if refs.Main then refs.Main.Visible = (not hideGui) and Config.Open end
	if refs.MobileBar then refs.MobileBar.Visible = (not hideGui) and (Config.ShowMobileButtons ~= false) end
	if refs.AimMobileBtn then refs.AimMobileBtn.Visible = (not hideGui) and (Config.ShowMobileButtons ~= false) end
	if refs.MenuMobileBtn then refs.MenuMobileBtn.Visible = (not hideGui) and (Config.ShowMobileButtons ~= false) end
	if refs.StreamerBadge then
		refs.StreamerBadge.Visible = on
		refs.StreamerBadge.Text = on and "STREAMER ON" or ""
	end
	if on and (Config.StreamerHideEsp ~= false) then
		for _, e in pairs(State.Esp) do
			if e then
				pcall(function() if e.hl then e.hl.Enabled = false end end)
				pcall(function() if e.bb then e.bb.Enabled = false end end)
				hideEspDrawings(e)
			end
		end
	end
	if on and (Config.StreamerHideTracers ~= false) then
		for _, tr in ipairs(State.Tracers) do
			pcall(function() if tr.beam then tr.beam.Enabled = false end end)
			pcall(function() if tr.dot then tr.dot.Enabled = false end end)
			pcall(function() if tr.bill then tr.bill.Enabled = false end end)
		end
	end
end

local function setEspVisible(e, visible, useHighlight, useBillboard)
	if not e then return end
	if e.hl then e.hl.Enabled = visible and useHighlight end
	if e.bb then e.bb.Enabled = visible and useBillboard end
	if not visible then hideEspDrawings(e) end
end

local function computeBox(char, head)
	local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not hrp then return nil end
	local headPos = (head and head.Position) or (hrp.Position + Vector3.new(0, 2.5, 0))
	local topWorld = headPos + Vector3.new(0, 0.8, 0)
	local bottomWorld = hrp.Position - Vector3.new(0, 3.2, 0)

	local top2, topOn, topZ = worldToScreen(topWorld)
	local bottom2, bottomOn, bottomZ = worldToScreen(bottomWorld)
	if (not topOn and not bottomOn) or topZ <= 0 or bottomZ <= 0 then return nil end

	local height = math.abs(bottom2.Y - top2.Y)
	if height < 8 then height = 8 end
	local width = math.clamp(height * 0.55, 18, 260)
	local x = (top2.X + bottom2.X) / 2 - (width / 2)
	local y = math.min(top2.Y, bottom2.Y)
	return {
		x = x, y = y, w = width, h = height,
		top = Vector2.new(x + width/2, y),
		bottom = Vector2.new(x + width/2, y + height),
	}
end

local function updateEsp()
	if not Config.EspEnabled then
		for plr,_ in pairs(State.Esp) do clearEspForPlayer(plr) end
		return
	end
	-- Streamer mode: hide ESP from capture but keep aimbot running
	if Config.StreamerMode and (Config.StreamerHideEsp ~= false) then
		for plr,_ in pairs(State.Esp) do
			local e = State.Esp[plr]
			if e then
				pcall(function() if e.hl then e.hl.Enabled = false end end)
				pcall(function() if e.bb then e.bb.Enabled = false end end)
				hideEspDrawings(e)
			end
		end
		return
	end

	local lpChar = getCharacter(LocalPlayer)
	local lpRoot = lpChar and (lpChar:FindFirstChild("HumanoidRootPart") or lpChar:FindFirstChild("Head"))
	local cam = Camera
	local vp = cam and cam.ViewportSize or Vector2.new(1000,1000)

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = getCharacter(plr)
			local hum = getHumanoid(plr)
			local head = char and (char:FindFirstChild("Head") or getAimPart(char)) or nil

			local valid = char and hum and head and hum.Health > 0
			if valid and Config.EspShowTargetOnly and State.Target ~= plr then
				valid = false
			end

			if valid then
				local e = ensureEsp(plr)
				if e then
					local hp = math.floor(hum.Health + 0.5)
					local maxhp = math.floor((hum.MaxHealth > 0 and hum.MaxHealth or 100) + 0.5)
					local hpPct = (maxhp > 0) and math.clamp(hp/maxhp, 0, 1) or 0
					local dist = 0
					if lpRoot and head then dist = (head.Position - lpRoot.Position).Magnitude end
					local inRange = dist <= (Config.EspMaxDistance or 3000)
					local color = getEspColor(plr, hpPct)

					if not inRange then
						setEspVisible(e, false, false, false)
					else
						local useHighlight = Config.EspHighlight ~= false
						local useBillboard = true
						setEspVisible(e, true, useHighlight, useBillboard)

						if e.hl then
							e.hl.Adornee = char
							e.hl.FillColor = Config.EspColorByHealth and color or (Config.EspEnemyColor or color)
							e.hl.OutlineColor = (State.Target == plr) and (Config.EspTargetColor or Color3.fromRGB(255,255,0)) or color
							e.hl.FillTransparency = (State.Target == plr) and math.max(0, (tonumber(Config.EspChamsTransparency) or 0.75) - 0.25) or math.clamp(tonumber(Config.EspChamsTransparency) or 0.75, 0, 1)
							e.hl.OutlineTransparency = 0.1
						end

						if e.bb then
							e.bb.Adornee = head
							local textSize = math.clamp(tonumber(Config.EspTextSize) or 13, 9, 20)
							e.nameLbl.TextSize = textSize
							e.hpLbl.TextSize = math.max(9, textSize - 2)
							e.distLbl.TextSize = math.max(9, textSize - 3)
							e.invLbl.TextSize = math.max(9, textSize - 3)

							e.nameLbl.Visible = Config.EspName ~= false
							e.hpLbl.Visible = Config.EspHealthText ~= false
							e.distLbl.Visible = Config.EspDistance ~= false
							e.invLbl.Visible = (Config.EspEquipped ~= false) or (Config.EspInventory ~= false)

							e.nameLbl.Text = plr.DisplayName and (plr.DisplayName ~= plr.Name) and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
							e.nameLbl.TextColor3 = color
							e.hpLbl.Text = string.format("HP: %d/%d", hp, maxhp)
							e.hpLbl.TextColor3 = color

							local distText = string.format("%.0fm", dist)
							if State.Target == plr then distText = distText .. "  [TARGET]" end
							e.distLbl.Text = (Config.EspDistance ~= false) and distText or ""
							e.distLbl.TextColor3 = Color3.fromRGB(225,225,225)

							local items, equippedName = collectItems(plr)
							local invText = ""
							if Config.EspEquipped ~= false then
								invText = "Eq: " .. (equippedName or "-")
							end
							if Config.EspInventory ~= false then
								local list = {}
								local maxItems = math.clamp(tonumber(Config.EspInventoryLines) or 3, 0, 8)
								for i, it in ipairs(items) do
									if i > maxItems then table.insert(list, "..."); break end
									local r = detectRarity(it.obj, it.name)
									local c = colorToRich(rarityColor(r))
									local prefix = it.equipped and "? " or "? "
									table.insert(list, string.format("<font color=\"%s\">%s%s</font>", c, prefix, it.name))
								end
								if #list > 0 then
									invText = invText .. (invText ~= "" and "\n" or "") .. table.concat(list, "\n")
								end
							end
							e.invLbl.Text = invText

							-- compact billboard height
							local y = 0
							if e.nameLbl.Visible then e.nameLbl.Position = UDim2.new(0,0,0,y); y = y + 18 end
							if e.hpLbl.Visible then e.hpLbl.Position = UDim2.new(0,0,0,y); y = y + 16 end
							if e.distLbl.Visible then e.distLbl.Position = UDim2.new(0,0,0,y); y = y + 14 end
							if e.invLbl.Visible and invText ~= "" then
								e.invLbl.Position = UDim2.new(0,0,0,y)
								local lines = 1
								for _ in string.gmatch(invText, "\n") do lines = lines + 1 end
								e.invLbl.Size = UDim2.new(1,0,0,math.clamp(lines * 12 + 4, 14, 60))
								y = y + e.invLbl.Size.Y.Offset
							else
								e.invLbl.Size = UDim2.new(1,0,0,0)
							end
							e.bb.Size = UDim2.new(0, 260, 0, math.max(20, y + 2))
						end

						local box = computeBox(char, head)
						local boxStyle = tostring(Config.EspBoxStyle or "Corner")
						local cornerMode = (boxStyle == "Corner")
						local showBox = (Config.EspBox ~= false) and box ~= nil
						local showFill = showBox and (Config.EspBoxFilled == true)
						local thickness = math.clamp(tonumber(Config.EspBoxThickness) or 1, 1, 4)
						local outlineOn = (Config.EspBoxOutline ~= false)

						-- Rainbow / distance fade
						local drawColor = color
						if Config.EspRainbow then
							local t = tick() * (tonumber(Config.EspRainbowSpeed) or 1)
							drawColor = Color3.fromHSV((t % 5) / 5, 1, 1)
						elseif Config.EspDistanceFade and Config.EspMaxDistance and Config.EspMaxDistance > 0 then
							local f = math.clamp(1 - (dist / Config.EspMaxDistance), 0.15, 1)
							drawColor = Color3.new(drawColor.R * f, drawColor.G * f, drawColor.B * f)
						end
						if Config.EspUseVisibleColor and isVisibleTarget(char, head) then
							drawColor = Config.EspVisibleColor or drawColor
						end

						-- Full box (Square) or corner-only
						if e.box and e.boxOutline then
							local showFull = showBox and not cornerMode
							e.box.Visible = showFull
							e.boxOutline.Visible = showFull and outlineOn
							if showFull then
								e.boxOutline.Position = Vector2.new(box.x - 1, box.y - 1)
								e.boxOutline.Size = Vector2.new(box.w + 2, box.h + 2)
								e.boxOutline.Color = Color3.fromRGB(0,0,0)
								e.box.Position = Vector2.new(box.x, box.y)
								e.box.Size = Vector2.new(box.w, box.h)
								e.box.Color = drawColor
								e.box.Thickness = thickness
							end
						end
						if e.boxFill then
							e.boxFill.Visible = showFill
							if showFill then
								e.boxFill.Position = Vector2.new(box.x, box.y)
								e.boxFill.Size = Vector2.new(box.w, box.h)
								e.boxFill.Color = drawColor
								e.boxFill.Transparency = math.clamp(tonumber(Config.EspBoxFillTransparency) or 0.85, 0.05, 0.95)
							end
						end
						-- Corner box
						if e.corner then
							local showCorner = showBox and cornerMode
							local clen = 0
							if showCorner then
								local ratio = math.clamp(tonumber(Config.EspCornerSize) or 0.28, 0.1, 0.5)
								clen = math.max(4, math.floor(math.min(box.w, box.h) * ratio))
							end
							local corners = showCorner and {
								-- top-left
								{Vector2.new(box.x, box.y), Vector2.new(box.x + clen, box.y)},
								{Vector2.new(box.x, box.y), Vector2.new(box.x, box.y + clen)},
								-- top-right
								{Vector2.new(box.x + box.w, box.y), Vector2.new(box.x + box.w - clen, box.y)},
								{Vector2.new(box.x + box.w, box.y), Vector2.new(box.x + box.w, box.y + clen)},
								-- bottom-left
								{Vector2.new(box.x, box.y + box.h), Vector2.new(box.x + clen, box.y + box.h)},
								{Vector2.new(box.x, box.y + box.h), Vector2.new(box.x, box.y + box.h - clen)},
								-- bottom-right
								{Vector2.new(box.x + box.w, box.y + box.h), Vector2.new(box.x + box.w - clen, box.y + box.h)},
								{Vector2.new(box.x + box.w, box.y + box.h), Vector2.new(box.x + box.w, box.y + box.h - clen)},
							} or nil
							for i=1,8 do
								local ln = e.corner[i]
								if ln then
									ln.Visible = showCorner
									if showCorner and corners and corners[i] then
										ln.From = corners[i][1]
										ln.To = corners[i][2]
										ln.Color = drawColor
										ln.Thickness = thickness
									end
								end
							end
						end

						local showHealthBar = (Config.EspHealthBar ~= false) and box ~= nil
						if e.healthBack and e.healthFill then
							e.healthBack.Visible = showHealthBar
							e.healthFill.Visible = showHealthBar
							if showHealthBar then
								local x = box.x - 5
								local topY = box.y
								local bottomY = box.y + box.h
								e.healthBack.From = Vector2.new(x, topY)
								e.healthBack.To = Vector2.new(x, bottomY)
								local fillY = bottomY - ((bottomY - topY) * hpPct)
								e.healthFill.From = Vector2.new(x, bottomY)
								e.healthFill.To = Vector2.new(x, fillY)
								e.healthFill.Color = color
							end
						end

						-- Head dot
						if e.headDot then
							local showDot = (Config.EspHeadDot == true) and head ~= nil
							if showDot then
								local hp2, onS, z = worldToScreen(head.Position)
								showDot = onS and z > 0
								if showDot then
									e.headDot.Position = Vector2.new(hp2.X, hp2.Y)
									e.headDot.Color = drawColor
									e.headDot.Radius = math.clamp(thickness + 2, 2, 5)
								end
							end
							e.headDot.Visible = showDot
						end

						-- Look direction line
						if e.lookLine then
							local showLook = (Config.EspLookLine == true) and head ~= nil
							if showLook then
								local headPos = head.Position
								local look = (head.CFrame and head.CFrame.LookVector) or Vector3.new(0,0,-1)
								local toPos = headPos + (look * 6)
								local a2, aOn, az = worldToScreen(headPos)
								local b2, bOn, bz = worldToScreen(toPos)
								showLook = aOn and bOn and az > 0 and bz > 0
								if showLook then
									e.lookLine.From = Vector2.new(a2.X, a2.Y)
									e.lookLine.To = Vector2.new(b2.X, b2.Y)
									e.lookLine.Color = drawColor
									e.lookLine.Thickness = 1
								end
							end
							e.lookLine.Visible = showLook
						end

						-- Skeleton (R15 best-effort)
						if e.skel then
							local showSkel = (Config.EspSkeleton == true)
							local pairsR15 = {
								{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
								{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
								{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
								{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
								{"LowerTorso","RightUpperLeg"},
							}
							for i=1,12 do
								local ln = e.skel[i]
								if ln then
									local vis = false
									if showSkel and pairsR15[i] then
										local pA = char:FindFirstChild(pairsR15[i][1])
										local pB = char:FindFirstChild(pairsR15[i][2])
										if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
											local a2, aOn, az = worldToScreen(pA.Position)
											local b2, bOn, bz = worldToScreen(pB.Position)
											if aOn and bOn and az > 0 and bz > 0 then
												ln.From = Vector2.new(a2.X, a2.Y)
												ln.To = Vector2.new(b2.X, b2.Y)
												ln.Color = drawColor
												ln.Thickness = 1
												vis = true
											end
										end
									end
									ln.Visible = vis
								end
							end
						end

						-- Optional Drawing text (extra clean overlay). Keep off by default to avoid duplicate clutter.
						if e.nameText then e.nameText.Visible = false end
						if e.infoText then e.infoText.Visible = false end

						local showTracer = (Config.EspTracer == true) and box ~= nil and not streamerVisualHidden("tracer")
						if e.tracer then
							e.tracer.Visible = showTracer
							if showTracer then
								local from = (Config.EspTracerFrom == "Center")
									and Vector2.new(vp.X/2, vp.Y/2)
									or Vector2.new(vp.X/2, vp.Y)
								e.tracer.From = from
								e.tracer.To = Vector2.new(box.x + box.w/2, box.y + box.h)
								e.tracer.Color = drawColor
								e.tracer.Thickness = math.clamp(tonumber(Config.EspSnaplineThickness) or 1, 1, 4)
							end
						end
					end
				end
			else
				local e = State.Esp[plr]
				if e then
					-- hide instead of destroying to reduce churn; destroy if character missing
					if not char then
						clearEspForPlayer(plr)
					else
						setEspVisible(e, false, false, false)
					end
				end
			end
		end
	end
end
-- ====== INVENTORY PANEL (OP, target) ======
local function buildInventoryPanel()
	local refs = State.Refs
	if not refs.Main or refs.InventoryPanel then return end
	local panel = mk("Frame", {
		Name = "InventoryPanel",
		Size = UDim2.new(0, 220, 0, 300),
		Position = UDim2.new(1, 10, 0, 0),
		BackgroundColor3 = Color3.fromRGB(16,17,22),
		BorderSizePixel = 0,
	}, refs.Main)
	mk("UICorner", {CornerRadius = UDim.new(0,8)}, panel)
	mk("UIStroke", {Color = Color3.fromRGB(70,80,110), Thickness=1}, panel)
	local title = mk("TextLabel", {Size=UDim2.new(1,-10,0,24),Position=UDim2.new(0,8,0,6),BackgroundTransparency=1,Text="Inventario (target)",TextColor3=Color3.fromRGB(255,220,140),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left}, panel)
	local sub = mk("TextLabel", {Size=UDim2.new(1,-10,0,18),Position=UDim2.new(0,8,0,28),BackgroundTransparency=1,Text="Target: ninguno",TextColor3=Color3.fromRGB(180,180,180),Font=Enum.Font.Gotham,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left}, panel)
	local list = mk("ScrollingFrame", {
		Size = UDim2.new(1, -10, 1, -54),
		Position = UDim2.new(0,5,0,48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.new(0,0,0,0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, panel)
	mk("UIListLayout", {Padding = UDim.new(0,4), SortOrder = Enum.SortOrder.LayoutOrder}, list)
	refs.InventoryPanel = panel
	refs.InvTitle = title
	refs.InvSub = sub
	refs.InvList = list
end

local function clearChildrenOfType(parent, className)
	for _, ch in ipairs(parent:GetChildren()) do
		if ch:IsA(className) then pcall(function() ch:Destroy() end) end
	end
end

local function renderInventoryPanel()
	local refs = State.Refs
	if not (Config.ShowInventoryPanel and refs and refs.Main and refs.Main.Parent) then return end
	buildInventoryPanel()
	local panel = refs.InventoryPanel
	if not panel then return end
	panel.Visible = Config.Open

	local target = State.Target
	if not target then
		refs.InvSub.Text = "Target: ninguno"
		for _,ch in ipairs(refs.InvList:GetChildren()) do if not ch:IsA("UIListLayout") then pcall(function() ch:Destroy() end) end end
		State.InventorySignature = "none"
		return
	end

	local items, equippedName = collectItems(target)
	local sig = target.Name .. "::" .. itemsSignature(items, equippedName)
	refs.InvSub.Text = "Target: " .. target.Name .. "  |  Eq: " .. (equippedName or "-")
	if State.InventorySignature == sig then return end
	State.InventorySignature = sig

	for _,ch in ipairs(refs.InvList:GetChildren()) do
		if not ch:IsA("UIListLayout") then pcall(function() ch:Destroy() end) end
	end

	local shown = 0
	for _, it in ipairs(items) do
		shown = shown + 1
		if shown > Config.InventoryPanelMaxItems then break end
		local r = detectRarity(it.obj, it.name)
		local rc = rarityColor(r)
		local row = mk("Frame", {Size=UDim2.new(1,-4,0,34),BackgroundColor3=Color3.fromRGB(24,26,34),BorderSizePixel=0}, refs.InvList)
		mk("UICorner", {CornerRadius = UDim.new(0,6)}, row)
		mk("UIStroke", {Color=rc, Thickness=1, Transparency=0.35}, row)

		local icon = getToolIcon(it.obj)
		if icon then
			mk("ImageLabel", {Size=UDim2.new(0,26,0,26),Position=UDim2.new(0,4,0.5,-13),BackgroundTransparency=1,Image=icon,ScaleType=Enum.ScaleType.Fit}, row)
		else
			local dot = mk("Frame", {Size=UDim2.new(0,10,0,10),Position=UDim2.new(0,10,0.5,-5),BackgroundColor3=rc,BorderSizePixel=0}, row)
			mk("UICorner", {CornerRadius=UDim.new(1,0)}, dot)
		end

		local nameLbl = mk("TextLabel", {
			Size=UDim2.new(1,-72,0,16),
			Position=UDim2.new(0,36,0,3),
			BackgroundTransparency=1,
			Text = (it.equipped and "[E] " or "") .. it.name,
			TextColor3 = Color3.fromRGB(235,235,235),
			Font = Enum.Font.GothamSemibold,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		local rLbl = mk("TextLabel", {
			Size=UDim2.new(1,-72,0,12),
			Position=UDim2.new(0,36,0,18),
			BackgroundTransparency=1,
			Text = r,
			TextColor3 = rc,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, row)
		local chip = mk("TextLabel", {
			Size=UDim2.new(0,28,0,16),
			Position=UDim2.new(1,-32,0.5,-8),
			BackgroundColor3 = Color3.fromRGB(35,38,48),
			Text = string.upper(string.sub(r,1,1)),
			TextColor3 = rc,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
		}, row)
		mk("UICorner", {CornerRadius=UDim.new(0,4)}, chip)
	end

	if shown == 0 then
		local empty = mk("TextLabel", {Size=UDim2.new(1,-6,0,24),BackgroundTransparency=1,Text="Sin items detectados",TextColor3=Color3.fromRGB(170,170,170),Font=Enum.Font.Gotham,TextSize=11}, refs.InvList)
	end
end
-- ====== TRACERS / IMPACTS ======
local function clearTracer(t)
	if not t then return end
	pcall(function() if t.beam then t.beam:Destroy() end end)
	pcall(function() if t.att0 then t.att0:Destroy() end end)
	pcall(function() if t.att1 then t.att1:Destroy() end end)
	pcall(function() if t.part then t.part:Destroy() end end)
end

local function cleanupTracers()
	local nowt = now()
	for i = #State.Tracers, 1, -1 do
		local t = State.Tracers[i]
		if (not t) or (t.expire and t.expire <= nowt) then
			clearTracer(t)
			table.remove(State.Tracers, i)
		end
	end
	while #State.Tracers > Config.MaxTracers do
		clearTracer(table.remove(State.Tracers, 1))
	end
end

local function makeTracer(fromPos, toPos)
	if not Config.TracersEnabled then return end
	if Config.StreamerMode and (Config.StreamerHideTracers ~= false) then return end
	cleanupTracers()
	local a0 = Instance.new("Attachment")
	a0.WorldPosition = fromPos
	local a1 = Instance.new("Attachment")
	a1.WorldPosition = toPos

	local holder = Instance.new("Part")
	holder.Name = "ObsidianTracerHolder"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.new(0.1,0.1,0.1)
	holder.CFrame = CFrame.new(toPos)
	holder.Parent = Workspace

	a0.Parent = holder
	a1.Parent = holder

	local beam = Instance.new("Beam")
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 0.06
	beam.Width1 = 0.06
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.Brightness = 2
	beam.Transparency = NumberSequence.new(0.15)
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 120, 80))
	beam.Parent = holder

	local impact = Instance.new("Part")
	impact.Name = "ObsidianImpact"
	impact.Anchored = true
	impact.CanCollide = false
	impact.CanQuery = false
	impact.CanTouch = false
	impact.Shape = Enum.PartType.Ball
	impact.Material = Enum.Material.Neon
	impact.Color = Color3.fromRGB(255, 180, 90)
	impact.Size = Vector3.new(Config.ImpactSize, Config.ImpactSize, Config.ImpactSize)
	impact.CFrame = CFrame.new(toPos)
	impact.Parent = Workspace

	local t = {beam=beam, att0=a0, att1=a1, holder=holder, part=impact, expire = now() + Config.TracerDuration}
	table.insert(State.Tracers, t)
end
-- ====== TARGETING ======
local function validTarget(plr)
	if not plr or plr == LocalPlayer then return false end
	if Config.IgnoreFriends then
		local ok, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(plr.UserId) end)
		if ok and isFriend then return false end
	end
	if isTeammate(plr) then return false end
	if not isAlive(plr) then return false end
	local char = getCharacter(plr)
	local part = getAimPart(char)
	if not char or not part then return false end
	return true, char, part
end

local function getTargetScore(plr, part, aimPoint)
	local pos = predictPos(part)
	local sp, onScreen, depth = worldToScreen(pos)
	if not onScreen or depth <= 0 then return nil end
	local dist2d = (sp - aimPoint).Magnitude
	if Config.FovEnabled and dist2d > (Config.FovRadius or 140) then return nil end

	local lpChar = getCharacter(LocalPlayer)
	local lpRoot = lpChar and (lpChar:FindFirstChild("HumanoidRootPart") or lpChar:FindFirstChild("Head"))
	local worldDist = lpRoot and (part.Position - lpRoot.Position).Magnitude or depth
	local maxDist = Config.MaxDistance or 2500
	if Config.AimMode == "VisibleCerca" then
		maxDist = math.min(maxDist, Config.VisibleMaxDistance or 600)
		if not hasLineOfSight(getCharacter(plr), pos) then return nil end
	else
		if Config.VisibilityCheck and not hasLineOfSight(getCharacter(plr), pos) then return nil end
	end
	if worldDist > maxDist then return nil end

	local hum = getHumanoid(plr)
	local hp = (hum and hum.Health) or 100
	local priority = Config.TargetPriority or "Crosshair"
	local score
	if priority == "Distance" then
		score = worldDist + (dist2d * 0.15)
	elseif priority == "Health" then
		score = hp + (dist2d * 0.2) + (worldDist * 0.01)
	else
		-- Crosshair (default): closest to crosshair, then distance
		score = dist2d + (worldDist * 0.01)
	end

	-- slight bonus to current target for stability
	if Config.StickyAim and State.Target == plr then
		score = score * 0.85
	end

	return score, sp, pos, worldDist
end

local function pickTarget()
	local aimPoint = getAimPoint()
	local bestPlr, bestPart, bestScore, best2d, bestPos = nil, nil, math.huge, nil, nil

	-- sticky target: keep if still valid and inside looser gate
	if Config.StickyAim and State.Target and State.Target.Parent then
		local ok, _char, part = validTarget(State.Target)
		if ok then
			local score, sp, pos = getTargetScore(State.Target, part, aimPoint)
			if score then
				local gate = (Config.FovRadius or 140) * (Config.StickyRadiusMultiplier or 1.25)
				if (sp - aimPoint).Magnitude <= gate then
					return State.Target, part, sp, pos
				end
			end
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		local ok, _char, part = validTarget(plr)
		if ok then
			local score, sp, pos = getTargetScore(plr, part, aimPoint)
			if score and score < bestScore then
				bestScore = score
				bestPlr = plr
				bestPart = part
				best2d = sp
				bestPos = pos
			end
		end
	end

	return bestPlr, bestPart, best2d, bestPos
end
-- ====== AIM APPLY (fix: no up-drift, no sens death, sticks to selected part) ======
local function isAimingActive()

	if not Config.AimbotEnabled then return false end
	if Config.RequireAimKey and not State.AimHeld then return false end
	return true
end

local function isSilentAimActive()
	if not Config.SilentAim then return false end
	if Config.SilentAimEnabled == false then return false end
	return State.TargetPart ~= nil and State.TargetPart.Parent ~= nil
end

local function isTargetingActive()
	if isAimingActive() then return true end
	if Config.SilentAim and Config.SilentAimEnabled ~= false then return true end
	if Config.Triggerbot then return true end
	return false
end

local function applyAntiRecoil()
	if not Config.AntiRecoilEnabled then return end
	if State.Destroyed then return end
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local shooting = State.Mouse1Held or (Config.AntiRecoilAllowTouch and State.TouchShootHeld)
	if not shooting then return end

	local strength = tonumber(Config.AntiRecoilStrength) or 0
	if strength == 0 then return end

	-- Paso fijo por frame (RenderStepped). Positivo baja la mira (compensa kick hacia arriba).
	local stepDeg = strength * 0.35
	if math.abs(stepDeg) < 0.001 then return end

	local cf = cam.CFrame
	local pitchDown = CFrame.Angles(math.rad(stepDeg), 0, 0)
	cam.CFrame = cf * pitchDown
end

local function aimCameraAt(worldPos)
	if not Config.UseCameraAim then return end
	local camPos = Camera.CFrame.Position
	local goal = CFrame.lookAt(camPos, worldPos)
	local mode = Config.AimMode

	-- optional distance-based smoothing (farther from crosshair = softer correction)
	local distFactor = 1
	local screenDist = 0
	if Config.AimSmoothingByDistance or mode == "Perfecto" then
		local sp = worldToScreen(worldPos)
		local aimP = getAimPoint()
		screenDist = (sp - aimP).Magnitude
		local fov = math.max(20, tonumber(Config.FovRadius) or 140)
		distFactor = math.clamp(1 - (screenDist / (fov * 1.5)), 0.35, 1)
	end

	if mode == "God" then
		-- hard lock to selected part (sticks strongest)
		Camera.CFrame = goal
	elseif mode == "Duro" then
		-- strong lock but still smooth (no sens/mouse writes)
		local alpha = math.clamp((Config.DuroStrength or 0.65) * distFactor, 0.05, 1)
		Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
	elseif mode == "VisibleCerca" then
		local alpha = math.clamp((Config.VisibleStrength or 0.55) * distFactor, 0.05, 1)
		Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
	elseif mode == "Perfecto" then
		-- Perfecto: duro cerca, suave lejos (menos shake, se siente pegado)
		local fov = math.max(20, tonumber(Config.FovRadius) or 140)
		local near = math.clamp(1 - (screenDist / math.max(40, fov * 0.45)), 0, 1)
		local alpha = (0.18 + (0.82 * near)) * distFactor
		alpha = math.clamp(alpha, 0.08, 1)
		Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
	else
		-- Suave
		local alpha = math.clamp((Config.Smoothness or 0.18) * distFactor, 0.01, 1)
		Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
	end
end
local function aimMouseAt(screenPos)
	if not Config.UseMouseMove then return end
	if not HAS_MOUSEMOVE or type(mousemoverel) ~= "function" then return end
	local mouse = UIS:GetMouseLocation()
	local dx = (screenPos.X - mouse.X) * (Config.MouseMoveScale or 0.35)
	local dy = (screenPos.Y - mouse.Y) * (Config.MouseMoveScale or 0.35)
	-- deadzone to avoid jitter / stuck micro-corrections
	if math.abs(dx) < 1 and math.abs(dy) < 1 then return end
	pcall(function() mousemoverel(dx, dy) end)
end

local function aimStep()
	if State.Destroyed then return end
	if not Camera or Camera.Parent == nil then
		Camera = Workspace.CurrentCamera
		if not Camera then return end
	end

	local aiming = isAimingActive()
	local targeting = isTargetingActive()
	local t0 = now()
	if (t0 - State.LastScan) >= Config.ScanInterval then
		State.LastScan = t0

		local locked = false
		if Config.LockTargetWhileAiming and targeting and State.Target and State.Target.Parent then
			local ok, _char, part = validTarget(State.Target)
			if ok and part then
				local pred = predictPos(part)
				local sp2, onScreen2, depth2 = worldToScreen(pred)
				if onScreen2 and depth2 > 0 then
					local d2 = (sp2 - getAimPoint()).Magnitude
					local gate = (Config.FovRadius or 140) * (Config.StickyRadiusMultiplier or 1.25)
					if d2 <= gate then
						State.TargetPart = part
						State.AimPoint2D = sp2
						State.AimWorldPos = pred
						locked = true
					end
				end
			end
		end

		if not locked then
			local plr, part, sp, pos = pickTarget()
			State.Target = plr
			State.TargetPart = part
			State.AimPoint2D = sp
			State.AimWorldPos = pos
		end
	end

	Draw.Update()

	-- Silent/triggerbot pueden usar target sin mover camara
	if not aiming then
		applyAimMouseBehavior(false)
		pcall(applyAntiRecoil)
		-- mantener target para silent/triggerbot si targeting activo
		if not targeting then
			State.Target, State.TargetPart, State.AimPoint2D, State.AimWorldPos = nil,nil,nil,nil
		end
		return
	end

	local target = State.Target
	local part = State.TargetPart
	if not target or not part or not part.Parent then
		applyAimMouseBehavior(false)
		pcall(applyAntiRecoil)
		return
	end
	if not validTarget(target) then
		State.Target, State.TargetPart, State.AimPoint2D, State.AimWorldPos = nil,nil,nil,nil
		applyAimMouseBehavior(false)
		pcall(applyAntiRecoil)
		return
	end

	-- always refresh part to selected mode (Head/Body/Nearest) so it "sticks" to chosen part
	local freshPart = select(3, validTarget(target))
	if freshPart then part = freshPart; State.TargetPart = freshPart end

	local worldPos = predictPos(part)
	State.AimWorldPos = worldPos
	local sp, onScreen = worldToScreen(worldPos)
	State.AimPoint2D = sp

	-- deadzone: if already on point, do not keep micro-adjusting (stuck/shake feeling)
	local aimPoint = getAimPoint()
	local dist2d = (sp - aimPoint).Magnitude
	local inDeadzone = onScreen and dist2d <= (Config.DeadzoneRadius or 0)

	applyAimMouseBehavior(true)

	if not inDeadzone then
		aimCameraAt(worldPos)
		if onScreen then aimMouseAt(sp) end
	end

	-- anti-recoil: compensa el kick hacia arriba mientras disparas (MB1)
	pcall(applyAntiRecoil)
end
-- ====== HOOK (only if real support exists) ======
local function getAimRayOrigin()
	local cam = Workspace.CurrentCamera
	if not cam then return Vector3.new(0,0,0) end
	return cam.CFrame.Position
end

local function installHook()
	if not (HAS_HOOKMM and HAS_GETNAMECALL and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function") then
		Config.Mode = "CAMLOCK"
		Config.HookSupported = false
		return false
	end
	if State.HookInstalled then return true end

	local ok, old = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", protectFn(function(self, ...)
			local method = getnamecallmethod()
			if not State.Destroyed and isSilentAimActive() and State.TargetPart and State.TargetPart.Parent then
				if method == "Raycast" and self == Workspace then
					local args = {...}
					local origin = args[1]
					local dir = args[2]
					if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" then
						local aimPos = predictPos(State.TargetPart)
						local newDir = (aimPos - origin)
						args[2] = newDir
						return oldNamecall(self, table.unpack(args))
					end
				elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist") and self == Workspace then
					local args = {...}
					local ray = args[1]
					if typeof(ray) == "Ray" then
						local aimPos = predictPos(State.TargetPart)
						local origin = ray.Origin
						args[1] = Ray.new(origin, (aimPos - origin))
						return oldNamecall(self, table.unpack(args))
					end
				elseif (method == "ScreenPointToRay" or method == "ViewportPointToRay") and self == Camera then
					local aimPos = predictPos(State.TargetPart)
					local origin = Camera.CFrame.Position
					return Ray.new(origin, (aimPos - origin).Unit * 1000)
				end
			end
			return oldNamecall(self, ...)
		end))
		return oldNamecall
	end)

	if ok then
		State.OldNamecall = old
		State.HookInstalled = true
		Config.Mode = "HOOK"
		Config.HookSupported = true
		return true
	end

	Config.Mode = "CAMLOCK"
	Config.HookSupported = false
	return false
end
-- ====== INPUT / LOOP ======
local function togglePanel()
	setPanelOpen(not Config.Open)
end

local function toggleAimbot()
	toggleAimEnabled()
end

local function onInputBegan(input, gp)
	-- track mouse1 for anti-recoil (ignore GUI clicks)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and not gp then
		State.Mouse1Held = true
	end
	-- optional mobile/touch recoil trigger (OFF by default; can false-trigger on camera drag)
	if Config.AntiRecoilAllowTouch and input.UserInputType == Enum.UserInputType.Touch and not gp then
		State.TouchShootHeld = true
	end
	if input.UserInputType == Config.AimHoldKey then
		State.AimHeld = true
	end
	if gp then
		-- still allow panel toggle even if gp in some cases? no, respect gp for typing
		return
	end
	if input.KeyCode == Config.PanelToggleKey then
		togglePanel()
	elseif input.KeyCode == Config.AimbotToggleKey then
		toggleAimbot()
	elseif input.KeyCode == Config.AimToggleKey and Config.UseToggleKey then
		toggleAimbot() -- Q toggle
	elseif input.KeyCode == Config.StreamerModeKey then
		Config.StreamerMode = not Config.StreamerMode
		applyStreamerMode()
		refreshStatus()
		notify("Streamer Mode: " .. (Config.StreamerMode and "ON" or "OFF"))
	end
end

local function onInputEnded(input, _gp)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		State.Mouse1Held = false
	end
	if input.UserInputType == Enum.UserInputType.Touch then
		State.TouchShootHeld = false
	end
	if input.UserInputType == Config.AimHoldKey then
		State.AimHeld = false
		if Config.RequireAimKey then
			pcall(function() restoreMouse(true) end)
		end
	end
end

local function bindLoop()
	-- aim after camera (fix fighting / stuck feel)
	pcall(function() RunService:UnbindFromRenderStep(aimBindName) end)
	RunService:BindToRenderStep(aimBindName, Enum.RenderPriority.Camera.Value + 1, function()
		pcall(aimStep)
	end)
end

local function connectSignals()
	State.Connections[#State.Connections+1] = UIS.InputBegan:Connect(onInputBegan)
	State.Connections[#State.Connections+1] = UIS.InputEnded:Connect(onInputEnded)

	State.Connections[#State.Connections+1] = RunService.RenderStepped:Connect(function()
		if State.Destroyed then return end
		local t = now()
		pcall(updateCombatMovement)
		pcall(updateCombatAutomation)
		if (t - State.LastEsp) >= Config.EspUpdateInterval then
			State.LastEsp = t
			pcall(updateEsp)
			pcall(renderInventoryPanel)
			pcall(refreshStatus)
			if updateHud then pcall(updateHud) end
		end
		pcall(cleanupTracers)
	end)

	State.Connections[#State.Connections+1] = Players.PlayerRemoving:Connect(function(plr)
		clearEspForPlayer(plr)
		if State.Target == plr then
			State.Target, State.TargetPart, State.AimPoint2D, State.AimWorldPos = nil,nil,nil,nil
		end
	end)

	State.Connections[#State.Connections+1] = LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.5)
		
	end)

	-- tracer hook from tool activation (best-effort)
	local function hookTool(tool)
		if not tool or not tool:IsA("Tool") then return end
		State.Connections[#State.Connections+1] = tool.Activated:Connect(function()
			if not Config.TracersEnabled then return end
			local from = (Camera and Camera.CFrame.Position) or Vector3.new(0,0,0)
			local to = State.AimWorldPos
			if not to and State.TargetPart and State.TargetPart.Parent then
				to = predictPos(State.TargetPart)
			end
			if to then makeTracer(from, to) end
		end)
	end

	local function hookChar(char)
		if not char then return end
		for _, obj in ipairs(char:GetChildren()) do hookTool(obj) end
		State.Connections[#State.Connections+1] = char.ChildAdded:Connect(hookTool)
	end

	if LocalPlayer.Character then hookChar(LocalPlayer.Character) end
	State.Connections[#State.Connections+1] = LocalPlayer.CharacterAdded:Connect(hookChar)
end
-- ====== DESTROY / INIT ======
function Config.Destroy()
	State.Destroyed = true
	pcall(function() if disableFly then disableFly() end end)
	pcall(function() applyOptimizer("Off") end)
	pcall(function() setBlurEnabled(false) end)
	pcall(function() RunService:UnbindFromRenderStep(aimBindName) end)
	for _,c in ipairs(State.Connections) do safeDisconnect(c) end
	State.Connections = {}

	for _,t in ipairs(State.Tracers) do clearTracer(t) end
	State.Tracers = {}

	for plr,_ in pairs(State.Esp) do clearEspForPlayer(plr) end
	State.Esp = {}

	Draw.Destroy()
	destroyGui()
	pcall(function() restoreMouse(true) end)

	-- note: hookmetamethod hook cannot be safely unhooked in most executors; we guard with State.Destroyed
	State.HookInstalled = false
end

local function init()
	Config.Destroy() -- clean previous
	State.Destroyed = false
	State.Connections = {}
	State.Tracers = {}
	State.Esp = {}
	State.Target = nil
	State.TargetPart = nil
	State.AimPoint2D = nil
	State.AimWorldPos = nil
	State.LastScan = 0
	State.LastEsp = 0
	State.AimHeld = false
	State.InventorySignature = nil

	-- Emergency repair only if an older broken script left sens at 0 (no MouseBehavior touch).
	pcall(captureSensitivity)
	pcall(repairSensitivityIfZero)


	local guiOk = buildGui()
	State.GuiOk = guiOk
	if not guiOk then
		warn("[ObsidianSilent] Panel no disponible (GUI parent protegido). El script sigue corriendo con hotkeys.")
	end

	Draw.Init()
	installHook() -- only real hook APIs
	bindLoop()
	connectSignals()
	refreshStatus()

	print("[KyrozHub] Loaded. Mode=" .. statusMode() .. " | Q toggle aim | RightShift panel | HookSupported=" .. tostring(Config.HookSupported))
end

init()

return Config









































