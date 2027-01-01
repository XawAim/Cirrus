--!strict
local pen = require("../src/shared/Weapons/Penetration")
assert(pen.remaining(1, nil, 0.01) == 0, "unknown material")
assert(pen.remaining(1, 4, 0.25) == 0, "thick wood")
assert(pen.remaining(1, 4, 0.125) == 0.5, "thin wood")
assert(pen.remaining(0.5, 25, 0.02) == 0, "cumulative cost")
