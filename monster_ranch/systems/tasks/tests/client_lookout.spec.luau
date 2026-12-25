-- The look-out on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("The look-out on a phone", function()
		it("turns with a finger, and a tap on what glitters finds it", function()
			local r, c, _, p = phone(8, -418, -376)
			r:Size(3)
			c:Advance(1, FRAME)
			r:Ask("street_look")
			c:Advance(1.5, FRAME)
			local view = r:View("street_look")
			expect(view.up).toBe(true)
			local before = view.turn
			local finger = c:Finger(t.Roblox.Vector2.new(300, 200))
			finger:Move(t.Roblox.Vector2.new(420, 200))
			c:Advance(0.1, FRAME)
			finger:Up()
			expect(math.abs(view.turn - before) > 0.2).toBe(true)
			local camera, stars = c.globals.workspace.CurrentCamera, r:Stars()
			for _ = 1, 3 do
				for _, one in view.sights do
					if not one.found and view.up then
						-- turn towards it, then tap it
						local way = one.part.Position - view.frame.Position
						view.turn, view.tilt = math.atan2(way.X, way.Z), -0.2
						c:Advance(0.8, FRAME)
						local at = camera:WorldToViewportPoint(one.part.Position)
						c:Finger(t.Roblox.Vector2.new(at.X, at.Y)):Up()
						c:Advance(0.4, FRAME)
						break
					end
				end
			end
			c:Advance(6, FRAME) -- the phone tells them one after the other
			expect(r:Stars() - stars).toBe(25)
			expect(view.up).toBe(false)
			expect({ r.Mount:Busy(p), c.kernel:Get("Mount"):Busy() }).toEqual({})
			expect(c:Problems()).toEqual({})
		end)
	end)
end
