-- The signs of the ten weathers (client/Signs): what hangs in the sky while one lasts, so that anybody can name it at one glance. They hang far
-- out and are large: about 10 across at scale 1, shown at 10 to 20 times that. Front +z, the middle at 0.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local TAU = 2 * math.pi
local sin, cos, sqrt = math.sin, math.cos, math.sqrt

local function drawn(make, shape: any, line: number): any
	return make.Craft.toon(shape, { unit = 6, line = line, strokes = 0, shade = 0.08, shine = false })
end

local function plate(Shape, outline: any, colour: number, z: number, thick: number?): any
	return Shape.slab(outline, thick or 0.4, { colour = colour }):Move(0, 0, z)
end

local function plain(make, shape: any, clear: number?, light: boolean?): any
	return make.Craft.piece(
		shape,
		if light then "Neon" else "SmoothPlastic",
		{ transparency = clear or 0, tile = false, light = light }
	)
end

-- A part of a ring between two radii.
local function arc(
	Shape,
	r1: number,
	r2: number,
	from: number,
	to: number,
	cells: number,
	colour: number
): any
	return Shape.sheet(1, 1, {
		cells = { cells, 1 },
		colour = colour,
		soft = 180,
		thick = 0.1,
		at = function(u, v)
			local a, r = to + (from - to) * u, r1 + (r2 - r1) * v
			return cos(a) * r, sin(a) * r, 0
		end,
	})
end

local function smile(Shape, size: number, colour: number?): any -- two dots and a mouth
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face:Add(
			Ink.disc(Shape, size * 0.15, size * 0.22, colour or Ink.INK, 8),
			side * size * 0.2,
			size * 0.06,
			0
		)
		face:Add(
			Ink.disc(Shape, size * 0.16, size * 0.09, 0xFF6F9E, 8),
			side * size * 0.38,
			-size * 0.08,
			-0.01
		)
	end
	local mouth = {}
	for i = 0, 5 do
		local a = math.pi * (1.15 + i / 5 * 0.7)
		mouth[i + 1] = { cos(a) * size * 0.11, -size * 0.02 + sin(a) * size * 0.1, 0 }
	end
	face:Add(Ink.line(Shape, mouth, size * 0.035, colour))
	return face
end

local BOW = { 0xFF5C6C, 0xFF9F43, 0xFFE24A, 0x5FE08A, 0x4FB6FF, 0x9B7BFF }

