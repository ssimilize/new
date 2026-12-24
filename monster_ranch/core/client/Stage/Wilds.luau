--# selene: allow(mixed_table)
--[[
	Wilds: the powers, the Hills and the homes of the open world. Played like the sounds of Sizes.luau, with options.
	NOBODY HAS HEARD THEM YET.

	  power.<id>     body                 the twelve of content/Powers, in four reaches: a kitten one thing, a horse a line (one hit every
	                                      eighth of a second), a house a ring around her, a hill the whole land after a breath of
	                                      0.4 s. Second 0 is the button
	  hill.gong      at                   a Hill wakes. Near: bronze and earth. Farther away: later, softer at the edge, duller, and the
	                                      mountains answer. The engine measures the distance to `at` by itself
	  hill.rise      stuff, at            the grass tears, it stands up            hill.laugh  body, stuff, at     it holds its belly
	  hill.pull      count 1..12, at      a ribbon of light tightens, count = how far it is
	  hill.hollow    at                   the cave under it opens                  hill.sleep  at                  it lies down again
	  call           land, count 1..3, answer    the chord of a land: one, two, three friends sing their note (CHORDS);
	                                      answer = true: far away the ground hums it back
	  shape.out  shape.lit  body, first     a silhouette goes out; glows again; first = true: for the first time in her life
	  light.catch                          the one light that is left jumps into the hand
	  shloop      body, at                 the Baron's vacuum swallows something; the gulp falls after 0.45 s
	  topple      body, note 0..9, at     a brick falls: tink, tonk, TOCK, BOMM
	  home.place  home.pocket   body      put down; made small and into the pocket
	  work           place, count         one stroke of a workplace. All of them together are a rhythm: Beatwork.luau plays them

	Tries: with which options audio/studio measures each.
]]

local Days = require(script.Parent.Days)
local Duels = require(script.Parent.Duels)
local Golden = require(script.Parent.Golden)
local Instruments = require(script.Parent.Instruments)
local Phrase = require(script.Parent.Phrase)
local Sizes = require(script.Parent.Sizes)
local Touches = require(script.Parent.Touches)
local Weathers = require(script.Parent.Weathers)
local line, bar, ring = Phrase.line, Phrase.bar, Phrase.ring
local puff, snap, thump, plop = Phrase.puff, Phrase.snap, Phrase.thump, Phrase.plop
local NOTE, ground, chest, shift, join = Sizes.NOTE, Sizes.ground, Sizes.chest, Sizes.shift, Sizes.join

local Make: { [string]: (any, number) -> any } = {}
local Tries: { [string]: { any } } = {}

local function clean(value: any): number
	return math.clamp(math.round(tonumber(value) or 1), 0, 3)
end

-- One note of an instrument of the band.
local function play(name: string, midi: number, delay: number, long: number, gain: number): any
	local row = table.clone(Instruments[name])
	row.midi, row.delay, row.gain = midi, delay, (row.gain or 1) * gain
	row.long = row.long or long
	row.sung, row.echo = true, nil
	return row
end

-- ─── The powers ──────────────────────────────────────────────────────────────────────

-- When the hits of a reach fall: one; along a line; round in a ring; from her feet over the land.
local HITS = {
	{ 0 },
	{ 0, 0.125, 0.25, 0.375, 0.5 },
	{ 0, 0.05, 0.1, 0.15, 0.2, 0.25 },
	{ 0.4, 0.65, 0.9, 1.15, 1.4, 1.65, 1.9 },
}
local BREATH = 0.4 -- of a hill, before

