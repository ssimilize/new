--!strict
--[[
	Spot: the eight places on a hill and what stands round them, in studs of the world. Pure; the height of the ground is asked for by whoever needs it.

	  Spot.right(hill) -> x, z                      to the right of whoever looks where the wind blows
	  Spot.at(hill, side, ahead) -> x, z             from the middle of the row
	  Spot.place(hill, n, side?) -> x, z             where place n is; `side` studs beside it
	  Spot.offset(n) -> studs to the side            1 is the middle, 2 and 3 beside it ...
	  Spot.hay(n, h)       -> side, ahead            heap h, from place n      Spot.near(n) -> h    the one nearest to it
	  Spot.turn(hill) -> radians                     whoever stands so looks where the wind blows
	  Spot.sun(unix) -> n                            sunrises so far: a line is taken in at the next one
	  Spot.KIND, Spot.KINDS                          things of a tail as numbers
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(script.Parent.Config)

local Spot = { KINDS = {} :: { string }, KIND = {} :: { [string]: number } }
for _, lane in Config.THINGS do
	for _, kind in lane do
		if not Spot.KIND[kind] then
			table.insert(Spot.KINDS, kind)
			Spot.KIND[kind] = #Spot.KINDS
		end
	end
end

function Spot.right(hill: Config.Hill): (number, number)
	return -hill.way[2], hill.way[1]
end

function Spot.at(hill: Config.Hill, side: number, ahead: number): (number, number)
	local rx, rz = Spot.right(hill)
	return hill.x + rx * side + hill.way[1] * ahead, hill.z + rz * side + hill.way[2] * ahead
end

function Spot.offset(n: number): number
	return (if n % 2 == 0 then 1 else -1) * (n // 2) * Config.APART
end

function Spot.place(hill: Config.Hill, n: number, side: number?): (number, number)
	return Spot.at(hill, Spot.offset(n) + (side or 0), 0)
end

-- Heap `h` as whoever stands at place n sees it; Spot.near(n) is the one she flies into.
function Spot.hay(n: number, h: number): (number, number)
	local at = Config.HAY[h]
	return at[1] - Spot.offset(n), at[2]
end

function Spot.near(n: number): number
	local best, far = 1, math.huge
	for h, at in Config.HAY do
		local d = math.abs(at[1] - Spot.offset(n))
		if d < far then
			best, far = h, d
		end
	end
	return best
end

function Spot.turn(hill: Config.Hill): number
	return math.atan2(-hill.way[1], -hill.way[2])
end

function Spot.sun(unix: number): number
	return math.floor(unix / Lands.DAY - Config.SUNRISE / 24)
end

return Spot
