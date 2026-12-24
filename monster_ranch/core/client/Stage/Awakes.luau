--# selene: allow(mixed_table)
--[[
	Awakes: what one hears when the hero awakes (systems/hero_fx/src/shared/Wear/awakening). Rows of Sounds.luau, like
	Jokes.luau, written with Phrase.luau. NOBODY HAS HEARD THEM YET.

	  ["rise.<id>"]     one second in which it gathers: played at BORN - 1
	  ["awake.<id>"]    the hit and its few notes: played at BORN, and alone in the short versions
	  LOUD, at the end  written by audio/studio/jokes.py awakes --shelf

	Each tells who stands behind her: a choir of birds, a sock dragon, a cat as large as a house. No two begin alike.
]]

local Phrase = require(script.Parent.Phrase)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local puff, snap, thump, deep = Phrase.puff, Phrase.snap, Phrase.thump, Phrase.deep

local Awakes: { [string]: any } = {}

-- Make a Wish: all kittens draw breath. The candle does not go out: FOOM, and somebody has a party horn.
Awakes["rise.surge"] = {
	line("hiss", 0.7, 0.9, "0 0 0 700 | 0.5 0.4 0 1500 | 0.92 1 0 4200 | 0.96 0 0 4500"),
	line("sine", 72, 0.5, "0.2 0 0 | 0.6 0.5 5 | 0.93 1 14 | 0.96 0 14", { vibrato = { 0.6, 14, 0 } }),
}
Awakes["awake.surge"] = {
	big = true,
	line(
		"hiss",
		0.6,
		1.6,
		"0 0 0 900 | 0.04 1 0 3000 | 0.2 0.6 0 1900 | 0.42 0 0 900",
		{ shake = { 15, 0.3 } }
	),
	deep(0, 0.8, 1.2, 0.25),
	-- a small tune for a birthday, on bells
	notes(
		"sine",
		84,
		1.1,
		"0.4 0.09 -5 | 0.5 0.09 -5 | 0.62 0.18 0 | 0.82 0.18 4 | 1.02 0.4 7 1.1",
		{ twin = { 12, 0.5 } }
	),
	line(
		"nose",
		72,
		1.1,
		"1.02 0 0 1500 | 1.07 1 4 2900 | 1.4 0.9 5 2900 | 1.52 0 0 1200",
		{ shake = { 28, 0.8 } }
	),
}

-- The King Wakes: the largest purr there is; then a low bell, a slow king's step, and a crown that is too large.
Awakes["rise.shadowking"] = {
	line(
		"reed",
		45,
		1.2,
		"0 0 0 900 | 0.5 0.5 2 1500 | 0.95 1 5 2800 | 1 0 5 2800",
		{ shake = { 24, 0.85 } }
	),
	line("vowel", 57, 0.7, "0.1 0 0 900 | 0.9 0.8 7 1900 | 1 0 7 1500"),
}
Awakes["awake.shadowking"] = {
	big = true,
	deep(0, 0.6, 1.2, 0.4),
	ring(72, 0, 1.1, 0.8, { twin = { 14.3, 0.5 } }),
	notes("horn", 60, 1.2, "0.02 0.32 0 | 0.4 0.32 -2 | 0.78 0.8 0 1.1", {
		twin = { 7.02, 0.8 },
		filter = { "Lowpass12dB", 2800 },
	}),
	notes(
		"vowel",
		72,
		0.9,
		"0.02 0.32 3 | 0.4 0.32 2 | 0.78 0.8 4 1.1",
		{ filter = { "Lowpass12dB", 2600 } }
	),
	line("sine", 3.3, 0.45, "1.2 0 | 1.21 1 | 1.55 0", { shake = { 13, 1 } }),
}

-- All Systems Purr: it powers up, three lamps, and a machine the size of a mountain stands on its feet.
Awakes["rise.cometunit"] = {
	line(
		"horn",
		36,
		0.8,
		"0 0 0 500 | 0.5 0.7 9 1200 | 0.96 1 24 3000 | 1 0 24 3000",
		{ shake = { 30, 0.5 } }
	),
	notes("sine", 88, 0.6, "0.18 0.08 0 | 0.46 0.08 0 | 0.74 0.2 5"),
}
Awakes["awake.cometunit"] = {
	big = true,
	-- three steps of a giant, and only then it says good morning
	bar(1.1, 0, 1.2, 0.06),
	bar(1, 0.3, 1.2, 0.06),
	line(
		"rumble",
		1.9,
		1,
		"0 0 | 0.02 1 | 0.16 0.1 | 0.3 0.1 | 0.32 1 | 0.46 0.1 | 0.62 0.1 | 0.64 1 | 0.9 0"
	),
	ring(55, 0.62, 1.1, 0.35, { twin = { 6.3, 0.7 } }),
	line(
		"reed",
		72,
		1,
		"0.98 0 0 1500 | 1 1 0 3000 | 1.1 1 0 3000 | 1.12 0 0 3000 | 1.16 0 7 3000 | 1.18 1 7 3400 | 1.58 0.9 7 3400 | 1.62 0 7 1500",
		{
			twin = { 12, 0.5 },
		}
	),
	line("horn", 60, 0.5, "1.62 0 0 1500 | 1.66 1 7 2600 | 1.86 0 -5 900", { shake = { 26, 0.6 } }), -- a joint settles
}

