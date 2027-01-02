--!strict
-- Локальные оси импорта Papa320: -X к дулу, +Y вверх. Размеры до ScaleTo.
return table.freeze({
	ModelPath = { "Assets", "Weapons", "M19", "M19_Papa320" },
	Length = 0.96,
	ViewScale = 1.267,
	Sway = 0.088,
	SwaySpeed = 0.76,
	SightHinges = {} :: { [string]: Vector3 },
	Sight = Vector3.new(0.287, 0.2715, -0.00091),
	RightGrip = Vector3.new(0.1919, -0.0997, -0.0127),
	LeftGrip = Vector3.new(0.1958, -0.2202, 0.008),
	Hip = CFrame.new(0.126, -0.285, -0.695) * CFrame.Angles(0.078365, 0.065275, 0.580845),
	Crouch = CFrame.new(0.11, -0.31, -0.715) * CFrame.Angles(0.169646, -0.01309, 0.18483),
	ADS = CFrame.new(0, 0, -0.574),
	Sprint = CFrame.new(0.933, -0.38, -0.91) * CFrame.Angles(0.770214, 0.27, 0.18),
	TacSprint = CFrame.new(1.374, -0.134, -0.584) * CFrame.Angles(1.05732, 0.052185, 0.343132),
	MantlePose = CFrame.new(0.62, -0.66, -0.92) * CFrame.Angles(-0.68, 0.34, 0.4),
	TurnLag = 0.024,
	MaxTurnLag = math.rad(3),
	TacLeftRest = Vector3.new(-0.96, -1.19, -0.95),
	TacLeftSwing = Vector3.new(0, 0.12, -0.17),
	TacLeftDrop = 0.36,
})
