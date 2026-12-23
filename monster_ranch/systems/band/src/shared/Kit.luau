--[[
	Band, the things: a stage in front of a sunflower that sings along, the podium, the stick, three notes that hop out of
	whoever plays, and one thing to play for each of the eight places. Fronts are +z.
]]

local CREAM, WOOD, GOLD, RED, INK = 0xFFF6DC, 0xD9954F, 0xFFD23F, 0xFF5A5F, 0x2A2140
local BLUE, PINK, GREEN, WHITE, ORANGE = 0x4FC3FF, 0xFF8FC6, 0x6CDD4C, 0xFFFFFF, 0xFFA23F

local recipes: { [string]: any } = {}

local function disc(Shape: any, radius: number, tall: number, colour: number, sides: number): any
	return Shape.lathe(
		{ { 0, tall }, { radius * 0.97, tall, true }, { radius, tall * 0.8 }, { radius * 0.95, 0 } },
		{ sides = sides, smooth = 1, colour = colour }
	)
end

-- Two steps of wood, lamps along the edge, the podium in front. The upper step is 4.4 high, the lower 1.6.
recipes["toon/band_stage"] = {
	landmark = true,
	make = function(make)
		local Shape = make.Shape
		local stage = disc(Shape, 21, 1.6, WOOD, 28):Scale(1, 1, 0.68)
		stage:Add(disc(Shape, 20, 0.3, CREAM, 28):Scale(1, 1, 0.66), 0, 1.4, 0)
		stage:Add(disc(Shape, 13.4, 3, RED, 22):Scale(1, 1, 0.5), 0, 1.4, -4.6)
		stage:Add(disc(Shape, 12.6, 0.3, CREAM, 22):Scale(1, 1, 0.48), 0, 4.2, -4.6)
		for index = -5, 5 do
			local a = index * 0.235
			stage:Add(
				Shape.ball(Vector3.new(1.3, 1.3, 1.1), 2):Paint(if index % 2 == 0 then GOLD else PINK),
				math.sin(a) * 20.6,
				0.9,
				math.cos(a) * 14
			)
		end
		stage:Add(disc(Shape, 3.4, 1.5, BLUE, 12), 0, 0, 26)
		stage:Add(disc(Shape, 2.8, 0.25, CREAM, 12), 0, 1.35, 26)
		return make.Craft.toon(stage, { unit = 8, strokes = 2, seed = 3 })
	end,
}

-- The sunflower: petals like a rising sun, a face with closed eyes and an open mouth. Its foot is where it stands.
recipes["toon/band_flower"] = {
	landmark = true,
	make = function(make)
		local Shape = make.Shape
		local flower = Shape.ball(Vector3.new(16, 16, 4), 4):Paint(ORANGE):Move(0, 10.5, 0)
		for index = 0, 12 do
			local a = index / 13 * 2 * math.pi
			local petal = Shape.ball(Vector3.new(5.6, 11.5, 1.6), 2, 2.2)
				:Paint(if index % 2 == 0 then GOLD else 0xFFE58A)
			petal:Move(0, 11.6, if index % 2 == 0 then -0.9 else -1.6)
			flower:Add(petal:Turn(0, 0, math.deg(a)), 0, 10.5, 0)
		end
		for _, side in { -1, 1 } do
			flower:Add(Shape.tube({
				{ side * 3.4 - 1.7, 11.6, 2.1 },
				{ side * 3.4, 13.2, 2.2 },
				{ side * 3.4 + 1.7, 11.6, 2.1 },
			}, 0.42, { sides = 5, smooth = 3, cap = "round", colour = INK }):Minor())
			flower:Add(Shape.ball(Vector3.new(2.4, 1.5, 0.5), 2):Paint(PINK):Minor(), side * 5.1, 9.6, 1.8)
			local leaf = Shape.slab(Shape.Outline.leaf(12, 5.4, 6), 0.7, { puff = 0.4, colour = GREEN })
			flower:Add(leaf:Turn(0, 0, side * -62), side * 5.5, 0.5, 1)
		end
		flower:Add(Shape.ball(Vector3.new(4.6, 4.2, 0.9), 3):Paint(INK):Minor(), 0, 7.9, 1.9)
		flower:Add(Shape.ball(Vector3.new(2.8, 1.6, 0.6), 2):Paint(RED):Minor(), 0, 6.9, 2.3)
		return make.Craft.toon(flower, { unit = 8, strokes = 2, seed = 9 })
	end,
}

