--!strict
local player = game:GetService("Players").LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "CameraSettings"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "FovNotice"
label.AnchorPoint = Vector2.new(0.5, 1)
label.Position = UDim2.fromScale(0.5, 0.9)
label.Size = UDim2.fromOffset(200, 36)
label.BackgroundColor3 = Color3.fromRGB(16, 22, 27)
label.BackgroundTransparency = 0.2
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamMedium
label.TextSize = 16
label.Visible = false
label.Parent = gui

local fov = 100
local function apply()
	local camera = workspace.CurrentCamera
	if camera then
		camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
		camera.FieldOfView = fov
	end
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(apply)
apply()

local context = Instance.new("InputContext")
context.Name = "CameraOptions"
local notice = 0
local function bind(name: string, key: Enum.KeyCode, delta: number)
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = action
	action.Pressed:Connect(function()
		fov = math.clamp(fov + delta, 80, 120)
		apply()
		label.Text = `［ − ］   FOV  {fov}°   ［ + ］`
		label.Visible = true
		notice += 1
		local current = notice
		task.delay(1.5, function()
			if current == notice then
				label.Visible = false
			end
		end)
	end)
	action.Parent = context
end
bind("Narrow", Enum.KeyCode.LeftBracket, -1)
bind("Widen", Enum.KeyCode.RightBracket, 1)
context.Enabled = true
context.Parent = gui
