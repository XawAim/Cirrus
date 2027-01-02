--!strict
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusMount" then
	return
end
local players = game:GetService("Players")
local results = {}
local diagnostics: { [number]: string } = {}
local observed: { [number]: { number } } = {}
local event = Instance.new("RemoteEvent")
event.Name = "MountObservation"
event.OnServerEvent:Connect(function(player: Player, body: any, weapon: any, status: any)
	local slot = player:GetAttribute("MountTestSlot")
	if not slot or observed[slot] or typeof(body) ~= "number" or typeof(weapon) ~= "number" then
		return
	end
	diagnostics[slot] = if typeof(status) == "string" then status:sub(1, 120) else `{body} {weapon}`
	local sign = if slot == 1 then 1 else -1
	if body * sign > 5 and body * sign < 25 and math.abs(weapon * sign - 15) < 2 then
		observed[slot] = { body, weapon }
	end
end)
event.Parent = game.ReplicatedStorage
local deadline = os.clock() + 85
local function part(size: Vector3, pos: Vector3)
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.Position = pos
	p.Parent = workspace
	return p
end
local mount = require(game.ReplicatedStorage.Shared.Weapons.Mount)
local function test(player: Player, i: number)
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local base = Vector3.new(i * 30, 150, 0)
	part(Vector3.new(20, 1, 20), base - Vector3.yAxis * 0.5)
	root.CFrame = CFrame.new(base + Vector3.yAxis * 3.2)
	local cover = part(Vector3.new(6, 2, 1), base + Vector3.new(0, 2.75, -1.8))
	local report =
		{ released = false, moved = false, debug = "", slot = i, trace = "", passed = false, ping = 0, overlap = false }
	results[i] = report
	local last = ""
	run.PostSimulation:Connect(function()
		report.debug =
			`{character:GetAttribute("Aiming")} {character:GetAttribute("MovementStance")} {root:GetAttribute(
				"WeaponSlot"
			)} {root.Position} {player:GetCameraState().CFrame.Position} {character:GetAttribute("HeldMount")} {root:GetAttribute(
				"Magazine"
			)}`
		local side = root:GetAttribute("MountSide") or "-"
		local reload = (root:GetAttribute("ReloadLeft") or 0) > 0
		if reload and side ~= "-" then
			report.overlap = true
		end
		local state = if reload then "Reload" else side
		if state ~= last then
			report.trace ..= state .. " "
			last = state
		end
	end)
	player:SetAttribute("MountTestSlot", i)
	repeat
		task.wait()
	until (root:GetAttribute("WeaponSlot") or 1) == i
		and (root:GetAttribute("EquipLeft") or 0) <= 0
		and character:GetAttribute("Aiming")
	local eye = player:GetCameraState().CFrame.Position
	cover.Position = eye + Vector3.new(0, -1.65, -1.8)
	root:SetAttribute("Magazine", if i == 1 then 5 else 1)
	player:SetAttribute("MountReady", true)
	repeat
		task.wait()
	until root:GetAttribute("MountSide") == "Top"
	player:SetAttribute("MountRelease", true)
	repeat
		task.wait()
	until not root:GetAttribute("MountAnchor")
		and not root:GetAttribute("MountSide")
		and not root:GetAttribute("MountOrigin")
		and not root:GetAttribute("MountRest")
	report.released = true
	player:SetAttribute("MountAgain", true)
	repeat
		task.wait()
	until root:GetAttribute("MountSide") == "Top"
	player:SetAttribute("MountMove", true)
	repeat
		task.wait()
	until not root:GetAttribute("MountAnchor") and (root.Position - base).Magnitude > 3.002
	report.moved = true
	task.wait(1)
	eye = player:GetCameraState().CFrame.Position

	local sign = if i == 1 then -1 else 1
	cover.Size = Vector3.new(3, 5, 1)
	cover.Position = eye + Vector3.new(sign * 1.86, 0, -1.8)
	repeat
		task.wait()
	until not root:GetAttribute("MountAnchor")
	player:SetAttribute("MountEdge", true)
	repeat
		task.wait()
	until root:GetAttribute("MountSide") == (if i == 1 then "Left" else "Right")
	repeat
		task.wait()
	until (root:GetAttribute("ReloadLeft") or 0) > 0
	report.ping = math.round(player:GetNetworkPing() * 1000)
	report.passed = not report.overlap
		and not root:GetAttribute("MountAnchor")
		and (i == 1 or (character:GetAttribute("TestShots") or 0) > 0)
end
while os.clock() < deadline do
	local both = players:GetPlayers()
	if #both == 2 and both[1].Character and both[2].Character then
		break
	end
	task.wait()
end
task.wait(2)
deadline = os.clock() + 23
for i, p in players:GetPlayers() do
	task.spawn(test, p, i)
end
repeat
	task.wait(0.2)
until (results[1] and results[2] and results[1].passed and results[2].passed and observed[1] and observed[2])
	or os.clock() > deadline
local check = Instance.new("Model")
local view = CFrame.new(0, 200, 0)
part(Vector3.new(3, 5, 1), view.Position + Vector3.new(0, 0, -2.5))
local x, y = mount.limit(view, view * CFrame.fromOrientation(1, 1, 0)):ToOrientation()
service:EndTest(game.HttpService:JSONEncode({
	clients = results,
	observed = observed,
	diagnostics = diagnostics,
	angles = { math.deg(x), math.deg(y) },
	wall = { mount.wall(check, view, 1), mount.wall(check, view, 2) },
}))
