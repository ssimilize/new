--[[
	Kit: bakes the recipes of all systems when the server starts and puts them into ReplicatedStorage.Kit, where
	every client finds them (core/client/World/Kit). Toon Meadows and the ranch first, then upward. Of the dreams
	(content/Dreams) only today's: another one, met in the Deep Sky or after midnight, a client bakes for itself.

		Kit.Start() -> { Line, Memory, Folder } or nil      nil where there is no engine (specs in Lune)

	ReplicatedStorage.Kit: one MeshPart or Model per recipe, named like it. Its attribute Done says that nothing more
	will come: what is missing then, a client bakes for itself.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dreams = require(ReplicatedStorage.Content.Dreams)

local Kit = {}

local SLICE = 0.004 -- seconds of work a frame
local AT_ONCE = 5
local MEGABYTES = 64
local HOPELESS = 4 -- so many failures in a row, and nothing at all worked: baking is not allowed here

function Kit.Start(): any
	if not pcall(function()
		return game:GetService("AssetService")
	end) then
		return nil
	end
	local Craft = ReplicatedStorage.Packages.Craft
	local Bake = require(Craft.Bake)
	local Recipes = require(Craft.Recipes)

	local list, problems = Recipes.collect(ReplicatedStorage.Systems)
	for _, problem in problems do
		warn("[Kit] " .. problem)
	end
	local today = Dreams.of(os.time() // 86400)
	for index = #list, 1, -1 do
		for _, dream in Dreams.All do
			if dream.id == list[index].world and dream ~= today then
				table.remove(list, index)
				break
			end
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "Kit"
	folder.Parent = ReplicatedStorage

	local memory = Bake.memory(MEGABYTES)
	local at, open, made, failed = 0, 0, 0, 0
	local function finish()
		if open == 0 and at >= #list then
			folder:SetAttribute("Done", true)
		end
	end
	local line = Bake.new({
		slice = SLICE,
		atOnce = AT_ONCE,
		next = function()
			at += 1
			local entry = list[at]
			if entry then
				open += 1
			end
			return entry
		end,
		done = function(entry, template, problem)
			open -= 1
			if template then
				made += 1
				memory.Add(template:GetAttribute("Triangles"))
				template.Parent = folder
			else
				failed += 1
				warn(string.format("[Kit] %s was not baked: %s", entry.name, tostring(problem)))
				if made == 0 and failed >= HOPELESS then
					at = #list
				end
			end
			finish()
		end,
	})
	finish()
	line:Go()
	return { Line = line, Memory = memory.Budget, Folder = folder }
end

return Kit
