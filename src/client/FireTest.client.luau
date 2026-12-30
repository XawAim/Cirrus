--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local started = false
local function start()
	if started or not workspace:GetAttribute("FireTestReady") then
		return
	end
	started = true
	local ctx = player:WaitForChild("PlayContext")
	local function bind(name: string)
		local b = Instance.new("InputBinding")
		b.Type = Enum.InputBindingType.Scriptable
		b.Parent = ctx:WaitForChild(name)
		return b
	end
	local mode, fire, aim = bind("FireMode"), bind("Fire"), bind("Aim")
	local root = (player.Character or player.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart") :: BasePart
	local deadline = os.clock() + 30
	repeat
		aim:Fire(true)
		task.wait(0.1)
	until workspace:GetAttribute("FireTestAt") or os.clock() > deadline
	aim:Fire(false)
	local at = workspace:GetAttribute("FireTestAt")
	if not at then
		return
	end
	local function waitUntil(t: number)
		task.wait(math.max(0, at + t - workspace:GetServerTimeNow()))
	end
	waitUntil(-1)
	local camera = workspace.CurrentCamera :: Camera
	if root:GetAttribute("TestVictim") then
		return
	end
	-- Проверяем точную стрельбу в ADS. Scriptable удерживает центр на манекене.
	aim:Fire(true)
	camera.CameraType = Enum.CameraType.Scriptable
	local run = game:GetService("RunService")
	run:BindToRenderStep("FireTestCamera", Enum.RenderPriority.Camera.Value + 3, function()
		local pos = root.Position + Vector3.yAxis * 1.5
		camera.CFrame = CFrame.lookAt(pos, root:GetAttribute("TestTarget"))
	end)
	waitUntil(0)
	mode:Fire(true)
	waitUntil(0.12)
	mode:Fire(false)
	waitUntil(0.3)
	fire:Fire(true)
	waitUntil(0.8)
	fire:Fire(false)
	local pause = if workspace:GetAttribute("FireTestDuel") then 10 else 0
	waitUntil(1.3 + pause)
	mode:Fire(true)
	waitUntil(1.45 + pause)
	mode:Fire(false)
	waitUntil(1.7 + pause)
	fire:Fire(true)
	waitUntil(4.25 + pause)
	fire:Fire(false)
	waitUntil(4.4 + pause)
	fire:Fire(false)
	aim:Fire(false)
end
workspace:GetAttributeChangedSignal("FireTestReady"):Connect(start)
start()
