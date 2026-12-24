--!native
-- Toy Room: no sky but a child's bedroom in the evening, seen by somebody as small as a toy. The room is deep blue and green; a lamp
-- and a string of little lights fill it with honey up to the height of the eyes, the ceiling is dark and calm.
--
-- It is a real room, a box, and drawn from afar to near. A place is told by a wall one looks at: `base` is the azimuth straight
-- ahead, t how far to the right, y how far up, z how far away. The window's wall is 1 away, the shelves' wall 1.2.
--
-- Where what stands (azimuth): 342 the window with the cat, 22 the rocking horse under a kite, 72 the shelves (the bear waves), 110 a
-- tower of blocks, 162 the bed, 208 the mushroom that is a lamp and over it the paper mobile, 220 the door, 243 the chest, over it
-- drawings, 281 the doll's house, 301 the lamp. Above 34 only stickers that glow in the dark, below -45 the rug with the town.
-- Whoever looks twice: the doll's house has a tenant who is too large for it, and the mouse behind the skirting board (346) knows
-- where the other sock went. One star on the ceiling hangs on its head. The drawing with two eyes is a portrait: see under the bed.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, pi, atan2 =
	math.sin,
	math.cos,
	math.rad,
	math.deg,
	math.abs,
	math.sqrt,
	math.floor,
	math.ceil,
	math.clamp,
	math.max,
	math.min,
	math.pi,
	math.atan2

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

-- The four walls: where one looks, and how far away they are.
local WINDOW, SHELVES, BED, CHEST = 342, 72, 162, 252
local NEAR, WIDE = 1, 1.2
local FLOOR, ROOF = -0.34, 0.7

local HONEY, LAMP, NIGHT = rgb(0xFFC67A), rgb(0xFFE7A8), rgb(0x16344C)
local INK = rgb(0x1E3246)

type Tones = { Color3 } -- in the light, half, in the shade

-- Every colour in this room is warm where the lamp finds it and blue-green where it does not.
local function tones(hex: number, light: number?, shade: number?): Tones
	local colour = rgb(hex)
	return { colour:Lerp(rgb(0xFFEBB4), light or 0.36), colour, colour:Lerp(NIGHT, shade or 0.4) }
end

local WOOD, OAK, DARKWOOD = tones(0xD9934C), tones(0xB9713A), tones(0x8A5230)
local RED, BLUE, TEAL, YELLOW = tones(0xE2503A), tones(0x3E86C0), tones(0x2AA79B), tones(0xF6BE45)
local CREAM, GREEN, BEAR, GREY = tones(0xF6E2BC, 0.4, 0.34), tones(0x74A95A), tones(0xB87840), tones(0x8FB3BC)

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

local function apart(one: number, two: number): number
	return abs((one - two + 180) % 360 - 180)
end

-- ─── The room ───────────────────────────────────────────────────────────────────────

local function at(base: number, t: number, y: number, z: number): (number, number)
	return base + deg(atan2(t, z)), deg(atan2(y, sqrt(t * t + z * z)))
end

-- The elevation where the walls end, at height y.
local function rim(y: number): (number) -> number
	return function(az)
		local a = rad(az - WINDOW)
		return deg(math.atan(y / min(WIDE / max(abs(sin(a)), 1e-6), NEAR / max(abs(cos(a)), 1e-6))))
	end
end

-- Walks along straight edges, for they are bows on this picture.
local function walk(base: number, corners: { number }, closed: boolean): { number }
	local points = {}
	local count = #corners
	local last: number? = nil
	for i = 1, if closed then count else count - 3, 3 do
		local j = if i + 3 > count then 1 else i + 3
		local t0, y0, z0, t1, y1, z1 =
			corners[i], corners[i + 1], corners[i + 2], corners[j], corners[j + 1], corners[j + 2]
		local turn = apart(deg(atan2(t1, z1)), deg(atan2(t0, z0)))
		local steps = clamp(ceil(turn / 5), 1, 24)
		for k = 0, if closed or j < count - 2 then steps - 1 else steps do
			local u = k / steps
			local a, e = at(0, t0 + (t1 - t0) * u, y0 + (y1 - y0) * u, z0 + (z1 - z0) * u)
			a = if last then last + (a - last + 180) % 360 - 180 else a
			last = a
			table.insert(points, base + a)
			table.insert(points, e)
		end
	end
	return points
end

local function piece(c: any, base: number, corners: { number }, colour: Color3, alpha: number?)
	c:Fill(walk(base, corners, true), colour, alpha)
end

local function stroke(
	c: any,
	base: number,
	corners: { number },
	width: number,
	colour: Color3,
	alpha: number?
)
	c:Line(walk(base, corners, false), width, colour, alpha)
end

local function face(
	c: any,
	base: number,
	t0: number,
	t1: number,
	y0: number,
	y1: number,
	z: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t0, y0, z, t1, y0, z, t1, y1, z, t0, y1, z }, colour, alpha)
end

local function level(
	c: any,
	base: number,
	t0: number,
	t1: number,
	y: number,
	z0: number,
	z1: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t0, y, z0, t1, y, z0, t1, y, z1, t0, y, z1 }, colour, alpha)
end

local function flank(
	c: any,
	base: number,
	t: number,
	y0: number,
	y1: number,
	z0: number,
	z1: number,
	colour: Color3,
	alpha: number?
)
	piece(c, base, { t, y0, z0, t, y0, z1, t, y1, z1, t, y1, z0 }, colour, alpha)
end

-- Outline of a box with round corners.
local function rounded(x0: number, y0: number, x1: number, y1: number, r: number): { number }
	local list = {}
	for i, q in { { x1 - r, y0 + r }, { x1 - r, y1 - r }, { x0 + r, y1 - r }, { x0 + r, y0 + r } } do
		for k = 0, 4 do
			local a = rad(-180 + 90 * i + 22.5 * k)
			table.insert(list, q[1] + r * cos(a))
			table.insert(list, q[2] + r * sin(a))
		end
	end
	return list
end

-- An outline { t, y, ... } on a wall.
local function plate(c: any, base: number, z: number, points: { number }, colour: Color3, alpha: number?)
	local list = {}
	for i = 1, #points, 2 do
		table.insert(list, points[i])
		table.insert(list, points[i + 1])
		table.insert(list, z)
	end
	piece(c, base, list, colour, alpha)
end

-- A solid board or box: its front, and what one sees of its sides, with a soft dark edge around it.
local function solid(
	c: any,
	base: number,
	t0: number,
	t1: number,
	y0: number,
	y1: number,
	z0: number,
	z1: number,
	of: Tones,
	plain: boolean?
)
	local e = if plain then 0 else 0.0045 * z0
	if e > 0 then
		face(c, base, t0 - e, t1 + e, y0 - e, y1 + e, z0, of[3]:Lerp(INK, 0.6))
	end
	if y1 < 0 then
		level(c, base, t0, t1, y1, z0, z1, of[1])
	elseif y0 > 0 then
		level(c, base, t0, t1, y0, z0, z1, of[3]:Lerp(INK, 0.25))
	end
	if t0 > 0 then
		flank(c, base, t0, y0, y1, z0, z1, of[3])
	elseif t1 < 0 then
		flank(c, base, t1, y0, y1, z0, z1, of[3])
	end
	face(c, base, t0, t1, y0, y1, z0, of[2])
	local h = min((y1 - y0) * 0.28, 0.012)
	face(c, base, t0, t1, y1 - h, y1, z0, of[1])
end

-- ─── A pen for toys ─────────────────────────────────────────────────────────────────

