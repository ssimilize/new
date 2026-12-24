-- HeroStudio, client: parcels are opened at home, the wish shows how near it is.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Client")(t), 1 / 15
	local Look = t.Shared("HeroStudio", "Look")

	describe("HeroStudio client, parcels", function()
		it("two parcels: one is kept on, one goes into the wardrobe", function()
			local w = start()
			w.own:First()
			w.c:Advance(0.5, FRAME)
			w.click("Skip", 1.5)
			for _ = 1, 5 do
				w.h.kernel.Bus:Publish("Flight.Landed", w.p, { by = "jump", metres = 300 })
			end
			w.c:Advance(1, FRAME)
			expect(#w.save.bag).toBe(2)
			local first, second = w.save.bag[1], w.save.bag[2]
			w.click("HeroStudioButton", 0.5)
			expect(w.Router:IsOpen("HeroStudio.Unpack")).toBe(true)
			expect(w.find("Found")).toBe(nil)
			w.c:Advance(6, FRAME) -- a rare one has its moment first
			w.click("Keep", 6)
			expect(w.h:System("HeroStudio"):Has(w.p, first)).toBe(true)
			local slot, id = string.match(first, "(%w+)/(%w+)")
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)).wear[slot]).toBe(id)
			w.click("Later", 1.5)
			expect(w.Router:IsOpen("HeroStudio.Unpack")).toBe(false)
			expect(w.h:System("HeroStudio"):Has(w.p, second)).toBe(true)
			expect(#w.save.bag).toBe(0)
			expect(w.c.kernel.Core.UI.Hud.Now()).toBe("ranch")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)
	end)
end
