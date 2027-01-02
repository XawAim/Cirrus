--!strict
-- Делает внешний вид персонажа классическим блочным, сохраняя R15-скелет.
-- Avatar Settings всё равно должны быть выставлены в Studio как R15 Only.

local Players = game:GetService("Players")

local operators = require(game:GetService("ReplicatedStorage").Shared.Config.Operators)

-- StarterPlayer.LoadCharacterAppearance выключен до первого спавна. Событие
-- CharacterAppearanceLoaded в этом режиме может вообще не прийти.
local function dress(character: Model)
	local look = operators.Default
	character:SetAttribute("OperatorId", look.Id)
	local function paint(part: Instance)
		if part:IsA("BasePart") and part.Parent == character and part.Name ~= "HumanoidRootPart" then
			local name = part.Name
			part.Color = if name == "Head"
				then (if look.Masked then look.Glove else look.Skin)
				elseif name:match("Hand$") or name:match("Foot$") then look.Glove
				elseif name:match("Arm$") then look.Sleeve
				else look.Uniform
		elseif part:IsA("Decal") and part.Parent == character:FindFirstChild("Head") and look.Masked then
			part.Transparency = 1
		end
	end
	character.DescendantAdded:Connect(paint)
	for _, item in character:GetDescendants() do
		paint(item)
	end
end

local function setupPlayer(player: Player)
	player.CanLoadCharacterAppearance = false
	player.CharacterAdded:Connect(dress)

	if player.Character then
		dress(player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in Players:GetPlayers() do
	setupPlayer(player)
end
