-- The end of the first evening: at home, everything done, the hill under the ranch opens its eye.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local FRAME = 1 / 30

	describe("The eye under the ranch", function()
		local function late(): (any, any, any, any)
			local phone = Phone.start(t, { friend = true, all = true })
			local c, h, p = phone.c, phone.h, phone.p
			local site = h:System("Home"):Site(p)
			phone:Go(site.x, site.z + 10)
			c:Advance(2, FRAME)
			local save = h:Section(p, "Story")
			save.seen.place, save.seen.hill = true, true
			h.kernel.Data:Get(p)._meta.playSeconds = 60 * 60
			return phone, c, h, p
		end

		it("waits while somebody else has her, and does not take her out of it", function()
			local phone, c, h, p = late()
			local mount = phone.mount
			expect(phone:Until(12, function()
				return h:LastEvent(p, "Story.Film") ~= nil
			end) ~= nil).toBe(true)
			c:Advance(1, FRAME) -- the ground hums
			mount:Take("task")
			c:Advance(4, FRAME)
			expect(mount:Busy()).toBe("task")
			expect(h:System("Story"):Did(p, "eye")).toBe(false)
			mount:Give("task")
			c:Advance(0.2, FRAME)
			expect(mount:Busy()).toBe("film")
			c:Advance(8, FRAME)
			expect(h:System("Story"):Did(p, "eye")).toBe(true)
			expect(mount:Busy()).toBe(nil)
			expect(c:Problems()).toEqual({})
		end)

		it("looks once, for six seconds, and never again", function()
			local phone, c, h, p = late()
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
