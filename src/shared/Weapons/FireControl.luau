--!strict
local FireControl = {}

-- Остаток шага переносится на следующий выстрел только внутри очереди.
-- При 60 Гц интервалы 4 и 5 шагов чередуются, среднее — 75 мс.
function FireControl.step(delay: number, dt: number, interval: number, requested: boolean): (boolean, number)
	local remaining = if delay > 0 then delay - dt else 0
	if requested and remaining <= 1e-6 then
		return true, math.max(0, interval + remaining)
	end
	return false, math.max(0, remaining)
end

function FireControl.refill(mag: number, reserve: number, capacity: number): (number, number)
	local count = math.min(capacity - mag, reserve)
	return mag + count, reserve - count
end

return table.freeze(FireControl)
