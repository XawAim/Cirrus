--!strict
-- Применяем только к копии, которую WeaponModel ещё не показал игроку.
local materials: { [string]: string } = {
	M4A1_Mike4_Frame_Mesh = "Receiver",
	M4A1_Mike4_Frame_Mesh2 = "Handguard",
	M4A1_Mike4_Frame_Mesh3 = "Sights",
	M4A1_Mike4_Frame_Mesh4 = "Port",
	M4A1_Mike4_Barrel_Mesh = "Handguard",
	M4A1_Mike4_Barrel_Mesh2 = "Rail",
	M4A1_Mike4_Barrel_Mesh3 = "Sights",
	M4A1_Mike4_Magazine_Mesh = "Magazine",
	M4A1_Mike4_Magazine_Mesh2 = "Window",
	M4A1_Mike4_Stock_Mesh = "Stock",
}

return function(model: Model, folder: Instance?)
	local parts: { [MeshPart]: string } = {}
	local templates: { [string]: SurfaceAppearance } = {}
	local complete = true
	for name, label in materials do
		local part = model:FindFirstChild(name, true)
		if not part or not part:IsA("MeshPart") then
			return
		end
		parts[part] = label
		local surface = folder and folder:FindFirstChild(label)
		-- Карты проверяем при сборке. Клиенту доступны готовые шаблоны.
		if surface and surface:IsA("SurfaceAppearance") then
			templates[label] = surface
		else
			complete = false
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("MeshPart") and part.Name:lower():find("charginghandle", 1, true) then
			parts[part] = "Receiver"
		end
	end
	local preview = not complete and game:GetService("RunService"):IsStudio()
	if not complete and not preview then
		return
	end
	for part, label in parts do
		local original = part:FindFirstChildWhichIsA("SurfaceAppearance")
		if complete then
			if original then
				original:Destroy()
			end
			templates[label]:Clone().Parent = part
		elseif original then
			-- В Studio сохраняем заводские карты цвета и рельефа до загрузки FullGold.
			original.Color = Color3.fromRGB(255, 194, 80)
		else
			part.Material = Enum.Material.Metal
			part.Color = Color3.fromRGB(218, 171, 74)
		end
	end
	model:SetAttribute("Camo", if complete then "FullGold" else "GoldPreview")
end
