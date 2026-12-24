--[[
	Plush, numbers and places (design/wild/lands/plush.md). Places are studs from the middle of the land, as on its page; `Config.at` makes
	world studs of them. A cord is a row, no code:

	  x, z      where it hangs             up        its height above the ground; nil = in reach of everybody
	  steps     { { force, out }, .. }     so much force brings it so far, 0 to 1; what is weaker only makes it twitch
	  most      stronger than this and it slips out of the mouth          give     studs it comes
	  dir       { x, z } it only runs this way (a zip); nil = to wherever one walks
	  back      seconds to creep home when nobody holds it; false = it stays; nil = it snaps back
	  springs   whoever turns small while it is taut is shot off by it
	  does      what happens at `out` = 1 (server, Does)
]]

local Config = {}

Config.LAND = { x = -1300, z = 0 }

-- What a body pulls, by its size: its lights, and a kitten a little. So four pulls of 1, 3, 8 and 12 are a horse, a house, a hill, and all of it.
Config.FORCE = { 0.2, 1, 3, 8 }
Config.REACH = { 6, 10, 20, 44 } -- so near one takes a cord
Config.WIDE = { 0.5, 2, 7, 23 } -- from her middle to her mouth, by her size
Config.REST = 5 -- studs from the hook to the mouth when it hangs loose
Config.TAUT = 5 -- so far behind the end of the cord she has to stand to pull with all she has
Config.SLACK = 3 -- the leash lets her this much further, not more
Config.TWITCH = 0.08 -- it comes so far for somebody too weak
Config.SPEED = 0.9 -- of its whole way a second, at most
Config.FLING = { by = 8, most = 170, up = 0.75, along = 0.65 }
Config.HEAVY = { 1, 1.5, 2.4, 4 } -- the smaller, the further she flies

local BELL = { { 1, 1 } }

Config.Cords = {
	-- The mouse believes that he is pulling.
	{
		id = "zip",
		x = -100,
		z = -9,
		steps = { { 3, 0.08 }, { 8, 1 } },
		give = 150,
		dir = { -1, 0 },
		back = 60,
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
	-- The three of the footprint: a thread, a lace, a rope.
	{ id = "print_1", x = -466, z = 176, steps = { { 0.2, 1 } }, most = 0.9, give = 5, does = "print" },
	{ id = "print_2", x = -500, z = 212, steps = { { 1, 1 } }, most = 2.9, give = 9, does = "print" },
	{ id = "print_3", x = -500, z = 138, steps = { { 3, 1 } }, most = 7.9, give = 16, does = "print" },
	-- Ducks wait with their string on the ground.
	{ id = "duck_1", x = 505, z = 42, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_2", x = 180, z = -232, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_3", x = -362, z = 24, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_4", x = -60, z = 230, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_5", x = 118, z = 230, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
	{ id = "duck_6", x = 116, z = 42, steps = { { 0.2, 1 } }, give = 4, does = "duck" },
} :: { any }

Config.ById = {} :: { [string]: any }
for _, row in Config.Cords do
	row.need = row.steps[#row.steps][1]
	Config.ById[row.id] = row
end

function Config.at(x: number, z: number): (number, number)
	return Config.LAND.x + x, Config.LAND.z + z
end

-- The toe: rub it so long, it curls, then the foot kicks; each size another way.
Config.TOE = {
	x = 372,
	z = -62,
	reach = 26,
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

return Config
