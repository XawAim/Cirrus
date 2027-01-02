--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
-- Вызов только из серверной симуляции после списания патрона.
local players = game:GetService("Players")
local run = game:GetService("RunService")
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config.Combat)
local loadout = require(shared.Weapons.Loadout)
local damage = require(shared.Weapons.Damage)
local trajectory = require(shared.Weapons.Trajectory)
local penetration = require(shared.Weapons.Penetration)
local history = require(script.Parent.HitHistory)
local events = require(script.Parent.ShotEvents)
local tracks: history.Tracks = {}
local clock = 0
local training = require(script.Parent.Training)
local stepSeconds = 0
local ping: { [Player]: number } = {}
local resistance: { [string]: number } = cfg.Resistance
type Weapon = typeof(loadout[1])
type Shot = {
	series: number?,
	counted: boolean,
	tracer: boolean,
	heard: { [Model]: boolean },
	player: Player,
	root: BasePart,
	weapon: Weapon,
	origin: Vector3,
	direction: Vector3,
	params: RaycastParams,
	filter: { Instance },
	rewindAt: number?,
	ignored: { [Model]: boolean },
	power: number,
	passed: number,
	age: number,
	meters: number,
	position: Vector3,
}
local active: { Shot } = {}
local Combat = {}
local pending: { { player: Player, origin: Vector3, endpoint: Vector3, hit: boolean } } = {}

local function tickHealth(target: Instance, dt: number, dummy: boolean)
	local hp = target:GetAttribute("Health")
	if hp == nil then
		target:SetAttribute("Health", cfg.MaxHealth)
		return
	end
	if hp >= cfg.MaxHealth or (hp <= 0 and not dummy) then
		return
	end
	local age = (target:GetAttribute("SinceDamage") or 0) + dt
	target:SetAttribute("SinceDamage", age)
	if hp == 0 then
		if age >= cfg.TargetReset then
			target:SetAttribute("Health", cfg.MaxHealth)
		end
	elseif age >= cfg.RegenDelay then
		local low = target:GetAttribute("AfterHit") or hp
		local alpha = math.min(1, (age - cfg.RegenDelay) / cfg.RegenDuration)
		target:SetAttribute("Health", low + (cfg.MaxHealth - low) * alpha)
	end
end

local function apply(shot: Shot, target: Instance, zone: string, meters: number, dummy: boolean)
	local root = shot.root
	local hp = target:GetAttribute("Health") or cfg.MaxHealth
	local amount =
		math.round(damage.calculate(shot.weapon, zone, meters) * shot.power / shot.weapon.Ballistics.Penetration)
	if hp <= 0 or amount == 0 then
		return
	end
	local remaining = math.max(0, hp - amount)
	if dummy and shot.series then
		training.hit(
			root,
			target,
			shot.series,
			not shot.counted,
			clock,
			hp == cfg.MaxHealth,
			remaining == 0,
			amount,
			zone
		)
		shot.counted = true
	end
	target:SetAttribute("Health", remaining)
	target:SetAttribute("AfterHit", remaining)
	target:SetAttribute("SinceDamage", 0)
	events.damage(shot.player, root, target, dummy, zone, remaining == 0, shot.origin)
	if not root.Parent or root.Parent ~= shot.player.Character then
		return
	end
	root:SetAttribute("HitZone", zone)
	root:SetAttribute("HitDamage", if dummy then amount else 0)
	root:SetAttribute("HitHp", if dummy then math.ceil(remaining) else -1)
	root:SetAttribute("HitKill", remaining == 0)
	root:SetAttribute("HitCount", (root:GetAttribute("HitCount") or 0) + 1)
end

local function impact(shot: Shot, part: BasePart, meters: number): Model?
	local model = part.Parent
	if not model or not model:IsA("Model") then
		return nil
	end
	local zone = damage.zone(part.Name)
	if run:IsStudio() and model:GetAttribute("RangeTarget") then
		apply(shot, model, zone, meters, true)
		return model
	elseif players:GetPlayerFromCharacter(model) and not model:FindFirstChildOfClass("ForceField") then
		local victim = model:FindFirstChild("HumanoidRootPart")
		local h = model:FindFirstChildOfClass("Humanoid")
		if victim and victim:IsA("BasePart") and h and h.Health > 0 then
			apply(shot, victim, zone, meters, false)
			return model
		end
	end
	return nil
end

