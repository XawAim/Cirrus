--!strict
local operators = require(game:GetService("ReplicatedStorage").Shared.Config.Operators)
local WeaponModel = require(script.Parent.WeaponModel)
local v = Vector3.new
local cf = CFrame.new
local function create(character: Model, slot: number, templates: { [number]: WeaponModel.Rig }, gold: boolean)
	local look = operators.resolve(character:GetAttribute("OperatorId"))
	local kit = Instance.new("Model")
	kit.Name = "OperatorKit"
	local function group(name: string): Model
		local m = Instance.new("Model")
		m.Name = name
		m.Parent = kit
		return m
	end
	local function piece(parent: Model, name: string, size: Vector3, pos: Vector3, color: Color3)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = cf(pos)
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = parent
	end
	local head, torso, belt = group("Headgear"), group("Carrier"), group("Belt")
	if look.Masked then
		piece(head, "Opening", v(0.86, 0.23, 0.065), v(0, 0.04, -0.59), look.Skin)
		for _, side in { -1, 1 } do
			piece(head, "Eye", v(0.11, 0.09, 0.04), v(side * 0.2, 0.04, -0.635), look.Glove)
		end
	end
	piece(head, "Helmet", v(1.35, 0.45, 1.34), v(0, 0.44, 0), look.Armor)
	piece(head, "Rim", v(1.39, 0.07, 1.4), v(0, 0.23, 0), look.Trim)
	piece(head, "Bracket", v(0.3, 0.22, 0.08), v(0, 0.42, -0.7), look.Uniform)
	for _, side in { -1, 1 } do
		piece(head, "Headset", v(0.18, 0.46, 0.39), v(side * 0.65, 0, 0), look.Trim)
		piece(torso, "Strap", v(0.29, 0.34, 1.12), v(side * 0.62, 0.7, 0), look.Armor)
	end
	piece(torso, "Vest", v(1.88, 1.24, 1.21), v(0, 0.05, 0), look.Armor)
	piece(torso, "Patch", v(0.69, 0.19, 0.05), v(0, 0.41, -0.62), look.Trim)
	for i = -1, 1 do
		piece(torso, "Pouch", v(0.43, 0.54, 0.22), v(i * 0.49, -0.22, -0.7), look.Uniform)
		piece(torso, "Flap", v(0.43, 0.12, 0.04), v(i * 0.49, -0.04, -0.82), look.Trim)
	end
	piece(belt, "Webbing", v(2.06, 0.28, 1.09), v(0, 0, 0), look.Armor)
	piece(belt, "Buckle", v(0.39, 0.24, 0.06), v(0, 0, -0.56), look.Trim)
	piece(belt, "Holster", v(0.34, 0.61, 0.49), v(1.15, -0.31, 0), look.Armor)
	for _, m in { head, torso, belt } do
		m.WorldPivot = CFrame.identity
	end
	local spare: Model? = nil
	local offset = CFrame.identity
	local other = if slot == 1 then 2 else 1
	local function render()
		local skull = character:FindFirstChild("Head")
		local chest = character:FindFirstChild("UpperTorso")
		local waist = character:FindFirstChild("LowerTorso")
		if
			not (
				skull
				and skull:IsA("BasePart")
				and chest
				and chest:IsA("BasePart")
				and waist
				and waist:IsA("BasePart")
			)
		then
			kit.Parent = nil
			return
		end
		head:PivotTo(skull.CFrame)
		torso:PivotTo(chest.CFrame)
		belt:PivotTo(waist.CFrame)
		local rig = templates[other]
		if not spare and rig then
			rig.setGold(gold)
			local copy = rig.model:Clone()
			copy.Name = if other == 2 then "HolsteredM19" else "SlungM4A1"
			-- Ось -X направлена к дулу у обеих моделей.
			local rotation = if other == 2
				then CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				else CFrame.Angles(0, 0, -0.92)
			offset = rotation * cf(-rig.right)
			copy.Parent = kit
			spare = copy
		end
		if spare then
			local mount = if other == 2
				then waist.CFrame * cf(1.15, 0.13, 0.18)
				else chest.CFrame * cf(-0.12, 0.1, 0.85)
			spare:PivotTo(mount * offset)
		end
		kit.Parent = workspace
	end
	return kit, render
end
return create
