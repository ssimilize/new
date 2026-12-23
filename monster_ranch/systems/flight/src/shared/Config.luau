--!strict
--[[
	Flight, the numbers. Studs are measured in the window around the way: x across (-14 to 14, right is away
	from the tower), y up (-8 to 8). Seconds are course time: 0 is the launch, or the turn at the top.
]]

return {
	-- The body in the window
	SPEED = 60, -- studs a second it can move
	ACROSS = 14,
	UP = 8,
	BODY = 1.2, -- its radius against hazards

	-- How near an item must be at its own moment
	STAR_REACH = 3,
	FEVER_REACH = 6, -- stars in Fever
	RING_REACH = 4, -- glow rings too

	-- The grid: 120 beats a minute from the launch on
	STEP = 0.25, -- an eighth: rings and hazards hang on it, stars also half way between
	FIRST = 1, -- nothing hangs before this second

	-- Chain and Fever
	FEVER_AT = 10, -- rings in a row
	FEVER_SECONDS = 5,
	FEVER_STARS = 2, -- times
	FULL_CHAIN = 5, -- where the chain starts after a Full Beat

	-- The top
	ROCKET = 2, -- seconds in which the caught rings fire
	NEST = 4, -- seconds to choose one

	-- The dive
	GLOW = 8, -- glow rings
	OPEN = 2, -- seconds before the ground: the scarf opens, nothing hangs any more
	CELL = 5, -- studs, radius of a weather cell
	CELL_SECONDS = 3, -- how long it flies along
	CELL_STAY = 1.5, -- what the client asks for; the judge is content with CELL_JUDGE
	CELL_JUDGE = 1.2,
	BULLSEYE = 0.12, -- seconds beside the closing ring
	BULLSEYE_STARS = 1.1, -- times
	SNEEZE = { z = 7.5, metres = 100 }, -- where the cloud beast lies, and how far it blows

	-- What gets in the way: size = radius, shove = how far a touch may throw the body
	HAZARDS = {
		cloud = { size = 3, shove = 6 },
		wall = { size = 3, shove = 28 },
		lump = { size = 2.6, shove = 0, grip = "clay" },
		yarn = { size = 2.4, shove = 0, grip = "thread" },
		balloon = { size = 2.6, shove = 4 },
		blot = { size = 2.4, shove = 0 },
		skip = { size = 2.6, shove = 0 },
		puff = { size = 2.2, shove = 0 },
		meteor = { size = 2.2, shove = 6 },
		pillar = { size = 2.6, shove = 6 },
	} :: { [string]: { size: number, shove: number, grip: string? } },
	-- What sticks to the flyer after a hit: seconds. It only makes the hand slower, so the judge knows nothing of it.
	GRIP = { clay = 2, thread = 1 },
	WOBBLE = 0.6, -- seconds after a touch in which the shove may still move the body

	-- Sky rules
	ENDLESS_SECONDS = 60, -- No Ceiling: how long the course goes on ...
	ENDLESS_MISSES = 3, -- ... unless this many rings were missed
	TIDE = { studs = 8, seconds = 6 },
	PLANET = 28, -- studs around the tiny planet
	PLANET_TURN = 1.75, -- studs its line moves on with every eighth

	-- The wire
	SAMPLE = 0.2, -- seconds between two reported places
	REPORT = 0.4, -- seconds between two reports
	SLACK = 1.5, -- studs a reported place may be off
	STALE = 0.5, -- seconds: a catch needs a reported place at most this old
	EARLY = 1, -- seconds the course time may run ahead of the server's clock
	GRACE = 0.2, -- seconds a trick may come before its button is full
	SILENCE = 30, -- seconds without a word: the server ends the flight
	LONGEST = 180, -- seconds a flight may last in all
}
