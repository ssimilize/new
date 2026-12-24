--!native
--[[
	Ship: a ship in the sky, who lives below it, and an anchor (set crosswind).

		Ship.back(kit) -> thing             masts, sails, cabin: behind her. She stands on the deck at the origin; 9 to each side
		Ship.hull(kit) -> thing             the hull with its rail, 0.8 high: before her feet. 4.6 down; its bow is on the right
		Ship.anchor(kit) -> thing           hangs from the origin, 2.6 down
		Ship.chain(kit) -> thing            one long, from the origin to -Y (Reel:Line)
		Ship.kraken(kit, mood) -> thing     its head, 5 to each side, from -4 to 6.5: "grr" "oh" "shy" "happy" "sleep"
		Ship.KRAKEN                         these moods in this order
		Ship.arm(kit, kind 1|2, mirrored) -> thing     from the origin up, 10 long, its tip curls to the right; two pictures of the
		                                    same arm: show one after the other and it lives. Ship.tip(kind) -> u, v of its tip
		Ship.sail(kit) -> thing             a sail on a spar, hangs from the origin, 2 to each side, 3.6 down
		Ship.eye(kit, open) -> thing        one eye, 1 to each side
		Ship.lens(kit) -> thing             the inside of a telescope over the whole picture (Reel:Over)
		Ship.wipe(kit) -> thing             a sail over the whole picture, its lower edge at the origin
		Ship.scope(kit) -> thing            a telescope: the small end at the origin, it goes 2.2 to the right
		Ship.gull(kit, mood) -> thing       sits on the origin, one high: "sleep" "oh" "side"
		Ship.plaster(kit) -> thing          a cross of two plasters, one unit to each side
		Ship.bonk(kit) -> thing             the star of a hit
		Ship.cap(kit) -> thing              her hat once more, for a larger head: 1 to each side, its rim at the origin
		Ship.cloud(kit, kind 1..4) -> thing        a row of clouds, 22 to each side, tops at the origin: 1 near, 2 far, at dusk;
		                                    3 near, 4 far, at sunrise
		Ship.sky(kit, kind 1|2) -> thing    Room: 1 dusk, 2 sunrise
		Ship.boat(kit, kind 1..3, mirrored) -> thing   a toy ship, 1 to each side, sails to the right: red, blue, gold sail
]]
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, min, abs = math.sin, math.cos, math.pi, math.floor, math.min, math.abs
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Ship = {}

local function colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local ink = mix(c.main, 0x1A0C20, 0.82)
	return {
		ink = ink,
		red = c.main,
		wine = mix(c.main, ink, 0.45),
		cream = mix(c.second, 0xFFF4DC, 0.5),
		sand = mix(c.second, 0xC98F58, 0.42),
		gold = c.metal,
		coin = mix(c.metal, 0xFFFFFF, 0.55),
		wood = 0xA8623A,
		plank = 0x8A4A30,
		light = 0xCF8A50,
		iron = 0x57637E,
		steel = 0x9FB0C8,
		skin = 0x7A5AF0,
		shade = 0x5638C4,
		belly = 0xC3A6FF,
		cup = 0xFF9BC8,
		white = 0xFFFDF6,
	}
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 71.3 + n * 133.7) * 6143.3
	return x - floor(x)
