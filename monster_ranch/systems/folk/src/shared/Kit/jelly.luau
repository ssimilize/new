--[[
	The three champions of Jelly Lagoon, on the rig of all folk (Kit/muchling): body, head, arm, foot. Front +z.
	  Moo       a cow in a swimming ring, with a bathing cap; the ring is what she trusts
	  Custard   a pudding with sauce over his forehead and very thin nerves
	  Octavio   an octopus who juggles; his fez has never fallen off
	and what they give away: jelly/prize_ring (the ring, blown up again), _pudding, _balls (three balls that stay in the air)
]]
local Dress = require(script.Parent.Parent.Dress)
local dress, face, glove = Dress.dress, Dress.face, Dress.glove

local TAU = math.pi * 2
local WHITE, CREAM, NIGHT = 0xFFFFFF, 0xFFF6E0, 0x33204A
local PATCH, SNOUT, RED, SEA = 0x6A5A92, 0xFFB9C9, 0xFF5D6E, 0x39C6C0
local EGG, SAUCE, CHERRY = 0xFFDF7A, 0xC4632E, 0xF0364F
local PLUM, PALE = 0xB66BE0, 0xFFC4EC

-- Six pieces in two colours, each a short bend.
local function ring(Shape: any, r: number, thick: number, first: number, second: number): any
	local all = Shape.new()
	for piece = 0, 5 do
		local points = {}
		for index = 0, 3 do
			local a = (piece + index / 3) / 6 * TAU
			points[index + 1] = { math.sin(a) * r, 0, math.cos(a) * r }
		end
		all:Add(
			Shape.tube(
				points,
				thick,
				{ sides = 6, smooth = 0, colour = if piece % 2 == 0 then first else second }
			)
		)
	end
	return all
end

-- A thick sauce that has run down over an edge, in tongues of different length.
local function drips(shape: any, Shape: any, r: number, y: number, colour: number, lengths: { number })
	for index, long in lengths do
		local a = (index - 0.5) / #lengths * TAU
		shape:Add(
			Shape.ball(Vector3.new(0.62, long, 0.42), 1):Paint(colour):Turn(0, math.deg(a), 0),
			math.sin(a) * r,
			y - long * 0.32,
			math.cos(a) * r
		)
	end
end

local kit = {}

-- ─── Moo ─────────────────────────────────────────────────────────────────────────────
kit["jelly/folk_moo"] = function(make)
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(3.5, 4.0, 3.2), 3):Paint(WHITE):Move(0, 1.25, 0)
	for _, spot in
		{
			{ -1.3, 2.3, 0.7, 0.85 },
			{ 1.4, 0.2, 0.6, 0.75 },
			{ 0.6, 1.9, -1.3, 1.1 },
			{ -1.2, 0.4, -1.0, 0.8 },
		}
	do
		body:Split(function(x, y, z)
			return spot[4] - math.sqrt((x - spot[1]) ^ 2 + (y - spot[2]) ^ 2 + (z - spot[3]) ^ 2)
		end, PATCH)
	end
	body:Add(ring(Shape, 1.85, 0.62, RED, CREAM), 0, 0.75, 0)
	-- The valve: whoever finds it should be a friend.
	body:Add(
		Shape.lathe(
			{ { 0, 0.42 }, { 0.16, 0.38 }, { 0.2, 0 }, { 0, 0 } },
			{ sides = 6, smooth = 0, colour = SEA }
		),
		1.2,
		1.25,
		1.35
	)
	body:Add(
		Shape.tube(
			{ { 0, 0.9, -1.5 }, { 0.2, 1.7, -2.5 }, { 0.7, 0.9, -2.9 } },
			0.1,
			{ sides = 5, smooth = 2, colour = WHITE }
		)
	)
	body:Add(Shape.ball(Vector3.new(0.5, 0.75, 0.5), 1):Paint(PATCH), 0.75, 0.7, -2.95)
	return dress(make, body, 3.8, 0.095)
end

