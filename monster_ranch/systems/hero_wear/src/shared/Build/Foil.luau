--!native
--!optimize 2
--[[
	Foil: air with a skin, and the skin is a mirror. It is told by hard bands that turn with the form (sky above, a dark horizon, warm
	ground from below), by creases at every weld that break these bands into a zigzag, and by the flat silver weld itself.
	Rubber (modelling balloons) is its opposite: no mirror, one small light on every sausage, a twist between two.

		Foil.mirror(w, shape, colour, { weld = fn(x, y, z) -> studs to the weld, studs along it, reach = 0.11, step = 0.12, seam = 0.022,
		                                turn = degrees, warm = colour, calm = 0..1 })      paints the bands by the normals of the shape
		local gown = Foil.gores(w, { rows = { { y, wide, front, back, z? } } from above to below, many, puff, turn, lift = fn(degrees) })
			chambers side by side, each as round as a sausage, welded where they meet
			gown:At(degrees, t, out?) -> Vector3
			gown:Shell(options, { colour = colour | fn(chamber) -> colour, inside, rows, across })      both walls
			gown:Hem(options, { r, colour })                                                 the welded edge below
		Foil.pillow(w, fn(angle) -> radius, thick, { many, colour, weld = 0.045, edge, turn, step }) -> Shape      a foil balloon of that outline
		                                around the origin, looks to -Z and to +Z; angle in radians, 0 = +X, a quarter = up
		Foil.heart, Foil.star(points, deep), Foil.cat, Foil.round      outlines for it, about 1 large
		Foil.links({ { from, to, r, bow: Vector3? } }) -> places, r      sausages end to end for Foil.twist
		Foil.twist(w, places, r, { colour, light, sides, closed }) -> Shape
		Foil.thread(w, places, r, colour) -> Shape      a string
		Foil.tone(colour) -> colour     the shade of foil: deep, never grey. For tones.tint
]]
local Clay = require(script.Parent.Clay)
type Any = any
local V = Vector3.new
local abs, sin, cos, min, max, floor, sqrt, exp, rad, atan2, pi =
	math.abs,
	math.sin,
	math.cos,
	math.min,
	math.max,
	math.floor,
	math.sqrt,
	math.exp,
	math.rad,
	math.atan2,
	math.pi

local Foil = {}
local Gores = {}
Gores.__index = Gores

function Foil.tone(colour: number): number
	local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
	return floor(r * 0.66 + 0.5) * 65536 + floor(g * 0.56 + 0.5) * 256 + floor(b * 0.74 + 0.5)
end

local function zigzag(s: number): number -- -1 .. 1
	return abs(s % 1 * 2 - 1) * 2 - 1
end

function Foil.mirror(w: Any, shape: Any, colour: Any, o: Any?): Any
	local m = o or {}
	local mix, Cut = w.Colour.mix, w.Cut
	local weld, reach, step = m.weld, m.reach or 0.11, m.step or 0.12
	local turn, calm = rad(m.turn or 0), m.calm or 0
	local wide = m.size or 0.35 -- about how round the form is: only for soft edges of the bands
	local function own(x: number, y: number, z: number): number
		return if type(colour) == "function" then colour(x, y, z) else colour
	end
	-- How high it looks: 1 the sky, 0 the horizon, which is uneven as a fair is, -1 the ground.
	local function height(x: number, y: number, z: number, nx: number, ny: number, nz: number): number
		local flat = sqrt(max(0, 1 - ny * ny)) * (1 - calm)
		local a = atan2(nx, -nz) + turn
		local h = ny + flat * (0.3 * sin(a * 3 + 0.6) + 0.13 * sin(a * 5 + 2.1))
		if weld then
			local d, s = weld(x, y, z)
			if d < reach * 2.4 then
				h += 0.62 * exp(-(d / reach) ^ 2) * zigzag(s / step + 0.21 * sin(s * 7))
			end
		end
		return h
	end
	local function band(low: number, high: number): any
		local middle, half = (low + high) / 2, (high - low) / 2
		return function(x, y, z, nx, ny, nz): number
			return (half - abs(height(x, y, z, nx, ny, nz) - middle)) * wide
		end
	end
	local function paint(other: number, share: number): any
		return if type(colour) == "function"
			then function(x: number, y: number, z: number): number
				return mix(own(x, y, z), other, share)
			end
			else mix(colour, other, share)
	end
	Cut.split(shape, band(-0.52, -0.1), paint(w.ink, 0.44))
	Cut.split(shape, band(0.5, 0.78), paint(0xFFFFFF, 0.74))
	if w.far and weld and m.seam ~= 0 then
		-- (From afar the weld is one dark line: it parts the chambers.)
		Cut.split(shape, function(x, y, z)
			return 0.034 - (weld(x, y, z))
		end, w.ink)
	end
	if not w.far then
		Cut.split(shape, band(-3, -0.7), paint(m.warm or w.colours.glow, 0.42))
		Cut.split(shape, band(-0.03, 0.05), paint(0xFFFFFF, 0.34))
		Cut.split(shape, band(0.87, 0.93), paint(0xFFFFFF, 0.6))
		local seam = m.seam or 0.022
		if weld and seam > 0 then
			local silver = mix(w.colours.metal, 0xFFFFFF, 0.3)
			Cut.split(shape, function(x, y, z)
				return seam + 0.014 - (weld(x, y, z))
			end, w.ink)
			Cut.split(shape, function(x, y, z)
				return seam - (weld(x, y, z))
			end, silver)
		end
	end
	return shape
