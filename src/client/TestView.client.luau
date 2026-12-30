--!strict
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local cfg = require(storage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TestWeapon"))
local rifle = require(storage.Shared.Config.M4A1)
local template: Instance = storage
for _, name in cfg.ModelPath do
	local child = template:WaitForChild(name, 10)
	if not child then
		warn(`[Cirrus] M4A1: нет {name} в {template:GetFullName()}`)
		return
	end
	template = child
end
assert(template:IsA("Model"), "M4A1_Mike4 должна быть моделью")
local model = template:Clone()
model.Name = "M4A1_Viewmodel"
local arms, poseArms = require(script.Parent:WaitForChild("ViewArms")).new()
local scale = cfg.Length / model:GetExtentsSize().X
local pivot = model:GetPivot()
-- Обе детали сложены в сторону приклада. Поворачиваем только копию у камеры.
for name, pos in cfg.SightHinges do
	local part = model:FindFirstChild(name, true)
	if part and part:IsA("MeshPart") then
		local hinge = pivot * CFrame.new(pos)
		part.CFrame = hinge * CFrame.Angles(0, 0, math.pi / 2) * hinge:ToObjectSpace(part.CFrame)
	else
		warn(`[Cirrus] Не найдена деталь прицела {name}`)
	end
end
local baseScale = model:GetScale() * scale
for _, part in model:GetDescendants() do
	if part:IsA("BasePart") then
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
	end
end
-- В импорте ствол направлен по локальной -X, камера смотрит вдоль -Z.
local align = CFrame.identity
local leftGrip, rightGrip = Vector3.zero, Vector3.zero
local previousScale = 0
local function resize()
	local factor = settings.values.ViewScale
	if factor == previousScale then
		return
	end
	previousScale = factor
	model:ScaleTo(baseScale * factor)
	local sight = cfg.Sight * scale * factor
	leftGrip = cfg.LeftGrip * scale * factor
	rightGrip = cfg.RightGrip * scale * factor
	align = CFrame.lookAt(sight, sight - Vector3.xAxis):Inverse()
end
settings.changed.Event:Connect(resize)
resize()
local pose = cfg.Hip
local tacBlend = 0
local previousView: CFrame? = nil
local lag = Vector2.zero
local menus = game:GetService("GuiService")
local hud = Instance.new("ScreenGui")
hud.Name = "HipReticle"
hud.ResetOnSpawn = false
hud.ScreenInsets = Enum.ScreenInsets.None
hud.Parent = player:WaitForChild("PlayerGui")
local dot = Instance.new("Frame")
dot.Name = "Dot"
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
	if not c or not camera or not h or h.Health <= 0 then
		model.Parent = nil
		arms.Parent = nil
		pose, tacBlend, ads = settings.poses.Hip, 0, 0
		previousView = nil
		lag = Vector2.zero
		dot.Visible = false
		last = 0
		return
	end
	model.Parent = camera
	arms.Parent = camera
	local preview = settings.preview
	local state = if preview ~= "" then preview else c:GetAttribute("MovementStance")
	local root = c:FindFirstChild("HumanoidRootPart")
	if preview == "" and root then
		ads = root:GetAttribute("AimProgress") or 0
	else
		local target = if preview == "ADS" then 1 else 0
		local duration = if target == 1 then cfg.AimTime else rifle.Aim.ExitMs / 1000
		ads += math.clamp(target - ads, -dt / duration, dt / duration)
	end
	dot.Visible = ads == 0
		and state ~= "Mantle"
		and not settings.open
		and not menus.MenuIsOpen
		and camera.CameraSubject == h
	local shots = c:GetAttribute("TestShots") or 0
	if shots > last then
		kick = 1
	end
	last = shots
	kick *= math.exp(-rifle.Accuracy.VisualDecay * dt)
	local speed = math.min((c:GetAttribute("Momentum") or Vector3.zero).Magnitude / 14, 2)
	if preview ~= "" then
		speed = if preview == "Sprint" then 1.5 elseif preview == "TacSprint" then 1.85 else 0
	end
	phase += dt * (2 + speed * 6) * settings.values.SwaySpeed
	local sway = settings.values.Sway * (0.16 + speed) * (1 - ads * 0.93)
	local hip = settings.poses.Hip
	if state == "TacSprint" or state == "Sprint" then
		hip = settings.poses[state]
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
	local offset = pose:Lerp(settings.poses.ADS, aimBlend)
	local weapon = CFrame.Angles(lag.X * weight, lag.Y * weight, 0)
		* offset
		* CFrame.new(math.sin(phase) * sway, math.cos(phase * 2) * sway * 0.55, kick * rifle.Accuracy.VisualBack)
		* CFrame.Angles(math.rad(rifle.Accuracy.VisualKick) * kick * weight, 0, 0)
		* align
	model:PivotTo(camera.CFrame * weapon)
	local left = weapon * leftGrip
	-- Сначала отпускаем цевьё, затем ведём предплечье по дуге ниже прицела.
	-- При обратном переходе возвращаем хват к моменту полного ADS.
	local tac = tacBlend * (1 - aimBlend)
	if tac > 0.001 then
		local release = tac * (2 - tac)
		local rest = cfg.TacLeftRest + cfg.TacLeftSwing * (math.sin(phase) * speed / 2)
		left = left:Lerp(rest, release) - Vector3.yAxis * (4 * release * (1 - release) * cfg.TacLeftDrop)
	end
	poseArms(camera.CFrame, left, weapon * rightGrip)
end)
