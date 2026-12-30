--!strict
local config = script.Parent.Parent.Config
return table.freeze({ require(config:WaitForChild("M4A1")), require(config:WaitForChild("M19")) })
