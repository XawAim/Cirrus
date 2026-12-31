--!strict
-- Только для StudioTestService:ExecuteMultiplayerTestAsync(2, "CirrusReloadStages").
local run = game:GetService("RunService")
if not run:IsStudio() then
	return
end
local player = game:GetService("Players").LocalPlayer
local storage = game:GetService("ReplicatedStorage")
local started = false

local function test(slot: number, event: RemoteEvent)
	local boltConfirmed = false
	local confirmed: { [string]: boolean } = {}
	event.OnClientEvent:Connect(function(marker: string, down: boolean?)
		if marker == "Bolt" then
			boltConfirmed = true
		elseif down ~= nil then
			confirmed[marker] = down
		end
	end)
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:WaitForChild("HumanoidRootPart")
	local context = player:WaitForChild("PlayContext")
	local function bind(action: Instance)
		local input = Instance.new("InputBinding")
		input.Type = Enum.InputBindingType.Scriptable
		input.Parent = action
		return input
	end
	local move = bind(player:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
	local fire, reload = bind(context:WaitForChild("Fire")), bind(context:WaitForChild("Reload"))
	local sprint = bind(context:WaitForChild("Sprint"))
	local selectSlot = { bind(context:WaitForChild("Primary")), bind(context:WaitForChild("Secondary")) }
	local function waitFor(label: string, condition: () -> boolean)
		local deadline = os.clock() + 6
		while not condition() do
			if os.clock() >= deadline then
				error(
					`timeout {label}: slot={root:GetAttribute("WeaponSlot")} equip={root:GetAttribute("EquipLeft")} stance={character:GetAttribute(
						"MovementStance"
					)} stage={root:GetAttribute("ReloadStage")}`
				)
			end
			task.wait()
		end
	end
	-- Как у Move, поддерживаем одно и то же состояние Scriptable до подтверждения.
	-- Переходы true/false считаются на сервере: лишнее нажатие провалит тест.
	local function edge(action: InputBinding, down: boolean, second: InputBinding?)
		local name = (action.Parent :: Instance).Name
		local other = if second then (second.Parent :: Instance).Name else nil
		waitFor(`server {name}={down}`, function()
			if confirmed[name] == down and (not other or confirmed[other] == down) then
				return true
			end
			action:Fire(down)
			if second then
				second:Fire(down)
			end
			return false
		end)
	end
	local function tap(action: InputBinding, second: InputBinding?)
		edge(action, true, second)
		edge(action, false, second)
	end
	local function left(): number
		return root:GetAttribute("ReloadLeft") or 0
	end
	local function stage(): string
		return root:GetAttribute("ReloadStage") or "Ready"
	end
	local function stance(): string
		return character:GetAttribute("MovementStance") or "Walk"
	end
	local function ammo(mag: number, reserve: number)
		assert(
			root:GetAttribute("Magazine") == mag and root:GetAttribute("Reserve") == reserve,
			`expected {mag}/{reserve} at {stage()}`
		)
	end
	local function switch(to: number)
		tap(selectSlot[to])
		waitFor(`draw {to}`, function()
			return (root:GetAttribute("WeaponSlot") or 1) == to and root:GetAttribute("EquipLeft") == 0
		end)
	end
	local tuning = require(storage:WaitForChild("Shared"):WaitForChild("Weapons"):WaitForChild("StudioTuning"))
	-- Оба клиента меняют только свой ствол. В каждом магазине по два патрона.
	assert(
		tuning.apply(slot, {
			MagazineSize = 2,
			StartingReserve = 3,
			["ReloadMs.MagOut"] = 2000,
			["ReloadMs.MagIn"] = 2000,
			["ReloadMs.EmptyMagOut"] = 2000,
			["ReloadMs.EmptyMagIn"] = 2000,
			["ReloadMs.Bolt"] = 2000,
		}),
		"test tuning"
	)
	if slot == 2 then
		switch(2)
	end
	waitFor("ammo", function()
		return root:GetAttribute("Magazine") == 2
	end)
	if slot == 1 then
		tap(bind(context:WaitForChild("FireMode")))
		waitFor("semi", function()
			return root:GetAttribute("FireMode") == 2
		end)
	end
	local moving = false
	local drive = run.Heartbeat:Connect(function()
		if moving then
			move:Fire(Vector2.new(0, 1))
		end
	end)
	local function startRun()
		moving = true
		task.wait(0.1)
		tap(sprint)
		waitFor("Sprint", function()
			return stance() == "Sprint"
		end)
	end
	local function checkLock(marker: string)
		waitFor(marker, function()
			return stage() == marker and left() > 0
		end)
		local before = left()
		tap(sprint, reload)
		assert(stance() == "Sprint" and stage() == marker and left() > 0 and left() < before, `lock {marker}`)
	end
	local function checkUnlock()
		tap(sprint)
		waitFor("TacSprint", function()
			return stance() == "TacSprint"
		end)
		moving = false
		move:Fire(Vector2.zero)
		waitFor("Walk", function()
			return stance() == "Walk"
		end)
	end
	local function checkFireKeepsReload()
		local marker, before = stage(), left()
		local shots = character:GetAttribute("TestShots")
		edge(fire, true)
		task.wait(0.15)
		edge(fire, false)
		tap(fire)
		-- Под задержкой стадия может успеть завершиться, но таймер не останавливается.
		assert(left() > 0 and left() < before, `fire interrupted {marker}`)
		assert(character:GetAttribute("TestShots") == shots, `shot during reload at {marker}`)
	end
	tap(fire)
	ammo(1, 3)
	tap(reload)
	tap(fire)
	assert(left() == 0 and stage() == "Ready", "loaded reload must still cancel")
	ammo(1, 3)
	tap(reload)
	startRun()
	checkLock("Ready")
	checkLock("MagOut")
	ammo(0, 4)
	checkFireKeepsReload()
	moving = false
	move:Fire(Vector2.zero)
	switch(3 - slot)
	switch(slot)
	assert(left() == 0 and stage() == "MagOut", "switch lost marker")
	ammo(0, 4)
	tap(reload)
	startRun()
	waitFor("manual finish", function()
		return left() == 0
	end)
	ammo(2, 2)
	checkUnlock()
	tap(fire)
	tap(fire)
	waitFor("automatic start", function()
		return left() > 0
	end)
	startRun()
	checkLock("Ready")
	checkFireKeepsReload()
	checkLock("MagOut")
	checkFireKeepsReload()
	checkLock("MagIn")
	ammo(2, 0)
	checkFireKeepsReload()
	-- Fire не прерывает и взведение затвора после пустого магазина.
	-- Проверяем выстрел после подтверждения завершения на сервере.
	waitFor("confirmed bolt", function()
		return boltConfirmed and left() == 0 and stage() == "Ready"
	end)
	assert(stage() == "Ready" and not root:GetAttribute("NeedsBolt"), "bolt not completed")
	checkUnlock()
	tap(fire)
	ammo(1, 0)
	drive:Disconnect()
end

local function start()
	local slot = player:GetAttribute("ReloadTestSlot")
	if started or not slot then
		return
	end
	started = true
	local event = storage:WaitForChild("ReloadTestReport") :: RemoteEvent
	local character = player.Character or player.CharacterAdded:Wait()
	local trace = require(storage:WaitForChild("Shared"):WaitForChild("ReloadTrace"))
	local finish = trace(character, character:WaitForChild("HumanoidRootPart"))
	local ok, reason = pcall(test, slot, event)
	event:FireServer(if ok then "OK" else tostring(reason), finish())
end
player:GetAttributeChangedSignal("ReloadTestSlot"):Connect(start)
start()
