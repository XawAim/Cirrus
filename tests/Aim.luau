--!strict
local Aim = require("../src/shared/Weapons/Aim")
local m4 = require("../src/shared/Config/M4A1")
local m19 = require("../src/shared/Config/M19")
local function close(actual: number, expected: number)
	assert(math.abs(actual - expected) < 1e-6, `{actual} expected {expected}`)
end
for _, gun in { m4, m19 } do
	local cfg = gun.Aim
	for _, base in { 80, 100, 120 } do
		local target = Aim.fov(base, cfg.Zoom, false, 1)
		close(math.tan(math.rad(base) / 2) / math.tan(math.rad(target) / 2), cfg.Zoom)
		close(Aim.fov(base, cfg.Zoom, true, 1), Aim.fov(80, cfg.Zoom, true, 1))
		close(Aim.fov(base, cfg.Zoom, true, 0), base)
		close(Aim.fov(base, cfg.Zoom, false, 0.5), (target + base) / 2)
	end
	for _, stance in { "Walk", "Slide", "Dive" } do
		local duration = if stance == "Slide" then cfg.SlideMs else cfg.EnterMs
		local half = Aim.progress(cfg, 0, true, stance, duration / 2000)
		close(half, 0.5)
		close(Aim.progress(cfg, half, false, stance, cfg.ExitMs / 2000), 0)
		close(Aim.progress(cfg, half, true, stance, duration / 2000), 1)
	end
	close(Aim.sensitivity(cfg.Sensitivity, 0), 1)
	close(Aim.sensitivity(cfg.Sensitivity, 1), cfg.Sensitivity)
end
assert(Aim.intent(false, false, true, true, false), "hold begins")
assert(not Aim.intent(false, true, false, false, false), "hold releases")
assert(Aim.intent(true, false, true, true, false), "tap begins")
assert(Aim.intent(true, true, false, false, false), "toggle stays on after release")
assert(not Aim.intent(true, true, true, true, false), "second tap exits")
for _, toggle in { true, false } do
	assert(not Aim.intent(toggle, true, true, false, true), "switch blocks ADS")
end
close(Aim.rotation(math.rad(179), math.rad(-179), 0.5), math.pi)
close(Aim.rotation(0.2, 0.1, 0.85), 0.115)
print("Aim: OK")
