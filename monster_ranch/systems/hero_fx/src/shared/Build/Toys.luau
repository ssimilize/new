--!native
--[[
	Toys: a shop full of tin toys, a key, a mouse that should not have touched it (set windup).

		Toys.band(kit, kind, step 1|2, mood) -> thing   a tin toy, stands on the origin, 2 high: "bear" drums, "duck" blows,
		                                    "cat" has cymbals; a small key sticks out of its back
		Toys.mouse(kit, how) -> thing       stands on the origin, 1.5 high: "stand" "push" "idea" "tired"
		Toys.key(kit) -> thing              the key seen from the side: its foot at the origin, the rest 1.9 to the left; turn it by
		                                    its height (size.Y = cos)
		Toys.gauge(kit), Toys.needle(kit)   how far it is wound up: 1 to each side; the needle points up, turn it by -120 .. 120 degrees
		Toys.gear(kit, 1|2|3) -> thing      gold, turquoise, red: 1 to each side
		Toys.ride(kit, kind, side) -> thing     on the merry-go-round: a pole through the origin, 3 up and down; "horse" "duck", looks to
		                                    side 1 = right, -1 = left
		Toys.roof(kit, 1|2) -> thing        its roof: 5 to each side, 3.4 high, hangs with its lower edge on the origin; 2 = other lamps
		Toys.drum(kit) -> thing             she stands on it: its top at the origin, 4 to each side
		Toys.screw(kit) -> thing            half a unit to each side
		Toys.spring(kit) -> thing           one unit up from the origin
		Toys.sign(kit, mood) -> thing       the board in the door, over the whole picture (Reel:Over): "open" "sleep"
		Toys.claw(kit, 1 open|2 shut) -> thing      hangs from the origin, 3 down
		Toys.cable(kit) -> thing            for Toon.along
		Toys.room(kit, 1|2) -> thing        Room: 1 the shop at night, 2 inside the merry-go-round
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, min, rad, abs =
	math.sin, math.cos, math.pi, math.floor, math.min, math.rad, math.abs
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Toys = {}

local function colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.main, 0x1A1030, 0.86),
		main = c.main,
		tin = 0x35C4CC,
		sea = 0x1E8FA6,
		mint = 0xA8F0E8,
		red = 0xF0484E,
		wine = 0xB02A44,
		gold = 0xFFC23A,
		coin = 0xFFEFA6,
		brass = 0xC9801E,
		cream = 0xFFF4DC,
		white = 0xFFFFFF,
		steel = 0xC4D0E0,
		iron = 0x7E8CA8,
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
	local x = sin(i * 41.7 + n * 97.3) * 6131.7
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "toys." .. key, function(w, c)
		local card = Toon.card(w)
		fn(card, colours(w, c), w)
		return card.shape
	end, CARD)
end
local function rim(card: Any, k: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, k.ink)
	card:Fill(path, colour)
end
local function star(card: Any, u: number, v: number, r: number, tone: number)
	card:Fill(Brush.star(u, v, r, 0.45, 5), tone)
end

