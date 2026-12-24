--[[
	The three champions of Plush Hills, on the rig of all folk (Kit/muchling): body, head, arm, foot. Front +z.
	  Mister Hold      a bear so large and round that every hug has room in him; a patch over the heart, a knitted scarf
	  Professor Darn   an owl out of two socks that never belonged together, with a needle behind the ear
	  Sir Thimble      a mouse; his helmet is a thimble, his sword a pin with a pearl
	and what they give away: plush/prize_hug (an armchair that hugs), _socks (a line of pairs), _pin (the pin, stuck in its cushion)
]]
local Dress = require(script.Parent.Parent.Dress)
local dress, face, glove = Dress.dress, Dress.face, Dress.glove

local TAU = math.pi * 2
local CREAM, NIGHT, ROSE = 0xFFF6E0, 0x33204A, 0xFF7FA0
local HONEY, BELLY, WOOL = 0xD9935A, 0xFFDDB0, 0x4FB7B0
local SKY, STRIPE = 0x6FA8F0, 0xFFE9A8
local MOUSE, INNER, STEEL = 0xB9A6D8, 0xFFB9CF, 0xC9D6E8

-- A seam: short stitches along a line of points.
local function stitches(shape: any, Shape: any, points: { { number } }, colour: number)
	for _, p in points do
		shape:Add(
			Shape.box(Vector3.new(0.12, 0.42, 0.14), { colour = colour }):Turn(0, 0, p[4] or 0),
			p[1],
			p[2],
			p[3]
		)
	end
end

local kit = {}

-- ─── Mister Hold ─────────────────────────────────────────────────────────────────────
kit["plush/folk_hold"] = function(make)
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(4.3, 4.5, 3.9), 3):Paint(HONEY):Move(0, 1.35, 0)
	body:Split(function(x, y, z)
		return if z > 0 then 1.35 - math.sqrt(x * x + ((y - 1.0) * 0.9) ^ 2) else -1
	end, BELLY)
	-- Sewn on by himself: where the heart is, and a little crooked.
	body:Add(Shape.box(Vector3.new(0.95, 0.95, 0.2), { colour = ROSE }):Turn(-12, 14, 12), 0.78, 1.75, 1.72)
	stitches(body, Shape, { { 0, 0.15, 1.8, 0 }, { 0, 0.75, 1.94, 0 }, { 0, -0.4, 1.5, 0 } }, 0xB8733E)
	local scarf = {}
	for index = 0, 9 do
		local a = index / 9 * TAU
		scarf[index + 1] = { math.sin(a) * 1.3, 0.07 * math.sin(a * 2), math.cos(a) * 1.3 }
	end
	body:Add(Shape.tube(scarf, 0.42, { sides = 6, smooth = 1, colour = WOOL }), 0, 3.05, 0.1)
	body:Add(Shape.box(Vector3.new(0.85, 1.9, 0.26), { colour = WOOL }):Turn(-10, 0, 9), -0.85, 2.0, 1.86)
	body:Add(Shape.box(Vector3.new(0.88, 0.28, 0.3), { colour = CREAM }):Turn(-10, 0, 9), -0.76, 1.4, 2.0)
	body:Add(Shape.ball(0.95, 1):Paint(BELLY), 0, 0.3, -1.95)
	return dress(make, body, 4, 0.1)
end

