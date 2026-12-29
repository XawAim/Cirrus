--!strict
-- Тестовые руки у камеры. Два жёстких блока на сторону, без кистей.
local ViewArms = {}
local length = 1.49
local overlap = 0.09

local function block(parent: Model, name: string, width: number, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = Vector3.new(width, length + overlap, width)
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

local function joint(part: Part, name: string, y: number)
	local point = Instance.new("Attachment")
	point.Name = name
	point.Position = Vector3.new(0, y, 0)
	point.Parent = part
end

local function arm(model: Model, side: string, sign: number)
	local upper = block(model, side .. "UpperArm", 0.59, Color3.fromRGB(74, 79, 65))
	local lower = block(model, side .. "LowerArm", 0.54, Color3.fromRGB(99, 102, 83))
	local half = (length + overlap) / 2
	joint(upper, "Shoulder", half)
	joint(upper, "Elbow", half - length)
	joint(lower, "Elbow", length - half)
	joint(lower, "Grip", -half)
	joint(lower, "WristAccessory", -half + 0.2)
	local shoulder = Vector3.new(sign * 0.85, -0.67, 0.38)
	local bend = Vector3.new(sign * 0.65, -1, 0.12)

	return function(camera: CFrame, grip: Vector3)
		-- Для двух равных сегментов локоть лежит на серединном перпендикуляре.
		-- В крайних позах F4 сдвигаем невидимое плечо, сохраняя длину и хват.
		local delta = grip - shoulder
		local distance = delta.Magnitude
		local axis = if distance > 0.001 then delta / distance else -Vector3.zAxis
		local reach = math.clamp(distance / 2, 0.05, length - 0.001)
		local normal = axis:Cross(bend)
		if normal.Magnitude < 0.001 then
			normal = axis:Cross(Vector3.zAxis)
		end
		local right = normal.Unit
		local elbow = grip - axis * reach + right:Cross(axis) * math.sqrt(length * length - reach * reach)
		local upperAxis = (grip - axis * (2 * reach) - elbow).Unit
		local lowerAxis = (elbow - grip).Unit
		upper.CFrame = camera * CFrame.fromMatrix(elbow + upperAxis * (length - half), right, upperAxis)
		lower.CFrame = camera * CFrame.fromMatrix(grip + lowerAxis * half, right, lowerAxis)
	end
end

function ViewArms.new()
	local model = Instance.new("Model")
	model.Name = "ViewArms"
	local left = arm(model, "Left", -1)
	local right = arm(model, "Right", 1)
	return model,
		function(camera: CFrame, leftGrip: Vector3, rightGrip: Vector3)
			left(camera, leftGrip)
			right(camera, rightGrip)
		end
end

return ViewArms
