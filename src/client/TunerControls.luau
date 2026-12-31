--!strict
local ui = {}
ui.accent = Color3.fromRGB(163, 228, 155)
ui.panel = Color3.fromRGB(18, 24, 29)
ui.field = Color3.fromRGB(37, 46, 53)
ui.ink = Color3.fromRGB(238, 243, 246)
ui.muted = Color3.fromRGB(161, 179, 186)

function ui.box(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

function ui.label(parent: Instance, text: string, x: number, y: number, w: number, size: number, color: Color3)
	local l = Instance.new("TextLabel")
	l.Name = "Label"
	l.BackgroundTransparency = 1
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, 22)
	l.Font = Enum.Font.GothamMedium
	l.TextSize = size
	l.TextColor3 = color
	l.Text = text
	l.Parent = parent
	return l
end

function ui.button(parent: Instance, name: string, text: string, x: number, y: number, w: number, callback: () -> ())
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.TextSize = 13
	b.Font = Enum.Font.GothamMedium
	b.BackgroundColor3 = ui.field
	b.TextColor3 = ui.ink
	b.BorderSizePixel = 0
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, 30)
	b.Parent = parent
	b.Activated:Connect(callback)
	return b
end

function ui.select(b: TextButton, active: boolean)
	b.BackgroundColor3 = if active then ui.accent else ui.field
	b.TextColor3 = if active then ui.panel else ui.ink
end

export type Spec = { key: string, title: string, min: number, max: number, decimals: number }
function ui.slider(parent: Instance, index: number, write: (string, number) -> (), startY: number?, spacing: number?)
	local stepY = spacing or 49
	local row =
		ui.box(parent, `Row{index}`, 16, (startY or 130) + (index - 1) * stepY, 332, math.min(46, stepY), ui.panel)
	local title = ui.label(row, "", 0, 0, 238, 13, ui.ink)
	local field = Instance.new("TextBox")
	field.Name = "Number"
	field.Position = UDim2.fromOffset(254, 4)
	field.Size = UDim2.fromOffset(78, 31)
	field.Font = Enum.Font.Code
	field.TextSize = 15
	field.TextColor3 = ui.ink
	field.BackgroundColor3 = ui.field
	field.BorderSizePixel = 0
	field.ClearTextOnFocus = false
	field.Parent = row
	local bar = ui.box(row, "Slider", 0, 21, 238, math.min(23, stepY - 21), ui.panel)
	bar.Active = true
	local rail = ui.box(bar, "Track", 0, math.floor((bar.Size.Y.Offset - 3) / 2), 238, 3, ui.field)
	local fill = ui.box(rail, "Fill", 0, 0, 0, 3, ui.accent)
	local knob = ui.box(rail, "Handle", 0, -4, 9, 11, ui.accent)
	knob.AnchorPoint = Vector2.new(0.5, 0)
	local drag = Instance.new("UIDragDetector")
	drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent = bar
	local spec: Spec? = nil
	local value = 0
	local function show(s: Spec?, v: number)
		spec = s
		row.Visible = s ~= nil
		if not s then
			return
		end
		value = v
		title.Text = s.title
		local ratio = math.clamp((v - s.min) / (s.max - s.min), 0, 1)
		fill.Size = UDim2.fromScale(ratio, 1)
		knob.Position = UDim2.new(ratio, 0, 0, -4)
		if not field:IsFocused() then
			field.Text = string.format("%." .. s.decimals .. "f", v)
		end
	end
	local function apply(s: Spec, v: number)
		local step = 10 ^ s.decimals
		write(s.key, math.round(math.clamp(v, s.min, s.max) * step) / step)
	end
	local function slide(pos: Vector2)
		local s = spec
		if s then
			apply(s, s.min + (s.max - s.min) * (pos.X - rail.AbsolutePosition.X) / rail.AbsoluteSize.X)
		end
	end
	drag.DragStart:Connect(slide)
	drag.DragContinue:Connect(slide)
	field.FocusLost:Connect(function()
		local s = spec
		local v = tonumber((field.Text:gsub(",", ".")))
		if
			s
			and v
			and v == v
			and math.abs(v) < math.huge
			and v ~= tonumber(string.format("%." .. s.decimals .. "f", value))
		then
			apply(s, v)
		else
			show(s, value)
		end
	end)
	return show
end
return ui
