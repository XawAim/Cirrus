--!strict
local cfg = require(script.Parent.Config.MovementConfig)
local contacts = require(script.Parent.MovementContacts)
local Mantle = {}
local function clear(c: Model, position: Vector3): boolean
	local p = OverlapParams.new()
	p.RespectCanCollide = true
	p.FilterDescendantsInstances = { c }
	p.MaxParts = 1
	return #workspace:GetPartBoundsInBox(
			CFrame.new(position - Vector3.yAxis * 0.35),
			Vector3.new(1.8, 4.95, 1.8),
			p
		) == 0
end

function Mantle.start(c: Model, root: BasePart, forward: Vector3): boolean
	local p = contacts.params(c)
	local origin = root.Position
	local face = workspace:Raycast(origin - Vector3.yAxis * 1.55, forward * cfg.MantleReach, p)
	if not face or face.Normal:Dot(forward) > -0.75 or math.abs(face.Normal.Y) > 0.15 or not face.Instance.Anchored then
		return false
	end
	local floor = workspace:Raycast(origin, -Vector3.yAxis * 3.5, p)
	if not floor then
		return false
	end
	local above = face.Position
		- face.Normal * 1.45
		+ Vector3.yAxis * (floor.Position.Y + cfg.MantleMax + 0.15 - face.Position.Y)
	local top = workspace:Raycast(above, -Vector3.yAxis * (cfg.MantleMax + 0.15), p)
	if not top or top.Normal.Y < 0.95 or not top.Instance.Anchored then
		return false
	end
	local rise = top.Position.Y - floor.Position.Y
	if rise < cfg.MantleMin or rise > cfg.MantleMax + 0.001 then
		return false
	end
	local dest = top.Position + Vector3.yAxis * 3.05
	if not clear(c, dest) then
		return false
	end
	-- Уперевшись в стену, R15 может находиться всего в 0,5 студа от неё.
	-- Начинаем подъём с зазором для плеч, проверив свободное место за спиной.
	local approach = origin
		+ face.Normal * math.max(0, 1.08 - (origin - face.Position):Dot(face.Normal))
		+ Vector3.yAxis * math.max(0, floor.Position.Y + 3 - origin.Y)
	if not clear(c, approach) then
		return false
	end
	local up = Vector3.yAxis * (dest.Y - approach.Y + 0.18)
	local volume = Vector3.new(1.6, 4.8, 1.6)
	local start = CFrame.new(approach - Vector3.yAxis * 0.35)
	if
		workspace:Blockcast(start, volume, up, p)
		or workspace:Blockcast(start + up, volume, (dest - approach) * Vector3.new(1, 0, 1), p)
	then
		return false
	end
	c:SetAttribute("MantleFrom", approach)
	c:SetAttribute("MantleTo", dest)
	c:SetAttribute("MantleTime", 0)
	c:SetAttribute("HighMantle", rise > cfg.MantleQuickMax)
	c:SetAttribute("MovementStance", "Mantle")
	c:SetAttribute("JumpActive", false)
	c:SetAttribute("LeapBuffer", 0)
	c:SetAttribute("Momentum", Vector3.zero)
	c:SetAttribute("MoveTime", 0)
	return true
end

local function ease(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
function Mantle.step(c: Model, root: BasePart, h: Humanoid, dt: number)
	local from = c:GetAttribute("MantleFrom")
	local dest = c:GetAttribute("MantleTo")
	local high = c:GetAttribute("HighMantle") == true
	local duration = if high then cfg.MantleHighTime else cfg.MantleTime
	local lift = if high then 0.66 else 0.55
	local t = math.min(1, c:GetAttribute("MantleTime") + dt / duration)
	local pos = from:Lerp(dest, ease((t - lift) / (1 - lift)))
	local y = from.Y + (dest.Y - from.Y + 0.18) * ease(t / lift) - 0.18 * ease((t - 0.85) / 0.15)
	local nextPos = Vector3.new(pos.X, y, pos.Z)
	local safe = clear(c, nextPos)
	h.WalkSpeed = 0
	root.AssemblyLinearVelocity = Vector3.zero
	if safe then
		root.CFrame = CFrame.new(nextPos) * root.CFrame.Rotation
	end
	c:SetAttribute("MantleTime", t)
	if t >= 1 or not safe then
		c:SetAttribute("MovementStance", "Walk")
	end
end
return Mantle
