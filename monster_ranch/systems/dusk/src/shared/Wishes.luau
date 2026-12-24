--[[
	Wishes: what a giant out of a dream may want. Each is for another size of body, and one sees which by what stands there: a cake for a kitten,
	a star that runs for a horse, seats for houses, one great biscuit for a hill. Pure.

	  Wishes.ById[id]     size, need = seconds of one pair of hands (cakes: how many), alone = true: once is enough, however many are there
	                      hands(see, me, dt, now) -> work of this player in this moment
	  Wishes.seat(see, i) -> x, z            the i-th of SEATS round him
	  Wishes.star(see, now) -> x, z          where the star runs
	  Wishes.biscuit(see) -> x, z            before him
	  Wishes.cake(see, i) -> x, z            the i-th of CAKES; under see.spot is what he has lost
	see = the row of global.Dusk.now; me = { x, z, size, lights, moved }
]]

local Wishes = { SEATS = 8, CAKES = 6 }

local SEAT, TRACK, CAKE, BISCUIT = 100, 128, 124, 112 -- from his middle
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
		hands = function(see: any, me: any): number
			local x, z = Wishes.cake(see, see.spot)
			return if near(me, x, z, 13) then 1 else 0
		end,
	},
}

Wishes.List = List
Wishes.ById = {} :: { [string]: any }
for _, row in List do
	Wishes.ById[row.id] = row
end

return Wishes
