--!native
-- Kaiju Bay: the poster of an old monster film. A sun that sets into the sea and throws rays over the whole sky, clouds like
-- explosions, a city as a paper cut in three depths with a thousand lit windows, searchlights, helicopters, and in the water
-- between the towers they stand: the giant ones. Whoever looks twice sees that their suits are cardboard.

local Brushes = require(script.Parent.Parent.Brushes)

local sin, cos, rad, floor, clamp, exp, abs, max =
	math.sin, math.cos, math.rad, math.floor, math.clamp, math.exp, math.abs, math.max

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local FIRE, GOLD, CREAM, MINT = rgb(0xFF6A2E), rgb(0xFFB43E), rgb(0xFFE9A8), rgb(0xA8E8C8)
local AQUA, TEAL, NIGHT = rgb(0x35BDBD), rgb(0x0F6C8C), rgb(0x0A3560)
-- The city in three depths: glowing, coral, plum. None as dark as the ink around the things one flies past: they were as loud
-- as the actors in front of them and looked like wallpaper. The ships on the water keep the ink.
local FAR, MID, NEAR, INK = rgb(0xF68A4E), rgb(0xDB6A58), rgb(0x9A5570), rgb(0x0C2C48)
local WINDOW = rgb(0xFFE07A)
-- Teeth, eyes and faces of the giant ones, seen through the evening air.
local TOOTH, SKIN, MIST = rgb(0xF9D3A4), rgb(0xB56A7E), rgb(0xEC8C6A)
-- A cloud from its cold side to its edge in the light.
local COLD, HALF, WARM, EDGE = rgb(0xC96A68), rgb(0xEE8058), rgb(0xFFA868), rgb(0xFFE3A0)

-- Those far behind: pale, as the air has made them.
local PALE = { rgb(0x6FC9C4), rgb(0xFFB27A), rgb(0xFFCB8E), rgb(0xFFF0C4) }

local SUN = 285 -- where it sets

local function smooth(from: number, to: number, x: number): number
	local u = clamp((x - from) / (to - from), 0, 1)
	return u * u * (3 - 2 * u)
end

-- ─── Clouds: cauliflowers of smoke, one light on all of their balls ─────────────────────
local function dome(
	c: any,
	rng: any,
	az: number,
	el: number,
	x: number,
	y: number,
	w: number,
	h: number,
	far: number
)
	local puffs = {}
	local count = clamp(floor(w * 1.2), 12, 34)
	for i = 1, count do
		local a = rad(rng:Float(-8, 188))
		local out = if i < count * 0.6 then rng:Float(0.82, 1) else rng:Float(0.1, 0.72)
		local r = w * (if out > 0.8 then rng:Float(0.09, 0.18) else rng:Float(0.2, 0.3))
		table.insert(puffs, { x + cos(a) * (w * 0.5 - r * 0.5) * out, y + max(sin(a), 0) * (h - r) * out, r })
	end
	table.insert(puffs, { x, y + h * 0.1, w * 0.36 })
	-- The light comes from the side where the sun sets.
	local side = if sin(rad(SUN - az)) >= 0 then 1 else -1
	for index, pass in
		{
			{ 0, 0, 1, COLD },
			{ 0.1, 0.05, 0.94, HALF },
			{ 0.2, 0.14, 0.84, WARM },
			{ 0.3, 0.26, 0.64, EDGE },
		}
	do
		local colour = if far > 0.5 then PALE[index] else pass[4] :: Color3
		for _, p in puffs do
			local up = (p[2] - y) / h
			local lit = (p[1] - x) / w * side
			if index == 1 or lit + up * 0.45 > -0.2 + (index - 2) * 0.24 then
				local a, e = c:At(az, el, p[1] + pass[1] * p[3] * side, p[2] + pass[2] * p[3])
				c:Disc(a, e, p[3] * pass[3], colour)
			end
		end
	end
end

