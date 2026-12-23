-- The band and the sounds: harmony and form of all nine songs, exact times under a stuttering frame rate, the launch as
-- the downbeat, notes in tune, voices that never pile up.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(0.2)
		return c, c.kernel.Core.Stage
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
		it("all nine stay in their key, sit on their chords and play their parts by energy", function()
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
								if not inKey[(note.midi - song.key) % 12] and not chord[note.midi % 12] then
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
			expect(count).toBe(9)
		end)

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
	end)

	describe("Sound", function()
		it("has every sound on the list to be judged by ear", function()
			local c = client()
			local list = require("@lune/fs").readFile(t.Root .. "/tools/listen.md")
			for _, name in c.kernel.Core.Stage.Sound:Names() do
				local rows = string.gsub(list, "[|/,]", " ")
				expect(name .. (if string.find(rows, " " .. name .. " ", 1, true) then "" else " is missing")).toBe(
					name
				)
			end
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
