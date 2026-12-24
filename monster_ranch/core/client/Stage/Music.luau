--!strict
--[[
	Music: reads the songs and says what sounds on every sixteenth. Pure: no Roblox calls, no clock, so the specs
	hear the same notes the player does. Band.luau gives the notes to voices.

	A song (Songs/<world>.luau) is one table, 4/4, 120 beats a minute, written in C major or A minor and played in its
	own key. The page itself is the theme; `hook`, `home`, `top`, `dive` and `land` are pages of the same kind that say
	only what is different there.
	  key       semitones up from C: every world is a lift from the one below (Songs/init.luau)
	  chords    "C F,G Am7 C/E"         one a bar, or two with a comma. C Cm C7 Cmaj7 Cm7 C6 Cm6 Cadd9 Csus4 Csus2 Cdim, # and b
	  tune      { "C5 . E5 G5 . E5 C5 .", ... }   a bar is eight eighths or sixteen sixteenths; "." lets the last note
	            ring, "_" ends it. As many bars as there are chords, 4, 8 or 16
	  under     the same: a second tune below or around the first
	  bass      "1 . 1 . 5 . 1 ."       1 3 5 7 8 = degrees of the chord, 0 = the fifth below; r = the note under the slash
	  chop      ". x . x . x . x"       the chord, short; X louder
	  arp       "1 3 5 8 5 3 5 8"
	            bass, chop and arp: eight eighths or sixteen sixteenths, also a list of such bars
	  kick, snare, hat, extra  "x...x...x...x..."  sixteen sixteenths, or a list; X is louder, x normal, o soft
	  band      { tune = "marimba", pad = "choir", ... }   which instrument plays which part (Instruments.luau);
	            `other` plays the tune on every second take, `ground` every second time on the ground (Land.luau), `catch` the notes of caught stars (Sound:Note)
	  lift      { tune = 12 }           semitones up or down for a part
	  mix       { arp = 0.8 }           louder or softer than usual for a part
	  from      { bass = 0 }            another energy from which a part plays
	  loud      1.1                     the whole song louder or softer (audio/studio/level.py measures and writes it)

	What the game does and what is played:
	  home      energy below 0.3: `home`, and the parts that begin there; after every sixteen bars the song of another
	            world the player has been to, so the ranch remembers the flights
	  roll      Hush({ roll }): a roll that gets denser and climbs, on the fifth
	  climb     Bang after a roll: theme and hook in turn; the next Bang in it (a new floor) begins again
	  fever     energy 0.95 and more: the hook, with everything
	  top       Hush({ chord }): `top`, held chords and a few single notes
	  dive      Bang after the top: `dive`
	  land      Section("land"): `land`, four bars that come to rest, then home
	  Bang after a silent hush at home (she evolved): two bars of the hook at full strength, then home

	Every launch is a new take: which half comes first, who plays the tune, a second voice, small notes between the big
	ones, another pattern of the drum. The first two takes are the plain tune, so a child can learn it.

		local player = Music.new(songs)
		player:World("toon")      from the next bar line; the first one at once
		player:Energy(0.6)        parts come and go: LAYERS
		player:Drop()             only the tune until the next bar line, then a crash and all of it
		player:Hush({ roll = 0.3 })   from the next sixteenth on only a roll, 0 to 1 dense; { chord = true }: the top;
		                          {}: silence
		player:Begin(step)        the song starts from its first bar at this sixteenth, the first of a bar
		player:Bang(step)         `step` begins a bar: the hush is over and the song starts again from its first bar,
		                          with a crash, whatever the energy
		player:Resume()           the end of a hush at the next bar line, without a crash; also the way home
		player:Section(name?, step?)  "land", or any other: from the next bar line on, or from this sixteenth on, whatever
		                          the energy says; nil: free
		player:Now() -> section, bar in it       player:Key() -> semitones
		player:Step(n)            the notes of sixteenth n = 0, 1, 2, ... in order:
		                          { part, instrument, midi?, length in seconds, gain }
]]

export type Page = { [string]: any }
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
Music.BARS = 8 -- bars in a theme and in a hook

