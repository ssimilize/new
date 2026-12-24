-- What a wave pays on one real day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Pay = t.Shared("Night", "Pay")

	describe("What a night pays", function()
		it("pays fifteen waves in full, fifteen by half, then nothing until tomorrow", function()
			local save, sum = { day = 0, waves = 0 }, 0
			for _ = 1, 40 do
				sum += Pay.wave(save, 100, true)
			end
			expect(sum).toBe(15 * 75 + 15 * 37)
			local full, half = Pay.left(save, 100)
			expect(full + half).toBe(0)
			expect(Pay.wave(save, 101, true)).toBe(75)
		end)
		it("pays nothing to whoever only watches, and that costs none of the waves", function()
			local save = { day = 0, waves = 0 }
			expect(Pay.wave(save, 7, false)).toBe(0)
			expect((Pay.left(save, 7))).toBe(15)
		end)
	end)
end