-- Choir Practice: they draw breath; with every chord a pair of wings, and at the third the sun is up.
Awakes["rise.sixwings"] = {
	line("hiss", 0.8, 0.5, "0 0 0 900 | 0.24 1 0 2400 | 0.28 0 0 1200"),
	notes(
		"vowel",
		60,
		1,
		"0.3 0.32 0 0.8 | 0.64 0.36 5 1",
		{ filter = { "Lowpass12dB", 1700 }, twin = { 4, 0.8 } }
	),
}
Awakes["awake.sixwings"] = {
	big = true,
	notes("vowel", 67, 1.3, "0 1.5 0 1.1", {
		filter = { "Lowpass12dB", 3000 },
		twin = { 5, 0.9 },
		vibrato = { 0.25, 5.5, 0.3 },
	}),
	notes("vowel", 76, 1, "0 1.5 0 1", { filter = { "Lowpass12dB", 3400 }, vibrato = { 0.3, 5, 0.2 } }),
	notes("horn", 48, 0.9, "0 1.4 0", { filter = { "Lowpass12dB", 1500 } }),
	ring(84, 0, 0.7, 0.6, { twin = { 7.02, 0.6 } }),
	puff(0, 0.9, 1.1, 0.7, 2500),
}

-- Thousand Folds: paper that trembles; one stroke of a wing as wide as a street, and a flute goes up with it.
Awakes["rise.paperwind"] = {
	-- it holds its breath; then all its folds tremble
	line(
		"hiss",
		0.75,
		0.9,
		"0.5 0 0 1500 | 0.6 0.4 0 1900 | 0.96 1 0 2700 | 1 0 0 2700",
		{ shake = { 17, 1 } }
	),
	line("pipe", 60, 0.5, "0.5 0 0 900 | 0.95 1 2 1900 | 1 0 2 1900"),
}
Awakes["awake.paperwind"] = {
	big = true,
	line(
		"wind",
		1,
		1.4,
		"0 0 0 500 | 0.12 1 0 1900 | 0.42 0.1 0 600 | 0.5 0.1 0 600 | 0.64 0.8 0 2300 | 1.1 0 0 700"
	),
	thump(0, 1.2, 0.7),
	notes(
		"vowel",
		72,
		1.2,
		"0.04 0.07 0 | 0.12 0.07 2 | 0.2 0.07 4 | 0.28 0.07 7 | 0.36 0.07 9 | 0.44 0.9 12 1.1",
		{
			filter = { "Lowpass12dB", 2600 },
			vibrato = { 0.3, 5.5, 0.6 },
		}
	),
	notes("pipe", 60, 0.7, "0.44 0.9 4", { twin = { 3, 0.8 }, filter = { "Lowpass12dB", 1500 } }),
}

-- The Other Sock: a breath as deep as a cave; a wall of fire; and he is so happy that he squeaks.
Awakes["rise.dragonlord"] = {
	-- he sobs once more, and then he draws breath
	line("hiss", 0.6, 1, "0.5 0 0 900 | 0.95 1 0 2500 | 1 0 0 2500", { shake = { 13, 0.5 } }),
	line(
		"vowel",
		57,
		1.4,
		"0.02 0 2 1300 | 0.08 0.7 5 2000 | 0.26 0 0 1200 | 0.5 0 -4 1100 | 0.95 1 6 3000 | 1 0 6 3000",
		{
			shake = { 21, 0.5 },
		}
	),
}
Awakes["awake.dragonlord"] = {
	big = true,
	-- the roar and the fire are one breath; what comes after it is a sob, and then joy
	line("hiss", 0.5, 2, "0 0 0 700 | 0.05 1 0 2400 | 0.5 1 0 2000 | 0.85 0 0 600", { shake = { 11, 0.3 } }),
	line(
		"vowel",
		48,
		2.2,
		"0 0 -4 900 | 0.08 1 5 2600 | 0.5 0.9 2 2000 | 0.88 0 -7 700",
		{ shake = { 27, 0.6 }, twin = { 0.4, 0.8 } }
	),
	line("vowel", 69, 1, "1 0 0 1400 | 1.04 1 3 2200 | 1.12 0.1 0 1400 | 1.18 0.9 5 2300 | 1.28 0.1 1 1400"),
	line("nose", 81, 1.1, "1.34 0 0 1900 | 1.38 1 5 3000 | 1.45 0.2 2 1900 | 1.49 1 9 3200 | 1.68 0 5 1900"),
}

