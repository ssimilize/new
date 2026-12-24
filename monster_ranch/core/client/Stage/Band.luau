--[[
	Band: plays the songs of Music.luau on the clock of Beat.luau. It looks 0.2 seconds ahead and gives every note
	its exact time, so a slow frame does not shift a note; after a longer one it leaves out what is over and stays
	on the grid.

		band:World(id)               this world's song from the next bar line on, over the same chord grid and key
		band:Energy(0..1)            ranch 0.1, walking out 0.4, climb 0.5 to 0.8, fever 1
		band:Drop({ now })           only the tune until the next bar line, then a crash and everything; now = true
		                             is a Bang (the dive)
		band:Hush({ roll = 0.3 })    the band holds its breath: a drum roll, or { chord = true }, or silence
		band:Bang()                  the breath is over and THIS INSTANT is the downbeat: the clock moves with it
		                             (Beat:Mark), a crash, everything (the plank snaps up; course time 0)
		band:Resume()                the breath is over at the next bar line, gently
		band:Section("land")         a page of the song by name (Music.luau): from the next bar line on, or at once when
		                             the bar has just begun; nil: by energy again
		band:Key() -> semitones      how far whoever plays along moves from C to be in tune with the song: -5 to 6
		band:Catch() -> instrument   who plays the caught stars in this world
		band:Where() -> id, mode, energy   the world that plays; home climb top dive land free (Rooms.luau)
		band:Hit(instrument, { pitch, gain })   one stroke right now ("kick", "tom", "crash", ...: Instruments.luau)
		band:Hit("hum", { midi, length, gain }) one note of an instrument that has notes; without midi C5, 0.3 s
		band:Duck(volume, seconds)   down at once, back up over the seconds: room for something bigger
		band:Guest(player)           somebody else plays: { Step(self, step) -> notes, Near, Chord, Catch } like Music.luau,
		                             from now on; nil: the song again, which kept its place. A Hush, Drop or Bang sends
		                             the guest away (player.Gone = true): the big moments belong to the song
		band:Ring({ closes, beat, size, heat })   the music of a fight (Ring.luau): the next clash is `closes` seconds away, a beat of the
		                             ring lasts `beat` seconds. Call it when the fight begins and whenever a new beat does; the
		                             bar line falls on the clash. size 0..3: the largest body the foe can still have
		band:RingPower()             the next bar shines
		band:RingOver("won" | "lost" | nil)   two bars that come home (nil: at once), then the land again
		band:RingHold(on)            it sits in your hands: quiet, a music box; false: the land again
		band:Ground({ body, night, home, dream })   on the ground: the song of the land, quiet and with room (Land.luau); nil: the
		                             big band again. Stage.Listen calls it. A Hush, a Drop or a Bang still brings the big band, until
		                             Resume, or for eight bars
		band:Stir()                  something begins: the music on the ground comes back        band:Still(seconds)   it stays silent
		band:Another() -> player     a second reader of the same songs (Music.luau), for a guest
		band:Pause(on)               fades out and stops; comes back in on the grid (the window lost the focus)
]]

local Worlds = require(game:GetService("ReplicatedStorage").Content.Worlds)

local Instruments = require(script.Parent.Instruments)
local Land = require(script.Parent.Land)
local Music = require(script.Parent.Music)
local Ring = require(script.Parent.Ring)

local AHEAD = 0.2
local VOICES = { 16, 28, 32 } -- by quality
local SHOW = 128 -- sixteenths the big band plays on the ground after a Bang
local EARLY = 3 -- sixteenths after a bar line in which a section still begins at once
-- These wait when voices run short; the tune, the bass and the drum never do.
local THIN = { chop = true, arp = true, octave = true, third = true, lift = true, foot = true } -- behind the others: one layer is enough
local SPARE = {
	foot = 1,
	lift = 2,
	pad = 3,
	chop = 5,
	arp = 7,
	octave = 9,
	third = 8,
	under = 4,
	extra = 7,
	hat = 5,
	snare = 1,
}

local Band = {}
Band.__index = Band

function Band.new(audio: any, beat: any, songs: { [string]: any })
	return setmetatable({
		_audio = audio,
		_beat = beat,
		_pool = audio.Pool("music", VOICES[2]),
		_songs = songs,
		_music = Music.new(songs),
		_next = 0, -- the next sixteenth to play
		_playing = false,
		_guest = nil :: any,
		_ring = nil :: any, -- the guest, while it is a fight
		_fights = 0,
		_land = nil :: any, -- who plays on the ground
		_show = 0, -- until this sixteenth the big band plays there too
		_paused = false,
		_volume = 0, -- what the player set
		_duck = 1,
		_duckBack = 0, -- a second
		_fade = 1,
		_shown = -1, -- the volume the bus has
	}, Band)
