--!native
-- Block Meadow: the first hour of the day in a land that is counted out in cubes. Lilac above, over rose to butter at the horizon, a
-- square sun low over a lake, and long light on everything that looks up.
--
-- Where what stands (azimuth): 30 the sun over the lake, 75 two bees with a cube of honey, 84 the viaduct, 111 the round sheep and all
-- who stare at him, 150 the mountain and its fall, 190 the maze, behind it the square rainbow, 236 the tower that is not finished, 263
-- the cows and the fields, 284 the windmill, 310 the village, 329 the hen, 349 the great tree with the house in it. Above: clouds in
-- three layers, a balloon that carries a house (104, 25), birds (171, 48), the moon (222, 51), a kite (326, 37). Below: a river with
-- corners, fields, small houses, low clouds and their shadows.
-- Whoever looks twice: one sheep is round, and all the others have noticed; the moles have ordered a ball for a square hole; the hen
-- does not know what to say about her egg.
--
-- How: nothing here is drawn flat. The land is a net of columns (H: how high), everything on it is boxes, and all of it is seen from
-- the player's place, so a straight edge is straight in every direction one looks. A unit is one cube of land. u points at the sun, v to
-- the right of it, y up; the player floats at 0, the meadow lies DOWN below. Far things first, near ones over them.

local sin, cos, rad, deg, abs, sqrt, floor, ceil, clamp, max, min, atan2, noise =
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
	math.atan2,
	math.noise

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local INK = rgb(0x3A2A56)
local INK2 = rgb(0x6A4C86)
local WHITE = rgb(0xFFFFFF)
local WOOL, WOOL2 = rgb(0xFFF6E6), rgb(0xF7E4DA)
local SKIN = rgb(0xFFCFAE)
local ROSE, RED = rgb(0xFF9DB6), rgb(0xF0605E)
local WHEAT, HONEY = rgb(0xFFC93F), rgb(0xFFA928)
local WOOD, PLANK, BARK = rgb(0xCB8B55), rgb(0xEBBB7E), rgb(0x9C6349)
local EARTH, CLAY = rgb(0xC98A58), rgb(0xDDA873)
local STONE, STONE2 = rgb(0xDAC5E9), rgb(0xCAB6E4)
local SNOW = rgb(0xFFF5F0)
local WATER, FOAM, FALL = rgb(0x7DB6F4), rgb(0xF6FDFF), rgb(0xA4DDFB)
local WALL = rgb(0xFFEFD2)
local GLASS = rgb(0xFFE17A)
local GRASS = { rgb(0x93D856), rgb(0x84CF55), rgb(0xA6DF62), rgb(0x79CB62) }
local LEAF, LEAF2, PINE = rgb(0x63BC55), rgb(0x4BAA62), rgb(0x3F9A74)
local BLOSSOM, BLOSSOM2 = rgb(0xFFB3CB), rgb(0xFF93B8)
local LILAC = rgb(0xAE90EE)
local SAND = rgb(0xF5DDA2)

local SUN = 30 -- azimuth, and of the axis u too
local DOWN = -12
local SLOPE = 0.42 -- how fast a shadow sinks on its way
local REACH = 56 -- cubes from the player to the edge of the land

