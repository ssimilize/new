--[[
	Instruments: how each part of a song sounds. One row = one voice on a sample (Samples.luau) and what goes with it.

	sample   which slice or loop          filter  { kind, Hz, Q? }
	  gain     brings one note of every instrument to the same loudness (audio/studio/tune.py measures and writes it);
	           how loud a part is in the band stands in Music.LAYERS
	  attack   seconds to full loudness     release seconds to silence once the note's length is over
	  decay    a struck note: seconds until a third of it is left
	  long     length in seconds whatever the note says: drums, and what rings on
	  pitch    speed of a drum: it has no note
	  semis    octave of the instrument     slide   { semitones, seconds }: starts that much off and slides in
	  vibrato  { semitones, times a second, seconds before it begins }
	  shake    { times a second, how deep 0 to 1 }: loudness trembles
	  mouth    { { seconds, Hz }, ... }: the filter opens and closes
	  bend, swell  { { seconds, semitones or share }, ... }: a line for the pitch or the loudness (Voices.luau)
	  twin     { semitones, gain }: a second voice beside the first (a honky-tonk piano's twin, an organ's octave)
	  with     { row, ... }: more layers with a gain relative to this one; left out on quality 1
	  echo     true sends it through the one shared echo (a dotted eighth late)

	The rows of Sounds.luau use the same words.
]]

-- A clean tone that rings: the body or an overtone of something struck.
local function ring(semis: number, gain: number, decay: number): any
	return { sample = "sine", semis = semis, gain = gain, decay = decay, long = decay * 2.6, release = 0.08 }
end
-- The little knock before it.
local function knock(semis: number, gain: number, above: number): any
	return {
		sample = "bar",
		semis = semis,
		gain = gain,
		long = 0.04,
		release = 0.03,
		filter = { "Highpass12dB", above },
	}
end
-- Breath in front of a blown note.
local function breath(gain: number): any
	return {
		sample = "hiss",
		pitch = 1.1,
		gain = gain,
		long = 0.05,
		release = 0.08,
		filter = { "Bandpass", 2400, 0.8 },
	}
end

