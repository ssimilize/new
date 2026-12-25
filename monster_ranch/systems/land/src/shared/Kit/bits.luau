-- What lies in the grass around the feet of a kitten (client/Litter), no larger than her paw. Each stands at 0, is seen from a few steps
-- away and only by her: one part, at most 300 triangles.

local INK = 0x1B1B2F

local function inked(make, shape, body: any?, line: number?): any
	return {
		make.Craft.piece(
			shape:Hull(line or 0.03, INK, { of = body or shape:Clone(), uneven = 0.4, below = 0.4 }),
			"SmoothPlastic"
		),
	}
end

local function soft(make, shape): any
	return { make.Craft.piece(shape, "SmoothPlastic") }
end

-- A round thing that lies: ball with lumps, lighter on top.
local function pebble(low: number, high: number, wide: number): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(wide, wide * 0.62, wide * 0.8), 2)
			:Lumps(0.12, 1.1, 3)
			:Move(0, wide * 0.2, 0)
			:Soft(180)
		out:Paint(function(x, y, z)
			if math.abs(y - wide * 0.3 - 0.08 * math.sin(x * 5 + z * 3)) < 0.035 then
				return 0xFFFFFF -- a vein around it
			end
			return Shape.Colour.mix(low, high, math.clamp(y / (wide * 0.45), 0, 1))
		end)
		return inked(make, out)
	end
end

-- A petal that has just come down, its end still in the air.
local function petal(from: number, to: number): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.03 }, { 0.3, 0.05 }, { 0.5, 0.06 }, { 0.3, 0 }, { 0, -0.02 } },
			{ sides = 12, soft = 180, colour = from }
		)
		out:Warp(function(x, y, z)
			local u = (x + 0.5)
			return x * 1.35, y + 0.34 * u * u + 0.5 * z * z, z * (0.55 + 0.5 * math.clamp(u, 0, 1))
		end)
		out:Paint(function(x)
			return Shape.Colour.mix(from, to, math.clamp(x + 0.5, 0, 1))
		end)
		return inked(make, out, nil, 0.025)
	end
end

-- Four short legs or six, a body of balls: whoever walks in a row.
local function legs(Shape, out: any, many: number, wide: number, high: number, along: number, colour: number)
	for i = 1, many do
		for side = -1, 1, 2 do
			local z = (i - (many + 1) / 2) * along
			out:Add(Shape.tube({
				{ side * wide * 0.3, high, z },
				{ side * wide, high * 1.15, z },
				{ side * wide * 1.35, 0, z + (i - (many + 1) / 2) * 0.05 },
			}, 0.028, { sides = 3, smooth = 0, colour = colour }))
		end
	end
end

