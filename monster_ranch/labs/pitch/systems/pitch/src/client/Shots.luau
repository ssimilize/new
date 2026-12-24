--[[
	Shots: every take of the pitch video as it was filmed. Workspace attribute Pitch = "@story" plays one of them on a ranch,
	"@pets:geyser,hoop" only some of its shots. What the fields mean: init.luau; which second of which shot is in the video:
	labs/pitch/cut.py.
]]

type Any = any

local MOON = "toon,jelly,clay,plush,foil,painted,film,fluff,moon"
-- Lanterns that would stand in front of the camera, and the hole where a giant came down.
local LAMPS = { "toon/lantern", "toon/lantern_glass", "toon/puddle", "toon/print" }
local AWAY = { 47, 0, 40, 0 } -- where the player's own hero waits

local Shots: { [string]: { Any } } = {}

-- ─── The story: small pet, small jump; big pet, big jump ─────────────────────────────

Shots.story = {
	{
		name = "small",
		seconds = 11,
		wear = "firstcheese",
		looks = MOON,
		hud = { "height", "seesaw_word" },
		mama = false,
		gone = LAMPS,
		clear = { { -32, 2, -27, 6, 14 } },
		pets = { { line = "staticat", form = 1, kg = 24, at = { -50, 0, -34, -90 } } },
		cam = {
			{ t = 0, on = "pet1", eye = { 3.5, 1.5, 7 }, at = { 0.8, 0.9, 0 }, fov = 42 },
			{ t = 2.2, on = "pet1", eye = { 5, 2, 9 }, at = { 2, 1.2, 0 }, fov = 46 },
			{ t = 3.2, eye = { 4, 5.5, -8 }, at = { 3, 4.2, -34 }, fov = 50 },
			{ t = 3.6, eye = { 4, 5.5, -8 }, at = { 6, 9, -34 }, fov = 52 },
			{ t = 5, cut = true, on = "flyer", eye = { 6, 2, 6 }, at = { 0, 0, 0 }, fov = 50 },
			{ t = 7.4, cut = true, on = "flyer", eye = { 1, 1.5, 9 }, at = { 0, 0, 0 }, fov = 50 },
			{ t = 8.2, cut = true, on = "flyer", eye = { -6, 2, 6 }, at = { 0, 0, 0 }, fov = 50 },
			{ t = 9, cut = true, on = "flyer", eye = { 3, 5, 7 }, at = { 0, 0, -1 }, fov = 50 },
		},
		acts = {
			{
				t = 0.3,
				act = "launch",
				base = 25,
				tap = true,
				jumpers = { { pet = 1, line = "staticat", kg = 24, fall = 0.9 } },
				more = {
					base = 25,
					seconds = { climb = 4, top = 2, dive = 6 },
					opens = false,
					nest = false,
				},
				flight = {
					base = 25,
					seconds = { climb = 4, top = 2, dive = 6 },
					opens = false,
					nest = false,
					egg = false,
				},
			},
		},
	},
	{
		name = "grow",
		seconds = 6.5,
		me = AWAY,
		mama = false,
		gone = LAMPS,
		wait = 3,
		warm = {
			{ line = "staticat", form = 2 },
			{ line = "staticat", form = 3 },
			{ line = "staticat", form = 4 },
		},
		clear = { { 4, 4, 34, 10, 14 }, { -2, 4, 44, 10, 14 }, { 0, 4, 54, 9, 14 } },
		pets = { { line = "staticat", form = 1, kg = 24, at = { -2, 0, -4, 180 } } },
		heroes = { { set = "firstcheese", at = { 5, 0, -1, 130 } } },
		cam = {
			{ t = 0, eye = { 0.6, 2.4, 9 }, at = { 0.6, 1.9, -4 }, fov = 46 },
			{ t = 1.9, eye = { 1, 2.8, 12 }, at = { 0.4, 2.6, -4 }, fov = 50 },
			{ t = 3, eye = { 1, 3.6, 24 }, at = { 0, 5.5, -4 }, fov = 54 },
			{ t = 4.1, eye = { 1, 6, 52 }, at = { -1, 18, -4 }, fov = 64 },
			{ t = 6.5, eye = { 1, 6, 54 }, at = { -1, 19, -4 }, fov = 64 },
		},
		acts = {
			{ t = 0.5, act = "fly", from = "hero1", to = "mouth", pet = 1, count = 40 },
			{ t = 0.6, act = "gulp", pet = 1, n = 3 },
			{ t = 1.64, act = "evolve", pet = 1, form = 2, kg = 340, seconds = 0.5 },
			{ t = 2.64, act = "evolve", pet = 1, form = 3, kg = 5800, seconds = 0.5 },
			{ t = 3.64, act = "evolve", pet = 1, form = 4, kg = 100000, seconds = 0.5 },
		},
	},
	{
		name = "big",
		seconds = 36,
		wear = "firstcheese",
		looks = MOON,
		hud = { "height", "caught", "chain", "word", "seesaw_word" },
		mama = false,
		gone = LAMPS,
		pets = { { line = "staticat", form = 4, kg = 100000, at = { -14, 0, 74, 0 } } },
		cam = {
			{ t = 0, eye = { 21, 4, -45 }, at = { 2, 14, 40 }, fov = 40 },
			{ t = 2.3, eye = { 21, 3.6, -46 }, at = { 2, 15, 40 }, fov = 38 },
		},
		acts = {
			{
				t = 0.3,
				act = "launch",
				base = 400000,
				tap = true,
				jumpers = { { pet = 1, kg = 100000, fall = 1.4 } },
				more = {
					base = 400000,
					script = "opening",
					seconds = { climb = 16, top = 4, dive = 8 },
					opens = false,
					nest = false,
					quiet = 1.4,
				},
				flight = {
					base = 400000,
					script = "opening",
					seconds = { climb = 16, top = 4, dive = 8 },
					opens = false,
					nest = false,
					quiet = 1.4,
					egg = { line = "twinklet", counts = false },
				},
			},
			{ t = 2.3, act = "free", seconds = 0 },
		},
	},
	{
		name = "hatch",
		seconds = 9,
		mama = false,
		gone = LAMPS,
		wait = 2,
		cam = {
			{ t = 0, eye = { 27.6, 3, 2.6 }, at = { 26, 2.3, 10 }, fov = 44 },
			{ t = 2.6, eye = { 27.3, 2.8, 3.2 }, at = { 26, 2.3, 10 }, fov = 42 },
			{ t = 3.2, eye = { 26.8, 2.8, 2 }, at = { 24.6, 2.6, 9.4 }, fov = 48 },
			{ t = 9, eye = { 26.6, 2.6, 2.2 }, at = { 24.8, 2.3, 9.4 }, fov = 46 },
		},
		acts = {
			{ t = 1, act = "knock" },
			{ t = 1.5, act = "knock" },
			{ t = 2, act = "knock" },
			{ t = 2.5, act = "knock" },
		},
	},
	{ -- the baby as she is right after that, close enough for her eyes: in "hatch" the shell stands before her
		name = "hello",
		seconds = 13,
		mama = false,
		wait = 2,
		gone = { "toon/lantern", "toon/lantern_glass", "toon/puddle", "toon/print" },
		me = { 47, 0, 40, 0 },
		pets = { { line = "twinklet", form = 1, kg = 40, size = 2.4, at = { 26.1, 0, 5.4, -6 } } },
		cam = {
			{ t = 0, eye = { 26.9, 1.5, -0.6 }, at = { 26.1, 1.5, 5.4 }, fov = 38 },
			{ t = 13, eye = { 26.7, 1.5, -0.3 }, at = { 26.1, 1.5, 5.4 }, fov = 38 },
		},
		acts = {
			{ t = 0.05, act = "look", pet = 1, at = "cam" },
			{ t = 0.3, act = "own", pet = 1, name = "born" },
			{ t = 6, act = "do", pet = 1, name = "cheer" },
			{ t = 7.6, act = "do", pet = 1, name = "wave" },
			{ t = 9.2, act = "own", pet = 1, name = "popup" },
			{ t = 11.6, act = "do", pet = 1, name = "hop" },
		},
	},
}

