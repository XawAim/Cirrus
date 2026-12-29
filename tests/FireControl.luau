--!strict
local control = require("../src/shared/Weapons/FireControl")
local cfg = require("../src/shared/Config/M4A1")
for _, hz in { 30, 60, 120, 240 } do
	local delayLeft, count = 0, 0
	for frame = 0, hz * 3 do
		local shot, remaining = control.step(delayLeft, 1 / hz, 60 / cfg.RPM, true)
		delayLeft = remaining
		if shot then
			count += 1
			assert(math.abs(frame / hz - (count - 1) * 0.075) < 1 / hz + 1e-6, "cadence drift")
		end
	end
	assert(count == 41, "800 RPM including first shot")
end
local mag, reserve = control.refill(7, 90, 30)
assert(mag == 30 and reserve == 67, "retain remaining rounds")
mag, reserve = control.refill(0, 4, 30)
assert(mag == 4 and reserve == 0, "partial magazine")
print("FireControl: OK")
