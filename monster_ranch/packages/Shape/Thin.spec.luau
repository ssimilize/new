-- Thin: fewer triangles, the same form, the same paint, still closed.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Shape = t.Package("Shape")
	local Thin = t.Package("Shape.Thin")
	local V = t.Roblox.Vector3.new

	local function sound(shape: any)
		local bad = shape:Problems()
		expect(bad.flat).toBe(0)
		expect(bad.open).toBe(0)
		expect(bad.twice).toBe(0)
		expect(bad.inside).toBe(0)
	end

	describe("Thin", function()
		it("leaves a ball a ball", function()
			local ball = Shape.ball(20, 12)
			local before, volume = ball:Stats().triangles, ball:Volume()
			Thin.Shape(ball, 0.15)
			expect(ball:Stats().triangles < before * 0.6).toBe(true)
			expect(math.abs(ball:Volume() / volume - 1) < 0.03).toBe(true)
			for n = 1, #ball.x do
				local far = math.sqrt(ball.x[n] ^ 2 + ball.y[n] ^ 2 + ball.z[n] ^ 2)
				expect(math.abs(far - 10) < 0.3).toBe(true)
			end
			sound(ball)
		end)

		it("keeps the edge between two colours, and no third one appears", function()
			local ball = Shape.ball(V(20, 14, 20), 12)
			ball:Split(function(_, y)
				return y - 1.5
			end, 0xFF0000, 0x0000FF)
			local before = ball:Stats().triangles
			Thin.Shape(ball, 0.15)
			expect(ball:Stats().triangles < before * 0.7).toBe(true)
			for i = 1, #ball.f do
				local colour, y = ball.c[i], ball.y[ball.f[i]]
				expect(colour == 0xFF0000 or colour == 0x0000FF).toBe(true)
				expect(if colour == 0xFF0000 then y > 1.3 else y < 1.7).toBe(true)
			end
			sound(ball)
		end)

		it("keeps corners and needs next to nothing for a flat side", function()
			local box = Shape.box(V(20, 10, 14), { round = 0, cells = 6 })
			Thin.Shape(box, 0.1)
			expect(box:Stats().triangles).toBe(12)
			expect(math.abs(box:Volume() - 2800) < 0.01).toBe(true)
			sound(box)
		end)

		it("gives a thin board back whole, and drops a crumb", function()
			local shape = Shape.ball(20, 8)
			shape:Add(Shape.box(V(12, 0.5, 8), { round = 0.2, steps = 2 }), 0, 20, 0)
			shape:Add(Shape.ball(0.6, 3), 0, 14, 0)
			local before = shape:Stats().triangles
			Thin.Shape(shape, 0.6, { colour = 48, turn = 50 })
			expect(shape:Stats().triangles < before * 0.4).toBe(true)
			local top, crumb = -math.huge, false
			for n = 1, #shape.x do
				top = math.max(top, shape.y[n])
				crumb = crumb or math.abs(shape.y[n] - 14) < 1
			end
			expect(top > 19.9).toBe(true) -- the board
			expect(crumb).toBe(false)
			sound(shape)
		end)

		it("does not close or widen what is open", function()
			local pipe = Shape.lathe({ { 6, 0 }, { 6, 4 }, { 6, 8 }, { 6, 12 } }, { sides = 24, open = true })
			local ax, ay, az, bx, by, bz = pipe:Bounds()
			Thin.Shape(pipe, 0.1)
			local cx, cy, cz, dx, dy, dz = pipe:Bounds()
			expect(math.max(math.abs(ax - cx), math.abs(ay - cy), math.abs(az - cz)) < 0.15).toBe(true)
			expect(math.max(math.abs(bx - dx), math.abs(by - dy), math.abs(bz - dz)) < 0.15).toBe(true)
			expect(pipe:Stats().triangles <= 48).toBe(true)
		end)
	end)
end
