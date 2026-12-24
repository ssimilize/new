-- The toys that live here: a teddy, a tin robot, a rubber duck, a mouse who flies a paper plane. All stand on 0 and face +z. An arm
-- that has something to do is a thing of its own, its shoulder at 0, along +y.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi
local FUR = 0xE9A45C

-- 15 tall, sits. One eye is a button, and he has been loved so much that he needed a patch.
local function teddy(make)
	local Shape = make.Shape
	local field = Skin.field(
		{ { 0, 10.2, 0, 4 }, { 0, 9.1, 2.4, 2.2 }, { -1.4, 8.9, 1, 2.4 }, { 1.4, 8.9, 1, 2.4 } },
		0.5
	)
	local head = Skin.make(Shape, field, { detail = 6, centre = { 0, 9.9, 0.3 }, reach = 9, colour = FUR })
	head:Split(function(x, y, z)
		return 1.75 - math.sqrt(x * x + (y - 8.8) ^ 2 + (z - 4) ^ 2 * 0.3)
	end, function()
		return Wood.PALE
	end)
	Skin.smooth(head, field, 0.2)
	local body = Shape.ball(Vector3.new(7.4, 7.6, 6.4), 5):Paint(FUR):Move(0, 3.8, 0)
	body:Split(function(x, y, z)
		return math.min(z - 0.5, 2.5 - math.sqrt(x * x + (y - 3.7) ^ 2))
	end, function()
		return Wood.PALE
	end)
	for side = -1, 1, 2 do
		local ear = Shape.ball(Vector3.new(2.9, 2.9, 1.5), 4):Paint(FUR)
		ear:Add(Wood.disc(Shape, 1.7, 1.7, 0xFFB79A, 12), 0, 0, 0.78)
		head:Add(ear, side * 3.1, 13.2, 0)
		-- Legs stretched out, soles to the front.
		body:Add(
			Shape.tube(
				{ { side * 2, 1.7, 1 }, { side * 3, 1.5, 4.6 } },
				1.65,
				{ sides = 10, smooth = 1, colour = FUR }
			)
		)
		body:Add(Wood.disc(Shape, 2.3, 2.5, 0xFFB79A, 14), side * 3.25, 1.5, 6.22)
	end
	body:Add(
		Shape.tube(
			{ { -2.8, 6, 0.4 }, { -4.6, 4.6, 1.6 }, { -4, 3, 3.2 } },
			1.25,
			{ sides = 10, smooth = 2, colour = FUR }
		)
	)
	Wood.lit(head, { deep = 0.5 })
	Wood.lit(body, { deep = 0.55 })
	local more = Shape.new()
	Wood.on(head, Wood.eye(Shape, 1.7, { iris = 0x9A5A2A, points = 14 }), -1.65, 10.7, more, 0.08)
	local button = Wood.disc(Shape, 1.75, 1.75, 0x2F86D8, 16)
	button:Add(Wood.disc(Shape, 1.2, 1.2, 0x58A8F0, 14), 0, 0, 0.06)
	for k = 0, 3 do
		local a = (k + 0.5) / 4 * TAU
		button:Add(Wood.disc(Shape, 0.26, 0.26, Wood.INK, 6), math.cos(a) * 0.27, math.sin(a) * 0.27, 0.12)
	end
	Wood.on(head, button, 1.65, 10.7, more, 0.14)
	for side = -1, 1, 2 do
		Wood.on(head, Wood.disc(Shape, 1.2, 0.75, Wood.CHEEK, 10), side * 2.75, 9.4, more, 0.08)
	end
	Wood.on(head, Shape.ball(Vector3.new(1.3, 0.85, 0.7), 2):Paint(0x5A3324), 0, 9.7, more, 0.1)
	Wood.on(head, Wood.bowl(Shape, 1.3, 0.95, Wood.MOUTH, 10), 0, 8.75, more, 0.08)
	-- The patch, with stitches that are much too long.
	local patch = Wood.flat(Shape, Shape.Outline.rect(2.2, 2.2, 0.4, 1), Wood.TEAL)
	for k = -1, 1 do
		for _, q in
			{ { k * 0.65, 1.1, 0 }, { k * 0.65, -1.1, 0 }, { 1.1, k * 0.65, 90 }, { -1.1, k * 0.65, 90 } }
		do
			patch:Add(
				Wood.flat(Shape, Shape.Outline.rect(0.16, 0.62, 0, 1), Wood.CREAM)
					:Turn(0, 0, q[3])
					:Move(q[1], q[2], 0.06)
			)
		end
	end
	Wood.on(body, patch, 1.5, 4.6, more, 0.1)
	-- A bow.
	for side = -1, 1, 2 do
		more:Add(
			Wood.lit(
				Shape.slab(
					Shape.Outline.smooth(
						{ { 0, 0.4 }, { side * 2.2, 1.4 }, { side * 2.5, -1.2 }, { 0, -0.4 } },
						2
					),
					0.6,
					{ colour = Wood.RED }
				),
				{ deep = 0.4 }
			),
			0,
			6.7,
			3
		)
	end
	more:Add(Wood.lit(Shape.ball(1.1, 2):Paint(Wood.RED), { deep = 0.4 }), 0, 6.7, 3.2)
	return Wood.with(make, body:Add(head), more)
