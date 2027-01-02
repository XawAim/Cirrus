--!strict
local Slots = {}
type Definition = { read MagazineSize: number, read StartingReserve: number, read EquipMs: number }
type Attributes = {
	read GetAttribute: (any, string) -> any,
	read SetAttribute: (any, string, any) -> (),
}

function Slots.kind(root: Attributes): number
	return root:GetAttribute("WeaponKind") or root:GetAttribute("WeaponSlot") or 1
end

-- Снимок одного экземпляра. При обмене частичная стадия начинается заново.
function Slots.capture(root: Attributes, loadout: { read [number]: Definition })
	local kind = Slots.kind(root)
	local def = loadout[kind]
	return {
		WeaponKind = kind,
		Magazine = root:GetAttribute("Magazine") or def.MagazineSize,
		Reserve = root:GetAttribute("Reserve") or def.StartingReserve,
		FireMode = root:GetAttribute("FireMode") or 1,
		ReloadStage = root:GetAttribute("ReloadStage") or "Ready",
		NeedsBolt = root:GetAttribute("NeedsBolt") == true,
		AutoReloadPaused = root:GetAttribute("AutoReloadPaused") == true or (root:GetAttribute("ReloadLeft") or 0) > 0,
		Gold = root:GetAttribute("Gold") ~= false,
		Mods = root:GetAttribute("Mods") or "",
	}
end

function Slots.equip(root: Attributes, item: typeof(Slots.capture(nil :: any, nil :: any)), seconds: number)
	for k, v in item do
		root:SetAttribute(k, v)
	end
	root:SetAttribute("ReloadLeft", 0)
	root:SetAttribute("EquipLeft", seconds)
	root:SetAttribute("AimProgress", 0)
	root:SetAttribute("ShotAge", 1)
	root:SetAttribute("Burst", 0)
	root:SetAttribute("Bloom", 0)
end

function Slots.select(current: number, primary: boolean, secondary: boolean, swap: boolean): number
	if primary and secondary then
		return current
	elseif primary then
		return 1
	elseif secondary then
		return 2
	end
	return if swap then 3 - current else current
end

-- При двух слотах достаточно хранить активный и один запасной комплект.
-- Всё изменяемое состояние лежит в атрибутах для отката симуляции.
-- На корне уже лежат атрибуты анимации Roblox. Запасной слот хранит Humanoid,
-- чтобы не превысить лимит 1024 байта на один объект при откате симуляции.
function Slots.switch(
	root: Attributes,
	loadout: { read [number]: Definition },
	requested: number,
	storage: Attributes
): boolean
	local current = root:GetAttribute("WeaponSlot") or 1
	if requested == current or not loadout[requested] or (root:GetAttribute("EquipLeft") or 0) > 0 then
		return false
	end
	local outgoing = Slots.capture(root, loadout)
	local kind = storage:GetAttribute("StoredWeaponKind") or requested
	local nextWeapon = loadout[kind]
	if not nextWeapon then
		return false
	end
	local incoming = {
		WeaponKind = kind,
		Magazine = nextWeapon.MagazineSize,
		Reserve = nextWeapon.StartingReserve,
		FireMode = 1,
		ReloadStage = "Ready",
		NeedsBolt = false,
		AutoReloadPaused = false,
		Gold = true,
		Mods = "",
	}
	for key, value in outgoing do
		local stored = storage:GetAttribute("Stored" .. key)
		if stored ~= nil then
			(incoming :: any)[key] = stored
		end
		storage:SetAttribute("Stored" .. key, value)
	end
	Slots.equip(root, incoming, nextWeapon.EquipMs / 1000)
	root:SetAttribute("WeaponSlot", requested)
	return true
end

return table.freeze(Slots)
