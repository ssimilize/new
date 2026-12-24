--!native
--[[
	Plush: cloth, cotton, buttons and thread, and who is made of them (set stitches).

		Plush.bed(kit) -> thing             5.4 to each side, 4 high; below 1.5 it is dark
		Plush.under(kit, how) -> thing      two eyes that glow, one unit wide: "look" "wide" "blink"
		Plush.flag(kit) -> thing            a paw with a white flag, 2.2 high
		Plush.giant(kit, mood, ears) -> thing       stands on the origin, 9.4 high, 4 to each side: "roar" "sad" "oh" "happy" "sleep";
		                                    ears 1: the one on the left is gone
		Plush.ear(kit) -> thing             that one, 2.8 high
		Plush.arm(kit, side) -> thing       an arm that comes round somebody: from the origin across to the other side, 7 long
		Plush.small(kit, mood) -> thing     the same as the giant, 2 high, its arms wide open: "shy" "happy"
		Plush.needle(kit) -> thing          3 long, its point at the origin, upward
		Plush.seam(kit) -> thing            five stitches, 1 to each side
		Plush.wing(kit, side, 1|2) -> thing             patchwork: from the origin to the right (-1: left), 5.6 long
		Plush.doll(kit, kind, how, right?) -> thing    bunny bear, 1.9 high: 1 2 (runs to the left, or to the right) "look"
		                                    "happy" "flat"; the bunny has one eye, "sees" both
		Plush.button(kit, tone) -> thing    one unit round
		Plush.figure(kit, 1..6) -> thing    five high: a dashed line grows (1-3), flat cloth (4), half full (5), full (6)
		Plush.cotton(kit) -> thing          one unit round
		Plush.star(kit, tone) -> thing      a cushion on a thread, one unit round
		Plush.blanket(kit) -> thing         before the picture: 2.1 to each side, its hem below
		Plush.room(kit, 1 the nursery|2 the quilt) -> thing
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, rad = math.sin, math.cos, math.pi, math.floor, math.rad
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Plush = {}

local K = {
	ink = 0x38234A,
	thread = 0xFFFFFF,
	dark = 0x6A4A86,
	pink = 0xF9A6C8,
	rose = 0xE86A9C,
	mint = 0x9FE2C8,
	sea = 0x5CBEA6,
	lilac = 0xBFA0EE,
	plum = 0x8A62C8,
	cream = 0xFFF2DE,
	sand = 0xF2D6B0,
	sun = 0xFFD674,
	white = 0xFFFFFF,
}

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 41.3 + n * 67.9) * 4937.1
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> (), other: boolean?): Any
	return Toon.thing(kit, "plush." .. key .. (if other then "m" else ""), function(w)
		local card = Toon.card(w, other)
		fn(card, w, w.Colour.mix)
		return card.shape
	end, CARD)
end
local function rim(card: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.1, K.ink)
	card:Fill(path, colour)
end
-- Stitches along a line: short ones, all of the same length, on one layer.
local function sew(card: Any, points: { Any }, colour: number?, long: number?, wide: number?)
	long = long or 0.2
	card.step = 0.0004
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local du, dv = b[1] - a[1], b[2] - a[2]
		local far = math.sqrt(du * du + dv * dv)
		local n = math.max(1, floor(far / (long * 1.8) + 0.5))
		for q = 0, n - 1 do
			local s, e = (q + 0.22) / n, (q + 0.78) / n
			card:Line(
				{ { a[1] + du * s, a[2] + dv * s }, { a[1] + du * e, a[2] + dv * e } },
				wide or 0.07,
				colour or K.thread,
				1
			)
		end
	end
	card.step = nil
	card:Up(0.012)
end
-- Stitches across it: this was torn once.
local function mend(card: Any, points: { Any }, colour: number?, size: number?)
	size = size or 0.16
	card:Line(points, 0.06, colour or K.ink, 1)
	card.step = 0.0004
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local du, dv = b[1] - a[1], b[2] - a[2]
		local far = math.sqrt(du * du + dv * dv)
		local n = math.max(1, floor(far / 0.34 + 0.5))
		for q = 0, n - 1 do
			local s = (q + 0.5) / n
			local u, v = a[1] + du * s, a[2] + dv * s
			local nu, nv = -dv / far * size, du / far * size
			card:Line({ { u - nu, v - nv }, { u + nu, v + nv } }, 0.07, colour or K.ink, 1)
		end
	end
	card.step = nil
	card:Up(0.012)
end
local function patch(
	card: Any,
	u: number,
	v: number,
	half: number,
	turn: number,
	colour: number,
	dots: number?
)
	local ca, sa = cos(turn), sin(turn)
	local corners = {}
	for i, q in { { -1, -0.9 }, { 1, -1 }, { 0.94, 0.95 }, { -1, 1 } } do
		corners[i] = { u + (q[1] * ca - q[2] * sa) * half, v + (q[1] * sa + q[2] * ca) * half }
	end
	local path = {}
	for _, c in corners do
		table.insert(path, c[1])
		table.insert(path, c[2])
	end
	card:Fill(path, colour)
	if dots then
		card.step = 0.0004
		for i = -1, 1 do
			for q = -1, 1 do
				if (i + q) % 2 == 0 then
					local a, b = i * half * 0.5, q * half * 0.5
					card:Fill(oval(u + a * ca - b * sa, v + a * sa + b * ca, half * 0.13, half * 0.13), dots)
				end
			end
		end
		card.step = nil
		card:Up(0.012)
	end
	table.insert(corners, corners[1])
	for i, c in corners do
		corners[i] = { u + (c[1] - u) * 1.02, v + (c[2] - v) * 1.02 }
	end
	mend(card, corners, K.ink, half * 0.13)