kit["jelly/folk_moo_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(2.6, 2.5, 2.5), 3):Paint(WHITE):Move(0, 1.3, 0.05)
	head:Split(function(x, y, z)
		return 0.95 - math.sqrt((x - 1.05) ^ 2 + (y - 1.6) ^ 2 + (z - 0.75) ^ 2)
	end, PATCH)
	head:Add(Shape.ball(Vector3.new(1.95, 1.05, 1.15), 2):Paint(SNOUT), 0, 0.6, 1.0)
	for side = -1, 1, 2 do
		head:Add(Shape.ball(Vector3.new(0.24, 0.3, 0.14), 1):Paint(0xE07F9C), side * 0.42, 0.72, 1.53)
		head:Add(
			Shape.ball(Vector3.new(1.2, 0.62, 0.4), 1)
				:Paint(if side < 0 then PATCH else WHITE)
				:Turn(0, 0, side * 16),
			side * 1.6,
			1.55,
			-0.1
		)
	end
	-- The bathing cap with one very large flower.
	local cap = Shape.lathe(
		{ { 0, 1.0 }, { 0.75, 0.85 }, { 1.22, 0.3 }, { 1.36, -0.1 }, { 1.2, -0.22 }, { 0, -0.2 } },
		{
			sides = 14,
			smooth = 1,
			colour = SEA,
		}
	)
	cap:Split(function(_, y)
		return 0.1 - math.abs(y + 0.02)
	end, CREAM)
	for index = 0, 4 do
		local a = index / 5 * TAU
		cap:Add(
			Shape.ball(Vector3.new(0.52, 0.52, 0.3), 1):Paint(0xFF9ACB),
			0.85 + math.cos(a) * 0.34,
			0.7 + math.sin(a) * 0.34,
			0.62
		)
	end
	cap:Add(Shape.ball(0.36, 1):Paint(CREAM), 0.85, 0.7, 0.78)
	head:Add(cap:Turn(-14, 0, 0), 0, 2.0, -0.12)
	return face(make, head, 2.8, 0.085, {
		y = 1.42,
		size = 0.62,
		apart = 0.78,
		sides = 10,
		iris = 0x3E6FB0,
		angle = 0,
		lid = 0.22,
		brow = false,
		mouth = false,
		cheeks = 0xFFC2CF,
		skin = WHITE,
	})
end

kit["jelly/folk_moo_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.1, 0 }, { 0.12, -0.8, 0.08 }, { 0, -1.45, 0.2 } }, 0.38, {
		sides = 7,
		smooth = 1,
		colour = WHITE,
	})
	arm:Add(Shape.ball(Vector3.new(0.85, 0.7, 0.9), 1):Paint(PATCH), 0, -1.6, 0.24)
	-- A water wing, on each arm one: safe is safe.
	arm:Add(
		Shape.lathe({ { 0, 0.42 }, { 0.62, 0.3 }, { 0.7, 0 }, { 0.62, -0.3 }, { 0, -0.42 } }, {
			sides = 9,
			smooth = 1,
			colour = 0xFFC233,
		}),
		0.08,
		-0.55,
		0.05
	)
	return dress(make, arm, 1.9, 0.075)
end

