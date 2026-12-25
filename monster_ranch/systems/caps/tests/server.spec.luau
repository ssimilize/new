-- Every sunrise wakes somebody: one at a time, one a day for whoever comes for a quarter of an hour, never one she has met already.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Caps", "Rules")
	local Firsts, Lands = t.Content("Firsts"), t.Content("Lands")
	local SUN, DAY = Lands.DAY, 86400
	-- Soon after 08:00 UTC, five minutes of the land after a sunrise.
	local START = (Firsts.sun(20000 * DAY + 8 * 3600) + 1 + Firsts.SUNRISE / 24) * SUN + 300

	local function boot(options: any?)
		local o = options or {}
		local w = {
			at = {},
			pool = 3,
			friends = 1,
			step = 1,
			did = {},
			home = {},
			rose = {},
			woke = {},
			ever = {},
			asked = 0,
		}
		local stubs = {
			Mount = {
				Where = function(_, player)
					w.asked += 1
					return w.at[player]
				end,
				Near = function(_, player, x, z, reach)
					w.asked += 1
					local at = w.at[player]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
			},
		}
		if not o.bare then
			stubs.Big = {
				Pool = function()
					return w.pool
				end,
			}
			stubs.Friends = {
				List = function()
					return table.create(w.friends, "f1")
				end,
				Get = function()
					return { memories = { fight = "toon 1 0" } }
				end,
			}
			stubs.Home = {
				Step = function()
					return w.step
				end,
				Pieces = function()
					return {}
				end,
				Spot = function()
					return nil
				end,
				Owner = function(_, x)
					for player, at in w.at do
						if w.home[player] and at.x == x then
							return player
						end
					end
					return nil
				end,
			}
			stubs.Story = {
				Did = function(_, player)
					return w.did[player.UserId] == true
				end,
				Hearts = function()
					return 0
				end,
			}
			stubs.Tasks = {
				Ever = function(_, _, kind)
					return w.ever[kind] == true
				end,
			}
		end
		for name, stub in o.stubs or {} do
			stubs[name] = if stubs[name] then setmetatable(stub, { __index = stubs[name] }) else stub
		end
		w.h = t.TestKernel.new({ systems = { "caps" }, stubs = stubs, startTime = START })
		w.Caps = w.h:System("Caps")
		w.h.kernel.Bus:Subscribe("Caps.Rose", function(player, news)
			table.insert(w.rose, { user = player.UserId, id = news.id, land = news.land })
		end)
		w.h.kernel.Bus:Subscribe("Caps.Woke", function(_, news)
			table.insert(w.woke, news)
		end)
		function w.Join(user: number, housed: boolean?)
			w.did[user] = housed ~= false
			local p = w.h:Join(user)
			w.at[p] = { x = -600, y = 0, z = -600 }
			return p
		end
		function w.Come(p)
			local up = w.Caps:Up(p)
			w.at[p] = { x = up.x + 30, y = 0, z = up.z }
			w.h:Advance(1)
			w.at[p] = { x = -600, y = 0, z = -600 }
		end
		-- She plays, and finds something new by herself every three minutes: no cap hurries.
		function w.Play(p, seconds: number)
			while seconds > 0 do
				w.Done(p, "Friends.Page", { line = "budling", stuff = "ink" })
				w.h:Advance(math.min(seconds, 180))
				seconds -= 180
			end
		end
		function w.Done(p, topic, news)
			w.h.kernel.Bus:Publish(topic, p, news or {})
		end
		return w
	end

	describe("Caps, the first one", function()
		it("flies two minutes after her house stands, and not before", function()
			local w = boot()
			local p = w.Join(1, false)
			w.h:Advance(600)
			expect(#w.rose).toBe(0)
			w.did[1] = true
			w.h:Advance(Firsts.AFTER_HOUSE - 5)
			expect(#w.rose).toBe(0)
			w.h:Advance(10)
			expect(#w.rose).toBe(1)
			expect(w.Caps:Up(p).id).toBe(Firsts.List[1].id)
			expect(w.Caps:Up(p).land).toBe(Firsts.List[1].land)
		end)

		it("flies at once for whoever had a house before there were caps", function()
			local w = boot()
			w.Join(1)
			w.h:Advance(2)
			expect(#w.rose).toBe(1)
		end)

		it("needs none of the other systems to run", function()
			local w = boot({ bare = true })
			local p = w.Join(1)
			w.h:Advance(3 * SUN)
			expect(#w.rose).toBe(0) -- without tasks nothing has a place
			w.Caps:Register("stalk", function()
				return { x = 100, z = 100 }
			end)
			w.h:Advance(SUN)
			expect(w.Caps:Up(p).id).toBe("stalk")
		end)
	end)

	describe("Caps, every sunrise", function()
		it("twenty sunrises without playing brings one, and it waits", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Advance(8 * 3600) -- twenty sunrises
			expect(#w.rose).toBe(1)
			expect(w.Caps:Up(p).id).toBe(w.rose[1].id)
		end)

		it("comes down when she is there; the next sunrise brings the next one, played or not", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Advance(2)
			local first = w.Caps:Up(p).id
			w.Come(p)
			expect(w.Caps:Up(p)).toBe(nil)
			expect(w.h:Section(p, "Caps").been).toEqual({ [first] = true })
			expect(#w.woke).toBe(0)
			w.Play(p, SUN / 2)
			expect(#w.rose).toBe(1)
			w.Play(p, SUN / 2)
			expect(#w.rose).toBe(2)
			expect(w.rose[2].id ~= first).toBe(true)
		end)

		-- Twelve days of 900 seconds, 280 of them at home; she always goes to her cap at once. `late` moves the visits against the sunrise.
		local function visits(late: number): any
			local w = boot()
			w.pool, w.friends, w.step = 99, 9, 9
			for _, row in Firsts.List do -- enough for all these days, however the list grows
				w.Caps:Register(row.id, function()
					return { x = 100, z = 100 }
				end)
			end
			local p = w.Join(1)
			w.h:Advance(2)
			w.Come(p)
			w.Play(p, late)
			local days = {}
			for n = 1, 12 do
				local before = #w.rose
				p = w.h:Rejoin(p, DAY - 900)
				w.home[p], w.at[p] = true, { x = 500 + n, y = 0, z = 0 }
				w.h:Advance(280)
				expect(#w.rose <= before + 1).toBe(true) -- she is still at home; only if the sun rises just then
				w.home[p], w.at[p] = nil, { x = -600, y = 0, z = -600 }
				w.h:Advance(2)
				expect(#w.rose).toBe(before + 1)
				w.Come(p)
				w.Play(p, 900 - 283)
				days[n] = #w.rose - before
			end
			local seen = {}
			for _, one in w.rose do
				expect(seen[one.id]).toBe(nil)
				seen[one.id] = true
			end
			return days
		end

		it("a quarter of an hour a day brings exactly one a day, as soon as she leaves her ranch", function()
			expect(visits(600)).toEqual(table.create(12, 1))
			expect(visits(0)).toEqual(table.create(12, 1)) -- also when the sun rises while she plays
		end)

		it(
			"the first of a new day is the one of the next sunrise: that one brings none, the one after it does",
			function()
				local w = boot()
				local p = w.Join(1)
				w.h:Advance(2)
				w.Come(p)
				p = w.h:Rejoin(p, DAY)
				w.at[p] = { x = -600, y = 0, z = -600 }
				w.h:Advance(2)
				expect(#w.rose).toBe(2)
				w.Come(p)
				w.Play(p, SUN)
				expect(#w.rose).toBe(2)
				w.Play(p, SUN)
				expect(#w.rose).toBe(3)
			end
		)

		it("leaving and coming back keeps the one that hangs", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Advance(2)
			local up = w.Caps:Up(p)
			p = w.h:Rejoin(p, DAY + 77)
			w.at[p] = { x = -600, y = 0, z = -600 }
			w.h:Advance(60)
			expect(w.Caps:Up(p)).toEqual(up)
			expect(#w.rose).toBe(1)
			expect(w.h:Client(p).profile.Caps.up).toEqual(up)
		end)

		it("two players have each their own", function()
			local w = boot()
			local a, b = w.Join(1), w.Join(2)
			w.Done(b, "Tasks.Done", { kind = Firsts.List[1].id })
			w.h:Advance(2)
			expect(w.Caps:Up(a).id ~= w.Caps:Up(b).id).toBe(true)
			local hers = w.Caps:Up(b)
			w.Come(a)
			expect(w.Caps:Up(a)).toBe(nil)
			expect(w.Caps:Up(b)).toEqual(hers)
		end)
	end)

	describe("Caps, whom they skip", function()
		it("what was done before never hangs, and what is done far from its cap takes it down", function()
			local w = boot()
			local p = w.Join(1)
			w.Done(p, "Tasks.Done", { kind = "race", task = "x" })
			w.Done(p, "Tasks.Done", { kind = "race", task = "x" })
			w.Done(p, "Tasks.Done", { kind = "hole" })
			expect(w.woke).toEqual({ { id = "race", n = 1 } })
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("herd") -- the next of the list that has a place and that three lights can do
			w.Done(p, "Tasks.Done", { kind = "herd" })
			expect(w.Caps:Up(p)).toBe(nil)
			expect(w.woke[2]).toEqual({ id = "herd", n = 2 })
		end)

		it("follows a place that moves, and gives another one when nobody knows it any more", function()
			local w = boot()
			local p = w.Join(1)
			w.Done(p, "Tasks.Done", { kind = "race" })
			w.Done(p, "Tasks.Done", { kind = "herd" })
			local spot = { x = 200, z = 200 }
			local lands = {}
			w.Caps:Register("stalk", function(_, land)
				table.insert(lands, land or "any")
				return spot
			end)
			w.h:Advance(2)
			expect(w.Caps:Up(p)).toEqual({ id = "stalk", land = "toon", x = 200, z = 200 })
			expect(lands[1]).toBe("toon") -- where the row wants it, first
			spot = { x = 260, z = 200 }
			w.h:Advance(6)
			expect(w.Caps:Up(p).x).toBe(260)
			spot = nil
			w.h:Advance(10)
			expect(w.Caps:Up(p).id).toBe("stalk") -- it may only be between two fires
			w.h:Advance(30)
			expect(w.Caps:Up(p).id ~= "stalk").toBe(true)
			expect(w.h:Section(p, "Caps").been).toEqual({})
		end)

		it("never one over a folded land, also when it has hung there for days", function()
			local w = boot()
			local p = w.Join(1)
			w.Done(p, "Tasks.Done", { kind = "race" })
			w.Done(p, "Tasks.Done", { kind = "herd" })
			w.Caps:Register("stalk", function()
				return { x = Lands.ById.moon.x, z = Lands.ById.moon.z }
			end)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id ~= "stalk").toBe(true)
			w.h:Section(p, "Caps").up =
				{ id = "stalk", land = "moon", x = Lands.ById.moon.x, z = Lands.ById.moon.z }
			w.h:Advance(6)
			expect(Lands.open(w.Caps:Up(p).land)).toBe(true)
		end)

		it("a neighbour that breaks hurts nobody", function()
			local w = boot()
			local p = w.Join(1)
			w.Done(p, "Tasks.Done", { kind = "race" })
			w.Done(p, "Tasks.Done", { kind = "herd" })
			w.Caps:Register("stalk", function()
				error("broken")
			end)
			w.h:Advance(2)
			expect(w.Caps:Up(p) ~= nil).toBe(true)
			expect(function()
				w.Caps:Register("nobody", function() end)
			end).toThrow()
		end)
	end)

	describe("Caps, before its day", function()
		it("what does not exist yet hangs nowhere, and on its day it calls and has the first cap", function()
			local Opening = t.Content("Opening")
			for _, row in Firsts.List do
				if not row.built or not row.opens then
					continue
				end
				local first = Opening.ById[row.opens].day
				for _, day in { first - 1, first } do
					Opening.pretend(day)
					local w = boot()
					w.pool, w.friends, w.step = 99, 9, 9
					w.Caps:Register(row.id, function()
						return { x = 100, z = 100 }
					end)
					local p = w.Join(1)
					local save = w.h:Section(p, "Caps")
					save.cups.n = 3
					for _, other in Firsts.List do
						if other ~= row then
							save.woken[other.id] = 0
						end
					end
					for _, other in Opening.List do
						if other.id ~= row.opens then
							save.calls[other.id] = 0
						end
					end
					p = w.h:Rejoin(p, day * DAY)
					w.at[p] = { x = -600, y = 0, z = -600 }
					w.h:Advance(2)
					local up, call = w.Caps:Up(p), w.Caps:Call(p)
					if day < first then
						expect(up == nil or up.id ~= row.id).toBe(true)
						expect(call).toBe(nil)
					else
						expect(up.id).toBe(row.id)
						expect(call).toEqual({ id = row.opens, day = day, x = 100, z = 100 })
					end
					Opening.pretend(nil)
				end
			end
		end)
	end)

	describe("Caps, on the day something opens", function()
		-- A game that opened on the day `zero`, and every row has a place.
		local function open(zero: number, fn: (any) -> ())
			local Opening = t.Content("Opening")
			local real = Opening.day
			Opening.day = function(unix)
				return (unix - zero * DAY) // DAY
			end
			local ok, problem = pcall(function()
				local w = boot()
				w.pool, w.friends, w.step = 99, 9, 9
				for _, row in Firsts.List do
					w.Caps:Register(row.id, function()
						return { x = 100, z = 100 }
					end)
				end
				fn(w)
			end)
			Opening.day = real
			if not ok then
				error(problem, 0)
			end
		end
		local function back(w, p, days: number): any
			p = w.h:Rejoin(p, days * DAY)
			w.at[p] = { x = -600, y = 0, z = -600 }
			w.h:Advance(2)
			return p
		end

		local function called(w, p): any
			local call = w.Caps:Call(p)
			return call and call.id
		end

		it("Suction Night is the next cap, with forty sleepers before it in the list", function()
			open(20000, function(w)
				local p = w.Join(1)
				w.h:Advance(2)
				w.Come(p)
				w.h:Section(p, "Caps").calls = { care = 3, dusk = 7 }
				p = back(w, p, 13)
				expect(w.Caps:Up(p).id ~= "night").toBe(true)
				w.Come(p)
				local before = 0
				for _, row in Firsts.List do
					if row.id == "night" then
						break
					end
					before += if row.built and not w.h:Section(p, "Caps").been[row.id] then 1 else 0
				end
				expect(before >= 40).toBe(true)
				p = back(w, p, 1)
				expect(called(w, p)).toBe("night")
				expect(w.Caps:Up(p).id).toBe("night")
				w.Come(p)
				expect(called(w, p)).toBe(nil) -- she is there: it has stopped calling
				w.h:Advance(2 * SUN)
				expect(w.Caps:Up(p) ~= nil and w.Caps:Up(p).id ~= "night").toBe(true) -- once; then the others go on
			end)
		end)

		it("away for a month: the large things call one at a time, three own days apart", function()
			open(20000, function(w)
				local p = w.Join(1)
				w.h:Advance(2)
				w.Come(p)
				p = back(w, p, 30)
				local list, seen = {}, {}
				for day = 30, 42 do
					local id = called(w, p)
					if id and not seen[id] then
						seen[id] = true
						table.insert(list, { day, id })
						expect(Firsts.ById[w.Caps:Up(p).id].opens).toBe(id)
						w.Come(p)
					end
					p = back(w, p, 1)
				end
				expect(#list >= 4).toBe(true)
				expect(list[1][1]).toBe(30)
				for i = 2, #list do
					expect(list[i][1] >= list[i - 1][1] + 3).toBe(true)
				end
				expect(w.h:Section(p, "Caps").calls[list[1][2]]).toBe(30)
			end)
		end)

		it(
			"one foot over the edge of a land that is still folded is no visit: the large things go on calling",
			function()
				open(20000, function(w)
					local p = w.Join(1)
					w.h:Advance(2)
					w.Come(p)
					p = w.h:Rejoin(p, 30 * DAY)
					local clay, plush = Lands.ById.clay, Lands.ById.plush
					expect(Lands.open("clay")).toBe(false)
					w.at[p] = { x = clay.x, y = 0, z = clay.z }
					w.h:Advance(3)
					expect(w.h:Section(p, "Caps").calls.clay).toBe(nil)
					expect(called(w, p) ~= nil).toBe(true)
					w.at[p] = { x = plush.x, y = 0, z = plush.z }
					w.h:Advance(3)
					expect(w.h:Section(p, "Caps").calls.clay).toBe(nil)
				end)
			end
		)

		it("what she has played already with others is ticked off, and one she ignores makes room", function()
			open(20000, function(w)
				local p = w.Join(1)
				w.h:Advance(2)
				w.Come(p)
				for _, row in Firsts.List do
					if row.opens == "care" then
						w.Done(p, row.when, row.with)
					end
				end
				p = back(w, p, 30)
				expect(called(w, p)).toBe("dusk")
				p = back(w, p, 1)
				expect(called(w, p)).toBe("dusk") -- it waits
				w.Come(p) -- another cap than that of dusk may hang, and she goes there
				p = back(w, p, 2)
				expect(called(w, p) ~= "dusk").toBe(true)
			end)
		end)

		it("whoever comes for the first time later begins with the race all the same", function()
			open(19900, function(w)
				local p = w.Join(1)
				w.h:Advance(2)
				expect(w.Caps:Up(p).id).toBe(Firsts.List[1].id)
			end)
		end)
	end)

	describe("Caps, who sleeps", function()
		it("every row that sleeps does so from the first second; everything else is awake", function()
			local w = boot()
			local p = w.Join(1, false)
			expect(next(Firsts.kinds()) ~= nil).toBe(true)
			for _, row in Firsts.List do
				expect(w.Caps:Awake(p, row.id)).toBe(Firsts.kinds()[row.id] == nil)
			end
			expect(w.Caps:Awake(p, "whatever")).toBe(true)
		end)

		it("awake because she came, because she did it, or did it before there were caps", function()
			local w = boot()
			w.ever.sumo = true
			local p = w.Join(1)
			expect(w.Caps:Awake(p, "sumo")).toBe(true)
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("race")
			expect(w.Caps:Awake(p, "race")).toBe(false) -- it hangs, she has not come yet
			w.Come(p)
			expect(w.Caps:Awake(p, "race")).toBe(true)
			expect(w.Caps:Awake(p, "seek")).toBe(false)
			w.Done(p, "Tasks.Done", { kind = "seek" })
			expect(w.Caps:Awake(p, "seek")).toBe(true)
		end)

		it("stamped awake, and that takes the next sunrise's place, once", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Advance(2)
			w.Come(p)
			expect(w.Caps:Wake(p, "bell")).toBe(true)
			expect(w.Caps:Awake(p, "bell")).toBe(true)
			expect(w.Caps:Wake(p, "bell")).toBe(false)
			expect(w.Caps:Wake(p, "hole")).toBe(false)
			expect(w.Caps:Wake(p, "bubble")).toBe(true) -- two in one day cost one sunrise
			w.Play(p, SUN)
			expect(#w.rose).toBe(1)
			w.Play(p, SUN)
			expect(#w.rose).toBe(2)
		end)

		it("stamped awake under its own cap takes the cap down", function()
			local w = boot()
			local p = w.Join(1)
			w.h:Advance(2)
			expect(w.Caps:Wake(p, "race")).toBe(true)
			expect(w.Caps:Up(p)).toBe(nil)
		end)
	end)

	-- Rows 2, 3, 10 and 11 of previews/reports/bugs_new_train.md
	describe("Caps, what a strict reader found", function()
		local Opening = t.Content("Opening")

		-- On a day on which everything built is open; all sleepers and all other large things are behind her.
		local function late(id: string?, options: any?): (any, any, any)
			local w = boot(options)
			w.pool, w.friends, w.step = 99, 9, 9
			local p = w.Join(1)
			local save = w.h:Section(p, "Caps")
			for _, row in Firsts.List do
				save.woken[row.id] = if row.opens and row.opens == id then nil else 0
			end
			for _, row in Opening.List do
				save.calls[row.id] = if row.id == id then nil else 0
			end
			save.cups.n = 9
			return w, p, save
		end
		local function back(w, p, days: number): any
			p = w.h:Rejoin(p, days * DAY)
			w.at[p] = { x = -600, y = 0, z = -600 }
			w.h:Advance(2)
			return p, w.h:Section(p, "Caps")
		end

		it("a wild one on another server has another number: the cap looks for the family again", function()
			local wild = {
				w_12 = { key = "w_12", line = "bubblin", stuff = "ink", size = 0, x = 400, z = 400 },
				w_3 = { key = "w_3", line = "budling", stuff = "ink", size = 0, x = 200, z = -300 },
			}
			local w, p, save = late(nil, {
				stubs = {
					Friends = {
						Has = function(_, _, line)
							return line ~= "budling"
						end,
					},
					Wild = {
						Near = function()
							return { wild.w_12, wild.w_3 }
						end,
						Get = function(_, key)
							return wild[key]
						end,
						Waits = function()
							return false
						end,
					},
				},
			})
			save.sun, save.day = 1, 1
			save.up = { id = "news family budling", land = "toon", x = -100, z = 100, key = "w_12" }
			p = back(w, p, 1)
			w.h:Advance(10)
			local up = w.Caps:Up(p)
			expect(up.id).toBe("news family budling")
			expect({ up.x, up.z, up.key }).toEqual({ 200, -300, "w_3" })
		end)

		it("a giant who is not there calls nobody; whoever comes too late has not been there", function()
			local w, p, save = late("dusk")
			local stands: any = nil
			w.Caps:Register("dusk", function()
				return stands
			end)
			p, save = back(w, p, 30)
			w.h:Advance(60)
			expect(w.Caps:Call(p)).toBe(nil)
			stands = { x = 100, z = 100 }
			w.h:Advance(35)
			expect(w.Caps:Call(p).id).toBe("dusk")
			expect(w.Caps:Up(p).id).toBe("dusk")
			stands = nil -- he goes home as she comes
			w.at[p] = { x = 110, y = 0, z = 100 }
			w.h:Advance(1)
			expect(save.been.dusk).toBe(nil)
			expect(w.Caps:Call(p).id).toBe("dusk")
			w.h:Advance(40)
			local up = w.Caps:Up(p)
			expect(up == nil or up.id ~= "dusk").toBe(true)
			w.at[p], stands = { x = -600, y = 0, z = -600 }, { x = 100, z = 100 }
			w.h:Advance(2 * SUN)
			if w.Caps:Up(p).id ~= "dusk" then
				w.Come(p)
				w.h:Advance(SUN)
			end
			expect(w.Caps:Up(p).id).toBe("dusk")
			w.Come(p)
			expect(save.been.dusk).toBe(true)
			expect(w.Caps:Call(p)).toBe(nil)
		end)

		it("long ago is counted from the last time, not from the first", function()
			local w, p, save = late()
			w.Caps:Register("bath", function()
				return { x = 100, z = 100 }
			end)
			local row = Firsts.ById.bath
			for id in save.woken do
				save.last[id] = 999 -- only this one can be long ago
			end
			save.last.bath, save.woken.bath = nil, 0
			p, save = back(w, p, 20)
			w.Done(p, row.when, row.with)
			expect(save.last.bath).toBe(20)
			local function hung(): boolean -- in six suns, going to each
				table.clear(w.rose)
				for _ = 1, 6 do
					w.h:Advance(SUN)
					if w.Caps:Up(p) then
						w.Come(p)
					end
				end
				for _, one in w.rose do
					if one.id == "bath" then
						return true
					end
				end
				return false
			end
			p, save = back(w, p, 2)
			expect(hung()).toBe(false)
			p = back(w, p, 1)
			expect(hung()).toBe(true)
		end)

		it("whoever is far below the land, in a train or a dream, is nowhere", function()
			local w, p, save = late()
			save.sun, save.day = 1, 1
			save.up = { id = "bath", land = "toon", x = 100, z = 100 }
			w.Caps:Register("bath", function()
				return { x = 100, z = 100 }
			end)
			w.at[p] = { x = 100, y = -400, z = 100 }
			w.h:Advance(10)
			expect(w.Caps:Up(p).id).toBe("bath")
			w.at[p] = { x = 100, y = 0, z = 100 }
			w.h:Advance(1)
			local up = w.Caps:Up(p)
			expect(up == nil or up.id ~= "bath").toBe(true)
		end)

		it(
			"a mouse hole does not put off the cap that ends a long quiet, and none flies while she is down there",
			function()
				local function quiet(way: any): number
					local w = boot()
					local p = w.Join(1)
					w.h:Advance(2)
					w.Come(p)
					w.Done(p, "Friends.Page", { line = "budling", stuff = "ink" })
					local n, seconds = #w.rose, 0
					while #w.rose == n and seconds < 1200 do
						w.at[p] = if way(seconds)
							then { x = -600, y = -400, z = -600 }
							else { x = -600, y = 0, z = -600 }
						w.h:Advance(1)
						seconds += 1
						if #w.rose > n then
							expect(w.at[p].y).toBe(0)
						end
					end
					return seconds
				end
				local plain = quiet(function()
					return false
				end)
				local holes = quiet(function(s)
					return s % 60 >= 50 -- ten seconds in every minute
				end)
				expect(plain <= 305).toBe(true)
				expect(holes > plain and holes <= plain * 1.2 + 15).toBe(true)
				expect(quiet(function()
					return true
				end)).toBe(1200)
			end
		)

		it("what has no cap and no land does not call", function()
			local rows, opened = {}, {}
			for _, row in Firsts.List do
				rows[row.opens or ""] = row.built
			end
			for _, row in Opening.List do
				local was = row.built
				row.built = true
				local w, p = late(row.id)
				for _, first in Firsts.List do
					w.Caps:Register(first.id, function()
						return { x = 100, z = 100 }
					end)
				end
				p = back(w, p, 200)
				local call = w.Caps:Call(p)
				if rows[row.id] then
					expect(row.id .. " " .. tostring(call and call.id)).toBe(row.id .. " " .. row.id)
				elseif not row.land then
					expect(row.id .. " " .. tostring(call)).toBe(row.id .. " nil")
				end
				if call then
					expect(type(call.x)).toBe("number")
					table.insert(opened, row.id)
				end
				row.built = was
			end
			expect(#opened >= 7).toBe(true)
		end)
	end)

	describe("Caps, what it costs", function()
		it(
			"two hundred players: two questions a second for each, and no choosing while something hangs",
			function()
				local w = boot()
				local chosen, next = 0, Firsts.next
				Firsts.next = function(state)
					chosen += 1
					return next(state)
				end
				for user = 1, 200 do
					w.Join(user)
				end
				w.h:Advance(30) -- the sun rises for all of them at once: twelve in a second
				local once = chosen
				w.asked = 0
				w.h:Advance(60)
				Firsts.next = next
				expect(#w.rose).toBe(200)
				expect(once).toBe(200)
				expect(chosen).toBe(200)
				expect(w.asked).toBe(200 * 2 * 60)
			end
		)
	end)

	describe("Caps, the rules", function()
		it("a cap is thirty pixels high from everywhere, on a phone and on a large screen", function()
			for _, high in { 320, 768, 1440 } do
				for _, far in { 60, 400, 2600 } do
					local tall = Rules.tall(far, 70, high)
					local pixels = tall / (2 * far * math.tan(math.rad(35))) * high
					expect(pixels > 28).toBe(true)
				end
			end
		end)

		it("asks the land the row wants first, then the nearest", function()
			local list =
				{ { id = "a", x = 0, z = 0 }, { id = "b", x = 100, z = 0 }, { id = "c", x = 300, z = 0 } }
			expect(Rules.lands(list, 90, 0)).toEqual({ "b", "a", "c" })
			expect(Rules.lands(list, 90, 0, "c")).toEqual({ "c", "b", "a" })
		end)

		it("every row has a band, and a pattern nobody knows is dots", function()
			local used = {}
			for _, row in Firsts.List do
				local band = Rules.band(row.cap[3])
				used[band] = true
				expect(table.find(Rules.Bands, band) ~= nil).toBe(true)
			end
			expect(Rules.band("something new")).toBe("dots")
			for _, band in Rules.Bands do
				expect(used[band]).toBe(true)
			end
		end)
	end)
end
