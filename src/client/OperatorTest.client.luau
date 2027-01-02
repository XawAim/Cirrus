--!strict
if not game:GetService("RunService"):IsStudio() then
	return
end
local event = game.ReplicatedStorage:WaitForChild("OperatorCheck", 60) :: RemoteEvent?
if not event then
	return
end
local p = game.Players.LocalPlayer
local settings = require(script.Parent.ViewSettings)
local weaponModel = require(script.Parent.WeaponModel)
local config = game.ReplicatedStorage.Shared.Config
local views = { require(config.TestWeapon), require(config.M19View) }
local function bind(action: Instance)
	local b = Instance.new("InputBinding")
	b.Type = Enum.InputBindingType.Scriptable
	b.Parent = action
	return b
end
local function test(round: number): string
	local c = p.Character :: Model
	local h = c:FindFirstChildOfClass("Humanoid") :: Humanoid
	assert(
		h.RigType == Enum.HumanoidRigType.R15
			and #h:GetAccessories() == 0
			and c:GetAttribute("OperatorId") == "BlackOps",
		"avatar"
	)
	local root = c:FindFirstChild("HumanoidRootPart") :: BasePart
	local ctx = p:WaitForChild("PlayContext")
	local function press(name: string, duration: number?)
		local b = bind(ctx:WaitForChild(name))
		b:Fire(true)
		task.wait(duration or 0.12)
		b:Fire(false)
		b:Destroy()
	end
	local view = p.PlayerGui:WaitForChild("HipReticle"):WaitForChild("WeaponView") :: ViewportFrame
	local results = {}
	local maxError = 0
	local function sample(slot: number, checkGrip: boolean?)
		local body = workspace:FindFirstChild("FirstPersonBody") :: Model
		assert(body and game.Lighting.GlobalShadows, "body/shadows")
		local bodies = 0
		for _, m in workspace:GetChildren() do
			if m.Name == "FirstPersonBody" then
				bodies += 1
			end
		end
		assert(bodies == 1 and #body:GetChildren() == 11, "body copies")
		local cameraFrame = (workspace.CurrentCamera :: Camera).CFrame
		local down = CFrame.new(cameraFrame.Position) * root.CFrame.Rotation * CFrame.Angles(math.rad(-78), 0, 0)
		for _, part in body:GetChildren() do
			assert(
				part:IsA("BasePart") and part.CastShadow and not part.CanQuery and not part.CanCollide,
				"body collision"
			)
			if part.Name:match("Foot$") or part.Name == "UpperTorso" or part.Name == "Belt" then
				local point = down:PointToObjectSpace(part.Position)
				assert(
					point.Z < 0
						and math.abs(point.Y) < -point.Z * 1.73
						and math.abs(point.X) < -point.Z * 1.73
						and part.Transparency < 1,
					`body view {part.Name} {point}`
				)
			end
		end
		local kit = workspace:FindFirstChild("OperatorKit") :: Model
		assert(kit and not kit:FindFirstChild("Wrist", true), "peer kit")
		local count = 0
		for _, m in workspace:GetChildren() do
			if m.Name == "OperatorKit" then
				count += 1
			end
		end
		assert(count == 1, "duplicate kit")
		local spare = if slot == 1 then "HolsteredM19" else "SlungM4A1"
		assert(
			kit:FindFirstChild(spare) and not kit:FindFirstChild(if slot == 1 then "SlungM4A1" else "HolsteredM19"),
			spare
		)
		for _, part in kit:GetDescendants() do
			if part:IsA("BasePart") then
				assert(not part.CanQuery and not part.CanCollide, "collision")
			end
		end
		local arms = view:FindFirstChild("ViewArms") :: Model
		local left = arms:FindFirstChild("LeftLowerArm") :: Part
		if checkGrip then
			local id = if slot == 1 then "M4A1" else "M19"
			local cfg = views[slot]
			local reference = assert(weaponModel.create(id, cfg, cfg.ViewScale))
			local gun = view:FindFirstChild(id .. "_Viewmodel") :: Model
			for side, point in { Left = reference.left, Right = reference.right } do
				local forearm = arms:FindFirstChild(side .. "LowerArm") :: Part
				local grip = forearm:FindFirstChild("Grip") :: Attachment
				maxError = math.max(maxError, (grip.WorldPosition - gun:GetPivot() * point).Magnitude)
			end
			reference.model:Destroy()
			assert(maxError < 0.002, `grip {id} {maxError}`)
		end
		local glove = arms:FindFirstChild("LeftGlove") :: Part
		assert(
			glove.Color == (c:FindFirstChild("LeftHand") :: BasePart).Color
				and left.Color == (c:FindFirstChild("LeftLowerArm") :: BasePart).Color,
			"colors"
		)
		local w = arms:FindFirstChild("Wrist") :: Model
		local anchor = left:FindFirstChild("WristAccessory") :: Attachment
		assert(
			(w:GetPivot().Position - (anchor.WorldCFrame * CFrame.new(0, 0.24, 0)).Position).Magnitude < 0.002,
			"wrist"
		)
		local face = w:FindFirstChild("Glass", true) :: Part
		local camera = view.CurrentCamera :: Camera
		local pos = camera.CFrame:PointToObjectSpace(face.Position)
		local visible = math.abs(pos.Y) < -pos.Z * math.tan(math.rad(camera.FieldOfView / 2))
			and face.CFrame.ZVector:Dot(camera.CFrame.Position - face.Position) > 0
		table.insert(results, `{slot}/{math.round(camera.FieldOfView)}/{visible}`)
	end
	task.wait(1)
	sample(1)
	if round == 2 then
		return "respawn OK"
	end
	for slot = 1, 2 do
		if slot == 2 then
			press("Secondary")
			task.wait(1.5)
		end
		assert((root:GetAttribute("WeaponSlot") or 1) == slot, "slot")
		for _, fov in { 50, 100 } do
			settings.values.WeaponFov = fov
			task.wait(0.25)
			sample(slot, true)
		end
		local aim = bind(ctx:WaitForChild("Aim"))
		aim:Fire(true)
		task.wait(0.55)
		assert(c:GetAttribute("Aiming"), "aim")
		sample(slot, true)
		aim:Fire(false)
		aim:Destroy()
		task.wait(0.4)
		press("Inspect")
		task.wait(0.25)
		assert((h:GetAttribute("InspectLeft") or 0) > 0, "inspect")
		sample(slot)
		task.wait(2)
		press("Fire")
		task.wait(0.3)
		press("Reload")
		task.wait(0.4)
		assert((root:GetAttribute("ReloadLeft") or 0) > 0, "reload")
		sample(slot)
		task.wait(3)
		press("Crouch")
		task.wait(0.4)
		table.insert(results, tostring(c:GetAttribute("MovementStance")))
		sample(slot, true)
		press("Crouch")
		task.wait(0.45)
	end
	local move = bind(p:WaitForChild("InputContexts"):WaitForChild("CharacterContext"):WaitForChild("MoveAction"))
	move:Fire(Vector2.new(0, 1))
	task.wait(0.3)
	press("Sprint")
	task.wait(0.5)
	table.insert(results, tostring(c:GetAttribute("MovementStance")))
	sample(2)
	press("Crouch")
	task.wait(0.14)
	table.insert(results, tostring(c:GetAttribute("MovementStance")))
	sample(2)
	move:Fire(Vector2.zero)
	move:Destroy()
	table.insert(results, string.format("maxGrip=%.6f", maxError))
	return table.concat(results, " ")
end
for round = 1, 2 do
	while event:GetAttribute("Round") ~= round do
		event:GetAttributeChangedSignal("Round"):Wait()
	end
	local ok, msg = pcall(test, round)
	event:FireServer(round, `{ok} {msg}`)
end