-- The conductor's stick: it turns where the hand would hold it, and points to +y.
recipes["toon/band_stick"] = function(make)
	local Shape = make.Shape
	local stick = Shape.tube(
		{ { 0, -1, 0 }, { 0, 2, 0 }, { 0.15, 6.2, 0 } },
		0.3,
		{ sides = 6, smooth = 1, cap = "round", colour = CREAM }
	)
	stick:Add(Shape.ball(Vector3.new(1.5, 2, 1.5), 2):Paint(RED), 0, -0.8, 0)
	local star = {}
	for index = 0, 9 do
		local a, far = index / 10 * 2 * math.pi, if index % 2 == 0 then 1.7 else 0.85
		star[index + 1] = { -math.sin(a) * far, math.cos(a) * far }
	end
	stick:Add(Shape.slab(star, 0.7, { puff = 0.3, colour = GOLD }), 0.15, 7, 0)
	return make.Craft.toon(stick, { unit = 3, strokes = 1, seed = 2 })
end

-- Notes: a head or two, a stem, a flag.
for index, colour in { GOLD, PINK, BLUE } do
	recipes["toon/band_note_" .. index] = function(make)
		local Shape = make.Shape
		local note =
			Shape.ball(Vector3.new(1.1, 0.85, 0.5), 2):Paint(colour):Turn(0, 0, 18):Move(-0.35, -0.8, 0)
		note:Add(Shape.box(Vector3.new(0.24, 1.9, 0.3), { colour = colour }), 0.1, 0.1, 0)
		if index == 2 then
			note:Add(Shape.ball(Vector3.new(1.1, 0.85, 0.5), 2):Paint(colour):Turn(0, 0, 18), 1, -0.6, 0)
			note:Add(Shape.box(Vector3.new(0.24, 1.9, 0.3), { colour = colour }), 1.45, 0.3, 0)
			note:Add(
				Shape.box(Vector3.new(1.6, 0.45, 0.32), { colour = colour }):Turn(0, 0, 8),
				0.78,
				1.15,
				0
			)
		else
			note:Add(
				Shape.box(Vector3.new(0.95, 0.42, 0.32), { colour = colour }):Turn(0, 0, -32),
				0.45,
				0.85,
				0
			)
		end
		return make.Craft.toon(note, { unit = 1.4, strokes = 0, seed = index, line = 0.07 })
	end
end

-- ─── To play ─────────────────────────────────────────────────────────────────────────
-- Each stands on its foot, about 3 studs high: the stage makes it as big as its player needs.

local function thing(name: string, unit: number, make: (any, any) -> any)
	recipes["toon/band_" .. name] = function(kit)
		return kit.Craft.toon(make(kit.Shape, kit), { unit = unit, strokes = 1, seed = 5 })
	end
end

thing("drum", 3, function(Shape)
	local side = Shape.lathe(
		{ { 0, 0.9 }, { 1.9, 0.9, true }, { 2.05, 0 }, { 1.9, -0.9, true }, { 0, -0.9 } },
		{ sides = 16, smooth = 1, colour = RED }
	)
	side:Add(Shape.lathe({ { 0, 0.12 }, { 1.6, 0 } }, { sides = 16, smooth = 1, colour = CREAM }), 0, 0.92, 0)
	side:Turn(90, 0, 0):Move(0, 2, 0)
	for _, x in { -1, 1 } do
		side:Add(Shape.tube({ { x * 1.4, 1, 0 }, { x * 2, 0, 0.3 } }, 0.2, { sides = 5, colour = GOLD }))
		side:Add(Shape.ball(Vector3.new(0.35, 0.5, 0.2), 2):Paint(INK):Minor(), x * 0.55, 2.35, 1.05)
	end
	side:Add(
		Shape.tube(
			{ { -0.5, 1.6, 1.08 }, { 0, 1.35, 1.1 }, { 0.5, 1.6, 1.08 } },
			0.1,
			{ sides = 5, smooth = 2, colour = INK }
		):Minor()
	)
	return side
end)

