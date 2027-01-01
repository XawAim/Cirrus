--!strict
local colors: { [string]: Color3 } = {
	Body = Color3.fromRGB(246, 248, 255),
	Head = Color3.fromRGB(255, 201, 80),
	Kill = Color3.fromRGB(255, 77, 68),
	HeadKill = Color3.fromRGB(255, 130, 36),
}
return table.freeze({
	Colors = table.freeze(colors),
	HitSeconds = 0.17,
	KillSeconds = 0.32,
	DirectionSeconds = 0.85,
	BurstShots = 6,
	BurstGap = 0.2,
	MarkSeconds = 6,
	MaxEffectStuds = 450,
	NearMeters = 20,
	MediumMeters = 65,
	CeilingStuds = 26,
	PassStuds = 12,
	ShakeStuds = 4,
	RollDegrees = 0.17,
	SoundSpeed = 343,
})
