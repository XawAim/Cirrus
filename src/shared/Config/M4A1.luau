--!strict
-- Общие характеристики. Состояние конкретного магазина хранится в WeaponState.
local freeze = table.freeze
return freeze({
	Id = "M4A1",
	MagazineSize = 30,
	StartingReserve = 90,
	-- Временный таймер до подключения маркеров анимации в 2.9.
	ReloadMs = 1800,
	Modes = freeze({ "Auto", "Semi" }),
	RPM = 800,
	SprintToFireMs = freeze({ Sprint = 180, TacSprint = 250 }),
	Aim = freeze({ EnterMs = 230, ExitMs = 170, SlideMs = 280, Zoom = 1.15, Sensitivity = 0.85 }),
	Damage = freeze({ Head = 42, UpperTorso = 30, LowerTorso = 29, Arms = 26, Legs = 25 }),
	-- Опорные значения для верхнего торса. Ширина переходов уточняется на стрельбище.
	Falloff = freeze({
		freeze({ FromMeters = 25, Damage = 27 }),
		freeze({ FromMeters = 45, Damage = 24 }),
		freeze({ FromMeters = 70, Damage = 21 }),
	}),
	Ballistics = freeze({ InstantMeters = 25, SpeedMetersPerSecond = 850, MaxMeters = 500 }),
	TracerEvery = 3,
})
