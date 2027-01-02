--!strict
local cfg = require(script.Parent.Parent.Config.Handling)
return function(folder: Instance, character: Model, root: BasePart, view: CFrame): BasePart?
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { character, folder }
	local best: BasePart? = nil
	local score = cfg.Radius
	for _, part in folder:GetChildren() do
		if not part:IsA("BasePart") or (part.Position - root.Position).Magnitude > cfg.Reach then
			continue
		end
		local delta = part.Position - view.Position
		local along = delta:Dot(view.LookVector)
		local miss = (delta - view.LookVector * along).Magnitude
		if
			along > 0
			and miss < score
			and not workspace:Raycast(view.Position, delta, params)
			and not workspace:Raycast(root.Position, part.Position - root.Position, params)
		then
			score = miss
			best = part
		end
	end
	return best
end
