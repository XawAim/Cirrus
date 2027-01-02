--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "TrainingBoard"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.fromOffset(282, 86)
label.Position = UDim2.new(0, 16, 0.28, 0)
label.Font = Enum.Font.Code
label.TextSize = 15
label.TextColor3 = Color3.fromRGB(104, 242, 212)
label.BackgroundColor3 = Color3.fromRGB(19, 29, 36)
label.BackgroundTransparency = 0.12
label.BorderSizePixel = 0
label.Visible = false
label.Parent = gui
local marks: { [string]: Part } = {}
local function mark(key: string, position: Vector3?)
	local part = marks[key]
	if not position then
		if part then
			part.Parent = nil
		end
		return
	end
	if not part then
		part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.one * 0.19
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(255, 105, 38)
		marks[key] = part
	end
	part.Position = position
	part.Parent = workspace
end
local current: BasePart? = nil
local connection: RBXScriptConnection? = nil
while gui.Parent do
	task.wait(0.1)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root ~= current then
		if connection then
			connection:Disconnect()
		end
		for _, part in marks do
			part.Parent = nil
		end
		current = nil
		if root and root:IsA("BasePart") then
			current = root
			local function update(key: string)
				if key:match("^Pattern%d+$") then
					mark(key, root:GetAttribute(key))
				end
			end
			connection = root.AttributeChanged:Connect(update)
			for key in root:GetAttributes() do
				update(key)
			end
		end
	end
	label.Visible = false
	if not root then
		continue
	end
	local shots = root:GetAttribute("RangeShots") or 0
	local hits = root:GetAttribute("RangeHits") or 0
	local start = root:GetAttribute("RunStart")
	local result = root:GetAttribute("Result")
	if shots == 0 and not start and not result then
		continue
	end
	local line = if start
		then string.format(
			"08   %.2f с    ЦЕЛИ %d/3",
			workspace:GetServerTimeNow() - start,
			root:GetAttribute("Gates") or 0
		)
		elseif result then string.format("ФИНИШ   %.2f с", result)
		else "CIRRUS   /   ТИР"
	local ttk = root:GetAttribute("RangeTTK") or "—"
	label.Text = string.format(
		"%s\nПОПАЛ %d   МИМО %d   %.0f%%\n%s   TTK %s мс",
		line,
		hits,
		shots - hits,
		100 * hits / math.max(shots, 1),
		root:GetAttribute("RangeLast") or "—",
		ttk
	)
	label.Visible = true
end
