-- The workplaces that are open and what lies in front of them; collector, dynamo, copier, rain cloud and call tower are drawn in
-- systems/made_more (Kit/places.luau), under the same names. Each place has a face, one part that moves (its name goes on: _sails, _stamp)
-- and is about 8 studs high, so that a horse works beside it, a kitten on it and a house behind it. Who moves what: Shared Places.luau.
-- How good it has to look: systems/decor/LOOK.md.
local Bits = require(game:GetService("ReplicatedStorage").Systems.Decor.Bits)

local V = Vector3.new
local GOLD, BARK, CREAM, INK = Bits.GOLD, Bits.BARK, Bits.CREAM, Bits.INK
local RED, BLUE, GREEN, PURPLE = 0xFF5A5F, 0x3FB4FF, 0x74DB4C, 0x9A6BFF
local GRASS, STONE, WHITE, PINK, ORANGE = 0x4FBF45, 0xB9C4D8, 0xFFFFFF, 0xFF9FD0, 0xFFA23A

local open = Bits.open

local function toon(make, shape, extra, options)
	local o = options or {}
	o.unit, o.strokes, o.shine, o.line = o.unit or 5, 0, o.shine or false, o.line or 0.15
	if o.trim ~= false then
		Bits.trim(shape, o.floor)
	end
	local pieces = make.Craft.toon(shape, o)
	if extra then
		pieces[1].shape:Add(extra)
	end
	return pieces
end

local function meadow(Shape, into, list)
	for i, at in list do
		into:Add(Bits.tuft(Shape, at[3], GRASS, 5, i * 1.3), at[1], 0, at[2])
		if at[4] then
			into:Add(Bits.flower(Shape, at[3] * 0.9, at[4]):Turn(24, 0, 0), at[1], at[3] * 0.8, at[2] + 0.2)
		end
	end
	return into
end

local function plank(Shape, x, y, z, colour)
	return Shape.box(V(x, y, z), { round = math.min(x, y, z) * 0.35, steps = 1, colour = colour or BARK })
end

-- ─── What a door, a board and a step are, seen from half a metre away ──

local WOOD, TIMBER, IRON, MORTAR = 0xE89A52, 0xB9702F, 0x3F3D5C, 0x7F8DA8

-- A flat patch facing +z: seams, straps, bricks, slats.
local function rect(Shape, wide: number, tall: number, colour: number)
	local out = Shape.new()
	local a = out:Vertex(-wide / 2, tall / 2, 0)
	local b = out:Vertex(-wide / 2, -tall / 2, 0)
	local c = out:Vertex(wide / 2, -tall / 2, 0)
	local d = out:Vertex(wide / 2, tall / 2, 0)
	out:Triangle(a, b, c, colour, -1, 0)
	out:Triangle(a, c, d, colour, -1, 0)
	return out:Calm(0.95):Minor()
end

-- A thick plank with its corners taken off and its edges rounded, facing +z around its middle: 60 triangles.
local function board(Shape, wide: number, tall: number, thick: number, colour: number)
	local x, y = wide / 2, tall / 2
	local c = math.min(wide, tall) * 0.2
	return Shape.slab({
		{ -x + c, -y },
		{ x - c, -y },
		{ x, -y + c },
		{ x, y - c },
		{ x - c, y },
		{ -x + c, y },
		{ -x, y - c },
		{ -x, -y + c },
	}, thick, { round = math.min(thick * 0.35, c * 0.7), steps = 1, colour = colour })
end

-- A line of the wood's grain, lying on a face at +z.
local function grain(Shape, long: number, colour: number)
	return Bits.line(Shape, { { -long / 2, 0.02 }, { -long * 0.1, -0.05 }, { long / 2, 0.04 } }, 0.06, colour)
end

-- An arched door in its frame, standing on 0, facing +z: planks, two iron hinges, a brass knob at `handle` studs. Gives the body
-- (to be inked) and what is drawn on it; both are turned and put by whoever hangs it.
local function door(Shape, wide: number, tall: number, handle: number, frame: number, deep: number?)
	local thick = deep or 0.6
	local body = Bits.arch(Shape, wide + 0.55, tall + 0.3, thick, frame):Move(0, 0, 0.3 - thick / 2)
	body:Add(Bits.arch(Shape, wide, tall, 0.3, WOOD), 0, 0, 0.26)
	local drawn = Shape.new()
	for _, x in { -wide / 6, wide / 6 } do
		drawn:Add(rect(Shape, 0.06, tall - wide * 0.32, TIMBER), x, (tall - wide * 0.32) / 2 + 0.05, 0.42)
	end
	for i, x in { -wide * 0.33, 0, wide * 0.33 } do
		drawn:Add(grain(Shape, 0.5, TIMBER):Turn(0, 0, 90), x, tall * (0.3 + 0.17 * (i % 3)), 0.425)
	end
	for _, y in { tall * 0.2, tall * 0.72 } do
		drawn:Add(rect(Shape, wide * 0.5, 0.17, IRON), -wide * 0.25, y, 0.43)
		drawn:Add(Bits.disc(Shape, 0.27, 0.27, IRON, 8), 0.02, y, 0.432)
		for _, x in { -wide * 0.34, -wide * 0.12, 0.02 } do
			drawn:Add(Bits.disc(Shape, 0.08, 0.08, 0xC9D2E8, 6), x, y, 0.445)
		end
		drawn:Add(
			Shape.tube({ { 0, -0.19, 0 }, { 0, 0.19, 0 } }, 0.1, { sides = 5, cap = "flat", colour = IRON })
				:Minor(),
			-wide / 2 - 0.02,
			y,
			0.36
		)
	end
	local x = wide * 0.27
	drawn:Add(Bits.disc(Shape, 0.44, 0.66, INK, 12), x, handle - 0.08, 0.43)
	drawn:Add(Bits.disc(Shape, 0.34, 0.56, 0xD99A1C, 12), x, handle - 0.08, 0.44)
	drawn:Add(Bits.disc(Shape, 0.09, 0.14, INK, 6), x, handle - 0.27, 0.45)
	drawn:Add(Bits.disc(Shape, 0.44, 0.44, INK, 10), x + 0.03, handle - 0.03, 0.46)
	drawn:Add(Shape.ball(V(0.36, 0.36, 0.34), 2):Soft(180):Paint(GOLD):Minor(), x, handle, 0.6)
	drawn:Add(Bits.disc(Shape, 0.1, 0.1, WHITE, 6), x - 0.07, handle + 0.08, 0.78)
	return body, drawn
end

-- A doorstep, its middle worn pale by many small feet. Its top is at 0.3.
local function doorstep(Shape, wide: number, deep: number)
	local body = board(Shape, wide, deep, 0.3, STONE):Turn(-90, 0, 0):Move(0, 0.15, 0)
	local worn = Bits.disc(Shape, wide * 0.55, deep * 0.62, 0xDDE4F2, 14):Turn(-90, 0, 0):Move(0, 0.312, 0.04)
	worn:Add(
		Bits.line(Shape, { { -0.1, 0 }, { 0.05, -0.08 }, { 0.14, -0.22 } }, 0.04, MORTAR):Turn(-90, 0, 0),
		wide * 0.27,
		0.014,
		0.1
	)
	return body, worn
end

-- What is built at the origin facing +z, set on a round wall: `angle` degrees from the front, `radius` out, `y` up.
local function onWall(thing, angle: number, radius: number, y: number)
	local a = math.rad(angle)
	return thing:Turn(0, angle, 0):Move(math.sin(a) * radius, y, math.cos(a) * radius)
end

-- A crescent like a banana, asleep, two studs high.
local function moon(Shape, colour)
	local line = {}
	for i = 0, 8 do
		local a = math.rad(60 + i * 30)
		line[i + 1] = { 0.75 * math.cos(a), 0.95 * math.sin(a), 0 }
	end
	return Shape.tube(line, function(t)
		return 0.08 + 0.42 * math.sin(math.pi * t)
	end, { sides = 8, smooth = 1, cap = "round", colour = colour })
end

local function ball(Shape, x, y, z, colour, detail)
	return Shape.ball(V(x, y, z), detail or 3):Soft(180):Paint(colour)
end

-- A carrot looking out of the earth with its leaves.
local function carrot(Shape, size)
	local out =
		open(Shape, { { 0, -0.7 }, { 0.42, 0.1 }, { 0.5, 0.5 }, { 0.22, 0.75 }, { 0, 0.78 } }, ORANGE, 9)
	out:Add(Bits.tuft(Shape, 1.1, GRASS, 5, 2), 0, 0.7, 0)
	return out:Scale(size)
end

local function landmark(make)
	return { landmark = true, make = make }
end

