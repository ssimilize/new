--[[
	What fills the ground between and behind the ranches: water, rails, fields, villages, and who lives there. The long
	things are drawn in the frame of the map (the tower is the origin, the middle of the piece lies on +x), so eight clones
	turned by 45 degrees close the ring.
]]
local Flat = require(script.Parent.Parent.Flat)
local Ink = require(script.Parent.Parent.Ink)

local GRASS, LEAF = 0x86EC58, 0x46C94F
local WATER, LIGHT, FOAM, SAND = 0x4DB9FF, 0x86D8FF, 0xFFFFFF, 0xFFE3A8
local RED, CREAM, DARK, PINK, ORANGE = 0xFF5A5F, 0xFFF3DC, 0xB5703F, 0xFF7FC0, 0xFF9F2E
local STEP = math.pi / 8 -- half of an eighth of the ring

-- Bank, ink, foam, light and deep water, and back.
local function river(edge: number): any
	return {
		{ -1 + edge * 0.5, SAND },
		{ -1 + edge * 0.72, Ink.INK },
		{ -1 + edge * 1.15, FOAM },
		{ -0.1, LIGHT },
		{ 1 - edge * 1.15, WATER },
		{ 1 - edge * 0.95, FOAM },
		{ 1 - edge * 0.72, Ink.INK },
		{ 1, SAND },
	}
end

-- Stones on a bank: { { x, z, size } }.
local function stones(Shape, list: any): any
	local out = Shape.new()
	for i, at in list do
		out:Add(
			Shape.lathe(
				{ { 0, 1.5 }, { 1.7, 1.1 }, { 2.4, 0 } },
				{ sides = 6, colour = if i % 2 == 0 then 0xD9D4EE else 0xFFF3DC }
			):Scale(at[3]),
			at[1],
			0.2,
			at[2]
		)
	end
	return out
end

local function toon(make, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.26 })
end