-- Road of Gates: the wood of a theatre; then two drums, a lute, and five tails.
Awakes["rise.foxlantern"] = {
	-- two pieces of wood, quicker and quicker, as before a curtain
	notes(
		"sine",
		86,
		0.9,
		"0.05 0.025 0 0.4 | 0.3 0.025 0 0.5 | 0.5 0.025 0 0.6 | 0.65 0.025 0 0.75 | 0.76 0.025 0 0.85 | 0.84 0.025 0 0.95 | 0.9 0.025 0 1 | 0.95 0.025 0 1"
	),
	line("wind", 1.3, 0.6, "0 0 0 600 | 0.95 1 0 1900 | 1 0 0 1900"),
}
Awakes["awake.foxlantern"] = {
	big = true,
	deep(0, 0.5, 1.8, 0.2),
	line("sine", 0.75, 1.5, "0 1 9 | 0.05 1 0 | 0.2 0 0 | 0.29 1 9 | 0.34 1 0 | 0.5 0 0"),
	bar(1.4, 0, 0.8, 0.04),
	bar(1.4, 0.29, 0.8, 0.04),
	notes(
		"reed",
		69,
		1.4,
		"0.02 0.05 0 | 0.07 0.05 3 | 0.12 0.05 7 | 0.17 0.24 12 1.2 | 0.43 0.09 10 | 0.53 0.09 7 | 0.63 0.7 12 1",
		{
			filter = { "Bandpass", 1900, 0.6 },
		}
	),
	line(
		"vowel",
		81,
		1.2,
		"0.6 0 -2 2200 | 0.68 0.9 0 2600 | 1.2 1 0 2800 | 1.6 0 -3 1700",
		{ vibrato = { 0.7, 5.5, 0.15 } }
	),
}

-- One More Song: the whole hall, and then the dark; four strokes, and nobody stands still.
Awakes["rise.encore"] = {
	-- the hall swells and goes dark; one breath into the microphone
	line("vowel", 62, 1, "0 0 -5 900 | 0.5 1 2 2100 | 0.58 0 2 1500", { twin = { 4.9, 0.7 } }),
	line("hiss", 0.9, 0.7, "0.68 0 0 1300 | 0.92 1 0 3200 | 0.98 0 0 2400"),
}
Awakes["awake.encore"] = {
	big = true,
	line(
		"sine",
		0.2,
		2,
		"0 1 17 | 0.05 1 0 | 0.18 0 0 | 0.5 0 0 | 0.505 1 17 | 0.55 1 0 | 0.68 0 0 | 1 0 0 | 1.005 1 17 | 1.05 1 0 | 1.25 0 0"
	),
	notes(
		"horn",
		72,
		1.2,
		"0 0.2 0 1.1 | 0.25 0.1 0 | 0.375 0.1 2 | 0.5 0.2 4 1.1 | 0.75 0.2 2 | 1 0.6 7 1.2",
		{
			twin = { 0.15, 0.9 },
			filter = { "Lowpass12dB", 3600 },
		}
	),
	notes(
		"reed",
		48,
		0.8,
		"0 0.2 0 | 0.25 0.1 12 | 0.5 0.2 0 | 0.75 0.2 12 | 1 0.5 0",
		{ filter = { "Lowpass12dB", 1500 } }
	),
	line("hiss", 1.1, 0.8, "0.25 0 | 0.255 1 | 0.36 0 | 0.75 0 | 0.755 1 | 0.86 0 | 1 0 | 1.01 1 | 1.7 0", {
		filter = { "Highpass12dB", 5000 },
	}),
}

-- Giant for a Moment: steps, nearer and nearer; it roars, and the roar ends in a squeak, for it is a toy.
Awakes["rise.tinyterror"] = {
	line(
		"sine",
		0.3,
		1.5,
		"0 0.4 12 | 0.05 0.4 0 | 0.2 0 0 | 0.4 0 0 | 0.41 0.7 12 | 0.46 0.7 0 | 0.62 0 0 | 0.78 0 0 | 0.79 1 12 | 0.84 1 0 | 1 0 0"
	),
	bar(1, 0, 0.4, 0.05),
	bar(1, 0.41, 0.7, 0.05),
	bar(1, 0.79, 1.1, 0.05),
}
Awakes["awake.tinyterror"] = {
	big = true,
	line("reed", 43, 1.7, "0 0 -4 700 | 0.08 1 4 3200 | 0.4 1 1 2400 | 0.72 0.8 -5 1300 | 0.8 0 -9 700", {
		shake = { 31, 0.6 },
		twin = { 1.1, 0.8 },
	}),
	line("hiss", 0.6, 1.1, "0 0 0 900 | 0.08 1 0 2600 | 0.75 0 0 800"),
	line("nose", 84, 1, "0.86 0 0 2200 | 0.9 1 7 3400 | 1 0.2 1 1700 | 1.04 0.9 5 3000 | 1.2 0 0 1700"),
	notes(
		"reed",
		48,
		0.9,
		"1.22 0.12 0 | 1.36 0.4 5 1.1",
		{ filter = { "Lowpass12dB", 1500 }, twin = { 12, 0.5 } }
	),
}

