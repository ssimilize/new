-- Worlds, the client: floors break exactly on the beat, and a zone has its rule. The real server, the way of the real sky.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fly = require("./Flights")(t)
	local world, way, climb, Laws, FRAME = fly.world, fly.way, fly.climb, fly.Laws, fly.FRAME

	describe("Worlds client", function()
		it("breaks known floors on the beat, without a hold", function()
			local c, Worlds, heard = world({ save = { open = 4, best = 1200 } })
			local bangs = {}
			local path, now = way(c, 3.4), 0
			local band = c.kernel.Core.Stage.Band
			local bang = band.Bang
			band.Bang = function(...)
				table.insert(bangs, now)
				return bang(...)
			end
			local holds = climb(c, Worlds, path, {}, function(time)
				now = time
			end)
			expect(#holds).toBe(0)
			expect(#bangs).toBe(3)
			for index = 1, 3 do
				local gate = path:Crossing(index + 1)
				local late = bangs[index] + FRAME - gate
				expect(late >= 0 and late <= 1.5 * FRAME).toBe(true)

				local beats = gate / Laws.BEAT
				expect(math.abs(beats - math.round(beats)) < 1e-4).toBe(true)
			end
			expect(#heard.Opened).toBe(0)
			expect(#heard.Entered).toBe(3)
			expect(heard.Entered[1].place).toBe(2)
			expect(heard.Entered[1].art).toBe("jelly")
			expect(heard.Entered[3].art).toBe("plush")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("knows the rule of a zone and races through the worlds below it", function()
			local c, Worlds, heard = world({ save = { open = 11, best = Laws.metres(10.4) } })
			local path = way(c, 10.6)
			local holds = climb(c, Worlds, path, { rule = Worlds:Rule(11) })
			expect(#holds).toBe(0)
			local last = heard.Entered[#heard.Entered]
			expect(last.place).toBe(11)
			expect(last.rule).toBe("mirror")
			expect(Worlds:Rule(3) == nil).toBe(true)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("tells of a medal that was won, once and in the player's language", function()
			for locale, line in { ["en-us"] = "Gold medal: Tide!", ["es-mx"] = "¡Medalla de oro: Marea!" } do
				local h = t.TestKernel.new({ systems = { "pets", "worlds" } })
				local p = h:Join()
				local c = t.ClientHarness.new(h, p, { clients = { "worlds" }, localeId = locale })
				c:Advance(1, FRAME)
				h.kernel.Bus:Publish("Flight.Landed", p, { rules = { tide = { caught = 90, of = 100 } } })
				c:Advance(0.6, FRAME)
				expect(table.concat(c:Texts(c.playerGui), " | ")).toContain(line)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		end)
	end)
end
