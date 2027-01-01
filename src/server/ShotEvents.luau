--!strict
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage").Shared
local feedback = require(shared.Weapons.ShotFeedback)
local event = Instance.new("RemoteEvent")
event.Name = "CombatFeedback"
event.Parent = shared
local queue: { { player: Player, character: Model, kind: string, origin: Vector3? } } = {}
local Events = {}

function Events.damage(
	shooter: Player,
	root: BasePart,
	target: Instance,
	dummy: boolean,
	zone: string,
	kill: boolean,
	origin: Vector3
)
	local character = shooter.Character
	if character and root.Parent == character then
		table.insert(queue, { player = shooter, character = character, kind = feedback.marker(zone, kill) })
	end
	local model = target.Parent
	if not dummy and model and model:IsA("Model") then
		local victim = players:GetPlayerFromCharacter(model)
		if victim then
			table.insert(queue, { player = victim, character = model, kind = "Incoming", origin = origin })
		end
	end
end

game:GetService("RunService").PostSimulation:Connect(function()
	for _, message in queue do
		if message.player.Parent == players and message.player.Character == message.character then
			event:FireClient(message.player, message.character, message.kind, message.origin)
		end
	end
	table.clear(queue)
end)
return Events
