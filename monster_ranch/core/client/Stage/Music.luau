--!strict
--[[
	Music: reads the songs and says what sounds on every sixteenth. Pure: no Roblox calls, no clock, so the specs
	hear the same notes the player does. Band.luau gives the notes to voices.

	A song (Songs/<world>.luau) is one table, everything in C major, 4/4, 120 beats a minute:
	  chords  "C G Am F"                one chord a bar; loops                C Dm Em F G Am
	  tune    { "C5 . E5 G5 . E5 C5 .", ... }   a bar is eight eighths; "." lets the last note ring
	  bass    "1 . 1 . 5 . 1 ."         eight eighths: 1 3 5 8 = root, third, fifth, octave of the chord
	  chop    ". x . x . x . x"         eight eighths: the chord, short
	  arp     "1 3 5 8 5 3 5 8"         eight eighths, only at high energy
	  kick, snare, hat, extra  "x...x...x...x..."  sixteen sixteenths; X is louder, x normal, o soft
	  band    { tune = "marimba", pad = "choir", ... }   which instrument plays which part (Instruments.luau)
	  lift    { tune = 12 }             semitones up or down for a part

		local player = Music.new(songs)
		player:World("toon")      from the next bar line; the first one at once
		player:Energy(0.6)        parts come and go: LAYERS
		player:Drop()             only the tune until the next bar line, then a crash and all of it
		player:Hush({ roll = 0.3 })   from the next sixteenth on only a drum roll, 0 to 1 dense; { chord = true }:
		                          one held chord; {}: silence
		player:Begin(step)        the song starts from its first bar at this sixteenth, the first of a bar
		player:Bang(step)         `step` begins a bar: the hush is over and the song starts again from its first bar,
		                          with a crash, whatever the energy
		player:Resume()           the end of a hush at the next bar line, without a crash
		player:Step(n)            the notes of sixteenth n = 0, 1, 2, ... in order:
		                          { part, instrument, midi?, length in seconds, gain }
]]

export type Song = {
	chords: string,
	tune: { string },
	bass: string,
	chop: string,
	arp: string,
	kick: string,
	snare: string,
	hat: string,
	extra: string?,
	band: { [string]: string },
	lift: { [string]: number }?,
}
export type Note = {
	part: string,
	instrument: string,
	midi: number?,
	length: number,
	gain: number,
	late: number?, -- seconds after the sixteenth
}

local Music = {}
Music.__index = Music

Music.BPM = 120
Music.STEP = 60 / Music.BPM / 4 -- seconds of a sixteenth
Music.STEPS = 16 -- sixteenths in a bar
Music.BARS = 8 -- bars in a tune

-- From which energy a part plays, and how loud it is in the mix (a chord counts for each of its notes).
-- It comes in at half its loudness and is full 0.15 later.
Music.LAYERS = {
	pad = { from = 0, mix = 0.17 },
	tune = { from = 0, mix = 1 },
	bass = { from = 0.15, mix = 0.65 },
	chop = { from = 0.3, mix = 0.3 },
	kick = { from = 0.35, mix = 1 },
	hat = { from = 0.45, mix = 0.45 },
	snare = { from = 0.5, mix = 1 },
	extra = { from = 0.6, mix = 0.45 },
	arp = { from = 0.7, mix = 0.35 },
	octave = { from = 0.85, mix = 0.45 }, -- the tune again, an octave up
	fill = { from = 0.5, mix = 1 },
	crash = { from = 0, mix = 0.7 },
	roll = { from = 0, mix = 0.9 },
}

local LETTERS = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }

-- "E5" -> 76, "F#4" -> 66
function Music.midi(name: string): number
	local letter, sharp, octave = string.match(name, "^([A-G])(#?)(%d)$")
	assert(letter and octave, "not a note: " .. name)
	return LETTERS[letter] + (if sharp == "#" then 1 else 0) + 12 * (tonumber(octave) :: number + 1)
end

function Music.hz(midi: number): number
	return 440 * 2 ^ ((midi - 69) / 12)
end

-- "Am" -> { 9, 0, 4 }: root, third and fifth as pitch classes
function Music.chord(name: string): { number }
	local letter, minor = string.match(name, "^([A-G])(m?)$")
	assert(letter, "not a chord: " .. name)
	local root = LETTERS[letter]
	return { root, (root + (if minor == "m" then 3 else 4)) % 12, (root + 7) % 12 }
end

local function into(class: number, low: number): number -- the note of that class in the octave above `low`
	return low + (class - low) % 12
end

-- The three notes of a chord between G3 and F#4: neighbours move by a step or stay.
function Music.voicing(chord: { number }): { number }
	return { into(chord[1], 55), into(chord[2], 55), into(chord[3], 55) }
end

function Music.degree(chord: { number }, degree: string, low: number): number
	local root = into(chord[1], low)
	if degree == "1" then
		return root
	elseif degree == "8" then
		return root + 12
	end
	return root + (chord[if degree == "3" then 2 else 3] - chord[1]) % 12
