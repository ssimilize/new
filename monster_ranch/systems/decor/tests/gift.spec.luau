-- When a present is told: never over the first minute and never in a flight, but always once.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Yard = require("./Yard")(t)

	-- Seconds until a text is on the screen, at most `most`.
	local function heard(c, text: string, most: number): number?
		for quarter = 1, most * 4 do
			c:Advance(0.25, Yard.FRAME)
			if c:HasText(text) then
				return quarter / 4
			end
		end
		return nil
	end

	describe("Decor: a present", function()
		it("waits until the first minute is over", function()
			local h, p, c = Yard.world({ more = { "opening" } })
			expect(c:Store("profile.Opening.done")).toBe(false)
			h:System("Decor"):Give(p, "toon_fountain")
			expect(heard(c, "in your chest", 6)).toBeNil()
			h:Section(p, "Opening").done = true
			h.kernel.State:Dirty(p, { "profile", "Opening" })
			expect(heard(c, "in your chest", 3) ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)

		it("waits until the player is home, and two that came meanwhile are one line", function()
			local h, p, c = Yard.world({})
			c:Advance(8, Yard.FRAME) -- the present that a new ranch starts with is told first
			expect(heard(c, "in your chest", 1)).toBeNil()
			local Hud = c.kernel.Core.UI.Hud
			Yard.inside(c, function()
				Hud:Mode("flight")
			end)
			h:System("Decor"):Give(p, "toon_fountain")
			h:System("Decor"):Give(p, "toon_box")
			expect(heard(c, "in your chest", 3)).toBeNil()
			Yard.inside(c, function()
				Hud:Mode("ranch")
			end)
			expect(heard(c, "2 new things in your chest!", 2) ~= nil).toBe(true)
			c:Advance(6, Yard.FRAME)
			expect(heard(c, "in your chest", 3)).toBeNil()
			expect(c:Problems()).toEqual({})
		end)
	end)
end
