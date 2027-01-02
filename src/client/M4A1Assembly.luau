--!strict
-- Один шаблон для рук, других игроков и оружия на земле.
local storage = game:GetService("ReplicatedStorage")
local folder = storage:WaitForChild("Assets"):WaitForChild("Weapons"):WaitForChild("M4A1")
local original = folder:WaitForChild("M4A1_Mike4") :: Model
local config = require(storage.Shared.Config.TestWeapon).Receiver

local function build(): Model
	local model = (folder:WaitForChild("M4A1_ChargingHandle", 5) :: Model):Clone()
	local frame = model:FindFirstChild("M4A1_Mike4_Frame_Mesh", true) :: MeshPart
	local rear = original:FindFirstChild("M4A1_Mike4_Frame_Mesh3", true) :: MeshPart
	-- Корпус из импорта без сложенного целика и рукоятки. Сохраняем материал и оси исходной сборки.
	local part = game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri(config.Mesh))
	local pivot = model:GetPivot()
	frame:ApplyMesh(part)
	frame.Size = config.Size
	frame.CFrame = pivot * CFrame.new(config.Center)
	local handle = model:FindFirstChild("M4A1_Mike4_ChargingHandle_Mesh", true) :: MeshPart
	handle.CFrame += pivot.UpVector * config.HandleOffsetY
	local sight = rear:Clone()
	sight.CFrame = pivot * original:GetPivot():ToObjectSpace(rear.CFrame)
	sight.Parent = model

	return model
end

local ok, result = pcall(build)
if not ok then
	warn("[Cirrus] M4A1: " .. tostring(result))
	return original
end
return result