-- Raid: they hum in the dark; and then all cats of the world say it at once.
Awakes["rise.streamcat"] = {
	-- the wall is full of eyes: one says mi, then three, then all
	notes(
		"nose",
		69,
		1.1,
		"0.05 0.09 0 0.4 | 0.3 0.09 0 0.5 | 0.5 0.08 3 0.7 | 0.66 0.07 5 0.8 | 0.79 0.06 7 0.9 | 0.9 0.08 12 1",
		{
			twin = { 3.9, 0.6 },
			filter = { "Bandpass", 1900, 0.7 },
		}
	),
	line("vowel", 57, 0.9, "0.4 0 0 900 | 0.95 1 5 2300 | 1 0 5 2300", { shake = { 24, 0.6 } }),
}
Awakes["awake.streamcat"] = {
	big = true,
	line(
		"nose",
		69,
		1.3,
		"0 0 -2 1100 | 0.1 1 3 2700 | 0.45 0.9 0 2200 | 0.8 0 -4 1000",
		{ twin = { 3.9, 0.8 } }
	),
	line(
		"nose",
		81,
		0.9,
		"0.12 0 -2 1500 | 0.2 1 3 3200 | 0.5 0.8 0 2600 | 0.78 0 -3 1300",
		{ twin = { -4.9, 0.7 } }
	),
	notes("sine", 84, 0.8, "0.02 0.1 0 | 0.13 0.1 4 | 0.24 0.1 7 | 0.35 0.7 12 1.1"),
	notes(
		"horn",
		60,
		0.9,
		"0.85 0.1 0 | 0.97 0.1 4 | 1.09 0.5 7 1.1",
		{ twin = { 5, 0.7 }, filter = { "Lowpass12dB", 2400 } }
	),
	thump(0, 1, 1),
}

-- Moon on a String: it carries her up like a cradle, and all its stars fall out, and it cannot stop giggling.
Awakes["rise.moonwitch"] = {
	-- after the giggle: it shakes, and one hears the stars in it
	line("bar", 3.2, 0.8, "0.5 0 | 0.6 0.4 | 0.95 1 | 1 0", { shake = { 13, 1 } }),
	notes(
		"sine",
		84,
		1,
		"0.56 0.05 0 0.4 | 0.64 0.05 4 0.5 | 0.71 0.05 2 0.6 | 0.78 0.05 7 0.75 | 0.85 0.05 9 0.9 | 0.91 0.08 12 1"
	),
}
Awakes["awake.moonwitch"] = {
	big = true,
	notes(
		"pipe",
		60,
		1,
		"0 0.05 0 | 0.05 0.05 4 | 0.1 0.05 7 | 0.15 0.05 12 | 0.2 0.05 16 | 0.25 0.05 19 | 0.3 0.9 24 1",
		{
			filter = { "Lowpass12dB", 2600 },
		}
	),
	ring(72, 0, 0.9, 0.9, { shake = { 4, 0.4 }, twin = { 7.02, 0.6 } }),
	notes(
		"sine",
		96,
		0.7,
		"0.34 0.08 7 | 0.45 0.08 4 | 0.56 0.08 9 | 0.67 0.08 0 | 0.79 0.09 4 | 0.92 0.1 -3 | 1.07 0.2 0"
	),
	line(
		"vowel",
		74,
		0.8,
		"1.25 0 0 1400 | 1.29 0.9 4 2100 | 1.36 0.1 1 1400 | 1.4 0.9 5 2100 | 1.47 0.1 2 1400 | 1.51 0.8 5 1900 | 1.62 0 0 1200"
	),
	deep(0, 0.6, 1.4, 0.3),
}

-- One Cut: nothing but one thin high note. Shing. The night falls apart like paper, and behind it hangs a gong.
Awakes["rise.lanternmoth"] = {
	line(
		"sine",
		93,
		0.35,
		"0 0 0 | 0.5 0.5 0 | 0.96 1 0 | 1 0 0",
		{ shake = { 5, 0.4 }, twin = { 0.12, 0.7 } }
	),
}
Awakes["awake.lanternmoth"] = {
	big = true,
	line("hiss", 1.2, 1.1, "0 0 0 8000 | 0.02 1 0 7000 | 0.12 0.4 0 9000 | 0.3 0 0 9500"),
	ring(6.4, 0, 0.6, 0.22),
	line(
		"hiss",
		0.9,
		0.8,
		"0.16 0 0 1500 | 0.2 1 0 2300 | 0.42 0.8 0 3500 | 0.46 0 0 3800",
		{ shake = { 26, 0.6 } }
	),
	ring(48, 0.45, 1.5, 0.55, { twin = { 15.3, 0.5 }, shake = { 3, 0.3 } }),
	notes(
		"reed",
		57,
		0.9,
		"0.45 1.2 0 0.9",
		{ twin = { 7.02, 0.8 }, filter = { "Lowpass12dB", 1500 }, attack = 0.12 }
	),
	notes("sine", 81, 0.6, "0.62 0.16 0 | 0.82 0.16 3 | 1.02 0.5 7"),
}

-- Knock Knock: crack. crack crack crack! The shell bursts, it is morning, and somebody has waited for three weeks: BAWK!
Awakes["rise.hatched"] = {
	-- it blinks; and the cracks run round the whole shell
	snap(0.6, 0.8, 1.5, 1400),
	snap(0.74, 1, 1.3, 1200),
	snap(0.84, 1.1, 1.2, 1100),
	snap(0.91, 1.2, 1.1, 1000),
	line("hiss", 1, 0.5, "0.6 0 0 2200 | 0.96 1 0 3600 | 1 0 0 3600", { shake = { 29, 0.8 } }),
}
Awakes["awake.hatched"] = {
	big = true,
	snap(0, 1.4, 0.9, 700),
	puff(0, 1, 1.4, 0.35, 3500),
	line(
		"nose",
		62,
		1.4,
		"0.08 0 0 1000 | 0.12 0.8 0 1500 | 0.18 0.1 0 1100 | 0.24 0.1 2 1300 | 0.32 1 12 2900 | 0.6 0.9 9 2300 | 0.72 0 2 1100",
		{
			shake = { 23, 0.35 },
		}
	),
	notes("horn", 60, 1.1, "0.5 0.14 0 | 0.66 0.14 7 | 0.82 0.14 4 | 0.98 0.7 12 1.1", {
		twin = { 0.13, 0.8 },
		filter = { "Lowpass12dB", 2400 },
	}),
	notes("sine", 96, 0.4, "1 0.08 0 | 1.12 0.08 4 | 1.24 0.08 2 | 1.36 0.2 7"),
}

