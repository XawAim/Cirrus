--!strict
local Trajectory = {}
type Profile = {
	read InstantMeters: number,
	read SpeedMetersPerSecond: number,
	read MaxMeters: number,
	read DropStartMeters: number,
	read Gravity: number,
}

function Trajectory.distance(profile: Profile, age: number): number
	return math.min(profile.MaxMeters, profile.InstantMeters + age * profile.SpeedMetersPerSecond)
end

function Trajectory.drop(profile: Profile, meters: number): number
	local seconds = math.max(0, meters - profile.DropStartMeters) / profile.SpeedMetersPerSecond
	return 0.5 * profile.Gravity * seconds * seconds
end

return table.freeze(Trajectory)
