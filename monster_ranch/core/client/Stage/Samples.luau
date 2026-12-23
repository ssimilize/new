--!strict
--[[
	Samples: the raw material of the band and of the built-in effects: slices and loops of the sound files that
	every Roblox client carries. Measured in labs/obstacles/sound_samples_from_code of six_sides and again on the
	files of this PC (2026-12-23). Nothing is uploaded.

	A slice is played once: from, to in seconds. `hz` = its pitch at speed 1, for those that have one.
	A loop holds one or more whole cycles of a wave: `first` sample and `count` samples at the file's rate `sr`.
	The engine plays ceil(end x sr) - floor(start x sr) samples of a loop, so its ends sit on half samples:
	anything else is out of tune by up to 75 cents.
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

return { List = Samples, region = region, speed = speed }
