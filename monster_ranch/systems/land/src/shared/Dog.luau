--!native
--[[
	Dog: the sausage dog who lies around the lake of Toon Meadows, on the ground (world_toon has the one of the sky). World studs,
	feet at y 0. His line: from the head in the south-west around west, north and east to the rump in the south-east, then the
	tail, which hangs down to the grass: that is the ramp.

		Dog.top(x, z) -> studs | nil     how high he is there: what one rides on (Ground.RegisterTop)
		Dog.line(t) -> x, z, angle       his middle, t from 0 (neck) to 1 (rump)
		Dog.skin(t, turn) -> x, y, z     a place on him, turn from 0 (inner foot) over 0.5 (back) to 1 (outer foot)
		Dog.spots() -> { { x, y, z, r } }        the meadows on his back
		Dog.body(Shape, from, till, steps, across) -> shape         a piece of him, for the recipe
		Dog.HEAD, Dog.PAWS, Dog.TAIL     where the pieces of world_toon stand: { x, z, turn (degrees), scale }
]]

type Any = any

local Dog = {}

local sqrt, abs, max, clamp, sin, cos, exp, atan2, sign, pi =
	math.sqrt, math.abs, math.max, math.clamp, math.sin, math.cos, math.exp, math.atan2, math.sign, math.pi
local WHEAT, HONEY, CARAMEL, GRASS = 0xFFDD94, 0xF2B75E, 0xC98444, 0x7FDC4C

Dog.X, Dog.Z, Dog.RADIUS = 0, 20, 225
local FROM, WAY = math.rad(145), math.rad(250)
Dog.WAY = WAY -- radians from neck to rump
local BEND = 0.86 -- how square he is: 1 = round

-- front +z; he looks east
Dog.HEAD = { -165, 235, 90, 0.6 }
Dog.PAWS = { { -118, 291, 84, 0.6 }, { -76, 178, 96, 0.6 }, { 154, 190, 35, 0.55 } }
-- the middle of the tail: x, height of the middle, z, how thick
Dog.TAIL = {
	{ 186, 47, 142, 21 },
	{ 194, 46, 172, 17 },
	{ 200, 32, 206, 14.5 },
	{ 205, 15, 244, 12.5 },
	{ 206, 4, 278, 10.5 },
	{ 198, 1, 306, 8.5 },
}

local function girth(t: number): (number, number)
	local shoulder = exp(-((t - 0.06) / 0.04) ^ 2)
	local hip = exp(-((t - 0.94) / 0.045) ^ 2)
	local roll = sin(t * 38) * 0.5 + sin(t * 23 + 1) * 0.5
	local wide = 44 + 10 * shoulder + 15 * hip + 1.6 * roll
	local tall = 55 + 11 * shoulder + 16 * hip + 2.6 * roll
	-- closed at both ends, round like a bread
	local close = 1
	if t > 0.95 then
		close = sqrt(max(0, 1 - ((t - 0.95) / 0.05) ^ 2))
	elseif t < 0.04 then
		close = 0.35 + 0.65 * sqrt(max(0, 1 - ((0.04 - t) / 0.04) ^ 2))
	end
	return wide * close, tall * (0.25 + 0.75 * close)
end

function Dog.line(t: number): (number, number, number)
	local a = FROM + WAY * t
	return Dog.X + cos(a) * Dog.RADIUS, Dog.Z + sin(a) * Dog.RADIUS, a
end

function Dog.skin(t: number, turn: number): (number, number, number)
	local wide, tall = girth(t)
	local phi = (turn * 200 - 10) / 180 * pi
	local c, s = cos(phi), sin(phi)
	local out = Dog.RADIUS - sign(c) * abs(c) ^ BEND * wide
	local a = FROM + WAY * t
	return Dog.X + cos(a) * out, sign(s) * abs(s) ^ BEND * tall, Dog.Z + sin(a) * out
end

-- The balls his head is puffed from (world_toon Kit/dog): x, y, z, radius in the frame of the head.
local SKULL = {
	{ 0, 88, 0, 82 },
	{ 0, 62, 62, 58 },
	{ 0, 52, 122, 48 },
	{ 22, 44, 160, 37 },
	{ -22, 44, 160, 37 },
	{ 0, 70, 186, 20 },
}

-- x and z of a place in the frame of a head or a paw.
local function within(x: number, z: number, place: { number }): (number, number)
	local a = math.rad(place[3])
	local dx, dz = (x - place[1]) / place[4], (z - place[2]) / place[4]
	return dx * cos(a) - dz * sin(a), dx * sin(a) + dz * cos(a)
end