end

local function teddy_arm(make)
	local Shape = make.Shape
	local out = Shape.tube({ { 0, -0.6, 0 }, { 0, 2.4, 0.3 }, { 0, 4.6, 0 } }, function(t)
		return 1.15 + 0.3 * t
	end, { sides = 10, smooth = 2, colour = FUR })
	Wood.lit(out, { deep = 0.5 })
	out:Add(Wood.disc(Shape, 1.6, 1.7, 0xFFB79A, 12), 0, 4.6, 1.42)
	return Wood.with(make, out)
end

-- 15 tall. He is made of a tin that once had biscuits in it; the key in his back is larger than his hand.
local function robot(make)
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(Shape.box(Vector3.new(6.6, 6.2, 4.6), { round = 0.8, steps = 2, colour = Wood.TEAL }), 0, 5, 0)
	local head = Shape.box(Vector3.new(6.4, 4.8, 4.8), { round = 1.3, steps = 2, colour = Wood.TIN })
		:Move(0, 10.9, 0)
	out:Add(
		Shape.lathe(
			{ { 1.3, 0 }, { 1.5, 0.3 }, { 1.2, 0.6 }, { 1.3, 1 }, { 0, 1 } },
			{ sides = 12, colour = Wood.YELLOW }
		),
		0,
		7.9,
		0
	)
	for side = -1, 1, 2 do
		out:Add(
			Shape.box(Vector3.new(2.3, 1.7, 3.6), { round = 0.4, colour = Wood.RED }),
			side * 1.75,
			0.85,
			0.4
		)
		out:Add(
			Shape.lathe({ { 0, 0 }, { 0.75, 0 }, { 0.75, 1 }, { 0, 1 } }, { sides = 10, colour = Wood.TIN }),
			side * 1.75,
			1.4,
			0
		)
		-- Ears like two bolts.
		out:Add(
			Shape.lathe(
				{ { 0, 0 }, { 1, 0 }, { 1, 0.7, true }, { 0.5, 0.8 }, { 0.5, 1.3 }, { 0, 1.3 } },
				{ sides = 10, colour = Wood.RED }
			):Turn(0, 0, -side * 90),
			side * 3.1,
			10.9,
			0
		)
	end
	-- The left arm hangs, a hose with a claw.
	out:Add(
		Shape.tube(
			{ { -3.2, 7, 0 }, { -4.8, 5.6, 0.6 }, { -4.7, 3.6, 1.2 } },
			0.65,
			{ sides = 8, smooth = 2, colour = Wood.TIN }
		)
	)
	out:Add(Shape.ball(1.9, 3):Paint(Wood.RED), -4.7, 3, 1.4)
	out:Add(Shape.tube({ { 0, 13.2, 0 }, { 0, 14.8, 0 } }, 0.2, { sides = 6, colour = Wood.INK }))
	Wood.lit(out, { deep = 0.55 })
	Wood.lit(head, { deep = 0.45 })
	local more = Shape.new()
	more:Add(Wood.lit(Shape.ball(1.4, 3):Paint(Wood.YELLOW), { deep = 0.3 }), 0, 15.2, 0)
	Wood.face(Shape, head, more, {
		size = 1.7,
		apart = 1.5,
		y = 11.2,
		iris = 0xFFB02E,
		mouth = "smile",
		wide = 1.5,
		low = 1.6,
		points = 14,
	})
	-- A window with a small heart that is the wrong way up, and two dials.
	local window = Wood.flat(Shape, Shape.Outline.rect(4.2, 3, 0.7, 2), Wood.CREAM)
	window:Add(Wood.flat(Shape, Shape.Outline.heart(1.6, 14), Wood.RED):Turn(0, 0, 180), -0.9, 0.1, 0.08)
	for k = 0, 2 do
		window:Add(
			Wood.disc(Shape, 0.7, 0.7, ({ Wood.YELLOW, Wood.BLUE, Wood.GREEN })[k + 1], 10),
			1.1,
			0.95 - k * 0.95,
			0.08
		)
	end
	more:Add(window, 0, 5.2, 2.36)
	more:Add(Wood.key(Shape, 3):Turn(0, 180, 0), 0, 5.6, -2.2)
	return Wood.with(make, out:Add(head), more)
