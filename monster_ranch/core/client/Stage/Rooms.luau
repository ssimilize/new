--[[
	Rooms: the air of every place. Under the music lies a bed (wind, water, a projector), now and then somebody is heard
	far away (a bird, a cow bell, a crackle), and the room itself answers: a canyon, a cupboard, a cathedral of ice. Nobody
	has to call it: the place follows from the song and what the band does, the hour from Light, the wind from how fast the
	camera moves.

		rooms:Step(dt, hour, position)    once a frame: hour of the look on the screen, position of the camera
		rooms:Quality(1..3)               1: only the bed and the wind
		rooms:Body(0..3 or nil)           whose ears: to a kitten everything is near, slow and deep; a horse, a house; up on a hill
		                                  there is wind, and far below a bell. nil: nobody's
		rooms.Place                       "ranch.morning" "ranch.day" "ranch.evening" "ranch.night", a world, or "top"
		Rooms.List                        what each place has: { room, bed = { row, ... }, calls = { { from, to, fn }, ... } }

	Toon, plush and jelly have an air for each of the four bodies (SIZES): beetles and grass for a kitten, somebody who hums
	over the washing for a house, bells and long seams far below a hill.

	The calls sing in the key of the song, so a bird is never a wrong note.
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Music = require(script.Parent.Music)

local VOICES = { 4, 10, 12 } -- by quality
local CHANGE = 1.5 -- seconds from one air to the next
-- By body: how loud the bed and its pitch, how loud who calls, how many semitones deeper, how much slower.
local EARS = {
	{ bed = 1.5, pitch = 0.7, call = 1.7, deep = -12, slow = 1.7 },
	{ bed = 1, pitch = 1, call = 1, deep = 0, slow = 1 },
	{ bed = 0.85, pitch = 1, call = 0.7, deep = 0, slow = 1 },
	{ bed = 0.5, pitch = 1.1, call = 0.3, deep = 0, slow = 1 },
}
local JUMP = 40 -- studs in one frame: the camera was cut, not moved
local BED, CALL = 1.7, 2.4 -- how loud in all
local FAST = 130 -- studs a second at which the wind is full

local Rooms = {}
Rooms.__index = Rooms

-- ─── What it is made of ──────────────────────────────────────────────────────────────

local function wind(gain: number, pitch: number, kind: string, hz: number, shake: any?): any
	return {
		sample = "wind",
		loop = true,
		gain = gain,
		pitch = pitch,
		attack = CHANGE,
		filter = { kind, hz, 0.7 },
		shake = shake,
	}
end

type Note = { row: any, midi: number?, delay: number?, gain: number? }

-- Somebody sings a few short notes: { { seconds, semitones up, how long, slide }, ... }
local function song(
	sample: string,
	midi: number,
	gain: number,
	notes: { { number } },
	more: any?
): (any, number) -> { Note }
	return function(rng, key)
		local out = {}
		local up = midi + 2 * rng:Int(-1, 2)
		for index, note in notes do
			local row = {
				sample = sample,
				gain = gain * (0.8 + 0.2 * rng:Float(0, 1)),
				attack = 0.008,
				long = note[3],
				release = 0.04,
				bend = { { 0, note[4] or 0 }, { note[3], 0 } },
			}
			for word, value in more or {} do
				row[word] = value
			end
			out[index] = { row = row, midi = Music.tone(up + note[2], key), delay = note[1] }
		end
		return out
	end
end

local function once(row: any): (any, number) -> { Note }
	return function(rng)
		return { { row = row, gain = rng:Float(0.6, 1) } }
	end
end

-- Many small ones, scattered over some seconds.
local function many(row: any, count: number, seconds: number, midi: number?): (any, number) -> { Note }
	return function(rng, key)
		local out = {}
		for index = 1, count do
			out[index] = {
				row = row,
				delay = rng:Float(0, seconds),
				gain = rng:Float(0.3, 1),
				midi = if midi then Music.tone(midi + rng:Int(-5, 9), key) else nil,
			}
		end
		return out
	end
end

local tit = song(
	"sine",
	103,
	0.05,
	{ { 0, 0, 0.07, 3 }, { 0.14, -3, 0.09, 2 }, { 0.3, 0, 0.07, 3 }, { 0.44, -3, 0.12, 2 } }
)
local finch = song(
	"sine",
	98,
	0.045,
	{ { 0, 7, 0.05, -4 }, { 0.09, 5, 0.05, -4 }, { 0.18, 4, 0.05, -4 }, { 0.27, 0, 0.22, 5 } }
)
local blackbird = song(
	"sine",
	86,
	0.055,
	{ { 0, 0, 0.16, -2 }, { 0.2, 4, 0.2, 1 }, { 0.46, 2, 0.1, 3 }, { 0.6, 9, 0.25, -5 } }
)
local cuckoo = song(
	"pipe",
	76,
	0.02,
	{ { 0, 4, 0.22 }, { 0.42, 0, 0.32 } },
	{ filter = { "Lowpass12dB", 1400 } }
)
local owl = song(
	"pipe",
	62,
	0.035,
	{ { 0, 0, 0.3, -1 }, { 0.75, 0, 0.14 }, { 0.98, 0, 0.6, 1 } },
	{ filter = { "Lowpass12dB", 900 }, attack = 0.05 }
)
local rooster = song(
	"nose",
	74,
	0.2,
	{ { 0, 0, 0.12 }, { 0.17, 4, 0.12 }, { 0.33, 9, 0.2 }, { 0.58, 5, 0.6, 5 } },
	{ filter = { "Bandpass", 1500, 0.7 } }
)
local cricket = once({
	sample = "sine",
	pitch = 11.2,
	gain = 0.028,
	shake = { 21, 1 },
	swell = { { 0, 0 }, { 0.1, 1 }, { 0.9, 1 }, { 1, 0 } },
	long = 1,
})
local cricket2 = once({
	sample = "sine",
	pitch = 9.8,
	gain = 0.024,
	shake = { 16, 1 },
	swell = { { 0, 0 }, { 0.1, 1 }, { 0.6, 1 }, { 0.7, 0 } },
	long = 0.7,
})
local frog = song(
	"reed",
	45,
	0.09,
	{ { 0, 0, 0.12, -3 }, { 0.3, 0, 0.12, -3 }, { 0.62, 2, 0.16, -4 } },
	{ shake = { 34, 0.8 }, filter = { "Bandpass", 800, 1 } }
)
local bee = once({
	sample = "reed",
	pitch = 0.42,
	gain = 0.07,
	attack = 0.8,
	long = 1.8,
	release = 0.8,
	bend = { { 0, 1 }, { 1, 0 }, { 1.6, 1.5 }, { 2.6, -2 } },
	filter = { "Bandpass", 900, 0.8 },
})
local drip =
	once({ sample = "sine", pitch = 2.4, gain = 0.09, slide = { -10, 0.06 }, decay = 0.05, long = 0.13 })
local bubbles =
	many({ sample = "sine", gain = 0.07, slide = { -8, 0.09 }, decay = 0.07, long = 0.14 }, 7, 1.6, 79)
local plinks = many({ sample = "sine", gain = 0.035, decay = 0.3, long = 0.8, release = 0.1 }, 4, 2.5, 93)
local chimes = many({ sample = "sine", gain = 0.04, decay = 0.6, long = 1.5, release = 0.2 }, 6, 2, 89)
local bells =
	many({ sample = "bar", gain = 0.09, twin = { 5.1, 0.4 }, long = 0.12, release = 0.08 }, 5, 1.8, 74) -- round a sheep's neck
local crackle =
	many({ sample = "crack", pitch = 3, gain = 0.07, long = 0.006, filter = { "Highpass12dB", 2500 } }, 6, 1)
local pebbles = many({ sample = "bar", pitch = 2.2, gain = 0.09, long = 0.012, release = 0.02 }, 5, 0.7)
local woodpecker = song("bar", 81, 0.1, {
	{ 0, 0, 0.02 },
	{ 0.06, 0, 0.02 },
	{ 0.12, 0, 0.02 },
	{ 0.18, 0, 0.02 },
	{ 0.24, 0, 0.02 },
	{ 0.3, 0, 0.02 },
})
local distant = once({
	sample = "rumble",
	pitch = 0.55,
	gain = 0.09,
	long = 1.6,
	release = 1.4,
	attack = 0.05,
	filter = { "Lowpass12dB", 420 },
})
local firework = function(): { Note }
	return {
		{
			row = {
				sample = "sine",
				pitch = 2,
				gain = 0.03,
				bend = { { 0, -6 }, { 0.7, 7 } },
				swell = { { 0, 0 }, { 0.5, 1 }, { 0.7, 0 } },
				long = 0.7,
			},
		},
		{
			row = {
				sample = "boom",
				pitch = 0.9,
				gain = 0.05,
				long = 0.2,
				release = 0.3,
				filter = { "Lowpass12dB", 900 },
			},
			delay = 0.95,
		},
		{
			row = {
				sample = "hiss",
				pitch = 1.6,
				gain = 0.05,
				attack = 0.05,
				long = 0.5,
				release = 0.6,
				shake = { 23, 0.8 },
				filter = { "Highpass12dB", 4000 },
			},
			delay = 1,
		},
	}
end
local shout = song(
	"vowel",
	74,
	0.03,
	{ { 0, 0, 0.35, -4 }, { 0.4, 5, 0.6, -5 } },
	{ filter = { "Lowpass12dB", 1300 }, attack = 0.05, vibrato = { 0.5, 6, 0.1 } }
)
local tram = song("sine", 91, 0.05, { { 0, 0, 0.5 }, { 0.3, 0, 0.7 } }, { decay = 0.3 })
local baa = song(
	"nose",
	60,
	0.2,
	{ { 0, 0, 0.7, 1 } },
	{ shake = { 8, 0.7 }, filter = { "Bandpass", 900, 0.7 }, attack = 0.05 }
)
local bleep =
	song("sine", 91, 0.03, { { 0, 0, 0.06 }, { 0.12, 7, 0.06 }, { 0.24, 0, 0.06 }, { 0.48, 12, 0.1 } })
local whale = song(
	"horn",
	45,
	0.05,
	{ { 0, 0, 1.6, -5 }, { 1.7, 5, 1.8, -3 } },
	{ attack = 0.4, release = 0.6, filter = { "Lowpass12dB", 700 } }
)
local gong = once({
	sample = "sine",
	pitch = 0.51,
	gain = 0.07,
	decay = 1.2,
	long = 3,
	release = 0.4,
	shake = { 2.3, 0.3 },
	twin = { 14.2, 0.4 },
})
local gull = song(
	"nose",
	79,
	0.1,
	{ { 0, 4, 0.3, 4 }, { 0.38, 4, 0.16, 5 }, { 0.58, 4, 0.16, 5 }, { 0.78, 2, 0.22, 5 } },
	{ filter = { "Bandpass", 2300, 1 }, attack = 0.03 }
)
local siren = song(
	"horn",
	69,
	0.018,
	{ { 0, 5, 0.5 }, { 0.5, 0, 0.5 }, { 1, 5, 0.5 }, { 1.5, 0, 0.6 } },
	{ filter = { "Lowpass12dB", 800 }, attack = 0.04 }
)
local horn = song(
	"reed",
	60,
	0.03,
	{ { 0, 0, 0.1 }, { 0.17, 0, 0.3 } },
	{ filter = { "Lowpass12dB", 900 }, twin = { 4, 0.8 } }
)
local anvil =
	many({ sample = "sine", pitch = 5.1, gain = 0.03, decay = 0.25, long = 0.7, twin = { 5.7, 0.5 } }, 3, 1.4)
local clock = song(
	"bar",
	84,
	0.05,
	{ { 0, 5, 0.02 }, { 0.5, 0, 0.02 }, { 1, 5, 0.02 }, { 1.5, 0, 0.02 } },
	{ filter = { "Bandpass", 2400, 1 } }
)
local squeak = song(
	"nose",
	81,
	0.035,
	{ { 0, -5, 0.1, 7 }, { 0.16, 2, 0.12, -5 } },
	{ filter = { "Bandpass", 2100, 1 }, attack = 0.03 }
)
local star = once({ sample = "sine", pitch = 5.45, gain = 0.02, decay = 0.7, long = 2, release = 0.3 })

local function room(decay: number, wet: number, dull: number): any
	return { decay = decay, wet = wet, dull = dull }
end

local List: { [string]: any } = {
	["ranch.morning"] = {
		room = room(0.5, -23, 5000),
		bed = { wind(0.22, 1.4, "Highpass12dB", 1800) },
		calls = { { 2, 6, tit }, { 4, 9, blackbird }, { 3, 8, finch }, { 35, 90, rooster } },
	},
	["ranch.day"] = {
		room = room(0.4, -25, 5000),
		bed = { wind(0.3, 1, "Bandpass", 700) },
		calls = { { 7, 18, finch }, { 9, 20, bee }, { 20, 45, cuckoo } },
	},
	["ranch.evening"] = {
		room = room(0.7, -22, 4000),
		bed = { wind(0.22, 0.8, "Bandpass", 500) },
		calls = { { 6, 14, blackbird }, { 2, 5, cricket }, { 12, 26, frog } },
	},
	["ranch.night"] = {
		room = room(1, -21, 3500),
		bed = { wind(0.16, 0.7, "Lowpass12dB", 500) },
		calls = { { 1.2, 3, cricket }, { 1.8, 4, cricket2 }, { 14, 34, owl }, { 9, 20, frog } },
	},

	toon = {
		room = room(0.5, -22, 5000),
		bed = { wind(0.3, 1.1, "Bandpass", 800) },
		calls = { { 3, 8, finch }, { 5, 12, tit }, { 8, 18, bee } },
	},
	jelly = { -- under water: dull, near, round
		room = room(1.8, -13, 1800),
		bed = { wind(0.5, 0.45, "Lowpass12dB", 420, { 0.3, 0.5 }) },
		calls = { { 1.5, 4, bubbles }, { 2, 5, drip }, { 14, 30, whale } },
	},
	clay = { -- a canyon answers
		room = room(2.2, -15, 3500),
		bed = { wind(0.5, 0.9, "Bandpass", 560, { 0.13, 0.7 }) },
		calls = { { 4, 10, pebbles }, { 8, 18, woodpecker }, { 5, 12, cricket2 } },
	},
	plush = { -- in a drawer full of wool
		room = room(0.3, -30, 2500),
		bed = { wind(0.3, 0.6, "Lowpass12dB", 380) },
		calls = { { 4, 9, plinks }, { 9, 20, bells } },
	},
	foil = { -- the fair is always one street away
		room = room(1.1, -17, 7000),
		bed = { wind(0.3, 1.8, "Bandpass", 1100, { 2.1, 0.5 }) },
		calls = { { 5, 12, firework }, { 6, 14, shout }, { 9, 20, bells } },
	},
	painted = {
		room = room(1.6, -15, 3500),
		bed = { wind(0.28, 2, "Highpass12dB", 2400, { 0.22, 0.6 }) },
		calls = { { 7, 16, owl }, { 6, 13, chimes }, { 4, 9, blackbird }, { 9, 18, frog } },
	},
	film = { -- the projector runs, the copy is old
		room = room(0.8, -18, 2800),
		bed = {
			{
				sample = "wind",
				loop = true,
				gain = 0.5,
				pitch = 2.2,
				attack = CHANGE,
				filter = { "Bandpass", 2600, 0.8 },
				shake = { 12, 0.9 },
			},
		},
		calls = { { 0.5, 1.1, crackle }, { 12, 26, tram } },
	},
	fluff = {
		room = room(2.6, -16, 6000),
		bed = { wind(0.45, 1.3, "Bandpass", 950, { 0.17, 0.6 }) },
		calls = { { 5, 12, bells }, { 9, 20, baa }, { 22, 45, distant } },
	},
	moon = { -- there is no air here: a hum in the helmet, and somebody far away sends
		room = room(4, -14, 7000),
		bed = {
			{ sample = "sine", loop = true, midi = 36, gain = 0.09, attack = CHANGE, shake = { 0.11, 0.6 } },
		},
		calls = { { 7, 16, bleep }, { 3, 7, star } },
	},

	-- The dreams (content/Dreams): each has the air of its own story.
	shrine = { -- a summer evening, and the bell of the hill
		room = room(1.4, -16, 4500),
		bed = { wind(0.26, 1.7, "Bandpass", 1500, { 0.2, 0.6 }) },
		calls = { { 2, 5, cricket }, { 5, 12, chimes }, { 9, 20, gong }, { 12, 26, firework } },
	},
	kaiju = { -- the harbour, and something that breathes behind it
		room = room(1.8, -16, 4000),
		bed = { wind(0.45, 0.8, "Bandpass", 620, { 0.16, 0.7 }) },
		calls = { { 6, 13, gull }, { 9, 20, siren }, { 11, 24, distant }, { 16, 34, whale } },
	},
	neon = { -- the hall is full
		room = room(2, -14, 6000),
		bed = { wind(0.4, 1.5, "Bandpass", 1300, { 1.7, 0.4 }) },
		calls = { { 3, 8, shout }, { 5, 11, bleep }, { 14, 30, firework } },
	},
	comic = { -- a city from its roofs
		room = room(0.9, -18, 5000),
		bed = { wind(0.36, 1, "Bandpass", 500, { 0.4, 0.3 }) },
		calls = { { 4, 10, horn }, { 9, 20, siren }, { 5, 12, tram }, { 6, 14, gull } },
	},
	temple = { -- marble, and all winds of the world
		room = room(2.8, -14, 6500),
		bed = { wind(0.5, 1.6, "Bandpass", 1250, { 0.14, 0.7 }) },
		calls = { { 4, 9, chimes }, { 8, 18, finch }, { 14, 32, distant } },
	},
	halls = { -- lamps hum, tiles drip, and somebody is round the corner
		room = room(3, -13, 2600),
		bed = {
			{
				sample = "reed",
				loop = true,
				pitch = 0.36,
				gain = 0.03,
				attack = CHANGE,
				filter = { "Bandpass", 420, 1.5 },
				shake = { 0.7, 0.3 },
			},
		},
		calls = { { 2, 5, drip }, { 7, 16, pebbles }, { 12, 26, owl } },
	},
	castle = { -- a high wall in the wind; below it a forge and a feast
		room = room(1.9, -15, 4000),
		bed = { wind(0.42, 0.95, "Bandpass", 640, { 0.15, 0.6 }) },
		calls = { { 6, 14, anvil }, { 5, 12, crackle }, { 10, 22, shout }, { 20, 45, distant } },
	},
	toys = { -- a bedroom at night, seen from the carpet
		room = room(0.6, -19, 3600),
		bed = { wind(0.14, 0.7, "Bandpass", 380, { 0.2, 0.5 }) },
		calls = { { 2, 5, clock }, { 6, 14, squeak }, { 9, 20, chimes } },
	},
	sugar = { -- a river of chocolate, thick and slow
		room = room(1.2, -18, 3800),
		bed = { wind(0.12, 0.6, "Lowpass12dB", 420, { 0.25, 0.4 }) },
		calls = { { 4, 9, plinks }, { 8, 17, frog }, { 9, 20, chimes } },
	},
	top = { -- the quiet: a thin high wind and all the time in the world
		room = room(4.5, -11, 6000),
		bed = { wind(0.14, 1.7, "Bandpass", 1900, { 0.1, 0.8 }) },
		calls = { { 1.5, 3.5, star } },
	},
}
Rooms.List = List

-- What one hears besides, up there and at night.
local HIGH =
	{ wind(0.42, 1.35, "Bandpass", 1300, { 0.09, 0.8 }), wind(0.3, 0.7, "Bandpass", 520, { 0.13, 0.5 }) }
local FAR = song(
	"sine",
	72,
	0.05,
	{ { 0, 0, 1.6 }, { 1.1, -3, 1.6 }, { 2.2, 4, 2 } },
	{ attack = 0.09, decay = 0.9, release = 0.5, twin = { 12.05, 0.3 } }
)
local HIGHCALLS = { { 7, 18, FAR } }
local NIGHT = {
	toon = { { 2, 5, cricket }, { 4, 9, frog }, { 9, 20, owl } },
	jelly = { { 2, 6, bubbles }, { 4, 10, plinks }, { 14, 30, whale } },
	clay = { { 2, 4, cricket2 }, { 6, 13, owl }, { 9, 20, distant } },
	plush = { { 3, 8, clock }, { 8, 18, owl }, { 6, 15, squeak } },
	foil = { { 2, 6, plinks }, { 5, 12, crackle }, { 12, 26, siren } },
	painted = { { 2, 5, cricket }, { 5, 11, frog }, { 5, 12, drip } },
	film = { { 2, 4, clock }, { 4, 9, crackle }, { 10, 22, owl } },
	fluff = { { 5, 12, chimes }, { 8, 18, baa }, { 3, 7, star } },
	moon = { { 1.5, 4, star }, { 9, 18, bleep }, { 12, 25, whale } },
}

local RUSH =
	{ sample = "wind", loop = true, gain = 1, pitch = 1, attack = 0.2, filter = { "Bandpass", 900, 0.6 } }

-- The place, from the song of the world, what the band is doing and the hour.
function Rooms.place(id: string?, mode: string, energy: number, hour: number): string?
	if not id then
		return nil
	elseif mode == "top" then
		return "top"
	elseif mode == "home" then
		return if hour < 6.5 or hour >= 19
			then "ranch.night"
			elseif hour < 11 then "ranch.morning"
			elseif hour < 14.8 then "ranch.day"
			else "ranch.evening"
	end
	return if energy > 0 and List[id] then id else nil
end

function Rooms.new(audio: any, band: any)
	return setmetatable({
		_audio = audio,
		_band = band,
		_pool = audio.Pool("effects", VOICES[2]),
		_rng = Rng.new(),
		_few = false,
		_beds = {},
		_calls = {}, -- when each of the calls comes next
		_speed = 0,
		_look = 0, -- when the beds are looked after
		_ears = nil :: any,
		_row = nil :: any, -- what is heard: the place, by body and hour
		Place = nil,
	}, Rooms)
end

function Rooms:Quality(quality: number)
	self._few = quality == 1
	self._pool:Max(VOICES[quality])
end

function Rooms:Body(body: number?)
	local ears = if body then EARS[math.clamp(body, 0, 3) + 1] else nil
	if ears ~= self._ears then
		self._ears = ears
		if self.Place then
			self:_enter(self.Place, self._night)
		end
	end
end

-- ─── The three lands of the first release, each in four sizes ─────────────────────────

-- What is beside a kitten is far below a house: every body has its own neighbours. `bed` lies over the bed of the land.
local rustle = many({
	sample = "hiss",
	gain = 0.09,
	pitch = 0.7,
	attack = 0.05,
	long = 0.18,
	release = 0.2,
	filter = { "Bandpass", 1500, 0.8 },
}, 3, 1.4)
local beetle = song(
	"reed",
	57,
	0.05,
	{ { 0, 0, 0.07 }, { 0.12, 2, 0.07 }, { 0.24, 0, 0.07 }, { 0.36, 4, 0.12 } },
	{ shake = { 27, 0.9 }, filter = { "Bandpass", 1300, 0.9 } }
)
local dewdrop =
	many({ sample = "sine", gain = 0.09, slide = { 9, 0.08 }, decay = 0.09, long = 0.2 }, 2, 1.1, 74)
local hum = song( -- somebody sings while hanging out the washing
	"vowel",
	67,
	0.028,
	{ { 0, 0, 0.3 }, { 0.36, 4, 0.3, -1 }, { 0.72, 7, 0.5, -2 }, { 1.3, 4, 0.7 } },
	{ filter = { "Lowpass12dB", 900 }, attack = 0.06, vibrato = { 0.35, 5, 0.1 } }
)
local cowbell =
	many({ sample = "bar", gain = 0.07, twin = { 5.1, 0.4 }, long = 0.16, release = 0.1 }, 3, 1.6, 67)
local fibre = many( -- wool that is stroked the wrong way
	{
		sample = "hiss",
		gain = 0.07,
		pitch = 0.45,
		attack = 0.12,
		long = 0.35,
		release = 0.35,
		filter = { "Lowpass12dB", 800 },
	},
	2,
	1.8
)
local button = song(
	"bar",
	72,
	0.09,
	{ { 0, 0, 0.03 }, { 0.16, 0, 0.03 }, { 0.27, 0, 0.03 }, { 0.34, 0, 0.03 } },
	{ filter = { "Lowpass12dB", 1500 } }
)
local musicbox = song(
	"sine",
	84,
	0.045,
	{ { 0, 0, 0.4 }, { 0.26, 4, 0.4 }, { 0.52, 7, 0.4 }, { 0.78, 4, 0.4 }, { 1.04, 9, 0.9 } },
	{ decay = 0.35, twin = { 12.03, 0.25 } }
)
local stretch = song( -- a seam as long as a street
	"reed",
	43,
	0.06,
	{ { 0, 0, 0.9, -4 } },
	{ shake = { 19, 0.7 }, filter = { "Bandpass", 700, 0.8 }, attack = 0.2, release = 0.3 }
)
local bigbubble = song("sine", 60, 0.12, { { 0, 0, 0.24, -10 }, { 0.5, 4, 0.2, -10 } }, { attack = 0.03 })
local wobble = song(
	"horn",
	57,
	0.045,
	{ { 0, 0, 0.7, 3 } },
	{ vibrato = { 1.6, 6, 0 }, filter = { "Lowpass12dB", 900 }, attack = 0.05 }
)
local glug = many({ sample = "sine", gain = 0.1, slide = { -6, 0.12 }, decay = 0.1, long = 0.2 }, 4, 0.9, 62)
local SIZES: { [string]: { any } } = {
	toon = { -- a meadow
		{
			bed = { wind(0.16, 2.2, "Bandpass", 1700, { 0.6, 0.8 }) }, -- blades of grass, as tall as trees
			calls = { { 2, 5, rustle }, { 4, 9, bee }, { 5, 11, beetle }, { 7, 16, dewdrop } },
		},
		{ calls = { { 3, 8, finch }, { 5, 12, tit }, { 8, 18, bee }, { 14, 30, cuckoo } } },
		{
			bed = { wind(0.14, 0.8, "Bandpass", 480, { 0.2, 0.6 }) },
			calls = { { 7, 15, hum }, { 9, 20, finch }, { 8, 18, cowbell } },
		},
		{ calls = { { 9, 20, cowbell }, { 7, 18, FAR } } },
	},
	plush = { -- a drawer full of wool
		{
			bed = { wind(0.14, 0.4, "Lowpass12dB", 700, { 0.35, 0.6 }) },
			calls = { { 2, 5, fibre }, { 5, 11, button }, { 8, 18, squeak } },
		},
		{ calls = { { 4, 9, plinks }, { 9, 20, bells }, { 7, 16, button } } },
		{ calls = { { 9, 20, musicbox }, { 6, 14, baa }, { 10, 22, clock } } },
		{ calls = { { 7, 16, stretch }, { 12, 26, musicbox } } },
	},
	jelly = { -- a lagoon
		{
			bed = { wind(0.2, 0.6, "Bandpass", 650, { 0.5, 0.7 }) },
			calls = { { 2, 5, bigbubble }, { 3, 7, dewdrop }, { 9, 20, wobble } },
		},
		{ calls = { { 1.5, 4, bubbles }, { 2, 5, drip }, { 14, 30, whale } } },
		{ calls = { { 3, 8, glug }, { 6, 14, wobble }, { 12, 26, whale } } },
		{ calls = { { 6, 13, whale }, { 9, 20, wobble } } },
	},
}

-- The bed and the calls of a place for these ears at this hour.
function Rooms.heard(place: string, ears: any, night: boolean): any
	local row = List[place]
	local bed, calls = table.clone(row.bed), row.calls
	if night and NIGHT[place] then
		calls = NIGHT[place]
	end
	local body = ears and table.find(EARS, ears)
	local sized = body and SIZES[place] and SIZES[place][body]
	if sized then
		for _, more in sized.bed or {} do
			table.insert(bed, more)
		end
		if not night then
			calls = sized.calls
		elseif body ~= 2 and NIGHT[place] then -- the night of the land, and the first neighbour of this body
			calls = table.clone(calls)
			table.insert(calls, sized.calls[1])
		end
	end
	if body == 4 then
		for _, more in HIGH do
			table.insert(bed, more)
		end
		if not sized then
			calls = HIGHCALLS
		end
	end
	return { room = row.room, bed = bed, calls = calls, own = #row.bed, high = body == 4 }
end

function Rooms:_enter(place: string, night: boolean)
	self.Place, self._night = place, night
	local pool = self._pool
	for _, voice in self._beds do
		pool:Cut(voice, CHANGE)
	end
	table.clear(self._beds)
	local row = Rooms.heard(place, self._ears, night)
	self._row = row
	table.clear(self._calls)
	self._audio.Room(row.room)
	local now = self._audio.Now()
	self._look = now
	for index, call in row.calls do
		self._calls[index] = now + self._rng:Float(call[1], call[2]) * 0.5
	end
end

function Rooms:Step(dt: number, hour: number, position: Vector3?)
	local audio, band, pool = self._audio, self._band, self._pool
	local id, mode, energy = band:Where()
	local place = Rooms.place(id, mode, energy, hour)
	local night = mode == "ground" and (hour < 6 or hour >= 19.5)
	if place and (place ~= self.Place or night ~= self._night) then
		self:_enter(place, night)
	end

	-- The wind of the flight: from the way the camera went since the last frame.
	if position and dt > 0 then
		local went = if self._was then (position - self._was).Magnitude else 0
		self._was = position
		local speed = if went > JUMP or mode == "home" then 0 else went / dt
		self._speed += (speed - self._speed) * math.min(1, dt * (if speed > self._speed then 6 else 3))
	end
	local share = math.min(self._speed / FAST, 1)
	local rush = self._rush
	if share > 0.06 and not rush then
		rush = pool:Start(RUSH, { gain = 0.01, pitch = 0.7 })
		self._rush = rush
	end
	if rush then
		rush.gain = 5 * share * share
		local pitch = 0.6 + 0.9 * share
		if math.abs(pitch - rush.speed) > 0.01 then
			rush.speed = pitch
			rush.player.PlaybackSpeed = pitch
		end
		if share < 0.03 then
			pool:Cut(rush, 0.4)
			self._rush = nil
		end
	end

	local now, row = audio.Now(), self._row
	local ears = self._ears or EARS[2]
	if row and now >= self._look then -- a bed whose file was not loaded yet is made a little later
		self._look = now + 1
		for index, bed in row.bed do
			if not self._beds[index] then
				local own = index <= row.own
				self._beds[index] = pool:Start(bed, {
					midi = bed.midi and bed.midi + band:Key(),
					gain = BED * (if own then ears.bed else 1),
					pitch = if own then ears.pitch else 1,
				})
			end
		end
	end
	if row and not self._few then
		for index, call in row.calls do
			if now >= self._calls[index] then
				self._calls[index] = now + self._rng:Float(call[1], call[2])
				for _, note in call[3](self._rng, band:Key()) do
					pool:Start(note.row, {
						at = now + (note.delay or 0) * ears.slow,
						midi = note.midi and note.midi + ears.deep,
						pitch = if note.midi then nil else 2 ^ (ears.deep / 12 * 0.6),
						gain = (note.gain or 1) * CALL * (if row.high then 1 else ears.call),
						keep = 2,
					})
				end
			end
		end
	end
	pool:Step()
end

return Rooms
