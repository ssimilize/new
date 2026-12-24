--[[
	How large the recipes of a world are: width x height x depth in studs, lowest point, triangles.

		lune run systems/land/tools/sizes -- toon [part of a name]
]]
local process = require("@lune/process")

local Loader = require("../../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))
local Recipes = Loader.get("Packages.Craft.Recipes")

local args = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(args, arg)
	end
end
local list = Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems)
local line, count = {}, 0
for _, entry in list do
	if entry.world == args[1] and (not args[2] or string.find(entry.name, args[2], 1, true)) then
		local ok, made = pcall(Recipes.compute, entry)
		if ok then
			local low, high = { 1e9, 1e9, 1e9 }, { -1e9, -1e9, -1e9 }
			for _, piece in made.pieces do
				local ax, ay, az, bx, by, bz = piece.shape:Bounds()
				low = { math.min(low[1], ax), math.min(low[2], ay), math.min(low[3], az) }
				high = { math.max(high[1], bx), math.max(high[2], by), math.max(high[3], bz) }
			end
			count += 1
			table.insert(
				line,
				string.format(
					"%s %.0fx%.0fx%.0f y%.1f %d",
					string.match(entry.name, "/(.+)$"),
					high[1] - low[1],
					high[2] - low[2],
					high[3] - low[3],
					low[2],
					made.triangles
				)
			)
		else
			table.insert(line, entry.name .. " FAILED " .. tostring(made))
		end
	end
end
print(table.concat(line, " | "))
print(count)
