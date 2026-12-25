-- The stars of what a whole server does together (D165).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Pay, Config = t.Shared("Hills", "Pay"), t.Shared("Hills", "Config")

	describe("What it is worth", function()
		it("is a lot the first time on a real day and a little after it, each kind for itself", function()
			local days = {}
			local function take(kind, day)
				return (Pay.take(kind, days, day))
			end
			expect(take("gong", 9)).toBe(500)
			expect(take("gong", 9)).toBe(150)
			expect(take("wonder", 9)).toBe(500)
			expect(take("wonder", 9)).toBe(150)
			for _, row in Config.Rows do
				expect(take(row.key, 9)).toBe(600)
				expect(take(row.key, 9)).toBe(150)
			end
			expect(Pay.stars("gong", days, 10)).toBe(500)
			expect(days.gong).toBe(9)
			expect(take("gong", 10)).toBe(500)
		end)

		it("keeps the latest day: a clock that jumps back makes no second first one", function()
			local days = {}
			expect({ Pay.take("gong", days, 8) }).toEqual({ Pay.FIRST.gong, true })
			expect({ Pay.take("gong", days, 7) }).toEqual({ Pay.MORE, false })
			expect(days.gong).toBe(8)
			expect({ Pay.take("gong", days, 9) }).toEqual({ Pay.FIRST.gong, true })
		end)
	end)
end
