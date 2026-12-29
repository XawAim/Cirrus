--!strict
-- Настройки локальны для текущего сеанса, общие для камеры и оружия.
local configs = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")
local weapon = require(configs:WaitForChild("TestWeapon"))
local movement = require(configs:WaitForChild("MovementConfig"))
local poses: { [string]: CFrame } =
	{ Hip = weapon.Hip, ADS = weapon.ADS, Sprint = weapon.Sprint, TacSprint = weapon.TacSprint }
local defaults: { [string]: number } = {
	ViewScale = weapon.ViewScale,
	Sway = weapon.Sway,
	SwaySpeed = weapon.SwaySpeed,
	SlideEyes = movement.SlideEyes,
	DefaultFov = movement.DefaultFov,
}
local settings = {
	values = table.clone(defaults),
	poses = table.clone(poses),
	open = false,
	preview = "",
	changed = Instance.new("BindableEvent"),
}

function settings.reset()
	settings.values = table.clone(defaults)
	settings.poses = table.clone(poses)
	settings.changed:Fire()
end

function settings.setFov(n: number)
	settings.values.DefaultFov = math.clamp(math.round(n), 80, 120)
	settings.changed:Fire()
end

function settings.export(): string
	local lines = { "-- TestWeapon.luau" }
	for _, name in { "Hip", "ADS", "Sprint", "TacSprint" } do
		local cf = settings.poses[name]
		local x, y, z = cf:ToEulerAnglesXYZ()
		table.insert(
			lines,
			string.format(
				"%s = CFrame.new(%.5f, %.5f, %.5f) * CFrame.Angles(%.6f, %.6f, %.6f),",
				name,
				cf.X,
				cf.Y,
				cf.Z,
				x,
				y,
				z
			)
		)
	end
	for _, name in { "ViewScale", "Sway", "SwaySpeed", "SlideEyes", "DefaultFov" } do
		if name == "SlideEyes" then
			table.insert(lines, "-- MovementConfig.luau")
		end
		table.insert(lines, `{name} = {settings.values[name]},`)
	end
	return table.concat(lines, "\n")
end
return settings
