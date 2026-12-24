--!strict
--[[
	Toe: somebody's toe in the sock inside the hippo, every day another one of the five (lands/jelly.md, section 2). A kitten hops on a
	gumdrop under it: a tap in time throws her up to it, no tap is a small hop. It peeks out only on some beats, each toe on its own:
	look, then tap one beat before. Five tickles and the whole foot laughs.

	  Toe.today(day) -> 1..5              Toe.NAMES
	  Toe.out(n, beat) -> 0..1            how far it is out; more than half: it can be tickled
	  Toe.HOP, Toe.HIGH, Toe.REACH        studs over the gumdrop: no tap, a tap, from where on she touches it
	  Toe.new() -> run
	  Toe.tickle(run, n, beat) -> count | nil        nil: it is in, or she had it on this beat already; TICKLES = it laughs, and starts anew
	  Toe.seen(mask, n) -> mask, new      which toes somebody has made laugh (a bit each); Toe.whole(mask) -> boolean
]]

export type Run = { count: number, last: number }

local ROUND = 8

local Toe = {
	COUNT = 5,
	TICKLES = 5,
	FORGETS = 16, -- beats
	HOP = 5, -- one beat of flight
	HIGH = 13, -- two beats, the highest point in the middle
	REACH = 12,
	STARS = 10, -- the first laugh of the day
	FOOT = 50, -- all five
	-- The beats of eight on which it is out: the big one is easy, the little one is shy.
	OUT = { { 1, 2, 3, 5, 6, 7 }, { 1, 3, 5, 7 }, { 0, 2, 5 }, { 1, 4, 6 }, { 3, 6 } },
}

function Toe.today(day: number): number
	return day % Toe.COUNT + 1
end

local function near(n: number, beat: number): (number, number)
	local best, which = math.huge, 0
	for _, at in Toe.OUT[n] do
		local off = (beat - at + ROUND / 2) % ROUND - ROUND / 2
		if math.abs(off) < math.abs(best) then
			best, which = off, math.floor(beat - off + 0.5)
		end
	end
	return math.abs(best), which
end

function Toe.out(n: number, beat: number): number
	local far = near(n, beat)
	return math.clamp((0.65 - far) / 0.3, 0, 1)
end

function Toe.new(): Run
	return { count = 0, last = -math.huge }
end

function Toe.tickle(run: Run, n: number, beat: number): number?
	local _, peek = near(n, beat)
	if Toe.out(n, beat) < 0.5 or peek == run.last then
		return nil
	end
	run.count = if beat - run.last > Toe.FORGETS then 1 else run.count + 1
	run.last = peek
	local count = run.count
	if count >= Toe.TICKLES then
		run.count = 0
	end
	return count
end

function Toe.seen(mask: number, n: number): (number, boolean)
	local bit = bit32.lshift(1, n - 1)
	return bit32.bor(mask, bit), bit32.band(mask, bit) == 0
end

function Toe.whole(mask: number): boolean
	return mask == bit32.lshift(1, Toe.COUNT) - 1
end

return Toe
