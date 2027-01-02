--!strict
local cfg = require(script.Parent.Parent.Config.Mount)
local Mount = {}
local params = RaycastParams.new()
params.RespectCanCollide = true
params.IgnoreWater = true

function Mount.wall(character: Model, view: CFrame, kind: number): number
	params.FilterDescendantsInstances = { character }
	local length = cfg.Length[kind]
	local hit = workspace:Raycast(view.Position, view.LookVector * length, params)
	if not hit then
		return 0
	end
	local t = 1 - math.clamp(hit.Distance / length, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Проверяем свободную линию прицела, затем верх укрытия и края с обеих сторон.
function Mount.support(character: Model, anchor: CFrame, locked: string?): (string?, Vector3?)
	params.FilterDescendantsInstances = { character }
	local origin = anchor.Position
	local forward = anchor.LookVector * cfg.Reach
	if workspace:Raycast(origin, forward, params) then
		return nil, nil
	end
	local function solid(hit: RaycastResult?): boolean
		if not hit then
			return false
		end
		local part = hit.Instance
		return part.Anchored
			and not part:FindFirstAncestorOfClass("Accessory")
			and not (part.Parent and part.Parent:FindFirstChildOfClass("Humanoid"))
	end
	local flat = Vector3.new(forward.X, 0, forward.Z).Unit
	if not locked or locked == "Top" then
		-- Ищем переднюю грань и проверяем верх за ней, включая тонкие ограждения.
		local face = workspace:Raycast(origin - Vector3.yAxis * cfg.Below, flat * cfg.Reach, params)
		if face then
			local top = workspace:Raycast(origin + flat * (face.Distance + 0.02), -Vector3.yAxis * cfg.Below, params)
			if top and top.Normal.Y > 0.85 and solid(top) then
				return "Top", top.Position
			end
		end
		for _, depth in { 0.25, 0.45, 0.72, 1 } do
			local hit = workspace:Raycast(origin + flat * cfg.Reach * depth, -Vector3.yAxis * cfg.Below, params)
			if hit and hit.Normal.Y > 0.85 and solid(hit) then
				return "Top", hit.Position
			end
		end
	end
	local right = flat:Cross(Vector3.yAxis)
	for _, sign in { -1, 1 } do
		local side = if sign < 0 then "Left" else "Right"
		if locked and locked ~= side then
			continue
		end
		local delta = right * cfg.Side * sign
		local hit = workspace:Raycast(origin + delta, forward, params)
			or workspace:Raycast(origin, forward + delta, params)
			or workspace:Raycast(origin + forward * 0.5, delta, params)
		if hit and math.abs(hit.Normal.Y) < 0.2 and solid(hit) then
			return side, hit.Position
		end
	end
	return nil, nil
end

function Mount.limit(anchor: CFrame, view: CFrame): CFrame
	local ax, ay = anchor:ToOrientation()
	local x, y, z = view:ToOrientation()
	local delta = (y - ay + math.pi) % (2 * math.pi) - math.pi
	return CFrame.new(view.Position)
		* CFrame.fromOrientation(
			math.clamp(x, math.max(-math.rad(80), ax - cfg.Pitch), math.min(math.rad(80), ax + cfg.Pitch)),
			ay + math.clamp(delta, -cfg.Yaw, cfg.Yaw),
			z
		)
end

-- Поза и ограничение поворота действуют только при полном состоянии упора.
function Mount.side(root: BasePart): string?
	local side = root:GetAttribute("MountSide")
	if
		side
		and root:GetAttribute("MountAnchor")
		and root:GetAttribute("MountRest")
		and root:GetAttribute("MountOrigin")
	then
		return side
	end
	return nil
end
function Mount.clear(root: BasePart)
	if
		root:GetAttribute("MountAnchor")
		or root:GetAttribute("MountSide")
		or root:GetAttribute("MountRest")
		or root:GetAttribute("MountOrigin")
	then
		root:SetAttribute("MountAnchor", nil)
		root:SetAttribute("MountSide", nil)
		root:SetAttribute("MountRest", nil)
		root:SetAttribute("MountOrigin", nil)
	end
end

function Mount.step(character: Model, root: BasePart, view: CFrame, tap: boolean, allowed: boolean)
	local anchor = root:GetAttribute("MountAnchor")
	if not allowed or (anchor and tap) or ((anchor or root:GetAttribute("MountSide")) and not Mount.side(root)) then
		Mount.clear(root)
		return
	end
	if not anchor and not tap then
		if root:GetAttribute("MountRest") or root:GetAttribute("MountOrigin") then
			Mount.clear(root)
		end
		return
	end
	local eye = view.Position - root.Position
	if
		not (eye.Magnitude <= 3 and Vector3.new(eye.X, 0, eye.Z).Magnitude <= 1 and math.abs(view.LookVector.Y) < 0.99)
	then
		Mount.clear(root)
		return
	end
	if anchor then
		if
			(root.Position - (root:GetAttribute("MountOrigin") or root.Position)).Magnitude > cfg.MaxDrift
			or (Mount.limit(anchor, view).LookVector - view.LookVector).Magnitude > 0.01
			or not Mount.support(character, anchor, root:GetAttribute("MountSide"))
		then
			Mount.clear(root)
		end
		return
	end
	local side, point = Mount.support(character, view, nil)
	if side then
		root:SetAttribute("MountOrigin", root.Position)
		root:SetAttribute("MountRest", point)
		root:SetAttribute("MountSide", side)
		root:SetAttribute("MountAnchor", view)
	end
end
return table.freeze(Mount)
