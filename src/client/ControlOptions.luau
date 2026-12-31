--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local settings = require(script.Parent:WaitForChild("ViewSettings"))

return function(panel: Frame)
	local group = ui.box(panel, "Options", 16, 60, 332, 260, ui.panel)
	local buttons: { [string]: { TextButton } } = {}
	local function choices(key: string, title: string, y: number, labels: { string })
		ui.label(group, title, 0, y, 332, 13, ui.muted)
		buttons[key] = {}
		local width = 336 / #labels
		for i, label in labels do
			buttons[key][i] = ui.button(group, key .. i, label, (i - 1) * width, y + 16, width - 4, function()
				if key == "Independent" then
					settings.independent = i == 2
				else
					settings.controls[key] = i - 1
					settings.controlsChanged:Fire()
				end
				settings.changed:Fire()
			end)
			buttons[key][i].Size = UDim2.fromOffset(width - 4, 24)
		end
	end
	choices("RunMode", "Спринт", 0, { "Нажатие", "Держать", "Авто", "Авто такт." })
	choices("HoldCrouch", "Присед", 44, { "Переключение", "Удержание" })
	choices("LowExit", "После слайда", 88, { "Встать", "Присесть" })
	choices("ToggleAim", "Прицеливание (ADS)", 132, { "Удержание", "Переключение" })
	choices(
		"Independent",
		"Угол обзора в прицеле",
		176,
		{ "Зависит от FOV", "Независимый" }
	)
	choices("ManualReloadOnly", "Автоперезарядка", 220, { "Вкл", "Выкл" })
	return function(visible: boolean)
		group.Visible = visible
		if not visible then
			return
		end
		for key, row in buttons do
			local index = if key == "Independent"
				then (if settings.independent then 1 else 0)
				else settings.controls[key]
			for i, button in row do
				ui.select(button, index == i - 1)
			end
		end
	end
end
