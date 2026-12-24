-- Two are bigger than one: whose noses touch, who gets a light for it, and that one cannot live on it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules, Lands = t.Shared("Mount", "Config"), t.Content("Big"), t.Content("Lands")

	local function game(count: number)
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local g = { h = h, Big = h:System("Big"), Mount = h:System("Mount"), p = {}, told = {} }
		for index = 1, count do
			g.p[index] = h:Join()
			g.Mount:Put(g.p[index], 2000 + index * 200, 0, 0, "spec", 0)
		end
		h.kernel.Bus:Subscribe("Mount.Nosed", function(player, what)
			table.insert(g.told, player.UserId .. " " .. what.other .. " " .. tostring(what.light))
		end)
		-- a stands at x, 0 and looks along +x; b stands `apart` before it and looks back
		function g.face(a, b, apart: number, x: number?)
			g.Mount:Put(a, x or 0, 0, 0, "spec", -math.pi / 2)
			g.Mount:Put(b, (x or 0) + apart, 0, 0, "spec", math.pi / 2)
			h:Advance(1.1)
		end
		return g
	end

	describe("Noses", function()
		it("two that look at each other: a kiss, and a light for both, for ninety seconds", function()
			local g = game(2)
			local a, b = g.p[1], g.p[2]
			g.face(a, b, 9) -- two kittens: too far
			expect(g.told).toEqual({})
			g.face(a, b, 4)
			expect(#g.told).toBe(2)
			table.sort(g.told)
			expect(g.told[1]).toBe(a.UserId .. " u" .. b.UserId .. " true")
			expect(g.Big:Free(a)).toBe(2)
			expect(g.Big:Free(b)).toBe(2)
			local seen = g.h:LastEvent(b, "Mount.Noses").payload
			expect(seen.lights).toEqual({ true, true })
			g.h:Advance(5) -- they stay: one kiss
			expect(#g.told).toBe(2)
			g.face(a, b, 40)
			g.face(a, b, 4) -- and come again: a kiss, no light
			expect(#g.told).toBe(4)
			expect(string.match(g.told[3], "%a+$")).toBe("false")
			g.h:Advance(Rules.BACK)
			expect(g.Big:Free(a)).toBe(1)
			g.face(a, b, 40)
			g.h:Advance(Lands.DAY)
			g.face(a, b, 4)
			expect(g.Big:Free(a)).toBe(2)
		end)

		it("not with her back to it, not on the way, not on her feet, not in somebody's hands", function()
			local g = game(2)
			local a, b, h, Mount = g.p[1], g.p[2], g.h, g.Mount
			Mount:Put(a, 0, 0, 0, "spec", -math.pi / 2)
			Mount:Put(b, 4, 0, 0, "spec", -math.pi / 2) -- a sniffs at the tail of b
			h:Advance(1)
			expect(#g.told).toBe(0)
			g.face(a, b, 40)
			for step = 1, 20 do -- past each other
				h:Invoke(a, "Mount.Walk", { x = step * 2, y = 0, z = 0, r = -math.pi / 2 })
				h:Invoke(b, "Mount.Walk", { x = 40 - step * 2, y = 0, z = 0, r = math.pi / 2 })
				h:Advance(0.2)
			end
			expect(#g.told).toBe(0)
			h:Advance(3)
			Mount:Foot(a, true)
			g.face(a, b, 4)
			expect(#g.told).toBe(0)
			Mount:Foot(a, false)
			Mount:Take(b, "ring")
			h:Advance(1)
			expect(#g.told).toBe(0)
			Mount:Give(b, "ring")
			h:Advance(1)
			expect(#g.told).toBe(2)
		end)

		it("a hill bends down to a kitten, and nobody has more than two such lights", function()
			local g = game(4)
			local a, h = g.p[1], g.h
			function g.Big:Pool()
				return 12
			end
			h:Call(a, "Big.Size", { key = g.Mount:Lead(a), size = 3 })
			local free = g.Big:Free(a)
			for index = 2, 4 do
				g.face(a, g.p[index], 50)
				g.Mount:Put(g.p[index], 3000, 0, index * 300, "spec", 0)
				h:Advance(1)
			end
			expect(#g.told).toBe(6)
			expect(g.Big:Free(a)).toBe(free + Config.NOSES.most)
			expect(g.Big:Free(g.p[4])).toBe(13) -- the third one still gets its own
			h:Leave(g.p[4])
			h:Advance(2)
			expect(t.warnings).toEqual({})
		end)

		it("a rider of the land does it as well", function()
			local g = game(1)
			local a = g.p[1]
			g.Mount:RegisterNoses("spec", function(x, z, reach)
				return if x * x + z * z < reach * reach then { { id = "mo", x = 4, z = 0, tall = 2 } } else {}
			end)
			g.Mount:Put(a, 0, 0, 0, "spec", -math.pi / 2)
			g.h:Advance(1.1)
			expect(g.told).toEqual({ a.UserId .. " mo true" })
			expect(g.h:LastEvent(a, "Mount.Noses").payload.rider).toBe("mo")
			expect(g.Big:Free(a)).toBe(2)
		end)
	end)

	it("the client: both lean over, hearts fly up, and a light comes to me", function()
		local g = game(2)
		local c = t.ClientHarness.new(g.h, g.p[1])
		c:Advance(0.5)
		local kissed = {}
		c.kernel:_cue("Mount.Nosed"):Connect(function(user, other, at)
			table.insert(kissed, { user, other, at })
		end)
		g.face(g.p[1], g.p[2], 4)
		local least, most = 0, 0
		local Mount = c.kernel:Get("Mount")
		for _ = 1, 20 do
			c:Advance(0.1)
			local x = Mount:Body().place.Position.X -- her feet stand at 0, the friend at 4
			least, most = math.min(least, x), math.max(most, x)
		end
		expect(#kissed).toBe(1)
		expect(least > -0.05 and most > 0.15 and most < 1).toBe(true)
		expect(c.kernel:Get("Big"):Free()).toBe(2)
		c:Advance(1)
		expect(c:Problems()).toEqual({})
	end)
end
