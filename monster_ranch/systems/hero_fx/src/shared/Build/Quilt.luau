--!native
--[[
	Quilt: a brand-new cuddly toy and who hides in it (set readyornot). Teal plush stuffed until it creaks, yellow stitches one can
	count, warm milk, raspberry, brass; and the smallest rabbit of the land, both paws before its eyes.

		Quilt.rabbit(kit, how) -> thing     stands on the origin, 1.75 high: "hide" "peek" "oh" "joy"
		Quilt.hides(kit) -> flip            all four of them, by name
		Quilt.bundle(kit, mirrored?) -> thing       five of them, head over heels, round the origin, 2.3 to each side
		Quilt.stitch(kit) -> thing          one stitch, one unit long, from the origin down (Toon.along)
		Quilt.thread(kit) -> thing          the same without a rim: a thin thread, stretched to any length
		Quilt.needle(kit) -> thing          brass, its point at the origin, upward, 2.2 long; its eye is Quilt.EYE above the point
		Quilt.lump(kit, how) -> thing       a blanket with somebody under it, 4.3 high, two pigs look out: "still" "tug" (to the right)
		Quilt.cloth(kit, 1|2) -> thing      the blanket alone, in the air, 2.7 to each side
		Quilt.shiver(kit) -> thing           what one sees of a giggle: strokes on both sides, 1 from the middle
		Quilt.runner(kit, tone) -> thing    a small lump with two ears, 1.5 high; tone 1..3
		Quilt.hill(kit) -> thing            9.4 high, 7.4 to each side, its zip shut
		Quilt.ear(kit, mirrored?) -> thing  one of its ears, from the origin up and over, 6 high
		Quilt.gap(kit) -> thing             the open zip: from the origin 8 down, 2.6 to each side at its upper end
		Quilt.slider(kit) -> thing          and what opens it, one unit high
		Quilt.shine(kit) -> thing           light that falls out, one unit to its edge
		Quilt.cotton(kit) -> thing          stuffing, one unit round
		Quilt.field(kit) -> thing           the ground: a quilt in relief, 21 to each side; scale Y and it breathes
		Quilt.room(kit, 1 with shut eyes|2 with open ones) -> thing
		Quilt.paw(kit, side) -> thing       before the picture (Reel:Over): it covers its half of it

	Poses: "seek" both hands before her eyes, "spy" she looks for somebody.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses: any = require(ReplicatedStorage.Packages.Wear.Poses)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local sin, cos, pi, floor, sqrt, abs, min =
	math.sin, math.cos, math.pi, math.floor, math.sqrt, math.abs, math.min
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }

local Quilt = { EYE = 1.98 }

local function v(x: number, y: number?, z: number?): Vector3
	return V(x, y or 0, z or 0)
end

Poses.ROWS.seek = {
	hand = 0.35,
	arm = { 130, -4 },
	elbow = 12,
	leg = { 4, 5 },
	knee = 8,
	foot = 4,
	waist = -5,
	neck = -15,
	quick = 24,
	wings = Poses.ROWS.stand.wings,
	face = "calm",
	move = function(t: number, add: any)
		add("waist", 0, 0, 4 * sin(t * 4.6))
		add("neck", 2 * sin(t * 9.2), 0, 3 * sin(t * 4.6))
	end,
}
Poses.ROWS.spy = {
	hand = { 0.2, 0.2 },
	arm = { 10, 20 },
	elbow = 26,
	leg = { 8, 7 },
	knee = 14,
	foot = 8,
	waist = -8,
	neck = 6,
	quick = 26,
	wings = Poses.ROWS.stand.wings,
	face = "o",
	more = { rightshoulder = v(142, 0, 12), rightelbow = v(26) },
	move = function(t: number, add: any)
		add("waist", 0, 16 * sin(t * 7.4))
		add("neck", 0, 20 * sin(t * 7.4 + 0.5))
	end,
}

-- ─── Tools ───────────────────────────────────────────────────────────────────────────

local function colours(w: Any, c: Any): Any
	local mix, ink = w.Colour.mix, Toon.ink(c)
	return {
		mix = mix,
		ink = ink,
		teal = c.main,
		deep = mix(c.main, ink, 0.42),
		light = mix(c.main, 0xFFFFFF, 0.26),
		milk = c.second,
		cream = mix(c.second, 0xFFFFFF, 0.35),
		dim = mix(c.second, c.hair, 0.22),
		blush = mix(c.second, c.hair, 0.5),
		thread = c.accent,
		brass = c.metal,
		gold = mix(c.metal, 0xFFFFFF, 0.45),
		berry = c.hair,
		rose = c.tip,
		glow = c.glow,
	}
end

local function make(kit: Any, key: string, fn: (Any, Any) -> (), mirrored: boolean?): Any
	return Toon.thing(kit, "quilt." .. key .. (if mirrored then "m" else ""), function(w, c)
		local card = Toon.card(w, mirrored)
		fn(card, colours(w, c))
		return card.shape
	end, CARD)
end

local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function rim(card: Any, path: { number }, colour: any, wide: number, ink: number)
	card:Rim(path, wide, ink)
	card:Fill(path, colour)
end
local function hash(i: number, n: number): number
	local x = sin(i * 53.7 + n * 91.3) * 5813.7
	return x - floor(x)
end

-- A stitch with six corners: there are hundreds of them.
local function hex(ax: number, ay: number, bx: number, by: number, half: number): { number }
	local dx, dy = bx - ax, by - ay
	local far = math.max(sqrt(dx * dx + dy * dy), 1e-6)
	dx, dy = dx / far * half, dy / far * half
	return {
		ax - dx * 0.7,
		ay - dy * 0.7,
		ax + dy,
		ay - dx,
		bx + dy,
		by - dx,
		bx + dx * 0.7,
		by + dy * 0.7,
		bx - dy,
		by + dx,
		ax - dy,
		ay + dx,
	}
end
local function stitch(card: Any, k: Any, ax: number, ay: number, bx: number, by: number, half: number)
	card:Fill(hex(ax, ay, bx, by, half * 1.65), k.ink)
	card:Fill(hex(ax, ay, bx, by, half), k.thread)
end

-- Something small, moved, turned and made larger on its card.
local function pen(card: Any, x: number, y: number, s: number, turn: number?): Any
	local c, d = cos(turn or 0) * s, sin(turn or 0) * s
	local own = {}
	function own.at(u: number, w: number): Any
		return { x + u * c - w * d, y + u * d + w * c }
	end
	function own.oval(u: number, w: number, ru: number, rw: number, colour: number, tilt: number?)
		local p = own.at(u, w)
		card:Fill(oval(p[1], p[2], ru * s, rw * s, (turn or 0) + (tilt or 0)), colour)
	end
	function own.line(points: { Any }, widths: any, colour: number, steps: number?)
		local moved, wide = {}, {}
		for i, p in points do
			moved[i] = own.at(p[1], p[2])
			wide[i] = (if type(widths) == "number" then widths else widths[i]) * s
		end
		card:Fill(Brush.ribbon(moved, wide, steps or 3), colour)
	end
	return own
end

--[[
	Cloth over something: a grid of patches laid on a form. at(a, b) -> x, y with a = -1..1 from side to side and b = 0..1 from
	the hem to the top. Every patch is a small cushion: light in the middle, dark at its seams, and across the seams are stitches.
	pick(i, j) -> colour, "star" | "heart" | "dots" | nil
]]
local function cloth(
	card: Any,
	k: Any,
	at: (number, number) -> (number, number),
	cols: number,
	rows: number,
	pick: (number, number) -> (number, string?),
	o: { rim: number, stitch: number, skip: ((number) -> boolean)?, plain: boolean? }
)
	local path: { number } = {}
	local function out(a: number, b: number)
		local x, y = at(a, b)
		local n = #path
		if n == 0 or abs(path[n - 1] - x) + abs(path[n] - y) > 0.04 then
			table.insert(path, x)
			table.insert(path, y)
		end
	end
	local U, W = cols * 3, rows * 3
	for i = 0, U - 1 do
		out(-1 + 2 * i / U, 0)
	end
	for j = 0, W - 1 do
		out(1, j / W)
	end
	for i = 0, U - 1 do
		out(1 - 2 * i / U, 1)
	end
	for j = 0, W - 1 do
		out(-1, 1 - j / W)
	end
	rim(card, path, k.mix(k.teal, k.ink, 0.5), o.rim, k.ink)
	local step = card.step
	card.step = 0.0003
	local RING =
		{ { -1, -1 }, { 0, -1.02 }, { 1, -1 }, { 1.02, 0 }, { 1, 1 }, { 0, 1.02 }, { -1, 1 }, { -1.02, 0 } }
	for i = 0, cols - 1 do
		for j = 0, rows - 1 do
			local colour, motif = pick(i, j)
			local ca, cb, ha, hb = -1 + (2 * i + 1) / cols, (j + 0.5) / rows, 0.95 / cols, 0.475 / rows
			local x0, y0 = at(ca, cb)
			local points = {}
			for n, p in RING do
				local x, y = at(ca + p[1] * ha, cb + p[2] * hb)
				points[n] = { x, y, k.mix(colour, k.ink, 0.1 - 0.07 * p[2] + 0.02 * p[1]) }
			end
			local middle = k.mix(colour, 0xFFFFFF, 0.16)
			for n, p in points do
				local q = points[n % 8 + 1]
				card:Fill({ x0, y0, p[1], p[2], q[1], q[2] }, function(x: number, y: number): number
					return if x == x0 and y == y0
						then middle
						elseif x == p[1] and y == p[2] then p[3]
						else q[3]
				end)
			end
			if motif then
				local x1, y1 = at(ca + ha, cb)
				local x2, y2 = at(ca, cb + hb)
				local r = 0.56 * min(sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2), sqrt((x2 - x0) ^ 2 + (y2 - y0) ^ 2))
				if motif == "star" then
					card:Fill(Brush.star(x0, y0, r * 1.2, 0.5, 5, 0.2), k.thread)
				elseif motif == "heart" then
					card:Fill(
						soft({
							{ x0, y0 + r * 0.45 },
							{ x0 + r * 0.55, y0 + r * 0.9 },
							{ x0 + r, y0 + r * 0.3 },
							{ x0, y0 - r },
							{ x0 - r, y0 + r * 0.3 },
							{ x0 - r * 0.55, y0 + r * 0.9 },
						}, 2),
						k.berry
					)
				else
					for q = 0, 4 do
						local a = q * 1.257 + 0.4
						card:Fill(
							oval(x0 + r * 0.8 * cos(a), y0 + r * 0.8 * sin(a), r * 0.2, r * 0.2),
							k.cream
						)
					end
				end
			elseif not o.plain then
				-- The nap: strokes in threes.
				local turn = hash(i, j) * 0.6 - 0.3
				local r = 0.4 * abs(select(2, at(ca, cb + hb)) - y0)
				for q = -1, 1 do
					local x, y = x0 + q * r * 0.55 + r * (hash(j, i) - 0.5), y0 + r * 0.3 * (q % 2)
					card:Fill(
						hex(x, y, x + turn * r, y - r * 0.8, r * 0.09),
						k.mix(colour, 0xFFFFFF, if q == 0 then 0.55 else 0.42)
					)
				end
			end
		end
	end
	card:Up(0.01)
	-- Every seam is sewn across, as thick as a finger.
	local half = o.stitch
	for i = 1, cols - 1 do
		if not (o.skip and o.skip(i)) then
			for j = 0, rows - 1 do
				local a, b = -1 + 2 * i / cols, (j + 0.5) / rows
				local x, y = at(a, b)
				local x2, y2 = at(a + 0.02, b)
				local far = math.max(sqrt((x2 - x) ^ 2 + (y2 - y) ^ 2), 1e-6)
				local dx, dy = (x2 - x) / far * half * 2.4, (y2 - y) / far * half * 2.4
				stitch(card, k, x - dx, y - dy, x + dx, y + dy, half)
			end
		end
	end
	for j = 1, rows - 1 do
		for i = 0, cols - 1 do
			local a, b = -1 + (2 * i + 1) / cols, j / rows
			local x, y = at(a, b)
			local x2, y2 = at(a, b + 0.02)
			local far = math.max(sqrt((x2 - x) ^ 2 + (y2 - y) ^ 2), 1e-6)
			local dx, dy = (x2 - x) / far * half * 2.4, (y2 - y) / far * half * 2.4
			stitch(card, k, x - dx, y - dy, x + dx, y + dy, half)
		end
	end
	card.step = step
	card:Up(0.03)
