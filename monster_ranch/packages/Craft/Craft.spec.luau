-- Craft: every craft dresses every simple shape in sound pieces, and says no when a recipe breaks the rules.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Shape, Craft, Recipes = t.Package("Shape"), t.Package("Craft"), t.Package("Craft.Recipes")
	local V = t.Roblox.Vector3.new

	local WORLDS = {
		toon = "SmoothPlastic",
		jelly = "SmoothPlastic",
		clay = "Plaster",
		plush = "Snow",
		foil = "Foil",
		painted = "SmoothPlastic",
		film = "SmoothPlastic",
		fluff = "Snow",
		moon = "Limestone",
	}
	local SHAPES = {
		ball = function()
			return Shape.ball(V(5, 4, 5), 5):Paint(0xE8607A)
		end,
		box = function()
			return Shape.box(V(5, 3, 4), { round = 0.5, steps = 2 }):Paint(0x5AA9E6)
		end,
		ring = function()
			local points = {}
			for i = 1, 10 do
				local a = i / 10 * math.pi * 2
				points[i] = V(math.cos(a) * 5, math.sin(a) * 5, 0)
			end
			return Shape.tube(points, 0.9, { closed = true, sides = 8 }):Paint(0xF2B84B)
		end,
	}

	local function compute(make): any
		return Recipes.compute({
			name = "toon/test",
			world = "toon",
			make = make,
			landmark = false,
			order = 1,
		})
	end

	describe("Craft", function()
		it(
			"dresses simple shapes in all nine materials, without a splinter, inside the triangle limit",
			function()
				for world, material in WORLDS do
					for name, make in SHAPES do
						local pieces = Craft[world](make(), { seed = 3 })
						expect(pieces[1].material).toBe(material)
						local triangles = 0
						for _, piece in pieces do
							local bad = piece.shape:Problems()
							if bad.flat > 0 or bad.inside > 0 then
								error(
									string.format(
										"%s on a %s: %d flat, %d inside out",
										world,
										name,
										bad.flat,
										bad.inside
									)
								)
							end
							triangles += piece.shape:Stats().triangles
						end
						if triangles > Recipes.TRIANGLES then
							error(
								string.format(
									"%s on a %s: %d triangles with the default options",
									world,
									name,
									triangles
								)
							)
						end
					end
				end
			end
		)

		it("gives no ink to what is transparent, and glows only in Neon", function()
			for world in WORLDS do
				for _, piece in Craft[world](SHAPES.ball(), { bulbs = if world == "foil" then 0.05 else nil }) do
					if piece.transparency > 0 then
						for _, owner in piece.shape.o do
							expect(owner ~= -1).toBe(true)
						end
					end
					if piece.light or piece.blink then
						expect(piece.material).toBe("Neon")
					end
				end
			end
		end)

		it("joins pieces that look the same, and no others", function()
			local function one(material, more)
				return { Craft.piece(Shape.ball(2, 2), material, more) }
			end
			local joined = Craft.pieces(
				one("Foil"),
				one("Neon", { light = true }),
				one("Foil"),
				one("Foil", { transparency = 0.5 })
			)
			expect(#joined).toBe(3)
			expect(joined[1].shape:Stats().triangles).toBe(160)
		end)

		it("makes details that are sound and not in the plain version", function()
			local D = Craft.Details
			local all = {
				button = D.button(1, 0xFF0000, 0xFFFFFF),
				knot = D.knot(1, 0xFF0000),
				drip = D.drip(2, 0.3, 0xFF0000, 1),
				lock = D.lock(1, 0.6, 0x808080, 0xFFFFFF),
				puff = D.puff(1, 0x808080, 0xFFFFFF),
				crystal = D.crystal(3, 1, 0x88CCFF, 2),
				eye = D.eye(1, {}),
				smile = D.smile(1, {}),
				glove = D.glove(1, {}),
				stitches = D.stitches(Shape.ball(6, 5), function(x)
					return x
				end, { spacing = 0.8, length = 0.6, width = 0.15, colour = 0xFFFFFF }),
			}
			for i, lamps in D.bulbs({ { 0, 0, 0 }, { 1, 0, 0 }, { 2, 0, 0 }, { 3, 0, 0 } }, 0.3) do
				all["bulbs " .. i] = lamps
			end
			for name, shape in all do
				local bad = shape:Problems()
				if #shape.f == 0 or bad.flat > 0 or bad.inside > 0 then
					error(
						string.format(
							"%s: %d corners, %d flat, %d inside out",
							name,
							#shape.f,
							bad.flat,
							bad.inside
						)
					)
				end
				if next(shape:Fit()) ~= nil then
					error(name .. " has a plain part")
				end
			end
		end)
	end)

	describe("What must stay free", function()
		it("stays free of the fur of its neighbours", function()
			local Shape = t.Package("Shape")
			local function free(x: number, y: number, z: number): boolean
				return not (z > 0 and x * x + y * y < 4)
			end
			local ball = Shape.ball(10, 8):Paint(0xFFFFFF)
			local bare = #ball.x
			local fur = Craft.fluff(ball, { locks = 400, where = free })[1].shape
			local locks = 0
			for n = bare + 1, #fur.x do
				locks += 1
				-- A lock is as wide as it is: its middle stays out, its edge may touch.
				if not free(fur.x[n] * 1.35, fur.y[n] * 1.35, fur.z[n]) then
					error(string.format("a lock at %.1f %.1f", fur.x[n], fur.y[n]))
				end
			end
			expect(locks > 400).toBe(true)
		end)
	end)

	describe("Recipes", function()
		it("say what is wrong: too many triangles, inside out, nothing at all", function()
			local good = compute(function(make)
				return make.Craft.toon(make.Shape.ball(4, 4), {})
			end)
			expect(Recipes.judge(good)).toEqual({})
			local heavy = compute(function(make)
				return { make.Craft.piece(make.Shape.ball(4, 12), "SmoothPlastic") }
			end)
			expect(#Recipes.judge(heavy)).toBe(1)
			local turned = compute(function(make)
				local ball = make.Shape.ball(4, 4)
				ball.x, ball.y = ball.y, ball.x -- a mirror without turning the triangles
				return { make.Craft.piece(ball, "SmoothPlastic") }
			end)
			expect(#Recipes.judge(turned)).toBeAtLeast(1)
			local ok = pcall(compute, function()
				return {}
			end)
			local empty = ok and compute(function()
				return {}
			end)
			expect(not ok or #Recipes.judge(empty) > 0).toBe(true)
		end)

		it("keep the plain version small and where the thing is", function()
			local result = compute(function(make)
				local row = make.Shape.new()
				for i = 1, 30 do
					row:Add(make.Shape.ball(1 + i * 0.05, 3), i * 2, 0, 0)
				end
				return make.Craft.toon(row, { strokes = 0, shine = false })
			end)
			expect(#result.plain).toBeAtMost(Recipes.PLAIN)
			expect(#result.plain).toBeGreaterThan(3)
		end)

		it("show no wall where an arch will stand, unless there is nothing else", function()
			local function arch(feet: boolean): any
				return compute(function(make)
					local bow = make.Shape.new()
					local owner, rows = bow:Part("box"), {}
					for k = 0, 16 do
						local a = math.pi * k / 16
						local x, y = math.cos(a), math.sin(a)
						rows[k] = {
							bow:Vertex(x * 17, y * 17, 0.8),
							bow:Vertex(x * 13, y * 13, 0.8),
							bow:Vertex(x * 13, y * 13, -0.8),
							bow:Vertex(x * 17, y * 17, -0.8),
						}
					end
					for k = 1, 16 do
						local low, high = rows[k - 1], rows[k]
						for i = 1, 4 do
							local n = i % 4 + 1
							bow:Quad(low[i], high[i], high[n], low[n], 0xF05050, 0.5, owner)
						end
					end
					if feet then
						bow:Add(make.Shape.ball(3, 6):Paint(0xFFFFFF), 15, 1, 0)
						bow:Add(make.Shape.ball(3, 6):Paint(0xFFFFFF), -15, 1, 0)
					end
					return { make.Craft.piece(bow, "SmoothPlastic") }
				end)
			end
			local gate = arch(true)
			expect(#gate.plain).toBe(2)
			expect(gate.plain[1].kind).toBe("ball")
			expect(#arch(false).plain).toBe(1)
		end)
	end)
end
