--# selene: allow(mixed_table)
--[[
	Sizes: one hears how big it is. The sounds of the open world that depend on a body: 0 kitten, 1 horse, 2 house, 3 hill
	(content/Big), and on what it is made of (content/Stuffs). NOBODY HAS HEARD THEM YET.

	They are played like any other sound, with more options (Sounds.luau takes them in; Sound.luau calls `make`):

	  Stage.Sound:Play("size", { body = 3, was = 1, stuff = "jelly", line = "staticat", at = part })

	  size            body, was, stuff, line    the pop into another body: from the note of the old one to the note of the new
	  size.no         body                      not now: too few lights, somebody stands on it
	  lights          count, was                lights came (count > was) or went: each one more makes the chord fuller
	  light           count                     one light, the count-th, reaches the hand
	  step            body, stuff               a foot comes down
	  drop            body, stuff, force 0..1   she lands
	  clash           body, other, stuff, soft  who won and who lost, and what each is made of; the same size: a tie
	  ring.pick       body                      your thumb on a silhouette: a soft knock in the octave of that body
	  ring.star       count                     the first, second, third star round a head
	  ring.bow ring.sit ring.win ring.lose ring.swap                    the fight begins, one is out, it is over
	  hold.back hold.keep                       its lights go home into it; they stay with you

	line = whose voice goes with it (`loser` = the other one's, in a clash). Every sound has three takes, never the same twice in a row.

	How it is told: every size has a note, an octave apart, and a length, twice as long each. A small speaker plays no bass, so
	house and hill also have a chest between 500 and 900 Hz that trembles slowly, and a tail.
	SHELF, at the end, is written by audio/studio/jokes.py sizes --shelf.
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

local Phrase = require(script.Parent.Phrase)
local Shelf = require(script.Parent.SizesShelf)
local line, notes, bar, ring = Phrase.line, Phrase.notes, Phrase.bar, Phrase.ring
local puff, snap, thump, deep, plop = Phrase.puff, Phrase.snap, Phrase.thump, Phrase.deep, Phrase.plop

local NOTE = { 84, 72, 60, 48 } -- of the four bodies: C6, C5, C4, C3
local LONG = { 0.13, 0.26, 0.5, 0.95 } -- seconds a body answers when it is touched
local LOW = { 1, 0.68, 0.45, 0.28 } -- how much slower its noises are
local FAR = { 22, 45, 110, 320 } -- studs at which it is half as loud

local function shift(list: { any }, seconds: number): { any }
	for _, layer in list do
		layer.delay = (layer.delay or 0) + seconds
	end
	return list
end
local function join(into: { any }, ...: any): { any }
	for _, list in { ... } do
		for _, layer in list do
			table.insert(into, layer)
		end
	end
	return into
end

-- ─── The nine stuffs: what a touch of them sounds like, for a body b = 0..3 ───────────
-- One or two voices each. g = how hard, take = 1..3.

local MATTER: { [string]: (number, number, number) -> { any } } = {
	-- Drawn with a pen: a ruler on the edge of a desk.
	ink = function(b, g, take)
		return {
			ring(NOTE[b + 1] + ({ 7, 12, 4 })[take], 0, 0.42 * g, 0.07 + 0.07 * b, {
				vibrato = { 1.6, 17 - 3.5 * b, 0 },
				bend = { { 0, 2 }, { 0.06 + 0.05 * b, 0 } },
			}),
			snap(0, 0.6 * g, 1.9 * LOW[b + 1] ^ 0.6, 1300 - 250 * b),
		}
	end,
	-- A pudding that has been pushed, and cannot stop at once.
	jelly = function(b, g, take)
		local long = LONG[b + 1] * 1.5
		local wide = 3.5 - 0.4 * b
		return {
			ring(NOTE[b + 1] + ({ 0, 4, 7 })[take], 0, 0.62 * g, long * 0.55, {
				vibrato = { wide, 13 - 2.8 * b, 0 },
			}),
			plop(NOTE[b + 1] + 7, 0.02 + 0.03 * b, 0.5 * g, 9, 0.07 + 0.04 * b),
		}
	end,
	-- Wet and heavy: pressed, and it lets go again.
	clay = function(b, g, take)
		local s = LONG[b + 1] * ({ 0.8, 1, 0.9 })[take]
		local top = 1500 - 300 * b
		return {
			line("hiss", 0.9 * LOW[b + 1] ^ 0.5, 0.9 * g, {
				{ 0, 0.4, 0, top * 0.3 },
				{ s * 0.25, 1, 0, top },
				{ s * 0.45, 0.25, 0, top * 0.35 },
				{ s * 0.7, 0.7, 0, top * ({ 1.2, 0.8, 1.5 })[take] },
				{ s, 0, 0, top * 0.3 },
			}),
			thump(0, 0.8 * g, 1.1 * LOW[b + 1] ^ 0.6),
		}
	end,
	-- A cushion, and the squeaker inside that nobody can take out.
	plush = function(b, g, take)
		local s = 0.09 + 0.07 * b
		local up = ({ 4, 7, 2 })[take]
		return {
			line("nose", NOTE[b + 1] + (if b == 3 then 12 else 7), 0.3 * g, {
				{ 0.01, 0, -4, 700 },
				{ 0.01 + s * 0.4, 1, up, 2000 - 250 * b },
				{ 0.01 + s, 0.2, 0, 900 },
				{ 0.01 + s * 1.2, 0.6, 1, 1300 },
				{ 0.01 + s * 1.8, 0, -5, 500 },
			}),
			line("hiss", 0.7 * LOW[b + 1] ^ 0.4, 0.7 * g, {
				{ 0, 1, 0, 900 - 150 * b },
				{ LONG[b + 1] * 0.7, 0, 0, 300 },
			}),
		}
	end,
	-- Crinkled foil round a balloon.
	foil = function(b, g, take)
		local s = LONG[b + 1]
		return {
			line("hiss", 1.8 * LOW[b + 1] ^ 0.4, 0.55 * g, {
				{ 0, 1, 0, 5200 - 900 * b },
				{ s * 0.3, 0.5, 0, 3600 - 500 * b },
				{ s, 0, 0, 4600 - 900 * b },
			}, { shake = { ({ 41, 33, 52 })[take] - 6 * b, 0.95 } }),
			ring(({ 5.1, 5.7, 4.6 })[take] * LOW[b + 1] ^ 0.8, 0, 0.17 * g, 0.05 + 0.09 * b, {
				shake = { 38 - 8 * b, 0.6 },
			}),
		}
	end,
	-- A full brush put down on wet paper, and a drip.
	paint = function(b, g, take)
		local s = LONG[b + 1]
		return {
			line("water", 1.6 * LOW[b + 1] ^ 0.5, 0.75 * g, {
				{ 0, 0.3, 0, 900 },
				{ s * 0.3, 1, 0, 2600 - 450 * b },
				{ s, 0, 0, 700 },
			}),
			plop(NOTE[b + 1] + ({ 4, 7, 0 })[take], s * 0.6, 0.5 * g, -7, 0.08 + 0.04 * b),
		}
	end,
	-- Twenty-four pictures a second, and a tape that is not quite even.
	film = function(b, g, take)
		local s = 0.12 + LONG[b + 1] * 0.8
		return {
			line("hiss", 1.1 * LOW[b + 1] ^ 0.4, 0.9 * g, {
				{ 0, 1, 0, 2400 - 450 * b },
				{ s, 0, 0, 1700 - 300 * b },
			}, { shake = { 24, 1 } }),
			ring(NOTE[b + 1] + ({ 0, 7, 4 })[take], 0, 0.3 * g, 0.08 + 0.08 * b, {
				vibrato = { 0.7, 8, 0 },
				bend = { { 0, 0 }, { s, -1.5 } },
			}),
		}
	end,
	-- Almost nothing: the air that goes out of a cloud.
	fluff = function(b, g, take)
		local s = 0.12 + LONG[b + 1]
		local top = 1500 - 280 * b
		return {
			line("hiss", 0.8 * LOW[b + 1] ^ 0.3, 0.85 * g, {
				{ 0, 0.2, 0, top * 0.6 },
				{ s * ({ 0.2, 0.3, 0.14 })[take], 1, 0, top },
				{ s, 0, 0, top * 0.35 },
			}),
			line("sine", NOTE[b + 1] + ({ 0, 4, 7 })[take], 0.25 * g, {
				{ 0, 0, -2 },
				{ s * 0.3, 1, 0 },
				{ s, 0, 0 },
			}),
		}
	end,
	-- Glass in no air: it rings and has no hurry.
	moon = function(b, g, take)
		return {
			ring(
				NOTE[b + 1] + ({ 12, 7, if b == 0 then 4 else 16 })[take],
				0,
				0.4 * g,
				0.28 + 0.14 * b,
				{ twin = { 7.02, 0.4 } }
			),
			ring(NOTE[b + 1], 0, 0.35 * g, 0.12 + 0.12 * b, { bend = { { 0, 3 }, { 0.05, 0 } } }),
		}
	end,
}

-- The part of a blow that a small speaker can play.
local function slap(gain: number, pitch: number, long: number, hz: number): any
	return {
		sample = "boom",
		gain = gain,
		pitch = pitch,
		long = long * 0.4,
		release = long * 0.6,
		filter = { "Bandpass", hz, 0.8 },
	}
end

-- The weight of a body on the ground.
local function ground(b: number, g: number): { any }
	if b == 0 then
		return { thump(0, 0.35 * g, 1.9) }
	elseif b == 1 then
		return { thump(0, 0.9 * g, 1.05), deep(0, 0.25 * g, 1.3, 0.12) }
	elseif b == 2 then
		return { deep(0, 0.5 * g, 0.85, 0.36), slap(0.9 * g, 1.15, 0.24, 760), thump(0, 0.8 * g, 0.75) }
	end
	return {
		deep(0, 0.6 * g, 0.6, 0.9),
		slap(1.2 * g, 0.72, 0.5, 520),
		{
			sample = "rumble",
			gain = 0.9 * g,
			pitch = 0.8,
			long = 0.5,
			release = 0.8,
			delay = 0.03,
			filter = { "Bandpass", 480, 0.7 },
			shake = { 7, 0.4 },
		},
	}
end

-- What a small speaker plays of a big body: a chest that trembles. Nothing for the small ones.
local function chest(b: number, g: number, delay: number, long: number, bend: any?): { any }
	if b < 2 then
		return {}
	end
	return {
		{
			sample = "reed",
			midi = NOTE[b + 1],
			sung = true,
			gain = (if b == 3 then 3 else 1.9) * g,
			delay = delay,
			long = long,
			release = 0.1,
			swell = { { 0, 0 }, { 0.03, 1 }, { long * 0.35, 0.6 }, { long, 0 } },
			bend = bend,
			shake = { if b == 3 then 9 else 15, 0.55 },
			filter = { "Bandpass", if b == 3 then 560 else 820, 0.8 },
		},
	}
end

-- ─── The sounds ──────────────────────────────────────────────────────────────────────

local Make: { [string]: (any, number) -> any } = {}

local function clean(value: any, otherwise: number): number
	return math.clamp(math.round(tonumber(value) or otherwise), 0, 3)
end

-- Pop: at once a cork; then the voice of the body slides from the old note to the new one and springs back from it; when it
-- stands, the ground and the stuff answer. Down: the air goes out, and at the end she is a cork herself.
Make.size = function(given, take)
	local b = clean(given.body, 1)
	local was = clean(given.was, if b > 0 then b - 1 else 1)
	local up = b >= was
	local from = NOTE[was + 1] - NOTE[b + 1] -- semitones above where it ends
	local slide = 0.07 + 0.035 * math.max(b, was)
	local spring = ({ 3, 4, 2 })[take] * (if up then -1 else 1)
	local tail = LONG[b + 1]
	local layers = {
		snap(0, 0.8, 1.7 * LOW[was + 1] ^ 0.35, 1100),
		line("sine", NOTE[b + 1], if b == 3 then 1 else 0.85, {
			{ 0, 0.8, from },
			{ slide, 1, spring },
			{ slide + 0.045 + 0.02 * b, 0.9, -spring * (if take == 2 then 0.8 else 0.35) },
			{ slide + 0.1 + 0.04 * b, 0.7, if take == 2 then spring * 0.4 else 0 },
			{ slide + 0.1 + tail, 0, 0 },
		}),
	}
	if up then
		join(
			layers,
			shift(ground(b, 0.85), slide),
			chest(
				b,
				1,
				slide * 0.6,
				tail + 0.12,
				{ { 0, from * 0.4 }, { slide * 0.5, spring }, { slide, 0 } }
			)
		)
	else
		table.insert(layers, puff(0, 0.5, 1.3 * LOW[was + 1] ^ 0.4, 0.1 + 0.05 * was, 900))
		table.insert(layers, plop(NOTE[b + 1] + 12, slide + 0.03, 0.6, 12, 0.06 + 0.02 * b))
		join(layers, chest(b, 0.7, slide * 0.6, tail * 0.7))
	end
	local stuff = MATTER[given.stuff or ""]
	if stuff then
		join(layers, shift(stuff(b, (if up then 0.8 else 0.65) * (1 + 0.3 * b), take), slide + 0.02))
	end
	return {
		layers = layers,
		far = math.max(FAR[b + 1], 40),
		big = b >= 2,
		key = "size/" .. b .. (if up then "u" else "d"),
		says = {
			{
				what = if up then "swell" else "shrink",
				body = b,
				stuff = given.stuff,
				volume = 0.75,
				delay = 0.05,
				line = given.line,
			},
		},
	}
end

-- It would like to, swells a little, and does not.
Make["size.no"] = function(given, take)
	local b = clean(given.body, 1)
	local n = NOTE[b + 1]
	return {
		key = "size.no",
		far = FAR[b + 1],
		layers = {
			line("sine", n, 0.7, {
				{ 0, 0.4, 0 },
				{ 0.07, 1, ({ 2.5, 3, 2 })[take] },
				{ 0.13, 0.5, -1 },
				{ 0.19, 0.8, 1.2 },
				{ 0.26, 0.4, -0.6 },
				{ 0.34, 0, 0 },
			}),
			{
				sample = "bar",
				midi = n + ({ 7, 5, 9 })[take],
				sung = true,
				gain = 0.7,
				long = 0.04,
				release = 0.04,
				delay = 0.02,
			},
			{
				sample = "bar",
				midi = n + ({ 0, 0, 4 })[take],
				sung = true,
				gain = 0.6,
				long = 0.05,
				release = 0.04,
				delay = 0.14,
			},
		},
	}
end

-- Lights are the notes of one chord. One: a fifth of nothing, thin. Three: a chord. Eight: the ground opens under it.
-- Twelve: from the lowest to the highest, everything there is.
local CHORD = { 84, 79, 88, 91, 76, 96, 72, 60, 98, 67, 103, 48 }
local function held(count: number, delay: number, g: number): { any }
	local list = {}
	-- Few voices, each with a second one beside it: root and fifth, the third, the ground.
	table.insert(list, ring(72, delay, 0.2 * g, 0.5 + 0.05 * count, { twin = { 7.02, 0.7 } }))
	if count >= 3 then
		table.insert(list, ring(76, delay, 0.2 * g, 0.55 + 0.05 * count, { twin = { 8, 0.6 } }))
	end
	if count >= 5 then
		table.insert(list, ring(91, delay + 0.02, 0.12 * g, 0.6, { twin = { 5, 0.6 } }))
	end
	if count >= 8 then
		table.insert(list, {
			sample = "horn",
			midi = 60,
			sung = true,
			gain = 0.17 * g,
			attack = 0.06,
			decay = 0.8,
			long = 1.3,
			release = 0.3,
			delay = delay,
			filter = { "Lowpass12dB", 1500 },
			twin = { -12, 0.8 },
		})
	end
	if count >= 12 then
		table.insert(list, ring(98, delay + 0.05, 0.12 * g, 0.9, { shake = { 6, 0.4 }, twin = { 5, 0.7 } }))
	end
	return list
end

Make.lights = function(given, take)
	local count = math.clamp(math.round(given.count or 1), 0, 20)
	local was = math.clamp(math.round(given.was or 0), 0, 20)
	local came = count >= was
	local low, high = math.min(count, was), math.min(math.max(count, was), #CHORD)
	local layers = {}
	local many = math.max(1, high - low)
	local each = math.min(5, many) -- so many are heard one by one
	local gap = if came then 0.055 else 0.07
	for index = 1, each do
		local which = low + math.ceil(index * many / each)
		local note = CHORD[math.clamp(if came then which else high + low + 1 - which, 1, #CHORD)]
		if came then
			table.insert(
				layers,
				bar(note + (if note < 72 then 12 else 0), (index - 1) * gap, 0.55 + 0.06 * index)
			)
		else -- away it goes: each one looks back once
			table.insert(
				layers,
				line("sine", note + (if note < 72 then 12 else 0), 0.38, {
					{ (index - 1) * gap, 0, 0 },
					{ (index - 1) * gap + 0.015, 1, 0 },
					{ (index - 1) * gap + 0.12, 0.5, 0 },
					{ (index - 1) * gap + 0.26, 0, 5 },
				})
			)
		end
	end
	if count > 0 then
		join(layers, held(count, each * gap, if came then 1 else 0.6))
	end
	if came and take > 1 then -- dust of gold
		table.insert(layers, puff(each * gap, 0.12, 1.8 + 0.1 * take, 0.35, 7000))
	end
	return {
		layers = layers,
		key = "lights/" .. (if came then "in" else "out"),
		big = true,
		vary = 0,
		far = 60,
	}
end

Make.light = function(given, take)
	local count = math.clamp(math.round(given.count or 1), 1, 12)
	local note = CHORD[count]
	note += if note < 72 then 12 else 0
	return {
		key = "light",
		vary = 0,
		far = 60,
		layers = {
			bar(note, 0, 0.7),
			ring(note, 0, 0.35, 0.22 + 0.02 * count, { twin = { 12.03, ({ 0.3, 0.15, 0.4 })[take] } }),
			-- the chord it falls into
			ring(if count > 2 then 76 else 72, 0.03, 0.1 + 0.012 * count, 0.4, { twin = { 7.02, 0.6 } }),
		},
	}
end

-- Four gaits and nine soles. The kitten hardly touches, the hill arrives after itself.
Make.step = function(given, take)
	local b = clean(given.body, 1)
	local hit = ({ 1, 0.86, 1.1 })[take]
	local layers = {}
	if b == 0 then
		layers = { thump(0, 0.3 * hit, 1.9 + 0.1 * take), bar(NOTE[1] + ({ 0, 4, 2 })[take], 0, 0.12, 0.012) }
	elseif b == 1 then -- a hoof: it is two sounds
		layers = {
			thump(0, 0.8 * hit, 1.15),
			{
				sample = "bar",
				pitch = 1.15 + 0.08 * take,
				gain = 0.75 * hit,
				long = 0.03,
				release = 0.03,
				delay = 0.018,
			},
		}
	elseif b == 2 then -- plates rattle on a shelf
		layers = {
			deep(0, 0.4 * hit, 0.9, 0.3),
			slap(0.7 * hit, 1.2 + 0.05 * take, 0.18, 800),
			thump(0, 0.7 * hit, 0.75),
			ring(({ 4.7, 5.3, 5 })[take], 0.05, 0.05, 0.14, { shake = { 27, 0.9 } }),
		}
	else -- first the ground, then the sound of it, then what falls down because of it
		layers = {
			deep(0, 0.55 * hit, 0.6, 0.8),
			slap(1 * hit, 0.7 + 0.04 * take, 0.45, 520),
			{
				sample = "rumble",
				gain = 0.7 * hit,
				pitch = 0.75 + 0.04 * take,
				long = 0.45,
				release = 0.9,
				filter = { "Bandpass", 460, 0.7 },
			},
			line("hiss", 0.4, 0.45, { { 0.08, 0, 0, 500 }, { 0.2, 1, 0, 900 }, { 0.9, 0, 0, 300 } }),
		}
		join(layers, chest(3, 0.35, 0, 0.5, { { 0, 0 }, { 0.5, -5 } }))
	end
	local stuff = MATTER[given.stuff or ""]
	if stuff then
		join(layers, stuff(b, ({ 0.4, 0.5, 0.8, 1.3 })[b + 1] * hit, take))
	end
	return { layers = layers, key = "step/" .. b, far = FAR[b + 1], vary = 0.06, big = b == 3 }
end

Make.drop = function(given, take)
	local b = clean(given.body, 1)
	local force = math.clamp(given.force or 0.6, 0, 1)
	local layers = ground(b, 0.7 + 0.5 * force)
	if b > 0 then
		table.insert(
			layers,
			line("hiss", 0.9 * LOW[b + 1] ^ 0.5, 0.6 * force, {
				{ 0.01, 1, 0, 1400 - 280 * b },
				{ 0.06 + LONG[b + 1] * ({ 0.7, 0.9, 1.1 })[take], 0, 0, 350 },
			})
		)
	end
	join(layers, chest(b, 0.5 * force, 0, LONG[b + 1], { { 0, 5 }, { 0.12, 0 }, { 0.6, -5 } }))
	local stuff = MATTER[given.stuff or ""]
	if stuff then
		join(layers, shift(stuff(b, (0.6 + 0.4 * force) * (1 + 0.4 * b), take), 0.015))
	end
	return {
		layers = layers,
		key = "drop/" .. b,
		far = FAR[b + 1],
		big = b >= 2,
		volume = 0.55 + 0.45 * force,
	}
end

-- ─── The ring ────────────────────────────────────────────────────────────────────────

-- The six wins. b = the winner's size, o = the loser's; second 0 is the clash.
local WINS: { [string]: (number, number, number) -> { any } } = {}

-- Flat as a pancake: the weight, a squeezebox that somebody sits on, and it pops up again.
local function flat(b: number, o: number, take: number): { any }
	local n = NOTE[o + 1] + 12
	return join(ground(b, 1.05), chest(b, 0.7, 0, LONG[b + 1] * 0.8, { { 0, 7 }, { 0.1, 0 }, { 0.6, -5 } }), {
		line("nose", n, 0.95, {
			{ 0.05, 0, 5, 1800 },
			{ 0.08, 1, 3, 1700 },
			{ 0.2 + 0.04 * take, 0.7, -3, 1000 },
			{ 0.34 + 0.05 * take, 0, -10, 500 },
		}),
		plop(n, 0.44 + 0.05 * take, 1.3, 12, 0.1),
	})
end
WINS["31"], WINS["32"], WINS["21"] = flat, flat, flat

-- Hooves, a snatch, and something small says eep.
WINS["10"] = function(_, _, take)
	return {
		thump(0, 1.1, 1.05),
		{ sample = "bar", pitch = 1.25, gain = 1, long = 0.03, release = 0.03, delay = 0.01 },
		{ sample = "bar", pitch = 1.12, gain = 0.8, long = 0.03, release = 0.03, delay = 0.09 },
		puff(0.02, 0.7, 1.4, 0.14, 1500),
		line("sine", 84, 0.7, {
			{ 0.14, 0, -7 },
			{ 0.16, 1, 3 },
			{ 0.25, 0.8, ({ 7, 9, 5 })[take] },
			{ 0.31, 0, 12 },
		}),
		snap(0.14, 0.8, 1.5),
	}
end

-- Tip tip tip tip, a feather, and then a whole house (or a mountain) loses its footing.
local function tickled(_, o: number, take: number): { any }
	local fall = if o == 3 then 0.62 else 0.42
	local steps = if take == 2
		then "0 0.03 0 1 | 0.06 0.03 4 0.9 | 0.12 0.03 0 1 | 0.18 0.03 7 1"
		elseif take == 3 then "0 0.03 7 1 | 0.07 0.03 4 0.9 | 0.14 0.03 7 0.9 | 0.2 0.03 9 1"
		else "0 0.03 0 1 | 0.05 0.03 2 0.9 | 0.1 0.03 4 0.9 | 0.15 0.03 7 1"
	return join({
		notes("sine", 96, 0.6, steps),
		snap(0, 0.6, 2.1, 2500),
		line("sine", 91, 0.4, { -- the feather
			{ 0.2, 0, 0 },
			{ 0.24, 1, 2 },
			{ fall - 0.06, 0.8, 5 },
			{ fall, 0, 7 },
		}, { shake = { 21, 0.9 } }),
		line("reed", NOTE[o + 1] + 7, 0.45, { -- it leans, and leans
			{ 0.12, 0, 0, 500 },
			{ fall - 0.1, 0.8, 3, 1100 },
			{ fall, 0.3, -9, 500 },
		}, { shake = { 17, 0.7 } }),
	}, shift(ground(o, 1.1), fall), chest(o, 0.6, fall, LONG[o + 1] * 0.8, { { 0, 5 }, { 0.5, -5 } }))
end
WINS["02"], WINS["03"] = tickled, tickled

-- The same size: two foreheads, one note, a spring between them.
local function tie(b: number, _, take: number): { any }
	local n = NOTE[b + 1]
	return join(ground(b, 0.75), {
		bar(n + 12, 0, 1),
		bar(n + 19, 0.012, 0.7),
		line("sine", n + 12, 0.6, {
			{ 0.05, 0.9, 0 },
			{ 0.14 + 0.03 * b, 0.7, ({ 5, -5, 7 })[take] },
			{ 0.36 + 0.09 * b, 0, 0 },
		}, { vibrato = { 1.5, 15 - 2.5 * b, 0 } }),
	}, chest(b, 0.5, 0, LONG[b + 1] * 0.6))
end

Make.clash = function(given, take)
	local b, o = clean(given.body, 1), clean(given.other, 1)
	local who = Big.clash(b, o)
	if who < 0 then
		b, o = o, b
		given = {
			stuff = given.soft,
			soft = given.stuff,
			line = given.loser,
			loser = given.line,
			at = given.at,
		}
	end
	local how = WINS[b .. o] or tie
	local layers = how(b, o, take)
	local fall = if b == 0 and o >= 2 then (if o == 3 then 0.62 else 0.42) else 0
	local hard, soft = MATTER[given.stuff or ""], MATTER[given.soft or ""]
	if soft and who ~= 0 then -- what the loser is made of is what gives way
		join(layers, shift(soft(o, 0.75 + 0.35 * o, take), fall + 0.03))
	end
	if hard and (who == 0 or not soft) then
		join(layers, hard(b, 0.6, take))
	end
	return {
		layers = layers,
		key = "clash/" .. b .. o,
		stuff = given.stuff, -- of who won, whoever told it
		far = 200,
		big = true,
		duck = { 0.45, 0.5 },
		vary = 0.03,
		says = if who == 0
			then {}
			else {
				{
					what = "surprised",
					body = o,
					stuff = given.soft,
					line = given.loser,
					volume = if o == 3 then 0.45 else 0.7,
					delay = 0.02,
				},
				{
					what = "giggle",
					body = if fall > 0 then o else b,
					stuff = if fall > 0 then given.soft else given.stuff,
					line = if fall > 0 then given.loser else given.line, -- tickled: the one who fell laughs
					volume = if (if fall > 0 then o else b) == 3 then 0.45 else 0.7,
					delay = fall + 0.35,
				},
			},
	}
end

Make["ring.pick"] = function(given)
	local b = clean(given.body, 1)
	return {
		key = "ring.pick/" .. b,
		vary = 0,
		layers = {
			bar(NOTE[b + 1] + (if b == 3 then 12 else 0), 0, 0.9, 0.05 + 0.03 * b),
			ring(NOTE[b + 1] + (if b == 3 then 12 else 0), 0, 0.3, 0.06 + 0.06 * b),
			thump(0, 0.25 + 0.15 * b, 1.8 * LOW[b + 1] ^ 0.7),
		},
	}
end

-- One, two, three stars: each a step higher, the last one turns round and round.
Make["ring.star"] = function(given, take)
	local count = math.clamp(math.round(given.count or 1), 1, 3)
	local n = ({ 79, 84, 88 })[count]
	local layers = {
		bar(n, 0, 0.8),
		bar(n + 12, 0.07, 0.6),
		ring(n + 12, 0.07, 0.3, 0.2 + 0.06 * count, { twin = { 7.02, 0.4 } }),
	}
	if count >= 2 then
		table.insert(layers, bar(n + 7, 0.14, 0.5))
	end
	if count == 3 then -- little birds
		table.insert(
			layers,
			notes(
				"sine",
				96,
				0.3,
				"0.26 0.07 4 1 3 | 0.35 0.07 0 1 3 | 0.44 0.07 4 0.9 3 | 0.53 0.07 0 0.8 3 | 0.62 0.1 7 0.7 3"
			)
		)
	end
	if take == 2 then
		table.insert(layers, puff(0.05, 0.15, 1.9, 0.2, 6500))
	end
	return { layers = layers, key = "ring.star/" .. count, vary = 0, big = true }
end

-- Two bow, and somebody has a very small gong.
Make["ring.bow"] = function(given, take)
	local b = clean(given.body, 1)
	return {
		key = "ring.bow",
		big = true,
		vary = 0,
		duck = { 0.3, 0.8 },
		layers = {
			ring(NOTE[b + 1], 0, 0.6, 0.9, { shake = { 5.2, 0.35 }, twin = { 14.2, 0.35 } }),
			ring(4.3 * LOW[b + 1] ^ 0.6, 0, 0.12, 0.5, { shake = { 9, 0.4 } }),
			puff(0, 0.35, 1.2, 0.5, 3500),
			bar(({ 79, 76, 84 })[take], 0.25, 0.8),
			bar(({ 84, 84, 91 })[take], 0.375, 0.9),
		},
	}
end

-- Out for now: she sits down, turns once more, and it is comfortable there.
Make["ring.sit"] = function(given, take)
	local b = clean(given.body, 0)
	return {
		key = "ring.sit",
		big = true,
		far = 120,
		layers = join({
			notes(
				"sine",
				84,
				0.45,
				({
					"0 0.12 0 1 4 | 0.14 0.12 -3 0.9 4 | 0.28 0.12 -5 0.8 4 | 0.42 0.2 -8 0.7 4",
					"0 0.12 4 1 4 | 0.14 0.12 0 0.9 4 | 0.28 0.12 -3 0.8 4 | 0.42 0.2 -5 0.7 4",
					"0 0.12 0 1 4 | 0.14 0.12 2 0.9 4 | 0.28 0.12 -3 0.8 4 | 0.42 0.2 -12 0.7 4",
				})[take]
			),
			line("nose", NOTE[b + 1] + 12, 0.25, {
				{ 0.6, 0, 4, 1500 },
				{ 0.64, 1, 0, 1100 },
				{ 0.8 + 0.05 * take, 0, -7, 500 },
			}),
		}, shift(ground(b, 0.6), 0.6)),
		says = {
			{ what = "dizzy", body = b, stuff = given.stuff, line = given.line, volume = 0.7, delay = 0.1 },
		},
	}
end

Make["ring.win"] = function(_, take)
	return {
		key = "ring.win",
		big = true,
		vary = 0,
		duck = { 0.25, 1.4 },
		layers = {
			notes("horn", 72, 0.8, "0 0.1 0 1 | 0.125 0.1 0 0.8 | 0.25 0.1 4 0.9 | 0.375 0.55 7 1", {
				filter = { "Lowpass12dB", 2600 },
				twin = { 12, 0.35 },
			}),
			bar(({ 91, 96, 88 })[take], 0.375, 0.9),
			ring(96, 0.4, 0.3, 0.5, { twin = { 7.02, 0.4 } }),
			bar(84, 0.375, 0.9),
			puff(0.375, 0.6, 1.6, 0.7, 5500),
			thump(0.375, 0.8, 1),
		},
	}
end

-- Nothing is lost: it trips over the last note, and gets up.
Make["ring.lose"] = function(_, take)
	return {
		key = "ring.lose",
		big = true,
		vary = 0,
		duck = { 0.3, 1.4 },
		layers = {
			notes("nose", 67, 0.45, "0 0.18 4 1 | 0.22 0.18 2 0.9 | 0.44 0.2 0 0.9 | 0.68 0.5 -5 1 2", {
				filter = { "Lowpass12dB", 1500 },
				vibrato = { 0.4, 6, 0.8 },
			}),
			thump(0.68, 0.8, 0.8),
			bar(({ 72, 76, 79 })[take], 1.1, 0.7),
			bar(({ 76, 79, 84 })[take], 1.22, 0.8),
		},
	}
end

Make["ring.swap"] = function(given, take)
	local b = clean(given.body, 1)
	return {
		key = "ring.swap",
		big = true,
		layers = join({
			puff(0, 0.8, 0.9 + 0.1 * take, 0.22, 900),
			line("sine", 72, 0.5, {
				{ 0, 0, 0 },
				{ 0.05, 1, ({ 5, 7, 4 })[take] },
				{ 0.17, 0.7, ({ 12, 16, 7 })[take] },
				{ 0.22, 0, 14 },
			}),
		}, shift(ground(b, 0.8), 0.22)),
		says = {
			{ what = "proud", body = b, stuff = given.stuff, line = given.line, volume = 0.6, delay = 0.25 },
		},
	}
end

-- Its lights go home into it: the chord runs down into its body, and it is whole again.
Make["hold.back"] = function(given, take)
	local b = clean(given.body, 1)
	local last = NOTE[b + 1] + (if b == 3 then 12 else 0)
	return {
		key = "hold.back",
		big = true,
		vary = 0,
		duck = { 0.4, 1 },
		layers = join(
			{
				bar(96, 0, 0.5),
				bar(({ 91, 93, 91 })[take], 0.08, 0.6),
				bar(({ 88, 88, 86 })[take], 0.16, 0.7),
				bar(84, 0.24, 0.8),
			},
			held(5, 0.34, 1.2),
			{
				ring(last, 0.34, 0.5, 0.5 + 0.1 * b, { bend = { { 0, -4 }, { 0.1, 0 } } }),
				{
					sample = "horn",
					midi = 60,
					sung = true,
					gain = 0.16,
					attack = 0.1,
					long = 0.8,
					release = 0.5,
					delay = 0.34,
					filter = { "Lowpass12dB", 1200 },
					twin = { 7.02, 0.6 },
				},
			}
		),
		says = {
			{ what = "happy", body = b, stuff = given.stuff, line = given.line, volume = 0.8, delay = 0.5 },
		},
	}
end

-- They stay with you: a pocket full, and a wink.
Make["hold.keep"] = function(_, take)
	return {
		key = "hold.keep",
		big = true,
		vary = 0,
		layers = {
			bar(79, 0, 0.7),
			bar(84, 0.06, 0.7),
			bar(88, 0.12, 0.8),
			bar(({ 93, 91, 96 })[take], 0.18, 0.8),
			thump(0.2, 0.7, 1.4),
			puff(0.2, 0.25, 1.7, 0.25, 5000),
		},
	}
end

-- ─── What Sound.luau asks ────────────────────────────────────────────────────────────

local Sizes = {
	Matter = MATTER,
	NOTE = NOTE,
	FAR = FAR,
	Make = Make,
	ground = ground,
	chest = chest,
	shift = shift,
	join = join,
}

-- The rows of Sounds.luau: `make` builds the layers of a sound from the options it is played with.
function Sizes.rows(from: any): { [string]: any }
	local rows = {}
	for name, make in from do
		rows[name] = {
			make = function(given: any, take: number): any
				local made = make(given or {}, take)
				local place = made.key
					.. (
						if MATTER[made.stuff or given.stuff or ""]
							then "/" .. (made.stuff or given.stuff)
							else ""
					)
				made.loud = (Shelf[place] or Shelf[made.key] or 1) * (made.volume or 1)
				made.place = place
				return made
			end,
		}
	end
	return rows
end
Sizes.Rows = Sizes.rows(Make)

return Sizes
