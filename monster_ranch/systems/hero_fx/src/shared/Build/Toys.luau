--!native
--[[
	Toys: a town of cardboard and the monster that is a pyjama (set tinyterror).

		Toys.house(kit, kind 1..4, mood) -> thing    a small house, foot at the origin, about 0.6 to each side, 1.3 high
		                                      "calm" "oh" "run1" "run2" (on legs)
		Toys.car(kit, kind 1..3, left?) -> thing     a car from the side, it drives to the right (left), one unit to each side, wheels at the origin
		Toys.copter(kit, turn 1..2, left?) -> thing  a helicopter, it looks to the right (left), one unit to each side
		Toys.tank(kit) Toys.dart(kit)         a toy tank that aims to the right and up; what it shoots (its tip at the origin)
		Toys.tower(kit, kind 1..4, mood) -> thing    a high house, foot at the origin, 6 to 9.5 high: "night" as if it were real,
		                                      "card" as it is, "lit" as one dreams it; Toys.HIGH[kind]
		Toys.back(kit, kind) -> thing         the same from behind: a strut and sticky tape
		Toys.slipper(kit) -> thing            the giant foot: its sole at the origin, 2.6 to each side, 2.4 high; the opening above
		Toys.leg(kit) -> thing                what comes out of it: its lower end at the origin, 1.25 to each side, 14 up
		Toys.monster(kit) Toys.face(kit, mood) Toys.arm(kit, left?)       the great one: head one unit to each side, its middle at the
		                                      origin, its feet at -3.6; "roar" "joy" "plush" "peek" "shh"; the arm hangs from the origin
		Toys.shadow(kit, kind 1..2) -> thing  a shadow on the wall, foot at the origin: 1 hers, 2 the great one's; 1.2 to each side, 4 high
		Toys.bear(kit, mood) -> thing         who looks on: "wow" "joy" "sleep"; it sits on the origin, one unit to each side
		Toys.burst(kit) -> thing              jagged rays, one unit to their tips
		Toys.flap(kit, left?) -> thing        half the lid of a box: its rim at the origin, 3.4 to the right (left), 1.75 up and down
		Toys.door(kit) Toys.light(kit)        a door ajar with somebody in it, 2 to each side, 11 high; the light on the floor: its
		                                      narrow end at the origin, one long to -Z
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, floor = math.sin, math.cos, math.floor
local Brush = Toon.Brush
local oval = Toon.oval
local CARD = { line = 0, tones = false }

local Toys = { HIGH = { 7.0, 9.4, 6.0, 8.2 } }

function Toys.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.metal, 0x1A0E24, 0.8),
		mint = c.main,
		moss = mix(c.main, 0x0E5A58, 0.4),
		light = mix(c.main, 0xFFFFFF, 0.4),
		cream = c.second,
		sand = mix(c.second, c.metal, 0.4),
		orange = c.accent,
		rust = mix(c.accent, 0x8A2A14, 0.4),
		card = c.metal,
		pale = mix(c.metal, 0xFFE9C4, 0.42),
		brown = mix(c.metal, 0x4A2A1C, 0.5),
		glow = c.glow,
		night = 0x232A66,
		deep = 0x171B4A,
		red = 0xF25C54,
		blue = 0x4AA8E8,
		pink = 0xFF8FB4,
	}
end

local function hash(i: number, n: number): number
	local x = sin(i * 127.1 + n * 311.7) * 43758.5453
	return x - floor(x)
end

local function mirror(half: { { number } }): { { number } }
	local all = table.clone(half)
	for i = #half, 1, -1 do
		if math.abs(half[i][1]) > 0.01 then
			table.insert(all, { -half[i][1], half[i][2] })
		end
	end
	return all
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

local function round(u: number, v: number, ru: number, rv: number, square: number?): { number }
	return Brush.oval(u, v, ru, rv, nil, square or 5)
end

-- ─── The small ones ──────────────────────────────────────────────────────────────────