-- All hits with one voice: `steps` in semitones, one for each, again from the front when there are more.
local function run(
	sample: string,
	midi: number,
	gain: number,
	b: number,
	long: number,
	steps: { number },
	from: number?,
	more: any?
): any
	local points = {}
	local hits = HITS[b + 1]
	for index, at in hits do
		local step = steps[(index - 1) % #steps + 1]
		local loud = if b == 1
			then 1 - 0.1 * (index - 1)
			elseif b == 3 then 1 - 0.11 * (index - 1)
			else 1 - 0.05 * index
		local stop = math.min(at + long, (hits[index + 1] or math.huge) - 0.004)
		table.insert(points, { at, 0, step + (from or 0) })
		table.insert(points, { at + 0.006, loud, step + (from or 0) * 0.8 })
		table.insert(points, { at + (stop - at) * 0.5, loud * 0.6, step })
		table.insert(points, { stop, 0, step })
	end
	return line(sample, midi, gain, points, more)
end

local function breath(b: number, gain: number): { any } -- in, and held
	if b < 3 then
		return {}
	end
	return {
		line("hiss", 0.5, gain, { { 0, 0.15, 0, 300 }, { BREATH * 0.8, 1, 0, 1500 }, { BREATH, 0, 0, 600 } }),
	}
end

local P: { [string]: (number, number) -> { any } } = {}

-- A dry snap, then a hum; along the lamps, one an eighth.
P.bolt = function(b, take)
	local at = if b == 3 then BREATH else 0
	return join(
		breath(b, 0.5),
		{
			snap(at, 1.2, 1.5 - 0.25 * b, 1000 - 200 * b),
			run(
				"reed",
				NOTE[b + 1] + 12,
				0.7,
				b,
				0.07 + 0.02 * b,
				{ 0, 4, 7, 12, 7 + 5 * (take - 1), 4, 0 },
				12,
				{
					shake = { 34, 0.8 },
					filter = { "Bandpass", 2600 - 500 * b, 0.8 },
				}
			),
			line("horn", NOTE[b + 1], 0.35 + 0.1 * b, { -- the hum of what is on now
				{ at + 0.05, 0, 0, 500 },
				{ at + 0.1, 1, 0, 1300 },
				{ at + 0.35 + 0.35 * b, 0, 0, 700 },
			}, { shake = { 50, 0.5 } }),
		},
		if b >= 2 then shift(ground(b, 0.75), at) else {},
		if b == 3
			then {
				{
					sample = "rumble",
					gain = 0.7,
					pitch = 0.9,
					long = 0.9,
					release = 1.1,
					delay = at + 0.1,
					filter = { "Bandpass", 520, 0.6 },
				},
			}
			else {}
	)
end

-- A breath in, a rising whoosh, and what was light comes down again.
P.updraft = function(b, take)
	local long = 0.4 + 0.28 * b + 0.05 * take
	return {
		line("hiss", 0.9 - 0.15 * b, 1, {
			{ 0, 0.4, 0, 350 },
			{ 0.08, 0.15, 0, 300 },
			{ 0.1 + long * 0.6, 1, 0, 2800 - 350 * b },
			{ 0.1 + long, 0, 0, 3800 - 400 * b },
		}),
		line("sine", NOTE[b + 1], 0.4, {
			{ 0, 0, -7 },
			{ 0.08, 0.4, -5 },
			{ 0.1 + long * 0.7, 1, ({ 12, 9, 14 })[take] },
			{ 0.1 + long, 0, 19 },
		}, { vibrato = { 0.8, 7 - b, 0.1 } }),
		run(
			"hiss",
			1.5,
			0.35,
			math.min(b, 2),
			0.05,
			{ 0 },
			nil,
			{ filter = { "Highpass12dB", 3500 }, delay = long * 0.6 }
		),
	}
end

-- A click, and the same note twice; every one after it is a little paler.
P.copy = function(b, take)
	local n = NOTE[b + 1] + 12
	local at = if b == 3 then BREATH else 0
	return join(breath(b, 0.4), {
		snap(at, 0.9, 1.9 - 0.2 * b, 1500),
		snap(at + 0.07, 0.7, 1.4 - 0.2 * b, 1100),
		bar(n, at + 0.02, 1),
		bar(n, at + 0.22, 0.7),
		run(
			"sine",
			n,
			0.5,
			b,
			0.09 + 0.03 * b,
			if b == 2 then { 0, 7, 12, 12, 7, 0 } else { ({ 0, 4, 7 })[take] }
		),
		ring(n, at + 0.22, 0.2, 0.16 + 0.12 * b, { twin = { 0.18, 1 } }),
	}, if b >= 2 then chest(b, 0.6, at, 0.4 + 0.2 * b) else {})
end

-- It falls, whistling, and lands as warm as an oven.
P.comet = function(b, take)
	local fall = 0.24 + 0.12 * b
	return join(
		{
			line("sine", NOTE[b + 1] + (if b == 0 then 0 else 12), 0.55, {
				{ 0, 0.3, 19 },
				{ fall * 0.6, 1, 11 + take },
				{ fall, 0.5, 0 },
				{ fall + 0.02, 0, 0 },
			}, { vibrato = { 0.4, 11, 0 } }),
			line("hiss", 1.2 - 0.2 * b, 0.6, {
				{ 0, 0.1, 0, if b == 0 then 2400 else 3500 },
				{ fall, 1, 0, 1400 },
				{ fall + 0.3 + 0.25 * b, 0, 0, 350 },
			}),
			line("horn", NOTE[b + 1], 0.4 + 0.1 * b, { -- whump
				{ fall, 0, 5, 1500 },
				{ fall + 0.03, 1, 0, 1200 },
				{ fall + 0.3 + 0.3 * b, 0, -2, 400 },
			}),
		},
		shift(ground(b, 0.8), fall),
		if b == 1 then { run("water", 1.2, 0.5, 1, 0.1, { 0 }, nil, { delay = fall }) } else {}
	)
end

-- Bloop, higher and higher.
P.bubble = function(b, take)
	local up = ({ { 0, 4, 7, 9, 12, 16, 19 }, { 0, 2, 7, 12, 14, 19, 21 }, { 0, 7, 4, 12, 9, 16, 24 } })[take]
	local at = if b == 3 then BREATH else 0
	return join(breath(b, 0.3), {
		run("sine", NOTE[b + 1], 0.95, b, 0.1 + 0.03 * b, up, -11),
		plop(NOTE[b + 1] + 12, at + (if b == 0 then 0.11 else 0.3 * b), 0.6, 9, 0.08 + 0.02 * b),
		line(
			"water",
			1 - 0.15 * b,
			0.35 + 0.15 * b,
			{ { at, 0, 0, 500 }, { at + 0.1, 1, 0, 1100 }, { at + 0.3 + 0.4 * b, 0, 0, 500 } }
		),
	}, if b >= 2 then chest(b, 0.7, at, 0.5 + 0.25 * b, { { 0, -7 }, { 0.15, 0 } }) else {})
end

-- A chord that has no beginning: suddenly it was always there.
P.float = function(b, take)
	local n = NOTE[b + 1]
	local long = 0.55 + 0.45 * b
	local swell = { { 0, 0.12 }, { long * 0.45, 1 }, { long, 0 } }
	local third = ({ 4, 2, 4 })[take]
	return join({
		{
			sample = "sine",
			midi = n,
			sung = true,
			gain = if b == 3 then 0.22 else 0.4, -- a hill's own note is nothing on a phone
			long = long,
			swell = swell,
			twin = { 7.02, 0.8 },
		},
		{
			sample = "sine",
			midi = n + (if b == 3 then 24 else 12) + third,
			sung = true,
			gain = 0.28,
			long = long,
			swell = swell,
			twin = { 0.09, 0.8 },
			delay = 0.03,
		},
		{
			sample = "vowel",
			midi = n + (if b == 3 then 12 else 7),
			sung = true,
			gain = if b == 3 then 0.2 else 0.07,
			long = long,
			swell = swell,
			filter = { "Lowpass12dB", 1300 },
			delay = 0.01,
		},
	}, if b >= 1 then { run("sine", n + 24, 0.14, b, 0.12, { 0, 4, 7, 12, 16, 12, 7 }) } else {})
end

-- Everything backwards, and then a small burp.
P.blackhole = function(b, take)
	local long = 0.4 + 0.22 * b
	local n = NOTE[math.min(b + 2, 4)] + (if b == 3 then 5 else 0)
	return join({
		line("hiss", 0.8 - 0.1 * b, 0.9, {
			{ 0, 0.05, 0, 3200 },
			{ long * 0.7, 0.35, 0, 1500 },
			{ long, 1, 0, 500 },
			{ long + 0.01, 0, 0, 500 },
		}),
		line("sine", NOTE[b + 1], 0.6, {
			{ 0, 0.08, 14 },
			{ long * 0.7, 0.45, 5 },
			{ long, 1, -7 },
			{ long + 0.015, 0, -9 },
		}, { vibrato = { 1.2, 9 + 2 * take, 0 } }),
		line("nose", n, 0.55, {
			{ long + 0.16, 0, 0, 500 },
			{ long + 0.2, 1, ({ 4, 2, 5 })[take], 1100 },
			{ long + 0.3 + 0.08 * b, 0.8, -2, 800 },
			{ long + 0.36 + 0.12 * b, 0, -6, 400 },
		}, { shake = { 24 - 3 * b, 0.6 } }),
		plop(n + 24, long + 0.4 + 0.12 * b, 0.35, 7, 0.06),
	}, if b == 3 then shift(chest(3, 0.8, 0, 0.6, { { 0, 7 }, { 0.5, -5 } }), long * 0.5) else {})
end

-- One blow, and then what stood on the shelf. A kitten only rings the bell.
P.slam = function(b, take)
	if b == 0 then
		return {
			ring(84 + ({ 7, 4, 0 })[take], 0, 0.55, 0.32, { twin = { 12.05, 0.35 } }),
			thump(0, 0.6, 1.7),
		}
	end
	local at = if b == 3 then BREATH else 0
	return join(
		breath(b, 0.6),
		shift(ground(b, 1.2), at),
		chest(b, 1, at, 0.4 + 0.2 * b, { { 0, 5 }, { 0.1, 0 }, { 0.6, -7 } }),
		{
			run(
				"bar",
				2.3 - 0.35 * b,
				0.6,
				if b == 2 then 1 else b,
				0.03,
				{ 0, 3, -2, 5, 1, -3, 2 },
				nil,
				{ delay = at + 0.12 }
			),
			ring(4.7 - 0.6 * b + 0.2 * take, at + 0.1, 0.1, 0.3, { shake = { 23, 0.9 } }),
		}
	)
end

-- Round and round overhead, a crack, and the rope creaks.
P.lasso = function(b, take)
	local whirl = 0.3 + 0.1 * b
	return {
		line("hiss", 1 - 0.15 * b, 0.95, {
			{ 0, 0.4, 0, 900 },
			{ whirl, 1, 0, 2300 - 300 * b },
			{ whirl + 0.03, 0, 0, 900 },
		}, { shake = { 11 + take - 1.5 * b, 0.95 } }),
		snap(whirl, 1.3, 1.35 - 0.2 * b, 900),
		line("reed", NOTE[math.min(b + 2, 4)] - 5, 0.55, {
			{ whirl + 0.08, 0, -2, 500 },
			{ whirl + 0.14, 1, 0, 1200 },
			{ whirl + 0.3 + 0.2 * b, 0.8, ({ 5, 7, 4 })[take], 1500 },
			{ whirl + 0.4 + 0.3 * b, 0, 2, 600 },
		}, { shake = { 19 - 2 * b, 0.85 } }),
		thump(whirl + 0.42 + 0.3 * b, 0.6 + 0.15 * b, 1.2 - 0.2 * b),
	}
end

-- A pad an octave lower than anybody expects, and drops.
P.cloud = function(b, take)
	local long = 0.6 + 0.5 * b
	local n = NOTE[math.min(b + 2, 4)] + (if b == 3 then 7 else 0)
	return {
		{
			sample = "horn",
			midi = n,
			sung = true,
			gain = 0.32,
			long = long,
			swell = { { 0, 0.15 }, { long * 0.3, 1 }, { long, 0 } },
			filter = { "Lowpass12dB", 900 },
			twin = { 7.02, 0.7 },
			vibrato = { 0.25, 3, 0 },
		},
		run(
			"sine",
			84 - 3 * b,
			0.42,
			b,
			0.06,
			({ { 0, 7, 3, 10, 5, 12, 0 }, { 12, 5, 9, 0, 7, 2, 4 }, { 4, 0, 12, 7, 2, 9, 5 } })[take],
			10
		),
		line(
			"hiss",
			1.3 - 0.15 * b,
			0.3 + 0.08 * b,
			{ { 0, 0.1, 0, 1800 }, { long * 0.4, 1, 0, 2600 - 400 * b }, { long, 0, 0, 1200 } }
		),
	}
end

-- A harp upwards; each bud says plop.
P.bloom = function(b, take)
	local at = if b == 3 then BREATH else 0
	local list = breath(b, 0.3)
	local steps = ({ { 0, 4, 7, 12, 16, 19, 24 }, { 0, 7, 4, 12, 9, 16, 24 }, { 0, 2, 7, 9, 14, 19, 24 } })[take]
	for index = 1, 2 + b do
		table.insert(
			list,
			play(
				"harp",
				NOTE[b + 1] + (if b == 3 then 12 else 0) + steps[index],
				at + (index - 1) * (0.05 + 0.02 * b),
				0.4,
				0.4
			)
		)
		list[#list].with = nil
	end
	table.insert(
		list,
		run(
			"sine",
			NOTE[b + 1] + 7,
			0.6,
			b,
			0.08 + 0.02 * b,
			{ 0, 5, 2, 9, 7, 12, 14 },
			-9,
			{ delay = at + 0.12 }
		)
	)
	table.insert(
		list,
		line(
			"hiss",
			1.5 - 0.2 * b,
			0.3,
			{ { at, 0, 0, 1500 }, { at + 0.15, 1, 0, 3500 }, { at + 0.4 + 0.3 * b, 0, 0, 2200 } }
		)
	)
	return list
end

-- Ping, and after a while somebody answers, farther away and lower.
P.echo = function(b, take)
	local n = NOTE[b + 1] + 12
	local wait = 0.26 + 0.12 * b
	local answer = ({ -5, -8, -3 })[take]
	return join(
		{
			ring(n, 0, 0.6, 0.12 + 0.05 * b, { twin = { 12.02, 0.25 } }),
			bar(n, 0, 0.6),
			line(
				"pipe",
				n + answer,
				0.42,
				{ { wait, 0, 0, 900 }, { wait + 0.05, 0.9, 0, 1200 }, { wait + 0.25 + 0.08 * b, 0, 0, 600 } }
			),
			line("pipe", n + answer, 0.24, {
				{ wait * 2, 0, 0, 700 },
				{ wait * 2 + 0.06, 0.9, 0, 900 },
				{ wait * 2 + 0.3 + 0.08 * b, 0, 0, 500 },
			}),
		},
		if b >= 1
			then {
				line(
					"sine",
					n - 12,
					0.2 + 0.1 * b,
					{ { wait * 3, 0, -5 }, { wait * 3 + 0.1, 1, -5 }, { wait * 3 + 0.3 + 0.15 * b, 0, -5 } }
				),
			}
			else {},
		if b == 3 then chest(3, 0.7, wait, 0.9) else {}
	)
end

for id, make in P do
	Make["power." .. id] = function(given, take)
		local b = clean(given.body)
		return {
			layers = make(b, take),
			key = "power." .. id .. "/" .. b,
			far = ({ 40, 90, 160, 700 })[b + 1],
			big = b >= 1,
			duck = if b == 3 then { 0.35, 1.2 } else nil,
			vary = 0.03,
		}
	end
	Tries["power." .. id] = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 } }
