--!strict
local shared = game:GetService("ReplicatedStorage").Shared
local players = game:GetService("Players")
local run = game:GetService("RunService")
local slots = require(shared.Weapons.Slots)
local loadout = require(shared.Weapons.Loadout)
local target = require(shared.Weapons.Pickup)
local cfg = require(shared.Config.Handling)
local input = require(shared.Config.InputConfig)
local folder = Instance.new("Folder")
folder.Name = "WeaponDrops"
folder.Parent = workspace
type Item = typeof(slots.capture(nil :: any, loadout))
local items: { [BasePart]: Item } = {}
local states: { [Player]: { root: BasePart, dead: boolean, held: number, locked: boolean, part: BasePart?, slot: number } } =
	{}
players.PlayerRemoving:Connect(function(player)
	states[player] = nil
end)
local function drop(item: Item, at: Vector3, practice: boolean?)
	local marker = Instance.new("Part")
	marker.Name = loadout[item.WeaponKind].Id
	marker.Anchored = true
	marker.Transparency = 1
	marker.CanCollide = false
	marker.CanTouch = false
	marker.CanQuery = false
	marker.Size = Vector3.one * 0.1
	marker.Position = at
	marker:SetAttribute("WeaponKind", item.WeaponKind)
	marker:SetAttribute("Gold", item.Gold)
	items[marker] = item
	if practice then
		marker:SetAttribute("Practice", true)
	end
	marker.Parent = folder
	if practice then
		return
	end
	task.delay(cfg.Lifetime, function()
		if items[marker] then
			items[marker] = nil
			marker:Destroy()
		end
	end)
end
-- Два места для обмена сохраняются до Stop, даже после нескольких подборов.
if run:IsStudio() then
	task.spawn(function()
		local pad = workspace:WaitForChild("SpawnLocation") :: BasePart
		for kind, x in { -2.5, 2.5 } do
			local def = loadout[kind]
			local at = pad.CFrame:PointToWorldSpace(Vector3.new(x, pad.Size.Y / 2 + 0.22, -4))
			drop({
				WeaponKind = kind,
				Magazine = def.MagazineSize,
				Reserve = def.StartingReserve,
				FireMode = 1,
				ReloadStage = "Ready",
				NeedsBolt = false,
				AutoReloadPaused = false,
				Gold = true,
				Mods = "",
			}, at, true)
		end
	end)
end
local function step(player: Player, dt: number)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not c or not h or not root or not root:IsA("BasePart") then
		return
	end
	local state = states[player]
	if not state or state.root ~= root then
		state = { root = root, dead = false, held = 0, locked = false, part = nil, slot = 1 }
		states[player] = state
	end
	if state.dead then
		return
	end
	if h.Health <= 0 or root:GetAttribute("Health") == 0 then
		state.dead = true
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { c, folder }
		local floor = workspace:Raycast(root.Position, -Vector3.yAxis * 24, params)
		if floor then
			task.defer(drop, slots.capture(root, loadout), floor.Position + Vector3.yAxis * 0.22)
		end
		return
	end
	local ctx = player:FindFirstChild(input.ContextName)
	local action = ctx and ctx:FindFirstChild("Pickup")
	local down = action and action:IsA("InputAction") and action:GetState() == true
	if not down then
		state.locked = false
	end
	if
		not down
		or state.locked
		or (root:GetAttribute("EquipLeft") or 0) > 0
		or c:GetAttribute("MovementStance") == "Mantle"
	then
		state.held = 0
		state.part = nil
		return
	end
	local slot = root:GetAttribute("WeaponSlot") or 1
	local part = target(folder, c, root, player:GetCameraState().CFrame)
	if not part or part ~= state.part or slot ~= state.slot then
		state.held = 0
		state.part = part
		state.slot = slot
	end
	if not part or not items[part] then
		return
	end
	state.held += dt
	if state.held + 1e-6 < cfg.Hold then
		return
	end
	state.locked = true
	local item = items[part]
	items[part] = nil
	local at = part.Position
	task.defer(function()
		part:Destroy()
	end)
	local old = slots.capture(root, loadout)
	h:SetAttribute("FirstDraw", true)
	slots.equip(root, item, cfg.FirstDraw)
	h:SetAttribute("InspectLeft", 0)
	c:SetAttribute("QueuedShot", false)
	c:SetAttribute("Aiming", false)
	task.defer(drop, old, at, part:GetAttribute("Practice") == true)
end
run:BindToSimulation(function(dt)
	for _, player in players:GetPlayers() do
		step(player, dt)
	end
end)
