--[[
	Together, the things: the alarm clock of the Great Launch, the flower that throws a player onto the course of the
	week, the sticker board and its stickers, the glove of a high five. Fronts are +z.

	The clock sleeps for a quarter of an hour and is awake for the last twenty seconds: the same body twice.
]]

local CREAM, WOOD, GOLD, RED, INK = 0xFFF6DC, 0xD9954F, 0xFFD23F, 0xFF5A5F, 0x2A2140
local BLUE, PINK, GREEN, WHITE = 0x4FC3FF, 0xFF8FC6, 0x6CDD4C, 0xFFFFFF

local recipes: { [string]: any } = {}

-- Foot on the ground, middle of the face at y = 11, 1.9 before the middle of the body.
local function clock(awake: boolean)
	return function(make: any): any
		local Shape = make.Shape
		local function face(size: number, thick: number, colour: number, sides: number): any
			return Shape.slab(Shape.Outline.circle(size, sides), thick, { puff = 0.18, colour = colour })
		end
		local body = face(6.2, 3, RED, 16):Move(0, 11, 0)
		body:Add(face(5.2, 0.7, CREAM, 16), 0, 11, 1.5)
		for index = 0, 11 do
			local a = index / 12 * 2 * math.pi
			local big = index % 3 == 0
			local mark = Shape.box(Vector3.new(if big then 0.75 else 0.4, if big then 1.1 else 0.6, 0.3), {
				colour = if big then RED else WOOD,
			})
			body:Add(mark:Turn(0, 0, -math.deg(a)):Minor(), math.sin(a) * 4.3, 11 + math.cos(a) * 4.3, 1.95)
		end
		for _, side in { -1, 1 } do
			-- Bells for ears, legs with boots.
			local bell = Shape.lathe(
				{ { 0, 1.7 }, { 1.5, 1.2 }, { 2.2, 0 }, { 2.4, -0.3 }, { 0, -0.2 } },
				{ sides = 9, smooth = 1, colour = GOLD }
			)
			body:Add(bell:Turn(0, 0, side * -34), side * 4, 16.6, 0)
			body:Add(
				Shape.tube(
					{ { side * 2.6, 6.2, 0 }, { side * 3.3, 3.4, 0.2 }, { side * 3.4, 1, 0 } },
					0.7,
					{ sides = 5, smooth = 1, colour = INK }
				)
			)
			body:Add(Shape.ball(Vector3.new(2.7, 1.9, 3.6), 2, 2.4):Paint(BLUE), side * 3.6, 0.85, 0.6)
			if awake then
				body:Add(Shape.ball(Vector3.new(1.9, 2.3, 0.5), 2):Paint(WHITE), side * 1.6, 12.4, 1.95)
				body:Add(
					Shape.ball(Vector3.new(0.95, 1.25, 0.4), 2):Paint(INK):Minor(),
					side * 1.45,
					12.3,
					2.2
				)
			else
				body:Add(Shape.tube({
					{ side * 1.6 - 0.95, 12.6, 2.1 },
					{ side * 1.6, 11.9, 2.2 },
					{ side * 1.6 + 0.95, 12.6, 2.1 },
				}, 0.2, { sides = 5, smooth = 3, cap = "round", colour = INK }):Minor())
			end
			body:Add(Shape.ball(Vector3.new(1.5, 0.9, 0.3), 2):Paint(PINK):Minor(), side * 2.9, 10.2, 1.95)
		end
		body:Add(Shape.box(Vector3.new(1, 1.4, 1), { colour = GOLD }), 0, 17.6, 0)
		if awake then
			body:Add(Shape.ball(Vector3.new(1.7, 1.5, 0.4), 2):Paint(INK):Minor(), 0, 8.4, 1.95)
		else
			body:Add(Shape.ball(Vector3.new(0.9, 0.7, 0.4), 2):Paint(INK):Minor(), 0, 8.6, 1.95)
		end
		return make.Craft.toon(body, { unit = 8, strokes = 2, seed = 4 })
	end
end

recipes["toon/great_clock"] = { landmark = true, make = clock(false) }
recipes["toon/great_clock_awake"] = { landmark = true, make = clock(true) }