end

-- Between the numbers of a table, softly.
local function along(list: { number }, s: number): number
	local n = #list - 1
	local i = math.clamp(floor(s * n), 0, n - 1)
	local t = s * n - i
	t = t * t * (3 - 2 * t) * 0.5 + t * 0.5
	return list[i + 1] + (list[i + 2] - list[i + 1]) * t
end

local function patches(
	k: Any,
	seed: number,
	share: number,
	gold: boolean?
): (number, number) -> (number, string?)
	local tones = { k.teal, k.light, k.mix(k.teal, k.deep, 0.4), k.teal, k.light }
	-- Yellow only where the stitches are far apart: on yellow nobody sees them.
	local others = { k.rose, if gold then k.thread else k.milk, k.milk, k.berry }
	local seen = { { "dots", "heart" }, { "heart", "dots" }, { "star", "heart" }, { "dots", "star" } }
	return function(i: number, j: number): (number, string?)
		if hash(i * 3 + seed, j * 5 + 1) < share then
			local n = 1 + floor(hash(i + seed, j + 7) * 4)
			local motif = if hash(i, j + seed) > 0.4 then seen[n][1 + (i + j) % 2] else nil
			return others[n], motif
		end
		return tones[1 + (i * 2 + j * 3 + seed) % 5], if hash(j + seed, i) > 0.86 then "star" else nil
	end
