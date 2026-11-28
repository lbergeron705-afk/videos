--[[
	HOLD THE GATE: LIVE
	Put this Script in ServerScriptService.
	Viewers comment their Roblox username on your TikTok LIVE -> their avatar joins the army
	pushing the gate shut. Likes / follows / gifts give push power. Gifts move you to the front,
	99+ coins makes you a GIANT. Humans seal the gate -> Titan levels up. Titan breaks it -> rebuild.

	Needs the bridge program (bridge.py) running on this PC at http://localhost:8787
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

---------------------------------------------------------------- settings
local BRIDGE_URL = "http://localhost:8787/poll"
local MAX_VISIBLE = 48      -- avatars on screen at once (top pushers get the spots)
local COLS = 8
local SPACING_X = 5.6
local SPACING_Z = 6.5
local GATE_HALF = 30        -- each door is this wide
local GATE_H = 52
local GIANT_COINS = 99

Players.CharacterAutoLoads = false

---------------------------------------------------------------- world
for _, n in ipairs({ "Baseplate", "SpawnLocation" }) do
	local o = workspace:FindFirstChild(n)
	if o then o:Destroy() end
end

local world = Instance.new("Folder")
world.Name = "HoldTheGate"
world.Parent = workspace
local crowdFolder = Instance.new("Folder")
crowdFolder.Name = "Army"
crowdFolder.Parent = world

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		if k ~= "Parent" then p[k] = v end
	end
	p.Parent = props.Parent or world
	return p
end

local STONE = Color3.fromRGB(58, 52, 50)
part({ Name = "Ground", Size = Vector3.new(420, 4, 420), CFrame = CFrame.new(0, -2, 0), Material = Enum.Material.Slate, Color = Color3.fromRGB(42, 37, 35) })
local HAS_MAP = workspace:FindFirstChild("CastleMap") ~= nil
if not HAS_MAP then part({ Name = "WallL", Size = Vector3.new(140, GATE_H + 4, 10), CFrame = CFrame.new(-GATE_HALF - 74, (GATE_H + 4) / 2, 0), Material = Enum.Material.Cobblestone, Color = STONE })
part({ Name = "WallR", Size = Vector3.new(140, GATE_H + 4, 10), CFrame = CFrame.new(GATE_HALF + 74, (GATE_H + 4) / 2, 0), Material = Enum.Material.Cobblestone, Color = STONE }) end
part({ Name = "PillarL", Size = Vector3.new(6, GATE_H + 20, 12), CFrame = CFrame.new(-GATE_HALF - 3, (GATE_H + 20) / 2, 0), Material = Enum.Material.Granite, Color = Color3.fromRGB(70, 62, 58) })
part({ Name = "PillarR", Size = Vector3.new(6, GATE_H + 20, 12), CFrame = CFrame.new(GATE_HALF + 3, (GATE_H + 20) / 2, 0), Material = Enum.Material.Granite, Color = Color3.fromRGB(70, 62, 58) })
part({ Name = "Lintel", Size = Vector3.new(GATE_HALF * 2 + 12, 9, 13), CFrame = CFrame.new(0, GATE_H + 4.5, 0), Material = Enum.Material.Granite, Color = Color3.fromRGB(70, 62, 58) })

-- torches
for _, x in ipairs({ -GATE_HALF - 3, GATE_HALF + 3 }) do
	local t = part({ Name = "Torch", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(x, 24, -7), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 120, 30) })
	local f = Instance.new("Fire")
	f.Size = 6
	f.Heat = 12
	f.Parent = t
	local l = Instance.new("PointLight")
	l.Color = Color3.fromRGB(255, 140, 60)
	l.Range = 40
	l.Brightness = 2
	l.Parent = t
end

-- battlements
for side = -1, 1, 2 do
	for i = 0, (HAS_MAP and -1 or 16) do
		local x = side * (GATE_HALF + 10 + i * 8)
		part({ Name = "Crenel", Size = Vector3.new(4, 5, 10), CFrame = CFrame.new(x, GATE_H + 6.5, 0), Material = Enum.Material.Cobblestone, Color = STONE })
	end
	-- banners
	local banner = part({ Name = "Banner", Size = Vector3.new(9, 24, 0.4), CFrame = CFrame.new(side * (GATE_HALF + 16), GATE_H - 14, -5.3), Material = Enum.Material.Fabric, Color = Color3.fromRGB(130, 20, 25) })
	part({ Name = "BannerTrim", Size = Vector3.new(9.6, 1.2, 0.6), CFrame = banner.CFrame * CFrame.new(0, 12, 0), Material = Enum.Material.Metal, Color = Color3.fromRGB(200, 160, 60) })
	part({ Name = "Emblem", Size = Vector3.new(4, 4, 0.5), CFrame = banner.CFrame * CFrame.new(0, 3, -0.1) * CFrame.Angles(0, 0, math.rad(45)), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 190, 60) })
	-- braziers along the army
	for _, z in ipairs({ -12, -30, -48 }) do
		local base = part({ Name = "Brazier", Shape = Enum.PartType.Cylinder, Size = Vector3.new(5, 4, 4), CFrame = CFrame.new(side * 36, 2.5, z) * CFrame.Angles(0, 0, math.rad(90)), Material = Enum.Material.Metal, Color = Color3.fromRGB(40, 36, 34) })
		local coals = part({ Name = "Coals", Size = Vector3.new(3.4, 0.6, 3.4), CFrame = CFrame.new(side * 36, 5, z), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 90, 20) })
		local f = Instance.new("Fire")
		f.Size = 8
		f.Heat = 14
		f.Parent = coals
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 130, 50)
		l.Range = 28
		l.Brightness = 1.6
		l.Parent = coals
	end
