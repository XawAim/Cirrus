--!strict
local Weapon = require("../src/shared/Weapons/WeaponState")
local rifle = require("../src/shared/Config/M4A1")

local a = Weapon.new(rifle)
assert(Weapon.wantsAutoReload(0, 1, "Ready", false, false), "default automatic reload")
assert(not Weapon.wantsAutoReload(1, 1, "Ready", false, false), "keep last round")
assert(not Weapon.wantsAutoReload(0, 0, "Ready", false, false), "no reserve")
assert(not Weapon.wantsAutoReload(0, 1, "Ready", false, true), "manual only")
assert(not Weapon.wantsAutoReload(0, 1, "Ready", true, false), "respect cancellation")
assert(not Weapon.wantsAutoReload(0, 1, "MagOut", false, false), "removed magazine is not empty reload")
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
for _, definition in { rifle, require("../src/shared/Config/M19") } do
	for _, initial in { 0, 7 } do
		local state = Weapon.new(definition)
		state.Magazine, state.Reserve = initial, 4
		assert(Weapon.beginReload(state, "Walk", false), "start timed reload")
		local duration, afterOut, afterIn = Weapon.reloadTiming(state, definition.ReloadMs)
		assert(duration == (if definition.Id == "M4A1" then 1.8 else 1.35), "preserve default duration")
		local dt = duration / (if initial == 0 then 3 else 2)
		local left = Weapon.tickReload(state, duration, dt, afterOut, afterIn)
		assert(state.Stage == "MagOut" and state.Magazine == 0 and state.Reserve == initial + 4, "retain rounds")
		assert(not Weapon.beginReload(state, "Sprint", false), "ignore repeat")
		Weapon.cancelReload(state)
		assert(not Weapon.canFire(state) and Weapon.beginReload(state, "Walk", false), "resume insertion")
		assert(math.abs(Weapon.reloadTiming(state, definition.ReloadMs) - left) < 1e-6, "skip completed removal")
		left = Weapon.tickReload(state, left, dt, afterOut, afterIn)
		assert(state.Magazine == initial + 4 and state.Reserve == 0, "partial load")
		if initial == 0 then
			assert(state.Stage == "MagIn" and not Weapon.canFire(state), "bolt required")
			Weapon.cancelReload(state)
			assert(Weapon.beginReload(state, "Walk", false), "resume bolt with no reserve")
			assert(math.abs(Weapon.reloadTiming(state, definition.ReloadMs) - dt) < 1e-6, "only bolt left")
			left = Weapon.tickReload(state, left, dt, afterOut, afterIn)
		end
		assert(left == 0 and Weapon.canFire(state), "ready after last marker")
	end
end
local fast = Weapon.new(rifle)
fast.Magazine = 0
assert(Weapon.beginReload(fast, "Walk", false), "start fast reload")
assert(Weapon.tickReload(fast, 0.003, 1 / 60, 0.002, 0.001) == 0, "cross all markers")
assert(Weapon.canFire(fast) and fast.Magazine == 30 and fast.Reserve == 60, "single refill")
local custom = { MagOut = 250, MagIn = 650, EmptyMagOut = 400, EmptyMagIn = 750, Bolt = 350 }
for _, empty in { false, true } do
	local state = Weapon.new(rifle)
	state.Magazine = if empty then 0 else 1
	assert(Weapon.beginReload(state, "Walk", false), "custom start")
	local left, out, inserted = Weapon.reloadTiming(state, custom)
	assert(left == (if empty then 1.5 else 0.9), "custom total")
	left = Weapon.tickReload(state, left, if empty then 0.399 else 0.249, out, inserted)
	assert(state.Stage == "Ready", "no early removal")
	left = Weapon.tickReload(state, left, 0.001, out, inserted)
	assert(state.Stage == "MagOut", "custom removal")
	Weapon.cancelReload(state)
	assert(Weapon.beginReload(state, "Walk", false), "custom resume")
	left, out, inserted = Weapon.reloadTiming(state, custom)
	assert(left == (if empty then 1.1 else 0.65), "custom remaining time")
	left = Weapon.tickReload(state, left, if empty then 0.75 else 0.65, out, inserted)
	if empty then
		assert(state.Stage == "MagIn" and not Weapon.canFire(state), "custom bolt required")
		left = Weapon.tickReload(state, left, 0.35, out, inserted)
	end
	assert(left == 0 and Weapon.canFire(state), "custom ready")
end
print("WeaponState: OK")
