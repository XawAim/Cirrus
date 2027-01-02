--!strict
-- Локальные координаты от центра спавна. Свободный проход вдоль X между z=-6 и z=8.
return function(range: Model, origin: Vector3, target: (string, Vector3) -> Model)
	local v = Vector3.new
	local rgb = Color3.fromRGB
	local ink, steel, sand = rgb(30, 39, 46), rgb(78, 95, 103), rgb(166, 151, 122)
	local gold, teal, red, white = rgb(255, 171, 46), rgb(47, 218, 186), rgb(246, 94, 59), rgb(237, 242, 227)
	local front, back = Enum.NormalId.Front, Enum.NormalId.Back
	local function box(
		name: string,
		x: number,
		y: number,
		z: number,
		w: number,
		h: number,
		d: number,
		color: Color3,
		trim: boolean?
	): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = v(w, h, d)
		p.Position = origin + v(x, y, z)
		p.Anchored = true
		p.CanTouch = false
		p.CanCollide = not trim
		p.CanQuery = not trim
		p.CastShadow = not trim
		p.Color = color
		p.Material = if trim
			then Enum.Material.SmoothPlastic
			elseif color == sand then Enum.Material.Concrete
			else Enum.Material.Metal
		p.Parent = range
		return p
	end
	local function sign(
		x: number,
		y: number,
		z: number,
		w: number,
		text: string,
		color: Color3,
		face: Enum.NormalId
	): Part
		local board = box("Sign", x, y, z, w, 2.4, 0.18, ink, true)
		box("Band", x, y + 1.24, z, w, 0.12, 0.2, color, true).Material = Enum.Material.Neon
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(w * 55, 132)
		gui.Parent = board
		gui.LightInfluence = 0
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(0.94, 0.82)
		t.Position = UDim2.fromScale(0.03, 0.09)
		t.BackgroundTransparency = 1
		t.TextColor3 = color
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.Text = text
		t.Parent = gui
		return board
	end
	local function station(x: number, z: number, id: string, text: string, color: Color3)
		local p = box(id, x, 1.25, z, 3, 2.5, 2, steel)
		box("Lid", x, 2.55, z, 3.2, 0.22, 2.2, color, true)
		for _, dx in { -1, 1 } do
			box("Strap", x + dx, 1.3, z, 0.2, 2.65, 2.25, ink, true)
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = text
		prompt.ObjectText = "CIRRUS"
		prompt.KeyboardKeyCode = Enum.KeyCode.F
		prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
		prompt.HoldDuration = 0.3
		prompt.MaxActivationDistance = 6
		prompt.RequiresLineOfSight = false
		prompt.Parent = p
	end
	for _, x in { -10, -65, -130, -177 } do
		station(x, -6, "Ammo", "Пополнить запас", teal)
	end
	station(-16, -6, "Reset", "Сбросить статистику", gold)
	for i = 0, 11 do
		local x = -20 - 13 * i
		local c = if i < 9 then gold else teal
		local title = if i < 9
			then "01   /   " .. require(game.ReplicatedStorage.Shared.Config.Combat).Distances[i + 1] .. " М"
			else "02   /   ТРЕК " .. (i - 8)
		box("Canopy", x, 11, -12, 13, 0.45, 12, ink)
		box("Post", x + 6.5, 5.5, -16, 0.52, 11, 0.52, steel)
		box("Safety", x + 6.5, 2, -16, 0.55, 1, 0.55, c, true)
		box("Lamp", x, 10.7, -12, 7, 0.09, 0.4, white, true).Material = Enum.Material.Neon
		sign(x, 9.4, -6, 12.96, title, c, back)
		box("Route", x, 0.026, 3, 12.65, 0.04, 0.2, c, true)
	end
	for i = 1, 18 do
		box("Hazard", -12 - i * 1.35, 0.035, -5, 0.6, 0.04, 1, gold, true).Orientation = v(0, 30, 0)
	end
	-- Пулеулавливатель с сеткой, в стороне от продольных дорожек.
	box("Pattern", -44, 6, 35, 18, 12, 1, ink)
	for i = -9, 9 do
		box("Grid", -44 + i, 6, 34.48, 0.035, 12, 0.02, if i == 0 then gold else steel, true)
	end
	for i = -6, 6 do
		box("Grid", -44, 6 + i, 34.48, 18, 0.035, 0.02, if i == 0 then gold else steel, true)
	end
	sign(-44, 13.3, 35, 18, "03    /    ОТДАЧА", gold, front)
	station(-55, 10, "Clear", "Очистить сетку", gold)
	box("FiringLine", -44, 0.03, 10, 18, 0.04, 0.35, gold, true)
	local names = { "СТЕКЛО", "ДЕРЕВО", "СТАЛЬ", "КИРПИЧ", "БЕТОН" }
	for i, mat in
		{ Enum.Material.Glass, Enum.Material.Wood, Enum.Material.Metal, Enum.Material.Brick, Enum.Material.Concrete }
	do
		local x = -55 - 9 * i
		local sample = box(mat.Name, x, 3, 24, 6, 6, 0.5, if i % 2 == 0 then sand else steel)
		sample.Material = mat
		if i == 1 then
			sample.Transparency = 0.65
		end
		target("Behind" .. mat.Name, v(x, 0, 28))
		box("Stop", x, 5, 32, 9, 10, 1, ink)
		sign(x, 8, 23.8, 8.8, names[i], teal, front)
		box("Aim", x, 3.9, 23.71, 0.24, 0.24, 0.04, red, true)
		box("FiringLine", x, 0.03, 10, 8, 0.04, 0.35, teal, true)
	end
	sign(-82, 12, 32, 22, "04   /   ПРОБИТИЕ", teal, front)
	sign(-14, 9, 16, 21, "05   /   УПОРЫ", teal, front)
	for _, x in { -32, -57, -106 } do
		box("Baffle", x, 5, 26, 1, 10, 25, sand)
	end
	-- Дом с чередующимися дверями и выходом на обратную дорожку.
	sign(-128, 11, 12, 32, "06    /    БЛИЖНИЙ БОЙ", red, front)
	for _, x in { -144, -112 } do
		box("Facade", x, 5, 38, 1, 10, 52, sand)
	end
	for i = 0, 3 do
		local z = 12 + 13 * i
		local side = if i % 2 == 0 then 1 else -1
		box("Partition", -128 - 4 * side, 5, z, 24, 10, 1, sand)
		box("Lintel", -128 + 12 * side, 9, z, 8, 2, 1, ink)
		box("Door", -128 + 8 * side, 4, z, 0.3, 8, 1.2, red, true)
		sign(-128 - 4 * side, 7, z - 0.62, 7, `C / 0{i + 1}`, white, front)
		target(`Room{i}`, v(-128 - side * 8, 0, z + 9))
		box("Crate", -128, 1.6, z + 7, 4, 3.2, 4, steel)
	end
	box("EndWall", -125, 5, 64, 26, 10, 1, sand)
	-- Старт и финиш на разных концах змейки. Возврат по внешней стороне.
	sign(-165, 9, 12, 26, "08   /   ЗАБЕГ   •   3 ЦЕЛИ", gold, front)
	station(-155, 12, "Start", "Начать заново", gold)
	station(-155, 91, "Finish", "Финиш", teal)
	for _, x in { -178, -150 } do
		box("Fence", x, 3, 53, 0.6, 6, 78, steel)
	end
	for i = 1, 3 do
		local z = 25 * i
		local side = if i == 2 then -1 else 1
		box("Screen", -164 - 5 * side, 4, z, 18, 8, 1, sand)
		box("Guide", -164 + 9 * side, 0.035, z, 7, 0.05, 1, gold, true)
		box("Vault", -164 + 9 * side, 1, z + 4, 9, 2, 1.2, ink)
		target(`Gate{i}`, v(-164 - 7 * side, 0, z + 12)):SetAttribute("Gate", i)
		box("Trap", -164 - 7 * side, 4, z + 14, 8, 8, 1, ink)
		sign(-164 - 7 * side, 7, z + 13.3, 7, `0{i}`, gold, front)
	end
	for i = 1, 3 do
		local z = 12 + i * 20
		box("Container", -188, 5, z, 12, 10, 18, if i == 2 then red else steel)
		for j = -4, 4 do
			box("Rib", -182, 5, z + j * 2, 0.3, 10, 0.35, ink, true)
		end
	end
end