end
-- rubble
local rng = Random.new(7)
for i = 1, 40 do
	local sz = rng:NextNumber(1.5, 5)
	part({ Name = "Rock", Size = Vector3.new(sz, sz * 0.7, sz), CFrame = CFrame.new(rng:NextNumber(-80, 80), sz * 0.25, rng:NextNumber(-90, -5)) * CFrame.Angles(rng:NextNumber(0, 1), rng:NextNumber(0, 6), rng:NextNumber(0, 1)), Material = Enum.Material.Slate, Color = Color3.fromRGB(70, 64, 60) })
end

local function door(name)
	local d = part({ Name = name, Size = Vector3.new(GATE_HALF, GATE_H, 3), Material = Enum.Material.CorrodedMetal, Color = Color3.fromRGB(60, 48, 40) })
	-- iron bands
	for i = 1, 4 do
		local band = part({ Name = "Band", Size = Vector3.new(GATE_HALF, 1.6, 3.4), Material = Enum.Material.Metal, Color = Color3.fromRGB(30, 28, 28), Parent = d, Anchored = false, CanCollide = false })
		band.CFrame = d.CFrame * CFrame.new(0, -GATE_H / 2 + i * GATE_H / 5, 0)
		local w = Instance.new("WeldConstraint")
		w.Part0 = d
		w.Part1 = band
		w.Parent = band
	end
	return d
end
local leftDoor = door("DoorL")
local rightDoor = door("DoorR")

local crack = part({ Name = "Crack", Size = Vector3.new(2, GATE_H, 1), CFrame = CFrame.new(0, GATE_H / 2, 3), Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 110, 30) })
local crackLight = Instance.new("PointLight")
crackLight.Color = Color3.fromRGB(255, 100, 40)
crackLight.Range = 30
crackLight.Parent = crack
local embers = Instance.new("ParticleEmitter")
embers.Color = ColorSequence.new(Color3.fromRGB(255, 150, 50), Color3.fromRGB(255, 50, 10))
embers.LightEmission = 1
embers.Size = NumberSequence.new(0.5, 0)
embers.Lifetime = NumberRange.new(2, 4)
embers.Speed = NumberRange.new(4, 10)
embers.SpreadAngle = Vector2.new(40, 40)
embers.EmissionDirection = Enum.NormalId.Front
embers.Parent = crack

-- lighting / mood
Lighting.ClockTime = 20
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(110, 80, 75)
Lighting.OutdoorAmbient = Color3.fromRGB(130, 90, 80)
Lighting.GlobalShadows = true
for _, c in ipairs(Lighting:GetChildren()) do
	if c:IsA("Atmosphere") or c:IsA("BloomEffect") or c:IsA("ColorCorrectionEffect") then c:Destroy() end
end
for _, c in ipairs(Lighting:GetChildren()) do
	if c:IsA("Sky") then c:Destroy() end
end
local sky = Instance.new("Sky")
sky.CelestialBodiesShown = false
sky.StarCount = 3000
sky.Parent = Lighting
local atm = Instance.new("Atmosphere")
atm.Density = 0.05
atm.Color = Color3.fromRGB(130, 70, 55)
atm.Decay = Color3.fromRGB(70, 25, 20)
atm.Haze = 1
atm.Glare = 0
atm.Parent = Lighting
local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.25
bloom.Size = 8
bloom.Threshold = 2.5
bloom.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Contrast = 0.15
cc.Saturation = 0.1
cc.Parent = Lighting

