-- What the post makes (content/Works): the invitation with its wing, three parcels, the flying chest with its jaw of a lid and
-- the camp in the air. Things for the hand are drawn 2 to 3 studs high, great ones about 8; all look to +z and stand on 0.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local BARK, CREAM, INK, GOLD = Bits.BARK, Bits.CREAM, Bits.INK, Bits.GOLD
local RED, BLUE, GREEN, PURPLE, WHITE = 0xFF4F6D, 0x37B4FF, 0x63D94A, 0x9A6BFF, 0xFFFFFF
local YELLOW, ORANGE, PINK, WOOD, MAW = 0xFFD23F, 0xFF9A2E, 0xFF7FA8, 0xD07A32, 0x8E1F4A

-- raw: keep what lies inside other boxes (a slanted body is not as large as the box around it).
local function toon(make, shape, extra, unit, line, raw)
	local pieces = make.Craft.toon(
		if raw then shape else Bits.trim(shape),
		{ unit = unit or 3, strokes = 0, shine = false, line = line or 0.1 }
	)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 2):Soft(180):Paint(colour)
end

-- A round body turned on the lathe, its axis towards z: as round from the front as a fine ball, with fewer triangles.
local function orb(Shape, x: number, y: number, z: number, colour: number, sides: number?)
	local out = Shape.lathe({
		{ 0, -z / 2 },
		{ x * 0.36, -z * 0.35 },
		{ x / 2, 0 },
		{ x * 0.36, z * 0.35 },
		{ 0, z / 2 },
	}, { sides = sides or 14, colour = colour })
	out:Turn(90, 0, 0)
	return out:Scale(1, y / x, 1)
end

local function great(make)
	return { landmark = true, make = make }
end

-- A flat patch facing +z through four points { x, y }, counter-clockwise: stripes, labels, seams.
local function patch(Shape, points, colour: number)
	local out = Shape.new()
	local ids = {}
	for i, p in points do
		ids[i] = out:Vertex(p[1], p[2], 0)
	end
	out:Triangle(ids[1], ids[2], ids[3], colour, -1, 0)
	out:Triangle(ids[1], ids[3], ids[4], colour, -1, 0)
	return out:Calm(0.95):Minor()
end

local function rect(Shape, wide: number, tall: number, colour: number)
	return patch(
		Shape,
		{ { -wide / 2, -tall / 2 }, { wide / 2, -tall / 2 }, { wide / 2, tall / 2 }, { -wide / 2, tall / 2 } },
		colour
	)
end

local function heart(size: number): { { number } }
	local points = {}
	for i = 0, 13 do
		local a = i / 14 * 2 * math.pi
		points[i + 1] = {
			size * 0.5 * math.sin(a) ^ 3,
			size * (0.4 * math.cos(a) - 0.155 * math.cos(2 * a) - 0.06 * math.cos(3 * a) - 0.03 * math.cos(
				4 * a
			)),
		}
	end
	return points
end

