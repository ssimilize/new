-- The first evening has a clock of its own: morning, golden, night, whatever hour the world has.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Story", "Rules")
	local Config = t.Shared("Story", "Config")

	describe("The hour of the first evening", function()
		it("begins in the morning, is golden when the gong sounds, and gets dark on the way home", function()
			expect(Rules.hour(0)).toBe(9)
			expect(Rules.hour(30)).toBe(18)
			for minute = 0, 36 do
				expect(Rules.hour(minute) >= 9 and Rules.hour(minute) < 19.3).toBe(true)
			end
			expect(Rules.hour(44) > 20.5).toBe(true)
		end)
		it("never jumps and never goes back", function()
			local last = Rules.hour(0)
			for second = 1, 180 * 60 do
				local hour = Rules.hour(second / 60)
				local on = (hour - last) % 24
				expect(on >= 0 and on < 0.02).toBe(true)
				last = hour
			end
		end)
		it("meets the clock of the world within an hour after the eye, whatever that says", function()
			local Lands = t.Content("Lands")
			for start = 0, 23 do
				local met = false
				for second = Rules.NIGHT * 60, (Rules.NIGHT + 50) * 60 do
					local world = (start + second / Lands.DAY * 24) % 24
					if math.abs((world - Rules.hour(second / 60) + 12) % 24 - 12) < 0.15 then
						met = true
						break
					end
				end
				expect(met).toBe(true)
			end
		end)
		it("has night when the eye may open at the usual pace", function()
			expect(Config.EYE.minutes <= 40).toBe(true)
			expect(Rules.hour(40) > 19.5).toBe(true)
		end)
	end)
end
