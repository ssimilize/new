--[[
	Sound: plays the effects of Sounds.luau, at most 12 voices at once (8 on quality 1), and caught stars on 8 of their own
	(5), so that a long chain never silences a ring, a bump or a pet. A sound that is missing or
	did not load is silent, never an error. Whatever has a note is moved into the key of the song that plays, and stays on
	the five tones that fit every chord; only noises vary by chance.

		sound:Play("land", { at = part, pitch = 0.6, volume = 1, delay = 0 })
		                             at: Vector3, CFrame, part or attachment: farther is softer and duller;
		                             line, kg: who does it. Then she says it in her own voice (Voices.luau)
		                             baby: true for a sound that ends in another way for a baby
		                             body, was, other 0..3, stuff, count, force ...: for the sounds of Sizes.luau
		sound:Stop("trick.staticat", 0.15)   fades out what still sounds, or waits, of it
		sound:Voice("staticat", "asks", { kg, at, volume, delay }) -> seconds
		                             happy asks eats effort giggle snore proud surprised sad purr yawn sneeze squeak:
		                             in the key of the song, happy, asks and proud also on its beat
		sound:Note(step, { volume, grid }) -> midi, seconds until it sounds
		                             a tick at once, and note `step` of the running scale on the next eighth of the
		                             music (grid 0.5 beats; 0.25 = sixteenth); from the fifth on in two voices, from
		                             the tenth on as a chord
		sound:Loop("wind", { volume, pitch }) -> { Set(self, volume, pitch?), Stop(self, seconds?) }
		sound:Names() -> { string }
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Instruments = require(script.Parent.Instruments)
local Music = require(script.Parent.Music)
local Samples = require(script.Parent.Samples)
local Sounds = require(script.Parent.Sounds)
local Voices = require(script.Parent.Voices)
local Where = require(script.Parent.Where)

local VOICES = { 8, 12, 12 } -- by quality
local NOTES = { 5, 8, 10 }
local AGAIN = 0.03 -- the same sound sooner than this is the same sound
local TALKERS = { 2, 3, 4 } -- pets that may speak at once, by quality
local STRANGER = "budling" -- whose voice it is when nobody says
local WORDS = {
	"body",
	"was",
	"other",
	"stuff",
	"soft",
	"count",
	"line",
	"loser",
	"land",
	"place",
	"answer",
	"note",
	"first",
	"power",
	"slid",
	"over",
	"kind",
} -- what makes them differ
local KEPT = 240 -- made sounds that are remembered
local LATE = 0.1 -- beats a note may be behind the grid and still count as on it

local Sound = {}
Sound.__index = Sound

function Sound.new(audio: any, beat: any, band: any, wake: () -> ())
	return setmetatable({
		_audio = audio,
		_beat = beat,
		_band = band,
		_wake = wake, -- starts the step job while something sounds
		_pool = audio.Pool("effects", VOICES[2]),
		_notes = audio.Pool("effects", NOTES[2]),
		_rng = Rng.new(),
		_last = {}, -- [name] = { at, vary, pick }
		_shy = VOICES[2] // 4, -- voices that small sounds leave free for big ones
		_talk = {}, -- when each of those who speak is done
		_talkers = TALKERS[2],
		_rows = {}, -- what Sizes.luau made, by what it was made for
		_kept = 0,
	}, Sound)
end

function Sound:Quality(quality: number)
	self._pool:Max(VOICES[quality])
	self._shy = VOICES[quality] // 4
	self._notes:Max(NOTES[quality])
	self._talkers = TALKERS[quality]
end

-- How far a tune moves for a pitch: a fourth, a fifth or an octave, so all of its notes stay in the key.
local function tuneful(steps: number): number
	local best = 0
	for _, far in { -12, -7, -5, 5, 7, 12 } do
		if math.abs(far - steps) < math.abs(best - steps) then
			best = far
		end
	end
	return best
end

-- What has to be loaded before the first use, the built-in files first.
function Sound:Files(): { string }
	local files, seen = {}, {}
	local function add(url: string)
		if not seen[url] then
			seen[url] = true
			table.insert(files, url)
		end
	end
	for _, sample in Samples.List do
		add(sample.file)
	end
	for _, sound in Sounds do
		for _, list in { sound, sound.pick or {}, sound.baby or {} } do
			for _, layer in ipairs(list) do
				if layer.id then
					add("rbxassetid://" .. layer.id)
				end
			end
		end
	end
	return files
end

function Sound:Names(): { string }
	local names = {}
	for name in Sounds do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

-- From which side, for what does not come from the player herself.
local function sideOf(at: any): string?
	return if at then Where.side(at) else nil
end

-- A place in the world: how loud, how dull; nil when too far away to be heard.
local function away(at: any, far: number, gain: number): (number?, number?, number)
	if not at then
		return gain, nil, 0
	end
	local studs = Where.distance(at)
	local share = studs / far
	gain /= 1 + share * share
	if gain < 0.02 then
		return nil, nil, studs
	end
	return gain, if share > 1 then math.clamp(9000 / share, 400, 9000) else nil, studs
end

function Sound:Voice(line: string, what: string, options: any?): number
	local given = options or {}
	local kg = if given.body then Voices.KG[given.body + 1] else given.kg or 100
	local u = Voices.size(kg)
	local gain, dull, studs = away(given.at, 40 + 160 * u, given.volume or 1)
	local now = self._audio.Now()
	local talk = self._talk
	for index = #talk, 1, -1 do
		if talk[index].ends <= now then
			table.remove(talk, index)
		end
	end
	if not gain or #talk >= self._talkers then
		return 0
	end
	for _, one in talk do -- she finishes what she says
		if one.line == line and now < one.starts + 0.25 then
			return 0
		end
	end
	local start = now + (given.delay or 0)
	local band = self._band
	local layers, seconds = Voices.say(line, what, kg, {
		key = band:Key(),
		phase = (self._beat:Exact() * 4 + (given.delay or 0) / Music.STEP) % 1,
		near = if given.at and not given.body then 1.4 - studs / (15 + 40 * u) else 0,
		stuff = given.stuff,
		take = given.take or self._rng:Int(1, 3),
	})
	if #layers == 0 then
		return 0
	end
	local side = sideOf(given.at)
	table.insert(talk, { line = line, starts = start, ends = start + seconds })
	for index, layer in layers do
		self._pool:Start(layer.row, {
			at = start + layer.delay,
			midi = layer.midi,
			gain = gain,
			dull = dull,
			side = side,
			keep = self._shy + (if index > 1 then 1 else 0),
		})
	end
	self._wake()
	return seconds
end

function Sound:Play(name: string, options: any?)
	local sound = Sounds[name]
	if not sound then
		return
	end
	local given = options or {}
	local now = self._audio.Now()
	local last = self._last[name]
	if not last then
		last = { at = -math.huge, vary = 0, pick = 0 }
		self._last[name] = last
	end
	if now - last.at < AGAIN and not given.delay then
		return
	end
	last.at = now
	if sound.make then -- its layers depend on a body: Sizes.luau
		last.take = given.take
			or (if last.take then (last.take + self._rng:Int(0, 1)) % 3 + 1 else self._rng:Int(1, 3))
		if given.at and not given.studs then -- how far it is belongs to a gong as much as how large
			given = table.clone(given)
			given.studs = Where.distance(given.at)
		end
		sound = self:_made(name, sound, given, last.take)
		for _, word in sound.says or {} do
			if word.line then
				self:Voice(word.line, word.what, {
					body = word.body,
					stuff = word.stuff,
					at = given.at,
					volume = (given.volume or 1) * word.volume,
					delay = (given.delay or 0) + word.delay,
				})
			end
		end
	end

	if sound.lands and select(2, self._band:Where()) == "dive" then
		self._band:Section("land") -- the song knows that the ground is near
	end
	local says = if sound.layers then nil else sound.says
	if says and (says.alone or self._rng:Float(0, 1) < says.often) then
		-- Without a line the pitch tells how big she is: the critters' own rule turned round.
		self:Voice(given.line or STRANGER, says[1], {
			kg = given.kg or 100 * (given.pitch or 1) ^ -6,
			at = given.at,
			delay = given.delay,
			volume = (given.volume or 1) * says[2],
		})
	end
	local gain, dull = away(given.at, sound.far or 40, given.volume or 1)
	if not gain then
		return
	end

	-- Never the same pitch twice in a row: at least a fifth of the range away from the last one.
	local vary = self._rng:Float(-1, 1)
	if math.abs(vary - last.vary) < 0.4 then
		vary += if last.vary > 0 then -0.8 else 0.8
	end
	last.vary = vary
	local pitch = (given.pitch or 1) * (1 + vary * (sound.vary or 0.04))
	local key = self._band:Key()
	local steps = 12 * math.log(given.pitch or 1, 2)

	local layers: any = if sound.layers
		then sound.layers
		elseif given.baby and sound.baby then sound.baby
		else sound
	local pool = self._pool
	local side = sideOf(given.at)
	local function start(layer: any)
		local note = {
			at = now + (given.delay or 0) + (layer.delay or 0),
			midi = layer.midi and (if layer.sung
				then layer.midi + key + tuneful(steps)
				elseif math.abs(steps) < 0.3 then layer.midi + key
				else Music.tone(layer.midi + steps, key)),
			length = if layer.loop then 1 else nil, -- a loop belongs to Sound:Loop; here it is only shown
			gain = gain * (if layer.id then 1 else layers.loud or sound.loud or 1),
			pitch = if layer.midi then 1 else pitch,
			dull = dull,
			side = side,
			keep = if sound.big then 0 else self._shy,
		}
		if not pool:Start(layer, note) and sound.big and pool:Full() then
			pool:Steal()
			pool:Start(layer, note)
		end
	end
	for _, layer in ipairs(layers) do
		start(layer)
	end
	if sound.pick then
		local index = if last.pick == 0
			then self._rng:Int(1, #sound.pick)
			else (last.pick + self._rng:Int(0, #sound.pick - 2)) % #sound.pick + 1
		last.pick = index
		start(sound.pick[index])
	end
	if sound.duck then
		self._band:Duck(sound.duck[1], sound.duck[2])
	end
	self._wake()
end

-- The layers of a sound that depends on a body. The same body makes the same rows, so a voice need not be dressed again.
function Sound:_made(name: string, sound: any, given: any, take: number): any
	local parts = { name, take }
	for index, word in WORDS do
		parts[index + 2] = tostring(given[word])
	end
	table.insert(parts, math.round((given.force or 0) * 4))
	table.insert(
		parts,
		if name == "hill.gong" or name == "cap.up"
			then (if (given.studs or 0) < 350 then 1 elseif given.studs < 1300 then 2 else 3)
			else 0
	)
	local key = table.concat(parts, " ")
	local made = self._rows[key]
	if not made then
		if self._kept >= KEPT then
			table.clear(self._rows)
			self._kept = 0
		end
		made = sound.make(given, take)
		self._rows[key] = made
		self._kept += 1
	end
	return made
end

-- What still sounds or waits of a sound goes, with a fade.
function Sound:Stop(name: string, seconds: number?)
	local sound = Sounds[name] or {}
	for key, made in self._rows do
		if sound.make and string.sub(key, 1, #name + 1) == name .. " " then
			for _, layer in made.layers do
				self._pool:End(layer, seconds or 0.15)
			end
		end
	end
	for _, list in { sound, sound.pick or {}, sound.baby or {} } do
		for _, layer in ipairs(list) do
			self._pool:End(layer, seconds or 0.15)
		end
	end
end

function Sound:Note(step: number, options: any?): (number, number)
	local given = options or {}
	local grid = given.grid or 0.5
	local volume = given.volume or 1
	local band, beat = self._band, self._beat
	local midi = Music.ladder(step, band:Key())
	self:Play("tick", { volume = volume })
	local when = math.ceil((beat:Exact() - LATE) / grid) * grid
	local at = beat:At(when)
	local pool = self._notes
	local instrument = Instruments[band:Catch()]
	local note = { at = at, midi = midi, gain = 0.75 * volume, length = 0.3, thin = step >= 5 }
	if not pool:Start(instrument, note) and pool:Full() then
		pool:Steal()
		pool:Start(instrument, note)
	end
	local chord = if step >= 5 then band:Chord(when) else nil
	if chord then -- a chain is not alone any more
		local below = Music.near(chord, midi - 2, "down")
		pool:Start(
			instrument,
			{ at = at, midi = below, gain = 0.42 * volume, length = 0.3, keep = 2, thin = true }
		)
		if step >= 10 then
			below = Music.near(chord, below - 2, "down")
			pool:Start(
				instrument,
				{ at = at, midi = below, gain = 0.36 * volume, length = 0.3, keep = 3, thin = true }
			)
		end
	end
	if step % 5 == 0 then -- every fifth one shines
		pool:Start(
			Instruments.glock,
			{ at = at, midi = midi + 12, gain = 0.4 * volume, length = 0.4, keep = 1 }
		)
	end
	self._wake()
	return midi, math.max(0, at - self._audio.Now())
end

function Sound:Loop(name: string, options: any?)
	local given = options or {}
	local handle: any = {}
	local layer = Sounds[name] and Sounds[name][1]
	local voice = layer
		and layer.loop
		and self._pool:Start(layer, { gain = given.volume, pitch = given.pitch })
	if voice then
		self._wake()
	end
	function handle.Set(_, volume: number, pitch: number?)
		if voice then
			voice.gain = math.min(volume * layer.gain, 3)
			local speed = (pitch or 1) * layer.pitch
			if math.abs(speed - voice.speed) > 0.005 then
				voice.speed = speed
				voice.player.PlaybackSpeed = speed
			end
		end
	end
	function handle.Stop(_, seconds: number?)
		if voice then
			self._pool:Cut(voice, seconds or 0.3)
			voice = nil
		end
	end
	handle.Destroy = handle.Stop
	return handle
end

-- Draws what sounds; false when it is quiet.
function Sound:Step(): boolean
	local notes = self._notes:Step()
	return self._pool:Step() + notes > 0
end

return Sound
