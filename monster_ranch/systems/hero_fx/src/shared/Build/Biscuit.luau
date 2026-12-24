--!native
--[[
	Biscuit: the moon and what lies about on it, for the set "Falls Up". One lamp, from the side: a day half on the left of the
	picture, a night half on the right, a bent line between them, no soft shade. What is broken is golden inside.

		Biscuit.moon(kit) -> flip             1 stud to its edge: sleep, oh, bitten (a bite out of its right edge at Biscuit.BITE),
		                                      after (bitten, day where night was); :Show(Biscuit.MOONS.sleep, ...)
		Biscuit.pal(kit) -> flip              the small one that eats: phase 1 .. 4 shut and open, then full, then the burp.
		                                      Biscuit.phase(n, open) -> which
		Biscuit.crumb(kit, n) -> thing        1 a corner of biscuit, 2 a stone, 3 a round piece, about 1 stud, middle at 0
		Biscuit.pebble(kit) -> flip           a stone with a face: smile oh happy sulk (1 .. 4); its foot at 0, 1 stud high
		Biscuit.flower(kit) -> thing          a flower of the moon with its root, 3 high, the ground is at 0
		Biscuit.puff(kit, left?) -> thing     a cloud of dust to the right (left) of its origin, its foot at 0
		Biscuit.ring(kit) .crater(kit)        dust that runs outwards, a hole: they lie flat, 1 stud to the edge. ring:Fade(0..1)
		Biscuit.sun(kit) -> flip              1 the ring of light round a black disc, 2 the same with its diamond; 1 stud to the disc
		Biscuit.gleam(kit) -> thing           the diamond alone
		Biscuit.cover(kit) -> thing           a dark disc for Reel:Over, 1 to its edge
		Biscuit.night(kit) .day(kit)          rooms (Room), 44 to the wall: the lamp on the left, the lamp on the right
]]
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)
local Brush = Toon.Brush

type Any = any
type Path = { number }
local sin, cos, abs, sqrt, pi = math.sin, math.cos, math.abs, math.sqrt, math.pi
local oval = Toon.oval

local Biscuit = { BITE = Vector3.new(0.99, 0.12, 0), MOONS = { sleep = 1, oh = 2, bitten = 3, after = 4 } }
local FLAT = { line = 0, tones = false }
local TURN, WIDE = 0.12, 0.36 -- where the bite is, and how large

local function tones(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = Toon.ink(c),
		day = c.main,
		shade = mix(c.main, c.metal, 0.42),
		night = mix(c.second, c.metal, 0.12),
		deep = c.second,
		gold = c.accent,
		bread = mix(c.accent, 0x8A4A20, 0.5),
		cream = mix(c.accent, 0xFFF4D2, 0.6),
		water = c.metal,
		glow = c.glow,
		mix = mix,
	}
end

local function flat(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "biscuit." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c), w)
		return card.shape
	end, FLAT)
end
local function lies(kit: Any, key: string, fn: (Any, Any) -> ()): Any
	return Toon.thing(kit, "biscuit." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, tones(w, c))
		return card.shape:Turn(90, 0, 0)
	end, FLAT)
end

-- ─── The moon ────────────────────────────────────────────────────────────────────────

-- A disc, whole or with a bite out of it; wide = how large the bite is.
local function disc(r: number, wide: number?): Path
	if not wide then
		return oval(0, 0, r, r)
	end
	local path: Path = {}
	local half = 2 * math.asin(wide / 2)
	local from, long = TURN + half, 2 * pi - 2 * half
	for i = 0, 26 do
		local a = from + long * i / 26
		table.insert(path, cos(a) * r)
		table.insert(path, sin(a) * r)
	end
	-- Four teeth.
	local start = TURN - half / 2 - pi / 2
	for i = 1, 15 do
		local s = i / 16
		local a = start - (pi - half) * s
		local far = wide * (0.94 + 0.2 * abs(sin(4 * pi * s)))
		table.insert(path, (cos(TURN) + cos(a) * far) * r)
		table.insert(path, (sin(TURN) + sin(a) * far) * r)
	end
	return path
