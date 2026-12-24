--!native
--[[
	Toast: a toaster one can sit in, and who else has breakfast (set toasted).

		Toast.slice(kit, tone 1..4, mood, step 0|1|2) -> thing    a slice of bread with a face, stands on the origin, 2.4 high,
		                                    1.05 to each side; pale, golden, brown, coal; step 0 = without legs. Moods of Pals
		Toast.towel(kit) -> thing           folded, lies on a head: its lower edge at the origin, 0.6 to each side
		Toast.butter(kit, mood, step 1|2) -> thing      a pat of butter on legs, 1.2 high: "smile" "wink" "shy" "oh" "flat" (a puddle)
		Toast.egg(kit, mood, step 1|2) -> thing         a fried egg on legs, 1.4 high
		Toast.toaster(kit, mood) -> thing   chrome, stands on the origin, 4.4 to each side, 5 high; its slot is the upper edge
		Toast.slot(kit) -> thing            the dark slot behind who sits in it, same origin
		Toast.lever(kit) -> thing           its handle, the origin at its middle, 0.8 to each side
		Toast.dial(kit), Toast.hand(kit)    from a snowflake to a flame, 1 to each side; the hand points up
		Toast.sun(kit, mood) -> thing       the egg in the sky, its yolk one unit: "cool" with dark glasses, "wink"
		Toast.wing(kit, side) -> thing      three slices as one wing: from the origin to the right (-1: left), 5.4 long, butter on it
		Toast.cakes(kit) -> thing           pancakes with syrup, two units to each side
		Toast.plate(kit) -> thing           4 to each side, its surface at the origin
		Toast.bite(kit) -> thing            what a bite leaves, one unit round (Reel:Over)
		Toast.room(kit, 1..4) -> thing      Room: 1 the kitchen in the morning, 2 inside, warm, 3 inside, far too hot, 4 the sky of
		                                    all breakfasts
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, min, rad = math.sin, math.cos, math.pi, math.floor, math.min, math.rad
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Toast = {}

local function colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = 0x3A1C22,
		main = c.main,
		crumb = 0xFFEFC4,
		crust = 0xD98A3C,
		gold = 0xFFC247,
		butter = 0xFFE45E,
		cream = 0xFFFBE4,
		chrome = 0xC6D4E6,
		light = 0xF4FAFF,
		steel = 0x8A9CBC,
		dark = 0x4C5A80,
		red = 0xFF5A48,
		hot = 0xFF8A2A,
		mint = 0x9FE3D2,
		syrup = 0xB8561E,
		mix = mix,
	}
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 33.9 + n * 71.7) * 9241.3
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "toast." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, colours(w, c), w)
		return card.shape
	end, CARD)
end
local function rim(card: Any, k: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, k.ink)
	card:Fill(path, colour)
end

-- The outline of a slice, one unit to each side, 2.2 high, its foot at v.
local function bread(u: number, v: number, s: number, turn: number?): { number }
	local points = {
		{ -0.82, 0.04 },
		{ 0, 0 },
		{ 0.82, 0.04 },
		{ 0.86, 0.7 },
		{ 0.84, 1.2 },
		{ 1.02, 1.55 },
		{ 0.9, 2.0 },
		{ 0.45, 2.18 },
		{ 0, 2.2 },
		{ -0.45, 2.18 },
		{ -0.9, 2.0 },
		{ -1.02, 1.55 },
		{ -0.84, 1.2 },
		{ -0.86, 0.7 },
	}
	local a, b = cos(turn or 0), sin(turn or 0)
	for i, p in points do
		points[i] = { u + s * (p[1] * a - p[2] * b), v + s * (p[1] * b + p[2] * a) }
	end
	return soft(points, 3)
end

local TONES = {
	{ 0xF2C98A, 0xFFF6DC, 0xFBE4B8 },
	{ 0xC8752C, 0xFFD27A, 0xF2B04E },
	{ 0x8A4420, 0xD98A45, 0xB8682E },
	{ 0x2A2028, 0x4A3A44, 0x382C36 },
}

