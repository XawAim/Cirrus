--!strict
local ui = require(script.Parent:WaitForChild("TunerControls"))
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")

-- Только графика: эти объекты не участвуют в физике и проверке попаданий.
local function tracer()
	local line = Instance.new("LineHandleAdornment")
	line.Color3 = Color3.fromRGB(255, 148, 32)
	line.Thickness = 2
	line.Transparency = 0.32
	line.Adornee = workspace.Terrain
	return line
end

local function impact()
	local dot = Instance.new("SphereHandleAdornment")
	dot.Color3 = Color3.fromRGB(255, 38, 48)
	dot.Radius = 0.095
	dot.Adornee = workspace.Terrain
	return dot
end

return function(parent: Frame)
	assert(game:GetService("RunService"):IsStudio())
	local panel = ui.box(parent, "ShotVisuals", 0, 56, 364, 398, ui.panel)
	local folder = Instance.new("Folder")
	folder.Name = "StudioShotVisuals"
	folder.Parent = workspace
	local seconds = 5
	local lines, dots = false, false
	local pool: { { line: LineHandleAdornment?, dot: SphereHandleAdornment?, version: number } } = {}
	local cursor = 0
	local function clear(clearLines: boolean, clearDots: boolean)
		for _, item in pool do
			if clearLines and item.line then
				item.line.Visible = false
			end
			if clearDots and item.dot then
				item.dot.Visible = false
			end
		end
	end

	local function draw(origin: Vector3, endpoint: Vector3, hit: boolean)
		if not lines and not (dots and hit) then
			return
		end
		-- 30 секунд при предельных 3000 выстрелах в минуту.
		cursor = cursor % 1500 + 1
		local item = pool[cursor]
		if not item then
			item = { version = 0, line = nil, dot = nil }
			pool[cursor] = item
		end
		item.version += 1
		local version = item.version
		local length = (endpoint - origin).Magnitude
		if lines and length > 0.001 then
			local line = item.line or tracer()
			line.CFrame = workspace.Terrain.CFrame:ToObjectSpace(CFrame.lookAt(origin, endpoint))
			line.Length = length
			line.Visible = true
			line.Parent = folder
			item.line = line
		elseif item.line then
			item.line.Visible = false
		end
		if dots and hit then
			local dot = item.dot or impact()
			dot.CFrame = workspace.Terrain.CFrame:ToObjectSpace(CFrame.new(endpoint))
			dot.Visible = true
			dot.Parent = folder
			item.dot = dot
		elseif item.dot then
			item.dot.Visible = false
		end
		task.delay(seconds, function()
			if item.version == version then
				if item.line then
					item.line.Visible = false
				end
				if item.dot then
					item.dot.Visible = false
				end
			end
		end)
	end
	local event = shared:WaitForChild("StudioShot") :: RemoteEvent
	event.OnClientEvent:Connect(draw)

	local function toggle(name: string, title: string, y: number, change: (boolean) -> ())
		local active = false
		local button: TextButton
		button = ui.button(panel, name, title .. "   ·   ВЫКЛ", 16, y, 332, function()
			active = not active
			change(active)
			ui.select(button, active)
			button.Text = title .. (if active then "   ·   ВКЛ" else "   ·   ВЫКЛ")
		end)
	end
	toggle("Tracers", "Трассеры", 16, function(on)
		lines = on
		if not on then
			clear(true, false)
		end
	end)
	toggle("Impacts", "Импакты", 58, function(on)
		dots = on
		if not on then
			clear(false, true)
		end
	end)
	local duration =
		{ key = "Duration", title = "Время отображения · с", min = 1, max = 30, decimals = 0 }
	local show: (any, number) -> ()
	show = ui.slider(panel, 1, function(_, value)
		seconds = value
		show(duration, seconds)
	end, 108, 46)
	show(duration, seconds)
	ui.label(
		panel,
		"Оранжевая линия — путь пули от камеры.",
		16,
		177,
		332,
		13,
		ui.muted
	)
	ui.label(panel, "Красная точка — место попадания.", 16, 201, 332, 13, ui.muted)
	ui.button(panel, "Clear", "Очистить следы", 16, 250, 332, function()
		clear(true, true)
	end)
	return panel
end
