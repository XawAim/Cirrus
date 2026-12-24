--!strict
-- Принудительный вид от первого лица.
-- StarterPlayer.CameraMode задаёт режим при входе, а контроллер возвращает его,
-- если другой скрипт попытается переключить камеру.

local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer

local function lockFirstPerson()
	if localPlayer.CameraMode ~= Enum.CameraMode.LockFirstPerson then
		localPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
	end
end

lockFirstPerson()
localPlayer:GetPropertyChangedSignal("CameraMode"):Connect(lockFirstPerson)
