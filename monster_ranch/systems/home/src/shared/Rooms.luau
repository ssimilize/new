--!strict
--[[
	Rooms: which things of a ranch are rooms, and which rooms are sewn together (design/wild/home/BUILDING.md 6). Pure.

		Rooms.list(pieces) -> { slot }                at most 24, the largest first: what one can go into just now
		Rooms.seams(pieces) -> { { a, b, way = "beside" | "above" | "tunnel" } }     b lies above a; at most 6 a room
		Rooms.house(pieces, slot) -> { slot }         this room and all one can walk to from it: a mansion
		Rooms.walls(shape) -> { turn }        Rooms.before(frame, turn, half, eye) -> boolean      the pieces of its wall; this one hides the room
		Rooms.nooks(shape) -> { { recipe, frame, wall = turn | nil, n?, r, nights?, picture? } }     what stands and hangs in every house, in a room of twenty
		                                 studs; n = the place on the shelf it makes room for, r = so wide it stands in the way
		Rooms.furnish(pieces, slot, nights, ways) -> { nook }     those of them that are there just now
		Rooms.poles(pieces, slot, guest) -> above, below     slots; Rooms.POLE and .HATCH = where they stand
		Rooms.shape(id) -> "square" | "round"         Rooms.guest(size of the shell) -> size that fits through its door
		Rooms.world(frame, shape, size, solids?, mine?, ways?, posts?) -> world for Mount:World     Rooms.left(frame, size, at) -> boolean
		Rooms.heart(pieces, slot) -> slot | nil       what decides what kind of room it is
]]

local Stack = require(script.Parent.Stack)
local Things = require(script.Parent.Things)

type Pieces = Stack.Pieces
export type Seam = { a: string, b: string, way: string }

local Rooms = {
	MOST = 24,
	SEAMS = 6, -- for one room
	GAP = 4, -- studs between two walls that a thread still reaches
	TUNNEL = 40, -- and through a tunnel
}

