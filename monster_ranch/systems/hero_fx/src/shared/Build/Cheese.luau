--!native
--[[
	Cheese: a moon that is one, and who lives behind it (set firstcheese).

		Cheese.mate(kit, mood, step 0|1|2) -> thing     a mouse in a space suit, stands on the origin, 1.95 high; step 0 floats
		Cheese.giant(kit, mood) -> thing    the one as big as a planet: its head round the origin, one unit from the middle to the
		                                    side, ears 1.75 up, helmet 2.15 round, shoulders down to -2.6. Moods: "look" "beg" "open"
		                                    "love" "full" "oh"
		Cheese.mitts(kit) -> thing          its two hands over the edge of something: the edge is the line v = 0
		Cheese.hill(kit) -> thing           the horizon: 30 to each side, its highest line at v = 0
		Cheese.hole(kit) -> thing           a crater, lies flat (turn it), 1 to each side
		Cheese.flag(kit) -> thing           4.6 high, the foot of the pole at the origin, the cloth to the right
		Cheese.piece(kit, bites 0..2) -> thing          a piece of moon, 0.8 to each side, round the origin
		Cheese.rest(kit) -> thing           what is left of the moon: a crescent that lies on its back, 6 to each side, its hollow
		                                    at the origin
		Cheese.wing(kit, side) -> thing     sun sails: from the origin to the right (-1: left), 5.4 long
		Cheese.planet(kit, 1..3) -> thing   gouda, blue cheese with a ring, camembert with a piece out, one unit round
		Cheese.capsule(kit, mood) -> thing  it has landed: stands on the origin, 3.4 high, 1.7 to each side, with ears
		Cheese.chute(kit) -> thing          open, its cords meet at the origin, 5 high, 3.2 to each side
		Cheese.lump(kit, 1|2) -> thing      the same cloth with somebody under it, 3.6 high, 2.2 to each side
		Cheese.galaxy(kit) -> thing         one unit from its middle to the ends of its arms; it turns
		Cheese.nose(kit) -> thing           the last thing one sees, one unit round (Reel:Over)
		Cheese.earth(kit) -> thing          home, far away, one unit round
		Cheese.room(kit, 1..3) -> thing     Room: 1 space over the moon (its floor is cheese), 2 the light of a galaxy, 3 space without a floor
]]
local Pals = require(script.Parent.Pals)
local Room = require(script.Parent.Room)
local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi, floor, rad = math.sin, math.cos, math.pi, math.floor, math.rad
local Brush, oval = Toon.Brush, Toon.oval
local CARD = { line = 0, tones = false }
local Cheese = {}

local K = {
	ink = 0x231640,
	cheese = 0xFFCB3D,
	light = 0xFFE58A,
	deep = 0xE8962A,
	dark = 0xB86420,
	fur = 0xC9BBE4,
	furlight = 0xE9E0F8,
	furdeep = 0x9A88C4,
	pink = 0xFF9DBE,
	suit = 0xF7F4FF,
	suitdeep = 0xC4BCE6,
	orange = 0xFF7A2E,
	glass = 0xBFEFFF,
	white = 0xFFFFFF,
	cell = 0x2A4FC8,
	celllight = 0x5C9CFF,
	gold = 0xFFC247,
}

local function heart(u: number, v: number, s: number): { number }
	return Brush.smooth({
		{ u, v - s },
		{ u - 0.62 * s, v - 0.35 * s },
		{ u - 1.0 * s, v + 0.2 * s },
		{ u - 0.85 * s, v + 0.72 * s },
		{ u - 0.4 * s, v + 0.84 * s },
		{ u, v + 0.48 * s },
		{ u + 0.4 * s, v + 0.84 * s },
		{ u + 0.85 * s, v + 0.72 * s },
		{ u + 1.0 * s, v + 0.2 * s },
		{ u + 0.62 * s, v - 0.35 * s },
	}, true, 3)
end
local function soft(points: { Any }, steps: number?): { number }
	return Brush.smooth(points, true, steps or 4)
end
local function hash(i: number, n: number): number
	local x = sin(i * 41.3 + n * 67.1) * 8731.7
	return x - floor(x)
end
local function make(kit: Any, key: string, fn: (Any, Any, Any) -> ()): Any
	return Toon.thing(kit, "cheese." .. key, function(w)
		local card = Toon.card(w)
		fn(card, w, w.Colour.mix)
		return card.shape
	end, CARD)
end
local function rim(card: Any, path: { number }, colour: number, wide: number?)
	card:Rim(path, wide or 0.09, K.ink)
	card:Fill(path, colour)
end
-- An arc as a line: from angle a to b (degrees, 0 = right, 90 = up).
local function arc(
	card: Any,
	u: number,
	v: number,
	r: number,
	a: number,
	b: number,
	wide: number,
	colour: number
)
	local points = {}
	for i = 0, 6 do
		local q = rad(a + (b - a) * i / 6)
		points[i + 1] = { u + r * cos(q), v + r * sin(q) }
	end
	card:Line(points, { wide * 0.2, wide, wide * 0.2 }, colour, 2)
end

-- ─── A mouse of the usual size ───────────────────────────────────────────────────────

