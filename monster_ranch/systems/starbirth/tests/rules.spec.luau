-- Star Birth, the rules: when she is ready, who lifts her, the dip and the way back.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Starbirth", "Rules")
	local Config = t.Shared("Starbirth", "Config")
	local Laws = t.Content("Laws")
	local Rng = t.Package("Rng")

	local function pet(line: string, kg: number, rank: number?)
		return { line = line, kg = kg, rank = rank or 0 }
	end

	describe("Star Birth rules", function()
		it("ready at 100 t x 16^rank, when the others weigh as much as she does", function()
			for rank = 0, 9 do
				local kg = 100000 * 16 ^ rank
				local team = { pet("staticat", kg, rank), pet("budling", kg, 0) }
				local preview = Rules.preview(team, "staticat")
				expect(preview.ready).toBe(true)
				expect(preview.reason).toBe(nil)
				expect(preview.missing).toEqual({ her = 0, others = 0 })
				expect(preview.rank).toBe(rank + 1)
				expect(preview.times).toBe(4 ^ (rank + 1))
				expect(preview.nextKg).toBe(kg * 16)
			end
		end)

		it("says who is too light, and by how much", function()
			local preview = Rules.preview({ pet("staticat", 99000), pet("budling", 40000) }, "staticat")
			expect(preview.ready).toBe(false)
			expect(preview.reason).toBe("too_light")
			-- The others will have to lift her at a hundred tonnes, not as she is today.
			expect(preview.missing).toEqual({ her = 1000, others = 60000 })
			preview = Rules.preview({ pet("staticat", 150000), pet("budling", 149000) }, "staticat")
			expect(preview.reason).toBe("others_light")
			expect(preview.missing).toEqual({ her = 0, others = 1000 })
			-- Her rank counts, not her kilograms alone.
			preview = Rules.preview({ pet("staticat", 150000, 1), pet("budling", 2e6) }, "staticat")
			expect(preview.reason).toBe("too_light")
			expect(preview.missing.her).toBe(1450000)
		end)

		it("alone nobody lifts her, and who does not jump has nothing to show", function()
			local preview = Rules.preview({ pet("staticat", 5e5) }, "staticat")
			expect(preview.reason).toBe("others_light")
			expect(preview.missing.others).toBe(5e5)
			expect(Rules.preview({ pet("staticat", 5e5) }, "budling")).toBe(nil)
			expect(Rules.preview({}, "budling")).toBe(nil)
		end)

		it("a hair of rounding stops nobody", function()
			for rank = 0, 6 do
				local ready = Laws.starReadyKg(rank)
				local kg = Laws.kg(Laws.eatenFor(ready, rank), rank)
				local team = { pet("staticat", kg, rank) }
				for _, line in { "budling", "inklet", "cometkit" } do
					table.insert(team, pet(line, kg / 3))
				end
				expect(Rules.preview(team, "staticat").ready).toBe(true)
			end
		end)

		it("the others jump, the heaviest last; as heavy as each other: in the team's order", function()
			local team =
				{ pet("inklet", 900), pet("staticat", 1e5), pet("budling", 70), pet("cometkit", 900) }
			local lines = {}
			for index, row in Rules.jumpers(team, "staticat") do
				lines[index] = row.line
			end
			expect(lines).toEqual({ "budling", "inklet", "cometkit" })
			expect(team[1].line).toBe("inklet") -- the team itself is not touched
		end)

		it("never costs more than half the weight, whoever is ready", function()
			local rng = Rng.new(7)
			local ready = 0
			for _ = 1, 2000 do
				local team = {}
				for index, line in { "staticat", "budling", "inklet", "cometkit" } do
					local rank = rng:Int(0, 3)
					team[index] = pet(line, 100000 * 16 ^ rank * rng:Float(0.5, 20), rank)
				end
				local preview = Rules.preview(team, "staticat")
				expect(preview.before).toBeCloseTo(preview.others + preview.kg, 3)
				expect(preview.after).toBe(preview.others + 20)
				if preview.ready then
					ready += 1
					expect(preview.share > 0 and preview.share <= 0.5).toBe(true)
					expect(preview.metres.after >= preview.metres.before / 2).toBe(true)
				end
			end
			expect(ready > 100).toBe(true)
		end)

		it("the way back: a quarter of the stars, and half an hour at most at the first birth", function()
			local team = { pet("staticat", 100000), pet("budling", 120000) }
			local eaten = Laws.eatenFor(100000, 0)
			local back = Rules.preview(team, "staticat").back
			expect(back).toEqual({ stars = math.ceil(eaten / 4) }) -- without a flight nobody knows how long
			-- About 200 stars caught on the Moon, with a little shine.
			local moon = 750 * 200 * 1.5
			back = Rules.preview(team, "staticat", { flight = moon }).back
			expect(back.flights >= eaten / 4 / moon).toBe(true) -- the first flights are lower
			expect(back.flights <= eaten / 4 / moon * 1.6 + 1).toBe(true)
			expect(back.seconds).toBe(back.flights * Config.CYCLE)
			expect(back.seconds > 600 and back.seconds < 1800).toBe(true)
			-- The jar comes first, and can be all of it.
			expect(
				Rules.preview(team, "staticat", { flight = moon, jar = eaten / 8 }).back.flights
					< back.flights
			).toBe(true)
			expect(Rules.preview(team, "staticat", { flight = moon, jar = eaten }).back.flights).toBe(0)
			-- Somebody who only hopped a metre: a number, not a loop without an end.
			expect(Rules.preview(team, "staticat", { flight = 1 }).back.flights).toBe(Config.MOST_FLIGHTS)
		end)
	end)
end
