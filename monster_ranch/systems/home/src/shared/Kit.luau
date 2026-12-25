-- What every ranch has besides what one puts there: its edge, its gate, the little one on the nose of the giant, the village under the doorstep,
-- lanterns for the night and the presents of visitors.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM = Bits.GOLD, Bits.BARK, Bits.CREAM
local RED, BLUE, PINK, WHITE, STONE, GRASS = 0xFF5A5F, 0x3FB4FF, 0xFF9FD0, 0xFFFFFF, 0xB9C4D8, 0x4FBF45

local open = Bits.open

local function toon(make, shape, extra, options)
	local o = options or {}
	o.unit, o.strokes, o.shine, o.line = o.unit or 5, 0, false, o.line or 0.14
	local pieces = make.Craft.toon(shape, o)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local Kit: { [string]: any } = {
	-- The edge, made for 40 studs: stones, grass and flowers in a ring, open towards the gate (+z).
	["toon/home_rim"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local stones, soft = Shape.new(), Shape.new()
			for i = 0, 35 do
				local a = i / 36 * 2 * math.pi
				local off = math.abs((a - math.pi / 2 + math.pi) % (2 * math.pi) - math.pi)
				if off > 0.3 then
					local r = 40 + 0.9 * math.sin(i * 2.7)
					local x, z = math.cos(a) * r, math.sin(a) * r
					if i % 3 == 0 then
						local size = 2.6 + 0.8 * math.sin(i * 1.9)
						stones:Add(
							Bits.pebble(Shape, size, if i % 2 == 0 then STONE else 0xD6DEEC, i),
							x,
							0,
							z
						)
						soft:Add(Bits.tuft(Shape, 1.3, GRASS, 3, i), x * 0.97, 0, z * 0.97)
					elseif i % 3 == 1 then
						soft:Add(Bits.tuft(Shape, 2.2, GRASS, 4, i), x, 0, z)
					else
						soft:Add(Bits.tuft(Shape, 1.5, GRASS, 3, i), x, 0, z)
						soft:Add(
							Bits.flower(Shape, 2, ({ PINK, WHITE, GOLD, BLUE })[i // 3 % 4 + 1])
								:Turn(18, i * 40, 0),
							x,
							1.4,
							z
						)
					end
				end
			end
			return toon(make, stones, soft, { unit = 8 })
		end,
	},

	-- Two crooked trunks with an arch of leaves and a heart; it looks at whoever comes (+z).
	["toon/home_gate"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local gate = Shape.new()
			for _, side in { -1, 1 } do
				gate:Add(Shape.tube({
					{ side * 6, 0, 0 },
					{ side * 6.5, 4, 0.2 },
					{ side * 5.9, 8, 0 },
					{ side * 4.6, 10.6, 0 },
				}, function(t)
					return 1.1 - 0.35 * t
				end, { sides = 10, smooth = 2, cap = "round", colour = BARK }))
				gate:Add(Bits.pebble(Shape, 2.8, STONE, side + 3), side * 6.6, 0, 1)
			end
			gate:Add(Shape.puff({
				{ -5, 10.6, 0, 1.9 },
				{ -2.6, 12, 0, 2.1 },
				{ 0, 12.6, 0, 2.2 },
				{ 2.6, 12, 0, 2.1 },
				{ 5, 10.6, 0, 1.9 },
			}, { detail = 3, blend = 0.3, colour = 0x74DB4C }))
			local soft = Shape.new()
			for i, at in { { -4.4, 11.2, PINK }, { -2, 13, WHITE }, { 2.3, 12.9, GOLD }, { 4.6, 11, PINK } } do
				soft:Add(Bits.flower(Shape, 1.7, at[3]):Turn(80, i * 20, 0), at[1], at[2], 1.75)
			end
			soft:Add(Bits.badge(Shape, "heart", 3, RED, 0.5), 0, 11.4, 2.1)
			for _, side in { -1, 1 } do
				soft:Add(Bits.tuft(Shape, 1.8, GRASS, 5, side), side * 7.2, 0, 1.6)
			end
			return toon(make, gate, soft, { unit = 7 })
		end,
	},

	-- What the steps leave standing (World/Gains): the bell's post and its cup (from its hinge down), the hem made for 40 studs, the flag over the
	-- gate, and the little one who sleeps on his head.
	["toon/home_bell"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		for _, side in { -1, 1 } do
			wood:Add(
				Shape.tube(
					{ { side * 1.9, -1, 0 }, { side * 1.75, 3, 0 }, { side * 1.5, 6.4, 0 } },
					function(t)
						return 0.34 - 0.08 * t
					end,
					{ sides = 7, smooth = 1, cap = "round", colour = BARK }
				)
			)
		end
		wood:Add(Shape.box(V(4.4, 0.5, 0.6), { round = 0.2, steps = 1, colour = BARK }), 0, 6.4, 0)
		local roof = Shape.box(V(2.9, 0.3, 2), { round = 0.1, steps = 1, colour = RED })
		wood:Add(roof:Clone():Turn(0, 0, 28), -1.2, 7.2, 0)
		wood:Add(roof:Turn(0, 0, -28), 1.2, 7.2, 0)
		return toon(make, wood, nil, { line = 0.09 })
	end,
	["toon/home_bell_cup"] = function(make)
		local Shape = make.Shape
		local cup =
			open(Shape, { { 1.35, -2.5 }, { 1.05, -2 }, { 0.8, -1 }, { 0.5, -0.4 }, { 0.1, -0.1 } }, GOLD, 16)
		cup:Add(Shape.ball(V(0.7, 0.7, 0.7), 2):Soft(180):Paint(BARK), 0, -2.7, 0)
		return toon(make, cup, nil, { line = 0.09 })
	end,
	["toon/home_hem"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local cloth, thread = Shape.new(), Shape.new()
			local colours =
				{ 0xF0553F, 0x7FE0B0, 0xD98A5A, 0xFF9CC2, 0xA98CF0, 0x7FB4E8, 0xFFD25A, 0xFFC9E6, 0x7D86D8 }
			for i = 0, 53 do
				local a = i / 54 * 360
				if a > 16 and a < 344 then
					local r = math.rad(a)
					local x, z = math.sin(r) * 40, math.cos(r) * 40
					cloth:Add(
						Shape.box(V(4.5, 0.5, 3.2), { colour = colours[i % 9 + 1] }):Turn(0, a, 0),
						x,
						-0.02 + 0.05 * (i % 2),
						z
					)
					thread:Add(
						Shape.box(V(0.2, 0.14, 1.5), { colour = CREAM }):Turn(0, a + 3.33, 0),
						math.sin(r + math.rad(3.33)) * 40,
						0.3,
						math.cos(r + math.rad(3.33)) * 40
					)
				end
			end
			return toon(make, cloth, thread, { unit = 8 })
		end,
	},
	["toon/home_flag"] = function(make)
		local Shape = make.Shape
		local pole = Shape.tube(
			{ { 0, -1, 0 }, { 0, 4, 0 }, { 0, 8.6, 0 } },
			0.26,
			{ sides = 7, smooth = 1, cap = "round", colour = BARK }
		)
		pole:Add(Shape.ball(V(1, 1, 1), 2):Soft(180):Paint(GOLD), 0, 8.9, 0)
		local cloth = Shape.new()
		for i = 0, 5 do -- it hangs in a wave
			cloth:Add(
				Shape.box(V(1.15, 4.2 - 0.18 * i, 0.22), { colour = if i % 2 == 0 then PINK else CREAM })
					:Turn(0, if i % 2 == 0 then 14 else -14, 0),
				0.75 + i * 1.08,
				6 - 0.12 * i,
				0
			)
		end
		return toon(make, pole, cloth, { line = 0.09 })
	end,
	["toon/home_little"] = function(make)
		local Shape = make.Shape
		local fur, cream, rose = 0x35B8A6, 0xFFF0CF, 0xFF8FA6 -- the colours of the large one (walk, Head)
		-- Curled up: a ball of fur with moss on its back, the head on both paws, ears hanging down to them.
		local body = Shape.ball(V(4.4, 3, 4.6), 3):Soft(180):Paint(fur):Move(0, 1.4, -1.6)
		body:Split(function(x, y, z)
			return y - 2.1 + 0.3 * math.sin(x * 3) + 0.2 * math.sin(z * 4)
		end, GRASS)
		local head = Shape.ball(V(3.6, 2.9, 3), 3):Soft(180):Paint(fur):Move(0, 1.7, 1)
		body:Add(head)
		body:Add(Shape.ball(V(2.3, 1.3, 1.5), 2):Soft(180):Paint(cream), 0, 1.05, 2.1)
		local face = Shape.new()
		for _, side in { -1, 1 } do -- asleep
			face = Bits.on(head, Bits.arc(Shape, 1, -0.32, 0.17), side * 0.86, 2, face, 0.05)
			body:Add(Shape.ball(V(1.1, 0.8, 1.6), 2):Soft(180):Paint(0x5CD0BD), side * 1.1, 0.36, 2.2)
			body:Add(
				Shape.ball(V(0.7, 2.5, 1.3), 2):Soft(180):Paint(fur):Turn(0, 0, side * 14),
				side * 1.95,
				1.5,
				0.9
			)
			face:Add(
				Shape.ball(V(0.3, 1.8, 0.9), 2):Soft(180):Paint(rose):Turn(0, 0, side * 14),
				side * 2.22,
				1.42,
				1.05
			)
		end
		face:Add(Shape.ball(V(0.8, 0.5, 0.45), 2):Soft(180):Paint(rose), 0, 1.6, 2.75)
		for i = -1, 1 do
			face:Add(Bits.tuft(Shape, 1, GRASS, 3, i + 5), i * 0.7, 3, 0.8)
		end
		return toon(make, body, face, { unit = 3, line = 0.08 })
	end,
	-- The letterbox at the gate, and its flag by itself, made around its hinge (World/Box).
	["toon/home_box"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, -1, 0 }, { 0.1, 2, 0 }, { 0, 3.6, 0 } },
			0.38,
			{ sides = 7, smooth = 1, cap = "round", colour = BARK }
		)
		local box = Shape.box(V(2.3, 1.9, 3.2), { round = 0.85, steps = 2, colour = RED }):Move(0, 4.4, 0)
		local slot = Shape.box(V(1.5, 0.3, 0.2), { round = 0.08, steps = 1, colour = 0x4A2A3A })
			:Move(0, 4.6, 1.58)
		for _, side in { -1, 1 } do
			slot:Add(Shape.ball(V(0.34, 0.42, 0.2), 2):Paint(0x2B2038):Move(side * 0.5, 5.02, 1.5))
		end
		post:Add(box)
		return toon(make, post, slot, { line = 0.09 })
	end,
	["toon/home_box_flag"] = function(make)
		local Shape = make.Shape
		local flag = Shape.box(V(0.2, 2.2, 0.26), { round = 0.08, steps = 1, colour = CREAM }):Move(0, 1.1, 0)
		flag:Add(Shape.box(V(0.22, 0.9, 1.2), { round = 0.1, steps = 1, colour = GOLD }):Move(0, 1.8, 0.6))
		return toon(make, flag, nil, { line = 0.07 })
	end,
	-- Her washing line: two posts and a rope (Rules.ROPE); the nightcaps on it belong to caps.
	["toon/home_line"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		local rope = {}
		for _, side in { -1, 1 } do
			wood:Add(
				Shape.tube(
					{ { side * 9.1, -1.5, 0 }, { side * 8.9, 3, 0 }, { side * 8.6, 6.9, 0 } },
					function(t)
						return 0.42 - 0.12 * t
					end,
					{ sides = 7, smooth = 1, cap = "round", colour = BARK }
				)
			)
		end
		for i = -4, 4 do
			local u = i / 4
			table.insert(rope, { u * 8.7, 6.25 - 0.9 * (1 - u * u), 0 })
		end
		return toon(
			make,
			wood,
			Shape.tube(rope, 0.1, { sides = 5, smooth = 1, colour = CREAM }),
			{ line = 0.09 }
		)
	end,
	-- His sign: two posts and a cloth of paper; what is on it draws World/Sign.
	["toon/home_sign"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		for _, side in { -1, 1 } do
			wood:Add(
				Shape.tube(
					{ { side * 3.5, -1, 0 }, { side * 3.35, 4, 0 }, { side * 3.6, 8, 0 } },
					0.34,
					{ sides = 7, smooth = 1, cap = "round", colour = BARK }
				)
			)
		end
		wood:Add(Shape.box(V(7.6, 0.5, 0.6), { round = 0.2, steps = 1, colour = BARK }), 0, 7.6, 0)
		local paper = Shape.box(V(6.8, 5, 0.3), { round = 0.12, steps = 1, colour = CREAM }):Move(0, 5, 0.15)
		return toon(make, wood, paper, { line = 0.09 })
	end,

	-- Under a plank by the gate somebody lives: three houses as high as a teacup, a street, a washing line.
	["toon/home_village"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plank = Shape.box(V(7.4, 0.7, 4.2), { round = 0.3, steps = 1, colour = BARK })
				:Move(0, 3.6, 0)
			for _, x in { -3.2, 3.2 } do
				for _, z in { -1.6, 1.6 } do
					plank:Add(open(Shape, { { 0.42, 0 }, { 0.34, 1.6 }, { 0.42, 3.4 } }, STONE, 8), x, 0, z)
				end
			end
			local small = Shape.new()
			for i, at in { { -1.9, -0.7, RED }, { 0.1, -1.1, BLUE }, { 2, -0.6, GOLD } } do
				local house = open(Shape, { { 0.62, 0 }, { 0.7, 0.5 }, { 0.55, 1.1 } }, CREAM, 12)
				house:Add(
					Bits.pot(
						Shape,
						{ { 0, 1.9 }, { 0.5, 1.6 }, { 0.95, 1.05 }, { 0.8, 0.95 }, { 0, 1 } },
						at[3],
						12,
						{ smooth = 1 }
					)
				)
				local face = Shape.new()
				Bits.on(house, Bits.disc(Shape, 0.34, 0.55, BARK, 8), -0.12, 0.3, face, 0.03)
				Bits.on(house, Bits.disc(Shape, 0.24, 0.24, 0xFFF1A8, 8), 0.3, 0.72, face, 0.03)
				house:Add(face)
				plank:Add(house:Scale(1 + 0.12 * math.sin(i * 2)), at[1], 0, at[2])
			end
			small:Add(Bits.line(Shape, { { -2, 1.9, 0.5 }, { 0, 1.6, 0.6 }, { 2, 1.9, 0.5 } }, 0.06))
			for i, x in { -1.2, -0.3, 0.6, 1.3 } do
				small:Add(
					Bits.disc(Shape, 0.4, 0.5, ({ PINK, WHITE, BLUE, GOLD })[i], 6),
					x,
					1.42 + 0.06 * math.abs(x),
					0.62
				)
			end
			for i, at in { { 3.9, 1.6 }, { -3.9, 1.7 }, { -3.8, -1.6 } } do
				small:Add(Bits.tuft(Shape, 1.2, GRASS, 4, i), at[1], 0, at[2])
			end
			return toon(make, plank, small, { unit = 4, line = 0.09 })
		end,
	},

	-- What those under the plank build onto it (shared/Tiny), and the suitcase of whoever has no home yet.
	["toon/home_tiny_case"] = function(make)
		local Shape = make.Shape
		local case = Shape.box(V(0.95, 0.72, 0.36), { round = 0.14, steps = 2, colour = RED })
			:Move(0, 0.42, 0)
		local soft = Shape.new()
		for _, x in { -0.28, 0.28 } do
			soft:Add(
				Shape.box(V(0.1, 0.76, 0.4), { round = 0.04, steps = 1, colour = GOLD }):Move(x, 0.42, 0)
			)
		end
		soft:Add(
			Shape.tube(
				{ { -0.18, 0.76, 0 }, { -0.12, 0.96, 0 }, { 0.12, 0.96, 0 }, { 0.18, 0.76, 0 } },
				0.05,
				{ sides = 5, smooth = 1, colour = BARK }
			)
		)
		return toon(make, case, soft, { unit = 1, line = 0.05 })
	end,
	["toon/home_tiny_ladder"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		for _, x in { -0.5, 0.5 } do
			wood:Add(
				Shape.tube(
					{ { x, 0, 1.5 }, { x, 4.5, -0.1 } },
					0.1,
					{ sides = 5, cap = "round", colour = GOLD }
				)
			)
		end
		for i = 1, 7 do
			local y = i * 0.56
			local z = 1.5 - 1.6 * y / 4.5
			wood:Add(
				Shape.tube(
					{ { -0.5, y, z }, { 0.5, y, z } },
					0.08,
					{ sides = 5, cap = "round", colour = CREAM }
				)
			)
		end
		return toon(make, wood, nil, { unit = 2, line = 0.05 })
	end,
	-- From the board (its end at the origin) in a bow down to a stone at -x.
	["toon/home_tiny_bridge"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		local function at(u: number): (number, number)
			return -4.6 * u, 1.1 * math.sin(u * math.pi) - 2.9 * u
		end
		for i = 0, 11 do
			local x, y = at((i + 0.5) / 12)
			local x2, y2 = at((i + 0.6) / 12)
			wood:Add(Shape.box(
				V(0.34, 0.14, 1.3),
				{ colour = if i % 2 == 0 then BARK else GOLD } -- a plank as large as a finger: nobody sees a round edge
			)
				:Turn(0, 0, math.deg(math.atan2(y2 - y, x2 - x)))
				:Move(x, y, 0))
		end
		for _, z in { -0.62, 0.62 } do
			local rail = {}
			for i = 0, 6 do
				local x, y = at(i / 6)
				table.insert(rail, { x, y + 0.62, z })
			end
			wood:Add(Shape.tube(rail, 0.06, { sides = 5, smooth = 1, cap = "round", colour = RED }))
		end
		wood:Add(Bits.pebble(Shape, 2.1, STONE, 3), -5, -3.9, 0)
		return toon(make, wood, nil, { unit = 3, line = 0.05 })
	end,
	-- Seven paper lanterns before the board, from post to post.
	["toon/home_tiny_string"] = function(make)
		local Shape = make.Shape
		local wood = Shape.new()
		for _, x in { -3.4, 3.4 } do
			wood:Add(
				Shape.tube(
					{ { x, 0, 1.9 }, { x, 2.2, 1.9 } },
					0.1,
					{ sides = 5, cap = "round", colour = BARK }
				)
			)
		end
		local function sag(x: number): number
			return 2.1 - 0.9 * (1 - (x / 3.4) ^ 2)
		end
		local line = {}
		for i = -6, 6 do
			table.insert(line, { i * 3.4 / 6, sag(i * 3.4 / 6), 1.9 })
		end
		wood:Add(Shape.tube(line, 0.04, { sides = 4, smooth = 1, colour = BARK }))
		local pieces = toon(make, wood, nil, { unit = 3, line = 0.04 })
		local glow = Shape.new()
		for i = -3, 3 do
			local x = i * 0.92
			glow:Add(
				Shape.ball(V(0.46, 0.54, 0.46), 2):Paint(({ 0xFFD66B, 0xFF9FD0, 0x9FE3FF })[(i + 3) % 3 + 1]),
				x,
				sag(x) - 0.3,
				1.9
			)
		end
		table.insert(pieces, make.Craft.lamp(glow, { depth = 0.2 }))
		return pieces
	end,
	["toon/home_lantern"] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, 0, 0 }, { 0.1, 1.6, 0 }, { 0, 2.8, 0 }, { 0.5, 3.4, 0 }, { 1, 3.2, 0 } },
			0.16,
			{ sides = 6, smooth = 1, cap = "round", colour = BARK }
		)
		local pieces = toon(make, post, nil, { line = 0.07 })
		local glow = open(
			Shape,
			{ { 0, 0 }, { 0.42, 0.15 }, { 0.5, 0.6 }, { 0.36, 1 }, { 0, 1.1 } },
			0xFFD66B,
			10
		):Move(1, 2.05, 0)
		table.insert(pieces, make.Craft.lamp(glow, { depth = 0.2 }))
		return pieces
	end,

	-- Over the head of a friend (World/Beacons): a lantern with a heart on every side, made around its middle.
	["toon/home_beacon"] = function(make)
		local Shape = make.Shape
		local cap = open(Shape, { { 0.72, 0.55 }, { 0.4, 0.95 }, { 0.08, 1.1 } }, RED, 12)
		cap:Add(open(Shape, { { 0.4, -0.85 }, { 0.6, -0.55 } }, RED, 12))
		local pieces = toon(make, cap, nil, { line = 0.07 })
		local glow = open(Shape, { { 0.5, -0.6 }, { 0.78, -0.1 }, { 0.62, 0.55 } }, 0xFFD66B, 12)
		table.insert(pieces, make.Craft.lamp(glow, { depth = 0.2 }))
		return pieces
	end,

	["toon/home_present"] = function(make)
		local Shape = make.Shape
		local box = Shape.box(V(1.5, 1.1, 1.5), { round = 0.16, steps = 1, colour = PINK }):Move(0, 0.55, 0)
		box:Add(Shape.box(V(1.62, 0.3, 1.62), { round = 0.1, steps = 1, colour = RED }), 0, 1.08, 0)
		box:Add(Shape.box(V(0.34, 1.26, 1.66), { round = 0.04, steps = 1, colour = GOLD }), 0, 0.62, 0)
		box:Add(Bits.bow(Shape, 1.3, GOLD), 0, 1.4, 0)
		return toon(make, box, nil, { line = 0.07 })
	end,
}

-- A bell flower as high as a house, in the colours of the nine lands: { petal, inside, stalk }.
local BLOOMS: { [string]: { number } } = {
	toon = { 0xFF5A5F, 0xFFD23F, 0x4FBF45 },
	jelly = { 0xFF7AC6, 0xFFE3F4, 0x35C7B4 },
	clay = { 0xE8794A, 0xFFD9A8, 0x8A9A46 },
	plush = { 0xB79CF2, 0xFFF3E0, 0x7CBF8E },
	foil = { 0x4F8DF5, 0xF4F8FF, 0x3AA6A0 },
	painted = { 0xF2A33A, 0x3B6FD4, 0x3F8F5B },
	film = { 0x5B5F77, 0xF6E7C1, 0x7D8593 },
	fluff = { 0xBFE6FF, 0xFFFFFF, 0x8FCF9B },
	moon = { 0x6C5CE0, 0xFFF1A8, 0x5AA0C8 },
}
for land, colour in BLOOMS do
	Kit[land .. "/home_bloom_" .. land] = function(make)
		local Shape = make.Shape
		local stalk = Shape.tube(
			{ { 0, 0, 0 }, { 0.5, 3, 0 }, { 0.2, 6, 0 }, { -0.9, 8.4, 0 }, { -2.2, 8.4, 0 } },
			function(t)
				return 0.42 - 0.16 * t
			end,
			{ sides = 8, smooth = 2, cap = "round", colour = colour[3] }
		)
		for i, side in { 1, -1 } do
			stalk:Add(
				Shape.ball(V(3, 0.35, 1.3), 2)
					:Soft(180)
					:Paint(colour[3])
					:Move(1.5 * side, 0, 0)
					:Turn(0, 0, 24 * side),
				0.3,
				1.2 + 0.9 * i,
				0
			)
		end
		-- The bell hangs from the tip, open below.
		local bell = Bits.pot(Shape, {
			{ 0, 0 },
			{ 0.7, -0.15 },
			{ 1.25, -1 },
			{ 1.4, -2.2 },
			{ 2.1, -3.2 },
			{ 1.7, -3.1 },
			{ 1.1, -2 },
			{ 0, -1.2 },
		}, colour[1], 16, { smooth = 1 })
		stalk:Add(bell, -2.4, 8.5, 0)
		local soft = Shape.new()
		soft:Add(Shape.ball(V(0.8, 0.8, 0.8), 2):Soft(180):Paint(colour[2]), -2.4, 5.4, 0)
		soft:Add(Bits.tuft(Shape, 1.5, colour[3], 5, 3), 0, 0, 0)
		return toon(make, stalk, soft, { unit = 4, line = 0.12 })
	end
end

-- Golden thread: what sews two houses together, seven stitches in a bow over the gap; and the arch one walks through inside.
Kit["toon/home_stitches"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	for index = 0, 6 do
		local a = math.rad(8 + index * 164 / 6)
		local lean = if index % 2 == 0 then 0.35 else -0.35
		out:Add(
			Shape.tube(
				{ { -lean, 0, -2.2 }, { 0, 0.35, 0 }, { lean, 0, 2.2 } },
				0.24,
				{ sides = 6, smooth = 1, cap = "round", colour = GOLD }
			),
			math.cos(a) * 3,
			math.sin(a) * 3,
			0
		)
	end
	return toon(make, out, nil, { line = 0.06 })
end

-- Ten studs of the rope behind a tower, with a knot for every hand.
Kit["toon/home_rope"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(
		Shape.tube(
			{ { 0, 0, 0 }, { 0.12, 5, 0 }, { 0, 10, 0 } },
			0.24,
			{ sides = 6, smooth = 2, colour = CREAM }
		),
		0,
		0,
		0
	)
	for index = 0, 3 do
		out:Add(Shape.ball(V(1, 0.8, 1), 2):Soft(180):Paint(GOLD), 0, 1.25 + index * 2.5, 0)
	end
	return toon(make, out, nil, { line = 0.06 })
end

-- In the cake: a staircase of wafers along the wall, and somebody has eaten the middle of it. What they lost lies below.
Kit["toon/home_stairs_eaten"] = function(make)
	local Shape = make.Shape
	local out = Shape.new()
	local function on(deg: number, r: number): (number, number)
		return math.sin(math.rad(deg)) * r, math.cos(math.rad(deg)) * r
	end
	for i = 0, 9 do
		local deg, high = 262 - i * 17, 1.2 + i * 1.15
		if i ~= 5 and i ~= 6 then
			local bitten = i == 4 or i == 7
			local step = Shape.box(
				V(if bitten then 1.5 else 2.7, 0.45, 1.7),
				{ round = 0.1, steps = 1, colour = 0xE0A256 }
			)
			step:Add(Shape.box(V(if bitten then 1.4 else 2.6, 0.18, 1.6), { colour = 0xFFF1D6 }), 0, 0.3, 0)
			local x, z = on(deg + (if i == 4 then 3.4 elseif i == 7 then -3.4 else 0), 9.1)
			out:Add(step:Turn(0, deg, 0), x, high, z)
		end
	end
	for i, crumb in
		{ { 178, 7.4, 0.5 }, { 170, 8.4, 0.34 }, { 187, 8.6, 0.42 }, { 164, 7.2, 0.26 }, { 181, 6.1, 0.24 } }
	do
		local x, z = on(crumb[1], crumb[2])
		out:Add(
			Shape.box(V(crumb[3] * 2, crumb[3], crumb[3] * 1.5), { colour = 0xE0A256 }):Turn(0, i * 50, 0),
			x,
			crumb[3] / 2,
			z
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

Kit["toon/home_arch"] = function(make)
	local Shape = make.Shape
	local out = Bits.arch(Shape, 4.4, 5, 0.5, GOLD)
	return toon(make, out, nil, { line = 0.07 })
end

-- The three lanterns at the gate: a hammer day, a feast, a night. The glass is a piece of its own, dull while nothing is kept in it.
local MOODS = { { 0x7FD8FF, 0x3A8DDE }, { 0xFF9CC8, 0xE8487F }, { 0xFFE08A, 0x6C5CE0 } }
for n, colour in MOODS do
	Kit["toon/home_mood_" .. n] = function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { 0, 0, 0 }, { 0.12, 2.4, 0 }, { -0.05, 4.4, 0 } },
			0.2,
			{ sides = 7, smooth = 1, cap = "round", colour = BARK }
		)
		local roof = Bits.pot(
			Shape,
			{ { 0, 1 }, { 0.5, 0.75 }, { 1.15, 0.1 }, { 1.05, -0.05 }, { 0, 0 } },
			colour[2],
			12,
			{
				smooth = 1,
			}
		)
		post:Add(roof, 0, 6.3, 0)
		post:Add(
			Bits.pot(Shape, { { 0, 0 }, { 0.8, 0 }, { 0.9, 0.25 }, { 0, 0.3 } }, colour[2], 12),
			0,
			4.3,
			0
		)
		return toon(make, post, nil, { line = 0.08 })
	end
	for _, lit in { true, false } do
		Kit["toon/home_mood_" .. n .. (if lit then "_lit" else "_dull")] = function(make)
			local Shape = make.Shape
			local glass = Shape.ball(V(1.7, 1.8, 1.7), 3):Soft(180):Paint(if lit then colour[1] else 0xC9C4D8)
			return if lit
				then { make.Craft.lamp(glass, { depth = 0.25 }) }
				else { make.Craft.piece(glass, "SmoothPlastic") }
		end
	end
end

Kit["toon/home_seed"] = function(make)
	local Shape = make.Shape
	local pot =
		open(Shape, { { 0.8, 0 }, { 1.15, 1 }, { 1.4, 1.15 }, { 1.4, 1.45 }, { 1.1, 1.45 } }, 0xE8794A, 14)
	pot:Add(Shape.ball(V(2.1, 0.5, 2.1), 3):Soft(180):Paint(0x7A4A2C), 0, 1.3, 0)
	pot:Add(Shape.ball(V(1.2, 1.6, 1.2), 3):Soft(180):Paint(0x53607A), 0, 2.2, 0)
	local soft = Shape.new()
	for i = 1, 3 do
		soft:Add(Bits.tuft(Shape, 0.8, GRASS, 2, i), 0.5 * math.cos(i * 2.1), 1.5, 0.5 * math.sin(i * 2.1))
	end
	return toon(make, pot, soft, { unit = 3, line = 0.08 })
end

-- ─── What stands and hangs in every house ─────────────────────────────────────────────
-- As long as she has put nothing of her own there. Made once, around its own middle, back to -z; Rooms.nook says where in a room of 20 studs.

Kit["toon/home_shelf"] = function(make)
	local Shape = make.Shape
	local WOOD = 0xC98A4B
	local shelf = Shape.box(V(4.4, 0.35, 1.5), { colour = WOOD })
	for index, colour in { RED, BLUE, GOLD } do
		local cup = open(Shape, { { 0.36, 0 }, { 0.46, 0.7 }, { 0.44, 0.85 } }, colour, 12)
		cup:Add(Shape.tube({ { 0.4, 0.65, 0 }, { 0.75, 0.5, 0 }, { 0.4, 0.2, 0 } }, 0.08, {
			sides = 5,
			smooth = 1,
			colour = colour,
		}))
		shelf:Add(cup, (index - 2) * 1.3, 0.17, 0.1)
	end
	return toon(make, shelf, nil, { unit = 4, line = 0.07 })
end

Kit["toon/home_sill"] = function(make)
	local Shape = make.Shape
	local sill = Shape.box(V(5.4, 0.4, 1.5), { round = 0.14, steps = 1, colour = 0xFFF3DC })
	local green = Shape.new()
	for index = -1, 1 do
		local pot = open(
			Shape,
			{ { 0.42, 0 }, { 0.6, 0.75 }, { 0.68, 0.8 }, { 0.68, 1 }, { 0.5, 1 } },
			if index == 0 then BLUE else 0xE8794A,
			10
		)
		pot:Add(Shape.ball(V(1.05, 0.3, 1.05), 1):Soft(180):Paint(0x7A4A2C), 0, 0.88, 0)
		sill:Add(pot, index * 1.6, 0.2, 0)
		green:Add(Bits.tuft(Shape, 1, GRASS, 3, index + 7), index * 1.6, 1.1, 0)
		green:Add(Bits.flower(Shape, 1.15, if index == 0 then GOLD else PINK), index * 1.6, 2.1, 0.1)
	end
	return toon(make, sill, green, { unit = 4, line = 0.07 })
end

-- A round frame; World/Inside puts the picture of her friend into it, till then there is a paw.
Kit["toon/home_picture"] = function(make)
	local Shape = make.Shape
	local picture = Shape.lathe(
		{ { 0, 0 }, { 1.7, 0 }, { 1.7, 0.2 }, { 1.4, 0.2 }, { 1.4, 0.06 }, { 0, 0.06 } },
		{
			sides = 24,
			colour = 0xC98A4B,
		}
	)
		:Turn(90, 0, 0)
	picture:Add(Bits.disc(Shape, 2.8, 2.8, CREAM, 24), 0, 0, 0.08)
	picture:Add(Bits.disc(Shape, 1, 0.85, PINK, 14), 0, -0.4, 0.14)
	for index = -1, 1 do
		picture:Add(Bits.disc(Shape, 0.44, 0.54, PINK, 10), index * 0.54, 0.44 - 0.16 * math.abs(index), 0.14)
	end
	return { make.Craft.piece(picture, "SmoothPlastic") }
end

Kit["toon/home_scarf"] = function(make)
	local Shape = make.Shape
	local scarf = Shape.box(V(0.9, 0.35, 0.6), { colour = BARK })
	scarf:Add(Shape.box(V(0.75, 3.4, 0.34), { round = 0.14, steps = 1, colour = RED }), -0.26, -1.8, 0.1)
	scarf:Add(Shape.box(V(0.75, 2.6, 0.34), { round = 0.14, steps = 1, colour = CREAM }), 0.34, -1.4, 0.24)
	return toon(make, scarf, nil, { unit = 4, line = 0.07 })
end

-- Two rooms on top of each other: a pole to the hole in the ceiling, and up there the hole in the floor with the end of the pole.
for name, long in { home_pole = 14.6, home_hatch = 4.2 } do
	Kit["toon/" .. name] = function(make)
		local Shape = make.Shape
		local up = name == "home_pole"
		local pole, soft = Shape.new(), Shape.new()
		local count = math.round(long / 2.4)
		for index = 0, count - 1 do
			local low, high = index * long / count, (index + 1) * long / count
			local colour = if index % 2 == 0 then RED else CREAM
			pole:Add(Bits.pot(Shape, { { 0, low }, { 0.3, low }, { 0.3, high }, { 0, high } }, colour, 10))
		end
		local y = if up then 14.6 else 0.02
		pole:Add(
			open(
				Shape,
				{ { 1.7, y }, { 2.15, y }, { 2.15, y + 0.3 }, { 1.7, y + 0.3 }, { 1.7, y } },
				GOLD,
				20
			)
		)
		local hole = Bits.disc(Shape, 3.5, 3.5, 0x4A3358, 20):Turn(if up then 90 else -90, 0, 0)
		soft:Add(hole, 0, y + 0.08, 0)
		if up then
			pole:Add(Bits.pot(Shape, { { 0, 0 }, { 0.9, 0 }, { 0.7, 0.3 }, { 0, 0.3 } }, GOLD, 14))
		else
			pole:Add(Shape.ball(V(0.9, 0.9, 0.9), 2):Soft(180):Paint(GOLD), 0, long + 0.2, 0)
		end
		return toon(make, pole, soft, { unit = 4, line = 0.07 })
	end
end

-- A little stove who is at home: warm in the belly, a kettle on his head, and he looks into the room.
Kit["toon/home_hearth"] = function(make)
	local Shape = make.Shape
	local body = open(Shape, {
		{ 1.55, 0.75 },
		{ 1.95, 1.3 },
		{ 2.1, 2.4 },
		{ 1.95, 3.6 },
		{ 1.6, 4.2 },
		{ 1.75, 4.3 },
		{ 1.75, 4.6 },
	}, RED, 16)
	body:Add(Bits.pot(Shape, { { 0, 4.4 }, { 1.7, 4.4 }, { 1.7, 4.65 }, { 0, 4.7 } }, 0x5A4A5E, 14))
	body:Add(Bits.pot(Shape, { { 0, 0.7 }, { 1.6, 0.7 }, { 1.6, 0.95 }, { 0, 0.95 } }, 0x5A4A5E, 12))
	for index = 0, 2 do
		local a = math.rad(60 + index * 120)
		body:Add(
			Shape.ball(V(0.8, 0.9, 0.8), 1):Soft(180):Paint(0x5A4A5E),
			math.sin(a) * 1.2,
			0.4,
			math.cos(a) * 1.2
		)
	end
	-- Up, and round the corner into the wall.
	body:Add(Shape.tube({ { 0, 4.5, -0.9 }, { 0, 10.4, -0.9 }, { 0, 11.5, -1.8 }, { 0, 11.6, -3.6 } }, 0.38, {
		sides = 7,
		colour = 0x7A6A80,
	}))
	local kettle = open(Shape, { { 0.6, 0 }, { 0.8, 0.35 }, { 0.7, 0.85 }, { 0.3, 1.1 } }, BLUE, 12)
	kettle:Add(Shape.ball(V(0.34, 0.34, 0.34), 1):Soft(180):Paint(GOLD), 0, 1.2, 0)
	kettle:Add(Shape.tube({ { 0.6, 0.4, 0 }, { 1.05, 0.7, 0 }, { 1.2, 1, 0 } }, 0.13, {
		sides = 6,
		smooth = 1,
		colour = BLUE,
	}))
	kettle:Add(Shape.tube({ { -0.5, 0.9, 0 }, { 0, 1.75, 0 }, { 0.5, 0.9, 0 } }, 0.09, {
		sides = 6,
		smooth = 1,
		colour = GOLD,
	}))
	body:Add(kettle, 0.3, 4.68, 0.5)
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face = Bits.on(
			body,
			Bits.eye(Shape, 0.72, { bead = true, look = { 0, 0 } }),
			side * 0.78,
			3.35,
			face,
			0.05
		)
	end
	-- the door of his belly is his mouth
	face:Add(Bits.disc(Shape, 2.5, 1.7, 0x5A4A5E, 16), 0, 1.95, 2.13)
	local fire = Bits.disc(Shape, 2.1, 1.3, 0xFFD75A, 20, 0xFF7A2A)
	local flames = Shape.new()
	flames:Add(fire, 0, 1.95, 2.19)
	local pieces = toon(make, body, face, { unit = 4, line = 0.08 })
	table.insert(pieces, make.Craft.piece(flames, "Neon", { light = true }))
	return pieces
end

-- A bed for one friend as large as a kitten; its head is at -z.
Kit["toon/home_bed"] = function(make)
	local Shape = make.Shape
	local WOOD = 0xC98A4B
	local bed = Shape.box(V(3, 0.7, 3.9), { colour = WOOD }):Move(0, 0.75, 0)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			bed:Add(Shape.ball(V(0.6, 0.9, 0.6), 1):Soft(180):Paint(WOOD), sx * 1.2, 0.35, sz * 1.7)
		end
	end
	bed:Add(Shape.box(V(3.1, 2.3, 0.45), { round = 0.18, steps = 1, colour = WOOD }), 0, 1.7, -1.9)
	bed:Add(Shape.box(V(3.1, 1.2, 0.4), { round = 0.18, steps = 1, colour = WOOD }), 0, 1.2, 1.9)
	bed:Add(Shape.box(V(2.7, 0.6, 3.5), { colour = CREAM }), 0, 1.3, 0)
	bed:Add(Shape.ball(V(2, 0.75, 1.1), 2):Soft(180):Paint(WHITE):Turn(-14, 0, 0), 0, 1.8, -1.15)
	bed:Add(Shape.box(V(2.95, 0.75, 2.3), { round = 0.34, steps = 1, colour = BLUE }), 0, 1.5, 0.6)
	bed:Add(Shape.box(V(2.98, 0.5, 0.5), { round = 0.2, steps = 1, colour = WHITE }), 0, 1.68, -0.5)
	local extra = Bits.badge(Shape, "star", 1, GOLD):Move(0, 2.1, -1.66)
	for _, spot in { { -0.8, 0.2 }, { 0.7, 0.5 }, { -0.1, 1.2 } } do
		extra:Add(Bits.disc(Shape, 0.55, 0.55, 0xFFF1A8, 10):Turn(-90, 0, 0), spot[1], 1.9, spot[2])
	end
	return toon(make, bed, extra, { unit = 4, line = 0.08 })
end

-- Over a sleeper four studs high (World/Tuck): thick, stitched, one corner turned back at the head. White: each guest has a colour.
Kit["toon/home_blanket"] = function(make)
	local Shape = make.Shape
	local cloth = open(
		Shape,
		{ { 2.75, 0.1 }, { 2.9, 0.5 }, { 2.6, 1.7 }, { 1.9, 2.5 }, { 0.9, 2.85 }, { 0, 2.9 } },
		0xFFFFFF,
		20
	)
	cloth:Add(
		Shape.box(V(4.4, 0.6, 1), { round = 0.28, steps = 1, colour = 0xFFF6E3 }):Turn(38, 0, 0),
		0,
		1.75,
		-2.25
	)
	local soft = Shape.new()
	for _, side in { -1, 1 } do
		soft:Add(Bits.badge(Shape, "heart", 0.9, PINK):Turn(-32, side * 62, 0), side * 2.2, 1.7, 0.9)
	end
	return toon(make, cloth, soft, { unit = 4, line = 0.09 })
end

-- ─── What they did over night (shared/Pranks) ─────────────────────────────────────────
-- For somebody four studs high; World/Pranks puts them together and moves them.

Kit["toon/home_prank_mound"] = function(make)
	local Shape = make.Shape
	local EARTH = 0x8A5A38
	local mound = open(
		Shape,
		{ { 3.6, 0 }, { 3, 0.7 }, { 2.1, 1.3 }, { 1.7, 1.3 }, { 1.5, 0.9 }, { 1.4, 0.1 } },
		EARTH,
		18
	)
	mound:Add(Bits.pot(Shape, { { 0, 0.02 }, { 1.45, 0.02 }, { 1.45, 0.1 }, { 0, 0.1 } }, 0x4A2E20, 14))
	for index = 1, 7 do
		local a, far = index * 2.4, 2.9 + index % 3 * 0.8
		mound:Add(
			Bits.pebble(Shape, 0.5 + index % 3 * 0.25, if index % 2 == 0 then EARTH else 0xA87448, index),
			math.cos(a) * far,
			0.25,
			math.sin(a) * far
		)
	end
	local soft = Shape.new()
	soft:Add(Bits.tuft(Shape, 1, GRASS, 3, 5), 3.2, 0.1, 1)
	soft:Add(Bits.tuft(Shape, 0.8, GRASS, 3, 8), -2.9, 0.1, 1.6)
	return toon(make, mound, soft, { unit = 4, line = 0.09 })
end

-- White: every one of a pile has its own colour. 2.4 high.
Kit["toon/home_prank_cushion"] = function(make)
	local Shape = make.Shape
	local cushion = Shape.box(V(5, 2.4, 5), { round = 1.1, steps = 2, colour = 0xFFFFFF })
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			cushion:Add(Shape.ball(V(0.9, 0.9, 0.9), 1):Soft(180):Paint(0xF2D9B0), sx * 2.3, 0, sz * 2.3)
		end
	end
	return toon(make, cushion, nil, { unit = 4, line = 0.09 })
end

Kit["toon/home_prank_table"] = function(make)
	local Shape = make.Shape
	local plank = Shape.box(V(8, 0.5, 2.6), { round = 0.16, steps = 1, colour = 0xD9A066 }):Move(0, 1.9, 0)
	for _, side in { -1, 1 } do
		plank:Add(Bits.pot(Shape, { { 0, 0 }, { 1, 0 }, { 1, 1.7 }, { 0, 1.7 } }, BARK, 12), side * 2.7, 0, 0)
	end
	return toon(make, plank, nil, { unit = 4, line = 0.08 })
end

-- Her, as they see her: a broom, a pot for a head, buttons, arms spread out wide.
Kit["toon/home_prank_doll"] = function(make)
	local Shape = make.Shape
	local doll = Shape.tube({ { 0, 0.4, 0 }, { 0, 7, 0 } }, 0.24, { sides = 7, colour = 0xC98A4B })
	doll:Add(Shape.tube({ { -2.7, 5.4, 0 }, { 0, 4.8, 0 }, { 2.7, 5.4, 0 } }, 0.2, {
		sides = 6,
		smooth = 1,
		colour = 0xC98A4B,
	}))
	doll:Add(open(Shape, { { 2.1, 1.2 }, { 1.7, 2.6 }, { 0.9, 4.6 }, { 0.5, 5.2 } }, BLUE, 14))
	doll:Add(
		Bits.pot(
			Shape,
			{ { 0, 5.6 }, { 1, 5.7 }, { 1.5, 6.6 }, { 1.45, 7.6 }, { 0.8, 8.3 }, { 0, 8.4 } },
			CREAM,
			16
		)
	)
	doll:Add(Bits.pot(Shape, { { 0, 0 }, { 1.3, 0 }, { 0.9, 0.5 }, { 0, 0.5 } }, STONE, 12))
	for _, side in { -1, 1 } do
		doll:Add(Shape.ball(V(0.9, 0.9, 0.9), 1):Soft(180):Paint(RED), side * 2.8, 5.5, 0)
	end
	local soft = Shape.new()
	for index = -2, 2 do -- straw for hair
		soft:Add(Bits.tuft(Shape, 1.5, GOLD, 3, index + 4), index * 0.5, 8, 0)
	end
	for _, side in { -1, 1 } do
		soft:Add(Bits.disc(Shape, 0.55, 0.65, 0x3A2A48, 10), side * 0.55, 7.2, 1.48)
	end
	soft:Add(Bits.arc(Shape, 1.1, 0.4, 0.14, 0x3A2A48):Turn(0, 0, 180), 0, 6.6, 1.5)
	soft:Add(Bits.badge(Shape, "heart", 1.1, PINK), 0, 3.6, 1.45)
	return toon(make, doll, soft, { unit = 4, line = 0.08 })
end

-- Open below; it stands on its rim, or on somebody's head.
Kit["toon/home_prank_pot"] = function(make)
	local Shape = make.Shape
	local pot = open(Shape, {
		{ 1.75, 0 },
		{ 1.9, 0.15 },
		{ 1.85, 0.5 },
		{ 1.75, 1.8 },
		{ 1.4, 2.7 },
	}, 0xE8794A, 18)
	pot:Add(Bits.pot(Shape, { { 0, 2.6 }, { 1.4, 2.6 }, { 1.3, 2.95 }, { 0, 2.95 } }, 0xE8794A, 18))
	for _, side in { -1, 1 } do
		pot:Add(Shape.tube({
			{ side * 1.7, 1, 0 },
			{ side * 2.5, 1.2, 0 },
			{ side * 2.4, 1.9, 0 },
			{ side * 1.6, 1.9, 0 },
		}, 0.17, { sides = 6, smooth = 1, colour = GOLD }))
	end
	return toon(make, pot, nil, { unit = 4, line = 0.08 })
end

Kit["toon/home_prank_wool"] = function(make)
	local Shape = make.Shape
	local ball = Shape.ball(V(4.4, 4, 4.4), 3):Soft(180):Paint(0xFF7FB8)
	for index = 0, 3 do -- the thread goes round and round
		local ring = {}
		for step = 0, 9 do
			local a = step / 9 * 2 * math.pi
			ring[step + 1] = { math.cos(a) * 2.22, math.sin(a) * 2.02, 0 }
		end
		ball:Add(
			Shape.tube(ring, 0.17, { sides = 3, smooth = 1, colour = 0xFFB3D6 })
				:Turn(index * 31, index * 36, index * 17)
		)
	end
	return toon(make, ball:Move(0, 2, 0), nil, { unit = 4, line = 0.08 })
end

Kit["toon/home_prank_paint"] = function(make)
	local Shape = make.Shape
	local bucket = open(Shape, { { 1.05, 0 }, { 1.45, 2.3 }, { 1.3, 2.3 } }, STONE, 16)
	bucket:Add(Bits.pot(Shape, { { 0, 0 }, { 1.05, 0 }, { 1.05, 0.2 }, { 0, 0.2 } }, STONE, 16))
	bucket:Turn(0, 0, 97):Move(-1.2, 1.35, -0.6)
	local pool = Shape.new()
	for _, one in
		{ { 0.6, 0, 5 }, { 2.4, 0.9, 3 }, { -0.4, 1.8, 2.6 }, { 1.4, -1.6, 2.4 }, { 3.4, -0.7, 1.4 } }
	do
		pool:Add(
			Bits.pot(
				Shape,
				{ { 0, 0.02 }, { one[3] / 2, 0.02 }, { one[3] / 2 * 0.9, 0.16 }, { 0, 0.18 } },
				0x4FB4FF,
				14
			),
			one[1],
			0,
			one[2]
		)
	end
	bucket:Add(pool)
	return toon(make, bucket, nil, { unit = 4, line = 0.07 })
end

-- One print of a paw, white, flat on the lawn; its toes point to -z.
Kit["toon/home_prank_print"] = function(make)
	local Shape = make.Shape
	local print = Bits.pot(Shape, { { 0, 0 }, { 0.5, 0 }, { 0.45, 0.07 }, { 0, 0.08 } }, 0xFFFFFF, 10)
	for index = -1, 1 do
		print:Add(
			Bits.pot(Shape, { { 0, 0 }, { 0.21, 0 }, { 0.18, 0.07 }, { 0, 0.08 } }, 0xFFFFFF, 8),
			index * 0.46,
			0,
			-0.72 + 0.14 * math.abs(index)
		)
	end
	return { make.Craft.piece(print, "SmoothPlastic") }
end

-- A house opened, 20 studs across and 15 high: a doll's house. The way out is at +z. The walls are pieces (Rooms.walls): paper inside, the
-- coat of the house outside, as thick as wood; the client takes away those that stand between room and camera (Rooms.before). The roof is
-- seen from below, with its beams, and only its far half (its faces look inwards). The same everywhere: floor, skirting, windows, door, what is
-- left of the wall in front, and four things that hang.
for shape, square in { square = true, round = false } do
	local WALL, HIGH = 10, 15
	local function on(turn: number): number -- how far the wall is in this direction
		return if square and turn % 90 == 45 then WALL * 1.38 else WALL * 0.985
	end
	local function hang(into, thing, turn: number, y: number, off: number?)
		local a, far = math.rad(turn), on(turn) - (off or 0)
		into:Add(thing:Turn(0, turn + 180, 0), math.sin(a) * far, y, math.cos(a) * far)
	end

	-- One piece of the wall at +z: a side of the square one, an eighth of the round one (Rooms.walls). Flat pieces: { x, z, turn, wide }.
	local flat: { { number } } = {}
	if square then
		flat[1] = { 0, 0, 0, 2 * WALL }
	else
		for index = -1, 1 do
			local a = math.rad(index * 15)
			flat[index + 2] = {
				math.sin(a) * WALL,
				math.cos(a) * WALL - WALL,
				index * 15,
				2 * WALL * math.tan(math.rad(7.5)),
			}
		end
	end

	-- The wallpaper with its wide stripes (white: every land has its own).
	Kit["toon/home_wall_" .. shape] = function(make)
		local Shape = make.Shape
		local wall = Shape.new()
		for _, one in flat do
			local many = if square then 12 else 2
			local wide, a = one[4] / many, math.rad(one[3])
			for index = 1, many do -- every stripe is a strip of its own: cut out of a large face they come out crooked
				local u = (index - (many + 1) / 2) * wide
				wall:Add(
					Shape.box(V(wide, HIGH, 0.1), { colour = if index % 2 == 0 then 0xFFFFFF else 0xE6D6F0 })
						:Turn(0, one[3], 0),
					one[1] + math.cos(a) * u,
					HIGH / 2,
					WALL + one[2] - 0.05 - math.sin(a) * u
				)
			end
		end
		for _, one in flat do -- a beam under the roof
			wall:Add(
				Shape.box(V(one[4], 0.7, 0.5), { colour = 0xB98A62 }):Turn(0, one[3], 0),
				one[1],
				HIGH - 0.35,
				WALL + one[2] - 0.3
			)
		end
		return { make.Craft.piece(wall, "SmoothPlastic") }
	end

	-- What the house has on outside (white, painted like the house): as thick as a doll's house is, with a light edge where it is cut.
	Kit["toon/home_coat_" .. shape] = function(make)
		local Shape = make.Shape
		local coat, cut = Shape.new(), Shape.new()
		local thick, more = 1.1, if square then 1.1 else 0
		for _, one in flat do
			local a = math.rad(one[3])
			local x, z = one[1] + math.sin(a) * thick / 2, WALL + one[2] + math.cos(a) * thick / 2
			local wide = one[4] * (1 + thick / WALL) + (if square then 0 else 0.04)
			coat:Add(
				Shape.box(V(wide, HIGH - 0.3, thick), { colour = 0xFFFFFF }):Turn(0, one[3], 0),
				x,
				(HIGH - 0.3) / 2,
				z
			)
			cut:Add(Shape.box(V(wide, 0.3, thick), { colour = CREAM }):Turn(0, one[3], 0), x, HIGH - 0.15, z)
		end
		for _, side in { -1, 1 } do -- the two ends
			local one = if square then flat[1] elseif side < 0 then flat[1] else flat[3]
			local a = math.rad(if square then 0 else side * 22.5)
			local far = WALL / (if square then 1 else math.cos(math.rad(7.5))) + thick / 2
			local x = if square then side * (one[4] / 2 + more / 2) else math.sin(a) * far
			local z = if square then WALL + thick / 2 else math.cos(a) * far
			cut:Add(
				Shape.box(V(if square then more else 0.3, HIGH, thick + 0.06), { colour = CREAM })
					:Turn(0, math.deg(a), 0),
				x,
				HIGH / 2,
				z
			)
		end
		return { make.Craft.piece(coat, "SmoothPlastic"), make.Craft.piece(cut, "SmoothPlastic") }
	end

	-- What comes with every house, until she puts something of her own there (World/Inside). `hung` puts a thing onto a wall: turn of the wall,
	-- studs along it, height, how deep it is.
	local function hung(all: any, thing: any, turn: number, along: number, y: number, off: number)
		local a = math.rad(turn)
		local far = WALL * (if square then 1 else 0.985) - off
		if square then
			all:Add(
				thing:Turn(0, turn + 180, 0),
				math.sin(a) * far + math.cos(a) * along,
				y,
				math.cos(a) * far - math.sin(a) * along
			)
		else
			a += along / WALL
			all:Add(thing:Turn(0, math.deg(a) + 180, 0), math.sin(a) * far, y, math.cos(a) * far)
		end
	end

	-- The lamp hangs aside, so that no window is behind it.
	Kit["toon/home_comfort_" .. shape] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		all:Add(Shape.box(V(0.16, 6, 0.16), { colour = BARK }), -4.4, 17, -5)
		all:Add(open(Shape, { { 1.8, 0 }, { 1.45, 0.8 }, { 0.45, 1.4 } }, GOLD, 16), -4.4, 13, -5)
		return { make.Craft.piece(all, "SmoothPlastic") }
	end

	-- Over the window in the back, until the nights hang there.
	Kit["toon/home_pennants_" .. shape] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for index = -4, 3 do -- the cord, from flag to flag
			local low, high = 14.4 - 0.9 * (1 - (index / 4) ^ 2), 14.4 - 0.9 * (1 - ((index + 1) / 4) ^ 2)
			local cord = Shape.box(V(1.85, 0.12, 0.1), { colour = BARK })
			cord:Turn(0, 0, math.deg(math.atan2(high - low, 1.75)))
			hung(all, cord, 180, (index + 0.5) * 1.75, (low + high) / 2, 0.14)
		end
		for index = -4, 4 do
			local flag = Bits.disc(Shape, 1.7, 1.9, ({ PINK, GOLD, BLUE, 0x7FDB66 })[(index + 4) % 4 + 1], 3)
				:Turn(0, 0, 210)
			hung(all, flag, 180, index * 1.75, 13.6 - 0.9 * (1 - (index / 4) ^ 2), 0.16)
		end
		return { make.Craft.piece(all, "SmoothPlastic") }
	end

	-- By day the sun lies on the floor, as it comes through the left window and the one in the back.
	Kit["toon/home_sun_" .. shape] = function(make)
		local Shape = make.Shape
		local light = Shape.new()
		-- One window of four panes, drawn long by a low sun, from the back wall towards the door.
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				light:Add(
					Shape.box(V(2.1, 0.04, 3.1), { colour = 0xFFF3B8 }):Move(sx * 1.25, 0.12, sz * 1.75)
				)
			end
		end
		light:Turn(0, 24, 0):Move(1.6, 0, 3)
		return { make.Craft.piece(light, "SmoothPlastic", { transparency = 0.5 }) }
	end

	-- Reaches out over the walls, so that from any side the far half of the roof stands behind the room.
	Kit["toon/home_roof_" .. shape] = function(make)
		local Shape = make.Shape
		local wide = if square then 1.4142 else 1
		local roof = Shape.lathe({
			{ 0, HIGH + 9 },
			{ WALL * 0.45 * wide, HIGH + 7.6 },
			{ WALL * 0.85 * wide, HIGH + 3.6 },
			{ (WALL + 1.6) * wide, HIGH - 0.9 },
		}, {
			sides = if square then 4 else 24,
			open = true,
			colour = 0xFFFFFF,
			soft = if square then 0 else nil,
		})
		if square then
			roof:Turn(0, 45, 0)
		end
		roof:Fine(if square then 2.8 else 2.4)
		roof:Split(function(x, y, z) -- white spots, seen from below they are where the light comes in
			local a = math.atan2(x, z)
			local near = math.huge
			for index = 0, 7 do
				local off = (a - (index + 0.5) * math.pi / 4 + math.pi) % (2 * math.pi) - math.pi
				local r = math.sqrt(x * x + z * z)
				local high = if index % 2 == 0 then HIGH + 2.4 else HIGH + 5.6
				near = math.min(near, math.sqrt((off * r) ^ 2 + (y - high) ^ 2))
			end
			return (if square then 1.8 else 1.5) - near
		end, 0xFFF6E8)
		roof:Split(function(x, y, z) -- beams
			local a = math.atan2(x, z)
			local r = math.sqrt(x * x + z * z)
			local off = (a + math.pi / 8) % (math.pi / 4) - math.pi / 8
			return math.max(0.34 - math.abs(off * r), 0.3 - math.abs(y - HIGH - 0.1))
		end, 0x9A6B45)
		roof:Flip()
		return { make.Craft.piece(roof, "SmoothPlastic") }
	end

	Kit["toon/home_trim_" .. shape] = function(make)
		local Shape = make.Shape
		local wide = if square then 1.4142 else 1
		local options = { sides = if square then 4 else 24, open = true, colour = 0xFFF3DC, soft = 0 }
		local far = (WALL - 0.22) * wide -- before the paper, also where the round wall is flat
		local skirt = Shape.lathe({ { far, 2.3 }, { far, 0 } }, options)
		if square then
			skirt:Turn(0, 45, 0)
		end
		skirt:Split(function(_, y)
			return 1.8 - y
		end, 0xC98A4B)
		skirt:Flip()
		-- Outside stands what is left of the wall, as high as a kitten, open at the door.
		local sill = Shape.new()
		for index = 0, 23 do
			local turn = index * 15
			local x, z, long
			if square then
				local side, step = index // 6, index % 6 - 2.5
				turn = side * 90
				local a = math.rad(turn)
				local u = step * (2 * WALL + 1.6) / 6
				x, z =
					math.sin(a) * (WALL + 0.45) + math.cos(a) * u,
					math.cos(a) * (WALL + 0.45) - math.sin(a) * u
				long = (2 * WALL + 1.6) / 6
			else
				local a = math.rad(turn)
				x, z, long = math.sin(a) * (WALL + 0.45), math.cos(a) * (WALL + 0.45), 2.85
			end
			if not (z > WALL * 0.5 and math.abs(x) < 4.4) then
				sill:Add(
					Shape.box(V(long + 0.03, 1.7, 0.9), { colour = 0xF7EBD3 }):Turn(0, turn, 0),
					x,
					0.35,
					z
				)
			end
		end
		local frames, light = Shape.new(), Shape.new()
		for _, turn in { 90, 180, 270 } do
			hang(frames, Bits.disc(Shape, 5.6, 5.6, CREAM, 20), turn, 8.2, 0.05)
			hang(light, Bits.disc(Shape, 4.6, 4.6, 0xFFE9A8, 20, 0xFFC070), turn, 8.2, 0.12)
			hang(frames, Bits.disc(Shape, 0.5, 4.7, CREAM, 8), turn, 8.2, 0.2)
			hang(frames, Bits.disc(Shape, 4.7, 0.5, CREAM, 8), turn, 8.2, 0.2)
		end
		-- The door: daylight in a round frame.
		hang(frames, Bits.disc(Shape, 7.6, 13.4, 0xC98A4B, 24), 0, 4.2, 0.05)
		hang(light, Bits.disc(Shape, 6.2, 12, 0xFFF6CF, 24, 0xFFE08A), 0, 4.2, 0.12)
		-- In it the one for a kitten.
		hang(frames, Bits.disc(Shape, 2.6, 4.4, 0xC98A4B, 18), 0, 1.4, 0.16)
		hang(light, Bits.disc(Shape, 1.9, 3.6, 0xFFFDF0, 18, 0xFFF1C0), 0, 1.4, 0.2)
		return {
			make.Craft.piece(skirt, "SmoothPlastic"),
			make.Craft.piece(sill, "SmoothPlastic"),
			make.Craft.piece(frames, "SmoothPlastic"),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end

	Kit["toon/home_floor_" .. shape] = function(make)
		local Shape = make.Shape
		local floor = if square
			then Shape.box(V(2 * WALL, 3, 2 * WALL), { colour = 0xD9A066 }):Move(0, -1.5, 0) -- its foot is in the ground
			else Shape.lathe(
				{ { 0, 0 }, { WALL, 0 }, { WALL, -3 }, { 0, -3 } },
				{ sides = 24, colour = 0xD9A066 }
			)
		for index = 1, 7 do -- planks, one straight cut after the other
			floor:Split(function(x)
				return x + WALL - index * 2.5
			end, if index % 2 == 1 then 0xCB8F56 else 0xD9A066)
		end
		local rug = Shape.new()
		for index, colour in { CREAM, PINK, CREAM } do
			local wide = 13 - 2 * index
			rug:Add(Bits.disc(Shape, wide, wide, colour, 24):Turn(-90, 0, 0), 0, 0.03 * index, 0)
		end
		return { make.Craft.piece(floor, "SmoothPlastic"), make.Craft.piece(rug, "SmoothPlastic") }
	end
end

return Kit
