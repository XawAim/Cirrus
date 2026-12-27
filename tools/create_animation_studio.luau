--!nonstrict
-- Создаёт Workspace.AnimationStudio в облачном плейсе «Циррус»:
--   Stage, R15_TPP (полный R15 с оружием-заглушкой) и R15_FPP (руки + оружие-заглушка
--   для вида от первого лица).
-- Запуск: Roblox Studio MCP -> execute_luau (datamodel_type = "Edit"), вставить файл целиком.
-- Скрипт пересоздаёт только папку Workspace.AnimationStudio. В игру не попадает:
-- файл лежит в tools/ и не синхронизируется Rojo.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local STAGE_POSITION = Vector3.new(-160, 0.1, -160)
local TPP_POSITION = Vector3.new(-168, 3.2, -160)
local FPP_POSITION = Vector3.new(-152, 3.2, -160)

local SKIN = Color3.fromRGB(196, 166, 140)
local UNIFORM = Color3.fromRGB(72, 80, 62)
local GLOVES = Color3.fromRGB(42, 44, 42)
local BOOTS = Color3.fromRGB(35, 33, 30)
local WEAPON_METAL = Color3.fromRGB(52, 55, 60)
local WEAPON_POLYMER = Color3.fromRGB(38, 40, 42)

-- Размеры костей руки R15 (расстояния между осями суставов, в студах).
local ARM_BONE_UPPER = 0.5 + 0.334 -- плечо (0, +0.5, 0) -> локоть (0, -0.334, 0)
local ARM_BONE_LOWER = 0.259 + 0.501 -- локоть (0, +0.259, 0) -> запястье (0, -0.501, 0)
local HAND_WRIST_Y = 0.125 -- запястье на кисти: (0, +0.125, 0)

local function paintPart(model: Model, partName: string, color: Color3)
	local part = model:FindFirstChild(partName)
	if part and part:IsA("BasePart") then
		part.Color = color
	end
end

local function makeBlockyR15(name: string): Model
	local description = Instance.new("HumanoidDescription")
	description.BodyTypeScale = 0
	description.ProportionScale = 0
	description.HeightScale = 1
	description.WidthScale = 1
	description.DepthScale = 1
	description.HeadScale = 1

	local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
	model.Name = name
	description:Destroy()

	-- Новый R15 приходит с AnimationConstraint. Переводим суставы в Motor6D:
	-- Moon Animator 2 надёжно анимирует Motor6D, а R15-анимации в игре
	-- проигрываются по именам суставов и на AnimationConstraint-персонажах.
	local constraints = {}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("AnimationConstraint") then
			table.insert(constraints, descendant)
		end
	end
	for _, constraint in constraints do
		local attachment0 = constraint.Attachment0
		local attachment1 = constraint.Attachment1
		local motor = Instance.new("Motor6D")
		motor.Name = constraint.Name
		motor.Part0 = attachment0.Parent
		motor.Part1 = attachment1.Parent
		motor.C0 = attachment0.CFrame
		motor.C1 = attachment1.CFrame
		motor.Parent = constraint.Parent
	end

	local toRemove = {}
	for _, descendant in model:GetDescendants() do
		if
			descendant:IsA("AnimationConstraint")
			or descendant:IsA("BallSocketConstraint")
			or descendant:IsA("NoCollisionConstraint")
			or descendant:IsA("RigidConstraint")
			or descendant:IsA("LocalScript")
			or descendant:IsA("HumanoidDescription")
		then
			table.insert(toRemove, descendant)
		end
	end
	for _, descendant in toRemove do
		descendant:Destroy()
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.BreakJointsOnDeath = false
	end

	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.Massless = true
		end
	end
	local root = model:WaitForChild("HumanoidRootPart")
	root.Anchored = true

	return model
end

