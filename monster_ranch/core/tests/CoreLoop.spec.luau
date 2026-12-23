-- The whole core loop on the real servers: somebody plays ten minutes, with a break in the middle.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Player = require("./Player")(t)

	local function balance(run)
		local jar = run.h:System("Pets"):Stars(run.player)
		return run.stars.earned - run.stars.eaten - run.stars.spent - jar
	end

	describe("Ten minutes of the core loop", function()
		it("pays every flight, loses no star, and warns about nothing", function()
			local run = Player.play({ minutes = 10, thumb = "USUAL", seed = 1, rejoin = 4, away = 3600 })
			expect(run.breaks).toBe(2)
			expect(#run.rows >= 12).toBe(true)
			for _, row in run.rows do
				expect(row.stars > 0).toBe(true)
				expect(row.line ~= nil).toBe(true)
			end
			expect(balance(run)).toBe(0)
			expect(t.warnings).toEqual({})
		end)

		it("brings the beats of the first minutes to everybody who plays", function()
			for _, thumb in { "NEW", "GOOD" } do
				local run = Player.play({ minutes = 10, thumb = thumb, seed = 5 })
				for _, beat in { "kitten", "seat1", "open2", "place2" } do
					expect(run.beats[beat] ~= nil).toBe(true)
				end
			end
		end)

		it("never leaves somebody without a thumb stuck", function()
			local run = Player.play({ minutes = 10, thumb = "NONE", seed = 3 })
			expect(#run.rows >= 10).toBe(true)
			expect(#run.h:System("Pets"):Lines(run.player) >= 2).toBe(true)
			expect(run.rows[#run.rows].metres > run.rows[2].metres).toBe(true)
			expect(balance(run)).toBe(0)
		end)
	end)

	describe("Two hours of the core loop", function()
		it("still balances, and the numbers stay whole", function()
			local run = Player.play({ minutes = 120, thumb = "GOOD", seed = 2, rejoin = 25, away = 7200 })
			expect(balance(run)).toBe(0)
			local jar = run.h:System("Pets"):Stars(run.player)
			expect(jar).toBe(math.floor(jar))
			expect(t.warnings).toEqual({})
		end)
	end)
end