function Cheese.mate(kit: Any, mood: string, step: number): Any
	return make(kit, "mate" .. mood .. step, function(card, w)
		-- Pack, legs, body, arms.
		rim(card, Pals.box(-0.52, 0.3, 0.52, 0.95, 0.14), K.suitdeep, 0.08)
		for side = -1, 1, 2 do
			local lift = if step > 0 and (side < 0) == (step == 1) then 0.13 else 0
			local out = if step == 0 then 0.1 else 0
			card:Line({ { side * 0.18, 0.4 }, { side * (0.2 + out), 0.12 + lift } }, 0.3, K.ink, 1)
			card:Line({ { side * 0.18, 0.4 }, { side * (0.2 + out), 0.14 + lift } }, 0.18, K.suit, 1)
			card:Fill(oval(side * (0.24 + out), 0.09 + lift, 0.2, 0.13), K.ink)
			card:Fill(oval(side * (0.24 + out), 0.1 + lift, 0.14, 0.08), K.orange)
		end
		for side = -1, 1, 2 do
			local up = if step == 0 then 0.95 else 0.5
			card:Line({ { side * 0.28, 0.72 }, { side * 0.6, up } }, 0.26, K.ink, 1)
			card:Line({ { side * 0.28, 0.72 }, { side * 0.6, up } }, 0.14, K.suit, 1)
			card:Fill(oval(side * 0.62, up, 0.15, 0.14), K.ink)
			card:Fill(oval(side * 0.62, up, 0.1, 0.09), K.orange)
		end
		rim(card, Pals.box(-0.36, 0.3, 0.36, 0.9, 0.2), K.suit, 0.08)
		card:Fill(Pals.box(-0.2, 0.42, 0.2, 0.66, 0.05), K.suitdeep)
		card:Fill(oval(-0.1, 0.55, 0.05, 0.05), K.orange)
		card:Fill(oval(0.08, 0.55, 0.05, 0.05), K.cheese)
		-- The glass and who is in it.
		card:Fill(oval(0, 1.34, 0.76, 0.7), K.ink)
		card:Fill(oval(0, 1.34, 0.69, 0.63), 0xC8F0FF)
		card:Fill(oval(0.02, 1.32, 0.62, 0.56), 0x8CC8F8)
		Pals.head(
			card,
			w,
			{ kind = "mouse", x = 0, y = 1.25, size = 0.44, mood = mood, coat = K.furlight, ink = K.ink }
		)
		arc(card, 0, 1.34, 0.56, 110, 165, 0.09, K.white)
		card:Fill(oval(0.42, 1.02, 0.05, 0.04), K.white)
	end)
end

-- ─── The other one ───────────────────────────────────────────────────────────────────

