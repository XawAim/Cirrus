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

return table.freeze(Feedback)