return {
	-- ─── Garden: a planter that laughs; what grows in it pops up. Its tool cupboard has a door for a kitten ──
	["toon/work_garden"] = landmark(function(make)
		local Shape = make.Shape
		local box = Shape.box(V(8.9, 2.6, 5.5), { colour = TIMBER }):Move(0, 1.35, 0)
		local drawn = Shape.new()
		-- boards all round: three in front, two on the sides and at the back
		for i = 0, 2 do
			local y = 0.48 + i * 0.8
			box:Add(board(Shape, 8.7, 0.74, 0.34, if i == 1 then 0xF4B36A else WOOD), 0, y, 2.82)
			for _, side in { -1, 1 } do
				drawn:Add(Bits.disc(Shape, 0.15, 0.15, IRON, 8), side * 4.05, y, 3.0)
			end
		end
		for i = 0, 1 do
			local y = 0.68 + i * 1.2
			local colour = if i == 1 then 0xF4B36A else WOOD
			box:Add(board(Shape, 8.7, 1.1, 0.34, colour), 0, y, -2.82)
			for _, side in { -1, 1 } do
				box:Add(board(Shape, 5.3, 1.1, 0.34, colour):Turn(0, 90, 0), side * 4.52, y, 0)
			end
		end
		for _, at in { { 2.9, 2.14, 1.3 }, { 3.1, 0.55, 1.1 }, { -0.3, 2.36, 0.9 }, { 1.2, 0.34, 1.4 } } do
			drawn:Add(grain(Shape, at[3], TIMBER), at[1], at[2], 3.0)
		end
		drawn:Add(Bits.disc(Shape, 0.36, 0.22, TIMBER, 10), 3.35, 0.45, 3.0)
		drawn:Add(Bits.disc(Shape, 0.17, 0.1, IRON, 8), 3.35, 0.45, 3.006)
		-- the rim one leans on
		for _, deep in { -1, 1 } do
			box:Add(board(Shape, 9.3, 0.72, 0.4, 0xFFC887):Turn(-90, 0, 0), 0, 2.74, deep * 2.72)
		end
		for _, side in { -1, 1 } do
			box:Add(
				board(Shape, 4.8, 0.72, 0.4, 0xFFC887):Turn(-90, 0, 0):Turn(0, 90, 0),
				side * 4.36,
				2.73,
				0
			)
		end
		box:Add(Shape.box(V(8.2, 0.4, 4.9), { colour = 0x7A4B33 }), 0, 2.55, 0)
		for _, side in { -1, 1 } do -- corner posts with round heads and a rope round them
			for _, front in { -1, 1 } do
				box:Add(
					open(Shape, { { 0.62, 0 }, { 0.55, 3 }, { 0.72, 3.2 }, { 0, 3.7 } }, BARK, 10),
					side * 4.4,
					0,
					front * 2.7
				)
			end
			drawn:Add(
				Shape.tube(
					Bits.ring(8, 0.6, true),
					0.11,
					{ sides = 4, closed = true, smooth = 1, colour = CREAM }
				)
					:Minor(),
				side * 4.4,
				2.3,
				2.7
			)
		end
		-- the door, the step, and the boots somebody kicked off beside it
		local body, on = door(Shape, 1.5, 2.1, 1.35, STONE)
		box:Add(body, -2.75, 0.26, 2.95)
		drawn:Add(on, -2.75, 0.26, 2.95)
		local step, worn = doorstep(Shape, 2.2, 0.85)
		box:Add(step, -2.75, 0, 3.7)
		drawn:Add(worn, -2.75, 0, 3.7)
		for i, at in { { -5.2, 3.15, 0 }, { -4.55, 3.65, -24 } } do
			local boot = open(Shape, { { 0.26, 0.18 }, { 0.23, 0.72 }, { 0.3, 0.84 } }, 0xFFD23F, 8)
			boot:Add(Shape.ball(V(0.56, 0.42, 0.82), 2):Soft(180):Paint(0xFFD23F), 0, 0.2, 0.16)
			box:Add(boot:Turn(0, at[3], 0), at[1], 0, at[2])
			drawn:Add(Bits.disc(Shape, 0.4, 0.4, IRON, 8):Turn(-90, 0, 0), at[1], 0.8 + i * 0.003, at[2])
		end
		-- a trowel left against the boards
		box:Add(
			Shape.tube(
				{ { 3.35, 1.75, 3.1 }, { 3.6, 1.05, 3.28 } },
				0.15,
				{ sides = 6, cap = "round", colour = RED }
			)
		)
		box:Add(
			Shape.slab(
				{ { -0.1, 0.55 }, { 0.1, 0.55 }, { 0.34, 0.1 }, { 0, -0.55 }, { -0.34, 0.1 } },
				0.1,
				{ colour = 0xC9D6F2 }
			):Turn(-12, 0, 19),
			3.82,
			0.52,
			3.42
		)
		-- a seed packet on the rim
		local packet = board(Shape, 0.85, 1.05, 0.14, WHITE)
		packet:Add(rect(Shape, 0.85, 0.26, GREEN), 0, 0.3, 0.076)
		packet:Add(Bits.line(Shape, { { 0.12, 0.08 }, { -0.14, -0.36 } }, 0.17, ORANGE), 0, 0, 0.082)
		box:Add(packet:Turn(-14, -8, 10), 2.35, 3.42, 2.75)
		-- a snail on its way up the front post
		box:Add(Shape.ball(V(0.72, 0.7, 0.5), 2):Soft(180):Paint(PURPLE), 4.42, 1.55, 3.32)
		box:Add(
			Shape.tube(
				{ { 4.4, 0.85, 3.3 }, { 4.42, 1.65, 3.35 }, { 4.45, 2.15, 3.42 } },
				{ 0.1, 0.17, 0.2 },
				{ sides = 6, smooth = 1, colour = 0xB8E05A }
			)
		)
		for _, side in { -1, 1 } do
			drawn:Add(
				Bits.line(Shape, { { 0, 0 }, { side * 0.14, 0.34 } }, 0.07, 0x6E9A2E),
				4.45 + side * 0.07,
				2.25,
				3.45
			)
			drawn:Add(Bits.disc(Shape, 0.22, 0.22, INK, 8), 4.45 + side * 0.23, 2.63, 3.47)
			drawn:Add(Bits.disc(Shape, 0.08, 0.08, WHITE, 6), 4.42 + side * 0.23, 2.67, 3.48)
		end
		drawn:Add(
			Bits.line(
				Shape,
				{ { -0.15, 0.04 }, { -0.04, -0.1 }, { 0.13, -0.02 }, { 0.1, 0.12 }, { -0.04, 0.08 } },
				0.05,
				CREAM
			),
			4.42,
			1.55,
			3.6
		)
		-- A watering can hangs at the back on a hook.
		local can = open(Shape, { { 0.9, 0 }, { 0.72, 1.4 }, { 0.8, 1.5 } }, BLUE, 12)
		can:Add(
			Shape.tube(
				{ { 0.7, 0.5, 0 }, { 1.5, 1.1, 0 }, { 1.8, 1.7, 0 } },
				0.2,
				{ sides = 6, smooth = 1, colour = BLUE }
			)
		)
		can:Add(
			Shape.tube(
				{ { -0.7, 0.3, 0 }, { -1.35, 1, 0 }, { -0.7, 1.45, 0 } },
				0.12,
				{ sides = 5, smooth = 1, colour = BLUE }
			)
		)
		can:Add(
			Shape.tube(
				{ { 1.75, 1.62, 0 }, { 1.95, 1.9, 0 } },
				{ 0.22, 0.38 },
				{ sides = 8, cap = "flat", colour = GOLD }
			)
		)
		box:Add(can, 5.9, 0, 0.6)
		drawn:Add(Bits.face(Shape, 2.4, { mood = "laugh", iris = GREEN }), 0.45, 1.5, 3.04)
		meadow(Shape, drawn, { { 5, 3, 1, PINK }, { -5.3, 2.2, 1.2, WHITE }, { -5.2, -2.4, 1 } })
		return toon(make, box, drawn, { unit = 7, floor = 0.05, line = 0.11 })
	end),
	["toon/work_garden_plants"] = function(make)
		local Shape = make.Shape
		local plants, drawn = Shape.new(), Shape.new()
		for index, at in { { -3, -1.2 }, { -1, 0.9 }, { 1.1, -1.3 }, { 3, 0.8 } } do
			local size = 1.05 + 0.2 * math.sin(index * 2.1)
			local turn = 9 * math.sin(index * 3)
			local root = open(
				Shape,
				{ { 0, -0.7 }, { 0.42, 0.1 }, { 0.5, 0.5 }, { 0.22, 0.75 }, { 0, 0.78 } },
				ORANGE,
				8
			)
			root:Add(Bits.tuft(Shape, 1.15, GRASS, 4, index), 0, 0.7, 0)
			local lines = rect(Shape, 0.34, 0.07, 0xD9651C):Turn(0, 0, -12):Move(-0.14, 0.52, 0.52)
			lines:Add(rect(Shape, 0.26, 0.06, 0xD9651C):Turn(0, 0, 10), 0.15, 0.24, 0.48)
			plants:Add(root:Scale(size):Turn(0, 0, turn), at[1], 0.1, at[2])
			drawn:Add(lines:Scale(size):Turn(0, 0, turn), at[1], 0.1, at[2])
		end
		for index, at in { { -2.3, 0.75 }, { 2.3, -1.05 } } do -- two cabbages
			plants:Add(Shape.ball(V(1.15, 1.05, 1.15), 2):Soft(180):Paint(0xB6EE7A), at[1], 0.62, at[2])
			Bits.around(4, function(a)
				plants:Add(
					Shape.ball(V(0.3, 0.95, 1.15), 1)
						:Soft(180)
						:Paint(0x63C94A)
						:Turn(0, 0, -30)
						:Turn(0, -math.deg(a), 0),
					at[1] + math.cos(a) * 0.58,
					0.46,
					at[2] + math.sin(a) * 0.58
				)
			end, index)
			drawn:Add(rect(Shape, 0.07, 0.5, 0x63C94A):Turn(0, 0, 16), at[1], 0.7, at[2] + 0.585)
		end
		-- and a radish that is not asleep yet
		plants:Add(Shape.ball(V(1.05, 1.1, 1), 2):Soft(180):Paint(PINK), 0.35, 0.58, 0.75)
		plants:Add(Bits.tuft(Shape, 0.95, GRASS, 4, 9), 0.35, 1.05, 0.75)
		for _, side in { -1, 1 } do
			drawn:Add(
				Bits.eye(Shape, 0.34, { look = { side * -0.3, 0.3 }, bead = true }),
				0.35 + side * 0.2,
				0.72,
				1.25
			)
		end
		drawn:Add(Bits.arc(Shape, 0.26, -0.1, 0.06, INK), 0.35, 0.44, 1.26)
		return toon(make, plants, drawn, { line = 0.07, trim = false })
	end,

	-- ─── Mill: a round fellow in a shingled red hat, with a door for a kitten in his stone foot ──
	["toon/work_mill"] = landmark(function(make)
		local Shape = make.Shape
		local body = open(
			Shape,
			{ { 3.35, 0 }, { 3.35, 0.7 }, { 2.75, 2.7 }, { 2.15, 4.9 }, { 2.05, 5.9 } },
			CREAM,
			20
		)
		local function wide(y: number): number
			return if y < 0.7
				then 3.35
				elseif y < 2.7 then 3.35 - 0.3 * (y - 0.7)
				elseif y < 4.9 then 2.75 - 0.273 * (y - 2.7)
				else 2.15 - 0.1 * (y - 4.9)
		end
		local drawn = Shape.new()
		-- the foot: fat stones, one by one
		for i = 0, 9 do
			local angle = 34 + i * 32.45
			body:Add(
				onWall(
					board(Shape, 1.72, 0.82, 0.55, if i % 2 == 0 then STONE else 0xD6DCEC),
					angle,
					3.32,
					0.43
				)
			)
		end
		-- the roof, and three rows of shingles on it
		body:Add(
			Bits.pot(
				Shape,
				{ { 0, 9 }, { 0.45, 8.65 }, { 1.2, 7.4 }, { 2.05, 6.05 }, { 1.8, 5.75 }, { 0, 5.85 } },
				0xD93B45,
				20,
				{ smooth = 1 }
			)
		)
		for _, row in { { 2.37, 5.78, 1.95, 6.45 }, { 1.78, 6.66, 1.4, 7.3 }, { 1.22, 7.5, 0.85, 8.1 } } do
			local skirt = Bits.open(Shape, { { row[1], row[2] }, { row[3], row[4] } }, RED, 25, 1)
			skirt:Warp(function(x, y, z)
				if y < row[2] + 0.1 then
					y -= 0.26 * math.abs(math.sin(math.atan2(z, x) * 5 + row[2] * 3))
				end
				return x, y, z
			end)
			body:Add(skirt)
		end
		body:Add(ball(Shape, 0.9, 0.9, 0.9, GOLD, 2), 0, 9.1, 0)
		-- the axle the sails turn on
		body:Add(
			Shape.tube(
				{ { 0, 8.2, 0.2 }, { 0, 8.2, 2.25 } },
				0.3,
				{ sides = 8, cap = "flat", colour = TIMBER }
			)
		)
		-- plaster that has seen weather: bricks peep out, cracks, pale and warm blotches
		local function brick(angle: number, y: number, colour: number)
			drawn:Add(onWall(rect(Shape, 0.56, 0.26, colour):Turn(-16, 0, 0), angle, wide(y) + 0.03, y))
		end
		for _, at in { { 40, 2.1 }, { -44, 3.6 }, { 112, 2.9 }, { -128, 1.9 }, { 180, 3.8 } } do
			local angle, y = at[1], at[2]
			brick(angle - 6, y, 0xD9704F)
			brick(angle + 7, y, 0xE8835C)
			brick(angle + 1, y - 0.33, 0xC96245)
		end
		for _, at in { { 27, 2.8, 0.7 }, { -34, 2.2, -0.5 }, { 46, 4.2, 0.4 } } do
			local crack = Bits.line(
				Shape,
				{ { -0.22, 0.3 }, { 0.02, 0.04 }, { -0.04, -0.14 }, { 0.2, -0.34 } },
				0.05,
				0xD8BE94
			)
			drawn:Add(onWall(crack:Turn(0, 0, at[3] * 40):Turn(-16, 0, 0), at[1], wide(at[2]) + 0.05, at[2]))
		end
		for i = 0, 11 do
			local angle, y = 26 + i * 29, 1.35 + (i * 1.37) % 3.9
			drawn:Add(
				onWall(
					Bits.disc(Shape, 0.42, 0.26, if i % 3 == 0 then WHITE else 0xF2DFB8, 8):Turn(-16, 0, 0),
					angle,
					wide(y) + 0.02,
					y
				)
			)
		end
		-- two windows with shutters, to the sides
		for _, side in { -1, 1 } do
			local window = Bits.disc(Shape, 1.1, 1.1, TIMBER, 14)
			window:Add(Bits.disc(Shape, 0.84, 0.84, 0xFFD968, 14), 0, 0, 0.02)
			window:Add(rect(Shape, 0.84, 0.09, TIMBER), 0, 0, 0.035)
			window:Add(rect(Shape, 0.09, 0.84, TIMBER), 0, 0, 0.05)
			for _, wing in { -1, 1 } do -- the shutters, bent round the wall
				local shutter = rect(Shape, 0.42, 1.05, 0x3FB4FF)
				shutter:Add(rect(Shape, 0.34, 0.07, 0x2C86C9), 0, 0.28, 0.01)
				shutter:Add(rect(Shape, 0.34, 0.07, 0x2C86C9), 0, -0.28, 0.01)
				window:Add(shutter:Turn(0, wing * 20, 0), wing * 0.77, 0, -0.06)
			end
			window:Add(Shape.box(V(1.3, 0.16, 0.36), { colour = TIMBER }):Minor(), 0, -0.64, -0.07)
			drawn:Add(onWall(window:Turn(-16, 0, 0), side * 68, wide(3.5) + 0.07, 3.5))
		end
		-- the door, the step, and flour paws on it
		local frame, on = door(Shape, 1.75, 2.8, 1.65, STONE, 1.15)
		body:Add(frame, 0, 0.28, 3.12)
		drawn:Add(on, 0, 0.28, 3.12)
		local step, worn = doorstep(Shape, 2.8, 0.95)
		body:Add(step, 0, 0, 3.8)
		drawn:Add(worn, 0, 0, 3.8)
		for i, at in { { 0.3, 3.55 }, { 0.62, 3.95 }, { 0.95, 3.7 } } do
			local print = Bits.disc(Shape, 0.24, 0.2, WHITE, 8)
			for k = -1, 1 do
				print:Add(Bits.disc(Shape, 0.09, 0.1, WHITE, 6), k * 0.11, 0.15 - math.abs(k) * 0.03, 0)
			end
			drawn:Add(print:Turn(-90, 0, 0):Turn(0, i * 17 - 30, 0), at[1], 0.33, at[2])
		end
		-- a sack left by the door, a broom against the wall
		local sack = open(
			Shape,
			{ { 0.6, 0 }, { 0.78, 0.45 }, { 0.62, 1.1 }, { 0.26, 1.35 }, { 0.46, 1.7 } },
			0xF2E3C2,
			10
		)
		sack:Add(
			Shape.tube(
				Bits.ring(8, 0.3, true, 1.36),
				0.09,
				{ sides = 4, closed = true, smooth = 1, colour = RED }
			)
		)
		body:Add(sack, -2.45, 0, 3.15)
		drawn:Add(Bits.disc(Shape, 0.4, 0.4, RED, 10), -2.45, 0.6, 3.95)
		body:Add(
			Shape.tube(
				{ { 2.75, 0.7, 2.95 }, { 1.85, 3.15, 1.82 } },
				0.12,
				{ sides = 6, cap = "round", colour = TIMBER }
			)
		)
		body:Add(
			Shape.slab(
				{ { -0.16, 0.6 }, { 0.16, 0.6 }, { 0.52, -0.3 }, { -0.52, -0.3 } },
				0.3,
				{ colour = 0xF2C14E }
			)
				:Turn(-8, 0, 15),
			2.84,
			0.35,
			2.98
		)
		for i = -1, 1 do
			drawn:Add(
				Bits.line(Shape, { { i * 0.14, 0.2 }, { i * 0.34, -0.26 } }, 0.04, 0xC08A20):Turn(-8, 0, 15),
				2.84,
				0.35,
				3.17
			)
		end
		drawn:Add(rect(Shape, 0.56, 0.12, RED):Turn(-8, 0, 15), 2.75, 0.72, 3.17)
		Bits.on(body, Bits.face(Shape, 2.0, { mood = "smile", iris = BLUE }), 0, 4.35, drawn)
		meadow(Shape, drawn, { { 3.4, 1.6, 1, GOLD }, { -3.5, 1.2, 1.1 }, { -3.2, 2.4, 0.8, PINK } })
		return toon(make, body, drawn, { unit = 6, floor = 0.05, line = 0.11 })
	end),
	["toon/work_mill_sails"] = function(make)
		local Shape = make.Shape
		local cross = Shape.ball(V(1.15, 1.15, 0.8), 2):Soft(180):Paint(GOLD)
		local arms, drawn = Shape.new(), Shape.new()
		Bits.around(4, function(a, i)
			local turn = math.deg(a)
			local cloth = if i % 2 == 0 then WHITE else PINK
			local seam = if i % 2 == 0 then 0xC9D2E8 else 0xE673B5
			cross:Add(board(Shape, 0.36, 3.75, 0.36, TIMBER):Move(0, 1.86, 0):Turn(0, 0, turn))
			arms:Add(board(Shape, 1.45, 2.3, 0.2, cloth):Move(0.74, 2.4, 0.04):Turn(0, 0, turn))
			local lattice = Shape.new()
			for k = 0, 2 do
				lattice:Add(rect(Shape, 1.45, 0.11, TIMBER), 0.76, 1.72 + k * 0.66, 0.152)
			end
			lattice:Add(rect(Shape, 0.09, 2.2, TIMBER), 1.36, 2.4, 0.16)
			lattice:Add(rect(Shape, 0.04, 2.1, seam), 0.74, 2.4, 0.146)
			if i == 1 then -- one sail has been mended
				lattice:Add(rect(Shape, 0.56, 0.5, 0x3FB4FF):Turn(0, 0, 8), 0.64, 2.7, 0.166)
				for k = -1, 1 do
					lattice:Add(rect(Shape, 0.06, 0.16, INK), 0.64 + k * 0.17, 2.97, 0.172)
					lattice:Add(rect(Shape, 0.06, 0.16, INK), 0.64 + k * 0.17, 2.43, 0.172)
				end
			end
			drawn:Add(lattice:Turn(0, 0, turn))
			drawn:Add(Bits.disc(Shape, 0.2, 0.2, IRON, 8), math.cos(a) * 0.36, math.sin(a) * 0.36, 0.41)
		end)
		drawn:Add(Bits.disc(Shape, 0.34, 0.34, RED, 10), 0, 0, 0.43)
		drawn:Add(Bits.disc(Shape, 0.1, 0.1, WHITE, 6), -0.07, 0.07, 0.436)
		return toon(make, cross:Add(arms), drawn, { line = 0.09, trim = false })
	end,

	-- ─── Fetching post: a saddled cart and a rope that catches ──
	["toon/work_fetch"] = landmark(function(make)
		local Shape = make.Shape
		local post = Shape.tube(
			{ { -3, 0, -1 }, { -3.1, 3, -1 }, { -2.8, 6, -1 }, { -1.4, 7.6, -1 }, { 0.2, 7, -1 } },
			0.55,
			{ sides = 9, smooth = 2, cap = "round", colour = BARK }
		)
		post:Add(ball(Shape, 1.9, 1.7, 1.7, GOLD), -3, 0.5, -1)
		-- The cart, half full of wool.
		post:Add(Shape.box(V(5, 1.5, 3.4), { round = 0.4, steps = 1, colour = BLUE }), 1.6, 1.9, 0.3)
		post:Add(
			Shape.puff(
				{ { 0.3, 2.8, 0.2, 1.2 }, { 1.9, 3, 0.5, 1.35 }, { 3.1, 2.7, 0, 1.05 } },
				{ detail = 3, blend = 0.3, colour = CREAM }
			)
		)
		for _, x in { 0.1, 3.1 } do
			post:Add(
				Shape.tube(
					{ { 0, 0, -0.2 }, { 0, 0, 0.25 } },
					1.1,
					{ sides = 16, cap = "flat", colour = RED }
				),
				x,
				1.1,
				2.15
			)
			post:Add(ball(Shape, 0.7, 0.7, 0.5, GOLD, 2), x, 1.1, 2.5)
		end
		local small = Shape.new()
		Bits.on(post, Bits.face(Shape, 1.5, { mood = "grin" }), 1.6, 2.2, small)
		meadow(Shape, small, { { -4, 0.2, 1.2, GOLD }, { -2, 0.4, 0.8 }, { 4.6, -0.6, 1 } })
		return toon(make, post, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_fetch_rope"] = function(make)
		local Shape = make.Shape
		local points = {}
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			points[i + 1] = { math.cos(a) * 1.6, -2.4 + math.sin(a) * 1.6, 0.12 * math.sin(a * 2) }
		end
		local rope = Shape.tube(points, 0.24, { sides = 6, closed = true, colour = GOLD })
		rope:Add(Shape.tube({ { 0, 0, 0 }, { 0.1, -0.8, 0 } }, 0.2, { sides = 6, colour = GOLD }))
		rope:Add(ball(Shape, 0.7, 0.6, 0.6, RED, 2), 0, -0.8, 0)
		return toon(make, rope, nil, { line = 0.09, trim = false })
	end,

	-- ─── Post: a letter box that wants to fly ──
	["toon/work_post"] = landmark(function(make)
		local Shape = make.Shape
		local box = Shape.tube(
			{ { 0, 0, 0 }, { 0.15, 1.4, 0 }, { 0, 2.9, 0 } },
			0.55,
			{ sides = 9, smooth = 1, colour = BARK }
		)
		local arch = {}
		for i = 0, 12 do
			local a = math.pi * i / 12
			arch[i + 1] = { math.cos(a) * 2.2, 1.5 + math.sin(a) * 1.7 }
		end
		table.insert(arch, { -2.2, -0.6 })
		table.insert(arch, { 2.2, -0.6 })
		box:Add(Shape.slab(arch, 4.4, { round = 0.35, steps = 1, colour = RED }), 0, 3.4, 0)
		box:Add(plank(Shape, 3.2, 0.5, 0.5, GOLD), 0, 4.1, 2.25)
		local small = Shape.new()
		for _, side in { -1, 1 } do -- small wings of paper
			for i = 0, 2 do
				box:Add(
					ball(Shape, 2.1 - 0.35 * i, 0.4, 0.95, WHITE):Turn(0, 0, side * (30 - 24 * i)),
					side * (3 - 0.12 * i),
					5.1 - 0.55 * i,
					-0.4
				)
			end
		end
		Bits.on(box, Bits.face(Shape, 2.3, { mood = "smile", iris = 0x35C6A0 }), 0, 5.35, small)
		meadow(Shape, small, { { 0.9, 0.5, 1, GOLD }, { -0.9, 0.3, 1.1 }, { 0.2, -0.9, 0.9 } })
		return toon(make, box, small, { unit = 5, floor = 0.05 })
	end),
	["toon/work_post_parcel"] = function(make)
		local Shape = make.Shape
		local parcel = Shape.box(V(1.9, 1.5, 1.6), { round = 0.25, steps = 1, colour = 0xE7B27A })
		parcel:Add(Shape.box(V(0.4, 1.58, 1.68), { round = 0.05, steps = 1, colour = RED }))
		local air = open(Shape, { { 0, 0 }, { 0.3, 0.2 }, { 1.25, 1.5 }, { 1.2, 2.5 }, { 0, 3.2 } }, BLUE, 16)
		parcel:Add(air, 0, 2.2, 0)
		parcel:Add(
			Shape.tube({ { 0, 0.7, 0 }, { 0.12, 1.5, 0 }, { 0, 2.3, 0 } }, 0.1, { sides = 4, colour = INK })
		)
		return toon(make, parcel, nil, { line = 0.1, shine = true, trim = false })
	end,

	-- ─── Oven: opens its mouth wide; brick shows through its plaster, and the wood is kept behind a door ──
	["toon/work_oven"] = landmark(function(make)
		local Shape = make.Shape
		local dome = Bits.pot(
			Shape,
			{ { 0, 6 }, { 2, 5.6 }, { 3.55, 4 }, { 4.05, 2 }, { 3.95, 0.9 }, { 4.35, 0.7 }, { 4.35, 0 } },
			0xFF9A5C,
			22,
			{ smooth = 1 }
		)
		dome:Split(function(_, y)
			return 0.82 - y
		end, STONE)
		local function wide(y: number): number
			return if y < 2 then 4.0 elseif y < 4 then 4.05 - 0.25 * (y - 2) else 3.55 - 0.97 * (y - 4)
		end
		local drawn = Shape.new()
		-- the joints of the foot
		for i = 0, 15 do
			drawn:Add(onWall(rect(Shape, 0.09, 0.62, MORTAR), i * 22.5 + 11, 4.37, 0.35))
		end
		-- the chimney, brick ring on brick ring
		for i = 0, 4 do
			local y = 4.5 + i * 0.56
			dome:Add(
				open(
					Shape,
					{ { 0.68, y }, { 0.76, y + 0.3 }, { 0.68, y + 0.58 } },
					if i % 2 == 0 then 0xD9704F else 0xF08A62,
					10
				),
				1.7,
				0,
				-1.4
			)
		end
		dome:Add(
			open(Shape, { { 0.68, 7.28 }, { 1.0, 7.38 }, { 0.98, 7.78 }, { 0.6, 7.82 } }, STONE, 12),
			1.7,
			0,
			-1.4
		)
		-- plaster: warm blotches, and bricks where it has fallen off
		local function brick(angle: number, y: number, colour: number)
			local lean = if y < 2 then 0 else -14
			drawn:Add(onWall(rect(Shape, 0.66, 0.3, colour):Turn(lean, 0, 0), angle, wide(y) + 0.05, y))
		end
		for _, at in { { 80, 2.5 }, { -92, 3.3 }, { 140, 1.9 }, { -150, 2.6 }, { 180, 4.3 } } do
			local angle, y = at[1], at[2]
			brick(angle - 5.5, y, 0xC25A3C)
			brick(angle + 5, y, 0xD06A48)
			brick(angle, y - 0.37, 0xB85236)
		end
		for i = 0, 13 do
			local angle, y = 68 + i * 17.3, 1.3 + (i * 1.57) % 3.2
			drawn:Add(
				onWall(
					Bits.disc(Shape, 0.5, 0.3, if i % 3 == 0 then 0xFFB986 else 0xF5844A, 8),
					angle,
					wide(y) + 0.03,
					y
				)
			)
		end
		-- The lips: an arch of stones around the mouth.
		for i = 0, 6 do
			local a = math.pi * i / 6
			local x, y = math.cos(a) * 2, 1.2 + math.sin(a) * 1.75
			local z = dome:Front(x, y) or 3.6
			dome:Add(
				Shape.ball(V(1.08, 1.02, 0.92), 2, 3)
					:Soft(180)
					:Paint(if i % 2 == 0 then CREAM else STONE)
					:Turn(0, 0, math.deg(a) - 90),
				x,
				y,
				z
			)
		end
		Bits.on(dome, Bits.disc(Shape, 3.5, 3.1, 0x4A2430, 22), 0, 1.75, drawn, 0.08)
		Bits.on(dome, Bits.disc(Shape, 2.6, 1.5, 0xC24A32, 18), 0, 1.15, drawn, 0.11)
		for _, side in { -1, 1 } do
			Bits.on(
				dome,
				Bits.eye(Shape, 1.35, { look = { 0, -0.6 }, iris = 0xC2453A }),
				side * 1.05,
				4.25,
				drawn,
				0.1
			)
			Bits.on(dome, Bits.disc(Shape, 0.9, 0.55, Bits.CHEEK, 12), side * 2.45, 3.35, drawn, 0.09)
		end
		-- the hearth and two logs under the fire
		dome:Add(board(Shape, 3.3, 1.05, 0.36, STONE):Turn(-90, 0, 0), 0, 0.5, 4.3)
		for i, side in { -1, 1 } do
			dome:Add(
				Shape.tube(
					{ { side * -1.2, 0.86, 4.2 + i * 0.12 }, { side * 1.2, 0.86, 4.5 - i * 0.12 } },
					0.2 - 0.01 * i,
					{
						sides = 6,
						cap = "flat",
						colour = 0x8A5230,
					}
				)
			)
		end
		-- the wood store: its door, its step
		local frame, on = door(Shape, 1.5, 2.4, 1.65, STONE)
		dome:Add(onWall(frame, -56, 4.12, 0.26))
		drawn:Add(onWall(on, -56, 4.12, 0.26))
		local step, worn = doorstep(Shape, 2.2, 0.8)
		dome:Add(onWall(step, -56, 4.78, 0))
		drawn:Add(onWall(worn, -56, 4.78, 0))
		-- an oven glove on its peg
		local glove = Shape.slab({
			{ -0.34, -0.55 },
			{ 0.3, -0.55 },
			{ 0.34, -0.12 },
			{ 0.62, 0.1 },
			{ 0.5, 0.34 },
			{ 0.32, 0.26 },
			{ 0.26, 0.58 },
			{ -0.08, 0.72 },
			{ -0.38, 0.5 },
		}, 0.24, { round = 0.08, steps = 1, colour = RED })
		glove:Turn(0, 0, 180)
		glove:Add(board(Shape, 0.74, 0.26, 0.3, CREAM), 0.02, 0.56, 0)
		dome:Add(onWall(glove, 46, wide(2.15) + 0.2, 2.15))
		drawn:Add(onWall(Bits.disc(Shape, 0.24, 0.24, IRON, 8), 46, wide(2.93) + 0.14, 2.93))
		drawn:Add(
			onWall(
				Bits.line(Shape, { { -0.08, -0.14 }, { 0, 0.14 }, { 0.08, -0.14 } }, 0.05, CREAM),
				46,
				wide(2.85) + 0.16,
				2.83
			)
		)
		-- the baker's shovel, and the bun that was forgotten on it, one bite gone
		local shovel = board(Shape, 1.35, 1.25, 0.14, WOOD):Turn(-90, 0, 0):Move(0, 0.1, 0.55)
		shovel:Add(
			Shape.tube(
				{ { 0, 0.14, 0 }, { 0, 3.4, -0.75 } },
				0.13,
				{ sides = 6, cap = "round", colour = TIMBER }
			)
		)
		dome:Add(onWall(shovel, 62, 4.55, 0))
		local bun = Shape.ball(V(1, 0.72, 1), 2):Soft(180):Paint(0xE8A555)
		bun:Split(function(x, y, z)
			return math.min(y - 0.02, 0.52 - math.sqrt(x * x + z * z))
		end, 0xC9742F)
		bun:Warp(function(x, y, z)
			local near = math.max(0, 1 - math.sqrt((x - 0.34) ^ 2 + (z - 0.34) ^ 2) / 0.36)
			return x - near * 0.3, y, z - near * 0.3
		end)
		dome:Add(onWall(bun, 62, 5.15, 0.48))
		for i, at in { { 4.9, 0.5 }, { 5.2, 0.32 }, { 4.7, 0.2 } } do
			drawn:Add(
				onWall(
					Bits.disc(Shape, 0.12, 0.1, 0xE8A555, 6):Turn(-90, 0, 0),
					62 + i * 8,
					at[1] + 0.3,
					0.04
				)
			)
		end
		-- split wood, stacked round the corner
		for _, at in { { 0, 0.3 }, { 0.6, 0.3 }, { 0.3, 0.8 } } do
			local log = Shape.tube(
				{ { -0.55, 0, 0 }, { 0.55, 0, 0 } },
				0.3,
				{ sides = 7, cap = "flat", colour = 0x8A5230 }
			)
			dome:Add(onWall(log:Turn(0, 90, 0), 100, 4.62 + at[1] * 0.4, at[2]):Move(0, 0, -at[1]))
			drawn:Add(
				onWall(Bits.disc(Shape, 0.4, 0.4, 0xF2C48A, 8), 100, 5.19 + at[1] * 0.4, at[2]):Move(
					0,
					0,
					-at[1]
				)
			)
		end
		meadow(Shape, drawn, { { 4.2, 1.8, 1 }, { -4.6, 0.6, 1.1, WHITE } })
		return toon(make, dome, drawn, { unit = 7, floor = 0.05, line = 0.11 })
	end),
	["toon/work_oven_fire"] = function(make)
		local Shape = make.Shape
		local fire = Shape.new()
		-- x, height, colour, z, lean
		for _, at in
			{
				{ -0.8, 1.15, ORANGE, 0, -18 },
				{ 0, 1.75, ORANGE, -0.12, 0 },
				{ 0.8, 1.25, ORANGE, 0, 18 },
				{ -0.3, 1.1, GOLD, 0.22, 10 },
				{ 0.42, 0.85, GOLD, 0.26, -14 },
			}
		do
			fire:Add(
				open(
					Shape,
					{ { 0.3, 0 }, { 0.52, at[2] * 0.3 }, { 0.3, at[2] * 0.66 }, { 0, at[2] } },
					at[3],
					8
				):Bend(at[5], 90),
				at[1],
				0,
				at[4]
			)
		end
		return { make.Craft.lamp(fire, { depth = 0.35 }) }
	end,

	-- ─── Press: a sleepy weight between two posts; it wakes when it falls ──
	["toon/work_press"] = landmark(function(make)
		local Shape = make.Shape
		local frame = Shape.box(V(8, 1.5, 5), { round = 0.45, steps = 1, colour = STONE }):Move(0, 0.75, 0)
		frame:Add(Shape.box(V(4.4, 0.7, 3.8), { round = 0.2, steps = 1, colour = 0x7F8DA8 }), 0, 1.7, 0)
		for _, side in { -1, 1 } do
			frame:Add(
				open(Shape, { { 0.8, 1.2 }, { 0.55, 2.2 }, { 0.55, 7.2 }, { 0.8, 7.6 } }, BLUE, 12),
				side * 3.1,
				0,
				0
			)
			frame:Add(ball(Shape, 1.6, 1.4, 1.6, GOLD), side * 3.1, 8.5, 0)
		end
		frame:Add(plank(Shape, 7.6, 1.1, 1.6, BLUE), 0, 7.6, 0)
		local small = meadow(Shape, Shape.new(), { { 4.2, 2, 1 }, { -4.2, 2.1, 1.1, PINK } })
		for _, x in { -2.8, -1.4, 0, 1.4, 2.8 } do -- a painted warning: stripes
			small:Add(
				Shape.slab(
					{ { -0.5, -0.4 }, { 0.1, -0.4 }, { 0.5, 0.4 }, { -0.1, 0.4 } },
					0.06,
					{ colour = GOLD }
				),
				x,
				0.8,
				2.53
			)
		end
		return toon(make, frame, small, { unit = 6, floor = 0.05 })
	end),
	["toon/work_press_stamp"] = function(make)
		local Shape = make.Shape
		local stamp = Shape.box(V(4, 2.5, 3.4), { round = 0.7, steps = 2, colour = RED }):Move(0, 1.3, 0)
		stamp:Split(function(_, y)
			return 0.55 - y
		end, 0xB93A45)
		stamp:Add(plank(Shape, 0.9, 3, 0.9, STONE), 0, 3.6, 0)
		local face = Bits.on(stamp, Bits.face(Shape, 2.2, { mood = "grump" }), 0, 1.6, Shape.new())
		return toon(make, stamp, face, { unit = 4, trim = false })
	end,

	-- ─── Dye tub ──
	["toon/work_dye"] = landmark(function(make)
		local Shape = make.Shape
		local tub = Bits.pot(Shape, {
			{ 0, 0.9 },
			{ 3, 0.9 },
			{ 3.6, 1.3 },
			{ 4, 3.9 },
			{ 4.35, 4.2 },
			{ 3.7, 4.3, true },
			{ 3.5, 3.5 },
			{ 0, 3.3 },
		}, 0xF3B071, 24, { smooth = 1 })
		tub:Split(function(_, y)
			return math.max(0.18 - math.abs(y - 1.9), 0.18 - math.abs(y - 3.4))
		end, 0x7F8DA8)
		Bits.around(3, function(a)
			tub:Add(ball(Shape, 1.4, 1.5, 1.4, BARK), math.cos(a) * 2.5, 0.5, math.sin(a) * 2.5)
		end, 0.5)
		local small =
			Bits.on(tub, Bits.face(Shape, 2.4, { mood = "tongue", iris = PURPLE }), 0, 2.65, Shape.new())
		-- What ran over the rim, in three colours.
		for i, at in { { -2.4, PURPLE }, { 2.3, PINK }, { 3.2, BLUE } } do
			Bits.on(tub, Bits.disc(Shape, 0.7, 1.2 + 0.3 * i, at[2], 12), at[1], 3.6, small, 0.08)
		end
		meadow(Shape, small, { { 3.6, 1.8, 1 }, { -3.8, 1.4, 1, GOLD } })
		return toon(make, tub, small, { unit = 6, floor = 0.05, trim = false })
	end),
	["toon/work_dye_soup"] = function(make)
		local Shape = make.Shape
		local soup = open(Shape, { { 3.45, 0 }, { 3.3, 0.35 }, { 2, 0.45 }, { 0, 0.4 } }, WHITE, 20)
		for i, at in { { -1.4, 0.8, 1.1 }, { 1.5, 0.5, 0.8 }, { 0.2, -1.4, 1.3 }, { -0.4, 1.9, 0.6 } } do
			soup:Add(
				ball(Shape, at[3], at[3], at[3], if i % 2 == 0 then 0xF2F2FF else WHITE, 2),
				at[1],
				0.5,
				at[2]
			)
		end
		return toon(make, soup, nil, { line = 0.06, shine = true, trim = false })
	end,
	["toon/work_dye_paddle"] = function(make)
		local Shape = make.Shape
		local stick = Shape.tube(
			{ { 0, -0.6, 0 }, { 0.05, 2.5, 0 }, { 0, 5, 0 } },
			0.24,
			{ sides = 7, smooth = 1, cap = "round", colour = BARK }
		)
		stick:Add(ball(Shape, 0.8, 0.7, 0.8, RED, 2), 0, 5.1, 0)
		return toon(make, stick, nil, { line = 0.09, trim = false })
	end,

	-- ─── What lies in front: one of it is one heap ──
	["toon/good_fruit"] = function(make)
		local Shape = make.Shape
		local crate = Shape.box(V(2.2, 1.2, 1.7), { round = 0.2, steps = 1, colour = 0xE79A55 })
			:Move(0, 0.6, 0)
		for i, x in { -0.65, 0, 0.65 } do
			crate:Add(carrot(Shape, 0.75):Turn(0, i * 70, (i - 2) * 14), x, 1.1, 0.1 * (i % 2))
		end
		return toon(make, crate, nil, { line = 0.08, floor = 0.02 })
	end,
	["toon/good_flour"] = function(make)
		local Shape = make.Shape
		local sack = Bits.pot(
			Shape,
			{ { 0.8, 0 }, { 1.05, 0.6 }, { 0.85, 1.5 }, { 0.4, 1.85 }, { 0.7, 2.3 }, { 0, 2.1 } },
			CREAM,
			14,
			{ smooth = 1 }
		)
		sack:Add(
			Shape.tube(
				{ { -0.45, 1.85, 0 }, { 0, 1.85, 0.45 }, { 0.45, 1.85, 0 }, { 0, 1.85, -0.45 } },
				0.12,
				{ sides = 5, closed = true, smooth = 1, colour = RED }
			)
		)
		local mark = Bits.on(sack, Bits.badge(Shape, "heart", 0.8, RED, 0.08), 0, 0.95, Shape.new())
		return toon(make, sack, mark, { line = 0.08, floor = 0.02 })
	end,
	["toon/good_bale"] = function(make)
		local Shape = make.Shape
		local bale = Shape.puff(
			{ { -0.5, 0.75, 0, 0.75 }, { 0.5, 0.75, 0, 0.75 }, { 0, 1.1, 0.1, 0.7 } },
			{ detail = 3, blend = 0.3, colour = WHITE }
		)
		for _, x in { -0.45, 0.45 } do
			bale:Add(Shape.box(V(0.22, 1.7, 1.62), { round = 0.1, steps = 1, colour = BLUE }), x, 0.8, 0)
		end
		return toon(make, bale:Flat(0), nil, { line = 0.08 })
	end,
	["toon/good_star"] = function(make)
		local Shape = make.Shape
		local jar = open(
			Shape,
			{ { 0.8, 0 }, { 0.95, 0.4 }, { 0.9, 1.3 }, { 0.6, 1.6 }, { 0.75, 1.75 }, { 0.7, 2 }, { 0, 2.05 } },
			0xCDEBFF,
			14
		)
		jar:Split(function(_, y)
			return y - 1.62
		end, BARK)
		local stars = Shape.new()
		for i, at in { { -0.35, 0.5 }, { 0.32, 0.6 }, { 0, 1.1 } } do
			Bits.on(jar, Bits.badge(Shape, "star", 0.62, GOLD, 0.1):Turn(0, 0, i * 25), at[1], at[2], stars)
		end
		return toon(make, jar, stars, { line = 0.08, shine = true })
	end,
	["toon/good_stone"] = function(make)
		local Shape = make.Shape
		local pile = Shape.new()
		for i, at in { { -0.62, 0.55, 0.1, RED }, { 0.62, 0.55, -0.1, GOLD }, { 0, 1.65, 0, GREEN } } do
			pile:Add(
				Shape.box(V(1.1, 1.1, 1.1), { round = 0.18, steps = 1, colour = at[4] }):Turn(0, i * 17, 0),
				at[1],
				at[2],
				at[3]
			)
		end
		return toon(make, pile, nil, { line = 0.08 })
	end,

	-- What somebody at work has in mind: a cloud, flat like a picture, two puffs below it. Front +z; what floats before it is a real work.
	["toon/work_thought"] = function(make)
		local Shape = make.Shape
		local cloud = Shape.new()
		for _, puff in
			{
				{ 0, 0, 3.1 },
				{ -2.2, -0.3, 2.2 },
				{ 2.2, -0.3, 2.2 },
				{ -1.1, 1.5, 2.1 },
				{ 1.3, 1.4, 2 },
				{ 0.5, -3.7, 0.75 },
				{ -0.1, -5, 0.45 },
			}
		do
			cloud:Add(
				Shape.ball(Vector3.new(2 * puff[3], 2 * puff[3], 0.7), 2):Paint(0xFFFDF4),
				puff[1],
				puff[2],
				0
			)
		end
		return { make.Craft.piece(cloud, "SmoothPlastic") }
	end,

	-- The washing line at the gate: two crooked posts and the string between them, as shared Client Line.luau has its curve.
	["toon/work_line"] = function(make)
		local Shape = make.Shape
		local posts, string = Shape.new(), {}
		for _, side in { -1, 1 } do
			posts:Add(Shape.tube({
				{ side * 8.9, 0, 0 },
				{ side * 9.1, 3.4, 0.1 },
				{ side * 8.7, 6.9, 0 },
			}, function(t)
				return 0.36 - 0.1 * t
			end, { sides = 8, smooth = 1, cap = "round", colour = BARK }))
			posts:Add(ball(Shape, 0.8, 0.8, 0.8, if side < 0 then RED else BLUE, 2), side * 8.7, 7.1, 0)
			posts:Add(Bits.pebble(Shape, 1.3, STONE, side + 3), side * 9.3, 0, 0.5)
		end
		for i = 0, 8 do
			local x = -8.6 + i * 2.15
			string[i + 1] = { x, 6.4 - 1.3 * (1 - (x / 8.6) ^ 2), 0 }
		end
		posts:Add(Shape.tube(string, 0.07, { sides = 5, smooth = 1, colour = CREAM }))
		return toon(
			make,
			posts,
			meadow(Shape, Shape.new(), { { -9.6, 0.8, 1.2, PINK }, { 9.5, 0.9, 1.1, GOLD } }),
			{ line = 0.08 }
		)
	end,
	["toon/work_peg"] = function(make)
		local Shape = make.Shape
		local peg = plank(Shape, 0.2, 0.75, 0.3, GOLD):Move(0, -0.12, 0)
		return { make.Craft.piece(peg:Add(ball(Shape, 0.3, 0.3, 0.36, RED, 1), 0, 0.08, 0), "SmoothPlastic") }
	end,

	-- The lantern that says good night: a shepherd's crook, a moon hangs from it. The moon is a piece of its own, dull or lit.
	["toon/work_lantern"] = function(make)
		local Shape = make.Shape
		local crook = Shape.tube({
			{ 0, 0, 0 },
			{ -0.15, 3.2, 0 },
			{ 0, 6.6, 0 },
			{ 0.55, 7.8, 0 },
			{ 1.4, 7.7, 0 },
			{ 1.55, 6.9, 0 },
		}, function(t)
			return 0.3 - 0.13 * t
		end, { sides = 8, smooth = 2, cap = "round", colour = BARK })
		crook:Add(Bits.pebble(Shape, 1.5, STONE, 5), 0.2, 0, 0.3)
		return toon(
			make,
			crook,
			meadow(Shape, Shape.new(), { { -0.7, 0.5, 1.1, WHITE }, { 0.9, 0.7, 0.9 } }),
			{ line = 0.08 }
		)
	end,
	["toon/work_moon"] = function(make)
		return { make.Craft.piece(moon(make.Shape, 0xC9C4D8), "SmoothPlastic") }
	end,
	["toon/work_moon_lit"] = function(make)
		return { make.Craft.lamp(moon(make.Shape, 0xFFE27A), { depth = 0.25 }) }
	end,

	-- ─── What the rain cloud makes: a lens of dew, three cans, a bath on a string, weather on a string ──
	["toon/made_dew"] = function(make)
		local Shape = make.Shape
		local stalk = Shape.tube({ { 0, 0, 0 }, { 0.2, 0.9, 0 }, { 0, 1.7, 0 } }, function(t)
			return 0.16 - 0.08 * t
		end, { sides = 5, smooth = 1, cap = "round", colour = GREEN })
		stalk:Add(ball(Shape, 1.3, 1.3, 1.3, BLUE, 1), 0, 2.25, 0)
		return toon(
			make,
			stalk,
			ball(Shape, 0.36, 0.36, 0.2, WHITE, 1):Move(-0.25, 2.5, 0.6),
			{ line = 0.08 }
		)
	end,
	["toon/made_cans"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i, colour in { RED, BLUE, ORANGE } do
			local x = (i - 2) * 1.5
			all:Add(open(Shape, { { 0, 0 }, { 0.55, 0.05 }, { 0.5, 1.1 }, { 0, 1.15 } }, colour, 6), x, 0, 0)
			all:Add(
				Shape.tube(
					{ { 0.35, 0.3, 0 }, { 1, 1.25, 0 } },
					0.12,
					{ sides = 3, smooth = 1, colour = colour }
				),
				x,
				0,
				0
			)
			all:Add(
				Shape.tube(
					{ { -0.45, 0.4, 0 }, { -0.8, 0.9, 0 }, { -0.3, 1.45, 0 } },
					0.09,
					{ sides = 3, smooth = 1, colour = INK }
				),
				x,
				0,
				0
			)
		end
		return toon(make, all, nil, { line = 0.07 })
	end,
	["toon/made_bathcloud"] = landmark(function(make)
		local Shape = make.Shape
		local cloud = Shape.new()
		for _, at in
			{
				{ 0, 5.4, 0, 5.2 },
				{ -2.6, 5, 0.2, 3.4 },
				{ 2.7, 5.1, 0, 3.6 },
				{ -0.9, 6.9, -0.3, 3.2 },
				{ 1.4, 6.6, 0.3, 2.8 },
			}
		do
			cloud:Add(ball(Shape, at[4], at[4] * 0.8, at[4] * 0.8, WHITE, 1), at[1], at[2], at[3])
		end
		cloud:Add(
			Shape.tube(
				{ { 0.4, 3.4, 0 }, { -0.3, 1.8, 0.2 }, { 0, 0, 0 } },
				0.08,
				{ sides = 4, smooth = 1, colour = CREAM }
			)
		)
		for _, side in { -1, 1 } do
			cloud:Add(ball(Shape, 0.5, 0.7, 0.4, INK, 1), side * 0.9, 5.6, 2.15)
		end
		for _, at in { { -3.8, 2.4, 0.7 }, { 3.4, 3, 1 }, { 2.3, 1.4, 0.6 } } do
			cloud:Add(ball(Shape, at[3], at[3], at[3], PINK, 1), at[1], at[2], 1.2)
		end
		return toon(make, cloud)
	end),
	["toon/made_weather"] = landmark(function(make)
		local Shape = make.Shape
		local cloud = Shape.new()
		for _, at in { { 0, 6.4, 3.8 }, { -1.9, 6, 2.6 }, { 1.9, 6.1, 2.8 } } do
			cloud:Add(ball(Shape, at[3], at[3] * 0.75, at[3] * 0.75, 0xB8D4FF, 1), at[1], at[2], 0)
		end
		for i, colour in { RED, GOLD, PURPLE } do
			local r, line = 4.3 - 0.45 * i, {}
			for k = 0, 4 do
				local a = math.rad(k * 45)
				line[k + 1] = { r * math.cos(a), 1.2 + r * math.sin(a), -0.6 }
			end
			cloud:Add(Shape.tube(line, 0.19, { sides = 4, colour = colour }))
		end
		cloud:Add(
			Shape.tube(
				{ { 0, 5, 0.6 }, { 0.5, 2.6, 0.8 }, { -0.2, 0, 0.6 } },
				0.08,
				{ sides = 4, smooth = 1, colour = CREAM }
			)
		)
		for _, side in { -1, 1 } do
			cloud:Add(ball(Shape, 0.4, 0.55, 0.3, INK, 1), side * 0.7, 6.6, 1.45)
		end
		return toon(make, cloud)
	end),

	-- ─── What the collector makes: a button on its thread, three pinches of stardust, a net with a hole, a moon of one's own ──
	["toon/made_button"] = function(make)
		local Shape = make.Shape
		local button = Shape.lathe(
			{ { 0, -0.18 }, { 0.75, -0.14 }, { 0.78, 0.12 }, { 0.55, 0.2 }, { 0, 0.12 } },
			{ sides = 10, colour = RED }
		)
		button:Turn(90, 0, 0)
		button:Move(0, 1.5, 0)
		for _, x in { -0.22, 0.22 } do
			button:Add(ball(Shape, 0.2, 0.2, 0.12, INK, 1), x, 1.5, 0.2)
		end
		button:Add(
			Shape.tube(
				{ { -0.22, 1.5, 0.3 }, { 0.22, 1.5, 0.3 }, { 0.9, 0.5, 0.2 }, { 0.2, 0, 0.6 } },
				0.05,
				{ sides = 3, smooth = 1, colour = CREAM }
			)
		)
		return toon(make, button, nil, { line = 0.07 })
	end,
	["toon/made_stardust"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i, colour in { PURPLE, BLUE, PINK } do
			local x = (i - 2) * 1.2
			all:Add(
				open(
					Shape,
					{ { 0, 0 }, { 0.5, 0.15 }, { 0.52, 0.6 }, { 0.14, 1.05 }, { 0.3, 1.35 }, { 0, 1.3 } },
					colour,
					6
				),
				x,
				0,
				0
			)
			all:Add(ball(Shape, 0.34, 0.34, 0.22, GOLD, 1), x, 0.55, 0.5)
		end
		return toon(make, all, nil, { line = 0.07 })
	end,
	["toon/made_net"] = landmark(function(make)
		local Shape = make.Shape
		local hoop = {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			hoop[i + 1] = { 3 * math.cos(a), 4.8 + 3 * math.sin(a), 0 }
		end
		local net = Shape.tube(hoop, 0.3, { sides = 4, smooth = 1, colour = PURPLE })
		-- the strings stop short of the middle: that is the hole
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			net:Add(Shape.tube({
				{ 2.9 * math.cos(a), 4.8 + 2.9 * math.sin(a), 0 },
				{ 1.1 * math.cos(a), 4.8 + 1.1 * math.sin(a), -0.5 },
			}, 0.08, { sides = 3, smooth = 1, colour = CREAM }))
		end
		net:Add(
			Shape.tube(
				{ { 1.3, 2.1, 0 }, { 2.6, 0, 0.2 } },
				0.3,
				{ sides = 5, smooth = 1, cap = "round", colour = BARK }
			)
		)
		for _, at in { { -3.4, 7.6, GOLD }, { 3.6, 6.4, BLUE }, { -2.9, 1.6, PINK } } do
			net:Add(ball(Shape, 0.7, 0.7, 0.5, at[3], 1), at[1], at[2], 0.3)
		end
		return toon(make, net, nil, { line = 0.1 })
	end),
	["toon/made_moon"] = landmark(function(make)
		local Shape = make.Shape
		local crescent = moon(Shape, GOLD):Scale(3.6)
		crescent:Move(0, 4.2, 0)
		for _, y in { 0.7, -0.5 } do
			crescent:Add(ball(Shape, 0.4, 0.55, 0.3, INK, 1), -3.3, 4.2 + y, 1.4)
		end
		crescent:Add(
			Shape.tube(
				{ { -1, 0, 0 }, { -0.4, 0.8, 0 }, { 0.6, 1.1, 0 } },
				0.35,
				{ sides = 5, cap = "round", colour = CREAM }
			)
		)
		return toon(make, crescent)
	end),

	-- ─── What the dynamo makes: a glow-worm in a jar, a string of lamps, a thunder ball, a big wheel ──
	["toon/made_glowworm"] = function(make)
		local Shape = make.Shape
		local jar =
			open(Shape, { { 0, 0 }, { 0.75, 0.1 }, { 0.75, 1.7 }, { 0.45, 2.05 }, { 0.5, 2.2 } }, 0xBFEFFF, 8)
		jar:Add(ball(Shape, 0.55, 0.45, 0.45, GOLD, 1), -0.3, 0.7, 0.7)
		jar:Add(ball(Shape, 0.45, 0.4, 0.4, GOLD, 1), 0.15, 0.9, 0.7)
		jar:Add(ball(Shape, 0.18, 0.22, 0.14, INK, 1), 0.3, 0.98, 0.95)
		return toon(make, jar, nil, { line = 0.07 })
	end,
	-- One third of a side of the yard, 24 studs of string with its lamp in the middle; it lies along x around 0.
	["toon/made_lamps"] = function(make)
		local Shape = make.Shape
		local string = Shape.tube(
			{ { -12, 0.9, 0 }, { -5, 0.2, 0 }, { 0, 0, 0 }, { 5, 0.2, 0 }, { 12, 0.9, 0 } },
			0.09,
			{ sides = 3, smooth = 1, colour = INK }
		)
		string:Add(ball(Shape, 1.1, 1.3, 1.1, GOLD, 1), 0, -0.75, 0)
		return toon(make, string, nil, { line = 0.07, floor = -2, trim = false })
	end,
	["toon/made_thunder"] = landmark(function(make)
		local Shape = make.Shape
		local all = ball(Shape, 4.6, 4.6, 4.6, 0x7A5CFF, 2):Move(0, 3.6, 0)
		for i = 0, 7 do
			local a = i / 8 * 2 * math.pi
			local x, y = math.cos(a), math.sin(a)
			all:Add(Shape.tube({
				{ 2 * x, 3.6 + 2 * y, 0 },
				{ 2.9 * x - 0.4 * y, 3.6 + 2.9 * y + 0.4 * x, 0 },
				{ 3.7 * x, 3.6 + 3.7 * y, 0 },
			}, 0.2, { sides = 3, smooth = 1, cap = "round", colour = GOLD }))
		end
		for _, side in { -1, 1 } do
			all:Add(ball(Shape, 0.55, 0.75, 0.35, INK, 1), side * 0.75, 4.1, 2.25)
		end
		return toon(make, all)
	end),
	["toon/made_wheel"] = landmark(function(make)
		local Shape = make.Shape
		local rim = {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			rim[i + 1] = { 3.6 * math.cos(a), 4.5 + 3.6 * math.sin(a), 0 }
		end
		local all = Shape.tube(rim, 0.24, { sides = 3, smooth = 1, colour = RED })
		for i, colour in { GOLD, BLUE, GREEN, PINK, ORANGE, PURPLE } do
			local a = i / 6 * 2 * math.pi
			local x, y = 3.6 * math.cos(a), 4.5 + 3.6 * math.sin(a)
			all:Add(
				Shape.tube({ { 0, 4.5, 0 }, { x, y, 0 } }, 0.1, { sides = 3, smooth = 1, colour = CREAM })
			)
			all:Add(Shape.box(V(1.1, 0.8, 1), { colour = colour }), x, y - 0.35, 0.3)
		end
		for _, side in { -1, 1 } do
			all:Add(
				Shape.tube(
					{ { side * 2.2, 0, 0.7 }, { 0, 4.5, 0.5 } },
					0.3,
					{ sides = 3, smooth = 1, cap = "round", colour = BARK }
				)
			)
		end
		all:Add(ball(Shape, 1.1, 1.1, 0.7, GOLD, 1), 0, 4.5, 0.7)
		return toon(make, all, nil, { line = 0.09 })
	end),

	-- ─── What the copier makes: paper you, three of a kind, the mirror, a home in a glass ball ──
	["toon/made_paper"] = function(make)
		local Shape = make.Shape
		local you = Shape.slab({
			{ -1, 0.3 },
			{ 1, 0.3 },
			{ 1.25, 1.5 },
			{ 1.05, 2.5 },
			{ 1.2, 3.4 },
			{ 0.5, 2.9 },
			{ -0.5, 2.9 },
			{ -1.2, 3.4 },
			{ -1.05, 2.5 },
			{ -1.25, 1.5 },
		}, 0.12, { colour = WHITE })
		for _, side in { -1, 1 } do
			you:Add(ball(Shape, 0.3, 0.42, 0.14, INK, 1), side * 0.45, 2.05, 0.1)
		end
		you:Add(Shape.box(V(2.4, 0.3, 1.1), { colour = ORANGE }), 0, 0.15, 0)
		return toon(make, you, nil, { line = 0.08 })
	end,
	["toon/made_triple"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i, colour in { RED, ORANGE, GOLD } do
			local x, y = (i - 2) * 1.15, if i == 2 then 1.5 else 0.5
			all:Add(Shape.box(V(2, 0.95, 1), { round = 0.2, steps = 1, colour = colour }), x, y, 0)
		end
		return toon(make, all, nil, { line = 0.07 })
	end,
	["toon/made_mirror"] = landmark(function(make)
		local Shape = make.Shape
		local frame, glass = {}, {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			frame[i + 1] = { 2.6 * math.cos(a), 4.6 + 3.4 * math.sin(a), 0 }
			if i < 10 then
				glass[i + 1] = { 2.5 * math.cos(a), 4.6 + 3.3 * math.sin(a) }
			end
		end
		local all = Shape.tube(frame, 0.45, { sides = 4, smooth = 1, colour = GOLD })
		all:Add(Shape.slab(glass, 0.2, { colour = 0xBFE4FF }))
		for _, side in { -1, 1 } do
			all:Add(
				Shape.tube(
					{ { side * 2, 2.4, 0 }, { side * 2.9, 0, 0.8 } },
					0.35,
					{ sides = 4, smooth = 1, cap = "round", colour = PURPLE }
				)
			)
			all:Add(ball(Shape, 0.55, 0.75, 0.25, INK, 1), side * 0.8, 5, 0.25)
		end
		all:Add(ball(Shape, 1.2, 1.2, 0.8, PINK, 1), 0, 8.4, 0)
		return toon(make, all, nil, { line = 0.09 })
	end),
	["toon/made_globe"] = landmark(function(make)
		local Shape = make.Shape
		local all = Shape.lathe(
			{ { 0, 0 }, { 2.8, 0.2 }, { 2.2, 1.6 }, { 0, 1.7 } },
			{ sides = 10, colour = BARK }
		)
		local hoop = {}
		for i = 0, 10 do
			local a = i / 10 * 2 * math.pi
			hoop[i + 1] = { 3.1 * math.cos(a), 4.7 + 3.1 * math.sin(a), 0 }
		end
		all:Add(Shape.tube(hoop, 0.2, { sides = 4, smooth = 1, colour = BLUE }))
		all:Add(Shape.box(V(2.4, 1.8, 1.8), { colour = CREAM }), 0, 2.7, 0)
		all:Add(Shape.slab({ { -1.6, 0 }, { 1.6, 0 }, { 0, 1.5 } }, 2.1, { colour = RED }), 0, 3.6, 0)
		all:Add(Shape.box(V(0.6, 0.9, 0.2), { colour = INK }), 0, 2.3, 0.95)
		for _, at in { { -2, 5.5 }, { 1.7, 6.2 }, { -0.6, 6.8 }, { 2.3, 4.2 }, { -2.3, 3.6 }, { 0.6, 5.4 } } do
			all:Add(ball(Shape, 0.4, 0.4, 0.4, WHITE, 1), at[1], at[2], 0.2)
		end
		return toon(make, all, nil, { line = 0.09 })
	end),
}