end

function Band:Volume(volume: number)
	self._volume = volume
end

function Band:Quality(quality: number)
	self._pool:Max(VOICES[quality])
	self._pool.Thin = quality == 1
	self._audio.Echo.Bypass = quality == 1
	self._audio.Reverb.Bypass = quality == 1
end

-- A dream (content/Dreams) borrows the song, and with it the air, of a world until it has its own.
function Band:World(id: string)
	local dream: any = Worlds.ById[id]
	self._music:World(if self._songs[id] or not dream then id else dream.song or id)
	if self._land then
		self._land:World(self._music._next or self._music.Id)
	end
	if not self._playing and self._music.Id then
		self._playing = true
		self:_begin("Begin") -- the first song
	end
end

-- A song starts with this instant: "Begin" or "Bang" of Music.
function Band:_begin(how: string)
	self._next = self._beat:Mark() * 4
	self._show = self._next + SHOW
	self._music[how](self._music, self._next)
	if self._playing and self._volume > 0 and not self._paused then
		self:_schedule() -- not in the next frame: now
	end
end

function Band:Energy(energy: number)
	self._music:Energy(energy)
end

function Band:Drop(options: { now: boolean? }?)
	self:_alone()
	if options and options.now then
		self:Bang()
	else
		self._music:Drop()
	end
end

-- Who plays now: the guest, or the song.
function Band:_who(): any
	return self._guest or (if self:_grounded() then self._land else self._music)
end

function Band:_grounded(): boolean
	return self._land ~= nil and self._next >= self._show
end

-- How much faster or slower the clock may go now to meet that of the land: nothing in a fight or a show, hardly anything while a
-- phrase plays, a lot while the land is silent.
function Band:Give(): number
	if self._guest or not self:_grounded() then
		return 0
	end
	return if self._land.Playing then 0.04 else 0.5
end

function Band:Ground(what: { body: number?, night: boolean?, home: boolean?, dream: any }?)
	if not what then
		if self._land then
			self._land = nil
			self:_home()
		end
		return
	end
	local id = self._music._next or self._music.Id
	if not id then
		return -- no land, no song
	end
	if not self._land then
		self._land = Land.new(self:Another(), id)
		self._show = 0
		self._pool:Silence(0.6)
		self._next = math.max(0, math.ceil(self._beat:Exact() * 4))
	end
	self._land:Set(what)
end

function Band:Stir()
	if self._land then
		self._land:Stir()
	end
end

function Band:Still(seconds: number)
	if self._land then
		self._land:Still(math.ceil(seconds / 2))
	end
end

function Band:Guest(player: any)
	if self._guest == player then
		return
	elseif self._guest then
		self._guest.Gone = true
	end
	self._guest = player
	self._pool:Silence(0.1) -- what was planned ahead is not played
	self._next = math.max(0, math.ceil(self._beat:Exact() * 4))
end

function Band:Another(): any
	return Music.new(self._songs)
end

function Band:_alone()
	if self._guest then
		self._guest.Gone = true
		self._guest = nil
		if self._ring then
			self._ring = nil
			self._beat:Steer()
		end
	end
end

-- ─── A fight ─────────────────────────────────────────────────────────────────────────

function Band:Ring(what: { closes: number, beat: number, size: number?, heat: number? })
	local id = self._music.Id
	if not id then
		return -- no land, no song
	end
	local fresh = self._ring == nil or self._ring._mode ~= "fight"
	if fresh then
		self:_alone()
		local ring = Ring.new(self:Another(), id)
		self:Guest(ring)
		self._ring = ring
	end
	local jumped = self._beat:Steer(what.closes, what.beat)
	if jumped or fresh then
		self._pool:Silence(0.06)
		self._next = math.max(0, math.ceil(self._beat:Exact() * 4))
		self._ring._first = self._next // Music.STEPS
		if fresh then
			self._ring:Begin(self._next, self._fights)
			self._fights += 1
		end
	end
	self._ring:Set(what)
end

function Band:RingPower()
	if self._ring then
		self._ring:Power()
	end
end

function Band:RingOver(how: string?)
	local ring = self._ring
	if not ring then
		return
	elseif how then
		self:_fresh()
		ring:Over(how, self._next)
	else
		self:_home()
	end
end

function Band:RingHold(on: boolean)
	if on then
		if not self._ring then
			local id = self._music.Id
			if not id then
				return
			end
			self:_alone()
			local ring = Ring.new(self:Another(), id)
			self:Guest(ring)
			self._ring = ring
		end
		self:_fresh()
		self._ring:Hold(self._next)
	elseif self._ring and self._ring._mode == "hold" then
		self:_home()
	end
