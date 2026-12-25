--!native
--!optimize 2
--[[
	Ground: the Patchwork as pure numbers, the same on the server and on every client. Other systems ask through the API of
	Land (server and client offer the same functions).

	  Ground.At(x, z) -> land id
	  Ground.Height(x, z) -> studs          where feet stand: the ground, or what lies on it like a hill (the dog of Toon)
	  Ground.Floor(x, z) -> studs           only the ground: what the terrain is made from. Below 0 there is water
	  Ground.Height(x, z, y) -> studs       the same for whoever has their feet at y: what hangs in the air (the dog when he
	                                        stands) counts only for those who are on it, not for those under it. Without y: never
	  Ground.RegisterTop(name, fn(x, z) -> studs | nil, under?, x, z, r)      something large that lies there and is ridden over;
	                                        both sides. under: its lower side, when there is air below it. x, z, r: the circle it
	                                        never leaves; it is asked only there. Without one it is asked in every question
	  Ground.Top(x, z, y?) -> studs | nil
	  Ground.Road(x, z) -> 0..1             how much of a way lies here
	  Ground.Slope(x, z) -> studs a stud
	  Ground.Hour(now) -> 0..24
	  Ground.Field(x, z) -> number          above 0 in the field of blossoms of a land (content/Skies BLOOMS), 1 in its middle
	  Ground.Bloom(x, z) -> slot | nil      what blooms here        Ground.Paw(x, z) -> true in a print of the dog (Toon)

	  Ground.Fine(x, z) -> studs, road, edge      the function itself, for whoever makes the terrain. edge: studs to the edge of
	                                        the nearest road, below 0 on it, 12 where there is none near by
	  Ground.Look(x, z, height, slope, road) -> slot of the terrain (Palette)
	  Ground.Draw(x, z, height, slope, edge, put)      the same as smooth numbers, for whoever draws it with clean edges
	                                        (shared/Drawn): put(key, value, slot) for everything that may lie here; above 0 it does.
	                                        The terrain changes its colour in steps of 4 studs, so Look keeps INNER inside of it

	The words of a land (Pages/<land>, Words) give its ground; roads are laid over it, level from side to side; lands melt into
	each other over BLEND studs at a border, and there lies the seam: two soft rolls of cloth.
	Height and Floor read the ground at the corners of the terrain's own grid and go straight in between, as the engine draws
	it. What was asked once is kept, a piece of 32 studs at a time (128 bytes); Ground.Forget() throws it away.
	A land that is not open yet (Lands.open) has another ground: Fold.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Skies = require(ReplicatedStorage.Content.Skies)
local Fold = require(script.Parent.Fold)
local Pages = require(script.Parent.Pages)
local Palette = require(script.Parent.Palette)
local Seam = require(script.Parent.Seam)
local Words = require(script.Parent.Words)

local noise, abs, clamp, floor, min, max, sqrt =
	math.noise, math.abs, math.clamp, math.floor, math.min, math.max, math.sqrt

local SIDE, HALF, RIM = Lands.SIDE, Lands.SIDE / 2, Lands.HALF
local BLEND = 34 -- studs on each side of a border in which two lands melt
local ROLL = 3.2 -- how high the rolls of a seam are
local SOFT = 12 -- a road goes over into the meadow
local WIDE = 14
local EVERY = 40 -- cells of a road

local Ground = { At = Lands.at, WATER = 0, SEAM = Lands.SEAM / 2 }

type Own = { Height: (number, number) -> (number, number) }

local owns: { [string]: any } = {}

-- A road that ends at another one comes there at its height; before, it climbed or fell over JOIN points.
local JOIN = 5
local function meets(road: any, roads: { any })
	local points, count = road.points, #road.points
	if road.closed or count < 2 then
		return
	end
	for _, last in { false, true } do
		local tip = points[if last then count else 1]
		local best, y = road.wide / 2 + 4, nil
		for _, other in if road.wet[if last then count else 1] then {} else roads do
			local list = other.points
			for i = 1, if other == road then 0 elseif other.closed then #list else #list - 1 do
				local a, b = list[i], list[i % #list + 1]
				local dx, dz = b[1] - a[1], b[2] - a[2]
				local t =
					clamp(((tip[1] - a[1]) * dx + (tip[2] - a[2]) * dz) / max(dx * dx + dz * dz, 1e-3), 0, 1)
				local d = sqrt((tip[1] - a[1] - dx * t) ^ 2 + (tip[2] - a[2] - dz * t) ^ 2)
				if d < best then
					best, y = d, a[3] + (b[3] - a[3]) * t
				end
			end
		end
		if y then
			local much = y - tip[3]
			for k = 0, min(JOIN, count) - 1 do
				local u = 1 - k / JOIN
				local p = points[if last then count - k else 1 + k]
				p[3] += much * u * u * (3 - 2 * u)
			end
		end
	end
end

-- What is quilted into the squares of the quilt, in studs from its line, above 0 inside: around the square, and the figure in its middle.
local function quilted(x: number, z: number): (number, number)
	local u, v = (x * 0.966 + z * 0.259) / 60, (z * 0.966 - x * 0.259) / 60
	local a, b = floor(u), floor(v)
	local n = (a * 7 + b * 13 + a * b * 5) % 8
	local p, q = (u - a - 0.5) * 60, (v - b - 0.5) * 60
	local around = 28.4 - max(abs(p), abs(q))
	local r = sqrt(p * p + q * q)
	if n == 0 or n == 5 then -- a heart
		local side = abs(p) / 16
		return around, 16 * (1 - sqrt(side * side + (q / 14 + 0.1 - 0.8 * sqrt(side)) ^ 2))
	elseif n == 1 or n == 4 then -- a star
		return around, 15 + 4.5 * math.cos(5 * math.atan2(p, q)) - r
	elseif n == 2 or n == 7 then -- a diamond
		return around, 15 - (abs(p) + abs(q)) * 0.707
	end
	return around, 14 + 3.4 * math.cos(6 * math.atan2(p, q)) - r -- a flower
end

-- What is printed on them, in studs from its line, above 0 inside, and its slot: a heart or a star of paler cloth sewn on, dots, slanting
-- stripes, checks; every sixth is plain. Around the figure in the middle the cloth stays free.
local function printed(look: any, x: number, z: number): (number, number)
	local u, v = (x * 0.966 + z * 0.259) / 60, (z * 0.966 - x * 0.259) / 60
	local a, b = floor(u), floor(v)
	local n = (a * 7 + b * 13 + a * b * 5) % 8 -- as in woven: which cloth this square is
	local slot = Palette.Print[if n >= 2 then look.bloom[n % #look.bloom + 1] else look.top]
	local kind = (a * 11 + b * 5 + a * b * 3) % 6
	local around, figure = quilted(x, z)
	if kind <= 1 then
		return figure - 0.5, slot
	elseif kind == 5 then
		return -9, slot
	end
	local p, q = (u - a - 0.5) * 60, (v - b - 0.5) * 60
	local much
	if kind == 2 then
		local row = floor(q / 13)
		local i, j = (p + row % 2 * 7.5) % 15 - 7.5, q % 13 - 6.5
		much = 4.3 - sqrt(i * i + j * j)
	elseif kind == 3 then
		much = 3.7 - abs((p + q) * 0.707 % 15 - 7.5)
	else
		local i, j = abs(p % 24 - 12) - 6, abs(q % 24 - 12) - 6
		much = min(abs(i), abs(j)) * (if i * j > 0 then 1 else -1)
	end
	return min(much, around - 3, -figure - 2), slot
end

-- The quilt is stuffed: between its threads the cloth stands up like a cushion, and every thread lies in a fold. Flat where something
-- wants to stand or play: every place its page names, the beds of the ranches, Pages.calm. -> fn(x, z) -> studs, from the middle of the land
local PUFF, THREAD, AWAY = 2.6, 1.1, 18 -- studs a cushion is high; how deep the figure in it is sewn; from flat to full
local CALM = { bath = 22, champion = 26, hole = 14, gate = 34, seesaw = 34, hill = 92, print = 30, bed = 0 }
local function stuffed(id: string, page: any): (number, number) -> number
	local cells: { [number]: { any } } = {}
	local function calm(x: number, z: number, r: number)
		local far = r + AWAY
		for cx = floor((x - far) / EVERY), floor((x + far) / EVERY) do
			for cz = floor((z - far) / EVERY), floor((z + far) / EVERY) do
				local key = cx * 1000 + cz
				cells[key] = cells[key] or {}
				table.insert(cells[key], { x, z, r })
			end
		end
	end
	for _, row in Words.rows(page.spots .. "\n" .. (page.more or "")) do
		local room = CALM[row[1]] or 30
		if room > 0 then
			calm(row[3] :: any, row[4] :: any, max(room, (tonumber(row[5]) or 0) + 6))
		end
	end
	local land, own = Lands.ById[id], page.calm or {}
	for _, bed in Lands.BEDS do
		if bed.land == id then
			calm(bed.x - land.x, bed.z - land.z, Lands.BED * 0.72)
		end
	end
	for _, one in own.rounds or {} do
		calm(one[1], one[2], one[3])
	end
	local strip = own.strip
	return function(x: number, z: number): number
		local share = 1
		for _, one in cells[floor(x / EVERY) * 1000 + floor(z / EVERY)] or {} do
			local dx, dz = x - one[1], z - one[2]
			share = min(share, (sqrt(dx * dx + dz * dz) - one[3]) / AWAY)
		end
		if strip then
			share = min(share, max(abs(z) - strip[3], strip[1] - x, x - strip[2]) / AWAY)
		end
		if share <= 0 then
			return 0
		end
		local around, figure = quilted(x + land.x, z + land.z)
		local u = clamp((around + 1.6) / 13, 0, 1) -- 0 on the thread between two squares
		local fold = clamp(1 - abs(figure) / 5, 0, 1)
		return share * share * (3 - 2 * share) * (PUFF * (u * (2 - u) - 0.72) - THREAD * fold * fold * u)
	end
end

-- One land with its roads: Height(x, z) -> studs, road. x and z from the middle of the land.
local function build(id: string, rest: () -> ()): any
	local page = Pages[id]
	local field = Words.ground(page.ground, rest)
	local cells: { [number]: { any } } = {}
	local roads = {}
	for _, road in Words.roads(page.roads) do
		local wide = (page.wide and page.wide[road.name]) or page.wide and page.wide.all or WIDE
		if wide <= 0 then -- a rail: things lie there, the ground does not change
			continue
		end
		local points, count = road.points, #road.points
		local raw, wet = {}, {}
		for i, p in points do
			raw[i] = field.Height(p[1], p[2])
			wet[i] = raw[i] < 1
			if i % 40 == 0 then
				rest()
			end
		end
		-- Hills and hollows of a road are gentler than those of the meadow. Over water there is no road, but a bridge.
		for i, p in points do
			local sum, weight = 0, 0
			for k = -3, 3 do
				local j = if road.closed then (i + k - 1) % count + 1 else clamp(i + k, 1, count)
				if not wet[j] then
					local w = 4 - abs(k)
					sum += raw[j] * w
					weight += w
				end
			end
			p[3] = if weight > 0 then max(sum / weight, 2) else 2
		end
		table.insert(
			roads,
			{ name = road.name, points = points, closed = road.closed, wide = wide, wet = wet }
		)
	end
	for _, road in roads do
		meets(road, roads)
		rest()
	end
	for _, road in roads do
		local points, count, wet, wide = road.points, #road.points, road.wet, road.wide
		for i = 1, if road.closed then count else count - 1 do
			local j = i % count + 1
			if i % 20 == 0 then
				rest()
			end
			if not (wet[i] or wet[j]) then
				local segment = Words.segments({ points[i], points[j] }, false)[1]
				if segment then
					local reach = wide / 2 + SOFT
					local a, b = points[i], points[j]
					for cx = floor((min(a[1], b[1]) - reach) / EVERY), floor((max(a[1], b[1]) + reach) / EVERY) do
						for cz = floor((min(a[2], b[2]) - reach) / EVERY), floor((max(a[2], b[2]) + reach) / EVERY) do
							local key = cx * 1000 + cz
							cells[key] = cells[key] or {}
							table.insert(cells[key], { segment, wide / 2 })
						end
					end
				end
			end
		end
	end
	local own = { roads = roads, field = field }
	local puff = if Palette.Of[id].weave == "quilt" then stuffed(id, page) else nil
	function own.Height(x: number, z: number): (number, number, number)
		local h = field.Height(x, z)
		if puff and h > 3 then
			h += puff(x, z) * min((h - 3) / 5, 1)
		end
		local near = cells[floor(x / EVERY) * 1000 + floor(z / EVERY)]
		if not near then
			return h, 0, SOFT
		end
		local best, y = math.huge, 0
		for _, one in near do
			local s = one[1]
			local px, pz = x - s[1], z - s[2]
			local t = clamp((px * s[4] + pz * s[5]) * s[7], 0, 1)
			local dx, dz = px - s[4] * t, pz - s[5] * t
			local d = sqrt(dx * dx + dz * dz) - one[2]
			if d < best then
				best, y = d, s[3] + s[6] * t
			end
		end
		if best >= SOFT then
			return h, 0, SOFT
		end
		local w = Words.share(max(best, 0), 0, SOFT)
		return h + (y - 0.4 - h) * w, clamp(0.5 - best / 6, 0, 1), best
	end
	return own
end

local function nothing() end

-- With rest a land that nobody stands in yet is read a little at a time; who could not wait meanwhile was faster, and his is the one.
local function ownOf(id: string, rest: (() -> ())?): any
	local own = owns[id]
	if not own then
		own = build(id, rest or nothing)
		if owns[id] then
			return owns[id]
		end
		owns[id] = own
	end
	return own
end
Ground.Own = ownOf

local grid: { [number]: any } = {} -- [column * 10 + row] = land
for _, land in Lands.List do
	grid[land.at[1] * 10 + land.at[2]] = land
end

local OPEN = Lands.OPEN
local function one(east: number, south: number, x: number, z: number): (number, number, number)
	local id = grid[east * 10 + south].id
	if not OPEN[id] then
		return Fold.Height(x, z), 0, SOFT
	end
	return ownOf(id).Height(x - east * SIDE, z - south * SIDE)
end

-- Two lands that are both folded are not sewn together yet.
local function sewn(east: number, south: number, x: number, z: number): boolean
	return OPEN[grid[east * 10 + south].id] or OPEN[grid[x * 10 + z].id]
end

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

function Ground.Fine(x: number, z: number): (number, number, number)
	local east, south = clamp(floor(x / SIDE + 0.5), -1, 1), clamp(floor(z / SIDE + 0.5), -1, 1)
	local lx, lz = x - east * SIDE, z - south * SIDE
	local ax, az = HALF - abs(lx), HALF - abs(lz) -- studs to the border; below 0 outside the map
	local h, road, edge = one(east, south, x, z)
	local nx = if ax < BLEND then east + (if lx > 0 then 1 else -1) else 9
	local nz = if az < BLEND then south + (if lz > 0 then 1 else -1) else 9
	local inx, inz = abs(nx) <= 1, abs(nz) <= 1
	if inx or inz then
		local wx = if inx then 0.5 - 0.5 * smooth(clamp(ax / BLEND, 0, 1)) else 0
		local wz = if inz then 0.5 - 0.5 * smooth(clamp(az / BLEND, 0, 1)) else 0
		local sum, way = h * (1 - wx) * (1 - wz), road * (1 - wx) * (1 - wz)
		if inx then
			local a, b = one(nx, south, x, z)
			sum += a * wx * (1 - wz)
			way += b * wx * (1 - wz)
		end
		if inz then
			local a, b = one(east, nz, x, z)
			sum += a * (1 - wx) * wz
			way += b * (1 - wx) * wz
		end
		if inx and inz then
			local a, b = one(nx, nz, x, z)
			sum += a * wx * wz
			way += b * wx * wz
		end
		h, road = sum, way
		-- the seam: a roll of cloth on each side, a crease where the thread pulls
		local near = min(
			if inx and sewn(east, south, nx, south) then ax else 1e9,
			if inz and sewn(east, south, east, nz) then az else 1e9
		)
		if near < Ground.SEAM then
			local u = near / Ground.SEAM
			h += ROLL * 4 * u * (1 - u) * (1 - clamp(road * 1.6, 0, 1))
		end
	end
	-- The Patchwork hangs over its edge like a blanket over a bed.
	local out = -min(ax, az)
	if out > 0 then
		local fall = smooth(clamp(out / 60, 0, 1))
		h += (-150 - h) * fall
		road, edge = 0, SOFT
	end
	return h, road, edge
end

function Ground.Slope(x: number, z: number): number
	return max(
		abs(Ground.Floor(x + 4, z) - Ground.Floor(x - 4, z)),
		abs(Ground.Floor(x, z + 4) - Ground.Floor(x, z - 4))
	) / 8
end

local BED, SEAM = Palette.BED, Palette.SEAM

local INNER = 0.03 -- of a noise: about 4 studs

-- How much of the i-th bloom of a land lies here; above 0 it is there. Swathes of flowers, squares of a quilt, strokes of a brush.
local function woven(look: any, i: number, x: number, z: number): number
	local weave = look.weave
	if weave == "quilt" then -- squares of 60 studs, a little askew; a quarter of them is plain
		local u, v = (x * 0.966 + z * 0.259) / 60, (z * 0.966 - x * 0.259) / 60
		local a, b = floor(u), floor(v)
		local n = (a * 7 + b * 13 + a * b * 5) % 8
		u -= a
		v -= b
		local inside = min(u, 1 - u, v, 1 - v) - 0.03 -- a gap between two squares, for the thread
		return if n >= 2 and n % #look.bloom + 1 == i then inside * 0.5 else -abs(inside) * 0.5 - 0.01
	end
	local across, along = 104, 104
	if weave == "strokes" then
		x, z = x * 0.8 + z * 0.6, z * 0.8 - x * 0.6
		across, along = 120, 15
	end
	return noise(x / across + 31.7 * i, z / along - 17.3 * i, 2.9 * i) - 0.3 - (look.rare or 0)
end

-- What a spoon has drawn into the glaze of Jelly: here and there a swirl as on a lolly, in studs from its line, above 0 inside.
local SWIRL, ARM = 104, 21 -- studs from one to the next at most; from arm to arm
local function swirled(x: number, z: number): number
	local a, b = floor(x / SWIRL), floor(z / SWIRL)
	local n = (a * 73 + b * 151 + a * b * 31) % 100
	if n > 74 then
		return -1
	end
	local r = 25 + n % 14
	local room = SWIRL - 2 * r - 6
	local p = x - a * SWIRL - r - 3 - room * (n % 17 / 17)
	local q = z - b * SWIRL - r - 3 - room * (n % 11 / 11)
	local far = sqrt(p * p + q * q)
	local turn = if n % 2 == 0 then 1 else -1
	return min(r - far, ARM / 6 * math.sin(2 * math.pi * far / ARM + turn * math.atan2(q, p)))
end

-- The second green of a meadow; where a land has three, it is the dark one on the slopes, so that one sees the hills.
local function dark(look: any, x: number, z: number, slope: number): number
	if look.clover then
		local wide = noise(x / 150 + 7.7, z / 150, 3.3) + 0.1 * noise(x / 24, z / 24, 1.9)
		return max(slope - 0.34 - 0.12 * noise(x / 21, z / 21, 4.4), -0.3 - wide)
	end
	return noise(x / 88, z / 88, 5.3) + 0.14 * noise(x / 34, z / 34, 8.8) - 0.17
end

-- And the third: few and wide glades.
local function light(x: number, z: number): number
	return noise(x / 150 + 7.7, z / 150, 3.3) + 0.1 * noise(x / 24, z / 24, 1.9) - 0.21
end

-- Where the dog of Toon came from: his prints in the grass, from the east gate to his bed. { x, z, size, the way he went in degrees }
local PAWS = {
	{ 478, -52, 27, 188 },
	{ 412, -96, 27, 176 },
	{ 350, -58, 27, 190 },
	{ 262, -98, 27, 172 },
	{ 214, -44, 27, 200 },
}

-- Above 0 where the grass is pressed down by one of them: a pad and four toes.
local function pressed(x: number, z: number): number
	if x < 170 or x > 520 or z < -140 or z > 0 then
		return -1
	end
	local best = -1
	for _, paw in PAWS do
		local dx, dz, size = x - paw[1], z - paw[2], paw[3]
		if dx * dx + dz * dz < size * size * 2.6 then
			local a = math.rad(paw[4])
			local on, side =
				(dx * math.cos(a) + dz * math.sin(a)) / size, (dz * math.cos(a) - dx * math.sin(a)) / size
			best = max(best, 0.5 - 0.5 * sqrt(((on + 0.2) / 0.52) ^ 2 + (side / (0.7 - 0.25 * on)) ^ 2))
			for toe = -1.5, 1.5 do
				local far = 0.86 - 0.12 * toe * toe
				best = max(best, 0.2 - sqrt((on - far) ^ 2 + (side - toe * 0.52) ^ 2))
			end
		end
	end
	return best
end

-- The field of blossoms of a land: above 0 inside of it, and how much of the swirl lies here.
local FIELD = Skies.BLOOMS
local function field(id: string, lx: number, lz: number): (number, number)
	local at = FIELD[id]
	if not at then
		return -1, -1
	end
	local dx, dz = lx - at.x, lz - at.z
	local r = at.r - 6
	local far = dx * dx + dz * dz
	if far > (r * 1.2) ^ 2 then
		return -1, -1
	end
	far = sqrt(far)
	local a = math.atan2(dz, dx)
	local rim = 1 + 0.055 * math.sin(a * 7 + 1) + 0.03 * math.sin(a * 3)
	return (rim - far / r) * 0.9, (math.sin(2 * a - far / 9.5) - 0.25) * 0.3 * min(1, far / 14)
end

-- 0 at its rim to about 1 in its middle, below 0 outside.
function Ground.Field(x: number, z: number): number
	local id = Ground.At(x, z)
	if not FIELD[id] or not OPEN[id] then
		return -1
	end
	local land = Lands.ById[id]
	return (field(id, x - land.x, z - land.z))
end

function Ground.Paw(x: number, z: number): boolean
	return pressed(x, z) > 0
end

-- The colour that blooms here, or nil. Its rim is loose: there the flowers stand farther apart.
function Ground.Bloom(x: number, z: number): number?
	local id = Ground.At(x, z)
	local look = Palette.Of[id]
	if Ground.Field(x, z) > 0 then
		return Palette.Field[id][1]
	end
	for i, slot in if OPEN[id] then look.bloom or {} else {} do
		local much = woven(look, i, x, z)
		if much > -0.03 then
			local a, b = floor(x / 4), floor(z / 4) -- one number for each voxel
			local dice = (a * 12.9898 + b * 78.233) % 1 * 43.7585 % 1
			return if look.weave ~= "spots" or dice < 0.45 + much * 14 then slot else nil
		end
	end
	return nil
end

-- A wall of the quilt is a pile of blankets, seen from the side: above 0 the darker ones. Each is 13 studs thick, more or less.
local function folded(x: number, z: number, h: number): number
	return 0.3 * math.sin(h * 0.24 + 1.4 * noise(x / 70, z / 70, 6.1))
end

-- How far a bank goes up from the water: on a steep one higher than one voxel, or it breaks into dots.
local function bank(slope: number): number
	return 1.4 + 5.4 * min(slope, 1.4)
end

-- The land here, the place in it, and the studs to the nearest seam. The rim of the map is a border too, but nothing is sewn on there.
local function where(x: number, z: number): (string, number, number, number)
	local east, south = clamp(floor(x / SIDE + 0.5), -1, 1), clamp(floor(z / SIDE + 0.5), -1, 1)
	local lx, lz = x - east * SIDE, z - south * SIDE
	return grid[east * 10 + south].id,
		lx,
		lz,
		min(
			if abs(x) < RIM - HALF then HALF - abs(lx) else 1e9,
			if abs(z) < RIM - HALF then HALF - abs(lz) else 1e9
		)
end

-- The four seasons of the palette, between its rivers.
local function season(look: any, lx: number, lz: number): string
	if not look.winter then
		return "top"
	elseif abs(lx) > abs(lz) then
		return if lx < 0 then "top" else "autumn"
	end
	return if lz < 0 then "winter" else "summer"
end

-- The lawn of a home, mown in stripes from its gate to its back: studs inside it | nil, and where it is the lighter green (> 0).
local LAWN, STRIPE, SQUARE = 48, 8, 552
local function mown(x: number, z: number): (number?, number)
	if abs(max(abs(x), abs(z)) - SQUARE) > LAWN + 6 then
		return nil, 0
	end
	for _, site in Lands.SITES do
		local dx, dz = x - site.x, z - site.z
		if abs(dx) < LAWN + 6 and abs(dz) < LAWN + 6 then
			local across = abs(dx) % (2 * STRIPE) -- a light one lies in the middle, where the path of the gate runs
			return LAWN - sqrt(dx * dx + dz * dz), STRIPE / 2 - abs((across + STRIPE) % (2 * STRIPE) - STRIPE)
		end
	end
	return nil, 0
end

function Ground.Look(x: number, z: number, h: number, slope: number, road: number): number
	local id, lx, lz, near = where(x, z)
	local look = Palette.Of[id]
	if not OPEN[id] then
		return if Fold.depth(x, z) < Ground.SEAM - 3 then SEAM else Fold.look(x, z, look)
	elseif road > 0.95 then
		return look.road
	end
	if near < Seam.REACH then
		local inside, cloth, within, pattern = Seam.patch(x, z)
		if inside > 0 and h > 0.5 then
			return if within > 0 then pattern else cloth
		elseif near < Ground.SEAM - 3 then
			return SEAM
		end
	end
	if h < -1.2 then
		return BED
	elseif h < bank(slope) - 2.5 * slope then
		return look.shore
	elseif slope > 1.15 and h > look.low then
		return if look.weave == "quilt" and folded(x, z, h) < 0 then look.top else look.cliff
	end
	local when = season(look, lx, lz)
	if when ~= "top" then
		return if when == "summer" and dark(look, x, z, slope) > INNER then look.top else look[when]
	end
	if id == "toon" then
		if pressed(x, z) > 0.1 then
			return look.cliff
		end
		local lawn, light_ = mown(x, z)
		if lawn and lawn > 0 then
			return if light_ > 0 then look.clover else look.top
		end
	end
	local much, swirl = field(id, lx, lz)
	if much > 0 and h > 2 then
		return Palette.Field[id][if swirl > 0 then 2 else 1]
	end
	if h > 4 then
		for i, slot in look.bloom or {} do
			if woven(look, i, x, z) > INNER then
				return slot
			end
		end
	end
	if dark(look, x, z, slope - 0.1) > INNER then -- further in on a slope, where 0.03 are less than a stud: else it shows as teeth beside the drawn one
		return look.patch
	end
	return if look.clover and light(x, z) > INNER then look.clover else look.top
end

local VERGE = 7.5 -- studs from the edge of a road

-- A patch on the seam: nothing grows on cloth.
function Ground.Patch(x: number, z: number): boolean
	local _, _, _, near = where(x, z)
	return near < Seam.REACH and (Seam.patch(x, z)) > -1
end

-- Keys: 10 the plain meadow beside a road, over the sand of the terrain, which runs out by a voxel or two; 11 a lawn and 12 the dark stripes over it, 198 the line around it;
-- 280 what is printed on the quilt, 600 a patch over the seam and 700 its pattern; 100 greens, 200 what blooms, 290 the field of blossoms, 300 prints in it, 400 the bank, 500 the road, each lies over those before it; + the slot where it is one of several.
function Ground.Draw(
	x: number,
	z: number,
	h: number,
	slope: number,
	edge: number,
	put: (number, number, number) -> (),
	all: boolean? -- the plain meadow everywhere, not only beside the roads (the coarse tiles of the distance)
)
	local id, lx, lz, near = where(x, z)
	local look = Palette.Of[id]
	if not OPEN[id] then
		Fold.draw(x, z, look, put)
		return
	end
	local seam = near - Ground.SEAM + 3
	local steep = max(slope, 0.2)
	put(500, 0.8 - edge, look.road)
	local plain = season(look, lx, lz)
	if all then
		put(10, h - 0.4, if plain == "top" then look.top else look[plain])
	elseif edge < 11 then
		put(10, min(VERGE - edge, seam), if plain == "top" then look.top else look[plain])
	end
	if near < Seam.REACH then
		local inside, cloth, within, pattern = Seam.patch(x, z)
		if inside > -1e8 then
			put(600, min(inside, edge - 3, 2 * h - 1), cloth)
			put(700, min(within, edge - 5, 2 * h - 3), pattern)
		end
	end
	put(400, min((bank(slope) - h) / steep, (h + 2.5) / steep, seam), look.shore)
	-- a cliff has a colour of its own, but the bank of a brook is none
	local cliff = min((slope - 1.05) * 0.4, (h - look.low) * 0.1)
	local free = min(-cliff, seam * 0.02, (h - bank(slope)) / steep * 0.04) -- and nothing grows on it
	local fold = if look.weave == "quilt" then folded(x, z, h) else 1
	put(100 + look.cliff, min(cliff, seam * 0.02, fold), look.cliff)
	if fold < 1 then
		put(100 + look.top, min(cliff, seam * 0.02, -fold), look.top)
	end
	if plain ~= "top" then
		if plain == "summer" then
			put(100 + look.top, min(dark(look, x, z, slope), free), look.top)
		end
		return
	end
	if id == "toon" then
		local lawn, stripe = mown(x, z)
		if lawn then
			-- the light one goes through below the dark ones: between two that only touch, the terrain looked out at the rim
			put(11, lawn, look.clover)
			put(12, min(lawn, -stripe), look.top)
			lawn *= 0.02 -- in the measure of the noises around it: where hundredths meet studs, a curve bends the wrong way
			put(198, lawn, 0)
			free = min(free, -lawn)
		end
	end
	-- Skins of one height must not lie in each other, or they flicker: the first one wins, as in Ground.Look.
	local patch = dark(look, x, z, slope)
	put(100 + look.patch, min(patch, free), look.patch)
	if look.clover then
		put(100 + look.clover, min(light(x, z), free, -patch), look.clover)
	end
	local others = 1e9
	for i, slot in look.bloom or {} do
		local here = woven(look, i, x, z)
		put(200 + slot, min(here, others, free, (h - 4) * 0.1), slot)
		others = min(others, -here)
	end
	local much, swirl = field(id, lx, lz)
	if much > -0.3 then
		much = min(much, free * 25)
		put(290, much, Palette.Field[id][1])
		put(291, min(much, swirl), Palette.Field[id][2])
	end
	if id == "jelly" and free > 0 and h > 4 and slope < 0.5 then
		put(295, swirled(x, z), 0)
	end
	if look.weave == "quilt" then -- slot 0: only its stitches
		if free > 0 and h > 4 then
			local around, figure = quilted(x, z)
			put(292, around, 0)
			put(293, figure, 0)
			if much <= -0.3 then
				local print_, slot = printed(look, x, z)
				put(280, min(print_, free * 25, h - 4), slot)
			end
		end
	end
	if id == "toon" then
		put(300 + look.cliff, min(pressed(x, z), free), look.cliff)
	end
end

-- ─── What was asked once ────────────────────────────────────────────────────────

local N, STUD = 32, 4
local WIDTH = N * STUD
local FINE = 64 -- a height is kept in steps of a sixty-fourth of a stud
local kept: { [number]: buffer } = {}
-- A square nobody has made ahead comes in pieces of 32 studs, each when somebody asks there: all 1,024 heights at once were a jolt of
-- 2 ms here and 10 on a phone, once for every square one rides into.
local PIECE, PIECES = 8, 16
local begun: { [number]: { heights: buffer, done: { boolean }, count: number } } = {}

-- Corners lie in the middle of the voxels: x = 4 i + 2.
local function piece(cx: number, cz: number, pi: number, pj: number): buffer
	local key = cx * 4096 + cz
	local square = begun[key]
	if not square then
		square = { heights = buffer.create(N * N * 2), done = table.create(PIECES, false), count = 0 }
		begun[key] = square
	end
	local bi, bj = pi // PIECE, pj // PIECE
	local n = bi * (N // PIECE) + bj + 1
	local have = square.heights
	if not square.done[n] then
		for i = bi * PIECE, bi * PIECE + PIECE - 1 do
			for j = bj * PIECE, bj * PIECE + PIECE - 1 do
				local h = Ground.Fine(cx * WIDTH + i * STUD + 2, cz * WIDTH + j * STUD + 2)
				buffer.writei16(have, (i * N + j) * 2, clamp(floor(h * FINE + 0.5), -32768, 32767))
			end
		end
		square.done[n] = true
		square.count += 1
		if square.count == PIECES then
			kept[key], begun[key] = have, nil
		end
	end
	return have
end

function Ground.Forget()
	table.clear(kept)
	table.clear(begun)
end

-- The writer of the terrain has them already.
function Ground.Keep(cx: number, cz: number, heights: buffer)
	local key = cx * 4096 + cz
	kept[key], begun[key] = heights, nil
end

local function corner(i: number, j: number): number
	local cx, cz = floor(i / N), floor(j / N)
	local pi, pj = i - cx * N, j - cz * N
	local have = kept[cx * 4096 + cz] or piece(cx, cz, pi, pj)
	return buffer.readi16(have, (pi * N + pj) * 2) / FINE
end

function Ground.Floor(x: number, z: number): number
	local u, v = (x - 2) / STUD, (z - 2) / STUD
	local i, j = floor(u), floor(v)
	u -= i
	v -= j
	local cx, cz = floor(i / N), floor(j / N)
	local a, b, c, d
	local pi, pj = i - cx * N, j - cz * N
	local have = kept[cx * 4096 + cz]
	if have and pi < N - 1 and pj < N - 1 then
		local at = (pi * N + pj) * 2
		a, b = buffer.readi16(have, at) / FINE, buffer.readi16(have, at + N * 2) / FINE
		c, d = buffer.readi16(have, at + 2) / FINE, buffer.readi16(have, at + N * 2 + 2) / FINE
	else
		a, b, c, d = corner(i, j), corner(i + 1, j), corner(i, j + 1), corner(i + 1, j + 1)
	end
	return (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v
end

function Ground.Road(x: number, z: number): number
	local _, road = Ground.Fine(x, z)
	return road
end

-- ─── What lies on the ground and is ridden over like a hill ─────────────────────

type Top = { name: string, fn: (number, number) -> (number?, number?), x: number, z: number, r: number }
local tops: { Top } = {}

-- fn(x, z) -> studs | nil, under | nil. Both sides must say the same.
function Ground.RegisterTop(
	name: string,
	fn: (number, number) -> (number?, number?),
	x: number?,
	z: number?,
	r: number?
)
	local top = { name = name, fn = fn, x = x or 0, z = z or 0, r = if r then r * r else math.huge }
	for i, one in tops do
		if one.name == name then
			tops[i] = top
			return
		end
	end
	table.insert(tops, top)
end

function Ground.Top(x: number, z: number, y: number?): number?
	local best = nil
	for _, one in tops do
		local dx, dz = x - one.x, z - one.z
		if dx * dx + dz * dz < one.r then
			local top, under = one.fn(x, z)
			if top and (not best or top > best) and (not under or (y and y > (top + under) / 2)) then
				best = top
			end
		end
	end
	return best
end

function Ground.Height(x: number, z: number, y: number?): number
	local h, top = Ground.Floor(x, z), Ground.Top(x, z, y)
	return if top and top > h then top else h
end

function Ground.Hour(now: number): number
	return now % Lands.DAY / Lands.DAY * 24
end

return Ground