local function smooth(from: number, to: number, x: number): number
	local t = clamp((x - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

-- The same number for the same place, 0 to 1.
local function luck(a: number, b: number, d: number?): number
	local v = sin(a * 12.9898 + b * 78.233 + (d or 0) * 37.719) * 43758.5453
	return v - floor(v)
end

local function place(az: number, far: number): (number, number)
	return far * cos(rad(az - SUN)), far * sin(rad(az - SUN))
end

-- ─── The air ────────────────────────────────────────────────────────────────────────

local AIR = {
	{ -90, rgb(0x6FBE5A) },
	{ -12, rgb(0x8CCB72) },
	{ -4, rgb(0xE9E9A8) },
	{ 1, rgb(0xFFF0B0) },
	{ 6, rgb(0xFFE6B0) },
	{ 12, rgb(0xFFD0B4) },
	{ 19, rgb(0xF9B4C4) },
	{ 27, rgb(0xDDA2DA) },
	{ 37, rgb(0xB48EE6) },
	{ 50, rgb(0x9781E7) },
	{ 68, rgb(0x8874E4) },
	{ 90, rgb(0x806CE0) },
}

local function air(c: any)
	-- Between the colours a curve without corners, or every one of them makes a band.
	local stops = {}
	local n = #AIR
	for el = -90, 90, 1.5 do
		local i = 1
		while i < n - 1 and el > AIR[i + 1][1] do
			i += 1
		end
		local p0, p1, p2, p3 = AIR[max(i - 1, 1)], AIR[i], AIR[i + 1], AIR[min(i + 2, n)]
		local long = (p2[1] :: any) - (p1[1] :: any)
		local t = (el - (p1[1] :: any)) / long
		local t2, t3 = t * t, t * t * t
		local out = {}
		for k, name in { "R", "G", "B" } do
			local a, b = (p1[2] :: any)[name], (p2[2] :: any)[name]
			local m1 = (b - (p0[2] :: any)[name]) / ((p2[1] :: any) - (p0[1] :: any)) * long
			local m2 = ((p3[2] :: any)[name] - a) / ((p3[1] :: any) - (p1[1] :: any)) * long
			out[k] = clamp(
				(2 * t3 - 3 * t2 + 1) * a + (t3 - 2 * t2 + t) * m1 + (3 * t2 - 2 * t3) * b + (t3 - t2) * m2,
				0,
				1
			)
		end
		table.insert(stops, { el, Color3.new(out[1], out[2], out[3]) })
	end
	c:Sweep(stops)
	-- Warmer where the sun is, cooler behind the player.
	c:Field(-4, 64, 3, function(az, el)
		local g = cos(rad(az - SUN))
		local a = smooth(64, 6, el)
		if g > 0 then
			return 1, 0.86, 0.62, 0.42 * g * g * a
		end
		return 0.8, 0.62, 0.95, 0.24 * g * g * a * smooth(-4, 14, el)
	end)
end

-- ─── Light ──────────────────────────────────────────────────────────────────────────

-- k: 1 what looks up, less what looks away from the sun. The shade is lilac.
local function lit(colour: Color3, k: number): (number, number, number)
	local r, g, b = colour.R, colour.G, colour.B
	if k >= 1 then
		local t = min(k - 1, 1)
		return r + (1 - r) * t, g + (0.97 - g) * t, b + (0.74 - b) * t
	end
	local t = 1 - k
	return r * (1 - t * 0.86) + t * 0.12, g * (1 - t * 1.08) + t * 0.1, b * (1 - t * 0.74) + t * 0.24
end

-- A place the sun does not reach: cooler, never brown.
local function cool(colour: Color3): Color3
	return Color3.new(colour.R * 0.77, colour.G * 0.78, min(colour.B * 0.92 + 0.11, 1))
end

-- What the air makes of it: butter towards the sun, lilac away from it.
local HAZE = {}
for az = 0, 359 do
	local g = ((cos(rad(az - SUN)) + 1) / 2) ^ 1.4
	HAZE[az] = rgb(0xDCC8F2):Lerp(rgb(0xFFE6B6), g)
end

local function seen(colour: Color3, k: number, far: number, az: number): Color3
	local r, g, b = lit(colour, k)
	local h = 0.74 * (1 - math.exp(-max(far - 19, 0) / 50))
	local z = HAZE[floor(az) % 360]
	return Color3.new(
		clamp(r + (z.R - r) * h, 0, 1),
		clamp(g + (z.G - g) * h, 0, 1),
		clamp(b + (z.B - b) * h, 0, 1)
	)
end

-- How bright a wall is that looks to an azimuth.
local function wall(az: number): number
	return 0.76 + 0.18 * cos(rad(az - SUN))
end

-- ─── From cubes to the canvas ───────────────────────────────────────────────────────

local function look(u: number, y: number, v: number): (number, number)
	return SUN + deg(atan2(v, u)), deg(atan2(y, sqrt(u * u + v * v)))
end

-- Any flat outline in space: { u, y, v, u, y, v ... }. grow: degrees it gets larger all around.
local function sheet(c: any, p: { number }, colour: Color3, alpha: number?, grow: number?)
	local list = {}
	local n = #p
	local first, last = 0, 0
	for i = 1, n, 3 do
		local j = if i + 3 > n then 1 else i + 3
		local az, el = look(p[i], p[i + 1], p[i + 2])
		-- Near straight up and down an edge is a bow on the canvas.
		local parts = if abs(el) > 52 then 5 else 1
		for k = 0, parts - 1 do
			if k > 0 then
				local t = k / parts
				az, el = look(
					p[i] + (p[j] - p[i]) * t,
					p[i + 1] + (p[j + 1] - p[i + 1]) * t,
					p[i + 2] + (p[j + 2] - p[i + 2]) * t
				)
			end
			if #list > 0 then
				az = last + (az - last + 180) % 360 - 180
			else
				first = az
			end
			last = az
			table.insert(list, az)
			table.insert(list, el)
		end
	end
	-- Once around the player: the pole lies in it.
	local back = last + (first - last + 180) % 360 - 180
	if abs(back - first) > 180 then
		local pole = if list[2] > 0 then 90 else -90
		for _, value in { back, list[2], back, pole, first, pole } do
			table.insert(list, value)
		end
	elseif grow then
		local mx, my, count = 0, 0, #list / 2
		for i = 1, #list, 2 do
			mx += list[i] / count
			my += list[i + 1] / count
		end
		for i = 1, #list, 2 do
			local shrink = max(cos(rad(list[i + 1])), 0.1)
			local dx, dy = (list[i] - mx) * shrink, list[i + 1] - my
			local long = max(sqrt(dx * dx + dy * dy), 1e-6)
			list[i] += dx / long * grow / shrink
			list[i + 1] += dy / long * grow
		end
	end
	c:Fill(list, colour, alpha)
end

-- A small cube on the net of the land; only what one sees of it.
local function dice(
	c: any,
	u: number,
	y: number,
	v: number,
	wide: number,
	high: number,
	colour: Color3,
	k: number?
)
	local h = wide / 2
	local far = sqrt(u * u + y * y + v * v)
	local az = look(u, y, v)
	local bright = k or 1
	if abs(v) > h then
		local w = if v > 0 then v - h else v + h
		local tone = seen(colour, bright * wall(SUN + (if v > 0 then -90 else 90)), far, az)
		sheet(c, { u - h, y, w, u + h, y, w, u + h, y + high, w, u - h, y + high, w }, tone)
	end
	if abs(u) > h then
		local w = if u > 0 then u - h else u + h
		local tone = seen(colour, bright * wall(SUN + (if u > 0 then 180 else 0)), far, az)
		sheet(c, { w, y, v - h, w, y, v + h, w, y + high, v + h, w, y + high, v - h }, tone)
	end
	local t = y + high
	if t < 0 then
		sheet(
			c,
			{ u - h, t, v - h, u + h, t, v - h, u + h, t, v + h, u - h, t, v + h },
			seen(colour, bright * 1.06, far, az)
		)
	elseif y > 0 then
		sheet(
			c,
			{ u - h, y, v - h, u + h, y, v - h, u + h, y, v + h, u - h, y, v + h },
			seen(colour, bright * 0.62, far, az)
		)
	end
end

-- ─── Things made of boxes ───────────────────────────────────────────────────────────

type Box = { any } -- x0, y0, z0, x1, y1, z1, colour, cell, glows

-- A box by the middle of its floor. cell: how large the cubes are that it is laid of. glow: it has a light of its own.
local function box(
	x: number,
	y: number,
	z: number,
	w: number,
	h: number,
	d: number,
	colour: Color3,
	cell: number?,
	glow: boolean?
): Box
	return { x - w / 2, y, z - d / 2, x + w / 2, y + h, z + d / 2, colour, cell or false, glow or false }
end

-- Which box has to be drawn before which: where a plane lies between two, the one on the player's side can only cover the other.
local function sorted(list: { Box }, eye: { number }): { Box }
	local n = #list
	local after, waits = {}, table.create(n, 0)
	for i = 1, n do
		after[i] = {}
	end
	for i = 1, n - 1 do
		local a = list[i]
		for j = i + 1, n do
			local b = list[j]
			local aFree, bFree, apart = false, false, false -- a cannot cover b; b cannot cover a
			for k = 1, 3 do
				if a[k + 3] <= b[k] + 1e-4 then
					apart = true
					aFree = aFree or eye[k] >= a[k + 3] - 1e-4
					bFree = bFree or eye[k] <= b[k] + 1e-4
				elseif b[k + 3] <= a[k] + 1e-4 then
					apart = true
					bFree = bFree or eye[k] >= b[k + 3] - 1e-4
					aFree = aFree or eye[k] <= a[k] + 1e-4
				end
			end
			if not apart or (aFree and not bFree) then
				table.insert(after[i], j)
				waits[j] += 1
			elseif bFree and not aFree then
				table.insert(after[j], i)
				waits[i] += 1
			end
		end
	end
	local out, used = {}, table.create(n, false)
	for _ = 1, n do
		local pick
		for i = 1, n do
			if not used[i] and (pick == nil or waits[i] < waits[pick]) then
				pick = i
				if waits[i] <= 0 then
					break
				end
			end
		end
		used[pick] = true
		table.insert(out, list[pick])
		for _, j in after[pick] do
			waits[j] -= 1
		end
	end
	return out
end

-- Boxes at a place in the land. front: azimuth its front (z) looks to; x is to the right for who looks at it. edge: degrees of ink.
local function model(
	c: any,
	list: { Box },
	u: number,
	y: number,
	v: number,
	front: number,
	size: number,
	edge: number?,
	seed: number?,
	lift: number? -- brighter than the land
)
	local zu, zv = cos(rad(front - SUN)), sin(rad(front - SUN))
	local xu, xv = cos(rad(front - 90 - SUN)), sin(rad(front - 90 - SUN))
	local eye = { -(u * xu + v * xv) / size, -y / size, -(u * zu + v * zv) / size }
	local far = sqrt(u * u + y * y + v * v)
	local az = look(u, y, v)
	local kx, kz =
		wall(front - 90 + (if eye[1] > 0 then 0 else 180)), wall(front + (if eye[3] > 0 then 0 else 180))
	-- Two sides never look the same.
	local gap = abs(kx - kz)
	if gap < 0.2 then
		if kx < kz then
			kx -= (0.2 - gap) * 0.7
			kz += (0.2 - gap) * 0.3
		else
			kz -= (0.2 - gap) * 0.7
			kx += (0.2 - gap) * 0.3
		end
	end
	kx += lift or 0
	kz += lift or 0
	local order = sorted(list, eye)
	local px, py, pz = 0, 0, 0
	local function at(x: number, h: number, z: number): (number, number, number)
		return u + (x * xu + z * zu) * size, y + h * size, v + (x * xv + z * zv) * size
	end
	-- One side of a box: from a corner along two edges.
	local function side(
		b: Box,
		x: number,
		h: number,
		z: number,
		ax: number,
		ah: number,
		az_: number,
		bx: number,
		bh: number,
		bz: number,
		k: number,
		ink: boolean,
		rim: boolean
	)
		local x1, y1, z1 = at(x, h, z)
		local x2, y2, z2 = at(x + ax, h + ah, z + az_)
		local x3, y3, z3 = at(x + ax + bx, h + ah + bh, z + az_ + bz)
		local x4, y4, z4 = at(x + bx, h + bh, z + bz)
		if ink then
			local dark = seen(INK, 1, far * 0.8, az)
			sheet(c, { x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4 }, dark, 1, edge)
			return
		end
		local bright = if b[9] then 1 else k
		sheet(c, { x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4 }, seen(b[7], bright, far, az))
		local cell = b[8]
		if cell then
			local n = max(1, floor((abs(ax) + abs(ah) + abs(az_)) / cell + 0.5))
			local m = max(1, floor((abs(bx) + abs(bh) + abs(bz)) / cell + 0.5))
			if n * m > 1 then
				for i = 0, n - 1 do
					for j = 0, m - 1 do
						local q = luck(i + x * 7.1 + (seed or 0), j + z * 3.7, h * 1.9 + k * 5)
						if q < 0.42 or q > 0.6 then
							local s0, s1, t0, t1 = i / n, (i + 1) / n, j / m, (j + 1) / m
							local corners = {}
							for _, st in { { s0, t0 }, { s1, t0 }, { s1, t1 }, { s0, t1 } } do
								local s, t = st[1], st[2]
								px, py, pz =
									at(x + ax * s + bx * t, h + ah * s + bh * t, z + az_ * s + bz * t)
								table.insert(corners, px)
								table.insert(corners, py)
								table.insert(corners, pz)
							end
							sheet(c, corners, seen(b[7], bright + (q - 0.5) * 0.13, far, az))
						end
					end
				end
			end
		end
		if rim then
			-- The fine light edge along the top of a wall.
			local t = min(0.16 * far / 57 / size, abs(bh) * 0.25)
			local x5, y5, z5 = at(x + bx, h + bh - t, z + bz)
			local x6, y6, z6 = at(x + ax + bx, h + bh - t, z + az_ + bz)
			sheet(
				c,
				{ x4, y4, z4, x3, y3, z3, x6, y6, z6, x5, y5, z5 },
				seen(b[7], bright + 0.3, far, az),
				0.85
			)
		end
	end
	local function pass(ink: boolean)
		for _, b in order do
			local w, h, d = b[4] - b[1], b[5] - b[2], b[6] - b[3]
			local rim = h * size / far * 57 > 0.8 and w * size / far * 57 > 0.6
			if eye[2] > b[5] then
				side(b, b[1], b[5], b[6], w, 0, 0, 0, 0, -d, 1.06, ink, false)
			elseif eye[2] < b[2] then
				side(b, b[1], b[2], b[6], w, 0, 0, 0, 0, -d, 0.6, ink, false)
			end
			if eye[1] > b[4] then
				side(b, b[4], b[2], b[6], 0, 0, -d, 0, h, 0, kx, ink, rim)
			elseif eye[1] < b[1] then
				side(b, b[1], b[2], b[3], 0, 0, d, 0, h, 0, kx, ink, rim)
			end
			if eye[3] > b[6] then
				side(b, b[1], b[2], b[6], w, 0, 0, 0, h, 0, kz, ink, rim)
			elseif eye[3] < b[3] then
				side(b, b[4], b[2], b[3], -w, 0, 0, 0, h, 0, kz, ink, rim)
			end
		end
	end
	if edge and edge > 0 then
		pass(true)
	end
	pass(false)
end

-- ─── What there is in a meadow ──────────────────────────────────────────────────────

local function tree(kind: number, seed: number): { Box }
	local tall = 0.8 + 0.7 * luck(seed, 3)
	if kind == 1 then -- pine: smaller and smaller
		local list = { box(0, 0, 0, 0.4, 0.8, 0.4, BARK) }
		for i = 0, 3 do
			table.insert(list, box(0, 0.6 + i * 0.75, 0, 2 - i * 0.5, 0.75, 2 - i * 0.5, PINE, 0.5))
		end
		return list
	elseif kind == 2 then -- a poplar
		return {
			box(0, 0, 0, 0.35, 0.7, 0.35, BARK),
			box(0, 0.6, 0, 1.1, 2.4 + tall, 1.1, LEAF2, 0.55),
			box(0, 3 + tall, 0, 0.6, 0.5, 0.6, LEAF2, 0.6),
		}
	end
	local leaf = if kind == 3 then BLOSSOM elseif kind == 4 then BLOSSOM2 else LEAF
	return {
		box(0, 0, 0, 0.42, tall + 0.2, 0.42, BARK),
		box(0, tall, 0, 2, 1.4, 2, leaf, 0.66),
		box(0.2, tall + 1.4, -0.1, 1.2, 0.7, 1.2, leaf, 0.6),
		box(-0.9, tall + 0.3, 0.7, 0.8, 0.7, 0.9, leaf),
		box(0.95, tall + 0.2, 0.3, 0.7, 0.8, 0.7, leaf),
	}
end

local function sheep(look_: number?): { Box }
	local list = {
		box(0, 0.45, 0, 1.3, 1, 1.5, WOOL, 0.5),
		box(0, 1.45, -0.1, 1, 0.2, 1.1, WOOL, 0.5),
		box(0, 0.75, 0.92, 0.86, 0.72, 0.42, SKIN),
		box(0, 1.4, 0.86, 0.94, 0.26, 0.5, WOOL),
		box(-0.24, 1.02, 1.14, 0.17, 0.26, 0.05, INK),
		box(0.24, 1.02, 1.14, 0.17, 0.26, 0.05, INK),
		box(0, 0.86, 1.14, 0.2, 0.1, 0.05, ROSE),
		box(-0.55, 1.1, 0.9, 0.26, 0.2, 0.2, SKIN),
		box(0.55, 1.1, 0.9, 0.26, 0.2, 0.2, SKIN),
	}
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			table.insert(list, box(sx * 0.42, 0, sz * 0.48 + (look_ or 0), 0.26, 0.45, 0.26, BARK))
		end
	end
	return list
end

local function roof(list: { Box }, y: number, w: number, d: number, colour: Color3)
	for i = 0, 3 do
		local k = 1 - i * 0.27
		table.insert(list, box(0, y + i * 0.5, 0, (w + 0.7) * k, 0.5, d + 0.6, colour, 0.8))
	end
end

local function house(w: number, h: number, d: number, colour: Color3, chimney: boolean): { Box }
	local list = {
		box(0, 0, 0, w + 0.2, 0.4, d + 0.2, STONE, 0.7),
		box(0, 0.4, 0, w, h, d, WALL, 0.7),
		box(-w * 0.22, 0.4, d / 2 + 0.05, 0.8, 1.3, 0.1, WOOD),
		box(w * 0.24, 1, d / 2 + 0.05, 0.8, 0.8, 0.1, GLASS, nil, true),
		box(w * 0.24, 0.84, d / 2 + 0.12, 1.1, 0.16, 0.24, PLANK),
	}
	for sx = -1, 1, 2 do
		table.insert(list, box(sx * (w / 2 + 0.05), 1, 0, 0.1, 0.8, 0.8, GLASS, nil, true))
	end
	if h > 2.6 then
		table.insert(list, box(0, h - 0.6, d / 2 + 0.05, 0.8, 0.7, 0.1, GLASS, nil, true))
	end
	roof(list, h + 0.4, w, d, colour)
	if chimney then
		table.insert(list, box(w * 0.3, h + 1, -d * 0.2, 0.6, 1.9, 0.6, STONE2, 0.6))
	end
	return list
end

local function cow(): { Box }
	local list = {
		box(0, 0.6, -0.1, 1.5, 1.25, 2.2, WOOL),
		box(0.4, 1.2, -0.5, 0.72, 0.67, 0.8, INK2),
		box(-0.5, 0.75, 0.4, 0.52, 0.6, 0.7, INK2),
		box(0, 1.15, 1.25, 1.2, 1.05, 0.7, WOOL),
		box(0.34, 1.6, 1.62, 0.5, 0.58, 0.06, INK2),
		box(0, 1.05, 1.68, 0.96, 0.5, 0.2, ROSE),
		box(-0.32, 1.72, 1.63, 0.2, 0.3, 0.06, INK),
		box(0.34, 1.72, 1.67, 0.2, 0.3, 0.06, WOOL),
		box(-0.75, 1.75, 1.2, 0.34, 0.24, 0.2, WOOL),
		box(0.75, 1.75, 1.2, 0.34, 0.24, 0.2, WOOL),
		box(-0.4, 2.2, 1.2, 0.18, 0.3, 0.2, SAND),
		box(0.4, 2.2, 1.2, 0.18, 0.3, 0.2, SAND),
		box(0, 0.75, 1.3, 0.34, 0.3, 0.3, WHEAT),
	}
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			table.insert(list, box(sx * 0.5, 0, sz * 0.75 - 0.1, 0.42, 0.62, 0.42, WOOL))
		end
	end
	return list
end

-- up: how far she throws up her wings.
local function hen(up: number): { Box }
	return {
		box(-0.22, 0, 0.1, 0.14, 0.4, 0.14, HONEY),
		box(0.22, 0, 0.1, 0.14, 0.4, 0.14, HONEY),
		box(0, 0.4, 0, 1, 0.9, 1.2, WHITE),
		box(0, 0.8, -0.75, 0.7, 0.8, 0.3, WHITE),
		box(0, 1.3, 0.35, 0.8, 0.85, 0.7, WHITE),
		box(0, 1.55, 0.85, 0.34, 0.22, 0.32, HONEY),
		box(0, 1.28, 0.75, 0.2, 0.26, 0.12, RED),
		box(0, 2.15, 0.45, 0.2, 0.34, 0.22, RED),
		box(0, 2.15, 0.2, 0.2, 0.24, 0.22, RED),
		box(-0.24, 1.76, 0.72, 0.2, 0.24, 0.06, INK),
		box(0.24, 1.76, 0.72, 0.2, 0.24, 0.06, INK),
		box(-0.62, 0.6 + up, 0, 0.2, 0.6, 0.8, WOOL2),
		box(0.62, 0.6 + up, 0, 0.2, 0.6, 0.8, WOOL2),
	}
end

local function mole(): { Box }
	local FUR, PAW = rgb(0x8E78B8), rgb(0xFFC4C8)
	return {
		box(0, 0, 0, 1.3, 1.5, 1.1, FUR),
		box(0, 0.15, 0.6, 0.9, 0.7, 0.12, rgb(0xD8CAEC)),
		box(0, 0.85, 0.75, 0.55, 0.36, 0.4, PAW),
		box(0, 1.02, 1, 0.24, 0.2, 0.12, RED),
		box(-0.36, 1.12, 0.58, 0.2, 0.26, 0.06, INK),
		box(0.36, 1.12, 0.58, 0.2, 0.26, 0.06, INK),
		box(-0.85, 0.7, 0.4, 0.4, 0.4, 0.6, PAW),
		box(0.85, 0.7, 0.4, 0.4, 0.4, 0.6, PAW),
		box(0, 1.5, 0, 1.5, 0.36, 1.35, WHEAT),
		box(0, 1.86, -0.05, 1, 0.28, 0.9, WHEAT),
		box(0, 1.5, 0.78, 0.4, 0.4, 0.2, WOOL, nil, true),
	}
end

local function snail(): { Box }
	local BODY = rgb(0xFFE3A6)
	return {
		box(0, 0, 0.3, 1.1, 0.5, 3.6, BODY),
		box(0, 0.5, 1.7, 1, 1.1, 0.8, BODY),
		box(-0.3, 1.6, 1.8, 0.16, 0.5, 0.16, BODY),
		box(0.3, 1.6, 1.8, 0.16, 0.5, 0.16, BODY),
		box(-0.3, 2.1, 1.8, 0.4, 0.4, 0.4, INK),
		box(0.3, 2.1, 1.8, 0.4, 0.4, 0.4, INK),
		box(0, 0.8, 2.13, 0.5, 0.16, 0.06, RED),
		box(0, 0.5, -0.4, 1.7, 1.5, 1.7, rgb(0xB79BF0), 0.75),
		box(0, 2, -0.4, 2, 0.4, 2, RED, 0.6),
		box(0, 2.4, -0.4, 1.2, 0.4, 2, RED, 0.6),
		box(0.5, 2.4, -0.9, 0.35, 0.9, 0.35, STONE),
		box(-0.88, 1, -0.4, 0.06, 0.65, 0.65, GLASS, nil, true),
		box(0.88, 1, -0.4, 0.06, 0.65, 0.65, GLASS, nil, true),
	}
end

local function bee(): { Box }
	local WING = rgb(0xF2F8FF)
	local list = {
		box(-1.4, 0.4, 0, 0.36, 0.2, 0.2, INK),
		box(0.25, 1.12, 0, 0.8, 0.9, 0.12, WING),
		box(-0.5, 1.05, 0.2, 0.7, 0.7, 0.12, WING),
	}
	for i = 0, 4 do
		local slim = if i == 4 then 0.3 elseif i == 0 or i == 3 then 0.1 else 0
		table.insert(
			list,
			box(
				1.05 - i * 0.5,
				slim / 2,
				0,
				0.5,
				1.1 - slim,
				0.9 - slim,
				if i % 2 == 0 then rgb(0xFFD24A) else INK
			)
		)
	end
	table.insert(list, box(1.08, 0.5, 0.45, 0.26, 0.36, 0.06, INK))
	table.insert(list, box(1.14, 0.68, 0.5, 0.1, 0.12, 0.04, WHITE))
	table.insert(list, box(0.94, 0.26, 0.45, 0.2, 0.14, 0.05, ROSE))
	table.insert(list, box(1, 1.05, 0.2, 0.1, 0.4, 0.1, INK))
	table.insert(list, box(1.2, 1.05, -0.2, 0.1, 0.4, 0.1, INK))
	return list
end

local function mill(): { Box }
	local list = {
		box(0, 0, 0, 4.4, 2, 4.4, STONE, 0.8),
		box(0, 2, 0, 3.8, 2, 3.8, WALL, 0.8),
		box(0, 4, 0, 3.2, 2, 3.2, WALL, 0.8),
		box(0, 6, 0, 2.6, 1.8, 2.6, WALL, 0.8),
		box(0, 7.8, 0, 3.2, 0.7, 3.2, RED, 0.8),
		box(0, 8.5, 0, 2, 0.7, 2.2, RED, 0.8),
		box(0, 9.2, 0, 1, 0.6, 1.2, RED),
		box(0, 0, 2.25, 1.2, 1.7, 0.1, WOOD),
		box(0, 4.6, 1.65, 0.8, 0.8, 0.1, GLASS, nil, true),
		box(0, 6.5, 1.75, 0.5, 0.5, 0.9, BARK),
	}
	-- Four sails, each a square of cloth on its own side of the pole.
	local z = 2.35
	for i = 0, 3 do
		local dx, dy = ({ 0, 1, 0, -1 })[i + 1], ({ 1, 0, -1, 0 })[i + 1]
		local function bar(
			from: number,
			to: number,
			a: number,
			b: number,
			colour: Color3,
			depth: number,
			cell: number?
		)
			-- along the arm from..to, across it a..b
			local x0, x1 = dx * from + dy * a, dx * to + dy * b
			local y0, y1 = dy * from - dx * a, dy * to - dx * b
			table.insert(list, {
				min(x0, x1),
				6.75 + min(y0, y1),
				z,
				max(x0, x1),
				6.75 + max(y0, y1),
				z + depth,
				colour,
				cell or false,
				false,
			})
		end
		bar(0.3, 5.4, -0.14, 0.14, BARK, 0.2)
		bar(1.2, 5.2, 0.14, 1.9, if i % 2 == 0 then rgb(0xFFFBF0) else rgb(0xFF9FB4), 0.14, 0.9)
	end
	return list
end

local function great(): { Box } -- the tree with the house in it
	local list = {
		box(0, 0, 0, 2.4, 8, 2.4, BARK, 1),
		box(-1.7, 0, 0.4, 1.2, 1.2, 1.4, BARK),
		box(1.6, 0, -0.2, 1, 0.8, 1.4, BARK),
		box(-2.6, 5.4, 0, 3, 0.9, 1, BARK),
		box(0, 8, 0, 9, 3, 8, LEAF, 1),
		box(-0.6, 11, 0, 7, 2.4, 6.4, LEAF, 1),
		box(0.4, 13.4, 0, 4, 1.6, 4, LEAF, 1),
		box(-5.4, 7.4, 0.6, 2.8, 2.6, 4, LEAF2, 1),
		box(5.2, 8.6, 0.4, 2.6, 2.4, 4, LEAF2, 1),
		box(-3.6, 11, 2, 2, 1.6, 2.4, LEAF2, 1),
		box(2.4, 7.2, 3.2, 3, 1.8, 2.4, LEAF2, 1),
		-- The house, on planks.
		box(-3.3, 6.3, 3.3, 5, 0.3, 4, PLANK, 0.8),
	}
	for _, b in house(2.8, 2.2, 2.4, rgb(0xF0706A), true) do
		table.insert(list, {
			b[1] - 3.4,
			b[2] + 6.6,
			b[3] + 3.2,
			b[4] - 3.4,
			b[5] + 6.6,
			b[6] + 3.2,
			b[7],
			b[8],
			b[9],
		})
	end
	-- A ladder, and a swing.
	table.insert(list, box(-1.75, 0, 4.9, 0.16, 6.3, 0.16, WOOD))
	table.insert(list, box(-0.95, 0, 4.9, 0.16, 6.3, 0.16, WOOD))
	for i = 0, 7 do
		table.insert(list, box(-1.35, 0.5 + i * 0.75, 4.9, 0.64, 0.16, 0.16, PLANK))
	end
	for x = -1, 1, 2 do
		table.insert(list, box(4.4 + x * 0.6, 2, 3.4, 0.09, 5.2, 0.09, PLANK))
	end
	table.insert(list, box(4.4, 1.8, 3.4, 1.7, 0.2, 0.7, WOOD))
	return list
end

local function tower(): { Box }
	local BRICK, BRICK2 = rgb(0xF2A887), rgb(0xE98F7C)
	local list = {
		box(0, 0, 0, 6, 3, 6, BRICK, 1),
		box(0, 3, 0, 5.6, 1, 5.6, WALL, 1),
		box(0, 4, 0, 5.6, 4, 5.6, BRICK, 1),
		box(0, 0, 3.05, 1.8, 2.4, 0.1, INK2),
		-- Where it has got to: a square hole on top.
		box(-2.3, 8, 0, 1, 1, 5.6, BRICK2, 1),
		box(2.3, 8, 0, 1, 1, 5.6, BRICK2, 1),
		box(0, 8, -2.3, 3.6, 1, 1, BRICK2, 1),
		box(0, 8, 2.3, 3.6, 1, 1, BRICK2, 1),
	}
	for _, x in { -1.6, 1.6 } do
		table.insert(list, box(x, 5.2, 2.85, 1, 1.6, 0.1, INK2))
	end
	-- Scaffolding: poles in front and at one side, three floors of planks.
	for _, p in { { -3.5, 4.4 }, { 0, 4.4 }, { 3.5, 4.4 }, { -3.5, 0.5 }, { -3.5, -3 } } do
		table.insert(list, box(p[1], 0, p[2], 0.24, 9.4, 0.24, WOOD))
	end
	for _, y in { 3.2, 6.2, 9.2 } do
		table.insert(list, box(0, y, 3.8, 7.6, 0.24, 1.5, PLANK, 1))
		table.insert(list, box(-3.45, y, 0, 0.9, 0.24, 5.8, PLANK, 1))
	end
	return list
end

local function crane(): { Box }
	return {
		box(0, 0, 0, 0.6, 15, 0.6, WHEAT, 0.8),
		box(1.9, 14, 0, 8.4, 0.5, 0.5, WHEAT, 0.8),
		box(-2.2, 13.4, 0, 1.2, 1.2, 1, STONE2),
		box(5.2, 11.6, 0, 0.1, 2.4, 0.1, INK),
		box(5.2, 10.2, 0, 1.4, 1.4, 1.4, rgb(0xF2A887)),
	}
end

local function viaduct(): { Box }
	local list = {
		box(0, 7, 0, 18, 1, 1.8, WALL, 1),
		box(0, 8, 0.75, 18, 0.6, 0.3, STONE, 1),
		box(0, 8, -0.75, 18, 0.6, 0.3, STONE, 1),
	}
	-- Arches with corners.
	for i = 0, 3 do
		local x = -8.1 + i * 5.4
		table.insert(list, box(x, 0, 0, 1.6, 5, 1.6, WALL, 1))
		table.insert(list, box(x, 5, 0, 2.6, 1, 1.6, WALL, 1))
		table.insert(list, box(x, 6, 0, 3.8, 1, 1.6, WALL, 1))
	end
	return list
end

local function rainbow(): { Box }
	local list = {}
	for i, colour in
		{ rgb(0xFF8E8E), rgb(0xFFB878), rgb(0xFFE987), rgb(0xA9E58C), rgb(0x8FC4F8), rgb(0xC0A0F4) }
	do
		local r = 15 - i * 1.3
		local top = 25 - i * 1.3
		-- Up, a corner, up again, over, and down the same way.
		for side = -1, 1, 2 do
			table.insert(list, box(side * r, -8, 0, 1.3, 8 + top - 7, 1.3, colour, 1.3))
			table.insert(list, box(side * (r - 2), top - 7, 0, 5.3, 1.3, 1.3, colour, 1.3))
			table.insert(list, box(side * (r - 4), top - 5.7, 0, 1.3, 5.7, 1.3, colour, 1.3))
		end
		table.insert(list, box(0, top, 0, 2 * (r - 4) + 1.3, 1.3, 1.3, colour, 1.3))
	end
	return list
end

-- ─── What is not a cube ─────────────────────────────────────────────────────────────

local function ball(c: any, az: number, el: number, r: number, a: Color3, b: Color3)
	c:Disc(az, el, r + 0.14, INK)
	-- Lit from the side of the sun, with a stripe around it.
	local side = if (az - SUN) % 360 < 180 then -1 else 1
	c:Ball(az, el, r, function(x, y, z)
		local k = 0.62 + 0.5 * max(0, x * 0.5 * side + y * 0.7 + z * 0.45)
		local colour = if abs(x * 0.5 + y * 0.87) < 0.3 then b else a
		return lit(colour, k)
	end)
	local x, y = c:At(az, el, side * r * 0.4, r * 0.5)
	c:Oval(x, y, r * 0.2, r * 0.13, WHITE, 0.8, nil, -side * 30)
end

local function round(c: any, az: number, el: number, r: number)
	local function oval(
		x: number,
		y: number,
		rx: number,
		ry: number,
		colour: Color3,
		turn: number?,
		alpha: number?
	)
		local a, e = c:At(az, el, x * r, y * r)
		c:Oval(a, e, rx * r, ry * r, colour, alpha, nil, turn)
	end
	local ink = 0.14 / r
	local dark, half, light = rgb(0xD9B6DA), rgb(0xFFE9DF), rgb(0xFFFBF0)
	for _, x in { -0.42, 0.42 } do
		oval(x, -0.98, 0.15 + ink, 0.2 + ink, INK)
		oval(x, -0.98, 0.15, 0.2, BARK)
	end
	-- Curls all around.
	for pass = 1, 2 do
		for i = 0, 15 do
			local a = rad(i * 22.5)
			local s = 0.24 + if pass == 1 then ink else 0
			oval(
				cos(a) * 0.86,
				sin(a) * 0.82,
				s,
				s,
				if pass == 1 then INK elseif sin(a) < -0.1 then dark else half
			)
		end
	end
	oval(0, 0, 0.95, 0.9, dark)
	oval(-0.06, 0.08, 0.88, 0.82, half)
	oval(-0.22, 0.32, 0.6, 0.48, light)
	for i, p in { { -0.55, 0.5 }, { 0.1, 0.62 }, { 0.62, 0.36 }, { -0.75, -0.02 }, { 0.72, -0.2 } } do
		c:Arc(
			az + p[1] * r / cos(rad(el)),
			el + p[2] * r,
			0.13 * r,
			0.05 * r,
			200 + i * 20,
			400 + i * 20,
			dark,
			0.9
		)
	end
	-- The face: he knows.
	for _, x in { -1, 1 } do
		oval(x * 0.52, 0.06, 0.2 + ink, 0.11 + ink, INK, x * -20)
		oval(x * 0.52, 0.06, 0.2, 0.11, SKIN, x * -20)
	end
	oval(0, -0.1, 0.44 + ink, 0.4 + ink, INK)
	oval(0, -0.1, 0.44, 0.4, SKIN)
	oval(0, 0.26, 0.4, 0.2, light)
	for _, x in { -1, 1 } do
		oval(x * 0.17, -0.02, 0.075, 0.11, INK)
		oval(x * 0.17 + 0.03, 0.03, 0.03, 0.035, WHITE)
		oval(x * 0.29, -0.2, 0.1, 0.06, ROSE)
	end
	oval(0, -0.3, 0.07, 0.035, INK)
end

-- What they are talking about: the one of a ball, the other of a square.
local function bubble(c: any, az: number, el: number, side: number)
	local function flat(points: { number }, colour: Color3, size: number?)
		c:Shape(az, el, points, colour, 1, 0, size)
	end
	local w, h = 2.3, 1.9
	flat({ -w - 0.2, -h - 0.2, w + 0.2, -h - 0.2, w + 0.2, h + 0.2, -w - 0.2, h + 0.2 }, INK)
	flat({ -side * 1.4, -h, -side * 0.2, -h, -side * 1.5, -h - 1.5 }, INK)
	flat({ -w, -h, w, -h, w, h, -w, h }, WHITE)
	flat({ -side * 1.2, -h + 0.1, -side * 0.45, -h + 0.1, -side * 1.3, -h - 0.9 }, WHITE)
	if side < 0 then
		c:Disc(az, el, 1.15, rgb(0xFF8F6B))
	else
		flat({ -1.05, -1.05, 1.05, -1.05, 1.05, 1.05, -1.05, 1.05 }, rgb(0x7F86E6))
	end
end

-- Low clouds, for who looks down: as CLOUDS.
local LOW = {
	{ 66, -31, -7, 0.7, 7, 4, 21 },
	{ 212, -41, -7.5, 0.7, 7, 4, 22 },
	{ 160, -37, -7.5, 0.7, 8, 4, 23 },
	{ 306, -50, -8, 0.7, 6, 4, 24 },
}

-- ─── The land ───────────────────────────────────────────────────────────────────────

local WIDE = REACH * 2 + 3
local function key(u: number, v: number): number
	return (u + REACH + 1) * WIDE + v + REACH + 2
end

type Land = {
	H: { number }, -- the top of a column
	Top: { Color3 },
	Kind: { string }, -- grass, rock, snow, water, field, sand, hedge
	Busy: { [number]: boolean }, -- no wild trees here
	Hidden: { [number]: boolean }, -- under a cloud
	Tall: { [number]: number }, -- how far something on it reaches above the ground, for its shadow
	Things: { any },
}

-- Rounded squares: how far from the middle, in both directions.
local function square(du: number, dv: number): number
	return (abs(du) ^ 3 + abs(dv) ^ 3) ^ (1 / 3)
end

local FIELDS = { WHEAT, LILAC, rgb(0xB5E36E), rgb(0xFFA6BE), rgb(0xD69A66), rgb(0x79CB62), rgb(0xFFE27A) }

local STAIRS = {
	{ 111, 25, -4.4, 4, 1.1 }, -- the flock
	{ 114, 42, 5, 2.5, 0.85 }, -- behind it, with flowers
	{ 66, 45, 0, 5, 0.9 }, -- where the viaduct goes
	{ 284, 28, -3.6, 3.4, 0.9 }, -- the windmill
	{ 312, 37, -2.6, 7, 0.5 }, -- the village
	{ 338, 46, 3, 3, 0.7 },
}

local function shape(): Land
	local land: Land = { H = {}, Top = {}, Kind = {}, Busy = {}, Hidden = {}, Tall = {}, Things = {} }
	local H, Top, Kind, Busy = land.H, land.Top, land.Kind, land.Busy
	local mu, mv = place(150, 47)
	for u = -REACH - 1, REACH + 1 do
		for v = -REACH - 1, REACH + 1 do
			local i = key(u, v)
			local r = sqrt(u * u + v * v)
			-- A bowl: the further away the higher.
			local h = DOWN + 9.5 * smooth(9, 60, r) + 1.5 * smooth(40, 56, r)
			local n = noise(u * 0.085 + 3.3, v * 0.085 - 1.7, 0.5)
			local n2 = noise(u * 0.21, v * 0.21, 7.5)
			h += (n * 7 + 1) * smooth(12, 44, r) + n2 * 1.4 * smooth(7, 20, r)
			-- Under the sun it stays low.
			local open = smooth(0.75, 0.95, u / max(r, 1)) * smooth(20, 40, r)
			h -= open * 3.4
			local kind = "grass"
			-- The mountain, in steps of two.
			local du, dv = u - mu, v - mv
			local m = square(du, dv)
			local top = 24.5 - max(m - 2, 0) * 1.6 + noise(u * 0.17, v * 0.17, 2.2) * 4
			local other = square(du + 14, dv - 1)
			if other < 10 then
				top = max(top, 11 - other * 1.7 + noise(u * 0.3, v * 0.3, 4) * 4)
			end
			if top > h then
				h = floor(top / 2) * 2
				local green = noise(u * 0.3 + 7, v * 0.3, 6.6)
				kind = if h > 9 + green * 7 then "snow" elseif h > -5 and green < 0.22 then "rock" else "ledge"
			end
			-- Hills in broad stairs: { azimuth, how far, how high, flat for, how steep }.
			for _, e in STAIRS do
				local hu, hv = place(e[1], e[2])
				local f = e[3] - max(square(u - hu, v - hv) - e[4], 0) * e[5]
				if f > h then
					h = f
				end
			end
			H[i] = floor(h + 0.5)
			Kind[i] = kind
			local patch = noise(u * 0.13 + 9, v * 0.13, 1.5) + (luck(u, v) - 0.5) * 0.35
			Top[i] = if kind == "snow"
				then SNOW
				elseif kind == "rock" then (if luck(u, v, 2) > 0.5 then STONE else STONE2)
				elseif patch > 0.24 then GRASS[3]
				elseif patch > -0.02 then GRASS[1]
				elseif patch > -0.26 then GRASS[2]
				else GRASS[4]
		end
	end

	local function each(u0: number, v0: number, u1: number, v1: number, fn: (number, number, number) -> ())
		for u = max(min(u0, u1), -REACH), min(max(u0, u1), REACH) do
			for v = max(min(v0, v1), -REACH), min(max(v0, v1), REACH) do
				fn(key(u, v), u, v)
			end
		end
	end

	-- The lake, and a strip of sand around it.
	each(8, -22, 48, 22, function(i, u, v)
		local edge = noise(u * 0.16, v * 0.16, 3.1) * 7
		local d = square((u - 28) * 0.93, v * 1.02) + edge
		if d < 15 then
			H[i], Kind[i], Top[i], Busy[i] = DOWN - 1, "water", WATER, true
		elseif d < 16.4 then
			H[i], Kind[i], Top[i], Busy[i] = DOWN, "sand", SAND, true
		elseif d < 21 then
			H[i] = min(H[i], DOWN + floor((d - 16.4) * 0.9))
		end
	end)
	-- The fall: three times over an edge, then into the river.
	do
		local a, b = floor(mu + 2.5), floor(mv + 0.5)
		each(a - 4, 15, a + 11, b - 2, function(i, u, v)
			local gone = b - v
			local level = if gone < 5 then 14 elseif gone < 7 then 7 elseif gone < 9 then 0 else -7
			if abs(u - a) <= 2 and v > 27 then
				H[i], Kind[i], Top[i] = level, "water", WATER
			else
				-- Open towards the player, or a corner of the mountain hides it.
				local open = if u > a then floor((u - a - 3) / 2.5) else 2
				H[i] = clamp(H[i], min(level, -7), level + max(open, 0))
				if level < 0 then
					Kind[i], Top[i] = "grass", GRASS[1]
				end
			end
			Busy[i] = true
		end)
	end
	-- The river: from the foot of the fall to the lake, always around corners. It steps down where the land does.
	local way =
		{ { -22, 29 }, { -22, 21 }, { -9, 21 }, { -9, 10 }, { 4, 10 }, { 4, 4 }, { 13, 4 }, { 13, 0 } }
	for k = 1, #way - 1 do
		local a, b = way[k], way[k + 1]
		each(min(a[1], b[1]), min(a[2], b[2]), max(a[1], b[1]) + 1, max(a[2], b[2]) + 1, function(i, u, v)
			local r = sqrt(u * u + v * v)
			H[i] = min(DOWN - 1 + floor(6 * smooth(14, 40, r)), H[i])
			Kind[i], Top[i], Busy[i] = "water", WATER, true
			for du = -1, 1 do
				for dv = -1, 1 do
					local j = key(u + du, v + dv)
					if Kind[j] ~= "water" then
						H[j] = clamp(H[j], H[i] + 1, H[i] + 2)
					end
				end
			end
		end)
	end
	return land
end

local function each_(u0: number, v0: number, u1: number, v1: number, fn: (number, number, number) -> ())
	for u = u0, u1 do
		for v = v0, v1 do
			fn(key(u, v), u, v)
		end
	end
end

-- Everything that stands on it, and what the ground looks like there.
local function settle(land: Land)
	local H, Top, Kind, Busy, Tall = land.H, land.Top, land.Kind, land.Busy, land.Tall
	local function flat(u: number, v: number, half: number, h: number?): number
		local cu, cv = floor(u + 0.5), floor(v + 0.5)
		local y = h or H[key(cu, cv)]
		for a = cu - half, cu + half do
			for b = cv - half, cv + half do
				local i = key(a, b)
				H[i], Busy[i] = y, true
				if Kind[i] == "water" then
					Kind[i], Top[i] = "grass", GRASS[1]
				end
			end
		end
		return y
	end
	local function put(u: number, v: number, half: number, draw: (any) -> ())
		local order = max(abs(u) - half + 0.5, 0) + max(abs(v) - half + 0.5, 0)
		table.insert(land.Things, { order, draw })
	end
	local function shade(u: number, v: number, half: number, tall: number)
		for a = floor(u - half + 0.5), floor(u + half + 0.5) do
			for b = floor(v - half + 0.5), floor(v + half + 0.5) do
				Tall[key(a, b)] = max(Tall[key(a, b)] or 0, tall)
			end
		end
	end
	-- front: 0 towards the sun, 1 a quarter to the right of it, 2 away from it, 3.
	local function build(
		list: { Box },
		az: number,
		far: number,
		half: number,
		front: number,
		size: number,
		tall: number
	)
		local u, v = place(az, far)
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, half)
		shade(u, v, half - 0.6, tall)
		put(u, v, half, function(c)
			model(c, list, u, y, v, SUN + front * 90, size, 0.13, az, 0.1)
		end)
		return u, y, v
	end

	-- Fields.
	each_(-34, -36, -13, -13, function(i, u, v)
		if u + v > -29 then
			return
		end
		local a, b = floor(u / 6), floor(v / 6)
		Busy[i] = true
		H[i] = clamp(floor(-10 + ((abs(u) + abs(v)) * 0.71 - 20) * 0.68), -10, 3)
		if u % 6 ~= 0 and v % 6 ~= 0 then
			Kind[i] = "field"
			Top[i] = FIELDS[(a * 3 + b * 2) % #FIELDS + 1]
		else
			Kind[i], Top[i] = "hedge", LEAF
		end
	end)
	each_(-12, -13, -3, -2, function(i, u, v)
		local a, b = floor(u / 4), floor(v / 4)
		Busy[i] = true
		H[i] = DOWN
		if u % 4 ~= 0 and v % 4 ~= 0 then
			Kind[i] = "field"
			Top[i] = FIELDS[floor(luck(a + 5, b, 9) * #FIELDS) + 1]
		end
	end)

	-- The village. Smoke goes up in cubes, larger and larger.
	local ROOFS = { rgb(0xF0706A), rgb(0x7F86E6), rgb(0xFF9F57), rgb(0xF58FB0) }
	for i, h in
		{
			{ 297, 25, 3.4, 2.4, 3, 1 },
			{ 308, 28, 3, 3.6, 3, 2 },
			{ 318, 25, 3.6, 2.2, 3, 3 },
			{ 303, 36, 3.2, 2.4, 3, 4 },
			{ 312, 37, 3.4, 4.4, 3, 1 },
			{ 322, 36, 3, 2.6, 3, 2 },
			{ 293, 38, 3, 2.4, 3, 3 },
		}
	do
		local u, y, v = build(house(h[3], h[4], h[5], ROOFS[h[6]], i % 2 == 1), h[1], h[2], 2, 1, 1, 4)
		if i % 2 == 1 then
			put(u, v, 2, function(c)
				for k = 0, 4 do
					local wide = 0.45 + 0.17 * k
					model(
						c,
						{ box(0, 0, 0, wide, wide, wide, rgb(0xFFF6F2)) },
						u + h[3] * 0.3 - 0.1 * k * k,
						y + h[4] + 3.1 + k * 1.15,
						v - h[5] * 0.2,
						SUN + 90,
						1,
						0,
						0,
						0.2
					)
				end
			end)
		end
	end
	for _, h in { { 5, -7, 1 }, { 9, -5, 2 }, { -5, 6, 3 }, { 1, 8, 4 }, { -8, -15, 1 }, { 8, -11, 3 } } do
		local y = flat(h[1], h[2], 1, DOWN)
		shade(h[1], h[2], 0.4, 1.6)
		put(h[1], h[2], 1, function(c)
			model(
				c,
				house(3, 1.8, 2.6, ROOFS[h[3]], true),
				h[1],
				y,
				h[2],
				SUN + (if h[2] < 0 then 90 else -90),
				0.52
			)
		end)
	end

	build(mill(), 284, 28, 3, 1, 1.05, 9)
	build(great(), 349, 26, 4, 1, 1.3, 16)

	-- The viaduct, and the ground it stands on.
	each_(10, 20, 32, 30, function(i)
		H[i], Kind[i], Top[i], Busy[i] = -11, "grass", GRASS[2], true
	end)
	each_(20, 12, 22, 44, function(i)
		H[i], Kind[i], Top[i], Busy[i] = min(H[i], -12), "water", WATER, true
	end)
	put(21, 27, 1, function(c)
		model(c, viaduct(), 21.5, -11, 27, SUN - 90, 1.25, 0.12, 0, 0.08)
		model(c, sheep(), 18, -11 + 10, 27, SUN - 140, 1.3, 0.13, 0, 0.12)
	end)

	-- The square rainbow: its feet need level ground.
	for _, v in { -6, 22 } do
		for u = -44, -36 do
			for w = v - 5, v + 5 do
				local i = key(u, w)
				H[i], Kind[i], Busy[i] = -5, "grass", true
			end
		end
	end
	put(-42, 0, 0.5, function(c)
		model(c, rainbow(), -42, -5, 8, SUN, 0.95, 0, 0, 0.16)
	end)

	-- The maze lies on a slope, or nobody would see its ways. Somebody looks for the exit.
	local MAZE = {
		"#########.###",
		"#...#.......#",
		"#.#.#.#####.#",
		"#.#...#...#.#",
		"#.#####.#.#.#",
		"#.......#...#",
		"#######.#####",
		"#.....#.....#",
		"#.###.#####.#",
		"#...#.......#",
		"###.#########",
	}
	for a, line in MAZE do
		for b = 1, #line do
			local i = key(-28 + a, -2 + b)
			H[i], Busy[i] = -5 - ceil(a / 2), true
			if string.sub(line, b, b) == "#" then
				Kind[i], Top[i], Tall[i] = "hedge", LEAF2, 0.7
			else
				Kind[i], Top[i] = "sand", SAND
			end
		end
	end
	put(-22, 5, 0.5, function(c)
		local y = H[key(-22, 5)]
		local list = { box(0, 3.1, 0, 1.6, 0.18, 1.2, PLANK) }
		for x = -1, 1, 2 do
			table.insert(list, box(x * 0.45, 0, 0.5, 0.16, 3.2, 0.16, WOOD))
			table.insert(list, box(x * 0.45, 0, -0.5, 0.16, 3.2, 0.16, WOOD))
		end
		for i = 0, 4 do
			table.insert(list, box(0, 0.4 + i * 0.6, 0.5, 0.74, 0.14, 0.16, PLANK))
		end
		model(c, list, -22, y, 5, SUN, 1.1, 0.12)
		model(c, sheep(), -22, y + 3.6, 5, SUN + 20, 1.25, 0.14)
	end)

	-- The tower. Two moles, one hole, one ball.
	local tu, ty, tv = build(tower(), 236, 24, 4, 0, 1, 9)
	put(tu, tv, 4, function(c)
		local az, el = look(tu, ty + 11.1, tv)
		local one = 57.3 / sqrt(tu * tu + tv * tv)
		ball(c, az, el, 2.5 * one, rgb(0xFF8F6B), rgb(0xFFF1DA))
		model(c, mole(), tu + 3.7, ty + 9.44, tv + 3, SUN - 40, 1.35, 0.14, 0, 0.2)
		model(c, mole(), tu + 3.7, ty + 9.44, tv - 3, SUN + 60, 1.35, 0.14, 0, 0.2)
		for side = -1, 1, 2 do
			local ba, be = c:At(az, el, side * 8.8, 7.6)
			bubble(c, ba, be, side)
		end
	end)
	build(crane(), 226, 30, 1, 0, 1, 8)

	-- Cows are cubes after all, and somebody has understood that.
	do
		local u, v = place(263, 19)
		u, v = floor(u + 0.5), floor(v + 0.5)
		each_(u - 2, v - 2, u + 7, v + 8, function(i)
			Busy[i] = true
		end)
		local y = flat(u, v, 1, -9)
		shade(u, v, 0.4, 5)
		put(u, v, 1, function(c)
			for i, turn in { 40, -35, 50 } do
				model(c, cow(), u, y + (i - 1) * 1.87 * 1.15, v, 262 + 180 + turn, 1.15, 0.14, 0, 0.12)
			end
			model(c, hen(0), u, y + 3 * 1.87 * 1.15, v, 262 + 180 - 30, 0.85, 0.14, 0, 0.15)
		end)
	end
	for _, h in { { 268, 24 }, { 256, 29 }, { 275, 27 } } do
		build(
			{ box(0, 0, 0, 1.8, 1.2, 1.8, WHEAT, 0.6), box(0, 1.2, 0, 1.1, 0.7, 1.1, WHEAT, 0.6) },
			h[1],
			h[2],
			1,
			1,
			1,
			1.6
		)
	end

	-- The round one, and how everybody looks at him.
	do
		local u, v = place(111, 22)
		u, v = floor(u + 0.5), floor(v + 0.5)
		each_(u - 8, v - 9, u + 9, v + 7, function(i)
			Busy[i] = true
		end)
		local y = flat(u, v, 2)
		shade(u, v, 1, 3)
		put(u, v, 1.5, function(c)
			local az, el = look(u, y + 2.6, v)
			round(c, az, el, 57.3 / sqrt(u * u + v * v + y * y) * 2.6)
		end)
		for _, o in
			{
				{ -6, -1 },
				{ -5, 4 },
				{ -4, -5 },
				{ 1, -7 },
				{ 5, -5 },
				{ 7, 0 },
				{ 6, 4 },
				{ -8, 2 },
				{ 9, -4 },
			}
		do
			local a, b = u + o[1], v + o[2]
			local h = flat(a, b, 0)
			Tall[key(a, b)] = 1.4
			put(a, b, 1, function(c)
				model(c, sheep(), a, h, b, SUN + deg(atan2(-o[2], -o[1])), 1.25, 0.14, 0, 0.12)
			end)
		end
	end

	-- On the lawn of the village: two who eat, washing on a line, one more who digs.
	for _, e in { { 294, 19, 60 }, { 303, 17.5, -50 }, { 178, 25, 40 } } do
		local u, v = place(e[1], e[2])
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, 1)
		Tall[key(u, v)] = 1.4
		put(u, v, 1, function(c)
			model(c, sheep(), u, y, v, e[1] + 180 + e[3], 1.15, 0.13, 0, 0.12)
		end)
	end
	do
		local u, v = place(311, 19)
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, 2)
		put(u, v, 2, function(c)
			local list = {
				box(-2.4, 0, 0, 0.2, 2.4, 0.2, WOOD),
				box(2.4, 0, 0, 0.2, 2.4, 0.2, WOOD),
				box(0, 2.2, 0, 4.7, 0.08, 0.08, INK2),
			}
			for i, colour in { ROSE, WHEAT, WHITE, LILAC } do
				table.insert(
					list,
					box(-2.6 + i * 1.05, 1.2 + 0.2 * (i % 2), 0, 0.8, 1 - 0.2 * (i % 2), 0.1, colour)
				)
			end
			model(c, list, u, y, v, SUN + 90, 1.1, 0.12, 0, 0.12)
		end)
	end
	do
		local u, v = place(288, 17)
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, 1)
		put(u, v, 1, function(c)
			model(
				c,
				{ box(0, 0, 0, 2.6, 0.4, 2.6, EARTH, 0.65), box(0, 0.4, 0, 1.8, 0.2, 1.8, CLAY, 0.6) },
				u,
				y,
				v,
				SUN + 90,
				1,
				0.12
			)
			model(c, mole(), u, y + 0.2, v, 288 + 180 + 20, 1.1, 0.13, 0, 0.2)
		end)
	end

	-- A square egg.
	do
		local u, v = place(329, 20)
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, 2)
		put(u, v, 1.5, function(c)
			local nest = {
				box(0, 0, 0, 2.6, 0.5, 2.6, WHEAT, 0.65),
				box(0, 0.5, 1.1, 2.8, 0.4, 0.5, HONEY, 0.5),
				box(0, 0.5, -1.1, 2.8, 0.4, 0.5, HONEY, 0.5),
				box(-1.1, 0.5, 0, 0.5, 0.4, 1.7, HONEY, 0.5),
				box(1.1, 0.5, 0, 0.5, 0.4, 1.7, HONEY, 0.5),
				box(0, 0.5, 0, 1.4, 2.2, 1.4, rgb(0xFFFDF4)),
				box(0.3, 1.35, 0.72, 0.34, 0.34, 0.06, rgb(0x8FCBF2)),
				box(-0.3, 1.95, 0.72, 0.3, 0.3, 0.06, ROSE),
			}
			model(c, nest, u - 1.4, y, v - 0.6, 329 + 180 - 20, 1.1, 0.14)
			model(c, hen(0.5), u + 1.9, y, v + 1, 329 + 180 + 50, 1.5, 0.14)
			local az, el = look(u + 1.9, y + 4.6, v + 1)
			for i = -1, 1 do
				local a, e = c:At(az, el, i * 2, 0.6 - abs(i) * 0.7)
				c:Shape(a, e, { -0.22, -0.6, 0.22, -0.6, 0.22, 0.6, -0.22, 0.6 }, WHITE, 0.95, -i * 32)
			end
		end)
	end

	-- Slow, but with a room of his own.
	do
		local u, v = place(141, 21)
		u, v = floor(u + 0.5), floor(v + 0.5)
		local y = flat(u, v, 3)
		each_(u, v - 6, u + 5, v + 1, function(i)
			Busy[i] = true
		end)
		put(u, v, 1, function(c)
			model(c, snail(), u, y, v, 141 + 180 + 62, 1.6, 0.14, 0, 0.16)
		end)
	end

	-- Ducks, as far as cubes can be ducks.
	for i, d in { { 17, -3 }, { 18.4, -4 }, { 19.6, -5.2 }, { 21, -5.8 } } do
		put(d[1], d[2], 0.5, function(c)
			model(c, {
				box(0, 0, 0, 0.9, 0.55, 1.4, WHEAT),
				box(0, 0.45, 0.5, 0.65, 0.75, 0.6, WHEAT),
				box(0, 0.7, 0.95, 0.4, 0.18, 0.3, HONEY),
				box(-0.2, 0.92, 0.82, 0.13, 0.18, 0.05, INK),
				box(0.2, 0.92, 0.82, 0.13, 0.18, 0.05, INK),
				box(0, 0.5, -0.7, 0.5, 0.25, 0.3, WHEAT),
			}, d[1], DOWN - 1, d[2], SUN + 180 + 40, if i == 1 then 1.2 else 0.75, 0.12, 0, 0.15)
		end)
	end

	-- A boat with a square sail.
	put(25, 8, 1, function(c)
		model(c, {
			box(0, 0, 0, 3, 0.6, 1.3, WOOD, 0.6),
			box(-1.7, 0.4, 0, 0.6, 0.6, 1, WOOD),
			box(1.7, 0.4, 0, 0.6, 0.6, 1, WOOD),
			box(0.2, 0.6, 0, 0.16, 3, 0.16, BARK),
			box(0.2, 1.2, 0.15, 2, 2, 0.1, ROSE, 0.66),
		}, 25, DOWN - 0.9, 8, SUN - 90 - 60, 1.2, 0.13)
	end)

	-- What the low clouds hide from the sun.
	for _, e in LOW do
		local u, v = place(e[1], e[3] / math.tan(rad(e[2])))
		for a = -4, 4 do
			for b = -3, 3 do
				if square(a / 1.3, b) < 2.6 + luck(a, b, e[1]) then
					land.Hidden[key(floor(u) + a - 3, floor(v) + b)] = true
				end
			end
		end
	end

	-- Wild trees.
	for u = -REACH, REACH do
		for v = -REACH, REACH do
			local i = key(u, v)
			local r = sqrt(u * u + v * v)
			if r > 7 and r < 52 and not Busy[i] and (Kind[i] == "grass" or Kind[i] == "ledge") then
				local wood = noise(u * 0.11 + 20, v * 0.11, 5.5)
				if luck(u, v, 11) < 0.012 + 0.22 * smooth(0.12, 0.5, wood) then
					local pick = luck(u, v, 12)
					local kind = if H[i] > -4
						then 1
						elseif pick < 0.2 then 2
						elseif pick < 0.34 then 3
						elseif pick < 0.46 then 4
						else 5
					local size = 0.8 + 0.35 * luck(u, v, 13)
					Tall[i] = 2.2 * size
					local y = H[i]
					put(u, v, 0.5, function(c)
						model(c, tree(kind, u * 3 + v), u, y, v, SUN + 90, size, 0.1, u + v)
					end)
				end
			end
		end
	end
