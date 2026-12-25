--!strict
--[[
	Home, the rules: where a ranch lies, what fits where, what a step costs. The phone asks before it shows something, the server
	asks again before it writes it down.

		Rules.frame(site) -> CFrame        the ranch in the world at y 0: +z looks to the gate and to the middle of the land
		Rules.key(user, slot) -> "h_7_3"   Rules.of(key) -> user, "p3"
		Rules.need(natural, from, to) -> lights    Rules.hit(from, way, at, wide, high) -> studs | nil     a line meets an egg
		Rules.fits(pieces, step, id, x, z, size, except?) -> boolean, slot in the way?
		Rules.near(pieces, step, id, X, Z, size, except?) -> x, z of the free cell nearest to a point
		Rules.bricks(pieces, step, X, Z) -> { { x, z, turn, size } } | nil      where the four of the present stand in a row, nearest to there
		Rules.share(step) -> stars, units of each, kinds      the whole sum of its row, spread over the kinds of the open lands
		Rules.cost(step, stuffs, stones?) -> { stars, stuffs = { [stuff] = n }, stones } | nil     to come to this step; nil: not enough yet
		Rules.again(id) -> stars, stuff id, n       one more of what stands here; nil: there is only this one
		Rules.price(id) -> stars, stuff id, n                                     to make a toy; nil: it is found, not made
]]

local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Decor = require(replicated.Content.Decor)
local Lands = require(replicated.Content.Lands)
local Config = require(script.Parent.Config)
local Things = require(script.Parent.Things)

export type Piece = {
	recipe: string,
	x: number,
	z: number,
	turn: number,
	size: number,
	by: number?,
	on: string?,
	at: string?,
	n: number?,
}
export type Pieces = { [string]: Piece }

local Rules = {}

function Rules.frame(site: { x: number, z: number }): CFrame
	local toGate = if math.abs(site.x) > math.abs(site.z)
		then Vector3.new(-math.sign(site.x), 0, 0)
		else Vector3.new(0, 0, -math.sign(site.z))
	local at = Vector3.new(site.x, 0, site.z)
	return CFrame.lookAt(at, at - toGate)
end

function Rules.key(user: number, slot: string): string
	return "h_" .. user .. "_" .. string.sub(slot, 2)
end

-- How far along a line it meets an egg: its middle, half its width, half its height. `way` is one stud long.
function Rules.hit(from: Vector3, way: Vector3, at: Vector3, wide: number, high: number): number?
	local flat = Vector3.new(1 / math.max(wide, 0.6), 1 / math.max(high, 0.6), 1 / math.max(wide, 0.6))
	local o, d = (from - at) * flat, way * flat
	local a, b, c = d:Dot(d), o:Dot(d), o:Dot(o) - 1
	local root = b * b - a * c
	if a < 1e-9 or root < 0 then
		return nil
	end
	local far = (-b - math.sqrt(root)) / a
	return if far > 0 then far elseif c < 0 then 0 else nil
end

-- Lights that going from one size to the other takes; what a thing is by nature costs nothing. Less than 0: so many come home.
function Rules.need(natural: number, from: number, to: number): number
	local own = Big.cost(natural)
	return math.max(0, Big.cost(to) - own) - math.max(0, Big.cost(from) - own)
end

function Rules.of(key: string): (number?, string?)
	local user, n = string.match(key, "^h_(%d+)_(%d+)$")
	if tostring(tonumber(n)) ~= n or tostring(tonumber(user)) ~= user then
		return nil, nil -- one thing, one name: "h_7_03" would be a second one of "h_7_3"
	end
	return tonumber(user), "p" .. n
end

-- ─── Places ──────────────────────────────────────────────────────────────────────────

