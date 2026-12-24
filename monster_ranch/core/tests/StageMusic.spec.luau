-- The band and the sounds: harmony and form of all nine songs, exact times under a stuttering frame rate, the launch as
-- the downbeat, notes in tune, voices that never pile up.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client(air: boolean?)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(0.2)
		local Stage = c.kernel.Core.Stage
		if not air then
			function Stage.Rooms.Step() end -- birds come when they like; here only the notes count
		end
		return c, Stage
	end
	local function load(c, name: string)
		return c:require(c.core.Stage[name])
	end
	local function close(a: number, b: number, by: number?)
		if math.abs(a - b) > (by or 0.0005) then
			error(string.format("expected %f to be %f", a, b), 2)
		end
	end

	-- Only what the stage itself says: other layers have specs of their own.
	local function problems(c)
		local mine = {}
		for _, text in c:Problems() do
			if string.find(text, "[Stage]", 1, true) or string.find(text, "client/Stage", 1, true) then
				table.insert(mine, text)
			end
		end
		return mine
	end

	describe("Songs", function()
		it(
			"all of them, nine worlds and the dreams, stay in their key, sit on their chords and play their parts by energy",
			function()
				local c = client()
				local Music, Songs, Instruments = load(c, "Music"), load(c, "Songs"), load(c, "Instruments")
				local inKey =
					{ [0] = true, [2] = true, [4] = true, [5] = true, [7] = true, [9] = true, [11] = true }
				local count = 0
				for id, song in Songs do
					count += 1
					local heard = {}
					for _, energy in { 0.1, 0.5, 1 } do
						local player = Music.new(Songs)
						player:World(id)
						player:Energy(energy)
						local parts = {}
						local onChord, strong = 0, 0
						for step = 0, Music.STEPS * Music.BARS - 1 do
							local chord = {}
							for _, pc in player:Chord(step) do
								chord[pc % 12] = true
							end
							for _, note in player:Step(step) do
								parts[note.part] = true
								if not Instruments[note.instrument] then
									error(id .. " has no instrument " .. note.instrument)
								end
								if note.midi then
									if
										not inKey[(note.midi - song.key) % 12] and not chord[note.midi % 12]
									then
										error(
											string.format(
												"%s: %s plays %d, out of the key",
												id,
												note.part,
												note.midi
											)
										)
									end
									if note.part == "bass" and step % Music.STEPS == 0 then
										expect(chord[note.midi % 12] == true).toBe(true)
									end
									if note.part == "tune" and step % 8 == 0 then
										strong += 1
										onChord += if chord[note.midi % 12] then 1 else 0
									end
								end
							end
						end
						if onChord / strong < 0.6 then
							error(
								string.format(
									"%s: only %d of %d strong notes sit on the chord",
									id,
									onChord,
									strong
								)
							)
						end
						local number = 0
						for _ in parts do
							number += 1
						end
						table.insert(heard, number)
					end
					expect(heard[1] >= 2 and heard[1] < heard[2] and heard[2] < heard[3]).toBe(true)
					expect(#song.tune).toBe(Music.BARS)
					expect(#song.hook.tune).toBe(Music.BARS)
					for _, page in { "home", "top", "dive", "land" } do
						if not song[page] then
							error(id .. " has no page " .. page)
						end
					end
				end
				expect(count >= 9).toBe(true)
				-- A dream is flown between the first and the fourth floor: its key lies on the way up.
				local content = c.world.game:GetService("ReplicatedStorage").Content
				for _, dream in c:require(content.Dreams).List do
					local key = Songs[dream.id] and Songs[dream.id].key
					if key and (key < 3 or key > 6) then
						error(dream.id .. " is not on the way up")
					end
				end
			end
		)

		it("changes the world on the bar line, without a gap", function()
			local c = client()
			local Music, Songs = load(c, "Music"), load(c, "Songs")
			local player = Music.new(Songs)
			player:World("toon")
			player:Energy(1)
			for step = 0, 21 do
				player:Step(step)
			end
			player:World("moon")
			local from
			local rest = 0
			for step = 22, 48 do
				local notes = player:Step(step)
				if not from and player.Id == "moon" then
					from = step
				end
				rest = if #notes == 0 then rest + 1 else 0
				expect(rest < 4).toBe(true)
			end
			expect(from).toBe(32)
		end)

		it("follows a whole flight: home, roll, climb, fever, top, dive, landing, home", function()
			local c = client()
			local Music, Songs = load(c, "Music"), load(c, "Songs")
			for id in Songs do
				local player, step = Music.new(Songs), 0
				local parts
				local function play(bars: number): string
					parts = {}
					for _ = 1, bars * Music.STEPS do
						for _, note in player:Step(step) do
							parts[note.part] = true
						end
						step += 1
					end
					return (player:Now(step - 1))
				end
				player:World(id)
				player:Energy(0.1)
				expect(play(2)).toBe("home")
				expect(parts.kick).toBe(nil)
				player:Hush({ roll = 0.6 })
				play(1)
				expect(parts.roll).toBe(true)
				expect(parts.tune).toBe(nil)
				player:Energy(0.7)
				player:Bang(step)
				expect(play(8)).toBe("theme")
				expect(play(8)).toBe("hook")
				player:Bang(step) -- a new floor: from the beginning
				expect(play(1)).toBe("theme")
				player:Energy(1)
				expect(play(1)).toBe("hook")
				expect(parts.octave).toBe(true)
				player:Hush({ chord = true })
				expect(play(2)).toBe("top")
				expect(parts.kick).toBe(nil)
				player:Bang(step)
				expect(play(8)).toBe("dive")
				player:Section("land", step)
				expect(play(4)).toBe("land")
				player:Energy(0.1)
				expect(play(1)).toBe("home")
			end
		end)

		it("every world is a lift from the one below, and later takes are not the first again", function()
			local c = client()
			local Music, Songs = load(c, "Music"), load(c, "Songs")
			local before
			for _, id in { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
				local key = Songs[id].key % 12
				-- Up by a step to a fourth; a minor song shares its home with the major a third above.
				expect(before == nil or ((key - before) % 12 >= 1 and (key - before) % 12 <= 6)).toBe(true)
				before = key
				local takes = {}
				local player, step = Music.new(Songs), 0
				player:World(id)
				for take = 1, 6 do
					player:Hush({ roll = 0.5 })
					player:Energy(0.7)
					player:Bang(step)
					local line = {}
					for _ = 1, 4 * Music.STEPS do
						for _, note in player:Step(step) do
							if note.part ~= "crash" then
								table.insert(
									line,
									note.part .. note.instrument .. (note.midi or "") .. step % 64
								)
							end
						end
						step += 1
					end
					takes[take] = table.concat(line, " ")
					player:Section("land") -- down, and home again
					player:Energy(0.1)
					for _ = 1, 6 * Music.STEPS do
						player:Step(step)
						step += 1
					end
				end
				expect(takes[1] ~= takes[2] and takes[2] ~= takes[3] and takes[3] ~= takes[4]).toBe(true)
				expect(takes[1] ~= takes[6]).toBe(true)
			end
		end)

		it("remembers at home the worlds of this visit", function()
			local c = client()
			local Music, Songs = load(c, "Music"), load(c, "Songs")
			local player, step = Music.new(Songs), 0
			player:World("toon")
			local function play(bars: number)
				local keys = {}
				for _ = 1, bars * Music.STEPS do
					player:Step(step)
					keys[player:Key()] = true
					step += 1
				end
				return keys
			end
			player:Hush({ roll = 0.5 })
			player:Energy(0.7)
			for _, id in { "toon", "jelly", "clay" } do
				player:World(id)
				player:Bang(step)
				play(2)
			end
			player:World("toon")
			player:Section("land", step)
			play(4)
			player:Energy(0.1)
			local keys = play(80)
			expect(keys[Songs.toon.key] and keys[Songs.jelly.key] and keys[Songs.clay.key]).toBe(true)
		end)
	end)

	describe("Band", function()
		it("keeps every note on the grid while frames stutter, and leaves out what is over", function()
			local c, Stage = client()
			Stage.Band:World("toon")
			Stage.Band:Energy(1)
			for index = 1, 120 do
				c:Advance(if index % 17 == 0 then 0.21 elseif index % 5 == 0 then 0.05 else 1 / 60, 1)
			end
			local beat = load(c, "Music").STEP
			local origin, off = nil, 0
			local notes = c.world.log.notes
			expect(#notes > 100).toBe(true)
			for _, note in notes do
				origin = origin or note.at
				local steps = (note.at - origin) / beat
				if math.abs(steps - math.round(steps)) > 0.002 then
					off += 1 -- after a frame longer than the look-ahead, and then by a few hundredths at most
					expect(math.abs(steps - math.round(steps)) <= 0.25).toBe(true)
				end
			end
			expect(off / #notes < 0.05).toBe(true)
		end)

		it("makes the launch the downbeat, whenever it comes", function()
			for _, wait in { 0.317, 1.02, 1.777, 2.5 } do
				local c, Stage = client()
				local beats = {}
				Stage.Band:World("toon")
				Stage.Band:Energy(0.6)
				c:Advance(3)
				Stage.Band:Hush({ roll = 0.8 })
				c:Advance(wait)
				Stage.OnBeat(function(beat)
					table.insert(beats, beat)
				end)
				c.world.log.notes = {}
				local launch = c.world.game:GetService("SoundService"):GetMixerTime()
				Stage.Band:Bang()
				-- It sounds in this very frame, and Stage.Beat stands at the start of a bar.
				expect(#c.world.log.notes > 3).toBe(true)
				close(c.world.log.notes[1].at, launch)
				local first = Stage.Beat()
				close(first % 4, 0)
				-- A note asked for one second later falls on beat 2 of the bar.
				c:Advance(0.98)
				c.world.log.notes = {}
				Stage.Sound:Note(1)
				local last = 0
				for _, note in c.world.log.notes do
					last = math.max(last, note.at)
				end
				close(last, launch + 1, 0.001)
				c:Advance(0.05)
				close(Stage.Beat(), first + 2.06, 0.06)
				for index, beat in beats do
					expect(beat).toBe(first + index - 1)
				end
				expect(#beats).toBe(3)
			end
		end)

		it("holds its breath, and only a roll is left", function()
			local c, Stage = client()
			Stage.Band:World("clay")
			Stage.Band:Energy(1)
			c:Advance(2)
			Stage.Band:Hush()
			c:Advance(0.3)
			c.world.log.notes = {}
			c:Advance(2)
			expect(#c.world.log.notes).toBe(0)
			Stage.Band:Resume()
			c:Advance(2.2)
			expect(#c.world.log.notes > 5).toBe(true)
		end)

		it(
			"stops with the window and comes back on the grid; silent when the player turned it off",
			function()
				local c, Stage = client()
				local input = c.world.game:GetService("UserInputService")
				Stage.Band:World("toon")
				Stage.Band:Energy(1)
				c:Advance(1)
				local origin = c.world.log.notes[1].at
				input.WindowFocusReleased:_fire()
				c:Advance(1)
				c.world.log.notes = {}
				c:Advance(3)
				expect(#c.world.log.notes).toBe(0)
				input.WindowFocused:_fire()
				c:Advance(1)
				local steps = (c.world.log.notes[1].at - origin) / 0.125
				close(steps, math.round(steps), 0.002)
				c.kernel.Prefs.Music(0)
				c:Advance(0.5)
				c.world.log.notes = {}
				c:Advance(2)
				expect(#c.world.log.notes).toBe(0)
			end
		)

		it("never uses more voices than it may", function()
			local c, Stage = client()
			c.kernel.Prefs.Auto(false)
			c.kernel.Prefs.Quality(1)
			Stage.Band:World("foil")
			Stage.Band:Energy(1)
			c:Advance(8)
			expect(Stage.Band._pool:Count() <= 18).toBe(true)
		end)

		it("lets a guest play until a big moment comes", function()
			local c, Stage = client()
			Stage.Band:World("toon")
			Stage.Band:Energy(0.6)
			c:Advance(1)
			local steps = {}
			local guest: any = {
				Step = function(_, step)
					table.insert(steps, step)
					return {}
				end,
				Near = function()
					return 3
				end,
				Catch = function()
					return "harp"
				end,
			}
			local key = Stage.Band:Key()
			Stage.Band:Guest(guest)
			c:Advance(1)
			expect(#steps >= 7).toBe(true)
			expect(Stage.Band:Key()).toBe(3)
			expect(Stage.Band:Catch()).toBe("harp")
			Stage.Band:Bang()
			expect(guest.Gone).toBe(true)
			local count = #steps
			c:Advance(1)
			expect(#steps).toBe(count)
			expect(Stage.Band:Key()).toBe(key)
			expect(problems(c)).toEqual({})
			local other = Stage.Band:Another()
			other:World("clay")
			other:Begin(0)
			expect(#other:Step(0) > 0).toBe(true)
		end)
	end)

	describe("Voices", function()
		it(
			"gives every line a throat and a tune of its own, and every saying a voice at every weight",
			function()
				local c = client()
				local Voices = load(c, "Voices")
				local lines = c:require(c.world.game:GetService("ReplicatedStorage").Content.Lines)
				local tunes = {}
				for _, line in lines.List do
					local row = Voices.Lines[line.id]
					if not row then
						error("no voice for " .. line.id)
					end
					expect(#row[3]).toBe(#row[4])
					local tune = row[1]
						.. table.concat(row[3], ",")
						.. ":"
						.. table.concat(row[4], ",")
						.. row[5]
					expect(tunes[tune]).toBe(nil)
					tunes[tune] = true
					local before = math.huge
					for _, kg in { 20, 300, 4000, 100000 } do
						local layers, seconds = Voices.say(line.id, "happy", kg, { key = 3 })
						expect(layers[1].midi < before).toBe(true) -- heavier is lower
						before = layers[1].midi
						expect(seconds > 0.2 and seconds < 6).toBe(true)
						for what in Voices.Sayings do
							local said, long = Voices.say(line.id, what, kg, {})
							expect(#said >= 1 and long > 0.05 and long < 8).toBe(true)
						end
					end
					-- A kitten of 20 kg squeaks above 500 Hz, a mountain hums below 110.
					expect(load(c, "Music").hz(Voices.say(line.id, "happy", 20, {})[1].midi) > 500).toBe(true)
					expect(load(c, "Music").hz(Voices.say(line.id, "happy", 100000, {})[1].midi) < 110).toBe(
						true
					)
				end
			end
		)

		it("is sad for one second only, whispers when a giant is near, and sings on the grid", function()
			local c = client()
			local Voices = load(c, "Voices")
			for _, kg in { 20, 2000, 100000 } do
				local _, long = Voices.say("mossbun", "sad", kg, {})
				close(long, 1)
			end
			local loud = Voices.say("mossbun", "happy", 100000, {})[1].row.gain
			local soft = Voices.say("mossbun", "happy", 100000, { near = 1 })[1].row.gain
			expect(soft < loud * 0.5).toBe(true)
			-- The first note ends on a sixteenth, whatever the moment.
			for _, phase in { 0, 0.3, 0.9 } do
				local bend = Voices.say("staticat", "happy", 20, { phase = phase })[1].row.bend
				local steps = bend[4][1] / 0.125 + phase
				close(steps, math.round(steps), 0.001)
			end
		end)

		it("speaks through the names the pets already use, and only a few at a time", function()
			local c, Stage = client()
			c:Advance(1)
			c.world.log.notes = {}
			Stage.Sound:Play("cheer", { line = "boolet", kg = 30 })
			expect(#c.world.log.notes >= 1).toBe(true)
			for _, line in { "budling", "inklet", "pebblet", "silklet", "yetikit", "moonless" } do
				Stage.Sound:Voice(line, "happy", { kg = 200 })
			end
			expect(#Stage.Sound._talk <= 4).toBe(true)
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Rooms", function()
		it("knows the place from the song and the hour, and breathes everywhere", function()
			local c, Stage = client(true)
			local Rooms = load(c, "Rooms")
			expect(Rooms.place("toon", "home", 0.1, 9.3)).toBe("ranch.morning")
			expect(Rooms.place("toon", "home", 0.1, 16)).toBe("ranch.evening")
			expect(Rooms.place("toon", "home", 0.1, 23)).toBe("ranch.night")
			expect(Rooms.place("clay", "climb", 0.7, 12)).toBe("clay")
			expect(Rooms.place("moon", "top", 0.7, 12)).toBe("top")
			for id in load(c, "Songs") do
				if not Rooms.List[id] then
					error("no air for " .. id)
				end
				Stage.Band:World(id)
				Stage.Band:Energy(0.7)
				c:Advance(4)
				expect(Stage.Rooms.Place).toBe(id)
				expect(Stage.Rooms._pool:Count() <= 12).toBe(true)
			end
			Stage.Band:Hush({ chord = true })
			c:Advance(0.2)
			expect(Stage.Rooms.Place).toBe("top")
			expect(problems(c)).toEqual({})
		end)
	end)

	describe("Sound", function()
		it("moves every note into the key of the song", function()
			local c, Stage = client()
			local Music = load(c, "Music")
			local five = { [0] = true, [2] = true, [4] = true, [7] = true, [9] = true }
			for id, song in load(c, "Songs") do
				Stage.Band:World(id)
				Stage.Band:Energy(0.7)
				c:Advance(2.2)
				expect((Stage.Band:Key() - song.key) % 12).toBe(0)
				for step = 1, 12 do
					local midi = Stage.Sound:Note(step)
					expect(five[(midi - song.key) % 12] == true).toBe(true)
				end
				expect(five[(Music.tone(67.4, Stage.Band:Key()) - song.key) % 12] == true).toBe(true)
			end
		end)

		it("turns the song to its landing when the parachute opens in a dive, and only then", function()
			local c, Stage = client()
			local function mode(): string
				return (select(2, Stage.Band:Where()))
			end
			Stage.Band:World("toon")
			Stage.Band:Energy(0.7)
			c:Advance(1)
			Stage.Sound:Play("parachute")
			c:Advance(2.2)
			expect(mode() ~= "land").toBe(true)
			Stage.Band:Hush({ roll = 0.5 })
			Stage.Band:Bang()
			c:Advance(2)
			expect(mode()).toBe("climb")
			Stage.Band:Hush({ chord = true })
			c:Advance(1)
			expect(mode()).toBe("top")
			Stage.Band:Bang()
			c:Advance(4)
			expect(mode()).toBe("dive")
			Stage.Sound:Play("parachute")
			c:Advance(2.2)
			expect(mode()).toBe("land")
		end)

		it("has every sound on the list to be judged by ear", function()
			local c = client()
			local list = require("@lune/fs").readFile(t.Root .. "/tools/listen.md")
			local rows, missing = string.gsub(list, "[|/,]", " "), {}
			for _, name in c.kernel.Core.Stage.Sound:Names() do
				if not string.find(rows, " " .. name .. " ", 1, true) then
					table.insert(missing, name)
				end
			end
			expect(table.concat(missing, " ")).toBe("")
		end)

		it("plays every sound of the table, and a missing one is silence", function()
			local c, Stage = client()
			local names = Stage.Sound:Names()
			expect(#names >= 60).toBe(true)
			for _, name in names do
				c.world.log.notes = {}
				Stage.Sound:Play(name)
				if #c.world.log.notes == 0 then
					error(name .. " makes no sound")
				end
				c:Advance(2.5)
			end
			local tricks = c:require(c.world.game:GetService("ReplicatedStorage").Content.Tricks)
			for id in tricks.ById do
				if not table.find(names, "trick." .. id) then
					error("no sound for the trick " .. id)
				end
			end
			Stage.Sound:Play("no such sound")
			for _, sound in load(c, "Sounds") do
				for _, layer in ipairs(sound) do
					if layer.id then
						c.world.muteAssets["rbxassetid://" .. layer.id] = true
					end
				end
			end
			c.world.log.notes = {}
			Stage.Sound:Play("bang")
			expect(#c.world.log.notes >= 3).toBe(true)
			expect(problems(c)).toEqual({})
		end)

		it("has a sound of its own for every pet's trick and every finale", function()
			local c, Stage = client()
			local names, game = Stage.Sound:Names(), c.world.game:GetService("ReplicatedStorage")
			local count = 0
			for _, line in c:require(game.Content.Lines).List do
				if not table.find(names, "trick." .. line.id) then
					error("no sound for " .. line.id)
				end
				count += 1
			end
			expect(count >= 36).toBe(true)
			-- Not more than half of a phone's voices each, and a baby's ends in another way.
			local Jokes = load(c, "Jokes")
			for name, joke in Jokes do
				for _, layers in { joke, joke.baby } do
					local voices = 0
					for _, layer in ipairs(layers) do
						voices += if layer.twin then 2 else 1
					end
					if voices > 7 or not layers.loud then
						error(name .. " has " .. voices .. " voices, loud " .. tostring(layers.loud))
					end
				end
				if joke.baby then
					c.world.log.notes = {}
					Stage.Sound:Play(name, { baby = true })
					expect(#c.world.log.notes >= 2).toBe(true)
					c:Advance(2.6)
				end
			end
		end)

		it("has a rise and a hit for each awakening, neither with too many voices", function()
			local c, Stage = client()
			local Awakes, pairs_ = load(c, "Awakes"), 0
			for name, sound in Awakes do
				local voices = 0
				for _, layer in ipairs(sound) do
					voices += if layer.twin then 2 else 1
				end
				if voices > 8 or not sound.loud then
					error(name .. " has " .. voices .. " voices, loud " .. tostring(sound.loud))
				end
				local id = string.match(name, "^awake%.(.+)$")
				if id then
					expect(Awakes["rise." .. id] ~= nil).toBe(true)
					expect(table.find(Stage.Sound:Names(), name) ~= nil).toBe(true)
					pairs_ += 1
				end
			end
			expect(pairs_ >= 14).toBe(true)
		end)

		it("moves a tune as a whole into the key, however small the pet", function()
			local c, Stage = client()
			for _, pitch in { 0.74, 0.92, 1.1, 1.3 } do
				c.world.log.notes = {}
				Stage.Sound:Play("trick.prismite", { pitch = pitch })
				local speeds = {}
				for index, note in c.world.log.notes do
					speeds[index] = note.speed
				end
				-- a note and a bell two octaves above it: still so
				local steps = 12 * math.log(speeds[2] / speeds[1], 2)
				close(steps, 24, 0.01)
				c:Advance(2.6)
			end
		end)

		it("takes back what still sounds or waits, and only that", function()
			local c, Stage = client()
			Stage.Sound:Play("trick.staticat")
			Stage.Sound:Play("finale.boing")
			c:Advance(0.1)
			local pool = Stage.Sound._pool
			local before = pool:Step() -- how many sound or wait
			Stage.Sound:Stop("trick.staticat", 0.05)
			c:Advance(0.1)
			local after = pool:Step()
			expect(after < before).toBe(true)
			expect(after >= 3).toBe(true)
			Stage.Sound:Stop("no such sound")
		end)

		it("stops drawing when it is quiet, and 300 sounds use at most 12 voices", function()
			local c, Stage = client()
			local names = Stage.Sound:Names()
			for index = 1, 300 do
				Stage.Sound:Play(names[index % #names + 1])
				c:Advance(0.02)
			end
			expect(Stage.Sound._pool:Count() <= 12).toBe(true)
			c:Advance(6)
			for _, job in c.kernel.Steps:Costs() do
				expect(job.name ~= "Stage.Sound").toBe(true)
			end
		end)

		it("varies the pitch and never repeats one", function()
			local c, Stage = client()
			local last
			for _ = 1, 20 do
				c.world.log.notes = {}
				Stage.Sound:Play("land")
				local speed = c.world.log.notes[1].speed
				expect(speed ~= last).toBe(true)
				last = speed
				c:Advance(0.5)
			end
		end)

		it("gives notes that climb and fit the chord grid", function()
			local c, Stage = client()
			Stage.Band:World("jelly")
			c:Advance(1)
			local before = 0
			for step = 1, 8 do
				local midi, wait = Stage.Sound:Note(step)
				expect(midi > before).toBe(true)
				expect(wait <= 0.25).toBe(true)
				before = midi
				c:Advance(0.3)
			end
		end)
	end)
end
