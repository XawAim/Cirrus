--!strict
local roblox = require("@lune/roblox")
local V, CF = roblox.Vector3, roblox.CFrame
local history = require("../../src/server/HitHistory")
local damage = require("../../src/shared/Weapons/Damage")
local rifle = require("../../src/shared/Config/M4A1")
local tracks = {}
local function actor()
	local model = roblox.Instance.new("Model")
	local part = roblox.Instance.new("Part")
	part.Name = "UpperTorso"
	part.CanQuery = true
	part.Size = V.new(2, 1, 1)
	part.Parent = model
	return model, part
end
local function save(part, t, x, y, z)
	local center = V.new(x, y, z)
	part.CFrame = CF.new(center) * CF.Angles(0, math.pi / 2, 0)
	history.capture(tracks, part.Parent, center, t, 0.2, 8, damage.zone, rifle.Damage)
end
local function shoot(t, y, wall, ignore)
	return history.closest(tracks, ignore or {}, t, V.new(0, y, 0), V.new(0, 0, -1), wall or 100)
end
assert(history.delay(0.1, 0.2) == 0.05 and history.delay(1, 0.2) == 0.2, "RTT and cap")
assert(history.delay(-1, 0.2) == 0 and history.delay(0 / 0, 0.2) == 0, "invalid RTT")
local a, torso = actor()
save(torso, 0, -2, 2, -20)
save(torso, 0.1, 2, 2, -20)
local hit, d = shoot(0.05, 2)
assert(hit == torso and math.abs(d - 19) < 0.001, "interpolated run and rotated torso")
assert(not shoot(0.1, 2), "current pose misses")
assert(not shoot(0.05, 2, 18), "cover wins")
assert(not shoot(0.05, 2, 10), "short flight segment")
save(torso, 0.2, 0, 0, -20)
assert(not shoot(0.2, 2) and shoot(0.2, 0) == torso, "slide")
local b, second = actor()
save(second, 0.2, 0, 0, -30)
assert(shoot(0.2, 0) == torso and shoot(0.2, 0, 100, { [a] = true }) == second, "penetration order")
assert(not shoot(0.2, 0, 100, { [a] = true, [b] = true }), "no repeat")
save(torso, 0.21, 20, 0, -20)
assert(not shoot(0.2, 0, 25), "teleport reset")
for i = 1, 100 do
	save(second, 0.2 + i / 60, 0, 0, -30)
end
assert(#tracks[b] <= 14 and not shoot(0.2, 0), "bounded history")
second.Parent = nil
assert(not shoot(1.8, 0), "removed hitbox")
print("HitHistory OK")
