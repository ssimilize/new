--[[
	Instruments: how each part of a song sounds. One row = one voice on a sample (Samples.luau).

	sample   which slice or loop          filter  { kind, Hz, Q? }
	  gain     brings one note of every instrument to the same loudness (measured on rendered notes, held ones 6 dB
	           lower); how loud a part is in the band stands in Music.LAYERS
	  attack   seconds to full loudness     release seconds to silence once the note's length is over
	  long     length in seconds of a drum  pitch   speed of a drum: it has no note
	  semis    octave of the instrument     slide   { semitones, seconds }: starts that much off and slides in
	  twin     { semitones, gain }: a second voice beside the first (a bell's overtone, a honky-tonk piano's twin)
	  echo     true sends it through the one shared echo (a dotted eighth late)

	The rows of Sounds.luau use the same words.
]]

return {
	-- struck
	marimba = { sample = "bar", gain = 1.4 },
	musicbox = {
		sample = "bar",
		gain = 1.5,
		filter = { "Highpass12dB", 400 },
		twin = { 19, 0.25 },
		echo = true,
	},
	glock = { sample = "bar", gain = 1.6, semis = 12, filter = { "Highpass12dB", 700 } },
	bell = { sample = "bar", gain = 1.4, twin = { 7.02, 0.3 }, echo = true },
	piano = {
		sample = "bar",
		gain = 0.91,
		filter = { "Highpass12dB", 250 },
		twin = { 0.16, 0.8 },
	},
	ukulele = { sample = "bar", gain = 1.6, filter = { "Bandpass", 900, 0.6 } },
	harp = { sample = "bar", gain = 1.4, echo = true },
	bubble = { sample = "bar", gain = 1.4, slide = { -5, 0.07 } },
	-- blown and sung
	ocarina = {
		sample = "sine",
		gain = 0.94,
		attack = 0.03,
		release = 0.09,
		slide = { -0.7, 0.05 },
		echo = true,
	},
	organ = {
		sample = "vowel",
		gain = 0.21,
		attack = 0.01,
		release = 0.05,
		filter = { "Lowpass12dB", 2600 },
	},
	choir = {
		sample = "vowel",
		gain = 0.22,
		attack = 0.12,
		release = 0.3,
		filter = { "Lowpass12dB", 1300 },
		echo = true,
	},
	hum = {
		sample = "vowel",
		gain = 0.49,
		attack = 0.35,
		release = 0.5,
		filter = { "Lowpass12dB", 520 },
	},
	glass = { sample = "sine", gain = 2.1, attack = 0.4, release = 0.6, echo = true },
	-- low
	round = { sample = "bar", gain = 1.9, filter = { "Lowpass12dB", 1100 } },
	wobble = {
		sample = "bar",
		gain = 1.7,
		slide = { 4, 0.09 },
		filter = { "Lowpass12dB", 1400 },
	},
	-- struck without a note
	kick = {
		sample = "boom",
		gain = 1,
		pitch = 1.15,
		long = 0.13,
		filter = { "Lowpass12dB", 900 },
	},
	soft = { sample = "thump", gain = 5.9, pitch = 0.7, filter = { "Lowpass12dB", 500 } },
	tom = { sample = "thump", gain = 4.9, pitch = 0.95 },
	clap = {
		sample = "crack",
		gain = 1.2,
		pitch = 1.1,
		long = 0.06,
		filter = { "Bandpass", 1700, 0.7 },
	},
	snap = {
		sample = "crack",
		gain = 1.8,
		pitch = 2,
		long = 0.03,
		filter = { "Bandpass", 2600, 1.2 },
	},
	brush = {
		sample = "hiss",
		gain = 1.3,
		pitch = 1.3,
		long = 0.09,
		filter = { "Highpass12dB", 2500 },
	},
	hat = {
		sample = "hiss",
		gain = 2.1,
		pitch = 1.9,
		long = 0.05,
		filter = { "Highpass12dB", 7000 },
	},
	shaker = {
		sample = "hiss",
		gain = 2.5,
		pitch = 1.5,
		long = 0.04,
		filter = { "Highpass12dB", 5000 },
	},
	tick = {
		sample = "crack",
		gain = 1.5,
		pitch = 3,
		long = 0.02,
		filter = { "Highpass12dB", 6000 },
	},
	block = { sample = "bar", gain = 1.7, pitch = 2.27, long = 0.02, release = 0.02 },
	clop = {
		sample = "bar",
		gain = 1.7,
		pitch = 1.5,
		long = 0.02,
		release = 0.025,
		slide = { 3, 0.02 },
	},
	drip = {
		sample = "bar",
		gain = 1.5,
		pitch = 3,
		slide = { -9, 0.06 },
		long = 0.05,
		echo = true,
	},
	roll = { sample = "crack", gain = 1.1, pitch = 1.5, long = 0.035, filter = { "Bandpass", 1300, 0.6 } },
	-- over the bar line
	crash = {
		sample = "hiss",
		gain = 1.1,
		pitch = 1.4,
		long = 0.9,
		release = 0.7,
		filter = { "Highpass12dB", 3500 },
	},
	splash = { sample = "splash", gain = 0.67, pitch = 1.2, long = 1, release = 0.6 },
	chimes = {
		sample = "bar",
		gain = 1.5,
		pitch = 5.35, -- C7
		twin = { 7.02, 0.6 },
		echo = true,
	},
}
