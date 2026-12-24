--!strict
--[[
	Line: the way from one bed to another, as points on the map (home/TOGETHER.md 3). Out to the seam, along the seams, in to the bed. Round
	Toon Meadows he goes 6 studs outside the seam: that is the one lane, 104 studs from the middle of the 24 ranches on the one side and of the
	nearest beds on the other, where he brushes against nobody. Everywhere else right on it.

		Line.place(id) -> { id, x, z } | nil          a site of Toon (s1 to s24) or a bed (b_foil_1)
		Line.of(path) -> line | nil                   path = "s20>b_foil_1"; kept, so asking every frame costs nothing
			{ from, to, length, points = { { x, z, s } } }      s = studs from the start
		Line.at(line, s) -> x, z                      sharp corners
		Line.smooth(line, s) -> x, z, turn            corners rounded, exact at both ends; turn = CFrame.Angles(0, turn, 0) looks ahead
		Line.out(place) -> turn                       the way he leaves
		Line.rest(place) -> turn                      how he lies: in a bed looking the way he will leave; at home in Toon with the gate to the
		                                              middle of the land, as home/Rules.frame has it
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)

type Any = any
export type Place = { id: string, x: number, z: number }
export type Way = { from: Place, to: Place, length: number, points: { { x: number, z: number, s: number } } }

local Line = {}

local EDGE = Lands.SIDE / 2
local RING = EDGE + 6
local EASE = 150 -- so far from a corner he is back on the seam
local ROUND = 26 -- half the stretch over which a corner is rounded

local places: { [string]: Place } = {}
for _, list in { Lands.SITES :: { Any }, Lands.BEDS :: { Any } } do
	for _, row in list do
		places[row.id] = row
	end
end

function Line.place(id: string): Place?
	return places[id]
end

-- The net: four corners round Toon, four sides between them, and from every corner two arms to the rim of the map.
type Node = { x: number, z: number, to: { number } }
local nodes: { Node } = {}
local edges: { { number } } = {}
local function node(x: number, z: number): number
	table.insert(nodes, { x = x, z = z, to = {} })
	return #nodes
end
local function join(a: number, b: number)
	table.insert(edges, { a, b })
	table.insert(nodes[a].to, b)
	table.insert(nodes[b].to, a)
end
do
	local corners = {}
	for i, c in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
		corners[i] = node(c[1] * RING, c[2] * RING)
		for _, arm in { { 0, 1 }, { 1, 0 } } do
			local near = node(
				c[1] * (if arm[1] == 1 then RING + EASE else EDGE),
				c[2] * (if arm[2] == 1 then RING + EASE else EDGE)
			)
			local far = node(
				c[1] * (if arm[1] == 1 then Lands.HALF else EDGE),
				c[2] * (if arm[2] == 1 then Lands.HALF else EDGE)
			)
			join(corners[i], near)
			join(near, far)
		end
	end
	for i = 1, 4 do
		join(corners[i], corners[i % 4 + 1])
	end
end

local function far(ax: number, az: number, bx: number, bz: number): number
	return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

-- Where he can step onto the net: the nearest point of each edge that is not much farther than the nearest of all.
local function gates(p: Place): { { x: number, z: number, edge: number, far: number } }
	local list, best = {}, math.huge
	for i, e in edges do
		local a, b = nodes[e[1]], nodes[e[2]]
		local dx, dz = b.x - a.x, b.z - a.z
		local t = math.clamp(((p.x - a.x) * dx + (p.z - a.z) * dz) / (dx * dx + dz * dz), 0, 1)
		local x, z = a.x + dx * t, a.z + dz * t
		local d = far(p.x, p.z, x, z)
		best = math.min(best, d)
		table.insert(list, { x = x, z = z, edge = i, far = d })
	end
	local out = {}
	for _, one in list do
		if one.far <= best + 100 then
			table.insert(out, one)
		end
	end
	return out
end

local function nearest(p: Place): { x: number, z: number }
	local best: Any = nil
	for _, one in gates(p) do
		if not best or one.far < best.far then
			best = one
		end
	end
	return best
end

-- The shortest way over the nodes from every end of one edge; twelve nodes and more, so plain Dijkstra without a heap.
local function net(start: { x: number, z: number, edge: number }): ({ number }, { number })
	local cost, before, done = {}, {}, {}
	for i in nodes do
		cost[i], before[i], done[i] = math.huge, 0, false
	end
	for _, i in edges[start.edge] do
		cost[i] = far(start.x, start.z, nodes[i].x, nodes[i].z)
	end
	while true do
		local at = 0
		for i in nodes do
			if not done[i] and cost[i] < math.huge and (at == 0 or cost[i] < cost[at]) then
				at = i
			end
		end
		if at == 0 then
			return cost, before
		end
		done[at] = true
		for _, i in nodes[at].to do
			local more = cost[at] + far(nodes[at].x, nodes[at].z, nodes[i].x, nodes[i].z)
			if more < cost[i] then
				cost[i], before[i] = more, at
			end
		end
	end
end

local function find(from: Place, to: Place): Way
	local best, points = math.huge, {} :: { Any }
	local ends = gates(to)
	for _, a in gates(from) do
		local cost, before = net(a)
		for _, b in ends do
			local both = a.far + b.far
			if a.edge == b.edge then
				local all = both + far(a.x, a.z, b.x, b.z)
				if all < best then
					best, points = all, { from, a, b, to }
				end
				continue
			end
			for _, i in edges[b.edge] do
				local all = both + cost[i] + far(nodes[i].x, nodes[i].z, b.x, b.z)
				if all < best then
					best = all
					local way = {}
					local at = i
					while at ~= 0 do
						table.insert(way, 1, nodes[at])
						at = before[at]
					end
					points = { from, a }
					for _, one in way do
						table.insert(points, one)
					end
					table.insert(points, b)
					table.insert(points, to)
				end
			end
		end
	end
	local list, s = {}, 0
	for _, p in points do
		local last = list[#list]
		local step = if last then far(last.x, last.z, p.x, p.z) else 0
		if not last or step > 0.5 then
			s += step
			table.insert(list, { x = p.x, z = p.z, s = s })
		end
	end
	return { from = from, to = to, length = s, points = list }
end

local known: { [string]: Way } = {}
function Line.of(path: string): Way?
	local way = known[path]
	if not way then
		local a, b = string.match(path, "^([%w_]+)>([%w_]+)$")
		local from, to = a and places[a], b and places[b]
		if not from or not to or from == to then
			return nil
		end
		way = find(from, to)
		known[path] = way
	end
	return way
end

function Line.at(way: Way, s: number): (number, number)
	local points = way.points
	s = math.clamp(s, 0, way.length)
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		if s <= b.s or i == #points then
			local t = math.clamp((s - a.s) / (b.s - a.s), 0, 1)
			return a.x + (b.x - a.x) * t, a.z + (b.z - a.z) * t
		end
	end
	return points[1].x, points[1].z
end

function Line.smooth(way: Way, s: number): (number, number, number)
	s = math.clamp(s, 0, way.length)
	-- Less and less towards the ends: there he stands exactly in his bed.
	local reach = math.min(ROUND, s, way.length - s)
	local x, z = 0, 0
	for i = -2, 2 do
		local px, pz = Line.at(way, s + reach * i / 2)
		x, z = x + px / 5, z + pz / 5
	end
	local ax, az = Line.at(way, s - ROUND)
	local bx, bz = Line.at(way, s + ROUND)
	return x, z, math.atan2(ax - bx, az - bz)
end

function Line.rest(place: Place): number
	if string.sub(place.id, 1, 1) ~= "s" then
		return Line.out(place)
	elseif math.abs(place.x) > math.abs(place.z) then
		return math.atan2(math.sign(place.x), 0)
	end
	return math.atan2(0, math.sign(place.z))
end

function Line.out(place: Place): number
	local gate = nearest(place)
	return math.atan2(place.x - gate.x, place.z - gate.z)
end

return Line