-- You Dropped This: the sea lifts its back; a wave, the bell of the ship, and a shanty.
Awakes["rise.crosswind"] = {
	-- something comes up from below, and the water knows it first
	line("wind", 1.2, 1.4, "0.1 0 0 600 | 0.95 1 0 2300 | 1 0 0 2300"),
	notes(
		"sine",
		60,
		1.2,
		"0.5 0.05 0 0.5 | 0.6 0.045 5 0.6 | 0.68 0.04 3 0.7 | 0.75 0.04 9 0.8 | 0.82 0.035 7 0.9 | 0.88 0.035 14 1 | 0.94 0.04 19 1"
	),
}
Awakes["awake.crosswind"] = {
	big = true,
	{ sample = "splash", gain = 0.8, pitch = 0.75, long = 0.5, release = 0.3 },
	-- the ship's bell, twice, and a squeezebox
	ring(84, 0.3, 0.9, 0.3, { twin = { 14.4, 0.4 } }),
	ring(84, 0.48, 1, 0.5, { twin = { 14.4, 0.4 } }),
	notes(
		"reed",
		72,
		1.1,
		"0.72 0.1 7 | 0.84 0.05 7 | 0.92 0.1 4 | 1.06 0.05 0 | 1.14 0.1 4 | 1.28 0.42 7 1.1",
		{
			twin = { 0.2, 0.9 },
			filter = { "Lowpass12dB", 3000 },
		}
	),
	notes(
		"reed",
		60,
		0.9,
		"0.72 0.08 0 | 0.92 0.08 4 | 1.14 0.08 0 | 1.28 0.42 4",
		{ filter = { "Lowpass12dB", 2200 } }
	),
}

-- Who Else: glass that hums higher and higher; it breaks, nine feathers open one after the other, and the duck is offended.
Awakes["rise.gemqueen"] = {
	line("sine", 84, 0.5, "0 0 0 | 0.4 0.5 0 | 0.95 1 0 | 1 0 0", { shake = { 7, 0.5 } }),
	line("sine", 91, 0.45, "0.25 0 0 | 0.95 1 0 | 1 0 0", { shake = { 9, 0.5 } }),
	line("sine", 96, 0.45, "0.5 0 0 | 0.95 1 1 | 1 0 1", { shake = { 11, 0.5 } }),
}
Awakes["awake.gemqueen"] = {
	big = true,
	snap(0, 1.2, 1.7, 2500),
	line("hiss", 1.3, 0.9, "0 0 0 6000 | 0.02 1 0 7000 | 0.5 0 0 9000", { shake = { 31, 0.8 } }),
	notes(
		"sine",
		84,
		1,
		"0.05 0.07 0 | 0.13 0.07 4 | 0.21 0.07 7 | 0.29 0.07 9 | 0.37 0.07 12 | 0.45 0.07 16 | 0.53 0.07 19 | 0.61 0.07 21 | 0.69 0.5 24 1.1"
	),
	notes(
		"vowel",
		72,
		1,
		"0.05 1.1 0 0.9",
		{ twin = { 7.02, 0.8 }, filter = { "Lowpass12dB", 2300 }, attack = 0.1 }
	),
	line(
		"nose",
		62,
		1,
		"1.32 0 2 1100 | 1.36 1 0 1700 | 1.44 0.1 -1 1100 | 1.5 0.8 -2 1500 | 1.66 0 -5 900",
		{ shake = { 30, 0.5 } }
	),
}

