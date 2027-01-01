--!strict
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local weapons = { require("../../src/shared/Config/M4A1"), require("../../src/shared/Config/M19") }
local data: { [string]: any } =
	{ M4A1 = weapons[1], Loadout = weapons, MovementConfig = { SlideEyes = 1, DefaultFov = 80 } }
local node: any = {}
node.Parent = node
function node:WaitForChild(name: string)
	return data[name] or self
end
local function load(path: string)
	return luau.load(fs.readFile("src/" .. path .. ".luau"), {
		environment = {
			CFrame = roblox.CFrame,
			Vector3 = roblox.Vector3,
			game = {
				GetService = function()
					return node
				end,
			},
			script = { Parent = data },
			require = function(value)
				return value
			end,
			Instance = {
				new = function()
					return { Fire = function() end }
				end,
			},
		},
	})()
end
data.TestWeapon = load("shared/Config/TestWeapon")
data.M19View = load("shared/Config/M19View")
local settings = load("client/ViewSettings")
for i = 1, 2 do
	settings.slot = i
	local other = settings.profiles[3 - i].poses
	local poses = settings.profiles[i].poses
	local initial, hip, ads, untouched = poses.Crouch, poses.Hip, poses.ADS, other.Crouch
	poses.Crouch = roblox.CFrame.new(0.321, 0, -1)
	assert(string.find(settings.export(), "Crouch = CFrame.new(0.32100", 1, true), "export crouch")
	assert(poses.Hip == hip and poses.ADS == ads and other.Crouch == untouched, "independent profiles")
	poses.Hip = roblox.CFrame.new(1, 2, 3)
	settings.resetCrouch()
	assert(poses.Crouch == initial and poses.Hip.X == 1, "reset crouch alone")
end
print("CrouchTuner OK")
