--!strict
--[[
	Duel: two or more players on the pancake of the wild one with the spatula. He steps aside and stamps three times, then whoever runs into
	somebody pushes her, by the same table as his (Kinds/Sumo meets): one size smaller flies, two smaller lets the big one slide on over
	her, across the butter and over the rim, the same bounce apart, larger is a wall. Who leaves the pancake is out; the last one has the
	round. The pancake is eaten smaller all the time, so nobody can wait.

		Duel.wide(since) -> studs from the middle to the rim, `since` seconds after the round began
		Duel.meet(a, b) -> nil | hit      a, b = { x, z, vx, vz, size }; hit = { by = 1 | 2, what, dx, dz }: who pushed, and where to
		Duel.throws(what, by) -> up, along | nil      how the one who pushed (by) or the other is thrown, along dx dz; nil = not at all
	open[task].now.duel = false | { n = which round, at = when it begins, inn = { [u<id>] = true }, points = { [u<id>] = n }, draws, met,
		over = false | { user = id | 0, at }, hit = false | { n, at, by = id, to = id, what, dx, dz, x, z } }
]]
local Sumo = require(script.Parent.Kinds.Sumo)

local Duel = {}

Duel.WIN = 2
Duel.READY = 3 -- seconds he stamps before a round
Duel.LATE = 8 -- seconds they have to come back onto the pancake
Duel.PAUSE = 2.5 -- after a round
Duel.LONG = 60 -- then nobody has won it
Duel.DRAWS = 3 -- so often nobody wins, and he pushes again himself
Duel.LARGEST = 2 -- a hill does not fit into the pan
Duel.AGAIN = 0.9 -- seconds before the same two can meet again
local LEAST, BITE, EVERY = 9, 4, 6
local FAST = 7 -- studs a second towards her: less is standing together

function Duel.wide(since: number): number
	return math.max(LEAST, Sumo.wide(1) - BITE * math.max(0, since // EVERY))
end

local function half(size: number): number
	return Sumo.BODY[math.min(size, 2) + 1]
end

function Duel.meet(a: any, b: any): any
	local x, z = b.x - a.x, b.z - a.z
	local far = math.sqrt(x * x + z * z)
	if far > half(a.size) + half(b.size) + 2 then
		return nil
	elseif far < 0.1 then
		x, z, far = 1, 0, 1
	end
	x, z = x / far, z / far
	local mine, hers = a.vx * x + a.vz * z, -(b.vx * x + b.vz * z) -- how fast each comes towards the other
	if math.max(mine, hers) < FAST or mine + hers < FAST then
		return nil
	elseif mine >= hers then
		return { by = 1, what = Sumo.meets(b.size, a.size), dx = x, dz = z }
	end
	return { by = 2, what = Sumo.meets(a.size, b.size), dx = -x, dz = -z }
end

local THROWS: { [string]: { { number }? } } = {
	flies = { nil, { 56, 58 } },
	under = { { 14, 52 }, nil },
	bump = { { 20, -24 }, { 20, 24 } },
	wall = { { 26, -36 }, nil },
}

function Duel.throws(what: string, by: boolean): (number?, number?)
	local row = THROWS[what][if by then 1 else 2]
	if row then
		return row[1], row[2]
	end
	return nil, nil
end

-- What somebody who knows the game does against one of this size, with so many lights: the size she takes, and whether she runs at her.
function Duel.answer(his: number, most: number): (number, boolean)
	if his < 2 and most > his then
		return his + 1, true
	elseif his >= 2 then
		return 0, false -- let him come, and slide
	end
	return his, true
end

return Duel
