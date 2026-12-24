--!strict
--[[
	Clock: what the lagoon does by itself. All of it follows from the beat of the land (Stage.LandBeat) or from the time, so nothing
	is ever sent and everybody sees the same.

	  Clock.pulse(beat) -> 0..1             Medusa's heart: 1 when it beats (every 8 beats), then she sinks back
	  Clock.gum(beat) -> 0..1               how large the bubble before her mouth is (every 16 beats a new one)
	  Clock.open(beat) -> boolean           two beats between two bubbles one can fall in at her mouth
	  Clock.cow(beat) -> "waits" | "wiggles" | "dives" | "swims", 0..1       every two minutes she jumps off the highest slice
	  Clock.wave(beat) -> studs | nil       how far her wave has run
	  Clock.washed(was, now, far) -> 0..1   the wave went by here between these two beats: how strong; 0 = no
	  Clock.breath(unix) -> 0..1            the Long Breath: how much of the lagoon she holds in her lungs
	  Clock.breaths(week) -> { unix }       when it begins this week: three times on one day, eight hours apart
]]

local Beat = require(script.Parent.Beat)

local Clock = {
	PULSE = 8,
	GUM = 16,
	OPEN = 2,
	COW = 240,
	WIGGLE = 8, -- beats she looks down first
	DIVE = 4,
	SWIM = 24, -- and is carried up again
	RUN = 32, -- studs a beat of her wave
	SHORE = 300,
	LONG = 480, -- seconds of the breath
	IN = 25,
	OUT = 50,
}

function Clock.pulse(beat: number): number
	local p = beat % Clock.PULSE
	return if p < 0.35 then p / 0.35 else math.exp(-(p - 0.35) * 0.9)
end

function Clock.gum(beat: number): number
	local p = beat % Clock.GUM - Clock.OPEN
	if p <= 0 then
		return 0
	end
	local t = p / (Clock.GUM - Clock.OPEN)
	return t * (2 - t)
end

function Clock.open(beat: number): boolean
	return beat % Clock.GUM < Clock.OPEN
end

function Clock.cow(beat: number): (string, number)
	local p = beat % Clock.COW
	local dive = Clock.WIGGLE + Clock.DIVE
	if p < Clock.WIGGLE then
		return "wiggles", p / Clock.WIGGLE
	elseif p < dive then
		return "dives", (p - Clock.WIGGLE) / Clock.DIVE
	elseif p < dive + Clock.SWIM then
		return "swims", (p - dive) / Clock.SWIM
	end
	return "waits", (p - dive - Clock.SWIM) / (Clock.COW - dive - Clock.SWIM)
end

function Clock.wave(beat: number): number?
	local far = (beat % Clock.COW - Clock.WIGGLE - Clock.DIVE) * Clock.RUN
	return if far >= 0 and far <= Clock.SHORE * 2 then far else nil
end

function Clock.washed(was: number, now: number, far: number): number
	if
		far > Clock.SHORE * 2
		or not Beat.passed(was, now, Clock.COW, Clock.WIGGLE + Clock.DIVE + far / Clock.RUN)
	then
		return 0
	end
	return 1 - 0.6 * far / (Clock.SHORE * 2)
end

local DAY, WEEK = 86400, 604800
local BEGIN = 18000 + 172800 -- a week begins on Saturday at 05:00 UTC (content/Calendar)

function Clock.breaths(week: number): { number }
	local day = (week * 5 + 3) % 7 -- another day every week
	local first = BEGIN + week * WEEK + day * DAY + 3600 * (1 + week % 6)
	return { first, first + DAY / 3, first + 2 * DAY / 3 }
end

function Clock.breath(unix: number): number
	for _, at in Clock.breaths((unix - BEGIN) // WEEK) do
		local t = unix - at
		if t >= 0 and t < Clock.LONG then
			local share = math.min(t / Clock.IN, (Clock.LONG - t) / Clock.OUT, 1)
			return share * share * (3 - 2 * share)
		end
	end
	return 0
end

return Clock
