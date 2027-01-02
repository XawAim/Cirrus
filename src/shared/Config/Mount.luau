--!strict
-- Предложенные значения. Длины в стадах, углы в радианах.
return table.freeze({
	Length = { 3.1, 1.85 }, -- по виду оружия, независимо от слота
	WallPitch = math.rad(64),
	WallSpeed = 16,
	Reach = 2.4,
	Side = 1.25,
	Below = 1.65,
	MaxDrift = 0.35,
	Yaw = math.rad(35),
	Pitch = math.rad(20),
	Recoil = 0.55,
	Sway = 0.35,
})