function Toys.house(kit: Any, kind: number, mood: string): Any
	return Toon.thing(kit, "toys.house" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local wide, high = ({ 0.48, 0.36, 0.56, 0.42 })[kind], ({ 0.62, 1.0, 0.5, 0.78 })[kind]
		local foot = 0.0
		if mood == "run1" or mood == "run2" then
			foot = 0.3
			local swing = if mood == "run1" then 0.16 else -0.16
			for s = -1, 1, 2 do
				local x = s * wide * 0.45
				local to = x + s * swing
				local up = if s * swing > 0 then 0.1 else 0
				card:Line({ { x, 0.36 }, { to, up + 0.06 } }, 0.15, k.ink)
				card:Fill(oval(to + 0.05, up + 0.05, 0.14, 0.09), k.ink)
				card:Fill(oval(to + 0.05, up + 0.06, 0.09, 0.05), k.cream)
			end
		end
		local body = {
			-wide,
			foot,
			wide,
			foot,
			wide,
			foot + high,
			if kind == 3 then wide * 0.5 else 0,
			foot + high + (if kind == 3 then 0.3 else 0.42),
			if kind == 3 then -wide * 0.5 else -0.001,
			foot + high + (if kind == 3 then 0.3 else 0.42),
			-wide,
			foot + high,
		}
		card:Fill(Toon.grow(body, 0.055), k.ink)
		card:Fill(body, if kind % 2 == 0 then k.pale else k.card)
		-- The wall in shade, a roof of another piece of cardboard.
		card:Fill(box(wide * 0.62, foot, wide, foot + high), k.brown)
		if kind == 1 or kind == 4 then
			card:Line({
				{ -wide - 0.08, foot + high - 0.04 },
				{ 0, foot + high + 0.46 },
				{ wide + 0.08, foot + high - 0.04 },
			}, 0.17, k.ink)
			card:Line({
				{ -wide - 0.06, foot + high - 0.02 },
				{ 0, foot + high + 0.45 },
				{ wide + 0.06, foot + high - 0.02 },
			}, 0.08, if kind == 1 then k.red else k.blue)
		end
		-- Windows are eyes, the door is a mouth.
		local y = foot + high * 0.66
		for s = -1, 1, 2 do
			local x = s * wide * 0.44
			if mood == "calm" then
				card:Fill(box(x - 0.12, y - 0.12, x + 0.12, y + 0.12), k.ink)
				card:Fill(box(x - 0.08, y - 0.08, x + 0.08, y + 0.08), k.glow)
			else
				card:Fill(oval(x, y + 0.02, 0.16, 0.19), k.ink)
				card:Fill(oval(x, y + 0.02, 0.12, 0.15), k.glow)
				card:Fill(oval(x, y + 0.04, 0.045, 0.06), k.ink)
			end
		end
		if mood == "calm" then
			card:Fill(box(-0.11, foot, 0.11, foot + high * 0.36), k.ink)
			card:Fill(box(-0.07, foot, 0.07, foot + high * 0.32), k.rust)
		else
			card:Fill(oval(0, foot + high * 0.26, 0.1, 0.12), k.ink)
		end
		return card.shape
	end, CARD)
end

function Toys.car(kit: Any, kind: number, left: boolean?): Any
	return Toon.thing(kit, "toys.car" .. kind .. tostring(left == true), function(w, c)
		local card, k = Toon.card(w, left), Toys.colours(w, c)
		local own = ({ k.red, k.blue, k.orange })[kind]
		local body = Brush.smooth({
			{ -0.95, 0.2 },
			{ -0.98, 0.62 },
			{ -0.6, 0.72 },
			{ -0.42, 1.12 },
			{ 0.3, 1.12 },
			{ 0.52, 0.72 },
			{ 0.95, 0.62 },
			{ 0.98, 0.2 },
		}, true, 3)
		card:Fill(Toon.grow(body, 0.08), k.ink)
		card:Fill(body, own)
		card:Fill(box(-0.92, 0.18, 0.92, 0.32), w.Colour.mix(own, k.ink, 0.3))
		-- Two windows, and it is afraid: they are eyes.
		for i, x in { -0.2, 0.2 } do
			card:Fill(round(x, 0.88, 0.17, 0.17), k.ink)
			card:Fill(round(x, 0.88, 0.125, 0.125), 0xFFFFFF)
			card:Fill(oval(x + 0.05 - 0.02 * i, 0.88, 0.05, 0.06), k.ink)
		end
		card:Fill(oval(0.88, 0.5, 0.1, 0.09), k.glow)
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.52, 0.18, 0.25, 0.25), k.ink)
			card:Fill(oval(s * 0.52, 0.18, 0.12, 0.12), k.cream)
		end
		return card.shape
	end, CARD)
end

function Toys.copter(kit: Any, turn: number, left: boolean?): Any
	return Toon.thing(kit, "toys.copter" .. turn .. tostring(left == true), function(w, c)
		local card, k = Toon.card(w, left), Toys.colours(w, c)
		card:Line({ { -0.3, 0.05 }, { -1.05, 0.22 } }, { 0.34, 0.2 }, k.ink)
		card:Line({ { -0.3, 0.05 }, { -1.05, 0.22 } }, { 0.2, 0.09 }, k.rust)
		card:Fill(if turn == 1 then box(-1.12, 0.0, -1.0, 0.48) else box(-1.3, 0.17, -0.84, 0.28), k.ink)
		card:Line({ { -0.35, -0.68 }, { 0.6, -0.68 } }, 0.11, k.ink)
		card:Line({ { 0.0, -0.4 }, { -0.06, -0.68 } }, 0.09, k.ink)
		card:Line({ { 0.3, -0.4 }, { 0.36, -0.68 } }, 0.09, k.ink)
		card:Fill(oval(0.12, -0.02, 0.66, 0.5), k.ink)
		card:Fill(oval(0.12, -0.02, 0.58, 0.42), k.orange)
		card:Fill(
			Brush.smooth({ { 0.12, 0.36 }, { 0.58, 0.2 }, { 0.66, -0.1 }, { 0.2, -0.06 } }, true, 3),
			0xD6F4FF
		)
		card:Fill(oval(0.36, 0.09, 0.07, 0.1), k.ink)
		card:Line({ { 0.12, 0.42 }, { 0.12, 0.68 } }, 0.1, k.ink)
		if turn == 1 then
			card:Fill(oval(0.12, 0.7, 1.1, 0.09), k.ink)
			card:Fill(oval(0.12, 0.7, 1.02, 0.04), k.cream)
		else
			card:Fill(oval(0.12, 0.7, 0.45, 0.1), k.ink)
			card:Fill(oval(0.12, 0.7, 0.38, 0.05), k.cream)
		end
		return card.shape
	end, CARD)