local function cog(teeth: number, out: number, inner: number, turn: number?): { number }
	local path = {}
	for i = 0, teeth - 1 do
		for _, p in { { -0.3, inner }, { -0.2, out }, { 0.2, out }, { 0.3, inner } } do
			local a = ((i + p[1]) / teeth) * 2 * pi + (turn or 0)
			path[#path + 1] = p[2] * cos(a)
			path[#path + 1] = p[2] * sin(a)
		end
	end
	return path
end

-- The hat of a drummer.
local function hat(card: Any, k: Any, u: number, v: number, s: number, tone: number?)
	local path = { u - s * 0.8, v, u + s * 0.8, v, u + s * 0.95, v + s * 1.1, u - s * 0.95, v + s * 1.1 }
	rim(card, k, path, tone or k.tin, s * 0.17)
	card:Fill(
		{ u - s * 0.7, v, u - s * 0.4, v, u - s * 0.46, v + s * 1.1, u - s * 0.82, v + s * 1.1 },
		k.mint
	)
	rim(card, k, box(u - s * 0.92, v - s * 0.08, u + s * 0.92, v + s * 0.16), k.gold, s * 0.12)
	card:Fill(oval(u, v + s * 1.5, s * 0.36, s * 0.5), k.ink)
	card:Fill(oval(u, v + s * 1.5, s * 0.25, s * 0.38), k.red)
	star(card, u, v + s * 0.62, s * 0.36, k.gold)
end

-- ─── The band ────────────────────────────────────────────────────────────────────────

function Toys.band(kit: Any, kind: string, step: number, mood: string): Any
	return make(kit, "band" .. kind .. step .. mood, function(card, k, w)
		local coat = if kind == "bear" then k.red elseif kind == "duck" then k.tin else k.gold
		local fur = if kind == "bear" then 0xC98A55 elseif kind == "duck" then 0xFFD84A else 0xF2F0FA
		-- The key.
		card:Line({ { 0.4, 0.8 }, { 0.86, 0.92 } }, 0.2, k.ink, 1)
		for side = -1, 1, 2 do
			card:Fill(oval(0.94, 0.92 + side * 0.17, 0.17, 0.2), k.ink)
		end
		for side = -1, 1, 2 do
			card:Fill(oval(0.94, 0.92 + side * 0.17, 0.1, 0.13), k.gold)
		end
		-- Feet: one goes up.
		for side = -1, 1, 2 do
			local up = if (side < 0) == (step == 1) then 0.16 else 0
			card:Line({ { side * 0.2, 0.4 }, { side * 0.22, 0.1 + up } }, 0.22, k.ink, 1)
			card:Line({ { side * 0.2, 0.4 }, { side * 0.22, 0.14 + up } }, 0.11, k.cream, 1)
			card:Fill(oval(side * 0.25, 0.08 + up, 0.21, 0.11), k.ink)
		end
		local body = Pals.box(-0.44, 0.32, 0.44, 1.06, 0.18)
		rim(card, k, body, coat)
		card:Fill(box(-0.36, 0.36, -0.2, 1.02), k.mix(coat, k.white, 0.45))
		card:Fill(box(-0.44, 0.44, 0.44, 0.54), k.cream)
		for i = -1, 1 do
			card:Fill(oval(i * 0.3, 0.49, 0.035, 0.035), k.ink)
		end
		local function arm(side: number, u: number, v: number)
			card:Line({ { side * 0.42, 0.9 }, { u, v } }, 0.24, k.ink, 1)
			card:Line({ { side * 0.42, 0.9 }, { u, v } }, 0.12, coat, 1)
			card:Fill(oval(u, v, 0.14, 0.14), k.ink)
			card:Fill(oval(u, v, 0.085, 0.085), k.cream)
		end
		if kind == "bear" then
			-- A drum on its belly.
			rim(card, k, Pals.box(-0.4, 0.3, 0.4, 0.74, 0.1), k.cream)
			card:Fill(box(-0.4, 0.3, 0.4, 0.38), k.tin)
			card:Fill(box(-0.4, 0.66, 0.4, 0.74), k.tin)
			card:Line({ { -0.36, 0.4 }, { -0.12, 0.64 }, { 0.12, 0.4 }, { 0.36, 0.64 } }, 0.05, k.gold, 1)
			for side = -1, 1, 2 do
				local up = (side < 0) == (step == 2)
				local u, v = side * 0.62, if up then 1.12 else 0.78
				card:Line({ { u, v }, { side * 0.2, if up then 1.18 else 0.78 } }, 0.09, k.ink, 1)
				card:Fill(oval(side * 0.2, if up then 1.18 else 0.78, 0.08, 0.08), k.ink)
				arm(side, u, v)
			end
		elseif kind == "duck" then
			-- A trumpet, held up on every second step.
			local up = if step == 1 then 0.12 else 0
			card:Line({ { -0.2, 1.1 }, { -0.92, 1.14 + up } }, 0.17, k.ink, 1)
			card:Line({ { -0.2, 1.1 }, { -0.92, 1.14 + up } }, 0.08, k.gold, 1)
			rim(card, k, { -0.86, 1.05 + up, -0.86, 1.25 + up, -1.2, 1.44 + up, -1.2, 0.88 + up }, k.gold)
			arm(-1, -0.62, 1.0 + up)
			arm(1, 0.62, if step == 1 then 0.6 else 0.7)
		else
			local far = if step == 1 then 0.2 else 0.62
			for side = -1, 1, 2 do
				arm(side, side * (far + 0.1), 0.82)
				card:Fill(oval(side * far, 0.84, 0.13, 0.34), k.ink)
				card:Fill(oval(side * far, 0.84, 0.07, 0.27), k.coin)
			end
		end
		Pals.head(card, w, { kind = kind, x = 0, y = 1.42, size = 0.5, mood = mood, coat = fur, ink = k.ink })
		hat(card, k, 0, 1.76, 0.36, coat)
	end)
end

-- ─── The mouse ───────────────────────────────────────────────────────────────────────

function Toys.mouse(kit: Any, how: string): Any
	return make(kit, "mouse" .. how, function(card, k, w)
		local fur, pale = 0xB9B4D0, 0xF0EAFA
		if how == "tired" then
			-- On its back, flat.
			card:Line({ { 0.6, 0.12 }, { 1.0, 0.1 }, { 1.2, 0.3 } }, 0.07, k.ink, 4)
			rim(card, k, oval(0.2, 0.3, 0.52, 0.27), fur)
			card:Fill(oval(0.16, 0.38, 0.34, 0.14), pale)
			for side = -1, 1, 2 do
				card:Line({ { 0.42 + side * 0.12, 0.48 }, { 0.48 + side * 0.16, 0.74 } }, 0.12, k.ink, 1)
				card:Fill(oval(0.5 + side * 0.16, 0.76, 0.12, 0.09), k.ink)
				card:Fill(oval(0.5 + side * 0.16, 0.77, 0.07, 0.05), 0xFFB0C0)
			end
			Pals.head(
				card,
				w,
				{ kind = "mouse", x = -0.5, y = 0.42, size = 0.4, mood = "sleep", coat = fur, ink = k.ink }
			)
			card:Fill(oval(-0.5, 0.16, 0.08, 0.12), 0xFF7A90)
			return
		end
		card:Line({ { 0.2, 0.2 }, { 0.6, 0.1 }, { 0.8, 0.34 }, { 0.98, 0.3 } }, 0.07, k.ink, 4)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.18, 0.07, 0.18, 0.1), k.ink)
			card:Fill(oval(side * 0.18, 0.08, 0.11, 0.05), 0xFFB0C0)
		end
		rim(
			card,
			k,
			soft({ { -0.34, 0.12 }, { 0.34, 0.12 }, { 0.3, 0.55 }, { 0, 0.76 }, { -0.3, 0.55 } }, 4),
			fur
		)
		card:Fill(oval(0, 0.34, 0.2, 0.2), pale)
		local up = if how == "push" then 1.24 elseif how == "idea" then 1.0 else 0.4
		for side = -1, 1, 2 do
			local u = if how == "push"
				then 0.22 + side * 0.16
				elseif how == "idea" and side < 0 then -0.3
				else side * 0.5
			local v = if how == "idea" and side < 0 then 0.42 else up
			card:Line({ { side * 0.26, 0.52 }, { u, v } }, 0.13, k.ink, 1)
			card:Fill(oval(u, v, 0.1, 0.1), k.ink)
			card:Fill(oval(u, v, 0.055, 0.055), 0xFFB0C0)
		end
		Pals.head(card, w, {
			kind = "mouse",
			x = if how == "push" then -0.1 else 0,
			y = 1.04,
			size = 0.42,
			mood = if how == "push" then "grr" elseif how == "idea" then "wink" else "open",
			coat = fur,
			ink = k.ink,
		})
	end)
