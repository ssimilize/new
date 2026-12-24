--!strict
return {
	LIGHTS = 8, -- a hill of one's own
	LANDS = 3, -- so many lands without a bath
	ROUND = 5, -- seconds from the head to the tail and back
	SLOWER = 1.6, -- more after each slip
	CERTAIN = 3, -- so many slips, then it stays on the head
	HEAD = 0.24, -- so near to the ear it is dry when she sinks
	KIND = 0.3, -- seconds the thumb may be early or late
	WET = -0.8, -- so low lies the ground where one can bathe; water is at 0
	LOOK = 420, -- studs around her in which the pin looks for water
	-- By the land where she last stood as a hill, the four in this order: the first one she lacks comes.
	FROM = {
		toon = { "batterfly", "silklet", "drizzlet", "lodebug" },
		jelly = { "drizzlet", "silklet", "batterfly", "lodebug" },
		clay = { "lodebug", "batterfly", "silklet", "drizzlet" },
		plush = { "silklet", "batterfly", "drizzlet", "lodebug" },
		foil = { "lodebug", "silklet", "batterfly", "drizzlet" },
		painted = { "silklet", "drizzlet", "lodebug", "batterfly" },
		film = { "batterfly", "lodebug", "drizzlet", "silklet" },
		fluff = { "drizzlet", "batterfly", "silklet", "lodebug" },
		moon = { "batterfly", "drizzlet", "lodebug", "silklet" },
	} :: { [string]: { string } },
}
