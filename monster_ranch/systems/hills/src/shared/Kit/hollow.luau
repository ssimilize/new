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
	["hollow/room"] = {
		landmark = true,
		make = function(make: Any)
			local Shape = make.Shape
			local wide, high = Hollow.WIDE + 5, Hollow.HIGH + 5
			local profile = { { 0, high } }
			for i = 1, 9 do
				local a = i / 9 * math.pi / 2
				table.insert(profile, { math.sin(a) * wide, math.cos(a) * high })
			end
			table.insert(profile, { wide * 0.97, -3 })
			local room = Shape.lathe(profile, { sides = 30, open = true, colour = SOIL })
			room:Split(function(x, y, z)
				return soft(x + y, z, 19, 4) - 0.35
			end, DARK)
			room:Flip()
			local out = make.Craft.piece(room, "SmoothPlastic")
			local floor = Shape.lathe(
				{ { 0, 0 }, { wide, 0 }, { wide, -2 }, { 0, -2 } },
				{ sides = 30, colour = SOIL }
			)
			floor:Split(function(x, _, z)
				-- A path of trodden light sand from the way out into the middle.
				return 7 + 2 * soft(x, z, 9, 2) - math.abs(x) - math.max(0, -z - 20)
			end, 0xE8C48A)
			-- Roots hang down from the ceiling and run into the walls.
			local roots = Shape.new()
			for i = 0, 8 do
				local a = i * 0.698 + 0.35
				local c, s = math.cos(a), math.sin(a)
				roots:Add(root(Shape, {
					{ c * 16, high - 3, s * 16 },
					{ c * 33, high * 0.74, s * 33 },
					{ c * 47, high * 0.42, s * 47 },
					{ c * 52, high * 0.08, s * 52 },
					{ c * 47, -1, s * 47 },
				}, 3.2, ROOT))
			end
			local pieces = toon(make, roots, 40, 0.4)
			table.insert(pieces, out)
			table.insert(pieces, make.Craft.piece(floor, "SmoothPlastic"))
			return pieces
		end,
	},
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
