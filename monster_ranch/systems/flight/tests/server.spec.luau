-- Flight, the server: whole flights through its own door with the real Pets, Worlds and Eggs, and everything that can be
-- late, lost, doubled or forged on the way.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Weather = t.Shared("Eggs", "Weather")
	local Pilot = require("./Pilot")(t)

	local function start(lines: { string }?)
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight" } })
		local p = h:Join()
		for _, line in lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		return h, p, h:System("Flight"), h:System("Pets")
	end

	local function launch(more: { [string]: any }?): any
		local options: any = { by = "jump", base = 180, jumpers = { "staticat" } }
		for key, value in more or {} do
			options[key] = value
		end
		return options
	end

	describe("Flight server", function()
		it("a whole flight: the sum of the phone, the egg, the record, once", function()
			local h, p, flight, pets = start()
			local landed = {}
			h.kernel.Bus:Subscribe("Flight.Landed", function(_, result)
				table.insert(landed, result)
			end)
			local plan = flight:Fly(p, launch())
			expect(flight:Running(p)).toBe("jump")
			local result, pick, top, up = Pilot.play(h, p, plan, { tap = 40 })
			expect(result.left).toBe(false)
			expect(result.rings).toBe(up.tally.rings)
			expect(result.caught).toBe(up.tally.caught)
			expect(result.of).toBe(up.tally.of)
			expect(result.metres).toBeCloseTo(plan.base * Laws.ringPush(up.tally.rings), 6)
			expect(result.metres).toBe(top.metres)
			expect(result.record).toBe(true)
			expect(result.bullseye).toBe(true)
			expect(result.stars).toBe(math.floor(up.tally.plain * plan.multiplier * 1.1 + 1e-6))
			expect(result.stars > 0).toBe(true)
			expect(pets:Stars(p)).toBe(result.stars)
			expect(result.nest).toBe(pick.nest)
			expect(result.egg.new).toBe(result.egg.line ~= "staticat")
			expect(pets:Has(p, result.egg.line)).toBe(true)
			expect(flight:Running(p)).toBe(nil)
			expect(h:Section(p, "Flight").flights).toBe(1)
			expect(flight:Last(p)).toBe(math.floor(up.tally.plain * plan.multiplier))
			-- The answer got lost: the same again, and nothing twice.
			h:Advance(2)
			local again = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {}, tap = 0 })
			expect(again).toEqual(result)
			expect(pets:Stars(p)).toBe(result.stars)
			expect(h:System("Eggs"):Hatched(p)).toBe(1)
			expect(#landed).toBe(1)
		end)

		it("ten flights of ten thumbs: every one is paid in full", function()
			local h, p, flight, pets = start({ "staticat", "inklet", "budling" })
			local sum = 0
			for index = 1, 10 do
				local base = 60 * 4 ^ (index / 2)
				h:Advance(3)
				local plan = flight:Fly(p, launch({ base = base, crew = { { line = "budling" } } }))
				local thumb = if index % 2 == 0 then Pilot.USUAL else Pilot.NEW
				local result, pick, _, up = Pilot.play(h, p, plan, { thumb = thumb, seed = index })
				local factor = plan.multiplier
				local wait = math.floor(up.tally.plain * factor + 1e-6)
				-- glow rings and the cell bring no stars, so the way up is the whole sum
				expect(result.stars).toBe(wait)
				expect(result.bullseye).toBe(false)
				expect(result.nest).toBe(pick.nest)
				sum += result.stars
			end
			expect(pets:Stars(p)).toBe(sum)
			expect(h:System("Eggs"):Hatched(p)).toBe(10)
		end)

		it("nobody is up before the clock allows it", function()
			local h, p, flight, pets = start()
			local plan = flight:Fly(p, launch())
			h:Advance(0.5)
			local top = h:Call(
				p,
				"Flight.Top",
				{ id = plan.id, way = { 10, 0, 0 }, caught = {}, t = math.floor(plan.climb * 100) }
			)
			expect(top.wait > plan.climb - 2).toBe(true)
			local pick = h:Call(p, "Flight.Pick", { id = plan.id, nest = 1 })
			expect(pick.wait > 0).toBe(true)
			local land = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {}, tap = 0 })
			expect(land.wait > plan.climb - 2).toBe(true)
			expect(pets:Stars(p)).toBe(0)
			-- All stars claimed at once, up to what the clock allows: nothing hangs in the first second.
			local all = {}
			for index = 1, 200 do
				all[index] = index
			end
			local report = h:Call(
				p,
				"Flight.Report",
				{ id = plan.id, leg = 1, way = { 100, 0, 0, 2000, 0, 0 }, caught = all }
			)
			expect(report.at <= 1.6).toBe(true)
			-- The clock runs, nothing was reported: she lands with nothing but the height of the jump.
			h:Advance(plan.climb)
			h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {} })
			h:Advance(20)
			local result = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {} })
			expect(result.stars < 12).toBe(true) -- what a thumb could have reached in that half second
			expect(result.metres).toBeCloseTo(plan.base * Laws.ringPush(result.rings), 6)
			expect(result.rings <= 1).toBe(true)
			expect(result.counts).toBe(true)
			expect(result.egg ~= false).toBe(true)
		end)

		it("foreign and old numbers are gone, a second flight is refused", function()
			local h, p, flight = start()
			expect(h:Call(p, "Flight.Report", { id = 7, leg = 1, way = {}, caught = {} }).gone).toBe(true)
			local plan = flight:Fly(p, launch())
			local other, why = flight:Fly(p, launch())
			expect(other).toBe(nil)
			expect(why).toContain("in the air")
			expect(h:Call(p, "Flight.Pick", { id = plan.id + 1, nest = 1 }).gone).toBe(true)
			expect(h:Call(p, "Flight.Land", { id = plan.id + 1, way = {}, caught = {} }).gone).toBe(true)
			-- A dive nobody asked for yet, and a piece of the climb after its end.
			local early =
				h:Call(p, "Flight.Report", { id = plan.id, leg = 2, way = { 50, 0, 0 }, caught = { 1 } })
			expect(early.at).toBe(0)
			Pilot.play(h, p, plan, { stop = "top" })
			local late =
				h:Call(p, "Flight.Report", { id = plan.id, leg = 1, way = { 50, 0, 0 }, caught = { 1 } })
			expect(late.at).toBe(0)
		end)

		it("Top and Pick answer the same when they come again", function()
			local h, p, flight = start()
			local plan = flight:Fly(p, launch({ base = 400 }))
			local pick, top = Pilot.play(h, p, plan, { stop = "dive", nest = 2 })
			expect(pick.nest).toBe(2)
			h:Advance(2)
			local again = h:Call(p, "Flight.Top", { id = plan.id, way = {}, caught = {}, t = 100 })
			expect(again).toEqual(top)
			expect(h:Call(p, "Flight.Pick", { id = plan.id, nest = 1 })).toEqual(pick)
		end)

		it("a nest she never passed, a weather that is not there and a late tap give nothing", function()
			local h, p, flight = start()
			local plan = flight:Fly(p, launch())
			local top = Pilot.play(h, p, plan, { stop = "top" })
			local pick = h:Call(p, "Flight.Pick", { id = plan.id, nest = 9, coat = "prism" })
			expect(pick.nest).toBe(top.nest)
			expect(pick.coat).toBe(false)
			expect(pick.size).toBe(1)
			h:Advance(pick.seconds)
			local result = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {}, tap = 121 })
			expect(result.bullseye).toBe(false)
			expect(result.coat).toBe(false)
			expect(result.glow).toBe(0)
		end)

		it("leaving on the way: paid, the egg waits at home, the place stays open", function()
			for _, stop in { "climb", "top", "dive" } do
				local h, p, flight, pets = start()
				local plan = flight:Fly(p, launch({ base = 380 }))
				Pilot.play(h, p, plan, { stop = stop })
				expect(pets:Stars(p)).toBe(0)
				local again = h:Rejoin(p, 600)
				local stars = h:System("Pets"):Stars(again)
				expect(stars > 0).toBe(true)
				local shell = h:System("Eggs"):Shell(again)
				expect(shell ~= false).toBe(true)
				expect(h:System("Pets"):Has(again, shell.line)).toBe(true)
				expect(h:System("Worlds"):Highest(again)).toBe(if stop == "climb" then 2 else 3)
				expect(h:Section(again, "Flight").flights).toBe(1)
				-- A price for wishes comes only from a flight that was flown.
				expect(flight:Last(again)).toBe(0)
				expect(h:Client(again).session.Flight.running).toBe(false)
			end
		end)

		it("a server that goes down settles every flight first", function()
			local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight" } })
			local p = h:Join()
			h:System("Pets"):Welcome(p, "staticat")
			local plan = h:System("Flight"):Fly(p, launch())
			Pilot.play(h, p, plan, { stop = "dive" })
			h.kernel:Shutdown()
			local adapters = t.MockAdapters.new()
			adapters.store = h.adapters.store -- the same data store, another server
			local other =
				t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight" }, adapters = adapters })
			local again = other:Join(p.UserId)
			expect(other:System("Pets"):Stars(again) > 0).toBe(true)
			expect(other:System("Eggs"):Shell(again) ~= false).toBe(true)
		end)

		it("thirty seconds without a word: the server brings her home and says so", function()
			local h, p, flight, pets = start()
			local plan = flight:Fly(p, launch())
			Pilot.play(h, p, plan, { stop = "climb" })
			h:Advance(25)
			expect(flight:Running(p)).toBe("jump")
			h:Advance(8)
			expect(flight:Running(p)).toBe(nil)
			local settled = h:LastEvent(p, "Flight.Settled").payload
			expect(settled.id).toBe(plan.id)
			expect(settled.left).toBe(true)
			expect(settled.stars).toBe(pets:Stars(p))
			expect(settled.metres).toBeCloseTo(plan.base * Laws.ringPush(settled.rings), 6)
			-- The phone wakes up and asks: it gets the same Result.
			local late = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {}, tap = 0 })
			expect(late.stars).toBe(settled.stars)
			expect(late.bullseye).toBe(false)
		end)

		it("a Land that never came is settled by the next launch", function()
			local h, p, flight = start()
			local plan = flight:Fly(p, launch())
			Pilot.play(h, p, plan, { stop = "dive" })
			expect((flight:Fly(p, launch()))).toBe(nil)
			h:Advance(12)
			local other = flight:Fly(p, launch())
			expect(other.id).toBe(plan.id + 1)
			expect(h:LastEvent(p, "Flight.Settled").payload.id).toBe(plan.id)
		end)

		it("only her own height opens places", function()
			local h, p, flight = start()
			local worlds = h:System("Worlds")
			local plan = flight:Fly(p, launch({ by = "great", base = 1500, opens = false, factor = 2 }))
			local result = Pilot.play(h, p, plan, {})
			expect(result.place).toBe(4)
			expect(result.record).toBe(false)
			expect(worlds:Highest(p)).toBe(1)
			-- The nests of a Great Launch are open to her all the same.
			expect(result.nest).toBe(4)
			-- 95 m and a few rings are more than the 100 m of the next floor.
			plan = flight:Fly(p, launch({ base = 95 }))
			local _, _, top = Pilot.play(h, p, plan, {})
			expect(top.metres > 100).toBe(true)
			expect(top.opened).toEqual({ 2 })
			expect(worlds:Highest(p)).toBe(2)
		end)

		it(
			"shine, coats and shares in one pot, factors on top, and the price of a wish without them",
			function()
				local h, p, flight, pets = start({ "staticat", "inklet" })
				flight:RegisterStarShare("Test", function()
					return 0.25
				end)
				flight:RegisterStarFactor("Wind", function(_, by)
					return if by == "jump" then 2 else 1
				end)
				local save = h:Section(p, "Pets")
				save.pets.staticat.twins = 3
				save.pets.staticat.coats = { "frost", "ember" }
				local shine = pets:Shine(p, { "staticat" })
				expect(shine > 0).toBe(true)
				local plan = flight:Fly(p, launch())
				expect(plan.multiplier).toBeCloseTo((1 + shine + 0.02 + 0.25) * 2, 9)
				local result, _, _, up = Pilot.play(h, p, plan, {})
				expect(result.stars).toBe(math.floor(up.tally.plain * plan.multiplier + 1e-6))
				expect(flight:Last(p)).toBe(math.floor(up.tally.plain * plan.multiplier / 2 + 1e-6))
				-- Whose shine counts can be told; nobody's is nobody's.
				plan = flight:Fly(p, launch({ by = "mama", shine = {} }))
				expect(plan.multiplier).toBeCloseTo(1.27, 9)
			end
		)

		it("a fixed sum, a fixed egg and a flight without one", function()
			local h, p, flight, pets = start()
			local plan =
				flight:Fly(p, launch({ pay = 240, egg = { line = "budling", counts = false, size = 2 } }))
			local result = Pilot.play(h, p, plan, { tap = 0 })
			expect(result.stars).toBe(240)
			expect(pets:Stars(p)).toBe(240)
			expect(result.egg.line).toBe("budling")
			expect(result.egg.size).toBe(2)
			expect(h:Section(p, "Eggs").misses).toBe(0)
			plan = flight:Fly(p, launch({ by = "mama", egg = false }))
			result = Pilot.play(h, p, plan, {})
			expect(result.egg).toBe(false)
			expect(result.coat).toBe(false)
			expect(h:System("Eggs"):Hatched(p)).toBe(1)
		end)

		it(
			"who wears what: the trail stands in the plan and in what others see, nonsense is left out",
			function()
				local h, p, flight = start()
				local worn = "ducks"
				flight:RegisterTrail("Test", function(player)
					return if player == p then worn else nil
				end)
				local plan = flight:Fly(p, launch())
				expect(plan.trail).toBe("ducks")
				local row = h.kernel.State:GlobalRoot("Flight").flyers["u" .. p.UserId]
				expect(row.trail).toBe("ducks")
				flight:Settle(p)
				worn = "<b>gold"
				expect(flight:Fly(p, launch()).trail).toBe(nil)
			end
		)

		it("the promise counts only flights that reached their third ring", function()
			local h, p, flight = start()
			flight:Fly(p, launch())
			h:Advance(1.5)
			flight:Settle(p)
			expect(h:System("Eggs"):Hatched(p)).toBe(1)
			expect(h:Section(p, "Eggs").misses).toBe(0)
			h.kernel.Rng.Next = function()
				return 0.99
			end
			local plan = flight:Fly(p, launch())
			Pilot.play(h, p, plan, {})
			h.kernel.Rng.Next = nil
			expect(h:Section(p, "Eggs").misses).toBe(1)
		end)

		it("weather over the nest: the cell charges the egg, and the coat reaches the pet", function()
			local h, p, flight, pets = start({ "staticat", "bubblin", "jellow", "tempestray", "gulperling" })
			h:System("Worlds"):Reach(p, 2000)
			-- Waits for a storm over Jelly Lagoon that lasts through the flight.
			local now = h.kernel.Clock.Now()
			while not (Weather.at(2, now + 25) and Weather.at(2, now + 60)) do
				h:Advance(30)
				now = h.kernel.Clock.Now()
			end
			local plan = flight:Fly(p, launch({ base = 500 }))
			local result, pick = Pilot.play(h, p, plan, { nest = 2, thumb = Pilot.BEST })
			expect(pick.coat).toBe(Weather.at(2, now + 30))
			expect(result.coat).toBe(pick.coat)
			expect(result.glow >= 7).toBe(true) -- the cloud costs one ring at most
			expect(result.egg.coat).toBe(pick.coat)
			expect(table.find(pets:Get(p, result.egg.line).coats, pick.coat) ~= nil).toBe(true)
		end)

		it("sky rules tell how many of their stars were caught", function()
			local h, p, flight = start()
			h:System("Worlds"):Reach(p, 1e6)
			local plan = flight:Fly(p, launch({ rule = "heavy" }))
			local result, _, _, up = Pilot.play(h, p, plan, { thumb = Pilot.BEST })
			expect(result.rules.heavy.of).toBe(up.tally.of)
			expect(result.rules.heavy.caught > result.rules.heavy.of * 0.6).toBe(true)
		end)

		it("others see who is up, with which crew, and when she is down again", function()
			local h, p, flight = start({ "staticat", "budling" })
			local q = h:Join()
			local key = "u" .. p.UserId
			local plan = flight:Fly(p, launch({ crew = { { line = "budling" } } }))
			h:Step()
			local seen = h:Client(q).global.Flight.flyers[key]
			expect(seen.leg).toBe(1)
			expect(seen.crew).toEqual({ "budling" })
			expect(seen.seconds).toBe(plan.climb)
			Pilot.play(h, p, plan, { stop = "dive" })
			h:Step()
			seen = h:Client(q).global.Flight.flyers[key]
			expect(seen.leg).toBe(2)
			expect(seen.top > plan.top).toBe(true)
			flight:Settle(p)
			h:Step()
			expect(h:Client(q).global.Flight.flyers[key]).toBe(nil)
		end)

		it("an egg that breaks in the draw never pays twice", function()
			local h, p, flight, pets = start()
			local eggs = h:System("Eggs")
			local draw = eggs.Draw
			eggs.Draw = function()
				error("the shop is closed")
			end
			local plan = flight:Fly(p, launch())
			Pilot.play(h, p, plan, { stop = "dive" })
			h:Advance(12)
			h:Invoke(p, "Flight.Land", { id = plan.id, way = {}, caught = {} })
			local stars = pets:Stars(p)
			expect(stars > 0).toBe(true)
			h:Advance(2)
			local again = h:Call(p, "Flight.Land", { id = plan.id, way = {}, caught = {} })
			expect(again.stars).toBe(stars)
			expect(pets:Stars(p)).toBe(stars)
			eggs.Draw = draw
			table.clear(t.warnings)
		end)
	end)
end