thing("bass", 3, function(Shape)
	local body = Shape.slab(
		Shape.Outline.smooth({
			{ 0, 0 },
			{ 1.5, 0.3 },
			{ 1.6, 1.5 },
			{ 0.9, 2.1 },
			{ 1.2, 3 },
			{ 0, 3.5 },
			{ -1.2, 3 },
			{ -0.9, 2.1 },
			{ -1.6, 1.5 },
			{ -1.5, 0.3 },
		}, 2),
		0.9,
		{ puff = 0.3, colour = ORANGE }
	)
	body:Add(Shape.box(Vector3.new(0.45, 3, 0.4), { colour = INK }), 0, 4.2, 0.35)
	body:Add(Shape.ball(Vector3.new(0.9, 1, 0.7), 2):Paint(ORANGE), 0, 5.8, 0.3)
	body:Add(Shape.box(Vector3.new(0.9, 0.24, 0.3), { colour = CREAM }), 0, 0.9, 0.62)
	body:Add(Shape.box(Vector3.new(0.12, 4.4, 0.12), { colour = CREAM }):Minor(), 0, 3, 0.75)
	return body:Turn(-8, 0, 7)
end)

-- A stand with a big flower for a horn: whoever has the tune sings into it.
thing("tune", 3, function(Shape)
	local stand = Shape.lathe(
		{ { 0, 0.35 }, { 1.1, 0.2 }, { 1.2, 0 } },
		{ sides = 10, smooth = 1, colour = INK }
	)
	stand:Add(
		Shape.tube(
			{ { 0, 0.2, 0 }, { 0.1, 1.8, 0 }, { 0, 3, -0.2 } },
			0.16,
			{ sides = 5, smooth = 1, colour = GREEN }
		)
	)
	local horn = Shape.lathe({ { 0.25, 0 }, { 0.4, 0.9 }, { 1.5, 1.7 }, { 1.2, 1.55 }, { 0, 0.6 } }, {
		sides = 14,
		smooth = 2,
		colour = PINK,
		wave = function(angle, share)
			return 1 + 0.12 * share * math.sin(angle * 5)
		end,
	})
	stand:Add(horn:Turn(72, 0, 0), 0, 3, -0.5)
	return stand
end)

thing("second", 3, function(Shape)
	local horn = Shape.tube({
		{ -1.5, 4.5, -0.2 },
		{ -0.9, 4.7, 0 },
		{ -0.65, 3.9, 0 },
		{ -0.55, 1.5, 0 },
		{ -0.1, 0.6, 0.1 },
		{ 0.75, 0.75, 0.2 },
		{ 1.15, 1.8, 0.3 },
		{ 1.5, 2.9, 0.4 },
	}, function(share)
		return 0.17 + 0.75 * share * share * share
	end, { sides = 9, smooth = 2, cap = "round", colour = GOLD })
	horn:Add(Shape.ball(Vector3.new(1.8, 0.6, 1.7), 2):Paint(RED):Turn(0, 0, -18):Minor(), 1.62, 3.4, 0.45)
	for index = 0, 3 do
		horn:Add(
			Shape.ball(Vector3.new(0.42, 0.42, 0.34), 2):Paint(CREAM):Minor(),
			-0.55,
			1.7 + index * 0.6,
			0.38
		)
	end
	return horn
end)

thing("chop", 3, function(Shape)
	local uke = Shape.ball(Vector3.new(2.5, 2.1, 0.8), 3, 2.6):Paint(BLUE)
	uke:Add(Shape.ball(Vector3.new(1.9, 1.7, 0.78), 3, 2.6):Paint(BLUE), 0, 1.25, 0)
	uke:Add(Shape.ball(Vector3.new(0.85, 0.85, 0.24), 2):Paint(INK):Minor(), 0, 0.75, 0.42)
	uke:Add(Shape.box(Vector3.new(0.95, 0.26, 0.3), { colour = CREAM }), 0, -0.45, 0.42)
	uke:Add(Shape.box(Vector3.new(0.5, 2.4, 0.42), { colour = CREAM }), 0, 2.9, 0.15)
	uke:Add(
		Shape.box(Vector3.new(0.95, 0.85, 0.45), { round = 0.12, steps = 1, cells = 1, colour = RED }),
		0,
		4.4,
		0.12
	)
	for _, side in { -1, 1 } do
		uke:Add(Shape.ball(Vector3.new(0.34, 0.34, 0.34), 2):Paint(GOLD):Minor(), side * 0.62, 4.4, 0.12)
	end
	uke:Turn(-10, 0, -20):Move(0, 1.5, 0.2)
	for _, x in { -0.9, 0.9 } do
		uke:Add(Shape.tube({ { x * 0.4, 1.5, -0.45 }, { x, 0, 0.2 } }, 0.16, { sides = 5, colour = WOOD }))
	end
	return uke
end)

