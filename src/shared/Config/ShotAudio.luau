--!strict
-- Заменить значения на rbxassetid://... группы. Ключи описаны в docs/SHOT_EFFECTS.md.
local assets: { [string]: string } = {}
local click = "rbxasset://sounds/volume_slider.ogg"
local blast = "rbxasset://sounds/impact_explosion_03.mp3"
local wind = "rbxasset://sounds/action_falling.ogg"
type Clip = { asset: string, speed: number, volume: number, seconds: number }
local clips: { [string]: Clip } = {}
local function clip(key: string, url: string, speed: number, volume: number, seconds: number)
	clips[key] = { asset = url, speed = speed, volume = volume, seconds = seconds }
end
clip("Hit", click, 2, 0.28, 0.07)
clip("Kill", click, 0.86, 0.48, 0.2)
clip("Crack", click, 2.5, 0.36, 0.06)
clip("Whiz", wind, 2.2, 0.4, 0.3)
for _, id in { "M4A1", "M19" } do
	local pitch = if id == "M4A1" then 1.7 else 2.1
	clip(id .. ".Mechanism", click, pitch, 0.12, 0.065)
	for _, space in { "Inside", "Outside" } do
		local tail = if space == "Inside" then 0.46 else 0.28
		local speed = if space == "Inside" then pitch * 0.88 else pitch
		clip(id .. ".Self." .. space, blast, speed, 0.26, tail)
		clip(id .. ".Near." .. space, blast, speed, 0.34, tail)
		clip(id .. ".Medium." .. space, blast, speed * 0.83, 0.28, tail + 0.08)
		clip(id .. ".Far." .. space, blast, speed * 0.64, 0.2, tail + 0.18)
	end
end
return table.freeze({ Assets = assets, Clips = clips })