end

local BASS_LOW = 40 -- E2: below it a phone plays nothing
local ARP_LOW = 67

-- The scale rings and stars climb: five tones that fit every chord of every song.
Music.LADDER = { 67, 69, 72, 74, 76, 79, 81, 84, 86, 88, 91, 93, 96 }

-- Note `step` (1, 2, 3, ...) of a chain. Past the top it swings over the last five.
function Music.ladder(step: number): number
	local ladder = Music.LADDER
	step = math.max(1, math.floor(step))
	if step <= #ladder then
		return ladder[step]
	end
	local swing = (step - #ladder) % 8
	return ladder[#ladder - (if swing <= 4 then swing else 8 - swing)]
end

local function words(line: string): { string }
	return string.split(line, " ")
end

type Compiled = {
	chords: { { number } },
	tune: { { any } }, -- [bar][eighth + 1] = { midi, eighths until the next note } or false
	bass: { string },
	chop: { string },
	arp: { string },
	drums: { [string]: { number } }, -- [part][step + 1] = gain
	band: { [string]: string },
	lift: { [string]: number },
}

local DRUMS = { "kick", "snare", "hat", "extra" }
local HITS = { x = 0.8, X = 1, o = 0.45, ["."] = 0 }

local function eighths(line: string, what: string): { string }
	local list = words(line)
	assert(#list == 8, what .. " needs 8 eighths a bar, has " .. #list .. ": " .. line)
	return list
end

-- Checks a song and turns its lines into tables.
function Music.compile(song: Song): Compiled
	local chords = {}
	for _, name in words(song.chords) do
		table.insert(chords, Music.chord(name))
	end
	assert(Music.BARS % #chords == 0, "the chords must fit into " .. Music.BARS .. " bars")
	assert(#song.tune == Music.BARS, "a tune has " .. Music.BARS .. " bars, this one " .. #song.tune)

	local flat: { any } = {}
	for _, line in song.tune do
		for _, word in eighths(line, "tune") do
			table.insert(flat, if word == "." then false else Music.midi(word))
		end
	end
	local tune = {}
	for index, midi in flat do
		local bar = (index - 1) // 8 + 1
		tune[bar] = tune[bar] or {}
		if midi then
			local length = 1
			while length < 8 and flat[(index + length - 1) % #flat + 1] == false do
				length += 1
			end
			tune[bar][(index - 1) % 8 + 1] = { midi, length }
		else
			tune[bar][(index - 1) % 8 + 1] = false
		end
	end

	local drums = {}
	for _, part in DRUMS do
		local line: string = (song :: any)[part] or string.rep(".", Music.STEPS)
		assert(#line == Music.STEPS, part .. " needs 16 sixteenths: " .. line)
		local gains = {}
		for index = 1, #line do
			gains[index] =
				assert(HITS[string.sub(line, index, index)], part .. " knows only x X o . : " .. line)
		end
		drums[part] = gains
	end
	return {
		chords = chords,
		tune = tune,
		bass = eighths(song.bass, "bass"),
		chop = eighths(song.chop, "chop"),
		arp = eighths(song.arp, "arp"),
		drums = drums,
		band = song.band,
		lift = song.lift or {},
	}
end

function Music.new(songs: { [string]: Song })
	local compiled = {}
	for id, song in songs do
		local ok, result = pcall(Music.compile, song)
		assert(ok, "song " .. id .. ": " .. tostring(result))
		compiled[id] = result
	end
	return setmetatable({
		_songs = compiled,
		_song = nil :: Compiled?,
		_next = nil :: string?,
		Id = nil :: string?, -- the world that is playing
		_energy = 0,
		_drop = false, -- asked for
		_dropped = false, -- silent now
		_crash = false,
		_hush = nil :: any, -- what is left while the band holds its breath
		_resume = false,
		_bang = false,
		_first = 0, -- the bar in which the song began
		_notes = {} :: { Note },
	}, Music)
end

function Music.World(self: any, id: string)
	if not self._songs[id] then
		return
	end
	if self._song then
		self._next = if id == self.Id then nil else id
	else
		self._song, self.Id = self._songs[id], id
	end
end

function Music.Energy(self: any, energy: number)
	self._energy = math.clamp(energy, 0, 1)
end

function Music.Drop(self: any)
	self._drop = true
end

function Music.Hush(self: any, what: { roll: number?, chord: boolean? }?)
	local hush: any = what or {}
	assert(hush.roll == nil or type(hush.roll) == "number", "Band:Hush: roll is a number, 0 to 1")
	hush.fresh = hush.chord == true
	self._hush, self._resume, self._bang = hush, false, false
end

function Music.Resume(self: any)
	self._resume = self._hush ~= nil
end

function Music.Begin(self: any, step: number)
	self._hush, self._resume, self._bang = nil, false, false
	self._drop, self._dropped = false, false
	self._first = step // Music.STEPS
end

function Music.Bang(self: any, step: number)
	Music.Begin(self, step)
	self._bang = true
end

-- The chord that sounds at a step, as pitch classes.
function Music.Chord(self: any, step: number): { number }?
	local song: Compiled? = self._song
	return song and song.chords[(step // Music.STEPS - self._first) % #song.chords + 1]
end

function Music.Step(self: any, step: number): { Note }
	local notes = self._notes
	table.clear(notes)
	local place = step % Music.STEPS
	if place == 0 then
		if self._next then
			self._song, self.Id = self._songs[self._next], self._next
			self._next = nil
			self._crash = self._energy >= Music.LAYERS.kick.from
		end
		if self._dropped then
			self._dropped, self._crash = false, true
		end
		if self._resume then
			self._hush, self._resume = nil, false
		end
	end
	if self._drop and place % 4 == 0 then
		self._drop = false
		self._dropped = place > 0 -- right on the bar line there is nothing to wait for
		self._crash = self._crash or place == 0
	end
	local song: Compiled? = self._song
	if not song then
		return notes
	end

	local energy = self._energy
	local bar = step // Music.STEPS - self._first
	local chord = song.chords[bar % #song.chords + 1]
	local silent = self._dropped
	-- How loud a part is now; nil when it rests.
	local function level(part: string): number?
		local from = Music.LAYERS[part].from
		if energy < from or (silent and part ~= "tune") then
			return nil
		end
		return if from == 0 then 1 else math.min(1, 0.5 + (energy - from) / 0.3)
	end
	local function add(part: string, midi: number?, length: number, gain: number, as: string?)
		local instrument = song.band[as or part] or (if part == "roll" then "roll" else nil)
		if instrument then
			local up = if midi then midi + (song.lift[as or part] or 0) else nil
			table.insert(notes, {
				part = part,
				instrument = instrument,
				midi = up,
				length = length,
				gain = gain * Music.LAYERS[part].mix,
			})
		end
	end

	local eighth = Music.STEP * 2
	local left = Music.STEP * (Music.STEPS - place) -- of this bar
	local hush = self._hush
	if hush then
		if hush.chord and (hush.fresh or place == 0) then
			hush.fresh = false
			for _, midi in Music.voicing(chord) do
				add("pad", midi, left, 1)
			end
		end
		local dense = hush.roll
		if dense and (dense >= 0.35 or place % 2 == 0) then
			local loud = 0.3 + 0.7 * math.min(dense, 1)
			add("roll", nil, eighth, loud * (if place % 4 == 0 then 1 else 0.72), "roll")
			if dense >= 0.75 then
				add("roll", nil, eighth, loud * 0.6, "roll")
				notes[#notes].late = Music.STEP / 2
			end
		end
		return notes
	end
	if self._bang then
		self._bang, self._crash = false, true
		if not level("bass") then
			add("bass", Music.degree(chord, "1", BASS_LOW), eighth * 3, 1)
		end
		if not level("kick") then
			add("kick", nil, eighth, 1)
		end
	end
	if place == 0 then
		local pad = level("pad")
		if pad then
			for _, midi in Music.voicing(chord) do -- softer once the others play
				add("pad", midi, left, pad * (1 - 0.45 * energy))
			end
		end
	end
	if step % 2 == 0 then
		local slot = place // 2 + 1
		local note = song.tune[bar % Music.BARS + 1][slot]
		if note then
			local long = math.min(note[2], 4) * eighth
			local accent = if place % 8 == 0 then 1 else 0.86
			add("tune", note[1], long, accent * (0.8 + 0.2 * energy))
			local octave = level("octave")
			if octave then
				add("octave", note[1] + 12, long, octave * accent, "tune")
			end
		end
		local bass, chop, arp = level("bass"), level("chop"), level("arp")
		if bass and song.bass[slot] ~= "." then
			add("bass", Music.degree(chord, song.bass[slot], BASS_LOW), eighth * 1.6, bass)
		end
		if chop and song.chop[slot] ~= "." then
			for _, midi in Music.voicing(chord) do
				add("chop", midi, eighth, chop)
			end
		end
		if arp and song.arp[slot] ~= "." then
			add("arp", Music.degree(chord, song.arp[slot], ARP_LOW), eighth, arp)
		end
	end
	for _, part in DRUMS do
		local loud = level(part)
		local hit = song.drums[part][place + 1]
		if loud and hit > 0 then
			add(part, nil, eighth, hit * loud)
		end
	end
	-- A roll into every ninth bar and into a new world.
	if energy >= Music.LAYERS.snare.from and not silent and place >= 12 then
		if self._next or bar % Music.BARS == Music.BARS - 1 then
			add("fill", nil, eighth, 0.4 + 0.15 * (place - 12), "snare")
		end
	end
	if self._crash then
		self._crash = false
		add("crash", nil, 1.2, 1, "crash")
	end
	return notes
end

return Music
