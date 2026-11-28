--[[
	HOLD THE GATE: LIVE - stream camera
	Put this LocalScript in StarterPlayer > StarterPlayerScripts.
	Locks the camera behind the army looking up at the gate and the Titan. Shakes on roars.
]]

local RunService = game:GetService("RunService")
local cam = workspace.CurrentCamera

local CAM_POS = Vector3.new(0, 34, -112)
local LOOK_AT = Vector3.new(0, 34, 10)
local base = CFrame.lookAt(CAM_POS, LOOK_AT)

RunService.RenderStepped:Connect(function()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	local s = workspace:GetAttribute("Shake") or 0
	local t = os.clock()
	local off = Vector3.new(math.noise(t * 12, 0) * s, math.noise(0, t * 12) * s, 0)
	cam.CFrame = base + off
end)
