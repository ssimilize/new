--!strict
--[[
	Beat: what "in time" means in the lagoon. Beats are those of Stage.LandBeat(): two a second, the same number for everybody.

	  Beat.off(beat) -> -0.5 .. 0.5            how far from the nearest beat, late is above 0
	  Beat.good(off) -> boolean                near enough for a child's thumb
	  Beat.fresh(before, beat) -> boolean      a press counts only after a pause: whoever hammers is not in time by chance
	  Beat.passed(was, now, every, at?) -> boolean      whether a beat n * every + at lies in was < beat <= now
]]

local Beat = {
	PER_SECOND = 2,
	GOOD = 0.3, -- beats to either side: 150 ms
	ROOM = 0.35, -- the same for the server, who hears it later
	PAUSE = 0.6,
}

function Beat.off(beat: number): number
	return (beat + 0.5) % 1 - 0.5
end

function Beat.good(off: number): boolean
	return math.abs(off) <= Beat.GOOD
end

function Beat.fresh(before: number?, beat: number): boolean
	return before == nil or beat - before >= Beat.PAUSE or beat < before
end

function Beat.passed(was: number, now: number, every: number, at: number?): boolean
	local shift = at or 0
	return (now - shift) // every > (was - shift) // every
end

return Beat
