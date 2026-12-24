--!strict
--[[
	Land: the song of a land, played on the ground: quiet, with room. A phrase of sixteen seconds, then nothing for half a minute, or
	until something begins. Pure, like Music.luau; Band.luau plays it (Band:Ground) wherever the band would play the song.
	NOBODY HAS HEARD IT YET.

	Who listens decides how it is played (the body of the one the player is):
	  kitten   half as fast and an octave lower, soft and close: to somebody that small the world is slow and deep
	  horse    as it is written, with a gallop under it
	  house    the tune low, two stamps a bar
	  hill     half as fast; from far below come only the long chords and single bells
	At night a music box plays and now and then an ocarina, at half the loudness, without drums and with longer silence.

	Two phrases in turn would be heard eight times each in ten minutes (measured: labs/tenminutes). So the land plays from four pages of
	eight bars (theme, hook, both halves of the page for home), each once by its own instrument and once by another: PIECES. The
	theme comes first, and every third time or so, so that one can hum it. At home only the pages for home and the theme.

	In a dream the land's tune is played wrong, each dream in one way (WRONG): upside down; the largest instrument has the tune and
	the smallest the bass; or somebody behind plays it a little later, and lower.

		local land = Land.new(reader, "toon")      reader: Music.new(songs), for itself alone
		land:Set({ body = 0..3, night = true, dream = "halls" })     only what changed; dream = false: awake
		land:Set({ home = true })                  she is in her own yard
		land:World(id)                             from the next phrase on; it begins at once
		land:Stir()                                something begins: the music comes back with the next bar, unless it has just been
		land:Still(bars)                           nothing begins for so long (after a Hill: two minutes, 60 bars)
		land:Step(step) -> notes                   as Music.Step      land.Playing
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Music = require(script.Parent.Music)

local STEPS = Music.STEPS
local PHRASE = 8 -- bars
local GAP = { 12, 26 } -- bars of silence, 24 to 52 seconds
local NIGHT = { 18, 30 }
local REST = 5 -- bars at least, also when something begins
local LOUD = 0.62 -- beside a flight
local DARK = 0.5 -- and at night

-- { page, its first bar, played by the other instrument? }
type Piece = { any }
local PIECES: { Piece } = {
	{ "theme", 0, false },
	{ "hook", 0, false },
	{ "home", 0, true },
	{ "home", 8, false },
	{ "theme", 0, true },
	{ "home", 0, false },
	{ "hook", 0, true },
	{ "home", 8, true },
}
local INDOORS: { Piece } = {
	{ "home", 0, false },
	{ "home", 8, false },
	{ "theme", 0, true },
	{ "home", 0, true },
	{ "home", 8, true },
	{ "theme", 0, false },
}

-- How far the reader is turned up, how loud, whether half as fast, and what stays of each part: { octaves in semitones, gain }
type Way = { energy: number, loud: number, slow: boolean, parts: { [string]: { number } } }
local WAYS: { Way } = {
	{
		energy = 0.4,
		loud = 0.95,
		slow = true,
		parts = { tune = { -12, 1 }, bass = { 0, 1.1 }, pad = { -12, 0.9 }, under = { 0, 0.7 } },
	},
	{
		energy = 0.5,
		loud = 1,
		slow = false,
		parts = { tune = { 0, 1 }, bass = { 0, 1 }, pad = { 0, 1 }, chop = { 0, 0.8 }, kick = { 0, 0.6 } },
	},
	{
		energy = 0.45,
		loud = 1,
		slow = false,
		parts = { tune = { -12, 1.1 }, bass = { 0, 1.2 }, pad = { 0, 0.8 } },
	},
	{ energy = 0.2, loud = 1.5, slow = true, parts = { tune = { 12, 0.5 }, pad = { 0, 1.3 } } },
}

local WRONG = { "mirror", "swapped", "late" }

local Land = {}
Land.__index = Land

function Land.new(reader: any, id: string): any
	reader:World(id)
	return setmetatable({
		_reader = reader,
		_rng = Rng.new(),
		_body = 1,
		_night = false,
		_wrong = nil :: string?,
		_way = WAYS[2],
		_from = -1, -- the first bar of the phrase that plays, or -1
		_ends = 0,
		_next = 0, -- the bar in which the next one begins
		_still = 0,
		_stir = false,
		_bar = 0,
		_pages = {} :: { [string]: number }, -- of each land: how many half phrases there were
		_other = false, -- another instrument has the tune
		_home = false,
		Id = id,
		Playing = false,
	}, Land)
end

function Land.Set(self: any, what: { body: number?, night: boolean?, home: boolean?, dream: any })
	if what.body then
		self._body = math.clamp(math.round(what.body), 0, 3)
	end
	if what.night ~= nil then
		self._night = what.night
	end
	if what.home ~= nil and what.home ~= self._home then
		self._home = what.home
		self._ends = math.min(self._ends, self._bar + 1) -- the gate is a bar line
		self._stir = true
	end
	if what.dream ~= nil then
		local sum = 0
		for index = 1, #(what.dream or "") do
			sum += string.byte(what.dream, index)
		end
		self._wrong = if what.dream then WRONG[sum % #WRONG + 1] else nil
	end
end

function Land.World(self: any, id: string)
	if id ~= self.Id then
		self.Id = id
		self._wish = id
		self._next, self._ends = 0, 0
	end
end

function Land.Stir(self: any)
	self._stir = true
end

function Land.Still(self: any, bars: number)
	self._still = math.max(self._still, self._bar + bars)
	self._ends = math.min(self._ends, self._bar + 1)
	self._stir = false
end

function Land.Near(self: any): number
	return self._reader:Near()
end
function Land.Catch(self: any): string
	return self._reader:Catch()
end

-- The sixteenth of the reader at one of the clock: half as many in a slow phrase.
function Land._at(self: any, step: number): number
	local first = self._from * STEPS
	return if self.Playing and self._way.slow then first + (step - first) // 2 else step
end
function Land.Chord(self: any, step: number): { number }?
	return self._reader:Chord(self:_at(step))
end

function Land._bars(self: any, bar: number)
	self._bar = bar
	if self.Playing and bar >= self._ends then
		self.Playing = false
		local gap = if self._night then NIGHT else GAP
		self._next = math.max(self._next, if self._wish then bar else bar + self._rng:Int(gap[1], gap[2]))
		self._rested = if self._wish then bar else bar + REST
	end
	if self.Playing or bar < self._still then
		return
	end
	if bar >= self._next or self._stir and bar >= (self._rested or 0) then
		local reader = self._reader
		if self._wish then
			reader:World(self._wish)
			self._wish = nil
		end
		self._way = WAYS[self._body + 1]
		self._from, self._ends, self._next = bar, bar + PHRASE, 0
		self._stir, self.Playing = false, true
		-- A slow phrase is half of one, and the other half is the next.
		local id = self.Id .. (if self._home then " home" else "")
		local pieces, half = if self._home then INDOORS else PIECES, self._pages[id] or 0
		if not self._way.slow then
			half += half % 2
		end
		local piece = pieces[half // 2 % #pieces + 1]
		self._other = piece[3]
		reader:Section("free", bar * STEPS)
		reader:Section(if piece[1] == "home" then "home" else "climb", bar * STEPS)
		reader:Skip(piece[2] + (if piece[1] == "hook" then PHRASE else 0) + half % 2 * PHRASE // 2)
		self._pages[id] = half + (if self._way.slow then 1 else 2)
	end
end

-- What a dream does to the notes of a sixteenth.
local function dreamt(wrong: string, notes: { any }, reader: any)
	local key = reader:Key()
	for index = #notes, 1, -1 do
		local note = notes[index]
		if not note.midi then
			continue
		elseif wrong == "mirror" then
			if note.part == "tune" then -- up is down, around the fifth in the middle
				note.midi = Music.tone(2 * (67 + key) - note.midi, key)
			end
		elseif wrong == "swapped" then
			if note.part == "tune" then
				note.instrument = "tuba"
				while note.midi > 57 do
					note.midi -= 12
				end
			elseif note.part == "bass" then
				note.instrument = "toypiano"
				while note.midi < 76 do
					note.midi += 12
				end
				note.gain *= 0.6
			end
		elseif note.part == "tune" then
			table.insert(notes, {
				part = "under",
				instrument = "saw",
				midi = note.midi - 12,
				length = note.length,
				gain = note.gain * 0.5,
				late = 0.31, -- neither together nor in time
			})
		end
	end
end

function Land.Step(self: any, step: number): { any }
	local place, bar = step % STEPS, step // STEPS
	if place == 0 then
		self:_bars(bar)
	end
	if not self.Playing or bar < self._from then
		return {}
	end
	local way: Way, reader, night, wrong = self._way, self._reader, self._night, self._wrong
	if way.slow and (step - self._from * STEPS) % 2 == 1 then
		return {}
	end
	reader:Energy(way.energy * (if self._home then 0.6 else 1)) -- no drum in the yard
	local at = self:_at(step)
	local chord = reader:Chord(at)
	local notes = reader:Step(at)
	-- It comes in and goes out like somebody walking past.
	local through = (step - self._from * STEPS) / (PHRASE * STEPS)
	local loud = LOUD
		* way.loud
		* math.min(1, 0.45 + through * 5, 0.35 + (1 - through) * 5)
		* (if night then DARK else 1)
	local out = 0
	for index = 1, #notes do
		local note = notes[index]
		local keep = way.parts[note.part]
		if note.part == "tune" and wrong and not keep then
			keep = { 0, 1 }
		end
		if keep and night and (note.part == "chop" or note.part == "kick") then
			keep = nil
		end
		if keep and self._body == 3 and note.part == "tune" and at % 8 ~= 0 then
			keep = nil -- up here one hears only the large notes
		end
		if keep then
			out += 1
			notes[out] = note
			note.gain *= keep[2] * loud
			if note.midi then
				note.midi += keep[1]
				note.length *= if way.slow then 2 else 1
			elseif note.part == "kick" then
				note.instrument = "clop"
			end
			if note.part == "tune" then
				if self._body == 3 then
					note.instrument, note.length = "bell", 2
				elseif night then
					note.instrument = if self._other then "ocarina" else "musicbox"
					note.midi += if note.midi < 72 and not self._other then 12 else 0
				elseif self._other then
					note.instrument = reader:Band("ground")
				end
			end
		end
	end
	for index = #notes, out + 1, -1 do
		notes[index] = nil
	end
	if self._body == 2 and not wrong then -- so deep that a phone would lose the tune: its octave goes along, softly
		for index = 1, out do
			local note = notes[index]
			if note.part == "tune" and note.midi < 72 then
				local above = table.clone(note)
				above.part, above.midi, above.gain = "octave", note.midi + 12, note.gain * 0.4
				table.insert(notes, above)
			end
		end
	end
	if wrong then
		dreamt(wrong, notes, reader)
	end
	if self._body == 2 and not night and not wrong and chord and place % 8 == 0 then
		table.insert(notes, {
			part = "foot",
			instrument = "tom",
			length = Music.STEP * 2,
			gain = (if place == 0 then 0.5 else 0.34) * loud,
		})
	end
	return notes
end

return Land
