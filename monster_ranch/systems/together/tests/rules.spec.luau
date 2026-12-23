-- Together, the rules: the quarter hours, the course of a week, rings passed together, the way of a ghost.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Together", "Rules")
	local Config = t.Shared("Together", "Config")
	local Course = t.Shared("Flight", "Course")
	local FlightRules = t.Shared("Flight", "Rules")
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")
	local Rng = t.Package("Rng")

	describe("Together rules", function()
		it("the Great Launch goes at the quarter hours, and the pad opens twenty seconds before", function()
			local hour = 1790000000 // 3600 * 3600
			expect(Rules.great(hour)).toBe(hour + 900)
			expect(Rules.great(hour + 899.9)).toBe(hour + 900)
			expect(Rules.joining(hour + 879)).toBe(false)
			expect(Rules.joining(hour + 880)).toBe(true)
			expect(Rules.joining(hour + 899.9)).toBe(true)
			expect(Rules.joining(hour + 900)).toBe(false)
		end)

		it("a week begins on Saturday at 15:00 UTC", function()
			local saturday = 1798297200 -- 26 December 2026, 15:00 UTC
			expect(os.date("!%a %H:%M", saturday)).toBe("Sat 15:00")
			expect(Rules.week(saturday)).toBe(Rules.week(saturday - 1) + 1)
			expect(Rules.week(saturday + Config.WEEK - 1)).toBe(Rules.week(saturday))
			expect(Rules.weekEnds(Rules.week(saturday))).toBe(saturday + Config.WEEK)
		end)

		it(
			"two hundred weeks: the same for everybody, never above the fourth world, always two tricks",
			function()
				local seen = {}
				for week = 2900, 3099 do
					local course = Rules.course(week)
					expect(Rules.course(week)).toEqual(course)
					expect(Laws.place(course.base * Laws.ringPush(99, false)) <= 4).toBe(true)
					local a, b = Lines.ById[course.crew[1].line], Lines.ById[course.crew[2].line]
					expect(a.trick ~= b.trick).toBe(true)
					expect(a.trick ~= "updraft" and b.trick ~= "updraft").toBe(true)
					seen[course.seed] = true
				end
				local count = 0
				for _ in seen do
					count += 1
				end
				expect(count).toBe(200)
			end
		)

		it("every course can be flown: stars enough, some rings", function()
			for week = 2970, 2990 do
				local course = Rules.course(week)
				local crew = {}
				for index, row in course.crew do
					crew[index] =
						{ line = row.line, trick = Lines.ById[row.line].trick, strength = row.strength }
				end
				local plan = FlightRules.plan({
					id = 1,
					seed = course.seed,
					base = course.base,
					crew = crew,
					seconds = { climb = Config.WEEK_CLIMB },
				})
				local stars, rings = 0, 0
				for _, item in Course.climb(plan).items do
					stars += if item.kind == "star" then 1 else 0
					rings += if item.kind == "ring" then 1 else 0
				end
				expect(stars > 40).toBe(true)
				expect(rings >= 6).toBe(true)
			end
		end)

		it("medals at 60, 75 and 90 percent", function()
			local out = {}
			for index, share in { 0, 0.599, 0.6, 0.75, 0.899, 0.9, 1 } do
				out[index] = Rules.medal(share)
			end
			expect(out).toEqual({ 0, 0, 1, 2, 2, 3, 3 })
		end)

		it("a ring counts once when somebody was there within half a second", function()
			expect(Rules.together({ 300, 500, 900 }, { { 349 }, { 251, 551 } })).toBe(1)
			expect(Rules.together({ 300, 500 }, { { 350, 450 }, { 300, 500 } })).toBe(2)
			expect(Rules.together({ 300 }, {})).toBe(0)
		end)

		it("a way comes back out of its letters", function()
			local rng, places = Rng.new(5), {}
			for index = 1, 49 do
				places[index] = { x = rng:Float(-14, 14), y = rng:Float(-8, 8) }
			end
			local way = Rules.pack(places)
			expect(#way).toBe(Rules.WAY_LETTERS)
			expect(Rules.isWay(way)).toBe(true)
			for index, place in places do
				local x, y = Rules.at(way, (index - 1) * Config.WAY_STEP)
				expect(math.abs(x - place.x) <= 0.23 and math.abs(y - place.y) <= 0.13).toBe(true)
			end
			for _, seconds in { -3, 0, 7.77, 24, 900 } do
				local x, y = Rules.at(way, seconds)
				expect(math.abs(x) <= 14 and math.abs(y) <= 8).toBe(true)
			end
			expect({ Rules.at("", 3) }).toEqual({ 0, 0 })
			for _, bad in { "a", "a b ", string.rep("aa", 60), 5, "<<" } do
				expect(Rules.isWay(bad)).toBe(false)
			end
		end)
	end)
end
