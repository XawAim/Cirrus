--!strict
-- Временная хореография. Время стадий приходит из той же симуляции, что и патроны.
local Pose = {}
type Timing = {
	read MagOut: number,
	read MagIn: number,
	read EmptyMagOut: number,
	read EmptyMagIn: number,
	read Bolt: number,
}

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Pose.reload(ms: Timing, stage: string, left: number, empty: boolean): (number, number, number)
	if left <= 0 then
		return 0, 0, 0
	end
	local bolt = if empty then ms.Bolt else 0
	local insert = if empty then ms.EmptyMagIn else ms.MagIn
	local remove = if empty then ms.EmptyMagOut else ms.MagOut
	local remaining = left * 1000
	if stage == "Ready" then
		local t = smooth(1 - (remaining - insert - bolt) / math.max(1, remove))
		return t, 0, 0
	elseif stage == "MagOut" then
		local t = smooth(1 - (remaining - bolt) / math.max(1, insert))
		return 1, math.sin(t * math.pi), 0
	elseif stage == "MagIn" and empty then
		local t = smooth(1 - remaining / math.max(1, bolt))
		return 1 - t, 0, math.sin(t * math.pi)
	end
	return 0, 0, 0
end

function Pose.stance(state: string, aim: number, loading: boolean): string
	if loading then
		return "Reload"
	end
	if aim > 0 then
		return "Aim"
	end
	if state == "Crouch" or state == "Slide" then
		return "Crouch"
	end
	if state == "Sprint" or state == "TacSprint" then
		return state
	end
	if state == "Prone" or state == "Dive" then
		return "Low"
	end
	return "Idle"
end
return table.freeze(Pose)
