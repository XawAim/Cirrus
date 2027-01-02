--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local input = game:GetService("UserInputService")
local settings = require(script.Parent:WaitForChild("ViewSettings"))
local ui = require(script.Parent:WaitForChild("TunerControls"))
type Spec = ui.Spec
local function spec(key: string, title: string, min: number, max: number, decimals: number): Spec
	return { key = key, title = title, min = min, max = max, decimals = decimals }
end
local axes = {
	spec("X", "X   ·   вправо", -1.5, 1.5, 3),
	spec("Y", "Y   ·   вверх", -1.5, 1, 3),
	spec("Z", "Z   ·   вперёд", 0.1, 2.5, 3),
	spec("Pitch", "Наклон   ·   X°", -89, 89, 2),
	spec("Yaw", "Поворот   ·   Y°", -89, 89, 2),
	spec("Roll", "Крен   ·   Z°", -180, 180, 2),
}
local grips = {
	spec("LX", "Левая   ·   вправо", -0.25, 0.25, 4),
	spec("LY", "Левая   ·   вверх", -0.25, 0.25, 4),
	spec("LZ", "Левая   ·   к дулу", -0.35, 0.35, 4),
	spec("RX", "Правая   ·   вправо", -0.25, 0.25, 4),
	spec("RY", "Правая   ·   вверх", -0.25, 0.25, 4),
	spec("RZ", "Правая   ·   к дулу", -0.35, 0.35, 4),
}
local general = {
	spec("ViewScale", "Масштаб оружия", 0.5, 1.6, 3),
	spec("Sway", "Покачивание   ·   амплитуда", 0, 0.15, 3),
	spec("SwaySpeed", "Покачивание   ·   скорость", 0, 3, 2),
	spec("SlideEyes", "Слайд   ·   высота глаз", 1.2, 3.8, 2),
	spec("DefaultFov", "FOV мира   ·   °", 80, 120, 0),
	spec("WeaponFov", "FOV оружия   ·   °", 50, 100, 0),
}
local gui = Instance.new("ScreenGui")
gui.Name = "ViewmodelTuner"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 40
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local menu = ui.box(gui, "Menu", 16, 0, 500, 492, ui.panel)
local panel = ui.box(menu, "Panel", 136, 0, 364, 492, ui.panel)
local options = require(script.Parent:WaitForChild("ControlOptions"))(panel)
local editor = require(script.Parent:WaitForChild("WeaponEditor"))(panel)
local controlFields = { [5] = spec("Sensitivity", "Чувствительность ADS", 0.1, 2, 2), [6] = general[5] }
menu.Visible = false
menu.AnchorPoint = Vector2.new(0, 0.5)
menu.Position = UDim2.new(0, 16, 0.5, 0)
local scale = Instance.new("UIScale")
scale.Parent = menu
local function fit()
	scale.Scale = math.clamp(math.min((gui.AbsoluteSize.Y - 16) / 492, (gui.AbsoluteSize.X - 32) / 500), 0.5, 1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
ui.box(menu, "Accent", 0, 0, 500, 3, ui.accent).ZIndex = 2
ui.label(menu, "НАСТРОЙКИ", 14, 14, 120, 15, ui.accent)
ui.box(menu, "Divider", 135, 16, 1, 460, ui.field)
local selectors: { TextButton } = {}
local exportPanel = ui.box(panel, "ExportPanel", 0, 58, 364, 434, ui.panel)
exportPanel.Visible = false
exportPanel.ZIndex = 4
ui.label(panel, "Только на время Play", 16, 37, 260, 12, ui.muted)
local page = "Controls"
local gripPose = "Hip"
local preview = true
local slidePreview = false
local tabs: { [string]: TextButton } = {}
local rows = {}
local function values(): { [string]: number }
	local profile = settings.profiles[settings.slot]
	if page == "General" or page == "Controls" then
		local v = table.clone(profile.values)
		v.SlideEyes, v.DefaultFov = settings.values.SlideEyes, settings.values.DefaultFov
		v.WeaponFov = settings.values.WeaponFov
		return v
	elseif page == "Grip" then
		return profile.values
	end
	local cf = profile.poses[page]
	local rx, ry, rz = cf:ToEulerAnglesXYZ()
	return { X = cf.X, Y = cf.Y, Z = -cf.Z, Pitch = math.deg(rx), Yaw = math.deg(ry), Roll = math.deg(rz) }
end
local function write(key: string, n: number)
	local profile = settings.profiles[settings.slot]
	if key == "SlideEyes" or key == "DefaultFov" or key == "WeaponFov" then
		settings.values[key] = n
	elseif page == "General" or page == "Grip" or page == "Controls" then
		profile.values[key] = n
	else
		local v = values()
		v[key] = n
		profile.poses[page] = CFrame.new(v.X, v.Y, -v.Z)
			* CFrame.Angles(math.rad(v.Pitch), math.rad(v.Yaw), math.rad(v.Roll))
	end
	settings.changed:Fire()
end
for i = 1, 6 do
	rows[i] = ui.slider(panel, i, write)
end
local function updatePreview()
	settings.reloadPreview = ""
	settings.preview = if not settings.open
			or page == "Controls"
			or page == "Stats"
		then ""
		elseif page == "General" then (if slidePreview then "Slide" else "")
		elseif page == "Grip" then gripPose
		elseif preview then page
		else ""
	settings.changed:Fire()
end
for slot, name in { "M4A1", "M19" } do
	selectors[slot] = ui.button(panel, name, name, 16 + (slot - 1) * 127, 8, 122, function()
		exportPanel.Visible = false
		settings.slot = slot
		updatePreview()
	end)
end
local toggle = ui.button(panel, "Preview", "", 16, 96, 332, function()
	if page == "General" then
		slidePreview = not slidePreview
	elseif page == "Grip" then
		gripPose = if gripPose == "Hip" then "ADS" else "Hip"
	else
		preview = not preview
	end
	updatePreview()
end)
for i, name in { "Controls", "Stats", "General", "Grip", "Hip", "Crouch", "ADS", "Sprint", "TacSprint" } do
	local titles = {
		"Управление",
		"Характеристики",
		"Камера и ствол",
		"Хват",
		"От бедра",
		"Присед",
		"Прицел",
		"Спринт",
		"Так. спринт",
	}
	tabs[name] = ui.button(menu, name, titles[i], 10, 61 + (i - 1) * 39, 115, function()
		exportPanel.Visible = false
		if name == "Grip" then
			gripPose = if page == "ADS" then "ADS" else "Hip"
		end
		page = name
		updatePreview()
	end)
end
for index, title in { "Перезарядка", "Пустой маг." } do
	ui.button(menu, "ReloadPreview" .. index, title, 10, 412 + (index - 1) * 37, 115, function()
		exportPanel.Visible = false
		page = "Hip"
		preview = true
		updatePreview()
		settings.reloadStart = os.clock()
		settings.reloadPreview = if index == 1 then "Reload" else "Empty"
	end)
end
local camo = ui.button(panel, "Camo", "", 216, 96, 132, function()
	settings.gold = not settings.gold
	local ctx = player:FindFirstChild("PlayContext")
	local gold = ctx and ctx:FindFirstChild("GoldPreview")
	if gold and gold:IsA("InputAction") then
		gold:Fire(true)
		task.delay(0.1, function()
			gold:Fire(false)
		end)
	end
	settings.changed:Fire()
end)
local wrist = ui.button(panel, "Wrist", "", 216, 96, 132, function()
	settings.wrist = (settings.wrist + 1) % 3
	settings.changed:Fire()
end)
local resetCamera = ui.button(
	panel,
	"ResetCamera",
	"Сброс камеры для обоих стволов",
	16,
	396,
	332,
	settings.resetCamera
)
local reset = ui.button(panel, "Reset", "", 16, 445, 140, function()
	if page == "Controls" then
		settings.resetControls()
	elseif page == "Crouch" then
		settings.resetCrouch()
	else
		settings.reset()
	end
end)
local exportButton: TextButton
local function refresh()
	local stats = page == "Stats"
	editor(settings.open and stats, settings.slot)
	if not settings.open then
		return
	end
	for name, b in tabs do
		ui.select(b, name == page)
	end
	for slot, b in selectors do
		ui.select(b, slot == settings.slot)
	end
	local isGeneral = page == "General"
	local controls = page == "Controls"
	options(controls)
	toggle.Visible = not controls and not stats
	reset.Visible = not stats
	exportButton.Visible = not stats
	resetCamera.Visible = isGeneral
	camo.Visible = page == "Hip" and settings.slot == 1
	wrist.Visible = isGeneral
	wrist.Text = ({ "Без аксессуара", "Часы UTC", "Браслет" })[settings.wrist + 1]
	toggle.Size = UDim2.fromOffset(if camo.Visible or isGeneral then 194 else 332, toggle.Size.Y.Offset)
	camo.Text = if settings.gold then "Снять FullGold" else "Надеть FullGold"
	if stats then
		for _, show in rows do
			show(nil, 0)
		end
		return
	end
	reset.Text = if controls
		then "Сброс управления"
		elseif page == "Crouch" then "Сброс приседа"
		else "Сброс оружия"
	local active = if isGeneral then slidePreview else preview
	toggle.Text = (if isGeneral then "Камера слайда" else "Предпросмотр позы")
		.. (if active then "   •   ВКЛ" else "   •   ВЫКЛ")
	toggle.TextColor3 = if active then ui.accent else ui.muted
	if camo.Visible then
		toggle.Text = if active then "Предпросмотр • ВКЛ" else "Предпросмотр • ВЫКЛ"
	end
	if page == "Grip" then
		toggle.Text = if gripPose == "ADS"
			then "Хват в ADS   →   от бедра"
			else "Хват от бедра   →   ADS"
		toggle.TextColor3 = ui.accent
	end
	local fields = if controls then controlFields elseif isGeneral then general elseif page == "Grip" then grips else axes
	local v = values()
	for i, show in rows do
		local row = panel:FindFirstChild(`Row{i}`) :: Frame
		row.Position = UDim2.fromOffset(16, 130 + (i - 1) * (if isGeneral then 43 else 48))
		local field = fields[i]
		show(field, if field then v[field.key] else 0)
	end
end
settings.changed.Event:Connect(refresh)
ui.box(panel, "Divider", 16, 429, 332, 1, ui.field)
local text = Instance.new("TextBox")
text.Name = "Config"
text.MultiLine = true
text.ClearTextOnFocus = false
text.TextWrapped = true
text.TextColor3 = ui.ink
text.BackgroundColor3 = ui.field
text.BorderSizePixel = 0
text.TextXAlignment = Enum.TextXAlignment.Left
text.TextYAlignment = Enum.TextYAlignment.Top
text.TextSize = 12
text.Font = Enum.Font.Code
text.Size = UDim2.fromOffset(332, 330)
text.Position = UDim2.fromOffset(16, 42)
text.Parent = exportPanel
ui.label(exportPanel, "Выдели текст и скопируй: ⌘C / Ctrl+C", 16, 10, 332, 13, ui.accent)
ui.button(exportPanel, "Back", "Назад", 16, 387, 332, function()
	exportPanel.Visible = false
end)
exportButton = ui.button(panel, "Export", "Экспорт конфига", 164, 445, 184, function()
	text.Text = settings.export()
	exportPanel.Visible = true
	text:CaptureFocus()
	text.CursorPosition = #text.Text + 1
	text.SelectionStart = 1
end)

-- Перехватываем ЛКМ и ПКМ только пока открыта панель, чтобы не стрелять в меню.
local function context(name: string)
	local ctx = Instance.new("InputContext")
	ctx.Name = name
	ctx.Priority = 4000
	ctx.Sink = true
	ctx.Parent = gui
	return ctx
end
local function bind(ctx: InputContext, name: string, key: Enum.KeyCode)
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = action
	action.Parent = ctx
	return action
end
local clicks = context("TunerMouse")
clicks.Enabled = false
bind(clicks, "Select", Enum.KeyCode.MouseLeftButton)
bind(clicks, "Alternate", Enum.KeyCode.MouseRightButton)
local function switch()
	local focus = input:GetFocusedTextBox()
	if focus and focus:IsDescendantOf(gui) then
		focus:ReleaseFocus()
	end
	settings.open = not settings.open
	if settings.open then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		settings.slot = if root then Slots.kind(root) else 1
		run:BindToRenderStep("CirrusTunerCursor", Enum.RenderPriority.Last.Value, function()
			input.MouseBehavior = Enum.MouseBehavior.Default
		end)
	else
		run:UnbindFromRenderStep("CirrusTunerCursor")
		if not game:GetService("GuiService").MenuIsOpen then
			input.MouseBehavior = Enum.MouseBehavior.LockCenter
		end
	end
	clicks.Enabled = settings.open
	menu.Visible = settings.open
	exportPanel.Visible = false
	slidePreview = false
	updatePreview()
end
local close = ui.button(panel, "Close", "F4   ×", 284, 15, 64, switch)
close.Modal = true
local hotkeys = context("TunerKeys")
hotkeys.Enabled = true
bind(hotkeys, "ToggleTuner", Enum.KeyCode.F4).Pressed:Connect(switch)