kit["jelly/folk_moo_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0, 0 } }, 0.36, { sides = 7, colour = WHITE })
	for side = -1, 1, 2 do
		foot:Add(Shape.ball(Vector3.new(0.56, 0.6, 1.0), 1):Paint(PATCH), side * 0.24, -0.06, 0.16)
	end
	return dress(make, foot, 1.6, 0.07)
end

-- ─── Custard ─────────────────────────────────────────────────────────────────────────
kit["jelly/folk_custard"] = function(make)
	local Shape = make.Shape
	local body = Shape.lathe({
		{ 0, 2.35 },
		{ 1.35, 2.3 },
		{ 1.55, 2.0 },
		{ 2.05, 0.2 },
		{ 1.95, -0.1 },
		{ 0, -0.12 },
	}, { sides = 16, smooth = 1, colour = EGG })
	-- He never goes anywhere without his plate.
	body:Add(
		Shape.lathe(
			{ { 0, 0.22 }, { 2.2, 0.2 }, { 2.7, 0.42 }, { 2.75, 0.28 }, { 1.7, -0.2 }, { 0, -0.2 } },
			{
				sides = 18,
				smooth = 1,
				colour = 0x7FD6F2,
			}
		),
		0,
		-0.22,
		0
	)
	-- A napkin tied like the bow of somebody who has been invited.
	for side = -1, 1, 2 do
		body:Add(
			Shape.ball(Vector3.new(0.85, 0.6, 0.35), 1):Paint(RED):Turn(0, 0, side * 16),
			side * 0.42,
			1.75,
			1.72
		)
	end
	body:Add(Shape.ball(0.36, 1):Paint(CREAM), 0, 1.74, 1.86)
	return dress(make, body, 3.6, 0.09)
end

kit["jelly/folk_custard_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.lathe({
		{ 0, 1.95 },
		{ 0.95, 1.88 },
		{ 1.2, 1.6 },
		{ 1.5, 0.2 },
		{ 1.4, -0.05 },
		{ 0, -0.08 },
	}, { sides = 16, smooth = 1, colour = EGG })
	head:Add(
		Shape.lathe({ { 0, 0.34 }, { 0.95, 0.24 }, { 1.3, -0.05 }, { 1.18, -0.2 }, { 0, -0.15 } }, {
			sides = 14,
			smooth = 1,
			colour = SAUCE,
		}),
		0,
		1.86,
		0
	)
	drips(head, Shape, 1.24, 1.72, SAUCE, { 0.55, 0.95, 1.3, 0.8, 1.2, 0.7, 1.1, 0.5 })
	-- A dab of cream and the cherry: he balances it, that is why he is so careful.
	head:Add(
		Shape.puff({
			{ 0, 0, 0, 0.5 },
			{ 0.32, -0.12, 0.1, 0.32 },
			{ -0.3, -0.12, 0.12, 0.32 },
			{ 0, -0.12, -0.34, 0.32 },
		}, {
			detail = 1,
		}):Paint(CREAM),
		0,
		2.3,
		0
	)
	head:Add(Shape.ball(0.74, 2):Paint(CHERRY), 0.05, 2.95, 0)
	head:Add(
		Shape.tube(
			{ { 0.05, 3.2, 0 }, { 0.2, 3.65, 0 }, { 0.55, 3.85, 0 } },
			0.06,
			{ sides = 5, smooth = 1, colour = 0x5FA83A }
		)
	)
	return face(make, head, 2.5, 0.08, {
		y = 0.86,
		size = 0.62,
		apart = 0.7,
		sides = 10,
		iris = 0x8A4A24,
		angle = 0,
		lid = 0.04,
		brow = -16,
		hair = SAUCE,
		thick = 0.13,
		mouth = false,
		cheeks = 0xFFB070,
		skin = EGG,
	})
end

kit["jelly/folk_custard_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.16, -0.7, 0.05 }, { 0, -1.25, 0.22 } }, 0.2, {
		sides = 6,
		smooth = 1,
		colour = SAUCE,
	})
	arm:Add(glove(Shape, 0.85, CREAM), 0, -1.42, 0.25)
	return dress(make, arm, 1.6, 0.065)
end

