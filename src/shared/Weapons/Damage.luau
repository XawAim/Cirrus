--!strict
local Damage = {}

local zones: { [string]: string } = {}
for _, side in { "Left", "Right" } do
	for _, segment in { "UpperArm", "LowerArm", "Hand" } do
		zones[side .. segment] = "Arms"
	end
	for _, segment in { "UpperLeg", "LowerLeg", "Foot" } do
		zones[side .. segment] = "Legs"
	end
end

function Damage.zone(name: string): string
	return zones[name] or name
end

type Profile = {
	read Damage: { [string]: number },
	read TransitionMeters: number,
	read Falloff: { { read FromMeters: number, read Damage: number } },
}

function Damage.calculate(rifle: Profile, zone: string, meters: number): number
	local base = rifle.Damage[zone]
	if not base then
		return 0
	end
	local torso = rifle.Damage.UpperTorso
	for _, band in rifle.Falloff do
		if meters <= band.FromMeters then
			break
		end
		local alpha = math.min(1, (meters - band.FromMeters) / rifle.TransitionMeters)
		torso += (band.Damage - torso) * alpha
	end
	return math.round(base * torso / rifle.Damage.UpperTorso)
end

return table.freeze(Damage)
