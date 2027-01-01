--!strict
local pose = require(game:GetService("ReplicatedStorage").Shared.Weapons.ThirdPersonPose)
local ViewReload = {}
type Timing = {
	read MagOut: number,
	read MagIn: number,
	read EmptyMagOut: number,
	read EmptyMagIn: number,
	read Bolt: number,
}

function ViewReload.preview(ms: Timing, elapsed: number, empty: boolean): (string, number)
	local out = if empty then ms.EmptyMagOut else ms.MagOut
	local inserted = out + (if empty then ms.EmptyMagIn else ms.MagIn)
	local left = (inserted + (if empty then ms.Bolt else 0)) / 1000 - elapsed
	if left <= 0 then
		return "Ready", 0
	end
	return if elapsed < out / 1000 then "Ready" elseif elapsed < inserted / 1000 then "MagOut" else "MagIn", left
end

function ViewReload.new(model: Model, pistol: boolean)
	local magazine: { [BasePart]: CFrame } = {}
	local currentScale = 0
	local tilt, reach, drop, pull = 0, 0, 0, 0
	local function reset()
		tilt, reach, drop, pull = 0, 0, 0, 0
		for part, relative in magazine do
			part.LocalTransparencyModifier = 0
			part.CFrame = model:GetPivot() * relative
		end
	end
	local function update(dt: number, ms: Timing, stage: string, left: number, empty: boolean)
		local scale = model:GetScale()
		if currentScale ~= scale then
			if currentScale == 0 then
				local pivot = model:GetPivot()
				for _, part in model:GetDescendants() do
					if part:IsA("BasePart") and part.Name:lower():find("magazine", 1, true) then
						magazine[part] = pivot:ToObjectSpace(part.CFrame)
					end
				end
			else
				for part, relative in magazine do
					magazine[part] = CFrame.new(relative.Position * (scale / currentScale)) * relative.Rotation
				end
			end
			currentScale = scale
		end
		local r, d, b = pose.reload(ms, stage, left, empty)
		local blend = 1 - math.exp(-24 * dt)
		local goal = if left > 0 then 1 else 0
		tilt += (goal - tilt) * blend
		reach += (r - reach) * blend
		drop = if stage == "MagOut" and left > 0 then d else 0
		pull += (b - pull) * blend
		if tilt < 0.001 and left <= 0 then
			tilt, reach, pull = 0, 0, 0
		end
		return CFrame.new(-0.13 * tilt, 0.09 * tilt, -0.12 * tilt + 0.09 * pull) * CFrame.Angles(
			0.21 * tilt,
			0.34 * tilt,
			-0.62 * tilt
		),
			pull
	end
	local function hand(
		camera: CFrame,
		weapon: CFrame,
		right: Vector3,
		left: Vector3,
		missing: boolean,
		travel: number?
	): Vector3
		local delta = weapon:VectorToWorldSpace(Vector3.new(0, -0.85, 0) * drop)
		local pivot = camera * weapon
		for part, relative in magazine do
			part.LocalTransparencyModifier = if missing then 1 else 0
			part.CFrame = pivot * relative + camera:VectorToWorldSpace(delta)
		end
		local well = weapon * (right + Vector3.new(if pistol then 0 else -0.4, -0.15, 0.08))
		local bolt = weapon
			* (
				right
				+ Vector3.new((if pistol then 0.04 else 0.15) + (travel or 0), if pistol then 0.27 else 0.46, 0.09)
			)
		return (left:Lerp(well, reach) + delta):Lerp(bolt, pull)
	end
	return { update = update, hand = hand, reset = reset }
end
return ViewReload
