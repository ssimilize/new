--!native
--[[
	Nest: what belongs to "Just Hatched": eggs that are not sure yet, and somebody very large and very soft.

		Nest.egg(kit, how, kind?)      an egg, its foot at 0, 1.7 high. how: "shut" "crack" "peek" "out" "glad" "run1" "run2" "fly1" "fly2", "legs1" "legs2" (shut, but on two legs);
		                              kind 1 to 3 = the pattern on its shell
		Nest.EGG                      the names above in their order, for Toon.flip
		Nest.great(kit) Nest.face(kit, mood) Nest.wing(kit, right?)      the great chick, one unit = half its width, its middle at 0,
		                              its feet at -1.16; its face lies on it; a wing hangs from its shoulder at 0
		Nest.lid(kit, top?)           half of a shell that closes the whole picture; both have the same edge, it is at v = 0
		Nest.half(kit, how)           the shell she comes out of, three studs wide: "front" "back" "top"; "tall" = a back as high
		                              as she is: she stands before it like in a niche
		Nest.shard(kit, kind)         a piece of shell as large as a hand, 1 or 2
		Nest.hole(kit, how)           the wall of the egg from inside, a hole of about one stud: "one" "two" (cracks) "eye" "blink" "glad"
		Nest.shadow(kit)              somebody walks round outside, unit as Nest.great
		Nest.thought(kit)             what it thinks of
		Nest.fluff(kit)               only down, for the end
		Nest.skirt(kit)               the down in front of whoever is sat on, its foot at 0, one unit = half its width
		Nest.fluffy(ru, rv, lobes, deep, thin?) -> path      a soft outline
]]

local Pals = require(script.Parent.Pals)
local Toon = require(script.Parent.Toon)

type Any = any
local Nest = {}
local CARD = { line = 0, tones = false }
local sin, cos, pi, abs = math.sin, math.cos, math.pi, math.abs
local oval = Toon.oval
local smooth = Toon.Brush.smooth

local DOWN, DEEP, PALE = 0xFFDF45, 0xF5B52A, 0xFFF1A0
local SHELL, SHADE = 0xFFFBF4, 0xD8CDF0
local ORANGE = 0xFC8A2A

Nest.EGG = { "shut", "crack", "peek", "out", "glad", "run1", "run2", "fly1", "fly2" }

-- What the spots on a shell are painted with: her own colour, unless that is as white as the shell.
function Nest.colour(w: Any, k: Any): number
	local own = Pals.bright(w, k.main)
	local r, g, b = own // 65536 % 256, own // 256 % 256, own % 256
	return if math.min(r, g, b) > 190 then Pals.bright(w, k.accent) else own
end

function Nest.fluffy(ru: number, rv: number, lobes: number, deep: number, thin: number?): { number }
	local path, n = {}, lobes * 5
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local r = 1 - deep + deep * abs(sin(i / 5 * pi)) ^ 0.7
		table.insert(path, cos(a) * ru * r * (1 - (thin or 0) * sin(a)))
		table.insert(path, sin(a) * rv * r)
	end
	return path
end

-- The edge where a shell breaks: from left to right, up and down
local function edge(from: number, to: number, many: number, high: number, v: number): { number }
	local path = {}
	for i = 0, many do
		table.insert(path, from + (to - from) * i / many)
		table.insert(path, v + (if i % 2 == 0 then -high else high) * (0.75 + 0.25 * sin(i * 2.7)))
	end
	return path
end