end

-- ─── Drawing the land ───────────────────────────────────────────────────────────────

local EARTHS = { EARTH, CLAY, rgb(0xB97A55) }

local function ground(c: any, land: Land)
	local H, Top, Kind, Tall = land.H, land.Top, land.Kind, land.Tall
	-- The sun stands at the end of u, so a shadow runs along a row: how high it is where a column begins.
	local Dark: { number } = {}
	for v = -REACH, REACH do
		local s = -99
		for u = REACH, -REACH, -1 do
			local i = key(u, v)
			Dark[i] = s
			s = max(s, H[i] + (Tall[i] or 0)) - SLOPE
		end
	end
	-- The columns by how many steps they are away.
	local rows: { { number } } = {}
	for s = 0, REACH * 2 do
		rows[s] = {}
	end
	for u = -REACH, REACH do
		for v = -REACH, REACH do
			if u * u + v * v <= REACH * REACH then
				local row = rows[abs(u) + abs(v)]
				table.insert(row, u)
				table.insert(row, v)
			end
		end
	end
	table.sort(land.Things, function(a, b)
		return a[1] > b[1]
	end)
	local next_ = 1
	for s = REACH * 2, 0, -1 do
		local row = rows[s]
		for q = 1, #row, 2 do
			local u, v = row[q], row[q + 1]
			local i = key(u, v)
			local h, kind, colour = H[i], Kind[i], Top[i]
			local flat = sqrt(u * u + v * v)
			local far = sqrt(flat * flat + h * h)
			local az = look(u, 0, v)
			local dice_ = luck(u, v, 21)
			local wet = kind == "water"
			-- Walls: only those that look at the player.
			for turn = 1, 2 do
				local along = if turn == 1 then u else v
				if along ~= 0 then
					local to = if along > 0 then -1 else 1
					local j = if turn == 1 then key(u + to, v) else key(u, v + to)
					local low = H[j]
					if low < h then
						local bright =
							wall(SUN + (if turn == 1 then (if to > 0 then 0 else 180) else to * 90))
						if turn == 1 and to > 0 and Dark[i] > h - 0.5 then
							bright = 0.72
						end
						bright += (0.92 - bright) * 0.6 * smooth(28, 50, flat)
						if wet and h - low > 1 then
							bright = 1.02
						end
						local w = along + to * 0.5
						for y = h - 1, low, -1 do
							local deep = h - 1 - y
							local base
							if wet then
								base = if luck(u, floor((y + u * 2) / 3), 5) > 0.36 then FOAM else FALL
							elseif kind == "rock" or kind == "snow" then
								base = if kind == "snow" and deep == 0
									then SNOW
									elseif luck(u, v, y) > 0.5 then STONE
									else STONE2
							elseif kind == "ledge" and deep > 0 then
								base = if luck(u, v, y) > 0.5 then STONE else STONE2
							elseif deep == 0 then
								base = colour
							else
								base = EARTHS[floor(luck(u, v, y) * 3) + 1]
							end
							local tone = seen(
								base,
								bright + (luck(u, y, v) - 0.5) * 0.09,
								if wet or kind == "snow" then far * 0.6 else far,
								az
							)
							if turn == 1 then
								sheet(
									c,
									{ w, y, v - 0.5, w, y, v + 0.5, w, y + 1, v + 0.5, w, y + 1, v - 0.5 },
									tone
								)
							else
								sheet(
									c,
									{ u - 0.5, y, w, u + 0.5, y, w, u + 0.5, y + 1, w, u - 0.5, y + 1, w },
									tone
								)
							end
							if deep == 0 and flat < 46 then
								local t = 0.11
								local rim = seen(base, bright + 0.34, far, az)
								if turn == 1 then
									sheet(
										c,
										{ w, h - t, v - 0.5, w, h - t, v + 0.5, w, h, v + 0.5, w, h, v - 0.5 },
										rim
									)
								else
									sheet(
										c,
										{ u - 0.5, h - t, w, u + 0.5, h - t, w, u + 0.5, h, w, u - 0.5, h, w },
										rim
									)
								end
							end
						end
					end
				end
			end
			if h < 0 then
				local k = 1.02 + (dice_ - 0.5) * 0.1
				if kind == "field" and v % 2 == 0 then
					k -= 0.09
				end
				if wet then
					-- The sun in the water, a street of light.
					local off = abs((az - SUN + 180) % 360 - 180)
					local shine = smooth(15, 2, off) * smooth(12, 20, flat)
					colour = colour:Lerp(rgb(0xFFF0B4), clamp(shine * (0.35 + 0.75 * dice_), 0, 1))
				end
				sheet(
					c,
					{ u - 0.5, h, v - 0.5, u + 0.5, h, v - 0.5, u + 0.5, h, v + 0.5, u - 0.5, h, v + 0.5 },
					seen(colour, k, far, az)
				)
				local dark = if land.Hidden[i] then h + 9 else Dark[i]
				if dark > h and not wet then
					local to = clamp((dark - h) / SLOPE, 0, 1)
					if to > 0.1 then
						sheet(c, {
							u + 0.5,
							h,
							v - 0.5,
							u + 0.5,
							h,
							v + 0.5,
							u + 0.5 - to,
							h,
							v + 0.5,
							u + 0.5 - to,
							h,
							v - 0.5,
						}, seen(cool(colour), k, far, az))
					end
				end
				local sun = dark < h
				if kind == "field" and flat > 18 and v % 2 == 0 then
					dice(c, u, h, v, 0.7, 0.3, colour, if sun then 1.08 else 0.85)
				elseif kind == "hedge" then
					dice(c, u, h, v, 1, 0.7, if dice_ > 0.5 then LEAF else LEAF2, 1.02 + 0.1 * dice_)
				elseif wet and dice_ > 0.72 then
					dice(c, u, h, v, 0.6, 0.22, colour:Lerp(WHITE, 0.45), 1)
				elseif (kind == "grass" or kind == "ledge") and flat < 44 then
					local pick = luck(u, v, 31)
					local bed = (az - 98) % 360 < 27
					local many = 0.09
						+ 0.3 * smooth(0, 0.4, noise(u * 0.17, v * 0.17, 12))
						+ if bed then 0.24 else 0
					if pick < many then
						local petals = ({ WHITE, ROSE, rgb(0xFFE27A), RED, LILAC })[floor(luck(u, v, 32) * 5) + 1]
						for n = 1, 2 do
							local a, b = luck(u, v, 33 + n) - 0.5, luck(u, v, 36 + n) - 0.5
							dice(c, u + a * 0.7, h, v + b * 0.7, 0.24, 0.3, petals, if sun then 1.05 else 0.8)
						end
					elseif pick > 0.9 then
						dice(c, u + (dice_ - 0.5) * 0.5, h, v, 0.36, 0.3, colour, if sun then 1.12 else 0.8)
					end
				end
			end
		end
		while next_ <= #land.Things and land.Things[next_][1] > s - 0.5 do
			land.Things[next_][2](c)
			next_ += 1
		end
	end