function Toast.slice(kit: Any, tone: number, mood: string, step: number): Any
	return make(kit, "slice" .. tone .. mood .. step, function(card, k, w)
		local t = TONES[tone]
		local up = if step > 0 then 0.3 else 0
		if step > 0 then
			for side = -1, 1, 2 do
				local lift = if (side < 0) == (step == 1) then 0.14 else 0
				card:Line({ { side * 0.32, 0.5 }, { side * 0.36, 0.1 + lift } }, 0.13, k.ink, 1)
				card:Fill(oval(side * 0.42, 0.08 + lift, 0.2, 0.1), k.ink)
			end
		end
		local path = bread(0, up, 1)
		card:Rim(path, 0.1, k.ink)
		card:Fill(path, t[1])
		card:Fill(bread(0, up + 0.13, 0.87), t[2])
		card:Fill(bread(0.03, up + 0.16, 0.8), k.mix(t[2], t[3], 0.35))
		card:Fill(bread(-0.03, up + 0.2, 0.76), t[2])
		for i = 1, 9 do
			local u, v = 1.4 * (hash(i, 1) - 0.5), up + 0.35 + 1.5 * hash(i, 2)
			card:Fill(oval(u, v, 0.035 + 0.04 * hash(i, 3), 0.03), t[3])
		end
		Pals.face(
			card,
			w,
			{ x = 0, y = up + 1.22, size = 0.84, mood = mood, ink = if tone == 4 then 0xFFE9C8 else k.ink }
		)
	end)
end

function Toast.towel(kit: Any): Any
	return make(kit, "towel", function(card, k)
		rim(card, k, Pals.box(-0.62, 0, 0.62, 0.3, 0.13), 0xFFFFFF)
		rim(card, k, Pals.box(-0.55, 0.22, 0.55, 0.5, 0.13), 0xFFFFFF)
		card:Fill(box(-0.42, 0.28, -0.26, 0.46), k.mint)
		card:Fill(box(-0.18, 0.28, -0.1, 0.46), k.mint)
		card:Fill(box(-0.5, 0.05, -0.3, 0.2), k.mint)
	end)
end

function Toast.butter(kit: Any, mood: string, step: number): Any
	return make(kit, "butter" .. mood .. step, function(card, k, w)
		if mood == "flat" then
			-- It loved too much.
			local path = soft({
				{ -0.95, 0.12 },
				{ -0.7, 0.34 },
				{ -0.35, 0.36 },
				{ -0.1, 0.62 },
				{ 0.3, 0.6 },
				{ 0.5, 0.32 },
				{ 0.9, 0.26 },
				{ 1.0, 0.08 },
				{ 0.4, 0.0 },
				{ -0.5, 0.0 },
			}, 4)
			rim(card, k, path, k.butter)
			card:Fill(oval(-0.4, 0.24, 0.18, 0.05), k.cream)
			for side = -1, 1, 2 do
				local u = 0.1 + side * 0.17
				card:Line({ { u - 0.09, 0.34 }, { u, 0.42 }, { u + 0.09, 0.34 } }, 0.05, k.ink, 3)
			end
			card:Line({ { 0, 0.2 }, { 0.1, 0.15 }, { 0.2, 0.2 } }, 0.05, k.ink, 3)
			return
		end
		for side = -1, 1, 2 do
			local lift = if (side < 0) == (step == 1) then 0.12 else 0
			card:Line({ { side * 0.26, 0.4 }, { side * 0.28, 0.08 + lift } }, 0.12, k.ink, 1)
			card:Fill(oval(side * 0.33, 0.07 + lift, 0.17, 0.09), k.ink)
		end
		-- A block seen a little from above.
		local top = { -0.62, 0.86, 0.46, 0.86, 0.68, 1.12, -0.38, 1.12 }
		local side = { 0.46, 0.3, 0.68, 0.52, 0.68, 1.12, 0.46, 0.86 }
		local front = box(-0.62, 0.3, 0.46, 0.86)
		card:Rim({ -0.62, 0.3, 0.46, 0.3, 0.68, 0.52, 0.68, 1.12, -0.38, 1.12, -0.62, 0.86 }, 0.08, k.ink)
		card:Fill(top, k.cream)
		card:Fill(side, 0xF2BE3A)
		card:Fill(front, k.butter)
		card:Fill(box(-0.62, 0.78, 0.46, 0.86), k.cream)
		Pals.face(card, w, { x = -0.08, y = 0.62, size = 0.46, mood = mood, ink = k.ink })
	end)
end