end

-- This instant is a bar line, at the usual pace.
function Band:_fresh()
	self._pool:Silence(0.15)
	self._next = self._beat:Mark() * 4
end

function Band:_home()
	self:_alone()
	self._pool:Silence(0.3)
	self._next = math.max(0, math.ceil(self._beat:Exact() * 4))
end

function Band:Hush(what: { roll: number?, chord: boolean? }?)
	self:_alone()
	self._show = math.huge
	self._music:Hush(what)
	-- What was planned ahead is not played; the hush begins with the next sixteenth.
	self._pool:Silence(0.08)
	self._next = math.max(0, math.ceil(self._beat:Exact() * 4))
end

function Band:Bang()
	self:_alone()
	self._pool:Silence(0.03) -- also what was planned on the old grid
	self:_begin("Bang")
end

function Band:Resume()
	self._show = 0
	self._music:Resume()
end

function Band:Section(name: string?)
	local place = self._beat:Exact() * 4
	if name and self._playing and place % Music.STEPS < EARLY then
		self._pool:Silence(0.1)
		self._next = math.max(0, math.ceil(place))
		self._music:Section(name, self._next)
	else
		self._music:Section(name)
	end
end

function Band:Key(): number
	return self:_who():Near()
end

-- The world of the song, what is played of it ("home", "climb", "top", "dive", "land", "free") and the energy.
function Band:Where(): (string?, string, number)
	if self:_grounded() then
		return self._land.Id, "ground", 0.4
	end
	return self._music:Where()
end

function Band:Catch(): string
	return self:_who():Catch()
end

function Band:Pause(on: boolean)
	self._paused = on
end

function Band:Duck(volume: number, seconds: number)
	if volume < self._duck then
		self._duck = math.max(0, volume)
		self._duckBack = (1 - self._duck) / math.max(seconds, 0.05)
	end
end

function Band:Hit(
	instrument: string,
	options: { pitch: number?, gain: number?, midi: number?, length: number? }?
)
	local row = Instruments[instrument]
	if row then
		local given = options or {}
		self._pool:Start(row, {
			pitch = given.pitch,
			gain = given.gain,
			midi = if row.pitch then nil else given.midi or 72,
			length = if row.pitch then nil else given.length or 0.3,
		})
	end
end

-- The chord that sounds now or at a beat soon to come, as pitch classes: for whoever plays along.
function Band:Chord(beat: number?): { number }?
	return self:_who():Chord(math.max(0, (beat or self._beat:Exact()) * 4 // 1))
end

function Band:_schedule()
	local beat = self._beat
	local now = beat:Exact() * 4
	-- What is over by more than 30 ms is left out, but the song keeps its place.
	local first = now - 0.25
	local stretch = beat:Stretch()
	local last = now + (if self._audio.Exact then AHEAD else 0) / (Music.STEP * stretch)
	while self._next <= last do
		local step = self._next
		self._next += 1
		local notes = self._music:Step(step) -- also when late: a bar line may change the world
		if self._guest then
			notes = self._guest:Step(step)
		elseif self:_grounded() then
			notes = self._land:Step(step)
		end
		if step >= first then
			local at = beat:At(step / 4)
			for _, note in notes do
				self._pool:Start(Instruments[note.instrument], {
					at = at + (note.late or 0),
					midi = note.midi,
					length = if note.midi then note.length * stretch else nil,
					gain = note.gain,
					keep = SPARE[note.part] or 0,
					part = note.part,
					thin = note.thin or THIN[note.part],
				})
			end
		end
	end
end

function Band:Step(dt: number)
	if self._duck < 1 then
		self._duck = math.min(1, self._duck + self._duckBack * dt)
	end
	local wanted = if self._paused then 0 else 1
	if self._fade ~= wanted then
		self._fade += math.clamp(wanted - self._fade, -dt * 4, dt * 4)
	end
	local volume = self._volume * self._duck * self._fade
	if math.abs(volume - self._shown) > 0.003 or (volume == 0 and self._shown ~= 0) then
		self._shown = volume
		self._audio.Volume("music", volume)
	end
	if self._playing then
		if self._volume > 0 and (not self._paused or self._fade > 0) then
			self:_schedule()
		else -- silent: only keep the place, so it comes back on the grid
			while self._next <= self._beat:Exact() * 4 do
				self._music:Step(self._next)
				if self._guest then
					self._guest:Step(self._next)
				end
				self._next += 1
			end
		end
	end
	if self._ring and self._ring.Done then
		self:_home()
	end
	self._pool:Step()
end

return Band
