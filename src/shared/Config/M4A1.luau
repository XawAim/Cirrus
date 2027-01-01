--!strict
-- Общие характеристики. Состояние конкретного магазина хранится в WeaponState.
local freeze = table.freeze
local damage: { [string]: number, UpperTorso: number } =
	{ Head = 42, UpperTorso = 30, LowerTorso = 29, Arms = 26, Legs = 25 }
local function profile(minimum: number, maximum: number, vertical: number?, horizontal: number?)
	return freeze({ Min = minimum, Max = maximum, Vertical = vertical or 1, Horizontal = horizontal or 1 })
end
local stances: { [string]: typeof(profile(0, 0)) } = {
	Stand = profile(1.4, 4),
	Walk = profile(2, 5),
	Crouch = profile(1, 3, 0.85, 0.9),
	Prone = profile(0.7, 2.5, 0.7, 0.8),
	Slide = profile(2.5, 5.5),
	Jump = profile(3, 6),
	Dive = profile(3.5, 6.5),
	ADS = profile(0.015, 0.035),
}
return freeze({
	Id = "M4A1",
	EquipMs = 360,
	AimSpeed = 0.65,
	MagazineSize = 30,
	StartingReserve = 90,
	ReloadMs = freeze({ MagOut = 900, MagIn = 900, EmptyMagOut = 600, EmptyMagIn = 600, Bolt = 600 }),
	Modes = freeze({ "Auto", "Semi" }),
	RPM = 800,
	Accuracy = freeze({
		Stances = freeze(stances),
		BloomPerShot = 1 / 9,
		ResetDelay = 0.14,
		BloomRecovery = 0.28,
		RecoveryTime = 0.32,
		Jitter = 0.07,
		-- Градусы за выстрел: вверх и вправо. Первая пуля летит до толчка.
		Pattern = freeze({
			freeze({ Last = 1, Up = 0.62, Right = 0.04 }),
			freeze({ Last = 5, Up = 0.42, Right = 0.09 }),
			freeze({ Last = 11, Up = 0.34, Right = 0.15 }),
			freeze({ Last = 19, Up = 0.28, Right = -0.18 }),
			freeze({ Last = 25, Up = 0.25, Right = 0.13 }),
			freeze({ Last = 30, Up = 0.23, Right = -0.06 }),
		}),
		Return = freeze({
			freeze({ Last = 1, Fraction = 1 }),
			freeze({ Last = 4, Fraction = 0.9 }),
			freeze({ Last = 10, Fraction = 0.75 }),
			freeze({ Last = 20, Fraction = 0.6 }),
			freeze({ Last = math.huge, Fraction = 0.45 }),
		}),
		VisualKick = 1.4,
		VisualBack = 0.075,
		VisualDecay = 19,
	}),
	SprintToFireMs = freeze({ Sprint = 180, TacSprint = 250 }),
	Aim = freeze({ EnterMs = 230, ExitMs = 170, SlideMs = 280, Zoom = 1.15, Sensitivity = 0.85 }),
	Damage = freeze(damage),
	-- Пока интерполируем урон на двух метрах после каждой границы.
	TransitionMeters = 2,
	Falloff = freeze({
		freeze({ FromMeters = 25, Damage = 27 }),
		freeze({ FromMeters = 45, Damage = 24 }),
		freeze({ FromMeters = 70, Damage = 21 }),
	}),
	Ballistics = freeze({
		InstantMeters = 25,
		SpeedMetersPerSecond = 850,
		MaxMeters = 500,
		DropStartMeters = 25,
		Gravity = 9.81,
		Penetration = 1,
		BodyRetention = 0.6,
		BrickEfficiency = 1,
	}),
	TracerEvery = 3,
})
