--!native
--[[
	Dog: the sausage dog who lies around the lake of Toon Meadows, on the ground (world_toon has the one of the sky). World studs,
	feet at y 0. His line: from the head in the south-west around west, north and east to the rump in the south-east, then the
	tail, which hangs down to the grass: that is the ramp.

		Dog.top(x, z) -> studs | nil, under     how high he is there now: what one rides on (Ground.RegisterTop)
		Dog.lying(x, z, bare?) -> studs | nil   the same as he lies, as he is drawn (DogSkin); bare: without head, legs, tail and paws
		Dog.line(t) -> x, z, angle       his middle, t from 0 (neck) to 1 (rump)
		Dog.skin(t, turn) -> x, y, z     a place on him, turn from 0 (inner foot) over 0.5 (back) to 1 (outer foot)
		Dog.spots() -> { { x, y, z, r } }        the meadows on his back
		Dog.brown(x, y, z) -> number     over 0 inside one of his brown patches; from his middle, as the recipes are
		Dog.turn(t, y, outer) -> turn    where on his skin the height y is
		Dog.breath(beat) -> 0..1         how full he is: his flanks (Hound), and whatever leans on them
		Dog.LIMBS                        the leg he lies on and the one stretched beside it: chains of { x, y, z, r }
		Dog.body(Shape, from, till, steps, across) -> shape         a piece of him, for the recipe
		Dog.HEAD, Dog.PAWS, Dog.TAIL     where the pieces of world_toon stand: { x, z, turn (degrees), scale }

	When the wonder of the day is Toon's (content/Wonders, one clock for all lands) he gets up for twelve minutes. Then the middle of
	the land has a roof of dog, he turns round three times and lies down as before.

		Dog.since(unix) -> seconds since he began | nil      Dog.next(unix) -> when he begins or began | nil: from five minutes before
		Dog.week(unix)
		Dog.pose(seconds | nil) -> lift, turn, tilt      studs up, radians round his middle, studs a stud his rump is higher
		Dog.set(unix)                    both sides, every step: Dog.top and Dog.At follow. Dog.Force = seconds: for pictures
		Dog.At = { lift, turn, tilt, side, leant }    Dog.frame() -> CFrame   his middle at height 0 as he is now
		                                 side: studs a stud he is higher towards +z; leant: only somebody who leans on him
		Dog.sinks(unix) -> boolean       he is coming down: nobody stays under him
		Dog.leg(index, lift, turn, beat) -> x, z, high      where one of his four feet stands; high = studs over the ground

	Whoever is as large as a house and leans on him (systems/toon Lean) makes him grunt and roll away: for ten seconds one can walk under that
	side of him.

		Dog.Leant = { at = unix, x, z } | nil    both sides, from global.Toon.lean; x, z: from his middle to her, 1 long
		Dog.rolled(unix) -> 0..1

]]

local Skin: any = require(script.Parent.DogSkin)
local Wonders = require(game:GetService("ReplicatedStorage").Content.Wonders)

type Any = any

local Dog = {}

local sqrt, abs, max, min, clamp, sin, cos, exp, atan2, sign, pi =
	math.sqrt,
	math.abs,
	math.max,
	math.min,
	math.clamp,
	math.sin,
	math.cos,
	math.exp,
	math.atan2,
	math.sign,
	math.pi
local WHEAT, HONEY, CARAMEL = 0xFFDD94, 0xFFC76E, 0xC98444
local GRASS, RIM = 0x9CD66B, 0x3D8A3C -- the glades of the meadow below him, and the line around them (shared/Drawn)
local CREAM, HEM = 0xFFF1CF, 0xFFD08A -- his toes; his belly, warm enough not to be grey in his own shadow
Dog.WHEAT, Dog.HONEY, Dog.CARAMEL, Dog.CREAM = WHEAT, HONEY, CARAMEL, CREAM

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

-- Folds in his flanks, as a sausage dog has them: where, how deep, and half as wide in t. They run out below his back.
local FOLDS = {
	{ 0.165, 7, 0.011 },
	{ 0.3, 3.5, 0.009 },
	{ 0.475, 4, 0.01 },
	{ 0.64, 3.5, 0.009 },
	{ 0.815, 7, 0.011 },
}
Dog.FOLDS = FOLDS

local function girth(t: number): (number, number)
	local shoulder = exp(-((t - 0.06) / 0.04) ^ 2)
	local hip = exp(-((t - 0.94) / 0.045) ^ 2)
	local roll = sin(t * 38) * 0.5 + sin(t * 23 + 1) * 0.5
	local wide = 44 + 10 * shoulder + 15 * hip + 1.6 * roll
	local tall = 55 + 11 * shoulder + 16 * hip + 2.6 * roll
	for _, fold in FOLDS do
		local u = abs(t - fold[1]) / fold[3]
		if u < 2.5 then
			wide -= fold[2] * exp(-u * u)
		end
	end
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

