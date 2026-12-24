-- The pudding and his spoon, the ring of bears, the octopus: rules.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Glad = t.Shared("Jelly", "Glad")

	describe("Those who answer", function()
		it("only a house moves the spoon; it falls, lies, and stands up again", function()
			expect(Glad.leans(10, 0, 26)).toBe(true)
			expect(Glad.leans(10, 0, 8)).toBe(false)
			expect(Glad.leans(40, 0, 26)).toBe(false)
			expect(Glad.spoon(0)).toBe(0)
			expect(Glad.spoon(20) > 0.95).toBe(true)
			local all = Glad.FALL + Glad.LIES + Glad.RISE
			expect(Glad.spoon(all + 1) < 1e-6).toBe(true)
			expect(Glad.happy(1) or Glad.happy(all + 1)).toBe(false)
			expect(Glad.happy(20)).toBe(true)
			for s = 0, all, 0.05 do -- it does not jump
				expect(math.abs(Glad.spoon(s + 0.05) - Glad.spoon(s)) < 0.12).toBe(true)
			end
		end)

		it(
			"eight bears pass her on, whichever she begins with; a miss begins again and throws nobody away",
			function()
				local run, n = Glad.paws(), 5
				for _ = 1, 7 do
					local to = Glad.paw(run, n, true)
					expect(to).toBe(n % 8 + 1)
					n = to
				end
				expect(Glad.paw(run, n, true)).toBe(Glad.OVER)
				expect(Glad.paw(run, 2, true)).toBe(3)
				expect(Glad.paw(run, 3, false)).toBe(nil)
				expect(run.count).toBe(0)
			end
		)

		it("he juggles what he was given and drops the oldest first; one ball lands on every beat", function()
			expect(Glad.balls(3, 0)).toBe(3)
			expect(Glad.balls(3, Glad.KEEP + 1)).toBe(2)
			expect(Glad.balls(3, Glad.KEEP * 9)).toBe(0)
			for beat = 1, 12 do
				local low = 0
				for n = 1, 5 do
					local side, high = Glad.ball(n, 5, beat)
					expect(side >= -1 and side <= 1 and high >= 0 and high <= 1).toBe(true)
					low += if high < 1e-6 then 1 else 0
				end
				expect(low).toBe(1)
			end
			-- From hand to hand, without a jump.
			local last = Glad.ball(2, 5, 0)
			for beat = 0.02, 20, 0.02 do
				local side = Glad.ball(2, 5, beat)
				expect(math.abs(side - last) < 0.05).toBe(true)
				last = side
			end
		end)
	end)
end