-- ─── Every pet has its own tricks ────────────────────────────────────────────────────

local SITES: { [string]: Any } = { -- where the camera stands around the middle of the meadow, always low
	gate = { 0, 1.5, 18 },
	left = { -8.6, 1.7, 14.4 },
	right = { 8.6, 1.7, 14.4 },
	hills = { 0, 1.8, -6.5 },
	mill = { -12, 1.8, 6 },
}

local function trick(name: string, line: string, form: number, own: string, seconds: number, o: Any): Any
	local eye = SITES[o.site or "gate"]
	local far = o.far or 1
	local x, z = eye[1] * far, 6 + (eye[3] - 6) * far
	local up = o.up or 0
	return {
		name = name,
		seconds = seconds,
		mama = false,
		me = AWAY,
		gone = LAMPS,
		looks = MOON,
		hour = o.hour,
		wait = 0.5,
		clear = o.clear,
		pets = {
			{
				line = line,
				form = form,
				kg = 3000,
				size = o.size or 5,
				at = { 0, 0, 6, math.deg(math.atan2(-x, -(z - 6))) },
			},
		},
		cam = {
			{ t = 0, eye = { x, eye[2], z }, at = { 0, 3.1 + up * 0.4, 6 }, fov = o.fov or 42 },
			{
				t = seconds,
				eye = { x * 0.94, eye[2] + up * 0.3, 6 + (z - 6) * 0.94 },
				at = { 0, 3.1 + up, 6 },
				fov = o.fov or 42,
			},
		},
		acts = { { t = 0.2, act = "own", pet = 1, name = own } },
	}
