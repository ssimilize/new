--# selene: allow(mixed_table)
--[[
	Sounds: every effect sound of the game. NOBODY HAS HEARD THEM YET: keep each choice in this one table and tick
	it off in tools/listen.md.

	A sound is a list of layers that start together. A layer uses the words of Instruments.luau, and
	  id       a public sound by Roblox (engine-facts.md section 5), instead of `sample`
	  delay    seconds after the start            midi    the note, for a sample with a pitch: always C major;
	                                                      Sound.luau moves it into the key of the song
	and the sound itself may have
	  pick     { layer, layer, ... }: one of these joins in, never the same twice in a row
	  vary     random pitch up and down of the noises, as a share (0.04)
	  duck     { volume, seconds }: the music steps back
	  loud     brings the built-in layers to the loudness of their kind (audio/studio/shelf.py measures and writes it)
	  far      studs at which it is half as loud, for sounds with a place (40)
	  big      true: takes a voice from another sound when all are busy
	  says     { what, volume, often = 0.4 }: the pet who does it also says something in her own voice (Voices.luau);
	           alone = true: that is all there is to hear

	  baby     { layer, ... }: what is heard instead with { baby = true }: the way a trick ends for a baby
	  sung     of a layer: its `bend` is a tune, so it only moves by a fourth, a fifth or an octave and stays in the key

	Every sound with a public id also has a layer of a built-in file, so it still answers when the id is gone.
	  make     fn(options, take) -> { layers = { ... }, ... }: a sound that depends on a body (Sizes.luau, Wilds.luau)

	The own sounds of the 36 pets' tricks and of the twelve finales stand in Jokes.luau, those of the hero's awakenings in
	Awakes.luau.
]]

local Awakes = require(script.Parent.Awakes)
local Jokes = require(script.Parent.Jokes)
local Sizes = require(script.Parent.Sizes)
local Wilds = require(script.Parent.Wilds)

local function bar(midi: number, delay: number?, gain: number?, long: number?): any
	return {
		sample = "bar",
		midi = midi,
		delay = delay,
		gain = 1.1 * (gain or 1),
		long = long,
		release = 0.06,
	}
end
local function public(id: number, gain: number?, pitch: number?, delay: number?): any
	return { id = id, gain = gain, pitch = pitch, delay = delay }
end
local function noise(gain: number, pitch: number, long: number, above: number, delay: number?): any
	return {
		sample = "hiss",
		gain = gain,
		pitch = pitch,
		long = long,
		release = long,
		delay = delay,
		filter = { "Highpass12dB", above },
	}
end
local function snap(gain: number, pitch: number, delay: number?): any -- a crack: wood, shell, ice
	return {
		sample = "crack",
		gain = gain,
		pitch = pitch,
		long = 0.04,
		delay = delay,
		filter = { "Highpass12dB", 900 },
	}
end
local function deep(gain: number, pitch: number, long: number, delay: number?): any -- a blow you feel
	return {
		sample = "boom",
		gain = gain,
		pitch = pitch,
		long = long,
		release = long,
		delay = delay,
		filter = { "Lowpass12dB", 700 },
	}
end
local function thump(gain: number, pitch: number, delay: number?): any
	return { sample = "thump", gain = gain, pitch = pitch, delay = delay }
end
local function voice(
	midi: number,
	slide: number,
	long: number,
	gain: number?,
	delay: number?
): any -- a little throat
	return {
		sample = "vowel",
		midi = midi,
		slide = { slide, long },
		long = long,
		attack = 0.02,
		release = 0.08,
		gain = 0.3 * (gain or 1),
		delay = delay,
		filter = { "Lowpass12dB", 1800 },
	}
end
local function sweep(
	midi: number,
	slide: number,
	long: number,
	gain: number?,
	delay: number?
): any -- a clean slide
	return {
		sample = "sine",
		midi = midi,
		slide = { slide, long },
		long = long,
		attack = 0.03,
		release = 0.12,
		gain = 0.7 * (gain or 1),
		delay = delay,
	}
end

-- A call with a mouth: goose, cow, horn. `line` = { { seconds, semitones }, ... }, `shut` how closed it begins.
local function call(
	sample: string,
	midi: number,
	long: number,
	line: any,
	hz: number,
	gain: number,
	delay: number?
): any
	return {
		sample = sample,
		midi = midi,
		gain = gain,
		bend = line,
		swell = { { 0, 0 }, { math.min(0.04, long * 0.2), 1 }, { long * 0.7, 0.8 }, { long, 0 } },
		mouth = { { 0, hz * 0.35 }, { long * 0.35, hz }, { long, hz * 0.4 } },
		filter = { "Lowpass12dB", hz },
		long = long,
		delay = delay,
	}
