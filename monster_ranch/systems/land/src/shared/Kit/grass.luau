-- What grows between everything else, one tuft for each land, about 3 studs high, standing at 0; about 200 triangles, not more. The client lays some hundred of them
-- around whoever looks (client/Grass.luau): for a kitten it is a forest, for a hill it is a lawn.

-- One blade from the ground: `lean` studs outwards at its tip, towards `turn` degrees.
local function blade(
	Shape,
	long: number,
	thick: number,
	lean: number,
	turn: number,
	low: number,
	high: number,
	flat: number?
): any
	local shape = Shape.tube(
		{ { 0, -0.4, 0 }, { lean * 0.12, long * 0.4, 0 }, { lean * 0.45, long * 0.76, 0 }, { lean, long, 0 } },
		function(t)
			return thick * (0.75 + 0.5 * math.sin(math.min(t * 1.6, 1) * math.pi)) * (1 - t * t * 0.96)
		end,
		{ sides = 4, smooth = 1, colour = high, soft = 180, flat = flat or 0.45 }
	)
	shape:Paint(function(_, y)
		return Shape.Colour.mix(low, high, math.clamp(y / long, 0, 1) ^ 0.7)
	end)
	return shape:Turn(0, turn, 0)
end

local function tuft(Shape, list: { { number } }, low: number, high: number, flat: number?): any
	local out = Shape.new()
	for _, b in list do
		local a = math.rad(b[4])
		out:Add(
			blade(Shape, b[1], b[2], b[3], b[4], low, high, flat),
			math.cos(a) * 0.35,
			0,
			-math.sin(a) * 0.35
		)
	end
	return out
end

local GRASS = {
	{ 3.1, 0.34, 0.5, 80 },
	{ 2.4, 0.32, 1.2, 150 },
	{ 2.6, 0.32, 1.3, 15 },
	{ 1.9, 0.3, 1.4, 215 },
	{ 2, 0.3, 1.5, 300 },
}

