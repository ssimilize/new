-- What stays in Toon: not there for a visitor, there for who has done it, there again after a journey; and it plays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Story", "Config")
	local start = require("./Stays")(t)
	local FRAME = 1 / 30

	describe("What stays", function()
		it("in Toon: a rope hangs where the pants were, and it carries", function()
			local row = Config.SWINGS.toon
			local me = start(row)
			expect(me.things("toon/wash_swing")).toBe(0) -- a visitor: the pants hang there
			me.phone.h:System("Story"):Turn(me.phone.p, "toon", 6)
			me.c:Advance(1.5, FRAME)
			expect(me.things("toon/wash_swing")).toBe(1)
			me.go(Config.BRIDGE.x + 900, 1200)
			expect(me.things("toon/wash_swing")).toBe(0)
			me.swings()
			expect(me.things("toon/wash_swing")).toBe(1)
		end)
	end)
end
