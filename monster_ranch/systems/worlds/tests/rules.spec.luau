-- Worlds, the rules: floors, pages, medals and what was missing to the next floor.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Worlds", "Rules")
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")

	describe("Worlds rules", function()
		it("every floor opens on it and above it, never a centimetre below", function()
			for place = 2, 14 do
				local floor = Laws.floor(place)
				expect(Rules.opened(place - 1, floor - floor * 1e-6)).toEqual({})
				expect(Rules.opened(place - 1, floor)).toEqual({ place })
				expect(Rules.opened(place, floor * 1.01)).toEqual({})
			end
			expect(Rules.opened(1, 3000)).toEqual({ 2, 3, 4, 5 })
			expect(Rules.opened(1, 0 / 0)).toEqual({})
			expect(Rules.opened(1, -5)).toEqual({})
		end)

		it("a page needs all four lines of its world, and zones have none", function()
			local here = {}
			local function has(line: string): boolean
				return here[line] == true
			end
			for index, row in Lines.ByWorld.jelly do
				expect(Rules.pageDone(2, has)).toBe(false)
				here[row.id] = true
				expect(Rules.pageDone(2, has)).toBe(index == 4)
			end
			expect(Rules.pageDone(1, has)).toBe(false)
			expect(Rules.pageDone(10, function()
				return true
			end)).toBe(false)
		end)

		it("medals at 50, 70 and 85 percent of at least 40 stars", function()
			expect(Rules.medal(19, 40)).toBe(0)
			expect(Rules.medal(20, 40)).toBe(1)
			expect(Rules.medal(28, 40)).toBe(2)
			expect(Rules.medal(34, 40)).toBe(3)
			expect(Rules.medal(39, 39)).toBe(0)
			expect(Rules.medal(0, 0)).toBe(0)
		end)

		it("names the cheapest thing that would have crossed the next floor", function()
			-- 92 m with 5 of 20 rings, 8.7 percent short: each ring pushes the base by one percent, so ten more.
			local near = Rules.missing({ metres = 92, rings = 5, ringsOf = 20, beat = 1, kg = 70 })
			expect(near.place).toBe(2)
			expect(near.metres).toBeCloseTo(8, 9)
			expect(near.by).toBe("rings")
			local base = 92 / Laws.ringPush(5)
			expect(base * Laws.ringPush(5 + near.count) >= 100).toBe(true)
			expect(base * Laws.ringPush(5 + near.count - 1) < 100).toBe(true)

			local rhythm = Rules.missing({ metres = 92, rings = 20, ringsOf = 21, beat = 1.02, kg = 70 })
			expect(rhythm.by).toBe("beat")
			expect(92 / 1.02 * (1 + rhythm.count / 100) >= 100).toBe(true)
			expect(rhythm.count <= 15).toBe(true)

			local heavy = Rules.missing({ metres = 200, rings = 18, ringsOf = 20, beat = 1.1, kg = 160 })
			expect(heavy.place).toBe(3)
			expect(heavy.by).toBe("weight")
			expect(heavy.count).toBe(math.ceil(160 * (330 / 200 - 1)))
		end)
	end)
end