-- An egg between two heights (0 its foot, 1.7 its tip), with a broken edge where it is cut
local function shell(low: number?, high: number?): { number }
	local function wide(v: number): number
		local s = v / 1.7
		return 0.66 * math.sqrt(math.max(1 - (2 * s - 1) ^ 2, 0)) * (1.1 - 0.22 * s)
	end
	local path = {}
	local a, b = low or 0, high or 1.7
	for i = 0, 10 do
		local v = a + (b - a) * (0.5 - 0.5 * cos(i / 10 * pi))
		table.insert(path, wide(v))
		table.insert(path, v)
	end
	if high then
		local cut = edge(wide(b), -wide(b), 6, 0.09, b)
		for i = 3, #cut - 2 do
			table.insert(path, cut[i])
		end
	end
	for i = if high then 0 else 1, if low then 10 else 9 do
		local v = b + (a - b) * (0.5 - 0.5 * cos(i / 10 * pi))
		table.insert(path, -wide(v))
		table.insert(path, v)
	end
	if low then
		local cut = edge(-wide(a), wide(a), 6, 0.09, a)
		for i = 3, #cut - 2 do
			table.insert(path, cut[i])
		end
	end
	return path
end

local function pattern(card: Any, w: Any, k: Any, kind: number, up: number?)
	local own = ({ Nest.colour(w, k), 0x8FD8C8, 0xFF9AA8 })[kind]
	local spots = ({
		{ { -0.34, 0.5, 0.13 }, { 0.3, 0.34, 0.1 }, { 0.36, 0.7, 0.08 }, { -0.08, 0.22, 0.08 } },
		{ { 0.36, 0.52, 0.12 }, { -0.36, 0.36, 0.1 }, { 0.02, 0.24, 0.11 }, { -0.34, 0.72, 0.07 } },
		{ { 0, 0.3, 0.12 }, { -0.4, 0.56, 0.1 }, { 0.4, 0.5, 0.11 } },
	})[kind]
	for _, p in spots do
		card:Fill(oval(p[1], p[2] + (up or 0), p[3], p[3]), own)
	end
end

local function toes(card: Any, u: number, v: number, s: number, ink: number)
	for pass = 1, 2 do
		for i = -1, 1 do
			card:Line(
				{ { u, v + 0.05 * s }, { u + i * 0.24 * s, v - 0.12 * s } },
				if pass == 1 then 0.27 * s else 0.13 * s,
				if pass == 1 then ink else ORANGE,
				1
			)
		end
	end
end

-- The head of a chick with its beak, its middle at y
local function chick(card: Any, w: Any, k: Any, y: number, s: number, mood: string)
	Pals.head(card, w, { kind = "chick", y = y, size = s, mood = mood, coat = DOWN, ink = k.ink })
end