function Dog.turn(t: number, y: number, outer: boolean): number
	local _, tall = girth(t)
	local s = clamp(abs(y) / tall, 0, 1) ^ (1 / BEND)
	local turn = (math.deg(math.asin(s)) * sign(y) + 10) / 200
	return if outer then 1 - turn else turn
end

-- Brown like his cap: a saddle over his shoulders, one over his rump, spots on his flanks. t, turn, radius.
local BROWN = {
	{ 0.095, 0.5, 34 },
	{ 0.1, 0.3, 26 },
	{ 0.105, 0.7, 27 },
	{ 0.25, 0.8, 27 },
	{ 0.275, 0.7, 20 },
	{ 0.37, 0.24, 25 },
	{ 0.4, 0.86, 19 },
	{ 0.53, 0.76, 33 },
	{ 0.575, 0.84, 23 },
	{ 0.56, 0.2, 28 },
	{ 0.6, 0.29, 20 },
	{ 0.71, 0.84, 21 },
	{ 0.74, 0.22, 25 },
	{ 0.905, 0.5, 38 },
	{ 0.9, 0.72, 30 },
	{ 0.91, 0.28, 30 },
}
local brown: { { number } }? = nil
function Dog.brown(x: number, y: number, z: number): number
	local list = brown
	if not list then
		list = {}
		for i, row in BROWN do
			local px, py, pz = Dog.skin(row[1], row[2])
			list[i] = { px - Dog.X, py, pz - Dog.Z, row[3] }
		end
		brown = list
	end
	local best = -1000
	for _, at in list :: any do
		best = max(best, at[4] - sqrt((x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (z - at[3]) ^ 2))
	end
	return best + 3.5 * math.noise(x / 14, y / 14, z / 14)
end

function Dog.breath(beat: number): number
	local u = beat / 8 % 1 -- in for three beats, out for five
	return if u < 0.375 then 0.5 - 0.5 * cos(u / 0.375 * pi) else 0.5 + 0.5 * cos((u - 0.375) / 0.625 * pi)
end

-- Beside him: the foreleg, whose paw lies under his chin, and the hind legs, folded.
local function beside(t: number, out: number, y: number, r: number): { number }
	local a = FROM + WAY * t
	return { Dog.X + cos(a) * (Dog.RADIUS + out), y, Dog.Z + sin(a) * (Dog.RADIUS + out), r }
end
Dog.LIMBS = {
	{
		beside(0.1, 44, 21, 13),
		beside(0.045, 58, 14, 12),
		beside(-0.03, 69, 13, 11.5),
		beside(-0.1, 74, 13, 11),
	},
	{ beside(0.932, 44, 13, 11), beside(0.93, 62, 11, 10) }, -- a road comes by before it: this foot looks away from him
	{ beside(0.89, -55, 8, 10), beside(0.855, -57, 6, 9), beside(0.825, -55, 6, 8.5) },
}

-- How high he is as he is drawn, every STEP studs: one stands on what one sees (DogSkin, written by tools/skin). -1 = not there.
local STEP, ACROSS, DEEP, WEST, NORTH = Skin.step, Skin.wide, Skin.deep, Skin.x, Skin.z
local heights = buffer.create(ACROSS * DEEP * 2)
do
	local text = string.gsub(Skin.skin, "%s", "")
	local at, n = 1, 0
	local function pair(): number
		local a, b = string.byte(text, at, at + 1)
		at += 2
		return (a - 35) * 90 + b - 35
	end
	while at < #text do
		if string.byte(text, at) == 126 then
			at += 1
			for _ = 1, pair() do
				buffer.writei16(heights, n * 2, -1)
				n += 1
			end
		else
			buffer.writei16(heights, n * 2, pair())
			n += 1
		end
	end
	assert(n == ACROSS * DEEP, "DogSkin is not whole")
end

local function drawn(x: number, z: number): number?
	local u, v = (x - WEST) / STEP, (z - NORTH) / STEP
	local i, j = u // 1, v // 1
	if i < 0 or j < 0 or i >= ACROSS - 1 or j >= DEEP - 1 then
		return nil
	end
	u -= i
	v -= j
	local k = (j * ACROSS + i) * 2
	local a, b = buffer.readi16(heights, k), buffer.readi16(heights, k + 2)
	local c, d = buffer.readi16(heights, k + ACROSS * 2), buffer.readi16(heights, k + ACROSS * 2 + 2)
	if a >= 0 and b >= 0 and c >= 0 and d >= 0 then
		return ((a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v) / 50
	end
	-- at his edge: he ends half way to the next point
	local near = if v < 0.5 then (if u < 0.5 then a else b) else (if u < 0.5 then c else d)
	if near < 0 then
		return nil
	end
	local sum, weight = 0, 0
	for corner = 0, 3 do
		local h = if corner == 0 then a elseif corner == 1 then b elseif corner == 2 then c else d
		if h >= 0 then
			local w = (if corner % 2 == 0 then 1 - u else u) * (if corner < 2 then 1 - v else v)
			sum += h * w
			weight += w
		end
	end
	return sum / weight / 50
end

function Dog.lying(x: number, z: number, bare: boolean?): number?
	if not bare then
		return drawn(x, z)
	end
	local dx, dz = x - Dog.X, z - Dog.Z
	local far = sqrt(dx * dx + dz * dz)
	if far > 350 or far < 100 then
		return nil
	end
	local t = ((atan2(dz, dx) - FROM) % (2 * pi)) / WAY
	if t > 1 then
		return nil
	end
	local wide, tall = girth(t)
	local u = abs(far - Dog.RADIUS) / max(wide, 0.01)
	if u >= 1 then
		return nil
	end
	local c = u ^ (1 / BEND)
	local high = (1 - c * c) ^ (BEND / 2) * tall
	local skin = drawn(x, z) -- his skin is drawn in flat pieces, a little under the round one
	return if skin and skin < high then skin else high
end

-- ─── The wonder: he gets up ─────────────────────────────────────────────────────

local WEEK = 604800
local BEGIN = 18000 + 172800 -- a week begins on Saturday at 05:00 UTC (content/Calendar)
local SAG = 7 -- studs his belly hangs under the lower edge of his skin
local BELLY = -22 -- the lowest of him, over his feet as he lies
Dog.LONG, Dog.LIFT = 720, 63
Dog.TURNS = { 652, 698 } -- three times round
Dog.DOWN = 700
Dog.At = { lift = 0, turn = 0, tilt = 0, side = 0, leant = false }
Dog.Leant = nil :: { at: number, x: number, z: number }?
Dog.ROLL = { high = 60, up = 1.4, long = 10, down = 1.8 } -- studs where she leans; seconds
Dog.Force = nil :: number?

function Dog.week(unix: number): number
	return (unix - BEGIN) // WEEK
end

function Dog.next(unix: number): number?
	return Wonders.at("toon", unix)
end

function Dog.since(unix: number): number?
	if Dog.Force then
		return Dog.Force
	end
	local at = Dog.next(unix)
	return if at and unix >= at and unix < at + Dog.LONG then unix - at else nil
end

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Up like every dog, the rump first; down with the chest first, and the rump falls after it.
function Dog.pose(s: number?): (number, number, number)
	if not s or s <= 0 or s >= Dog.LONG then
		return 0, 0, 0
	end
	local hind = soft((s - 3) / 5) - soft((s - Dog.DOWN - 4) / 5)
	local front = soft((s - 6.5) / 5.5) - soft((s - Dog.DOWN) / 6)
	local round = soft((s - Dog.TURNS[1]) / (Dog.TURNS[2] - Dog.TURNS[1]))
	return Dog.LIFT * (hind + front) / 2,
		if round < 1 then round * 6 * pi else 0,
		Dog.LIFT * (hind - front) / 400
end

function Dog.rolled(unix: number): number
	local by, R = Dog.Leant, Dog.ROLL
	if not by then
		return 0
	end
	local s = unix - by.at
	local up = clamp(s / R.up, 0, 1)
	-- up with a swing, as something heavy does
	return clamp(soft(up) + 0.1 * sin(pi * up) * up, 0, 1.1) - soft((s - R.up - R.long) / R.down)
end

function Dog.sinks(unix: number): boolean
	local s = Dog.since(unix)
	if s then
		return s >= Dog.DOWN
	end
	local by = Dog.Leant
	return by ~= nil and Dog.At.leant and unix - by.at > Dog.ROLL.up + Dog.ROLL.long
end

function Dog.set(unix: number)
	local at = Dog.At
	at.lift, at.turn, at.tilt = Dog.pose(Dog.since(unix))
	at.side, at.leant = 0, false
	local by = Dog.Leant
	local k = if by and at.lift == 0 then Dog.rolled(unix) else 0
	if by and k > 0 then -- the far side of him stays where it is
		at.lift, at.leant = Dog.ROLL.high * k / 2, true
		at.tilt, at.side = at.lift * by.x / Dog.RADIUS, at.lift * by.z / Dog.RADIUS
	end
end

function Dog.frame(): CFrame
	local at = Dog.At
	return CFrame.new(Dog.X, at.lift, Dog.Z)
		* CFrame.Angles(0, at.turn, 0)
		* CFrame.Angles(-atan2(at.side, 1), 0, 0)
		* CFrame.Angles(0, 0, atan2(at.tilt, 1))
end

function Dog.top(x: number, z: number): (number?, number?)
	local at = Dog.At
	if at.lift == 0 then
		return Dog.lying(x, z)
	end
	local dx, dz = x - Dog.X, z - Dog.Z
	local c, s = cos(at.turn), sin(at.turn)
	local lx, lz = dx * c - dz * s, dx * s + dz * c
	local top = Dog.lying(Dog.X + lx, Dog.Z + lz, true)
	if not top then
		return nil
	end
	local up = at.lift + lx * at.tilt + lz * at.side
	return top + up, up + BELLY
end

-- His feet: front inner, front outer, hind inner, hind outer. t on his line, studs from it.
local FEET = { { 0.075, -27 }, { 0.075, 27 }, { 0.925, -30 }, { 0.925, 30 } }
Dog.FEET = FEET
local STRIDE = 0.27 -- radians a step

-- When he turns he steps: a foot stands still, then it goes on by a stride. When he only stands, now and then he shifts one.
function Dog.leg(index: number, lift: number, turn: number, beat: number): (number, number, number)
	local foot = FEET[index]
	local a = FROM + WAY * foot[1]
	local far = Dog.RADIUS + foot[2]
	local high = 0
	if turn > 0 then
		local shift = (index - 1) * 0.25 + (if index > 2 then 0.25 else 0)
		local u = turn / STRIDE + shift
		local base = u // 1
		local swing = soft((u - base - 0.5) * 2)
		a -= (base + swing - shift + 0.25) * STRIDE * min(1, turn / STRIDE)
		high = 18 * sin(pi * swing)
	elseif lift > Dog.LIFT - 1 then
		local p = beat % 32 - (index - 1) * 8
		if p >= 0 and p < 1 then
			high = 9 * sin(pi * p)
		end
	end
	return Dog.X + cos(a) * far, Dog.Z + sin(a) * far, high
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

-- His belly, which one sees only when he stands: from the inner foot of his skin to the outer one, round at both edges, light, with pink
-- spots; the edges themselves hang full of locks (Kit/hound). The origin of both recipes is (Dog.X, 0, Dog.Z).
function Dog.belly(Shape: Any, steps: number, across: number): Any
	local Colour = Shape.Colour
	local out = Shape.new()
	local owner = out:Part("ball")
	local rows, tone = {}, {}
	for i = 0, steps do
		local t = clamp(i / steps, 0.0005, 0.9995)
		local ax, ay, az = Dog.skin(t, 0)
		local bx, by, bz = Dog.skin(t, 1)
		rows[i] = {}
		for k = 0, across do
			local u = 0.5 - 0.5 * cos(pi * k / across) -- closer together where it is round
			local sag = SAG * (1 - abs(2 * u - 1) ^ 2.6) ^ 0.75
			local v =
				out:Vertex(ax + (bx - ax) * u - Dog.X, ay + (by - ay) * u - sag, az + (bz - az) * u - Dog.Z)
			rows[i][k] = v
			local c = Colour.mix(HONEY, 0xFFF1D0, clamp(sin(pi * u) * 1.8, 0, 1))
			tone[v] =
				Colour.mix(c, 0xFFA9B8, 0.7 * clamp((math.noise(t * 40, u * 2.5, 7.7) - 0.16) * 5, 0, 1))
		end
	end
	for i = 1, steps do
		for k = 1, across do
			local first = #out.f
			out:Quad(rows[i - 1][k - 1], rows[i - 1][k], rows[i][k], rows[i][k - 1], 0xFFFFFF, -1, owner) -- seen from below
			for n = first + 1, #out.f do
				out.c[n] = tone[out.f[n]]
			end
		end
	end
	return out
end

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
			tone[v] = Colour.mix(HONEY, WHEAT, clamp((y - 10) / 40, 0, 1))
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
	out:Split(Dog.brown, CARAMEL)
	out:Split(function(_, y)
		return 19 - y
	end, HEM)
	local spots = Dog.spots()
	local function meadow(x: number, y: number, z: number): number
		local best = -1000
		for _, at in spots do
			local dx, dy, dz = x + Dog.X - at[1], y - at[2], z + Dog.Z - at[3]
			best = max(best, at[4] - sqrt(dx * dx + dy * dy + dz * dz))
		end
		return best + 5 * math.noise(x / 12, z / 12, 2.2)
	end
	out:Split(meadow, RIM)
	return out:Split(function(x, y, z)
		return meadow(x, y, z) - 1.1
	end, GRASS)
end

return Dog
