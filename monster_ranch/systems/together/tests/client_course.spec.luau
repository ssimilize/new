-- Together on a phone: the course of the week.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local FRAME = Phone.FRAME

	describe("Together on a phone", function()
		it("flies the course of the week from the screen, and again", function()
			local h, players, c = Phone.world(1, Phone.QUARTER + 60)
			c:Click(Phone.button(c, "Together"))
			c:Advance(1, FRAME)
			c:Click(Phone.button(c, "CourseFly"))
			for _ = 1, 60 do
				c:Advance(1, FRAME)
				if Phone.button(c, "CourseAgain") then
					break
				end
			end
			expect(c:Problems()).toEqual({})
			local week = h:Section(players[1], "Together").week
			expect(week.tries).toBe(1)
			expect(#week.way > 0 or week.points == 0).toBe(true)
			c:Click(Phone.button(c, "CourseAgain"))
			c:Advance(12, FRAME)
			expect(h:Section(players[1], "Together").week.tries).toBe(2)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