function Rules.fits(
	pieces: Pieces,
	step: number,
	id: string,
	x: number,
	z: number,
	size: number,
	except: string?
): (boolean, string?)
	local thing = Things.get(id)
	if not thing then
		return false, nil
	end
	local wide = Things.wide(thing, size)
	local edge = Config.STEPS[step].edge
	if x * x + z * z > edge * edge then
		return false, nil
	end
	for _, free in { Config.GATE, Config.NEST, Config.TOWN } do
		if (x - free.x) ^ 2 + (z - free.z) ^ 2 < (free.r + wide) ^ 2 then
			return false, nil
		end
	end
	for slot, other in pieces do
		local thing2 = slot ~= except and not other.on and Things.get(other.recipe) -- what stands on another needs no ground
		if thing2 then
			local room = wide + Things.wide(thing2, other.size)
			if (x - other.x) ^ 2 + (z - other.z) ^ 2 < room * room then
				return false, slot
			end
		end
	end
	return true, nil
end

-- The same answer as Rules.fits for every cell, but each piece marks its own cells once: asked cell by cell, a full ranch without room for
-- them held the whole server up for a fifth of a second.
local WAY = 1024 -- cells from one row of the marks to the next: more than any ranch is wide
local function marks(pieces: Pieces, size: number): { [number]: boolean }
	local set, wide = {}, Things.wide(Things.get("home_brick") :: any, size)
	local function mark(x: number, z: number, room: number)
		for i = math.ceil((x - room) / 2), math.floor((x + room) / 2) do
			for j = math.ceil((z - room) / 2), math.floor((z + room) / 2) do
				if (i * 2 - x) ^ 2 + (j * 2 - z) ^ 2 < room * room then
					set[i * WAY + j] = true
				end
			end
		end
	end
	for _, free in { Config.GATE, Config.NEST, Config.TOWN } do
		mark(free.x, free.z, free.r + wide)
	end
	for _, other in pieces do
		local thing = not other.on and Things.get(other.recipe)
		if thing then
			mark(other.x, other.z, wide + Things.wide(thing, other.size))
		end
	end
	return set
end

