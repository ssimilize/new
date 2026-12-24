--!strict
--[[
	Pancake sumo: somebody round stands on a pancake in a giant pan and wants to push. He leans back, everybody sees where to, and shoots
	across. What happens to whom he meets is the whole game:
		one size smaller than he: she flies      two smaller: he slides away over her      the same: both bounce off
		larger: he bounces off her and sees stars
	At the end he stands on the rim and rows with his arms, or he has run into a berry: now a nudge is enough, by anybody. Best of three,
	and the pancake gets smaller each time.

		Sumo.make(seed) -> { line, berries = { { x, z } }, sizes = { 1 | 2 } }      x, z from the middle of the pan
		Sumo.wide(round) -> studs from the middle to the rim of the pancake; round = 1 2 3
		Sumo.at(plan, now, time) -> x, z, phase, share      phase = "wait" "wind" "slide" "dizzy" "fall"
		Sumo.far(plan, x, z, dx, dz, wide) -> studs, berry?     how far he slides from there in this direction, and into what
		Sumo.meets(size, his) -> "flies" "under" "bump" "wall"
		Sumo.clock(round) -> seconds he leans back, seconds he is dizzy
	now = { seed, n = which push, at, x, z, dx, dz, far, size, won, lost, fell = time | false }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Sumo = {}

Sumo.WIN = 2
Sumo.SPEED = 62 -- studs a second
Sumo.BERRY = 4 -- studs, half of one
Sumo.BODY = { 1.5, 4, 9 } -- half of his width, by size
Sumo.FALL = 2.4 -- seconds until he stands in the middle again
Sumo.GREET = 1.2
Sumo.PAN = 37
local WIDE = { 33, 28, 23 }
local WIND, DIZZY = { 1.7, 1.45, 1.2 }, { 2.6, 2.2, 1.9 }
local LINES = { "mochibun", "mossbun", "mudpuff", "jellow", "yetikit", "budling" }

function Sumo.make(seed: number): any
	local rng = Rng.new(seed)
	local berries, turn = {}, rng:Next() * math.pi * 2
	for n = 1, math.floor(rng:Next() * 4) do -- none, one, two, three
		local a, r = turn + n * 2.1 + (rng:Next() - 0.5) * 0.8, 13 + rng:Next() * 6
		berries[n] = { x = math.sin(a) * r, z = math.cos(a) * r }
	end
	local sizes = {}
	for n = 1, 16 do
		-- never the same more than twice
		sizes[n] = if n > 2 and sizes[n - 1] == sizes[n - 2]
			then 3 - sizes[n - 1]
			else 1 + math.floor(rng:Next() * 2)
	end
	return { line = LINES[1 + math.floor(rng:Next() * #LINES)], berries = berries, sizes = sizes }
end

function Sumo.wide(round: number): number
	return WIDE[math.clamp(round, 1, #WIDE)]
end

function Sumo.clock(round: number): (number, number)
	local n = math.clamp(round, 1, #WIND)
	return WIND[n], DIZZY[n]
end

function Sumo.far(plan: any, x: number, z: number, dx: number, dz: number, wide: number): (number, number?)
	-- to the rim: |p + d s| = wide - 3
	local along, r = x * dx + z * dz, wide - 3
	local best = math.max(0, -along + math.sqrt(math.max(0, along * along - (x * x + z * z) + r * r)))
	local which: number? = nil
	for n, berry in plan.berries do
		local ahead = (berry.x - x) * dx + (berry.z - z) * dz
		local side = math.abs((berry.x - x) * dz - (berry.z - z) * dx)
		local stops = ahead - Sumo.BERRY - 2
		if side < Sumo.BERRY + 3 and stops > 1 and stops < best then
			best, which = stops, n
		end
	end
	return best, which
end

function Sumo.at(now: any, time: number): (number, number, string, number)
	if now.n == 0 then
		return now.x, now.z, "wait", 0
	end
	local x, z = now.x + now.dx * now.far, now.z + now.dz * now.far
	if now.fell then
		return x, z, "fall", math.clamp((time - now.fell) / Sumo.FALL, 0, 1)
	end
	local wind, dizzy = Sumo.clock(now.won + now.lost + 1)
	local since = time - now.at
	if since < wind then
		return now.x, now.z, "wind", math.max(0, since / wind)
	end
	since -= wind
	local takes = now.far / Sumo.SPEED
	if since < takes then
		local gone = since * Sumo.SPEED
		return now.x + now.dx * gone, now.z + now.dz * gone, "slide", since / takes
	end
	return x, z, "dizzy", (since - takes) / dizzy
end

function Sumo.meets(size: number, his: number): string
	local more = size - his
	return if more > 0 then "wall" elseif more == 0 then "bump" elseif more == -1 then "flies" else "under"
end

return Sumo
