--!strict
local Slots = {}
type Definition = { read MagazineSize: number, read StartingReserve: number, read EquipMs: number }
type Attributes = {
	read GetAttribute: (any, string) -> any,
	read SetAttribute: (any, string, any) -> (),
}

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
	local function swap(key: string, initial: number | boolean | string, fallback: number | boolean | string)
		local old = root:GetAttribute(key)
		local stored = storage:GetAttribute("Stored" .. key)
		storage:SetAttribute("Stored" .. key, if old == nil then initial else old)
		root:SetAttribute(key, if stored == nil then fallback else stored)
	end
	local previous, nextWeapon = loadout[current], loadout[requested]
	swap("Magazine", previous.MagazineSize, nextWeapon.MagazineSize)
	swap("Reserve", previous.StartingReserve, nextWeapon.StartingReserve)
	swap("FireMode", 1, 1)
	-- Убирая оружие, сохраняем завершённую стадию, но не частичный таймер.
	if (root:GetAttribute("ReloadLeft") or 0) > 0 then
		root:SetAttribute("AutoReloadPaused", true)
		root:SetAttribute("ReloadLeft", 0)
	end
	swap("ReloadStage", "Ready", "Ready")
	swap("NeedsBolt", false, false)
	swap("AutoReloadPaused", false, false)
	root:SetAttribute("EquipLeft", nextWeapon.EquipMs / 1000)
	root:SetAttribute("AimProgress", 0)
	root:SetAttribute("ShotAge", 1)
	root:SetAttribute("Burst", 0)
	root:SetAttribute("Bloom", 0)
	root:SetAttribute("WeaponSlot", requested)
	return true
end

return table.freeze(Slots)
