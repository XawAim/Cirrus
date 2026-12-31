--!strict
local player = game:GetService("Players").LocalPlayer
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local config = require(
	game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("InputConfig")
)
local context = player:WaitForChild(config.ContextName)
local actions: { [string]: InputAction } = {}
for name, keys in config.Actions do
	if #keys == 0 then
		actions[name] = context:WaitForChild(name) :: InputAction
	end
end
local function apply()
	local choices = settings.controls
	for mode, name in { "HoldSprint", "AutoSprint", "AutoTacSprint" } do
		actions[name]:Fire(choices.RunMode == mode)
	end
	for _, name in { "HoldCrouch", "LowExit", "ToggleAim", "ManualReloadOnly" } do
		actions[name]:Fire(choices[name] == 1)
	end
end
settings.controlsChanged.Event:Connect(apply)
player.CharacterAdded:Connect(apply)
apply()
