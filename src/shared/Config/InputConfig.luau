--!strict
-- Настройки ввода для прототипа этапа 1.
-- Код не привязан к клавишам: он работает с действиями (Sprint, Crouch),
-- а какие клавиши и кнопки геймпада их нажимают — решается здесь.

local InputConfig = {
	ContextName = "PlayContext",

	-- Действия и их привязки по умолчанию: клавиатура + геймпад.
	Actions = {
		-- Состояния из F4. InputAction:Fire передаёт выбор в симуляцию без клавиш.
		HoldSprint = {},
		AutoSprint = {},
		AutoTacSprint = {},
		HoldCrouch = {},
		LowExit = {},
		ToggleAim = {},
		ManualReloadOnly = {},
		Leap = { Enum.KeyCode.Space },
		Prone = { Enum.KeyCode.X },
		Aim = { Enum.KeyCode.MouseRightButton, Enum.KeyCode.ButtonL2 },
		Fire = { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 },
		Mount = { Enum.KeyCode.E, Enum.KeyCode.ButtonL1 },
		Inspect = { Enum.KeyCode.V, Enum.KeyCode.ButtonR3 },
		FireMode = { Enum.KeyCode.B, Enum.KeyCode.DPadLeft },
		Pickup = { Enum.KeyCode.F, Enum.KeyCode.DPadRight },
		GoldPreview = {},
		WheelSwap = { Enum.KeyCode.MouseWheel },
		ToggleWheel = { Enum.KeyCode.K },
		Primary = { Enum.KeyCode.One },
		Secondary = { Enum.KeyCode.Two },
		SwapWeapon = { Enum.KeyCode.ButtonY },
		Reload = { Enum.KeyCode.R, Enum.KeyCode.ButtonX },
		Sprint = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 },
		Crouch = { Enum.KeyCode.C, Enum.KeyCode.ButtonB },
	} :: { [string]: { Enum.KeyCode } },
}

return table.freeze(InputConfig)