kit["plush/folk_hold_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(3.3, 2.9, 2.9), 3):Paint(HONEY):Move(0, 1.4, 0.05)
	for side = -1, 1, 2 do
		head:Add(Shape.ball(Vector3.new(1.1, 1.1, 0.7), 2):Paint(HONEY), side * 1.3, 2.55, -0.1)
		head:Add(Shape.ball(Vector3.new(0.62, 0.62, 0.4), 1):Paint(BELLY), side * 1.3, 2.55, 0.2)
	end
	head:Add(Shape.ball(Vector3.new(1.45, 1.0, 1.0), 2):Paint(BELLY), 0, 0.92, 1.22)
	head:Add(Shape.ball(Vector3.new(0.56, 0.42, 0.4), 1):Paint(NIGHT), 0, 1.24, 1.66)
	return face(make, head, 3.4, 0.09, {
		y = 1.72,
		size = 0.58,
		apart = 0.92,
		sides = 8,
		iris = 0x6B3F1E,
		angle = 0,
		lid = 0.2,
		brow = -10,
		hair = 0xA8652F,
		thick = 0.18,
		mouth = false,
		cheeks = 0xFFA98A,
		skin = HONEY,
	})
end

kit["plush/folk_hold_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.1, 0 }, { 0.12, -1.1, 0.1 }, { 0, -2.0, 0.2 } }, 0.56, {
		sides = 8,
		smooth = 1,
		cap = "round",
		colour = HONEY,
	})
	arm:Add(Shape.ball(Vector3.new(1.35, 1.2, 1.3), 1):Paint(BELLY), 0, -2.2, 0.25)
	return dress(make, arm, 2.4, 0.09)
end