end

Shots.pets = {
	trick("updraft", "cindlet", 1, "updraft", 4.6, { hour = "evening", up = 2.6, far = 1.5 }),
	trick("geyser", "bubblin", 2, "geyser", 4.2, { site = "left", up = 3.4, far = 1.35 }),
	trick("hoop", "nullkit", 2, "hoop", 5.4, { site = "right", up = 2.2, far = 1.5 }),
	trick("mossball", "mossbun", 1, "mossball", 3.4, { site = "hills" }),
	trick("bigbang", "gravitoad", 3, "bigbang", 8.8, { hour = "night" }),
	trick("everyone", "yetikit", 3, "everyone", 6.6, { site = "left", up = 1.2, far = 1.7, size = 5.6 }),
	trick("fireworks", "orbiton", 3, "fireworks", 8, { hour = "night", up = 3, far = 1.7 }),
	trick("moonball", "twinklet", 1, "moonball", 5, { site = "mill", hour = "evening", up = 1.6, far = 1.2 }),
	trick("copter", "brassling", 3, "copter", 6, { site = "right", up = 2.4, far = 1.2 }),
	trick("premiere", "eclipsette", 4, "premiere", 5, { up = 0.6, far = 1.2 }),
	trick("peacock", "dawnling", 4, "peacock", 6, { site = "left", up = 1.6, far = 1.7, size = 6 }),
	trick("dayandnight", "dawnling", 4, "dayandnight", 6, { up = 1.6, far = 1.7, size = 6 }),
	trick("whirl", "cindlet", 2, "whirl", 5, { site = "right", up = 2.6, far = 1.5 }),
	trick("windfall", "mossbun", 3, "windfall", 6, { site = "hills", up = 2.2, far = 1.7, size = 6 }),
}

-- ─── The ranch: over the fence and across the meadow while the day goes by ──────────