local function smoke(c: any, rng: any, az: number, el: number, wide: number, high: number, far: number)
	local lean = rng:Float(-0.14, 0.14)
	dome(c, rng, az, el, wide * lean, high * 0.44, wide * 0.54, high * 0.56, far)
	dome(c, rng, az, el, wide * (lean - 0.22), high * 0.28, wide * 0.44, high * 0.42, far)
	dome(c, rng, az, el, wide * (lean + 0.24), high * 0.2, wide * 0.48, high * 0.44, far)
	dome(c, rng, az, el, -wide * 0.3, 0, wide * 0.5, high * 0.34, far)
	dome(c, rng, az, el, wide * 0.32, -high * 0.02, wide * 0.44, high * 0.28, far)
end

-- ─── The city ───────────────────────────────────────────────────────────────────────────
-- One row of houses all around. { low, high, wide }: heights and widths in degrees; `lit`: share of windows with light.
local function city(c: any, rng: any, o: any)
	local az = 0
	while az < 360 do
		local w = rng:Float(o.wide[1], o.wide[2])
		-- Heaps: the city has centres and quiet quarters.
		local heap = 0.5 + 0.5 * sin(rad(az * o.heaps + o.seed * 70))
		local h = o.low + (o.high - o.low) * (0.25 + 0.75 * heap) * rng:Float(0.35, 1) ^ 1.3
		local a, foot = az + w / 2, -6
		local kind = rng:Int(1, 7)
		local half = w * 0.47
		c:Fill({ a - half, foot, a + half, foot, a + half, h, a - half, h }, o.colour)
		local top = h
		if kind == 1 then -- steps
			c:Fill({
				a - half * 0.66,
				h,
				a + half * 0.66,
				h,
				a + half * 0.66,
				h + w * 0.4,
				a - half * 0.66,
				h + w * 0.4,
			}, o.colour)
			c:Fill({
				a - half * 0.3,
				h,
				a + half * 0.3,
				h,
				a + half * 0.3,
				h + w * 0.75,
				a - half * 0.3,
				h + w * 0.75,
			}, o.colour)
			top = h + w * 0.75
		elseif kind == 2 then -- a slanted roof
			c:Fill({ a - half, h, a + half, h, a + half, h + w * 0.6 }, o.colour)
		elseif kind == 3 then -- a dome
			c:Oval(a, h, half * 0.8, half * 0.9, o.colour)
			top = h + half * 0.9
		elseif kind == 4 then -- a tank for water on legs
			c:Fill({
				a - half * 0.5,
				h + w * 0.18,
				a + half * 0.5,
				h + w * 0.18,
				a + half * 0.5,
				h + w * 0.55,
				a,
				h + w * 0.8,
				a - half * 0.5,
				h + w * 0.55,
			}, o.colour)
			c:Line({ a - half * 0.35, h, a - half * 0.35, h + w * 0.3 }, w * 0.07, o.colour)
			c:Line({ a + half * 0.35, h, a + half * 0.35, h + w * 0.3 }, w * 0.07, o.colour)
		elseif kind == 5 then -- a pointed one
			c:Fill({ a - half, h, a + half, h, a, h + w * 1.2 }, o.colour)
			top = h + w * 1.2
		end
		if o.masts and kind <= 3 and h > o.high * 0.45 then
			c:Line({ a, top, a, top + w * 0.9 }, 0.12, o.colour)
			c:Glow(a, top + w * 0.9, 1.3, 1.3, FIRE, 0.8, true)
			c:Disc(a, top + w * 0.9, 0.2, rgb(0xFF4A3A))
		end
		-- Windows: whole floors are up late, others sleep.
		local step = o.window
		for y = 0.2, h - step * 0.7, step * 1.25 do
			local awake = o.lit * (0.35 + 1.3 * rng:Float(0, 1) ^ 2)
			local columns = max(1, floor(half * 2 / step - 0.4))
			for k = 1, columns do
				if rng:Float(0, 1) < awake then
					local x = a + (k - (columns + 1) / 2) * step
					local s = step * 0.29
					c:Fill(
						{ x - s, y, x + s, y, x + s, y + step * 0.74, x - s, y + step * 0.74 },
						if k % 4 == 0 then CREAM else WINDOW,
						o.light
					)
				end
			end
		end
		az += w * rng:Float(0.92, 1.12)
	end
