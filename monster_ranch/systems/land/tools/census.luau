--[[
	What a land costs, counted without Studio: things, recipes, triangles of each, and how much of the whole map the client holds from every
	place of a net of 100 studs (Stream's own rule), at the three qualities, for the eye of a horse and of a hill.

		lune run systems/land/tools/census [-- toon plush jelly]
]]
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Config = Loader.get("Systems.Land.Config")
local Ground = Loader.get("Systems.Land.Ground")
local Lands = Loader.get("Content.Lands")
local Recipes = Loader.get("Packages.Craft.Recipes")
local Things = Loader.get("Systems.Land.Things")

local want = {}
for _, arg in process.args do
	if arg ~= "--" then
		table.insert(want, arg)
	end
end
if #want == 0 then
	want = { "toon", "plush", "jelly" }
end

local entries = {}
for _, entry in Recipes.collect(Loader.game:GetService("ReplicatedStorage").Systems) do
	entries[entry.name] = entry
end
local cost: { [string]: { triangles: number, pieces: number, corners: number } } = {}
local function costs(recipe: string)
	local known = cost[recipe]
	if not known then
		known = { triangles = 0, pieces = 0, corners = 0 }
		if entries[recipe] then
			for _, piece in Recipes.compute(entries[recipe]).pieces do
				known.triangles += #piece.shape.f // 3
				known.corners += #piece.shape.x
				known.pieces += 1
			end
		end
		cost[recipe] = known
	end
	return known
end

-- With all that sits on it: every one is a thing of its own on the client.
local function all(id: string): { any }
	local list = {}
	for _, row in Things.list(id) do
		table.insert(list, row)
		for _, part in row.parts or {} do
			table.insert(list, part)
		end
	end
	return list
end
local world = {}
for _, land in Lands.List do
	for _, row in if land.open == false then {} else all(land.id) do
		table.insert(world, row)
	end
end

for _, id in want do
	local land = Lands.ById[id]
	local rows = all(id)
	local used, own, corners = {}, 0, 0
	for _, row in rows do
		if not used[row.recipe] then
			used[row.recipe] = 0
			own += costs(row.recipe).triangles
			corners += costs(row.recipe).corners
		end
		used[row.recipe] += 1
	end
	local kinds = 0
	for _ in used do
		kinds += 1
	end
	print(
		string.format(
			"%s: %d things of %d recipes, together %d triangles, %.1f MB of corners and faces",
			id,
			#rows,
			kinds,
			own,
			(corners * 40 + own * 12) / 1e6
		)
	)
	for _, eye in { { "horse", 14 }, { "hill", 150 } } do
		for quality = 1, 3 do
			local worst, sum, places =
				{ things = 0, triangles = 0 }, { things = 0, triangles = 0, parts = 0 }, 0
			for ox = -600, 600, 100 do
				for oz = -600, 600, 100 do
					local x, z = land.x + ox, land.z + oz
					local y = math.max(Ground.Floor(x, z), 0) + eye[2]
					local things, triangles, parts = 0, 0, 0
					for _, row in world do
						if not row.from or y >= row.from then
							local at = Things.place(row, 1).Position
							local long = math.max(row.wide or 0, row.tall or 0)
							local far = math.max(long * Config.REACH[quality], Config.LEAST)
								* (if row.far then Config.FAR else 1)
							if row.within then
								far = math.min(far, row.within * Config.WITHIN[quality])
							end
							local dx, dy, dz = at.X - x, at.Y - y, at.Z - z
							if dx * dx + dy * dy + dz * dz < far * far then
								local c = costs(row.recipe)
								things += 1
								triangles += c.triangles
								parts += c.pieces
							end
						end
					end
					places += 1
					sum.things += things
					sum.triangles += triangles
					sum.parts += parts
					if triangles > worst.triangles then
						worst = { things = things, triangles = triangles, parts = parts, x = ox, z = oz }
					end
				end
			end
			print(
				string.format(
					"  %-5s quality %d   mean %4d things %5d parts %7d triangles   worst %4d things %5d parts %7d triangles at %d,%d",
					eye[1],
					quality,
					sum.things / places,
					sum.parts / places,
					sum.triangles / places,
					worst.things,
					worst.parts,
					worst.triangles,
					worst.x,
					worst.z
				)
			)
		end
	end
	local list = {}
	for recipe, n in used do
		table.insert(list, { recipe, n, n * costs(recipe).triangles })
	end
	table.sort(list, function(a, b)
		return a[3] > b[3]
	end)
	local heavy = {}
	for i = 1, 8 do
		table.insert(heavy, string.format("%s %d x %d", list[i][1], list[i][2], costs(list[i][1]).triangles))
	end
	print("  most: " .. table.concat(heavy, ", "))
end
