-- The end of the first evening: at home, everything done, the hill under the ranch opens its eye.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local FRAME = 1 / 30

	describe("The eye under the ranch", function()
		it("looks once, for six seconds, and never again", function()
			local phone = Phone.start(t, { friend = true, all = true })
			local c, h, p = phone.c, phone.h, phone.p
			local site = h:System("Home"):Site(p)
			phone:Go(site.x, site.z + 10)
			c:Advance(2, FRAME)
			local save = h:Section(p, "Story")
			save.seen.place, save.seen.hill = true, true
			h.kernel.Data:Get(p)._meta.playSeconds = 60 * 60
			local mount = phone.mount
			local before = phone:Until(12, function()
				return mount:Busy() == "film"
			end)
			expect(before ~= nil).toBe(true)
			local held = phone:Until(12, function()
				return mount:Busy() ~= "film"
			end)
			expect(held ~= nil and held <= 6).toBe(true)
			c:Advance(3, FRAME)
			expect(h:System("Story"):Did(p, "eye")).toBe(true)
			expect(phone:Until(70, function()
				return mount:Busy() == "film"
			end)).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
