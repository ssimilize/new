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
			if stage("Jokes")[name] or stage("Awakes")[name] then
				continue -- `score jokes`, `score awakes`
			end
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

	local PITCH = { 1.3, 1.1, 0.92, 0.74 } -- flight/Tricks/Act.luau

	-- The jokes alone (Jokes.luau): the 36 tricks as an adult plays them, what differs for a baby, the twelve finales.
	-- With a number 1 to 4 all of them at that strength.
	function JOBS.jokes(strength)
		local room = studio()
		local sound = room.Sound()
		local k = tonumber(strength)
		local names = {}
		for name in stage("Jokes") do
			table.insert(names, name)
		end
		table.sort(names)
		local function one(name: string, label: string, options: any)
			room.Mark(label)
			sound:Play(name, options)
			room.Run(3)
		end
		for _, name in names do
			local trick = string.sub(name, 1, 6) == "trick."
			local kid = stage("Jokes")[name].baby ~= nil
			if k then
				one(name, name, { pitch = if trick then PITCH[k] else 1, baby = k == 1 })
			else
				one(name, name, { pitch = 1 })
				if kid then
					one(name, name .. "/baby", { pitch = 1, baby = true })
				end
			end
		end
		room.Write("jokes" .. (if k then "_" .. k else ""))
	end

	-- The hero's awakenings (Awakes.luau), each by itself, then as in the film: the rise, and one second later the hit.
	function JOBS.awakes()
		local room = studio()
		local sound = room.Sound()
		local names = {}
		for name in stage("Awakes") do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in names do
			room.Mark(name)
			sound:Play(name, { pitch = 1 })
			room.Run(3)
		end
		room.Write("awakes")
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

	-- One pet for each world, and the finale her friend answers with.
	local CREW = {
		{ "staticat", "strike" },
		{ "bubblin", "bath" },
		{ "pebblet", "disco" },
		{ "mochibun", "cheese" },
		{ "nullkit", "burp" },
		{ "mossbun", "storm" },
		{ "wyrmlet", "popcorn" },
		{ "pengling", "candy" },
		{ "dawnling", "sun" },
	}

	-- A flight through all nine worlds, every fourth in fever, with what a good player does: the way it sounds in the game.
	function JOBS.flight(quality)
		local room = studio(tonumber(quality))
		local play, sound = named(room), room.Sound()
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
					play(
						"trick." .. CREW[index][1],
						{ pitch = PITCH[index % 4 + 1], volume = 0.9, baby = index % 4 == 0 }
					)
				elseif beat == 10 then
					sound:Stop("trick." .. CREW[index][1], 0.12)
					play("finale." .. CREW[index][2], { pitch = 1 })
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

	-- Every trick over the climb of its own world, then the finales, each over another song: can one hear the joke?
	function JOBS.show()
		local room = studio()
		local play, sound = named(room), room.Sound()
		local at: { [string]: { string } } = {}
		for index, id in lines() do -- four for each world
			local world = ORDER[(index + 3) // 4]
			at[world] = at[world] or {}
			table.insert(at[world], "trick." .. id)
		end
		local finales = {}
		for name in stage("Jokes") do
			if string.sub(name, 1, 7) == "finale." then
				table.insert(finales, name)
			end
		end
		table.sort(finales)
		for index, name in finales do
			table.insert(at[ORDER[(index - 1) % #ORDER + 1]], name)
		end
		for _, id in ORDER do
			room.Band:World(id)
			room.Band:Energy(0.7)
			band.bang(room, id)
			room.Run(2)
			for _, name in at[id] do
				room.Mark(name)
				play(name, { pitch = 1, volume = 0.9 })
				room.Run(2.6)
				sound:Stop(name, 0.05)
				room.Run(0.4)
			end
		end
		room.Write("show")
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
