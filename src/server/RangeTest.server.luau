--!strict
-- Запуск из Studio: StudioTestService:ExecuteMultiplayerTestAsync(2, "CirrusRange")
if not game:GetService("RunService"):IsStudio() then
	return
end
local service = game:GetService("StudioTestService")
local scenario = service:GetTestArgs()
local high = scenario == "CirrusHigh"
local reloadCheck = scenario == "CirrusReload"
if scenario ~= "CirrusRange" and not high and not reloadCheck then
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
	local pos = spawnPad.Position
		+ (if high then Vector3.new(126, 3, 69 + index * 6 - 9) else Vector3.new(24, 3, index * 6 - 9))
	root.CFrame = CFrame.lookAlong(pos, Vector3.xAxis)
	local model = root.Parent :: Model
	local p = players:GetPlayerFromCharacter(model)
	local result = { name = model.Name, states = {}, distance = 0, pingMs = 0, stopped = false, height = 0 }
	table.insert(results, result)
	if reloadCheck then
		root:SetAttribute("ReloadCase", index)
		local check = { starts = 0, slide = false, jump = false, beganInSlide = false, seconds = 0 }
		result.reload = check
		local last, began = 0, 0
		root:GetAttributeChangedSignal("ReloadLeft"):Connect(function()
			local left = root:GetAttribute("ReloadLeft") or 0
			local slide = model:GetAttribute("MovementStance") == "Slide"
			if left > last then
				check.starts += 1
				began = workspace:GetServerTimeNow()
				check.beganInSlide = slide
			elseif left == 0 and last > 0 then
				check.seconds = workspace:GetServerTimeNow() - began
			end
			if left > 0 then
				check.slide = check.slide or slide
				check.jump = check.jump or model:GetAttribute("JumpActive") == true
			end
			last = left
		end)
	end
	model:GetAttributeChangedSignal("MovementStance"):Connect(function()
		local state = model:GetAttribute("MovementStance")
		table.insert(result.states, { state, math.round((workspace:GetServerTimeNow() - start) * 1000) })
		result.stopped = state == "Walk" and #result.states >= (if high then 2 else 4)
	end)
	if p then
		result.pingMs = math.round(p:GetNetworkPing() * 1000)
	end
end
task.wait(1)
start = workspace:GetServerTimeNow() + 5
workspace:SetAttribute("RangeHigh", high)
workspace:SetAttribute("RangeStart", start)
repeat
	task.wait(0.1)
until (results[1].stopped and results[2].stopped and workspace:GetServerTimeNow() > start + 4.5)
	or workspace:GetServerTimeNow() > start + 10
task.wait(0.6)
for i, root in roots do
	if reloadCheck then
		local check = results[i].reload
		check.mag = root:GetAttribute("Magazine")
		check.reserve = root:GetAttribute("Reserve")
		check.shots = (root.Parent :: Model):GetAttribute("TestShots") or 0
		check.passed = check.starts == 1
			and check.slide
			and check.jump
			and check.beganInSlide == (i == 2)
			and check.shots > 0
			and check.mag == 30
			and check.reserve == 90 - check.shots
	end
	results[i].distance = math.round(root.Position.X - spawnPad.Position.X - (if high then 126 else 24))
	results[i].height = math.round(root.Position.Y * 100) / 100
end
service:EndTest(game:GetService("HttpService"):JSONEncode(results))