end

function Toys.tank(kit: Any): Any
	return Toon.thing(kit, "toys.tank", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		card:Line({ { 0.1, 0.95 }, { 1.05, 1.5 } }, 0.32, k.ink)
		card:Line({ { 0.1, 0.95 }, { 1.05, 1.5 } }, 0.17, k.pale)
		local dome = Brush.smooth(
			{ { -0.5, 0.6 }, { -0.42, 1.12 }, { 0.1, 1.24 }, { 0.42, 0.98 }, { 0.46, 0.6 } },
			true,
			3
		)
		card:Fill(Toon.grow(dome, 0.07), k.ink)
		card:Fill(dome, k.pale)
		card:Fill(oval(-0.05, 0.92, 0.13, 0.15), k.ink)
		card:Fill(oval(-0.03, 0.94, 0.08, 0.1), 0xFFFFFF)
		card:Fill(round(0, 0.38, 0.98, 0.4), k.ink)
		card:Fill(round(0, 0.38, 0.9, 0.32), k.card)
		for i = -1, 1 do
			card:Fill(oval(i * 0.54, 0.34, 0.22, 0.22), k.ink)
			card:Fill(oval(i * 0.54, 0.34, 0.14, 0.14), k.cream)
		end
		return card.shape
	end, CARD)
end

function Toys.dart(kit: Any): Any
	return Toon.thing(kit, "toys.dart", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		card:Fill(box(-0.2, -1.0, 0.2, -0.1), k.ink)
		card:Fill(box(-0.13, -0.93, 0.13, -0.2), k.orange)
		card:Fill(round(0, -0.12, 0.3, 0.14), k.ink)
		card:Fill(round(0, -0.12, 0.23, 0.08), k.red)
		return card.shape
	end, CARD)
end

-- ─── The high ones ───────────────────────────────────────────────────────────────────

local WIDTH = { 1.5, 1.25, 1.9, 1.6 }

local function outline(kind: number): { number }
	local x, y = WIDTH[kind], Toys.HIGH[kind]
	if kind == 1 then
		return {
			-x,
			0,
			x,
			0,
			x,
			y - 1.2,
			x * 0.66,
			y - 1.2,
			x * 0.66,
			y,
			-x * 0.66,
			y,
			-x * 0.66,
			y - 1.2,
			-x,
			y - 1.2,
		}
	elseif kind == 2 then
		return {
			-x,
			0,
			x,
			0,
			x,
			y - 2.2,
			0.35,
			y - 0.7,
			0.16,
			y + 0.9,
			-0.16,
			y + 0.9,
			-0.35,
			y - 0.7,
			-x,
			y - 2.2,
		}
	elseif kind == 3 then
		return { -x, 0, x, 0, x, y, x * 0.2, y, x * 0.2, y + 0.75, -x * 0.55, y + 0.75, -x * 0.55, y, -x, y }
	end
	return { -x, 0, x, 0, x, y - 1.4, -x, y }
end

