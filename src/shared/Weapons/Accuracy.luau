--!strict
-- Чистые расчёты в градусах. Случайные числа и состояние приходят от симуляции.
local Accuracy = {}
type Stance = { read Min: number, read Max: number, read Vertical: number, read Horizontal: number }
type Profile = {
	read Stances: { [string]: Stance },
	read Pattern: { { read Last: number, read Up: number, read Right: number } },
	read Return: { { read Last: number, read Fraction: number } },
	read Jitter: number,
	read ResetDelay: number,
	read BloomRecovery: number,
}

function Accuracy.stance(state: string, moving: boolean, airborne: boolean): string
	if state == "Dive" then
		return state
	elseif airborne then
		return "Jump"
	elseif state == "Prone" or state == "Slide" or state == "Crouch" then
		return state
	end
	return if moving then "Walk" else "Stand"
end

function Accuracy.spread(cfg: Profile, stance: string, bloom: number, ads: number): number
	local hip, sight = cfg.Stances[stance], cfg.Stances.ADS
	local a = hip.Min + (hip.Max - hip.Min) * bloom
	local b = sight.Min + (sight.Max - sight.Min) * bloom
	return a + (b - a) * ads * ads * (3 - 2 * ads)
end

function Accuracy.decay(cfg: Profile, bloom: number, age: number, dt: number): number
	local elapsed = math.clamp(age - cfg.ResetDelay, 0, dt)
	return math.max(0, bloom - elapsed / cfg.BloomRecovery)
end

function Accuracy.kick(cfg: Profile, stance: string, index: number, noiseX: number, noiseY: number): (number, number)
	local row = cfg.Pattern[#cfg.Pattern]
	for _, phase in cfg.Pattern do
		if index <= phase.Last then
			row = phase
			break
		end
	end
	local scale = cfg.Stances[stance]
	return (row.Right + row.Up * cfg.Jitter * noiseX) * scale.Horizontal,
		row.Up * (1 + cfg.Jitter * noiseY) * scale.Vertical
end

function Accuracy.fraction(cfg: Profile, count: number): number
	for _, row in cfg.Return do
		if count <= row.Last then
			return row.Fraction
		end
	end
	return 0
end

-- Мышь может погасить накопленный увод, но не развернуть автодоводку.
function Accuracy.compensate(remaining: number, input: number): number
	if remaining * input >= 0 then
		return remaining
	end
	return math.sign(remaining) * math.max(0, math.abs(remaining) - math.abs(input))
end

return table.freeze(Accuracy)
