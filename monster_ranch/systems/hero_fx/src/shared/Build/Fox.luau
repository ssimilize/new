--!native
--[[
	Fox: masks, tricks and the road of the set Fox of the Lanterns (foxlantern).

		Fox.mask(kit, mood 1..5) -> thing     a painted fox mask, one stud wide, its middle at the origin: 1 calm, 2 smirk, 3 oh,
		                                      4 cross, 5 laughs. Fox.back(kit): the same from behind
		Fox.leaf(kit) -> thing                the leaf one needs for the trick, one stud long, its middle at the origin
		Fox.puff(kit, 1..3) -> thing          the cloud: full, with holes, in rags. 2 wide, its middle at the origin
		Fox.pot(kit) -> thing                 the tea kettle with fox ears, 2 wide, its foot at the origin
		Fox.potFace(kit, "calm" | "caught" | "blush") -> thing        lies on it.  Fox.potTail(kit): what it forgot to hide
		Fox.gate(kit, lit) -> thing           a red gate over the road: 8.6 between the posts, 9.6 high, its foot at the origin
		Fox.lamps(kit, lit) -> thing          a lantern on a post on each side of the road, 5.9 from the middle
		Fox.head(kit) -> thing                the head of the great fox, 2.6 wide, its middle at the origin
		Fox.face(kit, "shut" | "open" | "happy" | "wink") -> thing    lies on it
		Fox.body(kit) -> thing                how it lies: a white hill 7 wide with its paws, its foot at the origin
		Fox.tail(kit) -> thing                one tail, 3.4 long, its root at the origin, pointing up
		Fox.eyes(kit) -> thing                two eyes far away in the dark, 2 wide
		Fox.wisp(kit, turn 1 | -1) -> thing   a small fire that floats, one stud high, its foot at the origin
		Fox.flower(kit, kind 1..3, old) -> thing         a flower of fire, one stud to its edge; old = it falls to pieces
]]

local Toon = require(script.Parent.Toon)

type Any = any
local sin, cos, pi = math.sin, math.cos, math.pi
local Brush = Toon.Brush
local CARD = { line = 0, tones = false }

local Fox = {}

function Fox.colours(w: Any, c: Any): Any
	local mix = w.Colour.mix
	local ink = mix(c.second, 0x1C0A22, 0.65)
	return {
		ink = ink,
		night = mix(c.second, 0x120E34, 0.8),
		white = mix(c.main, 0xFFFFFF, 0.4),
		shade = mix(c.main, mix(c.second, 0x8A7CC8, 0.7), 0.24),
		red = c.accent,
		deep = mix(c.accent, c.second, 0.5),
		wine = c.second,
		gold = c.metal,
		light = c.glow,
		cream = mix(c.glow, 0xFFFFFF, 0.6),
	}
end

local function flip(path: { number }): { number }
	local out = table.clone(path)
	for i = 1, #out, 2 do
		out[i] = -out[i]
	end
	return out
end

local function sides(card: Any, path: { number }, rim: number, ink: number?, colour: number?)
	for _, one in { path, flip(path) } do
		if ink then
			card:Rim(one, rim, ink)
		end
		if colour then
			card:Fill(one, colour)
		end
	end
end

-- ─── The masks ───────────────────────────────────────────────────────────────────────

local MASK = Brush.smooth({
	{ -0.18, 0.42 },
	{ 0.18, 0.42 },
	{ 0.44, 0.3 },
	{ 0.52, 0.04 },
	{ 0.38, -0.26 },
	{ 0.15, -0.52 },
	{ -0.15, -0.52 },
	{ -0.38, -0.26 },
	{ -0.52, 0.04 },
	{ -0.44, 0.3 },
}, true, 4)
local EAR = { 0.47, 0.2, 0.47, 0.84, 0.3, 0.68, 0.1, 0.4 }

local function cords(card: Any, k: Any)
	for side = -1, 1, 2 do
		card:Line({ { side * 0.47, 0.06 }, { side * 0.62, -0.12 }, { side * 0.6, -0.42 } }, 0.075, k.ink)
		card:Line({ { side * 0.47, 0.06 }, { side * 0.62, -0.12 }, { side * 0.6, -0.42 } }, 0.04, k.red)
		local tassel = {
			side * 0.6 - 0.05,
			-0.42,
			side * 0.6 + 0.05,
			-0.42,
			side * 0.6 + 0.09,
			-0.72,
			side * 0.6 - 0.09,
			-0.72,
		}
		card:Rim(tassel, 0.025, k.ink)
		card:Fill(tassel, k.gold)
	end
end

