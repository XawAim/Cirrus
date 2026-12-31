--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local stances = require(script.Parent:WaitForChild("AccuracyEditor")).stances
local weapons = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Weapons")
local accuracy = require(weapons:WaitForChild("Accuracy"))
local rules = require(weapons:WaitForChild("TuningRules"))
local tuning = require(weapons:WaitForChild("StudioTuning"))
local chart = {}

-- Угол на момент выстрела: толчок этой пули смещает только следующую.
function chart.points(cfg: any, stance: string, count: number): { Vector2 }
	local points = table.create(count)
	local offset = Vector2.zero
	for i = 1, count do
		points[i] = offset
		local x, y = accuracy.kick(cfg, stance, i, 0, 0)
		offset += Vector2.new(x, y)
	end
	return points
end

local center = Vector2.new(166, 96)
local cell = 22
local function gridStep(a: { Vector2 }, b: { Vector2 }): number
	local needed = 0.001
	for _, path in { a, b } do
		for _, v in path do
			needed = math.max(needed, math.abs(v.X) / 7, math.abs(v.Y) / 4)
		end
	end
	local base = 10 ^ math.floor(math.log10(needed))
	for _, n in { 1, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10 } do
		if n * base >= needed then
			return n * base
		end
	end
	return needed
end

local function series(plot: Frame, name: string, color: Color3)
	local layer = ui.box(plot, name, 0, 0, 332, 192, color)
	layer.BackgroundTransparency = 1
	local dots: { Frame } = {}
	local links: { Frame } = {}
	return function(points: { Vector2 }, scale: number)
		local previous = center
		for i, point in points do
			local pos = center + Vector2.new(point.X, -point.Y) * scale
			if not dots[i] then
				local dot = ui.box(layer, `Shot{i}`, 0, 0, 4, 4, color)
				dot.AnchorPoint = Vector2.new(0.5, 0.5)
				dot.ZIndex = 2
				Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
				dots[i] = dot
				local link = ui.box(layer, `Line{i}`, 0, 0, 0, 1, color)
				link.AnchorPoint = Vector2.new(0.5, 0.5)
				link.BackgroundTransparency = 0.3
				links[i] = link
			end
			local dot, link = dots[i], links[i]
			local size = if i == 1 or i == #points then 7 else 4
			dot.Size = UDim2.fromOffset(size, size)
			dot.Position = UDim2.fromOffset(pos.X, pos.Y)
			dot.Visible = true
			local delta = pos - previous
			link.Visible = delta.Magnitude > 0.5
			if link.Visible then
				local mid = (previous + pos) / 2
				link.Position = UDim2.fromOffset(mid.X, mid.Y)
				link.Size = UDim2.fromOffset(delta.Magnitude, 1)
				link.Rotation = math.deg(math.atan2(delta.Y, delta.X))
			end
			previous = pos
		end
		for i = #points + 1, #dots do
			dots[i].Visible = false
			links[i].Visible = false
		end
	end
end

function chart.new(frame: Frame, close: () -> ())
	local panel = ui.box(frame, "RecoilChart", 0, 92, 364, 312, ui.panel)
	panel.Visible = false
	ui.button(panel, "Back", "К этапам", 16, 0, 88, close)
	local stance = ui.label(panel, "", 150, 4, 158, 13, ui.ink)
	stance.TextXAlignment = Enum.TextXAlignment.Center
	local plot = ui.box(panel, "Plot", 16, 36, 332, 192, Color3.fromRGB(11, 16, 21))
	for i = -7, 7 do
		local color = if i == 0 then Color3.fromRGB(83, 101, 112) else ui.field
		ui.box(plot, "Vertical", center.X + i * cell, 0, 1, 192, color)
		if math.abs(i) <= 4 then
			ui.box(plot, "Horizontal", 0, center.Y + i * cell, 332, 1, color)
		end
	end
	local applied = series(plot, "Applied", ui.muted)
	local preview = series(plot, "Draft", ui.accent)
	ui.label(panel, "Применено", 16, 230, 94, 12, ui.muted)
	local legend = ui.label(panel, "Черновик", 110, 230, 98, 12, ui.accent)
	local units = ui.label(panel, "", 208, 230, 140, 12, ui.ink)
	units.TextXAlignment = Enum.TextXAlignment.Right
	local warning = ui.label(plot, "", 8, 2, 316, 12, Color3.fromRGB(255, 185, 120))
	local selected = 1
	local slot = 1
	local lengths: { [number]: number } = {}
	local draft: { [string]: number } = {}
	local function draw()
		local base = tuning.loadout[slot]
		local profile, reason = rules.apply(base, tuning.limits[slot], draft)
		local key = stances[selected][1]
		stance.Text = stances[selected][2]
		local count = lengths[slot]
		local a = chart.points(base.Accuracy, key, count)
		local b = if profile and next(draft) then chart.points(profile.Accuracy, key, count) else {}
		local step = gridStep(a, b)
		applied(a, cell / step)
		preview(b, cell / step)
		legend.Visible = #b > 0
		warning.Text = reason or ""
		units.Text = string.format("Клетка: %.4g°", step)
	end
	-- ADS меняет разброс, но не является отдельным положением для отдачи.
	local function cycle(delta: number)
		selected = (selected - 1 + delta) % (#stances - 1) + 1
		draw()
	end
	ui.button(panel, "Previous", "<", 112, 0, 36, function()
		cycle(-1)
	end)
	ui.button(panel, "Next", ">", 312, 0, 36, function()
		cycle(1)
	end)
	local spec =
		{ key = "Count", title = "Выстрелы · без разброса", min = 1, max = 500, decimals = 0 }
	local show: (any, number) -> ()
	show = ui.slider(panel, 1, function(_, value)
		lengths[slot] = value
		show(spec, value)
		draw()
	end, 256, 46)
	return function(open: boolean, target: number, patch: { [string]: number })
		panel.Visible = open
		if not open then
			return
		end
		slot, draft = target, patch
		lengths[slot] = lengths[slot] or tuning.loadout[slot].MagazineSize
		show(spec, lengths[slot])
		draw()
	end
end

return chart