end

-- ─── The Hills ───────────────────────────────────────────────────────────────────────

-- Bronze: the tones do not fit, two of each beat against each other, and the high ones open late, as in a real gong.
Make["hill.gong"] = function(given, take)
	local studs = given.studs or 0
	local zone = if studs < 350 then 1 elseif studs < 1300 then 2 else 3
	local late = ({ 0, 0.25, 0.7 })[zone] -- sound needs its time; more would look like a mistake
	local soft = ({ 0.004, 0.08, 0.3 })[zone]
	local n = 48 + ({ 0, 0, -5 })[take]
	local function tone(semis: number, gain: number, decay: number, open: number): any
		return {
			sample = "sine",
			midi = n + semis,
			sung = true,
			gain = gain,
			delay = late,
			attack = soft,
			decay = decay,
			swell = { { 0, 1 - 0.8 * open }, { 0.35 * open + 0.01, 1 }, { 4.5, 0.9 } },
			long = math.min(4.4, decay * 2.2),
			release = 0.3,
			twin = { 0.14, 0.8 },
		}
	end
	local layers = { tone(12, 0.95, 1.9, 0), tone(18.7, 0.7, 1.7, 0.3) }
	if zone < 3 then
		table.insert(layers, tone(24.8, 0.5, 1.3, 0.8))
	else -- the one tone of it that a phone can play
		table.insert(layers, tone(24.8, 0.3, 1.1, 0.8))
	end
	if zone == 1 then
		join(layers, { snap(0, 0.5, 0.6, 500) }, shift(ground(3, 0.7), 0.01))
	else -- the mountains say it again
		table.insert(layers, tone(12, if zone == 3 then 0.5 else 0.35, 1.2, 0))
		layers[#layers].delay = late + 0.75
		layers[#layers].attack, layers[#layers].twin = 0.25, nil
	end
	return {
		layers = layers,
		key = "hill.gong/" .. zone,
		far = 1800,
		big = true,
		vary = 0,
		duck = { 0.2, 4 },
	}
end
Tries["hill.gong"] = { { studs = 0 }, { studs = 800 }, { studs = 2500 } }

-- Roots tear, stones roll off its back, and under it all something wakes up slowly.
Make["hill.rise"] = function(given, take)
	local stuff = Sizes.Matter[given.stuff or ""]
	return {
		key = "hill.rise",
		far = 700,
		big = true,
		duck = { 0.3, 2 },
		layers = join({
			line("reed", 43, 0.9, {
				{ 0, 0, -5, 300 },
				{ 0.5, 0.7, 0, 700 },
				{ 1.4, 1, ({ 7, 5, 9 })[take], 1300 },
				{ 2, 0, 2, 400 },
			}, { shake = { 9, 0.7 }, twin = { 12, 0.5 } }),
			{
				sample = "rumble",
				gain = 1.3,
				pitch = 0.75,
				attack = 0.2,
				long = 1.5,
				release = 0.9,
				filter = { "Bandpass", 450, 0.6 },
				shake = { 6, 0.5 },
			},
			line(
				"hiss",
				0.6,
				0.8,
				{ { 0.05, 0.2, 0, 500 }, { 0.9, 1, 0, 1300 }, { 2.1, 0, 0, 400 } },
				{ shake = { 13, 0.6 } }
			),
			line("bar", 1.6, 0.5, { { 0.6, 1 }, { 0.75, 0.2 }, { 0.8, 0 } }),
			Phrase.notes(
				"bar",
				1.4,
				0.5,
				"0.9 0.05 0 1 | 1.05 0.05 4 0.8 | 1.3 0.05 -3 1 | 1.42 0.05 2 0.7 | 1.7 0.05 5 0.6",
				{ sung = false }
			),
		}, if stuff then shift(stuff(3, 1.2, take), 1.3) else {}),
	}
end

-- Ho. Ho. Ho. The lake has rings in it.
Make["hill.laugh"] = function(given, take)
	local b = clean(given.body or 3)
	local n = NOTE[b + 1]
	local each = 0.16 + 0.07 * b
	local mouth, swell, bend = {}, {}, {}
	for index = 0, 3 + take % 2 do
		local at = index * each
		table.insert(swell, { at, 0 })
		table.insert(swell, { at + each * 0.15, 1 - 0.1 * index })
		table.insert(swell, { at + each * 0.75, 0 })
		table.insert(bend, { at, 5 - index })
		table.insert(bend, { at + each * 0.7, -index * 1.2 })
		table.insert(mouth, { at, 500 })
		table.insert(mouth, { at + each * 0.25, 1500 - 200 * b })
		table.insert(mouth, { at + each * 0.7, 500 })
	end
	local long = swell[#swell][1]
	local row = {
		sample = "vowel",
		midi = n,
		sung = true,
		gain = 0.4,
		bend = bend,
		swell = swell,
		mouth = mouth,
		filter = { "Lowpass12dB", 1200 },
		long = long,
		release = 0.05,
		twin = { 12, 0.5 },
	}
	local belly = table.clone(row)
	belly.sample, belly.gain, belly.mouth, belly.twin = "reed", if b >= 2 then 1.6 else 0.3, nil, nil
	belly.filter = { "Bandpass", 620, 0.8 }
	return {
		key = "hill.laugh/" .. b,
		far = 500,
		big = true,
		layers = join({ row, belly }, if b == 3 then shift(ground(3, 0.5), long) else {}),
	}
end
Tries["hill.laugh"] = { { body = 3 }, { body = 2 }, { body = 0 } }

-- A ribbon that is pulled: the farther, the higher and the tighter, until it has to give.
Make["hill.pull"] = function(given, take)
	local share = math.clamp((given.count or 1) / 12, 0, 1)
	return {
		key = "hill.pull",
		far = 250,
		vary = 0,
		layers = {
			line("nose", 60, 0.3, {
				{ 0, 0, 12 * share - 1, 600 },
				{ 0.05, 1, 12 * share + 2, 900 + 1500 * share },
				{ 0.22, 0, 12 * share + 1, 700 },
			}, { shake = { 18 + 14 * share, 0.8 } }),
			bar(
				72
					+ ({ 0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 28 })[math.clamp(
						math.round(share * 12),
						1,
						12
					)],
				0,
				0.6 + 0.1 * take
			),
		},
	}
end
Tries["hill.pull"] = { { count = 4 } }

-- A door as large as a church, and behind it a room.
Make["hill.hollow"] = function(_, take)
	return {
		key = "hill.hollow",
		far = 300,
		big = true,
		vary = 0,
		duck = { 0.3, 2.5 },
		layers = {
			line(
				"reed",
				38,
				0.9,
				{ { 0, 0, 0, 400 }, { 0.1, 1, 0, 700 }, { 0.8, 0.7, 4, 900 }, { 1, 0, 0, 400 } },
				{ shake = { 14, 0.9 } }
			),
			line("hiss", 0.4, 1, { { 0.5, 0, 0, 300 }, { 1, 1, 0, 700 }, { 2.4, 0, 0, 350 } }),
			play("choir", 60, 0.9, 1.6, 0.4),
			play("choir", 67, 0.95, 1.6, 0.35),
			play("glass", 79 + ({ 0, 4, 5 })[take], 1.2, 1.2, 0.35),
			Phrase.notes("sine", 84, 0.3, "1.5 0.08 7 1 -9 | 1.9 0.08 0 0.7 -9 | 2.4 0.08 4 0.4 -9"),
		},
	}
end

-- Down again, one last breath out, and the birds come back.
Make["hill.sleep"] = function(_, take)
	return {
		key = "hill.sleep",
		far = 600,
		big = true,
		layers = join({
			line("horn", 43, 0.7, {
				{ 0, 0, 7, 400 },
				{ 0.5, 1, 5, 900 },
				{ 1.8, 0.6, -5, 500 },
				{ 2.4, 0, -7, 300 },
			}, { twin = { 12, 0.6 }, vibrato = { 0.3, 3, 0.4 } }),
			line("hiss", 0.5, 0.8, { { 1.2, 0, 0, 900 }, { 1.7, 1, 0, 700 }, { 3.2, 0, 0, 250 } }),
			Phrase.notes(
				"sine",
				96,
				0.12,
				({
					"2.6 0.07 0 1 3 | 2.75 0.1 -3 0.8 2 | 3 0.07 4 1 3",
					"2.7 0.1 4 1 -3 | 2.85 0.07 7 0.8 -3 | 3.1 0.1 0 0.7 3",
					"2.6 0.05 7 1 -3 | 2.7 0.05 7 1 -3 | 2.8 0.2 4 0.8 3",
				})[take]
			),
		}, shift(ground(3, 0.7), 1)),
	}
end

-- The three who call the Hill of a land: { instrument, semitones above C of her octave } three times, seconds between. As in design/wild/lands, where a page names
-- them; else the kitten, the horse and the house at home there (content/Lands).
local CHORDS: { [string]: { any } } = {
	toon = { { "ukulele", 0 }, { "kazoo", 4 }, { "clarinet", 7 }, 0.3 },
	jelly = { { "drops", 7 }, { "hum", 4 }, { "strings", 0 }, 0.42 },
	clay = { { "accordion", 0 }, { "round", 0 }, { "tom", 0 }, 0.25 },
	plush = { { "choir", 4 }, { "whistle", 7 }, { "sheep", 0 }, 0.36 },
	foil = { { "accordion", 7 }, { "saw", 4 }, { "brass", 0 }, 0.3 },
	painted = { { "harp", 9 }, { "banjo", 4 }, { "flute", 0 }, 0.27 },
	film = { { "piano", 9 }, { "saw", 0 }, { "ocarina", 4 }, 0.33 },
	fluff = { { "glock", 7 }, { "toypiano", 2 }, { "tuba", 0 }, 0.39 },
	moon = { { "musicbox", 14 }, { "tuba", 7 }, { "choir", 0 }, 0.5 },
}
Make.call = function(given)
	local land = CHORDS[given.land or ""] or CHORDS.toon
	local count = math.clamp(math.round(given.count or 3), 1, 3)
	local layers = {}
	for body = 0, count - 1 do
		local who = land[body + 1]
		local at = body * land[4]
		local row = play(who[1], NOTE[body + 1] + who[2], at, 1.5 - at, 0.6)
		if Instruments[who[1]].pitch then -- a drum has no note
			row.midi = nil
			local again = table.clone(row)
			again.delay = at + land[4] * 0.75
			table.insert(layers, again)
		end
		if #layers > 4 then
			row.with = nil
		end
		table.insert(layers, row)
	end
	if given.answer then
		join(layers, {
			line(
				"horn",
				48,
				0.6,
				{ { 1.7, 0, 0, 300 }, { 2.3, 1, 0, 700 }, { 3.4, 0, 0, 300 } },
				{ twin = { 7.02, 0.7 } }
			),
			line(
				"reed",
				48,
				0.5,
				{ { 1.75, 0, 0 }, { 2.3, 1, 0 }, { 3.3, 0, 0 } },
				{ filter = { "Bandpass", 600, 0.8 }, shake = { 6, 0.6 } }
			),
		})
	end
	return {
		layers = layers,
		key = "call/" .. (given.land or "toon"),
		far = 250,
		big = true,
		vary = 0,
		duck = { 0.12, 2.5 },
	}
end
Tries.call = {}
for land in CHORDS do
	table.insert(Tries.call, { land = land, count = 3 })
end
table.sort(Tries.call, function(a, b)
	return a.land < b.land
end)

-- ─── The four silhouettes, and the first light ─────────────────────────────────────

-- A silhouette is put out: her note is snuffed like a candle, a breath after the pop.
Make["shape.out"] = function(given, take)
	local b = clean(given.body)
	local n = NOTE[b + 1] + (if b == 3 then 12 else 0)
	return {
		key = "shape.out/" .. b,
		vary = 0,
		big = true,
		layers = {
			line("sine", n, 0.6, {
				{ 0.1, 0, 0 },
				{ 0.11, 1, 0 },
				{ 0.2, 0.7, 0 },
				{ 0.42, 0, -5 },
			}, { twin = { 12.04, 0.3 } }),
			line("reed", n, 0.25, { { 0.1, 0, 0, 1800 }, { 0.12, 1, 0, 1800 }, { 0.36, 0, -5, 300 } }),
			puff(0.3, 0.3, 1.5 - 0.15 * b + 0.05 * take, 0.16, 1500),
		},
	}
end
Tries["shape.out"] = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 } }

-- It glows again. first: this one she has never had; it opens like a door with the sun behind it.
Make["shape.lit"] = function(given, take)
	local b = clean(given.body)
	local n = NOTE[b + 1] + (if b == 3 then 12 else 0)
	if not given.first then
		return {
			key = "shape.lit/" .. b,
			vary = 0,
			big = true,
			layers = {
				line("sine", n, 0.4, { { 0, 0, -5 }, { 0.09, 0.7, 0 }, { 0.16, 1, 0 }, { 0.4, 0, 0 } }),
				bar(n, 0.09, 0.8),
				ring(n + 12, 0.09, 0.18, 0.25, { twin = { ({ 7.02, 4.02, 7.02 })[take], 0.4 } }),
			},
		}
	end
	return {
		key = "shape.first",
		vary = 0,
		big = true,
		duck = { 0.35, 1.6 },
		layers = {
			line(
				"sine",
				n,
				0.5,
				{ { 0, 0, -12 }, { 0.26, 0.6, 0 }, { 0.34, 1, 0 }, { 0.9, 0, 0 } },
				{ twin = { 0.09, 0.7 } }
			),
			line(
				"horn",
				n,
				0.55,
				{ { 0, 0, -5, 300 }, { 0.3, 0.8, 0, 900 }, { 0.42, 1, 0, 1900 }, { 1.3, 0, 0, 500 } },
				{
					twin = { 7.02, 0.7 },
				}
			),
			bar(n + 12, 0.3, 0.9),
			bar(n + 16, 0.42, 0.7),
			bar(n + 19, 0.54, 0.7),
			bar(n + 24, 0.66, 0.8),
			ring(n + 24, 0.66, 0.3, 0.6, { twin = { 7.02, 0.4 } }),
			puff(0.3, 0.2, 1.7 + 0.05 * take, 0.5, 5000),
		},
	}
end
Tries["shape.lit"] = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 }, { body = 2, first = true } }

