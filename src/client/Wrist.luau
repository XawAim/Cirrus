--!strict
local v = Vector3.new
local rgb = Color3.fromRGB
local patterns = { 119, 36, 93, 109, 46, 107, 123, 37, 127, 111 }
local function create(arms: Model, anchor: Attachment)
	local item = Instance.new("Model")
	item.Name = "Wrist"
	local function part(name: string, size: Vector3, at: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Name = name
		p.Size = size
		p.Position = at
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = item
		return p
	end
	local strap = part("Band", v(0.57, 0.14, 0.57), v(0, 0, 0), rgb(25, 29, 33))
	local display = Instance.new("Model")
	display.Name = "UTC"
	local function face(name: string, size: Vector3, pos: Vector3, color: Color3): Part
		local p = part(name, size, pos, color)
		p.Parent = display
		return p
	end
	local light = rgb(116, 248, 206)
	face("Case", v(0.42, 0.25, 0.065), v(0, 0, 0.3), rgb(65, 70, 75))
	face("Glass", v(0.37, 0.19, 0.012), v(0, 0, 0.337), rgb(8, 19, 24))
	for _, y in { -0.023, 0.023 } do
		face("Dot", v(0.012, 0.012, 0.01), v(0, y, 0.347), light)
	end
	local digits: { { Part } } = {}
	for i, x in { -0.132, -0.054, 0.054, 0.132 } do
		local bars = {}
		for j, xy in { v(0, 2, 0), v(-1, 1, 0), v(1, 1, 0), v(0, 0, 0), v(-1, -1, 0), v(1, -1, 0), v(0, -2, 0) } do
			local size = if xy.X == 0 then v(0.047, 0.011, 0.01) else v(0.011, 0.047, 0.01)
			bars[j] = face("LED", size, v(x, 0.0, 0.347) + xy * 0.027, light)
		end
		digits[i] = bars
	end
	item.WorldPivot = CFrame.identity
	display.WorldPivot = CFrame.identity
	local previous, minute = -1, -1
	return function(mode: number)
		if mode ~= previous then
			previous = mode
			item.Parent = if mode == 0 then nil else arms
			strap.Color = if mode == 2 then rgb(128, 81, 44) else rgb(25, 29, 33)
			display.Parent = if mode == 1 then item else nil
			if mode == 1 then
				display:PivotTo(item:GetPivot())
			end
		end
		if mode == 0 then
			return
		end
		local frame = anchor.WorldCFrame * CFrame.new(0, 0.24, 0)
		item:PivotTo(frame)
		if mode ~= 1 then
			return
		end
		local now = math.floor(workspace:GetServerTimeNow() / 60) % 1440
		if now == minute then
			return
		end
		minute = now
		local h, m = math.floor(now / 60), now % 60
		for i, d in { math.floor(h / 10), h % 10, math.floor(m / 10), m % 10 } do
			for j, p in digits[i] do
				p.Transparency = if bit32.extract(patterns[d + 1], j - 1) == 1 then 0 else 1
			end
		end
	end
end
return create
