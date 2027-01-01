--!strict
local V = require("@lune/roblox").Vector3
local f = require("../../src/shared/Weapons/ShotFeedback")
local a, b = V.new(0, 0, 0), V.new(0, 0, -20)
assert(f.pass(a, b, V.new(2, 0, -10), 12) == V.new(0, 0, -10), "side")
assert(not f.pass(a, b, V.new(2, 0, -21), 12), "behind cover")
assert(not f.pass(a, b, V.new(13, 0, -10), 12), "outside radius")
assert(not f.pass(a, a, a, 12), "empty")
assert(not f.pass(a, b, b, 12) and f.pass(b, b * 2, b, 12) == b, "segment boundary")
print("ShotPass OK")