function Toys.tower(kit: Any, kind: number, mood: string): Any
	return Toon.thing(kit, "toys.tower" .. kind .. mood, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local mix = w.Colour.mix
		local x, y = WIDTH[kind], Toys.HIGH[kind]
		local path = outline(kind)
		local real, lit = mood == "night", mood == "lit"
		local own = if real
			then k.night
			elseif lit then ({ k.pink, k.blue, k.light, k.orange })[kind]
			else k.card
		local dark = if real then k.deep elseif lit then mix(own, k.ink, 0.35) else k.brown
		card:Fill(Toon.grow(path, 0.13), if real then 0x0C0E2A else k.ink)
		card:Fill(path, own)
		card:Fill(
			box(
				x * 0.6,
				0,
				x,
				y - (if kind == 1 then 1.2 elseif kind == 2 then 2.2 elseif kind == 4 then 1.4 else 0)
			),
			dark
		)
		if mood == "card" then
			-- One sees the waves in its rim, and that somebody has cut it out by hand.
			for i = 0, floor((y - 2.6) / 0.8) do
				card:Line({ { -x + 0.02, 0.4 + i * 0.8 }, { -x + 0.2, 0.8 + i * 0.8 } }, 0.06, k.brown)
			end
			card:Fill({
				-x * 0.5,
				y * 0.5,
				x * 0.55,
				y * 0.5 + 0.35,
				x * 0.45,
				y * 0.5 + 0.8,
				-x * 0.6,
				y * 0.5 + 0.45,
			}, 0xE8DDB8)
		end
		-- Windows.
		local rows = floor((y - 2.6) / 1.05)
		for i = 0, rows - 1 do
			for n = 0, 2 do
				local u, v = -x * 0.66 + n * x * 0.5, 1.5 + i * 1.05
				local on = hash(i * 5 + n, kind) > (if real then 0.45 elseif lit then 0.12 else 0.5)
				if mood == "card" then
					-- Drawn with a felt pen, and it was not careful.
					local a, b = 0.04 * hash(i + n, 9), 0.05 * hash(i * 3 + n, 8)
					card:Fill({
						u - 0.26,
						v - 0.32 + a,
						u + 0.24 + b,
						v - 0.34,
						u + 0.27,
						v + 0.3 + b,
						u - 0.24 - a,
						v + 0.33,
					}, k.ink)
					card:Fill({
						u - 0.19,
						v - 0.25 + a,
						u + 0.18 + b,
						v - 0.27,
						u + 0.2,
						v + 0.23 + b,
						u - 0.17 - a,
						v + 0.26,
					}, if on then k.glow else k.pale)
				else
					card:Fill(
						box(u - 0.23, v - 0.3, u + 0.23, v + 0.3),
						if on then k.glow elseif real then 0x38428C else dark
					)
				end
			end
		end
		card:Fill(box(-0.4, 0, 0.35, 0.85), if real then 0x0C0E2A else k.ink)
		if lit then
			card:Line({ { -x + 0.12, 0.3 }, { -x + 0.12, y * 0.6 } }, 0.1, 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

function Toys.back(kit: Any, kind: number): Any
	return Toon.thing(kit, "toys.back" .. kind, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local x, y = WIDTH[kind], Toys.HIGH[kind]
		local path = outline(kind)
		card:Fill(Toon.grow(path, 0.13), k.ink)
		card:Fill(path, k.pale)
		for i = 0, floor(y / 0.7) - 3 do
			card:Fill(box(-x + 0.1, 0.5 + i * 0.7, x - 0.1, 0.58 + i * 0.7), k.card)
		end
		-- A strut, held with sticky tape.
		local strut = { -0.35, 0.2, 0.35, 0.2, 0.2, y * 0.62, -0.2, y * 0.62 }
		card:Fill(Toon.grow(strut, 0.08), k.ink)
		card:Fill(strut, k.brown)
		card:Fill({ -0.95, y * 0.5, 0.9, y * 0.5 + 0.25, 0.8, y * 0.5 + 0.75, -1.0, y * 0.5 + 0.5 }, 0xFFF4CE)
		card:Fill({ -0.8, 0.9, 0.95, 0.75, 0.95, 1.2, -0.85, 1.35 }, 0xFFF4CE)
		return card.shape
	end, CARD)
end

-- ─── The foot ────────────────────────────────────────────────────────────────────────

function Toys.slipper(kit: Any): Any
	return Toon.thing(kit, "toys.slipper", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local foot = Brush.smooth(
			mirror({
				{ 0, 2.35 },
				{ 1.2, 2.45 },
				{ 1.7, 2.1 },
				{ 2.35, 1.35 },
				{ 2.6, 0.55 },
				{ 2.2, 0.08 },
				{ 0, 0.02 },
			}),
			true,
			4
		)
		card:Rim(foot, 0.13, k.ink)
		card:Fill(foot, k.moss)
		card:Fill(
			Brush.smooth(
				mirror({ { 0, 2.3 }, { 1.1, 2.38 }, { 1.62, 2.0 }, { 2.2, 1.3 }, { 2.35, 0.7 }, { 0, 0.42 } }),
				true,
				4
			),
			k.mint
		)
		-- A cuff around the opening, and what it is made of: soft folds.
		card:Fill(round(0, 2.38, 1.42, 0.3, 3), k.ink)
		card:Fill(round(0, 2.38, 1.31, 0.2, 3), k.light)
		card:Line({ { -1.5, 1.55 }, { -0.8, 1.72 }, { 0, 1.62 } }, { 0.05, 0.13, 0.04 }, k.moss)
		card:Line({ { 1.7, 1.25 }, { 1.1, 1.4 }, { 0.5, 1.35 } }, { 0.05, 0.12, 0.04 }, k.moss)
		card:Line({ { -1.95, 1.3 }, { -1.55, 1.75 } }, { 0.08, 0.14 }, 0xFFFFFF)
		-- Three toes with felt claws.
		for i = -1, 1 do
			local x = i * 1.45
			card:Fill(oval(x, 0.56, 0.78, 0.62), k.ink)
			card:Fill(oval(x, 0.6, 0.66, 0.52), k.mint)
			local claw = Brush.smooth({
				{ x - 0.42, 0.45 },
				{ x, 0.72 },
				{ x + 0.42, 0.45 },
				{ x + 0.24, -0.06 },
				{ x - 0.24, -0.06 },
			}, true, 3)
			card:Fill(Toon.grow(claw, 0.09), k.ink)
			card:Fill(claw, k.cream)
			card:Line({ { x - 0.18, 0.48 }, { x - 0.16, 0.2 } }, 0.09, 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

function Toys.leg(kit: Any): Any
	return Toon.thing(kit, "toys.leg", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		card:Fill({ -1.38, 0, 1.38, 0, 1.75, 14, -1.75, 14 }, k.ink)
		card:Fill({ -1.25, 0, 1.25, 0, 1.62, 14, -1.62, 14 }, k.mint)
		card:Fill({ 0.7, 0, 1.25, 0, 1.62, 14, 0.95, 14 }, k.moss)
		for i = 0, 6 do
			local v = 1.1 + i * 1.9
			card:Line({ { -1.2, v + 0.2 }, { -0.4, v }, { 0.5, v + 0.12 } }, { 0.04, 0.13, 0.04 }, k.moss)
		end
		return card.shape
	end, CARD)
end

-- ─── The great one ───────────────────────────────────────────────────────────────────

function Toys.monster(kit: Any): Any
	return Toon.thing(kit, "toys.monster", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		-- A tail that comes round to the front, with plates on it.
		local tail = { { 0.8, -3.0 }, { 2.0, -3.3 }, { 2.7, -2.6 }, { 2.55, -1.75 } }
		for i, at in { { 1.75, -2.75, -0.2 }, { 2.35, -2.35, -0.9 }, { 2.4, -1.75, -1.3 } } do
			local size = 0.36 - 0.06 * i
			card:Fill(oval(at[1], at[2], size + 0.05, size * 1.25 + 0.05, at[3]), k.ink)
			card:Fill(oval(at[1], at[2], size, size * 1.25, at[3]), k.orange)
		end
		card:Line(tail, { 0.95, 0.85, 0.55, 0.16 }, k.ink)
		card:Line(tail, { 0.83, 0.73, 0.43, 0.06 }, k.mint)
		-- Plates over its head and along its sides.
		for _, at in
			{
				{ 1.02, 0.1, -1.0, 0.27 },
				{ -1.02, 0.1, 1.0, 0.27 },
				{ 0.98, -1.3, -1.1, 0.3 },
				{ -0.98, -1.3, 1.1, 0.3 },
				{ 0, 1.05, 0, 0.42 },
			}
		do
			card:Fill(oval(at[1], at[2], at[4] + 0.05, at[4] * 1.3 + 0.05, at[3]), k.ink)
			card:Fill(oval(at[1], at[2], at[4], at[4] * 1.3, at[3]), k.orange)
			card:Fill(
				oval(at[1] - 0.06, at[2] + 0.1, at[4] * 0.45, at[4] * 0.6, at[3]),
				w.Colour.mix(k.orange, 0xFFFFFF, 0.35)
			)
		end
		-- The body: a pear.
		local body = Brush.smooth(
			mirror({
				{ 0, -0.4 },
				{ 0.75, -0.6 },
				{ 1.05, -1.4 },
				{ 1.25, -2.4 },
				{ 1.1, -3.3 },
				{ 0.6, -3.55 },
				{ 0, -3.45 },
			}),
			true,
			4
		)
		card:Fill(Toon.grow(body, 0.07), k.ink)
		card:Fill(body, k.moss)
		card:Fill(
			Brush.smooth(
				mirror({
					{ 0, -0.4 },
					{ 0.72, -0.62 },
					{ 0.98, -1.4 },
					{ 1.12, -2.4 },
					{ 0.95, -3.1 },
					{ 0, -3.2 },
				}),
				true,
				4
			),
			k.mint
		)
		card:Fill(round(0, -2.05, 0.72, 1.18, 3), k.sand)
		card:Fill(round(-0.02, -2.02, 0.68, 1.12, 3), k.cream)
		for i = 0, 3 do
			card:Line(
				{ { -0.58, -1.45 - i * 0.45 }, { 0, -1.53 - i * 0.45 }, { 0.58, -1.45 - i * 0.45 } },
				{ 0.03, 0.06, 0.03 },
				k.sand
			)
		end
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.72, -3.42, 0.6, 0.34), k.ink)
			card:Fill(oval(s * 0.72, -3.4, 0.53, 0.27), k.mint)
			for i = -1, 1 do
				card:Fill(oval(s * 0.72 + i * 0.3, -3.52, 0.17, 0.17), k.ink)
				card:Fill(oval(s * 0.72 + i * 0.3, -3.52, 0.12, 0.12), k.cream)
			end
		end
		-- The head.
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.52, 0.66, 0.43, 0.42), k.ink)
			card:Fill(oval(s * 0.52, 0.66, 0.36, 0.35), k.mint)
		end
		local head = Brush.smooth(
			mirror({
				{ 0, 0.72 },
				{ 0.62, 0.66 },
				{ 1.0, 0.24 },
				{ 1.06, -0.28 },
				{ 0.8, -0.74 },
				{ 0, -0.9 },
			}),
			true,
			5
		)
		card:Fill(Toon.grow(head, 0.07), k.ink)
		card:Fill(head, k.moss)
		card:Fill(
			Brush.smooth(
				mirror({
					{ 0, 0.72 },
					{ 0.6, 0.66 },
					{ 0.97, 0.24 },
					{ 1.0, -0.2 },
					{ 0.72, -0.6 },
					{ 0, -0.74 },
				}),
				true,
				5
			),
			k.mint
		)
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.52, 0.64, 0.35, 0.33), k.mint)
			card:Fill(oval(s * 0.13, 0.36, 0.045, 0.06), k.moss)
		end
		card:Line({ { -0.8, 0.22 }, { -0.88, 0 } }, { 0.07, 0.05 }, 0xFFFFFF)
		return card.shape
	end, CARD)
