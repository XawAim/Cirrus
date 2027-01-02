--!strict
local rifle = require(script.Parent.M4A1)

return table.freeze({
	SprintDelay = rifle.SprintToFireMs.Sprint / 1000,
	TacDelay = rifle.SprintToFireMs.TacSprint / 1000,
	Interval = 60 / rifle.RPM,
	AimSpeed = 0.65,
	AimTime = rifle.Aim.EnterMs / 1000,
	SlideAimTime = rifle.Aim.SlideMs / 1000,
	Sway = 0.064,
	SwaySpeed = 0.76,
	TurnLag = 0.035,
	MaxTurnLag = math.rad(4),
	MantlePose = CFrame.new(0.56, -0.74, -0.54) * CFrame.Angles(-0.6, 0.35, 0.55),
	ViewScale = 1.082,
	ModelPath = { "Assets", "Weapons", "M4A1", "M4A1_Mike4" },
	Camo = "FullGold",
	Length = 3.65,
	Receiver = {
		HandleOffsetY = -0.0078, -- до масштабирования модели
		Mesh = "rbxassetid://89635862974722",
		Size = Vector3.new(0.24465728, 0.18982309, 0.06464031),
		Center = Vector3.new(0.07000208, 0.01522435, -0.00966692),
	},
	-- Локальные оси шарниров и высота линии прицеливания до масштабирования.
	SightHinges = {
		M4A1_Mike4_Barrel_Mesh3 = Vector3.new(-0.29186, 0.1058, -0.0014),
		M4A1_Mike4_Frame_Mesh3 = Vector3.new(0.0956, 0.1058, -0.0013),
	},
	Sight = Vector3.new(0.0956, 0.148, -0.0013),
	-- Центры торцов предплечий в локальных координатах исходной M4A1.
	LeftGrip = Vector3.new(-0.176, 0.044, 0.026),
	RightGrip = Vector3.new(0.114, -0.008, -0.018),
	Hip = CFrame.new(0.681, -0.166, -0.594) * CFrame.Angles(0.065276, -0.039095, 0.211185),
	Crouch = CFrame.new(0.61, -0.19, -0.57) * CFrame.Angles(0.055, -0.035, 0.16),
	Sprint = CFrame.new(0.529, -0.229, -0.745) * CFrame.Angles(-0.417657, 0.365472, 0.127919),
	TacSprint = CFrame.new(1.071, -0.187, -0.56) * CFrame.Angles(math.rad(59), math.rad(-12), math.rad(14)),
	-- Свободное предплечье в координатах камеры, независимо от масштаба M4A1.
	TacLeftRest = Vector3.new(-0.96, -1.19, -0.95),
	TacLeftSwing = Vector3.new(0, 0.12, -0.17),
	TacLeftDrop = 0.36,
	ADS = CFrame.new(0, 0, -0.13),
})
