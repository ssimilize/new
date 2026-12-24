--!strict
--[[
	The lamps that go out: a ring of them in the shade, low ones under a leaf, where only a kitten gets, and high ones on a stalk that want
	somebody tall. A touch lights one, and it burns only a while. All of them at once, and it gets a round brighter: one lamp more. So the
	way counts: which first, and as whom do I run there?

		Lamps.make(seed) -> { lamps = { { x, z, high } } }      all there can be; round n uses the first Lamps.count(n). x, z from the middle
		Lamps.count(round) -> n        Lamps.burns(round) -> seconds
		Lamps.touch(lamp, size, far) -> boolean       somebody of this size, so far from it, lights it
	now = { seed, round, lit = { [n] = when | false }, glad = when the round before was done, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Lamps = {}

Lamps.ROUNDS = 3
Lamps.WIDE = 21 -- studs from the middle
Lamps.REST = 1.2 -- seconds between two rounds
local COUNT = { 3, 4, 5 }
local BURNS = { 5, 4.4, 4.2 }

function Lamps.count(round: number): number
	return COUNT[math.min(round, #COUNT)]
end

function Lamps.burns(round: number): number
	return BURNS[math.min(round, #BURNS)]
end

function Lamps.make(seed: number): any
	local rng = Rng.new(seed)
	local turn, places = rng:Next() * math.pi * 2, {}
	for n = 1, 5 do
		local a = turn + n * 2 * math.pi / 5 + (rng:Next() - 0.5) * 0.4
		local r = Lamps.WIDE * (0.78 + 0.22 * rng:Next())
		places[n] = { x = math.sin(a) * r, z = math.cos(a) * r }
	end
	rng:Shuffle(places)
	local high = rng:Next() < 0.5
	local lamps = {}
	for n, place in places do
		-- the first two are never alike; after that as it comes, but not four of one kind
		if n <= 2 then
			high = not high
		else
			high = rng:Next() < 0.5
		end
		lamps[n] = { x = place.x, z = place.z, high = high }
	end
	if lamps[3].high == lamps[4].high and lamps[4].high == lamps[5].high then
		lamps[5].high = not lamps[5].high
	end
	return { lamps = lamps }
end

function Lamps.touch(lamp: any, size: number, far: number): boolean
	if lamp.high then
		return size > 0 and far < 4 + size * 3
	end
	return size == 0 and far < 4
end

return Lamps
