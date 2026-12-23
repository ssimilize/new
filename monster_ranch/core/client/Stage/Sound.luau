--[[
	Sound: plays the effects of Sounds.luau, at most 12 voices at once (8 on quality 1). A sound that is missing or
	did not load is silent, never an error.

		sound:Play("land", { at = part, pitch = 0.6, volume = 1, delay = 0 })
		                             at: Vector3, CFrame, part or attachment: farther is softer and duller
		sound:Note(step, { volume, grid }) -> midi, seconds until it sounds
		                             a tick at once, and note `step` of the running scale on the next eighth of the
		                             music (grid 0.5 beats; 0.25 = sixteenth)
		sound:Loop("wind", { volume, pitch }) -> { Set(self, volume, pitch?), Stop(self, seconds?) }
		sound:Names() -> { string }
]]

local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Instruments = require(script.Parent.Instruments)
local Music = require(script.Parent.Music)
local Samples = require(script.Parent.Samples)
local Sounds = require(script.Parent.Sounds)
local Where = require(script.Parent.Where)

local VOICES = { 8, 12, 12 } -- by quality
local AGAIN = 0.03 -- the same sound sooner than this is the same sound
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
		_rng = Rng.new(),
		_last = {}, -- [name] = { at, vary, pick }
		_shy = VOICES[2] // 4, -- voices that small sounds leave free for big ones
	}, Sound)
end

function Sound:Quality(quality: number)
	self._pool:Max(VOICES[quality])
	self._shy = VOICES[quality] // 4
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
		for _, list in { sound, sound.pick or {} } do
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

	local gain, dull = given.volume or 1, nil
	if given.at then
		local away = Where.distance(given.at) / (sound.far or 40)
		gain /= 1 + away * away
		if gain < 0.02 then
			return
		end
		if away > 1 then
			dull = math.clamp(9000 / away, 400, 9000)
		end
	end

	-- Never the same pitch twice in a row: at least a fifth of the range away from the last one.
	local vary = self._rng:Float(-1, 1)
	if math.abs(vary - last.vary) < 0.4 then
		vary += if last.vary > 0 then -0.8 else 0.8
	end
	last.vary = vary
	local pitch = (given.pitch or 1) * (1 + vary * (sound.vary or 0.04))

	local pool = self._pool
	local function start(layer: any)
		local note = {
			at = now + (given.delay or 0) + (layer.delay or 0),
			midi = layer.midi,
			gain = gain,
			pitch = pitch,
			dull = dull,
			keep = if sound.big then 0 else self._shy,
		}
		if not pool:Start(layer, note) and sound.big and pool:Full() then
			pool:Steal()
			pool:Start(layer, note)
		end
	end
	for _, layer in ipairs(sound) do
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

function Sound:Note(step: number, options: any?): (number, number)
	local given = options or {}
	local grid = given.grid or 0.5
	local volume = given.volume or 1
	local midi = Music.ladder(step)
	self:Play("tick", { volume = volume })
	local beat = self._beat
	local at = beat:At(math.ceil((beat:Exact() - LATE) / grid) * grid)
	self._pool:Start(Instruments.bell, { at = at, midi = midi, gain = 0.75 * volume, length = 0.4 })
	if step % 5 == 0 then -- every fifth one shines
		self._pool:Start(
			Instruments.glock,
			{ at = at, midi = midi, gain = 0.5 * volume, length = 0.4, keep = 1 }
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
	return self._pool:Step() > 0
end

return Sound
