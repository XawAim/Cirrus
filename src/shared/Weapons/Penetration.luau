--!strict
local Penetration = {}

function Penetration.remaining(power: number, resistance: number?, thickness: number): number
	if not resistance or thickness <= 0 then
		return 0
	end
	return math.max(0, power - resistance * thickness)
end

return table.freeze(Penetration)