end

-- What lies behind the edge of the land: larger cubes, nearly gone in the haze.
local function beyond(c: any)
	local q = 3
	local n = 34
	local function high(u: number, v: number): number
		local r = sqrt(u * u + v * v) * q
		local h = -3 + noise(u * 0.19 + 5, v * 0.19, 8.5) * 15 + 5 * smooth(60, 95, r)
		h -= 5 * smooth(0.8, 0.97, u * q / max(r, 1))
		return floor(h / 2) * 2
	end
	for s = n * 2, 0, -1 do
		for u = -min(n, s), min(n, s) do
			local rest = s - abs(u)
			for sign = -1, 1, 2 do
				local v = rest * sign
				local r = sqrt(u * u + v * v) * q
				if (rest > 0 or sign > 0) and r > REACH - 2 and r < n * q then
					local h = high(u, v)
					local az = look(u, 0, v)
					local colour = if h > 6 then STONE else GRASS[1 + floor(luck(u, v) * 4)]
					for turn = 1, 2 do
						local along = if turn == 1 then u else v
						if along ~= 0 then
							local to = if along > 0 then -1 else 1
							local low = if turn == 1 then high(u + to, v) else high(u, v + to)
							local w = (along + to * 0.5) * q
							local k = 0.6
								+ 0.36
									* wall(SUN + (if turn == 1 then (if to > 0 then 0 else 180) else to * 90))
							if low < h then
								local a, b = (if turn == 1 then v else u) * q - q / 2, 0
								b = a + q
								for y = h - 2, low, -2 do
									local tone = seen(colour, k + (luck(u, v, y) - 0.5) * 0.12, r * 1.25, az)
									local t = y + 2
									if turn == 1 then
										sheet(c, { w, y, a, w, y, b, w, t, b, w, t, a }, tone)
									else
										sheet(c, { a, y, w, b, y, w, b, t, w, a, t, w }, tone)
									end
								end
							end
						end
					end
					if h < 0 then
						local a, b, d, e = u * q - q / 2, v * q - q / 2, u * q + q / 2, v * q + q / 2
						sheet(c, { a, h, b, d, h, b, d, h, e, a, h, e }, seen(colour, 1.05, r * 1.25, az))
					end
				end
			end
		end
	end
