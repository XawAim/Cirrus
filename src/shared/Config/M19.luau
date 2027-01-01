--!strict
-- Временный баланс для испытаний на стрельбище.
local freeze = table.freeze
local damage: { [string]: number, UpperTorso: number } =
	{ Head = 75, UpperTorso = 50, LowerTorso = 46, Arms = 40, Legs = 38 }
local function profile(min: number, max: number, vertical: number?, horizontal: number?)
	return freeze({ Min = min, Max = max, Vertical = vertical or 1, Horizontal = horizontal or 1 })
end
local stances: { [string]: typeof(profile(0, 0)) } = {
	Stand = profile(1, 3),
	Walk = profile(1.6, 4),
	Crouch = profile(0.8, 2.5, 0.85, 0.9),
	Prone = profile(0.6, 2, 0.7, 0.8),
	Slide = profile(2, 4.5),
	Jump = profile(2.7, 5.5),
	Dive = profile(3, 6),
	ADS = profile(0.025, 0.065),
}
return freeze({
	Id = "M19",
	EquipMs = 240,
	AimSpeed = 0.83,
	MagazineSize = 17,
	StartingReserve = 51,
	ReloadMs = freeze({ MagOut = 675, MagIn = 675, EmptyMagOut = 450, EmptyMagIn = 450, Bolt = 450 }),
	Modes = freeze({ "Semi" }),
	RPM = 400,
	Accuracy = freeze({
		Stances = freeze(stances),
		BloomPerShot = 0.2,
		ResetDelay = 0.21,
		BloomRecovery = 0.24,
		RecoveryTime = 0.22,
		Jitter = 0.09,
		Pattern = freeze({
			freeze({ Last = 1, Up = 1.12, Right = 0.1 }),
			freeze({ Last = 4, Up = 0.93, Right = -0.12 }),
			freeze({ Last = 17, Up = 0.82, Right = 0.13 }),
		}),
		Return = freeze({
			freeze({ Last = 1, Fraction = 1 }),
			freeze({ Last = 4, Fraction = 0.9 }),
			freeze({ Last = 10, Fraction = 0.75 }),
			freeze({ Last = math.huge, Fraction = 0.6 }),
		}),
		VisualKick = 4.5,
		VisualBack = 0.09,
		VisualDecay = 16,
	}),
	SprintToFireMs = freeze({ Sprint = 120, TacSprint = 175 }),
	Aim = freeze({ EnterMs = 165, ExitMs = 130, SlideMs = 210, Zoom = 1.1, Sensitivity = 0.9 }),
	Damage = freeze(damage),
	TransitionMeters = 2,
	Falloff = freeze({
		freeze({ FromMeters = 15, Damage = 42 }),
		freeze({ FromMeters = 30, Damage = 35 }),
		freeze({ FromMeters = 50, Damage = 28 }),
	}),
	Ballistics = freeze({
		InstantMeters = 15,
		SpeedMetersPerSecond = 365,
		MaxMeters = 250,
		DropStartMeters = 15,
		Gravity = 9.81,
		Penetration = 0.55,
		BodyRetention = 0.45,
		BrickEfficiency = 0,
	}),
	TracerEvery = 2,
})
