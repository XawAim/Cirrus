--!strict
local shotAudio = require(script.Parent:WaitForChild("ShotAudio"))
-- Принудительный вид от первого лица.
-- StarterPlayer.CameraMode задаёт режим при входе, а контроллер возвращает его,
-- если другой скрипт попытается переключить камеру.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local config = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("MovementConfig")
)

local localPlayer = Players.LocalPlayer
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local recoil = require(script.Parent:WaitForChild("Recoil"))
local MountPose = require(script.Parent.MountPose)
local Mount = require(game:GetService("ReplicatedStorage").Shared.Weapons.Mount)
local Aim = require(game:GetService("ReplicatedStorage").Shared.Weapons.Aim)
-- Измеряем только поворот штатной камеры, до наклона, отдачи и тряски.
local beforeInput: CFrame? = nil
RunService:BindToRenderStep("CirrusBeforeLook", Enum.RenderPriority.Camera.Value - 1, function()
	local camera = workspace.CurrentCamera
	beforeInput = if camera and settings.inputScale ~= 1 then camera.CFrame else nil
end)
local input = game:GetService("UserInputService")
local menus = game:GetService("GuiService")
local function updateCursor()
	input.MouseIconEnabled = settings.open or menus.MenuIsOpen or input:GetFocusedTextBox() ~= nil
end
settings.changed.Event:Connect(updateCursor)
menus:GetPropertyChangedSignal("MenuIsOpen"):Connect(updateCursor)
input.TextBoxFocused:Connect(updateCursor)
input.TextBoxFocusReleased:Connect(function()
	task.defer(updateCursor)
end)
updateCursor()

local function lockFirstPerson()
	if localPlayer.CameraMode ~= Enum.CameraMode.LockFirstPerson then
		localPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end

lockFirstPerson()
localPlayer:GetPropertyChangedSignal("CameraMode"):Connect(lockFirstPerson)

-- После штатной камеры, перед отрисовкой оружия. Высоту считаем от пола,
-- чтобы анимация головы и поворот тела на спину не сдвигали линию взгляда.
local previous: Model? = nil
local lastStance = ""
local startY, lastY, elapsed = 0, 0, 0
local jumpOffset: number? = nil
local roll, fall, landingPhase, impact = 0, 0, 1, 0
local ground = RaycastParams.new()
ground.RespectCanCollide = true
RunService:BindToRenderStep("CirrusEyes", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local c = localPlayer.Character
	local camera = workspace.CurrentCamera
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if
		not camera
		or not c
		or not root
		or not root:IsA("BasePart")
		or not h
		or h.Health <= 0
		or camera.CameraSubject ~= h
	then
		return
	end
	local start = beforeInput
	if start and camera.CameraType == Enum.CameraType.Custom then
		local pitch, yaw = start:ToOrientation()
		local x, y, z = camera.CFrame:ToOrientation()
		local scale = settings.inputScale
		local limited = math.clamp(Aim.rotation(pitch, x, scale), -math.rad(80), math.rad(80))
		camera.CFrame = CFrame.new(camera.CFrame.Position)
			* CFrame.fromOrientation(limited, Aim.rotation(yaw, y, scale), z)
	end
	local state = c:GetAttribute("MovementStance") or "Walk"
	if settings.preview == "Slide" then
		state = "Slide"
	end
	local mode = if state == "Prone"
		then "low"
		elseif state == "Slide" then "slide"
		elseif state == "Crouch" then "mid"
		else "up"
	local base = camera.CFrame.Position.Y
	if previous ~= c then
		roll, fall, landingPhase, impact = 0, 0, 1, 0
		previous = c
		ground.FilterDescendantsInstances = { c }
		lastY = base
		lastStance = "up"
		jumpOffset = nil
		elapsed = config.StanceTime
	end
	if mode ~= lastStance then
		-- При отрыве сразу следуем за телом, сглаживаем только смену высоты глаз.
		jumpOffset = if lastStance == "slide"
				and mode == "up"
				and c:GetAttribute("JumpActive")
			then lastY - base
			else nil
		startY, elapsed, lastStance = lastY, 0, mode
	end
	local target = base
	if mode == "low" or mode == "slide" then
		local hit = workspace:Raycast(root.Position, -Vector3.yAxis * 3.25, ground)
		local floor = if hit then hit.Position.Y else root.Position.Y - root.Size.Y / 2 - h.HipHeight
		target = floor + (if mode == "slide" then settings.values.SlideEyes else config.ProneEyes)
	end
	local duration = if mode == "low" and (c:GetAttribute("DropLeft") or 0) > 0
		then config.SlideDropTime
		elseif mode == "slide" then config.SlideCameraTime
		else config.StanceTime
	elapsed = math.min(duration, elapsed + dt)
	local t = elapsed / duration
	local from = if jumpOffset then base + jumpOffset else startY
	lastY = from + (target - from) * t * t * (3 - 2 * t)
	if t >= 1 then
		jumpOffset = nil
	end
	camera.CFrame += Vector3.yAxis * (lastY - base)
	if not settings.open and camera.CameraType ~= Enum.CameraType.Scriptable then
		recoil.apply(camera, root, c:GetAttribute("TestShots") or 0, dt)
		local anchor = Mount.side(root) and root:GetAttribute("MountAnchor")
		if anchor then
			camera.CFrame = Mount.limit(anchor, camera.CFrame)
		end
	end
	local lateral = math.clamp(root.AssemblyLinearVelocity:Dot(camera.CFrame.RightVector) / 18, -1, 1)
	local lean = if state == "Slide" then -config.SlideRoll else -lateral * config.StrafeRoll
	if c:GetAttribute("Aiming") then
		lean *= 0.28
	end
	if settings.open then
		lean = 0
	end
	roll += (lean - roll) * (1 - math.exp(-12 * dt))
	if h.FloorMaterial == Enum.Material.Air or c:GetAttribute("JumpActive") or state == "Dive" then
		fall = math.max(fall, -root.AssemblyLinearVelocity.Y)
	elseif fall > 0 then
		if fall > 12 then
			landingPhase = 0
			impact = math.clamp(fall / 32, 0, 1) * config.LandingRoll
		end
		fall = 0
	end
	-- Крен вокруг линии взгляда сохраняет позицию камеры и направление прицела.
	landingPhase = math.min(1, landingPhase + dt / config.LandingTime)
	local shake = impact * math.sin(landingPhase * 2 * math.pi) * (1 - landingPhase)
	camera.CFrame =
		MountPose.camera(root, camera.CFrame, dt, not settings.open and camera.CameraType ~= Enum.CameraType.Scriptable)
	camera.CFrame *= CFrame.Angles(0, 0, roll + shake + shotAudio.roll())
end)
