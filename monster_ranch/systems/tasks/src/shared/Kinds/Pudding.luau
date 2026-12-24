--!strict
--[[
	The pudding: a bowl as wide as a pond, a skin on it, and three sweets far out in the middle that somebody at the rim would so like to have.
	A kitten can walk there for ever, but cannot move a thing. A horse shoves, and the skin cracks under it after a moment; a house
	shoves twice as far, and it cracks at once. So: be small, grow for one good shove, be small again before it breaks.

		Pudding.make(seed) -> { sweets = { { x, z, kind } }, holes = { { x, z } }, line }       x, z from the middle of the bowl
		Pudding.at(sweet, time) -> x, z, speed        sweet = { x, z, vx, vz, since, dips, out = false | since when }: it rolls and gets slower
		Pudding.shove(kind, size) -> studs a second   how fast it rolls off; 0 for a kitten
		Pudding.cracks(load, size, seconds) -> load   0..1; at 1 it breaks. A kitten lets it heal
		Pudding.free(holes, n) -> x, z                where a sweet comes up again that has fallen in
		Pudding.lane(sweet, holes) -> dx, dz, hole?   the best way out from there, for somebody who knows the game
	now = { seed, sweets, holes = { { x, z, id } }, broke, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Pudding = {}

Pudding.WIDE = 34 -- studs from the middle to the end of the skin
Pudding.RIM = 38 -- and to the outside of the bowl
Pudding.BALL = 3.2 -- half a sweet
Pudding.HOLE = 4.2 -- half a hole
Pudding.HOLES = 7 -- so many at most, then the oldest has a skin again
Pudding.SLOW = 1.15 -- how fast a sweet stops rolling
Pudding.AGAIN = 0.35 -- seconds between two shoves
Pudding.LASTS = { 1.8, 0.85, 0.4 } -- seconds the skin carries a horse, a house, a hill
Pudding.HEALS = 1.3 -- seconds until nothing is left of a crack
Pudding.SINKS = 1.2 -- seconds a sweet is under
Pudding.STAMP = { 0.3, 0.5, 0.8 } -- a shove goes through the skin as well
local SPEED = { 15.5, 27, 38 }
-- a cherry; a marshmallow, which flies; a nut, which hardly moves
Pudding.KINDS = {
	cherry = { recipe = "toon/task_cherry", light = 1 },
	marsh = { recipe = "toon/task_marsh", light = 1.35 },
	nut = { recipe = "toon/task_nut", light = 0.75 },
}
local LINES = { "budling", "mochibun", "mossbun", "jellow", "yetikit" }

function Pudding.make(seed: number): any
	local rng = Rng.new(seed)
	local turn, sweets, holes = rng:Next() * math.pi * 2, {}, {}
	local kinds = rng:Shuffle({ "cherry", "cherry", "marsh", "nut" })
	for n = 1, 3 do
		local a, r = turn + n * 2.1 + rng:Next() * 0.6, 5 + rng:Next() * 7
		sweets[n] = { x = math.sin(a) * r, z = math.cos(a) * r, kind = kinds[n] }
	end
	for n = 1, math.floor(rng:Next() * 4) do -- somebody has tried before: none to three holes
		local a, r = turn + n * 2.1 + 1.2 + rng:Next() * 0.6, 20 + rng:Next() * 7
		holes[n] = { x = math.sin(a) * r, z = math.cos(a) * r, id = n }
	end
	return { sweets = sweets, holes = holes, line = LINES[1 + math.floor(rng:Next() * #LINES)] }
end

function Pudding.at(sweet: any, time: number): (number, number, number)
	local since = math.max(0, time - sweet.since)
	local left = math.exp(-Pudding.SLOW * since)
	local gone = (1 - left) / Pudding.SLOW
	local speed = math.sqrt(sweet.vx * sweet.vx + sweet.vz * sweet.vz) * left
	return sweet.x + sweet.vx * gone, sweet.z + sweet.vz * gone, if speed < 0.5 then 0 else speed
end

function Pudding.shove(kind: string, size: number): number
	return if size == 0 then 0 else SPEED[size] * Pudding.KINDS[kind].light
end

function Pudding.cracks(load: number, size: number, seconds: number): number
	if size == 0 then
		return math.max(0, load - seconds / Pudding.HEALS)
	end
	return load + seconds / Pudding.LASTS[size]
end

local function clear(holes: { any }, x: number, z: number, far: number): boolean
	for _, hole in holes do
		if (hole.x - x) ^ 2 + (hole.z - z) ^ 2 < far * far then
			return false
		end
	end
	return true
end

function Pudding.free(holes: { any }, n: number): (number, number)
	for step = 0, 24 do
		local a, r = n * 2.1 + step * 2.4, 3 + step * 0.9
		local x, z = math.sin(a) * r, math.cos(a) * r
		if clear(holes, x, z, Pudding.HOLE + Pudding.BALL + 2) then
			return x, z
		end
	end
	return 0, 0
end

function Pudding.lane(sweet: any, holes: { any }): (number, number, boolean)
	local x, z = sweet.x, sweet.z
	local out = if x * x + z * z < 1 then 0 else math.atan2(x, z)
	for step = 0, 12 do
		local a = out + math.ceil(step / 2) * 0.26 * (if step % 2 == 0 then 1 else -1)
		local dx, dz, free = math.sin(a), math.cos(a), true
		for _, hole in holes do
			local ahead = (hole.x - x) * dx + (hole.z - z) * dz
			local side = math.abs((hole.x - x) * dz - (hole.z - z) * dx)
			free = free and not (ahead > 0 and side < Pudding.HOLE + 1.5)
		end
		if free then
			return dx, dz, false
		end
	end
	return math.sin(out), math.cos(out), true
end

return Pudding
