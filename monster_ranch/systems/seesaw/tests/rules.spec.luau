-- Seesaw, the rules: the time table of a launch, the taps, prices and the ruler's advice.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Seesaw", "Rules")
	local FlightRules = t.Shared("Flight", "Rules")
	local Lines = t.Content("Lines")
	local Laws = t.Content("Laws")
	local Rng = t.Package("Rng")

	local function pet(line: string, kg: number, rank: number?)
		return { line = line, eaten = Laws.eatenFor(kg, rank), rank = rank or 0 }
	end

	describe("Seesaw rules", function()
		it("the time table: one kitten and six jumpers", function()
			local one = Rules.timetable({ 0.55 })
			expect(one.leaps).toEqual({ 2 })
			expect(one.last).toBeCloseTo(2.55, 9)
			local six = Rules.timetable({ 0.7, 0.7, 0.7, 0.7, 0.7, 0.7 })
			expect(#six.landings).toBe(6)
			expect(six.last).toBeCloseTo(5.45, 9)
			expect(six.leaps[2]).toBeCloseTo(six.landings[1] - 0.15, 9)
		end)

		it("landings are never closer than 0.38 s, in any order of any six lines", function()
			local rng = Rng.new(5)
			for _ = 1, 500 do
				local falls = {}
				for index = 1, 6 do
					falls[index] = rng:Pick(Lines.List).fall
				end
				local plan = Rules.timetable(falls)
				for index = 2, 6 do
					expect(plan.landings[index] - plan.landings[index - 1] >= 0.38).toBe(true)
				end
				expect(plan.last < 7).toBe(true)
			end
		end)

		it("a tap belongs to the nearest landing without one", function()
			local landings = { 2.5, 3.0, 3.6 }
			expect(Rules.match(2.44, landings, {})).toBe(1)
			expect(Rules.match(2.76, landings, {})).toBe(2)
			expect(Rules.match(2.76, landings, { [2] = 1 })).toBe(nil)
			expect(Rules.match(2.74, landings, { [2] = 1 })).toBe(1)
			expect(Rules.match(2.0, landings, {})).toBe(nil)
			expect(Rules.match(3.9, landings, {})).toBe(nil)
		end)

		it("grades: on the edge, beside it, too few and too many taps", function()
			expect(Rules.judge({ 70, -70, 0 }, 3)).toEqual({ grades = { 1, 1, 1 }, beat = 1.15, full = true })
			expect(Rules.judge({ 71, 150, 151 }, 3).grades).toEqual({ 2, 2, 3 })
			expect(Rules.judge({ 71, 150, 151 }, 3).full).toBe(false)
			expect(Rules.judge({ 0 }, 2).grades).toEqual({ 1, 3 })
			expect(Rules.judge({ 0, 0, 0, 0 }, 1)).toEqual({ grades = { 1 }, beat = 1.15, full = true })
			expect(Rules.judge({}, 0).full).toBe(false)
			expect(Rules.judge({ 999 }, 1).beat).toBe(1)
		end)

		it("the base is the one flights are planned with", function()
			for _, kg in { 20, 39.4712, 812.33333, 1.23456789e9 } do
				local base = Rules.base(Laws.ruler(kg, 2), 1.0766666)
				expect(base).toBe(FlightRules.round(Laws.ruler(kg, 2) * 1.0766666))
				expect(FlightRules.plan({ id = 1, seed = 1, base = base }).base).toBe(base)
			end
		end)

		it("prices climb, and nothing is sold beyond the last", function()
			for _, row in { { "place", 6 }, { "seat", 3 } } do
				for n = 2, row[2] do
					local now, before = Rules.price(row[1], n), Rules.price(row[1], n - 1)
					expect(now.stars > before.stars and now.place > before.place).toBe(true)
				end
				expect(Rules.price(row[1], row[2] + 1)).toBe(nil)
			end
		end)

		it("the ruler names the next world and the shortest ways to it", function()
			-- 39 kg are 48 m: far from 100, one meal does it; nobody else lives here.
			local goal = Rules.goal({
				open = 1,
				places = 1,
				jump = { pet("staticat", 39) },
				home = {},
				crew = 0,
				jar = 0,
			})
			expect(goal.place).toBe(2)
			expect(goal.metres).toBe(100)
			expect(#goal.ways).toBe(1)
			expect(goal.ways[1].kind).toBe("feed")
			-- That meal and a clean flight reach it.
			local fed = Laws.kg(Laws.eatenFor(39) + goal.ways[1].stars)
			expect(Laws.height(fed, 0, 1, 10) >= 100 - 1e-6).toBe(true)
			-- Just below the floor: ten rings are enough.
			goal = Rules.goal({
				open = 1,
				places = 1,
				jump = { pet("staticat", 73) },
				home = {},
				crew = 0,
				jar = 0,
			})
			expect(goal.ways[1]).toEqual({ kind = "fly", rings = 10 })
			-- Above it (the best flight broke off): nothing but flying.
			goal = Rules.goal({
				open = 1,
				places = 1,
				jump = { pet("staticat", 90) },
				home = {},
				crew = 0,
				jar = 0,
			})
			expect(goal.ways[1]).toEqual({ kind = "fly", rings = 0 })
		end)

		it("a second jumper, a free place, or the crew at home", function()
			local ranch = {
				open = 2,
				places = 1,
				jump = { pet("staticat", 150) },
				home = { pet("budling", 60), pet("bubblin", 90) },
				crew = 0,
				jar = 0,
			}
			local goal = Rules.goal(ranch)
			expect(#goal.ways).toBe(2)
			expect(goal.ways[1]).toEqual({ kind = "place", n = 2, stars = 300 })
			expect(goal.ways[2].kind).toBe("feed")
			ranch.places = 2
			expect(Rules.goal(ranch).ways[1]).toEqual({ kind = "join", line = "bubblin" })
			ranch.home, ranch.jump, ranch.crew = {}, { pet("staticat", 300) }, 3
			expect(Rules.goal(ranch).ways[1]).toEqual({ kind = "alone" })
		end)

		it("in the Deep Sky as well, and never more than two", function()
			local jump = {}
			for index = 1, 6 do
				jump[index] = pet(Lines.List[index].id, 4e6 * index, 1)
			end
			local goal = Rules.goal({
				open = 14,
				places = 6,
				jump = jump,
				home = { pet("mossbun", 900) },
				crew = 3,
				jar = 0,
			})
			expect(goal.place).toBe(15)
			expect(goal.metres).toBe(Laws.floor(15))
			expect(#goal.ways >= 1 and #goal.ways <= 2).toBe(true)
			for _, way in goal.ways do
				expect(way.stars == nil or way.stars > 0).toBe(true)
			end
		end)
	end)
end
