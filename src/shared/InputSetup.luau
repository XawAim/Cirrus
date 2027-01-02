--!strict
-- Создаёт набор действий ввода (InputContext) для игрока.
-- Вызывается только на сервере: готовый контекст кладётся игроку и
-- синхронизируется, поэтому его видят и сервер, и клиент.

local InputConfig = require(script.Parent.Config.InputConfig)

local InputSetup = {}

function InputSetup.createContext(): InputContext
	local context = Instance.new("InputContext")
	context.Name = InputConfig.ContextName
	context.Priority = 2000
	context.Sink = true
	context.Enabled = true

	for actionName, keys in InputConfig.Actions do
		local action = Instance.new("InputAction")
		action.Name = actionName
		action.Type = if actionName == "WheelSwap" then Enum.InputActionType.Direction1D else Enum.InputActionType.Bool
		action.Enabled = true
		action.Parent = context

		for _, keyCode in keys do
			local binding = Instance.new("InputBinding")
			binding.Name = keyCode.Name
			binding.KeyCode = keyCode
			binding.Parent = action
		end
	end

	return context
end

return InputSetup
