-- Faults of train, raft, dusk and caps that somebody else has found by reading (previews/reports/bugs_new_train.md, 24 Dec). The number is the
-- one in the report. Each case says what should be true, so it is red until the fault is mended; the ones called "control" are green and show
-- that the case itself is sound. It lies here because the systems were held by other sessions; whoever mends one may move its case there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Opening, Lands, Firsts = t.Content("Opening"), t.Content("Lands"), t.Content("Firsts")
	local DAY = 86400

	-- content/Opening says yes to this one as long as the case runs.
	local function opened(ids: { string }, fn: () -> ())
		local was = {}
		for _, id in ids do
			was[id] = Opening.ById[id].built
			Opening.ById[id].built = true
		end
		local fine, why = xpcall(fn, debug.traceback)
		for id, built in was do
			Opening.ById[id].built = built
		end
		if not fine then
			error(why, 0)
		end
	end

	-- ─── train ───────────────────────────────────────────────────────────────────────

	describe("train", function()
		local World = require("../../systems/train/tests/World")(t)
		local Config, Visit = t.Shared("Train", "Config"), t.Shared("Train", "Visit")

		local function gone(w): boolean
			local see = w.Train:Now()
			return see == nil or see == false or see.phase == "away"
		end

		-- She stands before him with three lights until he stands; then `after` happens, and the time runs out.
		local function held(after: (any, any) -> ())
			local w = World.new()
			local p = w:Join(3)
			local see = w.Train:Come("toon")
			w.h:Advance(20)
			w:Size(p, 2) -- three lights, and five of the village
			w:Until(function()
				w:Beside(p, -Config.NOSE - 6)
				return see.stood
			end, 90)
			w.h:Advance(5)
			expect(see.lights > 0).toBe(true)
			after(w, p)
			w.h:Advance(Config.OVER + 60 - (w:Now() - see.at))
			return w
		end

		it("control: he goes when whoever held him has gone", function()
			local w = held(function(w, p)
				w:Go(p, Lands.ById.toon.x, Lands.ById.toon.z)
			end)
			expect(gone(w)).toBe(true)
		end)

		it("1. he goes after OVER seconds, also when somebody still stands on the rails", function()
			local w = held(function() end)
			expect(gone(w)).toBe(true)
		end)

		-- Just before he is due. later(n) -> so many seconds the Hills put the n-th booking off.
		local function due(later: (number) -> number): any
			local at = Visit.due(1.7e9)
			local h = t.TestKernel.new({ systems = World.SYSTEMS, startTime = at - 200 })
			local Hills, w =
				h:System("Hills"), { h = h, Train = h:System("Train"), came = {}, booked = {}, at = at }
			local n = 0
			function Hills:Claim(from: number, long: number, who: string?): number
				if long <= 0 then
					w.booked[who or ""] = nil
					return from
				end
				n += 1
				w.booked[who or ""] = from + later(n)
				return from + later(n)
			end
			h.kernel.Bus:Subscribe("Train.Came", function(_, news)
				table.insert(w.came, { land = news.land, n = w.Train:Now().n })
			end)
			return w
		end

		for _, late in { 0, 120 } do
			it(
				if late == 0
					then "control: two visits on time are two numbers"
					else "7. two visits are two numbers, also when the first was put off by two minutes",
				function()
					opened({ "train" }, function()
						local w = due(function(n)
							return if n == 1 then late else 0
						end)
						w.h:Advance(200 + late + 10)
						expect(#w.came).toBe(1)
						w.Train:Now().phase, w.Train:Now().since = "away", w.h.kernel.Clock.Unix() -- the ride itself is not the question
						w.h:Advance(Config.EVERY)
						expect(#w.came).toBe(2)
						expect(w.came[1].n ~= w.came[2].n).toBe(true)
						expect(w.came[1].land ~= w.came[2].land).toBe(true)
					end)
				end
			)
		end

		it("8. when he does not come because it would be too late he gives the time back", function()
			opened({ "train" }, function()
				local w = due(function()
					return 2000
				end)
				w.h:Advance(400)
				expect(#w.came).toBe(0)
				expect(w.booked.train).toBeNil()
			end)
		end)

		it("8b. when he has gone early he gives the rest back", function()
			opened({ "train" }, function()
				local w = due(function()
					return 0
				end)
				w.h:Advance(210)
				expect(w.booked.train ~= nil).toBe(true)
				w.Train:Now().phase, w.Train:Now().since = "popped", w.h.kernel.Clock.Unix()
				w.h:Advance(Config.GONE + 5)
				expect(w.Train:Now() or false).toBe(false)
				expect(w.booked.train).toBeNil()
			end)
		end)

		it("13. no Hill wakes and no wonder begins as long as somebody holds him", function()
			opened({ "train" }, function()
				local at = Visit.due(1.7e9)
				local w = setmetatable(
					{ h = t.TestKernel.new({ systems = World.SYSTEMS, startTime = at - 300 }) },
					World
				)
				for _, name in { "Train", "Mount", "Big", "Land", "Bag" } do
					w[name] = w.h:System(name)
				end
				local p = w:Join(3)
				w:Until(function()
					return w.Train:Now() or nil
				end, 1500)
				local see, woke = w.Train:Now(), {}
				w.h:Advance(see.at + 20 - w:Now())
				w:Size(p, 2)
				w:Until(function()
					w:Beside(p, -Config.NOSE - 6)
					return see.stood
				end, 90)
				w.h.kernel.Bus:Subscribe("Hills.Woke", function(_, news)
					table.insert(woke, { news.key, math.floor(w:Now() - see.at) })
				end)
				w.h:Advance(see.at + 1300 - w:Now())
				expect(see.phase).toBe("rides")
				expect(woke).toEqual({})
			end)
		end)

		it("15. whoever has gone home while he pops is not fetched back", function()
			local w = World.new()
			local p = w:Join(3)
			local see = w.Train:Come("toon", nil, { "loot", "sleep", "jars" })
			w.h:Advance(3)
			w:Size(p, 1)
			w:Beside(p, Config.TAIL + 2)
			w:Live(0.4)
			expect(w.Train:Inside(p)).toBe(true)
			w:Ride(p)
			expect(see.phase).toBe("popped")
			local x, z = Lands.ById.jelly.x, Lands.ById.jelly.z
			w:Go(p, x, z)
			w.h:Advance(Config.POP.hold + 1)
			local at = w.Mount:Where(p)
			expect(Lands.at(at.x, at.z)).toBe("jelly")
		end)
	end)

	-- ─── caps ────────────────────────────────────────────────────────────────────────

	describe("caps", function()
		local SUN = Lands.DAY
		local START = (Firsts.sun(20000 * DAY + 8 * 3600) + 1 + Firsts.SUNRISE / 24) * SUN + 300

		-- She has met everybody; what is left comes from these neighbours.
		local function boot(more: any?)
			local w: any = { at = {}, wild = {}, has = {}, rose = {} }
			local function near(at, x, z, reach)
				return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
			end
			local stubs: any = {
				Mount = {
					Where = function(_, player)
						return w.at[player]
					end,
					Near = function(_, player, x, z, reach)
						return near(w.at[player], x, z, reach)
					end,
				},
				Big = {
					Pool = function()
						return 12
					end,
				},
				Friends = {
					List = function()
						return {}
					end,
					Get = function()
						return nil
					end,
					Has = function(_, _, line)
						return w.has[line] ~= false
					end,
					HasPage = function()
						return true
					end,
					Worn = function() -- rain is the one coat she has never seen on a budling
						return false
					end,
				},
				Wild = {
					Near = function(_, x, z, reach)
						local list = {}
						for _, row in w.wild do
							if near(row, x, z, reach) then
								table.insert(list, row)
							end
						end
						return list
					end,
					Get = function(_, key)
						return w.wild[key]
					end,
					Waits = function()
						return false
					end,
					Ready = function()
						return false
					end,
				},
			}
			for name, api in more or {} do
				stubs[name] = api
			end
			w.h = t.TestKernel.new({ systems = { "caps" }, stubs = stubs, startTime = START })
			w.Caps = w.h:System("Caps")
			w.h.kernel.Bus:Subscribe("Caps.Rose", function(_, news)
				table.insert(w.rose, news.id)
			end)
			function w.Stand(p)
				w.at[p] = { x = -600, y = 0, z = -600 }
			end
			function w.Join(): any
				local p = w.h:Join(1)
				w.Stand(p)
				local save = w.h:Section(p, "Caps")
				for _, row in Firsts.List do
					save.woken[row.id], save.been[row.id] = 0, true
				end
				for _, row in Opening.List do
					save.calls[row.id] = 0
				end
				return p, save
			end
			return w
		end

		-- The cap hangs over a family she lacks; she goes, and on the next server the same number is `other`.
		local function back(other: string): (any, any)
			local w = boot()
			w.has.staticat = false
			w.wild.w_3 = { key = "w_3", line = "staticat", stuff = "ink", size = 1, x = 200, z = 100 }
			local p = w.Join()
			w.h:Advance(2)
			expect(w.Caps:Up(p).id).toBe("news family staticat")
			w.wild.w_3 = { key = "w_3", line = other, stuff = "ink", size = 1, x = 500, z = 400 }
			p = w.h:Rejoin(p, 3 * DAY)
			w.Stand(p)
			w.h:Advance(120)
			return w, p
		end

		it("control: the same family with the same number on the next server keeps the cap", function()
			local w, p = back("staticat")
			expect((w.Caps:Up(p) or {}).id).toBe("news family staticat")
		end)

		it(
			"2. a number of the last server is somebody else today: no cap 'you lack her' over a friend",
			function()
				local w, p = back("budling")
				expect((w.Caps:Up(p) or {}).id ~= "news family staticat").toBe(true)
			end
		)

		-- Everybody met but the giant of the sunset; Dusk says who is there.
		local function sunset(there: any): any
			local w = boot({
				Dusk = {
					Now = function()
						return there
					end,
				},
			})
			local p, save = w.Join()
			save.woken.dusk, save.been.dusk = nil, nil
			w.h:Advance(2)
			return w, p, save
		end

		it("control: while a giant is there his cap hangs over him", function()
			local stand = t.Shared("Dusk", "Config").Stands.toon
			local w, p = sunset({ giant = "king", land = "toon", x = stand.x, z = stand.z, mood = "wish" })
			expect((w.Caps:Up(p) or {}).id).toBe("dusk")
		end)

		it("3. no cap over the meadow of the giant while no giant is there", function()
			local w, p = sunset(false)
			expect((w.Caps:Up(p) or {}).id).toBeNil()
		end)

		it("3b. whoever has walked to the empty meadow has not met him", function()
			local w, p, save = sunset(false)
			local up = w.Caps:Up(p)
			if up then
				w.at[p] = { x = up.x + 30, y = 0, z = up.z }
				w.h:Advance(2)
			end
			expect(save.been.dusk).toBeNil()
		end)

		-- Twenty days later; the only thing with a place is the round one stalks.
		local function twenty(played: boolean): any
			local w = boot()
			w.Caps:Register("stalk", function()
				return { x = 200, z = 100 }
			end)
			local p = w.Join()
			w.h:Advance(2) -- so that it is saved
			expect(w.Caps:Up(p)).toBeNil()
			p = w.h:Rejoin(p, 20 * DAY)
			if played then
				w.h.kernel.Bus:Publish("Tasks.Done", p, { kind = "stalk", task = "x" })
			end
			w.Stand(p)
			w.h:Advance(2 * SUN)
			return w.Caps:Up(p)
		end

		it("control: what she has not done for twenty days hangs again", function()
			expect((twenty(false) or {}).id).toBe("news again stalk")
		end)

		it("10. what she has done an hour ago is not 'long ago'", function()
			expect((twenty(true) or {}).id).toBeNil()
		end)

		for _, y in { 0, -400 } do
			it(
				if y == 0
					then "control: her cap comes down when she stands under it"
					else "18. and not when she passes far below it, in the train",
				function()
					local h = t.TestKernel.new({
						systems = { "big", "land", "friends", "mount", "caps" },
						startTime = START,
					})
					local p = h:Join()
					h:Advance(1)
					local stand = t.Shared("Dusk", "Config").Stands.plush
					local place = { x = stand.x, z = stand.z }
					h:System("Caps"):Register("stalk", function()
						return place
					end)
					local save = h:Section(p, "Caps")
					save.up = { id = "stalk", land = "plush", x = place.x, z = place.z }
					-- the third wagon of the train in Plush lies there, forty studs aside
					local x, z = t.Shared("Train", "Room").out("plush", 0, 120)
					local Mount, up = h:System("Mount"), h:System("Land"):Height(x, z)
					Mount:Put(p, x, if y == 0 then up else y, z, "test")
					h:Advance(1.2)
					expect((save.been.stalk or false)).toBe(y == 0)
				end
			)
		end

		for _, clears in { false, true } do
			it(
				if clears
					then "19. the cap 'a budling in the rain' goes when the rain has gone"
					else "control: and hangs as long as it rains",
				function()
					local weather = "rain"
					local w = boot({
						Land = {
							WeatherAt = function()
								return weather
							end,
						},
					})
					w.wild.w_1 = { key = "w_1", line = "budling", stuff = "ink", size = 1, x = 200, z = 100 }
					local p = w.Join()
					w.h:Advance(2)
					expect((w.Caps:Up(p) or {}).id).toBe("news look budling_rain")
					weather = if clears then "clear" else weather
					w.h:Advance(120)
					expect((w.Caps:Up(p) or {}).id).toBe(if clears then nil else "news look budling_rain")
				end
			)
		end

		it("11. the raft has a cap to be found by, as every large thing that is no land", function()
			local caps = {}
			for _, row in Firsts.List do
				caps[row.opens or ""] = true
			end
			expect({ dusk = caps.dusk, raft = caps.raft }).toEqual({ dusk = true, raft = true })
		end)
	end)

	-- ─── raft ────────────────────────────────────────────────────────────────────────

	describe("raft", function()
		local Body, Config, Isles =
			t.Shared("Raft", "Body"), t.Shared("Raft", "Config"), t.Shared("Raft", "Isles")
		local CF = t.Roblox.CFrame.new
		local SYSTEMS = { "big", "bag", "land", "friends", "jelly", "mount", "raft" }

		local function game(startTime: number?): any
			local h = t.TestKernel.new({ systems = SYSTEMS, startTime = startTime })
			local g = {
				h = h,
				p = h:Join(),
				Mount = h:System("Mount"),
				Raft = h:System("Raft"),
				Bag = h:System("Bag"),
			}
			h:Advance(1)
			function g.root()
				return h.kernel.State:GlobalRoot("Raft")
			end
			return g
		end

		it("4. when the server has lost her line her tail goes back into the water by itself", function()
			opened({ "raft" }, function()
				local g = game()
				local c = t.ClientHarness.new(g.h, g.p, {
					clients = { "bag", "big", "land", "friends", "mount", "hud", "folk", "jelly", "raft" },
					viewport = t.Roblox.Vector2.new(568, 320),
				})
				local FRAME = 1 / 20
				c:Advance(1, FRAME)
				local x, z = 26, 4
				local at = g.Raft:Where(c.kernel:Now()) * CF(x, (Body.top(x, z) or 0) + 1, z)
				g.Mount:Put(g.p, at.X, at.Y, at.Z, "spec", 0)
				c:Advance(4, FRAME)
				local path = "global.Raft.lines.u" .. g.p.UserId
				expect(c:Store(path) ~= nil).toBe(true) -- control: it hangs there by itself
				-- For one look the server sees her where she was a moment ago: twelve studs further in.
				local real = g.Mount.Where
				local lag = true
				function g.Mount:Where(player: any): any
					local here = real(self, player)
					if not lag or not here then
						return here
					end
					local to = g.Raft:Where()
					local on = to and to * CF(x - 12, (Body.top(x - 12, z) or 0) + 0.5, z)
					local old = table.clone(here)
					if on then
						old.x, old.y, old.z = on.X, on.Y, on.Z
					end
					return old
				end
				c:Advance(0.8, FRAME)
				lag = false
				c:Advance(0.1, FRAME)
				expect(c:Store(path)).toBeNil() -- so it was dropped
				c:Advance(6, FRAME)
				g.Mount.Where = real
				expect(c:Store(path) ~= nil).toBe(true)
			end)
		end)

		it("5. after the full pay fishing gives a tenth of 130 a minute, not five times that", function()
			opened({ "raft" }, function()
				local g = game()
				local p, name = g.p, "u" .. g.p.UserId
				local caught, was, from = 0, nil, nil
				local function sit()
					local at = g.Raft:Where(g.h.kernel.Clock.Unix()) * CF(26, (Body.top(26, 4) or 0) + 0.5, 4)
					g.Mount:Put(p, at.X, at.Y, at.Z, "spec", 0)
				end
				sit()
				g.h:Call(p, "Raft.Line", { on = true })
				for _ = 1, 4 * 240 do
					sit()
					g.h:Advance(0.25)
					local now, line = g.h.kernel.Clock.Unix(), g.root().lines[name]
					if line and now > line.bites then
						caught += if g.h:Call(p, "Raft.Pull").got then 1 else 0
					end
					if not from and caught >= Config.GIVES.catch then
						from, was = now, g.Bag:Count(p, "star", "all")
					end
					if from and now - from >= 120 then
						break
					end
				end
				expect(from ~= nil).toBe(true)
				local minute = (g.Bag:Count(p, "star", "all") - was) / 2
				print("raft: stars a minute after the full pay", minute, "catches", caught)
				expect(minute <= 20).toBe(true)
			end)
		end)

		it("12. one key eight times is no tune", function()
			opened({ "raft" }, function()
				local n, need, start = nil, 0, 1.79e9
				while not n do -- a day on which the piano is there
					start += DAY
					for i, row in Isles.today(t.Content("Calendar").day(start)) do
						if row.does == "step" then
							n, need = i, row.need
						end
					end
				end
				local g = game(start)
				local at = Isles.place(n)
				g.Mount:Put(g.p, at.X, at.Y + 1, at.Z, "spec", 0)
				g.h:Advance(1)
				for _ = 1, need do
					g.h:Call(g.p, "Raft.Isle", { n = n, key = 1 })
					g.h:Advance(1)
				end
				expect(g.root().isles.list[n].at).toBe(false)
			end)
		end)
	end)

	-- ─── dusk ────────────────────────────────────────────────────────────────────────

	describe("dusk", function()
		local Visit, Config = t.Shared("Dusk", "Visit"), t.Shared("Dusk", "Config")
		local Glow = t.Shared("Dusk", "Own.Glow")
		local Rng = t.Package("Rng")

		local function somebody(user: number, x: number, z: number, more: any?): any
			local me = { user = user, x = x, z = z, up = 0, size = 1, lights = 1, pool = 3, moved = 0 }
			for name, value in more or {} do
				me[name] = value
			end
			return me
		end

		-- A whole visit; folk(see) -> who is where. each(see) looks on.
		local function play(giant: string, seed: number, folk: (any) -> { any }, each: ((any) -> ())?): any
			local visit = Visit.new(giant, "toon", 0, Rng.new(seed))
			for now = 0, Config.LONG, 0.25 do
				Visit.step(visit, now, 0.25, folk(visit.see))
				if each then
					each(visit.see)
				end
				if visit.see.mood == "joy" then
					break
				end
			end
			return visit
		end

		it("6. whoever has only stood there has no share", function()
			local visit = play("angler", 1, function(see)
				local x, z = Glow.spot(see)
				return { somebody(1, x, z) }
			end)
			print("dusk: share for standing still", Visit.share(visit, 1))
			expect(Visit.share(visit, 1)).toBe(0)
		end)

		it("7. two visits put off by the Hills are in two lands", function()
			local at = Visit.due(1.7e9)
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
					"hills",
					"dusk",
				},
				startTime = at - 150,
			})
			local Hills, came, n = h:System("Hills"), {}, 0
			function Hills:Claim(from: number, long: number): number
				n += if long > 0 then 1 else 0
				return from + (if long > 0 and n == 1 then 120 else 0)
			end
			h.kernel.Bus:Subscribe("Dusk.Came", function(_, news)
				table.insert(came, news.land)
			end)
			h:Advance(150 + 120 + Config.EVERY + 20)
			expect(#came).toBe(2)
			expect(came[1] ~= came[2]).toBe(true)
		end)

		it(
			"9. alone with the sheep she is never asked to be a hill, whoever else is on the server",
			function()
				local asked = false
				for seed = 1, 6 do
					play("sheep", seed, function(see)
						return {
							somebody(1, see.x - see.fx * 116, see.z - see.fz * 116),
							somebody(2, see.x + 3000, see.z, { pool = 12 }),
						}
					end, function(see)
						asked = asked or see.wish == "leap" and see.play ~= nil and see.play.size == 3
					end)
				end
				expect(asked).toBe(false)
			end
		)

		for _, far in { 0, 8 } do
			it(
				if far == 0
					then "control: alone with the kraken one ball flies"
					else "9b. and it is one ball as well when eight others are far away",
				function()
					local most = 0
					play("kraken", 1, function(see)
						local list = { somebody(1, see.x - see.fx * 116, see.z - see.fz * 116) }
						for i = 1, far do
							table.insert(list, somebody(1 + i, see.x + 3000, see.z + i))
						end
						return list
					end, function(see)
						most = if see.wish == "juggle" and see.play then math.max(most, #see.play) else most
					end)
					expect(most).toBe(1)
				end
			)
		end
	end)
end