end

-- ─── The sun ────────────────────────────────────────────────────────────────────────

local function sun(c: any)
	local el = 11
	c:Glow(SUN, el, 52, 34, rgb(0xFFE9A6), 0.5)
	for _, ring in { { 21, 0.13 }, { 15.5, 0.17 }, { 11.4, 0.24 }, { 8.6, 0.4 } } do
		local h = ring[1]
		c:Shape(SUN, el, { -h, -h, h, -h, h, h, -h, h }, rgb(0xFFF3BE), ring[2])
	end
	local h = 6.6
	c:Shape(SUN, el, { -h, -h, h, -h, h, h, -h, h }, rgb(0xFFEE9C))
	h = 6
	c:Shape(SUN, el, { -h, -h, h, -h, h, h, -h, h }, rgb(0xFFF8CF))
	c:Glow(SUN, el, 9, 9, WHITE, 0.55)
end

-- ─── Clouds ─────────────────────────────────────────────────────────────────────────

-- A slab of cubes: { azimuth, elevation, height above the player, size of a cube, cells across, cells deep, seed }.
local CLOUDS = {
	{ 8, 33, 20, 2, 9, 5, 1 },
	{ 62, 44, 22, 2, 7, 5, 2 },
	{ 135, 41, 21, 1.8, 8, 5, 3 },
	{ 204, 35, 20, 1.8, 6, 4, 4 },
	{ 262, 42, 22, 2, 9, 6, 5 },
	{ 300, 60, 22, 2, 5, 4, 6 },
	{ 118, 64, 24, 2, 5, 4, 7 },
	{ 345, 50, 21, 1.6, 5, 4, 8 },
	{ 238, 24, 19, 2, 8, 4, 10 },
	{ 282, 25, 18, 2, 7, 3, 11 },
	{ 332, 24, 20, 2.4, 6, 3, 12 },
	{ 176, 25, 20, 2.2, 6, 3, 13 },
}

