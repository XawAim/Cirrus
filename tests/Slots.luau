--!strict
local slots = require("../src/shared/Weapons/Slots")
local primary = require("../src/shared/Config/M4A1")
local pistol = require("../src/shared/Config/M19")
local damage = require("../src/shared/Weapons/Damage")
local fire = require("../src/shared/Weapons/FireControl")
local accuracy = require("../src/shared/Weapons/Accuracy")
local loadout = { primary, pistol }
local data: { [string]: any } = {}
local root = {
	GetAttribute = function(_: any, key: string)
		return data[key]
	end,
	SetAttribute = function(_: any, key: string, value: any)
		data[key] = value
	end,
}
assert(slots.select(1, false, true, false) == 2, "2 selects pistol")
assert(slots.select(2, true, false, false) == 1, "1 selects rifle")
assert(slots.select(2, false, false, true) == 1, "gamepad swap")
local stored: { [string]: any } = {}
local storage = {
	GetAttribute = function(_: any, key: string)
		return stored[key]
	end,
	SetAttribute = function(_: any, key: string, value: any)
		stored[key] = value
	end,
}
assert(
	not slots.switch(root, loadout, 1, storage) and not slots.switch(root, loadout, 3, storage),
	"invalid or repeated selection"
)
assert(slots.switch(root, loadout, 2, storage), "first draw")
assert(data.StoredMagazine == nil and stored.StoredMagazine == 30, "separate attribute budget")
assert(data.Magazine == 17 and data.Reserve == 51 and data.EquipLeft == 0.24, "pistol load")
assert(not slots.switch(root, loadout, 1, storage), "no interruption during draw")
assert(#pistol.Modes == 1 and pistol.Modes[1] == "Semi", "no automatic fire")
data.Magazine, data.Reserve, data.EquipLeft = 0, 14, 0
data.AutoReloadPaused = true
assert(slots.switch(root, loadout, 1, storage), "return to rifle")
assert(data.Magazine == 30 and data.Reserve == 90 and not data.AutoReloadPaused, "rifle unchanged")
data.Magazine, data.Reserve, data.EquipLeft = 12, 64, 0
data.FireMode, data.ReloadLeft, data.AimProgress, data.Burst = 2, 0.72, 1, 7
data.ReloadStage, data.NeedsBolt = "MagIn", true
for _ = 1, 10 do
	assert(slots.switch(root, loadout, 2, storage), "switch to empty pistol")
	assert(data.Magazine == 0 and data.Reserve == 14 and data.AutoReloadPaused, "no free ammo")
	assert(data.ReloadStage == "Ready" and not data.NeedsBolt, "pistol has its own stage")
	assert(
		data.AimProgress == 0 and data.Burst == 0 and data.FireMode == 1 and data.ReloadLeft == 0,
		"independent state"
	)
	data.EquipLeft = 0
	assert(slots.switch(root, loadout, 1, storage), "draw rifle")
	assert(
		data.Magazine == 12 and data.Reserve == 64 and data.FireMode == 2 and data.ReloadLeft == 0,
		"switch interrupts reload"
	)
	assert(data.ReloadStage == "MagIn" and data.NeedsBolt and data.AutoReloadPaused, "bolt still required")
	data.EquipLeft = 0
end
assert(damage.calculate(pistol, "UpperTorso", 5) == 50, "four torso hits")
assert(damage.calculate(primary, "UpperTorso", 5) == 30, "rifle damage unchanged")
assert(damage.calculate(pistol, "Head", 10) == 75, "pistol headshot")
local _, up = accuracy.kick(pistol.Accuracy, "Stand", 1, 0, 0)
assert(up == 1.12 and pistol.Aim.EnterMs == 165, "pistol recoil and ADS")
local delayLeft, shots = 0, 0
for _ = 1, 60 do
	local fired, delay = fire.step(delayLeft, 1 / 60, 60 / pistol.RPM, true)
	delayLeft = delay
	shots += if fired then 1 else 0
end
assert(shots == 7, "400 RPM cap")

local a = slots.capture(root, loadout)
a.WeaponKind = 1
a.Magazine = 7
a.Reserve = 13
a.Gold = false
a.Mods = "optic"
a.ReloadStage = "MagIn"
a.NeedsBolt = true
slots.equip(root, a, 0)
stored.StoredWeaponKind = 1
stored.StoredMagazine = 22
stored.StoredGold = true
local position = data.WeaponSlot
assert(slots.switch(root, loadout, 3 - position, storage), "switch to duplicate")
assert(
	slots.kind(root) == 1 and data.Magazine == 22 and data.Gold and data.EquipLeft == 0.36,
	"second rifle ammo and skin"
)
data.EquipLeft = 0
assert(slots.switch(root, loadout, position, storage), "switch back")
assert(
	data.Magazine == 7
		and data.Reserve == 13
		and data.Mods == "optic"
		and not data.Gold
		and data.NeedsBolt
		and data.ReloadStage == "MagIn",
	"first rifle reload and mods"
)

for _, stage in { "MagOut", "MagIn" } do
	data.ReloadStage = stage
	data.ReloadLeft = 0.15
	data.NeedsBolt = true
	local drop = slots.capture(root, loadout)
	slots.equip(root, drop, 0.36)
	assert(
		data.ReloadStage == stage and data.AutoReloadPaused and data.NeedsBolt and data.ReloadLeft == 0,
		"reload interrupted"
	)
	assert(data.Magazine == 7 and data.Reserve == 13, "ammo after pickup")
end
print("Slots: OK")
