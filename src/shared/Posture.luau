--!strict
local Posture = {}
local cfg = require(script.Parent.Config.MovementConfig)

local function height(s: string): number
	if s == "Prone" or s == "Dive" then
		return 0.1
	end
	if s == "Slide" or s == "Crouch" then
		return 1
	end
	return 2
end

function Posture.apply(c: Model, h: Humanoid, root: BasePart, old: string, new: string, dt: number): string
	local hip = height(new)
	if hip > height(old) then
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { c }
		params.RespectCanCollide = true
		local top = if hip == 2 then 5.1 else 3.25
		local bottom = root.Position - Vector3.yAxis * (h.HipHeight + 0.8)
		local function blocked(limit: number): boolean
			return workspace:Blockcast(
				CFrame.new(bottom),
				Vector3.new(1.9, 0.2, 1),
				Vector3.yAxis * (limit - 0.2),
				params
			) ~= nil
		end
		if blocked(top) then
			new = if height(old) < 1 and (hip == 1 or blocked(3.25)) then "Prone" else "Crouch"
			hip = height(new)
		end
	end
	-- Не роняем корень на целый студ за один кадр при подкате.
	local dropping = new == "Prone" and (c:GetAttribute("DropLeft") or 0) > 0
	if dropping then
		local t = 1 - c:GetAttribute("DropLeft") / cfg.SlideDropTime
		local from = c:GetAttribute("DropHip") or 1
		hip = from + (hip - from) * t * t * (3 - 2 * t)
		c:SetAttribute("SlideTransition", false)
	end
	local sliding = new == "Slide" or (old == "Slide" and hip == 2 and not dropping)
	if sliding then
		c:SetAttribute("SlideTransition", true)
	end
	if c:GetAttribute("SlideTransition") then
		if hip >= 1 and math.abs(h.HipHeight - hip) > dt / cfg.SlideHipTime then
			hip = h.HipHeight + math.sign(hip - h.HipHeight) * dt / cfg.SlideHipTime
		else
			c:SetAttribute("SlideTransition", false)
		end
	end
	if math.abs(h.HipHeight - hip) > 1e-5 then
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
