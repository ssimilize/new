-- The first minute on a pad: nothing but A and the stick.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, a pad", function()
		it("needs nothing but A and the stick", function()
			local me = Child.join({ touch = false, viewport = t.Roblox.Vector2.new(1280, 720) })
			local h, p, c = me.h, me.p, me.c
			c:UseGamepad(true)
			me.wait(1.5)
			c:Press("ButtonA")
			me.wait(1 / 20)
			expect(me.phase()).toBe("throw")
			me.until_("egg", 60, function(at)
				if at > 8 and at < 26 then
					c:Stick(math.sin(at), 0)
				elseif at >= 26 then
					c:Stick(0, 0)
				end
			end)
			me.wait(1)
			me.until_("feed", 20, function(at)
				if c:Store("profile.Eggs.shell") and math.floor(at * 20 + 0.5) % 14 == 0 then
					c:Press("ButtonA")
				end
			end)
			me.wait(0.5)
			c:KeyDown("ButtonA")
			me.wait(5)
			c:KeyUp("ButtonA")
			expect(h:System("Pets"):Kg(p, "staticat") > 38).toBe(true)
			me.until_("jump", 10)
			me.wait(0.5)
			c:Press("ButtonA")
			me.until_("fly", 5)
			me.until_("over", 60)
			expect(c:Problems()).toEqual({})
			me.note("pad")
		end)
	end)
end
