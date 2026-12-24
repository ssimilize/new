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
			-- Baked through: brown at the back, golden in the middle, still glowing where the bite was taken.
			local moon = Stone.sickle(
				Shape,
				47,
				0.42,
				0.63,
				15,
				{ colour = 0xFFC238, steps = 14, sides = 10, tips = 0.16 }
			)
			moon:Paint(function(x, y)
				local across = (math.sqrt((x - 19.7) ^ 2 + y * y) - 29.6)
					/ math.max(47 - 29.6 + 19.7 * -x / 47, 6)
				return if across < 0.35
					then Shape.Colour.mix(0xFFF3A8, 0xFFC238, math.clamp(across / 0.35, 0, 1))
					else Shape.Colour.mix(0xFFC238, 0xC8692A, math.clamp((across - 0.45) / 0.5, 0, 1))
			end)
			local glow = {}
			for i = 0, 12 do
				local a = math.rad(66 + 228 * i / 12)
				glow[i + 1] = { 19.7 + math.cos(a) * 30.2, math.sin(a) * 30.2, 0 }
			end
			local ember = Shape.tube(glow, function(t)
				return 0.4 + 1.5 * math.sin(t * math.pi)
			end, { sides = 5, smooth = 1, colour = 0xFFE48A })
			local crust = Shape.new()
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
			for _, at in
				{
					{ -37, 21, 6 },
					{ -41, -9, 5 },
					{ -33, -22, 7 },
					{ -22, -33, 5 },
					{ -23, 32, 5 },
					{ -8, 41, 4 },
				}
			do -- craters
				Stone.on(
					moon,
					Stone.disc(Shape, at[3] * 1.5, at[3] * 1.35, 0xFFE08A, 9):Minor(),
					at[1] + 0.5,
					at[2] - 0.6,
					face,
					0.3
				)
				Stone.on(
					moon,
					Stone.disc(Shape, at[3] * 1.2, at[3], 0xB65F27, 9):Minor(),
					at[1],
					at[2],
					face,
					0.55
				)
			end
			-- The same face behind: one sees it from below, and again from above on the way home.
			crust:Shade():Add(face:Clone():Mirror("z")):Add(face)
			moon:Move(-19.7, 0, 0)
			crust:Move(-19.7, 0, 0)
			ember:Move(-19.7, 0, 0)
			return {
				make.Craft.piece(moon:Soft(60):Add(crust), "SmoothPlastic"),
				make.Craft.piece(ember, "Neon", { light = true }),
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
