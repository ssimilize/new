--!native
--[[
	Balloon: what the effects of Don't Let Go are blown up from (set `dontletgo`, design/hero/lands/foil.md). Foil is a mirror in
	three hard cuts: a light band of sky, a dark horizon that smiles, a warm ground; around it the flat silver weld, and creases
	that run in from it. Rubber is the other kind: matt, one small light on every sausage.

		Balloon.lost(kit, i, mood) -> thing     one that somebody let go: 1 a bear 2 a whale 3 a heart 4 a star, about 1 to its edge, its
		                                    middle at the origin, its string below it. mood: "smile" | "oh"
		Balloon.zap(kit) -> thing           a shock, from the origin 1 down (Toon.along)       Balloon.spark(kit)   where it hits, 1 large
		Balloon.rope(kit) -> thing          a silver string, from the origin 1 down            Balloon.heart(kit)   a large one, 1 to its edge
		Balloon.dog(kit, mirrored?) -> thing      twisted from rubber, 2.7 high, looks to the right (mirrored: to the left)
		Balloon.pump(kit) -> thing          the bellows one steps on, 1 high; press it by its height
		Balloon.sheet(kit) -> thing         she, before there is any air in her: flat on the ground, her head to the left
		Balloon.arm(kit) Balloon.leg(kit)   what stands up from it first     Balloon.doll(kit) -> thing     all of her, full, 5.2 high
		Balloon.weight(kit) -> thing        what one ties balloons to, 1 high; its eye is at its top
		Balloon.bow(kit, "tied"|"open") -> thing      how it is tied to her, 1 to each side
		Balloon.garland(kit) -> thing       lamps on a wire, 11 to each side, hangs from the origin
		Balloon.wheel(kit) -> thing         the big wheel, WHEEL to its edge, turn it round the origin
		Balloon.car(kit, i, up?) -> thing   what hangs on it, from the origin 2.2 down; in it sits somebody (up: who waves)
		Balloon.gown(kit) -> thing          her gown, much too full of air: 1 to each side, 1.15 high, its waist at 1.1
		Balloon.crew(kit, i, mirrored?) -> thing      five small folk on the left who hold a rope, 1 high; the rope ends at the origin
		Balloon.tower(kit) Balloon.bell(kit)      the high striker, 6 high, and what is on its top (hangs from the origin, 1.1 high)
		Balloon.ribbon(kit) -> thing        a piece of the line she draws, from the origin 1 down
		Balloon.iris(kit) -> thing          before the picture: a ring of lamps, all dark outside of it; 1 = its hole
		Balloon.room(kit, 1 the fair at night|2 from far above|3 the same by day) -> thing

	Pose: "untied" she looks down at her feet and holds her arms away.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses: any = require(ReplicatedStorage.Packages.Wear.Poses)
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, min, max, sqrt =
	math.sin, math.cos, math.pi, math.floor, math.min, math.max, math.sqrt
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }

local Balloon = { WHEEL = 8 }

Poses.ROWS.untied = {
	hand = 0.1,
	arm = { 6, 46 },
	elbow = 14,
	leg = { 3, 6 },
	knee = 6,
	foot = 2,
	waist = -8,
	neck = -24,
	quick = 13,
	wings = Poses.ROWS.stand.wings,
	face = "o",
	move = function(t: number, add: any)
		add("neck", 0, 14 * sin(t * 3))
	end,
}

-- ─── Tools ───────────────────────────────────────────────────────────────────────────

local function colours(w: Any, c: Any): Any
	local mix, ink = w.Colour.mix, Toon.ink(c)
	return {
		mix = mix,
		ink = ink,
		red = c.main,
		gold = c.second,
		sky = c.accent,
		silver = c.metal,
		glow = c.glow,
		pink = c.hair,
		pale = c.tip,
		skin = c.skin or 0xC68A62,
		white = 0xFFFDF6,
		tones = { c.second, c.accent, c.main, c.hair, c.metal },
	}
end

local function make(kit: Any, key: string, fn: (Any, Any, Any) -> (), mirrored: boolean?): Any
	return Toon.thing(kit, "balloon." .. key .. (if mirrored then "m" else ""), function(w, c)
		local card = Toon.card(w, mirrored)
		card.step = 0.006
		fn(card, colours(w, c), w)
		return card.shape
	end, CARD)
end

local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 53.7 + n * 91.3) * 5813.7
	return x - floor(x)
end
local function move(path: { number }, x: number, y: number, size: number?): { number }
	local new, s = {}, size or 1
	for i = 1, #path, 2 do
		new[i], new[i + 1] = path[i] * s + x, path[i + 1] * s + y
	end
	return new
end
-- An outline from how far it is to the edge in every direction.
local function round(fn: (number) -> number, many: number?): { number }
	local path, n = {}, many or 30
	for i = 0, n - 1 do
		local a = i / n * 2 * pi + pi / 2
		local r = fn(a)
		path[i * 2 + 1], path[i * 2 + 2] = r * cos(a), r * sin(a)
	end
	return path
end
-- A round thing with other round things at its edge { x, y, r }.
local function lumps(body: number, list: { { number } }): (number) -> number
	return function(a: number): number
		local best = body
		for _, one in list do
			local along = one[1] * cos(a) + one[2] * sin(a)
			local off = one[3] ^ 2 - (one[1] ^ 2 + one[2] ^ 2 - along ^ 2)
			if off > 0 then
				best = max(best, along + sqrt(off))
			end
		end
		return best
	end
