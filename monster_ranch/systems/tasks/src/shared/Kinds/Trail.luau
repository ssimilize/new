--!strict
--[[
	Footprint trail: stand in the print with the same body, and the next one begins to glow. It leads through the whole land.

		Trail.make(seed, place) -> { prints = { { x, z, size, turn } }, line }      turn = where its toes point: at the next one
		Trail.par(seed, place, last?) -> seconds        somebody who runs well needs so long
		Trail.wide(size) -> studs across a print of this body
	The first print always lies at the place itself. Who made it sits at the end.
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Trail = {}

Trail.PRINTS = 10
Trail.SHORT = 5 -- the second trail of a day
Trail.STAND = 0.6 -- seconds one has to stand in it
Trail.IDLE = 420 -- seconds after which a trail nobody follows is blown away
local WIDE = { 3, 8, 20, 60 }
local SHY = { "inklet", "boolet", "frostfly", "twinklet", "silklet", "mossbun" }

function Trail.wide(size: number): number
	return WIDE[size + 1]
end

function Trail.make(seed: number, place: any): any
	local rng = Rng.new(seed)
	local left = table.clone(place.way)
	local at = table.remove(left, 1)
	local prints, last = {}, 1
	for n = 1, Trail.PRINTS do
		local size
		repeat
			size = math.floor(rng:Next() * 3)
		until size ~= last or rng:Chance(0.15)
		last = size
		prints[n] = {
			x = at[1] + (rng:Next() - 0.5) * 16,
			z = at[2] + (rng:Next() - 0.5) * 16,
			size = size,
			turn = 0,
		}
		-- one of the two nearest: it wanders, and does not jump about
		table.sort(left, function(a, b)
			return (a[1] - at[1]) ^ 2 + (a[2] - at[2]) ^ 2 < (b[1] - at[1]) ^ 2 + (b[2] - at[2]) ^ 2
		end)
		at = table.remove(left, if #left > 1 and rng:Chance(0.4) then 2 else 1)
	end
	for n, print in prints do
		local to = prints[n + 1] or prints[n - 1]
		print.turn = math.atan2(to.x - print.x, to.z - print.z)
	end
	return { prints = prints, line = SHY[1 + math.floor(rng:Next() * #SHY)] }
end

function Trail.par(seed: number, place: any, last: number?): number
	local prints, sum = Trail.make(seed, place).prints, 0
	for n = 2, last or #prints do
		local a, b = prints[n - 1], prints[n]
		local far = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
		sum += far / Big.SIZES[2].speed * 1.6 + Trail.STAND + 2 -- as a horse from print to print, a change of size in each
	end
	return sum
end

return Trail