-- What draw(p) draws stands on (az, el); x and y are degrees times size. It is called twice: first everything a little larger
-- and dark, which is the outline of the whole, then in colours.
local function toy(
	c: any,
	az: number,
	el: number,
	size: number,
	draw: (any) -> (),
	edge: number?,
	ink: Color3?
)
	local dark = true
	local grow, shade = edge or 0.26, ink or INK
	local p: any = {}
	local function place(x: number, y: number): (number, number)
		return c:At(az, el, x * size, y * size)
	end
	p.place = place
	local function oval(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		local a, e = place(x, y)
		c:Oval(a, e, rx * size, ry * size, colour, 1, nil, turn)
	end
	local function line(points: { number }, width: number, colour: Color3, alpha: number?)
		local list = {}
		for i = 1, #points, 2 do
			local a, e = place(points[i], points[i + 1])
			table.insert(list, a)
			table.insert(list, e)
		end
		c:Line(list, width, colour, alpha)
	end
	function p.oval(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		if dark then
			oval(x, y, rx + grow / size, ry + grow / size, shade, turn)
		else
			oval(x, y, rx, ry, colour, turn)
		end
	end
	function p.poly(points: { number }, colour: Color3)
		if dark then
			local ring = table.clone(points)
			table.insert(ring, points[1])
			table.insert(ring, points[2])
			line(ring, grow * 2, shade)
		else
			c:Shape(az, el, points, colour, 1, 0, size)
		end
	end
	-- Something round and solid, the light from above and a little from the left.
	function p.lump(x: number, y: number, rx: number, ry: number, of: Tones, turn: number?)
		p.oval(x, y, rx, ry, of[3], turn)
		if not dark then
			oval(x - rx * 0.06, y + ry * 0.08, rx * 0.91, ry * 0.9, of[2], turn)
			oval(x - rx * 0.2, y + ry * 0.32, rx * 0.6, ry * 0.52, of[1], turn)
		end
	end
	function p.box(x0: number, y0: number, x1: number, y1: number, r: number, of: Tones)
		p.poly(rounded(x0, y0, x1, y1, r), of[3])
		if not dark then
			local w, h = x1 - x0, y1 - y0
			c:Shape(az, el, rounded(x0, y0 + h * 0.08, x1 - w * 0.13, y1, r), of[2], 1, 0, size)
			local s = min(w, h) * 0.13
			local q = min(r, h * 0.2)
			c:Shape(
				az,
				el,
				rounded(x0 + s * 0.7, y1 - s * 0.7 - h * 0.2, x1 - w * 0.2, y1 - s * 0.7, min(q, h * 0.1)),
				of[1],
				1,
				0,
				size
			)
		end
	end
	-- An arm, a tail: { x, y, radius } close together.
	function p.limb(points: { number }, r0: number, r1: number, of: Tones)
		local list = {}
		local n = #points // 2
		for k = 0, 24 do
			local u = k / 24 * (n - 1)
			local i = min(floor(u), n - 2)
			local f = u - i
			local x0, y0, x1, y1 = points[i * 2 + 1], points[i * 2 + 2], points[i * 2 + 3], points[i * 2 + 4]
			table.insert(list, { x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, r0 + (r1 - r0) * k / 24 })
		end
		if dark then
			for _, q in list do
				p.oval(q[1], q[2], q[3], q[3], shade)
			end
			return
		end
		for pass = 3, 1, -1 do
			local move, share = ({ 0.34, 0.12, 0 })[pass], ({ 0.4, 0.84, 1 })[pass]
			for _, q in list do
				oval(q[1] - q[3] * move, q[2] + q[3] * move, q[3] * share, q[3] * share, of[pass])
			end
		end
	end
	-- Only in colours: what is painted on.
	function p.dot(x: number, y: number, rx: number, ry: number, colour: Color3, turn: number?)
		if not dark then
			oval(x, y, rx, ry, colour, turn)
		end
	end
	function p.flat(points: { number }, colour: Color3, alpha: number?)
		if not dark then
			c:Shape(az, el, points, colour, alpha, 0, size)
		end
	end
	function p.line(points: { number }, width: number, colour: Color3, alpha: number?)
		if not dark then
			line(points, width * size, colour, alpha)
		end
	end
	function p.arc(x: number, y: number, r: number, width: number, from: number, to: number, colour: Color3)
		if not dark then
			local a, e = place(x, y)
			c:Arc(a, e, r * size, width * size, from, to, colour)
		end
	end
	function p.glow(x: number, y: number, r: number, colour: Color3, alpha: number)
		if not dark then
			local a, e = place(x, y)
			c:Glow(a, e, r * size, r * size, colour, alpha)
		end
	end
	draw(p)
	dark = false
	draw(p)
end

-- A soft shadow on the floor under something.
local function under(c: any, az: number, el: number, rx: number, ry: number, alpha: number?)
	c:Oval(az, el, rx, ry, rgb(0x3A2A2A), alpha or 0.5, 0.8)
end

-- ─── Walls, floor, ceiling ──────────────────────────────────────────────────────────

local function walls(c: any)
	c:Sweep({
		{ -90, rgb(0x3C2B28) },
		{ -30, rgb(0x7A4E30) },
		{ -17, rgb(0xC98A4C) },
		{ -7, rgb(0xEDAC58) },
		{ 1, rgb(0xFFC56C) },
		{ 7, rgb(0xF0BF76) },
		{ 13, rgb(0xB4B486) },
		{ 19, rgb(0x6FA698) },
		{ 26, rgb(0x35838F) },
		{ 34, rgb(0x20647A) },
		{ 90, rgb(0x12405C) },
	})
	-- The paper on them: rows of diamonds, only a breath lighter than the wall.
	for i, base in { WINDOW, SHELVES, BED, CHEST } do
		local z, half = if i % 2 == 1 then NEAR else WIDE, if i % 2 == 1 then WIDE else NEAR
		local row = 0
		for y = -0.22, 0.64, 0.115 do
			row += 1
			local colour = rgb(0xFFE3A6):Lerp(rgb(0x8CC8C0), smooth(0.12, 0.34, y))
			local s = if row % 2 == 0 then 1 else 0.62
			local t = -half + (if row % 2 == 0 then 0.07 else 0.14)
			while t < half - 0.03 do
				local a, e = at(base, t, y, z)
				c:Shape(a, e, { 0, -s, s * 0.8, 0, 0, s, -s * 0.8, 0 }, colour, 0.2)
				t += 0.14
			end
		end
	end
	-- Where two walls meet it is darker, and what is far from the lamp is bluer.
	c:Field(-20, 38, 1.4, function(az, el)
		local a = (az - WINDOW) % 180
		local corner = min(abs(a - 50.2), abs(a - 129.8))
		local dim = 0.36 * math.exp(-corner / 5) + 0.17 * smooth(35, 130, apart(az, 300))
		if apart(az, SHELVES) < 39.8 or apart(az, CHEST) < 39.8 then
			dim += 0.07
		end
		return 0.12, 0.36, 0.44, dim * smooth(-26, 6, el)
	end)
	c:Glow(301, 8, 36, 27, rgb(0xFFDC8C), 0.7)
end

local function boards(c: any, rng: any)
	c:Ridge({ top = rim(FLOOR), low = -90, colour = OAK[2] })
	local wide = 0.1
	for row = -10, 9 do
		local z, x = row * wide, -WIDE
		while x < WIDE do
			local to = min(x + rng:Float(0.45, 1), WIDE)
			if WIDE - to < 0.2 then
				to = WIDE
			end
			local colour = rgb(0xC98444):Lerp(rgb(0xDFA15C), rng:Float(0, 1))
			-- Nothing right below us: the rug lies there, and a board that passes under one's feet has no outline here.
			if (row == 0 or row == -1) and x < 0.25 and to > -0.25 then
				if x < -0.25 then
					to = -0.25
				elseif to > 0.25 and x >= -0.25 then
					x = 0.25
				else
					x = max(to, -0.249)
					continue
				end
			end
			level(c, WINDOW, x, to, FLOOR, z, z + wide, rgb(0x8E5A34))
			level(c, WINDOW, x + 0.003, to - 0.003, FLOOR, z + 0.005, z + wide - 0.003, colour)
			level(
				c,
				WINDOW,
				x + 0.003,
				to - 0.003,
				FLOOR,
				z + wide - 0.02,
				z + wide - 0.003,
				rgb(0xF0BC78),
				0.35
			)
			x = to
		end
	end
	-- Darker towards the middle.
	c:Field(-90, -12, 1.4, function(az, el)
		local warm = smooth(75, 10, apart(az, 300))
		return 0.17, 0.16, 0.2, 0.72 * smooth(-15, -48, el) - 0.16 * warm * smooth(-50, -22, el)
	end)
	-- Skirting board.
	for i, base in { WINDOW, SHELVES, BED, CHEST } do
		local z, half = if i % 2 == 1 then NEAR else WIDE, if i % 2 == 1 then WIDE else NEAR
		face(c, base, -half, half, FLOOR, FLOOR + 0.052, z, rgb(0xE9C68E))
		face(c, base, -half, half, FLOOR + 0.044, FLOOR + 0.052, z, rgb(0xFFE6B4))
		face(c, base, -half, half, FLOOR + 0.052, FLOOR + 0.06, z, rgb(0x8A5A38), 0.5)
		face(c, base, -half, half, FLOOR, FLOOR + 0.008, z, rgb(0x6A452E), 0.7)
	end
end

local STICKERS = {
	{ 12, 49, 1.7 },
	{ 352, 62, 1.3 },
	{ 330, 46, 1.2 },
	{ 40, 66, 1.5 },
	{ 58, 47, 1.2 },
	{ 88, 57, 1.9 },
	{ 117, 44, 1.3 },
	{ 131, 63, 1.2 },
	{ 158, 51, 1.7 },
	{ 176, 71, 1.4 },
	{ 190, 45, 1.1 },
	{ 243, 48, 1.5 },
	{ 262, 60, 1.2 },
	{ 284, 45, 1.2 },
	{ 302, 56, 1.8 },
	{ 318, 74, 1.3 },
	{ 90, 80, 1.2 },
	{ 219, 62, 1.6, 180 }, -- it hangs on its head
}

local function crescent(r: number): { number }
	local points = {}
	for k = 0, 20 do
		local a = rad(60 + 240 * k / 20)
		table.insert(points, r * cos(a))
		table.insert(points, r * sin(a))
	end
	for k = 19, 1, -1 do
		local a = rad(80.2 + 199.6 * k / 20)
		table.insert(points, r * (0.35 + 0.879 * cos(a)))
		table.insert(points, r * 0.879 * sin(a))
	end
	return points
end

local function ceiling(c: any)
	c:Ridge({ top = rim(ROOF), low = 0, hang = true, colour = rgb(0x1D5A72) })
	c:Field(27, 90, 2.8, function(_, el)
		return 0.06, 0.21, 0.32, 0.85 * smooth(27, 72, el)
	end)
	-- Its moulding.
	for i, base in { WINDOW, SHELVES, BED, CHEST } do
		local z, half = if i % 2 == 1 then NEAR else WIDE, if i % 2 == 1 then WIDE else NEAR
		face(c, base, -half, half, ROOF - 0.035, ROOF, z, rgb(0x3D8796))
		face(c, base, -half, half, ROOF - 0.044, ROOF - 0.035, z, rgb(0x15455E))
		level(c, base, -half, half, ROOF, z - 0.03, z, rgb(0x2C7084))
	end
	local GLOW = rgb(0xCDE89A)
	for _, s in STICKERS do
		c:Glow(s[1], s[2], s[3] * 2.3, s[3] * 2.3, GLOW, 0.14)
		c:Shape(s[1], s[2], Brushes.star(5, s[3], s[3] * 0.52), GLOW, 0.46, s[4] or 0)
	end
	for _, m in { { 25, 75, 2.6 }, { 205, 53, 2.2 } } do
		c:Glow(m[1], m[2], m[3] * 1.9, m[3] * 1.9, GLOW, 0.14)
		c:Shape(m[1], m[2], crescent(m[3]), GLOW, 0.5, 12)
	end
end

-- ─── The window ─────────────────────────────────────────────────────────────────────

local function window(c: any)
	local z = NEAR
	local w, low, top = 0.34, -0.07, 0.47
	local count = 24
	for k = 0, count - 1 do -- the night
		local y0, y1 = low + (top - low) * k / count, low + (top - low) * (k + 1) / count
		face(
			c,
			WINDOW,
			-w,
			w,
			y0,
			min(y1 + 0.004, top),
			z,
			rgb(0x66AEC8):Lerp(rgb(0x123462), (k / count) ^ 0.75)
		)
	end
	for _, s in
		{ { -0.26, 0.36 }, { -0.12, 0.3 }, { 0.09, 0.37 }, { -0.21, 0.24 }, { 0.05, 0.25 }, { 0.29, 0.22 } }
	do
		local a, e = at(WINDOW, s[1], s[2], z)
		c:Disc(a, e, 0.22, LAMP, 0.9)
	end
	do
		local a, e = at(WINDOW, 0.2, 0.33, z)
		c:Glow(a, e, 5, 5, rgb(0xBFE4E8), 0.4)
		c:Shape(a, e, crescent(1.9), rgb(0xFBF0C8), 1, 24)
	end
	-- Roofs, far and near: from, to, eaves, ridge, chimney.
	local function house(
		t0: number,
		t1: number,
		eave: number,
		ridge: number,
		wall: Color3,
		roof: Color3,
		edge: Color3
	)
		local d = (t1 - t0) * 0.22
		local r = 0.02
		face(c, WINDOW, t0, t1, low, eave, z, wall)
		local l, q = max(t0 - r, -w), min(t1 + r, w)
		plate(c, WINDOW, z, { l, eave, q, eave, min(t1 - d, w), ridge, max(t0 + d, -w), ridge }, roof)
		plate(c, WINDOW, z, {
			max(t0 + d, -w),
			ridge,
			min(t1 - d, w),
			ridge,
			min(t1 - d, w),
			ridge - 0.012,
			max(t0 + d, -w),
			ridge - 0.012,
		}, edge)
	end
	local far, farRoof, farEdge = rgb(0x3F7FA6), rgb(0x2C6594), rgb(0x3F7EA8)
	house(-0.34, -0.2, 0.08, 0.15, far, farRoof, farEdge)
	house(-0.12, 0.05, 0.1, 0.18, far, farRoof, farEdge)
	house(0.15, 0.34, 0.09, 0.16, far, farRoof, farEdge)
	local near, roof, edge = rgb(0x2A5E8C), rgb(0x143A66), rgb(0x3C78A6)
	face(c, WINDOW, 0.0, 0.03, 0.02, 0.13, z, roof)
	face(c, WINDOW, -0.25, -0.22, 0.02, 0.11, z, roof)
	house(-0.32, -0.11, 0.0, 0.085, near, roof, edge)
	house(-0.05, 0.14, 0.02, 0.1, near, roof, edge)
	house(0.2, 0.34, -0.01, 0.075, near, roof, edge)
	for _, q in
		{
			{ -0.27, -0.03 },
			{ -0.18, -0.03 },
			{ 0.0, -0.015 },
			{ 0.27, -0.035 },
			{ -0.04, 0.128 },
			{ 0.24, 0.115 },
		}
	do
		local a, e = at(WINDOW, q[1], q[2], z)
		c:Glow(a, e, 1.8, 1.8, HONEY, 0.6)
		face(c, WINDOW, q[1] - 0.011, q[1] + 0.011, q[2] - 0.013, q[2] + 0.014, z, rgb(0xFFD57C))
	end
	-- Frame, bars, sill.
	local f, dark = CREAM, rgb(0x6E6450)
	local function bar(t0: number, t1: number, y0: number, y1: number)
		face(c, WINDOW, t0 - 0.004, t1 + 0.004, y0 - 0.004, y1 + 0.004, z, dark, 0.7)
		face(c, WINDOW, t0, t1, y0, y1, z, f[2])
		if y1 - y0 > t1 - t0 then
			face(c, WINDOW, t0, t0 + (t1 - t0) * 0.36, y0, y1, z, f[1])
		else
			face(c, WINDOW, t0, t1, y1 - (y1 - y0) * 0.4, y1, z, f[1])
		end
	end
	bar(-0.011, 0.011, low, top)
	bar(-w, w, 0.19, 0.212)
	bar(-w - 0.035, -w, low, top)
	bar(w, w + 0.035, low, top)
	bar(-w - 0.035, w + 0.035, top, top + 0.03)
	solid(c, WINDOW, -w - 0.09, w + 0.09, low - 0.03, low, 0.93, z, CREAM)
	face(c, WINDOW, -w - 0.06, w + 0.06, low - 0.06, low - 0.034, z, rgb(0x9A6A42), 0.4)

	-- The cat on the sill looks out.
	local a, e = at(WINDOW, 0.115, low, 0.95)
	local FUR = rgb(0x1B2F4A)
	toy(c, a, e, 0.92, function(p)
		p.limb(
			{ 1.6, 0.3, 2.9, 0.1, 3.3, -1.2, 2.9, -2.9, 3.5, -4, 4.4, -3.9 },
			0.52,
			0.42,
			{ FUR, FUR, FUR }
		)
		p.oval(0, 2.4, 2.3, 2.7, FUR)
		p.oval(0.2, 1.2, 2.6, 1.4, FUR)
		p.oval(-0.35, 5.9, 1.75, 1.5, FUR)
		p.poly({ -2, 6.2, -1.95, 8.3, -0.5, 7.2 }, FUR)
		p.poly({ 1.25, 6.2, 1.3, 8.3, -0.2, 7.2 }, FUR)
		p.arc(0, 2.4, 2.1, 0.28, 118, 190, rgb(0x5C94B8))
		p.arc(-0.35, 5.9, 1.55, 0.26, 140, 200, rgb(0x5C94B8))
	end, 0.18, rgb(0x0F2036))

	-- Curtains, held by a band, and what hangs over them.
	for side = -1, 1, 2 do
		local function edge2(y: number): number -- the inner edge
			local u = clamp((y - 0.02) / 0.48, 0, 1)
			return if y > 0.02 then 0.44 - 0.2 * u ^ 1.4 else 0.44 - 0.05 * smooth(0.02, -0.12, y)
		end
		local function outer(y: number): number
			return 0.565 + (if y > 0.02 then 0.02 * smooth(0.02, 0.2, y) else 0.03 * smooth(0.02, -0.12, y))
		end
		local function strip(a0: number, a1: number, colour: Color3, grow: number, alpha: number?)
			local points = {}
			for pass = 1, 2 do
				for k = 0, 16 do
					local y = -0.27 + 0.8 * (if pass == 1 then k else 16 - k) / 16
					local i, o = edge2(y) - grow, outer(y) + grow
					table.insert(points, side * (i + (o - i) * (if pass == 1 then a0 else a1)))
					table.insert(
						points,
						y - (if k == 0 and pass == 1 or k == 16 and pass == 2 then grow else 0)
					)
				end
			end
			plate(c, WINDOW, 0.96, points, colour, alpha)
		end
		strip(0, 1, rgb(0x5A1E22), 0.007)
		strip(0, 1, RED[2], 0)
		for _, q in { { 0.0, 0.1 }, { 0.3, 0.42 }, { 0.62, 0.74 }, { 0.9, 1 } } do
			strip(q[1], q[2], rgb(0xA9342C), 0, 0.85)
		end
		for _, q in { { 0.14, 0.24 }, { 0.47, 0.56 }, { 0.78, 0.85 } } do
			strip(q[1], q[2], rgb(0xFF8A5C), 0, 0.75)
		end
		local t0, t1 = side * 0.425, side * 0.58
		plate(c, WINDOW, 0.955, rounded(min(t0, t1), 0.002, max(t0, t1), 0.036, 0.012), rgb(0x8A5A20))
		plate(
			c,
			WINDOW,
			0.955,
			rounded(min(t0, t1) + 0.004, 0.008, max(t0, t1) - 0.004, 0.034, 0.01),
			YELLOW[2]
		)
	end
	-- Scallops over the top.
	for pass = 1, 2 do
		for k = 0, 8 do
			local t = -0.6 + 1.2 * (k + 0.5) / 9
			local h, g = 0.075, if pass == 1 then 0.007 else 0
			local points = {}
			for i = 0, 10 do
				local a2 = rad(180 + 18 * i)
				table.insert(points, t + (0.068 + g) * cos(a2))
				table.insert(points, 0.5 + (h + g) * sin(a2))
			end
			plate(c, WINDOW, 0.945, points, if pass == 1 then rgb(0x5A1E22) else rgb(0xCB4434))
			if pass == 2 then
				plate(
					c,
					WINDOW,
					0.945,
					{ t - 0.045, 0.5, t + 0.01, 0.5, t - 0.005, 0.455, t - 0.032, 0.462 },
					rgb(0xF07850),
					0.7
				)
			end
		end
	end
	plate(c, WINDOW, 0.945, rounded(-0.645, 0.493, 0.645, 0.527, 0.016), rgb(0x55341F))
	plate(c, WINDOW, 0.945, rounded(-0.64, 0.498, 0.64, 0.523, 0.012), WOOD[2])
	plate(c, WINDOW, 0.945, rounded(-0.635, 0.512, 0.635, 0.52, 0.004), WOOD[1])
	for side = -1, 1, 2 do
		local a3, e3 = at(WINDOW, side * 0.655, 0.51, 0.945)
		toy(c, a3, e3, 1, function(p)
			p.lump(0, 0, 1.2, 1.2, YELLOW)
		end)
	end
end

-- ─── Beside it: lamp, horse, kite, and somebody's front door ────────────────────────

local function lamp(c: any)
	local az, el = at(WINDOW, -0.8, FLOOR, 0.89)
	under(c, az, el, 5, 1.3)
	toy(c, az, el, 1, function(p)
		p.lump(0, 0.4, 3.2, 0.9, OAK)
		p.poly({ -0.32, 0.6, 0.32, 0.6, 0.26, 24, -0.26, 24 }, OAK[3])
		p.flat({ -0.32, 0.6, 0, 0.6, 0, 24, -0.26, 24 }, WOOD[2])
		p.lump(0, 12, 0.62, 0.62, WOOD)
		p.poly({ -5.4, 22.4, 5.4, 22.4, 3, 30.4, -3, 30.4 }, rgb(0xFFBE58))
		p.flat({ -5.2, 22.6, 1.6, 22.6, 1.1, 30.2, -2.8, 30.2 }, rgb(0xFFDD88))
		p.flat({ -3.6, 22.8, 0.2, 22.8, 0.2, 30, -1.9, 30 }, rgb(0xFFF8DA))
		p.flat({ -5.4, 22.4, 5.4, 22.4, 5.1, 23.4, -5.1, 23.4 }, RED[2])
		p.flat({ -3.15, 29.8, 3.15, 29.8, 3, 30.4, -3, 30.4 }, RED[2])
		p.line({ 1.6, 22.2, 1.6, 19.6 }, 0.2, OAK[2])
		p.dot(1.6, 19.4, 0.42, 0.42, YELLOW[2])
	end)
	local a, e = c:At(az, el, 0, 25.5)
	c:Glow(a, e - 1, 24, 18, LAMP, 0.42)
	c:Glow(az + 1, el - 3, 24, 8, rgb(0xFFD488), 0.45)
end

local function horse(c: any)
	local az, el = at(WINDOW, 0.7, FLOOR, 0.72)
	under(c, az, el + 0.4, 9, 1.7)
	toy(c, az, el, 0.98, function(p)
		-- The bows it rocks on.
		local rock = {}
		for k = 0, 14 do
			local a = rad(236 + 68 * k / 14)
			table.insert(rock, 14 * cos(a))
			table.insert(rock, 14.4 + 14 * sin(a))
		end
		for k = 14, 0, -1 do
			local a = rad(236 + 68 * k / 14)
			table.insert(rock, 13 * cos(a))
			table.insert(rock, 14.4 + 12.8 * sin(a))
		end
		p.limb({ -3.4, 6, -5, 1.8 }, 0.85, 0.65, OAK)
		p.limb({ 3.4, 6, 5, 1.8 }, 0.85, 0.65, OAK)
		p.poly(rock, RED[2])
		p.line({ -6.6, 2.6, -3.4, 1.4, 0, 1, 3.4, 1.4, 6.6, 2.6 }, 0.34, RED[1])
		p.limb({ 4.6, 8.4, 6.6, 8.6, 7.4, 6.6, 7, 4.6 }, 0.6, 0.5, CREAM) -- tail
		p.limb({ -2.6, 6.4, -3.4, 2 }, 1, 0.7, BEAR)
		p.limb({ 2.8, 6.4, 3.4, 2 }, 1, 0.7, BEAR)
		p.lump(0.2, 7.2, 5, 2.6, BEAR)
		p.limb({ -3.2, 8, -4.6, 12.2 }, 2, 1.5, BEAR)
		p.poly({ -4.4, 13.4, -4.1, 16, -2.9, 13.8 }, BEAR[2])
		p.lump(-5.6, 12.7, 2.6, 1.7, BEAR, 22)
		p.lump(-7.2, 11.8, 1.35, 1.25, CREAM)
		for _, q in { { -3.2, 14.2 }, { -2.3, 12.8 }, { -1.7, 11.2 }, { -1.2, 9.6 } } do -- mane
			p.lump(q[1], q[2], 1, 1.05, CREAM)
		end
		p.lump(0.8, 9.1, 2.5, 1, RED)
		p.poly(rounded(-0.4, 6, 1.9, 9, 0.6), RED[2])
		p.flat(rounded(-0.1, 6.3, 1.2, 8.8, 0.4), RED[1])
		p.dot(-5.6, 13.2, 0.42, 0.5, INK)
		p.dot(-5.7, 13.4, 0.15, 0.17, CREAM[1])
		p.dot(-7.7, 11.9, 0.22, 0.26, BEAR[3])
		p.line({ -6.3, 14, -5.9, 11, -3.4, 10.4 }, 0.3, TEAL[2])
		p.limb({ -5.4, 11, -3.4, 10.7 }, 0.42, 0.42, YELLOW)
	end)
end

local function kite(c: any)
	local a, e = at(WINDOW, 0.93, 0.245, NEAR)
	toy(c, a, e, 0.92, function(p)
		p.line({ 0.4, -5, 1.6, -7.5, -0.2, -9.6, 1, -12 }, 0.26, CREAM[2])
		p.poly({ -0.4, 5.6, 4, 1.4, 0.4, -5, -4, 0.8 }, TEAL[2])
		p.flat({ -0.4, 5.6, 4, 1.4, 0.1, 1.1 }, YELLOW[2])
		p.flat({ 0.4, -5, -4, 0.8, 0.1, 1.1 }, YELLOW[1])
		p.flat({ -0.4, 5.6, 0.1, 1.1, -4, 0.8 }, TEAL[1])
		p.line({ -0.4, 5.6, 0.4, -5 }, 0.22, OAK[3])
		p.line({ -4, 0.8, 4, 1.4 }, 0.22, OAK[3])
		for k, q in { { 1.2, -7 }, { 0.1, -9.2 }, { 0.9, -11.4 } } do
			local of = if k == 2 then TEAL else RED
			p.poly({ q[1], q[2], q[1] - 1.2, q[2] + 0.7, q[1] - 1.1, q[2] - 0.6 }, of[2])
			p.poly({ q[1], q[2], q[1] + 1.2, q[2] + 0.6, q[1] + 1.2, q[2] - 0.7 }, of[1])
		end
	end, 0.2)
end

-- The lost sock and its brother: along these points from the cuff to the toe.
local function stocking(p: any, path: { { number } })
	local stripe = CREAM[2]
	local thick = 1.55
	for i = 1, #path - 1 do
		p.limb({ path[i][1], path[i][2], path[i + 1][1], path[i + 1][2] }, thick, thick, BLUE)
	end
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local mx, my = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local d = sqrt(dx * dx + dy * dy)
		local nx, ny, sx, sy = -dy / d * 1.5, dx / d * 1.5, dx / d * 0.4, dy / d * 0.4
		p.flat({
			mx - nx - sx,
			my - ny - sy,
			mx - nx + sx,
			my - ny + sy,
			mx + nx + sx,
			my + ny + sy,
			mx + nx - sx,
			my + ny - sy,
		}, stripe)
	end
	local last, first, second = path[#path], path[1], path[2]
	p.lump(last[1], last[2], 1.35, 1.35, RED)
	p.lump(first[1], first[2], 1.05, 1.8, RED, deg(atan2(second[2] - first[2], second[1] - first[1])))
end

local function mouse(c: any)
	local a, e = at(WINDOW, 0.07, FLOOR, NEAR)
	c:Glow(a, e + 2, 6, 5, LAMP, 0.6)
	toy(c, a, e, 1.35, function(p)
		-- Its round front door; inside there is light, a picture, and nobody.
		p.box(-1.9, 0, 1.9, 3.3, 1.6, OAK)
		p.dot(0, 1.6, 1.25, 1.2, rgb(0xFFF0B4))
		p.flat({ -1.25, 0, 1.25, 0, 1.25, 1.6, -1.25, 1.6 }, rgb(0xFFF0B4))
		p.flat({ -1, 0, 0.2, 0, 0.2, 0.9, -1, 0.9 }, rgb(0xE59A4E))
		p.dot(0.55, 2.05, 0.34, 0.34, RED[2])
		p.poly({ -2.2, -0.5, 2.2, -0.5, 1.9, 0.05, -1.9, 0.05 }, TEAL[2])
	end, 0.2)
	-- It sleeps outside, in the best bag there is.
	a, e = at(WINDOW, 0.25, FLOOR, 0.86)
	c:Oval(a + 0.4, e - 0.1, 6.4, 1.2, rgb(0x2A2026), 0.5, 0.7)
	toy(c, a, e, 1.12, function(p)
		p.lump(-3.7, 1.9, 1.35, 1.25, GREY)
		p.lump(-3.9, 3.3, 0.85, 0.85, GREY)
		p.lump(-2.5, 3.2, 0.85, 0.85, GREY)
		p.dot(-3.85, 3.25, 0.45, 0.45, rgb(0xF0B79A))
		p.dot(-5.05, 1.7, 0.28, 0.26, INK)
		p.arc(-4.1, 2, 0.4, 0.2, 200, 340, INK)
		stocking(
			p,
			{ { -2.2, 1.6 }, { -0.8, 1.6 }, { 0.6, 1.5 }, { 2, 1.5 }, { 3.2, 1.7 }, { 4, 2.7 }, { 4.3, 3.8 } }
		)
	end, 0.2)
end

-- ─── The shelves ────────────────────────────────────────────────────────────────────

local function bear(p: any)
	p.lump(-2.4, 9.9, 1.05, 1.05, BEAR)
	p.lump(2.3, 9.9, 1.05, 1.05, BEAR)
	p.limb({ 2, 5, 3.9, 6.8, 4.7, 9.4 }, 1.02, 0.95, BEAR) -- it waves
	p.lump(4.75, 9.7, 1.1, 1.1, BEAR)
	p.lump(0, 3.2, 3, 3.2, BEAR)
	p.dot(0, 2.9, 1.9, 2.1, CREAM[2])
	p.dot(-0.2, 3.2, 1.6, 1.7, CREAM[1])
	p.limb({ -2.3, 5, -3.7, 3.4, -3.4, 1.8 }, 1.02, 0.95, BEAR)
	p.lump(-2.1, 0.9, 1.5, 1.2, BEAR)
	p.lump(2.1, 0.9, 1.5, 1.2, BEAR)
	p.dot(-2.2, 0.9, 0.8, 0.7, CREAM[2])
	p.dot(2, 0.9, 0.8, 0.7, CREAM[2])
	p.lump(0, 8.2, 3, 2.5, BEAR)
	p.dot(-0.1, 7.4, 1.35, 1.05, CREAM[2])
	p.dot(-0.15, 7.55, 1.15, 0.85, CREAM[1])
	p.dot(-0.1, 7.95, 0.52, 0.38, INK)
	p.arc(-0.1, 7.45, 0.5, 0.2, 200, 340, INK)
	for _, x in { -1.35, 1.15 } do
		p.dot(x, 8.8, 0.38, 0.46, INK)
		p.dot(x - 0.1, 9, 0.13, 0.15, CREAM[1])
	end
	p.poly({ 0, 5.5, -1.7, 6.3, -1.7, 4.7 }, RED[2])
	p.poly({ 0, 5.5, 1.7, 6.3, 1.7, 4.7 }, RED[2])
	p.lump(0, 5.5, 0.55, 0.55, RED)
end

local function robot(p: any)
	p.box(-2.6, 0, -0.4, 1.6, 0.5, RED)
	p.box(0.4, 0, 2.6, 1.6, 0.5, RED)
	p.limb({ -2.6, 5.2, -4, 4.2, -4, 2.8 }, 0.55, 0.55, GREY)
	p.limb({ 2.6, 5.2, 4, 4.2, 4, 2.8 }, 0.55, 0.55, GREY)
	p.lump(-4, 2.4, 0.95, 0.85, RED)
	p.lump(4, 2.4, 0.95, 0.85, RED)
	p.box(-2.7, 1.5, 2.7, 6.2, 0.7, BLUE)
	p.poly(rounded(-1.7, 2.6, 1.5, 5, 0.4), CREAM[2])
	p.dot(-0.9, 3.8, 0.55, 0.55, RED[2])
	p.dot(0.6, 3.8, 0.55, 0.55, YELLOW[2])
	p.poly({ -0.15, 9.4, 0.15, 9.4, 0.15, 11, -0.15, 11 }, GREY[2])
	p.lump(0, 11.2, 0.6, 0.6, RED)
	p.lump(-2.6, 8, 0.7, 0.9, RED)
	p.lump(2.6, 8, 0.7, 0.9, RED)
	p.box(-2.4, 6.4, 2.4, 9.7, 0.9, GREY)
	for _, x in { -1.1, 0.9 } do
		p.dot(x, 8.3, 0.75, 0.75, INK)
		p.dot(x, 8.3, 0.52, 0.52, rgb(0xBFF4DC))
	end
	p.line({ -0.9, 7.1, 0.7, 7.1 }, 0.3, INK)
end

local function boat(p: any)
	p.poly({ -0.25, 1.8, 0.25, 1.8, 0.2, 11, -0.2, 11 }, OAK[2])
	p.poly({ 0.7, 3, 4.7, 3.4, 0.7, 10.4 }, CREAM[2])
	p.flat({ 0.7, 3, 2.6, 3.2, 0.7, 10.4 }, CREAM[1])
	p.poly({ -0.7, 3, -3.9, 3.4, -0.7, 9.4 }, YELLOW[2])
	p.flat({ -0.7, 3, -2, 3.2, -0.7, 9.4 }, YELLOW[1])
	p.poly({ 0, 11, 2, 10.5, 0, 9.9 }, RED[2])
	p.poly({ -5, 2.7, 5.2, 2.7, 3.8, 0.4, 2.8, 0, -2.8, 0, -4, 0.4 }, RED[3])
	p.flat({ -5, 2.7, 4.6, 2.7, 3, 0.6, -3.8, 0.6 }, RED[2])
	p.flat({ -5, 2.7, 5.2, 2.7, 4.8, 2, -4.6, 2 }, CREAM[2])
end

local function globe(p: any)
	p.lump(0, 0.6, 2.4, 0.7, OAK)
	p.poly({ -0.4, 0.6, 0.4, 0.6, 0.4, 2, -0.4, 2 }, OAK[2])
	p.lump(0, 5.4, 3.7, 3.7, BLUE)
	local land, shore = GREEN[2], GREEN[1]
	p.dot(-1.3, 6.7, 1.3, 0.9, shore, 20)
	p.dot(-0.9, 5.9, 0.8, 1, land, 10)
	p.dot(-0.6, 4, 0.7, 1.3, land, 15)
	p.dot(1.7, 6.2, 1.1, 1.4, land, -20)
	p.dot(2, 4.3, 0.7, 0.9, land)
	p.arc(0, 5.4, 4.3, 0.45, -100, 80, YELLOW[2])
	p.lump(0.6, 9.8, 0.5, 0.5, YELLOW)
end

local function rocket(p: any)
	p.poly({ -1.4, 3.4, -3.4, 0, -1.2, 1 }, RED[2])
	p.poly({ 1.4, 3.4, 3.4, 0, 1.2, 1 }, RED[3])
	local hull = {}
	for k = 0, 12 do
		local a = k / 12
		table.insert(hull, 1.9 * sin(pi * (0.2 + 0.8 * a)) ^ 0.8 + 0.02)
		table.insert(hull, 0.8 + 9.4 * a)
	end
	for k = 12, 0, -1 do
		local a = k / 12
		table.insert(hull, -1.9 * sin(pi * (0.2 + 0.8 * a)) ^ 0.8 - 0.02)
		table.insert(hull, 0.8 + 9.4 * a)
	end
	p.poly(hull, CREAM[2])
	p.flat({ -1.3, 1.4, -0.4, 1.4, -0.3, 8, -1.1, 6.8, -1.6, 4 }, CREAM[1])
	p.flat({ -1.45, 7.4, 1.45, 7.4, 0.8, 9, 0, 10.2, -0.8, 9 }, RED[2])
	p.dot(0, 5.3, 1, 1, OAK[3])
	p.dot(0, 5.3, 0.72, 0.72, TEAL[1])
	p.flat({ -1.4, 2.3, 1.4, 2.3, 1.2, 1.4, -1.2, 1.4 }, TEAL[2])
	p.poly({ -0.3, 3.4, 0.3, 3.4, 0.35, 0, -0.35, 0 }, RED[2])
end

-- Books in a row: { width, height, tones }, the last leans.
local function books(p: any, x: number, list: { any }, lean: boolean?)
	for i, b in list do
		if lean and i == #list then
			local w, h, k = b[1], b[2], 2.4
			p.poly({ x + k, 0, x + k + w, 0.5, x + w * 0.95, h + 0.4, x, h }, b[3][2])
			p.flat({ x + k, 0, x + k + w * 0.4, 0.2, x + w * 0.4, h + 0.2, x, h }, b[3][1])
		else
			p.box(x, 0, x + b[1], b[2], 0.25, b[3])
			p.line({ x + 0.3, b[2] * 0.3, x + b[1] - 0.3, b[2] * 0.3 }, 0.3, YELLOW[1], 0.8)
		end
		x += b[1] + 0.12
	end
end

local function elephant(p: any)
	p.box(-4.2, 0.9, 4.2, 1.9, 0.4, OAK)
	for _, x in { -3, 3 } do
		p.lump(x, 0.8, 0.95, 0.95, YELLOW)
	end
	p.limb({ 2.2, 4.2, 2.3, 2.3 }, 1.1, 1, GREY)
	p.limb({ -1.4, 4.2, -1.5, 2.3 }, 1.1, 1, GREY)
	p.lump(0.6, 5.4, 3.4, 2.6, GREY)
	p.limb({ -3.6, 6.4, -5, 5, -5.2, 3.4, -4.4, 2.8 }, 0.95, 0.5, GREY)
	p.lump(-2.8, 6.9, 2.1, 2, GREY)
	p.lump(-1.4, 6.6, 1.4, 1.9, TEAL)
	p.dot(-3.8, 7.2, 0.34, 0.4, INK)
	p.poly(rounded(-0.2, 6.4, 2.6, 8.2, 0.5), RED[2])
end

local function basket(p: any)
	p.lump(-2.2, 5, 1.9, 1.9, RED)
	p.lump(2, 5.2, 2.1, 2.1, YELLOW)
	p.lump(0, 6, 1.9, 1.9, TEAL)
	p.poly({ -4.4, 4.6, 4.4, 4.6, 3.5, 0, -3.5, 0 }, WOOD[3])
	p.flat({ -4.2, 4.4, 3.2, 4.4, 2.6, 0.3, -3.4, 0.3 }, WOOD[2])
	for k = 1, 3 do
		p.line({ -4.1 + k * 0.16, 4.5 - k * 1.1, 4.1 - k * 0.16, 4.5 - k * 1.1 }, 0.24, WOOD[3], 0.8)
	end
	p.box(-4.7, 4, 4.7, 5, 0.45, WOOD)
end

local CASE = { -0.205, 0.215 } -- its two walls inside
local ROWS = { FLOOR + 0.03, -0.055, 0.215 } -- on what the toys stand
local HIGH = { -0.075, 0.195, 0.445 } -- up to where

local function shelves(c: any)
	local l, r, z0, z1 = -0.63, 0.63, 1, WIDE
	-- Its shadow on the wall.
	face(c, SHELVES, l - 0.05, r + 0.03, FLOOR, 0.49, 1.19, rgb(0x1B4452), 0.25)
	for k = 1, 4 do
		level(c, SHELVES, l - 0.02 * k, r + 0.02 * k, FLOOR, 1 - 0.03 * k, 1, rgb(0x3A2A2A), 0.16)
	end
	face(c, SHELVES, l, r, FLOOR, 0.47, z1 - 0.005, rgb(0x2B5C66))
	local columns = { l + 0.022, CASE[1], CASE[2], r - 0.022 }
	for row = 1, 3 do
		for i = 1, 3 do
			local a, b = columns[i] + 0.011, columns[i + 1] - 0.011
			local y0, y1 = ROWS[row], HIGH[row]
			-- The far side in three tones: lighter below, where the light falls.
			local back = ({ rgb(0x36636A), rgb(0x47807E), rgb(0x2F6B78) })[row]
			face(c, SHELVES, a, b, y0, y1, z1 - 0.01, back)
			face(c, SHELVES, a, b, y0 + (y1 - y0) * 0.72, y1, z1 - 0.01, INK, 0.22)
			-- What one sees of the sides, the board below and the one above.
			if b < 0 then
				flank(c, SHELVES, b, y0, y1, z0, z1, OAK[3])
			elseif a > 0 then
				flank(c, SHELVES, a, y0, y1, z0, z1, OAK[3])
			end
			if y0 < 0 then
				level(c, SHELVES, a, b, y0, z0, z1, WOOD[2])
			end
			if y1 > 0 then
				level(c, SHELVES, a, b, y1, z0, z1, DARKWOOD[3])
			end
		end
	end
	local function stand(row: number, t: number, size: number, draw: (any) -> ())
		local az, el = at(SHELVES, t, ROWS[row], 1.07)
		c:Oval(az, el + 0.1, 5 * size, 0.9, INK, 0.45, 0.7)
		toy(c, az, el, size, draw)
	end
	stand(1, -0.41, 0.95, basket)
	stand(1, 0.0, 1, function(p)
		-- Books lying, and a small drum on them.
		p.box(-5, 0, 5, 1.7, 0.4, TEAL)
		p.box(-4.4, 1.7, 4.6, 3.3, 0.4, RED)
		p.box(-4.8, 3.3, 3.8, 4.7, 0.4, YELLOW)
		p.box(-2.6, 4.7, 2.6, 8, 0.6, BLUE)
		p.line({ -2.4, 5.3, -1.2, 7.4, 0, 5.3, 1.2, 7.4, 2.4, 5.3 }, 0.28, CREAM[1])
		p.lump(0, 8.1, 2.9, 0.9, CREAM)
	end)
	stand(1, 0.42, 0.98, elephant)
	stand(2, -0.41, 1.06, robot)
	stand(2, 0.0, 1.13, bear)
	stand(2, 0.42, 1.06, boat)
	stand(3, -0.42, 1, globe)
	stand(3, 0.0, 0.98, function(p)
		books(p, -8, {
			{ 1.7, 8, RED },
			{ 1.3, 9, TEAL },
			{ 2, 7.2, YELLOW },
			{ 1.4, 8.6, BLUE },
			{ 1.8, 9.2, CREAM },
			{ 1.3, 7.6, GREEN },
			{ 1.7, 8.4, RED },
			{ 1.5, 7.8, TEAL },
		}, true)
	end)
	stand(3, 0.42, 1, rocket)
	-- The front of it.
	solid(c, SHELVES, l, l + 0.026, FLOOR, 0.46, z0, z1, WOOD)
	solid(c, SHELVES, r - 0.026, r, FLOOR, 0.46, z0, z1, WOOD)
	for i = 2, 3 do
		solid(c, SHELVES, columns[i] - 0.011, columns[i] + 0.011, FLOOR, 0.45, z0, z0, WOOD)
	end
	for row = 1, 3 do
		solid(c, SHELVES, l, r, ROWS[row] - 0.022, ROWS[row], z0, z0, WOOD)
	end
	solid(c, SHELVES, l - 0.025, r + 0.025, 0.445, 0.49, z0 - 0.02, z1, WOOD)
end

-- ─── The bed ────────────────────────────────────────────────────────────────────────

local QUILT = {
	rgb(0x2F9088),
	rgb(0xE8A94C),
	rgb(0xD5553C),
	rgb(0xF2DCAE),
	rgb(0x3A7CA8),
	rgb(0x86A65A),
	rgb(0xF0C870),
	rgb(0x246C7C),
}

local function patch(column: number, row: number): Color3
	return QUILT[(column * 3 + row * 5 + (column * row) % 3) % #QUILT + 1]
end

local function bed(c: any)
	local z0 = 0.72
	local l, r, top = -0.76, 0.64, 0.07
	for k = 1, 5 do
		level(c, BED, l - 0.02 * k, r + 0.03 * k, FLOOR, 0.71 - 0.032 * k, 1, rgb(0x2A2026), 0.17)
	end
	-- Headboard and footboard.
	local function board(t0: number, t1: number, seen: number, high: number)
		solid(c, BED, t0, t1, FLOOR, high, z0 - 0.03, 1, WOOD)
		flank(c, BED, seen, FLOOR, high, z0 - 0.03, 1, OAK[2])
		flank(c, BED, seen, top, high - 0.03, z0 + 0.02, 0.97, OAK[3])
		flank(c, BED, seen, top, high - 0.045, z0 + 0.035, 0.97, OAK[1])
		local a, e = at(BED, (t0 + t1) / 2, high, z0 - 0.03)
		toy(c, a, e, 1, function(p)
			p.lump(0, 1.4, 1.9, 1.9, WOOD)
		end)
	end
	board(l - 0.06, l, l, 0.33)
	board(r, r + 0.06, r, 0.2)
	-- Under it.
	face(c, BED, l, r, FLOOR, -0.17, z0 + 0.02, rgb(0x12232F))
	for k = 0, 4 do -- a little light creeps in over the boards
		level(c, BED, l, r, FLOOR + 0.001, z0 - 0.02, z0 + 0.16 - 0.03 * k, rgb(0x5A3A2C), 0.14)
	end
	solid(c, BED, l, r, -0.25, -0.13, z0 - 0.01, z0 - 0.01, OAK)
	face(c, BED, l, r, -0.243, -0.236, z0 - 0.01, WOOD[1], 0.5)
	face(c, BED, l, r, -0.262, -0.25, z0 - 0.01, OAK[3])
	do
		local a, e = at(BED, -0.3, -0.302, z0)
		c:Glow(a, e, 6, 3.4, rgb(0x2F7C74), 0.55)
		toy(c, a, e, 1, function(p)
			for _, x in { -1.75, 1.75 } do
				p.dot(x, 0, 1.35, 1.5, rgb(0xE9F7C0))
				p.dot(x + 0.3, -0.1, 0.72, 0.9, rgb(0x14283A))
				p.dot(x + 0.05, 0.4, 0.3, 0.32, rgb(0xFFFFFF))
			end
			p.arc(0, -1.1, 0.8, 0.26, 205, 335, rgb(0x9FD8B0))
		end)
	end
	-- Pillows like snow hills, and one who is asleep already.
	local function pillow(t: number, y: number, rx: number, ry: number, turn: number)
		local a, e = at(BED, t, y, 0.84)
		toy(c, a, e, 1, function(p)
			p.lump(0, 0, rx, ry, CREAM, turn)
		end)
	end
	pillow(-0.61, 0.19, 7.6, 5.2, 16)
	pillow(-0.4, 0.13, 8, 4.6, -6)
	do
		local a, e = at(BED, -0.43, 0.165, 0.8)
		toy(c, a, e, 1, function(p)
			p.limb({ -1.6, 2, -3.2, 4.2, -5.4, 4.4 }, 0.95, 0.85, GREY)
			p.limb({ 0.6, 2.4, 0.4, 5.6, -1.2, 7 }, 0.95, 0.85, GREY)
			p.lump(-0.4, 1.2, 2.9, 2.4, GREY)
			p.arc(-1.7, 1.4, 0.6, 0.26, 195, 345, INK)
			p.arc(0.7, 1.4, 0.6, 0.26, 195, 345, INK)
			p.dot(-0.5, 0.7, 0.36, 0.28, RED[2])
		end)
	end
	pillow(-0.54, 0.085, 6.4, 3.6, 8)
	-- The quilt: hills on the bed, then down over the edge like water, in one place as far as the floor.
	local COLUMNS, FINE = 12, 4
	local wide = r - l - 0.02
	local n = COLUMNS * FINE
	local function hill(u: number): number
		return top
			- 0.01
			+ 0.075 * smooth(0.22, 0.42, u) * (0.75 + 0.35 * sin(u * 11 + 1)) * smooth(1.02, 0.86, u)
	end
	local ridge = {}
	for k = 0, n do
		table.insert(ridge, l + 0.01 + wide * k / n)
		table.insert(ridge, hill(k / n))
		table.insert(ridge, 0.8)
	end
	stroke(c, BED, ridge, 0.7, rgb(0x2A3A48))
	for k = 0, n - 1 do
		local u0, u1 = k / n, (k + 1) / n
		if hill((u0 + u1) / 2) > top then
			local colour = patch(k // FINE, 7):Lerp(LAMP, 0.16)
			local t0, t1 = l + 0.01 + wide * u0, l + 0.01 + wide * u1 + 0.003
			piece(
				c,
				BED,
				{ t0, top - 0.02, 0.8, t1, top - 0.02, 0.8, t1, hill(u1), 0.8, t0, hill(u0), 0.8 },
				colour
			)
		end
	end
	local DROP = top - FLOOR - 0.004
	local function long(u: number): number
		local fall = smooth(0.2, 0.07, abs(u - 0.64))
		return 0.235 + 0.018 * sin(u * 31) + fall * (DROP - 0.235 + 0.2 + 0.02 * sin(u * 40))
	end
	local function spot(u: number, s: number): (number, number, number)
		local out = 0.012 * sin(u * 44) * min(s / 0.2, 1)
		local t = l + 0.01 + wide * u
		if s <= DROP then
			return t, top - s, z0 - 0.045 - out
		end
		return t + (u - 0.64) * (s - DROP) * 1.6, FLOOR + 0.004, z0 - 0.045 - out - (s - DROP)
	end
	local hem = {}
	for k = 0, n do
		local t, y, z = spot(k / n, long(k / n))
		table.insert(hem, t)
		table.insert(hem, y)
		table.insert(hem, z)
	end
	local HEIGHT = 0.078
	for k = 0, n - 1 do
		local u0, u1 = k / n, (k + 1) / n
		local fold = cos((u0 + u1) / 2 * 44)
		local full0, full1 = long(u0), long(u1)
		local full = max(full0, full1)
		for row = 0, ceil(full / HEIGHT) - 1 do
			local s0, s1 = row * HEIGHT, (row + 1) * HEIGHT + 0.002
			local floorwards = s0 >= DROP - 0.02
			local colour = patch(k // FINE, row)
			local shade = if floorwards then 0.1 else 0.1 + 0.16 * s0 / 0.3
			colour = colour
				:Lerp(NIGHT, clamp(shade + 0.13 * -min(fold, 0), 0, 0.5))
				:Lerp(LAMP, 0.2 * max(fold, 0) * (1 - shade))
			local list = {}
			for _, q in
				{ { u0, s0 }, { u1 + 0.002, s0 }, { u1 + 0.002, min(s1, full1) }, { u0, min(s1, full0) } }
			do
				local t, y, z = spot(q[1], q[2])
				table.insert(list, t)
				table.insert(list, y)
				table.insert(list, z)
			end
			if s0 < min(full0, full1) then
				piece(c, BED, list, colour)
			end
		end
	end
	stroke(c, BED, hem, 0.62, rgb(0x33343A))
	-- Seams, and here and there something sewn on.
	for i = 1, COLUMNS - 1 do
		local list = {}
		local u = i / COLUMNS
		for k = 0, 10 do
			local t, y, z = spot(u, long(u) * k / 10)
			table.insert(list, t)
			table.insert(list, y)
			table.insert(list, z)
		end
		stroke(c, BED, list, 0.26, rgb(0x4A3A38), 0.4)
	end
	for row = 1, 7 do
		local list = {}
		for k = 0, n do
			local u = k / n
			if long(u) > row * HEIGHT + 0.004 then
				local t, y, z = spot(u, row * HEIGHT)
				table.insert(list, t)
				table.insert(list, y)
				table.insert(list, z)
			elseif #list > 0 then
				break
			end
		end
		if #list > 3 then
			stroke(c, BED, list, 0.26, rgb(0x4A3A38), 0.4)
		end
	end
	for i = 0, COLUMNS - 1 do
		for row = 0, 2 do
			if (i * 2 + row * 3) % 4 == 0 then
				local u = (i + 0.5) / COLUMNS
				local t, y, z = spot(u, (row + 0.5) * HEIGHT)
				local a, e = at(BED, t, y, z)
				local light = patch(i, row).G > 0.6
				local colour = if light then RED[2] else CREAM[2]
				if (i + row) % 2 == 0 then
					c:Shape(a, e, Brushes.star(5, 1.5, 0.75), colour, 0.9)
				else
					c:Disc(a, e, 1.05, colour, 0.9)
				end
			end
		end
	end
	-- The edge of the mattress catches the light.
	local brim = {}
	for k = 0, n do
		local t, y, z = spot(k / n, 0.004)
		table.insert(brim, t)
		table.insert(brim, y)
		table.insert(brim, z)
	end
	stroke(c, BED, brim, 0.34, rgb(0xF0D9A6))
end

local function picture(c: any)
	-- Over the bed: a balloon over hills.
	local z = 0.985
	plate(c, BED, z, rounded(0.035, 0.135, 0.325, 0.345, 0.012), rgb(0x4A3426))
	plate(c, BED, z, rounded(0.04, 0.14, 0.32, 0.34, 0.01), WOOD[2])
	plate(c, BED, z, rounded(0.045, 0.325, 0.315, 0.335, 0.004), WOOD[1])
	face(c, BED, 0.06, 0.3, 0.16, 0.32, z, rgb(0x8FCBC8))
	plate(
		c,
		BED,
		z,
		{ 0.06, 0.16, 0.3, 0.16, 0.3, 0.2, 0.25, 0.215, 0.19, 0.195, 0.13, 0.22, 0.06, 0.2 },
		GREEN[2]
	)
	plate(c, BED, z, { 0.06, 0.16, 0.24, 0.16, 0.17, 0.18, 0.1, 0.19, 0.06, 0.18 }, GREEN[1])
	local a, e = at(BED, 0.2, 0.262, z)
	c:Disc(a, e, 1.9, RED[2])
	c:Oval(a, e, 0.8, 1.9, YELLOW[2])
	c:Line({ a - 0.7, e - 1.7, a - 0.35, e - 2.7 }, 0.14, OAK[3])
	c:Line({ a + 0.7, e - 1.7, a + 0.35, e - 2.7 }, 0.14, OAK[3])
	c:Oval(a, e - 3, 0.5, 0.4, OAK[2])
end

local function nightlight(c: any)
	solid(c, BED, 0.8, 1.06, FLOOR, -0.03, 0.82, 1, TEAL)
	for _, y in { -0.16, -0.29 } do
		plate(c, BED, 0.82, rounded(0.825, y, 1.035, y + 0.1, 0.01), TEAL[3])
		plate(c, BED, 0.82, rounded(0.83, y + 0.005, 1.03, y + 0.1, 0.01), TEAL[1])
		local a, e = at(BED, 0.93, y + 0.05, 0.82)
		toy(c, a, e, 1, function(p)
			p.lump(0, 0, 0.6, 0.6, YELLOW)
		end, 0.16)
	end
	solid(c, BED, 0.78, 1.08, -0.045, -0.02, 0.8, 1, WOOD)
	local a, e = at(BED, 0.93, -0.02, 0.88)
	c:Glow(a, e + 5, 17, 14, rgb(0xFFB060), 0.6)
	toy(c, a, e, 1, function(p)
		p.poly({ -1.5, 0, 1.5, 0, 1.1, 4.4, -1.1, 4.4 }, rgb(0xFFF1C8))
		p.flat({ 0.4, 0, 1.5, 0, 1.1, 4.4, 0.4, 4.4 }, rgb(0xFFD890))
		p.dot(-0.55, 2, 0.24, 0.32, INK)
		p.dot(0.55, 2, 0.24, 0.32, INK)
		p.arc(0, 1.6, 0.34, 0.16, 200, 340, INK)
		local cap = {}
		for k = 0, 16 do
			local w = rad(180 * k / 16)
			table.insert(cap, 4.3 * cos(w))
			table.insert(cap, 4 + 4.4 * sin(w))
		end
		table.insert(cap, -3.4)
		table.insert(cap, 3.3)
		table.insert(cap, 3.4)
		table.insert(cap, 3.3)
		p.poly(cap, rgb(0xF2603E))
		p.dot(-0.8, 6.2, 2.6, 1.7, rgb(0xFF8A58))
		p.dot(-1.5, 6.5, 0.95, 0.8, rgb(0xFFF3CC))
		p.dot(1.3, 7, 0.7, 0.55, rgb(0xFFF3CC))
		p.dot(2.5, 5, 0.7, 0.7, rgb(0xFFF3CC))
		p.dot(-3, 4.7, 0.6, 0.6, rgb(0xFFF3CC))
		p.dot(0.4, 4.8, 0.6, 0.5, rgb(0xFFF3CC))
	end)
	c:Glow(a, e + 5, 8, 7, LAMP, 0.35)
end

-- ─── Door, chest, drawings, the doll's house ────────────────────────────────────────

local function door(c: any)
	local z = WIDE
	local l, r, top = -0.93, -0.57, 0.4
	face(c, CHEST, l - 0.045, r + 0.045, FLOOR, top + 0.045, z, rgb(0x4A3A34))
	face(c, CHEST, l - 0.04, r + 0.04, FLOOR, top + 0.04, z, OAK[2])
	face(c, CHEST, l - 0.04, r + 0.04, top + 0.03, top + 0.04, z, WOOD[1])
	face(c, CHEST, r + 0.005, r + 0.016, FLOOR, top + 0.03, z, WOOD[1])
	-- The corridor.
	face(c, CHEST, l, r, FLOOR, top, z, rgb(0xFFDF94))
	face(c, CHEST, l, r, FLOOR, -0.2, z, rgb(0xE8A858))
	face(c, CHEST, r - 0.022, r, FLOOR, top, z, rgb(0xFFF3C8))
	-- It opens towards us, its hinges on the left.
	local t1, z1 = r - 0.052, 1.09
	local function leaf(u0: number, u1: number, y0: number, y1: number, colour: Color3)
		local ta, tb = l + (t1 - l) * u0, l + (t1 - l) * u1
		local za, zb = z + (z1 - z) * u0, z + (z1 - z) * u1
		piece(c, CHEST, { ta, y0, za, tb, y0, zb, tb, y1, zb, ta, y1, za }, colour)
	end
	leaf(0, 1, FLOOR + 0.004, top, rgb(0x2C7F86))
	leaf(0.9, 1, FLOOR + 0.004, top, rgb(0x54A8A2))
	for _, q in { { -0.29, -0.08 }, { -0.02, 0.33 } } do
		leaf(0.14, 0.8, q[1], q[2], rgb(0x1C5A66))
		leaf(0.17, 0.8, q[1], q[2] - 0.012, rgb(0x3A9494))
	end
	face(c, CHEST, t1, t1 + 0.016, FLOOR + 0.004, top, z1, rgb(0xFFDC98))
	local a, e = at(CHEST, t1 - 0.035, -0.05, z1)
	toy(c, a, e, 1, function(p)
		p.lump(0, 0, 0.75, 0.75, YELLOW)
	end, 0.18)
	local b, f = at(CHEST, r - 0.05, 0.05, z)
	c:Glow(b, f, 7, 26, rgb(0xFFE9A8), 0.4)
	piece(
		c,
		CHEST,
		{ r - 0.08, FLOOR, 1.13, r, FLOOR, 1.19, -0.2, FLOOR, 0.5, -0.42, FLOOR, 0.52 },
		LAMP,
		0.36
	)
end

local function chest(c: any)
	local l, r, z0 = -0.4, 0.12, 0.9
	local rim0, lid0, lid1 = -0.155, -0.05, 0.062 -- the edge of the box, its lid from and to
	for k = 1, 4 do
		level(c, CHEST, l - 0.015 * k, r + 0.02 * k, FLOOR, z0 - 0.025 * k, 1.2, rgb(0x2A2026), 0.16)
	end
	-- What looks out from under the lid.
	face(c, CHEST, l + 0.006, r - 0.006, rim0 - 0.01, lid0 + 0.01, z0 + 0.02, rgb(0x0F1D2A))
	local a, e = at(CHEST, -0.14, -0.108, z0 + 0.02)
	c:Glow(a, e, 7, 3, rgb(0x2F7C74), 0.5)
	toy(c, a, e, 1, function(p)
		for _, x in { -2.1, 2.1 } do
			p.dot(x, 0, 1.65, 1.75, rgb(0xFFF6D8))
			p.dot(x + 0.45, -0.1, 0.85, 1.1, rgb(0x14283A))
			p.dot(x + 0.15, 0.45, 0.34, 0.34, rgb(0xFFFFFF))
		end
	end)
	solid(c, CHEST, l, r, FLOOR, rim0, z0, z0, BLUE)
	face(c, CHEST, l, r, FLOOR, -0.27, z0, BLUE[3], 0.55)
	face(c, CHEST, r - 0.05, r, FLOOR, rim0 - 0.012, z0, BLUE[3], 0.6)
	face(c, CHEST, l, r, -0.206, -0.202, z0, BLUE[3])
	face(c, CHEST, l, r, -0.209, -0.206, z0, BLUE[1], 0.6)
	local function straps(y0: number, y1: number, z: number)
		for _, t in { l + 0.06, r - 0.1 } do
			face(c, CHEST, t - 0.005, t + 0.045, y0, y1, z, INK, 0.6)
			face(c, CHEST, t, t + 0.04, y0, y1, z, YELLOW[2])
			face(c, CHEST, t, t + 0.014, y0, y1, z, YELLOW[1])
		end
	end
	straps(FLOOR, rim0, z0)
	local s, f = at(CHEST, -0.14, -0.25, z0)
	c:Shape(s, f, Brushes.star(5, 2.8, 1.55), BLUE[3])
	c:Shape(s, f + 0.2, Brushes.star(5, 2.45, 1.3), CREAM[2])
	-- The lid, its front lifted.
	local function lid(grow: number, colour: Color3)
		plate(c, CHEST, z0 - 0.01, {
			l - 0.012 - grow,
			lid0 - grow,
			r + 0.012 + grow,
			lid0 - grow,
			r + 0.012 + grow,
			lid1 - 0.05,
			r - 0.006,
			lid1 - 0.016,
			r - 0.04,
			lid1 + grow,
			l + 0.04,
			lid1 + grow,
			l + 0.006,
			lid1 - 0.016,
			l - 0.012 - grow,
			lid1 - 0.05,
		}, colour)
	end
	lid(0.005, BLUE[3]:Lerp(INK, 0.6))
	lid(0, BLUE[2])
	face(c, CHEST, l - 0.012, r + 0.012, lid0, lid0 + 0.02, z0 - 0.01, BLUE[3], 0.7)
	plate(c, CHEST, z0 - 0.01, rounded(l + 0.045, lid1 - 0.03, r - 0.05, lid1 - 0.008, 0.01), BLUE[1])
	straps(lid0, lid1, z0 - 0.01)
	-- A paw holds it up.
	local q, g = at(CHEST, 0.0, rim0 + 0.012, z0 - 0.01)
	toy(c, q, g, 1, function(p)
		p.lump(0, 0, 1.7, 1.15, GREEN)
		p.line({ -0.5, -0.9, -0.5, -0.1 }, 0.2, GREEN[3])
		p.line({ 0.5, -0.9, 0.5, -0.1 }, 0.2, GREEN[3])
	end, 0.2)
end

-- Drawings: a sheet on the wall, and the pen on it from -1 to 1.
local function drawings(c: any)
	local z = 1.195
	local function sheet(t: number, y: number, w: number, h: number, turn: number, paint: (any, any) -> ())
		local co, si = cos(rad(turn)), sin(rad(turn))
		local function spread(points: { number }, move: number?): { number }
			local list = {}
			for i = 1, #points, 2 do
				local x, v = points[i] * w, points[i + 1] * h
				table.insert(list, t + x * co - v * si + (move or 0))
				table.insert(list, y + x * si + v * co - (move or 0))
				table.insert(list, z)
			end
			return list
		end
		local square = { -1, -1, 1, -1, 1, 1, -1, 1 }
		piece(c, CHEST, spread(square, 0.008), rgb(0x3E3A3A), 0.35)
		piece(c, CHEST, spread(square), rgb(0xFFF3D4))
		paint(function(points: { number }, colour: Color3, width: number?)
			stroke(c, CHEST, spread(points), width or 0.5, colour)
		end, function(points: { number }, colour: Color3)
			piece(c, CHEST, spread(points), colour)
		end)
		local a, e = at(CHEST, spread({ 0, 0.86 })[1], spread({ 0, 0.86 })[2], z)
		c:Disc(a, e, 0.55, RED[3])
		c:Disc(a - 0.08, e + 0.1, 0.42, RED[2])
	end
	local function ring(x: number, y: number, rx: number, ry: number): { number }
		local list = {}
		for k = 0, 14 do
			table.insert(list, x + rx * cos(k / 14 * 2 * pi))
			table.insert(list, y + ry * sin(k / 14 * 2 * pi))
		end
		return list
	end
	sheet(-0.36, 0.2, 0.085, 0.07, 5, function(line, fill) -- a house and the sun
		fill({ -0.6, -0.7, 0.2, -0.7, 0.2, 0, -0.6, 0 }, rgb(0xF0B048))
		line({ -0.8, 0, -0.2, 0.6, 0.4, 0, -0.8, 0 }, rgb(0xD5483A))
		fill(ring(0.65, 0.45, 0.2, 0.24), rgb(0xF6BE45))
		line({ -0.9, -0.75, 0.9, -0.72 }, rgb(0x5C9A4E))
	end)
	sheet(-0.13, 0.215, 0.08, 0.085, -4, function(line, fill) -- somebody under a bed
		fill({ -0.8, -0.65, 0.8, -0.65, 0.8, 0.45, 0.4, 0.6, -0.5, 0.55, -0.8, 0.3 }, rgb(0x2A4A66))
		for _, x in { -0.34, 0.34 } do
			fill(ring(x, 0.08, 0.24, 0.26), rgb(0xEAF6C0))
			fill(ring(x + 0.06, 0.05, 0.1, 0.13), INK)
		end
		line({ -0.2, -0.36, 0, -0.44, 0.2, -0.36 }, rgb(0xEAF6C0), 0.34)
	end)
	sheet(0.1, 0.195, 0.09, 0.068, 7, function(line) -- a rainbow
		for k, hex in { 0xD5483A, 0xF0B048, 0x5C9A4E, 0x3C82BC } do
			local r, list = 0.95 - k * 0.15, {}
			for i = 0, 10 do
				table.insert(list, r * cos(rad(18 * i)))
				table.insert(list, -0.6 + r * 1.2 * sin(rad(18 * i)))
			end
			line(list, rgb(hex), 0.62)
		end
	end)
	sheet(0.32, 0.225, 0.066, 0.08, -7, function(line) -- the cat
		line(ring(0, -0.42, 0.45, 0.4), rgb(0x2C7F86))
		line(ring(0, 0.12, 0.36, 0.26), rgb(0x2C7F86))
		line({ -0.34, 0.2, -0.32, 0.6, -0.08, 0.38 }, rgb(0x2C7F86))
		line({ 0.34, 0.2, 0.32, 0.6, 0.08, 0.38 }, rgb(0x2C7F86))
		line({ 0.42, -0.5, 0.8, -0.3, 0.7, 0.1 }, rgb(0x2C7F86))
	end)
end

local function dollhouse(c: any)
	local z0, l, r, mid = 0.95, 0.34, 0.84, 0.59
	local eave, ridge = 0.075, 0.25
	level(c, CHEST, l - 0.08, r + 0.05, FLOOR, 0.86, 1.2, rgb(0x2A2026), 0.45)
	flank(c, CHEST, l, FLOOR, eave, z0, 1.2, rgb(0xC49A66))
	stroke(c, CHEST, { l, FLOOR, z0, l, FLOOR, 1.2, l, eave, 1.2 }, 0.36, INK)
	piece(
		c,
		CHEST,
		{ l - 0.03, eave - 0.03, z0, mid, ridge, z0, mid, ridge, 1.15, l - 0.03, eave - 0.03, 1.15 },
		RED[3]
	)
	face(c, CHEST, l - 0.006, r + 0.006, FLOOR, eave, z0, INK)
	face(c, CHEST, l, r, FLOOR, eave, z0, CREAM[2])
	face(c, CHEST, l, l + 0.05, FLOOR, eave, z0, CREAM[1])
	-- Chimney, roof.
	face(c, CHEST, 0.735, 0.79, 0.12, 0.25, z0, INK)
	face(c, CHEST, 0.74, 0.785, 0.12, 0.245, z0, OAK[2])
	plate(c, CHEST, z0 - 0.01, { l - 0.05, eave - 0.03, r + 0.05, eave - 0.03, mid, ridge + 0.02 }, INK)
	plate(
		c,
		CHEST,
		z0 - 0.01,
		{ l - 0.038, eave - 0.024, r + 0.038, eave - 0.024, mid, ridge + 0.01 },
		RED[2]
	)
	plate(
		c,
		CHEST,
		z0 - 0.01,
		{ l + 0.035, eave - 0.002, r - 0.035, eave - 0.002, mid, ridge - 0.03 },
		rgb(0xF7E3BA)
	)
	face(c, CHEST, l, r, -0.135, -0.12, z0, TEAL[2])
	-- Windows with light in them.
	local function pane(t0: number, t1: number, y0: number, y1: number)
		local a, e = at(CHEST, (t0 + t1) / 2, (y0 + y1) / 2, z0)
		c:Glow(a, e, 6, 6, HONEY, 0.5)
		face(c, CHEST, t0 - 0.013, t1 + 0.013, y0 - 0.013, y1 + 0.013, z0, TEAL[3])
		face(c, CHEST, t0 - 0.01, t1 + 0.01, y0 - 0.01, y1 + 0.01, z0, TEAL[2])
		face(c, CHEST, t0, t1, y0, y1, z0, rgb(0xFFDF8C))
		face(c, CHEST, t0, t1, y0, y0 + (y1 - y0) * 0.4, z0, rgb(0xFFF0B8))
	end
	local function cross(t0: number, t1: number, y0: number, y1: number)
		local m, h = (t0 + t1) / 2, (y0 + y1) / 2
		face(c, CHEST, m - 0.004, m + 0.004, y0, y1, z0, TEAL[2])
		face(c, CHEST, t0, t1, h - 0.004, h + 0.004, z0, TEAL[2])
	end
	pane(0.41, 0.56, -0.09, 0.03)
	pane(0.67, 0.8, -0.08, 0.02)
	cross(0.67, 0.8, -0.08, 0.02)
	pane(0.67, 0.8, -0.28, -0.18)
	cross(0.67, 0.8, -0.28, -0.18)
	do
		local a, e = at(CHEST, mid, 0.125, z0 - 0.01)
		c:Disc(a, e, 2.3, TEAL[2])
		c:Disc(a, e, 1.8, rgb(0xFFE79C))
		c:Line({ a - 1.8, e, a + 1.8, e }, 0.3, TEAL[2])
		c:Line({ a, e - 1.8, a, e + 1.8 }, 0.3, TEAL[2])
	end
	-- The door, and who lives here: its tail does not go in any more.
	face(c, CHEST, 0.44, 0.54, FLOOR, -0.16, z0, TEAL[3])
	face(c, CHEST, 0.45, 0.53, FLOOR, -0.17, z0, rgb(0x3A2C2A))
	local a, e = at(CHEST, 0.49, FLOOR, z0 - 0.03)
	toy(c, a, e, 1, function(p)
		p.limb({ 0.2, 3.2, -0.6, 1.4, -3, 0.2, -5.6, 0, -7.6, 1 }, 2, 0.5, GREEN)
		for _, q in { { -1.6, 2.7 }, { -3.6, 1.7 }, { -5.4, 1.2 } } do
			p.poly({ q[1] - 0.8, q[2] - 0.5, q[1] + 0.8, q[2] - 0.2, q[1] + 0.1, q[2] + 1.1 }, YELLOW[2])
		end
	end)
	local b, f = at(CHEST, 0.485, -0.07, z0 - 0.02)
	toy(c, b, f, 1, function(p)
		p.lump(0, 2, 2.9, 2.5, GREEN)
		p.lump(-1.8, 0.7, 2.7, 1.6, GREEN)
		p.dot(-3.5, 1.2, 0.2, 0.22, GREEN[3])
		p.dot(-2.6, 1.4, 0.2, 0.22, GREEN[3])
		p.arc(-1.7, 1.1, 1.5, 0.22, 215, 330, GREEN[3])
		p.dot(0, 3, 0.95, 1.05, rgb(0xFFF6D8))
		p.dot(-0.25, 2.95, 0.5, 0.65, INK)
		p.dot(-0.4, 3.25, 0.2, 0.2, rgb(0xFFFFFF))
	end)
end

-- ─── On the floor ───────────────────────────────────────────────────────────────────

local function star5(): { number }
	return Brushes.star(5, 0.95, 0.48)
end

-- A block, seen a little from above.
local function block(p: any, x: number, y: number, s: number, of: Tones, sign: number)
	local d = s * 0.3
	p.poly(
		{ x, y, x + s, y, x + s, y + s, x + s - d * 0.4, y + s + d, x + d * 0.4, y + s + d, x, y + s },
		of[1]
	)
	p.flat({ x, y, x + s, y, x + s, y + s, x, y + s }, of[2])
	p.flat({ x + s * 0.84, y, x + s, y, x + s, y + s, x + s * 0.84, y + s }, of[3])
	p.line({ x, y + s, x + s, y + s }, 0.14, of[3], 0.6)
	local mx, my = x + s * 0.44, y + s * 0.48
	if sign == 1 then
		p.dot(mx, my, s * 0.24, s * 0.24, CREAM[1])
	elseif sign == 2 then
		local points = {}
		for i, v in star5() do
			points[i] = v * s * 0.32 + (if i % 2 == 1 then mx else my)
		end
		p.flat(points, CREAM[1])
	else
		p.flat({ mx - s * 0.24, my - s * 0.2, mx + s * 0.24, my - s * 0.2, mx, my + s * 0.24 }, CREAM[1])
	end
end

local function blocks(c: any)
	local a, e = at(SHELVES, 0.74, FLOOR, 0.86)
	under(c, a + 0.5, e, 6, 1.5)
	toy(c, a, e, 1, function(p)
		block(p, -4.4, 0, 3.9, YELLOW, 2)
		block(p, 0.1, -0.2, 3.9, TEAL, 1)
		block(p, -2.6, 4.9, 3.9, RED, 3)
		block(p, -2, 9.8, 3.7, BLUE, 2)
	end)
end

local function crayon(c: any, az: number, el: number, turn: number, of: Tones, long: number)
	c:Shape(az + 0.4, el - 0.8, rounded(-long, -0.8, long, 0.8, 0.6), rgb(0x2A2026), 0.4, turn)
	local co, si = cos(rad(turn)), sin(rad(turn))
	toy(c, az, el, 1, function(p)
		local function turned(points: { number }): { number }
			local list = {}
			for i = 1, #points, 2 do
				table.insert(list, points[i] * co - points[i + 1] * si)
				table.insert(list, points[i] * si + points[i + 1] * co)
			end
			return list
		end
		p.poly(
			turned({ -long, -0.85, long, -0.85, long + 1.7, -0.25, long + 1.7, 0.25, long, 0.85, -long, 0.85 }),
			of[2]
		)
		p.flat(turned({ -long, 0.25, long, 0.25, long + 1.6, 0.1, long, 0.85, -long, 0.85 }), of[1])
		p.flat(turned({ -long, -0.85, long, -0.85, long, -0.45, -long, -0.45 }), of[3])
		for _, x in { -long + 0.7, long - 0.9 } do
			p.flat(turned({ x, -0.85, x + 0.4, -0.85, x + 0.4, 0.85, x, 0.85 }), INK, 0.5)
		end
	end, 0.2)
end

local function sock(c: any, az: number, el: number, size: number)
	c:Oval(az + 0.5, el - 1, 5.6 * size, 2.6 * size, rgb(0x2A2026), 0.5, 0.7)
	toy(c, az, el, size, function(p)
		stocking(p, {
			{ -3.9, 3.2 },
			{ -2.5, 2.3 },
			{ -1.1, 1.3 },
			{ 0.2, 0.2 },
			{ 1.7, -0.5 },
			{ 3.2, -0.7 },
			{ 4.4, -0.6 },
		})
	end)
end

-- Ramps one above the other, and marbles on their way.
local function marbles(c: any)
	local a, e = at(WINDOW, -0.21, FLOOR, 0.72)
	under(c, a, e, 9, 1.8)
	toy(c, a, e, 0.95, function(p)
		for _, x in { -5.6, 5.2 } do
			p.box(x - 0.55, 0, x + 0.55, 14.4, 0.4, OAK)
		end
		local rows = { { -5.4, 12.8, 4.2, 10.6 }, { 5.2, 9, -4.4, 6.8 }, { -5.4, 5.2, 4.6, 2.8 } }
		for i, q in rows do
			local of = ({ RED, TEAL, YELLOW })[i]
			p.poly({ q[1], q[2], q[3], q[4], q[3], q[4] - 1.1, q[1], q[2] - 1.1 }, of[2])
			p.flat({ q[1], q[2], q[3], q[4], q[3], q[4] - 0.4, q[1], q[2] - 0.4 }, of[1])
		end
		p.poly({ -7.6, 16.4, -3.6, 16.4, -5, 14, -6.2, 14 }, BLUE[2])
		p.flat({ -7.6, 16.4, -5.6, 16.4, -5.7, 14, -6.2, 14 }, BLUE[1])
		p.lump(1.6, 12, 0.72, 0.72, GREEN)
		p.lump(-1.4, 8.3, 0.72, 0.72, RED)
		p.lump(2.8, 4, 0.72, 0.72, BLUE)
		p.box(4.2, 0, 8.6, 1.8, 0.5, OAK)
		p.lump(5.6, 2, 0.66, 0.66, YELLOW)
		p.lump(7.1, 2, 0.66, 0.66, TEAL)
	end)
end

local function ball(c: any, az: number, el: number, r: number)
	c:Oval(az + 0.6, el - r * 0.8, r * 1.35, r * 0.6, rgb(0x2A2026), 0.5, 0.7)
	toy(c, az, el, r, function(p)
		p.lump(0, 0, 1, 1, RED)
		p.dot(0, 0.02, 0.36, 0.98, CREAM[2], 24)
		p.dot(-0.42, 0.52, 0.2, 0.13, rgb(0xFFF3CC), 35)
	end)
end

-- ─── The rug ────────────────────────────────────────────────────────────────────────

local TURF, TURF2, ROAD = rgb(0x3F7468), rgb(0x356459), rgb(0x59696E)

local function rug(c: any)
	local R = -FLOOR / math.tan(rad(45.5)) -- how far it reaches on the floor
	local function ring(share: number, wave: number?): (number) -> number
		return function(az)
			local a = rad(az)
			local w = wave or 0
			return deg(math.atan(FLOOR / (R * share * (1 + w * sin(a * 3 + 1) + w * 0.6 * sin(a * 2)))))
		end
	end
	local function disc(share: number, colour: Color3, wave: number?, alpha: number?)
		c:Ridge({ top = ring(share, wave), low = -90, colour = colour, alpha = alpha })
	end
	for k = 1, 3 do
		disc(1.1 - k * 0.022, rgb(0x241E26), 0, 0.2)
	end
	for k = 0, 71 do -- fringe
		local a = rad(k * 5)
		local x, z = sin(a), cos(a)
		stroke(c, WINDOW, { x * R, FLOOR, z * R, x * R * 1.045, FLOOR, z * R * 1.045 }, 0.5, rgb(0xB49A72))
	end
	disc(1, rgb(0xA8674A))
	disc(0.965, rgb(0xB99A66))
	disc(0.94, TURF)
	disc(0.8, ROAD, 0.03)
	disc(0.66, TURF2, 0.03)
	-- Its flat things: angle, distance as share of R, outline with "up" away from the middle.
	local function printed(
		turn: number,
		far: number,
		points: { number },
		size: number,
		colour: Color3,
		alpha: number?
	)
		local s, k = sin(rad(turn)), cos(rad(turn))
		local list = {}
		for i = 1, #points, 2 do
			local x, y = points[i] * size, far + points[i + 1] * size
			table.insert(list, (x * k + y * s) * R)
			table.insert(list, FLOOR)
			table.insert(list, (-x * s + y * k) * R)
		end
		piece(c, WINDOW, list, colour, alpha)
	end
	-- Lanes to the middle, a little bent.
	for _, turn in { 20, 128, 236 } do
		local left, right, middle = {}, {}, {}
		for k = 0, 10 do
			local share = 0.12 + 0.58 * k / 10
			local a = rad(turn + 26 * sin(k / 10 * pi))
			local x, z = sin(a) * share * R, cos(a) * share * R
			local ox, oz = cos(a) * 0.066 * R, -sin(a) * 0.066 * R
			table.insert(left, { x - ox, z - oz })
			table.insert(right, 1, { x + ox, z + oz })
			table.insert(middle, { x, z })
		end
		local list = {}
		for _, side in { left, right } do
			for _, q in side do
				table.insert(list, q[1])
				table.insert(list, FLOOR)
				table.insert(list, q[2])
			end
		end
		piece(c, WINDOW, list, ROAD)
		for k = 3, 10, 2 do
			local p, q = middle[k], middle[k + 1]
			if q then
				stroke(c, WINDOW, { p[1], FLOOR, p[2], q[1], FLOOR, q[2] }, 0.5, rgb(0xA9A588))
			end
		end
	end
	local line = ring(0.73, 0.03)
	for k = 0, 29 do
		local a = k * 12
		c:Line({ a, line(a), a + 5, line(a + 5) }, 0.5, rgb(0xA9A588))
	end
	disc(0.22, ROAD)
	disc(0.12, TURF, 0)
	disc(0.075, rgb(0x5C8E72), 0)
	-- The pond.
	local pond = {}
	for k = 0, 17 do
		local a = rad(k * 20)
		table.insert(pond, 1.25 * cos(a) * (1 + 0.12 * sin(a * 2)))
		table.insert(pond, 0.75 * sin(a))
	end
	printed(182, 0.45, pond, 0.115, rgb(0x6D8C6C))
	printed(182, 0.45, pond, 0.098, rgb(0x3C7F94))
	printed(180, 0.46, { -0.5, 0, 0.3, 0.05, 0.3, 0.2, -0.5, 0.15 }, 0.1, rgb(0x5CA0AC))
	-- Houses and trees.
	local function home(turn: number, far: number, size: number, roof: number)
		printed(turn, far, { -0.8, -0.8, 0.8, -0.8, 0.8, 0.3, -0.8, 0.3 }, size, rgb(0xB3A17C))
		printed(turn, far, { -1.1, 0.2, 1.1, 0.2, 0.5, 1.1, -0.5, 1.1 }, size, rgb(roof))
		printed(turn, far, { -0.25, -0.8, 0.25, -0.8, 0.25, -0.1, -0.25, -0.1 }, size, rgb(0x5C5148))
	end
	home(62, 0.43, 0.07, 0x9C5444)
	home(88, 0.5, 0.06, 0x3F6E86)
	home(100, 0.3, 0.055, 0xA88446)
	home(290, 0.46, 0.07, 0x3F6E86)
	home(316, 0.36, 0.06, 0x9C5444)
	home(336, 0.52, 0.055, 0xA88446)
	for _, q in
		{
			{ 24, 0.52 },
			{ 76, 0.3 },
			{ 112, 0.54 },
			{ 172, 0.6 },
			{ 206, 0.58 },
			{ 200, 0.3 },
			{ 272, 0.56 },
			{ 300, 0.26 },
			{ 312, 0.55 },
			{ 354, 0.36 },
			{ 0, 0.55 },
		}
	do
		local a, e = at(WINDOW, sin(rad(q[1])) * q[2] * R, FLOOR, cos(rad(q[1])) * q[2] * R)
		c:Disc(a, e, 1.9, rgb(0x2B5650))
		c:Disc(a, e, 1.5, rgb(0x57906A))
	end
	for k = 0, 17 do
		local a, e = at(WINDOW, sin(rad(k * 20 + 6)) * 0.875 * R, FLOOR, cos(rad(k * 20 + 6)) * 0.875 * R)
		if k % 3 == 0 then
			home(k * 20 + 6, 0.87, 0.042, ({ 0x9C5444, 0xA88446, 0x3F6E86 })[k // 3 % 3 + 1])
		else
			c:Disc(a, e, 1.1, rgb(0x57906A))
		end
	end
	c:Field(-90, -44, 2, function(_, el)
		return 0.12, 0.17, 0.22, 0.28 * smooth(-44, -74, el)
	end)
end

-- ─── In the air ─────────────────────────────────────────────────────────────────────

-- The string of lights: from nail to nail around the room, { base, t, y, z }.
local NAILS = {
	{ WINDOW, -1.19, 0.44, 0.99 },
	{ WINDOW, -0.65, 0.47, 0.94 },
	{ WINDOW, -0.22, 0.45, 0.94 },
	{ WINDOW, 0.22, 0.45, 0.94 },
	{ WINDOW, 0.65, 0.47, 0.94 },
	{ WINDOW, 1.19, 0.44, 0.99 },
	{ SHELVES, -0.65, 0.47, 0.98 },
	{ SHELVES, -0.22, 0.46, 0.98 },
	{ SHELVES, 0.22, 0.46, 0.98 },
	{ SHELVES, 0.65, 0.47, 0.98 },
	{ BED, -1.19, 0.44, 0.99 },
	{ BED, -0.72, 0.43, 0.99 },
	{ BED, -0.24, 0.44, 0.99 },
	{ BED, 0.24, 0.43, 0.99 },
	{ BED, 0.72, 0.44, 0.99 },
	{ BED, 1.19, 0.44, 0.99 },
	{ CHEST, -0.5, 0.5, 1.19 },
	{ CHEST, 0, 0.49, 1.19 },
	{ CHEST, 0.5, 0.5, 1.19 },
}

local function lights(c: any)
	local bulbs = {}
	for i, n in NAILS do
		local m = NAILS[i % #NAILS + 1]
		-- Both in the window's frame.
		local function world(q: any): (number, number, number)
			local a = rad(q[1] - WINDOW)
			return q[2] * cos(a) + q[4] * sin(a), q[3], -q[2] * sin(a) + q[4] * cos(a)
		end
		local x0, y0, z0 = world(n)
		local x1, y1, z1 = world(m)
		local long = sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local list = {}
		for k = 0, 12 do
			local u = k / 12
			table.insert(list, x0 + (x1 - x0) * u)
			table.insert(list, y0 + (y1 - y0) * u - 0.52 * long * u * (1 - u) * 0.6)
			table.insert(list, z0 + (z1 - z0) * u)
		end
		stroke(c, WINDOW, list, 0.32, rgb(0x16303E))
		local count = max(3, floor(long / 0.1 + 0.5))
		for k = 0, count - 1 do
			local u = (k + 0.5) / count
			table.insert(bulbs, {
				x0 + (x1 - x0) * u,
				y0 + (y1 - y0) * u - 0.52 * long * u * (1 - u) * 0.6 - 0.012,
				z0 + (z1 - z0) * u,
			})
		end
	end
	local TINTS = { rgb(0xFFCE74), rgb(0xFFB45C), rgb(0xFFDE92), rgb(0xBFE0A0) }
	for i, b in bulbs do
		local a, e = at(WINDOW, b[1], b[2], b[3])
		local tint = TINTS[i % 4 + 1]
		c:Glow(a, e, 4.2, 4.2, tint, 0.42)
		c:Oval(a, e, 0.62, 0.8, tint)
		c:Oval(a - 0.08, e + 0.1, 0.34, 0.45, rgb(0xFFF2C6))
	end
end

local function mobile(c: any)
	local a, e = at(BED, 0.8, ROOF, 0.74)
	local PAPER = tones(0xA8CFC6, 0.3, 0.4)
	local WARM = tones(0xE6BF80, 0.3, 0.4)
	c:Line({ a, e, a, e - 3 }, 0.24, rgb(0x8FB8B4), 0.8)
	toy(c, a, e - 3, 1.15, function(p)
		p.limb({ -5.6, -0.5, 0, 0.3, 5.6, -0.5 }, 0.26, 0.26, OAK)
		for _, q in { { -5.4, -2.4 }, { 0, -3.4 }, { 5.4, -1.8 } } do
			p.line({ q[1], -0.4, q[1], q[2] }, 0.2, PAPER[1], 0.8)
		end
		-- A cloud, a paper bird with wide wings, a moon.
		p.lump(-6.5, -3.6, 1.1, 0.9, PAPER)
		p.lump(-4.3, -3.6, 1.2, 0.95, PAPER)
		p.lump(-5.4, -3.1, 1.4, 1.3, PAPER)
		p.poly({ -0.3, -4.4, 1.2, -4, 3.3, -2.2, 2.4, -5, 0.4, -5.6 }, WARM[3])
		p.poly({ 0.4, -4.3, -0.5, -4, -3, -2.6, -2, -5.2, 0, -5.7 }, WARM[1])
		p.lump(0, -5, 1.6, 0.75, WARM)
		p.poly({ -1.4, -4.8, -2.5, -5.2, -1.4, -5.4 }, RED[2])
		p.dot(-0.9, -4.8, 0.2, 0.2, INK)
		local moon = crescent(1.8)
		for i = 1, #moon, 2 do
			moon[i] += 5.4
			moon[i + 1] -= 3.4
		end
		p.poly(moon, rgb(0xF4DE9C))
	end, 0.16, rgb(0x123A50))
end

return {
	Turn = 0,

	Paint = function(c: any, _look: any, rng: any)
		walls(c)
		boards(c, rng)

		-- ─── What stands at the walls ───────────────────────────────────────────
		kite(c)
		window(c)
		mouse(c)
		shelves(c)
		picture(c)
		drawings(c)
		door(c)
		dollhouse(c)
		chest(c)
		bed(c)
		nightlight(c)
		lamp(c)
		horse(c)

		-- The evening comes from above.
		c:Field(12, 40, 1.4, function(_, el)
			return 0.05, 0.22, 0.33, 0.5 * smooth(13, 38, el)
		end)
		ceiling(c)
		mobile(c)
		lights(c)

		-- ─── What lies on the floor ─────────────────────────────────────────────
		blocks(c)
		marbles(c)
		ball(c, 78, -29, 2.6)
		crayon(c, 238, -35, 18, RED, 4)
		crayon(c, 250, -37.5, -28, TEAL, 3.6)
		crayon(c, 244, -41, 6, YELLOW, 3.8)
		sock(c, 18, -34, 1)
		rug(c)
	end,
}
