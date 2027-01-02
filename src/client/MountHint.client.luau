--!strict
local player = game:GetService("Players").LocalPlayer
local mount = require(game:GetService("ReplicatedStorage").Shared.Weapons.Mount)
local names: { [string]: string } = { Left = "СЛЕВА", Right = "СПРАВА", Top = "СВЕРХУ" }
local gui = Instance.new("ScreenGui")
gui.Name = "MountHint"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
local label = Instance.new("TextLabel")
label.Name = "Status"
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Position = UDim2.fromScale(0.5, 0.63)
label.Size = UDim2.fromOffset(284, 30)
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.BackgroundColor3 = Color3.fromRGB(16, 24, 29)
label.BackgroundTransparency = 0.25
label.Visible = false
label.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")
local previous: Instance? = nil
local releasedUntil = 0
local function update(): string?
	local c = player.Character
	local camera = workspace.CurrentCamera
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if
		not c
		or not camera
		or not root
		or not root:IsA("BasePart")
		or not h
		or h.Health <= 0
		or root:GetAttribute("Health") == 0
	then
		return nil
	end
	local active = mount.side(root)
	if active then
		previous = root
		releasedUntil = 0
		label.TextColor3 = Color3.fromRGB(52, 225, 196)
		return `УПОР {names[active]}   •   E / LB  СНЯТЬ`
	end
	if previous == root then
		previous = nil
		releasedUntil = os.clock() + 0.65
	end
	if os.clock() < releasedUntil then
		label.TextColor3 = Color3.new(1, 1, 1)
		return "УПОР СНЯТ"
	end
	if
		not c:GetAttribute("Aiming")
		or (root:GetAttribute("ReloadLeft") or 0) > 0
		or (root:GetAttribute("EquipLeft") or 0) > 0
	then
		return nil
	end
	label.TextColor3 = Color3.new(1, 1, 1)
	local side = mount.support(c, camera.CFrame, nil)
	if not side then
		local range = workspace:FindFirstChild("MountRange")
		local mark = range and range:FindFirstChild("Top")
		if mark and mark:IsA("BasePart") and (root.Position - mark.Position).Magnitude < 14 then
			return "На метку • Целься мимо края"
		end
		return nil
	end
	if h.MoveDirection.Magnitude > 0.05 then
		return "Остановись для упора"
	end
	if h.FloorMaterial == Enum.Material.Air then
		return nil
	end
	return `E / LB   •   ВКЛЮЧИТЬ УПОР {names[side]}`
end
while gui.Parent do
	local text = update()
	label.Visible = text ~= nil
	label.Text = text or ""
	task.wait(0.08)
end
