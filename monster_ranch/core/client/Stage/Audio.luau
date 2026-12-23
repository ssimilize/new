--[[
	Audio: voices and busses, shared by Band and Sound. A voice is AudioPlayer -> AudioFilter -> AudioFader, then a
	bus, then one limiter and the speaker. Notes are started with AudioPlayer:Play(atTime) on the mixer's own clock,
	exact to the sample, whatever the frame rate does; loudness and slides are drawn frame by frame.

		local audio = Audio.new()
		audio.Now()                             the mixer's clock in seconds (never jumps with the frame rate)
		audio.Exact                             false on a client without that clock: notes then start on frames
		audio.Volume(bus, volume)               audio.Warm(url)          loads a file before it is needed
		local pool = audio.Pool("effects", 12)  voices on a bus ("effects" or "music"), at most 12
		pool:Start(row, { at, midi, length, gain, pitch, dull, keep }) -> voice or nil
		                                        row: Instruments.luau; nil when no voice is free or the file is missing
		pool:Step() -> number                   draws envelopes; how many voices still sound
		pool:Cut(voice, seconds)                fades a voice out        pool:Silence(seconds)   all of them
		pool:Max(count)                         changes the maximum
		pool:Full() -> boolean                  pool:Steal()             frees the voice that is over soonest
]]

local SoundService = game:GetService("SoundService")

local Music = require(script.Parent.Music)
local Samples = require(script.Parent.Samples)

local CLICK = 0.012 -- seconds of fade at the end of a slice that is cut
local LOUDEST = 3 -- of an AudioFader

local Audio = {}

local function make(class: string, parent: Instance, props: { [string]: any }?): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props or {} do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function wire(from: Instance, to: Instance): any
	return make("Wire", from, { SourceInstance = from, TargetInstance = to })
end

