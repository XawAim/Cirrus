--!strict
-- Настройки ввода для прототипа этапа 1.
-- Код не привязан к клавишам: он работает с действиями (Sprint, Crouch),
-- а какие клавиши и кнопки геймпада их нажимают — решается здесь.

local InputConfig = {
	ContextName = "PlayContext",

	-- Действия и их привязки по умолчанию: клавиатура + геймпад.
	Actions = {
		Sprint = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 },
		Crouch = { Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonB },
	} :: { [string]: { Enum.KeyCode } },
}

return table.freeze(InputConfig)