local function basisFromUp(position: Vector3, up: Vector3, backHint: Vector3): CFrame
	local y = up.Unit
	local z = backHint - y * backHint:Dot(y)
	if z.Magnitude < 1e-3 then
		z = Vector3.new(1, 0, 0) - y * y.X
	end
	z = z.Unit
	local x = y:Cross(z)
	return CFrame.fromMatrix(position, x, y, z)
end

local function solveElbow(shoulder: Vector3, wrist: Vector3, hint: Vector3): Vector3
	local offset = wrist - shoulder
	local distance = offset.Magnitude
	local direction = offset.Unit
	local along = (ARM_BONE_UPPER ^ 2 - ARM_BONE_LOWER ^ 2 + distance ^ 2) / (2 * distance)
	local height = math.sqrt(math.max(ARM_BONE_UPPER ^ 2 - along ^ 2, 0))
	local perpendicular = hint - direction * hint:Dot(direction)
	if perpendicular.Magnitude < 1e-3 then
		perpendicular = Vector3.new(0, -1, 0)
	end
	perpendicular = perpendicular.Unit
	return shoulder + direction * along + perpendicular * height
end

local function placeArm(
	upperArm: BasePart,
	lowerArm: BasePart,
	hand: BasePart,
	shoulder: Vector3,
	handCFrame: CFrame,
	hint: Vector3
)
	local wrist = (handCFrame * CFrame.new(0, HAND_WRIST_Y, 0)).Position
	local elbow = solveElbow(shoulder, wrist, hint)
	local backHint = Vector3.new(0, 0, 1)

	local upperUp = (shoulder - elbow).Unit
	upperArm.CFrame = basisFromUp(shoulder - upperUp * 0.5, upperUp, backHint)
	local lowerUp = (elbow - wrist).Unit
	lowerArm.CFrame = basisFromUp(elbow - lowerUp * 0.259, lowerUp, backHint)
	hand.CFrame = handCFrame
end

