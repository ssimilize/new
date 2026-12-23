-- Worlds, the server: what a height opens for good, pages, medals. Runs with the real Pets.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")

	local function start()
		local h = t.TestKernel.new({ systems = { "pets", "worlds" } })
		local p = h:Join()
		local heard = {}
		for _, topic in { "Opened", "Record", "PageDone", "Medal" } do
			h.kernel.Bus:Subscribe("Worlds." .. topic, function(_, detail)
				table.insert(heard, { topic, detail.place or detail.rule or detail.metres })
			end)
		end
		return h, p, h:System("Worlds"), heard
	end

	local function land(h: any, p: any, rules: any)
		h.kernel.Bus:Publish("Flight.Landed", p, { rules = rules })
	end

	describe("Worlds server", function()
		it("everybody sees how high the others were, as long as they are here", function()
			local h, p, worlds = start()
			local other = h:Join()
			local mine, theirs = "u" .. p.UserId, "u" .. other.UserId
			worlds:Reach(p, 340)
			h:Advance(1)
			expect(h:Client(other).global.Worlds.best).toEqual({ [mine] = 340, [theirs] = 0 })
			worlds:Reach(p, 120) -- lower: the mark stays
			h:Advance(1)
			expect(h:Client(other).global.Worlds.best[mine]).toBe(340)
			h:Leave(p)
			h:Advance(1)
			expect(h:Client(other).global.Worlds.best).toEqual({ [theirs] = 0 })
			h:Join(p.UserId, p.Name) -- back again, with the old record
			h:Advance(1)
			expect(h:Client(other).global.Worlds.best[mine]).toBe(340)
		end)

		it("a height opens every place below it, once in a life, and says the record first", function()
			local h, p, worlds, heard = start()
			expect(worlds:Highest(p)).toBe(1)
			expect(worlds:Best(p)).toBe(0)
			expect(worlds:Reach(p, 99.99)).toEqual({ opened = {}, record = true, before = 0 })
			table.clear(heard)
			expect(worlds:Reach(p, 1200)).toEqual({ opened = { 2, 3, 4 }, record = true, before = 99.99 })
			expect(heard).toEqual({ { "Record", 1200 }, { "Opened", 2 }, { "Opened", 3 }, { "Opened", 4 } })
			table.clear(heard)
			expect(worlds:Reach(p, 700)).toEqual({ opened = {}, record = false, before = 1200 })
			expect(#heard).toBe(0)
			local today = { day = h.kernel.Clock.Now() // 86400, metres = 1200 }
			expect(h:Client(p).profile.Worlds).toEqual({
				open = 4,
				best = 1200,
				pages = {},
				medals = {},
				today = today,
			})
			local again = h:Rejoin(p, 3600)
			expect(worlds:Highest(again)).toBe(4)
			expect(worlds:Reach(again, 1200).opened).toEqual({})
		end)

		it("remembers the highest flight of the day beside the record", function()
			local h, p, worlds = start()
			local function today()
				return h:Section(p, "Worlds").today.metres
			end
			worlds:Reach(p, 900)
			worlds:Reach(p, 300)
			expect(today()).toBe(900)
			h:Advance(86400)
			worlds:Reach(p, 200)
			expect({ today(), worlds:Best(p) }).toEqual({ 200, 900 })
			worlds:Reach(p, 260)
			expect(today()).toBe(260)
		end)

		it("a tuned floor never closes a world again", function()
			local h, p, worlds = start()
			h:Section(p, "Worlds").open = 6
			h:Section(p, "Worlds").best = 50
			expect(worlds:Reach(p, 120)).toEqual({ opened = {}, record = true, before = 50 })
			expect(worlds:Highest(p)).toBe(6)
		end)

		it("strange heights leave the save whole", function()
			local h, p, worlds = start()
			for _, metres in { 0 / 0, -40, 0 } do
				worlds:Reach(p, metres)
			end
			expect(h:Section(p, "Worlds")).toEqual({ open = 1, best = 0, pages = {}, medals = {} })
			worlds:Reach(p, math.huge)
			expect(worlds:Highest(p)).toBe(Laws.LAST_PLACE)
			expect(worlds:Best(p) < math.huge).toBe(true)
		end)

		it(
			"the fourth line of a world finishes its page once, twins do not, and its stars pay 1.1",
			function()
				local h, p, worlds, heard = start()
				local pets = h:System("Pets")
				local rows = Lines.ByWorld.clay
				for index = 1, 3 do
					pets:Welcome(p, rows[index].id)
					pets:Welcome(p, rows[index].id)
				end
				expect(#heard).toBe(0)
				expect(worlds:StarValue(p, 3)).toBe(4)
				pets:Welcome(p, rows[4].id)
				pets:Welcome(p, rows[4].id)
				expect(heard).toEqual({ { "PageDone", 3 } })
				expect(h:LastEvent(p, "Worlds.PageDone").payload).toEqual({ place = 3 })
				expect(worlds:HasPage(p, 3)).toBe(true)
				expect(worlds:Pages(p)).toEqual({ 3 })
				expect(worlds:StarValue(p, 3)).toBeCloseTo(4.4, 9)
				expect(worlds:StarValue(p, 4)).toBe(8)
				expect(worlds:StarValue(p, 11)).toBe(Laws.starValue(11))
				expect(h:Client(p).profile.Worlds.pages).toEqual({ 3 })
			end
		)

		it("a page whose moment was missed is there after a rejoin, without a fanfare", function()
			local h, p, worlds, heard = start()
			local pets = h:System("Pets")
			for _, row in Lines.ByWorld.toon do
				pets:Welcome(p, row.id)
			end
			h:Section(p, "Worlds").pages = {}
			table.clear(heard)
			local again = h:Rejoin(p, 60)
			expect(worlds:Pages(again)).toEqual({ 1 })
			expect(#heard).toBe(0)
		end)

		it("medals only rise, two rules on one flight give two, short visits none", function()
			local h, p, _, heard = start()
			land(h, p, { night = { caught = 30, of = 50 }, mirror = { caught = 39, of = 39 } })
			expect(h:Section(p, "Worlds").medals).toEqual({ night = 1 })
			land(h, p, { night = { caught = 45, of = 50 }, mirror = { caught = 40, of = 50 } })
			expect(h:Section(p, "Worlds").medals).toEqual({ night = 3, mirror = 2 })
			table.clear(heard)
			land(h, p, { night = { caught = 30, of = 50 }, nonsense = { caught = 50, of = 50 } })
			expect(h:Section(p, "Worlds").medals).toEqual({ night = 3, mirror = 2 })
			expect(#heard).toBe(0)
			expect(h:LastEvent(p, "Worlds.Medal").payload.medal >= 2).toBe(true)
		end)

		it("knows the sky rule of every place", function()
			local _, _, worlds = start()
			expect(worlds:Rule(1)).toBe(nil)
			expect(worlds:Rule(9)).toBe(nil)
			expect(worlds:Rule(10)).toBe("night")
			expect(worlds:Rule(14)).toBe("endless")
			expect(worlds:Rule(18)).toBe("night")
		end)
	end)
end