function Dog.top(x: number, z: number): number?
	local dx, dz = x - Dog.X, z - Dog.Z
	local far = sqrt(dx * dx + dz * dz)
	if far > 350 or far < 100 then
		return nil
	end
	local best = -1
	local t = ((atan2(dz, dx) - FROM) % (2 * pi)) / WAY
	if t <= 1 then
		local wide, tall = girth(t)
		local u = abs(far - Dog.RADIUS) / max(wide, 0.01)
		if u < 1 then
			local c = u ^ (1 / BEND)
			best = (1 - c * c) ^ (BEND / 2) * tall
		end
	end
	if x > 160 and z > 100 then
		for i = 1, #Dog.TAIL - 1 do
			local a, b = Dog.TAIL[i], Dog.TAIL[i + 1]
			local wx, wz = b[1] - a[1], b[3] - a[3]
			local k = clamp(((x - a[1]) * wx + (z - a[3]) * wz) / (wx * wx + wz * wz), 0, 1)
			local r = a[4] + (b[4] - a[4]) * k
			local d = (x - a[1] - wx * k) ^ 2 + (z - a[3] - wz * k) ^ 2
			if d < r * r then
				best = max(best, a[2] + (b[2] - a[2]) * k + sqrt(r * r - d) * 0.8)
			end
		end
	elseif x < 0 and z > 120 then
		local hx, hz = within(x, z, Dog.HEAD)
		for _, ball in SKULL do
			local d = (hx - ball[1]) ^ 2 + (hz - ball[3]) ^ 2
			if d < ball[4] * ball[4] then
				best = max(best, (ball[2] + sqrt(ball[4] * ball[4] - d)) * Dog.HEAD[4])
			end
		end
	end
	for _, paw in Dog.PAWS do
		local px, pz = within(x, z, paw)
		local d = (px / 38) ^ 2 + ((pz - 6) / 54) ^ 2
		if d < 1 then
			best = max(best, (22 + 26 * sqrt(1 - d)) * paw[4])
		end
	end
	return if best > 0 then best else nil
end

function Dog.spots(): { { number } }
	local list = {}
	for i, row in
		{
			{ 0.13, 0.44, 40 },
			{ 0.22, 0.6, 33 },
			{ 0.31, 0.46, 46 },
			{ 0.41, 0.57, 36 },
			{ 0.5, 0.44, 45 },
			{ 0.6, 0.55, 34 },
			{ 0.69, 0.44, 42 },
			{ 0.79, 0.58, 35 },
			{ 0.88, 0.46, 38 },
		}
	do
		local x, y, z = Dog.skin(row[1], row[2])
		list[i] = { x, y, z, row[3] }
	end
	return list
end

-- The origin of the recipe is (Dog.X, 0, Dog.Z).
function Dog.body(Shape: Any, from: number, till: number, steps: number, across: number): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local owner = out:Part("ball")
	local rows, tone = {}, {}
	for i = 0, steps do
		local t = from + (till - from) * i / steps
		rows[i] = {}
		for k = 0, across do
			local x, y, z = Dog.skin(clamp(t, 0.0005, 0.9995), k / across)
			local v = out:Vertex(x - Dog.X, y, z - Dog.Z)
			rows[i][k] = v
			-- Lighter towards his back, a dark saddle on it here and there, honey at his foot, green where he touches the grass.
			local high = clamp(y / 50, 0, 1)
			local c = Colour.mix(HONEY, WHEAT, high)
			local wave = math.noise(t * 31, k / across * 3, 4.4)
			c = Colour.mix(c, CARAMEL, 0.6 * clamp((wave - 0.02) * 3, 0, 1) * high)
			tone[v] = Colour.mix(c, 0x6BC44A, 0.7 * clamp(1 - (y - 7) / 7, 0, 1))
		end
	end
	for i = 1, steps do
		for k = 1, across do
			local first = #out.f
			out:Quad(rows[i - 1][k - 1], rows[i - 1][k], rows[i][k], rows[i][k - 1], 0xFFFFFF, -1, owner)
			for n = first + 1, #out.f do
				out.c[n] = tone[out.f[n]]
			end
		end
	end
	out:Outward()
	local spots = Dog.spots()
	return out:Split(function(x, y, z)
		local best = -1000
		for _, at in spots do
			local dx, dy, dz = x + Dog.X - at[1], y - at[2], z + Dog.Z - at[3]
			best = max(best, at[4] - sqrt(dx * dx + dy * dy + dz * dz))
		end
		return best + 5 * math.noise(x / 12, z / 12, 2.2)
	end, GRASS)
end

return Dog
