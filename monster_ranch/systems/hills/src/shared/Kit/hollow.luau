-- The Hollows: the door in the flank of a Hill, and the cave behind it. 1 = 1 stud; the cave looks as in shared/Hollow.
local Hollow = require(script.Parent.Parent.Hollow)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local soft, toon = Skin.soft, Skin.toon
local SOIL, DARK, ROOT, LIT = 0xA8683A, 0x7A4526, 0xD9A066, 0xFFE3A0

local function root(Shape: Any, points: { { number } }, thick: number, colour: number): Any
	return Shape.tube(points, function(t)
		return thick * (1 - t * 0.75)
	end, { sides = 6, smooth = 2, colour = colour })
end

local WALL, TOP = Hollow.WIDE + 5, Hollow.HIGH + 5

-- { walls, darker, path }, how large its spots are, what runs along its walls.
local function room(colours: { number }, wave: number, more: (Any) -> Any): Any
	return {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local profile = { { 0, TOP } }
			for i = 1, 9 do
				local a = i / 9 * math.pi / 2
				table.insert(profile, { math.sin(a) * WALL, math.cos(a) * TOP })
			end
			table.insert(profile, { WALL * 0.97, -3 })
			local walls = Shape.lathe(profile, { sides = 30, open = true, colour = colours[1] })
			walls:Split(function(x, y, z)
				return soft(x + y, z, wave, 4) - 0.35
			end, colours[2])
			walls:Flip()
			local floor = Shape.lathe(
				{ { 0, 0 }, { WALL, 0 }, { WALL, -2 }, { 0, -2 } },
				{ sides = 30, colour = colours[1] }
			)
			floor:Split(function(x, _, z)
				-- A path from the way out into the middle.
				return 7 + 2 * soft(x, z, 9, 2) - math.abs(x) - math.max(0, -z - 20)
			end, colours[3])
			local pieces = toon(make, more(Shape), 40, 0.4)
			table.insert(pieces, make.Craft.piece(walls, "SmoothPlastic"))
			table.insert(pieces, make.Craft.piece(floor, "SmoothPlastic"))
			return pieces
		end,
	}
end

-- From the ceiling down the walls: fn(n) -> thickness, colour, how crooked.
local function ribs(Shape: Any, many: number, fn: (number) -> (number, number, number)): Any
	local out = Shape.new()
	for n = 1, many do
		local thick, colour, bent = fn(n)
		local a = (n - 0.5) / many * 2 * math.pi + math.pi / 2 -- none of them stands in the way out
		local c, s = math.cos(a), math.sin(a)
		local points = {}
		for i, p in
			{ { 16, TOP - 3 }, { 33, TOP * 0.74 }, { 47, TOP * 0.42 }, { 52, TOP * 0.08 }, { 51, -1 } }
		do
			local off = bent * (if i % 2 == 0 then 1 else -1)
			points[i] = { c * p[1] - s * off, p[2], s * p[1] + c * off }
		end
		out:Add(root(Shape, points, thick, colour))
	end
	return out
end

local function circle(far: number, y: number, many: number): { { number } }
	local points = {}
	for i = 0, many do
		local a = i / (many + 1) * 2 * math.pi
		points[i + 1] = { math.cos(a) * far, y, math.sin(a) * far }
	end
	return points
end

-- Round the wall at one height, open where one goes out.
local function hoop(Shape: Any, high: number, thick: number, colour: number, wave: number?): Any
	local far = 57.4 * math.sqrt(1 - (high / TOP) ^ 2)
	local points = {}
	for i = 0, 26 do
		local a = math.rad(if high < 18 then 108 + i / 26 * 324 else 90 + i / 26 * 360)
		local y = high + (if wave then math.sin(i * 1.9) * 0.9 else 0)
		points[i + 1] = { math.cos(a) * far, y, math.sin(a) * far }
	end
	return Shape.tube(points, thick, { sides = 5, smooth = 1, colour = colour })
end

