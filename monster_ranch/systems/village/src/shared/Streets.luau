--!strict
--[[
	Streets: the ways of a ranch, from door to door, to the gate and to what the shops like (design/wild/home/TOGETHER.md 5). Pure:
	nothing is saved but the day each one came, so a house that moves takes its way along, and it is young again.

	Nobody can be in the way of a way: it goes round things and nest, and where there is no other way it goes on under them.

		Streets.lay(pieces, shops, day, likes?) -> {
			ways = { { who, look = 1..4, points = { { x, z } } } }      look: Config.WAY.LOOKS; younger than the first one is not seen
			lamps = { { x, z } }                                      at the bends of old ways
			lines = { { a = who, b = who } }                          washing between two old shops that look at each other
		}
		likes = { [who] = slot }        what each one likes, when somebody knows it already (Rules.likes)
		Streets.door(spot) -> x, z      in front of the door
]]

local systems = game:GetService("ReplicatedStorage").Systems
local HomeConfig = require(systems.Home.Config)
local Config = require(script.Parent.Config).WAY
local Match = require(script.Parent.Match)
local Rules = require(script.Parent.Rules)

export type Way = { who: string, look: number, points: { { number } } }

local Streets = {}

local CELL = Config.CELL
local HALF = HomeConfig.FENCE // CELL
local SIDE = HALF * 2 + 1
local CELLS = SIDE * SIDE
local STEPS = {
	{ 0, 1, 10 },
	{ 1, 0, 10 },
	{ 0, -1, 10 },
	{ -1, 0, 10 },
	{ 1, 1, 14 },
	{ 1, -1, 14 },
	{ -1, -1, 14 },
	{ -1, 1, 14 },
}

local function cellOf(x: number, z: number): number
	local i = math.clamp(math.round(x / CELL), -HALF, HALF) + HALF
	local j = math.clamp(math.round(z / CELL), -HALF, HALF) + HALF
	return j * SIDE + i + 1
end

