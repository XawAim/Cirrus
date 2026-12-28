--!strict
-- Делает внешний вид персонажа классическим блочным, сохраняя R15-скелет.
-- Avatar Settings всё равно должны быть выставлены в Studio как R15 Only.

local Players = game:GetService("Players")

local function applyClassicR15Description(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local description = humanoid:GetAppliedDescription()
	-- Нулевой ID возвращает стандартные блочные части вместо пакета игрока.
	-- R15 сохраняет отдельные суставы локтей и коленей.
	description.Head = 0
	description.Torso = 0
	description.LeftArm = 0
	description.RightArm = 0
	description.LeftLeg = 0
	description.RightLeg = 0
	description.BodyTypeScale = 0
	description.ProportionScale = 0

	-- Оставляем обычный размер классического персонажа.
	description.HeightScale = 1
	description.WidthScale = 1
	description.DepthScale = 1
	description.HeadScale = 1

	humanoid:ApplyDescriptionResetAsync(description)
end

local function setupPlayer(player: Player)
	player.CharacterAppearanceLoaded:Connect(applyClassicR15Description)

	if player.Character then
		applyClassicR15Description(player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in Players:GetPlayers() do
	setupPlayer(player)
end