local function white(s: number, u: number, v: number): { number }
	local points = {}
	for i = 0, 10 do
		local a = i / 11 * 2 * pi
		local r = s * (1 + 0.16 * sin(i * 2.7 + 0.5) + 0.06 * sin(i * 5.1))
		table.insert(points, { u + r * 1.14 * cos(a), v + r * 0.92 * sin(a) })
	end
	return soft(points, 5)
end

function Toast.egg(kit: Any, mood: string, step: number): Any
	return make(kit, "egg" .. mood .. step, function(card, k, w)
		for side = -1, 1, 2 do
			local lift = if (side < 0) == (step == 1) then 0.12 else 0
			card:Line({ { side * 0.24, 0.4 }, { side * 0.27, 0.08 + lift } }, 0.12, k.ink, 1)
			card:Fill(oval(side * 0.33, 0.07 + lift, 0.17, 0.09), k.ink)
		end
		local path = white(0.68, 0, 0.82)
		card:Rim(path, 0.09, k.ink)
		card:Fill(path, 0xFFFFFF)
		card:Fill(white(0.57, 0.03, 0.8), 0xF6F0E6)
		card:Fill(white(0.55, -0.02, 0.84), 0xFFFFFF)
		card:Fill(oval(0, 0.84, 0.42, 0.4), k.ink)
		card:Fill(oval(0, 0.84, 0.36, 0.34), 0xFFB82E)
		card:Fill(oval(-0.04, 0.88, 0.29, 0.27), 0xFFCF4A)
		card:Fill(oval(-0.16, 1.02, 0.08, 0.05, 0.6), 0xFFFFFF)
		Pals.face(card, w, { x = 0, y = 0.86, size = 0.36, mood = mood, ink = k.ink })
	end)
end

-- ─── The toaster ─────────────────────────────────────────────────────────────────────

function Toast.toaster(kit: Any, mood: string): Any
	return make(kit, "toaster" .. mood, function(card, k, w)
		for side = -1, 1, 2 do
			rim(card, k, Pals.box(side * 3.1 - 0.5, 0, side * 3.1 + 0.5, 0.5, 0.15), k.dark, 0.14)
		end
		local path = soft({
			{ -4.36, 1.0 },
			{ -4.1, 0.5 },
			{ -3.5, 0.32 },
			{ 0, 0.32 },
			{ 3.5, 0.32 },
			{ 4.1, 0.5 },
			{ 4.36, 1.0 },
			{ 4.4, 1.8 },
			{ 4.35, 3.6 },
			{ 4.0, 4.6 },
			{ 3.2, 5.0 },
			{ -3.2, 5.0 },
			{ -4.0, 4.6 },
			{ -4.35, 3.6 },
			{ -4.4, 1.8 },
		}, 5)
		card:Rim(path, 0.17, k.ink)
		card:Fill(path, k.chrome)
		-- Chrome is stripes.
		card:Fill(
			soft(
				{ { -4.1, 1.2 }, { -3.7, 1.0 }, { -3.6, 3.6 }, { -3.2, 4.6 }, { -3.7, 4.4 }, { -4.1, 3.4 } },
				4
			),
			k.light
		)
		card:Fill(box(-3.3, 1.1, -3.05, 4.3), k.light)
		card:Fill(
			soft({ { 4.25, 1.4 }, { 3.7, 0.9 }, { 3.8, 3.4 }, { 3.4, 4.7 }, { 4.05, 4.2 }, { 4.28, 3.2 } }, 4),
			k.steel
		)
		card:Fill(box(-4.05, 0.62, 4.05, 1.0), k.steel)
		card:Fill(box(-3.95, 0.86, 3.95, 0.95), k.light)
		-- The rim of the slot.
		rim(card, k, Pals.box(-3.3, 4.62, 3.3, 5.05, 0.2), k.light, 0.13)
		card:Fill(box(-3.1, 4.72, 3.1, 4.82), k.steel)
		-- Where the lever goes.
		rim(card, k, Pals.box(3.16, 1.5, 3.5, 4.2, 0.15), k.dark, 0.1)
		-- Its face: a door for the crumbs.
		local ink = k.ink
		Pals.face(card, w, { x = -0.2, y = 2.75, size = 2.3, mood = mood, ink = ink })
	end)
end

