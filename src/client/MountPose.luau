--!strict
local shared = game:GetService("ReplicatedStorage").Shared
local cfg = require(shared.Config.Mount)
local mount = require(shared.Weapons.Mount)
local slots = require(shared.Weapons.Slots)
local Pose = {}

-- Знак задаёт крен вокруг направления прицеливания. Стена слева — выглядываем вправо.
function Pose.new()
	local value, from, target = Vector2.zero, Vector2.zero, Vector2.zero
	local elapsed = 0
	return function(side: string?, dt: number): Vector2
		local goal = if side == "Top"
			then Vector2.yAxis
			elseif side == "Left" then -Vector2.xAxis
			elseif side == "Right" then Vector2.xAxis
			else Vector2.zero
		if goal ~= target then
			from, target, elapsed = value, goal, 0
		end
		elapsed += dt
		local t = math.min(1, elapsed / (if side then cfg.Enter else cfg.Exit))
		value = from:Lerp(target, t * t * (3 - 2 * t))
		return value
	end
end

local advance = Pose.new()
local owner: BasePart? = nil
local height, extension, forward = 0, 0, 0
Pose.weapon = CFrame.identity
function Pose.camera(root: BasePart, frame: CFrame, dt: number, enabled: boolean): CFrame
	if root ~= owner then
		advance = Pose.new()
		owner = root
		height, extension, forward = 0, 0, 0
	end
	local side = if enabled then mount.side(root) else nil
	local weight = advance(side, dt)
	local point = root:GetAttribute("MountRest")
	if side == "Top" and point then
		local kind = slots.kind(root)
		local look = frame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local depth = math.max(0, (point - frame.Position):Dot(flat.Unit)) / math.max(0.1, flat.Magnitude)
		extension = math.clamp(depth - cfg.RestDepth[kind] + 0.08, 0, cfg.MaxReach[kind])
		forward = math.clamp(depth - cfg.RestDepth[kind] - extension + 0.08, 0, cfg.ForwardLean[kind])
		local distance = math.min(depth, cfg.RestDepth[kind] + extension + forward)
		height =
			math.clamp(point.Y - frame.Y + cfg.RestHeight[kind] * frame.UpVector.Y - distance * look.Y, -1.25, 0.55)
	end
	-- Перенос вдоль линии взгляда не смещает мушку в стороны. Крен камеры уже учтён.
	Pose.weapon = CFrame.Angles(0, 0, weight.X * (cfg.WeaponRoll - cfg.CameraRoll))
		* CFrame.new(0, 0, -extension * weight.Y)
	local offset = (Vector3.yAxis * height + frame.LookVector * forward) * weight.Y
		- frame.RightVector * weight.X * cfg.Lean
	return (frame + offset) * CFrame.Angles(0, 0, weight.X * cfg.CameraRoll)
end
return Pose
