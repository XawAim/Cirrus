--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
local player = game:GetService("Players").LocalPlayer
local loadout = require(game:GetService("ReplicatedStorage").Shared.Weapons.Loadout)
local studio = game:GetService("RunService"):IsStudio()
local tuning = if studio then require(game:GetService("ReplicatedStorage").Shared.Weapons.StudioTuning) else nil
local tuningLink: RBXScriptConnection? = nil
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
controls.Text = "1  M4A1    2  M19    V  РЕЖИМ    R  ПЕРЕЗАРЯДКА"
controls.Size = UDim2.fromOffset(350, 20)
local feedback = text("Hit", 92, 15)
feedback.TextColor3 = Color3.fromRGB(255, 189, 110)
local zones: { [string]: string } = {
	Head = "ГОЛОВА",
	UpperTorso = "ГРУДЬ",
	LowerTorso = "ЖИВОТ",
	Arms = "РУКА",
	Legs = "НОГА",
}
local function setup(character: Model)
	local root = character:WaitForChild("HumanoidRootPart")
	feedback.Text = ""
	root:GetAttributeChangedSignal("HitCount"):Connect(function()
		if character ~= player.Character then
			return
		end
		local id = root:GetAttribute("HitCount")
		local hp = root:GetAttribute("HitHp") or -1
		local zone = zones[root:GetAttribute("HitZone")] or "ПОПАДАНИЕ"
		local result = if root:GetAttribute("HitKill") then "ЦЕЛЬ ПОРАЖЕНА" else zone
		feedback.Text = if hp >= 0 then `{result}   −{root:GetAttribute("HitDamage")}   /   {hp} HP` else result
		task.delay(1.25, function()
			if player.Character == character and root:GetAttribute("HitCount") == id then
				feedback.Text = ""
			end
		end)
	end)
	local function update()
		if character ~= player.Character then
			return
		end
		local rifle = loadout[Slots.kind(root)]
		local mag = root:GetAttribute("Magazine") or rifle.MagazineSize
		local reserve = root:GetAttribute("Reserve") or rifle.StartingReserve
		local mode = rifle.Modes[root:GetAttribute("FireMode") or 1] or rifle.Modes[1]
		local loading = (root:GetAttribute("ReloadLeft") or 0) > 0
		local stage = root:GetAttribute("ReloadStage")
		ammo.Text = if studio and rifle.InfiniteAmmo == 1 then "∞" else string.format("%02d  /  %02d", mag, reserve)
		local action = if (root:GetAttribute("EquipLeft") or 0) > 0
			then "СМЕНА"
			elseif studio and rifle.InfiniteAmmo == 1 then string.upper(mode)
			elseif stage == "MagOut" then if loading then "ВСТАВКА" else "БЕЗ МАГАЗИНА"
			elseif stage == "MagIn" then if loading then "ЗАТВОР" else "НУЖЕН ЗАТВОР"
			elseif loading then "ПЕРЕЗАРЯДКА"
			else string.upper(mode)
		status.Text = `{rifle.Id}    •    {action}`
	end
	for _, name in
		{ "Magazine", "Reserve", "FireMode", "ReloadLeft", "ReloadStage", "WeaponSlot", "WeaponKind", "EquipLeft" }
	do
		root:GetAttributeChangedSignal(name):Connect(update)
	end
	if tuning then
		if tuningLink then
			tuningLink:Disconnect()
		end
		tuningLink = tuning.changed:Connect(update)
	end
	update()
end
player.CharacterAdded:Connect(setup)
if player.Character then
	task.spawn(setup, player.Character)
end
