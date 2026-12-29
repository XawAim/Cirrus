--!strict
-- Стенд доступен только в Studio. Стрельба от оранжевой линии вдоль -Z.
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config.Combat)
local pad = workspace:WaitForChild("SpawnLocation") :: BasePart
local base = workspace:WaitForChild("Baseplate") :: BasePart
local origin = Vector3.new(pad.Position.X, base.Position.Y + base.Size.Y / 2, pad.Position.Z) + cfg.RangeStart
local range = Instance.new("Model")
range.Name = "CirrusShootingRange"
range.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local ink = Color3.fromRGB(27, 37, 45)
local steel = Color3.fromRGB(84, 102, 112)
local white = Color3.fromRGB(230, 236, 229)
local orange = Color3.fromRGB(255, 143, 47)
local mint = Color3.fromRGB(57, 207, 185)
local v = Vector3.new

local function block(parent: Instance, name: string, pos: Vector3, size: Vector3, color: Color3, solid: boolean): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = origin + pos
	part.Color = color
	part.Anchored = true
	part.CanCollide = solid
	part.CanTouch = false
	part.CanQuery = solid or parent ~= range
	part.CastShadow = solid
	part.Parent = parent
	return part
end

local function label(part: Part, text: string, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.CanvasSize = Vector2.new(480, 120)
	gui.LightInfluence = 0
	gui.Parent = part
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Text = text
	title.TextScaled = true
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = white
	title.Parent = gui
end

local function target(name: string, at: Vector3): Model
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("RangeTarget", true)
	model:SetAttribute("Health", cfg.MaxHealth)
	local function zone(id: string, x: number, y: number, w: number, h: number, color: Color3)
		block(model, id, at + v(x, y, 0), v(w, h, 1), color, false)
	end
	zone("Head", 0, 5, 1.15, 1, orange)
	zone("UpperTorso", 0, 3.875, 2, 1.25, white)
	zone("LowerTorso", 0, 2.75, 2, 1, steel)
	for _, side in { -1, 1 } do
		zone("Arms", side * 1.45, 3.375, 0.9, 2.25, mint)
		zone("Legs", side * 0.52, 1.125, 0.96, 2.25, white)
	end
	model.Parent = range
	return model
end

local width = cfg.LaneWidth
local function lane(index: number, meters: number, moving: boolean): Model
	local x = -width * (index - 1)
	local distance = meters / cfg.MetersPerStud
	local name = `{meters} м` .. (if moving then " • ДВИЖ." else "")
	local length = distance + 7
	block(range, "Floor", v(x, -0.09, -length / 2), v(width, 0.2, length), steel, true)
	block(range, "Line", v(x, 0.03, 0), v(width - 0.3, 0.03, 0.45), orange, false)
	block(range, "Edge", v(x + width / 2, 0.03, -length / 2), v(0.1, 0.03, length), ink, false)
	local mark = block(range, "Mark", v(x, 0.035, -3), v(8, 0.03, 2), ink, false)
	label(mark, name, Enum.NormalId.Top)
	block(range, "Backstop", v(x, 5, -distance - 4), v(width - 0.1, 10, 1), ink, true)
	-- Надпись над мишенью, вне силуэта.
	local sign = block(range, "Distance", v(x, 8, -distance - 3.4), v(width - 0.2, 2.8, 0.3), steel, false)
	label(sign, name, Enum.NormalId.Back)
	return target(if moving then "Moving" else `Target{meters}`, v(x, 0, -distance - 0.5))
end

for i, meters in cfg.Distances do
	lane(i, meters, false)
end
local moving = lane(#cfg.Distances + 1, 10, true)
local home = moving:GetPivot()
for i, material in
	{ Enum.Material.Glass, Enum.Material.Wood, Enum.Material.Metal, Enum.Material.Brick, Enum.Material.Concrete }
do
	local sample = block(range, material.Name, v(4 - i * 5, 2, 26), v(4, 4, 0.5), steel, true)
	sample.Material = material
	label(sample, material.Name, Enum.NormalId.Front)
end
local entry = block(range, "Entry", v(9, 2, 2), v(7, 2, 0.3), ink, false)
label(entry, "← ТИР   /   M4A1", Enum.NormalId.Back)
range.Parent = workspace
run:BindToSimulation(function(dt)
	local phase = ((moving:GetAttribute("Phase") or 0) + dt * 1.6) % (2 * math.pi)
	moving:SetAttribute("Phase", phase)
	moving:PivotTo(home + Vector3.xAxis * (3.5 * math.sin(phase)))
end)
