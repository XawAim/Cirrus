--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local cfg = require(shared.Config.ShotEffects)
local player = game:GetService("Players").LocalPlayer
local effects = require(script.Parent:WaitForChild("WeaponEffects"))
local stream = shared:WaitForChild("ShotEffects") :: UnreliableRemoteEvent
stream.OnClientEvent:Connect(function(packet)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local nearby = (packet.position - camera.CFrame.Position).Magnitude < cfg.MaxEffectStuds
	if packet.kind == "Fire" and packet.owner ~= player.UserId then
		if nearby then
			effects.remoteShot(packet.position, packet.vector)
		end
	elseif packet.kind == "Impact" and nearby then
		effects.impact(packet.position, packet.vector, packet.detail)
	elseif packet.kind == "Path" then
		if packet.tracer then
			local start = if packet.owner == player.UserId
				then camera.CFrame * Vector3.new(0.27, -0.25, -1.6)
				else packet.position
			effects.tracer(start, packet.vector)
		end
	end
end)
