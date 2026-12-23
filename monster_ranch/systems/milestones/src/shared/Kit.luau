--[[
	Milestones, the things: the shelf, a cup for each family of medals, a picture frame, a pennant, and the measuring post.
	The front of everything is +z, and it stands on its origin. Cups are white: the metal is the colour they are put with.

	Shelf    15 wide; Kit.CUPS[family] and Kit.PICTURES[index] in its frame are in src/client/Shelf.luau
	Post     toon/mile_post is 4 studs of a pole; one stands on the other
]]

local WOOD, DARK, CREAM, RED, GOLD = 0xE0A45C, 0xB5703F, 0xFFF3DC, 0xFF5A5F, 0xFFD23F
local WHITE, GREY = 0xFFFFFF, 0xC9CEDA

local recipes: { [string]: any } = {}

recipes["toon/mile_shelf"] = {
	landmark = true,
	make = function(make)
		local Shape, c = make.Shape, make.colours
		local all = Shape.new()
		-- Five boards side by side, none as high as the one beside it.
		for index = 1, 5 do
			local x = (index - 3) * 2.84
			local high = 9.4 + 0.5 * math.sin(index * 2.1) + 0.9 * math.cos((index - 3) * 0.7)
			local plank = Shape.box(
				Vector3.new(2.84, high, 0.5),
				{ round = 0.12, steps = 1, cells = 1, colour = if index % 2 == 0 then c.second else 0x5CC3FF }
			)
			all:Add(plank:Turn(0, 0, 1.2 * math.sin(index * 3.7)), x, high / 2 + 0.3, 0)
		end
		-- Two thick shelves, and what holds them.
		for row, y in { 1.3, 5 } do
			local wide = if row == 1 then 15.4 else 13.6
			all:Add(
				Shape.box(
					Vector3.new(wide, 0.62, 2.5),
					{ round = 0.26, steps = 1, cells = 1, colour = CREAM }
				)
					:Bend(if row == 1 then 2 else -2, 0),
				0,
				y - 0.31,
				1.2
			)
			for _, side in if row == 2 then { -1, 1 } else {} do
				all:Add(
					Shape.box(Vector3.new(0.55, 1.1, 1.5), { round = 0.2, steps = 1, colour = WOOD })
						:Taper(1.2, 0.5),
					side * (wide / 2 - 1.6),
					y - 1.05,
					0.85
				)
			end
		end
		for _, side in { -1, 1 } do
			all:Add(
				Shape.tube(
					{ { side * 7.4, 0, 0.1 }, { side * 7.5, 5, 0.1 }, { side * 7.3, 10.4, 0.1 } },
					0.5,
					{ sides = 6, cap = "round", colour = DARK }
				)
			)
		end
		-- A roof like a circus tent, seen from the front.
		for index = 1, 7 do
			local u = (index - 4) / 3.5
			all:Add(
				Shape.box(
					Vector3.new(2.45, 1.5, 2.2),
					{ round = 0.35, steps = 1, cells = 1, colour = if index % 2 == 0 then RED else CREAM }
				):Turn(24, 0, -9 * u),
				u * 7.6,
				11 - 1.1 * u * u,
				0.7
			)
		end
		local star = Shape.slab(Shape.Outline.star(5, 1.5, 0.8, 0), 0.5, { puff = 0.5, colour = GOLD })
		-- The board the pictures hang on, bent like the roof.
		for index = 1, 3 do
			local x = (index - 2) * 5.1
			all:Add(
				Shape.box(Vector3.new(5.4, 2.5, 0.4), { round = 0.16, steps = 1, cells = 1, colour = WOOD })
					:Turn(0, 0, -3.4 * (index - 2)),
				x,
				13.5 - 0.02 * x * x,
				0.55
			)
		end
		all:Add(star:Turn(0, 0, 8), 0, 15.6, 0.7)
		return make.Craft.toon(all, { unit = 5, strokes = 3, seed = 8 })
	end,
}