return {
	-- Half a ring on two clouds, 20 across.
	["toon/weather_rainbow"] = function(make)
		local Shape = make.Shape
		local bow = Shape.new()
		for i, colour in BOW do
			bow:Add(arc(Shape, 10 - i * 0.56, 10.62 - i * 0.56, 0, math.pi, 26, colour))
		end
		local feet = Shape.new()
		for _, side in { -1, 1 } do
			feet:Add(
				plate(Shape, Shape.Outline.cloud(7, 3.4, 5, 3 + side), 0xFFFFFF, 0.3, 0.8),
				side * 8.3,
				-0.6,
				0
			)
		end
		local pieces = drawn(make, feet, 0.14)
		table.insert(pieces, plain(make, bow, 0.12))
		return pieces
	end,

	-- The light around the sun: twelve beams, every other one longer. 40 across.
	["toon/weather_rays"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 11 do
			local long = if i % 2 == 0 then 20 else 14
			out:Add(
				Shape.slab(
					{ { 4.6, -0.5 }, { long, -1.9 }, { long + 0.9, 0 }, { long, 1.9 }, { 4.6, 0.5 } },
					0.1,
					{
						colour = if i % 2 == 0 then 0xFFD84A else 0xFFF1A8,
					}
				)
					:Turn(0, 0, i * 30)
			)
		end
		return { plain(make, out, 0.45) }
	end,
	["toon/weather_sparkle"] = function(make)
		local Shape = make.Shape
		local out = plate(Shape, Shape.Outline.star(4, 5.4, 1.5), 0xFFC421, 0)
		out:Add(plate(Shape, Shape.Outline.star(4, 1.9, 0.6), 0xFFC421, 0), 4.2, 3.6, 0)
		out:Add(plate(Shape, Shape.Outline.star(4, 1.3, 0.45), 0xFFC421, 0), -3.7, -3.6, 0)
		local pieces =
			make.Craft.toon(out, { unit = 6, line = 0.2, strokes = 0, shade = 0.08, shine = false })
		pieces[1].shape:Add(plate(Shape, Shape.Outline.star(4, 3.1, 0.85), 0xFFF4B8, 0.3, 0.2))
		return pieces
	end,

	-- The moon before the sun, and it is asleep. 16 across with its crown of light.
	["toon/weather_eclipse"] = function(make)
		local Shape = make.Shape
		local crown = {}
		for i = 0, 47 do
			local a = i / 48 * TAU
			local r = 6.1 + 1.15 * math.abs(sin(a * 6)) ^ 0.6 + 0.35 * sin(a * 5 + 1)
			crown[i + 1] = { cos(a) * r, sin(a) * r }
		end
		local out = plate(Shape, crown, 0xB58CFF, -0.5)
		out:Add(plate(Shape, Shape.Outline.circle(5.55, 30), 0xFFF3C4, -0.1, 0.5))
		out:Add(plate(Shape, Shape.Outline.circle(4.95, 28), 0x1B1540, 0.3, 0.5))
		local face = Shape.new()
		for _, side in { -1, 1 } do
			local lid = {}
			for i = 0, 6 do
				local a = math.pi * (1 + i / 6)
				lid[i + 1] = { side * 1.7 + cos(a) * 0.9, 0.3 + sin(a) * 0.6, 0 }
			end
			face:Add(Ink.line(Shape, lid, 0.24, 0xD9C2FF))
		end
		face:Add(Ink.line(Shape, { { -0.6, -1.2, 0 }, { 0, -1.55, 0 }, { 0.6, -1.2, 0 } }, 0.22, 0xD9C2FF))
		out:Add(face, 0, 0, 0.62)
		return { plain(make, out) }
	end,
	-- Somebody looks out of the dark, half asleep. 8 across.
	["toon/weather_eyes"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			out:Add(
				Ink.eye(
					Shape,
					3.2,
					{ look = { side * -0.2, -0.3 }, iris = 0x9B6BFF, lid = 0.42, skin = 0x5B3FA8 }
				),
				side * 2.1,
				0,
				0
			)
		end
		return { plain(make, out) }
	end,

	-- A curtain of light, 24 wide, 9 high: three bands, thinner upwards.
	["toon/weather_curtain"] = function(make)
		local Shape = make.Shape
		local function band(low: number, high: number, a: number, b: number): any
			local sheet = Shape.sheet(1, 1, {
				cells = { 36, 1 },
				colour = a,
				soft = 180,
				at = function(u, v)
					local ray = 0.72 + 0.16 * sin(u * 31) + 0.12 * sin(u * 57 + 2)
					local y = low + (high - low) * v
					return (0.5 - u) * 24,
						y * (if y > 1 then ray else 1) + 1.2 * sin(u * 5),
						1.6 * sin(u * 8.5) + 0.5 * sin(u * 19)
				end,
			})
			sheet:Paint(function(_, y)
				return Shape.Colour.mix(a, b, math.clamp((y - low) / (high - low), 0, 1))
			end)
			return sheet
		end
		return {
			plain(make, band(0, 1.6, 0xD8FFE9, 0x62FFB8), 0.1),
			plain(make, band(1.6, 5, 0x5FF5B9, 0x5FD9E0), 0.32),
			plain(make, band(5, 10, 0x62C8F0, 0xA982FF), 0.62),
		}
	end,

	-- A star of snow. 10 across.
	["toon/weather_crystal"] = function(make)
		local Shape = make.Shape
		local out = plate(Shape, Shape.Outline.star(6, 1.7, 1.15), 0xFFFFFF, 0)
		for i = 0, 5 do
			local arm = Shape.slab(Shape.Outline.rect(0.62, 4.9, 0.3, 1), 0.36, { colour = 0xFFFFFF })
				:Move(0, 2.6, 0)
			for _, side in { -1, 1 } do
				for _, twig in { { 2.6, 1.9 }, { 3.9, 1.3 } } do
					arm:Add(
						Shape.slab(Shape.Outline.rect(0.5, twig[2], 0.24, 1), 0.36, { colour = 0xEAF6FF })
							:Move(0, twig[2] / 2, 0)
							:Turn(0, 0, side * 52),
						0,
						twig[1],
						0
					)
				end
			end
			out:Add(arm:Turn(0, 0, i * 60))
		end
		out:Hull(0.24, 0x5C9BE6, { uneven = 0, below = 0 })
		return { plain(make, out) }
	end,

	-- A little flame with a face. 10 high.
	["toon/weather_flame"] = function(make)
		local Shape = make.Shape
		local function tongue(k: number): any
			local points = {
				{ 0, -4.4 },
				{ 2.4, -3.7 },
				{ 3.6, -1.7 },
				{ 3.2, 0.5 },
				{ 2.3, 1.7 },
				{ 2.5, 3.2 },
				{ 1.2, 2.4 },
				{ 0.3, 5.4 },
				{ -1.3, 3 },
				{ -2.1, 1.2 },
				{ -2.9, 1.9 },
				{ -3.5, -0.8 },
				{ -2.8, -3.2 },
			}
			local list = {}
			for i, p in points do
				list[i] = { p[1] * k, (p[2] + 4.4) * k - 4.4 + (1 - k) * 0.7 }
			end
			return Shape.Outline.smooth(list, 2)
		end
		local out = plate(Shape, tongue(1), 0xF2452E, 0)
		local pieces = drawn(make, out, 0.2)
		local face = pieces[1].shape
		face:Add(plate(Shape, tongue(0.74), 0xFF9330, 0.25, 0.2))
		face:Add(plate(Shape, tongue(0.5), 0xFFE062, 0.45, 0.2))
		face:Add(smile(Shape, 3.4), 0, -2.6, 0.62)
		return pieces
	end,

	-- A sweet in its paper, and a lolly. 10 across.
	["toon/weather_sweet_1"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(5.6, 5, 3.4), 3):Paint(0xFF7DB8)
		out:Paint(0xFFF1F8, function(x, y)
			return sin((x + y * 0.75) * 2.1) > 0.25
		end)
		for _, side in { -1, 1 } do
			out:Add(
				Shape.slab(
					{
						{ 0, -0.35 },
						{ 2.4, -1.9 },
						{ 2.1, -0.6 },
						{ 2.7, 0 },
						{ 2.1, 0.6 },
						{ 2.4, 1.9 },
						{ 0, 0.35 },
					},
					0.5,
					{
						colour = 0xFFB3D8,
					}
				):Turn(0, if side < 0 then 180 else 0, 0),
				side * 2.6,
				0,
				0
			)
		end
		return drawn(make, out:Turn(0, 0, 24), 0.2)
	end,
	["toon/weather_sweet_2"] = function(make)
		local Shape = make.Shape
		local out =
			Shape.slab(Shape.Outline.circle(3.5, 26), 1.2, { round = 0.4, steps = 1, colour = 0xFFF4FA })
				:Move(0, 2, 0)
		out:Fine(1.15)
		out:Paint(function(x, y)
			local dx, dy = x, y - 2
			local wound = (math.atan2(dy, dx) / TAU * 2 + sqrt(dx * dx + dy * dy) * 0.42) % 1
			return if wound < 0.5 then 0x8CE8FF else 0xFFF4FA
		end)
		out:Add(Shape.slab(Shape.Outline.rect(0.55, 5, 0.2, 1), 0.5, { colour = 0xFFFFFF }), 0, -3.6, -0.1)
		return drawn(make, out:Turn(0, 0, -16), 0.2)
	end,

	-- A cloud that means it, and its bolt. 12 across.
	["toon/weather_bolt"] = function(make)
		local Shape = make.Shape
		local out = plate(Shape, Shape.Outline.cloud(12, 5.4, 6, 4), 0x4B5488, 0.3, 0.8):Move(0, 2.2, 0)
		out:Add(
			Shape.slab({
				{ 0.9, 1.4 },
				{ -1.5, -2.2 },
				{ -0.1, -2.1 },
				{ -1.3, -5.9 },
				{ 2.4, -1.2 },
				{ 0.9, -1.2 },
				{ 2.6, 1.4 },
			}, 0.5, { colour = 0xFFE03A }),
			-0.4,
			0,
			0
		)
		local pieces = drawn(make, out, 0.2)
		pieces[1].shape:Add(
			plate(Shape, Shape.Outline.cloud(8.6, 2.9, 5, 2), 0x7F8BC4, 0.78, 0.12),
			-0.5,
			3.1,
			0
		)
		return pieces
	end,

	-- A star that flies to the right and down; its tail behind it. 18 long.
	["toon/weather_comet"] = function(make)
		local Shape = make.Shape
		local tail = Shape.new()
		for i, row in
			{
				{ 0x7FE0FF, 1.9, 13 },
				{ 0xFFFFFF, 0.65, 15 },
				{ 0xFFC94A, -0.65, 12 },
				{ 0xFF8AC8, -1.9, 9.5 },
			}
		do
			local y, long = row[2], row[3]
			tail:Add(
				Shape.slab(
					{
						{ 0, y - 0.85 },
						{ 0, y + 0.85 },
						{ -long * 0.55, y * 1.2 + 0.7 },
						{ -long, y * 1.5 },
						{ -long * 0.55, y * 1.2 - 0.55 },
					},
					0.16,
					{
						colour = row[1],
					}
				),
				0,
				0,
				-0.02 * i
			)
		end
		local head = plate(Shape, Shape.Outline.star(5, 3.6, 2, 0.5), 0xFFD93B, 0.2, 0.8):Turn(0, 0, 14)
		local pieces = drawn(make, head, 0.2)
		pieces[1].shape:Add(smile(Shape, 3.6), 0, -0.2, 0.68)
		table.insert(pieces, plain(make, tail, 0.18))
		return pieces
	end,

	-- A cut stone, every side another colour. 9 across.
	["toon/weather_gem"] = function(make)
		local Shape = make.Shape
		local HUES = { 0xFF6D92, 0xFFA552, 0xFFE45C, 0x79EE95, 0x62DDF5, 0x7199FF, 0xB680FF, 0xFF87DE }
		local out = Shape.new()
		local function side(a: { number }, b: { number }, c: { number }, colour: number) -- a face with corners of its own: no colour runs over
			out:Triangle(
				out:Vertex(a[1], a[2], a[3]),
				out:Vertex(b[1], b[2], b[3]),
				out:Vertex(c[1], c[2], c[3]),
				Shape.Colour.of(colour),
				-1,
				0
			)
		end
		local function at(r: number, y: number, k: number): { number }
			local a = k / 8 * TAU
			return { cos(a) * r, y, sin(a) * r }
		end
		for k = 1, 8 do
			local hue, next = HUES[k], HUES[k % 8 + 1]
			side({ 0, 2.6, 0 }, at(2.7, 2.6, k + 1), at(2.7, 2.6, k), 0xFFFFFF)
			side(
				at(2.7, 2.6, k),
				at(2.7, 2.6, k + 1),
				at(4.4, 0.9, k + 0.5),
				Shape.Colour.mix(hue, 0xFFFFFF, 0.55)
			)
			side(
				at(2.7, 2.6, k + 1),
				at(4.4, 0.9, k + 1.5),
				at(4.4, 0.9, k + 0.5),
				Shape.Colour.mix(next, 0xFFFFFF, 0.25)
			)
			side(at(4.4, 0.9, k + 0.5), at(4.4, 0.9, k + 1.5), { 0, -4.6, 0 }, hue)
		end
		return drawn(make, out:Turn(24, 0, 10), 0.18)
	end,
}