-- Three flowers of one swathe on their stalks, with a few blades: each a star of flat petals that looks up.
local function blossoms(colours: { number }, petals: number, size: number): any
	return function(make)
		local Shape = make.Shape
		local out = tuft(Shape, { GRASS[2], GRASS[5] }, 0x2FA338, 0x7FDC4C)
		for i, f in { { 0.1, 2.7, 0.2, 14 }, { 1.2, 1.9, -0.7, -18 }, { -0.9, 2.1, 0.9, 20 } } do
			out:Add(
				Shape.tube(
					{ { f[1] * 0.4, 0, f[3] * 0.4 }, { f[1], f[2], f[3] } },
					0.1,
					{ sides = 3, smooth = 1, colour = 0x3DB548 }
				)
			)
			local star = Shape.lathe(
				{ { 0, 0.34 }, { 0.3, 0.2 }, { 1, 0.42 }, { 0, -0.06 } },
				{ sides = petals * 2, soft = 180, colour = colours[1] }
			)
			star:Warp(function(x, y, z)
				local deep = 0.72 + 0.28 * math.cos(math.atan2(z, x) * petals)
				return x * deep, y, z * deep
			end)
			star:Paint(function(x, _, z)
				local out = math.sqrt(x * x + z * z)
				return if out < 0.2
					then 0xFFF3B0
					else Shape.Colour.mix(colours[1], colours[2], math.clamp(out * 1.2 - 0.15, 0, 1))
			end)
			local much = size * (1.1 - 0.12 * i)
			out:Add(star:Scale(much, much, much):Turn(f[4], i * 40, f[4] * 0.6), f[1], f[2], f[3])
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- What ties a quilt: a pompon of wool in the colour of its square, two wreaths of short fat strands, lighter towards their tips, and a bob
-- in cream on top. Its light comes from above, whatever way a strand looks (loops of yarn lay on the cloth like dark crumbs).
local WREATHS = { -- strands, turned by, and the line of one of them from above: how far, how high
	{ 9, 0, { { 0.5, 0.72 }, { 1.48, 0.5 }, { 1.64, 0.14 }, { 0.35, -0.25 } } },
	{ 6, 17, { { 0, 1.02 }, { 0.86, 0.92 }, { 1.02, 0.62 }, { 0.3, 0.35 } } },
}
local function pile(colour: number): any
	return function(make)
		local Shape = make.Shape
		local foot, tip = Shape.Colour.dark(colour, 0.06), Shape.Colour.mix(colour, 0xFFFFFF, 0.55)
		local out = Shape.new()
		for _, one in WREATHS do
			local many, line = one[1], one[3]
			local far = line[3][1]
			local wreath = Shape.lathe(line, { sides = many * 2, soft = 180, colour = colour, open = true })
			local function between(
				x: number,
				z: number
			): number -- 0 on a strand, 1 in the fold between two of them
				return 0.5 - 0.5 * math.cos(math.atan2(z, x) * many)
			end
			wreath:Warp(function(x, y, z)
				local away = math.sqrt(x * x + z * z) / far
				local fold = between(x, z) * math.min(away * 1.4, 1)
				local long = 1 - 0.36 * fold + 0.07 * math.sin(math.atan2(z, x) * 2.6)
				return x * long, y - 0.16 * fold, z * long
			end)
			wreath:Paint(function(x, _, z)
				local share = math.clamp(math.sqrt(x * x + z * z) / far, 0, 1)
				return Shape.Colour.mix(foot, tip, share * (1 - 0.75 * between(x, z)))
			end)
			out:Add(wreath:Turn(0, one[2], 0))
		end
		out:Add(
			Shape.lathe(
				{ { 0, 1.4 }, { 0.27, 1.34 }, { 0.42, 1.08 }, { 0.3, 0.8 } },
				{ sides = 6, soft = 180, colour = 0xFFF6E6, open = true }
			)
		)
		local u, v, w = table.create(#out.x), table.create(#out.x), table.create(#out.x)
		for n = 1, #out.x do
			local x, y, z = out.x[n] * 0.42, 0.9 + 0.35 * out.y[n], out.z[n] * 0.42
			local size = math.sqrt(x * x + y * y + z * z)
			u[n], v[n], w[n] = x / size, y / size, z / size
		end
		out.u, out.v, out.w = u, v, w
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- Three gumdrops as somebody has set them down: fat below, a round head, and lighter towards the top as if light came through. In the
-- shade of its two neighbours the foot is a step deeper. With sugar: a white crust over the head.
local DROPS = { { 0, 0, 2.3, 1.2 }, { 1.75, 0.85, 1.55, 0.95 }, { -1.35, 1.2, 1.1, 0.8 } }
local DOME = { { 0, 1 }, { 0.44, 0.93 }, { 0.8, 0.66 }, { 1, 0.24 }, { 0.86, -0.12 } }
local function drops(colours: { number }, sugar: boolean?): any
	return function(make)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		local out = Shape.new()
		for i, d in DROPS do
			local colour = colours[i]
			local deep, light = mix(colour, 0x3A1E8C, 0.16), mix(colour, 0xFFFFFF, 0.62)
			local ring = {}
			for k, p in DOME do
				ring[k] = { p[1] * d[4], p[2] * d[3] }
			end
			local drop = Shape.lathe(ring, { sides = 8, soft = 180, colour = colour, open = true })
			drop:Paint(function(x, y, z)
				local t = math.clamp(y / d[3], 0, 1)
				-- the crust runs down in tongues: at every other edge a ring lower
				if sugar and t > (if math.sin(math.atan2(z, x) * 4 + 0.8) > 0 then 0.6 else 0.2) then
					return 0xFFF4FA
				end
				return if t < 0.3
					then mix(deep, colour, t / 0.3)
					else mix(colour, light, ((t - 0.3) / 0.7) ^ 1.3)
			end)
			out:Add(drop:Turn(i * 6 - 10, i * 50, 0), d[1], 0, d[2])
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

return {
	["toon/tuft"] = function(make)
		return { make.Craft.piece(tuft(make.Shape, GRASS, 0x2FA338, 0x9BEF58), "SmoothPlastic") }
	end,
	-- The same with a daisy that has not decided yet.
	["toon/tuft_bud"] = function(make)
		local Shape = make.Shape
		local out = tuft(Shape, { GRASS[2], GRASS[3], GRASS[4] }, 0x2FA338, 0x9BEF58)
		out:Add(
			Shape.tube(
				{ { 0, 0, 0 }, { 0.1, 1.6, 0 }, { 0, 3.2, 0.2 } },
				0.13,
				{ sides = 4, smooth = 1, colour = 0x46C94F }
			)
		)
		local cup = Shape.lathe(
			{ { 0, 0.2 }, { 0.5, 0.45 }, { 0.95, 0.2 }, { 0.5, -0.1 } },
			{ sides = 10, colour = 0xFFFFFF, soft = 180 }
		)
		out:Add(cup:Turn(20, 0, 0), 0, 3.3, 0.3)
		out:Add(Shape.ball(Vector3.new(0.75, 0.5, 0.75), 1):Paint(0xFFC23A):Soft(180), 0, 3.55, 0.4)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["toon/tuft_pink"] = blossoms({ 0xFF6FB0, 0xFFB7DA }, 5, 0.95),
	["toon/tuft_sun"] = blossoms({ 0xFFB21E, 0xFFE75C }, 7, 0.85),
	["toon/tuft_lilac"] = blossoms({ 0x7E55E8, 0xC9A4FF }, 4, 1.05),
	-- Clover: a cushion of round leaves, and two blossoms like snowballs.
	["toon/tuft_clover"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, at in
			{ { 0, 0, 1.1 }, { 1.5, 0.5, 0.8 }, { -1.3, 0.8, 0.9 }, { 0.5, -1.5, 0.7 }, { -1, -1.1, 1 } }
		do
			for leaf = 0, 2 do
				local turn = leaf * 120 + i * 47
				local a = math.rad(turn)
				out:Add(
					Shape.lathe(
						{ { 0, 0.16 }, { 0.62, 0.2 }, { 0, -0.1 } },
						{ sides = 5, soft = 180, colour = if i % 2 == 0 then 0x8ADB57 else 0x57B84B }
					):Turn(0, turn, 0),
					at[1] + math.cos(a) * 0.6,
					at[3],
					at[2] - math.sin(a) * 0.6
				)
			end
		end
		for _, at in { { 0.6, 1.7, 0.4 }, { -0.8, 1.45, -0.2 } } do
			out:Add(
				Shape.tube(
					{ { at[1] * 0.6, 0, 0 }, { at[1], at[2], at[3] } },
					0.08,
					{ sides = 3, colour = 0x57B84B }
				)
			)
			out:Add(
				Shape.ball(Vector3.new(0.95, 0.85, 0.95), 1)
					:Paint(function(_, y)
						return if y > 0 then 0xFFFFFF else 0xFFC4DE
					end)
					:Soft(180),
				at[1],
				at[2],
				at[3]
			)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- Meadow grass that nobody has mown: twice as high, with ears that nod.
	["toon/tuft_tall"] = function(make)
		local Shape = make.Shape
		local out = tuft(
			Shape,
			{ { 4.2, 0.32, 1.1, 40 }, { 3.6, 0.32, 1.6, 170 }, { 3.2, 0.3, 1.8, 285 } },
			0x2FA338,
			0x9BDB58
		)
		for _, ear in { { 0.9, 5.6, 0.5, -24 }, { -0.9, 4.9, -0.3, 26 }, { 0.2, 6.3, -0.7, -12 } } do
			out:Add(Shape.tube({
				{ ear[1] * 0.2, 0, 0 },
				{ ear[1] * 0.5, ear[2] * 0.6, ear[3] * 0.4 },
				{ ear[1], ear[2], ear[3] },
			}, 0.09, { sides = 3, colour = 0x9FC24C }))
			out:Add(
				Shape.lathe(
					{ { 0, 0.9 }, { 0.3, 0.3 }, { 0.26, -0.4 }, { 0, -0.8 } },
					{ sides = 5, soft = 180, colour = 0xF2D27A }
				):Turn(0, 0, ear[4]),
				ear[1],
				ear[2] + 0.5,
				ear[3]
			)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- Sprinkles that somebody has lost: a dozen little rods, flat on the ground, no two of a colour side by side.
	["jelly/tiny_sprinkle"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local colours = { 0xFF5FA6, 0xFFE27A, 0xFFFFFF, 0xB690FF, 0xFF7F3E, 0x5FA8FF }
		for i = 0, 11 do
			local a, far = i * 2.39996, 0.42 * math.sqrt(i + 0.4)
			out:Add(
				Shape.tube(
					{ { 0, 0, -0.24 }, { 0, 0, 0.24 } },
					0.085,
					{ sides = 5, colour = colours[i % 6 + 1], soft = 180 }
				):Turn(0, i * 77, 0),
				math.cos(a) * far,
				0.07,
				math.sin(a) * far
			)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["jelly/tuft"] = drops({ 0x35DDC2, 0x7BF0B4, 0xFFE27A }),
	["jelly/tuft_pink"] = drops({ 0xFF9CC4, 0xFF6FA8, 0xFFE3F2 }),
	["jelly/tuft_lilac"] = drops({ 0xB690FF, 0x8FB8FF, 0xFF9CC4 }),
	["jelly/tuft_sugar"] = drops({ 0xFFB23E, 0xFF7F6E, 0xFF6FA8 }, true),
	["clay/tuft"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				tuft(
					Shape,
					{ { 1.9, 0.5, 0.5, 60 }, { 1.4, 0.46, 1, 180 }, { 1.2, 0.42, 1, 300 } },
					0x7E9A45,
					0xB9C95E,
					0.8
				),
				"SmoothPlastic"
			),
		}
	end,
	-- The pile of the quilt, in the colour of the patch it grows from (Palette.Tuft): on a pink patch a pink one.
	["plush/tuft"] = pile(0xF7A1BF),
	["plush/tuft_lilac"] = pile(0xB6A0EA),
	["plush/tuft_blue"] = pile(0x8FD6F2),
	-- Streamers that stayed after the feast.
	["foil/tuft"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				tuft(
					Shape,
					{ { 2.4, 0.3, 0.8, 40 }, { 1.9, 0.3, 1.2, 160 }, { 1.7, 0.28, 1.2, 280 } },
					0x7A3BD6,
					0xFFD35A,
					0.3
				),
				"SmoothPlastic"
			),
		}
	end,
	-- Strokes of a brush, still wet.
	["painted/tuft"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				tuft(
					Shape,
					{ { 2.6, 0.5, 0.7, 70 }, { 2.1, 0.46, 1.1, 190 }, { 1.8, 0.44, 1.2, 320 } },
					0x3E8F63,
					0xD6E86A,
					0.3
				),
				"SmoothPlastic"
			),
		}
	end,
	-- Weeds from the cracks of a street, grey as everything here.
	["film/tuft"] = function(make)
		return { make.Craft.piece(tuft(make.Shape, GRASS, 0x3A3A3C, 0xA9A69E), "SmoothPlastic") }
	end,
	-- Down that has caught in the wool.
	["fluff/tuft"] = function(make)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				tuft(
					Shape,
					{ { 2.2, 0.5, 0.6, 30 }, { 1.7, 0.46, 1.1, 150 }, { 1.6, 0.46, 1.1, 270 } },
					0xD9CCFF,
					0xFFFFFF,
					0.6
				),
				"SmoothPlastic"
			),
		}
	end,
	-- Crystals no larger than a thumb.
	["moon/tuft"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, c in { { 0, 0, 2.3, 0.45, 6 }, { 0.8, 0.3, 1.5, 0.36, -18 }, { -0.7, 0.4, 1.2, 0.34, 22 } } do
			out:Add(
				Shape.lathe(
					{ { 0, c[3] }, { c[4], c[3] * 0.7 }, { c[4] * 0.8, -0.3 } },
					{ sides = 6, colour = 0xF6E7B4, open = true }
				):Turn(0, 0, c[5]),
				c[1],
				0,
				c[2]
			)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
}