-- From which energy a part plays, and how loud it is in the mix (a chord counts for each of its notes).
-- It comes in at half its loudness and is full 0.15 later.
Music.LAYERS = {
	pad = { from = 0, mix = 0.16 },
	tune = { from = 0, mix = 1 },
	bass = { from = 0.15, mix = 0.62 },
	chop = { from = 0.3, mix = 0.24 },
	kick = { from = 0.35, mix = 0.9 },
	hat = { from = 0.45, mix = 0.4 },
	snare = { from = 0.5, mix = 0.85 },
	under = { from = 0.55, mix = 0.42 },
	extra = { from = 0.6, mix = 0.4 },
	arp = { from = 0.8, mix = 0.3 },
	third = { from = 0.9, mix = 0.42 }, -- the tune again, a third or a sixth below
	octave = { from = 0.95, mix = 0.34 }, -- and an octave up
	fill = { from = 0.5, mix = 0.85 },
	crash = { from = 0, mix = 0.65 },
	roll = { from = 0, mix = 0.9 },
}

local LETTERS = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }

-- "E5" -> 76, "F#4" -> 66, "Bb4" -> 70
function Music.midi(name: string): number
	local letter, sign, octave = string.match(name, "^([A-G])([#b]?)(%d)$")
	assert(letter and octave, "not a note: " .. name)
	local shift = if sign == "#" then 1 elseif sign == "b" then -1 else 0
	return LETTERS[letter] + shift + 12 * (tonumber(octave) :: number + 1)
end

function Music.hz(midi: number): number
	return 440 * 2 ^ ((midi - 69) / 12)
end

-- Third, fifth, and what comes on top.
local KINDS: { [string]: { number } } = {
	[""] = { 4, 7 },
	m = { 3, 7 },
	["7"] = { 4, 7, 10 },
	maj7 = { 4, 7, 11 },
	m7 = { 3, 7, 10 },
	["6"] = { 4, 7, 9 },
	m6 = { 3, 7, 9 },
	add9 = { 4, 7, 2 },
	madd9 = { 3, 7, 2 },
	["9"] = { 4, 10, 2 },
	sus4 = { 5, 7 },
	sus2 = { 2, 7 },
	["7sus4"] = { 5, 7, 10 },
	dim = { 3, 6 },
	dim7 = { 3, 6, 9 },
	aug = { 4, 8 },
}

-- "Am" -> { 9, 0, 4 }: root, third, fifth and more as pitch classes; `low` is the note under a slash
function Music.chord(name: string): { number }
	local letter, sign, kind, low = string.match(name, "^([A-G])([#b]?)([%w]*)/?([A-G]?[#b]?)$")
	local steps = kind and KINDS[kind]
	assert(letter and steps, "not a chord: " .. name)
	local root = LETTERS[letter] + (if sign == "#" then 1 elseif sign == "b" then -1 else 0)
	local chord: any = { root % 12 }
	for _, step in steps do
		table.insert(chord, (root + step) % 12)
	end
	if low ~= "" then
		chord.low = (Music.midi((low :: string) .. "1")) % 12
	end
	return chord
end

local function into(class: number, low: number): number -- the note of that class in the octave above `low`
	return low + (class - low) % 12
end

-- Three notes of a chord between G3 and F#4: neighbours move by a step or stay. Of four the fifth is left out.
function Music.voicing(chord: { number }): { number }
	local fifth = if chord[4] and (chord[3] - chord[1]) % 12 == 7 then 4 else 3
	return { into(chord[1], 55), into(chord[2], 55), into(chord[fifth], 55) }
end

function Music.degree(chord: { number }, degree: string, low: number): number
	local root = into(chord[1], low)
	if degree == "1" then
		return root
	elseif degree == "8" then
		return root + 12
	elseif degree == "r" then
		return into((chord :: any).low or chord[1], low)
	elseif degree == "0" then
		return into(chord[3], low)
	end
	local class = if degree == "3" then chord[2] elseif degree == "7" then chord[4] or chord[1] else chord[3]
	return root + (class - chord[1]) % 12
end

local BASS_LOW = 40 -- E2: below it a phone plays nothing
local ARP_LOW = 67

-- The scale rings and stars climb: five tones that fit every chord of every song.
Music.LADDER = { 72, 74, 76, 79, 81, 84, 86, 88, 91, 93, 96, 98, 100 }