end

function Toys.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "toys.face" .. mood, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		for s = -1, 1, 2 do
			local x, y = s * 0.52, 0.68
			local shut = mood == "joy" or mood == "shh" or (mood == "peek" and s == 1)
			if mood == "plush" or shut and mood == "peek" then
				-- Buttons, sewn on with a cross.
				card:Fill(oval(x, y, 0.25, 0.25), k.ink)
				card:Fill(oval(x, y, 0.2, 0.2), k.brown)
				card:Line({ { x - 0.08, y - 0.08 }, { x + 0.08, y + 0.08 } }, 0.05, k.cream)
				card:Line({ { x - 0.08, y + 0.08 }, { x + 0.08, y - 0.08 } }, 0.05, k.cream)
			elseif shut then
				card:Line(
					{ { x - 0.2, y - 0.06 }, { x, y + 0.12 }, { x + 0.2, y - 0.06 } },
					{ 0.07, 0.1, 0.07 },
					k.ink
				)
			else
				card:Fill(oval(x, y, 0.3, 0.29), k.ink)
				card:Fill(oval(x, y, 0.25, 0.24), k.cream)
				if mood == "roar" then
					card:Fill(oval(x - s * 0.05, y - 0.02, 0.09, 0.12), k.ink)
					card:Line({ { x - s * 0.3, y + 0.08 }, { x + s * 0.24, y + 0.32 } }, 0.12, k.ink)
				else
					-- It looks aside, under a heavy lid.
					card:Fill(oval(x + 0.1, y - 0.06, 0.1, 0.12), k.ink)
					card:Fill({
						x - 0.29,
						y + 0.02,
						x + 0.29,
						y + 0.02,
						x + 0.24,
						y + 0.2,
						x,
						y + 0.3,
						x - 0.24,
						y + 0.2,
					}, k.moss)
				end
			end
		end
		if mood == "roar" or mood == "joy" then
			local low = if mood == "roar" then -0.78 else -0.62
			local mouth = Brush.smooth(
				mirror({ { 0, 0.2 }, { 0.52, 0.22 }, { 0.76, 0.02 }, { 0.6, low + 0.16 }, { 0, low } }),
				true,
				4
			)
			card:Fill(Toon.grow(mouth, 0.055), k.ink)
			card:Fill(mouth, 0x8A2440)
			card:Fill(oval(0, low + 0.17, 0.36, 0.16), k.pink)
			-- Felt teeth, soft and round.
			for i = -2, 2 do
				local x = i * 0.25
				card:Fill(oval(x, 0.12 - 0.02 * i * i, 0.145, 0.16), k.ink)
				card:Fill(oval(x, 0.13 - 0.02 * i * i, 0.105, 0.12), k.cream)
			end
			if mood == "roar" then
				for i = -1, 1 do
					card:Fill(oval(i * 0.3, low + 0.03 + 0.05 * i * i, 0.13, 0.13), k.ink)
					card:Fill(oval(i * 0.3, low + 0.03 + 0.05 * i * i, 0.09, 0.09), k.cream)
				end
			end
		else
			-- A seam from one side to the other.
			card:Line({ { -0.55, -0.1 }, { 0, -0.24 }, { 0.55, -0.1 } }, 0.07, k.ink)
			for i = -2, 2 do
				local x = i * 0.22
				card:Line({
					{ x, -0.14 - 0.03 * (4 - i * i) / 2 + 0.1 },
					{ x, -0.14 - 0.03 * (4 - i * i) / 2 - 0.12 },
				}, 0.05, k.ink)
			end
		end
		if mood == "joy" or mood == "shh" or mood == "plush" then
			for s = -1, 1, 2 do
				card:Fill(oval(s * 0.8, 0.0, 0.13, 0.08), k.pink)
			end
		end
		if mood == "plush" or mood == "peek" then
			-- And a label, so that everybody believes it.
			card:Fill({ 0.86, -0.52, 1.36, -0.66, 1.28, -1.0, 0.78, -0.86 }, k.ink)
			card:Fill({ 0.9, -0.55, 1.3, -0.67, 1.24, -0.94, 0.83, -0.83 }, 0xFFFFFF)
			card:Line({ { 0.97, -0.67 }, { 1.2, -0.74 } }, 0.05, k.red)
			card:Line({ { 0.95, -0.78 }, { 1.1, -0.825 } }, 0.04, k.ink)
		end
		return card.shape
	end, CARD)
