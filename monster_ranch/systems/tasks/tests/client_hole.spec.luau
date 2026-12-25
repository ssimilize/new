-- The mouse hole on a phone, in the real game with a real monster: played with one finger, and gone without a trace.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local FRAME = 1 / 30

	describe("The mouse hole on a phone", function()
		it("is a burrow below, room after room, and daylight again", function()
			local r, c, h, p = phone(1, -300, -262)
			local ID = "drain"
			r:Ask(ID)
			c:Advance(1.2, FRAME)
			local view, mount = r:View(ID), c.kernel:Get("Mount")
			expect(h:Session(p, "Tasks").now ~= false).toBe(true)
			expect(#view.rooms).toBe(3)
			expect(math.abs(mount:Place().Position.Y + 240) < 1).toBe(true) -- on its floor
			local stars = r:Stars()
			for _ = 1, 40 do
				local hint = r.Tasks:Hint(p, ID)
				if not view.rooms then
					break
				end
				if hint.x then
					r.Mount:Put(p, hint.x, r.Mount:Where(p).y, hint.z, "film")
				end
				c:Advance(0.4, FRAME)
				if hint.key then
					r:Slide(hint.key, hint.to)
				end
				c:Advance(0.6, FRAME)
			end
			expect(view.rooms).toBeNil()
			expect(r:Stars() - stars).toBe(90)
			expect(mount:Place().Position.Y > 0).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