function Nest.egg(kit: Any, how: string, kind: number?): Any
	local own = kind or 1
	return Toon.thing(kit, "nest.egg" .. how .. own, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local up = 0
		local legs = how == "legs1" or how == "legs2"
		if how == "run1" or how == "run2" or legs then
			-- Two legs have come through the bottom.
			local q = if how == "run1" or how == "legs1" then 1 else -1
			up = 0.34
			for side = -1, 1, 2 do
				local lift = if side == q then 0.2 else 0
				card:Line({ { side * 0.2, 0.5 }, { side * 0.24, 0.1 + lift } }, 0.2, k.ink, 1)
				card:Line({ { side * 0.2, 0.5 }, { side * 0.24, 0.1 + lift } }, 0.09, ORANGE, 1)
				toes(card, side * 0.24, 0.1 + lift, 0.8, k.ink)
			end
		elseif how == "fly1" or how == "fly2" then
			local q = if how == "fly1" then 0.34 else -0.3
			for side = -1, 1, 2 do
				local wing = smooth({
					{ side * 0.44, 0.92 },
					{ side * 0.8, 1.0 + q },
					{ side * 1.12, 0.86 + q * 1.5 },
					{ side * 0.98, 0.62 + q },
					{ side * 0.5, 0.56 },
				}, true, 3)
				card:Rim(wing, 0.08, k.ink)
				card:Fill(wing, DOWN)
			end
		end
		local function piece(path: { number })
			for i = 2, #path, 2 do
				path[i] += up
			end
			card:Rim(path, 0.085, k.ink)
			card:Fill(path, SHADE)
		end
		local function light(low: number, high: number)
			card:Fill(
				oval(
					-0.07,
					up + (low + high) / 2 + 0.03,
					0.5 * (if high < 1.7 then 1 else 0.86),
					(high - low) * 0.42
				),
				SHELL
			)
		end
		if how == "shut" or how == "crack" or legs then
			piece(shell())
			card:Fill(oval(-0.05, 0.82 + up, 0.53, 0.72), SHELL)
			pattern(card, w, k, own, up)
			card:Fill(oval(-0.3, 1.24 + up, 0.07, 0.15, -0.4), 0xFFFFFF)
			if how == "crack" then
				card:Line({
					{ -0.5, 0.98 },
					{ -0.3, 1.12 },
					{ -0.14, 0.94 },
					{ 0.06, 1.12 },
					{ 0.24, 0.96 },
					{ 0.46, 1.08 },
				}, 0.07, k.ink, 1)
				card:Line({ { 0.06, 1.12 }, { 0.12, 1.34 } }, 0.05, k.ink, 1)
			end
			return card.shape
		end
		local peek = how == "peek"
		if not peek then
			chick(
				card,
				w,
				k,
				1.27 + up,
				0.54,
				if how == "out" then "oh" elseif how == "glad" then "happy" else "open"
			)
		else
			-- Dark inside, and somebody.
			local gap = oval(0, 1.12, 0.52, 0.42)
			card:Rim(gap, 0.08, k.ink)
			card:Fill(gap, 0x4A3358)
			for side = -1, 1, 2 do
				card:Fill(oval(side * 0.18, 1.14, 0.14, 0.17), 0xFFFFFF)
				card:Fill(oval(side * 0.18 + 0.03, 1.12, 0.08, 0.11), k.ink)
			end
		end
		piece(shell(nil, 0.88))
		light(0.05, 0.84)
		pattern(card, w, k, own, up)
		-- The lid is a hat now.
		local lift, turn = if peek then 0.36 else 0.76, if peek then 0.12 else -0.24
		local hat = shell(1.0, nil)
		local cu, cv = cos(turn), sin(turn)
		for i = 1, #hat, 2 do
			local u, v = hat[i] * 0.98, hat[i + 1] - 1.2
			hat[i], hat[i + 1] = u * cu - v * cv, 1.2 + lift + u * cv + v * cu
		end
		piece(hat)
		card:Fill(oval(-0.09, 1.38 + lift + up, 0.32, 0.17, turn), SHELL)
		return card.shape
	end, CARD)
end

-- ─── The great one ───────────────────────────────────────────────────────────────────

function Nest.great(kit: Any): Any
	return Toon.thing(kit, "nest.great", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for side = -1, 1, 2 do
			toes(card, side * 0.42, -1.04, 1.1, k.ink)
		end
		-- Three feathers that will never lie down.
		for i, p in { { -0.2, 1.36, -0.1 }, { 0.06, 1.5, 0.02 }, { 0.3, 1.34, 0.12 } } do
			card:Line({ { p[3], 0.9 }, { p[1] * 0.7, 1.16 }, { p[1], p[2] } }, { 0.3, 0.24, 0.06 }, k.ink, 3)
			card:Line(
				{ { p[3], 0.9 }, { p[1] * 0.7, 1.16 }, { p[1], p[2] - 0.03 } },
				{ 0.2, 0.14, 0.02 },
				if i == 2 then DOWN else DEEP,
				3
			)
		end
		local body = Nest.fluffy(1, 1.08, 17, 0.07, 0.1)
		card:Rim(body, 0.045, k.ink)
		card:Fill(body, DEEP)
		local lit = Nest.fluffy(0.93, 0.98, 15, 0.07, 0.1)
		for i = 1, #lit, 2 do
			lit[i], lit[i + 1] = lit[i] - 0.02, lit[i + 1] + 0.05
		end
		card:Fill(lit, DOWN)
		local belly = Nest.fluffy(0.6, 0.46, 11, 0.09)
		for i = 2, #belly, 2 do
			belly[i] -= 0.5
		end
		card:Fill(belly, PALE)
		-- Down that sticks out here and there.
		for _, p in
			{
				{ -0.62, 0.02, 0.5 },
				{ 0.66, -0.1, -0.5 },
				{ -0.5, -0.78, 0.3 },
				{ 0.46, -0.84, -0.3 },
				{ 0, -0.36, 0 },
				{ -0.24, -0.6, 0.1 },
				{ 0.26, -0.58, -0.1 },
			}
		do
			for q = -1, 1, 2 do
				card:Line(
					{ { p[1] + q * 0.09, p[2] + 0.05 }, { p[1] + p[3] * 0.06, p[2] - 0.04 } },
					{ 0.05, 0.02 },
					DEEP,
					1
				)
			end
		end
		card:Fill(oval(-0.52, 0.72, 0.17, 0.07, 0.7), PALE)
		return card.shape
	end, CARD)
