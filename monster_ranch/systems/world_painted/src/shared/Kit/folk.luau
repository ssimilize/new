-- Who lives in the Painted Forest. All of them work here. Feet at 0, front +z.
local Brush = require(script.Parent.Parent.Brush)

local function limb(Shape, a, b, from, to, colour)
	return Shape.tube({ a, b }, function(t)
		return from + (to - from) * t
	end, { sides = 5, colour = colour, soft = 180 })
end
-- A small brush, tip up at y = 0, `long` down.
local function brush(Shape, long, colour, wood)
	local out = Shape.lathe(
		{ { 0, 0 }, { long * 0.07, -long * 0.12 }, { long * 0.045, -long * 0.26 } },
		{ sides = 6, colour = colour }
	)
	out:Add(Shape.lathe({
		{ long * 0.05, -long * 0.24 },
		{ long * 0.05, -long * 0.36 },
		{ long * 0.035, -long },
		{ 0, -long },
	}, {
		sides = 6,
		colour = wood or 0xD99A52,
	}))
	return out
end
local function beret(Shape, r, colour)
	local out = Shape.lathe(
		{ { 0, r * 0.42 }, { r * 0.8, r * 0.36 }, { r * 1.05, r * 0.12 }, { r * 0.7, 0 }, { 0, 0 } },
		{
			sides = 10,
			colour = colour,
		}
	)
	return out:Add(Shape.ball(r * 0.22, 1):Paint(colour), 0, r * 0.5, 0)
end

local function fox(make)
	local Shape = make.Shape
	local body = Shape.puff(
		{ { 0, 4.4, 0, 3.4 }, { 0, 7, 0.6, 2.8 } },
		{ detail = 3, blend = 0.4, colour = 0xF08A3E }
	)
	body:Paint(0xFFF0DC, function(x, y, z)
		return z > 1.8 and math.abs(x) < 1.9 and y < 7.4
	end)
	local head = Shape.ball(Vector3.new(8, 6.6, 6.6), 3):Paint(0xF08A3E)
	head:Paint(0xFFF0DC, function(_, y, z)
		return y < -0.9 and z > 0.6
	end)
	for _, side in { -1, 1 } do
		head:Add(
			Shape.lathe({ { 0, 3.8 }, { 1.7, 0 }, { 0, -0.6 } }, { sides = 5, colour = 0xD9602E })
				:Turn(0, 0, -side * 22),
			side * 2.6,
			2.5,
			0
		)
		body:Add(limb(Shape, { side * 1.6, 3, 0.8 }, { side * 1.8, 0.3, 1.6 }, 1.3, 1.1, 0x8A4A3E))
		body:Add(limb(Shape, { side * 2.6, 6.4, 1 }, { side * 4.2, 5, 3.4 }, 0.9, 0.8, 0x8A4A3E))
	end
	-- Its tail is a brush, and full.
	local tail = Shape.tube(
		{ { 0, 2.6, -2.4 }, { 3, 2.8, -6 }, { 6.4, 6.6, -7 }, { 7, 12, -5.6 }, { 6, 16.4, -4.6 } },
		function(t)
			return 0.7 + 1.9 * math.sin(math.min(t * 1.12, 1) * math.pi) ^ 0.8 * (0.4 + 0.6 * t)
		end,
		{ sides = 7, smooth = 1, colour = 0xF08A3E, soft = 180 }
	)
	tail:Paint(function(_, y, _, _, _, _, colour)
		return if y > 11.4 then 0x3E86D8 elseif y > 9.6 then 0xF2BE4A else colour
	end)
	body:Add(tail)
	head:Add(beret(Shape, 2.6, 0x2E4FA5):Turn(0, 0, 14), -1, 3, 0)
	return body, head
end
local FOX_FACE = { y = 0.6, apart = 1.9, size = 1.6, mouth = "cat", low = 2.1, iris = 0x3E9F5E }

