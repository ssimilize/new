--!native
--[[
	Socks: the hoard of the Lord of Lost Socks (set dragonlord). Odd socks that are small dragons, the mountain they come from,
	the machine that eats every second one, and the great dragon who has waited for the other one all his life.

		Socks.puppet(kit, kind 1..5, open, left?) -> thing   a sock dragon from the side, it looks to the right (or left); about one unit to each
		                                      side, its middle at the origin
		Socks.wing(kit, kind, left?) -> thing        its wing, the root at the origin; flap it by its height
		Socks.sock(kit, kind 0..6) -> thing   a sock that hangs, one unit long, its upper edge at the origin. 0 is THE sock
		Socks.heap(kit, kind 1..3) -> thing   a hill of socks: 1 wide, 2 high, 3 the front edge. Its foot at the origin, 1 to
		                                      each side
		Socks.flood(kit) -> thing             socks and nothing else, 2.7 to each side, 1.6 up and down
		Socks.machine(kit, open) -> thing     a washing machine with a face; its feet at the origin, 1.7 to each side, 4.2 high;
		                                      the middle of its door is at Socks.DOOR
		Socks.load(kit) -> thing              what goes round in it, 1 to its edge
		Socks.foam(kit, kind 1..2) -> thing   a heap of foam on the ground
		Socks.head(kit, dark?) Socks.face(kit, "cross" "wide" "wet" "cry" "joy" "wink" "roar")    the great dragon, a head one to each side
		Socks.gleam(kit)                      his eyes in the dark, in the same place as in his face
		Socks.chest(kit) Socks.wings(kit)     what is behind it: foot / root at the origin, in heads
		Socks.claw(kit, open) -> thing        his hand, from the front; what lies on it lies at the origin
		Socks.tears(kit, 1..2) -> thing       to be put on the head: two fountains
		Socks.fire(kit, 1..3) -> thing        a wall of fire, 14 to each side, about 5 high: 1 behind, 3 before
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi = math.sin, math.cos, math.pi
local Brush = Toon.Brush
local CARD = { line = 0, tones = false }

local Socks = { DOOR = Vector3.new(0, 1.75, 0) }

function Socks.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.main, 0x16080F, 0.7),
		black = c.main,
		slate = mix(c.main, 0x8A7A9A, 0.3),
		red = c.second,
		deep = mix(c.second, c.main, 0.45),
		wine = mix(c.second, 0x1C0612, 0.7),
		cream = c.accent,
		bone = mix(c.accent, c.second, 0.28),
		gold = c.metal,
		ember = c.glow,
		light = mix(c.glow, 0xFFE070, 0.8),
		white = 0xFBFAFF,
		shade = 0xC9C4E2,
	}
end

-- { ground, second, pattern }
local THE = { 0x2FC9C4, 0xFBFAFF, "stripes" }
local PAIRS = {
	{ 0xFF6FA8, 0xFFE05A, "dots" },
	{ 0x8FD14A, 0x7A4AD0, "stripes" },
	{ 0xFF9A3C, 0xFFF1D6, "wave" },
	{ 0x4A8CF0, 0x1F2F7A, "dots" },
	{ 0xF7D43C, 0xE0402E, "stripes" },
	{ 0xB07AE8, 0xFFD0EC, "wave" },
}

local function hash(i: number, n: number): number
	local x = sin(i * 127.1 + n * 311.7) * 43758.5453
	return x - math.floor(x)
end