end

local function robot_arm(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -0.4 },
		{ 0.75, -0.3 },
		{ 0.6, 0.4 },
		{ 0.78, 1 },
		{ 0.6, 1.6 },
		{ 0.78, 2.2 },
		{ 0.6, 2.8 },
		{ 0.75, 3.4 },
		{ 0, 3.6 },
	}, { sides = 9, smooth = 1, colour = Wood.TIN })
	out:Add(Shape.ball(2, 3):Paint(Wood.RED), 0, 4.2, 0)
	-- One finger, for whatever needs one.
	out:Add(
		Shape.tube({ { 0, 4.6, 0.2 }, { 0, 6.4, 0.3 } }, 0.42, { sides = 8, smooth = 1, colour = Wood.RED })
	)
	return Wood.with(make, Wood.lit(out, { deep = 0.45 }))
end

-- 13 tall. She sits between the drums of the floor and looks down at whoever comes from below.
local function duck(make)
	local Shape = make.Shape
	local field = Skin.field({
		{ 0, 3.8, -0.6, 4 },
		{ 0, 3.6, -3, 3, 0, 6.2, -6.2, 0.8 },
		{ -1.8, 3.2, 0, 3.4 },
		{ 1.8, 3.2, 0, 3.4 },
	}, 0.7)
	local out =
		Skin.make(Shape, field, { detail = 5, centre = { 0, 3.6, -0.8 }, reach = 11, colour = Wood.YELLOW })
	Wood.lit(out, { deep = 0.5 })
	local head = Shape.ball(Vector3.new(6.4, 6.2, 6.2), 5):Paint(Wood.YELLOW):Move(0, 9.4, 1.6)
	Wood.lit(head, { deep = 0.4 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		more:Add(
			Wood.lit(Shape.ball(Vector3.new(1.4, 3, 4.4), 4):Paint(0xFFBE2A), { deep = 0.5 })
				:Turn(-14, side * 12, 0),
			side * 4.7,
			4,
			-0.6
		)
	end
	Wood.face(
		Shape,
		head,
		more,
		{ size = 1.8, apart = 1.55, y = 10.1, iris = 0x2A9A8E, mouth = false, points = 14, cheek = 0xFF9A5A }
	)
	-- The bill, a little open.
	more:Add(
		Wood.lit(Shape.ball(Vector3.new(3.4, 0.95, 2.8), 4):Paint(Wood.ORANGE), { deep = 0.35 })
			:Turn(-12, 0, 0),
		0,
		8.75,
		4.9
	)
	more:Add(
		Wood.lit(Shape.ball(Vector3.new(2.6, 0.8, 2.2), 3):Paint(0xE8662A), { deep = 0.35 }):Turn(16, 0, 0),
		0,
		7.95,
		4.6
	)
	-- A curl on her head.
	more:Add(Wood.lit(
		Shape.tube({ { 0, 12.2, 1.4 }, { 0, 13.6, 1 }, { 0, 13.7, 2.4 } }, function(t)
			return 0.6 - 0.35 * t
		end, { sides = 7, smooth = 2, colour = Wood.YELLOW }),
		{ deep = 0.3 }
	))
	return Wood.with(make, out:Add(head), more)
end

-- A paper plane, 16 long, its nose to +z, squared paper; a mouse looks out of the fold.
local function plane(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function sheet(list: { any }, colour: number, back: number)
		local corners = {}
		for i, p in list do
			corners[i] = out:Vertex(p[1], p[2], p[3])
		end
		for i = 2, #corners - 1 do
			out:Triangle(corners[1], corners[i], corners[i + 1], colour, 0.99, 0)
			out:Triangle(corners[1], corners[i + 1], corners[i], back, 0.99, 0)
		end
	end
	for side = -1, 1, 2 do
		-- Wing, the fold that lies on it, keel.
		sheet({ { 0, 0, 9 }, { side * 0.5, 0.5, -7 }, { side * 7.6, 1.6, -7 } }, 0xFFFBF0, 0xCFE4EC)
		sheet({ { 0, 0.06, 9 }, { side * 0.5, 0.6, -7 }, { side * 3, 1, -7 } }, 0xFF7A66, 0xFF7A66)
		sheet({ { 0, 0, 9 }, { side * 0.5, 0.5, -7 }, { 0, -3, -7 } }, 0xDCEBF0, 0xDCEBF0)
	end
	local more = Shape.new()
	local head = Shape.ball(Vector3.new(3.6, 3.3, 3.2), 5):Paint(0xBFC7D8):Move(0, 2.7, -1.6)
	Wood.lit(head, { deep = 0.45 })
	more:Add(
		Wood.lit(Shape.ball(Vector3.new(2.7, 2.6, 2.4), 3):Paint(Wood.RED), { deep = 0.45 }),
		0,
		0.7,
		-1.9
	)
	for side = -1, 1, 2 do
		local ear = Wood.lit(Shape.ball(Vector3.new(2.4, 2.4, 0.7), 3):Paint(0xBFC7D8), { deep = 0.35 })
		ear:Add(Wood.disc(Shape, 1.5, 1.5, 0xFFA8B0, 10), 0, 0, 0.38)
		more:Add(ear, side * 1.8, 4.5, -1.9)
	end
	Wood.face(Shape, head, more, {
		size = 0.95,
		apart = 0.8,
		y = 2.95,
		iris = 0x3A6AC0,
		mouth = "cat",
		wide = 0.7,
		low = 0.85,
		points = 12,
	})
	Wood.on(head, Shape.ball(0.5, 2):Paint(0xF2647E), 0, 2.5, more, 0.1)
	-- Her scarf flies behind her.
	more:Add(
		Shape.tube(
			{ { 0, 1.7, -2.4 }, { 0.5, 2.1, -4.6 }, { -0.4, 1.8, -7 } },
			0.42,
			{ sides = 6, smooth = 2, flat = 0.4, colour = Wood.YELLOW }
		)
	)
	return Wood.with(make, out:Calm(0.6), more:Add(head))
end

-- A glider of exercise paper for somebody large: ruled lines, folds that catch the light, wing tips turned up. White: whoever puts it
-- there gives it a colour. Nose +z, 16 long, 13 wide.
local function glider(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function leaf(side: number, list: { any }, top: number, under: number)
		local corners = {}
		for i, p in list do
			corners[i] = out:Vertex(side * p[1], p[2], p[3])
		end
		for i = 2, #corners - 1 do
			local a, b, c = corners[1], corners[i], corners[i + 1]
			if side > 0 then
				b, c = c, b
			end
			out:Triangle(a, b, c, top, 0.99, 0)
			out:Triangle(a, c, b, under, 0.99, 0)
		end
	end
	for side = -1, 1, 2 do
		local far = side < 0 -- the wing that turns from the lamp is a shade deeper
		leaf(
			side,
			{ { 0, 0.4, 9 }, { 0.35, 0.5, -7 }, { 5.9, 1.5, -7 }, { 5.2, 1.3, -4 } },
			if far then 0xEEE8E4 else 0xFFFFFF,
			0xC9C2D6
		)
		leaf(
			side,
			{ { 5.2, 1.3, -4 }, { 5.9, 1.5, -7 }, { 6.6, 3.9, -7.6 } },
			if far then 0xD2CCD6 else 0xE4DEE6,
			0xF4EEEE
		)
		-- The double fold along the spine, and a red margin.
		leaf(
			side,
			{ { 0, 0.62, 8.4 }, { 0.3, 0.9, -7 }, { 2.3, 1.2, -7 } },
			if far then 0xDCD5DC else 0xF2ECEE,
			0xC9C2D6
		)
		leaf(side, { { 0.2, 0.72, 6.4 }, { 2.3, 1.26, -7 }, { 2.65, 1.3, -7 } }, 0xF0505A, 0xF0505A)
		for i = 0, 3 do
			local z = 0.6 - i * 2
			local wide = 0.33 * (9 - z)
			leaf(side, {
				{ 0.21 * (9 - z), 1.1 + i * 0.1, z },
				{ wide, 1.22 + i * 0.1, z },
				{ wide, 1.22 + i * 0.1, z - 0.34 },
				{ 0.21 * (9 - z), 1.1 + i * 0.1, z - 0.34 },
			}, 0x7FA8E8, 0x7FA8E8)
		end
		leaf(side, { { 0, 0.4, 9 }, { 0.35, 0.5, -7 }, { 0, -3.2, -7 } }, 0xDAD3DE, 0xB9B1CC)
	end
	-- What it is without its real form: a flat board.
	out:Add(Shape.box(Vector3.new(6, 0.3, 10)):Paint(0xF4EEEE), 0, 0.1, -2)
	return Wood.with(make, out:Calm(0.75))
end

-- What a cat says while she sleeps.
local function zed(make)
	local Shape = make.Shape
	local out = Shape.slab({
		{ -4, 5 },
		{ 4, 5 },
		{ 4, 2.6 },
		{ -0.6, -2.6 },
		{ 4, -2.6 },
		{ 4, -5 },
		{ -4, -5 },
		{ -4, -2.6 },
		{ 0.6, 2.6 },
		{ -4, 2.6 },
	}, 1.6, { colour = 0xFFF6DC })
	return Wood.with(make, Wood.lit(out, { deep = 0.35 }))
end

return Far.Recipes({
	["toys/glider"] = glider,
	["toys/zed"] = zed,
	["toys/teddy"] = { landmark = true, make = teddy },
	["toys/teddy_arm"] = teddy_arm,
	["toys/robot"] = { landmark = true, make = robot },
	["toys/robot_arm"] = robot_arm,
	["toys/duck"] = duck,
	["toys/plane"] = plane,
}, { "toys/duck" })