-- Its nose is where it turns; it points to +y.
recipes["toon/great_hand"] = function(make)
	local Shape = make.Shape
	local hand = Shape.slab(
		Shape.Outline.smooth({
			{ -0.32, 0 },
			{ 0.32, 0 },
			{ 0.26, 2.7 },
			{ 0.8, 2.6 },
			{ 0, 4 },
			{ -0.8, 2.6 },
			{ -0.26, 2.7 },
		}, 1),
		0.3,
		{ puff = 0.1, colour = INK }
	)
	hand:Add(Shape.ball(Vector3.new(1.4, 1.4, 1), 2):Paint(RED), 0, 0, 0.15)
	return make.Craft.toon(hand, { unit = 3, strokes = 0, seed = 2, line = 0.08 })
end

-- Springy: petals around a cushion with a face that looks up at whoever stands on it. Its top is at y = 2.6.
recipes["toon/course_flower"] = {
	landmark = true,
	make = function(make)
		local Shape = make.Shape
		local flower = Shape.lathe(
			{ { 1.6, 0 }, { 1, 0.7 }, { 1.7, 1.2 }, { 0, 1.2 } },
			{ sides = 10, smooth = 2, colour = GREEN }
		)
		for index = 1, 8 do
			local petal = Shape.ball(Vector3.new(4.4, 1, 3.4), 2, 2.2)
				:Paint(if index % 2 == 0 then PINK else CREAM)
			petal:Move(4.4, 0, 0):Turn(0, 0, 14)
			flower:Add(petal:Turn(0, index * 45, 0), 0, 1.1, 0)
		end
		flower:Add(Shape.ball(Vector3.new(7.2, 2.2, 7.2), 3, 2.4):Paint(GOLD), 0, 1.55, 0)
		for _, side in { -1, 1 } do
			flower:Add(Shape.ball(Vector3.new(0.9, 0.3, 1.2), 2):Paint(INK):Minor(), side * 1.2, 2.62, -0.7)
			flower:Add(Shape.ball(Vector3.new(1.1, 0.24, 0.7), 2):Paint(RED):Minor(), side * 2.1, 2.5, 0.4)
		end
		flower:Add(
			Shape.tube(
				{ { -1, 2.62, 0.7 }, { 0, 2.66, 1.35 }, { 1, 2.62, 0.7 } },
				0.17,
				{ sides = 5, smooth = 3, cap = "round", colour = INK }
			):Minor()
		)
		for index = 1, 2 do
			local leaf = Shape.slab(Shape.Outline.leaf(4.6, 2.2, 6), 0.3, { puff = 0.2, colour = GREEN })
			leaf:Turn(-78, 0, 0):Move(0, 0, -3)
			flower:Add(leaf:Turn(0, if index == 1 then 70 else -100, 0), 0, 0.35, 0)
		end
		return make.Craft.toon(flower, { unit = 5, strokes = 2, seed = 6 })
	end,
}

-- Stands at a ranch's gate. Its board is 6.4 x 4.2 around y = 4.4, its face at z = 0.32.
recipes["toon/sticker_board"] = function(make)
	local Shape = make.Shape
	local board = Shape.box(Vector3.new(7.4, 5.1, 0.5), { round = 0.24, steps = 1, cells = 1, colour = WOOD })
		:Move(0, 4.4, 0)
	board:Add(Shape.box(Vector3.new(6.4, 4.2, 0.4), { colour = CREAM }), 0, 4.4, 0.14)
	for _, side in { -1, 1 } do
		board:Add(
			Shape.tube(
				{ { side * 2.9, 2.2, -0.2 }, { side * 3.2, 0, -0.4 } },
				0.42,
				{ sides = 5, colour = WOOD }
			)
		)
	end
	-- A little roof, a little crooked.
	board:Add(
		Shape.box(Vector3.new(8.6, 0.6, 1.9), { round = 0.24, steps = 1, cells = 3, colour = RED })
			:Bend(-16)
			:Turn(0, 0, 2.5),
		0,
		7.3,
		0.1
	)
	return make.Craft.toon(board, { unit = 6, line = 0.1, strokes = 2, seed = 9 })
end

-- ─── Stickers: 1.3 studs, thick and glossy, a white edge like everything that is stuck on ───────────────

