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
			if stage("Jokes")[name] or stage("Awakes")[name] or stage("Sounds")[name].make then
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

	-- The sounds that depend on a body (Sizes.luau, Wilds.luau): every size and stuff, no voices. The label is the place on
	-- the shelf (SizesShelf.luau); `takes`: the second and third way of each, as <place>~2.
	local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }
	function JOBS.sizes(takes)
		local room = studio()
		local sound = room.Sound()
		local rows = stage("Sounds")
		local function one(name: string, options: any, seconds: number?)
			for take = if takes then 2 else 1, if takes then 3 else 1 do
				local place = rows[name].make(options, take).place
				room.Mark(place .. (if takes then "~" .. take else ""))
				local given = table.clone(options)
				given.take = take
				sound:Play(name, given)
				room.Run(seconds or 2.8)
			end
		end
		local function each(name: string, options: any)
			one(name, options)
			for _, stuff in STUFFS do
				local more = table.clone(options)
				more.stuff = stuff
				one(name, more)
			end
		end
		for body = 0, 3 do
			each("step", { body = body })
			each("drop", { body = body, force = 1 })
			if body > 0 then
				each("size", { body = body, was = body - 1 })
			end
			if body < 3 then
				each("size", { body = body, was = body + 1 })
			end
			one("ring.pick", { body = body })
			for other = 0, body do
				one("clash", { body = body, other = other })
			end
		end
		one("size.no", { body = 1 })
		one("lights", { count = 3 })
		one("lights", { count = 0, was = 3 })
		for count = 1, 3 do
			one("ring.star", { count = count })
		end
		for _, name in
			{ "ring.bow", "ring.sit", "ring.win", "ring.lose", "ring.swap", "hold.back", "hold.keep" }
		do
			one(name, { body = 1 })
		end
		room.Write(if takes then "sizes_takes" else "sizes")
	end

	-- The song of a land on the ground: one phrase for each body by day, one at night, one in each kind of dream.
	function JOBS.ground(id)
		local room = studio()
		room.Band:World(id or "toon")
		local function phrase(name: string, options: any)
			room.Band:Ground(nil)
			room.Band:Ground(options)
			room.Mark(name)
			room.Run(17)
		end
		for index, name in { "kitten", "horse", "house", "hill" } do
			phrase(name, { body = index - 1, night = false, dream = false })
		end
		phrase("night", { body = 1, night = true, dream = false })
		phrase("home", { body = 1, night = false, home = true, dream = false })
		phrase("home night", { body = 1, night = true, home = true, dream = false })
		for _, dream in { "a", "b", "c" } do
			phrase("dream " .. dream, { body = 1, night = false, dream = dream })
		end
		-- The first eight phrases of a walk by day and by night, without the silence between them.
		for _, night in { false, true } do
			room.Band:Ground(nil)
			room.Band:Ground({ body = 1, night = night, home = false, dream = false })
			for index = 1, 8 do
				room.Mark((if night then "walk night " else "walk day ") .. index)
				room.Run(18)
				room.Band._land._next = 0
			end
		end
		room.Write("ground_" .. (id or "toon"))
	end

	-- What is new for the owner's ears, beside the songs (hear.py): one monster in four sizes, three times; a giant and its call.
	function JOBS.hear()
		local room = studio()
		local sound = room.Sound()
		for _, line in { "staticat", "jellow", "pebblet" } do
			room.Mark("grow/" .. line)
			for body = 0, 3 do
				say(room, line, "growl", 0, { body = body, take = 1 })
				room.Run(1.35)
			end
			room.Run(0.4)
		end
		room.Mark("giant")
		sound:Play("call", { land = "toon", count = 3 })
		room.Run(2.6)
		sound:Play("hill.gong", { studs = 0 })
		room.Run(5)
		sound:Play("giant.look", {})
		room.Run(1.5)
		sound:Play("giant.stand", {})
		room.Run(3.6)
		room.Write("hear")
	end

	-- The ten most important sounds of the open world, for the owner's page (open.py). Marks: card/button, or card/button@side.
	function JOBS.ten()
		local room = studio()
		local sound = room.Sound()
		local clash = function(body, other, stuff, soft, line, loser)
			sound:Play(
				"clash",
				{ body = body, other = other, stuff = stuff, soft = soft, line = line, loser = loser }
			)
		end
		local function after(seconds: number, name: string, options: any)
			sound:Play(name, options)
			room.Run(seconds)
		end
		-- Four riddles: who comes there, how large, made of what, from where, in which mood?
		local function comes(label: string, line: string, body: number, stuff: string, what: string)
			room.Mark("eyes/" .. label)
			room.Run(0.3)
			for step = 1, 4 do
				after(
					({ 0.24, 0.36, 0.62, 1.1 })[body + 1],
					"step",
					{ body = body, stuff = stuff, volume = 0.7 + step * 0.15 }
				)
			end
			sound:Voice(line, what, { body = body, stuff = stuff })
			room.Run(2.6)
		end
		comes("One@behind", "jellow", 2, "jelly", "happy")
		comes("Two@left", "tinselkit", 0, "foil", "giggle")
		comes("Three@behindright", "pebblet", 3, "clay", "yawn")
		comes("Four@right", "mochibun", 1, "plush", "sad")

		room.Mark("size/Larger")
		for body = 1, 3 do
			after(1.6, "size", { body = body, was = body - 1, line = "staticat" })
		end
		room.Mark("size/Smaller")
		for body = 2, 0, -1 do
			after(1.4, "size", { body = body, was = body + 1, line = "staticat" })
		end
		room.Mark("size/No light left")
		after(1.4, "size.no", { body = 1 })
		room.Mark("size/One light after another")
		for count = 1, 9 do
			after(if count == 9 then 2.4 else 0.42, "lights", { count = count, was = count - 1 })
		end

		for body, name in { "Kitten", "Horse", "House", "Hill" } do
			room.Mark("step/" .. name)
			for _, stuff in { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" } do
				after(0.3 + 0.12 * body, "step", { body = body - 1, stuff = stuff })
			end
			room.Run(1)
		end

		for _, one in { { "Staticat", "staticat" }, { "Mudpuff", "mudpuff" }, { "Mochibun", "mochibun" } } do
			room.Mark("growl/" .. one[1])
			for body = 0, 3 do
				sound:Voice(one[2], "growl", { body = body })
				room.Run(1.7)
			end
		end

		room.Mark("clash/The larger one wins")
		clash(2, 1, "clay", "jelly", "pebblet", "jellow")
		room.Run(2.4)
		clash(3, 2, "ink", "foil", "staticat", "brassling")
		room.Run(3)
		room.Mark("clash/A kitten tickles a hill")
		clash(0, 3, "plush", "clay", "mochibun", "pebblet")
		room.Run(3.6)
		room.Mark("clash/Both the same")
		clash(2, 2, "ink", "jelly", "staticat", "jellow")
		room.Run(2.6)

		room.Band:World("toon")
		room.Band:Energy(0.4)
		room.Mark("fight/A fight in Toon")
		local at = room.Clock() + 2.4
		for bar = 1, 9 do
			local size = ({ 3, 3, 3, 2, 2, 1, 1, 0, 0 })[bar]
			local beat = ({ 1.8, 2, 2.2, 2.4 })[size + 1]
			room.Band:Ring({ closes = at - room.Clock(), beat = beat, size = size, heat = bar / 10 })
			sound:Voice("jellow", "growl", { body = size, stuff = "jelly", delay = 0.35, volume = 0.7 })
			if bar == 6 then
				room.Band:RingPower()
			end
			room.Run(at - room.Clock())
			clash(if size == 0 then 1 else size, math.max(0, size - 1), "ink", "jelly")
			at += beat
		end
		room.Band:RingOver("won")
		sound:Play("ring.win", { body = 1 })
		room.Run(4.2)
		room.Mark("fight/It holds still")
		room.Band:RingHold(true)
		room.Run(8)
		room.Band:RingHold(false)
		room.Band:Volume(0)
		room.Run(0.6)

		for _, one in
			{
				{ "Beside it", 0 },
				{ "From the next valley", 800 },
				{ "From the other end of the land", 2500 },
			}
		do
			room.Mark("gong/" .. one[1])
			after(5.4, "hill.gong", { studs = one[2] })
		end
		room.Mark("gong/It laughs")
		after(4, "hill.laugh", { body = 3 })

		for _, id in { "bolt", "comet", "bubble", "blackhole", "bloom", "echo" } do
			room.Mark("power/" .. string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2))
			for body = 0, 3 do
				after(({ 1.2, 1.7, 2, 3.2 })[body + 1], "power." .. id, { body = body })
			end
		end

		room.Band:Volume(0.55)
		for index, one in
			{
				{ "As a kitten", { body = 0, night = false, dream = false } },
				{ "As a horse", { body = 1, night = false, dream = false } },
				{ "As a house", { body = 2, night = false, dream = false } },
				{ "As a hill", { body = 3, night = false, dream = false } },
				{ "At night", { body = 1, night = true, dream = false } },
				{ "In a dream", { body = 1, night = false, dream = "a" } },
				{ "In another dream", { body = 1, night = false, dream = "b" } },
			}
		do
			room.Mark("land/" .. one[1])
			room.Band:Ground(nil)
			room.Band:Ground(one[2])
			room.Run(if index == 1 or index == 4 then 16.5 else 16)
		end
		room.Band:Volume(0)
		room.Run(0.5)

		local works = stage("Works").new(room.Beat, sound)
		local all = {}
		room.Mark("work/Six places, one after the other")
		for _, place in { "garden", "press", "oven", "mill", "post", "tower" } do
			table.insert(all, { place = place, at = Vector3.new(0, 0, 0) })
			works:Set(all)
			room.Run(4, function()
				works:Step(room.Clock())
			end)
		end
		room.Run(0.6)
		room.Write("ten")
	end

	-- Home: one workplace after another begins, two bars each, until six are heard.
	function JOBS.works()
		local room = studio()
		local works = stage("Works").new(room.Beat, room.Sound())
		local all = {}
		room.Band:World("toon")
		room.Band:Volume(0)
		for _, place in { "garden", "press", "oven", "mill", "post", "tower" } do
			table.insert(all, { place = place, at = Vector3.new(0, 0, 0) })
			works:Set(all)
			room.Mark(place)
			room.Run(4, function()
				works:Step(room.Clock())
			end)
		end
		room.Write("works")
	end

	-- The powers, the Hills, the calls and the work at home (Wilds.luau), as `sizes`.
	function JOBS.wilds(takes)
		local room = studio()
		local sound = room.Sound()
		local wilds = stage("Wilds")
		local names = {}
		for name in wilds.Make do
			table.insert(names, name)
		end
		table.sort(names)
		for _, name in names do
			local long = string.sub(name, 1, 4) == "hill"
				or string.sub(name, 1, 5) == "giant"
				or name == "call"
			for _, options in wilds.Tries[name] or { {} } do
				for take = if takes then 2 else 1, if takes then 3 else 1 do
					local given = table.clone(options)
					given.take = take
					room.Mark(
						wilds.Rows[name].make(options, take).place .. (if takes then "~" .. take else "")
					)
					sound:Play(name, given)
					room.Run(if long then 5.2 else 2.8)
				end
			end
		end
		room.Write(if takes then "wilds_takes" else "wilds")
	end

	-- Fights in a land (toon): six bars at each of the four paces, a beat of the ring told a little late each time, as the net
	-- does; then won, held, and one that is lost.
	function JOBS.ring(id)
		local room = studio()
		local land = id or "toon"
		room.Band:World(land)
		room.Band:Energy(0.4)
		room.Run(3.3)
		for size = 3, 0, -1 do
			local beat = ({ 1.8, 2, 2.2, 2.4 })[size + 1]
			room.Mark("beat " .. beat)
			local clash = room.Clock() + beat
			for bar = 1, 6 do
				room.Band:Ring({
					closes = clash - room.Clock(),
					beat = beat,
					size = size,
					heat = (3 - size) / 4 + bar / 24,
				})
				if bar == 4 then
					room.Band:RingPower()
				end
				local late = ({ 0.02, 0.09, 0.05 })[bar % 3 + 1]
				room.Run(clash - room.Clock() + (if bar < 6 then late else 0))
				room.Mark("clash")
				clash += beat
			end
		end
		room.Band:RingOver("won")
		room.Mark("won")
		room.Run(3.4)
		room.Band:RingHold(true)
		room.Mark("hold")
		room.Run(8)
		room.Band:RingHold(false)
		room.Mark("land")
		room.Run(4)
		room.Band:Ring({ closes = 2, beat = 2, size = 1, heat = 0.5 })
		room.Mark("again")
		room.Run(4)
		room.Band:RingOver("lost")
		room.Mark("lost")
		room.Run(6)
		room.Write("ring_" .. land)
	end

	-- The growl of all 36 families in four octaves; `growls dizzy` and so on: another word.
	function JOBS.growls(what)
		local room = studio()
		for _, line in lines() do
			for body = 0, 3 do
				room.Mark(line .. "/" .. body)
				say(room, line, what or "growl", 0, { body = body, take = 1 })
				room.Run(2.6)
			end
		end
		room.Write("growls")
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

	-- The three lands of the first release through four pairs of ears, the band silent.
	function JOBS.ears()
		local room = studio()
		room.Band:Volume(0)
		room.Rooms = stage("Rooms").new(room.Audio, room.Band)
		room.Band:Ground({ body = 1, night = false, dream = false })
		for _, id in { "toon", "plush", "jelly" } do
			room.Band:World(id)
			for _, hour in { 13, 22 } do
				room.Hour = hour
				for body = 0, 3 do
					room.Rooms:Body(body)
					room.Mark(id .. (if hour > 20 then " night " else " day ") .. body)
					room.Run(16)
				end
			end
		end
		room.Write("ears")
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