-- ─── Cups ────────────────────────────────────────────────────────────────────────────

local function stick(Shape: any, points: any, radius: number, colour: number?): any
	return Shape.tube(points, radius, { sides = 6, smooth = 1, cap = "round", colour = colour or WHITE })
end

-- What sits on the lid, about one stud high.
local TOPS: { [string]: (any) -> any } = {
	height = function(Shape)
		local flag = stick(Shape, { { -0.3, 0, 0 }, { -0.3, 1.5, 0 } }, 0.1)
		return flag:Add(
			Shape.slab({ { 0, 0.4 }, { 0, -0.4 }, { 1.15, 0 } }, 0.2, { puff = 0.1, colour = WHITE }),
			-0.3,
			1.05,
			0
		)
	end,
	weight = function(Shape)
		local ball = Shape.lathe(
			{ { 0.72, 0 }, { 0.6, 0.55 }, { 0.34, 0.75 }, { 0, 0.75 } },
			{ sides = 10, smooth = 1, colour = WHITE }
		)
		return ball:Add(
			stick(Shape, { { -0.3, 0.7, 0 }, { -0.25, 1.2, 0 }, { 0.25, 1.2, 0 }, { 0.3, 0.7, 0 } }, 0.12)
		)
	end,
	family = function(Shape)
		local paw = Shape.ball(Vector3.new(0.95, 0.8, 0.45), 3):Paint(WHITE):Move(0, 0.42, 0)
		for index = 1, 4 do
			local a = math.rad(35 + 36.7 * (index - 1))
			paw:Add(
				Shape.ball(Vector3.new(0.36, 0.46, 0.36), 2):Paint(WHITE),
				-0.72 * math.cos(a),
				0.55 + 0.62 * math.sin(a),
				0.02
			)
		end
		return paw
	end,
	eggs = function(Shape)
		return Shape.lathe(
			{ { 0, 0 }, { 0.45, 0.12 }, { 0.62, 0.52 }, { 0.42, 1.05 }, { 0, 1.32 } },
			{ sides = 10, smooth = 2, colour = WHITE }
		)
	end,
	flight = function(Shape)
		local ring = {}
		for index = 1, 10 do
			local a = index / 10 * 2 * math.pi
			ring[index] = { 0.62 * math.cos(a), 0.72 + 0.62 * math.sin(a), 0 }
		end
		return Shape.tube(ring, 0.17, { closed = true, sides = 5, smooth = 1, colour = WHITE })
	end,
	jump = function(Shape)
		-- A spring that throws a ball.
		local coil = {}
		for index = 0, 13 do
			local a = index / 13 * 2.5 * 2 * math.pi
			table.insert(coil, { 0.42 * math.cos(a), index / 13 * 0.85, 0.42 * math.sin(a) })
		end
		return Shape.tube(coil, 0.11, { sides = 4, cap = "round", colour = WHITE })
			:Add(Shape.ball(Vector3.new(0.7, 0.7, 0.7), 3):Paint(WHITE), 0, 1.2, 0)
	end,
	ranch = function(Shape)
		return Shape.slab(Shape.Outline.heart(0.75), 0.35, { puff = 0.3, colour = WHITE }):Move(0, 0.72, 0)
	end,
	together = function(Shape)
		-- Two of them, arm in arm.
		local two = Shape.new()
		for _, side in { -1, 1 } do
			two:Add(
				Shape.lathe(
					{ { 0.34, 0 }, { 0.36, 0.4 }, { 0.16, 0.72 }, { 0, 0.74 } },
					{ sides = 8, smooth = 1, colour = WHITE }
				),
				side * 0.36,
				0,
				0
			)
			two:Add(Shape.ball(Vector3.new(0.52, 0.52, 0.52), 2):Paint(WHITE), side * 0.38, 0.95, 0)
		end
		return two
	end,
	sky = function(Shape)
		return Shape.slab(Shape.Outline.crescent(0.8), 0.34, { puff = 0.25, colour = WHITE })
			:Turn(0, 0, -20)
			:Move(0, 0.78, 0)
	end,
}

