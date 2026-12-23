-- The first minute with one thumb on a phone, as a child plays it: a tap, a drag, three knocks, a hold, a tap.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	describe("Opening client, one thumb", function()
		it("shows one control at a time and hides the ghost the moment somebody plays", function()
			local me = Child.join()
			local h, p, c = me.h, me.p, me.c
			me.wait(3.2)
			expect(me.buttons()).toEqual({ "Wake" })
			expect(me.thumb()).toBe(true)
			c:Click(me.button("Wake"))
			me.wait(1 / 20)
			expect(me.phase()).toBe("throw")
			expect(me.thumb()).toBe(false)
			local finger
			me.until_("egg", 60, function(at)
				if at > 8 and not finger then
					finger = c:Finger(t.Roblox.Vector2.new(150, 230))
				elseif finger and at < 30 then
					finger:Move(t.Roblox.Vector2.new(150 + 40 * math.sin(at), 230))
					expect(me.thumb()).toBe(false)
				elseif finger and at >= 30 and not finger.up then
					finger.up = true
					finger:Up()
				end
			end)
			expect(c:Problems()).toEqual({})
			me.wait(1)
			for _ = 1, 3 do
				c:Finger(t.Roblox.Vector2.new(284, 160)):Up() -- anywhere
				me.wait(0.7)
			end
			me.until_("feed", 15)
			me.wait(0.6)
			expect(me.buttons()).toEqual({ "Feed" })
			me.wait(1)
			local before = h:System("Pets"):Kg(p, "staticat")
			me.hold("Feed", 3)
			expect(h:System("Pets"):Kg(p, "staticat") > before).toBe(true)
			me.until_("jump", 15, function()
				if c:Store("profile.Pets.jar") >= 1 and me.phase() == "feed" then
					me.hold("Feed", 1)
				end
			end)
			me.wait(0.6)
			expect(table.find(me.buttons(), "Jump") ~= nil).toBe(true)
			c:Click(me.button("Jump"))
			me.until_("fly", 5)
			me.until_("over", 60)
			expect(c:Store("profile.Opening").done).toBe(true)
			expect(c:Problems()).toEqual({})
			me.note("thumb")
		end)
	end)
end
