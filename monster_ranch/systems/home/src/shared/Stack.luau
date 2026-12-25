--!strict
--[[
	Stack: what stands on what and in what, and where that is (design/wild/home/BUILDING.md 6 and 8). Pure: the server refuses by
	it, the phone draws by it, chains and nights read it. A piece on another has no place in the world but one on its carrier, so
	it rises when the carrier grows and turns when it turns.

	  piece.on = slot of the carrier      piece.at = "top"  x, z = -2..2, the cells of its top
	                                                 "heart" the one thing in the middle of a room     "shelf" n = 1..8, small things
	                                                 "corner" n = 1..4, only in a hall

		Stack.may(pieces, slot | nil, id, size, { on, at, n?, x?, z? }, load?) -> boolean, why?     slot = the one that moves, nil = a new
		                                                 one; load = what it brings along
		Stack.load(list) -> load                         of a suitcase (save, cases): how high and how many one on another
		Stack.free(pieces, id, size, on, at, except?) -> { on, at, n | x, z } | nil         the next free place there
		Stack.spot(pieces, slot, live?) -> { x, y, z, turn, scale, size } | nil    from the middle of the ranch, on level ground; turn in
		                                                 eighths. live(slot) -> scale: as it is drawn just now (it may be growing)
		Stack.hold(piece, carrier, scale) -> x, y, z     from the foot of the carrier, in studs, before its turn
		Stack.on(pieces, slot, at?) -> { slot }          directly on or in it, in a fixed order
		Stack.all(pieces, slot) -> { slot }              it and everything on and in it, carriers first
		Stack.root(pieces, slot) -> slot, how many below it
		Stack.tucked(pieces, slot) -> boolean            its shell is too small for it just now: not drawn, needs no light
		Stack.summit(pieces, root) -> slot | nil, height, half its width     the highest one that carries a player
		Stack.top(id) -> height, half its width          of its upper side, as it was made
		Stack.largest(size of the shell, at) -> size     that fits in there
		Stack.hollow(id) -> boolean                      Stack.ROOMS[size + 1] = { across, height } of the room inside, in studs
]]

local replicated = game:GetService("ReplicatedStorage")
local Decor = require(replicated.Content.Decor)
local Kinds = require(script.Parent.Kinds)
local Measure: { [string]: { number } } = require(script.Parent.Measure) :: any
local Things = require(script.Parent.Things)

export type Piece = {
	recipe: string,
	x: number,
	z: number,
	turn: number,
	size: number,
	on: string?,
	at: string?,
	n: number?,
}
export type Pieces = { [string]: Piece }
export type Where = { on: string, at: string, n: number?, x: number?, z: number? }

local Stack = {
	MOST = 12, -- things one on another
	HIGH = 300, -- studs, all together
	EDGE = 2, -- cells to each side of the middle of a top
	SHELVES = 8,
	CORNERS = 4,
	FLOOR = 0.8, -- studs: a room lies so high over the ground, more than the lawn and the terrain are off their numbers
	ROOMS = { false, { 6, 4.5 }, { 20, 15 }, { 52, 40 } } :: { any },
}

-- The toys one can go into (the table of BUILDING.md, 37 of 121); of the lands everything that is a house.
local HOLLOW: { [string]: boolean } = {}
for id in
	string.gmatch(
		"toon_box toon_tree jelly_pudding jelly_whale jelly_soda jelly_aqua jelly_gumball jelly_clam clay_kiln clay_volcano clay_totem "
			.. "clay_snail plush_roo plush_tunnel plush_fort plush_theatre plush_zip plush_clock foil_popcorn foil_ferris painted_falls "
			.. "painted_can film_pianola film_gramophone film_door fluff_globe fluff_pit fluff_cocoa fluff_igloo fluff_snowman moon_rocket "
			.. "moon_ufo moon_cheese moon_helmets lantern_lighthouse spring_bee spring_mole "
			.. "made_cake made_pumpkin",
		"%S+"
	)
do
	HOLLOW[id] = true
end

function Stack.hollow(id: string): boolean
	local thing = Things.get(id)
	return HOLLOW[id] == true or thing ~= nil and thing.kind == "land" and Kinds.of(id) == "house"
end

Stack.STAND = 2 -- studs: half as wide a top at least carries a player

local tops: { [string]: { number } } = {}

