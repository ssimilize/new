-- Whoever leaves in the middle of the first minute comes back to the right place in it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, leaving in the middle", function()
		local function again(me): any
			me.p = me.h:Rejoin(me.p, 60)
			return Child.join({ h = me.h, p = me.p })
		end

		it("comes back to the sleeping giant, and out of the air to the egg", function()
			local me = Child.join()
			me.wait(4)
			me = again(me)
			expect(me.phase()).toBe("first") -- nothing had begun
			me.until_("throw", 14)
			me.wait(9)
			me = again(me) -- in the air: the server lets the flight end well
			expect(me.phase()).toBe("egg")
			expect(me.c:Store("profile.Pets.jar") >= 240).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