-- Wound Up: a spring that can hold no more, plink; and a merry-go-round goes off, one round of its waltz, and runs down.
Awakes["rise.windup"] = {
	line("bar", 2.3, 0.9, "0.5 0 0 | 0.6 0.4 0 | 0.95 1 7 | 1 0 7", { shake = { 21, 1 } }),
	line("nose", 60, 0.5, "0.52 0 0 900 | 0.94 0.9 9 1700 | 1 0 9 1700", { vibrato = { 0.5, 15, 0 } }),
}
Awakes["awake.windup"] = {
	big = true,
	line(
		"sine",
		0.3,
		1.2,
		"0 1 14 | 0.05 1 0 | 0.2 0 0 | 0.4 0 0 | 0.405 0.8 14 | 0.45 0.8 0 | 0.6 0 0 | 0.8 0 0 | 0.805 0.8 14 | 0.85 0.8 0 | 1 0 0"
	),
	line(
		"reed",
		72,
		1.2,
		"0 1 0 2800 | 0.12 1 0 | 0.13 1 4 | 0.25 1 4 | 0.26 1 7 | 0.39 1 7 | 0.4 1 12 | 0.65 1 12 | 0.66 1 11 | 0.79 1 11 | 0.8 1 9 | 0.92 1 9 | 0.93 1 7 | 1.05 1 7 | 1.06 1 4 | 1.19 1 4 | 1.2 1 12 2800 | 1.45 0.8 5 1900 | 1.75 0 -9 700",
		{
			twin = { 12, 0.45 },
		}
	),
	line(
		"horn",
		60,
		0.7,
		"0.13 0 4 1800 | 0.14 1 4 | 0.2 0 4 | 0.27 0 4 | 0.28 1 4 | 0.34 0 4 | 0.53 0 4 | 0.54 1 4 | 0.6 0 4 | 0.67 0 4 | 0.68 1 4 | 0.74 0 4 | 0.93 0 4 | 0.94 1 4 | 1 0 4 | 1.07 0 4 | 1.08 1 4 | 1.14 0 4 1800",
		{
			twin = { 3, 0.8 },
		}
	),
	line("hiss", 1.1, 0.6, "0 1 | 0.3 0 | 1.2 0 | 1.21 0.8 | 1.5 0", { filter = { "Highpass12dB", 5000 } }),
}

-- Golden Brown: the toaster rattles, and is still. BOING through the roof, and the radio plays the good morning song.
Awakes["rise.toasted"] = {
	line("bar", 1.3, 1, "0 0.4 0 | 0.4 1 3 | 0.43 0 3", { shake = { 29, 1 } }),
	line("reed", 57, 0.8, "0 0 0 1100 | 0.4 1 9 2500 | 0.43 0 9 2500", { shake = { 29, 0.7 } }),
}
Awakes["awake.toasted"] = {
	big = true,
	line("sine", 60, 1.1, "0 0 -12 | 0.02 1 -12 | 0.2 0.8 7 | 0.42 0 12", { vibrato = { 1.6, 21, 0 } }),
	ring(96, 0, 0.9, 0.35),
	-- short, short, and a long one that slides: swung
	notes(
		"horn",
		72,
		1.3,
		"0.3 0.08 4 | 0.5 0.05 5 | 0.6 0.08 7 | 0.8 0.05 4 | 0.9 0.3 9 1.1 -2 | 1.3 0.05 7 | 1.4 0.3 12 1.2 -1",
		{
			filter = { "Bandpass", 1900, 0.6 },
			twin = { -4.9, 0.6 },
		}
	),
	notes("sine", 48, 1.1, "0.3 0.14 0 | 0.6 0.14 4 | 0.9 0.14 5 | 1.2 0.14 6 | 1.4 0.3 12"),
	line(
		"hiss",
		1.2,
		0.6,
		"0.3 0 | 0.305 1 | 0.37 0 | 0.6 0 | 0.605 1 | 0.65 0 | 0.8 0 | 0.805 0.7 | 0.84 0 | 0.9 0 | 0.905 1 | 0.97 0 | 1.2 0 | 1.205 1 | 1.25 0 | 1.4 0 | 1.405 1 | 1.7 0",
		{
			filter = { "Highpass12dB", 5000 },
		}
	),
}

-- One Small Bite: a theremin far out finds its note; a waltz of the stars, a choir, and somebody as big as a planet snores.
Awakes["rise.firstcheese"] = {
	line(
		"sine",
		72,
		0.8,
		"0 0 -5 | 0.3 0.6 -1 | 0.6 0.8 0 | 0.95 1 7 | 1 0 7",
		{ vibrato = { 0.35, 6, 0.2 } }
	),
	line("vowel", 60, 0.5, "0.2 0 0 | 0.95 1 0 | 1 0 0", { twin = { 7, 0.6 } }),
}
Awakes["awake.firstcheese"] = {
	big = true,
	ring(36, 0, 1.2, 0.5),
	line(
		"sine",
		72,
		1,
		"0 1 7 | 0.3 1 12 | 0.6 0.9 12 | 0.68 0.9 16 | 0.86 0.9 14 | 0.96 0.9 12 | 1.25 0.6 12 | 1.45 0 7",
		{
			vibrato = { 0.35, 6, 0.1 },
		}
	),
	line("vowel", 60, 0.9, "0 0 0 | 0.08 1 0 | 0.9 0.8 0 | 1.4 0 0", { twin = { 4, 0.8 } }),
	-- the waltz: low, high, high
	ring(84, 0.2, 0.5, 0.2),
	ring(88, 0.4, 0.5, 0.2),
	ring(91, 0.8, 0.6, 0.35),
	line("nose", 40, 0.9, "1.3 0 0 500 | 1.62 1 2 900 | 1.68 0 2 900", { shake = { 24, 0.8 } }),
}