local function addAttachment(parent: BasePart, name: string, position: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Position = position
	attachment.Parent = parent
end

local function makeWeaponPart(name: string, size: Vector3, cframe: CFrame, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.Massless = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addMotor(name: string, part0: BasePart, part1: BasePart, c0: CFrame, c1: CFrame, parent: Instance)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = part0
	motor.Part1 = part1
	motor.C0 = c0
	motor.C1 = c1
	motor.Parent = parent
	return motor
end

local function addPlaceholderWeapon(model: Model, rightHand: BasePart, handleCFrame: CFrame)
	local handle = makeWeaponPart("WeaponHandle", Vector3.new(0.24, 0.30, 0.90), handleCFrame, WEAPON_METAL, model)
	local stock = makeWeaponPart(
		"WeaponStock",
		Vector3.new(0.20, 0.30, 0.40),
		handleCFrame * CFrame.new(0, -0.02, 0.60),
		WEAPON_POLYMER,
		model
	)
	local barrel = makeWeaponPart(
		"WeaponBarrel",
		Vector3.new(0.09, 0.09, 0.90),
		handleCFrame * CFrame.new(0, 0.06, -0.88),
		WEAPON_METAL,
		model
	)
	local handguard = makeWeaponPart(
		"WeaponHandguard",
		Vector3.new(0.24, 0.26, 0.50),
		handleCFrame * CFrame.new(0, 0.01, -0.68),
		WEAPON_POLYMER,
		model
	)
	local magazineCFrame = handleCFrame * CFrame.new(0, -0.40, -0.06) * CFrame.Angles(math.rad(-8), 0, 0)
	local magazine =
		makeWeaponPart("WeaponMagazine", Vector3.new(0.16, 0.50, 0.26), magazineCFrame, WEAPON_POLYMER, model)

	-- Точки крепления по AGENTS.md: Muzzle, Sight, Underbarrel, Magazine, Barrel, Grip.
	addAttachment(handle, "Sight", Vector3.new(0, 0.15, -0.10))
	addAttachment(handle, "Underbarrel", Vector3.new(0, -0.15, -0.68))
	addAttachment(handle, "Grip", Vector3.new(0, -0.15, 0.32))
	addAttachment(handle, "Barrel", Vector3.new(0, 0.06, -0.43))
	addAttachment(barrel, "Muzzle", Vector3.new(0, 0, -0.45))
	addAttachment(magazine, "Magazine", Vector3.new(0, 0.25, 0))

	-- Жёсткие части оружия — Motor6D-детьми рукоятки, чтобы Moon видел их частью рига.
	for _, part in { stock, barrel, handguard } do
		addMotor(part.Name, handle, part, handle.CFrame:Inverse() * part.CFrame, CFrame.identity, part)
	end

	-- Основной сустав оружия: кисть -> рукоятка, вращение вокруг точки хвата.
	local gripPivot = CFrame.new(0, -0.15, 0.32)
	addMotor("Weapon", rightHand, handle, rightHand.CFrame:Inverse() * handle.CFrame * gripPivot, gripPivot, handle)

	-- Магазин: рукоятка -> магазин, вращение вокруг верхней точки магазина.
	local magazinePivot = CFrame.new(0, 0.25, 0)
	addMotor(
		"Magazine",
		handle,
		magazine,
		handle.CFrame:Inverse() * magazine.CFrame * magazinePivot,
		magazinePivot,
		magazine
	)

	return handle, magazine
end

local function buildTppRig(): Model
	local model = makeBlockyR15("R15_TPP")
	paintPart(model, "Head", SKIN)
	paintPart(model, "UpperTorso", UNIFORM)
	paintPart(model, "LowerTorso", UNIFORM)
	paintPart(model, "LeftUpperArm", UNIFORM)
	paintPart(model, "LeftLowerArm", UNIFORM)
	paintPart(model, "RightUpperArm", UNIFORM)
	paintPart(model, "RightLowerArm", UNIFORM)
	paintPart(model, "LeftHand", GLOVES)
	paintPart(model, "RightHand", GLOVES)
	paintPart(model, "LeftUpperLeg", UNIFORM)
	paintPart(model, "LeftLowerLeg", UNIFORM)
	paintPart(model, "RightUpperLeg", UNIFORM)
	paintPart(model, "RightLowerLeg", UNIFORM)
	paintPart(model, "LeftFoot", BOOTS)
	paintPart(model, "RightFoot", BOOTS)

	local rightHand = model:WaitForChild("RightHand")
	local handleCFrame = rightHand.CFrame * CFrame.new(0, 0.10, -0.35)
	addPlaceholderWeapon(model, rightHand, handleCFrame)

	model.PrimaryPart = model:WaitForChild("HumanoidRootPart")
	model:PivotTo(CFrame.new(TPP_POSITION))
	return model
end

local function buildFppRig(): Model
	local model = makeBlockyR15("R15_FPP")
	-- Вьюмодели не нужен Humanoid: без него Studio не сбрасывает нашу позу рук
	-- и RigAttachment-ы, а для игры достаточно AnimationController + Animator.
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:Destroy()
	end
	local leftovers = {}
	for _, descendant in model:GetDescendants() do
		if
			descendant:IsA("Attachment")
			or descendant:IsA("FaceControls")
			or descendant:IsA("BodyColors")
			or descendant:IsA("ValueBase")
			or descendant:IsA("WrapTarget")
			or descendant:IsA("Animator")
		then
			table.insert(leftovers, descendant)
		end
	end
	for _, descendant in leftovers do
		descendant:Destroy()
	end
	local controller = Instance.new("AnimationController")
	controller.Name = "AnimationController"
	controller.Parent = model
	local animator = Instance.new("Animator")
	animator.Parent = controller

	local visibleArms = {
		LeftUpperArm = true,
		LeftLowerArm = true,
		LeftHand = true,
		RightUpperArm = true,
		RightLowerArm = true,
		RightHand = true,
	}
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") and not visibleArms[descendant.Name] then
			descendant.Transparency = 1
		end
	end
	paintPart(model, "LeftUpperArm", UNIFORM)
	paintPart(model, "LeftLowerArm", UNIFORM)
	paintPart(model, "RightUpperArm", UNIFORM)
	paintPart(model, "RightLowerArm", UNIFORM)
	paintPart(model, "LeftHand", GLOVES)
	paintPart(model, "RightHand", GLOVES)

	-- Вьюмодель: торс невидим, поэтому плечи сдвинуты к центру и вперёд, ближе к камере.
	local torso = model:WaitForChild("UpperTorso")
	for _, side in { "Right", "Left" } do
		local upperArm = model:WaitForChild(side .. "UpperArm")
		local shoulder = upperArm:WaitForChild(side .. "Shoulder")
		local sign = if side == "Right" then 1 else -1
		shoulder.C0 = CFrame.new(0.5 * sign, 0.58, -0.6)
		shoulder.C1 = CFrame.new(0, 0.5, 0)
	end

	local rightShoulder = torso.CFrame * CFrame.new(0.5, 0.58, -0.6)
	local leftShoulder = torso.CFrame * CFrame.new(-0.5, 0.58, -0.6)
	placeArm(
		model.RightUpperArm,
		model.RightLowerArm,
		model.RightHand,
		rightShoulder.Position,
		CFrame.new(0.30, 1.05, -0.88),
		Vector3.new(0.7, -1.0, 0.6)
	)
	placeArm(
		model.LeftUpperArm,
		model.LeftLowerArm,
		model.LeftHand,
		leftShoulder.Position,
		CFrame.new(0.29, 1.02, -1.80),
		Vector3.new(-0.7, -1.0, 0.6)
	)

	local function fitJoint(jointName: string, part0: BasePart, part1: BasePart)
		local motor = model:FindFirstChild(jointName, true)
		if motor and motor:IsA("Motor6D") then
			motor.C0 = part0.CFrame:Inverse() * part1.CFrame * motor.C1
		end
	end
	fitJoint("RightShoulder", torso, model.RightUpperArm)
	fitJoint("RightElbow", model.RightUpperArm, model.RightLowerArm)
	fitJoint("RightWrist", model.RightLowerArm, model.RightHand)
	fitJoint("LeftShoulder", torso, model.LeftUpperArm)
	fitJoint("LeftElbow", model.LeftUpperArm, model.LeftLowerArm)
	fitJoint("LeftWrist", model.LeftLowerArm, model.LeftHand)

	local handleCFrame = CFrame.new(0.30, 1.24, -1.20)
	addPlaceholderWeapon(model, model.RightHand, handleCFrame)

	model.PrimaryPart = model:WaitForChild("HumanoidRootPart")
	model:PivotTo(CFrame.new(FPP_POSITION))
	return model
end

local existing = Workspace:FindFirstChild("AnimationStudio")
if existing then
	existing:Destroy()
end

local studio = Instance.new("Folder")
studio.Name = "AnimationStudio"

local stage = Instance.new("Part")
stage.Name = "Stage"
stage.Anchored = true
stage.Size = Vector3.new(48, 0.2, 48)
stage.CFrame = CFrame.new(STAGE_POSITION)
stage.Color = Color3.fromRGB(46, 50, 58)
stage.Material = Enum.Material.Concrete
stage.TopSurface = Enum.SurfaceType.Smooth
stage.BottomSurface = Enum.SurfaceType.Smooth
stage.Parent = studio

local tpp = buildTppRig()
tpp.Parent = studio
local fpp = buildFppRig()
fpp.Parent = studio
studio.Parent = Workspace

local camera = Workspace.CurrentCamera
if camera then
	camera.CFrame = CFrame.lookAt(Vector3.new(-160, 9, -130), Vector3.new(-160, 3.2, -160))
end

local names = {}
for _, child in studio:GetChildren() do
	table.insert(names, child.Name .. " [" .. child.ClassName .. "]")
end
return "AnimationStudio создана: " .. table.concat(names, ", ")
