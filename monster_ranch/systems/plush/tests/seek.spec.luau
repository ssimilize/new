-- The rules of hide and seek, as numbers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Seek = t.Shared("Plush", "Config"), t.Shared("Plush", "Seek")
	local SEEK = Config.SEEK

	describe("Hide and seek", function()
		it("counts, seeks and comes back; the round of the week laughs first", function()
			local small, week = { kind = "small", began = 1000 }, { kind = "week", began = 1000 }
			expect((Seek.phase(small, 1001))).toBe("count")
			expect((Seek.phase(small, 1013))).toBe("seek")
			expect((Seek.phase(small, 1103))).toBe("over")
			expect((Seek.phase(small, 1200))).toBe("done")
			expect((Seek.phase(week, 1001))).toBe("laugh")
			expect((Seek.phase(week, 1070))).toBe("slope")
			expect((Seek.phase(week, 1250))).toBe("count")
		end)

		it("begins with the wonder of the land, not before, and is as long as that", function()
			local Wonders = t.Content("Wonders")
			local at = 1830000000
			Wonders.Force("plush", at)
			expect(Seek.weekly(at - 100)).toBe(nil) -- it is only told
			expect(Seek.weekly(at + 1)).toBe(at)
			local long = 0
			for _, seconds in SEEK.rounds.week do
				long += seconds
			end
			expect(Wonders.ById.plush.long).toBe(long)
			expect(Seek.weekly(at + long + 1)).toBe(nil)
			Wonders.Force("toon", at)
			expect(Seek.weekly(at + 1)).toBe(nil)
			Wonders.Force(nil)
		end)

		it("takes a body only for something as large as itself, and only beside it", function()
			local hides = { { x = 0, z = 0, wide = 10, tall = 9 } }
			expect(Seek.passes(0, 8, 0, hides) ~= nil).toBe(true)
			expect(Seek.passes(1, 11, 0, hides) ~= nil).toBe(true)
			expect(Seek.passes(1, 30, 0, hides)).toBe(nil)
			expect(Seek.passes(2, 0, 0, hides)).toBe(nil)
		end)

		it("lets nobody sit in one place for the whole round", function()
			local state, laughs, t = {}, {}, 0
			while t < SEEK.sits + SEEK.again + 1 do
				t += 0.1
				if Seek.sit(state, 0.1, 5, 5) == "giggle" then
					table.insert(laughs, math.floor(t))
				end
			end
			expect(#laughs).toBe(2)
			Seek.sit(state, 0.1, 5 + SEEK.away + 1, 5)
			expect(state.laughs).toBe(0)
		end)

		it("pays whoever was not found all of it, the others at least a third", function()
			local round = { kind = "small", began = 0 }
			expect(Seek.stars(round, 12, 12, false)).toBe(SEEK.stars.small)
			expect(Seek.stars(round, 0, 12, true)).toBe(SEEK.stars.small / 3)
			expect(Seek.stars(round, 9, 12, true) < SEEK.stars.small).toBe(true)
			expect(Seek.stars(round, 0, 0, false)).toBe(0)
			expect(Seek.stars(round, 11, 12, false)).toBe(SEEK.stars.small)
			-- Under the quilt all the time; and in for the last quarter.
			expect(Seek.stars(round, 0, 12, false)).toBe(0)
			expect(Seek.stars(round, 2, 12, false)).toBe(math.floor(SEEK.stars.small / 4))
		end)

		it("leaves time to run between two looks", function()
			local _, first = Seek.look(1)
			local n, later = Seek.look(SEEK.look + SEEK.moves + 0.1)
			expect(first).toBe("moves")
			expect(n).toBe(2)
			expect(later).toBe("lies")
			-- a kitten gets out of the light before it lies
			expect(SEEK.wide / SEEK.moves < 22).toBe(true)
		end)
	end)
end
