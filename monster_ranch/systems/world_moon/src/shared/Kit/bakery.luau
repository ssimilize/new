-- Where the Moon comes from: every evening the hares bake a new one.
local Stone = require(script.Parent.Parent.Stone)

return {
	-- The oven, 96 tall, fat and proud. Its mouth looks to +z and is the origin's height; inside there is fire.
	["moon/oven"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local oven = Shape.lathe({
				{ 0, 52 },
				{ 20, 49 },
				{ 38, 36 },
				{ 47, 14 },
				{ 48, -10 },
				{ 44, -30 },
				{ 50, -36 },
				{ 48, -44 },
				{ 0, -46 },
			}, {
				sides = 20,
				smooth = 1,
				colour = 0xD9CDE8,
				wave = function(a, t)
					return 1 + 0.02 * math.sin(a * 5 + t * 8)
				end,
			})
			oven:Paint(0x8F84C8, function(_, y)
				return y < -29
			end)
			-- Its chimney has a bend, because it once sneezed.
			oven:Add(
				Shape.tube({ { 14, 40, -16 }, { 16, 58, -18 }, { 10, 68, -18 }, { 14, 80, -18 } }, function(t)
					return 8 + 2.4 * math.max(0, t * 5 - 4)
				end, { sides = 8, smooth = 1, colour = 0xE4785A })
			)
			local pieces = make.Craft.moon(oven, {
				unit = 60,
				craters = 4,
				crater = 0.08,
				crystals = 0,
				veins = false,
				dust = false,
				seed = 11,
				facet = 16,
				fine = 0.3,
			})
			local body = pieces[1].shape
			local face = Shape.new()
			for _, side in { -1, 1 } do
				Stone.on(
					body,
					Stone.eye(Shape, 11, { look = { -side * 0.4, -0.4 } }),
					side * 15,
					33,
					face,
					1.2
				)
				face:Add(
					Shape.tube(
						{ { side * 8, 43, 33 }, { side * 16, 46, 30 }, { side * 23, 42.5, 28 } },
						1.5,
						{ sides = 5, smooth = 1, colour = 0xFFFFFF }
					):Minor()
				)
			end
			-- An arch of big stones around the mouth, that is also a moustache of flour.
			for i = 0, 8 do
				local a = math.rad(-12 + i * 25.5)
				face:Add(
					Shape.box(Vector3.new(11.5, 8.5, 9), {
						round = 1.6,
						steps = 1,
						colour = if i % 2 == 0 then 0xF6F1FF else 0xB9A8E8,
					}):Turn(0, 0, math.deg(a) + 90),
					math.cos(a) * 35,
					math.sin(a) * 31 - 12,
					41
				)
			end
			-- The fire: three tongues before a deep glow, that gets darker to the edge.
			local glow = Shape.new()
			for i, tone in { 0x5A1230, 0x9C2A1E, 0xDB5A1C } do
				face:Add(
					Stone.disc(Shape, 74 - 14 * i, 66 - 13 * i, tone, 16):Minor(),
					0,
					-9 - 3 * i,
					45.6 + 1.1 * i
				)
			end
			for i, f in { { -17, 26 }, { 1, 36 }, { 18, 24 } } do
				glow:Add(
					Shape.slab(
						Shape.Outline.drop(11, f[2], 3),
						2,
						{ colour = if i == 2 then 0xFFC83E else 0xF08A1E }
					),
					f[1],
					-30 + f[2] * 0.42,
					48.5
				)
			end
			body:Add(face:Shade({ fall = 0 }))
			return Stone.join(make, pieces, nil, glow)
		end,
	},

	-- The new moon, 92 across, too hot to touch. One flies through its hollow (free: 28 around the origin).
	["moon/fresh"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local moon = Stone.sickle(
				Shape,
				47,
				0.42,
				0.63,
				15,
				{ colour = 0xE8A62E, steps = 16, sides = 10, tips = 0.16 }
			)
			local crust = Shape.new()
			-- Baked darker along its outer edge.
			for _, z in { -5.6, 5.6 } do
				local edge = {}
				for i = 0, 16 do
					local a = math.rad(42 + 276 * i / 16)
					edge[i + 1] = { math.cos(a) * 45.4, math.sin(a) * 45.4, z }
				end
				crust:Add(Shape.tube(edge, function(t)
					return 1 + 2.2 * math.sin(t * math.pi)
				end, { sides = 5, colour = 0xD98A3E }))
			end
			local face = Shape.new()
			Stone.on(moon, Stone.shut(Shape, 9, true), -32, 8, face, 0.4)
			Stone.on(moon, Stone.shut(Shape, 9, true), -20, 13, face, 0.4)
			face:Add(Stone.mouth(Shape, 7, 5, 0x8E3B1E), -28, -1, 7)
			face:Add(Stone.disc(Shape, 7, 4, 0xFF9A5A, 9):Minor(), -38, 0, 6.8)
			for _, x in { -30, -17 } do -- brows of icing
				face:Add(
					Stone.disc(Shape, 7, 2.6, 0xFFF3D0, 9):Turn(0, 0, 14):Minor(),
					x,
					if x < -20 then 14 else 19,
					7
				)
			end
			-- The same face behind: one sees it from below, and again from above on the way home.
			crust:Shade():Add(face:Clone():Mirror("z")):Add(face)
			moon:Move(-19.7, 0, 0)
			crust:Move(-19.7, 0, 0)
			return {
				make.Craft.piece(moon, "Neon", { light = true }),
				make.Craft.piece(crust, "SmoothPlastic"),
			}
		end,
	},

	-- The shovel under it: its plate ends at the origin, the handle goes 110 back to -z.
	["moon/peel"] = function(make)
		local Shape = make.Shape
		local peel =
			Shape.slab(Shape.Outline.rect(22, 34, 8), 2.4, { round = 0.8, steps = 1, colour = 0xF2C48A })
				:Turn(-90, 0, 0)
		peel:Add(Shape.tube({ { 0, 0, -18 }, { 0, 1, -66 }, { 0, 0, -110 } }, 1.9, {
			sides = 6,
			smooth = 1,
			colour = 0xB5774A,
		}))
		peel:Split(function(x, _, z)
			return math.sin(z * 0.5 + 1.5 * math.sin(x * 0.5)) - 0.72
		end, 0xB5774A)
		return { make.Craft.piece(peel:Shade(), "Wood") }
	end,

	-- Little moons that cool down on a rack, 40 wide: eleven days of a month, some dream already.
	["moon/rack"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local rack, light, face = Shape.new(), Shape.new(), Shape.new()
			for row = 0, 1 do
				local y = row * 15
				rack:Add(
					Shape.box(Vector3.new(40, 1.4, 9), { colour = 0xB98AD0 }):Turn(0, 0, row * 2 - 1),
					0,
					y,
					0
				)
				for i = 0, 3 do
					local r = 4 + 0.6 * math.sin(i * 2 + row)
					local x = -14.4 + 9.6 * i
					local bite = 0.25 + 0.4 * i
					local bun = if i == 3 or row == 1 and i == 0
						then Shape.slab(
							Shape.Outline.circle(r, 14),
							3,
							{ puff = 0.4, rings = 1, colour = 0xDDA23A }
						)
						else Shape.slab(Stone.crescent(r, bite, 0.9, 10), 3, { colour = 0xDDA23A })
					local at = y + r + 0.8
					if i == 3 or row == 1 and i == 0 then
						face:Add(
							Stone.face(Shape, bun, 0, 0.6, 3, if row == 0 then "nap" else "glad", {
								lift = 0.3,
								cheeks = 0xFF9A5A,
							}),
							x,
							at,
							0
						)
					end
					light:Add(bun:Turn(0, 0, 14 * math.sin(i * 3 + row)), x, at, 0)
				end
			end
			for _, side in { -1, 1 } do
				rack:Add(
					Shape.tube({ { side * 18, -6, 0 }, { side * 19, 8, 0 }, { side * 17.4, 27, 0 } }, 0.9, {
						sides = 6,
						smooth = 1,
						colour = 0x8F68B8,
					}),
					0,
					0,
					-3
				)
			end
			rack:Shade():Add(face)
			return {
				make.Craft.piece(rack, "SmoothPlastic"),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,
	},

	-- What comes out of the chimney: a puff of flour with a dream in it. 16 across.
	["moon/flour"] = function(make)
		local Shape = make.Shape
		local puff = Shape.bunch({
			{ 0, 0, 0, 4.6 },
			{ 4, 0.8, 0, 3.3 },
			{ -4, 0.6, 0.4, 3.5 },
			{ 1.6, 3.2, 0, 3 },
			{ -1.8, -2.6, 0.6, 2.8 },
		}, { detail = 2, colour = 0xF1ECFF })
		return { make.Craft.piece(puff:Shade({ top = 0.1, bottom = 0.22, hollow = 0.4 }), "SmoothPlastic") }
	end,
}