local function faces(Shape: Any, r: number, glad: boolean): Any
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(0.24, 0.32, 0.12) * r, 2):Paint(0x2A1838),
			side * r * 0.36,
			r * 0.14,
			r * 0.93
		)
	end
	local bend = if glad then -0.16 else 0.14
	out:Add(Shape.tube({
		{ -r * 0.2, -r * 0.2, r * 0.98 },
		{ 0, -r * 0.2 + bend * r, r },
		{ r * 0.2, -r * 0.2, r * 0.98 },
	}, r * 0.045, { sides = 4, smooth = 1, colour = 0x2A1838 }))
	return out
end

-- A night light on a foot, 6 high: a mushroom, a star, a moon. Out it is grey as everything at night.
local function night(kind: number, on: boolean)
	return function(make: Any)
		local Shape = make.Shape
		local foot = Shape.lathe(
			{ { 0, 2.6 }, { 0.8, 2.4 }, { 0.8, 0.8 }, { 2.2, 0.5 }, { 2.4, 0 }, { 0, -0.2 } },
			{ sides = 10, smooth = 1, colour = 0xE9DDF7, soft = 60 }
		)
		local shade
		if kind == 1 then
			shade = Shape.lathe(
				{ { 0, 3 }, { 2, 2.4 }, { 3.2, 0.6 }, { 2.6, -0.2 }, { 0, 0 } },
				{ sides = 12, smooth = 1, colour = if on then 0xFF9CC2 else 0x7A6A96, soft = 180 }
			):Move(0, 2.4, 0)
		elseif kind == 2 then
			shade = Shape.slab(
				Shape.Outline.star(5, 3, 1.5),
				1.4,
				{ puff = 0.5, rings = 1, colour = if on then 0xFFE76B else 0x857AA0 }
			):Move(0, 5, 0)
		else
			shade =
				Shape.slab(Shape.Outline.crescent(2.8), 1.4, { colour = if on then 0xAEEBFF else 0x6F6C98 })
					:Move(0, 5, 0)
		end
		return {
			make.Craft.piece(foot, "SmoothPlastic"),
			make.Craft.piece(shade, if on then "Neon" else "SmoothPlastic"),
		}
	end
end