end

-- ── Chambers side by side ──
local function soft(rows: { { number } }, t: number, n: number): number
	local many = #rows
	local at = math.clamp(t, 0, 1) * (many - 1)
	local i = min(floor(at), many - 2)
	local k = at - i
	local function v(j: number): number
		local row = rows[math.clamp(j, 0, many - 1) + 1]
		return row[n] or (if n > 4 then 0 else row[2])
	end
	local a, b, c, d = v(i - 1), v(i), v(i + 1), v(i + 2)
	return b + 0.5 * k * (c - a + k * (2 * a - 5 * b + 4 * c - d + k * (3 * (b - c) + d - a)))
end

function Foil.gores(w: Any, o: Any): Any
	return setmetatable({ w = w, o = o }, Gores)
end

-- Where in its chamber: -1 and 1 = the welds.
function Gores:In(degrees: number): (number, number)
	local each = 360 / self.o.many
	local u = (degrees - (self.o.turn or 0)) / each
	return (u - floor(u)) * 2 - 1, floor(u) % self.o.many
end

function Gores:At(degrees: number, t: number, out: number?, plain: boolean?): Vector3
	local o = self.o
	local rows = o.rows
	local s, c = sin(rad(degrees)), -cos(rad(degrees))
	local swell = out or 0
	if not plain then
		local u = self:In(degrees)
		-- As round as a sausage, and it is shut above and below.
		local full = max(0, 1 - (2 * t - 1) ^ 6) ^ 0.5
		swell += o.puff * ((1 - 0.97 * u * u) ^ 0.5 - 0.55) * full
	end
	return V(
		s * (soft(rows, t, 2) + swell),
		soft(rows, t, 1) + (if o.lift then o.lift(degrees) * t * t else 0),
		c * (soft(rows, t, if c < 0 then 3 else 4) + swell) + soft(rows, t, 5)
	)
end

local NEAR, FAR = { -1, -0.86, -0.45, 0, 0.45, 0.86 }, { -1, 0 }