-- This Way Out: the music of a lift, from a very small loudspeaker, while the wheels of a chair rattle; ding, and it is a band.
Awakes["rise.yellowrooms"] = {
	line(
		"sine",
		72,
		0.9,
		"0 1 4 | 0.14 0.6 4 | 0.15 1 7 | 0.42 0.5 7 | 0.45 1 9 | 0.58 0.6 9 | 0.6 1 7 | 0.95 0.5 7 | 1 0 7",
		{
			filter = { "Bandpass", 1500, 2 },
		}
	),
	line("bar", 1.6, 0.6, "0.3 0 | 0.95 1 | 1 0", { shake = { 17, 0.9 } }),
}
Awakes["awake.yellowrooms"] = {
	big = true,
	ring(88, 0, 0.9, 0.4),
	line(
		"sine",
		48,
		1.2,
		"0.1 1 0 | 0.36 0.7 0 | 0.4 1 7 | 0.52 0.7 7 | 0.55 1 0 | 0.86 0.7 0 | 0.9 1 7 | 1.02 0.7 7 | 1.05 1 0 | 1.5 0 0"
	),
	line(
		"horn",
		72,
		1.2,
		"0.1 1 4 1500 | 0.24 0.8 4 | 0.25 1 7 | 0.52 0.8 7 | 0.55 1 9 | 0.68 0.8 9 | 0.7 1 7 | 1 0.8 7 | 1.02 1 12 2200 | 1.4 0.9 12 | 1.6 0 12 1200",
		{
			twin = { -5, 0.6 },
		}
	),
	line(
		"reed",
		60,
		0.7,
		"0.24 0 4 | 0.25 1 4 | 0.34 0 4 | 0.54 0 4 | 0.55 1 4 | 0.64 0 4 | 0.84 0 4 | 0.85 1 4 | 0.94 0 4 | 1.04 0 4 | 1.05 0.8 4 | 1.5 0 4",
		{
			twin = { 3, 0.8 },
		}
	),
	line(
		"hiss",
		1.3,
		0.5,
		"0.1 1 | 0.16 0 | 0.24 0 | 0.25 0.6 | 0.3 0 | 0.39 0 | 0.4 1 | 0.46 0 | 0.54 0 | 0.55 0.6 | 0.6 0 | 0.69 0 | 0.7 1 | 0.76 0 | 0.84 0 | 0.85 0.6 | 0.9 0 | 1.04 0 | 1.05 1 | 1.3 0",
		{
			filter = { "Highpass12dB", 5000 },
		}
	),
}

-- Page One: a drum roll in an old cartoon; and the hero's fanfare, ta-ta-ta-taa, ta-TAA, with a flute that runs up the stairs.
Awakes["rise.comet"] = {
	line("bar", 1.9, 1.6, "0 0 0 | 0.95 1 4 | 1 0 4", { shake = { 23, 1 } }),
	line("horn", 72, 0.45, "0.35 0 -5 900 | 0.95 1 -5 1800 | 1 0 -5", { twin = { 7, 0.5 } }),
}
Awakes["awake.comet"] = {
	big = true,
	line(
		"horn",
		72,
		1.3,
		"0 1 0 2000 | 0.09 0.5 0 | 0.1 0 0 | 0.12 1 0 | 0.21 0.5 0 | 0.22 0 0 | 0.24 1 0 | 0.33 0.5 0 | 0.34 0 0 | 0.36 1 4 2400 | 0.66 0.7 4 | 0.68 0 4 | 0.7 1 7 | 0.82 0.6 7 | 0.83 0 7 | 0.85 1 12 2800 | 1.4 0.8 12 | 1.65 0 12 1200",
		{
			twin = { -5, 0.7 },
		}
	),
	line(
		"sine",
		36,
		1.4,
		"0 1 7 | 0.1 0.3 0 | 0.24 0.2 0 | 0.36 0 0 | 0.365 1 7 | 0.42 0.8 0 | 0.6 0 0 | 0.845 0 0 | 0.85 1 7 | 0.92 0.8 0 | 1.3 0 0"
	),
	line(
		"pipe",
		84,
		0.7,
		"0.36 0 -12 | 0.4 0.7 -12 | 0.47 0.7 -8 | 0.54 0.8 -5 | 0.61 0.8 0 | 0.68 0.9 4 | 0.76 0.9 7 | 0.85 1 12 | 1.35 0.7 12 | 1.5 0 12",
		{
			vibrato = { 0.3, 6, 0.5 },
		}
	),
	line(
		"hiss",
		1,
		0.8,
		"0 0.6 | 0.1 0 | 0.36 0 | 0.365 0.7 | 0.6 0 | 0.845 0 | 0.85 1 | 1.6 0",
		{ filter = { "Highpass12dB", 4500 } }
	),
}