function Cheese.giant(kit: Any, mood: string): Any
	return make(kit, "giant" .. mood, function(card, _w, mix)
		-- Shoulders of a suit.
		local suit = soft({
			{ -2.3, -2.7 },
			{ -2.2, -1.7 },
			{ -1.5, -1.15 },
			{ 0, -1.0 },
			{ 1.5, -1.15 },
			{ 2.2, -1.7 },
			{ 2.3, -2.7 },
		}, 4)
		rim(card, suit, K.suit, 0.1)
		for side = -1, 1, 2 do
			card:Fill(
				soft({
					{ side * 1.75, -1.32 },
					{ side * 2.12, -1.7 },
					{ side * 2.2, -2.6 },
					{ side * 1.85, -2.6 },
					{ side * 1.75, -1.9 },
				}, 4),
				K.orange
			)
		end
		rim(card, Pals.box(-0.75, -2.35, 0.75, -1.75, 0.14), K.suitdeep, 0.07)
		for i, tone in { K.orange, K.cheese, 0x5CE0A0 } do
			card:Fill(oval(-0.72 + 0.36 * i, -2.05, 0.11, 0.11), K.ink)
			card:Fill(oval(-0.72 + 0.36 * i, -2.05, 0.08, 0.08), tone)
		end
		-- The inside of the glass, a little lighter than space.
		card:Fill(oval(0, 0.32, 2.16, 2.0), K.ink)
		card:Fill(oval(0, 0.32, 2.07, 1.91), 0x8FD4F4)
		card:Fill(oval(0, 0.32, 2.0, 1.84), 0x4B3E92)
		card:Fill(oval(0, 0.1, 1.86, 1.62), 0x5A4CA6)
		-- Ears.
		for side = -1, 1, 2 do
			local u, v = side * 1.02, 1.0
			card:Fill(oval(u, v, 0.8, 0.78), K.ink)
			card:Fill(oval(u, v, 0.72, 0.7), K.furdeep)
			card:Fill(oval(u - side * 0.02, v + 0.03, 0.68, 0.66), K.fur)
			card:Fill(oval(u, v - 0.03, 0.5, 0.5), 0xE8799F)
			card:Fill(oval(u - side * 0.02, v + 0.02, 0.45, 0.45), K.pink)
		end
		-- Head.
		local head = soft({
			{ -1.12, -0.12 },
			{ -1.02, 0.5 },
			{ -0.55, 0.92 },
			{ 0, 1.0 },
			{ 0.55, 0.92 },
			{ 1.02, 0.5 },
			{ 1.12, -0.12 },
			{ 0.85, -0.62 },
			{ 0.35, -0.9 },
			{ 0, -0.94 },
			{ -0.35, -0.9 },
			{ -0.85, -0.62 },
		}, 5)
		rim(card, head, K.fur, 0.09)
		card:Fill(oval(0, 0.62, 0.62, 0.26), mix(K.fur, K.white, 0.4))
		card:Fill(oval(0, -0.48, 0.66, 0.42), K.furlight)
		card:Fill(oval(0.02, -0.44, 0.58, 0.34), K.white)
		-- A curl, because it is a baby after all.
		card:Line(
			{ { -0.02, 0.96 }, { 0.12, 1.2 }, { 0.3, 1.16 }, { 0.26, 1.04 } },
			{ 0.1, 0.12, 0.06 },
			K.ink,
			5
		)
		for side = -1, 1, 2 do
			card:Fill(oval(side * 0.78, -0.3, 0.22, 0.13), K.pink)
			for i = -1, 1 do
				card:Line(
					{ { side * 0.6, -0.42 + i * 0.08 }, { side * 1.28, -0.4 + i * 0.2 } },
					{ 0.05, 0.02 },
					K.ink,
					2
				)
			end
		end
		-- Nose.
		card:Fill(oval(0, -0.2, 0.2, 0.14), K.ink)
		card:Fill(oval(0, -0.19, 0.15, 0.1), 0xFF6F9C)
		card:Fill(oval(-0.05, -0.15, 0.05, 0.03), K.white)
		-- Eyes.
		for side = -1, 1, 2 do
			local u, v = side * 0.5, 0.12
			if mood == "full" then
				card:Line({ { u - 0.2, v }, { u, v - 0.13 }, { u + 0.2, v } }, { 0.05, 0.09, 0.05 }, K.ink, 5)
			elseif mood == "love" then
				local shape = heart(u, v, 0.34)
				card:Rim(shape, 0.07, K.ink)
				card:Fill(shape, 0xFF4F7E)
				card:Fill(oval(u - 0.12, v + 0.12, 0.06, 0.05), K.white)
			else
				local wide = if mood == "beg" then 1.18 elseif mood == "oh" then 0.9 else 1
				local low = if mood == "look" then -0.05 else 0
				card:Fill(oval(u, v, 0.25 * wide, 0.32 * wide), K.ink)
				card:Fill(oval(u, v - 0.1 * wide, 0.19 * wide, 0.18 * wide), 0x5B3FA8)
				card:Fill(oval(u, v - 0.17 * wide, 0.13 * wide, 0.09 * wide), 0x9C7CF0)
				card:Fill(oval(u - 0.08, v + 0.12 + low, 0.09 * wide, 0.1 * wide), K.white)
				card:Fill(oval(u + 0.09, v - 0.1, 0.045 * wide, 0.05 * wide), K.white)
				if mood == "beg" then
					-- About to cry, or about to eat.
					card:Fill(oval(u, v - 0.29, 0.16, 0.05), K.glass)
					card:Line(
						{ { u - 0.24, v + 0.5 + side * 0.09 }, { u + 0.24, v + 0.5 - side * 0.09 } },
						0.07,
						K.ink,
						1
					)
				end
			end
		end
		-- Mouth.
		if mood == "open" or mood == "love" then
			local mouth = soft({
				{ -0.34, -0.46 },
				{ 0, -0.5 },
				{ 0.34, -0.46 },
				{ 0.28, -0.78 },
				{ 0, -0.88 },
				{ -0.28, -0.78 },
			}, 4)
			card:Fill(Toon.grow(mouth, 0.05), K.ink)
			card:Fill(mouth, 0x8A2848)
			card:Fill(oval(0, -0.77, 0.18, 0.09), 0xFF7A94)
			card:Fill(Pals.box(-0.13, -0.64, -0.01, -0.46, 0.03), K.white)
			card:Fill(Pals.box(0.01, -0.64, 0.13, -0.46, 0.03), K.white)
		elseif mood == "oh" then
			card:Fill(oval(0, -0.6, 0.12, 0.13), K.ink)
		elseif mood == "beg" then
			card:Line({ { -0.2, -0.62 }, { -0.07, -0.54 }, { 0.07, -0.62 }, { 0.2, -0.54 } }, 0.06, K.ink, 4)
		else
			card:Line(
				{ { -0.22, -0.46 }, { -0.1, -0.56 }, { 0, -0.46 }, { 0.1, -0.56 }, { 0.22, -0.46 } },
				0.06,
				K.ink,
				4
			)
			if mood == "full" then
				-- Somebody has eaten.
				for i, p in { { 0.4, -0.5 }, { -0.42, -0.6 }, { 0.3, -0.68 }, { -0.5, -0.42 } } do
					card:Fill(oval(p[1], p[2], 0.05 + 0.01 * i, 0.04), K.deep)
				end
			end
		end
		-- What shines on the glass.
		arc(card, 0, 0.32, 1.78, 108, 160, 0.2, K.white)
		arc(card, 0, 0.32, 1.78, 97, 103, 0.18, K.white)
		arc(card, 0, 0.32, 1.8, -52, -22, 0.12, K.glass)
		-- The collar.
		local collar = Pals.box(-1.15, -1.62, 1.15, -1.3, 0.16)
		rim(card, collar, K.orange, 0.08)
		card:Fill(Pals.box(-1.05, -1.44, 1.05, -1.37, 0.03), 0xFFC49A)
	end)
