--!native
--[[
	Choir: the sky of the angel with six wings (set sixwings): fat birds with collars, halos, clouds one can stand on, a lift.

		Choir.bird(kit, kind 1..3, mood) -> thing    one unit to each side without its wings, its feet at -1
		                                      "shut" "sing" "left" "right" (where it looks) "shame" "wrong" "puff" "joy"
		Choir.wing(kit, kind, left?) -> thing        a short wing, its root at the origin, for birds that flutter
		Choir.halo(kit) -> thing              a real golden ring, one stud to its middle line, flat around the origin
		Choir.cloud(kit, kind 1..3) -> thing  a cloud, its flat top at the origin, 1 to each side: 1 small, 2 wide, 3 heap
		Choir.bank(kit, left?) -> thing       half a sky of clouds: its rim at the origin, 3.4 to the right (left), 1.7 up, down
		Choir.sun(kit, "sleep" "peek" "smile") -> thing     a face one unit to its edge; Choir.rays(kit) behind it
		Choir.wings(kit, 1..3) -> thing       her great wings, a pair: 1 up, 2 to the sides, 3 down; root at the origin
		Choir.note(kit, kind 1..3) -> thing   1 and 2 golden, 3 the wrong one
		Choir.lift(kit) Choir.panel(kit, left?) Choir.hand(kit)    a lift with a golden arch, 2.1 to each side, 6 high, its floor at the
		                                      origin; one half of its door (to the right of the origin); the hand of its dial, to
		                                      be put at Choir.DIAL
		Choir.feather(kit) -> thing           one unit long, hanging
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, abs, rad = math.sin, math.cos, math.pi, math.abs, math.rad
local V = Vector3.new
local Brush = Toon.Brush
local CARD = { line = 0, tones = false }

local oval = Toon.oval

local Choir = { DIAL = V(0, 5.35, 0) }

function Choir.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.accent, 0x1B1B4E, 0.82),
		line = mix(c.accent, 0x3A4A9A, 0.55),
		white = mix(c.main, 0xFFFFFF, 0.5),
		shade = mix(c.main, mix(c.second, 0x9A8AE0, 0.45), 0.42),
		sky = c.second,
		blue = c.accent,
		gold = c.metal,
		deep = mix(c.metal, 0xB0601A, 0.55),
		light = mix(c.glow, c.metal, 0.35),
		pale = c.glow,
		pink = 0xFF9FB6,
		beak = 0xFF9A3A,
		mouth = 0x8A2346,
	}
end

-- ─── The birds ───────────────────────────────────────────────────────────────────────

local BODY = Brush.smooth({
	{ -0.42, 0.86 },
	{ 0.42, 0.86 },
	{ 0.86, 0.42 },
	{ 1.0, -0.2 },
	{ 0.72, -0.76 },
	{ 0, -0.92 },
	{ -0.72, -0.76 },
	{ -1.0, -0.2 },
	{ -0.86, 0.42 },
}, true, 6)

local function shrink(path: { number }, u: number, v: number, x: number, y: number): { number }
	local out = {}
	for i = 1, #path, 2 do
		out[i], out[i + 1] = path[i] * u + x, path[i + 1] * v + y
	end
	return out
end