-- The one light that is left, in your hand: the brightest sound of the evening, and it stays a while.
Make["light.catch"] = function(_, take)
	return {
		key = "light.catch",
		vary = 0,
		big = true,
		duck = { 0.25, 2 },
		layers = {
			plop(72, 0, 0.5, 12, 0.07),
			bar(84, 0.06, 0.7),
			bar(88, 0.12, 0.7),
			bar(91, 0.18, 0.7),
			bar(96, 0.24, 0.8),
			ring(84, 0.24, 0.3, 0.9, { twin = { 7.02, 0.6 } }),
			ring(96, 0.26, 0.16, 0.7, { twin = { ({ 4.02, 7.02, 0.1 })[take], 0.5 } }),
			ring(72, 0.24, 0.3, 0.8, { twin = { 4.02, 0.6 } }),
		},
	}
end

-- The vacuum of the Baron swallows something: it is pulled long, and then it is gone. The gulp comes after 0.45 s.
Make.shloop = function(given, take)
	local b = clean(given.body)
	local n = NOTE[b + 1]
	return {
		key = "shloop/" .. b,
		far = ({ 60, 90, 160, 320 })[b + 1],
		layers = {
			line("hiss", 0.9 - 0.12 * b, 0.6, {
				{ 0, 0.05, 0, 500 },
				{ 0.3, 0.7, 0, 1500 - 200 * b },
				{ 0.42, 1, 0, 2400 - 300 * b },
				{ 0.44, 0, 0, 2400 - 300 * b },
			}),
			line("nose", n, 0.5, {
				{ 0, 0, 0, 500 },
				{ 0.08, 0.6, -2, 700 },
				{ 0.4, 1, 14 + take, 1900 },
				{ 0.44, 0, 19, 1900 },
			}, { shake = { 22 - 4 * b, 0.5 } }),
			plop(n + (if b == 3 then 12 else 0), 0.45, 0.9, -9, 0.12),
			thump(0.45, 0.6 + 0.15 * b, 1.3 - 0.2 * b),
		},
	}