end
local function button(card: Any, u: number, v: number, r: number, colour: number, inner: number)
	card:Fill(oval(u, v, r * 1.14, r * 1.14), K.ink)
	card:Fill(oval(u, v, r, r), colour)
	card:Fill(oval(u, v, r * 0.74, r * 0.74), inner)
	for i = -1, 1, 2 do
		for q = -1, 1, 2 do
			card:Fill(oval(u + i * r * 0.24, v + q * r * 0.24, r * 0.12, r * 0.12), K.ink)
		end
	end
	card:Line({ { u - r * 0.24, v - r * 0.24 }, { u + r * 0.24, v + r * 0.24 } }, r * 0.1, K.white, 1)
	card:Line({ { u - r * 0.24, v + r * 0.24 }, { u + r * 0.24, v - r * 0.24 } }, r * 0.1, K.white, 1)
end

-- ─── The bed, and what lives there ───────────────────────────────────────────────────

function Plush.bed(kit: Any): Any
	return make(kit, "bed", function(card)
		-- The dark first.
		card:Fill(box(-5.0, 0, 5.0, 2.0), 0x140C24)
		for side = -1, 1, 2 do
			rim(card, Pals.box(side * 5.05 - 0.3, 0, side * 5.05 + 0.3, 2.4, 0.12), 0xB87A4A)
		end
		rim(
			card,
			soft({ { -5.4, 1.6 }, { -5.5, 4.4 }, { -4.9, 5.1 }, { -4.2, 4.4 }, { -4.1, 1.6 } }, 4),
			0xC88A54
		)
		card:Fill(Brush.star(-4.8, 3.9, 0.36, 0.45, 5), K.sun)
		rim(
			card,
			soft({ { -4.4, 2.6 }, { -4.2, 3.7 }, { -2.9, 3.8 }, { -2.2, 3.2 }, { -2.5, 2.4 } }, 4),
			K.white
		)
		sew(card, { { -4.0, 3.4 }, { -2.7, 3.45 } }, 0xC8D4F0)
		-- A quilt.
		local quilt = soft({
			{ -3.4, 1.5 },
			{ -3.5, 2.9 },
			{ -2.0, 3.3 },
			{ 1.0, 3.2 },
			{ 4.2, 3.2 },
			{ 5.2, 2.8 },
			{ 5.3, 1.5 },
			{ 4.2, 1.24 },
			{ 2.4, 1.5 },
			{ 0.6, 1.2 },
			{ -1.4, 1.5 },
		}, 4)
		rim(card, quilt, K.lilac)
		for i = 0, 7 do
			local u = -2.7 + i * 1.02
			for q = 0, 1 do
				local tone = ({ K.pink, K.mint, K.sun, K.cream })[1 + (i + q * 2) % 4]
				if i + q ~= 7 and (i + q) % 2 == 0 then
					card:Fill(box(u - 0.42, 1.62 + q * 0.74, u + 0.42, 2.28 + q * 0.74), tone)
				end
			end
		end
		sew(card, { { -3.3, 2.32 }, { 5.1, 2.32 } }, K.white)
		sew(
			card,
			{ { -3.2, 1.66 }, { -1.4, 1.7 }, { 0.6, 1.42 }, { 2.4, 1.7 }, { 4.2, 1.44 }, { 5.1, 1.66 } },
			K.white
		)
		rim(card, box(-5.2, 1.44, -3.4, 1.8), 0xB87A4A, 0.08)
	end)
end

function Plush.under(kit: Any, how: string): Any
	return make(kit, "under" .. how, function(card)
		for side = -1, 1, 2 do
			local u = side * 0.3
			if how == "blink" then
				card:Line({ { u - 0.2, 0.04 }, { u, -0.06 }, { u + 0.2, 0.04 } }, 0.07, 0xD8F87A, 3)
			else
				local r = if how == "wide" then 0.27 else 0.21
				card:Fill(oval(u, 0, r, r * 1.12), 0x8AC83A)
				card:Fill(oval(u, 0, r * 0.86, r), 0xE8FF9A)
				card:Fill(
					oval(u, 0, if how == "wide" then 0.07 else 0.1, if how == "wide" then 0.08 else 0.13),
					0x140C24
				)
			end
		end
	end)
end

function Plush.flag(kit: Any): Any
	return make(kit, "flag", function(card)
		card:Line({ { 0, 0.1 }, { 0.12, 2.2 } }, 0.17, K.ink, 1)
		card:Line({ { 0, 0.14 }, { 0.12, 2.16 } }, 0.08, 0xC88A54, 1)
		rim(
			card,
			soft(
				{ { 0.1, 1.2 }, { 0.8, 1.36 }, { 1.5, 1.16 }, { 1.56, 2.0 }, { 0.8, 2.26 }, { 0.14, 2.12 } },
				4
			),
			K.white,
			0.08
		)
		sew(card, { { 0.24, 1.36 }, { 0.8, 1.5 }, { 1.4, 1.32 } }, 0xC8D4F0, 0.14, 0.05)
		rim(
			card,
			soft({
				{ -0.5, -0.6 },
				{ -0.56, 0.2 },
				{ -0.2, 0.52 },
				{ 0.26, 0.48 },
				{ 0.44, 0.1 },
				{ 0.36, -0.6 },
			}, 4),
			K.plum,
			0.09
		)
		mend(card, { { -0.36, -0.1 }, { 0.26, -0.06 } }, K.ink, 0.12)
	end)
end