Shots.ranch = {
	{
		name = "ranch",
		seconds = 9,
		me = AWAY,
		looks = MOON,
		gone = { "toon/puddle", "toon/print" },
		wait = 1.5,
		cam = {
			{ t = 0, eye = { -66, 17, -74 }, at = { 0, 7, -12 }, fov = 58 },
			{ t = 4.5, eye = { -36, 23, -36 }, at = { 4, 3, 12 }, fov = 62 },
			{ t = 9, eye = { 20, 25, -34 }, at = { -6, 3, 24 }, fov = 60 },
		},
		acts = {
			{ t = 2.6, act = "hour", name = "evening" },
			{ t = 5.2, act = "hour", name = "night" },
		},
	},
}

-- ─── Be anyone ───────────────────────────────────────────────────────────────────────

local WARDROBE = {
	{ "firstcheese", "cheer" },
	{ "tinyterror", "ready" },
	{ "moonwitch", "star" },
	{ "shadowking", "power" },
	{ "toasted", "wave" },
	{ "sixwings", "float" },
	{ "windup", "fist" },
	{ "streamcat", "wave" },
}

local heroes, swaps = {}, {}
for i, row in WARDROBE do
	heroes[i] = { set = row[1], at = { 0, 0, 6, 180 }, pose = row[2] }
	swaps[i] = { t = (i - 1) * 0.5, act = "swap", hero = i, pose = row[2] }
end

Shots.be = {
	{
		name = "be",
		seconds = 4.4,
		mama = false,
		me = AWAY,
		gone = LAMPS,
		looks = MOON,
		only = 1,
		wait = 1.2,
		patience = 45,
		heroes = heroes,
		cam = {
			{ t = 0, eye = { 0, 1.9, 14.2 }, at = { 0, 2.9, 6 }, fov = 42 },
			{ t = 4.4, eye = { 0, 2.1, 13 }, at = { 0, 2.8, 6 }, fov = 42 },
		},
		acts = swaps,
	},
}

local function wake(set: string, seconds: number?): Any
	return {
		name = set,
		seconds = seconds or 9,
		mama = false,
		me = AWAY,
		gone = LAMPS,
		looks = MOON,
		wait = 0.5,
		heroes = { { set = set, at = { 0, 0, 6, 180 } } },
		cam = { { t = 0, eye = { 0, 3, 17 }, at = { 0, 3, 6 }, fov = 40 } },
		acts = {
			{ t = 0.05, act = "free" },
			{ t = 0.1, act = "awaken", hero = 1, name = "awakening/" .. set },
		},
	}
end

Shots.wake = {
	wake("foxlantern"),
	wake("dragonlord"),
	wake("comet"),
	wake("crosswind"),
	wake("stitches"),
	wake("lanternmoth"),
	wake("gemqueen"),
	wake("hatched"),
	wake("cometunit"),
	wake("moonwitch"),
}

-- ─── Dream worlds ────────────────────────────────────────────────────────────────────

local function dream(name: string, set: string, worlds: string): Any
	local seconds = { climb = 16, top = 1, dive = 4 }
	return {
		name = name,
		seconds = 14,
		wear = set,
		looks = "toon," .. worlds .. ",painted,film,fluff,moon",
		hud = { "height" },
		mama = false,
		gone = LAMPS,
		pets = { { line = "staticat", form = 4, kg = 100000, at = { -14, 0, 74, 0 } } },
		cam = { { t = 0, eye = { 21, 4, -45 }, at = { 2, 14, 40 }, fov = 40 } },
		acts = {
			{
				t = 0.3,
				act = "launch",
				base = 400000,
				tap = true,
				jumpers = { { pet = 1, kg = 100000, fall = 1.4 } },
				more = {
					base = 400000,
					script = "opening",
					seconds = seconds,
					opens = false,
					nest = false,
					quiet = 1.4,
				},
				flight = {
					base = 400000,
					script = "opening",
					seconds = seconds,
					opens = false,
					nest = false,
					quiet = 1.4,
				},
			},
			{ t = 2.3, act = "free", seconds = 0 },
		},
	}
