-- What stays in Plush: not there for a visitor, there for who has done it, there again after a journey; and it plays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Story", "Config")
	local start = require("./Stays")(t)
	local FRAME = 1 / 30
	local C = Config.PLUSH

	describe("What stays", function()
		it("in Plush: a needle, a loop, a doll and a rope; and below the loop is the lining", function()
			local row = Config.SWINGS.plush
			local me = start(row, { "plush" })
			local function count(): string
				return me.things("plush/big_needle")
					.. " "
					.. me.things("plush/seam_loop")
					.. " "
					.. me.things("plush/seam_keep")
			end
			expect(me.things("plush/seam_hole")).toBe(1)
			expect(me.things("plush/seam_keep") + me.things("plush/big_needle")).toBe(0)
			me.phone.h:System("Story"):Turn(me.phone.p, "plush", 3)
			me.c:Advance(4, FRAME)
			expect(me.things("plush/seam_hole")).toBe(0)
			expect(count()).toBe("1 2 1")
			me.go(0, 0)
			me.go(row.x, row.z)
			expect(count()).toBe("1 2 1") -- after a journey as well
			me.swings()

			me.go(C.SLIDE.x, C.SLIDE.z)
			me.c:Advance(1, FRAME)
			me.phone:Tap()
			local under = me.phone:Until(5, function()
				return me.at().Y < -200
			end)
			expect(under).toBeTruthy()
			me.c:Advance(1.5, FRAME)
			expect(me.phone.h:System("Mount"):Where(me.phone.p).y < -250).toBe(true)
			expect(me.c:Problems()).toEqual({})
		end)
	end)
end
