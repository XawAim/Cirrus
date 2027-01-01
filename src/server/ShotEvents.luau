--!strict
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage").Shared
local feedback = require(shared.Weapons.ShotFeedback)
local event = Instance.new("RemoteEvent")
event.Name = "CombatFeedback"
event.Parent = shared
local queue: { { player: Player, character: Model, kind: string, origin: Vector3? } } = {}
local Events = {}
local effects = Instance.new("UnreliableRemoteEvent")
effects.Name = "ShotEffects"
effects.Parent = shared
type Packet = { kind: string, position: Vector3, vector: Vector3, detail: string, owner: number?, tracer: boolean? }
local visuals: { Packet } = {}
local counts: { [Model]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

function Events.fire(
	player: Player,
	character: Model,
	id: string,
	every: number,
	origin: Vector3,
	direction: Vector3
): boolean
	local weapons = counts[character] or {}
	counts[character] = weapons
	weapons[id] = (weapons[id] or 0) + 1
	local tracer = feedback.tracer(weapons[id], every)
	table.insert(
		visuals,
		{ kind = "Fire", position = origin, vector = direction, detail = id, owner = player.UserId, tracer = tracer }
	)
	return tracer
end

function Events.impact(position: Vector3, normal: Vector3, material: string)
	table.insert(visuals, { kind = "Impact", position = position, vector = normal, detail = material })
end

function Events.path(origin: Vector3, endpoint: Vector3, player: Player, id: string, tracer: boolean)
	table.insert(
		visuals,
		{ kind = "Path", position = origin, vector = endpoint, detail = id, owner = player.UserId, tracer = tracer }
	)
end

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
	for _, packet in visuals do
		effects:FireAllClients(packet)
	end
	table.clear(visuals)
end)
return Events