function Rooms.list(pieces: Pieces): { string }
	local list = {}
	for slot, piece in pieces do
		if piece.size >= 1 and Stack.hollow(piece.recipe) and not Stack.tucked(pieces, slot) then
			table.insert(list, slot)
		end
	end
	table.sort(list, function(a, b)
		local one, two = pieces[a].size, pieces[b].size
		return if one ~= two then one > two elseif #a ~= #b then #a < #b else a < b
	end)
	return table.move(list, 1, math.min(#list, Rooms.MOST), 1, {})
end

function Rooms.heart(pieces: Pieces, slot: string): string?
	return Stack.on(pieces, slot, "heart")[1]
end

function Rooms.seams(pieces: Pieces): { Seam }
	local rooms, spots = Rooms.list(pieces), {}
	for index, slot in rooms do
		local spot, thing = Stack.spot(pieces, slot), Things.get(pieces[slot].recipe) :: any
		spots[index] = { spot = spot, wide = thing.radius * spot.scale, high = thing.height * spot.scale }
	end
	local found: { any } = {}
	for i, slot in rooms do
		local one, piece = spots[i], pieces[slot]
		for j = i + 1, #rooms do
			local other, two = pieces[rooms[j]], spots[j]
			local way, far = nil, 0
			if other.on == slot and other.at == "top" then
				table.insert(found, { a = slot, b = rooms[j], way = "above", far = 0 })
			elseif piece.on == rooms[j] and piece.at == "top" then
				table.insert(found, { a = rooms[j], b = slot, way = "above", far = 0 })
			elseif other.on == piece.on and (other.at or "top") == (piece.at or "top") then
				-- Beside each other, on the same ground.
				far = math.sqrt((one.spot.x - two.spot.x) ^ 2 + (one.spot.z - two.spot.z) ^ 2)
					- one.wide
					- two.wide
				local tunnel = piece.recipe == "plush_tunnel" or other.recipe == "plush_tunnel"
				way = if far <= Rooms.GAP
					then "beside"
					elseif tunnel and far <= Rooms.TUNNEL then "tunnel"
					else nil
				if way then
					table.insert(found, { a = slot, b = rooms[j], way = way, far = math.max(0, far) })
				end
			end
		end
	end
	table.sort(found, function(p, q)
		if p.far ~= q.far then
			return p.far < q.far
		end
		return if p.a ~= q.a then p.a < q.a else p.b < q.b
	end)
	local many: { [string]: number }, seams = {}, {}
	for _, one in found do
		local a, b = many[one.a] or 0, many[one.b] or 0
		if a < Rooms.SEAMS and b < Rooms.SEAMS then
			many[one.a], many[one.b] = a + 1, b + 1
			table.insert(seams, { a = one.a, b = one.b, way = one.way })
		end
	end
	return seams
end

function Rooms.house(pieces: Pieces, slot: string): { string }
	local list, there, at = { slot }, { [slot] = true }, 1
	local seams = Rooms.seams(pieces)
	while at <= #list do
		for _, seam in seams do
			local next = if seam.a == list[at] then seam.b elseif seam.b == list[at] then seam.a else nil
			if next and not there[next] then
				there[next] = true
				table.insert(list, next)
			end
		end
		at += 1
	end
	return list
end

-- ─── Inside ──────────────────────────────────────────────────────────────────────────

local SQUARE = {
	"cottage",
	"house",
	"box",
	"barn",
	"shed",
	"theatre",
	"fort",
	"shop",
	"aqua",
	"clock",
	"tent",
	"pianola",
	"can$",
}

-- "square" | "round": the lining that suits it.
function Rooms.shape(id: string): string
	for _, word in SQUARE do
		if string.find(id, word) then
			return "square"
		end
	end
	return "round"
end

-- The pieces of its wall, by where they look (degrees from +z).
function Rooms.walls(shape: string): { number }
	return if shape == "square" then { 0, 90, 180, 270 } else { 0, 45, 90, 135, 180, 225, 270, 315 }
end

-- Does this piece stand between the eye and the room? `half` = half the room.
function Rooms.before(frame: CFrame, turn: number, half: number, eye: Vector3): boolean
	local out = (frame * CFrame.Angles(0, math.rad(turn), 0)):VectorToWorldSpace(Vector3.zAxis)
	return (eye - frame.Position):Dot(out) > half * 0.92
end

function Rooms.nooks(shape: string): { any }
	local square = shape == "square"
	local list = {}
	local function wall(recipe: string, turn: number, along: number, y: number, off: number, more: any?)
		local a = math.rad(turn)
		local far = 10 * (if square then 1 else 0.985) - off
		local nook = more or {}
		nook.recipe, nook.wall, nook.r = recipe, turn, nook.r or 1.6
		if square then
			nook.frame = CFrame.new(
				math.sin(a) * far + math.cos(a) * along,
				y,
				math.cos(a) * far - math.sin(a) * along
			) * CFrame.Angles(0, a + math.pi, 0)
		else
			a += along / 10
			nook.wall = math.round(math.deg(a) / 45) % 8 * 45
			nook.frame = CFrame.new(math.sin(a) * far, y, math.cos(a) * far)
				* CFrame.Angles(0, a + math.pi, 0)
		end
		table.insert(list, nook)
	end
	local function corner(recipe: string, turn: number, far: number, n: number, r: number)
		local a = math.rad(turn)
		local frame = CFrame.new(math.sin(a) * far, 0, math.cos(a) * far) * CFrame.Angles(0, a + math.pi, 0)
		table.insert(list, { recipe = recipe, frame = frame, n = n, r = r })
	end
	wall("toon/home_shelf", 180, -6.3, 8.4, 0.85, { r = 2.2 })
	wall("toon/home_picture", 180, 4.6, 9, 0.12, { picture = true })
	wall("toon/home_pennants_" .. shape, 180, 0, 0, 0, { r = 0, nights = true })
	list[#list].frame = CFrame.identity -- made where it hangs, for it follows the wall
	wall("toon/home_sill", 270, 0, 4.8, 0.85, { r = 2.7 })
	wall("toon/home_sill", 90, 0, 4.8, 0.85, { r = 2.7 })
	wall("toon/home_scarf", 90, 6.2, 9.2, 0.45)
	corner("toon/home_hearth", 225, if square then 10.4 else 7.3, 6, 2.1)
	corner("toon/home_bed", 130, if square then 9.6 else 7, 3, 2)
	return list
end

-- What of it stands there just now: what she put in herself goes first, and nothing hangs in the way to the next house.
-- `ways` = { { u, v, wide } }: where a passage leaves the room of twenty studs, and half its width.
function Rooms.furnish(pieces: Pieces, slot: string, nights: boolean, ways: { any }): { any }
	local taken, list = {}, {}
	for _, one in Stack.on(pieces, slot, "shelf") do
		taken[pieces[one].n or 1] = true
	end
	for _, nook in Rooms.nooks(Rooms.shape(pieces[slot].recipe)) do
		local free = not (nook.n and taken[nook.n]) and not (nook.nights and nights)
		for _, way in ways do
			local x, z = nook.frame.X, nook.frame.Z
			if
				nook.r > 0
				and x * way.u + z * way.v > 0
				and math.abs(z * way.u - x * way.v) < way.wide + nook.r
			then
				free = false
			end
		end
		if free then
			table.insert(list, nook)
		end
	end
	return list
end

-- Where the pole to the room above stands, and where the one to the room below comes up, in a room of twenty studs.
Rooms.POLE = Vector3.new(4.2, 0, 4.2)
Rooms.HATCH = Vector3.new(-4.2, 0, 4.2)

-- The rooms right above and below this one that somebody of this size gets into.
function Rooms.poles(pieces: Pieces, slot: string, guest: number): (string?, string?)
	local above, below = nil, nil
	for _, seam in Rooms.seams(pieces) do
		if seam.way == "above" then
			if seam.a == slot and not above and guest <= Rooms.guest(pieces[seam.b].size) then
				above = seam.b
			elseif seam.b == slot and guest <= Rooms.guest(pieces[seam.a].size) then
				below = seam.a
			end
		end
	end
	return above, below
end

-- Who fits through the door: one size smaller than the house.
function Rooms.guest(size: number): number
	return size - 1
end

-- What Mount:World wants: the floor, four walls (or one round one) with the way out at +z, and the ceiling. `solids` are the
-- things around (Mount:Solids), `mine(thing)` says which of them stand in here.
-- `ways` = { { to = middle of the next room in the world, wide = half the width of the passage } }.
function Rooms.world(
	frame: CFrame,
	shape: string,
	size: number,
	solids: any?,
	mine: ((any) -> boolean)?,
	ways: { any }?,
	posts: { any }?
): any
	local room = Stack.ROOMS[size + 1]
	local half, high = room[1] / 2, room[2]
	local door = half * 0.34
	local base = frame.Position.Y
	local passages = {}
	for index, way in ways or {} do
		local to = frame:PointToObjectSpace(way.to)
		local long = math.sqrt(to.X ^ 2 + to.Z ^ 2)
		passages[index] =
			{ u = to.X / long, v = to.Z / long, long = long, wide = way.wide, rise = way.to.Y - base }
	end
	local function wall(u: number, v: number, r: number): (number, number)
		local most = math.max(half * 0.2, half - r)
		if math.max(math.abs(u), math.abs(v)) > most * 0.7 then
			for _, way in passages do
				local along, across = u * way.u + v * way.v, v * way.u - u * way.v
				if along > 0 and math.abs(across) < way.wide then
					along = math.min(along, way.long)
					return along * way.u - across * way.v, along * way.v + across * way.u
				end
			end
		end
		if v > 0 and math.abs(u) < door then
			return math.clamp(u, -door, door), math.min(v, half + 6 + r) -- the way out
		elseif shape == "square" then
			return math.clamp(u, -most, most), math.clamp(v, -most, most)
		end
		local far = math.sqrt(u * u + v * v)
		if far > most then
			return u / far * most, v / far * most
		end
		return u, v
	end
	return {
		ground = function(x: number, z: number): number
			for _, way in passages do
				local at = frame:PointToObjectSpace(Vector3.new(x, base, z))
				local along = at.X * way.u + at.Z * way.v
				if along > half and math.abs(at.Z * way.u - at.X * way.v) < way.wide + 1 then
					return base + way.rise * math.min(1, (along - half) / math.max(1, way.long - half))
				end
			end
			return base
		end,
		floor = function(x: number, z: number, top: number, tall: number): (number?, any)
			if solids then
				local y, thing = solids:Floor(x, z, top, tall)
				if y and thing and mine and mine(thing) then
					return y, thing
				end
			end
			return nil, nil
		end,
		push = function(
			x: number,
			z: number,
			r: number,
			low: number,
			top: number,
			tall: number
		): (number, number, any, number)
			local nx, nz, thing, far = x, z, nil, 0
			if solids then
				local px, pz, hit, most = solids:Push(x, z, r, low, top, tall)
				if hit and mine and mine(hit) then
					nx, nz, thing, far = px, pz, hit, most
				end
			end
			local at = frame:PointToObjectSpace(Vector3.new(nx, base, nz))
			local u, v = at.X, at.Z
			for _, post in posts or {} do -- the stove and the bed
				local du, dv = u - post.u, v - post.v
				local long, need = math.sqrt(du * du + dv * dv), post.r + r
				if long < need and long > 1e-3 then
					u, v = post.u + du / long * need, post.v + dv / long * need
				end
			end
			u, v = wall(u, v, r)
			local off = math.sqrt((u - at.X) ^ 2 + (v - at.Z) ^ 2)
			if off < 1e-4 then
				return nx, nz, thing, far
			end
			local to = frame:PointToWorldSpace(Vector3.new(u, 0, v))
			return to.X, to.Z, if off > far then "wall" else thing, math.max(off, far)
		end,
		roof = function(): (number, any)
			return base + high, "roof"
		end,
	}
end

-- Has gone out through the door.
function Rooms.left(frame: CFrame, size: number, at: Vector3): boolean
	return frame:PointToObjectSpace(at).Z > Stack.ROOMS[size + 1][1] / 2 + 0.8
end

return Rooms
