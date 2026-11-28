--[[
	HOLD THE GATE: LIVE - stream camera + animations
	Put this LocalScript in StarterPlayer > StarterPlayerScripts.
	Locks the camera behind the army, shakes on roars, and animates every avatar
	(push / dance / cheer / fall) and the Titan (push / roar) on this PC only.
]]

local RunService = game:GetService("RunService")

-- hide Roblox's own buttons (menu, chat, mic, leaderboard) so only the game shows on stream
local StarterGui = game:GetService("StarterGui")
task.spawn(function()
	for _ = 1, 20 do
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
		pcall(function() StarterGui:SetCore("TopbarEnabled", false) end)
		pcall(function()
			local tcs = game:GetService("TextChatService")
			tcs.ChatWindowConfiguration.Enabled = false
			tcs.ChatInputBarConfiguration.Enabled = false
			tcs.ChannelTabsConfiguration.Enabled = false
		end)
		pcall(function() game:GetService("VoiceChatService").EnableDefaultVoice = false end)
		task.wait(0.5)
	end
end)
local cam = workspace.CurrentCamera

local CAM_POS = Vector3.new(0, 16, -95)
local LOOK_AT = Vector3.new(0, 42, 0)
local base = CFrame.lookAt(CAM_POS, LOOK_AT)

