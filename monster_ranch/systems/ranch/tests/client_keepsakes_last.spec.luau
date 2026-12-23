--# selene: allow(unused_variable)
-- Nine keepsakes, the last three, and one that is won while another plays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Keepsakes = require("./Keepsakes")(t)
	local FRAME = require("./Yard")(t).FRAME

	describe("Keepsakes", function()
		Keepsakes.shows(7)

		it("a page that is finished while one plays drops from the sky", function()
			local h, p, c, ranch, parts = Keepsakes.pages({ 1 })
			expect(parts.keepsakes.stands[2] == nil).toBe(true)
			h:Section(p, "Worlds").pages = { 1, 2 }
			h.kernel.State:Dirty(p, { "profile", "Worlds", "pages" })
			c:Advance(1, FRAME)
			expect(parts.keepsakes.stands[2] ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
