-- Where a ranch that walks could lie down: lune run systems/land/tools/beds [land] [how many, 6] [studs from the seam, 170]
--   level ground of 145 x 145 studs, near an inner seam, away from the way through a gate, from every place that means something and
--   from what stands there. Prints: x, z, how uneven it is now, the height, how many things of the rows would have to go.
local process = require("@lune/process")
local Loader = require("../../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Lands = Loader.get("Content.Lands")
Lands.choose() -- all nine, also those that are folded in this build
local Things = Loader.get("Systems.Land.Things")
local Ground = Loader.get("Systems.Land.Ground")
local Spots = Loader.get("Systems.Land.Spots")
local HALF, STEP = 73, 20
local many = tonumber(process.args[2]) or 6
local ROOM = {
	place = 0.7,
	square = 1,
	clear = 1,
	bath = 1,
	print = 1,
	hill = 1,
	champion = 1,
	hole = 1,
	bed = 1,
	gate = 3,
	seesaw = 1.6,
	task = 1,
	door = 1,
	gap = 1,
}

local function seams(land): { any }
	local list = {}
	for side, dir in { north = { 0, -1 }, south = { 0, 1 }, east = { 1, 0 }, west = { -1, 0 } } do
		if land.neighbours[side] then
			table.insert(list, dir)
		end
	end
	return list
end

for _, land in Lands.List do
	if land.id == "toon" or (process.args[1] and process.args[1] ~= "all" and process.args[1] ~= land.id) then
		continue
	end
	local spots = {}
	for kind, room in ROOM do
		for _, spot in Spots.of(land.id, kind) do
			table.insert(spots, { kind = kind, x = spot.x, z = spot.z, r = (spot.r or 14) * room })
		end
	end
	local rows = Things.of(land.id)
	local dirs = seams(land)
	local found = {}
	for x = -560, 560, STEP do
		for z = -560, 560, STEP do
			local away = 1e9
			for _, dir in dirs do
				away = math.min(away, 650 - (x * dir[1] + z * dir[2]))
			end
			if away < 110 or away > (tonumber(process.args[3]) or 170) then
				continue
			end
			local wx, wz = land.x + x, land.z + z
			local free = true
			for _, spot in spots do
				local dx = math.max(0, math.abs(spot.x - wx) - HALF)
				local dz = math.max(0, math.abs(spot.z - wz) - HALF)
				if dx * dx + dz * dz < spot.r * spot.r then
					free = false
					break
				end
			end
			if not free then
				continue
			end
			local low, high, sum, n, road = 1e9, -1e9, 0, 0, 0
			for dx = -HALF, HALF, 73 / 5 do
				for dz = -HALF, HALF, 73 / 5 do
					local h, way = Ground.Fine(wx + dx, wz + dz)
					low, high, sum, n = math.min(low, h), math.max(high, h), sum + h, n + 1
					if way > 0.3 then
						road += 1
					end
				end
			end
			if road > 0 or low < 1 then
				continue
			end
			local stand = 0
			for _, row in rows do
				if not row.up and math.abs(row.x - wx) < HALF + 6 and math.abs(row.z - wz) < HALF + 6 then
					stand += if (row.natural or 0) >= 2 then 3 else 1
				end
			end
			table.insert(found, {
				x = x,
				z = z,
				rough = high - low,
				h = sum / n,
				stand = stand,
				cost = high - low + stand * 1.5,
			})
		end
	end
	table.sort(found, function(a, b)
		return a.cost < b.cost
	end)
	local kept = {}
	for _, one in found do
		local near = false
		for _, other in kept do
			near = near or (math.abs(one.x - other.x) < 170 and math.abs(one.z - other.z) < 170)
		end
		if not near then
			table.insert(kept, one)
			if #kept >= many then
				break
			end
		end
	end
	local has = {}
	for _, bed in Spots.of(land.id, "bed") do
		table.insert(has, string.format("%d,%d", bed.x - land.x, bed.z - land.z))
	end
	print(string.format("%-8s has %s | %d places", land.id, table.concat(has, " "), #found))
	for _, one in kept do
		print(
			string.format(
				"   %4d %4d  uneven %4.1f  height %4.1f  things %d",
				one.x,
				one.z,
				one.rough,
				one.h,
				one.stand
			)
		)
	end
end
