--!native
--[[
	Thumb: what the effects of By Hand are kneaded from (set `byhand`, design/hero/lands/clay.md). Lumps, rolls, thumb prints,
	and the Big Hands that do it. Nothing is even, nothing glides: a film made by hand has eight pictures a second.

		Thumb.twos(t, late?) -> seconds     the clock of such a film; everything of clay asks it
		Thumb.nudge(t, i, much?) -> CFrame  how a thing lies a little otherwise in every picture
		Thumb.ball(kit, tone) -> thing      a lump, 1.6 high, its foot at the origin; tone 1 yellow 2 blue 3 white 4 fired
		Thumb.worm(kit, tone) -> thing      the same lump, squeezed from both sides, 2 high
		Thumb.animal(kit, i, "stand"|"bow", tone?, mirrored?) -> thing      1 a snail 2 an elephant 3 a duck, 1.7 high,
		                                    they look to the right (mirrored: to the left)
		Thumb.squeeze(kit) -> thing         one sees nobody, only that somebody presses: strokes on both sides, 1 from the middle
		Thumb.dough(kit, step) -> thing     what she is made from: 1 a big ball, 2 pressed once, 3 with a head and arms, 4 nearly she
		Thumb.fist(kit, mirrored?) -> thing      a Big Hand on the right, its thumb to the left, the tip at the origin; turned by 90
		                                    degrees it says: well done
		Thumb.palm(kit, mirrored?) -> thing      the same, open, fingers up, 9.6 high (on the right; mirrored: on the left)
		Thumb.cup(kit, mirrored?) -> thing       half of what holds an egg: from the origin to the right, she stands at 0.3
		Thumb.clap(kit, mirrored?) -> thing      from the side: the palm is at the origin, 5 high
		Thumb.wheel(kit, how) -> thing      a potter's wheel, HIGH high, 4.4 to its edge: "new", "half" or "all" cracked, "gold" mended
		Thumb.plate(kit) -> thing           4.6 to its edge, its middle at the origin: broken once, mended with gold
		Thumb.crack(kit, 1..3 | "gold") -> thing      lies before her body, from her shoulders to her knees
		Thumb.ring(kit) -> thing            clay dust, flat, one unit to its edge
		Thumb.slab(kit) Thumb.pin(kit)      before the picture (Reel:Over): what her name is pressed into, from the origin SLAB to the
		                                    right; and what rolls it out
		Thumb.door(kit) -> thing            before the picture: the door of the oven, covers all of it
		Thumb.room(kit, 1 in the oven|2 the canyon) -> thing

	Pose: "mended" she looks down at herself.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Poses: any = require(ReplicatedStorage.Packages.Wear.Poses)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local sin, cos, pi, floor, min, max = math.sin, math.cos, math.pi, math.floor, math.min, math.max
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }

local Thumb = { HIGH = 0.9, SLAB = 3.1 }

Poses.ROWS.mended = {
	hand = 0.15,
	arm = { 26, 34 },
	elbow = 34,
	leg = { 2, 5 },
	knee = 4,
	foot = 2,
	waist = -6,
	neck = -20,
	quick = 14,
	wings = Poses.ROWS.stand.wings,
	face = "o",
	move = function(t: number, add: any)
		add("neck", 0, 12 * sin(t * 2.6))
	end,
}

-- ─── Tools ───────────────────────────────────────────────────────────────────────────

local function colours(w: Any, c: Any): Any
	local mix, ink = w.Colour.mix, Toon.ink(c)
	return {
		mix = mix,
		ink = ink,
		fire = c.main,
		blue = c.second,
		yellow = c.accent,
		white = c.metal,
		green = c.hair,
		leaf = c.tip,
		glow = c.glow,
		gold = mix(c.glow, 0xFFF3B0, 0.55),
		dark = mix(c.main, ink, 0.62),
		tones = { c.accent, c.second, c.metal, c.main },
	}
end

local function make(kit: Any, key: string, fn: (Any, Any) -> (), mirrored: boolean?): Any
	return Toon.thing(kit, "thumb." .. key .. (if mirrored then "m" else ""), function(w, c)
		local card = Toon.card(w, mirrored)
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
local function shift(path: { number }, x: number, y: number): { number }
	local new = {}
	for i = 1, #path, 2 do
		new[i], new[i + 1] = path[i] + x, path[i + 1] + y
	end
	return new
end

-- A round thing somebody has had in his hands.
local function blob(x: number, y: number, rx: number, ry: number, seed: number, much: number?): { number }
	local points = {}
	for i = 0, 9 do
		local a = i / 10 * 2 * pi
		local r = 1 + (much or 0.13) * (hash(i, seed) - 0.5)
		points[i + 1] = { x + rx * r * cos(a), y + ry * r * sin(a) }
	end
	return soft(points, 3)
end

-- Matt clay: a warm shade below, never a gloss. thick = the dark rim.
local function clay(card: Any, k: Any, path: { number }, colour: number, thick: number)
	card:Rim(path, thick, k.ink)
	card:Fill(path, k.mix(colour, k.ink, 0.27))
	card:Fill(shift(Toon.grow(path, -thick * 1.15), -thick * 0.5, thick * 0.8), colour)
end

-- A sausage, its ends round and pressed.
local function roll(card: Any, k: Any, points: { Any }, widths: { number }, colour: number, thick: number)
	local dark, light, under = {}, {}, {}
	for i, w in widths do
		dark[i], light[i], under[i] = w + 2 * thick, w * 0.62, w
	end
	local lifted = {}
	for i, p in points do
		lifted[i] = { p[1] - thick * 0.4, p[2] + thick * 0.7 }
	end
	local first, last = points[1], points[#points]
	card:Fill(oval(first[1], first[2], dark[1] / 2, dark[1] / 2), k.ink)
	card:Fill(oval(last[1], last[2], dark[#dark] / 2, dark[#dark] / 2), k.ink)
	card:Fill(Brush.ribbon(points, dark, 4), k.ink)
	local shade = k.mix(colour, k.ink, 0.27)
	card:Fill(oval(first[1], first[2], widths[1] / 2, widths[1] / 2), shade)
	card:Fill(oval(last[1], last[2], widths[#widths] / 2, widths[#widths] / 2), shade)
	card:Fill(Brush.ribbon(points, under, 4), shade)
	for _, i in { 1, #points } do
		card:Fill(
			oval(lifted[i][1], lifted[i][2], light[i] / 2 + thick * 0.3, light[i] / 2 + thick * 0.3),
			colour
		)
	end
	card:Fill(Brush.ribbon(lifted, light, 4), colour)
end

-- A thumb was here: a dent, its raised rim, the lines of the thumb.
local function print(card: Any, k: Any, x: number, y: number, r: number, turn: number, colour: number)
	local dent = k.mix(colour, k.ink, 0.36)
	card:Fill(oval(x + r * 0.07, y - r * 0.12, r * 0.88, r * 1.1, turn), k.mix(colour, 0xFFFFFF, 0.34))
	card:Fill(oval(x, y, r * 0.76, r, turn), dent)
	for i = 1, 3 do
		local s = 1 - i * 0.26
		card:Ring(
			oval(x + r * 0.03 * i, y - r * 0.05 * i, r * 0.76 * s, r * s, turn),
			r * 0.075,
			k.mix(colour, k.ink, 0.6)
		)
	end
end

local function dot(card: Any, k: Any, x: number, y: number, r: number)
	card:Fill(oval(x, y, r, r * 1.15), k.ink)
	card:Fill(oval(x - r * 0.3, y + r * 0.4, r * 0.32, r * 0.32), 0xFFFFFF)
end

-- ─── The clock ───────────────────────────────────────────────────────────────────────

function Thumb.twos(t: number, late: number?): number
	return floor((t + (late or 0)) * 8) / 8 - (late or 0)
end
function Thumb.nudge(t: number, i: number, much: number?): CFrame
	local step, m = floor(t * 8) % 64, much or 1
	return CFrame.new(0.04 * m * (hash(step, i) - 0.5), 0, 0)
		* CFrame.Angles(0, 0, 0.09 * m * (hash(step, i + 7) - 0.5))
end

-- ─── Lumps, and what becomes of them ─────────────────────────────────────────────────

function Thumb.ball(kit: Any, tone: number): Any
	return make(kit, "ball" .. tone, function(card, k)
		local own, next = k.tones[tone], k.tones[tone % 4 + 1]
		clay(card, k, blob(0, 0.8, 0.84, 0.8, tone), own, 0.1)
		card:Line(
			{ { -0.6, 0.5 }, { -0.2, 0.36 }, { 0.3, 0.4 } },
			{ 0.03, 0.12, 0.02 },
			k.mix(own, next, 0.6),
			3
		)
		print(card, k, 0.2, 0.96, 0.32, 0.4, own)
	end)
end

function Thumb.worm(kit: Any, tone: number): Any
	return make(kit, "worm" .. tone, function(card, k)
		local own = k.tones[tone]
		local path = soft({
			{ 0, 0 },
			{ 0.62, 0.12 },
			{ 0.66, 0.5 },
			{ 0.28, 0.98 },
			{ 0.5, 1.5 },
			{ 0.34, 1.94 },
			{ -0.12, 2.04 },
			{ -0.52, 1.7 },
			{ -0.28, 1.04 },
			{ -0.64, 0.56 },
			{ -0.58, 0.1 },
		})
		clay(card, k, path, own, 0.1)
		for side = -1, 1, 2 do
			card:Line(
				{ { side * 0.42, 1.34 }, { side * 0.16, 1.02 }, { side * 0.4, 0.72 } },
				{ 0.03, 0.09, 0.03 },
				k.mix(own, k.ink, 0.5),
				3
			)
		end
		print(card, k, 0, 0.42, 0.24, 1.2, own)
	end)
end

local ANIMALS: { (Any, Any, boolean, number, number) -> () } = {
	-- A snail: one long roll, and one that is curled up.
	function(card, k, bow, own, next)
		local down = if bow then 0.62 else 0
		for side = 0, 1 do
			local x = 0.72 + side * 0.34
			roll(
				card,
				k,
				{ { x - 0.06, 1.1 - down }, { x + 0.02 + down * 0.3, 1.62 - down * 1.2 } },
				{ 0.13, 0.12 },
				own,
				0.06
			)
			clay(card, k, oval(x + 0.02 + down * 0.3, 1.66 - down * 1.2, 0.12, 0.12), k.white, 0.06)
		end
		roll(
			card,
			k,
			{ { -1.2, 0.16 }, { 0.2, 0.24 }, { 0.8, 0.5 - down * 0.2 }, { 0.88 + down * 0.2, 1.0 - down } },
			{ 0.2, 0.46, 0.52, 0.6 },
			own,
			0.09
		)
		clay(card, k, blob(-0.32, 0.98, 0.78, 0.76, 5, 0.08), next, 0.1)
		local turns = {}
		for i = 0, 12 do
			local a, r = i * 0.8, 0.62 * (1 - i / 13)
			turns[i + 1] = { -0.32 + r * cos(a), 0.98 + r * sin(a) }
		end
		card:Line(turns, 0.11, k.mix(next, k.ink, 0.5), 2)
		dot(card, k, 1.0 + down * 0.2, 1.06 - down, 0.08)
		card:Line({ { 0.96, 0.86 - down }, { 1.08, 0.82 - down }, { 1.16, 0.88 - down } }, 0.05, k.ink, 2)
	end,
	-- An elephant.
	function(card, k, bow, own, next)
		local down = if bow then 0.4 else 0
		for i, x in { -0.72, -0.24, 0.3, 0.7 } do
			local front = i > 2
			roll(
				card,
				k,
				{ { x + (if front and bow then 0.22 else 0), 0.2 }, { x, 0.62 } },
				{ 0.4, 0.4 },
				own,
				0.08
			)
		end
		clay(
			card,
			k,
			soft({
				{ -1.02, 0.5 },
				{ 0.1, 0.42 - down * 0.4 },
				{ 0.9, 0.52 - down * 0.6 },
				{ 0.92, 1.3 - down },
				{ 0, 1.52 - down * 0.3 },
				{ -0.9, 1.4 },
			}),
			own,
			0.1
		)
		card:Line({ { -0.98, 1.1 }, { -1.24, 0.86 }, { -1.2, 0.6 } }, 0.12, k.ink, 3)
		-- (its trunk: up when it stands, and very politely out to the side when it bows)
		roll(
			card,
			k,
			if bow
				then { { 1.1, 0.8 }, { 1.44, 0.4 }, { 1.86, 0.34 } }
				else { { 1.14, 1.16 }, { 1.52, 1.14 }, { 1.66, 1.66 } },
			{ 0.42, 0.34, 0.26 },
			own,
			0.08
		)
		clay(card, k, blob(0.86, 1.32 - down, 0.52, 0.5, 9, 0.08), own, 0.09)
		clay(card, k, blob(0.5, 1.28 - down, 0.36, 0.48, 3, 0.1), k.mix(own, next, 0.6), 0.08)
		dot(card, k, 1.04, 1.44 - down, 0.08)
		print(card, k, -0.42, 1.0, 0.24, -0.5, own)
	end,
	-- A duck.
	function(card, k, bow, own, next)
		local down = if bow then 0.74 else 0
		for side = 0, 1 do
			roll(
				card,
				k,
				{ { -0.12 + side * 0.36, 0.1 }, { 0.1 + side * 0.36, 0.1 } },
				{ 0.18, 0.2 },
				k.fire,
				0.06
			)
		end
		clay(
			card,
			k,
			soft({
				{ -1.16, 1.16 },
				{ -0.86, 0.42 },
				{ -0.1, 0.18 },
				{ 0.62, 0.4 },
				{ 0.72, 0.92 },
				{ 0.1, 1.02 },
				{ -0.56, 0.84 },
			}),
			own,
			0.1
		)
		roll(
			card,
			k,
			{ { 0.7 + down * 0.8, 1.46 - down * 1.2 }, { 1.08 + down * 0.8, 1.4 - down * 1.3 } },
			{ 0.28, 0.18 },
			k.fire,
			0.07
		)
		roll(card, k, { { 0.4, 0.7 }, { 0.46 + down * 0.4, 1.46 - down * 0.8 } }, { 0.44, 0.4 }, own, 0.09)
		clay(card, k, blob(0.46 + down * 0.7, 1.5 - down * 1.05, 0.38, 0.36, 4, 0.08), own, 0.09)
		card:Line(
			{ { -0.6, 0.72 }, { -0.2, 0.46 }, { 0.26, 0.66 } },
			{ 0.04, 0.1, 0.03 },
			k.mix(own, k.ink, 0.55),
			3
		)
		dot(card, k, 0.54 + down * 0.8, 1.6 - down * 1.1, 0.08)
	end,
}

function Thumb.animal(kit: Any, i: number, how: string, tone: number?, mirrored: boolean?): Any
	local n = tone or i
	return make(kit, "animal" .. i .. how .. n, function(card, k)
		card.step = 0.005
		ANIMALS[i](card, k, how == "bow", k.tones[n], if n == 2 then k.white else k.blue)
	end, mirrored)
end

function Thumb.squeeze(kit: Any): Any
	return make(kit, "squeeze", function(card, k)
		for side = -1, 1, 2 do
			for q = -1, 1 do
				local y = q * 0.34
				local x, x2 = side * (1.05 + 0.08 * q * q), side * (1.42 + 0.08 * q * q)
				card:Line({ { x2, y * 1.25 }, { x, y } }, { 0.13, 0.2 }, k.ink, 2)
				card:Line({ { x2, y * 1.25 }, { x, y } }, { 0.05, 0.1 }, k.white, 2)
			end
		end
	end)
end

-- ─── What she is made from ───────────────────────────────────────────────────────────

function Thumb.dough(kit: Any, step: number): Any
	return make(kit, "dough" .. step, function(card, k)
		if step == 1 then
			clay(card, k, blob(0, 2.1, 2.15, 2.08, 2, 0.1), k.fire, 0.14)
			card:Line(
				{ { -1.6, 1.3 }, { -0.6, 0.8 }, { 0.6, 0.9 }, { 1.4, 1.4 } },
				{ 0.05, 0.3, 0.24, 0.04 },
				k.mix(k.fire, k.blue, 0.75),
				4
			)
			card:Line({ { -1.3, 2.9 }, { -0.5, 3.4 }, { 0.3, 3.5 } }, { 0.04, 0.2, 0.04 }, k.yellow, 4)
			print(card, k, 0.6, 2.4, 0.62, 0.4, k.fire)
			return
		end
		if step == 2 then
			-- Pressed once: it has a waist now, and that is all.
			clay(
				card,
				k,
				soft({
					{ 0, 0.02 },
					{ 1.5, 0.12 },
					{ 1.7, 1.0 },
					{ 0.85, 1.95 },
					{ 1.55, 2.9 },
					{ 1.45, 4.0 },
					{ 0, 4.6 },
					{ -1.5, 4.0 },
					{ -1.55, 2.9 },
					{ -0.85, 1.95 },
					{ -1.7, 1.0 },
					{ -1.5, 0.12 },
				}),
				k.fire,
				0.14
			)
			card:Line(
				{ { -1.4, 0.9 }, { -0.4, 0.6 }, { 0.9, 0.8 } },
				{ 0.05, 0.26, 0.04 },
				k.mix(k.fire, k.blue, 0.75),
				4
			)
			for side = -1, 1, 2 do
				print(card, k, side * 0.72, 1.98, 0.42, side * 1.3, k.fire)
			end
			return
		end
		-- Arms and legs somebody has pulled out of it.
		for side = -1, 1, 2 do
			local up = if step == 3 then 0.5 else -0.2
			roll(
				card,
				k,
				{ { side * 0.6, 2.0 }, { side * 1.3, 1.9 + up * 0.5 }, { side * 1.7, 1.9 + up } },
				{ 0.62, 0.6, 0.66 },
				if step == 3 then k.fire else k.blue,
				0.12
			)
			roll(
				card,
				k,
				{ { side * 0.42, 0.34 }, { side * 0.4, 1.0 } },
				{ 0.72, 0.62 },
				if step == 3 then k.fire else k.blue,
				0.12
			)
		end
		clay(card, k, blob(0, 1.6, 0.92, 0.95, 6, 0.1), k.fire, 0.12)
		if step == 3 then
			clay(card, k, blob(0, 3.5, 1.42, 1.3, 7, 0.12), k.fire, 0.14)
			print(card, k, 0.1, 3.5, 0.5, 0.2, k.fire)
			print(card, k, 0.1, 1.6, 0.32, -0.4, k.fire)
			return
		end
		local skin = k.mix(k.fire, k.white, 0.6)
		-- (green strings, pushed through a press; a pot; two dots, for the moment)
		for i = -3, 3 do
			roll(
				card,
				k,
				{ { i * 0.42, 4.0 }, { i * 0.5, 2.5 + 0.1 * (i % 2) } },
				{ 0.34, 0.36 },
				if i % 2 == 0 then k.green else k.mix(k.green, k.leaf, 0.6),
				0.09
			)
		end
		clay(card, k, blob(0, 3.3, 1.26, 1.1, 7, 0.08), skin, 0.12)
		for i = -2, 2 do
			roll(
				card,
				k,
				{ { i * 0.5, 4.2 }, { i * 0.54, 3.75 + 0.12 * (i % 2) } },
				{ 0.36, 0.38 },
				if i % 2 == 0 then k.green else k.mix(k.green, k.leaf, 0.6),
				0.08
			)
		end
		clay(card, k, soft({ { -1.3, 4.1 }, { 1.36, 4.0 }, { 0.94, 5.1 }, { -0.8, 5.2 } }, 3), k.fire, 0.12)
		roll(card, k, { { -1.4, 4.14 }, { 0, 4.0 }, { 1.46, 4.06 } }, { 0.4, 0.44, 0.4 }, k.fire, 0.1)
		print(card, k, -0.2, 4.7, 0.26, 0.4, k.fire)
		dot(card, k, -0.5, 3.24, 0.16)
		dot(card, k, 0.5, 3.24, 0.16)
		card:Line({ { -0.26, 2.84 }, { 0, 2.7 }, { 0.3, 2.86 } }, 0.1, k.ink, 3)
		card:Fill(oval(-0.84, 2.92, 0.2, 0.13), k.fire)
		card:Fill(oval(0.84, 2.92, 0.2, 0.13), k.fire)
		roll(card, k, { { -0.76, 1.1 }, { 0, 0.98 }, { 0.78, 1.12 } }, { 0.26, 0.3, 0.26 }, k.yellow, 0.08)
		print(card, k, 0.1, 1.7, 0.34, 0.3, k.fire)
	end)
end

-- ─── The Big Hands ───────────────────────────────────────────────────────────────────

local function tip(card: Any, k: Any, x: number, y: number, r: number, turn: number)
	card:Fill(oval(x, y, r * 0.8, r, turn), k.mix(k.white, k.fire, 0.55))
	card:Ring(oval(x, y, r * 0.5, r * 0.64, turn), r * 0.12, k.mix(k.white, k.ink, 0.42))
end

function Thumb.fist(kit: Any, mirrored: boolean?): Any
	return make(kit, "fist", function(card, k)
		roll(card, k, { { 3.3, 4.0 }, { 3.2, 2.2 }, { 3.1, 0.6 } }, { 1.9, 1.7, 2.1 }, k.white, 0.13)
		roll(card, k, { { 2.3, 4.0 }, { 3.3, 4.16 }, { 4.3, 3.96 } }, { 0.6, 0.66, 0.6 }, k.yellow, 0.12)
		clay(card, k, blob(3.1, -0.3, 1.56, 1.5, 3, 0.08), k.white, 0.14)
		for i, x in { 4.15, 3.5, 2.85, 2.2 } do
			roll(
				card,
				k,
				{ { x, 0.3 }, { x - 0.06, -0.5 }, { x, -1.2 + 0.1 * (i % 2) } },
				{ 0.6, 0.66, 0.6 },
				k.white,
				0.09
			)
		end
		roll(card, k, { { 0.5, 0 }, { 1.3, 0.2 }, { 2.5, 0.42 } }, { 0.96, 0.9, 1.16 }, k.white, 0.13)
		tip(card, k, 0.42, 0.02, 0.34, 1.5)
		print(card, k, 2.6, 0.5, 0.3, 1.2, k.white)
	end, mirrored)
end

function Thumb.palm(kit: Any, mirrored: boolean?): Any
	return make(kit, "palm", function(card, k)
		roll(card, k, { { 0.3, -0.6 }, { 0.2, 1.0 }, { 0, 2.6 } }, { 2.6, 2.3, 3.0 }, k.white, 0.17)
		roll(card, k, { { -1.2, 0.5 }, { 0.2, 0.3 }, { 1.6, 0.56 } }, { 0.7, 0.78, 0.7 }, k.yellow, 0.15)
		local tips = { { -1.35, 7.7 }, { -0.35, 8.7 }, { 0.9, 8.4 }, { 2.1, 7.2 } }
		for i, p in tips do
			local x = -1.05 + (i - 1) * 0.78
			roll(
				card,
				k,
				{ { x, 4.2 }, { (x + p[1]) / 2 - 0.06, (4.2 + p[2]) / 2 }, p },
				{ 1.1, 1.0, 1.06 },
				k.white,
				0.15
			)
			tip(card, k, p[1], p[2] + 0.06, 0.4, 0.1 * (2.5 - i))
		end
		clay(card, k, blob(0.1, 3.5, 1.95, 1.85, 5, 0.08), k.white, 0.16)
		roll(card, k, { { -1.0, 2.9 }, { -2.3, 3.9 }, { -2.9, 5.2 } }, { 1.5, 1.2, 1.1 }, k.white, 0.15)
		tip(card, k, -2.92, 5.26, 0.4, 0.3)
		print(card, k, 0.35, 3.5, 0.95, 0.35, k.white)
	end, mirrored)
end

function Thumb.cup(kit: Any, mirrored: boolean?): Any
	return make(kit, "cup", function(card, k)
		for i = 1, 0, -1 do
			roll(card, k, {
				{ 6.4, 2.0 + i * 0.3 },
				{ 4.6, -0.2 + i * 0.45 },
				{ 2.4, -0.9 + i * 0.5 },
				{ 0.4, -0.3 + i * 0.5 },
			}, { 1.9, 1.9, 1.35, 1.0 }, k.white, 0.15)
		end
		roll(card, k, { { 5.7, 2.9 }, { 6.5, 2.5 }, { 7.2, 1.9 } }, { 0.6, 0.66, 0.6 }, k.yellow, 0.13)
		roll(card, k, { { 5.0, 0.8 }, { 4.0, 1.5 }, { 3.3, 2.3 } }, { 1.2, 1.0, 0.9 }, k.white, 0.14)
		tip(card, k, 3.28, 2.34, 0.32, 0.6)
		print(card, k, 4.3, -0.2, 0.5, 1.2, k.white)
	end, mirrored)
end

function Thumb.clap(kit: Any, mirrored: boolean?): Any
	return make(kit, "clap", function(card, k)
		roll(card, k, { { 1.5, -2.8 }, { 1.1, -1.6 }, { 0.85, -0.4 } }, { 1.5, 1.4, 1.5 }, k.white, 0.14)
		roll(card, k, { { 0.6, -2.0 }, { 1.3, -1.9 }, { 2.0, -2.2 } }, { 0.5, 0.56, 0.5 }, k.yellow, 0.12)
		roll(card, k, { { 1.15, 0 }, { 1.2, 1.4 }, { 1.0, 2.5 } }, { 1.1, 0.9, 0.7 }, k.white, 0.12)
		roll(card, k, { { 0.75, -0.5 }, { 0.8, 1.2 }, { 0.5, 2.9 } }, { 1.4, 1.1, 0.8 }, k.white, 0.14)
		roll(card, k, { { 1.1, -0.6 }, { 1.0, 0.4 }, { 0.8, 1.2 } }, { 0.8, 0.7, 0.62 }, k.white, 0.11)
		tip(card, k, 0.8, 1.2, 0.2, 0.2)
	end, mirrored)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

-- Triangles in space with a colour in every corner.
local function solid(w: Any): (Any, (Vector3, Vector3, Vector3, number, number?, number?, Vector3?) -> ())
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	return shape,
		function(a, b, d, one, two, three, out)
			local x, y, z = one, two or one, three or one
			if (b - a):Cross(d - a):Dot(out or V(0, 1, 0)) < 0 then
				b, d, y, z = d, b, z, y
			end
			local n = #shape.c
			shape:Triangle(
				shape:Vertex(a.X, a.Y, a.Z),
				shape:Vertex(b.X, b.Y, b.Z),
				shape:Vertex(d.X, d.Y, d.Z),
				x,
				-1,
				owner
			)
			shape.c[n + 1], shape.c[n + 2], shape.c[n + 3] = x, y, z
		end
end

-- Where the wheel has cracked: from its edge to her feet.
local function veins(half: boolean): { { Any } }
	local all = {}
	for i = 0, 8 do
		local a, points = i / 9 * 2 * pi + 0.3 * hash(i, 1), {}
		for q = 0, if half then 2 else 5 do
			local r = 4.3 - q * 0.62
			local b = a + 0.3 * (hash(i, q + 3) - 0.5)
			points[q + 1] = { r * cos(b), r * sin(b) }
		end
		table.insert(all, points)
		if i % 2 == 0 and not half then
			local from = points[3]
			table.insert(all, {
				from,
				{ from[1] * 0.86 + 0.5 * cos(a + 1.6), from[2] * 0.86 + 0.5 * sin(a + 1.6) },
				{ from[1] * 0.86 + 1.1 * cos(a + 1.3), from[2] * 0.86 + 1.1 * sin(a + 1.3) },
			})
		end
	end
	return all
end

function Thumb.wheel(kit: Any, how: string): Any
	local gold = how == "gold"
	return Toon.thing(kit, "thumb.wheel" .. how, function(w, c)
		local k = colours(w, c)
		local shape, face = solid(w)
		local SIDES, H = 28, Thumb.HIGH
		local top, side = k.mix(k.white, k.fire, 0.16), k.mix(k.fire, k.ink, 0.12)
		local function edge(i: number, r: number, y: number): Vector3
			local a = i / SIDES * 2 * pi
			local much = r * (1 + 0.025 * sin(a * 3 + 1))
			return V(much * cos(a), y, much * sin(a))
		end
		for i = 0, SIDES - 1 do
			local out = edge(i + 0.5, 1, 0)
			local rows = {
				{ 4.5, 0, k.ink },
				{ 4.62, 0.12, k.mix(side, k.ink, 0.4) },
				{ 4.66, H * 0.6, side },
				{ 4.44, H * 0.96, k.mix(side, 0xFFFFFF, 0.2) },
			}
			for q = 1, #rows - 1 do
				local one, two = rows[q], rows[q + 1]
				local a, b, d, e =
					edge(i, one[1], one[2]),
					edge(i + 1, one[1], one[2]),
					edge(i + 1, two[1], two[2]),
					edge(i, two[1], two[2])
				face(a, b, d, one[3], one[3], two[3], out)
				face(a, d, e, one[3], two[3], two[3], out)
			end
			-- Its top, with the grooves of the fingers in it.
			local rings = { 4.44, 4.2, 3.5, 3.34, 2.7, 2.54, 1.8, 1.64, 0 }
			for q = 1, #rings - 1 do
				local tone = if q % 2 == 1
					then k.mix(top, k.ink, if q == 1 then 0.5 else 0.26)
					else k.mix(top, 0xFFFFFF, 0.06 * q)
				local a, b, d, e =
					edge(i, rings[q], H),
					edge(i + 1, rings[q], H),
					edge(i + 1, rings[q + 1], H),
					edge(i, rings[q + 1], H)
				face(a, b, d, tone)
				face(a, d, e, tone)
			end
		end
		for layer = 1, if gold then 3 elseif how == "new" then 0 else 1 do
			local wide = if not gold then 0.07 elseif layer == 1 then 0.17 elseif layer == 2 then 0.1 else 0.045
			local tone = if not gold
				then k.ink
				elseif layer == 1 then k.fire
				elseif layer == 2 then k.glow
				else 0xFFFBE0
			local y = H + 0.015 * layer
			for _, points in veins(how == "half") do
				for i = 1, #points - 1 do
					local a, b = V(points[i][1], y, points[i][2]), V(points[i + 1][1], y, points[i + 1][2])
					local way = (b - a).Unit
					local off = V(-way.Z, 0, way.X) * wide
					local thin = if i == #points - 1 then 0.2 else 1
					face(a - off, b - off * thin, b + off * thin, tone)
					face(a - off, b + off * thin, a + off, tone)
				end
			end
		end
		return shape
	end, CARD)
end

-- What the Big Hands hold up behind her: it has been broken, and is better now.
function Thumb.plate(kit: Any): Any
	return make(kit, "plate", function(card, k)
		local blue = k.mix(k.blue, k.ink, 0.12)
		clay(card, k, blob(0, 0, 4.6, 4.6, 11, 0.05), blue, 0.17)
		for _, r in { 3.75, 2.7 } do
			card:Ring(oval(0, 0, r, r), 0.16, k.mix(blue, k.ink, 0.3))
		end
		for layer = 1, 3 do
			local wide = if layer == 1 then 0.5 elseif layer == 2 then 0.3 else 0.12
			local tone = if layer == 1 then k.ink elseif layer == 2 then k.glow else 0xFFFBE0
			for _, points in veins(false) do
				local widths = {}
				for i = 1, #points do
					widths[i] = wide * (1.1 - 0.7 * i / #points)
				end
				card:Line(points, widths, tone, 1)
			end
		end
	end)
end

local CRACKS = {
	{ { -0.62, 2.5 }, { -0.3, 2.28 }, { -0.36, 2.04 }, { 0.02, 1.86 }, { -0.06, 1.6 } },
	{ { 0.02, 1.86 }, { 0.34, 1.98 }, { 0.5, 1.74 } },
	{ { -0.06, 1.6 }, { 0.26, 1.42 }, { 0.2, 1.16 }, { 0.42, 0.94 } },
	{ { -0.36, 2.04 }, { -0.58, 1.8 }, { -0.5, 1.5 } },
	{ { -0.06, 1.6 }, { -0.3, 1.3 }, { -0.22, 1.0 }, { -0.42, 0.7 } },
	{ { 0.34, 1.98 }, { 0.44, 2.3 }, { 0.66, 2.44 } },
}
function Thumb.crack(kit: Any, step: any): Any
	return make(kit, "crack" .. step, function(card, k)
		local gold = step == "gold"
		for i, points in CRACKS do
			if gold or i <= step * 2 then
				local many = #points
				local widths = {}
				for q = 1, many do
					widths[q] = if q == many then 0.02 else 0.1 - 0.012 * q
				end
				if gold then
					local wide, thin = {}, {}
					for q, much in widths do
						wide[q], thin[q] = much * 1.9 + 0.03, much * 0.5
					end
					card:Line(points, wide, k.fire, 1)
					card:Line(points, widths, k.glow, 1)
					card:Line(points, thin, 0xFFFBE0, 1)
				else
					for q, much in widths do
						widths[q] = much * 1.5
					end
					card:Line(points, widths, k.ink, 1)
				end
			end
		end
	end)
end

function Thumb.ring(kit: Any): Any
	return Toon.thing(kit, "thumb.ring", function(w, c)
		local k = colours(w, c)
		local shape, face = solid(w)
		for layer = 1, 2 do
			local tone = if layer == 1 then k.mix(k.white, k.fire, 0.4) else k.white
			for i = 0, 31 do
				local function at(q: number, r: number): Vector3
					local a = q / 32 * 2 * pi
					return V(r * cos(a), 0.02 * layer, r * sin(a))
				end
				local much = if i % 2 == 0 then 1 else 0.9
				local next = if i % 2 == 0 then 0.9 else 1
				local inner = if layer == 1 then 0.62 else 0.74
				local outer = if layer == 1 then 1 else 0.92
				face(at(i, inner), at(i, outer * much), at(i + 1, outer * next), tone)
				face(at(i, inner), at(i + 1, outer * next), at(i + 1, inner), tone)
			end
		end
		return shape
	end, CARD)
end

function Thumb.slab(kit: Any): Any
	return make(kit, "slab", function(card, k)
		local L, s = Thumb.SLAB, 0.88
		local blue = k.mix(k.blue, k.ink, 0.3)
		clay(
			card,
			k,
			soft({
				{ 0, 0.02 },
				{ 0.1, 0.21 * s },
				{ L * 0.25, 0.24 * s },
				{ L * 0.5, 0.22 * s },
				{ L * 0.75, 0.25 * s },
				{ L - 0.1, 0.22 * s },
				{ L, 0 },
				{ L - 0.12, -0.23 * s },
				{ L * 0.7, -0.21 * s },
				{ L * 0.45, -0.24 * s },
				{ L * 0.2, -0.22 * s },
				{ 0.08, -0.2 * s },
			}),
			blue,
			0.03
		)
		print(card, k, 0.15, 0.0, 0.1, 0.4, blue)
		print(card, k, L - 0.16, 0.02, 0.1, -0.4, blue)
	end)
end

function Thumb.pin(kit: Any): Any
	return make(kit, "pin", function(card, k)
		roll(card, k, { { 0, -0.62 }, { 0.01, 0 }, { 0, 0.62 } }, { 0.1, 0.09, 0.1 }, k.yellow, 0.03)
		roll(card, k, { { 0, -0.36 }, { 0, 0 }, { 0, 0.36 } }, { 0.27, 0.29, 0.27 }, k.white, 0.035)
		for i = -1, 1 do
			local y = i * 0.27
			card:Fill(oval(0, y - 0.02, 0.05, 0.04), k.blue)
			for q = -1, 1 do
				card:Fill(oval(q * 0.045, y + 0.045 - 0.015 * q * q, 0.018, 0.024), k.blue)
			end
		end
	end)
end

function Thumb.door(kit: Any): Any
	return make(kit, "door", function(card, k)
		local wall = k.mix(k.fire, k.ink, 0.34)
		clay(
			card,
			k,
			soft({
				{ -2.25, -1.4 },
				{ 0, -1.36 },
				{ 2.25, -1.4 },
				{ 2.2, 0 },
				{ 2.25, 1.4 },
				{ 0, 1.36 },
				{ -2.25, 1.4 },
				{ -2.2, 0 },
			}, 3),
			wall,
			0.06
		)
		-- Its window: in there it is warm.
		roll(card, k, {
			{ -0.7, -0.5 },
			{ -0.8, 0.16 },
			{ -0.5, 0.62 },
			{ 0, 0.76 },
			{ 0.5, 0.62 },
			{ 0.8, 0.16 },
			{ 0.7, -0.5 },
		}, { 0.22, 0.2, 0.23, 0.21, 0.23, 0.2, 0.22 }, k.yellow, 0.04)
		local glass = soft({
			{ -0.6, -0.5 },
			{ 0.6, -0.5 },
			{ 0.68, 0.14 },
			{ 0.42, 0.52 },
			{ 0, 0.64 },
			{ -0.42, 0.52 },
			{ -0.68, 0.14 },
		}, 3)
		card:Fill(glass, function(_, y)
			return k.mix(0xFFF6C8, k.glow, min(max((y + 0.5) / 1.1, 0), 1))
		end)
		roll(card, k, { { -0.82, -0.56 }, { 0, -0.52 }, { 0.82, -0.56 } }, { 0.2, 0.22, 0.2 }, k.yellow, 0.04)
		for i = -1, 1 do
			roll(card, k, { { i * 0.32, -0.42 }, { i * 0.3, 0.5 } }, { 0.09, 0.09 }, k.dark, 0.02)
		end
		roll(card, k, { { 1.34, -0.4 }, { 1.38, 0 }, { 1.34, 0.4 } }, { 0.2, 0.17, 0.2 }, k.white, 0.04)
		print(card, k, -1.4, 0.46, 0.22, 0.4, wall)
		print(card, k, -1.24, -0.62, 0.18, -0.7, wall)
		print(card, k, 1.5, -0.86, 0.16, 0.9, wall)
	end)
end

function Thumb.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "thumb.room" .. kind, function(w, c)
		local k = colours(w, c)
		local mix = k.mix
		local room = Room.new(w, { far = 44 })
		if kind == 1 then
			local low, high = mix(k.fire, k.ink, 0.42), mix(k.fire, k.ink, 0.84)
			room:Wall({
				{ -20, low },
				{ 0, low },
				{ 14, mix(low, high, 0.35) },
				{ 34, mix(low, high, 0.8) },
				{ 60, high },
				{ 90, high },
			})
			-- Shelves full of things that are not finished yet.
			local dark, wood = mix(k.fire, k.ink, 0.72), mix(k.fire, k.ink, 0.58)
			for shelf = 0, 2 do
				local up = 8 + shelf * 11
				for i = 0, 8 do
					local turn = 100 + i * 20
					local far = math.abs(turn - 180)
					if far > 24 then
						room:Draw({ -8, -0.7, 8, -0.7, 8, 0.1, -8, 0.1 }, turn, up, wood, 1.7)
						local kind2 = floor(hash(i, shelf + 2) * 4)
						local x = 3 * (hash(i, shelf) - 0.5)
						if kind2 == 0 then
							room:Draw(
								soft(
									{ { x - 1.6, 0 }, { x + 1.6, 0 }, { x + 2.2, 4.2 }, { x - 2.2, 4.2 } },
									2
								),
								turn,
								up,
								dark,
								1.9
							)
						elseif kind2 == 1 then
							room:Draw(blob(x, 1.8, 2.1, 1.9, i), turn, up, dark, 1.9)
						elseif kind2 == 2 then
							room:Draw(
								soft({
									{ x - 1, 0 },
									{ x + 1, 0 },
									{ x + 1.9, 2 },
									{ x + 0.7, 3.6 },
									{ x + 1, 5 },
									{ x - 1, 5 },
									{ x - 0.7, 3.6 },
									{ x - 1.9, 2 },
								}, 2),
								turn,
								up,
								dark,
								1.9
							)
						else
							room:Draw(blob(x - 1.4, 1, 1.2, 1, i), turn, up, dark, 1.9)
							room:Draw(blob(x + 1.2, 1.2, 1.3, 1.2, i + 3), turn, up, dark, 2.0)
						end
					end
				end
			end
			-- The fire behind the grate.
			local function arch(s: number): { number }
				return soft({
					{ -7 * s, -3 },
					{ 7 * s, -3 },
					{ 7.6 * s, 8 * s },
					{ 4.6 * s, 14 * s },
					{ 0, 15.8 * s },
					{ -4.6 * s, 14 * s },
					{ -7.6 * s, 8 * s },
				}, 4)
			end
			room:Draw(arch(1.24), 180, 2, dark, 5.0)
			room:Draw(arch(1), 180, 2, k.glow, 5.2)
			room:Draw(arch(0.74), 180, 2, mix(k.glow, 0xFFF6C8, 0.6), 5.35)
			for i = -2, 2 do
				room:Draw(
					{ i * 2.9 - 0.34, -2, i * 2.9 + 0.34, -2, i * 2.9 + 0.34, 15, i * 2.9 - 0.34, 15 },
					180,
					2,
					dark,
					5.5
				)
			end
			room:Floor({
				{ 0, mix(k.glow, k.fire, 0.5) },
				{ 7, mix(k.fire, k.ink, 0.22) },
				{ 18, mix(k.fire, k.ink, 0.5) },
				{ 46.4, low },
			})
		else
			room:Wall({
				{ -20, k.white },
				{ 0, k.white },
				{ 16, mix(k.glow, k.white, 0.55) },
				{ 40, mix(k.yellow, k.white, 0.3) },
				{ 90, k.yellow },
			})
			-- The canyon: rolls laid on each other, by somebody with much time and no ruler.
			local bands = { k.fire, k.white, k.blue, k.yellow, k.fire, k.white, k.blue }
			for wall = 1, 2 do
				for i = 0, 6 do
					local turn = 96 + i * 28
					local away = math.abs(turn - 180)
					local tall = (if wall == 1 then 17 else 7) + away * 0.13 + 5 * hash(i, wall)
					if wall == 1 or away > 20 then
						local y = -2
						for q, tone in bands do
							local thick = tall / 7
							local reach = 9.4 - q * 0.42 + 1.1 * hash(i * 3 + q, wall)
							local own = mix(tone, k.white, if wall == 1 then 0.5 else 0.14)
							local path = soft({
								{ -reach, y + thick * 0.5 },
								{ -reach * 0.8, y + thick * 1.06 },
								{ 0, y + thick * (1.1 + 0.16 * hash(q, i)) },
								{ reach * 0.8, y + thick * 1.06 },
								{ reach, y + thick * 0.5 },
								{ reach * 0.8, y - thick * 0.1 },
								{ -reach * 0.8, y - thick * 0.1 },
							}, 2)
							room:Draw(path, turn, 0, mix(own, k.ink, 0.3), wall * 4.2 + q * 0.05)
							room:Draw(
								shift(path, -0.2, thick * 0.24),
								turn,
								0,
								own,
								wall * 4.2 + q * 0.05 + 0.02
							)
							y += thick
						end
					end
				end
			end
			room:Floor({
				{ 0, mix(k.yellow, k.white, 0.4) },
				{ 8, mix(k.fire, k.white, 0.4) },
				{ 20, mix(k.fire, k.white, 0.16) },
				{ 46.4, mix(k.fire, k.white, 0.5) },
			})
		end
		return room.shape
	end, Room.PLAIN)
end

return Thumb
