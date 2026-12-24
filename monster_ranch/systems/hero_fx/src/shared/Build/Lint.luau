--!native
--[[
	Lint: what the effects of Tumble Dry Low are made of (set `tumbledry`, design/hero/lands/fluff.md). Loose wool, warm: every form
	is a heap of round puffs, the line is plum and only around the whole, tufts stand off all around it. And static: blue, thin,
	where two things touch that should not.

		Lint.ball(kit, i, "calm"|"end"|"shut") -> thing     somebody of lint, about 1 to the edge, 4 colours; "end": all of it stands on end
		Lint.clump(kit, "calm"|"shut") -> thing     four of them who have become one, 1.7 to the edge
		Lint.zap(kit) -> thing             a spark, from the origin 1 down (Toon.along)
		Lint.bolt(kit) -> thing            a large one, 1 high, its foot at the origin
		Lint.steam(kit) -> thing           a warm cloud, 1 to its edge
		Lint.ring(kit) -> thing            the round door of a dryer without its glass, 1 to its edge, dark inside
		Lint.wash(kit) -> thing            what goes round in it, 0.74 to its edge: she is in there too
		Lint.glass(kit) -> thing           its door; the hinge is at the origin, the middle 1 to the right
		Lint.sock(kit, i, mirrored?) -> thing     one of 4 odd ones, hangs from the origin 1.5 down
		Lint.flock(kit, i) -> thing        five that fly, far away, 2 to each side
		Lint.heap(kit) -> thing            a heap of warm washing, 2.4 to each side, 1.5 high
		Lint.rug(kit) -> thing             flat on the ground, 1 to its edge
		Lint.fuzz(kit, 1..3) -> thing      behind her: how far all of her stands on end, 1 to its edge
		Lint.line(kit) -> thing            a washing line, 11 to each side, its middle at the origin (the ends 1 higher), with pegs
		Lint.PEGS                          where on it something hangs { right, up }
		Lint.wool(kit, mirrored?) -> thing      before the picture: half of what closes it, its edge at the origin, all of the right side
		Lint.room(kit, 1 before the storm|2 warm) -> thing

	Pose: "shuffle" her feet rub over the rug, her fists are by her sides.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses: any = require(ReplicatedStorage.Packages.Wear.Poses)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor = math.sin, math.cos, math.pi, math.floor
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }

local Lint = {
	PEGS = {
		{ -9.4, 0.73 },
		{ -6.9, 0.39 },
		{ -4.4, 0.16 },
		{ 4.4, 0.16 },
		{ 6.9, 0.39 },
		{ 9.4, 0.73 },
	},
}

Poses.ROWS.shuffle = {
	hand = 1,
	arm = { -8, 30 },
	elbow = 54,
	leg = { 6, 7 },
	knee = 14,
	foot = 2,
	waist = 10,
	neck = -6,
	quick = 18,
	wings = Poses.ROWS.stand.wings,
	face = "smug",
	move = function(t: number, add: any)
		add("lefthip", 24 * sin(t * 19))
		add("righthip", -24 * sin(t * 19))
		add("waist", 0, 9 * sin(t * 19))
	end,
}

-- ─── Tools ───────────────────────────────────────────────────────────────────────────

local function colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local plum = mix(Toon.ink(c), 0x5A2F78, 0.45)
	return {
		mix = mix,
		plum = plum,
		wool = c.main,
		lilac = c.second,
		apricot = c.accent,
		chrome = c.metal,
		glow = c.glow,
		peach = c.hair,
		tip = c.tip,
		skin = c.skin or 0xF7CDB2,
		tones = { c.accent, c.second, c.main, mix(c.glow, c.main, 0.4) },
	}
end

local function make(kit: Any, key: string, fn: (Any, Any) -> (), mirrored: boolean?): Any
	return Toon.thing(kit, "lint." .. key .. (if mirrored then "m" else ""), function(w, c)
		local card = Toon.card(w, mirrored)
		card.step = 0.006
		fn(card, colours(w, c))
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

-- Wool: puffs { x, y, r, colour? }; the first lie behind. thick = the line around all of them; stands = how long the tufts are,
-- in the size of their puff; many = tufts on each.
local function wool(
	card: Any,
	k: Any,
	puffs: { Any },
	colour: number,
	thick: number,
	stands: number?,
	many: number?
)
	local long, n = stands or 0.24, many or 9
	local function free(x: number, y: number, own: number): boolean
		for i, p in puffs do
			if i ~= own and (x - p[1]) ^ 2 + (y - p[2]) ^ 2 < (p[3] * 0.98) ^ 2 then
				return false
			end
		end
		return true
	end
	local tufts = {}
	for i, p in puffs do
		for q = 0, n - 1 do
			local a = (q + 0.7 * hash(i * 7 + q, 3)) / n * 2 * pi
			local x, y, r = p[1], p[2], p[3]
			if free(x + r * cos(a), y + r * sin(a), i) then
				local reach = r * (1 + long * (0.6 + 0.8 * hash(i + q * 5, 8)))
				local lean, wide = 0.12 * (hash(q, i) - 0.5) * 2, 0.62 / math.sqrt(n)
				table.insert(tufts, { x, y, r, a, reach, lean, wide, p[4] or colour })
			end
		end
	end
	local function tuft(t: { number }, more: number, tone: number)
		local x, y, r, a, reach, lean, wide = t[1], t[2], t[3], t[4], t[5], t[6], t[7]
		local side = more / r
		card:Fill({
			x + r * 0.9 * cos(a - wide - side),
			y + r * 0.9 * sin(a - wide - side),
			x + (reach + more * 1.5) * cos(a + lean),
			y + (reach + more * 1.5) * sin(a + lean),
			x + r * 0.9 * cos(a + wide + side),
			y + r * 0.9 * sin(a + wide + side),
		}, tone)
	end
	for _, p in puffs do
		card:Fill(oval(p[1], p[2], p[3] + thick, p[3] + thick), k.plum)
	end
	for _, t in tufts do
		tuft(t, thick, k.plum)
	end
	for _, t in tufts do
		tuft(t, 0, t[8])
	end
	for _, p in puffs do
		local x, y, r, own = p[1], p[2], p[3], p[4] or colour
		-- (only its lower edge is seen: that is where the shade is)
		card:Fill(oval(x, y, r, r), k.mix(own, k.mix(k.lilac, k.plum, 0.4), 0.5))
		card:Fill(oval(x - r * 0.05, y + r * 0.11, r * 0.88, r * 0.88), own)
		card:Fill(oval(x - r * 0.24, y + r * 0.36, r * 0.4, r * 0.32, 0.5), k.mix(own, 0xFFFFFF, 0.55))
	end
end

local function eyes(card: Any, k: Any, x: number, y: number, s: number, how: string, look: number?)
	for side = -1, 1, 2 do
		local u = x + side * 0.3 * s
		if how == "shut" then
			card:Line(
				{ { u - 0.15 * s, y + 0.05 * s }, { u, y - 0.06 * s }, { u + 0.15 * s, y + 0.05 * s } },
				0.09 * s,
				k.plum,
				3
			)
		elseif how == "end" then
			card:Fill(oval(u, y, 0.23 * s, 0.27 * s), k.plum)
			card:Fill(oval(u, y, 0.17 * s, 0.21 * s), 0xFFFFFF)
			card:Fill(oval(u + 0.02 * s, y, 0.06 * s, 0.07 * s), k.plum)
		else
			card:Fill(oval(u, y, 0.13 * s, 0.17 * s), k.plum)
			card:Fill(
				oval(u - 0.04 * s + 0.05 * s * (look or 0), y + 0.06 * s, 0.055 * s, 0.06 * s),
				0xFFFFFF
			)
		end
	end
end

local function star(x: number, y: number, r: number, thin: number, points: number, turn: number?): { number }
	local path = {}
	for i = 0, points * 2 - 1 do
		local a = i / points * pi + pi / 2 + (turn or 0)
		local much = r * (if i % 2 == 0 then 1 - 0.24 * hash(i, 6) else thin)
		table.insert(path, x + much * cos(a))
		table.insert(path, y + much * sin(a))
	end
	return path
end

-- ─── Who lives under every bed ───────────────────────────────────────────────────────

function Lint.ball(kit: Any, i: number, how: string): Any
	return make(kit, "ball" .. i .. how, function(card, k)
		local own = k.tones[i]
		if how == "end" then
			-- Every hair for itself.
			card:Fill(star(0, 0, 1.6, 0.5, 15, i), k.plum)
			card:Fill(star(0, 0, 1.42, 0.5, 15, i), own)
			wool(card, k, { { 0, 0, 0.72 } }, own, 0, 0, 1)
			eyes(card, k, 0, 0.06, 1.05, "end")
			card:Fill(oval(0, -0.34, 0.1, 0.13), k.plum)
			return
		end
		wool(card, k, {
			{ 0.46, -0.3, 0.5 },
			{ -0.5, -0.26, 0.48 },
			{ -0.36, 0.42, 0.46 },
			{ 0.42, 0.4, 0.5 },
			{ 0, 0, 0.72 },
		}, own, 0.09, 0.34, 9)
		eyes(card, k, 0, 0.04, 0.95, how, if i % 2 == 0 then 1 else 0)
		card:Line({ { -0.1, -0.24 }, { 0, -0.31 }, { 0.1, -0.24 } }, 0.07, k.plum, 3)
	end)
end

function Lint.clump(kit: Any, how: string): Any
	return make(kit, "clump" .. how, function(card, k)
		local t = k.tones
		wool(card, k, {
			{ 1.0, 0.7, 0.62, t[1] },
			{ -0.9, 0.86, 0.6, t[4] },
			{ 1.16, -0.4, 0.64, t[2] },
			{ -1.18, -0.3, 0.66, t[3] },
			{ 0.1, 1.14, 0.62, t[2] },
			{ 0, -0.98, 0.7, t[4] },
			{ 0.62, 0.36, 0.76, t[1] },
			{ -0.6, 0.4, 0.76, t[4] },
			{ 0.56, -0.5, 0.78, t[2] },
			{ -0.58, -0.46, 0.78, t[3] },
		}, t[3], 0.12, 0.3, 9)
		eyes(card, k, 0.66, 0.5, 0.8, how)
		eyes(card, k, -0.62, 0.52, 0.8, how, 1)
		eyes(card, k, 0.6, -0.46, 0.8, how, 1)
		eyes(card, k, -0.6, -0.42, 0.8, how)
	end)
end

-- ─── Static ──────────────────────────────────────────────────────────────────────────

local function zigzag(card: Any, k: Any, points: { Any }, wide: number)
	for layer = 1, 3 do
		local much = wide * ({ 1, 0.6, 0.24 })[layer]
		local widths = {}
		for i = 1, #points do
			widths[i] = much * (if i == 1 or i == #points then 0.4 else 1)
		end
		card:Line(points, widths, if layer == 1 then k.plum elseif layer == 2 then k.glow else 0xFFFFFF, 1)
	end
end

function Lint.zap(kit: Any): Any
	return make(kit, "zap", function(card, k)
		zigzag(card, k, {
			{ 0, 0 },
			{ 0.2, -0.18 },
			{ -0.12, -0.3 },
			{ 0.16, -0.52 },
			{ -0.18, -0.64 },
			{ 0.08, -0.84 },
			{ 0, -1 },
		}, 0.2)
	end)
end

function Lint.bolt(kit: Any): Any
	return make(kit, "bolt", function(card, k)
		zigzag(card, k, {
			{ 0, 0 },
			{ 0.05, 0.16 },
			{ -0.045, 0.26 },
			{ 0.04, 0.45 },
			{ -0.055, 0.55 },
			{ 0.03, 0.76 },
			{ -0.03, 0.84 },
			{ 0.02, 1 },
		}, 0.075)
	end)
end

function Lint.steam(kit: Any): Any
	return make(kit, "steam", function(card, k)
		for _, p in
			{
				{ 0.5, -0.1, 0.42 },
				{ -0.5, -0.14, 0.44 },
				{ 0.24, 0.36, 0.42 },
				{ -0.26, 0.32, 0.46 },
				{ 0, -0.1, 0.6 },
			}
		do
			card:Fill(oval(p[1], p[2], p[3], p[3]), k.mix(0xFFFFFF, k.lilac, 0.28))
			card:Fill(oval(p[1] - 0.03, p[2] + 0.06, p[3] * 0.86, p[3] * 0.86), 0xFFFFFF)
		end
	end)
end

-- ─── Socks ───────────────────────────────────────────────────────────────────────────

local SOCK = {
	{ -0.26, -0.1 },
	{ 0.26, -0.1 },
	{ 0.25, -0.6 },
	{ 0.36, -0.92 },
	{ 0.76, -1.06 },
	{ 0.92, -1.3 },
	{ 0.7, -1.5 },
	{ 0.1, -1.44 },
	{ -0.26, -1.16 },
	{ -0.28, -0.6 },
}

local function sock(
	card: Any,
	k: Any,
	i: number,
	x: number,
	y: number,
	s: number,
	turn: number,
	plain: boolean?
)
	local c, e = cos(turn), sin(turn)
	local function set(path: { number }): { number }
		local out = {}
		for q = 1, #path, 2 do
			local u, v = path[q] * s, path[q + 1] * s
			out[q], out[q + 1] = x + u * c - v * e, y + u * e + v * c
		end
		return out
	end
	local own, other = k.tones[i], k.tones[i % 4 + 1]
	local path = set(soft(SOCK, 3))
	card:Rim(path, 0.075 * s ^ 0.5, k.plum)
	card:Fill(path, k.mix(own, k.plum, 0.24))
	card:Fill(Toon.grow(path, -0.05 * s), own)
	if not plain then
		if i % 2 == 1 then
			for q = 0, 2 do
				local v = -0.38 - q * 0.26
				card:Fill(set({ -0.25, v, 0.24, v, 0.25, v - 0.13, -0.25, v - 0.13 }), other)
			end
		else
			for q, p in { { 0, -0.46 }, { 0.1, -0.86 }, { -0.12, -1.12 }, { 0.36, -1.26 } } do
				card:Fill(set(oval(p[1], p[2], 0.09 + 0.01 * (q % 2), 0.09)), other)
			end
		end
	end
	card:Fill(set(oval(0.74, -1.28, 0.15, 0.17)), other)
	-- Its cuff is wool.
	local cuff = {}
	for q = -1, 1 do
		local u, v = q * 0.2 * s, -0.08 * s
		table.insert(cuff, { x + u * c - v * e, y + u * e + v * c, 0.18 * s })
	end
	wool(card, k, cuff, k.mix(other, 0xFFFFFF, 0.35), 0.05 * s, 0.25, if plain then 5 else 7)
end

function Lint.sock(kit: Any, i: number, mirrored: boolean?): Any
	return make(kit, "sock" .. i, function(card, k)
		sock(card, k, i, 0, 0, 1, 0)
	end, mirrored)
end

function Lint.flock(kit: Any, i: number): Any
	return make(kit, "flock" .. i, function(card, k)
		for q = 0, 4 do
			local x, y = -1.6 + q * 0.8, 0.9 * (hash(q, i) - 0.3)
			sock(card, k, (q + i) % 4 + 1, x, y, 0.62, 2.4 * (hash(q, i + 4) - 0.5) + 1.2, true)
		end
	end)
end

function Lint.heap(kit: Any): Any
	return make(kit, "heap", function(card, k)
		local t = k.tones
		wool(card, k, {
			{ 0, 0.9, 0.6, t[2] },
			{ -0.9, 0.66, 0.62, t[1] },
			{ 0.9, 0.62, 0.62, t[4] },
			{ -1.7, 0.42, 0.5, t[4] },
			{ 1.72, 0.4, 0.5, t[1] },
			{ 0.3, 0.46, 0.66, t[3] },
			{ -0.6, 0.36, 0.56, t[2] },
		}, t[3], 0.1, 0.16, 8)
		sock(card, k, 1, -1.3, 1.1, 0.7, 1.1)
		sock(card, k, 4, 1.0, 1.3, 0.7, -0.9)
		sock(card, k, 2, 1.9, 0.8, 0.62, 0.7)
	end)
end

-- ─── The dryer ───────────────────────────────────────────────────────────────────────

function Lint.ring(kit: Any): Any
	return make(kit, "ring", function(card, k)
		card:Fill(oval(0, 0, 1.05, 1.05), k.plum)
		card:Fill(oval(0, 0, 1, 1), k.mix(k.chrome, k.plum, 0.25))
		card:Fill(oval(-0.012, 0.02, 0.96, 0.96), k.chrome)
		card:Ring(oval(0, 0, 0.9, 0.9), 0.045, 0xFFFFFF)
		for i = 0, 7 do
			local a = i / 8 * 2 * pi + 0.2
			card:Fill(oval(0.87 * cos(a), 0.87 * sin(a), 0.045, 0.045), k.plum)
		end
		card:Fill(oval(0, 0, 0.79, 0.79), k.plum)
		card:Fill(oval(0, 0, 0.75, 0.75), k.mix(k.plum, k.lilac, 0.18))
	end)
end

function Lint.wash(kit: Any): Any
	return make(kit, "wash", function(card, k)
		for i = 0, 4 do
			local a = i * 1.05 + 0.9
			sock(card, k, i % 4 + 1, 0.5 * cos(a), 0.5 * sin(a), 0.3, a + 0.6, true)
		end
		-- And she, with her eyes screwed up.
		wool(
			card,
			k,
			{ { 0.12, -0.24, 0.17 }, { 0.42, -0.22, 0.16 }, { 0.27, -0.28, 0.2 } },
			k.wool,
			0.02,
			0.2,
			6
		)
		card:Fill(oval(0.27, -0.46, 0.2, 0.18), k.plum)
		card:Fill(oval(0.27, -0.46, 0.175, 0.155), k.skin)
		wool(
			card,
			k,
			{ { 0.2, -0.62, 0.09 }, { 0.34, -0.61, 0.09 }, { 0.27, -0.66, 0.09 } },
			k.peach,
			0.02,
			0.3,
			6
		)
		eyes(card, k, 0.27, -0.44, 0.26, "shut")
		card:Fill(oval(0.27, -0.53, 0.03, 0.035), k.plum)
	end)
end

function Lint.glass(kit: Any): Any
	return make(kit, "glass", function(card, k)
		local pale = k.mix(k.glow, 0xFFFFFF, 0.45)
		card:Ring(oval(1, 0, 0.82, 0.82), 0.13, k.plum)
		card:Ring(oval(1, 0, 0.82, 0.82), 0.075, k.chrome)
		-- (only what shines on it: one looks through)
		card:Line({ { 0.5, 0.2 }, { 0.62, 0.46 }, { 0.88, 0.62 } }, { 0.03, 0.12, 0.03 }, pale, 5)
		card:Line({ { 0.44, -0.02 }, { 0.45, 0.06 } }, 0.09, pale, 2)
		card:Fill(oval(1.84, 0, 0.1, 0.24), k.plum)
		card:Fill(oval(1.84, 0.01, 0.06, 0.19), k.apricot)
	end)
end

-- ─── Where she stands on end ─────────────────────────────────────────────────────────

function Lint.rug(kit: Any): Any
	return Toon.thing(kit, "lint.rug", function(w, c)
		local card = Toon.card(w)
		local k = colours(w, c)
		local fringe = {}
		for i = 0, 55 do
			local a, r = i / 56 * 2 * pi, if i % 2 == 0 then 1 else 0.93
			table.insert(fringe, r * cos(a))
			table.insert(fringe, r * sin(a))
		end
		card:Fill(Toon.grow(fringe, 0.015), k.plum)
		card:Fill(fringe, k.wool)
		for i, r in { 0.89, 0.72, 0.55, 0.38, 0.21 } do
			card:Fill(oval(0, 0, r, r), ({ k.lilac, k.apricot, k.wool, k.lilac, k.apricot })[i])
		end
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

function Lint.fuzz(kit: Any, step: number): Any
	return make(kit, "fuzz" .. step, function(card, k)
		local points = 15 + step * 3
		local thin = 0.8 - 0.09 * step
		card:Fill(star(0, 0, 1.0, thin * 1.02, points), k.plum)
		card:Fill(star(0, 0, 0.965, thin * 0.985, points), k.lilac)
		card:Fill(star(0, 0, 0.84, thin * 0.96, points, 0.09), k.mix(k.lilac, k.wool, 0.55))
		card:Fill(star(0, 0, 0.7, thin * 0.94, points - 2, 0.05), k.wool)
		card:Fill(oval(0, 0, 0.44, 0.44), k.mix(k.wool, k.peach, 0.6))
	end)
end

function Lint.line(kit: Any): Any
	return make(kit, "line", function(card, k)
		local points = {}
		for i = -12, 12 do
			local x = i / 12 * 11
			table.insert(points, { x, (x / 11) ^ 2 })
		end
		card:Line(points, 0.2, k.plum, 1)
		card:Line(points, 0.09, 0xFFFFFF, 1)
		for i, p in Lint.PEGS do
			card:Fill({
				p[1] - 0.2,
				p[2] - 0.4,
				p[1] + 0.2,
				p[2] - 0.4,
				p[1] + 0.14,
				p[2] + 0.4,
				p[1] - 0.14,
				p[2] + 0.4,
			}, k.plum)
			card:Fill({
				p[1] - 0.12,
				p[2] - 0.33,
				p[1] + 0.12,
				p[2] - 0.33,
				p[1] + 0.07,
				p[2] + 0.33,
				p[1] - 0.07,
				p[2] + 0.33,
			}, if i % 2 == 0 then k.glow else k.apricot)
		end
	end)
end

function Lint.wool(kit: Any, mirrored: boolean?): Any
	return make(kit, "wool", function(card, k)
		local all = {}
		for row = 3, 0, -1 do
			for i = -3, 3 do
				local x = 0.34 + row * 0.62 + 0.16 * (hash(i + 4, row) - 0.5)
				local y = i * 0.42 + (if row % 2 == 0 then 0 else 0.2)
				local tone = k.mix(k.wool, k.lilac, ({ 0.0, 0.3, 0.55, 0.75 })[row + 1])
				table.insert(all, { x, y, 0.4 + 0.05 * hash(i, row + 5), tone })
			end
		end
		card:Fill({ 0.5, -2, 4, -2, 4, 2, 0.5, 2 }, k.mix(k.wool, k.lilac, 0.75))
		wool(card, k, all, k.wool, 0.035, 0.16, 9)
	end, mirrored)
end

function Lint.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "lint.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		local storm = kind == 1
		local low = if storm then mix(k.lilac, k.plum, 0.42) else mix(k.wool, k.peach, 0.5)
		local high = if storm then mix(k.plum, 0x24104A, 0.6) else mix(k.glow, 0x3C9CF0, 0.35)
		room:Wall({
			{ -20, low },
			{ 0, low },
			{ 14, mix(low, high, 0.3) },
			{ 36, mix(low, high, 0.75) },
			{ 62, high },
			{ 90, high },
		})
		-- Peaks of wool: a heap of puffs, each before the one above it.
		for wall = 1, 2 do
			local many = if wall == 1 then 9 else 13
			for i = 0, many - 1 do
				local turn = (i + 0.5 * hash(i, wall)) / many * 360
				local tall = if wall == 1 then 13 + 8 * hash(i, 5) else 5 + 3.4 * hash(i, 7)
				local rows = if wall == 1 then 4 else 2
				local base = if storm then mix(low, high, 0.42) else k.wool
				local own = mix(base, if i % 3 == 0 then k.lilac else k.peach, if storm then 0.12 else 0.3)
				local depth = wall * 4.6
				for row = rows, 0, -1 do
					local share = row / rows
					local r = tall * (0.3 - 0.11 * share)
					local count = rows - row
					for q = -count, count, 2 do
						local x, y = q * r * 0.62, tall * share * 0.82 + 0.8 * hash(q, i)
						depth += 0.02
						room:Draw(
							oval(x, y, r, r),
							turn,
							-1,
							mix(own, mix(k.lilac, k.plum, 0.5), 0.42),
							depth
						)
						room:Draw(
							oval(x - r * 0.04, y + r * 0.12, r * 0.88, r * 0.88),
							turn,
							-1,
							own,
							depth + 0.01
						)
					end
				end
			end
		end
		local ground = if storm then mix(k.lilac, k.plum, 0.3) else mix(k.wool, k.lilac, 0.3)
		local lit = if storm then mix(k.lilac, k.glow, 0.35) else 0xFFFBF2
		room:Floor({ { 0, lit }, { 8, mix(lit, ground, 0.5) }, { 22, ground }, { 46.4, low } })
		return room.shape
	end, CARD)
end

return Lint
