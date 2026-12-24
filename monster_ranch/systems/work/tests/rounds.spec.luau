-- The hands of the three rounds: when it counts, that everybody can do it, and what a round is worth.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rounds = t.Shared("Work", "Rounds")
	local Tables = t.Shared("Work", "Tables")

	describe("Work, rounds", function()
		it(
			"a root counts from its squeak on, and none takes longer than a child holds a finger still",
			function()
				for seed = 1, 60 do
					for n = 1, Rounds.turns.garden do
						for size = 0, 3 do
							local ripe = Rounds.ripe(seed, n, size)
							expect(ripe > 0.6 and ripe < 2.6).toBe(true)
							expect(Rounds.pulled(ripe - 0.05, ripe)).toBe("early")
							expect(Rounds.pulled(ripe + 0.4, ripe)).toBe("good")
							expect(Rounds.pulled(ripe + 1, ripe)).toBe("late")
						end
					end
				end
			end
		)

		it("the sail is at the top for long enough to see it and touch", function()
			for size = 0, 3 do
				local window = 2 * Rounds.HALF * Rounds.SPIN * Rounds.tempo(size)
				expect(window > 0.65).toBe(true)
			end
			expect({ Rounds.top(0), Rounds.top(math.pi), Rounds.top(4 * math.pi - 0.3), Rounds.top(1.2) }).toEqual({
				true,
				false,
				true,
				false,
			})
		end)

		it("the dough is always within reach: one run from the other side is in time", function()
			for seed = 1, 60 do
				local last = 0
				for n = 1, 9 do
					local x, high, seconds = Rounds.dough(seed, n, 0)
					expect(math.abs(x) <= Rounds.WIDE).toBe(true)
					expect((math.abs(x - last) - Rounds.TRAY) / seconds < 11).toBe(true) -- studs a second
					expect(high > 6).toBe(true)
					last = x
				end
			end
		end)

		it(
			"finishes something small on the spot, takes an hour off something great, three at most",
			function()
				local row = { size = 1, work = 0.2 }
				expect(Tables.round(row)).toBe("done")
				expect({ row.done, row.work }).toEqual({ 1, 0 })
				expect(Tables.round(row)).toBe(false) -- it lies there already
				row = { size = 2, work = 0 }
				local count = 0
				while Tables.round(row) == "hour" do
					count += 1
				end
				expect(count).toBe(Rounds.HELPS)
				expect(row.done).toBeNil() -- the clock finishes it, so that it is put where it belongs
				expect(row.work <= 0.9999).toBe(true)
				Tables.wake({ places = { oven = row }, crate = {}, lamp = 0 }, "oven")
				row = { size = 3, work = 0.5, helps = 3, done = 3 }
				Tables.wake({ places = { oven = row }, crate = {}, lamp = 0 }, "oven")
				expect({ row.work, row.helps == nil, row.done == nil }).toEqual({ 0, true, true })
			end
		)
	end)
end
