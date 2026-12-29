--!strict
return table.freeze({
	SprintDelay = 0.18,
	TacDelay = 0.25,
	Interval = 0.1,
	AimSpeed = 0.65,
	AimTime = 0.2,
	SlideAimTime = 0.28,
	Sway = 0.034,
	SwaySpeed = 1,
	ViewScale = 1,
	ModelPath = { "Assets", "Weapons", "M4A1", "M4A1_Mike4" },
	Length = 3.65,
	-- Локальные оси шарниров и высота линии прицеливания до масштабирования.
	SightHinges = {
		M4A1_Mike4_Barrel_Mesh3 = Vector3.new(-0.29186, 0.1058, -0.0014),
		M4A1_Mike4_Frame_Mesh3 = Vector3.new(0.0956, 0.1058, -0.0013),
	},
	Sight = Vector3.new(0.0956, 0.148, -0.0013),
	Hip = CFrame.new(0.55, -0.39, -0.56) * CFrame.Angles(0.07, 0.12, -0.04),
	Sprint = CFrame.new(0.55, -0.39, -0.56) * CFrame.Angles(0.07, 0.12, -0.04) * CFrame.Angles(-0.23, 0.22, 0.14),
	TacSprint = CFrame.new(0.55, -0.39, -0.56) * CFrame.Angles(0.07, 0.12, -0.04) * CFrame.Angles(0.82, 0, 0.25),
	ADS = CFrame.new(0, 0, -0.53),
})