local JOINTS = { "Root", "Waist", "Neck", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftHip", "RightHip", "LeftKnee", "RightKnee" }
local cache = setmetatable({}, { __mode = "k" })

local function motorsOf(m)
	local c = cache[m]
	if c then return c end
	c = {}
	for _, n in ipairs(JOINTS) do
		local mo = m:FindFirstChild(n, true)
		if mo and mo:IsA("Motor6D") then c[n] = mo end
	end
	cache[m] = c
	return c
end

local rad, sin, cos, abs = math.rad, math.sin, math.cos, math.abs
local function A(x, y, z) return CFrame.Angles(rad(x), rad(y or 0), rad(z or 0)) end
local function set(c, n, cf)
	local m = c[n]
	if m then m.Transform = cf end
end

local POSES = {}

POSES.push = function(c, t, ph, speed)
	local w = t * 6 * speed + ph
	local s = sin(w)
	set(c, "Root", CFrame.new(0, -abs(s) * 0.15, 0))
	set(c, "Waist", A(-10 + 4 * s))
	set(c, "Neck", A(8))
	set(c, "LeftHip", A(28 * s - 8))
	set(c, "RightHip", A(-28 * s - 8))
	set(c, "LeftKnee", A(-20 - 25 * math.max(0, -s)))
	set(c, "RightKnee", A(-20 - 25 * math.max(0, s)))
	local shove = sin(w * 2) * 8
	set(c, "LeftShoulder", A(shove))
	set(c, "RightShoulder", A(-shove))
	set(c, "LeftElbow", A(15 + shove))
	set(c, "RightElbow", A(15 - shove))
end

POSES.run = function(c, t, ph)
	local w = t * 12 + ph
	local s = sin(w)
	set(c, "Root", CFrame.new(0, abs(s) * 0.4, 0))
	set(c, "Waist", A(-8))
	set(c, "Neck", A(5))
	set(c, "LeftHip", A(45 * s))
	set(c, "RightHip", A(-45 * s))
	set(c, "LeftKnee", A(-30 - 30 * math.max(0, -s)))
	set(c, "RightKnee", A(-30 - 30 * math.max(0, s)))
	set(c, "LeftShoulder", A(-95 - 40 * s))
	set(c, "RightShoulder", A(-95 + 40 * s))
	set(c, "LeftElbow", A(40))
	set(c, "RightElbow", A(40))
end

POSES.dance = function(c, t, ph)
	local w = t * 7 + ph
	local s, k = sin(w), cos(w)
	set(c, "Root", CFrame.new(s * 0.5, abs(k) * 0.6, 0) * A(0, s * 25, s * 6))
	set(c, "Waist", A(0, -s * 15, k * 8))
	set(c, "Neck", A(abs(k) * 15, s * 20))
	set(c, "LeftShoulder", A(-60 + 70 * abs(s), 0, -40 * k))
	set(c, "RightShoulder", A(-60 + 70 * abs(k), 0, 40 * s))
	set(c, "LeftElbow", A(40 + 30 * s))
	set(c, "RightElbow", A(40 + 30 * k))
	set(c, "LeftHip", A(20 * k))
	set(c, "RightHip", A(-20 * k))
	set(c, "LeftKnee", A(-15 - 15 * abs(s)))
	set(c, "RightKnee", A(-15 - 15 * abs(k)))
end

POSES.cheer = function(c, t, ph)
	local w = t * 10 + ph
	local s = sin(w)
	set(c, "Root", CFrame.new(0, abs(sin(w * 0.5)) * 2.2, 0))
	set(c, "Waist", A(10))
	set(c, "Neck", A(20))
	set(c, "LeftShoulder", A(80 + 15 * s, 0, -20))
	set(c, "RightShoulder", A(80 - 15 * s, 0, 20))
	set(c, "LeftElbow", A(10))
	set(c, "RightElbow", A(10))
	set(c, "LeftHip", A(10))
	set(c, "RightHip", A(10))
	set(c, "LeftKnee", A(-20))
	set(c, "RightKnee", A(-20))
end

POSES.fall = function(c, t, ph)
	local w = t * 14 + ph
	set(c, "Root", CFrame.new(0, 0.4, 0.8) * A(35 + sin(w) * 8))
	set(c, "Waist", A(15))
	set(c, "Neck", A(25))
	set(c, "LeftShoulder", A(40 * sin(w), 0, -50))
	set(c, "RightShoulder", A(40 * cos(w), 0, 50))
	set(c, "LeftHip", A(30 * sin(w)))
	set(c, "RightHip", A(-30 * sin(w)))
end

POSES.roar = function(c, t, ph)
	local j = sin(t * 30) * 3
	set(c, "Root", CFrame.new(0, 0, 0.5) * A(12))
	set(c, "Waist", A(20 + j))
	set(c, "Neck", A(30 + j))
	set(c, "LeftShoulder", A(60 + j, 0, -35))
	set(c, "RightShoulder", A(60 - j, 0, 35))
	set(c, "LeftElbow", A(30))
	set(c, "RightElbow", A(30))
	set(c, "LeftHip", A(0))
	set(c, "RightHip", A(0))
	set(c, "LeftKnee", A(-10))
	set(c, "RightKnee", A(-10))
end

local function animate(model, t, speed)
	local c = motorsOf(model)
	local mode = model:GetAttribute("Mode") or "push"
	local pose = POSES[mode] or POSES.push
	pose(c, t, model:GetAttribute("Phase") or 0, speed or 1)
end

-- spotlight caption
local player = game:GetService("Players").LocalPlayer
local sg = Instance.new("ScreenGui")
sg.Name = "Spotlight"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Parent = player:WaitForChild("PlayerGui")
local cap = Instance.new("TextLabel")
cap.BackgroundTransparency = 1
cap.Size = UDim2.fromScale(0.9, 0.05)
cap.Position = UDim2.fromScale(0.05, 0.64)
cap.Font = Enum.Font.GothamBlack
cap.TextScaled = true
cap.TextColor3 = Color3.fromRGB(255, 215, 70)
cap.TextStrokeTransparency = 0
cap.Text = ""
cap.Parent = sg

-- camera shots (cycled)
local function titanPos(world)
	local ti = world and world:FindFirstChild("Titan")
	if ti and ti.PrimaryPart then return ti.PrimaryPart.Position end
	return Vector3.new(0, 40, 45)
end
local SHOTS = { -- each returns eye, lookAt
	function(t) return CAM_POS, Vector3.new(0, 40, -10) end, -- wide
	function(t) -- low hero shot from behind the army, looking up at gate + titan
		return Vector3.new(math.sin(t * 0.25) * 18, 8, -85), Vector3.new(0, 50, -5)
	end,
	function(t, world) -- titan close-up, from above the wall
		local tp = titanPos(world)
		return Vector3.new(12 + math.sin(t * 0.3) * 8, 66, -40), tp + Vector3.new(0, 34, 0)
	end,
	function(t) -- side angle over the braziers
		return Vector3.new(30, 26, -70), Vector3.new(-6, 12, -18)
	end,
	function(t) -- slow orbit above the army
		local a = t * 0.12
		return Vector3.new(math.sin(a) * 45, 50, -40 + math.cos(a) * 25), Vector3.new(0, 10, -22)
	end,
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function unblock(eye, look, ignore)
	rayParams.FilterDescendantsInstances = ignore
	local dir = eye - look
	local hit = workspace:Raycast(look, dir, rayParams)
	if hit then
		return hit.Position - dir.Unit * 2
	end
	return eye
end
local SHOT_TIME = 7
local current = base

RunService.RenderStepped:Connect(function(dt)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	local s = workspace:GetAttribute("Shake") or 0
	local t = os.clock()
	local world = workspace:FindFirstChild("HoldTheGate")

	local target
	local fname = workspace:GetAttribute("FocusName") or ""
	local army = world and world:FindFirstChild("Army")
	local fm = fname ~= "" and army and army:FindFirstChild(fname)
	if fm then
		local sc = fm:GetScale()
		local pv = fm:GetPivot()
		local pos = pv.Position
		local ang = math.sin(t * 0.8) * 0.5
		local eye = pos + pv.LookVector * 10 * sc + pv.RightVector * math.sin(ang) * 5 * sc + Vector3.new(0, 2.5 * sc, 0)
		local look = pos + Vector3.new(0, 3.2 * sc, 0)
		eye = unblock(eye, look, { fm })
		target = CFrame.lookAt(eye, look)
		cap.Text = workspace:GetAttribute("FocusLabel") or ""
	else
		local idx = (math.floor(t / SHOT_TIME) % #SHOTS) + 1
		local eye, look = SHOTS[idx](t, world)
		local ign = {}
		local ti = world and world:FindFirstChild("Titan")
		if ti then table.insert(ign, ti) end
		eye = unblock(eye, look, ign)
		target = CFrame.lookAt(eye, look)
		cap.Text = ""
	end
	current = current:Lerp(target, math.min(1, dt * 3))
	local off = Vector3.new(math.noise(t * 12, 0) * s, math.noise(0, t * 12) * s, 0)
	cam.CFrame = current + off

	if not world then return end
	local army = world:FindFirstChild("Army")
	if army then
		for _, m in ipairs(army:GetChildren()) do
			animate(m, t, 1)
			local head = m:FindFirstChild("Head")
			local tag = head and head:FindFirstChild("Tag")
			if tag then tag.Enabled = (fname == "") or (m.Name == fname) end
		end
	end
	local titan = world:FindFirstChild("Titan")
	if titan then animate(titan, t, 0.35) end
end)