function Choir.bird(kit: Any, kind: number, mood: string): Any
	return Toon.thing(kit, "choir.bird" .. kind .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Choir.colours(w, c), w.Colour.mix
		local coat = ({ mix(k.gold, 0xFFF0A0, 0.45), k.sky, k.white })[kind]
		local dark = ({ mix(k.gold, k.beak, 0.35), mix(k.sky, k.blue, 0.6), k.shade })[kind]
		local belly = mix(coat, 0xFFFFFF, 0.65)
		-- Three feathers on its head, two feet.
		for i = -1, 1 do
			local path = { { i * 0.08, 0.8 }, { i * 0.2, 1.08 }, { i * 0.36, 1.2 - 0.12 * abs(i) } }
			card:Line(path, { 0.22, 0.24, 0.1 }, k.ink)
			card:Line(path, { 0.1, 0.13, 0.02 }, dark)
		end
		for i = -1, 1, 2 do
			for n = -1, 1 do
				card:Line({ { i * 0.34, -0.86 }, { i * 0.34 + n * 0.14, -1.02 } }, { 0.13, 0.1 }, k.ink)
			end
			for n = -1, 1 do
				card:Line({ { i * 0.34, -0.86 }, { i * 0.34 + n * 0.13, -1.0 } }, { 0.06, 0.05 }, k.beak)
			end
		end
		local body = if mood == "puff" then shrink(BODY, 1.16, 1.08, 0, 0.03) else BODY
		card:Rim(body, 0.075, k.ink)
		card:Fill(body, dark)
		card:Fill(shrink(body, 0.93, 0.92, -0.03, 0.055), coat)
		card:Fill(oval(0, -0.44, 0.56, 0.4), belly)
		-- Wings, held as if it carried a book; spread when it is happy.
		for s = -1, 1, 2 do
			local up = if mood == "joy" or mood == "sing" then 0.95 elseif mood == "shame" then -0.5 else 0
			local turn = s * (0.5 + up)
			local x, y = s * (0.92 + 0.1 * math.max(up, 0)), -0.2 + 0.2 * up
			card:Fill(oval(x, y, 0.21, 0.39, turn), k.ink)
			card:Fill(oval(x, y, 0.15, 0.33, turn), dark)
		end
		-- The collar of a choir, with a ribbon.
		for i = -3, 3 do
			card:Fill(oval(i * 0.2, -0.17 - 0.1 * cos(i * 0.5), 0.17, 0.14), k.ink)
		end
		for i = -3, 3 do
			card:Fill(oval(i * 0.2, -0.16 - 0.1 * cos(i * 0.5), 0.125, 0.1), k.white)
		end
		local bow = if kind == 2 then k.gold else k.blue
		for s = -1, 1, 2 do
			local loop = { 0, -0.27, s * 0.26, -0.14, s * 0.26, -0.42 }
			card:Rim(loop, 0.04, k.ink)
			card:Fill(loop, bow)
		end
		card:Fill(oval(0, -0.28, 0.09, 0.09), k.ink)
		card:Fill(oval(0, -0.28, 0.055, 0.055), mix(bow, 0xFFFFFF, 0.5))
		-- The face.
		for s = -1, 1, 2 do
			local x, y = s * 0.45, 0.32
			card:Fill(
				oval(s * 0.64, 0.08, 0.17, 0.1),
				if mood == "shame" or mood == "puff" then 0xFF6F86 else k.pink
			)
			if mood == "sing" then
				card:Line(
					{ { x - 0.16, y - 0.05 }, { x, y + 0.11 }, { x + 0.16, y - 0.05 } },
					{ 0.04, 0.1, 0.04 },
					k.ink
				)
			elseif mood == "joy" then
				card:Line(
					{ { x - 0.17, y - 0.07 }, { x, y + 0.13 }, { x + 0.17, y - 0.07 } },
					{ 0.05, 0.12, 0.05 },
					k.ink
				)
			elseif mood == "wrong" then
				card:Line(
					{ { x + s * 0.15, y + 0.13 }, { x - s * 0.11, y }, { x + s * 0.15, y - 0.12 } },
					{ 0.05, 0.1, 0.05 },
					k.ink
				)
			elseif mood == "left" or mood == "right" then
				local look = if mood == "left" then -0.07 else 0.07
				card:Fill(oval(x, y, 0.18, 0.19), k.ink)
				card:Fill(oval(x, y - 0.02, 0.14, 0.14), 0xFFFFFF)
				card:Fill(oval(x + look, y - 0.03, 0.075, 0.095), k.ink)
				card:Fill(
					{ x - 0.2, y + 0.24, x + 0.2, y + 0.24, x + 0.2, y + 0.06, x - 0.2, y + 0.06 },
					coat
				)
				card:Line({ { x - 0.2, y + 0.06 }, { x + 0.2, y + 0.06 } }, 0.07, k.ink)
			else
				local big = if mood == "shame" then 1.25 else 1
				card:Fill(oval(x, y, 0.13 * big, 0.17 * big), k.ink)
				card:Fill(oval(x - 0.04, y + 0.06 * big, 0.05 * big, 0.06 * big), 0xFFFFFF)
				if mood == "shame" then
					card:Fill(oval(x + 0.05, y - 0.09, 0.04, 0.045), 0xFFFFFF)
					card:Fill(oval(x, y - 0.21, 0.11, 0.045), 0x8FDCFF)
					card:Line(
						{ { x + s * 0.2, y + 0.24 }, { x - s * 0.12, y + 0.36 } },
						{ 0.05, 0.08 },
						k.ink
					)
				elseif mood == "puff" then
					card:Line(
						{ { x + s * 0.18, y + 0.34 }, { x - s * 0.14, y + 0.22 } },
						{ 0.06, 0.09 },
						k.ink
					)
				end
			end
		end
		if mood == "sing" or mood == "joy" then
			local mouth = oval(0, 0.02, 0.21, if mood == "sing" then 0.27 else 0.2)
			card:Rim(mouth, 0.1, k.ink)
			card:Rim(mouth, 0.045, k.beak)
			card:Fill(mouth, k.mouth)
			card:Fill(oval(0, if mood == "sing" then -0.13 else -0.08, 0.13, 0.08), 0xFF8A9A)
		elseif mood == "wrong" then
			local mouth = Brush.smooth({
				{ -0.34, 0.14 },
				{ 0, 0.2 },
				{ 0.34, 0.1 },
				{ 0.24, -0.18 },
				{ 0.02, -0.1 },
				{ -0.26, -0.2 },
			}, true, 4)
			card:Rim(mouth, 0.1, k.ink)
			card:Rim(mouth, 0.045, k.beak)
			card:Fill(mouth, k.mouth)
			card:Fill(oval(0.02, -0.04, 0.14, 0.05), 0xFF8A9A)
		else
			local s = if mood == "puff" then 0.75 else 1
			local beak = { -0.16 * s, 0.13, 0, 0.21 * s, 0.16 * s, 0.13, 0, -0.03 }
			card:Rim(beak, 0.055, k.ink)
			card:Fill(beak, k.beak)
			card:Line({ { -0.14 * s, 0.12 }, { 0, 0.09 }, { 0.14 * s, 0.12 } }, 0.035, k.ink)
		end
		return card.shape
	end, CARD)