end

Shots.dreams = {
	dream("dream_comet", "comet", "neon,comic,halls,neon"),
	dream("dream_fox", "foxlantern", "shrine,kaiju,temple,shrine"),
}

-- ─── The end: a pile of giants, the smallest last; then everybody under the sky ──────

local GIANTS = {
	{ "gravitoad", 3 },
	{ "nullkit", 3 },
	{ "bubblin", 3 },
	{ "cindlet", 3 },
	{ "mossbun", 3 },
}
local queue, jumpers = {}, {}
for i, row in GIANTS do
	queue[i] = {
		line = row[1],
		form = row[2],
		kg = 9000 - i * 300,
		at = { -50 - (i - 1) * 9, 0, -34 + (if i % 2 == 0 then 5 else -5), -90 },
	}
	jumpers[i] = { pet = i, kg = 9000 - i * 300, fall = 0.65 }
end
table.insert(queue, { line = "staticat", form = 1, kg = 24, at = { -44, 0, -30, -90 } })
table.insert(jumpers, { pet = 6, kg = 24, fall = 1.65 })

Shots.pile = {
	{
		name = "pile",
		seconds = 9.5,
		wear = "firstcheese",
		looks = MOON,
		hud = { "seesaw_word" },
		mama = false,
		gone = LAMPS,
		clear = { { -32, 2, -27, 6, 14 }, { 6, 4, 20, 14, 14 }, { 10, 4, 36, 12, 14 } },
		pets = queue,
		cam = {
			{ t = 0, eye = { 8, 4, 0 }, at = { -10, 8, -34 }, fov = 58 },
			{ t = 2.9, eye = { 9, 4, 4 }, at = { -8, 9, -34 }, fov = 58 },
			{ t = 5.2, eye = { 14, 9, 34 }, at = { -7, 20, -34 }, fov = 56 },
			{ t = 5.7, eye = { 14, 9, 35 }, at = { -7, 21, -34 }, fov = 56 },
			{ t = 5.75, cut = true, on = "pet6", eye = { 26, 7, 30 }, at = { 0, 0.4, 0 }, fov = 13 },
			{ t = 6.4, on = "pet6", eye = { 26, 6, 30 }, at = { 0, 0.4, 0 }, fov = 13 },
			{ t = 6.41, cut = true, eye = { 12, 20, 14 }, at = { -4, 24, -34 }, fov = 52 },
			{ t = 7, eye = { 12, 20, 13 }, at = { -4, 23, -34 }, fov = 52 },
			{ t = 9.5, eye = { 12, 20, 13 }, at = { 2, 30, -34 }, fov = 56 },
		},
		acts = {
			{
				t = 0.3,
				act = "launch",
				base = 60000,
				tap = true,
				jumpers = jumpers,
				more = {
					base = 60000,
					seconds = { climb = 4, top = 1, dive = 4 },
					opens = false,
					nest = false,
				},
				flight = {
					base = 60000,
					seconds = { climb = 4, top = 1, dive = 4 },
					opens = false,
					nest = false,
					egg = false,
				},
			},
		},
	},
}

local FAMILY = { -- line, form, size, x, z
	{ "staticat", 1, 2, 2.1, 10.5 },
	{ "bubblin", 2, 3.8, 5.4, 8.5 },
	{ "mossbun", 1, 3, -4.6, 10 },
	{ "cindlet", 1, 3.2, 9.4, 10.5 },
	{ "nullkit", 2, 4, -8.4, 8 },
	{ "twinklet", 1, 2.8, -12.4, 10.5 },
	{ "gravitoad", 3, 6, 12.6, 5.5 },
	{ "yetikit", 3, 7.5, -13, 3.5 },
	{ "orbiton", 1, 3, 15.6, 9.8 },
	{ "brassling", 3, 6, -4.4, 3.4 },
	{ "eclipsette", 4, 7, 5.2, 2.6 },
}
local family, looks = {}, {}
for i, row in FAMILY do
	family[i] = {
		line = row[1],
		form = row[2],
		kg = 3000,
		size = row[3],
		at = { row[4], 0, row[5], 180 - row[4] * 1.6 },
	}
	table.insert(looks, { t = 1.2, act = "look", pet = i, at = { row[4] * 0.6, 60, -30 } })
