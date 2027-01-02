--!strict
local Slots = require(game:GetService("ReplicatedStorage").Shared.Weapons.Slots)
-- Поворот после штатной камеры: её следующий шаг уже видит последний толчок.
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local loadout = require(shared.Weapons.Loadout)
local activeSlot = 1
local accuracy = require(shared.Weapons.Accuracy)
local Recoil = {}
local owner: BasePart? = nil
local lastShot, firstShot = 0, 0
local applied, remaining = Vector2.zero, Vector2.zero
local lastView: Vector2? = nil
local recovering = false
local progress = 0

local function angles(frame: CFrame): Vector2
	local pitch, yaw = frame:ToOrientation()
	return Vector2.new(-math.deg(yaw), math.deg(pitch))
end

function Recoil.apply(camera: Camera, root: BasePart, shots: number, dt: number)
	local slot = root:GetAttribute("WeaponSlot") or 1
	local cfg = loadout[Slots.kind(root)].Accuracy
	if root ~= owner or slot ~= activeSlot then
		activeSlot = slot
		owner = root
		lastShot, firstShot = 0, 0
		lastView = nil
		applied, remaining = Vector2.zero, Vector2.zero
		recovering, progress = false, 0
	end
	local frame = camera.CFrame
	local current = angles(frame)
	if lastView and remaining ~= Vector2.zero then
		local delta = current - lastView
		remaining = Vector2.new(
			accuracy.compensate(remaining.X, (delta.X + 180) % 360 - 180),
			accuracy.compensate(remaining.Y, delta.Y)
		)
	end
	local correction = Vector2.zero
	local count = root:GetAttribute("Burst") or 0
	-- Сумма за очередь сохраняет толчки при нескольких шагах за кадр.
	-- Повторно предсказанный выстрел не дёргает камеру дважды.
	if shots > lastShot and count > 0 then
		local first = shots - count + 1
		if first ~= firstShot then
			firstShot = first
			applied, remaining = Vector2.zero, Vector2.zero
		end
		local total = root:GetAttribute("BurstKick") or Vector2.zero
		correction = total - applied
		applied, lastShot = total, shots
		recovering, progress = false, 0
	elseif remaining ~= Vector2.zero and (root:GetAttribute("ShotAge") or 0) >= cfg.ResetDelay then
		if not recovering then
			recovering = true
			remaining *= accuracy.fraction(cfg, count)
		end
		local nextProgress = math.min(1, progress + dt / cfg.RecoveryTime)
		local ratio = (1 - nextProgress) / (1 - progress)
		correction = -remaining * (1 - ratio * ratio)
		progress = nextProgress
	end
	if correction ~= Vector2.zero then
		local y = math.clamp(current.Y + correction.Y, -80, 80) - current.Y
		local x = correction.X
		camera.CFrame = CFrame.new(frame.Position)
			* CFrame.Angles(0, -math.rad(x), 0)
			* frame.Rotation
			* CFrame.Angles(math.rad(y), 0, 0)
		remaining = if progress >= 1 then Vector2.zero else remaining + Vector2.new(x, y)
	end
	lastView = angles(camera.CFrame)
end

return Recoil