end

-- What the lamp reaches: the left side as far as a bent line; bend -1 nothing .. 1 all of it.
local function lit(r: number, bend: number, way: number): Path
	local path: Path = {}
	for i = 0, 16 do
		local a = pi / 2 + pi * i / 16
		table.insert(path, cos(a) * r * way)
		table.insert(path, sin(a) * r)
	end
	for i = 1, 11 do
		local v = -1 + i / 6
		table.insert(path, bend * sqrt(1 - v * v) * r * way)
		table.insert(path, v * r)
	end
	return path
end

-- A hole: its wall towards the lamp is dark, the one across is bright. At night only that is seen of it.
local function hole(card: Any, k: Any, x: number, y: number, r: number, night: boolean, way: number)
	if night then
		card:Fill(oval(x, y, r, r * 0.92), k.water)
		card:Fill(oval(x - 0.24 * r * way, y + 0.06 * r, r * 0.92, r * 0.88), k.night)
	else
		card:Fill(oval(x, y, r, r * 0.92), k.shade)
		card:Fill(oval(x + 0.26 * r * way, y - 0.08 * r, r * 0.76, r * 0.74), k.mix(k.day, k.shade, 0.35))
	end
end

local function eye(
	card: Any,
	k: Any,
	x: number,
	y: number,
	s: number,
	mood: string,
	dark: boolean,
	look: number,
	large: boolean? -- the face of something large: rounder
)
	local oval = if large then Brush.oval else oval
	local line = if dark then k.glow else k.ink
	if mood == "sleep" then
		card:Line({ { x - s, y + s * 0.2 }, { x, y - s * 0.45 }, { x + s, y + s * 0.2 } }, s * 0.36, line, 4)
	elseif mood == "happy" then
		card:Line({ { x - s, y - s * 0.3 }, { x, y + s * 0.6 }, { x + s, y - s * 0.3 } }, s * 0.38, line, 4)
	elseif mood == "ouch" then
		card:Line(
			{ { x - s * 0.7, y + s * 0.6 }, { x + s * 0.6, y }, { x - s * 0.7, y - s * 0.6 } },
			s * 0.36,
			line,
			1
		)
	else
		card:Fill(oval(x, y, s * 1.12, s * 1.3), k.ink)
		card:Fill(oval(x, y, s * 0.94, s * 1.12), 0xFFFFFF)
		card:Fill(oval(x + s * 0.36 * look, y + s * 0.16, s * 0.46, s * 0.56), k.ink)
		card:Fill(oval(x + s * 0.36 * look - s * 0.12, y + s * 0.4, s * 0.17, s * 0.19), 0xFFFFFF)
	end
end

