-- Rides, the rules: who carries, who runs, and that every race is five kind stories.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config, Spots =
		t.Shared("Rides", "Rules"), t.Shared("Rides", "Config"), t.Shared("Rides", "Spots")
	local Sky, Ranch = t.Content("Sky"), t.Content("Ranch")
	local Vector3 = t.Roblox.Vector3

	describe("Rides, the rules", function()
		it("lets one tonne carry somebody, and walks faster the bigger she is", function()
			expect(Rules.can(999)).toBe(false)
			expect(Rules.can(1000)).toBe(true)
			expect(Rules.speed(7.4) < Rules.speed(16) and Rules.speed(16) < Rules.speed(34)).toBe(true)
			expect(Rules.speed(60)).toBe(32)
		end)

		it("lets the five lightest run, and needs two", function()
			local pets = {}
			for index = 1, 7 do
				pets[index] = { line = "l" .. index, kg = 800 - index * 100 }
			end
			pets[8] = { line = "giant", kg = 5000 }
			local list = Rules.runners(pets) :: any
			expect(#list).toBe(5)
			expect(list[1].line).toBe("l7")
			expect(Rules.runners({ pets[1], pets[8] })).toBe(nil)
		end)

		it("brings everybody home, on a smooth way, with a prize for each", function()
			for seed = 1, 60 do
				local count = 2 + seed % 4
				local lanes = Rules.race(seed, count)
				local cheers = {}
				for index, lane in lanes do
					cheers[index] = (seed * index) % 9
					local last = 0
					for step = 0, Config.LONGEST * 20 do
						local share = Rules.at(lane, step / 20, cheers[index])
						expect(share >= 0 and share <= 1 and math.abs(share - last) < 0.02).toBe(true)
						last = share
					end
					expect(last).toBe(1)
					-- The time it says is the time it takes.
					local home = Rules.time(lane, cheers[index])
					expect(Rules.at(lane, home - 0.05, cheers[index]) < 1).toBe(true)
					expect(Rules.at(lane, home + 0.001, cheers[index])).toBe(1)
				end
				local prizes = Rules.prizes(lanes, cheers)
				local firsts = 0
				for index = 1, count do
					expect(Config.PRIZES[prizes[index]] ~= nil).toBe(true)
					firsts += if prizes[index] == "first" then 1 else 0
				end
				expect(firsts).toBe(1)
			end
		end)

		it("runs faster the more she is cheered, but always runs", function()
			local lane = Rules.race(7, 3)[2]
			expect(Rules.time(lane, 4) < Rules.time(lane, 0)).toBe(true)
			expect(Rules.time(lane, 500) > Config.RUN * 0.8).toBe(true)
			-- The same race on every phone.
			expect(Rules.race(7, 3)[2].pace).toBe(lane.pace)
		end)

		it("walks around what stands there, on every ranch", function()
			for slot = 1, Sky.PLOTS do
				local plot = Sky.plot(slot)
				expect(Spots.slot(plot.Position)).toBe(slot)
				local hill = plot * Ranch.HILL
				local out = Spots.free(hill, Config.REACH)
				expect((out - hill).Magnitude > 13.9).toBe(true)
				local line = plot * Spots.LINE
				expect((Spots.free(line, Config.REACH) - line).Magnitude < 0.01).toBe(true)
			end
			expect(Spots.free(Vector3.new(0, 0, 3), Config.REACH).Magnitude > 65).toBe(true)
			expect(Spots.free(Vector3.new(9000, 0, 0), Config.REACH).Magnitude < 421).toBe(true)
		end)
	end)
end
