--[[
	Tasks: rows. A new place is a line here, a new wrong-size problem too; a new kind of play is a row in KINDS and its modules
	server/Kinds/<module>, client/Kinds/<module> and, for what both must know, shared/Kinds/<module>.

	KINDS   module, icon (of its mark), length = "short" "middle" "long", mood = "calm" "wild" (what the watcher asks for), seconds = shortest honest
	        time, stars, stuff, memory; sew = the piece of content/Hearts (wrong1..3, hole1..6, game, shape); problem = something in the wrong size
	        rest = seconds after which the next one happens here (another seed); a player is paid once a game day for each place
	PROBLEMS   what is wrong and what puts it right. x, z are studs from the middle of the problem.
	  points   all of them must be right at the same time, for `hold` seconds:
	      { x, z, reach, least = size }      a body at least this big stands there      size = n   exactly this one
	      { x, z, reach, most = size }       a body no bigger than this
	      { x, z, reach, lights = n }        so many lights stand there together (0, 1, 3, 8 each); exact = true: not one more
	      { x, z, reach, power = { ids } }   a trick of this kind hits it (it counts for CAST seconds); true = any trick
	      { x, z, reach, wild = n }          so many wild ones stand there
	      same = true (on the row)           all points hold the same number of lights, and not none
	  Any body counts: the one a player rides, a friend who was set down, a thing of the land somebody has changed, a wild one.
	  So there is always more than one answer, and nobody has to be told the right one.
	PLACES  [land] = { { id, kind, x, z, turn?, problem? | way? | beds? | wide?, who?, later? } }     x, z in the world, turn = where its front looks
]]

export type Point = {
	x: number,
	z: number,
	reach: number,
	size: number?,
	least: number?,
	most: number?,
	lights: number?,
	exact: boolean?,
	power: any?,
	wild: number?,
}
export type Place = {
	id: string,
	kind: string,
	x: number,
	z: number,
	turn: number?, -- radians around y; the front looks to (sin, cos)
	problem: string?,
	wide: number?,
	who: string?,
	bare: boolean?, -- the land has built what it stands on, the kind brings only its actors
	out: { number }?, -- a hole that comes out somewhere else: x, z
	way: { { number } }?, -- a race: where its gates may stand, in order; a trail: where prints may lie; a herd: its pens; a dash: hiding places
	beds: { { number } }?, -- where a bed can stand
	later: boolean?, -- nobody has given it a face yet: it does not open
}

local LOUD = { "slam", "echo", "bolt", "comet" }
local BRIGHT = { "bolt", "comet", "bloom" }