function Fox.mask(kit: Any, mood: number): Any
	return Toon.thing(kit, "fox.mask" .. mood, function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		cords(card, k)
		sides(card, EAR, 0.045, k.ink, k.white)
		sides(card, { 0.41, 0.36, 0.42, 0.72, 0.32, 0.61, 0.22, 0.42 }, 0, nil, k.red)
		card:Rim(MASK, 0.045, k.ink)
		card:Fill(MASK, k.shade)
		card:Fill(Toon.grow(MASK, -0.035), k.white)
		-- The flame on the forehead, the strokes on the cheeks.
		card:Fill(
			Brush.smooth({ { 0, 0.4 }, { 0.075, 0.27 }, { 0, 0.18 }, { -0.075, 0.27 } }, true, 4),
			k.red
		)
		card:Fill(Brush.oval(0, 0.26, 0.028, 0.035), k.gold)
		for side = -1, 1, 2 do
			for i = 0, 1 do
				card:Line({
					{ side * (0.45 - i * 0.03), -0.06 - i * 0.1 },
					{ side * (0.27 - i * 0.02), -0.11 - i * 0.09 },
				}, { 0.045, 0.015 }, k.red)
			end
			local x = side * 0.23
			if mood == 1 then
				card:Line(
					{ { x - side * 0.12, 0.05 }, { x, -0.0 }, { x + side * 0.15, 0.1 } },
					{ 0.02, 0.06, 0.03 },
					k.ink
				)
			elseif mood == 2 or mood == 4 then
				local tilt = if mood == 4 then 0.07 else 0.0
				local lid = Brush.smooth({
					{ x - side * 0.13, -0.02 - tilt * 0.4 },
					{ x + side * 0.02, 0.09 },
					{ x + side * 0.18, 0.16 + tilt },
					{ x + side * 0.08, -0.02 },
				}, true, 4)
				card:Rim(lid, 0.03, k.red)
				card:Fill(lid, k.light)
				card:Fill(Brush.oval(x + side * 0.03, 0.045, 0.025, 0.06), k.ink)
				if mood == 4 then
					card:Line({ { x - side * 0.12, 0.1 }, { x + side * 0.12, 0.28 } }, { 0.05, 0.03 }, k.ink)
				end
			elseif mood == 3 then
				card:Fill(Brush.oval(x, 0.06, 0.115, 0.13), k.ink)
				card:Fill(Brush.oval(x, 0.06, 0.09, 0.105), 0xFFFFFF)
				card:Fill(Brush.oval(x, 0.05, 0.04, 0.05), k.ink)
			else
				card:Line({ { x - 0.12, 0.0 }, { x, 0.12 }, { x + 0.12, 0.0 } }, { 0.03, 0.06, 0.03 }, k.ink)
			end
		end
		card:Fill(Brush.smooth({ { -0.06, -0.2 }, { 0.06, -0.2 }, { 0, -0.27 } }, true, 3), k.ink)
		if mood == 1 then
			card:Line(
				{ { -0.12, -0.33 }, { -0.05, -0.36 }, { 0, -0.31 }, { 0.05, -0.36 }, { 0.12, -0.33 } },
				0.028,
				k.ink
			)
		elseif mood == 2 then
			card:Line({ { -0.12, -0.36 }, { 0.02, -0.37 }, { 0.17, -0.27 } }, { 0.02, 0.035, 0.03 }, k.ink)
			card:Fill({ 0.05, -0.35, 0.12, -0.31, 0.1, -0.41 }, k.ink)
		elseif mood == 3 then
			card:Fill(Brush.oval(0, -0.38, 0.045, 0.06), k.ink)
		elseif mood == 4 then
			local mouth = { -0.16, -0.31, 0.16, -0.31, 0.12, -0.42, -0.12, -0.42 }
			card:Rim(mouth, 0.02, k.ink)
			card:Fill(mouth, 0xFFFFFF)
			card:Line({
				{ -0.14, -0.365 },
				{ -0.08, -0.35 },
				{ -0.03, -0.38 },
				{ 0.03, -0.35 },
				{ 0.08, -0.38 },
				{ 0.14, -0.365 },
			}, 0.016, k.ink, 1)
		else
			local mouth = Brush.smooth(
				{ { -0.14, -0.31 }, { 0, -0.33 }, { 0.14, -0.31 }, { 0.07, -0.44 }, { -0.07, -0.44 } },
				true,
				4
			)
			card:Fill(mouth, k.wine)
			card:Fill(Brush.oval(0, -0.42, 0.05, 0.03), k.red)
		end
		return card.shape
	end, CARD)
end

