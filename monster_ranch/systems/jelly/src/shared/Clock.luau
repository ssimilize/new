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
	  Clock.yawn(hour, n) -> 0..1           at dusk the four heads yawn one after another, clockwise: how wide the n-th is just now
	  Clock.breath(unix) -> 0..1            the Long Breath: how much of the lagoon she holds in her lungs
	                                        when it begins says content/Wonders, for all lands
]]

local Lands = require(game:GetService("ReplicatedStorage").Content.Lands)
local Wonders = require(game:GetService("ReplicatedStorage").Content.Wonders)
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
	LONG = Wonders.ById.jelly.long, -- seconds of the breath
	IN = 25,
	OUT = 50,
	DUSK = 19, -- the hour of the first yawn
	YAWN = 4, -- seconds
	NEXT = 5, -- seconds from one to the next: it is catching
}

function Clock.yawn(hour: number, n: number): number
	local t = (hour - Clock.DUSK) * Lands.DAY / 24 - (n - 1) * Clock.NEXT
	if t <= 0 or t >= Clock.YAWN then
		return 0
	end
	-- slowly up, a while wide open, quickly shut
	local u = t / Clock.YAWN
	return math.clamp(math.min(u / 0.45, (1 - u) / 0.25), 0, 1) ^ 2
end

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

function Clock.breath(unix: number): number
	local at = Wonders.at("jelly", unix)
	if not at or unix < at then
		return 0
	end
	local t = unix - at
	local share = math.clamp(math.min(t / Clock.IN, (Clock.LONG - t) / Clock.OUT), 0, 1)
	return share * share * (3 - 2 * share)
end

return Clock