end
-- Wood under a load: the knocks are a tone too low to be one.
local function groan(midi: number, line: any, long: number, gain: number): any
	return {
		sample = "reed",
		midi = midi,
		gain = gain,
		bend = line,
		shake = { 19, 0.7 },
		swell = { { 0, 0 }, { 0.05, 1 }, { long, 0 } },
		filter = { "Bandpass", 700, 1.2 },
		long = long,
	}
end
local function says(what: string, volume: number?, often: number?): any
	return { what, volume or 1, often = often or 1, alone = often == nil }
end

local Sounds: { [string]: any } = {
	-- ─── The interface ───────────────────────────────────────────────────────────────
	tap = {
		loud = 1.41,
		bar(84, 0, 0.35, 0.02),
		pick = { public(15675032796, 0.5), public(15675059323, 0.4), public(16480568821, 0.4) },
	},
	press = { loud = 1.05, thump(2, 1.7), bar(72, 0, 0.35, 0.03) },
	release = { loud = 1.46, bar(79, 0, 0.3, 0.03) },
	back = { loud = 1.21, bar(79, 0, 0.5, 0.05), bar(72, 0.06, 0.5, 0.06), vary = 0 },
	open = { loud = 1.42, public(15675037413, 0.4), bar(72, 0, 0.4, 0.05), bar(79, 0.06, 0.45), vary = 0 },
	close = { loud = 1.5, public(17208405682, 0.3), bar(79, 0, 0.4, 0.05), bar(72, 0.06, 0.4), vary = 0 },
	tab = { loud = 1.51, bar(76, 0, 0.4, 0.03), noise(0.4, 2, 0.02, 5000) },
	toggle = { loud = 1.15, bar(79, 0, 0.4, 0.03), bar(84, 0.05, 0.4, 0.04), vary = 0 },
	error = {
		loud = 0.6,
		public(17208353912, 0.35),
		voice(57, -3, 0.16, 0.8),
		bar(69, 0, 0.75, 0.05),
		bar(65, 0.11, 0.75, 0.06),
		vary = 0.02,
	},
	toast = { loud = 1.29, public(17208361335, 0.35), bar(79, 0, 0.5), bar(84, 0.09, 0.5), vary = 0 },
	count = { loud = 1.33, bar(88, 0, 0.25, 0.015) },
	unlock = {
		loud = 1.12,
		bar(72, 0, 0.8),
		bar(76, 0.08, 0.8),
		bar(79, 0.16, 0.8),
		bar(84, 0.24, 1),
		noise(0.6, 1.6, 0.3, 6000, 0.24),
		vary = 0,
	},
	page = { loud = 1.11, public(15675037413, 0.6), noise(0.7, 1.2, 0.08, 2500) },
	sticker = { loud = 1.04, thump(4, 1.3), snap(0.7, 1.6), bar(84, 0.05, 0.6) },

	-- ─── Stars, rings, chain ─────────────────────────────────────────────────────────
	tick = { loud = 2.58, bar(96, 0, 0.3, 0.012), noise(0.35, 2.2, 0.012, 7000) }, -- the instant answer under Sound:Note
	star = { loud = 2.41, bar(91, 0, 0.55, 0.06), bar(96, 0.03, 0.35) },
	clink = {
		loud = 2.25,
		bar(100, 0, 0.5, 0.01),
		bar(107, 0, 0.25, 0.02),
		noise(0.25, 2.4, 0.015, 8000),
		vary = 0.05,
	}, -- on glass
	coin = {
		loud = 1.75,
		bar(88, 0, 0.55, 0.04),
		bar(93, 0.05, 0.7),
		pick = { public(17208319162, 0.25), public(127645268874265, 0.2) },
	},
	pour = { loud = 1.86, bar(84, 0, 0.35, 0.03), noise(0.3, 2, 0.02, 6000), vary = 0.12 },
	jar = {
		loud = 1.6,
		bar(84, 0, 0.8),
		bar(91, 0.02, 0.6),
		bar(96, 0.05, 0.6),
		public(16480570986, 0.3),
		vary = 0,
	},
	ring = { loud = 1.85, noise(0.8, 1.4, 0.09, 3000), bar(84, 0, 0.4) },
	miss = {
		loud = 2.93, -- never the same joke twice in a row
		noise(0.25, 0.8, 0.06, 1200),
		pick = {
			{ -- a spring: boing
				sample = "sine",
				midi = 60,
				gain = 0.6,
				vibrato = { 3, 15, 0 },
				bend = { { 0, 0 }, { 0.4, -7 } },
				decay = 0.16,
				long = 0.42,
				release = 0.05,
			},
			{ -- wah-waah
				sample = "nose",
				midi = 64,
				gain = 2.2,
				bend = { { 0, 0 }, { 0.14, 0 }, { 0.16, -1 }, { 0.42, -4 } },
				swell = { { 0, 0 }, { 0.02, 1 }, { 0.12, 0.7 }, { 0.14, 0.1 }, { 0.17, 1 }, { 0.42, 0 } },
				mouth = { { 0, 600 }, { 0.07, 1900 }, { 0.14, 600 }, { 0.24, 1900 }, { 0.42, 500 } },
				filter = { "Lowpass12dB", 1500 },
				long = 0.42,
			},
			{ -- a plop upwards, as if she had swallowed it
				sample = "sine",
				midi = 57,
				gain = 0.8,
				bend = { { 0, 0 }, { 0.07, -4 }, { 0.17, 14 } },
				swell = { { 0, 0.4 }, { 0.06, 1 }, { 0.17, 0 } },
				long = 0.17,
			},
		},
	},
	chain = { loud = 1.69, bar(79, 0, 0.7), bar(84, 0.06, 0.7), bar(88, 0.12, 0.8), vary = 0 },
	fever = {
		loud = 1.16,
		bar(72, 0, 0.9),
		bar(76, 0.06, 0.9),
		bar(79, 0.12, 0.9),
		bar(84, 0.18, 1),
		bar(88, 0.24, 1),
		noise(1.2, 1, 0.5, 4000),
		public(15675043410, 0.4),
		vary = 0,
		big = true,
	},
	feverEnd = { loud = 1.5, sweep(79, 5, 0.4, 0.5), noise(0.5, 0.8, 0.3, 2000) },

	-- ─── The jump ────────────────────────────────────────────────────────────────────
	jump = {
		loud = 1.71,
		{ sample = "hop", gain = 3, pitch = 1 },
		public(12222124, 0.4),
		noise(0.5, 1.2, 0.08, 1500),
		says = says("effort", 0.6, 0.4),
	},
	creak = {
		loud = 5.13, -- wood sticks and slips: quick knocks that become a groan
		{ sample = "scrape", gain = 6, pitch = 0.6, filter = { "Bandpass", 500, 1 } },
		groan(31, { { 0, 0 }, { 0.2, 5 }, { 0.42, -2 } }, 0.42, 1),
	},
	bend = {
		loud = 7.89,
		{ sample = "scrape", gain = 6, pitch = 0.42, filter = { "Bandpass", 380, 1 } },
		groan(27, { { 0, 0 }, { 0.5, 7 } }, 0.5, 0.8),
	},
	land = { loud = 0.961, thump(5, 0.9), noise(0.9, 0.7, 0.12, 900), bar(60, 0, 0.35, 0.05) },
	thud = {
		loud = 1.04,
		deep(1.1, 0.9, 0.16),
		thump(5, 0.6),
		noise(0.7, 0.6, 0.2, 700, 0.03),
		far = 90,
		big = true,
	},
	bang = {
		loud = 0.805, -- the plank snaps up
		deep(1.4, 0.7, 0.3),
		snap(1.6, 0.8),
		public(12222103, 0.6),
		noise(1.4, 0.8, 0.6, 700, 0.04),
		bar(84, 0.02, 0.6),
		far = 200,
		big = true,
	},
	launch = {
		loud = 0.916,
		public(12222065, 0.5),
		noise(1.6, 0.6, 0.9, 500),
		sweep(60, -24, 0.7, 0.4),
		big = true,
	},
	perfect = {
		loud = 1.69,
		bar(84, 0, 0.9),
		bar(88, 0.05, 0.9),
		bar(91, 0.1, 1),
		bar(96, 0.15, 0.7),
		vary = 0,
		big = true,
	},
	great = { loud = 1.71, bar(79, 0, 0.8), bar(84, 0.06, 0.9), vary = 0 },
	good = { loud = 2.26, bar(76, 0, 0.7), vary = 0 },
	fullbeat = {
		loud = 1.33,
		bar(72, 0, 1),
		bar(79, 0, 0.8),
		bar(84, 0.1, 1),
		bar(88, 0.2, 1),
		bar(91, 0.3, 1),
		bar(96, 0.4, 1),
		noise(1.4, 1, 0.8, 4000, 0.1),
		vary = 0,
		big = true,
		duck = { 0.5, 0.8 },
	},

	-- ─── The flight ──────────────────────────────────────────────────────────────────
	whoosh = {
		loud = 0.993,
		noise(1.1, 0.8, 0.14, 700),
		pick = {
			public(15675024286, 0.5),
			public(15675028888, 0.5),
			public(15674975792, 0.5),
			public(15675012262, 0.5),
		},
	},
	fall = { loud = 1.12, sweep(84, 14, 0.9, 0.5), noise(0.5, 0.5, 0.6, 500) },
	bump = {
		loud = 1.42,
		thump(5, 1.2),
		noise(0.6, 1.1, 0.06, 1500),
		says = says("surprised", 0.9, 0.99),
		big = true,
	},
	floor = {
		loud = 0.714, -- through the ceiling into a new world
		deep(1, 1, 0.2),
		noise(1.6, 0.9, 0.5, 1200),
		bar(72, 0, 0.8),
		bar(79, 0, 0.8),
		bar(84, 0.06, 1),
		vary = 0,
		big = true,
	},
	rocket = {
		loud = 0.659,
		deep(0.9, 1.3, 0.18),
		noise(1.2, 1, 0.3, 900),
		public(12222095, 0.35),
		bar(79, 0, 0.6),
	},
	record = {
		loud = 1.81,
		bar(79, 0, 0.9),
		bar(84, 0.12, 0.9),
		bar(88, 0.24, 0.9),
		bar(91, 0.36, 1),
		public(12222253, 0.4),
		vary = 0,
		big = true,
	},
	parachute = {
		lands = true, -- in a dive the song turns to its landing page with it
		loud = 0.855,
		noise(1.4, 0.7, 0.2, 500),
		thump(5, 1),
		snap(0.5, 0.7),
	},
	bullseye = {
		loud = 1.24,
		deep(0.7, 1.2, 0.12),
		bar(84, 0, 1),
		bar(88, 0.04, 1),
		bar(91, 0.08, 1),
		bar(96, 0.14, 1),
		noise(1, 1.2, 0.5, 4500, 0.05),
		vary = 0,
		big = true,
		duck = { 0.4, 0.6 },
	},
	thunder = {
		loud = 0.965,
		snap(1.6, 0.7),
		{ sample = "rumble", gain = 1, pitch = 0.6, long = 1.4, release = 1.2 },
		far = 300,
		big = true,
	},

	-- ─── The twelve tricks (content/Tricks) ──────────────────────────────────────────
	["trick.bolt"] = { loud = 1.08, snap(1.3, 1.3), sweep(96, -24, 0.16, 0.6), noise(1, 1.8, 0.2, 3000) },
	["trick.updraft"] = { loud = 0.657, noise(1.6, 0.7, 0.5, 600), sweep(76, -16, 0.5, 0.6) },
	["trick.copy"] = { loud = 1.46, voice(72, -3, 0.1, 1), voice(72, -3, 0.1, 0.6, 0.14), bar(84, 0.14, 0.5) },
	["trick.comet"] = {
		loud = 0.776,
		noise(1.6, 0.9, 0.6, 900),
		deep(0.7, 1.5, 0.2),
		bar(84, 0, 0.8),
		bar(91, 0.08, 0.8),
	},
	["trick.bubble"] = {
		loud = 2.86,
		sweep(72, -12, 0.14, 0.8),
		sweep(79, -12, 0.12, 0.6, 0.12),
		public(17208204604, 0.4),
	},
	["trick.float"] = {
		loud = 2.16,
		sweep(67, -7, 0.35, 0.6),
		sweep(72, -7, 0.35, 0.5, 0.08),
		sweep(76, -7, 0.35, 0.5, 0.16),
	},
	["trick.blackhole"] = {
		loud = 1.33,
		sweep(48, 24, 0.7, 1),
		{ sample = "rumble", gain = 0.5, pitch = 0.5, long = 0.6, attack = 0.4 },
	},
	["trick.slam"] = { loud = 0.876, deep(1.5, 0.8, 0.25), snap(1.2, 0.7), thump(5, 0.6), big = true },
	["trick.lasso"] = {
		loud = 1.15,
		noise(0.9, 1.5, 0.08, 2000),
		noise(0.9, 1.7, 0.08, 2000, 0.12),
		snap(0.9, 1.4, 0.26),
		public(15675062723, 0.3),
	},
	["trick.cloud"] = { loud = 1.24, sweep(84, 12, 0.6, 0.5), noise(0.6, 0.5, 0.5, 500) },
	["trick.bloom"] = {
		loud = 1.59,
		bar(84, 0, 0.7),
		bar(88, 0.05, 0.7),
		bar(91, 0.1, 0.7),
		bar(88, 0.15, 0.5),
		noise(0.5, 1.6, 0.3, 6000),
	},
	["trick.echo"] = {
		loud = 1.74,
		bar(79, 0, 0.9),
		bar(79, 0.1875, 0.5),
		bar(79, 0.375, 0.28),
		sweep(79, -5, 0.2, 0.3),
	},
	duet = {
		loud = 1.42,
		bar(76, 0, 0.9),
		bar(79, 0, 0.9),
		bar(84, 0.08, 1),
		bar(88, 0.08, 0.9),
		vary = 0,
		big = true,
	},
	ready = { loud = 1.73, bar(84, 0, 0.4, 0.05), bar(91, 0.06, 0.45), vary = 0 }, -- a trick button is full again

	-- ─── Eggs ────────────────────────────────────────────────────────────────────────
	wobble = { loud = 0.993, bar(57, 0, 0.7, 0.05), bar(60, 0.12, 0.7, 0.05), thump(2, 1.4, 0.12) },
	crack = { loud = 1.15, snap(1.4, 1.2), snap(0.8, 1.9, 0.05), thump(3, 1.5), public(9120826936, 0.4) },
	charge = { loud = 1.16, sweep(72, -12, 0.5, 0.5), noise(0.8, 1.6, 0.4, 5000), snap(0.7, 2, 0.4) },
	hatch = {
		loud = 0.959,
		snap(1.5, 0.9),
		noise(1, 1.1, 0.25, 2000),
		bar(72, 0.05, 0.9),
		bar(76, 0.1, 0.9),
		bar(79, 0.15, 1),
		vary = 0,
		big = true,
	},
	rare = {
		loud = 1.3,
		bar(72, 0, 0.9),
		bar(76, 0.09, 0.9),
		bar(79, 0.18, 0.9),
		bar(83, 0.27, 0.9),
		bar(88, 0.36, 1),
		noise(1, 1.4, 0.8, 5000, 0.1),
		vary = 0,
		big = true,
		duck = { 0.25, 1.2 },
	},
	legendary = {
		loud = 0.765, -- after the silence
		deep(1.6, 0.6, 0.35),
		bar(60, 0, 1),
		bar(72, 0, 1),
		bar(79, 0.02, 1),
		bar(84, 0.12, 1),
		bar(88, 0.24, 1),
		bar(91, 0.36, 1),
		bar(96, 0.48, 1),
		noise(1.8, 0.9, 1.1, 3500),
		public(12222253, 0.5, 1, 0.5),
		vary = 0,
		big = true,
		duck = { 0, 2.5 },
	},
	breath = { loud = 0.845, sweep(48, -12, 0.7, 0.5), noise(0.7, 0.4, 0.5, 300) }, -- before it

	-- ─── Pets ────────────────────────────────────────────────────────────────────────
	eat = {
		loud = 1.06,
		snap(0.7, 1.7),
		pick = { snap(0.5, 1.4, 0.07), snap(0.5, 2, 0.06), thump(2, 1.9, 0.06) },
		says = says("eats", 0.7, 0.4),
	},
	gulp = { loud = 1.59, sweep(55, 9, 0.12, 1.2), thump(2, 1.1, 0.08), vary = 0.08 },
	burp = {
		loud = 1.02,
		voice(43, -4, 0.3, 1.2),
		voice(38, 3, 0.26, 0.7, 0.02),
		call("nose", 57, 0.32, { { 0, 0 }, { 0.12, 4 }, { 0.32, -5 } }, 1000, 6.5), -- the part a phone can play
		sweep(48, 7, 0.09, 0.6, 0.26),
		vary = 0.12,
	},
	grow = {
		loud = 1.08,
		sweep(60, -7, 0.3, 0.7),
		sweep(67, -7, 0.3, 0.5, 0.05),
		thump(3, 0.9, 0.25),
		says = says("surprised", 0.6, 0.3),
	},
	evolve = {
		loud = 0.77,
		deep(1.5, 0.7, 0.35),
		snap(1, 0.8),
		bar(67, 0, 1),
		bar(72, 0.06, 1),
		bar(76, 0.12, 1),
		bar(79, 0.18, 1),
		bar(84, 0.28, 1),
		noise(1.6, 0.9, 0.9, 2500),
		vary = 0,
		big = true,
		duck = { 0.1, 1.8 },
	},
	["step.light"] = { loud = 1.16, thump(1.6, 1.8), vary = 0.1, far = 20 },
	["step.heavy"] = { loud = 0.974, thump(4.5, 0.8), deep(0.3, 1.2, 0.06), vary = 0.07, far = 50 },
	["step.giant"] = {
		loud = 0.86,
		deep(1.1, 0.75, 0.2),
		thump(5, 0.5),
		noise(0.4, 0.5, 0.2, 500, 0.04),
		vary = 0.05,
		far = 130,
	},
	squeak = { says = says("squeak") },
	purr = { says = says("purr") },
	snore = { says = says("snore", 0.8) },
	yawn = { says = says("yawn") },
	sneeze = { says = says("sneeze") },
	cheer = { says = says("happy") },
	asks = { says = says("asks", 0.8) }, -- she wants something
	proud = { says = says("proud") }, -- look at me
	sad = { says = says("sad", 0.8) }, -- for one second, never longer
	giggle = { says = says("giggle") }, -- tickled
	surprised = { says = says("surprised") }, -- oh!
	effort = { says = says("effort") }, -- hnnng: lifts, pushes, throws
	heart = { loud = 1.29, bar(79, 0, 0.5, 0.06), bar(83, 0.08, 0.5, 0.08), vary = 0 },

	-- ─── Things ──────────────────────────────────────────────────────────────────────
	pop = { loud = 1.77, sweep(79, -14, 0.05, 1), snap(0.4, 2.2), public(15675055424, 0.35) },
	bubble = {
		loud = 2.22,
		sweep(76, -10, 0.09, 0.8),
		pick = { sweep(84, -12, 0.07, 0.5, 0.08), sweep(79, -9, 0.07, 0.5, 0.1), public(17208204604, 0.3) },
	},
	splash = {
		loud = 1.04,
		{ sample = "splash", gain = 0.9, pitch = 1.1, long = 0.9, release = 0.5 },
		public(12222054, 0.4),
	},
	splat = { loud = 1.03, noise(1.2, 0.6, 0.06, 400), thump(4, 1), public(12222152, 0.45) },
	rip = {
		loud = 0.757,
		noise(1.4, 1.3, 0.05, 1500),
		noise(1.4, 1.6, 0.05, 1800, 0.06),
		noise(1.2, 1.9, 0.06, 2000, 0.11),
	},
	shatter = {
		loud = 1.05,
		snap(1.5, 1.6),
		noise(1.2, 1.9, 0.2, 5000),
		bar(96, 0.02, 0.4),
		bar(93, 0.06, 0.4),
		bar(91, 0.11, 0.3),
		public(12222005, 0.4),
	},
	bell = {
		loud = 1.2,
		{ sample = "bar", midi = 84, gain = 1.2, twin = { 7.02, 0.4 } },
		public(16480570779, 0.3),
		vary = 0.01,
	},
	wood = { loud = 1.23, thump(4, 1.4), bar(60, 0, 0.6, 0.02) },
	rustle = { loud = 1.03, noise(0.6, 0.9, 0.12, 2500), noise(0.5, 1.1, 0.1, 2500, 0.1), vary = 0.15 },
	bounce = { loud = 1.4, sweep(60, -10, 0.14, 1), public(12222124, 0.35), thump(2, 1.3) },
	birth = {
		loud = 1.12, -- a pet leaves for the stars
		sweep(72, -24, 1.2, 0.6),
		noise(1.8, 0.8, 1.4, 2000),
		bar(72, 0.9, 1),
		bar(79, 1, 1),
		bar(84, 1.1, 1),
		bar(91, 1.25, 1),
		vary = 0,
		big = true,
		duck = { 0.15, 3 },
	},

	-- ─── Small answers that were missing ─────────────────────────────────────────────
	tally = { loud = 2.3, bar(76, 0, 0.7, 0.04), noise(0.3, 2, 0.02, 6000) }, -- a line of the result slaps in; play it with a rising pitch
	fanfare = {
		loud = 1.5, -- every star of a course: short and shining
		bar(79, 0, 0.9),
		bar(79, 0.125, 0.8, 0.08),
		bar(84, 0.25, 1),
		bar(88, 0.25, 0.8),
		bar(91, 0.375, 1),
		noise(0.8, 1.5, 0.5, 6000, 0.25),
		big = true,
	},
	aim = { loud = 2.84, bar(84, 0, 0.6, 0.03), sweep(72, -4, 0.05, 0.25) }, -- the ring closes: four of them, each higher
	near = { loud = 2.32, sweep(67, 2, 0.1, 0.7), bar(64, 0.08, 0.5, 0.05) }, -- almost: a shrug in two notes
	nope = {
		loud = 1.14, -- not now: a hollow knock, twice
		{ sample = "bar", midi = 55, gain = 1, long = 0.04, release = 0.03 },
		{ sample = "bar", midi = 52, gain = 0.9, long = 0.05, release = 0.04, delay = 0.1 },
	},
	rule = {
		loud = 1.49, -- the sky has a rule of its own now
		{ sample = "sine", midi = 72, gain = 0.6, decay = 0.6, long = 1.4, twin = { 0.12, 0.6 } },
		{ sample = "sine", midi = 79, gain = 0.4, decay = 0.5, long = 1.2, delay = 0.12 },
		noise(0.4, 0.9, 0.5, 3000, 0.05),
		far = 200,
	},
	blip = { loud = 1.61, bar(88, 0, 0.6, 0.02), sweep(76, -7, 0.06, 0.4) }, -- one of many gates in a row
	rewind = { loud = 0.79, sweep(60, -19, 0.5, 0.5), noise(0.9, 0.7, 0.35, 900), bar(72, 0.5, 0.5) }, -- taken back, nothing lost
	weather = {
		loud = 1.14,
		noise(1, 1.7, 0.18, 4000),
		sweep(91, -19, 0.22, 0.45),
		bar(79, 0.2, 0.8),
		bar(84, 0.27, 0.8),
	}, -- an egg drinks it
	poof = { loud = 1.31, noise(1, 0.9, 0.07, 500), sweep(62, 8, 0.12, 0.5) },
	slide = {
		loud = 1.23, -- whee, down a slide
		{
			sample = "sine",
			midi = 91,
			gain = 0.6,
			attack = 0.03,
			bend = { { 0, 0 }, { 0.75, -19 }, { 0.9, -14 } },
			vibrato = { 0.5, 9, 0 },
			long = 0.85,
			release = 0.08,
		},
		noise(0.4, 1.4, 0.4, 2500),
	},
	gust = {
		loud = 0.954,
		{
			sample = "hiss",
			pitch = 0.6,
			gain = 1,
			attack = 0.2,
			long = 0.45,
			release = 0.5,
			filter = { "Bandpass", 900, 0.8 },
			mouth = { { 0, 400 }, { 0.4, 1400 }, { 0.9, 500 } },
		},
	},
	deflate = {
		loud = 1.31, -- air goes out, with a small voice at the end
		noise(0.6, 1.1, 0.45, 1800),
		call("nose", 72, 0.6, { { 0, 0 }, { 0.5, -9 }, { 0.6, -14 } }, 1600, 1.6),
	},
	plink = { loud = 1.48, bar(91, 0, 0.7, 0.03), bar(98, 0.02, 0.25, 0.02) }, -- one star on the heap
	clunk = {
		loud = 0.749,
		thump(5, 0.8),
		{ sample = "bar", pitch = 0.55, gain = 1.2, long = 0.05 },
		snap(0.5, 0.8, 0.02),
	}, -- wood takes hold
	ratchet = {
		loud = 1.33, -- one tooth further
		{ sample = "crack", pitch = 1.7, gain = 0.8, long = 0.02, filter = { "Bandpass", 1800, 1 } },
		{ sample = "bar", pitch = 1.9, gain = 0.6, long = 0.015, release = 0.015, delay = 0.03 },
	},
	pick = { -- a thing leaves the ground, and is a little lighter than one thought
		loud = 0.71,
		noise(0.4, 1.2, 0.06, 2200),
		call("sine", 72, 0.7, { { 0, 0 }, { 0.12, 9 } }, 2600, 0.8),
	},
	lock = { -- a small padlock: in, and shut
		loud = 1.4,
		{ sample = "bar", pitch = 1.9, gain = 0.6, long = 0.015, release = 0.015 },
		{ sample = "bar", pitch = 0.9, gain = 1, long = 0.04, delay = 0.09 },
		snap(0.4, 1.3, 0.09),
	},
	click = { -- the camera opens its eye and shuts it
		loud = 2.07,
		{ sample = "crack", pitch = 1.9, gain = 0.7, long = 0.02, filter = { "Bandpass", 2300, 1 } },
		noise(0.3, 1.6, 0.05, 4200, 0.03),
		{
			sample = "crack",
			pitch = 1.4,
			gain = 0.8,
			long = 0.025,
			filter = { "Bandpass", 1500, 1 },
			delay = 0.1,
		},
	},
	unwrap = {
		loud = 0.858,
		noise(0.8, 1.5, 0.1, 3000),
		noise(0.6, 1.9, 0.08, 4000, 0.12),
		bar(79, 0.24, 0.8),
		bar(84, 0.32, 0.9),
		bar(88, 0.4, 0.9),
	},
	alarm = {
		loud = 1.58, -- the clock with two bells
		{ sample = "sine", midi = 91, gain = 0.7, shake = { 16, 0.95 }, long = 0.5, release = 0.15 },
		{ sample = "sine", midi = 96, gain = 0.5, shake = { 16, 0.95 }, long = 0.5, release = 0.15 },
		{
			sample = "sine",
			midi = 91,
			gain = 0.6,
			shake = { 16, 0.95 },
			long = 0.4,
			release = 0.3,
			delay = 0.65,
		},
	},
	roll = {
		loud = 1.45, -- a cup of clay rolls away
		{
			sample = "bar",
			pitch = 1.3,
			gain = 0.9,
			long = 0.7,
			release = 0.3,
			loop = false,
			shake = { 14, 0.9 },
		},
		thump(1.6, 1.8, 0.1),
		thump(1.3, 1.9, 0.24),
		thump(1.1, 2, 0.36),
		thump(0.8, 2.1, 0.46),
		thump(0.6, 2.2, 0.54),
	},
	spin = {
		loud = 1.52, -- a lid like a coin on a table: faster, lower, still
		{
			sample = "sine",
			midi = 88,
			gain = 0.6,
			shake = { 11, 0.9 },
			bend = { { 0, 0 }, { 0.9, -3 } },
			swell = { { 0, 1 }, { 0.7, 0.6 }, { 0.9, 0 } },
			long = 0.9,
		},
		snap(0.6, 1.4, 0.9),
	},
	flick = { loud = 0.912, snap(0.8, 2), sweep(84, -9, 0.06, 0.5) },
	honk = {
		loud = 3.17, -- geese
		call("nose", 65, 0.16, { { 0, -2 }, { 0.05, 1 }, { 0.16, -1 } }, 1500, 3),
		call("nose", 62, 0.2, { { 0, -2 }, { 0.06, 1 }, { 0.2, -3 } }, 1300, 2.6, 0.2),
		vary = 0.08,
		far = 90,
	},
	flap = {
		loud = 1.54,
		noise(0.8, 0.8, 0.04, 700),
		noise(0.7, 0.9, 0.04, 700, 0.11),
		noise(0.6, 1, 0.04, 700, 0.21),
	},
	moo = {
		loud = 0.878,
		call("horn", 45, 0.95, { { 0, -3 }, { 0.2, 2 }, { 0.6, 2 }, { 0.95, -4 } }, 1300, 0.8),
		far = 120,
	},
	ding = {
		loud = 1.66,
		{ sample = "sine", midi = 96, gain = 0.7, decay = 0.35, long = 0.9 },
		{ sample = "sine", midi = 103, gain = 0.25, decay = 0.2, long = 0.5 },
	},
	sizzle = {
		loud = 1.63,
		{
			sample = "hiss",
			pitch = 1.9,
			gain = 0.8,
			attack = 0.03,
			long = 0.4,
			release = 0.4,
			shake = { 27, 0.5 },
			filter = { "Highpass12dB", 4500 },
		},
	},
	chuff = {
		loud = 1.86, -- a small steam engine, two strokes
		noise(1, 0.7, 0.06, 500),
		noise(0.8, 0.8, 0.06, 500, 0.25),
		call("pipe", 76, 0.3, { { 0, -1 }, { 0.1, 0 }, { 0.3, 0 } }, 2200, 0.35, 0.5),
		far = 90,
	},
	clank = {
		loud = 1.3,
		snap(1, 0.9),
		{ sample = "sine", pitch = 3.1, gain = 0.3, decay = 0.08, long = 0.25, shake = { 45, 0.6 } },
		thump(3, 1),
	},
	sweep = { loud = 0.859, noise(1, 0.45, 0.25, 250), sweep(43, 5, 0.4, 0.5), far = 120 }, -- something as big as a house goes past
	sniff = { loud = 1.05, noise(0.5, 1.2, 0.05, 1800), noise(0.6, 1.4, 0.07, 1800, 0.16) },

	-- ─── Loops, for Sound:Loop ───────────────────────────────────────────────────────
	wind = { { sample = "wind", loop = true, gain = 3, pitch = 1 } },
	rain = {
		{ sample = "hiss", loop = true, gain = 0.35, pitch = 1.1, filter = { "Highpass12dB", 1500 } },
	},
	fire = {
		{ sample = "water", loop = true, gain = 3, pitch = 0.7, filter = { "Lowpass12dB", 1800 } },
	},
}

for _, own in { Jokes, Awakes, Sizes.Rows, Wilds.Rows } do
	for name, sound in own do
		Sounds[name] = sound
	end
end

return Sounds
