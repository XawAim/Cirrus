--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local accuracy = require(script.Parent:WaitForChild("AccuracyEditor"))
local chart = require(script.Parent:WaitForChild("RecoilChart"))
local weapons = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Weapons")
local tuning = require(weapons:WaitForChild("StudioTuning"))
local loadout = require(weapons:WaitForChild("Loadout"))

local pages = {
	[1] = {
		{ "RPM", "Темп · выстрелов/мин" },
		{ "MagazineSize", "Магазин · патронов" },
		{ "StartingReserve", "Начальный запас · патронов" },
		{ "EquipMs", "Доставание · мс" },
		{ "SprintToFireMs.Sprint", "Спринт → выстрел · мс" },
		{ "SprintToFireMs.TacSprint", "Так. спринт → выстрел · мс" },
	},
	[2] = {
		{ "Damage.Head", "Голова" },
		{ "Damage.UpperTorso", "Верх торса" },
		{ "Damage.LowerTorso", "Низ торса" },
		{ "Damage.Arms", "Руки" },
		{ "Damage.Legs", "Ноги" },
		{ "TransitionMeters", "Длина перехода урона · м" },
	},
	[3] = {
		{ "Falloff.1.FromMeters", "1 · Начало падения, м" },
		{ "Falloff.1.Damage", "1 · Урон в верх торса" },
		{ "Falloff.2.FromMeters", "2 · Начало падения, м" },
		{ "Falloff.2.Damage", "2 · Урон в верх торса" },
		{ "Falloff.3.FromMeters", "3 · Начало падения, м" },
		{ "Falloff.3.Damage", "3 · Урон в верх торса" },
		{ "Ballistics.MaxMeters", "Предельная дальность · м" },
	},
	[4] = {
		{ "Aim.EnterMs", "Вход в прицел · мс" },
		{ "Aim.ExitMs", "Выход из прицела · мс" },
		{ "Aim.SlideMs", "Прицел в слайде · мс" },
		{ "Aim.Zoom", "Увеличение · ×" },
		{ "AimSpeed", "Скорость движения в ADS · ×" },
	},
	[11] = {
		{ "ReloadMs.MagOut", "Обычная · извлечение, мс" },
		{ "ReloadMs.MagIn", "Обычная · вставка, мс" },
		{ "ReloadMs.EmptyMagOut", "Пустая · извлечение, мс" },
		{ "ReloadMs.EmptyMagIn", "Пустая · вставка, мс" },
		{ "ReloadMs.Bolt", "Пустая · затвор, мс" },
	},
}

local function read(slot: number, key: string): number
	local value: any = loadout[slot]
	for _, part in string.split(key, ".") do
		value = value[tonumber(part) or part]
	end
	return value
end

