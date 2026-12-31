--!strict
local weapon = require("../src/shared/Weapons/WeaponState")
local starts = 0
local interruptions = 0
local ground = {
	Walk = true,
	Sprint = true,
	Crouch = true,
	Prone = true,
	Slide = true,
	TacSprint = false,
	Dive = false,
	Mantle = false,
}

for _, gun in { require("../src/shared/Config/M4A1"), require("../src/shared/Config/M19") } do
	for stance, allowed in ground do
		for _, airborne in { false, true } do
			for _, auto in { false, true } do
				local state = weapon.new(gun)
				state.Magazine = 0
				local request = not auto or weapon.wantsAutoReload(0, state.Reserve, state.Stage, false, false)
				local started = request and weapon.beginReload(state, stance, airborne)
				local expected = allowed and (not airborne or stance == "Slide")
				assert(started == expected, `{gun.Id} {stance} air={airborne} auto={auto}`)
				assert(weapon.canContinueReload(stance) == allowed, `continue {stance}`)
				if not started then
					assert(not state.Reloading and not state.NeedsBolt, "blocked start changed state")
					assert(weapon.beginReload(state, "Walk", false), "retry after landing or exit")
				end
				starts += 1
			end
		end
	end
	for _, initial in { 0, 1, gun.MagazineSize - 1 } do
		for _, reserve in { 1, gun.MagazineSize, gun.StartingReserve } do
			for _, stop in (if initial == 0 then { "Ready", "MagOut", "MagIn" } else { "Ready", "MagOut" }) do
				local state = weapon.new(gun)
				state.Magazine, state.Reserve = initial, reserve
				assert(weapon.beginReload(state, "Sprint", false), "start")
				local left, out, inserted = weapon.reloadTiming(state, gun.ReloadMs)
				if stop ~= "Ready" then
					left = weapon.tickReload(state, left, left - out, out, inserted)
				end
				if stop == "MagIn" then
					left = weapon.tickReload(state, left, left - inserted, out, inserted)
				end
				assert(state.Stage == stop and not weapon.canTacSprint(state), `lock {stop}`)
				assert(
					weapon.canCancelReloadForFire(state) == (stop == "Ready" and initial > 0),
					`{gun.Id}: fire cancellation at {stop}, initial={initial}`
				)
				assert(not weapon.beginReload(state, "Walk", false), "repeat must not restart")
				local mag, stock = state.Magazine, state.Reserve
				assert(mag + stock == initial + reserve, "rounds at marker")
				weapon.cancelReload(state)
				assert(weapon.canTacSprint(state) and state.Stage == stop, "cancel unlock")
				assert(weapon.canFire(state) == (stop == "Ready" and initial > 0), "fire after cancel")
				assert(not weapon.wantsAutoReload(mag, stock, state.Stage, true, false), "no automatic restart")
				assert(not weapon.beginReload(state, "TacSprint", false), "no resume in TacSprint")
				assert(weapon.beginReload(state, "Crouch", false), "resume after cancel")
				local remaining = weapon.reloadTiming(state, gun.ReloadMs)
				assert(
					math.abs(remaining - left) < 1e-6 and state.Magazine == mag and state.Reserve == stock,
					"resume marker"
				)
				assert(weapon.tickReload(state, remaining, remaining, out, inserted) == 0, "finish")
				assert(weapon.canFire(state) and weapon.canTacSprint(state) and not state.NeedsBolt, "ready")
				assert(state.Magazine == math.min(gun.MagazineSize, initial + reserve), "magazine cap")
				assert(state.Magazine + state.Reserve == initial + reserve, "rounds after resume")
				interruptions += 1
			end
		end
	end
	-- Повторные нажатия на пустом оружии не мешают пройти все оставшиеся стадии.
	for _, initial in { 0, 1 } do
		local state = weapon.new(gun)
		state.Magazine = initial
		assert(weapon.beginReload(state, "Walk", false), "start fire-spam reload")
		local left, out, inserted = weapon.reloadTiming(state, gun.ReloadMs)
		if initial > 0 then
			left = weapon.tickReload(state, left, left - out, out, inserted)
		end
		local total = state.Magazine + state.Reserve
		local steps = 0
		while state.Reloading do
			assert(not weapon.canCancelReloadForFire(state), `{gun.Id}: fire interrupted {state.Stage}`)
			local before = left
			left = weapon.tickReload(state, left, 1 / 60, out, inserted)
			assert(left < before and state.Magazine + state.Reserve == total, "reload progress and ammo")
			steps += 1
			assert(steps < 300, "reload never completed")
		end
		assert(weapon.canFire(state) and not state.NeedsBolt, "ready after ignored fire")
		assert(not weapon.canCancelReloadForFire(state), "no reload to cancel")
	end
end
print(`ReloadTransitions: {starts} starts, {interruptions} interruptions OK`)
