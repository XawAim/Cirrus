--!strict
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusBallistics" then
	return
end
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage").Shared
local weapons = require(shared.Weapons.Loadout)
local cfg = require(shared.Config.Combat)
local combat = require(script.Parent.Combat)
task.delay(45, function()
	service:EndTest("timeout")
end)
while #players:GetPlayers() < 3 do
	players.PlayerAdded:Wait()
end
local group = players:GetPlayers()
local roots: { BasePart } = {}
for i, p in group do
	local model = p.Character or p.CharacterAdded:Wait()
	local root = model:WaitForChild("HumanoidRootPart") :: BasePart
	root.Anchored = true
	model:PivotTo(CFrame.new(0, 500, -20 * i))
	roots[i] = root
end
task.wait(3)
for _, p in group do
	while (p.Character :: Model):FindFirstChildOfClass("ForceField") do
		task.wait(0.1)
	end
end
local function part(parent: Instance, pos: Vector3, thickness: number, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = "UpperTorso"
	p.Anchored = true
	p.Material = material
	p.Size = Vector3.new(6, 1, thickness)
	p.Position = pos
	p.Parent = parent
	return p
end
local targets: { [string]: Model } = {}
local origins: { [string]: Vector3 } = {}
local lane = 0
local function target(
	name: string,
	meters: number,
	drop: number,
	material: Enum.Material?,
	thickness: number?,
	angle: number?
)
	lane += 1
	local origin = Vector3.new(lane * 15, 600, 0)
	origins[name] = origin
	local model = Instance.new("Model")
	model:SetAttribute("RangeTarget", true)
	model:SetAttribute("Health", cfg.MaxHealth)
	model.Parent = workspace
	targets[name] = model
	part(model, origin - Vector3.new(0, drop, meters) / cfg.MetersPerStud, 0.1, Enum.Material.Plastic)
	if material then
		local wall = part(workspace, origin - Vector3.zAxis * 10, thickness or 0.2, material)
		wall.CFrame *= CFrame.Angles(0, math.rad(angle or 0), 0)
	end
end
target("near", 24, 0)
target("far", 26, 0)
target("drop", 450, 1.22625)
target("limit", 501, 1.54)
target("glass", 10, 0, Enum.Material.Glass)
target("wood", 10, 0, Enum.Material.Wood)
target("angled", 10, 0, Enum.Material.Wood, 0.2, 60)
target("thick", 10, 0, Enum.Material.Wood, 2)
target("concrete", 10, 0, Enum.Material.Concrete)
target("pistol", 10, 0, Enum.Material.Wood)
local function loss(name: string): number
	return cfg.MaxHealth - targets[name]:GetAttribute("Health")
end
local fired = false
local instant = false
run:BindToSimulation(function()
	if fired then
		return
	end
	fired = true
	local shooter = group[1]
	local model = shooter.Character :: Model
	for name, origin in origins do
		combat.testLaunch(
			shooter,
			model,
			roots[1],
			weapons[if name == "pistol" then 2 else 1],
			origin,
			-Vector3.zAxis,
			nil
		)
	end
	instant = loss("near") == 30 and loss("far") == 0
	local a = ((group[2].Character :: Model):FindFirstChild("UpperTorso") :: BasePart).Position
	local b = ((group[3].Character :: Model):FindFirstChild("UpperTorso") :: BasePart).Position
	local direction = (b - a).Unit
	combat.testLaunch(shooter, model, roots[1], weapons[1], a - direction * 20, direction, nil)
end)
task.wait(1.5)
local results: { [string]: any } = { instant = instant }
for name in targets do
	results[name] = loss(name)
end
for i, p in group do
	results[`ping{i}`] = math.round(p:GetNetworkPing() * 1000)
end
results.first = cfg.MaxHealth - roots[2]:GetAttribute("Health")
results.second = cfg.MaxHealth - roots[3]:GetAttribute("Health")
results.passed = instant
	and results.first == 30
	and results.second == 18
	and loss("far") > 0
	and loss("drop") > 0
	and loss("limit") == 0
	and loss("concrete") == 0
	and loss("thick") == 0
	and 30 > loss("glass")
	and loss("glass") > loss("wood")
	and loss("wood") > loss("angled")
	and loss("angled") > 0
	and loss("pistol") > 0
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
