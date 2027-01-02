--!strict
-- Храним исходные материалы на клиентской копии до следующего переключения.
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

return function(model: Model, folder: Instance?): (boolean) -> ()
	local parts: { [MeshPart]: string } = {}
	local templates: { [string]: SurfaceAppearance } = {}
	local complete = true
	local merged = model:GetAttribute("MergedReceiver") == true
	for name, label in materials do
		if merged and name:match("_Frame_Mesh[234]$") and not model:FindFirstChild(name, true) then
			continue
		end
		local part = model:FindFirstChild(name, true)
		if not part or not part:IsA("MeshPart") then
			return function() end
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
		return function() end
	end
	local swaps: { (boolean) -> () } = {}
	for part, label in parts do
		local original = part:FindFirstChildWhichIsA("SurfaceAppearance")
		local gold = if complete then templates[label]:Clone() elseif original then original:Clone() else nil
		local color, material = part.Color, part.Material
		if gold and preview then
			gold.Color = Color3.fromRGB(255, 194, 80)
		end
		table.insert(swaps, function(enabled: boolean)
			if gold then
				if original then
					original.Parent = nil
				end
				gold.Parent = if enabled then part else nil
				if original and not enabled then
					original.Parent = part
				end
			else
				part.Material = if enabled then Enum.Material.Metal else material
				part.Color = if enabled then Color3.fromRGB(218, 171, 74) else color
			end
		end)
	end
	local active = false
	return function(enabled: boolean)
		if active ~= enabled then
			for _, swap in swaps do
				swap(enabled)
			end
			active = enabled
		end
		model:SetAttribute("Camo", if not enabled then "Standard" elseif complete then "FullGold" else "GoldPreview")
	end
end
