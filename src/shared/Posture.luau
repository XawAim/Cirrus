--!strict
local Posture = {}

local function height(s: string): number
	if s == "Prone" or s == "Dive" then
		return 0.1
	end
	if s == "Slide" or s == "Crouch" then
		return 1
	end
	return 2
end

function Posture.apply(c: Model, h: Humanoid, root: BasePart, old: string, new: string): string
	local hip = height(new)
	if hip > height(old) then
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { c }
		params.RespectCanCollide = true
		local top = if hip == 2 then 5.1 else 3.25
		local bottom = root.Position - Vector3.yAxis * (height(old) + 0.8)
		if workspace:Blockcast(CFrame.new(bottom), Vector3.new(1.9, 0.2, 1), Vector3.yAxis * (top - 0.2), params) then
			return if height(old) < 1 then "Prone" else "Crouch"
		end
	end
	if h.HipHeight ~= hip then
		h.HipHeight = hip
	end
	for _, name in { "Head", "UpperTorso", "LowerTorso" } do
		local part = c:FindFirstChild(name)
		if part and part:IsA("BasePart") and part.CanCollide ~= (hip == 2) then
			part.CanCollide = hip == 2
		end
	end
	return new
end
return Posture
