-- Lamplight's Hollow on a true client: nine lights on, everything off, and the dark comes home with her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Lamps = t.Shared("Hills", "Lamps")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Lamplight's Hollow", function()
		it("lets her light nine lamps and put them out, and the dark comes home with her", function()
			local row = Config.ByKey.g_jelly_3
			local w = start(row, 1)
			local c, me = w.c, w.players[1]
			local root = w.h.kernel.State:GlobalRoot("Hills")
			root.hollow = { key = row.key, till = w.h.kernel.Clock.Unix() + 500 }
			w.h.kernel.State:DirtyGlobal({ "Hills", "hollow" })
			w.Big:SetSize(me.p, w.Mount:Lead(me.p), 0)
			me.b.x, me.b.z = row.door[1], row.door[2]
			w.put(me)
			c:Advance(3.5)
			expect(c:Store("session.Hills.hollow")).toBe(row.key)
			local function go(x, z, seconds)
				local at = Hollow.frame(row) * Vector3.new(x, 0, z)
				w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
				c:Advance(seconds)
			end
			for _, lamp in Lamps.List do
				go(lamp.x, lamp.z + 5, 1)
			end
			go(12, 0, 4)
			go(0, 0, 9) -- the cord; then she only has to stay where she is
			go(0, Hollow.WIDE - 2, 3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			local id = "u" .. me.p.UserId
			expect(root.drawn[id] and root.drawn[id].kind).toBe("shade")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
