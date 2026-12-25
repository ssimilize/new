-- When nobody sleeps any more the sunrise goes on: over what is most worthwhile for her, never the same kind twice in a row.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local News = t.Shared("Caps", "News")
	local Firsts, Lands, Wonders, Calendar =
		t.Content("Firsts"), t.Content("Lands"), t.Content("Wonders"), t.Content("Calendar")
	local Tasks = t.Shared("Tasks", "Config")
	local SUN, DAY = Lands.DAY, 86400
	local START = (Firsts.sun(20000 * DAY + 8 * 3600) + 1 + Firsts.SUNRISE / 24) * SUN + 300

	local function item(kind: string, what: string, more: any?): any
		local one: any = { kind = kind, what = what, x = 0, z = 0 }
		for name, value in more or {} do
			one[name] = value
		end
		return one
	end

	describe("Caps, which news", function()
		it("never the kind of the last one, unless there is nothing else", function()
			local list = { item("wish", "a"), item("wish", "b"), item("again", "c") }
			expect(News.pick(list, {}, 1).kind).toBe("wish")
			expect(News.pick(list, { "wish a" }, 1).kind).toBe("again")
			expect(News.pick({ list[1], list[2] }, { "wish a" }, 1).what).toBe("b")
			expect(News.pick({}, {}, 1)).toBe(nil)
		end)

		it("gives every kind its turn, however much another one is worth", function()
			local list, shown, count = {}, {}, {}
			for kind in News.WORTH do
				for n = 1, 40 do
					table.insert(list, item(kind, "n" .. n))
				end
			end
			local kinds = 0
			for _ in News.WORTH do
				kinds += 1
			end
			for sun = 1, 8 * kinds do
				local one = News.pick(list, shown, sun)
				expect(#shown == 0 or string.match(shown[#shown], "^%S+") ~= one.kind).toBe(true)
				expect(table.find(shown, News.key(one))).toBe(nil)
				News.show(shown, News.key(one))
				expect(#shown <= News.KEEPS).toBe(true)
				count[one.kind] = (count[one.kind] or 0) + 1
			end
			for kind in News.WORTH do
				expect((count[kind] or 0) >= 6).toBe(true)
			end
		end)

		it("what counts more goes first, between equals the seed, and the same seed says the same", function()
			local list = { item("flag", "x", { worth = 0.1 }), item("flag", "y", { worth = 1 }) }
			local first = { x = 0, y = 0 }
			for seed = 1, 200 do
				local one = News.pick(list, {}, seed)
				expect(News.pick(list, {}, seed)).toBe(one)
				first[one.what] += 1
			end
			expect(first.y > 190).toBe(true)
			list[1].worth = 1
			first = { x = 0, y = 0 }
			for seed = 1, 200 do
				first[News.pick(list, {}, seed).what] += 1
			end
			expect(first.x > 60 and first.y > 60).toBe(true)
		end)

		it("every kind has a cap that can be sewn", function()
			local Rules = t.Shared("Caps", "Rules")
			for kind in News.WORTH do
				local row = News.cap({ id = "news " .. kind .. " something" })
				expect(Rules.band(row.cap[3]) ~= "dots").toBe(true)
			end
			expect(News.cap({ id = "race" })).toBe(Firsts.ById.race)
			expect(News.cap({ id = "news flag round_dog", cap = "race" })).toBe(Firsts.ById.race)
		end)
	end)

	-- Everybody in Firsts has been met; what is left to do comes from these neighbours.
	local function boot(options: any?)
		local w: any = {
			at = {},
			rose = {},
			wild = {},
			has = {},
			pages = {},
			flags = {},
			asks = {},
			next = nil,
			knows = {},
			base = { x = -600, y = 0, z = -600 }, -- where she is when she goes nowhere
		}
		w.memories = {}
		for _, one in t.Content("Memories").List do
			w.memories[one.id] = "toon 1 0"
		end
		local stubs: any = {
			Mount = {
				Where = function(_, player)
					return w.at[player]
				end,
				Near = function(_, player, x, z, reach)
					local at = w.at[player]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
			},
			Big = {
				Pool = function()
					return w.pool or 12
				end,
			},
			Friends = {
				List = function()
					return { "m1" }
				end,
				Team = function()
					return { "m1" }
				end,
				Get = function()
					return { line = "budling", stuff = "ink", memories = w.memories }
				end,
				Has = function(_, _, line)
					return w.all or w.has[line] == true
				end,
				HasPage = function(_, _, line, stuff)
					return w.pages[line .. "_" .. stuff] == true
				end,
			},
			Wild = {
				Near = function(_, x, z, reach)
					local list = {}
					for _, row in w.wild do
						if (row.x - x) ^ 2 + (row.z - z) ^ 2 < reach * reach then
							table.insert(list, row)
						end
					end
					return list
				end,
				Get = function(_, key)
					return w.wild[key]
				end,
				Waits = function(_, _, key)
					return w.wild[key].blanket == true
				end,
				Ready = function()
					return false
				end,
			},
			Tasks = {
				Flags = function()
					return w.flags
				end,
			},
			Hills = {
				Next = function()
					return w.next or { land = "toon", hill = 1 }
				end,
				Awake = function()
					return w.awake
				end,
				Knows = function(_, _, key)
					return w.knows[key] ~= false
				end,
			},
			Village = {
				Asks = function()
					return w.asks
				end,
			},
			Home = {
				Step = function()
					return 9
				end,
				Pieces = function()
					return { p1 = { x = 5, z = 6 } }
				end,
				Spot = function(_, _, x, z)
					return 552 + x, 117 + z
				end,
				Owner = function()
					return nil
				end,
			},
		}
		for name, stub in options or {} do
			stubs[name] = if type(stub) == "table" then stub else nil
		end
		w.h = t.TestKernel.new({ systems = { "caps" }, stubs = stubs, startTime = START })
		w.Caps = w.h:System("Caps")
		w.h.kernel.Bus:Subscribe("Caps.Rose", function(player, news)
			table.insert(w.rose, news)
			local save = w.h:Section(player, "Caps")
			expect(save.up == false).toBe(false)
		end)
		for _, places in Tasks.PLACES do -- every flag is won
			for _, place in places do
				w.flags[place.id] = { won = 7 }
			end
		end
		w.all = true
		function w.Now(): number
			return w.h.adapters.Clock.Now()
		end
		function w.Join(user: number)
			local p = w.h:Join(user)
			w.at[p] = w.base
			local save = w.h:Section(p, "Caps")
			for _, row in Firsts.List do
				save.woken[row.id], save.been[row.id] = 0, true
			end
			for _, row in t.Content("Opening").List do
				save.calls[row.id] = 0
			end
			for land in Wonders.ById do
				save.knows["wonder " .. land] = true
			end
			return p
		end
		function w.Go(p)
			local up = w.Caps:Up(p)
			w.at[p] = { x = up.x + 30, y = 0, z = up.z }
			w.h:Advance(1)
			w.at[p] = w.base
		end
		function w.Done(p, topic, news)
			w.h.kernel.Bus:Publish(topic, p, news)
		end
		function w.Meet(key, line, stuff, x, z, more)
			local row = { key = key, line = line, stuff = stuff, size = 1, x = x, z = z }
			for name, value in more or {} do
				row[name] = value
			end
			w.wild[key] = row
		end
		return w
	end

	describe("Caps, after the last sleeper", function()
		it("nothing to do is nothing in the sky", function()
			local w = boot()
			w.Join(1)
			w.h:Advance(2 * SUN)
			expect(#w.rose).toBe(0)
		end)

		it(
			"hangs over a wild one of a family she lacks, walks with it, and comes down when it is hers",
			function()
				local w = boot()
				w.all = false
				w.Meet("a", "staticat", "ink", 200, 100)
				w.Meet("b", "budling", "ink", 300, 100)
				w.Meet("c", "inklet", "ink", 300, 140, { blanket = true })
				w.Meet("d", "cometkit", "ink", 300, 180, { way = "race" })
				w.Meet("e", "bubblin", "jelly", 20, 1300, { size = 3 })
				for _, line in t.Content("Lines").List do
					w.has[line.id] = line.id ~= "staticat" and line.id ~= "inklet" and line.id ~= "bubblin"
				end
				w.pages.budling_ink = true
				local p = w.Join(1)
				w.h:Advance(2)
				expect(w.Caps:Up(p)).toEqual({
					id = "news family staticat",
					land = "toon",
					x = 200,
					z = 100,
					key = "a",
				})
				w.wild.a.x = 260
				w.h:Advance(6)
				expect(w.Caps:Up(p).x).toBe(260)
				expect(w.Caps:Up(p).key).toBe("a")
				w.Done(p, "Friends.Page", { line = "staticat", stuff = "ink" })
				expect(w.Caps:Up(p)).toBe(nil)
				w.has.staticat, w.pages.staticat_ink = true, true
				w.h:Advance(2 * SUN)
				expect(#w.rose).toBe(1)
			end
		)

		it(
			"another one of the family takes its place when the herd goes to bed; when all sleep, something else",
			function()
				local w = boot()
				w.all = false
				for _, line in t.Content("Lines").List do
					w.has[line.id] = line.id ~= "staticat"
				end
				w.Meet("a", "staticat", "ink", 200, 100)
				w.Meet("b", "staticat", "ink", -200, 400)
				local p = w.Join(1)
				w.h:Advance(2)
				local first = w.Caps:Up(p).key
				w.wild[first] = nil
				w.h:Advance(12)
				expect(w.Caps:Up(p).key).toBe(if first == "a" then "b" else "a")
				w.wild = {}
				w.flags.round_dog.won = 1
				w.h:Advance(40)
				expect(w.Caps:Up(p).id).toBe("news flag round_dog")
				expect(w.Caps:Up(p).cap).toBe("race")
			end
		)

		it("a page: the same family in a stuff she does not have", function()
			local w = boot()
			w.pages.budling_ink = true
			w.Meet("a", "budling", "ink", 200, 100)
			w.Meet("b", "budling", "jelly", 100, 1400)
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news page budling_jelly")
		end)

		it("a flag that is not hers, until she has it", function()
			local w = boot()
			w.flags.big_pan.won = 5
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news flag big_pan")
			w.Done(p, "Tasks.Done", { task = "round_dog", kind = "race" })
			expect(w.Caps:Up(p) ~= nil).toBe(true)
			w.Done(p, "Tasks.Done", { task = "big_pan", kind = "sumo" })
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("the wonder of today in a land where she has not seen one, never one of another day", function()
			local w = boot()
			local p = w.Join(1)
			local lands = Wonders.of(Calendar.day(START))
			local save = w.h:Section(p, "Caps")
			save.knows = {}
			w.h:Advance(2)
			local land = string.match(w.Caps:Up(p).id, "^news wonder (%a+)$")
			expect(table.find(lands, land) ~= nil).toBe(true)
			w.Done(p, "Hills.WonderSeen", { land = land, first = true })
			expect(w.Caps:Up(p)).toBe(nil)
			expect(save.knows["wonder " .. land]).toBe(true)
		end)

		it("the Hill the next gong wakes, if she has never helped it, until it lies down again", function()
			local w = boot()
			w.knows.g_plush_2 = false
			w.knows.g_toon_3 = false
			w.next = { land = "plush", hill = 2 }
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news hill g_plush_2")
			expect(w.Caps:Up(p).land).toBe("plush")
			w.next, w.awake = { land = "jelly", hill = 1 }, { key = "g_plush_2" }
			w.h:Advance(60)
			expect(w.Caps:Up(p).id).toBe("news hill g_plush_2")
			w.awake = nil
			w.h:Advance(40)
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("a golden thing she has never touched", function()
			local w = boot()
			local p = w.Join(1)
			local Land = w.h.kernel
			expect(Land ~= nil).toBe(true)
			w.Done(p, "Land.Touched", { recipe = "toon/bale", size = 0 })
			expect(w.h:Section(p, "Caps").knows["gold toon/bale"]).toBe(true)
		end)

		it("the wish of a guest that her lights can fill, and none whose moment has not come", function()
			local w = boot()
			w.pool = 3
			w.asks = {
				g1 = { wish = "tub", slot = "p1", size = 2 },
				g2 = { wish = "tower", size = 3 },
				g3 = { wish = "rain", wait = true },
				g4 = { wish = "bench", met = 5 },
			}
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news wish tub")
			expect(w.Caps:Up(p).x).toBe(557)
			w.Done(p, "Village.Fitted", { wish = "tub" })
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("a first time one of her three has not had: where that kind of thing stands", function()
			local w = boot()
			w.memories.race = nil
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news memory race")
			w.Done(p, "Friends.Remembered", { id = "m1", kind = "race" })
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("a look only as long as its weather hangs over that wild one", function()
			local coat = "clear"
			local w = boot({
				Land = {
					WeatherAt = function()
						return coat
					end,
				},
			})
			w.h:System("Friends").Worn = function(_, _, line, look)
				return line == "budling" and look == "golden"
			end
			w.Meet("a", "budling", "ink", 200, 100)
			w.pages.budling_ink = true
			local p = w.Join(1)
			coat = "rainbow"
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news look budling_rainbow")
			w.h:Advance(40)
			expect(w.Caps:Up(p).id).toBe("news look budling_rainbow")
			coat = "clear"
			w.h:Advance(40)
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it(
			"a place she knows under a great weather she has never won it in, once for each weather",
			function()
				local coat, toon, dog = "clear", t.Content("Lands").ById.toon, nil :: any
				for _, place in Tasks.PLACES.toon do
					dog = if place.id == "round_dog" then place else dog
				end
				local w = boot({
					Land = {
						WeatherAt = function(_, x, z)
							return if x == dog.x + toon.x and z == dog.z + toon.z then coat else "clear"
						end,
					},
				})
				local p = w.Join(1)
				local save = w.h:Section(p, "Caps")
				w.Done(p, "Tasks.Done", { task = "round_dog", kind = "race", land = "toon" })
				expect(save.stripes.round_dog).toBe(nil) -- under a clear sky
				coat = "golden"
				w.h:Advance(2)
				expect(w.Caps:Up(p).id).toBe("news stripe round_dog_golden")
				w.Done(p, "Tasks.Done", { task = "round_dog", kind = "race", land = "toon" })
				expect(w.Caps:Up(p)).toBe(nil)
				expect(save.stripes.round_dog > 0).toBe(true)
				w.h:Advance(2 * SUN)
				for _, up in w.rose do
					expect(up.id == "news stripe round_dog_golden" and up ~= w.rose[1]).toBe(false)
				end
				local one = save.stripes.round_dog
				coat = "rainbow"
				w.Done(p, "Tasks.Done", { task = "round_dog", kind = "race", land = "toon" })
				expect(save.stripes.round_dog > one).toBe(true)
			end
		)

		it("tonight's giant and a need of a Hill she has never met, only while they are there", function()
			local giant, care = nil, nil
			local w = boot({
				Dusk = {
					Now = function()
						return giant
					end,
				},
				Care = {
					Now = function(_, land)
						return if land == "toon" then care else nil
					end,
				},
			})
			local p = w.Join(1)
			local save = w.h:Section(p, "Caps")
			for id in save.woken do
				save.last[id] = 999
			end
			giant = { giant = "angler", land = "toon" }
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news giant angler")
			w.Done(p, "Dusk.Gone", { giant = "angler", land = "toon", share = 1 })
			expect(w.Caps:Up(p)).toBe(nil)
			expect(save.knows["giant angler"]).toBe(true)
			care = { key = "g_toon_1", kind = "bath", stage = "asks" }
			w.h:Advance(2 * SUN)
			expect(w.Caps:Up(p).id).toBe("news need g_toon_1_bath")
			care = { key = "g_toon_1", kind = "bath", stage = "shines" }
			w.h:Advance(40)
			expect(w.Caps:Up(p)).toBe(nil)
			care = { key = "g_toon_1", kind = "bath", stage = "asks" }
			w.Done(p, "Care.Done", { key = "g_toon_1", kind = "bath", land = "toon" })
			w.h:Advance(2 * SUN)
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("two used-up things a day at most, but never the same kind twice for it", function()
			local flag = { kind = "flag", what = "a", x = 0, z = 0 }
			local fire = { kind = "fire", what = "toon", x = 0, z = 0 }
			expect(News.pick({ flag, fire }, {}, 1).kind).toBe("flag")
			expect(News.pick({ flag, fire }, {}, 1, true).kind).toBe("fire")
			expect(News.pick({ flag, fire }, { "fire plush" }, 1, true).kind).toBe("flag")
			expect(News.pick({ flag }, {}, 1, true).kind).toBe("flag")
			expect({ News.daily(0), News.daily(29), News.daily(30) }).toEqual({ 2, 2, 1 })
			expect({ News.daily(3, 14), News.daily(3, 15), News.daily(3, 90) }).toEqual({ 2, 3, 8 })
			expect({ News.daily(20, 90), News.daily(40, 52), News.daily(40, 90) }).toEqual({ 4, 1, 2 })
			expect(#News.near({ flag, fire }, 0, 300)).toBe(2)
			expect(#News.near({ flag, fire }, 0, 301)).toBe(0)
			expect(News.near({ flag, fire }, 0, 0, true)).toEqual({ fire })
			-- What she does again is another game each time.
			local bath, race = { kind = "again", what = "bath" }, { kind = "again", what = "race" }
			expect(News.pick({ bath, race }, { "again bath" }, 1).what).toBe("race")
		end)

		it("comes down when she is there, never the same kind twice in a row, for weeks", function()
			local w = boot()
			local p = w.Join(1)
			for _, one in w.flags do
				one.won = 1
			end
			w.memories = {}
			w.Meet("a", "budling", "ink", 200, 100)
			for sun = 1, 40 do
				w.h:Advance(SUN)
				expect(#w.rose >= sun).toBe(true)
				w.Go(p)
				expect(w.Caps:Up(p)).toBe(nil)
			end
			local last
			for _, up in w.rose do
				local kind = string.match(up.id, "^news (%S+)") or up.id -- what she does again is each time another game
				expect(kind == last and not up.near).toBe(false) -- one she finds may be, where there is nothing else
				last = kind
			end
			expect(#w.h:Section(p, "Caps").shown <= News.KEEPS).toBe(true)
			for id in w.h:Section(p, "Caps").been do
				expect(Firsts.ById[id] ~= nil).toBe(true) -- the book of the sleepers stays what it is
			end
		end)

		-- Seven evenings of 52 minutes. She goes to every cap, needs a minute for the way, and nothing else is ever new to her.
		local function week(w, p, minutes: number, came: ((number) -> ())?): number
			local longest, news = 0, 0
			local function new()
				longest = math.max(longest, w.Now() - news)
				news = w.Now()
			end
			w.h.kernel.Bus:Subscribe("Caps.Rose", new)
			for _ = 1, 7 do
				news = w.Now()
				local way = 0
				for second = 1, minutes * 60 do
					if not w.Caps:Up(p) then -- she strolls through the meadow
						local turn = second * 14 / 450
						w.at[p] = { x = 450 * math.cos(turn), y = 0, z = 450 * math.sin(turn) }
					end
					w.h:Advance(1)
					way = if w.Caps:Up(p) then way + 1 else 0
					if way >= 60 then
						w.Go(p)
						way = 0
					end
					if came then
						came(second)
					end
				end
				new()
				p = w.h:Rejoin(p, DAY - minutes * 60)
				w.at[p] = w.base
			end
			return longest
		end

		it("never longer than six minutes without a cap, seven evenings of 52 minutes (DAY7)", function()
			local w = boot()
			local p = w.Join(1)
			local save = w.h:Section(p, "Caps")
			save.woken, save.been = {}, {}
			for _, one in w.flags do
				one.won = 1
			end
			w.memories = {}
			w.Meet("a", "budling", "ink", 200, 100)
			save.sun = Firsts.sun(START) - 1
			expect(week(w, p, 52) <= 360).toBe(true)
		end)

		it(
			"nor in seven evenings of 90 when only what is used up once is left: the daily limit gives way",
			function()
				local w = boot()
				local p = w.Join(1)
				for _, one in w.flags do
					one.won = 1
				end
				w.h:Section(p, "Caps").sun = Firsts.sun(START) - 1
				expect(week(w, p, 90) <= 360).toBe(true)
				local days = 7
				expect(#w.rose > days * News.daily(6, 90)).toBe(true)
			end
		)

		it(
			"does not hurry whoever finds something by herself, and the sun is only ever one behind",
			function()
				local w = boot()
				w.base = { x = 0, y = 0, z = 0 } -- in the middle of everything
				w.memories = {}
				local p = w.Join(1)
				local save = w.h:Section(p, "Caps")
				for _, one in w.flags do
					one.won = 1
				end
				w.h:Advance(2)
				w.Go(p)
				expect(#w.rose).toBe(1)
				for _ = 1, 3 do -- a friend every four minutes
					w.h:Advance(240)
					w.Done(p, "Friends.Page", { line = "budling", stuff = "ink" })
				end
				expect(#w.rose).toBe(1)
				w.h:Advance(290)
				local before = #w.rose
				w.h:Advance(15)
				expect(#w.rose).toBe(before + 1)
				for _ = 1, 3 do
					w.Go(p)
					w.h:Advance(305)
				end
				expect(save.sun <= Firsts.sun(w.Now()) + 1).toBe(true)
				w.Go(p)
				w.Done(p, "Tasks.Done", { task = "round_dog", kind = "race" }) -- known, nothing new
				w.h:Advance(110)
				expect(w.Caps:Up(p)).toBe(nil) -- she has time for what she has come to
			end
		)

		it(
			"one hangs in the sky with the sunrise, all others are found where she walks (no list of chores)",
			function()
				local w = boot()
				local toon = Lands.ById.toon
				w.base = { x = toon.x, y = 0, z = toon.z }
				local p = w.Join(1)
				for _, one in w.flags do
					one.won = 1
				end
				w.memories = {}
				w.h:Advance(2)
				expect(w.rose[1].near).toBe(nil)
				w.Go(p)
				local far, found = 1, 0
				for _ = 1, 8 do
					local before = #w.rose
					w.h:Advance(310)
					local up = w.Caps:Up(p)
					expect(#w.rose - before <= 1).toBe(true)
					if up and up.near then
						found += 1
						expect((up.x - w.base.x) ^ 2 + (up.z - w.base.z) ^ 2 <= News.FINDS ^ 2).toBe(true)
					elseif up then
						far += 1
					end
					if up then
						w.Go(p)
					end
				end
				expect(found >= 3).toBe(true)
				expect(far <= 1 + math.ceil(8 * 311 / SUN)).toBe(true)
			end
		)

		it("one she has found is gone when she walks on, and then the sun has its turn", function()
			local w = boot()
			w.Meet("a", "budling", "jelly", 200, 100)
			w.flags.big_pan.won = 1
			local p = w.Join(1)
			w.h:Advance(2)
			w.Go(p)
			w.flags.big_pan.won = 7
			w.pages.budling_ink = true
			w.at[p] = { x = 0, y = 0, z = 100 }
			w.h:Advance(320)
			local up = w.Caps:Up(p)
			expect(up.id).toBe("news page budling_jelly")
			expect(up.near).toBe(true)
			w.at[p] = { x = -250, y = 0, z = 100 } -- farther than FINDS, nearer than LEAVES
			w.h:Advance(60)
			expect(w.Caps:Up(p).id).toBe(up.id)
			w.at[p] = w.base
			w.h:Advance(40)
			expect(w.Caps:Up(p)).toBe(nil)
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).near).toBe(nil)
		end)

		it("a golden thing in another body, the smallest first, only one she can be", function()
			local toon = Lands.ById.toon
			local w = boot({
				Land = {
					WeatherAt = function()
						return "clear"
					end,
					All = function(_, land)
						return if land == "toon"
							then { { natural = true, recipe = "toon/bale", x = toon.x + 200, z = toon.z } }
							else {}
					end,
				},
			})
			w.pool = 3 -- a house, no hill
			local p = w.Join(1)
			w.Done(p, "Land.Touched", { recipe = "toon/bale", size = 1 })
			for _, size in { 0, 2 } do
				w.h:Advance(SUN)
				expect(w.Caps:Up(p).id).toBe("news body toon/bale_" .. size)
				w.Done(p, "Land.Touched", { recipe = "toon/bale", size = size })
				expect(w.Caps:Up(p)).toBe(nil)
			end
			w.h:Advance(2 * SUN)
			expect(w.Caps:Up(p)).toBe(nil)
			w.pool = 12
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).id).toBe("news body toon/bale_3")
		end)

		it(
			"a family beaten the way it loves: only with love, only a wild one, only in a body she can be",
			function()
				local w = boot({ Ring = {} })
				w.pages.cometkit_ink, w.pages.budling_ink = true, true
				w.Meet("a", "cometkit", "ink", 200, 100) -- loves a hill
				w.Meet("b", "budling", "ink", 300, 100) -- a kitten
				w.pool = 3
				local p = w.Join(1)
				w.h:Advance(2)
				expect(w.Caps:Up(p).id).toBe("news love budling")
				local function over(more)
					local news: any = { won = true, loved = true, kind = "wild", foe = { line = "budling" } }
					for name, value in more do
						news[name] = value
					end
					w.Done(p, "Ring.Over", news)
				end
				over({ loved = false })
				over({ won = false })
				over({ kind = "rival" })
				expect(w.Caps:Up(p) ~= nil).toBe(true)
				over({})
				expect(w.Caps:Up(p)).toBe(nil)
				expect(w.h:Section(p, "Caps").knows["love budling"]).toBe(true)
				w.h:Advance(SUN)
				expect(w.Caps:Up(p)).toBe(nil)
			end
		)

		it("the rule of the cups this week, until its patch is on her belt", function()
			local rule: any = 5
			local w = boot({
				Folk = {
					Rule = function()
						return rule
					end,
				},
			})
			w.h:System("Friends").List = function()
				return { "m1", "m1", "m1" }
			end
			w.Caps:Register("cup", function()
				return { x = 200, z = 100 }
			end)
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news patch r5")
			rule = nil
			w.Done(p, "Folk.Patch", { law = 5, n = 1 })
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("a page in another coat, only while that weather hangs there", function()
			local coat = "rainbow"
			local w = boot({
				Land = {
					WeatherAt = function(_, x, z)
						return if x == 200 and z == 100 then coat else "clear"
					end,
				},
			})
			local Friends = w.h:System("Friends")
			Friends.Worn = function() -- somebody of this family has worn it, in another stuff
				return true
			end
			Friends.HasPage = function(_, _, line, stuff, look)
				return w.pages[line .. "_" .. stuff .. (if look then "_" .. look else "")] == true
			end
			w.pages.budling_ink = true
			w.Meet("a", "budling", "ink", 200, 100)
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news coat budling_ink_rainbow")
			w.Done(p, "Friends.Page", { line = "budling", stuff = "ink", look = "golden" })
			expect(w.Caps:Up(p) ~= nil).toBe(true)
			w.Done(p, "Friends.Page", { line = "budling", stuff = "ink", look = "rainbow" })
			expect(w.Caps:Up(p)).toBe(nil)
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).id).toBe("news coat budling_ink_rainbow")
			coat = "clear"
			w.h:Advance(40)
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("at home: a toy she has never built, and a place hers would dream of", function()
			local toy: any, fresh = "toon/bale", { "sugar" }
			local w = boot({
				Dreams = {
					Fresh = function()
						return fresh
					end,
				},
			})
			w.h:System("Home").Unbuilt = function()
				return toy
			end
			local p = w.Join(1)
			w.h:Advance(2)
			local first = w.Caps:Up(p).id
			local function both()
				local id = w.Caps:Up(p).id
				if id == "news toy toon/bale" then
					w.Done(p, "Home.Placed", { recipe = "toon/bale" })
					toy = nil
				else
					expect(id).toBe("news dream sugar")
					w.Done(p, "Dreams.Began", { place = "sugar" })
					fresh = {}
				end
				expect(w.Caps:Up(p)).toBe(nil)
			end
			both()
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).id == first).toBe(false)
			both()
			w.h:Advance(SUN)
			expect(w.Caps:Up(p)).toBe(nil)
		end)

		it("one she has walked past comes back between the others", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Section(p, "Caps").woken.race = nil
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("race")
			w.Go(p)
			w.flags.big_pan.won = 1
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).id).toBe("news flag big_pan")
		end)

		it("somebody else may know one more, and a neighbour that breaks hurts nobody", function()
			local w = boot()
			w.Caps:RegisterNews("again", function()
				return { { what = "mine", x = 300, z = 300 } }
			end)
			w.asks = setmetatable({}, {
				__iter = function()
					error("broken")
				end,
			})
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news again mine")
			expect(function()
				w.Caps:RegisterNews("nothing", function() end)
			end).toThrow()
		end)

		it("needs none of the neighbours", function()
			local w =
				boot({ Friends = true, Wild = true, Tasks = true, Hills = true, Village = true, Big = true })
			w.Join(1)
			w.h:Advance(2 * SUN)
			expect(#w.rose).toBe(0)
		end)
	end)
end
