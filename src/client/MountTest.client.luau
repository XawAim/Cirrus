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
task.wait(0.65)
tap(if slot == 1 then "Reload" else "Fire")
