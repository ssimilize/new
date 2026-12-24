-- The first minute with hands that steer.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local world, FRAME = Film.world, Film.FRAME

	describe("the first minute", function()
		it("is steered from the third second on, and pulling back helps for a moment", function()
			local w = world()
			w.until_("ride", 5)
			w.push(1, 0)
			for _ = 1, 80 do
				w.c:Advance(FRAME, FRAME)
			end
			-- With idle hands she trots straight to the south, x stays zero.
			expect(math.abs(w.story:Reel().at.X) > 25).toBe(true)
			w.push(0, 0)
			w.until_("pull", 70)
			w.push(1, 0)
			local _, long = w.until_("sneeze", 14)
			expect(long.pull > 3.8).toBe(true) -- idle: less than 2.9 (film_idle)
			expect(long.pull < 5.4).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
