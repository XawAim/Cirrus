--!strict
local players = game:GetService("Players")
local run = game:GetService("RunService")
local rolls: { [string]: number } = { Front = 0, Back = math.pi, Left = -math.pi / 2, Right = math.pi / 2 }
-- Временные позы R15 поверх стандартных анимаций, видимые каждому клиенту.
run.PreSimulation:Connect(function()
	for _, player in players:GetPlayers() do
		local c = player.Character
		if not c then
			continue
		end
		local state = c:GetAttribute("MovementStance")
		local low = state == "Dive" or state == "Prone"
		local bent = state == "Crouch" or state == "Slide"
		if not low and not bent then
			continue
		end
		local torso = c:FindFirstChild("LowerTorso")
		local root = torso and torso:FindFirstChild("Root")
		if root and root:IsA("Motor6D") then
			root.Transform = if low
				then CFrame.new(0, -0.32, 0) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(
					0,
					rolls[c:GetAttribute("Landing") or "Front"] or 0,
					0
				)
				else CFrame.Angles(if state == "Slide" then 0.55 else -0.28, 0, 0)
		end
		for _, side in { "Left", "Right" } do
			local thigh = c:FindFirstChild(side .. "UpperLeg")
			local shin = c:FindFirstChild(side .. "LowerLeg")
			local hip = thigh and thigh:FindFirstChild(side .. "Hip")
			local knee = shin and shin:FindFirstChild(side .. "Knee")
			if hip and hip:IsA("Motor6D") then
				hip.Transform = CFrame.Angles(if bent then 1.25 else 0, 0, 0)
			end
			if knee and knee:IsA("Motor6D") then
				knee.Transform = CFrame.Angles(if state == "Crouch" then -1.65 else -0.12, 0, 0)
			end
		end
	end
end)
