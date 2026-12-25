-- When one may lie down at the lantern, and how long it is until morning.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Night, Lands, Text = t.Shared("Work", "Night"), t.Content("Lands"), t.Shared("Work", "Text")

	describe("The night at the lantern", function()
		it("is from sunset to sunrise, and never by day", function()
			local list = {}
			for _, hour in { 0, 5.5, 5.7, 12, 19, 19.6, 23.9 } do
				table.insert(list, Night.on(hour))
			end
			expect(list).toEqual({ true, true, false, false, false, true, true })
		end)

		it("says the minutes the clock of the world still needs", function()
			local hour = Lands.DAY / 60 / 24 -- minutes
			expect(math.abs(Night.minutes(Night.TILL - 1) - hour) < 1e-6).toBe(true)
			expect(math.abs(Night.minutes(21.6) - 8 * hour) < 1e-6).toBe(true)
		end)

		it("on her first evening it walks with her own clock until that meets the world's", function()
			local hour = Lands.DAY / 60 / 24
			-- as Story counts: half as quick, until both are the same
			for _, case in { { 20, 12 }, { 20, 18 }, { 3, 2 }, { 22, 23 }, { 20, 19.9 } } do
				local own, world, minutes, met = case[1], case[2], 0, false
				while (Night.TILL - own) % 24 > 0.02 do
					minutes += 0.01
					met = met or (own - world) % 24 < 0.02
					own = (own + 0.01 / hour * (if met then 1 else Night.OWN)) % 24
					world = (world + 0.01 / hour) % 24
				end
				expect(math.abs(Night.minutes(case[1], case[2]) - minutes) < 0.1).toBe(true)
			end
		end)

		it("has its words in Spanish and Portuguese", function()
			for _, line in
				{
					"Sleep until morning.",
					"The night lasts %d more min. Get up any time.",
					"Slide a friend up. Your lamps make it bigger.",
					"No lamp is free. Slide a friend down to get one back.",
					"Get up",
					"Who works tonight?",
					"Good morning.",
				}
			do
				expect({ Text.es[line] ~= nil, Text.pt[line] ~= nil }).toEqual({ true, true })
			end
		end)
	end)
end
