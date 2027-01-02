--!strict
local rgb = Color3.fromRGB
local black = table.freeze({
	Id = "BlackOps",
	Name = "Спецназ",
	Masked = true,
	Skin = rgb(180, 138, 105),
	Sleeve = rgb(42, 47, 53),
	Glove = rgb(19, 22, 26),
	Uniform = rgb(32, 36, 41),
	Armor = rgb(23, 27, 32),
	Trim = rgb(63, 70, 76),
})
export type Outfit = typeof(black)
local outfits: { [string]: Outfit } = { [black.Id] = black }
local function resolve(id: unknown): Outfit
	return if type(id) == "string" then outfits[id] or black else black
end
return table.freeze({ Default = black, resolve = resolve })
