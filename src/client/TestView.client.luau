--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local shared = storage:WaitForChild("Shared")
local mount = require(shared.Weapons.Mount)
local mountConfig = require(shared.Config.Mount)
local MountPose = require(script.Parent.MountPose)
local wall = 0
local inspect = require(script.Parent.InspectMotion)
local inspection = CFrame.identity
local handling = require(shared.Config.Handling)
local loadout = require(shared.Weapons.Loadout)
local WeaponModel = require(script.Parent:WaitForChild("WeaponModel"))
local ViewReload = require(script.Parent:WaitForChild("ViewReload"))
local WeaponAction = require(script.Parent:WaitForChild("WeaponAction"))
local actions: { [number]: WeaponAction.Motion } = {}
local reloads: { [number]: typeof(ViewReload.new(Instance.new("Model"), false)) } = {}
local effects = require(script.Parent:WaitForChild("WeaponEffects"))
local audio = require(script.Parent:WaitForChild("ShotAudio"))
local configs = { require(shared.Config.TestWeapon), require(shared.Config.M19View) }
local views: { [number]: WeaponModel.Rig } = {}
for i, config in configs do
	task.spawn(function()
		local rig = WeaponModel.create(loadout[i].Id, config, settings.profiles[i].values.ViewScale)
		if rig then
			if i == 1 then
				rig.setGold(settings.gold)
			end
			rig.resize(settings.profiles[i].values.ViewScale, settings.grips(i))
			actions[i] = WeaponAction.new(rig.model, loadout[i].Id)
			reloads[i] = ViewReload.new(rig.model, i == 2)
			views[i] = rig
		end
	end)
end
local arms, poseArms = require(script.Parent:WaitForChild("ViewArms")).new()
settings.changed.Event:Connect(function()
	local slot = settings.slot
	if slot == 1 and views[1] then
		views[1].setGold(settings.gold)
	end
	if views[slot] then
		views[slot].resize(settings.profiles[slot].values.ViewScale, settings.grips(slot))
	end
end)
local active = 1
local position = 1
local pose = settings.profiles[1].poses.Hip
local tacBlend = 0
local previousView: CFrame? = nil
local lag = Vector2.zero
local menus = game:GetService("GuiService")
local hud = Instance.new("ScreenGui")
hud.Name = "HipReticle"
hud.ResetOnSpawn = false
hud.ScreenInsets = Enum.ScreenInsets.None
hud.Parent = player:WaitForChild("PlayerGui")
local viewport = Instance.new("ViewportFrame")
viewport.Name = "WeaponView"
viewport.Size = UDim2.fromScale(1, 1)
viewport.BackgroundTransparency = 1
viewport.Ambient = Color3.fromRGB(152, 157, 164)
viewport.LightColor = Color3.fromRGB(244, 235, 215)
viewport.Parent = hud
local lens = Instance.new("Camera")
lens.Parent = viewport
viewport.CurrentCamera = lens
local dot = Instance.new("Frame")
dot.Name = "Dot"
dot.ZIndex = 2
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Position = UDim2.fromScale(0.5, 0.5)
dot.Size = UDim2.fromOffset(4, 4)
dot.BackgroundColor3 = Color3.new(1, 1, 1)
dot.BorderSizePixel = 0
dot.Visible = false
dot.Parent = hud
local round = Instance.new("UICorner")
round.CornerRadius = UDim.new(0.5, 0)
round.Parent = dot
local outline = Instance.new("UIStroke")
outline.Transparency = 0.35
outline.Thickness = 1
outline.Parent = dot