local function giantHead(card: Any, mood: string, ears: number, s: number, cy: number)
	-- Everything as it is on the giant; s makes it smaller.
	local function p(u: number, v: number): Any
		return { u * s, cy + v * s }
	end
	for side = -1, 1, 2 do
		-- Right in the picture stays, left comes off.
		if side > 0 or ears == 2 then
			rim(
				card,
				soft({
					p(side * 0.8, 1.6),
					p(side * 1.0, 3.4),
					p(side * 1.7, 4.3),
					p(side * 2.3, 3.6),
					p(side * 2.2, 2.2),
					p(side * 1.8, 1.2),
				}, 4),
				if side > 0 then K.plum else K.sea,
				0.12 * s + 0.02
			)
			card:Fill(
				soft({
					p(side * 1.2, 1.8),
					p(side * 1.3, 3.2),
					p(side * 1.7, 3.7),
					p(side * 1.95, 3.2),
					p(side * 1.8, 1.8),
				}, 4),
				K.pink
			)
		else
			card:Fill(
				soft({ p(-1.9, 1.3), p(-1.7, 1.9), p(-1.2, 1.7), p(-0.8, 2.1), p(-0.7, 1.5) }, 3),
				K.ink
			)
			card:Fill(
				soft({ p(-1.8, 1.3), p(-1.6, 1.74), p(-1.2, 1.56), p(-0.9, 1.9), p(-0.8, 1.4) }, 3),
				K.white
			)
		end
	end
	rim(
		card,
		soft({
			p(-2.5, 0.2),
			p(-2.2, 1.5),
			p(-1.0, 2.1),
			p(1.0, 2.1),
			p(2.2, 1.5),
			p(2.5, 0.2),
			p(2.1, -1.3),
			p(0.9, -1.8),
			p(-0.9, -1.8),
			p(-2.1, -1.3),
		}, 4),
		K.plum,
		0.12 * s + 0.02
	)
	card:Fill(
		soft({
			p(0.1, 2.0),
			p(1.0, 2.0),
			p(2.1, 1.44),
			p(2.4, 0.2),
			p(2.0, -1.24),
			p(0.9, -1.7),
			p(0.2, -1.6),
			p(0.4, 0.2),
		}, 4),
		K.lilac
	)
	mend(card, { p(0.1, 2.0), p(0.36, 0.9), p(0.34, 0.5) }, K.ink, 0.17 * s)
	mend(card, { p(0.2, -1.6), p(0.28, -1.2) }, K.ink, 0.17 * s)
	if ears == 2 then
		mend(card, { p(-1.9, 1.4), p(-0.9, 1.9) }, K.ink, 0.2 * s)
	end
	for side = -1, 1, 2 do
		card:Fill(oval(side * 1.55 * s, cy - 0.35 * s, 0.42 * s, 0.26 * s), K.rose)
		local u, v = side * 0.95 * s, cy + 0.42 * s
		if mood == "happy" or mood == "sleep" then
			local up = if mood == "happy" then 1 else -1
			card:Line({
				{ u - 0.42 * s, v - 0.12 * s * up },
				{ u, v + 0.2 * s * up },
				{ u + 0.42 * s, v - 0.12 * s * up },
			}, 0.17 * s, K.ink, 4)
		elseif side < 0 then
			button(card, u, v, 0.56 * s, K.sun, 0xFFF0B8)
		else
			card:Fill(oval(u, v, 0.6 * s, 0.64 * s), K.ink)
			card:Fill(oval(u, v, 0.5 * s, 0.54 * s), 0xE8FF9A)
			local look = if mood == "roar" then 0 else -0.12
			card:Fill(oval(u, v + look * s, 0.2 * s, 0.26 * s), K.ink)
			card:Fill(oval(u - 0.1 * s, v + (look + 0.14) * s, 0.09 * s, 0.09 * s), K.white)
		end
		if mood == "roar" then
			card:Line(
				{ { u - side * 0.6 * s, v + 0.42 * s }, { u + side * 0.6 * s, v + 0.9 * s } },
				0.24 * s,
				K.ink,
				1
			)
		elseif mood == "sad" then
			card:Line(
				{ { u - side * 0.5 * s, v + 0.92 * s }, { u + side * 0.5 * s, v + 0.68 * s } },
				0.17 * s,
				K.ink,
				1
			)
			card:Fill(
				soft(
					{ p(side * 1.35, 0.2), p(side * 1.2, -0.3), p(side * 1.36, -0.5), p(side * 1.52, -0.3) },
					3
				),
				0x7AD0FF
			)
		end
	end
	if mood == "roar" or mood == "happy" then
		local deep = if mood == "roar" then 1.5 else 1.16
		local mouth = soft(
			{ p(-1.2, -0.44), p(0, -0.36), p(1.2, -0.44), p(0.9, -deep), p(0, -deep - 0.14), p(-0.9, -deep) },
			4
		)
		card:Rim(mouth, 0.08 * s, K.ink)
		card:Fill(mouth, 0x5A1E4A)
		card:Fill(oval(0, cy - (deep - 0.2) * s, 0.5 * s, 0.22 * s), K.rose)
		-- Teeth of felt.
		for i = -2, 2 do
			if i ~= 0 then
				card:Fill({
					(i * 0.44 - 0.18) * s,
					cy - 0.42 * s,
					(i * 0.44 + 0.18) * s,
					cy - 0.42 * s,
					i * 0.44 * s,
					cy - 0.76 * s,
				}, K.white)
			end
		end
	elseif mood == "oh" then
		card:Fill(oval(0, cy - 0.9 * s, 0.26 * s, 0.32 * s), K.ink)
	else
		local up = if mood == "sad" then 1 else -1
		card:Line({
			p(-0.5, -0.86 - 0.12 * up),
			p(-0.2, -0.86 + 0.14 * up),
			p(0.2, -0.86 + 0.14 * up),
			p(0.5, -0.86 - 0.12 * up),
		}, 0.15 * s, K.ink, 4)
		if mood == "sad" then
			card:Fill(
				{ -0.34 * s, cy - 0.76 * s, -0.08 * s, cy - 0.74 * s, -0.2 * s, cy - 1.04 * s },
				K.white
			)
		end
	end
	card:Fill(soft({ p(-0.24, 0.0), p(0.24, 0.0), p(0, -0.26) }, 3), K.ink)
end