end

function Cheese.mitts(kit: Any): Any
	return make(kit, "mitts", function(card)
		for side = -1, 1, 2 do
			for i = 1, 4 do
				local u = side * 2.3 + (i - 2.5) * 0.46
				local path = Pals.box(u - 0.27, -0.75 + 0.1 * (i % 2), u + 0.27, 0.42, 0.26)
				rim(card, path, K.orange, 0.09)
				card:Fill(oval(u - 0.08, 0.16, 0.07, 0.12), 0xFFB48A)
			end
		end
	end)
end

-- ─── The moon ────────────────────────────────────────────────────────────────────────

local function crater(card: Any, u: number, v: number, r: number, flat: number)
	card:Fill(oval(u, v, r, r * flat), K.deep)
	card:Fill(oval(u, v - r * flat * 0.12, r * 0.9, r * flat * 0.84), K.dark)
	card:Fill(oval(u, v - r * flat * 0.3, r * 0.76, r * flat * 0.6), 0x9A4C20)
	card:Fill(oval(u, v + r * flat * 1.12, r * 0.9, r * flat * 0.16), K.light)
end

function Cheese.hill(kit: Any): Any
	return make(kit, "hill", function(card)
		local line, low = {}, {}
		for i = 0, 20 do
			local u = -30 + 3 * i
			local v = -(u * u) * 0.0055 + 0.14 * sin(i * 2.3)
			table.insert(line, { u, v })
			table.insert(low, 1, { u, -7 })
		end
		local all = table.clone(line)
		for _, p in low do
			table.insert(all, p)
		end
		local path = {}
		for _, p in all do
			table.insert(path, p[1])
			table.insert(path, p[2])
		end
		card:Fill(path, K.cheese)
		card:Line(line, 0.3, K.light, 2)
		for i, p in
			{
				{ -9, -1.4, 1.6 },
				{ -3.4, -1.0, 0.8 },
				{ 4.6, -1.2, 1.2 },
				{ 11, -1.9, 1.7 },
				{ -15, -2.4, 1.3 },
				{ 16.5, -2.9, 1.2 },
				{ 8, -0.9, 0.5 },
			}
		do
			crater(card, p[1], p[2], p[3], 0.36 + 0.02 * (i % 3))
		end
	end)
end

function Cheese.hole(kit: Any): Any
	return make(kit, "hole", function(card)
		crater(card, 0, 0, 1, 0.92)
	end)
end

function Cheese.flag(kit: Any): Any
	return make(kit, "flag", function(card, w)
		card:Line({ { 0, 0 }, { 0, 4.6 } }, 0.24, K.ink, 1)
		card:Line({ { 0, 0.04 }, { 0, 4.56 } }, 0.12, 0xE8E4F4, 1)
		card:Fill(oval(0, 4.66, 0.18, 0.18), K.ink)
		card:Fill(oval(0, 4.66, 0.12, 0.12), K.gold)
		local cloth = soft({
			{ 0.08, 4.4 },
			{ 0.8, 4.52 },
			{ 1.7, 4.3 },
			{ 2.6, 4.46 },
			{ 2.52, 3.6 },
			{ 2.6, 2.8 },
			{ 1.7, 2.62 },
			{ 0.8, 2.84 },
			{ 0.08, 2.7 },
		}, 4)
		rim(card, cloth, K.orange, 0.1)
		card:Fill(
			soft({
				{ 0.08, 4.3 },
				{ 0.8, 4.42 },
				{ 1.7, 4.2 },
				{ 2.5, 4.36 },
				{ 2.5, 4.08 },
				{ 1.7, 3.94 },
				{ 0.8, 4.14 },
				{ 0.08, 4.02 },
			}, 4),
			0xFFA25E
		)
		-- A piece of cheese that smiles.
		local wedge = { 0.62, 3.1, 1.98, 3.02, 2.0, 3.5, 0.72, 4.0, 0.5, 3.62 }
		card:Rim(wedge, 0.09, K.ink)
		card:Fill(wedge, K.cheese)
		card:Fill({ 0.5, 3.62, 2.0, 3.5, 0.72, 4.0 }, K.light)
		card:Fill(oval(0.86, 3.2, 0.09, 0.07), K.deep)
		card:Fill(oval(1.8, 3.34, 0.08, 0.07), K.deep)
		Pals.face(card, w, { x = 1.3, y = 3.34, size = 0.42, mood = "smile", ink = K.ink })
	end)
end