end

local function bounds(path: { number }): (number, number, number, number)
	local ax, ay, bx, by = 1e9, 1e9, -1e9, -1e9
	for i = 1, #path, 2 do
		ax, bx = min(ax, path[i]), max(bx, path[i])
		ay, by = min(ay, path[i + 1]), max(by, path[i + 1])
	end
	return ax, ay, bx, by
end

-- What lies between two curves, as far as it is inside the outline.
local function band(
	card: Any,
	path: { number },
	low: (number) -> number,
	high: (number) -> number,
	colour: any,
	many: number
)
	local ax, _, bx, _ = bounds(path)
	local tops, feet = {}, {}
	local function flush()
		if #tops > 1 then
			local out = {}
			for _, p in tops do
				table.insert(out, p[1])
				table.insert(out, p[2])
			end
			for i = #feet, 1, -1 do
				table.insert(out, feet[i][1])
				table.insert(out, feet[i][2])
			end
			card:Fill(out, colour)
		end
		tops, feet = {}, {}
	end
	for i = 0, many do
		local u = ax + (bx - ax) * (0.012 + 0.976 * i / many)
		local cross = {}
		for q = 1, #path, 2 do
			local p = (q + 1) % #path + 1
			local x, x2 = path[q], path[p]
			if (x <= u) ~= (x2 <= u) then
				table.insert(cross, path[q + 1] + (path[p + 1] - path[q + 1]) * (u - x) / (x2 - x))
			end
		end
		table.sort(cross)
		local best, from, to = 0.004, nil, nil
		for q = 1, #cross - 1, 2 do
			local a, b = max(cross[q], low(u)), min(cross[q + 1], high(u))
			if b - a > best then
				best, from, to = b - a, a, b
			end
		end
		if from and to then
			table.insert(tops, { u, to })
			table.insert(feet, { u, from })
		else
			flush()
		end
	end
	flush()
end

-- Foil, full of air. thick = the dark line around it; many = columns of the mirror.
local function foil(card: Any, k: Any, path: { number }, colour: number, thick: number, many: number?)
	local mix, weld, n = k.mix, thick * 0.95, many or 14
	card:Rim(path, weld + thick, k.ink)
	card:Rim(path, weld, mix(k.silver, 0xFFFFFF, 0.25))
	card:Fill(path, mix(colour, k.ink, 0.4))
	local full = Toon.grow(path, -thick * 0.7)
	card:Fill(full, colour)
	local ax, ay, bx, by = bounds(full)
	local x, half, tall = (ax + bx) / 2, max((bx - ax) / 2, 1e-3), by - ay
	local function curve(share: number, bend: number): (number) -> number
		return function(u: number): number
			local s = (u - x) / half
			return ay + tall * (share + bend * s * s + 0.012 * sin(s * 7 + 1))
		end
	end
	band(card, full, curve(-1, 0), curve(0.17, 0.13), mix(colour, k.glow, 0.5), n)
	band(card, full, curve(0.25, 0.17), curve(0.42, 0.13), mix(colour, k.ink, 0.46), n)
	band(card, full, curve(0.44, 0.13), curve(0.465, 0.13), mix(colour, 0xFFFFFF, 0.42), n)
	band(card, full, curve(0.7, -0.17), curve(0.87, -0.15), mix(colour, 0xFFFFFF, 0.8), n)
	-- The creases: thick at the weld, gone after a hand's width.
	local count, turning = #full // 2, 0
	for i = 1, #full, 2 do
		local q = (i + 1) % #full + 1
		turning += full[i] * full[q + 1] - full[q] * full[i + 1]
	end
	local each = max(1, floor(count / 15))
	for i = 1, count, each do
		local p, q = (i - 2) % count + 1, i % count + 1
		local px, py = full[i * 2 - 1], full[i * 2]
		local tx, ty = full[q * 2 - 1] - full[p * 2 - 1], full[q * 2] - full[p * 2]
		local long = max(sqrt(tx * tx + ty * ty), 1e-6)
		if turning < 0 then
			long = -long
		end
		tx, ty = tx / long, ty / long
		local reach = min(half * 2, tall) * (0.1 + 0.08 * hash(i, 4))
		local w = thick * 0.42
		-- (inwards is to the left of an outline that goes round against the clock)
		card:Fill({
			px - tx * w,
			py - ty * w,
			px + tx * w,
			py + ty * w,
			px - ty * reach + tx * w,
			py + tx * reach + ty * w,
		}, mix(colour, if i % (2 * each) == 1 then k.ink else 0xFFFFFF, 0.5))
	end
end

