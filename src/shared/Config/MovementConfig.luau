--!strict
-- Черновые настройки движения для прототипа Server Authority.
-- Все числа — [предложение]: тимлиды их ещё не утверждали.

local MovementConfig = {
	-- Имя атрибута на персонаже, через который синхронизируется состояние стойки.
	StanceAttribute = "MovementStance",

	TacDuration = 4,
	RestTime = 1.5,
	Acceleration = 86,
	Brake = 105,
	AirControl = 4,
	JumpHeight = 3.2,
	JumpTime = 0.5,
	StandingRecovery = 0.2,
	HopRecovery = 0.5,
	HopLoss = 0.12,
	HopFloor = 0.48,
	HopWindow = 0.1,
	SprintGrace = 0.09,
	JumpBuffer = 0.15,
	ProneEyes = 0.9,
	SlideEyes = 2.9,
	DefaultFov = 120,
	WeaponFov = 100,
	SlideCameraTime = 0.18,
	StanceTime = 0.2,
	StrafeRoll = math.rad(1.5),
	SlideRoll = math.rad(2.5),
	LandingRoll = math.rad(1),
	LandingTime = 0.23,
	SlideDuration = 0.8,
	MantleMin = 1.8,
	MantleQuickMax = 5.6,
	MantleMax = 7.5,
	MantleHighTime = 0.85,
	MantleReach = 3.4,
	MantleTime = 0.48,
	CancelAfter = 0.25,
	SlideHipTime = 0.15,
	SlideDropTime = 0.25,
	DiveRecovery = 0.4,
	SlideStart = 31,
	SlideRestoreCooldown = 4,
	SlopeFactor = 0.55,
	SlideEnd = 10,
	StandAfterSlide = true,
	CancelBoost = 1.03,
	BoostTime = 0.5,
	DiveSpeed = 22,
	DiveUp = 17,
	DiveGravity = 60,

	-- Скорости в «студах» в секунду (1 студ ≈ 28 см).
	Speeds = {
		Walk = 14,
		Sprint = 21,
		TacSprint = 26,
		Crouch = 8,
		Prone = 4,
	} :: { [string]: number },
}

return table.freeze(MovementConfig)