return {
	-- An arch of two roots that hold hands, and light from below. Out is +z, 12 high.
	["hollow/door"] = function(make: Any)
		local Shape = make.Shape
		local arch = Shape.new()
		for _, side in { -1, 1 } do
			arch:Add(root(Shape, {
				{ side * 11, -2, 2 },
				{ side * 8.5, 5, 0.5 },
				{ side * 6, 11, 0 },
				{ side * -2, 13.6, 0.4 },
				{ side * -5, 12.4, 1.6 },
			}, 2.4, ROOT))
			arch:Add(root(Shape, {
				{ side * 12, -1, 3 },
				{ side * 16, 1.6, 5 },
				{ side * 21, -1, 8 },
			}, 1.6, ROOT))
		end
		return toon(make, arch, 14, 0.35)
	end,
	["hollow/room_roots"] = room({ SOIL, DARK, 0xE8C48A }, 19, function(Shape)
		-- Roots hang down from the ceiling and run into the walls.
		return ribs(Shape, 9, function(n)
			return 3.2, ROOT, (n * 5) % 4 * 1.6
		end)
	end),
	-- A greenhouse under roots: panes of light between green ribs.
	["hollow/room_green"] = room({ 0xCDEFC2, 0x9FDDA0, 0xE8C48A }, 30, function(Shape)
		local out = ribs(Shape, 8, function()
			return 2, 0x4FA35A, 0
		end)
		for _, high in { 17, 34 } do
			out:Add(hoop(Shape, high, 1.5, 0x4FA35A))
		end
		for i = 0, 5 do -- vines
			local a = i * 1.05 + 0.35
			local far = 41 - i % 3 * 6
			local long = 10 + i % 4 * 4
			local x, z, top = math.cos(a) * far, math.sin(a) * far, 47 * math.sqrt(1 - (far / 59) ^ 2)
			out:Add(
				root(
					Shape,
					{ { x, top, z }, { x + 2, top - long * 0.5, z }, { x, top - long, z } },
					0.9,
					0x5DB85F
				)
			)
			out:Add(Shape.ball(4, 1):Paint(if i % 2 == 0 then 0xFF8FB8 else 0xFFD75E), x, top - long, z)
		end
		return out
	end),
	-- Paper, and somebody has drawn hills and stars all over it.
	["hollow/room_paper"] = room({ 0xF6EEDC, 0xE6D8F4, 0xC9B4EA }, 26, function(Shape)
		local out = Shape.new()
		for n, high in { 9, 20, 30 } do
			local points = {}
			for i = 0, 23 do
				local a = i / 24 * 2 * math.pi
				local y = high + math.sin(a * (5 + n)) * 2.6
				local far = 58 * math.sqrt(1 - (y / 49) ^ 2)
				points[i + 1] = { math.cos(a) * far, y, math.sin(a) * far }
			end
			out:Add(Shape.tube(points, 0.9, { closed = true, sides = 3, colour = 0x4B2A78 }))
		end
		return out
	end),
	-- Boards, pipes along the wall, a line to dry clouds on.
	["hollow/room_wash"] = room({ 0xB7CFF2, 0x9DB9E8, 0xFBF7F2 }, 24, function(Shape)
		local out = ribs(Shape, 8, function()
			return 2.6, 0xFBF7F2, 0
		end)
		out:Add(hoop(Shape, 12, 2, 0xF2B640))
		out:Add(
			Shape.tube(
				{ { -44, 30, -22 }, { -20, 26, -36 }, { 0, 25, -41 }, { 20, 26, -36 }, { 44, 30, -22 } },
				0.5,
				{
					sides = 5,
					smooth = 2,
					colour = 0xFFFFFF,
				}
			)
		)
		for i = 0, 3 do -- taps
			local a = math.rad(200 + i * 46)
			out:Add(Shape.ball(6, 2):Paint(0xE9546B), math.cos(a) * 54, 12, math.sin(a) * 54)
		end
		return out
	end),
	-- The inside of a chest: planks, and hoops of brass.
	["hollow/room_chest"] = room({ 0xC98A55, 0xB57746, 0xEE9DA6 }, 40, function(Shape)
		local out = Shape.new()
		for _, high in { 5, 22, 36 } do
			out:Add(hoop(Shape, high, 2.4, 0xF2C04E))
		end
		out:Add(ribs(Shape, 6, function()
			return 2.6, 0xF2C04E, 0
		end))
		return out
	end),
	-- Knitted all over, in rings, as the inside of a cap.
	["hollow/room_wool"] = room({ 0xF1E6CF, 0xE2CFA8, 0x86B4E4 }, 22, function(Shape)
		local out = Shape.new()
		for n, high in { 4, 13, 22, 30, 37 } do
			out:Add(hoop(Shape, high, 3, if n % 2 == 0 then 0x86B4E4 else 0xFBF3E2, 9))
		end
		return out
	end),
	-- Under water that is not wet: ribs of coral, bubbles on the wall.
	["hollow/room_sea"] = room({ 0x3FB7D9, 0x2A96C4, 0xFFE3A8 }, 21, function(Shape)
		local out = ribs(Shape, 8, function(n)
			return 3, 0xFF8A5C, (n * 3) % 5 * 1.4
		end)
		for i = 0, 25 do
			local a, high = i * 2.4, 6 + (i * 11) % 34
			local far = 57 * math.sqrt(1 - (high / 49) ^ 2)
			out:Add(Shape.ball(3 + i % 4, 1):Paint(0xD9FAFF), math.cos(a) * far, high, math.sin(a) * far)
		end
		return out
	end),
	-- A hangar, and the sky is painted on its wall.
	["hollow/room_sky"] = room({ 0x7FC4F6, 0xFFFFFF, 0xFFE3A8 }, 17, function(Shape)
		local out = Shape.new()
		for n, colour in { 0xFF6B7D, 0xFFB04F, 0xFFE76B, 0x7FE08A, 0x7FB8FF } do
			local bow = {}
			for i = 0, 12 do
				local a = i / 12 * math.pi
				local far = 46 - n * 3
				bow[i + 1] = { math.cos(a) * far, math.sin(a) * far * 0.8, -26 }
			end
			out:Add(Shape.tube(bow, 1.7, { sides = 5, smooth = 1, colour = colour }))
		end
		return out
	end),
	-- Night. He is not afraid as long as you walk.
	["hollow/room_night"] = room({ 0x3B3476, 0x2C2760, 0x6B62B8 }, 28, function(Shape)
		local out = ribs(Shape, 10, function()
			return 2.4, 0x7CC24A, 0
		end)
		for i = 0, 29 do
			local a, high = i * 2.4, 12 + (i * 13) % 32
			local far = 57 * math.sqrt(1 - (high / 49) ^ 2)
			out:Add(
				Shape.ball(1.6 + i % 3 * 0.6, 1):Paint(0xFFF2B0),
				math.cos(a) * far,
				high,
				math.sin(a) * far
			)
		end
		return out
	end),
	-- What one lands on. All about 16 across and flat.
	["hollow/bloom"] = function(make: Any)
		local Shape = make.Shape
		local bloom = Shape.new()
		for i = 0, 6 do
			local a = i / 7 * 2 * math.pi
			bloom:Add(
				Shape.ball(Vector3.new(9, 3.4, 11), 2)
					:Paint(0xFFFFFF)
					:Turn(14, 0, 0)
					:Move(0, 2, 6.4)
					:Turn(0, math.deg(a), 0)
			)
		end
		bloom:Add(Shape.ball(Vector3.new(8, 5, 8), 3):Paint(0xFFD75E), 0, 2.6, 0)
		return toon(make, bloom, 14, 0.3)
	end,
	-- A stone that has a note in it, 10 across, a paw in its top.
	["hollow/stone"] = function(make: Any)
		local Shape = make.Shape
		local stone = Shape.lathe(
			{ { 0, 0.5 }, { 4, 0.6 }, { 4.8, 0.2 }, { 5.2, -0.8 }, { 4.6, -2 }, { 0, -2 } },
			{ sides = 18, smooth = 1, colour = 0xCFC6DA, soft = 60 }
		)
		stone:Add(Shape.ball(Vector3.new(2.8, 0.5, 2.3), 2):Paint(0x8E7FB0), 0, 0.66, -0.7)
		for i = 0, 3 do
			local a = math.rad(28 + i * 41)
			stone:Add(
				Shape.ball(Vector3.new(1.2, 0.5, 1.4), 2):Paint(0x8E7FB0),
				math.cos(a) * 2.3,
				0.66,
				-0.4 + math.sin(a) * 2.2
			)
		end
		return toon(make, stone, 10, 0.2)
	end,
	["hollow/blot"] = function(make: Any)
		local Shape = make.Shape
		local blot = Shape.puff({
			{ 0, 1.4, 0, 6 },
			{ 6, 1.2, 3, 3.6 },
			{ -6, 1.2, -2, 4 },
			{ 2, 1.2, -7, 3 },
			{ -3, 1.2, 7, 2.6 },
		}, { detail = 4, blend = 0.6, colour = 0x3A1F66 })
		for _, side in { -1, 1 } do
			blot:Add(Shape.ball(Vector3.new(2.2, 1.6, 2.6), 2):Paint(0xFFFFFF), side * 2.2, 5.6, 1.6)
			blot:Add(Shape.ball(Vector3.new(1.2, 1.2, 1.4), 2):Paint(0x1B1B2F), side * 2.1, 6.4, 1.9)
		end
		return toon(make, blot, 14, 0.3)
	end,
	-- A tub, white so that the clone says which rain it holds.
	["hollow/tub"] = function(make: Any)
		local Shape = make.Shape
		local tub = Shape.lathe(
			{ { 0, 4.2 }, { 7.4, 4.4 }, { 7.8, 5.6 }, { 9, 5.6 }, { 8.6, 3 }, { 7.6, -0.4 }, { 0, -0.4 } },
			{ sides = 18, smooth = 1, colour = 0xFFFFFF, soft = 50 }
		)
		for i = 0, 5 do
			local a = i * 1.05
			tub:Add(
				Shape.ball(2.6 + i % 3, 2):Paint(0xFFFFFF):Soft(180),
				math.cos(a) * 4.6,
				4.8,
				math.sin(a) * 4.6
			)
		end
		tub:Add(Shape.tube(circle(8.9, 2.4, 17), 0.6, { closed = true, sides = 5, colour = 0xD8D2C8 }))
		return { make.Craft.piece(tub, "SmoothPlastic") }
	end,
	["hollow/blankets"] = function(make: Any)
		local Shape = make.Shape
		local pile = Shape.new()
		for i, colour in { 0x86C5EA, 0xF59BBB, 0xFBD46D, 0xA5D6A0 } do
			local one = Shape.ball(Vector3.new(17 - i, 2.6, 14 - i * 0.6), 3, 4):Paint(colour):Soft(180)
			one:Split(function(x)
				return 1.1 - math.abs(math.abs(x) - 4)
			end, 0xFFF6EA)
			pile:Add(one:Turn(0, i * 23, 0), (i % 2) * 0.8, 0.2 + i * 1.3, 0)
		end
		return { make.Craft.piece(pile, "Fabric") }
	end,
	-- A cup with somebody in it who is asleep, 16 across.
	["hollow/cup"] = function(make: Any)
		local Shape = make.Shape
		local cup = Shape.lathe({
			{ 0, 8.6 },
			{ 6, 8.8 },
			{ 7, 10.6 },
			{ 8, 10.6 },
			{ 7.4, 5 },
			{ 4, 1 },
			{ 9, 0.8 },
			{ 9.4, 0 },
			{ 0, 0 },
		}, { sides = 18, smooth = 1, colour = 0xFFFFFF, soft = 60 })
		cup:Add(
			Shape.tube(
				{ { 7.4, 9, 0 }, { 11.4, 8.6, 0 }, { 11.4, 4.6, 0 }, { 6.6, 4, 0 } },
				0.9,
				{ sides = 6, smooth = 2, colour = 0xFFFFFF }
			)
		)
		local head = Shape.ball(Vector3.new(9, 7, 8), 3):Paint(0x4CCBE0):Soft(180)
		for _, side in { -1, 1 } do
			head:Add(
				Shape.tube(
					{ { side * 2.6, 0.7, 3.7 }, { side * 1.7, 0.1, 4 }, { side * 0.8, 0.7, 4 } },
					0.24,
					{
						sides = 4,
						colour = 0x1B1B2F,
					}
				)
			)
			for i = -1, 1 do
				head:Add(
					Shape.tube(
						{ { side * 3.8, i * 1.2, 0 }, { side * 7, i * 2.8 + 1, 0 } },
						0.6,
						{ sides = 5, colour = 0xFF7A3D }
					)
				)
			end
		end
		cup:Add(head, 0, 11, 0)
		return { make.Craft.piece(cup, "SmoothPlastic", { reflectance = 0.04 }) }
	end,
	-- A small sun, 6 across, glad about everybody.
	["hollow/sun"] = function(make: Any)
		local Shape = make.Shape
		local ball = Shape.ball(6, 3):Paint(0xFFD23E)
		for i = 0, 7 do
			local a = i / 8 * 360
			ball:Add(
				Shape.lathe({ { 0, 2.4, true }, { 0.9, 0 } }, { sides = 5, colour = 0xFFA62E })
					:Move(0, 3.6, 0)
					:Turn(0, 0, a)
			)
		end
		return { make.Craft.piece(ball, "Neon"), make.Craft.piece(faces(Shape, 3, true), "SmoothPlastic") }
	end,
	-- A small storm, 9 across, that would like to be taken seriously.
	["hollow/storm"] = function(make: Any)
		local Shape = make.Shape
		local storm = Shape.puff(
			{ { 0, 0, 0, 3.6 }, { -3.4, -0.4, 0, 2.6 }, { 3.4, -0.4, 0, 2.8 }, { 1, 1.8, -0.6, 2.6 } },
			{ detail = 4, blend = 0.4, colour = 0x7C8CC8 }
		):Soft(180)
		storm:Add(
			Shape.slab(
				{
					{ 0.4, 2 },
					{ -1.4, -0.2 },
					{ -0.2, -0.2 },
					{ -0.8, -2.6 },
					{ 1.4, 0.4 },
					{ 0.2, 0.4 },
					{ 1.2, 2 },
				},
				0.6,
				{
					colour = 0xFFD23E,
				}
			),
			0.4,
			-4.6,
			0
		)
		storm:Add(faces(Shape, 3.7, false))
		return { make.Craft.piece(storm, "SmoothPlastic") }
	end,
	["hollow/light1"] = night(1, false),
	["hollow/light1_on"] = night(1, true),
	["hollow/light2"] = night(2, false),
	["hollow/light2_on"] = night(2, true),
	["hollow/light3"] = night(3, false),
	["hollow/light3_on"] = night(3, true),
	-- One of a hundred lost socks. A heel, a toe, a hem, two stripes; flat enough to jump on. 20 long.
	["hollow/sock"] = function(make: Any)
		local Shape = make.Shape
		local sock = Shape.puff({
			{ 0, 1.6, 6.5, 4 },
			{ 0, 1.8, 0, 4.6 },
			{ 3, 1.6, -5, 4.2 },
			{ 7.5, 1.6, -7, 3.8 },
		}, { detail = 4, blend = 0.6, colour = 0xFFFFFF })
		sock:Split(function(_, _, z)
			return z - 7
		end, 0xFF8FB0)
		sock:Split(function(x)
			return x - 8.4
		end, 0xFF8FB0)
		sock:Split(function(_, _, z)
			return 0.9 - math.abs((z - 3) % 3.4 - 1.7)
		end, 0x8FC8FF)
		return toon(make, sock, 14, 0.3)
	end,
	-- The wall that lights up: two kittens beside a paw as large as the sky. 34 wide, front +z.
	["hollow/picture"] = function(make: Any)
		local Shape = make.Shape
		local wall = Shape.ball(Vector3.new(36, 24, 3), 3, 2.6):Paint(0x5A3A7A)
		local function kitten(x: number, size: number, colour: number): Any
			local cat = Shape.ball(Vector3.new(4, 4.4, 1) * size, 2):Paint(colour):Move(0, 2 * size, 0)
			cat:Add(Shape.ball(Vector3.new(3.6, 3.1, 1.2) * size, 2):Paint(colour), 0, 5 * size, 0.1)
			for _, side in { -1, 1 } do
				cat:Add(
					Shape.lathe({ { 0, 2 * size, true }, { 0.8 * size, 0 } }, { sides = 4, colour = colour }),
					side * 1.1 * size,
					6 * size,
					0
				)
				cat:Add(
					Shape.ball(Vector3.one * 0.55 * size, 1):Paint(0x2A1838),
					side * 0.8 * size,
					5.1 * size,
					0.7 * size
				)
			end
			return cat:Move(x, -9, 1.5)
		end
		wall:Add(kitten(-9, 1.25, LIT))
		wall:Add(kitten(-3, 1, 0xFFB52E))
		-- Only the toes fit into the picture.
		for i = 0, 2 do
			wall:Add(
				Shape.ball(Vector3.new(6.4, 12, 1.6), 2):Paint(0xFFD9EA),
				4.5 + i * 5,
				3 - math.abs(i - 1) * 1.4,
				1.6
			)
		end
		return toon(make, wall, 30, 0.35)
	end,
}
