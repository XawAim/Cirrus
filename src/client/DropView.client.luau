--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage").Shared
local target = require(shared.Weapons.Pickup)
local cfg = require(shared.Config.Handling)
local weapon = require(script.Parent.WeaponModel)
local views = { require(shared.Config.TestWeapon), require(shared.Config.M19View) }
local folder = workspace:WaitForChild("WeaponDrops")
local action = player:WaitForChild("PlayContext"):WaitForChild("Pickup") :: InputAction
local models: { [Instance]: Model } = {}
local function add(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	local index = part:GetAttribute("WeaponKind")
	if not views[index] then
		return
	end
	local rig = weapon.create(part.Name, views[index], 1)
	if not rig then
		return
	end
	rig.setGold(part:GetAttribute("Gold") == true)
	local model = rig.model
	if not part.Parent or models[part] then
		model:Destroy()
		return
	end
	models[part] = model
	model.Name = "Dropped" .. part.Name
	model:PivotTo(CFrame.identity)
	local box = model:GetBoundingBox()
	model:PivotTo(CFrame.new(part.Position) * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.new(-box.Position))
	model.Parent = part
end
folder.ChildAdded:Connect(add)
folder.ChildRemoved:Connect(function(part)
	if models[part] then
		models[part]:Destroy()
		models[part] = nil
	end
end)
for _, part in folder:GetChildren() do
	task.spawn(add, part)
end
local gui = Instance.new("ScreenGui")
gui.Name = "PickupPrompt"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Position = UDim2.fromScale(0.5, 0.62)
label.Size = UDim2.fromOffset(290, 62)
label.BackgroundColor3 = Color3.fromRGB(15, 20, 23)
label.BackgroundTransparency = 0.18
label.BorderSizePixel = 0
label.TextXAlignment = Enum.TextXAlignment.Left
label.Font = Enum.Font.GothamMedium
label.TextSize = 15
label.TextColor3 = Color3.new(1, 1, 1)
label.Parent = gui
local bar = Instance.new("Frame")
bar.BorderSizePixel = 0
bar.BackgroundColor3 = Color3.fromRGB(239, 193, 95)
bar.Position = UDim2.fromScale(0, 1)
bar.Parent = label
local icon = Instance.new("ViewportFrame")
icon.Size = UDim2.fromOffset(124, 56)
icon.Position = UDim2.fromOffset(160, 3)
icon.BackgroundTransparency = 1
icon.Ambient = Color3.fromRGB(190, 190, 190)
icon.Parent = label
local camera = Instance.new("Camera")
camera.FieldOfView = 30
camera.Parent = icon
icon.CurrentCamera = camera
local current: BasePart? = nil
local held = 0
local preview: Model? = nil
game:GetService("RunService").RenderStepped:Connect(function(dt)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local view = workspace.CurrentCamera
	local part = if c
			and root
			and root:IsA("BasePart")
			and view
			and (root:GetAttribute("Health") or 1) > 0
			and (root:GetAttribute("EquipLeft") or 0) <= 0
			and next(models)
		then target(folder, c, root, view.CFrame)
		else nil
	gui.Enabled = part ~= nil and models[part] ~= nil
	if not part or not models[part] then
		current = nil
		held = 0
		return
	end
	if part ~= current then
		current = part
		held = 0
		if preview then
			preview:Destroy()
		end
		preview = models[part]:Clone()
		preview:PivotTo(CFrame.identity)
		local box, size = preview:GetBoundingBox()
		local dist = math.max(size.X / 2.15, size.Y) * 2.15 + size.Z / 2
		camera.CFrame = CFrame.new(box.Position + Vector3.zAxis * dist)
		preview.Parent = icon
	end
	local key = if game:GetService("UserInputService").PreferredInput == Enum.PreferredInput.Gamepad then "→" else "F"
	label.Text = `   {part.Name}\n   [{key}] Удерживать`
	held = if action:GetState() == true then math.min(1, held + dt / cfg.Hold) else 0
	bar.Size = UDim2.new(held, 0, 0, 3)
end)