function Rules.bricks(pieces: Pieces, step: number, X: number, Z: number): { any }?
	local best, near = nil, math.huge
	local edge = Config.STEPS[step].edge
	local taken: { [number]: { [number]: boolean } } = {}
	for _, one in Config.BRICKS do
		assert(one[1] % 2 == 0, "Config.BRICKS: even studs only")
		taken[one[2]] = taken[one[2]] or marks(pieces, one[2])
	end
	for turn = 0, 6, 2 do
		local a = math.rad(turn * 45)
		local u, v = math.round(math.sin(a)), math.round(math.cos(a))
		for x = -edge // 2 * 2, edge, 2 do
			for z = -edge // 2 * 2, edge, 2 do
				local far = (x - X) ^ 2 + (z - Z) ^ 2
				if far >= near then
					continue
				end
				local free = true
				for _, one in Config.BRICKS do
					local ax, az = x + u * one[1], z + v * one[1]
					if ax * ax + az * az > edge * edge or taken[one[2]][ax // 2 * WAY + az // 2] then
						free = false
						break
					end
				end
				if free then
					local row = {}
					for index, one in Config.BRICKS do
						row[index] = { x = x + u * one[1], z = z + v * one[1], turn = turn, size = one[2] }
					end
					best, near = row, far
				end
			end
		end
	end
	return best
end

function Rules.near(
	pieces: Pieces,
	step: number,
	id: string,
	X: number,
	Z: number,
	size: number,
	except: string?
): (number?, number?)
	local cell = Config.CELL
	local edge = Config.STEPS[step].edge
	local far = math.sqrt(X * X + Z * Z)
	if far > edge then -- a finger beyond the fence means the fence
		X, Z = X / far * edge, Z / far * edge
	end
	local bestX, bestZ, best = nil, nil, math.huge
	local fromX, fromZ = math.round(X / cell), math.round(Z / cell)
	for ring = 0, Config.REACH do
		if best < ((ring - 1) * cell) ^ 2 then
			break -- nothing nearer can come
		end
		for i = fromX - ring, fromX + ring do
			local whole = math.abs(i - fromX) == ring
			for j = fromZ - ring, fromZ + ring, if whole then 1 else 2 * ring do
				local x, z = i * cell, j * cell
				local off = (x - X) ^ 2 + (z - Z) ^ 2
				if off < best and (Rules.fits(pieces, step, id, x, z, size, except)) then
					bestX, bestZ, best = x, z, off
				end
			end
		end
	end
	return bestX, bestZ
end

function Rules.count(pieces: Pieces): number
	local count = 0
	for _ in pieces do
		count += 1
	end
	return count
end

-- ─── Prices ──────────────────────────────────────────────────────────────────────────

-- The stuffs she has most of are taken, so nobody has to choose, and what is rare stays.
-- The lands one can go to in this build. (Lands.open is new: until it is in, all nine.)
function Rules.lands(): { any }
	local list = {}
	for _, land in Lands.List do
		if not Lands.open or Lands.open(land.id) then
			table.insert(list, land)
		end
	end
	return list
end

-- Never more kinds of stuff than there are lands one can go to: otherwise the home stops growing until the next one opens. But the sum
-- stays (NUMBERS.md 21.22): the fewer kinds, the more of each.
-- So far from the middle a finger or a stick may pull something.
Rules.EDGE = 58

-- Her washing line: `caps` nightcaps on a rope, the ropes one behind the other, outside the edge.
Rules.ROPE = { caps = 10, wide = 17, high = 6.2, sag = 0.9, turn = 24 }

function Rules.rope(index: number, edge: number): Vector3
	local a = math.rad(Rules.ROPE.turn)
	local far = edge + 5 + (index - 1) * 3.4
	return Vector3.new(math.sin(a) * far, 0, math.cos(a) * far)
end

-- The hook of a cap: from the middle of its rope, on the ground.
function Rules.peg(place: number): Vector3
	local rope = Rules.ROPE
	local u = 2 * (place - 0.5) / rope.caps - 1
	return Vector3.new(u * rope.wide / 2, rope.high - rope.sag * (1 - u * u), 0)
end

function Rules.share(step: number): (number, number, number)
	local row = Config.STEPS[step]
	local kinds = math.min(row.kinds, #Rules.lands())
	return row.stars, if kinds > 0 then math.ceil(row.n * row.kinds / kinds) else 0, kinds
end

function Rules.cost(
	step: number,
	stuffs: { [string]: number },
	stones: number?
): { stars: number, stuffs: { [string]: number }, stones: number }?
	local row = Config.STEPS[step]
	if not row then
		return nil
	end
	local stars, each, kinds = Rules.share(step)
	local order = {}
	for id in stuffs do
		table.insert(order, id)
	end
	table.sort(order, function(a, b)
		return if stuffs[a] ~= stuffs[b] then stuffs[a] > stuffs[b] else a < b
	end)
	-- Of what she has most, first; what is missing there her press has laid by: a stone is three units of any kind.
	local take, short = {}, 0
	for index = 1, kinds do
		local id = order[index]
		local n = if id then math.min(each, stuffs[id]) else 0
		if n > 0 then
			take[id] = n
		end
		short += each - n
	end
	local need = math.ceil(short / Config.STONE)
	if need > (stones or 0) then
		return nil
	end
	return { stars = stars, stuffs = take, stones = need }
end

function Rules.price(id: string): (number?, string?, number?)
	local plain, foreign = string.match(id, "^([^@]+)@?(%l*)$")
	local row = Decor.ById[plain or id]
	if not row or row.hearts == 0 or not Lands.ById[row.world] then
		return nil, nil, nil
	end
	local stuff = if foreign ~= "" then foreign :: string else Lands.ById[row.world].stuff
	return row.hearts * Config.TOY.stars, stuff, row.hearts * Config.TOY.stuff
end

-- Something new every Saturday, for ever (NUMBERS.md 13.14): what the family that is a guest in this land brings in this week, a toy of another land
-- sewn out of the stuff of the one it visits. The same for everybody, so that friends can swap; only toys of lands that are open.
function Rules.brings(week: number, line: string, land: string): string?
	local toys = {}
	for _, row in Decor.List do
		if row.world ~= land and Rules.price(row.id) and (not Lands.open or Lands.open(row.world)) then
			table.insert(toys, row.id)
		end
	end
	if #toys == 0 then
		return nil
	end
	local sum = 0
	for i = 1, #line do
		sum = (sum * 31 + string.byte(line, i)) % 65521
	end
	return toys[(sum + week * 211) % #toys + 1] .. "@" .. Lands.ById[land].stuff
end

-- One more of what stands here already. nil: there is only this one.
function Rules.again(id: string): (number?, string?, number?)
	local thing = Things.get(id)
	if id == "home_brick" then
		return Config.BRICK, "", 0
	elseif not thing or thing.kind == "work" or thing.kind == "dream" or thing.kind == "grown" then
		return nil, nil, nil
	elseif thing.kind == "toy" then
		return Rules.price(id)
	end
	local land = Lands.ById[thing.world]
	if not land then
		return nil, nil, nil
	end
	return Config.COPY.stars, land.stuff, Config.COPY.stuff
end

-- What a seed becomes: the land of its nearest neighbour.
function Rules.bloom(pieces: { [string]: any }, slot: string): string
	local seed = pieces[slot]
	local best, world = math.huge, "toon"
	for other, piece in pieces do
		local thing = Things.get(piece.recipe)
		if
			other ~= slot
			and not piece.on
			and thing
			and thing.kind ~= "work"
			and piece.recipe ~= Config.SEED.id
		then
			local far = (piece.x - seed.x) ^ 2 + (piece.z - seed.z) ^ 2
			if far < best or far == best and thing.world < world then
				best, world = far, thing.world
			end
		end
	end
	return "home_bloom_" .. (if Lands.ById[world] then world else "toon")
end

-- The houses of the village under the doorstep: { slot }, always in the same order.
function Rules.village(pieces: { [string]: any }): { string }
	local list, town = {}, Config.TOWN
	for slot, piece in pieces do
		if
			piece.size == 0
			and not piece.on
			and (piece.x - town.x) ^ 2 + (piece.z - town.z) ^ 2 < town.street ^ 2
		then
			table.insert(list, slot)
		end
	end
	table.sort(list)
	return list
end

-- Nobody stands in anybody: the free spot nearest to x, z for something r wide. `spots` = { [who] = { x, z, r } }.
function Rules.room(
	spots: { [string]: { number } },
	who: string,
	x: number,
	z: number,
	r: number
): (number, number)
	local function free(u: number, v: number): boolean
		for name, one in spots do
			if name ~= who and (one[1] - u) ^ 2 + (one[2] - v) ^ 2 < (one[3] + r) ^ 2 then
				return false
			end
		end
		return true
	end
	if free(x, z) then
		return x, z
	end
	local step = math.max(r, 1)
	for ring = 1, 8 do
		for index = 0, 5 + ring * 3 do
			local a = index / (6 + ring * 3) * 2 * math.pi + ring
			local u, v = x + ring * step * math.cos(a), z + ring * step * math.sin(a)
			if free(u, v) then
				return u, v
			end
		end
	end
	return x, z
end

-- ─── Between the eye and her ─────────────────────────────────────────────────────────

Rules.EDGE = 0.8 -- of its radius: most are round, and an edge may touch her
local NEAR = 0.92 -- of the way from the eye to her: what she leans on is beside her

-- Does this upright thing (foot at `at`) cover her?
function Rules.covers(eye: Vector3, me: Vector3, at: Vector3, radius: number, height: number): boolean
	local way = me - eye
	local flat = way.X * way.X + way.Z * way.Z
	if flat < 1 then
		return false -- from right above nothing stands before anybody
	end
	local dx, dz = at.X - eye.X, at.Z - eye.Z
	local near = math.clamp((dx * way.X + dz * way.Z) / flat, 0, NEAR)
	local x, z = eye.X + way.X * near - at.X, eye.Z + way.Z * near - at.Z
	local wide = radius * Rules.EDGE
	if x * x + z * z > wide * wide then
		return false
	end
	-- The line falls towards her: what matters is how low it gets while it is over the thing.
	local reach = wide / math.sqrt(flat)
	local first = eye.Y + way.Y * math.max(0, near - reach)
	local last = eye.Y + way.Y * math.min(NEAR, near + reach)
	return math.min(first, last) < at.Y + height and math.max(first, last) > at.Y
end

return Rules