end

Shots.title = {
	{
		name = "title",
		seconds = 9,
		mama = false,
		me = AWAY,
		gone = LAMPS,
		looks = MOON,
		wait = 1,
		patience = 45,
		pets = family,
		heroes = { { set = "firstcheese", at = { -0.8, 0, 10.5, 180 }, pose = "wave" } },
		cam = {
			{ t = 0, eye = { 0, 4.6, 29 }, at = { 0, 4.4, 6 }, fov = 46 },
			{ t = 1.2, eye = { 0, 4.6, 29.6 }, at = { 0, 5, 6 }, fov = 47, rest = true },
			{ t = 3.4, eye = { 0, 4.4, 33 }, at = { 0, 11, 6 }, fov = 56, rest = true },
			{ t = 9, eye = { 0, 4.4, 34.6 }, at = { 0, 11.8, 6 }, fov = 56 },
		},
		acts = looks,
	},
}

-- Not for the film: the same group in four hours and one flight through every world, to judge the light.
local function hour(name: string, seconds: number): Any
	return {
		name = name,
		seconds = seconds,
		hour = name,
		mama = false,
		me = AWAY,
		gone = LAMPS,
		looks = MOON,
		wait = 0.6,
		patience = 30,
		pets = {
			{ line = "cindlet", form = 3, kg = 3000, size = 5, at = { -4.6, 0, 6, 180 } },
			{ line = "staticat", form = 1, kg = 24, size = 2.4, at = { 4.6, 0, 9, 190 } },
			{ line = "twinklet", form = 1, kg = 24, size = 3.2, at = { 7.6, 0, 6.5, 190 } },
			{ line = "mossbun", form = 1, kg = 24, size = 2.6, at = { -1.6, 0, 11, 175 } },
		},
		heroes = {
			{ set = "crosswind", at = { 0.4, 0, 9, 180 } },
			{ set = "stitches", at = { 2.6, 0, 9, 180 } },
		},
		cam = {
			{ t = 0, eye = { 1, 1.7, 22 }, at = { 1, 3.4, 6 }, fov = 44 },
			{ t = seconds * 0.4, cut = true, eye = { 22, 10, 42 }, at = { 0, 4, -4 }, fov = 60 },
			{ t = seconds * 0.7, cut = true, eye = { 1.6, 2.6, 16 }, at = { 1.4, 2.7, 9 }, fov = 40 },
		},
		acts = { { t = 0, act = "mark" } },
	}
end

local FAR = { climb = 16, top = 4, dive = 8 }
local EVERY = { base = 400000, script = "opening", seconds = FAR, opens = false, nest = false, quiet = 1.4 }
Shots.light = {
	hour("day", 3),
	hour("evening", 3),
	hour("night", 3),
	hour("dawn", 3),
	{
		name = "all",
		seconds = 26,
		wear = "firstcheese",
		looks = MOON,
		hud = { "height", "word" },
		mama = false,
		pets = { { line = "staticat", form = 4, kg = 100000, at = { -14, 0, 74, 0 } } },
		cam = { { t = 0, eye = { 21, 4, -45 }, at = { 2, 14, 40 }, fov = 40 } },
		acts = {
			{
				t = 0.3,
				act = "launch",
				base = 400000,
				tap = true,
				jumpers = { { pet = 1, kg = 100000, fall = 1.4 } },
				more = EVERY,
				flight = EVERY,
			},
			{ t = 2.3, act = "free", seconds = 0 },
		},
	},
}

return Shots