end

-- ─── The giant ones ─────────────────────────────────────────────────────────────────────
-- Somebody round in a suit of cardboard, 1 high from the water to the hood. o = { ears, back, tail, face, holds, flip }
local function giant(c: any, az: number, el: number, size: number, o: any)
	local flip = if o.flip then -1 else 1
	local body, rim, fur = o.colour or NEAR, o.rim or FIRE, o.fur or SKIN
	local function shape(points: { number }, colour: Color3, dx: number?, dy: number?)
		local moved = {}
		for k = 1, #points, 2 do
			moved[k], moved[k + 1] = (points[k] * flip + (dx or 0)) * size, (points[k + 1] + (dy or 0)) * size
		end
		c:Shape(az, el, moved, colour)
	end
	local function oval(
		x: number,
		y: number,
		w: number,
		h: number,
		colour: Color3,
		alpha: number?,
		dx: number?,
		dy: number?
	)
		local a, e = c:At(az, el, (x * flip + (dx or 0)) * size, (y + (dy or 0)) * size)
		c:Oval(a, e, w * size, h * size, colour, alpha)
	end
	local toSun = if sin(rad(SUN - az)) >= 0 then 1 else -1
	-- Twice: once in the light of the sun, a little to its side; once dark in front of it.
	for _, pass in { { rim, 0.022 * toSun, 0.012 }, { body, 0, 0 } } do
		local colour, dx, dy = pass[1], pass[2], pass[3]
		-- A tail that comes out of the water, with a row of cardboard on it.
		if o.tail ~= false then
			shape({
				0.2,
				0.06,
				0.52,
				0.02,
				0.74,
				0.16,
				0.84,
				0.42,
				0.78,
				0.62,
				0.74,
				0.42,
				0.62,
				0.26,
				0.4,
				0.22,
				0.2,
				0.34,
			}, colour, dx, dy)
			for k = 0, 2 do
				local x, y = 0.56 + k * 0.12, 0.2 + k * 0.13
				shape({ x - 0.05, y - 0.02, x + 0.08, y + 0.06, x - 0.02, y + 0.17 }, colour, dx, dy)
			end
		end
		oval(0, 0.3, 0.36, 0.42, colour, 1, dx, dy)
		oval(-0.2, 0.06, 0.2, 0.18, colour, 1, dx, dy)
		oval(0.2, 0.06, 0.2, 0.18, colour, 1, dx, dy)
		if o.back == "spines" then
			for k = 0, 5 do
				local a = rad(78 - k * 26)
				local x, y = 0.02 + cos(a) * 0.36, 0.36 + sin(a) * 0.46
				local long = 0.2 + 0.1 * sin(k / 5 * math.pi)
				local ox, oy = cos(a - 0.1), sin(a - 0.1)
				shape(
					{ x - oy * 0.1, y + ox * 0.1, x + ox * long, y + oy * long, x + oy * 0.1, y - ox * 0.1 },
					colour,
					dx,
					dy
				)
			end
		elseif o.back == "wings" then
			for side = -1, 1, 2 do
				shape({
					side * 0.22,
					0.5,
					side * 0.62,
					0.86,
					side * 0.92,
					0.72,
					side * 0.8,
					0.6,
					side * 0.84,
					0.44,
					side * 0.66,
					0.44,
					side * 0.62,
					0.28,
					side * 0.46,
					0.34,
					side * 0.3,
					0.2,
				}, colour, dx, dy)
			end
		end
		-- Head, and the box on it.
		oval(0, 0.76, 0.34, 0.27, colour, 1, dx, dy)
		shape({ -0.38, 0.72, -0.37, 1.02, -0.31, 1.07, 0.31, 1.07, 0.37, 1.02, 0.38, 0.72 }, colour, dx, dy)
		if o.ears == "cat" then
			shape({ -0.33, 1.02, -0.12, 1.05, -0.27, 1.27 }, colour, dx, dy)
			shape({ 0.33, 1.02, 0.12, 1.05, 0.27, 1.27 }, colour, dx, dy)
		elseif o.ears == "long" then
			shape({ -0.24, 1.02, -0.06, 1.04, -0.06, 1.4, -0.16, 1.56, -0.26, 1.42 }, colour, dx, dy)
			shape({ 0.06, 1.04, 0.24, 1.02, 0.44, 1.3, 0.46, 1.5, 0.32, 1.46 }, colour, dx, dy)
		elseif o.ears == "horns" then
			shape({ -0.32, 0.98, -0.16, 1.05, -0.3, 1.3, -0.5, 1.36, -0.42, 1.18 }, colour, dx, dy)
			shape({ 0.32, 0.98, 0.16, 1.05, 0.3, 1.3, 0.5, 1.36, 0.42, 1.18 }, colour, dx, dy)
		elseif o.ears == "crest" then
			for k = -2, 2 do
				shape(
					{ k * 0.12 - 0.07, 1.04, k * 0.12 + 0.07, 1.04, k * 0.15, 1.22 + 0.1 * (2 - abs(k)) },
					colour,
					dx,
					dy
				)
			end
		end
		-- Arms: up, or around what it holds.
		if o.holds then
			shape({ -0.3, 0.5, -0.44, 0.34, -0.3, 0.26, -0.08, 0.4, -0.12, 0.48 }, colour, dx, dy)
			shape({ 0.3, 0.5, 0.44, 0.34, 0.3, 0.26, 0.08, 0.4, 0.12, 0.48 }, colour, dx, dy)
		else
			shape({ -0.28, 0.46, -0.32, 0.6, -0.56, 0.72, -0.64, 0.64, -0.54, 0.54 }, colour, dx, dy)
			shape({ 0.28, 0.46, 0.32, 0.6, 0.56, 0.72, 0.64, 0.64, 0.54, 0.54 }, colour, dx, dy)
		end
	end
	-- The mouth of the box, with teeth cut out by scissors; in it the face of the one who wears it.
	oval(0, 0.77, 0.28, 0.17, fur)
	for k = -3, 3 do
		shape({ k * 0.085 - 0.043, 0.97, k * 0.085 + 0.043, 0.97, k * 0.085, 0.87 }, TOOTH)
	end
	-- Two eyes painted on the box, each looks somewhere else.
	for side = -1, 1, 2 do
		oval(side * 0.17, 1.02, 0.055, 0.05, TOOTH)
		oval(side * 0.17 + 0.016, 1.015 + side * 0.012, 0.022, 0.024, body)
	end
	for side = -1, 1, 2 do
		if o.face == "asleep" then
			local a, e = c:At(az, el, side * 0.12 * size, 0.79 * size)
			c:Arc(a, e, 0.05 * size, 0.02 * size, 200, 340, TOOTH)
		else
			oval(side * 0.12, 0.79, 0.056, 0.066, TOOTH)
			oval(side * 0.12 + 0.012 * toSun, 0.785, 0.032, 0.044, body)
			oval(side * 0.12 + 0.024, 0.805, 0.012, 0.014, TOOTH)
		end
		oval(side * 0.2, 0.715, 0.045, 0.026, rgb(0xFF7A5A), 0.8)
	end
	oval(0, 0.7, 0.026, 0.024, rgb(0xFF7A5A))
	if o.belly ~= false then
		oval(0, 0.28, 0.2, 0.24, fur, 0.9)
		for k = 0, 2 do -- stripes of tape
			shape(
				{ -0.17, 0.2 + k * 0.1, 0.17, 0.2 + k * 0.1, 0.16, 0.222 + k * 0.1, -0.16, 0.222 + k * 0.1 },
				body
			)
		end
	end
	if o.holds == "train" then
		-- Three wagons, held like a cob of corn.
		for k = -1, 1 do
			local x = k * 0.27
			shape({ x - 0.125, 0.36, x + 0.125, 0.36, x + 0.125, 0.5, x - 0.125, 0.5 }, FIRE)
			for w = -1, 1 do
				shape({
					x + w * 0.075 - 0.026,
					0.42,
					x + w * 0.075 + 0.026,
					0.42,
					x + w * 0.075 + 0.026,
					0.475,
					x + w * 0.075 - 0.026,
					0.475,
				}, TOOTH)
			end
		end
		oval(-0.22, 0.42, 0.075, 0.08, body)
		oval(0.22, 0.42, 0.075, 0.08, body)
	elseif o.holds == "ring" then
		-- A swim ring: the sea is deep.
		oval(0, 0.16, 0.46, 0.12, TOOTH)
		for k = -2, 2 do
			shape(
				{ k * 0.19 - 0.05, 0.08, k * 0.19 + 0.04, 0.08, k * 0.19 + 0.05, 0.25, k * 0.19 - 0.04, 0.25 },
				FIRE
			)
		end
		oval(-0.2, 0.32, 0.075, 0.08, body)
		oval(0.2, 0.32, 0.075, 0.08, body)
	end
