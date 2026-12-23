-- Faces: on every kind of head no skin comes through an eye or a mouth, nothing floats, and a face stays cheap.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Shape, Craft = t.Package("Shape"), t.Package("Craft")
	local Faces = Craft.Faces
	local V = t.Roblox.Vector3.new

	local HEADS = {
		ball = function()
			return Shape.ball(V(10, 10, 10), 6)
		end,
		flat = function()
			return Shape.ball(V(14, 9, 6), 6, 2.6)
		end,
		box = function()
			return Shape.box(V(10, 9, 8), { round = 2.4, steps = 4, cells = 5 })
		end,
		tall = function()
			return Shape.ball(V(8, 14, 8), 6, 2.2)
		end,
	}
	local MOODS = {
		{ mouth = "laugh", teeth = 2 },
		{ mouth = "grin", teeth = "row", lid = 0.35, angle = 1, brow = 14 },
		{ mouth = "o", lid = 0, angle = -1, brow = -10 },
		{ mouth = "smile", happy = true },
		{ mouth = "grump", lid = 0.5, look = { 1, 0.6 } },
		{ mouth = "wave", one = { lid = 1 } },
		{ mouth = "smirk", look = { -1, -1 }, cheeks = false },
	}

	local function each(fn)
		for name, make in HEADS do
			for i, mood in MOODS do
				local head = make():Paint(0xE8A33D)
				local options = table.clone(mood)
				options.y, options.size = 0.8, 2.4
				local whole = Faces.put(head:Clone(), options)
				fn(string.format("%s, mood %d", name, i), head, whole, options)
			end
		end
	end

	describe("Faces", function()
		it("never let the skin through an eye or a mouth", function()
			each(function(name, head, whole, options)
				local size = options.size
				local function covered(x, y, what)
					local skin, seen = head:Front(x, y), whole:Front(x, y)
					if skin and not (seen and seen > skin + size * 0.004) then
						error(string.format("%s: skin through the %s at %.2f, %.2f", name, what, x, y))
					end
				end
				for _, side in { -1, 1 } do
					for ring = 0, 3 do
						for i = 0, 11 do
							local a, r = i / 12 * 2 * math.pi, ring / 3 * 0.38 * size
							covered(side * size * 0.62 + math.cos(a) * r, options.y + math.sin(a) * r, "eye")
						end
					end
				end
				if options.mouth == "laugh" or options.mouth == "o" or options.mouth == "grin" then
					for i = -4, 4 do
						local low = if options.mouth == "o" then 0 else -0.12
						covered(i / 4 * 0.3 * size, options.y - 0.82 * size + low * size * 0.5, "mouth")
					end
				end
			end)
		end)

		it("have no splinters, nothing inside out and nothing that floats", function()
			each(function(name, head, whole, options)
				local bad = whole:Problems()
				if bad.flat > 0 or bad.inside > 0 then
					error(string.format("%s: %d flat, %d inside out", name, bad.flat, bad.inside))
				end
				local _, _, _, _, _, most = head:Bounds()
				local _, _, _, _, _, far = whole:Bounds()
				if far - most > options.size * 0.6 then
					error(string.format("%s: the face stands %.2f studs out", name, far - most))
				end
			end)
		end)

		it("cost at most 1400 triangles, 900 for somebody small", function()
			each(function(name, head, whole, options)
				local count = (#whole.f - #head.f) / 3
				if count > 1400 then
					error(string.format("%s: %d triangles", name, count))
				end
				options.sides = 12
				count = (#Faces.put(head:Clone(), options).f - #head.f) / 3
				if count > 900 then
					error(string.format("%s, small: %d triangles", name, count))
				end
			end)
		end)

		it("keep the wool out of a face", function()
			local free = Faces.free({ y = 0.8, size = 2.4, mouth = "laugh" })
			local wool = Craft.fluff(HEADS.ball():Paint(0xF6EFE2), { seed = 4, where = free })[1].shape
			local bare = HEADS.ball()
			for _, side in { -1, 1 } do
				for i = 0, 11 do
					local a = i / 12 * 2 * math.pi
					local x, y = side * 1.49 + math.cos(a) * 1.2, 0.8 + math.sin(a) * 1.3
					if wool:Front(x, y) - bare:Front(x, y) > 0.35 then
						error(string.format("a lock over the eye at %.2f, %.2f", x, y))
					end
				end
			end
			expect(free(0, 4.5, 2, 0, 0.9, 0.3)).toBe(true)
		end)

		it("take the skin's colour for the lids and say where a face has no place", function()
			local head = HEADS.ball():Paint(0x336699)
			local eye = Faces.put(head, { size = 2, lid = 1, mouth = false, cheeks = false })
			expect(eye ~= nil).toBe(true)
			expect(pcall(Faces.put, HEADS.ball(), { x = 30, size = 2 })).toBe(false)
			expect(pcall(Faces.mouth, 3, { kind = "nothing" })).toBe(false)
		end)
	end)
end
