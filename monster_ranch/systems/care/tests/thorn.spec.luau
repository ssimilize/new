-- The thorn by rules alone: both paws, alone and with twenty, and what growing at the wrong moment does.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local T, Rng, Site = t.Shared("Care", "Thorn"), t.Package("Rng"), t.Shared("Care", "Site")
	local Config = t.Shared("Care", "Config")
	local Bots = require("./Bots")

	describe("The thorn", function()
		it("comes out, alone or with twenty, on every one of them", function()
			for key in Config.PLACE do
				for _, n in if key == "g_toon_1" then { 1, 2, 6, 20 } else { 1 } do
					local out = Bots.play(T, { n = n, rng = Rng.new(5), Site = Site, site = Site.of(key) })
					print("thorn", key, n, out.seconds, out.facts.pinch, out.facts.slip)
					expect({ key, n, out.seconds ~= nil }).toEqual({ key, n, true })
					expect(out.seconds < 240).toBe(true)
					expect(out.facts.fly).toBe(2)
				end
			end
		end)

		it("whoever grows while it breathes in is squeezed out", function()
			local site, rng = Site.of("g_toon_1"), Rng.new(1)
			local x, z = T.paw(site, 1)
			for _, row in { { 5.5, "pinch" }, { 2.5, "wedge" } } do -- in, out
				local play = T.new(rng, site)
				local me = { user = 1, x = 0, z = 0, hx = x, hz = z, up = 0, size = 0, was = 0, moved = 0 }
				local at = 600 + row[1]
				T.step(play, at - 0.1, 0.1, { me }, rng, site)
				me.size = 1
				local facts = T.step(play, at, 0.1, { me }, rng, site)
				expect(facts[1].what).toBe(row[2])
			end
		end)

		it("a horse that walks up to it does nothing, and the lifted paw is ground", function()
			local site, rng = Site.of("g_toon_1"), Rng.new(1)
			local x, z = T.paw(site, 1)
			local play = T.new(rng, site)
			local me = { user = 1, x = 0, z = 0, hx = x, hz = z, up = 0, size = 2, was = 2, moved = 0 }
			for n = 1, 200 do
				expect(#T.step(play, 600 + n / 10, 0.1, { me }, rng, site)).toBe(0)
			end
			expect(T.hill(x, z, play, 620, site)).toBeNil()
			play.step, play.at = "thanks", 600
			expect(T.hill(x, z, play, 606, site) > 38).toBe(true)
			expect(T.hill(x + 40, z, play, 606, site)).toBeNil()
			expect(T.hill(x, z, play, 611, site)).toBeNil()
		end)
	end)
end
