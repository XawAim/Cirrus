--!strict
local flight = require("../src/shared/Weapons/Trajectory")
local m4 = require("../src/shared/Config/M4A1").Ballistics
local m19 = require("../src/shared/Config/M19").Ballistics
assert(flight.distance(m4, 0) == 25 and flight.drop(m4, 24) == 0, "instant range")
assert(math.abs(flight.distance(m4, 1 / 850) - 26) < 1e-6, "continuous travel")
assert(flight.distance(m4, 1) == 500 and flight.distance(m19, 1) == 250, "max range")
assert(flight.distance(m19, 0) == 15 and flight.distance(m19, 0.2) == 88, "M19 speed")
assert(math.abs(flight.drop(m4, 110) - 0.04905) < 1e-6, "M4 drop")
assert(flight.drop(m19, 110) > flight.drop(m4, 110), "M19 drop")