function Cheese.piece(kit: Any, bites: number): Any
	return make(kit, "piece" .. bites, function(card)
		local path = { -0.78, -0.42, 0.72, -0.5, 0.8, 0.02, -0.5, 0.56, -0.86, 0.1 }
		card:Rim(path, 0.09, K.ink)
		card:Fill(path, K.cheese)
		card:Fill({ -0.86, 0.1, 0.8, 0.02, -0.5, 0.56 }, K.light)
		card:Fill(oval(-0.46, -0.2, 0.13, 0.11), K.deep)
		card:Fill(oval(0.02, -0.3, 0.09, 0.08), K.deep)
		card:Fill(oval(0.42, -0.14, 0.12, 0.1), K.deep)
		card:Fill(oval(-0.36, 0.3, 0.1, 0.06), K.deep)
	end)
end

function Cheese.rest(kit: Any): Any
	return make(kit, "rest", function(card)
		-- A crescent on its back, and one sees with what it was made.
		local points = {}
		for i = 0, 14 do
			local a = rad(170 + 200 * i / 14)
			table.insert(points, { 6.2 * cos(a), 0.9 + 5.4 * sin(a) })
		end
		for i = 0, 10 do
			local a = rad(-2 - 176 * i / 10)
			local r = if i % 2 == 0 then 5.5 else 4.7
			table.insert(points, { r * cos(a), 2.5 + r * 0.5 * sin(a) })
		end
		local path = soft(points, 4)
		rim(card, path, K.cheese, 0.16)
		for i, p in
			{
				{ -4.4, -1.4, 0.6 },
				{ -2.4, -2.9, 0.95 },
				{ 0.4, -2.2, 0.55 },
				{ 2.4, -3.0, 0.85 },
				{ 4.5, -1.6, 0.7 },
				{ 0.2, -3.7, 0.5 },
			}
		do
			crater(card, p[1], p[2], p[3], 0.7 + 0.05 * (i % 2))
		end
		local shine = {}
		for i = 0, 8 do
			local a = rad(196 + 60 * i / 8)
			shine[i + 1] = { 5.8 * cos(a), 0.9 + 5.0 * sin(a) }
		end
		card:Line(shine, { 0.06, 0.3, 0.06 }, K.light, 3)
	end)
end

function Cheese.planet(kit: Any, kind: number): Any
	return make(kit, "planet" .. kind, function(card, w)
		if kind == 1 then
			-- Gouda in its red coat.
			rim(card, oval(0, 0, 1, 0.97), 0xD8344A, 0.08)
			card:Fill(oval(-0.08, 0.08, 0.84, 0.8), 0xF25266)
			local cut = { 0, 0, 0.99, 0.16, 0.86, 0.5, 0.62, 0.76, 0.32, 0.92 }
			card:Fill(Toon.grow(cut, 0.05), K.ink)
			card:Fill(cut, K.cheese)
			card:Fill(oval(0.5, 0.34, 0.09, 0.08), K.deep)
			card:Fill(oval(0.42, 0.62, 0.07, 0.06), K.deep)
			card:Fill(oval(0.7, 0.24, 0.05, 0.05), K.deep)
			arc(card, 0, 0, 0.78, 120, 170, 0.1, 0xFFB0BC)
			Pals.face(card, w, { x = -0.24, y = -0.26, size = 0.52, mood = "happy", ink = K.ink })
		elseif kind == 2 then
			-- Blue cheese, with a ring of crackers.
			card:Line({ { -1.75, 0.36 }, { -0.8, 0.5 }, { 0.9, 0.16 }, { 1.7, -0.3 } }, 0.2, K.ink, 5)
			rim(card, oval(0, 0, 1, 0.97), 0xE8F0E4, 0.08)
			for i = 1, 15 do
				local a, r = i * 2.4, 0.2 + 0.62 * hash(i, 4)
				card:Fill(
					oval(r * cos(a), r * sin(a), 0.07 + 0.09 * hash(i, 1), 0.05 + 0.05 * hash(i, 2), a),
					if i % 3 == 0 then 0x3E7FC8 else 0x79B4E0
				)
			end
			local ring = {
				{ -1.72, 0.38 },
				{ -1.5, -0.02 },
				{ -0.4, -0.38 },
				{ 0.8, -0.5 },
				{ 1.6, -0.42 },
				{ 1.72, -0.26 },
			}
			card:Line(ring, 0.36, K.ink, 5)
			card:Line(ring, 0.22, K.gold, 5)
			card:Line(ring, 0.07, 0xFFF0B8, 5)
			Pals.face(card, w, { x = 0, y = 0.26, size = 0.5, mood = "sleep", ink = K.ink })
		else
			-- Camembert. Somebody has been here.
			local function pie(r: number, u: number, v: number): { number }
				local path = { u, v }
				for i = 0, 26 do
					local a = rad(74 + 306 * i / 26)
					table.insert(path, u + r * cos(a))
					table.insert(path, v + r * 0.97 * sin(a))
				end
				return path
			end
			card:Rim(pie(1, 0, 0), 0.08, K.ink)
			card:Fill(pie(1, 0, 0), 0xF2DFC0)
			card:Fill(pie(0.88, -0.03, 0.02), 0xFFF9EC)
			card:Line({ { 0.98, 0.02 }, { 0, 0 }, { 0.27, 0.92 } }, 0.14, 0xFFE58A, 1)
			Pals.face(card, w, { x = -0.2, y = -0.12, size = 0.52, mood = "oh", ink = K.ink })
		end
	end)