end

function Choir.wing(kit: Any, kind: number, left: boolean?): Any
	return Toon.thing(kit, "choir.wing" .. kind .. tostring(left), function(w, c)
		local card, k, mix = Toon.card(w, left), Choir.colours(w, c), w.Colour.mix
		local dark = ({ mix(k.gold, k.beak, 0.35), mix(k.sky, k.blue, 0.6), k.shade })[kind]
		local coat = ({ mix(k.gold, 0xFFF0A0, 0.45), k.sky, k.white })[kind]
		for i = 0, 2 do
			local turn = -0.5 - i * 0.42
			local x, y = 0.36 * sin(-turn), 0.36 * cos(turn)
			card:Fill(oval(x, y, 0.21, 0.46, turn), k.ink)
		end
		for i = 0, 2 do
			local turn = -0.5 - i * 0.42
			local x, y = 0.36 * sin(-turn), 0.36 * cos(turn)
			card:Fill(oval(x, y, 0.145, 0.395, turn), if i == 1 then coat else dark)
		end
		return card.shape
	end, CARD)
end

-- ─── Halos, clouds ───────────────────────────────────────────────────────────────────

function Choir.halo(kit: Any): Any
	return Toon.thing(kit, "choir.halo", function(w, c)
		local k = Choir.colours(w, c)
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local n, m = 28, 8
		local ids = {}
		for i = 0, n - 1 do
			local a = i / n * 2 * pi
			ids[i] = {}
			for j = 0, m - 1 do
				local b = j / m * 2 * pi
				local r = 1 + 0.13 * cos(b)
				ids[i][j] = shape:Vertex(sin(a) * r, 0.13 * sin(b), -cos(a) * r)
			end
		end
		for i = 0, n - 1 do
			for j = 0, m - 1 do
				local p, q, o = ids[i], ids[(i + 1) % n], (j + 1) % m
				-- Painted light: above it is bright, below it is amber.
				local colour = if j < 1 or j == 3
					then k.gold
					elseif j < 3 then k.pale
					elseif j < 5 then k.gold
					else k.deep
				shape:Triangle(p[j], p[o], q[o], colour, -1, owner)
				shape:Triangle(p[j], q[o], q[j], colour, -1, owner)
			end
		end
		return shape
	end, { line = 0.04, tones = false })