kit["plush/folk_hold_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0, 0 } }, 0.55, { sides = 7, colour = HONEY })
	foot:Add(Shape.ball(Vector3.new(1.35, 0.8, 1.75), 1):Paint(HONEY), 0, 0.02, 0.3)
	return dress(make, foot, 1.8, 0.08)
end

-- ─── Professor Darn ──────────────────────────────────────────────────────────────────
kit["plush/folk_darn"] = function(make)
	local Shape = make.Shape
	-- The first sock, blue with cream rings; he stands on its toe.
	local body = Shape.lathe({
		{ 0, 3.0 },
		{ 1.05, 2.95 },
		{ 1.2, 2.3 },
		{ 1.55, 1.1 },
		{ 1.5, 0.2 },
		{ 0.95, -0.5 },
		{ 0, -0.6 },
	}, { sides = 14, smooth = 1, colour = SKY })
	body:Split(function(_, y)
		return 0.27 - math.abs((y + 0.3) % 1.15 - 0.55)
	end, CREAM)
	-- The heel has been darned with whatever was at hand.
	body:Add(Shape.ball(Vector3.new(1.5, 1.3, 0.5), 2):Paint(ROSE):Turn(-8, 0, 0), 0, 0.75, 1.36)
	stitches(
		body,
		Shape,
		{ { -0.4, 0.8, 1.62, 35 }, { 0.02, 0.62, 1.66, -30 }, { 0.42, 0.86, 1.6, 35 } },
		CREAM
	)
	for index = -1, 1 do
		body:Add(
			Shape.ball(Vector3.new(0.6, 1.3, 0.3), 1):Paint(SKY):Turn(38, 0, index * 20),
			index * 0.45,
			0.05,
			-1.55
		)
	end
	return dress(make, body, 3.2, 0.09)
end

kit["plush/folk_darn_head"] = function(make)
	local Shape = make.Shape
	-- The other sock, yellow, pulled over from above; its cuff is his collar.
	local head = Shape.lathe({
		{ 0, 2.55 },
		{ 0.85, 2.4 },
		{ 1.45, 1.75 },
		{ 1.5, 0.9 },
		{ 1.15, 0.25 },
		{ 1.4, 0.15 },
		{ 1.4, -0.25 },
		{ 0, -0.25 },
	}, { sides = 14, smooth = 1, colour = STRIPE })
	head:Split(function(_, y)
		return 0.17 - y
	end, 0xFFA45C)
	for side = -1, 1, 2 do
		head:Add(
			Shape.lathe({ { 0, 1.15 }, { 0.38, 0.35 }, { 0.42, 0 }, { 0, 0 } }, {
				sides = 7,
				smooth = 1,
				colour = 0xFFA45C,
			}):Turn(0, 0, -side * 24),
			side * 0.95,
			2.0,
			0
		)
	end
	head:Add(
		Shape.lathe(
			{ { 0, 0.62 }, { 0.3, 0.1 }, { 0.32, 0 }, { 0, 0 } },
			{ sides = 7, smooth = 1, colour = 0xFF8A4A }
		)
			:Turn(118, 0, 0),
		0,
		0.98,
		1.35
	)
	-- A needle behind the ear, threaded: one never knows.
	head:Add(
		Shape.tube(
			{ { 1.35, 0.9, -0.5 }, { 1.5, 3.1, 0.1 } },
			0.09,
			{ sides = 5, cap = "round", colour = STEEL }
		)
	)
	head:Add(
		Shape.tube(
			{ { 1.5, 3.0, 0.1 }, { 1.95, 2.5, -0.1 }, { 1.7, 1.7, -0.5 }, { 2.05, 1.1, -0.4 } },
			0.07,
			{
				sides = 5,
				smooth = 2,
				colour = ROSE,
			}
		)
	)
	return face(make, head, 2.6, 0.085, {
		y = 1.5,
		size = 0.82,
		apart = 0.78,
		sides = 10,
		iris = 0x3E7F5A,
		angle = 0,
		lid = 0.26,
		brow = 10,
		hair = 0xFF8A4A,
		thick = 0.16,
		mouth = false,
		cheeks = 0xFFC08A,
		skin = STRIPE,
	})
end

kit["plush/folk_darn_arm"] = function(make)
	local Shape = make.Shape
	local wing = Shape.ball(Vector3.new(0.6, 2.3, 1.5), 2):Paint(SKY):Move(0, -0.95, 0)
	wing:Split(function(_, y)
		return -1.35 - y
	end, CREAM)
	return dress(make, wing, 2, 0.08)
end

kit["plush/folk_darn_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.6, 0 }, { 0, 0, 0 } }, 0.18, { sides = 6, colour = 0xFF8A4A })
	for index = -1, 1 do
		foot:Add(
			Shape.ball(Vector3.new(0.42, 0.26, 1.05), 1):Paint(0xFF8A4A):Turn(0, index * 26, 0),
			index * 0.24,
			-0.02,
			0.34
		)
	end
	return dress(make, foot, 1.5, 0.065)
end

-- ─── Sir Thimble ─────────────────────────────────────────────────────────────────────
kit["plush/folk_thimble"] = function(make)
	local Shape = make.Shape
	local body = Shape.lathe({
		{ 0, 1.75 },
		{ 0.6, 1.65 },
		{ 1.0, 0.75 },
		{ 1.05, 0.1 },
		{ 0.65, -0.35 },
		{ 0, -0.4 },
	}, { sides = 12, smooth = 1, colour = MOUSE })
	body:Split(function(x, y, z)
		return if z > 0 then 0.6 - math.sqrt(x * x + ((y - 0.45) * 0.8) ^ 2) else -1
	end, CREAM)
	-- A ribbon across the chest with his only medal: a button.
	body:Add(Shape.tube({ { -0.72, 1.35, 0.42 }, { 0, 0.85, 1.05 }, { 0.8, 0.2, 0.7 } }, 0.13, {
		sides = 5,
		smooth = 1,
		colour = 0xE8493F,
	}))
	body:Add(Shape.ball(Vector3.new(0.46, 0.46, 0.2), 1):Paint(0x5CC8E8), 0.02, 0.85, 1.12)
	body:Add(
		Shape.tube({ { 0, 0, -0.9 }, { 0.3, -0.2, -1.7 }, { 1.1, 0.35, -2.0 }, { 1.0, 1.0, -1.9 } }, 0.12, {
			sides = 5,
			smooth = 2,
			cap = "round",
			colour = INNER,
		})
	)
	return dress(make, body, 2.6, 0.08)
end

kit["plush/folk_thimble_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(1.95, 1.75, 1.85), 3):Paint(MOUSE):Move(0, 0.9, 0.1)
	for side = -1, 1, 2 do
		head:Add(
			Shape.ball(Vector3.new(1.55, 1.6, 0.34), 2):Paint(MOUSE):Turn(0, side * 14, 0),
			side * 1.32,
			1.7,
			-0.2
		)
		head:Add(
			Shape.ball(Vector3.new(1.05, 1.1, 0.24), 1):Paint(INNER):Turn(0, side * 14, 0),
			side * 1.32,
			1.7,
			-0.02
		)
		head:Add(
			Shape.tube(
				{ { side * 0.2, 0.55, 1.05 }, { side * 1.25, 0.62, 0.95 } },
				0.045,
				{ sides = 4, colour = NIGHT }
			)
		)
	end
	head:Add(Shape.ball(Vector3.new(0.75, 0.55, 0.7), 1):Paint(CREAM), 0, 0.55, 1.0)
	head:Add(Shape.ball(Vector3.new(0.3, 0.26, 0.24), 1):Paint(ROSE), 0, 0.7, 1.33)
	local helmet = Shape.lathe(
		{ { 0, 1.35 }, { 0.62, 1.25 }, { 0.8, 0.2 }, { 1.0, 0.12 }, { 1.0, -0.1 }, { 0, -0.1 } },
		{
			sides = 12,
			smooth = 1,
			colour = STEEL,
		}
	)
	for ring = 0, 1 do
		for index = 0, 5 do
			local a = (index + ring * 0.5) / 6 * TAU
			local r = 0.77 - ring * 0.07
			helmet:Add(
				Shape.ball(Vector3.new(0.17, 0.17, 0.17), 1):Paint(0x93A6C4),
				math.sin(a) * r,
				0.45 + ring * 0.42,
				math.cos(a) * r
			)
		end
	end
	head:Add(helmet:Turn(-8, 0, -10), 0.05, 1.55, 0)
	return face(make, head, 2.2, 0.075, {
		y = 1.06,
		size = 0.5,
		apart = 0.56,
		sides = 8,
		iris = 0x5B4BB0,
		angle = 0,
		lid = 0.1,
		brow = 14,
		hair = 0x7F6BA8,
		thick = 0.14,
		mouth = false,
		cheeks = INNER,
		skin = MOUSE,
	})
end

kit["plush/folk_thimble_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.1, -0.5, 0.05 }, { 0, -1.0, 0.2 } }, 0.2, {
		sides = 6,
		smooth = 1,
		colour = MOUSE,
	})
	arm:Add(glove(Shape, 0.72, CREAM), 0, -1.15, 0.22)
	return dress(make, arm, 1.4, 0.06)
end

kit["plush/folk_thimble_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.5, 0 }, { 0, 0, 0 } }, 0.2, { sides = 6, colour = MOUSE })
	foot:Add(Shape.ball(Vector3.new(0.62, 0.46, 1.05), 1):Paint(0xE8493F), 0, -0.04, 0.22)
	return dress(make, foot, 1.2, 0.06)
end

-- His sword; origin = the hand.
kit["plush/folk_pin"] = function(make)
	local Shape = make.Shape
	local pin = Shape.tube({ { 0, -0.5, 0 }, { 0, 3.2, 0 } }, function(share)
		return 0.11 - 0.09 * share
	end, { sides = 6, colour = STEEL })
	pin:Add(Shape.ball(0.62, 2):Paint(ROSE), 0, -0.6, 0)
	return dress(make, pin, 1.8, 0.05)
end

-- ─── What they give away ─────────────────────────────────────────────────────────────

-- An armchair with arms: whoever sits in it is held.
kit["plush/prize_hug"] = function(make)
	local Shape = make.Shape
	local chair = Shape.ball(Vector3.new(5.6, 2.6, 5), 2, 3):Paint(HONEY):Move(0, 1.3, 0)
	chair:Add(Shape.ball(Vector3.new(5.2, 6, 2.2), 2, 3):Paint(HONEY):Turn(-10, 0, 0), 0, 4.2, -1.9)
	chair:Add(Shape.ball(Vector3.new(3.8, 1.1, 3.6), 1):Paint(BELLY), 0, 2.5, 0.35)
	for side = -1, 1, 2 do
		chair:Add(Shape.ball(Vector3.new(1.7, 1.7, 1.1), 1):Paint(HONEY), side * 1.9, 7.1, -2.3)
		chair:Add(Shape.tube({
			{ side * 2.5, 3.6, -1.4 },
			{ side * 3.2, 3.5, 0.6 },
			{ side * 2.4, 3.2, 2.5 },
			{ side * 0.9, 3.0, 3.0 },
		}, 0.72, { sides = 7, smooth = 2, cap = "round", colour = HONEY }))
	end
	chair:Add(Shape.box(Vector3.new(1.3, 1.3, 0.24), { colour = ROSE }):Turn(-10, 0, 12), 0.9, 5.0, -0.85)
	return dress(make, chair, 4.4, 0.1)
end

-- A little line on which every sock hangs beside its own.
kit["plush/prize_socks"] = function(make)
	local Shape = make.Shape
	local all = Shape.new()
	for side = -1, 1, 2 do
		all:Add(
			Shape.tube(
				{ { side * 4, 0, 0 }, { side * 3.7, 6.2, 0 } },
				0.28,
				{ sides = 7, cap = "round", colour = 0xC98B4F }
			)
		)
		all:Add(Shape.ball(0.9, 1):Paint(ROSE), side * 3.7, 6.4, 0)
	end
	all:Add(
		Shape.tube(
			{ { -3.7, 5.9, 0 }, { 0, 5.4, 0 }, { 3.7, 5.9, 0 } },
			0.09,
			{ sides = 4, smooth = 2, colour = CREAM }
		)
	)
	for pair = 0, 1 do
		for one = 0, 1 do
			local colour = if pair == 0 then SKY else 0xFFA45C
			local sock = Shape.tube(
				{ { 0, 0, 0 }, { 0, -1.8, 0 }, { 0.25, -2.4, 0 }, { 1.1, -2.6, 0 } },
				0.42,
				{
					sides = 7,
					smooth = 1,
					cap = "round",
					colour = colour,
				}
			)
			sock:Split(function(_, y)
				return y + 0.5
			end, CREAM)
			all:Add(sock:Turn(0, 0, one * 7 - 3), -2.6 + pair * 3.2 + one * 1.35, 5.35, 0)
		end
	end
	return dress(make, all, 4, 0.09)
end

kit["plush/prize_pin"] = function(make)
	local Shape = make.Shape
	local all = Shape.ball(Vector3.new(5.4, 3, 5.4), 3):Paint(0xE8493F):Move(0, 1.4, 0)
	all:Split(function(x, _, z)
		return 0.16 - math.abs(((math.atan2(x, z) / TAU * 6) % 1) - 0.5) * math.sqrt(x * x + z * z) * 0.9
	end, CREAM)
	all:Add(Shape.tube({ { 0.3, 2, 0 }, { 1.3, 7.6, 0 } }, 0.16, { sides = 6, colour = STEEL }))
	all:Add(Shape.ball(1.25, 2):Paint(ROSE), 1.35, 7.9, 0)
	all:Add(
		Shape.lathe({ { 0, 1.7 }, { 0.8, 1.55 }, { 1.05, 0.2 }, { 1.25, 0 }, { 0, 0 } }, {
			sides = 12,
			smooth = 1,
			colour = STEEL,
		}):Turn(0, 0, 24),
		-1.4,
		2.4,
		0.7
	)
	return dress(make, all, 4, 0.09)
end

return kit