function Biscuit.moon(kit: Any): Any
	local list = {}
	for i, mood in { "sleep", "oh", "bitten", "after" } do
		list[i] = flat(kit, "moon" .. mood, function(card, k)
			card.step = 0.006
			local bite = i >= 3
			local way = if i == 4 then -1 else 1 -- after the eclipse the lamp stands on the other side
			card:Rim(disc(1, if bite then WIDE else nil), 0.035, k.ink)
			if bite then
				card:Fill(disc(1, WIDE), k.gold)
				for _, p in
					{ { 0.63, 0.32 }, { 0.585, 0.12 }, { 0.62, -0.07 }, { 0.72, 0.44 }, { 0.7, -0.2 } }
				do
					card:Fill(oval(p[1], p[2], 0.016, 0.018), k.bread)
				end
			end
			local body = if bite then disc(0.999, WIDE * 1.2) else disc(1)
			if way > 0 then
				card:Fill(body, k.night)
				card:Fill(lit(1, 0.22, 1), k.day)
			else
				card:Fill(body, k.day)
				card:Fill(lit(1, -0.22, 1), k.night)
			end
			for _, h in
				{
					{ -0.62, 0.44, 0.15 },
					{ -0.3, 0.74, 0.09 },
					{ -0.78, -0.12, 0.09 },
					{ -0.5, -0.62, 0.17 },
					{ -0.12, -0.8, 0.07 },
					{ 0.42, 0.66, 0.12 },
					{ 0.5, -0.58, 0.16 },
					{ 0.2, -0.82, 0.06 },
				}
			do
				hole(card, k, h[1], h[2], h[3], (h[1] > 0) == (way > 0), way)
			end
			for _, s in
				{ { 0.66, 0.42, 0.05 }, { 0.3, 0.44, 0.035 }, { 0.74, -0.36, 0.035 }, { 0.4, -0.32, 0.028 } }
			do
				card:Fill(Brush.star(s[1] * way, s[2], s[3], s[3] * 0.4), k.glow)
			end
			local eyes = ({ "sleep", "open", "open", "happy" })[i]
			eye(card, k, -0.36, 0.14, 0.13, eyes, way < 0, 1, true)
			eye(card, k, 0.24, 0.14, 0.13, if i == 3 then "ouch" else eyes, way > 0, 1, true)
			for side = -1, 1, 2 do
				card:Fill(Brush.oval(-0.06 + side * 0.44, -0.08, 0.085, 0.05), k.mix(k.gold, 0xFF8FA0, 0.6))
			end
			if i == 1 then
				card:Fill(Brush.oval(-0.07, -0.14, 0.055, 0.05), k.ink)
			elseif i == 4 then
				card:Fill(
					Brush.smooth(
						{ { -0.2, -0.1 }, { -0.06, -0.14 }, { 0.08, -0.1 }, { -0.06, -0.3 } },
						true,
						4
					),
					k.ink
				)
				card:Fill(Brush.oval(-0.06, -0.21, 0.06, 0.035), 0xFF6B7E)
			else
				local tall = if i == 3 then 0.15 else 0.09
				card:Fill(Brush.oval(-0.06, -0.2, 0.1, tall + 0.02), k.water)
				card:Fill(Brush.oval(-0.06, -0.2, 0.085, tall), k.ink)
				card:Fill(Brush.oval(-0.06, -0.2 - tall * 0.45, 0.05, tall * 0.4), 0xFF6B7E)
			end
		end)
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

function Biscuit.phase(n: number, open: boolean?): number
	return if n >= 5 then n + 4 else n * 2 - (if open then 0 else 1)
end

local BENDS = { -0.62, -0.15, 0.3, 0.68, 1, 1 }
function Biscuit.pal(kit: Any): Any
	local list = {}
	for n = 1, 6 do
		for open = 0, if n < 5 then 1 else 0 do
			table.insert(
				list,
				flat(kit, "pal" .. n .. open, function(card, k)
					card.step = 0.01
					local all = n >= 5
					card:Rim(disc(1), 0.11, k.ink)
					card:Fill(disc(1), if all then k.day else k.night)
					if not all then
						card:Fill(lit(1, BENDS[n], 1), k.day)
						card:Fill(Brush.star(0.7, 0.45, 0.13, 0.05), k.glow)
					end
					hole(card, k, -0.72, 0.36, 0.14, false, 1)
					hole(card, k, -0.5, -0.66, 0.17, false, 1)
					if all then
						hole(card, k, 0.62, 0.5, 0.16, false, 1)
						hole(card, k, 0.66, -0.42, 0.11, false, 1)
					end
					local eyes = if n == 5 then "happy" else "open"
					eye(card, k, -0.36, 0.2, 0.22, eyes, false, 0.6)
					eye(card, k, 0.36, 0.2, 0.22, eyes, false, 0.6)
					if open == 1 then
						-- As wide as it goes.
						card:Fill(oval(0, -0.42, 0.44, 0.36), k.water)
						card:Fill(oval(0, -0.42, 0.4, 0.32), k.ink)
						card:Fill(oval(0, -0.6, 0.24, 0.12), 0xFF6B7E)
						card:Fill({ -0.2, -0.13, 0.2, -0.13, 0.17, -0.25, -0.17, -0.25 }, 0xFFFFFF)
					elseif n == 6 then
						card:Fill(oval(0, -0.36, 0.13, 0.15), k.ink)
					elseif n == 5 then
						card:Line({ { -0.24, -0.24 }, { 0, -0.42 }, { 0.24, -0.24 } }, 0.1, k.ink, 4)
						card:Line({ { 0.05, -0.38 }, { 0.12, -0.52 }, { 0.2, -0.36 } }, 0.09, 0xFF6B7E, 3)
					else
						card:Line({ { -0.14, -0.32 }, { 0, -0.27 }, { 0.14, -0.32 } }, 0.16, k.water, 3)
						card:Line({ { -0.14, -0.32 }, { 0, -0.27 }, { 0.14, -0.32 } }, 0.09, k.ink, 3)
					end
				end)
			)
		end
		Toon.rest()
	end
	return Toon.flip(kit, list)
