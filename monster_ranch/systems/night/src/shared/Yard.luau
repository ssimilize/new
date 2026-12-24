--[[
	Yard: the ways up the hill, laid round what stands there. Pure. One field of steps from the bell over a grid of 2 studs, one for the small
	(kitten, horse: a horse stands in their way) and one for the large (a house steps over a horse); from each gate one walks downhill in it.

	  Yard.new({ bell = { x, z }, gates = { { x, z } }, things = { { x, z, size 0..3, wide? } }, path? = (x, z) -> boolean }, pause?) -> yard
	        pause() is called after each field and each way: 20 ms on a PC is too long for one frame
	  yard[1].small, yard[1].large = way       way = { points = { { x, z, d } }, long, knocks }      d = studs still to go; the gate first
	        knocks = something is walled in: they knock politely, the hedge bows. There is always a way.
	  Yard.at(way, d) -> x, z, dx, dz          where one is with d studs to go, and which way one looks
	  Yard.near(way, x, z) -> d, off           the place of the way nearest to a spot, and how far off it is
	They like to walk on paths: a stud of it counts as 0.6.
]]

local Yard = {}

local STEP, COUNT = 2, 62 -- 124 studs, a little more than a home
local HALF = STEP * COUNT / 2
local WIDE = { 0, 6, 18, 24 } -- by size + 1, when nobody says how wide it is; a hill thing is a pillar one goes round
local ROOM = { small = 1.5, large = 5 } -- half the walker
local KNOCK, PATH = 60, 0.6
local POINTS = 24
local abs, floor, sqrt, huge = math.abs, math.floor, math.sqrt, math.huge

local NEXT = {
	{ 1, 0, 1 },
	{ -1, 0, 1 },
	{ 0, 1, 1 },
	{ 0, -1, 1 },
	{ 1, 1, 1.4142 },
	{ 1, -1, 1.4142 },
	{ -1, 1, 1.4142 },
	{ -1, -1, 1.4142 },
}

local function cell(self: any, x: number, z: number): number
	local a = math.clamp(floor((x - self.x + HALF) / STEP), 0, COUNT - 1)
	local b = math.clamp(floor((z - self.z + HALF) / STEP), 0, COUNT - 1)
	return b * COUNT + a + 1
end

local function middle(self: any, index: number): (number, number)
	local a, b = (index - 1) % COUNT, (index - 1) // COUNT
	return self.x - HALF + (a + 0.5) * STEP, self.z - HALF + (b + 0.5) * STEP
end

-- What a step into each cell costs.
local function ground(self: any, options: any, from: number, room: number): { number }
	local cost = table.create(COUNT * COUNT, 1)
	if options.path then
		for index = 1, COUNT * COUNT do
			if options.path(middle(self, index)) then
				cost[index] = PATH
			end
		end
	end
	for _, thing in options.things do
		if thing.size >= from then
			local r = (thing.wide or WIDE[thing.size + 1]) / 2 + room
			for z = thing.z - r, thing.z + r, STEP do
				for x = thing.x - r, thing.x + r, STEP do
					if abs(x - self.x) < HALF and abs(z - self.z) < HALF then
						local index = cell(self, x, z)
						local mx, mz = middle(self, index)
						if (mx - thing.x) ^ 2 + (mz - thing.z) ^ 2 <= r * r then
							cost[index] = KNOCK
						end
					end
				end
			end
		end
	end
	return cost
end

