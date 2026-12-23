-- Opening: the hand-made climb. It cannot fail, it asks for no more than a thumb can do, and it counts honestly.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Climb = t.Shared("Opening", "Climb")
	local Config = t.Shared("Opening", "Config")
	local Rules = t.Shared("Flight", "Rules")
	local Laws = t.Content("Laws")
	local Pilot = require("../../flight/tests/Pilot")(t)

	local function plan(seed: number?)
		return Rules.plan({
			id = 1,
			seed = seed or 1,
			by = "opening",
			base = Config.BASE,
			opens = false,
			script = "opening",
			seconds = Config.SECONDS,
		})
	end
	local function one(): number
		return 1
	end

	describe("Opening climb", function()
		it("goes through all nine worlds, every floor on a beat", function()
			local now = plan()
			expect(now.top).toBe(8)
			local floors = Laws.crossings(now.top, now.climb)
			expect(#floors).toBe(7)
			local gates = {}
			for _, item in Climb(now).items do
				if item.gate then
					table.insert(gates, item.gate)
					expect(item.x).toBe(0)
				end
			end
			expect(gates).toEqual({ 2, 3, 4, 5, 6, 7, 8 })
			expect(Laws.place(Rules.metres(now, 5))).toBe(9)
		end)

		it("is in order, on the line, inside the window, with nothing in the way", function()
			local course = Climb(plan())
			local last = 0
			for index, item in course.items do
				expect(item.t >= last).toBe(true)
				expect(item.kind ~= "hazard").toBe(true)
				expect(math.abs(item.x) <= 12 and math.abs(item.y) <= 7).toBe(true)
				expect(item.t >= 1 and item.t < course.seconds).toBe(true)
				last = item.t
				if index > 1 then
					local before = course.items[index - 1]
					local studs = math.sqrt((item.x - before.x) ^ 2 + (item.y - before.y) ^ 2)
					-- A third of what a body can do: nobody has to hurry.
					expect(studs <= 5.1 + 20 * (item.t - before.t)).toBe(true)
				end
			end
			expect(#course.line).toBe(course.seconds * 8)
		end)

		it("a body nobody steers gets its Fever, and most of the rings", function()
			local now = plan()
			local flight = Pilot.fly(now, Climb(now), { thumb = Pilot.NONE, worth = one })
			expect(flight.judge.tally.fevers >= 1).toBe(true)
			expect(flight.judge.tally.rings >= 12).toBe(true)
			expect(flight.judge.tally.hits).toBe(0)
			expect(flight.judge.tally.caught / flight.judge.tally.of > 0.45).toBe(true)
		end)

		it(
			"a thumb is worth something: new players catch more than nobody, good ones see the sum they are paid",
			function()
				local now = plan()
				local none = Pilot.fly(now, Climb(now), { thumb = Pilot.NONE, worth = one }).judge.tally
				local new = Pilot.fly(now, Climb(now), { thumb = Pilot.NEW, worth = one }).judge.tally
				local best = Pilot.fly(now, Climb(now), { thumb = Pilot.BEST, worth = one }).judge.tally
				expect(new.caught > none.caught).toBe(true)
				expect(best.fevers).toBe(2)
				expect(math.abs(best.plain - Config.PAY) <= 6).toBe(true)
			end
		)
	end)
end