---------------------------------------------------------------- rigs
local function prepRig(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	if hum then
		local an = hum:FindFirstChildOfClass("Animator")
		if an then an:Destroy() end
	end
	model:SetAttribute("Mode", "push")
	model:SetAttribute("Phase", math.random() * 6.28)
	local root = model:FindFirstChild("HumanoidRootPart")
	if root then
		root.Anchored = true
		model.PrimaryPart = root
	end
	-- arms forward = pushing pose (R15)
	for _, n in ipairs({ "RightShoulder", "LeftShoulder" }) do
		local m = model:FindFirstChild(n, true)
		if m and m:IsA("Motor6D") then
			m.C0 = m.C0 * CFrame.Angles(math.rad(95), 0, 0)
		end
	end
end

local function groundOffset(model)
	model:PivotTo(CFrame.new(0, 500, 0))
	local low = math.huge
	for _, d in ipairs(model:GetChildren()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			local cf, sz = d.CFrame, d.Size
			local half = math.abs(cf.RightVector.Y) * sz.X / 2 + math.abs(cf.UpVector.Y) * sz.Y / 2 + math.abs(cf.LookVector.Y) * sz.Z / 2
			low = math.min(low, cf.Position.Y - half)
		end
	end
	if low == math.huge then
		local cf, size = model:GetBoundingBox()
		low = cf.Position.Y - size.Y / 2
	end
	return 500 - low
end

local function randomDescription()
	local d = Instance.new("HumanoidDescription")
	local skin = Color3.fromHSV(0.07, 0.35 + math.random() * 0.3, 0.45 + math.random() * 0.5)
	local shirt = Color3.fromHSV(math.random(), 0.6, 0.75)
	local pants = Color3.fromHSV(math.random(), 0.4, 0.35)
	d.HeadColor = skin
	d.LeftArmColor = skin
	d.RightArmColor = skin
	d.TorsoColor = shirt
	d.LeftLegColor = pants
	d.RightLegColor = pants
	return d
end

local function makeRig(userId)
	local ok, model = false, nil
	if userId then
		ok, model = pcall(function()
			return Players:CreateHumanoidModelFromUserId(userId)
		end)
	end
	if not ok or not model then
		ok, model = pcall(function()
			return Players:CreateHumanoidModelFromDescription(randomDescription(), Enum.HumanoidRigType.R15)
		end)
	end
	if not ok then return nil end
	prepRig(model)
	return model
end

local function addTag(model, text, color)
	local head = model:FindFirstChild("Head")
	if not head then return nil end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Tag"
	bb.Size = UDim2.fromOffset(150, 26) -- in studs, so far-away tags shrink
	bb.StudsOffsetWorldSpace = Vector3.new(0, 2.6 * model:GetScale(), 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 160
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextColor3 = color or Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0
	t.Text = text
	t.Parent = bb
	bb.Parent = head
	return t
end

---------------------------------------------------------------- titan
local level = 1
local titan, titanOffset, titanTag

local ServerStorage = game:GetService("ServerStorage")
local TEMPLATE = workspace:FindFirstChild("TitanModel") or ServerStorage:FindFirstChild("TitanModel")
if TEMPLATE and TEMPLATE.Parent == workspace then TEMPLATE.Parent = ServerStorage end

local TITAN_YAW = (TEMPLATE and TEMPLATE:GetAttribute("Yaw")) or 0

local function aabb(list)
	local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in ipairs(list) do
		local cf, sz = p.CFrame, p.Size
		local ext = Vector3.new(
			math.abs(cf.RightVector.X) * sz.X + math.abs(cf.UpVector.X) * sz.Y + math.abs(cf.LookVector.X) * sz.Z,
			math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z,
			math.abs(cf.RightVector.Z) * sz.X + math.abs(cf.UpVector.Z) * sz.Y + math.abs(cf.LookVector.Z) * sz.Z
		) / 2
		mn = mn:Min(cf.Position - ext)
		mx = mx:Max(cf.Position + ext)
	end
	return mn, mx
end
local function partsOf(inst)
	local t = {}
	if inst:IsA("BasePart") then table.insert(t, inst) end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") then table.insert(t, d) end
	end
	return t
end

local function buildFromTemplate()
	local m = TEMPLATE:Clone()
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Camera") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
	end
	m:PivotTo(CFrame.new(0, 300, 0) * CFrame.Angles(0, math.rad(TITAN_YAW), 0))
	local mn, mx = aabb(partsOf(m))
	m:ScaleTo(m:GetScale() * (80 + math.min(level, 10) * 3) / (mx.Y - mn.Y))
	local all = partsOf(m)
	mn, mx = aabb(all)
	local H, W = mx.Y - mn.Y, mx.X - mn.X
	local cx, cz = (mn.X + mx.X) / 2, (mn.Z + mx.Z) / 2
	local hipY = mn.Y + 0.42 * H
	for _, p in ipairs(all) do
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
	end
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 2)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CFrame = CFrame.new(cx, hipY, cz)
	root.Parent = m
	m.PrimaryPart = root

	local function mainOf(list)
		local best, bv = nil, -1
		for _, p in ipairs(list) do
			local v = p.Size.X * p.Size.Y * p.Size.Z
			if v > bv then best, bv = p, v end
		end
		for _, p in ipairs(list) do
			if p ~= best then
				local w = Instance.new("WeldConstraint")
				w.Part0 = best
				w.Part1 = p
				w.Parent = p
			end
		end
		return best
	end
	local function motor(name, p0, p1, jcf, extra)
		local j = Instance.new("Motor6D")
		j.Name = name
		j.Part0 = p0
		j.Part1 = p1
		j.C0 = p0.CFrame:Inverse() * jcf * (extra or CFrame.new())
		j.C1 = p1.CFrame:Inverse() * jcf
		j.Parent = p1
	end

	local groups = {}
	local subs = {}
	for _, c in ipairs(m:GetChildren()) do
		if c ~= root and #partsOf(c) > 0 then table.insert(subs, c) end
	end
	for _, c in ipairs(subs) do
		local list = partsOf(c)
		local a, b = aabb(list)
		local ctr = (a + b) / 2
		local ry, rx = (ctr.Y - mn.Y) / H, (ctr.X - cx) / W
		local kind
		if ry > 0.78 and math.abs(rx) < 0.2 then kind = "head"
		elseif math.abs(rx) > 0.2 and ry > 0.35 then kind = "arm"
		elseif ry < 0.45 then kind = "leg"
		else kind = "torso" end
		table.insert(groups, { kind = kind, list = list, a = a, b = b, ctr = ctr, side = rx >= 0 and "Right" or "Left" })
	end
	local torso
	for _, g in ipairs(groups) do
		if g.kind == "torso" then
			if not torso then
				torso = mainOf(g.list)
				motor("Waist", root, torso, CFrame.new(cx, hipY, cz))
			else
				local main = mainOf(g.list)
				local w = Instance.new("WeldConstraint")
				w.Part0 = torso
				w.Part1 = main
				w.Parent = main
			end
		end
	end
	torso = torso or root
	for _, g in ipairs(groups) do
		local main
		if g.kind ~= "torso" then main = mainOf(g.list) end
		if g.kind == "head" then
			motor("Neck", torso, main, CFrame.new(g.ctr.X, g.a.Y, cz))
		elseif g.kind == "arm" then
			local h = g.b.Y - g.a.Y
			motor(g.side .. "Shoulder", torso, main, CFrame.new(g.ctr.X, g.b.Y - 0.12 * h, cz), CFrame.Angles(math.rad(12), 0, 0))
		elseif g.kind == "leg" then
			motor(g.side .. "Hip", root, main, CFrame.new(g.ctr.X, g.b.Y, cz))
		end
	end
	titanOffset = hipY - mn.Y
	return m, H
end

local function buildTitan()
	if titan then titan:Destroy() end
	if TEMPLATE then
		local ok, m, H = pcall(buildFromTemplate)
		if ok and m then
			m.Name = "Titan"
			m:SetAttribute("Mode", "push")
			m:SetAttribute("Phase", 0)
			m.Parent = world
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.new(40, 0, 7, 0)
			bb.StudsOffsetWorldSpace = Vector3.new(0, H * 0.62, 0)
			bb.AlwaysOnTop = true
			bb.LightInfluence = 0
			bb.MaxDistance = 2000
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromScale(1, 1)
			t.Font = Enum.Font.GothamBlack
			t.TextScaled = true
			t.TextColor3 = Color3.fromRGB(255, 80, 60)
			t.TextStrokeTransparency = 0
			t.Parent = bb
			bb.Parent = m.PrimaryPart
			titanTag = t
			titan = m
			return
		else
			warn("Titan template failed, using built-in titan: ", m)
		end
	end
	local K = 1.8 + math.min(level, 10) * 0.07
	local m = Instance.new("Model")
	m.Name = "Titan"
	local ROCK = Color3.fromRGB(62, 54, 52)
	local LAVA = Color3.fromRGB(255, 95, 25)
	local function bp(name, size, color, mat)
		local q = Instance.new("Part")
		q.Name = name
		q.Size = size * K
		q.Color = color or ROCK
		q.Material = mat or Enum.Material.Basalt
		q.CanCollide = false
		q.CanQuery = false
		q.CanTouch = false
		q.Massless = true
		q.TopSurface = Enum.SurfaceType.Smooth
		q.BottomSurface = Enum.SurfaceType.Smooth
		q.Parent = m
		return q
	end
	local function joint(name, p0, p1, c0, c1)
		local j = Instance.new("Motor6D")
		j.Name = name
		j.Part0 = p0
		j.Part1 = p1
		j.C0 = c0
		j.C1 = c1
		j.Parent = p1
		p1.CFrame = p0.CFrame * c0 * c1:Inverse()
		return j
	end
	local function glow(parent, size, offset)
		local g = Instance.new("Part")
		g.Name = "Lava"
		g.Size = size * K
		g.Color = LAVA
		g.Material = Enum.Material.Neon
		g.CanCollide = false
		g.CanQuery = false
		g.Massless = true
		g.CFrame = parent.CFrame * offset
		local w = Instance.new("WeldConstraint")
		w.Part0 = parent
		w.Part1 = g
		w.Parent = g
		g.Parent = m
		return g
	end
	local V = Vector3.new
	local root = bp("HumanoidRootPart", V(2, 2, 2))
	root.Transparency = 1
	root.Anchored = true
	root.CFrame = CFrame.new(0, 24 * K, 0)
	m.PrimaryPart = root
	local torso = bp("UpperTorso", V(15, 15, 8))
	joint("Waist", root, torso, CFrame.new(), CFrame.new(0, -7.5 * K, 0))
	local head = bp("Head", V(8, 8, 8))
	joint("Neck", torso, head, CFrame.new(0, 7.5 * K, 0), CFrame.new(0, -4 * K, 0))
	-- shoulder pads
	for side = -1, 1, 2 do
		local nm = side < 0 and "Left" or "Right"
		local ua = bp(nm .. "UpperArm", V(5, 11, 5))
		joint(nm .. "Shoulder", torso, ua, CFrame.new(side * 10 * K, 5 * K, 0) * CFrame.Angles(math.rad(95), 0, 0), CFrame.new(0, 4.5 * K, 0))
		local la = bp(nm .. "LowerArm", V(5.5, 11, 5.5))
		joint(nm .. "Elbow", ua, la, CFrame.new(0, -5.5 * K, 0), CFrame.new(0, 5.5 * K, 0))
		local fist = bp(nm .. "Hand", V(7, 5, 7))
		local wj = Instance.new("WeldConstraint")
		fist.CFrame = la.CFrame * CFrame.new(0, -7 * K, 0)
		wj.Part0 = la
		wj.Part1 = fist
		wj.Parent = fist
		local ul = bp(nm .. "UpperLeg", V(6, 12, 6))
		joint(nm .. "Hip", root, ul, CFrame.new(side * 4 * K, 0, 0), CFrame.new(0, 6 * K, 0))
		local ll = bp(nm .. "LowerLeg", V(6.5, 12, 6.5))
		joint(nm .. "Knee", ul, ll, CFrame.new(0, -6 * K, 0), CFrame.new(0, 6 * K, 0))
		local pad = bp(nm .. "Pad", V(8, 4, 8))
		pad.CFrame = torso.CFrame * CFrame.new(side * 10 * K, 7.5 * K, 0)
		local pw = Instance.new("WeldConstraint")
		pw.Part0 = torso
		pw.Part1 = pad
		pw.Parent = pad
		-- lava veins
		glow(ua, V(0.6, 9, 0.6), CFrame.new(0, 0, -2.4 * K))
		glow(ll, V(0.6, 10, 0.6), CFrame.new(0, 0, -3 * K))
		-- eyes
		glow(head, V(2, 0.9, 0.4), CFrame.new(side * 1.8 * K, 0.8 * K, -4 * K))
	end
	-- chest cracks + mouth
	glow(torso, V(0.8, 12, 0.4), CFrame.new(0, 0, -4 * K) * CFrame.Angles(0, 0, math.rad(20)))
	glow(torso, V(0.8, 7, 0.4), CFrame.new(-3 * K, 2 * K, -4 * K) * CFrame.Angles(0, 0, math.rad(-35)))
	glow(torso, V(0.8, 6, 0.4), CFrame.new(3.5 * K, -3 * K, -4 * K) * CFrame.Angles(0, 0, math.rad(50)))
	glow(head, V(4, 0.6, 0.4), CFrame.new(0, -2 * K, -4 * K))
	local light = Instance.new("PointLight")
	light.Color = LAVA
	light.Range = 30
	light.Brightness = 1.2
	light.Parent = torso
	m:SetAttribute("Mode", "push")
	m:SetAttribute("Phase", 0)
	titanOffset = 24 * K
	m.Parent = world
	titanTag = addTag(m, "TITAN KING  LV " .. level, Color3.fromRGB(255, 80, 60))
	if titanTag then
		titanTag.Parent.Size = UDim2.new(40, 0, 7, 0)
		titanTag.Parent.StudsOffsetWorldSpace = Vector3.new(0, 8 * K, 0)
	end
	titan = m
end
buildTitan()

---------------------------------------------------------------- game state
local people = {}      -- key -> person
local slotsOf = {}
local peopleCount = 0
local breach = 0.3     -- 0 = gate sealed (humans win), 1 = gate broken (titan wins)
local surge = 0
local roarUntil, nextRoar = 0, os.clock() + 50
local paused = false
local bridgeOnline = false
local feed = {}
local guis = {}

local RANKS = {
	{ 0, "RECRUIT", Color3.fromRGB(230, 230, 230) },
	{ 8, "SOLDIER", Color3.fromRGB(140, 220, 120) },
	{ 30, "CAPTAIN", Color3.fromRGB(90, 180, 255) },
	{ 90, "COMMANDER", Color3.fromRGB(200, 120, 255) },
	{ 200, "GENERAL", Color3.fromRGB(255, 200, 60) },
}
local LEVEL_XP = { 0, 1, 5, 15, 30, 60, 99, 200, 500 }
local LEVEL_COLORS = {
	Color3.fromRGB(235, 235, 235), Color3.fromRGB(140, 230, 120), Color3.fromRGB(90, 190, 255),
	Color3.fromRGB(170, 120, 255), Color3.fromRGB(255, 120, 220), Color3.fromRGB(255, 160, 60),
	Color3.fromRGB(255, 215, 70), Color3.fromRGB(255, 80, 60), Color3.fromRGB(120, 255, 255),
}
local function levelFor(xp)
	local lv = 1
	for i, need in ipairs(LEVEL_XP) do
		if xp >= need then lv = i end
	end
	return lv
end
local function scaleFor(lv)
	return 1 + (lv - 1) * 0.16
end

local function rankOf(power)
	local r = RANKS[1]
	for _, x in ipairs(RANKS) do
		if power >= x[1] then r = x end
	end
	return r
end

local function setMode(p, mode, seconds)
	if p.model then p.model:SetAttribute("Mode", mode) end
	p.modeUntil = os.clock() + (seconds or 0)
	p.mode = mode
end

local focusQueue = {}
local function focus(p, why)
	for _, q in ipairs(focusQueue) do
		if q.p == p then return end
	end
	table.insert(focusQueue, { p = p, why = why })
end

local function pushFeed(s)
	table.insert(feed, s)
	while #feed > 4 do table.remove(feed, 1) end
end

local announceToken = 0
local function announce(text, color)
	announceToken += 1
	local my = announceToken
	for _, ui in pairs(guis) do
		ui.announce.Text = text
		ui.announce.TextColor3 = color or Color3.fromRGB(255, 210, 60)
		ui.announce.TextTransparency = 0
		ui.announce.TextStrokeTransparency = 0
	end
	task.delay(2.8, function()
		if my ~= announceToken then return end
		for _, ui in pairs(guis) do
			local ti = TweenInfo.new(0.6)
			TweenService:Create(ui.announce, ti, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end

local function shake(amount)
	workspace:SetAttribute("Shake", math.max(workspace:GetAttribute("Shake") or 0, amount))
end

local function validName(s)
	return s ~= nil and #s >= 3 and #s <= 20 and s:match("^[%w_]+$") ~= nil
end

local function getPerson(ev)
	local key = tostring(ev.user or ev.nick or "viewer")
	local p = people[key]
	if not p then
		p = {
			key = key,
			nick = tostring(ev.nick or key),
			roblox = nil,
			power = 1,
			gifted = 0,
			level = 1,
			joined = os.clock(),
			phase = math.random() * 6.28,
		}
		people[key] = p
		peopleCount += 1
		pushFeed(p.nick .. " joined the army")
	end
	return p
end

local function removeModel(p)
	if p.model then p.model:Destroy() end
	p.model, p.tag, p.pos, p.loading = nil, nil, nil, nil
end

local function checkLevelUp(p)
	local lv = levelFor(p.gifted)
	if lv > p.level then
		p.level = lv
		p.giant = lv >= 7
		removeModel(p) -- respawns bigger with new aura
		announce(("%s reached LV %d!"):format(p.nick, lv), LEVEL_COLORS[lv])
		focus(p, "LEVEL UP")
	end
end

local function handleEvent(ev)
	local t = ev.type
	if t == "comment" then
		local text = tostring(ev.text or "")
		local single = text:match("^%s*@?([%w_]+)%s*$") -- one word = treat as Roblox username
		local isNew = people[tostring(ev.user or ev.nick or "viewer")] == nil
		local p = getPerson(ev)
		if validName(single) and (isNew or not p.roblox) then
			p.roblox = single
			removeModel(p) -- (re)load with their real avatar
		end
		surge += 1
	elseif t == "like" then
		local p = getPerson(ev)
		local n = tonumber(ev.count) or 1
		surge += n * 0.5
		p.power += n * 0.2
	elseif t == "gift" then
		local p = getPerson(ev)
		local total = (tonumber(ev.diamonds) or 1) * (tonumber(ev.count) or 1)
		p.gifted += total
		p.power += total * 2
		surge += math.min(total * 0.6, 80)
		local count = tonumber(ev.count) or 1
		announce(("%s sent %s%s!"):format(p.nick, count > 1 and (count .. "x ") or "", tostring(ev.gift or "a gift")))
		pushFeed(p.nick .. " +" .. total * 2 .. " PUSH")
		checkLevelUp(p)
		setMode(p, "dance", 6)
		if p.model then
			local root = p.model.PrimaryPart
			if root and not root:FindFirstChild("GiftSparkles") then
				local sp = Instance.new("Sparkles")
				sp.Name = "GiftSparkles"
				sp.SparkleColor = Color3.fromRGB(255, 215, 80)
				sp.Parent = root
			end
		end
	elseif t == "follow" then
		local p = getPerson(ev)
		p.power += 5
		surge += 5
		setMode(p, "dance", 4)
		pushFeed(p.nick .. " followed: +5 PUSH")
	elseif t == "share" then
		local p = getPerson(ev)
		p.power += 3
		surge += 3
		pushFeed(p.nick .. " shared: +3 PUSH")
	end
end

---------------------------------------------------------------- bridge polling
task.spawn(function()
	while true do
		local ok, res = pcall(function()
			return HttpService:GetAsync(BRIDGE_URL, true)
		end)
		if ok then
			bridgeOnline = true
			local ok2, events = pcall(function()
				return HttpService:JSONDecode(res)
			end)
			if ok2 and type(events) == "table" then
				for _, ev in ipairs(events) do
					local okE, err = pcall(handleEvent, ev)
					if not okE then warn("event error: ", err) end
				end
			end
		else
			if bridgeOnline then warn("Bridge offline: ", res) end
			bridgeOnline = false
		end
		task.wait(0.5)
	end
end)

---------------------------------------------------------------- avatar loading (one at a time)
local cardQueue = {}
local loadQueue = {}
task.spawn(function()
	while true do
		local p = table.remove(loadQueue, 1)
		if p and p.loading and not p.model then
			local userId
			if p.roblox then
				local ok, id = pcall(function()
					return Players:GetUserIdFromNameAsync(p.roblox)
				end)
				if ok then userId = id end
			end
			local m = makeRig(userId)
			if m and p.loading then
				m:ScaleTo(p.giant and 2.4 or scaleFor(p.level))
				m.Name = "P_" .. p.key
				p.offset = groundOffset(m)
				p.pos = Vector3.new(math.random(-20, 20), 0, -95)
				m.Parent = crowdFolder
				p.tag = addTag(m, p.nick, LEVEL_COLORS[p.level])
				if p.level >= 2 and m.PrimaryPart then
					local c = LEVEL_COLORS[p.level]
					local aura = Instance.new("ParticleEmitter")
					aura.Name = "Aura"
					aura.Color = ColorSequence.new(c)
					aura.LightEmission = 1
					aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6 * m:GetScale()), NumberSequenceKeypoint.new(1, 0) })
					aura.Transparency = NumberSequence.new(0.3, 1)
					aura.Lifetime = NumberRange.new(0.6, 1.2)
					aura.Rate = 6 + p.level * 6
					aura.Speed = NumberRange.new(2, 5)
					aura.SpreadAngle = Vector2.new(180, 180)
					aura.Parent = m.PrimaryPart
					local glow = Instance.new("PointLight")
					glow.Color = c
					glow.Range = 6 + p.level * 2
					glow.Brightness = 1.5
					glow.Parent = m.PrimaryPart
				end
				p.model = m
				setMode(p, "run", 30)
				if not p.carded then focus(p, "NEW RECRUIT") end
				if false and p.mode and p.modeUntil and os.clock() < p.modeUntil then m:SetAttribute("Mode", p.mode) end
				if not p.carded then
					p.carded = true
					local img = ""
					if userId then
						local okT, url = pcall(function()
							return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
						end)
						if okT then img = url end
					end
					table.insert(cardQueue, { nick = p.nick, roblox = userId and p.roblox or nil, img = img })
				end
			elseif m then
				m:Destroy()
			end
			p.loading = nil
			task.wait(0.25)
		else
			task.wait(0.1)
		end
	end
end)

---------------------------------------------------------------- UI
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function label(parent, props)
	local t = mk("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0,
		TextStrokeColor3 = Color3.new(0, 0, 0),
	}, parent)
	for k, v in pairs(props) do t[k] = v end
	return t
