--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
if service:GetTestArgs() ~= "CirrusFire" then
	return
end
local players = game:GetService("Players")
local range = workspace:WaitForChild("CirrusShootingRange", 15)
local roots: { BasePart } = {}
local deadline = os.clock() + 40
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
if #roots ~= 2 or not range then
	service:EndTest("timeout")
	return
end
task.wait(2)
local results = {}
for i, root in roots do
	local target = range:FindFirstChild(`Target{i * 5}`) :: Model
	local torso = target:FindFirstChild("UpperTorso") :: Part
	root.CFrame = CFrame.new(torso.Position.X, 3.1, -12)
	root:SetAttribute("TargetZ", torso.Position.Z)
	local row = { semi = 0, count = 0, mag = 0, reserve = 0, ping = 0, minHp = 200 }
	table.insert(results, row)
	target:GetAttributeChangedSignal("Health"):Connect(function()
		row.minHp = math.min(row.minHp, target:GetAttribute("Health"))
	end)
end
workspace:SetAttribute("FireTestReady", true)
deadline = os.clock() + 25
repeat
	task.wait(0.1)
until ((roots[1].Parent :: Model):GetAttribute("Aiming") and (roots[2].Parent :: Model):GetAttribute("Aiming"))
	or os.clock() > deadline
if os.clock() > deadline then
	service:EndTest("clients did not acknowledge Aim")
	return
end
local at = workspace:GetServerTimeNow() + 4
workspace:SetAttribute("FireTestAt", at)
task.wait(5.2)
for i, root in roots do
	local char = root.Parent :: Model
	results[i].semi = char:GetAttribute("TestShots") or 0
	results[i].ping = math.round((players:GetPlayerFromCharacter(char) :: Player):GetNetworkPing() * 1000)
end
task.wait(5.5)
for i, root in roots do
	results[i].count = (root.Parent :: Model):GetAttribute("TestShots") or 0
	results[i].mag = root:GetAttribute("Magazine")
	results[i].reserve = root:GetAttribute("Reserve")
end
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
