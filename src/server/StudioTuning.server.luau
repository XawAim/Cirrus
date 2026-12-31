--!strict
if game:GetService("RunService"):IsStudio() then
	local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
	local tuning = require(shared:WaitForChild("Weapons"):WaitForChild("StudioTuning"))
	tuning.startServer()
end
