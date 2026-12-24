--[[
	Beast: the heads that live in the Painted Forest, about 90 across, around the origin, their faces at +z. Four are the crowns of
	the tower, one a season: a rabbit in blossom, a bear of leaves, a lion whose mane is autumn, an owl of snow. The fifth is the
	fox who paints all of it. Each has a body (in a fine and in a rough version, for the painted one and for the pencil drawing),
	a carved face and the way its fur was brushed: away from the nose.
]]

type Any = any

local Brush = require(script.Parent.Brush)

local Beast = {}

local WHITE, NIGHT = 0xFFF8EE, 0x2C2140

-- Which way the hair lies: from the nose outwards and back.
local function away(y: number, z: number): any
	return function(px, py, pz)
		local dx, dy, dz = px, py - y, pz - z
		return dx, dy + 0.15 * math.sin(px * 0.2), dz
	end
end

-- An ear: a leaf that is thick, `long` high from its foot, a second colour in its hollow.
local function ear(Shape: Any, wide: number, long: number, colour: number, inside: number, fine: boolean): Any
	local out = Shape.lathe({
		{ wide * 0.36, 0 },
		{ wide * 0.5, long * 0.35 },
		{ wide * 0.42, long * 0.7 },
		{ wide * 0.2, long * 0.93 },
		{ 0, long },
	}, { sides = if fine then 12 else 8, smooth = 1, colour = colour, soft = 180 }):Scale(1, 1, 0.42)
	out:Add(
		Shape.lathe({
			{ wide * 0.2, long * 0.06 },
			{ wide * 0.33, long * 0.36 },
			{ wide * 0.24, long * 0.68 },
			{ 0, long * 0.86 },
		}, { sides = 8, smooth = 1, colour = inside, soft = 180 }):Scale(1, 1, 0.3),
		0,
		0,
		wide * 0.15
	)
	return out
end

-- A blossom with five leaves, `size` across, lying in the plane z = 0.
function Beast.blossom(Shape: Any, size: number, colour: number, heart: number): Any
	local out = Shape.new()
	for i = 0, 4 do
		local a = i / 5 * 2 * math.pi
		out:Add(
			Shape.ball(Vector3.new(size * 0.56, size * 0.56, size * 0.24), 1):Paint(colour):Soft(180),
			math.cos(a) * size * 0.27,
			math.sin(a) * size * 0.27,
			0
		)
	end
	out:Add(Shape.ball(Vector3.new(size * 0.3, size * 0.3, size * 0.24), 2):Paint(heart), 0, 0, size * 0.09)
	return out
end

-- Puts something on the skin of a body, looking outwards; from the middle in the direction of angles in degrees.
local function on(body: Any, thing: Any, turn: number, tilt: number, rx: number, ry: number, rz: number)
	local a, b = math.rad(turn), math.rad(tilt)
	body:Add(
		thing:Turn(-tilt, turn, 0),
		math.sin(a) * math.cos(b) * rx,
		math.sin(b) * ry,
		math.cos(a) * math.cos(b) * rz
	)
end

-- A patch of another colour on the front: an ellipse around (x, y), only where the body is in front of z.
local function patch(x: number, y: number, rx: number, ry: number, front: number): any
	return function(px: number, py: number, pz: number): number
		return math.min(1 - ((px - x) / rx) ^ 2 - ((py - y) / ry) ^ 2, (pz - front) / 8)
	end
end

