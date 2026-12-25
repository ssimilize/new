-- The sounds of the open world: a body is heard (four sizes, nine stuffs, thirty-six voices), and the music of a fight falls
-- on its clashes at every pace, however late the net tells them.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = require("@lune/roblox").Vector3

	local function client()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join())
		c:Advance(0.2)
		local Stage = c.kernel.Core.Stage
		function Stage.Rooms.Step() end
		return c, Stage
	end
	local function load(c, name: string)
		return c:require(c.core.Stage[name])
	end
	local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }

	describe("Sizes", function()
		it(
			"makes every sound for every body, stuff and take, from samples that exist, soon and short",
			function()
				local c = client()
				local Sizes, Samples = load(c, "Sizes"), load(c, "Samples")
				local function check(name, options)
					for take = 1, 3 do
						local made = Sizes.Rows[name].make(options, take)
						expect(#made.layers > 0).toBe(true)
						-- twelve voices are all there are, two of them for whoever speaks
						if #made.layers > 11 then
							error(name .. " needs " .. #made.layers .. " voices")
						end
						local first = math.huge
						for _, layer in made.layers do
							if not Samples.List[layer.sample] then
								error(name .. ": no sample " .. tostring(layer.sample))
							end
							first = math.min(first, layer.delay or 0)
							expect((layer.delay or 0) + (layer.long or 0) < 4).toBe(true)
						end
						if first > 0.02 then
							error(name .. " answers only after " .. first)
						end
					end
				end
				for body = 0, 3 do
					for _, stuff in STUFFS do
						for other = 0, 3 do
							check("size", { body = body, was = other, stuff = stuff })
							check(
								"clash",
								{ body = body, other = other, stuff = stuff, soft = STUFFS[other + 1] }
							)
						end
						check("step", { body = body, stuff = stuff })
						check("drop", { body = body, stuff = stuff, force = 1 })
					end
					for _, name in
						{
							"size.no",
							"ring.pick",
							"ring.bow",
							"ring.sit",
							"ring.swap",
							"hold.back",
							"hold.keep",
							"ring.win",
							"ring.lose",
						}
					do
						check(name, { body = body })
					end
				end
				for count = 0, 12 do
					check("lights", { count = count, was = if count > 6 then 0 else 12 })
				end
			end
		)

		it("gives each size an octave of its own, and both sides of a clash the same sound", function()
			local c = client()
			local Sizes = load(c, "Sizes")
			local function low(body)
				local made = Sizes.Rows.size.make({ body = body, was = body }, 1)
				return made.layers[2].midi
			end
			for body = 1, 3 do
				expect(low(body - 1) - low(body)).toBe(12)
			end
			local a = Sizes.Rows.clash.make({ body = 0, other = 3, stuff = "clay", soft = "moon" }, 2)
			local b = Sizes.Rows.clash.make({ body = 3, other = 0, stuff = "moon", soft = "clay" }, 2)
			expect(a.place).toBe(b.place)
			expect(#a.layers).toBe(#b.layers)
		end)

		it("makes the chord fuller with every light", function()
			local c = client()
			local Sizes = load(c, "Sizes")
			local before = 0
			for _, count in { 1, 3, 5, 8, 12 } do
				local ringing = 0
				for _, layer in Sizes.Rows.lights.make({ count = count, was = count - 1 }, 1).layers do
					ringing += if (layer.decay or 0) > 0.4 then 1 else 0
				end
				expect(ringing > before).toBe(true)
				before = ringing
			end
		end)

		it("lets every family growl in four octaves, in the time a beat of the ring leaves", function()
			local c = client()
			local Voices = load(c, "Voices")
			for line in Voices.Lines do
				local last
				for body = 0, 3 do
					for take = 1, 3 do
						local layers, long = Voices.say(
							line,
							"growl",
							0,
							{ body = body, take = take, key = 5, stuff = STUFFS[take] }
						)
						expect(#layers > 0).toBe(true)
						if long < 0.4 or long > 1.6 then
							error(string.format("%s %d growls for %.2f s", line, body, long))
						end
						if take == 1 then
							if last then
								expect(last - layers[1].midi).toBe(12)
							end
							last = layers[1].midi
						end
					end
				end
			end
		end)

		it("plays by name, by moment and with a voice, and nothing complains", function()
			local c, Stage = client()
			for body = 0, 3 do
				Stage.Sound:Play("size", { body = body, was = 1, stuff = "jelly", line = "staticat" })
				c:Advance(0.3)
				Stage.Sound:Play("clash", { body = 0, other = body, line = "staticat", loser = "budling" })
				expect(Stage.Sound:Voice("mossbun", "growl", { body = body, stuff = "moon" }) >= 0).toBe(true)
				c:Advance(0.3)
				for _, name in
					{ "size", "drop", "clash", "lights", "ring.star", "ring.sit", "ring.win", "ring.lose" }
				do
					Stage.Moment(
						name,
						Vector3.new(0, 4, 0),
						{ body = body, was = 3 - body, other = 3 - body, count = 2 }
					)
					c:Advance(0.1)
				end
				c:Advance(2)
			end
			Stage.Sound:Stop("size")
			local problems = {}
			for _, text in c:Problems() do
				if string.find(text, "Stage", 1, true) then
					table.insert(problems, text)
				end
			end
			expect(table.concat(problems, "; ")).toBe("")
		end)
	end)

	describe("One clock for a land", function()
		it("brings everybody to the same bar lines, and lets go in a fight", function()
			local c = client()
			local Beat = load(c, "Beat")
			local now, give = 5, 0.5
			local server = 1000003.7
			local beat = Beat.new(function()
				return now
			end)
			local last = 0
			local function run(seconds)
				for _ = 1, seconds * 60 do
					now += 1 / 60
					beat:Step(1 / 60, false)
					expect(beat:Now() >= last).toBe(true)
					last = beat:Now()
				end
			end
			local function off()
				return math.abs((beat:Shared() - beat:Exact() + 2) % 4 - 2)
			end
			beat:Share(function()
				return server + now
			end, function()
				return give
			end)
			run(2)
			expect(off() < 0.001).toBe(true)
			-- A fight has a pace of its own, and afterwards the clock comes back by itself, first slowly, then at once.
			give = 0
			for _ = 1, 4 do
				beat:Steer(2.3, 2.3)
				run(2.3)
			end
			beat:Steer()
			run(3)
			local lost = off()
			expect(lost > 0.05).toBe(true)
			give = 0.04
			run(1)
			expect(off() < lost and off() > lost - 0.1).toBe(true)
			give = 0.5
			run(3)
			expect(off() < 0.001).toBe(true)
			expect(math.abs(beat:Shared() - (server + now) * 2) < 0.001).toBe(true)
		end)
	end)

	describe("The ground", function()
		local WORLDS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }

		it("plays a phrase, leaves room, and comes back by itself or when something begins", function()
			local c = client()
			local Music, Land, Songs, Instruments =
				load(c, "Music"), load(c, "Land"), load(c, "Songs"), load(c, "Instruments")
			for index, id in WORLDS do
				for body = 0, 3 do
					local land = Land.new(Music.new(Songs), id)
					land:Set({
						body = body,
						night = index % 2 == 0,
						dream = if index % 3 == 0 then "dream" .. index .. body else false,
					})
					local sounded, bars = {}, 90
					for step = 0, bars * 16 - 1 do
						for _, note in land:Step(step) do
							expect(Instruments[note.instrument] ~= nil).toBe(true)
							if note.midi and (note.midi < 20 or note.midi > 112) then
								error(id .. " " .. body .. ": a note of " .. note.midi)
							end
							sounded[step // 16] = true
						end
					end
					local silent, longest, played = 0, 0, 0
					for bar = 0, bars - 1 do
						silent = if sounded[bar] then 0 else silent + 1
						longest = math.max(longest, silent)
						played += if sounded[bar] then 1 else 0
					end
					if not sounded[0] or longest < 10 or longest > 34 or played < 12 or played > 45 then
						error(string.format("%s %d: %d bars played, %d silent", id, body, played, longest))
					end
				end
			end
			-- Stirred, it comes before its time; after a Hill it does not come at all.
			local land = Land.new(Music.new(Songs), "toon")
			local bar = 0
			local function on(bars): boolean
				local any = false
				for _ = 1, bars do
					for step = 0, 15 do
						any = #land:Step(bar * 16 + step) > 0 or any
					end
					bar += 1
				end
				return any
			end
			expect(on(8)).toBe(true)
			expect(on(5)).toBe(false)
			land:Stir()
			expect(on(1)).toBe(true)
			land:Still(60)
			on(1)
			expect(on(50)).toBe(false)
			expect(on(40)).toBe(true)
		end)

		it("plays every other phrase before one comes back, by day, at night, at home", function()
			local c = client()
			local Music, Land, Songs = load(c, "Music"), load(c, "Land"), load(c, "Songs")
			for _, id in { "toon", "plush", "jelly" } do
				for _, way in
					{ { body = 1 }, { body = 0 }, { body = 1, night = true }, { body = 1, home = true } }
				do
					local land = Land.new(Music.new(Songs), id)
					land:Set(way)
					-- A phrase and the shortest rest are 13 bars: 8 phrases come back after 3.5 minutes at the very least, 6 after 2.6.
					local at, words, text, begun = {}, 0, {}, nil
					for step = 0, 300 * 16 - 1 do -- ten minutes
						if step % 360 == 0 and step > 0 then
							land:Stir()
						end
						for _, note in land:Step(step) do
							begun = begun or step // 16
							if note.part == "tune" then
								table.insert(text, note.instrument .. note.midi)
							end
						end
						if begun and not land.Playing then
							local word = table.concat(text, " ")
							if at[word] and begun - at[word] < (if way.home then 6 * 13 else 8 * 13) then
								error(string.format("%s: again after %d bars", id, begun - at[word]))
							end
							words += if at[word] then 0 else 1
							at[word], text, begun = begun, {}, nil
						end
					end
					expect(words >= 6).toBe(true)
				end
			end
		end)

		it(
			"hears the world through the body: slow and low for a kitten, bells for a hill, the tune wrong in a dream",
			function()
				local c = client()
				local Music, Land, Songs = load(c, "Music"), load(c, "Land"), load(c, "Songs")
				local function tune(options)
					local land = Land.new(Music.new(Songs), "toon")
					land:Set(options)
					local count, sum, text = 0, 0, {}
					for step = 0, 8 * 16 - 1 do
						for _, note in land:Step(step) do
							if note.part == "tune" then
								count += 1
								sum += note.midi
								table.insert(text, note.instrument .. note.midi)
							end
						end
					end
					return count, sum / math.max(count, 1), table.concat(text, " ")
				end
				local many, middle, plain = tune({ body = 1 })
				local few, low = tune({ body = 0 })
				expect(few < many and few > 0).toBe(true)
				expect(low < middle - 6).toBe(true)
				local bells = tune({ body = 3 })
				expect(bells < few and bells > 0).toBe(true)
				local ways = {}
				for _, dream in { "a", "b", "c" } do
					local _, _, wrong = tune({ body = 1, dream = dream })
					ways[wrong] = true
				end
				local count = 0
				for wrong in ways do
					count += if wrong ~= plain then 1 else 0
				end
				expect(count >= 2).toBe(true)
			end
		)

		it("changes the air with the body and the hour, and gives the big moments their band", function()
			local c, Stage = client()
			local Rooms = load(c, "Rooms")
			for _, id in WORLDS do
				local day, night = Rooms.heard(id, nil, false), Rooms.heard(id, nil, true)
				expect(#day.calls > 0 and #night.calls > 0 and day.calls ~= night.calls).toBe(true)
			end
			local air = {}
			Stage.World("toon")
			for body = 0, 3 do
				Stage.Listen({ body = body })
				for _, id in { "toon", "plush", "jelly" } do -- four airs by day, four by night
					for _, night in { false, true } do
						local calls = Rooms.heard(id, Stage.Rooms._ears, night).calls
						expect(#calls > 0 and air[calls] == nil).toBe(true)
						air[calls] = true
					end
				end
				c:Advance(0.6)
				local _, mode = Stage.Band:Where()
				expect(mode).toBe("ground")
			end
			Stage.Band:Hush({ roll = 0.5 })
			expect(select(2, Stage.Band:Where()) ~= "ground").toBe(true)
			Stage.Band:Bang()
			c:Advance(1)
			expect(select(2, Stage.Band:Where()) ~= "ground").toBe(true)
			Stage.Band:Resume()
			c:Advance(0.5)
			expect(select(2, Stage.Band:Where())).toBe("ground")
			Stage.Band:Stir()
			Stage.Band:Still(120)
			Stage.World("jelly")
			c:Advance(0.5)
			Stage.Listen(nil)
			expect(select(2, Stage.Band:Where()) ~= "ground").toBe(true)
		end)

		it("knows from which side a sound comes", function()
			local c, Stage = client()
			local camera = c.globals.workspace.CurrentCamera
			local Where = load(c, "Where")
			local here = camera.CFrame
			local function side(x, z)
				return Where.side((here * require("@lune/roblox").CFrame.new(x, 0, z)).Position)
			end
			expect(side(0, -50)).toBe(nil)
			expect(side(2, 2)).toBe(nil)
			expect(side(-50, 0)).toBe("left")
			expect(side(50, 0)).toBe("right")
			expect(side(20, -40)).toBe("halfright")
			expect(side(0, 50)).toBe("behind")
			expect(side(-50, 40)).toBe("behindleft")
			for _, place in { { 0, 50 }, { -50, 0 }, { 0, -50 } } do
				Stage.Sound:Play("clash", {
					body = 2,
					other = 1,
					at = (here * require("@lune/roblox").CFrame.new(place[1], 0, place[2])).Position,
				})
				c:Advance(0.2)
			end
		end)

		it("makes one rhythm of all who work", function()
			local c, Stage = client()
			local Works, Wilds = load(c, "Works"), load(c, "Wilds")
			local on = {}
			for place, bars in Works.List do
				expect(Wilds.Places[place] ~= nil).toBe(true)
				expect(#bars[1] == 16 and #bars[2] == 16).toBe(true)
				for index = 1, 16 do
					on[index] = (on[index] or 0) + (if string.sub(bars[1], index, index) == "x" then 1 else 0)
				end
			end
			for index = 1, 16 do -- a rhythm, not a heap
				expect(on[index] <= 4).toBe(true)
			end
			for _, power in c:require(c.world.game:GetService("ReplicatedStorage").Content.Powers).List do
				if not Works.List[power.work] then
					error("nobody hears the workplace " .. power.work)
				end
			end
			local heard = {}
			local play = Stage.Sound.Play
			function Stage.Sound.Play(self, name, options)
				if name == "work" then
					heard[options.place] = (heard[options.place] or 0) + 1
				end
				return play(self, name, options)
			end
			local all = {}
			for place in Works.List do
				table.insert(all, { place = place, at = Vector3.new(#all, 0, 0) })
			end
			table.insert(all, { place = "garden", at = Vector3.new(5000, 0, 0) })
			Stage.Works:Set(all)
			c:Advance(4)
			local places = 0
			for _ in heard do
				places += 1
			end
			expect(places >= 3 and places <= 6).toBe(true)
			Stage.Works:Set({})
			c:Advance(0.5)
			table.clear(heard)
			c:Advance(2)
			expect(next(heard)).toBe(nil)
		end)
	end)

	describe("Wilds", function()
		it(
			"has every power in four bodies, and all it plays exists, answers soon and fits the voices",
			function()
				local c = client()
				local Wilds, Samples = load(c, "Wilds"), load(c, "Samples")
				for _, power in c:require(c.world.game:GetService("ReplicatedStorage").Content.Powers).List do
					if Wilds.Make["power." .. power.id] == nil then
						error("no sound for the power " .. power.id)
					end
				end
				for name, row in Wilds.Rows do
					for _, options in Wilds.Tries[name] or { {} } do
						for take = 1, 3 do
							local made = row.make(options, take)
							if #made.layers == 0 or #made.layers > 11 then
								error(made.place .. " needs " .. #made.layers .. " voices")
							end
							local first = math.huge
							for _, layer in made.layers do
								if not Samples.List[layer.sample] then
									error(made.place .. ": no sample " .. tostring(layer.sample))
								end
								first = math.min(first, layer.delay or 0)
								expect((layer.delay or 0) + (layer.long or 0) < 5.2).toBe(true)
							end
							if first > (if name == "hill.gong" then 0.8 else 0.1) then
								error(made.place .. " answers only after " .. first)
							end
						end
					end
				end
			end
		)

		it("rings a gong later and softer from far away", function()
			local c, Stage = client()
			local make = load(c, "Wilds").Rows["hill.gong"].make
			local near, far = make({ studs = 0 }, 1), make({ studs = 2500 }, 1)
			expect(near.place ~= far.place).toBe(true)
			expect(near.layers[1].delay < far.layers[1].delay).toBe(true)
			expect(near.layers[1].attack < far.layers[1].attack).toBe(true)
			-- a nightcap at sunrise: told anew for each distance, not the one that was made first
			local cap = load(c, "Wilds").Rows["cap.up"]
			local here = Stage.Sound:_made("cap.up", cap, { studs = 10 }, 1)
			local there = Stage.Sound:_made("cap.up", cap, { studs = 2000 }, 1)
			expect(#there.layers < #here.layers).toBe(true)
			Stage.Sound:Play("hill.gong", { at = Vector3.new(2000, 0, 0) })
			Stage.Sound:Play("call", { land = "jelly", count = 3, answer = true })
			Stage.Sound:Play("work", { place = "oven", count = 3 })
			c:Advance(1)
		end)
	end)

	describe("Ring", function()
		it("puts the bar line on every clash, at four paces, though it is told late", function()
			local c = client()
			local Beat = load(c, "Beat")
			local clock = 0
			local beat = Beat.new(function()
				return clock
			end)
			local seen = {}
			beat:On(function(count)
				table.insert(seen, { count, clock })
			end, 4)
			local function run(till)
				while clock < till do
					clock += 1 / 60
					beat:Step(1 / 60, false)
				end
			end
			run(3.3)
			for _, length in { 2.4, 2.2, 2, 1.8, 2.4 } do
				local clash = clock + length
				for bar = 1, 5 do
					beat:Steer(clash - clock, length)
					table.clear(seen)
					run(clash + 0.03 + 0.03 * (bar % 3))
					local last = seen[#seen]
					expect(last ~= nil).toBe(true)
					if math.abs(last[2] - clash) > 0.035 then
						error(
							string.format(
								"pace %.1f: the bar line fell %.3f s beside the clash",
								length,
								last[2] - clash
							)
						)
					end
					clash += length
				end
			end
			beat:Steer()
			run(clock + 5)
			expect(beat:Stretch()).toBe(1)
		end)

		it("lifts in the last half second, comes home, and gives the land its band back", function()
			local c, Stage = client()
			local Music, Ring, Songs, Instruments =
				load(c, "Music"), load(c, "Ring"), load(c, "Songs"), load(c, "Instruments")
			for _, id in { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
				local ring = Ring.new(Music.new(Songs), id)
				ring:Set({ beat = 2.4, size = 3, heat = 1 })
				ring:Power()
				for step = 0, 16 * 16 - 1 do
					local parts = {}
					for _, note in ring:Step(step) do
						expect(Instruments[note.instrument] ~= nil).toBe(true)
						parts[note.part] = true
					end
					local place = step % 16
					if place == 13 or place == 14 then
						expect(parts.roll and parts.lift).toBe(true)
						expect(parts.tune == nil).toBe(true)
					elseif place == 15 then
						expect(parts.roll == nil and parts.tune == nil).toBe(true)
					end
				end
				ring:Over("won", 256)
				for step = 256, 256 + 33 do
					ring:Step(step)
				end
				expect(ring.Done).toBe(true)
			end
			-- Eight fights begin with a phrase, and no two of them alike.
			local begins, kinds = {}, 0
			for fight = 0, 7 do
				local ring = Ring.new(Music.new(Songs), "toon")
				ring._first = 2
				ring:Begin(37, fight)
				ring:Set({ beat = 2.2, size = 2, heat = 0.2 })
				local text = {}
				for step = 37, 37 + 4 * 16 do
					for _, note in ring:Step(step) do
						if note.part == "tune" or note.part == "third" then
							table.insert(text, note.instrument .. note.midi)
						end
					end
				end
				local word = table.concat(text, " ")
				kinds += if begins[word] then 0 else 1
				begins[word] = true
			end
			expect(kinds).toBe(8)
			Stage.World("toon")
			Stage.Band:Energy(0.4)
			c:Advance(1)
			Stage.Band:Ring({ closes = 2.4, beat = 2.4, size = 3, heat = 0 })
			c:Advance(2.4)
			Stage.Band:Ring({ closes = 2.4, beat = 2.4, size = 2, heat = 0.5 })
			expect(Stage.Band._ring ~= nil).toBe(true)
			Stage.Band:RingOver("won")
			c:Advance(1)
			Stage.Band:RingHold(true)
			c:Advance(3)
			Stage.Band:RingHold(false)
			expect(Stage.Band._ring).toBe(nil)
			c:Advance(3)
			Stage.Band:Ring({ closes = 1, beat = 2, size = 1 })
			Stage.Band:RingOver("lost")
			c:Advance(5)
			expect(Stage.Band._ring).toBe(nil)
		end)
	end)
end
