--!strict
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local cfg = require(shared.Config.ShotEffects)
local player = game:GetService("Players").LocalPlayer
local effects = require(script.Parent:WaitForChild("WeaponEffects"))
local thirdPerson = require(script.Parent:WaitForChild("ThirdPerson"))
local audio = require(script.Parent:WaitForChild("ShotAudio"))
local stream = shared:WaitForChild("ShotEffects") :: UnreliableRemoteEvent
stream.OnClientEvent:Connect(function(packet)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local nearby = (packet.position - camera.CFrame.Position).Magnitude < cfg.MaxEffectStuds
	if packet.kind == "Pass" and packet.character == player.Character then
		audio.pass(packet.position, packet.speed)
	elseif packet.kind == "Fire" and packet.owner ~= player.UserId then
		local model = thirdPerson.fire(packet.owner, packet.detail)
		audio.fire(packet.detail, packet.position, false)
		if nearby then
			effects.remoteShot(packet.position, packet.vector, model)
		end
	elseif packet.kind == "Impact" and nearby then
		effects.impact(packet.position, packet.vector, packet.detail)
	elseif packet.kind == "Path" then
		if packet.tracer then
			local ray = packet.vector - packet.position
			if ray.Magnitude > 2 then
				effects.tracer(packet.position + ray.Unit * 2, packet.vector)
			end
		end
	end
end)
