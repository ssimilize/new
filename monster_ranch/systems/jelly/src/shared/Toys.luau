--!strict
--[[
	Toys: two instruments one plays with the whole body. A run is a table the caller keeps; both only know numbers.

	The gumdrop steps (five in a row, small to large):
	  Toys.steps() -> run
	  Toys.step(run, n, tapped) -> to | nil      she touches gumdrop n: the one it throws her to, 6 = over the gate; nil: no throw,
	                                             she bounces where she is and may try again: a miss never costs the way
	The harp on the bridge (five ribs, 26 studs apart: a horse at a gallop needs just a beat from one to the next):
	  Toys.harp() -> run
	  Toys.pluck(run, rib, beat) -> { note = 1..5, even = in time with the one before, song = all five, one after the other, in time }
	  Toys.between(ribs, x0, x1) -> { n }        which ones lie between two places on the road, in the order she comes to them
]]

local Beat = require(script.Parent.Beat)

local Toys = { STEPS = 5, OVER = 6 }

export type Steps = { at: number }
export type Harp = { rib: number, beat: number, way: number, count: number }

function Toys.steps(): Steps
	return { at = 0 }
end

function Toys.step(run: Steps, n: number, tapped: boolean): number?
	if n < 1 or n > Toys.STEPS then
		return nil
	end
	run.at = n
	if not tapped then
		return nil
	end
	return n + 1
end

function Toys.harp(): Harp
	return { rib = 0, beat = -100, way = 0, count = 0 }
end

function Toys.pluck(run: Harp, rib: number, beat: number): { note: number, even: boolean, song: boolean }
	local way = rib - run.rib
	local even = run.count > 0
		and math.abs(way) == 1
		and (run.way == 0 or run.way == way)
		and math.abs(beat - run.beat - 1) <= Beat.ROOM
	if even then
		run.count += 1
		run.way = way
	else
		run.count, run.way = 1, 0
	end
	run.rib, run.beat = rib, beat
	local song = run.count == 5
	if song then
		run.count = 0
	end
	return { note = rib, even = even, song = song }
end

function Toys.between(ribs: { number }, x0: number, x1: number): { number }
	local list = {}
	for n, x in ribs do
		if x0 < x and x <= x1 or x1 <= x and x < x0 then
			table.insert(list, n)
		end
	end
	if x1 < x0 then
		table.sort(list, function(a, b)
			return ribs[a] > ribs[b]
		end)
	else
		table.sort(list, function(a, b)
			return ribs[a] < ribs[b]
		end)
	end
	return list
end

return Toys