-- Rubber: one sausage from a to b, round at both ends.
local function sausage(
	card: Any,
	k: Any,
	a: { number },
	b: { number },
	r: number,
	colour: number,
	thick: number
)
	local dx, dy = b[1] - a[1], b[2] - a[2]
	local long = max(sqrt(dx * dx + dy * dy), 1e-6)
	dx, dy = dx / long, dy / long
	local function shell(much: number, x: number, y: number): { number }
		local path = {}
		for side = 0, 1 do
			local from = math.atan2(dy, dx) - pi / 2 + side * pi
			local mx, my = if side == 0 then b[1] else a[1], if side == 0 then b[2] else a[2]
			for i = 0, 5 do
				local c = from + i / 5 * pi
				table.insert(path, mx + x + much * cos(c))
				table.insert(path, my + y + much * sin(c))
			end
		end
		return path
	end
	card:Fill(shell(r + thick, 0, 0), k.ink)
	card:Fill(shell(r, 0, 0), k.mix(colour, k.ink, 0.3))
	card:Fill(shell(r * 0.8, -r * 0.1, r * 0.16), colour)
	local top = if a[2] > b[2] then a else b
	card:Fill(oval(top[1] - r * 0.34, top[2] + r * 0.36, r * 0.2, r * 0.13, 0.6), 0xFFFFFF)
end

local function heart(a: number): number
	local s, c = sin(a), math.abs(cos(a))
	return (0.62 + 0.42 * c ^ 0.55 * (if s > 0 then 1 - 0.22 * s else 1)) + 0.46 * max(0, -s) ^ 7
end
local function star(a: number): number
	local u = math.abs(((a - pi / 2) * 5 / (2 * pi) + 0.5) % 1 - 0.5) * 2
	return 1.08 - 0.42 * u ^ 0.85
end

-- The end every balloon has, and its string.
local function tail(card: Any, k: Any, y: number, x: number?)
	local u = x or 0
	card:Line(
		{ { u, y }, { u + 0.16, y - 0.5 }, { u - 0.12, y - 1.0 }, { u + 0.06, y - 1.45 } },
		0.13,
		k.ink,
		4
	)
	card:Line(
		{ { u, y }, { u + 0.16, y - 0.5 }, { u - 0.12, y - 1.0 }, { u + 0.06, y - 1.43 } },
		0.055,
		k.white,
		4
	)
	card:Fill({ u, y + 0.14, u + 0.24, y - 0.2, u - 0.24, y - 0.2 }, k.ink)
	card:Fill({ u, y + 0.06, u + 0.14, y - 0.14, u - 0.14, y - 0.14 }, k.silver)
end

-- ─── The lost ones ───────────────────────────────────────────────────────────────────

local EARS = lumps(0.84, { { -0.62, 0.7, 0.32 }, { 0.62, 0.7, 0.32 } })
local WHALE = {
	{ -1.08, 0.62 },
	{ -0.86, 0.5 },
	{ -0.62, 0.74 },
	{ -0.52, 0.42 },
	{ -0.3, 0.3 },
	{ 0.2, 0.66 },
	{ 0.8, 0.56 },
	{ 1.1, 0.04 },
	{ 0.84, -0.56 },
	{ 0.16, -0.74 },
	{ -0.5, -0.5 },
	{ -0.8, 0.08 },
}

function Balloon.lost(kit: Any, i: number, mood: string): Any
	return make(kit, "lost" .. i .. mood, function(card, k, w)
		local function face(x: number, y: number, size: number, gap: number?)
			Pals.face(
				card,
				w,
				{ x = x, y = y, size = size, mood = mood, ink = k.ink, gap = gap, cheek = false }
			)
		end
		if i == 1 then
			tail(card, k, -0.86)
			foil(card, k, round(EARS, 34), k.gold, 0.06)
			card:Fill(oval(0, -0.22, 0.4, 0.3), k.mix(k.gold, 0xFFFFFF, 0.72))
			card:Fill(oval(0, -0.08, 0.13, 0.09), k.ink)
			face(0, 0.16, 0.72)
		elseif i == 2 then
			tail(card, k, -0.74, 0.2)
			foil(card, k, soft(WHALE, 3), k.sky, 0.06)
			card:Line({ { 0.0, -0.36 }, { 0.5, -0.44 }, { 0.98, -0.3 } }, { 0.03, 0.09, 0.03 }, k.white, 4)
			face(0.5, 0.06, 0.52)
			card:Line({ { 0.2, 0.78 }, { 0.2, 1.06 }, { 0.0, 1.16 } }, 0.09, k.white, 3)
			card:Line({ { 0.2, 0.78 }, { 0.2, 1.06 }, { 0.42, 1.16 } }, 0.09, k.white, 3)
		elseif i == 3 then
			tail(card, k, -1.06)
			foil(card, k, round(heart, 36), k.red, 0.06)
			face(0, 0.06, 0.6)
		else
			tail(card, k, -0.62)
			foil(card, k, round(star, 40), k.pink, 0.06)
			face(0, 0.02, 0.5)
		end
	end)
end

function Balloon.heart(kit: Any): Any
	return make(kit, "heart", function(card, k)
		foil(card, k, round(heart, 48), k.red, 0.026, 22)
	end)
end

function Balloon.zap(kit: Any): Any
	return make(kit, "zap", function(card, k)
		local points =
			{ { 0, 0 }, { 0.16, -0.26 }, { -0.1, -0.36 }, { 0.12, -0.64 }, { -0.12, -0.72 }, { 0, -1 } }
		for layer = 1, 3 do
			local wide = if layer == 1 then 0.2 elseif layer == 2 then 0.12 else 0.05
			card:Line(
				points,
				{ wide * 0.6, wide, wide, wide, wide, wide * 0.4 },
				if layer == 1 then k.ink elseif layer == 2 then k.gold else 0xFFFFFF,
				1
			)
		end
	end)
end

