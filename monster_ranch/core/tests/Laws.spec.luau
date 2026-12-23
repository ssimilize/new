-- The laws and tables of the game: the numbers the design promises, and that the tables fit each other.
return function(t)
	local Laws = t.Content("Laws")
	local Worlds, Lines, Tricks = t.Content("Worlds"), t.Content("Lines"), t.Content("Tricks")
	local Coats, SkyRules = t.Content("Coats"), t.Content("SkyRules")
	local describe, it, expect = t.describe, t.it, t.expect

	local function near(a: number, b: number, share: number): boolean
		return math.abs(a - b) <= math.abs(b) * share
	end

	describe("Laws: weight", function()
		it("weighs what the book says", function()
			expect(Laws.kg(0)).toBe(20)
			for _, row in { { 90, 39 }, { 480, 100 }, { 11700, 1000 }, { 254000, 10000 }, { 5.5e6, 100000 } } do
				expect(near(Laws.kg(row[1]), row[2], 0.02)).toBe(true)
			end
		end)

		it("makes a star count four times for each rank, and can be turned round", function()
			expect(near(Laws.kg(100, 2), Laws.kg(1600, 0), 1e-9)).toBe(true)
			expect(near(Laws.eatenFor(Laws.kg(777, 3), 3), 777, 1e-9)).toBe(true)
			expect(Laws.eatenFor(20)).toBe(0)
		end)

		it("changes form at 100 kg, 1 t and 10 t", function()
			expect({ Laws.form(20), Laws.form(99), Laws.form(100), Laws.form(1000), Laws.form(1e9) }).toEqual({
				1,
				1,
				2,
				3,
				4,
			})
		end)

		it("draws a newborn 2 studs high and a hundred tonnes 34", function()
			expect(Laws.bodyStuds(20)).toBe(2)
			expect(near(Laws.bodyStuds(100000), 34.2, 0.01)).toBe(true)
			expect(Laws.bodyStuds(1e8) < 65).toBe(true)
		end)
	end)

	describe("Laws: the jump", function()
		it("throws the first hop 48 metres and the crowded plank 720", function()
			expect(math.floor(Laws.ruler(Laws.kg(90), 0))).toBe(48)
			expect(Laws.ruler(720, 2)).toBe(720)
		end)

		it("grades a tap and averages the team", function()
			expect({ Laws.grade(0.05), Laws.grade(-0.12), Laws.grade(0.4) }).toEqual({ 1, 2, 3 })
			expect(near(Laws.beat({ 1, 1 }), 1.15, 1e-9)).toBe(true)
			expect(near(Laws.beat({ 1, 3 }), 1.075, 1e-9)).toBe(true)
			expect(Laws.beat({})).toBe(1)
		end)

		it("stops counting rings at 25 percent", function()
			expect(near(Laws.height(40, 0, 1, 10), 55, 1e-9)).toBe(true)
			expect(Laws.height(40, 0, 1, 25)).toBe(Laws.height(40, 0, 1, 99))
		end)
	end)

	describe("Laws: the sky", function()
		it("knows every floor, from both sides", function()
			for place = 1, 40 do
				local floor = Laws.floor(place)
				expect(Laws.place(floor)).toBe(place)
				expect(near(Laws.z(floor), place - 1, 1e-6) or place == 1).toBe(true)
				if place > 1 then
					expect(Laws.place(floor * 0.999)).toBe(place - 1)
				end
			end
		end)

		it("goes from metres to z and back", function()
			for _, metres in { 3, 48, 100, 250, 5000, 399999, 4e6, 7e9 } do
				expect(near(Laws.metres(Laws.z(metres)), metres, 1e-6)).toBe(true)
			end
		end)

		it("pays 1 to 1,788 a star, then 6.5 times as much a zone", function()
			expect(Laws.starValue(1)).toBe(1)
			expect(Laws.starValue(9)).toBe(1788)
			expect(Laws.starValue(11)).toBe(1788 * 6.5 * 6.5)
			expect({ Laws.zone(9), Laws.zone(10), Laws.art(9), Laws.art(10), Laws.art(19) }).toEqual({
				0,
				1,
				9,
				1,
				1,
			})
		end)

		it("stays finite at the end of the sky", function()
			expect(Laws.place(1e300)).toBe(Laws.LAST_PLACE)
			expect(Laws.floor(Laws.LAST_PLACE) < math.huge).toBe(true)
			expect(Laws.starValue(Laws.LAST_PLACE) < math.huge).toBe(true)
		end)
	end)

	describe("Laws: the climb", function()
		it("starts at the ground, ends at the top and never turns back", function()
			for _, top in { 0.4, 3.2, 8, 12.5 } do
				expect(Laws.climbAt(0, top)).toBe(0)
				expect(near(Laws.climbAt(1, top), top, 1e-9)).toBe(true)
				local last = -1
				for step = 0, 200 do
					local z = Laws.climbAt(step / 200, top)
					expect(z >= last).toBe(true)
					last = z
				end
			end
		end)

		it("passes everything below the top four worlds in two bars", function()
			local top = 12
			local u = Laws.WARP / Laws.climbSeconds(top)
			expect(near(Laws.climbAt(u, top), top - 4, 1e-6)).toBe(true)
		end)

		it("lasts whole bars and breaks every floor on a beat", function()
			for step = 0, 240 do
				local top = 0.05 + step * 0.05
				expect(Laws.climbSeconds(top) % Laws.BAR).toBe(0)
				expect(Laws.diveSeconds(top) % Laws.BAR).toBe(0)
				local last = if top > 8 then Laws.WARP else 0
				for _, floor in Laws.crossings(top) do
					expect(floor.t % Laws.BEAT).toBe(0)
					expect(floor.t > last).toBe(true)
					expect(near(Laws.climbAt(floor.t / Laws.climbSeconds(top), top), floor.place - 1, 1e-9)).toBe(
						true
					)
					last = floor.t
				end
			end
			expect(#Laws.crossings(0.9)).toBe(0)
			expect(#Laws.crossings(5.5)).toBe(5)
			expect(#Laws.crossings(9.5)).toBe(4)
		end)

		it("builds Toon Meadows 800 studs high and the rest 600", function()
			expect({ Laws.floorStuds(1), Laws.floorStuds(2), Laws.floorStuds(9), Laws.floorStuds(10) }).toEqual({
				0,
				800,
				5000,
				5600,
			})
		end)
	end)

	describe("Tables", function()
		it("have nine worlds in climbing order with all their colours", function()
			expect(#Worlds.List).toBe(9)
			for index, world in Worlds.List do
				expect(Worlds.ById[world.id]).toBe(world)
				if index > 1 then
					expect(world.floor > Worlds.List[index - 1].floor).toBe(true)
					expect(world.star > Worlds.List[index - 1].star).toBe(true)
				end
			end
		end)

		it("give each world one line of each rarity and four different tricks", function()
			expect(#Lines.List).toBe(36)
			local uses = {}
			for _, world in Worlds.List do
				local tricks, rarities = {}, {}
				for _, line in Lines.ByWorld[world.id] do
					expect(tricks[line.trick]).toBe(nil)
					tricks[line.trick] = true
					rarities[line.rarity] = true
					uses[line.trick] = (uses[line.trick] or 0) + 1
					expect(line.fall >= 0.5 and line.fall <= 0.9).toBe(true)
					expect(#line.names).toBe(3)
				end
				expect(rarities).toEqual({ true, true, true, true })
			end
			for _, trick in Tricks.List do
				expect(uses[trick.id]).toBe(3)
				expect(#trick.values).toBe(4)
			end
		end)

		it("have ten coats and eight rules, and a zone keeps its rule", function()
			expect(#Coats.List).toBe(10)
			expect(#SkyRules.List).toBe(8)
			expect(SkyRules.ofZone(0)).toBe(nil)
			expect((SkyRules.ofZone(1) :: any).id).toBe("night")
			expect((SkyRules.ofZone(9) :: any).id).toBe("night")
			expect((SkyRules.ofZone(8) :: any).id).toBe("tide")
		end)
	end)
end
