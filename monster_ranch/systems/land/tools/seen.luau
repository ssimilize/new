-- What the land draws from a place, without Studio: things, instances and triangles by quality, and what costs most.
--   lune run systems/land/tools/seen [all]      needs build/labs/sizes_<world>.txt (tools/sizes)
local fs = require("@lune/fs")
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
if process.args[1] == "all" then -- also those that are folded in this build
	Lands.choose()
end
local Config = Loader.get("Systems.Land.Config")
local Ground = Loader.get("Systems.Land.Ground")
local Things = Loader.get("Systems.Land.Things")
local tris: { [string]: number } = {}
for _, file in fs.readDir("build/labs") do
	local world = string.match(file, "^sizes_(%l+)[%+%l]*%.txt$")
	if world then
		for name, n in
			string.gmatch(fs.readFile("build/labs/" .. file), "([%w_]+) %d+x%d+x%d+ y%-?[%d%.]+ (%d+)")
		do
			tris[world .. "/" .. name] = tonumber(n) :: number
		end
	end
end
local all, unknown = {}, {}
local function take(rows)
	for _, row in rows do
		local head = row.on or row
		local p = Things.place(row).Position
		if not tris[row.recipe] then
			unknown[row.recipe] = true
		end
		local long = math.max(head.wide, head.tall)
		if row.toy then
			long = math.min(long, 2 * math.max(row.wide, row.tall))
		end
		table.insert(all, {
			x = p.X,
			y = p.Y,
			z = p.Z,
			long = long,
			far = row.far,
			recipe = row.recipe,
			tris = tris[row.recipe] or 1500,
		})
	end
end
for _, land in Lands.List do
	take(Things.of(land.id))
end
take(Things.seams())
take(Things.presents())
local function look(name, x, z, up)
	local y = Ground.Height(x, z) + up
	local line = {}
	local costs = {}
	for quality = 1, 3 do
		local count, sum = 0, 0
		for _, one in all do
			local far = math.max(one.long * Config.REACH[quality], Config.LEAST)
				* (if one.far then Config.FAR else 1)
			if (one.x - x) ^ 2 + (one.y - y) ^ 2 + (one.z - z) ^ 2 < far * far then
				count += 1
				sum += one.tris
				if quality == 2 then
					local cost = costs[one.recipe] or { 0, 0 }
					costs[one.recipe] = { cost[1] + 1, cost[2] + one.tris }
				end
			end
		end
		table.insert(line, string.format("%4d things %5.0fk", count, sum / 1000))
	end
	local top = {}
	for recipe, cost in costs do
		table.insert(top, { recipe, cost[1], cost[2] })
	end
	table.sort(top, function(a, b)
		return a[3] > b[3]
	end)
	local words = {}
	for i = 1, 5 do
		if top[i] then
			table.insert(words, string.format("%s %dx %.0fk", top[i][1], top[i][2], top[i][3] / 1000))
		end
	end
	print(string.format("%-14s", name), table.concat(line, " | "))
	print("              ", table.concat(words, ", "))
end
look("toon saddle", 286, -20, 9)
look("toon street", -330, -260, 9)
look("toon hill", 0, 130, 96)
for _, land in Lands.List do
	if land.id ~= "toon" then
		look(land.id, land.x + 200, land.z + 200, 9)
		look(land.id .. " hill", land.x + 200, land.z + 200, 96)
	end
end
local list = {}
for name in unknown do
	table.insert(list, name)
end
print(
	#all .. " in all; triangles unknown (1500 taken):",
	#list,
	table.concat(list, " ", 1, math.min(#list, 12))
)
