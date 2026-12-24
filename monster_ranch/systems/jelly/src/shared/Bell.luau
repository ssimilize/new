--!strict
--[[
	Bell: Under the Bell, the hall inside Medusa (lands/jelly.md, section 4.3). One falls in at her mouth, out of a great height, in the
	two beats between two bubbles, and climbs a chain of pearls to the first bubble she ever blew.

	  Bell.swallows(size, fell, beat) -> boolean     the mouth is open, she comes from high enough, and fits
	  Bell.PEARLS  { { x, y, z } }                   from the middle of the floor; the first one lies on it
	  Bell.pearl(x, y, z) -> n | nil                 the pearl under these feet
	  Bell.new() -> run
	  Bell.touch(run, n, tapped) -> to | nil         in time: on to the next one, PEARLS + 1 = into the bubble; else she bounces where
	                                                 she is, once: the second miss bursts the pearl
	  Bell.gone(run, n) -> boolean                   Bell.floor(run)     she is down again: all pearls are back
]]

local Clock = require(script.Parent.Clock)

local COUNT = 16
local TURN = math.rad(50)

local Bell = {
	Y = -400, -- of its floor
	R = 76,
	HIGH = 150,
	IN = 60, -- so high over the floor one comes out of her mouth
	FELL = 45, -- a jump of one's own is not enough: from the cake, or after three good bounces
	LARGEST = 2, -- a hill does not fit between her lips
	WIDE = 7, -- of a pearl
	SOONEST = 8, -- seconds: nobody is up there earlier
	STARS = 30, -- in the first bubble, once a day
	DOOR = math.pi, -- the angle of the way out
	PEARLS = {} :: { { x: number, y: number, z: number } },
	BUBBLE = { x = 0, y = 0, z = 0, r = 12 },
}

for n = 1, COUNT do
	local up = (n - 1) / (COUNT - 1)
	local r = 46 - 26 * up
	Bell.PEARLS[n] = { x = math.sin(n * TURN) * r, y = 3 + 96 * up, z = math.cos(n * TURN) * r }
end
Bell.BUBBLE.y = Bell.PEARLS[COUNT].y + 16

export type Run = { missed: { [number]: number } }

function Bell.swallows(size: number, fell: number, beat: number): boolean
	return size <= Bell.LARGEST and fell >= Bell.FELL and Clock.open(beat)
end

function Bell.pearl(x: number, y: number, z: number): number?
	for n, one in Bell.PEARLS do
		if (x - one.x) ^ 2 + (z - one.z) ^ 2 < Bell.WIDE * Bell.WIDE and math.abs(y - one.y) < 5 then
			return n
		end
	end
	return nil
end

function Bell.new(): Run
	return { missed = {} }
end

function Bell.touch(run: Run, n: number, tapped: boolean): number?
	if tapped then
		return n + 1
	end
	run.missed[n] = (run.missed[n] or 0) + 1
	return nil
end

function Bell.gone(run: Run, n: number): boolean
	return (run.missed[n] or 0) >= 2
end

function Bell.floor(run: Run)
	table.clear(run.missed)
end

return Bell
