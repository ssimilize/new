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

		it(
			"lets three lights in her breathe with her song, and one shines more when a lamp stands beside it",
			function()
				local V = t.Roblox.Vector3.new
				for n, one in Night.HEARTS do
					expect(Night.heart(n, 0, 1, {})).toBe(0) -- by day none
					local still, beats = Night.heart(n, 1, 0, {}), Night.heart(n, 1, 1, {})
					expect(still > 0.25 and beats > still + 0.2).toBe(true)
					local lit = Night.heart(n, 1, 1, { V(one.x * 1.9, 20, one.z) })
					expect(lit >= beats and lit <= 1).toBe(true)
					if one.x ~= 0 then
						expect(lit > beats + 0.15).toBe(true)
						expect(Night.heart(n, 1, 1, { V(-one.x * 1.9, 20, one.z) })).toBe(beats) -- not from the other side
					end
				end
			end
		)

		it("finds all eight small jellyfish where the land has put them to sleep", function()
			local Place, bed, count = t.Shared("Jelly", "Place"), Night.SHALLOWS, 0
			for _, row in t.Shared("Land", "Things").of("jelly") do
				local x, z = row.x - Place.X, row.z - Place.Z
				if row.recipe == "jelly/medusa" and (x - bed.x) ^ 2 + (z - bed.z) ^ 2 < bed.r * bed.r then
					count += 1
				end
			end
			expect(count).toBe(8)
		end)
	end)
end
