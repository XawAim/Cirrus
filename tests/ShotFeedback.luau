--!strict
local feedback = require("../src/shared/Weapons/ShotFeedback")
assert(feedback.marker("Arms", false) == "Body", "body")
assert(feedback.marker("Head", false) == "Head", "head")
assert(feedback.marker("UpperTorso", true) == "Kill", "kill")
assert(feedback.marker("Head", true) == "HeadKill", "head kill")
