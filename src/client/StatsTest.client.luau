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
	local function report()
		local profile = tuning.loadout[1]
		if profile.Damage.UpperTorso ~= 35 then
			return
		end
		local result = stats(profile, "UpperTorso", 10, hp, "Stand", damage, accuracy)
		local source = require(script.Parent:WaitForChild("WeaponExport"))(profile)
		if result and source:find("UpperTorso = 35,") and tuning.loadout[2].Damage.UpperTorso == 50 then
			event:FireServer(result.ms)
		end
	end
	tuning.changed:Connect(report)
	report()
	if game:GetService("Players").LocalPlayer.Name == writer then
		assert(tuning.apply(1, { ["Damage.UpperTorso"] = 35 }))
	end
end
workspace:GetAttributeChangedSignal("StatsWriter"):Connect(start)
start()
