--!native
--[[
	Gouache: thick paint, for the set "Nearly Done". Nothing here has an even outline: it is laid in strokes. A stroke begins round,
	both its edges stand up, one bright and one dark, and it ends in single bristles. What is not painted is linen with pencil on it.

		Gouache.brush(kit, n) -> flip         a brush of nobody, 1 yellow 2 coral 3 blue: calm, cross, glad. The tip of its bristles at
		                                      0, 3.4 high
		Gouache.flower(kit) -> flip           1 .. 3 in these colours, 4 only a smear of linen; its foot at 0, 1.7 high
		Gouache.easel(kit) -> flip            from behind; from the front: she with a moustache; with a hole. 5 wide, its foot at 0, 8 high
		Gouache.moustache(kit) -> flip        two pictures: it creeps
		Gouache.whale(kit) -> flip            one stroke in an arc, from the left over the top to the right, 3 studs from its middle to the
		                                      middle of the stroke: 1 .. SWEEPS it is being painted, then a whale, asleep, awake, glad.
		                                      Gouache.sweep(s) -> which, the angle of its end in degrees (180 left .. 0 right)
		Gouache.field(kit, what) -> flip      tree sun hill bank river: 1 in pencil, 2 in the wrong colour. river lies flat
		Gouache.number(kit, n) -> thing       a figure 1 .. 5 on two legs, its feet at 0, 1.6 high
		Gouache.splash(kit) -> thing          every colour at once, 1 stud to its longest arm
		Gouache.wipe(kit) -> thing            for Reel:Over: linen laid over all of the picture, 5.2 wide
		Gouache.linen(kit) .sky(kit)          rooms: nothing yet; everything
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)
local Brush = Toon.Brush

type Any = any
type Path = { number }
type Points = { { number } }
local sin, cos, sqrt, pi, rad, floor, clamp =
	math.sin, math.cos, math.sqrt, math.pi, math.rad, math.floor, math.clamp
local oval = Toon.oval

local SWEEPS = 9
local Gouache = { SWEEPS = SWEEPS }
local FLAT = { line = 0, tones = false }
local FROM, TILL = 196, 8 -- the stroke of the whale: where it begins and ends, degrees

local function tones(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		sun = c.second,
		coral = c.accent,
		blue = c.main,
		linen = c.glow,
		weave = mix(c.glow, 0xB99A6C, 0.34),
		pencil = mix(c.main, 0x4A4350, 0.72),
		tin = c.metal,
		wood = c.hair,
		deep = mix(c.main, 0x1A1140, 0.55),
		-- (yellow and blue counted together are grey; on a palette they are green)
		leaf = mix(0x18A85C, c.second, 0.28),
		violet = mix(c.accent, c.main, 0.55),
		three = { c.second, c.accent, c.main },
		mix = mix,
	}
end
local function flat(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "gouache." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end

-- ─── The stroke ──────────────────────────────────────────────────────────────────────

-- The same line, so many studs to its left.
local function beside(points: Points, off: number): Points
	local own: Points, n = {}, #points
	for i, p in points do
		local a, b = points[math.max(i - 1, 1)], points[math.min(i + 1, n)]
		local x, y = b[1] - a[1], b[2] - a[2]
		local long = math.max(sqrt(x * x + y * y), 1e-6)
		own[i] = { p[1] - y / long * off, p[2] + x / long * off }
	end
	return own
end

-- One stroke. rim = the dark line round it (nil: none); steps = how round its bends are.
local function laid(
	card: Any,
	k: Any,
	points: Points,
	wide: number,
	colour: number,
	rim: number?,
	steps: number?
)
	local many, n = steps or 3, #points
	local a, b = points[n - 1], points[n]
	local x, y = b[1] - a[1], b[2] - a[2]
	local long = math.max(sqrt(x * x + y * y), 1e-6)
	x, y = x / long, y / long
	-- The bristles it ends in.
	local function ends(more: number, tint: number)
		for i = -2, 2 do
			local off = i * wide * 0.2
			local far = wide * (0.34 + 0.24 * ((i * 7 + 14) % 5) / 4)
			card:Line({
				{ b[1] - y * off - x * 0.06 * wide, b[2] + x * off - y * 0.06 * wide },
				{ b[1] - y * off + x * (far + more), b[2] + x * off + y * (far + more) },
			}, { wide * 0.2 + more * 2, wide * 0.05 + more * 1.4 }, tint, 1)
		end
	end
	if rim then
		local more = 0.055 * sqrt(wide)
		card:Fill(oval(points[1][1], points[1][2], wide / 2 + more, wide / 2 + more), rim)
		card:Line(points, wide + more * 2, rim, many)
		ends(more, rim)
	end
	local dark, light = k.mix(colour, k.deep, 0.34), k.mix(colour, 0xFFFFFF, 0.42)
	card:Fill(oval(points[1][1], points[1][2], wide / 2, wide / 2), colour)
	ends(0, colour)
	card:Line(points, wide, colour, many)
	-- Its edges stand up; in between one sees the bristles.
	card:Line(beside(points, -wide * 0.4), wide * 0.15, dark, many)
	card:Line(beside(points, wide * 0.39), wide * 0.13, light, many)
	card:Line(
		beside(points, wide * 0.1),
		{ wide * 0.02, wide * 0.06, wide * 0.02 },
		k.mix(colour, light, 0.5),
		many
	)
	card:Line(
		beside(points, -wide * 0.16),
		{ wide * 0.05, wide * 0.02, wide * 0.05 },
		k.mix(colour, dark, 0.5),
		many
	)
end

-- Too much of it: a tongue that runs down, heavy at its end, with one wet light.
local function drip(card: Any, x: number, y: number, long: number, wide: number, colour: number)
	card:Line(
		{ { x, y }, { x + wide * 0.1, y - long * 0.6 }, { x, y - long } },
		{ wide * 0.8, wide * 0.5, wide * 0.7 },
		colour,
		2
	)
	card:Fill(oval(x, y - long, wide * 0.55, wide * 0.7), colour)
	card:Fill(oval(x - wide * 0.18, y - long + wide * 0.1, wide * 0.13, wide * 0.24), 0xFFFFFF)
end

-- Pencil: every line twice, and not on the same place.
local function pencil(card: Any, k: Any, points: Points, wide: number, steps: number?)
	card:Line(points, { wide * 0.6, wide, wide * 0.7 }, k.pencil, steps or 3)
	local again: Points = {}
	for i, p in points do
		again[i] = { p[1] + wide * 1.1 * sin(i * 2.1), p[2] + wide * 1.1 * cos(i * 1.7) }
	end
	card:Line(again, { wide * 0.3, wide * 0.55, wide * 0.3 }, k.pencil, steps or 3)
end

-- ─── Brushes, flowers ────────────────────────────────────────────────────────────────

function Gouache.brush(kit: Any, n: number): Any
	local list = {}
	for i, mood in { "smile", "grr", "happy" } do
		list[i] = flat(kit, "brush" .. n .. mood, function(card, k, w)
			card.step = 0.008
			local colour = k.three[n]
			local hairs = Brush.smooth(
				{ { 0, 0 }, { 0.26, 0.4 }, { 0.3, 0.95 }, { -0.3, 0.95 }, { -0.26, 0.4 } },
				true,
				3
			)
			local body: Path = { -0.34, 0.9, 0.34, 0.9, 0.4, 1.75, -0.4, 1.75 }
			local stick = { { 0, 1.7 }, { 0, 2.3 }, { 0, 3.3 } }
			card:Line(stick, { 0.56, 0.44, 0.26 }, k.pencil, 2)
			card:Rim(hairs, 0.06, k.pencil)
			card:Rim(body, 0.06, k.pencil)
			card:Line(stick, { 0.42, 0.3, 0.13 }, colour, 2)
			card:Line({ { -0.08, 1.8 }, { -0.05, 3 } }, { 0.09, 0.03 }, k.mix(colour, 0xFFFFFF, 0.6), 1)
			card:Fill(hairs, k.mix(k.wood, k.linen, 0.3))
			card:Fill(
				Brush.smooth({
					{ 0, 0 },
					{ 0.25, 0.38 },
					{ 0.2, 0.7 },
					{ 0.04, 0.58 },
					{ -0.16, 0.74 },
					{ -0.25, 0.38 },
				}, true, 3),
				colour
			)
			card:Fill(oval(-0.1, 0.4, 0.04, 0.1), 0xFFFFFF)
			card:Fill(body, k.tin)
			card:Line({ { -0.36, 1.02 }, { 0.36, 1.02 } }, 0.05, k.pencil, 1)
			card:Line({ { -0.4, 1.64 }, { 0.4, 1.64 } }, 0.05, k.pencil, 1)
			Pals.face(card, w, { x = 0, y = 1.36, size = 0.34, mood = mood, ink = k.pencil, cheek = false })
		end)
	end
	return Toon.flip(kit, list)
end

function Gouache.flower(kit: Any): Any
	local list = {}
	for i = 1, 4 do
		list[i] = flat(kit, "flower" .. i, function(card, k)
			card.step = 0.008
			if i == 4 then
				laid(card, k, { { -0.55, 1.2 }, { 0, 1.32 }, { 0.5, 1.16 } }, 0.5, k.linen, k.weave, 2)
				laid(card, k, { { 0.45, 0.8 }, { 0, 0.86 }, { -0.4, 0.7 } }, 0.42, k.linen, k.weave, 2)
				return
			end
			local colour = k.three[i]
			laid(card, k, { { 0.06, 0 }, { 0, 0.5 }, { 0, 1.0 } }, 0.16, k.leaf, k.pencil, 2)
			laid(card, k, { { 0, 0.3 }, { 0.24, 0.46 }, { 0.42, 0.5 } }, 0.17, k.leaf, nil, 2)
			local many = 5
			for round = 1, 2 do
				for n = 1, many do
					local a = n / many * 2 * pi + 0.3
					local x, y = cos(a), sin(a)
					if round == 1 then
						card:Line(
							{ { x * 0.12, 1.25 + y * 0.12 }, { x * 0.56, 1.25 + y * 0.56 } },
							{ 0.36, 0.42 },
							k.pencil,
							1
						)
					else
						card:Line(
							{ { x * 0.12, 1.25 + y * 0.12 }, { x * 0.5, 1.25 + y * 0.5 } },
							{ 0.26, 0.32 },
							colour,
							1
						)
						card:Line({
							{ x * 0.2 - y * 0.08, 1.25 + y * 0.2 + x * 0.08 },
							{ x * 0.47 - y * 0.1, 1.25 + y * 0.47 + x * 0.1 },
						}, 0.05, k.mix(colour, 0xFFFFFF, 0.5), 1)
					end
				end
			end
			card:Fill(oval(0, 1.25, 0.17, 0.17), if i == 1 then k.coral else k.sun)
			card:Fill(oval(-0.05, 1.3, 0.05, 0.05), 0xFFFFFF)
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── The easel ───────────────────────────────────────────────────────────────────────

local HOLE: Points = {
	{ 0, 6.75 },
	{ 1.05, 6.3 },
	{ 1.3, 5.2 },
	{ 0.75, 4.3 },
	{ 1.5, 3.7 },
	{ 1.25, 3.1 },
	{ 0.85, 3.2 },
	{ 1.0, 2.35 },
	{ -1.0, 2.35 },
	{ -0.85, 3.2 },
	{ -1.7, 3.5 },
	{ -1.6, 4.1 },
	{ -0.75, 4.3 },
	{ -1.3, 5.2 },
	{ -1.05, 6.3 },
}

local function whiskers(card: Any, k: Any, x: number, y: number, s: number, bend: number)
	for side = -1, 1, 2 do
		local one = {
			{ x, y },
			{ x + side * 0.42 * s, y - (0.12 + bend) * s },
			{ x + side * 0.8 * s, y + (0.02 - bend) * s },
			{ x + side * 0.92 * s, y + 0.24 * s },
		}
		card:Line(one, { 0.3 * s, 0.4 * s, 0.24 * s, 0.05 * s }, k.deep, 4)
		card:Line(
			beside(one, side * 0.07 * s),
			{ 0.03 * s, 0.08 * s, 0.02 * s, 0.01 * s },
			k.mix(k.blue, 0xFFFFFF, 0.3),
			4
		)
	end
end

function Gouache.easel(kit: Any): Any
	local list = {}
	for i = 1, 3 do
		list[i] = Toon.thing(kit, "gouache.easel" .. i, function(w, c)
			local card, k = Toon.card(w), tones(w, c)
			local wood, edge = k.mix(k.wood, k.sun, 0.25), k.mix(k.wood, k.deep, 0.45)
			local function beam(points: Points, wide: number)
				card:Line(points, wide + 0.16, k.pencil, 1)
				card:Line(points, wide, wood, 1)
				card:Line(beside(points, wide * 0.3), wide * 0.16, k.mix(wood, 0xFFFFFF, 0.4), 1)
			end
			beam({ { -0.4, 7.9 }, { -2.3, 0 } }, 0.32)
			beam({ { 0.4, 7.9 }, { 2.3, 0 } }, 0.32)
			if i == 1 then
				-- From behind: linen, nailed to four boards, and somebody has written on it which side is up.
				card:Fill({ -2.5, 1.85, 2.5, 1.85, 2.5, 7.25, -2.5, 7.25 }, k.pencil)
				card:Fill({ -2.4, 1.95, 2.4, 1.95, 2.4, 7.15, -2.4, 7.15 }, wood)
				card:Fill({ -1.95, 2.4, 1.95, 2.4, 1.95, 6.7, -1.95, 6.7 }, edge)
				card:Fill({ -1.88, 2.4, 1.95, 2.4, 1.95, 6.6, -1.88, 6.6 }, k.weave)
				for n = 0, 5 do
					card:Fill(oval(-2 + n * 0.8, 6.94, 0.06, 0.06), k.tin)
					card:Fill(oval(-2 + n * 0.8, 2.16, 0.06, 0.06), k.tin)
				end
				pencil(card, k, { { 1.05, 3.5 }, { 1.05, 5.6 } }, 0.12, 1)
				pencil(card, k, { { 0.55, 5.0 }, { 1.05, 5.7 }, { 1.55, 5.0 } }, 0.12, 1)
				beam({ { 0, 8.3 }, { 0, 0.3 } }, 0.36)
			else
				card:Fill({ -2.5, 1.85, 2.5, 1.85, 2.5, 7.25, -2.5, 7.25 }, k.pencil)
				card:Fill({ -2.4, 1.95, 2.4, 1.95, 2.4, 7.15, -2.4, 7.15 }, k.linen)
				laid(
					card,
					k,
					{ { -1.95, 6.7 }, { -0.4, 6.85 }, { 1.6, 6.65 } },
					0.62,
					k.mix(k.sun, k.linen, 0.35),
					nil,
					2
				)
				laid(
					card,
					k,
					{ { 1.8, 5.95 }, { 1.9, 4.6 }, { 1.8, 3.2 } },
					0.7,
					k.mix(k.coral, k.linen, 0.45),
					nil,
					2
				)
				laid(
					card,
					k,
					{ { -1.9, 5.9 }, { -1.95, 4.4 }, { -1.8, 3.0 } },
					0.7,
					k.mix(k.blue, k.linen, 0.5),
					nil,
					2
				)
				if i == 2 then
					-- It is she. Nobody asked for the moustache.
					local hair, skin = c.hair, c.skin
					laid(card, k, { { -0.5, 3.4 }, { 0, 3.1 }, { 0.55, 3.35 } }, 1.5, k.sun, k.pencil, 2)
					laid(card, k, { { -0.95, 2.55 }, { 0, 2.4 }, { 0.8, 2.5 } }, 0.7, k.coral, nil, 2)
					card:Fill(oval(0, 5.4, 1.42, 1.44), k.pencil)
					card:Fill(oval(0, 5.4, 1.34, 1.36), hair)
					card:Fill(oval(0, 5.03, 1.18, 1.03), k.mix(skin, k.deep, 0.45))
					card:Fill(oval(0, 5.05, 1.1, 0.95), k.mix(skin, k.linen, 0.16))
					for n = -2, 2 do
						local x = n * 0.42
						card:Line(
							{ { x * 0.7, 6.5 }, { x, 5.62 + 0.05 * n * n } },
							{ 0.4, 0.3 },
							if n % 2 == 0 then hair else k.mix(hair, 0xFFFFFF, 0.14),
							1
						)
					end
					for side = -1, 1, 2 do
						card:Fill(oval(side * 0.48, 5.05, 0.25, 0.32), k.deep)
						card:Fill(oval(side * 0.48, 5.05, 0.19, 0.26), c.eye or k.leaf)
						card:Fill(oval(side * 0.48 - 0.05, 5.15, 0.07, 0.09), 0xFFFFFF)
					end
					whiskers(card, k, 0, 4.56, 0.8, 0)
				else
					local path = Brush.smooth(HOLE, true, 2)
					card:Rim(path, 0.1, k.weave)
					card:Fill(path, k.deep)
				end
				beam({ { -2.7, 1.78 }, { 2.7, 1.78 } }, 0.3)
				beam({ { 0, 8.3 }, { 0, 7.2 } }, 0.36)
			end
			return card.shape
		end, FLAT)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

function Gouache.moustache(kit: Any): Any
	local list = {}
	for i = 1, 2 do
		list[i] = flat(kit, "moustache" .. i, function(card, k)
			whiskers(card, k, 0, 0.16, 1, if i == 1 then 0 else -0.24)
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── The whale ───────────────────────────────────────────────────────────────────────

local function arc(from: number, till: number, r: number): Points
	local points: Points = {}
	local many = math.max(2, math.ceil(math.abs(till - from) / 24))
	for i = 0, many do
		local a = rad(from + (till - from) * i / many)
		points[i + 1] = { cos(a) * r, sin(a) * r }
	end
	return points
end

function Gouache.sweep(s: number): (number, number)
	local n = clamp(floor(s * SWEEPS) + 1, 1, SWEEPS)
	return n, FROM + (TILL - FROM) * n / SWEEPS
end

function Gouache.whale(kit: Any): Any
	local list = {}
	for n = 1, SWEEPS do
		list[n] = flat(kit, "sweep" .. n, function(card, k)
			card.step = 0.008
			local _, till = Gouache.sweep((n - 0.5) / SWEEPS)
			laid(card, k, arc(FROM, till, 3), 1.5, k.blue, k.deep, 2)
		end)
	end
	Toon.rest()
	for i, mood in { "asleep", "awake", "glad" } do
		list[SWEEPS + i] = flat(kit, "whale" .. mood, function(card, k)
			card.step = 0.008
			-- Its tail stands up where the stroke began.
			local tx, ty = cos(rad(FROM)) * 3, sin(rad(FROM)) * 3
			for side = -1, 1, 2 do
				laid(
					card,
					k,
					{ { tx, ty - 0.2 }, { tx + side * 0.55, ty - 0.75 }, { tx + side * 1.25, ty - 0.95 } },
					0.62,
					k.blue,
					k.deep,
					2
				)
			end
			-- The body swells towards the head.
			local body, belly = arc(FROM, 24, 3), arc(150, 12, 2.55)
			local wide, low = {}, {}
			for n = 1, #body do
				wide[n] = 0.7 + 1.5 * sin(pi * 0.62 * (n - 1) / (#body - 1)) ^ 1.3
			end
			for n = 1, #belly do
				low[n] = 0.1 + 0.95 * sin(pi * 0.6 * (n - 1) / (#belly - 1))
			end
			local rim = {}
			for n, value in wide do
				rim[n] = value + 0.16
			end
			local hx, hy, hr = cos(rad(22)) * 3, sin(rad(22)) * 3, 1.18
			card:Fill(oval(hx, hy, hr + 0.08, hr + 0.08), k.deep)
			card:Line(body, rim, k.deep, 3)
			card:Fill(oval(hx, hy, hr, hr), k.blue)
			card:Line(body, wide, k.blue, 3)
			card:Line(belly, low, k.linen, 3)
			card:Fill(oval(hx - 0.5, hy - 0.42, 0.6, 0.68), k.linen)
			for n = 1, 3 do
				card:Line(arc(104, 30, 2.22 + n * 0.2), { 0.02, 0.05, 0.02 }, k.mix(k.linen, k.blue, 0.4), 2)
			end
			-- The edges of the stroke are still there, and the two other colours, where they ran into it.
			card:Line(arc(176, 34, 3.62), { 0.05, 0.2, 0.26, 0.1 }, k.mix(k.blue, 0xFFFFFF, 0.42), 3)
			card:Line(arc(168, 62, 3.32), { 0.03, 0.12, 0.05 }, k.mix(k.blue, k.coral, 0.55), 3)
			card:Line(arc(120, 40, 3.1), { 0.02, 0.1, 0.03 }, k.mix(k.blue, k.sun, 0.45), 3)
			drip(card, cos(rad(120)) * 2.4, sin(rad(120)) * 2.4, 0.7, 0.24, k.blue)
			drip(card, cos(rad(76)) * 2.3, sin(rad(76)) * 2.3, 0.5, 0.2, k.coral)
			-- A fin, a mouth, and the eye: painted just now, it runs.
			laid(
				card,
				k,
				{ { cos(rad(62)) * 2.6, sin(rad(62)) * 2.6 }, { 1.0, 1.55 }, { 0.62, 0.98 } },
				0.56,
				k.blue,
				k.deep,
				2
			)
			card:Line(
				{ { hx + 0.86, hy - 0.42 }, { hx + 0.3, hy - 0.5 }, { hx - 0.25, hy - 0.2 } },
				{ 0.05, 0.1, 0.04 },
				k.deep,
				4
			)
			local ex, ey = hx + 0.16, hy + 0.26
			if mood == "asleep" then
				card:Line(
					{ { ex - 0.27, ey + 0.05 }, { ex, ey - 0.12 }, { ex + 0.27, ey + 0.05 } },
					0.12,
					k.linen,
					4
				)
			elseif mood == "glad" then
				card:Line(
					{ { ex - 0.27, ey - 0.08 }, { ex, ey + 0.16 }, { ex + 0.27, ey - 0.08 } },
					0.13,
					k.linen,
					4
				)
			else
				card:Fill(Brush.oval(ex, ey, 0.4, 0.42), k.deep)
				card:Fill(Brush.oval(ex, ey, 0.34, 0.36), 0xFFFFFF)
				drip(card, ex + 0.12, ey - 0.26, 0.42, 0.13, 0xFFFFFF)
				card:Fill(Brush.oval(ex - 0.06, ey + 0.1, 0.18, 0.2), k.deep)
				card:Fill(Brush.oval(ex - 0.12, ey + 0.17, 0.065, 0.07), 0xFFFFFF)
			end
			card:Fill(oval(hx - 0.36, hy - 0.05, 0.16, 0.1), k.coral)
		end)
	end
	return Toon.flip(kit, list)
end

-- ─── What was to be painted by numbers ───────────────────────────────────────────────

local function between(top: Points, foot: number): Path
	local path = Brush.smooth(top, false, 3)
	local first, last = top[1], top[#top]
	for _, value in { last[1], foot, first[1], foot } do
		table.insert(path, value)
	end
	return path
end
local RIDGE: { [string]: Points } = {
	hill = { { -38, 5 }, { -26, 9 }, { -14, 6 }, { -3, 10 }, { 9, 6.5 }, { 21, 11 }, { 38, 6 } },
	bank = { { -38, 3 }, { -22, 5 }, { -8, 3.2 }, { 6, 4.6 }, { 20, 3 }, { 38, 5 } },
}
local CROWN: Points = {
	{ -3.1, 6.2 },
	{ -2.6, 8.6 },
	{ -0.8, 9.6 },
	{ 1.2, 9.4 },
	{ 2.8, 8.2 },
	{ 3.0, 6.2 },
	{ 1.6, 4.9 },
	{ -1.6, 4.8 },
}

function Gouache.field(kit: Any, what: string): Any
	local list = {}
	for i = 1, 2 do
		list[i] = Toon.thing(kit, "gouache." .. what .. i, function(w, c)
			local card, k = Toon.card(w), tones(w, c)
			local done = i == 2
			card.step = 0.02
			if RIDGE[what] then
				local top = RIDGE[what]
				local colour = if what == "hill" then k.violet else k.coral
				card:Fill(between(top, -1), if done then colour else k.linen)
				if done then
					for n = 1, 3 do
						local low = beside(top, -1.5 * n)
						card:Line(
							low,
							{ 0.5, 1.1, 0.4 },
							k.mix(colour, if n % 2 == 0 then k.sun else 0xFFFFFF, 0.24),
							3
						)
					end
					card:Line(beside(top, -0.3), { 0.4, 0.7, 0.4 }, k.mix(colour, 0xFFFFFF, 0.45), 3)
				end
				pencil(card, k, top, 0.24, 3)
			elseif what == "tree" then
				if done then
					laid(card, k, { { 0.1, 0 }, { -0.2, 2.6 }, { 0.1, 5 } }, 1.2, k.coral, k.deep, 3)
					card:Rim(Brush.smooth(CROWN, true, 3), 0.16, k.deep)
					card:Fill(Brush.smooth(CROWN, true, 3), k.blue)
					laid(card, k, { { -2.2, 6.6 }, { -0.4, 7.4 }, { 1.9, 6.8 } }, 1.3, k.blue, nil, 3)
					laid(
						card,
						k,
						{ { -1.7, 8.3 }, { 0, 8.9 }, { 1.7, 8.2 } },
						1.0,
						k.mix(k.blue, 0xFFFFFF, 0.22),
						nil,
						3
					)
					drip(card, -1.2, 5.2, 1.4, 0.5, k.blue)
					drip(card, 1.5, 5.4, 0.9, 0.4, k.blue)
				else
					card:Fill({ -0.6, 0, 0.6, 0, 0.5, 5, -0.5, 5 }, k.linen)
					card:Fill(Brush.smooth(CROWN, true, 3), k.linen)
					local round = table.clone(CROWN)
					table.insert(round, CROWN[1])
					pencil(card, k, round, 0.18, 3)
					pencil(card, k, { { -0.6, 0 }, { -0.5, 4.8 } }, 0.16, 1)
					pencil(card, k, { { 0.6, 0 }, { 0.5, 4.8 } }, 0.16, 1)
				end
			elseif what == "sun" then
				if done then
					for n = 0, 9 do
						local a = n / 10 * 2 * pi
						laid(
							card,
							k,
							{ { cos(a) * 3.3, sin(a) * 3.3 }, { cos(a) * 4.7, sin(a) * 4.7 } },
							0.7,
							k.violet,
							nil,
							1
						)
					end
					card:Fill(oval(0, 0, 2.85, 2.85), k.deep)
					card:Fill(oval(0, 0, 2.7, 2.7), k.violet)
					laid(
						card,
						k,
						{ { -1.7, 0.8 }, { 0, 1.5 }, { 1.6, 0.8 } },
						1.1,
						k.mix(k.violet, 0xFFFFFF, 0.25),
						nil,
						3
					)
					laid(
						card,
						k,
						{ { 1.6, -0.5 }, { 0, -0.2 }, { -1.6, -0.6 } },
						1.1,
						k.mix(k.violet, k.coral, 0.3),
						nil,
						3
					)
				else
					card:Fill(oval(0, 0, 2.7, 2.7), k.linen)
					local round: Points = {}
					for n = 0, 12 do
						local a = n / 12 * 2 * pi
						round[n + 1] = { cos(a) * 2.7, sin(a) * 2.7 }
					end
					pencil(card, k, round, 0.18, 2)
					for n = 0, 9 do
						local a = n / 10 * 2 * pi
						pencil(
							card,
							k,
							{ { cos(a) * 3.4, sin(a) * 3.4 }, { cos(a) * 4.6, sin(a) * 4.6 } },
							0.16,
							1
						)
					end
				end
			else
				-- The river, over the ground.
				local run = { { -26, 1.6 }, { -12, 0 }, { 0, 1.4 }, { 12, -0.4 }, { 26, 1.2 } }
				if done then
					local orange = k.mix(k.sun, k.coral, 0.55)
					laid(card, k, run, 4.4, orange, k.deep, 4)
					card:Line(beside(run, 0.9), { 0.1, 0.4, 0.1, 0.3, 0.1 }, k.sun, 4)
					card:Line(beside(run, -0.8), { 0.2, 0.1, 0.4, 0.1, 0.2 }, k.coral, 4)
				else
					pencil(card, k, beside(run, 2.2), 0.2, 4)
					pencil(card, k, beside(run, -2.2), 0.2, 4)
				end
				return card.shape:Turn(90, 0, 0)
			end
			return card.shape
		end, FLAT)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

local FIGURES: { { Points } } = {
	{ { { -0.28, 0.5 }, { 0.06, 0.8 } }, { { 0.06, 0.8 }, { 0.06, -0.6 } } },
	{
		{ { -0.4, 0.42 }, { -0.14, 0.8 }, { 0.3, 0.72 }, { 0.32, 0.26 }, { -0.42, -0.6 } },
		{ { -0.42, -0.6 }, { 0.46, -0.6 } },
	},
	{
		{ { -0.4, 0.62 }, { 0, 0.8 }, { 0.36, 0.5 }, { -0.04, 0.12 } },
		{ { -0.04, 0.12 }, { 0.42, -0.16 }, { 0.1, -0.6 }, { -0.42, -0.46 } },
	},
	{
		{ { 0.1, 0.8 }, { -0.46, -0.16 } },
		{ { -0.46, -0.16 }, { 0.5, -0.16 } },
		{ { 0.18, 0.2 }, { 0.18, -0.6 } },
	},
	{
		{ { 0.4, 0.78 }, { -0.3, 0.78 } },
		{ { -0.3, 0.78 }, { -0.36, 0.14 } },
		{ { -0.36, 0.14 }, { 0.2, 0.24 }, { 0.4, -0.2 }, { 0.06, -0.6 }, { -0.42, -0.5 } },
	},
}
function Gouache.number(kit: Any, n: number): Any
	return flat(kit, "number" .. n, function(card, k)
		local function lines(wide: number, colour: number)
			for _, line in FIGURES[n] do
				local up: Points = {}
				for i, p in line do
					up[i] = { p[1], p[2] + 1.05 }
				end
				card:Line(up, wide, colour, if #line == 2 then 1 else 3)
			end
			for side = -1, 1, 2 do
				card:Line(
					{ { side * 0.14, 0.46 }, { side * 0.18, 0.06 }, { side * 0.38, 0.05 } },
					wide * 0.42,
					colour,
					1
				)
			end
		end
		lines(0.4, k.linen)
		lines(0.24, k.pencil)
	end)
end

function Gouache.splash(kit: Any): Any
	return flat(kit, "splash", function(card, k)
		card.step = 0.004
		local colours = { k.blue, k.sun, k.coral, k.violet, k.leaf }
		for n = 0, 14 do
			local a = n / 15 * 2 * pi + 0.1
			local long = 0.66 + 0.34 * ((n * 7) % 5) / 4
			local x, y = cos(a), sin(a)
			local colour = colours[n % 5 + 1]
			card:Line(
				{ { x * 0.2, y * 0.2 }, { x * long * 0.7, y * long * 0.7 }, { x * long, y * long } },
				{ 0.24, 0.1, 0.13 },
				colour,
				2
			)
			card:Fill(oval(x * long, y * long, 0.08, 0.08), colour)
			card:Line(
				beside({ { x * 0.3, y * 0.3 }, { x * long * 0.95, y * long * 0.95 } }, 0.03),
				{ 0.03, 0.02 },
				k.mix(colour, 0xFFFFFF, 0.5),
				1
			)
		end
		for n = 0, 4 do
			local a = n / 5 * 2 * pi
			card:Fill(oval(cos(a) * 0.26, sin(a) * 0.26, 0.27, 0.27), colours[n + 1])
		end
		card:Fill(oval(0, 0, 0.27, 0.27), k.linen)
	end)
end

function Gouache.wipe(kit: Any): Any
	return flat(kit, "wipe", function(card, k)
		card.step = 0.002
		for n = 0, 4 do
			local y = 1.0 - n * 0.5
			local way = if n % 2 == 0 then 1 else -1
			laid(
				card,
				k,
				{ { -2.2 * way, y }, { 0, y + 0.03 }, { 2.2 * way, y } },
				0.62,
				k.mix(k.linen, k.weave, 0.12 * (n % 3)),
				nil,
				1
			)
		end
	end)
end

-- ─── Where it happens ────────────────────────────────────────────────────────────────

function Gouache.linen(kit: Any): Any
	return Toon.thing(kit, "gouache.linen", function(w, c)
		local k = tones(w, c)
		local room = Room.new(w, { far = 44 })
		local shade = k.mix(k.linen, k.weave, 0.3)
		room:Wall({ { -4, shade }, { 0, shade }, { 8, k.linen }, { 50, 0xFFFAEC }, { 90, k.linen } })
		room:Floor({ { 0, 0xFFFAEC }, { 16, k.linen }, { 44, shade } })
		return room.shape
	end, Room.PLAIN)
end

function Gouache.sky(kit: Any): Any
	return Toon.thing(kit, "gouache.sky", function(w, c)
		local k = tones(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		room:Wall({
			{ -4, mix(k.sun, 0xFFFFFF, 0.2) },
			{ 0, mix(k.sun, 0xFFFFFF, 0.2) },
			{ 14, mix(k.sun, 0xFFFFFF, 0.15) },
			{ 30, mix(k.coral, k.sun, 0.35) },
			{ 50, mix(k.coral, k.blue, 0.3) },
			{ 90, k.blue },
		})
		room:Floor({
			{ 0, mix(k.leaf, k.sun, 0.62) },
			{ 12, mix(k.leaf, k.sun, 0.35) },
			{ 30, k.leaf },
			{ 44, mix(k.sun, k.leaf, 0.4) },
		})
		-- Strokes across the sky, each a little beside its colour.
		for i = 1, 16 do
			local turn, up = 118 + (i * 41) % 124, 8 + (i * 17.3) % 40
			local long = 6 + (i * 3) % 5
			local base = if up < 18
				then k.sun
				elseif up < 34 then mix(k.coral, k.sun, 0.3)
				else mix(k.coral, k.blue, 0.4)
			local path: Path = {
				-long,
				-0.5,
				-long + 0.6,
				-1.0,
				long - 1,
				-0.9,
				long + 1.4,
				-0.7,
				long,
				-0.3,
				long + 2,
				0.1,
				long + 0.2,
				0.4,
				long + 1.2,
				0.9,
				-long + 0.4,
				1.0,
				-long - 0.3,
				0.3,
			}
			room:Draw(
				path,
				turn,
				up,
				mix(base, if i % 3 == 0 then k.coral elseif i % 3 == 1 then k.sun else k.violet, 0.3),
				0.6 + (i % 4) * 0.15
			)
			room:Draw(
				{ -long, 0.72, long, 0.7, long, 0.95, -long, 0.95 },
				turn,
				up,
				mix(base, 0xFFFFFF, 0.34),
				1.3
			)
		end
		return room.shape
	end, Room.PLAIN)
end

return Gouache