function Plush.giant(kit: Any, mood: string, ears: number): Any
	return make(kit, "giant" .. mood .. ears, function(card)
		for side = -1, 1, 2 do
			rim(card, oval(side * 1.5, 0.52, 1.1, 0.62), if side > 0 then K.sea else K.plum, 0.12)
			card:Fill(oval(side * 1.5, 0.44, 0.6, 0.34), K.pink)
			-- Arms, up or down, and paws.
			local coat = if side > 0 then K.lilac else K.mint
			if mood == "roar" or mood == "happy" then
				local h = if mood == "roar" then 0 else -0.9
				rim(
					card,
					soft({
						{ side * 1.7, 4.3 },
						{ side * 3.1, 5.0 + h * 0.5 },
						{ side * 3.5, 6.7 + h },
						{ side * 4.4, 7.5 + h },
						{ side * 5.2, 6.7 + h },
						{ side * 4.9, 4.7 + h * 0.6 },
						{ side * 3.7, 3.2 },
						{ side * 1.9, 2.7 },
					}, 4),
					coat,
					0.12
				)
				mend(card, { { side * 2.7, 4.7 + h * 0.4 }, { side * 3.0, 3.1 } }, K.ink, 0.18)
				card:Fill(oval(side * 4.4, 6.3 + h, 0.42, 0.36), K.pink)
				for q = -1, 1 do
					card:Fill(oval(side * 4.4 + q * 0.42, 6.9 + h - 0.1 * math.abs(q), 0.16, 0.18), K.pink)
				end
			elseif mood ~= "sleep" then
				rim(
					card,
					soft({
						{ side * 2.0, 4.0 },
						{ side * 3.2, 3.4 },
						{ side * 4.0, 2.3 },
						{ side * 3.9, 1.6 },
						{ side * 3.1, 1.6 },
						{ side * 2.6, 2.4 },
						{ side * 1.9, 2.8 },
					}, 4),
					coat,
					0.12
				)
				mend(card, { { side * 2.5, 3.9 }, { side * 2.3, 2.7 } }, K.ink, 0.18)
			end
		end
		rim(
			card,
			soft({
				{ -2.4, 0.9 },
				{ -2.8, 2.2 },
				{ -2.2, 4.0 },
				{ -1.2, 4.7 },
				{ 1.2, 4.7 },
				{ 2.2, 4.0 },
				{ 2.8, 2.2 },
				{ 2.4, 0.9 },
				{ 1.2, 0.3 },
				{ -1.2, 0.3 },
			}, 4),
			K.plum,
			0.12
		)
		card:Fill(oval(0, 2.2, 1.8, 1.7), K.cream)
		sew(card, {
			{ -1.55, 1.7 },
			{ -1.5, 2.8 },
			{ -0.8, 3.6 },
			{ 0.8, 3.6 },
			{ 1.5, 2.8 },
			{ 1.55, 1.7 },
			{ 0.8, 0.9 },
			{ -0.8, 0.9 },
			{ -1.55, 1.7 },
		}, K.sand, 0.24, 0.09)
		patch(card, 0.7, 1.7, 0.5, 0.2, K.mint, K.white)
		patch(card, -2.1, 1.5, 0.42, -0.2, K.sun)
		-- A zip, and it has never been opened.
		card:Line({ { -0.5, 2.9 }, { -0.4, 2.4 }, { -0.5, 1.6 } }, 0.16, 0xA8A0B8, 2)
		rim(card, box(-0.64, 1.3, -0.4, 1.62), 0xE8E4F0, 0.05)
		giantHead(card, mood, ears, 1, 6.2)
	end)
end

function Plush.small(kit: Any, mood: string): Any
	return make(kit, "small" .. mood, function(card)
		for side = -1, 1, 2 do
			rim(card, oval(side * 0.3, 0.12, 0.24, 0.13), K.sea, 0.06)
			rim(
				card,
				soft({
					{ side * 0.36, 0.72 },
					{ side * 0.86, 0.94 },
					{ side * 1.06, 0.8 },
					{ side * 0.9, 0.62 },
					{ side * 0.4, 0.44 },
				}, 4),
				if side > 0 then K.lilac else K.mint,
				0.06
			)
		end
		rim(
			card,
			soft({
				{ -0.44, 0.2 },
				{ -0.5, 0.5 },
				{ -0.3, 0.86 },
				{ 0.3, 0.86 },
				{ 0.5, 0.5 },
				{ 0.44, 0.2 },
				{ 0, 0.06 },
			}, 4),
			K.plum,
			0.06
		)
		card:Fill(oval(0, 0.46, 0.3, 0.3), K.cream)
		giantHead(card, if mood == "shy" then "oh" else mood, 2, 0.26, 1.18)
	end)
end

function Plush.ear(kit: Any): Any
	return make(kit, "ear", function(card)
		rim(
			card,
			soft({ { -0.6, 0 }, { -0.8, 1.6 }, { -0.1, 2.7 }, { 0.6, 2.0 }, { 0.7, 0.8 }, { 0.5, 0 } }, 4),
			K.sea,
			0.12
		)
		card:Fill(
			soft({ { -0.3, 0.3 }, { -0.4, 1.5 }, { -0.04, 2.1 }, { 0.3, 1.6 }, { 0.36, 0.4 } }, 4),
			K.pink
		)
		-- What it is made of.
		for i, p in { { -0.4, 0.0, 0.26 }, { 0, -0.1, 0.32 }, { 0.36, 0.02, 0.25 } } do
			card:Fill(oval(p[1], p[2], p[3] + 0.07, p[3] + 0.07), K.ink)
			card:Fill(oval(p[1], p[2], p[3], p[3]), if i == 2 then K.white else 0xF0ECF8)
		end
	end)
end

