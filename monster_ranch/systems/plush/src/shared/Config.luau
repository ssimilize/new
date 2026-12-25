--[[
	Plush, numbers and places (design/wild/lands/plush.md). Places are studs from the middle of the land, as on its page; `Config.at` makes
	world studs of them. A cord is a row, no code:

	  x, z      where it hangs             up        its height above the ground; nil = in reach of everybody
	  steps     { { force, out }, .. }     so much force brings it so far, 0 to 1; what is weaker only makes it twitch
	  most      stronger than this and it slips out of the mouth          give     studs it comes
	  dir       { x, z } it only runs this way (a zip); nil = to wherever one walks
	  back      seconds to creep home when nobody holds it; false = it stays; nil = it snaps back
	  springs   whoever turns small while it is taut is shot off by it
	  deep      it hangs in the lining under the quilt: `up` is measured from the floor down there
	  does      what happens at `out` = 1 (server, Does)
]]

local Config = {}

Config.LAND = { x = -1300, z = 0 }

-- What a body pulls, by its size: its lights, and a kitten a little. So four pulls of 1, 3, 8 and 12 are a horse, a house, a hill, and all of it.
Config.FORCE = { 0.2, 1, 3, 8 }
Config.REACH = { 6, 10, 20, 44 } -- so near one takes a cord
Config.WIDE = { 0.5, 2, 7, 23 } -- from her middle to her mouth, by her size
Config.REST = 5 -- studs from the hook to the mouth when it hangs loose
Config.FULL = 0.96 -- so far out it does what it does
Config.TAUT = 5 -- so far behind the end of the cord she has to stand to pull with all she has
Config.SLACK = 3 -- the leash lets her this much further, not more
Config.TWITCH = 0.08 -- it comes so far for somebody too weak
Config.SPEED = 0.9 -- of its whole way a second, at most
-- What a taut cord throws whoever turns small on it with: by * (need * give) ^ grows. labs/plush/fling prints how high and how far.
Config.FLING = { by = 26, grows = 0.32, most = 170, up = 0.75, along = 0.65 }
Config.HEAVY = { 1, 1.5, 2.4, 4 } -- the smaller, the further she flies

local BELL = { { 1, 1 } }