end

-- Her blanket: always the same one, so one knows it again when it lies on somebody else.
local function blanket(k: Any): (number, number) -> (number, string?)
	return function(i: number, j: number): (number, string?)
		local n = (i * 2 + j) % 5
		if n == 1 then
			return k.rose, nil
		elseif n == 3 then
			return k.milk, "heart"
		end
		return if n == 0 then k.light else k.teal, nil
	end
end

-- ─── Who hides ───────────────────────────────────────────────────────────────────────

local function rabbit(card: Any, k: Any, x: number, y: number, s: number, turn: number, how: string)
	local p = pen(card, x, y, s, turn)
	local R = 0.075
	-- Ears that are too long: up, over, and down again.
	for side = -1, 1, 2 do
		local lift = if how == "oh" or how == "joy" then 0.16 else 0
		local ear = {
			{ side * 0.13, 1.2 },
			{ side * 0.24, 1.6 + lift },
			{ side * 0.54, 1.72 + lift * 1.6 },
			{ side * (0.8 + lift * 0.4), 1.44 + lift * 1.8 },
			{ side * (0.86 + lift), 0.98 + lift * 2 },
		}
		p.line(ear, { 0.3, 0.38, 0.43, 0.42, 0.32 }, k.ink, 4)
		p.line(ear, { 0.15, 0.23, 0.28, 0.27, 0.17 }, k.cream, 4)
		p.line(
			{ ear[2], ear[3], ear[4], { ear[5][1], ear[5][2] + 0.1 } },
			{ 0.03, 0.14, 0.14, 0.03 },
			k.rose,
			4
		)
	end
	for side = -1, 1, 2 do
		p.oval(side * 0.22, 0.1, 0.22 + R, 0.12 + R, k.ink)
		p.oval(side * 0.22, 0.1, 0.22, 0.12, k.cream)
	end
	p.oval(0, 0.42, 0.36 + R, 0.36 + R, k.ink)
	p.oval(0, 0.42, 0.36, 0.36, k.dim)
	p.oval(-0.02, 0.45, 0.32, 0.31, k.cream)
	for i = -1, 1 do
		p.line({ { -0.05, 0.34 + i * 0.12 }, { 0.05, 0.34 + i * 0.12 } }, 0.045, k.thread, 1)
	end
	p.oval(0, 0.98, 0.52 + R, 0.43 + R, k.ink)
	p.oval(0, 0.98, 0.52, 0.43, k.dim)
	p.oval(-0.02, 1.01, 0.48, 0.38, k.cream)
	for side = -1, 1, 2 do
		p.oval(side * 0.36, 0.84, 0.11, 0.07, k.blush)
		if how == "joy" then
			p.line(
				{ { side * 0.21 - 0.11, 0.98 }, { side * 0.21, 1.1 }, { side * 0.21 + 0.11, 0.98 } },
				0.06,
				k.ink
			)
		elseif how == "oh" or (how == "peek" and side > 0) then
			local big = if how == "oh" then 1.2 else 1
			p.oval(side * 0.21, 1.04, 0.1 * big, 0.14 * big, k.ink)
			p.oval(side * 0.21 - 0.03, 1.1, 0.045 * big, 0.05 * big, 0xFFFFFF)
		end
	end
	p.oval(0, 0.88, 0.08, 0.06, k.berry)
	if how == "oh" then
		p.oval(0, 0.74, 0.05, 0.06, k.ink)
	else
		p.line(
			{ { -0.09, 0.76 }, { -0.045, 0.73 }, { 0, 0.8 }, { 0.045, 0.73 }, { 0.09, 0.76 } },
			0.035,
			k.ink,
			2
		)
	end
	-- Both paws before its eyes: who sees nobody is seen by nobody.
	for side = -1, 1, 2 do
		local up = how == "hide" or (how == "peek" and side < 0)
		local from, hand, lean = { side * 0.37, 0.56 }, { side * 0.21, 1.02 }, -side * 0.24
		if how == "joy" then
			hand, lean = { side * 0.72, 1.06 }, -side * 0.7
		elseif not up then
			hand, lean = { side * 0.3, 0.64 }, side * 0.5
		end
		p.line({ from, hand }, 0.24, k.ink, 1)
		p.oval(hand[1], hand[2], 0.175 + R * 0.8, 0.22 + R * 0.8, k.ink, lean)
		p.line({ from, hand }, 0.13, k.milk, 1)
		p.oval(hand[1], hand[2], 0.175, 0.22, k.milk, lean)
		p.oval(hand[1] - 0.015, hand[2] + 0.02, 0.13, 0.17, k.cream, lean)
		if up then
			for q = -1, 1, 2 do
				p.line({
					{ hand[1] + q * 0.055 + side * 0.03, hand[2] + 0.19 },
					{ hand[1] + q * 0.05 + side * 0.01, hand[2] + 0.09 },
				}, 0.03, k.ink, 1)
			end
		end
	end
