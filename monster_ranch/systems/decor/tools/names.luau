--[[
	Writes src/shared/Kit/index.luau of a system whose recipes lie in src/shared/Works: their names only, so that a phone
	reads a world's recipes when it has to make one of them itself, and never at start.

		lune run systems/decor/tools/names            decor and toys; after a recipe came, went, or became a landmark
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)

local HEAD = [[
-- Written by `lune run systems/decor/tools/names`, never by hand: the names of the recipes in Works/<world>.luau.
-- true = a landmark. The file of a world is read when somebody makes one of its things, not before.
local Shelf = require(game:GetService("ReplicatedStorage").Packages.Shelf)
local Works = script.Parent.Parent.Works

local NAMES: { [string]: { [string]: boolean } } = {
]]
local FOOT = [[
}

local Kit = {}
for world, names in NAMES do
	for name, landmark in names do
		Kit[name] = {
			landmark = landmark,
			make = function(make)
				local recipe = (Shelf.load(Works, world) or error(name .. ": its recipe did not come", 0))[name]
				return if type(recipe) == "table" then recipe.make(make) else recipe(make)
			end,
		}
	end
end
return Kit
]]

for _, system in { { "decor", "Decor" }, { "toys", "Toys" } } do
	local folder = "systems/" .. system[1] .. "/src/shared/Works"
	if not fs.isDir(folder) then
		continue
	end
	local files = fs.readDir(folder)
	table.sort(files)
	local out = { HEAD }
	for _, file in files do
		local world = string.match(file, "^(%w+)%.luau$")
		if not world then
			continue
		end
		local names = {}
		local recipes: any = Loader.get("Systems." .. system[2] .. ".Works." .. world)
		for name in recipes do
			table.insert(names, name)
		end
		table.sort(names)
		table.insert(out, string.format("\t%s = {\n", world))
		for _, name in names do
			local recipe = recipes[name]
			local star = type(recipe) == "table" and recipe.landmark == true
			table.insert(out, string.format('\t\t["%s"] = %s,\n', name, tostring(star)))
		end
		table.insert(out, "\t},\n")
	end
	table.insert(out, FOOT)
	fs.writeFile("systems/" .. system[1] .. "/src/shared/Kit/index.luau", table.concat(out))
	print(system[1], #files, "worlds")
end
