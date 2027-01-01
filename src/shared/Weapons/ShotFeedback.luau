--!strict
local Feedback = {}

function Feedback.marker(zone: string, kill: boolean): string
	if kill then
		return if zone == "Head" then "HeadKill" else "Kill"
	end
	return if zone == "Head" then "Head" else "Body"
end

function Feedback.tracer(count: number, every: number): boolean
	return count > 0 and every > 0 and count % every == 0
end

function Feedback.band(meters: number, near: number, medium: number): string
	if meters <= near then
		return "Near"
	end
	return if meters <= medium then "Medium" else "Far"
end

-- Проекция на пройденный отрезок. За точкой остановки пули пролёта нет.
function Feedback.pass(start: Vector3, finish: Vector3, listener: Vector3, radius: number): Vector3?
	local segment = finish - start
	local size = segment:Dot(segment)
	if size < 1e-8 then
		return nil
	end
	local t = (listener - start):Dot(segment) / size
	if t < 0 or t >= 1 then
		return nil
	end
	local point = start + segment * t
	return if (listener - point).Magnitude <= radius then point else nil
end

return table.freeze(Feedback)