local function cloud(c: any, spec: { number })
	local az, el, high, q, across, deep, seed = table.unpack(spec)
	local u0, v0 = place(az, high / math.tan(rad(el)))
	u0, v0 = floor(u0 / q + 0.5), floor(v0 / q + 0.5)
	-- Long across the line of sight, along whichever axis is nearer to that.
	local swap = abs(sin(rad(az - SUN))) < 0.7
	local cells: { [string]: boolean } = {}
	local list = {}
	local function has(a: number, h: number, b: number): boolean
		return cells[a .. "," .. h .. "," .. b] == true
	end
	for layer = -1, 1 do
		for i = -across, across do
			for j = -deep, deep do
				local x, z = i / (across / 2), j / (deep / 2)
				if layer == 1 then
					x, z = x * 1.7 + 0.3 * sin(seed), z * 1.6
				elseif layer == -1 then
					x, z = x * 1.5 - 0.35 * sin(seed * 2.3), z * 1.45
				end
				if x * x + z * z + noise(i * 0.45, j * 0.45, seed * 3.3) * 1.5 < 0.86 then
					local a, b = u0 + (if swap then j else i), v0 + (if swap then i else j)
					cells[a .. "," .. layer .. "," .. b] = true
					table.insert(list, { a, layer, b })
				end
			end
		end
	end
	table.sort(list, function(a, b)
		local p = abs(a[1]) + abs(high / q + a[2]) + abs(a[3])
		local r = abs(b[1]) + abs(high / q + b[2]) + abs(b[3])
		if p ~= r then
			return p > r
		end
		if a[1] ~= b[1] then
			return a[1] < b[1]
		end
		return a[3] < b[3]
	end)
	local BODY, UNDER = rgb(0xFFF1EA), rgb(0xFFB9C9)
	for _, cell in list do
		local a, layer, b = cell[1], cell[2], cell[3]
		local u, y, v = a * q, high + layer * q * 0.8, b * q
		local h, t = q / 2, y + q * 0.8
		local at = look(u, y, v)
		local warm = (cos(rad(at - SUN)) + 1) / 2
		local tone = luck(a, b, layer) - 0.5
		local function wallTone(k: number): Color3
			local r, g, bl = lit(BODY, k + 0.05 + tone * 0.1)
			return Color3.new(clamp(r, 0, 1), clamp(g, 0, 1), clamp(bl, 0, 1))
		end
		if v ~= 0 then
			local to = if v > 0 then -1 else 1
			if not has(a, layer, b + to) then
				local w = v + to * h
				sheet(
					c,
					{ u - h, y, w, u + h, y, w, u + h, t, w, u - h, t, w },
					wallTone(wall(SUN + to * 90))
				)
			end
		end
		if u ~= 0 then
			local to = if u > 0 then -1 else 1
			if not has(a + to, layer, b) then
				local w = u + to * h
				sheet(
					c,
					{ w, y, v - h, w, y, v + h, w, t, v + h, w, t, v - h },
					wallTone(wall(SUN + (if to > 0 then 0 else 180)))
				)
			end
		end
		if t < 0 then
			if not has(a, layer + 1, b) then
				sheet(
					c,
					{ u - h, t, v - h, u + h, t, v - h, u + h, t, v + h, u - h, t, v + h },
					wallTone(0.98 + 0.12 * tone),
					1,
					0.06
				)
			end
		elseif not has(a, layer - 1, b) then
			local under = UNDER:Lerp(rgb(0xFFD9A0), warm * 0.75)
				:Lerp(WHITE, (if layer < 0 then 0.3 else 0.12) + tone * 0.34)
			sheet(c, { u - h, y, v - h, u + h, y, v - h, u + h, y, v + h, u - h, y, v + h }, under, 1, 0.09)
		end
	end
