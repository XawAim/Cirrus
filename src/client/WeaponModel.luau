--!strict
-- Готовим копию каждого оружия один раз, не меняя исходные модели в Assets.
local storage = game:GetService("ReplicatedStorage")
local applyGold = require(script.Parent:WaitForChild("FullGold"))
local WeaponModel = {}
export type Rig = {
	model: Model,
	align: CFrame,
	left: Vector3,
	right: Vector3,
	scale: number,
	resize: (number, Vector3, Vector3) -> (),
	setGold: (boolean) -> (),
}
type View = {
	read Camo: string?,
	read ModelPath: { string },
	read Length: number,
	read SightHinges: { [string]: Vector3 },
	read Sight: Vector3,
	read LeftGrip: Vector3,
	read RightGrip: Vector3,
}

function WeaponModel.create(id: string, cfg: View, factor: number): Rig?
	local template: Instance = storage
	for _, name in cfg.ModelPath do
		local child = template:WaitForChild(name, 10)
		if not child then
			warn(`[Cirrus] {id}: нет {name} в {template:GetFullName()}`)
			return nil
		end
		template = child
	end
	local original = template
	if id == "M4A1" and template.Parent then
		local variant = template.Parent:FindFirstChild("M4A1_ChargingHandle")
		if variant and variant:IsA("Model") then
			for _, part in variant:GetDescendants() do
				if part:IsA("BasePart") and part.Name:lower():find("charginghandle", 1, true) then
					template = variant
					break
				end
			end
		end
	end
	if not template:IsA("Model") then
		warn(`[Cirrus] {id}: ожидалась Model`)
		return nil
	end
	local model = template:Clone()
	-- В импорте с рукояткой целик объединён с корпусом. Берём отдельную деталь до окраски и поворота шарниров.
	if original ~= template and original:IsA("Model") then
		local rear = original:FindFirstChild("M4A1_Mike4_Frame_Mesh3", true)
		if rear and rear:IsA("MeshPart") and not model:FindFirstChild(rear.Name, true) then
			local sight = rear:Clone()
			sight.CFrame = model:GetPivot() * original:GetPivot():ToObjectSpace(rear.CFrame)
			sight.Parent = model
		end
	end
	local setGold: (boolean) -> () = function(_enabled: boolean) end
	if id == "M4A1" then
		setGold = applyGold(model, storage:WaitForChild("M4A1FullGold", 5))
		setGold(cfg.Camo == "FullGold")
	end
	model.Name = id .. "_Viewmodel"
	local scale = cfg.Length / model:GetExtentsSize().X
	local pivot = model:GetPivot()
	for name, pos in cfg.SightHinges do
		local part = model:FindFirstChild(name, true)
		if part and part:IsA("MeshPart") then
			local hinge = pivot * CFrame.new(pos)
			part.CFrame = hinge * CFrame.Angles(0, 0, math.pi / 2) * hinge:ToObjectSpace(part.CFrame)
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CastShadow = false
		end
	end
	local baseScale = model:GetScale() * scale
	local view = {
		model = model,
		align = CFrame.identity,
		left = Vector3.zero,
		right = Vector3.zero,
		scale = 0,
		setGold = setGold,
	}
	function view.resize(value: number, left: Vector3, right: Vector3)
		view.left = left * scale * value
		view.right = right * scale * value
		if value == view.scale then
			return
		end
		view.scale = value
		model:ScaleTo(baseScale * value)
		local sight = cfg.Sight * scale * value
		view.align = CFrame.lookAt(sight, sight - Vector3.xAxis):Inverse()
	end
	view.resize(factor, cfg.LeftGrip, cfg.RightGrip)
	return view
end

return WeaponModel