end

function Toys.arm(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "toys.arm" .. tostring(left == true), function(w, c)
		local card, k = Toon.card(w, left), Toys.colours(w, c)
		local line = { { 0, 0 }, { 0.3, -0.55 }, { 0.22, -1.15 } }
		card:Line(line, { 0.62, 0.62, 0.56 }, k.ink)
		card:Line(line, { 0.49, 0.49, 0.43 }, k.mint)
		card:Fill(oval(0.2, -1.2, 0.36, 0.32), k.ink)
		card:Fill(oval(0.2, -1.2, 0.29, 0.25), k.mint)
		for i = -1, 1 do
			card:Fill(oval(0.2 + i * 0.2, -1.44, 0.115, 0.17), k.ink)
			card:Fill(oval(0.2 + i * 0.2, -1.43, 0.07, 0.12), k.cream)
		end
		return card.shape
	end, CARD)
end

function Toys.shadow(kit: Any, kind: number): Any
	return Toon.thing(kit, "toys.shadow" .. kind, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local own = w.Colour.mix(0x4A2A5A, k.ink, 0.35)
		local function put(path: { number })
			card:Fill(path, own)
			card:Up(-0.012)
		end
		if kind == 1 then
			put(
				Brush.smooth(
					mirror({ { 0, 2.0 }, { 0.72, 1.8 }, { 0.8, 0.9 }, { 0.66, 0 }, { 0, 0 } }),
					true,
					3
				)
			)
			put(oval(0, 2.75, 1.08, 0.98))
			for s = -1, 1, 2 do
				put(oval(s * 0.5, 3.6, 0.38, 0.36))
				put(
					Brush.ribbon(
						{ { s * 0.6, 1.7 }, { s * 1.15, 2.0 }, { s * 1.25, 2.7 } },
						{ 0.4, 0.34, 0.3 }
					)
				)
			end
			put(oval(0, 3.85, 0.3, 0.4))
		else
			-- The same, but nobody would call it sweet.
			put(
				Brush.smooth(
					mirror({ { 0, 2.6 }, { 0.8, 2.2 }, { 1.0, 1.1 }, { 0.75, 0 }, { 0, 0 } }),
					true,
					3
				)
			)
			local head = {}
			for i = 0, 22 do
				local a = i / 22 * 2 * math.pi
				local r = if i % 2 == 0 then 1.12 else 0.98
				table.insert(head, sin(a) * r)
				table.insert(head, 2.95 + cos(a) * r * 0.78)
			end
			put(head)
			for i = -2, 2 do
				local x = i * 0.42
				put({ x - 0.26, 3.4, x + 0.26, 3.4, x * 1.25, 4.5 - 0.22 * i * i })
			end
			for s = -1, 1, 2 do
				put(
					Brush.ribbon(
						{ { s * 0.7, 1.9 }, { s * 1.4, 2.2 }, { s * 1.5, 3.2 } },
						{ 0.5, 0.42, 0.36 }
					)
				)
				for n = -1, 1 do
					put({
						s * 1.5 + n * 0.17 - 0.1,
						3.1,
						s * 1.5 + n * 0.17 + 0.1,
						3.1,
						s * 1.5 + n * 0.28,
						3.72,
					})
				end
				card:Up(0.02)
				card:Fill({ s * 0.2, 2.98, s * 0.72, 3.3, s * 0.66, 2.95, s * 0.4, 2.82 }, k.glow)
				card:Up(-0.032)
			end
			card:Up(0.02)
			local teeth = {}
			for i = 0, 8 do
				table.insert(teeth, -0.72 + i * 0.18)
				table.insert(teeth, if i % 2 == 0 then 2.6 else 2.42)
			end
			for i = 8, 0, -1 do
				table.insert(teeth, -0.66 + i * 0.165)
				table.insert(teeth, if i % 2 == 0 then 2.18 else 2.34)
			end
			card:Fill(teeth, k.glow)
		end
		return card.shape
	end, CARD)