end

-- ─── What turns ──────────────────────────────────────────────────────────────────────

function Toys.key(kit: Any): Any
	return make(kit, "key", function(card, k)
		card:Fill(box(-0.9, -0.17, 0.1, 0.17), k.ink)
		card:Fill(box(-0.9, -0.09, 0.1, 0.09), k.brass)
		card:Fill(box(-0.9, 0.0, 0.1, 0.07), k.coin)
		rim(card, k, box(-0.36, -0.24, -0.2, 0.24), k.gold, 0.07)
		for side = -1, 1, 2 do
			card:Fill(oval(-1.32, side * 0.56, 0.62, 0.64), k.ink)
		end
		card:Fill(box(-1.4, -0.3, -0.84, 0.3), k.ink)
		for side = -1, 1, 2 do
			card:Fill(oval(-1.32, side * 0.56, 0.53, 0.55), k.gold)
			card:Fill(oval(-1.42, side * 0.56 + 0.12, 0.34, 0.32), k.coin)
			card:Fill(oval(-1.36, side * 0.56 + 0.05, 0.36, 0.34), k.gold)
			card:Fill(oval(-1.32, side * 0.56, 0.26, 0.28), k.ink)
		end
		card:Fill(box(-1.42, -0.2, -0.86, 0.2), k.gold)
		card:Fill(box(-1.42, 0.02, -0.86, 0.14), k.coin)
	end)
end

function Toys.gear(kit: Any, kind: number): Any
	return make(kit, "gear" .. kind, function(card, k)
		local tone = ({ k.gold, k.tin, k.red })[kind]
		local light, dark = k.mix(tone, k.white, 0.5), k.mix(tone, k.ink, 0.38)
		local teeth = ({ 14, 10, 12 })[kind]
		local path = cog(teeth, 0.95, 0.78)
		card:Rim(path, 0.05, k.ink)
		card:Fill(path, tone)
		card:Ring(oval(0, 0, 0.7, 0.7), 0.05, dark)
		card:Fill(oval(0, 0, 0.62, 0.62), light)
		card:Fill(oval(0.02, -0.03, 0.6, 0.59), tone)
		for i = 0, 4 do
			local a = i / 5 * 2 * pi
			card:Fill(oval(0.4 * cos(a), 0.4 * sin(a), 0.155, 0.155), k.ink)
			card:Fill(oval(0.4 * cos(a) + 0.01, 0.4 * sin(a) - 0.015, 0.125, 0.12), dark)
		end
		card:Fill(oval(0, 0, 0.19, 0.19), k.ink)
		card:Fill(oval(0, 0, 0.14, 0.14), light)
		card:Line({ { -0.08, -0.08 }, { 0.08, 0.08 } }, 0.05, k.ink, 1)
	end)
end

function Toys.gauge(kit: Any): Any
	return make(kit, "gauge", function(card, k)
		card:Fill(oval(0, 0, 1.02, 1.02), k.ink)
		card:Fill(oval(0, 0, 0.94, 0.94), k.gold)
		card:Fill(oval(-0.03, 0.04, 0.88, 0.88), k.coin)
		card:Fill(oval(0, 0, 0.84, 0.84), k.ink)
		card:Fill(oval(0, 0, 0.78, 0.78), k.cream)
		-- Green, yellow, red, and then a skull (of a duck).
		local tones = { 0x5CCB6A, 0x9AD84E, 0xFFD23F, 0xFF9A30, 0xF0484E }
		for i = 0, 9 do
			local a, b = rad(210 - i * 24 + 0.6), rad(210 - (i + 1) * 24 - 0.6)
			card:Fill({
				0.72 * cos(a),
				0.72 * sin(a),
				0.72 * cos(b),
				0.72 * sin(b),
				0.52 * cos(b),
				0.52 * sin(b),
				0.52 * cos(a),
				0.52 * sin(a),
			}, tones[floor(i / 2) + 1])
		end
		for i = 0, 10 do
			local a = rad(210 - i * 24)
			card:Line({ { 0.74 * cos(a), 0.74 * sin(a) }, { 0.6 * cos(a), 0.6 * sin(a) } }, 0.035, k.ink, 1)
		end
		card:Fill(oval(0, -0.42, 0.17, 0.12), 0xE2D6BC)
		card:Fill(oval(0, 0, 0.12, 0.12), k.ink)
	end)