end

-- ─── What rises ──────────────────────────────────────────────────────────────────────

local BROKEN: { Path } = {
	{
		-0.5,
		-0.3,
		-0.12,
		-0.5,
		0.2,
		-0.36,
		0.5,
		-0.42,
		0.44,
		0.02,
		0.24,
		0.12,
		0.2,
		0.36,
		-0.1,
		0.34,
		-0.3,
		0.5,
		-0.46,
		0.2,
	},
	{ -0.44, -0.3, 0.02, -0.46, 0.42, -0.28, 0.5, 0.1, 0.18, 0.44, -0.3, 0.38, -0.5, 0.06 },
	{ -0.4, -0.36, 0.06, -0.48, 0.18, -0.28, 0.42, -0.24, 0.46, 0.16, 0.16, 0.44, -0.28, 0.4, -0.48, 0.04 },
}
local function stone(card: Any, k: Any, path: Path)
	card:Rim(path, 0.075, k.ink)
	card:Fill(path, k.shade)
	-- Its lit side: the same outline, pushed towards the lamp and smaller.
	local own: Path = {}
	for i = 1, #path, 2 do
		own[i], own[i + 1] = path[i] * 0.74 - 0.1, path[i + 1] * 0.74 + 0.1
	end
	card:Fill(own, k.day)
end

function Biscuit.crumb(kit: Any, n: number): Any
	return flat(kit, "crumb" .. n, function(card, k)
		local path = BROKEN[n]
		if n == 2 then
			stone(card, k, path)
			hole(card, k, -0.12, 0.14, 0.1, false, 1)
			return
		end
		card:Rim(path, 0.075, k.ink)
		card:Fill(path, k.gold)
		card:Fill({
			path[1],
			path[2],
			path[3],
			path[4],
			path[5],
			path[6],
			path[7],
			path[8],
			0.3,
			-0.24,
			0,
			-0.2,
			-0.3,
			-0.12,
		}, k.bread)
		for _, p in
			{ { -0.2, 0.18, 0.055 }, { 0.06, 0.06, 0.045 }, { -0.02, 0.24, 0.035 }, { 0.3, -0.06, 0.045 } }
		do
			card:Fill(oval(p[1], p[2], p[3], p[3]), k.bread)
		end
		card:Fill(oval(-0.28, 0.02, 0.07, 0.1, 0.4), k.cream)
	end)
end

function Biscuit.pebble(kit: Any): Any
	local list = {}
	for i, mood in { "smile", "oh", "happy", "sulk" } do
		list[i] = flat(kit, "pebble" .. mood, function(card, k)
			card.step = 0.008
			stone(card, k, {
				-0.6,
				0.16,
				-0.36,
				0.02,
				0.4,
				0.02,
				0.62,
				0.2,
				0.56,
				0.62,
				0.22,
				0.94,
				-0.26,
				0.96,
				-0.56,
				0.66,
			})
			local eyes = if mood == "happy" then "happy" elseif mood == "sulk" then "sleep" else "open"
			eye(card, k, -0.2, 0.56, 0.11, eyes, false, 0)
			eye(card, k, 0.2, 0.56, 0.11, eyes, false, 0)
			if mood == "oh" then
				card:Fill(oval(0, 0.3, 0.09, 0.1), k.ink)
			elseif mood == "sulk" then
				card:Line({ { -0.1, 0.27 }, { 0, 0.33 }, { 0.1, 0.27 } }, 0.05, k.ink, 3)
			else
				card:Line({ { -0.11, 0.36 }, { 0, 0.28 }, { 0.11, 0.36 } }, 0.05, k.ink, 3)
			end
		end)
	end
	return Toon.flip(kit, list)
