--!strict
--[[
	Bounce: the law of the lagoon. Jelly throws everybody back who falls on it; whoever taps when she touches it flies higher than
	she fell. Every flight ends on a beat, so the music tells when to tap, and nobody has to count.

	  Bounce.skin(recipe) -> { hit, miss } | nil           what a thing gives back; nil = it is hard
	  Bounce.next(fell, tapped, skin, size, sweet?) -> high | nil      how high she goes now, studs over where she touched it; nil: she
	                                       stands. sweet = it rains sugar here: half as high again, and a miss costs nothing
	  Bounce.flight(beat, high, from, to?) -> Flight       from, to = { x, y, z }; without `to` straight up and down again
	  Bounce.at(flight, beat) -> x, y, z                   where she is then (x, z only mean something with a `to`)
	  Bounce.done(flight, beat) -> boolean
	  Bounce.judge(flight, tap) -> boolean                 a press at this beat belongs to the landing of this flight
]]

local Beat = require(script.Parent.Beat)

export type Skin = { hit: number, miss: number }
export type Place = { x: number, y: number, z: number }
export type Flight = {
	from: number, -- beats
	till: number, -- a whole one
	a: Place,
	b: Place,
	bow: number, -- studs of the curve over the straight line, in its middle
	high: number,
	aimed: boolean,
}

local GRAVITY = 130
local FASTEST = 165 -- studs a second upwards: mount lets nobody fly up faster
local OWN = { 5.7, 13.7, 22.9, 70 } -- how high each size jumps by herself

local SWEET = 1.5
local JELLY: Skin = { hit = 1.25, miss = 0.9 }
local WATER: Skin = { hit = 1.25, miss = 0.5 }
-- Glass, sugar and wood.
local HARD = {
	"plate",
	"piano",
	"keys",
	"spoon",
	"tub",
	"ring",
	"star",
	"egg",
	"plain_isle",
	"sock",
	"hall", -- the carpet under the bell: up there only the pearls help
	"decor_",
	"toy_",
}

local Bounce = { MOST = 130, WATER = WATER, JELLY = JELLY, OWN = OWN }

local known: { [string]: Skin | false } = {}
function Bounce.skin(recipe: string): Skin?
	local skin = known[recipe]
	if skin == nil then
		skin = false
		if string.find(recipe, "@jelly", 1, true) then
			skin = JELLY
		elseif string.sub(recipe, 1, 6) == "jelly/" then
			skin = JELLY
			for _, word in HARD do
				if string.sub(recipe, 7, 6 + #word) == word then
					skin = false
				end
			end
		end
		known[recipe] = skin
	end
	return skin or nil
end

function Bounce.next(fell: number, tapped: boolean, skin: Skin, size: number, sweet: boolean?): number?
	local own, more = OWN[size + 1], if sweet then SWEET else 1
	if tapped then
		return math.min(math.max(fell, own) * skin.hit * more, Bounce.MOST)
	end
	local high = math.min(fell * math.min(skin.miss * more, 1), Bounce.MOST)
	return if high < own * 0.35 then nil else high
end

function Bounce.flight(beat: number, high: number, from: Place, to: Place?): Flight
	local b = to or from
	local rise = b.y - from.y
	high = math.max(high, rise + 2, 1)
	-- The curve is a straight line with a bow on it; this one has its highest point `high` over the start.
	local bow = (2 * high - rise + 2 * math.sqrt(high * high - high * rise)) / 4
	local seconds = math.sqrt(2 * high / GRAVITY) + math.sqrt(2 * (high - rise) / GRAVITY)
	local till = math.floor(beat + math.max(seconds * Beat.PER_SECOND, 0.8) + 0.5)
	while till - beat < 0.75 or (rise + 4 * bow) * Beat.PER_SECOND / (till - beat) > FASTEST do
		till += 1
	end
	return { from = beat, till = till, a = from, b = b, bow = bow, high = high, aimed = to ~= nil }
end

function Bounce.at(flight: Flight, beat: number): (number, number, number)
	local a, b = flight.a, flight.b
	local t = math.max(0, (beat - flight.from) / (flight.till - flight.from))
	return a.x + (b.x - a.x) * math.min(t, 1),
		a.y + (b.y - a.y) * t + 4 * flight.bow * t * (1 - t),
		a.z + (b.z - a.z) * math.min(t, 1)
end

function Bounce.done(flight: Flight, beat: number): boolean
	return beat >= flight.till
end

function Bounce.judge(flight: Flight, tap: number): boolean
	return Beat.good(tap - flight.till)
end

return Bounce
