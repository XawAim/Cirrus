--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local weapons = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Weapons")
local loadout = require(weapons:WaitForChild("Loadout"))
local Aim = require(weapons:WaitForChild("Aim"))
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local active = 1

local previousRoot: Instance? = nil
local drawFov: number? = nil
run:BindToRenderStep("CirrusAimView", Enum.RenderPriority.Camera.Value - 2, function(dt)
	local camera = workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local h = character and character:FindFirstChildOfClass("Humanoid")
	local base = settings.values.DefaultFov
	settings.inputScale = 1
	if
		not camera
		or not h
		or not root
		or camera.CameraSubject ~= h
		or h.Health <= 0
		or camera.CameraType == Enum.CameraType.Scriptable
	then
		if camera and previousRoot and camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.FieldOfView = base
		end
		previousRoot, drawFov, settings.viewAim = nil, nil, 0
		return
	end
	local slot = if settings.open then settings.slot else Slots.kind(root)
	local rifle = loadout[slot]
	local equip = root:GetAttribute("EquipLeft") or 0
	if previousRoot ~= root then
		previousRoot, drawFov = root, nil
	end
	if slot ~= active then
		drawFov = if equip > 0 and not settings.open then camera.FieldOfView else nil
		active = slot
	end
	if settings.open and settings.preview ~= "" then
		settings.viewAim = Aim.progress(rifle.Aim, settings.viewAim, settings.preview == "ADS", settings.preview, dt)
	else
		settings.viewAim = root:GetAttribute("AimProgress") or 0
	end
	local fov = Aim.fov(base, rifle.Aim.Zoom, settings.independent, settings.viewAim)
	if drawFov and equip > 0 and not settings.open then
		local t = math.clamp(1 - equip * 1000 / rifle.EquipMs, 0, 1)
		fov = drawFov + (base - drawFov) * Aim.blend(t)
	else
		drawFov = nil
	end
	if not settings.open then
		settings.inputScale = Aim.sensitivity(settings.profiles[slot].values.Sensitivity, settings.viewAim)
	end
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	if math.abs(camera.FieldOfView - fov) > 0.0001 then
		camera.FieldOfView = fov
	end
end)
