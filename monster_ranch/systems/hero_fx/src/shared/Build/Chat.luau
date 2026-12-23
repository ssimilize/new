--!native
--[[
	Chat: the stream of the sleepy cat (set streamcat): speech bubbles with faces, pixel hearts, windows with a cat in each, a
	counter, and more cats than anybody has asked for.

		Chat.bubble(kit, kind 1..4, mood, left?) -> thing      one unit to each side, its tip below to the right (left)
		                                      "hi" "cross" "love" "sleep" "wow" "shy"
		Chat.heart(kit, kind 1..3) -> thing   a heart of blocks, one unit to each side
		Chat.arrow(kit) -> thing              the pointer: its tip at the origin, 1.6 down
		Chat.window(kit, coat, mood) -> thing        a window with a cat, 1.2 to each side, one up and down
		Chat.counter(kit, text) -> thing      a pill with an eye and a number (digits, blanks, z), 0.5 up and down
		Chat.bar(kit) Chat.fill(kit)          a bar, 2.6 to each side, 0.34 up and down; what fills it: its left end at the origin,
		                                      one unit long
		Chat.sprite(kit, step 1..3) -> thing  she in blocks, coarse to fine, feet at the origin, in studs; step 3 lacks a corner
		Chat.corner(kit) -> thing             the corner, in the same place
		Chat.cat(kit, coat 1..6, mood) -> thing      a cat like a loaf of bread, one unit to each side
		                                      "open" "joy" "sleep" "wow"
		Chat.hang(kit, coat, mood?) -> thing  a cat that hangs by its paws: they are at the origin, 2.2 long
		Chat.pile(kit, kind, asleep) -> thing a mountain of cats: 1 wide, 2 high, 3 the front edge; one unit to each side
		Chat.flood(kit) -> thing              bubbles and nothing else, 2.7 to each side, 1.6 up and down
		Chat.eyes(kit, kind 1..2) -> thing    pairs of eyes in the dark, ten units to each side, twelve high
		Chat.chair(kit) Chat.desk(kit)        her place: a chair with ears, foot at the origin; a desk, its top at the origin
		Chat.cord(kit) -> thing               a cord to switch off with: its handle at the origin, nine units up
		Chat.frame(kit) -> thing              an empty window, 3.4 to each side, two up from the origin; its bar lies above
		Chat.lid(kit, down?) Chat.beam(kit)   a screen that goes off: half of the dark, its edge at the origin; the line of light
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, floor = math.sin, math.cos, math.floor
local Brush = Toon.Brush
local oval = Toon.oval
local CARD = { line = 0, tones = false }

local Chat = {}

function Chat.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	return {
		ink = mix(c.second, 0x1C0A28, 0.6),
		night = mix(c.second, 0x2E1656, 0.4),
		lilac = c.main,
		violet = mix(c.main, c.second, 0.42),
		soft = mix(c.main, 0xFFFFFF, 0.5),
		white = 0xFFFBF6,
		grey = mix(0xFFFBF6, c.main, 0.4),
		pink = c.accent,
		rose = mix(c.accent, 0xFFFFFF, 0.5),
		deep = mix(c.accent, c.second, 0.38),
		cream = c.tip,
		peach = c.hair,
		aqua = 0x35CBD6,
		mint = 0xA6F0E6,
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

local function block(u: number, v: number, ru: number, rv: number, square: number?): { number }
	return Brush.oval(u, v, ru, rv, nil, square or 5)
end

local function box(u0: number, v0: number, u1: number, v1: number): { number }
	return { u0, v0, u1, v0, u1, v1, u0, v1 }
end

-- A picture of blocks: rows from above, one letter a block, a blank or a point is nothing. rim = how much dark is around it.
local function blocks(
	card: Any,
	rows: { string },
	colours: Any,
	cell: number,
	u: number,
	v: number,
	rim: number?,
	ink: number?
)
	local step = card.step or 0.012
	for pass = if rim then 1 else 2, 2 do
		local more = if pass == 1 then rim :: number else 0
		for i, row in rows do
			local n = 1
			while n <= #row do
				local letter = string.sub(row, n, n)
				local last = n
				if letter == "." or letter == " " then
					n += 1
					continue
				end
				while last < #row do
					local after = string.sub(row, last + 1, last + 1)
					if after == letter or (pass == 1 and after ~= "." and after ~= " ") then
						last += 1
					else
						break
					end
				end
				card:Fill(
					box(
						u + (n - 1) * cell - more,
						v - i * cell - more,
						u + last * cell + more,
						v - (i - 1) * cell + more
					),
					if pass == 1 then ink else colours[letter]
				)
				-- They do not cover each other: all of a pass lie at one height.
				card:Up(-step)
				n = last + 1
			end
		end
		card:Up(step)
	end
end

-- ─── Hearts and bubbles ──────────────────────────────────────────────────────────────

local HEART = {
	".pp...pp.",
	"pwpp.pppp",
	"pwpppppps",
	"pppppppps",
	".pppppps.",
	"..pppps..",
	"...pps...",
	"....s....",
}

function Chat.heart(kit: Any, kind: number): Any
	return Toon.thing(kit, "chat.heart" .. kind, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local own = ({ k.pink, k.aqua, k.lilac })[kind]
		local mix = w.Colour.mix
		blocks(
			card,
			HEART,
			{ p = own, w = 0xFFFFFF, s = mix(own, k.ink, 0.28) },
			0.2,
			-0.9,
			0.84,
			0.085,
			k.ink
		)
		return card.shape
	end, CARD)
end

local function bubble(
	card: Any,
	k: Any,
	u: number,
	v: number,
	size: number,
	kind: number,
	mood: string,
	w: Any
)
	local own = ({ k.lilac, k.pink, k.white, k.aqua })[kind]
	local dark = w.Colour.mix(own, k.ink, 0.22)
	local function at(points: { { number } }): { { number } }
		local out = {}
		for i, p in points do
			out[i] = { u + p[1] * size, v + p[2] * size }
		end
		return out
	end
	local function put(x: number, y: number, rx: number, ry: number, square: number?): { number }
		return if square
			then Brush.oval(u + x * size, v + y * size, rx * size, ry * size, nil, square)
			else oval(u + x * size, v + y * size, rx * size, ry * size)
	end
	local tip = Brush.smooth(
		at({ { 0.05, -0.5 }, { 0.62, -0.42 }, { 0.72, -0.8 }, { 0.8, -1.05 }, { 0.45, -0.92 } }),
		true,
		2
	)
	local body = put(0, 0.08, 0.98, 0.74, 3.4)
	card:Fill(Toon.grow(tip, 0.075 * size), k.ink)
	card:Fill(Toon.grow(body, 0.075 * size), k.ink)
	card:Fill(tip, dark)
	card:Fill(body, dark)
	card:Fill(put(-0.03, 0.15, 0.92, 0.65, 3.2), own)
	card:Line(
		at({ { -0.78, 0.34 }, { -0.62, 0.62 }, { -0.36, 0.7 } }),
		{ 0.05 * size, 0.1 * size, 0.05 * size },
		0xFFFFFF
	)
	-- The face.
	local ink = k.ink
	for s = -1, 1, 2 do
		local x = s * 0.4
		if mood == "hi" then
			card:Fill(put(x, 0.2, 0.11, 0.17), ink)
			card:Fill(put(x - 0.03, 0.27, 0.045, 0.06), 0xFFFFFF)
		elseif mood == "wow" then
			card:Fill(put(x, 0.24, 0.2, 0.23), ink)
			card:Fill(put(x, 0.24, 0.145, 0.175), 0xFFFFFF)
			card:Fill(put(x, 0.22, 0.07, 0.09), ink)
		elseif mood == "cross" then
			card:Line(
				at({ { x + s * 0.17, 0.4 }, { x - s * 0.13, 0.22 }, { x + s * 0.17, 0.06 } }),
				0.1 * size,
				ink
			)
		elseif mood == "love" then
			local heart = Brush.smooth(
				at({
					{ x, 0.02 },
					{ x - 0.2, 0.26 },
					{ x - 0.12, 0.42 },
					{ x, 0.32 },
					{ x + 0.12, 0.42 },
					{ x + 0.2, 0.26 },
				}),
				true,
				2
			)
			card:Fill(Toon.grow(heart, 0.045 * size), ink)
			card:Fill(heart, if kind == 2 then 0xFFFFFF else k.pink)
		elseif mood == "shy" then
			card:Line(at({ { x - 0.14, 0.14 }, { x, 0.28 }, { x + 0.14, 0.14 } }), 0.085 * size, ink)
		else
			card:Line(at({ { x - 0.15, 0.2 }, { x, 0.1 }, { x + 0.15, 0.2 } }), 0.085 * size, ink)
		end
		if mood == "shy" or mood == "love" or mood == "sleep" then
			card:Fill(put(s * 0.66, -0.06, 0.14, 0.08), if kind == 2 then k.white else k.rose)
		end
	end
	if mood == "wow" then
		card:Fill(put(0, -0.2, 0.13, 0.16), ink)
	elseif mood == "cross" then
		card:Line(
			at({ { -0.24, -0.28 }, { -0.12, -0.16 }, { 0, -0.28 }, { 0.12, -0.16 }, { 0.24, -0.28 } }),
			0.08 * size,
			ink
		)
	elseif mood == "hi" then
		card:Fill(
			Brush.smooth(
				at({ { -0.2, -0.06 }, { 0, -0.1 }, { 0.2, -0.06 }, { 0.1, -0.3 }, { -0.1, -0.3 } }),
				true,
				2
			),
			ink
		)
		card:Fill(put(0, -0.23, 0.08, 0.05), k.rose)
	elseif mood == "sleep" then
		card:Fill(put(0, -0.16, 0.07, 0.08), ink)
	else
		-- A mouth like a cat's.
		card:Line(
			at({ { -0.2, -0.08 }, { -0.1, -0.2 }, { 0, -0.09 }, { 0.1, -0.2 }, { 0.2, -0.08 } }),
			0.075 * size,
			ink
		)
	end
end

function Chat.bubble(kit: Any, kind: number, mood: string, left: boolean?): Any
	return Toon.thing(kit, "chat.bubble" .. kind .. mood .. tostring(left == true), function(w, c)
		local card = Toon.card(w, left)
		bubble(card, Chat.colours(w, c), 0, 0, 1, kind, mood, w)
		return card.shape
	end, CARD)
end

function Chat.flood(kit: Any): Any
	return Toon.thing(kit, "chat.flood", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card.step = 0.002
		card:Fill(box(-2.8, -1.7, 2.8, 1.7), k.violet)
		local moods = { "wow", "hi", "love", "wow", "cross", "hi", "shy" }
		local i = 0
		for row = 0, 4 do
			for x = 0, 6 do
				i += 1
				bubble(
					card,
					k,
					-2.55 + x * 0.84 + (if row % 2 == 0 then 0 else 0.4) + 0.12 * (hash(i, 1) - 0.5),
					1.42 - row * 0.68 + 0.14 * (hash(i, 2) - 0.5),
					0.5 + 0.12 * hash(i, 3),
					floor(hash(i, 4) * 4) % 4 + 1,
					moods[floor(hash(i, 5) * 7) % 7 + 1],
					w
				)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── Cats ────────────────────────────────────────────────────────────────────────────

local LOAF = mirror({
	{ 0, 0.52 },
	{ 0.24, 0.54 },
	{ 0.5, 1.0 },
	{ 0.68, 0.94 },
	{ 0.8, 0.42 },
	{ 1.0, -0.2 },
	{ 0.94, -0.66 },
	{ 0.5, -0.8 },
	{ 0, -0.8 },
})

local function coats(w: Any, k: Any): { { number } }
	local mix = w.Colour.mix
	-- fur, marks, muzzle, eyes
	return {
		{ 0xF8A755, 0xD9762E, 0xFFF1D8, 0x4C8F3A },
		{ 0xA3ACD0, 0x737CAB, 0xEFF1FF, 0xE0A020 },
		{ 0x453A66, 0x2C2347, 0x6B5E92, 0xFFD54A },
		{ 0xFFF7EA, 0xF39A4A, 0xFFFFFF, 0x3D9BD0 },
		{ 0xF5DDB8, 0x7D5646, 0xFFF4E0, 0x3FA6DC },
		{ mix(k.lilac, 0xFFFFFF, 0.12), mix(k.lilac, k.ink, 0.3), 0xFFF3FF, k.aqua },
	}
end

-- A cat at any place of a drawing; turn in radians. Cheap: about 120 triangles, for the mountains.
local function loaf(
	card: Any,
	k: Any,
	w: Any,
	u: number,
	v: number,
	size: number,
	turn: number,
	coat: number,
	mood: string
)
	local cs, sn = cos(turn) * size, sin(turn) * size
	local function at(x: number, y: number): (number, number)
		return u + x * cs - y * sn, v + x * sn + y * cs
	end
	local function path(points: { { number } }): { { number } }
		local out = {}
		for i, p in points do
			local a, b = at(p[1], p[2])
			out[i] = { a, b }
		end
		return out
	end
	local function spot(x: number, y: number, rx: number, ry: number): { number }
		local a, b = at(x, y)
		return oval(a, b, rx * size, ry * size, turn)
	end
	local own = coats(w, k)[coat]
	local body = Brush.smooth(path(LOAF), true, 2)
	card:Fill(Toon.grow(body, 0.075 * size), k.ink)
	card:Fill(body, own[1])
	-- Ears, and what makes each coat its own.
	for s = -1, 1, 2 do
		card:Fill(
			Brush.smooth(path({ { s * 0.42, 0.62 }, { s * 0.56, 0.84 }, { s * 0.68, 0.56 } }), true, 1),
			k.rose
		)
	end
	if coat == 4 then
		card:Fill(
			Brush.smooth(
				path({ { 0.12, 0.48 }, { 0.42, 0.7 }, { 0.8, 0.3 }, { 0.62, 0.0 }, { 0.24, 0.12 } }),
				true,
				2
			),
			own[2]
		)
		card:Fill(spot(-0.72, -0.45, 0.2, 0.26), 0x54456E)
	elseif coat == 5 then
		card:Fill(spot(0, -0.12, 0.42, 0.36), own[2])
	elseif coat ~= 3 then
		for i = -1, 1 do
			card:Line(
				path({ { i * 0.2, 0.48 }, { i * 0.17, 0.26 - 0.05 * math.abs(i) } }),
				{ 0.1 * size, 0.04 * size },
				own[2]
			)
		end
		for s = -1, 1, 2 do
			card:Line(path({ { s * 0.95, -0.16 }, { s * 0.7, -0.2 } }), { 0.09 * size, 0.03 * size }, own[2])
		end
	end
	card:Fill(spot(0, -0.2, 0.27, 0.17), if coat == 5 then 0x95705E else own[3])
	-- Its paws lie before it.
	for s = -1, 1, 2 do
		card:Fill(spot(s * 0.3, -0.74, 0.22, 0.15), k.ink)
		card:Fill(spot(s * 0.3, -0.72, 0.16, 0.1), own[3])
	end
	for s = -1, 1, 2 do
		local x = s * 0.42
		local line = if coat == 3 then own[4] else k.ink
		if mood == "open" then
			card:Fill(spot(x, 0.04, 0.17, 0.2), k.ink)
			card:Fill(spot(x, 0.04, 0.125, 0.155), own[4])
			card:Fill(spot(x, 0.03, 0.055, 0.125), k.ink)
			card:Fill(spot(x - 0.05, 0.1, 0.04, 0.05), 0xFFFFFF)
		elseif mood == "wow" then
			card:Fill(spot(x, 0.05, 0.22, 0.25), k.ink)
			card:Fill(spot(x, 0.05, 0.175, 0.205), own[4])
			card:Fill(spot(x, 0.04, 0.135, 0.16), k.ink)
			card:Fill(spot(x - 0.06, 0.12, 0.06, 0.07), 0xFFFFFF)
		elseif mood == "joy" then
			card:Line(path({ { x - 0.15, -0.02 }, { x, 0.12 }, { x + 0.15, -0.02 } }), 0.085 * size, line)
		else
			card:Line(path({ { x - 0.15, 0.06 }, { x, -0.03 }, { x + 0.15, 0.06 } }), 0.085 * size, line)
		end
	end
	card:Fill(Brush.smooth(path({ { -0.08, -0.08 }, { 0.08, -0.08 }, { 0, -0.18 } }), true, 1), k.pink)
	if mood == "joy" or mood == "wow" then
		card:Fill(spot(0, -0.29, 0.09, 0.08), k.deep)
	else
		card:Line(path({ { -0.12, -0.24 }, { 0, -0.18 }, { 0.12, -0.24 } }), 0.05 * size, k.ink)
	end
end

function Chat.cat(kit: Any, coat: number, mood: string): Any
	return Toon.thing(kit, "chat.cat" .. coat .. mood, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		-- A tail, it lies round to the right.
		local own = coats(w, k)[coat]
		local tail = { { 0.7, -0.62 }, { 1.25, -0.55 }, { 1.38, -0.12 }, { 1.2, 0.16 } }
		card:Line(tail, { 0.3, 0.36, 0.36, 0.26 }, k.ink)
		card:Line(tail, { 0.18, 0.22, 0.22, 0.14 }, own[if coat == 5 then 2 else 1])
		loaf(card, k, w, 0, 0, 1, 0, coat, mood)
		return card.shape
	end, CARD)
end

function Chat.hang(kit: Any, coat: number, mood: string?): Any
	return Toon.thing(kit, "chat.hang" .. coat .. (mood or "wow"), function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local own = coats(w, k)[coat]
		card:Line({ { 0.12, -1.9 }, { 0.3, -2.5 }, { 0.62, -2.62 } }, { 0.2, 0.26, 0.2 }, k.ink)
		card:Line({ { 0.12, -1.9 }, { 0.3, -2.5 }, { 0.62, -2.62 } }, { 0.1, 0.15, 0.1 }, own[1])
		local body = Brush.smooth(
			mirror({ { 0, -0.7 }, { 0.36, -0.8 }, { 0.5, -1.5 }, { 0.42, -2.0 }, { 0, -2.1 } }),
			true,
			2
		)
		card:Fill(Toon.grow(body, 0.06), k.ink)
		card:Fill(body, own[1])
		card:Fill(oval(0, -1.62, 0.27, 0.36), own[3])
		for s = -1, 1, 2 do
			card:Fill(oval(s * 0.27, -2.12, 0.21, 0.15), k.ink)
			card:Fill(oval(s * 0.27, -2.12, 0.15, 0.095), own[3])
			card:Line({ { s * 0.3, -0.95 }, { s * 0.36, -0.4 }, { s * 0.12, 0 } }, { 0.3, 0.27, 0.3 }, k.ink)
			card:Line(
				{ { s * 0.3, -0.95 }, { s * 0.36, -0.4 }, { s * 0.12, 0 } },
				{ 0.18, 0.15, 0.18 },
				own[1]
			)
			card:Fill(oval(s * 0.12, 0.02, 0.12, 0.12), own[3])
		end
		loaf(card, k, w, 0, -0.62, 0.52, 0, coat, mood or "wow")
		return card.shape
	end, CARD)
end

local HILLS = {
	{ high = 0.55, many = 30, size = 0.155 },
	{ high = 1.0, many = 36, size = 0.165 },
	{ high = 0.22, many = 18, size = 0.15 },
}

function Chat.pile(kit: Any, kind: number, asleep: boolean): Any
	return Toon.thing(kit, "chat.pile" .. kind .. tostring(asleep), function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card.step = 0.0014
		local own = HILLS[kind]
		local high = own.high
		local hill = {}
		for i = 0, 14 do
			local u = -0.9 + i * 0.1286
			table.insert(hill, { u, high * 0.86 * (math.max(cos(u * 1.68), 0) ^ 0.9) })
		end
		local path = Brush.smooth(hill, false, 2)
		for _, v in { 0.9, -0.12, -0.9, -0.12 } do
			table.insert(path, v)
		end
		card:Fill(path, k.night)
		-- From the back to the front, from the top down.
		local moods = { "open", "joy", "open", "wow", "joy" }
		local before = 0
		for i = 1, own.many do
			local v = high * (1 - (i - 1) / own.many) ^ 1.05
			local half = 0.98 * math.acos(math.clamp(v / high, 0, 1) ^ 1.2) / 1.571
			local u = -half + 2 * half * ((i * 0.618 + 0.12 * hash(i, kind)) % 1)
			local coat = floor(hash(i, 7 + kind) * 6) % 6 + 1
			if coat == before then
				coat = coat % 6 + 1
			end
			before = coat
			loaf(
				card,
				k,
				w,
				u,
				v - 0.02 - 0.05 * hash(i, 5),
				own.size * (0.85 + 0.32 * hash(i, 2)),
				(hash(i, 3 + kind) - 0.5) * (if i % 5 == 0 then 4.4 else 1.1),
				coat,
				if asleep then "sleep" else moods[i % 5 + 1]
			)
		end
		return card.shape
	end, CARD)
end

function Chat.eyes(kit: Any, kind: number): Any
	return Toon.thing(kit, "chat.eyes" .. kind, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card.step = 0.004
		local tints = { 0xFFD54A, k.mint, 0xFFF1D8, k.rose }
		for i = 1, 14 do
			local n = i + kind * 40
			local u = -9.6 + 19.2 * ((i * 0.618 + 0.1 * hash(n, 1)) % 1)
			local v = 0.6 + 10.6 * ((i * 0.414 + 0.21 * kind + 0.1 * hash(n, 2)) % 1)
			local size = 0.75 + 0.75 * hash(n, 3)
			local lean = (hash(n, 4) - 0.5) * 0.7
			for s = -1, 1, 2 do
				local x, y = u + s * size * 0.78 * cos(lean), v + s * size * 0.78 * sin(lean)
				card:Fill(oval(x, y, size * 0.42, size * 0.5), tints[n % 4 + 1])
				card:Fill(oval(x, y, size * 0.13, size * 0.38), 0x160A20)
			end
		end
		return card.shape
	end, CARD)
end

-- ─── What a screen shows ─────────────────────────────────────────────────────────────

function Chat.window(kit: Any, coat: number, mood: string): Any
	return Toon.thing(kit, "chat.window" .. coat .. mood, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill(box(-1.28, -1.08, 1.28, 1.08), k.ink)
		card:Fill(box(-1.2, 0.68, 1.2, 1.0), k.lilac)
		card:Fill(box(-1.2, 0.68, 1.2, 0.76), k.violet)
		for i, own in { k.pink, k.cream, k.aqua } do
			card:Fill(oval(1.34 - i * 0.25, 0.86, 0.095, 0.095), k.ink)
			card:Fill(oval(1.34 - i * 0.25, 0.86, 0.06, 0.06), own)
		end
		card:Fill(box(-1.2, -1.0, 1.2, 0.62), ({ k.mint, k.cream, k.rose, k.soft, k.rose, k.mint })[coat])
		-- The cat sits a little too near.
		local own = coats(w, k)[coat]
		card:Fill(box(-0.92, -1.0, 0.92, -0.55), k.ink)
		card:Fill(box(-0.85, -1.0, 0.85, -0.55), own[1])
		loaf(card, k, w, 0, -0.16, 0.8, 0, coat, mood)
		card:Fill(box(-1.28, -1.08, 1.28, -1.0), k.ink)
		return card.shape
	end, CARD)
end

local ARROW = {
	"i..........",
	"ii.........",
	"iwi........",
	"iwwi.......",
	"iwwwi......",
	"iwwwwi.....",
	"iwwwwwi....",
	"iwwwwwgi...",
	"iwwwwwggi..",
	"iwwwwwgggi.",
	"iwwwwgiiiii",
	"iwwigwi....",
	"iwi.iwgi...",
	"ii..iwgi...",
	"i....iwgi..",
	".....iiii..",
}

function Chat.arrow(kit: Any): Any
	return Toon.thing(kit, "chat.arrow", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		blocks(card, ARROW, { i = k.ink, w = 0xFFFFFF, g = k.lilac }, 0.1, -0.05, 0.05, 0.03, 0xFFFFFF)
		return card.shape
	end, CARD)
end

local DIGITS = {
	["0"] = { "###", "#.#", "#.#", "#.#", "###" },
	["1"] = { ".#.", "##.", ".#.", ".#.", "###" },
	["2"] = { "###", "..#", "###", "#..", "###" },
	["3"] = { "###", "..#", ".##", "..#", "###" },
	["4"] = { "#.#", "#.#", "###", "..#", "..#" },
	["5"] = { "###", "#..", "###", "..#", "###" },
	["6"] = { "###", "#..", "###", "#.#", "###" },
	["7"] = { "###", "..#", ".#.", ".#.", ".#." },
	["8"] = { "###", "#.#", "###", "#.#", "###" },
	["9"] = { "###", "#.#", "###", "..#", "###" },
	z = { "...", "###", ".##", "##.", "###" },
}

function Chat.counter(kit: Any, text: string): Any
	return Toon.thing(kit, "chat.counter" .. text, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local cell = 0.11
		local wide = 0
		for i = 1, #text do
			wide += if string.sub(text, i, i) == " " then 2 * cell else 4 * cell
		end
		local half = (wide + 1.05) / 2 + 0.25
		card:Fill(block(0, 0, half + 0.09, 0.55, 8), k.ink)
		card:Fill(block(0, 0, half + 0.03, 0.49, 8), k.pink)
		card:Fill(block(0, 0, half - 0.05, 0.41, 8), k.night)
		-- An eye: so many look on.
		local x = -half + 0.62
		card:Fill(
			Brush.smooth({ { x - 0.36, 0 }, { x, 0.27 }, { x + 0.36, 0 }, { x, -0.27 } }, true, 3),
			0xFFFFFF
		)
		card:Fill(oval(x, 0, 0.17, 0.17), k.pink)
		card:Fill(oval(x, 0, 0.08, 0.08), k.ink)
		x += 0.6
		for i = 1, #text do
			local letter = string.sub(text, i, i)
			if letter == " " then
				x += 2 * cell
			else
				blocks(card, DIGITS[letter], { ["#"] = 0xFFFFFF }, cell, x, 2.5 * cell)
				x += 4 * cell
			end
		end
		return card.shape
	end, CARD)
end

function Chat.bar(kit: Any): Any
	return Toon.thing(kit, "chat.bar", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill(box(-2.7, -0.28, 2.7, 0.28), k.ink)
		card:Fill(box(-2.6, -0.38, 2.6, 0.38), k.ink)
		card:Fill(box(-2.6, -0.26, 2.6, 0.26), 0xFFFFFF)
		card:Fill(box(-2.5, -0.16, 2.5, 0.16), k.night)
		return card.shape
	end, CARD)
end

function Chat.fill(kit: Any): Any
	return Toon.thing(kit, "chat.fill", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill(box(0, -0.16, 1, 0.16), k.pink)
		card:Fill(box(0, 0.05, 1, 0.11), k.rose)
		return card.shape
	end, CARD)
end

-- She, in blocks: h hair, t its tips, f skin, l lash, e eye, r cheek, m hoodie, n its shade, a pink, k dark, s white.
local SHE = {
	"..mm......mm..",
	"..mam....mam..",
	".mmaammmmaamm.",
	".mhhhhhhhhhhm.",
	".hhhhhhhhhhhh.",
	"hhhhhhhhhhhhhh",
	"mhhfhhhffhhfhm",
	"mhfllffffllfhm",
	"kffeeffffeeffk",
	"kffeeffffeeffk",
	"trffffffffffrt",
	".ttffffffffft.",
	"....nmmmmn....",
	"..mmmmmmmmmm..",
	".mmmkmkkmkmmm.",
	".mmmmmmmmmmmm.",
	".ffnmmmmmmnff.",
	"...kkk..kkk...",
	"...ssa..ass...",
	"..ssss..ssss..",
}
local CELL = 0.25
local FROM = 8 -- the lacking corner: from this column on, down to this row
local LOW = 10

local function coarse(rows: { string }, much: number): { string }
	local out = {}
	for y = 1, #rows, much do
		local line = {}
		for x = 1, 14, much do
			local count: { [string]: number } = {}
			local best, most, none = ".", 0, 0
			for i = y, math.min(y + much - 1, #rows) do
				for j = x, math.min(x + much - 1, 14) do
					local letter = string.sub(rows[i], j, j)
					if letter == "." then
						none += 1
					else
						count[letter] = (count[letter] or 0) + 1
						if count[letter] > most then
							best, most = letter, count[letter]
						end
					end
				end
			end
			table.insert(line, if none > much * much * 0.6 then "." else best)
		end
		table.insert(out, table.concat(line))
	end
	return out
end

local function paint(k: Any, c: Any, w: Any): Any
	local mix = w.Colour.mix
	return {
		h = k.peach,
		t = k.cream,
		f = mix(c.skin or 0xFFE0CC, 0xFFFFFF, 0.1),
		l = k.ink,
		e = k.aqua,
		r = mix(k.pink, 0xFFFFFF, 0.35),
		m = k.lilac,
		n = k.violet,
		a = k.pink,
		k = k.night,
		s = k.white,
	}
end

function Chat.sprite(kit: Any, step: number): Any
	return Toon.thing(kit, "chat.sprite" .. step, function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local rows, cell = SHE, CELL
		if step < 3 then
			local much = if step == 1 then 4 else 2
			rows, cell = coarse(SHE, much), CELL * much
		else
			rows = table.clone(SHE)
			for i = 1, LOW do
				rows[i] = string.sub(rows[i], 1, FROM - 1)
			end
		end
		blocks(card, rows, paint(k, c, w), cell, -7 * CELL, 20 * CELL, 0.055, k.ink)
		if step == 3 then
			-- Nothing is there: small squares, as every picture program shows it.
			for i = 0, LOW - 1 do
				for j = FROM - 1, 13 do
					if (i + j) % 2 == 0 then
						card:Fill(
							box((j - 7) * CELL, (19 - i) * CELL, (j - 6) * CELL, (20 - i) * CELL),
							if i % 2 == 0 then k.soft else w.Colour.mix(k.soft, k.violet, 0.45)
						)
					end
				end
			end
		end
		return card.shape
	end, CARD)
end

function Chat.corner(kit: Any): Any
	return Toon.thing(kit, "chat.corner", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local rows = {}
		for i = 1, LOW do
			rows[i] = string.sub(SHE[i], FROM)
		end
		blocks(card, rows, paint(k, c, w), CELL, (FROM - 8) * CELL, 20 * CELL, 0.055, k.ink)
		return card.shape
	end, CARD)
end

-- ─── Her room ────────────────────────────────────────────────────────────────────────

function Chat.chair(kit: Any): Any
	return Toon.thing(kit, "chat.chair", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		for s = -1, 1, 2 do
			local tip = Brush.smooth({ { s * 0.7, 5.6 }, { s * 1.55, 7.0 }, { s * 1.85, 5.2 } }, true, 3)
			card:Rim(tip, 0.1, k.ink)
			card:Fill(tip, w.Colour.mix(k.night, k.violet, 0.35))
			card:Fill(
				Brush.smooth({ { s * 1.05, 5.7 }, { s * 1.5, 6.5 }, { s * 1.62, 5.5 } }, true, 2),
				k.pink
			)
		end
		local back = Brush.smooth(
			mirror({
				{ 0, 6.0 },
				{ 1.4, 5.9 },
				{ 1.95, 5.0 },
				{ 1.7, 3.6 },
				{ 2.1, 2.2 },
				{ 1.9, 0.4 },
				{ 0, 0.2 },
			}),
			true,
			4
		)
		card:Rim(back, 0.1, k.ink)
		card:Fill(back, w.Colour.mix(k.night, k.violet, 0.35))
		card:Fill(Toon.grow(back, -0.32), k.night)
		for s = -1, 1, 2 do
			card:Line(
				{ { s * 1.62, 4.9 }, { s * 1.4, 3.5 }, { s * 1.72, 2.2 }, { s * 1.6, 0.9 } },
				0.12,
				k.pink
			)
		end
		return card.shape
	end, CARD)
end

function Chat.desk(kit: Any): Any
	return Toon.thing(kit, "chat.desk", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		local mix = w.Colour.mix
		card:Fill(box(-15, -4, 15, 0.06), k.ink)
		card:Fill(box(-15, -4, 15, -0.08), mix(k.night, k.violet, 0.45))
		card:Fill(box(-15, -0.42, 15, -0.08), mix(k.violet, k.lilac, 0.35))
		card:Fill(box(-15, -0.56, 15, -0.42), k.pink)
		-- Keys, as low blocks before her.
		card:Fill(block(0, 0.02, 1.7, 0.27, 6), k.ink)
		card:Fill(block(0, 0.02, 1.6, 0.19, 6), k.grey)
		for i = 0, 8 do
			for j = 0, 1 do
				card:Fill(
					box(-1.42 + i * 0.32, -0.08 + j * 0.12, -1.18 + i * 0.32, 0 + j * 0.12),
					if (i + j) % 4 == 1 then k.pink elseif (i * 2 + j) % 5 == 0 then k.aqua else 0xFFFFFF
				)
			end
		end
		-- A mug with a face.
		card:Line({ { -3.0, 0.75 }, { -3.42, 0.62 }, { -3.0, 0.3 } }, 0.26, k.ink)
		card:Line({ { -3.0, 0.75 }, { -3.42, 0.62 }, { -3.0, 0.3 } }, 0.12, k.cream)
		card:Fill(box(-3.12, -0.1, -2.1, 1.12), k.ink)
		card:Fill(box(-3.04, -0.02, -2.18, 1.04), k.cream)
		card:Fill(box(-2.36, -0.02, -2.18, 1.04), mix(k.cream, k.peach, 0.6))
		for s = -1, 1, 2 do
			card:Line(
				{ { -2.65 + s * 0.2, 0.62 }, { -2.65 + s * 0.12, 0.54 }, { -2.65 + s * 0.04, 0.62 } },
				0.06,
				k.ink
			)
		end
		card:Line({ { -2.72, 0.42 }, { -2.65, 0.36 }, { -2.58, 0.42 } }, 0.05, k.ink)
		-- What she speaks into.
		card:Line({ { 3.5, -0.05 }, { 3.6, 0.9 }, { 2.75, 1.75 } }, 0.24, k.ink)
		card:Line({ { 3.5, -0.05 }, { 3.6, 0.9 }, { 2.75, 1.75 } }, 0.1, k.violet)
		card:Fill(Brush.oval(2.45, 1.95, 0.36, 0.58, 40, 3), k.ink)
		card:Fill(Brush.oval(2.45, 1.95, 0.27, 0.49, 40, 3), k.pink)
		card:Line({ { 2.22, 2.02 }, { 2.52, 2.3 } }, 0.08, k.rose)
		return card.shape
	end, CARD)
end

function Chat.cord(kit: Any): Any
	return Toon.thing(kit, "chat.cord", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill(box(-0.1, 0, 0.1, 9), k.ink)
		card:Fill(box(-0.04, 0, 0.04, 9), 0xFFFFFF)
		blocks(card, HEART, { p = k.pink, w = 0xFFFFFF, s = k.deep }, 0.13, -0.585, 0.3, 0.06, k.ink)
		return card.shape
	end, CARD)
end

function Chat.lid(kit: Any, down: boolean?): Any
	return Toon.thing(kit, "chat.lid" .. tostring(down == true), function(w)
		local card = Toon.card(w)
		if down then
			card:Fill(box(-3.4, -2, 3.4, 0), 0x0C0612)
		else
			card:Fill(box(-3.4, 0, 3.4, 2), 0x0C0612)
		end
		return card.shape
	end, CARD)
end

function Chat.frame(kit: Any): Any
	return Toon.thing(kit, "chat.frame", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill(box(-3.5, -0.1, 3.5, 2.34), k.ink)
		card:Fill(box(-3.4, 0, 3.4, 2), 0x0C0612)
		card:Fill(box(-3.4, 2.05, 3.4, 2.26), k.lilac)
		for i, own in { k.pink, k.cream, k.aqua } do
			card:Fill(box(3.42 - i * 0.24, 2.09, 3.56 - i * 0.24, 2.22), k.ink)
			card:Fill(box(3.45 - i * 0.24, 2.115, 3.53 - i * 0.24, 2.195), own)
		end
		return card.shape
	end, CARD)
end

function Chat.beam(kit: Any): Any
	return Toon.thing(kit, "chat.beam", function(w, c)
		local card, k = Toon.card(w), Chat.colours(w, c)
		card:Fill({ -1, 0, -0.8, -0.03, 0.8, -0.03, 1, 0, 0.8, 0.03, -0.8, 0.03 }, k.rose)
		card:Fill({ -0.9, 0, -0.7, -0.015, 0.7, -0.015, 0.9, 0, 0.7, 0.015, -0.7, 0.015 }, 0xFFFFFF)
		return card.shape
	end, CARD)
end

Chat.blocks, Chat.loaf, Chat.coats, Chat.HEART = blocks, loaf, coats, HEART

return Chat