function Stack.top(id: string): (number, number)
	local known = tops[id]
	if known then
		return known[1], known[2]
	end
	local thing = Things.get(id)
	if not thing then
		return 0, 0
	end
	local high, wide = thing.height, thing.radius
	local row = Decor.ById[string.match(id, "^[^@]+") or id] -- also one in a foreign stuff
	if row then
		high = 0
		for _, part in row.parts do
			local size = Measure[part.recipe or row.world .. "/decor_" .. part[1]]
			if size then
				local scale = part[8] or 1
				local top = (part[3] or 0) + size[3] * scale
				if top > high then
					high, wide = top, size[1] * scale
				end
			end
		end
	end
	tops[id] = { high, wide }
	return high, wide
end

local function order(a: string, b: string): boolean
	return if #a ~= #b then #a < #b else a < b
end

function Stack.on(pieces: Pieces, slot: string, at: string?): { string }
	local list = {}
	for other, piece in pieces do
		if piece.on == slot and (at == nil or piece.at == at) then
			table.insert(list, other)
		end
	end
	table.sort(list, order)
	return list
end

function Stack.all(pieces: Pieces, slot: string): { string }
	local list, at = { slot }, 1
	while at <= #list and #list < 400 do
		for _, other in Stack.on(pieces, list[at]) do
			table.insert(list, other)
		end
		at += 1
	end
	return list
end

function Stack.root(pieces: Pieces, slot: string): (string, number)
	local at, below = slot, 0
	while pieces[at] and pieces[at].on and pieces[pieces[at].on :: string] and below < 40 do
		at = pieces[at].on :: string
		below += 1
	end
	return at, below
end

-- The highest thing of a tower one can stand on: its slot, how high its upper side is above the ground, half its width.
function Stack.summit(pieces: Pieces, root: string): (string?, number, number)
	local best, high, wide = nil, 0, 0
	for _, slot in Stack.all(pieces, root) do
		local thing = Things.get(pieces[slot].recipe)
		local spot = thing and thing.kind == "land" and Stack.spot(pieces, slot)
		if spot then
			local top, half = Stack.top(pieces[slot].recipe)
			local y = spot.y + top * spot.scale
			if half * spot.scale >= Stack.STAND and y > high then
				best, high, wide = slot, y, half * spot.scale
			end
		end
	end
	return best, high, wide
end

-- Which sizes fit into a shell of this size, in this place.
function Stack.largest(shell: number, at: string): number
	if at == "heart" then
		return shell - 1
	elseif at == "shelf" then
		return shell - 2
	elseif at == "corner" then
		return if shell == 3 then 1 else -1
	end
	return 3
end

function Stack.tucked(pieces: Pieces, slot: string): boolean
	local at = slot
	for _ = 1, 40 do
		local piece = pieces[at]
		local carrier = piece and piece.on and pieces[piece.on]
		if not carrier then
			return false
		end
		if piece.size > Stack.largest(carrier.size, piece.at or "top") then
			return true
		end
		at = piece.on :: string
	end
	return false
end

-- How high the tower is under the foot of whatever stands on this one, and how many things that are.
local function below(pieces: Pieces, slot: string): (number, number)
	local high, count, at = 0, 0, slot :: string?
	while at and pieces[at] and count < 40 do
		local piece = pieces[at]
		local thing = Things.get(piece.recipe)
		if thing then
			high += (Stack.top(piece.recipe)) * Things.scale(thing, piece.size)
		end
		count += 1
		at = if (piece.at or "top") == "top" then piece.on else nil
	end
	return high, count
end

-- The same for what already stands on a thing that is moved.
local function above(pieces: Pieces, slot: string): (number, number)
	local high, count = 0, 0
	for _, other in Stack.on(pieces, slot, "top") do
		local more, many = above(pieces, other)
		high, count = math.max(high, more), math.max(count, many)
	end
	local piece = pieces[slot]
	local thing = Things.get(piece.recipe)
	if thing then -- an update may have taken it out of the game
		high += (Stack.top(piece.recipe)) * Things.scale(thing, piece.size)
	end
	return high, count + 1
end

export type Load = { high: number, many: number }

function Stack.load(list: { any }): Load
	local pieces: Pieces = {}
	for index, one in list do
		local thing = Things.get(one.recipe)
		pieces["p" .. index] = {
			recipe = one.recipe,
			x = 0,
			z = 0,
			turn = 0,
			size = one.size or thing and thing.natural or 0,
			on = one.on and "p" .. one.on,
			at = one.at,
		}
	end
	local high, many = above(pieces, "p1")
	return { high = high, many = many }
end

