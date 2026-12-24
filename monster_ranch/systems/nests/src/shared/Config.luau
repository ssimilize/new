--!strict
--[[
	Nests, numbers. Seconds, studs, lights. What they mean: README.md.
]]

return {
	-- Laying: two friends at home who share so many memories; the pool a player needs (after the first Hill)
	SHARED = 3,
	LIGHTS = 4,
	-- A full nest lays none: one egg in each, the one on her back and the one that hops do not count. A gift always fits

	-- Warm, and in a land where it can be opened: it calls once, twice, impatiently, and then lets her go her way for a while
	CALLS = { first = 1.2, every = 4.5, rest = 22 },

	-- Where the nests stand, in studs from the middle of a ranch: a corner that the home keeps free
	PLACE = { x = -36, z = -36, room = 10 },
	NEAR = 26,

	-- Warmth: in one land, until it is ready there. Every land has a count of its own, so nothing is lost by crossing one
	WARM = { 2400, 2400, 3600, 4800 }, -- by the rarity of the family (content/Lines)
	-- by the size of the warmest body whose fur reaches it: kitten, horse, house, hill
	HEAT = { 1, 1, 1.25, 1.5 },
	REACH = { 4, 12, 40, 110 },
	STILL = { seconds = 90, studs = 10 }, -- whoever has not moved for so long only holds it: it sleeps

	HAT = "nest_eggcap", -- content/Toys: what the little one keeps on when its egg wore a cap

	-- What it wants to see: one wish at a time, the next one when it is stroked
	WISH = {
		most = 3, -- in its life
		less = 1 / 6, -- of the time, for each one granted
		first = 40, -- seconds on her back until the first one
		reach = 34, -- studs from a place
		hear = 420, -- from there on it knocks
		other = 30, -- studs from another egg
		gone = { egg = true, sky = true }, -- these need somebody else, who may leave
		alone = 120, -- seconds without anybody who could grant it, then it wishes for something else
		song = 10, -- three sizes within so many seconds
		-- the spots of the land that belong to a wish; what has none is not a place
		spots = {
			place = { "print", "seesaw", "champion" },
			wet = { "bath" },
			hole = { "hole" },
			head = { "hill" },
		},
		kinds = { "place", "wet", "hole", "head", "song", "ring", "egg", "sky" },
	},

	-- The great weathers: a whole minute under one of them with the egg on her back
	SKY = 60,

	-- A bed of stuff at home. One egg a night; the morning is that of content/Calendar, 05:00 UTC
	BED = { stuff = 40, night = 86400, morning = 18000 },
	COTS = { { -3.4, -3.4 }, { 3.4, -3.4 }, { -3.4, 3.4 }, { 3.4, 3.4 } }, -- the cradles, from PLACE

	-- The egg that hops after you (way `lostEgg`)
	LOST = {
		sits = 4, -- so many times it wants somebody on it
		first = 25, -- seconds until the first paw print shows
		every = 100, -- and between two
		again = 60, -- after one that nobody answered
		wait = 30, -- it shows the print for so long
		hold = 6, -- sit so long
		beside = 16, -- studs: so near stands a friend who sits in for her, and 12 more a size
		lines = { "budling", "pengling", "boolet", "twinklet" },
		friends = 7, -- so many friends open the way; without them so many seconds of play
		played = 14400,
		shy = 1200, -- seconds until the next one, when nobody has touched it
		seldom = 20, -- one look in so many (every 5 s): it does not wait at the door for its hour
	},
	-- The first go of each kind of thing on a real day (system dew) warms like so many seconds on her back; without an egg some wait
	DEW = { seconds = 240, most = 5 },
	TICK = 1,
	TELL = 5, -- seconds between two reports of the warmth
}
