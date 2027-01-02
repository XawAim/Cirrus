--!strict
-- Простые временные эффекты до получения моделей и текстур группы.
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config.ShotEffects)
local effects = {}
local folder = Instance.new("Folder")
folder.Name = "LocalShotEffects"
folder.Parent = workspace
local warm = Color3.fromRGB(255, 192, 89)
local dust = Color3.fromRGB(174, 161, 145)
local rng = Random.new()
type Item = {
	part: Part,
	start: number,
	life: number,
	frame: CFrame,
	velocity: Vector3,
	gravity: number,
	spin: number,
	alpha: number,
}
local live: { [Part]: Item } = {}
local function pool(cap: number)
	local parts: { Part } = {}
	local index = 0
	return function(
		size: Vector3,
		color: Color3,
		frame: CFrame,
		life: number,
		neon: boolean,
		velocity: Vector3?,
		gravity: number?,
		spin: number?,
		alpha: number?
	): Part
		index = index % cap + 1
		local part = parts[index]
		if not part then
			part = Instance.new("Part")
			part.Anchored = true
			part.CanTouch = false
			part.CanCollide = false
			part.CanQuery = false
			part.CastShadow = false
			parts[index] = part
		end
		part.Size = size
		part.Color = color
		part.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
		part.CFrame = frame
		part.Transparency = alpha or 0
		part.Parent = folder
		live[part] = {
			part = part,
			start = os.clock(),
			life = life,
			frame = frame,
			velocity = velocity or Vector3.zero,
			gravity = gravity or 0,
			spin = spin or 0,
			alpha = alpha or 0,
		}
		return part
	end
end
local flash, brass, marks, chips, streak = pool(16), pool(18), pool(80), pool(96), pool(20)
local smoke = pool(24)
local last, burst, lastId = 0, 0, ""
local function puff(position: Vector3, amount: number)
	local anchor = smoke(Vector3.one * 0.04, dust, CFrame.new(position), 0.6, false, nil, nil, nil, 1)
	local emitter = anchor:FindFirstChildOfClass("ParticleEmitter")
	if not emitter then
		emitter = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
		emitter.Lifetime = NumberRange.new(0.2, 0.55)
		emitter.Speed = NumberRange.new(0.4, 1.6)
		emitter.SpreadAngle = Vector2.new(30, 30)
		emitter.Size = NumberSequence.new(0.13, 0.63)
		emitter.Transparency = NumberSequence.new(0.84, 1)
		emitter.Parent = anchor
	end
	emitter:Emit(amount)
end
local function muzzle(position: Vector3, dir: Vector3)
	flash(
		Vector3.new(0.11, 0.11, 0.46),
		warm,
		CFrame.lookAt(position, position + dir) * CFrame.new(0, 0, -0.2),
		0.047,
		true
	)
end
local function point(model: Model, name: string, fallback: Vector3): Vector3
	local object = model:FindFirstChild(name, true)
	if object and object:IsA("Attachment") then
		return object.WorldPosition
	end
	if object and object:IsA("BasePart") then
		return object.Position
	end
	return fallback
end
function effects.localShot(model: Model, id: string, camera: Camera, weaponFov: number)
	local box, size = model:GetBoundingBox()
	local tip = point(model, "Muzzle", box.Position - box.RightVector * size.X * 0.5)
	local port = point(model, "ShellEject", box.Position + box.LookVector * size.Z * 0.45)
	-- Вспышка и гильза живут в мире. Совмещаем их с проекцией отдельной камеры.
	local ratio = math.tan(math.rad(camera.FieldOfView / 2)) / math.tan(math.rad(weaponFov / 2))
	local function project(pos: Vector3): Vector3
		local p = camera.CFrame:PointToObjectSpace(pos)
		return camera.CFrame:PointToWorldSpace(Vector3.new(p.X * ratio, p.Y * ratio, p.Z))
	end
	tip, port = project(tip), project(port)
	local now = os.clock()
	burst = if now - last < cfg.BurstGap and lastId == id then burst + 1 else 1
	last, lastId = now, id
	muzzle(tip, camera.CFrame.LookVector)
	puff(tip, if burst >= cfg.BurstShots then 4 else 1)
	local velocity = camera.CFrame.RightVector * rng:NextNumber(5, 9) + Vector3.yAxis * 3
	brass(Vector3.new(0.04, 0.04, 0.12), Color3.fromRGB(191, 147, 75), CFrame.new(port), 0.45, false, velocity, 36, 25)
end
function effects.remoteShot(position: Vector3, direction: Vector3, model: Model?)
	if not model then
		muzzle(position + direction * 2, direction)
		return
	end
	local box, size = model:GetBoundingBox()
	local tip = point(model, "Muzzle", box.Position - box.RightVector * size.X * 0.5)
	local port = point(model, "ShellEject", box.Position + box.LookVector * size.Z * 0.45)
	muzzle(tip, direction)
	puff(tip, 1)
	local velocity = box.LookVector * rng:NextNumber(5, 9) + Vector3.yAxis * 3
	brass(Vector3.new(0.04, 0.04, 0.12), Color3.fromRGB(191, 147, 75), CFrame.new(port), 0.45, false, velocity, 36, 25)
end
function effects.impact(pos: Vector3, normal: Vector3, material: string)
	local body = material == "Body"
	local spark = material == "Metal" or material == "DiamondPlate" or material == "CorrodedMetal"
	if not body then
		marks(
			Vector3.new(0.105, 0.105, 0.012),
			Color3.fromRGB(44, 39, 34),
			CFrame.lookAt(pos + normal * 0.01, pos + normal),
			cfg.MarkSeconds,
			false
		)
		if not spark then
			puff(pos, 3)
		end
	end
	for _ = 1, if spark then 6 else 3 do
		local velocity = normal * rng:NextNumber(1, 4) + rng:NextUnitVector() * 3
		chips(
			Vector3.new(0.035, 0.035, if spark then 0.19 else 0.05),
			if spark then warm elseif body then Color3.fromRGB(167, 61, 49) else dust,
			CFrame.lookAt(pos, pos + velocity),
			0.16,
			spark,
			velocity,
			17
		)
	end
end
function effects.tracer(start: Vector3, finish: Vector3)
	local distance = (finish - start).Magnitude
	if distance < 1 then
		return
	end
	streak(
		Vector3.new(0.023, 0.023, distance),
		warm,
		CFrame.lookAt((start + finish) * 0.5, finish),
		0.065,
		true,
		nil,
		nil,
		nil,
		0.35
	)
end
game:GetService("RunService").RenderStepped:Connect(function()
	local now = os.clock()
	for part, item in live do
		local t = now - item.start
		if t >= item.life then
			part.Parent = nil
			live[part] = nil
		else
			if item.velocity ~= Vector3.zero then
				part.CFrame = item.frame * CFrame.Angles(t * item.spin, t * item.spin, 0)
					+ item.velocity * t
					- Vector3.yAxis * (0.5 * item.gravity * t * t)
			end
			part.Transparency = item.alpha + (1 - item.alpha) * (t / item.life) ^ 4
		end
	end
end)
return effects
