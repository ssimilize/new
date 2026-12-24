-- The four machines (calm and laughing), the Baron's cart: from the game's own shapes, camera as for the toys. make/gear.json has the same rows.
local RED, BLUE, GREEN, GOLD, CREAM, NIGHT, STEEL, PINK =
	0xFF4D5E, 0x3FA4FF, 0x2FC596, 0xFFC52E, 0xFFF6E0, 0x33204A, 0xCFE4F5, 0xFF7FB0

local function dress(make, shape, unit, line)
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = true, shade = 0.26 })
end
-- Eyes, brows and a mouth on a body: flat things that lie on its front.
local function face(Shape, body, into, y, apart, size, joy, iris)
	for _, side in { -1, 1 } do
		local x = side * apart
		local z = body:Front(x, y) or 0
		if joy then
			into:Add(
				Shape.tube(
					{
						{ -size * 0.6, -size * 0.25, 0 },
						{ 0, size * 0.5, 0.05 },
						{ size * 0.6, -size * 0.25, 0 },
					},
					size * 0.15,
					{ sides = 6, smooth = 3, colour = NIGHT }
				),
				x,
				y,
				z + 0.08
			)
		else
			into:Add(Shape.ball(Vector3.new(size * 1.3, size * 1.5, size * 0.4), 3):Paint(0xFFFFFF), x, y, z)
			into:Add(
				Shape.ball(Vector3.new(size * 0.72, size * 0.86, size * 0.3), 2):Paint(iris),
				x - side * size * 0.12,
				y - 0.05,
				z + size * 0.14
			)
			into:Add(
				Shape.ball(Vector3.new(size * 0.4, size * 0.5, size * 0.24), 2):Paint(NIGHT),
				x - side * size * 0.14,
				y - 0.05,
				z + size * 0.24
			)
			into:Add(
				Shape.tube(
					{ { -side * size * 0.55, -size * 0.15, 0 }, { side * size * 0.6, size * 0.3, 0 } },
					size * 0.17,
					{ sides = 6, cap = "round", colour = NIGHT }
				),
				x,
				y + size * 1.05,
				z + 0.1
			)
		end
	end
	local my = y - size * (if joy then 1.25 else 1.35)
	local mz = body:Front(0, my) or 0
	if joy then
		into:Add(Shape.ball(Vector3.new(size * 2.1, size * 1.35, size * 0.3), 3):Paint(0x8A1440), 0, my, mz)
		into:Add(
			Shape.ball(Vector3.new(size * 1.3, size * 0.6, size * 0.3), 2):Paint(PINK),
			0,
			my - size * 0.3,
			mz + size * 0.08
		)
	else
		into:Add(
			Shape.tube(
				{ { -size * 0.8, -size * 0.12, 0 }, { 0, size * 0.16, 0 }, { size * 0.8, -size * 0.12, 0 } },
				size * 0.13,
				{ sides = 6, smooth = 3, cap = "round", colour = NIGHT }
			),
			0,
			my,
			mz + 0.05
		)
	end
	return into
end
local function done(make, body, extra, unit, line)
	local pieces = dress(make, body, unit, line)
	pieces[1].shape:Add(extra)
	return pieces
end

local Make = {}
function Make.nose(make, joy) -- a fat can on two wheels; its hose is drawn by the page
	local Shape = make.Shape
	local body = Shape.lathe(
		{ { 0, 9.4 }, { 2.2, 9.1 }, { 4.4, 7.8 }, { 5.2, 5 }, { 5.0, 2 }, { 4.2, 0.6 }, { 0, 0.4 } },
		{ sides = 26, smooth = 1, colour = RED }
	)
	body:Split(function(_, y)
		return if y > 7.2 then 0.4 else -1
	end, CREAM)
	body:Split(function(_, y)
		return if y > 7.9 then 0.4 else -1
	end, GOLD)
	for _, side in { -1, 1 } do
		body:Add(Shape.ball(Vector3.new(1.5, 4.2, 4.2), 3):Paint(NIGHT), side * 5.1, 2, 0.4)
		body:Add(Shape.ball(Vector3.new(1.7, 1.8, 1.8), 2):Paint(GOLD), side * 5.3, 2, 0.4)
	end
	body:Add(
		Shape.tube(
			{ { -2, 9.2, 0 }, { -1.4, 10.8, 0 }, { 1.4, 10.8, 0 }, { 2, 9.2, 0 } },
			0.42,
			{ sides = 8, smooth = 2, colour = NIGHT }
		)
	)
	return done(make, body, face(Shape, body, Shape.new(), 5.4, 1.9, 1.5, joy, 0x35C6A0), 9, 0.22)