function Toast.slot(kit: Any): Any
	return make(kit, "slot", function(card, k)
		card:Fill(Pals.box(-3.3, 4.4, 3.3, 5.55, 0.3), k.ink)
		card:Fill(Pals.box(-3.16, 4.5, 3.16, 5.42, 0.25), 0x7A2A20)
		card:Fill(Pals.box(-3.0, 4.5, 3.0, 5.1, 0.2), k.red)
	end)
end

function Toast.lever(kit: Any): Any
	return make(kit, "lever", function(card, k)
		rim(card, k, Pals.box(-0.72, -0.26, 0.72, 0.26, 0.2), k.red, 0.12)
		card:Fill(Pals.box(-0.56, 0.04, 0.56, 0.18, 0.07), 0xFFB0A0)
	end)
end

function Toast.dial(kit: Any): Any
	return make(kit, "dial", function(card, k)
		card:Fill(oval(0, 0, 1.0, 1.0), k.ink)
		card:Fill(oval(0, 0, 0.93, 0.93), k.chrome)
		card:Fill(oval(-0.03, 0.04, 0.87, 0.87), k.light)
		card:Fill(oval(0, 0, 0.84, 0.84), k.ink)
		card:Fill(oval(0, 0, 0.79, 0.79), k.cream)
		for i = 0, 8 do
			local s = i / 8
			local a = rad(210 - 240 * s)
			card:Fill(
				oval(0.62 * cos(a), 0.62 * sin(a), 0.045 + 0.05 * s, 0.045 + 0.05 * s),
				if s < 0.5 then k.mix(0x6AC8F0, k.gold, s * 2) else k.mix(k.gold, 0xF03A2A, s * 2 - 1)
			)
		end
		-- Cold: one star; hot: a flame that means it.
		card:Fill(Brush.star(-0.42, -0.62, 0.11, 0.3, 6), 0x6AC8F0)
		local flame = Toon.flame(0.05, 0.36, 0.3)
		for i = 1, #flame, 2 do
			flame[i] += 0.42
			flame[i + 1] -= 0.76
		end
		card:Rim(flame, 0.04, k.ink)
		card:Fill(flame, 0xF03A2A)
	end)
end

function Toast.hand(kit: Any): Any
	return make(kit, "hand", function(card, k)
		card:Fill(oval(0, 0, 0.36, 0.36), k.ink)
		card:Fill({ -0.17, 0, 0.17, 0, 0.05, 0.58, -0.05, 0.58 }, k.ink)
		card:Fill(oval(0, 0, 0.3, 0.3), k.red)
		card:Fill({ -0.11, 0, 0.11, 0, 0.0, 0.5 }, k.red)
		card:Fill(oval(-0.08, 0.08, 0.11, 0.09), 0xFFB0A0)
	end)
end

-- ─── Heaven ──────────────────────────────────────────────────────────────────────────

function Toast.sun(kit: Any, mood: string): Any
	return make(kit, "sun" .. mood, function(card, k)
		local path = white(1.75, 0, 0)
		card:Rim(path, 0.1, k.ink)
		card:Fill(path, 0xFFFFFF)
		card:Fill(white(1.6, 0.06, -0.06), 0xFFF0DC)
		card:Fill(white(1.56, -0.04, 0.05), 0xFFFFFF)
		card:Fill(oval(0, 0, 1.08, 1.05), k.ink)
		card:Fill(oval(0, 0, 1.0, 0.97), 0xFFA91E)
		card:Fill(oval(-0.05, 0.06, 0.9, 0.87), 0xFFC22E)
		card:Fill(oval(-0.12, 0.14, 0.74, 0.7), 0xFFD54E)
		card:Fill(oval(-0.52, 0.56, 0.2, 0.11, 0.7), 0xFFFFFF)
		if mood == "cool" then
			card:Line({ { -0.86, 0.26 }, { 0.86, 0.26 } }, 0.1, k.ink, 1)
			for side = -1, 1, 2 do
				local glass = soft({
					{ side * 0.08, 0.28 },
					{ side * 0.74, 0.28 },
					{ side * 0.7, -0.08 },
					{ side * 0.4, -0.2 },
					{ side * 0.12, -0.04 },
				}, 4)
				card:Fill(Toon.grow(glass, 0.04), k.ink)
				card:Fill(glass, 0x33203A)
				card:Fill({
					side * 0.4 - 0.2,
					0.2,
					side * 0.4 - 0.06,
					0.2,
					side * 0.4 - 0.2,
					-0.04,
					side * 0.4 - 0.27,
					0.02,
				}, 0xFF9AC0)
			end
		else
			card:Line({ { -0.5, 0.1 }, { -0.34, 0.24 }, { -0.18, 0.1 } }, 0.08, k.ink, 4)
			card:Fill(oval(0.34, 0.14, 0.11, 0.15), k.ink)
			card:Fill(oval(0.31, 0.2, 0.04, 0.05), 0xFFFFFF)
		end
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.62, -0.26, 0.16, 0.1), 0xFF8A5A)
		end
		card:Fill(
			soft({ { -0.32, -0.3 }, { 0, -0.36 }, { 0.32, -0.3 }, { 0.2, -0.6 }, { -0.2, -0.6 } }, 4),
			k.ink
		)
		card:Fill(oval(0, -0.55, 0.15, 0.07), 0xFF6A5A)
	end)
