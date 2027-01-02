--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local spawnPad = workspace:WaitForChild("SpawnLocation") :: BasePart
local floor = workspace:WaitForChild("Baseplate") :: BasePart
local origin = Vector3.new(spawnPad.Position.X - 14, floor.Position.Y + floor.Size.Y / 2, spawnPad.Position.Z + 16)
local range = Instance.new("Folder")
range.Name = "MountRange"
local dark = Color3.fromRGB(34, 43, 51)
local teal = Color3.fromRGB(52, 225, 196)
local function part(
	name: string,
	x: number,
	y: number,
	z: number,
	w: number,
	h: number,
	d: number,
	color: Color3,
	solid: boolean
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new(w, h, d)
	p.Position = origin + Vector3.new(x, y, z)
	p.Color = color
	p.CanCollide = solid
	p.CanQuery = solid
	p.CanTouch = false
	p.Material = if solid then Enum.Material.Concrete else Enum.Material.SmoothPlastic
	p.Parent = range
	return p
end
local function sign(x: number, y: number, z: number, width: number, text: string)
	local p = part("Board", x, y, z, width, 1.6, 0.15, dark, false)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 48
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextColor3 = teal
	label.TextScaled = true
	label.Text = text
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
end
sign(0, 9, 12, 27, "УПОРЫ    /    ВСТАНЬ НА МЕТКУ    •    ПКМ + E")
for i, title in { "01   СЛЕВА", "02   СВЕРХУ", "03   СПРАВА" } do
	local side = 2 - i
	local x = side * 9
	local name = ({ "Left", "Top", "Right" })[i]
	local h = if side == 0 then 3.65 else 6.7
	local center = x + side * 2.65
	part("Cover" .. name, center, h / 2, 0, 4, h, 1, dark, true)
	part(name, x, 0.023, -1.95, 0.8, 0.04, 1.25, teal, false)
	part("Line", x, 0.014, -4.5, 0.1, 0.02, 3.8, teal, false)
	part(
		"Edge",
		center - side * 1.96,
		h / 2,
		-0.515,
		if side == 0 then 4 else 0.1,
		if side == 0 then 0.1 else h,
		0.03,
		teal,
		false
	).Position += Vector3.yAxis * (if side
			== 0
		then h / 2 - 0.05
		else 0)
	sign(x, 7, 12, 7, title)
	part("Target", x, 4.55, 12, 2, 2, 0.4, dark, true)
	part("Center", x, 4.55, 11.78, 0.45, 0.45, 0.04, teal, false)
end
range.Parent = workspace
