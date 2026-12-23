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

local function resolveStance(context: Instance): MovementConfig.Stance
	-- Присед важнее спринта: если зажато и то и другое, персонаж приседает.
	if isActionPressed(context, "Crouch") then
		return MovementConfig.Stances.Crouch
	end
	if isActionPressed(context, "Sprint") then
		return MovementConfig.Stances.Sprint
	end
	return MovementConfig.Stances.Walk
end

local function stepPlayer(player: Player)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local context = player:FindFirstChild(InputConfig.ContextName)
	if not humanoid or not context then
		return
	end

	local stance = resolveStance(context)
	if character:GetAttribute(MovementConfig.StanceAttribute) ~= stance then
		character:SetAttribute(MovementConfig.StanceAttribute, stance)
	end

	local speed = MovementConfig.Speeds[stance]
	if humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

local function step()
	if RunService:IsServer() then
		for _, player in Players:GetPlayers() do
			stepPlayer(player)
		end
	else
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			stepPlayer(localPlayer)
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
		RunService:BindToSimulation(function(_deltaTime: number)
			step()
		end)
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