end

function Toys.needle(kit: Any): Any
	return make(kit, "needle", function(card, k)
		card:Fill({ -0.075, -0.2, 0.075, -0.2, 0.03, 0.68, -0.03, 0.68 }, k.ink)
		card:Fill({ -0.035, -0.12, 0.035, -0.12, 0.0, 0.6 }, k.red)
		card:Fill(oval(0, 0, 0.12, 0.12), k.ink)
		card:Fill(oval(0, 0, 0.07, 0.07), k.gold)
	end)
end

function Toys.screw(kit: Any): Any
	return make(kit, "screw", function(card, k)
		card:Fill({ -0.2, 0.1, 0.2, 0.1, 0.12, -0.44, 0, -0.56, -0.12, -0.44 }, k.ink)
		card:Fill({ -0.13, 0.1, 0.13, 0.1, 0.07, -0.42, 0, -0.48, -0.07, -0.42 }, k.steel)
		for i = 0, 2 do
			card:Line({ { -0.15, -0.02 - i * 0.14 }, { 0.15, 0.05 - i * 0.14 } }, 0.05, k.ink, 1)
		end
		card:Fill(oval(0, 0.2, 0.4, 0.24), k.ink)
		card:Fill(oval(0, 0.2, 0.32, 0.17), k.gold)
		card:Fill(oval(-0.08, 0.26, 0.16, 0.06), k.coin)
		card:Line({ { -0.16, 0.16 }, { 0.16, 0.25 } }, 0.06, k.ink, 1)
	end)
end

function Toys.spring(kit: Any): Any
	return make(kit, "spring", function(card, k)
		local points = {}
		for i = 0, 7 do
			table.insert(
				points,
				{ if i == 0 or i == 7 then 0 else (if i % 2 == 0 then 0.26 else -0.26), i / 7 }
			)
		end
		for i = 1, 7 do
			card:Line({ points[i], points[i + 1] }, 0.11, k.ink, 1)
		end
		for i = 1, 7 do
			card:Line({ points[i], points[i + 1] }, 0.05, k.steel, 1)
		end
	end)
end

-- ─── The merry-go-round ──────────────────────────────────────────────────────────────

local function pole(card: Any, k: Any, from: number, to: number)
	card:Fill(box(-0.15, from, 0.15, to), k.ink)
	card:Fill(box(-0.085, from, 0.085, to), k.gold)
	local n = floor((to - from) / 0.36)
	for i = 0, n - 1 do
		local v = from + (i + 0.3) * (to - from) / n
		card:Fill({ -0.085, v, 0.085, v + 0.13, 0.085, v + 0.26, -0.085, v + 0.13 }, k.coin)
	end
end

