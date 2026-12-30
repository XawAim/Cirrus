--!strict
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local weapons = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Weapons")
local loadout = require(weapons:WaitForChild("Loadout"))
local Aim = require(weapons:WaitForChild("Aim"))
local gui = Instance.new("ScreenGui")
gui.Name = "CameraSettings"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "FovNotice"
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.fromScale(0.5, 0.9)
label.Size = UDim2.fromOffset(340, 36)
label.BackgroundColor3 = Color3.fromRGB(16, 22, 27)
label.BackgroundTransparency = 0.2
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamMedium
label.TextSize = 16
label.Visible = false
label.Parent = gui

local settings = require(script.Parent:WaitForChild("ViewSettings"))
local independent = false
local sensitivity = { loadout[1].Aim.Sensitivity, loadout[2].Aim.Sensitivity }
local active = 1
local notice = 0
local function show(message: string)
	label.Text = message
	label.Visible = true
	notice += 1
	local current = notice
	task.delay(1.7, function()
		if current == notice then
			label.Visible = false
		end
	end)
end

local previousRoot: Instance? = nil
local toggle = false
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
	local slot = if settings.open then settings.slot else root:GetAttribute("WeaponSlot") or 1
	local rifle = loadout[slot]
	local equip = root:GetAttribute("EquipLeft") or 0
	local mode = root:GetAttribute("ToggleAim") == true
	if previousRoot ~= root then
		previousRoot, drawFov = root, nil
	elseif toggle ~= mode then
		show(if mode then "ADS   •   переключение" else "ADS   •   удержание")
	end
	toggle = mode
	if slot ~= active then
		drawFov = if equip > 0 and not settings.open then camera.FieldOfView else nil
		active = slot
	end
	if settings.open and settings.preview ~= "" then
		settings.viewAim = Aim.progress(rifle.Aim, settings.viewAim, settings.preview == "ADS", settings.preview, dt)
	else
		settings.viewAim = root:GetAttribute("AimProgress") or 0
	end
	local fov = Aim.fov(base, rifle.Aim.Zoom, independent, settings.viewAim)
	if drawFov and equip > 0 and not settings.open then
		local t = math.clamp(1 - equip * 1000 / rifle.EquipMs, 0, 1)
		fov = drawFov + (base - drawFov) * Aim.blend(t)
	else
		drawFov = nil
	end
	if not settings.open then
		settings.inputScale = Aim.sensitivity(sensitivity[slot], settings.viewAim)
	end
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	if math.abs(camera.FieldOfView - fov) > 0.0001 then
		camera.FieldOfView = fov
	end
end)

local context = Instance.new("InputContext")
context.Name = "CameraOptions"
local function bind(name: string, keys: { Enum.KeyCode }, callback: () -> ())
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Pressed:Connect(callback)
	action.Parent = context
end
local function adjustFov(delta: number)
	settings.setFov(settings.values.DefaultFov + delta)
	show(`［ − ］   FOV  {settings.values.DefaultFov}°   ［ + ］`)
end
local function adjustSensitivity(delta: number)
	local value = math.clamp(math.round((sensitivity[active] + delta) * 100) / 100, 0.1, 2)
	sensitivity[active] = value
	show(string.format("%s   •   Чувствительность ADS   ×%.2f", loadout[active].Id, value))
end
bind("Narrow", { Enum.KeyCode.LeftBracket }, function()
	adjustFov(-1)
end)
bind("Widen", { Enum.KeyCode.RightBracket }, function()
	adjustFov(1)
end)
bind("AimFovMode", { Enum.KeyCode.N, Enum.KeyCode.DPadDown }, function()
	independent = not independent
	show(if independent then "ADS   •   Independent" else "ADS   •   Affected")
end)
bind("AimSlower", { Enum.KeyCode.Comma }, function()
	adjustSensitivity(-0.05)
end)
bind("AimFaster", { Enum.KeyCode.Period }, function()
	adjustSensitivity(0.05)
end)
context.Enabled = true
context.Parent = gui
