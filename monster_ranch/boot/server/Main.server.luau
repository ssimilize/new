--!strict
-- Server boot: hands every module in ServerScriptService.Systems to the Kernel.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kernel = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Kernel")) :: any

local serverScripts = (script.Parent :: Instance).Parent :: Instance
Kernel.boot(serverScripts:FindFirstChild("Systems"), { side = "server" })
