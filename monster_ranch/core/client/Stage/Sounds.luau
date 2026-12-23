--# selene: allow(mixed_table)
--[[
	Sounds: every effect sound of the game. NOBODY HAS HEARD THEM YET: keep each choice in this one table and tick
	it off in tools/listen.md.

	A sound is a list of layers that start together. A layer uses the words of Instruments.luau, and
	  id       a public sound by Roblox (engine-facts.md section 5), instead of `sample`
	  delay    seconds after the start            midi    the note, for a sample with a pitch: always C major,
	                                                      the key of the music
	and the sound itself may have
	  pick     { layer, layer, ... }: one of these joins in, never the same twice in a row
	  vary     random pitch up and down, as a share (0.04); 0 for tunes
	  duck     { volume, seconds }: the music steps back
	  far      studs at which it is half as loud, for sounds with a place (40)
	  big      true: takes a voice from another sound when all are busy

	Every sound with a public id also has a layer of a built-in file, so it still answers when the id is gone.
]]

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

local Sounds: { [string]: any } = {
	-- ─── The interface ───────────────────────────────────────────────────────────────
	tap = {
		bar(84, 0, 0.35, 0.02),
		pick = { public(15675032796, 0.5), public(15675059323, 0.4), public(16480568821, 0.4) },
	},
	press = { thump(2, 1.7), bar(72, 0, 0.35, 0.03) },
	release = { bar(79, 0, 0.3, 0.03) },
	back = { bar(79, 0, 0.5, 0.05), bar(72, 0.06, 0.5, 0.06), vary = 0 },
	open = { public(15675037413, 0.4), bar(72, 0, 0.4, 0.05), bar(79, 0.06, 0.45), vary = 0 },
	close = { public(17208405682, 0.3), bar(79, 0, 0.4, 0.05), bar(72, 0.06, 0.4), vary = 0 },
	tab = { bar(76, 0, 0.4, 0.03), noise(0.4, 2, 0.02, 5000) },
	toggle = { bar(79, 0, 0.4, 0.03), bar(84, 0.05, 0.4, 0.04), vary = 0 },
	error = { public(17208353912, 0.35), voice(57, -3, 0.16, 0.8), vary = 0.02 },
	toast = { public(17208361335, 0.35), bar(79, 0, 0.5), bar(84, 0.09, 0.5), vary = 0 },
	count = { bar(88, 0, 0.25, 0.015) },
	unlock = {
		bar(72, 0, 0.8),
		bar(76, 0.08, 0.8),
		bar(79, 0.16, 0.8),
		bar(84, 0.24, 1),
		noise(0.6, 1.6, 0.3, 6000, 0.24),
		vary = 0,
	},
	page = { public(15675037413, 0.6), noise(0.7, 1.2, 0.08, 2500) },
	sticker = { thump(4, 1.3), snap(0.7, 1.6), bar(84, 0.05, 0.6) },

	-- ─── Stars, rings, chain ─────────────────────────────────────────────────────────
	tick = { bar(96, 0, 0.3, 0.012), noise(0.35, 2.2, 0.012, 7000) }, -- the instant answer under Sound:Note
	star = { bar(91, 0, 0.55, 0.06), bar(96, 0.03, 0.35) },
	clink = { bar(100, 0, 0.5, 0.01), bar(107, 0, 0.25, 0.02), noise(0.25, 2.4, 0.015, 8000), vary = 0.05 }, -- on glass
	coin = {
		bar(88, 0, 0.55, 0.04),
		bar(93, 0.05, 0.7),
		pick = { public(17208319162, 0.25), public(127645268874265, 0.2) },
	},
	pour = { bar(84, 0, 0.35, 0.03), noise(0.3, 2, 0.02, 6000), vary = 0.12 },
	jar = { bar(84, 0, 0.8), bar(91, 0.02, 0.6), bar(96, 0.05, 0.6), public(16480570986, 0.3), vary = 0 },
	ring = { noise(0.8, 1.4, 0.09, 3000), bar(84, 0, 0.4) },
	miss = { sweep(64, 3, 0.12, 0.6), noise(0.4, 0.8, 0.1, 1200) },
	chain = { bar(79, 0, 0.7), bar(84, 0.06, 0.7), bar(88, 0.12, 0.8), vary = 0 },
	fever = {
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
	feverEnd = { sweep(79, 5, 0.4, 0.5), noise(0.5, 0.8, 0.3, 2000) },

	-- ─── The jump ────────────────────────────────────────────────────────────────────
	jump = { { sample = "hop", gain = 3, pitch = 1 }, public(12222124, 0.4), noise(0.5, 1.2, 0.08, 1500) },
	creak = {
		{ sample = "scrape", gain = 6, pitch = 0.6, filter = { "Bandpass", 500, 2 } },
		voice(40, 4, 0.3, 0.5),
	},
	bend = { { sample = "scrape", gain = 6, pitch = 0.42, filter = { "Bandpass", 380, 2 } } },
	land = { thump(5, 0.9), noise(0.9, 0.7, 0.12, 900), bar(60, 0, 0.35, 0.05) },
	thud = { deep(1.1, 0.9, 0.16), thump(5, 0.6), noise(0.7, 0.6, 0.2, 700, 0.03), far = 90, big = true },
	bang = { -- the plank snaps up
		deep(1.4, 0.7, 0.3),
		snap(1.6, 0.8),
		public(12222103, 0.6),
		noise(1.4, 0.8, 0.6, 700, 0.04),
		bar(84, 0.02, 0.6),
		far = 200,
		big = true,
	},
	launch = { public(12222065, 0.5), noise(1.6, 0.6, 0.9, 500), sweep(60, -24, 0.7, 0.4), big = true },
	perfect = {
		bar(84, 0, 0.9),
		bar(88, 0.05, 0.9),
		bar(91, 0.1, 1),
		bar(96, 0.15, 0.7),
		vary = 0,
		big = true,
	},
	great = { bar(79, 0, 0.8), bar(84, 0.06, 0.9), vary = 0 },
	good = { bar(76, 0, 0.7), vary = 0 },
	fullbeat = {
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
		noise(1.1, 0.8, 0.14, 700),
		pick = {
			public(15675024286, 0.5),
			public(15675028888, 0.5),
			public(15674975792, 0.5),
			public(15675012262, 0.5),
		},
	},
	fall = { sweep(84, 14, 0.9, 0.5), noise(0.5, 0.5, 0.6, 500) },
	bump = { thump(5, 1.2), voice(62, 5, 0.14, 1), noise(0.6, 1.1, 0.06, 1500), big = true },
	floor = { -- through the ceiling into a new world
		deep(1, 1, 0.2),
		noise(1.6, 0.9, 0.5, 1200),
		bar(72, 0, 0.8),
		bar(79, 0, 0.8),
		bar(84, 0.06, 1),
		vary = 0,
		big = true,
	},
	rocket = { deep(0.9, 1.3, 0.18), noise(1.2, 1, 0.3, 900), public(12222095, 0.35), bar(79, 0, 0.6) },
	record = {
		bar(79, 0, 0.9),
		bar(84, 0.12, 0.9),
		bar(88, 0.24, 0.9),
		bar(91, 0.36, 1),
		public(12222253, 0.4),
		vary = 0,
		big = true,
	},
	parachute = { noise(1.4, 0.7, 0.2, 500), thump(5, 1), snap(0.5, 0.7) },
	bullseye = {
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
		snap(1.6, 0.7),
		{ sample = "rumble", gain = 1, pitch = 0.6, long = 1.4, release = 1.2 },
		far = 300,
		big = true,
	},

	-- ─── The twelve tricks (content/Tricks) ──────────────────────────────────────────
	["trick.bolt"] = { snap(1.3, 1.3), sweep(96, -24, 0.16, 0.6), noise(1, 1.8, 0.2, 3000) },
	["trick.updraft"] = { noise(1.6, 0.7, 0.5, 600), sweep(76, -16, 0.5, 0.6) },
	["trick.copy"] = { voice(72, -3, 0.1, 1), voice(72, -3, 0.1, 0.6, 0.14), bar(84, 0.14, 0.5) },
	["trick.comet"] = { noise(1.6, 0.9, 0.6, 900), deep(0.7, 1.5, 0.2), bar(84, 0, 0.8), bar(91, 0.08, 0.8) },
	["trick.bubble"] = {
		sweep(72, -12, 0.14, 0.8),
		sweep(79, -12, 0.12, 0.6, 0.12),
		public(17208204604, 0.4),
	},
	["trick.float"] = {
		sweep(67, -7, 0.35, 0.6),
		sweep(72, -7, 0.35, 0.5, 0.08),
		sweep(76, -7, 0.35, 0.5, 0.16),
	},
	["trick.blackhole"] = {
		sweep(48, 24, 0.7, 1),
		{ sample = "rumble", gain = 0.5, pitch = 0.5, long = 0.6, attack = 0.4 },
	},
	["trick.slam"] = { deep(1.5, 0.8, 0.25), snap(1.2, 0.7), thump(5, 0.6), big = true },
	["trick.lasso"] = {
		noise(0.9, 1.5, 0.08, 2000),
		noise(0.9, 1.7, 0.08, 2000, 0.12),
		snap(0.9, 1.4, 0.26),
		public(15675062723, 0.3),
	},
	["trick.cloud"] = { sweep(84, 12, 0.6, 0.5), noise(0.6, 0.5, 0.5, 500) },
	["trick.bloom"] = {
		bar(84, 0, 0.7),
		bar(88, 0.05, 0.7),
		bar(91, 0.1, 0.7),
		bar(88, 0.15, 0.5),
		noise(0.5, 1.6, 0.3, 6000),
	},
	["trick.echo"] = { bar(79, 0, 0.9), bar(79, 0.1875, 0.5), bar(79, 0.375, 0.28), sweep(79, -5, 0.2, 0.3) },
	duet = { bar(76, 0, 0.9), bar(79, 0, 0.9), bar(84, 0.08, 1), bar(88, 0.08, 0.9), vary = 0, big = true },
	ready = { bar(84, 0, 0.4, 0.05), bar(91, 0.06, 0.45), vary = 0 }, -- a trick button is full again

	-- ─── Eggs ────────────────────────────────────────────────────────────────────────
	wobble = { bar(57, 0, 0.7, 0.05), bar(60, 0.12, 0.7, 0.05), thump(2, 1.4, 0.12) },
	crack = { snap(1.4, 1.2), snap(0.8, 1.9, 0.05), thump(3, 1.5), public(9120826936, 0.4) },
	charge = { sweep(72, -12, 0.5, 0.5), noise(0.8, 1.6, 0.4, 5000), snap(0.7, 2, 0.4) },
	hatch = {
		snap(1.5, 0.9),
		noise(1, 1.1, 0.25, 2000),
		bar(72, 0.05, 0.9),
		bar(76, 0.1, 0.9),
		bar(79, 0.15, 1),
		vary = 0,
		big = true,
	},
	rare = {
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
	legendary = { -- after the silence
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
	breath = { sweep(48, -12, 0.7, 0.5), noise(0.7, 0.4, 0.5, 300) }, -- before it

	-- ─── Pets ────────────────────────────────────────────────────────────────────────
	eat = {
		snap(0.7, 1.7),
		voice(67, -4, 0.06, 0.7),
		pick = { snap(0.5, 1.4, 0.07), snap(0.5, 2, 0.06), thump(2, 1.9, 0.06) },
	},
	gulp = { sweep(55, 9, 0.12, 1.2), thump(2, 1.1, 0.08), vary = 0.08 },
	burp = {
		voice(43, -4, 0.3, 1.2),
		voice(38, 3, 0.26, 0.7, 0.02),
		sweep(48, 7, 0.09, 0.6, 0.26),
		vary = 0.12,
	},
	grow = { sweep(60, -7, 0.3, 0.7), sweep(67, -7, 0.3, 0.5, 0.05), thump(3, 0.9, 0.25) },
	evolve = {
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
	["step.light"] = { thump(1.6, 1.8), vary = 0.1, far = 20 },
	["step.heavy"] = { thump(4.5, 0.8), deep(0.3, 1.2, 0.06), vary = 0.07, far = 50 },
	["step.giant"] = {
		deep(1.1, 0.75, 0.2),
		thump(5, 0.5),
		noise(0.4, 0.5, 0.2, 500, 0.04),
		vary = 0.05,
		far = 130,
	},
	squeak = { voice(79, -5, 0.1, 0.8), vary = 0.1 },
	purr = {
		{
			sample = "vowel",
			midi = 33,
			gain = 0.5,
			long = 0.9,
			attack = 0.2,
			release = 0.3,
			filter = { "Lowpass12dB", 420 },
		},
	},
	snore = {
		voice(38, -5, 0.8, 1.2),
		{ sample = "wind", gain = 6, pitch = 1.6, long = 0.7, attack = 0.3, release = 0.5 },
		far = 50,
	},
	yawn = { voice(60, 7, 0.8, 1), far = 60 },
	sneeze = { voice(72, -6, 0.12, 0.8), noise(1.6, 1.3, 0.09, 1500, 0.16), voice(79, 8, 0.08, 1, 0.16) },
	cheer = {
		voice(67, -7, 0.25, 0.9),
		voice(72, -7, 0.25, 0.8, 0.05),
		voice(76, -7, 0.3, 0.8, 0.1),
		noise(0.5, 1, 0.3, 2500),
		vary = 0.06,
	},
	heart = { bar(79, 0, 0.5, 0.06), bar(83, 0.08, 0.5, 0.08), vary = 0 },

	-- ─── Things ──────────────────────────────────────────────────────────────────────
	pop = { sweep(79, -14, 0.05, 1), snap(0.4, 2.2), public(15675055424, 0.35) },
	bubble = {
		sweep(76, -10, 0.09, 0.8),
		pick = { sweep(84, -12, 0.07, 0.5, 0.08), sweep(79, -9, 0.07, 0.5, 0.1), public(17208204604, 0.3) },
	},
	splash = {
		{ sample = "splash", gain = 0.9, pitch = 1.1, long = 0.9, release = 0.5 },
		public(12222054, 0.4),
	},
	splat = { noise(1.2, 0.6, 0.06, 400), thump(4, 1), public(12222152, 0.45) },
	rip = {
		noise(1.4, 1.3, 0.05, 1500),
		noise(1.4, 1.6, 0.05, 1800, 0.06),
		noise(1.2, 1.9, 0.06, 2000, 0.11),
	},
	shatter = {
		snap(1.5, 1.6),
		noise(1.2, 1.9, 0.2, 5000),
		bar(96, 0.02, 0.4),
		bar(93, 0.06, 0.4),
		bar(91, 0.11, 0.3),
		public(12222005, 0.4),
	},
	bell = {
		{ sample = "bar", midi = 84, gain = 1.2, twin = { 7.02, 0.4 } },
		public(16480570779, 0.3),
		vary = 0.01,
	},
	wood = { thump(4, 1.4), bar(60, 0, 0.6, 0.02) },
	rustle = { noise(0.6, 0.9, 0.12, 2500), noise(0.5, 1.1, 0.1, 2500, 0.1), vary = 0.15 },
	bounce = { sweep(60, -10, 0.14, 1), public(12222124, 0.35), thump(2, 1.3) },
	birth = { -- a pet leaves for the stars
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

	-- ─── Loops, for Sound:Loop ───────────────────────────────────────────────────────
	wind = { { sample = "wind", loop = true, gain = 3, pitch = 1 } },
	rain = { { sample = "hiss", loop = true, gain = 0.35, pitch = 1.1, filter = { "Highpass12dB", 1500 } } },
	fire = { { sample = "water", loop = true, gain = 3, pitch = 0.7, filter = { "Lowpass12dB", 1800 } } },
}

return Sounds
