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
export type ReloadState = {
	Definition: Definition,
	Magazine: number,
	Reserve: number,
	Reloading: boolean,
	Stage: Stage,
	NeedsBolt: boolean,
}
export type State = ReloadState & {
	Mode: string,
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

function WeaponState.canFire(state: ReloadState): boolean
	return not state.Reloading and state.Stage == "Ready" and state.Magazine > 0
end

function WeaponState.canCancelReloadForFire(state: ReloadState): boolean
	-- После снятия магазина и до завершения затвора Fire не прерывает перезарядку.
	return state.Reloading and state.Stage == "Ready" and state.Magazine > 0
end

function WeaponState.canTacSprint(state: ReloadState): boolean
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

function WeaponState.wantsAutoReload(
	magazine: number,
	reserve: number,
	stage: Stage,
	paused: boolean,
	manualOnly: boolean
): boolean
	return magazine == 0 and reserve > 0 and stage == "Ready" and not paused and not manualOnly
end

function WeaponState.beginReload(state: ReloadState, stance: string, airborne: boolean): boolean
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

function WeaponState.cancelReload(state: ReloadState)
	state.Reloading = false
end

-- Stage хранит последний завершённый маркер, в том числе после ручной отмены.
function WeaponState.advance(state: ReloadState, marker: "MagOut" | "MagIn" | "Bolt"): boolean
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

type ReloadMs = {
	read MagOut: number,
	read MagIn: number,
	read EmptyMagOut: number,
	read EmptyMagIn: number,
	read Bolt: number,
}

-- Остаток и два порога в секундах. Сохраняем их при старте, чтобы изменение
-- профиля в Studio не сдвигало маркеры уже начатой перезарядки.
function WeaponState.reloadTiming(state: ReloadState, ms: ReloadMs): (number, number, number)
	local removal = if state.NeedsBolt then ms.EmptyMagOut else ms.MagOut
	local insertion = if state.NeedsBolt then ms.EmptyMagIn else ms.MagIn
	local bolt = if state.NeedsBolt then ms.Bolt else 0
	local left = bolt
	if state.Stage ~= "MagIn" then
		left += insertion
	end
	if state.Stage == "Ready" then
		left += removal
	end
	return left / 1000, (insertion + bolt) / 1000, bolt / 1000
end

function WeaponState.tickReload(state: ReloadState, left: number, dt: number, afterOut: number, afterIn: number): number
	if not state.Reloading then
		return 0
	end
	left -= dt
	-- Один шаг симуляции может пересечь несколько маркеров короткой перезарядки.
	if state.Stage == "Ready" and left <= afterOut + 1e-6 then
		WeaponState.advance(state, "MagOut")
	end
	if state.Stage == "MagOut" and left <= afterIn + 1e-6 then
		WeaponState.advance(state, "MagIn")
	end
	if state.Stage == "MagIn" and left <= 1e-6 then
		WeaponState.advance(state, "Bolt")
	end
	return if state.Reloading then left else 0
end

return table.freeze(WeaponState)
