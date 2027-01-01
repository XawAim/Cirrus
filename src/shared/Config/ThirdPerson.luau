--!strict
-- Положение правой кисти относительно HumanoidRootPart. Оси смотрят вдоль оружия.
local function pose(x: number, y: number, z: number, pitch: number, yaw: number, roll: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(pitch), math.rad(yaw), math.rad(roll))
end
local profiles: { [string]: { [string]: CFrame } } = {
	M4A1 = {
		Idle = pose(0.36, 0.42, -0.72, -9, 5, -4),
		Aim = pose(0.22, 0.96, -0.86, 0, 0, 0),
		Crouch = pose(0.33, 0.37, -0.85, -5, 3, -8),
		Low = pose(0.32, 0.34, -1.18, 0, 0, -5),
		Sprint = pose(0.48, 0.32, -0.73, -20, 38, -18),
		TacSprint = pose(0.76, 0.53, -0.68, 66, -8, -12),
		Reload = pose(0.46, 0.58, -0.86, 18, 32, -32),
	},
	M19 = {
		Idle = pose(0.18, 0.46, -1.27, -12, 2, -4),
		Aim = pose(0.08, 1.05, -1.48, 0, 0, 0),
		Crouch = pose(0.14, 0.38, -1.19, -6, 2, -6),
		Low = pose(0.18, 0.39, -1.5, 0, 0, 0),
		Sprint = pose(0.49, 0.29, -0.91, -26, 23, -12),
		TacSprint = pose(0.71, 0.64, -0.84, 58, -4, -10),
		Reload = pose(0.28, 0.68, -1.02, 24, 18, -39),
	},
}
return table.freeze(profiles)
