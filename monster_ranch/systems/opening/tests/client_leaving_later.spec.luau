-- Whoever leaves after the throw comes back to the right place in it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, leaving in the middle", function()
		local function again(me): any
			me.p = me.h:Rejoin(me.p, 60)
			return Child.join({ h = me.h, p = me.p })
		end

		it("comes back to the hungry kitten, then to Jump", function()
			local me = Child.join({ save = "home" })
			me.until_("feed", 60)
			me = again(me)
			expect(me.phase()).toBe("feed")
			me.until_("jump", 40)
			me = again(me)
			expect(me.phase()).toBe("jump")
			me.until_("over", 90)
			me = again(me)
			expect(me.phase()).toBe("over")
			expect(me.c.kernel:Get("Opening"):Over()).toBe(true)
			expect(#me.buttons() >= 2).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
