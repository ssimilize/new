-- Server entry point: starts every system under ServerScriptService.Systems, except those switched
-- off in content/Release.luau. A system that does not load is reported and skipped.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Core = ServerScriptService.Core
local Adapters = require(Core.Adapters)
local Contracts = require(ReplicatedStorage.Packages.Contracts)
local Kernel = require(Core.Kernel)
local Release = require(ReplicatedStorage.Content.Release)

local kernel = Kernel.new({
	adapters = Adapters.Roblox(),
	contracts = Contracts.fromFolder(ReplicatedStorage.Systems, ReplicatedStorage.Content),
})

for _, folder in ServerScriptService.Systems:GetChildren() do
	if not Release.Off[folder.Name] then
		local ok, err = pcall(function()
			local module = (require :: any)(folder)
			assert(
				type(module) == "table" and module.Name == folder.Name,
				'its Name must be "' .. folder.Name .. '"'
			)
			kernel:AddSystem(module)
		end)
		if not ok then
			warn(string.format("[Boot] system %s failed to load: %s", folder.Name, tostring(err)))
		end
	end
end

if Release.Set == "wild" then
	require(Core.Arrival).Start(kernel) -- characters come when the land carries them
end
kernel:Start()
require(Core.Kit).Start() -- bakes the things of all worlds, a little per frame

-- Studio only: the QA bridge (ServerStorage.QABridge) for staged checks, see core/server/QABridge.
if kernel.Adapters.IsStudio then
	require(Core.QABridge).Attach(kernel)
end