kit["jelly/folk_custard_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.6, 0 }, { 0, 0, 0 } }, 0.2, { sides = 6, colour = SAUCE })
	foot:Add(Shape.ball(Vector3.new(0.75, 0.5, 1.15), 1):Paint(RED), 0, -0.02, 0.24)
	return dress(make, foot, 1.3, 0.065)
end

-- ─── Octavio ─────────────────────────────────────────────────────────────────────────
kit["jelly/folk_octavio"] = function(make)
	local Shape = make.Shape
	-- Six of his eight arms are his skirt; the other two juggle.
	local body = Shape.ball(Vector3.new(2.6, 2.4, 2.4), 2):Paint(PLUM):Move(0, 0.75, 0)
	for index = 0, 5 do
		local a = (index + 0.5) / 6 * TAU
		local x, z = math.sin(a), math.cos(a)
		body:Add(Shape.tube({
			{ x * 0.7, 0.4, z * 0.7 },
			{ x * 1.5, -0.4, z * 1.5 },
			{ x * 1.9, -1.15, z * 1.9 },
			{ x * 2.5, -0.95, z * 2.5 },
		}, function(share)
			return 0.46 - 0.24 * share
		end, { sides = 6, smooth = 1, cap = "round", colour = PLUM }))
	end
	-- A waistcoat for the evening, two buttons.
	body:Split(function(x, y, z)
		return if z > 0 and y > 0.1 then 0.42 * (y + 0.35) - math.abs(x) else -1
	end, CREAM)
	body:Add(Shape.ball(Vector3.new(0.28, 0.28, 0.16), 1):Paint(SEA), 0, 1.0, 1.19)
	body:Add(Shape.ball(Vector3.new(0.28, 0.28, 0.16), 1):Paint(SEA), 0, 0.5, 1.2)
	return dress(make, body, 3.4, 0.09)
end

kit["jelly/folk_octavio_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(3.1, 3.5, 3.0), 3):Paint(PLUM):Move(0, 1.85, -0.05)
	for _, dot in { { -1.0, 2.75, 0.65 }, { 0.95, 3.0, 0.5 }, { 1.4, 1.9, -0.1 }, { -1.42, 1.7, -0.2 } } do
		head:Split(function(x, y, z)
			return 0.3 - math.sqrt((x - dot[1]) ^ 2 + (y - dot[2]) ^ 2 + (z - dot[3]) ^ 2)
		end, PALE)
	end
	-- His mouth is a small round "o": he counts while he throws.
	head:Add(Shape.ball(Vector3.new(0.6, 0.5, 0.4), 1):Paint(PALE), 0, 0.88, 1.28)
	head:Add(Shape.ball(Vector3.new(0.26, 0.24, 0.16), 1):Paint(NIGHT), 0, 0.88, 1.47)
	local fez = Shape.lathe(
		{ { 0, 1.05 }, { 0.6, 1.0 }, { 0.85, 0 }, { 0, 0 } },
		{ sides = 12, smooth = 0, colour = RED }
	)
	fez:Add(
		Shape.tube(
			{ { 0, 1.05, 0 }, { 0.55, 1.15, 0.1 }, { 0.95, 0.55, 0.15 } },
			0.06,
			{ sides = 5, smooth = 1, colour = CREAM }
		)
	)
	fez:Add(Shape.ball(Vector3.new(0.26, 0.42, 0.26), 1):Paint(CREAM), 0.97, 0.36, 0.15)
	head:Add(fez:Turn(-6, 0, -12), 0.35, 3.38, -0.05)
	return face(make, head, 3.4, 0.09, {
		y = 1.72,
		size = 0.74,
		apart = 0.92,
		sides = 10,
		iris = 0x1F8F8A,
		angle = 0,
		lid = 0.16,
		brow = 6,
		hair = 0x7E3FA8,
		thick = 0.13,
		mouth = false,
		cheeks = 0xFF9ACB,
		skin = PLUM,
	})
end

kit["jelly/folk_octavio_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube(
		{ { 0, 0.05, 0 }, { 0.25, -0.9, 0.05 }, { -0.05, -1.7, 0.2 }, { 0.2, -2.25, 0.45 } },
		function(share)
			return 0.42 - 0.18 * share
		end,
		{ sides = 7, smooth = 2, cap = "round", colour = PLUM }
	)
	for index = 0, 2 do
		arm:Add(
			Shape.ball(Vector3.new(0.24, 0.24, 0.16), 1):Paint(PALE),
			0.12 - index * 0.06,
			-0.85 - index * 0.5,
			0.36 + index * 0.05
		)
	end
	return dress(make, arm, 2, 0.075)
end

kit["jelly/folk_octavio_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.7, 0 }, { 0, 0.15, 0.05 }, { 0, -0.1, 0.7 } }, function(share)
		return 0.4 - 0.12 * share
	end, { sides = 6, smooth = 1, cap = "round", colour = PLUM })
	return dress(make, foot, 1.4, 0.07)
end

-- ─── What they give away ─────────────────────────────────────────────────────────────
kit["jelly/prize_ring"] = function(make)
	local Shape = make.Shape
	local all = ring(Shape, 3, 1.05, RED, CREAM):Move(0, 1.0, 0)
	-- The head of a duck who has seen the sea.
	all:Add(
		Shape.tube(
			{ { 0, 1.2, 2.9 }, { 0, 3.2, 3.5 }, { 0, 4.3, 3.3 } },
			0.75,
			{ sides = 8, smooth = 1, colour = 0xFFC233 }
		)
	)
	all:Add(Shape.ball(2.0, 2):Paint(0xFFC233), 0, 4.9, 3.4)
	all:Add(Shape.ball(Vector3.new(1.0, 0.4, 1.0), 1):Paint(0xFF8A3C), 0, 4.65, 4.45)
	for side = -1, 1, 2 do
		all:Add(Shape.ball(Vector3.new(0.24, 0.36, 0.24), 1):Paint(NIGHT), side * 0.62, 5.2, 4.1)
	end
	return dress(make, all, 4, 0.09)
end

kit["jelly/prize_pudding"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe(
		{ { 0, 4 }, { 1.9, 3.9 }, { 2.2, 3.5 }, { 3.0, 0.6 }, { 2.9, 0.3 }, { 0, 0.3 } },
		{
			sides = 18,
			smooth = 1,
			colour = EGG,
		}
	)
	all:Add(Shape.lathe({ { 0, 0.4 }, { 3.2, 0.35 }, { 4, 0.7 }, { 4.05, 0.5 }, { 2.6, 0 }, { 0, 0 } }, {
		sides = 20,
		smooth = 1,
		colour = 0x7FD6F2,
	}))
	all:Add(
		Shape.lathe({ { 0, 0.4 }, { 1.7, 0.3 }, { 2.35, -0.1 }, { 2.1, -0.25 }, { 0, -0.2 } }, {
			sides = 16,
			smooth = 1,
			colour = SAUCE,
		}),
		0,
		3.9,
		0
	)
	drips(all, Shape, 2.35, 3.6, SAUCE, { 1.2, 2.1, 1.5, 2.6, 1.3, 2.2, 1.0 })
	all:Add(Shape.ball(1.3, 2):Paint(CHERRY), 0, 4.85, 0)
	return dress(make, all, 4, 0.09)
end

kit["jelly/prize_balls"] = function(make)
	local Shape = make.Shape
	local all = Shape.lathe(
		{ { 0, 1.1 }, { 1.7, 0.9 }, { 2.1, 0 }, { 0, 0 } },
		{ sides = 14, smooth = 1, colour = PLUM }
	)
	-- Three balls on one bent wire: from a few steps away they fly.
	all:Add(Shape.tube({
		{ -1.4, 0.8, 0 },
		{ -2.3, 3.6, 0 },
		{ -1.2, 6.2, 0 },
		{ 1.2, 6.2, 0 },
		{ 2.3, 3.6, 0 },
		{ 1.4, 0.8, 0 },
	}, 0.1, { sides = 5, smooth = 2, colour = PALE }))
	for index, ball in { { -2.25, 3.4, 1.9, SEA }, { 0, 6.6, 2.6, 0xFFC233 }, { 2.25, 3.4, 1.4, RED } } do
		local one = Shape.ball(ball[3], 2):Paint(ball[4])
		one:Split(function(_, y)
			return 0.12 * ball[3] - math.abs(y)
		end, CREAM)
		all:Add(one:Turn(0, 0, 25 * index), ball[1], ball[2], 0)
	end
	return dress(make, all, 4, 0.09)
end

return kit