end

function Quilt.rabbit(kit: Any, how: string): Any
	return make(kit, "rabbit." .. how, function(card, k)
		card.step = 0.006
		rabbit(card, k, 0, 0, 1, 0, how)
	end)
end

function Quilt.hides(kit: Any): Any
	local all: any = {}
	for _, how in { "hide", "peek", "oh", "joy" } do
		all[how] = Quilt.rabbit(kit, how)
	end
	return Toon.flip(kit, all)
end

-- The same one from far away: head, ears, paws.
local function tiny(card: Any, k: Any, x: number, y: number, s: number, turn: number)
	local p = pen(card, x, y, s, turn)
	local paws = k.mix(k.rose, k.milk, 0.5)
	for side = -1, 1, 2 do
		local ear =
			{ { side * 0.14, 0.2 }, { side * 0.44, 0.74 }, { side * 0.84, 0.44 }, { side * 0.86, 0.04 } }
		p.line(ear, { 0.34, 0.42, 0.42, 0.34 }, k.ink, 2)
		p.line(ear, { 0.18, 0.25, 0.25, 0.18 }, if side > 0 then k.rose else k.cream, 2)
	end
	p.oval(0, -0.5, 0.42, 0.42, k.ink)
	p.oval(0, -0.5, 0.32, 0.32, k.dim)
	p.oval(0, 0, 0.62, 0.53, k.ink)
	p.oval(0, 0, 0.52, 0.43, k.cream)
	p.oval(0, -0.14, 0.08, 0.06, k.berry)
	-- Its smile, and over the eyes two paws with toes. They must not be taken for eyes: rose, and arms on them.
	p.line({ { -0.1, -0.26 }, { 0, -0.31 }, { 0.1, -0.26 } }, 0.05, k.ink, 2)
	for side = -1, 1, 2 do
		p.line(
			{ { side * 0.44, -0.5 }, { side * 0.62, -0.22 }, { side * 0.3, 0.06 } },
			{ 0.24, 0.26, 0.3 },
			k.ink,
			2
		)
		p.oval(side * 0.2, 0.12, 0.25, 0.22, k.ink, side * 0.5)
		p.line(
			{ { side * 0.44, -0.5 }, { side * 0.62, -0.22 }, { side * 0.3, 0.06 } },
			{ 0.12, 0.14, 0.18 },
			paws,
			2
		)
		p.oval(side * 0.2, 0.12, 0.18, 0.15, paws, side * 0.5)
		for q = 0, 1 do
			p.line(
				{ { side * (0.1 + 0.12 * q), 0.3 - 0.02 * q }, { side * (0.13 + 0.12 * q), 0.17 } },
				0.045,
				k.ink,
				2
			)
		end
	end
end

function Quilt.bundle(kit: Any, mirrored: boolean?): Any
	return make(kit, "bundle", function(card, k)
		card.step = 0.004
		for _, row in
			{
				{ -1.2, 1.0, 1.0, 0.7 },
				{ 1.25, 1.05, 1.05, -0.9 },
				{ -1.15, -1.1, 1.05, 2.5 },
				{ 1.3, -0.95, 1.0, -2.4 },
				{ 0.05, 0.05, 1.2, 0.14 },
			}
		do
			tiny(card, k, row[1], row[2], row[3], row[4])
			card:Up(0.02)
		end
	end, mirrored)
end

-- ─── What sews ───────────────────────────────────────────────────────────────────────

