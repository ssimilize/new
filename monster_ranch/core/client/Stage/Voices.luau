--!strict
--[[
	Voices: what the 36 pets say. Every line has a throat of its own (a loop of Samples.luau), a little tune that is only
	hers, and something that goes with it: a spark, a drip, a bell. Pure: it writes rows in the words of Instruments.luau;
	Sound:Voice plays them, audio/studio measures them.

	One voice grows with the weight: 900 Hz at 20 kg, 55 Hz at 100 t (one over the cube root of the kilograms, as with real
	animals), the mouth gets bigger, the beat slower, the notes run into each other: a squeak, a call, a mountain that hums.
	A whole sentence is one voice of the engine: pitch, loudness and mouth are lines drawn over it.

		Voices.say(line, what, kg, { key, phase, near }) -> { { row, midi, delay } }, seconds
			what    happy asks eats effort giggle snore proud surprised sad, and purr yawn sneeze squeak
			key     semitones above C of the song that plays: she sings in it
			phase   0 to 1, how much of this sixteenth of the music is over: her first note is heard at once,
			        all the others stand on the grid
			near    0 to 1: how close a giant is; she whispers then
			body    0 kitten, 1 horse, 2 house, 3 hill, instead of kg (Voices.KG)
			stuff   what she is made of (content/Stuffs): jelly wobbles, plush speaks into a pillow
			take    1 to 3: growl, swell and shrink have three ways
	growl   the ring: "I am a house now". A roll in her throat, then her own tune, and the same tones in each of the four
	        octaves, so that a child knows the family and the size at once.
	swell, shrink   the body changes under her voice.
	Which effect a pet says herself stands in Sounds.luau: `says`.
]]

local Voices = {}

-- { throat, semitones beside the usual pitch, her tune in steps of five tones, its lengths in sixteenths, what goes
--   with it, roughness { times a second, how deep } }
local LINES: { [string]: { any } } = {
	staticat = { "nose", 2, { 0, 2, 5 }, { 1, 1, 2 }, "zap", { 34, 0.35 } },
	budling = { "vowel", 3, { 0, 1, 2, 4 }, { 1, 1, 1, 3 }, "leaf" },
	inklet = { "pipe", -2, { 3, 0, 2 }, { 1, 1, 2 }, "drip" },
	cometkit = { "reed", 0, { 0, 3, 2, 5 }, { 1, 1, 1, 3 }, "fizz" },

	bubblin = { "sine", 1, { 0, 2, 1, 3 }, { 1, 1, 1, 2 }, "drip" },
	jellow = { "sine", 4, { 4, 2, 4 }, { 2, 1, 3 }, "glass" },
	tempestray = { "pipe", -4, { 2, 0, 3 }, { 2, 1, 3 }, "wind" },
	gulperling = { "vowel", -6, { 0, -2, 1 }, { 2, 1, 3 }, "drip" },

	pebblet = { "horn", -5, { 0, 0, 1 }, { 1, 1, 3 }, "tock" },
	mudpuff = { "reed", -4, { 0, -1, 0, 2 }, { 1, 1, 1, 2 }, "drip", { 18, 0.7 } },
	castlet = { "pipe", 0, { 0, 1, 0, 3 }, { 2, 1, 1, 3 }, "tock" },
	scarabit = { "reed", 5, { 2, 3, 2, 5 }, { 1, 1, 1, 2 }, "glass", { 48, 0.5 } },

	mochibun = { "vowel", 4, { 2, 1, 3 }, { 1, 1, 2 }, "leaf" },
	pengling = { "nose", 0, { 0, 0, 2, 0 }, { 1, 1, 1, 2 }, "tock", { 26, 0.5 } },
	drizzlet = { "vowel", -1, { 3, 2, 0, 1 }, { 1, 1, 1, 3 }, "drip" },
	tinselkit = { "horn", 3, { 0, 2, 4, 5 }, { 1, 1, 1, 2 }, "chime" },

	nullkit = { "sine", -3, { 3, 1, 0 }, { 1, 1, 3 }, "wind" },
	lodebug = { "reed", -2, { 0, 3, 0 }, { 1, 1, 2 }, "tin", { 60, 0.6 } },
	brassling = { "horn", 0, { 0, 2, 3, 2 }, { 1, 1, 1, 2 }, "tin" },
	lanternling = { "horn", 1, { 0, 1, 3, 4 }, { 2, 1, 1, 3 }, "fizz" },

	mossbun = { "vowel", 0, { 0, 2, 1, 2 }, { 1, 1, 1, 2 }, "leaf" },
	silklet = { "sine", 5, { 3, 4, 2, 3 }, { 2, 1, 1, 2 }, "chime" },
	prismite = { "sine", 2, { 0, 3, 5, 7 }, { 1, 1, 1, 3 }, "glass" },
	aurowl = { "pipe", -3, { 2, 2, 0 }, { 1, 1, 3 }, "leaf" },

	batterfly = { "nose", 6, { 5, 3, 4 }, { 1, 1, 2 }, "leaf" },
	boolet = { "vowel", 1, { 0, 2, 4, 1 }, { 1, 1, 2, 2 }, "wind", { 5, 0.4 } },
	wyrmlet = { "reed", -5, { 0, -1, 2 }, { 1, 1, 3 }, "fizz", { 22, 0.6 } },
	eclipsette = { "pipe", 1, { 4, 3, 0, 2 }, { 1, 1, 1, 3 }, "chime" },

	cindlet = { "horn", 2, { 0, 3, 1, 4 }, { 1, 1, 1, 2 }, "fizz" },
	yetikit = { "vowel", -7, { 0, 1, 0 }, { 2, 1, 3 }, "tock", { 16, 0.5 } },
	frostfly = { "sine", 6, { 5, 4, 5, 2 }, { 1, 1, 1, 2 }, "glass" },
	floelet = { "horn", -3, { 1, 0, 2, 1 }, { 2, 2, 1, 3 }, "wind" },

	gravitoad = { "nose", -5, { 0, -2, 0 }, { 1, 1, 3 }, "drip", { 20, 0.7 } },
	twinklet = { "sine", 3, { 2, 4, 5, 4 }, { 1, 1, 1, 2 }, "chime" },
	orbiton = { "pipe", -6, { 0, 1, 3 }, { 2, 2, 2 }, "tock" },
	dawnling = { "vowel", 2, { 0, 2, 4, 6 }, { 1, 1, 2, 4 }, "chime" },
}
Voices.Lines = LINES

