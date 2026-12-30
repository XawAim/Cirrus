--!strict
local damage = require("../src/shared/Weapons/Damage")
local rifle = require("../src/shared/Config/M4A1")
local cases: { [string]: number } =
	{ Head = 42, UpperTorso = 30, LowerTorso = 29, LeftHand = 26, RightFoot = 25, Handle = 0 }
for name, expected in cases do
	assert(damage.calculate(rifle, damage.zone(name), 5) == expected, name)
end
for meters, expected in { [25] = 30, [30] = 27, [50] = 24, [75] = 21, [100] = 21 } do
	assert(damage.calculate(rifle, "UpperTorso", meters) == expected, tostring(meters))
end
print("Damage: OK")
