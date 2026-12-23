-- The first minute on a line that takes a third of a second each way and loses one answer in ten.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, a slow line, at home", function()
		it("loses nothing and never stands still", function()
			local me = Child.join({ save = "home", network = { lag = 0.3, loss = 0.1 } })
			local h, p, c = me.h, me.p, me.c
			me.until_("feed", 50)
			me.until_("jump", 50)
			me.until_("fly", 30)
			me.until_("over", 70)
			expect(c:Store("profile.Opening").done).toBe(true)
			expect(#h:System("Pets"):Lines(p) >= 1).toBe(true)
			expect(c:Problems()).toEqual({})
			me.note("slow")
		end)
	end)
end
