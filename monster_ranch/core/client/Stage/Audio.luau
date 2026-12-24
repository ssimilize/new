--[[
	Audio: voices and busses, shared by Band and Sound. A voice is AudioPlayer -> AudioFilter -> AudioFader, then a
	bus, then one limiter and the speaker. Notes are started with AudioPlayer:Play(atTime) on the mixer's own clock,
	exact to the sample, whatever the frame rate does; loudness and slides are drawn frame by frame.

		local audio = Audio.new()
		audio.Now()                             the mixer's clock in seconds (never jumps with the frame rate)
		audio.Exact                             false on a client without that clock: notes then start on frames
		audio.Volume(bus, volume)               audio.Warm(url)          loads a file before it is needed
		local pool = audio.Pool("effects", 12)  voices on a bus ("effects" or "music"), at most 12
		pool:Start(row, { at, midi, length, gain, pitch, dull, keep, thin }) -> voice or nil
		                                        row: Instruments.luau; nil when no voice is free or the file is missing;
		                                        keep: voices it leaves free; thin: without `with` and `twin`
		                                        side: where it comes from (Where.side); one of a few places that are always there, so a
		                                        direction costs nothing for each voice. What has none is in the middle
		pool:Step() -> number                   draws envelopes; how many voices still sound
		pool:Cut(voice, seconds)                fades a voice out        pool:Silence(seconds)   all of them
		pool:End(row, seconds)                  every voice that plays this row
		pool:Max(count)                         changes the maximum
		pool:Full() -> boolean                  pool:Steal()             frees the voice that is over soonest
		audio.Room({ decay, wet, dull })        the room both busses stand in: seconds, dB, Hz (Rooms.luau)
]]

local SoundService = game:GetService("SoundService")

local Music = require(script.Parent.Music)
local Samples = require(script.Parent.Samples)

-- What arrives at the left and the right ear, and how dull: behind her own head one hears less of the high tones.
local SIDES: { [string]: { number } } = {
	left = { 1.25, 0.28 },
	halfleft = { 1.15, 0.66 },
	halfright = { 0.66, 1.15 },
	right = { 0.28, 1.25 },
	behind = { 0.8, 0.8, 2300 },
	behindleft = { 1.05, 0.35, 2300 },
	behindright = { 0.35, 1.05, 2300 },
}

local FADER = 3 -- the most an AudioFader does; the player does the rest

local Audio = {}

local function make(class: string, parent: Instance, props: { [string]: any }?): any
	local instance = Instance.new(class :: any) :: any
	for key, value in props or {} do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function wire(from: Instance, to: Instance, pin: string?): any
	return make("Wire", from, { SourceInstance = from, TargetInstance = to, TargetName = pin or "Input" })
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
	-- One room for both. The dry sound goes past it, and nothing low goes in.
	local room = make("AudioReverb", root, {
		DryLevel = -80,
		WetLevel = -16,
		DecayTime = 1,
		LowShelfFrequency = 300,
		LowShelfGain = -30,
		HighCutFrequency = 6000,
	})
	wire(room, limiter)
	for _, name in { "effects", "music" } do
		wire(busses[name], room)
	end
	-- One echo for all: what goes in also goes straight on to the music bus.
	local echo =
		make("AudioEcho", root, { DelayTime = Music.STEP * 3, Feedback = 0.32, WetLevel = -9, DryLevel = 0 })
	wire(echo, busses.music)

	-- The sides: a voice goes into one of them instead of into the bus. A client without the mixer has a middle only.
	local sides: { [string]: any } = {}
	local pins: { [string]: any } = {}
	pcall(function()
		local both = make("AudioChannelMixer", root, { Layout = (Enum :: any).AudioChannelLayout.Stereo })
		wire(both, busses.effects)
		for name, row in SIDES do
			local into = if row[3]
				then make(
					"AudioFilter",
					root,
					{ FilterType = (Enum :: any).AudioFilterType.Lowpass12dB, Frequency = row[3] }
				)
				else make("AudioFader", root)
			for index, pin in { "Left", "Right" } do
				local ear = make("AudioFader", root, { Volume = row[index] })
				wire(into, ear)
				pins[name] = wire(ear, both, pin)
			end
			into.Name = name
			sides[name] = into
		end
	end)

	local mixer = SoundService :: any
	local exact = pcall(function()
		return mixer:GetMixerTime() + 0
	end)

	local audio = { Exact = exact, Root = root, Echo = echo, Reverb = room }

	function audio.Room(row: { decay: number, wet: number, dull: number })
		room.DecayTime = row.decay
		room.WetLevel = row.wet
		room.HighCutFrequency = row.dull
	end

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
		local pool = { Thin = false } -- true: only the first layer of an instrument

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

		-- One frame of a voice: loudness, pitch and mouth, `t` seconds after its start.
		local function draw(voice: any, t: number)
			local row = voice.row
			local volume = voice.gain * Samples.level(row, voice, t) / voice.boost
			if math.abs(volume - voice.volume) > 0.002 then
				voice.volume = volume
				voice.fader.Volume = volume
			end
			if voice.moves then
				local speed = voice.speed * 2 ^ (Samples.bent(row, t) / 12)
				if speed ~= voice.drawn then
					voice.drawn = speed
					voice.player.PlaybackSpeed = speed
				end
			elseif t == 0 then
				voice.drawn = voice.speed
				voice.player.PlaybackSpeed = voice.speed
			end
			if row.mouth and voice.dull == nil then
				voice.filter.Frequency = Samples.along(row.mouth, t)
			end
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
				voice.out.TargetInstance = voice.side or target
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
			local side = if bus == "effects" and options.side then sides[options.side] else nil
			if side and pins[options.side].Connected == false then
				side = nil -- better in the middle than not at all
			end
			if voice.side ~= side then
				voice.side = side
				voice.out.TargetInstance = side or voice.bus
			end
			local player = voice.player
			local sample: any = if row.sample then Samples.List[row.sample] else row
			if voice.row ~= row or voice.dull ~= options.dull then
				dress(voice, row, sample, options.dull)
			end
			if not player.IsReady then
				return nil -- not loaded, or never will be: silence, no error
			end

			local plan = Samples.plan(row, options, gain, shift, player.TimeLength)
			local at = math.max(options.at or now, now)
			voice.at, voice.ends = at, at + plan.length + plan.release
			voice.attack, voice.length, voice.release = plan.attack, plan.length, plan.release
			voice.gain, voice.speed = plan.gain, plan.speed
			voice.moves = row.slide or row.bend or row.vibrato
			player.Volume = math.max(1, plan.gain / FADER)
			voice.boost = player.Volume
			-- Before it starts nobody hears the fader: it already stands where the note begins.
			voice.volume = -1
			draw(voice, 0)
			player.TimePosition = plan.from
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
			if voice and row.twin and not options.thin then
				start(row, options, gain * row.twin[2], row.twin[1])
			end
			if voice and row.with and not (pool.Thin or options.thin) then
				for _, layer in row.with do
					start(layer, options, gain * (layer.gain or 1), 0)
				end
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

		function pool:End(row: any, seconds: number)
			for _, voice in voices do
				if voice.row == row then
					pool:Cut(voice, seconds)
				end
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
