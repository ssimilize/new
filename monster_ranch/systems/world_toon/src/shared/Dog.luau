--[[
	Dog: the hills around the meadow are a sausage dog who lay down here one day, 5,000 studs from his nose to his tail. Grass has
	grown on his back, and trees. Drawn in the frame of the map: the tower is the origin.

		Dog.HEAD              the angle of his head, in turns; his chin lies on the grass, his tongue in the river
		Dog.EYES              where his eyes are, in the frame of the head (front +z, the ground at 0)
		Dog.spots()           the meadows on his back: { { x, y, z, radius } }, for the paint and for the trees
		Dog.body(make, steps, across, fine) -> shape
]]

type Any = any

local TAU = 2 * math.pi
local WHEAT, HONEY, CARAMEL, GRASS = 0xFFDD94, 0xF2B75E, 0xC98444, 0x93D269

local Dog = {}

Dog.HEAD = 0.3125
Dog.RADIUS = 806
-- at, turn and tilt: the middle of the ball in its socket and where it looks, as Craft/Carve sets it in (degrees); for the lids.
Dog.EYES = { y = 119, size = 46, apart = 0.92, at = { 38.5, 115.7, 79.3 }, turn = 24.5, tilt = -20 }
Dog.WHEAT = WHEAT
Dog.CARAMEL = CARAMEL

local FROM, TILL = 0.2, TAU - 0.3 -- radians from the head: neck and rump

-- Half as wide and as high as he is at t from 0 (neck) to 1 (rump), and how far out he lies there.
local function girth(t: number): (number, number, number)
	local shoulder = math.exp(-((t - 0.05) / 0.028) ^ 2)
	local hip = math.exp(-((t - 0.955) / 0.03) ^ 2)
	local roll = math.sin(t * 38) * 0.5 + math.sin(t * 23 + 1) * 0.5
	local wide = 88 + 26 * shoulder + 34 * hip + 7 * roll
	local tall = 98 + 26 * shoulder + 34 * hip + 13 * roll
	local close = if t > 0.965 then math.sqrt(math.max(0, 1 - ((t - 0.965) / 0.035) ^ 2)) else 1
	local neck = math.clamp(t / 0.04, 0, 1)
	return wide * close * (0.72 + 0.28 * neck),
		tall * close * (0.8 + 0.2 * neck),
		Dog.RADIUS - 46 * (1 - neck) ^ 2
end

-- A place on him: t along, turn from 0 (inner foot) over 0.5 (back) to 1 (outer foot).
local function skin(t: number, turn: number): (number, number, number)
	local wide, tall, far = girth(t)
	local phi = (turn * 200 - 10) / 180 * math.pi
	local c, s = math.cos(phi), math.sin(phi)
	local x = -math.sign(c) * math.abs(c) ^ 0.86 * wide
	local y = math.sign(s) * math.abs(s) ^ 0.86 * tall
	local a = Dog.HEAD * TAU + FROM + (TILL - FROM) * t
	return math.cos(a) * (far + x), y, math.sin(a) * (far + x)
end

function Dog.spots(): { { number } }
	local list = {}
	for i, row in
		{
			{ 0.13, 0.42, 74 },
			{ 0.21, 0.62, 58 },
			{ 0.3, 0.46, 86 },
			{ 0.41, 0.58, 66 },
			{ 0.5, 0.42, 84 },
			{ 0.6, 0.55, 62 },
			{ 0.69, 0.42, 80 },
			{ 0.79, 0.6, 64 },
			{ 0.88, 0.45, 76 },
		}
	do
		local x, y, z = skin(row[1], row[2])
		list[i] = { x, y, z, row[3], row[1], row[2] }
	end
	return list
end

function Dog.skin(t: number, turn: number): (number, number, number)
	return skin(t, turn)
end

function Dog.body(Shape: Any, steps: number, across: number): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local owner = out:Part("ball")
	local rows, tone = {}, {}
	for i = 0, steps do
		local t = i / steps
		rows[i] = {}
		for k = 0, across do
			local x, y, z = skin(math.min(t, 0.9995), k / across)
			local v = out:Vertex(x, y, z)
			rows[i][k] = v
			-- Lighter towards his back, a dark saddle on it here and there, honey at his foot.
			local high = math.clamp(y / 90, 0, 1)
			local c = Colour.mix(HONEY, WHEAT, high)
			local wave = math.noise(t * 31, k / across * 3, 4.4)
			c = Colour.mix(c, CARAMEL, 0.55 * math.clamp((wave - 0.02) * 3, 0, 1) * high)
			tone[v] = Colour.mix(c, 0x86CA62, 0.75 * math.clamp(1 - y / 14, 0, 1))
		end
	end
	for i = 1, steps do
		for k = 1, across do
			local from = #out.f
			out:Quad(rows[i - 1][k - 1], rows[i - 1][k], rows[i][k], rows[i][k - 1], 0xFFFFFF, -1, owner)
			for n = from + 1, #out.f do
				out.c[n] = tone[out.f[n]]
			end
		end
	end
	out:Outward()
	return out
end

-- The meadows, cut out sharply; their edge is ragged like grass.
function Dog.meadows(shape: Any): Any
	local spots = Dog.spots()
	return shape:Split(function(x, y, z)
		local best = -1000
		for _, at in spots do
			local dx, dy, dz = x - at[1], y - at[2], z - at[3]
			best = math.max(best, at[4] - math.sqrt(dx * dx + dy * dy + dz * dz))
		end
		return best + 9 * math.noise(x / 21, z / 21, 2.2)
	end, GRASS)
end

return Dog
