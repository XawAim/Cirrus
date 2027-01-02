--!strict
local service = game:GetService("StudioTestService")
if not game:GetService("RunService"):IsStudio() or service:GetTestArgs() ~= "CirrusOperators" then
	return
end
local players = game:GetService("Players")
local event = Instance.new("RemoteEvent")
event.Name = "OperatorCheck"
local phase = 1
local replies: { [Player]: string } = {}
event.OnServerEvent:Connect(function(player: Player, index: unknown, message: unknown)
	if index == phase and type(message) == "string" and #message <= 500 and not replies[player] then
		replies[player] = message
	end
end)
event.Parent = game.ReplicatedStorage
local report = {}
local deadline = os.clock() + 64
local function ready()
	local list = players:GetPlayers()
	if #list ~= 2 then
		return false
	end
	for _, p in list do
		local c = p.Character
		if not c or not c:FindFirstChild("HumanoidRootPart") or not c:GetAttribute("OperatorId") then
			return false
		end
	end
	return true
end
for round = 1, 2 do
	phase = round
	table.clear(replies)
	repeat
		task.wait(0.2)
	until ready() or os.clock() > deadline
	if not ready() then
		service:EndTest("spawn timeout")
		return
	end
	for i, p in players:GetPlayers() do
		local c = p.Character :: Model
		local root = c:FindFirstChild("HumanoidRootPart") :: BasePart
		root.CFrame = CFrame.lookAlong(Vector3.new(24, 3, i * 7 - 10), Vector3.xAxis)
	end
	task.wait(2)
	event:SetAttribute("Round", round)
	repeat
		task.wait(0.2)
	until (replies[players:GetPlayers()[1]] and replies[players:GetPlayers()[2]]) or os.clock() > deadline
	for _, p in players:GetPlayers() do
		table.insert(report, { round, p.Name, math.round(p:GetNetworkPing() * 1000), replies[p] or "timeout" })
	end
	if os.clock() > deadline then
		break
	end
	if round == 1 then
		for _, p in players:GetPlayers() do
			p:LoadCharacterAsync()
		end
	end
end
service:EndTest(game.HttpService:JSONEncode(report))