return function(panel: Frame)
	local frame = ui.box(panel, "WeaponEditor", 0, 37, 364, 455, ui.panel)
	frame.ZIndex = 3
	frame.Visible = false
	local status = ui.label(frame, "", 16, 0, 332, 12, ui.muted)
	local tabs: { TextButton } = {}
	local rows = {}
	local slot, page = 1, 1
	local drafts: { { [string]: number } } = { {}, {} }
	local errors: { [number]: string } = {}
	local busy = false
	local confirm = false
	local apply: TextButton
	local undo: TextButton
	local reset: TextButton
	local infinite: TextButton
	local reloadButton: TextButton
	local normalTotal = ui.label(frame, "", 16, 295, 332, 14, ui.accent)
	local emptyTotal = ui.label(frame, "", 16, 321, 332, 14, ui.accent)
	local visuals = require(script.Parent:WaitForChild("ShotVisuals"))(frame)
	local accuracyFields: (number, any, (string) -> number) -> { { string } }?
	local graphOpen = false
	local drawStats: (boolean, any, any, any) -> ()
	local graphButton: TextButton
	local drawGraph: (boolean, number, { [string]: number }) -> ()

	local function refresh()
		if not frame.Visible then
			return
		end
		local draft = drafts[slot]
		local dirty = next(draft) ~= nil
		local function value(key: string): number
			return draft[key] or read(slot, key)
		end
		local reloadPage = page == 11
		reloadButton.Visible = page == 1 or reloadPage
		normalTotal.Visible, emptyTotal.Visible = reloadPage, reloadPage
		if reloadButton.Visible then
			local normal = value("ReloadMs.MagOut") + value("ReloadMs.MagIn")
			local empty = value("ReloadMs.EmptyMagOut") + value("ReloadMs.EmptyMagIn") + value("ReloadMs.Bolt")
			normalTotal.Text = `Обычная перезарядка: {normal} мс`
			emptyTotal.Text = `Пустой магазин: {empty} мс`
			reloadButton.Text = if reloadPage
				then "‹  К стрельбе"
				else `Перезарядка  ·  {normal} / {empty} мс  ›`
			reloadButton.Position = UDim2.fromOffset(16, if reloadPage then 368 else 330)
		end
		visuals.Visible = page == 5
		reset.Visible = not visuals.Visible
		undo.Visible = not visuals.Visible
		apply.Visible = not visuals.Visible
		local enabled = (draft.InfiniteAmmo or loadout[slot].InfiniteAmmo) == 1
		infinite.Visible = page == 1
		infinite.Interactable = not busy
		infinite.Text = (if draft.InfiniteAmmo ~= nil then "• " else "")
			.. "Бесконечные патроны   ·   "
			.. (if enabled then "ВКЛ" else "ВЫКЛ")
		ui.select(infinite, enabled)
		for i, b in tabs do
			ui.select(b, page == i or (reloadPage and i == 1))
		end
		graphButton.Visible = page == 7 and not graphOpen
		drawGraph(graphOpen, slot, draft)
		drawStats(page == 10, loadout[slot], tuning.limits[slot], draft)
		local fields = accuracyFields(if graphOpen or page >= 10 then 0 else page, loadout[slot].Accuracy, value)
			or pages[page]
		for i, show in rows do
			local field = fields and fields[i]
			if field then
				local key = field[1]
				local limit = tuning.limits[slot][key]
				local scale = accuracy.scale(key)
				local title = if draft[key] ~= nil then "• " .. field[2] else field[2]
				show({
					key = key,
					title = title,
					min = limit.min * scale,
					max = limit.max * scale,
					decimals = if limit.integer or key == "RPM" then 0 elseif page >= 6 and scale == 1 then 3 else 2,
				}, (draft[key] or read(slot, key)) * scale)
			else
				show(nil, 0)
			end
		end
		status.TextColor3 = if errors[slot] or confirm then Color3.fromRGB(255, 185, 120) else ui.muted
		status.Text = if visuals.Visible
			then "Только у тебя · сразу для обоих стволов"
			elseif busy then "Ожидание сервера…"
			elseif confirm then `Сбросить все характеристики {loadout[slot].Id}?`
			elseif errors[slot] then errors[slot]
			elseif dirty then "• Черновик · применится для всех в Play"
			else "Для всех игроков · только на время Play"
		reset.Text = if confirm then "Да, сбросить" else "Сброс ствола"
		apply.Interactable = dirty and not busy
		undo.Interactable = (dirty or confirm) and not busy
		reset.Interactable = not busy
		ui.select(apply, apply.Interactable)
		undo.TextColor3 = if undo.Interactable then ui.ink else ui.muted
	end

	accuracyFields = accuracy.new(frame, refresh)
	reloadButton = ui.button(frame, "ReloadStages", "", 16, 330, 332, function()
		page = if page == 11 then 1 else 11
		confirm = false
		refresh()
	end)
	drawStats = require(script.Parent:WaitForChild("StatsPanel"))(frame, refresh)
	graphButton = ui.button(frame, "Chart", "График отдачи", 16, 293, 332, function()
		graphOpen = true
		confirm = false
		refresh()
	end)
	drawGraph = chart.new(frame, function()
		graphOpen = false
		refresh()
	end)
	local function write(key: string, n: number)
		if not busy then
			n /= accuracy.scale(key)
			confirm = false
			errors[slot] = nil
			drafts[slot][key] = if read(slot, key) == n then nil else n
		end
		refresh()
	end
	infinite = ui.button(frame, "InfiniteAmmo", "", 16, 368, 332, function()
		write("InfiniteAmmo", 1 - (drafts[slot].InfiniteAmmo or loadout[slot].InfiniteAmmo))
	end)
	for i = 1, 7 do
		rows[i] = ui.slider(frame, i, write, 90, 39)
	end
	local x = 16
	local widths = { 74, 50, 84, 44, 64, 57, 66, 65, 67, 61 }
	for i, title in
		{
			"Стрельба",
			"Урон",
			"Дистанции",
			"ADS",
			"Следы",
			"Отдача",
			"Паттерн",
			"Разброс",
			"Возврат",
			"Расчёт",
		}
	do
		if i == 6 then
			x = 16
		end
		tabs[i] = ui.button(frame, `Page{i}`, title, x, if i <= 5 then 23 else 57, widths[i], function()
			confirm = false
			graphOpen = false
			page = i
			refresh()
		end)
		x += widths[i] + 4
	end
	local function submit(clear: boolean)
		if busy then
			return
		end
		local target = slot
		busy, confirm = true, false
		refresh()
		local sent, ok, reason = pcall(function()
			if clear then
				return tuning.reset(target)
			end
			return tuning.apply(target, drafts[target])
		end)
		busy = false
		if sent and ok then
			table.clear(drafts[target])
			errors[target] = nil
		else
			errors[target] = if sent
				then reason
				else "Ошибка соединения · попробуйте ещё раз"
		end
		refresh()
	end
	reset = ui.button(frame, "Reset", "", 16, 408, 106, function()
		if confirm then
			submit(true)
		else
			confirm = true
			refresh()
		end
	end)
	undo = ui.button(frame, "Undo", "Отменить", 128, 408, 98, function()
		if not confirm then
			table.clear(drafts[slot])
		end
		confirm = false
		errors[slot] = nil
		refresh()
	end)
	apply = ui.button(frame, "Apply", "Применить", 232, 408, 116, function()
		submit(false)
	end)
	tuning.changed:Connect(refresh)
	return function(visible: boolean, selected: number)
		if not visible or selected ~= slot then
			confirm = false
		end
		frame.Visible = visible
		slot = selected
		refresh()
	end
end