function Fox.back(kit: Any): Any
	return Toon.thing(kit, "fox.back", function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		cords(card, k)
		sides(card, EAR, 0.045, k.ink, w.Colour.mix(k.gold, k.wine, 0.35))
		card:Rim(MASK, 0.045, k.ink)
		card:Fill(MASK, w.Colour.mix(k.gold, k.wine, 0.45))
		card:Fill(Toon.grow(MASK, -0.09), w.Colour.mix(k.gold, k.wine, 0.62))
		for side = -1, 1, 2 do
			card:Fill(Brush.oval(side * 0.2, 0.05, 0.08, 0.05, side * 20), k.ink)
		end
		card:Line({ { -0.5, 0.02 }, { 0, 0.14 }, { 0.5, 0.02 } }, 0.045, k.red)
		return card.shape
	end, CARD)
end

-- ─── The trick ───────────────────────────────────────────────────────────────────────

function Fox.leaf(kit: Any): Any
	return Toon.thing(kit, "fox.leaf", function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		local leaf = Brush.smooth({
			{ -0.42, -0.02 },
			{ -0.2, 0.24 },
			{ 0.12, 0.26 },
			{ 0.5, 0.02 },
			{ 0.12, -0.22 },
			{ -0.2, -0.22 },
		}, true, 5)
		local green = w.Colour.mix(0x5DBB3F, k.gold, 0.12)
		card:Line({ { -0.62, -0.08 }, { -0.4, 0 } }, 0.09, k.ink)
		card:Rim(leaf, 0.045, k.ink)
		card:Fill(leaf, green)
		card:Fill(
			Brush.smooth({ { -0.38, 0 }, { -0.18, 0.2 }, { 0.12, 0.22 }, { 0.44, 0.02 } }, true, 4),
			w.Colour.mix(green, 0xFFFFA0, 0.42)
		)
		card:Line({ { -0.42, 0 }, { 0.4, 0.02 } }, { 0.04, 0.015 }, k.ink)
		for i = 0, 2 do
			local x = -0.18 + i * 0.18
			card:Line({ { x, 0.005 }, { x + 0.1, 0.13 } }, { 0.025, 0.01 }, k.ink)
			card:Line({ { x, 0.005 }, { x + 0.1, -0.12 } }, { 0.025, 0.01 }, k.ink)
		end
		return card.shape
	end, CARD)
end

function Fox.puff(kit: Any, stage: number): Any
	return Toon.thing(kit, "fox.puff" .. stage, function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		local balls = {}
		local n = if stage == 1 then 9 elseif stage == 2 then 10 else 9
		for i = 0, n - 1 do
			local a = i / n * 2 * pi + stage
			local far = ({ 0.55, 0.82, 1.02 })[stage] + 0.06 * sin(i * 4.1)
			local r = ({ 0.4, 0.27, 0.14 })[stage] * (1 + 0.28 * sin(i * 2.7 + stage))
			table.insert(balls, { cos(a) * far, sin(a) * far * 0.86, r })
		end
		if stage == 1 then
			table.insert(balls, { 0, 0, 0.66 })
		elseif stage == 3 then
			-- Rags of cloud, no two alike: each of three balls.
			balls = {}
			for i, rag in
				{
					{ 0.2, 0.92, 0.2 },
					{ 1.35, 1.08, 0.13 },
					{ 2.3, 0.88, 0.24 },
					{ 3.35, 1.05, 0.15 },
					{ 4.3, 0.8, 0.12 },
					{ 5.35, 1.0, 0.21 },
				}
			do
				local x, y, r = cos(rag[1]) * rag[2], sin(rag[1]) * rag[2] * 0.86, rag[3]
				table.insert(balls, { x, y, r })
				table.insert(balls, { x - r * 1.05, y - r * 0.32, r * 0.66 })
				table.insert(balls, { x + r * 1.0, y - r * 0.25 + 0.02 * (i % 2), r * 0.58 })
			end
		end
		for _, b in balls do
			card.z = 0
			card:Fill(Brush.oval(b[1], b[2], b[3] + 0.055, b[3] + 0.055), k.ink)
		end
		for _, b in balls do
			card.z = -0.05
			card:Fill(Brush.oval(b[1], b[2], b[3], b[3]), k.shade)
		end
		for _, b in balls do
			card.z = -0.1
			card:Fill(Brush.oval(b[1] - b[3] * 0.1, b[2] + b[3] * 0.14, b[3] * 0.84, b[3] * 0.8), k.white)
		end
		if stage == 1 then
			for i = 0, 2 do
				local a = 0.7 + i * 2.1
				card.z = -0.14
				card:Line({
					{ cos(a) * 0.5 - 0.15, sin(a) * 0.45 },
					{ cos(a) * 0.5, sin(a) * 0.45 - 0.13 },
					{ cos(a) * 0.5 + 0.16, sin(a) * 0.45 - 0.02 },
				}, { 0.02, 0.05, 0.02 }, k.shade)
			end
		end
		return card.shape
	end, CARD)
end

