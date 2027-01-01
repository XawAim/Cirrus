--!strict
local pose = require("../src/shared/Weapons/ThirdPersonPose")
local weapons = { require("../src/shared/Config/M4A1"), require("../src/shared/Config/M19") }
for _, weapon in weapons do
	local ms = weapon.ReloadMs
	for _, empty in { false, true } do
		local bolt = if empty then ms.Bolt else 0
		local insert = if empty then ms.EmptyMagIn else ms.MagIn
		local remove = if empty then ms.EmptyMagOut else ms.MagOut
		local reach = pose.reload(ms, "Ready", (remove + insert + bolt) / 1000, empty)
		assert(math.abs(reach) < 0.001, "reload starts at grip")
		local grip, drop, pull = pose.reload(ms, "MagOut", (insert / 2 + bolt) / 1000, empty)
		assert(grip == 1 and drop > 0.99 and pull == 0, "magazine motion")
		local _, _, boltMotion = pose.reload(ms, "MagIn", ms.Bolt / 2000, empty)
		assert((boltMotion > 0.99) == empty, "empty reload only")
		assert(pose.reload(ms, "MagOut", 0, empty) == 0, "cancel")
	end
end
assert(pose.stance("Crouch", 0, false) == "Crouch", "crouch")
assert(pose.stance("Crouch", 1, false) == "Aim", "aim")
assert(pose.stance("Sprint", 0, true) == "Reload", "reload while sprinting")
assert(pose.stance("TacSprint", 0, false) == "TacSprint", "tactical sprint")