end

function Nest.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "nest.face" .. mood, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		Pals.face(card, w, { y = 0.42, size = 0.68, mood = mood, ink = k.ink })
		local open = mood == "open" or mood == "happy" or mood == "oh"
		if open then
			card:Fill(oval(0, 0.1, 0.18, 0.15), k.ink)
			card:Fill(oval(0, 0.1, 0.14, 0.11), 0xD9452E)
			card:Fill(oval(0, 0.04, 0.09, 0.05), 0xFF9AA0)
		end
		local beak = smooth({ { -0.27, 0.23 }, { 0, 0.36 }, { 0.27, 0.23 }, { 0, 0.13 } }, true, 3)
		card:Rim(beak, 0.04, k.ink)
		card:Fill(beak, ORANGE)
		card:Fill(oval(-0.05, 0.28, 0.1, 0.03), 0xFFC07A)
		return card.shape
	end, CARD)
end

function Nest.wing(kit: Any, right: boolean?): Any
	return Toon.thing(kit, "nest.wing" .. (if right then 1 else 0), function(w, c)
		local card, k = Toon.card(w, right), Pals.colours(w, c)
		local wing = smooth({
			{ 0.16, 0.06 },
			{ -0.18, 0.1 },
			{ -0.34, -0.2 },
			{ -0.42, -0.56 },
			{ -0.24, -0.5 },
			{ -0.2, -0.74 },
			{ -0.04, -0.58 },
			{ 0.08, -0.72 },
			{ 0.14, -0.46 },
			{ 0.2, -0.2 },
		}, true, 3)
		card:Rim(wing, 0.045, k.ink)
		card:Fill(wing, DEEP)
		local lit = Toon.grow(wing, -0.055)
		card:Fill(lit, DOWN)
		return card.shape
	end, CARD)
end

function Nest.shadow(kit: Any): Any
	return Toon.thing(kit, "nest.shadow", function(w, _c)
		local card = Toon.card(w)
		local own = 0xB4511C
		card:Fill(Nest.fluffy(1, 1.08, 17, 0.07, 0.1), own)
		for _, p in { { -0.2, 1.36 }, { 0.06, 1.5 }, { 0.3, 1.34 } } do
			card:Line({ { p[1] * 0.5, 0.9 }, { p[1], p[2] } }, { 0.26, 0.05 }, own, 1)
		end
		card:Fill({ -0.86, 0.5, -0.86, 0.12, -1.34, 0.24 }, own)
		return card.shape
	end, CARD)
end

