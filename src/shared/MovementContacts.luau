--!strict
local Contacts = {}
local params = RaycastParams.new()
params.RespectCanCollide = true
function Contacts.params(c: Model): RaycastParams
	params.FilterDescendantsInstances = { c }
	return params
end

function Contacts.floor(c: Model, root: BasePart, h: Humanoid): (boolean, Vector3, boolean)
	local distance = h.HipHeight + root.Size.Y / 2
	local hit = workspace:Raycast(root.Position, -Vector3.yAxis * (distance + 0.4), Contacts.params(c))
	local normal = if hit then hit.Normal else Vector3.yAxis
	local support = (hit ~= nil and normal.Y > 0.6) or h.FloorMaterial ~= Enum.Material.Air
	-- Скорость вдоль склона не должна считаться отрывом от пола.
	local grounded = support and math.abs(root.AssemblyLinearVelocity:Dot(normal)) < 3
	return grounded, normal, support
end

function Contacts.wall(c: Model, root: BasePart, travel: Vector3, dt: number): Vector3?
	if travel.Magnitude < 0.01 then
		return nil
	end
	local dir = travel.Unit
	local hit = workspace:Blockcast(
		CFrame.lookAlong(root.Position + Vector3.yAxis * 0.32, dir),
		Vector3.new(1.45, 0.7, 0.2),
		dir * (0.94 + travel.Magnitude * dt),
		Contacts.params(c)
	)
	if not hit or math.abs(hit.Normal.Y) > 0.45 then
		return nil
	end
	local normal = (hit.Normal * Vector3.new(1, 0, 1)).Unit
	return if dir:Dot(normal) < -0.12 then normal else nil
end
return Contacts