return {
	-- An envelope fast asleep on its way: red and blue airmail edges, a heart of wax, a bubble at its mouth.
	-- Its wing is made_invitation_top.
	["toon/made_invitation"] = function(make)
		local Shape = make.Shape
		local letter = Shape.box(V(2.6, 1.9, 0.5), { round = 0.16, steps = 1, colour = CREAM })
			:Move(0, 0.95, 0)
		letter:Add(
			Shape.slab(
				{ { -1.22, 1.86 }, { 0, 1.08 }, { 1.22, 1.86 } },
				0.14,
				{ round = 0.05, steps = 1, colour = 0xFFDCA8 }
			),
			0,
			0,
			0.27
		)
		letter:Add(Shape.slab(heart(0.62), 0.16, { round = 0.06, steps = 1, colour = RED }), 0, 1.13, 0.4)
		local small = Shape.new()
		for i = 0, 5 do
			local x = -1.05 + i * 0.38
			small:Add(
				patch(
					Shape,
					{ { x, 0.08 }, { x + 0.18, 0.08 }, { x + 0.28, 0.26 }, { x + 0.1, 0.26 } },
					if i % 2 == 0 then RED else BLUE
				),
				0,
				0,
				0.262
			)
		end
		for _, side in { -1, 1 } do
			for i = 0, 2 do
				local x, y = side * 1.1 - 0.08, 0.42 + i * 0.36
				small:Add(
					patch(
						Shape,
						{ { x, y }, { x + 0.16, y + 0.1 }, { x + 0.16, y + 0.28 }, { x, y + 0.18 } },
						if (i + (if side < 0 then 0 else 1)) % 2 == 0 then BLUE else RED
					),
					0,
					0,
					0.262
				)
			end
		end
		for _, side in { -1, 1 } do
			small:Add(Bits.arc(Shape, 0.42, -0.17, 0.08, INK), side * 0.4, 0.82, 0.29)
			small:Add(
				Bits.line(Shape, { { 0, 0 }, { side * 0.12, -0.08 } }, 0.05, INK),
				side * 0.58,
				0.76,
				0.29
			)
			small:Add(Bits.disc(Shape, 0.3, 0.19, Bits.CHEEK, 10), side * 0.7, 0.56, 0.28)
		end
		small:Add(Bits.disc(Shape, 0.17, 0.2, INK, 10), 0, 0.55, 0.29)
		small:Add(ball(Shape, 0.46, 0.46, 0.4, 0xB8E8FF, 2), 0.27, 0.42, 0.42)
		small:Add(Bits.disc(Shape, 0.11, 0.13, WHITE, 8), 0.19, 0.5, 0.64)
		return toon(make, letter, small, 2, 0.065)
	end,
	-- The right wing; turned half round about y it is the left one. It flaps about z; its middle is the origin, and it sits
	-- on the envelope at { 1.2, 1.2, -0.08 } and { -1.2, 1.2, -0.08 }.
	["toon/made_invitation_top"] = function(make)
		local Shape = make.Shape
		local wing = Shape.slab({
			{ -0.08, -0.2 },
			{ 0.52, -0.2 },
			{ 0.64, 0.04 },
			{ 1.04, 0.02 },
			{ 1.12, 0.32 },
			{ 1.5, 0.38 },
			{ 1.5, 0.66 },
			{ 1.82, 0.84 },
			{ 1.68, 1.14 },
			{ 1.04, 1.08 },
			{ 0.46, 0.8 },
			{ -0.08, 0.24 },
		}, 0.2, { round = 0.07, steps = 1, colour = WHITE })
		wing:Split(function(x, y)
			return x + 0.7 * y - 1.62
		end, 0x8FD6FF)
		local small = Shape.new()
		for _, z in { -0.108, 0.108 } do
			for _, at in { { 0.52, 0.04 }, { 1.04, 0.32 } } do
				small:Add(
					Bits.line(
						Shape,
						{ { at[1] - 0.34, at[2] + 0.12 }, { at[1], at[2] + 0.04 } },
						0.055,
						0x5AA9E6
					),
					0,
					0,
					z
				)
			end
		end
		return toon(make, wing, small, 2, 0.065)
	end,

	-- Three parcels in a leaning stack; somebody has posted itself in the middle one and its tail did not fit.
	["toon/made_parcels"] = function(make)
		local Shape = make.Shape
		local stack, small = Shape.new(), Shape.new()
		-- width, height, depth, at height, turned, moved, paper, string
		for i, row in
			{
				{ 2.5, 1.15, 1.8, 0.575, -4, 0, RED, CREAM },
				{ 1.95, 0.95, 1.5, 1.61, 15, -0.12, BLUE, YELLOW },
				{ 1.25, 0.85, 1.15, 2.49, -16, 0.08, YELLOW, RED },
			}
		do
			local wide, tall, deep, y, turn, x = row[1], row[2], row[3], row[4], row[5], row[6]
			local parcel = Shape.box(V(wide, tall, deep), { round = 0.12, steps = 1, colour = row[7] })
			parcel:Add(Shape.box(V(0.24, tall + 0.08, deep + 0.08), { colour = row[8] }))
			if i == 1 then
				parcel:Add(Shape.box(V(wide + 0.08, 0.22, deep + 0.05), { colour = row[8] }), 0, -0.1, 0)
			end
			stack:Add(parcel:Turn(0, turn, 0), x, y, 0)
			local drawn = Shape.new()
			if i == 1 then
				-- the label and the stamp
				drawn:Add(rect(Shape, 0.78, 0.5, WHITE), -0.66, 0.2, 0)
				for k = 0, 1 do
					drawn:Add(rect(Shape, 0.5, 0.055, 0x8D99BD), -0.7, 0.27 - k * 0.15, 0.012)
				end
				drawn:Add(rect(Shape, 0.48, 0.52, WHITE), 0.74, 0.2, 0)
				drawn:Add(
					Shape.slab(heart(0.34), 0.03, { colour = PINK }):Calm(0.95):Minor(),
					0.74,
					0.19,
					0.025
				)
			elseif i == 2 then
				-- air holes
				for _, at in { { -0.62, 0.12 }, { -0.4, -0.12 }, { -0.66, -0.2 } } do
					drawn:Add(Bits.disc(Shape, 0.18, 0.18, INK, 9), at[1], at[2], 0)
				end
			end
			small:Add(drawn:Move(0, 0, deep / 2 + 0.012):Turn(0, turn, 0), x, y, 0)
		end
		for _, side in { -1, 1 } do
			stack:Add(
				ball(Shape, 0.6, 0.34, 0.3, RED, 2):Turn(0, 0, side * 28),
				0.08 + side * 0.27,
				3.05,
				0.1
			)
		end
		stack:Add(ball(Shape, 0.26, 0.28, 0.3, RED, 1), 0.08, 2.98, 0.12)
		local tail = Shape.tube({
			{ 0.75, 1.45, 0.2 },
			{ 1.35, 1.4, 0.35 },
			{ 1.68, 1.78, 0.38 },
			{ 1.58, 2.3, 0.38 },
			{ 1.28, 2.42, 0.38 },
		}, { 0.19, 0.17, 0.14 }, { sides = 7, smooth = 1, colour = ORANGE })
		tail:Split(function(x, y)
			return math.sin((x + y) * 8) - 0.55
		end, CREAM)
		stack:Add(tail)
		return toon(make, stack, small, 2, 0.07)
	end,

	-- A chest that flies with its ears, on four brass feet, its tongue hanging out, a hat it caught on one tooth. The lid
	-- with its eyes is made_chest_top.
	["toon/made_chest"] = great(function(make)
		local Shape = make.Shape
		local chest = Shape.box(V(6, 3.2, 4.2), { round = 0.45, steps = 1, colour = WOOD }):Move(0, 2.1, 0)
		chest:Add(Shape.box(V(6.25, 0.45, 4.45), { round = 0.14, steps = 1, colour = GOLD }), 0, 3.55, 0)
		for _, side in { -1, 1 } do
			chest:Add(
				Shape.box(V(0.6, 3.3, 4.36), { round = 0.12, steps = 1, colour = GOLD }),
				side * 2.05,
				2.08,
				0
			)
			for _, deep in { -1, 1 } do
				chest:Add(
					Shape.lathe(
						{ { 0.55, 0 }, { 0.68, 0.35 }, { 0.45, 0.8 } },
						{ sides = 9, colour = 0xE8A020 }
					),
					side * 2.3,
					0,
					deep * 1.45
				)
			end
			-- the ears it flies with
			chest:Add(Shape.tube({
				{ side * 2.8, 2.4, -0.2 },
				{ side * 3.5, 3.2, -0.2 },
				{ side * 4.15, 4.2, -0.2 },
				{ side * 4.72, 5.9, -0.2 },
				{ side * 4.55, 7.55, -0.2 },
			}, function(t)
				return 0.45 + 0.95 * math.sin(t * 2.6)
			end, { sides = 7, smooth = 1, flat = 0.34, up = V(0, 0, 1), colour = WOOD }))
			chest:Add(
				Shape.tube(
					{ { side * 3.7, 3.85, 0.18 }, { side * 4.5, 5.55, 0.18 }, { side * 4.55, 7.05, 0.18 } },
					function(t)
						return 0.3 + 0.55 * math.sin(t * 2.7)
					end,
					{ sides = 5, smooth = 1, flat = 0.3, up = V(0, 0, 1), colour = PINK }
				)
			)
		end
		-- the maw, its lower teeth and the tongue
		chest:Add(Shape.box(V(5.5, 0.12, 3.7), { colour = MAW }), 0, 3.8, 0)
		local tooth = Shape.lathe({ { 0.34, 0 }, { 0, 0.68 } }, { sides = 6, colour = WHITE })
		for _, x in { -2.55, -1.75, -0.95, -0.15, 2.65 } do
			chest:Add(tooth, x, 3.74, 1.9)
		end
		chest:Add(
			Shape.tube(
				{ { 1.2, 3.75, 0.3 }, { 1.25, 4.05, 1.85 }, { 1.3, 3.65, 2.55 }, { 1.4, 2.35, 2.55 } },
				{ 0.6, 0.75, 0.72 },
				{ sides = 7, smooth = 1, flat = 0.34, up = V(0, 0, 1), colour = 0xFF6F91 }
			)
		)
		-- the lock
		chest:Add(
			Shape.box(V(1.25, 1.35, 0.3), { round = 0.14, steps = 1, colour = GOLD }),
			-0.85,
			2.35,
			2.16
		)
		-- the hat
		local hat = Shape.lathe(
			{ { 0.82, 0 }, { 0.8, 0.14 }, { 0.46, 0.18 }, { 0.52, 0.95 }, { 0, 0.98 } },
			{ sides = 12, colour = PURPLE }
		)
		hat:Split(function(_, y)
			return math.min(y - 0.19, 0.46 - y)
		end, RED)
		chest:Add(hat:Turn(12, 0, 24), -1.7, 4.2, 2)
		local small = Shape.new()
		small:Add(Bits.disc(Shape, 0.4, 0.42, INK, 10), -0.85, 2.52, 2.33)
		small:Add(rect(Shape, 0.17, 0.46, INK), -0.85, 2.2, 2.33)
		for _, y in { 1.35, 2.55 } do
			small:Add(rect(Shape, 1.6, 0.09, 0x9A5220), 0.6, y, 2.115)
		end
		small:Add(Bits.line(Shape, { { 0, 0.55 }, { 0.04, -0.45 } }, 0.09, 0xD9466F), 1.36, 2.9, 2.86)
		return toon(make, chest, small, 6, 0.14)
	end),
	-- The jaw: the lid with the eyes. It turns about x (negative opens); its middle is the origin, the hinge at
	-- { 0, 3.75, -2.1 }. Closed it lies flat on the chest.
	["toon/made_chest_top"] = great(function(make)
		local Shape = make.Shape
		local function arch(wide: number, tall: number, thick: number, colour: number, from: number)
			local outline = {}
			for i = 0, 10 do
				local a = i / 10 * math.pi
				outline[i + 1] = { -(2.1 - wide * math.cos(a)), from + tall * math.sin(a) }
			end
			return Shape.slab(
				outline,
				thick,
				{ round = math.min(0.25, thick / 2), steps = 1, colour = colour }
			)
				:Turn(0, 90, 0)
		end
		local lid = arch(2.15, 2.1, 6.15, WOOD, 0)
		for _, side in { -1, 1 } do
			lid:Add(arch(2.27, 2.22, 0.62, GOLD, 0.03), side * 2.3, 0, 0)
			lid:Add(orb(Shape, 1.6, 1.7, 1.45, WHITE), side * 1.05, 1.95, 3.35)
		end
		lid:Add(Shape.box(V(5.5, 0.12, 3.7), { colour = MAW }), 0, -0.03, 2.1)
		local tooth = Shape.lathe({ { 0, -0.68 }, { 0.34, 0 } }, { sides = 6, colour = WHITE })
		for _, x in { -2.45, -1.5, -0.45, 0.55, 2.5 } do
			lid:Add(tooth, x, -0.02, 3.85)
		end
		local small = Shape.new()
		-- it has seen the hat
		for _, side in { -1, 1 } do
			local x = side * 1.05 - 0.2
			Bits.on(lid, Bits.disc(Shape, 0.68, 0.84, INK, 14), x, 1.82, small, 0.04, true)
			small:Add(Bits.disc(Shape, 0.26, 0.3, WHITE, 8), x - 0.1, 2.02, 4.16)
			small:Add(
				Bits.line(Shape, { { -0.6, side * -0.16 }, { 0.6, side * 0.16 } }, 0.22, INK),
				side * 1.05,
				2.76,
				3.6
			)
		end
		return toon(make, lid, small, 6, 0.14, true)
	end),

	-- A house that comes along: pulled up with its lawn (and a carrot), hanging on three balloons, a rope ladder down to
	-- the ground and one sock still on the line.
	["toon/made_camp"] = great(function(make)
		local Shape = make.Shape
		local camp = Shape.lathe(
			{ { 0, 1 }, { 0.85, 1.12 }, { 1.8, 1.55 }, { 2.25, 2.05 } },
			{ sides = 14, colour = BARK }
		)
		camp:Add(
			Shape.lathe(
				{ { 2.2, 1.95 }, { 2.48, 2.15 }, { 2.25, 2.4 }, { 0, 2.48 } },
				{ sides = 14, colour = GREEN }
			)
		)
		camp:Add(Shape.box(V(2.6, 1.9, 2.2), { round = 0.16, steps = 1, colour = CREAM }), 0, 3.38, -0.1)
		camp:Add(
			Shape.slab(
				{ { -1.75, 0 }, { 1.75, 0 }, { 0, 1.55 } },
				2.6,
				{ round = 0.14, steps = 1, colour = RED }
			),
			0,
			4.22,
			-0.1
		)
		camp:Add(
			Shape.box(V(0.52, 1.1, 0.52), { round = 0.08, steps = 1, colour = 0xC9602F }),
			0.9,
			5.1,
			-0.5
		)
		-- the carrot and the roots that came along
		camp:Add(
			Shape.tube(
				{ { 0.5, 1.45, 0.7 }, { 0.72, 0.15, 0.9 } },
				{ 0.36, 0.04 },
				{ sides = 8, colour = ORANGE }
			)
		)
		for _, root in { { -1, 1.45, -0.55, 0.45 }, { -0.25, 1.2, -0.5, 0.55 } } do
			camp:Add(
				Shape.tube(
					{ { root[1], root[2], 0.7 }, { root[3] - 0.3, root[4], 0.9 } },
					{ 0.13, 0.04 },
					{ sides = 4, colour = 0x8A5230 }
				)
			)
		end
		-- the rope ladder
		for _, x in { -1.85, -1.1 } do
			camp:Add(
				Shape.tube(
					{ { x, 2.3, 1.5 }, { x, 2.25, 2.15 }, { x, 0.08, 2.2 } },
					0.08,
					{ sides = 4, smooth = 1, colour = 0xD9A868 }
				)
			)
		end
		for _, y in { 0.4, 0.95, 1.5, 2.05 } do
			camp:Add(Shape.tube({ { -1.85, y, 2.2 }, { -1.1, y, 2.2 } }, 0.1, { sides = 4, colour = BARK }))
		end
		-- the washing line with the sock
		camp:Add(Shape.tube({ { 2.1, 2.3, 0.9 }, { 2.1, 3.75, 0.9 } }, 0.09, { sides = 5, colour = BARK }))
		camp:Add(
			Shape.tube({ { 1.25, 3.7, 0.9 }, { 2.1, 3.65, 0.9 } }, 0.045, { sides = 4, colour = 0x8D99BD })
		)
		local sock = Shape.slab({
			{ -0.2, 0 },
			{ -0.2, -0.62 },
			{ -0.04, -0.82 },
			{ 0.36, -0.82 },
			{ 0.38, -0.56 },
			{ 0.16, -0.52 },
			{ 0.16, 0 },
		}, 0.12, { colour = BLUE })
		sock:Split(function(_, y)
			return y + 0.18
		end, YELLOW)
		camp:Add(sock, 1.68, 3.66, 0.96)
		-- three balloons
		for _, row in
			{
				{ -2.35, 6.95, -0.2, RED, -2.15, 2.35 },
				{ 0.1, 8.15, -0.7, YELLOW, 0, 5.65 },
				{ 2.45, 6.8, 0.1, BLUE, 2.2, 2.3 },
			}
		do
			local x, y, z, colour = row[1], row[2], row[3], row[4]
			camp:Add(
				Shape.lathe(
					{ { 0, -1.4 }, { 0.82, -0.98 }, { 1.23, 0.1 }, { 0.98, 0.98 }, { 0, 1.38 } },
					{ sides = 13, colour = colour }
				),
				x,
				y,
				z
			)
			camp:Add(
				Shape.lathe({ { 0.3, 0 }, { 0.08, 0.34 } }, { sides = 8, colour = colour }),
				x,
				y - 1.64,
				z
			)
			camp:Add(
				Shape.tube(
					{ { row[5], row[6], z * 0.3 }, { x, y - 1.55, z } },
					0.055,
					{ sides = 4, colour = CREAM }
				)
			)
		end
		local small = Shape.new()
		for _, at in { { -2.35, 6.95, -0.2 }, { 0.1, 8.15, -0.7 }, { 2.45, 6.8, 0.1 } } do
			small:Add(
				Bits.disc(Shape, 0.34, 0.62, WHITE, 10):Turn(0, 0, -32),
				at[1] - 0.45,
				at[2] + 0.5,
				at[3] + 1.15
			)
		end
		-- door, window with a flower box, the round one in the gable
		small:Add(Bits.arch(Shape, 0.9, 1.35, 0.14, 0x8A5230), -0.55, 2.46, 1.04)
		small:Add(Bits.disc(Shape, 0.13, 0.13, GOLD, 8), -0.3, 3.05, 1.13)
		for _, at in { { 0.6, 3.5, 1.02, 0.95 }, { 0, 4.82, 1.22, 0.66 } } do
			local x, y, z, size = at[1], at[2], at[3], at[4]
			small:Add(Bits.disc(Shape, size, size, BARK, 12), x, y, z)
			small:Add(Bits.disc(Shape, size * 0.74, size * 0.74, 0xFFD968, 12), x, y, z + 0.015)
			small:Add(rect(Shape, size * 0.74, 0.07, BARK), x, y, z + 0.03)
			small:Add(rect(Shape, 0.07, size * 0.74, BARK), x, y, z + 0.045)
		end
		small:Add(Shape.box(V(1.1, 0.24, 0.26), { colour = BARK }), 0.6, 2.92, 1.12)
		for i = -1, 1 do
			small:Add(
				ball(Shape, 0.26, 0.26, 0.26, if i == 0 then YELLOW else PINK, 1),
				0.6 + i * 0.34,
				3.1,
				1.14
			)
		end
		-- smaller, so that the whole is about as high as the other great works
		return toon(make, camp:Scale(0.88), small:Scale(0.88), 6, 0.12, true)
	end),
}
