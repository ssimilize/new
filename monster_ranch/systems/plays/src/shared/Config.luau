--!strict
--[[
	Plays: where the lawns lie, how wide they are, when it begins, and what it pays. What only one game knows stands in Games/<Game>.
]]
return {
	-- studs from the middle of the land (design/wild/lands/TAKEN.md); turn = where the picture at the end is taken from
	-- Before one is moved: tests/lawns starts every system, for Hills, the dog and the rails are not in the ground.
	LAWNS = {
		toon = { x = 80, z = 415, turn = -2.2 }, -- the sleeping head of the dog looks on
		plush = { x = 190, z = -380, turn = -0.46 },
		jelly = { x = 385, z = 205, turn = -2.2 },
	} :: { [string]: { x: number, z: number, turn: number } },
	-- studs from the middle of a lawn
	PLAY = 53, -- nobody runs further
	RIM = 58, -- the ridge of the soft rim
	RIDGE = 1.5, -- so much higher than the grass
	EDGE = 63, -- there the lawn ends
	SLOPE = 9, -- so far it runs down to the ground
	CUSHIONS = 8,
	CUSHION = 71, -- where their middles lie
	SOFT = 3.4, -- how high they are
	LIFT = 0.5, -- the grass over the highest spot of the ground

	-- The order in which they are played. A fifth game: a row here and one module in shared/Games, server/Games and client/Games.
	GAMES = { "hot" },

	EVERY = 684, -- seconds from call to call on one lawn (no whole number of times into a real day); shifted, so that somewhere it calls every 228
	CALL = 60, -- so long it hops and calls
	SOON = 11, -- so long when somebody has stepped onto it by herself
	RUN = 4, -- the light runs once round the rim
	REST = 7, -- between two rounds
	FEAST = 9, -- the picture at the end
	AGAIN = 14, -- and then once more, for whoever stays
	IN = 0.8, -- seconds on the grass, and she is in
	OUT = 1.2, -- seconds beside it, and she is out
	OFF = 6, -- studs beyond the edge
	MOST = 12,

	STARS = 130, -- a minute of play
	PAYS = 390, -- at most, once a day of the land for each lawn;
	AFTER = 0.1, -- after that this share of it

	STEPS = 30, -- studs on her own feet, or she has not played this round
	WALKS = 7, -- studs a second: slower is only what carries her
	BACK = 4, -- seconds after a flight until she has to be back

	SEE = 500, -- studs: so near everything is built
	GONE = 700,
	KEEP = 60, -- seconds after that it is taken down
	SIGN = 1500, -- so far one sees what is played next
	NEWS = 320, -- whoever is so near hears where the folk run
	GO = 0.2, -- seconds between two of these news

	RIBBONS = 3, -- hours: never longer than until the next sunrise
}