end
Tries.shloop = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 } }

-- Bricks that fall in a row (system chain): tink, tonk, TOCK, BOMM. note = which one, up a scale of five tones.
local FIVE = { 0, 2, 4, 7, 9, 12, 14, 16, 19, 21 }
Make.topple = function(given, take)
	local b = clean(given.body)
	local n = ({ 72, 60, 48, 36 })[b + 1] + FIVE[math.clamp(math.round(given.note or 0), 0, 9) + 1]
	local layers = {
		bar(n, 0, 0.9, 0.05 + 0.05 * b),
		{
			sample = "crack",
			pitch = ({ 1.9, 1.35, 0.95, 0.65 })[b + 1] * (0.94 + 0.03 * take),
			gain = 0.5,
			long = 0.03 + 0.02 * b,
			release = 0.04,
			filter = { "Bandpass", ({ 1700, 1200, 850, 600 })[b + 1], 0.9 },
		},
	}
	if b >= 2 then -- its octave, for small speakers
		table.insert(layers, bar(n + 12, 0.005, 0.55, 0.12))
	end
	if b >= 1 then
		join(layers, ground(b, 0.55))
	end
	return { layers = layers, key = "topple/" .. b, far = ({ 30, 50, 110, 250 })[b + 1], vary = 0.02 }
