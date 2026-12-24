--!native
--[[
	Inkwell: what is drawn with a pen that was dipped too deep (set stillwet). Three things and no more: a wobbling line with a
	white lip round it, wet ink with a white and a blue light, and printer's dots. Every drawing stands on its origin, right is
	where it goes; it is painted on both sides, so whoever turns round is the same drawing the other way about.

		Inkwell.runner(kit, kind) -> flip     snail dog bird fish: 1 and 2 are two steps of the way, both with a line of their own
		Inkwell.asleep(kit) -> flip           a dog that sleeps, 2.6 long: 1, 2 by hand twice, 3 in colour, 4 has heard something
		Inkwell.sun(kit) -> flip              crooked, with a face, its disc 1 stud to the edge: 1, 2, 3 the line as it is drawn,
		                                      4 with dots that are too large, 5 in colour, 6 in colour and winks
		Inkwell.she(kit) -> flip              she as one line, 5 high: 1, 2 waits, 3, 4 looks up and holds out a hand
		Inkwell.drop(kit, mood?) -> thing     a drop, tip up, its middle at the origin, 1.7 high. mood: open oh, or no eyes
		Inkwell.crown(kit) -> flip            what jumps up where something falls into ink, 2.6 wide: 1 .. 3 one after the other
		Inkwell.bump(kit) -> thing            ink with something under it, 1.5 wide
		Inkwell.puddle(kit, n) -> thing       lies on the ground (Come:Flat), 1 stud to its edge; n = 1, 2 with another edge
		Inkwell.run(kit) -> thing             the same with arms that run off in every direction
		Inkwell.shape(kit) -> flip            a blot from the feet up: 1 a blot, 2 it has got limbs by accident, 3 it is her
		Inkwell.eyes(kit) -> flip             her eyes in it: 1 open, 2 shut, 3, 4 look to a side
		Inkwell.rows(kit) -> rows             printer's dots over all of her, from the feet up; rows:Hide(), and every step
		                                      rows:Sweep(t, from, off, fn(up, near) -> place)     off = all of her is covered
		Inkwell.nib(kit) -> thing             the tip of a pen, the tip itself at the origin, 15 high
		Inkwell.stroke(kit) -> thing          one line under a name, 2.5 long to the right of its origin (Reel:Over)
		Inkwell.sheet(kit) -> thing           the printed back of a page, 4.4 wide, its left edge at the origin (Reel:Over)
		Inkwell.land(kit) -> flip             hills, a house, trees and flowers: 1 .. LINES the line as it runs outwards, then the
		                                      dots, too large, small, then colour
		Inkwell.page(kit, most?) -> flip      the page she got up from, 7.8 wide, 6.4 high: 1 empty, 2 a blot, 3 lines, 4 dots, 5 colour
		Inkwell.lawn(kit) -> flip             its dots on the ground, 16 studs to the edge: 1 too large, 2 smaller
		Inkwell.white(kit) .bright(kit)       the empty page as a room, and the same room when it has colours
]]
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
type Path = { number }
type Points = { { number } }
local Brush = Toon.Brush
local V = Vector3.new
local sin, cos, pi, abs, floor, max, min, sqrt =
	math.sin, math.cos, math.pi, math.abs, math.floor, math.max, math.min, math.sqrt
local oval = Toon.oval
local FLAT = { line = 0, tones = false }

local Inkwell = { LINES = 6 }

