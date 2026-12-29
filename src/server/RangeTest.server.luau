--!strict
-- Запуск из Studio: StudioTestService:ExecuteMultiplayerTestAsync(2, "CirrusRange")
if not game:GetService("RunService"):IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusRange" then
	return
end
local players = game:GetService("Players")
local spawnPad = workspace:WaitForChild("SpawnLocation") :: BasePart
local deadline = os.clock() + 45
local roots: { BasePart } = {}
repeat
	task.wait(0.2)
	table.clear(roots)
	for _, p in players:GetPlayers() do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			table.insert(roots, root)
		end
	end
until #roots == 2 or os.clock() > deadline
if #roots ~= 2 then
	service:EndTest("timeout: " .. #roots)
	return
end
task.wait(2)
local results = {}
local start = 0
for index, root in roots do
	local pos = spawnPad.Position + Vector3.new(24, 3, index * 6 - 9)
	root.CFrame = CFrame.lookAlong(pos, Vector3.xAxis)
	local model = root.Parent :: Model
	local p = players:GetPlayerFromCharacter(model)
	local result = { name = model.Name, states = {}, distance = 0, pingMs = 0, stopped = false }
	table.insert(results, result)
	model:GetAttributeChangedSignal("MovementStance"):Connect(function()
		local state = model:GetAttribute("MovementStance")
		table.insert(result.states, { state, math.round((workspace:GetServerTimeNow() - start) * 1000) })
		result.stopped = state == "Walk" and #result.states >= 4
	end)
	if p then
		result.pingMs = math.round(p:GetNetworkPing() * 1000)
	end
end
task.wait(1)
start = workspace:GetServerTimeNow() + 3
workspace:SetAttribute("RangeStart", start)
repeat
	task.wait(0.1)
until (results[1].stopped and results[2].stopped) or workspace:GetServerTimeNow() > start + 10
task.wait(0.6)
for i, root in roots do
	results[i].distance = math.round(root.Position.X - spawnPad.Position.X - 24)
end
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
