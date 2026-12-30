--!strict
-- Правила для одного экземпляра. Время и подтверждение действий задаёт вызывающая сторона.
local WeaponState = {}

export type Definition = {
	read Id: string,
	read MagazineSize: number,
	read StartingReserve: number,
	read Modes: { string },
	read RPM: number,
}

-- В Studio используем Shot<Vector3>. Время выстрела определяет сервер.
export type Shot<TVector> = {
	Origin: TVector,
	Direction: TVector,
	ServerTimeSeconds: number,
	WeaponId: string,
	AttachmentIds: { string },
}

export type Stage = "Ready" | "MagOut" | "MagIn"
export type State = {
	Definition: Definition,
	Mode: string,
	Magazine: number,
	Reserve: number,
	Reloading: boolean,
	Stage: Stage,
	NeedsBolt: boolean,
	AttachmentIds: { string },
}

function WeaponState.new(definition: Definition): State
	return {
		Definition = definition,
		Mode = definition.Modes[1],
		Magazine = definition.MagazineSize,
		Reserve = definition.StartingReserve,
		Reloading = false,
		Stage = "Ready",
		NeedsBolt = false,
		AttachmentIds = {},
	}
end

function WeaponState.canFire(state: State): boolean
	return not state.Reloading and state.Stage == "Ready" and state.Magazine > 0
end

function WeaponState.canTacSprint(state: State): boolean
	return not state.Reloading
end

-- Оба вида перезарядки проходят одну проверку. При Mount сначала снять упор.
local allowed: { [string]: boolean } = { Walk = true, Sprint = true, Crouch = true, Prone = true, Slide = true }
table.freeze(allowed)

function WeaponState.canContinueReload(stance: string): boolean
	return allowed[stance] == true
end

function WeaponState.canStartReload(stance: string, airborne: boolean): boolean
	-- Во время смены высоты при слайде проверка контакта с полом нестабильна.
	return WeaponState.canContinueReload(stance) and (stance == "Slide" or not airborne)
end

function WeaponState.beginReload(state: State, stance: string, airborne: boolean): boolean
	if state.Reloading or not WeaponState.canStartReload(stance, airborne) then
		return false
	end
	if state.Stage == "Ready" then
		if state.Magazine >= state.Definition.MagazineSize or state.Reserve <= 0 then
			return false
		end
		state.NeedsBolt = state.Magazine == 0
	end
	state.Reloading = true
	return true
end

function WeaponState.cancelReload(state: State)
	state.Reloading = false
end

-- Stage хранит последний завершённый маркер, в том числе после ручной отмены.
function WeaponState.advance(state: State, marker: "MagOut" | "MagIn" | "Bolt"): boolean
	if not state.Reloading then
		return false
	end
	if marker == "MagOut" and state.Stage == "Ready" then
		state.Reserve += state.Magazine
		state.Magazine = 0
		state.Stage = "MagOut"
		return true
	elseif marker == "MagIn" and state.Stage == "MagOut" then
		state.Magazine = math.min(state.Definition.MagazineSize, state.Reserve)
		state.Reserve -= state.Magazine
		if state.NeedsBolt then
			state.Stage = "MagIn"
			return true
		end
	elseif marker ~= "Bolt" or state.Stage ~= "MagIn" then
		return false
	end
	state.Stage = "Ready"
	state.NeedsBolt = false
	state.Reloading = false
	return true
end

return table.freeze(WeaponState)