function Toys.ride(kit: Any, kind: string, side: number): Any
	return make(kit, "ride" .. kind .. side, function(card, k)
		local function p(list: { Any }, steps: number?): { number }
			local new = {}
			for i, q in list do
				new[i] = { q[1] * side, q[2] }
			end
			return soft(new, steps)
		end
		pole(card, k, 0.2, 3)
		if kind == "horse" then
			local coat, mane = k.white, k.tin
			-- Tail.
			rim(
				card,
				k,
				p({
					{ -0.95, 0.35 },
					{ -1.5, 0.45 },
					{ -1.75, 0.0 },
					{ -1.6, -0.6 },
					{ -1.35, -0.2 },
					{ -1.05, -0.05 },
				}),
				mane
			)
			-- Legs: in the gallop.
			for _, leg in
				{
					{ { -0.7, -0.3 }, { -1.1, -0.65 }, { -1.45, -0.55 } },
					{ { -0.5, -0.35 }, { -0.6, -0.8 }, { -0.95, -1.0 } },
					{ { 0.6, -0.3 }, { 1.05, -0.45 }, { 1.0, -0.95 } },
					{ { 0.75, -0.2 }, { 1.35, -0.25 }, { 1.5, -0.65 } },
				}
			do
				local own = {}
				for i, q in leg do
					own[i] = { q[1] * side, q[2] }
				end
				card:Line(own, 0.36, k.ink, 4)
				card:Line(own, 0.22, coat, 4)
				local foot = own[3]
				card:Fill(oval(foot[1], foot[2], 0.2, 0.17), k.ink)
				card:Fill(oval(foot[1], foot[2], 0.13, 0.1), k.gold)
			end
			rim(
				card,
				k,
				p({
					{ -1.05, 0.3 },
					{ -0.9, -0.4 },
					{ 0, -0.5 },
					{ 0.85, -0.35 },
					{ 1.0, 0.25 },
					{ 0.6, 0.55 },
					{ -0.6, 0.5 },
				}),
				coat
			)
			-- Neck and head.
			rim(
				card,
				k,
				p({
					{ 0.45, 0.2 },
					{ 0.95, 0.0 },
					{ 1.2, 0.8 },
					{ 1.7, 0.75 },
					{ 1.85, 1.05 },
					{ 1.5, 1.45 },
					{ 1.05, 1.6 },
					{ 0.65, 1.2 },
				}),
				coat
			)
			card:Fill(p({ { 0.5, 0.3 }, { 0.85, 0.1 }, { 1.05, 0.8 }, { 0.8, 1.0 } }), coat)
			rim(
				card,
				k,
				p({
					{ 0.95, 1.7 },
					{ 0.55, 1.4 },
					{ 0.3, 0.9 },
					{ 0.2, 0.45 },
					{ 0.55, 0.55 },
					{ 0.75, 1.0 },
					{ 1.1, 1.45 },
				}),
				mane
			)
			rim(card, k, p({ { 0.95, 1.5 }, { 1.0, 1.95 }, { 1.25, 1.55 } }, 3), coat, 0.07)
			card:Fill(oval(1.28 * side, 1.18, 0.1, 0.14), k.ink)
			card:Fill(oval(1.25 * side, 1.23, 0.04, 0.05), k.white)
			card:Fill(oval(1.35 * side, 0.92, 0.14, 0.09), 0xFF9AB0)
			card:Fill(oval(1.72 * side, 1.02, 0.045, 0.06), k.ink)
			-- Saddle and bridle.
			rim(card, k, p({ { -0.5, 0.62 }, { 0.45, 0.62 }, { 0.35, 0.0 }, { -0.4, 0.0 } }), k.red)
			card:Line({ { -0.42 * side, 0.12 }, { 0.36 * side, 0.12 } }, 0.09, k.gold, 1)
			star(card, 0, 0.36, 0.18, k.gold)
			card:Line({ { 1.12 * side, 0.82 }, { 1.62 * side, 1.38 } }, 0.08, k.red, 1)
			-- A plume.
			rim(card, k, p({ { 1.1, 1.75 }, { 0.95, 2.3 }, { 1.3, 2.35 }, { 1.4, 1.8 } }), k.red, 0.07)
		else
			-- A duck for those who want to sit.
			local coat = 0xFFD84A
			rim(
				card,
				k,
				p({
					{ -1.35, 0.55 },
					{ -1.1, -0.35 },
					{ 0, -0.7 },
					{ 1.0, -0.4 },
					{ 1.2, 0.2 },
					{ 0.6, 0.4 },
					{ -0.5, 0.2 },
				}),
				coat
			)
			rim(
				card,
				k,
				p({ { -0.6, 0.15 }, { 0.3, 0.1 }, { 0.2, -0.35 }, { -0.4, -0.35 } }),
				k.mix(coat, k.brass, 0.3),
				0.07
			)
			card:Fill(oval(0.95 * side, 0.85, 0.62, 0.58), k.ink)
			card:Fill(oval(0.95 * side, 0.85, 0.53, 0.49), coat)
			rim(card, k, p({ { 1.35, 0.95 }, { 1.9, 0.85 }, { 1.85, 0.6 }, { 1.35, 0.58 } }), 0xFF9030, 0.07)
			card:Fill(oval(1.08 * side, 0.98, 0.09, 0.13), k.ink)
			card:Fill(oval(1.05 * side, 1.03, 0.035, 0.045), k.white)
			card:Fill(oval(0.9 * side, 0.72, 0.13, 0.08), 0xFF9AB0)
			rim(card, k, p({ { 0.45, 0.42 }, { 1.35, 0.42 }, { 1.3, 0.22 }, { 0.5, 0.22 } }), k.red, 0.07)
			hat(card, k, 0.9 * side, 1.28, 0.34)
		end
		card:Fill(box(-0.15, -3, 0.15, -0.72), k.ink)
		card:Fill(box(-0.085, -3, 0.085, -0.75), k.gold)
	end)
end

function Toys.roof(kit: Any, lamps: number): Any
	return make(kit, "roof" .. lamps, function(card, k)
		-- The top: stripes that run together.
		local many = 9
		card:Fill({ -5.15, 0.5, 5.15, 0.5, 0.4, 3.5, -0.4, 3.5 }, k.ink)
		for i = 0, many - 1 do
			local a, b = -5 + 10 * i / many, -5 + 10 * (i + 1) / many
			-- Seen round: narrow at the sides.
			local u0, u1 = 5 * sin(a / 5 * pi / 2), 5 * sin(b / 5 * pi / 2)
			card:Fill(
				{ u0, 0.6, u1, 0.6, u1 * 0.07, 3.4, u0 * 0.07, 3.4 },
				if i % 2 == 0 then k.tin else k.cream
			)
			card:Fill(
				{ u0, 0.6, u0 + (u1 - u0) * 0.3, 0.6, (u0 + (u1 - u0) * 0.3) * 0.07, 3.4, u0 * 0.07, 3.4 },
				if i % 2 == 0 then k.mint else k.white
			)
		end
		-- The edge hangs down in half moons.
		for i = 0, many - 1 do
			local a, b = -5 + 10 * i / many, -5 + 10 * (i + 1) / many
			local u0, u1 = 5 * sin(a / 5 * pi / 2), 5 * sin(b / 5 * pi / 2)
			local mid, half = (u0 + u1) / 2, (u1 - u0) / 2
			card:Fill(oval(mid, 0.05, half + 0.09, 0.62), k.ink)
		end
		for i = 0, many - 1 do
			local a, b = -5 + 10 * i / many, -5 + 10 * (i + 1) / many
			local u0, u1 = 5 * sin(a / 5 * pi / 2), 5 * sin(b / 5 * pi / 2)
			local mid, half = (u0 + u1) / 2, (u1 - u0) / 2
			card:Fill(oval(mid, 0.05, half - 0.02, 0.5), if i % 2 == 0 then k.red else k.cream)
			card:Fill(oval(mid, -0.18, half * 0.3, 0.1), k.gold)
		end
		rim(card, k, box(-5.1, 0.28, 5.1, 0.72), k.gold, 0.12)
		for i = 0, 18 do
			local u = 4.95 * sin((i / 18 - 0.5) * pi)
			local on = (i + lamps) % 2 == 0
			if on then
				card:Fill(oval(u, 0.5, 0.3, 0.3), 0xFFE9A0)
			end
			card:Fill(oval(u, 0.5, 0.19, 0.19), k.ink)
			card:Fill(oval(u, 0.5, 0.14, 0.14), if on then 0xFFFFFF else 0xFFB43A)
		end
		-- Its knob is a gear.
		local path = cog(9, 0.72, 0.54, 0.17)
		for i = 2, #path, 2 do
			path[i] += 3.75
		end
		rim(card, k, path, k.gold, 0.11)
		card:Fill(oval(0, 3.75, 0.34, 0.34), k.ink)
		card:Fill(oval(0, 3.75, 0.25, 0.25), k.red)
		card:Fill(oval(-0.08, 3.84, 0.08, 0.07), k.white)
	end)
