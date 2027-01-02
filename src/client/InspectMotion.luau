--!strict
local duration = require(game:GetService("ReplicatedStorage").Shared.Config.Handling).Inspect
local function smooth(t: number): number
	local x = math.clamp(t, 0, 1)
	return x * x * x * (10 + x * (6 * x - 15))
end
-- Две стороны корпуса, короткая пауза у прицела и возврат в хват.
return function(left: number, pistol: boolean): CFrame
	if left <= 0 then
		return CFrame.identity
	end
	local t = 1 - left / duration
	local lift = smooth(t / 0.2) * (1 - smooth((t - 0.8) / 0.2))
	local side = smooth((t - 0.04) / 0.22) - 1.76 * smooth((t - 0.39) / 0.23) + 0.76 * smooth((t - 0.76) / 0.22)
	local tilt = math.sin(t * math.pi * 3) * lift
	local yaw = if pistol then 0.89 else 0.62
	return CFrame.new(-0.24 * lift + 0.06 * side, 0.14 * lift + 0.04 * tilt, 0.07 * lift)
		* CFrame.Angles(0.16 * lift + 0.09 * tilt, side * yaw, -side * 0.74)
end