end

local function hash(i: number, n: number): number
	local x = sin(i * 127.1 + n * 311.7) * 43758.5453
	return x - math.floor(x)
end

local function puffs(card: Any, k: Any, balls: { Any }, rim: number)
	for _, b in balls do
		card.z = 0
		card:Fill(oval(b[1], b[2], b[3] + rim, b[3] * (b[4] or 1) + rim), k.line)
	end
	for _, b in balls do
		card.z = -0.02
		card:Fill(oval(b[1], b[2], b[3], b[3] * (b[4] or 1)), k.shade)
	end
	for _, b in balls do
		card.z = -0.04
		card:Fill(
			oval(b[1] - b[3] * 0.06, b[2] + b[3] * 0.15, b[3] * 0.9, b[3] * (b[4] or 1) * 0.84),
			k.white
		)
	end
	card.z = -0.06
end

function Choir.cloud(kit: Any, kind: number): Any
	return Toon.thing(kit, "choir.cloud" .. kind, function(w, c)
		local card, k = Toon.card(w), Choir.colours(w, c)
		local balls = {}
		if kind == 3 then
			for row = 0, 2 do
				for i = 0, 8 do
					local u = (i / 8 - 0.5) * 2 * (0.95 - 0.16 * row)
					local high = (1 - u * u) * 0.62
					table.insert(balls, {
						u * 0.9,
						0.04 + row * 0.5 * high * (0.7 + 0.4 * hash(i, 1)),
						0.21 + 0.13 * hash(i + row * 9, 2),
					})
				end
			end
		else
			-- Flat above, three rows of balls below, fewer in each.
			local r = if kind == 1 then 0.25 else 0.17
			for row = 0, 2 do
				local many = (if kind == 1 then 5 else 8) - row * 2
				for i = 0, many - 1 do
					local u = (i / math.max(many - 1, 1) - 0.5) * 2 * (1 - 0.3 * row)
					local own = r * (0.85 + 0.35 * hash(i + row * 5, kind))
					table.insert(balls, { u * (1 - r), -own - row * r * 0.72, own })
				end
			end
		end
		puffs(card, k, balls, 0.03)
		return card.shape
	end, CARD)
end