local function tones(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local ink = c.second or 0x211C3E
	return {
		ink = ink,
		paper = c.main or 0xFFF8E6,
		shade = mix(c.main or 0xFFF8E6, 0x9A86E0, 0.3),
		print = c.metal or 0xFFC52E,
		dot = mix(c.metal or 0xFFC52E, 0xF0501A, 0.55),
		red = c.accent or 0xFF5B45,
		blue = c.glow or 0x39C6FF,
		halo = mix(c.glow or 0x39C6FF, 0xFFFFFF, 0.55),
		green = 0x7FD957,
		white = 0xFFFFFF,
		mix = mix,
	}
end
Inkwell.tones = tones

-- ─── The pen ─────────────────────────────────────────────────────────────────────────

-- A hand is not a ruler: the same points, a little beside themselves; another seed is another drawing of the same thing.
local function shake(points: Points, much: number, seed: number): Points
	local out: Points = {}
	for i, p in points do
		out[i] = {
			p[1] + much * sin(i * 12.99 + seed * 78.2),
			p[2] + much * sin(i * 39.34 + seed * 11.1),
		}
	end
	return out
end

local function tri(
	card: Any,
	ax: number,
	ay: number,
	bx: number,
	by: number,
	dx: number,
	dy: number,
	colour: Any
)
	if (bx - ax) * (dy - ay) - (by - ay) * (dx - ax) < 0 then
		bx, by, dx, dy = dx, dy, bx, by
	end
	card:_triangle({ ax, ay, bx, by, dx, dy }, colour)
end

-- One line along a path. It may cross itself, which a filled outline may not. o: closed, reach = nothing further than that from
-- the middle, even = no thin ends.
local function pen(card: Any, path: Path, wide: number, colour: Any, options: Any?)
	local o: Any = options or {}
	local n = #path // 2
	local last = if o.closed then n else n - 1
	local lx, ly, rx, ry = {}, {}, {}, {}
	for i = 1, n do
		local p = if o.closed then (i - 2) % n + 1 else max(i - 1, 1)
		local q = if o.closed then i % n + 1 else min(i + 1, n)
		local dx, dy = path[q * 2 - 1] - path[p * 2 - 1], path[q * 2] - path[p * 2]
		local long = max(sqrt(dx * dx + dy * dy), 1e-6)
		local half = wide / 2 * (1 + 0.16 * sin(i * 0.9 + n))
		if not o.closed and not o.even then
			half *= 0.55 + 0.45 * min(1, min(i - 1, n - i) / 3)
		end
		local x, y = -dy / long * half, dx / long * half
		lx[i], ly[i] = path[i * 2 - 1] + x, path[i * 2] + y
		rx[i], ry[i] = path[i * 2 - 1] - x, path[i * 2] - y
	end
	for i = 1, last do
		local k = i % n + 1
		if o.reach and max(abs(path[i * 2 - 1]), abs(path[k * 2 - 1])) > o.reach then
			continue
		end
		tri(card, lx[i], ly[i], rx[i], ry[i], rx[k], ry[k], colour)
		tri(card, lx[i], ly[i], rx[k], ry[k], lx[k], ly[k], colour)
	end
end
Inkwell.pen = pen

local function within(path: Path, u: number, v: number): boolean
	local n, is = #path, false
	for i = 1, n, 2 do
		local j = (i + 1) % n + 1
		local ay, by = path[i + 1], path[j + 1]
		if (ay > v) ~= (by > v) and u < path[i] + (v - ay) / (by - ay) * (path[j] - path[i]) then
			is = not is
		end
	end
	return is
end

local function ring(u: number, v: number, r: number, sides: number): Path
	local out = {}
	for i = 0, sides - 1 do
		local a = (i + 0.5) / sides * 2 * pi
		table.insert(out, u + cos(a) * r)
		table.insert(out, v + sin(a) * r)
	end
	return out
end

-- Printer's dots, every one whose middle lies in the path.
local function dots(
	card: Any,
	path: Path,
	gap: number,
	r: number,
	colour: Any,
	sides: number?,
	hidden: ((number, number) -> boolean)? -- what lies behind something else is not drawn
)
	local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
	for i = 1, #path, 2 do
		x0, x1 = min(x0, path[i]), max(x1, path[i])
		y0, y1 = min(y0, path[i + 1]), max(y1, path[i + 1])
	end
	local step, many = card.step, sides or 6
	card.step = 0
	local row = 0
	for v = y0 + gap * 0.4, y1, gap * 0.866 do
		row += 1
		for u = x0 + gap * (0.25 + 0.5 * (row % 2)), x1, gap do
			if within(path, u, v) and not (hidden and hidden(u, v)) then
				-- (a fan, no ears to cut: there may be thousands)
				local p = ring(u, v, r, many)
				for i = 2, many - 1 do
					card:_triangle({ p[1], p[2], p[i * 2 - 1], p[i * 2], p[i * 2 + 1], p[i * 2 + 2] }, colour)
				end
			end
		end
	end
	card.step = step
	card:Up(step or 0.012)
end

-- What follows is painted on the back of the card as well, as one sees it from there: the same places, turned about.
local function both(card: Any): Any
	local front = card._triangle
	card.z = -0.012
	card._triangle = function(self: Any, p: { number }, colour: Any)
		front(self, p, colour)
		local shape, n, ids = self.shape, #self.shape.c, {}
		for k = 1, 3 do
			ids[k] = shape:Vertex(self.way * p[k * 2 - 1], p[k * 2], -self.z)
		end
		local plain = if type(colour) == "function" then colour(p[1], p[2]) else colour
		shape:Triangle(ids[1], ids[3], ids[2], plain, -1, self.owner)
		if type(colour) == "function" then
			shape.c[n + 2], shape.c[n + 3] = colour(p[5], p[6]), colour(p[3], p[4])
		end
	end
	return card
end

--[[
	A drawing: bodies = closed lines with paper in them, lines = open ones, tints = colour that was printed a little beside the
	line { points or path, colour, colour of its dots?, gap? }, spots = filled with ink { u, v, ru, rv, colour? }, over = drawn last.
]]
local function draw(card: Any, k: Any, o: Any)
	card.step = 0.007
	local wide, lip, seed, much = o.wide or 0.1, o.lip or 0.075, o.seed or 1, o.shake or 0.025
	local bodies, lines = {}, {}
	for i, points in o.bodies or {} do
		bodies[i] = Brush.smooth(shake(points, much, seed + i), true, o.steps or 3)
	end
	for i, points in o.lines or {} do
		lines[i] = Brush.smooth(shake(points, much, seed * 3 + i), false, o.steps or 3)
	end
	if lip > 0 then
		for _, path in bodies do
			pen(card, path, wide + lip * 2, k.paper, { closed = true })
		end
		for _, path in lines do
			pen(card, path, wide + lip * 2, k.paper, { even = true })
		end
		card:Up(card.step)
	end
	if o.fill ~= false then
		for _, path in bodies do
			card:Fill(path, k.paper)
		end
	end
	for _, tint in o.tints or {} do
		local path = {}
		local from = if type(tint[1][1]) == "table" then Brush.smooth(tint[1], true, 3) else tint[1]
		for i = 1, #from, 2 do
			path[i], path[i + 1] = from[i] + (o.off or 0.05), from[i + 1] - (o.off or 0.05) * 0.8
		end
		card:Fill(path, tint[2])
		if tint[3] then
			dots(card, path, tint[4] or 0.2, (tint[4] or 0.2) * 0.3, tint[3])
		end
	end
	for _, path in bodies do
		pen(card, path, wide, k.ink, { closed = true })
	end
	for _, path in lines do
		pen(card, path, wide, k.ink)
	end
	card:Up(card.step)
	for _, s in o.spots or {} do
		card:Fill(oval(s[1], s[2], s[3], s[4], s[6]), s[5] or k.ink)
	end
end

-- Painted on both sides, twice the triangles: only for who turns round on its heel.
local function drawing(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "inkwell." .. key, function(w, c)
		local card = both(Toon.card(w))
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end

local function flat(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "inkwell." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end

-- ─── Who climbs out ──────────────────────────────────────────────────────────────────

local function eye(o: Any, k: Any, u: number, v: number, r: number, look: number?)
	table.insert(o.spots, { u, v, r + 0.045, r + 0.045 })
	table.insert(o.spots, { u, v, r, r, k.white })
	table.insert(o.spots, { u + (look or 0.3) * r, v, r * 0.55, r * 0.62 })
end

local WHO: { [string]: (Any, number) -> Any } = {
	-- Nobody has told it that snails are slow.
	snail = function(k, step)
		local far = if step == 1 then 0 else 0.13
		local shell = oval(-0.2, 0.8, 0.55, 0.53)
		local curl: Points = {}
		for i = 0, 15 do
			local a, r = 0.4 + i * 0.86, 0.05 + 0.031 * i
			curl[i + 1] = { -0.2 + cos(a) * r, 0.8 + sin(a) * r }
		end
		local round: Points = {}
		for i = 0, 9 do
			local a = i / 10 * 2 * pi
			round[i + 1] = { -0.2 + cos(a) * 0.57, 0.8 + sin(a) * 0.55 }
		end
		local o: Any = {
			bodies = {
				{
					{ -1.1 - far, 0.05 },
					{ -0.7, 0.24 },
					{ -0.2, 0.32 },
					{ 0.4, 0.32 },
					{ 0.62, 0.56 },
					{ 0.7 + far, 0.9 },
					{ 0.92 + far, 1.02 },
					{ 1.14 + far, 0.86 },
					{ 1.08 + far, 0.5 },
					{ 0.9 + far, 0.16 },
					{ 0.7, 0.03 },
					{ -0.2, 0.0 },
				},
				round,
			},
			tints = { { shell, k.print, k.dot, 0.24 } },
			lines = {
				curl,
				{ { 0.84 + far, 0.98 }, { 0.78 + far * 0.4, 1.2 }, { 0.8 - far * 0.4, 1.36 } },
				{ { 1.0 + far, 0.98 }, { 1.1 + far * 0.4, 1.18 }, { 1.2 - far * 0.4, 1.32 } },
				{ { 0.86 + far, 0.56 }, { 0.98 + far, 0.5 }, { 1.06 + far, 0.6 } },
				{ { -1.45 - far, 0.34 }, { -1.8 - far * 2, 0.34 } },
				{ { -1.3, 0.66 }, { -1.75 + far, 0.68 } },
			},
			spots = {},
			seed = step,
		}
		eye(o, k, 0.8 - far * 0.4, 1.42, 0.13)
		eye(o, k, 1.22 - far * 0.4, 1.38, 0.13)
		return o
	end,
	-- All of it is one sausage, and the ears come later.
	dog = function(k, step)
		local a = step == 1
		local o: Any = {
			bodies = {
				{
					{ -0.98, 0.72 },
					{ -0.86, 1.0 },
					{ -0.4, 1.04 },
					{ 0.15, 1.0 },
					{ 0.34, 1.3 },
					{ 0.62, 1.54 },
					{ 0.92, 1.42 },
					{ 1.08, 1.22 },
					{ 1.42, 1.14 },
					{ 1.44, 0.92 },
					{ 1.1, 0.84 },
					{ 0.8, 0.82 },
					{ 0.58, 0.56 },
					{ 0.1, 0.5 },
					{ -0.5, 0.5 },
					{ -0.88, 0.52 },
				},
			},
			tints = {
				{
					{ { -0.72, 0.62 }, { -0.74, 0.98 }, { -0.3, 1.02 }, { 0.0, 0.92 }, { -0.12, 0.62 } },
					k.red,
				},
				{ { { 1.24, 0.98 }, { 1.24, 1.12 }, { 1.42, 1.1 }, { 1.42, 0.94 } }, k.red },
			},
			lines = {
				if a
					then { { -0.96, 0.95 }, { -1.2, 1.25 }, { -1.1, 1.5 } }
					else { { -0.96, 0.95 }, { -1.3, 1.1 }, { -1.5, 1.34 } },
				if a
					then { { -0.78, 0.55 }, { -1.08, 0.32 }, { -1.26, 0.06 } }
					else { { -0.78, 0.55 }, { -0.6, 0.28 }, { -0.4, 0.04 }, { -0.28, 0.05 } },
				if a
					then { { -0.5, 0.52 }, { -0.28, 0.26 }, { -0.12, 0.04 }, { 0, 0.05 } }
					else { { -0.5, 0.52 }, { -0.84, 0.32 }, { -0.94, 0.12 } },
				if a
					then { { 0.55, 0.58 }, { 0.92, 0.42 }, { 1.2, 0.22 } }
					else { { 0.55, 0.58 }, { 0.44, 0.28 }, { 0.3, 0.05 }, { 0.42, 0.04 } },
				if a
					then { { 0.3, 0.52 }, { 0.12, 0.28 }, { 0.2, 0.06 }, { 0.32, 0.05 } }
					else { { 0.3, 0.52 }, { 0.68, 0.34 }, { 0.78, 0.12 } },
				{ { 1.08, 0.94 }, { 1.24, 0.88 }, { 1.36, 0.95 } },
			},
			spots = { { 1.42, 1.1, 0.13, 0.1 } },
			seed = step + 4,
		}
		eye(o, k, 0.86, 1.26, 0.1)
		-- The ear flies when all four feet are in the air.
		o.ear = if a
			then {
				{ 0.44, 1.42 },
				{ 0.12, 1.54 },
				{ -0.16, 1.4 },
				{ -0.12, 1.2 },
				{ 0.2, 1.2 },
				{ 0.5, 1.24 },
			}
			else {
				{ 0.4, 1.4 },
				{ 0.2, 1.2 },
				{ 0.12, 0.86 },
				{ 0.3, 0.76 },
				{ 0.48, 0.92 },
				{ 0.54, 1.2 },
			}
		return o
	end,
	-- It has the legs of somebody else.
	bird = function(k, step)
		local a = step == 1
		local o: Any = {
			bodies = {
				{
					{ -0.72, 1.72 },
					{ -0.36, 1.98 },
					{ 0.06, 1.98 },
					{ 0.22, 2.3 },
					{ 0.42, 2.58 },
					{ 0.7, 2.56 },
					{ 0.8, 2.3 },
					{ 0.66, 2.02 },
					{ 0.58, 1.66 },
					{ 0.3, 1.38 },
					{ -0.16, 1.36 },
					{ -0.5, 1.5 },
				},
				{ { 0.74, 2.44 }, { 1.0, 2.44 }, { 1.36, 2.24 }, { 1.0, 2.2 }, { 0.76, 2.22 } },
			},
			tints = {
				{
					{
						{ -0.6, 1.72 },
						{ -0.3, 1.92 },
						{ 0.3, 1.9 },
						{ 0.56, 1.7 },
						{ 0.24, 1.42 },
						{ -0.2, 1.42 },
					},
					k.blue,
					k.white,
					0.24,
				},
				{ { { 0.78, 2.4 }, { 1.0, 2.4 }, { 1.3, 2.25 }, { 1.0, 2.24 }, { 0.8, 2.26 } }, k.dot },
			},
			lines = {
				{ { -0.68, 1.74 }, { -0.98, 1.98 }, { -1.02, 2.12 } },
				{ { -0.72, 1.7 }, { -1.08, 1.76 }, { -1.18, 1.86 } },
				{ { 0.5, 2.6 }, { 0.42, 2.84 }, { 0.3, 2.9 } },
				{ { 0.56, 2.6 }, { 0.62, 2.86 }, { 0.56, 2.98 } },
				if a
					then { { 0.14, 1.38 }, { 0.6, 1.04 }, { 0.62, 0.55 }, { 0.98, 0.2 }, { 1.26, 0.26 } }
					else { { 0.14, 1.38 }, { 0.2, 0.9 }, { 0.02, 0.5 }, { 0.12, 0.04 }, { 0.4, 0.04 } },
				if a
					then { { -0.12, 1.36 }, { -0.1, 0.9 }, { -0.5, 0.56 }, { -0.86, 0.22 }, { -0.76, 0.04 } }
					else { { -0.12, 1.36 }, { 0.36, 1.0 }, { 0.2, 0.66 }, { 0.5, 0.42 }, { 0.72, 0.5 } },
			},
			spots = {},
			seed = step + 9,
		}
		eye(o, k, 0.58, 2.36, 0.12)
		return o
	end,
	-- It has bought boots for this.
	fish = function(k, step)
		local a = step == 1
		local one, two = if a then 0.62 else 0.12, if a then -0.44 else 0.08
		local high, low = if a then 0.0 else 0.28, if a then 0.12 else 0.0
		local function boot(x: number, y: number): Points
			return {
				{ x - 0.13, y + 0.4 },
				{ x + 0.1, y + 0.4 },
				{ x + 0.13, y + 0.2 },
				{ x + 0.36, y + 0.15 },
				{ x + 0.36, y },
				{ x - 0.14, y },
			}
		end
		local o: Any = {
			bodies = {
				{
					{ -0.62, 1.22 },
					{ -1.1, 1.68 },
					{ -1.22, 1.56 },
					{ -0.98, 1.2 },
					{ -1.2, 0.84 },
					{ -1.06, 0.76 },
					{ -0.6, 1.1 },
					{ -0.2, 0.78 },
					{ 0.34, 0.7 },
					{ 0.78, 0.92 },
					{ 1.02, 1.2 },
					{ 0.82, 1.5 },
					{ 0.4, 1.7 },
					{ -0.16, 1.62 },
				},
				boot(one, high),
				boot(two, low),
			},
			tints = {
				{
					{
						{ -0.5, 1.2 },
						{ -0.1, 1.54 },
						{ 0.36, 1.6 },
						{ 0.2, 1.2 },
						{ 0.3, 0.8 },
						{ -0.1, 0.86 },
					},
					k.dot,
					k.print,
					0.26,
				},
				{ boot(one, high), k.red },
				{ boot(two, low), k.red },
			},
			lines = {
				{ { 0.3, 0.72 }, { one * 0.7, 0.56 + high * 0.6 }, { one - 0.02, 0.4 + high } },
				{ { 0.0, 0.76 }, { two * 0.7, 0.56 + low * 0.6 }, { two - 0.02, 0.4 + low } },
				{ { -0.1, 1.66 }, { 0.0, 1.96 }, { 0.3, 1.94 }, { 0.42, 1.7 } },
				{ { 0.28, 1.5 }, { 0.12, 1.2 }, { 0.28, 0.92 } },
				{ { 1.0, 1.26 }, { 1.16, 1.22 }, { 1.04, 1.14 }, { 1.14, 1.06 }, { 0.96, 1.04 } },
			},
			spots = {},
			seed = step + 14,
		}
		eye(o, k, 0.62, 1.32, 0.16)
		return o
	end,
}

local function runner(card: Any, k: Any, kind: string, step: number)
	local o = WHO[kind](k, step)
	o.steps = 2
	draw(card, k, o)
	if o.ear then
		draw(card, k, {
			bodies = { o.ear },
			tints = { { o.ear, k.print, k.dot, 0.2 } },
			lip = 0,
			seed = step,
			steps = 2,
		})
	end
end

function Inkwell.runner(kit: Any, kind: string): Any
	local list = {}
	for step = 1, 2 do
		list[step] = drawing(kit, kind .. step, function(card, k)
			runner(card, k, kind, step)
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── Ink that is wet ─────────────────────────────────────────────────────────────────

-- Black and blue, a hard white light from above on the left, a blue one from below, and the paper round it has drunk.
local function wet(card: Any, k: Any, path: Path, size: number, halo: number?)
	if halo ~= 0 then
		card:Rim(path, (halo or 0.12) * size, k.halo)
	end
	card:Fill(path, k.ink)
	local inner = Toon.grow(path, -0.11 * size)
	local n = #inner // 2
	local function light(x: number, y: number, least: number, wide: number, colour: number, most: number)
		-- (Outlines run against the clock: outside is to the right.)
		local lit, start = {}, 1
		for i = 1, n do
			local k = i % n + 1
			local dx, dy = inner[k * 2 - 1] - inner[i * 2 - 1], inner[k * 2] - inner[i * 2]
			lit[i] = (dy * x - dx * y) / max(sqrt(dx * dx + dy * dy), 1e-6) > least
			if not lit[i] then
				start = i
			end
		end
		local runs, run = {}, nil
		for step = 1, n do
			local i = (start + step - 1) % n + 1
			if lit[i] then
				if not run then
					run = {}
					table.insert(runs, run)
				end
				table.insert(run, inner[i * 2 - 1])
				table.insert(run, inner[i * 2])
			else
				run = nil
			end
		end
		table.sort(runs, function(a, b)
			return #a > #b
		end)
		for i = 1, min(most, #runs) do
			if #runs[i] >= 6 then
				pen(card, runs[i], wide * size, colour)
			end
		end
		card:Up(card.step or 0.012)
	end
	light(0.5, -0.86, 0.66, 0.1, k.blue, 4)
	light(-0.6, 0.8, 0.74, 0.12, k.white, 3)
end

-- Against the clock, whatever the hand did.
local function turned(path: Path): Path
	local sum = 0
	for i = 1, #path, 2 do
		local j = (i + 1) % #path + 1
		sum += path[i] * path[j + 1] - path[j] * path[i + 1]
	end
	if sum > 0 then
		return path
	end
	local out = {}
	for i = #path - 1, 1, -2 do
		table.insert(out, path[i])
		table.insert(out, path[i + 1])
	end
	return out
end

local function lump(r: number, seed: number, much: number): Path
	local points: Points = {}
	for i = 0, 13 do
		local a = i / 14 * 2 * pi
		local far = r * (1 + much * (0.6 * sin(a * 3 + seed * 2.1) + 0.4 * sin(a * 5 + seed * 5.3)))
		points[i + 1] = { cos(a) * far, sin(a) * far }
	end
	return Brush.smooth(points, true, 4)
end

-- arms = { { degrees, how far, how thick } ... }: thin where they leave, a drop at the end.
local function splat(r: number, arms: { { number } }, u: number, v: number): Path
	local points: Points = {}
	local n = #arms
	for i, arm in arms do
		local a, far, thick = math.rad(arm[1]), arm[2], arm[3]
		local after = math.rad(arms[i % n + 1][1] + (if i == n then 360 else 0))
		local dx, dy = cos(a), sin(a)
		local function add(along: number, aside: number)
			table.insert(points, { u + dx * along - dy * aside, v + dy * along + dx * aside })
		end
		add(r * 1.02, -thick * 0.9)
		add(r + (far - r) * 0.6, -thick * 0.42)
		add(far - thick * 0.4, -thick * 0.72)
		add(far + thick * 0.35, 0)
		add(far - thick * 0.4, thick * 0.72)
		add(r + (far - r) * 0.6, thick * 0.42)
		add(r * 1.02, thick * 0.9)
		local middle = (a + after) / 2
		table.insert(points, { u + cos(middle) * r * 0.9, v + sin(middle) * r * 0.9 })
	end
	return Brush.smooth(points, true, 3)
end

local function dropPath(r: number, tall: number): Path
	return Brush.smooth({
		{ 0, tall },
		{ -0.16 * r, tall * 0.7 },
		{ -0.62 * r, tall * 0.28 },
		{ -r, -0.12 * r },
		{ -0.8 * r, -0.66 * r },
		{ 0, -r },
		{ 0.8 * r, -0.66 * r },
		{ r, -0.12 * r },
		{ 0.62 * r, tall * 0.28 },
		{ 0.16 * r, tall * 0.7 },
	}, true, 4)
end

function Inkwell.drop(kit: Any, mood: string?): Any
	return flat(kit, "drop" .. (mood or ""), function(card, k)
		card.step = 0.01
		wet(card, k, dropPath(0.6, 1.1), 1)
		if mood then
			for side = -1, 1, 2 do
				local tall = if mood == "oh" then 0.19 else 0.16
				card:Fill(oval(side * 0.2, -0.04, 0.15, tall), k.white)
				card:Fill(oval(side * 0.2 + 0.02, -0.05, 0.075, tall * 0.55), k.ink)
			end
			if mood == "oh" then
				card:Fill(oval(0, -0.36, 0.07, 0.08), k.red)
			else
				pen(
					card,
					Brush.smooth({ { -0.12, -0.3 }, { 0, -0.38 }, { 0.12, -0.3 } }, false, 3),
					0.055,
					k.white
				)
			end
		end
	end)
end

function Inkwell.bump(kit: Any): Any
	return flat(kit, "bump", function(card, k)
		wet(
			card,
			k,
			Brush.smooth({
				{ -1.0, -0.04 },
				{ 1.0, -0.04 },
				{ 0.74, 0.16 },
				{ 0.6, 0.6 },
				{ 0.3, 0.94 },
				{ -0.08, 1.0 },
				{ -0.42, 0.86 },
				{ -0.62, 0.5 },
				{ -0.74, 0.14 },
			}, true, 4),
			1,
			0.09
		)
	end)
end

function Inkwell.crown(kit: Any): Any
	local list = {}
	-- { how high, how far out, how thick } of the five tongues; at the end only the drops of them are left.
	local STEPS = { { 0.75, 0.75, 0.2 }, { 1.6, 1.15, 0.13 }, { 1.75, 1.45, 0 } }
	for step, row in STEPS do
		list[step] = flat(kit, "crown" .. step, function(card, k)
			local high, out, thick = row[1], row[2], row[3]
			if thick > 0 then
				local points: Points = { { 0.8, 0 }, { 0.86, 0.2 } }
				for i = 2, -2, -1 do
					local x = i / 2
					local u, v = x * out, high * (1 - 0.32 * abs(x) + 0.12 * (i % 2))
					local foot = x * 0.62
					table.insert(points, { foot + 0.12 + (u - foot) * 0.6, v * 0.62 })
					table.insert(points, { u + thick, v })
					table.insert(points, { u, v + thick * 1.1 })
					table.insert(points, { u - thick, v })
					table.insert(points, { foot - 0.12 + (u - foot) * 0.6, v * 0.62 })
					if i > -2 then
						table.insert(points, { foot - 0.155, 0.32 * high })
					end
				end
				table.insert(points, { -0.86, 0.2 })
				table.insert(points, { -0.8, 0 })
				wet(card, k, turned(Brush.smooth(points, true, 3)), 0.8)
			end
			for i = -2, 2 do
				local x = i / 2 + 0.1 * (i % 2)
				local r = if step == 3 then 0.17 - 0.02 * abs(i) else 0.1
				local u, v = x * out * 1.18, high * (1.24 - 0.3 * abs(x)) + 0.1 * (i % 2)
				card:Fill(oval(u, v, r + 0.06, r * 1.15 + 0.06), k.halo)
				card:Fill(oval(u, v, r, r * 1.15), k.ink)
				card:Fill(oval(u - r * 0.3, v + r * 0.35, r * 0.3, r * 0.34), k.white)
			end
		end)
	end
	return Toon.flip(kit, list)
end

local function lies(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "inkwell." .. key, function(w, c)
		local card = Toon.card(w)
		card.step = 0.02
		fn(card, tones(w, c), w)
		return card.shape:Turn(90, 0, 0)
	end, FLAT)
end

function Inkwell.puddle(kit: Any, n: number): Any
	return lies(kit, "puddle" .. n, function(card, k)
		local path = turned(lump(0.94, n, 0.1))
		if n == 1 then
			wet(card, k, path, 0.6, 0.14)
			pen(
				card,
				Brush.smooth({ { -0.62, 0.3 }, { -0.4, 0.52 }, { -0.1, 0.64 } }, false, 4),
				0.09,
				k.white
			)
			card:Fill(oval(0.12, 0.66, 0.06, 0.04), k.white)
		else
			card:Rim(path, 0.07, k.halo)
			card:Fill(path, k.ink)
		end
	end)
end

function Inkwell.run(kit: Any): Any
	return lies(kit, "run", function(card, k)
		local arms = {}
		for i = 0, 10 do
			arms[i + 1] = { i * 32.7 + 7 * sin(i * 5), 0.78 + 0.2 * sin(i * 2.7), 0.075 + 0.02 * sin(i * 4) }
		end
		wet(card, k, turned(splat(0.42, arms, 0, 0)), 0.3, 0.16)
	end)
end

-- She as ink, from the front: hat, bob, coat, two legs. Used for the blot that gets up.
local HER: Points = {
	{ 0.12, 0.0 },
	{ 0.12, 0.9 },
	{ 0, 1.25 },
	{ -0.12, 0.9 },
	{ -0.12, 0.0 },
	{ -0.5, -0.06 },
	{ -1.0, 0.0 },
	{ -0.86, 0.32 },
	{ -0.62, 0.5 },
	{ -0.66, 1.1 },
	{ -1.24, 1.2 },
	{ -1.0, 1.75 },
	{ -0.76, 2.2 },
	{ -1.3, 1.85 },
	{ -1.7, 1.55 },
	{ -1.95, 1.78 },
	{ -1.6, 2.2 },
	{ -1.05, 2.66 },
	{ -1.3, 2.9 },
	{ -1.42, 3.5 },
	{ -1.4, 4.1 },
	{ -1.3, 4.36 },
	{ -1.74, 4.72 },
	{ -1.0, 4.82 },
	{ -0.62, 5.02 },
	{ 0.16, 5.72 },
	{ 0.66, 4.98 },
	{ 0.98, 4.66 },
	{ 1.66, 4.42 },
	{ 1.32, 4.2 },
	{ 1.36, 4.1 },
	{ 1.42, 3.5 },
	{ 1.3, 2.9 },
	{ 1.05, 2.66 },
	{ 1.6, 2.34 },
	{ 2.0, 2.62 },
	{ 2.1, 2.36 },
	{ 1.75, 1.95 },
	{ 1.3, 1.95 },
	{ 0.76, 2.2 },
	{ 1.0, 1.75 },
	{ 1.24, 1.2 },
	{ 0.66, 1.1 },
	{ 0.62, 0.5 },
	{ 0.86, 0.32 },
	{ 1.0, 0.0 },
	{ 0.5, -0.06 },
}

function Inkwell.shape(kit: Any): Any
	local function blot(n: number, fn: () -> Path): Any
		return flat(kit, "shape" .. n, function(card, k)
			card.step = 0.02
			wet(card, k, turned(fn()), 1.35)
			for i = 1, if n < 3 then 6 else 0 do
				local a = i * 1.13 + n
				local far = 2.9 + 0.35 * sin(i * 3.7)
				card:Fill(oval(cos(a) * far, 2.6 + sin(a) * far * 0.86, 0.17, 0.14), k.ink)
			end
		end)
	end
	return Toon.flip(kit, {
		blot(1, function()
			local arms = {}
			for i = 0, 8 do
				arms[i + 1] = { i * 40 + 8 * sin(i * 3), 2.2 + 0.45 * sin(i * 2.4), 0.3 + 0.06 * sin(i * 5) }
			end
			return splat(1.5, arms, 0, 2.6)
		end),
		blot(2, function()
			-- Two legs, two arms, and something on top: that can happen to anybody.
			return splat(1.35, {
				{ 6, 2.5, 0.4 },
				{ 52, 2.0, 0.3 },
				{ 88, 2.8, 0.55 },
				{ 130, 1.95, 0.3 },
				{ 176, 2.45, 0.4 },
				{ 250, 2.6, 0.46 },
				{ 290, 2.6, 0.46 },
			}, 0, 2.6)
		end),
		blot(3, function()
			return Brush.smooth(HER, true, 3)
		end),
	})
end

function Inkwell.eyes(kit: Any): Any
	local list = {}
	for n, look in { 0, 0, 0.13, -0.13 } do
		list[n] = flat(kit, "eyes" .. n, function(card, k)
			for side = -1, 1, 2 do
				local u = side * 0.44
				if n == 2 then
					pen(
						card,
						Brush.smooth({ { u - 0.24, 0.04 }, { u, -0.08 }, { u + 0.24, 0.04 } }, false, 4),
						0.1,
						k.print
					)
				else
					card:Fill(oval(u, 0, 0.27, 0.34), k.print)
					card:Fill(oval(u + look, 0, 0.13, 0.2), k.ink)
					card:Fill(oval(u - 0.08 + look, 0.13, 0.07, 0.08), k.white)
				end
			end
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── Printer's dots ──────────────────────────────────────────────────────────────────

local Rows = {}
Rows.__index = Rows
local BIG = { 0.18, 0.36, 0.54 }
local GAPS = { 3, 3, 5, 5, 5, 6, 5, 4, 2 } -- how many dots a row has: together they are as wide as she is
local APART = 0.64
Inkwell.ROWS = #GAPS

function Inkwell.rows(kit: Any): Any
	local rows = {}
	for i, many in GAPS do
		local sizes = {}
		for size, r in BIG do
			sizes[size] = flat(kit, "row" .. i .. size, function(card, k)
				card.step = 0.006
				for n = 1, many do
					local u = (n - (many + 1) / 2 + 0.25 * (-1) ^ i * (many % 2)) * 0.76
					card:Fill(ring(u, 0, r, 14), ({ k.print, k.red, k.blue })[(n + i) % 3 + 1])
				end
			end)
		end
		rows[i] = Toon.flip(kit, sizes)
		Toon.rest()
	end
	return setmetatable({ rows = rows }, Rows)
end

-- place(up, near) -> cframe; from, off = when the first row comes and when it goes, the others follow it upwards.
function Rows:Sweep(t: number, from: number, off: number, place: (number, number) -> CFrame)
	local late = floor(t * 15)
	for i, flip in self.rows do
		local come, go = from + 0.026 * i, off + 0.04 * i
		local much = min((t - come) / 0.09, (go + 0.11 - t) / 0.11, 1)
		flip:Show(
			if much <= 0.05 then 0 else min(floor(much * 3) + 1, 3),
			place(0.26 + (i - 1) * APART, 2 + 0.03 * i) * CFrame.new(0.06 * sin(i * 3 + late), 0, 0)
		)
	end
end

function Rows:Hide()
	for _, flip in self.rows do
		flip:Hide()
	end
end

-- ─── The sun, the dog ────────────────────────────────────────────────────────────────

function Inkwell.sun(kit: Any): Any
	local function round(): Points
		local points: Points = {}
		for i = 0, 13 do
			local a = i / 14 * 2 * pi + 0.6
			local r = 1 + 0.05 * sin(a * 2 + 1) + 0.04 * sin(a * 3)
			points[i + 1] = { cos(a) * r, sin(a) * r }
		end
		return points
	end
	-- All rays in one go, without lifting the pen.
	local function rays(): Points
		local points: Points = {}
		for i = 0, 12 do
			local a, wide = i / 13 * 2 * pi + 0.6, 0.11
			local far = 1.55 + 0.16 * sin(i * 2.3)
			table.insert(points, { cos(a - wide * 1.4) * 1.2, sin(a - wide * 1.4) * 1.2 })
			table.insert(points, { cos(a - wide * 0.4) * far, sin(a - wide * 0.4) * far })
			table.insert(points, { cos(a + wide * 0.6) * far * 0.99, sin(a + wide * 0.6) * far * 0.99 })
			table.insert(points, { cos(a + wide * 1.5) * 1.2, sin(a + wide * 1.5) * 1.2 })
		end
		return points
	end
	local list = {}
	for n = 1, 6 do
		list[n] = flat(kit, "sun" .. n, function(card, k)
			card.step = 0.012
			local function first(points: Points, share: number): Points
				local out: Points = {}
				for i = 1, max(2, floor(#points * share)) do
					out[i] = points[i]
				end
				return out
			end
			local seed = if n > 4 then n else 5
			local disc, beams = shake(round(), 0.02, seed), shake(rays(), 0.03, seed)
			local body, around = Brush.smooth(disc, true, 3), Brush.smooth(beams, true, 3)
			if n >= 4 then
				card:Rim(around, 0.12, k.paper)
				if n == 4 then
					card:Fill(around, k.paper)
					dots(card, around, 0.72, 0.31, k.print, 12)
				else
					card:Fill(around, k.dot)
					card:Fill(oval(0.05, -0.05, 1.03, 1.03), k.print)
					dots(
						card,
						Brush.smooth({
							{ 0.98, 0.1 },
							{ 0.6, -0.74 },
							{ -0.1, -0.98 },
							{ -0.8, -0.6 },
							{ -0.2, -0.62 },
							{ 0.5, -0.32 },
						}, true, 3),
						0.19,
						0.06,
						k.dot
					)
				end
			end
			if n < 3 then
				pen(
					card,
					Brush.smooth(first(disc, if n == 1 then 0.6 else 1), n == 2, 3),
					0.1,
					k.ink,
					{ closed = n == 2 }
				)
				if n == 2 then
					pen(card, Brush.smooth(first(beams, 0.55), false, 3), 0.085, k.ink)
				end
				return
			end
			pen(card, body, 0.1, k.ink, { closed = true })
			pen(card, around, 0.085, k.ink, { closed = true })
			card:Up(0.012)
			for side = -1, 1, 2 do
				if n > 3 then
					card:Fill(oval(side * 0.58, -0.14, 0.17, 0.12), k.red)
				end
				if n == 6 and side == 1 then
					pen(
						card,
						Brush.smooth({ { 0.16, 0.22 }, { 0.36, 0.13 }, { 0.54, 0.26 } }, false, 3),
						0.1,
						k.ink
					)
				else
					card:Fill(oval(side * 0.34, 0.2, 0.105, if side < 0 then 0.19 else 0.15), k.ink)
					card:Fill(oval(side * 0.34 - 0.03, 0.27, 0.04, 0.05), k.white)
				end
			end
			pen(
				card,
				Brush.smooth({ { -0.46, -0.16 }, { -0.24, -0.42 }, { 0.12, -0.46 }, { 0.5, -0.1 } }, false, 4),
				0.1,
				k.ink
			)
			pen(card, Brush.smooth({ { 0.4, -0.12 }, { 0.52, -0.08 }, { 0.6, -0.0 } }, false, 3), 0.07, k.ink)
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

function Inkwell.asleep(kit: Any): Any
	local list = {}
	for n = 1, 4 do
		list[n] = flat(kit, "asleep" .. n, function(card, k)
			local coloured = n > 2
			local ear: Points = if n == 4
				then { { -0.42, 0.9 }, { -0.62, 1.3 }, { -0.5, 1.62 }, { -0.24, 1.5 }, { -0.2, 1.0 } }
				else {
					{ -0.42, 0.86 },
					{ -0.24, 0.9 },
					{ -0.06, 0.62 },
					{ -0.06, 0.24 },
					{ -0.28, 0.16 },
					{ -0.4, 0.42 },
				}
			local eyes: Points = { { -0.98, 0.52 }, { -0.86, 0.45 }, { -0.74, 0.53 } }
			local o: Any = {
				bodies = {
					{
						{ -1.42, 0.16 },
						{ -1.38, 0.42 },
						{ -1.1, 0.56 },
						{ -0.86, 0.88 },
						{ -0.46, 0.94 },
						{ -0.12, 1.06 },
						{ 0.42, 1.2 },
						{ 0.98, 1.0 },
						{ 1.26, 0.56 },
						{ 1.2, 0.12 },
						{ 0.7, 0.0 },
						{ -0.3, 0.0 },
						{ -1.1, 0.0 },
					},
				},
				lines = {
					{ { 1.2, 0.2 }, { 1.56, 0.1 }, { 1.7, 0.32 }, { 1.52, 0.5 }, { 1.44, 0.34 } },
					{ { 0.5, 0.14 }, { 0.62, 0.52 }, { 1.0, 0.6 } },
					{ { -1.3, 0.2 }, { -1.12, 0.14 }, { -0.98, 0.22 } },
					if n < 4 then eyes else { { -0.98, 0.66 }, { -0.86, 0.72 }, { -0.74, 0.68 } },
				},
				tints = if coloured
					then {
						{
							{
								{ -0.1, 0.94 },
								{ 0.42, 1.1 },
								{ 0.9, 0.94 },
								{ 1.16, 0.54 },
								{ 0.8, 0.4 },
								{ 0.2, 0.5 },
							},
							k.red,
							0xFF8F7A,
							0.24,
						},
					}
					else {},
				spots = { { -1.4, 0.38, 0.12, 0.1 } },
				seed = n + 20,
			}
			if n == 4 then
				eye(o, k, -0.86, 0.5, 0.1, -0.3)
			end
			draw(card, k, o)
			draw(card, k, {
				bodies = { ear },
				tints = if coloured then { { ear, k.print, k.dot, 0.2 } } else {},
				lip = 0,
				seed = n + 2,
			})
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── She, before she was coloured in ─────────────────────────────────────────────────

function Inkwell.she(kit: Any): Any
	local list = {}
	for n = 1, 4 do
		list[n] = flat(kit, "she" .. n, function(card, k)
			local up = n > 2
			local seed = n
			local function legs()
				draw(card, k, {
					bodies = {
						{ { -0.62, 1.2 }, { -0.2, 1.2 }, { -0.24, 0.3 }, { -0.6, 0.3 } },
						{ { 0.2, 1.2 }, { 0.62, 1.2 }, { 0.6, 0.3 }, { 0.24, 0.3 } },
						-- Paper boats.
						{ { -1.02, 0.4 }, { -0.1, 0.4 }, { -0.24, 0.02 }, { -0.78, 0.02 } },
						{ { 0.1, 0.4 }, { 1.02, 0.4 }, { 0.78, 0.02 }, { 0.24, 0.02 } },
					},
					steps = 2,
					seed = seed,
				})
			end
			local function arms()
				local right: Points = if up
					then {
						{ 0.7, 2.5 },
						{ 1.2, 2.6 },
						{ 1.62, 3.0 },
						{ 1.9, 2.76 },
						{ 1.5, 2.2 },
						{ 0.8, 1.95 },
					}
					else { { 0.62, 2.5 }, { 1.06, 2.2 }, { 1.42, 1.6 }, { 1.12, 1.42 }, { 0.8, 1.72 } }
				draw(card, k, {
					bodies = {
						{ { -0.62, 2.5 }, { -1.06, 2.2 }, { -1.42, 1.6 }, { -1.12, 1.42 }, { -0.8, 1.72 } },
						right,
					},
					lines = if up
						then { { { 1.72, 2.92 }, { 1.9, 3.14 } }, { { 1.8, 2.86 }, { 2.06, 3.0 } } }
						else {},
					seed = seed + 1,
				})
			end
			local function coat()
				draw(card, k, {
					bodies = {
						{
							{ -0.5, 2.62 },
							{ 0.5, 2.62 },
							{ 0.72, 2.0 },
							{ 1.12, 1.06 },
							{ 0.6, 0.98 },
							{ 0, 1.06 },
							{ -0.6, 0.98 },
							{ -1.12, 1.06 },
							{ -0.72, 2.0 },
						},
					},
					lines = {
						{ { -0.3, 2.6 }, { 0.0, 2.2 }, { 0.3, 2.6 } },
						{ { -0.2, 1.8 }, { -0.34, 1.06 } },
						{ { 0.24, 1.8 }, { 0.42, 1.06 } },
						{ { 0.0, 2.2 }, { 0.02, 1.86 } },
					},
					seed = seed + 2,
				})
			end
			local function head()
				local lift = if up then 0.07 else 0
				-- The bob, and what has run out of it.
				draw(card, k, {
					bodies = {
						{
							{ -1.24, 3.5 },
							{ -1.26, 4.2 },
							{ -0.7, 4.7 },
							{ 0.7, 4.7 },
							{ 1.26, 4.2 },
							{ 1.24, 3.5 },
							{ 1.3, 2.9 },
							{ 1.18, 2.5 },
							{ 1.02, 2.86 },
							{ 0.9, 2.66 },
							{ 0.76, 2.94 },
							{ -0.76, 2.94 },
							{ -0.9, 2.6 },
							{ -1.04, 2.88 },
							{ -1.2, 2.44 },
							{ -1.32, 2.9 },
						},
					},
					seed = seed + 3,
				})
				local function strand(side: number): Points
					return { { side * 1.06, 3.9 }, { side * 1.1, 3.4 }, { side * 1.04, 3.02 } }
				end
				draw(card, k, {
					bodies = {
						{
							{ -0.92, 3.5 },
							{ -0.9, 4.0 },
							{ 0, 4.3 },
							{ 0.9, 4.0 },
							{ 0.92, 3.5 },
							{ 0.62, 2.96 },
							{ 0, 2.78 },
							{ -0.62, 2.96 },
						},
					},
					lines = {
						strand(-1),
						strand(1),
						if up
							then { { -0.1, 3.06 }, { 0, 3.13 }, { 0.1, 3.06 }, { 0, 2.98 }, { -0.1, 3.06 } }
							else { { -0.18, 3.08 }, { 0, 3.0 }, { 0.2, 3.1 } },
					},
					spots = {
						{ -0.42, 3.46 + lift, 0.15, 0.23 },
						{ 0.42, 3.46 + lift, 0.15, 0.23 },
						{ -0.45, 3.55 + lift * 2, 0.06, 0.075, k.white },
						{ 0.39, 3.55 + lift * 2, 0.06, 0.075, k.white },
					},
					lip = 0,
					seed = seed + 4,
				})
				-- A fringe, five strands; then the hat, askew, its brim folded up.
				draw(card, k, {
					bodies = {
						{
							{ -1.02, 3.86 },
							{ -0.78, 4.06 },
							{ -0.52, 3.74 },
							{ -0.3, 4.04 },
							{ -0.02, 3.72 },
							{ 0.24, 4.04 },
							{ 0.5, 3.76 },
							{ 0.76, 4.08 },
							{ 1.02, 3.86 },
							{ 0.96, 4.44 },
							{ 0, 4.7 },
							{ -0.96, 4.44 },
						},
					},
					lip = 0,
					seed = seed + 6,
				})
				draw(card, k, {
					bodies = {
						{
							{ -0.98, 4.7 },
							{ -0.5, 5.02 },
							{ 0.16, 5.74 },
							{ 0.7, 4.92 },
							{ 1.0, 4.5 },
							{ 0, 4.5 },
						},
						{
							{ -1.74, 4.74 },
							{ -1.2, 4.24 },
							{ 0, 4.3 },
							{ 1.2, 4.06 },
							{ 1.68, 4.42 },
							{ 0.8, 4.62 },
							{ 0, 4.76 },
							{ -0.8, 4.8 },
						},
					},
					lines = {
						{ { 0.16, 5.62 }, { 0.08, 4.82 } },
						{ { -0.6, 4.56 }, { -0.1, 4.54 }, { 0.5, 4.42 } },
					},
					steps = 2,
					shake = 0.02,
					seed = seed + 5,
				})
			end
			legs()
			arms()
			coat()
			head()
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

-- ─── The pen itself ──────────────────────────────────────────────────────────────────

function Inkwell.nib(kit: Any): Any
	return flat(kit, "nib", function(card, k)
		card.step = 0.03
		local nib = Brush.smooth({
			{ 0, 0 },
			{ 0.42, 1.6 },
			{ 1.3, 4.2 },
			{ 1.95, 6.3 },
			{ 1.7, 8.0 },
			{ 1.3, 9.2 },
			{ -1.3, 9.2 },
			{ -1.7, 8.0 },
			{ -1.95, 6.3 },
			{ -1.3, 4.2 },
			{ -0.42, 1.6 },
		}, true, 4)
		local holder = { -1.45, 9.0, 1.45, 9.0, 1.7, 22, -1.7, 22 }
		card:Rim(holder, 0.34, k.paper)
		card:Rim(nib, 0.34, k.paper)
		card:Rim(holder, 0.18, k.ink)
		card:Rim(nib, 0.18, k.ink)
		card:Fill(holder, k.red)
		card:Fill({ 0.5, 9.0, 1.45, 9.0, 1.7, 22, 0.7, 22 }, k.mix(k.red, 0x7A1E5C, 0.4))
		card:Fill({ -1.0, 10.4, -0.6, 10.4, -0.7, 22, -1.15, 22 }, k.mix(k.red, 0xFFFFFF, 0.6))
		card:Fill({ -1.62, 8.9, 1.62, 8.9, 1.62, 10.0, -1.62, 10.0 }, k.ink)
		card:Fill({ -1.44, 9.05, 1.44, 9.05, 1.44, 9.85, -1.44, 9.85 }, k.blue)
		card:Fill(nib, k.print)
		card:Fill(
			Brush.smooth({
				{ 0.05, 0.2 },
				{ 0.42, 1.6 },
				{ 1.3, 4.2 },
				{ 1.95, 6.3 },
				{ 1.7, 8.0 },
				{ 1.3, 9.0 },
				{ 0.8, 8.9 },
				{ 1.0, 6.3 },
				{ 0.5, 3.6 },
			}, true, 3),
			k.dot
		)
		pen(
			card,
			Brush.smooth({ { -0.7, 3.6 }, { -1.3, 5.6 }, { -1.36, 6.8 }, { -1.1, 8.2 } }, false, 4),
			0.26,
			0xFFF3B0
		)
		pen(card, { 0, 0.4, 0, 6.2 }, 0.14, k.ink, { even = true })
		card:Fill(oval(0, 6.4, 0.42, 0.42), k.ink)
		-- It looks where it goes.
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.62, 7.6, 0.34, 0.42), k.white)
			card:Fill(oval(side * 0.56, 7.42, 0.17, 0.22), k.ink)
		end
		-- Dipped too deep.
		wet(
			card,
			k,
			turned(Brush.smooth({
				{ 0, -0.3 },
				{ 0.34, 0.2 },
				{ 0.62, 1.8 },
				{ 1.12, 3.3 },
				{ 0.86, 3.7 },
				{ 0.52, 3.2 },
				{ 0.2, 3.9 },
				{ -0.12, 4.3 },
				{ -0.42, 3.5 },
				{ -0.78, 3.0 },
				{ -0.98, 3.2 },
				{ -0.62, 1.8 },
				{ -0.34, 0.2 },
			}, true, 4)),
			1.6,
			0
		)
	end)
end

function Inkwell.lawn(kit: Any): Any
	local list = {}
	for n, gap in { 2.2, 1.25 } do
		list[n] = lies(kit, "lawn" .. n, function(card, k)
			dots(card, ring(0, 0, 16, 24), gap, gap * 0.41, k.green, if n == 1 then 10 else 6)
		end)
	end
	return Toon.flip(kit, list)
end

function Inkwell.stroke(kit: Any): Any
	return flat(kit, "stroke", function(card, k)
		card.step = 0.002
		local points: Points = {}
		for i = 0, 14 do
			points[i + 1] = { i / 14 * 2.5, 0.034 * sin(i * 0.95) * (1 - i / 20) }
		end
		local path = Brush.smooth(points, false, 3)
		pen(card, path, 0.105, k.halo)
		card:Up(0.004)
		pen(card, path, 0.062, k.ink)
	end)
end

function Inkwell.sheet(kit: Any): Any
	return flat(kit, "sheet", function(card, k)
		card.step = 0.002
		card:Fill({ 0, -1.24, 4.4, -1.24, 4.4, 1.24, 0, 1.24 }, k.print)
		dots(card, { 0.06, -1.2, 4.34, -1.2, 4.34, 1.2, 0.06, 1.2 }, 0.2, 0.062, k.dot, 7)
		-- The corner has been folded over, and somebody was bored.
		card:Fill({ 4.4, 1.24, 3.86, 1.24, 4.4, 0.7 }, k.ink)
		card:Fill({ 3.88, 1.24, 3.88, 0.72, 4.4, 0.72 }, k.shade)
		card:Fill({ 3.9, 1.22, 3.9, 0.74, 4.38, 0.74 }, k.paper)
	end)
end

-- ─── The land ────────────────────────────────────────────────────────────────────────

-- { how high, how much, how often, from where, how near }
local HILLS = {
	{ 8.2, 2.4, 0.17, 1.0, 0, 0x8C9BFF, 0x5C6BE8 },
	{ 4.9, 1.9, 0.21, 2.9, 1.4, 0xFF9A80, 0xFF5B45 },
	{ 2.1, 1.1, 0.16, 0.4, 2.8, 0xFFD74E, 0xF58A1F },
}
local EDGE = 34

local function high(n: number, x: number): number
	local h = HILLS[n]
	return h[1] + h[2] * sin(x * h[3] + h[4]) + 0.3 * sin(x * 0.7 + n)
end

local FLOWERS = {
	{ -5.4, 1.5, 6.6, 1 },
	{ -7.6, 2.0, 5.6, 2 },
	{ -10.6, 1.5, 6.2, 3 },
	{ 5.6, 1.7, 6.4, 3 },
	{ 8.0, 1.4, 6.8, 2 },
	{ 10.4, 2.1, 5.6, 1 },
	{ 13.8, 1.7, 6.0, 2 },
	{ -14.2, 2.0, 5.8, 1 },
}
local REACH = { 3.4, 6.4, 9.6, 13.6, 20, 40 }
Inkwell.LINES = #REACH

local function lumpy(x: number, y: number, rx: number, ry: number, bumps: number, seed: number): Path
	local path: Path = {}
	for i = 0, bumps * 5 - 1 do
		local a = i / (bumps * 5) * 2 * pi + seed
		local r = 0.86 + 0.24 * abs(sin(a * bumps / 2 - seed * bumps / 2)) ^ 0.7
		table.insert(path, x + cos(a) * rx * r)
		table.insert(path, y + sin(a) * ry * r)
	end
	return path
end

local function land(card: Any, k: Any, stage: number)
	local lines = stage <= #REACH
	local reach = if lines then REACH[stage] else nil
	local much = stage - #REACH -- 1 dots too large, 2 small, 3 so small that they are colour
	local GAP, SIZE, SIDES = { 2.4, 1.55 }, { 1.03, 0.68 }, { 8, 5 }
	local colours = { k.print, k.red, k.blue }
	card.step = 0.03

	-- One thing: its colour as far as it has come, and its line.
	local function thing(path: Path, colour: number, dot: number?, wide: number, small: number?)
		if much == 3 then
			card:Fill(path, colour)
			if dot then
				dots(card, path, 1.2, 0.22, dot, 5)
			end
		else
			card:Fill(path, k.paper)
			if much > 0 then
				local s = small or 1
				dots(card, path, GAP[much] * s, SIZE[much] * s, colour, SIDES[much])
			end
		end
		pen(card, path, wide, k.ink, { closed = true, reach = reach })
		card:Up(0.03)
	end
	local function on(x: number): boolean
		return not reach or abs(x) < reach - 1
	end

	card.z = 0
	if much > 0 and much < 3 then
		dots(
			card,
			{ -EDGE, 3, EDGE, 3, EDGE, 25, -EDGE, 25 },
			GAP[much] * 1.35,
			SIZE[much] * 1.2,
			0x6FCBFF,
			SIDES[much],
			function(u, v)
				return v < high(1, u) - 1.4
			end
		)
	end
	-- Clouds, two of them, and what goes for birds.
	for i, row in { { -13, 16.2, 4.2, 1.5 }, { 14.5, 18.4, 3.6, 1.3 }, { -2.5, 19.6, 2.6, 0.9 } } do
		if on(row[1]) then
			thing(lumpy(row[1], row[2], row[3], row[4], 6, i), 0xFFFFFF, nil, 0.24)
		end
	end
	for n, h in HILLS do
		card.z = -h[5]
		local points: Points = {}
		for i = 0, 34 do
			local x = -EDGE + i * 2
			points[i + 1] = { x, high(n, x) }
		end
		local top = Brush.smooth(points, false, 2)
		local path = table.clone(top)
		for _, value in { EDGE, -1, -EDGE, -1 } do
			table.insert(path, value)
		end
		local function behind(u: number, v: number): boolean
			return HILLS[n + 1] ~= nil and v < high(n + 1, u) - 1.2
		end
		if much == 3 then
			card:Fill(path, h[6])
			dots(card, path, 1.8, 0.33, h[7], 5, behind)
		else
			card:Fill(path, k.paper)
			if much > 0 then
				dots(card, path, GAP[much], SIZE[much], h[6], SIDES[much], behind)
			end
		end
		pen(card, top, 0.3, k.ink, { reach = reach, even = true })
		card:Up(0.03)
		if n == 1 then
			-- A wood of three, one of them does not like it there.
			for i, x in { -9.4, -7.2, 16.4, 18.6 } do
				if on(x) then
					local y, r = high(1, x), 1.2 + 0.25 * sin(i * 2)
					pen(card, { x, y - 0.4, x + 0.1, y + 1.6 }, 0.34, k.ink, { even = true })
					thing(
						lumpy(x, y + 2.4, r, r * 1.15, 5, i),
						if i % 2 == 0 then k.green else k.print,
						nil,
						0.22,
						0.6
					)
				end
			end
		elseif n == 2 then
			-- A house. The chimney smokes a line.
			local x, y = -12.6, high(2, -12.6) - 0.3
			if on(x) then
				local smoke: Points = {}
				for i = 0, 12 do
					smoke[i + 1] =
						{ x + 0.9 + 0.2 * i + 0.4 * sin(i * 1.4), y + 4.3 + 0.24 * i + 0.4 * cos(i * 1.4) }
				end
				pen(card, Brush.smooth(smoke, false, 3), 0.16, k.ink)
				thing(
					{ x - 1.4, y, x + 1.5, y, x + 1.6, y + 2.2, x - 1.5, y + 2.1 },
					0xFFFFFF,
					nil,
					0.22,
					0.5
				)
				thing({ x - 2.0, y + 2.0, x + 2.1, y + 2.1, x + 0.2, y + 4.1 }, k.red, nil, 0.22, 0.5)
				thing({ x - 0.5, y, x + 0.4, y, x + 0.4, y + 1.3, x - 0.5, y + 1.3 }, k.blue, nil, 0.16, 0.4)
			end
		else
			for i, x in { -17.6, 16.8, 20.4 } do
				if on(x) then
					local y = high(3, x)
					pen(card, { x, y - 0.4, x - 0.1, y + 2.2 }, 0.36, k.ink, { even = true })
					thing(
						lumpy(x, y + 3.2, 1.7, 1.8, 6, i),
						if i == 2 then k.red else k.green,
						nil,
						0.24,
						0.7
					)
				end
			end
		end
	end
	for i, f in FLOWERS do
		local x, tall, near, tint = f[1], f[2], f[3], f[4]
		if not on(x) then
			continue
		end
		card.z = -near
		pen(
			card,
			Brush.smooth({ { x + 0.3, -0.1 }, { x - 0.1, tall * 0.5 }, { x, tall } }, false, 4),
			0.13,
			k.ink,
			{ even = true }
		)
		pen(
			card,
			Brush.smooth(
				{ { x + 0.04, 0.4 }, { x + 0.5, 0.62 }, { x + 0.72, 0.98 }, { x + 0.3, 0.86 }, { x, 0.5 } },
				false,
				3
			),
			0.1,
			k.ink
		)
		card:Up(0.03)
		local petals: Points = {}
		for n = 0, 19 do
			local a = n / 20 * 2 * pi + i
			local r = 0.5 + 0.2 * cos(5 * (a - i))
			petals[n + 1] = { x + cos(a) * r, tall + 0.2 + sin(a) * r }
		end
		thing(Brush.smooth(petals, true, 2), colours[tint], nil, 0.11, 0.2)
		thing(oval(x, tall + 0.2, 0.2, 0.2), if tint == 1 then k.red else k.print, nil, 0.08, 0.1)
	end
end

function Inkwell.land(kit: Any): Any
	local list = {}
	for stage = 1, #REACH + 3 do
		list[stage] = flat(kit, "land" .. stage, function(card, k)
			land(card, k, stage)
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

-- What stands behind her afterwards. She hides its middle, so everything in it happens at the sides.
local TORN: Points = {
	{ -3.9, 0.1 },
	{ -2.6, 0.24 },
	{ -1.2, 0.06 },
	{ 0.4, 0.22 },
	{ 1.9, 0.04 },
	{ 3.8, 0.2 },
	{ 3.98, 1.9 },
	{ 3.82, 3.3 },
	{ 3.96, 4.8 },
	{ 3.8, 6.3 },
	{ 2.2, 6.44 },
	{ 0.6, 6.3 },
	{ -1.1, 6.46 },
	{ -2.55, 6.42 },
	{ -3.96, 5.05 },
	{ -3.98, 4.4 },
	{ -3.8, 2.4 },
}

local function page(card: Any, k: Any, stage: number)
	card.step = 0.02
	local sheet = {}
	for _, p in TORN do
		table.insert(sheet, p[1])
		table.insert(sheet, p[2])
	end
	card:Rim(sheet, 0.09, k.ink)
	card:Fill(sheet, k.paper)
	if stage == 2 then
		local arms = {}
		for i = 0, 8 do
			arms[i + 1] = { i * 40 + 8 * sin(i * 3), 2.3 + 0.5 * sin(i * 2.4), 0.26 + 0.05 * sin(i * 5) }
		end
		wet(card, k, turned(splat(1.4, arms, 0, 3.4)), 1.2)
	elseif stage > 2 then
		local function part(path: Path, colour: number, dot: number?, wide: number, small: number?)
			if stage == 5 then
				card:Fill(path, colour)
				if dot then
					dots(card, path, 0.46, 0.1, dot, 6)
				end
			elseif stage == 4 then
				card:Fill(path, k.paper)
				dots(card, path, 0.62 * (small or 1), 0.25 * (small or 1), colour, 9)
			else
				card:Fill(path, k.paper)
			end
			pen(card, path, wide, k.ink, { closed = true })
			card:Up(0.02)
		end
		part({ -3.55, 0.5, 3.55, 0.5, 3.55, 6.05, -3.55, 6.05 }, 0x7FD6FF, 0xA6E6FF, 0.11)
		part(lumpy(-2.5, 4.55, 0.8, 0.34, 6, 2), 0xFFFFFF, nil, 0.09, 0.5)
		local function hill(a: number, b: number, d: number): Path
			local path = { 3.55, 0.5 }
			for i = 0, 14 do
				local x = 3.55 - i * 7.1 / 14
				table.insert(path, x)
				table.insert(path, a + b * sin(x * 0.8 + d))
			end
			table.insert(path, -3.55)
			table.insert(path, 0.5)
			return path
		end
		part(hill(3.5, 0.55, 0.6), 0x8C9BFF, 0x5C6BE8, 0.11)
		part(hill(2.5, 0.42, 3.1), 0xFF9A80, 0xFF5B45, 0.11)
		part(hill(1.5, 0.2, 5.2), k.green, 0x4FBF4A, 0.11)
		for i, f in { { -2.9, 2.5, 1 }, { -2.05, 1.8, 3 }, { 2.95, 2.3, 2 }, { 2.2, 1.7, 1 } } do
			local x, y = f[1], f[2]
			pen(
				card,
				Brush.smooth({ { x + 0.16, 0.7 }, { x - 0.06, y * 0.6 }, { x, y } }, false, 3),
				0.1,
				k.ink,
				{ even = true }
			)
			local petals: Points = {}
			for n = 0, 19 do
				local a = n / 20 * 2 * pi
				local r = 0.42 + 0.16 * cos(5 * a)
				petals[n + 1] = { x + cos(a + i) * r, y + sin(a + i) * r }
			end
			part(Brush.smooth(petals, true, 2), ({ k.print, k.red, k.white })[f[3]], nil, 0.085, 0.4)
			part(oval(x, y, 0.15, 0.15), if f[3] == 1 then k.red else k.print, nil, 0.06, 0.2)
		end
	end
	-- One corner has come over, and shows what is printed on the back.
	local corner = { -3.96, 5.05, -2.55, 6.42, -2.75, 5.2 }
	card:Rim(corner, 0.08, k.ink)
	card:Fill(corner, k.print)
	dots(card, corner, 0.26, 0.075, k.dot, 8)
end

function Inkwell.page(kit: Any, most: number?): Any
	local list = {}
	for stage = 1, most or 5 do
		list[stage] = flat(kit, "page" .. stage, function(card, k)
			page(card, k, stage)
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

function Inkwell.white(kit: Any): Any
	return Toon.thing(kit, "inkwell.white", function(w, c)
		local k = tones(w, c)
		local room = Room.new(w, { far = 44 })
		-- One page, wall and floor; only where it bends it is a breath darker.
		local bend = k.mix(k.paper, k.shade, 0.35)
		-- (in steps: one face from the horizon to the top would cut through the sky of dots)
		local rows = { { -4, bend }, { 0, bend } }
		for _, up in { 7, 20, 32, 44, 56, 70, 90 } do
			table.insert(rows, { up, k.paper })
		end
		room:Wall(rows)
		room:Floor({ { 0, k.paper }, { 26, k.paper }, { 44, bend } })
		return room.shape
	end, Room.PLAIN)
end

function Inkwell.bright(kit: Any): Any
	return Toon.thing(kit, "inkwell.bright", function(w, c)
		local k = tones(w, c)
		local room = Room.new(w, { far = 44 })
		room:Wall({ { -4, 0xC9F1FF }, { 14, 0xC9F1FF }, { 30, 0x8FDDFF }, { 52, 0x4FC0FF }, { 90, 0x39A8F5 } })
		local dark = k.mix(k.green, 0x1FA86A, 0.35)
		room:Floor({ { 0, k.mix(k.green, k.print, 0.35) }, { 7, k.green }, { 20, dark }, { 44, dark } })
		return room.shape
	end, Room.PLAIN)
end

-- V is what everybody here scales with: how large, and how deep a drawing may be.
function Inkwell.size(much: number, tall: number?): Vector3
	return V(much, tall or much, 0.3)
end

return Inkwell
