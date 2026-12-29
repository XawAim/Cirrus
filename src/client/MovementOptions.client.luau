--!strict
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "MovementOptions"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0.95, 0, 0, 36)
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.fromScale(0.5, 0.035)
label.BackgroundColor3 = Color3.fromRGB(18, 24, 29)
label.BackgroundTransparency = 0.22
label.TextColor3 = Color3.fromRGB(209, 247, 207)
label.Font = Enum.Font.GothamMedium
label.TextSize = 14
label.TextWrapped = true
label.Visible = false
label.Parent = gui
local modes = { "переключение", "удержание", "автоспринт", "авто TacSprint" }
local links: { RBXScriptConnection } = {}
local version = 0
local function setup(c: Model)
	for _, link in links do
		link:Disconnect()
	end
	table.clear(links)
	local function show()
		version += 1
		local n = version
		local run = modes[(c:GetAttribute("RunMode") or 0) + 1]
		local crouch = if c:GetAttribute("HoldCrouch") then "удержание" else "переключение"
		local exit = if c:GetAttribute("LowExit") then "присед" else "встать"
		label.Text =
			`H · Спринт: {run}     /     J · Присед: {crouch}     /     K · После слайда: {exit}`
		label.Visible = true
		task.delay(3, function()
			if version == n then
				label.Visible = false
			end
		end)
	end
	for _, name in { "RunMode", "HoldCrouch", "LowExit" } do
		table.insert(links, c:GetAttributeChangedSignal(name):Connect(show))
	end
	show()
end
player.CharacterAdded:Connect(setup)
if player.Character then
	setup(player.Character)
end
