return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Air, Lands = t.Shared("Land", "Air"), t.Content("Lands")

	describe("Air", function()
		it(
			"gives every land the same weather for the same minute, and a clear sky more often than anything else",
			function()
				for _, land in Lands.List do
					local clear, kinds = 0, {}
					for spell = 0, 599 do
						local now = spell * Lands.DAY / 6 + 100
						local coat = Air.weather(land.id, now)
						expect(Air.weather(land.id, now + 30)).toBe(coat)
						clear += if coat == "clear" then 1 else 0
						kinds[coat] = true
					end
					expect(clear > 270 and clear < 480).toBe(true)
					local many = 0
					for _ in kinds do
						many += 1
					end
					expect(many >= 4).toBe(true)
				end
			end
		)

		it("keeps what belongs to the evening in the evening", function()
			for day = 0, 199 do
				for hour = 0, 23 do
					if Air.weather("toon", (day * 24 + hour) * Lands.DAY / 24 + 1) == "golden" then
						expect(hour >= 17 and hour < 21).toBe(true)
					end
				end
			end
		end)

		it(
			"shows the sky's own weather only at an hour it belongs to: her first evening has a clock of its own",
			function()
				expect(Air.fits("toon", "golden", 10)).toBe(false)
				expect(Air.fits("toon", "golden", 18)).toBe(true)
				expect(Air.fits("plush", "aurora", 0.5) and Air.fits("plush", "aurora", 4)).toBe(true)
				expect(Air.fits("plush", "aurora", 12)).toBe(false)
				expect(Air.fits("toon", "thunder", 10)).toBe(true)
				local Front = t.Shared("Land", "Front")
				expect(Front.own("toon", 5000).own).toBe(true) -- so a screen can tell it from what somebody has made
				-- and every weather of the clock fits the hour in which it comes
				for _, land in Lands.List do
					for hour = 0, 24 * 60 do
						local now = hour * Lands.DAY / 24 + 1
						local coat = Air.weather(land.id, now)
						expect(coat == "clear" or Air.fits(land.id, coat, now / Lands.DAY * 24 % 24)).toBe(
							true
						)
					end
				end
			end
		)

		it(
			"never jumps from one minute to the next, but where sun and moon change places in the dark",
			function()
				local base = {
					id = "toon",
					clock = 13,
					bright = 2,
					exposure = 0,
					contrast = 0.1,
					colour = 0.04,
					rich = 1,
					bloom = 0.35,
					bloomFrom = 1.4,
					stars = 0,
					sunSize = 1,
					sunGlow = 0.4,
					rays = 0.03,
					wash = 0,
					dense = 0.2,
					clear = 260,
				}
				for _, key in { "tint", "shade", "indoor", "shift", "top", "high", "low", "ground", "air" } do
					base[key] = t.Content("Coats").List[1].colour -- any colour will do
				end
				local last = Air.light(base, 0)
				for step = 1, 480 do
					local now = Air.light(base, step / 20)
					expect(math.abs(now.bright - last.bright) < 0.4).toBe(true)
					expect(math.abs(now.wash - last.wash) < 0.09).toBe(true)
					expect(math.abs(now.shade.R - last.shade.R) < 0.06).toBe(true)
					if math.abs(now.clock - last.clock) > 0.2 and now.clock > 1 then
						expect(now.bright < 0.5).toBe(true)
					end
					last = now
				end
				expect(Air.dark(0)).toBe(1)
				expect(Air.dark(12)).toBe(0)
				-- Outdoors the sun makes the shapes: the shade is never light.
				local shade = Air.light(base, 12).shade
				expect(0.3 * shade.R + 0.59 * shade.G + 0.11 * shade.B < 0.56).toBe(true)
			end
		)

		it("knows a sky for every coat", function()
			for _, coat in t.Content("Coats").List do
				expect(Air.SKIES[coat.id] ~= nil).toBe(true)
			end
		end)
	end)
end
