--!strict
--[[
	Bedtime: somebody as big as a house sleeps in the middle of the road. Its bed waits somewhere else.

		Bedtime.make(seed, place) -> { line, bed = { x, z, turn }, period, share }
		Bedtime.breath(plan, now) -> 0..1, inside     how full it is; inside = it breathes in: only now its size can be changed
	Each one has its own rhythm, so nobody can count: one has to look at the bubble at its nose.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Bedtime = {}

Bedtime.LINES = { "budling", "mochibun", "mossbun", "mudpuff", "cindlet", "staticat", "jellow", "yetikit" }
Bedtime.NATURAL = 2
Bedtime.TAKE = 8 -- studs: so near it hops onto a back
Bedtime.BED = 15 -- studs from the middle of the bed that count as in it
Bedtime.LATE = 0.25 -- seconds the server is behind, or a finger

function Bedtime.make(seed: number, place: any): any
	local rng = Rng.new(seed)
	local bed = place.beds[1 + math.floor(rng:Next() * #place.beds)]
	return {
		line = Bedtime.LINES[1 + math.floor(rng:Next() * #Bedtime.LINES)],
		bed = { x = bed[1], z = bed[2], turn = math.atan2(place.x - bed[1], place.z - bed[2]) },
		turn = rng:Next() * math.pi * 2,
		period = 2.6 + 1.3 * rng:Next(),
		share = 0.42 + 0.16 * rng:Next(), -- of it, for breathing in
	}
end

function Bedtime.breath(plan: any, now: number): (number, boolean)
	local t = (now / plan.period) % 1
	if t < plan.share then
		return math.sin(t / plan.share * math.pi / 2), true
	end
	local u = (t - plan.share) / (1 - plan.share)
	return 1 - u * u * (3 - 2 * u), false
end

-- For whoever judges: the same, and kind at the edges.
function Bedtime.may(plan: any, now: number): boolean
	local _, a = Bedtime.breath(plan, now)
	local _, b = Bedtime.breath(plan, now - Bedtime.LATE)
	return a or b
end

return Bedtime