end

function Toys.bear(kit: Any, mood: string): Any
	return Toon.thing(kit, "toys.bear" .. mood, function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local fur = 0xC98A52
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.62, 0.22, 0.42, 0.33), k.ink)
			card:Fill(oval(s * 0.62, 0.22, 0.34, 0.25), k.pale)
			card:Fill(oval(s * 0.6, 2.42, 0.34, 0.34), k.ink)
			card:Fill(oval(s * 0.6, 2.42, 0.26, 0.26), fur)
			card:Fill(oval(s * 0.6, 2.4, 0.14, 0.14), k.pink)
			local hand = if mood == "joy" then { s * 0.24, 1.0 } else { s * 0.9, 0.6 }
			card:Line({ { s * 0.6, 1.1 }, { s * 0.86, 0.85 }, hand }, 0.36, k.ink)
			card:Line({ { s * 0.6, 1.1 }, { s * 0.86, 0.85 }, hand }, 0.22, fur)
		end
		card:Fill(oval(0, 0.72, 0.72, 0.72), k.ink)
		card:Fill(oval(0, 0.72, 0.64, 0.64), fur)
		card:Fill(oval(0, 0.66, 0.4, 0.42), k.pale)
		card:Fill(oval(0, 1.85, 0.86, 0.74), k.ink)
		card:Fill(oval(0, 1.85, 0.78, 0.66), fur)
		card:Fill(oval(0, 1.62, 0.34, 0.26), k.pale)
		card:Fill(oval(0, 1.76, 0.12, 0.08), k.ink)
		for s = -1, 1, 2 do
			local x = s * 0.38
			if mood == "wow" then
				card:Fill(oval(x, 1.98, 0.15, 0.17), k.ink)
				card:Fill(oval(x - 0.04, 2.04, 0.05, 0.06), 0xFFFFFF)
			elseif mood == "joy" then
				card:Line({ { x - 0.13, 1.93 }, { x, 2.05 }, { x + 0.13, 1.93 } }, 0.075, k.ink)
			else
				card:Line({ { x - 0.13, 2.0 }, { x, 1.92 }, { x + 0.13, 2.0 } }, 0.075, k.ink)
			end
		end
		if mood == "wow" then
			card:Fill(oval(0, 1.55, 0.08, 0.09), k.ink)
		else
			card:Line({ { -0.12, 1.62 }, { 0, 1.55 }, { 0.12, 1.62 } }, 0.05, k.ink)
		end
		return card.shape
	end, CARD)
