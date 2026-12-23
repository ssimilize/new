--!strict
-- Client boot: hands every module in PlayerScripts.Systems to the Kernel.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kernel = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Kernel")) :: any

-- StarterPlayerScripts is copied into PlayerScripts; Boot and Systems arrive as siblings.
local playerScripts = (script.Parent :: Instance).Parent :: Instance
Kernel.boot(playerScripts:WaitForChild("Systems", 10), { side = "client" })