return {
	-- struck
	marimba = { sample = "bar", gain = 2.39, with = { ring(0, 0.55, 0.16), knock(24, 0.16, 1200) } },
	toypiano = {
		sample = "bar",
		gain = 1.39,
		filter = { "Highpass12dB", 350 },
		twin = { 0.09, 0.5 },
		with = { ring(0, 0.4, 0.28), ring(18.6, 0.22, 0.12) },
	},
	xylo = { sample = "bar", gain = 1.84, long = 0.07, release = 0.05, with = { ring(19.02, 0.32, 0.06) } },
	musicbox = {
		sample = "sine",
		gain = 1.54,
		decay = 0.42,
		long = 1.2,
		release = 0.1,
		echo = true,
		with = { ring(24, 0.2, 0.13), knock(12, 0.35, 900) },
	},
	glock = {
		sample = "sine",
		gain = 1.66,
		semis = 12,
		decay = 0.3,
		long = 0.8,
		release = 0.1,
		with = { ring(29.6, 0.16, 0.08) },
	},
	bell = {
		sample = "sine",
		gain = 1.36,
		decay = 0.7,
		long = 1.9,
		release = 0.2,
		echo = true,
		with = { ring(19.02, 0.3, 0.3), ring(28, 0.14, 0.12) },
	},
	piano = { -- the one under the silent screen: two strings that are not quite one
		sample = "horn",
		gain = 0.713,
		decay = 0.26,
		long = 0.7,
		release = 0.06,
		filter = { "Lowpass12dB", 2600 },
		twin = { 0.17, 0.75 },
		with = { knock(12, 0.7, 700) },
	},
	ukulele = {
		sample = "horn",
		gain = 1.18,
		decay = 0.14,
		long = 0.38,
		release = 0.06,
		filter = { "Lowpass12dB", 2100 },
		with = { knock(12, 0.4, 900) },
	},
	banjo = {
		sample = "reed",
		gain = 2.4,
		decay = 0.09,
		long = 0.28,
		release = 0.05,
		filter = { "Bandpass", 1500, 0.6 },
	},
	harp = {
		sample = "pipe",
		gain = 0.685,
		decay = 0.3,
		long = 0.9,
		release = 0.1,
		filter = { "Lowpass12dB", 1500 },
		echo = true,
		with = { ring(0, 0.7, 0.4) },
	},
	bubble = { sample = "sine", gain = 2.9, slide = { -7, 0.06 }, decay = 0.1, long = 0.22, release = 0.05 },
	drops = { -- a marimba under water
		sample = "bar",
		gain = 1.46,
		slide = { -3, 0.045 },
		with = { ring(0, 0.6, 0.2), ring(12, 0.18, 0.1) },
	},
	-- blown and sung
	kazoo = {
		sample = "nose",
		gain = 3.13,
		attack = 0.02,
		release = 0.05,
		slide = { -1.5, 0.05 },
		vibrato = { 0.3, 6.5, 0.16 },
		filter = { "Bandpass", 1500, 0.5 },
		mouth = { { 0, 700 }, { 0.09, 1700 } },
	},
	whistle = {
		sample = "sine",
		gain = 0.94,
		attack = 0.03,
		release = 0.09,
		slide = { -0.9, 0.06 },
		vibrato = { 0.22, 5.5, 0.22 },
		echo = true,
		with = { breath(0.35) },
	},
	ocarina = {
		sample = "horn",
		gain = 0.53,
		attack = 0.03,
		release = 0.09,
		slide = { -0.7, 0.05 },
		vibrato = { 0.16, 5, 0.25 },
		filter = { "Lowpass12dB", 850 },
		echo = true,
		with = { breath(0.4) },
	},
	flute = {
		sample = "vowel",
		gain = 0.22,
		attack = 0.045,
		release = 0.12,
		vibrato = { 0.18, 5.2, 0.2 },
		filter = { "Lowpass12dB", 1500 },
		echo = true,
		with = { breath(0.6) },
	},
	clarinet = {
		sample = "pipe",
		gain = 0.427,
		attack = 0.025,
		release = 0.07,
		vibrato = { 0.12, 5, 0.3 },
		filter = { "Lowpass12dB", 2200 },
	},
	organ = { -- of the merry-go-round
		sample = "pipe",
		gain = 0.434,
		attack = 0.01,
		release = 0.05,
		filter = { "Lowpass12dB", 3200 },
		shake = { 6.5, 0.25 },
		twin = { 12.06, 0.45 },
	},
	brass = {
		sample = "reed",
		gain = 0.581,
		attack = 0.015,
		release = 0.06,
		filter = { "Lowpass12dB", 1800 },
		mouth = { { 0, 600 }, { 0.05, 2600 }, { 0.25, 1500 } },
		twin = { 0.12, 0.7 },
	},
	accordion = {
		sample = "horn",
		gain = 0.37,
		attack = 0.03,
		release = 0.07,
		filter = { "Lowpass12dB", 2400 },
		twin = { 0.14, 0.8 },
	},
	choir = {
		sample = "vowel",
		gain = 0.207,
		attack = 0.12,
		release = 0.3,
		vibrato = { 0.14, 4.6, 0.3 },
		filter = { "Lowpass12dB", 1300 },
		twin = { 0.11, 0.6 },
		echo = true,
	},
	sheep = { -- a choir of them
		sample = "nose",
		gain = 5.33,
		attack = 0.05,
		release = 0.12,
		slide = { -1, 0.1 },
		shake = { 8.5, 0.55 },
		filter = { "Bandpass", 900, 0.6 },
	},
	hum = {
		sample = "vowel",
		gain = 0.274,
		attack = 0.35,
		release = 0.5,
		filter = { "Lowpass12dB", 620 },
	},
	strings = {
		sample = "reed",
		gain = 0.581,
		attack = 0.22,
		release = 0.35,
		filter = { "Lowpass12dB", 1100 },
		twin = { 0.1, 0.8 },
	},
	glass = {
		sample = "sine",
		gain = 1.11,
		attack = 0.4,
		release = 0.6,
		shake = { 3.2, 0.3 },
		echo = true,
		with = { { sample = "sine", semis = 12.03, gain = 0.22, attack = 0.6, release = 0.6 } },
	},
	saw = { -- a singing saw, or a visitor from another star
		sample = "sine",
		gain = 0.963,
		attack = 0.06,
		release = 0.2,
		slide = { -2.5, 0.13 },
		vibrato = { 0.38, 5.4, 0.12 },
		echo = true,
	},
	-- low
	round = {
		sample = "bar",
		gain = 1.5,
		filter = { "Lowpass12dB", 1100 },
		with = {
			{
				sample = "horn",
				gain = 0.45,
				decay = 0.22,
				attack = 0.005,
				release = 0.05,
				filter = { "Lowpass12dB", 700 },
			},
		},
	},
	pluck = {
		sample = "horn",
		gain = 1.27,
		decay = 0.26,
		release = 0.05,
		filter = { "Lowpass12dB", 900 },
		mouth = { { 0, 2400 }, { 0.12, 1000 } },
	},
	tuba = {
		sample = "reed",
		gain = 1.5,
		attack = 0.02,
		decay = 0.5,
		release = 0.05,
		filter = { "Lowpass12dB", 650 },
		mouth = { { 0, 500 }, { 0.05, 1500 }, { 0.2, 900 } },
	},
	disco = {
		sample = "reed",
		gain = 2.03,
		decay = 0.2,
		release = 0.03,
		filter = { "Lowpass12dB", 900 },
		mouth = { { 0, 2800 }, { 0.14, 900 } },
	},
	wobble = {
		sample = "horn",
		gain = 1.13,
		slide = { 5, 0.08 },
		decay = 0.35,
		release = 0.06,
		filter = { "Lowpass12dB", 700 },
		mouth = { { 0, 500 }, { 0.09, 1800 }, { 0.2, 900 } },
	},
	deep = {
		sample = "sine",
		gain = 1.1,
		attack = 0.03,
		decay = 0.9,
		release = 0.3,
		with = {
			{ sample = "horn", gain = 0.35, attack = 0.1, release = 0.3, filter = { "Lowpass12dB", 900 } },
		},
	},
	-- struck without a note: `pitch` is the speed of the sample; a sine turns 384 times a second at 1
	kick = {
		sample = "sine",
		gain = 1.34,
		pitch = 0.19,
		slide = { 17, 0.05 },
		decay = 0.09,
		long = 0.2,
		release = 0.04,
		with = {
			{ sample = "thump", gain = 3, pitch = 1.1 },
			{ sample = "boom", gain = 0.4, pitch = 1.4, long = 0.04, filter = { "Lowpass12dB", 2200 } },
		},
	},
	soft = {
		sample = "thump",
		gain = 4.51,
		pitch = 0.7,
		filter = { "Lowpass12dB", 900 },
		with = { { sample = "sine", gain = 0.12, pitch = 0.2, slide = { 9, 0.05 }, decay = 0.1, long = 0.2 } },
	},
	tom = {
		sample = "sine",
		gain = 2.06,
		pitch = 0.36,
		slide = { 7, 0.07 },
		decay = 0.13,
		long = 0.3,
		release = 0.05,
		with = { { sample = "thump", gain = 2, pitch = 1.1 } },
	},
	clap = {
		sample = "crack",
		gain = 1.35,
		pitch = 1.1,
		long = 0.06,
		filter = { "Bandpass", 1700, 0.7 },
		with = {
			{
				sample = "hiss",
				gain = 0.35,
				pitch = 1.3,
				long = 0.05,
				release = 0.09,
				filter = { "Bandpass", 1500, 0.7 },
			},
		},
	},
	snare = {
		sample = "crack",
		gain = 0.896,
		pitch = 1,
		long = 0.05,
		filter = { "Highpass12dB", 500 },
		with = {
			{
				sample = "hiss",
				gain = 0.6,
				pitch = 1.6,
				long = 0.06,
				release = 0.08,
				filter = { "Highpass12dB", 2200 },
			},
			{ sample = "sine", gain = 0.3, pitch = 0.5, slide = { 5, 0.03 }, decay = 0.05, long = 0.1 },
		},
	},
	snap = {
		sample = "crack",
		gain = 1.85,
		pitch = 2,
		long = 0.03,
		filter = { "Bandpass", 2600, 1.2 },
	},
	brush = {
		sample = "hiss",
		gain = 1.12,
		pitch = 1.3,
		long = 0.09,
		filter = { "Highpass12dB", 2500 },
	},
	hat = {
		sample = "hiss",
		gain = 1.66,
		pitch = 1.9,
		long = 0.05,
		filter = { "Highpass12dB", 7000 },
	},
	shaker = {
		sample = "hiss",
		gain = 2.39,
		pitch = 1.5,
		long = 0.04,
		attack = 0.01,
		filter = { "Highpass12dB", 5000 },
	},
	tick = {
		sample = "crack",
		gain = 0.941,
		pitch = 3,
		long = 0.02,
		filter = { "Highpass12dB", 6000 },
	},
	block = { sample = "bar", gain = 1.52, pitch = 2.27, long = 0.02, release = 0.02 },
	clop = {
		sample = "bar",
		gain = 1.5,
		pitch = 1.5,
		long = 0.02,
		release = 0.025,
		slide = { 3, 0.02 },
	},
	drip = {
		sample = "sine",
		gain = 1.82,
		pitch = 2.6,
		slide = { -11, 0.05 },
		decay = 0.05,
		long = 0.12,
		echo = true,
	},
	bell12 = {
		sample = "sine",
		gain = 0.742,
		pitch = 5.45,
		decay = 0.2,
		long = 0.5,
		with = { ring(7, 0.4, 0.1) },
	}, -- a sleigh
	-- the breath before the bang
	roll = { sample = "crack", gain = 1.22, pitch = 1.5, long = 0.035, filter = { "Bandpass", 1300, 0.6 } },
	rolltoy = { sample = "crack", gain = 1.45, pitch = 1.9, long = 0.03, filter = { "Bandpass", 2300, 0.7 } },
	rolltom = { sample = "thump", gain = 4.15, pitch = 1.3 },
	rolltick = { sample = "bar", gain = 1.36, pitch = 3.4, long = 0.012, release = 0.012 },
	rollleaf = {
		sample = "hiss",
		gain = 1.64,
		pitch = 1,
		long = 0.03,
		release = 0.05,
		filter = { "Bandpass", 3000, 0.6 },
	},
	-- over the bar line
	rise = { -- the wind before a clash: up, and gone when it falls
		sample = "hiss",
		gain = 0.7,
		pitch = 0.9,
		long = 0.44,
		release = 0.02,
		swell = { { 0, 0 }, { 0.4, 1 }, { 0.44, 0 } },
		mouth = { { 0, 500 }, { 0.42, 4200 } },
		filter = { "Bandpass", 500, 1.2 },
	},
	crash = {
		sample = "hiss",
		gain = 1.49,
		pitch = 1.4,
		long = 0.9,
		release = 0.7,
		decay = 0.6,
		filter = { "Highpass12dB", 3500 },
	},
	splash = { sample = "splash", gain = 0.581, pitch = 1.2, long = 1, release = 0.6 },
	chimes = {
		sample = "sine",
		gain = 0.954,
		pitch = 5.45, -- C7
		decay = 0.5,
		long = 1.3,
		echo = true,
		with = { ring(7.02, 0.6, 0.4), ring(12, 0.3, 0.2) },
	},
}
