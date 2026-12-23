-- Scenes: longer jobs for score.luau, one table of functions. What they do is written there.

local Vector3 = require("@lune/roblox").Vector3

local Loader = require("../../scripts/runtime/Loader")

return function(JOBS, studio, stage, ORDER, band)
	local Voices = stage("Voices")
	local WEIGHTS = { 20, 340, 5800, 100000 }
	local SAYS = {
		"happy",
		"asks",
		"eats",
		"effort",
		"giggle",
		"snore",
		"proud",
		"surprised",
		"sad",
		"purr",
		"yawn",
		"sneeze",
		"squeak",
	}

	local function lines(): { string }
		local list = {}
		for _, world in ORDER do
			for _, line in Loader.get("Content.Lines").ByWorld[world] do
				table.insert(list, line.id)
			end
		end
		return list
	end
	-- One thing said, straight into the pool.
	local function say(room, line: string, what: string, kg: number, options: any?)
		local pool = room.Sound()._pool
		local layers, long = Voices.say(line, what, kg, options)
		for _, layer in layers do
			pool:Start(layer.row, { midi = layer.midi, at = room.Clock() + layer.delay, part = what })
		end
		return long
	end

	-- Every line says she is happy, at four weights.
	function JOBS.voices()
		local room = studio()
		for _, line in lines() do
			for _, kg in WEIGHTS do
				room.Mark(line .. " " .. kg)
				room.Run(say(room, line, "happy", kg) + 0.45)
			end
		end
		room.Write("voices")
	end

	-- Every effect by its name, as far as this PC has its files (public sounds have only a number).
	function JOBS.sounds()
		local room = studio()
		for _, name in room.Sound():Names() do
			room.Mark(name)
			local loop = stage("Sounds")[name][1]
			if loop and loop.loop then
				local handle = room.Sound():Loop(name)
				room.Run(2)
				handle:Stop()
				room.Run(0.5)
			else
				room.Sound():Play(name)
				room.Run(2.6)
			end
		end
		room.Write("sounds")
	end

	-- A sound with its name on it, so judge.py can weigh it against everything else.
	local function named(room)
		local sound, tag = room.Sound(), nil
		for _, pool in { sound._pool, sound._notes } do
			local start = pool.Start
			function pool:Start(row, options)
				options.part = tag
				return start(self, row, options)
			end
		end
		return function(name: string, options: any?)
			tag = name
			if name == "note" then
				sound:Note(options.step, options)
			else
				sound:Play(name, options)
			end
			tag = nil
		end
	end

	-- A flight through all nine worlds, every fourth in fever, with what a good player does: the way it sounds in the game.
	function JOBS.flight(quality)
		local room = studio(tonumber(quality))
		local play = named(room)
		room.Band:World("toon")
		room.Band:Energy(0.1)
		room.Run(4)
		band.roll(room, 5)
		play("bang")
		play("launch")
		local chain = 0
		for index, id in ORDER do
			room.Band:World(id)
			room.Band:Energy(if index % 4 == 0 then 1 else 0.7)
			if index > 1 then
				play("floor")
			end
			band.bang(room, id)
			for beat = 1, 24 do
				chain += 1
				play("note", { step = chain, grid = if index % 4 == 0 then 0.25 else 0.5 })
				if beat % 6 == 3 then
					play("ring")
				elseif beat == 8 then
					play("trick." .. ({
						"bolt",
						"updraft",
						"bubble",
						"comet",
						"copy",
						"lasso",
						"bloom",
						"slam",
						"echo",
					})[index])
				elseif beat == 11 then
					play("cheer", { line = lines()[index * 4 - 3], kg = 20 * 3 ^ index })
				elseif beat == 14 then
					play("miss")
					chain = 0
				elseif beat == 17 then
					play("bump")
				elseif beat == 20 then
					play("ready")
				elseif beat == 22 and index % 4 == 3 then
					play("fever")
				end
				room.Run(0.42)
			end
		end
		room.Band:Hush({ chord = true })
		room.Mark("top")
		play("record")
		room.Run(6)
		room.Band:Energy(0.7)
		play("whoosh")
		band.bang(room, "dive")
		for beat = 1, 24 do
			play("note", { step = beat, grid = 0.5 })
			room.Run(0.5)
		end
		play("parachute")
		room.Band:Section("land")
		room.Mark("land")
		room.Run(2)
		play("bullseye")
		room.Run(6)
		room.Band:Energy(0.1)
		room.Run(4)
		room.Write("flight" .. (if quality then "_q" .. quality else ""))
	end

	-- The air of every place without music; first standing still, then with the wind of a flight.
	function JOBS.air()
		local room = studio()
		room.Band:Volume(0)
		room.Rooms = stage("Rooms").new(room.Audio, room.Band)
		local hours = { { "morning", 9.4 }, { "day", 13 }, { "evening", 16 }, { "night", 22 } }
		room.Band:World("toon")
		for _, hour in hours do
			room.Hour = hour[2]
			room.Mark(hour[1])
			room.Run(14)
		end
		room.Band:Hush({ roll = 0.5 })
		room.Band:Energy(0.7)
		for _, id in ORDER do
			room.Band:World(id)
			room.Band:Bang()
			room.Mark(id)
			room.Run(12)
		end
		room.Band:Hush({ chord = true })
		room.Mark("top")
		room.Run(10)
		room.Band:Bang()
		for _, speed in { 30, 60, 120 } do
			room.Mark("wind " .. speed)
			local y = 0
			room.Run(4, function()
				y -= speed / 60
				room.Camera = Vector3.new(0, y, 0)
			end)
		end
		room.Write("air")
	end

	-- The bare throats, for throats.py.
	function JOBS.throats()
		local room = studio()
		for _, throat in { "nose", "vowel", "pipe", "reed", "sine", "horn" } do
			Voices.Lines._test = { throat, 0, { 0, 2, 4 }, { 1, 1, 2 }, "tock" }
			for _, kg in WEIGHTS do
				room.Mark(throat .. " " .. kg)
				local layers, long = Voices.say("_test", "happy", kg)
				room.Sound()._pool:Start(layers[1].row, { midi = layers[1].midi })
				room.Run(long + 0.4)
			end
		end
		room.Write("throats")
	end

	-- One line says everything, at four weights.
	function JOBS.voice(line)
		local room = studio()
		for _, kg in WEIGHTS do
			for _, what in SAYS do
				room.Mark(what .. " " .. kg)
				room.Run(say(room, line or "staticat", what, kg) + 0.5)
			end
		end
		room.Write("voice_" .. (line or "staticat"))
	end
end
