--!strict
--[[
	Kites: where, when and how much. Lengths are studs, times seconds. What a size does in the wind stands in SIZES: that is the whole game.
]]
export type Hill = {
	land: string,
	x: number, -- in the world: the middle of the row of eight
	z: number,
	way: { number }, -- where the wind blows to; the kites are there
	hour: number, -- of the land: then the breeze of the day begins
}
export type Size = {
	high: number, -- of the hand over the ground beneath her: here it stands in the wind
	out: number, -- so far before the hand
	pace: number, -- how quickly it goes there (a spring, radians a second) ..
	calm: number, -- .. and how little it goes past it: 1 = not at all
	side: number, -- the same for left and right
	swings: number, -- studs it sails to and fro by itself
	beat: number, -- how often, radians a second
	shakes: number, -- studs it is shaken
	wide: number, -- what is so near to its side hangs on
	tall: number, -- .. and so near above or below
	holds: number, -- the strongest gust its rope bears: 0 none, 1 a small one, 2 all
	drags: number, -- it pulls her across the grass, studs from her place
	studs: number, -- how tall one sees it: the wind blows a small one up like a balloon
}

local HILLS: { [string]: Hill } = {
	-- a round hill of its own; to the south the brook and the dog
	toon = { land = "toon", x = -200, z = -430, way = { 0, 1 }, hour = 14 },
	-- on the belly, over the knees; far below lies the meadow she came from
	plush = { land = "plush", x = -1370, z = 0, way = { 1, 0 }, hour = 8 },
}

local SIZES: { Size } = {
	-- a kitten: up like a cork, past where it wanted to go, and there it flutters
	{
		high = 31,
		out = 25,
		pace = 4.8,
		calm = 0.36,
		side = 3.6,
		swings = 2.2,
		beat = 2.3,
		shakes = 1.5,
		wide = 4.4,
		tall = 4.2,
		holds = 0,
		drags = 0,
		studs = 4.8,
	},
	-- a horse: lies in the wind like a gull
	{
		high = 20.5,
		out = 34,
		pace = 2.7,
		calm = 0.8,
		side = 1.7,
		swings = 5,
		beat = 0.85,
		shakes = 0.25,
		wide = 6.2,
		tall = 4.6,
		holds = 1,
		drags = 1.5,
		studs = 9,
	},
	-- a house: sinks, and she goes with it
	{
		high = 9.5,
		out = 33,
		pace = 2.5,
		calm = 0.72,
		side = 1.2,
		swings = 3.2,
		beat = 0.5,
		shakes = 0,
		wide = 10,
		tall = 6.4,
		holds = 2,
		drags = 9,
		studs = 19,
	},
	-- a hill: does not fly. It sits down, and the one who flies is she
	{
		high = 0,
		out = 78,
		pace = 3.4,
		calm = 1,
		side = 1,
		swings = 0,
		beat = 1,
		shakes = 0,
		wide = 0,
		tall = 0,
		holds = 2,
		drags = 0,
		studs = 72,
	},
}

return {
	HILLS = HILLS,
	SIZES = SIZES,
	LIGHTS = 8, -- in everybody's hand while she holds a rope: all four sizes
	LESS = 3, -- when somebody else here is a mountain: there is room for one
	SITS = 6, -- seconds a mountain sits; then it has slept enough and is a house

	-- ─── The wind ────────────────────────────────────────────────────────────────
	LONG = 240, -- a breeze: four minutes of play, once a day of the land
	STORM = 240, -- and as long as this at most when a storm goes over the hill
	FEAST = { long = 13, high = 46, out = 10 }, -- the last seconds: the ropes run out, everybody goes up to the clouds, and softly down again
	REST = 120, -- between two winds on one hill
	GUSTS = { first = 13, least = 7.5, most = 11.5, long = 1.7 },
	TELLS = 1, -- so long before a gust trees and grass bend
	GRACE = 0.5, -- so long a rope bears what is too much ..
	TAILED = 0.035, -- .. and so much longer for each thing on the tail
	LAG = 0.25, -- the server waits so much longer than the picture says: the way from thumb to server
	SNAPS = { sails = 1.5, hay = 1.4, back = 1.2 }, -- away in a bow, headlong into the heap, and back on its own legs
	HAY = { { -40, 58 }, { 0, 66 }, { 40, 58 } }, -- heaps: to the side, ahead
	FAR = 10, -- so far she walks to either side of her place

	-- ─── What flies past ─────────────────────────────────────────────────────────
	LANES = { 9.5, 20.5, 31 }, -- heights: where a house, a horse, a kitten is
	EVERY = { 1.75, 2.6 }, -- seconds from one to the next; never longer, so nobody waits
	SPEED = 8.5,
	SEEN = 32, -- to both sides of her
	FIRST = 2.5, -- the first one after she has the rope
	THINGS = { -- by height: washing low, socks and hats in the middle, letters and paper high
		{ "shirt", "pants", "sock_red", "towel", "sock_blue" },
		{ "hat_top", "sock_red", "hat_straw", "sock_blue", "hat_bobble", "shirt" },
		{ "letter", "hat_paper", "letter", "hat_party", "letter_pink" },
	} :: { { string } },
	SHEEP = { first = 24, every = 36, spread = 8 }, -- now and then one of those comes, in the middle lane
	WEIGHS = 3.5, -- studs it hangs lower with a sheep
	GENTLE = 18, -- faster down than this and the sheep bounces off
	LAID = 13.5, -- so low its feet touch the ground
	SHOWN = 14, -- of a tail that is longer one sees the last ones
	CALMS = 0.09, -- each thing takes this share of the shaking away

	-- ─── People ──────────────────────────────────────────────────────────────────
	PLACES = 8,
	APART = 15, -- studs from one to the next
	STEP = 4.5, -- whoever stands so near to a peg takes the rope
	STANDS = 0.4, -- after so many seconds
	AGAIN = 12, -- so far from it she has to go before that happens again
	FOLK = 2, -- children of the village who fly theirs when fewer than three are here
	NOSES = 90, -- the light two kites give each other when they touch stays so long, and the same two get it so often
	CLOSE = 0.52, -- they touch when they are nearer than this share of their two heights ..
	CLOSEST = 11, -- .. but never from further apart than this

	STARS = 130, -- for a minute in which something was caught (NUMBERS.md 22 H, MORE.md rule 11)
	FULL = 4, -- so many minutes a day of the land on each hill: one whole breeze ..
	AFTER = 0.1, -- .. every further one is worth this share
	SUNRISE = 6, -- until then the line hangs there
	HANGS = 24, -- things on one line; who comes later hangs hers over the oldest
}
