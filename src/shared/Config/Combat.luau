--!strict
return table.freeze({
	MaxHealth = 200,
	RegenDelay = 5,
	RegenDuration = 4,
	TargetReset = 2,
	MetersPerStud = 0.28,
	Distances = table.freeze({ 5, 10, 20, 30, 50, 75, 100 }),
	RangeStart = Vector3.new(-20, 0, -12),
	LaneWidth = 13,
})
