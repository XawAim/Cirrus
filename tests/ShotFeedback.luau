--!strict
local feedback = require("../src/shared/Weapons/ShotFeedback")
local bank = require("../src/shared/Config/ShotAudio")
assert(
	feedback.band(20, 20, 65) == "Near" and feedback.band(65, 20, 65) == "Medium" and feedback.band(66, 20, 65) == "Far",
	"distance"
)
for _, id in { "M4A1", "M19" } do
	for _, space in { "Inside", "Outside" } do
		for _, band in { "Self", "Near", "Medium", "Far" } do
			assert(bank.Clips[id .. "." .. band .. "." .. space], "missing shot")
		end
	end
end
for slot, id in { "M4A1", "M19" } do
	local weapon = if slot == 1 then require("../src/shared/Config/M4A1") else require("../src/shared/Config/M19")
	for i = 1, 12 do
		assert(feedback.tracer(i, weapon.TracerEvery) == (i % (4 - slot) == 0), id)
	end
end
assert(not feedback.tracer(0, 3) and not feedback.tracer(1, 0), "disabled")
assert(feedback.marker("Arms", false) == "Body", "body")
assert(feedback.marker("Head", false) == "Head", "head")
assert(feedback.marker("UpperTorso", true) == "Kill", "kill")
assert(feedback.marker("Head", true) == "HeadKill", "head kill")