function Audio.new()
	local root = make("Folder", SoundService, { Name = "Stage" })
	local output = make("AudioDeviceOutput", root)
	local limiter = make("AudioLimiter", root, { MaxLevel = -1 })
	wire(limiter, output)
	local busses: { [string]: any } = {}
	for _, name in { "effects", "music" } do
		busses[name] = make("AudioFader", root, { Name = name })
		wire(busses[name], limiter)
	end
	-- One echo for all: what goes in also goes straight on to the music bus.
	local echo =
		make("AudioEcho", root, { DelayTime = Music.STEP * 3, Feedback = 0.32, WetLevel = -9, DryLevel = 0 })
	wire(echo, busses.music)

	local mixer = SoundService :: any
	local exact = pcall(function()
		return mixer:GetMixerTime() + 0
	end)

	local audio = { Exact = exact, Root = root, Echo = echo }

	function audio.Now(): number
		return if exact then mixer:GetMixerTime() else os.clock()
	end

	function audio.Volume(bus: string, volume: number)
		busses[bus].Volume = volume
	end

	local warm: { [string]: any } = {}
	function audio.Warm(url: string)
		if not warm[url] then
			warm[url] = make("AudioPlayer", root, { Asset = url })
		end
	end

	function audio.Pool(bus: string, max: number)
		local voices: { any } = {}
		local pool = {}

		function pool:Max(count: number)
			max = count
		end

		local function build()
			local voice: any = {
				player = make("AudioPlayer", root),
				filter = make("AudioFilter", root, { Bypass = true }),
				fader = make("AudioFader", root, { Volume = 0 }),
				ends = -math.huge,
				volume = 0,
				bus = busses[bus],
			}
			wire(voice.player, voice.filter)
			wire(voice.filter, voice.fader)
			voice.out = wire(voice.fader, busses[bus])
			table.insert(voices, voice)
			return voice
		end

		-- A silent voice, one that played the same row before if there is one; nil when only `keep` are left.
		local function free(row: any, now: number, keep: number): any
			local best, busy = nil, 0
			for _, voice in voices do
				if voice.ends > now then
					busy += 1
				elseif best == nil or (voice.row == row and best.row ~= row) then
					best = voice
				end
			end
			if max - busy <= keep then
				return nil
			end
			return if best and (best.row == row or #voices >= max) then best else build()
		end

		-- What only changes with the row.
		local function dress(voice: any, row: any, sample: any, dull: number?)
			voice.row = row
			voice.dull = dull
			local player = voice.player
			local url = sample.file or ("rbxassetid://" .. row.id)
			if voice.url ~= url then
				voice.url = url
				player.Asset = url
			end
			local filter = if dull then { "Lowpass12dB", dull } else row.filter
			voice.filter.Bypass = filter == nil
			if filter then
				voice.filter.FilterType = (Enum :: any).AudioFilterType[filter[1]]
				voice.filter.Frequency = filter[2]
				voice.filter.Q = filter[3] or 0.707
			end
			local target = if row.echo and bus == "music" and not echo.Bypass then echo else busses[bus]
			if voice.bus ~= target then
				voice.bus = target
				voice.out.TargetInstance = target
			end
			if sample.count then
				local from, to = Samples.region(sample)
				player.PlaybackRegion = NumberRange.new(0, 60000)
				player.LoopRegion = NumberRange.new(from, to)
			else
				player.PlaybackRegion = NumberRange.new(sample.from or 0, sample.to or 60000)
				player.LoopRegion = NumberRange.new(sample.from or 0, sample.to or 60000)
			end
			player.Looping = sample.count ~= nil or row.loop == true
		end

		local function start(row: any, options: any, gain: number, shift: number): any
			local now = audio.Now()
			local voice = free(row, now, options.keep or 0)
			if not voice then
				return nil
			end
			local player = voice.player
			local sample: any = if row.sample then Samples.List[row.sample] else row
			if voice.row ~= row or voice.dull ~= options.dull then
				dress(voice, row, sample, options.dull)
			end
			if not player.IsReady then
				return nil -- not loaded, or never will be: silence, no error
			end

			local speed = (options.pitch or 1) * 2 ^ (shift / 12)
			if options.midi then
				speed *= Samples.speed(sample, Music.hz(options.midi + (row.semis or 0)))
			else
				speed *= row.pitch or 1
			end
			local at = math.max(options.at or now, now)
			local attack, release = row.attack or 0, math.max(row.release or 0, CLICK)
			local length = options.length or row.long or math.huge
			local from = sample.from or 0
			if sample.count then
				from = Samples.region(sample)
				length = if length == math.huge then 1 else length
			elseif not row.loop then
				local natural = ((sample.to or player.TimeLength) - from) / speed
				if length + release >= natural then
					release = CLICK
					length = math.max(0, natural - CLICK)
				end
			end

			voice.at, voice.attack, voice.length, voice.release = at, attack, length, release
			voice.ends = at + length + release
			voice.gain, voice.speed, voice.slide = math.min(gain, LOUDEST), speed, row.slide
			-- Before it starts nobody hears the fader: a note without attack is at its loudness already.
			voice.volume = if attack > 0 then 0 else voice.gain
			voice.fader.Volume = voice.volume
			player.PlaybackSpeed = if voice.slide then speed * 2 ^ (voice.slide[1] / 12) else speed
			player.TimePosition = from
			if exact then
				player:Play(at)
				if voice.ends < math.huge then
					player:Stop(voice.ends)
				end
			else
				player:Play()
			end
			return voice
		end

		function pool:Start(row: any, options: any): any
			local gain = (options.gain or 1) * (row.gain or 1)
			local voice = start(row, options, gain, 0)
			if voice and row.twin then
				start(row, options, gain * row.twin[2], row.twin[1])
			end
			return voice
		end

		function pool:Cut(voice: any, seconds: number)
			local now = audio.Now()
			if voice.ends <= now + seconds then
				return
			end
			if voice.at > now then -- it was only planned
				voice.ends = now
				voice.player:Stop()
				return
			end
			voice.length = now - voice.at
			voice.release = seconds
			voice.ends = now + seconds
			if exact then
				voice.player:Stop(voice.ends)
			end
		end

		function pool:Silence(seconds: number)
			for _, voice in voices do
				pool:Cut(voice, seconds)
			end
		end

		-- Frees the voice that is over soonest, for something more important.
		function pool:Steal()
			local soonest
			for _, voice in voices do
				if voice.ends < math.huge and (soonest == nil or voice.ends < soonest.ends) then
					soonest = voice
				end
			end
			if soonest then
				soonest.player:Stop()
				soonest.ends = -math.huge
			end
		end

		function pool:Full(): boolean
			local now, busy = audio.Now(), 0
			for _, voice in voices do
				busy += if voice.ends > now then 1 else 0
			end
			return busy >= max
		end

		-- One frame of a voice: loudness and slide.
		local function draw(voice: any, t: number)
			local level = 1
			if t < voice.attack then
				level = t / voice.attack
			end
			if t > voice.length then
				level = math.max(0, math.min(level, 1 - (t - voice.length) / voice.release))
			end
			local volume = voice.gain * level
			if math.abs(volume - voice.volume) > 0.002 then
				voice.volume = volume
				voice.fader.Volume = volume
			end
			local slide = voice.slide
			if slide then
				local left = math.max(0, 1 - t / slide[2])
				voice.player.PlaybackSpeed = voice.speed * 2 ^ (slide[1] * left / 12)
				if left == 0 then
					voice.slide = nil
				end
			end
		end

		function pool:Step(): number
			local now = audio.Now()
			local sounding = 0
			for _, voice in voices do
				if voice.ends > now then
					sounding += 1
					if now >= voice.at then
						draw(voice, now - voice.at)
					end
				elseif not exact and voice.at then
					voice.at = nil
					voice.player:Stop()
				end
			end
			return sounding
		end

		function pool:Count(): number
			return #voices
		end

		return pool
	end

	return audio
end

return Audio
