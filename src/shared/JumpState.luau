--!strict
local cfg = require(script.Parent.Config.MovementConfig)
local JumpState = {}

-- Инерция и время на земле восстанавливаются вместе с предсказанным движением.
function JumpState.update(
	c: Model,
	dt: number,
	grounded: boolean,
	pressed: boolean,
	allowed: boolean,
	moving: boolean
): (boolean, boolean, number, boolean)
	local flying = c:GetAttribute("JumpActive") == true
	local carry = c:GetAttribute("HopCarry") or 1
	local standing = c:GetAttribute("StandingJump") == true
	local onGround = c:GetAttribute("GroundTime") or cfg.HopRecovery
	local buffer = math.max(0, (c:GetAttribute("LeapBuffer") or 0) - dt)
	if not allowed then
		buffer = 0
	elseif pressed then
		buffer = cfg.JumpBuffer
	end
	if grounded then
		onGround = if flying then 0 else math.min(cfg.HopRecovery, onGround + dt)
		flying = false
		if onGround > cfg.HopWindow then
			carry = math.min(1, carry + dt * (1 - cfg.HopFloor) / (cfg.HopRecovery - cfg.HopWindow))
		end
		if onGround >= cfg.HopRecovery - 1e-6 then
			carry = 1
			standing = false
		end
	else
		onGround = 0
	end
	local pause = if standing and not moving then cfg.StandingRecovery else 0
	local launch = grounded and buffer > 0 and onGround + 1e-6 >= pause
	local retained = carry
	local rebound = launch and moving and not standing and onGround <= cfg.HopWindow and carry < 1
	if launch then
		standing = not moving
		if moving then
			carry = math.max(cfg.HopFloor, carry - cfg.HopLoss)
		end
		buffer = 0
		flying = true
		onGround = 0
	end
	c:SetAttribute("StandingJump", standing)
	c:SetAttribute("HopCarry", carry)
	c:SetAttribute("GroundTime", onGround)
	c:SetAttribute("LeapBuffer", buffer)
	c:SetAttribute("JumpActive", flying)
	return launch, flying, retained, rebound
end
return JumpState
