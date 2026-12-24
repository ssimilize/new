-- The living bridge on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("The living bridge on a phone", function()
		it("is crossed by whoever holds, and lets go when it tickles", function()
			local r, c, h, p = phone(3, -130, 320)
			local view = r:View("sheep_bridge")
			expect(#view.walkers).toBe(6)
			r:Size(1)
			c:Advance(0.6, FRAME)
			r:Ask("sheep_bridge")
			c:Advance(1, FRAME)
			expect(view.wet ~= nil).toBe(true) -- splash
			r:Size(2)
			c:Advance(1, FRAME)
			r:Ask("sheep_bridge")
			c:Advance(1, FRAME)
			expect(r.Mount:Busy(p)).toBe("task")
			expect(c.kernel:Get("Mount"):Busy()).toBe("task")
			local before, finger = r:Stars(), nil
			for _ = 1, 400 do
				local mode = view.lie and view.lie.mode
				if finger and mode == "tickle" then
					finger:Up()
					finger = nil
				elseif not finger and (mode == "rest" or mode == "laugh") then
					finger = c:Finger(t.Roblox.Vector2.new(440, 220))
				end
				c:Advance(0.1, FRAME)
				if view.done then
					break
				end
			end
			expect(view.done).toBe(true)
			if finger then
				finger:Up()
			end
			c:Advance(1.5, FRAME)
			expect(r:Stars() - before).toBe(100)
			expect({ r.Mount:Busy(p), c.kernel:Get("Mount"):Busy() }).toEqual({})
			expect(r.Land:Height(r.Mount:Where(p).x, r.Mount:Where(p).z) > 5).toBe(true) -- dry feet
			expect(c:Problems()).toEqual({})
			h:Leave(p)
		end)

		it("is built when one comes near and goes when one leaves", function()
			local r, c = phone(1, -130, 320)
			expect(r:View("sheep_bridge") ~= nil).toBe(true)
			r:Go(500, -500)
			c:Advance(1.5, FRAME)
			expect(r:View("sheep_bridge")).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