end
function Make.box(make, joy) -- a box, in it a box, in it a box
	local Shape = make.Shape
	local body = Shape.box(Vector3.new(10, 9, 8), { round = 0.8, steps = 2, colour = BLUE }):Move(0, 4.5, 0)
	local extra = Shape.new()
	local lift = if joy then 2.4 else 0
	for i, row in { { 7.4, 0xFF9D2E, 1 }, { 5, 0x8CE05A, 2 }, { 2.8, 0xFF7FB0, 3 } } do
		if joy then
			body:Add(
				Shape.box(Vector3.new(row[1], 1.9, row[1] * 0.8), { round = 0.3, steps = 1, colour = row[2] }),
				0,
				8.4 + i * 1.6,
				0
			)
			lift += 1.4
		end
	end
	body:Add(
		Shape.box(Vector3.new(11, 1.5, 9), { round = 0.5, steps = 2, colour = GOLD })
			:Turn(0, 0, if joy then 12 else 0),
		0,
		9.3 + lift,
		0
	)
	body:Add(Shape.ball(Vector3.new(1.6, 1.6, 1.6), 2):Paint(RED), if joy then -0.6 else 0, 10.4 + lift, 0)
	for _, side in { -1, 1 } do
		body:Add(Shape.box(Vector3.new(0.5, 7.6, 0.4), { colour = CREAM }), side * 4.1, 4.4, 3.95)
	end
	return done(make, body, face(Shape, body, extra, 5.2, 1.8, 1.5, joy, 0xFF8A1F), 9, 0.22)
end
function Make.wash(make, joy) -- a car wash that has learnt to walk: a gate with two woolly brushes
	local Shape = make.Shape
	local body = Shape.box(Vector3.new(12, 4.6, 5), { round = 1.3, steps = 2, colour = GREEN })
		:Move(0, 8.4, 0)
	for _, side in { -1, 1 } do
		body:Add(
			Shape.box(Vector3.new(1.6, 7, 3), { round = 0.5, steps = 1, colour = GREEN }),
			side * 6,
			3.6,
			-0.4
		)
		body:Add(Shape.ball(Vector3.new(2.6, 1.4, 4), 2):Paint(NIGHT), side * 6, 0.5, 0.3)
		for i = 0, 5 do
			body:Add(
				Shape.ball(Vector3.new(3.9 + 0.5 * (i % 2), 1.35, 3.9 + 0.5 * (i % 2)), 2)
					:Paint(({ 0xFF5A8F, GOLD, 0x59D0E8 })[i % 3 + 1]),
				side * (if joy then 3.6 + 0.5 * sin(i) else 3.7),
				1.1 + i * 1.05,
				0.6
			)
		end
	end
	for i = -2, 2 do
		body:Add(
			Shape.ball(Vector3.new(1.1, 1.1, 1.1), 1):Paint(if i % 2 == 0 then GOLD else CREAM),
			i * 2.3,
			11,
			0
		)
	end
	return done(make, body, face(Shape, body, Shape.new(), 8.7, 1.8, 1.25, joy, 0xE0476B), 9, 0.22)
