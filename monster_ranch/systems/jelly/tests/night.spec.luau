-- The lamps of the lagoon: who rises when, and that each is back in the morning.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Night = t.Shared("Jelly", "Night")
	local V = t.Roblox.Vector3.new

	describe("The night of the lagoon", function()
		it("lets them rise one after the other, up first and then over to her", function()
			expect(Night.share(1, 0.4) > Night.share(9, 0.4)).toBe(true)
			expect(Night.share(9, 0)).toBe(0)
			expect(Night.share(9, 1)).toBe(1)
			local home = V(-190, 0, 142)
			local asleep = Night.lamp(3, 9, 1000, 0, home)
			expect((asleep - home).Magnitude < 1e-6).toBe(true)
			local half = Night.lamp(3, 9, 1000, 0.36, home)
			expect(half.Y > 3 and math.abs(half.X - home.X) < 1).toBe(true)
		end)

		it(
			"keeps them between 12 and 60 studs, over the water round her, never on top of each other",
			function()
				for time = 0, 900, 37 do
					local all = {}
					for n = 1, 9 do
						local at = Night.lamp(n, 9, time, 1, V(-190, 0, 100))
						local far = math.sqrt(at.X ^ 2 + at.Z ^ 2)
						expect(at.Y >= 12 and at.Y <= 60.5).toBe(true)
						expect(far > 130 and far < 190).toBe(true)
						for _, other in all do
							expect((other - at).Magnitude > 30).toBe(true)
						end
						table.insert(all, at)
					end
				end
			end
		)

		it(
			"a high lamp lights more water, but weaker; a kitten of light swings most when it is woken",
			function()
				local low, bright = Night.pool(13)
				local wide, faint = Night.pool(60)
				expect(wide > low and faint < bright).toBe(true)
				local _, asleep = Night.kitten(1, 5, nil)
				local _, awake = Night.kitten(1, 5, 1)
				expect(awake > asleep).toBe(true)
			end
		)
	end)
end