end

local BLUE = Color3.fromRGB(70, 160, 255)
local RED = Color3.fromRGB(255, 70, 60)
local GOLD = Color3.fromRGB(255, 210, 60)

local function buildGui(player)
	local pg = player:WaitForChild("PlayerGui")
	local sg = mk("ScreenGui", { Name = "HoldTheGateUI", ResetOnSpawn = false, IgnoreGuiInset = false }, pg)
	local ui = {}
	label(sg, { Size = UDim2.fromScale(0.9, 0.055), Position = UDim2.fromScale(0.05, 0.02), Text = "HOLD THE GATE", TextColor3 = GOLD })
	label(sg, { Size = UDim2.fromScale(0.9, 0.03), Position = UDim2.fromScale(0.05, 0.075), Text = "COMMENT YOUR ROBLOX USERNAME TO JOIN" })
	local barBg = mk("Frame", { Size = UDim2.fromScale(0.9, 0.035), Position = UDim2.fromScale(0.05, 0.115), BackgroundColor3 = Color3.fromRGB(170, 30, 30), BorderSizePixel = 0 }, sg)
	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, barBg)
	mk("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0) }, barBg)
	ui.fill = mk("Frame", { Size = UDim2.fromScale(0.7, 1), BackgroundColor3 = BLUE, BorderSizePixel = 0 }, barBg)
	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ui.fill)
	ui.barText = label(barBg, { Size = UDim2.fromScale(1, 0.8), Position = UDim2.fromScale(0, 0.1), Text = "", ZIndex = 3 })
	ui.left = label(sg, { Size = UDim2.fromScale(0.45, 0.026), Position = UDim2.fromScale(0.05, 0.155), Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = BLUE })
	ui.right = label(sg, { Size = UDim2.fromScale(0.45, 0.026), Position = UDim2.fromScale(0.5, 0.155), Text = "", TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = RED })
	ui.top = label(sg, { Size = UDim2.fromScale(0.44, 0.085), Position = UDim2.fromScale(0.05, 0.19), Text = "", Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
	label(sg, {
		Size = UDim2.fromScale(0.44, 0.085), Position = UDim2.fromScale(0.51, 0.19), Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top,
		Text = "ANY GIFT = FRONT ROW\n" .. GIANT_COINS .. "+ COINS = GIANT\nLIKES = PUSH SURGE\nFOLLOW = +5 PUSH",
	})
	ui.announce = label(sg, { Size = UDim2.fromScale(0.94, 0.07), Position = UDim2.fromScale(0.03, 0.42), Text = "", TextTransparency = 1, TextStrokeTransparency = 1, TextColor3 = GOLD })
	ui.feed = label(sg, { Size = UDim2.fromScale(0.9, 0.09), Position = UDim2.fromScale(0.05, 0.29), Text = "", Font = Enum.Font.GothamBold, TextYAlignment = Enum.TextYAlignment.Top })
	local card = mk("Frame", { Size = UDim2.fromScale(0.62, 0.075), Position = UDim2.fromScale(-0.7, 0.52), BackgroundColor3 = Color3.fromRGB(20, 16, 16), BackgroundTransparency = 0.15, BorderSizePixel = 0 }, sg)
	mk("UICorner", { CornerRadius = UDim.new(0.2, 0) }, card)
	mk("UIStroke", { Thickness = 3, Color = GOLD }, card)
	ui.cardImg = mk("ImageLabel", { Size = UDim2.fromScale(0.22, 0.9), Position = UDim2.fromScale(0.02, 0.05), BackgroundColor3 = Color3.fromRGB(60, 50, 45), BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit }, card)
	mk("UIAspectRatioConstraint", { AspectRatio = 1 }, ui.cardImg)
	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ui.cardImg)
	label(card, { Size = UDim2.fromScale(0.7, 0.32), Position = UDim2.fromScale(0.28, 0.08), Text = "NEW RECRUIT", TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
	ui.cardName = label(card, { Size = UDim2.fromScale(0.7, 0.3), Position = UDim2.fromScale(0.28, 0.4), Text = "", TextXAlignment = Enum.TextXAlignment.Left })
	ui.cardSub = label(card, { Size = UDim2.fromScale(0.7, 0.22), Position = UDim2.fromScale(0.28, 0.72), Text = "", Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(200, 200, 200), TextXAlignment = Enum.TextXAlignment.Left })
	ui.card = card
	ui.status = label(sg, { Size = UDim2.fromScale(0.6, 0.018), Position = UDim2.fromScale(0.2, 0.978), Text = "", Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(200, 200, 200) })
	guis[player] = ui
end
Players.PlayerAdded:Connect(buildGui)
for _, pl in ipairs(Players:GetPlayers()) do task.spawn(buildGui, pl) end
Players.PlayerRemoving:Connect(function(pl) guis[pl] = nil end)

task.spawn(function()
	while true do
		local c = table.remove(cardQueue, 1)
		if c then
			if #cardQueue > 6 then
				-- busy: skip ahead so cards stay current
				for _ = 1, #cardQueue - 6 do table.remove(cardQueue, 1) end
			end
			for _, ui in pairs(guis) do
				ui.cardImg.Image = c.img
				ui.cardName.Text = c.nick
				ui.cardSub.Text = c.roblox and ("roblox: " .. c.roblox) or "joined the army"
				ui.card.Position = UDim2.fromScale(-0.7, 0.52)
				TweenService:Create(ui.card, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = UDim2.fromScale(0.03, 0.52) }):Play()
			end
			task.wait(1.8)
			for _, ui in pairs(guis) do
				TweenService:Create(ui.card, TweenInfo.new(0.25), { Position = UDim2.fromScale(-0.7, 0.52) }):Play()
			end
			task.wait(0.3)
		else
			task.wait(0.2)
		end
	end
end)

-- keep the crowd alive: random soldiers celebrate
task.spawn(function()
	local moves = { "dance", "cheer", "dance" }
	while true do
		task.wait(1.2)
		local pool = {}
		for p in pairs(slotsOf or {}) do
			if p.model and p.mode == "push" then table.insert(pool, p) end
		end
		if #pool > 0 then
			local p = pool[math.random(#pool)]
			setMode(p, moves[math.random(#moves)], 2.5)
		end
	end
end)

-- camera spotlight queue
local stageLamp = part({ Name = "StageLamp", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, GATE_H + 18, -12), Transparency = 1, CanCollide = false })
local stageLight = Instance.new("PointLight")
stageLight.Color = Color3.fromRGB(255, 235, 200)
stageLight.Range = 22
stageLight.Brightness = 3
stageLight.Enabled = false
stageLight.Parent = stageLamp
task.spawn(function()
	while true do
		local f = table.remove(focusQueue, 1)
		if f then
			while #focusQueue > 4 do table.remove(focusQueue, 1) end
			local p = f.p
			local t0 = os.clock()
			while not p.model and os.clock() - t0 < 4 do task.wait(0.1) end
			if p.model then
				setMode(p, "dance", 3.4)
				p.stage = true
				stageLight.Enabled = true
				workspace:SetAttribute("FocusName", p.model.Name)
				workspace:SetAttribute("FocusLabel", f.why .. ": " .. p.nick)
				task.wait(3.2)
				p.stage = nil
				stageLight.Enabled = false
				workspace:SetAttribute("FocusName", "")
				workspace:SetAttribute("FocusLabel", "")
				task.wait(4) -- show the battle between spotlights
			end
		else
			task.wait(0.2)
		end
	end
end)

---------------------------------------------------------------- round events
local function allMode(mode, seconds)
	for _, p in pairs(people) do setMode(p, mode, seconds) end
end

local function humansWin()
	paused = true
	allMode("cheer", 5)
	announce("TITAN REPELLED! THE GATE HOLDS", BLUE)
	shake(1)
	task.delay(3, function()
		level += 1
		buildTitan()
		announce("TITAN KING LV " .. level .. " RISES...", RED)
		shake(2.5)
		breach = 0.45
		paused = false
	end)
end

local function titanWins()
	paused = true
	allMode("fall", 4)
	announce("THE GATE HAS FALLEN", RED)
	shake(4)
	task.delay(3.5, function()
		level = math.max(1, level - 1)
		buildTitan()
		announce("REBUILD THE GATE! KEEP PUSHING", GOLD)
		breach = 0.3
		paused = false
	end)
end

---------------------------------------------------------------- main loop
local uiTimer, layoutTimer = 0, 0

local function layout()
	local list = {}
	for _, p in pairs(people) do table.insert(list, p) end
	table.sort(list, function(a, b)
		if math.abs(a.power - b.power) > 0.01 then return a.power > b.power end
		return a.joined < b.joined
	end)
	slotsOf = {}
	for i, p in ipairs(list) do
		if i <= MAX_VISIBLE then
			slotsOf[p] = i - 1
			if p.tag then
				p.tag.Text = "LV" .. p.level .. "  " .. p.nick
				p.tag.TextColor3 = LEVEL_COLORS[p.level]
			end
			if p.model and p.mode ~= "push" and p.modeUntil and os.clock() > p.modeUntil then
				setMode(p, "push")
			end
			if not p.model and not p.loading then
				p.loading = true
				table.insert(loadQueue, p)
			end
		else
			if p.model or p.loading then removeModel(p) end
		end
	end
	return list
end

local function slotPosition(i)
	local row = i // COLS
	local col = i % COLS
	local x = (col - (COLS - 1) / 2) * SPACING_X + ((row % 2 == 1) and SPACING_X / 2 or 0)
	x = math.clamp(x, -GATE_HALF + 3, GATE_HALF - 3)
	local z = -9 - row * SPACING_Z
	return x, z
end

local ranked = {}
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()

	-- decay
	surge *= math.exp(-dt / 4)
	local H = surge
	for _, p in pairs(people) do H += 0.6 + p.level * 0.4 end
	for _, p in pairs(people) do
		p.power = 1 + (p.power - 1) * math.exp(-dt / 300)
	end

	-- titan roar
	local roarMult = 1
	if now > nextRoar then
		roarUntil = now + 6
		nextRoar = now + math.random(40, 70)
		announce("TITAN ROAR! SPAM LIKES!", RED)
		shake(1.5)
	end
	if now < roarUntil then roarMult = 1.8 end
	if titan then titan:SetAttribute("Mode", roarMult > 1 and "roar" or "push") end
	local T = (6 + level * 5 + peopleCount * 0.85) * roarMult

	if not paused then
		breach = math.clamp(breach + 0.03 * (T - H) / (T + H) * dt, 0, 1)
		if breach <= 0 then
			humansWin()
		elseif breach >= 1 then
			titanWins()
		end
	end

	-- gate visuals
	local ang = math.rad(breach * 62)
	leftDoor.CFrame = CFrame.new(-GATE_HALF, GATE_H / 2, 0) * CFrame.Angles(0, ang, 0) * CFrame.new(GATE_HALF / 2, 0, 0)
	rightDoor.CFrame = CFrame.new(GATE_HALF, GATE_H / 2, 0) * CFrame.Angles(0, -ang, 0) * CFrame.new(-GATE_HALF / 2, 0, 0)
	crackLight.Brightness = 0.4 + breach * 2.5
	embers.Rate = 5 + breach * 60

	-- titan
	if titan and titan.Parent then
		local pulse = math.sin(now * (roarMult > 1 and 9 or 3)) * (roarMult > 1 and 1.2 or 0.5)
		local z = 52 - breach * 8 + pulse
		titan:PivotTo(CFrame.new(0, titanOffset, z) * CFrame.Angles(math.rad(-8), 0, 0))
	end

	-- crowd
	layoutTimer -= dt
	if layoutTimer <= 0 then
		layoutTimer = 0.5
		ranked = layout()
	end
	local shift = breach * 20
	local alpha = math.min(1, dt * 3)
	for p, i in pairs(slotsOf) do
		if p.model and p.pos and p.stage then
			p.pos = Vector3.new(0, 0, -2)
			p.model:PivotTo(CFrame.new(0, GATE_H + 9 + p.offset, -2))
		elseif p.model and p.pos then
			local x, z = slotPosition(i)
			local pulse = math.sin(now * 6 + p.phase) * 0.35
			local target = Vector3.new(x, 0, z - shift + pulse)
			p.pos = p.pos:Lerp(target, p.mode == "run" and math.min(1, dt * 1.2) or alpha)
			if p.mode == "run" and (p.pos - target).Magnitude < 1.5 then setMode(p, "push") end
			p.model:PivotTo(CFrame.new(p.pos.X, p.offset, p.pos.Z) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-16), 0, 0))
		end
	end

	-- shake decay
	local s = workspace:GetAttribute("Shake") or 0
	if s > 0 then workspace:SetAttribute("Shake", math.max(0, s - dt * 1.5)) end

	-- UI (5x per second)
	uiTimer -= dt
	if uiTimer <= 0 then
		uiTimer = 0.2
		local hold = 1 - breach
		local topText = "TOP PUSHERS"
		for i = 1, 3 do
			if ranked[i] then
				topText ..= ("\n%d. LV%d %s"):format(i, ranked[i].level, ranked[i].nick)
			else
				topText ..= ("\n%d. ---"):format(i)
			end
		end
		local status = bridgeOnline and "" or "waiting for TikTok LIVE bridge..."
		for _, ui in pairs(guis) do
			ui.fill.Size = UDim2.fromScale(math.clamp(hold, 0.02, 1), 1)
			ui.barText.Text = ("GATE HOLD %d%%"):format(math.floor(hold * 100 + 0.5))
			ui.left.Text = ("HUMANS %d  |  PUSH %d"):format(peopleCount, math.floor(H))
			ui.right.Text = ("TITAN LV %d  |  %d"):format(level, math.floor(T))
			ui.top.Text = topText
			ui.feed.Text = table.concat(feed, "\n")
			ui.status.Text = status
		end
		if titanTag then titanTag.Text = "TITAN KING  LV " .. level end
	end
end)

print("[Hold The Gate LIVE] ready. Polling " .. BRIDGE_URL)
