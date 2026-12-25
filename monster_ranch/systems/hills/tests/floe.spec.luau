-- Uncle Floe's Hollow on a true client: six eggs sat on, and the last one comes home with her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Eggs = t.Shared("Hills", "Eggs")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Uncle Floe's Hollow", function()
		it("hatches whoever she keeps warm, and one comes home with her", function()
			local row = Config.ByKey.g_plush_3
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
			for _, egg in Eggs.List do
				local at = Hollow.frame(row) * Vector3.new(egg.x, Eggs.EGG.high, egg.z)
				w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
				c:Advance(Eggs.WARM + 1.5)
			end
			c:Advance(8)
			local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
			w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
			c:Advance(3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			local id = "u" .. me.p.UserId
			expect(root.drawn[id] and root.drawn[id].kind).toBe("hatch6")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