-- A line through points as a list of points close together, and how wide it is at each.
local function trace(points: { Any }, widths: { number }, steps: number?): ({ Any }, { number })
	local path = Brush.smooth(points, false, steps or 6)
	local line, wide = {}, {}
	local n = #path / 2
	for i = 1, n do
		line[i] = { path[i * 2 - 1], path[i * 2] }
		local at = (i - 1) / (n - 1) * (#widths - 1) + 1
		local low = math.min(math.floor(at), #widths - 1)
		wide[i] = widths[low] + (widths[low + 1] - widths[low]) * (at - low)
	end
	return line, wide
end

-- A part of that line, cut off straight at both ends: cuffs, stripes, legs.
local function piece(
	card: Any,
	line: { Any },
	wide: { number },
	from: number,
	to: number,
	more: number,
	colour: number
)
	local n = #line
	local one, two = {}, {}
	local first, last = from * (n - 1) + 1, to * (n - 1) + 1
	local function side(at: number)
		local i = math.clamp(math.floor(at), 1, n - 1)
		local share = at - i
		local a, b = line[i], line[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local size = math.max(math.sqrt(dx * dx + dy * dy), 1e-6)
		local x, y = a[1] + dx * share, a[2] + dy * share
		local half = (wide[i] + (wide[i + 1] - wide[i]) * math.clamp(share, 0, 1) + more) / 2
		table.insert(one, x - dy / size * half)
		table.insert(one, y + dx / size * half)
		table.insert(two, x + dy / size * half)
		table.insert(two, y - dx / size * half)
	end
	side(first)
	for i = math.floor(first) + 1, math.ceil(last) - 1 do
		if i - first > 0.15 and last - i > 0.15 then
			side(i)
		end
	end
	side(last)
	for i = #two - 1, 1, -2 do
		table.insert(one, two[i])
		table.insert(one, two[i + 1])
	end
	card:Fill(one, colour)
end

-- ─── Sock dragons ────────────────────────────────────────────────────────────────────

local NECK =
	{ { -0.5, -0.78 }, { -0.42, -0.34 }, { -0.3, 0.08 }, { -0.04, 0.36 }, { 0.34, 0.4 }, { 0.7, 0.32 } }
local THICK = { 0.5, 0.42, 0.44, 0.56, 0.52, 0.46 }

function Socks.puppet(kit: Any, kind: number, open: boolean, left: boolean?): Any
	return Toon.thing(kit, "socks.puppet" .. kind .. tostring(open) .. tostring(left), function(w, c)
		local card, k = Toon.card(w, left), Socks.colours(w, c)
		local one = PAIRS[kind] or THE
		local ground, second = one[1], one[2]
		local line, wide = trace(NECK, THICK)
		local rim = 0.13
		-- Felt on its back, two horns.
		for i = 0, 4 do
			local a = 0.12 + i * 0.15
			local p = line[math.floor(a * (#line - 1)) + 1]
			local x, y = p[1] - 0.24, p[2] + 0.1 * i / 4
			local path = { x + 0.1, y - 0.14, x - 0.17, y + 0.08, x + 0.12, y + 0.14 }
			card:Rim(path, 0.05, k.ink)
			card:Fill(path, second)
		end
		for i = 0, 1 do
			local horn = { { -0.16 + i * 0.26, 0.5 }, { -0.24 + i * 0.27, 0.74 }, { -0.4 + i * 0.3, 0.92 } }
			card:Line(horn, { 0.25, 0.19, 0.08 }, k.ink)
			card:Line(horn, { 0.16, 0.1, 0.02 }, k.cream)
		end
		-- The lower jaw, when it snaps.
		if open then
			local jaw = { { 0.06, 0.16 }, { 0.38, 0.0 }, { 0.68, -0.1 } }
			card:Line(jaw, { 0.36, 0.38, 0.34 }, k.ink)
			card:Fill(Brush.oval(0.7, -0.1, 0.18, 0.17), k.ink)
			card:Line(jaw, { 0.24, 0.26, 0.22 }, ground)
			card:Fill(Brush.oval(0.7, -0.1, 0.12, 0.115), second)
			card:Fill({ 0.16, 0.22, 0.86, 0.2, 0.78, 0.02, 0.4, 0.09 }, k.wine)
			card:Line({ { 0.34, 0.13 }, { 0.6, 0.07 }, { 0.8, 0.1 } }, { 0.05, 0.1, 0.05 }, 0xFF7A8A)
		end
		piece(card, line, wide, 0, 1, rim, k.ink)
		card:Fill(Brush.oval(0.72, 0.315, 0.29, 0.295), k.ink)
		piece(card, line, wide, 0, 1, 0, ground)
		card:Fill(Brush.oval(0.72, 0.315, 0.225, 0.23), second)
		-- The pattern on the leg.
		if one[3] == "stripes" then
			for i = 0, 2 do
				piece(card, line, wide, 0.22 + i * 0.14, 0.29 + i * 0.14, 0, second)
			end
		elseif one[3] == "wave" then
			for i = 0, 1 do
				local p, q = line[math.floor((0.25 + i * 0.2) * (#line - 1)) + 1], wide[1] * 0.4
				card:Line({
					{ p[1] - q, p[2] - 0.05 },
					{ p[1] - q * 0.4, p[2] + 0.09 },
					{ p[1] + q * 0.2, p[2] - 0.06 },
					{ p[1] + q * 0.95, p[2] + 0.05 },
				}, 0.08, second, 3)
			end
		else
			for i = 0, 5 do
				local p = line[math.floor((0.18 + i * 0.075) * (#line - 1)) + 1]
				card:Fill(Brush.oval(p[1] + (if i % 2 == 0 then -0.09 else 0.09), p[2], 0.055, 0.055), second)
			end
		end
		-- The cuff is its foot end: ribs.
		piece(card, line, wide, -0.06, 0.15, 0.22, k.ink)
		piece(card, line, wide, -0.03, 0.125, 0.09, second)
		for i = -1, 1 do
			card:Line({ { -0.5 + i * 0.15, -0.78 }, { -0.475 + i * 0.15, -0.62 } }, 0.035, k.ink)
		end
		-- An eye of felt with a button in it; a mouth of thread.
		card:Fill(Brush.oval(0.17, 0.46, 0.19, 0.2), k.ink)
		card:Fill(Brush.oval(0.17, 0.46, 0.15, 0.16), k.white)
		card:Fill(Brush.oval(0.21, 0.46, 0.1, 0.11), k.ink)
		card:Fill(Brush.oval(0.17, 0.51, 0.036, 0.04), k.white)
		if open then
			for i = 0, 1 do
				local x = 0.5 + i * 0.2
				card:Fill({ x, 0.21, x + 0.1, 0.21, x + 0.05, 0.1 }, k.white)
			end
		else
			card:Line(
				{ { 0.42, 0.2 }, { 0.6, 0.15 }, { 0.8, 0.19 }, { 0.92, 0.27 } },
				{ 0.03, 0.045, 0.045, 0.02 },
				k.ink
			)
			card:Fill({ 0.56, 0.17, 0.66, 0.16, 0.6, 0.05 }, k.white)
		end
		card:Fill(Brush.oval(0.86, 0.4, 0.026, 0.034), k.ink)
		return card.shape
	end, CARD)
end

function Socks.wing(kit: Any, kind: number, left: boolean?): Any
	return Toon.thing(kit, "socks.wing" .. kind .. tostring(left), function(w, c)
		local card, k = Toon.card(w, left), Socks.colours(w, c)
		local one = PAIRS[kind] or THE
		local path = {
			0.08,
			-0.08,
			0.02,
			0.34,
			-0.5,
			0.86,
			-0.56,
			0.5,
			-0.8,
			0.44,
			-0.62,
			0.2,
			-0.74,
			-0.02,
			-0.4,
			0.04,
			-0.22,
			-0.12,
		}
		card:Rim(path, 0.055, k.ink)
		card:Fill(path, one[2])
		card:Line({ { -0.02, 0.04 }, { -0.12, 0.36 }, { -0.46, 0.74 } }, { 0.1, 0.07, 0.04 }, one[1])
		card:Line({ { -0.1, 0.24 }, { -0.42, 0.3 }, { -0.68, 0.4 } }, { 0.06, 0.05, 0.02 }, one[1])
		card:Line({ { -0.06, 0.12 }, { -0.36, 0.12 }, { -0.62, 0.04 } }, { 0.06, 0.05, 0.02 }, one[1])
		return card.shape
	end, CARD)
end

-- ─── Socks ───────────────────────────────────────────────────────────────────────────

local LEG = { { 0, 0 }, { 0, -0.3 }, { 0.01, -0.58 }, { 0.1, -0.78 }, { 0.28, -0.86 }, { 0.5, -0.87 } }
local FOOT = { 0.34, 0.31, 0.32, 0.37, 0.33, 0.3 }

local function sock(
	card: Any,
	k: Any,
	x: number,
	y: number,
	size: number,
	turn: number,
	kind: number,
	fine: boolean?
)
	local one = PAIRS[kind] or THE
	local s, n = sin(turn) * size, cos(turn) * size
	local function at(u: number, v: number): (number, number)
		return x + u * n - v * s, y + u * s + v * n
	end
	local points, widths = {}, {}
	for i, p in LEG do
		local u, v = at(p[1], p[2])
		points[i], widths[i] = { u, v }, FOOT[i] * size
	end
	-- In a heap one sees colours, not curves: a third of the triangles.
	local line, wide = trace(points, widths, if fine then 6 else 2)
	local function round(x2: number, y2: number, r: number): { number }
		if fine then
			return Brush.oval(x2, y2, r, r)
		end
		local path = {}
		for i = 0, 7 do
			table.insert(path, x2 + cos(i * pi / 4) * r)
			table.insert(path, y2 + sin(i * pi / 4) * r)
		end
		return path
	end
	local u, v = at(0.52, -0.87)
	local rim = 0.1 * size
	piece(card, line, wide, 0, 1, rim, k.ink)
	card:Fill(round(u, v, 0.15 * size + rim / 2), k.ink)
	piece(card, line, wide, 0.02, 1, 0, one[1])
	card:Fill(round(u, v, 0.15 * size), one[2])
	piece(card, line, wide, 0.88, 1, 0, one[2])
	-- The heel.
	local hu, hv = at(-0.01, -0.85)
	card:Fill(round(hu, hv, 0.115 * size), one[2])
	if one[3] == "dots" then
		for i = 0, 3 do
			local p = line[math.floor((0.27 + i * 0.11) * (#line - 1)) + 1]
			card:Fill(round(p[1] + (if i % 2 == 0 then -0.06 else 0.06) * size, p[2], 0.045 * size), one[2])
		end
	else
		for i = 0, if one[3] == "wave" then 1 else 2 do
			local a = 0.25 + i * (if one[3] == "wave" then 0.2 else 0.12)
			piece(card, line, wide, a, a + (if one[3] == "wave" then 0.1 else 0.06), 0, one[2])
		end
	end
	piece(card, line, wide, -0.03, 0.19, rim + 0.07 * size, k.ink)
	piece(card, line, wide, 0.0, 0.16, 0.07 * size, one[2])
	if fine then
		for i = -1, 1 do
			local a, b = at(i * 0.105, -0.02)
			local e, f = at(i * 0.105, -0.11)
			card:Line({ { a, b }, { e, f } }, 0.022 * size, k.ink)
		end
	end
end

function Socks.sock(kit: Any, kind: number): Any
	return Toon.thing(kit, "socks.sock" .. kind, function(w, c)
		local card = Toon.card(w)
		sock(card, Socks.colours(w, c), 0, 0, 1, 0, kind, true)
		return card.shape
	end, CARD)
end

function Socks.heap(kit: Any, kind: number): Any
	return Toon.thing(kit, "socks.heap" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		card.step = 0.0012
		local high = ({ 0.62, 1.15, 0.24 })[kind]
		local hill = {}
		for i = 0, 16 do
			local u = -0.94 + i * 0.1175
			local v = high * 0.9 * (math.max(cos(u * 1.6), 0) ^ 0.8) + 0.02 * sin(i * 2.6)
			table.insert(hill, { u, v })
		end
		local path = Brush.smooth(hill, false, 2)
		table.insert(path, 0.94)
		table.insert(path, -0.12)
		table.insert(path, -0.94)
		table.insert(path, -0.12)
		card:Rim(path, 0.02, k.ink)
		card:Fill(path, mix(k.wine, 0x2A1440, 0.4))
		-- From the back to the front, from the top down.
		local many, size = ({ 40, 58, 26 })[kind], ({ 0.27, 0.27, 0.24 })[kind]
		for i = 1, many do
			local v = high * (1 - (i - 1) / many) ^ 1.1
			local half = 1.02 * math.acos(math.clamp(v / high, 0, 1) ^ 1.25) / 1.571
			local u = -half + 2 * half * ((i * 0.618 + 0.13 * hash(i, kind)) % 1)
			sock(
				card,
				k,
				u,
				v + 0.05 - 0.1 * hash(i, 5),
				size * (0.85 + 0.35 * hash(i, 2)),
				2 * pi * hash(i, 3 + kind),
				i % 6 + 1
			)
		end
		return card.shape
	end, CARD)
end

function Socks.flood(kit: Any): Any
	return Toon.thing(kit, "socks.flood", function(w, c)
		local card, k = Toon.card(w), Socks.colours(w, c)
		card.step = 0.001
		card:Fill({ -2.75, -1.45, 2.75, -1.45, 2.75, 1.5, -2.75, 1.5 }, k.wine)
		local i = 0
		for row = 0, 5 do
			for x = 0, 8 do
				i += 1
				sock(
					card,
					k,
					-2.5 + x * 0.62 + (if row % 2 == 0 then 0 else 0.31) + 0.14 * hash(i, 1),
					1.45 - row * 0.54 + 0.12 * hash(i, 2),
					0.86 + 0.25 * hash(i, 4),
					2 * pi * hash(i, 3),
					(i + row) % 6 + 1
				)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── The machine ─────────────────────────────────────────────────────────────────────

function Socks.machine(kit: Any, open: boolean): Any
	return Toon.thing(kit, "socks.machine" .. tostring(open), function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local function box(x: number, y0: number, y1: number, r: number): { number }
			return Brush.smooth({
				{ -x + r, y0 },
				{ x - r, y0 },
				{ x, y0 + r },
				{ x, y1 - r },
				{ x - r, y1 },
				{ -x + r, y1 },
				{ -x, y1 - r },
				{ -x, y0 + r },
			}, true, 3)
		end
		for side = -1, 1, 2 do
			local foot = Brush.oval(side * 1.15, 0.12, 0.34, 0.16)
			card:Rim(foot, 0.08, k.ink)
			card:Fill(foot, k.black)
		end
		local body = box(1.62, 0.16, 4.1, 0.36)
		card:Rim(body, 0.1, k.ink)
		card:Fill(body, mix(k.cream, k.red, 0.2))
		card:Fill(box(1.5, 0.34, 4.06, 0.34), k.cream)
		-- The board on top: two knobs that are its eyes, a brow each.
		local board = box(1.38, 3.02, 3.86, 0.2)
		card:Fill(Toon.grow(board, 0.06), k.ink)
		card:Fill(board, k.red)
		for side = -1, 1, 2 do
			local x = side * 0.62
			card:Fill(Brush.oval(x, 3.42, 0.33, 0.33), k.ink)
			card:Fill(Brush.oval(x, 3.42, 0.26, 0.26), k.white)
			if open then
				card:Line(
					{ { x - 0.15, 3.34 }, { x, 3.48 }, { x + 0.15, 3.34 } },
					{ 0.05, 0.09, 0.05 },
					k.ink
				)
			else
				card:Fill(Brush.oval(x, 3.4, 0.1, 0.13), k.ink)
				card:Fill(Brush.oval(x - 0.04, 3.46, 0.04, 0.045), k.white)
				card:Line({ { x - side * 0.36, 3.6 }, { x + side * 0.3, 3.82 } }, { 0.13, 0.08 }, k.ink)
			end
		end
		for side = -1, 1, 2 do
			card:Fill(Brush.oval(side * 1.22, 2.6, 0.18, 0.11), mix(k.cream, k.ember, 0.5))
		end
		-- The door is its mouth.
		local y = Socks.DOOR.Y
		card:Fill(Brush.oval(0, y, 1.2, 1.2), k.ink)
		card:Fill(Brush.oval(0, y, 1.11, 1.11), k.gold)
		card:Fill(Brush.oval(0, y, 0.93, 0.93), k.ink)
		card:Fill(Brush.oval(0, y, 0.86, 0.86), if open then k.wine else mix(0x7FD8F0, k.white, 0.25))
		if open then
			card:Fill(Brush.oval(0, y - 0.5, 0.5, 0.26), mix(k.ember, 0xFF9AA8, 0.6))
			for i = -1, 1, 2 do
				card:Fill({ i * 0.5, y + 0.74, i * 0.26, y + 0.84, i * 0.33, y + 0.42 }, k.white)
			end
			-- The door hangs beside it.
			card:Fill(Brush.oval(1.95, y, 0.34, 1.1), k.ink)
			card:Fill(Brush.oval(1.95, y, 0.25, 1.0), k.gold)
			card:Fill(Brush.oval(1.95, y, 0.13, 0.78), 0x9FE4F4)
		end
		return card.shape
	end, CARD)
end

function Socks.load(kit: Any): Any
	return Toon.thing(kit, "socks.load", function(w, c)
		local card, k = Toon.card(w), Socks.colours(w, c)
		-- A red mane, two horns, a sock and foam: whatever this is, it goes round.
		card:Line(
			{ { -0.7, 0.1 }, { -0.2, 0.55 }, { 0.42, 0.42 }, { 0.72, -0.05 } },
			{ 0.1, 0.5, 0.46, 0.08 },
			c.hair
		)
		card:Line(
			{ { 0.72, -0.1 }, { 0.25, -0.5 }, { -0.35, -0.42 }, { -0.7, 0.0 } },
			{ 0.08, 0.4, 0.36, 0.06 },
			k.red
		)
		card:Line({ { 0.1, 0.3 }, { 0.3, 0.7 }, { 0.6, 0.66 } }, { 0.2, 0.14, 0.03 }, k.cream)
		card:Line({ { -0.3, 0.32 }, { -0.5, 0.62 }, { -0.76, 0.46 } }, { 0.18, 0.12, 0.03 }, k.cream)
		sock(card, k, -0.1, -0.05, 0.72, 0.7, 0)
		for i = 0, 7 do
			local a = i * 0.785 + 0.3
			card:Fill(
				Brush.oval(cos(a) * 0.7, sin(a) * 0.7, 0.09 + 0.06 * hash(i, 1), 0.09 + 0.06 * hash(i, 1)),
				k.white
			)
		end
		return card.shape
	end, CARD)
end

function Socks.foam(kit: Any, kind: number): Any
	return Toon.thing(kit, "socks.foam" .. kind, function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local balls = {}
		local n = if kind == 1 then 9 else 6
		for i = 0, n - 1 do
			local u = (i / (n - 1) - 0.5) * 2
			local r = (0.3 + 0.12 * hash(i, kind)) * (1 - 0.35 * math.abs(u))
			table.insert(balls, { u, r * 0.6 + (if i % 2 == 0 then 0.1 else 0.42) * (1 - u * u), r })
		end
		for _, b in balls do
			card:Fill(Brush.oval(b[1], b[2], b[3] + 0.05, b[3] + 0.05), mix(k.ink, 0x3A6AA8, 0.45))
		end
		for _, b in balls do
			card:Fill(Brush.oval(b[1], b[2], b[3], b[3]), 0xBFDCF6)
		end
		for i, b in balls do
			card:Fill(Brush.oval(b[1] - b[3] * 0.1, b[2] + b[3] * 0.12, b[3] * 0.84, b[3] * 0.82), 0xFBFDFF)
			if i % 3 == 0 then
				card:Line(
					{ { b[1] - b[3] * 0.5, b[2] + 0.05 }, { b[1] - b[3] * 0.3, b[2] + b[3] * 0.5 } },
					{ 0.03, 0.05 },
					0xFFB8DC
				)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── The great dragon ────────────────────────────────────────────────────────────────

local function both(fn: (number) -> ())
	fn(-1)
	fn(1)
end

function Socks.head(kit: Any, dark: boolean?): Any
	return Toon.thing(kit, "socks.head" .. tostring(dark), function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local rim = 0.06
		local skin, deep = mix(k.red, k.black, 0.12), mix(k.red, k.black, 0.5)
		local hair = c.hair
		if dark then
			-- In the dark of his cave: only what is before the light.
			for name, colour in k do
				k[name] = mix(k.wine, mix(colour, 0x2A1440, 0.6), 0.34)
			end
			skin, deep, hair = k.red, k.deep, k.deep
		end
		-- The mane, like flames.
		for i = -4, 4 do
			local a = i * 0.3
			local x, y = sin(a) * 0.95, cos(a) * 0.72
			local path = {
				x * 0.72 - cos(a) * 0.24,
				y * 0.6 + sin(a) * 0.24,
				x * 1.42 + 0.1 * sin(i * 2),
				y * 1.62,
				x * 0.72 + cos(a) * 0.24,
				y * 0.6 - sin(a) * 0.24,
			}
			card:Rim(path, rim, k.ink)
			card:Fill(path, hair)
		end
		-- Ears like fins, horns with a ring of gold.
		both(function(s)
			local ear = {
				s * 0.78,
				0.28,
				s * 1.52,
				0.5,
				s * 1.38,
				0.2,
				s * 1.56,
				0.02,
				s * 1.22,
				-0.04,
				s * 1.18,
				-0.24,
				s * 0.82,
				-0.14,
			}
			card:Rim(ear, rim, k.ink)
			card:Fill(ear, deep)
			card:Fill(
				{ s * 0.84, 0.18, s * 1.36, 0.38, s * 1.22, 0.16, s * 1.34, 0.04, s * 0.94, -0.04 },
				k.ember
			)
			local horn = { { s * 0.5, 0.6 }, { s * 0.86, 0.98 }, { s * 1.0, 1.42 }, { s * 0.78, 1.86 } }
			card:Line(horn, { 0.52, 0.42, 0.3, 0.09 }, k.ink)
			card:Line(horn, { 0.4, 0.31, 0.19, 0.02 }, k.bone)
			card:Line(
				{ { s * 0.47, 0.64 }, { s * 0.8, 0.99 }, { s * 0.93, 1.4 }, { s * 0.76, 1.8 } },
				{ 0.22, 0.16, 0.1, 0.01 },
				k.cream
			)
			card:Line({ { s * 0.58, 1.05 }, { s * 1.05, 0.78 } }, 0.24, k.ink)
			card:Line({ { s * 0.6, 1.035 }, { s * 1.03, 0.795 } }, 0.13, k.gold)
		end)
		-- The skull.
		local skull = Brush.smooth({
			{ -0.34, 0.84 },
			{ 0.34, 0.84 },
			{ 0.82, 0.56 },
			{ 1.02, 0.08 },
			{ 0.88, -0.36 },
			{ 0.74, -0.76 },
			{ 0.4, -1.04 },
			{ -0.4, -1.04 },
			{ -0.74, -0.76 },
			{ -0.88, -0.36 },
			{ -1.02, 0.08 },
			{ -0.82, 0.56 },
		}, true, 5)
		card:Rim(skull, rim, k.ink)
		card:Fill(skull, deep)
		card:Fill(
			Brush.smooth({
				{ -0.32, 0.8 },
				{ 0.32, 0.8 },
				{ 0.78, 0.52 },
				{ 0.96, 0.12 },
				{ 0.8, -0.3 },
				{ 0.62, -0.64 },
				{ -0.62, -0.64 },
				{ -0.8, -0.3 },
				{ -0.96, 0.12 },
				{ -0.78, 0.52 },
			}, true, 5),
			skin
		)
		-- Plates down the forehead, scales on the cheeks.
		for i = 0, 2 do
			local y, s = 0.74 - i * 0.23, 0.2 - i * 0.035
			local plate = Brush.smooth({ { -s, y }, { 0, y + 0.13 }, { s, y }, { 0, y - 0.2 } }, true, 3)
			card:Rim(plate, 0.035, k.ink)
			card:Fill(plate, k.black)
			card:Line({ { -s * 0.6, y + 0.02 }, { 0, y + 0.08 }, { s * 0.6, y + 0.02 } }, 0.03, k.gold)
		end
		both(function(s)
			for i = 0, 2 do
				local x, y = s * (0.86 - 0.09 * i), -0.1 - i * 0.14
				card:Line({ { x - 0.08, y + 0.03 }, { x, y - 0.05 }, { x + 0.08, y + 0.03 } }, 0.035, deep)
			end
		end)
		-- The snout: a cushion of cream with two nostrils.
		local snout = Brush.smooth({
			{ -0.36, -0.2 },
			{ 0.36, -0.2 },
			{ 0.66, -0.42 },
			{ 0.64, -0.72 },
			{ 0.34, -0.94 },
			{ -0.34, -0.94 },
			{ -0.64, -0.72 },
			{ -0.66, -0.42 },
		}, true, 5)
		card:Rim(snout, 0.035, k.ink)
		card:Fill(snout, k.bone)
		card:Fill(
			Brush.smooth({
				{ -0.34, -0.22 },
				{ 0.34, -0.22 },
				{ 0.6, -0.42 },
				{ 0.5, -0.66 },
				{ -0.5, -0.66 },
				{ -0.6, -0.42 },
			}, true, 5),
			k.cream
		)
		both(function(s)
			card:Fill(
				Brush.smooth(
					{ { s * 0.14, -0.36 }, { s * 0.3, -0.31 }, { s * 0.36, -0.4 }, { s * 0.22, -0.46 } },
					true,
					3
				),
				k.ink
			)
		end)
		-- A beard of the same fire.
		for i = -1, 1 do
			local path =
				{ i * 0.16 - 0.12, -0.94, i * 0.16 + 0.12, -0.94, i * 0.26, -1.36 + 0.12 * math.abs(i) }
			card:Rim(path, 0.045, k.ink)
			card:Fill(path, hair)
		end
		return card.shape
	end, CARD)
end

local function eye(card: Any, k: Any, x: number, y: number, s: number, big: number)
	card:Fill(Brush.oval(x, y, 0.27 * big, 0.29 * big), k.ink)
	card:Fill(Brush.oval(x, y, 0.23 * big, 0.25 * big), k.gold)
	card:Fill(Brush.oval(x, y - 0.05 * big, 0.17 * big, 0.17 * big), k.light)
	card:Fill(Brush.oval(x, y, 0.06 * big, 0.2 * big), k.ink)
	card:Fill(Brush.oval(x - 0.08 * big, y + 0.1 * big, 0.055 * big, 0.065 * big), k.white)
	_ = s
end

function Socks.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "socks.face" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local skin = mix(k.red, k.black, 0.12)
		both(function(s)
			local x, y = s * 0.47, 0.13
			local shut = mood == "joy" or (mood == "wink" and s > 0)
			if shut then
				card:Line(
					{ { x - 0.24, y - 0.08 }, { x, y + 0.15 }, { x + 0.24, y - 0.08 } },
					{ 0.05, 0.13, 0.05 },
					k.ink
				)
			elseif mood == "cry" or mood == "roar" then
				card:Line(
					{ { x + s * 0.24, y + 0.18 }, { x - s * 0.16, y + 0.02 }, { x + s * 0.24, y - 0.12 } },
					{ 0.05, 0.12, 0.05 },
					k.ink
				)
			elseif mood == "wet" then
				card:Fill(Brush.oval(x, y, 0.33, 0.36), k.ink)
				card:Fill(Brush.oval(x, y - 0.01, 0.29, 0.32), k.gold)
				card:Fill(Brush.oval(x, y - 0.1, 0.22, 0.2), k.light)
				card:Fill(Brush.oval(x, y + 0.02, 0.17, 0.22), k.ink)
				card:Fill(Brush.oval(x - 0.09, y + 0.14, 0.09, 0.1), k.white)
				card:Fill(Brush.oval(x + 0.1, y - 0.12, 0.06, 0.06), k.white)
				card:Fill(Brush.oval(x + 0.02, y - 0.3, 0.2, 0.06), 0xBFE8FF)
				card:Line({ { x + s * 0.34, y + 0.32 }, { x - s * 0.2, y + 0.52 } }, { 0.05, 0.11 }, k.ink)
			elseif mood == "wide" then
				eye(card, k, x, y + 0.02, s, 1.15)
				card:Line(
					{ { x + s * 0.24, y + 0.42 }, { x, y + 0.52 }, { x - s * 0.2, y + 0.46 } },
					{ 0.05, 0.1, 0.05 },
					k.ink
				)
			else
				eye(card, k, x, y, s, 1)
				-- A heavy lid.
				if mood == "cross" then
					card:Fill({
						x + s * 0.32,
						y + 0.36,
						x + s * 0.32,
						y + 0.2,
						x - s * 0.3,
						y + 0.01,
						x - s * 0.3,
						y + 0.3,
					}, skin)
					card:Line(
						{ { x + s * 0.36, y + 0.25 }, { x - s * 0.32, y + 0.02 } },
						{ 0.07, 0.15 },
						k.ink
					)
				end
			end
		end)
		if mood == "cry" or mood == "joy" or mood == "roar" or mood == "wink" then
			local big = if mood == "roar" then 1.5 elseif mood == "cry" then 1.2 else 1
			local mouth = if mood == "cry"
				then Brush.smooth({
					{ 0, -0.52 },
					{ 0.36, -0.62 },
					{ 0.46, -0.92 },
					{ 0.2, -0.86 },
					{ -0.2, -0.86 },
					{ -0.46, -0.92 },
					{ -0.36, -0.62 },
				}, true, 4)
				else Brush.smooth({
					{ -0.46, -0.56 },
					{ 0, -0.6 },
					{ 0.46, -0.56 },
					{ 0.3, -0.6 - 0.3 * big },
					{ 0, -0.6 - 0.4 * big },
					{ -0.3, -0.6 - 0.3 * big },
				}, true, 5)
			card:Rim(mouth, 0.05, k.ink)
			card:Fill(mouth, if mood == "roar" then k.ember else k.wine)
			if mood == "roar" then
				card:Fill(Brush.oval(0, -0.9, 0.24, 0.16), k.light)
			elseif mood == "cry" then
				card:Fill(Brush.oval(0, -0.76, 0.2, 0.08), 0xFF7A8A)
			else
				card:Fill(Brush.oval(0, -0.88, 0.2, 0.09), 0xFF7A8A)
			end
			both(function(s)
				local x, y = s * 0.3, if mood == "cry" then -0.63 else -0.58
				card:Fill({ x - 0.08, y, x + 0.08, y, x, y - 0.2 }, k.white)
			end)
		elseif mood == "wide" then
			card:Fill(Brush.oval(0, -0.72, 0.12, 0.11), k.ink)
			card:Fill(Brush.oval(0, -0.73, 0.08, 0.07), k.wine)
		else
			local much = if mood == "wet" then 1 else 0
			card:Line({
				{ -0.42, -0.72 },
				{ -0.2, -0.62 - 0.08 * much },
				{ 0, -0.7 + 0.05 * much },
				{ 0.2, -0.62 - 0.08 * much },
				{ 0.42, -0.72 },
			}, { 0.04, 0.07, 0.07, 0.07, 0.04 }, k.ink)
			both(function(s)
				card:Fill({ s * 0.24, -0.68, s * 0.4, -0.72, s * 0.34, -0.48 }, k.white)
			end)
		end
		return card.shape
	end, CARD)
end

function Socks.gleam(kit: Any): Any
	return Toon.thing(kit, "socks.gleam", function(w, c)
		local card, k = Toon.card(w), Socks.colours(w, c)
		both(function(s)
			local x, y = s * 0.47, 0.13
			local lid = Brush.smooth({
				{ x - s * 0.27, y - 0.06 },
				{ x - s * 0.04, y + 0.12 },
				{ x + s * 0.3, y + 0.24 },
				{ x + s * 0.24, y - 0.1 },
				{ x, y - 0.22 },
			}, true, 5)
			card:Rim(lid, 0.06, k.ember)
			card:Fill(lid, k.gold)
			card:Fill(Brush.oval(x + s * 0.02, y - 0.02, 0.15, 0.11), k.light)
			card:Fill(Brush.oval(x + s * 0.02, y - 0.01, 0.045, 0.16), k.ink)
		end)
		return card.shape
	end, CARD)
end

function Socks.tears(kit: Any, kind: number): Any
	return Toon.thing(kit, "socks.tears" .. kind, function(w)
		local card = Toon.card(w)
		both(function(s)
			local more = if kind == 1 then 0 else 0.12
			local arc = {
				{ s * 0.62, 0.04 },
				{ s * (1.12 + more), 0.42 + more },
				{ s * (1.72 + more), 0.16 },
				{ s * (2.02 + more), -0.7 },
			}
			card:Line(arc, { 0.12, 0.2, 0.28, 0.24 }, 0x2A6AC0)
			card:Line(arc, { 0.05, 0.12, 0.19, 0.15 }, 0x8FDCFF)
			card:Line(arc, { 0.0, 0.04, 0.07, 0.05 }, 0xFFFFFF)
			for i = 0, 2 do
				local x, y = s * (1.4 + i * 0.42 + more), 0.62 - i * 0.36 + more
				local drop = Brush.smooth(
					{ { x, y + 0.16 }, { x + 0.09, y - 0.03 }, { x, y - 0.11 }, { x - 0.09, y - 0.03 } },
					true,
					3
				)
				card:Rim(drop, 0.04, 0x2A6AC0)
				card:Fill(drop, 0x8FDCFF)
			end
		end)
		return card.shape
	end, CARD)
end

function Socks.chest(kit: Any): Any
	return Toon.thing(kit, "socks.chest", function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local skin, dark = mix(k.red, k.black, 0.12), mix(k.red, k.black, 0.5)
		local body = Brush.smooth({
			{ -0.6, 2.1 },
			{ 0.6, 2.1 },
			{ 1.1, 1.4 },
			{ 1.5, 0.5 },
			{ 1.45, -0.1 },
			{ -1.45, -0.1 },
			{ -1.5, 0.5 },
			{ -1.1, 1.4 },
		}, true, 5)
		card:Rim(body, 0.06, k.ink)
		card:Fill(body, dark)
		card:Fill(
			Brush.smooth({
				{ -0.6, 2.06 },
				{ 0.6, 2.06 },
				{ 1.04, 1.4 },
				{ 1.28, 0.5 },
				{ 1.1, -0.08 },
				{ -1.1, -0.08 },
				{ -1.28, 0.5 },
				{ -1.04, 1.4 },
			}, true, 5),
			skin
		)
		-- Belly plates.
		for i = 0, 5 do
			local y, s = 1.7 - i * 0.33, 0.4 + 0.42 * sin((i + 1.2) * 0.42)
			local plate = Brush.smooth({
				{ -s, y },
				{ 0, y + 0.14 },
				{ s, y },
				{ s * 0.9, y - 0.3 },
				{ 0, y - 0.38 },
				{ -s * 0.9, y - 0.3 },
			}, true, 3)
			card:Rim(plate, 0.03, k.ink)
			card:Fill(plate, if i % 2 == 0 then k.cream else k.bone)
		end
		return card.shape
	end, CARD)
end

function Socks.wings(kit: Any): Any
	return Toon.thing(kit, "socks.wings", function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		both(function(s)
			local skin = {
				s * 0.2,
				0.0,
				s * 0.6,
				1.3,
				s * 1.7,
				2.5,
				s * 3.1,
				2.9,
				s * 4.5,
				2.1,
				s * 3.92,
				1.5,
				s * 4.1,
				0.7,
				s * 3.3,
				0.72,
				s * 3.0,
				-0.12,
				s * 2.2,
				0.16,
				s * 1.5,
				-0.5,
				s * 0.9,
				-0.1,
			}
			card:Rim(skin, 0.09, k.ink)
			card:Fill(skin, mix(k.red, k.black, 0.3))
			card:Fill({ s * 0.4, 0.3, s * 0.8, 1.3, s * 1.8, 2.3, s * 2.0, 1.1, s * 1.5, -0.2 }, k.red)
			card:Fill({ s * 2.0, 2.4, s * 3.0, 2.6, s * 3.0, 1.0, s * 2.9, 0.16, s * 2.25, 0.4 }, k.red)
			for _, tip in { { 3.92, 1.5 }, { 3.3, 0.72 }, { 2.2, 0.16 } } do
				card:Line({
					{ s * 1.75, 2.42 },
					{ s * (1.75 + tip[1]) / 2 + s * 0.2, (2.42 + tip[2]) / 2 + 0.2 },
					{ s * tip[1], tip[2] },
				}, { 0.24, 0.16, 0.05 }, k.ink)
			end
			card:Line(
				{ { s * 0.2, 0.2 }, { s * 0.66, 1.4 }, { s * 1.74, 2.5 }, { s * 3.1, 2.9 }, { s * 4.5, 2.1 } },
				{ 0.46, 0.44, 0.46, 0.3, 0.08 },
				k.ink
			)
			card:Line({
				{ s * 0.24, 0.3 },
				{ s * 0.68, 1.42 },
				{ s * 1.74, 2.5 },
				{ s * 3.1, 2.88 },
				{ s * 4.4, 2.14 },
			}, { 0.28, 0.26, 0.28, 0.14, 0.02 }, k.slate)
			card:Line({ { s * 1.74, 2.5 }, { s * 1.66, 3.0 }, { s * 1.9, 3.3 } }, { 0.36, 0.26, 0.08 }, k.ink)
			card:Line(
				{ { s * 1.74, 2.54 }, { s * 1.68, 3.0 }, { s * 1.88, 3.22 } },
				{ 0.22, 0.14, 0.02 },
				k.cream
			)
		end)
		return card.shape
	end, CARD)
end

function Socks.claw(kit: Any, open: boolean): Any
	return Toon.thing(kit, "socks.claw" .. tostring(open), function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local skin, dark = mix(k.red, k.black, 0.12), mix(k.red, k.black, 0.5)
		local arm = { { 0, -2.6 }, { 0.1, -1.6 }, { 0, -0.7 } }
		card:Line(arm, { 1.5, 1.2, 1.1 }, k.ink)
		card:Line(arm, { 1.36, 1.06, 0.96 }, dark)
		card:Line({ { -0.14, -2.6 }, { -0.04, -1.6 }, { -0.1, -0.7 } }, { 0.9, 0.74, 0.7 }, skin)
		if open then
			-- Fingers up like the leaves of a flower, the palm before them.
			for i = -2, 2 do
				local a = i * 0.52
				local x, y = sin(a) * 1.02, -0.5 + cos(a) * 0.62
				local finger = { { sin(a) * 0.5, -0.45 }, { x * 0.96, y - 0.12 }, { x * 1.18, y + 0.22 } }
				card:Line(finger, { 0.52, 0.46, 0.36 }, k.ink)
				card:Line(finger, { 0.4, 0.34, 0.24 }, skin)
				local nail = { { x * 1.14, y + 0.18 }, { x * 1.3, y + 0.46 }, { x * 1.26, y + 0.74 } }
				card:Line(nail, { 0.34, 0.24, 0.07 }, k.ink)
				card:Line(nail, { 0.22, 0.13, 0.01 }, k.cream)
			end
			local palm = Brush.smooth(
				{ { -1.0, -0.36 }, { 0, -0.2 }, { 1.0, -0.36 }, { 0.8, -0.9 }, { 0, -1.12 }, { -0.8, -0.9 } },
				true,
				5
			)
			card:Rim(palm, 0.06, k.ink)
			card:Fill(palm, skin)
			card:Fill(
				Brush.smooth(
					{ { -0.74, -0.44 }, { 0, -0.32 }, { 0.74, -0.44 }, { 0.5, -0.76 }, { -0.5, -0.76 } },
					true,
					5
				),
				k.bone
			)
		else
			local fist = Brush.smooth(
				{ { -0.9, 0.0 }, { 0, 0.22 }, { 0.9, 0.0 }, { 0.92, -0.7 }, { 0, -1.0 }, { -0.92, -0.7 } },
				true,
				5
			)
			card:Rim(fist, 0.06, k.ink)
			card:Fill(fist, dark)
			for i = 0, 3 do
				local x = -0.66 + i * 0.44
				local finger = Brush.oval(x, -0.18 + 0.05 * sin(i * 1.05), 0.25, 0.42)
				card:Rim(finger, 0.045, k.ink)
				card:Fill(finger, skin)
				card:Fill({ x - 0.12, -0.34, x + 0.12, -0.34, x, -0.86 }, k.ink)
				card:Fill({ x - 0.075, -0.36, x + 0.075, -0.36, x, -0.76 }, k.cream)
			end
		end
		return card.shape
	end, CARD)
end

function Socks.fire(kit: Any, layer: number): Any
	return Toon.thing(kit, "socks.fire" .. layer, function(w, c)
		local card, k, mix = Toon.card(w), Socks.colours(w, c), w.Colour.mix
		local colours = {
			{ k.ember, mix(k.ember, k.light, 0.45) },
			{ mix(k.ember, k.light, 0.5), k.light },
			{ k.light, mix(k.light, 0xFFFFFF, 0.5) },
		}
		local own = colours[layer]
		local high = ({ 5.6, 4.0, 2.4 })[layer]
		local step = ({ 2.2, 1.9, 1.6 })[layer]
		local function band(much: number, down: number, colour: number)
			local path = { -14.5, -7 }
			local x, i = -14.5, 0
			while x < 14.5 do
				i += 1
				local wide = step * (0.75 + 0.6 * hash(i, layer))
				local tall = high * ((if layer == 3 then 0.55 else 0.85) + 0.5 * hash(i, layer + 4)) * much
					- down
				local lean = 0.35 * sin(i * 2.3 + layer)
				local foot = high * (if layer == 3 then 0.3 else 0.62) * much - down
				local tongue = Brush.smooth({
					{ x, foot },
					{ x + wide * 0.22, foot + (tall - foot) * 0.42 },
					{ x + wide * (0.5 + lean * 0.4), tall },
					{ x + wide * 0.7, foot + (tall - foot) * 0.4 },
					{ x + wide, foot },
				}, false, 3)
				for n = 1, #tongue do
					table.insert(path, tongue[n])
				end
				x += wide
			end
			table.insert(path, x)
			table.insert(path, -7)
			card:Fill(path, colour)
		end
		band(1, 0, own[1])
		band(0.8, 0.35, own[2])
		return card.shape
	end, CARD)
end

return Socks
