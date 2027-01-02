--!strict
local operators = require(game:GetService("ReplicatedStorage").Shared.Config.Operators)
local player = game:GetService("Players").LocalPlayer
local settings = require(script.Parent.ViewSettings)
local createWrist = require(script.Parent.Wrist)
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
	local upper = block(model, side .. "UpperArm", 0.59, operators.Default.Sleeve)
	local lower = block(model, side .. "LowerArm", 0.54, operators.Default.Sleeve)
	local glove = block(model, side .. "Glove", 0.55, operators.Default.Glove)
	glove.Size = Vector3.new(0.55, 0.34, 0.55)
	local previous = operators.Default
	local half = (length + overlap) / 2
	joint(upper, "Shoulder", half)
	joint(upper, "Elbow", half - length)
	joint(lower, "Elbow", length - half)
	joint(lower, "Grip", -half)
	joint(lower, "WristAccessory", -half + 0.2)
	local shoulder = Vector3.new(sign * 0.85, -0.67, 0.38)
	local bend = Vector3.new(sign * 0.65, -1, 0.12)

	return function(camera: CFrame, grip: Vector3, look: operators.Outfit)
		if previous ~= look then
			previous = look
			upper.Color, lower.Color, glove.Color = look.Sleeve, look.Sleeve, look.Glove
		end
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
		glove.CFrame = lower.CFrame * CFrame.new(0, -half + 0.165, 0)
	end
end

function ViewArms.new()
	local model = Instance.new("Model")
	model.Name = "ViewArms"
	local left = arm(model, "Left", -1)
	local right = arm(model, "Right", 1)
	local forearm = model:FindFirstChild("LeftLowerArm") :: Part
	local wrist = createWrist(model, forearm:FindFirstChild("WristAccessory") :: Attachment)
	return model,
		function(camera: CFrame, leftGrip: Vector3, rightGrip: Vector3)
			local character = player.Character
			local look = operators.resolve(character and character:GetAttribute("OperatorId"))
			left(camera, leftGrip, look)
			right(camera, rightGrip, look)
			wrist(settings.wrist)
		end
end

return ViewArms