function Fox.pot(kit: Any): Any
	return Toon.thing(kit, "fox.pot", function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		local iron, lit = mix(k.wine, k.ink, 0.25), mix(k.wine, k.red, 0.32)
		-- Handle, spout, ears; then the belly.
		local handle = { { -0.62, 1.2 }, { -0.66, 1.85 }, { 0, 2.1 }, { 0.66, 1.85 }, { 0.62, 1.2 } }
		card:Line(handle, 0.24, k.ink, 7)
		card:Line(handle, 0.14, k.gold, 7)
		local spout = Brush.smooth({
			{ 0.62, 0.62 },
			{ 1.02, 0.8 },
			{ 1.12, 1.2 },
			{ 1.34, 1.3 },
			{ 1.3, 1.02 },
			{ 1.24, 0.62 },
			{ 0.8, 0.3 },
		}, true, 4)
		card:Rim(spout, 0.06, k.ink)
		card:Fill(spout, iron)
		for side = -1, 1, 2 do
			local ear = { side * 0.72, 1.0, side * 0.68, 1.72, side * 0.18, 1.26 }
			card:Rim(ear, 0.06, k.ink)
			card:Fill(ear, k.white)
			card:Fill({ side * 0.62, 1.2, side * 0.61, 1.53, side * 0.36, 1.3 }, k.red)
		end
		local belly = Brush.smooth({
			{ -0.5, 0.06 },
			{ 0.5, 0.06 },
			{ 0.86, 0.34 },
			{ 0.92, 0.72 },
			{ 0.62, 1.16 },
			{ 0, 1.3 },
			{ -0.62, 1.16 },
			{ -0.92, 0.72 },
			{ -0.86, 0.34 },
		}, true, 5)
		card:Rim(belly, 0.06, k.ink)
		card:Fill(belly, iron)
		card:Fill(
			Brush.smooth({
				{ -0.4, 0.16 },
				{ 0.3, 0.16 },
				{ 0.68, 0.4 },
				{ 0.72, 0.74 },
				{ 0.42, 1.1 },
				{ -0.08, 1.2 },
				{ -0.6, 1.06 },
				{ -0.82, 0.7 },
				{ -0.76, 0.36 },
			}, true, 5),
			lit
		)
		card:Fill(Brush.oval(-0.55, 0.92, 0.07, 0.16, -28), mix(lit, 0xFFFFFF, 0.6))
		-- Lid with a golden knob.
		local lid = Brush.smooth(
			{ { -0.42, 1.2 }, { 0, 1.1 }, { 0.42, 1.2 }, { 0.3, 1.34 }, { 0, 1.4 }, { -0.3, 1.34 } },
			true,
			4
		)
		card:Rim(lid, 0.045, k.ink)
		card:Fill(lid, k.deep)
		card:Rim(Brush.oval(0, 1.46, 0.1, 0.1), 0.045, k.ink)
		card:Fill(Brush.oval(0, 1.46, 0.1, 0.1), k.gold)
		for side = -1, 1, 2 do
			local foot = Brush.oval(side * 0.42, 0.05, 0.16, 0.09)
			card:Rim(foot, 0.05, k.ink)
			card:Fill(foot, iron)
		end
		return card.shape
	end, CARD)
end

function Fox.potFace(kit: Any, mood: string): Any
	return Toon.thing(kit, "fox.potface" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		for side = -1, 1, 2 do
			local x = side * 0.3
			if mood == "calm" then
				card:Line(
					{ { x - 0.14, 0.72 }, { x, 0.66 }, { x + 0.14, 0.72 } },
					{ 0.03, 0.07, 0.03 },
					k.white
				)
			else
				-- It has been seen: large eyes that look away.
				card:Fill(Brush.oval(x, 0.72, 0.15, 0.17), k.white)
				local away = if mood == "blush" then 0.07 else 0
				card:Fill(Brush.oval(x + away, 0.71 + away * 0.6, 0.065, 0.08), k.ink)
			end
			if mood == "blush" then
				card:Fill(Brush.oval(side * 0.52, 0.5, 0.15, 0.09), mix(k.red, 0xFF8A9A, 0.5))
				for i = -1, 1 do
					card:Line(
						{ { side * 0.52 + i * 0.07 - 0.02, 0.46 }, { side * 0.52 + i * 0.07 + 0.02, 0.54 } },
						0.02,
						k.white
					)
				end
			end
		end
		if mood == "blush" then
			card:Line({ { -0.12, 0.42 }, { -0.04, 0.46 }, { 0.04, 0.41 }, { 0.12, 0.45 } }, 0.04, k.white)
			local drop =
				Brush.smooth({ { 0.68, 1.16 }, { 0.77, 0.98 }, { 0.68, 0.89 }, { 0.59, 0.98 } }, true, 4)
			card:Rim(drop, 0.03, k.ink)
			card:Fill(drop, 0x9FE4FF)
		elseif mood == "caught" then
			card:Fill(Brush.oval(0, 0.44, 0.05, 0.06), k.white)
		else
			card:Line(
				{ { -0.12, 0.5 }, { -0.05, 0.46 }, { 0, 0.51 }, { 0.05, 0.46 }, { 0.12, 0.5 } },
				0.035,
				k.white
			)
		end
		return card.shape
	end, CARD)
