--!strict
-- Конфиги оружия содержат словари, массивы, строки и числа.
local function encode(value: any, indent: string): string
	if type(value) == "number" then
		return if value == math.huge then "math.huge" else tostring(value)
	elseif type(value) == "string" then
		return string.format("%q", value)
	end
	assert(type(value) == "table", "Unsupported weapon setting")
	local keys = {}
	for key in value do
		table.insert(keys, key)
	end
	table.sort(keys)
	local lines = { "table.freeze({" }
	local inner = indent .. "  "
	for _, key in keys do
		local prefix = if type(key) == "number" then "" else key .. " = "
		table.insert(lines, inner .. prefix .. encode(value[key], inner) .. ",")
	end
	table.insert(lines, indent .. "})")
	return table.concat(lines, "\n")
end

return function(profile: any): string
	local config = table.clone(profile)
	config.InfiniteAmmo = nil
	return "--!strict\nreturn " .. encode(config, "") .. "\n"
end