end

function Toys.drum(kit: Any): Any
	return make(kit, "drum", function(card, k)
		local skin = oval(0, 0, 4, 0.62)
		local wall = { -4, 0, 4, 0, 4, -2.3, 2.6, -2.72, 0, -2.9, -2.6, -2.72, -4, -2.3 }
		card:Rim(wall, 0.16, k.ink)
		card:Fill(wall, k.red)
		card:Fill({ -3.7, -0.3, -2.9, -0.4, -2.9, -2.6, -3.7, -2.35 }, k.mix(k.red, k.white, 0.4))
		card:Fill({ 3.0, -0.4, 4, 0, 4, -2.3, 3.0, -2.6 }, k.wine)
		-- Cords.
		local points = {}
		for i = 0, 10 do
			local u = 3.95 * sin((i / 10 - 0.5) * pi)
			local bend = 0.55 * math.sqrt(math.max(1 - (u / 4) ^ 2, 0))
			table.insert(points, { u, (if i % 2 == 0 then -0.5 else -2.0) - bend })
		end
		card:Line(points, 0.19, k.ink, 1)
		card:Line(points, 0.1, k.cream, 1)
		for _, v in { -0.12, -2.12 } do
			local top, low = {}, {}
			for i = 0, 12 do
				local u = 4.06 * cos(pi - i / 12 * pi)
				local bend = 0.62 * sin(i / 12 * pi)
				table.insert(top, { u, v - bend + 0.22 })
				table.insert(low, 1, { u, v - bend - 0.22 })
			end
			local path = {}
			for _, list in { top, low } do
				for _, q in list do
					table.insert(path, q[1])
					table.insert(path, q[2])
				end
			end
			rim(card, k, path, k.gold, 0.11)
		end
		card:Rim(skin, 0.12, k.ink)
		card:Fill(skin, k.cream)
		card:Fill(oval(0, -0.02, 2.4, 0.34), k.white)
	end)
end

-- ─── The door, the claw ──────────────────────────────────────────────────────────────

function Toys.sign(kit: Any, mood: string): Any
	return make(kit, "sign" .. mood, function(card, k, w)
		local asleep = mood == "sleep"
		local wall = if asleep then 0x35407E else k.tin
		card:Line({ { -1.5, 1.2 }, { 0, 2.6 }, { 1.5, 1.2 } }, 0.1, k.ink, 1)
		card:Line({ { -1.5, 1.2 }, { 0, 2.6 }, { 1.5, 1.2 } }, 0.05, k.brass, 1)
		rim(card, k, Pals.box(-2.4, -1.42, 2.4, 1.42, 0.3), k.gold, 0.08)
		card:Fill(Pals.box(-2.28, -1.3, 2.28, 1.3, 0.24), k.ink)
		card:Fill(Pals.box(-2.23, -1.25, 2.23, 1.25, 0.22), wall)
		for i = 1, 14 do
			local u, v = 4.2 * (hash(i, 1) - 0.5), 2.2 * (hash(i, 2) - 0.5)
			if asleep then
				card:Fill(Brush.star(u, v, 0.09, 0.3, 4), 0x8E9AE0)
			else
				star(card, u, v, 0.12, k.mint)
			end
		end
		Pals.head(card, w, {
			kind = "cat",
			x = 0,
			y = -0.08,
			size = 0.86,
			mood = if asleep then "sleep" else "open",
			coat = k.cream,
			ink = k.ink,
		})
		if asleep then
			for i = 1, 3 do
				local u, v, s = 0.98 + i * 0.22, 0.25 + i * 0.24, 0.07 + i * 0.03
				card:Line(
					{ { u - s, v + s }, { u + s, v + s }, { u - s, v - s }, { u + s, v - s } },
					0.045,
					k.white,
					1
				)
			end
			-- A cap for the night.
			rim(
				card,
				k,
				soft({
					{ -0.62, 0.55 },
					{ 0.6, 0.6 },
					{ 0.75, 1.05 },
					{ 1.25, 0.8 },
					{ 1.3, 0.62 },
					{ 1.4, 0.95 },
					{ 0.8, 1.35 },
					{ 0.1, 1.2 },
				}, 4),
				k.red,
				0.06
			)
			card:Fill(oval(1.35, 0.6, 0.18, 0.18), k.ink)
			card:Fill(oval(1.35, 0.6, 0.13, 0.13), k.white)
		else
			hat(card, k, 0, 0.62, 0.42, k.red)
		end
	end)
