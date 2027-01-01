--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local sound = game:GetService("SoundService")
local cfg = require(shared.Config.ShotEffects)
local meters = require(shared.Config.Combat).MetersPerStud
local bank = require(shared.Config.ShotAudio)
local feedback = require(shared.Weapons.ShotFeedback)
local output = Instance.new("AudioDeviceOutput")
output.Name = "WeaponOutput"
output.Parent = sound
local function wire(source: Instance, target: Instance)
	local connection = Instance.new("Wire")
	connection.SourceInstance = source
	connection.TargetInstance = target
	connection.Parent = source
end
local listener = Instance.new("AudioListener")
listener.AudioInteractionGroup = "CirrusWeapons"
listener.Parent = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	listener.Parent = workspace.CurrentCamera
end)
wire(listener, output)
local function pool(capacity: number, spatial: boolean)
	local sources: { AudioPlayer } = {}
	local anchors: { Part } = {}
	local index = 0
	return function(key: string, position: Vector3?, gain: number?)
		local clip = bank.Clips[key]
		if not clip then
			return
		end
		index = index % capacity + 1
		local source = sources[index]
		if not source then
			source = Instance.new("AudioPlayer")
			source.Parent = output
			sources[index] = source
			if spatial then
				local anchor = Instance.new("Part")
				anchor.Name = "WeaponAudio"
				anchor.Anchored = true
				anchor.CanCollide = false
				anchor.CanQuery = false
				anchor.CanTouch = false
				anchor.Transparency = 1
				anchor.Parent = workspace
				anchors[index] = anchor
				local emitter = Instance.new("AudioEmitter")
				emitter.AudioInteractionGroup = listener.AudioInteractionGroup
				emitter:SetDistanceAttenuation({ [0] = 1, [20] = 0.95, [80] = 0.6, [250] = 0.28, [950] = 0 })
				emitter.Parent = anchor
				wire(source, emitter)
			else
				wire(source, output)
			end
		end
		source:Stop()
		if spatial and position then
			anchors[index].Position = position
		end
		local replacement = bank.Assets[key]
		source.Asset = replacement or clip.asset
		source.Volume = clip.volume * (gain or 1)
		source.PlaybackRegion = NumberRange.new(0, if replacement then 60 else clip.seconds)
		source.PlaybackSpeed = if replacement then 1 else clip.speed
		source.TimePosition = 0
		source:Play()
	end
end
local localSound = pool(12, false)
local remoteSound = pool(24, true)
local Audio = {}
function Audio.fire(id: string, position: Vector3, own: boolean)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local distance = (position - camera.CFrame.Position).Magnitude * meters
	local params = RaycastParams.new()
	local exclude: { Instance } = { camera }
	for _, player in game:GetService("Players"):GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	params.FilterDescendantsInstances = exclude
	local room = if workspace:Raycast(position, Vector3.yAxis * cfg.CeilingStuds, params) then "Inside" else "Outside"
	if own then
		localSound(id .. ".Self." .. room, nil, nil)
		localSound(id .. ".Mechanism", nil, nil)
	else
		local band = feedback.band(distance, cfg.NearMeters, cfg.MediumMeters)
		remoteSound(id .. "." .. band .. "." .. room, position, nil)
	end
end
function Audio.hit(kill: boolean)
	localSound(if kill then "Kill" else "Hit", nil, nil)
end
local began, amplitude = 0, 0
function Audio.pass(point: Vector3, speed: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local delta = point - camera.CFrame.Position
	local gain = math.clamp(1 - delta.Magnitude / cfg.PassStuds, 0, 1)
	if speed > cfg.SoundSpeed then
		remoteSound("Crack", point, gain)
	end
	remoteSound("Whiz", point, gain)
	if delta.Magnitude < cfg.ShakeStuds then
		began = os.clock()
		amplitude = math.rad(cfg.RollDegrees) * gain * math.sign(camera.CFrame.RightVector:Dot(delta))
	end
end
function Audio.roll(): number
	local t = math.min(1, (os.clock() - began) / 0.14)
	return amplitude * math.sin(t * math.pi * 2) * (1 - t)
end
return Audio