function Balloon.spark(kit: Any): Any
	return make(kit, "spark", function(card, k)
		for layer = 1, 3 do
			local path, s = {}, if layer == 1 then 1 elseif layer == 2 then 0.8 else 0.5
			for i = 0, 15 do
				local a = i / 16 * 2 * pi
				local r = s * (if i % 2 == 1 then 0.42 else 0.8 + 0.2 * hash(i, 2))
				table.insert(path, r * cos(a))
				table.insert(path, r * sin(a))
			end
			card:Fill(path, if layer == 1 then k.ink elseif layer == 2 then k.gold else 0xFFFFFF)
		end
	end)
end

function Balloon.rope(kit: Any): Any
	return make(kit, "rope", function(card, k)
		card:Line({ { 0, 0 }, { 0, -1 } }, 0.16, k.ink, 1)
		card:Line({ { 0, 0 }, { 0, -1 } }, 0.08, k.mix(k.silver, 0xFFFFFF, 0.4), 1)
	end)
end

function Balloon.ribbon(kit: Any): Any
	return make(kit, "ribbon", function(card, k)
		-- (longer than its place: the pieces lie on each other)
		card:Fill(oval(0, -0.5, 0.34, 0.66), k.ink)
		card:Up(0.05)
		card:Fill(oval(0, -0.5, 0.24, 0.62), k.gold)
		card:Fill({ -0.15, -0.05, -0.06, -0.05, -0.06, -0.95, -0.15, -0.95 }, 0xFFF6C8)
	end)
end

-- ─── Who pumps, and whom ─────────────────────────────────────────────────────────────

function Balloon.dog(kit: Any, mirrored: boolean?): Any
	return make(kit, "dog", function(card, k)
		local own, far = k.sky, k.mix(k.sky, k.ink, 0.22)
		local t = 0.055
		sausage(card, k, { -0.95, 1.4 }, { -1.3, 2.15 }, 0.13, own, t)
		card:Fill(oval(-1.33, 2.34, 0.13, 0.13), k.ink)
		card:Fill(oval(-1.33, 2.34, 0.08, 0.08), own)
		sausage(card, k, { -0.6, 1.1 }, { -0.52, 0.26 }, 0.2, far, t)
		sausage(card, k, { 0.62, 1.1 }, { 0.72, 0.26 }, 0.2, far, t)
		sausage(card, k, { -0.7, 1.3 }, { 0.5, 1.3 }, 0.27, own, t)
		sausage(card, k, { -0.92, 1.1 }, { -0.96, 0.24 }, 0.22, own, t)
		sausage(card, k, { 0.36, 1.1 }, { 0.3, 0.24 }, 0.22, own, t)
		sausage(card, k, { 0.62, 1.44 }, { 0.8, 1.96 }, 0.2, own, t)
		sausage(card, k, { 0.66, 2.24 }, { 0.44, 2.86 }, 0.18, far, t)
		sausage(card, k, { 0.98, 2.2 }, { 1.62, 2.1 }, 0.23, own, t)
		sausage(card, k, { 0.86, 2.3 }, { 0.8, 2.92 }, 0.2, own, t)
		card:Fill(oval(1.86, 2.16, 0.1, 0.09), k.ink)
		card:Fill(oval(1.2, 2.32, 0.075, 0.1), k.ink)
		card:Fill(oval(1.18, 2.36, 0.03, 0.03), 0xFFFFFF)
		-- Its collar.
		card:Line({ { 0.5, 1.72 }, { 0.92, 1.62 } }, 0.2, k.ink, 1)
		card:Line({ { 0.52, 1.72 }, { 0.9, 1.63 } }, 0.11, k.red, 1)
	end, mirrored)
end

function Balloon.pump(kit: Any): Any
	return make(kit, "pump", function(card, k)
		card:Fill(Pals.box(-1.3, 0, 1.3, 0.26, 0.1), k.ink)
		card:Fill(Pals.box(-1.22, 0.06, 1.22, 0.2, 0.06), k.silver)
		for i = 0, 2 do
			local y = 0.22 + i * 0.2
			card:Fill(
				{ -0.8, y, 0.8, y, 1.06, y + 0.1, 0.8, y + 0.22, -0.8, y + 0.22, -1.06, y + 0.1 },
				k.ink
			)
			card:Fill({
				-0.76,
				y + 0.03,
				0.76,
				y + 0.03,
				0.96,
				y + 0.1,
				0.76,
				y + 0.17,
				-0.76,
				y + 0.17,
				-0.96,
				y + 0.1,
			}, if i % 2 == 0 then k.red else k.mix(k.red, k.ink, 0.3))
		end
		card:Fill(Pals.box(-1.16, 0.78, 1.16, 1.02, 0.1), k.ink)
		card:Fill(Pals.box(-1.08, 0.84, 1.08, 0.96, 0.06), k.gold)
	end)
end

local function face(card: Any, k: Any, x: number, y: number, s: number)
	-- Air is all that is in her head for now.
	for side = -1, 1, 2 do
		card:Line({
			{ x + side * 0.42 * s - 0.2 * s, y },
			{ x + side * 0.42 * s, y - 0.12 * s },
			{ x + side * 0.42 * s + 0.2 * s, y },
		}, 0.09 * s, k.ink, 3)
		card:Fill(oval(x + side * 0.68 * s, y - 0.28 * s, 0.17 * s, 0.1 * s), k.pink)
	end
	card:Line(
		{ { x - 0.16 * s, y - 0.32 * s }, { x, y - 0.42 * s }, { x + 0.16 * s, y - 0.32 * s } },
		0.08 * s,
		k.ink,
		3
	)