function Quilt.stitch(kit: Any): Any
	return make(kit, "stitch", function(card, k)
		card:Fill(Brush.ribbon({ { 0, -0.17 }, { 0, -0.83 } }, { 0.36, 0.36 }, 1), k.ink)
		card:Fill(
			Brush.ribbon({ { 0, -0.17 }, { 0, -0.83 } }, { 0.24, 0.24 }, 1),
			k.mix(k.thread, k.brass, 0.6)
		)
		card:Fill(Brush.ribbon({ { -0.015, -0.16 }, { -0.015, -0.8 } }, { 0.18, 0.18 }, 1), k.thread)
		card:Fill(hex(-0.045, -0.2, -0.045, -0.44, 0.022), k.mix(k.thread, 0xFFFFFF, 0.75))
	end)
end

function Quilt.thread(kit: Any): Any
	return make(kit, "thread", function(card, k)
		card:Fill(box(-0.075, -1, 0.075, 0), k.ink)
		card:Fill(box(-0.04, -1, 0.04, 0), k.thread)
	end)
end

function Quilt.needle(kit: Any): Any
	return make(kit, "needle", function(card, k)
		card:Fill({ 0, -0.1, 0.17, 0.5, 0.2, 2.0, 0.1, 2.28, -0.1, 2.28, -0.2, 2.0, -0.17, 0.5 }, k.ink)
		card:Fill({ 0, 0.08, 0.1, 0.54, 0.12, 1.96, 0.05, 2.2, -0.05, 2.2, -0.12, 1.96, -0.1, 0.54 }, k.brass)
		card:Fill({ -0.08, 0.6, -0.02, 0.4, 0, 1.7, -0.07, 1.7 }, k.gold)
		card:Fill(oval(0, Quilt.EYE, 0.055, 0.15), k.ink)
	end)
end

-- ─── Blankets ────────────────────────────────────────────────────────────────────────

local WIDE = { 2.9, 2.15, 1.85, 1.9, 2.0, 1.92, 1.6, 1.0, 0.8, 0.45 }

function Quilt.lump(kit: Any, how: string): Any
	return make(kit, "lump." .. how, function(card, k)
		-- She has forgotten her feet.
		for side = -1, 1, 2 do
			local x = side * 0.66 + (if how == "tug" then -0.2 else 0)
			rim(card, oval(x, 0.3, 0.52, 0.44), k.rose, 0.09, k.ink)
			card:Fill(oval(x, 0.16, 0.25, 0.17), k.mix(k.rose, 0xFFFFFF, 0.4))
			for q = -1, 1, 2 do
				card:Fill(oval(x + q * 0.09, 0.16, 0.045, 0.07), k.berry)
				card:Line(
					{ { x + q * 0.3 - 0.09, 0.32 }, { x + q * 0.3, 0.27 }, { x + q * 0.3 + 0.09, 0.32 } },
					0.05,
					k.ink,
					2
				)
			end
		end
		local tug = how == "tug"
		cloth(card, k, function(a, b)
			local x = a * along(WIDE, b) + 0.1 * sin(b * 3) - 0.05
			local y = 4.7 * b ^ 0.92
				- 0.3 * a * a * b * b
				+ (1 - b) * (0.46 + 0.13 * sin(a * 11) - 0.3 * a * a)
			if tug then
				-- Somebody has got hold of the corner.
				local much = math.max(a + 0.35, 0) ^ 2 * (1 - b) ^ 1.6
				x += 1.5 * much + 0.35 * (1 - b)
				y += 0.55 * much
			end
			return x, y
		end, 4, 3, blanket(k), { rim = 0.12, stitch = 0.075 })
	end)
end

-- What one sees of a giggle: strokes on both sides, 1 from the middle.
function Quilt.shiver(kit: Any): Any
	return make(kit, "shiver", function(card, k)
		for side = -1, 1, 2 do
			for q = -1, 1 do
				local a, r = q * 0.42, 1 + 0.12 * (1 - abs(q))
				local x, y, dx, dy = side * r * cos(a), r * sin(a), side * cos(a), sin(a)
				local long = if q == 0 then 0.3 else 0.22
				card:Line({ { x, y }, { x + dx * long, y + dy * long } }, 0.16, k.ink, 2)
				card:Line({ { x, y }, { x + dx * long, y + dy * long } }, 0.09, k.thread, 2)
			end
		end
	end)
end

function Quilt.cloth(kit: Any, step: number): Any
	return make(kit, "cloth" .. step, function(card, k)
		local s = if step == 1 then 1 else -1
		cloth(card, k, function(a, b)
			return a * 2.5 + 0.34 * s * sin(b * 5 + 0.6), (b - 0.5) * 3.3 + 0.45 * s * sin(a * 3.2 + b)
		end, 4, 3, blanket(k), { rim = 0.12, stitch = 0.075 })
	end)
end

function Quilt.runner(kit: Any, tone: number): Any
	return make(kit, "runner" .. tone, function(card, k)
		local own = ({ k.teal, k.rose, k.milk })[tone]
		for side = -1, 1, 2 do
			local ear = {
				{ side * 0.24, 0.8 },
				{ side * 0.34, 1.36 },
				{ side * 0.72, 1.5 },
				{ side * 0.98, 1.16 },
			}
			card:Fill(Brush.ribbon(ear, { 0.5, 0.56, 0.54, 0.42 }, 3), k.ink)
			card:Fill(Brush.ribbon(ear, { 0.3, 0.36, 0.34, 0.22 }, 3), k.mix(own, k.ink, 0.12))
		end
		cloth(
			card,
			k,
			function(a, b)
				return a * along({ 1.45, 1.12, 1.0, 0.82, 0.42 }, b),
					1.2 * b ^ 0.85 - 0.16 * a * a * b + (1 - b) * 0.05 * sin(a * 7)
			end,
			4,
			2,
			function(i, j)
				return if (i + j + tone) % 3 == 0
					then (if tone == 3 then k.rose else k.milk)
					elseif (i + j) % 2 == 0 then own
					else k.mix(own, 0xFFFFFF, 0.22)
			end,
			{ rim = 0.1, stitch = 0.045 }
		)
	end)