local function throughWall(shot: Shot, hit: RaycastResult, direction: Vector3): boolean
	local part = hit.Instance
	if part == workspace.Terrain then
		return false
	end
	local material = part:GetAttribute("BallisticMaterial") or hit.Material.Name
	local cost = resistance[material]
	if not cost then
		return false
	end
	if material == "Brick" then
		local efficiency = shot.weapon.Ballistics.BrickEfficiency
		if efficiency <= 0 then
			return false
		end
		cost /= efficiency
	end
	-- Обратный луч ищет выход только на этой детали, в том числе при косом попадании.
	local probe = RaycastParams.new()
	probe.FilterType = Enum.RaycastFilterType.Include
	probe.FilterDescendantsInstances = { part }
	local depth = part.Size.Magnitude + 0.01
	local delta = direction * depth
	local exit = workspace:Raycast(hit.Position + delta, -delta, probe)
	if not exit or exit.Instance ~= part then
		return false
	end
	shot.power = penetration.remaining(shot.power, cost, (exit.Position - hit.Position).Magnitude * cfg.MetersPerStud)
	return shot.power > 0
end

local function trace(shot: Shot, segment: Vector3, meters: number): Vector3?
	while true do
		local hit = workspace:Raycast(shot.position, segment, shot.params)
		local distance = if hit then hit.Distance else segment.Magnitude
		local past: BasePart? = nil
		if shot.rewindAt then
			past, distance =
				history.closest(tracks, shot.ignored, shot.rewindAt + shot.age, shot.position, segment.Unit, distance)
		end
		local part = past or (hit and hit.Instance)
		if not part then
			return nil
		end
		local body = impact(shot, part, shot.meters + (meters - shot.meters) * distance / segment.Magnitude)
		if body then
			events.impact(shot.position + segment.Unit * distance, -segment.Unit, "Body")
		elseif hit and not past then
			events.impact(hit.Position, hit.Normal, hit.Material.Name)
			if shot.series and hit.Instance.Name == "Pattern" then
				training.mark(shot.root, hit.Position)
			end
		end
		if shot.passed >= cfg.MaxPenetrations then
			return shot.position + segment.Unit * distance
		end
		if body then
			shot.ignored[body] = true
			shot.power *= shot.weapon.Ballistics.BodyRetention
		elseif past or not hit or not throughWall(shot, hit, segment.Unit) then
			return shot.position + segment.Unit * distance
		end
		shot.passed += 1
		table.insert(shot.filter, body or part)
		shot.params.FilterDescendantsInstances = shot.filter
	end
end

local function advance(shot: Shot, dt: number): boolean
	shot.age += dt
	local profile = shot.weapon.Ballistics
	local meters = trajectory.distance(profile, shot.age)
	local endpoint = shot.origin
		+ (shot.direction * meters - Vector3.yAxis * trajectory.drop(profile, meters)) / cfg.MetersPerStud
	local segment = endpoint - shot.position
	local hit = trace(shot, segment, meters)
	events.segment(shot.position, hit or endpoint, shot.ignored, shot.heard, profile.SpeedMetersPerSecond)
	if not hit and meters < profile.MaxMeters then
		shot.position = endpoint
		shot.meters = meters
		return true
	end
	events.path(shot.origin, hit or endpoint, shot.player, shot.weapon.Id, shot.tracer)
	if run:IsStudio() then
		table.insert(pending, {
			player = shot.player,
			origin = shot.origin,
			endpoint = hit or endpoint,
			hit = hit ~= nil,
		})
	end
	return false
end

local function launch(
	player: Player,
	character: Model,
	root: BasePart,
	rifle: Weapon,
	origin: Vector3,
	direction: Vector3,
	offset: Vector3?
)
	local filter: { Instance } = { character }
	for _, other in players:GetPlayers() do
		local model = other.Character
		if model and model ~= character then
			for _, child in model:GetChildren() do
				if child:IsA("Accessory") or child:IsA("Tool") or child.Name == "HumanoidRootPart" then
					table.insert(filter, child)
				end
			end
		end
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = filter
	if offset and workspace:Raycast(root.Position, offset, params) then
		return
	end
	local delay = if offset and stepSeconds > 0 then history.delay(ping[player] or 0, cfg.MaxRewindSeconds) else 0
	local liveFilter = filter
	if delay > 0 then
		filter = table.clone(liveFilter)
		for model in tracks do
			table.insert(filter, model)
		end
		params.FilterDescendantsInstances = filter
	end
	local shot: Shot = {
		series = if run:IsStudio() then training.fire(root) else nil,
		counted = false,
		heard = {},
		tracer = events.fire(player, character, rifle.Id, rifle.TracerEvery, origin, direction),
		rewindAt = if delay > 0 then clock - delay else nil,
		ignored = { [character] = true },
		player = player,
		root = root,
		weapon = rifle,
		origin = origin,
		direction = direction,
		params = params,
		filter = filter,
		power = rifle.Ballistics.Penetration,
		passed = 0,
		age = 0,
		meters = 0,
		position = origin,
	}
	local firstExtra = #filter + 1
	if not advance(shot, 0) then
		return
	end
	-- Догоняем серверное время, затем продолжаем обычную симуляцию.
	if delay > 0 then
		while delay - shot.age > 1e-7 do
			if not advance(shot, math.min(stepSeconds, delay - shot.age)) then
				return
			end
		end
		for i = firstExtra, #filter do
			table.insert(liveFilter, filter[i])
		end
		shot.filter = liveFilter
		params.FilterDescendantsInstances = liveFilter
		shot.rewindAt = nil
	end
	table.insert(active, shot)
