-- The body is the reach; a thing answers as far as it is big; and nobody casts from where she is not.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")
	local Rows, Natures, Rules =
		t.Content("Powers"), t.Shared("Powers", "Natures"), t.Shared("Powers", "Rules")

	-- Lamps every 15 studs to the north, two at the side, one far off.
	local function street()
		local things = {}
		for i = 1, 6 do
			table.insert(things, { "t_toon_" .. i, "toon/lantern", 0, -15 * i, 0 })
		end
		table.insert(things, { "t_toon_7", "toon/lantern", 60, 0, 0 })
		table.insert(things, { "t_toon_8", "toon/lantern", -60, 30, 0 })
		table.insert(things, { "t_toon_9", "toon/lantern", 500, 400, 0 })
		return things
	end

	describe("Powers", function()
		it("reaches one thing, a line, a ring, the land: by the size of the body", function()
			local w = World.new(t, { things = street() })
			local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0 })
			for size, keys in
				{
					[0] = { "t_toon_1" },
					[1] = { "t_toon_1", "t_toon_2", "t_toon_3", "t_toon_4", "t_toon_5", "t_toon_6" },
					[2] = {
						"t_toon_1",
						"t_toon_2",
						"t_toon_3",
						"t_toon_4",
						"t_toon_5",
						"t_toon_6",
						"t_toon_7",
						"t_toon_8",
					},
				}
			do
				w.riders[p].size = size
				w.casts = {}
				w:Cast(p, 0, -100)
				local got = table.clone(w.casts[1].keys)
				table.sort(got)
				expect(got).toEqual(keys)
				expect(w.casts[1].power).toBe("bolt")
				w.h:Advance(60)
			end
			w.riders[p].size, w.casts = 3, {}
			w:Cast(p, 0, -100)
			expect(#w.casts[1].keys).toBe(9)
			expect(w.remembered.power).toBe(p)
		end)

		it("rests for eight seconds, and says no when somebody has her", function()
			local w = World.new(t, { things = street() })
			local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0 })
			local ready = w:Cast(p, 0, -15).ready
			expect(ready > 0).toBe(true)
			w.h:Advance(0.2)
			expect(w.h:Client(p).session.Powers.ready).toBe(ready) -- the button has to know
			w.h:Advance(2)
			expect(w.h:Reject(p, "Powers.Cast", { x = 0, z = -15 })).toBe("It has to catch its breath.")
			w.h:Advance(Rows.REST)
			w.riders[p].busy = "ring"
			expect(w.h:Reject(p, "Powers.Cast", { x = 0, z = -15 })).toBe("Not now.")
			w.riders[p].busy = nil
			w.h:Advance(2)
			w.h:System("Powers"):RegisterRule("Home", function(_, x)
				return x > 10
			end)
			expect(w.h:Reject(p, "Powers.Cast", { x = 0, z = -15 })).toBe("Not here.")
		end)

		it("casts from where she is: a forged aim or key reaches nothing far away", function()
			local w = World.new(t, { things = street() })
			local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0 })
			w:Cast(p, 500, 400, "t_toon_9")
			local cast = w.casts[1]
			expect(cast.x).toBe(0)
			expect((cast.tx ^ 2 + cast.tz ^ 2) ^ 0.5 <= 22).toBe(true)
			expect(table.find(cast.keys, "t_toon_9")).toBeNil()
		end)

		it("hangs in the air for a while, tells who is near, and leaves nothing behind", function()
			local w = World.new(t, { things = street() })
			local p = w:Join({ line = "mochibun", size = 2, x = 0, z = 0 })
			local near = w:Join({ line = "staticat", size = 0, x = 100, z = 0 })
			local far = w:Join({ line = "staticat", size = 0, x = 1800, z = 0 })
			w:Cast(p, 0, -10)
			expect(w.h:LastEvent(near, "Powers.Cast").payload.power).toBe("cloud")
			expect(w.h:LastEvent(far, "Powers.Cast")).toBeNil()
			local airs = w.h:Client(near).global.Powers.airs
			local _, air = next(airs)
			expect(air.size).toBe(2)
			local _, _, slow = Rules.air(airs, 10, 10, air.till - 1)
			expect(slow).toBe(1)
			expect(select(3, Rules.air(airs, 400, 10, air.till - 1))).toBe(0)
			w.h:Advance(25)
			expect(next(w.h:Client(near).global.Powers.airs)).toBeNil()
		end)

		it("a hill's comet turns the sky golden, but never wipes away a weather somebody has made", function()
			for _, busy in { false, true } do
				local w = World.new(t, {
					Clouds = {
						Busy = function()
							return if busy then 1 else nil
						end,
					},
				})
				w:Cast(w:Join({ line = "cometkit", size = 3, x = 0, z = 0 }), 0, 0)
				expect(w.coat).toBe(if busy then "clear" else "golden")
			end
		end)
		it("never hangs up more than sixteen, whatever people do", function()
			local w = World.new(t, {})
			local all = {}
			for i = 1, 20 do
				all[i] = w:Join({ line = "mochibun", size = 3, x = i, z = 0 })
			end
			for _, p in all do
				w:Cast(p, 0, 0)
			end
			local n = 0
			for _ in w.h:Client(all[1]).global.Powers.airs do
				n += 1
			end
			expect(n).toBe(16)
		end)

		it("knows the nature of every thing of the toon kit that has one", function()
			expect(Natures.of("toon/decor_gong")).toBe("bell")
			expect(Natures.of("toon/sunflower")).toBe("flower")
			expect(Natures.of("toon/mill")).toBe("mill")
			expect(Natures.of("toon/bale")).toBe("thing")
			for nature, row in Natures.GIVES do
				for power, gives in row do
					assert(Rows.ById[power] and Rows.ById[gives], nature)
				end
			end
		end)
	end)
end