end

local HILL = { 7.5, 6.9, 6.6, 6.2, 5.6, 4.6, 2.7 }

function Quilt.hill(kit: Any): Any
	return make(kit, "hill", function(card, k)
		cloth(
			card,
			k,
			function(a, b)
				return a * along(HILL, b), 9.5 * b ^ 0.9 - 0.75 * a * a * b * b + 0.12 * (1 - b) * sin(a * 9)
			end,
			6,
			4,
			patches(k, 11, 0.3),
			{
				rim = 0.22,
				stitch = 0.13,
				skip = function(i)
					return i == 3
				end,
			}
		)
		-- The zip, from the top to the bottom.
		card:Fill(box(-0.42, 0.9, 0.42, 9.5), k.ink)
		card:Fill(box(-0.32, 1.0, 0.32, 9.5), k.deep)
		card.step = 0.0004
		for i = 0, 25 do
			local y, side = 1.12 + i * 0.325, if i % 2 == 0 then 1 else -1
			card:Fill(
				box(side * 0.07 - 0.17, y, side * 0.07 + 0.17, y + 0.2),
				if i % 2 == 0 then k.brass else k.gold
			)
		end
		card.step = nil
		card:Up(0.02)
	end)
end

function Quilt.ear(kit: Any, mirrored: boolean?): Any
	return make(kit, "ear", function(card, k)
		local ear = { { 0, -0.6 }, { 0.3, 2.6 }, { 1.7, 4.7 }, { 3.7, 4.5 }, { 4.7, 2.7 } }
		card:Fill(Brush.ribbon(ear, { 1.9, 2.4, 2.6, 2.5, 1.7 }, 6), k.ink)
		card:Fill(Brush.ribbon(ear, { 1.5, 2.0, 2.2, 2.1, 1.3 }, 6), k.teal)
		local inner = { { 0.35, 1.6 }, { 0.75, 2.9 }, { 1.95, 4.35 }, { 3.5, 4.15 }, { 4.4, 2.9 } }
		card:Fill(Brush.ribbon(inner, { 0.2, 1.0, 1.2, 1.1, 0.4 }, 5), k.rose)
		card.step = 0.0004
		local line = Brush.smooth({ { -0.5, 0.2 }, { -0.42, 2.7 }, { 1.1, 5.35 }, { 3.9, 5.2 } }, false, 4)
		for i = 1, #line - 3, 2 do
			local x, y = line[i], line[i + 1]
			local dx, dy = line[i + 2] - x, line[i + 3] - y
			stitch(card, k, x + dx * 0.2, y + dy * 0.2, x + dx * 0.7, y + dy * 0.7, 0.09)
		end
	end, mirrored)
end

local DOWN, OPEN = 8, 2.6
local function edge(s: number): number -- half the opening, s = 0 at its upper end, 1 where the slider is
	return OPEN * (1 - s) ^ 0.66
end

function Quilt.gap(kit: Any): Any
	return make(kit, "gap", function(card, k)
		local function wedge(more: number, less: number?): { number }
			local path = {}
			for i = 0, 10 do
				table.insert(path, edge(i / 10) * (less or 1) + more)
				table.insert(path, -DOWN * i / 10 * (if less then 0.4 + 0.6 * less else 1))
			end
			for i = 10, 0, -1 do
				table.insert(path, -edge(i / 10) * (less or 1) - more)
				table.insert(path, -DOWN * i / 10 * (if less then 0.4 + 0.6 * less else 1))
			end
			return path
		end
		card:Fill(wedge(0.62), k.ink)
		card:Fill(wedge(0.5), k.deep)
		card.step = 0.0004
		for side = -1, 1, 2 do
			for i = 1, 19 do
				local s = i / 20
				local x, y = side * (edge(s) + 0.12), -DOWN * s
				card:Fill(box(x - 0.2, y - 0.09, x + 0.2, y + 0.12), if i % 2 == 0 then k.brass else k.gold)
			end
		end
		card.step = nil
		card:Up(0.01)
		card:Fill(wedge(0.02), k.blush)
		card:Fill(wedge(0, 0.86), k.milk)
		card:Fill(wedge(0, 0.66), k.mix(k.glow, 0xFFFFFF, 0.3))
		card:Fill(wedge(0, 0.4), 0xFFFFFF)
		-- Stuffing: there was more in it than fits.
		card:Up(0.02)
		for layer = 1, 3 do
			for i = -4, 4 do
				local x, y = i * 0.72, 0.12 + 0.34 * cos(i * 0.36) + 0.2 * (i % 2)
				local r = 0.62 + 0.1 * (i % 3)
				if layer == 1 then
					card:Fill(oval(x, y, r + 0.14, r + 0.14), k.ink)
				elseif layer == 2 then
					card:Fill(oval(x, y, r, r), k.dim)
				else
					card:Fill(oval(x - 0.06, y + 0.09, r * 0.84, r * 0.82), k.cream)
				end
			end
		end
	end)
end

function Quilt.slider(kit: Any): Any
	return make(kit, "slider", function(card, k)
		local body = soft({ { -0.5, 0.5 }, { 0.5, 0.5 }, { 0.36, -0.36 }, { 0, -0.5 }, { -0.36, -0.36 } }, 3)
		rim(card, body, k.brass, 0.1, k.ink)
		card:Fill(soft({ { -0.38, 0.4 }, { 0.1, 0.4 }, { -0.1, -0.2 }, { -0.26, -0.2 } }, 3), k.gold)
		card:Line({ { 0, 0 }, { 0.05, -0.6 } }, 0.3, k.ink, 1)
		card:Line({ { 0, 0 }, { 0.05, -0.6 } }, 0.16, k.gold, 1)
		rim(
			card,
			soft({ { -0.2, -0.6 }, { 0.26, -0.6 }, { 0.34, -1.5 }, { 0.05, -1.7 }, { -0.26, -1.5 } }, 3),
			k.berry,
			0.1,
			k.ink
		)
		card:Fill(oval(-0.02, -1.0, 0.07, 0.24), k.rose)
	end)
