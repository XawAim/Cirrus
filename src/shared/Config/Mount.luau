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
	Enter = 0.2,
	Exit = 0.15,
	CameraRoll = math.rad(8),
	WeaponRoll = math.rad(15),
	BodyRoll = math.rad(12),
	Lean = 0.24,
	-- От оси прицела до цевья M4A1 или поддерживающей руки M19.
	RestHeight = { 0.476, 0.86 },
	RestDepth = { 1.76, 0.69 },
	MaxReach = { 0.38, 0.72 },
	ForwardLean = { 0.25, 0.9 },
	Recoil = 0.55,
	Sway = 0.35,
})
