--!strict
-- Черновые настройки движения для прототипа Server Authority.
-- Все числа — [предложение]: тимлиды их ещё не утверждали.

export type Stance = "Walk" | "Sprint" | "Crouch"

local MovementConfig = {
	-- Имя атрибута на персонаже, через который синхронизируется состояние стойки.
	StanceAttribute = "MovementStance",

	Stances = {
		Walk = "Walk" :: Stance,
		Sprint = "Sprint" :: Stance,
		Crouch = "Crouch" :: Stance,
	},

	-- Скорости в «студах» в секунду (1 студ ≈ 28 см).
	Speeds = {
		Walk = 16,
		Sprint = 24,
		Crouch = 8,
	} :: { [Stance]: number },
}

return table.freeze(MovementConfig)