function Plush.arm(kit: Any, side: number): Any
	return make(kit, "arm" .. side, function(card)
		-- From the right of the picture (1) to the left.
		local function p(u: number, v: number): Any
			return { -side * u, v }
		end
		rim(
			card,
			soft({
				p(-1.0, 1.5),
				p(1.0, 1.3),
				p(3.4, 0.9),
				p(5.6, 1.2),
				p(6.9, 0.7),
				p(7.1, -0.4),
				p(6.2, -1.3),
				p(4.6, -1.3),
				p(2.4, -1.3),
				p(-1.0, -1.7),
			}, 4),
			if side > 0 then K.lilac else K.mint,
			0.13
		)
		mend(card, { p(1.4, 1.2), p(1.7, 0), p(1.4, -1.3) }, K.ink, 0.2)
		sew(card, { p(2.2, 0.7), p(4.4, 0.6), p(5.4, 0.8) }, K.white, 0.24, 0.08)
		patch(card, p(3.3, -0.4)[1], -0.4, 0.5, 0.3 * side, if side > 0 then K.sun else K.pink, K.white)
		card:Fill(oval(-side * 5.9, -0.1, 0.62, 0.5), K.pink)
		for i = -1, 1 do
			card:Fill(oval(-side * (6.62 - 0.1 * math.abs(i)), -0.1 + i * 0.44, 0.2, 0.17), K.pink)
		end
	end)
end

-- ─── What it takes ───────────────────────────────────────────────────────────────────

function Plush.needle(kit: Any): Any
	return make(kit, "needle", function(card)
		card:Fill({ 0, -0.1, 0.18, 0.6, 0.17, 2.7, 0, 3.1, -0.17, 2.7, -0.18, 0.6 }, K.ink)
		card:Fill({ 0, 0.1, 0.09, 0.64, 0.08, 2.66, 0, 2.94, -0.08, 2.66, -0.09, 0.64 }, 0xDCE4F4)
		card:Fill({ 0.02, 0.4, 0.08, 0.64, 0.07, 2.4, 0.02, 2.4 }, K.white)
		card:Fill(oval(0, 2.54, 0.05, 0.22), K.ink)
		card:Line({ { 0, 2.6 }, { 0.6, 2.9 }, { 0.9, 2.2 }, { 1.5, 2.0 }, { 1.6, 1.3 } }, 0.16, K.ink, 5)
		card:Line({ { 0, 2.6 }, { 0.6, 2.9 }, { 0.9, 2.2 }, { 1.5, 2.0 }, { 1.6, 1.34 } }, 0.08, K.rose, 5)
	end)
end

function Plush.seam(kit: Any): Any
	return make(kit, "seam", function(card)
		for i = -2, 2 do
			local u = i * 0.42
			card:Line({ { u - 0.13, -0.26 }, { u + 0.13, 0.26 } }, 0.17, K.ink, 1)
			card:Line({ { u - 0.13, -0.26 }, { u + 0.13, 0.26 } }, 0.09, K.rose, 1)
		end
	end)
end

function Plush.button(kit: Any, tone: number): Any
	return make(kit, "button" .. tone, function(card)
		local c = ({ { K.sun, 0xFFF0B8 }, { K.rose, K.pink }, { K.sea, K.mint } })[tone]
		button(card, 0, 0, 0.9, c[1], c[2])
	end)
end

function Plush.cotton(kit: Any): Any
	return make(kit, "cotton", function(card)
		local ones = {
			{ 0, 0, 0.62 },
			{ -0.55, 0.1, 0.42 },
			{ 0.52, 0.16, 0.44 },
			{ -0.2, 0.5, 0.42 },
			{ 0.3, 0.52, 0.36 },
			{ -0.3, -0.42, 0.42 },
			{ 0.32, -0.4, 0.4 },
		}
		for _, p in ones do
			card:Fill(oval(p[1], p[2], p[3] + 0.09, p[3] + 0.09), K.ink)
		end
		for _, p in ones do
			card:Fill(oval(p[1], p[2], p[3], p[3]), 0xEAE4F4)
		end
		for _, p in ones do
			card:Fill(oval(p[1] - 0.05, p[2] + 0.06, p[3] * 0.8, p[3] * 0.78), K.white)
		end
	end)
end

function Plush.star(kit: Any, tone: number): Any
	return make(kit, "star" .. tone, function(card, w)
		local c = ({ K.sun, K.pink, K.mint, K.lilac })[tone]
		card:Line({ { 0, 0.8 }, { 0, 12 } }, 0.07, K.white, 1)
		local points = {}
		for i = 0, 9 do
			local a = i / 10 * 2 * pi + pi / 2
			local r = if i % 2 == 0 then 1 else 0.6
			points[i + 1] = { r * cos(a), r * sin(a) }
		end
		local path = Brush.smooth(points, true, 3)
		rim(card, path, c, 0.09)
		points[11] = points[1]
		for i, p in points do
			points[i] = { p[1] * 0.8, p[2] * 0.8 }
		end
		sew(card, points, K.white, 0.13, 0.05)
		Pals.face(card, w, {
			x = 0,
			y = 0,
			size = 0.52,
			mood = if tone % 2 == 0 then "sleep" else "smile",
			ink = K.ink,
			cheek = K.rose,
		})
	end)
end

function Plush.wing(kit: Any, side: number, step: number): Any
	return make(kit, "wing" .. side .. step, function(card)
		local s = if step == 1 then 0.14 else -0.14
		local function p(u: number, v: number): Any
			return { side * u, v + s * u * 0.2 }
		end
		local wing = soft({
			p(0, 0.5),
			p(1.4, 2.2),
			p(3.0, 3.5),
			p(5.0, 3.7),
			p(5.7, 3.1),
			p(5.0, 2.0),
			p(5.1, 0.7),
			p(4.2, 0.6),
			p(3.8, -0.7),
			p(2.9, -0.5),
			p(2.2, -1.7),
			p(1.3, -1.2),
			p(0.3, -1.0),
		}, 3)
		rim(card, wing, K.plum, 0.14)
		-- Every field from another blanket.
		card:Fill(
			soft({ p(0.4, 0.4), p(1.5, 1.9), p(2.9, 3.0), p(2.7, 1.2), p(2.0, -1.1), p(0.9, -0.7) }, 3),
			K.pink
		)
		card:Fill(
			soft(
				{ p(3.1, 3.1), p(4.0, 3.4), p(4.3, 2.0), p(3.9, 0.6), p(3.6, -0.2), p(2.9, 0.0), p(2.9, 1.4) },
				3
			),
			K.mint
		)
		card:Fill(
			soft(
				{ p(4.3, 3.4), p(5.0, 3.4), p(5.3, 3.0), p(4.8, 2.0), p(4.8, 1.1), p(4.3, 1.1), p(4.5, 2.2) },
				3
			),
			K.sun
		)
		card.step = 0.0004
		for i = 0, 6 do
			local q = p(0.9 + 0.36 * (i % 4), 0.1 + 0.56 * floor(i / 2) - 0.2 * (i % 2))
			card:Fill(oval(q[1], q[2], 0.11, 0.11), K.white)
		end
		card.step = nil
		card:Up(0.012)
		mend(card, { p(2.9, 3.1), p(2.8, 1.3), p(2.2, -1.2) }, K.ink, 0.17)
		mend(card, { p(4.2, 3.4), p(4.4, 2.0), p(4.0, 0.7) }, K.ink, 0.15)
		sew(card, { p(0.5, 0.8), p(1.6, 2.1), p(3.0, 3.2), p(4.8, 3.5) }, K.white, 0.2, 0.07)
		button(card, side * 0.5, 0.1, 0.44, K.sun, 0xFFF0B8)
	end)