-- { body = function(Shape, fine), base, tones, accents, face, nose = { y, z } } and what is laid on when it is painted.
Beast.Kinds = {
	rabbit = {
		base = 0xFF9CC0,
		tones = { 0xC43E84, 0xEE6FA2, 0xFF9CC0, 0xFFD9E4 },
		accents = { 0xFFF3D0, 0xC58BE8, 0xFFF3D0 },
		nose = { -9, 40 },
		body = function(Shape: Any, fine: boolean): Any
			local base = 0xFF9CC0
			local out = Shape.puff({
				{ 0, 4, 0, 36 },
				{ 20, -10, 12, 21 },
				{ -20, -10, 12, 21 },
			}, { detail = if fine then 5 else 3, blend = 0.4, colour = base })
			for _, side in { -1, 1 } do
				-- One ear stands, the other has not decided.
				local one = ear(Shape, 25, 62, base, 0xFFE2D0, fine)
				if side > 0 then
					one:Warp(function(x, y, z)
						local t = math.max(0, y - 30) / 32
						return x + 21 * t * t, y - 13 * t * t, z + 5 * t
					end)
				end
				out:Add(one:Turn(-6, side * 8, side * -14), side * 16, 31.6, -4)
			end
			out:Split(patch(0, -13, 21, 14, 16), WHITE)
			return out
		end,
		face = {
			cute = true,
			cell = 0.7,
			y = 6.3,
			size = 18,
			apart = 1.02,
			mouth = "laugh",
			wide = 0.9,
			teeth = 2,
			iris = 0x7A4FD0,
			pupil = 0.66,
			nose = { colour = 0xD8336F, wide = 0.42, tall = 0.26, y = 0.62 },
			cheeks = 0xFF6FA0,
			lid = 0.04,
		},
	},
	bear = {
		base = 0x4FB255,
		tones = { 0x135A5E, 0x25894F, 0x57B84E, 0xC6E45E },
		accents = { 0xF6D245, 0x2F9FB8, 0xE9F08A },
		nose = { -9, 42 },
		body = function(Shape: Any, fine: boolean): Any
			local base = 0x4FB255
			local out = Shape.puff({
				{ 0, 3, 0, 39 },
				{ 0, 14, -4, 34 },
				{ 0, -12, 24, 21 },
			}, { detail = if fine then 5 else 3, blend = 0.36, colour = base })
			for _, side in { -1, 1 } do
				local one = Shape.ball(Vector3.new(29, 28, 15), if fine then 3 else 2):Paint(base):Soft(180)
				one:Add(Shape.ball(Vector3.new(18, 17, 8), 2):Paint(0xF6D86A):Soft(180), 0, -1, 5.6)
				out:Add(one:Turn(-8, side * 16, side * -20), side * 31, 37, 2)
			end
			out:Split(patch(0, -12, 25, 17, 14), 0xE9F2A0)
			return out
		end,
		face = {
			cute = true,
			cell = 0.7,
			y = 9,
			size = 16.5,
			apart = 1.02,
			mouth = "smile",
			wide = 1.1,
			iris = 0xC97A2A,
			pupil = 0.64,
			nose = { colour = 0x3A2430, wide = 0.7, tall = 0.46, y = 0.66 },
			muzzle = 0.62,
			cheeks = 0xF6A03C,
			lid = 0.08,
		},
	},
	lion = {
		base = 0xFFB73A,
		tones = { 0xD8661E, 0xF2932A, 0xFFBE46, 0xFFE58C },
		accents = { 0xFFF0B0, 0xE4572E },
		nose = { -8, 38 },
		body = function(Shape: Any, fine: boolean): Any
			local base = 0xFFB73A
			local out = Shape.puff({
				{ 0, 0, 6, 31 },
				{ 0, -13, 22, 17 },
			}, { detail = if fine then 5 else 3, blend = 0.4, colour = base })
			for _, side in { -1, 1 } do
				local one = Shape.ball(Vector3.new(17, 17, 10), 2):Paint(base):Soft(180)
				one:Add(Shape.ball(Vector3.new(10, 10, 5), 2):Paint(0xFFE9C0):Soft(180), 0, -1, 3.6)
				out:Add(one:Turn(-6, side * 14, side * -24), side * 25, 27, 12)
			end
			out:Split(patch(0, -14, 21, 13, 14), WHITE)
			return out
		end,
		face = {
			cute = true,
			cell = 0.7,
			y = 6,
			size = 15.5,
			apart = 0.96,
			mouth = "grin",
			wide = 1.2,
			teeth = "row",
			iris = 0x2FA08A,
			pupil = 0.6,
			nose = { colour = 0x8A3226, wide = 0.66, tall = 0.42, y = 0.64 },
			muzzle = 0.6,
			cheeks = 0xF27A3A,
			lid = 0.12,
			angle = 0.25,
		},
	},
	owl = {
		base = 0x9DB9F0,
		tones = { 0x5A6CCB, 0x86A4EA, 0xB4CDF8, 0xE6F0FF },
		accents = { 0xF7B7D0, 0x9FE0F0, 0xFFFFFF },
		nose = { 0, 36 },
		body = function(Shape: Any, fine: boolean): Any
			local base = 0x9DB9F0
			local out = Shape.puff({
				{ 0, 6, 0, 38 },
				{ 0, -14, -2, 34 },
				{ 17, 8, 13, 22 },
				{ -17, 8, 13, 22 },
			}, { detail = if fine then 5 else 3, blend = 0.3, colour = base })
			for _, side in { -1, 1 } do
				-- Horns of feathers.
				out:Add(
					Shape.lathe(
						{ { 0, 34 }, { 3.4, 24 }, { 8.6, 10 }, { 10, 0 }, { 0, -4 } },
						{ sides = if fine then 9 else 6, smooth = 1, colour = base, soft = 180 }
					)
						:Scale(1, 1, 0.55)
						:Turn(-10, side * 14, side * -34),
					side * 24,
					32,
					4
				)
			end
			return out
		end,
		face = {
			cute = true,
			cell = 0.7,
			y = 9,
			size = 21,
			apart = 0.86,
			mouth = false,
			iris = 0xF6B928,
			pupil = 0.62,
			cheeks = 0xF7A6C0,
			lid = 0.14,
		},
	},
	fox = {
		base = 0xF47A2C,
		tones = { 0xC23E22, 0xE8602A, 0xF98A34, 0xFFC56A },
		accents = { 0xFFD98A, 0xD8407A },
		nose = { -13, 50 },
		body = function(Shape: Any, fine: boolean): Any
			local base = 0xF47A2C
			local out = Shape.puff({
				{ 0, 4, 0, 32 },
				{ 22, -9, 8, 17 },
				{ -22, -9, 8, 17 },
				{ 0, -12, 26, 13 },
				{ 0, -14, 38, 8 },
			}, { detail = if fine then 6 else 4, blend = 0.42, colour = base })
			-- White from the cheeks down to the chin, and up in two peaks beside the nose.
			out:Split(function(x, y, z)
				local side = math.abs(x)
				return -7
					- y
					+ 0.42 * math.max(0, side - 6)
					- 0.5 * math.max(0, 8 - side)
					- 0.1 * math.max(0, z - 30)
			end, WHITE)
			for _, side in { -1, 1 } do
				local one = ear(Shape, 27, 38, base, WHITE, fine)
				one:Paint(NIGHT, function(_, y)
					return y > 25
				end)
				out:Add(one:Turn(-8, side * 16, side * -22), side * 22, 24, -2)
				-- The tuft of her cheek.
				for k = 0, 1 do
					out:Add(
						Shape.lathe(
							{ { 0, 21 }, { 3, 14 }, { 7, 4 }, { 7, 0 }, { 0, -3 } },
							{ sides = 7, smooth = 1, colour = WHITE, soft = 180 }
						)
							:Scale(1, 1, 0.6)
							:Turn(0, 0, side * -(98 + 26 * k)),
						side * (31 - 5 * k),
						-9 - 8 * k,
						6
					)
				end
			end
			return out
		end,
		face = {
			cute = true,
			cell = 0.6,
			y = 7,
			size = 16.5,
			apart = 1.02,
			mouth = "smile",
			wide = 1.2,
			iris = 0x35A06A,
			pupil = 0.62,
			nose = false,
			cheeks = false,
			lid = 0.12,
			angle = 0.2,
		},
	},
} :: { [string]: Any }