end

function Toast.wing(kit: Any, side: number): Any
	return make(kit, "wing" .. side, function(card, k)
		-- The last one is on top, nearest to her.
		for i, p in { { 1.18, 5.2, 0.9 }, { 0.74, 5.0, 1.0 }, { 0.26, 4.0, 0.95 } } do
			-- A slice drawn along the way it points: its foot at the shoulder.
			local a = p[1]
			local size = p[3] * 1.05
			local long = p[2] - 2.2 * size
			local u, v = side * long * cos(a), long * sin(a)
			local turn = if side > 0 then a - pi / 2 else pi / 2 - a
			-- What holds it: a crust.
			card:Line({ { 0, 0 }, { u, v } }, { 0.24, 0.4 }, k.ink, 1)
			card:Line({ { 0, 0 }, { u, v } }, { 0.08, 0.22 }, 0xFFC247, 1)
			local path = bread(u, v, size, turn)
			card:Rim(path, 0.13, k.ink)
			card:Fill(path, 0xC8752C)
			local function inner(s: number, up: number): { number }
				return bread(u + side * up * cos(a), v + up * sin(a), s * size, turn)
			end
			card:Fill(inner(0.86, 0.15), 0xFFD27A)
			card:Fill(inner(0.72, 0.3), 0xFFE09A)
			if i == 2 then
				-- Butter, on its way down.
				local m, n = u + side * 1.15 * cos(a), v + 1.15 * sin(a)
				local melt = soft({
					{ m - 0.55, n + 0.1 },
					{ m - 0.1, n + 0.45 },
					{ m + 0.5, n + 0.2 },
					{ m + 0.45, n - 0.3 },
					{ m + 0.2, n - 0.85 },
					{ m, n - 0.4 },
					{ m - 0.3, n - 0.6 },
				}, 4)
				rim(card, k, melt, k.butter, 0.07)
				rim(
					card,
					k,
					{ m - 0.3, n - 0.1, m + 0.2, n - 0.18, m + 0.3, n + 0.24, m - 0.2, n + 0.32 },
					k.cream,
					0.06
				)
			end
		end
	end)
end

function Toast.cakes(kit: Any): Any
	return make(kit, "cakes", function(card, k)
		for i = 0, 2 do
			local v = -0.75 + i * 0.5
			local u = ({ 0.1, -0.12, 0.08 })[i + 1]
			local path = Pals.box(u - 1.9 + 0.12 * i, v - 0.28, u + 1.9 - 0.12 * i, v + 0.28, 0.27)
			rim(card, k, path, 0xE09A48, 0.11)
			card:Fill(Pals.box(u - 1.84 + 0.12 * i, v - 0.02, u + 1.84 - 0.12 * i, v + 0.24, 0.12), 0xFFD48A)
		end
		local top = soft({
			{ -1.55, 0.55 },
			{ -0.8, 0.86 },
			{ 0.8, 0.86 },
			{ 1.55, 0.55 },
			{ 1.3, 0.28 },
			{ 1.15, -0.45 },
			{ 0.95, 0.2 },
			{ 0.3, 0.12 },
			{ 0.1, -0.9 },
			{ -0.15, 0.1 },
			{ -0.8, 0.16 },
			{ -1.0, -0.3 },
			{ -1.25, 0.26 },
		}, 4)
		rim(card, k, top, k.syrup, 0.09)
		card:Line({ { -1.1, 0.6 }, { -0.5, 0.74 }, { 0.3, 0.74 } }, { 0.04, 0.11, 0.03 }, 0xF2A85A, 4)
		rim(card, k, { -0.42, 0.72, 0.3, 0.72, 0.46, 1.08, -0.24, 1.08 }, k.butter, 0.08)
		card:Fill({ -0.3, 0.92, 0.38, 0.92, 0.46, 1.08, -0.24, 1.08 }, k.cream)
	end)