end

-- ─── The great fox ───────────────────────────────────────────────────────────────────

-- A tail as on her sheet: white, and its end is a red flame with a torn edge.
local TAIL = {
	{ 0.0, -0.1 },
	{ 0.32, 0.5 },
	{ 0.62, 1.3 },
	{ 0.6, 2.15 },
	{ 0.3, 2.85 },
	{ -0.08, 3.4 },
	{ -0.42, 2.8 },
	{ -0.62, 2.05 },
	{ -0.56, 1.2 },
	{ -0.26, 0.45 },
}

local function tail(card: Any, w: Any, k: Any)
	local path = Brush.smooth(TAIL, true, 5)
	card:Rim(path, 0.07, k.ink)
	card:Fill(path, k.shade)
	card:Fill(
		Brush.smooth({
			{ -0.05, 0.1 },
			{ 0.16, 0.7 },
			{ 0.4, 1.4 },
			{ 0.38, 2.15 },
			{ 0.14, 2.8 },
			{ -0.08, 3.3 },
			{ -0.4, 2.75 },
			{ -0.58, 2.05 },
			{ -0.52, 1.25 },
			{ -0.24, 0.5 },
		}, true, 5),
		k.white
	)
	local tip = {
		-0.08,
		3.4,
		0.14,
		3.13,
		0.3,
		2.85,
		0.47,
		2.52,
		0.6,
		2.12,
		0.44,
		2.24,
		0.34,
		1.88,
		0.16,
		2.3,
		0.0,
		1.8,
		-0.14,
		2.3,
		-0.32,
		1.86,
		-0.42,
		2.26,
		-0.62,
		2.05,
		-0.56,
		2.42,
		-0.42,
		2.8,
		-0.27,
		3.12,
	}
	card:Fill(tip, k.red)
	card:Fill(
		{ -0.08, 3.3, 0.02, 3.1, 0.06, 2.7, -0.04, 2.36, -0.14, 2.74, -0.3, 2.5, -0.32, 2.8, -0.2, 3.1 },
		w.Colour.mix(k.red, k.light, 0.55)
	)
end

function Fox.tail(kit: Any): Any
	return Toon.thing(kit, "fox.tail", function(w, c)
		local card = Toon.card(w)
		tail(card, w, Fox.colours(w, c))
		return card.shape
	end, CARD)
end

function Fox.potTail(kit: Any): Any
	return Toon.thing(kit, "fox.pottail", function(w, c)
		local card = Toon.card(w)
		tail(card, w, Fox.colours(w, c))
		return card.shape
	end, CARD)
end

function Fox.head(kit: Any): Any
	return Toon.thing(kit, "fox.head", function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		local rim = 0.055
		sides(card, { 1.06, 0.4, 1.16, 1.72, 0.86, 1.46, 0.28, 0.82 }, rim, k.ink, k.white)
		sides(
			card,
			{ 1.14, 1.68, 1.12, 1.2, 0.98, 1.28, 0.9, 1.06, 0.78, 1.2, 0.68, 1.14, 0.87, 1.44 },
			0,
			nil,
			k.red
		)
		sides(card, { 0.96, 0.62, 1.0, 1.1, 0.62, 0.86 }, 0, nil, k.shade)
		-- Cheeks of fur, a long narrow chin.
		local right = {
			0.2,
			0.86,
			0.62,
			0.78,
			0.96,
			0.52,
			1.12,
			0.14,
			1.34,
			-0.1,
			1.08,
			-0.16,
			1.2,
			-0.46,
			0.92,
			-0.42,
			0.96,
			-0.7,
			0.66,
			-0.64,
			0.44,
			-0.92,
			0.2,
			-1.08,
		}
		local path = table.clone(right)
		for i = #right - 1, 1, -2 do
			table.insert(path, -right[i])
			table.insert(path, right[i + 1])
		end
		card:Rim(path, rim, k.ink)
		card:Fill(path, k.shade)
		card:Fill(
			Brush.smooth({
				{ -0.2, 0.82 },
				{ 0.2, 0.82 },
				{ 0.8, 0.6 },
				{ 1.04, 0.14 },
				{ 0.8, -0.36 },
				{ 0.3, -0.92 },
				{ 0, -1.02 },
				{ -0.3, -0.92 },
				{ -0.8, -0.36 },
				{ -1.04, 0.14 },
				{ -0.8, 0.6 },
			}, true, 5),
			k.white
		)
		card:Fill(Brush.smooth({ { 0, 0.8 }, { 0.15, 0.54 }, { 0, 0.32 }, { -0.15, 0.54 } }, true, 4), k.red)
		card:Fill(Brush.oval(0, 0.52, 0.05, 0.07), k.gold)
		for side = -1, 1, 2 do
			for i = 0, 1 do
				card:Line({
					{ side * (0.98 - i * 0.06), -0.12 - i * 0.18 },
					{ side * (0.62 - i * 0.04), -0.2 - i * 0.16 },
				}, { 0.09, 0.025 }, k.red)
			end
		end
		card:Fill(
			Brush.smooth({ { -0.13, -0.56 }, { 0.13, -0.56 }, { 0.04, -0.7 }, { -0.04, -0.7 } }, true, 4),
			k.ink
		)
		return card.shape
	end, CARD)
