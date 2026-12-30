--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local function binding(action: Instance): InputBinding
	local b = Instance.new("InputBinding")
	b.Type = Enum.InputBindingType.Scriptable
	b.Parent = action
	return b
end
local started = false
local function start()
	local at = workspace:GetAttribute("RangeStart")
	if started or type(at) ~= "number" or at < workspace:GetServerTimeNow() - 1 then
		return
	end
	started = true
	local ctx = player:WaitForChild("PlayContext")
	local move =
		binding(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
	local sprint = binding(ctx:WaitForChild("Sprint"))
	local slide = binding(ctx:WaitForChild("Crouch"))
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, Vector3.xAxis)
	local function untilTime(offset: number)
		task.wait(math.max(0, at + offset - workspace:GetServerTimeNow()))
	end
	untilTime(0)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, Vector3.xAxis)
	local run = game:GetService("RunService")
	local count, backstep = 0, 0
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local last = root.Position.X
	local rollback = run.Rollback:Connect(function()
		count += 1
	end)
	local sample = run.RenderStepped:Connect(function()
		local x = root.Position.X
		backstep = math.max(backstep, last - x)
		last = x
	end)
	local drive = run.Heartbeat:Connect(function()
		move:Fire(Vector2.new(0, 1))
	end)
	move:Fire(Vector2.new(0, 1))
	if workspace:GetAttribute("RangeHigh") then
		local jump = binding(ctx:WaitForChild("Leap"))
		untilTime(1.05)
		jump:Fire(true)
		untilTime(1.3)
		jump:Fire(false)
		drive:Disconnect()
		move:Fire(Vector2.zero)
	else
		local reloadCase = root:GetAttribute("ReloadCase")
		local reload = if reloadCase then binding(ctx:WaitForChild("Reload")) else nil
		if reload then
			local fire = binding(ctx:WaitForChild("Fire"))
			untilTime(0.15)
			fire:Fire(true)
			untilTime(0.36)
			fire:Fire(false)
		end
		untilTime(0.65)
		sprint:Fire(true)
		untilTime(0.9)
		sprint:Fire(false)
		if reload and reloadCase == 1 then
			untilTime(1.1)
			reload:Fire(true)
			untilTime(1.25)
			reload:Fire(false)
		end
		untilTime(1.45)
		slide:Fire(true)
		if reload and reloadCase == 2 then
			untilTime(1.54)
			reload:Fire(true)
			untilTime(1.67)
			reload:Fire(false)
		end
		untilTime(1.7)
		slide:Fire(false)
		if reload then
			local jump = binding(ctx:WaitForChild("Leap"))
			untilTime(if reloadCase == 1 then 2.44 else 1.95)
			jump:Fire(true)
			task.wait(0.12)
			jump:Fire(false)
		end
		untilTime(3.1)
		drive:Disconnect()
		move:Fire(Vector2.zero)
	end
	untilTime(4.1)
	sample:Disconnect()
	rollback:Disconnect()
	print(
		string.format(
			"[RangeCheck] %s rollbacks=%d maxBackstep=%.3f y=%.2f",
			player.Name,
			count,
			backstep,
			root.Position.Y
		)
	)
end
workspace:GetAttributeChangedSignal("RangeStart"):Connect(start)
start()
