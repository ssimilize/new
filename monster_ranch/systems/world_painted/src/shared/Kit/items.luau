-- What a flight through the Painted Forest meets: star, ring, glow ring of the dive, the blot, nest and weather cell. All face +z.
local Brush = require(script.Parent.Parent.Brush)

return {
	-- 3.4 studs across: a star of light on a dab of blue, painted in one go.
	["painted/star"] = function(make)
		local Shape = make.Shape
		local star =
			Shape.slab(Shape.Outline.star(5, 1.5, 0.8, 0), 0.4, { puff = 0.5, rings = 2, colour = 0xFFD24A })
		local back = Shape.new()
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi + 0.5
			local points = {}
			for k = 0, 4 do
				local b = a + k * 0.36
				points[k + 1] = { math.cos(b) * 1.5, math.sin(b) * 1.5, -0.35 - 0.03 * i }
			end
			back:Add(Shape.tube(points, function(t)
				return 0.62 * (1 - 0.5 * t)
			end, {
				sides = 5,
				smooth = 1,
				flat = 0.3,
				up = Vector3.zAxis,
				colour = ({ 0x2E4FA5, 0x4F7BD0, 0x2E4FA5, 0x7FA6E8, 0x3B62BC })[i + 1],
			}))
		end
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Brush.on(star, Brush.disc(Shape, 0.27, 0.46, Brush.INK, 9), side * 0.36, 0.14, face, 0.06)
			Brush.on(star, Brush.disc(Shape, 0.1, 0.13, 0xFFFFFF, 6), side * 0.36 - 0.05, 0.24, face, 0.12)
			Brush.on(star, Brush.disc(Shape, 0.3, 0.2, 0xF08A5C, 7), side * 0.64, -0.16, face, 0.06)
		end
		Brush.on(
			star,
			Brush.line(Shape, { { -0.18, 0 }, { 0, -0.13 }, { 0.18, 0 } }, 0.06),
			0,
			-0.2,
			face,
			0.06
		)
		back:Add(face)
		return { make.Craft.lamp(star), make.Craft.piece(back, "SmoothPlastic") }
	end,

	-- A ring of three wet strokes, 8 studs across.
	["painted/ring"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, colour in { 0xF6C445, 0xE4572E, 0x3E86D8, 0xF7A8C4, 0xF6C445, 0x5FB873 } do
			local points = {}
			for k = 0, 4 do
				local a = i * math.pi / 3 + k / 4 * 1.32
				local r = 3.75 + 0.5 * k / 4 - 0.12 * (i % 2)
				points[k + 1] = { math.cos(a) * r, math.sin(a) * r, 0.3 * math.sin(k * 1.5 + i) }
			end
			out:Add(Shape.tube(points, function(t)
				return 0.72 * math.min(1, 0.45 + t * 4) * (1 - 0.45 * t)
			end, { sides = 6, smooth = 2, colour = colour, soft = 180 }))
		end
		return { make.Craft.piece(out, "SmoothPlastic", { tile = "painted", unit = 7, reflectance = 0.06 }) }
	end,

	-- The glow ring of the dive: a sunflower without a middle. 9 studs across.
	["painted/glow"] = function(make)
		local Shape = make.Shape
		local light, dark = Shape.new(), Shape.new()
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi
			local petal = Shape.slab(
				Shape.Outline.leaf(2.4, 1.9, 4),
				0.2,
				{ colour = if i % 2 == 0 then 0xFFC531 else 0xFF9A2E }
			)
			light:Add(petal:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.4, math.sin(a) * 4.4, 0.1 * (i % 2))
		end
		light:Add(Shape.tube(
			Brush.ring(14, function()
				return 3.3
			end),
			0.24,
			{ closed = true, sides = 4, smooth = 1, colour = 0xFFF3B0 }
		))
		dark:Add(Shape.tube(
			Brush.ring(14, function()
				return 3.85
			end),
			0.52,
			{ closed = true, sides = 4, smooth = 2, colour = 0x7A3E1E }
		))
		return {
			make.Craft.piece(dark, "SmoothPlastic"),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a blot that got away from its picture. Wet, rude, all eyes. Radius 3.
	["painted/blot"] = function(make)
		local Shape = make.Shape
		local ink = 0x2A2470
		local body = Shape.ball(4.6, 4):Paint(ink):Lumps(0.35, 2.2, 4)
		local more = Shape.new()
		-- What splashes off it.
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi + 0.2 * (i % 2)
			local long = 1.1 + 0.7 * ((i * 5) % 3) / 2
			local x, y = math.cos(a), math.sin(a)
			local z = 0.7 * math.sin(i * 2.4)
			more:Add(Shape.tube({
				{ x * 1.7, y * 1.7, z * 0.6 },
				{ x * (2.2 + long * 0.4), y * (2.2 + long * 0.4), z },
				{ x * (2.2 + long), y * (2.2 + long) - 0.2, z * 1.2 },
			}, function(t)
				return 0.62 - 0.44 * t + 0.62 * math.max(0, t - 0.7)
			end, { sides = 5, smooth = 1, colour = ink, soft = 180 }))
			if i % 3 == 0 then
				more:Add(Shape.ball(0.5, 2):Paint(ink), x * (2.9 + long), y * (2.9 + long), z * 1.3)
			end
		end
		local face = Brush.face(Shape, body, {
			y = 0.5,
			apart = 0.82,
			size = 1.05,
			mood = "wide",
			mouth = "laugh",
			low = 1.0,
			look = { 0, -0.2 },
			lash = false,
			cheek = 0x8A5BE0,
		})
		for _, side in { -1, 1 } do
			face:Add(
				Shape.box(Vector3.new(1.3, 0.34, 0.3), { colour = 0x120F3A }):Turn(0, 0, side * 22):Minor(),
				side * 0.85,
				1.55,
				2.05
			)
		end
		body:Add(more)
		body:Soft(180)
		body:Paint(function(_, _, _, nx, ny, nz, colour)
			local up = ny + 0.3 * nx + 0.2 * nz
			return Shape.Colour.mix(colour, 0x7E8CFF, 0.6 * math.clamp((up - 0.35) / 0.6, 0, 1))
		end)
		for _, at in { { -1.25, 1.35, 0.55 }, { -0.75, 1.75, 0.28 } } do
			Brush.on(body, Brush.disc(Shape, at[3], at[3] * 0.8, 0xFFFFFF, 8), at[1], at[2], face, 0.06)
		end
		return {
			make.Craft.piece(body, "SmoothPlastic", { reflectance = 0.16 }),
			make.Craft.piece(face, "SmoothPlastic"),
		}
	end,

	-- A nest woven from brushes, their tips still wet; a rag for a mattress. 7 studs across, its bowl at 1.2.
	["painted/nest"] = function(make)
		local Shape = make.Shape
		local nest = Shape.lathe(
			{ { 0, 0.1 }, { 1.7, 0 }, { 2.9, 0.9 }, { 3.4, 2.1 }, { 3, 2.1 }, { 2.2, 1.4 }, { 0, 1.1 } },
			{ sides = 12, colour = 0xC98A4E }
		)
		nest:Paint(0xFFF3D6, function(x, y, z, _, ny)
			return ny > 0.4 and x * x + z * z < 5.4 and y > 0.8
		end)
		local tips = { 0xE4572E, 0x3E86D8, 0xF6C445, 0x5FB873, 0xF7A8C4, 0xB06BD0 }
		for i = 0, 11 do
			local a = i / 12 * 2 * math.pi
			local handle = Shape.lathe({ { 0, -1.9 }, { 0.17, -1.8 }, { 0.24, 0.6 }, { 0.16, 1.1 } }, {
				sides = 5,
				colour = if i % 2 == 0 then 0xE8B36A else 0x8A4E36,
				open = true,
			}):Outward()
			handle:Add(Shape.lathe({ { 0.24, 1.1 }, { 0.42, 1.5 }, { 0.3, 2 }, { 0, 2.5 } }, {
				sides = 6,
				colour = tips[i % 6 + 1],
				open = true,
			}):Outward())
			nest:Add(
				handle:Turn(0, 0, 66 + 9 * (i % 3)):Turn(0, 90 - math.deg(a), 0),
				math.cos(a) * 3.15,
				0.75 + 0.55 * (i % 3),
				math.sin(a) * 3.15
			)
		end
		return { make.Craft.piece(nest, "SmoothPlastic", { tile = "painted", unit = 7 }) }
	end,

	-- The weather beside the way, before eggs dresses it: a small swirl of the big sky. Radius 5.
	["painted/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local tones = { 0x2E4FA5, 0xF6C445, 0x6FA6E8, 0xFFF3C8, 0x3E86D8 }
		for i, colour in tones do
			local points = {}
			for k = 0, 5 do
				local a = i * 2 * math.pi / 5 + k * 0.7
				local r = 4.7 - 0.6 * k
				points[k + 1] = { math.cos(a) * r, math.sin(a) * r, 0.5 * math.sin(i + k * 0.5) }
			end
			out:Add(Shape.tube(points, function(t)
				return 0.62 * math.sin((0.12 + t * 0.8) * math.pi)
			end, { sides = 5, smooth = 2, flat = 0.5, up = Vector3.zAxis, colour = colour, soft = 180 }))
		end
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.03 }) }
	end,
}
