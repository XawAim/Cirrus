--!strict
return table.freeze({
	MaxHealth = 200,
	MaxRewindSeconds = 0.2,
	TeleportStuds = 8,
	RegenDelay = 5,
	RegenDuration = 4,
	TargetReset = 2,
	MetersPerStud = 0.28,
	MaxPenetrations = 6,
	-- Стоимость метра материала в единицах пробития. Неизвестные материалы блокируют пулю.
	Resistance = table.freeze({
		Glass = 1,
		Plaster = 2,
		Drywall = 2,
		Wood = 4,
		WoodPlanks = 4,
		Metal = 25,
		DiamondPlate = 25,
		Brick = 35,
	}),
	Distances = table.freeze({ 5, 10, 15, 20, 25, 30, 50, 75, 100 }),
	RangeStart = Vector3.new(-20, 0, -12),
	LaneWidth = 13,
})
