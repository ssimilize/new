-- Found by reading (previews/reports/inputs.md, 25 Dec): the lantern of the evening was only touched. On a pad X touches, but as long as her
-- power is ready X belongs to the power (powers, init: Touch.Keep), and it is ready nearly always: whoever plays with a pad alone came to the
-- evening only in the seconds after she had cast it. Mended 25 Dec: the lantern has the one prompt of the hud, which is Y on a pad.
-- Thoughts, beds and the slide of holes are still only touched.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../systems/odd/tests/Phone")
	local FRAME = 1 / 30

	local function boot()
		local r = Phone.boot(t, { more = { "home", "work", "powers" } })
		local h, c, p = r.h, r.c, r.p
		r:Ranch()
		local Home, Friends = h:System("Home"), h:System("Friends")
		if not Home:Find(p, "work_garden") then
			Home:Add(p, "work_garden", 14, 0)
		end
		local id = Friends:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		local save = h:Section(p, "Work")
		save.places.garden = { id = id, size = 0, since = 1, work = 0 }
		save.first, save.soon = false, false
		local x, z = Home:Spot(p, 0, 0)
		r:Go(x, z)
		h:Advance(21)
		c:Advance(1.5, FRAME)
		c.kernel:Get("Land").Hour = function()
			return 21 -- by day the lantern offers nothing
		end
		local evening = c.kernel:Get("Home"):Yard().extras.work_evening
		local at = evening.at.Position
		r:Go(at.X + 3, at.Z + 3)
		c:Advance(2, FRAME)
		c:UseGamepad(true)
		c:Advance(0.5, FRAME)
		expect(evening.On).toBe(false)
		return c, evening
	end

	describe("The lantern of the evening with a pad", function()
		it("Y beside it lays her down while her power is ready, and B gets her up", function()
			local c, evening = boot()
			c:Press("ButtonY")
			c:Advance(1, FRAME)
			expect({ evening.On, evening.lies }).toEqual({ true, true })
			c:Press("ButtonB")
			c:Advance(1, FRAME)
			expect(evening.On).toBe(false)
		end)

		it("X is her power there and leaves the lantern alone, and Y still works after it", function()
			local c, evening = boot()
			c:Press("ButtonX")
			c:Advance(1, FRAME)
			local first = evening.On
			c:Press("ButtonY")
			c:Advance(1, FRAME)
			expect({ first = first, second = evening.On }).toEqual({ first = false, second = true })
		end)
	end)
end