end

function Fox.face(kit: Any, mood: string): Any
	return Toon.thing(kit, "fox.face" .. mood, function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		for side = -1, 1, 2 do
			local x = side * 0.5
			local open = mood == "open" or (mood == "wink" and side < 0)
			if open then
				local lid = Brush.smooth({
					{ x - side * 0.27, -0.06 },
					{ x - side * 0.02, 0.22 },
					{ x + side * 0.36, 0.32 },
					{ x + side * 0.24, 0.0 },
					{ x, -0.13 },
				}, true, 5)
				card:Rim(lid, 0.06, k.red)
				card:Rim(lid, 0.025, k.ink)
				card:Fill(lid, k.light)
				card:Fill(Brush.oval(x + side * 0.04, 0.06, 0.05, 0.15), k.ink)
				card:Fill(Brush.oval(x - 0.05, 0.13, 0.04, 0.05), 0xFFFFFF)
			elseif mood == "shut" then
				card:Line(
					{ { x - side * 0.26, 0.04 }, { x, -0.08 }, { x + side * 0.32, 0.14 } },
					{ 0.03, 0.1, 0.05 },
					k.ink
				)
				card:Line({ { x + side * 0.2, 0.05 }, { x + side * 0.42, 0.2 } }, { 0.05, 0.02 }, k.red)
			else
				card:Line(
					{ { x - side * 0.24, -0.06 }, { x, 0.15 }, { x + side * 0.28, -0.02 } },
					{ 0.04, 0.11, 0.05 },
					k.ink
				)
			end
		end
		if mood == "happy" or mood == "wink" then
			local mouth = Brush.smooth(
				{ { -0.24, -0.76 }, { 0, -0.74 }, { 0.24, -0.76 }, { 0.1, -0.94 }, { -0.1, -0.94 } },
				true,
				4
			)
			card:Fill(mouth, k.wine)
			card:Fill(Brush.oval(0, -0.9, 0.08, 0.05), mix(k.red, 0xFF9A9A, 0.4))
		else
			card:Line(
				{ { -0.2, -0.78 }, { -0.08, -0.83 }, { 0, -0.74 }, { 0.08, -0.83 }, { 0.2, -0.78 } },
				0.05,
				k.ink
			)
		end
		return card.shape
	end, CARD)
end

function Fox.body(kit: Any): Any
	return Toon.thing(kit, "fox.body", function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		local hill = Brush.smooth({
			{ -3.5, 0 },
			{ -3.75, 0.8 },
			{ -3.2, 1.75 },
			{ -1.8, 2.35 },
			{ 0, 2.4 },
			{ 1.8, 2.35 },
			{ 3.2, 1.75 },
			{ 3.75, 0.8 },
			{ 3.5, 0 },
		}, true, 5)
		card:Rim(hill, 0.08, k.ink)
		card:Fill(hill, k.shade)
		card:Fill(
			Brush.smooth({
				{ -3.3, 0.3 },
				{ -3.5, 0.85 },
				{ -3.0, 1.65 },
				{ -1.7, 2.25 },
				{ 0, 2.3 },
				{ 1.7, 2.25 },
				{ 2.9, 1.6 },
				{ 3.2, 0.9 },
				{ 1.8, 0.7 },
				{ 0, 0.5 },
				{ -1.8, 0.7 },
			}, true, 5),
			k.white
		)
		-- The hind legs drawn on it, the paws in front.
		for side = -1, 1, 2 do
			card:Line(
				{ { side * 1.7, 0.3 }, { side * 1.75, 1.1 }, { side * 2.5, 1.5 }, { side * 3.1, 1.1 } },
				{ 0.03, 0.09, 0.08, 0.02 },
				k.shade
			)
			local paw = Brush.smooth({
				{ side * 1.1, -0.05 },
				{ side * 1.0, 0.42 },
				{ side * 1.5, 0.72 },
				{ side * 2.4, 0.66 },
				{ side * 2.7, 0.3 },
				{ side * 2.5, -0.05 },
			}, true, 4)
			card:Rim(paw, 0.07, k.ink)
			card:Fill(paw, k.white)
			card:Fill({
				side * 1.04,
				0.1,
				side * 1.0,
				0.42,
				side * 1.26,
				0.62,
				side * 1.3,
				0.34,
				side * 1.46,
				0.5,
				side * 1.46,
				0.2,
				side * 1.6,
				0.3,
				side * 1.5,
				-0.02,
				side * 1.12,
				-0.02,
			}, k.red)
			for i = 0, 1 do
				card:Line(
					{ { side * (1.3 + i * 0.3), -0.02 }, { side * (1.28 + i * 0.3), 0.2 } },
					0.045,
					k.ink
				)
			end
		end
		return card.shape
	end, CARD)