end
Tries.topple =
	{ { body = 0, note = 4 }, { body = 1, note = 4 }, { body = 2, note = 4 }, { body = 3, note = 4 } }

-- ─── Home ────────────────────────────────────────────────────────────────────────────

Make["home.place"] = function(given, take)
	local b = clean(given.body)
	return {
		key = "home.place/" .. b,
		far = 60,
		layers = join(ground(b, 0.7), {
			bar(NOTE[b + 1] + (if b == 3 then 12 else 0), 0, 0.8),
			bar(NOTE[b + 1] + (if b == 3 then 12 else 0) + ({ 7, 4, 12 })[take], 0.09 + 0.03 * b, 0.7),
			puff(0.02, 0.3, 1.2 - 0.2 * b, 0.15 + 0.08 * b, 900),
		}),
	}
end
Tries["home.place"] = { { body = 0 }, { body = 1 }, { body = 2 }, { body = 3 } }

Make["home.pocket"] = function(_, take)
	return {
		key = "home.pocket",
		layers = {
			line("sine", 84, 0.7, { { 0, 0.6, -5 }, { 0.09, 1, ({ 7, 9, 5 })[take] }, { 0.13, 0, 12 } }),
			puff(0.08, 0.45, 0.9, 0.16, 700),
			line("nose", 72, 0.18, { { 0.12, 0, -3, 800 }, { 0.16, 1, 2, 1600 }, { 0.24, 0, -4, 700 } }),
			thump(0.13, 0.7, 1.5),
		},
	}
