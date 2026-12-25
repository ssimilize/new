-- The gong for the whole server, with real big, land, bag and story. Who rides where is played by the bots.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Event = t.Shared("Hills", "Config"), t.Shared("Hills", "Event")
	local Wonders = t.Content("Wonders")
	local Bots = require("./bots")(t)
	local known = require("./Known")
	local row = Config.ByKey.g_toon_1

	local function world(count, pool, late)
		local w: any =
			{ at = {}, bots = {}, offers = {}, pages = {}, put = {}, over = {}, eggs = {}, remembered = 0 }
		local function key(p)
			return "m_" .. p.UserId .. "_1"
		end
		w.key = key
		local stubs = {
			Mount = {
				Where = function(_, p)
					return w.at[p]
				end,
				Lead = function(_, p)
					return key(p)
				end,
				Near = function(_, p, x, z, reach)
					local at = w.at[p]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
				Put = function(_, p, x, y, z, why)
					if why == "film" then -- the story begins her first film whenever it can: not here
						return
					end
					w.at[p] = w.at[p] or {}
					w.at[p].x, w.at[p].z, w.at[p].y = x, z, y
					w.put[p] = why
				end,
				Busy = function() end,
				Behind = function() end,
				Take = function() end,
				Give = function() end,
				Frames = function() end,
			},
			Friends = {
				List = function()
					return {}
				end,
				Team = function()
					return {}
				end,
				Out = function()
					return {}
				end,
				Whistle = function() end,
				Of = function() end,
				Has = function(_, _, line)
					return w.pages[line] ~= nil
				end,
				Worn = function(_, _, line, coat)
					return w.pages[line] ~= nil and w.pages[line][coat] == true
				end,
				Remember = function(_, _, kind)
					w.remembered += if kind == "hill" then 1 else 0
				end,
			},
			Hold = {
				Offer = function(_, p, one)
					if w.full then
						return false
					end
					table.insert(w.offers, { p, one })
					return true
				end,
			},
		}
		stubs.Caps = {
			Coming = function(_, id)
				w.asked = id
				return w.now ~= nil and w.now() < (w.runs or 0)
			end,
		}
		stubs.Nests = {
			Give = function(_, p, one)
				table.insert(w.eggs, { p, one })
			end,
		}
		local h = t.TestKernel.new({
			systems = { "big", "land", "bag", "story", "hills" },
			stubs = stubs,
			-- Three minutes before the gong with a wonder behind it; late: before the one after that, with a good quarter of an hour of peace.
			startTime = 1798200000 // Wonders.HOUR * Wonders.HOUR - 200 + (if late then Config.EVERY else 0),
		})
		w.h, w.Hills, w.Big, w.Land = h, h:System("Hills"), h:System("Big"), h:System("Land")
		w.Bag, w.Story = h:System("Bag"), h:System("Story")
		w.now = h.kernel.Clock.Unix
		w.Big:RegisterPurse("play", function()
			return pool or 3
		end)
		w.Big:RegisterKind("m", {
			Look = function(k)
				local user = tonumber(string.match(k, "^m_(%d+)_"))
				return {
					natural = 0,
					cap = 3,
					owner = user,
					purse = if w.hand then "hand" else "play",
					may = true,
				}
			end,
		})
		w.up = {}
		h.kernel.Bus:Subscribe("Hills.Up", function(_, detail)
			table.insert(w.up, detail)
			w.upAt = h.kernel.Clock.Unix()
		end)
		h.kernel.Bus:Subscribe("Hills.Over", function(p, detail)
			table.insert(w.over, { p, detail })
		end)
		w.players = {}
		local list = Bots.new(count, pool or 3, 4)
		for n = 1, count do
			local p = h:Join()
			known(h, p)
			w.players[n], w.bots[p] = p, list[n]
			w.at[p] = list[n]
		end
		-- One fifth of a second of everybody, through the real actions.
		function w.beat()
			local see, now = w.Hills:Awake(), h.kernel.Clock.Unix()
			for p, b in w.bots do
				if see and not w.idle then
					Bots.play(b, see, row, now, 0.2)
					if b.size ~= w.Big:Size(key(p)) then
						w.Big:SetSize(p, key(p), b.size)
					end
					b.since = (b.since or 0) + 0.2
					if b.pull > 0 and b.since >= 0.55 then
						h:Call(p, "Hills.Pull", { ms = 600 })
						b.since = 0
					end
				end
			end
			h:Advance(0.2)
		end
		function w.gong() -- the one of this row, whoever's turn it is
			w.Hills:Want(nil, row.land, row.n, Config.EVERY)
			h:Advance(w.Hills:Next().at - h.kernel.Clock.Unix() + 0.5)
		end
		return w, h
	end

	describe("Whom it knows", function()
		it(
			"remembers a wild one as tall as a hill that she has beaten, and in gold who stood there alone",
			function()
				local h = t.TestKernel.new({
					systems = {
						"big",
						"bag",
						"land",
						"friends",
						"mount",
						"wild",
						"hold",
						"story",
						"home",
						"nests",
						"ring",
						"hills",
					},
				})
				local p, Hills = h:Join(), h:System("Hills")
				local function over(more)
					local what =
						{ won = true, kind = "wild", foe = { line = row.line, stuff = "ink", size = 3 } }
					for name, value in more or {} do
						what[name] = value
					end
					h.kernel.Bus:Publish("Ring.Over", p, what)
				end
				over({ won = false })
				over({ foe = { line = row.line, stuff = "ink", size = 2 } })
				over({ foe = { line = row.line, stuff = "plush", size = 3 } })
				expect(Hills:Knows(p, row.key)).toBe(false)
				over({ alone = false })
				expect(Hills:Knows(p, row.key)).toBe(true)
				expect(h:Section(p, "Hills").paws).toEqual({})
				over({ alone = "budling" })
				over({ alone = "budling" })
				over({ alone = "inklet" })
				expect(h:Section(p, "Hills").paws).toEqual({ [row.key] = { budling = true, inklet = true } })
			end
		)
	end)

	describe("The gong", function()
		it("wakes a Hill for three players and pays each of them once", function()
			local w, h = world(3)
			expect(w.Hills:Awake()).toBe(nil)
			w.gong()
			expect(w.Hills:Awake().mood).toBe("wake")
			expect(h:Client(w.players[1]).global.Hills.awake.key).toBe("g_toon_1")
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			expect(w.Hills:Awake()).toBe(nil)
			h:Advance(math.max(0, w.upAt + Config.RAIN.after + 2 - h.kernel.Clock.Unix()))
			expect(h:Client(w.players[1]).global.Land.weather.toon).toBe("golden")
			expect(h:Client(w.players[1]).global.Hills.awake).toBe(false)
			expect(#w.up).toBe(1) -- once, when it gets on its feet as a house: home and walk wait for it
			expect(w.up[1].key).toBe("g_toon_1")
			expect(w.up[1].land).toBe("toon")
			expect(#w.over).toBe(3)
			expect(#w.offers).toBe(3)
			expect(w.offers[1][2]).toEqual({
				line = "staticat",
				stuff = "ink",
				size = 0,
				way = "cub",
				hearts = true,
			})
			for _, p in w.players do
				expect(w.Bag:Count(p, "star")).toBe(500) -- the first of the day, however much each of them did
				expect(w.Story:Hearts(p, "toon")).toBe(1)
				expect(w.Story:Sewn(p, "toon", "hill")).toBe(true)
			end
			expect(w.remembered).toBe(3)
			expect(w.Big:Size("g_toon_1")).toBe(3)
			expect(t.warnings).toEqual({})
		end)

		it("carries twenty: little to send, little to think", function()
			local w, h = world(20)
			local Traffic = h.kernel.Traffic
			w.gong()
			Traffic:Start()
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			local report, stats = Traffic:Report(), w.Hills:Stats()
			local sum, rows = 0, {}
			for _, one in report.rows do
				if string.find(one.name, "Hills", 1, true) then
					sum += one.perSecond / 20
					table.insert(rows, string.format("%s %s %.0f", one.kind, one.name, one.perSecond / 20))
				end
			end
			expect(w.Hills:Awake()).toBe(nil)
			expect(#w.over).toBe(20)
			-- The numbers stand in the message when it is red. Milliseconds: this PC, without native code, five times a second.
			local said = string.format(
				"%.0f s, bytes a second for each %.0f (%s), a step %.2f ms, the worst %.2f",
				report.seconds,
				sum,
				table.concat(rows, ", "),
				stats.ms,
				stats.most
			)
			expect(if sum > 0 and sum < 1500 and stats.ms < 2 then "light" else said).toBe("light")
		end)

		it("is ground to stand on, and puts one softly beside it before it gets up", function()
			local w, h = world(1)
			local p = w.players[1]
			w.idle = true
			local x, z = Event.world(row, 0, -50)
			expect(w.Land:Height(x, z) > 90).toBe(true)
			w.at[p].x, w.at[p].z = x, z
			w.gong()
			expect(w.Land:Height(x, z) > 90).toBe(true) -- the gong sounds, the ear lifts
			h:Advance(5)
			expect(w.put[p]).toBe("hill")
			expect(w.Land:Height(x, z) < 40).toBe(true)
			expect(w.Land:Height(w.at[p].x, w.at[p].z) < 40).toBe(true)
			h:Advance(8)
			expect(w.Land:Height(x, z) > 90).toBe(true) -- it lies there again and itches
		end)

		it("gives nothing for buttons pressed from afar, nor for more seconds than there are", function()
			local w, h = world(2)
			local far, near = w.players[1], w.players[2]
			w.idle = true
			w.at[far].x, w.at[far].z = -900, -900
			w.at[near].x, w.at[near].z = row.x + 100, row.z
			w.gong()
			h:Advance(14)
			-- One second of honest work, so that it does not lie down again.
			local ex, ez = Event.world(row, row.spots[1].x, row.spots[1].z)
			w.at[near].x, w.at[near].z = ex, ez
			for _ = 1, 8 do
				h:Advance(0.2)
			end
			w.at[near].x, w.at[near].z = row.x + 100, row.z
			h:Advance(0.2)
			local begun = w.Hills:Awake().spots[1]
			for _ = 1, 40 do
				h:Invoke(far, "Hills.Itch", { spot = 1 })
				h:Invoke(near, "Hills.Itch", { spot = 1 })
				h:Advance(0.5)
			end
			expect(w.Hills:Awake().spots[1]).toBe(begun) -- a kitten's spot, and nobody there is a kitten in the ear
			h:Advance(Config.ITCH - 20)
			expect(w.Hills:Awake().mood).toBe("laugh")
			expect(h:Reject(far, "Hills.Pull", { ms = 5000 })).toBe("BadRequest")
			for _ = 1, 2 do
				h:Invoke(near, "Hills.Pull", { ms = 1000 })
				h:Invoke(near, "Hills.Pull", { ms = 1000 })
				h:Advance(0.4)
			end
			expect(w.Hills:Awake().pulled < 60).toBe(true)
		end)

		it(
			"makes a giant of everybody who helped, for a minute and a half, and lends nobody's light for it",
			function()
				local w, h = world(2)
				w.hand = true
				for _, one in w.players do
					w.Big:Grant(one, "friend")
					w.Big:Grant(one, "toon")
				end
				local p = w.players[1]
				local late = h:Join()
				w.at[late] = { x = 0, z = 0 }
				w.gong()
				for _ = 1, 2500 do
					w.beat()
					if w.Hills:Awake().mood == "feast" then
						break
					end
				end
				local at = w.Hills:Awake().at
				w.idle = true
				h:Advance(1.5)
				w.Big:SetSize(p, w.key(p), 3)
				w.Big:SetSize(w.players[2], w.key(w.players[2]), 3)
				expect(w.Big:Size(w.key(p))).toBe(3)
				expect(w.Big:Size(w.key(w.players[2]))).toBe(3)
				w.Big:SetSize(late, w.key(late), 3)
				expect(w.Big:Size(w.key(late)) < 3).toBe(true) -- he only looked on
				h:Advance(at + Config.PHOTO - h.kernel.Clock.Unix() + 2)
				expect(w.Big:Size(w.key(p)) < 3).toBe(true)
			end
		)

		it("thanks whoever has helped and has to go before the end, once", function()
			local w, h = world(2)
			local p = w.players[1]
			w.gong()
			for _ = 1, 2500 do
				w.beat()
				if w.Hills:Awake().size < 3 then
					break
				end
			end
			expect(#w.over).toBe(0)
			w.bots[p] = nil
			h:Leave(p)
			expect(#w.over).toBe(1)
			expect(w.over[1][1]).toBe(p)
			local again = h:Join(p.UserId)
			w.players[1], w.bots[again] = again, nil
			w.at[again] = { x = row.x + 120, z = row.z, y = 0 }
			h:Advance(1)
			expect(w.Bag:Count(again, "star") >= 150).toBe(true)
			expect(w.Story:Sewn(again, "toon", "hill")).toBe(true)
			local cubs = #h:Section(again, "Hills").owed + #w.offers
			expect(cubs).toBe(1)
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			expect(#w.over).toBe(2) -- the other one, and not him a second time
			expect(w.over[2][1]).toBe(w.players[2])
		end)

		it("does not turn over as long as somebody is in a Hollow, and then it does", function()
			local Hollow, Vector3 = t.Shared("Hills", "Hollow"), t.Roblox.Vector3
			local w, h = world(2, nil, true)
			local p, caller = w.players[1], w.players[2]
			w.Story:AddHeart(caller, "toon", 120, "test")
			w.gong()
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			w.idle = true
			h:Advance(Config.PHOTO + 2)
			w.at[p].x, w.at[p].z = Hollow.outside(row)
			w.at[p].x, w.at[p].z = (w.at[p].x + row.door[1]) / 2, (w.at[p].z + row.door[2]) / 2
			w.Big:SetSize(p, w.key(p), 0)
			h:Advance(2)
			expect(h:Call(p, "Hills.Enter").inside).toBe(true)
			w.at[caller].x, w.at[caller].z = row.x + 150, row.z
			h:Call(caller, "Hills.Call", { land = "toon" })
			h:Advance(5)
			expect(w.Hills:Awake()).toBe(nil)
			expect(h:Client(caller).global.Hills.waits).toEqual({ row.key })
			local at = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE)
			w.at[p].x, w.at[p].z = at.X, at.Z
			expect(h:Call(p, "Hills.Enter").inside).toBe(false)
			h:Advance(2)
			expect(w.Hills:Awake().called).toBe(true)
			expect(h:Client(caller).global.Hills.waits).toBe(false)
		end)

		it("gives a friend, then the same in its weather, then none: three gongs", function()
			local w, h = world(1)
			for n = 1, 3 do
				if n == 1 then
					w.gong()
				else
					h:Advance(Config.PHOTO + 2)
					expect(w.Hills:Wake(row.key)).toBe(true)
				end
				for _ = 1, 2500 do
					w.beat()
					if not w.Hills:Awake() then
						break
					end
				end
				expect(#w.over).toBe(n)
				expect(w.Bag:Count(w.players[1], "star")).toBe(500 + (n - 1) * 150)
				expect(#w.offers).toBe(math.min(n, 2))
				expect(#h:Section(w.players[1], "Hills").owed).toBe(0)
				local pages = w.pages[row.line] or {}
				w.pages[row.line] = pages
				if n == 1 then
					expect(w.offers[1][2].coat).toBe(nil)
				else
					expect(w.offers[2][2].coat).toBe(row.coat)
					pages[row.coat] = true
				end
			end
		end)

		it("keeps the cub for somebody whose hands are full", function()
			local w, h = world(1)
			w.full = true
			w.gong()
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			expect(#w.offers).toBe(0)
			expect(#h:Section(w.players[1], "Hills").owed).toBe(1)
			w.full = false
			h:Advance(6)
			expect(#w.offers).toBe(1)
			expect(#h:Section(w.players[1], "Hills").owed).toBe(0)
			h:Advance(20)
			expect(#w.offers).toBe(1)
		end)

		it(
			"opens its Hollow for ten minutes: one egg a day, two shy ones, and out again before the next gong",
			function()
				local Hollow, Vector3 = t.Shared("Hills", "Hollow"), t.Roblox.Vector3
				local w, h = world(1)
				local p = w.players[1]
				local m = "m_" .. p.UserId .. "_1"
				expect(h:Reject(p, "Hills.Enter")).toBe("The way down is closed.")
				w.gong()
				for _ = 1, 2500 do
					w.beat()
					if not w.Hills:Awake() then
						break
					end
				end
				local hollow = h:Client(p).global.Hills.hollow
				expect(hollow.key).toBe("g_toon_1")
				w.at[p].x, w.at[p].z = 0, 0
				h:Advance(2)
				expect(h:Reject(p, "Hills.Enter")).toBe("The door is over there.")
				w.at[p].x, w.at[p].z = Hollow.outside(row)
				w.at[p].x, w.at[p].z = (w.at[p].x + row.door[1]) / 2, (w.at[p].z + row.door[2]) / 2
				w.Big:SetSize(p, m, 2)
				h:Advance(2)
				expect(h:Reject(p, "Hills.Enter")).toBe("You do not fit through this door.")
				w.Big:SetSize(p, m, 0)
				h:Advance(2)
				expect(h:Call(p, "Hills.Enter").inside).toBe(true)
				expect(w.at[p].y < -60).toBe(true)
				expect(#w.eggs).toBe(1)
				h:Advance(2)
				expect(h:Call(p, "Hills.Enter").inside).toBe(true) -- not in the way out: she stays
				-- The shy ones: only from near, only once each.
				local offers = #w.offers
				h:Call(p, "Hills.Shy", { n = 1 })
				expect(#w.offers).toBe(offers)
				local spot = Hollow.shy(row)[1]
				local at = Hollow.frame(row) * Vector3.new(spot.x, 0, spot.z)
				w.at[p].x, w.at[p].z = at.X, at.Z
				for _ = 1, 2 do
					h:Advance(2)
					h:Call(p, "Hills.Shy", { n = 1 })
				end
				expect(#w.offers).toBe(offers + 1)
				-- Out, and in again: no second egg today.
				at = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE)
				w.at[p].x, w.at[p].z = at.X, at.Z
				h:Advance(2)
				expect(h:Call(p, "Hills.Enter").inside).toBe(false)
				expect(w.at[p].y > -10).toBe(true)
				w.at[p].x, w.at[p].z = row.door[1], row.door[2]
				h:Advance(2)
				expect(h:Call(p, "Hills.Enter").inside).toBe(true)
				expect(#w.eggs).toBe(1)
				expect(h:Section(p, "Hills").egg[row.key] ~= nil).toBe(true)
				h:Advance(hollow.till - h.kernel.Clock.Unix() + 2)
				expect(h:Client(p).global.Hills.hollow).toBe(false)
				expect(w.at[p].y > -10).toBe(true)
			end
		)

		it("comes when a story wants it: with the gong, or a little before", function()
			local w, h = world(1, nil, true)
			local p = w.players[1]
			local at = w.Hills:Next().at
			expect(w.Hills:Want(p, "toon", 1, Config.EVERY)).toBe(at)
			expect(w.Hills:Next()).toEqual({ land = "toon", hill = 1, at = at })
			w.gong()
			h:Advance(Config.ITCH + 30) -- nobody came
			expect(w.Hills:Awake()).toBe(nil)
			at = w.Hills:Next().at
			local soon = w.Hills:Want(p, "toon", 1, 480)
			expect(soon < at - 700).toBe(true)
			h:Advance(Config.TURNS + 1.5)
			expect(w.Hills:Awake().called).toBe(true)
		end)

		it("comes to its chord, and is a friend from then on: one more Big for ever", function()
			local w, h = world(1)
			local p = w.players[1]
			expect(h:Reject(p, "Hills.Call", { land = "toon" })).toBe("You do not know its chord yet.")
			w.Story:AddHeart(p, "toon", 120, "test")
			local before = w.Big:Pool(p)
			w.gong()
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			expect(#w.over).toBe(1)
			expect(w.Hills:Friend(p, "toon")).toBe(false) -- a gong gives no light, whatever hearts she has
			expect(w.Big:Pool(p)).toBe(before)
			local stars = w.Bag:Count(p, "star")
			w.at[p].x, w.at[p].z = -500, -300 -- far from him and from the lake that knows his song
			expect(h:Reject(p, "Hills.Call", { land = "toon" })).toBe("It cannot hear you from here.")
			h:Advance(6)
			w.at[p].x, w.at[p].z = row.x + 150, row.z
			local pool = w.Big:Pool(p)
			h:Call(p, "Hills.Call", { land = "toon" })
			h:Advance(math.max(0, (h.kernel.State:GlobalRoot("Hills").free or 0) - h.kernel.Clock.Unix()) + 1) -- a wonder goes first
			expect(w.Hills:Awake().called).toBe(true)
			for _ = 1, 2500 do
				w.beat()
				if not w.Hills:Awake() then
					break
				end
			end
			expect(w.Hills:Friend(p, "toon")).toBe(true)
			expect(w.Big:Pool(p)).toBe(pool + 1)
			expect(w.Bag:Count(p, "star")).toBe(stars + 600) -- the first time today that this one was called
		end)

		it("does not lie down again while somebody runs to it, and nothing falls into that", function()
			local w, h = world(1, nil, true)
			local p, root = w.players[1], h.kernel.State:GlobalRoot("Hills")
			w.at[p].x, w.at[p].z = -500, -300 -- far from it
			expect(w.Hills:Wake(row.key, true)).toBe(true)
			h:Advance(Config.WAKE + Config.ITCH - 10)
			w.runs = w.now() + 60
			h:Advance(50)
			expect(w.Hills:Awake() and w.Hills:Awake().mood).toBe("itch")
			expect(string.find(w.asked, row.key, 1, true) ~= nil).toBe(true)
			h:Advance(20)
			expect(w.Hills:Awake()).toBe(nil) -- she has turned round
			expect(root.next - w.now() >= 60).toBe(true)
		end)

		it(
			"hears its chord at once in every minute of the twenty, and the gong that was near is his",
			function()
				local w, h = world(1)
				local p, root = w.players[1], h.kernel.State:GlobalRoot("Hills")
				w.Story:AddHeart(p, "toon", 120, "test")
				local waited = 0
				for minute = 19, 1, -1 do
					w.at[p].x, w.at[p].z = row.x + 150, row.z
					root.coming, root.next = "g_plush_2", h.kernel.Clock.Unix() + minute * 60
					h:Call(p, "Hills.Call", { land = "toon" })
					local up, left = w.Hills:Awake(), root.next - h.kernel.Clock.Unix()
					if root.waits and not up then -- the one thing that goes before it is a wonder, told or only decided: it listens until that is over
						expect(root.waits).toEqual({ row.key })
						expect(root.free > h.kernel.Clock.Unix()).toBe(true) -- and the marker over it says until when
						h:Advance(root.free - h.kernel.Clock.Unix() + 2)
						up = w.Hills:Awake()
						left = minute * 60
						waited += 1
						if not up or up.key ~= row.key or not up.called then
							error("it has waited for the wonder and does not get up")
						end
					elseif not up or up.key ~= row.key or not up.called then
						error(minute .. " minutes before the gong it does not get up")
					elseif root.waits then
						error(minute .. " minutes before the gong it is up and still waits")
					elseif minute * 60 >= Config.CALL_LAST and math.abs(left - minute * 60) > 3 then
						error("a gong " .. minute .. " minutes away was moved")
					elseif
						minute * 60 < Config.CALL_LAST
						and (left < Config.CALL_LAST or root.coming ~= "g_plush_2")
					then
						error(
							minute .. " minutes: next in " .. left .. " s, it wakes " .. tostring(root.coming)
						)
					end
					root.next = math.max(root.next, h.kernel.Clock.Unix() + Config.ITCH + 120) -- the wonder may have eaten the time before it
					h:Advance(Config.ITCH + 60)
					expect(w.Hills:Awake()).toBe(nil)
				end
				expect(waited < 6).toBe(true)
			end
		)

		it(
			"moves the gong by one whole turn, and the one that was to wake is the first of the next",
			function()
				local w, h = world(1)
				local p, root = w.players[1], h.kernel.State:GlobalRoot("Hills")
				w.Story:AddHeart(p, "toon", 120, "test")
				w.at[p].x, w.at[p].z = row.x + 150, row.z
				local at = root.next
				h:Advance(at - h.kernel.Clock.Unix() - 40) -- it already sleeps badly
				root.coming = "g_plush_2"
				h:Call(p, "Hills.Call", { land = "toon" })
				expect(w.Hills:Awake().key).toBe(row.key)
				expect(root.coming).toBe("g_plush_2")
				expect(root.next >= at + Config.EVERY).toBe(true)
				for _ = 1, 4 do -- a wonder may still push it back
					h:Advance(math.max(0, root.next - h.kernel.Clock.Unix()) + 2)
					if w.Hills:Awake() then
						break
					end
				end
				expect(w.Hills:Awake() and w.Hills:Awake().key).toBe("g_plush_2")
			end
		)

		it(
			"takes every call while another one is up: one behind the other, the same one twice is one",
			function()
				local w, h = world(2)
				local a, b = w.players[1], w.players[2]
				local other = Config.ByKey.g_plush_1
				local root = h.kernel.State:GlobalRoot("Hills")
				for _, land in { "toon", "plush" } do
					w.Story:AddHeart(a, land, 120, "test")
					w.Story:AddHeart(b, land, 120, "test")
				end
				for _, one in Config.Rows do
					other = if one.land == "plush" and one.friend then one else other
				end
				expect(w.Hills:Wake("g_jelly_1")).toBe(true)
				local function stand(p, one)
					w.at[p].x, w.at[p].z = one.x + 150, one.z
				end
				stand(a, row)
				stand(b, row)
				h:Call(a, "Hills.Call", { land = "toon" })
				h:Call(b, "Hills.Call", { land = "toon" })
				h:Advance(6)
				stand(b, other)
				h:Call(b, "Hills.Call", { land = "plush" })
				expect(root.waits).toEqual({ row.key, other.key })
				expect(root.free > h.kernel.Clock.Unix()).toBe(true)
				expect(w.Hills:Awake().key).toBe("g_jelly_1")
				h:Advance(Config.ITCH + 60)
				expect(w.Hills:Awake() and w.Hills:Awake().key).toBe(row.key)
				expect(root.waits).toEqual({ other.key })
				h:Advance(Config.ITCH + 60)
				expect(w.Hills:Awake() and w.Hills:Awake().key).toBe(other.key)
				expect(root.waits).toBe(false)
			end
		)
	end)
end