function Nest.thought(kit: Any): Any
	return Toon.thing(kit, "nest.thought", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(oval(-1.06, -1.0, 0.16, 0.14), k.ink)
		card:Fill(oval(-1.06, -1.0, 0.1, 0.08), 0xFFFFFF)
		card:Fill(oval(-0.76, -0.74, 0.25, 0.21), k.ink)
		card:Fill(oval(-0.76, -0.74, 0.18, 0.14), 0xFFFFFF)
		local cloud = Nest.fluffy(1.06, 0.86, 8, 0.16)
		card:Rim(cloud, 0.08, k.ink)
		card:Fill(cloud, 0xFFFFFF)
		-- An egg, and somebody on it.
		local own = oval(0, -0.3, 0.3, 0.36)
		card:Rim(own, 0.05, k.ink)
		card:Fill(own, SHELL)
		card:Fill(oval(-0.08, -0.34, 0.07, 0.07), Nest.colour(w, k))
		card:Fill(oval(0.12, -0.44, 0.06, 0.06), Nest.colour(w, k))
		local top = Nest.fluffy(0.46, 0.36, 9, 0.12)
		for i = 2, #top, 2 do
			top[i] += 0.2
		end
		card:Rim(top, 0.05, k.ink)
		card:Fill(top, DOWN)
		Pals.face(card, w, { y = 0.28, size = 0.32, mood = "sleep", ink = k.ink })
		card:Fill(oval(0, 0.17, 0.1, 0.05), ORANGE)
		return card.shape
	end, CARD)
end