end

function Biscuit.flower(kit: Any): Any
	return flat(kit, "flower", function(card, k)
		local root = k.mix(k.gold, k.bread, 0.6)
		for _, p in
			{
				{ { 0, 0 }, { -0.12, -0.4 }, { -0.42, -0.62 } },
				{ { 0, 0 }, { 0.05, -0.5 }, { -0.03, -0.95 } },
				{ { 0, 0 }, { 0.2, -0.32 }, { 0.46, -0.5 } },
			}
		do
			card:Line(p, { 0.2, 0.14, 0.1 }, k.ink, 3)
			card:Line(p, { 0.1, 0.06, 0.02 }, root, 3)
		end
		local stem = { { 0, 0 }, { 0.1, 0.9 }, { -0.06, 1.8 } }
		card:Line(stem, 0.24, k.ink, 4)
		card:Line(stem, 0.12, k.water, 4)
		for side = -1, 1, 2 do
			local leaf = Brush.smooth(
				{ { 0.06, 0.4 }, { side * 0.5, 0.5 }, { side * 0.86, 0.98 }, { side * 0.34, 0.86 } },
				true,
				3
			)
			card:Rim(leaf, 0.06, k.ink)
			card:Fill(leaf, k.mix(k.water, k.day, if side < 0 then 0.45 else 0.1))
		end
		-- Its head is a small sun, for there is none here.
		for ring = 1, 2 do
			for i = 1, 7 do
				local a = i / 7 * 2 * pi + 0.2
				local petal = oval(-0.06 + cos(a) * 0.42, 2.2 + sin(a) * 0.42, 0.33, 0.2, a)
				if ring == 1 then
					card:Rim(petal, 0.065, k.ink)
				else
					card:Fill(petal, if cos(a) > 0.2 then k.mix(k.glow, k.gold, 0.45) else k.glow)
				end
			end
		end
		card:Fill(oval(-0.06, 2.2, 0.27, 0.27), k.ink)
		card:Fill(oval(-0.06, 2.2, 0.21, 0.21), k.gold)
	end)
end

local function cloud(points: { { number } }): Path
	-- Round heaps along a line: { x, y, r }, from the right to the left; its foot is flat.
	local path: Path = {}
	for _, p in points do
		for i = 0, 4 do
			local a = -0.25 + (pi + 0.5) * i / 4
			table.insert(path, p[1] + cos(a) * p[3])
			table.insert(path, p[2] + sin(a) * p[3])
		end
	end
	return path
end

function Biscuit.puff(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "biscuit.puff" .. (if left then "left" else ""), function(w, c)
		local card, k = Toon.card(w, left), tones(w, c)
		local path = cloud({ { 2.7, 0.3, 0.3 }, { 2.05, 0.6, 0.55 }, { 1.2, 0.5, 0.5 }, { 0.5, 0.25, 0.3 } })
		card:Rim(path, 0.07, k.ink)
		card:Fill(path, k.shade)
		card:Fill(
			cloud({ { 2.5, 0.36, 0.2 }, { 1.9, 0.7, 0.42 }, { 1.1, 0.56, 0.38 }, { 0.5, 0.28, 0.2 } }),
			k.day
		)
		return card.shape
	end, FLAT)
end

local Ring = {}
function Ring:Fade(much: number)
	self.part.Transparency = 0.1 + 0.9 * math.clamp(much, 0, 1)
