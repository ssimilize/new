-- Server entry point: starts every system under ServerScriptService.Systems, except those switched
-- off in content/Release.luau. A system that does not load is reported and skipped.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Core = ServerScriptService.Core
require(Core.Shelves).Start() -- first of all, before anybody can be here: what no player needs at joining leaves the tree
local Adapters = require(Core.Adapters)
local Contracts = require(ReplicatedStorage.Packages.Contracts)
local Kernel = require(Core.Kernel)
local Lands = require(ReplicatedStorage.Content.Lands)
local Opening = require(ReplicatedStorage.Content.Opening)
local Release = require(ReplicatedStorage.Content.Release)

local adapters = Adapters.Roblox()

-- Which lands lie open is said once for this server, before anybody asks for a height. The clients read it from the Workspace and not
-- from the clock: this server keeps its ground also when a Saturday begins. In Studio the attribute ReleaseDay plays any day of it.
local place = adapters.Workspace -- nil in tests
if adapters.IsStudio and place then
	Opening.pretend(place:GetAttribute("ReleaseDay"))
end
if Release.Set == "wild" then
	local open = Opening.lands(adapters.Clock.Unix())
	Lands.choose(open)
	if place then
		place:SetAttribute("Lands", table.concat(open, " "))
	end
end

local kernel = Kernel.new({
	adapters = adapters,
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
kernel.Scheduler.Spread = true
kernel:Start()
require(Core.Kit).Start(if Release.Set == "wild" then nil else math.huge) -- bakes the things of the lands, a little per frame

-- Studio only: the QA bridge (ServerStorage.QABridge) for staged checks, see core/server/QABridge.
if kernel.Adapters.IsStudio then
	require(Core.QABridge).Attach(kernel)
end