end

if run:IsStudio() and game:GetService("StudioTestService"):GetTestArgs() == "CirrusBallistics" then
	Combat.testLaunch = launch
end

function Combat.shoot(player: Player, character: Model, root: BasePart)
	local rifle = loadout[Slots.kind(root)]
	local view = player:GetCameraState().CFrame
	local direction = view.LookVector
	local offset = view.Position - root.Position
	-- Камера приходит со вводом. Не принимаем произвольную точку за стеной.
	if not (math.abs(direction.Magnitude - 1) < 0.01 and offset.Magnitude <= 4) then
		return
	end
	-- GetCameraState уже включает поворот от предыдущих выстрелов и ввод игрока.
	-- Текущая пуля получает только серверный разброс, без повторной отдачи.
	local rng = Random.new(player.UserId + character:GetAttribute("TestShots") * 104729)
	local angle = rng:NextNumber(0, 2 * math.pi)
	local radius = math.tan(math.rad(root:GetAttribute("ShotSpread"))) * math.sqrt(rng:NextNumber())
	direction = (direction + radius * (view.RightVector * math.cos(angle) + view.UpVector * math.sin(angle))).Unit
	launch(player, character, root, rifle, view.Position, direction, offset)
end

function Combat.start()
	local targets: { Instance } = {}
	if run:IsStudio() then
		-- Сетевые уведомления отправляем только после шага симуляции.
		local event = Instance.new("RemoteEvent")
		event.Name = "StudioShot"
		event.Parent = shared
		run.PostSimulation:Connect(function()
			for _, shot in pending do
				if shot.player.Parent == players then
					event:FireClient(shot.player, shot.origin, shot.endpoint, shot.hit)
				end
			end
			table.clear(pending)
		end)
		task.spawn(function()
			local range = workspace:WaitForChild("CirrusShootingRange", 15)
			if range then
				training.connect(range)
				for _, model in range:GetChildren() do
					if model:GetAttribute("RangeTarget") then
						table.insert(targets, model)
					end
				end
			end
		end)
	end
	run:BindToSimulation(function(dt)
		clock += dt
		stepSeconds = dt
		for model in tracks do
			if not players:GetPlayerFromCharacter(model) then
				tracks[model] = nil
			end
		end
		for _, p in players:GetPlayers() do
			local model = p.Character
			local root = model and model:FindFirstChild("HumanoidRootPart")
			if model and root and root:IsA("BasePart") and (root:GetAttribute("Health") or cfg.MaxHealth) > 0 then
				history.capture(
					tracks,
					model,
					root.Position,
					clock,
					cfg.MaxRewindSeconds,
					cfg.TeleportStuds,
					damage.zone,
					loadout[1].Damage
				)
			elseif model then
				tracks[model] = nil
			end
		end
		for i = #active, 1, -1 do
			if not advance(active[i], dt) then
				active[i] = active[#active]
				table.remove(active)
			end
		end
		for _, target in targets do
			tickHealth(target, dt, true)
		end
		for _, p in players:GetPlayers() do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				tickHealth(root, dt, false)
			end
		end
	end)
	-- Humanoid принимает итоговое здоровье вне предсказываемого шага.
	players.PlayerRemoving:Connect(function(p)
		ping[p] = nil
	end)
	run.PostSimulation:Connect(function()
		for _, p in players:GetPlayers() do
			ping[p] = p:GetNetworkPing()
			local model = p.Character
			local root = model and model:FindFirstChild("HumanoidRootPart")
			local h = model and model:FindFirstChildOfClass("Humanoid")
			local hp = root and root:GetAttribute("Health")
			if h and hp and h.Health > 0 then
				if h.MaxHealth ~= cfg.MaxHealth then
					h.MaxHealth = cfg.MaxHealth
				end
				if math.abs(h.Health - hp) > 0.001 then
					h.Health = hp
				end
			end
		end
	end)
end

return Combat