end

function Cheese.earth(kit: Any): Any
	return make(kit, "earth", function(card)
		card:Fill(oval(0, 0, 1.12, 1.12), 0x3A6CD8)
		card:Fill(oval(0, 0, 1, 1), 0x2E8CF0)
		card:Fill(oval(-0.08, 0.08, 0.88, 0.88), 0x4FB0FF)
		card:Fill(
			soft({
				{ -0.7, 0.3 },
				{ -0.35, 0.62 },
				{ 0.05, 0.5 },
				{ -0.05, 0.2 },
				{ -0.3, 0.05 },
				{ -0.35, -0.3 },
				{ -0.62, -0.1 },
			}, 4),
			0x6FD86A
		)
		card:Fill(
			soft({ { 0.2, 0.1 }, { 0.6, 0.25 }, { 0.7, -0.15 }, { 0.42, -0.55 }, { 0.22, -0.3 } }, 4),
			0x6FD86A
		)
		card:Fill(oval(0.1, 0.72, 0.42, 0.09), K.white)
		card:Fill(oval(-0.2, -0.45, 0.4, 0.09), K.white)
		card:Fill(oval(0.35, -0.02, 0.32, 0.07), K.white)
	end)
end

-- It turns, so it is a thing of its own: one unit from its middle to the ends of its arms.
function Cheese.galaxy(kit: Any): Any
	return make(kit, "galaxy", function(card, _w, mix)
		local ARMS = 4
		for n, own in
			{
				{ 0.17, 0x7A3CC8, 0 },
				{ 0.115, 0xB058E0, 0.05 },
				{ 0.065, 0xF08AE0, 0.1 },
				{ 0.026, 0xFFE8F8, 0.16 },
			}
		do
			for arm = 0, ARMS - 1 do
				local out, inner = {}, {}
				local last = 22 - 2 * n
				for i = 0, last do
					local s = i / last
					local r = 0.1 + (0.9 - own[3]) * s
					local a = arm * 2 * pi / ARMS + 3.3 * s ^ 0.8 + own[3] * 0.5
					local wide = own[1] * sin(pi * (0.12 + 0.88 * s)) * (0.7 + 0.5 * s)
					local u, v = r * cos(a), r * sin(a)
					local nu, nv = cos(a + 0.55), sin(a + 0.55)
					table.insert(out, { u + nu * wide, v + nv * wide })
					table.insert(inner, 1, { u - nu * wide, v - nv * wide })
				end
				for _, p in inner do
					table.insert(out, p)
				end
				card:Fill(Brush.smooth(out, true, 1), own[2])
			end
		end
		for i, tone in { 0xB058E0, 0xFF8AC8, 0xFFC27A, 0xFFF0B8, K.white } do
			card:Fill(oval(0, 0, 0.36 - 0.062 * i, 0.36 - 0.062 * i), tone)
		end
		for i = 1, 46 do
			local a, r = hash(i, 5) * 2 * pi, 0.25 + 0.75 * hash(i, 6)
			local s = 0.006 + 0.012 * hash(i, 7)
			card:Fill(oval(r * cos(a), r * sin(a), s, s), mix(K.white, 0xFFC8F0, hash(i, 8)))
		end
	end)
end

-- ─── Machines ────────────────────────────────────────────────────────────────────────

function Cheese.wing(kit: Any, side: number): Any
	return make(kit, "wing" .. side, function(card)
		for i = 3, 1, -1 do
			-- Three sails, the longest above.
			local a = 0.05 + 0.42 * (i - 1)
			local long = ({ 3.6, 4.6, 5.4 })[i]
			local ux, uy = side * cos(a), sin(a)
			local nx, ny = -side * sin(a), cos(a)
			local function at(along: number, over: number): (number, number)
				return ux * along + nx * over, uy * along + ny * over
			end
			local function quad(a0: number, a1: number, h0: number, h1: number): { number }
				local x0, y0 = at(a0, -h0)
				local x1, y1 = at(a1, -h1)
				local x2, y2 = at(a1, h1)
				local x3, y3 = at(a0, h0)
				return { x0, y0, x1, y1, x2, y2, x3, y3 }
			end
			card:Fill(quad(0, 1.2, 0.17, 0.17), K.ink)
			card:Fill(quad(0, 1.2, 0.09, 0.09), 0xE8E4F4)
			card:Fill(quad(0.95, long + 0.09, 0.56, 0.92), K.ink)
			card:Fill(quad(1.04, long, 0.47, 0.83), K.gold)
			local cells = i + 2
			for c = 0, cells - 1 do
				local a0 = 1.12 + (long - 1.2) * c / cells
				local a1 = 1.12 + (long - 1.2) * (c + 1) / cells - 0.08
				local h0 = 0.4 + 0.33 * (a0 - 1.04) / (long - 1.04)
				local h1 = 0.4 + 0.33 * (a1 - 1.04) / (long - 1.04)
				card:Fill(quad(a0, a1, h0, h1), K.cell)
				-- Light on each cell, and the wires.
				local x0, y0 = at(a0, h0)
				local x1, y1 = at(a0 + (a1 - a0) * 0.65, h0 + (h1 - h0) * 0.6)
				local x2, y2 = at(a0, -h0 * 0.3)
				card:Fill({ x0, y0, x2, y2, x1, y1 }, K.celllight)
				local x3, y3 = at(a0, 0)
				local x4, y4 = at(a1, 0)
				card:Line({ { x3, y3 }, { x4, y4 } }, 0.045, 0xA8D4FF, 1)
			end
		end
	end)
