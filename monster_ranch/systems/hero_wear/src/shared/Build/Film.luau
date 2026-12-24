--!native
--!optimize 2
--[[
	Film: black strips with holes along both sides and pictures in between, black satin with one hard light, and a cat that runs, a
	twelfth of a second farther in every picture. What hangs on her moves in steps, as the pictures come.

		Film.step(t, rate = 12) -> t       time that stands, and stands somewhere else: for anything in a `move`
		Film.held(own, key, value, s, rate = 12) -> value      a value that is only looked at so often: a spring that moves in pictures
		Film.cat(phase) -> fn(u, v) -> 0 nothing | 1 cat | 2 its eye      one step of its run (0..1); u -1 .. 1 ahead, v -0.55 .. 0.65
		Film.strip(w, { path, up, wide = 0.4, picture?, first = 0, back = false }) -> Shape      a strip along `path`, looks to `up`;
		                       picture = fn(n) -> fn(u, v) -> number (the cat when nothing is said), first = the number of the first one
		Film.print(w, { u, v, wide, picture, first }) -> over      the same as paint: u along, v across (0 = the middle), in studs
		Film.on(w, shape, over)            the last word on every point: over(x, y, z, nx, ny, nz, old) -> colour
		Film.satin(w, shape, colour, o?)   the light of old films: one white streak down every fold, a thin grey edge beside it.
		                                   o = { at = degrees of the light, wide = 0.16 }
		Film.tone(colour) -> colour        the shade: less light, never another colour. For tones.tint
		Film.scratch(w) -> fn(u, v) -> boolean      a thin line straight down, here and there
		Film.bow(w, { size = 1, colour, line = colour of its pleats }) -> Shape      a tied bow around its knot, looks to -Z, 0.72 wide
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Colour = require(ReplicatedStorage.Packages.Shape).Colour
local Small = require(ReplicatedStorage.Systems.HeroHair.Build.Small)
type Any = any
type Over = (number, number, number, number, number, number, number) -> number
local floor, abs, sin, cos, min, max, clamp, rad =
	math.floor, math.abs, math.sin, math.cos, math.min, math.max, math.clamp, math.rad

local Film = {}
Film.MANY = 12 -- pictures until the cat is where it began

function Film.step(t: number, rate: number?): number
	local r = rate or 12
	return floor(t * r) / r
end

function Film.held(own: Any, key: string, value: number, s: Any, rate: number?): number
	local now = floor(s.time * (rate or 12))
	if own[key .. "@"] ~= now then
		own[key .. "@"], own[key .. "="] = now, value
	end
	return own[key .. "="]
end

local tones: { [number]: number } = {}
function Film.tone(colour: number): number
	local out = tones[colour]
	if not out then
		local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
		local grey = 0.3 * r + 0.59 * g + 0.11 * b
		-- (Halfway to grey: shade has no colour here. White stays light, black goes on being black.)
		local k = if grey > 200 then 0.8 elseif grey > 90 then 0.62 else 0.55
		local function one(v: number): number
			return clamp(floor((v * 0.6 + grey * 0.4) * k + 0.5), 0, 255)
		end
		out = one(r) * 65536 + one(g) * 256 + one(b)
		tones[colour] = out
	end
	return out
end

function Film.on(w: Any, shape: Any, over: Over)
	w.Cut.split(shape, function()
		return 1
	end, over)
end

-- ── The cat ──
local TURN = 2 * math.pi
local cats: { [number]: any } = {}
function Film.cat(phase: number): (number, number) -> number
	local key = floor(phase * 48 + 0.5) % 48
	local found = cats[key]
	if found then
		return found
	end
	local a = key / 48 * TURN
	local rods: { { number } } = {}
	local function rod(x0: number, y0: number, x1: number, y1: number, r0: number, r1: number)
		local dx, dy = x1 - x0, y1 - y0
		table.insert(rods, { x0, y0, dx, dy, max(dx * dx + dy * dy, 1e-6), r0, r1 - r0 })
	end
	-- Stretched out, then drawn together: the whole cat is one spring.
	local long, up = 0.09 * sin(a), 0.07 * cos(a)
	local fx, hx = 0.33 + long, -0.36 - long
	rod(hx, 0.02 + up, 0, 0.08 + up - long * 0.6, 0.2, 0.175)
	rod(0, 0.08 + up - long * 0.6, fx, 0.06 + up, 0.175, 0.19)
	local function leg(x: number, swing: number, knee: number)
		local s = rad(swing)
		local kx, ky = x + 0.2 * sin(s), -0.06 + up - 0.2 * cos(s)
		local b = s + knee
		rod(x, -0.02 + up, kx, ky, 0.095, 0.07)
		rod(kx, ky, kx + 0.21 * sin(b), ky - 0.21 * cos(b), 0.07, 0.055)
	end
	leg(fx - 0.02, 62 * sin(a), 0.35)
	leg(fx - 0.1, 62 * sin(a + 0.75), 0.35)
	leg(hx + 0.04, -62 * sin(a + 0.3), -0.45)
	leg(hx + 0.1, -62 * sin(a + 1.05), -0.45)
	local ty = 0.32 + 0.12 * sin(a + 2)
	rod(hx - 0.12, 0.1 + up, hx - 0.32, ty, 0.07, 0.065)
	rod(hx - 0.32, ty, hx - 0.36, ty + 0.24, 0.065, 0.05)
	local cx, cy = fx + 0.2, 0.27 + up * 0.6
	rod(cx, cy, cx + 0.03, cy, 0.2, 0.19)
	rod(cx - 0.1, cy + 0.12, cx - 0.14, cy + 0.27, 0.085, 0.015)
	rod(cx + 0.1, cy + 0.12, cx + 0.12, cy + 0.27, 0.085, 0.015)
	local function cat(u: number, v: number): number
		if u < -1.1 or u > 1.1 or v < -0.62 or v > 0.72 then
			return 0
		end
		if ((u - cx - 0.09) ^ 2 + ((v - cy - 0.02) / 1.4) ^ 2) < 0.0026 then
			return 2
		end
		for i = 1, #rods do
			local r = rods[i]
			local px, py = u - r[1], v - r[2]
			local t = clamp((px * r[3] + py * r[4]) / r[5], 0, 1)
			local d = (px - r[3] * t) ^ 2 + (py - r[4] * t) ^ 2
			local thick = r[6] + r[7] * t
			if d < thick * thick then
				return 1
			end
		end
		return 0
	end
	cats[key] = cat
	return cat
end

function Film.scratch(_: Any): (number, number) -> boolean
	return function(u: number, v: number): boolean
		local k = floor(u / 0.23)
		local h = sin(k * 91.7) * 4375.85
		h -= floor(h)
		return h > 0.62
			and abs(u - (k + h) * 0.23 - 0.006 * sin(v * 9)) < 0.0045
			and sin(v * 3 + h * 40) > -0.2
	end
end

-- Colours of a print: black film, white holes, pictures in warm light.
function Film.print(w: Any, o: Any): Over
	local c = w.colours
	local wide, first, uv = o.wide or 0.4, o.first or 0, o.uv
	local film, hole = c.main, c.second
	local light, dim = Colour.mix(c.second, c.glow, 0.5), Colour.mix(c.second, c.accent, 0.3)
	local rim = wide * 0.31 -- half as high as a picture
	local long = o.long or wide * 0.78 -- how long one picture is
	local every = long / 4
	local many = o.pictures or Film.MANY
	local far = w.far
	return function(x, y, z, _, _, _, old)
		local u, v = uv(x, y, z)
		if not u then
			return old
		end
		local n = floor(u / long)
		local p = u / long - n - 0.5
		local q = v / rim
		if abs(q) < 1 then
			if abs(p) > 0.44 then
				return if far then w.ink else film
			elseif far then
				-- (From afar a cat is a dark spot in a bright window.)
				return if (p / 0.26) ^ 2 + (q / 0.42) ^ 2 < 1 then w.ink else light
			end
			local pic = if o.picture then o.picture(n + first) else Film.cat(((n + first) % many) / many)
			local size = rim * 0.86
			local got = pic(p * long / size, (v + 0.06 * rim) / size)
			if got == 1 then
				return w.ink
			elseif got > 1 then
				return hole
			end
			-- The ground it runs on, and corners that are darker, as every lamp has them.
			if q < -0.7 then
				return dim
			end
			return if (p * 2) ^ 4 + q ^ 4 > 0.86 then dim else light
		end
		if far then
			return if abs(abs(q) - 1.32) < 0.13 then hole else film
		end
		-- The holes: square, round at the corners.
		local e = (u / every - floor(u / every) - 0.5) * every
		local f = abs(v) - wide * 0.413
		return if max(abs(e) - every * 0.24, abs(f) - wide * 0.045) < 0 then hole else film
	end
end

function Film.strip(w: Any, o: Any): Any
	local wide, N = o.wide or 0.4, if w.far then 3 else o.rows or 8
	local line = w.Lock.along(if #o.path > 2 then w.Lock.soft(o.path, 6) else o.path, N + 1)
	local way, side, up = {}, {}, {}
	local thick = o.thick or 0.03
	for i = 1, N + 1 do
		way[i] = (line[min(i + 1, N + 1)] - line[max(i - 1, 1)]).Unit
		local u = if type(o.up) == "function" then o.up((i - 1) / N) else o.up
		side[i] = way[i]:Cross(u).Unit
		up[i] = side[i]:Cross(way[i])
	end
	local shape = w.Shape.new()
	local front, behind = shape:Part("lathe"), shape:Part("lathe")
	local film = w.colours.main
	local A = {}
	for i = 1, N + 1 do
		A[i] = {}
		for k, one in { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } } do
			local p = line[i] + side[i] * (one[1] * wide / 2) + up[i] * (one[2] * thick / 2)
			A[i][k] = shape:Vertex(p.X, p.Y, p.Z)
		end
	end
	for i = 1, N do
		local a, b = A[i], A[i + 1]
		shape:Quad(a[1], a[2], b[2], b[1], film, 0.35, front)
		shape:Quad(a[3], a[4], b[4], b[3], film, 0.35, behind)
		shape:Quad(a[2], a[3], b[3], b[2], film, 0.35, front)
		shape:Quad(a[4], a[1], b[1], b[4], film, 0.35, front)
	end
	local a, b = A[1], A[N + 1]
	shape:Quad(a[4], a[3], a[2], a[1], film, 0.35, front)
	shape:Quad(b[1], b[2], b[3], b[4], film, 0.35, front)
	-- Where on the strip a place lies: along it, across it.
	local far = {}
	far[1] = 0
	for i = 1, N do
		far[i + 1] = far[i] + (line[i + 1] - line[i]).Magnitude
	end
	local function uv(x: number, y: number, z: number): (number, number)
		local near, u, v = 9e9, 0, 0
		for i = 1, N do
			local p, d = line[i], line[i + 1] - line[i]
			local dx, dy, dz = x - p.X, y - p.Y, z - p.Z
			local own = far[i + 1] - far[i]
			local t = clamp((dx * d.X + dy * d.Y + dz * d.Z) / (own * own), 0, 1)
			local ex, ey, ez = dx - d.X * t, dy - d.Y * t, dz - d.Z * t
			local e = ex * ex + ey * ey + ez * ez
			if e < near then
				near, u, v = e, far[i] + own * t, ex * side[i].X + ey * side[i].Y + ez * side[i].Z
			end
		end
		return u, v
	end
	Film.on(
		w,
		shape,
		Film.print(w, { uv = uv, wide = wide, long = o.long, picture = o.picture, first = o.first })
	)
	return shape
end

function Film.satin(w: Any, shape: Any, colour: number, options: Any?)
	if w.far then
		return
	end
	local o: Any = options or {}
	local a = rad(o.at or 38)
	local lx, ly, lz = sin(a) * 0.86, 0.36, -cos(a) * 0.86
	local wide = o.wide or 0.16
	local cut = w.Cut
	local bright = Colour.mix(colour, 0xFFFFFF, 0.92)
	local edge, back = Colour.mix(colour, w.colours.accent, 0.55), Colour.mix(colour, w.colours.accent, 0.34)
	-- (The light sits where the cloth turns towards the lamp; on the other side a second, dull one comes from the ground.)
	cut.split(shape, function(_, _, _, x, y, z)
		return (wide * 0.55 - abs(x * -0.92 + y * -0.25 + z * 0.28 - 0.62)) * 0.3
	end, back)
	cut.split(shape, function(_, _, _, x, y, z)
		return (wide - abs(x * lx + y * ly + z * lz - 0.8)) * 0.3
	end, edge)
	cut.split(shape, function(_, _, _, x, y, z)
		return (wide * 0.5 - abs(x * lx + y * ly + z * lz - 0.84)) * 0.3
	end, bright)
end

function Film.bow(w: Any, o: Any): Any
	local k, colour = o.size or 1, o.colour
	local shape = w.Shape.new()
	for side = 1, -1, -2 do
		local wing = w.Loft.make({
			{ 0.02 * k, 0.05 * k, 0.05 * k },
			{ 0.09 * k, 0.085 * k, 0.065 * k },
			{ 0.22 * k, 0.17 * k, 0.085 * k },
			{ 0.33 * k, 0.21 * k, 0.07 * k },
			{ 0.36 * k, 0.19 * k, 0.045 * k },
		}, { sides = if w.far then 6 else 12, crisp = 70, colour = colour })
		if not w.far then
			local line = o.line or Colour.mix(colour, w.ink, 0.6)
			-- Pleats that run out of the knot, and the shade of the lower half.
			w.Cut.split(wing, function(x, y)
				return (if x * side > 0.05 * k then 0.02 else -0.02)
					+ (abs(x) - 0.11 * k) * 0.1
					- 0.02 * (1 - y / (0.36 * k))
			end, Film.tone(colour))
			w.Cut.split(wing, function(x, y)
				if y > 0.27 * k then
					return -0.01
				end
				local t = y / (0.36 * k)
				return 0.009 - min(abs(x - 0.07 * k * t), abs(x + 0.075 * k * t))
			end, line)
		end
		Small.join(shape, wing, CFrame.Angles(0, 0, rad(-90 * side)))
	end
	shape:Add(
		w.Loft.make({
			{ -0.1 * k, 0.045 * k, 0.05 * k },
			{ -0.08 * k, 0.075 * k, 0.095 * k },
			{ 0.08 * k, 0.075 * k, 0.095 * k },
			{ 0.1 * k, 0.045 * k, 0.05 * k },
		}, { sides = if w.far then 5 else 8, crisp = 70, colour = colour }),
		CFrame.identity
	)
	return shape
end

return Film
