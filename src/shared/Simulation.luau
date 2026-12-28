--!strict
-- Прототип общей симуляции движения для Server Authority.
-- Один и тот же модуль запускается и на сервере, и на клиенте, и привязывает
-- расчёт движения к RunService:BindToSimulation(). Клиент предсказывает
-- движение сам, сервер считает его главным и при ошибке откатывает клиента.
--
-- Что умеет прототип: бег (Walk), спринт (Sprint) и присед (Crouch).
-- Ввод читается из InputAction, состояние хранится в атрибуте персонажа.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local InputConfig = require(script.Parent.Config.InputConfig)
local MovementConfig = require(script.Parent.Config.MovementConfig)

local Simulation = {}
local isBound = false

local function isActionPressed(context: Instance, actionName: string): boolean
	local action = context:FindFirstChild(actionName)
	if not action or not action:IsA("InputAction") then
		return false
	end
	return action:GetState() == true
end

local function pressed(c: Model, context: Instance, name: string): boolean
	local down = isActionPressed(context, name)
	local key = "Held" .. name
	local previous = c:GetAttribute(key)
	if previous ~= down then
		c:SetAttribute(key, down)
	end
	return down and not previous
end

local function stepPlayer(player: Player, dt: number)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local context = player:FindFirstChild(InputConfig.ContextName)
	if not humanoid or not context then
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local cfg = MovementConfig
	local stance = character:GetAttribute(cfg.StanceAttribute) or "Walk"
	local tac = character:GetAttribute("TacLeft") or cfg.TacDuration
	local rest = character:GetAttribute("Rest") or 0
	local move = humanoid.MoveDirection
	local velocity = root.AssemblyLinearVelocity
	local flat = velocity * Vector3.new(1, 0, 1)
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and velocity.Y < 3
	local sprint = pressed(character, context, "Sprint")
	local crouch = pressed(character, context, "Crouch")
	local jump = pressed(character, context, "Leap")
	local moving = move.Magnitude > 0.05
	if grounded then
		if not moving and (stance == "Sprint" or stance == "TacSprint") then
			stance = "Walk"
		end
		if sprint and moving then
			stance = if stance == "Sprint" and tac > 0
				then "TacSprint"
				elseif stance == "TacSprint" then stance
				else "Sprint"
		end
		if crouch then
			stance = if stance == "Crouch" then "Walk" else "Crouch"
		end
	end
	if stance == "TacSprint" then
		tac = math.max(0, tac - dt)
		if tac == 0 then
			stance = "Sprint"
		end
	end
	rest = if grounded and not moving and flat.Magnitude < 0.25 then math.min(cfg.RestTime, rest + dt) else 0
	if rest >= cfg.RestTime then
		tac = cfg.TacDuration
	end
	local speed = cfg.Speeds[stance]
	local recovery = character:GetAttribute("JumpRecovery") or 0
	local momentum = character:GetAttribute("Momentum") or flat
	if grounded then
		local desired = move * speed
		local delta = desired - flat
		local limit = (if moving then cfg.Acceleration else cfg.Brake) * dt
		momentum = if delta.Magnitude > limit then flat + delta.Unit * limit else desired
		recovery = math.max(0, recovery - dt)
		if jump and stance ~= "Crouch" then
			local factor = if recovery > 0 then cfg.RepeatPenalty else 1
			momentum *= factor
			velocity = Vector3.yAxis
				* ((cfg.JumpSpeed + cfg.JumpBonus * math.min(1, flat.Magnitude / cfg.Speeds.TacSprint)) * factor)
			recovery = cfg.JumpRecovery
		end
	else
		local cap = math.max(3, momentum.Magnitude)
		momentum += move * cfg.AirControl * dt
		if momentum.Magnitude > cap then
			momentum = momentum.Unit * cap
		end
	end
	humanoid.WalkSpeed = momentum.Magnitude
	root.AssemblyLinearVelocity = momentum + Vector3.yAxis * velocity.Y
	character:SetAttribute("Momentum", momentum)
	character:SetAttribute("JumpRecovery", recovery)
	character:SetAttribute(cfg.StanceAttribute, stance)
	character:SetAttribute("TacLeft", tac)
	character:SetAttribute("Rest", rest)
end

local function step(dt: number)
	if RunService:IsServer() then
		for _, player in Players:GetPlayers() do
			stepPlayer(player, dt)
		end
	else
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			stepPlayer(localPlayer, dt)
		end
	end
end

function Simulation.Initialize()
	if isBound then
		return
	end

	-- BindToSimulation работает только при включённом фиксированном шаге симуляции,
	-- а он включается вместе с Workspace.AuthorityMode = Server. Свойство
	-- UseFixedSimulation скриптам не видно, поэтому пробуем привязаться и ловим ошибку.
	local ok, err = pcall(function()
		RunService:BindToSimulation(step)
	end)
	if not ok then
		warn(
			"[Cirrus] Simulation: не удалось запустить симуляцию. Включите Workspace.AuthorityMode = Server (см. docs/STAGE1_PLAN.md). Подробности: "
				.. tostring(err)
		)
		return
	end

	isBound = true
end

return Simulation