end

-- A helicopter: a bean with a glass nose, and its lamp.
local function copter(
	c: any,
	az: number,
	el: number,
	size: number,
	way: number,
	colour: Color3,
	lamp: number?
)
	if lamp then
		for k = 1, 3 do
			local wide = (0.34 + k * 0.16) * lamp * 0.3
			c:Shape(az, el, {
				-0.1 * size,
				0,
				0.1 * size,
				0,
				way * lamp * 0.35 + wide,
				-lamp,
				way * lamp * 0.35 - wide,
				-lamp,
			}, CREAM, 0.13)
		end
	end
	c:Shape(az, el, {
		0,
		0.18 * size,
		-way * 1.5 * size,
		0.24 * size,
		-way * 1.62 * size,
		0.56 * size,
		-way * 1.76 * size,
		0.56 * size,
		-way * 1.7 * size,
		0.08 * size,
		0,
		-0.2 * size,
	}, colour)
	c:Oval(az, el, 0.62 * size, 0.42 * size, colour)
	local a, e = c:At(az, el, way * 0.3 * size, 0.06 * size)
	c:Oval(a, e, 0.27 * size, 0.24 * size, WINDOW)
	c:Shape(az, el, {
		-0.05 * size,
		0.3 * size,
		0.05 * size,
		0.3 * size,
		0.05 * size,
		0.62 * size,
		-0.05 * size,
		0.62 * size,
	}, colour)
	c:Shape(az, el, {
		-1.25 * size,
		0.58 * size,
		1.25 * size,
		0.7 * size,
		1.25 * size,
		0.76 * size,
		-1.25 * size,
		0.66 * size,
	}, colour, 0.85)
	c:Shape(az, el, {
		-0.5 * size,
		-0.52 * size,
		0.55 * size,
		-0.52 * size,
		0.55 * size,
		-0.45 * size,
		-0.5 * size,
		-0.45 * size,
	}, colour)