end

function Cheese.capsule(kit: Any, mood: string): Any
	return make(kit, "capsule" .. mood, function(card, w)
		for side = -1, 1, 2 do
			card:Line({ { side * 0.9, 0.8 }, { side * 1.6, 0.12 } }, 0.28, K.ink, 1)
			card:Line({ { side * 0.9, 0.8 }, { side * 1.6, 0.14 } }, 0.14, 0xE8E4F4, 1)
			card:Fill(oval(side * 1.62, 0.12, 0.34, 0.14), K.ink)
			card:Fill(oval(side * 1.62, 0.14, 0.26, 0.08), K.orange)
			-- Ears.
			card:Fill({ side * 0.3, 2.9, side * 1.05, 2.5, side * 1.05, 3.62 }, K.ink)
			card:Fill({ side * 0.45, 2.88, side * 0.96, 2.6, side * 0.97, 3.42 }, K.suit)
			card:Fill({ side * 0.6, 2.84, side * 0.88, 2.7, side * 0.89, 3.16 }, K.pink)
		end
		local path = soft({
			{ -1.55, 0.5 },
			{ 0, 0.36 },
			{ 1.55, 0.5 },
			{ 1.5, 1.3 },
			{ 1.1, 2.6 },
			{ 0.6, 3.08 },
			{ 0, 3.18 },
			{ -0.6, 3.08 },
			{ -1.1, 2.6 },
			{ -1.5, 1.3 },
		}, 4)
		rim(card, path, K.suit, 0.12)
		card:Fill(
			soft({
				{ 1.42, 0.56 },
				{ 1.38, 1.3 },
				{ 1.0, 2.5 },
				{ 0.55, 2.96 },
				{ 0.75, 2.4 },
				{ 1.0, 1.3 },
				{ 0.95, 0.52 },
			}, 4),
			K.suitdeep
		)
		card:Fill(Pals.box(-1.5, 0.52, 1.5, 0.92, 0.1), K.orange)
		-- It was warm on the way.
		for i = -3, 3 do
			card:Fill(
				{ i * 0.42 - 0.18, 0.4, i * 0.42 + 0.18, 0.4, i * 0.42, 0.72 + 0.1 * (i % 2) },
				0x5A3A4A
			)
		end
		card:Fill(oval(0, 1.75, 0.86, 0.8), K.ink)
		card:Fill(oval(0, 1.75, 0.77, 0.71), K.gold)
		card:Fill(oval(0, 1.75, 0.66, 0.6), 0x4A3A86)
		Pals.face(card, w, { x = 0, y = 1.78, size = 0.56, mood = mood, ink = K.glass, cheek = 0xFF8FC0 })
		arc(card, 0, 1.75, 0.52, 110, 165, 0.08, K.white)
	end)
end

function Cheese.chute(kit: Any): Any
	return make(kit, "chute", function(card)
		for i = -2, 2 do
			card:Line({ { 0, 0 }, { i * 1.5, 2.95 - 0.12 * i * i } }, 0.08, K.ink, 1)
		end
		local top = {}
		for i = 0, 12 do
			local a = pi * i / 12
			table.insert(top, { 3.2 * cos(a), 2.7 + 2.3 * sin(a) })
		end
		for i = 0, 7 do
			table.insert(top, { -3.2 + 0.4 + 0.8 * i, 2.62 + (if i % 2 == 0 then 0.3 else 0.02) })
		end
		local path = soft(top, 3)
		rim(card, path, K.cheese, 0.13)
		for side = -1, 1, 2 do
			card:Fill(
				soft({
					{ side * 0.6, 2.95 },
					{ side * 1.5, 2.95 },
					{ side * 1.45, 3.9 },
					{ side * 0.5, 4.9 },
					{ side * 0.75, 3.9 },
				}, 4),
				K.orange
			)
			card:Fill(
				soft({
					{ side * 2.4, 2.85 },
					{ side * 3.1, 2.8 },
					{ side * 2.75, 3.7 },
					{ side * 1.6, 4.55 },
					{ side * 2.3, 3.7 },
				}, 4),
				K.orange
			)
		end
		card:Line({ { -2.4, 3.9 }, { -1.8, 4.45 }, { -1.0, 4.75 } }, { 0.05, 0.2, 0.05 }, K.light, 4)
	end)
end

