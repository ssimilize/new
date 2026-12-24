--[[
	Writes src/shared/Measure.luau: how large every recipe is that can stand at a home, from its real mesh.

		lune run systems/home/tools/measure -- 1 3     every third recipe; run 1 3, 2 3 and 3 3 at the same time (15 s each) ...
		lune run systems/home/tools/measure -- join 3  ... and put the parts together
		lune run systems/home/tools/measure -- toon    only shows one world and writes nothing
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")

local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local args = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(args, arg)
	end
end
local PART = "build/home_measure_%s.txt"
local HEAD = {
	"-- Written by systems/home/tools/measure, never by hand.",
	"-- [recipe] = { half its width, lowest point, highest point }, in studs, as it was made.",
	"return {",
}

if args[1] == "join" then
	local lines = {}
	for part = 1, tonumber(args[2]) :: number do
		for line in string.gmatch(fs.readFile(string.format(PART, part)), "[^\n]+") do
			table.insert(lines, line)
		end
	end
	table.sort(lines)
	local text = table.concat(HEAD, "\n") .. "\n" .. table.concat(lines, "\n") .. "\n}\n"
	fs.writeFile("systems/home/src/shared/Measure.luau", text)
	print(#lines .. " recipes")
	process.exit(0)
end
local part, of = tonumber(args[1]), tonumber(args[2])
local only = if part then nil else args[1]

local Recipes = Loader.get("Packages.Craft.Recipes")
local folders: any = Loader.game:GetService("ReplicatedStorage").Systems
local wanted = {}
for _, folder in folders:GetChildren() do
	if (string.match(folder.Name, "^World%u") and folder.Name ~= "Worlds") or folder.Name == "Decor" or folder.Name == "Folk" then
		table.insert(wanted, folder)
	end
end
local list, problems = Recipes.collect({
	GetChildren = function()
		return wanted
	end,
})

-- The makers of a recipe see what Recipes.compute gives them; the shapes are kept, so nothing is computed twice.
local rows = {}
for index, entry in list do
	if entry.world == "folk" and not string.find(entry.name, "prize_") then
		continue -- booths and hats stay with folk; what a champion gives away goes home
	end
	if (only and entry.world ~= only) or (part and index % of + 1 ~= part) then
		continue
	end
	local shapes
	local make = entry.make
	entry.make = function(kitchen)
		shapes = make(kitchen)
		shapes = if shapes.shape then { shapes } else shapes
		error("enough", 0) -- the numbers for the engine are not needed
	end
	local _, why = pcall(Recipes.compute, entry)
	if not shapes then
		table.insert(problems, entry.name .. ": " .. tostring(why))
		continue
	end
	local wide, low, high = 0, math.huge, -math.huge
	for _, one in shapes do
		local shape = one.shape
		for n = 1, #shape.x do
			wide = math.max(wide, math.abs(shape.x[n]), math.abs(shape.z[n]))
			low, high = math.min(low, shape.y[n]), math.max(high, shape.y[n])
		end
	end
	table.insert(rows, string.format('\t["%s"] = { %.1f, %.1f, %.1f },', entry.name, wide, low, high))
	entry.make = nil -- lets go of the shapes
end
if part then
	fs.writeFile(string.format(PART, part), table.concat(rows, "\n"))
else
	print(table.concat(rows, "\n"))
end
print(#rows .. " recipes, " .. #problems .. " problems")
for index = 1, math.min(#problems, 10) do
	print(problems[index])
end