Config.Cords = {
	-- The mouse believes that he is pulling.
	{
		id = "zip",
		x = -100,
		z = -9,
		-- A house alone opens it as far as a kitten needs, and has time to become one.
		steps = { { 3, 0.5 }, { 8, 1 } },
		give = 150,
		dir = { -1, 0 },
		back = 90,
		does = "zip",
	},
	-- Under the four clouds: all three rings turn and carry whoever hangs on.
	{ id = "mobile", x = 200, z = -205, steps = { { 1, 1 } }, give = 18, springs = true, does = "mobile" },
	-- On the third ring, and only a kitten hangs up there by a thread.
	{
		id = "night",
		x = 200,
		z = -205,
		up = 190,
		steps = { { 0.2, 1 } },
		most = 0.9,
		give = 4,
		does = "night",
	},
	{ id = "sock", x = 430, z = 62, steps = { { 10, 1 } }, give = 46, back = 90, does = "sock" },
	{ id = "washer", x = 216, z = 370, steps = { { 1, 1 } }, give = 10, does = "wash" },
	{ id = "star", x = -522, z = -526, steps = { { 0.2, 1 } }, give = 6, back = 120, does = "light" },
	-- Washing lines and bell ropes: for nothing but the sound, and for flying.
	{ id = "line_spools", x = -480, z = 286, steps = BELL, give = 22, springs = true, does = "ring" },
	{ id = "line_washer", x = 288, z = 408, steps = { { 3, 1 } }, give = 30, springs = true, does = "ring" },
	{ id = "line_north", x = -45, z = -555, steps = BELL, give = 22, springs = true, does = "ring" },
	{ id = "bell_hem", x = -320, z = -330, steps = { { 3, 1 } }, give = 26, springs = true, does = "ring" },
	{ id = "lace", x = 372, z = 40, steps = { { 8, 1 } }, give = 44, springs = true, does = "tickle" },
	-- The three of the footprint: a thread, a lace, a rope. They only sound; who shuts the pool is the story's (its PRINTS).
	{ id = "print_1", x = -466, z = 176, steps = { { 0.2, 1 } }, most = 0.9, give = 5, does = "ring" },
	{ id = "print_2", x = -500, z = 212, steps = { { 1, 1 } }, most = 2.9, give = 9, does = "ring" },
	{ id = "print_3", x = -500, z = 138, steps = { { 3, 1 } }, most = 7.9, give = 16, does = "ring" },
	-- One of her whiskers, down over the collar: she cannot bear it, and it is her turn.
	{ id = "whisker", x = -432, z = -30, steps = { { 1, 1 } }, give = 14, does = "seek" },
	-- Ducks wait with their string on the ground.
	{ id = "duck_1", x = 505, z = 42, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_2", x = 180, z = -232, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_3", x = -362, z = 24, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_4", x = -60, z = 230, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_5", x = 118, z = 230, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_6", x = 116, z = 42, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
} :: { any }

-- The lining under her belly (shared/Lining).
Config.LINING = {
	y = -330, -- the burrows of the mouse holes lie at -240
	east = -112, -- under the zip
	west = -412, -- under her chin
	half = 42,
	high = 40,
	open = 0.3, -- so far the zip has to be open
	slit = 9,
	knot = -296,
	gap = 11,
	pockets = 8,
	drifts = {
		{ x = -140, z = 24, r = 15, high = 5 },
		{ x = -168, z = -22, r = 18, high = 7 },
		{ x = -206, z = 26, r = 13, high = 4 },
		{ x = -238, z = -25, r = 16, high = 6 },
		{ x = -262, z = 25, r = 14, high = 6 },
		{ x = -326, z = 24, r = 17, high = 7 },
		{ x = -352, z = -24, r = 14, high = 5 },
		{ x = -388, z = 26, r = 13, high = 5 },
	},
	lost = {
		{ recipe = "plush/decor_sock", scale = 0.5 },
		{ recipe = "plush/yarn", scale = 0.16 },
		{ recipe = "plush/spool", scale = 0.1 },
		{ recipe = "plush/decor_key", scale = 1.6 },
		{ recipe = "plush/toy_ball", scale = 1.4 },
		{ recipe = "plush/decor_clock", scale = 0.5 },
		{ recipe = "plush/big_needle", scale = 0.05 },
		{ recipe = "plush/hat_nightcap", scale = 1.6 },
		{ recipe = "plush/decor_hand", scale = 2 },
	},
	stars = { pocket = 10, through = 90 }, -- once a game day
	chin = { x = -392, z = -12 }, -- up again, right under her nose
}
for n = 1, Config.LINING.pockets do
	-- By turns in the left and the right wall, six before the knot and two behind it.
	local x = if n <= 6 then -132 - (n - 1) * 26 else -322 - (n - 7) * 44
	table.insert(Config.Cords, {
		id = "pocket_" .. n,
		n = n,
		x = x,
		z = if n % 2 == 1 then -37 else 37,
		up = 7,
		deep = true,
		steps = { { 0.2, 1 } },
		give = 7,
		back = 30, -- it closes by itself
		does = "pocket",
	})
end
for n = 1, 3 do
	table.insert(Config.Cords, {
		id = "knot_" .. n,
		n = n,
		x = Config.LINING.knot + 6,
		z = 13 * math.sin((Config.LINING.knot - Config.LINING.east) / 38) + (n - 2) * 8,
		up = 6 + n % 2 * 3,
		deep = true,
		steps = { { 0.2, 1 } },
		give = 10,
		does = "knot",
	})
end

-- Where the hook of a row is, in the world; floor = height of the quilt there.
function Config.height(row: any, floor: number): number
	return (if row.deep then Config.LINING.y else floor) + (row.up or 5)
end

Config.ById = {} :: { [string]: any }
for _, row in Config.Cords do
	row.need = row.steps[#row.steps][1]
	Config.ById[row.id] = row
end

function Config.at(x: number, z: number): (number, number)
	return Config.LAND.x + x, Config.LAND.z + z
end

-- The toe: rub it so long, it curls, then the foot kicks; each size another way. Down here one rubs the ball of her foot, before the plaster
-- (plush/plaster). Whoever has climbed up that rubs right under the toes, there it goes twice as fast.
Config.TOE = {
	x = 474,
	z = -62,
	reach = 34, -- the ball of the foot is solid: a horse that rubs it stands 16 studs off
	tall = 20, -- so high over the grass one still rubs that; between it and the toes nothing tickles
	under = { x = 452, z = -62, wide = 26, low = 54, high = 140, times = 2 }, -- heights over the grass
	rub = 2.6,
	curls = 1.6,
	kicks = {
		{ x = 590, z = -148, high = 150, seconds = 3.2, spins = 4 },
		{ x = 566, z = -132, high = 92, seconds = 2.4, spins = 1 },
		{ x = 510, z = -112, high = 38, seconds = 1.5, spins = 0 },
		{ hug = true, seconds = 4 }, -- a hill gets a hug by both feet
	},
}

-- One wave through the quilt, from her feet to her pillow.
Config.GIGGLE = {
	from = 520,
	to = -470,
	side = 560,
	seconds = 6,
	high = 6,
	wide = 70,
	throws = { { 58, 60 }, { 44, 46 } }, -- up and along, for a kitten and a horse
}

-- The bath: seven rounds. Out at the back.
Config.WASH = {
	door = 8, -- seconds it stands open
	round = 1.5,
	rounds = { "soak", "foam", "left", "right", "rinse", "hot", "spin" },
	jerk = 0.9, -- in a round: now one has to hold on
	early = 0.55,
	late = 0.15, -- so far into the next round it still counts for the last: one feels the jerk and then holds on
	grace = 0.4, -- seconds: a phone's word is late, what counts is when the finger came down
	most = 8, -- who fit in; of a hill only the head looks out, there is one at a time
	at = { x = 170, z = 440 },
	mouth = { x = 194, z = 374, reach = 26 },
	out = { x = 139, z = 525 },
	throw = 40,
	each = 16, -- faster out for each round held
}

-- Twelve sheep, always on. Its free end goes `way` studs to either side.
Config.TUG = {
	x = 162,
	z = -452,
	reach = 34,
	way = 26,
	heave = { 16, 2 },
	rest = { 7, 3 },
	by = 0.05,
	back = 0.12,
	calm = 6,
	dug = 2,
}

-- Three pals (shared/Pals). The one in the middle of the tower wakes by the clock and shakes herself like a wet dog.
Config.SHEEP = {
	x = 330,
	z = -380,
	r = 84,
	low = 108,
	high = 224,
	every = 24,
	looks = 1.8,
	shakes = 3,
	throws = { 44, 62 }, -- up and away, whoever does not stick
}

-- On top of the three friends somebody knits: sit still on the cushion, and one of the needles takes you up. It goes up and down as needles
-- do, and from its knob one sees Toon, Foil and the Moon, one after the other.
Config.NEEDLE = {
	x = 330,
	z = -380,
	r = 46,
	low = 340, -- so high over the grass begins the cushion
	still = 1,
	seconds = 10.5,
	knob = { x = 283, z = -317, up = 476 },
	stitch = 7, -- studs up and down
	stitches = 6,
	sees = { "toon", "foil", "moon", "jelly" }, -- the first three of these that are open
	to = { x = 330, z = -380 },
	up = 404,
}

-- The pig below is glad of whoever climbs up it: so high it feels them.
Config.PIG = { r = 74, low = 6, high = 108, every = 9 }

-- While the mobile turns, its cord takes along whoever comes to hang on it, and puts her down on the lowest cloud.
Config.LIFT = {
	x = 200,
	z = -205,
	reach = 14,
	seconds = 7,
	rounds = 3,
	wide = 34,
	up = 262,
	to = { x = 224, z = -188 },
}

-- Sit still in front of the bear: he hugs, and one stands on his head.
Config.HUG = {
	x = 368,
	z = 330,
	reach = 24,
	lap = 40, -- there lies a pillow before him, one may stand on it
	still = 1.2,
	seconds = 6.4,
	lifts = 0.78, -- so far through it he lifts her
	seat = 34,
	up = 208, -- the middle of his head is 205 over the grass (labs/plush/head); she comes down on it from a little above
	to = { x = 440, z = 380 },
	arc = 54, -- so high over the straight line, or she goes through his brow
	rest = 6, -- before he takes the same one again
}

-- The game is over (shared/Slope): the quilt from her lap down to the meadow of Toon. x on the page, up in the world.
Config.SLOPE = {
	top = { x = -392, up = 196 },
	foot = { x = 744, up = 13 },
	wide = 74,
	field = 71, -- one piece of it
	rises = 6,
	falls = 4,
	last = 36, -- seconds before its end nobody begins any more
	reach = 10,
	still = 0.5, -- on it so long, and one is pulled up
	rest = 5, -- after a ride
	out = 8, -- so far behind the end one gets off
	pull = 170, -- studs a second, up to her
	least = 1.4,
	sits = 1.1, -- in her lap she turns round
	speed = { 64, 76, 88 }, -- the heavier, the faster
	slow = 2.2,
	seams = { -250, -110, 30, 170, 310, 450, 590 },
	fold = 17,
	bulge = 5,
	air = 12, -- where it is higher over the ground, one is under it or on it
	low = { seconds = { 1, 0.8, 0.6 }, studs = { 11, 7, 4 } }, -- a seam throws whoever does nothing, and
	high = { seconds = { 1.6, 1.4, 1.15 }, studs = { 34, 22, 13 } }, -- whoever taps just before it. The smaller, the higher
	early = 0.38,
	late = 0.06,
	lanes = { -26, -13, 0, 13, 26 },
	sits_up = 78,
	leans = 26,
}

-- Hide and seek (shared/Seek).
Config.SEEK = {
	face = { x = -530, z = 0, r = 130 },
	eyes = 118, -- how high they are
	--         laughs, the quilt is a slope, counts, seeks, comes back
	rounds = { small = { 0, 0, 12, 90, 6 }, week = { 60, 180, 20, 180, 10 } },
	stars = { small = 135, week = 270 }, -- once a day of the world, and once a real day
	rest = 120, -- after a round nobody wakes her for so long
	laugh = 8, -- while she laughs a wave goes through the quilt so often
	look = 7.5, -- one look: the light comes, lies there, goes on
	moves = 3,
	lies = 3.5,
	wide = 46, -- the pool of light
	sees = 0.6, -- seconds in it, then she has somebody
	studs = { 2, 8, 26, 96 },
	as = 0.7, -- a thing must be so high, measured by her
	hangs = 9,
	sits = 40, -- so long one can keep it in
	again = 25,
	soon = 6,
	away = 14, -- another place
}

-- Carried off (shared/Mother). In the morning, beside Uncle Floe.
Config.MOTHER = {
	line = "pengling",
	from = 7, -- o'clock
	till = 9,
	friends = 20, -- so many families one has to know first
	hats = { { 470, -390 }, { 500, -376 }, { 452, -360 }, { 478, -350 } }, -- under these she looks
	reach = 34,
	sits = 2, -- seconds a kitten sits still beside her
	most = 3, -- fit on her feet, and into the nest
	longest = 600, -- seconds: whoever sits up there longer has no wishes left, and she looks for others the next morning
	road = {
		{ 470, -390 },
		{ 500, -215 },
		{ 540, -60 },
		{ 556, 50 },
		{ 488, 115 },
		{ 410, 215 },
		{ 372, 290 },
	},
	walk = 24, -- seconds for it
	leap = 3, -- and for the last jump,
	high = 60, -- so far over the straight line
	nest = { x = 446, z = 386, up = 206, r = 17, edge = 44 }, -- on the head of the bear (labs/plush/head measures it); past the edge one has left it
	wishes = { "eat", "wash", "big", "small", "sleep" },
	still = { wash = 2, sleep = 3 },
}

return Config
