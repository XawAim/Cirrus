--!strict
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
local general = {
	spec("ViewScale", "Масштаб оружия", 0.5, 1.6, 3),
	spec("Sway", "Покачивание   ·   амплитуда", 0, 0.15, 3),
	spec("SwaySpeed", "Покачивание   ·   скорость", 0, 3, 2),
	spec("SlideEyes", "Слайд   ·   высота глаз", 1.2, 3.8, 2),
	spec("DefaultFov", "Угол обзора   ·   FOV°", 80, 120, 0),
}
local gui = Instance.new("ScreenGui")
gui.Name = "ViewmodelTuner"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 40
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local panel = ui.box(gui, "Panel", 16, 0, 364, 492, ui.panel)
panel.Visible = false
panel.AnchorPoint = Vector2.new(0, 0.5)
panel.Position = UDim2.new(0, 16, 0.5, 0)
local scale = Instance.new("UIScale")
scale.Parent = panel
local function fit()
	scale.Scale = math.clamp(math.min((gui.AbsoluteSize.Y - 16) / 492, (gui.AbsoluteSize.X - 32) / 364), 0.5, 1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()
ui.box(panel, "Accent", 0, 0, 364, 3, ui.accent)
ui.label(panel, "M4A1   /   VIEWMODEL", 16, 12, 265, 17, ui.ink)
ui.label(panel, "STUDIO     •     настройки на время Play", 16, 34, 294, 12, ui.muted)
local page = "Hip"
local preview = true
local slidePreview = false
local tabs: { [string]: TextButton } = {}
local rows = {}
local function values(): { [string]: number }
	if page == "General" then
		return settings.values
	end
	local cf = settings.poses[page]
	local rx, ry, rz = cf:ToEulerAnglesXYZ()
	return { X = cf.X, Y = cf.Y, Z = -cf.Z, Pitch = math.deg(rx), Yaw = math.deg(ry), Roll = math.deg(rz) }
end
local function write(key: string, n: number)
	if page == "General" then
		settings.values[key] = n
	else
		local v = values()
		v[key] = n
		settings.poses[page] = CFrame.new(v.X, v.Y, -v.Z)
			* CFrame.Angles(math.rad(v.Pitch), math.rad(v.Yaw), math.rad(v.Roll))
	end
	settings.changed:Fire()
end
for i = 1, 6 do
	rows[i] = ui.slider(panel, i, write)
end
local function updatePreview()
	settings.preview = if not settings.open
		then ""
		elseif page == "General" then (if slidePreview then "Slide" else "")
		elseif preview then page
		else ""
	settings.changed:Fire()
end
local toggle = ui.button(panel, "Preview", "", 16, 96, 332, function()
	if page == "General" then
		slidePreview = not slidePreview
	else
		preview = not preview
	end
	updatePreview()
end)
for i, name in { "Hip", "ADS", "Sprint", "TacSprint", "General" } do
	local titles = { "Бедро", "ADS", "Бег", "Так. бег", "Общие" }
	tabs[name] = ui.button(panel, name, titles[i], 16 + (i - 1) * 67, 61, 64, function()
		page = name
		updatePreview()
	end)
end
local function refresh()
	if not settings.open then
		return
	end
	for name, b in tabs do
		ui.select(b, name == page)
	end
	local isGeneral = page == "General"
	local active = if isGeneral then slidePreview else preview
	toggle.Text = (if isGeneral then "Камера слайда" else "Предпросмотр позы")
		.. (if active then "   •   ВКЛ" else "   •   ВЫКЛ")
	toggle.TextColor3 = if active then ui.accent else ui.muted
	local fields = if isGeneral then general else axes
	local v = values()
	for i, show in rows do
		local field = fields[i]
		show(field, if field then v[field.key] else 0)
	end
end
settings.changed.Event:Connect(refresh)
ui.box(panel, "Divider", 16, 429, 332, 1, ui.field)
ui.button(panel, "Reset", "Сбросить всё", 16, 445, 140, settings.reset)
local exportPanel = ui.box(panel, "ExportPanel", 0, 58, 364, 434, ui.panel)
exportPanel.Visible = false
exportPanel.ZIndex = 4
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
text.TextSize = 13
text.Font = Enum.Font.Code
text.Size = UDim2.fromOffset(332, 330)
text.Position = UDim2.fromOffset(16, 42)
text.Parent = exportPanel
ui.label(exportPanel, "Выдели текст и скопируй: ⌘C / Ctrl+C", 16, 10, 332, 13, ui.accent)
ui.button(exportPanel, "Back", "Назад", 16, 387, 332, function()
	exportPanel.Visible = false
end)
ui.button(panel, "Export", "Экспорт конфига", 164, 445, 184, function()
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
	panel.Visible = settings.open
	exportPanel.Visible = false
	slidePreview = false
	updatePreview()
end
local close = ui.button(panel, "Close", "F4   ×", 284, 15, 64, switch)
close.Modal = true
local hotkeys = context("TunerKeys")
hotkeys.Enabled = true
bind(hotkeys, "ToggleTuner", Enum.KeyCode.F4).Pressed:Connect(switch)