function Choir.bank(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "choir.bank" .. tostring(left), function(w, c)
		local card, k = Toon.card(w, left), Choir.colours(w, c)
		card.step = 0.004
		local rows = {
			{ 0.0, k.line, 0.05 },
			{ 0.0, k.shade, 0 },
			{ 0.13, k.white, 0 },
			{ 0.75, k.sky, 0.03 },
			{ 0.8, k.shade, 0 },
			{ 0.9, k.white, 0 },
		}
		for n, row in rows do
			local late = if n > 3 then 7 else 0
			card:Fill({ row[1] + 0.3, -1.75, 3.4, -1.75, 3.4, 1.75, row[1] + 0.3, 1.75 }, row[2])
			for i = 0, 6 do
				local y = -1.7 + i * 0.57
				local r = 0.36 + 0.16 * hash(i + late, 3)
				card:Fill(oval(row[1] + 0.34 + 0.16 * hash(i + late, 5), y, r + row[3], r + row[3]), row[2])
			end
		end
		-- And in the cloud more clouds, bluer the deeper.
		for i = 1, 11 do
			local x, y, r = 1.45 + 1.8 * hash(i, 7), -1.55 + 3.1 * ((i * 0.618) % 1), 0.2 + 0.2 * hash(i, 8)
			for n = -1, 1 do
				card:Fill(
					oval(x + n * r * 0.95, y - math.abs(n) * r * 0.3, r * 0.8, r * 0.8),
					if i % 3 == 0 then k.sky else k.shade
				)
			end
			for n = -1, 1 do
				card:Fill(
					oval(x + n * r * 0.95, y - math.abs(n) * r * 0.3 - r * 0.16, r * 0.78, r * 0.78),
					k.white
				)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── The sun ─────────────────────────────────────────────────────────────────────────

function Choir.rays(kit: Any): Any
	return Toon.thing(kit, "choir.rays", function(w, c)
		local card, k = Toon.card(w), Choir.colours(w, c)
		for i = 0, 15 do
			local a = i / 16 * 2 * pi
			local far, wide = if i % 2 == 0 then 1.62 else 1.36, 0.13
			local path = {
				sin(a - wide) * 1.02,
				cos(a - wide) * 1.02,
				sin(a) * far,
				cos(a) * far,
				sin(a + wide) * 1.02,
				cos(a + wide) * 1.02,
			}
			card:Rim(path, 0.035, k.deep)
			card:Fill(path, if i % 2 == 0 then k.gold else k.light)
		end
		return card.shape
	end, CARD)
end

function Choir.sun(kit: Any, mood: string): Any
	return Toon.thing(kit, "choir.sun" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Choir.colours(w, c), w.Colour.mix
		card:Fill(oval(0, 0, 1.05, 1.05), k.deep)
		card:Fill(oval(0, 0, 1, 1), k.gold)
		card:Fill(oval(-0.04, 0.07, 0.91, 0.88), mix(k.gold, k.pale, 0.55))
		card:Fill(oval(-0.08, 0.14, 0.76, 0.72), mix(k.gold, k.pale, 0.8))
		local ink = mix(k.deep, 0x4A1A2A, 0.7)
		for s = -1, 1, 2 do
			local x, y = s * 0.36, 0.14
			card:Fill(oval(s * 0.62, -0.14, 0.16, 0.1), mix(k.pink, k.beak, 0.35))
			if mood == "smile" then
				card:Fill(oval(x, y, 0.105, 0.17), ink)
				card:Fill(oval(x - 0.03, y + 0.07, 0.04, 0.055), 0xFFFFFF)
			elseif mood == "peek" and s < 0 then
				card:Fill(oval(x, y, 0.11, 0.13), ink)
				card:Fill(oval(x - 0.03, y + 0.02, 0.04, 0.045), 0xFFFFFF)
				card:Line({ { x - 0.17, y + 0.1 }, { x + 0.17, y + 0.1 } }, 0.07, ink)
			else
				card:Line(
					{ { x - 0.18, y + 0.03 }, { x, y - 0.08 }, { x + 0.18, y + 0.03 } },
					{ 0.05, 0.1, 0.05 },
					ink
				)
			end
		end
		if mood == "smile" then
			local mouth = Brush.smooth(
				{ { -0.24, -0.22 }, { 0, -0.27 }, { 0.24, -0.22 }, { 0.14, -0.46 }, { -0.14, -0.46 } },
				true,
				5
			)
			card:Rim(mouth, 0.045, ink)
			card:Fill(mouth, k.mouth)
			card:Fill(oval(0, -0.42, 0.11, 0.06), 0xFF8A9A)
		else
			card:Line({ { -0.13, -0.26 }, { 0, -0.31 }, { 0.13, -0.26 } }, { 0.04, 0.07, 0.04 }, ink)
		end
		return card.shape
	end, CARD)
end

-- ─── Her wings ───────────────────────────────────────────────────────────────────────

-- { how far it is turned from straight up, length } from the outermost inwards; cover feathers lie on their roots.
local PAIRS = {
	{ from = 62, to = 8, long = 5.6, short = 3.0, many = 8 },
	{ from = 112, to = 70, long = 5.2, short = 2.8, many = 6 },
	{ from = 166, to = 128, long = 3.7, short = 1.9, many = 5 },
}

function Choir.wings(kit: Any, pair: number): Any
	return Toon.thing(kit, "choir.wings" .. pair, function(w, c)
		local card, k, mix = Toon.card(w), Choir.colours(w, c), w.Colour.mix
		card.step = 0.01
		local one = PAIRS[pair]
		local function feather(
			s: number,
			x: number,
			y: number,
			a: number,
			long: number,
			wide: number,
			tip: number
		)
			local dx, dy = sin(a) * s, cos(a)
			local turn = -a * s
			local mx, my = x + dx * long / 2, y + dy * long / 2
			card:Fill(oval(mx, my, wide + 0.07, long / 2 + 0.07, turn), k.ink)
			card:Fill(oval(mx, my, wide, long / 2, turn), tip)
			local n = long * 0.4
			card:Fill(oval(x + dx * n, y + dy * n, wide * 0.95, n * 0.99, turn), k.white)
			card:Line({
				{ x + dx * long * 0.18, y + dy * long * 0.18 },
				{ x + dx * long * 0.6, y + dy * long * 0.6 },
			}, { 0.03, 0.05 }, k.shade)
		end
		for s = -1, 1, 2 do
			for row = 1, 2 do
				local many = if row == 1 then one.many else one.many - 1
				for i = 0, many - 1 do
					local r = i / (many - 1)
					local a = rad(one.from + (one.to - one.from) * r)
					-- The arm carries them: the outer ones start further out.
					local arm = rad(one.from * 0.55 + one.to * 0.45)
					local out = (1 - r) * one.long * 0.24
					local x, y = s * (0.25 + sin(arm) * out), cos(arm) * out
					local long = (one.short + (one.long - one.short) * sin((1 - r * 0.86) * pi * 0.62))
						* (if row == 1 then 1 else 0.56)
					feather(
						s,
						x,
						y,
						a,
						long,
						if row == 1 then 0.42 else 0.34,
						if row == 1 then (if i % 2 == 0 then k.blue else k.sky) else mix(k.sky, k.white, 0.4)
					)
				end
			end
			-- A golden clasp where they grow.
			card:Fill(oval(s * 0.34, 0.04, 0.33, 0.33), k.ink)
			card:Fill(oval(s * 0.34, 0.04, 0.26, 0.26), k.gold)
			card:Fill(oval(s * 0.34, 0.08, 0.13, 0.13), k.pale)
		end
		return card.shape
	end, CARD)
end

-- ─── Small things ────────────────────────────────────────────────────────────────────

function Choir.note(kit: Any, kind: number): Any
	return Toon.thing(kit, "choir.note" .. kind, function(w, c)
		local card, k = Toon.card(w), Choir.colours(w, c)
		local colour = if kind == 3 then 0x9A7AB8 else k.gold
		local function draw(more: number, own: number)
			if kind == 1 then
				card:Fill(oval(-0.2, -0.5, 0.27 + more, 0.2 + more, 0.35), own)
				card:Line({ { 0.0, -0.46 }, { 0.0, 0.5 } }, 0.1 + more * 2, own)
				card:Line(
					{ { 0.0, 0.46 }, { 0.22, 0.24 }, { 0.36, -0.04 } },
					{ 0.22 + more * 2, 0.18 + more * 2, 0.05 + more * 2 },
					own
				)
			elseif kind == 2 then
				for s = -1, 1, 2 do
					card:Fill(oval(s * 0.36 - 0.14, -0.5 + 0.06 * s, 0.24 + more, 0.18 + more, 0.35), own)
					card:Line(
						{ { s * 0.36 + 0.05, -0.46 }, { s * 0.36 + 0.05, 0.4 + 0.08 * s } },
						0.09 + more * 2,
						own
					)
				end
				card:Line({ { -0.31, 0.34 }, { 0.41, 0.5 } }, 0.2 + more * 2, own)
			else
				-- It has a knot in it.
				card:Fill(oval(-0.24, -0.5, 0.26 + more, 0.2 + more, -0.5), own)
				card:Line({
					{ -0.02, -0.46 },
					{ 0.26, -0.16 },
					{ -0.16, 0.08 },
					{ 0.2, 0.3 },
					{ 0.02, 0.56 },
					{ 0.4, 0.46 },
				}, 0.11 + more * 2, own)
			end
		end
		draw(0.06, k.ink)
		draw(0, colour)
		card:Fill(oval(-0.27, -0.45, 0.07, 0.05, 0.35), 0xFFFFFF)
		return card.shape
	end, CARD)
end

function Choir.feather(kit: Any): Any
	return Toon.thing(kit, "choir.feather", function(w, c)
		local card, k = Toon.card(w), Choir.colours(w, c)
		card:Fill(oval(0, -0.5, 0.24, 0.5), k.ink)
		card:Fill(oval(0, -0.5, 0.19, 0.45), k.sky)
		card:Fill(oval(0, -0.42, 0.18, 0.36), k.white)
		card:Line({ { 0.02, 0.1 }, { 0, -0.3 }, { -0.03, -0.8 } }, { 0.07, 0.05, 0.02 }, k.line)
		return card.shape
	end, CARD)
end

-- ─── The lift ────────────────────────────────────────────────────────────────────────

local function arch(x: number, y0: number, y1: number): { number }
	return Brush.smooth({
		{ -x, y0 },
		{ -x, y1 },
		{ -x * 0.72, y1 + x * 0.6 },
		{ 0, y1 + x * 0.86 },
		{ x * 0.72, y1 + x * 0.6 },
		{ x, y1 },
		{ x, y0 },
	}, false, 5)
end

function Choir.lift(kit: Any): Any
	return Toon.thing(kit, "choir.lift", function(w, c)
		local card, k, mix = Toon.card(w), Choir.colours(w, c), w.Colour.mix
		local outer = arch(1.95, 0, 3.7)
		card:Rim(outer, 0.09, k.ink)
		card:Fill(outer, k.gold)
		card:Fill(arch(1.84, 0.02, 3.68), mix(k.gold, k.pale, 0.6))
		card:Fill(arch(1.66, 0.02, 3.6), k.deep)
		-- Inside it is only light.
		card:Fill({ -1.45, 0.02, 1.45, 0.02, 1.45, 3.9, -1.45, 3.9 }, k.ink)
		card:Fill({ -1.36, 0.02, 1.36, 0.02, 1.36, 3.82, -1.36, 3.82 }, function(_, v: number)
			return mix(0xFFFFFF, k.gold, math.clamp(v / 5.4, 0, 0.7))
		end)
		-- The dial above the door.
		local dial = {}
		for i = 0, 10 do
			local a = -pi / 2 + i / 10 * pi
			table.insert(dial, sin(a) * 0.72)
			table.insert(dial, Choir.DIAL.Y - 0.12 + cos(a) * 0.72 - 0.5)
		end
		card:Rim(dial, 0.07, k.ink)
		card:Fill(dial, k.white)
		for i = 0, 4 do
			local a = (i - 2) * 0.62
			card:Fill(
				oval(sin(a) * 0.56, Choir.DIAL.Y - 0.62 + cos(a) * 0.56, 0.05, 0.05),
				if i == 2 then k.beak else k.blue
			)
		end
		-- Two small wings at the top, for it has to fly.
		for s = -1, 1, 2 do
			for i = 0, 2 do
				local a = rad(48 + i * 24)
				local long = 1.1 - i * 0.2
				local x, y = s * (1.62 + sin(a) * long / 2), 4.5 + cos(a) * long / 2 - i * 0.12
				card:Fill(oval(x, y, 0.22, long / 2 + 0.06, -a * s), k.ink)
				card:Fill(oval(x, y, 0.16, long / 2, -a * s), if i == 1 then k.sky else k.white)
			end
		end
		return card.shape
	end, CARD)
end

function Choir.panel(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "choir.panel" .. tostring(left), function(w, c)
		local card, k, mix = Toon.card(w, left), Choir.colours(w, c), w.Colour.mix
		card:Fill({ 0, 0.03, 1.4, 0.03, 1.4, 3.82, 0, 3.82 }, k.ink)
		card:Fill({ 0.05, 0.1, 1.35, 0.1, 1.35, 3.76, 0.05, 3.76 }, k.gold)
		card:Fill({ 0.05, 0.1, 0.17, 0.1, 0.17, 3.76, 0.05, 3.76 }, k.pale)
		local pane =
			Brush.smooth({ { 0.3, 0.5 }, { 1.15, 0.5 }, { 1.15, 2.7 }, { 0.72, 3.4 }, { 0.3, 2.7 } }, true, 3)
		card:Fill(Toon.grow(pane, 0.06), k.deep)
		card:Fill(pane, mix(k.sky, k.white, 0.35))
		card:Line({ { 0.42, 2.4 }, { 0.72, 2.95 } }, { 0.05, 0.12 }, 0xFFFFFF)
		card:Fill(Brush.star(0.72, 1.5, 0.3, 0.45, 5, 0), k.gold)
		return card.shape
	end, CARD)
end

function Choir.hand(kit: Any): Any
	return Toon.thing(kit, "choir.hand", function(w, c)
		local card, k = Toon.card(w), Choir.colours(w, c)
		card:Line({ { 0, -0.04 }, { 0, 0.5 } }, { 0.12, 0.03 }, k.ink)
		card:Fill(oval(0, 0, 0.09, 0.09), k.ink)
		return card.shape
	end, CARD)
end

return Choir
