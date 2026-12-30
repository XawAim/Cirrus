--!strict
-- Серверная точка входа прототипа Simulation.
-- 1. Создаёт каждому игроку InputContext с действиями Sprint и Crouch.
-- 2. Запускает общую симуляцию движения.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local InputConfig = require(Shared:WaitForChild("Config"):WaitForChild("InputConfig"))
local InputSetup = require(Shared:WaitForChild("InputSetup"))
local Simulation = require(Shared:WaitForChild("Simulation"))
local Combat = require(script.Parent.Combat)

local function prepareCharacter(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root or not root:IsA("BasePart") or root:FindFirstChild("TravelLock") then
		return
	end
	local anchor = Instance.new("Attachment")
	anchor.Name = "TravelAnchor"
	anchor.Parent = root
	local lock = Instance.new("LinearVelocity")
	lock.Name = "TravelLock"
	lock.Enabled = false
	lock.Attachment0 = anchor
	lock.RelativeTo = Enum.ActuatorRelativeTo.World
	lock.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lock.PrimaryTangentAxis = Vector3.xAxis
	lock.SecondaryTangentAxis = Vector3.zAxis
	lock.ForceLimitsEnabled = true
	lock.MaxForce = 30000
	lock.Parent = root
end

local function giveInputContext(player: Player)
	player.CharacterAdded:Connect(prepareCharacter)
	if player.Character then
		task.spawn(prepareCharacter, player.Character)
	end
	if player:FindFirstChild(InputConfig.ContextName) then
		return
	end
	local context = InputSetup.createContext()
	context.Parent = player
end

Players.PlayerAdded:Connect(giveInputContext)
for _, player in Players:GetPlayers() do
	giveInputContext(player)
end

Combat.start()
Simulation.Initialize(Combat.shoot)
