-- Boo: only from behind, only as a kitten that grows, and only so often for stars.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Boo = t.Shared("Tasks", "Boo")

	-- One wild horse at 0, 0 that looks north (r = 0) and grazes; more of them by hand.
	local function world(lights)
		local w = World.make()
		local wild = { rows = {}, told = {} }
		for n = 1, 14 do
			wild.rows[n] = {
				key = "w_" .. n,
				id = n,
				x = n * 200 - 200,
				z = 0,
				r = 0,
				size = 1,
				studs = 8,
				act = "graze",
			}
		end
		function wild:Near(x, z, reach)
			local list = {}
			for _, row in wild.rows do
				if (row.x - x) ^ 2 + (row.z - z) ^ 2 < reach * reach then
					table.insert(list, row)
				end
			end
			return list
		end
		function wild:Tell(key, act)
			table.insert(wild.told, key .. " " .. act)
		end
		w.stubs.Wild = wild
		w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
		return w, wild, w:Join(lights)
	end

	describe("Boo", function()
		it("startles from behind, pays, and the same one only once a day", function()
			local w, wild, p = world(3)
			w:Go(p, 0, 12) -- behind it: it looks to -z
			w:Size(p, 1) -- no bigger than itself
			expect(wild.told).toEqual({})
			w:Size(p, 0)
			w:Size(p, 2)
			expect(wild.told[1]).toBe("w_1 " .. Boo.start(1))
			expect(w.h:LastEvent(p, "Tasks.Boo").payload.stars).toBe(20)
			expect({ w.paid.star, w.paid.treat }).toEqual({ 20, 1 })
			w.h:Advance(2)
			expect(wild.told[2]).toBe("w_1 giggle")
			w:Size(p, 0)
			w:Size(p, 2)
			expect(w.paid.star).toBe(20)
		end)

		it("does nothing to somebody who looks, or who is far", function()
			local w, wild, p = world(3)
			w:Go(p, 0, -12)
			w:Size(p, 2)
			w:Size(p, 0)
			wild.rows[1].act = "look"
			w:Go(p, 0, 12)
			w:Size(p, 2)
			w:Size(p, 0)
			wild.rows[1].act = "graze"
			w:Go(p, 0, 45)
			w:Size(p, 2)
			expect(wild.told).toEqual({})
		end)

		it("is only fun after so many a day; two sizes up count double", function()
			local w, wild, p = world(3)
			for n = 1, 14 do
				wild.rows[n].size = 0
				w:Go(p, n * 200 - 200, 12)
				w:Size(p, 2)
				w:Size(p, 0)
			end
			expect(w.paid.star).toBe(Boo.TWICE * 40)
		end)
	end)
end
