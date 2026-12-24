--[[
	Writes src/shared/Sizes.luau: how large every piece is that a dream puts up, from its real mesh. A piece that has not arrived yet cannot be
	measured in the game, so its true size is known here. Again after a new place, a new wish or another recipe:

		lune run systems/dreams/tools/measure
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")

Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Recipes = Loader.get("Packages.Craft.Recipes")
local Systems: any = Loader.game:GetService("ReplicatedStorage").Systems
local Places, Wishes = Loader.get("Systems.Dreams.Places"), Loader.get("Systems.Dreams.Wishes")

local want = {}
for _, place in Places.List do
	for _, value in place do
		for _, name in if type(value) == "table" then value else { value } do
			if type(name) == "string" then
				want[place.world .. "/" .. name] = false -- also words that are no piece: they are no recipe either
			end
		end
	end
end
for _, wish in Wishes.List do
	want[wish.thing], want[wish.place] = true, true
end

local wanted = {}
for _, folder in Systems:GetChildren() do
	if string.match(folder.Name, "^World%u") then
		table.insert(wanted, folder)
	end
end
local list, problems = Recipes.collect({
	GetChildren = function()
		return wanted
	end,
})
local rows = {}
for _, entry in list do
	if want[entry.name] == nil then
		continue
	end
	want[entry.name] = nil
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
	local low, high = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
	for _, one in shapes do
		for axis, values in { one.shape.x, one.shape.y, one.shape.z } do
			for n = 1, #values do
				low[axis], high[axis] = math.min(low[axis], values[n]), math.max(high[axis], values[n])
			end
		end
	end
	table.insert(
		rows,
		string.format(
			'\t["%s"] = { %.1f, %.1f, %.1f, %.1f },',
			entry.name,
			high[1] - low[1],
			high[2] - low[2],
			high[3] - low[3],
			low[2]
		)
	)
	entry.make = nil
end
for name, needed in want do
	if needed then
		table.insert(problems, name .. ": no such recipe")
	end
end
table.sort(rows)
fs.writeFile(
	"systems/dreams/src/shared/Sizes.luau",
	"-- Written by systems/dreams/tools/measure, never by hand.\n-- [piece] = { wide, high, long, lowest point } in studs, as it was made.\nreturn {\n"
		.. table.concat(rows, "\n")
		.. "\n}\n"
)
print(#rows .. " pieces, " .. #problems .. " problems")
for index = 1, math.min(#problems, 10) do
	print(problems[index])
end
