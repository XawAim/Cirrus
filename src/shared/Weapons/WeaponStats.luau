--!strict
-- Идеальная очередь: каждое попадание в одну зону, без пауз и регенерации.
return function(weapon: any, zone: string, meters: number, hp: number, stance: string, damage: any, accuracy: any)
	if meters > weapon.Ballistics.MaxMeters then
		return nil
	end
	local hit: number = damage.calculate(weapon, zone, meters)
	local shots = if hit > 0 then math.ceil(hp / hit) else nil
	local function diameter(bloom: number): number
		local angle = accuracy.spread(weapon.Accuracy, stance, bloom, 0)
		return 200 * meters * math.tan(math.rad(angle))
	end
	return {
		damage = hit,
		shots = shots,
		dps = hit * weapon.RPM / 60,
		ms = if shots then (shots - 1) * 60000 / weapon.RPM else nil,
		minCm = diameter(0),
		maxCm = diameter(1),
	}
end