end
function Biscuit.ring(kit: Any): Any
	local thing = lies(kit, "ring", function(card, k)
		card.step = 0.004
		local path: Path = {}
		for i = 0, 47 do
			local a = i / 48 * 2 * pi
			local r = 0.9 + 0.09 * abs(sin(a * 6)) ^ 0.7
			table.insert(path, cos(a) * r)
			table.insert(path, sin(a) * r)
		end
		card:Ring(path, 0.15, k.shade)
		card:Ring(Toon.grow(path, 0.03), 0.09, k.day)
	end)
	thing.Fade = Ring.Fade
	return thing
end

function Biscuit.crater(kit: Any): Any
	return lies(kit, "crater", function(card, k)
		local path: Path = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * pi
			local r = 0.94 + 0.06 * sin(a * 5 + 1)
			table.insert(path, cos(a) * r)
			table.insert(path, sin(a) * r)
		end
		card:Rim(path, 0.03, k.ink)
		card:Fill(path, k.day)
		card:Fill(oval(0, 0, 0.8, 0.8), k.shade)
		card:Fill(oval(0.12, 0, 0.62, 0.64), k.mix(k.shade, k.day, 0.5))
	end)
end

-- ─── The sun behind it ───────────────────────────────────────────────────────────────

local function gleam(card: Any, k: Any, x: number, y: number, r: number)
	card:Fill(Brush.star(x, y, r, r * 0.2, 4, 45), k.gold)
	card:Fill(Brush.star(x, y, r * 1.5, r * 0.22, 4), k.glow)
	card:Fill(oval(x, y, r * 0.42, r * 0.42), k.glow)
	card:Fill(oval(x, y, r * 0.3, r * 0.3), 0xFFFFFF)
end

function Biscuit.gleam(kit: Any): Any
	return flat(kit, "gleam", function(card, k)
		gleam(card, k, 0, 0, 1)
	end)
end

function Biscuit.sun(kit: Any): Any
	local list = {}
	for i = 1, 2 do
		list[i] = flat(kit, "sun" .. i, function(card, k)
			-- The light streams out in long, uneven petals.
			local path: Path, inner: Path = {}, {}
			local many = 44
			for n = 0, many - 1 do
				local a = n / many * 2 * pi
				local long = 0.16 + 0.13 * sin(a * 3 + 0.8) ^ 2 + 0.09 * abs(sin(a * 5))
				local r = 1.02 + (if n % 2 == 0 then long else long * 0.4)
				table.insert(path, cos(a) * r)
				table.insert(path, sin(a) * r)
				r = 1.02 + (r - 1.02) * 0.45
				table.insert(inner, cos(a) * r)
				table.insert(inner, sin(a) * r)
			end
			card:Fill(path, k.water)
			card:Fill(inner, k.mix(k.glow, k.water, 0.3))
			card:Fill(oval(0, 0, 1.03, 1.03), 0xFFFFFF)
			card:Fill(oval(if i == 2 then -0.02 else 0, 0, 0.99, 0.99), k.mix(k.deep, k.ink, 0.5))
			if i == 2 then
				gleam(card, k, 0.98, 0.16, 0.5)
			end
		end)
	end
	return Toon.flip(kit, list)
end

function Biscuit.cover(kit: Any): Any
	return flat(kit, "cover", function(card, k)
		card.step = 0.002
		card:Fill(oval(0, 0, 1.02, 1.02), k.glow)
		card:Fill(oval(0, 0, 1.005, 1.005), 0xFFFFFF)
		card:Fill(oval(0, 0, 0.995, 0.995), k.night)
		for _, h in
			{
				{ -0.4, 0.2, 0.1 },
				{ 0.36, 0.26, 0.14 },
				{ 0.1, -0.24, 0.08 },
				{ -0.62, -0.16, 0.07 },
				{ 0.62, -0.14, 0.09 },
			}
		do
			hole(card, k, h[1], h[2], h[3], true, 1)
		end
		for _, s in
			{
				{ -0.14, 0.3, 0.03 },
				{ -0.2, -0.08, 0.02 },
				{ 0.44, -0.3, 0.024 },
				{ 0.14, 0.12, 0.018 },
				{ -0.46, -0.32, 0.026 },
			}
		do
			card:Fill(Brush.star(s[1], s[2], s[3], s[3] * 0.36), k.glow)
		end
	end)