end

return {
	Turn = 0.1,

	Paint = function(c: any, look: any, rng: any)
		c:Sweep({
			{ -90, rgb(0x04283F) },
			{ -46, rgb(0x0A4C68) },
			{ -12, rgb(0x1C8494) },
			{ -3, rgb(0xF2502A) },
			{ 5, FIRE },
			{ 14, GOLD },
			{ 24, CREAM },
			{ 34, MINT },
			{ 47, AQUA },
			{ 66, TEAL },
			{ 84, NIGHT },
			{ 90, NIGHT },
		})

		Brushes.stars(c, rng, floor(260 * max(look.stars, 0.2) / 0.3), 48)

		-- ─── The rays of the sun, over the whole sky ────────────────────────────────
		local sx, sy, sz = Brushes.way(SUN, -4)
		local rx, rz = -sz, sx -- to the right of it, level
		local flat = math.sqrt(rx * rx + rz * rz)
		rx, rz = rx / flat, rz / flat
		local ux, uy, uz = -rz * sy, rz * sx - rx * sz, rx * sy
		c:Field(-4, 90, 0.5, function(az, el)
			local x, y, z = Brushes.way(az, el)
			local along = x * sx + y * sy + z * sz
			local turn = math.atan2(x * ux + y * uy + z * uz, x * rx + z * rz)
			local ray = smooth(-0.12, 0.12, sin(turn * 15 + 0.6))
			local far = math.deg(math.acos(clamp(along, -1, 1)))
			local light = ray * (0.34 * exp(-far / 70) + 0.07)
			return 1, 0.93, 0.7, light * smooth(-4, 2, el) * smooth(76, 44, el)
		end)
		-- And it itself, half in the sea.
		c:Glow(SUN, 4, 60, 40, rgb(0xFFF0B0), 0.7)
		c:Disc(SUN, 3, 25, rgb(0xFFF3BE), 0.45)
		c:Disc(SUN, 3, 21.5, rgb(0xFFF8D8))
		c:Disc(SUN, 3, 20, rgb(0xFFDF6E))

		-- ─── Clouds ─────────────────────────────────────────────────────────────────
		for i = 1, 8 do
			smoke(c, rng, i * 45 + rng:Float(-8, 8), rng:Float(8, 14), rng:Float(16, 24), rng:Float(9, 14), 1)
		end
		for i = 0, 4 do
			smoke(
				c,
				rng,
				20 + i * 72 + rng:Float(-9, 9),
				rng:Float(-2, 5),
				rng:Float(32, 42),
				rng:Float(36, 50),
				0
			)
		end
		-- High up long torn ones, lit from below.
		for i = 1, 16 do
			local az, el, long = i * 22.5 + rng:Float(-8, 8), rng:Float(40, 70), rng:Float(12, 26)
			local bend, tilt = rng:Float(-3, 3), rng:Float(-10, 10)
			for strand = 0, 2 do
				local points = {}
				local thick = rng:Float(0.5, 1.2) * (1 - strand * 0.22)
				for side = 1, -1, -2 do
					for k = 0, 14 do
						local u = if side == 1 then k / 14 else 1 - k / 14
						local w = sin(u * math.pi) ^ 0.7
						table.insert(points, (u - 0.5) * long * (1 - strand * 0.24) + strand * 2.2)
						table.insert(points, bend * w + side * thick * w - strand * 1.3)
					end
				end
				c:Shape(az, el, points, ({ HALF, WARM, EDGE })[strand + 1], 0.8, tilt)
			end
		end

		-- ─── The city and the giant ones, one behind the other ──────────────────────
		city(c, rng, {
			seed = 1,
			heaps = 4,
			low = 3,
			high = 15,
			wide = { 2, 4.4 },
			colour = FAR,
			lit = 0.34,
			window = 0.62,
			light = 0.55,
		})
		giant(
			c,
			318,
			-3,
			27,
			{ colour = MID, rim = GOLD, fur = MIST, ears = "horns", back = "wings", tail = false }
		)
		giant(
			c,
			62,
			-3,
			25,
			{ colour = MID, rim = GOLD, fur = MIST, ears = "crest", back = "spines", flip = true }
		)
		giant(c, 184, -3, 24, { colour = MID, rim = GOLD, fur = MIST, ears = "long", back = "spines" })
		city(c, rng, {
			seed = 4,
			heaps = 5,
			low = 2,
			high = 12,
			wide = { 2.6, 5.4 },
			colour = MID,
			lit = 0.42,
			window = 0.8,
			light = 0.85,
			masts = true,
		})

		-- ─── Searchlights ───────────────────────────────────────────────────────────
		for i = 1, 13 do
			local az = i * 27.7 + rng:Float(-7, 7)
			local long, lean = rng:Float(48, 78), rng:Float(-24, 24)
			local lx, ly = sin(rad(lean)), cos(rad(lean))
			for k = 0, 7 do
				local far = long * (0.3 + 0.1 * k)
				local wide = far * 0.075
				c:Shape(az, 2, {
					-0.3,
					0,
					0.3,
					0,
					lx * far + ly * wide,
					ly * far - lx * wide,
					lx * far - ly * wide,
					ly * far + lx * wide,
				}, rgb(0xFFF6C8), 0.05)
			end
			c:Glow(az, 2.4, 2.6, 2.2, rgb(0xFFF6C8), 0.9)
		end

		giant(c, 26, -4, 33, { ears = "cat", back = "spines", holds = "train" })
		giant(c, 118, -4, 30, { ears = "long", back = "wings", tail = false, flip = true })
		giant(c, 226, -4, 34, { ears = "horns", back = "spines", holds = "ring", flip = true })
		giant(c, 286, -3, 25, { ears = "cat", back = "spines", rim = GOLD })
		city(c, rng, {
			seed = 2,
			heaps = 6,
			low = 1.5,
			high = 12.5,
			wide = { 2.8, 6 },
			colour = NEAR,
			lit = 0.36,
			window = 1,
			light = 0.7,
			masts = true,
		})

		-- ─── The sea ────────────────────────────────────────────────────────────────
		do
			local el, size = -3.2, 0.8
			local row = 0
			while el > -80 do
				row += 1
				local deep = smooth(-3, -48, el)
				local crest = rgb(0x2FA7AE):Lerp(rgb(0x0C5876), deep)
				c:Ridge({
					top = Brushes.bank(
						rng,
						max(9, floor(360 * cos(rad(el)) / (size * 4.4))),
						el - size * 0.5,
						el + size * 0.55
					),
					low = max(el - size * 3.6, -90),
					colour = crest,
					below = rgb(0x14748A):Lerp(rgb(0x05304A), deep),
					fade = size * 2.2,
					line = clamp(size * 0.13, 0.1, 0.55),
					ink = rgb(0xBFF3E2):Lerp(rgb(0x3FA9B8), smooth(-3, -30, el)),
				})
				el -= size * 1.5
				size *= 1.2
			end
		end
		-- The sun on the water, and the lamps of the city.
		for i = 1, 240 do
			local t = i / 240
			local el = -3.4 - 44 * t ^ 1.5
			local spread = 5 + 17 * t
			local az = SUN + rng:Float(-1, 1) * spread
			local size = 0.4 + 2.1 * t
			c:Oval(
				az,
				el,
				size * rng:Float(0.9, 2.2),
				size * 0.16,
				if i % 3 == 0 then CREAM else GOLD,
				0.92 - 0.4 * t
			)
		end
		for i = 1, 260 do
			local az, el = rng:Float(0, 360), -3.6 - 9 * rng:Float(0, 1) ^ 2
			c:Oval(az, el, rng:Float(0.3, 0.8), 0.11, if i % 2 == 0 then WINDOW else FIRE, 0.75)
		end
		-- Ships that go home, each with its lamps.
		for i = 1, 16 do
			local az, el = i * 22.5 + rng:Float(-8, 8), rng:Float(-34, -8)
			local size = 0.8 + 0.075 * -el
			local way = if i % 2 == 0 then 1 else -1
			c:Oval(az, el - size * 0.5, size * 2.2, size * 0.24, rgb(0xBFF3E2), 0.8)
			c:Shape(
				az,
				el,
				{ -1.5 * way, 0.1, 1.9 * way, 0.25, 1.35 * way, -0.55, -1.2 * way, -0.55 },
				INK,
				1,
				0,
				size
			)
			c:Shape(
				az,
				el,
				{ -0.9 * way, 0.1, 0.5 * way, 0.15, 0.5 * way, 0.8, -0.9 * way, 0.8 },
				rgb(0xFFF1D0),
				1,
				0,
				size
			)
			c:Shape(
				az,
				el,
				{ -0.5 * way, 0.8, 0 * way, 0.8, 0.06 * way, 1.5, -0.46 * way, 1.5 },
				FIRE,
				1,
				0,
				size
			)
			for k = 0, 2 do
				local a, e = c:At(az, el, way * (-0.6 + k * 0.42) * size, 0.48 * size)
				c:Disc(a, e, 0.13 * size, FIRE)
			end
		end

		-- ─── Helicopters ────────────────────────────────────────────────────────────
		for i = 1, 15 do
			local az, el = i * 24 + rng:Float(-8, 8), rng:Float(14, 46)
			local size = rng:Float(0.8, 2)
			copter(
				c,
				az,
				el,
				size,
				if i % 2 == 0 then 1 else -1,
				if i % 3 == 0 then MID else NEAR,
				if i % 2 == 0 then size * 7 else nil
			)
		end
	end,
}
