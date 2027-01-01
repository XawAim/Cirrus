--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local cfg = require(shared.Config.ShotEffects)
local audio = require(script.Parent:WaitForChild("ShotAudio"))
local event = shared:WaitForChild("CombatFeedback") :: RemoteEvent
local hud = Instance.new("ScreenGui")
hud.Name = "CombatFeedback"
hud.ResetOnSpawn = false
hud.ScreenInsets = Enum.ScreenInsets.None
hud.DisplayOrder = 3
hud.Parent = player:WaitForChild("PlayerGui")

local function stroke(name: string, width: number, height: number): Frame
	local line = Instance.new("Frame")
	line.Name = name
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Size = UDim2.fromOffset(width, height)
	line.BorderSizePixel = 0
	line.Visible = false
	line.Parent = hud
	local outline = Instance.new("UIStroke")
	outline.Transparency = 0.65
	outline.Parent = line
	return line
end
local lines = {}
for i = 1, 4 do
	local line = stroke("Hit", 9, 2)
	line.Rotation = 45 + 90 * (i - 1)
	table.insert(lines, line)
end
local direction = stroke("Incoming", 38, 5)
direction.BackgroundColor3 = cfg.Colors.Kill
local untilHit, untilDamage, duration = 0, 0, 0
local source: Vector3? = nil
local lethal = false
player.CharacterRemoving:Connect(function()
	untilHit, untilDamage = 0, 0
	source = nil
end)
event.OnClientEvent:Connect(function(character: Model, kind: string, origin: Vector3?)
	if character ~= player.Character then
		return
	end
	local now = os.clock()
	if kind == "Incoming" then
		source = origin
		untilDamage = now + cfg.DirectionSeconds
		return
	end
	local kill = kind == "Kill" or kind == "HeadKill"
	audio.hit(kill)
	if lethal and now < untilHit and not kill then
		return
	end
	lethal = kill
	duration = if kill then cfg.KillSeconds else cfg.HitSeconds
	untilHit = now + duration
	for _, line in lines do
		line.BackgroundColor3 = cfg.Colors[kind]
		line.Size = UDim2.fromOffset(if kill then 13 else 9, if kill then 3 else 2)
	end
end)
game:GetService("RunService").RenderStepped:Connect(function()
	local now = os.clock()
	if untilHit > 0 then
		local fade = 1 - math.clamp((untilHit - now) / duration, 0, 1)
		for _, line in lines do
			local angle = math.rad(line.Rotation)
			local radius = 11 + fade * 5
			line.Position = UDim2.new(0.5, math.cos(angle) * radius, 0.5, math.sin(angle) * radius)
			line.BackgroundTransparency = fade ^ 2
			line.Visible = now < untilHit
		end
		if now >= untilHit then
			untilHit = 0
		end
	end
	local camera = workspace.CurrentCamera
	local point = source
	direction.Visible = now < untilDamage and point ~= nil and camera ~= nil
	if direction.Visible and camera and point then
		local delta = point - camera.CFrame.Position
		local right = camera.CFrame.RightVector * Vector3.new(1, 0, 1)
		local angle = math.atan2(delta:Dot(right), delta:Dot(Vector3.new(right.Z, 0, -right.X)))
		direction.Rotation = math.deg(angle)
		direction.Position = UDim2.new(0.5, 86 * math.sin(angle), 0.5, -86 * math.cos(angle))
		direction.BackgroundTransparency = 1 - math.clamp((untilDamage - now) / cfg.DirectionSeconds, 0, 1)
	end
end)