end

function Balloon.sheet(kit: Any): Any
	return Toon.thing(kit, "balloon.sheet", function(w, c)
		local card = Toon.card(w)
		local k = colours(w, c)
		local mix = k.mix
		local function flat(points: { Any }, colour: number)
			local path = soft(points, 2)
			card:Fill(Toon.grow(path, 0.13), k.ink)
			card:Fill(Toon.grow(path, 0.06), k.silver)
			card:Fill(path, mix(colour, k.ink, 0.12))
		end
		for side = -1, 1, 2 do
			flat(
				{ { -2.3, side * 0.7 }, { -3.6, side * 1.0 }, { -3.7, side * 1.5 }, { -2.4, side * 1.3 } },
				k.pink
			)
			flat(
				{ { -0.8, side * 0.6 }, { 0.2, side * 2.0 }, { -0.3, side * 2.3 }, { -1.3, side * 1.1 } },
				k.sky
			)
			flat(
				{ { 1.6, side * 0.3 }, { 3.0, side * 0.5 }, { 3.1, side * 1.0 }, { 1.6, side * 0.95 } },
				k.gold
			)
		end
		flat({ { -1.0, 0.5 }, { 1.7, 1.7 }, { 2.0, 0 }, { 1.7, -1.7 }, { -1.0, -0.5 } }, k.red)
		flat(
			{ { -1.0, 0.9 }, { -2.0, 1.15 }, { -2.8, 0.8 }, { -2.8, -0.8 }, { -2.0, -1.15 }, { -1.0, -0.9 } },
			k.skin
		)
		-- No air, only folds.
		for i = 0, 11 do
			local x, y = -2.4 + 4.2 * hash(i, 1), 2.0 * (hash(i, 2) - 0.5)
			local a = hash(i, 3) * pi
			card:Line(
				{ { x, y }, { x + 0.7 * cos(a), y + 0.4 * sin(a) } },
				{ 0.12, 0.01 },
				if i % 2 == 0 then mix(k.red, k.ink, 0.5) else 0xFFF1E8,
				1
			)
		end
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Balloon.arm(kit: Any): Any
	return make(kit, "arm", function(card, k)
		foil(
			card,
			k,
			soft({ { -0.5, 0 }, { 0.5, 0 }, { 0.72, 0.8 }, { 0.4, 1.4 }, { -0.4, 1.4 }, { -0.72, 0.8 } }),
			k.sky,
			0.07
		)
		sausage(card, k, { 0.32, 1.9 }, { 0.66, 2.2 }, 0.14, k.skin, 0.06)
		foil(card, k, oval(0, 1.95, 0.42, 0.5), k.skin, 0.06, 10)
	end)
end

function Balloon.leg(kit: Any): Any
	return make(kit, "leg", function(card, k)
		foil(
			card,
			k,
			soft({ { -0.4, 0 }, { 0.4, 0 }, { 0.46, 1.0 }, { 0.36, 1.7 }, { -0.36, 1.7 }, { -0.46, 1.0 } }),
			k.gold,
			0.07
		)
		for i = 0, 1 do
			card:Line(
				{ { -0.4, 0.5 + i * 0.6 }, { 0, 0.4 + i * 0.6 }, { 0.4, 0.5 + i * 0.6 } },
				0.2,
				k.red,
				3
			)
		end
		foil(
			card,
			k,
			soft({ { -0.42, 1.66 }, { 0.5, 1.62 }, { 1.1, 2.1 }, { 0.8, 2.6 }, { -0.3, 2.4 } }),
			k.silver,
			0.07
		)
	end)
end

function Balloon.doll(kit: Any): Any
	return make(kit, "doll", function(card, k)
		for side = -1, 1, 2 do
			-- Four sausages for each pigtail, and they stand up.
			local x, y = side * 1.0, 4.3
			for i = 1, 3 do
				local x2, y2 = x + side * (0.5 - 0.14 * i), y + 0.62
				sausage(card, k, { x, y }, { x2, y2 }, 0.27 - 0.02 * i, k.pink, 0.07)
				x, y = x2 + side * 0.03, y2 + 0.3
			end
			foil(card, k, oval(side * 0.52, 0.42, 0.42, 0.42), k.silver, 0.07, 10)
			foil(card, k, oval(side * 1.5, 1.95, 0.46, 0.4, side * 0.5), k.skin, 0.06, 8)
			foil(card, k, oval(side * 1.12, 2.24, 0.52, 0.5), k.sky, 0.07, 10)
		end
		foil(
			card,
			k,
			soft({
				{ -0.5, 2.6 },
				{ 0.5, 2.6 },
				{ 1.2, 1.7 },
				{ 1.42, 0.8 },
				{ 0.7, 0.56 },
				{ -0.7, 0.56 },
				{ -1.42, 0.8 },
				{ -1.2, 1.7 },
			}),
			k.red,
			0.08
		)
		foil(card, k, oval(0, 3.5, 1.3, 1.1), k.skin, 0.08, 16)
		for i = -1, 1 do
			sausage(card, k, { i * 0.56 - 0.2, 4.28 }, { i * 0.56 + 0.2, 4.2 }, 0.24, k.pink, 0.06)
		end
		foil(
			card,
			k,
			{ -0.7, 4.5, 0.7, 4.5, 0.9, 5.3, 0.4, 4.98, 0, 5.5, -0.4, 4.98, -0.9, 5.3 },
			k.gold,
			0.06,
			12
		)
		face(card, k, 0, 3.4, 1)
	end)
end

function Balloon.weight(kit: Any): Any
	return make(kit, "weight", function(card, k)
		card:Ring(oval(0, 0.86, 0.13, 0.14), 0.12, k.ink)
		card:Ring(oval(0, 0.86, 0.13, 0.14), 0.05, k.gold)
		foil(
			card,
			k,
			soft(
				{ { -0.34, 0.7 }, { 0.34, 0.7 }, { 0.62, 0.12 }, { 0.5, 0 }, { -0.5, 0 }, { -0.62, 0.12 } },
				3
			),
			k.mix(k.silver, k.ink, 0.12),
			0.05,
			10
		)
		card:Fill(move(round(heart, 18), 0, 0.33, 0.22), k.ink)
		card:Fill(move(round(heart, 18), 0, 0.33, 0.16), k.red)
	end)
end

function Balloon.bow(kit: Any, how: string): Any
	return make(kit, "bow" .. how, function(card, k)
		local function line(points: { Any }, wide: number)
			card:Line(points, wide + 0.12, k.ink, 6)
			card:Line(points, wide, k.mix(k.silver, 0xFFFFFF, 0.4), 6)
		end
		if how == "tied" then
			line({ { 0, 0 }, { -0.5, 0.5 }, { -0.95, 0.3 }, { -0.6, -0.05 }, { 0, 0 } }, 0.13)
			line({ { 0, 0 }, { 0.5, 0.5 }, { 0.95, 0.3 }, { 0.6, -0.05 }, { 0, 0 } }, 0.13)
			line({ { 0, 0 }, { -0.3, -0.4 }, { -0.5, -0.8 } }, 0.13)
		else
			-- One loop has slipped out.
			line({ { 0, 0 }, { -0.4, 0.3 }, { -0.62, 0.12 }, { -0.36, -0.08 }, { 0, 0 } }, 0.13)
			line({ { 0, 0 }, { 0.5, 0.1 }, { 0.9, -0.3 }, { 1.2, -0.2 } }, 0.13)
			line({ { 0, 0 }, { -0.3, -0.5 }, { -0.8, -0.7 } }, 0.13)
		end
		line({ { 0, 0 }, { 0.02, -0.5 }, { 0, -1.0 } }, 0.13)
		card:Fill(oval(0, 0, 0.24, 0.2), k.ink)
		card:Fill(oval(0, 0.01, 0.16, 0.13), k.gold)
	end)
end

-- ─── The fair ────────────────────────────────────────────────────────────────────────

local function lamp(card: Any, k: Any, x: number, y: number, r: number, tone: number)
	card:Fill(oval(x, y, r * 1.28, r * 1.28), k.ink)
	card:Fill(oval(x, y, r, r), tone)
	card:Fill(oval(x - r * 0.2, y + r * 0.2, r * 0.5, r * 0.5), 0xFFFDF0)
end

function Balloon.garland(kit: Any): Any
	return make(kit, "garland", function(card, k)
		local wire = {}
		for i = -10, 10 do
			local s = i / 10
			table.insert(wire, { s * 11, -2.2 * (1 - s * s) })
		end
		card:Line(wire, 0.16, k.ink, 1)
		for i = -9, 9, 2 do
			local s = i / 10
			lamp(card, k, s * 11, -2.2 * (1 - s * s) - 0.55, 0.44, if i % 4 == 1 then k.gold else k.glow)
		end
	end)
end

function Balloon.wheel(kit: Any): Any
	return make(kit, "wheel", function(card, k)
		local R = Balloon.WHEEL
		for i = 0, 7 do
			local a = i / 8 * 2 * pi
			card:Line({ { 0, 0 }, { R * cos(a), R * sin(a) } }, 0.5, k.ink, 1)
			card:Line({ { 0, 0 }, { R * cos(a), R * sin(a) } }, 0.24, k.silver, 1)
		end
		for _, r in { R, R * 0.62 } do
			local path = oval(0, 0, r, r)
			card:Ring(path, 0.72, k.ink)
			card:Ring(path, 0.4, if r == R then k.red else k.gold)
		end
		for i = 0, 15 do
			local a = (i + 0.5) / 16 * 2 * pi
			lamp(card, k, R * cos(a), R * sin(a), 0.3, k.glow)
		end
		card:Fill(oval(0, 0, 1.3, 1.3), k.ink)
		card:Fill(oval(0, 0, 1.05, 1.05), k.gold)
		card:Fill(move(round(star, 20), 0, 0, 0.8), 0xFFF6C8)
	end)
end

function Balloon.car(kit: Any, i: number, up: boolean?): Any
	return make(kit, "car" .. i .. (if up then "up" else ""), function(card, k, w)
		local own = k.tones[(i - 1) % 4 + 1]
		card:Line({ { 0, 0 }, { -1.1, -1.2 } }, 0.16, k.ink, 1)
		card:Line({ { 0, 0 }, { 1.1, -1.2 } }, 0.16, k.ink, 1)
		local kind = ({ "bear", "bunny", "cat", "mouse", "frog", "chick" })[(i - 1) % 6 + 1]
		local coat = ({ 0xD79A5C, 0xFFF1E6, 0x8E7BB0, 0xB9BFD2, 0x8FD070, 0xFFD85C })[(i - 1) % 6 + 1]
		if up then
			card:Line({ { 0.5, -1.4 }, { 0.95, -0.7 } }, 0.42, k.ink, 1)
			card:Line({ { 0.5, -1.4 }, { 0.93, -0.74 } }, 0.28, coat, 1)
		end
		Pals.head(card, w, {
			kind = kind,
			x = 0,
			y = -0.95,
			size = 0.62,
			mood = if up then "happy" else "smile",
			coat = coat,
			ink = k.ink,
		})
		foil(
			card,
			k,
			soft({ { -1.25, -1.2 }, { 1.25, -1.2 }, { 1.05, -2.1 }, { 0, -2.4 }, { -1.05, -2.1 } }, 3),
			own,
			0.08,
			12
		)
	end)
end

function Balloon.tower(kit: Any): Any
	return make(kit, "tower", function(card, k)
		card:Fill({ -0.8, 0, 0.8, 0, 0.42, 0.7, -0.42, 0.7 }, k.ink)
		card:Fill({ -0.66, 0.08, 0.66, 0.08, 0.34, 0.62, -0.34, 0.62 }, k.red)
		card:Fill(Pals.box(-0.42, 0.5, 0.42, 6, 0.12), k.ink)
		for i = 0, 7 do
			local y = 0.62 + i * 0.66
			card:Fill({ -0.32, y, 0.32, y, 0.32, y + 0.6, -0.32, y + 0.6 }, k.mix(k.sky, k.red, i / 7))
			card:Fill({ -0.32, y + 0.52, 0.02, y + 0.52, 0.02, y + 0.6, -0.32, y + 0.6 }, 0xFFF6E0)
		end
	end)
end

function Balloon.bell(kit: Any): Any
	return make(kit, "bell", function(card, k)
		card:Fill(oval(0, -0.98, 0.17, 0.17), k.ink)
		card:Fill(oval(0, -0.98, 0.1, 0.1), k.silver)
		foil(
			card,
			k,
			soft({
				{ -0.16, -0.06 },
				{ 0.16, -0.06 },
				{ 0.42, -0.4 },
				{ 0.6, -0.86 },
				{ 0, -0.94 },
				{ -0.6, -0.86 },
				{ -0.42, -0.4 },
			}, 3),
			k.gold,
			0.05,
			12
		)
	end)
end

function Balloon.gown(kit: Any): Any
	return make(kit, "gown", function(card, k)
		-- From the sides to the middle, each chamber before the one beside it.
		for ring = 3, 1, -1 do
			for side = -1, 1, 2 do
				if ring > 1 or side == 1 then
					local x = side * ({ 0, 0.42, 0.74 })[ring]
					local wide = ({ 0.3, 0.29, 0.25 })[ring]
					local low = ({ 0, 0.03, 0.12 })[ring]
					local path = soft({
						{ x * 0.2 - 0.06, 1.13 - 0.04 * (ring - 1) },
						{ x * 0.2 + 0.06, 1.13 - 0.04 * (ring - 1) },
						{ x * 0.72 + wide * 0.86, 0.86 - 0.08 * (ring - 1) },
						{ x + wide, 0.46 },
						{ x + wide * 0.8, low + 0.1 },
						{ x, low },
						{ x - wide * 0.8, low + 0.1 },
						{ x - wide, 0.46 },
						{ x * 0.72 - wide * 0.86, 0.86 - 0.08 * (ring - 1) },
					}, 4)
					foil(card, k, path, if ring == 2 then k.mix(k.red, 0xFFFFFF, 0.16) else k.red, 0.016, 12)
				end
			end
		end
		card:Line({ { -0.2, 1.1 }, { 0, 1.07 }, { 0.2, 1.1 } }, 0.1, k.ink, 3)
		card:Line({ { -0.19, 1.1 }, { 0, 1.07 }, { 0.19, 1.1 } }, 0.065, k.gold, 3)
	end)
end

function Balloon.crew(kit: Any, i: number, mirrored: boolean?): Any
	return make(kit, "crew" .. i, function(card, k)
		card:Line({ { -3.1, 0.34 }, { 0, 0.5 } }, 0.11, k.ink, 1)
		for q = 4, 0, -1 do
			local x = -0.5 - q * 0.62
			local own = k.tones[(q + i) % 5 + 1]
			local coat = ({ 0xF7CDB2, 0xC68A62, 0x8A5A3C, 0xFFE0C2, 0xA9745C })[(q * 2 + i) % 5 + 1]
			-- They lean against it with all they have.
			card:Line({ { x + 0.26, 0.02 }, { x, 0.3 } }, 0.2, k.ink, 1)
			card:Line({ { x + 0.02, 0.02 }, { x - 0.06, 0.3 } }, 0.2, k.ink, 1)
			card:Fill(oval(x - 0.08, 0.42, 0.24, 0.29, 0.35), k.ink)
			card:Fill(oval(x - 0.08, 0.42, 0.18, 0.23, 0.35), own)
			card:Fill(oval(x - 0.2, 0.83, 0.24, 0.23), k.ink)
			card:Fill(oval(x - 0.2, 0.83, 0.18, 0.17), coat)
			card:Fill(oval(x - 0.13, 0.85, 0.035, 0.05), k.ink)
			card:Fill(oval(x - 0.02, 0.84, 0.035, 0.05), k.ink)
			card:Line({ { x - 0.02, 0.5 }, { x + 0.24, 0.44 } }, 0.14, k.ink, 1)
			card:Line({ { x - 0.02, 0.5 }, { x + 0.24, 0.44 } }, 0.08, coat, 1)
		end
	end, mirrored)
end

function Balloon.iris(kit: Any): Any
	return make(kit, "iris", function(card, k)
		local dark = k.mix(k.ink, 0x120820, 0.4)
		local N = 40
		for i = 0, N - 1 do
			local a, b = i / N * 2 * pi, (i + 1) / N * 2 * pi
			for _, row in { { 1, 1.5, k.red }, { 1.5, 90, dark } } do
				local p, q = row[1], row[2]
				card:_triangle(
					{ p * cos(a), p * sin(a), q * cos(a), q * sin(a), q * cos(b), q * sin(b) },
					row[3]
				)
				card:_triangle(
					{ p * cos(a), p * sin(a), q * cos(b), q * sin(b), p * cos(b), p * sin(b) },
					row[3]
				)
			end
		end
		card:Up(0.01)
		card:Ring(oval(0, 0, 1.02, 1.02), 0.06, k.gold)
		card:Ring(oval(0, 0, 1.5, 1.5), 0.08, k.gold)
		for i = 0, 15 do
			local a = i / 16 * 2 * pi
			lamp(card, k, 1.25 * cos(a), 1.25 * sin(a), 0.13, if i % 2 == 0 then k.glow else k.gold)
		end
	end)
end

function Balloon.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "balloon.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		local night = kind < 3
		local low = if kind == 1
			then mix(k.red, 0x5A2A86, 0.62)
			elseif kind == 2 then mix(k.red, 0x6A2E96, 0.5)
			else 0xFFE9C4
		local high = if night then 0x24124E else 0x3FB4F4
		room:Wall({
			{ -20, low },
			{ 0, low },
			{ 12, mix(low, high, 0.35) },
			{ 32, mix(low, high, 0.75) },
			{ 60, high },
			{ 90, if night then 0x170B36 else mix(high, 0x1E7FD8, 0.5) },
		})
		if night then
			for i = 0, 46 do
				local s = 0.25 + 0.3 * hash(i, 3)
				room:Draw(
					{ -s, 0, 0, -s * 0.5, s, 0, 0, s * 1.6 },
					360 * hash(i, 1),
					26 + 50 * hash(i, 2),
					mix(k.glow, high, 0.25),
					0.4
				)
			end
		else
			for i = 0, 9 do
				local x = 36 * i + 10 * hash(i, 2)
				local size = 3 + 2.4 * hash(i, 4)
				room:Draw(
					move(
						round(
							lumps(0.7, { { -0.9, -0.2, 0.5 }, { 0.95, -0.2, 0.55 }, { 0.4, 0.3, 0.6 } }),
							26
						),
						0,
						0,
						size
					),
					x,
					24 + 16 * hash(i, 5),
					0xFFFFFF,
					1.6
				)
			end
		end
		-- Tents, large when she stands among them and very small when she does not.
		local small = kind > 1
		local many, size = if small then 34 else 11, if small then 0.42 else 1.5
		for i = 0, many - 1 do
			local turn = 360 * i / many + (if small then 5 * hash(i, 1) else 0)
			local s = size * (0.8 + 0.5 * hash(i, 2))
			local own = k.tones[i % 4 + 1]
			local dim = if kind == 1 then 0.5 elseif kind == 2 then 0.32 else 0
			local tone, white = mix(own, low, dim), mix(k.white, low, dim)
			local depth = if small then 1.0 else 2.6
			local up = if small then -3 else -2
			for q = -2, 2 do
				local x = q * 1.6 * s
				room:Draw(
					{ x - 0.8 * s, 0, x + 0.8 * s, 0, x + 0.8 * s, 3.4 * s, x - 0.8 * s, 3.4 * s },
					turn,
					up,
					if q % 2 == 0 then tone else white,
					depth
				)
				room:Draw(
					{ (q - 0.5) * 1.9 * s, 3.2 * s, (q + 0.5) * 1.9 * s, 3.2 * s, 0, 6.4 * s },
					turn,
					up,
					if q % 2 == 0 then white else tone,
					depth + 0.06
				)
			end
			room:Draw(
				{ -0.14 * s, 6.2 * s, 1.5 * s, 7.2 * s, -0.14 * s, 7.9 * s },
				turn,
				up,
				mix(k.gold, low, dim),
				depth + 0.1
			)
		end
		local ground = if night then mix(k.red, 0x3A1C5E, 0.7) else 0xF7B98E
		local lit = if night then mix(ground, k.glow, 0.42) else 0xFFE7B8
		room:Floor({ { 0, lit }, { 9, mix(lit, ground, 0.5) }, { 22, ground }, { 46.4, low } })
		return room.shape
	end, CARD)
end

return Balloon
