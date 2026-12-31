--!strict
-- Границы для стенда. Сетевой запрос содержит только плоский набор чисел.
local Rules = {}
type Range = { min: number, max: number, integer: boolean }
export type Patch = { [string]: number }
local function range(low: number, high: number, integer: boolean?): Range
	return table.freeze({ min = low, max = high, integer = integer == true })
end

local timeMs = range(1, 10000, true)
local damage = range(1, 1000, true)
local fraction = range(0, 1)
local fields: { [string]: Range } = {
	InfiniteAmmo = range(0, 1, true),
	RPM = range(1, 3000),
	MagazineSize = range(1, 500, true),
	StartingReserve = range(0, 5000, true),
	EquipMs = timeMs,
	["ReloadMs.MagOut"] = timeMs,
	["ReloadMs.MagIn"] = timeMs,
	["ReloadMs.EmptyMagOut"] = timeMs,
	["ReloadMs.EmptyMagIn"] = timeMs,
	["ReloadMs.Bolt"] = timeMs,
	AimSpeed = range(0.01, 1),
	["Aim.EnterMs"] = timeMs,
	["Aim.ExitMs"] = timeMs,
	["Aim.SlideMs"] = timeMs,
	["Aim.Zoom"] = range(1, 10),
	["SprintToFireMs.Sprint"] = range(0, 5000, true),
	["SprintToFireMs.TacSprint"] = range(0, 5000, true),
	TransitionMeters = range(0.01, 100),
	["Ballistics.MaxMeters"] = range(1, 2000),
	["Accuracy.BloomPerShot"] = fraction,
	["Accuracy.Jitter"] = fraction,
	["Accuracy.ResetDelay"] = range(0.01, 1),
	["Accuracy.BloomRecovery"] = range(0.01, 5),
	["Accuracy.RecoveryTime"] = range(0.01, 5),
	["Accuracy.VisualKick"] = range(0, 30),
	["Accuracy.VisualBack"] = range(0, 1),
	["Accuracy.VisualDecay"] = range(0.01, 100),
}

function Rules.studioDefaults(base: any): any
	local copy = table.clone(base)
	copy.InfiniteAmmo = 0
	return table.freeze(copy)
end

function Rules.schema(base: any): { [string]: Range }
	local limits = table.clone(fields)
	for zone in base.Damage do
		limits["Damage." .. zone] = damage
	end
	for i in base.Falloff do
		limits[`Falloff.{i}.FromMeters`] = range(0, 2000)
		limits[`Falloff.{i}.Damage`] = damage
	end
	for stance in base.Accuracy.Stances do
		for _, key in { "Min", "Max", "Vertical", "Horizontal" } do
			limits[`Accuracy.Stances.{stance}.{key}`] = range(0, if key == "Min" or key == "Max" then 45 else 5)
		end
	end
	for i in base.Accuracy.Pattern do
		limits[`Accuracy.Pattern.{i}.Last`] = range(1, 500, true)
		limits[`Accuracy.Pattern.{i}.Up`] = range(0, 15)
		limits[`Accuracy.Pattern.{i}.Right`] = range(-15, 15)
	end
	for i, row in base.Accuracy.Return do
		if row.Last < math.huge then
			limits[`Accuracy.Return.{i}.Last`] = range(1, 500, true)
		end
		limits[`Accuracy.Return.{i}.Fraction`] = fraction
	end
	return table.freeze(limits)
end

-- Копируем только изменённые ветви. Исходные конфиги и результат неизменяемы.
local function replace(node: any, path: { string }, index: number, value: number): any
	local copy = table.clone(node)
	local key = tonumber(path[index]) or path[index]
	copy[key] = if index == #path then value else replace(node[key], path, index + 1, value)
	return table.freeze(copy)
end

function Rules.apply(base: any, limits: { [string]: Range }, patch: any): (any, string?)
	if type(patch) ~= "table" then
		return nil, "Ожидается таблица настроек"
	end
	local result = base
	for key, n in patch do
		local limit = limits[key]
		if
			not limit
			or type(n) ~= "number"
			or not (n >= limit.min and n <= limit.max)
			or (limit.integer and n % 1 ~= 0)
		then
			return nil, "Неизвестное поле или недопустимое значение"
		end
		result = replace(result, string.split(key, "."), 1, n)
	end
	local nextStart = 0
	for _, band in result.Falloff do
		if band.FromMeters < nextStart then
			return nil, "Дистанции падения урона пересекаются"
		end
		nextStart = band.FromMeters + result.TransitionMeters
	end
	if nextStart > result.Ballistics.MaxMeters then
		return nil, "Последняя дистанция превышает дальность"
	end
	for _, stance in result.Accuracy.Stances do
		if stance.Min > stance.Max then
			return nil, "Минимальный разброс больше максимального"
		end
	end
	for _, phases in { result.Accuracy.Pattern, result.Accuracy.Return } do
		local last = 0
		for _, phase in phases do
			if phase.Last <= last then
				return nil, "Нарушен порядок фаз отдачи"
			end
			last = phase.Last
		end
	end
	return result, nil
end
return table.freeze(Rules)
