--!strict
--[[
	The flower that shuts: a bud as large as a hut, and somebody in it who has dropped off over the honey. Three roots end in a cushion;
	weight on the one that glows opens the bud, the more the quicker, and as soon as it is gone the petals close again. Only a kitten fits
	between them. So: be heavy, run, be small, in before it shuts. Three times, each time from a cushion further away.

		Flower.make(seed) -> { cushions = { { x, z } }, line }       in their order, x, z from the middle of the flower
		Flower.open(open, lights, seconds, round) -> 0..1            how far it is open after these seconds with so much weight
		Flower.fits(open, size, far) -> boolean                      somebody of this size, so far from the middle, is in it
	now = { seed, round, open = 0..1, at = when that was, lights, inn = when somebody got in last, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Flower = {}

Flower.ROUNDS = 3
Flower.HEART = 5.5 -- studs from the middle: there one is inside
Flower.PETALS = 11 -- so far they reach when it is open
Flower.CUSHION = 7 -- half a cushion
Flower.GAP = 0.3 -- so far it must be open for a kitten to slip in
Flower.REST = 1.6
local FAR = { 24, 30, 36 }
local SHUTS = { 2.8, 2.4, 2.1 }
local LINES = { "budling", "twinklet", "bubblin", "mossbun" }

function Flower.make(seed: number): any
	local rng = Rng.new(seed)
	local turn, way, cushions = rng:Next() * math.pi * 2, if rng:Next() < 0.5 then 1 else -1, {}
	for n, far in FAR do
		local a = turn + way * n * 2.1 + (rng:Next() - 0.5) * 0.7
		cushions[n] = { x = math.sin(a) * far, z = math.cos(a) * far }
	end
	return { cushions = cushions, line = LINES[1 + math.floor(rng:Next() * #LINES)] }
end

function Flower.open(open: number, lights: number, seconds: number, round: number): number
	if lights > 0 then
		return math.min(1, open + seconds * (0.35 + 0.15 * lights))
	end
	return math.max(0, open - seconds / SHUTS[math.min(round, #SHUTS)])
end

function Flower.fits(open: number, size: number, far: number): boolean
	return size == 0 and far < Flower.HEART and open > Flower.GAP
end

return Flower
