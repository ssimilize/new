--[[
	Make: a floor out of its seed, the same on the server and on every client. Nothing is built that the team cannot do (Solver).

	  Make.allows(floor) -> lights           less floor by floor, and from 37 on every ninth floor begins with less as well
	                                         Make.troubles(dream, floor) -> { power }     one more after every ninth floor
	  Make.floor(dream, floor, door) -> { floor, allows, troubles, rooms, hide, start, doors, frames }
	      dream = { seed, place, trouble, wish, kit }        door = the size of the door she came through, 0 to 3
	      rooms   { room }, each with x, z, turn (quarter turns, 0 looks north), shelter?, look = its own seed
	      hide    { room, size }: where the small thing of the wish is, and the body that gets at it
	      doors   { x, z, turn }: the hem with the four doors
	  Make.point(frame, right, ahead) -> x, z      a place in a room: studs to the right of its middle line, studs from its beginning
	  Make.inside(frame, x, z) -> right, ahead     and back
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rng = require(ReplicatedStorage.Packages.Rng)
local Config = require(script.Parent.Config)
local Rooms = require(script.Parent.Rooms)
local Solver = require(script.Parent.Solver)
local Troubles = require(script.Parent.Troubles)

local ROOM = Config.ROOM
local TRIES = 8 -- rolls of one question before another one is asked

local Make = {}

function Make.allows(floor: number): number
	local stretch = (floor - 1) // #Config.ALLOWS + 1
	local least = Config.BEGINS[math.min(stretch, #Config.BEGINS)]
	return math.min(Config.ALLOWS[(floor - 1) % #Config.ALLOWS + 1], least)
end

function Make.troubles(dream: any, floor: number): { string }
	local list = { dream.trouble }
	local rng = Rng.new(Rng.seed(dream.seed, "troubles"))
	for _ = 1, math.min((floor - 1) // #Config.ALLOWS, 3) do
		local more
		repeat
			more = rng:Pick(Troubles.List).id
		until not table.find(list, more)
		table.insert(list, more)
	end
	return list
end

-- Quarter turns: 0 looks to -z, 1 to +x, 2 to +z, 3 to -x.
local AHEAD = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } }

function Make.point(frame: any, right: number, ahead: number): (number, number)
	local a = AHEAD[frame.turn % 4 + 1]
	return frame.x + a[1] * ahead - a[2] * right, frame.z + a[2] * ahead + a[1] * right
end

function Make.inside(frame: any, x: number, z: number): (number, number)
	local a = AHEAD[frame.turn % 4 + 1]
	local dx, dz = x - frame.x, z - frame.z
	return -a[2] * dx + a[1] * dz, a[1] * dx + a[2] * dz
end

-- Which question comes next: what the trouble likes and what the door has promised come more often, nothing twice.
local function weights(asked: { [string]: boolean }, likes: { [string]: boolean }, door: number?): { number }
	local list = {}
	for index, kind in Rooms.List do
		local weight = if asked[kind.id] then 0 else 2
		weight *= if likes[kind.id] then 2.5 else 1
		weight *= if door and table.find(kind.size, door) then 2.5 else 1
		list[index] = weight
	end
	return list
end

-- Two rooms one after the other must not be done by the same body.
local function changes(sizes: { [number]: boolean }, before: { [number]: boolean }?): boolean
	if before == nil then
		return true
	end
	for size = 0, 3 do
		if (sizes[size] == true) ~= (before[size] == true) then
			return true
		end
	end
	return false
end

local function question(
	rng: any,
	troubles: { string },
	kit: any,
	asked: any,
	door: number?,
	level: number,
	before: any
): (any, any)
	local likes = {}
	for _, id in troubles do
		for _, room in Troubles.ById[id].likes do
			likes[room] = true
		end
	end
	local spare, spareSizes
	for try = 1, TRIES * 4 do
		local list = weights(asked, likes, door)
		local room = Rooms.make(Rooms.List[rng:Weighted(list)].id, rng, level)
		for _, shelter in { false, true } do
			room.shelter = if shelter then Troubles.ById[troubles[1]].shelter else nil
			local count, sizes = Solver.answers(room, troubles, kit)
			if next(sizes) ~= nil then
				-- The guard is a row of questions by himself, each with one answer.
				if (count >= 2 or room.bodies) and changes(sizes, before) then
					return room, sizes
				elseif not spare or (shelter == false and try <= TRIES) then
					spare, spareSizes = table.clone(room), sizes
				end
			end
		end
	end
	if spare then
		return spare, spareSizes
	end
	-- The maze can be done by everybody who has legs.
	local room = Rooms.make("maze", rng, level)
	room.shelter = Troubles.ById[troubles[1]].shelter
	local _, sizes = Solver.answers(room, troubles, kit)
	return room, sizes
end

function Make.floor(dream: any, floor: number, door: number?): any
	local rng = Rng.new(Rng.seed(dream.seed, floor, door or "bed"))
	local allows, troubles = Make.allows(floor), Make.troubles(dream, floor)
	local kit = {
		lights = math.min(dream.kit.lights, allows),
		team = dream.kit.team,
		calls = dream.kit.calls or {},
	}
	local level = math.min((floor - 1) / #Config.ALLOWS, 1)
	local asked: { [string]: boolean } = {}
	local rooms = {}
	local before
	local count = 3
	-- A way that bends: never back on itself, so no room lies on another one.
	local x, z, turn = 0, (count * (ROOM.long + ROOM.hem)) / 2, 0
	local start = { x = x, z = z + ROOM.hem, turn = 0 }
	for index = 1, count do
		local room, sizes =
			question(rng, troubles, kit, asked, if index == 1 then door else nil, level, before)
		asked[room.id] = true
		before = sizes
		room.index, room.look = index, rng:Int(1, 1e9)
		room.x, room.z, room.turn = x, z, turn % 4
		rooms[index] = room
		x, z = Make.point(room, 0, ROOM.long)
		if index < count then
			-- The hem: a square corner, as wide as a room when the way turns there.
			local bend = rng:Pick(if turn == 0 then { -1, 0, 1 } else { -turn, 0 })
			local hem = { x = x, z = z, turn = turn % 4 }
			if bend == 0 then
				x, z = Make.point(hem, 0, ROOM.hem)
			else
				local half = ROOM.wide / 2
				x, z = Make.point(hem, bend * half, half)
			end
			room.bend = bend
			turn += bend
		end
	end
	-- The small thing of the wish: somewhere a body can go that this team can have.
	local least = 0
	for size = 1, 2 do
		if Solver.fits({ by = size }, {}, kit) and rng:Chance(0.6) then
			least = size
		end
	end
	return {
		floor = floor,
		allows = allows,
		troubles = troubles,
		rooms = rooms,
		start = start,
		hide = { room = rng:Int(1, count), size = least, side = if rng:Chance(0.5) then 1 else -1 },
		doors = { x = x, z = z, turn = turn % 4 },
	}
end

-- On which floor they all wake up.
function Make.last(first: number, week: any?): number
	if week then
		return Config.WEEK.last -- one goes on as long as they sleep
	end
	return first + (if first + Config.FLOORS - 1 >= Config.LONG_FROM then Config.LONG else Config.FLOORS) - 1
end

return Make
