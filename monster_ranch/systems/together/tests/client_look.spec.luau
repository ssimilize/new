-- Together on a phone: the Great Launch, seen from the grass.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local FRAME = Phone.FRAME

	describe("Together on a phone", function()
		it("looks on from the grass while the others jump", function()
			local h, players, c = Phone.world(3, Phone.QUARTER - 15)
			h:Call(players[2], "Together.Join", {})
			h:Call(players[3], "Together.Join", {})
			c:Advance(20, FRAME)
			expect(c:Problems()).toEqual({})
			c:Advance(20, FRAME)
			expect(next(Phone.parts(c).gather.bodies) == nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