local function placeOf(cell: number): (number, number)
	return ((cell - 1) % SIDE - HALF) * CELL, ((cell - 1) // SIDE - HALF) * CELL
end

function Streets.door(spot: Match.Spot): (number, number)
	local x, z = Match.front(spot)
	local far = spot.wide + Config.DOOR
	return spot.x + x * far, spot.z + z * far
end

-- ─── The ground ──────────────────────────────────────────────────────────────────────

-- [cell] = true: something stands there; false: beyond the fence
local function ground(yard: Match.Yard): { [number]: boolean }
	local held = {}
	local function circle(x: number, z: number, r: number)
		for i = math.floor((x - r) / CELL), math.ceil((x + r) / CELL) do
			for j = math.floor((z - r) / CELL), math.ceil((z + r) / CELL) do
				if
					math.abs(i) <= HALF
					and math.abs(j) <= HALF
					and (i * CELL - x) ^ 2 + (j * CELL - z) ^ 2 < r * r
				then
					held[cellOf(i * CELL, j * CELL)] = true
				end
			end
		end
	end
	for _, spot in yard do
		if spot.ground then
			circle(spot.x, spot.z, spot.wide + 0.5)
		end
	end
	circle(HomeConfig.NEST.x, HomeConfig.NEST.z, HomeConfig.NEST.r)
	circle(HomeConfig.TOWN.x, HomeConfig.TOWN.z, HomeConfig.TOWN.r)
	for cell = 1, CELLS do
		local x, z = placeOf(cell)
		if x * x + z * z > HomeConfig.FENCE ^ 2 then
			held[cell] = false
		end
	end
	return held
end

-- ─── The nearest of some places, from what is trodden already ────────────────────────

-- A heap of { cost, cell }: of equal ones the smaller cell comes first, so every machine finds the same way.
local function less(a: { number }, b: { number }): boolean
	return if a[1] ~= b[1] then a[1] < b[1] else a[2] < b[2]
end

local function push(heap: { { number } }, one: { number })
	table.insert(heap, one)
	local at = #heap
	while at > 1 and less(heap[at], heap[at // 2]) do
		heap[at], heap[at // 2] = heap[at // 2], heap[at]
		at //= 2
	end
end

local function pop(heap: { { number } }): { number }
	local top, last = heap[1], table.remove(heap) :: { number }
	if #heap > 0 then
		heap[1] = last
		local at = 1
		while true do
			local least = at
			for child = at * 2, at * 2 + 1 do
				if heap[child] and less(heap[child], heap[least]) then
					least = child
				end
			end
			if least == at then
				break
			end
			heap[at], heap[least] = heap[least], heap[at]
			at = least
		end
	end
	return top
end

-- From the ways there are to the first of `goals`: the cells from there back to the way, that one included.
local function reach(
	held: { [number]: boolean },
	trodden: { [number]: boolean },
	goals: { [number]: any }
): { number }?
	local cost, from, done, heap = {}, {}, {}, {}
	for cell in trodden do
		cost[cell] = 0
		push(heap, { 0, cell })
	end
	while #heap > 0 do
		local cell = pop(heap)[2]
		if done[cell] then
			continue
		end
		done[cell] = true
		if goals[cell] then
			local way = { cell }
			while from[way[#way]] do
				table.insert(way, from[way[#way]])
			end
			return way
		end
		local i, j = (cell - 1) % SIDE, (cell - 1) // SIDE
		for _, step in STEPS do
			local x, z = i + step[1], j + step[2]
			local other = z * SIDE + x + 1
			if x >= 0 and x < SIDE and z >= 0 and z < SIDE and held[other] ~= false and not done[other] then
				local now = cost[cell] + step[3] * (if held[other] then Config.UNDER else 1)
				if not cost[other] or now < cost[other] then
					cost[other], from[other] = now, cell
					push(heap, { now, other })
				end
			end
		end
	end
	return nil
end

-- ─── Lines ───────────────────────────────────────────────────────────────────────────

-- Fewer points for the same line: what lies less than a stud beside it goes.
local function smooth(points: { { number } }): { { number } }
	if #points < 3 then
		return points
	end
	local a, b = points[1], points[#points]
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local long = math.sqrt(dx * dx + dz * dz)
	local far, at = 0, nil
	for index = 2, #points - 1 do
		local p = points[index]
		local away = if long == 0
			then math.sqrt((p[1] - a[1]) ^ 2 + (p[2] - a[2]) ^ 2)
			else math.abs((p[1] - a[1]) * dz - (p[2] - a[2]) * dx) / long
		if away > far then
			far, at = away, index
		end
	end
	if far <= 1 or not at then
		return { a, b }
	end
	local list = smooth(table.move(points, 1, at, 1, {}))
	local rest = smooth(table.move(points, at, #points, 1, {}))
	table.move(rest, 2, #rest, #list + 1, list)
	return list
end

local function lookOf(days: number): number
	local look = 0
	for index, least in Config.LOOKS do
		if days >= least then
			look = index
		end
	end
	return look
end

function Streets.lay(
	pieces: { [string]: any },
	shops: Rules.Lodgers,
	day: number,
	likes: { [string]: any }?
): any
	local yard = Match.yard(pieces)
	local held = ground(yard)
	local names = {}
	for who, one in shops do
		if yard[one.slot] and yard[one.slot].ground then
			table.insert(names, who)
		end
	end
	table.sort(names)

	-- Which way each one goes: { who, cells from its door back to where it meets the others }
	local gate = cellOf(HomeConfig.GATE.x, HomeConfig.GATE.z)
	local trodden: { [number]: boolean } = { [gate] = true }
	local back: { [number]: number } = {} -- the next cell on the way to the gate
	local age: { [number]: number } = {}
	local ways = {}
	local function lay(who: string, cells: { number })
		for index = 1, #cells - 1 do
			back[cells[index]] = cells[index + 1]
			trodden[cells[index]] = true
		end
		table.insert(ways, { who = who, cells = cells })
	end
	local function tread(cell: number?, days: number)
		while cell do
			age[cell] = math.max(age[cell] or 0, days)
			cell = back[cell]
		end
	end

	local goals: { [number]: { string } } = {}
	for _, who in names do
		local cell = cellOf(Streets.door(yard[shops[who].slot]))
		goals[cell] = goals[cell] or {}
		table.insert(goals[cell], who)
	end
	while next(goals) do
		local cells = reach(held, trodden, goals)
		if not cells then
			break
		end
		lay(goals[cells[1]][1], cells)
		for _, who in goals[cells[1]] do
			tread(cells[1], day - shops[who].since)
		end
		goals[cells[1]] = nil
	end
	for _, who in names do
		local house = yard[shops[who].slot]
		local like = if likes then likes[who] else Rules.likes(who, pieces, house.slot)
		local thing = type(like) == "string" and yard[like]
		if thing and thing.ground and Match.gap(house, thing) > Config.SPUR then
			local cells = reach(held, trodden, { [cellOf(thing.x, thing.z)] = true })
			if cells then
				-- It ends at the rim of the thing, not in its middle.
				while #cells > 1 do
					local x, z = placeOf(cells[1])
					if (x - thing.x) ^ 2 + (z - thing.z) ^ 2 >= thing.wide ^ 2 then
						break
					end
					table.remove(cells, 1)
				end
				if #cells > 1 then
					lay(who, cells)
					tread(cells[1], day - shops[who].since)
				end
			end
		end
	end

	-- Pieces of one look each: where a younger way meets an older one, the older one goes on as it is.
	local plan = { ways = {} :: { Way }, lamps = {} :: { { number } }, lines = {} }
	local function put(who: string, look: number, points: { { number } })
		if look > 0 and #points > 1 then
			local line = smooth(points)
			table.insert(plan.ways, { who = who, look = look, points = line })
			for index = 2, #line - 1 do
				local p, free = line[index], look >= #Config.LOOKS
				for _, lamp in plan.lamps do
					free = free and (lamp[1] - p[1]) ^ 2 + (lamp[2] - p[2]) ^ 2 >= Config.LAMPS ^ 2
				end
				if free then
					table.insert(plan.lamps, { p[1], p[2] })
				end
			end
		end
	end
	for _, way in ways do
		local points, look = {}, lookOf(age[way.cells[1]] or 0)
		for index, cell in way.cells do
			local x, z = placeOf(cell)
			table.insert(points, { x, z })
			local now = lookOf(age[cell] or 0)
			if now ~= look and index < #way.cells then
				put(way.who, look, points)
				points, look = { { x, z } }, now
			end
		end
		put(way.who, look, points)
	end

	local old = Config.LOOKS[#Config.LOOKS]
	for i, a in names do
		for j = i + 1, #names do
			local b = names[j]
			local one, two = yard[shops[a].slot], yard[shops[b].slot]
			local dx, dz = two.x - one.x, two.z - one.z
			local long = math.sqrt(dx * dx + dz * dz)
			if
				long > 0
				and day - shops[a].since >= old
				and day - shops[b].since >= old
				and Match.gap(one, two) <= Config.LINE
			then
				local ax, az = Match.front(one)
				local bx, bz = Match.front(two)
				if (ax * dx + az * dz) / long > 0.7 and (bx * dx + bz * dz) / long < -0.7 then
					table.insert(plan.lines, { a = a, b = b })
				end
			end
		end
	end
	return plan
end

return Streets
