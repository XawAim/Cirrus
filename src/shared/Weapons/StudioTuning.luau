--!strict
-- Только Studio. Сервер публикует полный набор отличий от исходных конфигов.
-- Версия защищает от устаревшего ответа при подключении во время правки.
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning(), "Настройка доступна только в Studio Play")
local storage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local rules = require(script.Parent:WaitForChild("TuningRules"))
local config = script.Parent.Parent:WaitForChild("Config")
local defaults = table.freeze({
	rules.studioDefaults(require(config:WaitForChild("M4A1"))),
	rules.studioDefaults(require(config:WaitForChild("M19"))),
})
local limits = table.freeze({ rules.schema(defaults[1]), rules.schema(defaults[2]) })
local current = table.clone(defaults)
local changed = Instance.new("BindableEvent")
local tuning = { limits = limits, changed = changed.Event, loadout = current }
local name = "StudioWeaponTuning"
local remote: RemoteFunction
local updates: RemoteEvent
local revision = 0
local ammo = { 0, 0 }
local patches: { rules.Patch } = { {}, {} }

local function validSlot(slot: any): boolean
	return slot == 1 or slot == 2
end

local function publish(slot: number, patch: any, reset: boolean): (boolean, string?)
	local nextConfig, reason = rules.apply(if reset then defaults[slot] else current[slot], limits[slot], patch)
	if not nextConfig then
		return false, reason
	end
	local diff = if reset then {} else table.clone(patches[slot])
	for key, value in patch do
		diff[key] = value
	end
	local previous = current[slot]
	if previous.MagazineSize ~= nextConfig.MagazineSize or previous.StartingReserve ~= nextConfig.StartingReserve then
		ammo[slot] += 1
	end
	patches[slot] = diff
	current[slot] = nextConfig
	revision += 1
	updates:FireAllClients(revision, patches, ammo)
	changed:Fire(revision)
	return true, nil
end

local function receive(version: number, snapshot: { rules.Patch }, ammoVersions: { number })
	if version <= revision then
		return
	end
	local nextConfigs = table.clone(defaults)
	for slot, base in defaults do
		local updated, reason = rules.apply(base, limits[slot], snapshot[slot])
		assert(updated, reason)
		nextConfigs[slot] = updated
	end
	current[1], current[2] = nextConfigs[1], nextConfigs[2]
	revision, ammo = version, ammoVersions
	changed:Fire(revision)
end

-- Создаёт канал только серверный скрипт, а не повторный require из Studio.
function tuning.startServer()
	assert(run:IsServer(), "Server only")
	if storage:FindFirstChild(name) then
		return
	end
	remote = Instance.new("RemoteFunction")
	remote.Name = name
	updates = Instance.new("RemoteEvent")
	updates.Name = "Updates"
	updates.Parent = remote
	local last: { [Player]: number } = {}
	local reads: { [Player]: number } = {}
	players.PlayerRemoving:Connect(function(player)
		last[player] = nil
		reads[player] = nil
	end)
	remote.OnServerInvoke = function(player: Player, slot: any, patch: any, reset: any)
		local now = os.clock()
		local reading = slot == nil and patch == nil and reset == nil
		local times = if reading then reads else last
		if player.Parent ~= players or now - (times[player] or -math.huge) < 0.05 then
			return false, "Слишком частые запросы"
		end
		times[player] = now
		if reading then
			return revision, patches, ammo
		end
		if
			not validSlot(slot)
			or type(reset) ~= "boolean"
			or type(patch) ~= "table"
			or (reset and next(patch) ~= nil)
		then
			return false, "Неверный запрос"
		end
		return publish(slot, patch, reset)
	end
	remote.Parent = storage
end

if run:IsClient() then
	remote = storage:WaitForChild(name) :: RemoteFunction
	updates = remote:WaitForChild("Updates") :: RemoteEvent
	updates.OnClientEvent:Connect(receive)
	local version, snapshot, versions = remote:InvokeServer()
	if type(version) == "number" then
		receive(version, snapshot, versions)
	end
end

-- Вызывать вне симуляции. Для отрисовки подтверждённых данных слушать changed.
function tuning.apply(slot: number, patch: rules.Patch): (boolean, string?)
	assert(run:IsClient())
	return remote:InvokeServer(slot, patch, false)
end

function tuning.reset(slot: number): (boolean, string?)
	assert(run:IsClient())
	return remote:InvokeServer(slot, {}, true)
end

-- При смене ёмкости или запаса перевыдаём только этот слот при его активации.
function tuning.syncAmmo(root: BasePart, slot: number, humanoid: Humanoid)
	local version = ammo[slot]
	if version == 0 then
		return
	end
	local key = if slot == 1 then "TuningAmmo1" else "TuningAmmo2"
	if (humanoid:GetAttribute(key) or 0) >= version then
		return
	end
	humanoid:SetAttribute(key, version)
	root:SetAttribute("Magazine", current[slot].MagazineSize)
	root:SetAttribute("Reserve", current[slot].StartingReserve)
	root:SetAttribute("ReloadLeft", 0)
	root:SetAttribute("ReloadStage", "Ready")
	root:SetAttribute("NeedsBolt", false)
	root:SetAttribute("AutoReloadPaused", false)
end
return table.freeze(tuning)