end

-- ─── Where it happens ────────────────────────────────────────────────────────────────

local HILLS = {
	{ 128, 12, 5.2 },
	{ 143, 8, 7.4 },
	{ 158, 11, 4 },
	{ 176, 13, 5 },
	{ 193, 9, 3.4 },
	{ 206, 10, 8.4 },
	{ 222, 12, 5.6 },
	{ 236, 9, 6.4 },
}
local function room(kit: Any, bright: boolean): Any
	return Toon.thing(kit, "biscuit.room" .. (if bright then "day" else "night"), function(w, c)
		local k = tones(w, c)
		local mix = k.mix
		local own = Room.new(w, { far = 44 })
		if bright then
			own:Wall({
				{ -4, 0xFFF3C4 },
				{ 0, 0xFFF3C4 },
				{ 10, 0xFFDFC0 },
				{ 26, 0xD8CCFF },
				{ 50, 0x9AA6FF },
				{ 90, 0x7E8CF5 },
			})
			own:Floor({ { 0, 0xFFFFFF }, { 12, 0xFBF7FF }, { 28, 0xE2DCFA }, { 44, 0xFFE9BE } })
		else
			own:Wall({
				{ -4, 0x4A53C4 },
				{ 0, 0x4A53C4 },
				{ 9, 0x3A3FA6 },
				{ 24, 0x2A2A78 },
				{ 50, k.deep },
				{ 90, mix(k.deep, 0x0C0A28, 0.5) },
			})
			own:Floor({ { 0, 0xCFCBF0 }, { 9, 0x9B99DC }, { 24, 0x6A6BC2 }, { 44, 0x4A53C4 } })
		end
		for i = 1, 46 do
			local turn = 112 + (i * 47.3) % 136
			local up = 12 + (i * 31.7) % 52
			local r = 0.3 + 0.34 * ((i * 7) % 5) / 4
			own:Draw(Brush.star(0, 0, r, r * 0.34), turn, up, if bright then 0xFFFFFF else k.glow, 0.8)
		end
		-- Hills of dust, lit from the one side, dark on the other.
		local way = if bright then 1 else -1
		for i, h in HILLS do
			local wide, tall = h[2], h[3]
			local path: Path, light: Path = {}, {}
			for n = 0, 12 do
				local s = n / 12
				local x, y = (2 * s - 1) * wide, tall * sin(pi * s) ^ 0.8 + 0.35 * sin(s * 19 + i)
				table.insert(path, x)
				table.insert(path, if n == 0 or n == 12 then -1 else y)
			end
			local lamp = if bright then 0xFFFDF4 else mix(k.day, k.water, 0.35)
			local dark = if bright then mix(k.day, k.water, 0.5) else mix(k.deep, k.water, 0.42)
			own:Draw(path, h[1], 0.2, dark, 1 + 0.4 * (i % 3))
			for n = 0, 6 do
				local s = n / 12
				local x, y =
					(2 * s - 1) * wide,
					tall * sin(pi * s) ^ 0.8 + 0.35 * sin((if way < 0 then s else 1 - s) * 19 + i)
				table.insert(light, x * -way)
				table.insert(light, if n == 0 then -1 else y)
			end
			for _, p in { { 0.12, 0.62 }, { -0.06, 0.4 }, { 0.1, 0.18 }, { 0, -0.1 } } do
				table.insert(light, p[1] * wide * -way)
				table.insert(light, p[2] * tall)
			end
			own:Draw(light, h[1], 0.2, lamp, 1.2 + 0.4 * (i % 3))
		end
		return own.shape
	end, Room.PLAIN)
end
function Biscuit.night(kit: Any): Any
	return room(kit, false)
end
function Biscuit.day(kit: Any): Any
	return room(kit, true)
end

return Biscuit