end

-- ─── What flies ─────────────────────────────────────────────────────────────────────

local function above(az: number, el: number, far: number): (number, number, number)
	local u, v = place(az, far * cos(rad(el)))
	return u, far * sin(rad(el)), v
end

local function flying(c: any)
	-- The last stars, square like everything, and the moon.
	for i = 1, 44 do
		local az, el = i * 137.508 + 20, 40 + 44 * luck(i, 3) ^ 1.3
		local h = 0.2 + 0.34 * luck(i, 4) ^ 2
		c:Shape(az, el, { -h, -h, h, -h, h, h, -h, h }, rgb(0xFFF6DC), 0.35 + 0.5 * luck(i, 5))
	end
	local function plate(x: number, y: number, h: number, colour: Color3, alpha: number?)
		local a, e = c:At(222, 51, x, y)
		c:Shape(a, e, { -h, -h, h, -h, h, h, -h, h }, colour, alpha)
	end
	plate(0, 0, 7.4, rgb(0xFFF3E4), 0.1)
	plate(0, 0, 5.4, rgb(0xFFF3E4), 0.16)
	plate(0, 0, 3.8, rgb(0xFFF6E2))
	plate(-0.5, 0.5, 3.3, rgb(0xFFFDF4))
	plate(1.3, 1.2, 0.9, rgb(0xEBDDF0))
	plate(-1.6, -0.6, 0.7, rgb(0xEBDDF0))
	plate(0.6, -1.7, 0.6, rgb(0xEBDDF0))

	for _, spec in CLOUDS do
		cloud(c, spec)
	end

	-- Birds in a wedge.
	for i = -3, 3 do
		local az, el = c:At(171, 48, i * 4, -abs(i) * 2.7)
		local u, y, v = above(az, el, 30)
		local up = 0.3 + 0.3 * luck(i, 7)
		local list = {
			box(0, 0, 0, 0.6, 0.5, 1.5, WHITE),
			box(0, 0.1, 0.95, 0.3, 0.25, 0.4, HONEY),
		}
		for side = -1, 1, 2 do
			table.insert(list, box(side * 0.8, up * 0.7, 0, 1, 0.22, 0.9, WHITE))
			table.insert(list, box(side * 1.7, up * 1.7, -0.1, 0.8, 0.22, 0.6, ROSE))
		end
		model(c, list, u, y, v, az + 180 + 40, 1.15, 0.1, 0, 0.35)
	end

	-- The balloon, and who moves house with it.
	do
		local u, y, v = above(104, 25, 29)
		local list = house(2.6, 1.7, 2.4, rgb(0x7F86E6), true)
		local BAG = { rgb(0xFF9DB6), rgb(0xFFF6E6), rgb(0xFF9DB6), rgb(0xFFF6E6), rgb(0xFF9DB6) }
		for x = -1, 1, 2 do
			for z = -1, 1, 2 do
				table.insert(list, box(x * 1.25, 2.6, z * 1.1, 0.12, 3.6, 0.12, BARK))
			end
		end
		for i, w in { 3.2, 5, 6, 5, 3.2 } do
			table.insert(list, box(0, 4.8 + i * 1.3, 0, w, 1.3, w, BAG[i], 1))
		end
		model(c, list, u, y, v, SUN + 270, 1, 0.14, 0, 0.14)
	end

	-- The kite.
	do
		local az, el = 326, 37
		local last = nil
		for i = 0, 6 do
			local a, e = c:At(az, el, 1.6 * i ^ 1.1 * 0.8 + 0.8 * sin(i * 1.3), -4.4 - i * 1.7)
			if last then
				c:Line({ last[1], last[2], a, e }, 0.14, WHITE, 0.8)
			end
			last = { a, e }
			if i > 0 then
				local h = 0.55
				c:Shape(a, e, { -h, -h, h, -h, h, h, -h, h }, if i % 2 == 0 then WHEAT else ROSE, 1, i * 23)
			end
		end
		c:Shape(az, el, { 0, -4.6, 3.2, 0, 0, 4.6, -3.2, 0 }, INK, 1, 14, 1.04)
		c:Shape(az, el, { 0, 0, 3.2, 0, 0, 4.6 }, rgb(0xFF9F57), 1, 14)
		c:Shape(az, el, { 0, 0, 0, 4.6, -3.2, 0 }, rgb(0xFFE27A), 1, 14)
		c:Shape(az, el, { 0, 0, -3.2, 0, 0, -4.6 }, rgb(0xFF8FA8), 1, 14)
		c:Shape(az, el, { 0, 0, 0, -4.6, 3.2, 0 }, rgb(0xE0607E), 1, 14)
	end

	-- Two bees and what they have made. Nobody will tell them about six sides.
	do
		local u, y, v = above(74, 13.5, 22)
		local ru, rv = -v / 21.4, u / 21.4 -- to the right
		for side = -1, 1, 2 do
			local bu, bv = u + ru * side * 2.6, v + rv * side * 2.6
			local a1, e1 = look(bu, y + 0.2, bv)
			local a2, e2 = look(u + ru * side * 0.6, y - 1.2, v + rv * side * 0.6)
			c:Line({ a1, e1, a2, e2 }, 0.2, INK)
			model(c, bee(), bu, y + (if side > 0 then 0.6 else 0), bv, 74 + 180, 1.3, 0.14, 0, 0.3)
		end
		model(c, {
			box(0, 0, 0, 1.8, 1.8, 1.8, HONEY, 0.6),
			box(0, 1.8, 0, 1.9, 0.2, 1.9, rgb(0xFFE08A)),
			box(-0.5, -0.5, 0.7, 0.3, 0.5, 0.3, HONEY),
		}, u, y - 3, v, 74 + 180 + 35, 1.1, 0.14, 0, 0.22)
	end
end

local function painted(c: any)
	air(c)
	sun(c)
	beyond(c)
	flying(c)
	local land = shape()
	settle(land)
	ground(c, land)
	for _, spec in LOW do
		cloud(c, spec)
	end
end

return {
	Paint = function(canvas: any, _look: any, _rng: any)
		painted(canvas)
	end,
}
