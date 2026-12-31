--!strict
local rules = require("../src/shared/Weapons/TuningRules")
local damage = require("../src/shared/Weapons/Damage")
local accuracy = require("../src/shared/Weapons/Accuracy")
local rifle = require("../src/shared/Config/M4A1")
local pistol = require("../src/shared/Config/M19")
for _, original in { rifle, pistol } do
	local base = rules.studioDefaults(original)
	local limits = rules.schema(base)
	local custom = assert(rules.apply(base, limits, { ["ReloadMs.Bolt"] = 321 }), "custom bolt")
	assert(custom.ReloadMs.Bolt == 321 and original.ReloadMs.Bolt ~= 321, "independent reload profile")
	for _, invalid in { 0, 0.5, 10001, math.huge } do
		assert(not rules.apply(base, limits, { ["ReloadMs.MagIn"] = invalid }), "invalid insertion time")
	end
	local unlimited = rules.apply(base, limits, { InfiniteAmmo = 1 })
	assert(unlimited.InfiniteAmmo == 1 and base.InfiniteAmmo == 0, "Studio ammo default")
	assert(not rules.apply(base, limits, { InfiniteAmmo = 0.5 }), "Binary ammo switch")
	assert(not rules.apply(base, limits, { InfiniteAmmo = 2 }), "Invalid ammo mode")
	for key in limits do
		local value: any = base
		for _, part in string.split(key, ".") do
			value = value[tonumber(part) or part]
		end
		assert(type(value) == "number" and rules.apply(base, limits, { [key] = value }), key)
	end
	local edited = assert(rules.apply(base, limits, {
		RPM = 650,
		["Damage.Head"] = 85,
		["Accuracy.Pattern.1.Up"] = 2,
		["Accuracy.Stances.Stand.Min"] = 8,
		["Accuracy.Stances.Stand.Max"] = 9,
	}))
	assert(edited.RPM == 650 and base.RPM ~= 650, "RPM")
	assert(damage.calculate(edited, "Head", 1) == 85 and base.Damage.Head ~= 85, "Damage")
	local _, up = accuracy.kick(edited.Accuracy, "Stand", 1, 0, 0)
	assert(up == 2 and table.isfrozen(edited.Accuracy.Pattern[1]), "Pattern")
	assert(rules.apply(base, limits, {}) == base, "Defaults")
	local invalid: { any } = {
		false,
		{ RPM = 0 },
		{ RPM = 0 / 0 },
		{ RPM = math.huge },
		{ RPM = "800" },
		{ MagazineSize = 1.1 },
		{ Id = 42 },
		{ Damage = {} },
		{ ["Damage.UpperTorso"] = 0 },
		{ ["Accuracy.Pattern.2.Last"] = 1 },
		{ ["Accuracy.Stances.ADS.Min"] = 20 },
		{ ["Falloff.2.FromMeters"] = 1 },
		{ ["Ballistics.MaxMeters"] = 5 },
		{ ["Accuracy.Return.99.Fraction"] = 1 },
		{ RPM = 900, ["Aim.Zoom"] = 0 },
	}
	for i, patch in invalid do
		assert(not rules.apply(edited, limits, patch), tostring(i))
	end
	assert(edited.RPM == 650, "Atomic patch")
end
assert(not rules.apply(pistol, rules.schema(pistol), { ["Accuracy.Pattern.4.Up"] = 1 }), "M19 phases")
print("TuningRules: OK")