-- Whatever a kind wears, laid on after the paint.
local function dress(make: any, kind: string, out: Any)
	local Shape, Details = make.Shape, make.Craft.Details
	if kind == "rabbit" then
		-- A wreath of blossom between the ears.
		for i, row in
			{
				{ 0, 57, 17 },
				{ -31, 45, 14 },
				{ 31, 45, 14 },
				{ -56, 28, 11 },
				{ 56, 28, 11 },
				{ 14, 74, 12 },
			}
		do
			on(
				out,
				Beast.blossom(Shape, row[3], if i % 2 == 0 then 0xFFE3EC else 0xFFF8F2, 0xF6B928),
				row[1],
				row[2],
				37,
				41,
				37
			)
		end
	elseif kind == "bear" then
		on(out, Beast.blossom(Shape, 23, 0xFFF8EE, 0xF6A52A), 52, 47, 41, 43, 40)
		for i = 0, 1 do
			on(
				out,
				Shape.slab(Shape.Outline.leaf(17, 9, 8), 1.2, { puff = 1, rings = 1, colour = 0xB9DE4E })
					:Turn(0, 0, 70 - 150 * i),
				66 - 26 * i,
				36 + 26 * i,
				43,
				45,
				42
			)
		end
	elseif kind == "lion" then
		-- The mane: autumn leaves in three rings, dark behind, bright in front.
		local reds = { { 0x8E2436, 0xC9402E }, { 0xC9402E, 0xF2742A }, { 0xE8661F, 0xFFB030 } }
		for ring, tone in reds do
			local count = 13 + ring % 2
			for i = 0, count - 1 do
				local a = (i + 0.5 * (ring % 2)) / count * 2 * math.pi
				local x, y = math.cos(a), math.sin(a)
				local size = (33 - 4 * ring) * (1 + 0.14 * math.sin(i * 2.7 + ring))
				local leaf = Shape.slab(Shape.Outline.leaf(size * 1.5, size * 0.8, 5), 1.6, {
					puff = 2,
					rings = 1,
					colour = tone[1],
				})
				leaf:Paint(function(_, py)
					return Shape.Colour.mix(tone[1], tone[2], math.clamp(py / size / 1.5 + 0.5, 0, 1))
				end)
				local far = 41 - 5 * ring
				out:Add(
					leaf:Turn(-16 - 8 * ring, 0, 0):Turn(0, 0, math.deg(a) - 90),
					x * far,
					y * far,
					-6 + 7 * ring
				)
			end
		end
	elseif kind == "owl" then
		out:Add(
			Shape.lathe(
				{ { 0, 6 }, { 5.6, 3 }, { 5, -5 }, { 0, -15 } },
				{ sides = 8, smooth = 1, colour = 0xF6A52A, soft = 180 }
			):Turn(24, 0, 0),
			0,
			-1,
			(out:Front(0, 0) or 40) - 1
		)
		-- Snow has fallen on her, and stayed.
		out:Add(Shape.ball(Vector3.new(50, 20, 46), 3):Paint(0xFFFFFF):Soft(180), 0, 43, -2)
		for i = 0, 2 do
			out:Add(Details.drip(9 + 3 * i, 2.4, 0xFFFFFF, i), -14 + i * 14, 40, 20 - 4 * math.abs(i - 1))
		end
	elseif kind == "fox" then
		local tip = out:Front(0, -11) or 45
		out:Add(Shape.ball(Vector3.new(11, 7.6, 8), 3):Paint(NIGHT):Soft(180), 0, -10, tip)
		out:Add(Shape.ball(Vector3.new(3.4, 1.8, 1), 1):Paint(0xFFFFFF), -1.8, -8, tip + 3.4)
		-- Her beret, blue, a little too far on one side; and a spot of red she has not noticed.
		local hat = Shape.lathe({
			{ 0, 15 },
			{ 12, 14 },
			{ 25, 9 },
			{ 30, 2.4 },
			{ 26, -2.4 },
			{ 19, -3.6 },
			{ 18, -7 },
			{ 0, -7 },
		}, { sides = 20, smooth = 1, colour = 0x2F5FD0, soft = 180 })
		hat:Paint(0x1F3E9A, function(_, y)
			return y < -3
		end)
		hat:Add(
			Shape.tube(
				{ { 0, 13, 0 }, { 1, 19, 0 }, { 4, 22, 0 } },
				2,
				{ sides = 6, smooth = 1, cap = "round", colour = 0x2F5FD0 }
			)
		)
		out:Add(hat:Turn(-14, 0, 15), -9, 37, -1)
		on(out, Shape.ball(Vector3.new(12, 8, 2.4), 2):Paint(0xE4304A):Turn(0, 0, 24), 44, 0, 36, 36, 36)
	end
