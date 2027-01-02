--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
local players = game:GetService("Players")
local run = game:GetService("RunService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local MountPose = require(script.Parent.MountPose)
local mount = require(shared.Weapons.Mount)
local mountConfig = require(shared.Config.Mount)
local handling = require(shared.Config.Handling)
local inspect = require(script.Parent.InspectMotion)
local loadout = require(shared.Weapons.Loadout)
local profiles = require(shared.Config.ThirdPerson)
local pose = require(shared.Weapons.ThirdPersonPose)
local WeaponModel = require(script.Parent:WaitForChild("WeaponModel"))
local WeaponAction = require(script.Parent:WaitForChild("WeaponAction"))
local views = { require(shared.Config.TestWeapon), require(shared.Config.M19View) }
local ThirdPerson = {}
local createKit = require(script.Parent.OperatorKit)
local templates: { [number]: WeaponModel.Rig } = {}
local axes = CFrame.lookAt(Vector3.zero, -Vector3.xAxis):Inverse()

-- Подготавливаем импорт и масштаб по одному разу на тип оружия.
for slot, view in views do
	task.spawn(function()
		local rig = WeaponModel.create(loadout[slot].Id, view, 1)
		if rig then
			templates[slot] = rig
		end
	end)
end

local function arm(h: Humanoid, root: BasePart, upper: BasePart, hand: BasePart, side: string)
	local target = Instance.new("Attachment")
	target.Name = "Weapon" .. side
	target.Parent = root
	local pole = Instance.new("Attachment")
	pole.Name = "Elbow" .. side
	pole.Position = Vector3.new(if side == "Left" then -1.8 else 1.8, -1, 0.2)
	pole.Parent = root
	local ik = Instance.new("IKControl")
	ik.Name = "TestGrip" .. side
	ik.Type = Enum.IKControlType.Position
	ik.ChainRoot = upper
	ik.EndEffector = hand
	ik.Target = target
	ik.Pole = pole
	ik.SmoothTime = 0.025
	ik.Parent = h
	return { target = target, pole = pole, ik = ik }
end

local function create(character: Model, root: BasePart, h: Humanoid, slot: number, rig: WeaponModel.Rig)
	local lh = character:FindFirstChild("LeftHand")
	local rh = character:FindFirstChild("RightHand")
	local la = character:FindFirstChild("LeftUpperArm")
	local ra = character:FindFirstChild("RightUpperArm")
	if
		not (
			lh
			and lh:IsA("BasePart")
			and rh
			and rh:IsA("BasePart")
			and la
			and la:IsA("BasePart")
			and ra
			and ra:IsA("BasePart")
			and h:FindFirstChildOfClass("Animator")
		)
	then
		return nil
	end
	local weapon = loadout[slot]
	local profile = profiles[weapon.Id]
	rig.setGold(root:GetAttribute("Gold") ~= false)
	local model = rig.model:Clone()
	local mechanism = WeaponAction.new(model, weapon.Id)
	local travel = 0
	model.Name = weapon.Id .. "_ThirdPerson"
	local mag: { BasePart } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and string.find(part.Name:lower(), "magazine", 1, true) then
			table.insert(mag, part)
		end
	end
	local left = arm(h, root, la, lh, "Left")
	local right = arm(h, root, ra, rh, "Right")
	local base = profile.Idle
	local transform = base
	local grip = axes * CFrame.new(-rig.right)
	local phase, kick, reach, drop, pull = 0, 0, 0, 0, 0
	local removed = false
	local stepPose = MountPose.new()
	local waist = character:FindFirstChild("Waist", true)
	local lean = 0
	-- Поворот крепления сохраняет движение, которое Animator задаёт через Transform.
	local attachment: Attachment? = nil
	local rest = CFrame.identity
	local function restore()
		if attachment and attachment.Parent then
			attachment.CFrame = rest
		end
		attachment = nil
	end
	local function tilt()
		if lean == 0 then
			if attachment then
				restore()
			end
			return
		end
		if not waist or not waist.Parent then
			waist = character:FindFirstChild("Waist", true)
		end
		if waist and waist:IsA("AnimationConstraint") then
			local joint = waist.Attachment0
			if not joint then
				return
			end
			if attachment ~= joint then
				restore()
				attachment = joint
				rest = joint.CFrame
			end
			joint.CFrame = rest * CFrame.Angles(0, 0, lean * mountConfig.BodyRoll)
		end
	end
	local function update(dt: number)
		local state = character:GetAttribute("MovementStance") or "Idle"
		local aim = root:GetAttribute("AimProgress") or 0
		local stage = root:GetAttribute("ReloadStage") or "Ready"
		local reload = root:GetAttribute("ReloadLeft") or 0
		local first = h:GetAttribute("FirstDraw") == true
		local duration = if first then handling.FirstDraw else weapon.EquipMs / 1000
		local draw = math.clamp((root:GetAttribute("EquipLeft") or 0) / duration, 0, 1)
		local check = if first then math.sin(math.pi * math.clamp((0.72 - draw) / 0.5, 0, 1)) ^ 2 else 0
		local action = pose.stance(state, aim, reload > 0)
		local desired = profile[action]
		if action == "Aim" then
			desired = profile[pose.stance(state, 0, false)]:Lerp(profile.Aim, aim)
		end
		local sprint = action == "TacSprint" or action == "Sprint"
		phase += dt * (if sprint then 13 else 2.8)
		local blend = 1 - math.exp(-18 * dt)
		base = base:Lerp(desired, blend)
		local sway = math.sin(phase) * (if sprint then 0.09 else 0.014) * (1 - aim)
		local weight = stepPose(mount.side(root), dt)
		lean = weight.X
		tilt()
		transform = CFrame.new(-lean * mountConfig.Lean, -0.12 * weight.Y, -0.12 * weight.Y)
			* CFrame.Angles(0, 0, lean * mountConfig.WeaponRoll)
			* base
			* CFrame.new(0, sway - draw * 0.44, 0.14 * kick + draw * 0.2)
			* CFrame.Angles(0.14 * kick - draw * 0.95, 0, draw * 0.45 + sway)
		kick *= math.exp(-26 * dt)
		right.target.Position = transform.Position
		local r, d, b = pose.reload(weapon.ReloadMs, stage, reload, root:GetAttribute("NeedsBolt") == true)
		reach += (r - reach) * blend
		drop += (d - drop) * blend
		pull += (math.max(b, check) - pull) * blend
		local support = (transform * grip) * rig.left
		local well = transform * Vector3.new(-0.1, -0.18, if slot == 1 then -0.4 else 0)
		local hand = support:Lerp(well, reach) + Vector3.new(-0.28, -0.85, 0.32) * drop
		hand = hand:Lerp(transform * Vector3.new(-0.12, 0.36, 0.12 + travel), pull)
		if action == "TacSprint" then
			hand = Vector3.new(-0.88, -0.15 + sway, -0.85)
		end
		left.target.Position = hand
		if removed ~= (stage == "MagOut") then
			removed = stage == "MagOut"
			for _, part in mag do
				part.LocalTransparencyModifier = if removed then 1 else 0
			end
		end
	end
	local function render(dt: number)
		-- Кисть ограничена длиной руки. Оружие следует за реальной кистью.
		local frame = CFrame.new(rh.Position)
			* root.CFrame.Rotation
			* transform.Rotation
			* CFrame.new():Lerp(inspect(h:GetAttribute("InspectLeft") or 0, slot == 2).Rotation, 0.5)
			* grip
		model:PivotTo(frame)
		travel = mechanism.apply(frame, dt, pull, 1)
	end
	update(0)
	render(0)
	model.Parent = workspace
	local kit, renderKit = createKit(character, slot, templates, root:GetAttribute("Gold") ~= false)
	return {
		character = character,
		root = root,
		slot = slot,
		gold = root:GetAttribute("Gold") ~= false,
		id = weapon.Id,
		model = model,
		update = update,
		render = function(dt: number)
			render(dt)
			renderKit()
		end,
		fire = function()
			mechanism.fire()
			kick = 1
		end,
		valid = function()
			return rh.Parent == character
				and lh.Parent == character
				and ra.Parent == character
				and la.Parent == character
				and h.Parent == character
		end,
		dispose = function()
			kit:Destroy()
			restore()
			for _, side in { left, right } do
				side.ik:Destroy()
				side.target:Destroy()
				side.pole:Destroy()
			end
			model:Destroy()
		end,
	}
end

type Actor = {
	character: Model,
	root: BasePart,
	slot: number,
	gold: boolean,
	id: string,
	model: Model,
	update: (number) -> (),
	render: (number) -> (),
	valid: () -> boolean,
	fire: () -> (),
	dispose: () -> (),
}
local active: { [Player]: Actor } = {}
local function clear(player: Player)
	local actor = active[player]
	if actor then
		actor.dispose()
		active[player] = nil
	end
end
players.PlayerRemoving:Connect(clear)
run.PreAnimation:Connect(function(dt)
	for _, player in players:GetPlayers() do
		if player == players.LocalPlayer then
			continue
		end
		local character = player.Character
		local h = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			not character
			or not character.Parent
			or not h
			or h.Health <= 0
			or not root
			or not root:IsA("BasePart")
			or (root:GetAttribute("Health") or 1) <= 0
		then
			clear(player)
			continue
		end
		local slot = Slots.kind(root)
		local actor = active[player]
		if
			actor
			and (
				actor.character ~= character
				or actor.root ~= root
				or actor.slot ~= slot
				or actor.gold ~= (root:GetAttribute("Gold") ~= false)
				or not actor.valid()
			)
		then
			clear(player)
		end
		if not active[player] and templates[slot] then
			local nextActor = create(character, root, h, slot, templates[slot])
			if nextActor then
				active[player] = nextActor
			end
		end
		if active[player] then
			active[player].update(dt)
		end
	end
end)
run.PreRender:Connect(function(dt)
	for _, actor in active do
		actor.render(dt)
	end
end)
function ThirdPerson.fire(userId: number, id: string): Model?
	local player = players:GetPlayerByUserId(userId)
	local actor = player and active[player]
	if actor and actor.id == id then
		actor.fire()
		return actor.model
	end
	return nil
end
return ThirdPerson
