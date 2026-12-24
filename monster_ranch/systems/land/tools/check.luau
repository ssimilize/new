-- Reads the rows of all lands, without a test run: lune run systems/land/tools/check
--   how many things of which size, how long that takes, what stands in a road, in the water or in another keyed thing
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
Lands.choose() -- all nine, also those that are folded in this build
local Things = Loader.get("Systems.Land.Things")
local Ground = Loader.get("Systems.Land.Ground")
local all = 0
for _, land in Lands.List do
	local began = os.clock()
	local rows = Things.of(land.id)
	local took = os.clock() - began
	local size = { 0, 0, 0, 0 }
	local plain, wet, road, inside = 0, {}, {}, {}
	for i, row in rows do
		if row.natural then
			size[row.natural + 1] += 1
		else
			plain += 1
		end
		if not (row.on or row.up or row.float or row.flat) then
			local h, way = Ground.Fine(row.x, row.z)
			if h < 0.5 then
				table.insert(wet, row.recipe .. string.format(" %d,%d", row.x - land.x, row.z - land.z))
			elseif way > 0.6 then
				table.insert(road, row.recipe .. string.format(" %d,%d", row.x - land.x, row.z - land.z))
			end
			for j = i + 1, #rows do
				local other = rows[j]
				if not (other.on or other.up or other.float or other.flat) then
					local room = (math.min(row.wide, 70) + math.min(other.wide, 70)) * 0.3
					if (row.x - other.x) ^ 2 + (row.z - other.z) ^ 2 < room * room then
						table.insert(
							inside,
							string.format(
								"%s %d,%d + %s",
								row.recipe,
								row.x - land.x,
								row.z - land.z,
								other.recipe
							)
						)
					end
				end
			end
		end
	end
	all += #rows
	print(
		string.format(
			"%-8s %3d: kitten %d, horse %d, house %d, hill %d, without key %d   %.0f ms",
			land.id,
			#rows,
			size[1],
			size[2],
			size[3],
			size[4],
			plain,
			took * 1000
		)
	)
	local under = {}
	for _, row in Things.gone(land.id) do
		table.insert(under, row.recipe .. string.format(" %d,%d", row.x - land.x, row.z - land.z))
	end
	for what, list in { wet = wet, ["on a road"] = road, inside = inside, ["left out, on a bed"] = under } do
		if #list > 0 then
			print(
				"    "
					.. what
					.. ": "
					.. table.concat(list, " | ", 1, math.min(#list, 12))
					.. (if #list > 12 then " and " .. #list - 12 else "")
			)
		end
	end
end
print(all .. " in all")
