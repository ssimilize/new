--[[
	Score: plays the real Band, Sound and songs on a clock of its own and writes down every voice they start, so render.py can
	make a wav of it. Nothing here knows how music goes: it only presses the buttons the game presses.

		lune run audio/studio/score songs            each song: home, roll, climb, fever, top, dive, landing
		lune run audio/studio/score songs all 1      the same as a weak phone plays them (quality 1)
		lune run audio/studio/score takes toon       eight launches of one song
		lune run audio/studio/score flight           a whole flight through all nine worlds, with stars and rings
		lune run audio/studio/score sounds           every sound of the table, one after the other
		lune run audio/studio/score voices           every line in four weights
		lune run audio/studio/score instruments      one note of each
		lune run audio/studio/score air              the air of every place
	Writes build/score/<name>.json.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local Loader = require("../../scripts/runtime/Loader")
Loader.init(".")

local function stage(name: string)
	return Loader.get("ClientCore.Stage." .. name)
end
local Band, Beat = stage("Band"), stage("Beat")
local Samples, Songs = stage("Samples"), stage("Songs")
local Instruments = stage("Instruments")

local FRAME = 1 / 60

-- No camera here, and without one Where knows no distance: Works then finds nobody near and stays silent.
local Where = stage("Where")
Where.distance = function()
	return 0
end
Where.side = function()
	return nil
end

-- A stage without speakers.
local function studio(quality: number?)
	local clock = 0
	local voices, volumes, marks, rooms, lost = {}, {}, {}, {}, {}
	local audio: any = {
		Exact = true,
		Echo = { Bypass = false },
		Reverb = { Bypass = false },
		Now = function()
			return clock
		end,
		Warm = function() end,
	}
	function audio.Room(row)
		table.insert(rooms, { t = clock, decay = row.decay, wet = row.wet, dull = row.dull })
	end
	function audio.Volume(bus, volume)
		table.insert(volumes, { t = clock, bus = bus, volume = volume })
	end
	function audio.Pool(bus: string, max: number)
		local pool: any = { Thin = false }
		local mine = {}
		local function busy()
			local count = 0
			for i = #mine, 1, -1 do
				if mine[i].ends <= clock then
					table.remove(mine, i)
				else
					count += 1
				end
			end
			return count
		end
		local function start(row, options, gain, shift)
			if max - busy() <= (options.keep or 0) then
				pool.Lost = (pool.Lost or 0) + 1
				local part = options.part or "?"
				if shift == 0 and not options.layer then -- a whole note, not a layer of one
					lost[part] = (lost[part] or 0) + 1
				end
				return nil
			end
			if not row.sample then
				return nil -- a public sound: not on this PC
			end
			local plan = Samples.plan(row, options, gain, shift)
			local voice: any = {
				row = row,
				at = math.max(options.at or clock, clock),
				speed = plan.speed,
				from = plan.from,
				attack = plan.attack,
				length = math.min(plan.length, 600),
				release = plan.release,
				gain = plan.gain,
				dull = options.dull,
				midi = options.midi,
				part = options.part or row.part,
				bus = bus,
				volume = {},
			}
			voice.ends = voice.at + voice.length + voice.release
			voice.player = {}
			table.insert(mine, voice)
			table.insert(voices, voice)
			return voice
		end
		function pool:Max(count)
			max = count
		end
		function pool:Start(row, options)
			local gain = (options.gain or 1) * (row.gain or 1)
			local voice = start(row, options, gain, 0)
			if voice and row.twin and not options.thin then
				start(row, options, gain * row.twin[2], row.twin[1])
			end
			if voice and row.with and not (pool.Thin or options.thin) then
				for _, layer in row.with do
					options.layer = true
					start(layer, options, gain * (layer.gain or 1), 0)
				end
			end
			return voice
		end
		function pool:Cut(voice, seconds)
			if voice.ends <= clock + seconds then
				return
			end
			if voice.at > clock then
				voice.ends, voice.gone = clock, true
				return
			end
			voice.length, voice.release, voice.ends = clock - voice.at, seconds, clock + seconds
		end
		function pool:End(row, seconds)
			for _, voice in table.clone(mine) do
				if voice.row == row then
					pool:Cut(voice, seconds)
				end
			end
		end
		function pool:Silence(seconds)
			for _, voice in table.clone(mine) do
				pool:Cut(voice, seconds)
			end
		end
		function pool:Steal()
			local soonest
			for _, voice in mine do
				if soonest == nil or voice.ends < soonest.ends then
					soonest = voice
				end
			end
			if soonest then
				soonest.length, soonest.release, soonest.ends = math.max(0, clock - soonest.at), 0.003, clock
			end
		end
		function pool:Full()
			return busy() >= max
		end
		function pool:Step()
			local count = busy()
			pool.Most = math.max(pool.Most or 0, count)
			for _, voice in mine do -- what Set of a loop changed since the last frame
				local last = voice.volume[#voice.volume]
				if voice.row.loop and (not last or last[2] ~= voice.gain or last[3] ~= voice.speed) then
					table.insert(voice.volume, { clock, voice.gain, voice.speed })
				end
			end
			return count
		end
		function pool:Count()
			return #mine
		end
		return pool
	end

	local beat = Beat.new(audio.Now)
	local band = Band.new(audio, beat, Songs)
	band:Quality(quality or 3)
	band:Volume(0.55)
	local sound
	local room: any = { Beat = beat, Band = band, Voices = voices, Audio = audio }
	function room.Sound()
		if not sound then
			sound = stage("Sound").new(audio, beat, band, function() end)
			sound:Quality(quality or 3)
		end
		return sound
	end
	function room.Run(seconds: number, each: ((number) -> ())?)
		local till = clock + seconds - 1e-6
		while clock < till do
			clock += FRAME
			beat:Step(FRAME, false)
			band:Step(FRAME)
			if room.Rooms then
				room.Rooms:Step(FRAME, room.Hour or 12, room.Camera)
			end
			if sound then
				sound:Step()
			end
			if each then
				each(clock)
			end
		end
	end
	function room.Bar() -- runs to just before the next bar line
		room.Run(beat:Until(4))
	end
	function room.Mark(name: string)
		table.insert(marks, { t = clock, name = name })
	end
	function room.Clock()
		return clock
	end
	function room.Write(name: string)
		local out, rows, index = {}, {}, {}
		for _, voice in voices do
			if not voice.gone then
				if not index[voice.row] then
					local copy = table.clone(voice.row)
					copy.with, copy.twin = nil, nil
					table.insert(rows, copy)
					index[voice.row] = #rows
				end
				table.insert(out, {
					index[voice.row],
					voice.at,
					voice.speed,
					voice.from,
					voice.attack,
					voice.length,
					voice.release,
					voice.gain,
					voice.dull or 0,
					voice.bus,
					voice.part or "",
					voice.midi or 0,
					if #voice.volume > 1 then voice.volume else {},
				})
			end
		end
		fs.writeDir("build/score")
		fs.writeFile(
			"build/score/" .. name .. ".json",
			serde.encode("json", {
				name = name,
				seconds = clock,
				samples = Samples.List,
				rows = rows,
				voices = out,
				volumes = volumes,
				marks = marks,
				rooms = rooms,
				origin = beat:At(0),
			})
		)
		local missing = {}
		for part, count in lost do
			table.insert(missing, part .. " " .. count)
		end
		print(
			string.format(
				"%-14s %6.1f s %5d voices, most at once %d, left out %d: %s",
				name,
				clock,
				#out,
				band._pool.Most or 0,
				band._pool.Lost or 0,
				table.concat(missing, ", ")
			)
		)
	end
	return room
end

-- What the seesaw and the flight do with the band.
local function roll(room, landings: number)
	room.Mark("roll")
	room.Band:Hush({ roll = 0.12 })
	room.Run(0.8)
	for index = 1, landings do
		room.Band:Hush({ roll = 0.15 + 0.85 * index / landings })
		room.Run(0.7)
	end
end

local function bang(room, name: string)
	room.Band:Bang()
	room.Mark(name)
end

local JOBS: { [string]: (string?) -> () } = {}

local ORDER = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
local DREAMS = { "shrine", "kaiju", "neon", "comic", "temple", "halls", "castle", "toys", "sugar" }

local QUALITY = tonumber(process.args[3])

function JOBS.songs(only)
	for _, id in table.move(DREAMS, 1, #DREAMS, #ORDER + 1, table.clone(ORDER)) do
		if only and only ~= id and only ~= "all" and not (only == "dreams" and table.find(DREAMS, id)) then
			continue
		end
		local room = studio(QUALITY)
		room.Mark("home")
		room.Band:World(id)
		room.Band:Energy(0.1)
		room.Run(32)
		roll(room, 3)
		room.Band:Energy(0.7)
		bang(room, "climb")
		room.Run(32)
		room.Band:Energy(1)
		room.Mark("fever")
		room.Run(16)
		room.Band:Energy(0.7)
		room.Band:Hush({ roll = 0.5 })
		room.Mark("rocket")
		room.Run(2)
		room.Band:Hush({ chord = true })
		room.Mark("top")
		room.Run(6)
		bang(room, "dive")
		room.Run(16)
		room.Band:Section("land")
		room.Mark("land")
		room.Run(8)
		room.Band:Resume()
		room.Band:Energy(0.1)
		room.Mark("home")
		room.Run(6)
		room.Write(id .. (if QUALITY then "_q" .. QUALITY else ""))
	end
end

function JOBS.takes(id)
	local room = studio()
	room.Band:World(id or "toon")
	for take = 1, 8 do
		room.Band:Hush({ roll = 0.6 })
		room.Run(0.6)
		room.Band:Energy(0.7)
		bang(room, "take " .. take)
		room.Run(16)
		room.Band:Resume()
		room.Band:Energy(0.1)
		room.Run(2.2)
	end
	room.Write("takes_" .. (id or "toon"))
end

function JOBS.lift()
	local room = studio()
	room.Band:World("toon")
	room.Band:Energy(0.7)
	roll(room, 3)
	for _, id in ORDER do
		room.Band:World(id)
		bang(room, id)
		room.Run(8)
	end
	room.Write("lift")
end

function JOBS.instruments()
	local room = studio()
	local audio = room.Band._pool
	local names = {}
	for name in Instruments do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local row = Instruments[name]
		room.Mark(name)
		local low = ({ round = true, pluck = true, tuba = true, disco = true, wobble = true, deep = true })[name]
		audio:Start(row, {
			midi = if row.pitch then nil elseif low then 45 else 72,
			length = if row.pitch then nil else 0.4,
		})
		room.Run(3)
	end
	room.Write("instruments")
end

for _, extra in { "audio/studio/scenes", "labs/pitch/score", "labs/heard/score" } do -- more jobs, each file next to what it is for
	if fs.isFile(extra .. ".luau") then
		(require("../../" .. extra) :: any)(JOBS, studio, stage, ORDER, { roll = roll, bang = bang })
	end
end

local job = process.args[1] or "songs"
assert(JOBS[job], "no such job: " .. job)
JOBS[job](process.args[2])
