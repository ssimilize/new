-- HeroStudio, client: somebody new, played with a finger.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Look = t.Shared("HeroStudio", "Look")
	local start, FRAME = require("./lib/Client")(t), 1 / 15

	describe("HeroStudio client, the first visit", function()
		it("somebody new: three questions, three taps, and that is who they are", function()
			local w = start()
			local done = 0
			expect(w.own:New()).toBe(true)
			w.own:First(function()
				done += 1
			end)
			w.c:Advance(1, FRAME)
			expect(w.c:HasText("Who are you?")).toBe(true)
			w.click("Others", 0.5)
			w.click("Pick_2", 1.2)
			expect(w.c:HasText("Which hair?")).toBe(true)
			w.click("Pick_1", 1.2)
			w.click("Pick_3", 1.2)
			w.click("Done", 1.5)
			expect(done).toBe(1)
			expect(w.save.first).toBe(true)
			expect(w.own:New()).toBe(false)
			expect(w.own:Look().code).toBe(w.h:System("HeroStudio"):Code(w.p))
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("whoever skips gets a good one", function()
			local w = start()
			w.own:First()
			w.c:Advance(0.5, FRAME)
			w.click("Skip", 1.5)
			expect(w.save.first).toBe(true)
			expect(Look.read(w.h:System("HeroStudio"):Code(w.p)).wear.top ~= nil).toBe(true)
			expect(w.c.kernel.Core.UI.Hud.Now()).toBe("ranch")
		end)
	end)
end
