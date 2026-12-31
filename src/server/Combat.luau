--!strict
-- Вызов только из серверной симуляции после списания патрона.
local players = game:GetService("Players")
local run = game:GetService("RunService")
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config.Combat)
local loadout = require(shared.Weapons.Loadout)
local damage = require(shared.Weapons.Damage)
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

local function apply(root: BasePart, target: Instance, zone: string, meters: number, dummy: boolean)
	local hp = target:GetAttribute("Health") or cfg.MaxHealth
	local amount = damage.calculate(loadout[root:GetAttribute("WeaponSlot") or 1], zone, meters)
	if hp <= 0 or amount == 0 then
		return
	end
	local remaining = math.max(0, hp - amount)
	target:SetAttribute("Health", remaining)
	target:SetAttribute("AfterHit", remaining)
	target:SetAttribute("SinceDamage", 0)
	root:SetAttribute("HitZone", zone)
	root:SetAttribute("HitDamage", if dummy then amount else 0)
	root:SetAttribute("HitHp", if dummy then math.ceil(remaining) else -1)
	root:SetAttribute("HitKill", remaining == 0)
	root:SetAttribute("HitCount", (root:GetAttribute("HitCount") or 0) + 1)
end

function Combat.shoot(player: Player, character: Model, root: BasePart)
	local rifle = loadout[root:GetAttribute("WeaponSlot") or 1]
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
	if workspace:Raycast(root.Position, offset, params) then
		return
	end
	local ray = direction * (rifle.Ballistics.MaxMeters / cfg.MetersPerStud)
	local hit = workspace:Raycast(view.Position, ray, params)
	if run:IsStudio() then
		table.insert(pending, {
			player = player,
			origin = view.Position,
			endpoint = if hit then hit.Position else view.Position + ray,
			hit = hit ~= nil,
		})
	end
	if not hit then
		return
	end
	local model = hit.Instance.Parent
	if not model or not model:IsA("Model") then
		return
	end
	local zone = damage.zone(hit.Instance.Name)
	local meters = hit.Distance * cfg.MetersPerStud
	if run:IsStudio() and model:GetAttribute("RangeTarget") then
		apply(root, model, zone, meters, true)
	elseif players:GetPlayerFromCharacter(model) and not model:FindFirstChildOfClass("ForceField") then
		local victim = model:FindFirstChild("HumanoidRootPart")
		local h = model:FindFirstChildOfClass("Humanoid")
		if victim and victim:IsA("BasePart") and h and h.Health > 0 then
			apply(root, victim, zone, meters, false)
		end
	end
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
				for _, model in range:GetChildren() do
					if model:GetAttribute("RangeTarget") then
						table.insert(targets, model)
					end
				end
			end
		end)
	end
	run:BindToSimulation(function(dt)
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
	run.PostSimulation:Connect(function()
		for _, p in players:GetPlayers() do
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
