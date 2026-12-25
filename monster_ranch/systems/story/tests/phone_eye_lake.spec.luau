-- The footprint in the lake, on the phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local FRAME = 1 / 30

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
				return there("lean") and there("head") and there("look")
			end)).toBeTruthy()
			expect(phone.mount:Busy()).toBe(nil)
			expect(phone:Until(10, function()
				return there("toe") and there("hair")
			end)).toBeTruthy()
			c:Advance(12, FRAME)
			expect(there("lean") or there("head") or there("glass") or there("hair")).toBe(false)
			expect(h:Section(p, "Story").prints.toon).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