return {
	-- The master. Beret, moustache of feathers, a palette under its wing. 17 high.
	["painted/owl"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 15 }, { 3.6, 14.4 }, { 5.4, 11 }, { 5.8, 6 }, { 4, 1 }, { 0, 0.4 } },
			{
				sides = 14,
				smooth = 2,
				colour = 0x8A6BC0,
			}
		)
		body:Paint(0xF6E3C0, function(x, y, z)
			return z > 2
				and (y < 7.4 and math.abs(x) < 3.6 or y > 8 and (math.abs(x) - 2.2) ^ 2 + (y - 11) ^ 2 < 7)
		end)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.lathe({ { 0, 3 }, { 1.1, 0 }, { 0, -0.6 } }, { sides = 5, colour = 0x6B4BA0 })
					:Turn(0, 0, -side * 30),
				side * 3.2,
				14,
				0
			)
			body:Add(
				Shape.ball(Vector3.new(2.4, 9, 6), 2):Paint(0x5B3E98):Turn(0, 0, side * 24),
				side * 6,
				7,
				0.6
			)
			body:Add(Shape.box(Vector3.new(2, 0.8, 2.6), { colour = 0xF2A03E }), side * 2, 0.4, 2)
		end
		body:Add(beret(Shape, 4, 0xD9402E):Turn(0, 0, -12), 1, 14.4, 0)
		local palette = Shape.slab(Shape.Outline.circle(4, 12), 0.6, { colour = 0xD99A52 }):Scale(1, 0.8, 1)
		for i, tone in { 0xE4572E, 0x3E86D8, 0xF6C445, 0x5FB873 } do
			local a = i * 1.1
			palette:Add(
				Shape.ball(Vector3.new(1.5, 1.5, 0.9), 1):Paint(tone),
				math.cos(a) * 2.4,
				math.sin(a) * 1.9,
				0.5
			)
		end
		body:Add(palette:Turn(-20, 20, 0), -7, 5.6, 4.2)
		body:Add(brush(Shape, 9, 0xE4572E):Turn(24, 0, -26), 8.4, 12, 4.4)
		local face = Brush.face(Shape, body, {
			y = 11,
			apart = 2.2,
			size = 2.3,
			mood = "wide",
			mouth = "smile",
			low = 9,
			iris = 0xF2A03E,
			look = { 0, -0.2 },
		})
		face:Add(
			Shape.lathe({ { 0, 0 }, { 0.8, 1.5 }, { 0, 1.9 } }, { sides = 5, colour = 0xF2A03E }),
			0,
			8.3,
			5.3
		)
		return Brush.paint(
			make,
			body,
			{ unit = 13, strokes = 25, size = 0.24, accents = { 0xC9A0F0 }, keep = { { 0, 11, 5.4, 4.8 } } },
			face
		)
	end,

	["painted/fox"] = function(make)
		local Shape = make.Shape
		local body, head = fox(make)
		local face = Brush.face(Shape, head, FOX_FACE)
		face:Add(Shape.ball(Vector3.new(1.1, 0.8, 0.8), 1):Paint(Brush.INK), 0, -0.4, 3.4)
		body:Add(head, 0, 11.4, 1)
		return Brush.paint(make, body, {
			unit = 12,
			strokes = 24,
			size = 0.24,
			accents = { 0xFFC95A },
			keep = { { 0, 11.4, 4.4, 4.4 } },
		}, face:Move(0, 11.4, 1))
	end,

	-- Its spines are brushes. It is not allowed to sit on sofas. 10 high.
	["painted/hedgehog"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(10, 8.6, 10), 3):Paint(0xB57A4E):Move(0, 4.4, 0)
		body:Paint(0xF9DDB8, function(_, y, z)
			return z > 1.8 and y < 6.8
		end)
		local tones = { 0xE4572E, 0x3E86D8, 0xF6C445, 0x5FB873, 0xF7A8C4, 0xB06BD0 }
		local n = 0
		for ring = 0, 2 do
			local tilt = math.rad(18 + ring * 32)
			for k = 0, 3 + ring * 2 do
				local a = (k + 0.5 * (ring % 2)) / (4 + ring * 2) * 2 * math.pi
				local x, y, z = math.sin(tilt) * math.cos(a), math.cos(tilt), math.sin(tilt) * math.sin(a)
				if z < 0.62 then
					n += 1
					body:Add(
						Shape.lathe(
							{ { 0, 7.6 }, { 0.75, 6.2 }, { 0.42, 5 }, { 0.3, 3 }, { 0, 3 } },
							{ sides = 5, colour = tones[n % 6 + 1] }
						)
							:Turn(math.deg(tilt), 0, 0)
							:Turn(0, 90 - math.deg(a), 0),
						x * 1.2,
						y * 1.2 + 4.2,
						z * 1.2 - 0.6
					)
				end
			end
		end
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(Vector3.new(2, 1.2, 3), 1):Paint(0x8A5A3E), side * 2.4, 0.5, 3)
		end
		body:Add(Shape.ball(1.5, 2):Paint(Brush.INK), 0, 3.9, 5.3)
		local face = Brush.face(
			Shape,
			body,
			{ y = 5, apart = 1.7, size = 1.5, mouth = "smile", low = 2.5, iris = 0x8A5A3E }
		)
		return Brush.paint(
			make,
			body,
			{ unit = 9, strokes = 10, size = 0.24, keep = { { 0, 4.4, 4.6, 3.8 } } },
			face
		)
	end,

	-- Its house is a palette. It has been on the way to this picture since Tuesday. 11 high.
	["painted/snail"] = function(make)
		local Shape = make.Shape
		local body = Shape.tube(
			{ { 0, 0.8, -7 }, { 0, 1.2, -2 }, { 0, 1.6, 3 }, { 0, 4.4, 5.4 }, { 0, 7, 5.6 } },
			function(t)
				return 0.7 + 1.5 * math.sin(math.min(t * 1.25, 1) * math.pi / 2)
			end,
			{ sides = 8, smooth = 2, colour = 0xF2C9A0, soft = 180 }
		)
		local shell = Shape.slab(Shape.Outline.circle(5.4, 14), 2.2, { colour = 0xD99A52 }):Scale(1.1, 1, 1)
		for i, tone in { 0xE4572E, 0xF6C445, 0x5FB873, 0x3E86D8, 0xB06BD0, 0xF7A8C4 } do
			local a = i * 0.86
			for _, side in { -1, 1 } do
				shell:Add(
					Shape.ball(Vector3.new(2, 2, 1.2), 1):Paint(tone),
					math.cos(a) * 3.6,
					math.sin(a) * 3.4,
					side * 1.2
				)
			end
		end
		body:Add(shell:Turn(0, 90, 0), 0, 6.4, -2)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			body:Add(limb(Shape, { side * 0.8, 7.6, 5.6 }, { side * 1.6, 10.6, 6.2 }, 0.4, 0.35, 0xF2C9A0))
			body:Add(Shape.ball(2, 2):Paint(0xF2C9A0), side * 1.7, 11, 6.2)
			face:Add(Brush.eye(Shape, 1.3, side, { mood = "wide", lash = false }), side * 1.7, 11, 7.3)
		end
		Brush.on(body, Brush.line(Shape, { { -0.9, 0 }, { 0, -0.5 }, { 0.9, 0 } }, 0.2), 0, 6.2, face, 0.2)
		return Brush.paint(
			make,
			body,
			{ unit = 9, strokes = 15, size = 0.22, keep = { { 0, 9, 6, 4 } } },
			face
		)
	end,

	-- Five tubes of paint on many feet; the first one has a face and no lid. 20 long.
	["painted/caterpillar"] = function(make)
		local Shape = make.Shape
		local body = Shape.new()
		local tones = { 0xE4572E, 0xF6C445, 0x5FB873, 0x3E86D8, 0xB06BD0 }
		for i, tone in tones do
			local z, y = 7 - (i - 1) * 4.2, 2.6 + 1.5 * math.sin(i * 1.5)
			body:Add(
				Shape.lathe({
					{ 0, 2.1 },
					{ 2.3, 2 },
					{ 2.4, 1.3 },
					{ 2.5, -0.9 },
					{ 2.4, -1.5 },
					{ 1.4, -2.2 },
					{ 0, -2.2 },
				}, { sides = 7, colour = 0xF4F2EE, soft = 30 })
					:Paint(tone, function(_, h)
						return h > -1.2 and h < 1.5
					end)
					:Turn(90, 0, 0),
				0,
				y,
				z
			)
			for _, side in { -1, 1 } do
				body:Add(Shape.ball(Vector3.new(1.2, 1.4, 1.4), 1):Paint(0x3A3550), side * 1.7, y - 2.4, z)
			end
		end
		local head = Shape.ball(6.4, 3):Paint(0xF79A3E)
		for _, side in { -1, 1 } do
			head:Add(limb(Shape, { side * 1.2, 2.6, 0 }, { side * 2.4, 5.4, 0.4 }, 0.3, 0.24, 0x3A3550))
			head:Add(Shape.ball(1.3, 1):Paint(0xE4572E), side * 2.4, 5.6, 0.4)
		end
		local face = Brush.face(Shape, head, { y = 0.6, apart = 1.4, size = 1.5, mouth = "laugh", low = 1.6 })
		body:Add(head, 0, 5.4, 10)
		return Brush.paint(
			make,
			body,
			{ unit = 9, strokes = 13, size = 0.22, keep = { { 0, 5.4, 13, 3.6 } } },
			face:Move(0, 5.4, 10)
		)
	end,

	-- A frog with the finest moustache of the forest. 10 high.
	["painted/frog"] = function(make)
		local Shape = make.Shape
		local body = Shape.puff(
			{ { 0, 3.4, 0, 3.8 }, { 0, 6, 1, 3.4 } },
			{ detail = 3, blend = 0.4, colour = 0x5FB84E }
		)
		body:Paint(0xE8F2A0, function(_, y, z)
			return z > 2.2 and y < 5.2
		end)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(3, 2):Paint(0x5FB84E), side * 2.2, 9, 1.4)
			face:Add(Brush.eye(Shape, 1.8, side, { mood = "wide", lash = false }), side * 2.2, 9, 3)
			body:Add(Shape.ball(Vector3.new(3.4, 3, 5), 2):Paint(0x3E9A4A), side * 3.8, 1.5, 0.4)
			body:Add(Shape.ball(Vector3.new(2.6, 0.9, 3.4), 1):Paint(0x8ACF5A), side * 3.4, 0.4, 3.4)
			-- Turned up at the ends, waxed.
			face:Add(Shape.tube({
				{ 0, 5.6, 4.9 },
				{ side * 1.8, 5.2, 5 },
				{ side * 3.6, 6.2, 4.6 },
				{ side * 4.3, 8, 4.4 },
				{ side * 3.6, 8.7, 4.5 },
			}, function(t)
				return 0.5 * (1 - t) + 0.12
			end, { sides = 5, smooth = 2, colour = Brush.INK, soft = 180 }))
			Brush.on(body, Brush.disc(Shape, 1.5, 1, 0xF28C8C, 8), side * 3, 5.6, face, 0.3)
		end
		Brush.on(body, Brush.line(Shape, { { -1.3, 0 }, { 0, -0.5 }, { 1.3, 0 } }, 0.24), 0, 4.4, face, 0.3)
		return Brush.paint(
			make,
			body,
			{ unit = 9, strokes = 18, size = 0.22, accents = { 0xC8E85A }, keep = { { 0, 7, 4.4, 4.4 } } },
			face
		)
	end,

	-- Rides on a pencil and has somewhere to be. 17 long.
	["painted/mouse"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 9 }, { 0.24, 8.2 }, { 1, 6 }, { 1, -6.4 }, { 1.1, -6.6 }, { 1.1, -8 }, { 0, -8.4 } },
			{ sides = 6, colour = 0xF6B93A, soft = 20 }
		)
		out:Paint(function(_, y, _, _, _, _, colour)
			return if y > 8
				then Brush.INK
				elseif y > 6 then 0xF2D3A0
				elseif y < -7 then 0xF28C9C
				elseif y < -6.2 then 0xC9CCD6
				else colour
		end)
		out:Turn(90, 0, 0)
		out:Add(Shape.ball(Vector3.new(4, 4.6, 4), 2):Paint(0xB9BCCB), 0, 2.8, -1)
		local head = Shape.ball(Vector3.new(4.6, 4, 4.4), 3):Paint(0xB9BCCB)
		for _, side in { -1, 1 } do
			head:Add(Shape.ball(Vector3.new(3, 3, 0.9), 2):Paint(0xF2B3BE), side * 2.2, 2, -0.4)
			out:Add(limb(Shape, { side * 1.4, 3.4, 0 }, { side * 0.9, 1.2, 2.2 }, 0.5, 0.45, 0xB9BCCB))
			out:Add(limb(Shape, { side * 1.4, 1.6, -1 }, { side * 1.9, -0.6, 0.6 }, 0.6, 0.5, 0xB9BCCB))
		end
		head:Add(beret(Shape, 1.7, 0xE4572E):Turn(0, 0, 14), -0.6, 1.8, 0)
		out:Add(
			Shape.tube(
				{ { 0, 1.4, -2.8 }, { 1, 2.4, -5 }, { -0.6, 4, -6.4 }, { 0.8, 5.6, -7.4 } },
				0.24,
				{ sides = 4, smooth = 2, colour = 0xF2B3BE }
			)
		)
		local face = Brush.face(Shape, head, { y = 0.3, apart = 1, size = 1.05, mouth = "laugh", low = 1.1 })
		out:Add(head, 0, 6.4, 0)
		return Brush.paint(
			make,
			out,
			{ unit = 9, strokes = 9, size = 0.18, keep = { { 0, 6.4, 2, 2.6 } } },
			face:Move(0, 6.4, 0)
		)
	end,

	-- A paper bird, folded from a picture. Without its wings; 24 long, looks along +z.
	["painted/crane"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local part = out:Part("box")
		local function fold(points, a, b)
			local ids = {}
			for i, p in points do
				ids[i] = out:Vertex(p[1], p[2], p[3])
			end
			-- Both sides of the paper.
			out:Triangle(ids[1], ids[2], ids[3], a, -1, part)
			out:Triangle(ids[1], ids[3], ids[2], b, -1, part)
		end
		local white, blue = 0xFFFDF4, 0x7FB4EE
		for _, s in { -1, 1 } do
			fold({ { 0, 3, 0 }, { s * 2.4, 0, 3 }, { s * 2.4, 0, -3 } }, white, white)
			fold({ { 0, -2.4, 0 }, { s * 2.4, 0, 3 }, { s * 2.4, 0, -3 } }, blue, blue)
			fold({ { 0, 3, 0 }, { 0, 0, 5 }, { s * 2.4, 0, 3 } }, white, white)
			fold({ { 0, 3, 0 }, { 0, 0, -5 }, { s * 2.4, 0, -3 } }, white, white)
			fold({ { 0, -2.4, 0 }, { 0, 0, 5 }, { s * 2.4, 0, 3 } }, blue, blue)
			fold({ { 0, -2.4, 0 }, { 0, 0, -5 }, { s * 2.4, 0, -3 } }, blue, blue)
			-- Neck and head, tail.
			fold({ { s * 1.1, 0.6, 3 }, { 0, 7.6, 9.4 }, { 0, -0.6, 4.6 } }, white, white)
			fold({ { s * 1.1, 0.6, 3 }, { 0, 7.6, 9.4 }, { 0, 2, 3 } }, 0xF7C9D4, 0xF7C9D4)
			fold({ { 0, 7.8, 9 }, { s * 0.8, 6.6, 9.4 }, { 0, 5.4, 12.8 } }, 0xE4572E, 0xE4572E)
			fold({ { s * 1.1, 0.6, -3 }, { 0, 7, -12 }, { 0, -0.6, -4.6 } }, white, white)
			fold({ { s * 1.1, 0.6, -3 }, { 0, 7, -12 }, { 0, 2, -3 } }, 0xF7C9D4, 0xF7C9D4)
			out:Add(Brush.disc(Shape, 0.6, 0.7, Brush.INK, 6):Turn(0, s * 90, 0), s * 0.62, 7, 9.7)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- One wing, from its joint at the origin along +x. 16 long.
	["painted/crane_wing"] = function(make)
		local Shape = make.Shape
		local out = Shape.sheet(16, 6.4, {
			cells = { 5, 3 },
			thick = 0.16,
			colour = 0xFFFDF4,
			at = function(u, v)
				return u * 16, 1.6 * math.sin(u * 2.4), (v - 0.5) * 6.4 * (1 - 0.72 * u) - u * u * 3
			end,
		})
		out:Paint(function(x, y, z, _, ny)
			if ny < 0 then
				return if math.sin(x * 1.3 + z) > 0.2 then 0x7FB4EE else 0xBFDDF7
			end
			return if math.sin(x * 0.9 - z * 0.8 + y) > 0.45 then 0xF7B7C8 else 0xFFFDF4
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
}
