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

local function giveInputContext(player: Player)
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

Simulation.Initialize()