end

function Quilt.shine(kit: Any): Any
	local thing = make(kit, "shine", function(card, k)
		card.step = 0.002
		for i = 0, 12 do
			local a = (i + 0.5) / 13 * 2 * pi
			local half = if i % 2 == 0 then 0.15 else 0.09
			local far = if i % 2 == 0 then 1 else 0.8
			card:Fill(
				{ 0, 0, far * cos(a - half), far * sin(a - half), far * cos(a + half), far * sin(a + half) },
				k.glow
			)
		end
	end)
	thing.part.Transparency = 0.35
	return thing
end

function Quilt.cotton(kit: Any): Any
	return make(kit, "cotton", function(card, k)
		local ones = {
			{ 0, 0, 0.6 },
			{ -0.56, 0.06, 0.4 },
			{ 0.54, 0.12, 0.42 },
			{ -0.16, 0.5, 0.42 },
			{ 0.34, 0.5, 0.34 },
			{ -0.28, -0.42, 0.4 },
			{ 0.32, -0.38, 0.4 },
		}
		for _, p in ones do
			card:Fill(oval(p[1], p[2], p[3] + 0.09, p[3] + 0.09), k.ink)
		end
		for _, p in ones do
			card:Fill(oval(p[1], p[2], p[3], p[3]), k.dim)
		end
		for _, p in ones do
			card:Fill(oval(p[1] - 0.05, p[2] + 0.07, p[3] * 0.8, p[3] * 0.76), k.cream)
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

local CELL, MANY, HIGH = 3.0, 14, 0.62

function Quilt.field(kit: Any): Any
	return Toon.thing(kit, "quilt.field", function(w, c)
		local k = colours(w, c)
		local shape = w.Shape.new()
		local owner = shape:Part("ball")
		local pick = patches(k, 5, 0.34, true)
		local function face(a: Vector3, b: Vector3, d: Vector3, one: number, two: number, three: number)
			if (b - a):Cross(d - a).Y < 0 then
				b, d, two, three = d, b, three, two
			end
			local n = #shape.c
			shape:Triangle(
				shape:Vertex(a.X, a.Y, a.Z),
				shape:Vertex(b.X, b.Y, b.Z),
				shape:Vertex(d.X, d.Y, d.Z),
				one,
				-1,
				owner
			)
			shape.c[n + 1], shape.c[n + 2], shape.c[n + 3] = one, two, three
		end
		local reach = CELL * MANY / 2
		local RING = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 } }
		for i = 0, MANY - 1 do
			for j = 0, MANY - 1 do
				local x, z = -reach + (i + 0.5) * CELL, -reach + (j + 0.5) * CELL
				local away = sqrt(x * x + z * z)
				if away < reach + 1 then
					local colour = pick(i, j)
					local fade = math.clamp((away - 9) / 14, 0, 0.6)
					colour = k.mix(colour, k.deep, fade)
					local low, high = k.mix(colour, k.ink, 0.42), k.mix(colour, 0xFFFFFF, 0.14 * (1 - fade))
					local flat = k.mix(colour, k.ink, 0.08)
					local top = V(x, HIGH * (0.8 + 0.4 * hash(i, j)), z)
					for n, p in RING do
						local q = RING[n % 8 + 1]
						local a = V(x + p[1] * CELL / 2, 0.02, z + p[2] * CELL / 2)
						local b = V(x + q[1] * CELL / 2, 0.02, z + q[2] * CELL / 2)
						local a2, b2 = a:Lerp(top, 0.42), b:Lerp(top, 0.42)
						a2, b2 = V(a2.X, top.Y * 0.82, a2.Z), V(b2.X, top.Y * 0.82, b2.Z)
						face(a, b, b2, low, low, flat)
						face(a, b2, a2, low, flat, flat)
						face(a2, b2, top, flat, flat, high)
					end
				end
			end
		end
		-- Stitches across the seams, where one sees them.
		local function bar(x: number, z: number, dx: number, dz: number)
			for layer = 1, 2 do
				local wide, long = if layer == 1 then 0.17 else 0.1, if layer == 1 then 0.52 else 0.44
				local up = 0.16 + layer * 0.02
				local tone = if layer == 1 then k.ink else k.thread
				local sx, sz = dz * wide, dx * wide
				local a, b =
					V(x - dx * long - sx, up, z - dz * long - sz),
					V(x + dx * long - sx, up, z + dz * long - sz)
				local d, e =
					V(x + dx * long + sx, up, z + dz * long + sz),
					V(x - dx * long + sx, up, z - dz * long + sz)
				face(a, b, d, tone, tone, tone)
				face(a, d, e, tone, tone, tone)
			end
		end
		for i = -4, 4 do
			for j = -5, 4 do
				for q = 0, 1 do
					local s, r = i * CELL, (j + 0.3 + 0.4 * q) * CELL
					bar(s, r, 1, 0)
					bar(r, s, 0, 1)
				end
			end
		end
		return shape
	end, Room.PLAIN)
end

