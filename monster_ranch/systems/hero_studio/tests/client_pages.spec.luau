-- HeroStudio, client: everything on the first pages can be tapped, and somebody who leaves in the middle.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local start, FRAME = require("./lib/Client")(t), 1 / 15
	local tap = require("./lib/Pages")(t)

	describe("HeroStudio client, the first pages", function()
		it("every slot and every piece can be tapped", function()
			local tapped, problems = tap({ "face", "hair", "outfit" })
			expect(tapped > 2).toBe(true)
			expect(problems).toEqual({})
		end)

		it("somebody who leaves in the middle comes home as they were", function()
			local w = start()
			local code = w.h:System("HeroStudio"):Code(w.p)
			w.own:Open("sets")
			w.c:Advance(0.6, FRAME)
			w.click("Set_stormstar", 0.6)
			w.h:Leave(w.p)
			local p = w.h:Rejoin(w.p, 5)
			expect(w.h:System("HeroStudio"):Code(p)).toBe(code)
		end)
	end)
end
