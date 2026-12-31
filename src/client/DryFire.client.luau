--!strict
local player = game:GetService("Players").LocalPlayer
local soundService = game:GetService("SoundService")

-- Временный DryFire до загрузки звука группы. Слышит только стрелок.
local click = Instance.new("AudioPlayer")
click.Name = "DryFire"
click.Asset = "rbxasset://sounds/volume_slider.ogg"
click.PlaybackRegion = NumberRange.new(0, 0.075)
click.PlaybackSpeed = 1.8
click.Volume = 0.45
click.Parent = soundService
local output = Instance.new("AudioDeviceOutput")
output.Parent = click
local wire = Instance.new("Wire")
wire.SourceInstance = click
wire.TargetInstance = output
wire.Parent = click

local connection: RBXScriptConnection? = nil
local function setup(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or character ~= player.Character then
		return
	end
	if connection then
		connection:Disconnect()
	end
	local played = humanoid:GetAttribute("DryFireCount") or 0
	connection = humanoid:GetAttributeChangedSignal("DryFireCount"):Connect(function()
		local count = humanoid:GetAttribute("DryFireCount") or 0
		-- При откате симуляции уже озвученное нажатие может прийти повторно.
		if count > played and character == player.Character then
			played = count
			click.TimePosition = 0
			click:Play()
		end
	end)
end
player.CharacterAdded:Connect(setup)
if player.Character then
	task.spawn(setup, player.Character)
end
