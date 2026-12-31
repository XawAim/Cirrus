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
	event.OnClientEvent:Connect(function(marker)
		if marker == "Bolt" then
			boltConfirmed = true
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
	local function tap(action: InputBinding)
		action:Fire(true)
		task.wait(0.12)
		action:Fire(false)
		task.wait(0.1)
	end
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
		task.wait(0.2)
	end
	local tuning = require(storage:WaitForChild("Shared"):WaitForChild("Weapons"):WaitForChild("StudioTuning"))
	-- Оба клиента меняют только свой ствол. В каждом магазине по два патрона.
	assert(
		tuning.apply(slot, {
			MagazineSize = 2,
			StartingReserve = 3,
			["ReloadMs.MagOut"] = 1300,
			["ReloadMs.MagIn"] = 1300,
			["ReloadMs.EmptyMagOut"] = 1300,
			["ReloadMs.EmptyMagIn"] = 1300,
			["ReloadMs.Bolt"] = 1300,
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
		sprint:Fire(true)
		reload:Fire(true)
		task.wait(0.16)
		sprint:Fire(false)
		reload:Fire(false)
		task.wait(0.12)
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
	tap(fire)
	ammo(1, 3)
	tap(reload)
	startRun()
	checkLock("Ready")
	checkLock("MagOut")
	ammo(0, 4)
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
	checkLock("MagOut")
	checkLock("MagIn")
	ammo(2, 0)
	tap(fire)
	assert(left() == 0 and stage() == "MagIn", "cancel before bolt")
	checkUnlock()
	tap(fire)
	ammo(2, 0)
	tap(reload)
	assert(stage() == "MagIn" and left() > 0 and left() <= 1.3, "resume only bolt")
	-- Следующий Fire на сервере до Bolt считается повторной отменой.
	-- Проверяем выстрел после подтверждения, а не на границе предсказанного кадра.
	waitFor("confirmed bolt", function()
		return boltConfirmed and left() == 0 and stage() == "Ready"
	end)
	assert(stage() == "Ready" and not root:GetAttribute("NeedsBolt"), "bolt not completed")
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
	local ok, reason = pcall(test, slot, event)
	event:FireServer(if ok then "OK" else tostring(reason))
end
player:GetAttributeChangedSignal("ReloadTestSlot"):Connect(start)
start()