end
local function make(kit: Any, key: string, mirrored: boolean?, fn: (Any, Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "ship." .. key .. (if mirrored then "m" else ""), function(w, c)
		local card = Toon.card(w, mirrored)
		fn(card, colours(w, c), w.Colour.mix, w)
		return card.shape
	end, CARD)
end

-- ─── The ship ────────────────────────────────────────────────────────────────────────

local function patch(card: Any, k: Any, u: number, v: number, s: number)
	card:Fill(box(u - s, v - s, u + s, v + s), k.red)
	for i = -1, 1 do
		for _, p in { { i * 0.7, 1 }, { i * 0.7, -1 }, { 1, i * 0.7 }, { -1, i * 0.7 } } do
			local x, y = u + p[1] * s, v + p[2] * s
			local flat = abs(p[2]) == 1
			card:Line(
				if flat
					then { { x, y - s * 0.22 }, { x, y + s * 0.22 } }
					else { { x - s * 0.22, y }, { x + s * 0.22, y } },
				s * 0.12,
				k.ink,
				1
			)
		end
	end
end

-- A sail full of wind: it hangs from a spar, its lower edge is a bow.
local function cloth(card: Any, k: Any, u: number, v: number, half: number, tall: number, bow: number)
	local path = Brush.smooth({
		{ u - half, v },
		{ u + half, v },
		{ u + half * 1.12, v - tall * 0.5 },
		{ u + half * 0.98, v - tall },
		{ u, v - tall + bow },
		{ u - half * 0.98, v - tall },
		{ u - half * 1.12, v - tall * 0.5 },
	}, true, 4)
	card:Rim(path, 0.14, k.ink)
	card:Fill(path, k.cream)
	for i = -1, 1 do
		card:Line({
			{ u + i * half * 0.5, v - 0.1 },
			{ u + i * half * 0.58, v - tall * 0.5 },
			{ u + i * half * 0.5, v - tall + bow * (if i == 0 then 1.15 else 0.7) },
		}, { 0.05, 0.12, 0.05 }, k.sand, 4)
	end
	card:Line({ { u - half * 1.18, v }, { u + half * 1.18, v } }, 0.42, k.ink, 1)
	card:Line({ { u - half * 1.14, v }, { u + half * 1.14, v } }, 0.2, k.wood, 1)
	for side = -1, 1, 2 do
		card:Fill(oval(u + side * half * 1.17, v, 0.24, 0.24), k.ink)
		card:Fill(oval(u + side * half * 1.17, v, 0.15, 0.15), k.gold)
	end
end

function Ship.back(kit: Any): Any
	return make(kit, "back", false, function(card, k)
		card.step = 0.008
		-- Ropes from the tops to the ends.
		for _, p in
			{
				{ -4.4, 14.2, -8.6, 2.4 },
				{ -4.4, 14.2, 4.6, 10.6 },
				{ 4.6, 10.6, 9.6, 2.4 },
				{ -4.4, 8.4, 0.4, 0.6 },
			}
		do
			card:Line({ { p[1], p[2] }, { p[3], p[4] } }, 0.1, k.ink, 1)
		end
		-- Masts.
		for _, m in { { -4.4, 14.6, 0.34 }, { 4.6, 11.0, 0.28 } } do
			card:Fill(box(m[1] - m[3] - 0.1, 0, m[1] + m[3] + 0.1, m[2] + 0.1), k.ink)
			card:Fill(box(m[1] - m[3], 0, m[1] + m[3], m[2]), k.wood)
			card:Fill(box(m[1] - m[3], 0, m[1] - m[3] * 0.3, m[2]), k.light)
			card:Fill(oval(m[1], m[2] + 0.1, 0.36, 0.36), k.ink)
			card:Fill(oval(m[1], m[2] + 0.1, 0.25, 0.25), k.gold)
		end
		-- The flag: a feather.
		local flag = soft({
			{ -4.3, 14.4 },
			{ -5.6, 14.9 },
			{ -7.0, 14.3 },
			{ -8.0, 14.7 },
			{ -7.4, 13.4 },
			{ -5.8, 13.6 },
			{ -4.3, 13.0 },
		}, 4)
		card:Rim(flag, 0.14, k.ink)
		card:Fill(flag, k.red)
		card:Fill(Brush.star(-5.6, 14.1, 0.5, 0.5, 5, 0.2), k.gold)
		cloth(card, k, -4.4, 12.4, 2.5, 3.5, 0.7)
		cloth(card, k, -4.4, 8.4, 3.3, 5.6, 1.2)
		patch(card, k, -5.9, 5.6, 0.75)
		patch(card, k, -3.2, 10.4, 0.5)
		cloth(card, k, 4.6, 9.8, 2.2, 5.4, 1.0)
		patch(card, k, 5.4, 6.6, 0.62)
		-- The cabin at the stern, somebody has left the light on.
		local cabin = { -8.9, 0, -6.0, 0, -6.0, 3.4, -9.4, 3.7 }
		card:Rim(cabin, 0.14, k.ink)
		card:Fill(cabin, k.plank)
		card:Fill({ -9.5, 3.6, -5.8, 3.2, -5.6, 3.8, -9.9, 4.3 }, k.ink)
		card:Fill({ -9.4, 3.72, -5.85, 3.35, -5.72, 3.66, -9.7, 4.12 }, k.red)
		local pane = oval(-7.4, 1.9, 0.72, 0.86)
		card:Rim(pane, 0.13, k.ink)
		card:Fill(pane, 0xFFD968)
		card:Fill(oval(-7.6, 2.1, 0.36, 0.46), 0xFFF3B8)
		card:Fill(box(-7.46, 1.05, -7.34, 2.76), k.ink)
		-- The wheel, behind her.
		card:Ring(oval(-1.75, 2.2, 1.0, 1.0), 0.42, k.ink)
		for i = 0, 7 do
			local a = i * pi / 4
			card:Line({ { -1.75, 2.2 }, { -1.75 + 1.42 * cos(a), 2.2 + 1.42 * sin(a) } }, 0.24, k.ink, 1)
			card:Line({ { -1.75, 2.2 }, { -1.75 + 1.36 * cos(a), 2.2 + 1.36 * sin(a) } }, 0.12, k.light, 1)
		end
		card:Ring(oval(-1.75, 2.2, 1.0, 1.0), 0.22, k.wood)
		card:Fill(oval(-1.75, 2.2, 0.3, 0.3), k.gold)
		card:Fill(box(-1.95, 0, -1.55, 1.1), k.plank)
	end)
end

function Ship.hull(kit: Any): Any
	return make(kit, "hull", false, function(card, k)
		card.step = 0.008
		-- Whom it carries before it: a golden duck.
		card:Line({ { 8.4, 1.4 }, { 10.2, 2.8 }, { 12.2, 3.6 } }, { 0.7, 0.55, 0.3 }, k.ink, 4)
		card:Line({ { 8.4, 1.4 }, { 10.2, 2.8 }, { 12.1, 3.55 } }, { 0.42, 0.3, 0.12 }, k.wood, 4)
		local duck = soft({
			{ 8.6, 1.0 },
			{ 9.3, 1.5 },
			{ 9.5, 2.3 },
			{ 10.4, 2.55 },
			{ 10.8, 1.8 },
			{ 10.3, 0.7 },
			{ 9.0, -0.3 },
		}, 4)
		card:Rim(duck, 0.14, k.ink)
		card:Fill(duck, k.gold)
		card:Fill(oval(10.05, 2.2, 0.8, 0.74), k.ink)
		card:Fill(oval(10.05, 2.2, 0.66, 0.6), k.gold)
		card:Fill(oval(9.8, 2.45, 0.22, 0.14, 0.5), k.coin)
		local bill = soft({ { 10.5, 2.35 }, { 11.4, 2.25 }, { 11.4, 1.9 }, { 10.5, 1.85 } }, 3)
		card:Rim(bill, 0.12, k.ink)
		card:Fill(bill, 0xFF9A3C)
		card:Fill(oval(10.3, 2.42, 0.11, 0.15), k.ink)
		local path = Brush.smooth({
			{ -9.6, 1.9 },
			{ -7.0, 1.1 },
			{ -3, 0.78 },
			{ 2, 0.8 },
			{ 6.2, 1.2 },
			{ 9.3, 2.5 },
			{ 8.9, 0.4 },
			{ 7.2, -2.5 },
			{ 3.4, -4.4 },
			{ -3.6, -4.6 },
			{ -7.4, -3.4 },
			{ -9.2, -0.8 },
		}, true, 5)
		card:Rim(path, 0.17, k.ink)
		card:Fill(path, k.wood)
		-- Planks: lines that follow the hull.
		for i = 1, 5 do
			local s = i / 6
			card:Line({
				{ -9.2 + 1.9 * s, 1.0 - 4.2 * s },
				{ -4.5, -0.1 - 4.2 * s },
				{ 2.5, -0.1 - 4.1 * s },
				{ 8.9 - 3.2 * s * s - 0.6 * s, 1.2 - 4.4 * s },
			}, { 0.05, 0.13, 0.13, 0.05 }, k.plank, 5)
		end
		for i = 1, 26 do
			local u, v = -7.6 + 14.6 * hash(i, 1), -0.6 - 3.0 * hash(i, 2)
			card:Line(
				{ { u, v }, { u + 0.5 + 0.7 * hash(i, 3), v } },
				0.07,
				if i % 2 == 0 then k.light else k.plank,
				1
			)
		end
		-- The rail, red with gold.
		local rail = {
			{ -9.5, 1.55 },
			{ -7.0, 0.78 },
			{ -3, 0.46 },
			{ 2, 0.48 },
			{ 6.2, 0.86 },
			{ 9.15, 2.1 },
		}
		card:Line(rail, 0.78, k.ink, 5)
		card:Line(rail, 0.52, k.red, 5)
		local gold = {}
		for i, p in rail do
			gold[i] = { p[1], p[2] - 0.62 }
		end
		card:Line(gold, 0.2, k.gold, 5)
		-- Round windows with somebody in them.
		for i = 0, 4 do
			local u = -5.6 + i * 2.7
			local v = -1.55 + 0.05 * (i - 2) ^ 2
			card:Fill(oval(u, v, 0.72, 0.72), k.ink)
			card:Fill(oval(u, v, 0.6, 0.6), k.gold)
			card:Fill(oval(u, v, 0.43, 0.43), if i == 3 then 0x3A2036 else 0xFFD968)
			if i == 3 then
				for side = -1, 1, 2 do
					card:Fill(oval(u + side * 0.16, v + 0.02, 0.1, 0.13), k.white)
					card:Fill(oval(u + side * 0.16 + 0.03, v, 0.05, 0.07), k.ink)
				end
			else
				card:Fill(oval(u - 0.12, v + 0.14, 0.16, 0.12), 0xFFF3B8)
			end
		end
	end)
end

function Ship.anchor(kit: Any): Any
	return make(kit, "anchor", false, function(card, k)
		for pass = 1, 2 do
			local much = if pass == 1 then 0.24 else 0
			local tone = if pass == 1 then k.ink else k.iron
			card:Ring(oval(0, -0.3, 0.27, 0.27), 0.17 + much, tone)
			card:Line({ { 0, -0.5 }, { 0, -2.4 } }, 0.32 + much, tone, 1)
			card:Line({ { -0.62, -0.85 }, { 0.62, -0.85 } }, 0.24 + much, tone, 1)
			card:Line(
				{ { -1.05, -1.5 }, { -0.82, -2.15 }, { 0, -2.5 }, { 0.82, -2.15 }, { 1.05, -1.5 } },
				{ 0.2 + much, 0.32 + much, 0.4 + much, 0.32 + much, 0.2 + much },
				tone,
				5
			)
			for side = -1, 1, 2 do
				local tip = { side * 1.05, -1.22, side * 0.68, -1.72, side * 1.32, -1.86 }
				card:Fill(Toon.grow(tip, much / 2), tone)
			end
		end
		card:Line({ { -0.07, -0.6 }, { -0.07, -2.2 } }, 0.09, k.steel, 1)
		card:Fill(oval(0, -0.85, 0.13, 0.13), k.gold)
	end)
end

function Ship.chain(kit: Any): Any
	return make(kit, "chain", false, function(card, k)
		card.step = 0.002
		for i = 0, 15 do
			local v = -(i + 0.5) / 16
			card:Fill(oval(0, v, if i % 2 == 0 then 0.15 else 0.09, 0.04), k.ink)
			card:Fill(oval(0, v, if i % 2 == 0 then 0.09 else 0.04, 0.026), k.steel)
		end
	end)
end

function Ship.sail(kit: Any): Any
	return make(kit, "sail", false, function(card, k)
		cloth(card, k, 0, 0, 1.9, 3.5, 0.6)
		patch(card, k, 0.5, -1.7, 0.5)
	end)
end

-- ─── Who lives below ─────────────────────────────────────────────────────────────────

Ship.KRAKEN = { "grr", "oh", "shy", "happy", "sleep" }

function Ship.kraken(kit: Any, mood: string): Any
	return make(kit, "kraken" .. mood, false, function(card, k, mix)
		local head = Brush.smooth({
			{ -3.6, -3.9 },
			{ 0, -4.3 },
			{ 3.6, -3.9 },
			{ 4.95, -1.4 },
			{ 4.6, 0.8 },
			{ 3.9, 2.6 },
			{ 3.7, 4.4 },
			{ 1.9, 6.1 },
			{ -0.4, 6.5 },
			{ -2.6, 5.7 },
			{ -4.0, 3.9 },
			{ -4.0, 2.2 },
			{ -4.7, 0.6 },
			{ -4.95, -1.6 },
		}, true, 5)
		card:Rim(head, 0.22, k.ink)
		card:Fill(head, k.shade)
		local light = {}
		for i = 1, #head, 2 do
			light[i], light[i + 1] = head[i] * 0.93 - 0.18, head[i + 1] * 0.94 + 0.22
		end
		card:Fill(light, k.skin)
		card:Fill(oval(-1.7, 4.6, 1.15, 0.6, 0.5), mix(k.skin, 0xFFFFFF, 0.55))
		card:Fill(oval(-3.0, 3.4, 0.26, 0.34), mix(k.skin, 0xFFFFFF, 0.55))
		for _, p in
			{
				{ 1.7, 4.5, 0.55 },
				{ 2.6, 3.4, 0.35 },
				{ 0.7, 3.4, 0.3 },
				{ 1.2, 5.4, 0.26 },
				{ 4.1, -0.2, 0.3 },
				{ -4.2, -0.6, 0.34 },
			}
		do
			card:Fill(oval(p[1], p[2], p[3], p[3] * 0.85), k.shade)
		end
		card:Fill(oval(0, -2.7, 3.0, 1.25), mix(k.skin, k.belly, 0.5))
		-- The bump.
		card:Fill(oval(-2.5, 5.75, 1.02, 0.86, 0.5), k.ink)
		card:Fill(oval(-2.45, 5.65, 0.85, 0.7, 0.5), 0xFF7FA6)
		card:Fill(oval(-2.7, 5.95, 0.32, 0.2, 0.5), 0xFFD0DE)
		-- Two eyes, each as large as a cart.
		for side = -1, 1, 2 do
			local u, v = side * 2.05, 0.1
			card:Fill(
				oval(u + side * 1.35, v - 1.55, 0.95, 0.5),
				if mood == "shy" or mood == "happy" then 0xFF7FB8 else mix(k.skin, 0xFF7FB8, 0.4)
			)
			if mood == "happy" or mood == "sleep" then
				local up = if mood == "happy" then 1 else -0.8
				card:Line(
					{ { u - 1.15, v - 0.45 * up }, { u, v + 0.75 * up }, { u + 1.15, v - 0.45 * up } },
					{ 0.3, 0.5, 0.3 },
					k.ink,
					6
				)
				continue
			end
			local big = if mood == "oh" then 1.12 else 1
			card:Fill(oval(u, v, 1.56 * big, 1.68 * big), k.ink)
			card:Fill(oval(u, v, 1.36 * big, 1.48 * big), 0xFFF6C8)
			local du, dv = 0, 0
			if mood == "shy" then
				du, dv = 0.42, -0.42
			elseif mood == "grr" then
				du = -side * 0.28
			end
			local iris = if mood == "oh" then 0.72 else 0.95
			card:Fill(oval(u + du, v + dv, iris, iris * 1.1), 0xF2A21E)
			card:Fill(oval(u + du, v + dv, iris * 0.72, iris * 0.86), k.ink)
			card:Fill(oval(u + du - 0.3, v + dv + 0.42, iris * 0.32, iris * 0.34), 0xFFFFFF)
			card:Fill(oval(u + du + 0.28, v + dv - 0.36, iris * 0.15, iris * 0.16), 0xFFFFFF)
			if mood == "grr" then
				-- A heavy lid.
				local lid = {
					u - side * 1.62,
					v + 0.25,
					u + side * 1.72,
					v + 1.25,
					u + side * 1.6,
					v + 2.1,
					u - side * 1.5,
					v + 1.9,
				}
				card:Fill(lid, k.skin)
				card:Line({ { u - side * 1.7, v + 0.2 }, { u + side * 1.75, v + 1.25 } }, 0.34, k.ink, 1)
			elseif mood == "shy" then
				card:Fill(
					{ u - 1.6, v + 0.95, u + 1.6, v + 0.95, u + 1.5, v + 1.9, u - 1.5, v + 1.9 },
					k.skin
				)
				card:Line({ { u - 1.5, v + 0.95 }, { u, v + 1.12 }, { u + 1.5, v + 0.95 } }, 0.24, k.ink, 3)
			end
		end
		local v = -2.35
		if mood == "grr" then
			card:Line(
				{ { -0.9, v - 0.45 }, { 0, v + 0.15 }, { 0.9, v - 0.45 } },
				{ 0.22, 0.34, 0.22 },
				k.ink,
				5
			)
		elseif mood == "oh" then
			card:Fill(oval(0, v - 0.2, 0.42, 0.55), k.ink)
			card:Fill(oval(0, v - 0.45, 0.24, 0.2), 0xFF7A9C)
		elseif mood == "happy" then
			local laugh = soft({
				{ -1.25, v + 0.35 },
				{ 0, v + 0.18 },
				{ 1.25, v + 0.35 },
				{ 0.75, v - 0.85 },
				{ -0.75, v - 0.85 },
			}, 5)
			card:Fill(laugh, k.ink)
			card:Fill(oval(0, v - 0.62, 0.6, 0.28), 0xFF7A9C)
			card:Fill({ -0.35, v + 0.22, 0.2, v + 0.2, 0.18, v - 0.12, -0.32, v - 0.1 }, k.white)
		elseif mood == "shy" then
			card:Line(
				{ { -0.6, v }, { -0.2, v + 0.18 }, { 0.2, v - 0.14 }, { 0.6, v + 0.08 } },
				{ 0.16, 0.24, 0.16 },
				k.ink,
				5
			)
		else
			card:Line({ { -0.5, v + 0.1 }, { 0, v - 0.2 }, { 0.5, v + 0.1 } }, { 0.16, 0.26, 0.16 }, k.ink, 5)
		end
	end)
end

local ARMS = {
	{
		{ 0, -1 },
		{ 0.9, 2.2 },
		{ 0.5, 4.8 },
		{ -0.7, 7.0 },
		{ -0.4, 9.0 },
		{ 0.8, 9.9 },
		{ 1.9, 9.2 },
		{ 1.6, 8.2 },
		{ 0.9, 8.4 },
	},
	{
		{ 0, -1 },
		{ -0.4, 2.2 },
		{ 0.6, 4.6 },
		{ 0.5, 6.9 },
		{ -0.5, 8.8 },
		{ 0.2, 10.2 },
		{ 1.5, 10.1 },
		{ 1.7, 9.0 },
		{ 1.0, 8.8 },
	},
}
local THICK = { 2.1, 1.9, 1.6, 1.3, 1.02, 0.8, 0.6, 0.42, 0.26 }

function Ship.tip(kind: number): (number, number)
	local p = ARMS[kind][6]
	return p[1], p[2]
end

function Ship.arm(kit: Any, kind: number, mirrored: boolean?): Any
	return make(kit, "arm" .. kind, mirrored, function(card, k)
		local line, rim, inner = ARMS[kind], {}, {}
		for i, much in THICK do
			rim[i], inner[i] = much + 0.42, much * 0.62
		end
		card:Line(line, rim, k.ink, 6)
		card:Line(line, THICK, k.shade, 6)
		local lit = {}
		for i, p in line do
			lit[i] = { p[1] - 0.13 * THICK[i], p[2] + (if i > 5 then 0.08 else 0) }
		end
		card:Line(lit, inner, k.skin, 6)
		-- Cups along its right side.
		for i = 1, 7 do
			local a, b = line[i], line[i + 1]
			for n = 0, 1 do
				local s = n * 0.5
				local u, v = a[1] + (b[1] - a[1]) * s, a[2] + (b[2] - a[2]) * s
				local long = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
				local nu, nv = (b[2] - a[2]) / long, -(b[1] - a[1]) / long
				local thick = THICK[i] + (THICK[i + 1] - THICK[i]) * s
				local r = thick * 0.19
				if i > 1 or n > 0 then
					card:Fill(oval(u + nu * thick * 0.33, v + nv * thick * 0.33, r * 1.15, r * 1.15), k.cup)
					card:Fill(
						oval(u + nu * thick * 0.33, v + nv * thick * 0.33, r * 0.55, r * 0.55),
						0xC85A98
					)
				end
			end
		end
	end)
end

function Ship.eye(kit: Any, open: boolean): Any
	return make(kit, "eye" .. (if open then "1" else "0"), false, function(card, k)
		card:Fill(oval(0, 0, 1.9, 1.7), k.skin)
		card:Fill(oval(0, 0, 1.12, 1.12), k.ink)
		if open then
			card:Fill(oval(0, 0, 1, 1), 0xFFF6C8)
			card:Fill(oval(0, 0, 0.72, 0.74), 0xF2A21E)
			for i = 0, 17 do
				local a = i / 18 * 2 * pi
				card:Line(
					{ { 0.45 * cos(a), 0.45 * sin(a) }, { 0.68 * cos(a), 0.7 * sin(a) } },
					0.03,
					0xC4700E,
					1
				)
			end
			card:Fill(oval(0, 0, 0.5, 0.54), k.ink)
			card:Fill(oval(-0.22, 0.28, 0.17, 0.18), 0xFFFFFF)
			card:Fill(oval(0.2, -0.22, 0.08, 0.08), 0xFFFFFF)
			-- And in the eye, very small: she.
			card:Fill(oval(0.02, -0.02, 0.1, 0.1), k.red)
			card:Fill(oval(0.02, 0.09, 0.07, 0.07), 0xFFD9B8)
		else
			card:Fill(oval(0, 0, 1.0, 1.0), k.shade)
			card:Line({ { -0.95, -0.12 }, { 0, -0.42 }, { 0.95, -0.12 } }, { 0.06, 0.12, 0.06 }, k.ink, 6)
			for i = -2, 2 do
				card:Line(
					{ { i * 0.34, -0.36 + 0.05 * i * i }, { i * 0.44, -0.62 + 0.07 * i * i } },
					0.06,
					k.ink,
					1
				)
			end
		end
	end)
end

-- ─── Small things ────────────────────────────────────────────────────────────────────

function Ship.lens(kit: Any): Any
	return make(kit, "lens", false, function(card, k)
		local many = 40
		local function round(r: number): { Any }
			local list = {}
			for i = 0, many do
				local a = i / many * 2 * pi
				list[i + 1] = { r * cos(a), r * sin(a) }
			end
			return list
		end
		-- A dark plate with a hole: strips from the hole out to the edge.
		local a, b = round(0.92), round(3.4)
		for i = 1, many do
			card:Fill(
				{ a[i][1], a[i][2], b[i][1], b[i][2], b[i + 1][1], b[i + 1][2], a[i + 1][1], a[i + 1][2] },
				0x160A1C
			)
			card:Up(-0.012)
		end
		card:Up(0.012)
		card:Ring(oval(0, 0, 0.93, 0.93), 0.05, k.gold)
		card:Ring(oval(0, 0, 0.99, 0.99), 0.03, k.wine)
		for i = 0, 11 do
			local t = i / 12 * 2 * pi
			card:Line({ { 0.84 * cos(t), 0.84 * sin(t) }, { 0.9 * cos(t), 0.9 * sin(t) } }, 0.018, k.ink, 1)
		end
		card:Line({ { -0.14, 0 }, { 0.14, 0 } }, 0.014, k.ink, 1)
		card:Line({ { 0, -0.14 }, { 0, 0.14 } }, 0.014, k.ink, 1)
		card:Line({ { -0.72, 0.2 }, { -0.58, 0.5 }, { -0.36, 0.68 } }, { 0.02, 0.06, 0.02 }, 0xFFFFFF, 4)
	end)
end

function Ship.wipe(kit: Any): Any
	return make(kit, "wipe", false, function(card, k)
		local path = { 3.4, 5.4, -3.4, 5.4 }
		local edge = {}
		for i = 0, 24 do
			local u = -3.4 + i * 6.8 / 24
			local v = 0.16 * abs(sin(u * 1.9))
			table.insert(path, u)
			table.insert(path, v)
			edge[i + 1] = { u, v }
		end
		card:Fill(path, k.cream)
		for i = -4, 4 do
			card:Line(
				{ { i * 0.72, 0.1 }, { i * 0.75 + 0.05, 1.2 }, { i * 0.7, 2.6 } },
				{ 0.02, 0.05, 0.02 },
				k.sand,
				4
			)
		end
		card:Line(edge, 0.07, k.ink, 1)
		card:Line(edge, 0.03, k.sand, 1)
		patch(card, k, -0.95, 1.2, 0.36)
		patch(card, k, 1.15, 0.85, 0.24)
	end)
end

function Ship.scope(kit: Any): Any
	return make(kit, "scope", false, function(card, k)
		for i, p in { { 0, 0.8, 0.16, k.gold }, { 0.7, 1.5, 0.22, k.red }, { 1.4, 2.2, 0.3, k.gold } } do
			card:Fill(box(p[1] - 0.07, -p[3] - 0.07, p[2] + 0.07, p[3] + 0.07), k.ink)
			card:Fill(box(p[1], -p[3], p[2], p[3]), p[4])
			card:Fill(box(p[1], p[3] * 0.3, p[2], p[3] * 0.7), if i == 2 then 0xF07A74 else k.coin)
		end
		card:Fill(box(2.12, -0.4, 2.36, 0.4), k.ink)
		card:Fill(box(2.18, -0.34, 2.3, 0.34), k.coin)
	end)
end

function Ship.gull(kit: Any, mood: string): Any
	return make(kit, "gull" .. mood, false, function(card, k)
		for side = -1, 1, 2 do
			card:Line({ { side * 0.13, 0.2 }, { side * 0.15, 0 }, { side * 0.27, 0 } }, 0.07, 0xFF8A2E, 1)
		end
		local body = soft(
			{ { -0.42, 0.42 }, { 0, 0.14 }, { 0.42, 0.42 }, { 0.34, 0.9 }, { 0, 1.08 }, { -0.34, 0.9 } },
			5
		)
		card:Rim(body, 0.065, k.ink)
		card:Fill(body, k.white)
		for side = -1, 1, 2 do
			local wing = soft(
				{ { side * 0.3, 0.72 }, { side * 0.5, 0.5 }, { side * 0.36, 0.18 }, { side * 0.2, 0.42 } },
				4
			)
			card:Rim(wing, 0.05, k.ink)
			card:Fill(wing, 0xB9C6DC)
		end
		card:Fill(oval(0, 1.02, 0.38, 0.35), k.ink)
		card:Fill(oval(0, 1.02, 0.32, 0.29), k.white)
		-- A small red cloth, it is on duty.
		card:Fill(
			soft({ { -0.34, 1.17 }, { 0, 1.24 }, { 0.34, 1.17 }, { 0.22, 1.39 }, { -0.22, 1.39 } }, 3),
			k.red
		)
		card:Fill({ 0.28, 1.2, 0.54, 1.33, 0.5, 1.1 }, k.red)
		for side = -1, 1, 2 do
			local u, v = side * 0.16, 1.07
			if mood == "sleep" then
				card:Line(
					{ { u - 0.09, v }, { u, v - 0.05 }, { u + 0.09, v } },
					{ 0.035, 0.055, 0.035 },
					k.ink,
					3
				)
			elseif mood == "oh" then
				card:Fill(oval(u, v, 0.12, 0.14), k.ink)
				card:Fill(oval(u, v, 0.09, 0.11), 0xFFFFFF)
				card:Fill(oval(u, v, 0.035, 0.045), k.ink)
			else
				card:Fill(oval(u + 0.05, v, 0.055, 0.075), k.ink)
				card:Fill(oval(u + 0.07, v + 0.03, 0.02, 0.025), 0xFFFFFF)
			end
		end
		local beak = if mood == "oh"
			then soft({ { -0.12, 0.96 }, { 0, 1.02 }, { 0.12, 0.96 }, { 0, 0.7 } }, 3)
			else soft({ { -0.12, 0.96 }, { 0, 1.0 }, { 0.12, 0.96 }, { 0, 0.82 } }, 3)
		card:Rim(beak, 0.04, k.ink)
		card:Fill(beak, 0xFFA02E)
	end)
end

function Ship.plaster(kit: Any): Any
	return make(kit, "plaster", false, function(card, k)
		for i = 0, 1 do
			local a = if i == 0 then 0.6 else -0.75
			local c, s = cos(a), sin(a)
			local function at(u: number, v: number): (number, number)
				return u * c - v * s, u * s + v * c
			end
			local path = {}
			for _, p in
				{ { -0.86, -0.24 }, { 0.86, -0.24 }, { 1, 0 }, { 0.86, 0.24 }, { -0.86, 0.24 }, { -1, 0 } }
			do
				local u, v = at(p[1], p[2])
				table.insert(path, u)
				table.insert(path, v)
			end
			card:Rim(path, 0.09, k.ink)
			card:Fill(path, 0xFFD9A8)
			for n = -1, 1, 2 do
				for m = -1, 1, 2 do
					local u, v = at(n * 0.62, m * 0.09)
					card:Fill(oval(u, v, 0.045, 0.045), 0xD98E5C)
				end
			end
		end
		card:Fill({ -0.22, -0.2, 0.22, -0.2, 0.22, 0.2, -0.22, 0.2 }, 0xFFF3DC)
		card:Fill(Brush.star(0, 0, 0.17, 0.5, 5), k.red)
	end)
end

function Ship.bonk(kit: Any): Any
	return make(kit, "bonk", false, function(card, k)
		card:Fill(Brush.star(0, 0, 1.18, 0.55, 9, 0.1), k.ink)
		card:Fill(Brush.star(0, 0, 1.0, 0.56, 9, 0.1), 0xFFD23C)
		card:Fill(Brush.star(0, 0, 0.62, 0.58, 9, 0.25), 0xFFF7D0)
	end)
end

function Ship.cap(kit: Any): Any
	return make(kit, "cap", false, function(card, k)
		local feather = soft(
			{ { 0.3, 0.6 }, { 0.72, 1.3 }, { 1.4, 1.42 }, { 1.72, 1.0 }, { 1.3, 1.02 }, { 0.8, 0.8 } },
			4
		)
		card:Rim(feather, 0.07, k.ink)
		card:Fill(feather, k.white)
		card:Line({ { 0.45, 0.72 }, { 0.85, 1.12 }, { 1.45, 1.22 } }, { 0.05, 0.07, 0.03 }, k.sand, 4)
		local hat = soft({
			{ -1.05, 0.42 },
			{ -0.5, 0.06 },
			{ 0, -0.04 },
			{ 0.5, 0.06 },
			{ 1.05, 0.42 },
			{ 0.5, 0.86 },
			{ 0, 1.02 },
			{ -0.5, 0.86 },
		}, 5)
		card:Rim(hat, 0.09, k.ink)
		card:Fill(hat, 0x2E2230)
		card:Line(
			{ { -1.02, 0.46 }, { -0.5, 0.16 }, { 0, 0.06 }, { 0.5, 0.16 }, { 1.02, 0.46 } },
			{ 0.07, 0.13, 0.13, 0.13, 0.07 },
			k.gold,
			5
		)
		card:Fill(Brush.star(0.02, 0.5, 0.3, 0.5, 5), k.ink)
		card:Fill(Brush.star(0.02, 0.5, 0.23, 0.5, 5), k.gold)
	end)
end

-- ─── The sky ─────────────────────────────────────────────────────────────────────────

function Ship.cloud(kit: Any, kind: number): Any
	return make(kit, "cloud" .. kind, false, function(card)
		card.step = 0.03
		local tones = ({
			{ 0x8C7FD0, 0xB3A3E8, 0xD9CBFA },
			{ 0x5A4FA6, 0x7A6CC4, 0x9384D8 },
			{ 0xFFB48A, 0xFFD9A8, 0xFFF6DE },
			{ 0xF58CA0, 0xFFAFA0, 0xFFCBA6 },
		})[kind]
		for layer = 1, 3 do
			local low = (layer - 1) * 1.15
			card:Fill(box(-22, -12, 22, -low - 1.1), tones[layer])
			for i = 0, 15 do
				local u = -22 + i * 2.95 + 1.3 * hash(i + kind * 40, layer)
				local r = 1.5 + 1.2 * hash(i + kind * 40, layer + 5)
				local bump = {}
				for n = 0, 12 do
					local a = n / 12 * pi
					table.insert(bump, u + r * 1.25 * cos(a))
					table.insert(bump, -low - r * 0.86 + r * 0.86 * sin(a))
				end
				table.insert(bump, u - r * 1.25)
				table.insert(bump, -low - 3)
				table.insert(bump, u + r * 1.25)
				table.insert(bump, -low - 3)
				card:Fill(bump, tones[layer])
				card:Up(-0.028)
			end
			card:Up(0.03)
		end
	end)
end

function Ship.sky(kit: Any, kind: number): Any
	return Toon.thing(kit, "ship.sky" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = 46, sides = 40 })
		local day = kind == 2
		local low, mid, top = 0xC79AE8, 0x5C4AB4, 0x1C1C5C
		if day then
			low, mid, top = 0xFFE08A, 0xFF8FA0, 0x5A7BF0
		end
		local rows: { any } = { { -84, low } }
		for up = -36, 84, 6 do
			local s = (up + 6) / 72
			table.insert(rows, {
				up,
				if s < 0
					then low
					elseif s < 0.45 then mix(low, mid, s / 0.45)
					else mix(mid, top, min((s - 0.45) / 0.4, 1)),
			})
		end
		table.insert(rows, { 90, top })
		room:Wall(rows)
		if day then
			for i = 0, 17 do
				local a = i / 18 * 2 * pi
				room:Beam(
					{ 180 + 7 * cos(a), 13 + 7 * sin(a) },
					{ 180 + 62 * cos(a), 13 + 62 * sin(a) },
					1.6,
					10,
					0xFFF3B4,
					mix(mid, 0xFFE2A8, 0.4),
					0.3
				)
			end
			room:Draw(oval(0, 0, 9.4, 9.4), 180, 13, 0xFFE9A0, 0.6)
			room:Draw(oval(0, 0, 7.6, 7.6), 180, 13, 0xFFFBE6, 0.8)
		else
			for i = 1, 110 do
				local turn, up = 180 + (hash(i, 1) - 0.5) * 220, 12 + 62 * hash(i, 2)
				room:Draw(
					Brush.star(0, 0, 0.16 + 0.42 * hash(i, 3) ^ 2, 0.34, 4),
					turn,
					up,
					if i % 3 == 0 then 0xFFD9F4 else 0xFFFFFF,
					0.8
				)
			end
		end
		-- Islands far away.
		for i = 0, 6 do
			local turn, up = 96 + i * 27 + 9 * hash(i, 7), -1 + 13 * hash(i, 8)
			if abs(turn - 180) > 18 then
				local s = 1.4 + 1.6 * hash(i, 9)
				local own = if day then mix(0xF58CA0, low, 0.35) else mix(0x5C4AB4, low, 0.2)
				room:Draw({ -s * 1.5, 0, 0, -s * 1.9, s * 1.4, 0 }, turn, up, mix(own, 0x3A2A78, 0.25), 1)
				room:Draw(oval(0, 0, s * 1.55, s * 0.42), turn, up, own, 1.2)
				room:Draw(oval(-0.35 * s, 0.6 * s, 0.5 * s, 0.44 * s), turn, up, own, 1.1)
				room:Draw(oval(0.4 * s, 0.5 * s, 0.36 * s, 0.32 * s), turn, up, own, 1.1)
			end
		end
		return room.shape
	end, Room.PLAIN)
