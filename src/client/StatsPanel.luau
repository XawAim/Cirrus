--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local export = require(script.Parent:WaitForChild("WeaponExport"))
local stances = require(script.Parent:WaitForChild("AccuracyEditor")).stances
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local weapons = shared:WaitForChild("Weapons")
local rules = require(weapons:WaitForChild("TuningRules"))
local stats = require(weapons:WaitForChild("WeaponStats"))
local damage = require(weapons:WaitForChild("Damage"))
local accuracy = require(weapons:WaitForChild("Accuracy"))
local hp = require(shared:WaitForChild("Config"):WaitForChild("Combat")).MaxHealth
local zones = {
	{ "UpperTorso", "Верх торса" },
	{ "LowerTorso", "Низ торса" },
	{ "Head", "Голова" },
	{ "Arms", "Руки" },
	{ "Legs", "Ноги" },
}

return function(parent: Frame, refresh: () -> ())
	local frame = ui.box(parent, "Stats", 16, 92, 332, 312, ui.panel)
	local meters = 10
	local function picker(name: string, y: number, options: { { string } })
		local index = 1
		local label = ui.label(frame, options[1][2], 32, y + 4, 122, 13, ui.ink)
		label.TextXAlignment = Enum.TextXAlignment.Center
		for _, delta in { -1, 1 } do
			ui.button(
				frame,
				name .. tostring(delta),
				if delta == 1 then ">" else "<",
				if delta == 1 then 156 else 0,
				y,
				30,
				function()
					index = (index - 1 + delta) % #options + 1
					label.Text = options[index][2]
					refresh()
				end
			)
		end
		return function()
			return options[index][1]
		end
	end
	local zone = picker("Zone", 0, zones)
	local stance = picker("Stance", 35, stances)
	local input = Instance.new("TextBox")
	input.Name = "Meters"
	input.Size = UDim2.fromOffset(78, 30)
	input.Position = UDim2.fromOffset(198, 0)
	input.BackgroundColor3 = ui.field
	input.TextColor3 = ui.ink
	input.TextSize = 14
	input.BorderSizePixel = 0
	input.Text = tostring(meters)
	input.Parent = frame
	input.FocusLost:Connect(function()
		local value = tonumber((input.Text:gsub(",", ".")))
		if value and value >= 0 and value <= 2000 then
			meters = value
		end
		input.Text = tostring(meters)
		refresh()
	end)
	ui.label(frame, "м", 284, 4, 40, 13, ui.ink)
	ui.label(frame, `Цель · {hp} HP`, 198, 39, 134, 13, ui.muted)
	local rows = {
		"Урон",
		"Попадания · BTK",
		"Время · мс",
		"Урон/с · DPS",
		"Ø мин. · см",
		"Ø макс. · см",
	}
	for i, text in rows do
		ui.label(frame, text, 0, 76 + i * 23, 128, 13, ui.ink)
	end
	local function column(x: number, title: string, color: Color3)
		ui.label(frame, title, x, 74, 102, 12, color)
		local cells: { TextLabel } = {}
		for i in rows do
			cells[i] = ui.label(frame, "", x, 76 + i * 23, 102, 13, color)
		end
		return function(weapon: any)
			local r = weapon and stats(weapon, zone(), meters, hp, stance(), damage, accuracy)
			local values = if r
				then {
					tostring(r.damage),
					tostring(r.shots or "—"),
					if r.ms then tostring(math.round(r.ms)) else "—",
					string.format("%.1f", r.dps),
					string.format("%.2f", r.minCm),
					string.format("%.2f", r.maxCm),
				}
				else { if weapon then "Вне дальн." else "Ошибка" }
			for i, cell in cells do
				cell.Text = values[i] or "—"
			end
		end
	end
	local current = column(130, "Применено", ui.muted)
	local preview = column(235, "Черновик", ui.accent)
	local hint = ui.label(frame, "", 0, 239, 332, 12, ui.muted)
	local popup = ui.box(frame, "Export", 0, 0, 332, 312, ui.panel)
	popup.ZIndex = 5
	popup.Visible = false
	local title = ui.label(popup, "", 0, 0, 332, 12, ui.accent)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(0, 26)
	scroll.Size = UDim2.fromOffset(332, 244)
	scroll.BackgroundColor3 = ui.field
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
	scroll.Parent = popup
	local text = Instance.new("TextBox")
	text.Name = "Config"
	text.Font = Enum.Font.Code
	text.TextSize = 13
	text.TextColor3 = ui.ink
	text.BackgroundTransparency = 1
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.MultiLine = true
	text.ClearTextOnFocus = false
	text.AutomaticSize = Enum.AutomaticSize.XY
	text.Size = UDim2.fromOffset(326, 230)
	text.Parent = scroll
	ui.button(popup, "Back", "Назад к расчёту", 0, 277, 332, function()
		popup.Visible = false
	end)
	local selected: any
	local button = ui.button(frame, "ExportConfig", "", 0, 272, 332, function()
		if not selected then
			return
		end
		title.Text = `{selected.Id}.luau · копировать ⌘C / Ctrl+C`
		text.Text = export(selected)
		popup.Visible = true
		text:CaptureFocus()
		text.CursorPosition = #text.Text + 1
		text.SelectionStart = 1
		scroll.CanvasPosition = Vector2.zero
	end)
	return function(visible: boolean, base: any, limits: any, draft: any)
		popup.Visible = false
		frame.Visible = visible
		if not visible then
			return
		end
		local profile, reason = rules.apply(base, limits, draft)
		selected = profile
		button.Interactable = profile ~= nil
		button.Text = if not profile
			then "Исправьте черновик"
			elseif next(draft) then "Экспорт черновика"
			else "Экспорт применённого конфига"
		current(base)
		preview(profile)
		hint.Text = reason or "TTK от 1-го попадания · без пауз и регена"
	end
end
