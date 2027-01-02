--!strict
-- Прототип общей симуляции движения для Server Authority.
-- Один и тот же модуль запускается и на сервере, и на клиенте, и привязывает
-- расчёт движения к RunService:BindToSimulation(). Клиент предсказывает
-- движение сам, сервер считает его главным и при ошибке откатывает клиента.
--
-- Стойки, инерция, особые движения и разрешение выстрела.
-- Ввод читается из InputAction, состояние хранится в атрибуте персонажа.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local InputConfig = require(script.Parent.Config.InputConfig)
local MovementConfig = require(script.Parent.Config.MovementConfig)
local Posture = require(script.Parent.Posture)
local JumpState = require(script.Parent.JumpState)
local Contacts = require(script.Parent.MovementContacts)
local Mantle = require(script.Parent.Mantle)
local loadout = require(script.Parent.Weapons.Loadout)
local tuning = if RunService:IsStudio() and RunService:IsRunning()
	then require(script.Parent.Weapons.StudioTuning)
	else nil
local handling = require(script.Parent.Config.Handling)
local Slots = require(script.Parent.Weapons.Slots)
local Mount = require(script.Parent.Weapons.Mount)
local mountConfig = require(script.Parent.Config.Mount)
local FireControl = require(script.Parent.Weapons.FireControl)
local WeaponState = require(script.Parent.Weapons.WeaponState)
local Accuracy = require(script.Parent.Weapons.Accuracy)
local Aim = require(script.Parent.Weapons.Aim)

local Simulation = {}
local movementOptions = { "HoldCrouch", "LowExit" }
local isBound = false
type ShotHandler = (Player, Model, BasePart) -> ()
local resolveShot: ShotHandler? = nil

local function isActionPressed(context: Instance, actionName: string): boolean
	local action = context:FindFirstChild(actionName)
	if not action or not action:IsA("InputAction") then
		return false
	end
	return action:GetState() == true
end

local function pressed(c: Model, context: Instance, name: string): boolean
	local down = isActionPressed(context, name)
	local key = "Held" .. name
	local previous = c:GetAttribute(key)
	if previous ~= down then
		c:SetAttribute(key, down)
	end
	return down and not previous
end

local function updateAccuracy(root: BasePart, stance: string, aim: boolean, dt: number)
	local rifle = loadout[Slots.kind(root)]
	local cfg = rifle.Accuracy
	local ads = Aim.progress(rifle.Aim, root:GetAttribute("AimProgress") or 0, aim, stance, dt)
	local age = math.min(1, (root:GetAttribute("ShotAge") or 1) + dt)
	local bloom = Accuracy.decay(cfg, root:GetAttribute("Bloom") or 0, age, dt)
	root:SetAttribute("ShotAge", age)
	root:SetAttribute("AimProgress", ads)
	root:SetAttribute("Bloom", bloom)
end

