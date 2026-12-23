-- The whole story: somebody new makes a hero, finds five pieces, puts one on, and a friend on the same server sees it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Client")(t)

	describe("HeroStudio client, the story", function()
		it("makes a hero, finds five pieces, wears one; a friend sees the same hero", function()
			local w = start({ clients = { "pets", "ranch", "hero", "hero_studio" } })
			local friend = w.h:Join()
			w.own:First()
			w.c:Advance(1, FRAME)
			w.click("Pick_2", 1.2)
			w.click("Pick_3", 1.2)
			w.click("Pick_2", 1.2)
			w.click("Done", 1.5)
			expect(w.save.first).toBe(true)
			local first = w.h:System("HeroStudio"):Code(w.p)
			-- An hour of flights, as the seesaw reports them.
			for _ = 1, 30 do
				w.h.kernel.Bus:Publish("Flight.Landed", w.p, { by = "jump" })
			end
			expect(#w.save.bag).toBe(5)
			local found = table.clone(w.save.bag)
			w.c.kernel.Router:Open("HeroStudio.Unpack")
			for _ = 1, 5 do
				for _ = 1, 20 do -- Gulp may still have to be made
					if not w.find("Keep") then
						w.c:Advance(0.5, FRAME)
					end
				end
				w.click("Keep", 0.3)
			end
			w.c:Advance(1, FRAME)
			expect(#w.save.bag).toBe(0)
			for _, path in found do
				expect(w.h:System("HeroStudio"):Has(w.p, path)).toBe(true)
			end
			local code = w.h:System("HeroStudio"):Code(w.p)
			expect(code ~= first).toBe(true)
			expect(w.c.kernel:Get("Hero"):Mine()._look.code).toBe(code)
			local c =
				t.ClientHarness.new(w.h, friend, { clients = { "pets", "ranch", "hero", "hero_studio" } })
			c:Advance(1, FRAME)
			expect(c.kernel:Get("HeroStudio"):Look(w.p.UserId).code).toBe(code)
			expect(w.own:Look().code).toBe(code)
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
