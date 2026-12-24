-- Which recipes of the lands have no shape yet (nobody bumps into them)?  lune run labs/body/noshape
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Things = Loader.get("Systems.Land.Things")
local Shapes = Loader.get("Systems.Mount.Shapes")
local Lands = Loader.get("Content.Lands")
local have, all = 0, 0
local missing = {}
for _, land in Lands.List do
	for _, row in Things.of(land.id) do
		all += 1
		if Shapes[row.recipe] then
			have += 1
		else
			missing[row.recipe] = (missing[row.recipe] or 0) + 1
		end
	end
end
local list = {}
for recipe, n in missing do
	table.insert(list, recipe .. " " .. n)
end
table.sort(list)
print(have, "of", all, "things have a shape;", #list, "recipes have none")
print(table.concat(list, ", "))
