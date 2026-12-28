--!strict
local cfg = require(script.Parent.Config.MovementConfig)
local JumpState = {}

-- Счётчики на персонаже переживают пересчёт предсказанного движения.
function JumpState.update(
	c: Model,
	dt: number,
	grounded: boolean,
	pressed: boolean,
	allowed: boolean,
	moving: boolean
): (boolean, boolean)
	local flying = c:GetAttribute("JumpActive") == true
	local count = c:GetAttribute("JumpChain") or 0
	local standing = c:GetAttribute("StandingJump") == true
	local onGround = c:GetAttribute("GroundTime") or cfg.JumpChainReset
	local buffer = math.max(0, (c:GetAttribute("LeapBuffer") or 0) - dt)
	if not allowed then
		buffer = 0
	elseif pressed then
		buffer = cfg.JumpBuffer
	end
	if grounded then
		onGround = if flying then 0 else math.min(cfg.JumpChainReset, onGround + dt)
		flying = false
		if onGround >= cfg.JumpChainReset - 1e-6 then
			count = 0
			standing = false
		end
	else
		onGround = 0
	end
	local pause = if count >= cfg.JumpChainLimit
		then cfg.JumpChainReset
		elseif standing and not moving then cfg.StandingRecovery
		else 0
	local launch = grounded and buffer > 0 and onGround + 1e-6 >= pause
	if launch then
		standing = not moving
		if moving then
			count += 1
		end
		buffer = 0
		flying = true
		onGround = 0
	end
	c:SetAttribute("StandingJump", standing)
	c:SetAttribute("JumpChain", count)
	c:SetAttribute("GroundTime", onGround)
	c:SetAttribute("LeapBuffer", buffer)
	c:SetAttribute("JumpActive", flying)
	return launch, flying
end
return JumpState
