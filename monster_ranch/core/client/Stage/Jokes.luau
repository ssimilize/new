--# selene: allow(mixed_table)
--[[
	Jokes: the sound of each pet's own trick and of the twelve finales, one joke each that a child knows with closed eyes.
	They are rows of Sounds.luau (which takes them in under the same names) and use its words. NOBODY HAS HEARD THEM YET.

	  ["trick.<line>"]     starts with the button. She stands at her spot 0.3 s later, so second t of
	                       systems/flight/src/client/Tricks/<line>.luau is second t + 0.3 here
	  ["finale.<name>"]    starts with the second button, on the clock of Duets.luau (f.t)
	  baby = { ... }       the layers for a baby, where her trick ends in another way: Sound:Play(name, { baby = true })
	  LOUD, at the end     written by audio/studio/jokes.py --shelf

	Few voices do a lot (Phrase.luau): `line` draws a whole sentence with one voice, `notes` a small tune. At most six voices a joke, for
	a phone has twelve in all, and what waits for its delay already holds one.
	How different any two of them are: audio/studio/jokes.py measures it.
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local puff, snap, thump, deep, plop = Phrase.puff, Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop

local Jokes: { [string]: any } = {}

-- ─── Toon Meadows ────────────────────────────────────────────────────────────────────

-- She rubs a balloon, eek, eek, eek, until it bursts and she is under current.
local rub = line(
	"nose",
	84,
	0.55,
	"0.3 0 -3 1400 | 0.36 0.7 1 2600 | 0.45 0.25 -3 1500 | 0.54 0.8 3 2800 | 0.62 0.3 -1 1600 | 0.71 0.9 5 3000 | 0.79 0.35 1 1800 | 0.88 1 9 3400 | 0.95 0.9 12 3600"
)
Jokes["trick.staticat"] = {
	rub,
	snap(0.96, 1.2, 1),
	line("reed", 60, 0.8, "0.98 0 24 5000 | 1 1 24 5000 | 1.4 0.6 12 3000 | 1.62 0 0 1200", {
		shake = { 23, 0.95 },
		filter = { "Bandpass", 3600, 0.8 },
	}),
	puff(0.97, 0.5, 1.8, 0.35, 5000),
	baby = {
		rub,
		snap(0.96, 0.9, 1.5),
		line("reed", 72, 0.6, "1.02 0 12 5000 | 1.04 1 12 5000 | 1.14 0 0 2000", {
			shake = { 23, 0.95 },
			filter = { "Bandpass", 3600, 0.8 },
		}),
		line("hiss", 0.7, 0.5, "1.22 0 0 1800 | 1.3 1 0 1100 | 1.7 0 0 500"), -- a puff of smoke
	},
}

-- Ah... ah... the room holds its breath... and the seeds sail away on small umbrellas.
Jokes["trick.budling"] = {
	line(
		"hiss",
		0.75,
		0.7,
		"0.32 0 0 900 | 0.5 0.6 0 2200 | 0.53 0 0 900 | 0.6 0 0 1100 | 0.86 1 0 3600 | 0.88 0 0 1000"
	),
	puff(0.94, 1.5, 1.2, 0.35, 900),
	thump(0.94, 0.7, 1.5),
	notes(
		"sine",
		84,
		0.5,
		"1.06 0.16 7 0.8 3 | 1.22 0.16 9 1 3 | 1.38 0.17 4 0.8 3 | 1.55 0.17 7 0.7 3 | 1.72 0.18 2 0.6 3 | 1.9 0.22 0 0.5 3",
		{ vibrato = { 0.7, 9, 0 } }
	),
}

-- Swish, swash, a brush; and for the moustache an accordion from Paris.
Jokes["trick.inklet"] = {
	line(
		"wind",
		2.1,
		0.8,
		"0.3 0 0 1200 | 0.38 1 0 2800 | 0.46 0.1 0 1400 | 0.54 0.9 0 1000 | 0.62 0.1 0 1500 | 0.7 1 0 3000 | 0.78 0.1 0 1400 | 0.88 0.8 0 900 | 0.94 0 0 900"
	),
	notes(
		"horn",
		72,
		0.9,
		"1.22 0.12 7 | 1.36 0.12 12 | 1.5 0.12 9 | 1.64 0.42 7 1.1",
		{ twin = { 0.16, 0.8 }, filter = { "Lowpass12dB", 2600 } }
	),
	notes("horn", 48, 0.7, "1.22 0.14 0 | 1.64 0.3 0", { filter = { "Lowpass12dB", 1200 } }),
}

-- Round and round, faster and faster; then the world goes round by itself.
Jokes["trick.cometkit"] = {
	line(
		"wind",
		1.9,
		0.9,
		"0.3 0 0 500 | 0.45 0.5 0 1300 | 0.6 0.2 0 600 | 0.71 0.7 0 1700 | 0.82 0.3 0 800 | 0.9 0.9 0 2200 | 0.98 0.4 0 1000 | 1.05 1 0 2800 | 1.11 0.5 0 1300 | 1.17 1 0 3300 | 1.22 0.6 0 1700 | 1.32 1.2 0 4000 | 1.36 0 0 3000"
	),
	line("pipe", 67, 0.8, "0.4 0 0 | 0.9 0.6 7 | 1.34 1 19 | 1.37 0 19", {
		vibrato = { 1.6, 13, 0 },
		filter = { "Lowpass12dB", 2400 },
	}),
	deep(1.35, 0.4, 2, 0.2),
	line(
		"sine",
		79,
		0.6,
		"1.42 0 0 | 1.47 1 4 | 1.62 0.8 -1 | 1.77 0.8 2 | 1.94 0.6 -4 | 2.1 0.5 -1 | 2.3 0 -8"
	),
}

-- ─── Jelly Lagoon ────────────────────────────────────────────────────────────────────

-- Gum that stretches and stretches: rubber groans, and the note before the end is held far too long.
local function gum(bang: number, last: any, more: any?): any
	return {
		line("horn", 43, 1, {
			{ 0.35, 0, 0, 700 },
			{ 0.42, 0.7, 5, 1100 },
			{ 0.52, 0.15, 3, 700 },
			{ (bang + 0.5) / 2 - 0.12, 0.8, 10, 1500 },
			{ (bang + 0.5) / 2, 0.15, 8, 900 },
			{ bang - 0.25, 0.9, 17, 2200 },
			{ bang - 0.17, 0.25, 16, 1300 },
			{ bang, 1, 24, 3200 },
		}, { shake = { 15, 0.35 } }),
		plop(67, bang, 1.1, 17, 0.07),
		snap(bang + 0.01, 1, 0.9),
		last,
		more,
	}
end
Jokes["trick.bubblin"] = gum(
	1.25,
	line("sine", 67, 0.6, "1.33 0 0 | 1.4 0.8 5 | 1.5 0.4 3 | 1.62 0 10", { vibrato = { 1, 11, 0 } })
)
Jokes["trick.bubblin"].baby = gum( -- it is all over her face
	1.05,
	line("hiss", 0.6, 0.9, "1.09 0 0 900 | 1.11 1 0 1100 | 1.2 0.5 0 500 | 1.32 0 0 400"),
	line("vowel", 55, 0.8, "1.4 0 0 500 | 1.45 0.9 -1 700 | 1.62 0 -5 400", { shake = { 17, 0.7 } })
)

-- A bicycle pump, three strokes, each a bit tighter.
local function pumping(last: any, more: any): any
	return {
		line(
			"hiss",
			0.8,
			0.9,
			"0.42 0 0 700 | 0.58 1 0 1700 | 0.63 0 0 1800 | 0.76 0 0 900 | 0.91 1 0 2200 | 0.96 0 0 2300 | 1.09 0 0 1100 | 1.25 1 0 2900 | 1.3 0 0 3000"
		),
		line(
			"nose",
			67,
			0.5,
			"0.61 0 0 1500 | 0.66 0.8 5 2200 | 0.73 0 1 1200 | 0.94 0 4 1500 | 0.99 0.9 9 2400 | 1.06 0 5 1200 | 1.28 0 7 1500 | 1.31 1 12 2600 | 1.36 0 12 2000" -- the valve
		),
		last,
		more,
	}
end
Jokes["trick.jellow"] = pumping(
	line("sine", 60, 1, "1.34 0 0 | 1.4 1 7 | 1.7 0.7 7 | 2 0 7", { vibrato = { 1.2, 7, 0 } }),
	bar(79, 1.36, 0.6)
)
Jokes["trick.jellow"].baby = pumping( -- and all of it goes out again
	line(
		"nose",
		79,
		0.8,
		"1.36 0 0 2600 | 1.4 1 2 2800 | 1.65 0.8 -5 1900 | 1.9 0.6 -12 1200 | 2.06 0 -24 600",
		{ shake = { 21, 0.8 } }
	),
	line("hiss", 0.8, 0.6, "1.36 0 0 3500 | 1.42 1 0 3500 | 2.05 0 0 1200")
)

-- The cord of a bedroom lamp: rrrt, click. The lamp is a thunderstorm.
local cord = line("reed", 48, 0.5, "0.6 0 0 | 0.62 1 0 | 0.76 0.8 5 | 0.78 0 5", {
	shake = { 26, 1 },
	filter = { "Bandpass", 2600, 1.2 },
})
Jokes["trick.tempestray"] = {
	cord,
	bar(2.6, 0.8, 0.8, 0.02),
	bar(3.4, 0.86, 0.6, 0.02),
	snap(0.9, 1.3, 0.8, 500),
	{
		sample = "rumble",
		gain = 0.9,
		pitch = 1.1,
		delay = 0.91,
		long = 0.55,
		release = 0.6,
		shake = { 3.6, 0.95 },
	},
	baby = {
		cord,
		bar(2.6, 0.8, 0.8, 0.02),
		bar(3.4, 0.86, 0.6, 0.02),
		line("hiss", 1, 0.8, "0.95 0 0 5200 | 1.05 0.8 0 5200 | 1.5 0.8 0 4600 | 1.8 0 0 3800", {
			shake = { 17, 0.75 },
		}), -- it rains, on her only
		notes("sine", 91, 0.5, "1.08 0.09 0 1 9 | 1.3 0.09 -3 1 9 | 1.44 0.09 4 0.8 9 | 1.7 0.1 -5 0.7 9"),
	},
}

-- Spaghetti goes in with a very long slurp. Then the burp of the black hole. Then a small, well-behaved one.
Jokes["trick.gulperling"] = {
	line(
		"hiss",
		0.72,
		0.9,
		"0.32 0 0 700 | 0.5 0.7 0 1000 | 0.9 0.8 0 1700 | 1.2 1 0 3400 | 1.27 0 0 4200",
		{ shake = { 19, 0.7 } }
	),
	line("sine", 60, 0.45, "0.4 0 0 | 0.8 0.7 6 | 1.24 1 22 | 1.28 0 28", { vibrato = { 1.4, 12, 0 } }),
	line(
		"vowel",
		41,
		1.5,
		"1.35 0 0 500 | 1.39 1 3 1600 | 1.55 0.9 0 1100 | 1.75 0.8 -4 700 | 1.9 0 -7 400",
		{ shake = { 27, 0.75 } }
	),
	line("vowel", 60, 0.8, "2.02 0 0 600 | 2.05 1 4 1500 | 2.13 0 0 500", { shake = { 29, 0.6 } }),
}

-- ─── Clay Canyon ─────────────────────────────────────────────────────────────────────

-- Bowling. She is the ball.
local function alley(...: any): any
	return {
		line("rumble", 1.7, 1.1, "0.55 0 | 0.68 0.7 | 0.9 1 | 0.93 0", { shake = { 15, 0.75 } }),
		...,
	}
end
Jokes["trick.pebblet"] = alley(
	bar(1.25, 0.92, 1.2, 0.05),
	bar(1.7, 0.95, 1, 0.05),
	bar(1.45, 1.03, 0.8, 0.05),
	bar(1.95, 1.12, 0.6, 0.05),
	bar(1.55, 1.27, 0.4, 0.05)
)
Jokes["trick.pebblet"].baby = {
	line("rumble", 2.4, 0.6, "0.55 0 | 0.68 0.7 | 0.95 0.9 | 1.2 0", { shake = { 12, 0.75 } }),
	line("horn", 57, 1, "0.92 0 0 1600 | 0.98 0.9 0 1600 | 1.24 0 -9 700"), -- into the gutter
	bar(1.6, 1.3, 1, 0.05), -- the pin falls all the same, out of pity
	bar(1.1, 1.4, 0.4, 0.05),
}

-- The line flies out, the reel turns, something heavy... a boot. The trombone knew it.
local function fishing(...: any): any
	return {
		line("wind", 2.4, 0.7, "0.3 0 0 1000 | 0.44 1 0 3800 | 0.54 0 0 2200"),
		plop(64, 0.58, 0.8, 14, 0.09),
		line("sine", 4.6, 0.3, "0.72 0 | 0.74 1 | 0.9 1 3 | 0.92 0 3", { shake = { 21, 1 } }),
		...,
	}
end
Jokes["trick.mudpuff"] = fishing(
	line(
		"reed",
		55,
		1,
		"0.96 0 0 500 | 1.01 1 0 1500 | 1.1 0 0 500 | 1.12 0 -1 500 | 1.17 1 -1 1500 | 1.3 0.6 -3 600 | 1.34 0 -4 400" -- wah, waah
	),
	bar(84, 1.4, 0.7),
	bar(88, 1.48, 0.8)
)
Jokes["trick.mudpuff"].baby = fishing( -- it is a very good boot
	notes("nose", 67, 0.8, "1.25 0.1 0 | 1.36 0.1 0 | 1.47 0.1 0 | 1.58 0.4 5 1.1 -1", {
		filter = { "Bandpass", 1500, 0.6 },
	}),
	line("hiss", 0.6, 0.7, "0.92 0 0 500 | 0.95 1 0 800 | 1.08 0 0 350")
)

-- Sand pours, a pat on the bucket, a suck of air; and a very small herald blows for a very small king.
local function bucket(...: any): any
	return {
		line("hiss", 0.9, 0.8, "0.38 0 0 4800 | 0.46 0.8 0 4200 | 0.62 1 0 3000 | 0.7 0 0 2400", {
			shake = { 24, 0.35 },
		}),
		thump(0.72, 1, 1.1),
		plop(55, 0.9, 0.7, 10, 0.15),
		...,
	}
end
Jokes["trick.castlet"] = bucket(
	notes(
		"reed",
		72,
		0.75,
		"1.06 0.1 0 | 1.18 0.07 0 0.8 | 1.27 0.07 0 0.8 | 1.36 0.14 4 | 1.52 0.36 7 1.1",
		{
			twin = { 0.1, 0.5 },
			filter = { "Lowpass12dB", 2600 },
		}
	)
)
Jokes["trick.castlet"].baby = bucket(
	line(
		"reed",
		72,
		0.7,
		"1.05 0 0 2400 | 1.08 1 0 2400 | 1.15 0 0 2000 | 1.18 0 4 2000 | 1.21 1 4 2400 | 1.34 0.8 2 1500 | 1.62 0 -9 500"
	),
	line(
		"hiss",
		0.6,
		1,
		"1.32 0 0 2600 | 1.38 1 0 1700 | 1.62 0.5 0 900 | 1.85 0 0 600",
		{ shake = { 16, 0.7 } }
	)
)

-- A sun is a drum: she dances on it to a snake charmer's tune, and kicks it over to you.
Jokes["trick.scarabit"] = {
	notes(
		"reed",
		69,
		1.4,
		"0.34 0.12 0 | 0.47 0.12 3 | 0.6 0.06 5 | 0.67 0.06 3 | 0.74 0.12 5 | 0.87 0.06 7 | 0.94 0.06 5 | 1.01 0.16 3",
		{ filter = { "Bandpass", 1900, 1.1 }, shake = { 27, 0.35 } }
	),
	line(
		"sine",
		0.5,
		0.5,
		"0.34 0 6 | 0.36 1 0 | 0.5 0 0 | 0.6 0 6 | 0.62 1 0 | 0.74 0 0 | 0.87 0 6 | 0.89 1 0 | 1 0 0"
	),
	thump(1.2, 0.6, 1.2),
	line("hiss", 0.9, 0.7, "1.2 0 0 900 | 1.3 1 0 2600 | 1.44 0.8 0 4600 | 1.7 0 0 5200"),
	ring(81, 1.45, 0.9, 0.3),
	baby = {
		notes("reed", 69, 1.4, "0.34 0.12 0 | 0.47 0.12 3 | 0.6 0.06 5 | 0.67 0.06 3 | 0.74 0.12 5", {
			filter = { "Bandpass", 1900, 1.1 },
			shake = { 27, 0.35 },
		}),
		line(
			"horn",
			50,
			0.9,
			"0.9 0 0 800 | 0.96 0.7 2 900 | 1.03 1 -5 500 | 1.12 0.6 4 1200 | 1.2 0 7 1500"
		), -- flat, and round again
		thump(1.2, 0.6, 1.3),
		line("hiss", 0.9, 0.7, "1.2 0 0 900 | 1.3 1 0 2600 | 1.44 0.8 0 4600 | 1.7 0 0 5200"),
		ring(81, 1.45, 0.9, 0.3),
	},
}

-- ─── Plush Hills ─────────────────────────────────────────────────────────────────────

-- In, out, with a whistle at the end, under three notes of a music box that runs down.
local bed = {
	line(
		"hiss",
		0.6,
		0.5,
		"0.78 0 0 500 | 1.05 0.8 0 900 | 1.14 0 0 700 | 1.22 0 0 900 | 1.36 0.7 0 1500 | 1.66 0 0 700",
		{ shake = { 24, 0.6 } }
	),
	line("sine", 79, 0.35, "1.2 0 0 | 1.3 1 3 | 1.62 0 -5", { vibrato = { 0.5, 8, 0 } }),
	ring(88, 0.62, 0.5, 0.25),
	ring(84, 0.88, 0.45, 0.25),
	ring(79, 1.22, 0.4, 0.3),
}
Jokes["trick.mochibun"] = {
	bed[1],
	bed[2],
	bed[3],
	bed[4],
	bed[5],
	baby = {
		bed[1],
		bed[2],
		bed[3],
		bed[4],
		thump(1.7, 1.1, 0.9), -- out of bed
		line("hiss", 0.7, 0.5, "1.7 0 0 900 | 1.73 1 0 700 | 1.95 0 0 400"),
	},
}

-- A fan starts up, and every child knows what you do with a fan: you say AAAAAA into it.
Jokes["trick.pengling"] = {
	line(
		"reed",
		45,
		0.5,
		"0.35 0 0 900 | 0.6 0.8 4 1200 | 1.5 0.8 4 1200 | 1.8 0 -4 500",
		{ shake = { 11, 0.7 } }
	),
	line("wind", 1.5, 0.8, "0.45 0 0 500 | 0.95 1 0 1500 | 1.5 0.8 0 1500 | 1.8 0 0 500"),
	line("vowel", 64, 1, "0.85 0 0 1200 | 0.92 1 0 2000 | 1.2 1 3 2300 | 1.45 0.9 7 2300 | 1.62 0 12 1400", {
		shake = { 19, 0.95 },
	}),
}

-- Water on tin, and flowers that open: plip, plip, plip, each a step higher.
local function watering(...: any): any
	return {
		line(
			"water",
			0.98,
			1,
			"0.5 0 0 1500 | 0.68 1 0 2200 | 1.3 0.8 0 2600 | 1.5 0 0 1800",
			{ shake = { 13, 0.4 } }
		),
		...,
	}
end
Jokes["trick.drizzlet"] = watering(
	notes(
		"sine",
		72,
		0.9,
		"0.85 0.1 0 0.8 -9 | 0.99 0.1 4 0.85 -9 | 1.13 0.1 7 0.9 -9 | 1.27 0.1 12 1 -9 | 1.41 0.24 16 1 -9"
	),
	ring(96, 1.42, 0.35, 0.3)
)
Jokes["trick.drizzlet"].baby = watering( -- it was her own head
	notes("sine", 67, 0.8, "0.85 0.12 7 0.9 7 | 1.02 0.12 4 0.9 7 | 1.19 0.12 0 0.9 7"),
	line(
		"vowel",
		67,
		0.8,
		"1.4 0 0 900 | 1.45 1 0 1300 | 1.7 0.8 -1 1100 | 1.85 0 -3 600",
		{ shake = { 14, 0.95 } }
	)
)

-- Jack in the box: the little crank tune, and on the last note, BOING.
Jokes["trick.tinselkit"] = {
	notes("sine", 84, 0.7, "0.3 0.1 0 0.8 | 0.42 0.1 0 0.8 | 0.54 0.1 2 0.9 | 0.66 0.1 4 0.9 | 0.78 0.1 7 1"),
	snap(0.9, 0.9, 1.4),
	line(
		"sine",
		60,
		1.1,
		"0.9 0.2 0 | 0.94 1 14 | 1.02 0.9 2 | 1.1 0.8 11 | 1.18 0.7 3 | 1.26 0.6 9 | 1.34 0.5 4 | 1.42 0.4 8 | 1.5 0.3 5 | 1.7 0 7"
	),
	puff(0.9, 0.7, 1.7, 0.4, 5000),
	bar(84, 0.92, 0.7),
}

-- ─── Foil Fair ───────────────────────────────────────────────────────────────────────

-- Cardboard, scratch, scratch. It has no bottom: a bottle as large as a house hums. Plop, there she is again.
Jokes["trick.nullkit"] = {
	line(
		"hiss",
		1.1,
		0.8,
		"0.34 0 0 1300 | 0.38 1 0 1900 | 0.44 0 0 1300 | 0.48 0 0 1500 | 0.52 1 0 2300 | 0.58 0 0 1400"
	),
	line(
		"pipe",
		69,
		1,
		"0.6 0 7 2400 | 0.72 0.9 5 2200 | 1.05 0.8 -7 1500 | 1.3 0 -19 700",
		{ vibrato = { 0.5, 5, 0 } }
	),
	line("wind", 0.9, 0.8, "0.6 0 0 900 | 0.8 1 0 700 | 1.3 0 0 250"),
	plop(57, 1.36, 1.2, 19, 0.11),
	thump(1.38, 0.6, 1.5),
}

-- A magnet hums, something whirrs nearer, KLONK. Now she wears the pan, and it is still ringing.
Jokes["trick.lodebug"] = {
	line(
		"horn",
		57,
		1.1,
		"0.3 0 0 1000 | 0.6 0.7 2 1500 | 0.88 1 7 2600 | 0.9 0 7 2600",
		{ shake = { 25, 0.8 } }
	),
	line(
		"wind",
		2.2,
		0.7,
		"0.45 0 0 900 | 0.6 0.3 0 1400 | 0.88 1 0 3000 | 0.9 0 0 3000",
		{ shake = { 14, 0.9 } }
	),
	ring(1.62, 0.9, 1.1, 0.32, { shake = { 8, 0.6 } }),
	ring(3.93, 0.9, 0.6, 0.22, { shake = { 11, 0.6 } }),
	ring(6.7, 0.9, 0.4, 0.1),
	thump(0.9, 0.9, 1.3),
}

-- Tick, tock ... tick ...... the whole tape runs down; and the cuckoo is late.
Jokes["trick.brassling"] = {
	bar(2.6, 0.4, 0.9, 0.025),
	bar(2, 0.64, 0.9, 0.025),
	bar(2.4, 1, 0.8, 0.025),
	line(
		"horn",
		60,
		0.7,
		"0.6 0 7 1500 | 0.75 0.9 7 1500 | 1.05 0.8 0 1000 | 1.45 0 -19 400",
		{ vibrato = { 0.7, 4, 0 } }
	),
	notes("pipe", 76, 0.8, "1.52 0.18 3 | 1.76 0.36 0", { filter = { "Lowpass12dB", 1300 } }),
}

-- Chilli. Gulp. The kettle begins to sing. FOOOSH.
Jokes["trick.lanternling"] = {
	line("sine", 64, 1, "0.6 0 8 | 0.63 1 -3 | 0.71 0 6"),
	line(
		"sine",
		81,
		0.6,
		"0.74 0 0 | 0.84 0.4 3 | 0.98 0.8 9 | 1.07 1 14 | 1.1 0 15",
		{ vibrato = { 0.5, 16, 0 } }
	),
	line("hiss", 1, 0.5, "0.74 0 0 3500 | 1.05 1 0 6500 | 1.1 0 0 6500"),
	line(
		"hiss",
		0.55,
		1.4,
		"1.1 0 0 700 | 1.15 1 0 1900 | 1.4 0.9 0 1500 | 1.7 0.5 0 1000 | 1.98 0 0 500",
		{ shake = { 15, 0.35 } }
	),
	line("wind", 1.7, 0.9, "1.1 0 0 900 | 1.18 1 0 2600 | 1.5 0.8 0 1900 | 1.95 0 0 600"),
}

-- ─── Painted Forest ──────────────────────────────────────────────────────────────────

-- She thinks very hard about spring: nnnnNNN, POP, and a harp runs up the stairs.
Jokes["trick.mossbun"] = {
	line(
		"vowel",
		55,
		0.9,
		"0.42 0 0 400 | 0.52 0.6 1 500 | 0.78 0.9 5 700 | 0.88 1 9 900 | 0.9 0 9 900",
		{ shake = { 23, 0.75 } }
	),
	plop(60, 0.9, 1.3, 17, 0.08),
	notes(
		"pipe",
		72,
		0.7,
		"0.99 0.06 0 | 1.05 0.06 4 | 1.11 0.06 7 | 1.17 0.06 12 | 1.23 0.06 16 | 1.29 0.45 19 1.1",
		{ filter = { "Lowpass12dB", 1800 } }
	),
	ring(91, 1.29, 0.4, 0.35),
}

-- Two needles click, a thread runs round like a spinning wheel; at the end she pulls it tight.
local function knitting(...: any): any
	return {
		line("sine", 7.2, 0.35, "0.32 0 | 0.36 1 | 1.2 1 | 1.24 0", { shake = { 12.5, 1 } }),
		notes(
			"pipe",
			67,
			0.65,
			"0.36 0.1 0 | 0.48 0.1 5 | 0.6 0.1 9 | 0.71 0.09 5 | 0.81 0.09 0 | 0.91 0.08 5 | 1 0.08 9 | 1.09 0.08 12 | 1.18 0.1 9",
			{ filter = { "Lowpass12dB", 1500 } }
		),
		...,
	}
end
Jokes["trick.silklet"] =
	knitting(line("sine", 72, 0.6, "1.32 0 0 | 1.35 1 3 | 1.46 0.7 19 | 1.5 0 24"), ring(96, 1.48, 0.6, 0.28))
Jokes["trick.silklet"].baby = knitting( -- all in knots
	line(
		"reed",
		50,
		0.9,
		"1.35 0 5 1600 | 1.37 1 0 1600 | 1.6 0.6 -1 900 | 1.95 0 -2 500",
		{ vibrato = { 1.8, 12, 0 } }
	),
	bar(1.5, 1.35, 0.7, 0.04)
)

-- One white note goes in. Many come out.
Jokes["trick.prismite"] = {
	line("sine", 84, 0.5, "0.46 0 0 | 0.56 0.8 0 | 0.71 1 0 | 0.75 0 0"),
	ring(108, 0.72, 0.4, 0.12),
	line(
		"sine",
		84,
		0.55,
		"0.72 0 0 | 0.75 1 0 | 0.95 0.9 -8 | 1.3 0.6 -8 | 1.85 0 -8",
		{ shake = { 6, 0.4 } }
	),
	line(
		"sine",
		84,
		0.5,
		"0.72 0 0 | 0.75 1 0 | 0.95 0.9 -5 | 1.3 0.6 -5 | 1.85 0 -5",
		{ shake = { 7.3, 0.4 } }
	),
	line(
		"sine",
		84,
		0.45,
		"0.72 0 0 | 0.75 1 0 | 0.95 0.9 7 | 1.3 0.6 7 | 1.85 0 7",
		{ shake = { 8.7, 0.4 } }
	),
}

-- Beep. The light goes there and back again, and out of the slot comes "hoo-hoo", twice the same.
Jokes["trick.aurowl"] = {
	bar(93, 0.3, 0.7, 0.07),
	line(
		"reed",
		45,
		0.7,
		"0.4 0 0 900 | 0.46 0.8 0 1000 | 0.68 0.9 9 1900 | 0.74 0.4 9 1500 | 1.02 0.9 0 1000 | 1.08 0 0 800",
		{
			filter = { "Bandpass", 1300, 1.2 },
		}
	),
	notes("pipe", 62, 1.1, "0.98 0.09 0 0.8 | 1.1 0.2 0 1 -2 | 1.44 0.09 0 0.6 | 1.56 0.2 0 0.75 -2", {
		filter = { "Lowpass12dB", 900 },
	}),
	line(
		"hiss",
		0.9,
		0.6,
		"0.72 0 0 3000 | 0.76 1 0 3800 | 0.84 0 0 3000 | 0.94 0 0 3000 | 0.98 1 0 4200 | 1.06 0 0 3000 | 1.16 0 0 3000 | 1.2 0.9 0 4600 | 1.28 0 0 3000"
	),
	baby = {
		bar(93, 0.3, 0.7, 0.07),
		line(
			"reed",
			45,
			0.7,
			"0.4 0 0 900 | 0.46 0.8 0 1000 | 0.68 0.9 9 1900 | 0.72 0 9 1500",
			{ filter = { "Bandpass", 1300, 1.2 } }
		),
		line(
			"reed",
			36,
			1,
			"0.74 0 0 | 0.78 1 2 | 0.92 0.9 0 | 0.95 0 0 | 1 0 0 | 1.04 1 1 | 1.22 0.9 -3 | 1.25 0 -3",
			{
				shake = { 17, 1 },
				filter = { "Bandpass", 1700, 0.8 },
			}
		), -- krrk, krrk
		notes("nose", 81, 0.5, "1.4 0.09 0 | 1.52 0.3 -9", { filter = { "Bandpass", 1600, 0.8 } }), -- bip, boooh
	},
}

-- ─── Film City ───────────────────────────────────────────────────────────────────────

-- "Hel-LO?" ... "hel-lo" ... "hel-lo". A megaphone, a wall, and another wall behind it.
Jokes["trick.batterfly"] = {
	line("sine", 96, 0.25, "0.3 0 0 | 0.36 1 1 | 0.42 0 2"),
	line(
		"nose",
		72,
		1.2,
		"0.48 0 -3 900 | 0.51 0.7 0 1700 | 0.56 0.15 0 900 | 0.59 1 7 2600 | 0.7 0.9 5 2000 | 0.74 0 4 1000 | 0.8 0 -3 700 | 0.83 0.36 0 1100 | 0.88 0.08 0 700 | 0.91 0.5 7 1500 | 1.02 0.45 5 1200 | 1.06 0 4 700 | 1.16 0 -3 500 | 1.19 0.2 0 800 | 1.24 0.05 0 500 | 1.27 0.28 7 1000 | 1.38 0.24 5 800 | 1.44 0 4 500"
	),
	line(
		"reed",
		60,
		0.5,
		"0.48 0 -3 | 0.51 0.7 0 | 0.56 0.1 0 | 0.59 1 7 | 0.7 0.8 5 | 0.74 0 4",
		{ filter = { "Bandpass", 1500, 1.5 } }
	),
}

-- A door, a "booOOoo"; and then somebody's teeth. They are her own.
Jokes["trick.boolet"] = {
	line(
		"reed",
		38,
		0.7,
		"0.3 0 0 | 0.36 0.8 5 | 0.6 1 11 | 0.63 0 11",
		{ shake = { 16, 0.95 }, filter = { "Bandpass", 1500, 1.4 } }
	),
	line(
		"vowel",
		64,
		1.2,
		"0.65 0 -5 800 | 0.72 1 0 1200 | 0.88 0.9 7 2000 | 1.06 0.7 3 1400 | 1.14 0 0 800",
		{ vibrato = { 0.9, 7, 0.05 } }
	),
	line("sine", 5.2, 0.4, "1.2 0 | 1.23 1 | 1.62 0.9 -1 | 1.7 0 -1", { shake = { 15, 1 } }),
	line("nose", 81, 0.5, "1.16 0 0 1800 | 1.19 1 7 2800 | 1.27 0 12 2400"),
}

-- Everybody knows how that goes: a whistle from above, CLANG, and she unfolds like an accordion.
Jokes["trick.wyrmlet"] = {
	line("sine", 72, 0.55, "0.3 0 19 | 0.36 0.6 18 | 0.7 0.9 8 | 0.9 1 -2 | 0.92 0 -3"),
	ring(2.72, 0.92, 1, 0.3),
	ring(7.47, 0.92, 0.7, 0.16),
	snap(0.92, 1.1, 1.2, 1500),
	thump(0.92, 1.2, 0.7),
	line(
		"horn",
		48,
		0.9,
		"1.44 0 0 700 | 1.52 1 4 1200 | 1.62 0.6 2 900 | 1.74 1 12 2000 | 1.88 0 16 2200",
		{ twin = { 0.2, 0.7 } }
	),
}

-- Two snaps of the fingers and a bass that is far too cool to look. Then the glasses gleam.
Jokes["trick.eclipsette"] = {
	notes(
		"horn",
		36,
		1.3,
		"0.32 0.12 0 | 0.5 0.08 0 0.8 | 0.62 0.12 3 | 0.8 0.14 5 | 1.02 0.5 0 1.1 7",
		{ filter = { "Lowpass12dB", 1100 } }
	),
	{ sample = "crack", gain = 1.5, pitch = 2, long = 0.03, delay = 0.5, filter = { "Bandpass", 2600, 1.2 } },
	{
		sample = "crack",
		gain = 1.5,
		pitch = 2,
		long = 0.03,
		delay = 0.86,
		filter = { "Bandpass", 2600, 1.2 },
	},
	line("sine", 96, 0.35, "1.03 0 -5 | 1.08 1 0 | 1.2 0.8 3 | 1.6 0 3", { shake = { 14, 0.5 } }),
	ring(103, 1.06, 0.3, 0.25),
}

-- ─── Fluff Peaks ─────────────────────────────────────────────────────────────────────

-- Fff, fff, fff: with every puff the balloon is a third higher. Then the burner, and up.
local function puffing(...: any): any
	return {
		line(
			"hiss",
			0.75,
			1,
			"0.33 0 0 1400 | 0.38 1 0 1900 | 0.52 0 0 900 | 0.6 0 0 1500 | 0.65 1 0 2100 | 0.79 0 0 1000 | 0.87 0 0 1600 | 0.92 1 0 2300 | 1.06 0 0 1100"
		),
		line(
			"horn",
			48,
			0.8,
			"0.36 0 0 700 | 0.44 0.8 4 900 | 0.56 0.1 4 600 | 0.63 0 4 700 | 0.71 0.9 7 1100 | 0.83 0.1 7 700 | 0.9 0 7 800 | 0.98 1 12 1400 | 1.1 0 12 900"
		),
		...,
	}
end
Jokes["trick.cindlet"] = puffing(
	line(
		"hiss",
		0.6,
		1.1,
		"1.15 0 0 600 | 1.22 1 0 1300 | 1.45 0.7 0 1000 | 1.7 0 0 600",
		{ shake = { 16, 0.3 } }
	),
	line(
		"horn",
		60,
		0.6,
		"1.17 0 0 1200 | 1.3 1 7 1800 | 1.6 0.7 12 1800 | 1.95 0 14 1200",
		{ twin = { 7.02, 0.5 } }
	)
)
Jokes["trick.cindlet"].baby = puffing( -- it got away: once round the sky and gone
	line(
		"nose",
		72,
		1,
		"1.15 0 0 1800 | 1.18 1 9 2600 | 1.3 1 0 1700 | 1.42 1 11 2700 | 1.55 0.9 1 1600 | 1.67 0.7 9 2300 | 1.82 0.5 -3 1300 | 1.98 0 -10 700",
		{ shake = { 24, 0.85 } }
	)
)

-- Crunch, crunch, a snowball grows; she cannot let go: WUMP. And off with the snow: brrrrr.
Jokes["trick.yetikit"] = {
	line(
		"hiss",
		0.72,
		1.1,
		"0.32 0 0 3200 | 0.36 0.7 0 3200 | 0.44 0.05 0 2600 | 0.52 0.8 0 2500 | 0.62 0.05 0 2000 | 0.7 0.9 0 1900 | 0.82 0.05 0 1500 | 0.9 1 0 1400 | 1.04 0 0 1000"
	),
	thump(1.18, 1.3, 0.55),
	deep(1.18, 0.4, 1.4, 0.3),
	line("hiss", 0.6, 1.5, "1.18 0 0 1000 | 1.22 1 0 1500 | 1.5 0 0 700"),
	line(
		"horn",
		55,
		1,
		"1.52 0 0 1600 | 1.58 1 2 2200 | 1.85 0.8 0 1600 | 2 0 -3 900",
		{ shake = { 18, 1 } }
	),
}

-- A merry little tune, and right in the middle of it everything is ice. Only her eyes: tink. Tonk. Tink.
Jokes["trick.frostfly"] = {
	notes(
		"pipe",
		79,
		0.7,
		"0.3 0.09 0 | 0.4 0.09 5 | 0.5 0.09 9 | 0.6 0.06 5",
		{ filter = { "Lowpass12dB", 2200 } }
	),
	line(
		"hiss",
		1.2,
		1.1,
		"0.65 0 0 6000 | 0.67 1 0 5200 | 0.75 0.4 0 6800 | 0.92 0 0 7600",
		{ shake = { 29, 0.6 } }
	),
	notes("sine", 91, 0.55, "0.98 0.14 5 | 1.22 0.14 0 | 1.46 0.12 5"),
	snap(1.6, 0.9, 1.9, 2500),
	line(
		"sine",
		103,
		0.25,
		"1.6 0 5 | 1.62 1 5 | 1.72 0.6 0 | 1.82 0.6 -3 | 2.05 0 -5",
		{ shake = { 17, 0.9 } }
	),
}

-- The lens comes nearer and the same thing gets larger: ting, tang, TONNNG. It is an eye. Blink, blink.
Jokes["trick.floelet"] = {
	ring(96, 0.4, 0.3, 0.12),
	ring(84, 0.6, 0.55, 0.2),
	ring(72, 0.84, 1, 0.42, { shake = { 5.5, 0.45 } }),
	ring(3.02, 0.84, 0.35, 0.3, { shake = { 5.5, 0.45 } }),
	plop(76, 1.3, 1, 10, 0.07),
	plop(81, 1.46, 1, 10, 0.07),
}

-- ─── Moon ────────────────────────────────────────────────────────────────────────────

-- Tongue out, tongue in, tongue out, tongue in; and the toad says what a toad says.
Jokes["trick.gravitoad"] = {
	line(
		"sine",
		67,
		0.6,
		"0.32 0 0 | 0.42 0.9 17 | 0.5 0.2 5 | 0.56 0 0 | 0.68 0 0 | 0.78 0.9 19 | 0.86 0.2 5 | 0.92 0 0 | 1.04 0 0 | 1.14 1 21 | 1.22 0.2 5 | 1.28 0 0"
	),
	line(
		"reed",
		45,
		1.3,
		"1.42 0 0 700 | 1.47 0.9 2 1500 | 1.56 0.1 0 700 | 1.6 0.1 5 900 | 1.66 1 9 2200 | 1.8 0 7 1200",
		{ shake = { 22, 0.85 } }
	),
}

-- A salt shaker full of stars, tss-tss-tss, a pinch too much; and they all fall down the glockenspiel.
Jokes["trick.twinklet"] = {
	line(
		"hiss",
		1.0,
		0.8,
		"0.3 0 | 0.34 1 | 1.05 1 | 1.12 0",
		{ shake = { 8.3, 1 }, filter = { "Highpass12dB", 6000 } }
	),
	puff(1.25, 1.1, 1.5, 0.25, 2500),
	notes(
		"sine",
		96,
		0.6,
		"1.28 0.08 7 | 1.36 0.08 4 | 1.43 0.08 9 | 1.51 0.09 0 | 1.6 0.09 4 | 1.7 0.1 -3 | 1.82 0.11 0 | 1.95 0.25 -5"
	),
	ring(103, 1.27, 0.3, 0.3),
}

-- Hips, hips, hips to a guitar from Hawaii; and off it flies.
local function hula(...: any): any
	return {
		notes("horn", 60, 0.9, "0.32 0.26 4 1 -4 | 0.6 0.26 7 1 -3 | 0.88 0.3 4 1 3", {
			filter = { "Lowpass12dB", 1500 },
			vibrato = { 0.4, 6, 0 },
			twin = { 5, 0.6 },
		}),
		line(
			"hiss",
			0.8,
			0.5,
			"0.3 0.6 | 1.1 0.8 | 1.18 0",
			{ shake = { 4.8, 1 }, filter = { "Bandpass", 3800, 0.8 } }
		),
		...,
	}
end
Jokes["trick.orbiton"] = hula(
	line(
		"wind",
		2.4,
		0.9,
		"1.2 0 0 1000 | 1.26 1 0 2600 | 1.33 0.4 0 1400 | 1.4 0.9 0 3200 | 1.47 0.35 0 1800 | 1.54 0.6 0 3800 | 1.72 0 0 4200"
	)
)
Jokes["trick.orbiton"].baby = hula( -- it slides down and spins on the floor like a coin
	line(
		"sine",
		3.1,
		0.5,
		"1.08 0 7 | 1.2 0.5 0 | 1.24 1 0 | 1.7 0.6 -2 | 1.95 0 -3",
		{ shake = { 13, 0.9 } }
	),
	thump(1.95, 0.5, 1.8)
)

-- Snip, snip, snip. The paper unfolds, and it is a choir.
local function paper(...: any): any
	return {
		line(
			"hiss",
			1.05,
			1,
			"0.32 0 0 6500 | 0.35 1 0 5000 | 0.4 0 0 6500 | 0.46 0 0 6500 | 0.49 1 0 5000 | 0.54 0 0 6500 | 0.6 0 0 6500 | 0.63 1 0 5000 | 0.68 0 0 6500 | 0.76 0 0 1800 | 0.9 0.7 0 3200 | 1.02 0 0 3800"
		),
		...,
	}
end
Jokes["trick.dawnling"] = paper(
	notes(
		"vowel",
		72,
		0.9,
		"1.05 0.2 0 0.8 | 1.27 0.2 4 0.9 | 1.49 0.6 7 1",
		{ filter = { "Lowpass12dB", 2200 }, vibrato = { 0.25, 5.5, 0.4 } }
	),
	notes(
		"vowel",
		72,
		0.7,
		"1.27 0.2 0 0.9 | 1.49 0.6 4 1",
		{ filter = { "Lowpass12dB", 2000 }, vibrato = { 0.25, 5, 0.2 } }
	),
	notes("vowel", 72, 0.6, "1.49 0.6 0 1", { filter = { "Lowpass12dB", 1600 }, twin = { -12, 0.6 } })
)
Jokes["trick.dawnling"].baby = paper( -- it tore
	notes("vowel", 72, 0.9, "1.05 0.2 0 0.8", { filter = { "Lowpass12dB", 2200 } }),
	line(
		"hiss",
		1.2,
		1.2,
		"1.29 0 0 1800 | 1.31 1 0 2600 | 1.4 0.8 0 4200 | 1.44 0 0 4600",
		{ shake = { 27, 0.5 } }
	),
	line("vowel", 67, 0.8, "1.55 0 2 1400 | 1.6 1 0 1600 | 1.72 0.7 -2 900 | 1.95 0 -7 500")
)

-- ─── The finales ─────────────────────────────────────────────────────────────────────

-- Lightning into the pan: it sizzles, one pops, two pop, and then the lid is no use any more.
Jokes["finale.popcorn"] = {
	snap(0.3, 0.8, 1.3),
	line(
		"hiss",
		0.85,
		0.7,
		"0.32 0 | 0.4 0.5 | 1.2 1 | 1.45 0",
		{ shake = { 28, 0.6 }, filter = { "Highpass12dB", 5000 } }
	),
	notes(
		"sine",
		72,
		1,
		"0.69 0.06 7 0.8 -9 | 0.83 0.06 12 0.85 -9 | 0.97 0.06 9 0.9 -9 | 1.11 0.06 16 1 -9 | 1.25 0.05 7 1 -9 | 1.31 0.05 14 1 -9 | 1.37 0.05 9 1 -9 | 1.43 0.05 19 1 -9 | 1.5 0.05 12 0.9 -9 | 1.58 0.06 7 0.8 -9 | 1.7 0.06 16 0.7 -9 | 1.9 0.07 9 0.6 -9"
	),
	line("sine", 2.9, 0.5, "1.25 0 0 | 1.28 1 4 | 1.52 0.9 7 | 1.7 0 4", { shake = { 19, 1 } }),
	ring(3.6, 1.25, 0.6, 0.2), -- the lid
}

-- A ball as large as a moon rolls for ever; ten clouds fall over; somebody says "Ohhh".
Jokes["finale.strike"] = {
	line("rumble", 0.95, 1.4, "0.42 0 | 0.6 0.5 | 1.12 1 | 1.15 0", { shake = { 11, 0.6 } }),
	snap(1.15, 1.2, 0.7, 500),
	line(
		"sine",
		1.9,
		0.9,
		"1.15 1 5 | 1.24 0.9 -2 | 1.4 0.8 4 | 1.62 0.4 -4 | 1.85 0 2",
		{ shake = { 14, 1 } }
	),
	bar(1.05, 1.16, 1.3, 0.06),
	line(
		"vowel",
		60,
		1.1,
		"1.38 0 -5 700 | 1.52 0.9 0 1300 | 1.85 1 4 1800 | 2.25 0 0 800",
		{ twin = { 6.97, 0.7 } }
	),
}

-- The tub fills, and the duck has a word to say. Twice.
Jokes["finale.bath"] = {
	line("water", 0.9, 1.2, "0.1 0 0 700 | 0.3 0.8 0 900 | 0.75 0.9 0 1700 | 1.2 0.3 0 2100 | 1.3 0 0 2000"),
	line(
		"nose",
		76,
		1,
		"0.75 0 0 1500 | 0.79 1 7 3000 | 0.9 0.2 2 1600 | 0.93 0.8 5 2400 | 1.02 0 -3 1200 | 1.3 0 5 1500 | 1.33 1 12 3400 | 1.44 0.2 7 1800 | 1.47 0.9 10 2800 | 1.58 0 2 1200"
	),
	{ sample = "splash", gain = 0.8, pitch = 1, delay = 1.28, long = 0.5, release = 0.5 },
	notes(
		"sine",
		72,
		0.6,
		"1.62 0.09 0 1 -7 | 1.76 0.08 7 0.9 -7 | 1.88 0.08 4 0.8 -7 | 2.02 0.08 12 0.7 -7 | 2.15 0.08 9 0.5 -7"
	),
}

-- Four bars of 1977 in one second and a half: octaves in the bass, hats between, and piu, piu.
Jokes["finale.disco"] = {
	notes(
		"reed",
		36,
		1.2,
		"0.6 0.1 0 | 0.725 0.08 12 | 0.85 0.1 0 | 0.975 0.08 12 | 1.1 0.1 5 | 1.225 0.08 17 | 1.35 0.1 7 | 1.475 0.08 19 | 1.6 0.4 0 1.1",
		{ filter = { "Lowpass12dB", 1300 } }
	),
	line(
		"hiss",
		0.95,
		0.6,
		"0.62 0.8 | 1.58 1 | 1.62 0",
		{ shake = { 8, 1 }, filter = { "Highpass12dB", 7000 } }
	),
	line("sine", 67, 0.7, "1.22 0 24 | 1.24 1 24 | 1.36 0.3 0 | 1.4 0 24 | 1.42 1 24 | 1.56 0 0"),
	notes(
		"horn",
		72,
		0.7,
		"0.85 0.07 0 | 1.1 0.07 5 | 1.6 0.35 0 1.2",
		{ twin = { 7.02, 0.7 }, filter = { "Lowpass12dB", 2600 } }
	),
	thump(0.6, 0.8, 0.8),
	thump(1.6, 1, 0.8),
}

-- Small feet run together, three, two, one: click, and the flash whines up again. "Cheeese!"
Jokes["finale.cheese"] = {
	line("sine", 3.1, 0.5, "0.1 0 0 | 0.14 1 0 | 0.6 0.9 5 | 0.68 0 5", { shake = { 14, 1 } }),
	notes("sine", 88, 0.5, "0.76 0.07 0 | 0.94 0.07 0 | 1.12 0.07 0"),
	bar(3.1, 1.3, 0.9, 0.02),
	snap(1.34, 0.9, 2.2, 2500),
	line(
		"nose",
		76,
		1,
		"1.36 0 -3 1500 | 1.42 1 0 3400 | 1.8 0.9 0 3600 | 2 0 3 2400",
		{ twin = { -8.95, 0.8 }, vibrato = { 0.3, 7, 0 } }
	),
	line("sine", 91, 0.15, "1.4 0 0 | 1.6 0.8 7 | 2.2 0 17"),
}

-- It ate a sun. Munch, gulp, a belly like a thunderstorm; and it comes back up, as large as a galaxy.
Jokes["finale.burp"] = {
	line(
		"hiss",
		0.8,
		1,
		"0.32 0 0 1500 | 0.36 1 0 2200 | 0.44 0 0 1000 | 0.5 0 0 1500 | 0.54 1 0 2000 | 0.62 0 0 900 | 0.66 0 0 1300 | 0.7 1 0 1800 | 0.78 0 0 800"
	),
	line("sine", 57, 1.2, "0.8 0 9 | 0.84 1 -2 | 0.93 0 7"),
	{
		sample = "rumble",
		gain = 0.35,
		pitch = 0.9,
		delay = 0.92,
		long = 0.38,
		release = 0.05,
		attack = 0.2,
		shake = { 6, 0.9 },
	},
	line(
		"vowel",
		50,
		1.7,
		"1.35 0 0 600 | 1.42 1 5 2600 | 1.6 1 2 1900 | 1.75 0.9 4 2300 | 2 0.7 -3 1300 | 2.2 0 -9 600",
		{ shake = { 20, 0.7 }, twin = { 0.3, 0.7 }, filter = { "Bandpass", 600, 0.7 } }
	),
	line(
		"reed",
		38,
		0.7,
		"1.36 0 0 | 1.42 1 5 | 1.7 0.9 3 | 2.05 0 -6",
		{ shake = { 20, 0.8 }, filter = { "Bandpass", 1300, 0.8 } }
	),
	notes("sine", 96, 0.3, "1.7 0.1 4 | 1.84 0.1 0 | 1.98 0.1 -5 | 2.12 0.14 -8"),
}

-- An anvil falls on a pillow. Pff. The pillow thinks about it. BOINGGG.
Jokes["finale.boing"] = {
	line("sine", 67, 0.45, "0.05 0 19 | 0.12 0.6 17 | 0.53 1 0 | 0.55 0 0"),
	line("hiss", 0.5, 1.3, "0.55 0 0 800 | 0.59 1 0 1400 | 0.8 0 0 600"),
	line(
		"reed",
		48,
		1.3,
		"1.28 0 -5 700 | 1.32 1 0 3000 | 1.5 0.9 5 1900 | 1.75 0.7 9 1500 | 2.15 0 14 900",
		{ vibrato = { 3.5, 13, 0 } }
	),
	line("sine", 60, 0.6, "1.32 0 0 | 1.4 0.8 5 | 1.9 0.6 24 | 2.2 0 31"),
	thump(1.3, 1, 0.8),
}

-- Something heavy bites: the reel screams, the line sings higher and higher, and out it comes, wet and round.
Jokes["finale.catch"] = {
	line("sine", 4.2, 0.35, "0.6 0 0 | 0.62 1 0 | 1.14 1 4 | 1.18 0 4", { shake = { 18, 1 } }),
	line(
		"reed",
		55,
		0.6,
		"0.6 0 0 | 0.7 0.7 2 | 1.05 1 12 | 1.17 1 15 | 1.2 0 15",
		{ vibrato = { 0.8, 11, 0 }, filter = { "Bandpass", 1500, 1.3 } }
	),
	plop(48, 1.2, 1.3, 24, 0.14),
	line(
		"hiss",
		0.6,
		1,
		"1.21 0 0 2600 | 1.23 1 0 2200 | 1.31 0 0 1600 | 1.48 0 0 2600 | 1.5 0.8 0 2200 | 1.58 0 0 1600 | 1.72 0 0 2600 | 1.74 0.6 0 2200 | 1.82 0 0 1600"
	), -- its tail slaps
	notes(
		"horn",
		60,
		1,
		"1.4 0.1 0 | 1.52 0.1 4 | 1.64 0.1 7 | 1.76 0.4 12 1.1",
		{ twin = { 0.14, 0.7 }, filter = { "Lowpass12dB", 2400 } }
	),
}

-- A cloud with sunglasses hums to itself... ah... AH... and sneezes a thunderstorm.
Jokes["finale.storm"] = {
	notes(
		"vowel",
		48,
		1.1,
		"0.1 0.14 0 | 0.27 0.1 3 | 0.39 0.22 5 1 -2",
		{ filter = { "Lowpass12dB", 900 } }
	),
	line(
		"wind",
		1.2,
		1,
		"0.72 0 0 500 | 0.88 0.7 0 1100 | 0.92 0 0 600 | 0.96 0 0 700 | 1.2 1 0 2600 | 1.22 0 0 900"
	),
	line(
		"vowel",
		55,
		0.8,
		"0.74 0 0 700 | 0.88 0.7 5 1200 | 0.92 0 5 700 | 0.98 0 5 700 | 1.2 1 12 2000 | 1.22 0 12 900"
	),
	puff(1.27, 1.7, 0.9, 0.5, 700),
	snap(1.27, 1.4, 0.7, 500),
	{
		sample = "rumble",
		gain = 1.2,
		pitch = 0.65,
		delay = 1.28,
		long = 0.5,
		release = 0.6,
		shake = { 9, 0.5 },
	},
}

-- Wind goes up the stairs in circles, with a boot in it that knocks on every floor; and it lets go of the flowers.
Jokes["finale.tornado"] = {
	line(
		"wind",
		1.5,
		0.95,
		"0.12 0 0 400 | 0.3 0.7 0 1100 | 0.46 0.4 0 600 | 0.62 0.8 0 1500 | 0.76 0.5 0 850 | 0.9 0.9 0 2000 | 1.02 0.6 0 1200 | 1.14 1 0 2600 | 1.24 0.7 0 1700 | 1.34 1.1 0 3400 | 1.6 0 0 1500"
	),
	line(
		"pipe",
		57,
		0.5,
		"0.2 0 0 | 0.5 0.6 5 | 0.8 0.5 2 | 1.1 0.8 9 | 1.32 1 14 | 1.4 0 14",
		{ vibrato = { 1, 8, 0 }, filter = { "Lowpass12dB", 1500 } }
	),
	bar(1.2, 0.62, 0.7, 0.05),
	bar(1.35, 1, 0.8, 0.05),
	notes(
		"horn",
		72,
		0.8,
		"1.36 0.07 19 | 1.44 0.07 16 | 1.52 0.07 12 | 1.6 0.07 9 | 1.68 0.07 7 | 1.76 0.08 4 | 1.86 0.35 0",
		{ filter = { "Lowpass12dB", 2100 } }
	),
}

-- The machine whirrs, the organ of the fair plays, "mmmh", and one bite: krsch.
Jokes["finale.candy"] = {
	line(
		"reed",
		40,
		0.6,
		"0.15 0 0 | 0.4 0.8 7 | 1.1 0.8 7 | 1.35 0 -5",
		{ shake = { 26, 0.6 }, filter = { "Bandpass", 800, 1 } }
	),
	notes(
		"pipe",
		72,
		0.8,
		"0.25 0.12 0 | 0.42 0.08 7 0.7 | 0.54 0.08 7 0.7 | 0.68 0.12 2 | 0.85 0.08 7 0.7 | 0.97 0.08 7 0.7 | 1.11 0.16 0",
		{
			twin = { 12.06, 0.5 },
			filter = { "Lowpass12dB", 3000 },
		}
	),
	line(
		"vowel",
		60,
		1.2,
		"1.3 0 -3 350 | 1.38 1 0 500 | 1.52 1 4 600 | 1.68 0 0 400",
		{ vibrato = { 0.4, 6, 0 } }
	),
	line(
		"hiss",
		1.2,
		1.4,
		"1.75 0 0 3500 | 1.77 1 0 3800 | 1.84 0.5 0 4600 | 1.95 0 0 5200",
		{ shake = { 25, 0.7 } }
	),
	snap(1.75, 0.7, 1.4, 1800),
}

-- The sun sings in the bath, and you hear it through the wall; pop, and it sings for everybody.
Jokes["finale.sun"] = {
	line(
		"sine",
		72,
		0.9,
		"0.1 0 0 | 0.14 1 0 | 0.3 0.8 0 | 0.34 0.9 4 | 0.5 0.8 4 | 0.54 1 7 | 0.8 0.8 7 | 0.84 0.9 9 | 1 0.8 9 | 1.04 1 7 | 1.36 0.8 7 | 1.4 0 7",
		{ vibrato = { 0.8, 7, 0 }, filter = { "Lowpass12dB", 500 } }
	),
	plop(60, 1.4, 1.2, 19, 0.07),
	snap(1.4, 0.7, 1.4),
	notes(
		"horn",
		72,
		1,
		"1.46 0.12 7 | 1.6 0.12 9 | 1.74 0.44 12 1.1",
		{ twin = { 0.12, 0.7 }, filter = { "Lowpass12dB", 3200 } }
	),
	notes("horn", 60, 0.7, "1.46 0.12 0 | 1.74 0.44 4", { filter = { "Lowpass12dB", 2000 } }),
	ring(96, 1.74, 0.4, 0.24),
}

-- Written by audio/studio/jokes.py --shelf: what brings each to its place on the shelf of loudness.
local LOUD: { [string]: number } = {
	["finale.bath"] = 1.09,
	["finale.boing"] = 1.54,
	["finale.burp"] = 3.09,
	["finale.candy"] = 1.62,
	["finale.catch"] = 2.11,
	["finale.cheese"] = 1.06,
	["finale.disco"] = 1.48,
	["finale.popcorn"] = 2.16,
	["finale.storm"] = 0.544,
	["finale.strike"] = 0.875,
	["finale.sun"] = 1.43,
	["finale.tornado"] = 2.43,
	["trick.aurowl"] = 2.02,
	["trick.aurowl/baby"] = 2.64,
	["trick.batterfly"] = 1.58,
	["trick.boolet"] = 1.26,
	["trick.brassling"] = 1.44,
	["trick.bubblin"] = 1.15,
	["trick.bubblin/baby"] = 1.13,
	["trick.budling"] = 0.699,
	["trick.castlet"] = 1.44,
	["trick.castlet/baby"] = 1.4,
	["trick.cindlet"] = 1.25,
	["trick.cindlet/baby"] = 1.84,
	["trick.cometkit"] = 1.43,
	["trick.dawnling"] = 1.29,
	["trick.dawnling/baby"] = 1.45,
	["trick.drizzlet"] = 1.61,
	["trick.drizzlet/baby"] = 2.23,
	["trick.eclipsette"] = 1.55,
	["trick.floelet"] = 2.2,
	["trick.frostfly"] = 1.65,
	["trick.gravitoad"] = 3.62,
	["trick.gulperling"] = 2.12,
	["trick.inklet"] = 1.39,
	["trick.jellow"] = 1.49,
	["trick.jellow/baby"] = 1.69,
	["trick.lanternling"] = 1.15,
	["trick.lodebug"] = 1.39,
	["trick.mochibun"] = 2.53,
	["trick.mochibun/baby"] = 1.27,
	["trick.mossbun"] = 2.13,
	["trick.mudpuff"] = 1.68,
	["trick.mudpuff/baby"] = 1.92,
	["trick.nullkit"] = 1.5,
	["trick.orbiton"] = 1.88,
	["trick.orbiton/baby"] = 1.88,
	["trick.pebblet"] = 0.833,
	["trick.pebblet/baby"] = 1.79,
	["trick.pengling"] = 1.98,
	["trick.prismite"] = 1.47,
	["trick.scarabit"] = 1.43,
	["trick.scarabit/baby"] = 1.44,
	["trick.silklet"] = 1.93,
	["trick.silklet/baby"] = 1.58,
	["trick.staticat"] = 1.21,
	["trick.staticat/baby"] = 1.68,
	["trick.tempestray"] = 0.697,
	["trick.tempestray/baby"] = 2.14,
	["trick.tinselkit"] = 0.916,
	["trick.twinklet"] = 0.987,
	["trick.wyrmlet"] = 0.937,
	["trick.yetikit"] = 0.91,
}

for name, loud in LOUD do
	local joke, baby = string.match(name, "^([^/]+)(.*)$")
	local sound = Jokes[joke :: string]
	if baby ~= "" then
		sound = sound.baby
	end
	sound.loud = loud
end

-- The song steps back a little while she plays her joke, more for the two of them.
for name, joke in Jokes do
	joke.duck = if string.sub(name, 1, 7) == "finale." then { 0.5, 2 } else { 0.65, 1.6 }
end

return Jokes
