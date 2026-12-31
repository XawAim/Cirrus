--!strict
local export = require("../src/client/WeaponExport")
local rules = require("../src/shared/Weapons/TuningRules")
local function compare(a: any, b: any)
	if type(a) ~= "table" then
		assert(a == b)
		return
	end
	assert(table.isfrozen(b))
	for k, v in a do
		if k ~= "InfiniteAmmo" then
			compare(v, b[k])
		end
	end
	for k in b do
		assert(a[k] ~= nil)
	end
end
for _, weapon in { require("../src/shared/Config/M4A1"), require("../src/shared/Config/M19") } do
	local base = rules.studioDefaults(weapon)
	local edited = assert(
		rules.apply(base, rules.schema(base), { InfiniteAmmo = 1, RPM = 777, ["Accuracy.Pattern.1.Right"] = -0.225 })
	)
	local source = export(edited)
	assert(not source:find("InfiniteAmmo") and edited.InfiniteAmmo == 1)
	local restored = assert(loadstring(source))()
	compare(edited, restored)
	assert(export(restored) == source)
end