end

function Toys.claw(kit: Any, how: number): Any
	return make(kit, "claw" .. how, function(card, k, w)
		local wide = if how == 1 then 1.35 else 0.78
		for _, side in { -1, 1 } do
			local points = {
				{ side * 0.35, -1.0 },
				{ side * wide, -1.5 },
				{ side * (wide + 0.12), -2.2 },
				{ side * (if how == 1 then wide - 0.3 else 0.24), -2.95 },
			}
			card:Line(points, { 0.34, 0.36, 0.34, 0.2 }, k.ink, 5)
			card:Line(points, { 0.2, 0.22, 0.2, 0.08 }, k.steel, 5)
			card:Line(points, { 0.05, 0.07, 0.05, 0.02 }, k.white, 5)
			card:Fill(oval(side * wide, -1.5, 0.2, 0.2), k.ink)
			card:Fill(oval(side * wide, -1.5, 0.13, 0.13), k.gold)
		end
		card:Line({ { 0, -1.0 }, { 0, -2.5 } }, { 0.34, 0.2 }, k.ink, 1)
		card:Line({ { 0, -1.0 }, { 0, -2.44 } }, { 0.2, 0.08 }, k.iron, 1)
		rim(
			card,
			k,
			soft({
				{ -0.75, -1.15 },
				{ -0.7, -0.5 },
				{ -0.3, -0.12 },
				{ 0.3, -0.12 },
				{ 0.7, -0.5 },
				{ 0.75, -1.15 },
			}, 4),
			k.tin,
			0.1
		)
		card:Fill(oval(-0.36, -0.5, 0.14, 0.2, -0.5), k.mint)
		Pals.face(
			card,
			w,
			{ x = 0, y = -0.66, size = 0.52, mood = if how == 1 then "open" else "grr", ink = k.ink }
		)
		rim(card, k, box(-0.24, -0.2, 0.24, 0.12), k.gold, 0.08)
	end)
end