function Stack.may(
	pieces: Pieces,
	slot: string?,
	id: string,
	size: number,
	where: Where,
	load: Load?
): (boolean, string?)
	local carrier, thing = pieces[where.on], Things.get(id)
	if not carrier or not thing then
		return false, "It is not there any more."
	elseif thing.kind == "work" then
		return false, "Put it on the ground."
	end
	local at = slot and where.on
	for _ = 1, 40 do -- nothing stands on itself, not even round a corner
		if not at then
			break
		elseif at == slot then
			return false, "Something stands there."
		end
		at = pieces[at] and pieces[at].on
	end
	if where.at == "top" then
		local x, z = where.x or 0, where.z or 0
		if math.abs(x) > Stack.EDGE or math.abs(z) > Stack.EDGE or x % 1 ~= 0 or z % 1 ~= 0 then
			return false, "Something stands there."
		end
		for _, other in Stack.on(pieces, where.on, "top") do
			if other ~= slot and pieces[other].x == x and pieces[other].z == z then
				return false, "Something stands there."
			end
		end
		local high, count = below(pieces, where.on)
		local more, many = (Stack.top(id)) * Things.scale(thing, size), 1
		if slot then
			more, many = above(pieces, slot)
		elseif load then
			more, many = load.high, load.many
		end
		if high + more > Stack.HIGH or count + many > Stack.MOST then
			return false, "It would touch the moon."
		end
		return true
	end
	local shell = carrier.size
	if not Stack.hollow(carrier.recipe) or shell < 1 then
		return false, "Nobody fits in there."
	elseif size > Stack.largest(shell, where.at) then
		return false, "It is too big for in there."
	end
	local most = if where.at == "shelf"
		then Stack.SHELVES
		elseif where.at == "corner" then Stack.CORNERS
		else 1
	local n = where.n or 1
	if n < 1 or n > most or n % 1 ~= 0 then
		return false, "Something stands there."
	end
	for _, other in Stack.on(pieces, where.on, where.at) do
		if other ~= slot and (pieces[other].n or 1) == n then
			return false, "Something stands there."
		end
	end
	return true
end

function Stack.free(pieces: Pieces, id: string, size: number, on: string, at: string, except: string?): Where?
	local tries: { Where } = {}
	if at == "top" then
		for x = -Stack.EDGE, Stack.EDGE do
			for z = -Stack.EDGE, Stack.EDGE do
				table.insert(tries, { on = on, at = at, x = x, z = z })
			end
		end
		table.sort(tries, function(a: any, b: any)
			local far, other = a.x * a.x + a.z * a.z, b.x * b.x + b.z * b.z
			return if far ~= other then far < other elseif a.x ~= b.x then a.x < b.x else a.z < b.z
		end)
	else
		for n = 1, if at == "shelf" then Stack.SHELVES elseif at == "corner" then Stack.CORNERS else 1 do
			table.insert(tries, { on = on, at = at, n = n })
		end
	end
	for _, where in tries do
		if Stack.may(pieces, except, id, size, where) then
			return where
		end
	end
	return nil
end

function Stack.hold(piece: Piece, carrier: Piece, scale: number): (number, number, number)
	local at = piece.at or "top"
	if at == "top" then
		local high, wide = Stack.top(carrier.recipe)
		local cell = wide * scale * 0.75 / Stack.EDGE
		return piece.x * cell, high * scale, piece.z * cell
	end
	local room = Stack.ROOMS[carrier.size + 1]
	if not room or at == "heart" then
		return 0, Stack.FLOOR, 0
	end
	-- Shelves run round the wall and leave the door (towards the gate) free, corners stand between them.
	local n = piece.n or 1
	local turn = if at == "shelf" then math.rad(30 + n * 300 / (Stack.SHELVES + 1)) else math.rad(n * 90 - 45)
	local far = room[1] * (if at == "shelf" then 0.42 else 0.34)
	return math.sin(turn) * far, Stack.FLOOR, math.cos(turn) * far
end

function Stack.spot(pieces: Pieces, slot: string, live: ((string) -> number?)?): any
	local way = { slot }
	while pieces[way[#way]] and pieces[way[#way]].on and #way < 40 do
		table.insert(way, pieces[way[#way]].on :: string)
	end
	local x, y, z, turn, scale = 0, 0, 0, 0, 1
	for index = #way, 1, -1 do
		local piece = pieces[way[index]]
		local thing = piece and Things.get(piece.recipe)
		if not thing then
			return nil
		end
		if index == #way then
			x, z, turn = piece.x, piece.z, piece.turn
		else
			local dx, dy, dz = Stack.hold(piece, pieces[way[index + 1]], scale)
			local a = math.rad(turn * 45)
			x += dx * math.cos(a) + dz * math.sin(a)
			y += dy
			z += dz * math.cos(a) - dx * math.sin(a)
			turn = (turn + piece.turn) % 8
		end
		scale = live and live(way[index]) or Things.scale(thing, piece.size)
	end
	return { x = x, y = y, z = z, turn = turn, scale = scale, size = pieces[slot].size }
end

return Stack