-- Gain of each throat at 20 kg, 340 kg, 5.8 t and 100 t: audio/studio/throats.py measures and writes them.
local THROATS: { [string]: { number } } = {
	nose = { 5.73, 4.02, 4.68, 5.68 },
	vowel = { 0.207, 0.24, 0.282, 0.358 },
	pipe = { 0.462, 0.479, 0.569, 0.712 },
	reed = { 0.721, 0.733, 0.826, 1.04 },
	sine = { 0.926, 1.07, 1.26, 1.63 },
	horn = { 0.444, 0.493, 0.565, 0.719 },
}

local STEP = 0.125 -- seconds of a sixteenth
local FIVE = { 0, 2, 4, 7, 9 } -- the tones of every catch and every song

-- 0 for a kitten of 20 kg, 1 for a mountain of 100 t.
local function size(kg: number): number
	return math.clamp(math.log10(math.max(kg, 1) / 20) / 3.7, 0, 1)
end
Voices.size = size
Voices.KG = { 20, 340, 5800, 100000 } -- of the four sizes of content/Big

-- The tone of the five nearest to `midi`, as a count of steps from C0, and back.
local function tone(step: number, key: number): number
	return 12 * (step // 5) + FIVE[step % 5 + 1] + key
end
local function nearest(midi: number, key: number): number
	local best, away = 0, math.huge
	for step = 5, 50 do
		local far = math.abs(tone(step, key) - midi)
		if far < away then
			best, away = step, far
		end
	end
	return best
end

local function between(list: { number }, share: number): number
	local place = share * (#list - 1) + 1
	local low = math.min(#list - 1, place // 1)
	return list[low] + (list[low + 1] - list[low]) * (place - low)
end

-- What goes with a voice, once.
local function extra(kind: string, midi: number, u: number, gain: number): any
	local low = 1 - 0.45 * u -- bigger things ring lower
	if kind == "zap" then
		return {
			sample = "crack",
			pitch = 2.6 * low,
			gain = 0.9 * gain,
			long = 0.05,
			filter = { "Highpass12dB", 3000 * low },
		}
	elseif kind == "leaf" then
		return {
			sample = "hiss",
			pitch = 1.3 * low,
			gain = 0.7 * gain,
			long = 0.05,
			release = 0.08,
			filter = { "Bandpass", 3600 * low, 0.8 },
		}
	elseif kind == "drip" then
		return {
			sample = "sine",
			pitch = 2.1 * low,
			gain = 0.5 * gain,
			slide = { -11, 0.06 },
			decay = 0.06,
			long = 0.14,
		}
	elseif kind == "fizz" then
		return {
			sample = "water",
			pitch = 1.5 * low,
			gain = 3 * gain,
			attack = 0.03,
			long = 0.15,
			release = 0.2,
			filter = { "Highpass12dB", 1800 * low },
		}
	elseif kind == "wind" then
		return {
			sample = "hiss",
			pitch = 0.7 * low,
			gain = 0.7 * gain,
			attack = 0.12,
			long = 0.25,
			release = 0.3,
			filter = { "Bandpass", 1100 * low, 1 },
		}
	elseif kind == "tock" then
		return { sample = "bar", pitch = 1.4 * low, gain = 0.8 * gain, long = 0.02, release = 0.03 }
	elseif kind == "tin" then
		return {
			sample = "sine",
			pitch = 5.1 * low,
			gain = 0.22 * gain,
			decay = 0.09,
			long = 0.25,
			shake = { 40, 0.6 },
		}
	end
	local ring = if kind == "glass" then 0.45 else 0.3 -- glass and chime: a tone above her last one
	return {
		sample = "sine",
		semis = 12 * math.max(0, (84 - midi) // 12),
		gain = 0.3 * gain,
		decay = ring,
		long = ring * 2.4,
		release = 0.1,
		tuned = true,
	}
end

type Word = { step: number, units: number, open: number?, loud: number?, gap: number?, from: number? }

-- Pitch, loudness and mouth of one sentence as lines over one voice.
local function sentence(words: { Word }, unit: number, phase: number, base: number, key: number, u: number)
	local bend, swell, mouth = {}, {}, {}
	-- A big throat opens slowly and never quite closes between two notes.
	local glide, dip = 0.012 + 0.1 * u, 0.55 * u
	local wide = 3000 * (1 - 0.52 * u)
	local root = tone(base, key)
	local t, before = 0, nil
	for index, word in words do
		local long = word.units * unit
		if index == 1 and phase > 0 then -- the first one ends on the grid
			long -= phase * STEP
			if long < 0.5 * STEP then
				long += STEP
			end
		end
		local pitch = tone(base + word.step, key) - root
		local from = if word.from then pitch + word.from else before or pitch - 1.5
		local open, loud, stop = word.open or 1, word.loud or 1, t + long * (1 - (word.gap or 0.12) * (1 - u))
		table.insert(bend, { t, from })
		table.insert(bend, { t + math.min(if word.from then long * 0.8 else glide, long * 0.8), pitch })
		table.insert(bend, { t + long, pitch })
		table.insert(swell, { t, if index == 1 then 0 else dip })
		table.insert(swell, { t + math.min(0.012 + 0.06 * u, long * 0.4), loud })
		table.insert(swell, { t + (stop - t) * 0.7, loud * 0.85 })
		table.insert(swell, { stop, if index == #words then 0 else dip })
		table.insert(mouth, { t, wide * 0.4 })
		table.insert(mouth, { t + long * 0.35, wide * (0.35 + 0.65 * open) })
		table.insert(mouth, { t + long, wide * 0.45 })
		before = pitch
		t += long
	end
	return bend, swell, mouth, t, root
end

-- What she is made of, in her throat: a change of the row, and how wide her mouth opens.
type Matter = {
	vibrato: { number }?,
	shake: { number }?,
	mouth: number?,
	twin: { number }?,
	gain: number?,
	air: number?,
}
local MATTER: { [string]: Matter } = {
	ink = {},
	jelly = { vibrato = { 1.1, 7.5, 0.04 }, mouth = 0.8 },
	clay = { mouth = 0.5, gain = 1.25 },
	plush = { mouth = 0.38, gain = 1.45 },
	foil = { shake = { 46, 0.55 }, mouth = 1.5 },
	paint = { vibrato = { 0.5, 3.2, 0.1 }, mouth = 0.9 },
	film = { shake = { 24, 0.4 }, vibrato = { 0.35, 9, 0 }, mouth = 0.7 },
	fluff = { mouth = 0.6, air = 0.7, gain = 0.8 },
	moon = { twin = { 12.03, 0.35 }, mouth = 1.1 },
}

local function shift(steps: { number }, lengths: { number }, last: { Word }?): { Word }
	local words: { Word } = {}
	for index, step in steps do
		words[index] = { step = step, units = lengths[index], loud = if index == #steps then 1 else 0.85 }
	end
	for _, word in last or {} do
		table.insert(words, word)
	end
	return words
end

-- What every pet does the same way, each on her own notes.
local SAYINGS: { [string]: (any, number, number) -> any } = {
	happy = function(line)
		return { words = shift(line[3], line[4]), sung = true, extra = 1 }
	end,
	proud = function(line)
		local top = line[3][#line[3]]
		return {
			words = shift(line[3], line[4], { { step = math.max(top, 3) + 2, units = 5, loud = 1.1 } }),
			sung = true,
			vibrato = true,
			extra = 1,
			second = true,
		}
	end,
	asks = function(line)
		return {
			words = {
				{ step = line[3][1], units = 1, open = 0.1, loud = 0.7 },
				{ step = line[3][1] + 3, units = 2, from = -5, loud = 0.9 },
			},
			sung = true,
		}
	end,
	eats = function(_)
		return {
			words = {
				{ step = 0, units = 1, open = 0.7, gap = 0.4, from = -3 },
				{ step = 1, units = 1, open = 0.7, gap = 0.4, from = -3, loud = 0.8 },
				{ step = 0, units = 1.5, open = 0.3, gap = 0.3, from = 2, loud = 0.7 },
			},
			quick = true,
		}
	end,
	effort = function(_)
		return {
			words = {
				{ step = 0, units = 3, open = 0.1, from = -5, loud = 0.9 },
				{ step = 3, units = 1.4, open = 1, from = -2, loud = 1.1 },
			},
			quick = true,
			rough = { 24, 0.6 },
			breath = 0.5,
		}
	end,
	giggle = function(_, u)
		if u > 0.6 then -- ho, ho, ho
			return {
				words = {
					{ step = 2, units = 1.5, gap = 0.7, from = 3, open = 0.6 },
					{ step = 1, units = 1.5, gap = 0.7, from = 3, open = 0.6, loud = 0.9 },
					{ step = 0, units = 2, gap = 0.6, from = 3, open = 0.6, loud = 0.8 },
				},
				quick = true,
				breath = 0.3,
			}
		end
		local words: { Word } = {}
		for index, step in { 4, 5, 4, 5, 3, 2 } do
			words[index] = { step = step, units = 0.75, gap = 0.5, loud = 1 - 0.07 * index, from = 2 }
		end
		return { words = words, quick = true }
	end,
	surprised = function(_)
		return { words = { { step = 5, units = 2.4, from = -14, loud = 1.1 } }, quick = true, extra = 1 }
	end,
	sad = function(_)
		return {
			words = { { step = 0, units = 8, from = 5, open = 0.25, loud = 0.75, gap = 0.02 } },
			second1 = true,
			wave = true,
		}
	end,
	squeak = function(line)
		return {
			words = { { step = line[3][#line[3]], units = 1, from = -5, loud = 0.9, gap = 0.2 } },
			quick = true,
		}
	end,
	growl = function(line, _, take)
		local tune = line[3]
		local roll = if take == 2 then 3.2 elseif take == 3 then 1.4 else 2.3
		local words = {
			{ step = tune[1], units = roll, open = 0.2, from = -5, loud = 0.8, gap = 0.02 },
			{ step = tune[2], units = 1.1, open = 0.9, loud = 1.1, gap = 0.05 },
			{ step = tune[3], units = 1.9, open = 0.7, loud = 1, gap = 0.1 },
		}
		if take == 3 then -- rrr, rrrOW
			table.insert(
				words,
				1,
				{ step = tune[1], units = 0.9, open = 0.15, from = -3, loud = 0.65, gap = 0.3 }
			)
		end
		return {
			words = words,
			quick = true,
			octave = true,
			rough = line[6] or { 27, 0.62 },
			breath = 0.3,
			extra = 1,
		}
	end,
	swell = function(line, _, take)
		return { -- mmmOH
			words = {
				{ step = line[3][1] + 4, units = 0.7, open = 0.2, loud = 0.7, gap = 0.02 },
				{
					step = line[3][1] + (if take == 3 then 1 else 0),
					units = if take == 2 then 2.6 else 2,
					open = 1,
					from = 10,
					loud = 1.1,
				},
			},
			quick = true,
			octave = true,
		}
	end,
	shrink = function(line, _, take)
		return { -- ooOIP
			words = {
				{ step = line[3][1] - 2, units = 0.5, open = 0.8, loud = 0.8, gap = 0.02 },
				{
					step = line[3][1] + (if take == 2 then 4 else 3),
					units = if take == 3 then 1.6 else 1.1,
					open = 0.3,
					from = -12,
					loud = 1,
					gap = 0.3,
				},
			},
			quick = true,
			octave = true,
		}
	end,
	dizzy = function(_) -- three stars round her head: la, lo, la, lo
		return {
			words = {
				{ step = 3, units = 1.5, from = -2, open = 0.5, loud = 0.8 },
				{ step = 1, units = 1.5, from = 2, open = 0.3, loud = 0.7 },
				{ step = 3, units = 1.5, from = -2, open = 0.5, loud = 0.7 },
				{ step = 0, units = 3, from = 2, open = 0.2, loud = 0.6 },
			},
			wave = true,
			octave = true,
		}
	end,
	purr = function(_)
		return {
			words = {
				{ step = 0, units = 5, open = 0.1, loud = 0.8, from = -1 },
				{ step = 0, units = 6, open = 0.2, loud = 1, from = -1 },
			},
			low = 17,
			rough = { 25, 0.85 },
		}
	end,
	yawn = function(_)
		return {
			words = {
				{ step = 3, units = 5, open = 1, from = -7, loud = 0.9 },
				{ step = -2, units = 7, open = 0.4, from = 14, loud = 0.7 },
			},
			breath = 0.6,
			wave = true,
		}
	end,
	sneeze = function(_)
		return {
			words = {
				{ step = 1, units = 2, from = -4, open = 0.5, loud = 0.5, gap = 0.4 },
				{ step = 3, units = 2, from = -4, open = 0.7, loud = 0.7, gap = 0.4 },
				{ step = 6, units = 1, from = 4, open = 1, loud = 1.1 },
			},
			quick = true,
			tchoo = true,
		}
	end,
	snore = function(_)
		return {
			words = { { step = 0, units = 7, open = 0.05, from = -4, loud = 0.9 } },
			low = 14,
			rough = { 21, 0.8 },
			whistle = true,
		}
	end,
}
Voices.Sayings = SAYINGS

function Voices.say(id: string, what: string, kg: number, options: any?): ({ any }, number)
	local line, saying = LINES[id], SAYINGS[what]
	if not line or not saying then
		return {}, 0
	end
	local given = options or {}
	if given.body then
		kg = Voices.KG[given.body + 1]
	end
	local u = size(kg)
	local say = saying(line, u, given.take or 1)
	local matter = MATTER[given.stuff or ""] or {} :: Matter
	local key = given.key or 0
	-- 900 Hz to 55 Hz
	local midi = math.clamp(81 - 49 * u + line[2] - (say.low or 0) * (1 - 0.8 * u), 29, 89)
	if say.octave then -- exactly one octave for each size: the same tones, C6 to C3
		midi = 81 + line[2] * 0.5 - 12 * math.round(3 * u)
	end
	local base = nearest(midi, key)
	local unit = STEP
	if say.sung then
		unit *= if u < 0.4 then 1 elseif u < 0.78 then 2 else 4
	elseif not say.second1 then
		unit *= if say.quick then 1 + 0.9 * u else 1 + 1.3 * u
	end
	local bend, swell, mouth, long, root =
		sentence(say.words, unit, if say.sung then given.phase or 0 else 0, base, key, u)
	if matter.mouth then
		for _, point in mouth do
			point[2] *= matter.mouth
		end
	end

	local near = (given.near or 0) * math.clamp((u - 0.45) * 3, 0, 1) -- only a giant whispers
	local loud = between(THROATS[line[1]], u) * (1 - 0.72 * near) * (matter.gain or 1)
	local rough = say.rough or line[6]
	local row = {
		sample = line[1],
		gain = loud,
		release = 0.05 + 0.1 * u,
		bend = bend,
		swell = swell,
		mouth = mouth,
		filter = { "Lowpass12dB", 1200 },
		shake = if rough
			then { rough[1] * (1 - 0.4 * u), rough[2] }
			elseif matter.shake then matter.shake
			elseif u > 0.7 then { 13, 0.35 * u }
			else nil,
		vibrato = if matter.vibrato
			then { matter.vibrato[1], matter.vibrato[2] * (1 - 0.5 * u), matter.vibrato[3] }
			elseif say.vibrato or say.wave then { 0.35, 5.6 - 2 * u, 0.25 + 0.3 * u }
			else nil,
		twin = matter.twin,
		long = long,
	}
	local layers = { { row = row, midi = root, delay = 0 } }
	local function add(layer: any, delay: number)
		table.insert(layers, {
			row = layer,
			midi = if layer.sample == "sine" and layer.tuned then root else nil,
			delay = delay,
		})
	end
	-- What a phone can play of a deep voice: the overtones of a chest, on the same lines.
	local chest = math.clamp((u - 0.35) * 1.6, 0, 1)
	if chest > 0 then
		table.insert(layers, {
			row = {
				sample = "reed",
				gain = 2.6 * chest * (1 - 0.72 * near) * (if line[1] == "reed" or line[1] == "nose"
					then 0.6
					else 1),
				release = row.release,
				bend = bend,
				swell = swell,
				shake = row.shake or { 11, 0.4 },
				vibrato = row.vibrato,
				filter = { "Bandpass", 950 - 250 * u, 0.8 },
				long = long,
			},
			midi = root,
			delay = 0,
		})
	end
	if say.extra then
		local kind = line[5]
		local tuned = kind == "glass" or kind == "chime"
		add(extra(kind, root, u, 0.5 * (1 - 0.6 * near)), if tuned then math.max(0, long - 2 * unit) else 0)
	end
	if say.second and u < 0.78 then -- the last note in two voices: a third above, still one of the five
		local last = bend[#bend - 1]
		local third = tone(nearest(root + last[2], key) + 1, key) - root
		local copy = table.clone(row)
		copy.gain = loud * 0.45
		copy.bend = { { 0, third } }
		copy.swell = { { 0, 0 }, { 0.05, 1 }, { 5 * unit * 0.8, 0.7 }, { 5 * unit, 0 } }
		copy.mouth = { { 0, mouth[2][2] } }
		copy.long = 5 * unit
		table.insert(layers, { row = copy, midi = root, delay = long - 5 * unit })
	end
	local breath = math.max((say.breath or 0) * 0.5, near * 0.9, matter.air or 0)
	if breath > 0 then
		add({
			sample = "hiss",
			pitch = 0.9 - 0.4 * u,
			gain = 0.35 * breath,
			attack = 0.05 + 0.1 * u,
			long = math.min(long * 0.8, 1.6),
			release = 0.2,
			filter = { "Bandpass", 1900 - 1200 * u, 0.8 },
		}, 0)
	end
	if say.tchoo then
		add({
			sample = "hiss",
			pitch = 1.3 - 0.7 * u,
			gain = 0.65,
			long = 0.07 + 0.12 * u,
			release = 0.1 + 0.15 * u,
			filter = { "Highpass12dB", 1500 - 1000 * u },
		}, 4 * unit)
	end
	if say.whistle then -- out again, through a gap in the teeth
		add({
			sample = "sine",
			pitch = 2.6 - 1.7 * u,
			gain = 0.22,
			attack = 0.12,
			long = 4 * unit,
			release = 0.25,
			bend = { { 0, 0 }, { 5 * unit, -5 } },
			vibrato = { 0.4, 7, 0 },
		}, long + 0.12)
		long += 5 * unit
	end
	return layers, long
end

return Voices