-- After Closing Time: a temple choir sings the "ah, ah" of her sneeze; then it stands solemnly in gold, and tips over into a party.
Awakes["rise.laurel"] = {
	line(
		"vowel",
		60,
		1,
		"0 0 0 | 0.08 0.7 0 | 0.17 0.4 0 | 0.19 0 4 | 0.27 0.85 4 | 0.36 0.5 4 | 0.38 0 7 | 0.48 1 9 | 0.54 0 9",
		{
			twin = { 7, 0.7 },
		}
	),
}
Awakes["awake.laurel"] = {
	big = true,
	line("vowel", 60, 1.4, "0 0 0 | 0.05 1 0 | 0.45 0.9 0 | 0.6 0 0", { twin = { 7, 0.8 } }),
	line(
		"sine",
		36,
		1.5,
		"0 1 12 | 0.1 0.6 0 | 0.4 0.3 0 | 0.6 0 0 | 0.605 1 14 | 0.65 0.8 0 | 0.78 0 0 | 0.8 1 12 | 0.86 0.8 12 | 0.89 0 12 | 0.9 1 14 | 0.95 0.8 0 | 1.08 0 0 | 1.1 1 7 | 1.18 0 7 | 1.2 1 14 | 1.25 0.8 0 | 1.6 0 0"
	),
	line(
		"horn",
		72,
		1.2,
		"0.6 1 4 2400 | 0.69 0.6 4 | 0.7 0 4 | 0.75 1 4 | 0.84 0.6 4 | 0.85 0 4 | 0.9 1 7 | 1.04 0.7 7 | 1.05 1 9 | 1.18 0.7 9 | 1.2 1 12 2800 | 1.5 0.7 12 | 1.65 0 12 1200",
		{
			twin = { -8, 0.6 },
		}
	),
	line(
		"hiss",
		1.2,
		0.8,
		"0.74 0 | 0.75 1 | 0.82 0 | 0.89 0 | 0.9 0.6 | 0.95 0 | 1.04 0 | 1.05 1 | 1.12 0 | 1.19 0 | 1.2 0.8 | 1.5 0",
		{
			filter = { "Highpass12dB", 5000 },
		}
	),
}

-- Needs a Hug: a music box that has lost a tooth is wound up; and then it has all its notes, and something large and warm hums.
Awakes["rise.stitches"] = {
	ring(79, 0, 0.45, 0.2),
	ring(84, 0.42, 0.6, 0.2),
	ring(86, 0.78, 0.8, 0.09),
}
Awakes["awake.stitches"] = {
	big = true,
	line(
		"reed",
		48,
		1,
		"0 0 0 700 | 0.08 1 0 1300 | 0.55 0.8 0 | 0.6 1 5 | 1.05 0.8 5 | 1.1 1 0 | 1.6 0 0 600",
		{ twin = { 7, 0.7 } }
	),
	line(
		"sine",
		84,
		1,
		"0 1 4 | 0.17 0.25 4 | 0.18 1 7 | 0.36 0.25 7 | 0.37 1 12 | 0.58 0.2 12 | 0.6 1 9 | 0.77 0.25 9 | 0.78 1 12 | 0.94 0.25 12 | 0.95 1 9 | 1.08 0.25 9 | 1.1 1 7 | 1.6 0 7",
		{
			twin = { 12, 0.3 },
		}
	),
	line(
		"sine",
		36,
		1.3,
		"0 1 12 | 0.12 0.7 0 | 0.5 0 0 | 0.595 0 5 | 0.6 0.9 5 | 1 0 5 | 1.095 0 0 | 1.1 0.9 0 | 1.6 0 0"
	),
	line("vowel", 60, 0.6, "0.05 0 4 | 0.2 1 4 | 0.55 0.8 4 | 0.65 1 5 | 1.05 0.8 5 | 1.15 1 4 | 1.65 0 4"),
}

-- Written by audio/studio/jokes.py awakes --shelf: what brings each to its place on the shelf of loudness.
local LOUD: { [string]: number } = {
	["awake.comet"] = 1.05,
	["awake.cometunit"] = 1.11,
	["awake.crosswind"] = 1.32,
	["awake.dragonlord"] = 0.759,
	["awake.encore"] = 1.34,
	["awake.firstcheese"] = 1.22,
	["awake.foxlantern"] = 1.13,
	["awake.gemqueen"] = 1.47,
	["awake.hatched"] = 1.08,
	["awake.lanternmoth"] = 1.74,
	["awake.laurel"] = 1.17,
	["awake.moonwitch"] = 1.32,
	["awake.paperwind"] = 1.68,
	["awake.shadowking"] = 1.03,
	["awake.sixwings"] = 1.02,
	["awake.stitches"] = 1.37,
	["awake.streamcat"] = 0.842,
	["awake.surge"] = 1.21,
	["awake.tinyterror"] = 1.25,
	["awake.toasted"] = 1.72,
	["awake.windup"] = 1.22,
	["awake.yellowrooms"] = 1.2,
	["rise.comet"] = 3.24,
	["rise.cometunit"] = 1.88,
	["rise.crosswind"] = 2.42,
	["rise.dragonlord"] = 1.37,
	["rise.encore"] = 1.39,
	["rise.firstcheese"] = 1.4,
	["rise.foxlantern"] = 3.79,
	["rise.gemqueen"] = 2.05,
	["rise.hatched"] = 0.593,
	["rise.lanternmoth"] = 3.25,
	["rise.laurel"] = 1.69,
	["rise.moonwitch"] = 2.02,
	["rise.paperwind"] = 2.35,
	["rise.shadowking"] = 1.77,
	["rise.sixwings"] = 1.63,
	["rise.stitches"] = 2.74,
	["rise.streamcat"] = 1.44,
	["rise.surge"] = 2.49,
	["rise.tinyterror"] = 1.08,
	["rise.toasted"] = 3.16,
	["rise.windup"] = 3.73,
	["rise.yellowrooms"] = 3.96,
}

for name, loud in LOUD do
	Awakes[name].loud = loud
end

return Awakes
