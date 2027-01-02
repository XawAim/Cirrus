--!strict
-- Локальная отрисовка. Камера, физика и серверный скелет остаются на месте.
local player = game:GetService("Players").LocalPlayer
local run = game:GetService("RunService")
local lighting = game:GetService("Lighting")
local operators = require(game:GetService("ReplicatedStorage").Shared.Config.Operators)
local names = {
	"LeftUpperLeg",
	"RightUpperLeg",
	"LeftLowerLeg",
	"RightLowerLeg",
	"LeftFoot",
	"RightFoot",
	"LowerTorso",
	"UpperTorso",
}
local character: Model? = nil
local parts: { BasePart } = {}
local body = Instance.new("Model")
body.Name = "FirstPersonBody"
local visuals: { Part } = {}

local function block(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = true
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = body
	return part
end
for i, name in names do
	visuals[i] = block(name)
end
local belt = block("Belt")
local plate = block("Carrier")
local buckle = block("Buckle")
local function bind(c: Model): boolean
	table.clear(parts)
	for i, name in names do
		local part = c:FindFirstChild(name)
		if not part or not part:IsA("BasePart") then
			return false
		end
		parts[i] = part
	end
	character = c
	return true
end

player.CharacterRemoving:Connect(function(c)
	if c == character then
		character = nil
		table.clear(parts)
		body.Parent = nil
	end
end)

local function draw()
	local c = player.Character
	local camera = workspace.CurrentCamera
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if
		not c
		or not camera
		or not h
		or not root
		or not root:IsA("BasePart")
		or h.Health <= 0
		or (root:GetAttribute("Health") or 1) <= 0
		or camera.CameraSubject ~= h
		or camera.CameraType == Enum.CameraType.Scriptable
		or player.CameraMode ~= Enum.CameraMode.LockFirstPerson
	then
		body.Parent = nil
		return
	end
	if c ~= character and not bind(c) then
		body.Parent = nil
		return
	end
	local look = operators.resolve(c:GetAttribute("OperatorId"))
	local eye = camera.CFrame.Position
	local forward = root.CFrame.LookVector
	-- Верх груди отведён назад относительно глаз. Ступни повторяют позу R15.
	local waist = parts[7]
	local back = math.clamp((waist.Position - eye):Dot(forward) + 0.32, 0, 1.1)
	local hipOffset = -forward * back
	for i, source in parts do
		if source.Parent ~= c then
			character = nil
			body.Parent = nil
			return
		end
		local part = visuals[i]
		part.Color = source.Color
		if i <= 6 then
			-- Наклон бедра соединяет смещённый пояс с настоящим коленом.
			if i <= 2 then
				local axis = source.CFrame.UpVector * source.Size.Y + hipOffset
				local right = axis:Cross(source.CFrame.LookVector)
				if right.Magnitude < 0.001 then
					right = -source.CFrame.RightVector
				end
				part.CFrame = CFrame.fromMatrix(source.Position + hipOffset * 0.5, -right.Unit, axis.Unit)
				part.Size = Vector3.new(source.Size.X, axis.Magnitude + 0.04, source.Size.Z)
			else
				part.CFrame = source.CFrame
				part.Size = source.Size
			end
		else
			local upper = i == 8
			local height = math.clamp(eye.Y - source.Position.Y - 0.32, 0.05, source.Size.Y * 0.5)
			local cut = source.Size.Y * 0.5 - height
			part.Size = Vector3.new(source.Size.X, source.Size.Y - cut, 0.76)
			part.CFrame = source.CFrame
				+ hipOffset
				- forward * (if upper then 0.24 else 0)
				- Vector3.yAxis * (cut * 0.5)
		end
		local localEye = part.CFrame:PointToObjectSpace(eye)
		local gap = localEye:Abs() - part.Size * 0.5
		part.Transparency = 1 - math.clamp((math.max(gap.X, gap.Y, gap.Z) - 0.18) / 0.22, 0, 1)
	end
	local hips, chest = visuals[7], visuals[8]
	belt.Size = Vector3.new(2.04, 0.24, 0.8)
	belt.CFrame = hips.CFrame
	belt.Color = look.Armor
	buckle.Size = Vector3.new(0.39, 0.2, 0.06)
	buckle.CFrame = hips.CFrame * CFrame.new(0, 0, -0.42)
	buckle.Color = look.Trim
	belt.Transparency, buckle.Transparency = hips.Transparency, hips.Transparency
	plate.Size = Vector3.new(1.78, chest.Size.Y * 0.76, 0.12)
	plate.CFrame = chest.CFrame * CFrame.new(0, 0, -0.421)
	plate.Color, plate.Transparency = look.Armor, chest.Transparency
	body.Parent = workspace
end

lighting.GlobalShadows = true
run:BindToRenderStep("CirrusBody", Enum.RenderPriority.Camera.Value + 4, draw)