local function sticker(outline: (any) -> any, colour: number, seed: number, more: ((any, any) -> ())?)
	return function(make: any): any
		local Shape = make.Shape
		local line = outline(Shape.Outline)
		local out = Shape.slab(line, 0.2, { puff = 0.35, colour = colour }):Move(0, 0, 0.08)
		if more then
			more(Shape, out)
		end
		out:Add(Shape.slab(line, 0.1, { colour = WHITE }):Scale(1.22, 1.22, 1))
		return make.Craft.toon(out, { unit = 1.3, strokes = 0, line = 0.045, seed = seed })
	end
end

local stickers = {
	star = sticker(function(Outline)
		return Outline.star(5, 0.66, 0.36, 0.3)
	end, GOLD, 1),
	heart = sticker(function(Outline)
		return Outline.heart(0.95, 10)
	end, RED, 2),
	paw = sticker(
		function(Outline)
			return Outline.circle(0.62, 12)
		end,
		0x8D6BFF,
		3,
		function(Shape, out)
			for _, at in { { 0, -0.14, 0.4 }, { -0.29, 0.13, 0.17 }, { 0, 0.27, 0.17 }, { 0.29, 0.13, 0.17 } } do
				out:Add(
					Shape.ball(Vector3.new(at[3], at[3] * 0.85, 0.14), 2):Paint(WHITE):Minor(),
					at[1],
					at[2],
					0.5
				)
			end
		end
	),
	crown = sticker(function()
		return {
			{ -0.55, -0.42 },
			{ 0.55, -0.42 },
			{ 0.66, 0.4 },
			{ 0.28, 0.02 },
			{ 0, 0.55 },
			{ -0.28, 0.02 },
			{ -0.66, 0.4 },
		}
	end, 0xFFB020, 4),
	moon = sticker(function(Outline)
		return Outline.crescent(0.72, 0.34, 10)
	end, 0xFFE58A, 5),
	cloud = sticker(function(Outline)
		return Outline.cloud(1.4, 0.85, 4, 1)
	end, 0x8FDBFF, 6),
	leaf = sticker(function(Outline)
		return Outline.leaf(1.35, 0.8, 7)
	end, GREEN, 7),
	egg = sticker(
		function()
			local line = {}
			for index = 0, 13 do
				local a = index / 14 * 2 * math.pi
				local up = math.sin(a)
				line[index + 1] =
					{ math.cos(a) * 0.5 * (1 - 0.16 * up), up * (if up > 0 then 0.72 else 0.56) }
			end
			return line
		end,
		PINK,
		8,
		function(Shape, out)
			for _, at in { { -0.16, 0.2, 0.2 }, { 0.2, -0.02, 0.24 }, { -0.12, -0.26, 0.17 } } do
				out:Add(
					Shape.ball(Vector3.new(at[3], at[3], 0.14), 2):Paint(CREAM):Minor(),
					at[1],
					at[2],
					0.34
				)
			end
		end
	),
}
for name, recipe in stickers do
	recipes["toon/sticker_" .. name] = recipe
end

-- A right hand, open, 3 studs tall, seen from its palm.
recipes["toon/five_glove"] = function(make)
	local Shape = make.Shape
	local glove = Shape.ball(Vector3.new(1.9, 1.8, 1), 3, 2.4):Paint(WHITE):Move(0, 1.25, 0)
	for index = -1, 1 do
		glove:Add(
			Shape.tube(
				{ { index * 0.52, 1.6, 0 }, { index * 0.78, 2.95 - 0.2 * index * index, 0 } },
				0.33,
				{ sides = 7, cap = "round", colour = WHITE }
			)
		)
	end
	glove:Add(
		Shape.tube(
			{ { 0.6, 0.95, 0 }, { 1.35, 1.4, 0.1 }, { 1.5, 1.95, 0.12 } },
			0.3,
			{ sides = 7, smooth = 1, cap = "round", colour = WHITE }
		)
	)
	glove:Add(
		Shape.lathe(
			{ { 0, 0 }, { 0.8, 0 }, { 0.95, 0.3 }, { 0.75, 0.6 }, { 0, 0.6 } },
			{ sides = 9, colour = RED }
		)
	)
	return make.Craft.toon(glove, { unit = 2.2, strokes = 0, line = 0.09, seed = 3 })
end

return recipes
