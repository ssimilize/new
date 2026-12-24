--[[
	What one builds, digs and finds in a land of cubes, ground on y = 0, front +z:
		mine        an isle cut open in front: a tunnel with rails, a lamp, a cart full of crystals, crystals in the walls; 66 across
		pond        an isle with a pond, a square duck and her square duckling, reeds, and water that falls over its edge; 60 across
		house       a house somebody has not finished, and the builder: a bunny with a yellow helmet on her scaffold, the plan upside down
		arch        a rainbow in steps, 88 across, its feet at y = 0
		pig         a pig like a parcel, a flower behind its ear; 14 long
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Cube = require(script.Parent.Parent.Cube)

type Put = (number, number, number, any, number, number, number, number?) -> ()

-- box(w, h, d, colour, x, y, z, round): one more box in `into`.
local function boxes(Shape: any, into: any): Put
	return function(w, h, d, colour, x, y, z, round)
		into:Add(Cube.box(Shape, w, h, d, colour, round), x, y, z)
	end
end

-- An isle of cubes, `reach` cubes from its middle to its edge; `keep` says which cubes are left out.
local function isle(cells: any, reach: number, keep: ((number, number, number) -> boolean)?)
	local function set(x: number, y: number, z: number, colour: any)
		if not keep or keep(x, y, z) then
			Cube.set(cells, x, y, z, colour)
		end
	end
	local wide = math.ceil(reach)
	for x = -wide, wide do
		for z = -wide, wide do
			local far = math.sqrt(x * x + z * z) + 0.35 * math.sin(x * 2 + z * 3)
			if far < reach then
				set(x, -1, z, Cube.GRASS)
				local deep = math.floor((reach + 0.2 - far) * 1.1)
				for y = -2 - deep, -2 do
					set(x, y, z, if y == -2 then Cube.EARTH elseif y % 2 == 0 then Cube.CLAY else Cube.STONE)
				end
			end
		end
	end
end

local CRYSTAL = { 0x7DF0E4, 0xFF9DE0, 0xB79CFF }

-- Three cubes on their corners, one large and two small: a crystal, as far as one can say that in cubes.
local function crystal(Shape: any, into: any, x: number, y: number, z: number, size: number, index: number)
	local colour = CRYSTAL[index % 3 + 1]
	into:Add(Cube.box(Shape, size, size * 2.1, size, colour, 0):Turn(0, 45, 10), x, y + size * 0.8, z)
	into:Add(
		Cube.box(Shape, size * 0.6, size * 1.3, size * 0.6, 0xF4FFFF, 0):Turn(0, 45, -24),
		x + size * 0.9,
		y + size * 0.4,
		z + size * 0.2
	)
	into:Add(
		Cube.box(Shape, size * 0.55, size * 1.1, size * 0.55, colour, 0):Turn(20, 30, 28),
		x - size * 0.8,
		y + size * 0.3,
		z + size * 0.4
	)
end

local function mine(make)
	local Shape = make.Shape
	local cells = {}
	-- A hill four cubes high, a tunnel through its middle, three wide and three high.
	for x = -5, 5 do
		for z = -4, 3 do
			local far = math.sqrt(x * x + (z + 0.5) ^ 2 * 1.5)
			local top = math.floor(5.6 - far * 0.78 + 0.5 * math.sin(x * 1.9 + z * 1.3))
			for y = 0, math.min(5, top) do
				local tunnel = math.abs(x) <= 1 and y <= 2 and z >= -2
				if not tunnel and far < 5.8 then
					Cube.set(
						cells,
						x,
						y,
						z,
						if y == math.min(5, top)
							then Cube.GRASS
							elseif y >= top - 1 then Cube.EARTH
							else Cube.STONE
					)
				end
			end
		end
	end
	isle(cells, 5.8)
	local out = Cube.land(Shape, 6, cells)
	local box = boxes(Shape, out)
	-- Beams, and a lamp that hangs from them.
	for _, z in { 9, 22 } do
		for side = -1, 1, 2 do
			box(2, 17, 2, Cube.WOOD, side * 8, 8.5, z)
		end
		box(20, 2.4, 2.4, Cube.BARK, 0, 17.6, z)
	end
	box(0.6, 3, 0.6, Cube.INK, 0, 15.4, 22)
	box(3.4, 3.8, 3.4, 0xFFE68A, 0, 12.4, 22, 0.5)
	box(4, 0.8, 4, Cube.BARK, 0, 14.6, 22)
	-- Rails out of the dark over the edge of the isle: whoever built them has not thought further.
	for side = -1, 1, 2 do
		box(0.9, 0.9, 48, 0xC9CDE0, side * 4, 0.9, 14, 0)
	end
	for i = 0, 7 do
		box(11.4, 0.7, 2, Cube.BARK, 0, 0.35, -7 + i * 6, 0)
	end
	-- The cart.
	box(11, 6.4, 11, 0x7E8AB8, 0, 5.4, 28, 0.8)
	box(12.2, 1.6, 12.2, 0x5A6494, 0, 8.6, 28, 0.4)
	for side = -1, 1, 2 do
		for _, z in { 25, 31 } do
			box(1.4, 3.4, 3.4, Cube.INK, side * 4.6, 2.2, z, 0.4)
		end
	end
	Cube.eye(Shape, out, -2.4, 6, 33.6, 2.1, "open")
	Cube.eye(Shape, out, 2.4, 6, 33.6, 2.1, "open")
	box(2.4, 0.8, 0.5, Cube.INK, 0, 3.8, 33.7, 0)
	crystal(Shape, out, -2.4, 8, 27, 3.6, 0)
	crystal(Shape, out, 2.6, 8, 29.4, 3, 1)
	for i, p in
		{
			{ -14, 1, 23, 4 },
			{ 15, 0, 22, 4.6 },
			{ -21, 0, 13, 3.4 },
			{ -7, 9, 6, 2.6 },
			{ 7, 4, 3, 2.8 },
			{ 6, 29, -4, 3.6 },
			{ 22, 1, 9, 3 },
		}
	do
		crystal(Shape, out, p[1], p[2], p[3], p[4], i)
	end
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local function duck(
	Shape: any,
	into: any,
	x: number,
	y: number,
	z: number,
	s: number,
	colour: any,
	turn: number
)
	local one = Shape.new()
	local box = boxes(Shape, one)
	box(5 * s, 3.4 * s, 7 * s, colour, 0, 1.7 * s, 0, 0.7 * s)
	box(2.4 * s, 2 * s, 2 * s, colour, 0, 3.6 * s, -3.6 * s, 0.4 * s)
	box(3.6 * s, 4.4 * s, 3.6 * s, colour, 0, 5 * s, 2.6 * s, 0.7 * s)
	box(2.8 * s, 0.9 * s, 2.2 * s, 0xFF9A2E, 0, 4.4 * s, 5.2 * s, 0.3 * s)
	for side = -1, 1, 2 do
		box(0.7 * s, 2 * s, 4 * s, 0xE8C9A8, side * 2.7 * s, 2.4 * s, -0.4 * s, 0.25 * s)
		Cube.eye(Shape, one, side * 1.1 * s, 6 * s, 4.45 * s, 0.95 * s, "open")
	end
	into:Add(one:Turn(0, turn, 0), x, y, z)
end

local function pond(make)
	local Shape = make.Shape
	local cells = {}
	isle(cells, 5.4)
	local function wet(x: number, z: number): boolean
		return math.abs(x - 0.5) + math.abs(z - 1) * 0.8 < 3.4 or (x == 2 and z > 0 and z < 6)
	end
	for x = -5, 5 do
		for z = -5, 5 do
			if cells[x .. ",-1," .. z] and wet(x, z) then
				Cube.set(cells, x, -1, z, if (x + z) % 3 == 0 then 0x9ADCFA else Cube.BLUE)
			end
		end
	end
	-- A small hill behind, the spring comes out of it.
	for x = -3, 3 do
		for z = -5, -3 do
			local top = math.floor(3.4 - math.abs(x) * 0.7 - math.abs(z + 4) * 0.8)
			for y = 0, top do
				Cube.set(
					cells,
					x,
					y,
					z,
					if y == top then Cube.GRASS elseif y == top - 1 then Cube.EARTH else Cube.STONE
				)
			end
		end
	end
	local out = Cube.land(Shape, 6, cells)
	local box = boxes(Shape, out)
	for i = 0, 2 do
		box(6, 6, 2.4, if i % 2 == 0 then 0x9ADCFA else Cube.BLUE, 3, 13 - i * 6, -14 + i * 1.4, 0)
	end
	-- Over the edge, in steps that get smaller.
	for i = 0, 5 do
		box(8 - i * 0.7, 7, 3.4, if i % 2 == 0 then 0x9ADCFA else Cube.BLUE, 12, -4 - i * 7, 31 + i * 1.3, 0)
	end
	for i = 0, 3 do
		box(3 - i % 2, 3 - i % 2, 3, 0xF4FFFF, 9 + i * 2.4, -45 - i % 2 * 2, 39, 0)
	end
	duck(Shape, out, -1, -0.6, 6, 1.5, Cube.WHEAT, 24)
	duck(Shape, out, -11, -0.6, 9, 0.8, 0xFFE58C, 50)
	-- Reeds, and two leaves with a flower.
	for i = 0, 5 do
		local x, z = 17 + i % 3 * 2.6, 2 - i // 3 * 5
		box(0.8, 11 - i % 3 * 2, 0.8, Cube.DEEP, x, 5, z)
		box(1.8, 4, 1.8, Cube.BARK, x, 11 - i % 3, z, 0)
	end
	for _, p in { { -6, 18, 5 }, { 8, 10, 4 } } do
		box(p[3], 0.6, p[3], Cube.LEAF, p[1], 0.3, p[2], 0)
		box(p[3] * 0.5, 1.4, p[3] * 0.5, Cube.ROSE, p[1], 1.2, p[2], 0)
		box(p[3] * 0.24, 2.2, p[3] * 0.24, 0xFFF0B8, p[1], 1.4, p[2], 0)
	end
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local function house(make)
	local Shape = make.Shape
	local cells = {}
	isle(cells, 4.9)
	local out = Cube.land(Shape, 6, cells)
	-- Walls three cubes high at the left, two at the right: she is nearly there.
	local wall = {}
	for x = -3, 3 do
		for z = -2, 2 do
			if math.abs(x) == 3 or math.abs(z) == 2 then
				local high = if x < 0 then 4 elseif x < 2 then 3 else 2
				for y = 0, high do
					local door = z == 2 and x == -1 and y <= 1
					local window = (z == 2 and x == 1 and y == 1) or (math.abs(x) == 3 and z == 0 and y == 1)
					if not door and not window then
						local post = math.abs(x) == 3 and math.abs(z) == 2
						Cube.set(
							wall,
							x,
							y,
							z,
							if post then Cube.BARK elseif y == 0 then Cube.STONE else 0xF6E2C2
						)
					end
				end
			end
		end
	end
	-- Half a roof.
	for x = -4, 0 do
		for z = -3, 3 do
			if x <= -1 or z < 1 then
				Cube.set(
					wall,
					x,
					5 + (if math.abs(z) < 2 then 1 else 0),
					z,
					if (x + z) % 2 == 0 then Cube.RED else 0xD8405A
				)
			end
		end
	end
	out:Add(Cube.land(Shape, 4.6, wall), 0, 0, -4)
	local box = boxes(Shape, out)
	-- A scaffold, and on it the builder.
	for side = -1, 1, 2 do
		box(1.2, 14, 1.2, Cube.WOOD, 14 + side * 6, 7, 11)
	end
	box(15, 1.4, 7, Cube.WOOD, 14, 13, 10, 0)
	for i = 0, 3 do
		box(6, 0.9, 0.9, Cube.WOOD, 14, 2.4 + i * 2.8, 13.6, 0)
	end
	local fur = 0xFFF3EA
	box(6, 6.4, 5, fur, 14, 17, 10, 0.9)
	box(7.4, 6.4, 6, fur, 14, 22.6, 10.4, 1)
	box(6.4, 3.4, 0.8, 0x5A78D8, 14, 16.4, 12.5, 0.2)
	box(8, 2.4, 7, Cube.WHEAT, 14, 26.4, 10.2, 0.8)
	box(8, 0.8, 2.4, Cube.WHEAT, 14, 25.4, 14, 0)
	for side = -1, 1, 2 do
		box(1.9, 7.4, 1.6, fur, 14 + side * 2.2, 30.6, 9.4, 0.5)
		box(0.9, 5, 0.6, 0xFFA8B8, 14 + side * 2.2, 30.4, 10.3, 0)
		Cube.eye(Shape, out, 14 + side * 1.8, 23, 13.5, 1.7, "open")
		box(1.3, 0.8, 0.4, 0xFFA8B0, 14 + side * 2.9, 21, 13.5, 0)
		box(2, 4.6, 2, fur, 14 + side * 3.6, 17.4, 12.4, 0.5)
	end
	box(1.1, 0.8, 0.5, 0xF07088, 14, 21.6, 13.6, 0)
	-- The plan. It is upside down: the drawn roof points to the ground.
	box(9, 6.4, 0.5, 0x6FB6F0, 14, 17.4, 14.4, 0)
	box(4, 2.4, 0.4, 0xFFFFFF, 14, 18.4, 14.7, 0)
	box(2.4, 1, 0.4, 0xFFFFFF, 14, 16.7, 14.7, 0)
	box(1, 0.8, 0.4, 0xFFFFFF, 14, 15.8, 14.7, 0)
	-- Cubes that wait for their turn.
	for i, p in { { -15, 2, 12 }, { -10, 2, 14 }, { -13, 6.2, 13 } } do
		box(4.2, 4.2, 4.2, if i == 2 then Cube.STONE else 0xF6E2C2, p[1], p[2], p[3], 0.3)
	end
	return Cube.with(make, Cube.lit(out, { deep = 0.5 }))
end

local BOW = { 0xFF6B6B, 0xFFA24A, 0xFFE06A, 0x74D86A, 0x62BEF4, 0xB48CF2 }

local function arch(make)
	local Shape = make.Shape
	local cells = {}
	for x = -11, 11 do
		for y = 0, 11 do
			local far = math.sqrt(x * x + y * y)
			local band = math.floor(11.6 - far) + 1
			if band >= 1 and band <= #BOW then
				Cube.set(cells, x, y, 0, BOW[band])
			end
		end
	end
	return Cube.with(make, Cube.lit(Cube.land(Shape, 4, cells), { deep = 0.3 }))
end

local function pig(make)
	local Shape = make.Shape
	local out = Shape.new()
	local box = boxes(Shape, out)
	box(9.4, 8.4, 13, 0xFFB0BE, 0, 7, -1, 1.2)
	box(8.4, 7.6, 6, 0xFFB9C6, 0, 9, 7, 1)
	box(4.4, 3.2, 1.8, 0xF58AA0, 0, 7.4, 10.6, 0.5)
	for side = -1, 1, 2 do
		box(0.9, 1.3, 0.4, 0x9A3C5E, side * 1, 7.4, 11.5, 0)
		box(2.4, 2.8, 1, 0xF58AA0, side * 3.2, 13.6, 7, 0.4)
		Cube.eye(Shape, out, side * 2.6, 10.4, 10.1, 1.7, "open")
		box(1.5, 0.9, 0.4, 0xFF7E96, side * 3.4, 8, 10.1, 0)
		for z = -1, 1, 2 do
			box(2.6, 3.4, 2.6, 0xF598AA, side * 3, 1.7, z * 4 - 1, 0.4)
		end
	end
	-- A tail in three steps, a flower.
	box(1, 1, 2.2, 0xF58AA0, 0, 9, -8.4, 0)
	box(1, 2.2, 1, 0xF58AA0, 0, 10.4, -9.4, 0)
	box(2.2, 1, 1, 0xF58AA0, 0.8, 11.4, -9.4, 0)
	for i = 0, 3 do
		local dx, dy = ({ 1, 0, -1, 0 })[i + 1], ({ 0, 1, 0, -1 })[i + 1]
		box(1.3, 1.3, 0.7, 0xFFFFFF, 4.4 + dx * 1.2, 13.4 + dy * 1.2, 9, 0)
	end
	box(1.2, 1.2, 1, Cube.WHEAT, 4.4, 13.4, 9.2, 0)
	return Cube.with(make, Cube.lit(out, { deep = 0.45 }))
end

return Far.Recipes(
	{
		["meadow/mine"] = { landmark = true, make = mine },
		["meadow/pond"] = { landmark = true, make = pond },
		["meadow/house"] = { landmark = true, make = house },
		["meadow/arch"] = { landmark = true, make = arch },
		["meadow/pig"] = pig,
	},
	{ { "meadow/mine", 0.03 }, { "meadow/pond", 0.03 }, { "meadow/house", 0.02 }, "meadow/pig" },
	{ ["meadow/arch"] = 0.005, ["meadow/mine"] = 0.003, ["meadow/pond"] = 0.003, ["meadow/house"] = 0.004 }
)
