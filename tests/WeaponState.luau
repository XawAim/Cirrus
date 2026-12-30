--!strict
local Weapon = require("../src/shared/Weapons/WeaponState")
local rifle = require("../src/shared/Config/M4A1")

local a = Weapon.new(rifle)
local b = Weapon.new(rifle)
assert(a.Magazine == 30 and a.Reserve == 90 and a.Mode == "Auto", "initial loadout")
assert(60000 / rifle.RPM == 75 and rifle.Modes[2] == "Semi", "cadence and modes")
assert(table.isfrozen(rifle) and table.isfrozen(rifle.Damage), "immutable definition")
assert(rifle.Damage.Head == 42 and rifle.Damage.UpperTorso == 30 and rifle.Damage.LowerTorso == 29, "body damage")
assert(rifle.Damage.Arms == 26 and rifle.Damage.Legs == 25, "limb damage")
assert(math.ceil(200 / rifle.Damage.UpperTorso - 1) * 60000 / rifle.RPM == 450, "torso TTK")
assert(not Weapon.beginReload(a, "Walk", false), "full magazine")
a.Magazine = 7
a.AttachmentIds[1] = "Test"
assert(b.Magazine == 30 and #b.AttachmentIds == 0, "independent instances")
for _, stance in { "TacSprint", "Dive", "Mantle", "Mount", "Unknown" } do
	assert(not Weapon.beginReload(a, stance, false), "blocked: " .. stance)
end
assert(not Weapon.beginReload(a, "Walk", true), "airborne")
assert(Weapon.beginReload(a, "Slide", true), "slide height change must not block reload")
assert(Weapon.canContinueReload("Slide"), "reload through slide")
assert(Weapon.canContinueReload("Walk") and Weapon.canContinueReload("Sprint"), "jump and slide jump")
assert(not Weapon.canContinueReload("Dive") and not Weapon.canContinueReload("TacSprint"), "restricted states")
Weapon.cancelReload(a)
for _, stance in { "Walk", "Sprint", "Slide", "Prone", "Crouch" } do
	assert(Weapon.beginReload(a, stance, false), "allowed: " .. stance)
	assert(not Weapon.canTacSprint(a) and a.Reloading and not Weapon.canFire(a), "reload takes priority")
	Weapon.cancelReload(a)
	assert(Weapon.canTacSprint(a) and Weapon.canFire(a), "manual cancel")
end
assert(Weapon.beginReload(a, "Sprint", false), "normal sprint")
assert(not Weapon.advance(a, "MagIn") and not Weapon.advance(a, "Bolt"), "invalid order")
assert(Weapon.advance(a, "MagOut") and not Weapon.advance(a, "MagOut"), "remove once")
assert(not Weapon.canTacSprint(a) and a.Reloading and a.Stage == "MagOut", "hold MagOut")
Weapon.cancelReload(a)
assert(Weapon.canTacSprint(a) and not Weapon.canFire(a) and not Weapon.advance(a, "MagIn"), "paused MagOut")
assert(not Weapon.beginReload(a, "TacSprint", false), "no resume in TacSprint")
assert(Weapon.beginReload(a, "Walk", false) and Weapon.advance(a, "MagIn"), "resume")
assert(a.Magazine == 30 and a.Reserve == 67 and Weapon.canTacSprint(a) and Weapon.canFire(a), "retain ammo")

b.Magazine = 0
b.Reserve = 4
assert(Weapon.beginReload(b, "Walk", false) and Weapon.advance(b, "MagOut"), "empty reload")
assert(Weapon.advance(b, "MagIn") and not Weapon.advance(b, "MagIn"), "insert once")
assert(not Weapon.canTacSprint(b) and b.Reloading and b.Stage == "MagIn", "hold MagIn")
Weapon.cancelReload(b)
assert(Weapon.canTacSprint(b) and not Weapon.canFire(b), "bolt pending")
assert(Weapon.beginReload(b, "Walk", false) and Weapon.advance(b, "Bolt"), "resume bolt")
assert(b.Magazine == 4 and b.Reserve == 0 and Weapon.canFire(b) and Weapon.canTacSprint(b), "partial refill")
assert(not Weapon.beginReload(b, "Walk", false), "empty reserve")
print("WeaponState: OK")