end

function Toys.burst(kit: Any): Any
	return Toon.thing(kit, "toys.burst", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		local function star(size: number, late: number): { number }
			local path = {}
			for i = 0, 35 do
				local a = i / 36 * 2 * math.pi
				local r = size * (if i % 2 == 0 then 0.82 + 0.18 * hash(i, 3 + late) else 0.56)
				table.insert(path, cos(a) * r)
				table.insert(path, sin(a) * r)
			end
			return path
		end
		card:Fill(star(1, 0), k.red)
		card:Fill(star(0.86, 1), k.orange)
		card:Fill(star(0.68, 2), k.glow)
		return card.shape
	end, CARD)
end

function Toys.flap(kit: Any, left: boolean?): Any
	return Toon.thing(kit, "toys.flap" .. tostring(left == true), function(w, c)
		local card, k = Toon.card(w, left), Toys.colours(w, c)
		card:Fill(box(0, -1.8, 3.5, 1.8), k.card)
		for i = 0, 5 do
			card:Fill(box(0.02, -1.62 + i * 0.6, 3.5, -1.6 + i * 0.6), w.Colour.mix(k.card, k.brown, 0.4))
		end
		-- Its edge is cut: one sees the waves inside.
		card:Fill(box(0, -1.8, 0.075, 1.8), k.ink)
		card:Fill(box(0.012, -1.8, 0.06, 1.8), k.pale)
		for i = 0, 35 do
			card:Fill(box(0.018, -1.78 + i * 0.1, 0.054, -1.74 + i * 0.1), k.brown)
		end
		-- Two arrows: this side up.
		for i = 0, 1 do
			local x = 0.62 + i * 0.5
			card:Fill({
				x - 0.06,
				-0.95,
				x + 0.06,
				-0.95,
				x + 0.06,
				-0.35,
				x + 0.19,
				-0.35,
				x,
				-0.05,
				x - 0.19,
				-0.35,
				x - 0.06,
				-0.35,
			}, k.ink)
		end
		card:Fill(box(0.4, -1.12, 1.35, -1.04), k.ink)
		-- A paw that somebody has painted on it.
		card:Fill(oval(1.45, 0.75, 0.3, 0.25), k.mint)
		for i = -1, 1 do
			card:Fill(oval(1.45 + i * 0.28, 1.1 - 0.06 * i * i, 0.11, 0.14, -0.3 * i), k.mint)
		end
		return card.shape
	end, CARD)
end

function Toys.door(kit: Any): Any
	return Toon.thing(kit, "toys.door", function(w, c)
		local card, k = Toon.card(w), Toys.colours(w, c)
		card:Fill(box(-2.0, 0, 2.0, 11), k.ink)
		card:Fill(box(-1.75, 0, 1.75, 10.75), 0xFFE3A0)
		card:Fill(box(-1.1, 0, 1.75, 10.75), 0xFFF3CC)
		-- Somebody looks in: a head with a bun, a hand on the door.
		local own = 0x3A2347
		card:Fill(
			Brush.smooth({ { 0.4, 0 }, { 0.35, 4.2 }, { 0.75, 5.6 }, { 1.75, 5.9 }, { 1.75, 0 } }, true, 4),
			own
		)
		card:Fill(oval(0.95, 6.9, 0.95, 1.05), own)
		card:Fill(oval(1.3, 8.15, 0.45, 0.42), own)
		return card.shape
	end, CARD)
end

function Toys.light(kit: Any): Any
	return Toon.thing(kit, "toys.light", function(w)
		local card = Toon.card(w)
		card:Fill({ -0.06, 0, 0.06, 0, 0.42, 1, -0.24, 1 }, w.Colour.mix(0xFFE3A0, 0x4A2A6A, 0.35))
		card:Fill({ -0.045, 0, 0.045, 0, 0.34, 1, -0.17, 1 }, w.Colour.mix(0xFFF3CC, 0x4A2A6A, 0.2))
		-- It lies on the floor, away from the door.
		return card.shape:Turn(90, 0, 0)
	end, CARD)
end

return Toys
