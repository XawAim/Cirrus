--!strict
-- Используем пространственные звуки стандартного R15 на каждом персонаже.
local players = game:GetService("Players")
local run = game:GetService("RunService")
local profiles: { [string]: { number } } = {
	Walk = { 0.26, 1 },
	Sprint = { 0.37, 1.22 },
	TacSprint = { 0.44, 1.4 },
	Crouch = { 0.13, 0.76 },
	Prone = { 0.08, 0.5 },
	Slide = { 0.22, 0.46 },
	Dive = { 0, 1 },
	Mantle = { 0, 1 },
}
local function sound(root: BasePart, name: string): Sound?
	local s = root:FindFirstChild(name)
	return if s and s:IsA("Sound") then s else nil
end
local tracked: { [Player]: { character: Model, stance: string, jumping: boolean, fall: number } } = {}
players.PlayerRemoving:Connect(function(p)
	tracked[p] = nil
end)
local elapsed = 0
run.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.05 then
		return
	end
	elapsed = 0
	for _, p in players:GetPlayers() do
		local c = p.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if not c or not root or not root:IsA("BasePart") or not h or h.Health <= 0 then
			tracked[p] = nil
			continue
		end
		local state = c:GetAttribute("MovementStance") or "Walk"
		local jumping = c:GetAttribute("JumpActive") == true
		local prev = tracked[p]
		if not prev or prev.character ~= c then
			prev = { character = c, stance = state, jumping = jumping, fall = 0 }
			tracked[p] = prev
		end
		local velocity = root.AssemblyLinearVelocity
		local step = sound(root, "Running")
		local profile = profiles[state] or profiles.Walk
		if step then
			local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1
				and h.FloorMaterial ~= Enum.Material.Air
				and not jumping
			step.Volume = if moving then profile[1] else 0
			step.PlaybackSpeed = profile[2]
		end
		if (jumping and not prev.jumping) or (state == "Dive" and prev.stance ~= "Dive") then
			local launch = sound(root, "Jumping")
			if launch and not launch.IsPlaying then
				launch.Volume = 0.2
				launch:Play()
			end
		end
		if jumping or state == "Dive" or h.FloorMaterial == Enum.Material.Air then
			prev.fall = math.max(prev.fall, -velocity.Y)
		elseif prev.fall > 0 then
			local land = sound(root, "Landing")
			if land and prev.fall > 12 and not land.IsPlaying then
				land.Volume = math.clamp(prev.fall / 95, 0.15, 0.55)
				land:Play()
			end
			prev.fall = 0
		end
		prev.stance = state
		prev.jumping = jumping
	end
end)
