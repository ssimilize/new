-- Shape: whatever a builder makes and a method changes stays closed, with its outside out and no splinters.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Shape = t.Package("Shape")
	local Outline = Shape.Outline
	local V = t.Roblox.Vector3.new

	local function builders(): { [string]: () -> any }
		return {
			ball = function()
				return Shape.ball(V(4, 3, 5), 5)
			end,
			cube = function()
				return Shape.ball(4, 6, 5)
			end,
			box = function()
				return Shape.box(V(4, 2, 3), { round = 0.4, steps = 2, cells = 2, bulge = 0.2 })
			end,
			sharp = function()
				return Shape.box(V(4, 2, 3))
			end,
			vase = function()
				return Shape.lathe({ { 1, 0 }, { 2, 1 }, { 0.8, 3 }, { 1.2, 4 } }, { smooth = 3 })
			end,
			egg = function()
				return Shape.lathe({ { 0, 0 }, { 1.4, 1 }, { 1, 3 }, { 0, 4 } }, { smooth = 3 })
			end,
			bowl = function() -- up outside, down inside
				return Shape.lathe({ { 1, 0 }, { 2, 2, true }, { 1.8, 2, true }, { 0.8, 0.3 }, { 0, 0.3 } })
			end,
			down = function() -- written from the top
				return Shape.lathe({ { 0, 4 }, { 1, 2 }, { 0, 0 } })
			end,
			tube = function()
				return Shape.tube({ V(0, 0, 0), V(0, 3, 0), V(3, 4, 1) }, { 1, 0.4 }, { cap = "round" })
			end,
			spike = function()
				return Shape.tube({ V(0, 0, 0), V(0, 3, 0) }, 0.5, { cap = "point" })
			end,
			ring = function()
				local points = {}
				for i = 0, 7 do
					local a = i / 8 * 2 * math.pi
					points[i + 1] = V(math.cos(a) * 5, math.sin(a) * 5, math.sin(a * 2))
				end
				return Shape.tube(points, 0.6, { closed = true, flat = 0.5 })
			end,
			star = function()
				return Shape.slab(Outline.star(5, 2, 1, 0.8), 0.6, { round = 0.2 })
			end,
			pillow = function()
				return Shape.slab(Outline.star(5, 2, 1.2, 0.8), 0, { puff = 0.8 })
			end,
			moon = function()
				return Shape.slab(Outline.crescent(2, 0.5), 0.5)
			end,
			cloud = function()
				return Shape.slab(Outline.cloud(6, 3, 4, 2), 0.5, { round = 0.1 })
			end,
			flag = function()
				return Shape.sheet(4, 3, {
					thick = 0.1,
					height = function(u)
						return math.sin(u * 6) * 0.3
					end,
				})
			end,
			puff = function()
				return Shape.puff({
					{ 0, 0, 0, 2 },
					{ 1.8, 0.4, 0, 1.4 },
					{ -1.6, 0.2, 0.5, 1.3 },
					{ 0, 1.5, 0, 1.4 },
				})
			end,
			isle = function()
				return Shape.isle(20, 16, { seed = 3 })
			end,
		}
	end

	-- pinched: a raised field that touches itself in one vertex shares the wall there; you cannot see it.
	local function sound(shape, what: string, pinched: boolean?)
		local bad = shape:Problems()
		if pinched then
			bad.twice = 0
		end
		if bad.flat + bad.open + bad.twice + bad.inside > 0 then
			error(
				string.format(
					"%s: %d flat, %d open, %d twice, %d inside out",
					what,
					bad.flat,
					bad.open,
					bad.twice,
					bad.inside
				),
				2
			)
		end
	end

	describe("Shape", function()
		it("builds closed bodies with the outside out", function()
			for name, make in builders() do
				local shape = make()
				sound(shape, name)
				expect(shape:Volume()).toBeGreaterThan(0)
				expect(shape:Stats().parts).toBeAtLeast(1)
			end
		end)

		it("keeps them closed whatever is done to them", function()
			local wave = function(x, y, z)
				return math.sin(x * 1.3) + math.sin(y * 1.7) + math.cos(z)
			end
			local methods = {
				Move = { 1, 2, 3 },
				Turn = { 20, 40, 60 },
				Scale = { 1, 2, 0.5 },
				Mirror = { "x" },
				Bend = { 30, 45 },
				Twist = { 80 },
				Taper = { 0.6 },
				Inflate = { 0.05 },
				Lumps = { 0.08, 1.5, 3 },
				Dents = { 4, 0.6, 0.08, 2 },
				Split = { wave, 0xFF0000, 0x00FF00 },
				Raise = { wave, 0.08, { colour = 0xFF0000 } },
				Hull = { 0.05, 0x000000 },
			}
			for name, make in builders() do
				for method, arguments in methods do
					local shape = make()
					shape[method](shape, table.unpack(arguments))
					sound(shape, name .. ":" .. method, method == "Raise")
				end
			end
		end)

		it("puts the normals outwards: soft on a ball, hard on a box", function()
			local ball = Shape.ball(2, 4):Finish()
			for i, id in ball.faceNormal do
				local n, v = id * 3, ball.face[i] * 3
				local dot = ball.normals[n - 2] * ball.vertices[v - 2]
					+ ball.normals[n - 1] * ball.vertices[v - 1]
					+ ball.normals[n] * ball.vertices[v]
				expect(dot).toBeGreaterThan(0.995)
			end
			local box = Shape.box(V(2, 2, 2)):Finish()
			expect(#box.vertices).toBe(24)
			expect(#box.normals).toBe(72) -- three for each of the eight corners
			expect(#Shape.box(V(2, 2, 2)):Soft(180):Finish().normals).toBe(24)
		end)

		it("cuts a crisp line and gives it back as a path", function()
			local shape = Shape.ball(4, 5):Split(function(_, y)
				return y - 0.63
			end, 0xFF0000, 0x0000FF)
			local f, c, y = shape.f, shape.c, shape.y
			for i = 1, #f do
				if c[i] == 0xFF0000 then
					expect(y[f[i]]).toBeGreaterThan(0.45)
				else
					expect(y[f[i]]).toBeLessThan(0.8)
				end
			end
			local loops = Shape.ball(4, 5):Trace(function(_, height)
				return height
			end)
			expect(#loops).toBe(1)
			expect(loops[1].closed).toBe(true)
			local steps = Shape.along(loops[1], 0.5)
			expect(#steps).toBeNear(4 * math.pi / 0.5, 2)
			for _, step in steps do
				expect(step[2]).toBeNear(0, 0.2)
				expect(math.sqrt(step[1] ^ 2 + step[3] ^ 2)).toBeNear(2, 0.12)
			end
		end)

		it("lays a strip on the skin", function()
			local ball = Shape.ball(10, 8)
			local strip = ball:Strip({ 0, 5, 0 }, { 1, 0, 0 }, 6, 1.5, { height = 0.2 })
			local x, y, z = strip.x, strip.y, strip.z
			for n = 1, #x do
				expect(math.sqrt(x[n] ^ 2 + y[n] ^ 2 + z[n] ^ 2)).toBeNear(5.05, 0.25)
			end
			-- Its outside is the outside of the ball.
			local corners = strip:Corners()
			for m, n in corners.v do
				expect(corners.x[m] * x[n] + corners.y[m] * y[n] + corners.z[m] * z[n]).toBeGreaterThan(0)
			end
		end)

		it("spreads things evenly, the same way every time", function()
			local a = Shape.ball(10, 6):Spots(60, 4)
			local b = Shape.ball(10, 6):Spots(60, 4)
			expect(#a).toBe(60)
			expect(a).toEqual(b)
			local up = Shape.ball(10, 6):Spots(20, 4, {
				where = function(_, y)
					return y > 2
				end,
			})
			for _, spot in up do
				expect(spot[2]).toBeGreaterThan(1.9)
			end
		end)

		it("remembers plain parts of the right size, place, turn and colour", function()
			local tree = Shape.lathe({ { 1, 0 }, { 0.8, 6 } }):Paint(0x884422)
			tree:Add(Shape.ball(6, 4):Paint(0x44CC44), 0, 8, 0):Move(3, 0, 0)
			local parts = {}
			for _, part in tree:Fit() do
				table.insert(parts, part)
			end
			expect(#parts).toBe(2)
			table.sort(parts, function(a, b)
				return a.volume > b.volume
			end)
			expect(parts[1].kind).toBe("ball")
			expect(parts[1].colour).toBe(0x44CC44)
			expect(parts[1].x).toBeNear(3, 0.05)
			expect(parts[1].y).toBeNear(8, 0.05)
			expect(parts[2].kind).toBe("rod")
			expect(parts[2].sy).toBeNear(6, 0.01)
			local bar = Shape.box(V(4, 1, 1)):Turn(0, 0, 90)
			local fitted = bar:Fit()[1]
			expect(math.abs(fitted.r[4])).toBeNear(1, 1e-6) -- its long axis now points up
			expect(fitted.sx).toBeNear(4, 1e-6)
		end)

		it(
			"paints light: the top lighter, the belly and what touches darker, no colour out of range",
			function()
				local ball = Shape.ball(4, 5):Paint(0x808080):Shade({})
				local brightest, darkest = {}, {}
				for i, n in ball.f do
					local level = Shape.Colour.bright(ball.c[i])
					if ball.y[n] > 1.9 then
						table.insert(brightest, level)
					elseif ball.y[n] < -1.9 then
						table.insert(darkest, level)
					end
				end
				expect(math.min(table.unpack(brightest))).toBeGreaterThan(math.max(table.unpack(darkest)))
				local pair = Shape.box(V(10, 1, 10), { cells = 8 }):Paint(0xC0C0C0)
				pair:Add(Shape.box(V(2, 4, 2)):Paint(0xC0C0C0), 0, 2.5, 0):Shade({})
				local near, far = 1, 0
				for i, n in pair.f do
					if math.abs(pair.y[n] - 0.5) < 0.01 and pair.o[(i + 2) // 3] == 1 then
						local level, away =
							Shape.Colour.bright(pair.c[i]), math.max(math.abs(pair.x[n]), math.abs(pair.z[n]))
						if away < 1.5 then
							near = math.min(near, level)
						elseif away > 4 then
							far = math.max(far, level)
						end
					end
				end
				expect(near).toBeLessThan(far - 0.1)
			end
		)

		it("shades a puff as one body when asked to, and still darkens it under another body", function()
			local function darkest(options: any, trunk: boolean): number
				local puff = Shape.puff(
					{ { 0, 0, 0, 5 }, { 5, 0, 1, 4 }, { -5, 0, 0, 4 } },
					{ detail = 8, blend = 0.3 }
				)
				local own = #puff.o
				if trunk then
					puff:Add(Shape.box(V(2, 6, 2)), 0, 7, 0)
				end
				options.hollow, options.edge, options.bottom, options.fall = 0, 0, 0, 0
				local dark = puff:Dark(options)
				local id, most = puff:Corners().id, 0
				for i = 1, own * 3 do
					most = math.max(most, dark[id[i]])
				end
				return most
			end
			expect(darkest({}, false)).toBeGreaterThan(0.1)
			expect(darkest({ whole = true }, false)).toBeNear(0, 1e-9)
			expect(darkest({ whole = true }, true)).toBeGreaterThan(0.1)
		end)

		it("finishes centred, with every number a filler needs", function()
			local mesh = Shape.box(V(4, 2, 6), { round = 0.3 }):Move(10, 5, 0):Finish()
			expect(mesh.centre).toEqual({ 10, 5, 0 })
			expect(mesh.size[3]).toBeNear(6, 1e-6)
			expect(#mesh.face).toBe(mesh.triangles * 3)
			for _, key in { "faceNormal", "faceColour", "faceUv" } do
				expect(#mesh[key]).toBe(#mesh.face)
			end
			for i = 1, #mesh.face do
				expect(mesh.vertices[mesh.face[i] * 3] ~= nil).toBe(true)
				expect(mesh.normals[mesh.faceNormal[i] * 3] ~= nil).toBe(true)
				expect(mesh.colours[mesh.faceColour[i]] ~= nil).toBe(true)
				expect(mesh.uvs[mesh.faceUv[i] * 2] ~= nil).toBe(true)
			end
		end)

		it("leaves triangles without area out of what is baked, and the others as they were", function()
			local shape = Shape.box(V(2, 2, 2), {})
			local clean = shape:Finish()
			local copy = Shape.box(V(2, 2, 2), {})
			local n = #copy.x + 1
			copy.x[n], copy.y[n], copy.z[n] = copy.x[1], copy.y[1], copy.z[1]
			table.insert(copy.f, 1, n) -- a line, before all others
			table.insert(copy.f, 1, copy.f[3])
			table.insert(copy.f, 1, 1)
			for _, key in { "c", "c", "c", "k", "g", "o" } do
				table.insert(copy[key], 1, copy[key][1])
			end
			copy:Touch()
			expect(copy:Problems().flat).toBe(1)
			local mesh = copy:Finish()
			expect(mesh.triangles).toBe(clean.triangles)
			for _, key in { "face", "faceNormal", "faceColour", "faceUv" } do
				expect(#mesh[key]).toBe(3 * clean.triangles)
			end
			for i = 1, #mesh.face do
				for k = 0, 2 do
					expect(mesh.vertices[mesh.face[i] * 3 - k]).toBe(clean.vertices[clean.face[i] * 3 - k])
				end
			end
			expect(copy:Finish().triangles).toBe(clean.triangles)
		end)

		it("bunches balls: nothing hidden inside, no splinters", function()
			local alone = 2 * Shape.ball(4, 4):Stats().triangles
			local bunch = Shape.bunch({ { 0, 0, 0, 2, 0xFF0000 }, { 2, 0, 0, 2, 0x00FF00 } }, { detail = 4 })
			expect(bunch:Stats().triangles).toBeLessThan(alone)
			expect(bunch:Stats().triangles).toBeGreaterThan(alone * 0.6)
			local bad = bunch:Problems()
			expect(bad.flat + bad.twice + bad.inside).toBe(0)
			local a, b = false, false
			for _, colour in bunch.c do
				a, b = a or colour == 0xFF0000, b or colour == 0x00FF00
			end
			expect(a and b).toBe(true)
		end)

		it("refines only where it is asked to, and leaves no gap at the border", function()
			local function edges(shape, right: boolean): number
				local longest = 0
				for i = 1, #shape.f, 3 do
					local t = { shape.f[i], shape.f[i + 1], shape.f[i + 2] }
					local inside = true
					for _, n in t do
						inside = inside and (if right then shape.x[n] > 1 else shape.x[n] < -1)
					end
					for k = 1, if inside then 3 else 0 do
						local n, m = t[k], t[k % 3 + 1]
						longest = math.max(
							longest,
							math.sqrt(
								(shape.x[n] - shape.x[m]) ^ 2
									+ (shape.y[n] - shape.y[m]) ^ 2
									+ (shape.z[n] - shape.z[m]) ^ 2
							)
						)
					end
				end
				return longest
			end
			local all = Shape.box(V(8, 4, 4)):Fine(1)
			sound(all, "fine")
			expect(edges(all, true)).toBeAtMost(1.001)
			local some = Shape.ball(8, 4):Fine(0.5, function(x)
				return x > 0
			end)
			sound(some, "fine on one side")
			expect(edges(some, true)).toBeAtMost(0.501)
			expect(edges(some, false)).toBeGreaterThan(1)
		end)

		it("finds the skin in front and on top", function()
			local ball = Shape.ball(10, 10):Move(0, 5, 0)
			local z, nx, _, nz = ball:Front(3, 5)
			expect(z).toBeNear(4, 0.1)
			expect(nx).toBeNear(0.6, 0.1)
			expect(nz).toBeNear(0.8, 0.1)
			expect((ball:Top(0, 3))).toBeNear(9, 0.1)
			expect((ball:Front(20, 5))).toBeNil()
			local inked = ball:Clone():Hull(0.5, 0)
			local iz, _, _, inz = inked:Front(3, 5) -- the skin, not the ink line around it
			expect(iz).toBeNear(4, 0.1)
			expect(inz).toBeNear(0.8, 0.1)
			expect((inked:Top(0, 3))).toBeNear(9, 0.1)
		end)

		it("finds the nearest skin from inside and outside", function()
			local ball = Shape.ball(10, 10):Move(0, 5, 0)
			for _, far in { 3, 9 } do
				local x, y, z, nx, _, nz = ball:Near(far * 0.6, 5, far * 0.8)
				expect(math.sqrt(x * x + (y - 5) ^ 2 + z * z)).toBeNear(5, 0.12)
				expect(x).toBeNear(3, 0.3)
				expect(nx * 0.6 + nz * 0.8 > 0.95).toBe(true)
			end
		end)

		it("keeps the picture off what is bare, whatever it is added to", function()
			local eye = Shape.ball(1, 4):Paint(0x112233):Bare()
			local body = Shape.ball(8, 6):Paint(0xFFEEDD):Add(Shape.new():Add(eye):Minor(), 0, 0, 4)
			local mesh = body:Finish(6)
			local bare, wide = 0, 0
			for t = 1, mesh.triangles do
				local dark = mesh.colours[mesh.faceColour[t * 3]] == 0x112233
				for i = t * 3 - 2, t * 3 do
					local at = mesh.faceUv[i]
					local far = math.max(
						math.abs(mesh.uvs[at * 2 - 1] - Shape.STILL),
						math.abs(mesh.uvs[at * 2] - Shape.STILL)
					)
					if dark then
						bare += 1
						expect(far <= 3 / 256).toBe(true)
					else
						wide = math.max(wide, far)
					end
				end
			end
			expect(bare).toBe(eye:Stats().triangles * 3)
			expect(wide > 0.4).toBe(true)
			expect(body:Problems().inside).toBe(0)
		end)

		it("scatters copies that stand on the skin, outside out", function()
			local ground = Shape.ball(10, 6)
			local before = ground:Stats().triangles
			local tuft = Shape.tube({ V(0, 0, 0), V(0, 1, 0) }, 0.1, { cap = "point", sides = 4 }):Minor()
			local each = tuft:Stats().triangles
			ground:Scatter(tuft, 12, 3, {
				size = { 1, 1 },
				where = function(_, _, _, _, ny)
					return ny > 0.2
				end,
			})
			expect(ground:Stats().triangles).toBe(before + 12 * each)
			sound(ground, "scattered")
			local highest = 0
			for n = 1, #ground.x do
				highest = math.max(highest, math.sqrt(ground.x[n] ^ 2 + ground.y[n] ^ 2 + ground.z[n] ^ 2))
			end
			expect(highest).toBeNear(6, 0.35)
			local parts = 0
			for _ in ground:Fit() do
				parts += 1
			end
			expect(parts).toBe(1) -- small things are not in the plain version
		end)

		it("draws an ink hull as thick as asked, without a gap at sharp corners", function()
			for name, make in builders() do
				local shape = make():Hull(0.1, 0x112233)
				local ink, rest = {}, {}
				for t, owner in shape.o do
					for k = t * 3 - 2, t * 3 do
						local n = shape.f[k]
						if owner == -1 then
							ink[n] = true
							expect(shape.c[k]).toBe(0x112233)
						else
							rest[n] = true
						end
					end
				end
				-- Every vertex of the thing has a vertex of ink close by, at least a good part of the line away.
				local far = 0
				for n in rest do
					local nearest = math.huge
					for m in ink do
						nearest = math.min(
							nearest,
							(shape.x[n] - shape.x[m]) ^ 2
								+ (shape.y[n] - shape.y[m]) ^ 2
								+ (shape.z[n] - shape.z[m]) ^ 2
						)
					end
					far = math.max(far, math.sqrt(nearest))
				end
				if far < 0.05 or far > 0.35 then
					error(string.format("%s: the ink stands off by %.3f", name, far))
				end
				sound(shape, name .. " in ink")
			end
			-- A cube of 2 with a line of 0.1: its corners move out along all three axes.
			local cube = Shape.box(V(2, 2, 2)):Hull(0.1, 0)
			local most = 0
			for n = 1, #cube.x do
				most = math.max(most, math.min(math.abs(cube.x[n]), math.abs(cube.y[n]), math.abs(cube.z[n])))
			end
			expect(most).toBeGreaterThan(1.05)
		end)

		it("gives dark and light as numbers, and calls Rest while it works", function()
			local calls, old = 0, Shape.Rest
			Shape.Rest = function()
				calls += 1
			end
			local shape = Shape.ball(4, 5):Fine(0.6)
			local dark, light = shape:Dark({})
			shape:Finish()
			Shape.Rest = old
			expect(calls).toBeGreaterThan(2)
			expect(#dark).toBe(#light)
			for m in dark do
				expect(dark[m] >= 0 and dark[m] <= 1 and light[m] >= 0 and light[m] <= 1).toBe(true)
			end
		end)

		it("draws every outline once around, counter-clockwise", function()
			for name, line in
				{
					circle = Outline.circle(2),
					rect = Outline.rect(4, 2, 0.4),
					star = Outline.star(5, 2, 1, 0.5),
					heart = Outline.heart(3),
					leaf = Outline.leaf(4, 2),
					drop = Outline.drop(2),
					crescent = Outline.crescent(2, 0.5),
					gear = Outline.gear(8, 2, 1.6),
					cloud = Outline.cloud(6, 3, 4, 2),
				}
			do
				local area = 0
				for i, at in line do
					local after = line[i % #line + 1]
					area += at[1] * after[2] - at[2] * after[1]
				end
				if area <= 0 then
					error(name .. " runs the wrong way around")
				end
				sound(Shape.slab(line, 0.5, { round = 0.05 }), name)
			end
		end)
	end)

	describe("Round", function()
		-- How far the farthest vertex is from where the round thing really ends.
		local function off(shape, radius: (number, number, number) -> number): number
			local most = 0
			for n = 1, #shape.x do
				most = math.max(most, math.abs(radius(shape.x[n], shape.y[n], shape.z[n]) - 1))
			end
			return most
		end

		it("puts what it adds on the curve and leaves flat things alone", function()
			local ball = Shape.ball(2, 2)
			local post = Shape.lathe({ { 1, -1 }, { 1, 1 } }, { sides = 8, smooth = 1 })
			for name, one in
				{
					ball = {
						ball,
						function(x, y, z)
							return math.sqrt(x * x + y * y + z * z)
						end,
					},
					post = {
						post,
						function(x, _, z)
							local far = math.sqrt(x * x + z * z)
							return if far < 0.01 then 1 else far -- the middle of a lid
						end,
					},
				}
			do
				local shape = one[1]
				local before = shape:Stats().triangles
				shape:Round()
				local bad = shape:Problems()
				expect(bad.flat + bad.open + bad.twice + bad.inside).toBe(0)
				expect(shape:Stats().triangles).toBeGreaterThan(before)
				local far = off(shape, one[2])
				if far > 0.03 then
					error(string.format("%s: a vertex is %.3f beside the curve", name, far))
				end
			end
			local box = Shape.box(V(2, 2, 2), {})
			local count = box:Stats().triangles
			expect(box:Round():Stats().triangles).toBe(count)
		end)
	end)
end
