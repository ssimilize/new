--!strict
--[[
	Samples: the raw material of the band and of the built-in effects: slices and loops of the sound files that
	every Roblox client carries. Measured in labs/obstacles/sound_samples_from_code of six_sides and again on the
	files of this PC (2026-12-23). Nothing is uploaded.

	A slice is played once: from, to in seconds. `hz` = its pitch at speed 1, for those that have one.
	A loop holds one or more whole cycles of a wave: `first` sample and `count` samples at the file's rate `sr`.
	The engine plays ceil(end x sr) - floor(start x sr) samples of a loop, so its ends sit on half samples:
	anything else is out of tune by up to 75 cents.

	plan, level, bent: what a voice does with a row, moment by moment. Pure: the engine (Audio.luau) and the renderer on
	the PC (audio/studio) use the same lines, so what is measured there is what plays here.
]]

export type Sample = {
	file: string,
	from: number?,
	to: number?,
	hz: number?,
	first: number?,
	count: number?,
	cycles: number?,
	sr: number?,
}

local function file(name: string): string
	return "rbxasset://sounds/" .. name
end

local Samples: { [string]: Sample } = {
	-- a struck bar: a clean tone at 391.5 Hz with a quiet fourth partial, gone after 0.2 s: a marimba, really
	bar = { file = file("volume_slider.ogg"), from = 0, to = 0.21, hz = 391.5 },
	-- one cycle of the same tone, held as long as we like: a flute
	sine = { file = file("volume_slider.ogg"), first = 3732, count = 125, cycles = 1, sr = 48000 },
	-- four cycles of a voice: an "ooh"
	vowel = { file = file("oof.ogg"), first = 1114, count = 165, cycles = 4, sr = 22050 },
	-- one cycle each, cut where the same "oof" changes its mouth; only .ogg files: an .mp3 starts a little later on
	-- some machines, and then one cycle would be another tone
	reed = { file = file("oof.ogg"), first = 2486, count = 46, cycles = 1, sr = 22050 }, -- all overtones: brass, strings
	nose = { file = file("oof.ogg"), first = 110, count = 46, cycles = 1, sr = 22050 }, -- the third is loudest: a kazoo
	horn = { file = file("oof.ogg"), first = 3190, count = 46, cycles = 1, sr = 22050 }, -- warm: a horn, an accordion
	pipe = { file = file("oof.ogg"), first = 3278, count = 52, cycles = 1, sr = 22050 }, -- hollow: clarinet, organ pipe
	voice = { file = file("oof.ogg"), from = 0.03, to = 0.34, hz = 541 },
	-- noise: the splash has a crack at 35 ms and a long wet hiss
	crack = { file = file("impact_water.mp3"), from = 0.098, to = 0.17 },
	hiss = { file = file("impact_water.mp3"), from = 0.3, to = 1.6 },
	splash = { file = file("impact_water.mp3"), from = 0.03, to = 2.3 },
	-- blows
	boom = { file = file("impact_explosion_03.mp3"), from = 0.045, to = 0.5 },
	rumble = { file = file("impact_explosion_03.mp3"), from = 0.04, to = 2.5 },
	thump = { file = file("action_jump_land.mp3"), from = 0.034, to = 0.2 },
	tap = { file = file("action_footsteps_plastic.mp3"), from = 0.046, to = 0.12 },
	hop = { file = file("action_jump.mp3"), from = 0.06, to = 0.22, hz = 650 },
	scrape = { file = file("action_get_up.mp3"), from = 0.04, to = 0.5 },
	water = { file = file("action_swim.mp3"), from = 0.24, to = 1.6 },
	wind = { file = file("action_falling.ogg"), from = 0.03, to = 9.9 },
}

-- Where a loop begins and ends in seconds.
local function region(sample: Sample): (number, number)
	local first, count, sr = sample.first :: number, sample.count :: number, sample.sr :: number
	return (first + 0.5) / sr, (first + count - 0.5) / sr
end

-- The speed at which a sample sounds at `hz`.
local function speed(sample: Sample, hz: number): number
	if sample.count then
		return hz * sample.count / (sample.cycles :: number * sample.sr :: number)
	end
	return hz / (sample.hz or hz)
end

local CLICK = 0.012 -- seconds of fade at the end of a slice that is cut
local LOUDEST = 9 -- a player and a fader, three each

local function hz(midi: number): number
	return 440 * 2 ^ ((midi - 69) / 12)
end

-- What a voice has to do for a row (Instruments.luau has the words) and the options of Pool:Start: the engine and the
-- offline renderer (audio/studio) both ask here. `seconds` = length of the file, if it is known.
local function plan(row: any, options: any, gain: number, shift: number, seconds: number?): any
	local sample: any = if row.sample then Samples[row.sample] else row
	local pitch = (options.pitch or 1) * 2 ^ (shift / 12)
	if options.midi and (sample.hz or sample.count) then
		pitch *= speed(sample, hz(options.midi + (row.semis or 0)))
	else
		pitch *= row.pitch or 1
	end
	local release = math.max(row.release or 0, CLICK)
	local length = row.long or options.length or math.huge -- what rings, rings on
	local from = sample.from or 0
	if sample.count then
		from = region(sample)
		length = if length == math.huge and not row.loop then 1 else length
	elseif not row.loop then
		local natural = ((sample.to or seconds or 60) - from) / pitch
		if length + release >= natural then
			release = math.min(CLICK, natural / 2)
			length = math.max(0, natural - release)
		end
	end
	return {
		sample = sample,
		speed = pitch,
		from = from,
		attack = row.attack or 0,
		length = length,
		release = release,
		gain = math.min(gain, LOUDEST),
	}
end

-- A line through points { { seconds, value }, ... }: what `bend`, `swell` and `mouth` say at a moment.
local function along(points: { { number } }, t: number): number
	local before = points[1]
	if t <= before[1] then
		return before[2]
	end
	for index = 2, #points do
		local point = points[index]
		if t < point[1] then
			return before[2] + (point[2] - before[2]) * (t - before[1]) / (point[1] - before[1])
		end
		before = point
	end
	return before[2]
end

-- How loud a voice is `t` seconds after its start, as a share of its gain.
local function level(row: any, voice: any, t: number): number
	local share = if t < voice.attack then t / voice.attack else 1
	if row.decay then
		share *= math.exp(-math.max(0, t - voice.attack) / row.decay)
	end
	if row.swell then
		share *= along(row.swell, t)
	end
	if row.shake then -- { times a second, how deep }: a sheep
		share *= 1 - row.shake[2] * (0.5 - 0.5 * math.cos(t * row.shake[1] * 2 * math.pi))
	end
	return if t > voice.length then math.max(0, share * (1 - (t - voice.length) / voice.release)) else share
end

-- Its pitch in semitones beside the note.
local function bent(row: any, t: number): number
	local semis = 0
	local slide = row.slide
	if slide and t < slide[2] then
		semis = slide[1] * (1 - t / slide[2])
	end
	if row.bend then
		semis += along(row.bend, t)
	end
	local vibrato = row.vibrato
	if vibrato and t > vibrato[3] then
		semis += vibrato[1] * math.min(1, (t - vibrato[3]) * 4) * math.sin(
			(t - vibrato[3]) * vibrato[2] * 2 * math.pi
		)
	end
	return semis
end

return {
	List = Samples,
	region = region,
	speed = speed,
	plan = plan,
	level = level,
	bent = bent,
	along = along,
}
