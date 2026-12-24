-- Out in the land with something from the line: who comes, who does not, and that nothing is lost for nothing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Uses = t.Server("Work", "Uses")

	local function world(line, rows)
		local w =
			{ now = 100, global = { out = {} }, line = line, rows = rows, follows = {}, p = { UserId = 7 } }
		local ctx = {}
		function ctx.Exact()
			return w.now
		end
		function ctx.Global()
			return w.global
		end
		function ctx.DirtyGlobal() end
		function ctx.Players()
			return { w.p }
		end
		local Wild = {}
		function Wild.Near(_, x, z, reach)
			local list = {}
			for _, row in w.rows do
				if math.sqrt((row.x - x) ^ 2 + (row.z - z) ^ 2) < reach then
					table.insert(list, row)
				end
			end
			return list
		end
		function Wild.Follow(_, key, _, seconds)
			table.insert(w.follows, key .. " " .. seconds)
		end
		w.uses = Uses.new(ctx, {
			Mount = {
				Where = function()
					return { x = 0, z = 0 }
				end,
				Lend = function(_, _, move)
					w.lent = move.act
				end,
			},
			Wild = function()
				return Wild
			end,
			Use = function(_, id)
				if (w.line[id] or 0) < 1 then
					return false
				end
				w.line[id] -= 1
				return true
			end,
			Tall = function(size)
				return ({ 2, 8, 26, 96 })[size + 1]
			end,
			Wide = function()
				return 8
			end,
		})
		return w
	end
	local function one(key, x, more)
		local row = { key = key, x = x, z = 0, size = 1 }
		for name, value in more or {} do
			row[name] = value
		end
		return row
	end

	describe("Work, uses", function()
		it("a herd walks after the buns; nobody near and the tray is kept", function()
			local w = world({ buns = 2 }, {})
			expect((w.uses:Do(w.p, "buns"))).toBe(false)
			expect(w.line.buns).toBe(2)
			w.rows = {
				one("a", 5),
				one("b", 30, { way = "footprint" }),
				one("c", 40),
				one("d", 50, { held = true }),
			}
			local ok, news = w.uses:Do(w.p, "buns")
			expect({ ok, news.n }).toEqual({ true, 2 }) -- whoever came with a way or is in somebody's hands stays
			expect(w.follows).toEqual({ "a 60", "c 60" })
			expect((w.uses:Do(w.p, "buns"))).toBe(false) -- one tray at a time
			expect(w.line.buns).toBe(1)
			w.now += 61
			w.uses:Step()
			expect(w.global.out.u7).toBeNil()
		end)

		it("the flower brings one after another, each once, no hills", function()
			local w = world({ flower = 1 }, { one("hill", 3, { size = 3 }), one("a", 5), one("b", 30) })
			expect((w.uses:Do(w.p, "flower"))).toBe(true)
			expect((w.uses:Do(w.p, "flower"))).toBe(false)
			for _ = 1, 30 do
				w.uses:Step()
				w.now += 1
			end
			expect(w.follows).toEqual({ "a 25", "b 25" })
			w.now += 600
			w.uses:Step()
			expect(w.global.out.u7).toBeNil()
		end)

		it("leaves carry her once each, as foil glides, and not twice at a time", function()
			local w = world({ leaves = 2 }, {})
			expect((w.uses:Do(w.p, "leaves"))).toBe(true)
			expect({ w.lent, w.line.leaves, w.global.out.u7.id }).toEqual({ "glide", 1, "leaves" })
			expect((w.uses:Do(w.p, "leaves"))).toBe(false)
			w.now += 15
			w.uses:Step()
			expect((w.uses:Do(w.p, "leaves"))).toBe(true)
			w.now += 15
			w.uses:Step()
			expect((w.uses:Do(w.p, "leaves"))).toBe(false)
		end)

		it("a biscuit is given from the hand, to somebody who is there", function()
			local w = world({ biscuit = 1 }, { one("a", 60), one("b", 14) })
			expect((w.uses:Do(w.p, "biscuit", "a"))).toBe(false)
			expect((w.uses:Do(w.p, "biscuit", "nobody"))).toBe(false)
			expect((w.uses:Do(w.p, "biscuit"))).toBe(false)
			expect(w.line.biscuit).toBe(1)
			expect((w.uses:Do(w.p, "biscuit", "b"))).toBe(true)
			expect({ w.line.biscuit, w.follows[1] }).toEqual({ 0, "b 60" })
			expect((w.uses:Do(w.p, "biscuit", "b"))).toBe(false)
		end)
	end)
end