end

function Plush.doll(kit: Any, kind: string, how: any, right: boolean?): Any
	return make(kit, "doll" .. kind .. how, function(card)
		local coat = if kind == "bunny" then K.pink else K.sand
		local inner = if kind == "bunny" then K.cream else K.cream
		if how == "flat" then
			rim(card, oval(0.5, 0.34, 0.5, 0.3), coat, 0.08)
			rim(card, oval(-0.4, 0.5, 0.56, 0.46), coat, 0.08)
			for i = 0, 1 do
				rim(
					card,
					soft({
						{ -0.8, 0.6 + 0.2 * i },
						{ -1.4, 0.8 + 0.4 * i },
						{ -1.5, 0.5 + 0.4 * i },
						{ -0.9, 0.3 + 0.2 * i },
					}, 3),
					coat,
					0.07
				)
			end
			for side = -1, 1, 2 do
				card:Line(
					{ { -0.4 + side * 0.22 - 0.09, 0.62 }, { -0.4 + side * 0.22 + 0.09, 0.46 } },
					0.06,
					K.ink,
					1
				)
				card:Line(
					{ { -0.4 + side * 0.22 - 0.09, 0.46 }, { -0.4 + side * 0.22 + 0.09, 0.62 } },
					0.06,
					K.ink,
					1
				)
			end
			return
		end
		local run = how == 1 or how == 2
		local lean = if run then -0.12 else 0
		for side = -1, 1, 2 do
			local out, up = side * 0.24, 0
			if run then
				local fore = (how == 1) == (side > 0)
				out, up = side * 0.2 + (if fore then -0.24 else 0.24), if fore then 0.12 else 0.04
			end
			card:Line({ { side * 0.18, 0.4 }, { out, 0.12 + up } }, 0.3, K.ink, 1)
			card:Line({ { side * 0.18, 0.4 }, { out, 0.12 + up } }, 0.18, coat, 1)
			card:Fill(oval(out - (if run then 0.08 else 0), 0.09 + up, 0.2, 0.11), K.ink)
			card:Fill(oval(out - (if run then 0.08 else 0), 0.1 + up, 0.14, 0.06), inner)
		end
		-- Arms: before it when it runs, up when it is happy.
		for side = -1, 1, 2 do
			local hand = if run
				then { lean - 0.6 + side * 0.08, 0.78 + side * 0.1 }
				elseif how == "happy" or how == "sees" then { side * 0.66, 1.14 }
				else { side * 0.5, 0.42 }
			card:Line({ { side * 0.26 + lean * 0.5, 0.74 }, hand }, 0.28, K.ink, 1)
			card:Line({ { side * 0.26 + lean * 0.5, 0.74 }, hand }, 0.16, coat, 1)
		end
		rim(
			card,
			soft({
				{ -0.36, 0.3 },
				{ 0.36, 0.3 },
				{ 0.4, 0.6 },
				{ 0.22 + lean, 0.92 },
				{ -0.22 + lean, 0.92 },
				{ -0.4, 0.6 },
			}, 4),
			coat,
			0.08
		)
		card:Fill(oval(lean * 0.3, 0.56, 0.22, 0.22), inner)
		mend(card, { { -0.1, 0.72 }, { -0.06, 0.42 } }, K.ink, 0.07)
		local hx, hy = lean * 1.6, 1.26
		for side = -1, 1, 2 do
			if kind == "bunny" then
				local tip = if side < 0
					then { hx - 0.62, hy + 0.62 }
					else { hx + 0.34 + (if run then 0.3 else 0), hy + 1.06 }
				rim(
					card,
					soft({
						{ hx + side * 0.1, hy + 0.3 },
						{ (hx + side * 0.1 + tip[1]) / 2 - 0.12, (hy + 0.4 + tip[2]) / 2 + 0.1 },
						tip,
						{ (hx + side * 0.36 + tip[1]) / 2 + 0.12, (hy + 0.3 + tip[2]) / 2 - 0.08 },
						{ hx + side * 0.36, hy + 0.22 },
					}, 4),
					if side < 0 then K.mint else coat,
					0.07
				)
			else
				rim(card, oval(hx + side * 0.38, hy + 0.36, 0.2, 0.2), coat, 0.07)
				card:Fill(oval(hx + side * 0.38, hy + 0.35, 0.1, 0.1), K.pink)
			end
		end
		rim(card, oval(hx, hy, 0.5, 0.43), coat, 0.08)
		card:Fill(oval(hx, hy - 0.14, 0.24, 0.16), inner)
		card:Fill(oval(hx, hy - 0.06, 0.07, 0.05), K.ink)
		for side = -1, 1, 2 do
			card:Fill(oval(hx + side * 0.36, hy - 0.12, 0.09, 0.06), K.rose)
		end
		local both = kind == "bear" or how == "sees"
		if how == "happy" and kind == "bear" then
			for side = -1, 1, 2 do
				card:Line({
					{ hx + side * 0.21 - 0.09, hy + 0.03 },
					{ hx + side * 0.21, hy + 0.13 },
					{ hx + side * 0.21 + 0.09, hy + 0.03 },
				}, 0.06, K.ink, 3)
			end
		else
			card:Fill(oval(hx - 0.2, hy + 0.08, 0.1, 0.13), K.ink)
			card:Fill(oval(hx - 0.23, hy + 0.13, 0.04, 0.045), K.white)
			if both then
				button(card, hx + 0.21, hy + 0.08, 0.17, K.sun, 0xFFF0B8)
			else
				-- Here was one.
				card:Line({ { hx + 0.13, hy + 0.16 }, { hx + 0.29, hy } }, 0.045, K.ink, 1)
				card:Line({ { hx + 0.13, hy }, { hx + 0.29, hy + 0.16 } }, 0.045, K.ink, 1)
				card:Line(
					{ { hx + 0.21, hy + 0.08 }, { hx + 0.3, hy - 0.14 }, { hx + 0.24, hy - 0.26 } },
					0.035,
					K.rose,
					3
				)
			end
		end
		if how == "look" then
			card:Fill(oval(hx, hy - 0.22, 0.06, 0.07), K.ink)
		else
			card:Line(
				{ { hx - 0.1, hy - 0.17 }, { hx, hy - 0.23 }, { hx + 0.1, hy - 0.17 } },
				0.045,
				K.ink,
				3
			)
		end
	end, right)