thing("arp", 3, function(Shape)
	local frame = Shape.box(Vector3.new(4.4, 0.35, 0.4), { colour = WOOD }):Move(0, 1.5, 0.75)
	frame:Add(Shape.box(Vector3.new(3.8, 0.35, 0.4), { colour = WOOD }), 0, 1.7, -0.55)
	for index, colour in { RED, ORANGE, GOLD, GREEN, BLUE, PINK } do
		local x = (index - 3.5) * 0.72
		frame:Add(
			Shape.box(
				Vector3.new(0.58, 0.26, 2.5 - index * 0.2),
				{ round = 0.1, steps = 1, cells = 1, colour = colour }
			):Turn(8, 0, 0),
			x,
			1.95,
			0.1
		)
	end
	for _, x in { -1.8, 1.8 } do
		for _, z in { -0.5, 0.7 } do
			frame:Add(
				Shape.tube({ { x, 1.5, z }, { x * 1.12, 0, z * 1.3 } }, 0.16, { sides = 5, colour = WOOD })
			)
		end
	end
	return frame
end)

thing("shake", 3, function(Shape)
	local both = Shape.lathe({ { 0, 0.3 }, { 1, 0.2 }, { 1.1, 0 } }, { sides = 10, smooth = 1, colour = INK })
	both:Add(Shape.tube({ { 0, 0.2, 0 }, { 0, 3, 0 } }, 0.13, { sides = 5, colour = CREAM }))
	for index, tall in { 2.6, 3.3 } do
		both:Add(
			Shape.lathe(
				{ { 0, 0.35 }, { 0.4, 0.25 }, { 1.5 - index * 0.15, 0 }, { 0, 0.05 } },
				{ sides = 14, smooth = 1, colour = GOLD }
			):Turn(if index == 1 then 9 else -7, 0, 10),
			0,
			tall,
			0
		)
	end
	for _, side in { -1, 1 } do
		local egg = Shape.ball(Vector3.new(0.95, 1.2, 0.95), 2):Paint(if side < 0 then RED else GREEN)
		egg:Add(Shape.box(Vector3.new(0.24, 1, 0.24), { colour = WOOD }), 0, -0.9, 0)
		both:Add(egg:Turn(0, 0, side * -24), side * 1.5, 1.4, 0.4)
	end
	return both
end)

thing("choir", 3, function(Shape)
	-- A song book on a stand; its two pages are wings.
	local stand = Shape.lathe(
		{ { 0, 0.35 }, { 1, 0.2 }, { 1.1, 0 } },
		{ sides = 10, smooth = 1, colour = INK }
	)
	stand:Add(Shape.tube({ { 0, 0.2, 0 }, { 0, 2.3, 0 } }, 0.16, { sides = 5, colour = GOLD }))
	for _, side in { -1, 1 } do
		local page =
			Shape.box(Vector3.new(1.7, 0.2, 2), { round = 0.08, steps = 1, cells = 1, colour = BLUE })
		page:Add(Shape.box(Vector3.new(1.5, 0.2, 1.8), { colour = WHITE }), 0, 0.12, 0)
		for index = -1, 1 do
			page:Add(
				Shape.ball(Vector3.new(0.28, 0.12, 0.24), 2):Paint(INK):Minor(),
				index * 0.4,
				0.25,
				index * side * 0.3
			)
		end
		stand:Add(page:Turn(0, 0, side * 14):Turn(-52, 0, 0), side * 0.85, 2.6, 0)
	end
	return stand
end)

return recipes