function Quilt.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "quilt.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 46, sides = 40 })
		local low, high
		if kind == 1 then
			low, high = mix(k.teal, k.ink, 0.36), mix(k.teal, k.ink, 0.82)
		else
			low, high = mix(k.milk, k.glow, 0.5), mix(k.rose, k.milk, 0.1)
		end
		local rows: { any } = { { -20, low } }
		for up = 0, 66, 6 do
			table.insert(rows, { up, mix(low, high, min(up / 54, 1)) })
		end
		table.insert(rows, { 90, high })
		room:Wall(rows)
		if kind == 1 then
			-- Behind shut eyes: it is dark in there, only a few stitches shine.
			local lit = mix(k.teal, k.ink, 0.12)
			for i = 1, 34 do
				local turn, up = 92 + 176 * hash(i, 1), 6 + 46 * hash(i, 2)
				local a, r = pi * hash(i, 3), 0.5 + 0.4 * hash(i, 4)
				room:Draw(hex(-r * cos(a), -r * sin(a), r * cos(a), r * sin(a), 0.16), turn, up, lit, 0.3)
			end
			-- Hills, and on the hills is nobody. Certainly not.
			for i = 0, 12 do
				local turn, r = 88 + i * 15.4, 6 + 3 * hash(i, 6)
				local tone = mix(k.teal, k.ink, 0.5 + 0.1 * (i % 2))
				if i % 3 == 1 then
					for side = -1, 1, 2 do
						room:Draw(
							Brush.ribbon({
								{ side * 0.6, r * 0.5 },
								{ side * 0.9, r * 0.5 + 3 },
								{ side * 2.6, r * 0.5 + 3 },
							}, { 1, 1.4, 1 }, 3),
							turn,
							0,
							tone,
							0.5 + 0.1 * (i % 2)
						)
					end
				end
				room:Draw(oval(0, -r * 0.4, r, r), turn, 0, tone, 0.6 + 0.1 * (i % 2))
			end
			-- The lamp of the nursery has been left on for her.
			local dark = mix(k.teal, k.ink, 0.56)
			room:Floor({
				{ 0, mix(k.glow, k.teal, 0.1) },
				{ 4.4, mix(k.glow, k.teal, 0.35) },
				{ 5.4, mix(k.teal, k.ink, 0.2) },
				{ 16, dark },
				{ 46.4, dark },
			})
		else
			for i = 0, 16 do
				local a = -0.24 + i * 0.226
				room:Beam(
					{ 180 + 6 * cos(a), 14 + 6 * sin(a) },
					{ 180 + 84 * cos(a), min(14 + 66 * sin(a), 82) },
					1,
					12,
					k.cream,
					mix(k.rose, k.milk, 0.42),
					0.2
				)
			end
			for i = 0, 12 do
				local turn, r = 88 + i * 15.4, 6 + 3 * hash(i, 6)
				local tone = if i % 2 == 0 then mix(k.teal, k.milk, 0.42) else mix(k.teal, k.milk, 0.26)
				if i % 3 == 1 then
					for side = -1, 1, 2 do
						room:Draw(
							Brush.ribbon({
								{ side * 0.6, r * 0.5 },
								{ side * 0.9, r * 0.5 + 3 },
								{ side * 2.6, r * 0.5 + 3 },
							}, { 1, 1.4, 1 }, 3),
							turn,
							0,
							tone,
							0.5 + 0.1 * (i % 2)
						)
					end
				end
				room:Draw(oval(0, -r * 0.4, r, r), turn, 0, tone, 0.6 + 0.1 * (i % 2))
			end
			room:Floor({ { 0, k.teal }, { 14, mix(k.teal, k.ink, 0.1) }, { 46.4, mix(k.teal, k.milk, 0.3) } })
		end
		return room.shape
	end, Room.PLAIN)
end

-- ─── Before the picture ──────────────────────────────────────────────────────────────

function Quilt.paw(kit: Any, side: number): Any
	return make(kit, "paw" .. side, function(card, k)
		-- A mitten of plush from this side of the picture, a little over its middle.
		local function p(x: number, y: number): Any
			return { side * x, y }
		end
		local paw = soft({
			p(2.7, 1.5),
			p(0.9, 1.34),
			p(0.0, 1.16),
			p(-0.26, 0.82),
			p(-0.2, 0.42),
			p(-0.3, 0.1),
			p(-0.22, -0.3),
			p(-0.3, -0.7),
			p(-0.1, -1.14),
			p(0.8, -1.4),
			p(2.7, -1.6),
		}, 5)
		card:Rim(paw, 0.045, k.ink)
		card:Fill(paw, k.dim)
		card:Fill(
			soft({
				p(2.7, 1.4),
				p(0.95, 1.24),
				p(0.1, 1.06),
				p(-0.13, 0.78),
				p(-0.07, 0.42),
				p(-0.17, 0.1),
				p(-0.09, -0.3),
				p(-0.17, -0.66),
				p(0.02, -1.0),
				p(0.9, -1.24),
				p(2.7, -1.36),
			}, 5),
			k.milk
		)
		for _, y in { 0.45, -0.28 } do
			card:Line({ p(-0.19, y), p(0.16, y + 0.02), p(0.46, y - 0.04) }, { 0.03, 0.045, 0.02 }, k.ink, 3)
		end
		for i = 0, 11 do
			local x, y = 0.5 + 1.35 * hash(i, 1), -0.95 + 1.9 * hash(i, 2)
			for q = -1, 1 do
				card:Fill(
					hex(
						side * (x + q * 0.05),
						y + 0.02 * (q % 2),
						side * (x + q * 0.05 + 0.02),
						y - 0.09,
						0.008
					),
					k.dim
				)
			end
		end
		for i = 0, 5 do
			local y = -0.95 + i * 0.38
			stitch(card, k, side * 1.38, y + 0.03, side * 1.62, y - 0.03, 0.035)
		end
	end)
end

return Quilt
