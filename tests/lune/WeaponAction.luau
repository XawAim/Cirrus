--!strict
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local CF, V = roblox.CFrame, roblox.Vector3
local profiles = require("../../src/shared/Config/WeaponAction")
local action = luau.load(fs.readFile("src/client/WeaponAction.luau"), {
	environment = {
		CFrame = CF,
		Vector3 = V,
		game = {
			GetService = function()
				return { Shared = { Config = { WeaponAction = profiles } } }
			end,
		},
		require = function(value)
			return value
		end,
	},
})()
local function part(name: string)
	return {
		Name = name,
		CFrame = CF.new(0.2, 0.1, 0),
		IsA = function()
			return true
		end,
	}
end
for id, name in { M19 = "M19_Papa320_Slide_Mesh2", M4A1 = "M4A1_Mike4_ChargingHandle_Mesh" } do
	local moving, fixed, stop = part(name), part("Frame"), part("Slide_Stop")
	local rest = moving.CFrame
	local model = {
		GetPivot = function()
			return CF.identity
		end,
		GetDescendants = function()
			return { moving, fixed, stop }
		end,
	}
	local motion = action.new(model, id)
	local frame = CF.new(1, 2, 3) * CF.Angles(0.15, 1.1, 0)
	for _ = 1, 30 do
		motion.fire()
		local distance = motion.apply(frame, 1 / 30, 0, 1)
		assert((distance > 0) == (id == "M19"), "only slide moves on fire")
		if id == "M19" then
			assert((frame:PointToObjectSpace(moving.CFrame.Position) - rest.Position).X > 0.17, "local backwards")
			motion.apply(frame, 0.15, 0, 1)
			assert((moving.CFrame.Position - (frame * rest).Position).Magnitude < 1e-5, "no drift")
		end
	end
	local travel = motion.apply(frame, 0.016, 1, 1.25)
	assert(travel > 0 and math.abs(frame:PointToObjectSpace(moving.CFrame.Position).X - 0.25 - travel) < 1e-5, "reload")
	motion.apply(frame, 0.016, 0, 1.25)
	assert(math.abs(frame:PointToObjectSpace(moving.CFrame.Position).X - 0.25) < 1e-5, "return after bolt")
	assert(fixed.CFrame == rest and stop.CFrame == rest, "fixed parts")
end
print("WeaponAction OK")
