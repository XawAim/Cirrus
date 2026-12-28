--!strict
local storage = game:GetService("ReplicatedStorage")
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local cfg = require(storage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("TestWeapon"))
local template = storage:FindFirstChild(cfg.Model)
local model = if template and template:IsA("Model") then template:Clone() else Instance.new("Model")
model.Name = "TestView"
if not model:FindFirstChildWhichIsA("BasePart", true) then
	-- Техническая планка с мушкой для проверки прицела до импорта FBX.
	local function marker(size: Vector3, pos: Vector3, color: Color3)
		local p = Instance.new("Part")
		p.Size = size
		p.Position = pos
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = model
	end
	local dark = Color3.fromRGB(40, 45, 49)
	marker(Vector3.new(0.22, 0.27, 1.6), Vector3.new(0, -0.24, -0.35), dark)
	marker(Vector3.new(0.035, 0.115, 0.04), Vector3.new(0, -0.06, -1.1), Color3.fromRGB(255, 153, 55))
	for _, x in { -1, 1 } do
		marker(Vector3.new(0.025, 0.09, 0.06), Vector3.new(x * 0.05, -0.06, 0), dark)
	end
	model.WorldPivot = CFrame.identity
end
for _, part in model:GetDescendants() do
	if part:IsA("BasePart") then
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
	end
end
local sight = model:FindFirstChild("Sight", true)
local align = if sight and sight:IsA("Attachment")
	then sight.WorldCFrame:ToObjectSpace(model:GetPivot())
	else CFrame.identity
local ads, phase, kick, last = 0, 0, 0, 0
run:BindToRenderStep("CirrusTestView", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = workspace.CurrentCamera
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not c or not camera or not h or h.Health <= 0 then
		model.Parent = nil
		last = 0
		return
	end
	model.Parent = camera
	local state = c:GetAttribute("MovementStance")
	local target = if c:GetAttribute("Aiming") then 1 else 0
	local duration = if state == "Slide" then cfg.SlideAimTime else cfg.AimTime
	ads += math.clamp(target - ads, -dt / duration, dt / duration)
	local shots = c:GetAttribute("TestShots") or 0
	if shots > last then
		kick = 1
	end
	last = shots
	kick *= math.exp(-17 * dt)
	local speed = math.min((c:GetAttribute("Momentum") or Vector3.zero).Magnitude / 14, 2)
	phase += dt * (2 + speed * 6)
	local sway = cfg.Sway * (0.16 + speed) * (1 - ads * 0.93)
	local hip = CFrame.new(0.45, -0.35, -0.95)
	if state == "TacSprint" then
		hip *= CFrame.Angles(0.82, 0, 0.25)
	elseif state == "Sprint" then
		hip *= CFrame.Angles(-0.23, 0.22, 0.14)
	elseif state == "Dive" then
		hip *= CFrame.Angles(-0.45, 0, 0.42)
	end
	local offset = hip:Lerp(CFrame.new(0, 0, -0.72), ads)
	model:PivotTo(
		camera.CFrame
			* offset
			* CFrame.new(math.sin(phase) * sway, math.cos(phase * 2) * sway * 0.55, kick * 0.1)
			* CFrame.Angles(kick * 0.06, 0, 0)
			* align
	)
end)