end

function Toast.plate(kit: Any): Any
	return make(kit, "plate", function(card, k)
		card:Fill(oval(0, -0.22, 4.12, 0.72), k.ink)
		card:Fill(oval(0, -0.2, 4.0, 0.6), 0xC8D8EE)
		card:Fill(oval(0, -0.06, 4.0, 0.6), 0xEAF3FF)
		card:Ring(oval(0, -0.06, 3.5, 0.48), 0.09, 0x5AB4E8)
		card:Fill(oval(0, -0.09, 2.7, 0.34), 0xE4EEFA)
		card:Fill(oval(0, -0.12, 2.6, 0.3), 0xF6FAFF)
	end)
end

function Toast.bite(kit: Any): Any
	return make(kit, "bite", function(card, k)
		-- Teeth went through here.
		local out, inner = {}, {}
		for i = 0, 17 do
			local a = i / 18 * 2 * pi
			card:Fill(oval(0.9 * cos(a), 0.9 * sin(a), 0.2, 0.2), k.ink)
			out[i], inner[i] = 0.9 * cos(a), 0.9 * sin(a)
		end
		for i = 0, 17 do
			card:Fill(oval(out[i], inner[i], 0.165, 0.165), 0xD98A3C)
		end
		card:Fill(oval(0, 0, 0.93, 0.93), 0xD98A3C)
		for i = 0, 17 do
			card:Fill(oval(out[i] * 0.95, inner[i] * 0.95, 0.14, 0.14), 0xFFE2A6)
		end
		card:Fill(oval(0, 0, 0.92, 0.92), 0xFFE2A6)
		card:Fill(oval(0, 0, 0.8, 0.8), 0xFFEFC8)
		for i = 1, 26 do
			local a, r = hash(i, 1) * 2 * pi, 0.78 * math.sqrt(hash(i, 2))
			card:Fill(
				oval(r * cos(a), r * sin(a), 0.012 + 0.02 * hash(i, 3), 0.012 + 0.014 * hash(i, 3)),
				0xF2CC86
			)
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Toast.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "toast.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = if kind == 4 then 44 else 20, sides = 40 })
		if kind == 1 then
			local rows: { any } = { { -6, 0xE8B48A }, { 2, 0xFFE6C0 } }
			for up = 8, 84, 6 do
				table.insert(rows, {
					up,
					if up < 40
						then mix(0xFFE6C0, 0xFFD0A0, up / 40)
						else mix(0xFFD0A0, 0xF0A890, (up - 40) / 50),
				})
			end
			table.insert(rows, { 90, 0xF0A890 })
			room:Wall(rows)
			room:Floor({ { 0, 0xFFF6E8 }, { 7, 0xFFE0D0 }, { 14, 0xF4B8A8 }, { 20.2, 0xD88A80 } })
			-- Tiles.
			for row = 0, 2 do
				for i = 0, 30 do
					local turn, up = 92 + i * 5.9 + 2.9 * (row % 2), 6 + row * 6
					local tone = if (i * 7 + row * 3) % 5 == 0
						then 0x9FE3D2
						elseif (i + row) % 2 == 0 then 0xFFF4E0
						else 0xFFEBD0
					room:Draw(Pals.box(-0.95, -0.95, 0.95, 0.95, 0.2), turn, up, 0xE8B890, 0.2)
					room:Draw(Pals.box(-0.88, -0.86, 0.88, 0.92, 0.2), turn, up, tone, 0.25)
				end
			end
			room:Beam({ 85, 22 }, { 275, 22 }, 0.8, 0.8, 0xB8683C, 0xB8683C, 0.3)
			room:Beam({ 85, 23.2 }, { 275, 23.2 }, 0.2, 0.2, 0xF2A870, 0xF2A870, 0.35)
			-- What stands on the board.
			for i = 0, 15 do
				local turn = 96 + i * 11 + 3 * hash(i, 1)
				if turn > 193 and turn < 232 then
					continue
				end
				local tone = ({ 0xFF6A5A, 0x5AB4E8, 0x8ACB6A, 0xFFC247, 0xFF9AC0 })[i % 5 + 1]
				local what = i % 3
				if what == 0 then
					-- A mug.
					room:Draw(oval(0.95, 0.75, 0.42, 0.42), turn, 24, k.ink, 0.45)
					room:Draw(oval(0.95, 0.75, 0.2, 0.22), turn, 24, 0xFFD8B0, 0.5)
					room:Draw(Pals.box(-0.9, 0, 0.9, 1.6, 0.25), turn, 24, k.ink, 0.55)
					room:Draw(Pals.box(-0.78, 0.1, 0.78, 1.5, 0.2), turn, 24, tone, 0.6)
					room:Draw(box(-0.6, 0.2, -0.36, 1.4), turn, 24, mix(tone, 0xFFFFFF, 0.55), 0.65)
				elseif what == 1 then
					-- A jar of jam.
					room:Draw(Pals.box(-0.8, 0, 0.8, 1.9, 0.3), turn, 24, k.ink, 0.45)
					room:Draw(Pals.box(-0.68, 0.1, 0.68, 1.6, 0.25), turn, 24, tone, 0.5)
					room:Draw(box(-0.75, 1.55, 0.75, 2.2), turn, 24, k.ink, 0.55)
					room:Draw(box(-0.65, 1.65, 0.65, 2.1), turn, 24, 0xFFF4E0, 0.6)
					room:Draw(box(-0.5, 0.5, 0.5, 1.15), turn, 24, 0xFFF9EC, 0.6)
				else
					-- A plant.
					for q = -2, 2 do
						local a = q * 0.42
						room:Draw(
							oval(1.5 * sin(a), 1.3 + 0.8 * cos(a), 0.34, 0.95, -a),
							turn,
							24,
							k.ink,
							0.45
						)
						room:Draw(
							oval(1.5 * sin(a), 1.3 + 0.8 * cos(a), 0.24, 0.84, -a),
							turn,
							24,
							0x6FC46A,
							0.5
						)
					end
					room:Draw({ -0.6, 0, 0.6, 0, 0.8, 1.2, -0.8, 1.2 }, turn, 24, k.ink, 0.55)
					room:Draw({ -0.5, 0.1, 0.5, 0.1, 0.68, 1.1, -0.68, 1.1 }, turn, 24, 0xE8845A, 0.6)
				end
			end
			-- The window: the sun is about to come.
			local function pane(path: { number }, colour: number, depth: number)
				room:Draw(path, 212, 24, colour, 0.7 + depth)
			end
			pane(box(-4.4, -3.6, 4.4, 4.6), k.ink, 0)
			pane(box(-4.2, -3.4, 4.2, 4.4), 0xFFFFFF, 0.05)
			pane(box(-3.7, -2.9, 3.7, 3.9), k.ink, 0.1)
			pane(box(-3.55, -2.75, 3.55, 3.75), 0xFFB48A, 0.15)
			pane(box(-3.55, 0.4, 3.55, 3.75), 0x9AD4F4, 0.2)
			pane(box(-3.55, -0.6, 3.55, 0.8), 0xFFD8A8, 0.22)
			pane(oval(0.8, -1.7, 1.5, 1.4), 0xFFE27A, 0.25)
			pane(
				soft({
					{ -3.5, -2.7 },
					{ 3.5, -2.7 },
					{ 3.5, -1.6 },
					{ 1.6, -1.1 },
					{ -0.6, -1.9 },
					{ -2.4, -1.2 },
					{ -3.5, -1.8 },
				}, 4),
				0x7FCB7A,
				0.3
			)
			pane(box(-0.13, -2.9, 0.13, 3.9), 0xFFFFFF, 0.35)
			pane(box(-3.7, 0.5, 3.7, 0.76), 0xFFFFFF, 0.35)
		elseif kind < 4 then
			-- Between the wires.
			local hot = kind == 3
			local low, high = if hot then 0xFFD04A else 0x8A2A1E, if hot then 0xFF6A1E else 0x3A1420
			local rows: { any } = { { -84, low }, { -20, low } }
			for up = -10, 84, 8 do
				table.insert(rows, { up, mix(low, high, min(math.max(up, 0) / 70, 1)) })
			end
			table.insert(rows, { 90, high })
			room:Wall(rows)
			room:Floor({
				{ 0, if hot then 0xFFF0B0 else 0xE0603A },
				{ 8, if hot then 0xFFC23A else 0xA83A26 },
				{ 20.2, low },
			})
			-- Coils: one long wire that goes to and fro.
			local glow, core = if hot then 0xFFF4B0 else 0xFF6A2A, if hot then 0xFFFFFF else 0xFFC05A
			for row = 0, 6 do
				local up = 4 + row * 10
				for i = 0, 47 do
					local a, b = 84 + i * 4, 84 + (i + 1) * 4
					local u, v =
						up + 1.9 * (if i % 2 == 0 then 1 else -1), up + 1.9 * (if i % 2 == 0 then -1 else 1)
					room:Beam(
						{ a, u },
						{ b, v },
						1.5,
						1.5,
						if hot then 0xFFB030 else 0x6A1E1A,
						if hot then 0xFFB030 else 0x6A1E1A,
						0.2
					)
					room:Beam({ a, u }, { b, v }, 0.8, 0.8, glow, glow, 0.3)
					room:Beam({ a, u }, { b, v }, 0.3, 0.3, core, core, 0.4)
				end
			end
		else
			-- Honey below, morning above.
			local rows: { any } = { { -84, 0xE8842A }, { -24, 0xFFB43A }, { -5, 0xFFE08A } }
			for up = 0, 84, 6 do
				table.insert(rows, {
					up,
					if up < 36
						then mix(0xFFE08A, 0xFF9E6A, up / 36)
						else mix(0xFF9E6A, 0xE85A8A, min((up - 36) / 46, 1)),
				})
			end
			table.insert(rows, { 90, 0xE85A8A })
			room:Wall(rows)
			for i = 0, 14 do
				local a = 180 + (i - 7) * 13.5
				room:Beam(
					{ 180 + (i - 7) * 5, 14 },
					{ a, 82 },
					2,
					9,
					0xFFF4C8,
					mix(0xE85A8A, 0xFFE0A0, 0.4),
					0.2
				)
			end
			-- A rainbow of bacon.
			local bands = { 0xC83A3A, 0xFFC8B0, 0xE8604A, 0xFFE0CC, 0xC83A3A, 0xF08A6A }
			for n, tone in bands do
				local last
				for i = 0, 40 do
					local a = pi * i / 40
					local r = 47 - n * 2.6
					local wave = 1.3 * sin(i * 1.05)
					local own = { 180 - (r + wave) * 1.35 * cos(a), -4 + (r + wave) * sin(a) }
					if last then
						room:Beam(last, own, 2.6, 2.6, tone, tone, 0.5 + 0.02 * n)
					end
					last = own
				end
			end
			-- Clouds of cream.
			for i = 0, 13 do
				local turn = 96 + i * 13
				local up = 2 + 5 * hash(i, 1)
				local s = 2.6 + 2.2 * hash(i, 2)
				for _, p in
					{
						{ 0, 0, 1 },
						{ -1.1, -0.2, 0.75 },
						{ 1.1, -0.2, 0.8 },
						{ -0.5, 0.6, 0.7 },
						{ 0.6, 0.55, 0.7 },
					}
				do
					room:Draw(
						oval(p[1] * s, p[2] * s - 1, p[3] * s, p[3] * s * 0.8),
						turn,
						up,
						0xFFFBEA,
						0.8 + 0.01 * i
					)
				end
				room:Draw(oval(0, -s * 0.75 - 1, s * 1.7, s * 0.6), turn, up, 0xFFFBEA, 0.81 + 0.01 * i)
			end
			for i = 1, 40 do
				room:Draw(
					Brush.star(0, 0, 0.25 + 0.4 * hash(i, 3), 0.25, 4),
					100 + 160 * hash(i, 1),
					12 + 66 * hash(i, 2),
					0xFFFFFF,
					1
				)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Toast