local function recordShot(root: BasePart, stance: string, seed: number)
	local cfg = loadout[Slots.kind(root)].Accuracy
	local reset = root:GetAttribute("ShotAge") >= cfg.ResetDelay
	local index = if reset then 1 else (root:GetAttribute("Burst") or 0) + 1
	local total = if reset then Vector2.zero else root:GetAttribute("BurstKick") or Vector2.zero
	local rng = Random.new(seed)
	local x, y = Accuracy.kick(cfg, stance, index, rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
	local bloom = root:GetAttribute("Bloom")
	local angle = Accuracy.spread(cfg, stance, bloom, root:GetAttribute("AimProgress"))
	root:SetAttribute("ShotSpread", angle)
	root:SetAttribute("Bloom", math.min(1, bloom + cfg.BloomPerShot))
	root:SetAttribute("Burst", index)
	root:SetAttribute(
		"BurstKick",
		total + Vector2.new(x, y) * (if root:GetAttribute("MountAnchor") then mountConfig.Recoil else 1)
	)
	root:SetAttribute("ShotAge", 0)
end

local function stepPlayer(player: Player, dt: number)
	local character = player.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local context = player:FindFirstChild(InputConfig.ContextName)
	if not humanoid or humanoid.Health <= 0 or not context then
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or root:GetAttribute("Health") == 0 then
		return
	end
	local cfg = MovementConfig
	local stance = character:GetAttribute(cfg.StanceAttribute) or "Walk"
	local tac = character:GetAttribute("TacLeft") or cfg.TacDuration
	local rest = character:GetAttribute("Rest") or 0
	local move = humanoid.MoveDirection
	local look = player:GetCameraState().CFrame.LookVector * Vector3.new(1, 0, 1)
	local forward = if look.Magnitude > 0.001 then look.Unit else root.CFrame.LookVector
	local velocity = root.AssemblyLinearVelocity
	local flat = velocity * Vector3.new(1, 0, 1)
	local grounded, normal, supported = Contacts.floor(character, root, humanoid)
	if (character:GetAttribute("LiftTime") or 0) > 0 then
		grounded = false
	end
	local sprint = pressed(character, context, "Sprint")
	local crouch = pressed(character, context, "Crouch")
	local jump = pressed(character, context, "Leap")
	local moving = move.Magnitude > 0.05
	local prone = pressed(character, context, "Prone")
	local old = stance
	local mode = if isActionPressed(context, "AutoTacSprint")
		then 3
		elseif isActionPressed(context, "AutoSprint") then 2
		elseif isActionPressed(context, "HoldSprint") then 1
		else 0
	if mode ~= (character:GetAttribute("RunMode") or 0) then
		character:SetAttribute("RunMode", mode)
		if stance == "Sprint" or stance == "TacSprint" then
			stance = "Walk"
		end
	end
	for _, name in movementOptions do
		local enabled = isActionPressed(context, name)
		if enabled ~= (character:GetAttribute(name) == true) then
			character:SetAttribute(name, enabled)
		end
	end
	local slot = root:GetAttribute("WeaponSlot") or 1
	if humanoid:GetAttribute("FirstDraw") == nil then
		humanoid:SetAttribute("FirstDraw", true)
		root:SetAttribute("EquipLeft", handling.FirstDraw)
	elseif humanoid:GetAttribute("FirstDraw") and (root:GetAttribute("EquipLeft") or 0) <= 0 then
		humanoid:SetAttribute("FirstDraw", false)
	end
	if pressed(character, context, "ToggleWheel") then
		humanoid:SetAttribute("WheelOff", not humanoid:GetAttribute("WheelOff"))
	end
	local wheel = context:FindFirstChild("WheelSwap")
	local scroll = wheel
		and wheel:IsA("InputAction")
		and wheel:GetState() ~= 0
		and not humanoid:GetAttribute("WheelOff")
	local requested = Slots.select(
		slot,
		pressed(character, context, "Primary"),
		pressed(character, context, "Secondary"),
		pressed(character, context, "SwapWeapon") or scroll == true
	)
	local equip = math.max(0, (root:GetAttribute("EquipLeft") or 0) - dt)
	root:SetAttribute("EquipLeft", equip)
	if stance ~= "Mantle" and requested ~= slot and Slots.switch(root, loadout, requested, humanoid) then
		humanoid:SetAttribute("FirstDraw", false)
		slot = requested
		equip = root:GetAttribute("EquipLeft")
		character:SetAttribute("QueuedShot", false)
		character:SetAttribute("Aiming", false)
	end
	local kind = Slots.kind(root)
	local rifle = loadout[kind]
	if RunService:IsStudio() and pressed(character, context, "GoldPreview") and kind == 1 then
		root:SetAttribute("Gold", root:GetAttribute("Gold") == false)
	end
	if tuning then
		tuning.syncAmmo(root, kind, humanoid, slot)
	end
	local toggle = isActionPressed(context, "ToggleAim")
	local modeChanged = toggle ~= (root:GetAttribute("ToggleAim") == true)
	if modeChanged then
		root:SetAttribute("ToggleAim", toggle)
	end
	local aimTap = pressed(character, context, "Aim")
	local inspectTap = pressed(character, context, "Inspect")
	local mountTap = pressed(character, context, "Mount")
	local reloadTap = pressed(character, context, "Reload")
	local aim = Aim.intent(
		toggle,
		character:GetAttribute("Aiming") == true,
		isActionPressed(context, "Aim"),
		aimTap,
		equip > 0 or stance == "Mantle" or modeChanged
	)
	if stance == "Mantle" then
		humanoid:SetAttribute("InspectLeft", 0)
		character:SetAttribute("Aiming", false)
		updateAccuracy(root, stance, false, dt)
		Mount.clear(root)
		Mantle.step(character, root, humanoid, dt)
		return
	end
	local idle = if moving then 0 else math.min(cfg.SprintGrace, (character:GetAttribute("IdleTime") or 0) + dt)
	character:SetAttribute("IdleTime", idle)
	local slideJump = false
	local recovery = math.max(0, (character:GetAttribute("DiveRecovery") or 0) - dt)
	local drop = math.max(0, (character:GetAttribute("DropLeft") or 0) - dt)
	local modeIndex = root:GetAttribute("FireMode") or 1
	if pressed(character, context, "FireMode") and equip <= 0 and #rifle.Modes > 1 then
		modeIndex = modeIndex % #rifle.Modes + 1
		root:SetAttribute("FireMode", modeIndex)
	end
	local trigger = isActionPressed(context, "Fire")
	local tap = pressed(character, context, "Fire")
	local fire = equip <= 0 and (if rifle.Modes[modeIndex] == "Auto" then trigger else tap)
	local magazine = root:GetAttribute("Magazine") or rifle.MagazineSize
	local reserve = root:GetAttribute("Reserve") or rifle.StartingReserve
	local infinite = tuning ~= nil and rifle.InfiniteAmmo == 1
	local reload = root:GetAttribute("ReloadLeft") or 0
	if infinite and reload > 0 then
		root:SetAttribute("AutoReloadPaused", true)
		reload = 0
	end
	local stage = root:GetAttribute("ReloadStage") or "Ready"
	local autoReload = magazine == 0
		and WeaponState.wantsAutoReload(
			magazine,
			reserve,
			stage,
			root:GetAttribute("AutoReloadPaused") == true,
			isActionPressed(context, "ManualReloadOnly")
		)
	-- Только новое нажатие. Во время перезарядки сухой щелчок не воспроизводим.
	if tap and not infinite and equip <= 0 and reload <= 0 and magazine == 0 then
		humanoid:SetAttribute("DryFireCount", (humanoid:GetAttribute("DryFireCount") or 0) + 1)
	end
	local cooldown = character:GetAttribute("FireDelay") or 0
	local pending = character:GetAttribute("QueuedShot") == true
	local sprintDelay = math.max(0, (root:GetAttribute("SprintFireLeft") or 0) - dt)
	if equip > 0 then
		sprintDelay = 0
	end
	if
		(aim or (fire and reload <= 0 and (infinite or (stage == "Ready" and magazine > 0))))
		and (stance == "Sprint" or stance == "TacSprint")
	then
		local delayMs = if stance == "Sprint" then rifle.SprintToFireMs.Sprint else rifle.SprintToFireMs.TacSprint
		sprintDelay = delayMs / 1000
		stance = "Walk"
	end
	-- Короткое нажатие после начала ADS из спринта ждёт только остаток задержки.
	if sprintDelay > 1e-6 then
		cooldown = math.max(cooldown, sprintDelay + dt)
		pending = pending or fire
	end
	root:SetAttribute("SprintFireLeft", sprintDelay)
	local boost = math.max(0, (character:GetAttribute("Boost") or 0) - dt)
	local timer = (character:GetAttribute("MoveTime") or 0) + dt
	local direction = character:GetAttribute("LockedDir") or Vector3.zero
	local restore = math.max(0, (character:GetAttribute("SlideRestore") or 0) - dt)
	local previous = character:GetAttribute("Momentum") or flat
	local wall = if stance == "Slide"
			or stance == "Dive"
			or drop > 0
			or not grounded
		then Contacts.wall(character, root, previous, dt)
		else nil
	if wall and drop > 0 then
		drop = 0
	end
	if stance == "Slide" then
		local resume = if moving and not (aim or fire or pending)
			then character:GetAttribute("BeforeSlide") or "Sprint"
			else "Walk"
		if wall then
			stance = "Crouch"
			boost = 0
		elseif not supported and timer > cfg.SlideHipTime then
			stance = "Walk"
			jump = false
		elseif prone then
			stance = "Prone"
			drop = cfg.SlideDropTime
			character:SetAttribute("DropHip", humanoid.HipHeight)
			character:SetAttribute("DropSpeed", math.min(flat.Magnitude, cfg.SlideStart))
		elseif jump and supported then
			stance = resume
			slideJump = true
			grounded = true
		elseif crouch and timer + 1e-6 >= cfg.CancelAfter then
			stance = if resume ~= "Walk" then "TacSprint" else "Walk"
			boost = cfg.BoostTime
		elseif timer >= cfg.SlideDuration then
			stance = if cfg.StandAfterSlide and not character:GetAttribute("LowExit") then resume else "Crouch"
		end
	elseif stance == "Dive" then
		if wall then
			direction = Vector3.zero
		end
		if grounded and timer > 0.12 then
			stance = "Prone"
			recovery = cfg.DiveRecovery
		end
	elseif stance == "Prone" and (recovery > 1e-6 or drop > 1e-6) then
		-- Нажатия уже прочитаны: после блокировки потребуется новое нажатие.
		jump = false
	elseif stance == "Prone" and jump and grounded then
		stance = "Walk"
		jump = false
	elseif grounded then
		if
			jump
			and forward:Dot(move) > 0.65
			and (stance == "Walk" or stance == "Sprint" or stance == "TacSprint")
			and not (aim or fire or pending)
			and Mantle.start(character, root, forward)
		then
			if reload > 0 then
				root:SetAttribute("ReloadLeft", 0)
				root:SetAttribute("AutoReloadPaused", true)
			end
			character:SetAttribute("Aiming", false)
			Mount.clear(root)
			Mantle.step(character, root, humanoid, dt)
			return
		end
		if stance == "Crouch" and character:GetAttribute("HoldCrouch") and not isActionPressed(context, "Crouch") then
			stance = "Walk"
		end
		if mode == 1 and not isActionPressed(context, "Sprint") and (stance == "Sprint" or stance == "TacSprint") then
			stance = "Walk"
		end
		if idle >= cfg.SprintGrace and (stance == "Sprint" or stance == "TacSprint") then
			stance = "Walk"
		end
		local canTac = tac > 0 and reload <= 0
		if
			moving
			and not (aim or fire or pending)
			and mode >= 2
			and cooldown <= 0
			and (stance == "Walk" or (stance == "Sprint" and mode == 3 and canTac))
		then
			stance = if mode == 3 and canTac then "TacSprint" else "Sprint"
		elseif sprint and moving and not (aim or fire or pending) then
			stance = if stance == "Sprint" and canTac
				then "TacSprint"
				elseif stance == "TacSprint" then stance
				else "Sprint"
		end
		local running = stance == "Sprint" or stance == "TacSprint"
		local dot = forward:Dot(move)
		if prone and running and moving then
			stance = "Dive"
			direction = move.Unit
			velocity = Vector3.yAxis
				* (cfg.DiveUp + math.max(0, -direction:Dot(normal) * cfg.DiveSpeed / math.max(0.6, normal.Y)))
			character:SetAttribute(
				"Landing",
				if dot < -0.65
					then "Back"
					elseif dot > 0.65 then "Front"
					elseif forward:Cross(move).Y > 0 then "Left"
					else "Right"
			)
		elseif prone then
			stance = if stance == "Prone" then "Walk" else "Prone"
		elseif crouch and running and dot >= 0.68 and flat:Dot(forward) > 1 then
			character:SetAttribute("BeforeSlide", stance)
			boost = 0
			stance = "Slide"
			direction = move.Unit
			if restore <= 1e-6 then
				tac = cfg.TacDuration
				restore = cfg.SlideRestoreCooldown
			end
		elseif crouch and not running then
			stance = if stance == "Crouch" then "Walk" else "Crouch"
		end
	end
	character:SetAttribute("SlideRestore", restore)
	character:SetAttribute("DiveRecovery", recovery)
	character:SetAttribute("DropLeft", drop)
	stance = Posture.apply(character, humanoid, root, old, stance, dt)
	if reload > 0 and stance == "TacSprint" then
		-- Выход из слайда тоже может запросить TacSprint.
		stance = "Sprint"
		boost = 0
	end
	local allowed = stance == "Walk" or stance == "Sprint" or stance == "TacSprint"
	local launch, airborne, carry, rebound =
		JumpState.update(character, dt, grounded, jump, allowed, moving or slideJump)
	Mount.step(
		character,
		root,
		player:GetCameraState().CFrame,
		mountTap,
		aim
			and equip <= 0
			and reload <= 0
			and grounded
			and not launch
			and not moving
			and stance == old
			and (stance == "Walk" or stance == "Crouch" or stance == "Prone")
	)
	if equip > 0 then
		fire, pending = false, false
	elseif not infinite and (reload > 0 or reloadTap or autoReload) then
		local state: WeaponState.ReloadState = {
			Definition = rifle,
			Magazine = magazine,
			Reserve = reserve,
			Stage = stage,
			NeedsBolt = root:GetAttribute("NeedsBolt") == true,
			Reloading = reload > 0,
		}
		if state.Reloading then
			local cancelForFire = tap and WeaponState.canCancelReloadForFire(state)
			if not cancelForFire and WeaponState.canContinueReload(stance) then
				reload = WeaponState.tickReload(
					state,
					reload,
					dt,
					humanoid:GetAttribute("AfterMagOut"),
					humanoid:GetAttribute("AfterMagIn")
				)
			else
				WeaponState.cancelReload(state)
				root:SetAttribute("AutoReloadPaused", true)
				fire, pending = false, false
				reload = 0
			end
		elseif WeaponState.beginReload(state, stance, not grounded or launch) then
			Mount.clear(root)
			local left, afterOut, afterIn = WeaponState.reloadTiming(state, rifle.ReloadMs)
			humanoid:SetAttribute("AfterMagOut", afterOut)
			humanoid:SetAttribute("AfterMagIn", afterIn)
			root:SetAttribute("AutoReloadPaused", false)
			reload = left
		end
		magazine, reserve, stage = state.Magazine, state.Reserve, state.Stage
		root:SetAttribute("ReloadStage", stage)
		root:SetAttribute("NeedsBolt", state.NeedsBolt)
	end
	if reload > 0 or (not infinite and (stage ~= "Ready" or magazine == 0)) then
		fire, pending = false, false
	end
	local shot, delayLeft = FireControl.step(cooldown, dt, 60 / rifle.RPM, fire or pending)
	local inspection = humanoid:GetAttribute("InspectLeft") or 0
	local blocked = fire
		or trigger
		or shot
		or pending
		or aim
		or reloadTap
		or reload > 0
		or equip > 0
		or stance == "Sprint"
		or stance == "TacSprint"
		or stance == "Dive"
		or stance == "Slide"
	if blocked then
		inspection = 0
	elseif inspectTap and inspection <= 0 then
		inspection = handling.Inspect
	else
		inspection = math.max(0, inspection - dt)
	end
	humanoid:SetAttribute("InspectLeft", inspection)
	updateAccuracy(root, stance, aim, dt)
	if shot then
		if not infinite then
			magazine -= 1
		end
		local count = (character:GetAttribute("TestShots") or 0) + 1
		character:SetAttribute("TestShots", count)
		local profile = Accuracy.stance(stance, moving, not grounded or character:GetAttribute("JumpActive") == true)
		recordShot(root, profile, player.UserId + count * 7919)
		if resolveShot then
			resolveShot(player, character, root)
		end
		pending = false
	end
	root:SetAttribute("Magazine", magazine)
	root:SetAttribute("Reserve", reserve)
	root:SetAttribute("ReloadLeft", reload)
	character:SetAttribute("Aiming", aim)
	character:SetAttribute("FireDelay", delayLeft)
	character:SetAttribute("QueuedShot", pending)
	if stance ~= old then
		timer = 0
	end
	if stance ~= "Dive" and (stance ~= "Prone" or (moving and timer > 0.18)) then
		character:SetAttribute("Landing", "Front")
	end
	character:SetAttribute("MoveTime", math.min(math.max(1, cfg.SlideDuration), timer))
	character:SetAttribute("LockedDir", direction)
	character:SetAttribute("Boost", boost)
	if stance == "TacSprint" then
		tac = math.max(0, tac - dt)
		if tac == 0 then
			stance = "Sprint"
		end
	end
	rest = if grounded and not moving and flat.Magnitude < 0.25 then math.min(cfg.RestTime, rest + dt) else 0
	if rest >= cfg.RestTime then
		tac = cfg.TacDuration
	end
	local speed = (cfg.Speeds[stance] or 0) * (if stance == "TacSprint" and boost > 0 then cfg.CancelBoost else 1)
	speed *= 1 + (rifle.AimSpeed - 1) * Aim.blend(root:GetAttribute("AimProgress") or 0)
	local momentum = previous
	local incoming = momentum
	if stance == "Slide" then
		-- Плавный набор скорости из текущего бега, затем плавное торможение.
		local entry = if old == "Slide" then character:GetAttribute("SlideEntry") or cfg.SlideStart else flat.Magnitude
		if old ~= "Slide" then
			character:SetAttribute("SlideEntry", entry)
		end
		local progress = math.clamp(timer / cfg.SlideDuration, 0, 1)
		local ramp = math.min(1, progress * 8)
		local ease = progress ^ 2 * (3 - 2 * progress)
		local slope = 1 + math.clamp(normal:Dot(direction) * cfg.SlopeFactor, -0.3, 0.3)
		momentum = direction
			* (entry + (cfg.SlideStart - entry) * ramp + (cfg.SlideEnd - cfg.SlideStart) * ease)
			* slope
	elseif stance == "Dive" then
		momentum = direction * cfg.DiveSpeed
		velocity += Vector3.yAxis * ((workspace.Gravity - cfg.DiveGravity) * dt)
	elseif drop > 0 then
		local t = 1 - drop / cfg.SlideDropTime
		momentum = direction * character:GetAttribute("DropSpeed") * (1 - t) ^ 2
	elseif grounded then
		local desired = move * speed
		-- Торможение Humanoid не должно заново сбрасывать разгон на каждом шаге.
		-- Меняем направление отдельно от скорости, иначе A → D тормозит до нуля.
		local magnitude = momentum.Magnitude
		if moving then
			momentum = move.Unit
				* (magnitude + math.clamp(desired.Magnitude - magnitude, -cfg.Brake * dt, cfg.Acceleration * dt))
		elseif magnitude > 0 then
			momentum *= math.max(0, 1 - cfg.Brake * dt / magnitude)
		end
		if slideJump and launch then
			-- Подкат не даёт ускорения при отрыве, а поздний прыжок сохраняет торможение.
			local before = character:GetAttribute("BeforeSlide")
			local cap = if before == "TacSprint" then cfg.Speeds.TacSprint else cfg.Speeds.Sprint
			momentum = direction * math.clamp(flat:Dot(direction), 0, cap)
		elseif old == "Slide" and stance == "TacSprint" and boost > 0 then
			momentum = desired
		end
		if launch then
			if rebound and not slideJump and incoming.Magnitude > 0.1 then
				-- На быстром отскоке продолжаем предыдущую траекторию даже при ADS.
				local takeoff = character:GetAttribute("TakeoffSpeed") or incoming.Magnitude
				momentum = incoming.Unit * math.min(incoming.Magnitude, takeoff * carry)
			else
				momentum *= carry
			end
			character:SetAttribute("TakeoffSpeed", momentum.Magnitude / carry)
			-- Поправка на интегрирование физики в течение первого шага.
			local gravity = 8 * cfg.JumpHeight / cfg.JumpTime ^ 2
			local climb = math.max(0, -momentum:Dot(normal) / math.max(0.6, normal.Y))
			velocity = Vector3.yAxis * (4 * cfg.JumpHeight / cfg.JumpTime - gravity * dt * 0.35 + climb)
		end
	else
		local cap = math.max(3, momentum.Magnitude)
		momentum += move * cfg.AirControl * dt
		if momentum.Magnitude > cap then
			momentum = momentum.Unit * cap
		end
	end
	-- На подъёме штатный контроллер прижимает тело к склону до отрыва.
	-- На короткой фазе отрыва поддерживаем расчётную вертикальную скорость.
	local lift = character:GetAttribute("LiftTime") or 0
	if launch or (stance == "Dive" and old ~= "Dive") then
		lift = if normal.Y < 0.995 then 0.12 else 0
	elseif lift > 0 and (airborne or stance == "Dive") then
		local headroom = workspace:Raycast(root.Position, Vector3.yAxis * 2.6, Contacts.params(character))
		if not headroom then
			velocity = Vector3.yAxis * (character:GetAttribute("LiftSpeed") or velocity.Y)
		else
			lift = 0
		end
	else
		lift = 0
	end
	character:SetAttribute("LiftTime", math.max(0, lift - dt))
	if lift > 0 then
		local g = if airborne then 8 * cfg.JumpHeight / cfg.JumpTime ^ 2 else cfg.DiveGravity
		character:SetAttribute("LiftSpeed", velocity.Y - g * dt)
	end
	-- Меняем ускорение только в обычном прыжке, не трогаем общую гравитацию и нырок.
	if airborne then
		local gravity = 8 * cfg.JumpHeight / cfg.JumpTime ^ 2
		velocity += Vector3.yAxis * ((workspace.Gravity - gravity) * dt)
	end
	-- Удерживаем обе горизонтальные оси между шагами симуляции. Вертикаль
	-- остаётся у физики Roblox, поэтому ограничение не прижимает к земле.
	if wall then
		momentum -= wall * math.min(0, momentum:Dot(wall))
	end
	local lock = root:FindFirstChild("TravelLock")
	local locked = stance == "Slide" or (stance == "Dive" and direction.Magnitude > 0) or drop > 0
	if lock and lock:IsA("LinearVelocity") then
		if locked then
			lock.PlaneVelocity = Vector2.new(momentum.X, momentum.Z)
		end
		if lock.Enabled ~= locked then
			lock.Enabled = locked
		end
	end
	if locked then
		humanoid:Move(direction, false)
	end
	humanoid.WalkSpeed = momentum.Magnitude
	root.AssemblyLinearVelocity = momentum + Vector3.yAxis * velocity.Y
	character:SetAttribute("Momentum", momentum)
	character:SetAttribute(cfg.StanceAttribute, stance)
	character:SetAttribute("TacLeft", tac)
	character:SetAttribute("Rest", rest)
end

local function step(dt: number)
	if RunService:IsServer() then
		for _, player in Players:GetPlayers() do
			stepPlayer(player, dt)
		end
	else
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			stepPlayer(localPlayer, dt)
		end
	end
end

function Simulation.Initialize(onShot: ShotHandler?)
	if isBound then
		return
	end

	resolveShot = onShot
	-- BindToSimulation работает только при включённом фиксированном шаге симуляции,
	-- а он включается вместе с Workspace.AuthorityMode = Server. Свойство
	-- UseFixedSimulation скриптам не видно, поэтому пробуем привязаться и ловим ошибку.
	local ok, err = pcall(function()
		RunService:BindToSimulation(step)
	end)
	if not ok then
		warn(
			"[Cirrus] Simulation: не удалось запустить симуляцию. Включите Workspace.AuthorityMode = Server (см. docs/STAGE1_PLAN.md). Подробности: "
				.. tostring(err)
		)
		return
	end

	isBound = true
end

return Simulation