return {
	-- An eighth of the river around the map: 40 wide, its middle 470 from the tower.
	["toon/river"] = function(make)
		local Shape = make.Shape
		local points = Flat.arc(470, -STEP, STEP, 12, 21, function(a)
			return 9 * math.sin(a * 16)
		end)
		local out = Flat.ribbon(Shape, points, river(0.3), 0.3)
		for i, at in { { 0.2, 1, 3 }, { -0.35, 4, 6 }, { 0.4, 7, 9 }, { -0.1, 9, 11 } } do
			out:Add(Flat.dash(Shape, points, at[1], at[2], at[3], 0.9 + 0.3 * (i % 2), FOAM, 0.5))
		end
		out:Add(stones(Shape, { { 440, 70, 2.4 }, { 447, 76, 1.4 }, { 440, -96, 1.8 }, { 494, 20, 2 } }))
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- From a spring near the plaza out into the river, between two ranches: narrow at first, 26 wide at its end.
	["toon/brook"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 14 do
			local t = i / 14
			local swing = math.sin(t * 13) * (2 + 13 * t) * math.min(1, (1 - t) * 6)
			points[i + 1] = { 104 + 352 * t, swing, 4.6 + 8 * t }
		end
		local out = Shape.lathe(
			{ { 0, 0.36 }, { 6.5, 0.36 }, { 6.6, 0.36 }, { 8, 0.36 } },
			{ sides = 10, colour = LIGHT }
		)
		out:Paint(FOAM, function(x, _, z)
			return x * x + z * z > 43
		end)
		out:Add(Shape.lathe({ { 0, 0.3 }, { 9.2, 0.3 } }, { sides = 12, colour = Ink.INK }))
		out:Move(100, 0, 0)
		out:Add(Flat.ribbon(Shape, points, river(0.5), 0.26))
		for _, at in { { 0.1, 3, 5 }, { -0.2, 7, 9 }, { 0.25, 10, 13 } } do
			out:Add(Flat.dash(Shape, points, at[1], at[2], at[3], 0.7, FOAM, 0.45))
		end
		out:Add(
			stones(
				Shape,
				{ { 91, 7, 1.2 }, { 98, 10, 1.6 }, { 240, 17, 1.4 }, { 330, -20, 1.8 }, { 334, -26, 1.1 } }
			)
		)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- The village street: from the plaza out to the rails. Somebody drew it with a wide brush.
	["toon/street"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 14 do
			local t = i / 14
			points[i + 1] = { 86 + 316 * t, math.sin(t * 7) * (1 + 9 * t), 4 + 3 * t }
		end
		local out = Flat.ribbon(Shape, points, {
			{ -0.86, Ink.INK },
			{ -0.62, 0xFFCF8F },
			{ 0.8, 0xFFE3A8 },
			{ 0.9, 0xFFCF8F },
			{ 1, Ink.INK },
		}, 0.28)
		out:Add(stones(Shape, { { 150, 7, 1 }, { 300, -14, 1.4 }, { 306, -11, 0.9 } }))
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	-- An eighth of the toy railway, 412 from the tower: two rails on fat sleepers.
	["toon/rails"] = function(make)
		local Shape = make.Shape
		local out = Flat.ribbon(Shape, Flat.arc(412, -STEP, STEP, 12, 7), {
			{ -0.9, Ink.INK },
			{ 0.9, 0xF2D3A0 },
			{ 1, Ink.INK },
		}, 0.24)
		for i = 0, 20 do
			local a = (i + 0.5) / 21 * 2 * STEP - STEP
			out:Add(
				Shape.sheet(9.6, 3.4, { cells = { 1, 1 }, colour = DARK }):Turn(0, -math.deg(a), 0),
				math.cos(a) * 412,
				0.42,
				math.sin(a) * 412
			)
		end
		for _, side in { -2.6, 2.6 } do
			out:Add(
				Flat.ribbon(
					Shape,
					Flat.arc(412 + side, -STEP, STEP, 12, 0.7),
					{ { 0.1, 0x5B5B7C }, { 1, 0xDADAF0 } },
					0.7
				)
			)
		end
		out:Add(stones(Shape, { { 390, 60, 1.6 }, { 372, -140, 1.8 } }))
		return { make.Craft.piece(out:Calm(0.6), "SmoothPlastic") }
	end,

	-- The engine of the sheep express: 20 long, drives towards +z, its wheels stand at 0.
	["toon/engine"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local engine = Shape.lathe(
				{ { 0, 13 }, { 4.6, 12 }, { 5.2, 9 }, { 5, 0 }, { 0, 0 } },
				{ sides = 9, colour = RED }
			)
				:Turn(90, 0, 0)
				:Move(0, 8, -3)
			engine:Paint(CREAM, function(_, _, z)
				return z > 7.6
			end)
			engine:Add(Shape.box(Vector3.new(11, 9, 8), { colour = 0x5CC6FF }), 0, 9, -6)
			engine:Add(
				Shape.box(Vector3.new(13.4, 1.6, 10.4), { colour = Ink.GOLD }):Turn(-4, 0, 0),
				0,
				14.4,
				-6
			)
			engine:Add(Shape.box(Vector3.new(9.6, 2, 21), { colour = 0x5B5B7C }), 0, 3, 0)
			-- A chimney like a trumpet, a cow catcher like a moustache.
			engine:Add(
				Shape.lathe(
					{ { 0, 7 }, { 3.2, 7.4 }, { 1.6, 3.4 }, { 1.5, 0 } },
					{ sides = 8, colour = 0x5B5B7C }
				),
				0,
				12.4,
				5
			)
			for _, side in { -1, 1 } do
				engine:Add(
					Shape.slab(Shape.Outline.leaf(8.6, 3.2, 3), 1.1, { colour = CREAM })
						:Turn(0, side * 24, side * -76),
					side * 3.3,
					3.6,
					10.6
				)
				for k, z in { -6.6, 0.2, 6.6 } do
					local r = if k == 1 then 3 else 2.3
					engine:Add(
						Shape.lathe({ { 0, 0.8 }, { r, 0.7 }, { r, -0.7 } }, { sides = 7, colour = Ink.GOLD })
							:Turn(0, 0, side * -90),
						side * 5.4,
						r,
						z
					)
				end
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Ink.eye(Shape, 3.6, { look = { side * 0.2, 0.3 } }), side * 2.1, 9.6, 10.2)
				face:Add(Ink.disc(Shape, 2, 1.3, Ink.CHEEK, 8), side * 3.7, 6.7, 10)
			end
			face:Add(Shape.ball(2.4, 1):Paint(ORANGE):Soft(180), 0, 7.4, 10.8)
			local pieces = toon(make, engine, 12, 0.32)
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- A wagon of the sheep express, 13 long, open above. The tint of the clone gives it its colour.
	["toon/wagon"] = function(make)
		local Shape = make.Shape
		local wagon = Shape.box(Vector3.new(9.6, 1.2, 13), { colour = CREAM }):Move(0, 3.2, 0)
		for _, side in { -1, 1 } do
			wagon:Add(
				Shape.box(Vector3.new(0.9, 4.4, 13.4), { colour = CREAM }):Turn(0, 0, -side * 7),
				side * 5,
				5.6,
				0
			)
			wagon:Add(
				Shape.box(Vector3.new(9.4, 4, 0.9), { colour = CREAM }):Turn(side * 7, 0, 0),
				0,
				5.4,
				side * 6.4
			)
			for _, z in { -4, 4 } do
				wagon:Add(
					Shape.lathe({ { 0, 0.8 }, { 2.1, 0.7 }, { 2.1, -0.7 } }, { sides = 6, colour = Ink.GOLD })
						:Turn(0, 0, side * -90),
					side * 5.2,
					2.1,
					z
				)
			end
		end
		wagon:Add(Shape.box(Vector3.new(1, 0.8, 5), { colour = 0x5B5B7C }), 0, 2.6, 8.4)
		return toon(make, wagon, 9, 0.28)
	end,

	-- A house that is glad about visitors: windows for eyes, the door is its mouth and the doormat its tongue. 21 tall,
	-- front +z.
	["toon/cottage"] = function(make)
		local Shape = make.Shape
		local house = Shape.lathe(
			{ { 0, 11 }, { 7.6, 11 }, { 8.6, 5 }, { 8, 0 } },
			{ sides = 8, colour = CREAM }
		)
			:Scale(1, 1, 0.86)
		-- Its roof is a hat that somebody has slept on.
		local roof = Shape.tube({ { 0, 10, 0 }, { -0.4, 15, 0 }, { 1.6, 20, 0 }, { 6, 22.4, 0 } }, function(t)
			return 11.4 * (1 - t) ^ 0.85 + 0.6
		end, { sides = 7, smooth = 1, cap = "flat", colour = RED })
		roof:Split(function(_, y)
			return math.sin(y * 1.25 + 1.2) - 0.55
		end, 0xFF8A7A)
		house:Add(roof)
		house:Add(Shape.box(Vector3.new(2.6, 6, 2.6), { colour = 0xD69A54 }):Turn(0, 0, 9), -5.6, 17, -1.6)
		local pieces = toon(make, house, 13, 0.32)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 3.4, { look = { side * 0.2, 0.5 }, points = 8 }):Turn(-3, side * 14, 0),
				side * 3.2,
				7.6,
				7.5
			)
			face:Add(Ink.disc(Shape, 1.9, 1.2, Ink.CHEEK, 8):Turn(-3, side * 30, 0), side * 5.2, 4.6, 6.9)
		end
		face:Add(Ink.mouth(Shape, 6, 4.8), 0, 4.9, 7.8)
		face:Add(Shape.sheet(2.8, 7, { cells = { 1, 2 }, colour = 0xFF7F96 }), 0, 0.5, 10.4)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A field, 100 by 74, sown in rows; pale, so that the tint of the clone says what grows there.
	["toon/field"] = function(make)
		local Shape = make.Shape
		local field = Shape.new()
		for i = 0, 8 do
			local z = -33 + i * 8.2
			local long = 50 - 3 * math.abs(math.sin(i * 1.3))
			-- A ridge with a rounded back: four sides of a roof, not a spindle.
			field:Add(
				Shape.box(
					Vector3.new(long * 2, 3.4, 3.4),
					{ colour = if i % 2 == 0 then 0xFFFFFF else 0xEFE8D8 }
				)
					:Turn(45, 0, 0),
				math.sin(i * 2.1) * 2,
				0.3,
				z
			)
		end
		field:Add(Shape.slab(Shape.Outline.rect(106, 80, 10, 2), 0.3, { colour = 0xC2A67C }):Turn(-90, 0, 0))
		return { make.Craft.piece(field:Calm(0.4), "SmoothPlastic") }
	end,

	-- A sunflower as tall as a house, who has seen worse flights. 27 tall, front +z.
	["toon/sunflower"] = function(make)
		local Shape = make.Shape
		local flower = Shape.tube({
			{ 0, -0.5, 0 },
			{ 0.9, 5, -0.4 },
			{ 1.2, 10, -0.9 },
			{ 0.7, 15, -2.2 },
			{ 0, 18.6, -2.7 },
			{ 0, 20, -1.2 },
		}, function(t)
			return 0.95 - 0.2 * t + 0.6 * math.max(0, t - 0.86) / 0.14
		end, { sides = 7, smooth = 1, colour = LEAF })
		-- Two leaves that grow out of the stalk, fold along the middle and let their tips hang.
		for _, side in { -1, 1 } do
			local from, up = 1.15, if side > 0 then 9.4 else 6.6
			flower:Add(Shape.sheet(1, 1, {
				cells = { 8, 4 },
				thick = 0.28,
				soft = 50,
				at = function(u, v)
					local wide = 2.7 * math.sin(math.pi * math.clamp(u, 0.03, 1) ^ 0.72) ^ 0.8 + 0.22
					local off = (v - 0.5) * 2 * (if side > 0 then 1 else -1)
					local lift = 5.4 * u - 4.6 * u * u + 0.45 * math.abs(off) * wide * 0.5
					return from + side * u * 9.4, up + lift, -0.7 + off * wide
				end,
			}):Paint(function(_, _, z)
				return if math.abs(z + 0.7) < 0.35 then LEAF else GRASS
			end))
		end
		-- Two rows of petals, the one behind darker and between them.
		for row, look in { { 7.7, 0xF0A81E, -0.55, 0.5 }, { 7.9, Ink.GOLD, 0.05, 0 } } do
			for i = 1, 11 do
				local petal = Shape.slab(
					Shape.Outline.smooth(
						{ { -1.1, 3.6 }, { -1.75, 5.6 }, { 0, look[1] }, { 1.75, 5.6 }, { 1.1, 3.6 } },
						1
					),
					0.5,
					{ colour = look[2] }
				)
				flower:Add(petal:Turn(-7 * row, 0, (i + look[4]) / 11 * 360), 0, 20, look[3])
			end
		end
		-- From behind: a green cup that holds her, and its pointed leaves behind the petals.
		flower:Add(
			Shape.lathe(
				{ { 0, -2.1 }, { 1.7, -1.8 }, { 3.6, -0.9 }, { 4.5, 0.1 } },
				{ sides = 11, smooth = 1, colour = LEAF }
			):Turn(90, 0, 0),
			0,
			20,
			-0.7
		)
		for i = 1, 11 do
			local sepal = Shape.slab(
				Shape.Outline.leaf(3.6, 2, 2),
				0.35,
				{ colour = if i % 2 == 0 then LEAF else GRASS }
			)
			flower:Add(sepal:Turn(-14, 0, 0):Move(0, 3.4, 0):Turn(0, 0, i / 11 * 360 + 8), 0, 20, -1.35)
		end
		flower:Add(
			Shape.lathe({ { 0, 1.5 }, { 3.4, 1.2 }, { 4.7, 0 } }, { sides = 8, colour = 0xE8A050 })
				:Turn(90, 0, 0),
			0,
			20,
			0.2
		)
		local pieces = toon(make, flower, 9, 0.28)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 2.5, { look = { 0, 0.6 }, points = 8 }), side * 1.5, 20.9, 2)
			face:Add(Ink.disc(Shape, 1.4, 0.9, Ink.CHEEK, 7), side * 2.9, 19, 1.7)
		end
		face:Add(Ink.mouth(Shape, 2.6, 1.9), 0, 19, 2)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A mole with a lamp on his helmet. He comes out of his hole up to the belly: his hole is the origin.
	["toon/mole"] = function(make)
		local Shape = make.Shape
		local mole = Shape.ball(Vector3.new(6, 9, 5.6), 2, 2.2):Paint(0x7A5C8E):Move(0, 2, 0)
		mole:Split(function(x, y, z)
			return if z < 0 then -1 else 2 - math.sqrt(x * x + (y - 0.6) ^ 2 * 0.6)
		end, 0xE9C9D8)
		for _, side in { -1, 1 } do
			mole:Add(
				Shape.slab(Shape.Outline.leaf(4, 2.6, 2), 0.8, { colour = PINK }):Turn(-30, 0, side * -50),
				side * 3.6,
				2.4,
				1.6
			)
		end
		mole:Add(
			Shape.lathe(
				{ { 0, 2.4 }, { 2.4, 1.6 }, { 3.2, 0 }, { 3.9, -0.4 }, { 0, -0.4 } },
				{ sides = 8, colour = Ink.GOLD }
			),
			0,
			5.4,
			0
		)
		mole:Add(Shape.ball(1.8, 1):Paint(0xFFFFFF), 0, 6.7, 2.7)
		local pieces = toon(make, mole, 6, 0.2)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.eye(Shape, 1.5, { look = { -side * 0.6, 0.2 }, points = 7 }), side * 0.95, 4.2, 2.8)
		end
		face:Add(Shape.ball(Vector3.new(1.7, 1.3, 1.6), 1):Paint(PINK), 0, 3, 3.1)
		face:Add(Shape.box(Vector3.new(0.9, 0.8, 0.2), { colour = 0xFFFFFF }), 0, 1.9, 2.95)
		pieces[1].shape:Add(face)
		return pieces
	end,
	-- What he dug out, with a hole in the middle.
	["toon/molehill"] = function(make)
		local Shape = make.Shape
		local hill = Shape.lathe({ { 2.6, -0.4 }, { 3.2, 2 }, { 4.8, 1.8 }, { 7.4, -0.2 } }, {
			sides = 9,
			colour = 0xBE7A4A,
			open = true,
			wave = function(a)
				return 1 + 0.12 * math.sin(a * 3)
			end,
		})
		hill:Add(Shape.lathe({ { 0, 0.4 }, { 3, 0.4 } }, { sides = 8, colour = Ink.INK }))
		return { make.Craft.piece(hill, "SmoothPlastic") }
	end,

	-- A duck, 6 long, swims towards +z; the small ones are the same at half the size, the large one in the pond nearly three times as
	-- large, so its outline has to be round. One skin from the breast to the tail that is up to something.
	["toon/duck"] = function(make)
		local Shape = make.Shape
		local duck = Shape.puff({
			{ 0, 1.1, -0.2, 2.15 },
			{ 0, 1.2, 1.2, 1.9 },
			{ 0, 1.5, -1.8, 1.5 },
			{ 0, 2.5, -2.75, 0.75 },
			{ 0, 3.1, -3.15, 0.36 },
			{ 0, 2.6, 1.6, 1.15 },
			{ 0, 4.1, 1.8, 1.72 },
		}, { detail = 4, blend = 0.32 }):Paint(function(_, y, z)
			return if y < 0.75 and z < 2.6 then 0xFFB52E else 0xFFD447
		end)
		for _, side in { -1, 1 } do -- wings folded, with two feathers each
			local wing = Shape.puff({
				{ 0, 0, 0.5, 1.0 },
				{ 0, 0.1, -0.6, 0.85 },
				{ 0, 0.45, -1.7, 0.42 },
			}, { detail = 2, blend = 0.3 })
				:Scale(0.5, 1, 1)
				:Paint(function(_, y, z)
					return if math.sin(z * 4.6 + y * 1.4) > 0.72 then 0xF0962A else 0xFFC22E
				end)
			duck:Add(wing:Turn(0, side * -8, side * 10), side * 2.05, 1.65, -0.35)
		end
		local bill = Shape.puff({
			{ 0, 0, 0, 0.72 },
			{ 0.42, 0.02, 0.62, 0.44 },
			{ -0.42, 0.02, 0.62, 0.44 },
			{ 0, 0.1, 0.72, 0.42 },
		}, { detail = 2, blend = 0.3 })
			:Scale(1, 0.62, 1)
			:Paint(ORANGE)
		duck:Add(bill, 0, 3.75, 3.3)
		for i, x in { -0.28, 0.05, 0.36 } do -- what the wind does to a hairdo
			duck:Add(
				Shape.tube(
					{ { x * 0.4, 5.55, 1.6 }, { x, 6.05, 1.35 }, { x * 2.1, 6.35 - 0.12 * i, 0.95 } },
					{ 0.2, 0.17, 0.05 },
					{ sides = 7, smooth = 2, colour = 0xFFC22E }
				)
			)
		end
		local pieces =
			make.Craft.toon(duck, { unit = 5, line = 0.15, strokes = 0, shine = true, shade = 0.22 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(
				Ink.eye(Shape, 1.15, { points = 14, look = { side * -0.1, 0.25 } }):Turn(-6, side * 27, 0),
				side * 0.82,
				4.55,
				3.32
			)
			face:Add(
				Ink.disc(Shape, 0.62, 0.4, 0xFF9FA6, 12):Turn(4, side * 44, 0):Minor(),
				side * 1.28,
				3.75,
				3.0
			)
		end
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- A bale of hay, 14 across, its axis along x.
	["toon/bale"] = function(make)
		local Shape = make.Shape
		local STRAW, PALE, SHADE = 0xFFCB4A, 0xFFE68C, 0xD98E2B
		-- Rolled up like a carpet: a soft barrel with grooves along its straw, two red ropes, and the roll to be seen at both ends.
		local bale = Shape.lathe({
			{ 0, 5.1 },
			{ 5.6, 5 },
			{ 6.8, 4.3 },
			{ 7.15, 3.1 },
			{ 6.7, 2.7 },
			{ 7.2, 2.2 },
			{ 7.3, 0 },
			{ 7.2, -2.2 },
			{ 6.7, -2.7 },
			{ 7.15, -3.1 },
			{ 6.8, -4.3 },
			{ 5.6, -5 },
			{ 0, -5.1 },
		}, { sides = 14, smooth = 0, colour = STRAW })
		bale:Paint(function(x, y, z)
			local a = math.atan2(z, x)
			if math.abs(math.abs(y) - 2.7) < 0.35 then
				return Shape.Colour.of(0xE8484F)
			end
			local streak = math.sin(a * 23 + math.sin(y * 1.7) * 1.4) + 0.6 * math.sin(a * 9 + y * 0.8)
			return Shape.Colour.of(if streak > 0.75 then PALE elseif streak < -0.8 then SHADE else STRAW)
		end)
		local straw = Shape.new() -- without a line of its own
		for _, side in { -1, 1 } do
			-- the end of the roll, drawn
			local points = {}
			for i = 0, 17 do
				local a, r = i * 0.8, 0.5 + i * 0.29
				table.insert(points, { math.cos(a) * r, math.sin(a) * r, 0 })
			end
			straw:Add(
				Shape.tube(points, 0.3, { sides = 3, smooth = 0, colour = 0xB8701F, soft = 180 })
					:Turn(-90 * side, 0, 0),
				0,
				side * 5.14,
				0
			)
			for i = 1, 7 do -- straw that stands out
				local a = i * 0.9 + side
				straw:Add(
					Shape.tube(
						{ { 0, 0, 0 }, { 0.25, 0.9, 0 }, { 0.1 + 0.3 * (i % 3), 1.9 + 0.4 * (i % 2), 0 } },
						function(t)
							return 0.24 * (1 - 0.7 * t)
						end,
						{ sides = 4, smooth = 0, colour = if i % 2 == 0 then PALE else STRAW }
					)
						:Turn(0, 0, side * -34 - 90 + side * 90)
						:Turn(0, math.deg(-a), 0),
					math.cos(a) * 6.7,
					side * 4.1,
					math.sin(a) * 6.7
				)
			end
		end
		local pieces = toon(make, bale:Turn(0, 0, 90), 13, 0.3)
		pieces[1].shape:Add(straw:Turn(0, 0, 90))
		return pieces
	end,
}