end

-- One stroke of each workplace, short, so that twelve of them make a rhythm and not a noise. count = the how manieth of its bar.
local WORK: { [string]: (number, number) -> { any } } = {
	garden = function(n, _) -- a plop out of the earth
		return { plop(72 + ({ 0, 4, 7, 4 })[n], 0, 0.7, 7, 0.09) }
	end,
	rain = function(n, take)
		return { plop(91 + ({ 0, -3, 4, 2 })[n], 0, 0.4, -8, 0.05), plop(88 + take, 0.09, 0.3, -8, 0.05) }
	end,
	oven = function(n, _) -- the lid, and a puff
		return {
			{ sample = "bar", pitch = 0.9 + 0.1 * n, gain = 1, long = 0.04, release = 0.03 },
			puff(0.03, 0.35, 0.8, 0.12, 700),
		}
	end,
	dynamo = function(n, _)
		return {
			line("reed", 60 + ({ 0, 0, 7, 0 })[n], 0.4, { { 0, 0, 0 }, { 0.02, 1, 0 }, { 0.14, 0, 3 } }, {
				shake = { 40, 0.7 },
				filter = { "Bandpass", 1500, 0.8 },
			}),
		}
	end,
	press = function(_, take)
		return {
			thump(0, 1, 0.85 + 0.04 * take),
			line("reed", 50, 0.35, { -- the wood of the spindle groans
				{ 0.05, 0, 4, 1100 },
				{ 0.12, 1, 2, 1100 },
				{ 0.28, 0, -3, 600 },
			}),
			{
				sample = "crack",
				pitch = 0.7,
				gain = 0.6,
				long = 0.05,
				release = 0.05,
				filter = { "Bandpass", 700, 0.8 },
			},
		}
	end,
	collector = function(n, _)
		return { line("sine", 67, 0.5, { { 0, 0.1, 12 }, { 0.12, 1, ({ 0, 2, 4, 2 })[n] }, { 0.13, 0, 0 } }) }
	end,
	mill = function(_, take)
		return {
			line(
				"hiss",
				0.8,
				0.6,
				{ { 0, 0, 0, 600 }, { 0.1, 1, 0, 1400 + 100 * take }, { 0.24, 0, 0, 600 } }
			),
		}
	end,
	dye = function(n, _)
		return {
			line("water", 1.3, 0.6, { { 0, 0.4, 0, 700 }, { 0.05, 1, 0, 1700 }, { 0.16, 0, 0, 600 } }),
			plop(76 + 2 * n, 0.05, 0.3, 9, 0.06),
		}
	end,
	fetch = function(n, _)
		return {
			{
				sample = "crack",
				pitch = 1.7,
				gain = 0.7,
				long = 0.02,
				filter = { "Bandpass", 1500 + 150 * n, 1 },
			},
		}
	end,
	post = function(n, _) -- stamped
		return { thump(0, 0.8, 1.5), bar(84 + ({ 0, 0, 7, 4 })[n], 0.01, 0.5, 0.03) }
	end,
	copier = function(n, _)
		return { bar(79 + ({ 0, 2, 5, 2 })[n], 0, 0.6, 0.04), bar(79 + ({ 0, 2, 5, 2 })[n], 0.125, 0.4, 0.04) }
	end,
	tower = function(n, _)
		return { ring(84 + ({ 0, 7, 4, 7 })[n], 0, 0.35, 0.2, { twin = { 12.03, 0.25 } }) }
	end,
}
Make.work = function(given, take)
	local place = if WORK[given.place or ""] then given.place else "garden"
	return {
		key = "work/" .. place,
		far = 45,
		vary = 0.02,
		layers = WORK[place]((math.round(given.count or 1) - 1) % 4 + 1, take),
	}
end
Tries.work = {}
for place in WORK do
	table.insert(Tries.work, { place = place, count = 1 })
end
table.sort(Tries.work, function(a, b)
	return a.place < b.place
end)

Golden(Make, Tries) -- the light, hearts, the giant under the home
Duels(Make, Tries) -- the powers in the ring
Touches(Make, Tries) -- a finger on a body, a paw on a cloud
Days(Make, Tries) -- crumbs, off and on, the morning, what one has learnt
Weathers(Make) -- one bar for each law of the weather

return { Rows = Sizes.rows(Make), Make = Make, Tries = Tries, Chords = CHORDS, Places = WORK }
