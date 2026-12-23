--!strict
-- Клиентская точка входа прототипа Simulation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Simulation = require(Shared:WaitForChild("Simulation"))

Simulation.Initialize()
