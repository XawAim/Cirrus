--!strict
local Aim = {}
type Timing = { read EnterMs: number, read SlideMs: number, read ExitMs: number }

function Aim.intent(toggle: boolean, previous: boolean, held: boolean, tapped: boolean, blocked: boolean): boolean
	if blocked then
		return false
	end
	return if toggle then previous ~= tapped else held
end

function Aim.progress(timing: Timing, progress: number, active: boolean, stance: string, dt: number): number
	local duration = if not active then timing.ExitMs elseif stance == "Slide" then timing.SlideMs else timing.EnterMs
	return math.clamp(progress + (if active then 1 else -1) * dt * 1000 / duration, 0, 1)
end

function Aim.blend(progress: number): number
	return progress * progress * (3 - 2 * progress)
end

-- Кратность относится к видимому размеру цели, а не к отношению углов.
function Aim.fov(base: number, zoom: number, independent: boolean, progress: number): number
	local reference = if independent then 80 else base
	local target = math.deg(2 * math.atan(math.tan(math.rad(reference) / 2) / zoom))
	return base + (target - base) * Aim.blend(progress)
end

function Aim.sensitivity(multiplier: number, progress: number): number
	return 1 + (multiplier - 1) * Aim.blend(progress)
end

function Aim.rotation(previous: number, current: number, multiplier: number): number
	local delta = (current - previous + math.pi) % (2 * math.pi) - math.pi
	return previous + delta * multiplier
end

return table.freeze(Aim)
