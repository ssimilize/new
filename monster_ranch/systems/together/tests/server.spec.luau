-- Together, the server, with the real neighbours: guests, the Great Launch, the course, visits, and those who cheat.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Party = require("./Party")(t)
	local Pilot = Party.Pilot
	local Rules = t.Shared("Together", "Rules")
	local MockAdapters = require("../../../scripts/runtime/MockAdapters")

	local QUARTER = 1790000000 // 900 * 900
	local SYSTEMS = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together" }

	local function server(more)
		local options = { systems = SYSTEMS, startTime = QUARTER + 100 }
		for key, value in more or {} do
			options[key] = value
		end
		return t.TestKernel.new(options)
	end

	-- A player with one or more pets and a best height.
	local function come(h, name: string, lines, metres: number?, user: number?)
		local p = h:Join(user, name)
		for line, kg in lines do
			h:System("Pets"):Welcome(p, line)
			h:Section(p, "Pets").pets[line].eaten = Laws.eatenFor(kg)
		end
		h:System("Worlds"):Reach(p, metres or 200)
		h:Section(p, "Ranch").wind = { day = h.kernel.Clock.Now() // 86400, used = 6 } -- no morning wind in the sums
		return p
	end

	local function stars(h, p): number
		return h:System("Pets"):Stars(p)
	end

	local function toPad(h)
		h:Advance(Rules.great(h.kernel.Clock.Unix()) - 15 - h.kernel.Clock.Unix())
	end

	describe("Together server: a guest on the ramp", function()
		it("my giant throws you, and both of us win", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 }, 200)
			local ben = come(h, "Ben", { pebblet = 3000 }, 900)
			local alone = h:System("Seesaw"):Ruler(mia)
			h:Call(ben, "Together.Help", { user = mia.UserId })
			local guest = h:Client(mia).session.Seesaw.guest
			expect(guest.line).toBe("pebblet")
			expect(guest.name).toBe("Ben")
			expect(guest.kg).toBeCloseTo(h:System("Pets"):Kg(mia, "staticat"), 6) -- as much as her own heaviest
			expect(h:System("Seesaw"):Ruler(mia) > alone * 1.5).toBe(true)
			expect(h:Client(ben).session.Together.helping).toBe(mia.UserId)
			expect(h:Client(mia).global.Together.offers["u" .. mia.UserId][1].name).toBe("Ben")

			local before = stars(h, ben)
			local result, launch = Party.jump(h, mia, {})
			expect(launch.jumpers[2].guest).toBe("Ben")
			local value = h:System("Worlds"):StarValue(ben, h:System("Worlds"):Highest(ben))
			local got = stars(h, ben) - before
			expect(got).toBe(math.floor(0.25 * result.caught * value + 1e-6))
			expect(got > 0).toBe(true)
			expect(h:LastEvent(ben, "Together.Helped").payload.stars).toBe(got)
			expect(h:LastEvent(mia, "Together.Helped").payload.mine).toBe(false)
			expect(h:Section(ben, "Together").helps).toBe(1)
			-- One launch, one guest.
			expect(h:Client(mia).session.Seesaw.guest).toBe(false)
			expect(h:Client(ben).session.Together.helping).toBe(false)
			h:Advance(2)
			Party.jump(h, mia, {})
			expect(stars(h, ben) - before).toBe(got)
		end)

		it(
			"a second friend waits behind the first; nobody is refused because somebody stands there",
			function()
				local h = server()
				local mia = come(h, "Mia", { staticat = 60 })
				local ben, ida = come(h, "Ben", { pebblet = 300 }), come(h, "Ida", { budling = 90 })
				h:Call(ben, "Together.Help", { user = mia.UserId })
				h:Call(ida, "Together.Help", { user = mia.UserId })
				expect(#h:Client(mia).global.Together.offers["u" .. mia.UserId]).toBe(2)
				local _, launch = Party.jump(h, mia, {})
				expect(launch.jumpers[2].guest).toBe("Ben")
				expect(h:Client(mia).session.Seesaw.guest.name).toBe("Ida")
			end
		)

		it("comes home when she is called, needed, sent away, or has waited long", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			local function ask()
				h:Advance(2)
				h:Call(ben, "Together.Help", { user = mia.UserId })
				expect(h:Client(mia).session.Seesaw.guest.name).toBe("Ben")
			end
			local function gone()
				expect(h:Client(mia).session.Seesaw.guest).toBe(false)
				expect(h:Client(ben).session.Together.helping).toBe(false)
			end
			ask()
			h:Call(ben, "Together.Help", {})
			gone()
			ask()
			Party.jump(h, ben, {})
			gone()
			ask()
			h:Advance(190)
			gone()
			ask()
			h:Call(mia, "Together.Decline", { user = ben.UserId })
			gone()
			h:Advance(2)
			expect(h:Reject(ben, "Together.Help", { user = mia.UserId })).toContain("alone for a moment")
			h:Advance(61)
			ask()
			h:Leave(mia)
			expect(h:Client(ben).session.Together.helping).toBe(false)
		end)

		it("a helper who has to leave gets something at once, and it is saved", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			h:Call(ben, "Together.Help", { user = mia.UserId })
			local launch = h:Call(mia, "Seesaw.Jump", { id = h:Client(mia).session.Flight.next.id })
			local plan = Party.taps(h, mia, launch)
			local before = stars(h, ben)
			ben = h:Rejoin(ben, 5)
			expect(stars(h, ben) > before).toBe(true)
			local after = stars(h, ben)
			Pilot.play(h, mia, plan, {})
			expect(stars(h, ben)).toBe(after)
		end)

		it("the owner leaves in the air: the helper is paid for what was flown", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			h:Call(ben, "Together.Help", { user = mia.UserId })
			local launch = h:Call(mia, "Seesaw.Jump", { id = h:Client(mia).session.Flight.next.id })
			local plan = Party.taps(h, mia, launch)
			Pilot.play(h, mia, plan, { stop = "climb" })
			local before = stars(h, ben)
			h:Leave(mia)
			expect(stars(h, ben) > before).toBe(true)
			expect(#h:Events(ben, "Together.Helped")).toBe(1)
		end)

		it("refuses: oneself, somebody who left, no pet, from the air, a newcomer's first world", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			local kim = come(h, "Kim", {}, 1)
			expect(h:Reject(mia, "Together.Help", { user = mia.UserId })).toContain("left")
			expect(h:Reject(ben, "Together.Help", { user = 1 })).toContain("left")
			expect(h:Reject(kim, "Together.Help", { user = mia.UserId })).toContain("Hatch a pet")
			h:Advance(2)
			expect(h:Reject(ben, "Together.Help", { user = kim.UserId })).toContain("getting to know")
			assert(h:System("Flight"):Fly(ben, { by = "jump", base = 100 }))
			h:Advance(2)
			expect(h:Reject(ben, "Together.Help", { user = mia.UserId })).toContain("Land first")
		end)
	end)

	describe("Together server: the Great Launch", function()
		it("the pad is open for twenty seconds, for who has seen the second world", function()
			local h = server()
			local mia, kim = come(h, "Mia", { staticat = 60 }), come(h, "Kim", { budling = 30 }, 60)
			expect(h:Reject(mia, "Together.Join", {})).toContain("shortly before")
			toPad(h)
			expect(h:Reject(kim, "Together.Join", {})).toContain("second world")
			expect(h:Call(mia, "Together.Join", {}).at).toBe(QUARTER + 900)
			expect(h:Client(kim).global.Together.great.riders["u" .. mia.UserId].state).toBe("in")
			h:Advance(2)
			h:Call(mia, "Together.Join", { off = true })
			expect(next(h:Client(kim).global.Together.great.riders)).toBe(nil)
			h:Advance(20)
			expect(#h:Events(mia, "Together.Go")).toBe(0)
			expect(h:Client(mia).global.Together.great.at).toBe(0)
		end)

		it("throws both half a world above their own best, for double stars, and opens nothing", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 }, 200)
			local ben = come(h, "Ben", { pebblet = 3000 }, 9000)
			toPad(h)
			local open = h:System("Worlds"):Highest(mia)
			local out = Party.run(h, {
				function(mine)
					local result, go, plan = Party.great(mine, mia, { thumb = Pilot.GOOD, sides = true })
					return { result = result, go = go, plan = plan }
				end,
				function(mine)
					local result, go, plan = Party.great(mine, ben, { thumb = Pilot.GOOD, sides = true })
					return { result = result, go = go, plan = plan }
				end,
			})
			for index, best in { 200, 9000 } do
				local plan = out[index].plan
				expect(Laws.z(plan.base / 1.15)).toBeCloseTo(Laws.z(best) + 0.5, 2)
				expect(plan.climb).toBe(20)
				expect(plan.opens).toBe(false)
				expect(#out[index].go.launch.jumpers).toBe(2)
			end
			expect(out[1].plan.seed).toBe(out[2].plan.seed)
			local shine = h:System("Pets"):Shine(mia, { "staticat", "pebblet" })
			expect(out[1].plan.multiplier).toBeCloseTo((1 + shine) * 2, 6)
			expect(h:System("Worlds"):Highest(mia)).toBe(open)
			expect(h:System("Worlds"):Best(mia)).toBe(200)
			-- Rings passed side by side.
			local bonus = h:LastEvent(mia, "Together.Together").payload
			expect(bonus.rings > 0 and bonus.rings <= 12).toBe(true)
			expect(bonus.stars).toBe(math.floor(out[1].result.stars * 0.02 * bonus.rings))
			h:Advance(3)
			local cheer = h:LastEvent(mia, "Together.Cheer").payload
			expect(cheer.riders).toBe(2)
			local photo = h:Client(mia).global.Together.photo
			expect(#photo.riders).toBe(2)
			expect(photo.riders[2].user).toBe(cheer.user) -- the last one home
			expect(h:Section(mia, "Together").great).toBe(1)
		end)

		it("whoever does not tap stays on the ground and holds up nobody", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			toPad(h)
			h:Call(ben, "Together.Join", {}) -- and puts the phone away
			local before = stars(h, ben)
			local result = Party.great(h, mia, {})
			expect(result.stars > 0).toBe(true)
			h:Advance(5)
			expect(h:LastEvent(mia, "Together.Cheer").payload.riders).toBe(1)
			expect(stars(h, ben)).toBe(before)
			expect(#h:Events(ben, "Flight.Settled")).toBe(0)
			-- And the next one is open again.
			toPad(h)
			h:Call(ben, "Together.Join", {})
		end)

		it("who jumps alone in the last seconds, or is still flying, is simply not on the plank", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			toPad(h)
			h:Call(mia, "Together.Join", {})
			h:Call(ben, "Together.Join", {})
			assert(h:System("Flight"):Fly(ben, { by = "jump", base = 100 }))
			h:Advance(16)
			expect(#h:Events(ben, "Together.Go")).toBe(0)
			expect(#h:LastEvent(mia, "Together.Go").payload.riders).toBe(1)
		end)

		it("lying about rings pays never more than the judge has seen", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			toPad(h)
			Party.run(h, {
				function(mine)
					return Party.great(mine, mia, { thumb = Pilot.GOOD, sides = true })
				end,
				function(mine) -- never steers, and says it passed every ring
					local result = Party.great(mine, ben, { thumb = Pilot.NONE, sides = true })
					local bonus = mine:LastEvent(ben, "Together.Together").payload
					expect(bonus.rings <= result.rings).toBe(true)
					return result
				end,
			})
			h:Advance(5)
			local before = stars(h, ben)
			h:Call(ben, "Together.Side", { t = 100, x = 0, y = 0, rings = { 100, 200 } }) -- after it: nothing
			expect(stars(h, ben)).toBe(before)
		end)
	end)

	describe("Together server: the course of the week", function()
		it("waits in the fourth world and is the same for two players", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }, 200), come(h, "Ben", { pebblet = 3000 }, 9e6)
			expect(h:Reject(mia, "Together.Course")).toContain("fourth world")
			h:System("Worlds"):Reach(mia, Laws.floor(4) + 10)
			h:Advance(2)
			local a, b = h:Call(mia, "Together.Course").plan, h:Call(ben, "Together.Course").plan
			for _, name in { "seed", "base", "top", "climb", "crew", "chain", "opens" } do
				expect(a[name]).toEqual(b[name])
			end
			expect(a.climb).toBe(24)
		end)

		it("the best try counts, medals bring hearts once, nothing else is paid", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 }, 9000)
			local jar = stars(h, mia)
			local function try(thumb)
				h:Advance(2)
				local plan = h:Call(mia, "Together.Course").plan
				local result = Pilot.play(h, mia, plan, { thumb = thumb })
				expect(result.egg).toBe(false)
				expect(result.stars).toBe(0)
				return h:LastEvent(mia, "Together.CourseDone").payload
			end
			local good = try(Pilot.BEST)
			expect(good.medal >= 2).toBe(true)
			expect(good.new).toBe(good.medal)
			expect(h:Section(mia, "Together").hearts).toBe(good.medal)
			local bad = try(Pilot.NONE)
			expect(bad.points < good.points).toBe(true)
			expect(bad.best).toBe(false)
			local save = h:Section(mia, "Together")
			expect(save.week.points).toBe(good.points)
			expect(save.week.tries).toBe(2)
			expect(save.hearts).toBe(good.medal)
			expect(stars(h, mia)).toBe(jar)
			expect(h.adapters.boards["course_" .. good.week][mia.UserId]).toBe(good.points)
			-- A new week, a new page.
			h:Advance(3)
			mia = h:Rejoin(mia, 7 * 86400)
			expect(h:Section(mia, "Together").week.points).toBe(0)
			expect(h:Section(mia, "Together").hearts).toBe(good.medal)
		end)

		it("a way is taken only after a new best, and only a real one", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 }, 9000)
			local way = Rules.pack({ { x = 0, y = 0 }, { x = 5, y = 5 } })
			h:Call(mia, "Together.Way", { way = way })
			expect(h:Section(mia, "Together").week.way).toBe("")
			Pilot.play(h, mia, h:Call(mia, "Together.Course").plan, {})
			expect(h:Reject(mia, "Together.Way", { way = "<b>" }) ~= nil).toBe(true)
			h:Advance(2)
			h:Call(mia, "Together.Way", { way = way })
			expect(h:Section(mia, "Together").week.way).toBe(way)
			h:Advance(2)
			h:Call(mia, "Together.Way", { way = Rules.pack({ { x = 9, y = 0 } }) })
			expect(h:Section(mia, "Together").week.way).toBe(way)
		end)

		it("friends on other servers fly along as ghosts, strangers do not", function()
			local network = MockAdapters.network()
			local first, second = server({ network = network }), server({ network = network })
			local mia = come(first, "Mia", { staticat = 60 }, 9000, 71)
			Pilot.play(first, mia, first:Call(mia, "Together.Course").plan, {})
			local way = Rules.pack({ { x = 3, y = 1 }, { x = 5, y = 5 } })
			first:Call(mia, "Together.Way", { way = way })
			local zoe = come(first, "Zoe", { staticat = 60 }, 9000, 73)
			first:Leave(zoe)
			first:Leave(mia)

			second.adapters.friends[72] = { [71] = true, [99] = true }
			local ben = come(second, "Ben", { pebblet = 300 }, 200, 72)
			second:Advance(10)
			local friends = second:Client(ben).session.Together.friends
			expect(friends.u71.name).toBe("Mia")
			expect(friends.u71.way).toBe(way)
			expect(friends.u71.best).toBe(9000)
			expect(friends.u73).toBe(nil)
			expect(friends.u99).toBe(nil)

			-- The store is down, or holds nonsense: nobody notices.
			network.ranches[71] = { together = { name = 5, way = {} } }
			network.ranches[74] = { together = { name = "Kim", best = 0 / 0, points = "x", way = "??" } }
			second.adapters.friends[75] = { [71] = true, [74] = true }
			local lea = come(second, "Lea", { pebblet = 300 }, 200, 75)
			second:Advance(10)
			friends = second:Client(lea).session.Together.friends
			expect(friends.u71).toBe(nil)
			expect(friends.u74).toEqual({ user = 74, name = "Kim", best = 0, week = 0, points = 0, way = "" })
			network.ranchesDown = true
			second.adapters.leaderboardsDown = true
			second:Rejoin(lea, 5)
			second:Advance(300)
			expect(#t.warnings).toBe(0)
		end)

		it("the wall shows the week's best chains with names", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 }, 200)
			h.adapters.names[5] = "Faraway"
			h.adapters.boards["chain_" .. Rules.week(h.kernel.Clock.Now())] = { [5] = 40 }
			Party.jump(h, mia, { thumb = Pilot.BEST })
			h:Advance(125)
			local wall = h:Client(mia).global.Together.wall
			expect(wall[1]).toEqual({ user = 5, name = "Faraway", value = 40 })
			expect(wall[2].name).toBe("Mia")
			expect(wall[2].value > 3).toBe(true)
		end)
	end)

	describe("Together server: visits", function()
		it("a sticker brings a heart to both, once a day", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			local hearts = h:System("Pets"):Get(ben, "pebblet").hearts
			h:Call(ben, "Together.Sticker", { user = mia.UserId, sticker = "crown" })
			expect(h:System("Pets"):Get(ben, "pebblet").hearts).toBe(hearts + 1)
			expect(h:LastEvent(mia, "Together.Stuck").payload.name).toBe("Ben")
			expect(h:Section(mia, "Together").hearts).toBe(1)
			h:Advance(3)
			local plot = "p" .. h:System("Ranch"):PlotOf(mia)
			expect(h:Client(ben).global.Ranch.plots[plot].together.stickers).toEqual({
				{ s = "crown", n = "Ben" },
			})
			expect(h:Reject(ben, "Together.Sticker", { user = mia.UserId, sticker = "star" })).toContain(
				"today"
			)
			ben = h:Rejoin(ben, 60) -- leaving does not make a new day
			expect(h:Reject(ben, "Together.Sticker", { user = mia.UserId, sticker = "star" })).toContain(
				"today"
			)
			h:Advance(86400)
			h:Call(ben, "Together.Sticker", { user = mia.UserId, sticker = "star" })

			local mine = h:System("Pets"):Get(mia, "staticat").hearts
			expect(h:Call(mia, "Together.Heart", { line = "staticat" }).hearts).toBe(1)
			h:Advance(1)
			h:Call(mia, "Together.Heart", { line = "staticat" })
			h:Advance(1)
			expect(h:Reject(mia, "Together.Heart", { line = "staticat" })).toContain("No hearts")
			expect(h:System("Pets"):Get(mia, "staticat").hearts).toBe(mine + 2)
		end)

		it("refuses a sticker of one's own making, oneself, a pet one does not have", function()
			local h = server()
			local mia, ben = come(h, "Mia", { staticat = 60 }), come(h, "Ben", { pebblet = 300 })
			expect(h:Reject(ben, "Together.Sticker", { user = mia.UserId, sticker = "rude" })).toContain(
				"box"
			)
			h:Advance(1)
			expect(h:Reject(ben, "Together.Sticker", { user = ben.UserId, sticker = "star" })).toContain(
				"left"
			)
			h:Advance(1)
			expect(
				h:Reject(ben, "Together.Sticker", { user = mia.UserId, sticker = "star", line = "staticat" })
			).toContain("your own")
			expect(#h:Section(mia, "Together").stickers).toBe(0)
		end)

		it("twelve visitors in a day: every sticker stays, eight hearts", function()
			local h = server()
			local mia = come(h, "Mia", { staticat = 60 })
			for index = 1, 12 do
				local guest = come(h, "Guest" .. index, { pebblet = 300 })
				h:Call(guest, "Together.Sticker", { user = mia.UserId, sticker = "paw" })
				h:Leave(guest)
			end
			expect(h:Section(mia, "Together").hearts).toBe(8)
			expect(#h:Section(mia, "Together").stickers).toBe(12)
		end)

		it(
			"along on the owner's next jump: just as high, a quarter of the stars, no egg, no new world",
			function()
				local h = server()
				local mia, ben =
					come(h, "Mia", { staticat = 4000 }, 9000), come(h, "Ben", { budling = 25 }, 60)
				h:Call(ben, "Together.Along", { user = mia.UserId })
				local launch = h:Call(mia, "Seesaw.Jump", { id = h:Client(mia).session.Flight.next.id })
				local plan = Party.taps(h, mia, launch)
				local mine = h:LastEvent(ben, "Together.Aboard").payload.plan
				expect(mine.base).toBe(plan.base)
				local before = stars(h, ben)
				local result = Pilot.play(h, ben, mine, {})
				expect(result.egg).toBe(false)
				expect(stars(h, ben) - before).toBe(
					math.floor(0.25 * result.caught * Laws.starValue(1) + 1e-6)
				)
				expect(h:System("Worlds"):Highest(ben)).toBe(1)
				expect(h:Client(ben).session.Together.along).toBe(false)
			end
		)
	end)

	describe("Together server: hello", function()
		it("two hands within five seconds clap, for everybody to see", function()
			local h = server()
			local mia, ben, kim = come(h, "Mia", {}), come(h, "Ben", {}), come(h, "Kim", {})
			expect(h:Call(mia, "Together.Five", { user = ben.UserId }).clap).toBe(false)
			expect(h:LastEvent(ben, "Together.Hand").payload).toEqual({ user = mia.UserId, to = ben.UserId })
			h:Advance(2)
			expect(h:Call(ben, "Together.Five", { user = mia.UserId }).clap).toBe(true)
			expect(#h:Events(kim, "Together.Clap")).toBe(1)
			h:Advance(1)
			h:Call(mia, "Together.Five", { user = ben.UserId })
			h:Advance(6)
			expect(h:Call(ben, "Together.Five", { user = mia.UserId }).clap).toBe(false)
			h:Call(mia, "Together.Wave", { kind = "hello" })
			expect(#h:Events(kim, "Together.Waved")).toBe(1)
			expect(#h:Events(mia, "Together.Waved")).toBe(0)
			expect(h:Reject(mia, "Together.Wave", { kind = "rude words" }) ~= nil).toBe(true)
		end)
	end)
end
