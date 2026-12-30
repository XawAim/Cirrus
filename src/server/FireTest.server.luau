--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
local duel = service:GetTestArgs() == "CirrusDuel"
if service:GetTestArgs() ~= "CirrusFire" and not duel then
	return
end
local players = game:GetService("Players")
local range = workspace:WaitForChild("CirrusShootingRange", 15)
local roots: { BasePart } = {}
local deadline = os.clock() + 65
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
	service:EndTest(`timeout: players={#players:GetPlayers()}, characters={#roots}, range={range ~= nil}`)
	return
end
task.wait(2)
local results = {}
for i, root in roots do
	local target = range:FindFirstChild(`Target{i * 5}`) :: Model
	local torso = target:FindFirstChild("UpperTorso") :: Part
	root.CFrame = CFrame.new(torso.Position.X, 3.1, -12)
	root:SetAttribute("TestTarget", torso.Position)
	local row = { semi = 0, count = 0, mag = 0, reserve = 0, ping = 0, minHp = 200, firstHp = 200, hits = 0, reset = 0 }
	table.insert(results, row)
	target:GetAttributeChangedSignal("Health"):Connect(function()
		row.minHp = math.min(row.minHp, target:GetAttribute("Health"))
	end)
end
if duel then
	local shooter, victim = roots[1], roots[2]
	shooter.CFrame = CFrame.new(-20, 3.1, -12)
	victim.CFrame = CFrame.new(-20, 3.1, -24) * CFrame.Angles(0, math.pi, 0)
	shooter:SetAttribute("TestTarget", Vector3.new(-20, 3.7, -24))
	victim:SetAttribute("TestTarget", Vector3.new(-20, 3.7, -12))
	victim:SetAttribute("TestVictim", true)
	workspace:SetAttribute("FireTestDuel", true)
	task.wait(10)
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
if duel then
	local shooter, victim = roots[1], roots[2]
	local old = victim.Parent :: Model
	local player = players:GetPlayerFromCharacter(old) :: Player
	local deaths = 0
	local h = old:FindFirstChildOfClass("Humanoid") :: Humanoid
	h.Died:Connect(function()
		deaths += 1
	end)
	local result = { initial = h.Health, ping = math.round(player:GetNetworkPing() * 1000) }
	workspace:SetAttribute("FireTestAt", workspace:GetServerTimeNow() + 4)
	task.wait(5.2)
	result.first = h.Health
	result.zone = shooter:GetAttribute("HitZone")
	task.wait(6)
	result.healing = h.Health
	task.wait(3)
	result.healed = h.Health
	task.wait(8)
	result.deaths = deaths
	local current = player.Character
	local fresh = current and current:FindFirstChildOfClass("Humanoid")
	result.respawn = if current ~= old and fresh then fresh.Health else 0
	service:EndTest(game:GetService("HttpService"):JSONEncode(result))
	return
end
local at = workspace:GetServerTimeNow() + 4
workspace:SetAttribute("FireTestAt", at)
task.wait(5.2)
for i, root in roots do
	local char = root.Parent :: Model
	results[i].semi = char:GetAttribute("TestShots") or 0
	results[i].firstHp = results[i].minHp
	results[i].firstSpread = root:GetAttribute("ShotSpread")
	results[i].ping = math.round((players:GetPlayerFromCharacter(char) :: Player):GetNetworkPing() * 1000)
end
task.wait(5.5)
for i, root in roots do
	results[i].count = (root.Parent :: Model):GetAttribute("TestShots") or 0
	results[i].mag = root:GetAttribute("Magazine")
	results[i].reserve = root:GetAttribute("Reserve")
	results[i].hits = root:GetAttribute("HitCount") or 0
	results[i].lastSpread = root:GetAttribute("ShotSpread")
	results[i].burst = root:GetAttribute("Burst")
	results[i].reset = (range:FindFirstChild(`Target{i * 5}`) :: Model):GetAttribute("Health")
end
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
