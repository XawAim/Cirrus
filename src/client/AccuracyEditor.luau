--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local AccuracyEditor = {}
local stances = {
	{ "Stand", "Стоя" },
	{ "Walk", "В движении" },
	{ "Crouch", "Присед" },
	{ "Prone", "Лёжа" },
	{ "Slide", "Слайд" },
	{ "Jump", "В воздухе" },
	{ "Dive", "Нырок" },
	{ "ADS", "Прицел (ADS)" },
}
AccuracyEditor.stances = stances

-- Доли хранятся в конфиге от 0 до 1. Черновик всегда в единицах конфига.
function AccuracyEditor.scale(key: string): number
	return if key == "Accuracy.Jitter" or key == "Accuracy.BloomPerShot" or key:match("%.Fraction$") then 100 else 1
end

function AccuracyEditor.new(frame: Frame, refresh: () -> ())
	local picker = ui.box(frame, "Picker", 16, 92, 332, 30, ui.panel)
	local title = ui.label(picker, "", 48, 4, 236, 13, ui.ink)
	title.TextXAlignment = Enum.TextXAlignment.Center
	local hint = ui.label(frame, "", 16, 370, 332, 12, ui.muted)
	local indices: { [number]: number } = {}
	local current, count = 1, 1
	local function step(delta: number)
		indices[current] = ((indices[current] or 1) - 1 + delta) % count + 1
		refresh()
	end
	ui.button(picker, "Previous", "<", 0, 0, 44, function()
		step(-1)
	end)
	ui.button(picker, "Next", ">", 288, 0, 44, function()
		step(1)
	end)

	return function(page: number, cfg: any, get: (string) -> number): { { string } }?
		picker.Visible = page >= 7
		hint.Visible = page >= 6
		if page < 6 then
			return nil
		end
		if page == 6 then
			hint.Text = "Сила по осям — в «Паттерне» и «Разбросе»."
			return {
				{ "Accuracy.Jitter", "Случайное отклонение · %" },
				{ "Accuracy.ResetDelay", "Пауза до восстановления · с" },
				{ "Accuracy.RecoveryTime", "Возврат камеры · с" },
				{ "Accuracy.VisualKick", "Подброс оружия · °" },
				{ "Accuracy.VisualBack", "Откат оружия · студы" },
				{ "Accuracy.VisualDecay", "Затухание подброса · 1/с" },
			}
		end
		current = page
		count = if page == 7 then #cfg.Pattern elseif page == 8 then #stances else #cfg.Return
		local i = math.min(indices[page] or 1, count)
		indices[page] = i
		-- Первая строка отведена под выбор этапа или положения персонажа.
		local fields: { { string } } = {}
		if page == 8 then
			local stance = stances[i]
			title.Text = `{stance[2]}   ·   {i}/{count}`
			local path = `Accuracy.Stances.{stance[1]}.`
			fields[2] = { path .. "Min", "Мин. разброс · °" }
			fields[3] = { path .. "Max", "Макс. разброс · °" }
			if stance[1] ~= "ADS" then
				fields[4] = { path .. "Vertical", "Отдача по вертикали · ×" }
				fields[5] = { path .. "Horizontal", "Отдача по горизонтали · ×" }
			end
			fields[6] = { "Accuracy.BloomPerShot", "Рост разброса за выстрел · %" }
			fields[7] = { "Accuracy.BloomRecovery", "Сужение разброса · с" }
			hint.Text = "Рост и сужение — общие для всех положений."
			return fields
		end
		local path = if page == 7 then "Accuracy.Pattern" else "Accuracy.Return"
		local first = if i == 1 then 1 else get(`{path}.{i - 1}.Last`) + 1
		local prefix = `{path}.{i}.`
		local last = get(prefix .. "Last")
		local span = if last == math.huge
			then `{first}+`
			elseif first == last then tostring(first)
			else `{first}–{last}`
		title.Text = `Этап {i}/{count}   ·   выстрелы {span}`
		if last ~= math.huge then
			fields[2] = { prefix .. "Last", "Последний выстрел этапа" }
		end
		if page == 7 then
			fields[3] = { prefix .. "Up", "Вверх за выстрел · °" }
			fields[4] = { prefix .. "Right", "Вправо за выстрел · °" }
			hint.Text = if i == count
				then "Дальше повторяется последний этап."
				else "Отрицательное значение — увод влево."
		else
			fields[3] = { prefix .. "Fraction", "Возврат камеры · %" }
			hint.Text = "Доля возврата зависит от длины очереди."
		end
		return fields
	end
end

return AccuracyEditor
