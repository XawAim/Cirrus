--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusStats" then
	return
end
local storage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local weapons = storage:WaitForChild("Shared"):WaitForChild("Weapons")
local tuning = require(weapons:WaitForChild("StudioTuning"))
local damage = require(weapons:WaitForChild("Damage"))
local reports: { [Player]: number } = {}
local event = Instance.new("RemoteEvent")
event.Name = "StatsTest"
event.OnServerEvent:Connect(function(player: Player, ms: any)
	if player.Parent == players and ms == 375 and not reports[player] then
		reports[player] = math.round(player:GetNetworkPing() * 1000)
	end
end)
event.Parent = storage
local deadline = os.clock() + 65
repeat
	task.wait(0.2)
until #players:GetPlayers() == 2 or os.clock() > deadline
local clients = players:GetPlayers()
if #clients ~= 2 then
	service:EndTest("timeout: clients")
	return
end
workspace:SetAttribute("StatsWriter", clients[1].Name)
repeat
	task.wait(0.2)
until (reports[clients[1]] and reports[clients[2]]) or os.clock() > deadline
local hit = damage.calculate(tuning.loadout[1], "UpperTorso", 10)
local ms = tuning.loadout[1].ReloadMs
local normal, empty = ms.MagOut + ms.MagIn, ms.EmptyMagOut + ms.EmptyMagIn + ms.Bolt
service:EndTest(
	`Damage={hit}, reload={normal}/{empty} ms, client 1/2 (375 ms, ping): {reports[clients[1]]}/{reports[clients[2]]}`
)
