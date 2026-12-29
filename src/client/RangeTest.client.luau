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
local function start()
	local at = workspace:GetAttribute("RangeStart")
	if type(at) ~= "number" or at < workspace:GetServerTimeNow() - 1 then
		return
	end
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
	move:Fire(Vector2.new(0, 1))
	untilTime(0.65)
	sprint:Fire(true)
	untilTime(0.9)
	sprint:Fire(false)
	untilTime(1.45)
	slide:Fire(true)
	untilTime(1.7)
	slide:Fire(false)
	untilTime(3.1)
	move:Fire(Vector2.zero)
end
workspace:GetAttributeChangedSignal("RangeStart"):Connect(start)
start()
