--!strict
-- Настройки локальны для текущего сеанса, общие для камеры и оружия.
local configs = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config")
local weapons = { require(configs:WaitForChild("TestWeapon")), require(configs:WaitForChild("M19View")) }
local movement = require(configs:WaitForChild("MovementConfig"))
local loadout = require(configs.Parent:WaitForChild("Weapons"):WaitForChild("Loadout"))
local function profile(slot: number)
	local weapon = weapons[slot]
	local poses: { [string]: CFrame } = {
		Hip = weapon.Hip,
		Crouch = weapon.Crouch,
		ADS = weapon.ADS,
		Sprint = weapon.Sprint,
		TacSprint = weapon.TacSprint,
	}
	local values: { [string]: number } = {
		ViewScale = weapon.ViewScale,
		Sway = weapon.Sway,
		SwaySpeed = weapon.SwaySpeed,
		Sensitivity = loadout[slot].Aim.Sensitivity,
		LX = 0,
		LY = 0,
		LZ = 0,
		RX = 0,
		RY = 0,
		RZ = 0,
	}
	return { poses = poses, values = values }
end
local settings = {
	values = { SlideEyes = movement.SlideEyes, DefaultFov = movement.DefaultFov, WeaponFov = movement.WeaponFov } :: { [string]: number },
	profiles = { profile(1), profile(2) },
	slot = 1,
	gold = weapons[1].Camo == "FullGold",
	open = false,
	independent = false,
	wrist = 1,
	controls = { RunMode = 0, HoldCrouch = 0, LowExit = 0, ToggleAim = 0, ManualReloadOnly = 0 } :: { [string]: number },
	controlsChanged = Instance.new("BindableEvent"),
	preview = "",
	reloadPreview = "",
	reloadStart = 0,
	viewAim = 0,
	inputScale = 1,
	changed = Instance.new("BindableEvent"),
}

function settings.reset()
	settings.profiles[settings.slot] = profile(settings.slot)
	settings.changed:Fire()
end

function settings.resetCrouch()
	settings.profiles[settings.slot].poses.Crouch = weapons[settings.slot].Crouch
	settings.changed:Fire()
end

function settings.resetCamera()
	settings.values.WeaponFov = movement.WeaponFov
	settings.independent = false
	settings.values.SlideEyes = movement.SlideEyes
	settings.values.DefaultFov = movement.DefaultFov
	settings.changed:Fire()
end

-- Смещения от исходного хвата: вправо, вверх, к дулу. У обоих импортов дуло по -X.
function settings.grips(slot: number): (Vector3, Vector3)
	local v = settings.profiles[slot].values
	local cfg = weapons[slot]
	return cfg.LeftGrip + Vector3.new(-v.LZ, v.LY, -v.LX), cfg.RightGrip + Vector3.new(-v.RZ, v.RY, -v.RX)
end

function settings.resetControls()
	settings.values.DefaultFov = movement.DefaultFov
	for name in settings.controls do
		settings.controls[name] = 0
	end
	settings.independent = false
	settings.profiles[settings.slot].values.Sensitivity = loadout[settings.slot].Aim.Sensitivity
	settings.controlsChanged:Fire()
	settings.changed:Fire()
end

function settings.export(): string
	local p = settings.profiles[settings.slot]
	local lines = { if settings.slot == 2 then "-- M19View.luau" else "-- TestWeapon.luau" }
	if settings.slot == 1 then
		table.insert(lines, if settings.gold then 'Camo = "FullGold",' else 'Camo = "Standard",')
	end
	for _, name in { "Hip", "Crouch", "ADS", "Sprint", "TacSprint" } do
		local cf = p.poses[name]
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
	local left, right = settings.grips(settings.slot)
	for name, point in { LeftGrip = left, RightGrip = right } do
		table.insert(lines, string.format("%s = Vector3.new(%.5f, %.5f, %.5f),", name, point.X, point.Y, point.Z))
	end
	for _, name in { "ViewScale", "Sway", "SwaySpeed" } do
		table.insert(lines, `{name} = {p.values[name]},`)
	end
	table.insert(lines, "-- MovementConfig.luau")
	for _, name in { "SlideEyes", "DefaultFov", "WeaponFov" } do
		table.insert(lines, `{name} = {settings.values[name]},`)
	end
	table.insert(lines, `-- {loadout[settings.slot].Id}.Aim`)
	table.insert(lines, `Sensitivity = {p.values.Sensitivity},`)
	table.insert(lines, `-- Independent: {settings.independent}`)
	for _, key in { "RunMode", "HoldCrouch", "LowExit", "ToggleAim", "ManualReloadOnly" } do
		table.insert(lines, `-- {key}: {settings.controls[key]}`)
	end
	return table.concat(lines, "\n")
end
return settings
