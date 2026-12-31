--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local storage = game:GetService("ReplicatedStorage")
local function start()
	local writer = workspace:GetAttribute("StatsWriter")
	if not writer then
		return
	end
	local event = storage:WaitForChild("StatsTest", 10) :: RemoteEvent?
	if not event then
		return
	end
	local shared = storage:WaitForChild("Shared")
	local weapons = shared:WaitForChild("Weapons")
	local tuning = require(weapons:WaitForChild("StudioTuning"))
	local stats = require(weapons:WaitForChild("WeaponStats"))
	local damage = require(weapons:WaitForChild("Damage"))
	local accuracy = require(weapons:WaitForChild("Accuracy"))
	local hp = require(shared:WaitForChild("Config"):WaitForChild("Combat")).MaxHealth
	local stages = { MagOut = 250, MagIn = 650, EmptyMagOut = 400, EmptyMagIn = 750, Bolt = 350 }
	local function report()
		local profile = tuning.loadout[1]
		if profile.Damage.UpperTorso ~= 35 then
			return
		end
		local result = stats(profile, "UpperTorso", 10, hp, "Stand", damage, accuracy)
		local source = require(script.Parent:WaitForChild("WeaponExport"))(profile)
		for key, ms in stages do
			if profile.ReloadMs[key] ~= ms or not source:find(`  {key} = {ms},`, 1, true) then
				return
			end
		end
		if result and source:find("UpperTorso = 35,") and tuning.loadout[2].Damage.UpperTorso == 50 then
			event:FireServer(result.ms)
		end
	end
	tuning.changed:Connect(report)
	report()
	if game:GetService("Players").LocalPlayer.Name == writer then
		local patch: { [string]: number } = { ["Damage.UpperTorso"] = 35 }
		for key, ms in stages do
			patch["ReloadMs." .. key] = ms
		end
		assert(tuning.apply(1, patch))
	end
end
workspace:GetAttributeChangedSignal("StatsWriter"):Connect(start)
start()
