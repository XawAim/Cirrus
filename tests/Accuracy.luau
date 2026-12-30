--!strict
local accuracy = require("../src/shared/Weapons/Accuracy")
local cfg = require("../src/shared/Config/M4A1").Accuracy
local function close(a: number, b: number)
	assert(math.abs(a - b) < 0.00001, `{a} expected {b}`)
end
local cases: { [string]: { number } } = {
	Stand = { 1.4, 4 },
	Walk = { 2, 5 },
	Crouch = { 1, 3 },
	Prone = { 0.7, 2.5 },
	Slide = { 2.5, 5.5 },
	Jump = { 3, 6 },
	Dive = { 3.5, 6.5 },
}
for name, pair in cases do
	close(accuracy.spread(cfg, name, 0, 0), pair[1])
	close(accuracy.spread(cfg, name, 1, 0), pair[2])
	close(accuracy.spread(cfg, name, 0, 1), 0.015)
	close(accuracy.spread(cfg, name, 1, 1), 0.035)
	close(accuracy.spread(cfg, name, 0, 0.5), (pair[1] + 0.015) / 2)
end
assert(accuracy.stance("Walk", false, false) == "Stand", "standing")
assert(accuracy.stance("Walk", true, true) == "Jump", "jump")
assert(accuracy.stance("Dive", true, true) == "Dive", "dive")
for n, fraction in
	{ [1] = 1, [2] = 0.9, [4] = 0.9, [5] = 0.75, [10] = 0.75, [11] = 0.6, [20] = 0.6, [21] = 0.45, [30] = 0.45 }
do
	close(accuracy.fraction(cfg, n), fraction)
end
for i = 1, 30 do
	local x, y = accuracy.kick(cfg, "Stand", i, 0, 0)
	local cx, cy = accuracy.kick(cfg, "Crouch", i, 0, 0)
	local px, py = accuracy.kick(cfg, "Prone", i, 0, 0)
	close(cx, x * 0.9)
	close(cy, y * 0.85)
	close(px, x * 0.8)
	close(py, y * 0.7)
end
close(accuracy.compensate(3, -4), 0)
close(accuracy.compensate(3, -1), 2)
close(accuracy.compensate(-3, 1), -2)
close(accuracy.compensate(3, 1), 3)
for _, hz in { 30, 60, 120, 240 } do
	local bloom = 1
	for i = 1, hz do
		bloom = accuracy.decay(cfg, bloom, i / hz, 1 / hz)
		if i / hz <= cfg.ResetDelay then
			close(bloom, 1)
		end
	end
	close(bloom, 0)
end
print("Accuracy: OK")