-- Steps to the bell from everywhere (Dijkstra with a heap of pairs).
local function field(self: any, cost: { number }): { number }
	local far = table.create(COUNT * COUNT, huge)
	local start = cell(self, self.x, self.z)
	far[start] = 0
	local keys, items, size = { 0 }, { start }, 1
	while size > 0 do
		local d, at = keys[1], items[1]
		local lastKey, lastItem = keys[size], items[size]
		size -= 1
		local hole = 1
		while hole * 2 <= size do
			local child = hole * 2
			if child < size and keys[child + 1] < keys[child] then
				child += 1
			end
			if keys[child] >= lastKey then
				break
			end
			keys[hole], items[hole] = keys[child], items[child]
			hole = child
		end
		keys[hole], items[hole] = lastKey, lastItem
		if d <= far[at] then
			local a, b = (at - 1) % COUNT, (at - 1) // COUNT
			for _, step in NEXT do
				local na, nb = a + step[1], b + step[2]
				if na >= 0 and na < COUNT and nb >= 0 and nb < COUNT then
					local to = nb * COUNT + na + 1
					local new = d + step[3] * (cost[at] + cost[to]) / 2
					if new < far[to] - 1e-6 then
						far[to] = new
						size += 1
						local up = size
						while up > 1 and keys[up // 2] > new do
							keys[up], items[up] = keys[up // 2], items[up // 2]
							up //= 2
						end
						keys[up], items[up] = new, to
					end
				end
			end
		end
	end
	return far
end

local function thin(points: { any }, slack: number): { any }
	local keep = { [1] = true, [#points] = true }
	local function cut(a: number, b: number)
		local worst, at = slack, nil
		local ax, az, bx, bz = points[a][1], points[a][2], points[b][1], points[b][2]
		local long = math.max(sqrt((bx - ax) ^ 2 + (bz - az) ^ 2), 1e-6)
		for i = a + 1, b - 1 do
			local off = abs((bx - ax) * (points[i][2] - az) - (bz - az) * (points[i][1] - ax)) / long
			if off > worst then
				worst, at = off, i
			end
		end
		if at then
			keep[at] = true
			cut(a, at)
			cut(at, b)
		end
	end
	cut(1, #points)
	local list = {}
	for i, point in points do
		if keep[i] then
			table.insert(list, point)
		end
	end
	return list
end

local function walk(self: any, cost: { number }, far: { number }, gate: any): any
	local at = cell(self, gate.x, gate.z)
	local points, knocks = { { gate.x, gate.z } }, false
	while far[at] > 0 do
		knocks = knocks or cost[at] == KNOCK
		local a, b = (at - 1) % COUNT, (at - 1) // COUNT
		local best, to = huge, nil
		for _, step in NEXT do
			local na, nb = a + step[1], b + step[2]
			if na >= 0 and na < COUNT and nb >= 0 and nb < COUNT then
				local index = nb * COUNT + na + 1
				local whole = far[index] + step[3] * (cost[at] + cost[index]) / 2
				if far[index] < far[at] and whole < best then
					best, to = whole, index
				end
			end
		end
		at = to
		table.insert(points, { middle(self, at) })
	end
	points[#points] = { self.x, self.z }
	local slack = 0.9
	local line = thin(points, slack)
	while #line > POINTS do
		slack *= 1.4
		line = thin(points, slack)
	end
	local long = 0
	line[#line][3] = 0
	for i = #line - 1, 1, -1 do
		long += sqrt((line[i][1] - line[i + 1][1]) ^ 2 + (line[i][2] - line[i + 1][2]) ^ 2)
		line[i][3] = long
	end
	return { points = line, long = long, knocks = knocks }
end

function Yard.new(options: any, pause: (() -> ())?): { any }
	local rest = pause or function() end
	local self = { x = options.bell.x, z = options.bell.z }
	local yard = {}
	for name, from in { small = 1, large = 2 } do
		local cost = ground(self, options, from, ROOM[name])
		local far = field(self, cost)
		rest()
		for index, gate in options.gates do
			yard[index] = yard[index] or {}
			yard[index][name] = walk(self, cost, far, gate)
			rest()
		end
	end
	return yard
end

function Yard.at(way: any, d: number): (number, number, number, number)
	local points = way.points
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if d >= b[3] or i == #points then
			local long = math.max(a[3] - b[3], 1e-6)
			local share = math.clamp((a[3] - d) / long, 0, 1)
			return a[1] + (b[1] - a[1]) * share,
				a[2] + (b[2] - a[2]) * share,
				(b[1] - a[1]) / long,
				(b[2] - a[2]) / long
		end
	end
	return points[1][1], points[1][2], 0, 1
end

function Yard.near(way: any, x: number, z: number): (number, number)
	local best, place = huge, 0
	for i = 2, #way.points do
		local a, b = way.points[i - 1], way.points[i]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local share =
			math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / math.max(dx * dx + dz * dz, 1e-6), 0, 1)
		local off = sqrt((a[1] + dx * share - x) ^ 2 + (a[2] + dz * share - z) ^ 2)
		if off < best then
			best, place = off, a[3] + (b[3] - a[3]) * share
		end
	end
	return place, best
end

return Yard