end

-- The painted head. o = { unit, strokes, seed }.
function Beast.painted(make: any, kind: string, o: any?): any
	local row = Beast.Kinds[kind]
	local Shape = make.Shape
	local body = row.body(Shape, true)
	local more = o or {}
	local pieces = make.Craft.painted(body, {
		unit = 80,
		seed = more.seed or 3,
		strokes = more.strokes or (if kind == "lion" then 60 else 86),
		size = 0.3,
		thin = 0.8,
		cells = { 2, 3 },
		under = 0.2,
		turn = 0.5,
		drips = 0,
		base = row.base,
		tones = row.tones,
		accents = row.accents,
		face = row.face,
		flow = away(row.nose[1], row.nose[2]),
	})
	dress(make, kind, pieces[1].shape)
	return pieces
end

-- The same head before anybody came: a line of pencil on linen, asleep. A third of the triangles.
function Beast.sketch(make: any, kind: string): any
	local row = Beast.Kinds[kind]
	local Shape = make.Shape
	local body = row.body(Shape, false)
	if kind == "lion" then
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			body:Add(
				Shape.slab(Shape.Outline.leaf(34, 26, 4), 2, { colour = 0xFFFFFF })
					:Turn(-13, 0, 0)
					:Turn(0, 0, math.deg(a) - 91),
				math.cos(a) * 40,
				math.sin(a) * 40,
				0
			)
		end
	end
	body:Paint(0xFFFFFF)
	local face = Brush.face(Shape, body, {
		y = row.face.y - 1,
		apart = row.face.size * row.face.apart,
		size = row.face.size * 0.86,
		low = row.face.size * 0.95,
		lift = 1,
		mood = "shut",
		cheek = false,
	})
	return Brush.sketch(make, body, { unit = 70, hatch = 9 }, face)
end

return Beast
