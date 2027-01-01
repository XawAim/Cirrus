--!strict
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local CF, V = roblox.CFrame, roblox.Vector3
local pose = require("../../src/shared/Weapons/ThirdPersonPose")
local reload = luau.load(fs.readFile("src/client/ViewReload.luau"), {
	environment = {
		CFrame = CF,
		Vector3 = V,
		game = {
			GetService = function()
				return { Shared = { Weapons = { ThirdPersonPose = pose } } }
			end,
		},
		require = function(value)
			return value
		end,
	},
})()
local weapons = { require("../../src/shared/Config/M4A1"), require("../../src/shared/Config/M19") }
for slot, weapon in weapons do
	local ms = weapon.ReloadMs
	local mag = {
		Name = "Magazine_Mesh",
		CFrame = CF.identity,
		IsA = function()
			return true
		end,
	}
	local model = {
		GetScale = function()
			return 1
		end,
		GetPivot = function()
			return CF.identity
		end,
		GetDescendants = function()
			return { mag }
		end,
	}
	local view = reload.new(model, slot == 2)
	local grip = V.new(-0.5, 0, -0.8)
	for _, empty in { false, true } do
		local out = if empty then ms.EmptyMagOut else ms.MagOut
		local insert = if empty then ms.EmptyMagIn else ms.MagIn
		local stage, left = reload.preview(ms, (out + insert / 2) / 1000, empty)
		assert(stage == "MagOut", "magazine phase")
		local motion = view.update(0.15, ms, stage, left, empty)
		local arm = view.hand(CF.identity, CF.identity, V.zero, grip, false)
		assert(motion.Position.Magnitude > 0.1 and arm.Y < -0.7 and mag.CFrame.Y < -0.7, "visible movement")
		stage, left = reload.preview(ms, (out + insert + ms.Bolt / 2) / 1000, empty)
		assert(stage == (if empty then "MagIn" else "Ready"), "bolt phase")
		view.update(0.5, ms, stage, left, empty)
		local endHand = view.hand(CF.identity, CF.identity, V.zero, grip, false)
		assert(if empty then endHand.Y > 0.2 else endHand == grip, "bolt or grip")
		view.reset()
		assert(mag.CFrame == CF.identity and mag.LocalTransparencyModifier == 0, "reset")
	end
end
print("ViewReload OK")