end
function Make.stork(make, joy) -- a sack on four thin legs
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(9, 8, 8), 4):Paint(0xFF9D2E):Move(0, 9, 0)
	body:Split(function(x, y)
		return 7.4 - y + 0.3 * sin(x * 3)
	end, CREAM)
	for i, at in { { -3, 1.6 }, { 3, 1.6 }, { -2.4, -2 }, { 2.4, -2 } } do
		local kick = if joy and i % 2 == 0 then 1.8 else 0
		body:Add(
			Shape.tube(
				{
					{ at[1] * 0.7, 6, at[2] },
					{ at[1] * 1.35, 3.4 + kick * 0.5, at[2] + 0.7 },
					{ at[1] * 1.25, 0.4 + kick, at[2] },
				},
				0.42,
				{ sides = 7, smooth = 2, colour = RED }
			)
		)
		body:Add(Shape.ball(Vector3.new(1.9, 0.8, 2.6), 2):Paint(RED), at[1] * 1.25, 0.35 + kick, at[2] + 0.6)
	end
	for _, side in { -1, 1 } do
		body:Add(
			Shape.ball(Vector3.new(1.4, 4.4, 4.4), 2):Paint(CREAM):Turn(0, 0, side * (if joy then 50 else 16)),
			side * 4.6,
			9.2,
			-0.4
		)
	end
	body:Add(
		Shape.tube(
			{ { -0.8, 12.6, 0 }, { 0, 14.4, 0 }, { 1.1, 13.8, 0 } },
			0.34,
			{ sides = 6, smooth = 2, colour = NIGHT }
		)
	)
	body:Add(
		Shape.lathe(
			{ { 0, 5 }, { 0.5, 3.4 }, { 1.15, 0 }, { 0, -0.2 } },
			{ sides = 12, smooth = 1, colour = 0xFFE45E }
		)
			:Turn(112, 0, 0),
		0,
		8.6,
		3.4
	)
	return done(make, body, face(Shape, body, Shape.new(), 10.4, 1.7, 1.35, joy, 0x3FB4FF), 9, 0.22)
end
function Make.cart(make) -- a little cart with a drawbar: here they bring the light
	local Shape = make.Shape
	local body = Shape.box(Vector3.new(7, 2.4, 4.4), { round = 0.3, steps = 1, colour = 0xA35BD0 })
		:Move(0, 2.7, 0)
	for i = -3, 3 do
		body:Add(
			Shape.box(
				Vector3.new(0.7, 2.9, 0.3),
				{ round = 0.1, steps = 1, colour = if i % 2 == 0 then 0xC58AEC else 0x8A44B8 }
			),
			i * 1,
			2.9,
			2.25
		)
	end
	body:Add(Shape.ball(Vector3.new(6.2, 1.2, 3.6), 2):Paint(NIGHT), 0, 3.8, 0)
	for _, side in { -1, 1 } do
		body:Add(
			Shape.lathe(
				{ { 0, 0.35 }, { 1.4, 0.35 }, { 1.6, 0 }, { 1.4, -0.35 }, { 0, -0.35 } },
				{ sides = 16, colour = GOLD }
			):Turn(90, 0, 0),
			side * 2.1,
			1.6,
			2.6
		)
		body:Add(Shape.ball(Vector3.new(0.8, 0.8, 0.5), 2):Paint(RED), side * 2.1, 1.6, 3)
	end
	return dress(make, body, 5, 0.16)
end

return function(s)
	W.open(s)
	W.bare()
	for _, row in
		{
			{ "nose", false },
			{ "nose", true },
			{ "box", false },
			{ "box", true },
			{ "wash", false },
			{ "wash", true },
			{ "stork", false },
			{ "stork", true },
			{ "cart", false },
		}
	do
		local name = "toon/wn_" .. row[1] .. (if row[2] then "_joy" else "")
		W.recipe(name, function(make)
			return Make[row[1]](make, row[2])
		end)
		W.names = {}
		local thing = W.put(name, 0, 0, 0, if row[1] == "cart" then 14 else 8)
		W.ready()
		W.run(0.2)
		local wide, mid = if row[1] == "cart" then 11 else 21, if row[1] == "cart" then 2.4 else 6.4
		local far, tilt = wide / 2 / math.tan(rad(11)), rad(34)
		W.cam(V(0, mid + far * sin(tilt), far * cos(tilt)), V(0, mid, 0), 22)
		W.run(0.1)
		s:Shot(name)
		W.Kit:Drop(thing)
	end
end