for name, top in TOPS do
	recipes["toon/mile_cup_" .. name] = function(make)
		local Shape = make.Shape
		local cup = Shape.lathe({
			{ 0, 0 },
			{ 0.78, 0 },
			{ 0.8, 0.3 },
			{ 0.42, 0.42 },
			{ 0.2, 0.62 },
			{ 0.26, 0.82 },
			{ 0.72, 1.12 },
			{ 0.95, 1.75 },
			{ 1.02, 2.12 },
			{ 0.9, 2.2 },
			{ 0.35, 2.36 },
			{ 0, 2.38 },
		}, { sides = 12, smooth = 1, colour = WHITE })
		cup:Paint(GREY, function(_, y)
			return y < 0.34 or y > 2.02 and y < 2.24
		end)
		for _, side in { -1, 1 } do
			cup:Add(stick(Shape, {
				{ side * 0.92, 1.95, 0 },
				{ side * 1.42, 1.9, 0 },
				{ side * 1.38, 1.4, 0 },
				{ side * 0.8, 1.24, 0 },
			}, 0.13))
		end
		cup:Add(top(Shape), 0, 2.32, 0)
		return make.Craft.toon(cup, { unit = 2.2, strokes = 2, seed = 5 })
	end
end

-- ─── Pictures, pennants, post ────────────────────────────────────────────────────────

-- A frame around a face of 1.5 studs; its paper is at z = 0.12.
recipes["toon/mile_frame"] = function(make)
	local Shape = make.Shape
	local frame = Shape.box(Vector3.new(1.62, 1.62, 0.2), { round = 0.08, steps = 1, colour = CREAM })
	for _, side in { -1, 1 } do
		for turn = 0, 90, 90 do
			frame:Add(
				Shape.box(Vector3.new(1.95, 0.34, 0.42), { round = 0.14, steps = 1, colour = GOLD })
					:Move(0, side * 0.8, 0.05)
					:Turn(0, 0, turn)
			)
		end
	end
	return make.Craft.toon(frame, { unit = 1.9, strokes = 1, seed = 3 })
end

recipes["toon/mile_pennant"] = function(make)
	local Shape = make.Shape
	local cloth = Shape.slab(
		{ { -0.62, 0 }, { -0.1, -1.5 }, { 0.1, -1.5 }, { 0.62, 0 } },
		0.16,
		{ puff = 0.08, colour = WHITE }
	)
	return make.Craft.toon(cloth, { unit = 1.6, strokes = 1, seed = 2 })
end

-- Four studs of a pole like a tape measure: a long line at each stud, a short one between.
recipes["toon/mile_post"] = function(make)
	local Shape = make.Shape
	local pole =
		Shape.box(Vector3.new(1.3, 4, 0.7), { round = 0.16, steps = 1, cells = 1, colour = 0xFFE27A })
			:Move(0, 2, 0)
	for index = 0, 7 do
		local long = index % 2 == 0
		pole:Add(
			Shape.box(Vector3.new(if long then 0.8 else 0.45, 0.12, 0.08), { colour = 0x5A3A22 }):Minor(),
			if long then 0.22 else 0.4,
			0.25 + index * 0.5,
			0.37
		)
	end
	return make.Craft.toon(pole, { unit = 4, strokes = 1, seed = 4 })
end

recipes["toon/mile_mark"] = function(make)
	local Shape = make.Shape
	local arrow = Shape.slab(
		{ { 0, 0 }, { 0.8, -0.7 }, { 4.2, -0.7 }, { 4.2, 0.7 }, { 0.8, 0.7 } },
		0.34,
		{ round = 0.12, steps = 1, colour = WHITE }
	)
	return make.Craft.toon(arrow, { unit = 2.6, strokes = 1, seed = 6 })
end

return recipes
