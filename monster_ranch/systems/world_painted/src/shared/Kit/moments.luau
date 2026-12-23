-- The big things of the six moments of the Painted Forest.
local Brush = require(script.Parent.Parent.Brush)

-- What stands around the lake: { angle in turns, radius, kind, size }.
-- The flyer comes from -z below and leaves to +z above: nothing stands within a fifth of a round of those two.
local SHORE = {
	{ 0, 46, "house", 1.2 },
	{ 0.085, 53, "tree", 1.2 },
	{ 0.14, 47, "tree", 0.7 },
	{ 0.37, 47, "house", 0.8 },
	{ 0.44, 54, "tree", 1.4 },
	{ 0.51, 44, "tower", 1 },
	{ 0.58, 53, "tree", 1 },
	{ 0.64, 46, "house", 0.7 },
	{ 0.915, 52, "tree", 1 },
}
local ROOFS = { 0xE4572E, 0xF6C445, 0x3E86D8 }

return {
	-- A brush as long as a church is high: 130, its tip at the origin, its handle up. The tongue shows how careful it is.
	["painted/brush"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local wood = Shape.lathe(
				{ { 0, 130 }, { 2.4, 128 }, { 5, 104 }, { 6.4, 62 }, { 5.6, 46 }, { 0, 46 } },
				{ sides = 12, smooth = 1, colour = 0xE4572E }
			)
			wood:Paint(0xFFF3D6, function(_, y)
				return y > 112 or y > 60 and y < 64
			end)
			local metal = Shape.lathe(
				{ { 0, 47 }, { 6.4, 47 }, { 7, 44 }, { 6.4, 41 }, { 9, 24 }, { 9.6, 21 }, { 0, 21 } },
				{ sides = 14, colour = 0xF2BE4A, soft = 30 }
			)
			local hair = Shape.lathe(
				{ { 0, 23 }, { 9, 22 }, { 10.4, 14 }, { 7, 4 }, { 0, -3 } },
				{ sides = 14, smooth = 2, colour = 0x3E86D8 }
			)
			hair:Paint(0xC98A5A, function(x, y, z)
				return y > 16 + 2 * math.sin(math.atan2(z, x) * 5)
			end)
			local face = Brush.face(Shape, metal, {
				y = 35,
				apart = 3.4,
				size = 3.6,
				mood = "wide",
				mouth = "smile",
				low = 5,
				look = { 0, -0.9 },
			})
			face:Add(Shape.ball(Vector3.new(2.4, 3.4, 1.2), 2):Paint(0xFF6E8E), 1.8, 27.6, 8.4)
			wood:Add(hair)
			return Brush.paint(make, wood, {
				unit = 40,
				strokes = 32,
				size = 0.34,
				accents = { 0xFFC95A, 0x8FC4EA },
				flow = function()
					return 0, 1, 0
				end,
			}, face, metal)
		end,
	},
	-- A sixth of a round of thick paint, pale, around the axis z at 40 studs; the next one goes on where it ends (60 degrees, 14 studs).
	["painted/stroke"] = function(make)
		local Shape = make.Shape
		local points = {}
		for k = 0, 7 do
			local a = math.rad(-34 + 68 * k / 7)
			points[k + 1] = { math.cos(a) * 40, math.sin(a) * 40, -8 + 16 * k / 7 }
		end
		local out =
			Brush.stroke(Shape, points, 15, 3.6, { 0xFFFFFF, 0xE2DCEA, 0xFFFFFF, 0xF2EEF4, 0xD6CEE2 }, 3)
		return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.05 }) }
	end,

	-- The deer without its head, 66 high to the shoulder, stands at 0, looks along +z. Its neck ends at (0, 88, 34).
	["painted/deer"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.puff(
				{ { 0, 50, 14, 17 }, { 0, 50, -8, 16 }, { 0, 52, -26, 15 }, { 0, 62, 22, 12 } },
				{ detail = 4, blend = 0.35, colour = 0xC9794A }
			)
			body:Add(Shape.tube({ { 0, 56, 16 }, { 0, 74, 27 }, { 0, 90, 34 } }, function(t)
				return 11 - 4 * t
			end, { sides = 10, smooth = 2, colour = 0xC9794A, soft = 180 }))
			for _, side in { -1, 1 } do
				for _, z in { 18, -28 } do
					body:Add(
						Shape.tube(
							{ { side * 9, 46, z }, { side * 10, 24, z + 2 }, { side * 9, 2, z - 1 } },
							function(t)
								return 6.4 - 4 * t
							end,
							{ sides = 7, smooth = 1, colour = 0xA85E3E, soft = 180 }
						)
					)
					body:Add(
						Shape.lathe(
							{ { 0, 4.8 }, { 3, 4 }, { 4, 0.2 }, { 0, 0.2 } },
							{ sides = 7, colour = 0x4A3040 }
						),
						side * 9,
						0,
						z
					)
				end
			end
			body:Paint(0xF9E3C4, function(x, y, z, _, ny)
				return ny < -0.5 and y > 30 or z > 30 and math.abs(x) < 6 and y < 80
			end)
			body:Add(Shape.ball(Vector3.new(7, 12, 8), 2):Paint(0xFFF3DC), 0, 58, -42)
			for i = 0, 13 do
				local side = i % 2 * 2 - 1
				body:Add(
					Shape.ball(Vector3.new(3, 4.4, 4.4), 1):Paint(0xFFE9C4),
					side * 14.6,
					52 + 5 * math.sin(i * 2.1),
					14 - i * 3.4
				)
			end
			return Brush.paint(make, body, {
				unit = 56,
				strokes = 50,
				size = 0.26,
				drips = 4,
				tones = nil,
				accents = { 0xF2A85A, 0x8A4A6B, 0xFFD9A0 },
			})
		end,
	},
	-- Its head; the joint with the neck at the origin, front +z. 34 across the ears.
	["painted/deer_head"] = function(make)
		local Shape = make.Shape
		local head = Shape.puff(
			{ { 0, 4, 4, 10.6 }, { 0, 0, 14, 6.8 } },
			{ detail = 4, blend = 0.4, colour = 0xD0814E }
		)
		head:Paint(0xF9E3C4, function(_, y, z)
			return z > 13 and y < 1.5
		end)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.ball(Vector3.new(14, 7, 4), 2):Paint(0xB96A44):Turn(0, 0, side * 16),
				side * 14,
				9,
				0
			)
			head:Add(
				Shape.ball(Vector3.new(9, 4, 2), 2):Paint(0xF7B7A8):Turn(0, 0, side * 16),
				side * 14,
				9,
				1.6
			)
		end
		local face = Brush.face(
			Shape,
			head,
			{ y = 7, apart = 5.6, size = 5, mouth = "smile", low = 9.4, iris = 0x8A5A2E, lift = 0.7 }
		)
		face:Add(Shape.ball(Vector3.new(6, 4.4, 4), 2):Paint(Brush.INK), 0, 2.6, 20.6)
		return Brush.paint(
			make,
			head,
			{ unit = 24, strokes = 20, size = 0.26, accents = { 0xF2A85A }, keep = { { 0, 5, 15, 12 } } },
			face
		)
	end,
	["painted/antlers"] = {
		landmark = true,
		make = function(make)
			return Brush.antlers(make, false)
		end,
	},
	["painted/antlers_bloom"] = {
		landmark = true,
		make = function(make)
			return Brush.antlers(make, true)
		end,
	},

	-- A firefly: mostly light. 3 across.
	["painted/firefly"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(2.2, 2.6, 2.2), 2):Paint(0xFFFFFF)
		for _, side in { -1, 1 } do
			out:Add(Brush.disc(Shape, 2.6, 1.5, 0xFFFFFF, 6):Turn(-30, 0, side * 28), side * 1.7, 1.2, 0)
		end
		return { make.Craft.piece(out, "Neon", { light = true }) }
	end,

	-- What the fireflies draw together: the line of a cat's head, 130 wide, around the way. Its eyes they are themselves.
	["painted/cat_line"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local half =
				{ { 14, -50 }, { 40, -40 }, { 57, -14 }, { 60, 16 }, { 60, 62 }, { 36, 47 }, { 13, 45 } }
			local round = {}
			for i, p in half do
				round[i] = { p[1], p[2], 0 }
				round[#half * 2 + 1 - i] = { -p[1], p[2], 0 }
			end
			local out = Shape.tube(round, 1.1, { closed = true, sides = 3, colour = 0xFFF0C0 })
			out:Add(Shape.tube(
				Brush.ring(9, function()
					return 25
				end),
				1,
				{ closed = true, sides = 3, colour = 0xFF9CB8 }
			))
			for _, side in { -1, 1 } do
				for _, row in { { -2, 4 }, { -12, -18 } } do
					out:Add(
						Shape.tube(
							{ { side * 44, row[1], 0 }, { side * 80, row[2], 0 } },
							0.8,
							{ sides = 3, colour = 0xFFF0C0 }
						)
					)
				end
			end
			return { make.Craft.piece(out, "Neon", { light = true }) }
		end,
	},

	-- The lake: a disc of water 128 across, its surface at 0, rings on it.
	["painted/lake"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local out = Shape.lathe({
				-- An edge on every light and every dark ring: sharp, and half of what an even grid takes.
				{ 0, 0 },
				{ 11.2, 0 },
				{ 18.7, 0 },
				{ 26.2, 0 },
				{ 33.7, 0 },
				{ 41.1, 0 },
				{ 48.6, 0 },
				{ 56.1, 0 },
				{ 63, 0.4 },
				{ 64, -1 },
				{ 61, -2.4 },
				{ 44, -2 },
				{ 28, -2 },
				{ 12, -2 },
				{ 0, -2 },
			}, { sides = 24, colour = 0x4FA8D8 })
			out:Paint(function(x, y, z, _, ny)
				local r = math.sqrt(x * x + z * z)
				local a = math.atan2(z, x)
				if ny < 0 and y < -0.5 then
					-- From below: squares, as this side of the world is made.
					local odd = (math.floor(x / 11) + math.floor(z / 11)) % 2
					return if odd == 0 then 0x5FBCF5 else 0x9FE2FF
				end
				local s = math.sin(r * 0.42 + math.sin(a * 5) * 0.7)
				return if s > 0.6 then 0xE8F6FF else mix(0x2E7FC0, 0x7FD0E0, 0.5 + 0.5 * s)
			end)
			return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.12, transparency = 0.2 }) }
		end,
	},
	-- The same lake at the moment somebody comes up through it: the water jumps aside and stands as a crown around the hole.
	["painted/lake_open"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local out = Shape.lathe({
				{ 27, 7 },
				{ 33.7, 1 },
				{ 41.1, 0 },
				{ 48.6, 0 },
				{ 56.1, 0 },
				{ 63, 0.4 },
				{ 64, -1 },
				{ 61, -2.4 },
				{ 44, -2 },
				{ 28, -0.5 },
				{ 26, 6.4 },
				{ 27, 7 },
			}, { sides = 24, colour = 0x4FA8D8, open = true })
			out:Warp(function(x, y, z)
				-- Drops at the tips of the crown.
				local tall = if y > 1 then 1 + 0.6 * math.sin(math.atan2(z, x) * 9) else 1
				return x, y * tall, z
			end)
			out:Paint(function(x, y, z, _, ny)
				local r = math.sqrt(x * x + z * z)
				if y > 3 then
					return 0xE8F6FF
				elseif ny < 0 and y < -0.5 then
					local odd = (math.floor(x / 11) + math.floor(z / 11)) % 2
					return if odd == 0 then 0x5FBCF5 else 0x9FE2FF
				end
				local s = math.sin(r * 0.42 + math.sin(math.atan2(z, x) * 5) * 0.7)
				return if s > 0.6 then 0xE8F6FF else mix(0x2E7FC0, 0x7FD0E0, 0.5 + 0.5 * s)
			end)
			return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.12, transparency = 0.2 }) }
		end,
	},
	-- What stands on it, in thick paint. Nothing within 26 studs of the middle.
	["painted/lake_town"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for i, row in SHORE do
				local a, r, k = row[1] * 2 * math.pi, row[2], row[4]
				local x, z = math.cos(a) * r, math.sin(a) * r
				out:Add(
					Shape.lathe(
						{ { 0, 1.6 }, { 9 * k, 1.2 }, { 10 * k, -0.6 }, { 0, -1 } },
						{ sides = 9, colour = 0x7FBF5A }
					),
					x,
					0,
					z
				)
				if row[3] == "tree" then
					out:Add(
						Shape.tube(
							{ { x, 0, z }, { x, 9 * k, z } },
							1.3 * k,
							{ sides = 5, colour = 0x7A4A5A }
						)
					)
					out:Add(
						Shape.ball(Vector3.new(11, 12, 11) * k, 2)
							:Lumps(1, 5, i)
							:Paint(if i % 2 == 0 then 0xFF9CC0 else 0x4FA85A),
						x,
						13 * k,
						z
					)
				else
					local tall = if row[3] == "tower" then 26 else 9
					local one = Shape.box(Vector3.new(9, tall, 9), { colour = 0xFFF0D0 }):Move(0, tall / 2, 0)
					one:Add(
						Shape.lathe(
							{ { 0, 8 }, { 7.6, 0 }, { 0, 0 } },
							{ sides = 8, colour = ROOFS[i % 3 + 1] }
						),
						0,
						tall,
						0
					)
					one:Add(Shape.box(Vector3.new(3, 4, 0.8), { colour = 0x3E6FB0 }), 0, 3, 4.5)
					out:Add(one:Scale(k):Turn(0, 90 - math.deg(a), 0), x, 0, z)
				end
			end
			return Brush.paint(
				make,
				out,
				{ unit = 40, strokes = 36, size = 0.24, accents = { 0xFFF3C8, 0xB388E0 } }
			)
		end,
	},
	-- The same town upside down, as somebody else drew it: all of cubes.
	["painted/lake_cubes"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			local function cube(x, y, z, sx, sy, sz, colour)
				out:Add(Shape.box(Vector3.new(sx, sy, sz), { colour = colour }), x, -y - sy / 2 - 1.8, z)
			end
			for i, row in SHORE do
				local a, r, k = row[1] * 2 * math.pi, row[2], row[4]
				local x, z = math.cos(a) * r, math.sin(a) * r
				local u = 2.6 * k
				cube(x, 0, z, u * 6, u * 0.8, u * 6, 0x6FD04E)
				if row[3] == "tree" then
					cube(x, u * 0.8, z, u, u * 2.4, u, 0x9A5A3E)
					cube(x, u * 3, z, u * 4, u * 2, u * 4, if i % 2 == 0 then 0xFF7FB6 else 0x2EA85A)
					cube(x, u * 5, z, u * 2.4, u * 1.2, u * 2.4, if i % 2 == 0 then 0xFFA8CE else 0x4FCF6E)
				else
					local tall = if row[3] == "tower" then u * 10 else u * 3.4
					cube(x, u * 0.8, z, u * 3.6, tall, u * 3.6, 0xFFF0D0)
					for step = 0, 2 do
						cube(
							x,
							u * 0.8 + tall + step * u * 0.8,
							z,
							u * (4.4 - step * 1.4),
							u * 0.8,
							u * (4.4 - step * 1.4),
							ROOFS[i % 3 + 1]
						)
					end
					cube(x, u * 1.2, z, u, u * 1.6, u * 3.9, 0x2E5FD0)
				end
			end
			-- A fish of nine cubes, and a second eye on the other side.
			for _, at in
				{ { 0, 0, 3 }, { 2.8, 0, 2 }, { -2.8, 0, 2 }, { 5.4, 0, 1 }, { 7.6, 1, 1 }, { 7.6, -1, 1 } }
			do
				cube(34 + at[1], 24 - at[2] * 2.6 - at[3] * 1.3, -30, 2.7, at[3] * 2.7, 2.7, 0xFF9A3E)
			end
			for _, side in { -1, 1 } do
				cube(31.4, 23, -30 + side * 1.4, 1.2, 1.2, 0.5, 0x1C2536)
			end
			Brush.lit(out)
			out:Shade({ top = 0.1, bottom = 0, hollow = 0.2, contact = 0.2, fall = 0, under = 0.1 })
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
}
