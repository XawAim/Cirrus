--!strict
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local player = game.Players.LocalPlayer
if not player:GetAttribute("MountTestSlot") then
	player:GetAttributeChangedSignal("MountTestSlot"):Wait()
end
local slot = player:GetAttribute("MountTestSlot")
task.spawn(function()
	local event = game.ReplicatedStorage:WaitForChild("MountObservation") :: RemoteEvent
	local name = if slot == 1 then "M19_ThirdPerson" else "M4A1_ThirdPerson"
	local status = "no peer"
	local deadline = os.clock() + 14
	while os.clock() < deadline do
		task.wait(0.08)
		for _, other in game.Players:GetPlayers() do
			if other == player or not other.Character then
				continue
			end
			local c = other.Character
			local base = c:FindFirstChild("HumanoidRootPart")
			local torso = c:FindFirstChild("UpperTorso")
			local gun = workspace:FindFirstChild(name)
			if base and not status:find("angles") then
				status = `{base:GetAttribute("MountSide")} {torso} {gun} {base:GetAttribute("WeaponSlot")}`
			end
			if
				not base
				or not base:IsA("BasePart")
				or not torso
				or not torso:IsA("BasePart")
				or not gun
				or not gun:IsA("Model")
			then
				continue
			end
			local side = base:GetAttribute("MountSide")
			if side ~= "Right" and side ~= "Left" then
				continue
			end
			local function roll(cf: CFrame): number
				local up = base.CFrame:VectorToObjectSpace(cf.UpVector)
				return math.deg(math.atan2(-up.X, up.Y))
			end
			local body, weapon = roll(torso.CFrame), roll(gun:GetPivot())
			local waist = c:FindFirstChild("Waist", true)
			local joint = if waist and waist:IsA("AnimationConstraint") then waist.Attachment0 else nil
			status = `angles {side} {body} {weapon} {joint and joint.Parent} {joint and joint.Orientation.Z}`
			if math.abs(weapon) > 14 and math.abs(body) > 5 then
				event:FireServer(body, weapon)
				return
			end
		end
	end
	event:FireServer(0, 0, status)
end)
local context = player:WaitForChild("PlayContext")
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart") :: BasePart
local function binding(name: string)
	local b = Instance.new("InputBinding")
	b.Type = Enum.InputBindingType.Scriptable
	b.Parent = context:WaitForChild(name)
	return b
end
local function tap(name: string)
	local b = binding(name)
	b:Fire(true)
	task.wait(0.2)
	b:Fire(false)
end
run:BindToRenderStep("MountTest", Enum.RenderPriority.Camera.Value + 10, function()
	local camera = workspace.CurrentCamera
	if camera then
		camera.CFrame = CFrame.new(root.Position + Vector3.yAxis * 1.5)
	end
end)
task.wait(2)
if slot == 2 then
	tap("Secondary")
	task.wait(1.5)
end
binding("Aim"):Fire(true)
repeat
	task.wait()
until player:GetAttribute("MountReady")
task.wait(0.5)
tap("Mount")
repeat
	task.wait()
until player:GetAttribute("MountRelease")
task.wait(0.35)
tap("Mount")
repeat
	task.wait()
until player:GetAttribute("MountAgain") and not root:GetAttribute("MountSide") and not root:GetAttribute("MountAnchor")
task.wait(0.3)
tap("Mount")
repeat
	task.wait()
until player:GetAttribute("MountMove")
local move = Instance.new("InputBinding")
move.Type = Enum.InputBindingType.Scriptable
move.Parent = player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction")
move:Fire(Vector2.new(1, 0))
task.wait(0.25)
move:Fire(Vector2.zero)
repeat
	task.wait()
until player:GetAttribute("MountEdge")
task.wait(0.5)
tap("Mount")
task.wait(1.15)
tap(if slot == 1 then "Reload" else "Fire")
