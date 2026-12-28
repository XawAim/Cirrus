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
	JumpHeight = 4,
	JumpTime = 0.6,
	StandingRecovery = 0.2,
	JumpChainLimit = 4,
	JumpChainReset = 0.5,
	SprintGrace = 0.09,
	JumpBuffer = 0.15,
	ProneEyes = 0.9,
	StanceTime = 0.2,
	SlideDuration = 0.8,
	CancelAfter = 0.25,
	SlideHipTime = 0.15,
	SlideDropTime = 0.25,
	DiveRecovery = 0.4,
	SlideStart = 31,
	SlideEnd = 10,
	StandAfterSlide = true,
	CancelBoost = 1.03,
	BoostTime = 0.5,
	DiveSpeed = 30,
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
