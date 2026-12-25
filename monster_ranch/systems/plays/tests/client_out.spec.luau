-- Out of a round, and out of sight.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Hot Big on a phone", function()
		it(
			"lets go of whoever keeps running outwards, and takes everything down when she is far away",
			function()
				local g = require("./Phone")(t, {})
				g.Until("play", 25)
				g.Live(7, function()
					local at = g.Mount:Place().Position
					g.Thumb(at.X - g.w.at.x, at.Z - g.w.at.z)
				end)
				expect(g.Plays:In()).toBe(nil)
				expect(g.Mount:Busy()).toBe(nil)
				g.Thumb(0, 0)
				g.w.Mount:Put(g.p, 900, 60, 1300, "spec")
				g.c:Advance(70, 0.25)
				expect(g.Plays:View("toon")).toBe(nil)
				expect(g.c:Problems({ "^%[Kit%]" })).toEqual({})
			end
		)
	end)
end
