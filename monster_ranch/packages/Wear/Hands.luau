--!native
--!optimize 2
--[[
	Hands: her two hands seen from near, where one looks down at them: a kitten sits in them, they stroke it, hold out a treat, sew.
	Four round fingers and a thumb that grow out of a soft palm, each with three real joints; bare with nails, or a soft glove
	with a rolled hem; and the sleeve of what she wears. Pure numbers, as Wear.dress makes them: groups for Fill.

		Hands.make({ hand = 0xRRGGBB, sleeve = 0xRRGGBB, trim = 0xRRGGBB?, skin = 0xRRGGBB }) -> { [1] = hero, [-1] = hero }
		                                    1 = her right one; each { groups, triangles }. hand == skin: bare. sleeve == skin: a
		                                    bare arm. Colours: Wrist.of
		local h = Hands.new(side)           how it is held, and how it moves
		h:Pose(name, how?)                  Hands.ROWS: rest cup stroke scratch tickle offer pinch clap point grab open hail
		    how.pace = 0..1                 how much it moves just now (stroke, scratch, tickle, clap)
		    how.press = 0..1                how firmly it lies on something
		    how.wrist = { up, aside }       degrees: the arm comes from somewhere else
		    how.skin = function(x, y, z) -> studs      how far that place (in the space of this hand) is from what it touches:
		                                    every finger closes until it lies on it, so it follows fur, a belly, a cheek
		h:Step(dt, now?)                    now: without its springs
		h.warps[bone]                       where every bone has gone, in the space of the hand: as Sway.warps
		h:Tip(finger?)                      the pad of a finger in the space of the hand (1 index .. 4 small, 5 thumb; nil: between
		                                    index and middle finger)

	The space of a hand: the origin is the middle of its palm, on the skin. +Y is up out of the palm, the fingers point to -Z, the
	arm comes from +Z. The right one has its thumb at +X, the left one at -X. A palm is 1.2 wide, a hand 2.3 long.
	The light is painted, softly, the same for palm and back, as whoever holds something sees now one and now the other.
]]

local Cut = require(script.Parent.Cut)
local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)
local Shape = require(script.Parent.Parent.Shape)
local Finishes = require(script.Parent.Finishes)
local Skin = require(script.Parent.Skin)
local Thin = require(script.Parent.Thin)

type Any = any

local Hands = {}

local V3 = Vector3.new
local abs, min, max, clamp, sqrt = math.abs, math.min, math.max, math.clamp, math.sqrt
local sin, cos, rad, exp = math.sin, math.cos, math.rad, math.exp
local Colour = Shape.Colour

local ROOT = 1 -- the hand itself; its bones come after those of a hero, so that whatever draws a hero draws them
local FIRST = #Figure.JOINTS
local FORE = FIRST + 16

-- ─── Measures ────────────────────────────────────────────────────────────────────────

-- knuckle x, z; how long; how thick; how far it stands aside, degrees: as modelled they are spread wide, so that nothing grows
-- together; a pose brings them close (fan: 0 = side by side, 1 = like this)
local FINGERS = {
	{ 0.475, -0.42, 0.96, 0.164, 25 },
	{ 0.16, -0.51, 1.08, 0.17, 8 },
	{ -0.16, -0.485, 1, 0.164, -9 },
	{ -0.465, -0.365, 0.78, 0.148, -29 },
}
local SHARE = { 0.42, 0.31, 0.27 } -- of a finger: from joint to joint
local BEND = { 8, 14, 10 } -- how it is bent as it is modelled
local DEEP = -0.24 -- the middle of a finger lies so far under the palm
local THUMB = { V3(0.34, -0.23, 0.36), V3(0.69, -0.16, 0), V3(0.93, -0.07, -0.25), V3(1.06, 0.03, -0.46) }
local THICK = { 0.23, 0.192, 0.176, 0.162 }
local WRIST = V3(0, -0.27, 0.74)
local LONG = 3.3 -- so far the arm goes
local CELL = 0.075
local INK = 0.03
local FINE = 0.016 -- studs: what is flatter than this needs no more triangles

local UP = V3(0, 1, 0)

-- points = its joints and its tip; axis = round what it bends, joint by joint, towards the palm
local chains = {}
for i, f in FINGERS do
	local ahead = V3(sin(rad(f[5])), 0, -cos(rad(f[5])))
	local at, bent, points = V3(f[1], DEEP, f[2]), 0, {}
	points[1] = at
	for j = 1, 3 do
		bent += BEND[j]
		at += (ahead * cos(rad(bent)) + UP * sin(rad(bent))) * f[3] * SHARE[j]
		points[j + 1] = at
	end
	local axis = ahead:Cross(UP)
	chains[i] = { points = points, axis = axis, radius = { f[4] * 1.03, f[4] * 1.01, f[4], f[4] * 0.96 } }