function Cheese.lump(kit: Any, step: number): Any
	return make(kit, "lump" .. step, function(card)
		local s = if step == 1 then 1 else -1
		-- Two ears under a cloth.
		local path = soft({
			{ -2.1, 0.24 },
			{ -1.9, 0.9 },
			{ -1.45, 2.0 },
			{ -1.36, 2.75 },
			{ -1.12, 3.72 },
			{ -0.6, 3.24 },
			{ 0, 3.18 },
			{ 0.6, 3.24 },
			{ 1.12, 3.72 },
			{ 1.36, 2.75 },
			{ 1.45, 2.0 },
			{ 1.9, 0.9 },
			{ 2.1, 0.24 },
			{ 1.4, 0.44 + 0.12 * s },
			{ 0.7, 0.26 },
			{ 0, 0.44 - 0.12 * s },
			{ -0.7, 0.26 },
			{ -1.4, 0.44 + 0.12 * s },
		}, 4)
		-- Its feet look out.
		for side = -1, 1, 2 do
			local lift = if (side < 0) == (step == 1) then 0.14 else 0
			card:Fill(oval(side * 0.6, 0.12 + lift, 0.36, 0.2), K.ink)
			card:Fill(oval(side * 0.6, 0.13 + lift, 0.27, 0.12), K.orange)
		end
		rim(card, path, K.cheese, 0.12)
		for side = -1, 1, 2 do
			card:Fill(
				soft({
					{ side * 0.45, 0.35 },
					{ side * 1.0, 0.3 },
					{ side * 0.85, 2.0 },
					{ side * 0.35, 3.0 },
					{ side * 0.45, 1.8 },
				}, 4),
				K.orange
			)
			card:Fill(
				soft({
					{ side * 1.6, 0.4 },
					{ side * 1.98, 0.3 },
					{ side * 1.7, 1.2 },
					{ side * 1.1, 2.8 },
					{ side * 1.25, 1.8 },
				}, 4),
				K.orange
			)
		end
		card:Line({ { -1.3, 1.8 }, { -1.0, 2.6 }, { -0.85, 3.2 } }, { 0.04, 0.16, 0.04 }, K.light, 4)
		-- Folds.
		card:Line({ { 0, 2.6 }, { 0.1, 1.6 }, { -0.05, 0.6 } }, { 0.03, 0.1, 0.03 }, K.deep, 4)
		card:Line({ { 1.1, 1.4 }, { 1.3, 0.7 } }, { 0.09, 0.02 }, K.dark, 2)
		card:Line({ { -1.2, 1.2 }, { -1.35, 0.6 } }, { 0.09, 0.02 }, K.dark, 2)
	end)
end

function Cheese.nose(kit: Any): Any
	return make(kit, "nose", function(card, _w, mix)
		card:Fill(oval(0, 0, 1.0, 0.94), K.ink)
		card:Fill(oval(0, 0, 0.95, 0.89), 0xFF6F9C)
		card:Fill(oval(-0.05, 0.06, 0.84, 0.76), 0xFF8AB0)
		card:Fill(oval(-0.1, 0.12, 0.68, 0.58), mix(K.pink, K.white, 0.12))
		card:Fill(oval(-0.36, 0.46, 0.2, 0.1, 0.5), K.white)
		card:Fill(oval(-0.12, 0.6, 0.06, 0.04, 0.3), K.white)
		card:Line({ { 0, -0.5 }, { 0.01, -0.7 }, { 0, -0.88 } }, { 0.03, 0.07, 0.05 }, 0xD84A7C, 3)
	end)
end

-- ─── Where it is ─────────────────────────────────────────────────────────────────────

function Cheese.room(kit: Any, kind: number): Any
	return Toon.thing(kit, "cheese.room" .. kind, function(w)
		local mix = w.Colour.mix
		local room = Room.new(w, { far = if kind == 1 then 24 else 44, sides = 40 })
		local low, mid, high = 0x3B2A86, 0x1E1656, 0x0E0A30
		if kind == 2 then
			low, mid, high = 0xC04AA8, 0x4A2A9C, 0x1A1250
		end
		local rows: { any } = { { -84, if kind == 1 then K.deep else low } }
		if kind ~= 1 then
			table.insert(rows, { -30, low })
		else
			table.insert(rows, { -1, K.deep })
			table.insert(rows, { 0, low })
		end
		for up = 6, 84, 6 do
			local s = up / 84
			table.insert(rows, { up, if s < 0.5 then mix(low, mid, s * 2) else mix(mid, high, s * 2 - 1) })
		end
		table.insert(rows, { 90, high })
		room:Wall(rows)
		if kind == 1 then
			room:Floor({ { 0, 0xFFE076 }, { 7, K.cheese }, { 15, 0xF8B838 }, { 24.2, K.deep } })
		end
		for i = 1, if kind == 2 then 90 else 120 do
			local u, v =
				94 + 172 * hash(i, 1),
				(if kind == 1 then 6 else -34) + (if kind == 1 then 72 else 112) * hash(i, 2)
			local s = (0.1 + 0.24 * hash(i, 3) ^ 3) * (if kind == 1 then 1 else 1.8)
			local tone = ({ 0xFFFFFF, 0xFFE8A8, 0xB8D8FF, 0xFFC8E8 })[i % 4 + 1]
			room:Draw(
				if i % 5 == 0 then Brush.star(0, 0, s * 2.2, 0.25, 4) else oval(0, 0, s * 0.7, s * 0.7),
				u,
				v,
				tone,
				0.8
			)
		end
		return room.shape
	end, Room.PLAIN)
end

return Cheese
