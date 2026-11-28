--[[
	HOLD THE GATE: LIVE - stream camera + animations
	Put this LocalScript in StarterPlayer > StarterPlayerScripts.
	Locks the camera behind the army, shakes on roars, and animates every avatar
	(push / dance / cheer / fall) and the Titan (push / roar) on this PC only.
]]

local RunService = game:GetService("RunService")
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

RunService.RenderStepped:Connect(function()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	local s = workspace:GetAttribute("Shake") or 0
	local t = os.clock()
	local off = Vector3.new(math.noise(t * 12, 0) * s, math.noise(0, t * 12) * s, 0)
	cam.CFrame = base + off

	local world = workspace:FindFirstChild("HoldTheGate")
	if not world then return end
	local army = world:FindFirstChild("Army")
	if army then
		for _, m in ipairs(army:GetChildren()) do
			animate(m, t, 1)
		end
	end
	local titan = world:FindFirstChild("Titan")
	if titan then animate(titan, t, 0.35) end
end)