end
do
	local along = (THUMB[4] - THUMB[1]).Unit
	local pad = V3(-0.62, 0.62, -0.3)
	pad = (pad - along * pad:Dot(along)).Unit
	chains[5] = { points = THUMB, axis = along:Cross(pad), pad = pad, radius = THICK }
end
Hands.CHAINS = chains

-- ─── Its form ────────────────────────────────────────────────────────────────────────

local function list(v: Vector3): { number }
	return { v.X, v.Y, v.Z }
end

local function digit(chain: Any): any
	local parts = {}
	for j = 1, 3 do
		local a, b = chain.points[j], chain.points[j + 1]
		parts[j] = Field.rod(list(a), list(b), chain.radius[j], chain.radius[j + 1])
	end
	-- The pad: rounder on the side that touches.
	local tip, last = chain.points[4], chain.points[3]
	local pad = tip:Lerp(last, 0.28) + chain.axis:Cross((tip - last).Unit) * chain.radius[4] * 0.16
	table.insert(parts, Field.ball(pad.X, pad.Y, pad.Z, chain.radius[4] * 0.98))
	return Field.join(0.07, table.unpack(parts))
end

-- all of it, and the digits alone
local function form(bare: boolean): (any, { any })
	local digits = {}
	for i, chain in chains do
		digits[i] = digit(chain)
	end
	local palm = Field.join(
		0.17,
		Field.block(0.01, -0.265, 0.06, 0.6, 0.235, 0.63, 2.5, 3),
		Field.egg(0.33, -0.165, 0.24, 0.3, 0.25, 0.44), -- the ball of the thumb
		Field.egg(-0.35, -0.19, 0.2, 0.26, 0.23, 0.46), -- the other side
		Field.egg(0, -0.19, -0.42, 0.58, 0.18, 0.2) -- under the fingers
	)
	local arm = Field.rod(
		{ 0, WRIST.Y, 0.5 },
		{ 0, WRIST.Y, if bare then LONG else 1.7 },
		0.355,
		if bare then 0.46 else 0.38,
		{ 0, 1, 0, 0.88 }
	)
	local whole = Field.join(
		0.1,
		Field.join(0.26, palm, arm),
		Field.join(0, digits[1], digits[2], digits[3], digits[4]),
		digits[5]
	)
	return whole, digits
end

-- ─── Which bone carries what ─────────────────────────────────────────────────────────

local function soft(from: number, to: number, value: number): number
	local t = clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

local function bind(x: number, y: number, z: number, out: { number }): number
	-- The arm turns in the wrist.
	local fore = soft(WRIST.Z - 0.2, WRIST.Z + 0.3, z)
	if fore > 0 then
		out[1], out[2], out[3], out[4] = ROOT, 1 - fore, FORE, fore
		return 2
	end
	local best, which, along, beside = math.huge, 0, 0, 0
	for i, chain in chains do
		local sum = 0
		for j = 1, 3 do
			local a, b = chain.points[j], chain.points[j + 1]
			local dx, dy, dz = b.X - a.X, b.Y - a.Y, b.Z - a.Z
			local size = dx * dx + dy * dy + dz * dz
			local t = ((x - a.X) * dx + (y - a.Y) * dy + (z - a.Z) * dz) / size
			local held = clamp(t, 0, 1)
			local ex, ey, ez = x - a.X - dx * held, y - a.Y - dy * held, z - a.Z - dz * held
			local far = sqrt(ex * ex + ey * ey + ez * ez)
			local r = chain.radius[j] + (chain.radius[j + 1] - chain.radius[j]) * held
			local long = sqrt(size)
			if far - r < best then
				best, which, beside = far - r, i, far / r
				along = sum + long * (if j == 1 then min(t, 1) else held)
			end
			sum += long
		end
	end
	local chain, bone = chains[which], FIRST + (which - 1) * 3
	-- What is far from the middle of a digit is palm. The ball of the thumb goes along by half.
	local own = 1 - soft(1.27, if which == 5 then 2 else 1.75, beside) -- (its ink lies 1.2 away and goes with it)
	local a = (chain.points[2] - chain.points[1]).Magnitude
	local b = (chain.points[3] - chain.points[2]).Magnitude
	local first = soft(-0.3 * a, 0.34 * a, along) * own
	local second = soft(a - 0.3 * b, a + 0.36 * b, along)
	local third = soft(a + b * 0.66, a + b * 1.3, along)
	out[1], out[2] = ROOT, 1 - first
	out[3], out[4] = bone + 1, first * (1 - second)
	out[5], out[6] = bone + 2, first * second * (1 - third)
	out[7], out[8] = bone + 3, first * second * third
	return 4
end
Hands.Bind = bind

-- ─── Its paint ───────────────────────────────────────────────────────────────────────

