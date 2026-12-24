-- Client entry point: starts the client half of every system, except those switched off in
-- content/Release.luau. A system that does not load is reported and skipped.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Core = script.Parent.Parent:WaitForChild("Core")
local ClientKernel = require(Core.ClientKernel)
local Cover = require(Core.Cover)
local Contracts = require(ReplicatedStorage.Packages.Contracts)
local Release = require(ReplicatedStorage.Content.Release)

local SETTLES = 9 -- seconds after her save is here: nobody looks at a cover for longer than that because a tree is late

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

-- Studio only: the client QA bridge (PlayerScripts.QABridge), see core/client/QABridge.
if game:GetService("RunService"):IsStudio() then
	require(Core.QABridge).Attach(kernel)
end

-- The opening takes the cover away (boot/first) when there is something to see. Without it nobody would. In the open world that
-- is when she has a body and the things around her stand; a system that shows something of its own first sets Ready itself, and
-- while the film of the first minute says that it does (Story:Opening), the cover waits for it. Until her save is here nothing of
-- that can be known, so nothing is counted; the cover's own last limit ends it when that never comes.
if not kernel:Get("Opening") then
	local first = game:GetService("ReplicatedFirst")
	local land = kernel:Get("Land")
	local story = kernel:Get("Story")
	local till = math.huge
	while
		land
		and land.Settled
		and os.clock() < till
		and not first:GetAttribute("Ready")
		and first:GetAttribute("Covered") ~= false
	do
		if kernel.Store.Ready then
			till = math.min(till, os.clock() + SETTLES)
		end
		if
			kernel.Store.Ready
			and kernel.Player.Character
			and land:Settled()
			and not (story and story.Opening and story:Opening())
		then
			break
		end
		task.wait(0.1)
	end
	if not first:GetAttribute("Ready") then
		first:SetAttribute("Ready", "awake")
	end
end
