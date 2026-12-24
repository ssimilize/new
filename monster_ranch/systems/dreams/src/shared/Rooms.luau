--[[
	Rooms: the twelve questions of size (README). A room is numbers; its answers are worked out from those numbers and from what a body can
	do (Config.BODY), never written down as words. So a room that is built is a room that can be done.

	  Rooms.List                      { { id, size = { sizes it is about }, make = fn(rng, level) -> numbers, ways = fn(room) -> { way } } }
	  Rooms.make(id, rng, level)      -> room = { id, gate?, toy?, ... }        level 0 easy to 1 hard
	  Rooms.ways(room)                -> { way }, without what a trouble changes

	way  = { by = size I ride, set = { sizes put down }?, grow = size of the toy?, stuff?, call = a power?, slow = seconds in the open?, }
	toy  = { natural, needs }: the thing of the room one can change; gate = true: the server opens it when it saw the answer
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Config = require(script.Parent.Config)

local BODY = Config.BODY

local Rooms = {}

export type Way =
	{ by: number, set: { number }?, grow: number?, stuff: string?, call: string?, slow: number? }

-- Every size for which `fits` says yes becomes a way.
local function each(ways: { Way }, fits: (number) -> boolean, more: { [string]: any }?)
	for size = 0, 3 do
		if fits(size) then
			local way: any = { by = size }
			for key, value in more or {} do
				way[key] = value
			end
			table.insert(ways, way)
		end
	end
end

-- The smallest size whose number in `row` is at least `need`; nil = none.
local function least(row: { number }, need: number): number?
	for index, value in row do
		if value >= need then
			return index - 1
		end
	end
	return nil
end

-- Over a hole of `wide` studs.
local function across(wide: number, toy: any): { Way }
	local ways: { Way } = {}
	each(ways, function(size)
		return BODY.leap[size + 1] >= wide
	end, { slow = 3 })
	each(ways, function(size)
		return BODY.leap[size + 1] < wide and Big.SIZES[size + 1].speed * Config.INK >= wide
	end, { stuff = "ink" })
	each(ways, function(size)
		return size <= 1 and BODY.leap[size + 1] < wide and BODY.leap[size + 1] * Config.MOON >= wide
	end, { stuff = "moon" })
	each(ways, function(size)
		return size <= 1
	end, { stuff = "foil" })
	local plank = least(BODY.long, wide + 4)
	if plank then
		each(ways, function(size)
			return size < plank
		end, { set = { plank } })
	end
	if toy then
		each(ways, function(size)
			return size < toy.needs
		end, { grow = toy.needs })
	end
	table.insert(ways, { by = 1, call = "float" })
	table.insert(ways, { by = 0, call = "lasso" })
	table.insert(ways, { by = 1, call = "lasso" })
	if toy then
		table.insert(ways, { by = 0, call = "bloom" })
		table.insert(ways, { by = 1, call = "bloom" })
	end
	return ways
end

-- Something has to weigh at least `weight` (exactly, on a scale) while I go through a gate `high` studs high.
local function weigh(weight: number, high: number, toy: any): { Way }
	local ways: { Way } = {}
	local function under(size: number): boolean
		return BODY.high[size + 1] <= high
	end
	each(ways, under, { set = { weight } })
	if toy then
		each(ways, under, { grow = toy.needs })
	end
	each(ways, function(size)
		return BODY.step[size + 1] >= Config.WALL -- one stride, over the wall
	end)
	each(ways, under, { set = { weight - 1 }, call = "echo" })
	if toy then
		each(ways, under, { call = "bloom" })
	end
	if weight == 1 then
		table.insert(ways, { by = 1, call = "copy" })
	end
	return ways
end

local List: { any } = {
	{
		id = "crack",
		size = { 0, 3 },
		make = function(rng, level)
			return { crack = if level > 0.5 then 2.4 else rng:Float(2.6, 4), high = Config.WALL }
		end,
		ways = function(room)
			local ways: { Way } = {}
			each(ways, function(size)
				return BODY.high[size + 1] <= room.crack
			end)
			each(ways, function(size)
				return BODY.high[size + 1] > room.crack and BODY.high[size + 1] * Config.SQUEEZE <= room.crack
			end, { stuff = "clay" })
			each(ways, function(size)
				return BODY.step[size + 1] >= room.high
			end)
			each(ways, function(size)
				return size == 1 or size == 2
			end, { stuff = "plush", slow = 6 })
			table.insert(ways, { by = 1, call = "comet" })
			table.insert(ways, { by = 2, call = "lasso" })
			return ways
		end,
	},
	{
		id = "gap",
		size = { 1, 2 },
		make = function(rng, level)
			return { wide = rng:Float(42, 43 + 2 * level), toy = { natural = 0, needs = 2 } }
		end,
		ways = function(room)
			return across(room.wide, room.toy)
		end,
	},
	{
		id = "canyon",
		size = { 3 },
		make = function(rng)
			return { wide = rng:Float(64, 78), toy = { natural = 1, needs = 3 } }
		end,
		ways = function(room)
			return across(room.wide, room.toy)
		end,
	},
	{
		id = "river",
		size = { 2, 0 },
		make = function(rng, level)
			return { deep = rng:Float(11, 13 + 3 * level), wide = 60 }
		end,
		ways = function(room)
			local ways: { Way } = { { by = 0, slow = 9 } } -- on the toy boat
			each(ways, function(size)
				return BODY.high[size + 1] * 0.7 >= room.deep
			end, { slow = 4 })
			table.insert(ways, { by = 1, call = "bubble" })
			return ways
		end,
	},
	{
		id = "plate",
		size = { 1, 0 },
		make = function(rng, level)
			local weight = if rng:Next() < 0.35 + 0.3 * level then 2 else 1
			return {
				gate = true,
				weight = weight,
				high = if weight == 1 then 10 else 9,
				toy = { natural = 0, needs = weight },
			}
		end,
		ways = function(room)
			local ways = weigh(room.weight, room.high, room.toy)
			table.insert(ways, { by = 0, call = "slam" })
			table.insert(ways, { by = 1, call = "slam" })
			return ways
		end,
	},
	{
		id = "ledge",
		size = { 3, 1 },
		make = function(rng)
			return { high = rng:Float(19, 21.5), toy = { natural = 0, needs = 1 } }
		end,
		ways = function(room)
			local ways: { Way } = {}
			each(ways, function(size)
				return BODY.step[size + 1] >= room.high
			end)
			-- The grown cushion throws whoever is not bigger than itself.
			each(ways, function(size)
				return size <= room.toy.needs
			end, { grow = room.toy.needs })
			-- Up over the back of one who stands there.
			each(ways, function(size)
				return size <= 1
			end, { set = { 2 } })
			table.insert(ways, { by = 1, stuff = "moon" })
			table.insert(ways, { by = 0, stuff = "plush", slow = 4 })
			table.insert(ways, { by = 1, stuff = "plush" })
			table.insert(ways, { by = 0, call = "updraft" })
			table.insert(ways, { by = 1, call = "updraft" })
			table.insert(ways, { by = 0, call = "bloom" })
			table.insert(ways, { by = 1, call = "bloom" })
			return ways
		end,
	},
	{
		id = "gust",
		size = { 2, 0 },
		make = function()
			return { force = 2, groove = 3 } -- blows away what weighs less; the groove is so deep
		end,
		ways = function(room)
			local ways: { Way } = {}
			each(ways, function(size)
				return BODY.weight[size + 1] >= room.force
			end, { slow = 5 })
			each(ways, function(size)
				return BODY.high[size + 1] <= room.groove
			end, { slow = 7 })
			each(ways, function(size)
				return size == 1
			end, { stuff = "clay", slow = 6 }) -- flat in the groove
			table.insert(ways, { by = 0, call = "blackhole" })
			table.insert(ways, { by = 1, call = "blackhole" })
			return ways
		end,
	},
	{
		id = "hush",
		size = { 0, 3 },
		make = function(rng, level)
			return { gate = true, sleepers = rng:Int(6, 8 + math.floor(4 * level)), loud = 1 } -- from this weight on a step wakes them
		end,
		ways = function(room)
			local ways: { Way } = {}
			each(ways, function(size)
				return BODY.weight[size + 1] < room.loud
			end, { slow = 8 })
			table.insert(ways, { by = 1, stuff = "fluff" })
			table.insert(ways, { by = 2, stuff = "fluff", slow = 5 })
			table.insert(ways, { by = 3 }) -- one stride, over all of them
			table.insert(ways, { by = 1, call = "cloud" })
			table.insert(ways, { by = 1, call = "copy" })
			return ways
		end,
	},
	{
		id = "march",
		size = { 1, 2 },
		make = function(rng, level)
			return { rows = 2 + math.floor(level * 2), pace = rng:Float(14, 18 + 6 * level), under = 2.6 }
		end,
		ways = function(room)
			local ways: { Way } = { { by = 1 } }
			each(ways, function(size)
				return BODY.high[size + 1] <= room.under
			end, { slow = 6 })
			each(ways, function(size)
				return size >= 2
			end, { slow = 4 })
			table.insert(ways, { by = 1, call = "blackhole" })
			return ways
		end,
	},
	{
		id = "guard",
		size = { 0, 2 },
		make = function(rng, level)
			local bodies = {}
			local was = -1
			for index = 1, if level > 0.6 then 3 else 2 do
				repeat
					bodies[index] = rng:Int(0, 3)
				until bodies[index] ~= was
				was = bodies[index]
			end
			return { gate = true, bodies = bodies }
		end,
		-- One answer for each of his bodies: the way is as dear as the dearest of them (Solver asks `turns`).
		ways = function(room)
			local dear = 0
			for _, body in room.bodies do
				local best
				for size = 0, 3 do
					if best == nil and Big.clash(size, body) == 1 then
						best = size
					end
				end
				dear = math.max(dear, best or 3)
			end
			return { { by = dear } }
		end,
	},
	{
		id = "scale",
		size = { 1, 2 },
		make = function(rng, level)
			local weight = if rng:Next() < 0.3 + 0.4 * level then 2 else 1
			return {
				gate = true,
				exact = true,
				weight = weight,
				high = 10,
				toy = { natural = 0, needs = weight },
			}
		end,
		ways = function(room)
			return weigh(room.weight, room.high, room.toy)
		end,
	},
	{
		id = "maze",
		size = { 0, 1, 2 },
		make = function(rng)
			return { high = 20, hole = 3, plan = rng:Int(1, 1e6) }
		end,
		ways = function(room)
			local ways: { Way } = { { by = 1, slow = 9 } }
			each(ways, function(size)
				return BODY.high[size + 1] <= room.hole
			end, { slow = 6 })
			each(ways, function(size)
				return BODY.high[size + 1] > room.high -- through the paper, or over it
			end, { slow = 4 })
			return ways
		end,
	},
}

local ById: { [string]: any } = {}
for _, row in List do
	ById[row.id] = row
end
Rooms.List, Rooms.ById = List, ById

function Rooms.make(id: string, rng: any, level: number): any
	local room = ById[id].make(rng, level)
	room.id = id
	return room
end

function Rooms.ways(room: any): { Way }
	return ById[room.id].ways(room)
end

return Rooms