end

function Plush.figure(kit: Any, stage: number): Any
	return make(kit, "figure" .. stage, function(card, w)
		-- Somebody like her: a head, two ears, arms, legs.
		local fat = if stage == 6 then 1.12 elseif stage == 5 then 1.0 else 0.9
		local points: { any } = {}
		for _, p in
			{
				{ 0, 0.5 },
				{ 0.5, 0.1 },
				{ 1.1, 0.14 },
				{ 1.0, 1.0 },
				{ 0.92, 1.8 },
				{ 1.8, 1.5 },
				{ 2.1, 1.9 },
				{ 1.0, 2.76 },
				{ 1.6, 3.5 },
				{ 1.5, 4.5 },
				{ 1.6, 5.7 },
				{ 1.0, 5.9 },
				{ 0.6, 4.96 },
				{ -0.6, 4.96 },
				{ -1.0, 5.9 },
				{ -1.6, 5.7 },
				{ -1.5, 4.5 },
				{ -1.6, 3.5 },
				{ -1.0, 2.76 },
				{ -2.1, 1.9 },
				{ -1.8, 1.5 },
				{ -0.92, 1.8 },
				{ -1.0, 1.0 },
				{ -1.1, 0.14 },
				{ -0.5, 0.1 },
			}
		do
			table.insert(points, { p[1] * fat, p[2] })
		end
		if stage <= 3 then
			-- As far as the needle has come.
			local n = floor(#points * stage / 3)
			local line = {}
			for i = 1, n do
				line[i] = points[i]
			end
			if stage == 3 then
				line[n + 1] = points[1]
			end
			sew(card, line, K.ink, 0.26, 0.2)
			sew(card, line, K.rose, 0.26, 0.11)
			return
		end
		local path = soft(points, 3)
		rim(card, path, if stage == 4 then K.pink else K.pink, 0.11)
		card:Fill(
			soft({
				{ 0.1, 0.6 },
				{ 0.5 * fat, 0.24 },
				{ 0.98 * fat, 0.3 },
				{ 0.9 * fat, 1.1 },
				{ 0.8 * fat, 2.6 },
				{ 1.44 * fat, 3.5 },
				{ 1.36 * fat, 4.4 },
				{ 1.44 * fat, 5.6 },
				{ 1.04 * fat, 5.7 },
				{ 0.66 * fat, 4.8 },
				{ 0.1, 4.8 },
			}, 3),
			K.mint
		)
		mend(card, { { 0.1, 4.8 }, { 0.16, 3.6 }, { 0.1, 2.4 }, { 0.12, 0.7 } }, K.ink, 0.13)
		if stage >= 5 then
			card:Fill(oval(-0.5, 4.3, 0.3, 0.2), K.white)
			card:Fill(oval(-0.4, 1.9, 0.2, 0.34), K.white)
		end
		button(card, 0.56 * fat, 3.94, 0.34, K.sun, 0xFFF0B8)
		if stage == 4 then
			card:Line({ { -0.72, 4.0 }, { -0.34, 3.88 } }, 0.1, K.ink, 1)
			card:Line({ { -0.4, 3.3 }, { 0, 3.36 }, { 0.4, 3.3 } }, 0.09, K.ink, 3)
		else
			card:Fill(oval(-0.54 * fat, 3.94, 0.17, 0.24), K.ink)
			card:Fill(oval(-0.6 * fat, 4.04, 0.07, 0.08), K.white)
			Pals.face(card, w, { x = 0, y = 3.62, size = 0.01, mood = "smile", ink = K.ink, cheek = false })
			card:Line({ { -0.4, 3.4 }, { 0, 3.24 }, { 0.4, 3.4 } }, 0.1, K.ink, 4)
		end
		card:Fill(oval(-0.98 * fat, 3.5, 0.24, 0.15), K.rose)
		card:Fill(oval(0.98 * fat, 3.5, 0.24, 0.15), K.rose)
	end)
end

-- ─── Before the picture ──────────────────────────────────────────────────────────────

function Plush.blanket(kit: Any): Any
	return make(kit, "blanket", function(card)
		local tones = { K.pink, K.mint, K.lilac, K.sun, K.cream }
		card:Fill(box(-2.16, -1.26, 2.16, 1.5), K.ink)
		card.step = 0.0004
		for i = 0, 7 do
			for q = 0, 4 do
				local u, v = -2.12 + i * 0.53, -1.22 + q * 0.53
				card:Fill(box(u, v, u + 0.53, v + 0.53), tones[1 + (i * 2 + q * 3) % 5])
			end
		end
		card.step = nil
		card:Up(0.012)
		for i = 1, 7 do
			local u = -2.12 + i * 0.53
			sew(card, { { u, -1.2 }, { u, 1.4 } }, K.white, 0.05, 0.02)
		end
		for q = 1, 4 do
			local v = -1.22 + q * 0.53
			sew(card, { { -2.1, v }, { 2.1, v } }, K.white, 0.05, 0.02)
		end
		for _, p in { { -1.33, 0.1, 1 }, { 0.26, 0.63, 2 }, { 1.32, -0.43, 3 } } do
			button(
				card,
				p[1],
				p[2],
				0.15,
				({ K.sun, K.rose, K.sea })[p[3]],
				({ 0xFFF0B8, K.pink, K.mint })[p[3]]
			)
		end
		-- Its hem.
		for i = 0, 15 do
			card:Fill(oval(-2.03 + i * 0.27, -1.26, 0.15, 0.09), K.ink)
			card:Fill(oval(-2.03 + i * 0.27, -1.25, 0.125, 0.07), K.white)
		end
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Plush.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "plush.room" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = if kind == 1 then 46 else 44, sides = 40 })
		if kind == 1 then
			local rows: { any } =
				{ { -2, 0x2A1C48 }, { 0, 0x2A1C48 }, { 0, 0x7A64A8 }, { 2.6, 0x7A64A8 }, { 2.6, 0x4A3C80 } }
			for up = 8, 84, 6 do
				table.insert(rows, { up, mix(0x4A3C80, 0x221A48, up / 84) })
			end
			table.insert(rows, { 90, 0x221A48 })
			room:Wall(rows)
			room:Floor({ { 0, 0x7A62A8 }, { 9, 0x5E4A8E }, { 24, 0x483878 }, { 46.4, 0x2A1C48 } })
			-- Wallpaper: moons and stars.
			for i = 0, 34 do
				local turn, up = 100 + (i % 9) * 19 + 9.5 * (floor(i / 9) % 2), 9 + 11 * floor(i / 9)
				if i % 2 == 0 then
					room:Draw(Brush.star(0, 0, 1.0, 0.45, 5), turn, up, 0x6A58A4, 0.3)
				else
					room:Draw(oval(0, 0, 0.9, 0.9), turn, up, 0x6A58A4, 0.3)
					room:Draw(oval(0.4, 0.24, 0.72, 0.72), turn, up, mix(0x4A3C80, 0x221A48, up / 84), 0.4)
				end
			end
			-- A window with the moon.
			local turn = 214
			room:Draw(Pals.box(-6.4, -7.4, 6.4, 7.4, 1.2), turn, 17, 0x8A74B8, 0.6)
			room:Draw(Pals.box(-5.6, -6.6, 5.6, 6.6, 0.8), turn, 17, 0x3A5AA8, 0.7)
			room:Draw(oval(1.2, 1.4, 3.0, 3.0), turn, 17, 0x6A8AD0, 0.8)
			room:Draw(oval(1.2, 1.4, 2.3, 2.3), turn, 17, 0xFFF6D8, 0.9)
			room:Draw(box(-0.3, -6.6, 0.3, 6.6), turn, 17, 0x8A74B8, 1.0)
			room:Draw(box(-5.6, -0.3, 5.6, 0.3), turn, 17, 0x8A74B8, 1.0)
			for side = -1, 1, 2 do
				room:Draw(
					soft({
						{ side * 7.4, 8.4 },
						{ side * 3.4, 8.2 },
						{ side * 4.6, 1.0 },
						{ side * 6.0, -8.6 },
						{ side * 7.8, -8.4 },
					}, 4),
					turn,
					17,
					0xB06AA8,
					1.1
				)
				room:Draw(
					soft({
						{ side * 5.4, 8.0 },
						{ side * 4.4, 7.8 },
						{ side * 5.4, 1.0 },
						{ side * 6.4, -8.0 },
						{ side * 6.8, -4 },
					}, 4),
					turn,
					17,
					0xC884BC,
					1.2
				)
			end
			return room.shape
		end
		-- The sky is a quilt.
		local tones = { 0xFFC2D8, 0xBFEBD8, 0xD8C4F8, 0xFFE6A8, 0xFFF2DE, 0xA8D8F4 }
		local rows: { any } = {}
		for up = -84, 84, 6 do
			table.insert(rows, { up, 0xE8D8F4 })
		end
		table.insert(rows, { 90, 0xE8D8F4 })
		room:Wall(rows)
		for q = -5, 9 do
			local up = q * 8.6
			local n = 21
			for i = 0, n - 1 do
				local turn = 90 + (i + 0.5) * 180 / n
				local half = 3.45 * cos(rad(up)) + 0.12
				local tone = tones[1 + (i * 2 + q * 3 + 60) % 6]
				if half > 0.8 then
					room:Draw(
						box(-half, -3.4, half, 3.4),
						turn,
						up,
						mix(tone, 0x8A6AD0, 0.1 + 0.05 * hash(i, q + 9)),
						0.3
					)
					room:Draw(box(-half * 0.92, -3.12, half * 0.92, 3.12), turn, up, tone, 0.4)
					local kindOf = floor(hash(i + 3, q + 20) * 4)
					if kindOf == 1 then
						for a = -1, 1 do
							for b = -1, 1 do
								if (a + b) % 2 == 0 then
									room:Draw(
										oval(a * half * 0.5, b * 1.7, 0.46, 0.46),
										turn,
										up,
										0xFFFFFF,
										0.5
									)
								end
							end
						end
					elseif kindOf == 2 then
						for a = -1, 1 do
							room:Draw(
								box(a * half * 0.56 - 0.24, -3.0, a * half * 0.56 + 0.24, 3.0),
								turn,
								up,
								0xFFFFFF,
								0.5
							)
						end
					end
				end
			end
		end
		return room.shape
	end, Room.PLAIN)
end

return Plush
