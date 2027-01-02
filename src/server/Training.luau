--!strict
local shared = game:GetService("ReplicatedStorage").Shared
local slots = require(shared.Weapons.Slots)
local loadout = require(shared.Weapons.Loadout)
local training = {}
local function bump(root: BasePart, key: string): number
	local n = (root:GetAttribute(key) or 0) + 1
	root:SetAttribute(key, n)
	return n
end
function training.fire(root: BasePart): number
	bump(root, "RangeShots")
	return root:GetAttribute("Series") or 0
end
function training.hit(
	root: BasePart,
	target: Instance,
	series: number,
	first: boolean,
	clock: number,
	fresh: boolean,
	kill: boolean,
	amount: number,
	zone: string
)
	if not root.Parent or series ~= (root:GetAttribute("Series") or 0) then
		return
	end
	if first then
		bump(root, "RangeHits")
	end
	root:SetAttribute("RangeLast", `{zone}  −{amount}`)
	if fresh then
		target:SetAttribute("FirstImpact", clock)
	end
	if kill then
		local start = target:GetAttribute("FirstImpact")
		if start then
			root:SetAttribute("RangeTTK", math.round((clock - start) * 1000))
		end
	end
	local gate = target:GetAttribute("Gate")
	if gate and root:GetAttribute("RunStart") and gate == (root:GetAttribute("Gates") or 0) + 1 then
		local part = target:FindFirstChild("UpperTorso")
		if part and part:IsA("BasePart") and (part.Position - root.Position).Magnitude < 27 then
			root:SetAttribute("Gates", gate)
		end
	end
end
function training.mark(root: BasePart, position: Vector3)
	if not root.Parent then
		return
	end
	local n = bump(root, "MarkIndex")
	root:SetAttribute("Pattern" .. (n % 64), position)
end
function training.use(root: BasePart, part: BasePart)
	if (root.Position - part.Position).Magnitude > 8 or (root:GetAttribute("Health") or 0) <= 0 then
		return
	end
	local now = workspace:GetServerTimeNow()
	if now - (root:GetAttribute("LastStation") or 0) < 0.25 then
		return
	end
	root:SetAttribute("LastStation", now)
	local id = part.Name
	if id == "Ammo" then
		root:SetAttribute("Reserve", loadout[slots.kind(root)].StartingReserve)
	elseif id == "Reset" then
		bump(root, "Series")
		for _, key in { "RangeShots", "RangeHits", "RangeLast", "RangeTTK", "RunStart", "Gates", "Result" } do
			root:SetAttribute(key, nil)
		end
	elseif id == "Clear" then
		for i = 0, 63 do
			root:SetAttribute("Pattern" .. i, nil)
		end
	elseif id == "Start" then
		root:SetAttribute("RunStart", now)
		root:SetAttribute("Gates", 0)
		root:SetAttribute("Result", nil)
	elseif id == "Finish" and root:GetAttribute("RunStart") and root:GetAttribute("Gates") == 3 then
		root:SetAttribute("Result", now - root:GetAttribute("RunStart"))
		root:SetAttribute("RunStart", nil)
	end
end
function training.connect(range: Instance)
	for _, part in range:GetChildren() do
		local prompt = part:FindFirstChildOfClass("ProximityPrompt")
		if prompt and part:IsA("BasePart") then
			prompt.Triggered:Connect(function(player)
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					training.use(root, part)
				end
			end)
		end
	end
end
return training
