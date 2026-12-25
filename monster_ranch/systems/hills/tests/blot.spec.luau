-- Blot's Hollow on a true client: her paws draw, it gets up, a picture gets its colours, and the last one comes out with her.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Hollow = t.Shared("Hills", "Config"), t.Shared("Hills", "Hollow")
	local Sketch = t.Shared("Hills", "Sketch")
	local Vector3 = t.Roblox.Vector3
	local start = require("./Whole")(t).start

	describe("Blot's Hollow", function()
		it(
			"lets her draw, gives a picture its colours, and the last drawing goes home with her until it gets wet",
			function()
				local row = Config.ByKey.g_toon_3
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
				local function to(x, z)
					local at = Hollow.frame(row) * Vector3.new(x, Sketch.height(x, z), z)
					w.Mount:Put(me.p, at.X, at.Y, at.Z, "test")
					c:Advance(0.15)
				end
				local function round(x, z, r)
					to(Sketch.PUDDLE.x, Sketch.PUDDLE.z)
					for i = 0, math.ceil(2 * math.pi * r / 2) + 1 do
						local a = i * 2 / r
						to(x + math.cos(a) * r, z + math.sin(a) * r)
					end
					c:Advance(2.5)
				end
				round(0, 4, 3.4)
				round(0, -4, 7)
				expect(c:Store("profile.Hills.art.w1")).toBe("chick") -- the first one lives in the first picture now, for good
				-- She glides from point to point here, so a line may close once more than it was meant to.
				expect(c:Store("profile.Hills.hung") >= 1).toBe(true)
				local out = Hollow.frame(row) * Vector3.new(0, 0, Hollow.WIDE - 2)
				w.Mount:Put(me.p, out.X, out.Y, out.Z, "test")
				c:Advance(3)
				if c:Store("session.Hills.hollow") then
					local frame, there = Hollow.frame(row), w.Mount:Where(me.p)
					local Mount = c.kernel:Get("Mount")
					local mine = frame:PointToObjectSpace(Mount:Place().Position)
					local his = frame:PointToObjectSpace(Vector3.new(there.x, there.y, there.z))
					error(
						string.format(
							"still inside: I stand at %.0f %.0f %.0f, for the server at %.0f %.0f %.0f, busy %s, %s",
							mine.X,
							mine.Y,
							mine.Z,
							his.X,
							his.Y,
							his.Z,
							tostring(Mount:Busy()),
							string.sub(table.concat(c:Problems(), " | "), 1, 400)
						)
					)
				end
				local id = "u" .. me.p.UserId
				local kind = root.drawn[id] and root.drawn[id].kind
				expect(table.find(Sketch.KINDS, kind) ~= nil).toBe(true)
				expect(c:Store("global.Hills.drawn." .. id .. ".kind")).toBe(kind)
				c:Advance(2)
				local Land, deep = w.h:System("Land"), nil
				for x = -320, 320, 8 do
					for z = -320, 320, 8 do
						local low = Land:Height(row.x + x, row.z + z) - Land:Water(row.x + x, row.z + z)
						if low < -8 and (not deep or low < deep.low) then
							deep = { x = row.x + x, z = row.z + z, low = low }
						end
					end
				end
				w.Mount:Put(me.p, deep.x, Land:Water(deep.x, deep.z), deep.z, "test") -- into the water: she swims
				c:Advance(4)
				if root.drawn[id] then
					local at = w.Mount:Where(me.p)
					error(string.format("still dry: %.1f over a floor at %.1f", at.y, deep.low))
				end
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
