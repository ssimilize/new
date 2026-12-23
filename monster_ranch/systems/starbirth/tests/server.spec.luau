-- Star Birth, the server: with the real pets, flight, seesaw and ranch. The launch is played through Seesaw.Taps.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Config = t.Shared("Starbirth", "Config")

	local TON = 1000

	local function weight(h, p, line: string, kg: number)
		local pet = h:Section(p, "Pets").pets[line]
		pet.eaten = math.ceil(Laws.eatenFor(kg, pet.rank))
	end

	-- Three jump: staticat with 100 t is ready, budling with 80 t and inklet with 40 t can lift her. Cometkit is at home.
	local function start()
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "starbirth" },
		})
		local p = h:Join()
		for _, line in { "staticat", "budling", "inklet", "cometkit" } do
			h:System("Pets"):Welcome(p, line)
		end
		h:Section(p, "Seesaw").places = 3
		h:Call(p, "Pets.Team", { jump = { "budling", "staticat", "inklet" }, fly = {} })
		weight(h, p, "staticat", 100 * TON)
		weight(h, p, "budling", 80 * TON)
		weight(h, p, "inklet", 40 * TON)
		return h, p, h:System("Starbirth"), h:System("Pets")
	end

	local function nextId(h, p): number
		return h:Client(p).session.Flight.next.id
	end

	local function begin(h, p, line: string?)
		return h:Call(p, "Starbirth.Begin", { id = nextId(h, p), line = line or "staticat" })
	end

	local function taps(h, p, show, list: { number }?)
		h:Advance(show.last)
		return h:Call(p, "Seesaw.Taps", { id = show.id, taps = list or { 0, 0 } })
	end

	local function stored(h, p)
		return h.adapters.store["player_" .. p.UserId].data
	end

	-- Every star in the sky is a rank in a bowl, and the other way round.
	local function same(save): boolean
		local ranks, stars = 0, 0
		for _, pet in save.Pets.pets do
			ranks += pet.rank
		end
		for _, row in save.Starbirth.sky do
			stars += row.stars
		end
		return ranks == stars and stars == save.Starbirth.births
	end

	describe("Star Birth server", function()
		it("the others jump, she leaves, a constellation stays and a newborn comes home", function()
			local h, p, birth, pets = start()
			local mine = h:Section(p, "Pets").pets.staticat
			mine.name, mine.twins, mine.hearts, mine.coats = "Mia", 3, 9, { "thunder" }
			h:System("Worlds"):Reach(p, 5000)
			local open = h:System("Worlds"):Highest(p)
			local told = {}
			h.kernel.Bus:Subscribe("Starbirth.Born", function(_, detail)
				table.insert(told, detail)
			end)

			local id = nextId(h, p)
			local show = begin(h, p)
			expect(show.id).toBe(id)
			expect(show.by).toBe("birth")
			expect({ show.jumpers[1].line, show.jumpers[2].line, #show.jumpers }).toEqual({
				"inklet",
				"budling",
				2,
			})
			expect(show.ruler).toBeCloseTo(50 * 1.2, 1e-3)
			expect(show.line).toBe("staticat")
			expect(show.name).toBe("Mia")
			expect(show.plot).toBe(1)
			expect(show.kg).toBeCloseTo(100 * TON, 1)
			expect(birth:Running(p)).toBe("staticat")
			-- Until the plank snaps nothing is written.
			expect(mine.rank).toBe(0)
			expect(birth:Births(p)).toBe(0)

			local answer = taps(h, p, show, { 0, 100 })
			expect(answer.grades).toEqual({ 1, 2 })
			expect(answer.flight).toBe(nil)
			expect(pets:Kg(p, "staticat")).toBe(20)
			expect(mine.rank).toBe(1)
			expect({ mine.name, mine.twins, mine.hearts, mine.coats[1] }).toEqual({ "Mia", 3, 9, "thunder" })
			expect(h:System("Worlds"):Highest(p)).toBe(open)
			expect(pets:Kg(p, "budling")).toBeCloseTo(80 * TON, 1)
			expect(birth:Constellations(p)).toEqual({ staticat = { stars = 1, slot = 1 } })
			expect(birth:Running(p)).toBe(nil)
			expect(h:Client(p).profile.Starbirth).toEqual({
				births = 1,
				sky = { staticat = { stars = 1, slot = 1 } },
			})
			local born = h:LastEvent(p, "Starbirth.Born").payload
			expect(born).toEqual({
				user = p.UserId,
				id = id,
				line = "staticat",
				name = "Mia",
				rank = 1,
				kg = show.kg,
				stars = 1,
				slot = 1,
				births = 1,
				grades = { 1, 2 },
				beat = answer.beat,
				full = false,
			})
			expect(told).toEqual({ born })
			expect(stored(h, p).Starbirth.births).toBe(1) -- it asked for a save at once
			-- Four times the appetite: a quarter of the stars.
			pets:AddStars(p, math.ceil(Laws.eatenFor(100 * TON) / 4), "test")
			h:Call(p, "Pets.Feed", { line = "staticat", stars = pets:Stars(p) })
			expect(pets:Kg(p, "staticat")).toBeCloseTo(100 * TON, 1)
		end)

		it("no tap at all, forged ones or late ones: she is born all the same, and once", function()
			local h, p, birth = start()
			local show = begin(h, p)
			h:Advance(show.last + Config.GRACE - 0.5)
			expect(birth:Births(p)).toBe(0)
			h:Advance(1)
			expect(birth:Births(p)).toBe(1)
			local born = h:LastEvent(p, "Starbirth.Born").payload
			expect(born.grades).toEqual({ 3, 3 })
			-- The taps come after all. They cost nothing and bring nothing.
			h:Call(p, "Seesaw.Taps", { id = show.id, taps = { 0, 0 } })
			h:Advance(30)
			expect(birth:Births(p)).toBe(1)
			expect(#h:Events(p, "Starbirth.Born")).toBe(1)
			expect(#h:Events(p, "Starbirth.Off")).toBe(0)
			expect(h:System("Seesaw"):Busy(p)).toBe(false)

			-- In the first second, and seven of them.
			weight(h, p, "budling", 100 * TON)
			weight(h, p, "inklet", 100 * TON)
			show = begin(h, p, "budling")
			h:Call(p, "Seesaw.Taps", { id = show.id, taps = { 0, 0, 0, 0, 0, 0, 0 } })
			expect(birth:Births(p)).toBe(2)
			expect(h:LastEvent(p, "Starbirth.Born").payload.grades).toEqual({ 3, 3 })
			h:Advance(30)
			expect(birth:Births(p)).toBe(2)
		end)

		it("refuses with a reason, and nothing has happened", function()
			local h, p, birth, pets = start()
			local eaten = h:Section(p, "Pets").pets.staticat.eaten
			local id = nextId(h, p)
			expect(begin(h, p, "yetikit")).toEqual({ refused = "unknown" })
			h:Advance(1)
			expect(begin(h, p, "cometkit")).toEqual({ refused = "not_jumping" })
			h:Advance(1)
			expect(begin(h, p, "budling")).toEqual({ refused = "too_light" })
			h:Advance(1)
			weight(h, p, "inklet", 10 * TON)
			expect(begin(h, p)).toEqual({ refused = "others_light" })
			h:Advance(1)
			h:Call(p, "Pets.Team", { jump = { "staticat" }, fly = {} })
			expect(begin(h, p)).toEqual({ refused = "others_light" })
			h:Call(p, "Pets.Team", { jump = { "budling", "staticat", "inklet" }, fly = {} })
			weight(h, p, "inklet", 40 * TON)
			expect(nextId(h, p)).toBe(id) -- a refusal spends no flight
			for _, payload in
				{
					{ id = id, line = "bigmama" },
					{ id = id },
					{ id = id, line = "staticat", kg = 1e9 },
					{ id = 0.5, line = "staticat" },
				} :: { any }
			do
				expect(h:Reject(p, "Starbirth.Begin", payload)).toBe("BadRequest")
			end
			h:Advance(2)

			-- The team is on its way already.
			local launch = h:Call(p, "Seesaw.Jump", { id = id })
			expect(begin(h, p)).toEqual({ refused = "busy" })
			h:Advance(launch.last)
			h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 0, 0, 0 } })
			expect(begin(h, p)).toEqual({ refused = "flying" })
			h:System("Flight"):Settle(p)
			expect(h:Section(p, "Pets").pets.staticat.eaten).toBe(eaten)
			expect(birth:Births(p)).toBe(0)
			expect(pets:Get(p, "staticat").rank).toBe(0)
			expect(#h:Events(p, "Starbirth.Begun")).toBe(0)
			h:Advance(1)
			expect(begin(h, p).refused).toBe(nil)
		end)

		it("two at once, and the same one twice, are one birth", function()
			local h, p, birth = start()
			weight(h, p, "budling", 100 * TON)
			local id = nextId(h, p)
			local show = h:Call(p, "Starbirth.Begin", { id = id, line = "staticat" })
			expect(h:Call(p, "Starbirth.Begin", { id = id, line = "staticat" })).toEqual(show)
			h:Advance(1)
			expect(begin(h, p, "budling")).toEqual({ refused = "busy" })
			expect(h:Reject(p, "Seesaw.Jump", { id = nextId(h, p) })).toContain("on their way")
			expect(#h:Events(p, "Starbirth.Begun")).toBe(1)
			-- Taps of a launch that nobody made.
			expect(h:Call(p, "Seesaw.Taps", { id = show.id + 5, taps = { 0, 0 } }).gone).toBe(true)
			expect(birth:Births(p)).toBe(0)
			h:Advance(1)
			taps(h, p, show)
			-- The answer was lost: the same question tells how it ended.
			h:Advance(1)
			local again = h:Call(p, "Starbirth.Begin", { id = id, line = "staticat" })
			expect(again.born).toEqual(h:LastEvent(p, "Starbirth.Born").payload)
			h:Call(p, "Seesaw.Taps", { id = show.id, taps = { 0, 0 } })
			expect(birth:Births(p)).toBe(1)
			-- And now the newborn at once again.
			h:Advance(1)
			expect(begin(h, p)).toEqual({ refused = "too_light" })
		end)

		it("a rank is only for the bowl that was weighed", function()
			local h, p, birth, pets = start()
			local show = begin(h, p)
			-- The full bowl to a pet at home, an empty one onto the plank.
			h:Call(p, "Pets.Swap", { a = "staticat", b = "cometkit" })
			taps(h, p, show)
			expect(h:LastEvent(p, "Starbirth.Off").payload).toEqual({
				user = p.UserId,
				id = show.id,
				why = "bowl",
			})
			expect(birth:Births(p)).toBe(0)
			expect(pets:Kg(p, "cometkit")).toBeCloseTo(100 * TON, 1)
			expect(pets:Get(p, "staticat").rank).toBe(0)
			h:Advance(30)
			expect(same(h.kernel.Data:Get(p))).toBe(true)

			-- Before the birth it is allowed: rank and weight of the bowl, the constellation of who flew.
			h:Call(p, "Pets.Swap", { a = "staticat", b = "inklet" })
			h:Call(p, "Pets.Swap", { a = "inklet", b = "cometkit" })
			taps(h, p, begin(h, p, "inklet"))
			expect(birth:Constellations(p)).toEqual({ inklet = { stars = 1, slot = 1 } })
			-- Her empty bowl with its rank goes to budling: nobody is ready, nothing is gained.
			h:Advance(1)
			h:Call(p, "Pets.Swap", { a = "inklet", b = "budling" })
			expect(begin(h, p, "inklet")).toEqual({ refused = "too_light" })
			h:Advance(1)
			expect(begin(h, p, "budling")).toEqual({ refused = "too_light" })
			expect(same(h.kernel.Data:Get(p))).toBe(true)
		end)

		it("what she eats on the plank goes back into the jar", function()
			local h, p, birth, pets = start()
			pets:AddStars(p, 9000, "test")
			local show = begin(h, p)
			h:Call(p, "Pets.Feed", { line = "staticat", stars = 7000 })
			h:Call(p, "Pets.Feed", { line = "inklet", stars = 500 })
			taps(h, p, show)
			expect(birth:Births(p)).toBe(1)
			expect(pets:Stars(p)).toBe(8500)
			expect(pets:Kg(p, "staticat")).toBe(20)
		end)

		it("leaving in the middle: she stands at home, as heavy as before", function()
			local h, p, birth, pets = start()
			local neighbour = h:Join()
			local kg = pets:Kg(p, "staticat")
			local show = begin(h, p)
			h:Advance(2)
			local again = h:Rejoin(p, 60)
			expect(h:LastEvent(neighbour, "Starbirth.Off").payload).toEqual({
				user = p.UserId,
				id = show.id,
				why = "left",
			})
			expect(pets:Kg(again, "staticat")).toBe(kg)
			expect(birth:Births(again)).toBe(0)
			expect(birth:Constellations(again)).toEqual({})
			h:Advance(30)
			expect(#h:Events(neighbour, "Starbirth.Born")).toBe(0)
			expect(begin(h, again).refused).toBe(nil)
		end)

		it("every save that is ever written holds all of it or nothing", function()
			local h, p, birth, pets = start()
			-- Somebody who saves at the worst moment: in the middle of the step, when the weight changes.
			local seen = {}
			h.kernel.Bus:Subscribe("Pets.Changed", function(player)
				h.kernel.Data:Save(player, false)
				table.insert(seen, same(stored(h, player)))
			end)
			taps(h, p, begin(h, p))
			expect(seen).toEqual({ true })
			-- The server dies right after it: what lies in the store is the birth.
			local save = stored(h, p)
			expect(save.Pets.pets.staticat.rank).toBe(1)
			expect(save.Pets.pets.staticat.eaten).toBe(0)
			expect(save.Starbirth).toEqual({ births = 1, sky = { staticat = { stars = 1, slot = 1 } } })
			-- Away and back in the same second.
			local again = h:Rejoin(p, 0)
			expect(birth:Constellations(again)).toEqual({ staticat = { stars = 1, slot = 1 } })
			expect(pets:Kg(again, "staticat")).toBe(20)
			expect(begin(h, again)).toEqual({ refused = "too_light" })
			-- An old save without Star Birth, and a line that is gone from the content.
			h:Section(again, "Starbirth").sky.dragon = { stars = 2, slot = 2 }
			expect(birth:Constellations(again).dragon).toBe(nil)
			again = h:Rejoin(again, 60)
			expect(h:Section(again, "Starbirth").sky.dragon.stars).toBe(2)
			h:Leave(again)
			stored(h, again).Starbirth = nil
			again = h:Join(again.UserId)
			expect(h:Section(again, "Starbirth")).toEqual({ births = 0, sky = {} })
		end)

		it("a neighbour sees the show, and who comes later sees the constellation", function()
			local h, p = start()
			local neighbour = h:Join()
			local show = begin(h, p)
			expect(h:LastEvent(neighbour, "Starbirth.Begun").payload).toEqual(show)
			expect(show.plot).toBe(1)
			taps(h, p, show)
			local born = h:LastEvent(neighbour, "Starbirth.Born").payload
			expect({ born.user, born.line, born.stars }).toEqual({ p.UserId, "staticat", 1 })
			h:Advance(4)
			local late = h:Join()
			for _, viewer in { p, neighbour, late } do
				local plots = h:Client(viewer).global.Ranch.plots
				expect(plots.p1.constellations).toEqual({ staticat = { stars = 1, slot = 1 } })
				expect(plots.p1.pets.staticat.rank).toBe(1)
				expect(plots.p2.constellations).toBe(nil)
			end
			-- Nobody can start a birth on somebody else's ranch, and she takes her sky with her.
			expect(begin(h, neighbour)).toEqual({ refused = "unknown" })
			h:Leave(p)
			h:Advance(1)
			expect(h:Client(late).global.Ranch.plots.p1).toBe(nil)
		end)

		it("a second birth adds a star to the same constellation, another pet gets her own", function()
			local h, p, birth, pets = start()
			taps(h, p, begin(h, p))
			h:Advance(4)
			expect(h:Client(p).global.Ranch.plots.p1.constellations.staticat.stars).toBe(1)
			weight(h, p, "staticat", 1599 * TON)
			weight(h, p, "budling", 2000 * TON)
			expect(begin(h, p)).toEqual({ refused = "too_light" })
			weight(h, p, "staticat", 1600 * TON)
			h:Advance(1)
			taps(h, p, begin(h, p))
			expect(pets:Get(p, "staticat").rank).toBe(2)
			h:Advance(4)
			expect(h:Client(p).global.Ranch.plots.p1.constellations.staticat.stars).toBe(2)
			weight(h, p, "inklet", 2000 * TON)
			taps(h, p, begin(h, p, "budling"))
			expect(birth:Constellations(p)).toEqual({
				staticat = { stars = 2, slot = 1 },
				budling = { stars = 1, slot = 2 },
			})
			h:Advance(4)
			expect(h:Client(p).global.Ranch.plots.p1.constellations).toEqual(birth:Constellations(p))
			expect(birth:Births(p)).toBe(3)
			expect(same(h.kernel.Data:Get(p))).toBe(true)
		end)

		it("ten births in a row leave nothing behind but ten stars", function()
			local h, p, birth = start()
			local function size(value: any): number
				if type(value) ~= "table" then
					return 1
				end
				local n = 1
				for _, item in value do
					n += size(item)
				end
				return n
			end
			local first
			for round = 1, 10 do
				local floor = Laws.starReadyKg(round - 1)
				weight(h, p, "staticat", floor)
				weight(h, p, "budling", floor * 1.5)
				local show = begin(h, p)
				expect(show.refused).toBe(nil)
				taps(h, p, show)
				h:Advance(20)
				local now = {
					jobs = #h.kernel.Scheduler._jobs,
					session = size(h.kernel._players[p].session),
					global = size(h.kernel.State:GlobalRoot("Ranch"))
						+ size(h.kernel.State:GlobalRoot("Flight")),
					save = size(h:Section(p, "Starbirth")),
				}
				first = first or now
				expect(now).toEqual(first)
			end
			expect(birth:Constellations(p)).toEqual({ staticat = { stars = 10, slot = 1 } })
		end)

		it("the preview of the server is the one the button shows", function()
			local h, p, birth, pets = start()
			pets:AddStars(p, 1234, "test")
			local preview = birth:Preview(p, "staticat")
			expect(preview.ready).toBe(true)
			expect(preview.back.flights).toBe(nil) -- nobody has flown yet
			h:Section(p, "Flight").last = 200000
			local mine = h:Client(p).profile
			local Rules = t.Shared("Starbirth", "Rules")
			local team = {}
			for index, line in mine.Pets.team.jump do
				local pet = h:Section(p, "Pets").pets[line]
				team[index] = { line = line, kg = Laws.kg(pet.eaten, pet.rank), rank = pet.rank }
			end
			expect(Rules.preview(team, "staticat", { flight = 200000, jar = mine.Pets.jar, crew = 0 })).toEqual(
				birth:Preview(p, "staticat")
			)
			expect(birth:Preview(p, "cometkit")).toBe(nil)
		end)

		it("works without a ranch: only the plot is missing", function()
			local h = t.TestKernel.new({
				systems = { "pets", "worlds", "eggs", "flight", "seesaw", "starbirth" },
			})
			local p = h:Join()
			for _, line in { "staticat", "budling" } do
				h:System("Pets"):Welcome(p, line)
				weight(h, p, line, 100 * TON)
			end
			h:Section(p, "Seesaw").places = 2
			h:Call(p, "Pets.Team", { jump = { "staticat", "budling" }, fly = {} })
			local show = begin(h, p)
			expect(show.plot).toBe(nil)
			taps(h, p, show, { 0 })
			expect(h:System("Starbirth"):Births(p)).toBe(1)
		end)
	end)
end