-- Note `step` (1, 2, 3, ...) of a chain, in C or `key` semitones above. Past the top it swings over the last five.
function Music.ladder(step: number, key: number?): number
	local ladder = Music.LADDER
	step = math.max(1, math.floor(step))
	if step <= #ladder then
		return ladder[step] + (key or 0)
	end
	local swing = (step - #ladder) % 8
	return ladder[#ladder - (if swing <= 4 then swing else 8 - swing)] + (key or 0)
end

-- The nearest of the five tones that every chord bears.
function Music.tone(midi: number, key: number): number
	local best, away = midi, math.huge
	for _, step in { 0, 2, 4, 7, 9 } do
		local class = (step + key) % 12
		local note = math.round((midi - class) / 12) * 12 + class
		if math.abs(note - midi) < away then
			best, away = note, math.abs(note - midi)
		end
	end
	return best
end

-- The note of a chord nearest to `midi`, or the nearest one below or above it.
function Music.near(chord: { number }, midi: number, way: ("up" | "down")?): number
	local best, away = midi, math.huge
	for _, class in chord do
		for _, note in { into(class, midi - 12), into(class, midi) } do
			local far = math.abs(note - midi)
			local right = way == nil or (way == "up" and note > midi) or (way == "down" and note < midi)
			if right and far < away then
				best, away = note, far
			end
		end
	end
	return best
end

-- ─── Reading a page ──────────────────────────────────────────────────────────────────

type Sheet = {
	bars: number,
	chords: { { any } }, -- [bar] = { first half, second half }
	tune: { { [number]: any } }, -- [bar][place 0 to 15] = { midi, sixteenths until the next note }
	under: { { [number]: any } }?,
	lines: { [string]: { { string } } }, -- bass, chop, arp: [bar][place + 1]
	drums: { [string]: { { number } } }, -- [part][bar][place + 1] = gain
	band: { [string]: string },
	lift: { [string]: number },
	mix: { [string]: number },
	from: { [string]: number },
}

local LINES = { "bass", "chop", "arp" }
local DRUMS = { "kick", "snare", "hat", "extra" }
local HITS = { x = 0.8, X = 1, o = 0.45, ["."] = 0 }
local PAGES = { "hook", "home", "top", "dive", "land" }

-- A bar as sixteen places; eighths leave every second one empty.
local function sixteen(line: string, what: string): { string }
	local list = string.split(line, " ")
	assert(#list == 8 or #list == 16, what .. " needs 8 or 16 words a bar, has " .. #list .. ": " .. line)
	if #list == 16 then
		return list
	end
	local out = {}
	for index, word in list do
		out[index * 2 - 1], out[index * 2] = word, "."
	end
	return out
end

local function melody(lines: { string }, what: string): { { [number]: any } }
	local flat: { any } = {}
	for _, line in lines do
		for _, word in sixteen(line, what) do
			table.insert(flat, if word == "." then false elseif word == "_" then "_" else Music.midi(word))
		end
	end
	local out: { { [number]: any } } = {}
	for index, midi in flat do
		local bar = (index - 1) // 16 + 1
		out[bar] = out[bar] or {}
		if type(midi) == "number" then
			local length = 1
			while length < 32 and flat[(index + length - 1) % #flat + 1] == false do
				length += 1
			end
			out[bar][(index - 1) % 16] = { midi, length }
		end
	end
	return out
end

local function list(value: any): { string }
	return if type(value) == "table" then value else { value }
end

local function sheet(page: Page): Sheet
	local chords: { { any } } = {}
	for _, bar in string.split(page.chords, " ") do
		local halves = string.split(bar, ",")
		local first = Music.chord(halves[1])
		table.insert(chords, { first, if halves[2] then Music.chord(halves[2]) else first })
	end
	local bars = #page.tune
	assert(bars == 4 or bars == 8 or bars == 16, "a tune has 4, 8 or 16 bars, this one " .. bars)
	assert(bars % #chords == 0, #chords .. " chords do not fit into " .. bars .. " bars")
	local lines, drums = {}, {}
	for _, part in LINES do
		lines[part] = {}
		for bar, line in list(page[part]) do
			lines[part][bar] = sixteen(line, part)
		end
	end
	for _, part in DRUMS do
		drums[part] = {}
		for bar, line in list(page[part] or string.rep(".", Music.STEPS)) do
			assert(#line == Music.STEPS, part .. " needs 16 sixteenths: " .. line)
			local gains = {}
			for index = 1, #line do
				gains[index] =
					assert(HITS[string.sub(line, index, index)], part .. " knows only x X o . : " .. line)
			end
			drums[part][bar] = gains
		end
	end
	if page.under then
		assert(#page.under == bars, "`under` has as many bars as the tune")
	end
	return {
		bars = bars,
		chords = chords,
		tune = melody(page.tune, "tune"),
		under = if page.under then melody(page.under, "under") else nil,
		lines = lines,
		drums = drums,
		band = page.band,
		lift = page.lift or {},
		mix = page.mix or {},
		from = page.from or {},
	}
end

type Compiled = { key: number, loud: number, pages: { [string]: Sheet } }

-- What a page of a song says, with everything it leaves out taken from the theme.
local function inherit(song: Page, name: string): Page
	local page: Page = {}
	for key, value in song do
		if not table.find(PAGES, key) then
			page[key] = value
		end
	end
	page.under = nil -- belongs to its tune
	for key, value in song[name] do
		if type(value) == "table" and #value == 0 and type(song[key]) == "table" then
			local both = table.clone(song[key])
			for part, one in value do
				both[part] = one
			end
			page[key] = both
		else
			page[key] = value
		end
	end
	return page
end

-- Checks a song and turns its lines into tables.
function Music.compile(song: Page): Compiled
	local pages: { [string]: Sheet } = { theme = sheet(song) }
	for _, name in PAGES do
		if song[name] then
			local ok, result = pcall(function()
				return sheet(inherit(song, name))
			end)
			assert(ok, name .. ": " .. tostring(result))
			pages[name] = result
		end
	end
	return { key = song.key or 0, loud = song.loud or 1, pages = pages }
end

-- ─── Playing ─────────────────────────────────────────────────────────────────────────

local HOME = 0.3 -- below this energy the band is at home
local HOT = 0.95
local PARTY = 2 -- bars
local HOME_BARS = 16

-- Several read the same songs (the band, a land, a fight): they are worked out once.
local read: { [any]: { [string]: Compiled } } = setmetatable({} :: any, { __mode = "k" })

function Music.new(songs: { [string]: Page })
	local compiled = read[songs]
	if not compiled then
		compiled = {}
		for id, song in songs do
			local ok, result = pcall(Music.compile, song)
			assert(ok, "song " .. id .. ": " .. tostring(result))
			compiled[id] = result
		end
		read[songs] = compiled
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
		_rolled = false, -- a roll since the last Bang
		_topped = false, -- a chord since the last Bang
		_resume = false,
		_bang = false,
		_fresh = false, -- a page was turned in the middle of a bar
		_heard = {}, -- the worlds of this visit, in order: at home the band plays from all of them
		_first = 0, -- the bar in which the song began
		_mode = "free", -- free: by energy; climb, dive, land, or what Section said
		_wish = nil :: string?, -- the mode from the next bar line on
		_party = 0, -- bars of it that are left
		_take = 0, -- counts the launches
		_page = nil :: string?, -- which page sounded last
		_hot = false,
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

function Music.Key(self: any): number
	local song = self._song
	return if song then song.key else 0
end

-- The same between a fourth below and a tritone above: how far the effects move to be in tune.
function Music.Near(self: any): number
	return (Music.Key(self) + 5) % 12 - 5
end

function Music.Where(self: any): (string?, string, number)
	local mode = self._mode
	if self._hush and self._hush.chord then
		mode = "top"
	elseif mode == "free" and self._energy < HOME then
		mode = "home"
	end
	return self.Id, mode, self._energy
end

-- Who plays the caught stars in this world.
function Music.Catch(self: any): string
	local song = self._song
	return song and song.pages.theme.band.catch or "bell"
end

function Music.Drop(self: any)
	self._drop = true
end

function Music.Hush(self: any, what: { roll: number?, chord: boolean? }?)
	local hush: any = table.clone(what or {})
	assert(hush.roll == nil or type(hush.roll) == "number", "Band:Hush: roll is a number, 0 to 1")
	hush.fresh = hush.chord == true
	self._rolled = self._rolled or hush.roll ~= nil
	self._topped = hush.chord == true or (self._topped and hush.roll == nil)
	self._hush, self._resume, self._bang = hush, false, false
end

function Music.Resume(self: any)
	self._resume = self._hush ~= nil
	self._rolled, self._topped = false, false
	if self._mode ~= "land" then
		self._wish = "free"
	end
end

-- step: this sixteenth is early enough in its bar to be the beginning.
function Music.Section(self: any, name: string?, step: number?)
	local mode = name or "free"
	assert(mode == "climb" or mode == "free" or table.find(PAGES, mode), "no such section: " .. mode)
	if step and mode ~= self._mode then
		self._mode, self._wish = mode, nil
		self._first = step // Music.STEPS
		self._page, self._fresh = nil, true
	else
		self._wish = mode
	end
end

-- The page that plays goes on so many bars further.
function Music.Skip(self: any, bars: number)
	self._first -= bars
end

-- Which take it is, as after so many launches: another instrument, a second voice, small notes.
function Music.Take(self: any, take: number)
	self._take = take
end

-- Who plays a part on the page of the theme. "ground": the second instrument for the ground, `other` where the song names none.
function Music.Band(self: any, part: string): string
	local song = self._song
	local band = song and song.pages.theme.band or {}
	return band[part] or (if part == "ground" then band.other else nil) or "round"
end

function Music.Begin(self: any, step: number)
	self._hush, self._resume, self._bang = nil, false, false
	self._drop, self._dropped = false, false
	self._first = step // Music.STEPS
end

function Music.Bang(self: any, step: number)
	local mode = self._mode
	if self._topped then
		mode = "dive"
	elseif self._rolled then
		if mode ~= "climb" then
			self._take += 1
		end
		mode = "climb"
	elseif mode ~= "climb" and mode ~= "dive" and self._energy < HOME then
		self._party = PARTY
	end
	self._mode, self._wish = mode, nil
	self._rolled, self._topped = false, false
	Music.Begin(self, step)
	self._bang = true
end

-- Which page and which of its bars a bar of the song is.
function Music._where(self: any, bar: number): (string, number)
	local pages, energy = self._song.pages, self._energy
	local mode = self._mode
	if self._hush and self._hush.chord then
		return if pages.top then "top" else "theme", bar
	elseif self._party > 0 then
		return "hook", bar
	elseif mode == "climb" or mode == "free" then
		if mode == "free" and energy < HOME then
			return if pages.home then "home" else "theme", bar
		elseif energy >= HOT and pages.hook then
			return "hook", bar
		elseif not pages.hook then
			return "theme", bar
		end
		-- Theme and hook in turn; from the third take on every other one begins with the hook.
		local turned = self._take >= 3 and self._take % 2 == 1
		local half = bar // Music.BARS % 2
		return if (half == 0) == turned then "hook" else "theme", bar
	end
	return if pages[mode] then mode else "theme", bar
end

function Music.Now(self: any, step: number?): (string?, number)
	if not self._song then
		return nil, 0
	end
	local page, bar = self:_where((step or 0) // Music.STEPS - self._first)
	return page, bar
end

local function chordAt(self: any, page: Sheet, bar: number, place: number): { number }
	local row = page.chords[bar % #page.chords + 1]
	local chord = row[if place < 8 then 1 else 2]
	local key = self._song.key
	if key == 0 then
		return chord
	end
	local out: any = {}
	for index, class in ipairs(chord) do
		out[index] = (class + key) % 12
	end
	out.low = if (chord :: any).low then ((chord :: any).low + key) % 12 else nil
	return out
end

-- The chord that sounds at a step, as pitch classes.
function Music.Chord(self: any, step: number): { number }?
	if not self._song then
		return nil
	end
	local name, bar = self:_where(step // Music.STEPS - self._first)
	return chordAt(self, self._song.pages[name], bar, step % Music.STEPS)
end

-- Small notes between the big ones: a run into the next note where the tune rests long enough.
local SCALE = { 0, 2, 4, 5, 7, 9, 11 }
local function neighbour(midi: number, way: number): number -- in C major
	local class = midi % 12
	local place = 1
	for index, step in SCALE do
		if step <= class then
			place = index
		end
	end
	local next = place + way
	local octave = 0
	if next < 1 then
		next, octave = next + 7, -12
	elseif next > 7 then
		next, octave = next - 7, 12
	end
	return midi - class + SCALE[next] + octave
end

function Music._repertoire(self: any, now: number)
	local heard = self._heard
	if self._mode == "climb" and not table.find(heard, self.Id) then
		table.insert(heard, self.Id)
	end
	local home = self._mode == "free" and self._energy < HOME and self._party == 0 and not self._hush
	if not home or self._next then
		if self._guest then
			self._song, self._guest = self._songs[self.Id], nil
		end
		self._evening = now
		return
	end
	local rounds = (now - (self._evening or now)) // HOME_BARS
	if #heard > 0 and (now - self._evening) % HOME_BARS == 0 and rounds > 0 then
		-- Her own song every second time, in between the others in turn, the newest first.
		local id = if rounds % 2 == 0 then self.Id else heard[#heard - (rounds // 2) % #heard]
		self._guest = if id ~= self.Id then id else nil
		self._song = self._songs[id]
		self._first = now
	end
end

function Music.Step(self: any, step: number): { Note }
	local notes = self._notes
	table.clear(notes)
	local place = step % Music.STEPS
	if place == 0 then
		self:_repertoire(step // Music.STEPS)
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
		if self._wish then
			if self._wish ~= self._mode then
				self._first = step // Music.STEPS
			end
			self._mode, self._wish = self._wish, nil
		elseif self._party > 0 and step // Music.STEPS - self._first >= self._party then
			self._party = 0
			self._first = step // Music.STEPS
		end
		if self._mode == "land" and step // Music.STEPS - self._first >= 4 then
			self._mode, self._first = "free", step // Music.STEPS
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

	local energy = if self._party > 0 then 0.9 else self._energy
	local count = step // Music.STEPS - self._first
	if place == 0 then
		self._page, self._hot = self:_where(count), energy >= HOT
	end
	-- A page is turned on the bar line; only a hush, a bang and the top do not wait for it.
	local name = self._page or self:_where(count)
	if self._hush and self._hush.chord then
		name = self:_where(count)
	end
	self._page = name
	local page = song.pages[name]
	local bar = count % page.bars
	local chord = chordAt(self, page, bar, place)
	local key, silent = song.key, self._dropped
	local take = if self._mode == "free" then 0 else self._take
	-- The climb leaves room above it: a fever is bigger, not only denser.
	local size = song.loud * (if energy >= HOT then 1.12 else 0.9)
	-- How loud a part is now; nil when it rests.
	local function level(part: string): number?
		local from = page.from[part] or Music.LAYERS[part].from
		if energy < from or (silent and part ~= "tune") then
			return nil
		end
		return if from == 0 then 1 else math.min(1, 0.5 + (energy - from) / 0.3)
	end
	local function add(part: string, midi: number?, length: number, gain: number, as: string?)
		local instrument = page.band[as or part] or (if part == "roll" then "roll" else nil)
		if instrument then
			table.insert(notes, {
				part = part,
				instrument = instrument,
				midi = if midi then midi + (page.lift[as or part] or 0) else nil,
				length = length,
				gain = gain * Music.LAYERS[part].mix * (page.mix[part] or 1) * size,
			})
		end
	end

	local STEP = Music.STEP
	local left = STEP * (Music.STEPS - place) -- of this bar
	local hush = self._hush
	if hush then
		if hush.chord then
			if hush.fresh or place == 0 then
				hush.fresh = false
				for _, midi in Music.voicing(chord) do
					add("pad", midi, left, 1.25)
				end
				add("bass", Music.degree(chord, "r", BASS_LOW), left, 0.7)
			end
			local note = page.tune[bar + 1][place]
			if note then
				add("tune", note[1] + key, note[2] * STEP, 0.62)
			end
		end
		local dense = hush.roll
		if dense then
			-- The fifth, so that the bang falls home; it climbs with the roll.
			local loud = 0.3 + 0.7 * math.min(dense, 1)
			local home = song.pages.theme.chords[1][1][1] + key
			if dense >= 0.35 or place % 2 == 0 then
				add("roll", nil, STEP * 2, loud * (if place % 4 == 0 then 1 else 0.72), "roll")
				if dense >= 0.75 then
					add("roll", nil, STEP * 2, loud * 0.6, "roll")
					notes[#notes].late = STEP / 2
				end
			end
			if place % (if dense >= 0.6 then 2 else 4) == 0 then
				add("bass", into((home + 7) % 12, BASS_LOW), STEP * 2, 0.45 + 0.4 * dense)
			end
			if dense >= 0.3 and place % 4 == 2 then
				-- Fifth, seventh, ninth, eleventh ...: the higher the denser
				local ladder = { 7, 10, 14, 17, 19, 22 }
				local top = into(home % 12, 60) + ladder[math.min(6, 1 + math.floor(dense * 5 + 0.01))]
				add("chop", top - 5, STEP * 2, 0.6 + 0.5 * dense)
				add("chop", top, STEP * 2, 0.6 + 0.5 * dense)
			end
		end
		return notes
	end

	if self._bang then
		self._bang, self._crash = false, true
		if not level("bass") then
			add("bass", Music.degree(chord, "1", BASS_LOW), STEP * 6, 1)
		end
		if not level("kick") then
			add("kick", nil, STEP * 2, 1)
		end
	end
	local fresh = self._fresh
	self._fresh = false
	if fresh and place > 0 then
		add("bass", Music.degree(chord, "1", BASS_LOW), math.min(left, STEP * 6), 1)
	end
	local halved = page.chords[bar % #page.chords + 1][1] ~= page.chords[bar % #page.chords + 1][2]
	if place == 0 or fresh or (place == 8 and halved) then
		local pad = level("pad")
		if pad then
			for _, midi in Music.voicing(chord) do -- softer once the others play
				add("pad", midi, if halved then STEP * 8 else left, pad * (1 - 0.4 * energy))
			end
		end
	end

	-- The tune, and what a take adds to it.
	local note = page.tune[bar + 1][place]
	local lead = if take >= 2 and take % 2 == 0 and page.band.other then "other" else "tune"
	if note then
		local midi, long = note[1] + key, note[2] * STEP
		local accent = if place % 8 == 0 then 1 elseif place % 4 == 0 then 0.92 else 0.84
		add("tune", midi, long, accent * (0.8 + 0.2 * energy), lead)
		local third = level("third") or (if take >= 3 and take % 3 == 0 then 0.7 else nil)
		if third and energy >= 0.5 then
			local below = Music.near(chord, midi - 2, "down")
			if midi - below <= 9 then
				add("third", below, long, third * accent, "tune")
			end
		end
		local octave = level("octave")
		if octave then
			add("octave", midi + 12, math.min(long, STEP * 4), octave * accent, lead)
		end
	elseif take >= 4 and take % 2 == 0 and name ~= "land" and energy >= 0.5 and not silent then
		-- The tune is about to move: two quick notes lead into it.
		for ahead = 1, 2 do
			local coming = page.tune[bar + 1][place + ahead]
			local before = page.tune[bar + 1][place - 3 + ahead] or page.tune[bar + 1][place - 4 + ahead]
			if
				coming
				and not before
				and (ahead == 1 or not page.tune[bar + 1][place + 1])
				and (place + ahead) % 8 == 0
			then
				add("tune", neighbour(coming[1], -ahead) + key, STEP, 0.6, lead)
			end
		end
	end
	if page.under then
		local second, under = page.under[bar + 1][place], level("under")
		if second and under then
			add("under", second[1] + key, second[2] * STEP, under)
		end
	end

	for _, part in LINES do
		local loud = level(part)
		local bars = page.lines[part]
		local word = bars[bar % #bars + 1][place + 1]
		if loud and word ~= "." then
			if part == "bass" then
				local long = 1
				local row = bars[bar % #bars + 1]
				while long < 8 and row[place + 1 + long] == "." do
					long += 1
				end
				add("bass", Music.degree(chord, word, BASS_LOW), STEP * math.max(long - 0.4, 1), loud)
			elseif part == "chop" then
				for _, midi in Music.voicing(chord) do
					add("chop", midi, STEP * 2, loud * (HITS[word] or 0.8))
				end
			else
				add("arp", Music.degree(chord, word, ARP_LOW), STEP * 2, loud)
			end
		end
	end
	for _, part in DRUMS do
		local loud = level(part)
		local bars = page.drums[part]
		local pattern = bars[(bar + take) % #bars + 1]
		local hit = pattern[place + 1]
		if loud and hit > 0 then
			add(part, nil, STEP * 2, hit * loud)
		end
	end
	-- A roll into every ninth bar and into a new world.
	if energy >= Music.LAYERS.snare.from and not silent and place >= 12 then
		if self._next or bar % Music.BARS == Music.BARS - 1 then
			add("fill", nil, STEP * 2, 0.4 + 0.15 * (place - 12), "snare")
		end
	end
	if self._crash then
		self._crash = false
		add("crash", nil, 1.2, 1, "crash")
	end
	return notes
end

return Music