local ROSE = 0xFF8C7E

-- The same from above and from below: one looks now into the palm and now at its back.
local function light(nx: number, ny: number, nz: number): number
	return sqrt(ny * ny + 0.02) * 0.86 - nz * 0.16 - nx * 0.12 + 0.08
end

-- How close other parts of it are: between two fingers it is dark.
local function open(field: any, x: number, y: number, z: number, nx: number, ny: number, nz: number): number
	local much = 0
	for _, far in { 0.07, 0.16, 0.3 } do
		much += clamp((far - field(x + nx * far, y + ny * far, z + nz * far)) / far, 0, 1)
	end
	return 1 - much / 3
end

-- Three soft steps: shade, colour, light.
local function tone(colour: number, dark: number, lit: number, value: number): number
	local t = soft(0.16, 0.6, value)
	local out = if t < 1 then Colour.mix(dark, colour, t) else colour
	local shine = soft(0.8, 1, value)
	return if shine > 0 then Colour.mix(out, lit, shine * 0.55) else out
end

-- Every corner keeps the colour it was cut in and gets its light: colours = { [colour] = { dark, lit } }; more(x, y, z, nx, ny, nz,
-- value) -> value; last(x, y, z, colour) -> colour.
local function paint(shape: any, field: any, colours: any, more: any?, last: any?)
	local x, y, z, u, v, w = shape.x, shape.y, shape.z, shape.u, shape.v, shape.w
	local values = table.create(#x, 0)
	for n = 1, #x do
		if n % 48 == 0 then
			Shape.Rest()
		end
		local gx, gy, gz = u[n], v[n], w[n]
		local value = light(gx, gy, gz) * (0.3 + 0.7 * open(field, x[n], y[n], z[n], gx, gy, gz) ^ 1.4)
		values[n] = if more then more(x[n], y[n], z[n], gx, gy, gz, value) else value
	end
	local f, c = shape.f, shape.c
	local known = {}
	for i = 1, #f do
		local n, colour = f[i], c[i]
		local key = n * 64 + colours[colour].id
		local out = known[key]
		if not out then
			local row = colours[colour]
			out = tone(row.body or colour, row.dark, row.lit, values[n])
			out = if last and row.last then last(x[n], y[n], z[n], out) else out
			known[key] = out
		end
		c[i] = out
	end
end

local function row(id: number, dark: number, lit: number, last: boolean?, body: number?): any
	return { id = id, dark = dark, lit = lit, last = last, body = body }
end

-- The least of red, green and blue: high = pale.
local function least(value: number): number
	return math.min(value // 65536, value // 256 % 256, value % 256)
end

-- Where a nail sits: the end of a finger, on its back. In studs from its edge, above 0 on it.
local function nails(): { any }
	local out = {}
	for i, chain in chains do
		local tip, last, r = chain.points[4], chain.points[3], chain.radius[4]
		local along = (tip - last).Unit
		local back = -chain.axis:Cross(along).Unit
		out[i] = {
			at = tip + along * r * 0.28 + back * r * 0.86,
			along = along,
			across = chain.axis,
			back = back,
			r = r,
		}
	end
	return out
end

local function onNail(
	all: { any },
	x: number,
	y: number,
	z: number,
	nx: number,
	ny: number,
	nz: number
): number
	local best = -1
	for _, nail in all do
		local at = nail.at
		local dx, dy, dz = x - at.X, y - at.Y, z - at.Z
		if dx * dx + dy * dy + dz * dz > 0.12 then
			continue
		end
		local a, b, c = nail.along, nail.across, nail.back
		if nx * c.X + ny * c.Y + nz * c.Z < 0.1 then
			continue
		end
		local up = (dx * a.X + dy * a.Y + dz * a.Z) / (nail.r * 0.78)
		local side = (dx * b.X + dy * b.Y + dz * b.Z) / (nail.r * 0.6)
		local far = (abs(up) ^ 2.6 + abs(side) ^ 2.6) ^ (1 / 2.6)
		best = max(best, (1 - far) * nail.r * 0.6)
	end
	return best
end

-- The two lines of a palm: along the ball of the thumb, and under the fingers.
local function creases(x: number, y: number, z: number, _: number, ny: number): number
	if ny < 0.35 or y < -0.3 then
		return 1
	end
	local round = if x > -0.12
			and z > -0.2
			and z < 0.5
		then sqrt((x - 0.42) ^ 2 * 1.25 + (z - 0.34) ^ 2 * 0.72) - 0.46
		else 1
	local across = if x > -0.5 and x < 0.2 then z + 0.2 - 0.32 * (x + 0.1) ^ 2 - 0.1 * x else 1
	return if abs(round) < abs(across) then round else across
end

-- The ink around it: its own net, pushed out. A net of its own would grow together between two fingers.
local function lined(shape: any): any
	local thin = Thin.shape(shape:Clone(), FINE * 2, { bind = bind, soft = 0.4 })
	thin._hull, thin._settled = nil, true
	return thin
end

-- The ink is thin where two parts of the hand face each other, and stays under the skin where a finger or the thumb folds: there
-- it would come out as a black sliver as soon as the hand closes.
local function outline(field: any): any
	local list = {}
	return function(x: number, y: number, z: number, nx: number, ny: number, nz: number): number
		local wide = INK * (0.3 + 0.7 * soft(0.35, 0.95, open(field, x, y, z, nx, ny, nz)))
		if z > WRIST.Z - 0.2 then
			return wide
		end
		bind(x, y, z, list)
		local palm = list[2]
		local crook = 4 * palm * (1 - palm) + 4 * list[4] * list[6] + 4 * list[6] * list[8]
		-- Towards the palm a finger folds, towards the index finger the thumb does.
		local inner = soft(-0.1, 0.55, if list[3] == FIRST + 13 then max(-nx * 0.8 - nz * 0.5, ny) else ny)
		return wide * (1 - 1.7 * min(crook, 1) * inner)
	end
end

local function skinned(o: Any, long: boolean, bones: any): any
	local field = form(long)
	local bare, colour = o.hand == (o.skin or o.hand), o.hand
	local shape = Skin.over(
		field,
		{ -1.05, -0.75, -1.8, 1.45, 0.8, if long then LONG + 0.5 else 1.75 },
		CELL,
		{
			even = 3,
			rim = 1.35,
			colour = colour,
			keep = function(_, _, z): boolean
				return z < (if long then LONG + 0.2 else 1.62) -- nobody looks into the sleeve
			end,
		}
	)
	local ink = lined(shape)
	shape = Thin.shape(shape, FINE, { bind = bones, soft = 0.3 })
	local dark = Cut.shade(colour, if bare then 0.62 else 0.72)
	local lit = Cut.lit(colour, 0.5)
	local body = colour
	if not bare and least(colour) > 214 then
		-- White cloth has no lighter colour than itself: it is a little shaded all over, and its light is the white.
		body, dark, lit = Colour.mix(colour, 0xB7B2E8, 0.16), Cut.shade(colour, 1.28), colour
	end
	local colours = { [colour] = row(0, dark, lit, bare, body) }
	if bare then
		local all, plate = nails(), Colour.mix(Cut.lit(colour, 0.62), 0xFFB9B4, 0.45)
		local edge = Colour.mix(colour, Cut.shade(colour, 1), 0.75)
		local function nail(x, y, z, nx, ny, nz)
			return onNail(all, x, y, z, nx, ny, nz)
		end
		Cut.split(shape, nail, plate)
		Cut.line(shape, nail, 0.016, edge)
		local line = Colour.mix(colour, dark, 0.85)
		Cut.line(shape, creases, 0.017, line)
		colours[plate] = row(1, Colour.mix(plate, dark, 0.4), 0xFFFFFF)
		colours[edge] = row(2, Cut.shade(edge, 0.6), edge)
		colours[line] = row(3, Cut.shade(line, 0.5), line)
	else
		-- The seams of a glove run from between the fingers towards the wrist, only on its back.
		local seam = Colour.mix(colour, dark, 0.85)
		for _, x0 in { 0.31, 0, -0.31 } do
			Cut.line(shape, function(x, _, z, _, ny, _)
				-- Beyond its ends the line only gets further away, on whichever side one is: on a large triangle a sudden end
				-- would swallow all of it.
				local d = x - x0 * (1 - 0.25 * (z + 0.32))
				local past = max(0, -0.32 - z, z - 0.14, ny + 0.3) * 2
				return if d >= 0 then d + past else d - past
			end, 0.03, seam)
		end
		colours[seam] = row(1, Cut.shade(seam, 0.6), seam)
	end
	-- A knuckle is only a breath of rose; the pads and the ball of the thumb are warm.
	local warm = {}
	for i, chain in chains do
		local back = -chain.axis:Cross((chain.points[4] - chain.points[1]).Unit).Unit
		for j = 1, 2 do
			table.insert(warm, {
				chain.points[j] + back * chain.radius[j],
				chain.radius[j] * 1.1,
				if j == 1 then 0.3 else 0.2,
			})
		end
		table.insert(warm, { chain.points[4] - back * chain.radius[4] * 0.6, chain.radius[4] * 1.35, 0.3 })
		if i == 5 then
			table.insert(warm, { V3(0.36, 0.04, 0.2), 0.42, 0.16 })
			table.insert(warm, { V3(-0.36, 0.02, 0.18), 0.42, 0.14 })
		end
	end
	paint(shape, field, colours, nil, function(x, y, z, out)
		for _, spot in warm do
			local at, r = spot[1], spot[2]
			local dx, dy, dz = x - at.X, y - at.Y, z - at.Z
			local far = (dx * dx + dy * dy + dz * dz) / (r * r)
			if far < 1 then
				out = Colour.mix(out, ROSE, spot[3] * (1 - far) ^ 1.5)
			end
		end
		return out
	end)
	return shape, ink, outline(field)
end

-- A sleeve with a rolled hem, a little too wide, so that it falls in two soft folds. Rings laid over each other: its net runs
-- round and along, so the hem is one clean band and the light on the folds has no corners.
local AROUND = 40
local function sleeve(o: Any): any
	local at, wide = 1.02, 0.5
	local colour, trim = o.sleeve, o.trim or Cut.lit(o.sleeve, 0.35)
	if trim == colour then
		trim = Cut.lit(colour, 0.35)
	end
	local inside, seam = Cut.shade(colour, 1.5), Cut.shade(trim, 1.1)
	-- { how far up the arm, how wide, what comes after it }: from inside over the lip, along the hem, over the seam, up the arm
	local rows = {
		{ 0.24, wide - 0.105, inside },
		{ 0.07, wide - 0.1, inside },
		{ 0.022, wide - 0.082, trim },
		{ 0, wide - 0.04, trim },
		{ 0.004, wide + 0.012, trim },
		{ 0.034, wide + 0.05, trim },
		{ 0.085, wide + 0.068, trim },
		{ 0.15, wide + 0.066, trim },
		{ 0.205, wide + 0.046, trim },
		{ 0.236, wide + 0.016, seam },
		{ 0.262, wide + 0.002, colour },
		{ 0.31, wide + 0.022, colour },
	}
	local far = LONG - 0.12 - at
	for i = 1, 14 do
		local along = 0.31 + (far - 0.31) * i / 14
		table.insert(rows, { along, wide + 0.022 + 0.075 * (along - 0.31), colour })
	end
	local function fold(along: number, turn: number): number
		return sin((along - 0.55) * 7.5 + 0.7 * turn)
	end
	local shape = Shape.new()
	local owner = shape:Part("lathe")
	for _, ring in rows do
		local along, r = ring[1], ring[2]
		for i = 0, AROUND - 1 do
			local a = i / AROUND * 2 * math.pi
			local out = r + 0.03 * fold(along, cos(a)) * soft(0.3, 0.6, along)
			shape:Vertex(cos(a) * out, WRIST.Y + sin(a) * out / 1.07, at + along)
		end
	end
	for r = 1, #rows - 1 do
		local a, b = (r - 1) * AROUND, r * AROUND
		for i = 1, AROUND do
			local j = i % AROUND + 1
			shape:Quad(a + i, a + j, b + j, b + i, rows[r][3], -1, owner)
		end
	end
	shape:Touch()
	shape.u, shape.v, shape.w = shape:Smooth()
	shape._settled = shape.f
	local ink = shape:Clone()
	ink._settled = ink.f
	paint(shape, function(x, y, z)
		-- What makes it dark is the arm in it.
		local b = (y - WRIST.Y) * 1.07
		return if z < at + 0.3 then sqrt(x * x + b * b) - 0.37 else 1
	end, {
		[colour] = row(0, Cut.shade(colour, 0.85), Cut.lit(colour, 0.3)),
		[trim] = row(1, Cut.shade(trim, 0.85), Cut.lit(trim, 0.3)),
		[seam] = row(2, seam, seam),
		[inside] = row(3, inside, inside),
	}, function(x, y, z, _, _, _, value)
		-- Under the hem and in the folds it is darker.
		local along = z - at
		local b = (y - WRIST.Y) * 1.07
		local turn = x / max(sqrt(x * x + b * b), 1e-3)
		return value
			+ 0.12
			- 0.35 * exp(-((along - 0.3) / 0.07) ^ 2)
			- 0.26 * soft(-0.2, 1, -fold(along, turn)) * soft(0.3, 0.6, along)
	end)
	return shape, ink
end

function Hands.make(o: Any): Any
	local Wear = require(script.Parent) :: Any
	local bare = o.hand == (o.skin or o.hand)
	local armed = o.sleeve ~= nil and o.sleeve ~= (o.skin or o.hand)
	-- Made and painted once, as her right one; the left one is its mirror image.
	local pieces = {}
	local function add(shape: any, ink: any, line: any?)
		table.insert(pieces, { shape = shape, ink = Wear.new({}):_hull(ink, line or INK) })
	end
	add(skinned(o, bare and not armed, bind))
	if armed then
		add(sleeve(o))
	elseif not bare then
		add(sleeve({ sleeve = o.hand, trim = Cut.shade(o.hand, 0.35) }))
	end
	local out = {}
	for _, side in { 1, -1 } do
		local w = Wear.new({ skin = o.skin or o.hand })
		local function place(p: Vector3): Vector3
			return V3(p.X * side, p.Y, p.Z)
		end
		for i, chain in chains do
			local points = {}
			for n, p in chain.points do
				points[n] = place(p)
			end
			w:Chain({ name = "digit" .. i, above = "waist", points = points, kind = "own" })
		end
		w:Chain({ name = "fore", above = "waist", points = { WRIST, WRIST + V3(0, 0, 1) }, kind = "own" })
		local mine = if side > 0
			then bind
			else function(x, y, z, list)
				return bind(-x, y, z, list)
			end
		for _, piece in pieces do
			local shape, ink = piece.shape, piece.ink
			if side < 0 then
				Cut.mirror(shape)
				Cut.mirror(ink)
			end
			w:_add(shape, mine, "waist", "matt", Finishes.matt, 0, { mesh = "paint", sheet = false })
			w:_add(ink, mine, "waist", "ink", Finishes.ink, 0, { mesh = "ink" })
		end
		out[side] = w:Finish()
	end
	return out
end

-- ─── How it is held ──────────────────────────────────────────────────────────────────

-- curl: the three joints of every finger, degrees; more: so much more for each towards the small one; fan: how far apart (1 as
-- modelled); thumb: { over the palm, towards the index finger, its two joints }; one = { [finger] = { curl } }; quick; move(t, how,
-- add): add(finger, first, second, third) degrees
local ROWS: { [string]: any } = {
	rest = { curl = { 16, 26, 18 }, more = { 4, 5, 3 }, fan = 0.26, thumb = { 14, 8, 8, 14 } },
	cup = {
		curl = { 15, 30, 22 },
		more = { 4, 3, 2 },
		fan = 0.39,
		thumb = { 26, -2, 6, 14 },
		move = function(t, _, add)
			for i = 1, 4 do
				add(i, 1.4 * sin(t * 1.6 - i * 0.5), 1.8 * sin(t * 1.6 - i * 0.5 - 0.6), 0)
			end
			add(5, 0, 1.6 * sin(t * 1.6 - 2.4), 0)
		end,
	},
	stroke = {
		curl = { 10, 18, 14 },
		more = { 2, 3, 2 },
		fan = 0.1,
		thumb = { 12, 10, 8, 16 },
		most = { 20, 27, 20 }, -- so far a finger closes round what it strokes
		move = function(t, how, add)
			-- They come after the hand one by one, the small one last.
			local pace = how.pace or 0
			for i = 1, 4 do
				local s = sin(t * 7 - i * 0.55) * pace
				add(i, 5 * s, 3 * s, 4 * sin(t * 7 - i * 0.55 - 0.8) * pace)
			end
		end,
	},
	scratch = {
		curl = { 24, 42, 30 },
		more = { 1, 2, 2 },
		fan = 0.29,
		thumb = { 22, 14, 14, 24 },
		quick = 34,
		move = function(t, how, add)
			local pace = 0.25 + 0.75 * (how.pace or 0)
			for i = 1, 4 do
				local s = sin(t * 24 - i * 0.9) * pace
				add(i, 5 * s, 17 * s, 12 * s)
			end
		end,
	},
	tickle = {
		curl = { 22, 30, 20 },
		more = { 2, 2, 2 },
		fan = 0.49,
		thumb = { 16, 4, 6, 12 },
		quick = 34,
		move = function(t, how, add)
			local pace = 0.4 + 0.6 * (how.pace or 0)
			for i = 1, 4 do
				add(i, 19 * sin(t * 16 - i * 1.9) * pace, 15 * sin(t * 16 - i * 1.9 - 0.7) * pace, 8 * pace)
			end
			add(5, 6 * sin(t * 16) * pace, 0, 5 * pace)
		end,
	},
	offer = { curl = { 5, 9, 8 }, more = { 2, 3, 3 }, fan = 0.21, thumb = { 2, -2, 2, 6 } },
	pinch = {
		curl = { 40, 40, 22 },
		more = { 0, 0, 0 },
		fan = 0.18,
		thumb = { 46, 20, 16, 22 },
		one = { [1] = { 44, 44, 26 }, [2] = { 48, 42, 24 }, [3] = { 30, 34, 22 }, [4] = { 18, 28, 20 } },
	},
	clap = { curl = { 3, 7, 5 }, more = { 1, 1, 1 }, fan = 0.13, thumb = { 0, 12, 2, 6 }, quick = 30 },
	point = {
		curl = { 74, 88, 46 },
		more = { 1, 0, 0 },
		fan = 0.16,
		thumb = { 44, 34, 18, 38 },
		one = { [1] = { 5, 8, 6 } },
	},
	grab = { curl = { 60, 76, 44 }, more = { 3, 2, 0 }, fan = 0.16, thumb = { 48, 24, 20, 34 }, quick = 26 },
	open = { curl = { -6, 2, 3 }, more = { 0, 0, 0 }, fan = 0.88, thumb = { -12, -12, -6, -6 } },
	hail = { -- two fingers up, as they do in every photograph
		curl = { 70, 86, 46 },
		more = { 0, 0, 0 },
		fan = 0.99,
		thumb = { 46, 34, 16, 40 },
		one = { [1] = { -2, 3, 3 }, [2] = { 0, 3, 3 } },
	},
}
Hands.ROWS = ROWS

local State = {}
State.__index = State

function Hands.new(side: number?): any
	local self = setmetatable({
		side = side or 1,
		name = "rest",
		how = {},
		time = 0,
		warps = {},
		at = {}, -- [digit] = { aside, first, second, third, over? }
		speed = {},
		wrist = { 0, 0, 0, 0 },
	}, State) :: any
	for i = 1, 5 do
		self.at[i], self.speed[i] = { 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0 }
	end
	self:Step(0, true)
	return self
end

function State:Pose(name: string, how: Any?)
	if not ROWS[name] then
		error("Hands: there is no pose " .. name, 2)
	end
	if self.name ~= name then
		self.name = name
	end
	self.how = how or {}
end

local turned = CFrame.fromAxisAngle
local function around(point: Vector3, turn: CFrame): CFrame
	return CFrame.new(point) * turn * CFrame.new(-point)
end

local BACK = 16 -- degrees: so far a finger gives way when it is pressed against something
local HALVES = 6 -- how often the place where a finger touches is halved

-- Where the joints of a digit are for these angles. fn(joint, warp) after each.
local function chainOf(i: number, a: { number }, first: CFrame?): (CFrame, CFrame, CFrame)
	local chain = chains[i]
	local points, axis = chain.points, chain.axis
	local base = first or around(points[1], turned(UP, rad(-a[1])))
	local one = base * around(points[1], turned(axis, rad(a[2])))
	local two = one * around(points[2], turned(axis, rad(a[3])))
	return one, two, two * around(points[3], turned(axis, rad(a[4])))
end

-- Closes a finger joint by joint until it lies on what it touches: angles as they are to be, or less. A joint closes only as far
-- as the ones after it can still stretch clear.
local function close(self: any, i: number, goal: { number }, most: { number }?, skin: any)
	local chain, side = chains[i], self.side
	local points, radius, axis = chain.points, chain.radius, chain.axis
	local high, low = {}, {}
	for j = 1, 3 do
		high[j] = if most then most[j] - BEND[j] else goal[j + 1]
		low[j] = min(goal[j + 1], high[j]) - BACK
	end
	local warp = around(points[1], turned(UP, rad(-goal[1])))
	for j = 1, 3 do
		local function free(angle: number): boolean
			local now = warp
			for k = j, 3 do
				now *= around(points[k], turned(axis, rad(if k == j then angle else low[k])))
				local from, to = points[k], points[k + 1]
				local p, q = now * to, now * from:Lerp(to, 0.55)
				if
					skin(p.X * side, p.Y, p.Z) < radius[k + 1] * 0.92
					or skin(q.X * side, q.Y, q.Z) < radius[k] * 0.92
				then
					return false
				end
			end
			return true
		end
		local at = high[j]
		if not free(at) then
			local a0, a1 = low[j], at
			at = a0
			if free(a0) then
				for _ = 1, HALVES do
					local mid = (a0 + a1) / 2
					if free(mid) then
						a0 = mid
					else
						a1 = mid
					end
				end
				at = a0
			end
		end
		goal[j + 1] = at
		warp *= around(points[j], turned(axis, rad(at)))
	end
end

function State:Step(dt: number, now: boolean?)
	self.time += dt
	local row, how, t = ROWS[self.name], self.how, self.time
	local goals = {}
	for i = 1, 4 do
		local c, m = row.one and row.one[i], (i - 1)
		local one = c or row.curl
		if c then
			m = 0
		end
		goals[i] = {
			FINGERS[i][5] * (row.fan - 1),
			one[1] + row.more[1] * m - BEND[1],
			one[2] + row.more[2] * m - BEND[2],
			one[3] + row.more[3] * m - BEND[3],
		}
	end
	local thumb = row.thumb
	goals[5] = { thumb[2], 0, thumb[3], thumb[4], thumb[1] }
	local press = how.press or 0
	if row.move then
		row.move(t, how, function(i, a, b, c)
			local g = goals[i]
			g[2] += a
			g[3] += b
			g[4] += c
		end)
	end
	for i = 1, 4 do
		if how.skin then
			close(self, i, goals[i], row.most, how.skin)
		end
		goals[i][4] -= 10 * press -- the last joint gives way
	end
	local quick = row.quick or 17
	for i, goal in goals do
		local at, speed = self.at[i], self.speed[i]
		-- Nothing of a hand arrives at once.
		local own = quick * (1.12 - 0.07 * i)
		for k = 1, 5 do
			local to = goal[k] or 0
			if now then
				at[k], speed[k] = to, 0
			elseif dt > 0 then
				local h = dt / max(1, math.ceil(dt * 90))
				for _ = 1, max(1, math.ceil(dt * 90)) do
					speed[k] = (speed[k] + (to - at[k]) * own * own * h)
						/ (1 + 1.5 * own * h + own * own * h * h)
					at[k] += speed[k] * h
				end
			end
		end
	end
	local wrist = self.wrist
	for k = 1, 2 do
		local to = how.wrist and how.wrist[k] or 0
		wrist[k] = if now then to else wrist[k] + (to - wrist[k]) * (1 - exp(-dt * 14))
	end
	self:_solve()
end

local function mirrored(c: CFrame): CFrame
	local x, y, z, a, b, d, e, f, g, h, i, j = c:GetComponents()
	return CFrame.new(-x, y, z, a, -b, -d, -e, f, g, -h, i, j)
end

function State:_solve()
	local warps, left = self.warps, self.side == -1
	warps[ROOT] = CFrame.identity
	local function set(id: number, warp: CFrame)
		warps[id] = if left then mirrored(warp) else warp
	end
	for i = 1, 4 do
		local one, two, three = chainOf(i, self.at[i])
		local bone = FIRST + (i - 1) * 3
		set(bone + 1, one)
		set(bone + 2, two)
		set(bone + 3, three)
	end
	local a = self.at[5]
	local base = around(THUMB[1], CFrame.Angles(0, 0, rad(a[5])) * CFrame.Angles(0, rad(a[1]), 0))
	local one, two, three = chainOf(5, a, base)
	set(FIRST + 13, one)
	set(FIRST + 14, two)
	set(FIRST + 15, three)
	-- The arm goes the other way when the hand tips up.
	local wrist = self.wrist
	set(FORE, around(WRIST, CFrame.Angles(rad(wrist[1]), rad(wrist[2]), 0)))
end

-- The pad of a digit: where it touches.
function State:Tip(which: number?): Vector3
	if not which then
		return (self:Tip(1) + self:Tip(2)) / 2
	end
	local chain = chains[which]
	local tip, last = chain.points[4], chain.points[3]
	local pad = tip + chain.axis:Cross((tip - last).Unit) * chain.radius[4]
	if self.side == -1 then
		pad = V3(-pad.X, pad.Y, pad.Z)
	end
	return self.warps[FIRST + which * 3] * pad
end

-- Where the pads of a pose are when nothing is in their way: whoever lays a hand on something reckons with this place.
local nominal: { [string]: Vector3 } = {}
function Hands.pads(name: string, side: number): Vector3
	local at = nominal[name]
	if not at then
		local state = Hands.new(1)
		state:Pose(name)
		state:Step(0, true)
		at = state:Tip()
		nominal[name] = at
	end
	return V3(at.X * side, at.Y, at.Z)
end

-- Clapping: where the two palms are, before whoever claps (their middle is the origin, they look to -Z). t = seconds, k = how
-- large; loud = 0..1. The second value is how close they are, 1 = they meet: then it sounds.
function Hands.clap(t: number, side: number, k: number, loud: number?): (CFrame, number)
	local much = loud or 1
	local beat = (t * (2.6 + 1.2 * much)) % 1
	-- Together fast, apart slowly; both bounce a little.
	local shut = if beat < 0.3 then (beat / 0.3) ^ 2 else (1 - (beat - 0.3) / 0.7) ^ 1.6
	local gap = (0.03 + (0.5 + 0.5 * much) * (1 - shut)) * k
	local lift = 0.1 * k * sin(shut * math.pi * 0.5) * much
	return CFrame.new(side * gap, lift + side * 0.05 * k, side * -0.06 * k) * CFrame.Angles(
		rad(38 + 10 * shut),
		0,
		0
	) * CFrame.Angles(0, 0, rad(side * (90 - 16 * (1 - shut)))),
		shut
end

-- An egg somewhere in the world as something a hand can lie on: place = its middle, half = half its size; hand = where the hand
-- is, k = how large.
function Hands.egg(place: CFrame, half: Vector3, hand: CFrame, k: number?): (number, number, number) -> number
	local size = k or 1
	local back = place:ToObjectSpace(hand)
	local field = Field.egg(0, 0, 0, half.X, half.Y, half.Z)
	return function(x, y, z)
		local p = back * V3(x * size, y * size, z * size)
		return field(p.X, p.Y, p.Z) / size
	end
end

return Hands
