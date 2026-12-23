-- Client entry point: starts the client half of every system, except those switched off in
-- content/Release.luau. A system that does not load is reported and skipped.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Core = script.Parent.Parent:WaitForChild("Core")
local ClientKernel = require(Core.ClientKernel)
local Cover = require(Core.Cover)
local Contracts = require(ReplicatedStorage.Packages.Contracts)
local Release = require(ReplicatedStorage.Content.Release)

local kernel = ClientKernel.new({
	contracts = Contracts.fromFolder(ReplicatedStorage.Systems, ReplicatedStorage.Content),
})

for _, folder in script.Parent.Parent:WaitForChild("Systems"):GetChildren() do
	if not Release.Off[folder.Name] then
		local ok, err = pcall(function()
			local module = (require :: any)(folder)
			assert(
				type(module) == "table" and module.Name == folder.Name,
				'its Name must be "' .. folder.Name .. '"'
			)
			kernel:AddSystem(module, folder)
		end)
		if not ok then
			warn(string.format("[Boot] client system %s failed to load: %s", folder.Name, tostring(err)))
		end
		Cover.Rest() -- she breathes on while all this is read
	end
end

kernel:Start()

-- The opening takes the cover away (boot/first) when there is something to see. Without it nobody would.
if not kernel:Get("Opening") then
	game:GetService("ReplicatedFirst"):SetAttribute("Ready", "awake")
end

-- Studio only: the client QA bridge (PlayerScripts.QABridge), see core/client/QABridge.
if game:GetService("RunService"):IsStudio() then
	require(Core.QABridge).Attach(kernel)
end