local ads, phase, kick, last = 0, 0, 0, 0
run:BindToRenderStep("CirrusTestView", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local camera = workspace.CurrentCamera
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local slot = if settings.open then settings.slot else if root then Slots.kind(root) else 1
	local rig = views[slot]
	local cfg = configs[slot]
	local rifle = loadout[slot]
	local poses = settings.profiles[slot].poses
	local values = settings.profiles[slot].values
	local current = if root then root:GetAttribute("WeaponSlot") or 1 else 1
	if slot ~= active or current ~= position then
		position = current
		if views[active] then
			reloads[active].reset()
			actions[active].reset()
			views[active].model.Parent = nil
		end
		active = slot
		pose, kick = poses.Hip, 0
	end
	if not c or not camera or not h or h.Health <= 0 or not rig then
		if rig then
			if rig.model.Parent then
				reloads[slot].reset()
				actions[slot].reset()
			end
			rig.model.Parent = nil
		end
		arms.Parent = nil
		pose, tacBlend, ads = poses.Hip, 0, 0
		previousView = nil
		wall = 0
		lag = Vector2.zero
		dot.Visible = false
		last = 0
		return
	end
	local model = rig.model
	if slot == 1 and not settings.open and root then
		local gold = root:GetAttribute("Gold") ~= false
		if model:GetAttribute("ActiveGold") ~= gold or settings.gold ~= gold then
			rig.setGold(gold)
			settings.gold = gold
			model:SetAttribute("ActiveGold", gold)
		end
	end
	lens.CFrame = camera.CFrame
	lens.FieldOfView = settings.values.WeaponFov
	model.Parent = viewport
	arms.Parent = viewport
	local mounted = root and mount.side(root) and not settings.open
	local preview = settings.preview
	local state = if preview ~= "" then preview else c:GetAttribute("MovementStance")
	ads = settings.viewAim
	dot.Visible = ads == 0
		and state ~= "Mantle"
		and not settings.open
		and not menus.MenuIsOpen
		and camera.CameraSubject == h
	local shots = c:GetAttribute("TestShots") or 0
	local fired = shots > last
	if fired then
		kick = if mounted then mountConfig.Recoil else 1
	end
	last = math.max(last, shots)
	kick *= math.exp(-rifle.Accuracy.VisualDecay * dt)
	local speed = math.min((c:GetAttribute("Momentum") or Vector3.zero).Magnitude / 14, 2)
	if preview ~= "" then
		speed = if preview == "Sprint" then 1.5 elseif preview == "TacSprint" then 1.85 else 0
	end
	phase += dt * (2 + speed * 6) * values.SwaySpeed
	local stability = if mounted then mountConfig.Sway else 1
	local sway = stability * values.Sway * (0.16 + speed) * (1 - ads * 0.93)
	local hip = if state == "Crouch" then poses.Crouch else poses.Hip
	if state == "TacSprint" or state == "Sprint" then
		hip = if state == "Sprint" then poses.Sprint else poses.TacSprint
	elseif state == "Dive" then
		hip *= CFrame.Angles(-0.45, 0, 0.42)
	elseif state == "Mantle" then
		hip = cfg.MantlePose
	end
	local view = camera.CFrame.Rotation
	local pitch, yaw = (previousView or view):ToObjectSpace(view):ToOrientation()
	previousView = view
	local limit = cfg.MaxTurnLag
	local rate = cfg.TurnLag / math.max(dt, 1 / 240)
	local desired = Vector2.new(math.clamp(-pitch * rate, -limit, limit), math.clamp(-yaw * rate, -limit, limit))
	lag = lag:Lerp(if settings.open then Vector2.zero else desired, 1 - math.exp(-16 * dt))
	local weight = 1 - ads * 0.93
	local blend = 1 - math.exp(-15 * dt)
	pose = pose:Lerp(hip, blend)
	tacBlend += ((if state == "TacSprint" then 1 else 0) - tacBlend) * blend
	local aimBlend = ads * ads * (3 - 2 * ads)
	local offset = pose:Lerp(poses.ADS, aimBlend)
	local first = h:GetAttribute("FirstDraw") == true
	local duration = if first then handling.FirstDraw else rifle.EquipMs / 1000
	local draw = if root and not settings.open
		then math.clamp((root:GetAttribute("EquipLeft") or 0) / duration, 0, 1)
		else 0
	local check = if first then math.sin(math.pi * math.clamp((0.72 - draw) / 0.5, 0, 1)) ^ 2 else 0
	if draw > 0 then
		local u = if first then math.clamp((draw - 0.54) / 0.46, 0, 1) else draw
		local t = u * u * (3 - 2 * u)
		offset = CFrame.new(-0.12 * check, 0.08 * check, 0.04 * check)
			* offset
			* CFrame.Angles(0.08 * check, 0.14 * check, -0.34 * check)
		offset = CFrame.new(0, -1.4 * t, 0) * offset * CFrame.Angles(-0.6 * t, 0, 0.28 * t)
	end
	local stage, remaining, empty = "Ready", 0, false
	if settings.open then
		if settings.reloadPreview ~= "" then
			empty = settings.reloadPreview == "Empty"
			stage, remaining = ViewReload.preview(rifle.ReloadMs, os.clock() - settings.reloadStart, empty)
			if remaining <= 0 then
				settings.reloadPreview = ""
			end
		end
	elseif root then
		stage = root:GetAttribute("ReloadStage") or "Ready"
		remaining = root:GetAttribute("ReloadLeft") or 0
		empty = root:GetAttribute("NeedsBolt") == true
	end
	local reload = reloads[slot]
	local motion, pull = reload.update(dt, rifle.ReloadMs, stage, remaining, empty)
	pull = math.max(pull, check * 0.8)
	local remainingInspect = if settings.open then 0 else h:GetAttribute("InspectLeft") or 0
	inspection = inspection:Lerp(inspect(remainingInspect, slot == 2), 1 - math.exp(-dt * 32))
	local target = if settings.open or mounted then 0 else mount.wall(c, camera.CFrame, slot)
	wall += (target - wall) * (1 - math.exp(-mountConfig.WallSpeed * dt))
	local weapon = MountPose.weapon
		* CFrame.new(0, -0.25 * wall, 0.32 * wall)
		* CFrame.Angles(wall * mountConfig.WallPitch, 0, 0)
		* CFrame.Angles(lag.X * weight * stability, lag.Y * weight * stability, 0)
		* offset
		* inspection
		* motion
		* CFrame.new(math.sin(phase) * sway, math.cos(phase * 2) * sway * 0.55, kick * rifle.Accuracy.VisualBack)
		* CFrame.Angles(math.rad(rifle.Accuracy.VisualKick) * kick * weight, 0, 0)
		* rig.align
	model:PivotTo(camera.CFrame * weapon)
	local action = actions[slot]
	if fired and not settings.open then
		action.fire()
	end
	local travel = action.apply(camera.CFrame * weapon, dt, pull, rig.scale / configs[slot].ViewScale)
	if fired and not settings.open then
		effects.localShot(model, rifle.Id, camera, lens.FieldOfView)
		audio.fire(rifle.Id, camera.CFrame.Position, true)
	end
	local left = weapon * rig.left
	if check > 0 then
		left = left:Lerp(weapon * rig.right + Vector3.new(-0.08, 0.22, 0.08), math.min(1, check * 2))
	end
	-- Сначала отпускаем цевьё, затем ведём предплечье по дуге ниже прицела.
	-- При обратном переходе возвращаем хват к моменту полного ADS.
	local tac = tacBlend * (1 - aimBlend)
	if tac > 0.001 then
		local release = tac * (2 - tac)
		local rest = cfg.TacLeftRest + cfg.TacLeftSwing * (math.sin(phase) * speed / 2)
		left = left:Lerp(rest, release) - Vector3.yAxis * (4 * release * (1 - release) * cfg.TacLeftDrop)
	end
	left = reload.hand(camera.CFrame, weapon, rig.right, left, stage == "MagOut" and remaining <= 0, travel)
	poseArms(camera.CFrame, left, weapon * rig.right)
end)
