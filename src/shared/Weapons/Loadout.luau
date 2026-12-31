--!strict
local run = game:GetService("RunService")
if run:IsStudio() and run:IsRunning() then
	return require(script.Parent:WaitForChild("StudioTuning")).loadout
end
local config = script.Parent.Parent.Config
return table.freeze({ require(config:WaitForChild("M4A1")), require(config:WaitForChild("M19")) })
