--!strict
--[[
	Fit: does the right body stand in the right place? Pure rules for everything that asks "who should be big now".

		Fit.reach(size) -> studs           how far a body reaches when it lies down
		Fit.needs(wide) -> size            the smallest that reaches across; 4 = nobody
		Fit.across(size, wide) -> "short" | "fits" | "steep"      steep: it reaches, but one has to climb over a mountain
		Fit.near(a, b, reach) -> boolean   { x, z } both
		Fit.sum(sizes) -> lights
		Fit.into(place, x, z) -> right, ahead     a point of the world in the frame of a place { x, z, turn }, front = ahead
		Fit.out(place, right, ahead) -> x, z      and back
]]
local Big = require(game:GetService("ReplicatedStorage").Content.Big)

type Spot = { x: number, z: number }
type Place = { x: number, z: number, turn: number? }

local Fit = {}

Fit.LONG = 1.5 -- a body that lies down is so many times as long as it is high

function Fit.reach(size: number): number
	return Big.SIZES[size + 1].studs * Fit.LONG
end

function Fit.needs(wide: number): number
	for size = 0, 3 do
		if Fit.reach(size) >= wide then
			return size
		end
	end
	return 4
end

function Fit.across(size: number, wide: number): string
	local needs = Fit.needs(wide)
	return if size < needs then "short" elseif size == needs then "fits" else "steep"
end

function Fit.near(a: Spot, b: Spot, reach: number): boolean
	return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 <= reach * reach
end

function Fit.sum(sizes: { number }): number
	local lights = 0
	for _, size in sizes do
		lights += Big.cost(size)
	end
	return lights
end

-- turn is the angle around y (radians) of a CFrame whose front, +z of every Kit thing, looks where `ahead` points.
function Fit.into(place: Place, x: number, z: number): (number, number)
	local dx, dz = x - place.x, z - place.z
	local c, s = math.cos(place.turn or 0), math.sin(place.turn or 0)
	return dx * c - dz * s, dx * s + dz * c
end

function Fit.out(place: Place, right: number, ahead: number): (number, number)
	local c, s = math.cos(place.turn or 0), math.sin(place.turn or 0)
	return place.x + right * c + ahead * s, place.z - right * s + ahead * c
end

return Fit
