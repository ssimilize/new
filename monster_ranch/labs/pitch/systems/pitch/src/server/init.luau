--[[
	Pitch, server: the ranch of the film, and every launch the film asks for (labs/pitch/README.md). Never part of the game.

	ReplicatedStorage.PitchLaunch (RemoteFunction): spec as in Seesaw:Launch -> launch or false, why
	ReplicatedStorage.PitchSet (RemoteFunction): { path, value } sets a field of the save
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Laws = require(ReplicatedStorage.Content.Laws)

local Pitch = {
	Name = "Pitch",
	Dependencies = { "Pets", "Worlds", "Flight", "Seesaw", "Eggs" },
	OptionalDependencies = { "Ranch", "HeroStudio", "Opening" },
}

-- Who lives here: line, kg.
local PETS = {
	{ "staticat", 24 },
}

local ctx

local function remote(name: string, answer: (Player, any) -> ...any)
	local fn = Instance.new("RemoteFunction")
	fn.Name = name
	fn.OnServerInvoke = answer
	fn.Parent = ReplicatedStorage
end

local function set(player, path: { any }, value: any)
	local bridge = ServerStorage:WaitForChild("QABridge", 20)
	local told = bridge:Invoke("set", { userId = player.UserId, path = path, value = value })
	if not told.ok then
		warn("[Pitch] " .. table.concat(path, ".") .. ": " .. tostring(told.err))
	end
end

function Pitch.Init(context)
	ctx = context
	remote("PitchLaunch", function(player, spec)
		local launch, why = ctx:GetSystem("Seesaw"):Launch(player, spec)
		return launch or false, why
	end)
	remote("PitchSet", function(player, row)
		set(player, row.path, row.value)
		return true
	end)
end

function Pitch.PlayerAdded(player)
	task.spawn(function()
		local bridge = ServerStorage:WaitForChild("QABridge", 20)
		local ready = false
		repeat -- his save has to be there first
			task.wait(0.2)
			for _, row in bridge:Invoke("players").result or {} do
				ready = ready or row.userId == player.UserId and row.ready
			end
		until ready
		local Pets = ctx:GetSystem("Pets")
		for _, row in PETS do
			local ok, problem = pcall(function()
				Pets:Welcome(player, row[1])
				set(player, { "Pets", "pets", row[1], "eaten" }, Laws.eatenFor(row[2], 0))
				set(player, { "Pets", "pets", row[1], "hearts" }, 40)
				set(player, { "Pets", "pets", row[1], "gift" }, 0)
				set(player, { "Pets", "pets", row[1], "shown" }, Laws.form(row[2]))
			end)
			if not ok then
				warn("[Pitch] " .. row[1] .. ": " .. tostring(problem))
			end
		end
		set(player, { "Pets", "team" }, { jump = { "staticat" }, fly = {} })
		set(player, { "Pets", "jar" }, 1200)
		set(player, { "Worlds", "open" }, 9)
		set(player, { "Worlds", "pages" }, { 1, 2, 3, 4, 5, 6, 7, 8, 9 })
		set(player, { "Worlds", "best" }, 30)
		set(player, { "Eggs", "hatched" }, 12)
		pcall(set, player, { "Opening", "thrown" }, true)
		pcall(set, player, { "Opening", "done" }, true)
		pcall(function()
			local Look = require(ReplicatedStorage.Systems.HeroStudio.Look) :: any
			set(player, { "HeroStudio", "looks", 1 }, Look.code(Look.first(1)))
			set(player, { "HeroStudio", "on" }, 1)
			set(player, { "HeroStudio", "first" }, true)
		end)
		ctx:GetSystem("Seesaw"):Refresh(player)
		workspace:SetAttribute("PitchRanch", true)
		print("[Pitch] the ranch stands")
	end)
end

return Pitch
