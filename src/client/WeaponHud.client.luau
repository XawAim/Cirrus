--!strict
local player = game:GetService("Players").LocalPlayer
local rifle = require(game:GetService("ReplicatedStorage").Shared.Config.M4A1)
local gui = Instance.new("ScreenGui")
gui.Name = "WeaponHud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local function text(name: string, bottom: number, size: number): TextLabel
	local line = Instance.new("TextLabel")
	line.Name = name
	line.AnchorPoint = Vector2.one
	line.Position = UDim2.new(1, -24, 1, -bottom)
	line.Size = UDim2.fromOffset(270, size + 8)
	line.BackgroundTransparency = 1
	line.TextXAlignment = Enum.TextXAlignment.Right
	line.TextColor3 = Color3.fromRGB(244, 247, 241)
	line.TextStrokeTransparency = 0.4
	line.TextSize = size
	line.Font = Enum.Font.GothamBold
	line.Text = ""
	line.Parent = gui
	return line
end
local ammo = text("Ammo", 30, 26)
local status = text("Status", 65, 14)
local controls = text("Controls", 10, 12)
controls.Text = "V  РЕЖИМ     R  ПЕРЕЗАРЯДКА"
local function setup(character: Model)
	local root = character:WaitForChild("HumanoidRootPart")
	local function update()
		if character ~= player.Character then
			return
		end
		local mag = root:GetAttribute("Magazine") or rifle.MagazineSize
		local reserve = root:GetAttribute("Reserve") or rifle.StartingReserve
		local mode = rifle.Modes[root:GetAttribute("FireMode") or 1]
		local loading = (root:GetAttribute("ReloadLeft") or 0) > 0
		ammo.Text = string.format("%02d  /  %02d", mag, reserve)
		status.Text = if loading then "ПЕРЕЗАРЯДКА" else `M4A1    •    {string.upper(mode)}`
	end
	for _, name in { "Magazine", "Reserve", "FireMode", "ReloadLeft" } do
		root:GetAttributeChangedSignal(name):Connect(update)
	end
	update()
end
player.CharacterAdded:Connect(setup)
if player.Character then
	task.spawn(setup, player.Character)
end
