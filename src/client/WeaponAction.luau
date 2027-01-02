--!strict
local profiles = require(game:GetService("ReplicatedStorage").Shared.Config.WeaponAction)
local Action = {}
export type Motion = {
	fire: () -> (),
	reset: () -> (),
	apply: (CFrame, number, number, number) -> number,
}

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Action.new(model: Model, id: string): Motion
	local cfg = profiles[id]
	local pivot = model:GetPivot()
	local original: { [BasePart]: CFrame } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local name = part.Name:lower():gsub("[^%w]", "")
			if
				name:find(cfg.key, 1, true)
				and not name:find("slidestop", 1, true)
				and not name:find("sliderelease", 1, true)
			then
				original[part] = pivot:ToObjectSpace(part.CFrame)
			end
		end
	end
	local age = math.huge
	local previous = 0
	local function fire()
		if cfg.back > 0 then
			age = 0
		end
	end
	local function apply(frame: CFrame, dt: number, pull: number, scale: number): number
		local shot = 0
		if age < cfg.back + cfg.forward then
			if age < cfg.back then
				age = math.min(cfg.back, age + dt)
				shot = smooth(age / cfg.back)
			else
				age += dt
				shot = 1 - smooth((age - cfg.back) / cfg.forward)
			end
		end
		local distance = cfg.travel * scale * math.max(shot, smooth((pull - 0.45) / 0.55))
		if distance > 0 or previous > 0 then
			for part, rest in original do
				if id == "M4A1" then
					part.Transparency = if distance > 0.001 then 0 else 1
				end
				part.CFrame = frame * CFrame.new(rest.Position * scale + Vector3.xAxis * distance) * rest.Rotation
			end
		end
		previous = distance
		return distance
	end
	return {
		fire = fire,
		apply = apply,
		reset = function()
			age = math.huge
		end,
	}
end
return Action