return {
	["toon/bit_pebble"] = pebble(0x8E86B8, 0xD9D4F2, 0.8),
	["toon/bit_stone"] = pebble(0xB98A5C, 0xF7DDB0, 0.62),
	["toon/bit_petal"] = petal(0xFF7DB8, 0xFFD3E8),
	["toon/bit_gold"] = petal(0xFFB62E, 0xFFF09A),
	["toon/bit_dew"] = function(make)
		local out =
			make.Shape.ball(Vector3.new(0.52, 0.46, 0.52), 2):Soft(180):Paint(0xC8F4FF):Move(0, 0.2, 0)
		return { make.Craft.piece(out, "Glass") }
	end,
	-- Clover that is still small.
	["toon/bit_clover"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for n, at in { { 0, 0, 0.62 }, { 0.42, 0.24, 0.42 }, { -0.3, 0.34, 0.34 } } do
			out:Add(
				Shape.tube(
					{ { at[1] * 0.4, -0.05, at[2] * 0.4 }, { at[1], at[3], at[2] } },
					0.035,
					{ sides = 3, colour = 0x35A84A }
				)
			)
			for k = 0, 2 do
				local a = math.rad(k * 120 + n * 50)
				local leaf = Shape.lathe(
					{ { 0, 0.02 }, { 0.12, 0.05 }, { 0.22, 0.03 }, { 0, -0.03 } },
					{ sides = 8, soft = 180, colour = 0x3DB653 }
				)
				leaf:Paint(function(x, y, z)
					local far = math.sqrt(x * x + z * z)
					return if y > 0.025 and far > 0.05 and far < 0.17 then 0xB4F2A4 else 0x3DB653
				end)
				out:Add(leaf, at[1] + math.cos(a) * 0.2, at[3], at[2] + math.sin(a) * 0.2)
			end
		end
		return soft(make, out)
	end,
	-- A daisy as high as her knee.
	["toon/bit_daisy"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { 0, -0.1, 0 }, { 0.06, 0.5, 0 }, { 0, 0.95, 0.08 } },
			0.045,
			{ sides = 4, smooth = 0, colour = 0x35A84A, soft = 180 }
		)
		local head = Shape.lathe(
			{ { 0, 0.04 }, { 0.2, 0.05 }, { 0.42, 0.1 }, { 0, -0.05 } },
			{ sides = 18, soft = 180, colour = 0xFFFFFF }
		)
		head:Warp(function(x, y, z)
			local far = math.sqrt(x * x + z * z)
			local k = if far > 0.3 then 0.84 + 0.16 * math.cos(math.atan2(z, x) * 9) else 1
			return x * k, y, z * k
		end)
		head:Add(Shape.ball(Vector3.new(0.24, 0.16, 0.24), 1):Paint(0xFFC23A):Soft(180), 0, 0.07, 0)
		out:Add(head:Turn(18, 0, 8), 0, 0.98, 0.1)
		return inked(make, out, nil, 0.013)
	end,
	-- Somebody has moved out: the house of a snail, on its side.
	["toon/bit_shell"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 15 do
			local a = i / 15 * math.pi * 3.6
			local far = 0.06 + 0.3 * (i / 15) ^ 1.3
			table.insert(points, { math.cos(a) * far, 0.34 + math.sin(a) * far, 0.14 * (1 - i / 15) })
		end
		local out = Shape.tube(points, function(t)
			return 0.07 + 0.12 * t
		end, { sides = 7, smooth = 0, colour = 0xFFC98A, soft = 180 })
		out:Paint(function(x, y, z)
			local a = math.atan2(y - 0.34, x) / math.pi * 6
			return if a % 2 < 0.8 then 0xE88F5A elseif z > 0.12 then 0xFFF3DC else 0xFFD9A6
		end)
		return inked(make, out:Turn(12, 0, 0))
	end,
	["toon/bit_acorn"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.42 }, { 0.17, 0.3 }, { 0.22, 0.08 }, { 0.16, -0.2 }, { 0, -0.34 } },
			{ sides = 10, soft = 180, colour = 0xD8924A }
		)
		out:Paint(function(_, y)
			return Shape.Colour.mix(0xF2BE72, 0xC27A38, math.clamp(0.5 - y * 1.4, 0, 1))
		end)
		out:Add(
			Shape.lathe(
				{ { 0, 0.52 }, { 0.2, 0.44 }, { 0.29, 0.24 }, { 0.24, 0.14 }, { 0, 0.2 } },
				{ sides = 10, soft = 60, colour = 0x7B4A2B }
			)
		)
		out:Add(Shape.tube({ { 0, 0.48, 0 }, { 0.05, 0.68, 0 } }, 0.04, { sides = 4, colour = 0x7B4A2B }))
		return inked(make, out:Turn(0, 0, 78):Move(0, 0.22, 0))
	end,
	-- One of a row.
	["toon/bit_ant"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, b in { { 0.24, 0.22, 0.2 }, { 0.17, 0.2, -0.05 }, { 0.25, 0.24, -0.27 } } do
			out:Add(
				Shape.ball(Vector3.new(b[1], b[1], b[1] * 1.15), 1):Paint(0xB5432F):Soft(180),
				0,
				b[2],
				b[3]
			)
		end
		legs(Shape, out, 3, 0.16, 0.17, 0.12, 0x5A2430)
		for side = -1, 1, 2 do
			out:Add(Shape.ball(Vector3.new(0.08, 0.1, 0.06), 0):Paint(0xFFFFFF), side * 0.07, 0.27, 0.3)
			out:Add(
				Shape.tube(
					{ { side * 0.05, 0.3, 0.26 }, { side * 0.1, 0.44, 0.34 }, { side * 0.13, 0.42, 0.44 } },
					0.018,
					{ sides = 3, smooth = 0, colour = 0x5A2430 }
				)
			)
		end
		return soft(make, out)
	end,

	-- ─── Plush Hills: what falls out of a sewing box ────────────────────────────────
	["plush/bit_button"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0.09 },
			{ 0.26, 0.09 },
			{ 0.33, 0.16 },
			{ 0.44, 0.15 },
			{ 0.47, 0.06 },
			{ 0.42, 0 },
			{ 0, 0 },
		}, { sides = 16, soft = 70, colour = 0x58C7E8 })
		out:Paint(function(x, _, z)
			return if math.sqrt(x * x + z * z) < 0.29 then 0x3FA9D6 else 0x7FDDF4
		end)
		for _, side in { -1, 1 } do -- the thread is still in it
			out:Add(
				Shape.tube(
					{ { -0.12, 0.09, 0.09 * side }, { 0, 0.15, 0.09 * side }, { 0.12, 0.09, 0.09 * side } },
					0.035,
					{ sides = 4, colour = 0xFFF6E6 }
				)
			)
		end
		return soft(make, out:Turn(9, 0, 5):Move(0, 0.03, 0))
	end,
	["plush/bit_coin"] = function(make) -- a sequin
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0.05, 0.06 }, { 0.2, 0.04 }, { 0.3, 0.1 }, { 0.2, 0 }, { 0.05, 0.02 } },
			{ sides = 12, soft = 30, colour = 0xFFD35A }
		)
		return { make.Craft.piece(out:Turn(14, 0, 0):Move(0, 0.04, 0), "Metal") }
	end,
	["plush/bit_bead"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(0.46, 0.4, 0.46), 2):Soft(180):Move(0, 0.2, 0)
		out:Paint(function(_, y)
			return if y > 0.3 then 0xFFF3FA else 0xF28CC0
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- A curl of wool.
	["plush/bit_wool"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 19 do
			local a = i * 0.5
			local far = 0.16 + i * 0.025
			table.insert(
				points,
				{ math.cos(a) * far + i * 0.02, 0.08 + 0.05 * math.sin(i * 2.1), math.sin(a) * far }
			)
		end
		local out = Shape.tube(points, 0.075, { sides = 5, smooth = 0, colour = 0x8A6BE0, soft = 180 })
		out:Paint(function(x, _, z)
			return if math.sin(math.atan2(z, x) * 9) > 0 then 0xA98AF2 else 0x8A6BE0
		end)
		return soft(make, out)
	end,
	-- A heart that somebody has cut out of felt.
	["plush/bit_heart"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.12 }, { 0.3, 0.12 }, { 0.42, 0.08 }, { 0.42, 0.02 }, { 0, 0 } },
			{ sides = 20, soft = 60, colour = 0xFF6B7F }
		)
		out:Warp(function(x, y, z)
			local a = math.abs(math.atan2(z, x))
			local k = 1 - 0.42 * math.exp(-(a / 0.3) ^ 2) + 0.28 * math.exp(-((math.pi - a) / 0.42) ^ 2)
			return x * k, y + 0.16 * x * x, z * k * 1.02
		end)
		return soft(make, out)
	end,
	-- Beads that have learned to walk, one behind the other.
	["plush/bit_walker"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(0.42, 0.38, 0.42), 2):Soft(180):Move(0, 0.27, 0)
		out:Paint(function(_, y)
			return if math.abs(y - 0.27) < 0.05 then 0xFFF3DC else 0x57C9B0
		end)
		legs(Shape, out, 2, 0.14, 0.14, 0.16, 0xFFF3DC)
		for side = -1, 1, 2 do
			out:Add(Shape.ball(Vector3.new(0.09, 0.12, 0.05), 1):Paint(0x2B2440), side * 0.08, 0.32, 0.19)
		end
		return soft(make, out)
	end,

	-- ─── Jelly Lagoon: somebody has eaten sweets here ───────────────────────────────
	["jelly/bit_sprinkle"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, at in { { 0, 0, 20, 0xFFE14D }, { 0.32, 0.2, 110, 0xFF6FA8 }, { -0.24, 0.3, 65, 0x6B8CFF } } do
			out:Add(
				Shape.tube(
					{ { -0.2, 0.08, 0 }, { 0.2, 0.08, 0 } },
					0.075,
					{ sides = 6, smooth = 0, colour = at[4], soft = 180 }
				):Turn(0, at[3], i * 4),
				at[1],
				0,
				at[2]
			)
		end
		return soft(make, out)
	end,
	["jelly/bit_drop"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.42 }, { 0.2, 0.36 }, { 0.33, 0.18 }, { 0.36, 0 }, { 0, 0 } },
			{ sides = 12, smooth = 1, soft = 180, colour = 0xFF7DB8 }
		)
		out:Paint(function(_, y)
			return Shape.Colour.mix(0xFF5FA6, 0xFFC4E0, math.clamp(y / 0.42, 0, 1))
		end)
		return { make.Craft.piece(out, "Glass") }
	end,
	["jelly/bit_sugar"] = function(make)
		local Shape = make.Shape
		local out = Shape.box(Vector3.new(0.46, 0.44, 0.46), { round = 0.06 }):Paint(0xFFFFFF):Move(0, 0.2, 0)
		return soft(make, out:Turn(0, 20, 0))
	end,
	["jelly/bit_ring"] = function(make) -- a peach ring
		local Shape = make.Shape
		local points = {}
		for i = 0, 12 do
			local a = i / 12 * 2 * math.pi
			table.insert(points, { math.cos(a) * 0.3, 0.13, math.sin(a) * 0.3 })
		end
		local out = Shape.tube(points, 0.14, { sides = 7, smooth = 0, colour = 0xFFA24D, soft = 180 })
		out:Paint(function(x, _, z)
			return Shape.Colour.mix(0xFF7F5A, 0xFFD978, math.clamp(0.5 + x + z * 0.4, 0, 1))
		end)
		return soft(make, out)
	end,
	-- A bear of gum. There are more of them, and they are on their way somewhere.
	["jelly/bit_bear"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, b in
			{
				{ 0, 0.31, 0, 0.42, 0.5, 0.36 },
				{ 0, 0.66, 0.02, 0.4, 0.36, 0.34 },
				{ -0.14, 0.81, 0, 0.17, 0.17, 0.13 },
				{ 0.14, 0.81, 0, 0.17, 0.17, 0.13 },
				{ -0.16, 0.42, 0.11, 0.16, 0.16, 0.26 },
				{ 0.16, 0.42, 0.11, 0.16, 0.16, 0.26 },
				{ -0.11, 0.11, 0.08, 0.2, 0.24, 0.28 },
				{ 0.11, 0.11, 0.08, 0.2, 0.24, 0.28 },
				{ 0, 0.62, 0.17, 0.17, 0.13, 0.13 },
			}
		do
			out:Add(Shape.ball(Vector3.new(b[4], b[5], b[6]), 1), b[1], b[2], b[3])
		end
		out:Soft(180):Paint(function(_, y)
			return Shape.Colour.mix(0x1FBF6B, 0x9BF08A, math.clamp(y / 0.85, 0, 1))
		end)
		return soft(make, out)
	end,
}
