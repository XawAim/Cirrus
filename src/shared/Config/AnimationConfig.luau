--!strict
-- Базовые анимации огнестрельного оружия (см. docs/ANIMATIONS.md).
-- ID пустые, пока анимация не загружена в Roblox. После экспорта из Moon Animator
-- впиши rbxassetid://<ID> в поле fpp (вид от первого лица) или tpp (вид от третьего лица).

export type AnimationName =
	"equip"
	| "idle"
	| "fire"
	| "ads"
	| "reload"
	| "reload_empty"
	| "sprint"
	| "tac_sprint"
	| "inspect"

export type AnimationSlot = {
	fpp: string,
	tpp: string,
	looped: boolean,
	priority: Enum.AnimationPriority,
	markers: { string },
}

local function slot(
	fpp: string,
	tpp: string,
	looped: boolean,
	priority: Enum.AnimationPriority,
	markers: { string }
): AnimationSlot
	return {
		fpp = fpp,
		tpp = tpp,
		looped = looped,
		priority = priority,
		markers = markers,
	}
end

local AnimationConfig = {
	-- Имя слота = имя файла анимации без префикса вида (fpp_ / tpp_).
	Slots = {
		equip = slot("", "", false, Enum.AnimationPriority.Action, {}),
		idle = slot("", "", true, Enum.AnimationPriority.Idle, {}),
		fire = slot("", "", false, Enum.AnimationPriority.Action, { "ShellEject" }),
		ads = slot("", "", true, Enum.AnimationPriority.Action, {}),
		reload = slot("", "", false, Enum.AnimationPriority.Action, { "MagOut", "MagIn" }),
		reload_empty = slot("", "", false, Enum.AnimationPriority.Action, { "MagOut", "MagIn", "Bolt" }),
		sprint = slot("", "", true, Enum.AnimationPriority.Action, {}),
		tac_sprint = slot("", "", true, Enum.AnimationPriority.Action, {}),
		inspect = slot("", "", false, Enum.AnimationPriority.Action, {}),
	} :: { [AnimationName]: AnimationSlot },
}

return table.freeze(AnimationConfig)