function Toys.cable(kit: Any): Any
	return make(kit, "cable", function(card, k)
		card.step = 0.004
		card:Fill(box(-0.11, 0, 0.11, 1), k.ink)
		card:Fill(box(-0.055, 0, 0.055, 1), k.steel)
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Toys.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "toys.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = if kind == 1 then 20 else 40, sides = 40 })
		if kind == 1 then
			local rows: { any } = { { -4, 0x141A3E }, { 2, 0x3A4E96 } }
			for up = 8, 84, 6 do
				table.insert(rows, {
					up,
					if up < 34
						then mix(0x3A4E96, 0x2A3878, (up - 2) / 32)
						else mix(0x2A3878, 0x10142E, (up - 34) / 56),
				})
			end
			table.insert(rows, { 90, 0x10142E })
			room:Wall(rows)
			room:Floor({ { 0, 0x7E8CD8 }, { 7, 0x5A66B0 }, { 14, 0x3C4688 }, { 20.2, 0x232B5E } })
			-- The shelves and who lives on them; all asleep.
			local wood, light = 0x1C2354, 0x8C9CEC
			local toys = { 0xF0484E, 0x35C4CC, 0xFFC23A, 0xFF8AB0, 0x8ACB6A, 0xF2E6D0 }
			for n, up in { 9, 23.5, 38 } do
				room:Beam({ 92, up }, { 268, up }, 0.62, 0.62, wood, wood, 0.3)
				room:Beam({ 92, up + 1.1 }, { 268, up + 1.1 }, 0.14, 0.14, light, light, 0.35)
				for i = 0, 17 do
					local turn = 98 + i * 9.6 + 3 * hash(i + n * 20, 1)
					if n < 3 and turn > 196 and turn < 224 then
						continue -- the window
					end
					local what = floor(hash(i + n * 20, 2) * 5)
					local tone = mix(toys[floor(hash(i + n * 20, 3) * 6) + 1], 0x2A3878, 0.42)
					local pale, dark = mix(tone, 0xBFD0FF, 0.3), 0x171B40
					local s = 1.0 + 0.35 * hash(i + n * 20, 4)
					local function draw(path: { number }, colour: number, depth: number)
						local own = {}
						for q = 1, #path, 2 do
							own[q], own[q + 1] = path[q] * s, path[q + 1] * s
						end
						room:Draw(own, turn, up + 1.6, colour, 0.4 + depth)
					end
					if what == 0 then
						draw(box(-0.95, 0, 0.95, 1.7), dark, 0)
						draw(box(-0.83, 0.1, 0.83, 1.58), tone, 0.05)
						draw(box(-0.14, 0.1, 0.14, 1.58), pale, 0.1)
						draw(oval(-0.3, 1.85, 0.34, 0.2, -0.4), pale, 0.1)
						draw(oval(0.3, 1.85, 0.34, 0.2, 0.4), pale, 0.1)
					elseif what == 1 then
						draw(oval(0, 0.85, 0.95, 0.95), dark, 0)
						draw(oval(0, 0.85, 0.83, 0.83), tone, 0.05)
						draw(oval(0, 0.85, 0.3, 0.8), pale, 0.1)
					elseif what == 2 then
						-- A bear.
						for side = -1, 1, 2 do
							draw(oval(side * 0.55, 2.0, 0.33, 0.33), dark, 0)
							draw(oval(side * 0.55, 2.0, 0.21, 0.21), tone, 0.12)
						end
						draw(oval(0, 0.6, 0.72, 0.65), dark, 0)
						draw(oval(0, 0.6, 0.6, 0.53), tone, 0.06)
						draw(oval(0, 1.5, 0.82, 0.7), dark, 0.08)
						draw(oval(0, 1.5, 0.7, 0.58), tone, 0.12)
						draw(oval(0, 1.33, 0.3, 0.2), pale, 0.16)
						for side = -1, 1, 2 do
							draw(box(side * 0.32 - 0.15, 1.58, side * 0.32 + 0.15, 1.65), dark, 0.2)
						end
					elseif what == 3 then
						-- A rocket.
						draw({ -0.75, 0, 0.75, 0, 0.5, 1.0, 0.5, 1.9, 0, 2.7, -0.5, 1.9, -0.5, 1.0 }, dark, 0)
						draw({ -0.36, 0.15, 0.36, 0.15, 0.38, 1.85, 0, 2.45, -0.38, 1.85 }, pale, 0.05)
						draw({ -0.62, 0.1, -0.38, 0.1, -0.4, 0.8 }, tone, 0.05)
						draw({ 0.62, 0.1, 0.38, 0.1, 0.4, 0.8 }, tone, 0.05)
						draw(oval(0, 1.5, 0.24, 0.24), dark, 0.1)
						draw({ -0.36, 1.9, 0.36, 1.9, 0, 2.45 }, tone, 0.1)
					else
						-- Bricks.
						for q, p in { { -0.5, 0 }, { 0.5, 0 }, { 0.05, 0.95 } } do
							draw(box(p[1] - 0.5, p[2], p[1] + 0.5, p[2] + 0.98), dark, 0)
							draw(
								box(p[1] - 0.4, p[2] + 0.1, p[1] + 0.4, p[2] + 0.88),
								if q == 2 then pale else tone,
								0.05
							)
							draw(oval(p[1], p[2] + 0.48, 0.2, 0.2), dark, 0.1)
						end
					end
				end
			end
			-- A round window, the moon looks in.
			local function pane(path: { number }, colour: number, depth: number)
				room:Draw(path, 210, 21, colour, 0.6 + depth)
			end
			pane(oval(0, 0, 3.5, 3.5), k.ink, 0)
			pane(oval(0, 0, 3.2, 3.2), 0xC9801E, 0.05)
			pane(oval(0, 0, 2.8, 2.8), k.ink, 0.1)
			pane(oval(0, 0, 2.65, 2.65), 0x5A78D8, 0.15)
			pane(oval(0.5, 0.5, 1.4, 1.4), 0xFFF6CC, 0.2)
			pane(oval(0.1, 0.9, 0.3, 0.26), 0xE8D898, 0.25)
			pane(oval(0.9, 0.1, 0.2, 0.18), 0xE8D898, 0.25)
			for i = 1, 8 do
				pane(Brush.star(-2.2 + 2.2 * hash(i, 1), -1.4 + 3 * hash(i, 2), 0.17, 0.3, 4), 0xFFFFFF, 0.2)
			end
			pane(box(-0.12, -2.7, 0.12, 2.7), k.ink, 0.3)
			pane(box(-2.7, -0.12, 2.7, 0.12), k.ink, 0.3)
		else
			-- Inside: a tent of two colours, lamps, lamps, lamps.
			local rows: { any } = { { -84, 0x1E8FA6 }, { -30, 0x1E8FA6 }, { -3, 0x35C4CC } }
			for up = 0, 84, 7 do
				table.insert(rows, { up, mix(0x35C4CC, 0x0F6E8E, min(up / 60, 1)) })
			end
			table.insert(rows, { 90, 0x0F6E8E })
			room:Wall(rows)
			local many = 24
			for i = 0, many - 1 do
				if i % 2 == 0 then
					room:Beam({ i * 15, 0 }, { i * 15, 86 }, 21, 1.4, 0xFFF4DC, 0xFFD9A0, 0.3)
					room:Beam({ i * 15, 0 }, { i * 15, -70 }, 21, 7, 0xFFF4DC, 0xE8C79A, 0.3)
				end
			end
			for n, up in { 25, 41 } do
				local count = 72 - n * 10
				for i = 0, count - 1 do
					local turn = 85 + i * 190 / count
					local sag = 3.2 * abs(sin(i / count * pi * (9 - n)))
					room:Draw(oval(0, 0, 0.72, 0.72), turn, up - sag, 0xFFE27A, 0.9)
					room:Draw(oval(0, 0, 0.4, 0.4), turn, up - sag, 0xFFFFFF, 1.0)
				end
			end
			for i = 1, 46 do
				local tone = ({ 0xF0484E, 0xFFC23A, 0xFFFFFF, 0xFF8AB0 })[i % 4 + 1]
				local a = hash(i, 5) * pi
				local u, v = 0.5 * cos(a), 0.5 * sin(a)
				room:Draw({
					-u - v * 0.4,
					-v + u * 0.4,
					u - v * 0.4,
					v + u * 0.4,
					u + v * 0.4,
					v - u * 0.4,
					-u + v * 0.4,
					-v - u * 0.4,
				}, 95 + 170 * hash(i, 1), 4 + 62 * hash(i, 2), tone, 1.2)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Toys
