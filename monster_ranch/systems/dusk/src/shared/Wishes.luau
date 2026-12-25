--[[
	Wishes: what a giant out of a dream may want. Each is for another size of body, and one sees which by what stands there: a cake for a kitten,
	a star that runs for a horse, seats for houses, one great biscuit for a hill, and wafers that lift houses until they are as tall as he is. Pure.

	Here stand the five that may be anybody's. The two that only one giant has stand in shared/Own, one file each, and are listed here as well.

	  Wishes.ById[id]     size, need = seconds of one pair of hands (cakes: how many), alone = true: once is enough, however many are there,
	                      few = with four and more of them so many times as much
	                      pool, other: with fewer lights than that in all hands together he wishes for the other one instead
	                      hands(see, me, dt, now) -> work of this player in this moment
	  Wishes.seat(see, i) -> x, z            the i-th of SEATS round him
	  Wishes.star(see, now) -> x, z          where the star runs
	  Wishes.biscuit(see) -> x, z            before him
	  Wishes.cake(see, i) -> x, z            the i-th of CAKES; under see.spot is what he has lost
	  Wishes.plate(see, i) -> x, z           the i-th wafer before him, 1 the nearest to him; see.plates = how many there are, 2 or 3
	  Wishes.lift(see, i, now) -> studs      how far it is up: it rises under a house, the farther from him the higher, and sinks when she has gone
	  Wishes.up(see) -> studs                how far the last one goes up: three houses together are as tall as he is
	  Wishes.top(see, x, z, now) -> studs | nil      on what one stands there, over the ground
	see = the row of global.Dusk.now; me = { x, z, size, lights, moved }
]]

local Config = require(script.Parent.Config)

local Wishes = {
	SEATS = 8,
	CAKES = 6,
	WAFER = 20, -- half as wide as one of them is
	HOUSE = 26, -- as tall as a house is
	THICK = 3, -- as high as a wafer lies there
}

local SEAT, TRACK, CAKE, BISCUIT = 100, 128, 124, 112 -- from his middle
local PLATES, APART = 106, 37 -- the first of them, and from one to the next
local RISES, SINKS = 3, 1.4 -- seconds
local PACE = 40 -- studs a second of the star: a horse has to gallop

local function round(see: any, a: number, far: number): (number, number)
	return see.x + math.cos(a) * far, see.z + math.sin(a) * far
end

function Wishes.seat(see: any, i: number): (number, number)
	return round(see, (i - 0.5) / Wishes.SEATS * 2 * math.pi, SEAT)
end

function Wishes.star(see: any, now: number): (number, number)
	return round(see, (now - see.since) * PACE / TRACK, TRACK)
end

-- He looks the way he came: into the land.
function Wishes.biscuit(see: any): (number, number)
	return see.x - see.fx * BISCUIT, see.z - see.fz * BISCUIT
end

function Wishes.cake(see: any, i: number): (number, number)
	return round(see, i / Wishes.CAKES * 2 * math.pi + see.step, CAKE)
end

function Wishes.plate(see: any, i: number): (number, number)
	local far = PLATES + (i - 1) * APART
	return see.x - see.fx * far, see.z - see.fz * far
end

-- So far the last one lifts a house: then its head is where his is.
function Wishes.up(see: any): number
	return (Config.ById[see.giant] or Config.Giants[1]).high - Wishes.HOUSE
end

local function smooth(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

function Wishes.lift(see: any, i: number, now: number): number
	local one = see.lifts and see.lifts[i]
	if not one then
		return 0
	end
	local s = now - one.at
	local share = if one.on then smooth(s / RISES) else 1 - smooth(s / SINKS)
	if one.on ~= true and one.at == 0 then
		share = 0 -- nobody has been there yet
	end
	return share * Wishes.up(see) * (i - 1) / (see.plates - 1)
end

function Wishes.top(see: any, x: number, z: number, now: number): number?
	if see and see.wish == "tower" and (see.mood == "wish" or see.mood == "glad") then
		for i = 1, see.plates do
			local px, pz = Wishes.plate(see, i)
			if (x - px) ^ 2 + (z - pz) ^ 2 < Wishes.WAFER ^ 2 then
				return Wishes.THICK + Wishes.lift(see, i, now)
			end
		end
	end
	return nil
end

local function near(me: any, x: number, z: number, reach: number): boolean
	return (me.x - x) ^ 2 + (me.z - z) ^ 2 < reach * reach
end

local List = {
	{
		id = "wobble", -- wobble with him, houses on the seats
		size = 2,
		need = 14,
		hands = function(see: any, me: any, dt: number): number
			for i = 1, Wishes.SEATS do
				local x, z = Wishes.seat(see, i)
				if near(me, x, z, 26) then
					return dt
				end
			end
			return 0
		end,
	},
	{
		id = "race", -- chase the star, horses
		size = 1,
		need = 12,
		hands = function(see: any, me: any, dt: number, now: number): number
			local x, z = Wishes.star(see, now)
			return if me.moved > 14 * dt and near(me, x, z, 48) then dt else 0
		end,
	},
	{
		id = "tower", -- three houses, one over the other, are as tall as he is
		size = 2,
		need = 5,
		alone = true,
		plates = true,
		hands = function(see: any, me: any, dt: number): (number, number?)
			for i = 1, see.plates or 0 do
				local x, z = Wishes.plate(see, i)
				if near(me, x, z, Wishes.WAFER) then
					return dt, i
				end
			end
			return 0
		end,
	},
	{
		id = "hug", -- somebody as large as he is, at last
		size = 3,
		need = 6,
		alone = true,
		hands = function(see: any, me: any, dt: number): number
			local x, z = Wishes.biscuit(see)
			return if near(me, x, z, 46) then dt else 0
		end,
	},
	{
		id = "cherry", -- it has rolled away under one of the cakes, kittens
		size = 0,
		need = 2, -- finds; from four players on twice as many
		few = 2,
		hands = function(see: any, me: any): number
			local x, z = Wishes.cake(see, see.spot)
			return if near(me, x, z, 13) then 1 else 0
		end,
	},
}

for _, own in script.Parent.Own:GetChildren() do
	table.insert(List, require(own) :: any)
end
table.sort(List, function(a, b)
	return a.id < b.id
end)

Wishes.List = List
Wishes.ById = {} :: { [string]: any }
for _, row in List do
	Wishes.ById[row.id] = row
end

return Wishes
