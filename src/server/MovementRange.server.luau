--!strict
-- Временная площадка: локальная X идёт вдоль дорожек, Z — поперёк.
if not game:GetService("RunService"):IsStudio() then
	return
end
local spawnPad = workspace:WaitForChild("SpawnLocation") :: BasePart
local base = workspace:WaitForChild("Baseplate") :: BasePart
local origin = Vector3.new(spawnPad.Position.X, base.Position.Y + base.Size.Y / 2, spawnPad.Position.Z)
local range = Instance.new("Model")
range.Name = "CirrusMovementRange"
local dark = Color3.fromRGB(30, 42, 51)
local steel = Color3.fromRGB(83, 102, 112)
local white = Color3.fromRGB(233, 239, 230)
local orange = Color3.fromRGB(255, 144, 45)
local teal = Color3.fromRGB(57, 207, 185)
local function part(
	name: string,
	x: number,
	y: number,
	z: number,
	w: number,
	h: number,
	d: number,
	color: Color3,
	solid: boolean?,
	angle: number?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new(w, h, d)
	p.CFrame = CFrame.new(origin + Vector3.new(x, y, z)) * CFrame.Angles(0, 0, angle or 0)
	p.Material = if solid == false then Enum.Material.SmoothPlastic else Enum.Material.Concrete
	p.Color = color
	p.CanCollide = solid ~= false
	p.CanQuery = p.CanCollide
	p.CanTouch = false
	p.CastShadow = p.CanCollide
	p.Parent = range
	return p
end
local function label(p: Part, face: Enum.NormalId, text: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(0.92, 0.78)
	l.Position = UDim2.fromScale(0.04, 0.11)
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = color
	l.TextScaled = true
	l.Text = text
	l.BackgroundTransparency = 1
	l.Parent = gui
end
local function board(x: number, z: number, title: string, color: Color3)
	part("Post", x, 1.8, z, 0.45, 3.6, 0.45, dark)
	local sign = part("Lane", x, 4.8, z, 0.35, 2.6, 11, dark)
	part("Stripe", x, 6.15, z, 0.38, 0.16, 11, color, false)
	label(sign, Enum.NormalId.Left, title, white)
	label(sign, Enum.NormalId.Right, title, white)
end
local welcome = part("Directory", 0, 4, -18, 19, 5, 0.45, dark)
label(
	welcome,
	Enum.NormalId.Back,
	"CIRRUS   /   TRAINING\n← 01–04  ТИР     07  ДВИЖЕНИЕ →\n↓ 05  УПОРЫ    06  ДОМ    08  ЗАБЕГ",
	white
)
part("Header", 0, 6.6, -18, 19, 0.2, 0.5, orange, false)
for _, x in { -8, 8 } do
	part("Leg", x, 0.8, -18, 0.5, 1.6, 0.5, steel)
end
local titles = {
	"01   БЕГ  /  ПРЫЖКИ",
	"02   СКЛОНЫ",
	"03   ЛЕСТНИЦА",
	"04   ПЕРЕЛЕЗАНИЕ",
	"05   ПОДКАТ  /  ЛЁЖА",
	"06   НЫРОК  /  СТЕНЫ",
}
for i, title in titles do
	local z = (i - 1) * 23
	local color = if i % 2 == 0 then teal else orange
	board(16, z - 8, title, color)
	for _, side in { -1, 1 } do
		part("Line", 88, 0.012, z + side * 10, 150, 0.02, 0.16, color, false)
	end
	for j = 0, 14 do
		local x = 20 + j * 10
		part("Tick", x, 0.024, z - 8.8, 0.15, 0.02, 2, white, false)
		if i == 1 then
			local marker = part("Studs", x, 0.027, z - 6.5, 3, 0.02, 1.6, dark, false)
			label(marker, Enum.NormalId.Top, tostring(j * 10), white)
			part("JumpMark", x, 0.016, z, 0.1, 0.02, 10, white, false)
		end
	end
end
local function ramp(x: number, z: number, run: number, rise: number, width: number)
	local angle = math.atan2(rise, run)
	part(
		"Ramp",
		x + run / 2,
		math.abs(rise) / 2 - 0.5 / math.cos(angle),
		z,
		math.sqrt(run ^ 2 + rise ^ 2),
		1,
		width,
		steel,
		true,
		angle
	)
end
for i, degrees in { 18, 30 } do
	local x = 30 + (i - 1) * 68
	local h = math.tan(math.rad(degrees)) * 24
	ramp(x, 23, 24, h, 15)
	part("Summit", x + 29, h / 2, 23, 10, h, 15, dark)
	ramp(x + 34, 23, 24, -h, 15)
	board(x - 4, 15, `{degrees}°`, teal)
end
for step = 1, 14 do
	local h = step * 0.55
	part("Step", 34 + step * 1.7, h / 2, 46, 1.7, h, 14, if step % 2 == 0 then steel else dark)
end
part("Drop", 70.65, 3.85, 46, 24, 7.7, 14, steel)
part("Edge", 82, 7.72, 46, 1, 0.025, 14, orange, false)
for i, h in { 2.5, 3.5, 4.5, 5.5, 7 } do
	local x = 35 + (i - 1) * 26
	local box = part("Vault", x, h / 2, 69, 7, h, 13, dark)
	part("Lip", x, h + 0.015, 69, 7, 0.03, 13, teal, false)
	label(box, Enum.NormalId.Left, `↑   {h}`, white)
end
for i, h in { 3.6, 2.45, 1.8 } do
	local x = 39 + (i - 1) * 43
	for _, side in { -1, 1 } do
		part("Support", x, h / 2, 92 + side * 6, 9, h, 0.6, steel)
	end
	local top = part("Clearance", x, h + 0.6, 92, 9, 1.2, 12.6, dark)
	label(top, Enum.NormalId.Left, `↓   {h}   ↓`, orange)
end
for i, angle in { 0, 35, -35 } do
	local wall = part("Impact", 48 + (i - 1) * 41, 4, 115, 1, 8, 12, dark)
	wall.CFrame *= CFrame.Angles(0, math.rad(angle), 0)
	label(wall, Enum.NormalId.Left, `×   {angle}°`, orange)
end
range.Parent = workspace