end

-- ─── A fleet as small as hands ───────────────────────────────────────────────────────

function Ship.boat(kit: Any, kind: number, mirrored: boolean?): Any
	return make(kit, "boat" .. kind, mirrored, function(card, k)
		local tone = ({ k.red, 0x3D8BE8, k.gold })[kind]
		local mast = box(-0.05, -0.1, 0.05, 1.25)
		card:Rim(mast, 0.05, k.ink)
		card:Fill(mast, k.wood)
		card:Fill({ 0.0, 1.32, -0.42, 1.2, 0.0, 1.06 }, k.ink)
		card:Fill({ -0.02, 1.27, -0.32, 1.19, -0.02, 1.1 }, tone)
		local sail = soft({ { 0.1, 1.02 }, { 0.62, 0.66 }, { 0.72, 0.18 }, { 0.1, 0.12 } }, 4)
		local back = soft({ { -0.12, 0.92 }, { -0.12, 0.12 }, { -0.62, 0.16 }, { -0.48, 0.56 } }, 4)
		for i, own in { sail, back } do
			card:Rim(own, 0.07, k.ink)
			card:Fill(own, if i == 1 then k.cream else tone)
		end
		card:Fill(Brush.star(0.38, 0.5, 0.17, 0.5, 5), tone)
		local hull =
			soft({ { -0.86, 0.12 }, { 0, -0.04 }, { 0.98, 0.16 }, { 0.68, -0.44 }, { -0.62, -0.44 } }, 4)
		card:Rim(hull, 0.08, k.ink)
		card:Fill(hull, k.wood)
		card:Line({ { -0.8, 0.02 }, { 0, -0.12 }, { 0.88, 0.05 } }, 0.09, tone, 4)
		for i = -1, 1 do
			card:Fill(oval(i * 0.36, -0.26, 0.085, 0.085), k.ink)
			card:Fill(oval(i * 0.36, -0.26, 0.05, 0.05), 0xFFD968)
		end
	end)
end

return Ship
