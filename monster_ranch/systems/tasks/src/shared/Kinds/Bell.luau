--!strict
--[[
	The bell that hangs too high: nobody small reaches its rope, and all around it people have overslept. In front of it lies a pillow, as fat
	as a bed. Whoever grows on it lets a puff of wind out, and the bell swings; whoever is small there lets it fill again. It is a
	swing: a puff while it goes away from me makes it higher, a puff while it comes back stops it.

		Bell.make(seed) -> { beat, sleepers = { line }, start }     beat = seconds of a whole swing: a small bell is quicker than a large one
		Bell.at(swing, time) -> angle, speed      swing = { high, turn, since, beat }; angle in radians, above 0 = away from the pillow;
		                                          speed is as large as the angle would be at the end of this swing
		Bell.push(swing, time, kick) -> swing     the same bell after a puff
		Bell.high(swing, time) -> how far it swings now
		Bell.turns(swing, from, to) -> n          how often it has been at an end of its swing in this time
		Bell.kick(size, air) -> kick              Bell.fill(air, size, seconds) -> air 0..1
	now = { seed, swing, woke = n, rang = when, over = n, who }
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Bell = {}

Bell.PILLOW = 21 -- studs in front of the bell lies the middle of the pillow
Bell.WIDE = 9 -- half of it
Bell.RING = 0.72 -- so far it has to swing to sound
Bell.OVER = 1.3 -- and from here on it goes right over the beam
Bell.WAKES = 4 -- people who sleep
Bell.DOZE = 9 -- seconds without a sound after which one of them drops off again
Bell.FILLS = 0.9 -- seconds until the pillow is full again
local FADES = 0.07 -- how a swing dies down
local KICK = { 0.24, 0.36, 0.62 }
local LINES = { "mochibun", "drizzlet", "pengling", "tinselkit", "mossbun", "aurowl" }

export type Swing = { high: number, turn: number, since: number, beat: number }

function Bell.make(seed: number): any
	local rng = Rng.new(seed)
	local lines = rng:Shuffle(table.clone(LINES))
	local sleepers = {}
	for n = 1, Bell.WAKES do
		sleepers[n] = lines[n]
	end
	return {
		beat = 2.6 + math.floor(rng:Next() * 5) * 0.4,
		sleepers = sleepers,
		start = 0.1 + rng:Next() * 0.12,
	}
end

function Bell.high(swing: Swing, time: number): number
	return swing.high * math.exp(-FADES * math.max(0, time - swing.since))
end

function Bell.at(swing: Swing, time: number): (number, number)
	local high = Bell.high(swing, time)
	local turn = swing.turn + (time - swing.since) * 2 * math.pi / swing.beat
	return high * math.sin(turn), high * math.cos(turn)
end

function Bell.push(swing: Swing, time: number, kick: number): Swing
	local angle, speed = Bell.at(swing, time)
	speed += kick
	return {
		high = math.sqrt(angle * angle + speed * speed),
		turn = math.atan2(angle, speed),
		since = time,
		beat = swing.beat,
	}
end

function Bell.turns(swing: Swing, from: number, to: number): number
	local function count(time: number): number
		return math.floor((swing.turn + (time - swing.since) * 2 * math.pi / swing.beat) / math.pi + 0.5)
	end
	return count(to) - count(from)
end

function Bell.kick(size: number, air: number): number
	return if size == 0 then 0 else KICK[size] * air
end

function Bell.fill(air: number, size: number, seconds: number): number
	return if size > 0 then 0 else math.min(1, air + seconds / Bell.FILLS)
end

return Bell
