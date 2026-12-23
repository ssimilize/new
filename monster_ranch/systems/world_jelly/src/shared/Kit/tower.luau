-- The tower of Jelly Lagoon: moulds turned over one on another, each with something in it that should not be there.
local Goo = require(script.Parent.Parent.Goo)

-- 100 tall, foot at 0, ribs all around.
local function mould(Shape, profile: any, ribs: number, deep: number, colour: any): any
	return Shape.lathe(profile, {
		sides = ribs * 3,
		colour = colour,
		soft = 180,
		wave = function(a, t)
			return 1 + deep * math.sin(a * ribs) * math.sin(math.min(1, t * 1.35) * math.pi)
		end,
	})
end

return {
	-- One like a crown, 100 tall, 108 across.
	["jelly/mould"] = {
		landmark = true,
		make = function(make)
			local shape = mould(
				make.Shape,
				{ { 0, 0 }, { 44, 0 }, { 52, 5 }, { 50, 34 }, { 45, 70 }, { 40, 90 }, { 31, 98 }, { 0, 96 } },
				9,
				0.055,
				0xFFFFFF
			)
			return Goo.clear(make, shape, nil, { unit = 60, clear = 0.5, gloss = 5, wobble = 0.006 })
		end,
	},
	-- One in three steps, like a wedding cake.
	["jelly/mould_step"] = {
		landmark = true,
		make = function(make)
			local shape = mould(make.Shape, {
				{ 0, 0 },
				{ 46, 0 },
				{ 53, 5 },
				{ 52, 32 },
				{ 47, 38 },
				{ 46, 64 },
				{ 41, 70 },
				{ 39, 92 },
				{ 32, 98 },
				{ 0, 97 },
			}, 7, 0.07, 0xFFFFFF)
			return Goo.clear(make, shape, nil, { unit = 60, clear = 0.5, gloss = 5, wobble = 0.006 })
		end,
	},
	-- What they stand on: a biscuit with a ruff of cream that runs over. 124 across, its top at 0.
	["jelly/plate"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = Shape.lathe({ { 0, 0 }, { 52, 0 }, { 58, -3 }, { 55, -7 }, { 0, -7 } }, {
				sides = 20,
				colour = 0xF2B36B,
				wave = function(a)
					return 1 + 0.025 * math.sin(a * 10)
				end,
			})
			Goo.around(10, function(a, i)
				plate:Add(
					Shape.ball(Vector3.new(19, 12, 13), 2)
						:Paint(if i % 2 == 0 then Goo.CREAM else 0xFFC4DE)
						:Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 52,
					0,
					math.sin(a) * 52
				)
				if i % 2 == 0 then
					plate:Add(
						Goo.drip(Shape, 2.6, 13 + 5 * (i % 3), Goo.CREAM, 6):Minor(),
						math.cos(a) * 52,
						-4,
						math.sin(a) * 52
					)
				end
			end)
			return { make.Craft.piece(plate:Shade(), "SmoothPlastic") }
		end,
	},

	-- A goldfish, 44 long, asleep (front +z is its side). He thinks the jelly is weather.
	["jelly/fish"] = function(make)
		local Shape = make.Shape
		local fish = Shape.ball(Vector3.new(32, 23, 17), 4, 2.1):Paint(Goo.GOLD)
		fish:Split(function(x, y)
			return math.sin(x * 0.42 + math.abs(y) * 0.1) - 0.72 + (if x < -5 then -9 else 0)
		end, 0xFF7A3D)
		fish:Split(function(_, y)
			return -4.5 - y
		end, 0xFFE9A8)
		local tail = Shape.slab(
			Shape.Outline.smooth({ { 0, 3 }, { 12, 11 }, { 9, 0 }, { 13, -11 }, { 0, -3 } }, 2),
			2.4,
			{ colour = 0xFF7A3D }
		)
		fish:Add(tail, 13, 0, 0)
		fish:Add(
			Shape.slab(Shape.Outline.leaf(13, 8, 2), 1.6, { colour = 0xFF7A3D }):Turn(0, 0, -62),
			3,
			11,
			0
		)
		local solid = Shape.new()
		-- One eye to each side; the mouth blows a bubble.
		for _, side in { -1, 1 } do
			local eye = Goo.line(Shape, { { -2.6, 0.6 }, { -1.1, -1.1 }, { 1.1, -1.1 }, { 2.6, 0.6 } }, 0.6)
			local z = fish:Front(-9, 3)
			solid:Add(eye:Turn(0, if side < 0 then 158 else -22, 0), -9, 3, side * (z + 0.5))
			solid:Add(
				Goo.disc(Shape, 4.4, 2.8, Goo.CHEEK, 9):Turn(0, if side < 0 then 158 else -22, 0):Minor(),
				-10.4,
				-1.6,
				side * ((fish:Front(-10.4, -1.6) or 6) + 0.5)
			)
		end
		fish:Add(Shape.ball(Vector3.new(3, 4.4, 5), 2):Paint(0xFF9A5A), -16, -1.6, 0)
		return Goo.glaze(make, fish, solid, { unit = 26, glow = 0xFFE27A })
	end,

	-- Somebody's sock, 46 tall, striped, with a hole at the toe.
	["jelly/sock"] = function(make)
		local Shape = make.Shape
		local sock = Shape.tube(
			{ { -6, 22, 0 }, { -6, 4, 0 }, { -5, -11, 0 }, { 3, -17, 0 }, { 15, -17, 0 } },
			function(t)
				return 8.4 - 1.4 * math.sin(t * math.pi) + (if t > 0.95 then -1 else 0)
			end,
			{ sides = 10, smooth = 2, cap = "round", colour = Goo.CREAM }
		)
		sock:Split(function(_, y)
			return if y > -9 then math.sin(y * 0.62) - 0.1 else -1
		end, Goo.PINK)
		sock:Paint(Goo.TEAL, function(x, y)
			return x > 14 or (x < -6 and y < -12)
		end)
		sock:Add(
			Shape.lathe(
				{ { 0, 3 }, { 8, 3 }, { 9.6, 0 }, { 8.6, -3 }, { 0, -3 } },
				{ sides = 10, colour = Goo.TEAL, soft = 180 }
			),
			-6,
			23,
			0
		)
		sock:Add(Shape.ball(6, 2):Paint(0xFFC79B), 21.4, -15.6, 2.4) -- the toe is still in it
		return Goo.glaze(make, sock, nil, { unit = 24, gloss = 0 })
	end,

	-- A grand piano, 56 wide. It still plays: its keys are jelly/keys.
	["jelly/piano"] = function(make)
		local Shape = make.Shape
		local DARK, INSIDE = 0x5A2A86, 0xFFCB5E
		local outline = Shape.Outline.smooth({
			{ -25, -14 },
			{ 25, -14 },
			{ 25, 2 },
			{ 14, 8 },
			{ 8, 22 },
			{ -8, 30 },
			{ -23, 26 },
			{ -25, 8 },
		}, 2)
		local body = Shape.slab(outline, 9, { colour = DARK }):Turn(-90, 0, 0)
		body:Add(
			Shape.slab(outline, 0.8, { colour = INSIDE }):Scale(0.93, 0.93, 1):Turn(-90, 0, 0),
			0,
			4.6,
			0
		)
		-- The lid, open like the mouth of somebody who sings.
		body:Add(
			Shape.slab(outline, 1.4, { colour = 0x7B3DB0 })
				:Move(25, 0, 0)
				:Turn(-90, 0, 0)
				:Turn(0, 0, 40)
				:Move(-25, 0, 0),
			0,
			6,
			0
		)
		body:Add(Shape.tube({ { 10, 5, -6 }, { 7, 25, -6 } }, 0.7, { sides = 4, colour = INSIDE }))
		for _, leg in { { -20, 9 }, { 20, 9 }, { -10, -20 } } do
			body:Add(
				Shape.lathe(
					{ { 0, 0 }, { 2.6, 0 }, { 1.4, -10 }, { 2.4, -13 }, { 1.6, -17 }, { 0, -17 } },
					{ sides = 7, colour = DARK, soft = 180 }
				),
				leg[1],
				-4,
				leg[2]
			)
		end
		body:Add(Shape.box(Vector3.new(50, 3, 9), { colour = DARK }), 0, -2, 17)
		local solid = Shape.new()
		-- The gaps between the teeth of the keyboard; the white ones move.
		for i = -6, 6 do
			if i % 7 ~= 3 and i % 7 ~= 0 then
				solid:Add(Shape.box(Vector3.new(1.7, 1.8, 4.6), { colour = 0x2B1440 }), i * 3.5, 1.8, 15.6)
			end
		end
		for _, side in { -1, 1 } do
			solid:Add(Goo.eye(Shape, 3.4, true), side * 6, 0.6, 14.8)
		end
		return Goo.glaze(make, body, solid, { unit = 40, gloss = 0, glow = 0x8E4BC9 })
	end,
	-- Every other white key: two of these take turns.
	["jelly/keys"] = function(make)
		local Shape = make.Shape
		local keys = Shape.new()
		for i = -3, 3 do
			keys:Add(Shape.box(Vector3.new(3.1, 1.6, 8), { colour = 0xFFFFFF }), i * 7 - 1.75, 0, 0)
		end
		return { make.Craft.piece(keys:Shade(), "SmoothPlastic") }
	end,

	-- A cow in a swimming ring, 40 long. Nobody has asked her.
	["jelly/cow"] = function(make)
		local Shape = make.Shape
		local cow = Shape.ball(Vector3.new(21, 19, 29), 3, 2.4):Paint(0xFFFFFF)
		cow:Split(function(x, y, z)
			return math.noise(x * 0.09 + 4, y * 0.09, z * 0.09 + 2) - 0.09
		end, 0x6B4A8E)
		local head = Shape.ball(Vector3.new(14, 14, 13), 3, 2.3):Paint(0xFFFFFF)
		local solid = Shape.new()
		local snout = Shape.ball(Vector3.new(13, 7.6, 7), 2):Paint(0xFFB3C9)
		for _, side in { -1, 1 } do
			Goo.on(head, Goo.eye(Shape, 3, true), side * 3.4, 2.4, solid, 0.4)
			head:Add(
				Shape.ball(Vector3.new(7, 2.4, 3.6), 2):Paint(0x6B4A8E):Turn(0, 0, side * -16),
				side * 9,
				4.4,
				-1
			)
			head:Add(
				Shape.tube(
					{ { side * 3.4, 6, 0 }, { side * 5.4, 9, 0 }, { side * 4.4, 11.6, 0 } },
					{ 1.3, 1, 0.4 },
					{ sides = 5, colour = 0xFFE9A8 }
				)
			)
			solid:Add(Goo.disc(Shape, 1.6, 2, 0xB34C78, 7):Minor(), side * 2.4, -2.4, 8.7)
			for _, z in { -9, 9 } do
				cow:Add(
					Shape.lathe(
						{ { 0, 2 }, { 3, 2 }, { 2.7, -8 }, { 0, -8 } },
						{ sides = 7, colour = 0xFFFFFF, soft = 180 }
					),
					side * 6.4,
					-8,
					z
				)
			end
		end
		head:Add(snout, 0, -3, 5)
		cow:Add(head, 0, 9, 18)
		solid:Move(0, 9, 18)
		local swim = Shape.tube(
			Goo.arc(14, function()
				return 14
			end),
			5,
			{ closed = true, sides = 7, colour = Goo.RED }
		)
		swim:Split(function(x, y)
			return math.sin(math.atan2(y, x) * 4)
		end, 0xFFFFFF)
		cow:Add(swim:Scale(1, 0.92, 1), 0, -1, 1)
		cow:Add(
			Shape.tube(
				{ { 0, 4, -14 }, { 3, 8, -19 }, { -2, 13, -20 } },
				{ 1, 0.8, 1.6 },
				{ sides = 5, smooth = 1, colour = 0x6B4A8E }
			)
		)
		return Goo.glaze(make, cow, solid, { unit = 24, gloss = 2 })
	end,

	-- A lighthouse keeper's hat? No: a rubber duck with a crown, 30 tall, on top of everything.
	["jelly/duck"] = function(make)
		local Shape = make.Shape
		local duck = Shape.ball(Vector3.new(24, 17, 30), 3, 2.2):Paint(0xFFD84D)
		duck:Warp(function(x, y, z)
			return x, y + math.max(0, -z - 7) * 0.8, z
		end)
		local head = Shape.ball(16, 3):Paint(0xFFD84D)
		local solid = Shape.new()
		Goo.look(head, solid, Shape, { y = 2, apart = 3.4, size = 2.7, wide = 0.1, cheeks = true })
		head:Add(Shape.ball(Vector3.new(8, 3, 7), 2):Paint(0xFF7A3D), 0, -1.6, 8)
		head:Add(
			Shape.lathe({ { 0, 1 }, { 5, 1 }, { 6.4, 7 }, { 4.6, 4.6 }, { 0, 3 } }, {
				sides = 10,
				colour = Goo.PINK,
			}),
			0,
			6,
			0
		)
		duck:Add(head, 0, 13, 6)
		solid:Move(0, 13, 6)
		return Goo.glaze(make, duck, solid, { unit = 20, glow = Goo.GOLD, gloss = 3 })
	end,
}
