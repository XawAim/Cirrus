--!strict
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusReloadStages" then
	return
end

local players = game:GetService("Players")
local reports: { [Player]: string } = {}
local storage = game:GetService("ReplicatedStorage")
local record = require(storage:WaitForChild("Shared"):WaitForChild("ReloadTrace"))
local finish: { [Player]: () -> string } = {}
local clientLogs: { [Player]: string } = {}
local event = Instance.new("RemoteEvent")
event.Name = "ReloadTestReport"
event.OnServerEvent:Connect(function(player: Player, result: any, log: any)
	if
		player.Parent == players
		and player:GetAttribute("ReloadTestSlot")
		and not reports[player]
		and type(result) == "string"
		and #result <= 300
		and type(log) == "string"
		and #log <= 4096
	then
		reports[player] = result
		clientLogs[player] = log
	end
end)
event.Parent = storage
local deadline = os.clock() + 60
local clients: { Player } = {}
repeat
	task.wait(0.2)
	clients = players:GetPlayers()
until (#clients == 2 and clients[1].Character and clients[2].Character) or os.clock() > deadline
if #clients ~= 2 or os.clock() > deadline then
	service:EndTest("timeout: players")
	return
end
local spawnPad = workspace:WaitForChild("SpawnLocation") :: BasePart
local results = {}
local expected = "Ready,Ready,MagOut,MagOut,Ready,MagOut,MagIn"
for slot, player in clients do
	local character = player.Character :: Model
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local counts: { [string]: number } = {}
	finish[player] = record(character, root, function(action: string, down: boolean)
		if down then
			counts[action] = (counts[action] or 0) + 1
		end
		event:FireClient(player, action, down)
	end)
	root.CFrame = CFrame.new(spawnPad.Position + Vector3.new(if slot == 1 then -45 else 45, 4, 0))
	local trace: { string } = {}
	local result =
		{ slot = slot, trace = trace, locks = 0, unlocks = 0, error = "", ping = 0, client = "", passed = false }
	results[slot] = result
	result.inputs = counts
	local last, previous, held, tac = 0, "", false, false
	local watching, boltConfirmed = false, false
	run.PostSimulation:Connect(function()
		local active = (root:GetAttribute("WeaponSlot") or 1) == slot
		local left = root:GetAttribute("ReloadLeft") or 0
		local stage = root:GetAttribute("ReloadStage") or "Ready"
		local stance = character:GetAttribute("MovementStance")
		local both = character:GetAttribute("HeldSprint") == true and character:GetAttribute("HeldReload") == true
		if active and root:GetAttribute("Magazine") == 2 then
			watching = true
		end
		if active and watching then
			if
				last > 0
				and left == 0
				and character:GetAttribute("HeldFire") == true
				and (stage ~= "Ready" or root:GetAttribute("Magazine") == 0)
			then
				result.error = "fire interrupted empty reload"
			end
			local total = root:GetAttribute("Magazine")
				+ root:GetAttribute("Reserve")
				+ (character:GetAttribute("TestShots") or 0)
			if total ~= 5 then
				result.error = `ammo total {total}`
			end
			if left > 0 then
				if last == 0 or stage ~= previous then
					table.insert(trace, stage)
				end
				if last > 0 and left > last + 1e-5 then
					result.error = "timer restarted"
				end
				if stance == "TacSprint" then
					result.error = "TacSprint during reload"
				end
				if both and not held and stance == "Sprint" then
					result.locks += 1
				end
			elseif stance == "TacSprint" and not tac then
				result.unlocks += 1
			end
			if not boltConfirmed and previous == "MagIn" and stage == "Ready" and left == 0 and last > 0 then
				boltConfirmed = true
				event:FireClient(player, "Bolt")
			end
		end
		last, previous, held, tac = left, stage, both, stance == "TacSprint"
	end)
end
task.wait(2)
for slot, player in clients do
	player:SetAttribute("ReloadTestSlot", slot)
end
repeat
	task.wait(0.2)
until (reports[clients[1]] and reports[clients[2]]) or os.clock() > deadline
task.wait(0.5)
for slot, player in clients do
	local result = results[slot]
	local character = player.Character :: Model
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	result.ping = math.round(player:GetNetworkPing() * 1000)
	result.client = reports[player] or "timeout"
	result.clientLog = clientLogs[player]
	result.serverLog = finish[player]()
	result.final =
		`{root:GetAttribute("ReloadStage")} {root:GetAttribute("Magazine")}/{root:GetAttribute("Reserve")} shots={character:GetAttribute(
			"TestShots"
		)}`
	result.passed = result.client == "OK"
		and result.inputs.Fire == 13
		and result.inputs.Reload == 8
		and result.inputs.Sprint == 10
		and result.inputs.Primary == 1
		and result.inputs.Secondary == slot
		and result.error == ""
		and result.locks == 5
		and result.unlocks == 2
		and table.concat(result.trace, ",") == expected
		and character:GetAttribute("TestShots") == 4
		and root:GetAttribute("Magazine") == 1
		and root:GetAttribute("Reserve") == 0
		and root:GetAttribute("ReloadStage") == "Ready"
		and root:GetAttribute("ReloadLeft") == 0
end
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