return {
	KINDS = {
		bridge = {
			module = "Bridge",
			icon = "paw",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 10,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 45,
		},
		keyhole = {
			module = "Keyhole",
			icon = "home",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 10,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 60,
		},
		lookout = {
			module = "LookOut",
			icon = "camera",
			length = "short",
			mood = "calm",
			seconds = 3,
			stars = 20,
			sew = "shape",
		},
		hole = {
			module = "Hole",
			icon = "feather",
			length = "middle",
			mood = "calm",
			seconds = 14,
			stars = 90,
			sew = "hole",
			stuff = 6,
			memory = "hole",
		},
		bedtime = {
			module = "Bedtime",
			icon = "moon",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 10,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 120,
		},
		scales = {
			module = "Scales",
			icon = "scale",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 60,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		herd = {
			module = "Herd",
			icon = "friends",
			length = "middle",
			mood = "calm",
			seconds = 8,
			stars = 200,
			sew = "game",
			memory = "herd",
			rest = 180,
		},
		trail = {
			module = "Trail",
			icon = "leaf",
			length = "long",
			mood = "calm",
			seconds = 60,
			stars = 400,
			sew = "game",
			rest = 240,
		},
		race = {
			module = "Race",
			icon = "flag",
			length = "short",
			mood = "wild",
			seconds = 12,
			stars = 135,
			sew = "game",
			memory = "race",
		},
		copy = {
			module = "Copy",
			icon = "music",
			length = "short",
			mood = "wild",
			seconds = 15,
			stars = 60,
			sew = "game",
		},
		dash = {
			module = "Dash",
			icon = "bag",
			length = "short",
			mood = "wild",
			seconds = 8,
			stars = 135,
			sew = "game",
			stuff = 3,
			rest = 120,
		},
		gap = {
			module = "Problem",
			icon = "paw",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		wall = {
			module = "Problem",
			icon = "question",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		plate = {
			module = "Problem",
			icon = "leaf",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		plug = {
			module = "Problem",
			icon = "cloud",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		balance = {
			module = "Problem",
			icon = "scale",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		flock = {
			module = "Problem",
			icon = "bowl",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		noise = {
			module = "Problem",
			icon = "moon",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
		light = {
			module = "Problem",
			icon = "bolt",
			problem = true,
			length = "short",
			mood = "calm",
			seconds = 4,
			stars = 100,
			sew = "wrong",
			memory = "gap",
			rest = 90,
		},
	},

	PROBLEMS = {
		-- A torn footbridge: something as big as a house fills the hole.
		torn_bridge = { kind = "gap", hold = 1.5, points = { { x = 0, z = 0, reach = 16, least = 2 } } },
		-- A cart behind a hedge without a door: a kitten under it, or a hill over it.
		hedge = { kind = "wall", hold = 0.5, points = { { x = 0, z = -26, reach = 9 } } },
		-- A plate with a flower that opens under three lights of weight, however they come together.
		flower_plate = { kind = "plate", hold = 1.5, points = { { x = 0, z = 0, reach = 14, lights = 3 } } },
		-- Steam out of the ground lifts the washing away: a house sits on it, nothing else is right.
		steam = { kind = "plug", hold = 2.5, points = { { x = 0, z = 0, reach = 12, size = 2 } } },
		-- The baker's scales.
		scales = {
			kind = "balance",
			hold = 1.5,
			same = true,
			points = { { x = -14, z = 0, reach = 9 }, { x = 14, z = 0, reach = 9 } },
		},
		-- A snail as big as a house sleeps on the road.
		sleeper = {
			kind = "noise",
			hold = 0,
			points = { { x = 0, z = 0, reach = 30, power = LOUD, least = 3 } },
		},
		-- Three lamps, all at once: light in them, or a bright trick.
		lamps = {
			kind = "light",
			hold = 1,
			points = {
				{ x = -22, z = 0, reach = 8, power = BRIGHT, lights = 1 },
				{ x = 0, z = -10, reach = 8, power = BRIGHT, lights = 1 },
				{ x = 22, z = 0, reach = 8, power = BRIGHT, lights = 1 },
			},
		},
		-- The picnic waits for its guests.
		picnic = { kind = "flock", hold = 1, points = { { x = 0, z = 0, reach = 26, wild = 3 } } },
	},

	-- Toon: where design/wild/lands/toon.md puts them.
	PLACES = {
		toon = {
			-- the first evening: five sheep and a lamb at the brook
			{
				id = "sheep_bridge",
				kind = "bridge",
				x = -130,
				z = 340,
				wide = 18,
				who = "sheep",
				bare = true,
			},
			{ id = "west_bridge", kind = "bridge", x = -303, z = 115, wide = 18, turn = 1.78, bare = true },
			{ id = "third_stone", kind = "gap", problem = "torn_bridge", x = 60, z = 128, later = true },
			{
				id = "snore",
				kind = "bedtime",
				x = 300,
				z = 30,
				beds = { { 410, 70 }, { 340, -200 }, { 310, 220 } },
			},
			{ id = "bale_cork", kind = "plug", problem = "steam", x = 300, z = 372 },
			{ id = "snail_scale", kind = "scales", x = -450, z = -210, turn = 1.2 },
			{ id = "sun_shade", kind = "light", problem = "lamps", x = -262, z = -240, later = true },
			{ id = "flower_door", kind = "plate", problem = "flower_plate", x = -60, z = -470, later = true },
			{ id = "hedge_cart", kind = "wall", problem = "hedge", x = 440, z = 70, later = true },
			{ id = "picnic", kind = "flock", problem = "picnic", x = 200, z = -450, later = true },
			{
				id = "goose_crossing",
				kind = "herd",
				x = -88,
				z = 392,
				way = { { -190, 480 }, { 70, 430 }, { 110, 260 }, { -20, 470 } },
			},
			-- ten prints from the first of these on; all of them flat, free, and none on a road
			{
				id = "lost_prints",
				kind = "trail",
				x = -140,
				z = 160,
				way = {
					{ -140, 160 },
					{ -360, 0 },
					{ -400, 160 },
					{ -490, -40 },
					{ -90, -420 },
					{ -20, -290 },
					{ 110, 260 },
					{ 70, 430 },
					{ -190, 480 },
					{ -470, 470 },
					{ 310, 220 },
					{ 410, 70 },
					{ 490, -40 },
					{ 340, -200 },
				},
			},
			{ id = "three_rocks", kind = "copy", x = 320, z = -360, turn = -0.75, wide = 20 },
			{
				id = "runaway_sack",
				kind = "dash",
				x = -440,
				z = 240,
				way = {
					{ -360, 160 },
					{ -400, 80 },
					{ -480, 10 },
					{ -480, 160 },
					{ -320, 220 },
					{ -360, 280 },
					{ -440, 330 },
					{ -320, 330 },
					{ -400, 400 },
					{ -300, 400 },
					{ -520, 290 },
					{ -520, 90 },
				},
			},
			{ id = "mouse_house", kind = "keyhole", x = -204, z = -326, turn = 3.6 },
			{ id = "street_look", kind = "lookout", x = -418, z = -376, turn = 0.9 },
			{ id = "under_the_dog", kind = "hole", x = -153, z = 33, turn = 1.65 },
			{ id = "drain", kind = "hole", x = -300, z = -262 },
			{
				id = "round_dog",
				kind = "race",
				x = 90,
				z = 345,
				-- along the round road, past the dog, up to the crossroads in the north
				way = {
					{ 170, 345 },
					{ 225, 325 },
					{ 265, 235 },
					{ 302, 110 },
					{ 275, -40 },
					{ 285, -165 },
					{ 170, -255 },
					{ 90, -280 },
					{ 15, -300 },
				},
			},
		},
	} :: { [string]: { Place } },

	NEAR = 40, -- studs from a hole or a start at which one may begin
	UNDER = -240, -- height of the floor inside a mouse hole, right under its entrance
	PAYS = 110, -- studs from a problem in which a helper is paid
	CAST = 6, -- seconds a trick counts
	GATE = 18, -- studs from the middle of a gate that count as through
	LOST = 180, -- seconds after which a race that nobody runs any more ends
	STEP = 0.2, -- seconds between two looks
	LOOK = 260, -- no player so near: nothing happens there
	FEAST = 9, -- seconds a solved one is celebrated before its rest begins
	REST = 90, -- when a kind does not say how long
}