function Nest.skirt(kit: Any): Any
	return Toon.thing(kit, "nest.skirt", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		-- Broad and flat below, like whatever sits.
		local function heap(ru: number, high: number, low: number): { number }
			local path = {}
			for i = 0, 79 do
				local a = i / 80 * 2 * pi
				local r = 0.93 + 0.07 * abs(sin(i / 5 * pi)) ^ 0.7
				local v = sin(a)
				table.insert(path, cos(a) * ru * r)
				table.insert(path, if v > 0 then v ^ 0.62 * high * r else -((-v) ^ 0.45) * low * r)
			end
			return path
		end
		local own = heap(1, 0.62, 0.3)
		card:Rim(own, 0.035, k.ink)
		card:Fill(own, DEEP)
		card:Fill(heap(0.95, 0.575, 0.22), DOWN)
		card:Fill(heap(0.6, 0.44, 0.14), PALE)
		for i = 0, 8 do
			local u, v = -0.56 + (i % 5) * 0.28 + 0.14 * (i // 5), 0.3 - 0.22 * (i // 5)
			for q = -1, 1, 2 do
				card:Line({ { u + q * 0.05, v + 0.03 }, { u, v - 0.025 } }, { 0.024, 0.01 }, DEEP, 1)
			end
		end
		return card.shape
	end, CARD)
end

function Nest.fluff(kit: Any): Any
	return Toon.thing(kit, "nest.fluff", function(w, _c)
		local card = Toon.card(w)
		local edge = {}
		for i = 0, 40 do
			table.insert(edge, -3 + 6 * i / 40)
			table.insert(edge, -1.7 + 0.13 * abs(sin(i / 4 * pi)) ^ 0.7 * -1)
		end
		local all = table.clone(edge)
		for _, p in { 3, 2.4, -3, 2.4 } do
			table.insert(all, p)
		end
		card:Rim(all, 0.05, 0x7A4A1E)
		card:Fill(all, PALE)
		for i = 0, 34 do
			local u, v = -2.4 + (i % 7) * 0.8 + 0.4 * (i // 7 % 2), -1.3 + 0.62 * (i // 7)
			for q = -1, 1, 2 do
				card:Line({ { u + q * 0.13, v + 0.08 }, { u, v - 0.06 } }, { 0.06, 0.02 }, DEEP, 1)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── Shells ──────────────────────────────────────────────────────────────────────────

function Nest.lid(kit: Any, top: boolean?): Any
	return Toon.thing(kit, "nest.lid" .. (if top then 1 else 0), function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local cut = edge(-3, 3, 16, 0.17, 0)
		local way = if top then 1 else -1
		local half = table.clone(cut)
		for _, p in { 3, way * 2.6, -3, way * 2.6 } do
			table.insert(half, p)
		end
		card:Rim(half, 0.035, k.ink)
		card:Fill(half, SHADE)
		local lit = table.clone(cut)
		for i = 2, #lit, 2 do
			lit[i] += way * 0.09
		end
		for _, p in { 3, way * 2.6, -3, way * 2.6 } do
			table.insert(lit, p)
		end
		card:Fill(lit, SHELL)
		for i = 0, 6 do
			local r = 0.13 + 0.09 * abs(sin(i * 2.1))
			card:Fill(
				oval(-1.8 + i * 0.6, way * (0.62 + 0.3 * sin(i * 1.9)), r, r),
				if i % 2 == 0 then Nest.colour(w, k) else 0x8FD8C8
			)
		end
		return card.shape
	end, CARD)
end

function Nest.half(kit: Any, how: string): Any
	return Toon.thing(kit, "nest.half" .. how, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		if how == "back" then
			-- The inside of the far side.
			local path = edge(-1.5, 1.5, 8, 0.16, 1.75)
			for i = 0, 6 do
				local a = i / 6 * pi
				table.insert(path, 1.5 * cos(a))
				table.insert(path, 1.3 - 0.5 * sin(a))
			end
			card:Rim(path, 0.1, k.ink)
			card:Fill(path, 0xC9B9E6)
			return card.shape
		end
		if how == "tall" then
			-- Lilac behind yellow: before this she is seen from everywhere.
			local function wide(v: number): number
				local s = if v > 1.35 then (v - 1.35) / 2.6 else (1.35 - v) / 1.1
				return 1.58 * math.sqrt(math.max(1 - s * s, 0))
			end
			local path = edge(-wide(3.1), wide(3.1), 7, 0.22, 3.2)
			for n = 1, 15 do
				-- Down on the right, up on the left.
				local v = if n < 8 then 3.1 - 2.8 * n / 8 else 3.1 - 2.8 * (16 - n) / 8
				if n ~= 8 then
					table.insert(path, (if n < 8 then 1 else -1) * wide(v))
					table.insert(path, v)
				else
					table.insert(path, 0)
					table.insert(path, 0.25)
				end
			end
			card:Rim(path, 0.1, k.ink)
			card:Fill(path, 0xA48FD6)
			card:Fill(oval(0, 1.75, 1.22, 1.3), 0xBBA8E6)
			card:Fill(oval(0, 1.7, 0.86, 1.0), 0xD6C8F6)
			return card.shape
		end
		local top = how == "top"
		local path = edge(-1.55, 1.55, 8, 0.18, if top then 0 else 1.5)
		for i = 1, 11 do
			local a = i / 12 * pi
			table.insert(path, 1.55 * cos(a))
			table.insert(path, if top then 1.9 * sin(a) else 1.45 * (1 - sin(a) ^ 0.8))
		end
		card:Rim(path, 0.1, k.ink)
		card:Fill(path, SHADE)
		card:Fill(oval(-0.12, if top then 0.78 else 0.8, 1.22, if top then 0.62 else 0.56), SHELL)
		for i, p in
			if top
				then { { -0.6, 0.9, 0.24 }, { 0.5, 1.2, 0.18 }, { 0.8, 0.5, 0.22 } }
				else { { -0.8, 0.9, 0.24 }, { 0.2, 0.5, 0.2 }, { 0.9, 0.96, 0.22 }, { -0.1, 1.12, 0.14 } }
		do
			card:Fill(oval(p[1], p[2], p[3], p[3]), if i % 2 == 0 then 0x8FD8C8 else Nest.colour(w, k))
		end
		return card.shape
	end, CARD)
end

function Nest.shard(kit: Any, kind: number): Any
	return Toon.thing(kit, "nest.shard" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = if kind == 1
			then { -0.5, -0.3, 0.1, -0.52, 0.56, 0.02, 0.2, 0.5, -0.16, 0.2, -0.42, 0.34 }
			else { -0.46, -0.16, 0.06, -0.44, 0.5, -0.2, 0.3, 0.42, -0.1, 0.5 }
		card:Rim(path, 0.09, k.ink)
		card:Fill(path, SHADE)
		card:Fill(Toon.grow(path, -0.09), SHELL)
		card:Fill(oval(0.08, -0.06, 0.15, 0.15), if kind == 1 then Nest.colour(w, k) else 0x8FD8C8)
		return card.shape
	end, CARD)
end

function Nest.hole(kit: Any, how: string): Any
	return Toon.thing(kit, "nest.hole" .. how, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local LIGHT = 0xFFF6C8
		if how == "one" or how == "two" then
			local much = if how == "one" then 1 else 2
			local arms = {
				{ { 0, 0 }, { 0.3, 0.16 }, { 0.36, 0.44 }, { 0.62, 0.6 } },
				{ { 0, 0 }, { -0.26, 0.24 }, { -0.5, 0.2 }, { -0.7, 0.46 } },
				{ { 0, 0 }, { 0.06, -0.3 }, { -0.12, -0.52 }, { 0.02, -0.8 } },
				{ { 0, 0 }, { 0.34, -0.12 }, { 0.6, -0.3 }, { 0.9, -0.26 } },
				{ { 0, 0 }, { -0.3, -0.14 }, { -0.56, -0.4 }, { -0.86, -0.36 } },
				{ { 0, 0 }, { 0.02, 0.34 }, { 0.16, 0.6 }, { 0.06, 0.92 } },
			}
			for pass = 1, 2 do
				for i, arm in arms do
					if i <= much * 3 then
						local q = 0.4 + 0.3 * much
						local points = {}
						for j, p in arm do
							points[j] = { p[1] * q, p[2] * q }
						end
						card:Line(
							points,
							if pass == 1 then { 0.2, 0.12, 0.05 } else { 0.11, 0.05, 0.01 },
							if pass == 1 then 0x8A3A14 else LIGHT,
							1
						)
					end
				end
			end
			return card.shape
		end
		local path = {}
		for i = 0, 17 do
			local a = i / 18 * 2 * pi
			local r = (if i % 2 == 0 then 1.02 else 0.84) + 0.06 * sin(i * 2.3)
			table.insert(path, cos(a) * r)
			table.insert(path, sin(a) * r)
		end
		card:Rim(path, 0.13, 0x8A3A14)
		card:Rim(path, 0.06, SHELL)
		card:Fill(path, 0xBFE8FF)
		-- As much of somebody as goes into it: mostly eye.
		local down = {}
		for i = 1, #path do
			down[i] = path[i] * 0.94
		end
		card:Fill(down, DOWN)
		card:Fill(oval(-0.44, -0.52, 0.24, 0.13, 0.3), 0xFF9AA8)
		if how == "eye" then
			card:Fill(oval(0.02, 0.08, 0.44, 0.56), k.ink)
			card:Fill(oval(0.02, -0.12, 0.3, 0.28), 0x7A4426)
			card:Fill(oval(-0.12, 0.3, 0.17, 0.2), 0xFFFFFF)
			card:Fill(oval(0.2, -0.08, 0.08, 0.09), 0xFFFFFF)
		elseif how == "blink" then
			card:Line({ { -0.44, 0.1 }, { 0, -0.12 }, { 0.46, 0.1 } }, { 0.09, 0.14, 0.09 }, k.ink, 4)
		else
			card:Line({ { -0.44, -0.08 }, { 0, 0.34 }, { 0.46, -0.08 } }, { 0.09, 0.15, 0.09 }, k.ink, 4)
		end
		return card.shape
	end, CARD)
end

return Nest