function Gores:Shell(options: Any, more: Any?)
	local w, o, m = self.w, self.o, more or {}
	local far = w.far
	local mix = w.Colour.mix
	local each = 360 / o.many
	local inside = m.inside or mix(w.colours.metal, w.ink, 0.3)
	local function wall(within: boolean): Any
		local shape = w.Shape.new()
		local owner = shape:Part("lathe")
		local across = if within then { -1, 0 } elseif far then FAR else m.across or NEAR
		local rows = if far then 2 elseif within then 3 else m.rows or 8
		local angles = {}
		for i = 0, o.many - 1 do
			for _, u in across do
				table.insert(angles, (o.turn or 0) + each * (i + (u + 1) / 2))
			end
		end
		local n = #angles
		for r = 0, rows do
			local t = r / rows
			if not within and not far then
				t = 0.5 - 0.5 * cos(pi * t) * (0.5 + 0.5 * abs(cos(pi * t))) -- closer rows where it is shut
			end
			for _, a in angles do
				local p = self:At(a, t, if within then -0.05 else 0, within)
				shape:Vertex(p.X, p.Y, p.Z)
			end
		end
		for r = 0, rows - 1 do
			for i = 1, n do
				local j = i % n + 1
				local a, b, c, d = r * n + i, (r + 1) * n + i, (r + 1) * n + j, r * n + j
				local chamber = floor((i - 1) / #across)
				if within then
					shape:Quad(a, b, c, d, inside, 0.2, owner)
				else
					local colour = m.colour or w.colours.main
					shape:Quad(
						a,
						d,
						c,
						b,
						if type(colour) == "function" then colour(chamber) else colour,
						0.2,
						owner
					)
				end
			end
		end
		return shape
	end
	local outer = wall(false)
	local R = soft(o.rows, 0.6, 2)
	local colour = m.colour or w.colours.main
	Foil.mirror(
		w,
		outer,
		if type(colour) == "function"
			then function(x: number, _: number, z: number): number
				local _, chamber = self:In(math.deg(atan2(x, -z)))
				return colour(chamber)
			end
			else colour,
		{
			turn = m.mirror,
			warm = m.warm,
			step = m.step,
			weld = function(x: number, y: number, z: number): (number, number)
				local u = self:In(math.deg(atan2(x, -z)))
				return (1 - abs(u)) * rad(each) / 2 * R, y
			end,
		}
	)
	local put = table.clone(options)
	w:Put(outer, put)
	local lining = table.clone(options)
	lining.line, lining.tones, lining.name = false, false, (options.name or "gown") .. "lining"
	w:Put(wall(true), lining)
end

function Gores:Hem(options: Any, more: Any?)
	local w, m = self.w, more or {}
	local places = {}
	local n = self.o.many * (if w.far then 1 else 4)
	for i = 0, n - 1 do
		places[i + 1] = self:At((self.o.turn or 0) + 360 * i / n, m.t or 1, 0.012, true)
	end
	w:Put(
		Clay.roll(
			w,
			places,
			m.r or 0.04,
			{ closed = true, colour = m.colour or w.colours.metal, uneven = 0, sides = 4 }
		),
		options
	)
end

-- ── Foil balloons ──
function Foil.round(_: number): number
	return 1
end
function Foil.heart(a: number): number
	-- Two round lobes, a soft point below.
	local s, c = sin(a), abs(cos(a))
	return (if s > 0 then 0.62 + 0.42 * c ^ 0.55 * (1 - 0.22 * s) else 0.62 + 0.42 * c ^ 0.55 - 0.02 * s)
		+ 0.46 * max(0, -s) ^ 7
end
function Foil.star(points: number, deep: number): (number) -> number
	return function(a: number): number
		local u = abs(((a - pi / 2) * points / (2 * pi) + 0.5) % 1 - 0.5) * 2 -- 0 at a tip
		return 1 - deep * u ^ 0.72
	end
end
function Foil.cat(a: number): number
	-- A round head with two ears.
	local best = 0.82
	for side = -1, 1, 2 do
		local d = abs((a - pi / 2 - side * 0.66 + pi) % (2 * pi) - pi)
		best = max(best, 0.82 + 0.34 * max(0, 1 - d / 0.4) ^ 0.85)
	end
	return best * (1 + 0.06 * abs(cos(a)))
end

function Foil.pillow(w: Any, outline: (number) -> number, thick: number, o: Any?): Any
	local m = o or {}
	local far = w.far
	local n = if far then m.few or 10 else m.many or 30
	local rings = if far then { 0.62, 1 } else m.rings or { 0.38, 0.7, 0.9, 1 }
	local weld, size, step = m.weld or 0.045, m.size or 1, m.step or 0.12
	local colour, edge = m.colour or w.colours.main, m.edge or w.Colour.mix(w.colours.metal, 0xFFFFFF, 0.2)
	local shape = w.Shape.new()
	local first = m.from or pi / 2
	local function high(k: number, a: number, r: number): number
		return thick
			* (1 - k ^ 2.3) ^ 0.62
			* (1 - (if far then 0 else 0.26) * (0.5 + 0.5 * zigzag(a * r / step)) * k ^ 5)
	end
	for side = -1, 1, 2 do
		local owner = shape:Part("lathe")
		local middle = shape:Vertex(0, 0, side * thick)
		local last: { number } = {}
		for q, k in rings do
			local here = {}
			for i = 1, n do
				local a = first + 2 * pi * (i - 1) / n
				local r = outline(a) * size
				here[i] = shape:Vertex(cos(a) * r * k, sin(a) * r * k, side * max(high(k, a, r), 0.009))
			end
			for i = 1, n do
				local j = i % n + 1
				if q == 1 then
					if side < 0 then
						shape:Triangle(middle, here[j], here[i], colour, 0.2, owner)
					else
						shape:Triangle(middle, here[i], here[j], colour, 0.2, owner)
					end
				elseif side < 0 then
					shape:Quad(last[i], last[j], here[j], here[i], colour, 0.2, owner)
				else
					shape:Quad(last[i], here[i], here[j], last[j], colour, 0.2, owner)
				end
			end
			last = here
		end
		-- The weld: flat, all around.
		local flat = shape:Part("rod")
		local inner, outer = {}, {}
		for i = 1, n do
			local a = first + 2 * pi * (i - 1) / n
			local r = outline(a) * size
			inner[i] = shape:Vertex(cos(a) * r, sin(a) * r, side * 0.009)
			outer[i] = shape:Vertex(cos(a) * (r + weld), sin(a) * (r + weld), side * 0.007)
		end
		for i = 1, n do
			local j = i % n + 1
			if side < 0 then
				shape:Quad(inner[i], inner[j], outer[j], outer[i], edge, 0.9, flat)
			else
				shape:Quad(inner[i], outer[i], outer[j], inner[j], edge, 0.9, flat)
			end
		end
	end
	local function lies(x: number, y: number): (number, number)
		local a = atan2(y, x)
		local r = outline(a) * size
		return r - sqrt(x * x + y * y), a * r
	end
	Foil.mirror(w, shape, colour, {
		turn = m.turn,
		warm = m.warm,
		reach = m.reach or 0.1,
		step = step,
		size = size * 0.4,
		seam = 0,
		weld = lies,
	})
	w.Cut.split(shape, function(x, y)
		local d = lies(x, y)
		return 0.004 - d
	end, edge)
	return shape
end

-- ── Rubber ──
function Foil.links(list: { Any }): ({ Vector3 }, { number })
	local places, radii = {}, {}
	local SHARE, WIDE = { 0.07, 0.24, 0.5, 0.76, 0.93 }, { 0.62, 0.95, 1, 0.95, 0.62 }
	for i, one in list do
		local a, b, r, bow = one[1], one[2], one[3], one[4] or Vector3.zero
		if i == 1 then
			table.insert(places, a)
			table.insert(radii, r * 0.4)
		end
		for k, t in SHARE do
			table.insert(places, a:Lerp(b, t) + bow * (4 * t * (1 - t)))
			table.insert(radii, r * WIDE[k])
		end
		table.insert(places, b)
		table.insert(radii, (if list[i + 1] then min(r, list[i + 1][3]) else r) * 0.4)
	end
	return places, radii
end

function Foil.twist(w: Any, places: { Vector3 }, r: { number }, o: Any?): Any
	local m = o or {}
	local mix = w.Colour.mix
	local colour = m.colour or w.colours.hair
	local n = #places
	local shape = Clay.roll(w, places, function(t: number): number
		return r[math.clamp(floor(t * (n - 1) + 1.5), 1, n)]
	end, {
		colour = colour,
		uneven = 0,
		sides = m.sides or 9,
		ink = m.ink or 7,
		ends = 1,
		closed = m.closed,
	})
	if not w.far then
		-- Rubber: one small light, high on one side, and a thin one below it.
		local L = (m.sun or V(-0.35, 0.82, 0.45)).Unit
		local light = m.light or mix(colour, 0xFFFFFF, 0.72)
		w.Cut.split(shape, function(_, _, _, nx, ny, nz)
			return (nx * L.X + ny * L.Y + nz * L.Z - 0.93) * 0.4
		end, light)
	end
	return shape
end

function Foil.thread(w: Any, places: { Vector3 }, r: number, colour: number): Any
	return Clay.roll(w, places, r, { colour = colour, uneven = 0, sides = 3, ink = 3, ends = 1 })
end

return Foil
