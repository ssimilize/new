-- Granny Bun's Hollow on a true client: nine corners, three who were lost, a bun, and everything back where it was.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Covers = t.Shared("Hills", "Covers")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Granny Bun's Hollow", function()
		it("gives up nine blankets, and a bun comes home with her", function()
			local row = Config.ByKey.g_plush_2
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
				local at = Hollow.frame(row) * Vector3.new(x, 0, z)
				w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
				c:Advance(seconds)
			end
			for n = Covers.MANY, 1, -1 do
				local corner = Covers.CORNERS[n]
				local far = math.sqrt(corner.x ^ 2 + corner.z ^ 2)
				local share = (far + Covers.PULL + 1.5) / far
				to(corner.x, corner.z, 0.8)
				to(corner.x * share, corner.z * share, 0.4)
			end
			to(20, 20, 5)
			c:Advance(18) -- she sneezes
			local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
			w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
			c:Advance(3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			local id = "u" .. me.p.UserId
			expect(root.drawn[id] and root.drawn[id].kind).toBe("bun")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
