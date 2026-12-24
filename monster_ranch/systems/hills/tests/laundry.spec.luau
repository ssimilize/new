-- Mizzle's Hollow on a true client: a grey lamb goes after her, is washed, hangs on its peg, and comes home with her, water or not.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Wash = t.Shared("Hills", "Wash")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Mizzle's Hollow", function()
		it("washes a lamb that has followed her, and it comes home with her", function()
			local row = Config.ByKey.g_plush_1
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
			local function to(x, z, seconds)
				local at = Hollow.frame(row) * Vector3.new(x, Wash.height(x, z), z)
				w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
				c:Advance(seconds)
			end
			local lamb, peg = Wash.LAMBS[1], Wash.PEGS[1]
			to(lamb.x + 2, lamb.z, 0.6)
			to(Wash.MAT.x, Wash.MAT.z + 3, 9) -- it trots after her, in, round and out
			to(peg.x, peg.z, 3)
			local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
			w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
			c:Advance(3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			local id = "u" .. me.p.UserId
			expect(root.drawn[id] and root.drawn[id].kind).toBe("lamb1")
			c:Advance(2)
			w.Mount:Put(me.p, me.b.x, -60, me.b.z, "test") -- a cloud does not mind water
			c:Advance(2.5)
			expect(root.drawn[id] and root.drawn[id].kind).toBe("lamb1")
			expect(next(c:Store("profile.Hills.art"))).toBe(nil) -- and it hangs in no picture
			expect(c:Problems()).toEqual({})
		end)
	end)
end