end

function Fox.eyes(kit: Any): Any
	return Toon.thing(kit, "fox.eyes", function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		for side = -1, 1, 2 do
			local x = side * 0.56
			local lid = Brush.smooth({
				{ x - side * 0.3, -0.06 },
				{ x, 0.22 },
				{ x + side * 0.4, 0.32 },
				{ x + side * 0.26, 0.0 },
				{ x, -0.14 },
			}, true, 5)
			card:Rim(lid, 0.07, k.red)
			card:Fill(lid, k.light)
			card:Fill(Brush.oval(x + side * 0.04, 0.07, 0.05, 0.16), k.ink)
		end
		return card.shape
	end, CARD)
end

function Fox.wisp(kit: Any, turn: number): Any
	return Toon.thing(kit, "fox.wisp" .. turn, function(w, c)
		local card, k = Toon.card(w), Fox.colours(w, c)
		local path = Toon.flame(0.26 * turn, 1, 0.3)
		card:Rim(path, 0.05, k.deep)
		card:Fill(path, k.red)
		local function smaller(much: number, colour: number)
			local own = {}
			for i = 1, #path, 2 do
				own[i], own[i + 1] = path[i] * much, path[i + 1] * much + 0.04
			end
			card:Fill(own, colour)
		end
		smaller(0.76, k.light)
		smaller(0.46, k.cream)
		return card.shape
	end, CARD)
end

-- ─── The road ────────────────────────────────────────────────────────────────────────

function Fox.gate(kit: Any, lit: boolean): Any
	return Toon.thing(kit, "fox.gate" .. tostring(lit), function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		local function p(colour: number, much: number?): number
			return if lit then colour else mix(colour, k.night, much or 0.72)
		end
		local ink = if lit then k.ink else mix(k.night, 0x000000, 0.25)
		local rim = 0.08
		local function box(x1: number, y1: number, x2: number, y2: number): { number }
			return { x1, y1, x2, y1, x2, y2, x1, y2 }
		end
		-- The lower beam first, it runs behind the posts.
		local low = box(-5.4, 6.9, 5.4, 7.6)
		card:Rim(low, rim, ink)
		card:Fill(low, p(k.red))
		card:Fill(box(-5.4, 6.9, 5.4, 7.08), p(k.deep))
		for side = -1, 1, 2 do
			local post = { side * 4.3, 0, side * 5.1, 0, side * 4.95, 8.5, side * 4.3, 8.5 }
			card:Rim(post, rim, ink)
			card:Fill(post, p(k.deep))
			card:Fill({ side * 4.3, 0, side * 4.78, 0, side * 4.7, 8.5, side * 4.3, 8.5 }, p(k.red))
			card:Fill(box(side * 4.7 - 0.52, 0, side * 4.7 + 0.52, 1.0), p(k.ink, 0.5))
			card:Fill(box(side * 4.7 - 0.52, 1.0, side * 4.7 + 0.52, 1.16), p(k.gold))
		end
		local plate = box(-0.62, 7.0, 0.62, 8.5)
		card:Rim(plate, rim, ink)
		card:Fill(plate, p(k.gold))
		card:Fill(box(-0.46, 7.14, 0.46, 8.36), p(k.wine))
		card:Fill(
			Brush.smooth({ { 0, 8.25 }, { 0.26, 7.75 }, { 0, 7.3 }, { -0.26, 7.75 } }, true, 4),
			p(k.light, 0.55)
		)
		-- The upper beam bends up at its ends.
		local up = Brush.smooth({
			{ -6.3, 9.1 },
			{ -3.4, 8.6 },
			{ 0, 8.45 },
			{ 3.4, 8.6 },
			{ 6.3, 9.1 },
			{ 6.5, 9.75 },
			{ 3.4, 9.3 },
			{ 0, 9.18 },
			{ -3.4, 9.3 },
			{ -6.5, 9.75 },
		}, true, 5)
		card:Rim(up, rim, ink)
		card:Fill(up, p(k.red))
		local cap = Brush.smooth({
			{ -6.48, 9.66 },
			{ -3.4, 9.2 },
			{ 0, 9.05 },
			{ 3.4, 9.2 },
			{ 6.48, 9.66 },
			{ 6.8, 10.12 },
			{ 3.4, 9.62 },
			{ 0, 9.48 },
			{ -3.4, 9.62 },
			{ -6.8, 10.12 },
		}, true, 5)
		card:Rim(cap, rim, ink)
		card:Fill(cap, p(k.ink, 0.4))
		return card.shape
	end, CARD)
