-- Things of Toon Meadows that its pack does not have: the boulder one slides first, the wet stones of the lake that are notes, blades of
-- grass as tall as a house for whoever is a kitten, a clothes post with its peg. All stand at 0.

-- A stone that has lain in the sun for a thousand years: fat, with one flat place to stand on.
local function stone(Shape, size: Vector3, seed: number, colours: { number }): any
	local shape = Shape.ball(size, 5, 2.7):Lumps(size.Y * 0.09, size.X * 0.42, seed):Move(0, size.Y * 0.36, 0)
	shape:Warp(function(x, y, z)
		-- its belly lies in the ground, its top is trodden flat
		local top = size.Y * 0.8
		return x, if y > top then top + (y - top) * 0.3 elseif y < -0.6 then -0.6 + (y + 0.6) * 0.12 else y, z
	end)
	return shape:Paint(function(x, y, z)
		local up = math.clamp(y / (size.Y * 0.8), 0, 1)
		local vein = math.noise(x / size.X * 5 + seed, y / size.X * 5, z / size.X * 5)
		local colour = Shape.Colour.mix(colours[1], colours[2], up)
		return Shape.Colour.mix(colour, colours[3], math.clamp((vein - 0.15) * 5, 0, 1) * 0.55)
	end)
end

local function wet(number: number, size: Vector3, colours: { number }): any
	return function(make)
		local Shape = make.Shape
		local shape = stone(Shape, size, number * 5.1 + 2, colours)
		return make.Craft.toon(shape, { unit = 5, line = 0.16, strokes = 0, shade = 0.22, shine = true })
	end
end

local function reed(Shape, long: number, thick: number, lean: number, turn: number): any
	local shape = Shape.tube({
		{ 0, -1, 0 },
		{ lean * 0.08, long * 0.35, 0 },
		{ lean * 0.36, long * 0.72, 0 },
		{ lean * 0.8, long * 0.96, 0 },
		{ lean * 1.25, long * 0.93, 0 },
	}, function(t)
		return thick * (0.7 + 0.45 * math.sin(math.min(t * 1.5, 1) * math.pi)) * (1 - t ^ 3 * 0.95)
	end, { sides = 5, smooth = 2, colour = 0x6FD64A, soft = 180, flat = 0.4 })
	shape:Paint(function(_, y)
		local up = math.clamp(y / long, 0, 1)
		return Shape.Colour.mix(
			Shape.Colour.mix(0x1F8A3C, 0x4FCB45, up * 2),
			0xC2F76B,
			math.max(0, up * 2 - 1)
		)
	end)
	return shape:Turn(0, turn, 0)
end

return {
	["toon/boulder"] = function(make)
		local shape = stone(make.Shape, Vector3.new(17, 15, 15), 3.1, { 0x8E86C8, 0xCFC9F2, 0xF6E9FF })
		return make.Craft.toon(shape, { unit = 12, line = 0.34, strokes = 3, shade = 0.26, shine = true })
	end,
	["toon/wetstone_1"] = wet(1, Vector3.new(9, 5, 8), { 0x3E6FD0, 0x7FB4FF, 0xD5E9FF }),
	["toon/wetstone_2"] = wet(2, Vector3.new(8, 5.6, 7), { 0x2FA59A, 0x6EE3CF, 0xD8FFF3 }),
	["toon/wetstone_3"] = wet(3, Vector3.new(7, 6, 7), { 0xE0A02C, 0xFFD968, 0xFFF6CF }),
	["toon/wetstone_4"] = wet(4, Vector3.new(8, 6.6, 8), { 0xE8697A, 0xFFA3A8, 0xFFE4DE }),
	["toon/wetstone_5"] = wet(5, Vector3.new(9, 7.4, 8), { 0x8A5BD6, 0xC39BFF, 0xF0E2FF }),
	-- Tall Grass: five blades 10 to 14 high, for a kitten a wood, for a horse a hedge.
	["toon/blades"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, b in
			{
				{ 14, 0.85, 3.4, 20, 0.4, 0 },
				{ 12.4, 0.8, 4.4, 100, -0.9, 1.4 },
				{ 13.2, 0.8, 4, 190, -1.6, -0.6 },
				{ 10.6, 0.75, 4.8, 265, 0.8, -1.7 },
				{ 11.4, 0.75, 3.6, 330, 1.9, 0.7 },
			}
		do
			out:Add(reed(Shape, b[1], b[2], b[3], b[4]), b[5], 0, b[6])
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- 80 high: two of them carry the washing across the street.
	["toon/post"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local pole = Shape.tube(
				{ { 0, -3, 0 }, { 0.5, 26, 0.2 }, { -0.4, 54, 0 }, { 0, 80, 0 } },
				function(t)
					return 2.7 - t * 0.9
				end,
				{ sides = 12, smooth = 2, colour = 0xFFFFFF, soft = 60 }
			)
			pole:Paint(function(x, y, z)
				local turn = (math.atan2(z, x) / math.pi / 2 + y / 13) % 1
				return if turn < 0.5 then 0xFF6B72 else 0xFFF4E0
			end)
			pole:Add(Shape.ball(Vector3.new(8, 8, 8), 2):Paint(0xFFD23F), 0, 82, 0)
			for _, side in { -1, 1 } do
				pole:Add(
					Shape.tube(
						{ { side * 1.4, 70, 0 }, { side * 5, 70.5, 0 }, { side * 6.4, 73.5, 0 } },
						0.8,
						{ sides = 8, smooth = 2, colour = 0x7A5AD0, soft = 180 }
					)
				)
			end
			return make.Craft.toon(pole, { unit = 26, line = 0.42, strokes = 0, shade = 0.24, shine = false })
		end,
	},
	-- A clothes peg that looks as if it held its breath: 10 long, it bites downwards.
	["toon/peg"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local leg = Shape.box(Vector3.new(1.3, 10, 2.6), { round = 0.45 })
			leg:Turn(0, 0, side * 5):Move(side * 1.05, 0, 0):Paint(if side < 0 then 0xFFC23A else 0xFFD873)
			out:Add(leg)
		end
		out:Add(
			Shape.tube(
				{ { -2.1, 0.8, 0 }, { 0, 1.5, 0 }, { 2.1, 0.8, 0 } },
				0.42,
				{ sides = 8, smooth = 2, colour = 0x6A6FA8, soft = 180 }
			)
		)
		return make.Craft.toon(out, { unit = 6, line = 0.2, strokes = 0, shade = 0.22, shine = false })
	end,
}
