-- The end of the first evening: at home, everything done, the hill under the ranch opens its eye; and the footprint in the lake.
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

	describe("The footprint in the lake", function()
		it("shows somebody who is not there, and lets her go on riding", function()
			local phone = Phone.start(t, { x = 0, z = -60 })
			local c, h, p = phone.c, phone.h, phone.p
			local story = c.globals.workspace:FindFirstChild("Story")
			local shelf = story:FindFirstChild("Print")
			local function there(name: string): boolean
				return shelf:FindFirstChild("toon/print_" .. name) ~= nil
			end
			expect(story:FindFirstChild("Shoulder", true) ~= nil).toBe(true)
			expect(there("glass")).toBe(false)
			h:System("Story"):AddHeart(p, "toon", 96, "test")
			c:Advance(1, FRAME)
			expect(there("glass")).toBe(true)
			phone:Go(10, 0)
			expect(phone:Until(6, function()
				return there("body") and there("head")
			end)).toBeTruthy()
			expect(phone.mount:Busy()).toBe(nil)
			expect(phone:Until(10, function()
				return there("toe") and there("hair")
			end)).toBeTruthy()
			c:Advance(12, FRAME)
			expect(there("body") or there("glass") or there("hair")).toBe(false)
			expect(h:Section(p, "Story").prints.toon).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
