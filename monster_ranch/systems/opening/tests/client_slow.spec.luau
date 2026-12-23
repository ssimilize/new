-- The first minute on a line that takes a third of a second each way and loses one answer in ten.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, a slow line", function()
		it("loses nothing and never stands still", function()
			local me = Child.join({ network = { lag = 0.3, loss = 0.1 } })
			local c = me.c
			me.until_("first", 5)
			me.until_("throw", 14)
			me.until_("egg", 70)
			expect(c:Store("profile.Opening").thrown).toBe(true)
			expect(c:Problems()).toEqual({})
			me.note("slow")
		end)
	end)
end
