-- Aunt Pancake's Hollow on a true client: every weather to whoever waits for it, the gate opens, and the last one comes home with her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Airs = t.Shared("Hills", "Airs")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Aunt Pancake's Hollow", function()
		it("lets her carry the weather to whoever waits for it, and one comes home with her", function()
			local row = Config.ByKey.g_jelly_2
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
			local Net, asked = c.kernel.Net, {}
			local real = Net.Request
			Net.Request = function(self, name, args)
				if string.find(name, "Draw") then
					table.insert(asked, args.kind)
				end
				return real(self, name, args)
			end
			for i, guest in Airs.GUESTS do
				local pad = Airs.PADS[guest.want]
				go(pad.x, pad.z, 2)
				if asked[i] ~= pad.kind then
					local mine = Hollow.frame(row):PointToObjectSpace(c.kernel:Get("Mount"):Place().Position)
					error(
						string.format(
							"pad %d gave nothing: I stand at %.0f %.0f %.0f, got %s, %s",
							i,
							mine.X,
							mine.Y,
							mine.Z,
							table.concat(asked, " "),
							string.sub(table.concat(c:Problems(), " | "), 1, 400)
						)
					)
				end
				go(guest.x, guest.z + 4, 2)
			end
			c:Advance(6)
			go(0, Hollow.WIDE - 2, 3)
			expect(c:Store("session.Hills.hollow")).toBe(false)
			local id = "u" .. me.p.UserId
			expect(root.drawn[id] and root.drawn[id].kind).toBe("wind")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
