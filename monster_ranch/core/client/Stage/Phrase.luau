--[[
	Phrase: short ways to write the rows of Sounds.luau (the words are those of Instruments.luau). Jokes and Awakes are made
	of these. Points are written as text: "0.3 1 0 900 | 0.5 0" = numbers with a space, points with a bar between them.

		line(sample, midi, gain, "second loudness semitones? Hz? | ...", more?)       one voice draws a whole sentence;
		                                                a midi below 20 is a speed: something without a note
		notes(sample, midi, gain, "second long semitones loudness? from? | ...", more?)     one voice plays a small tune
		bar(midi, delay, gain?, long?)        struck wood          ring(midi, delay, gain, decay, more?)    glass, tin, a bell
		puff(delay, gain, pitch, long, above) air                  snap(delay, gain, pitch, above?)         a crack
		thump(delay, gain, pitch)             something soft falls deep(delay, gain, pitch, long)           a blow in the belly
		plop(midi, delay, gain, up?, long?)   a cork, a bubble
]]

-- What brings each sample to about the same loudness, so a gain of 1 here means "as loud as the others".
local EVEN = {
	sine = 1,
	nose = 4,
	vowel = 0.23,
	pipe = 0.45,
	reed = 0.6,
	horn = 0.45,
	hiss = 1.2,
	wind = 4,
	water = 4,
	bar = 1.3,
	crack = 1.3,
	thump = 4,
	boom = 1,
	rumble = 0.8,
}

local function add(row: any, more: any?): any
	for key, value in more or {} do
		row[key] = value
	end
	return row
end

-- "0.3 1 0 900 | 0.5 0": points with a bar between them, numbers with a space.
local function read(list: string | { { number } }): { { number } }
	if type(list) == "table" then
		return list
	end
	local points = {}
	for _, part in string.split(list, "|") do
		local point = {}
		for word in string.gmatch(part, "%S+") do
			table.insert(point, (assert(tonumber(word), word)))
		end
		table.insert(points, point)
	end
	return points
end

-- One voice draws a whole sentence through the points "second loudness semitones? Hz of the mouth?".
-- `midi` below 20 is a speed: something without a note.
local function line(
	sample: string,
	midi: number,
	gain: number,
	list: string | { { number } },
	more: any?
): any
	local points = read(list)
	local from = points[1][1]
	local swell, bend, mouth = {}, {}, {}
	for _, point in points do
		table.insert(swell, { point[1] - from, point[2] })
		if point[3] then
			table.insert(bend, { point[1] - from, point[3] })
		end
		if point[4] then
			table.insert(mouth, { point[1] - from, point[4] })
		end
	end
	local noise = sample == "hiss" or sample == "wind" or sample == "water"
	local row: any = {
		sample = sample,
		gain = gain * EVEN[sample],
		delay = from,
		long = points[#points][1] - from,
		release = 0.03,
		swell = swell,
		bend = if #bend > 0 then bend else nil,
		sung = true,
	}
	if midi < 20 then
		row.pitch = midi
	else
		row.midi = midi
	end
	if #mouth > 0 then
		row.mouth = mouth
		row.filter = { if noise then "Bandpass" else "Lowpass12dB", mouth[1][2], if noise then 1 else 0.9 }
	end
	return add(row, more)
end

-- A small tune with one voice: "second, how long, semitones, loudness?, semitones it slides in from?".
local function notes(sample: string, midi: number, gain: number, list: string, more: any?): any
	local points = {}
	for _, note in read(list) do
		local at, long, semis, loud, from = note[1], note[2], note[3], note[4] or 1, note[5] or 0
		table.insert(points, { at, 0, semis + from })
		table.insert(points, { at + math.min(0.02, long * 0.3), loud, semis + from * 0.6 })
		table.insert(points, { at + math.min(0.09, long * 0.6), loud * 0.8, semis })
		table.insert(points, { at + long, 0, semis })
	end
	return line(sample, midi, gain, points, more)
end

-- Struck: a wooden bar with a note, or without one (below 20: its speed).
local function bar(midi: number, delay: number, gain: number?, long: number?): any
	local row: any = {
		sample = "bar",
		gain = EVEN.bar * (gain or 1),
		delay = delay,
		long = long,
		release = 0.04,
	}
	row[if midi < 20 then "pitch" else "midi"] = midi
	row.sung = true -- it moves with the tune beside it
	return row
end
-- A tone that rings: glass, tin, a bell. Below 20 it is a speed, for metal that is in no key.
local function ring(midi: number, delay: number, gain: number, decay: number, more: any?): any
	local row: any =
		{ sample = "sine", gain = gain, delay = delay, decay = decay, long = decay * 2.4, release = 0.06 }
	row[if midi < 20 then "pitch" else "midi"] = midi
	row.sung = true -- it moves with the tune beside it
	return add(row, more)
end
local function puff(delay: number, gain: number, pitch: number, long: number, above: number): any
	return {
		sample = "hiss",
		gain = gain * EVEN.hiss,
		pitch = pitch,
		delay = delay,
		long = long * 0.4,
		release = long * 0.6,
		filter = { "Highpass12dB", above },
	}
end
local function snap(delay: number, gain: number, pitch: number, above: number?): any
	return {
		sample = "crack",
		gain = gain * EVEN.crack,
		pitch = pitch,
		delay = delay,
		long = 0.04,
		filter = { "Highpass12dB", above or 900 },
	}
end
local function thump(delay: number, gain: number, pitch: number): any
	return { sample = "thump", gain = gain * EVEN.thump, pitch = pitch, delay = delay }
end
local function deep(delay: number, gain: number, pitch: number, long: number): any
	return {
		sample = "boom",
		gain = gain,
		pitch = pitch,
		delay = delay,
		long = long * 0.5,
		release = long * 0.5,
		filter = { "Lowpass12dB", 900 },
	}
end
-- A cork, a bubble, a kiss: a tone that jumps up and is gone.
local function plop(midi: number, delay: number, gain: number, up: number?, long: number?): any
	local far = long or 0.09
	return line(
		"sine",
		midi,
		gain,
		{ { delay, 0.5, 0 }, { delay + far * 0.6, 1, (up or 12) * 0.7 }, { delay + far, 0, up or 12 } }
	)
end

return {
	line = line,
	notes = notes,
	bar = bar,
	ring = ring,
	puff = puff,
	snap = snap,
	thump = thump,
	deep = deep,
	plop = plop,
}
