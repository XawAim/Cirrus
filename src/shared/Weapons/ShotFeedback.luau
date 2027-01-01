--!strict
local Feedback = {}

function Feedback.marker(zone: string, kill: boolean): string
	if kill then
		return if zone == "Head" then "HeadKill" else "Kill"
	end
	return if zone == "Head" then "Head" else "Body"
end

return table.freeze(Feedback)
