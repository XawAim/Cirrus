--!strict
-- Только стенд CirrusReloadStages. Не записываем диагностику в предсказываемые атрибуты.
local run = game:GetService("RunService")
local actions = { "Fire", "Reload", "Sprint", "Primary", "Secondary", "FireMode" }

return function(character: Model, root: Instance, onEdge: ((string, boolean) -> ())?)
	local lines: { string } = {}
	local held: { [string]: boolean } = {}
	local previous = ""
	local connection = run.PostSimulation:Connect(function()
		local pressed = {}
		for _, action in actions do
			local down = character:GetAttribute("Held" .. action) == true
			if down ~= (held[action] == true) then
				table.insert(pressed, if down then action else `/{action}`)
				if onEdge then
					onEdge(action, down)
				end
			end
			held[action] = down
		end
		local slot = root:GetAttribute("WeaponSlot") or 1
		local stage = root:GetAttribute("ReloadStage") or "Ready"
		local active = if (root:GetAttribute("ReloadLeft") or 0) > 0 then "+" else "-"
		local shots = character:GetAttribute("TestShots") or 0
		local state = `{slot}:{stage}{active}:{shots}`
		if #lines < 60 and (state ~= previous or #pressed > 0) then
			local time = math.round(workspace:GetServerTimeNow() * 1000) % 100000
			table.insert(lines, `{time} {table.concat(pressed, "+")} {state}`)
		end
		previous = state
	end)
	return function(): string
		connection:Disconnect()
		return table.concat(lines, ";")
	end
end
