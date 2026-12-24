--!native
--[[
	Glade: where a herd likes to be: on open level ground near its home, with nothing tall between it and a road. So whoever rides by
	sees them whole, and nobody bows behind a reed.

		Glade.new(Land, good) -> find
		find(x, z, reach, land, swims?) -> { { x, z, bad, fromX?, fromZ? } }      three at most, the best first, REACH apart
		      from = the place on a road one sees it from; none when no road is near
]]

local floor, sin, cos, sqrt, min, max, abs =
	math.floor, math.sin, math.cos, math.sqrt, math.min, math.max, math.abs

local CELL = 8
local TALL = 2.4 -- studs: lower ones hide nobody
local ROOM = 20 -- studs around the middle in which they play
local ROADS = { 26, 40, 56 } -- so far away a road is just right
local TRIES = 26
local APART = 26

local function id(x: number, z: number): number
	return floor(x / CELL) * 65536 + floor(z / CELL)
end

local Glade = {}

function Glade.new(Land: any, good: (number, number, string, boolean?) -> boolean): any
	local covers: { [string]: { [number]: number } } = {}

	-- How much stands in each square, by its height.
	local function cover(land: string): { [number]: number }
		local have = covers[land]
		if not have then
			have = {}
			for _, row in Land:Rows(land) do
				local tall, wide = row.tall or 0, row.wide or 0
				if tall > TALL and not row.far then
					local reach = min(40, max(wide / 2, row.r or 0))
					for x = row.x - reach, row.x + reach, CELL do
						for z = row.z - reach, row.z + reach, CELL do
							local at = id(x, z)
							have[at] = (have[at] or 0) + min(12, tall)
						end
					end
				end
			end
			covers[land] = have
		end
		return have
	end

	return function(x: number, z: number, reach: number, land: string, swims: boolean?): { any }
		local have, found = cover(land), {}
		for turn = 0, TRIES - 1 do
			local a, d = turn * 2.39996, reach * sqrt(turn / TRIES)
			local here = { x = x + sin(a) * d, z = z + cos(a) * d, bad = 0.12 * d } :: any
			if not good(here.x, here.z, land, swims) then
				continue
			end
			local y = Land:Height(here.x, here.z)
			for dx = -ROOM, ROOM, CELL do
				for dz = -ROOM, ROOM, CELL do
					if dx * dx + dz * dz <= ROOM * ROOM then
						here.bad += have[id(here.x + dx, here.z + dz)] or 0
					end
				end
			end
			for side = 0, 5 do
				local b = side * 1.0472
				local px, pz = here.x + sin(b) * ROOM, here.z + cos(b) * ROOM
				here.bad += 2 * max(0, abs(Land:Height(px, pz) - y) - 1.5)
				here.bad += if good(px, pz, land, swims) then 0 else 12
			end
			-- The road from which one sees the most of them.
			local best = 60
			for side = 0, 11 do
				local b = side * 0.5236
				for _, far in ROADS do
					local px, pz = here.x + sin(b) * far, here.z + cos(b) * far
					if Land:Road(px, pz) > 0.6 then
						local hides = max(0, y - Land:Height(px, pz) - 6)
						for t = ROOM * 0.6, far - 4, CELL * 0.75 do
							hides += have[id(here.x + sin(b) * t, here.z + cos(b) * t)] or 0
							hides += 3 * max(0, Land:Height(here.x + sin(b) * t, here.z + cos(b) * t) - y - 1)
						end
						if hides < best then
							best, here.fromX, here.fromZ = hides, px, pz
						end
						break
					end
				end
			end
			here.bad += best
			table.insert(found, here)
		end
		table.sort(found, function(a, b)
			return if a.bad == b.bad then a.x < b.x else a.bad < b.bad
		end)
		local list = {}
		for _, one in found do
			local free = #list < 3
			for _, other in list do
				free = free and (one.x - other.x) ^ 2 + (one.z - other.z) ^ 2 > APART ^ 2
			end
			if free then
				table.insert(list, one)
			end
		end
		return list
	end
end

return Glade
