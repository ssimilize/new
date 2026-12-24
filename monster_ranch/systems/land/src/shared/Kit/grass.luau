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

-- Wisps of felt, as a needle pulls them out of a cloth: low, soft, curled outwards. The foot has the colour of the ground, the end is a
-- tenth lighter: from three steps away it is the ground that is soft, not something that lies on it.
local WISP = {
	{ 1.7, 0.22, 0.45, 80 },
	{ 1.35, 0.2, 0.95, 140 },
	{ 1.45, 0.2, 1, 20 },
	{ 1.1, 0.19, 1.05, 205 },
	{ 1.2, 0.19, 1.1, 265 },
	{ 1.05, 0.19, 1.1, 325 },
}
local function pile(colour: number): any
	return function(make)
		local tip = make.Shape.Colour.mix(colour, 0xFFFFFF, 0.24)
		return { make.Craft.piece(tuft(make.Shape, WISP, colour, tip, 0.9), "SmoothPlastic") }
	end
end

local function drops(colour: number): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, d in { { 0, 0, 2.6, 1.1 }, { 1.2, 0.6, 1.7, 0.9 }, { -1, 0.8, 1.3, 0.8 } } do
			out:Add(
				Shape.lathe({
					{ 0, d[3] },
					{ d[4] * 0.35, d[3] * 0.72 },
					{ d[4] * 0.95, d[3] * 0.3 },
					{ d[4] * 0.7, -0.2 },
				}, { sides = 7, smooth = 1, soft = 180, colour = colour, open = true }),
				d[1],
				0,
				d[2]
			)
		end
		out:Paint(function(_, y)
			return Shape.Colour.mix(colour, 0xFFFFFF, 0.36 * math.clamp(y / 2.6, 0, 1))
		end)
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
	-- Three drops that stand up.
	["jelly/tuft"] = drops(0x35DDC2),
	["jelly/tuft_pink"] = drops(0xFF9CC4),
	["jelly/tuft_lilac"] = drops(0xB690FF),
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
