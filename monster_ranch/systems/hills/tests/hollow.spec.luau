-- Down into the Hollow of each Hill and out again, on a true client. (That it is open after the event: Whole.luau.)
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("The Hollow", function()
		it("lets a kitten in, keeps her there, gives her a shy one to hold, and lets her out", function()
			local row = Config.ByKey.g_toon_2 -- Posy: Bolster's family everybody has at home from the first minute
			local w = start(row, 1)
			local c, me = w.c, w.players[1]
			local key = w.Mount:Lead(me.p)
			local root = w.h.kernel.State:GlobalRoot("Hills")
			root.hollow = { key = row.key, till = w.h.kernel.Clock.Unix() + 500 }
			w.h.kernel.State:DirtyGlobal({ "Hills", "hollow" })
			expect(w.Mount:Busy(me.p) or false).toBe(false)
			w.Big:SetSize(me.p, key, 0)
			me.b.x, me.b.z = row.door[1], row.door[2]
			w.put(me)
			c:Advance(3.5)
			expect(c:Store("session.Hills.hollow")).toBe(row.key)
			expect(w.Mount:Where(me.p).y < -60).toBe(true)
			c:Advance(4)
			expect(c:Store("session.Hills.hollow")).toBe(row.key) -- and she does not fall out again by herself
			local shy = Hollow.shy(row)[1]
			local at = Hollow.frame(row)
				* Vector3.new(shy.x, Hollow.DENS[row.key].height(shy.x, shy.z + 6), shy.z + 6)
			w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
			w.h:Advance(2)
			w.h:Call(me.p, "Hills.Shy", { n = 1 })
			local Hold = w.h:System("Hold")
			expect(w.Mount:Busy(me.p)).toBe("hold")
			Hold._over(me.p, true)
			expect(w.Mount:Busy(me.p) or false).toBe(false) -- her hands are free again
			local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
			w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
			c:Advance(3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			expect(w.Mount:Where(me.p).y > -10).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
