-- Somebody who takes their time over the first meal: looks around, taps here and there, and feeds late. Seen in the engine on
-- 24 Dec 2026: after 18 s the help held an empty jar for good, and the kitten sat at the far end of the ranch meanwhile.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Child = require("./Child")(t)

	-- Home with the kitten, and for `seconds` a finger that touches everything but Feed.
	local function dawdle(seconds: number): any
		local me = Child.join({
			save = "home",
			clients = { "pets", "eggs", "flight", "seesaw", "ranch", "opening" },
		})
		me.until_("feed", 60)
		for _ = 1, seconds / 2 do
			local finger = me.c:Finger(t.Roblox.Vector2.new(120, 200))
			me.wait(0.2)
			finger:Up()
			me.wait(1.8)
		end
		return me
	end

	-- How far the kitten is from the place she has until her own flight (beside the landing flower).
	local function far(me: any): number
		local body = me.c.kernel:Get("Pets"):Body("staticat")
		local at = t.Content("Sky").plot(1):PointToObjectSpace(body.place.Position)
		local home = t.Shared("Opening", "Config").BESIDE
		return math.sqrt((at.X - home.X) ^ 2 + (at.Z - home.Z) ^ 2)
	end

	describe("Opening client, somebody who dawdles", function()
		it("feeds late, and the jump is there as soon as the jar is empty", function()
			local me = dawdle(16)
			expect(me.phase()).toBe("feed")
			me.hold("Feed", 4)
			expect(me.c:Store("profile").Pets.jar < 60).toBe(true)
			me.until_("jump", 4)
			expect(me.c:Problems()).toEqual({})
		end)

		it("never feeds: the help does it once, and it goes on", function()
			local me = dawdle(18)
			me.until_("jump", 12)
			expect(me.c:Store("profile").Pets.jar < 60).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)

		it("the kitten stays near the player until her own flight, then she has the ranch", function()
			local me = dawdle(4)
			local most = far(me)
			for _ = 1, 24 do
				me.wait(0.5)
				most = math.max(most, far(me))
			end
			-- She strolls about 5 studs around it (Herd: 3 and 0.9 of her height).
			expect(if most < 8 then "near" else "she was " .. most .. " studs away").toBe("near")
			-- Whoever only plays with her does not get her now.
			expect(me.c.kernel:Get("Pets"):Borrow("staticat", "decor")).toBeNil()
			me.until_("over", 90)
			local herd = me.c.kernel:Get("Pets")
			expect(herd:Lives("staticat")).toBe("home")
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
