-- The cover of the start (boot/first) lies over the first picture: until one sees through it no second of the film passes.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)

	describe("the first minute", function()
		it("begins when the cover opens, and not under it", function()
			local w = Film.world(true)
			local first = w.c.globals.game:GetService("ReplicatedFirst")
			local waited = 0
			while first:GetAttribute("Covered") and waited < 14 do
				local phase, time = w.story:Film()
				expect(phase == nil or phase == "wake" and time == 0).toBe(true)
				w.c:Advance(Film.FRAME, Film.FRAME)
				waited += Film.FRAME
			end
			expect(waited > 0.3 and waited < 12).toBe(true)
			local phase, time = w.story:Film()
			expect(phase).toBe("wake")
			expect((time or 9) < 0.2).toBe(true)
			local reel = w.story:Reel()
			expect(reel.mama.mesh ~= nil).toBe(true)
			expect(reel.rider.hero:Ready()).toBe(true)
			w.c:Advance(4, Film.FRAME)
			expect(w.story:Film()).toBe("ride")
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
