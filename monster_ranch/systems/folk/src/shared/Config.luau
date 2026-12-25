--[[ Config: the numbers of folk (design/wild/NUMBERS.md, WAYS 24). ]]
return {
	-- Muchlings on the road
	PACE = 7.5, -- studs a second, on short legs
	REST = 11, -- seconds at each stop
	STOPS = 170, -- studs between two stops
	NEAR = 13, -- studs from somebody to the skin of my body: we can talk
	SEES = 46, -- so far away he notices me
	AFTER = 40, -- seconds he stays where a ring was
	EARLY = 0.2, -- seconds earlier he shows his new body for each ring lost to him, at most
	EARLIEST = 0.8,

	-- The sack
	WRIGGLE = { every = 2.1, long = 0.95 }, -- seconds: it wriggles again and again, and that is the moment to pull
	GRACE = 0.18, -- seconds a pull may be on its way
	AWAY = 220, -- studs: whoever goes on without the sack finds it at home
	HOME = { x = 30, z = -34 }, -- there, in the frame of the ranch
	START = 1, -- a freed one can hold as much as a wild horse
	LEGEND = 9, -- every ninth sack

	-- Swaps and gifts between friends
	SWAP = {
		NEAR = 34, -- studs between the two
		ASK = 25, -- seconds to say yes
		LOOK = 5, -- seconds both look at what lies there, after every change
		APART = 6, -- seconds they may be too far from each other
		GIFTS = 3, -- presents a day
		BACK = 86400, -- so long both can swap back
		HISTORY = 20,
	},

	-- Cups on the squares
	CUP = {
		-- What is missing until it opens (content/Opening: day, winners, small_cups).
		LACKS = {
			day = "Look around for a week first. Watching is free!",
			winners = "Bring three friends who have each won a ring.",
			small_cups = "Play the small cup on three evenings first.",
		},
		RING = 24, -- studs from the middle to each of the eight lanterns
		NEAR = 40, -- studs from the middle of the lanterns
		AWAY = 110, -- whoever goes farther has gone home
		GATHER = 25, -- seconds they wait for others
		LEAST = 4, -- folk come until there are so many
		MOST = 8,
		REST = 7, -- seconds between two rounds
		LONGEST = 240, -- seconds a round may take
		AFTER = 20, -- seconds the sashes stay up
		STARS = 150, -- a ring, for both
		BEATS = 3, -- ... if it was one
		PAID = 9, -- rings a day
	},

	-- The fires of those who have gone home
	ASKS = {
		QUIET = 600, -- seconds after a no, or no answer, before the same one may be asked again
		WAVES = 3, -- so many no to the same one, and it is quiet until the next real day (PEOPLE.md 2)
	},

	CAMP = {
		KNOWN = 40, -- choices the ring must have seen before anybody could know her by them
		SHARDS = 16, -- records for each strength: so many can leave at once
		LONG = 24, -- teams in each
		TRIES = 40,
		BESIDE = 46, -- studs from the middle of the road
		ROAD = 34, -- ... and from any other road at least
		ROOM = 15,
		STEEP = 3, -- studs up or down within that
		INSIDE = 560, -- studs from the middle of the land
		NEAR = 15,
		SEAT = 6.2, -- studs from the flames to each of the three
		BODY = 4.6, -- how tall they are
		-- From fire to fire
		EACH = 3, -- each third team is a band stronger
		HOPS = 2, -- from so many bands on they swap out whoever is tired
		REACH = 70, -- studs: from here on the first at the fire sees that she lacks one light
		GOES = 60, -- studs: whoever is farther from the fire has got up
		FRESH = 600, -- seconds teams from the shelf are kept
	},

	PAY = {
		rival = { stars = 150 },
		champion = { stars = 250 },
		again = { stars = 150 }, -- a champion, once a real week after the first time
	},
}