end

function Fox.lamps(kit: Any, lit: boolean): Any
	return Toon.thing(kit, "fox.lamps" .. tostring(lit), function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		local ink = if lit then k.ink else mix(k.night, 0x000000, 0.25)
		for side = -1, 1, 2 do
			local x = side * 6.6
			card:Line(
				{ { x, 0 }, { x, 5.4 }, { x - side * 0.2, 5.8 }, { x - side * 0.9, 5.8 } },
				0.26,
				ink,
				4
			)
			local u, v = x - side * 0.8, 4.4
			local body = Brush.smooth({
				{ u - 0.5, v + 0.95 },
				{ u + 0.5, v + 0.95 },
				{ u + 0.9, v + 0.45 },
				{ u + 0.9, v - 0.45 },
				{ u + 0.5, v - 0.95 },
				{ u - 0.5, v - 0.95 },
				{ u - 0.9, v - 0.45 },
				{ u - 0.9, v + 0.45 },
			}, true, 4)
			if lit then
				card:Fill(Toon.grow(body, 0.42), mix(k.red, k.night, 0.45))
			end
			card:Rim(body, 0.09, ink)
			card:Fill(body, if lit then mix(k.red, k.light, 0.35) else mix(k.wine, k.night, 0.6))
			if lit then
				card:Fill(Brush.oval(u, v, 0.66, 0.78), k.light)
				card:Fill(Brush.oval(u, v - 0.05, 0.42, 0.55), k.cream)
			end
			for i = -1, 1 do
				card:Line(
					{ { u - 0.84, v + i * 0.42 }, { u, v + i * 0.42 - 0.12 }, { u + 0.84, v + i * 0.42 } },
					0.045,
					if lit then k.deep else ink
				)
			end
			for s = -1, 1, 2 do
				card:Fill({
					u - 0.5,
					v + s * 0.88,
					u + 0.5,
					v + s * 0.88,
					u + 0.44,
					v + s * 1.14,
					u - 0.44,
					v + s * 1.14,
				}, ink)
			end
			card:Line({ { u, v - 1.1 }, { u, v - 1.75 } }, { 0.09, 0.24 }, if lit then k.gold else ink)
		end
		return card.shape
	end, CARD)
end

function Fox.flower(kit: Any, kind: number, old: boolean): Any
	return Toon.thing(kit, "fox.flower" .. kind .. tostring(old), function(w, c)
		local card, k, mix = Toon.card(w), Fox.colours(w, c), w.Colour.mix
		local outer = ({ k.red, k.light, mix(k.shade, 0x8FC8FF, 0.7) })[kind]
		local n = 18
		for ring = 1, 2 do
			for i = 0, n - 1 do
				local a = (i + ring * 0.5) / n * 2 * pi
				local r1 = if ring == 1 then 1 else 0.62
				local r0 = if old then r1 - 0.14 else r1 * 0.34
				local sag = if old then -0.12 else 0
				local x, y = cos(a), sin(a)
				card.z = -0.05 * ring
				local colour = if ring == 1 then outer else mix(outer, 0xFFFFFF, 0.6)
				if old then
					card:Fill(Brush.oval(x * r1, y * r1 + sag, 0.045, 0.05), colour)
					card:Fill(Brush.oval(x * r0 * 0.86, y * r0 * 0.86 + sag, 0.026, 0.03), colour)
				else
					card:Line({ { x * r0, y * r0 }, { x * r1, y * r1 } }, { 0.012, 0.085 }, colour)
					card:Fill(Brush.oval(x * r1, y * r1, 0.055, 0.055), mix(colour, 0xFFFFFF, 0.55))
				end
			end
		end
		if not old then
			card.z = -0.2
			card:Fill(Brush.oval(0, 0, 0.13, 0.13), 0xFFFFFF)
		end
		return card.shape
	end, CARD)
end

return Fox
